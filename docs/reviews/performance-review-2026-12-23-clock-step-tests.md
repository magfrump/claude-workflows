Commit: 078a0b9a

# Performance Review — fix/clock-step-tests (pass 2)

**Scope:** full branch diff, main...HEAD at 078a0b9a, in `/workspace/.worktrees/wt-2026-12-23-clock-step-tests`
**Date:** 2026-12-23
**Based on:** the Stage 1 fact-check summary in `shared2.md` (k=3, at 8f6ee5f5, so before the newest commit) and the pass 1 performance review. I did not repeat pass 1's `commit_all` measurement.

**Result: one Informational finding. Nothing here needs fixing before merge.** The new clock wait typically adds about 1.5 to 1.8 s to one test and is bounded. That test is still about 2 s faster than on main.

### Data Flow and Hot Paths

Everything changed is test code or docs, so every path is cold: it runs once per test in a suite run.

- **`commit_all`:** adds one `git add --renormalize :/` per call. Pass 1 measured about 1.0 to 1.2 ms a call at fixture sizes, or an estimated 1.0 to 1.3 s over eight suites. Nothing in the newest commit changes that.
- **`install-host.bats` T8 and T38:** fixed times replace real sleeps.
- **First `cc-first-open.bats` deadline test (new in 078a0b9a):** before it takes the clock over, a stand-in `fo_jq` polls every 0.1 s until `SECONDS` moves. `fo_scan` calls `fo_jq` once per settings file. The fixture has two such files, so N = 2.

### Findings

#### The clock wait runs twice where once is enough

**Severity:** Informational
**Location:** `test/cc-first-open.bats:219-224`
**Move:** Count the hidden multiplications
**Classification:** Micro (fixed cost, N = 2) / Cold path (one test, once per suite run)
**Confidence:** High on the cost and the double wait; Medium on the saving, which I did not measure
**Baseline:** 0.75 s, median wall time of this test with the wait removed (20 runs, `CLOCK_MONOTONIC_RAW`, 1-minute load 16 to 18, 16 cores)
**Legibility-target:** for-author

Evidence, `test/cc-first-open.bats:221-222`:
```
    until ((SECONDS != from)); do ((n++ < 40)) || return 1; sleep 0.1; done
    : > "$TEST_TMPDIR/moved"
```

Time for this one test, including bats start-up. `HEAD` and "wait removed" were interleaved, and the other two ran in the first five rounds:

| Version | Runs | Median | Range | Result |
|---|---|---|---|---|
| HEAD | 20 | 2.62 s | 2.01 to 4.35 s | all pass |
| HEAD with the wait removed | 20 | 0.75 s | 0.47 to 1.21 s | all pass |
| main (real `sleep 2`) | 5 | 4.75 s | 4.65 to 4.96 s | all pass |
| HEAD, script clock stopped with `local -i SECONDS=0` | 5 | 4.86 s | 4.72 to 4.93 s | all fail at line 224, as intended |

- **Cost:** the median paired difference from the wait is 1.75 s (range 1.31 to 3.75 s).
- **Wait alone:** I logged every poll against `/proc/uptime` in 230 more runs, at loads from 18 down to 2. All passed. The two waits together took 1.03 to 2.00 s, with medians of 1.16 s (60 runs) and 1.53 s (170 runs). No single wait exceeded 1.09 s. This supports the research doc's "up to about 2 s".
- **Why twice:** both settings files wait, but the assertion needs only one movement. The first wait ends just after a tick, so the second usually takes close to a full second.
- **Unexplained:** one untraced run had a paired difference of 3.75 s. It did not recur in the traced runs, and I do not know its cause. No clock step was seen in the traced runs, so they do not show behaviour during a real step.

**Bound, from the code:**
- **Stopped clock:** the first wait gives up after 40 polls, about 4 s. `fo_jq` then returns 1, and `fo_scan` breaks out of its loop (`|| break`), so the second file does not wait.
- **Load:** it stretches each poll and does not cut the number of polls, so it lengthens the time allowed. It should not cause a false failure.
- **Ceiling:** both waits together cannot exceed about 8 s plus poll overhead. That needs a clock that nearly stalls for both files.

**Recommendation:** Optional, and not worth another review round. Starting the stand-in with `[ ! -e "$TEST_TMPDIR/moved" ] || return 0` would skip the second wait and should save up to about 1 s.

### Endorsements (evidence-gated)

Legibility-target for all: for-orchestrator-synthesis.

- The stopped-clock exit is one wait of 40 polls, because a failed `fo_jq` breaks the file loop. `[read: test/cc-first-open.bats:219-224; devcontainer-config/cc-first-open.sh:275-310]`
- The other deadline test, and the later launches in the first one, move `SECONDS` by assignment instead of `sleep 2`. `[read: test/cc-first-open.bats:54-55,225-245]`
- Submitted claim: with a clean 2 s step back during a wait, the wait ends at the next poll and is not lengthened. I reasoned this from the code and did not run it. `[unverified — submitted as claim]`

### Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | The clock wait runs twice where once is enough | Informational | `test/cc-first-open.bats:219-224` | High (saving: Medium) |

### Overall Assessment

The performance posture is good. The newest commit gives back part of the time the branch saved in this test, in exchange for proof that the script's clock runs, and the test still beats main (2.62 s against 4.75 s). The failure path takes about as long as the old test did. I found no structural problem, and no more profiling is needed before merge.

### Goal-Alignment Note

- **Success criterion:** "a report structured per the performance-reviewer skill, returned as your final message."
- **Answered:** the new wait's cost and bound, measured on both the passing and the stopped-clock path; the rest of the diff was reviewed by reading.
- **Out of scope:** re-measuring `commit_all`; whole-suite timings (the shared rules forbid whole suites); correctness and security.
- **Escalate:** nothing blocking. While I worked, the worktree showed uncommitted changes that are not mine: `docs/reviews/code-fact-check-report-2026-12-23-clock-step-tests.md` modified, plus untracked `-r1-` and `-r2-` reports. They look like this pass's fact-check output; check them before committing.

My probes have exited. The scripts and test copies are in `/tmp/claude-1000/s/660792527168/scratchpad/2026-12-23-clock-step-tests/perf2` (`run.py`, `trace.py`, `trace2.py`).
