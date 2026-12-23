Commit: 27a59ed6

# Performance Review — fix/killed-resume-test-race

**Scope:** `git diff main...HEAD`: test, script and research-doc changes. Reports under docs/reviews/ were not read.
**Date:** 2026-12-22
**Based on:** fcsum2.md (fact-check pass 2, k=3, at 27a59ed6)

### Data Flow and Hot Paths

All of this is cold path. The change is in fixtures of a `slow` suite, two comment lines, one `echo` string in `scripts/test-run-report.sh`, a test name and a doc.

- **Call frequency:** `PARK` (`test/scripts/run-tests.bats:107`) runs once per parked fixture test. Seven tests in the file park a fixture; one of them parks twice.
- **Processes:** the old fixture parked as a bash plus a child `sleep 20`. The new one parks as a single process: `exec bash -c`, then `exec sleep 20`. The pid written by `echo $$` stays valid across the second exec, so `teardown` (lines 38-44) still kills the right process.
- **Lock:** `scripts/run-tests.sh` is unchanged. Its fd 9 lock is still inherited by bats and its children, so the parked process holds the lock as before, and it is released when that process ends. The 20 s ceiling on the park is the same.

**Test run time.** I ran the seven parking tests from `git archive` copies of `main` and 27a59ed6, alternating. Machine load average was about 25 at the start.

| Copy | Round 1, sum of 7 | Round 2, sum of 7 | Result |
|---|---|---|---|
| main | 10.5 s | 7.3 s | 7/7 pass both rounds |
| 27a59ed6 | 8.5 s | 7.6 s | 7/7 pass both rounds |

Main's round 1 includes one 4.5 s outlier (the "killed resume" test; 1.6 s in round 2). Two rounds on a loaded machine show no visible slowdown. They do not support a claim of a speedup.

**Processes left behind, normal path.** After each of the four runs, `ps` showed no process from the run's temp directory and no `sleep 20`. The temp directories were empty.

**Processes left behind, failed assertion while parked.** I replaced the `kill -TERM "$pid"` lines with `false` in scratch copies and ran the serial and the `--jobs 2` killed-run tests, so that only `teardown` ended the sleep. Right after bats exited, 5 processes were still winding down on main and 4 on the branch. Both were at 0 one second later. The cleanup path behaves the same as before.

### Findings

No findings.

Considered and not raised: the fact-check notes that `wait_for`'s 10 s limit is unchanged, so an extremely loaded machine could still fail a test on fixture start-up. That limit predates this diff. The extra `exec bash` before the pid file is written adds one short process start to that window, and I measured no effect from it.

### Endorsements (evidence-gated)

- A TERM to the run leaves the parked test without a result, both serially and under `--jobs 2`. `[fact-check: "Verified by running: PARK leaves no result under TERM, serial and --jobs 2" — verified; the summary gives no claim number]`
- The recorded pid is that of the process that becomes the sleep, so `teardown` needs no change. `[read: test/scripts/run-tests.bats:38-44,107]`

### Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| — | No findings | — | — | — |

### Overall Assessment

The change is neutral for run time and slightly simpler for process lifecycle: one parked process instead of two, with the same pid-based cleanup and the same lock-release path. Nothing needs fixing for performance or resource reasons, and no further benchmarking is needed. Limits of my evidence: two timing rounds per version, one run per version of the failed-assertion probe, and only the parking tests, not the whole suite.

Legibility-target: for-orchestrator-synthesis (whole report; there are no individual findings to tag).

Probe state: everything I started has exited, and the reviewed checkout is clean per `git status`. The scratch copies remain in /tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-killed-resume-test-race/perf2.

## Goal-Alignment Note

- **Success criterion:** "a performance review per the skill, returned as your final message."
- **Answered:** Yes. Test run time, processes left behind and locks held were each checked by reading, and the first two were also measured against main. Lock release was exercised by the tests' own `wait_unlocked` calls, which passed.
- **Out of scope:** the fact-check's wording points about `--jobs` and fd 3, the research doc's accuracy, and `wait_for`'s existing 10 s limit.
- **Escalate:** nothing.
