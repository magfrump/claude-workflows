Commit: d6fb1187

# Performance Review: feat/test-run-resume (final confirming pass)

**Scope:** `git diff main...HEAD` at d6fb1187 (scripts/lib/run-log.sh, scripts/test-run-report.sh, scripts/run-tests.sh `--resume` and fold, new tests in test/scripts/run-tests.bats)
**Date:** 2026-12-08
**Based on:** docs/reviews/code-fact-check-report-r1.md, -r2.md, -r3.md (commit d6fb1187). Prior pass docs/reviews/performance-review-2026-12-08.md (5f42828d) and the rubric were read as context only. Probes for this pass ran in `/home/node/.claude/jobs/34c110b8/tmp/perf-final/p.*`, with a copy of the worktree's `test/` tree and scripts. All probes ran in the foreground under `timeout`; none is still running.

## Data Flow and Hot Paths

- **scripts/test-run-report.sh** is a manual, read-only command. The owner runs it after a run stops, or now and then from a second terminal during a multi-hour host run. It reads `.bats/last-run` (138 files in this tree) and the newest run log (up to about 2,850 lines). Its steps:
  - It builds results once, with `run_log_results`: one fold, one sed, one awk, one sort.
  - It counts each file's recorded tests in a single awk pass (lines 99-104).
  - It loops over the files and calls `run_log_count` once per file (line 110). Since d4f0ae69 that call is a bash `while read` loop that tests two regexes on every line. Before, it was one `grep -cE`.
  - For each file that has a failure, it runs `run_log_names` once (memoised, lines 133-140).
  - Path temperature: **cold**. A human runs it by hand.
- **scripts/run-tests.sh `--failed`/`--resume`** runs `test_file_path` (two `realpath` calls) per file. It does this for the whole `last-run` list under `--resume`, then one optional fold and one `run_log_results`, all before bats starts. Path temperature: **cold**. It runs once per invocation, ahead of a run that takes hours.
- `run_log_count` and `run_log_names` are called only by the report. The runner does not call them (grep over `scripts/` and `test/`).
- **Scale:** 2,851 tests in 138 `.bats` files under `test/`. That is 40,417 lines (2.0 MB). The largest file is `test/cc-isolated-functions.bats`, at 3,303 lines.

Measurements for this pass. The host has 16 cores and the load average was 0.8-1.3.

