Commit: 201a4f87

# Code Fact-Check Report

**Commit:** 201a4f87
**Replication:** k=3
**Repository:** /workspace (worktree wt-2026-12-02-runtime-log-trigger-route, branch feat/runtime-log-trigger-route)
**Scope:** final confirming pass, full branch `git diff de858aa0...201a4f87` (docs/reviews excluded) and its commit messages
**Checked:** 2026-12-02
**Total claims checked:** 121 replicate claims (r1 46, r2 35, r3 40), merged into the clusters below; every cluster not listed was Verified by every replicate that surfaced it
**Summary:** 0 incorrect, 1 stale, 9 mostly accurate (merged clusters), 0 unverifiable after merge; the rest verified. Stage 2.5 submitted claims 11-13 (security-reviewer): 2 verified (executed), 1 mostly accurate

Merged most-severe-wins from `code-fact-check-report-r1.md`, `-r2.md`, `-r3.md` (all `Commit: 201a4f87`). Only clusters with a non-Verified verdict or a risk-naming annotation are written out.

## Claim 1: research doc Plan step 2 names `rt_read` and says the lib is sourced after a matching record

**Location:** `docs/working/research-2026-12-02-runtime-log-trigger-route.md:44`
**Type:** Reference
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the Plan's wording at HEAD; does not dispute the code.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Stale · r2=Stale · r3=Stale
**Replicate annotations:** r1+r2+r3: "true at 4cb6e0e1; now `rt_open`, sourced once at the top of section 2"

Fix: update the Plan line.

## Claim 2: "never a partial zero" (`scripts/lib/runtime-log.sh:57-59`)

**Location:** `scripts/lib/runtime-log.sh:57-59`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Holds under the only caller (`dev-cycle.sh` sets `pipefail`); does not hold for a caller without it.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** r1+r2+r3: "without pipefail a failing first `cat` prints `FAIL lines: 0 of 0`" · r1+r2: "a failing `sort` inside awk drops the pair list silently; `close()`'s result is unchecked"

## Claim 3: NOT-read causes listed in SKILL.md step 2 and the research doc

**Location:** `skills/dev-cycle/SKILL.md:627-629`; `docs/working/research-2026-12-02-runtime-log-trigger-route.md:89`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the list against the lib's RT_WHY values and the section-2 guard.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** r1+r2+r3: "omits 'of unreadable ownership', an awk failure, and a symlinked or unparseable lib"

## Claim 4: dev-cycle.sh header: the top-of-section NOT-read line appears "when the lib is missing"

**Location:** `scripts/dev-cycle.sh:94-97`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the guard at `scripts/dev-cycle.sh:298-304`.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** r1+r2+r3: "also when the lib is a symlink or does not parse"

## Claim 5: SKILL.md: `no-pin` "is evidence only"

**Location:** `skills/dev-cycle/SKILL.md:622-624`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the class against decision 039's wording; does not settle the decision's intent.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** r1+r2+r3: "an exact name with no host-record line (unresolved at start) is literally covered by the trigger; the lib cannot tell it from a zone name" · r1+r3: "`unpinned` is keyed on the client's orig_dst, not the address the proxy dialled; this matches the decision's wording"

## Claim 6: rt_open comment: a swap to a non-regular file after the checks "is seen"

**Location:** `scripts/lib/runtime-log.sh:24-25`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the fd re-check; a FIFO swapped in after the `-f` check blocks the open instead (root-only swap; the research doc lists it as residual).
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate · r2=Verified · r3=Verified
**Replicate annotations:** r1: "FIFO swap after -f blocks the open"

## Claim 7: SKILL.md "Each bold line names its own verdict"

**Location:** `skills/dev-cycle/SKILL.md:624-627`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** The bold Test-override line names none.
**Legibility-target:** for-author
**Replicate verdicts:** r1=— · r2=Mostly accurate · r3=Mostly accurate

## Claim 8: research doc counts and framing

