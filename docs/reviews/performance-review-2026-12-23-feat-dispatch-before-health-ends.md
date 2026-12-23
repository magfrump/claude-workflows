Commit: 88904037

# Performance Review — feat/dispatch-before-health-ends (88904037)

**Scope:** `git diff main...HEAD`; steps 0.1, 0.3, 1, 9 and 10 of `skills/dev-cycle/SKILL.md` read whole, plus `take_lock` in `scripts/health-check.sh`, the lock and recording part of `scripts/run-tests.sh`, and `test/scripts/health-check.bats`
**Date:** 2026-12-23
**Based on:** this pass's code fact-check (k=1: 21 verified, 6 mostly accurate, 0 incorrect). I read code and records only and ran no timing probes.

### Data Flow and Hot Paths

An orchestrating agent follows this prose once per iteration, so "hot" here means "on every iteration that runs the check". The check is one background process tree. It takes a repo-wide `flock` and runs 8 test files at once. Up to 3 build loops run beside it, and each one's gate needs the same lock.

- **Run cost:** the longest recorded runs took 976 to 1180 s after the lock (2026-12-22). The latest on record took 433 s.
- **Frequency:** 48 cycle runs in ten records; 9 were red, 3 of those with no change to blame.
- **What the diff does:** it moves the wait behind the dispatch. It adds one land per checked iteration. It keeps the health checkout (HC) until step 10's triage.

### Findings

#### 1. The slow set run apart queues unbounded for the health lock, and is itself outside that lock

**Severity:** Medium
**Location:** `skills/dev-cycle/SKILL.md:1482-1484`; mechanism at `scripts/health-check.sh:1074-1090` and `test/scripts/health-check.bats:29,34-36,171`
**Move:** Find the contention point
**Classification:** Macro (waits on a lock held for a whole gate run) / Cold path (red fast set only), escalated because it blocks the end of the iteration
**Confidence:** High on the mechanism, Medium on the size
**Baseline:** 510 s for the slow set run apart at 2026-12-23-0359 (`docs/working/research-2026-12-22-health-run-cost.md`, section 1)
**Legibility-target:** for-author

**Evidence:** "in claude-workflows `( cd HC && scripts/run-tests.sh --slow --jobs 8 )`" [step 10's paragraph continues with the fix brief and the result's land]. In `take_lock`: `[[ "${HEALTH_CHECK_LOCK_HELD:-}" != 1 ]] || return 0` … `rc=0; flock "${w[@]}" -E 75 -o "$lk" …` [the unit goes on to exit with rc].

This command sets neither `HEALTH_CHECK_LOCK_HELD` nor `HEALTH_CHECK_LOCK_WAIT`. That has two costs:

- **Unbounded wait.** `health-check.bats` runs the whole script three times: once in `setup_file` and once in each of two frontmatter tests. Outside a check, each run takes the shared lock with no `-w` limit. If a loop's gate holds it, each of the three can queue behind a full gate run of 7 to 20 minutes. The `HEALTH_CHECK_LOCK_WAIT=3600` bound in step 1 does not reach this run.
- **No serialization.** The other slow files run without the lock. So 8 more jobs can run beside a loop's own 8-job gate, which D14's "one at a time" rule exists to prevent. This happens in the triage of a red run, where another load flake misleads most.

The branch raises the odds. Slots have just been filled when this command runs, and it is now a written step rather than an improvised one. This builds on fact-check claim 13.

**Recommendation:** Take the lock once around the whole run, with the same bound, and tell the suites it is held:
`( cd HC && flock -w 3600 -E 75 -o "$(git rev-parse --path-format=absolute --git-common-dir)/health-check.lock" env HEALTH_CHECK_LOCK_HELD=1 scripts/run-tests.sh --slow --jobs 8 )`
Exit 75 would be recorded as "slow set not run" beside the `failed at` result. I have not run this command. The pinned string in `test/scripts/build-loop-orchestrator.bats` needs the same edit.

#### 2. The wait for the check has no time limit and no fallback wakeup

