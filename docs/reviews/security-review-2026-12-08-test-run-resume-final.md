Commit: d6fb1187

# Security Review: feat/test-run-resume (final confirming pass)

**Scope:** branch diff `git diff main...HEAD` at d6fb1187 (scripts/run-tests.sh, scripts/lib/run-log.sh, scripts/test-run-report.sh, test/scripts/run-tests.bats, test/skills/eval-helpers-gating.bats, guides/test-hermeticity.md, docs/working/questions.md, docs/working/questions-archive.md). docs/reviews/ is context only.
**Date:** 2026-12-08
**Based on:** Stage 1 code-fact-check (merged from three replicates at d6fb1187: the fixes hold); prior pass `docs/reviews/security-review-2026-12-08.md` (5f42828d) and rubric `docs/reviews/code-review-rubric-2026-12-08-feat-test-run-resume.md`; threat model `git show main:docs/constraints.md` S1/H1.

**User goal:** Get a comprehensive code review of branch feat/test-run-resume before merging it to main.

## Trust Boundary Map

```
B1: [.bats/last-run file list]              → [--resume: -e, then test_file_path (realpath -e, under test/), run-tests.sh:349-365] → [bats exec, run-tests.sh:557]
B2: [newest run log + prev-log (named in last-run)] → [lock held; run_log_folded → mktemp in .bats/ → chmod --reference → mv, run-tests.sh:320-328] → [log bats' --filter-status reads; --failed/--resume gate checks]
B3: [.bats/last-run + run logs, read unlocked] → [test-run-report.sh: run_log_results, numeric regex guards, bash assoc arrays] → [operator terminal / "Next:" advice]
B4: [.bats/lock state]                       → [report's `flock -n "$RUN_LOCK" true`, test-run-report.sh:59-62] → [a run-tests.sh starting concurrently]
B5: [test files named in last-run (any path)] → [run_log_names / run_log_count: pure-bash line read + regex, run-log.sh:113-127] → [report's per-file totals and failed-test names]
B6: [argv: --resume/--failed/category/FILE]  → [mutual-exclusion checks, run-tests.sh:199-213] → [mode selection]
```

Input sources:

```
S1: argv to run-tests.sh / test-run-report.sh   — request-time    — trusted (same-uid operator/loop); validated for shape
S2: .bats/last-run (expected=, prev-log=, files) — runtime-mutable — UNTRUSTED toward exec (bats file args) and arithmetic
                                                   ([[ -eq ]], $(( ))); trusted for display only. Honest-slip reach: a checkout
                                                   copied or moved with its gitignored .bats/
S3: run-log contents (bats-written lines)        — runtime-mutable — UNTRUSTED toward the fold output (gate evidence for --failed);
                                                   display-only in the report
S4: run-log file names                           — runtime-mutable — path construction under RUN_LOG_DIR only
S5: test-file contents under test/               — code in checkout — same trust as the branch (H1 interim exception)
S6: REPO_ROOT / TEST_DIR (pwd -P of script dir)  — deploy-time     — trusted
```

What enters: `--resume` executes the file list read back from `.bats/last-run` (S2), now through the same realpath/under-`test/` check as FILE arguments. The runner rewrites the newest log in place from two logs (S3) while holding the lock. The report reads S2/S3 unlocked and, since the fix round, reads test files with a pure-bash regex scan instead of starting `bats --count` on each. The fix rounds narrowed every boundary; none was widened.

## Findings

#### F1: The report prints "Every test passed." (verdict "ended") for a log whose results are all unresolved `status-filtered missed` lines

**Severity:** Informational (correctness of a display tool; owned by the Stage 1 fact-check)
**Location:** `scripts/test-run-report.sh:81-95, 150-156`
**Boundary:** B3
**Move:** #3 (error path), #5 (invert: what the "all passed" branch fails to exclude)
**Confidence:** High (executed)

