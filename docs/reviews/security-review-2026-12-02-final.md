Commit: 201a4f87

# Security Review — feat/runtime-log-trigger-route (final confirming pass)

**Scope:** `git diff de858aa0...201a4f87` excluding docs/reviews (scripts/lib/runtime-log.sh, scripts/dev-cycle.sh, skills/dev-cycle/SKILL.md, test/scripts/dev-cycle-runtime-log.bats, docs/working/research-2026-12-02-runtime-log-trigger-route.md), plus the writers of the two read files (devcontainer-config/cc-sni-proxy.py `log()`, `handle()`, `normalise_name()`, `daemonize()`; devcontainer-config/init-firewall.sh `compose_dnsmasq_conf`, phase A `PINNED_HOSTS`)
**Date:** 2026-12-02
**Based on:** docs/reviews/code-fact-check-report.md (merged k=3) and the review-3 shared context (threat model from `main:docs/constraints.md` H1, H2, S1)

**User goal:** review branch feat/runtime-log-trigger-route before merge (final confirming pass, full branch, no --loop-pass).

No HALT block: no escalation pattern matched (no secrets, no endpoints, no shell re-parse of outside text, no TLS change, no keys).

## Trust Boundary Map

```
B1: [proxy.log, root-owned, lines written by ccproxy via root's fd; SNI from in-container TLS clients] → [rt_open path/fd checks → awk shape match + exact-string classifier] → [digest section 2 text read by the dev-cycle agent]
B2: [cc-allowlist.conf, root-written by init-firewall.sh]                                          → [rt_open path/fd checks → awk host-record parse]                  → [pin table used to classify B1 lines]
B3: [repo text: docs/decisions/*.md `## Revisit triggers`]                                         → [glob match on the constant RT_LOG]                               → [whether rt_section runs (dispatch only)] (new)
B4: [caller environment: DEV_CYCLE_RUNTIME_ROOT / DEV_CYCLE_RUNTIME_UID, exported RT_LOG/RT_PINS]    → [unset RT_LOG RT_PINS; override announced in bold]               → [the paths and owner rt_open checks] (new)
B5: [scripts/lib/runtime-log.sh beside dev-cycle.sh]                                               → [-f, !-L, bash -n]                                                → [sourced into the digest shell] (new)
```

Input-source classification:

```
S1: proxy.log line content     — runtime-mutable — UNTRUSTED toward the digest text (agent-read prose) and the
                                                    classifier; SNI field is constrained by normalise_name (LABEL
                                                    regex, ASCII, lowercased); error text is fixed strings or OSError
                                                    text; asyncio warnings are reprs of proxy-internal objects
S2: cc-allowlist.conf content  — runtime-mutable (rewritten each firewall run, root only) — trusted for pin
                                                    values only after awk's dotted-quad / name filter; untrusted as
                                                    to completeness (format drift ⇒ zero pins, handled loudly)
S3: decision-record trigger text — repo, agent-writable — UNTRUSTED for any sink; used only as a boolean
                                                    (contains the RT_LOG constant), never as a path or command
S4: DEV_CYCLE_RUNTIME_ROOT/_UID — environment, same-uid writable — UNTRUSTED for path construction; honoured
                                                    (test seam) but announced in bold on every run it is set
S5: RT_LOG / RT_PINS            — code-constant (lib lines 20-21; caller unsets env copies first) — trusted
S6: runtime-log.sh code         — repo file, agent-writable — sourced code; same trust as dev-cycle.sh and the
                                                    pre-existing READ_LIB it sits beside (advisory digest, not a gate)
```

What enters from outside is the proxy log (B1), whose only outside-party field, the SNI, is validated by the proxy's hostname grammar before it is written; the pins file (B2) is root-written. Repo text (B3) only decides whether the section runs; the paths are constants (S5). The diff's trust assumption is that the root-owned regular file at the constant path is the writer's file; it is enforced by per-component symlink checks plus an fd-based regular-file and owner check after the open.

## Findings

#### 1. The "never a partial zero" refusal depends on the caller's `pipefail`; without it a failed read prints a zero summary

**Severity:** Low
**Location:** `scripts/lib/runtime-log.sh:57-110` (caller: `scripts/dev-cycle.sh:111`)
**Boundary:** B1, B2
**Move:** 3 (error path), 11 (bypass of the refusal guard)
**Confidence:** High (executed)
**Legibility-target:** the comment at `scripts/lib/runtime-log.sh:57-59` and the lib header, which a future caller reads before sourcing the lib

The success test is the exit status of `{ cat <&"$pfd" && printf … && cat <&"$lfd"; } | LC_ALL=C awk …`, which reflects a `cat` failure only under `set -o pipefail`. The lib does not set it; it inherits it from dev-cycle.sh. Evidence (lib):

```
  if ! out="$( { cat <&"$pfd" && printf '\n\037\n' && cat <&"$lfd"; } | LC_ALL=C awk '
