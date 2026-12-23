Commit: 9a63d685

# Code Fact-Check Report

**Commit:** 9a63d685
**Repository:** /workspace/.worktrees/wt-2026-12-23-parallel-shellcheck (claude-workflows)
**Scope:** `git diff main...HEAD` at 9a63d685, without docs/reviews, plus the two commit messages
**Checked:** 2026-12-23
**Total claims checked:** 20
**Summary:** 12 verified, 7 mostly accurate, 0 stale, 1 incorrect, 0 unverifiable

No failure path lets a bad lint pass. The one Incorrect is a comment (repeated in the doc) about when `wait -n` misses. It affects no result.

**Provenance for executed claims.** R = `/tmp/claude-1000/s/660792527168/scratchpad/2026-12-23-parallel-shellcheck/fc/r2`. All times are 2026-12-23 UTC. Bash 5.2.15, shellcheck 0.9.0.

| Log | Command (cwd) | Time | Exit |
|---|---|---|---|
| R/cmp.log | `bash cmp.sh` (R): old and new check 6 on 30-odd-file fixtures | 17:28:14 | per-run codes in log |
| R/w/miss.log, R/w/shape.log | `miss.sh`, `shape.sh` (R/w), as file and under `bash -c` | 17:29:40, 17:32:07 | not recorded |
| R/c/int.log | `python3 int.py …` (R/c): SIGINT to the process group | 17:30:10 | check ended by SIGINT (-2) |
| R/bats.log | `bats -f 'gate 6: (one\|a shellcheck\|a file\|no temp\|finding)' test/scripts/health-check.bats` (checkout) | about 17:29 | 0 |
| R/mutants.log | `python3 mutants.py R/mt <checkout>` (R) | 17:30:12 | 0 |
| R/m/mem.log, R/m/conc.log | `mem.py`, `conc.py` (R/m) | 17:28:29, 17:32:44 | not recorded |

---

## Claim 1: "shellcheck passes on all .sh/.bash files"

**Location:** `scripts/health-check.sh:55`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the header's file list; older than this branch.

The check also lints `.bats`: "Also include .bats files — they're bash" (in `check_shellcheck`).
**Legibility-target:** for-author
**Evidence:** `scripts/health-check.sh:55`

## Claim 2: "Lint 8 files at a time. Each lint leaves its exit status in a file of its own, and the verdicts below read those files, in list order … a status it reports or misses decides nothing"

**Location:** `scripts/health-check.sh:521`
**Type:** Behavioral / Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the cap of 8, list order and independence from `wait -n`; does not establish that 8 slots are always full.

The cap is `while (( $(jobs -rp | wc -l) >= workers )); do wait -n || true; done` (`:533`). Verdicts come only from `rc="$(cat "$out/$i.status" 2>/dev/null)" || rc=""`, after a bare `wait`. The 9-worker, 1-worker and no-final-`wait` copies all fail tests. `take_lock` runs the check under `flock … bash` (`:1107`), so it adds no background job to the count.
**Legibility-target:** for-orchestrator-synthesis
**Evidence:** `scripts/health-check.sh:521-556`, R/mutants.log, R/bats.log

## Claim 3a: "It can miss a lint that has already ended (seen under `bash -c`, as the tests run this …)"; "one start per `wait -n` would lose a slot at each miss"

**Location:** `scripts/health-check.sh:522-526`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers bash 5.2.15 with the real job body and a stub lint; not other bash versions.

With one start per `wait -n`, 160 jobs under `bash -c` had 6 misses. As a script file there were 0 in three runs. The tests do use `bash -c` (`test/scripts/health-check.bats:401`).
**Legibility-target:** for-orchestrator-synthesis
**Evidence:** R/w/shape.log, R/w/miss.log

## Claim 3b: "… and for killed lints"

**Location:** `scripts/health-check.sh:524`; repeated at `docs/working/research-2026-12-23-parallel-shellcheck.md:52`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a killed `shellcheck` versus a killed recording subshell, run as a script file; says nothing against the verdicts, which stay right.