**Location:** `docs/working/research-2026-12-02-runtime-log-trigger-route.md:5,39,13,80`
**Type:** Configuration
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Counts verified by `wc -l` and `git diff --stat`; wording only.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** r2+r3: "149 added counts code and skill only, not docs/working" · r3: "`--check-path` refuses untracked paths except gitignored files under docs/working/" · r3: "'no symlink is followed at all' — /dev/fd/N is followed by stat -L" · r1: "the Failure-pattern skip line says 'the review-round fix(...) commit'; there are two"

## Claim 9: bats test 14's name promises "a read or awk failure"

**Location:** `test/scripts/dev-cycle-runtime-log.bats:173`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** The test injects only an awk failure (r3 executed a cat failure separately: refusal prints).
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate · r2=Verified · r3=Verified

## Claim 10: "0 of 58 lines" live snapshot

**Location:** `docs/working/research-2026-12-02-runtime-log-trigger-route.md` (Verification)
**Type:** Configuration
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** A past snapshot of a log that grows; the doc says so. Live now: 0 of 82, 23 pins read.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Unverifiable · r2=Verified · r3=Verified

## Submitted Claims

## Claim 11: "`rt_open` refuses, with a bold NOT-read line, a symlinked final component, a symlinked directory above it, a FIFO, an unopenable (mode 000) file, and a file whose owner is not the expected uid."

**Submitted by:** security-reviewer
**Location:** `scripts/lib/runtime-log.sh:26-43`
**Type:** Behavioral / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all five refusal cases for a non-root caller, each reaching the bold `rt_refused` line through `rt_section` (executed against the log path for symlinks, FIFO and mode 000, and against the pins path for the owner check, which is the same function); does not establish refusal of a directory component swapped to a symlink between the walk at :29-33 and the open at :37 (the post-open fd re-check catches only non-regular or wrong-owner targets), the mode-000 refusal when the digest runs as root (root opens it), or any check on the `DEV_CYCLE_RUNTIME_ROOT` prefix's own components (test-only).

The walk checks every component after the base, and the regular-file test precedes the open:

```bash
# scripts/lib/runtime-log.sh:29-37
  while [[ -n "$rest" ]]; do
    c="${rest%%/*}"; if [[ "$rest" == */* ]]; then rest="${rest#*/}"; else rest=""; fi
    p+="/$c"
    [[ ! -L "$base$p" ]] || { RT_WHY="reached through a symlink ($p)"; return 1; }
  done
  [[ -e "$base$1" ]] || { RT_WHY="missing (or a directory above it is unreadable)"; return 1; }
  # Checked before the open too: opening a FIFO would block the digest.
  [[ -f "$base$1" ]] || { RT_WHY="not a regular file"; return 1; }
  { exec {RT_FD}<"$base$1"; } 2>/dev/null || { RT_WHY="not openable"; return 1; }
```

The owner is compared on the opened fd, and a failure closes it (`scripts/lib/runtime-log.sh:38-42`: `elif [[ "$u" != "$2" ]]; then RT_WHY="owned by uid $u, not $2"; fi` … `exec {RT_FD}<&-; return 1`). The caller turns any failure into the bold line: `if ! rt_open "$RT_LOG" "$own"; then exec {pfd}<&-; rt_refused "$RT_LOG"; return 0; fi` (`scripts/lib/runtime-log.sh:55`), and `rt_refused` prints `"**Runtime evidence was NOT read** — $1 is $RT_WHY. ..."` (`scripts/lib/runtime-log.sh:114`).

Executed results (captured in probe-out.txt), each with no `FAIL lines:` summary printed:
- symlinked final component: `**Runtime evidence was NOT read** — /run/cc-sni-proxy/proxy.log is reached through a symlink (/run/cc-sni-proxy/proxy.log).`
- symlinked directory above: `... is reached through a symlink (/run/cc-sni-proxy).`; a symlinked top directory for the pins file: `... reached through a symlink (/etc).`
- FIFO: `... /run/cc-sni-proxy/proxy.log is not a regular file.` (returned at once, no block under the 60 s timeout)
- mode 000: `... /run/cc-sni-proxy/proxy.log is not openable.`
- owner mismatch: `... /etc/dnsmasq.d/cc-allowlist.conf is owned by uid 1000, not 0.` (UID override unset) and `... not 4242.` (UID override 4242).

