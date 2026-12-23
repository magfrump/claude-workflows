Commit: d73da547

# Performance Review — fix/clock-step-tests (pass 1)

**Scope:** `main...HEAD` at d73da547, tests and docs only
**Date:** 2026-12-23
**Based on:** Stage 1 code fact-check (21 verified, 4 mostly accurate, 1 unverifiable), as summarised in shared.md

**Result: one Informational finding, no blocker.** The extra `git add --renormalize :/` costs about 1 ms per `commit_all` call. That is an estimated 1.0 to 1.3 s in total over the eight suites (279 tests), about 0.4% of their estimated serial time. The same branch takes about 8.5 s off `cc-first-open.bats`, and about 5 s off two tests in `install-host.bats`.

### Data Flow and Hot Paths

- `commit_all` in `test/lib/build-loop-fixtures.bash` is called directly, and through `settings`, `constraints`, `brief` and `work`. Eight suites load it, all tagged `@category fast`.
- Each fixture repo is small. The largest I saw at any sampled call tracked 9 files.
- `install-host.bats` has its own `commit_all` (line 129), without `--renormalize`, so this cost does not reach it.
- Path temperature: cold. This is test setup, called from 0 to 33 times per sampled test.

### Findings

#### `commit_all` starts one more git process and re-reads every tracked file

**Severity:** Informational
**Location:** `test/lib/build-loop-fixtures.bash:32`
**Move:** Count the hidden multiplications; what is the size of N?
**Classification:** Micro (fixed cost per call at these repo sizes) / Cold path (test setup)
**Confidence:** High on the cost per call, Medium on the suite total (sampled)
**Baseline:** 4.7 ms per `commit_all` body before the change, at 5 tracked files (run 1 median of 60, `CLOCK_MONOTONIC_RAW`, load average 2.9)
**Legibility-target:** for-orchestrator-synthesis

Evidence, `test/lib/build-loop-fixtures.bash:32`: `commit_all() { git add -A && git add --renormalize :/ && git commit -q --allow-empty -m "${1:-fixture}"; }`

Cost per call, median of 60 for each version, interleaved, in two runs (load 2.6 to 2.9, 16 cores). Both columns include starting one `bash`.

| Tracked files | Old, run 1 / run 2 | New, run 1 / run 2 | Added, run 1 / run 2 |
|---|---|---|---|
| 1 | 4.51 / 4.65 ms | 5.54 / 5.63 ms | 1.03 / 0.98 ms |
| 5 | 4.68 / 5.13 ms | 5.78 / 6.21 ms | 1.10 / 1.09 ms |
| 20 | 4.71 / 4.79 ms | 5.75 / 5.97 ms | 1.04 / 1.18 ms |
| 100 | 5.42 / 5.95 ms | 7.46 / 7.34 ms | 2.04 / 1.39 ms |
| 1000 | 9.96 / 10.00 ms | 19.07 / 19.53 ms | 9.11 / 9.53 ms |

The cost is flat up to about 20 files and then grows linearly with tracked files. The sampled fixtures sit in the flat part.

Calls per suite are estimated from five tests in each, 40 of 279 in total, spaced by position except in `health-prep`, where they are tests 1 to 5. I counted with a logging copy of the fixture. I did not run whole suites, as the rules ask.

| Suite | Tests | Calls in the five sampled | Estimated calls | Estimated added |
|---|---|---|---|---|
| `build-loop-check` | 100 | 1, 5, 1, 4, 2 | 260 | 0.3 s |
| `build-loop-merge` | 24 | 5, 4, 4, 6, 4 | 110 | 0.1 s |
| `build-loop-orchestrator` | 70 | 1, 1, 0, 3, 3 | 112 | 0.1 s |
| `build-loop-read` | 21 | 9, 33, 2, 22, 0 | 277 | 0.3 s |
| `build-loop-dispatch` | 15 | 3, 2, 8, 2, 2 | 51 | under 0.1 s |
| `build-loop-health-prep` | 9 | 6, 22, 3, 2, 3 | 65 | under 0.1 s |
| `build-loop-free` | 19 | 2, 2, 5, 2, 3 | 53 | under 0.1 s |
| `live-verify-trailer-scan` | 21 | 1, 1, 23, 1, 1 | 113 | 0.1 s |
| **All eight** | **279** | | **about 1,040, standard error about 170** | **1.0 to 1.3 s at 1.0 to 1.2 ms a call** |