**Severity:** Low
**Location:** `skills/dev-cycle/SKILL.md:1477-1480`; the lock-only bound at `:529`
**Move:** Find the contention point / resource lifecycle
**Classification:** Macro (unbounded hold) / Cold path (a hang is rare)
**Confidence:** High that no bound exists, Low on likelihood
**Baseline:** no baseline available — flagged as speculative
**Legibility-target:** for-author

**Evidence:** "now wait for the check inside this iteration, never by a wakeup: its exit notifies" [the paragraph continues through the triage and the land].

`HEALTH_CHECK_LOCK_WAIT` bounds only the time before the check starts. A hung suite then holds three things: the iteration, the repo-wide lock that every loop's gate needs, and HC. The final message's 1800 s fallback is not armed until the wait ends, so nothing wakes the cycle. The research doc records this as existing behaviour, and it was worse before because the hang also held the dispatch. It is not a regression.

**Recommendation:** Acceptable to land as is. If it is cheap, add a run limit well above the longest recorded run (20 minutes after the lock). Past it, stop the check by step 1's stop rule and record `not run: timed out`, which already makes the next iteration run it.

#### 3. A real failure with a free slot causes an immediate second full check of the same red tree

**Severity:** Low
**Location:** `skills/dev-cycle/SKILL.md:1520-1521` with `:505-507`
**Move:** Count the hidden multiplications
**Classification:** Macro (repeated full run) / Cold path (red runs only)
**Confidence:** High on the sequence, Medium on the cost
**Baseline:** 9 red runs in 48 cycle runs (`docs/working/research-2026-12-22-health-run-cost.md`, section 2)
**Legibility-target:** for-orchestrator-synthesis

**Evidence:** "With a slot free for a failed check's fix brief, the next iteration starts at once instead." and "Anything else runs the check: a commit since that is not `chore`, another SHA, `failed at`, `not run`, …" [the rule continues with the no-result and later-in-line cases].

The next iteration sees only `chore` commits after `failed at P`, so it runs the full check again on code already known to be red. Every iteration until the fix merges does the same. The re-run does not delay the fix, because dispatch no longer waits. It does hold the lock while loops, the fix loop among them, need it for their gates, and it keeps that iteration open. Re-running after `failed at` is what H2 asks for, and main did it too. What is new is that a whole iteration is started only to dispatch one brief.

**Recommendation:** Keep the fail-closed skip rule. If this shows up in the watch's first ten iterations, dispatch the fix brief in the same iteration when a slot is free: `Dispatched: 1` and the `10.` entry can ride on the result's land. That departs from section 5 of the design, so treat it as a later unit.

#### 4. The check now overlaps this iteration's own test and subagent work

**Severity:** Informational
**Location:** `skills/dev-cycle/SKILL.md:195` and step 1's first bullet
**Move:** Find the contention point
**Classification:** Micro (load on shared cores) / Hot path (every checked iteration)
**Confidence:** Medium
**Baseline:** 3 of 48 cycle runs red with no change to blame (`docs/working/research-2026-12-22-health-run-cost.md`, section 2)
**Legibility-target:** for-orchestrator-synthesis

**Evidence:** "Steps 2, 3, 4 and 4b depend only on 0 and 1 (not on the end of its health check)".

Main waited for the check "before steps 2–4b start their own tests and subagents". That separation is gone, and newly dispatched loops now start during the run as well. Each load flake costs a full re-run, because a failure that passes alone "stays `failed at`". The research doc names this cost and proposes a watch that records check length and red runs.

**Recommendation:** No change before landing. Make sure the proposed watch is filed, since it is the only control on this cost.

#### 5. A stop can leave test processes running, and a dead session leaves HC and its check behind

**Severity:** Informational
**Location:** `skills/dev-cycle/SKILL.md:516-522`
**Move:** Trace the resource lifecycle
**Classification:** Micro (bounded leftovers) / Cold path (stops and crashes)
**Confidence:** Medium
**Baseline:** 1 leftover health checkout, `wt-dev-cycle-health-2026-11-27-0025`, in `git worktree list` on 2026-12-23
**Legibility-target:** for-author