`complete` counts unresolved lines as recorded, and the final `else` branch prints "Every test passed." whenever `failed` is 0, without checking `unresolved`. Executed in a scratch repo: a resumed log holding two `status-filtered missed` lines whose prev-log is gone prints `Recorded 2 of 2 tests: 0 passed, 0 failed, 2 skipped by --failed/--resume with no earlier result, 0 without a result`, then `Every test passed.` with zero tests passed. With a failure elsewhere it instead suggests `--failed`, which `run-tests.sh:341-345` refuses for exactly this log. Honest-slip reach: deleting old run logs by hand. The runner's gate is unaffected: `--failed` fails closed. Only the report's last line misleads, and the count line above it carries the truth. This is the same report-output mismatch the Stage 1 fact-check found; it is recorded here because Q-429 now asks the owner to send the report back as the run's evidence, which brings the C8 override's revisit trigger ("if anything gates on the report's output") closer. It is not a security finding in itself.

**Recommendation:** When `unresolved > 0`, print a "Next:" line naming a full run (as `--failed`'s refusal does) instead of "Every test passed." or the `--failed` hint.

#### F2: "TERM its process group" advice targets the caller's own group when the run was started without job control

**Severity:** Informational
**Location:** `scripts/test-run-report.sh:149`, `docs/working/questions.md:166`, `guides/test-hermeticity.md:144`
**Boundary:** B3
**Move:** #5 (what does the advice cover besides the run?)
**Confidence:** Medium (read-static; depends on how the run was launched)

`kill -TERM -- -<pgid>` with the pgid from `ps -o pgid= -p <bats pid>` stops only the run when the run is an interactive-shell job, which is the Q-429 case: the host terminal gives the job its own group. From a non-interactive shell (a script, a loop's Bash tool call without its own group), bats shares the caller's process group, and the same command also TERMs the caller and anything else in that group. This is availability of same-uid processes, it needs an operator to follow the printed advice in that context, and the tests start runs under `timeout`, which makes its own group. No action needed for Q-429.

**Recommendation:** Optional: add "(the run's own group: check it is not your shell's, `ps -o pgid= -p $$`)" to the advice, or leave as is.

#### F3: A hand-written `.bats/last-run` or planted run log still steers the fold and the report (out of scope)

**Severity:** Informational, out of scope (constraints S1)
**Location:** `scripts/run-tests.sh:309-328`, `scripts/lib/run-log.sh:33-53`
**Boundary:** B1, B2
**Move:** #1 (runtime-mutable ⇒ compromise-reachable)
**Confidence:** High

Unchanged from the prior pass's F6: same-uid code that deliberately writes `prev-log=../..` or plants `passed` lines can make the fold record a pass for a test that never ran. This needs a deliberately hostile loop or planted files, so it is out of scope (constraints S1). It is not counted toward any HALT.

## Untested bypass candidates

Guardrails in scope: the `--resume` file check (B1, new since pass 1), the fold's precondition and cleanup (B2), the numeric guards on `expected` (B3), and the argv exclusions (B6). Each candidate below was traced or executed:

- `last-run` entry under another checkout's `test/` (copied checkout): **executed** via the branch's test "--resume refuses a .bats/last-run that names a file outside test/" (9/9 new tests pass at d6fb1187). Refused with exit 1. Prior F1 holds as fixed.
- `last-run` entry that is a symlink inside `test/` pointing outside: traced. `realpath -e` resolves it before the prefix check (`run-tests.sh:248-251`), so it is refused.
- Checkout moved (old paths gone): traced. Each entry fails `-e` and is left out with a warning; with none left, exit 1 at `:361-364`. Fails closed.
- Relative entry in `last-run`: traced. `-e` resolves it against the cwd, `test_file_path` against REPO_ROOT. The mismatch can only drop an entry with a warning or refuse with exit 1; it never runs a file outside `test/`. The runner never writes relative entries, so only a hand edit reaches this.
- `expected=` holding `a[$(cmd)]` or two lines: traced. Every `-eq`/`-ne`/`$(( ))` use is behind `^[0-9]+$` (`run-tests.sh:338, 351`; `test-run-report.sh:84, 94`), and bash `=~` anchors to the whole string, so nothing reaches arithmetic evaluation. `recorded`, `have` and `unresolved` come from `wc`/awk counts.
- Fold write failure: **executed**. The output went to `/dev/full` under `set -euo pipefail` with the branch's trap. The script exited 2, the log's sha1 was unchanged, and no `fold.*` file was left in `.bats/`. `chmod --reference` on a 0644 log gave the temp file 0644 (executed). Prior F2 holds as fixed.
- Empty prev-log (R3): **executed** via the branch's test "a resume whose previous log is empty …". `FILENAME == ARGV[1]` cannot be mistaken for an awk `var=value` operand, because both paths are absolute and start with `/`.
- `--resume --failed`, `--resume --fast`, `--resume FILE`: executed (test 4). All exit 2.

No candidates remain untested.

## Endorsement Claims

- **Claim:** `--resume` passes to bats only paths that `test_file_path` resolved with `realpath -e` to under `$(realpath -e "$TEST_DIR")/`, and it exits 1 for any `last-run` entry that exists but fails that check.
  **Location:** `scripts/run-tests.sh:237-254, 349-365`
  **Evidence:** executed
  **Verified:** read both units in full; ran `bats --filter 'resume|test-run-report|previous log is empty' test/scripts/run-tests.bats` in the worktree: 9/9 ok, including the outside-`test/` refusal.
  **Not verified:** the `collect_tests` category filter between `candidates` and `files` on a resume run whose files changed their `@category` tag since the run.
  **route: code-fact-check**

- **Claim:** A failed fold write leaves the run log byte-identical and removes its temp file, and a successful fold keeps the log's mode.
  **Location:** `scripts/run-tests.sh:320-328`
  **Evidence:** executed
  **Verified:** probe script mirroring the block (`set -euo pipefail`, same trap, `run_log_folded` to `/dev/full`): rc 2, sha1 unchanged, no `fold.*` left; `chmod --reference` copied mode 644.
  **Not verified:** an end-to-end `run-tests.sh --resume` on a full disk, and a SIGTERM arriving between `mktemp` and `trap`.

- **Claim:** test-run-report.sh starts no bats and runs no code from the test files it reads. Per-file totals and names come from `run_log_names`'s `read -r` loop and bash regex match.
  **Location:** `scripts/test-run-report.sh:97-156`, `scripts/lib/run-log.sh:113-127`
  **Evidence:** read-static
  **Verified:** read both files in full. The only commands with a test-file path argument are `[[ -f ]]` and the input redirect `done < "$1"`. The prior pass's `bats --count` call is gone.
  **Not verified:** whether `printf -v hex -- '-%02x' "'$char"` behaves the same under a non-UTF-8 host locale. This affects names only, not execution.
  **route: code-fact-check**

- **Claim:** In the diff, untrusted S2/S3 values reach subprocesses only as argv elements or awk data, never as awk program text or shell-reparsed strings.
  **Location:** `scripts/lib/run-log.sh:42-68`, `scripts/test-run-report.sh:76, 103, 144`, `scripts/run-tests.sh:486`
  **Evidence:** read-static
  **Verified:** every awk program is a single-quoted literal. The only `-v` is `count_state`'s pattern, which takes constants. `awk -v f=` from pass 1 is gone. There is no `eval` or `sh -c` in the diff.
  **Not verified:** `sed '1,2d' "$LAST_RUN"` lines carrying a NUL or a newline inside a path (which the runner cannot write).

## Primitive sweep

Primitive: process exec with file-path arguments
| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `scripts/run-tests.sh:557` `exec bats … "${files[@]}"` (resume path) | S2 | `-e` + `test_file_path` (realpath under test/) + `@category` | cleared: prior F1 fixed (executed) |
| `scripts/run-tests.sh:557` (FILE / full-run path) | S1, S5 | `test_file_path` / `find "$TEST_DIR"` | cleared: same check, refactored into a function |
| `scripts/run-tests.sh:546` `bats --count "${files[@]}"` | S2 (resume), S5 | as above | cleared: same file set as :557 |
| `scripts/test-run-report.sh` (former `bats --count "$f"`) | S2 | n/a | removed in the fix round; the report now reads files with bash only |

Primitive: file write / rename
| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `scripts/run-tests.sh:322-327` mktemp, chmod --reference, mv over the log | S3, S4 | lock held; tmp outside the log dir; EXIT trap | cleared: prior F2 fixed (executed) |
| `scripts/run-tests.sh:547-551` write `last-run` | S5 | lock held | cleared: unchanged |

Primitive: arithmetic evaluation of read values (`[[ -eq ]]`, `$(( ))`)
| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `scripts/run-tests.sh:338, 351` `expected` | S2 | `^[0-9]+$` first | cleared |
| `scripts/test-run-report.sh:84, 94` `expected` | S2 | `^[0-9]+$` first | cleared |
| `scripts/test-run-report.sh:93, 112-114`, `run-tests.sh:343` counts | wc/awk output | numeric by construction | cleared |

Primitive: awk with interpolated values
| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `scripts/test-run-report.sh:76` `-v s="$1"` | constants | n/a | cleared |
| `scripts/lib/run-log.sh:42-52, 65-67`; `run-tests.sh:486`; `test-run-report.sh:103, 144` | S2/S3 as data | static program text | cleared; prior F5 (`-v f=`) fixed by removal |

Primitive: shell re-parse (`eval`, `sh -c`): none in the diff.

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| 1 | Report says "Every test passed." for a log of unresolved missed lines | Informational (fact-check owns) | B3 | `scripts/test-run-report.sh:150-156` | High (executed) |
| 2 | Process-group TERM advice hits the caller's group without job control | Informational | B3 | `scripts/test-run-report.sh:149` | Medium |
| 3 | Hand-written last-run/log steers fold and report | Informational, out of scope (constraints S1) | B1, B2 | `scripts/run-tests.sh:309-328` | High |

## Overall Assessment

The two fix rounds hold, and they introduced no new security surface. Prior F1, the `--resume` exec of `last-run`'s list with only an existence check, is fixed. Every entry now goes through the same realpath and under-`test/` check as FILE arguments, and the branch's test exercises the copied-checkout case (executed). Prior F2, the leftover temp file and the 0600 mode, is fixed (executed), and prior F5, `awk -v` on paths, was removed. The fix round also took away the report's last exec primitive, since it no longer starts `bats --count`. Every arithmetic use of `expected` is behind a digits-only guard. The R3 fix (`FILENAME == ARGV[1]`) is sound for the absolute paths it receives. What remains is Informational. F1 is a display-correctness item the fact-check already owns, but it deserves a fix before Q-429's report is used as the run's evidence. F2 is optional wording. F3 is out of scope under S1. No HALT pattern matched. Endorsements 1 and 2 are executed; 3 and 4 are read-static with their next unread hop named, so this is no findings at Medium or above within the code paths read, with endorsement claims 3 and 4 pending execution verification.

## Goal-Alignment Note

- **Success criterion:** A markdown report at `/workspace/.worktrees/wt-test-run-resume/docs/reviews/security-review-2026-12-08-test-run-resume-final.md`, structured per the security-reviewer skill, with first line `Commit: d6fb1187`.
- **Answered:** Yes. Confirming pass over `main...HEAD` at d6fb1187. The prior security fixes hold (executed). Nothing the fix rounds introduced rises above Informational.
- **Out of scope:** hostile-author steering of `.bats/` (F3, constraints S1). Won't-Fix rows C8, C11 and C12 were not re-raised, because the code under them did not change in a way that makes them worse. F1 is cross-referenced to the fact-check, not re-owned.
- **Escalate:** none (no HALT pattern matched).
- **Decisions:** the owner decides whether to fix F1's report line before Q-429's host run (recommended, small). F2 is optional.
