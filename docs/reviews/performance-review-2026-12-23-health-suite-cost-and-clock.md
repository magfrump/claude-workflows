Commit: dee2225a

# Performance Review — fix/health-suite-cost-and-clock

**Scope:** `git diff main...HEAD` (two test files, one research doc)
**Date:** 2026-12-23
**Based on:** `docs/reviews/code-fact-check-report-2026-12-23-health-suite-cost-and-clock.md`

## Data Flow and Hot Paths

Everything here is cold: test suites that run once per health run. `health-check.bats` ran the whole of `scripts/health-check.sh` three times with real shellcheck, once in `setup_file` and once in each of two check-1 tests. `check_shellcheck` starts one process per file, for 400 files today (counted with the script's own `find` filters). The two tests now use a stub, still started once per file. The `--ended` test runs `build-loop.sh` with an absolute ENDTIME, now set 30 s back.

**Is the saving sound?** Yes. The two tests fell by 43.4 s + 46.0 s = 89.4 s, and the file by 82.4 s. The gap means the rest of the file ran 7 s slower in the "after" run (59.4 s against 52.4 s), so the difference in totals does not come from a quieter "after" run. The 146.4 s total itself is in no kept log (fact-check claim 4b), but the kept per-test times support the saving without it.

**Is the remaining cost described rightly?** Yes for the file: 64.0 s less 12.7 s of tests leaves 51.3 s for `setup_file`. Finding 1 covers what the document leaves out about the health run.

**Does the stub's per-file process cost matter?** No. Measured for this review at load 17 to 19 with a steady clock: 400 stub starts took 1.17 s and 0.75 s; 400 real lints took 113.2 s. The two changed tests took 2.5 s and 5.3 s at load near 20.

**Does the 30 s margin hold on a slow, loaded machine?** By reading, yes. ENDTIME is a fixed time, so a slow start of `build-loop.sh` makes it older when read, which is the safe direction for `ENDED_AT <= now`. The lower bounds do not shrink with load either:

- The commit is stamped 3 minutes before an earlier reading, so a delay widens its gap to ENDTIME.
- The 1-minute-old lock time and ENDTIME are taken one after the other on the same line, 30 s apart. A 1.7 s step back between them leaves about 28 s.

The margin fails only on a backward step of about 30 s, far above the 1.7 s seen here. Load does not change that.

## Findings

#### 1. The document gives the saving for the file alone and omits the small effect expected on a health run

**Severity:** Informational
**Location:** `docs/working/research-2026-12-23-health-suite-cost-and-clock.md:3` and `:157`
**Move:** Count the hidden multiplications (which cost bounds the run)
**Classification:** Micro / Cold path (test suite, once per health run)
**Confidence:** High that it is omitted; Medium on the size, which is a replay estimate and not a measured run
**Baseline:** slow suite set 262 s in one health run on 2026-12-22 (`docs/working/research-2026-12-22-health-run-cost.md:25`)
**Legibility-target:** the owner or a dev cycle reading the headline to judge how much a health run gained

**Evidence:**

> **`test/scripts/health-check.bats` alone now takes 64 s instead of 146 s, and the `--ended` test no longer fails when the clock steps back 2 s.**

> 4. **The health run's slow set is now bounded by `install-host.bats`**, as the 2026-12-22 research expected, so the next saving there is not in `health-check.bats`.

The earlier research, line 95, priced this same change for a whole run (excerpt of a table row):

> 111 s of its 177 alone. Only 6% of suite time, within error, because `install-host.bats` then bounds the slow set

"Alone" is accurate, and item 4 gives the reason, but no line says that a health run may finish little sooner. Suites run in parallel, so the 82 s is mostly processor time freed, not waiting time removed. A reader could take the headline as 82 s off each run.

**Recommendation:** Add one sentence to item 4: the earlier replay put the gain at about 6% of suite time, within its error, and no full run was timed before and after. Not a reason to hold the merge.

## Endorsements

- The two tests' times fell from 45.6 s and 48.4 s to 2.2 s and 2.4 s. `[fact-check: claim 4a — Verified]` `route: code-fact-check`
- `setup_file` is most of the remaining 64 s. `[fact-check: claim 5 — Verified]` `route: code-fact-check`
- The stub costs about 1 s per whole-script run at load 17 to 19, against 113 s for the real lint. Measured by this reviewer, not by the fact-check. `[unverified — submitted as claim]` `route: code-fact-check`
- Added delay before `build-loop.sh` reads the clock cannot make the new ENDTIME read as the future, and cannot bring it before the test's commit or lock times. `[unverified — submitted as claim]` `route: code-fact-check`

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | Saving given for the file alone; small expected effect on a health run omitted | Informational | `docs/working/research-2026-12-23-health-suite-cost-and-clock.md:3`, `:157` | High / Medium on size |

## Overall Assessment

The change removes two of the file's three full lints and adds no meaningful cost. The saving holds up from the kept per-test times, and the clock margin does not weaken as the machine slows. The one finding is a missing sentence in the research doc. A timed full health run would settle the effect on the run, but nothing here depends on it.

## Goal-Alignment Note

- **Success criterion restated:** a performance report on this branch's diff, saved at this path and structured per the performance-reviewer skill.
- **Answered:** the saving is sound; the remaining cost is described rightly for the file, with the health-run effect left out (finding 1); the stub's process cost does not matter; the 30 s margin holds under load by reading.
- **Out of scope:** the script linting one file at a time, the health run's own second lint in check 6, and the other clock-sensitive tests, none of which this diff introduces. The full suite and a full health run were not run, as the shared rules require.
- **Escalate:** nothing.