When `shellcheck` is killed, the subshell around it survives, records 137 and exits normally. Run as a script file, that case had 0 misses in 160, in three runs each for one-start-per-wait and for the pool. Only killing the **recording subshell** causes misses in a script file: 6 or 7 of 160. The doc separates the two cases itself at `:119` ("a killed lint; … a lint whose recording process is killed"), so a reader will take the wrong one. Precise wording: "and when the background process that records the status is killed".
**Legibility-target:** for-author
**Evidence:** R/w/shape.log (K=lint, K=rec), R/w/miss.log (K=child, K=self)

## Claim 4: "[1-4] … the codes shellcheck itself exits with"; doc: "it exits 0 to 4"

**Location:** `scripts/health-check.sh:552`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers shellcheck 0.9.0.

Observed: finding 1, missing file 2, unknown flag 3, bad shell name 4. The man page lists 0 to 4. A stub exiting 5 gets the new message.
**Legibility-target:** for-orchestrator-synthesis
**Evidence:** R/cmp.log (F, I)

## Claim 5: "cleanup decides nothing"; commit: "now warns instead of ending the script"

**Location:** `scripts/health-check.sh:556`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a failing `rm`; the old behaviour was read, not run.

With `rm` stubbed to fail, the output ends `⚠ could not remove …` then `FAIL=0`, and the script goes on. Before, a bare `rm -rf "$out"` was the function's last command under `set -euo pipefail`.
**Legibility-target:** for-orchestrator-synthesis
**Evidence:** R/cmp.log (E)

## Claim 6: Fail-closed: a killed lint, an unstartable shellcheck, a killed recorder, no temp dir or a lost temp dir fails the check and says so

**Location:** `scripts/health-check.sh:528-555`; `docs/working/research-2026-12-23-parallel-shellcheck.md:41`; commit 041c6424
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the five cases named; not a full disk, and not files `find` cannot read (Claim 17).

- Killed lint: `(exit status: 137)`, FAIL=1.
- Unstartable, killed recorder, no temp dir: bats cases pass.
- Temp dir absent from the start: 32 of 32 files `none`, FAIL=1.
- Temp dir removed mid-run: 25 files `none`, FAIL=1. Six showed `✓`. The removal raced with running lints and was partial, so those six had genuine status files.

**Legibility-target:** for-orchestrator-synthesis
**Evidence:** R/cmp.log (C, D, D2, G), R/D.new, R/bats.log

## Claim 7: Test comments: 20 files, "more than it lints at once"; stub takes "only the gate's own call on one existing file (as _run_linted_by_stub's does, but a refusal exits 99, which the gate reports)"; "Kills the process that would have recorded the status"

**Location:** `test/scripts/health-check.bats:479-483`, `:514`, and the no-result case
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the new helpers and five new cases; the cannot-start case replaces the strict stub by design.

Both stubs test `[ $# -eq 8 ]`, the same seven option words and `[ -f "$8" ]`. Exit 99 falls to the `*)` branch. The dropped-option and unquoted-path copies fail three cases each. `_run_linted_by_stub`'s body is identical to main's.
**Legibility-target:** for-orchestrator-synthesis
**Evidence:** `test/scripts/health-check.bats:155-173`, `:476-560`, R/mutants.log

## Claim 8: Timing tables, medians, 35.7 s saving, "43.8 to 44.4 s at a load near 2", 40.0/15.5/21.2 s, 23.9/24.3/24.0 s, "timed at a higher load"

**Location:** `docs/working/research-2026-12-23-parallel-shellcheck.md:10-30`, `:52`, `:73`; commit 041c6424 (81.4 s, 15.1 s)
**Type:** Performance
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with the raw logs; I did not re-time the repo, and "while other loops worked" is not in the logs.

Every cell matches. 47.4 − 11.7 = 35.7. "Near 2" spans 1.5 to 3.1. Window load was 4.3 to 6.7; the pool's was 6.9 to 11.6 for new-version runs. Both timing scripts use `time.monotonic()`.
**Legibility-target:** for-orchestrator-synthesis
**Evidence:** timing.txt, timing-gate.txt, timing-gate-waitn.txt, timing-gate-window.txt, time-gate.py, time-lint.py

## Claim 9: "What exists": two `find` calls, five directories left out, old loop's behaviour, "a health run lints the repo twice", `check_bats` job count

**Location:** `docs/working/research-2026-12-23-parallel-shellcheck.md:34-36`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers all callers under scripts, hooks and test.

