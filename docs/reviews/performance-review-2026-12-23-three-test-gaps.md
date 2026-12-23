Commit: f08ccf43

# Performance Review: test/three-test-gaps

**Scope:** `git diff main...HEAD` (three bats files, one research doc)
**Date:** 2026-12-23
**Based on:** Stage 1 fact-check summary in shared2.md (34 claims; full report `docs/reviews/code-fact-check-report-2026-12-23-three-test-gaps.md`, which I did not open)

### Data Flow and Hot Paths

No product code changes, so every path here is **cold**: it runs once per test-suite run.

| Change | Added work | Size of N |
|---|---|---|
| `cc-first-open.bats`: `stopped`, `SLOW_READS` | integer arithmetic, and one extra `hold_clock` | 3 assertions |
| `cc-isolated-functions.bats`: loop over the profiles | one `init-firewall.sh --print-domains` per profile (was 2 in total), plus `basename`, `cp` and two sorts | 10 profiles, 427 lines in all; grows by one per hand-added profile |
| `dev-cycle.bats`: `no_csi` twice, one exact-line count | three `grep` calls over output already captured; no extra run of the script under test | 1200 lines |

**Measurements.** I ran main's and the branch's test files against the same copy of the tree. Other sessions were using the machine; load average went from about 8 to 18.

| Case | main | branch |
|---|---|---|
| Egress case, whole `bats -f` command, 3 runs | 1.13, 1.14, 1.17 s | 1.30, 1.32, 1.69 s |
| Two deadline cases, whole `bats -f` command, 3 runs | 1.33, 1.90, 2.05 s | 1.31, 1.60, 1.64 s |
| Scrub case, bats' own timing, 3 runs | 8.1, 13.7, 15.7 s | 8.4, 13.3, 17.0 s |

Two parts measured alone, one run each:
- Ten compositions of `base.txt` took 0.061 s in total.
- Three greps over a synthetic 8.4 KB clean output took 0.004 s. Two greps over a synthetic 3.1 MB unscrubbed output, the size a total scrub failure would give, took 0.067 s.

The egress case costs about 0.2 s more per suite run (medians 1.14 s and 1.32 s). The scrub and deadline cases show no difference outside the noise.

### Findings

No findings.

The added egress time is Micro × Cold. It is linear in a small, hand-maintained list, and I do not recommend changing it.

### Endorsements (evidence-gated)

- The new scrub assertions read `$output` from the runs that were already there. They add no further run of `dev-cycle.sh`. `[read: test/scripts/dev-cycle.bats:171-206]`
- The new greps run in the bats process, outside `bounded`, so they do not use up the 12 s CPU limit on the script under test. `[unverified — submitted as claim]`
- The new deadline assertions add no real sleep. The only `sleep` in the two cases is the existing wait for the real clock to move. `[unverified — submitted as claim]`

### Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| n/a | No findings | n/a | n/a | n/a |

### Overall Assessment

The change is sound on performance and nothing needs fixing before merge. The only repeatable cost is about 0.2 s per suite run, from composing ten profiles instead of two allowlists. The scrub case dominates the time of the changed cases, and it did so before this branch. In my runs it took 8 to 17 s on both versions, above the research doc's 5.8 to 8.0 s. That fits the doc's own statement that times follow machine load. No further profiling is needed.

### Goal-Alignment Note

- **Success criterion:** "A markdown performance review, structured per the performance-reviewer skill."
- **Answered:** yes, no performance findings, with the added cost measured.
- **Out of scope:** whether the new assertions are correct or complete, including the fact-check's claim 27 (a deleted profile file still passes). I ran only the changed cases, not the whole suites.
- **Escalate:** nothing.

My probes have finished and I changed nothing in the worktree. The test copies are still in `/tmp/claude-1000/s/660792527168/scratchpad/2026-12-23-three-test-gaps/perf/`.
