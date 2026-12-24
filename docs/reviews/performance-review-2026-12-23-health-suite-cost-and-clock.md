Commit: 26824820

# Performance Review — fix/health-suite-cost-and-clock (final confirming pass)

**Scope:** `git diff main...HEAD`: two test files and one research doc; review records excluded
**Date:** 2026-12-23
**Based on:** the three fact-check replicates, `docs/reviews/code-fact-check-report-r1-2026-12-23-health-suite-cost-and-clock.md`, `-r2-` and `-r3-` (claim numbers below are r1's)

## Data Flow and Hot Paths

All of it is cold: test code that runs once per health run. `health-check.bats` ran the whole of `scripts/health-check.sh` three times with the real shellcheck, once in `setup_file` and once in each of two check-1 tests. Those two now use a stub. The script still starts one process per shell file, about 400 of them. The `--ended` test hands `build-loop.sh` an absolute ENDTIME, now 30 s old when taken.

**Is the saving stated soundly?** Yes. The two tests fell by 89.4 s together (45.6 + 48.4 to 2.2 + 2.4), which accounts for the 82.4 s drop in the file. The rest of the file was about 7 s slower in the "after" run, so a quieter "after" run does not explain the gain. The 146.4 s total has no kept log, and the doc says so; the kept per-test times carry the saving without it.

**Are its limits stated soundly?** Yes. The headline says "alone", and item 4 of the doc's last section says "a whole health run may end little sooner", gives the earlier estimate of about 6% of suite time, within its error, and says no full run was timed. That matches the 2026-12-22 research, line 95. It resolves the earlier pass's one finding.

**Is any cost added?** Nothing that matters. Starting an equivalent stub 400 times took 0.22 s, measured for this review at a load near 9.5. The `--ended` test took 1.5 s in all, and the 30 s margin is arithmetic on a date, not a wait.

**Does the 30 s margin hold under load, at all three sites?** Yes. ENDTIME is fixed once taken, so any delay before the script reads the clock makes it older, which is the safe direction for `ENDED_AT <= now`. The lower bounds hold too:

| Site | What must come before ENDTIME | Effect of a slow machine |
|---|---|---|
| Usage-error cases | LOCKTIME, an hour ago | None: the two are taken 59.5 minutes apart |
| Own lock taken | The commit, stamped 3 minutes ago; the lock, 5 minutes ago | Widens both gaps, since both are stamped before ENDTIME is taken |
| Lock taken since | The lock, 1 minute ago, taken just before ENDTIME on the same line | Widens the 30 s gap; a 1.7 s step back leaves about 28 s |

Run for this review: in a scratch clone, `sleep 40` was put straight after each of the three ENDTIME values. The test passed (2 min 13 s in all). Only a backward step of about 30 s would break it, and load does not cause one.

## Findings

No findings.

## Endorsements

- The two check-1 tests fell from 45.6 s and 48.4 s to 2.2 s and 2.4 s, and `setup_file` is most of what is left. `[fact-check: claim 3a — verified]`
- The commit and lock times the test needs before ENDTIME are before it. `[fact-check: claim 7 — verified]`
- The test passes with a 40 s delay after each ENDTIME is taken. This reviewer ran it; the fact-check did not. `[unverified — submitted as claim]`

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| – | None | – | – | – |

## Overall Assessment

The change removes two of the file's three full lints at no meaningful cost, and the doc now states both the saving and how little of it a whole health run may see. The clock margin does not weaken as the machine slows. No further measurement is needed before merging.

## Goal-Alignment Note

- **Success criterion restated:** a performance report on the full branch diff at 26824820, saved at this path and structured per the performance-reviewer skill.
- **Answered:** the saving and its limits are stated soundly; no meaningful cost is added; the 30 s margin holds under delay at all three sites, by reading and by a run with 40 s delays.
- **Out of scope:** the script linting one file at a time, the health run's own lint in check 6, and the other clock-sensitive tests the doc lists. This diff introduces none of them. The full suite and a full health run were not run, as the shared rules require.
- **Escalate:** nothing.