**Evidence:** `scripts/lib/runtime-log.sh:26-43`, `scripts/lib/runtime-log.sh:53-56`, `scripts/lib/runtime-log.sh:113-115`; /tmp/claude-1000/-workspace/8b62f00b-565e-4662-8848-9e2c0577e21c/scratchpad/2026-12-02-runtime-log-trigger-route/review-3/sub/probe-out.txt (cases C11a-C11f)

---

## Claim 12: "The two read paths are code constants; repo trigger text only selects whether rt_section runs, and an exported RT_LOG/RT_PINS is discarded before the lib is sourced."

**Submitted by:** security-reviewer
**Location:** `scripts/lib/runtime-log.sh:20-21`; `scripts/dev-cycle.sh:298`; `scripts/dev-cycle.sh:346`
**Type:** Invariant / Architectural
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that `RT_LOG`/`RT_PINS` are assigned as literals in the lib, that the caller's exported values are unset before sourcing and have no effect on what is read or on dispatch, and that the trigger text is used only as the substring test at :346; does not establish that the path actually opened is the bare constant, because the environment variable `DEV_CYCLE_RUNTIME_ROOT` prefixes both paths (announced in bold), nor that other inherited environment (for example exported shell functions named `cat`, `awk` or `stat`, which the lib calls) cannot change what is read.

The paths are literals: `RT_LOG=/run/cc-sni-proxy/proxy.log` and `RT_PINS=/etc/dnsmasq.d/cc-allowlist.conf` (`scripts/lib/runtime-log.sh:20-21`). The caller unsets both before sourcing: `rl="$SCRIPT_DIR/lib/runtime-log.sh"; rt_loaded=0; unset RT_LOG RT_PINS` (`scripts/dev-cycle.sh:298`), then `source "$rl"; rt_loaded=1` (`scripts/dev-cycle.sh:301`). The trigger text `t` reaches only the dispatch test, and `rt_section` takes no argument: `[[ $rt_loaded -eq 0 || "$t" != *"$RT_LOG"* ]] || rt_section` (`scripts/dev-cycle.sh:346`).

The qualifier the claim omits: `rt_open` builds every tested and opened path as `"$base$1"` with `local base="${DEV_CYCLE_RUNTIME_ROOT-}"` (`scripts/lib/runtime-log.sh:27`, :32-37), so an exported `DEV_CYCLE_RUNTIME_ROOT` changes the file read. `rt_section` announces it: `**Test override**: DEV_CYCLE_RUNTIME_ROOT is set, so both paths are read under it` (`scripts/lib/runtime-log.sh:49-52`). The constants are fixed; the read path is constant only when that variable is unset.