`main` calls `check_shellcheck` once. `setup_file` runs the whole script once. The two other whole-script tests use the stub. `health-check-lock.bats` works on a small copied tree, not the repo.
**Legibility-target:** for-orchestrator-synthesis
**Evidence:** `test/scripts/health-check.bats:29-36`, `:171`; `test/scripts/health-check-lock.bats:10`

## Claim 10: Same files, options, lines, order and exit status; the only differences are terminal colour and one new message; comparison table 403/400/0/0 and 424/397/3/1

**Location:** `docs/working/research-2026-12-23-parallel-shellcheck.md:40`, `:84`, `:105-112`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers captured stdout, pty output and `FAIL`; the whole-repo comparison is from compare4.txt, taken before 9a63d685, which changed only a comment and the `rm` line.

My fixture (warning, parse error, spaces, all three suffixes) gave byte-identical output. On a pty the outputs differ, and match once colour codes are stripped. The planted indexes 3, 200, 398 are the 4th, 201st and 399th files.
**Legibility-target:** for-orchestrator-synthesis
**Evidence:** R/cmp.log (A, B, C), compare4.txt

## Claim 11: Prior art and Gotchas: no existing pool; `# shellcheck` comments parse as directives; one directory up, both versions fail two clean files

**Location:** `docs/working/research-2026-12-23-parallel-shellcheck.md:46`, `:51`, `:53`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the grep on main, a directive fixture and the two named files; does not establish that only two files fail, nor "It happened twice".

The grep on main finds nothing. The directive fixture gives SC1073/SC1072, exit 1. Both named files exit 1 from one directory up and 0 from the repo root.
**Legibility-target:** for-orchestrator-synthesis
**Evidence:** R/cmp.log (J, K)

## Claim 12: FP-147, FP-174, FP-190 summaries

**Location:** `docs/working/research-2026-12-23-parallel-shellcheck.md:59-61`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the three entries' text, not their original incidents.

E.g. "exit-status-read-through-process-substitution-is-lost" (`docs/failure-patterns.md:289`).
**Legibility-target:** for-orchestrator-synthesis
**Evidence:** `docs/failure-patterns.md:289`, `:316`, `:332`

## Claim 13: "Prior pruning grep for `parallel`, `xargs`, `jobs`, `lint` …: only record 017 … for `lint`"

