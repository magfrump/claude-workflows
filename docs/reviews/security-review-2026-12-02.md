Commit: aa43fe31

# Security Review: feat/runtime-log-trigger-route (pass 1)

**Scope:** `git diff de858aa0...HEAD` (HEAD aa43fe31): scripts/lib/runtime-log.sh (new), scripts/dev-cycle.sh section 2, test/scripts/dev-cycle-runtime-log.bats, skills/dev-cycle/SKILL.md; writers read for context: devcontainer-config/cc-sni-proxy.py (log, handle, daemonize, normalise_name), devcontainer-config/init-firewall.sh (HOST_RE, compose_dnsmasq_conf, SNI_RUN_DIR setup)
**Date:** 2026-12-02
**Based on:** docs/reviews/code-fact-check-report.md (k=1) and the shared review brief (threat model: docs/constraints.md on main, H1, H2, S1)
**User goal:** review branch feat/runtime-log-trigger-route before merge (build loop review-fix loop, pass 1)

No HALT block: no escalation pattern matched.

## Trust Boundary Map

```
B1 (new): [/run/cc-sni-proxy/proxy.log, root-owned file, lines written by ccproxy-uid daemon] → [rt_read path/fd checks + awk shape match] → [digest text the cycle decides on]
B2 (new): [/etc/dnsmasq.d/cc-allowlist.conf, root-owned, composed by init-firewall from profile names] → [rt_read + awk host-record parse] → [pin table used to classify B1 lines]
B3 (new): [repo decision-record text (any repo the cycle runs in)] → [trig | grep -qF fixed path] → [decision to run rt_section]
B4 (new): [process environment: DEV_CYCLE_RUNTIME_ROOT / DEV_CYCLE_RUNTIME_UID] → [rt_section prefix/owner] → [which files rt_read opens and which owner it accepts]
B5: [in-container TLS client: SNI + chosen destination address] → [cc-sni-proxy normalise_name / SO_ORIGINAL_DST] → [FAIL line fields sni=, orig_dst=] (writer side, unchanged by this diff)
```

```
S1: proxy.log contents          — runtime-mutable (daemon appends; truncated each firewall start)
                                  — UNTRUSTED for parse/classification (field shape checked);
                                    trusted for availability evidence only via the root-owned file check
S2: cc-allowlist.conf contents  — deploy/firewall-time (root writes it from root-owned profiles)
                                  — trusted for the pin table; its names are NOT normalised (Finding 1)
S3: decision-record trigger text — runtime-mutable (agent-writable repo)
                                  — UNTRUSTED; reaches only a boolean (run / do not run), never a path
S4: DEV_CYCLE_RUNTIME_ROOT/UID  — request-time (invoker's env)
                                  — UNTRUSTED toward path construction; reachable only by the invoking
                                    same-uid session, which can already read any file it can open (S1 of
                                    constraints: no new capability)
S5: SNI name in log             — request-time (any in-container client)
                                  — UNTRUSTED; proxy restricts it to lower-case LDH labels before logging
S6: orig_dst in log             — request-time (client chooses the destination it dials)
                                  — UNTRUSTED; kernel-reported, digits only
S7: RT_LOG / RT_PINS            — code-constant — trusted
```

Outside text enters only as S5/S6 (log fields) and S3 (record text). S3 decides whether the read happens, never what is read; paths are code constants (S7) prefixed only by the invoker's own env (S4). Output to the cycle is an aggregate per (class, name, address), names and addresses constrained to `[a-z0-9.-]` and dotted-quad by the awk shape test; the pins file is never printed.

## Findings

#### 1. Trigger gate `trig | grep -qF` under `pipefail` silently drops the whole Runtime evidence block for a trigger section larger than one awk output buffer

**Severity:** Low
**Location:** `scripts/dev-cycle.sh:334`
**Boundary:** B3
**Move:** 3 (error path), 11 (bypass of the gate)
**Confidence:** High (executed)
**Legibility-target:** the cycle reading section 2 (it sees no "Runtime evidence" and no "NOT read" line, so it cannot tell evidence was skipped)

