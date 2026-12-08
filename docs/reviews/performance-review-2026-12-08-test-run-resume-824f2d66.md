Commit: 824f2d66

# Performance Review: feat/test-run-resume (confirming pass after 8d2abc86)

**Scope:** `git diff main...HEAD` at 824f2d66 (scripts/lib/run-log.sh, scripts/test-run-report.sh, scripts/run-tests.sh `--resume` and fold, new tests in test/scripts/run-tests.bats). The focus is what 8d2abc86 changed: the verdict order, the report's label, and the report's counts.
**Date:** 2026-12-08
**Based on:** docs/reviews/code-fact-check-report-r1.md, -r2.md, -r3.md (all `Commit: 824f2d66`; Stage 1 found 0 Incorrect claims). The prior pass, docs/reviews/performance-review-2026-12-08-test-run-resume-4ad9bf7c.md, was read as context only. Its F1 (the per-failing-file name lookup) and `run_log_count`'s speed are covered by rubric row C17 (Won't-Fix) and are not re-filed.

Probes ran in `/home/node/.claude/jobs/34c110b8/tmp/perf5/p.LlB8m5/`. They used `git archive` copies of `scripts/` and `test/` at 824f2d66 (`new`, 138 files, 2,852 tests) and 4ad9bf7c (`old`, 138 files, 2,851 tests). The fixture generator is the prior pass's `mk.sh`, unchanged. Every probe ran in the foreground under `timeout`. Afterwards `ps` showed no bats or sleep processes left. `/workspace/.bats` was not touched. Host: 16 cores, load average 0.3-1.0. Times are in C.UTF-8.

## Data Flow and Hot Paths

8d2abc86 made three performance-relevant changes:

1. **`run_log_verdict`'s order** (`scripts/lib/run-log.sh:74-80`). Before, the line count was compared first, and the `grep -q` for `status-filtered missed` ran only when the counts matched. Now the grep runs first, on every call, and the count compare runs only when nothing is unresolved. The work is the same: one `wc -l <<<` and at most one `grep -q <<<` over `results`. What changed is when the grep runs. A partial log now always pays for one grep over the whole of `results`, which it skipped before. The new `RUN_LOG_COUNT_RE` (`:73`) is a bash regex match on a short string.
2. **The report's label** (`scripts/test-run-report.sh:75-78`). A `case` on `state:next` became two `[[ ]]` tests on values already computed. It adds no process.
3. **The report's counts** (`scripts/test-run-report.sh:66-71`). There are still three `count_state` calls, each one awk over `results`. Only their regexes changed.

The new test (`test/scripts/run-tests.bats:762`) adds one report call and two runner calls to the suite.

Path temperature: **cold** for all of these.
- The report is run by hand, after a run stops or now and then during a run of hours.
- The runner's `--failed`/`--resume` checks run once per invocation, before bats starts.
- Nothing calls any of them in a loop.

Data size: the real suite has 2,852 tests, so `results` is about 385 KB.

Fixtures:
- **resumed:** the previous log holds the first 1,200 tests. The newest log holds those 1,200 as `status-filtered missed` lines plus the rest.
- **unresolved:** the same, with the previous log removed.
- **short + unresolved:** the unresolved fixture with its last 500 lines dropped. This is A18's case, the rubric row 8d2abc86 fixed by testing for unresolved lines before the count.
- **partial:** the resumed fixture with its last 500 lines dropped.