…
    }' )"; then
    RT_WHY="unread: a read or awk failed partway"; out=""
  fi
```

Evidence (caller): `scripts/dev-cycle.sh:111: set -euo pipefail`. Probe (`sec/pf.sh`, a shell function standing in for a failing first `cat`): with `pipefail` off the section printed `FAIL lines: 0 of 0 lines. unpinned … : 0; … Pins read: 0 host-record line(s).` and no refusal; with it on, it printed `**Runtime evidence was NOT read** — … is unread: a read or awk failed partway.` The shipped caller sets pipefail, so as shipped this does not happen (hence Low, not the Medium floor: no reachable environment today). A second caller or a refactor that sources the lib without it would turn a read failure into a false "not fired" for decision 039's trigger, which is what H2 forbids. The END block cannot tell "log not reached" from "empty log": no `\037` separator seen means the log was never read, yet awk exits 0.

**Recommendation:** Make the lib self-sufficient: `local -; set -o pipefail` at the top of `rt_section` (bash ≥ 4.4), and in awk's END `if (!inlog) exit 2` so a pins-side failure is refused even without pipefail.

#### 2. The pair list's `sort | cut | head` sub-pipe has an unchecked failure path

**Severity:** Informational
**Location:** `scripts/lib/runtime-log.sh:103-105`
**Boundary:** B1
**Move:** 3
**Confidence:** Medium (read-static; not executed)
**Legibility-target:** `scripts/lib/runtime-log.sh:103-104`

Evidence:

```
      for (k in by) { nk++; split(k, K, " "); print rank[K[1]] "\t- " k ": " by[k] | "sort | cut -f 2- | head -n 30" }
      close("sort | cut -f 2- | head -n 30")