| What | Wall time |
|---|---|
| `run_log_count` over all 138 files, C.UTF-8 (3 runs) | 1.84-1.86 s, total 2851 |
| The same loop under `LC_ALL=C` | 0.91 s |
| The pre-d4f0ae69 `grep -cE` loop over the same files (3 runs) | 0.16-0.18 s, total 2851 |
| One `bats --count` over all files (the runner's `expected`) | 6.92 s |
| `run_log_count` on the largest file / `run_log_names` on it | 0.14 s / 0.24 s |
| Whole `test-run-report.sh`, C.UTF-8 (3 runs)\* | 2.41-2.46 s |
| Whole `test-run-report.sh`, `LC_ALL=C` (3 runs)\* | 1.39-1.43 s |
| `run_log_results` on that 1,200-line log | 0.02 s |
| `test_file_path` × 138 (the `--resume` selection check, 3 runs) | 0.23-0.25 s |

\* The two whole-report rows used a synthetic `last-run` that lists all 138 files and a 1,200-line log. The log has 47 failures spread over the four files Q-429's host run named, including the largest file. This is the shape of the real partial host results.

For comparison, pass 1 measured the report at 6-9 s on a synthetic suite. The fact-check measured 11-17 s on the real suite while the report still started one `bats --count` per file.

## Findings

#### F1: `run_log_count` is now a bash read loop, about 10× slower than the `grep -c` it replaced, but only 1.7 s per report

**Severity:** Informational
**Location:** `scripts/lib/run-log.sh:78-80` (`run_log_count`), `:113-127` (`run_log_names`, its `--count` path), called from `scripts/test-run-report.sh:110`
**Move:** Find the work that moved to the wrong place (per-line regex work moved from grep into the shell) / Count the hidden multiplications (138 files × 40k lines)
**Classification:** Micro (a constant factor per line; complexity is still O(lines)) / Cold path (a report run by hand, nothing calls it in a loop)
**Confidence:** High
**Baseline:** 1.84-1.86 s for the `run_log_count` loop over all 138 files in C.UTF-8. The `grep -cE` loop it replaced took 0.16-0.18 s on the same files. Both were measured in this pass's probe (`perf-final/p.*/probe1.sh`) on 2026-12-08 at load 0.8.

d4f0ae69 replaced `grep -cE -- "$RUN_LOG_TEST_ERE"` with `run_log_names "$1" --count`. That function reads every line of every file in bash, strips CRs, and tests one or two `=~` regexes per line. Over the suite's 40,417 lines, that is about 1.7 s more per report in C.UTF-8 and about 0.75 s more under `LC_ALL=C`.

The cost is linear in total suite lines and stays linear. It does not depend on how far the run has got. It costs no more during a live run than after one.

The change was made for correctness, which is rubric row A13. The ERE missed bats' `fn() { # @test` form and its `(.*)$` tail. The fact-check reports that the new counter matches bats-preprocess on every one of the 2,851 tests in both locales (r2 Claim 8, r3 Claim 11, Verified). An awk or `grep` with both patterns would be faster. But it would bring back exactly the regex-engine differences A13 fixed (invalid UTF-8 handling differs between grep, awk and bash `=~`). So at this scale the trade is correct.

Even with the slowdown, the whole report takes 2.4 s. Pass 1's F1 measured 11-17 s, so the fix round left the report several times faster overall.

**Recommendation:** No change needed before merge. Revisit only if the suite grows by an order of magnitude (about 400k lines), or if something starts running the report in a loop. Then count both patterns in one pass per file with `mapfile` plus a single loop, or store per-file counts at run start (pass 1's F1 option). Either way, keep bash's regex engine for parity with bats.

## Endorsements

- The pass-1 findings hold. The report no longer starts any bats process for per-file totals. Its header's claim that it "runs no bats and no test code" is accurate. [fact-check: r3 Claim 20 — Verified]
- The per-file "have" counts come from one awk pass over the results into `have_of`, read once before the loop. This replaces pass 1's per-file awk (F2, rubric row C10), so that part of the loop is O(N), not O(F×N). [read: scripts/test-run-report.sh:99-119]
- `run_log_count`/`run_log_names` agree with bats-preprocess on all 2,851 tests in both C and C.UTF-8. That correctness is what F1's extra 1.7 s buys. [fact-check: r2 Claim 8 — Verified]
- The failed-name lookup runs `run_log_names` at most once per file that has a failure (`named[$f]` memo), and once per printed failure it does one associative-array lookup. With the Q-429-shaped failure set, that adds well under 1 s. [read: scripts/test-run-report.sh:131-145, scripts/lib/run-log.sh:86-127]
- The runner's `--failed`/`--resume` pre-bats work is linear and cheap. It is one `grep -q`, at most one fold (`mv` over the log), one `run_log_results`, which took 0.02 s on 1,200 lines here, and, under `--resume`, 276 `realpath` forks in 0.23-0.25 s. All of it runs once before a run of hours. [read: scripts/run-tests.sh:237-260, 316-375; scripts/lib/run-log.sh:33-70]

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | `run_log_count` bash read loop: 1.85 s vs 0.17 s for the old `grep -c`, over 138 files and 40k lines | Informational | `scripts/lib/run-log.sh:78-80, 113-127` | High |

## Overall Assessment

The fix rounds improved performance and introduced no new performance problem worth fixing.

- **Pass-1 findings:** F1 (one `bats --count` per file, 11-17 s) and F2 (the per-file awk re-scan) are both fixed. A Q-429-shaped report now takes about 2.4 s in C.UTF-8.
- **The one regression:** `run_log_count` moved from `grep -c` to a bash read loop. Measured, it costs about 1.7 s per report on a cold, hand-run path. It buys exact agreement with bats' own test detection, which the fact-check verified. That is the right trade at 2,851 tests and 138 files.
- **The runner's new pre-bats path:** the fold, `run_log_results` and the per-file `test_file_path` check together cost well under a second, before a run of hours.

No profiling is needed before merge.

Out of scope, pre-existing: `scripts/run-tests.sh:74` says the runner's own `bats --count` "adds about 5 s to a full run". This pass measured 6.9 s at low load. That text is not in this diff.

## Goal-Alignment Note

- **Success criterion:** A markdown report saved to /workspace/.worktrees/wt-test-run-resume/docs/reviews/performance-review-2026-12-08-test-run-resume-final.md, structured per the performance-reviewer skill, first line `Commit: d6fb1187`. Met.
- **Answered:**
  - `run_log_count` was measured, as asked: 1.85 s over the real 138 files against 0.17 s for the old `grep -c`, and 2.4 s for the whole report. Filed as F1, Informational.
  - The pass-1 fixes hold: no bats per file, and a single awk for per-file counts.
  - The fix rounds' new runner path (fold, `run_log_results`, `test_file_path` under `--resume`) was measured and is linear and sub-second.
- **Out of scope:**
  - Correctness of the counts and names. The fact-check verified them; this pass relies on its verdicts.
  - The pre-existing "about 5 s" text in the runner header.
  - The never-pruned logs, which override row C7 covers. This diff does not make them worse in kind.
- **Escalate:** none.
- **Questions/Decisions:** none. F1 needs no action before merge.
