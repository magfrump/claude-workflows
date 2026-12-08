Commit: 4ad9bf7c

# Performance Review: feat/test-run-resume (confirming pass after fe6e2ec7)

**Scope:** `git diff main...HEAD` at 4ad9bf7c (scripts/lib/run-log.sh, scripts/test-run-report.sh, scripts/run-tests.sh `--resume` and fold, new tests in test/scripts/run-tests.bats), focused on what fe6e2ec7 changed
**Date:** 2026-12-08
**Based on:** docs/reviews/code-fact-check-report-r1.md, -r2.md, -r3.md (all `Commit: 4ad9bf7c`). The prior pass, docs/reviews/performance-review-2026-12-08-test-run-resume-final.md (d6fb1187), was read as context only; its F1 (`run_log_count`'s speed) is rubric row C17, Won't-Fix, and is not re-filed.

Probes ran in `/home/node/.claude/jobs/34c110b8/tmp/perf4/p.QIHp9X/`, on `git archive` copies of `scripts/` and `test/` at 4ad9bf7c (`new`) and d6fb1187 (`old`). Every probe ran in the foreground under `timeout`; `ps` afterwards showed none still running. `/workspace/.bats` was not touched. Host: 16 cores, bash 5.2.15, mawk, load average 0.5-0.8.

## Data Flow and Hot Paths

What fe6e2ec7 changed, for performance:

1. **`run_log_verdict`** (`scripts/lib/run-log.sh:71-77`), new. It takes the whole `results` string as `$1` (a function argument, so no exec and no ARG_MAX limit), counts its lines with `wc -l <<<`, and, only when the count matches, runs one `grep -q <<<`. It is called once by the runner (`run-tests.sh:322`) and once by the report (`test-run-report.sh:75`), each time inside `$(...)`.
2. **`run_log_files` as a process substitution** inside `run_log_results` (`run-log.sh:58`). Before, awk read `.bats/last-run` itself and skipped two lines with `FNR > 2`. Now a `sed '1,2d'` in a process substitution feeds it. That is one more fork per call, over a file of about 140 lines.
3. **The report's extra `count_state`** (`test-run-report.sh:144`). It runs only in the `unresolved` branch: one awk over `results`.
4. **The runner's `unresolved` grep** (`run-tests.sh:325`). Before, it ran only under `--failed` after the count check. Now it runs for both modes: one `grep -c` over `results`.

Path temperature: **cold** for all four.
- The report is run by hand, after a run stops or now and then during a multi-hour host run.
- The runner's `--failed`/`--resume` checks run once per invocation, before bats starts a run that takes hours.
- Nothing calls any of them in a loop.

Data size: the real suite, 138 files and 2,851 tests. `results` at that size is about 385 KB. Each here-string of it is therefore larger than a pipe buffer, which bash 5.2 hands to the command through a temporary file.

Fixture: the real files and names. The previous log holds the first 1,200 tests, with 48 failed. The newest log holds those 1,200 as `status-filtered missed` lines plus the other 1,651 results. Folded, that gives 81 failures in 52 files. An "unresolved" copy removes the previous log.

| What (C.UTF-8) | 4ad9bf7c | d6fb1187 |
|---|---|---|
| `run_log_results` on the resumed fixture, per call (3 × 10 calls) | 36.6-38.4 ms | 36.5-37.4 ms |
| Its output, same fixture, old and new lib | md5 6492741f | md5 6492741f (identical) |
| `run_log_verdict` on 2,851 results, per call (10 and 100 calls) | 11-12 ms | (did not exist) |
| Whole report, complete log, 81 failures in 52 files (3 runs) | 4.46-4.55 s | 4.59-4.73 s (one outlier at 7.67 s) |
| Whole report, unresolved log (3 runs) | 3.21-3.38 s | 3.20-3.37 s |
| Runner `--resume`, complete log (fold + checks, exits 0 before bats) | 71-74 ms | 56-57 ms |
| Runner `--resume`, unresolved log (exits 1 before bats) | 66-68 ms | 52-53 ms (exit 0, the R4 wrong answer) |
| Runner `--failed`, unresolved log (exits 1 before bats) | 70-72 ms | not timed |

Breakdown of the report, same fixture:
- `run_log_count` over all 138 files: 1.67 s (C17).
- `run_log_names` over the 52 files that have a failure: 2.38 s.
- `run_log_names` over all 138 files: 3.20 s. That is the worst case, where every file has a failure.

## Findings

#### F1: The report's failed-name lookup grows with the number of files that have a failure (2.4 s at 52 files, about 3.2 s at all 138), which the prior pass did not measure

**Severity:** Informational
**Location:** `scripts/test-run-report.sh:121-136` (one `run_log_names` per file with a failure), `scripts/lib/run-log.sh:119-133`
**Move:** Ask "what's the size of N?" / Count the hidden multiplications
**Classification:** Micro (a bash read loop per line of each file with a failure; still linear in the lines of those files) / Cold path (a report run by hand)
**Confidence:** High
**Baseline:** 2.38 s for `run_log_names` over the 52 files that have a failure, and 4.46-4.55 s for the whole report at 81 failures in 52 files. Both were measured in this pass's probe (`perf4/p.QIHp9X/t5.sh`, `t3.sh`) on 2026-12-08 at load 0.5-0.8.

The prior pass measured the report at 2.4 s on a Q-429-shaped failure set, with 47 failures in 4 files. Its endorsement said the name lookup "adds well under 1 s" for that shape. The lookup is memoised per file but costs one full bash read-and-encode pass per file that has a failure. So its cost follows how many files fail, not how many tests fail.

With failures spread over 52 files, the report takes about 4.5 s. If every file had a failure, add roughly 0.8 s more, for about 5.3 s. That case is a broken environment, such as a missing tool or confinement, rather than a normal run.

Nothing in fe6e2ec7 changed this path. Old and new trees take the same time. It is the same class of cost as C17: report speed on a cold, hand-run path, bought for exact name parity with bats.

**Recommendation:** No change before merge, and no new rubric row needed: C17's Won't-Fix reasoning covers it. If it is ever revisited, one mapfile pass per file that records count and names together would let the count loop and the name lookup share a single read.

## Endorsements

- `run_log_results` returns the same output after `run_log_files` became a process substitution (identical md5 on the resumed fixture, old and new lib), and it takes the same time, about 37 ms per call on 2,851 tests. The extra `sed` fork is lost in the noise. [read: scripts/lib/run-log.sh:52-65; probe t1.sh/t2.sh] [fact-check: r2 Claim 6, r1 Claim 10 — Verified]
- `run_log_verdict` is O(results) and costs about 11-12 ms per call on 2,851 results: one `wc -l` and at most one `grep -q`, each over a here-string. Runner and report each call it once. [read: scripts/lib/run-log.sh:71-77, scripts/run-tests.sh:321-329, scripts/test-run-report.sh:65-80]
- Moving the verdict and the `unresolved` count onto both modes adds about 15 ms to the runner's pre-bats path (71-74 ms against 56-57 ms), once per invocation, before a run of hours. In exchange the runner now refuses an unresolved log, where before it said "nothing to resume". [read: scripts/run-tests.sh:294-362; probe t4.sh] [fact-check: r1 Claim 11a — Verified]
- The report's new `count_state '^status-filtered missed$'` runs only in the `unresolved` branch, at most once. The unresolved report's time did not change (3.21-3.38 s against 3.20-3.37 s). [read: scripts/test-run-report.sh:67, 139-149]
- The report still starts no bats process for its totals. [fact-check: r3 Claim 17 — Verified]

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | Failed-name lookup grows with the number of files that have a failure: 2.4 s at 52 files, report 4.5 s; not changed by fe6e2ec7 | Informational | `scripts/test-run-report.sh:121-136` | High |

## Overall Assessment

fe6e2ec7 introduced no performance problem.

- **The three changes asked about:**
  - `run_log_verdict` costs about 12 ms per call.
  - `run_log_files` as a process substitution left `run_log_results` byte-identical and just as fast.
  - The report's extra `count_state` runs only in the `unresolved` branch, and that report's time did not move.
- **Runner:** its pre-bats path grew by about 15 ms on a cold path, which buys the R4 correctness fix.
- **Report:** its time is unchanged, old against new.

The only new observation is F1. The failed-name lookup scales with the number of files that have a failure, to about 4.5-5.3 s when failures are widespread. It predates the fix round, sits on a cold, hand-run path, and C17's Won't-Fix reasoning covers it.

No profiling or benchmarking is needed before merge.

## Goal-Alignment Note

- **Success criterion:** A markdown report saved to /workspace/.worktrees/wt-test-run-resume/docs/reviews/performance-review-2026-12-08-test-run-resume-4ad9bf7c.md, structured per the performance-reviewer skill, first line `Commit: 4ad9bf7c`. Met.
- **Answered:**
  - What fe6e2ec7 changed, measured against d6fb1187 on the real 138 files and 2,851 tests:
    - `run_log_verdict` costs 11-12 ms per call.
    - `run_log_files` as a process substitution gives identical output at the same speed (about 37 ms per call).
    - The report's extra `count_state` adds nothing measurable.
    - The runner's pre-bats path is up about 15 ms.
  - One Informational finding, F1: the failed-name lookup grows with the number of files that have a failure. It predates the fix round and is covered by C17's reasoning.
- **Out of scope:**
  - Correctness of the verdict, the fold and the names. The fact-check reports at 4ad9bf7c cover them.
  - `run_log_count`'s speed, which is C17, Won't-Fix.
  - The never-pruned logs, which override row C7 covers.
- **Escalate:** none.
- **Questions/Decisions:** none. F1 needs no action before merge.
