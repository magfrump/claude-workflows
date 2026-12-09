# Performance Review — post-hoc review of hand merge f975ba97cb2c (test-run --resume), pass 1

**Scope:** `git diff f975ba97cb2c^1 f975ba97cb2c -- scripts test guides docs/working/questions.md` (scripts/lib/run-log.sh, scripts/run-tests.sh, scripts/test-run-report.sh, test/scripts/run-tests.bats, test/skills/eval-helpers-gating.bats, guides/test-hermeticity.md, the Q-429 hunk). Those files are unchanged between the merge and HEAD (`git diff --stat f975ba97cb2c HEAD -- scripts test guides` touches only other test files).
**Date:** 2026-12-09
**Based on:** docs/reviews/code-fact-check-report-2026-12-09-post-hoc-test-run-resume-p1.md (k=1: 33 claims, 30 Verified, 0 Incorrect)
**Delivery mode:** self-read; every measurement below was run under `timeout` in scratch dirs under /tmp/tmp.UhaCgjNUD4/2026-12-09-post-hoc-review-test-run-resume/perf/, no network, no live claude; no process left running (checked with `ps -ef`).

## Data Flow and Hot Paths

Every path in the diff is **cold**: a developer-invoked CLI (or a health-check step) that runs once per test run, in front of a suite that takes hours on the host.