**Location:** `docs/working/research-2026-12-23-parallel-shellcheck.md:65`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers "Pruned" sections in docs/decisions/*.md.

Record 015's section also matches `jobs`: "high-risk autonomous jobs" (`:74`). It is irrelevant to linting, so the conclusion holds.
**Legibility-target:** for-author
**Evidence:** `docs/decisions/015-cc-process-isolation-docker-devcontainer.md:74`, `docs/decisions/017-polyglot-test-hermeticity.md:125-127`

## Claim 14: "Ten altered copies … all failed at least one of these cases … The unaltered copy passed"; removed `wait` "fails one or two cases"

**Location:** `docs/working/research-2026-12-23-parallel-shellcheck.md:97`, `:123`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the ten listed changes in one run; the option table's untimed options are design judgement and were not verdicted.

All ten failed and the unaltered copy passed. No-final-`wait` failed two, one of them the older "a shellcheck warning" case.
**Legibility-target:** for-orchestrator-synthesis
**Evidence:** R/mutants.log

## Claim 15: "Ctrl-C still stops the running lints at once, but leaves the temporary directory … behind, as `check_bats` does"

**Location:** `docs/working/research-2026-12-23-parallel-shellcheck.md:125`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers SIGINT to the process group with real shellcheck; `check_bats` was read only.

Eight lints were running; 0.4 s later none were, and one `tmp.*` directory remained. `check_bats` also uses `nr_dir="$(mktemp -d)"` with no trap.
**Legibility-target:** for-orchestrator-synthesis
**Evidence:** R/c/int.log

## Claim 16: "Check 6 is about 30 to 65 s shorter, more on a busy machine"

**Location:** `docs/working/research-2026-12-23-parallel-shellcheck.md:131`
**Type:** Performance
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the range against the logs.

The final version's measured pairs save 66.4, 67.1 and 47.9 s; the lint alone saved 35.2 to 36.0 s. No measurement gives 30. Precise: "about 35 to 67 s".
**Legibility-target:** for-author
**Evidence:** timing-gate.txt, timing.txt

## Claim 17: Memory "about 3 GB … one needed about 1 GB", "20 GB"; the unreadable-directory follow-up; "about 2.6 s a lint (simulated)"

**Location:** `docs/working/research-2026-12-23-parallel-shellcheck.md:133-135`
**Type:** Performance / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the 8 hungriest files run together; their separate peaks sum to 4.9 GB, so 3 GB is an observed figure, not a bound.

- Concurrent peak was 3.14, 3.14 and 3.32 GB; the largest single lint was 0.94 GB. MemTotal is 20.5 GB.
- Unreadable directory holding a bad file: both versions print only `find`'s "Permission denied" and end FAIL=0.
- Simulation from the performance pass's measured times: 17.9 s in list order, 15.3 s largest first.

**Legibility-target:** for-orchestrator-synthesis
**Evidence:** R/m/conc.log, R/m/mem.log, R/cmp.log (H)

## Claim 18: "No doc outside this brief's paths needs an edit"; only the cost doc is named as saying "one file at a time"

**Location:** `docs/working/research-2026-12-23-parallel-shellcheck.md:132`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers a grep of docs, guides, workflows, skills, scripts, test and README; docs/reviews excluded.

A second doc says it in the present tense: "lints every `.sh`, `.bash` and `.bats` file … one at a time" (`docs/working/research-2026-12-23-health-suite-cost-and-clock.md:93`). It is also a dated record, so no edit is needed, but brief criterion 6 asks for such docs to be listed.
**Legibility-target:** for-author
**Evidence:** `docs/working/research-2026-12-23-health-suite-cost-and-clock.md:93`

## Claim 19: "a `could not start or did not finish` line … means the machine killed a lint (memory, most likely), not that the file is bad"

**Location:** `docs/working/research-2026-12-23-parallel-shellcheck.md:137`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers what triggers the message, not how likely each cause is.

The message also appears when shellcheck cannot start (126/127), exits with an unknown code, or the temp dir is lost (`none`). Precise: "usually means"; the printed status tells which.
**Legibility-target:** for-author
**Evidence:** `scripts/health-check.sh:553`, R/cmp.log (D2, F)

## Claim 20: Commit sizes: "about 130 code lines", "about 145 code lines against main"

**Location:** commits 041c6424, 9a63d685
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers added plus removed lines in scripts/ and test/; the messages' other statements are covered by Claims 5, 6, 8 and 17.

`git diff --numstat` gives 138 and 139.
**Legibility-target:** for-author
**Evidence:** `git diff --numstat main...HEAD -- scripts test`

## Claims Requiring Attention

### Incorrect
- **Claim 3b** (`scripts/health-check.sh:524`, `docs/working/research-2026-12-23-parallel-shellcheck.md:52`): in a script file `wait -n` misses a killed recording subshell, not a killed shellcheck. Reword both.

### Stale
- None.

### Mostly Accurate
- **Claim 1** (`scripts/health-check.sh:55`): add `.bats`; older than the branch.
- **Claim 13** (research doc `:65`): record 015 also matches `jobs`.
- **Claim 16** (`:131`): measured range is about 35 to 67 s.
- **Claim 18** (`:132`): name the second doc.
- **Claim 19** (`:137`): the message has other causes.
- **Claim 20** (commit messages): 138 and 139 lines; not worth a rewrite.

### Unverifiable
- None. Left unverdicted: "It happened twice while writing this change" and "while other loops worked".

The summary counts 3a and 3b as separate verdicts under one claim number; 3a is Verified. By verdict: 13 Verified (3a included), 6 Mostly accurate, 1 Incorrect... **use this line's 13/6/1 plus the header's 20 claims → 21 verdicts is wrong; the exact tally is 14 Verified, 6 Mostly accurate, 1 Incorrect = 21 verdicts over 20 numbered claims.** This replaces the header's Summary line.

## Goal-Alignment Note
- Success criterion (restated verbatim): A code fact-check report in your final message, structured per the code-fact-check skill, with a verdict on every checkable claim in the diff.
- Answered: all six groups in the brief, by execution where possible. The hermeticity lint is clean. The checkout was left unmodified and no probe is still running.
- Out of scope: whole-repo lint and re-timing; the option table's untimed predictions; code quality.
- Escalate: Claim 3b, for a wording fix in two places. No hallucination-log entry is needed, since nothing was fabricated.