Evidence (verbatim):
```
  if trig < "$f" | env LC_ALL=C grep -qF -- /run/cc-sni-proxy/proxy.log; then
```
with `set -euo pipefail` at `scripts/dev-cycle.sh:111`. `grep -q` exits at the first match and closes the pipe; mawk (the image's `/usr/bin/awk`) then gets SIGPIPE on its next buffered write, the pipeline returns 141, and the `if` takes the no-match branch. Probe (scratch `sec/s.*`, 200 runs each, path on the section's first line): 3,181 bytes 200/200 matched; 6,322 bytes 186/200; 10,562 bytes 190/200; 15,862 bytes 183/200; 79,963 bytes 3/10; 106,963 bytes 0/10. The miss is silent: no "Runtime evidence was NOT read" line, which breaks the PR's own "never a silent zero" rule (H2 spirit). Decision 039's section is 440 bytes today, so it does not fire now; it starts firing intermittently once a record naming the log has a trigger section over roughly 4 KiB. Not Medium: the firewall's enforcement is untouched; the loss is a revisit signal for an availability decision. This is fact-check escalation 3, confirmed and shown to bite far below "very large".

**Recommendation:** Drop `-q` (`grep -F ... >/dev/null`, which reads to EOF), or test the already-needed text once: `t="$(trig < "$f")"; ... grep -qF -- ... <<< "$t"`. Add a bats case with a >8 KiB trigger section.

#### 2. Pin names are compared case-sensitively against the proxy's lower-cased SNI, so an upper-case allowlist entry turns an `unpinned` (trigger) line into `no-pin`

**Severity:** Low
**Location:** `scripts/lib/runtime-log.sh:65-67`, `:82`
**Boundary:** B2, B1
**Move:** 2 (implicit sanitisation assumption), 11
**Confidence:** High on mechanism (executed); Low on likelihood (no upper-case name in any profile or in the live conf today)
**Legibility-target:** the lib's author and the cycle (the `no-pin` gloss says "a zone name, or one not pinned", which misleads in this case)

Evidence (verbatim):
```
        for (j = 1; j <= m; j++) if (F[j] ~ /[a-z]/ && F[j] !~ /:/) {
          named[F[j]] = 1
```
```
      else if (!(name in named)) c = "no-pin"
```
Writers: `HOST_LABEL='[A-Za-z0-9]([A-Za-z0-9-]*[A-Za-z0-9])?'` (init-firewall.sh:134) admits upper case and `compose_dnsmasq_conf` emits `host-record=$name,$ip` unchanged, while the proxy logs `name = raw.decode("ascii").lower().rstrip(".")` (cc-sni-proxy.py:72) and lower-cases its own allowlist (line 148). Probe: pins `host-record=Dl.Example.test,203.0.113.7` and `host-record=DL.EXAMPLE.TEST,203.0.113.8`, log `FAIL sni=dl.example.test orig_dst=198.51.100.9:443: x` → `unpinned ...: 0; ... no-pin ...: 1` and `- no-pin dl.example.test 198.51.100.9: 1`. An all-upper-case name is additionally dropped by the `/[a-z]/` filter. The line still prints under `no-pin`, so the miss is not silent, but it is filed under the class the SKILL text calls "the cycle's to weigh" rather than "fires the trigger". Reachable by an honest slip (a mixed-case profile entry or `--register` argument); dnsmasq itself is case-insensitive, so the firewall works and nothing flags it. Fact-check escalation 1, confirmed.

**Recommendation:** Lower-case names when building `named`/`pin` (`tolower(F[j])`) and match names with `/[A-Za-z]/`; add the mixed-case probe above as a bats case. (Optionally normalise in compose_dnsmasq_conf too, but that is a firewall-file change with its own gate.)

#### 3. Out-of-scope or non-exploitable observations (Informational)

**Severity:** Informational
**Location:** `scripts/lib/runtime-log.sh:30`, `:57`; `devcontainer-config/cc-sni-proxy.py:260,288-289`
**Boundary:** B1, B2, B4
**Move:** 3, 4, 8
**Confidence:** High (a, b executed; c read-static)
**Legibility-target:** the lib's author