Executed results (probe-out.txt): with `RT_LOG=/evil/log RT_PINS=/evil/pins` exported (and decoy files planted at those paths under the root), the section header still names the constants and the counts come from the real fixtures (`pinned dl.example.test 203.0.113.7: 1`; the decoy's `zzz.evil` line is absent) (case C12a). With `RT_LOG=/tmp/evil.log` exported and a second record whose trigger names `/tmp/evil.log`, only the 039 record gets a `#### Runtime evidence` heading; the 040 record gets none (case C12b).

**Evidence:** `scripts/lib/runtime-log.sh:20-21`, `scripts/lib/runtime-log.sh:27-37`, `scripts/lib/runtime-log.sh:45-56`, `scripts/dev-cycle.sh:298-304`, `scripts/dev-cycle.sh:343-346`; /tmp/claude-1000/-workspace/8b62f00b-565e-4662-8848-9e2c0577e21c/scratchpad/2026-12-02-runtime-log-trigger-route/review-3/sub/probe-out.txt (cases C12a-C12c)

---

## Claim 13: "A FAIL line counts `pinned` only on an exact string match of its dotted-quad orig_dst against that same name's host-record addresses; look-alike addresses, another name's pin and shape-breaking lines do not."

**Submitted by:** security-reviewer
**Location:** `scripts/lib/runtime-log.sh:63-92`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the awk classifier's `pinned` test (string-keyed lookup on name and dotted-quad, keyed per name, applied only to lines passing the shape test), including look-alike, zero-padded, other-name, capitalised-sni, missing-colon, field-shifted and IPv6 lines; does not establish octet-range validity (an out-of-range quad such as `999.1.1.1` passes the shape and reads unpinned, the trigger side), behaviour of the later `sort` pipe at :103 on failure, or that the pins file holds only what init-firewall.sh writes.

Pins are stored as string keys per name: `if (F[j] ~ /^[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+$/) A[++k] = F[j]` and `nm = tolower(F[j]); named[nm] = 1` … `pin[nm SUBSEP A[a]] = 1` (`scripts/lib/runtime-log.sh:68-71`). A FAIL line must pass the shape test before classification, otherwise it counts as `bad`:

```awk
# scripts/lib/runtime-log.sh:83-91
      ok = ts && $2 == "FAIL" && $3 ~ /^sni=[a-z0-9][a-z0-9.-]*$/ && $4 ~ /^orig_dst=/
      name = substr($3, 5); dst = substr($4, 10)
      if (ok && dst ~ /^[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+:[0-9]+:$/) { sub(/:.*/, "", dst); ip = dst }
      else if (ok && dst == "unknown:") ip = "unknown"
      else { bad++; next }
      if (ip == "unknown") c = "address-unknown"
      else if (!(name in named)) c = "no-pin"
      else if ((name SUBSEP ip) in pin) c = "pinned"
      else c = "unpinned"
```
(excerpt ends :91; enclosing rule continues to :93 with `cnt[c]++; by[c " " name " " ip]++` — read). The shape matches the writer's format, `log(f"FAIL sni={sni} orig_dst={orig}: {e} ...")` (`devcontainer-config/cc-sni-proxy.py:205`), whose `orig` is `ip:port`, hence the trailing colon in the regex.

Executed results (case C13 in probe-out.txt; 13 FAIL lines): `pinned` only for the three exact same-name matches (`dl.example.test 203.0.113.7`, `b.example.test 198.51.100.1` from a line with a trailing TTL field, `alias.example.test 192.0.2.5` from a multi-name line). Look-alikes `203.0.113.70` and `203.000.113.7`, and `dl.example.test` at another name's pin `198.51.100.1`, read `unpinned`. Seven shape-breaking lines (`203.0.113.7x`, no timestamp, `sni=DL.example.test`, missing trailing colon, a shifted field, `:443::`, `[::1]:443:`) read `**7 FAIL line(s) in no known shape were not classified**` and were counted in no class.

**Evidence:** `scripts/lib/runtime-log.sh:62-93`, `devcontainer-config/cc-sni-proxy.py:205`, `devcontainer-config/init-firewall.sh:282`; /tmp/claude-1000/-workspace/8b62f00b-565e-4662-8848-9e2c0577e21c/scratchpad/2026-12-02-runtime-log-trigger-route/review-3/sub/probe-out.txt (case C13)

---

## Escalations

- `scripts/lib/runtime-log.sh:57-110` (r1, r2, r3): the never-a-partial-zero guarantee depends on the caller's `pipefail`; the `sort` pipe's failure is unchecked. Addressee: security-reviewer / architecture-review.
- `skills/dev-cycle/SKILL.md:622-624` (r1, r2, r3): `no-pin` for an exact name that never got a pin; owner reading of decision 039, or a conservative "cannot tell". Addressee: orchestrator.
- `scripts/lib/runtime-log.sh` classifier (r1, r3): `unpinned` keys on orig_dst. Addressee: security-reviewer (informational).

## Verdict stability

Clusters: 10 written out plus the verified remainder. Agreement among reporting replicates on the written-out clusters: 6 of 10 (Claims 1-5, 8). Disagreements: Claim 6 (r1 Mostly accurate, r2/r3 Verified), Claim 7 (r1 absent), Claim 9 (r1 Mostly accurate, r2/r3 Verified), Claim 10 (r1 Unverifiable, r2/r3 Verified). No Incorrect in any replicate.

## Goal-Alignment Note
- Success criterion (restated verbatim): merged k=3 fact-check report for the final confirming pass at 201a4f87.
- Answered: yes — three replicates merged most-severe-wins.
- Out of scope: none
- Escalate: the three entries under Escalations.