**Evidence:** "stops the check, its whole process group (`kill -- -PGID`) and then any process `ps -s SID` still lists in its session" [continues with the forced removal of HC].

Fact-check claim 12b holds: a child started with `setsid` is in another session, so neither step finds it. Three suites contain such calls: `init-firewall-rules.bats`, `cc-isolated-functions.bats` and `build-loop-orchestrator.bats`. Separately, HC now lives from step 1 to step 10's triage, so a session has a longer window in which to die and leave it. Later sessions only name it. The checkout measured is about 134 MB and the disk has 554 GB free, so this is tidiness, not capacity.

**Recommendation:** Optional: say that a suite's own `setsid` child may outlive the stop, or look for processes whose working directory is under HC before removing it.

#### 6. The skill grows by 3,029 bytes, read on every iteration

**Severity:** Informational
**Location:** `skills/dev-cycle/SKILL.md` (whole file)
**Move:** Work moved to the wrong place
**Classification:** Micro (constant per-iteration cost) / Hot path (every iteration, light passes included)
**Confidence:** High on bytes, Low on tokens
**Baseline:** 124,407 bytes on main, measured with `wc -c`
**Legibility-target:** for-author

**Evidence:** `wc -c` gives 127436 on this branch and 124407 on main.

That is 2.4% more, roughly 750 tokens at an assumed 4 bytes per token. It is small beside the idle time the change removes. Some text is said more than once: the result's three forms appear in step 1, the record template and step 10.

**Recommendation:** No action for this branch.

### Endorsements (evidence-gated)

- Dispatch no longer has an instruction to wait for the check: step 1 says "go on without waiting", and step 10 places the wait after the dispatch and its land. [read: skills/dev-cycle/SKILL.md:492-532, 1420-1501]
- Step 10's first land stays directly after the dispatch, so the `Dispatched:` counts are not held behind the check. [read: skills/dev-cycle/SKILL.md:1468-1475]
- The extra land reads as `chore` in `--main-log`, so it does not by itself cause another full check. [unverified — submitted as claim]
- The check's lock is released when its `flock` process ends, even if a suite leaves a child running, because `-o` closes the descriptor in the child. [unverified — submitted as claim]

### Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | Slow set run apart: unbounded lock queue, and unserialized load | Medium | `skills/dev-cycle/SKILL.md:1482-1484` | High / Medium |
| 2 | No time limit or fallback on the wait | Low | `skills/dev-cycle/SKILL.md:1477-1480` | High / Low |
| 3 | Second full check of a known red tree | Low | `skills/dev-cycle/SKILL.md:1520-1521` | High / Medium |
| 4 | Check overlaps the iteration's own work | Informational | `skills/dev-cycle/SKILL.md:195` | Medium |
| 5 | `setsid` children and a leftover HC | Informational | `skills/dev-cycle/SKILL.md:516-522` | Medium |
| 6 | Skill 2.4% larger | Informational | `skills/dev-cycle/SKILL.md` | High / Low |

### Overall Assessment

The change goes the right way: it takes the longest wait off the dispatch path and drops no check. Its costs are one extra land, a longer-lived checkout, more overlap in load and about 3 KB of prose, all small against runs of 7 to 20 minutes. Finding 1 is the one to fix before landing. It is a one-line edit plus its pinned test string, and without it the red path can wait far longer than the hour step 1 allows. Findings 2 and 3 can be accepted or deferred. Whether the time is really saved needs the watch the research doc proposes; nothing in this diff can show it.

## Goal-Alignment Note

- **Success criterion:** "a performance review report of the branch diff, structured per the performance-reviewer skill."
- **Answered:** waits (1, 2, 3), lock contention (1, 4), resource lifecycle of the health checkout and the check's processes (5), and the skill's size (6).
- **Out of scope:** what the check runs and how fast; the release entry reading the `1.` line before it exists (claim 20), which is correctness, not performance.
- **Escalate:** finding 1, together with fact-check claim 13. The two unverified endorsements are fact-check candidates, not confirmed. The suggested `flock` command has not been run.