a. An unreadable parent directory reads as "missing", not "cannot be opened": `[[ -e "$base$1" ]] || { RT_WHY="missing"; return 1; }`. Probe with `chmod 000 rt/run/cc-sni-proxy` → `Not readable: /run/cc-sni-proxy/proxy.log is missing.` Still fail-closed ("cannot tell"); only the reason is wrong.
b. Pins are passed through the environment: `RT_PINS_TXT="$pins" LC_ALL=C awk '`. A pins file over 128 KiB (MAX_ARG_STRLEN) makes exec fail: probe with 4,000 host-records (170,893 bytes) → `/usr/bin/awk: Argument list too long`, exit 126, which under dev-cycle's `set -e` aborts the whole digest. Loud, not silent, and the live file is 1,797 bytes, so no action needed beyond awareness; reading pins from a here-string/fd would remove it.
c. The daemon writes the log through `os.dup2(log_fd, 1)` after `os.setuid(pw.pw_uid)`, so the ccproxy uid holds a write fd to the root-owned log and could write lines of any shape, including a forged `pinned` FAIL. Only a compromised proxy process can do this; the agent's uid (node) cannot write the file (`-rw-r--r-- root root`). Out of scope (constraints S1): needs a hostile or compromised writer, not an honest slip.

## Untested bypass candidates

- A trailing-dot or IDN (`xn--`) SNI matching a pin written differently: not tested end to end; the proxy strips the trailing dot and LABEL accepts `xn--` in lower case, and HOST_RE has no trailing dot, so a mismatch would need a pin spelled with one, which HOST_RE refuses. Not exercised.
- A log larger than memory comfort (millions of connections since the last firewall start) read whole into a bash variable: cost not measured; the log is tmpfs and truncated each firewall start.

## Endorsement Claims

- **Claim:** Repo text (S3) reaches only the decision to call `rt_section`; the two files read are the code constants `RT_LOG`/`RT_PINS`, prefixed only by `DEV_CYCLE_RUNTIME_ROOT`.
  **Location:** `scripts/dev-cycle.sh:333-342`, `scripts/lib/runtime-log.sh:17-18,23,50-51`
  **Evidence:** read-static
  **Verified:** read the whole of `rt_read` and `rt_section` and the call site; no variable derived from `$f` or record text is passed to either.
  **Not verified:** `$SCRIPT_DIR/lib/runtime-log.sh` integrity when dev-cycle.sh runs from an agent-writable checkout (pre-existing H1 posture of dev-cycle.sh itself, not introduced here).
  **route: code-fact-check**
- **Claim:** The digest output carries no file content beyond counts and (class, name, address) tuples whose name matched `^sni=[a-z0-9][a-z0-9.-]*$` and address matched a dotted quad; the pins file is never echoed. So the override does not give the cycle a general way to read outside the repo: with `DEV_CYCLE_RUNTIME_ROOT=/ DEV_CYCLE_RUNTIME_UID=0` it reads the same two files.
  **Location:** `scripts/lib/runtime-log.sh:52,57-94`
  **Evidence:** executed (probe with ROOT=/ printed `FAIL lines: 0 of 67 lines...` and nothing else)
  **Verified:** every print/printf in the awk program and the two echo lines in `rt_section`.
  **Not verified:** awk's stderr on a malformed regex input (none observed).
  **route: code-fact-check**
- **Claim:** The override is inert without `DEV_CYCLE_RUNTIME_ROOT` and is announced in bold when set; the UID override alone does not change the accepted owner.
  **Location:** `scripts/lib/runtime-log.sh:43-49`
  **Evidence:** executed (UID=1000 alone → no override line, real root-owned files read)
  **Verified:** both env combinations run against the live files.
  **Not verified:** whether any wrapper that launches dev-cycle exports `DEV_CYCLE_RUNTIME_ROOT` (none found by grep in this diff; launch scripts outside the diff not read).
- **Claim:** Missing, non-regular (directory, FIFO), unopenable, symlinked, and wrong-owner inputs each print "Not readable ... cannot tell" and no `FAIL lines:` count.
  **Location:** `scripts/lib/runtime-log.sh:22-40,50-54`
  **Evidence:** executed (bats cases plus scratch probes for chmod 000 file, chmod 000 dir, directory-as-log)
  **Verified:** those six cases.
  **Not verified:** a swap after the open of a path component to a symlink pointing at another root-owned regular file (fact-check: not seen by the fd re-check); needs root here, since `/run`, `/run/cc-sni-proxy`, `/etc`, `/etc/dnsmasq.d` are `root root 0755` (ls of the live container), so out of reach of the node and ccproxy uids.