- `scripts/run-tests.sh --resume` / `--failed` (run-tests.sh:288-354): takes the lock, reads `.bats/last-run`, folds the newest log over `prev-log` in place (run_log_folded, one awk pass over two files), computes results and verdict (run_log_results, run_log_verdict), then for `--resume` re-validates each last-run file with `test_file_path` (two `realpath` forks per file) and execs bats with `--filter-status missed`. The runner's existing serial `bats --count` (run-tests.sh:527) still runs before the exec (Defer override, not re-filed).
- `scripts/test-run-report.sh`: one run_log_results, three `awk | wc` counts, one awk per-file tally, then per selected file `run_log_count` (bash read loop) and per failing file `run_log_names` (bash read loop plus run_log_encode). That is C17 (Won't-Fix), not re-filed.
- Sizes: N = number of tests (2853 in 138 files at this commit, counted with run_log_names over test/**/*.bats); a run log has at most one line per test plus bats' carried status-filtered lines; F = 138 files. Nothing grows with anything but the suite, except the count of run logs (never pruned; override, not re-filed).

Measured on a synthetic but realistic fixture (the real 138 files and their real encoded test names; a stopped run log holding 60% of tests, a resume log holding status-filtered missed lines for those plus results for half the rest, 48 failures spread over many files):

| Step | Time |
|---|---|
| run_log_folded (2 logs, 2853 names) | 0.004 s |
| run_log_results (fold + sed + awk + sort, 2282 result lines) | 0.058 s |
| run_log_verdict | 0.015 s |
| scripts/test-run-report.sh end to end | 4.87 s |
| run_log_count over all 138 files | 1.92 s |
| run_log_names over all 138 files | 3.60 s |

bats side, measured on 138 synthetic files x 21 trivial tests (2898 tests): a full run 42.2 s; `bats --filter-status missed` with nothing left 3.74 s; `bats --count` 3.03 s. So a resume's fixed overhead from handing bats every last-run file is a few seconds, against an hours-long run.

New tests: the 12 tests matching resume/report/resumed/"short and" in test/scripts/run-tests.bats ran in 3.8 s wall clock together (`bats --filter ... test/scripts/run-tests.bats`, rc 0). Their waits are bounded polls (`wait_for`, `wait_unlocked`: 100 x 0.1 s), and the hung fixture runs under `timeout -s TERM 60`, which the test TERMs at once.

## Findings

No findings.

Candidates examined and not filed, with why:

- **Double fold in the runner** (run-tests.sh:301-310 folds the log in place, then run-tests.sh:312 `run_log_results` folds it again against prev). Measured 0.004 s per fold; Micro x Cold, below Informational in practice. Not filed.
- **Per-file `grep -qxF "$f" <<< "$failed_files"`** (run-tests.sh:469-474): O(F x failing files), ≤138 forks. This diff changed only where `failed_files` comes from (run-tests.sh:467); the loop existed before the merge. Not filed.
- **`--resume` hands bats every last-run file, not just the ones with tests left** (run-tests.sh:327-339, 538). bats then preprocesses every file and each `bats-exec-file` scans the whole test list. Measured 3.74 s for 138 files with nothing left. Narrowing would drop the status-filtered lines the fold relies on to keep the chain a complete record. Not filed.
- **Report cost**: 4.87 s measured here, against the 2.4 s C17 recorded. That is C17 (Won't-Fix: exactness over speed for a by-hand report). The cost is bounded: the per-failing-file name lookup is capped by F (all 138 files: 3.60 s), and the per-file count by F (1.92 s). Not re-filed; see the Overall Assessment.

## Endorsements

- The fold and results pipeline is linear in log size: one awk pass over prev and log (run-log.sh:33-43), one sed, one awk keyed by a hash of wanted files (run-log.sh:54-59), one sort, 0.058 s for 2282 results. The earlier per-file rescans (C10) are gone. `[unverified — submitted as claim]`
- A resume chain's logs stay bounded by the test count: the runner folds the newest log before bats reads it (run-tests.sh:301-310), so each new log holds at most one line per selected test, and status-filtered lines do not pile up across resumes. `[unverified — submitted as claim]`
- bats 1.8.2 runs no setup_file or teardown_file for a file whose tests a `--filter-status missed` run filtered out entirely (bats-exec-file: `if [[ ${#tests_to_run[@]} -eq 0 ]]; then exit 0`), so resuming a mostly finished run does not repay the setup cost of its completed files. `[unverified — submitted as claim]`
- `--resume` with a complete verdict exits before `bats --count` and the bats exec (run-tests.sh:322-326), so the redundant case costs only the fold and the read. `[unverified — submitted as claim]`

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| - | No findings | - | - | - |

## Overall Assessment

The change adds no hot path. Every operation is linear in the suite's size (N ≈ 2853 tests, F = 138 files) and runs once per by-hand invocation. The new log machinery (fold, results, verdict) measures under 0.1 s. A resume's fixed overhead from bats is about 4 s on top of the deferred `bats --count`, against a run of hours. The new tests add about 4 s to the suite. One number to carry to C17's owner, not a new finding: on a fixture with failures spread over many files, the report took 4.87 s, about twice the 2.4 s C17 recorded. The worst case is bounded by F at roughly 1.9 s (counts) + 3.6 s (names) + the rest, so about 6 s. If C17's Won't-Fix assumed about 2.4 s, that is the figure to update. The decision itself likely stands for a by-hand report. No profiling is needed to confirm anything here.

## Goal-Alignment Note
- Success criterion (restated verbatim): A report saved to docs/reviews/performance-review-2026-12-09-post-hoc-test-run-resume-p1.md, structured per the performance-reviewer skill, every finding with verbatim Evidence and file:line.
- Answered: The report is saved at this path in the performance-reviewer skill's structure (header, Data Flow and Hot Paths, Findings, Endorsements, Summary Table, Overall Assessment). It has no findings, so no Evidence rows are needed. Each candidate I examined and did not file is listed with its file:line and the measurement behind the decision. Endorsements are tagged `[unverified — submitted as claim]`.
- Out of scope: the overrides decided earlier, re-checked only for size (C17 report speed, the serial `bats --count`, run logs never pruned, files started in path order). The docs/reviews/* records in the merge. Correctness residue from the fact-check (claim 13a, locale-dependent encoding, a Q-429 command with no .bats/). bats-internal cost (bats-exec-file's per-file scan of the test list).
- Escalate: none. FYI for whoever owns C17: the report measured 4.87 s here, not 2.4 s, and is bounded at about 6 s.