- The same sample puts the eight suites at about 290 s serial. That figure includes one bats start per test, so it overstates a real run and the 0.4% share is approximate.
- Under `--jobs`, files run side by side, so the added wall time should be less than the serial sum. I did not measure that.

As a check, I ran three commit-heavy tests whole, 12 old/new pairs each (load 2.8 to 3.2):

| Test | Calls | Old median | New median | Median paired difference (range) |
|---|---|---|---|---|
| `build-loop-read` 7 | 33 | 2013 ms | 1968 ms | -14 ms (-324 to 70) |
| `live-verify-trailer-scan` 11 | 23 | 854 ms | 894 ms | 31 ms (-50 to 78) |
| `build-loop-health-prep` 2 | 22 | 1240 ms | 1274 ms | 46 ms (-48 to 109) |

The differences are within run-to-run noise. They fit a cost of tens of milliseconds for the heaviest tests, but do not measure it precisely.

**Recommendation:** Keep it. It would only need another look if a future test calls `commit_all` in a repo of hundreds of files or more.

### Endorsements (evidence-gated)

Legibility-target for all four: for-orchestrator-synthesis.

- The two `cc-first-open.bats` deadline tests advance `SECONDS` by assignment instead of `sleep 2`. `[read: test/cc-first-open.bats:52-55,215-239]`
- `cc-first-open.bats` went from 25.1 s to 16.6 s in the author's logs at similar load (2.0 before, 2.8 after). Bats timed the two changed tests at 4164 and 4285 ms before, 157 and 274 ms after. I read these logs and did not re-run them. `[unverified — submitted as claim]`
- T8 and T38 each drop their `sleep 1`; T38's ran four times. By bats' own wall-clock timing they went from 1592 + 6520 ms to 839 + 2386 ms, about 4.9 s less. The whole `install-host.bats` file did not get faster (142.2 s before, 142.4 s after), as the research doc says. Also from the author's logs. `[unverified — submitted as claim]`
- T8's new `find ... -exec touch ... {} +` batches paths into few `touch` calls rather than one per file. `[read: test/install-host.bats:301]`

### Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | `commit_all` starts one more git process and re-reads every tracked file | Informational | `test/lib/build-loop-fixtures.bash:32` | High per call, Medium on total |

### Overall Assessment

The branch lowers test time overall. It adds an estimated 1.0 to 1.3 s across the eight fixture suites and removes about 8.5 s from `cc-first-open.bats`, plus about 5 s from two `install-host.bats` tests. The added cost depends on fixture size, which is small. Nothing needs fixing for performance, and no further profiling is needed before the merge.

**Limits of the measurements**
- My first micro-benchmark was wrong and I discarded it: Python's `timeout=` polling rounded every time up to its sleep steps. The figures above come from blocking waits.
- The suite total rests on 40 sampled tests. A test with a very high call count could have been missed.
- All timings were taken at load 2.6 to 3.2. A busier machine will show a higher cost per call.

**Scratch files:** `/tmp/claude-1000/s/660792527168/scratchpad/2026-12-23-clock-step-tests/perf1` holds `micro.py`, `count.py`, `ab.py`, the call logs and a clone named `tree`. The worktree was not changed, and no probe is still running.

### Goal-Alignment Note

- **Success criterion:** "a report structured per the performance-reviewer skill, returned as your final message."
- **Answered:** performance review of the diff; the cost of `--renormalize` per call (measured) and across the eight suites (estimated from a sample).
- **Out of scope:** correctness of the clock-step fixes, and `--renormalize` behaviour with clean filters (fact-check claim 20).
- **Escalate:** nothing.