- **Claim:** FAIL lines not in the proxy's exact shape (CRLF, missing trailing colon, prefix junk, extra token) count as unclassified with a bold "cannot tell" line, never as pinned.
  **Location:** `scripts/lib/runtime-log.sh:72-80,90`
  **Evidence:** executed (4 crafted lines → `**4 FAIL line(s) in no known shape were not classified**`, all classes 0)
  **Verified:** those four shapes plus the bats look-alike cases.
  **Not verified:** multi-line Python tracebacks written to the same fd by the daemon's stderr (they would only matter if they contained `FAIL sni=`; would be unclassified).

## Primitive sweep

Primitive: file open / read (path construction)
| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `scripts/lib/runtime-log.sh:28` `-L "$base$p"` | S7 + S4 | component walk | cleared; base itself not checked (S4 is the invoker's own env, no new capability) |
| `scripts/lib/runtime-log.sh:30,32` `-e`/`-f` | S7 + S4 | none needed | Finding 3a (reason text only) |
| `scripts/lib/runtime-log.sh:33` `exec {fd}<` | S7 + S4 | pre-open -f, post-open fd -f and owner | cleared; residual symlink swap needs root |
| `scripts/lib/runtime-log.sh:35` `stat -L /dev/fd/$fd` | fd | none needed | cleared |
| `scripts/lib/runtime-log.sh:37` `cat <&"$fd"` | S1/S2 | read failure → RT_WHY | cleared; unbounded size noted (Untested) |
| `scripts/dev-cycle.sh:341` `source "$rl"` | code location ($SCRIPT_DIR) | -f, not -L, bash -n | cleared for this diff (pre-existing H1 posture of the script's own location) |

Primitive: process exec
| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `scripts/lib/runtime-log.sh:57` awk with `ENVIRON["RT_PINS_TXT"]` | S2 | none | Finding 3b (E2BIG over 128 KiB) |
| `scripts/lib/runtime-log.sh:91-92` awk `print ... \| "sort \| head -n 30"` | static command; S5/S6 on stdin only | static string | cleared |
| `scripts/dev-cycle.sh:334` `trig \| grep -qF` | S3 on stdin | none | Finding 1 |

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| 1 | `trig \| grep -q` under pipefail silently skips the evidence block for trigger sections over ~4 KiB | Low | B3 | `scripts/dev-cycle.sh:334` | High |
| 2 | Case-sensitive pin names: mixed-case allowlist entry turns the trigger (`unpinned`) into `no-pin` | Low | B2, B1 | `scripts/lib/runtime-log.sh:65-67,82` | High (mechanism) / Low (likelihood) |
| 3 | Informational: unreadable dir reads "missing"; pins over 128 KiB abort the digest; ccproxy could forge lines (out of scope, constraints S1) | Informational | B1, B2, B4 | `scripts/lib/runtime-log.sh:30,57`; `cc-sni-proxy.py:288-289` | High |

## Overall Assessment

The change does not give the cycle a general way to read outside the repo: the two paths are code constants, repo text only decides whether the read happens, the test override is inert without `DEV_CYCLE_RUNTIME_ROOT`, is printed in bold, and even when set grants the invoking session nothing it could not already read, and the output is aggregated to shape-checked names and addresses. Path and fd checks fail closed and loud for every input class probed, and the residual symlink-swap race needs root because every directory on both paths is `root root 0755`. Log-line spoofing of a pinned address is not reachable by in-container clients (SNI is LDH-validated and lower-cased, orig_dst is kernel-reported) and only a compromised ccproxy process could forge lines (out of scope). The two real issues are both "missed trigger" correctness bugs with a fail-silent or misleading-class outcome, fixable in place: Finding 1 is the most important (executed: intermittent silent omission from about 6 KiB of trigger text, no "NOT read" line), Finding 2 is a one-line `tolower`. Neither weakens the firewall. No findings above Low within the code paths read; endorsement claims marked `route: code-fact-check` are pending execution verification.

## Goal-Alignment Note

The goal is a merge decision on this branch in pass 1 of the review-fix loop. Security-wise nothing blocks merge; Findings 1 and 2 serve the PR's own stated aim (a readable route that never reads a missed trigger as zero) and are cheap to fix in this pass, with a bats case each. Finding 3 needs no change. I made no edits to code and did not commit; all probes ran under `timeout` in `/tmp/claude-1000/-workspace/8b62f00b-565e-4662-8848-9e2c0577e21c/scratchpad/2026-12-02-runtime-log-trigger-route/review-1/sec/` and exited.