| What | 824f2d66 | 4ad9bf7c |
|---|---|---|
| `run_log_results`, per call (10 calls), resumed / unresolved / partial | 37 / 38-39 / 31-33 ms | 37 / 38-39 / 32 ms |
| `run_log_verdict` in `$(...)`, per call (100 calls), resumed (complete) | 11.5 ms | 11.3 ms |
| same, unresolved | 11.4-11.5 ms (one first run at 42 ms, not repeated in 3 reruns) | 11.4-12.0 ms |
| same, short + unresolved | 10.0 ms (`unresolved`) | 7.5 ms (`partial`, the A18 wrong answer) |
| same, partial | 9.7 ms | 6.9 ms |
| Whole report, resumed (3 runs) | 4.61-4.63 s (one at 7.7 s) | 4.53-4.56 s |
| Whole report, unresolved | 3.25-3.26 s (one at 6.4 s) | 3.24-3.27 s |
| Whole report, short + unresolved | 3.05-3.08 s | 3.02-3.07 s (one at 6.2 s) |
| Whole report, partial | 4.29-4.35 s | 4.25-4.29 s |
| Runner `--resume`, complete (exits 0 before bats) | 71-74 ms | 70-72 ms |
| Runner `--resume`, unresolved (exits 1) | 66-70 ms | 66 ms |
| Runner `--resume`, short + unresolved (exits 1) | 59-60 ms | not run: old code would start bats on the real suite |
| Runner `--failed`, short + unresolved / partial (exit 1) | 62-63 / 67-71 ms | 60-66 / 64-66 ms |
| New test alone (`bats --filter 'a log both short'`) | 0.37 s | (did not exist) |
| All 12 `resume\|report`-matching tests in run-tests.bats | 3.4 s | not timed |

Both trees show the same occasional run about 3 s slower than the rest (7.7, 6.4 and 6.2 s). That is host noise. The prior pass saw the same, with one outlier at 7.67 s.

## Findings

No findings.

## Endorsements

- The new order costs a partial log about 3 ms more per `run_log_verdict` call: 9.7 ms against 6.9 ms on 2,352 results, because the `grep -q` now always scans `results`. The verdict runs once per runner invocation and once per report. A complete log, the case where the grep already ran, is unchanged at about 11.5 ms. [read: scripts/lib/run-log.sh:73-80; probe t6.sh] [fact-check: r1 Claim 7 — Verified]
- The report's new label adds no measurable time. Whole-report times on all four fixtures are within 0.1 s of 4ad9bf7c's, for example 4.29-4.35 s against 4.25-4.29 s on the partial fixture. The three `count_state` calls are the same awk as before with different regexes. [read: scripts/test-run-report.sh:63-87; probe t3.sh] [fact-check: r1 Claims 23, 24 — Verified]
- The runner's pre-bats path is unchanged: 59-74 ms in every mode and fixture, against 60-72 ms on 4ad9bf7c. On the short + unresolved log, `--resume` now exits 1 in 60 ms. Before, it would have started bats on a run that could never be finished. [read: scripts/run-tests.sh:288-352; probe t4.sh] [fact-check: r1 Claim 29 — Verified]
- `run_log_results` costs the same in both trees, 31-39 ms per call on these fixtures. 8d2abc86 changed only comments around it. [read: scripts/lib/run-log.sh:46-60; probe t6.sh]
- The new test takes 0.37 s alone. It parks no `sleep` and starts no background run. [read: test/scripts/run-tests.bats:762-781; probe suite1.out]

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| — | No findings | — | — | — |

## Overall Assessment

8d2abc86 introduced no performance problem.

- **Verdict order:** testing for unresolved lines first costs a partial log about 3 ms per verdict, at most twice per invocation and per report. In exchange, the A18 case gets the right answer.
- **Label and counts:** the report's label and count changes add no process and no measurable time. All four report fixtures time within noise of 4ad9bf7c.
- **Runner:** its pre-bats path is unchanged at 59-74 ms.
- **New test:** it adds 0.37 s to run-tests.bats.

Nothing new turned up. The report's dominant costs, about 1.7 s for per-file counts and 2.4 s for the failed-name lookup at 52 files with a failure, predate this round and are covered by C17. No profiling or benchmarking is needed before merge.

## Goal-Alignment Note
- Success criterion (restated verbatim): A markdown report at /workspace/.worktrees/wt-test-run-resume/docs/reviews/performance-review-2026-12-08-test-run-resume-824f2d66.md, structured per the performance-reviewer skill, first line `Commit: 824f2d66`.
- Answered: yes — 8d2abc86's verdict order, label and count changes were measured against 4ad9bf7c on four real-suite fixtures; no findings.
- Out of scope: report speed (`run_log_count` and the per-failing-file name lookup), covered by C17's Won't-Fix; correctness, covered by the Stage 1 fact-checks; never-pruned logs, override row C7.
- Escalate: nothing
- Decisions I made: did not run old code's `--resume` on the short + unresolved fixture, because it would start bats on the copied real suite; the old answer (`partial`) is shown by `run_log_verdict` alone.
