Commit: 2e082865

# Performance Review — fix/killed-resume-test-race

**Scope:** `git diff main...HEAD` (test fixtures, one report sentence, one test rename, a research doc)
**Date:** 2026-12-22
**Based on:** fcsum1.md (code fact-check, pass 1: no Incorrect or Stale)

### Data Flow and Hot Paths
All cold. The only executable change with a process lifecycle is `PARK` in `test/scripts/run-tests.bats`. It is used by `sleeper_fixture` and `hang_fixture`, and seven tests park with it.

- **Before:** the parked test was a bash waiting on a background `sleep 20`.
- **After:** the test's own process execs into a short `bash -c`, then into `sleep 20`. That is one process while parked instead of two, for one extra bash start per park.
- **Report script:** `scripts/test-run-report.sh` gains comment lines and a longer constant string, with no added work.

### Findings
No findings.

### What I measured
I ran scratch copies of the merge-base and HEAD versions with real bats, at load average about 38 from other sessions. Everything I started has ended, and the checkout is unchanged.

- **Run time:** no difference can be told apart from noise.
  - The 17 tests matching the kill tests plus `--jobs`, two runs each, summed per-test times: before 24.1 s and 27.6 s; after 23.0 s and 20.0 s.
  - The six kill tests alone went the other way: before 9.0 s and 8.2 s; after 12.2 s and 9.7 s. A later run of the new version took about 6.0 s for the same six, so the spread between runs is larger than any effect.
  - bats' timer also printed one negative duration in an "old" run (-733 ms, a clock step), so treat these sums as rough.
- **Processes left behind:** none. I scanned right after all seven parking tests finished (7 of 7 passed), inside the 20 s sleep window, matching processes by their scratch `TMPDIR`. A positive control showed the scan does find such a process.
- **Lock release on the failure path:** unchanged. `teardown` kills only the pid in `sleep.pid` when an assertion fails before the TERM. I reproduced that kill once per version: the run lock was free after 121 ms before and 115 ms after.
  - The log differs, as intended: before it recorded s1, s2 and s3; now it records s1 and s3. The run continues to the third test in both.
- **Upper bounds:** the existing limits (`sleep 20`, `timeout -s TERM 60`, and the 10 s waits) are unchanged.

### Endorsements
- The pid written by `PARK` is the pid of the final sleep, because `exec` keeps the pid, so `teardown`'s existing kill still reaches the parked process. `[read: test/scripts/run-tests.bats:38-44,107]`
- PARK leaves no result under a TERM, `--jobs 2` included. `[fact-check: PARK claim — verified by running]`
- The parking tests leave no process behind and release the lock when they pass. `[unverified — submitted as claim]` My probes above support this, but the fact-check summary has no verdict on it.

### Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| – | No findings | – | – | – |

### Overall Assessment
From the performance and resource-lifecycle side, nothing here needs to change before the merge. The fixture holds one process fewer while parked, and I saw no slowdown, leftover process or longer-held lock. No further profiling is needed.

**Limits:** two timed runs per version on a loaded machine would not reveal a difference of a few milliseconds per test. I did not run the whole `run-tests.bats` file, and I did not check for leftovers after a failed `--jobs` test.

## Goal-Alignment Note
- **Success criterion:** "a performance review per the skill, returned as your final message."
- **Answered:** Yes. Test run time, processes left behind and locks held were each measured before and after, or at HEAD for leftovers. No findings.
- **Out of scope:** whether the race fix is correct (fact-check stage), and the wording issues in the research doc already listed in fcsum1.md.
- **Escalate:** nothing.