```

`close()`'s return is ignored. If the sub-pipe fails (e.g. `sort` absent from PATH), the per-pair list may be dropped while the counts line still prints; whether awk then dies of SIGPIPE (refusal) or exits 0 (counts only) is not established. The counts line, which decides the trigger, is computed before and independent of this pipe, so no false zero arises from it; only the name/address detail can go missing silently. The command string is static (no data reaches `sh -c`), so there is no injection here. Fact-check item (2) reports the same.

**Recommendation:** Check `close()`'s status and print a bold "pair list unavailable" line when it is non-zero.

#### 3. `no-pin` for an exact name that phase A never pinned reads as "evidence only" though decision 039's literal trigger fires

**Severity:** Informational
**Location:** `skills/dev-cycle/SKILL.md:618-628`; `scripts/lib/runtime-log.sh:89`
**Boundary:** B1, B2
**Move:** 5 (invert the model: what the classifier does not cover)
**Confidence:** Medium
**Legibility-target:** the SKILL.md paragraph the cycle agent decides from

Evidence (SKILL.md): `` `unpinned` above zero fires the trigger; `pinned` is residual 1 (a dead pin), not the trigger; `no-pin` (a zone name, or a name never pinned) is evidence only. `` Evidence (decision 039): ``Revisit if `/run/cc-sni-proxy/proxy.log` … shows `FAIL sni=<exact name>` for an address that is NOT among that name's `host-record` lines``. An exact allowlist name whose phase-A resolution produced no `PINNED_HOSTS` entry (init-firewall.sh:609-614 pins only what resolved) has zero host-record lines, so any FAIL for it satisfies the trigger's wording but is classed `no-pin`. Telling such a name from a zone needs the proxy's allowlist, which the research doc puts out of scope (`research-…md:38`). This is a trigger-reading correctness gap, not a security exposure: a FAIL is a blocked connection (fail-closed), so a missed revisit costs availability, not confinement. Already escalated to the orchestrator.

**Recommendation:** Either have SKILL.md say `no-pin` means "cannot tell" for a name that is not a zone, or record the narrowing as a decision-log row.

#### 4. The classifier's address is the client's `orig_dst`, not the address the proxy dialled

**Severity:** Informational
**Location:** `scripts/lib/runtime-log.sh:83-91`; writer `devcontainer-config/cc-sni-proxy.py:205`
**Boundary:** B1
**Move:** 2
**Confidence:** High
**Legibility-target:** lib header, lines 12-15

Evidence (writer): `log(f"FAIL sni={sni} orig_dst={orig}: {e} (name unresolvable, or address not admitted by the ipset)")` — the dialled `ip` is logged only on ALLOW. The lib therefore classifies by the address the client connected to. It matches decision 039's wording, and with dnsmasq serving the pin the two normally agree; a client using a cached or hard-coded address would class as `unpinned` (over-fires: more attention, not less). No exposure; noted so the header does not imply it compares the dialled address.

**Recommendation:** None required; optionally one header sentence naming `orig_dst` as the compared field.

#### 5. Test-only overrides are honoured in production runs (out of scope as an attack; honest slip is announced)

**Severity:** Informational
**Location:** `scripts/lib/runtime-log.sh:27,49-52`
**Boundary:** B4
**Move:** 1
**Confidence:** High (executed)
**Legibility-target:** the bold override line in the digest

Evidence: `own="${DEV_CYCLE_RUNTIME_UID:-0}"` and `echo "**Test override**: DEV_CYCLE_RUNTIME_ROOT is set, so both paths are read under it (owner uid $own), not the image's files."`. Deliberately pointing the digest at agent-owned files needs a hostile same-uid environment: out of scope (constraints S1). An honest slip (a variable left exported after a test) is printed in bold on every section, and `DEV_CYCLE_RUNTIME_UID` without the root is ignored (traced: `own=0` unless the root is non-empty). Fact-check item (7): the bold line names no verdict; a cycle agent could still read the numbers as real. Legibility only.

**Recommendation:** Optionally append "decide \"cannot tell\" for the real trigger" to the override line.

## Untested bypass candidates

- **Real kernel read error (EIO) partway through `cat <&"$lfd"`** under the shipped `pipefail`: simulated with a failing shell function (`sec/pf.sh`), not with a real I/O error; traced to the refusal branch.
- **`sort`/`cut`/`head` failure inside awk's END** (Finding 2): outcome (SIGPIPE refusal vs. counts-only) not executed.
- **A post-check swap of a path component to a symlink, or of the file to a FIFO between `[[ -f ]]` and `exec {RT_FD}<`**: traced only. `/run`, `/run/cc-sni-proxy`, `/etc`, `/etc/dnsmasq.d` are `root root drwxr-xr-x` (read on this host), so only root can swap; the fd re-check catches a non-regular or non-root target, a FIFO swap would block the open (fact-check item 6). Root-only, so outside the reachable bar.

## Endorsement Claims

- **Claim:** `rt_open` refuses, with a bold NOT-read line, a symlinked final component, a symlinked directory above it, a FIFO, an unopenable (mode 000) file, and a file whose owner is not the expected uid.
  **Location:** `scripts/lib/runtime-log.sh:26-43`
  **Evidence:** executed
  **Verified:** `sec/probe.sh` cases final-symlink, dir-symlink, fifo, unreadable, wrong-owner each printed `**Runtime evidence was NOT read** — … is reached through a symlink (…)` / `not a regular file` / `not openable` / `owned by uid 1000, not 0`; bats cases 4 and 5 pass (`sec/bats-out.txt`, 14/14 ok).
  **Not verified:** the post-open swap race (root-only; see Untested bypass candidates), and `/dev/fd` semantics on a non-Linux host.
  **route: code-fact-check**

- **Claim:** The two read paths are code constants; repo trigger text only selects whether `rt_section` runs, and an exported `RT_LOG`/`RT_PINS` is discarded before the lib is sourced.
  **Location:** `scripts/lib/runtime-log.sh:20-21`; `scripts/dev-cycle.sh:298,346`
  **Evidence:** executed
  **Verified:** read `rl=…; rt_loaded=0; unset RT_LOG RT_PINS` and `[[ $rt_loaded -eq 0 || "$t" != *"$RT_LOG"* ]] || rt_section` (quoted pattern, literal match); bats cases 6 and 11 pass.
  **Not verified:** callers of `rt_section` other than dev-cycle.sh (none found by grep in the diff scope; the installed image copy not inspected).
  **route: code-fact-check**

- **Claim:** A FAIL line counts `pinned` only on an exact string match of its dotted-quad `orig_dst` against that same name's host-record addresses; look-alike addresses, another name's pin and shape-breaking lines do not.
  **Location:** `scripts/lib/runtime-log.sh:63-92`
  **Evidence:** executed
  **Verified:** bats case 3 passes; probe us-in-log showed a `\037` line inside the log does not reopen pin parsing (both FAIL lines stayed `unpinned`); pins-uppercase matched the lower-cased name.
  **Not verified:** pins lines carrying IPv6 or several names per line as the writer would never emit them (writer emits one `name,ip` per line, `init-firewall.sh:283-287`).
  **route: code-fact-check**

- **Claim (scoped, no routing):** Outside-party text reaching the digest through quoted "other" lines is bounded to 5 lines of 200 bytes, and the SNI field in proxy lines is restricted by `normalise_name`'s `LABEL` grammar `^[a-z0-9]([a-z0-9-]*[a-z0-9])?$` per label, so it carries no spaces, newlines or markdown.
  **Location:** `scripts/lib/runtime-log.sh:79,100-101`; `devcontainer-config/cc-sni-proxy.py:58,69-77`
  **Evidence:** read-static
  **Verified:** read `normalise_name` and every `log(` call in `handle()`; the live log's two quoted lines are asyncio `Task was destroyed` reprs.
  **Not verified:** the text of every asyncio/Python warning that can reach the dup'd stderr (`daemonize` dup2s the log onto fd 2).

## Primitive sweep

Primitive: file open / path construction
| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `scripts/lib/runtime-log.sh:37` `exec {RT_FD}<"$base$1"` | S5 (+S4 prefix) | per-component `-L`, `-e`, `-f`, post-open fd `-f` + owner | cleared — constants; S4 announced, out-of-scope as attack (Finding 5) |
| `scripts/lib/runtime-log.sh:39` `stat -L -c %u -- "/dev/fd/$RT_FD"` | fd number | `--` | cleared — no outside text |
| `scripts/dev-cycle.sh:299-301` `source "$rl"` | S6 | `-f`, `! -L`, `bash -n` | cleared — same trust as pre-existing READ_LIB sourcing |

Primitive: process exec / shell re-parse
| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `scripts/lib/runtime-log.sh:62` `cat <&"$pfd"`, `cat <&"$lfd"` | fds from rt_open | — | Finding 1 (status depends on caller pipefail) |
| `scripts/lib/runtime-log.sh:62` `awk '…'` | S1, S2 on stdin | static program in single quotes | cleared — data never enters the program text |
| `scripts/lib/runtime-log.sh:103-104` awk `print … \| "sort \| cut -f 2- \| head -n 30"` | S1-derived names/IPs on stdin | static command string | Finding 2 (unchecked failure); cleared for injection |
| `scripts/dev-cycle.sh:299` `bash -n -- "$rl"` | S6 | `--` | cleared |

No `eval`, `sh -c "$x"`, deserialization, SQL or HTML sink in scope.

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| 1 | Refusal depends on caller `pipefail`; without it a failed read prints zero | Low | B1, B2 | `scripts/lib/runtime-log.sh:57-110` | High |
| 2 | `sort\|cut\|head` sub-pipe failure unchecked (pair list only) | Informational | B1 | `scripts/lib/runtime-log.sh:103-105` | Medium |
| 3 | `no-pin` for a never-pinned exact name vs. the literal trigger | Informational | B1, B2 | `skills/dev-cycle/SKILL.md:618-628` | Medium |
| 4 | Classifier compares `orig_dst`, not the dialled address | Informational | B1 | `scripts/lib/runtime-log.sh:83-91` | High |
| 5 | Test overrides honoured in production, announced in bold | Informational | B4 | `scripts/lib/runtime-log.sh:27,49-52` | High |

## Overall Assessment

The branch adds a read-only, fixed-path evidence reader with a sound shape: constant paths, repo text used only as a dispatch boolean, per-component symlink refusal, an fd-based regular-file and root-owner check, a static awk program fed by stdin, and loud "cannot tell" lines for every unclassified case. All three pass-2 findings (undefined `rt_section` with exported `RT_LOG`, the dropped read-failure refusal, silent zero-pins) are fixed and covered by passing tests. Nothing found is exploitable within the threat model. The one item worth fixing in place is Finding 1: the refusal guarantee lives in the caller's `set -o pipefail`, not in the lib, and a `local -; set -o pipefail` plus an `inlog` check in END would make it self-contained. Endorsement claims above are executed and scoped; the routed ones are pending code-fact-check verdicts, so this is: no findings above Low within the code paths read; endorsement claims pending execution verification.

## Goal-Alignment Note

The goal was a final security pass before merge. The review covered the whole branch diff and the two writers, re-ran the branch's 14 bats cases (all pass) and probed the refusal guards directly. Nothing blocks merge on security grounds. Finding 1 (Low) is a cheap hardening that makes the lib's "never a partial zero" promise hold regardless of caller; Findings 2-5 are informational, and Finding 3 is a trigger-interpretation question for the orchestrator rather than a security issue. Scratch evidence: `/tmp/claude-1000/-workspace/8b62f00b-565e-4662-8848-9e2c0577e21c/scratchpad/2026-12-02-runtime-log-trigger-route/review-3/sec/` (probe.sh, probe-out.txt, pf.sh, pf-out.txt, bats-out.txt); no process left running.
