Commit: bbd41a48

# Performance Review — feat/dispatch-before-health-ends (final confirming pass, HEAD bbd41a48)

**Scope:** `git diff main...HEAD`; steps 0.1, 0.3, 1, 9 and 10 of `skills/dev-cycle/SKILL.md` read whole in the checkout, plus `take_lock` and `check_bats` in `scripts/health-check.sh` and the lock and jobs parts of `scripts/run-tests.sh`
**Date:** 2026-12-23
**Based on:** the fact-check results in shared2.md; the measurements in `docs/working/research-2026-12-22-health-run-cost.md`

**Verdict: nothing Critical, High or Medium. One Low and one Informational finding; neither needs to hold the merge.**

### Data Flow and Hot Paths
One orchestrator runs the iteration. The health check takes 976 to 1180 s after it gets the lock (nine runs on 2026-12-22). It used to block steps 2 to 10; now it overlaps them and is waited for after the dispatch. The scarce resources are:
- the per-repository `health-check.lock`, shared with every build loop's own gate
- the build slots
- the registered worktrees (WT and HC)

The path is cold in request terms: a few to about ten iterations a day. A wait still costs, because no finished loop is collected and no free slot is filled until the iteration ends.

### Findings

#### 1. After a red fast set, a known failure can wait up to an hour for the lock before its fix brief can be dispatched

**Severity:** Low
**Location:** `skills/dev-cycle/SKILL.md:1485-1493`
**Move:** 7, find the contention point
**Classification:** Macro (queueing behind long lock holders) / Cold path (only when the fast set is red)
**Confidence:** Medium. The ordering is in the text; how often a loop holds the lock at that moment is not measured.
**Baseline:** 1006 s, the longest lock wait among the ten runs of 2026-12-22 (`docs/working/research-2026-12-22-health-run-cost.md`, section 1)
**Legibility-target:** for-orchestrator-synthesis

**Evidence:** "A red fast set stops the slow one, so then run that apart before HC goes, in the background and waited for the same way, under the check's own lock" and "`flock -w 3600 -E 75 -o`" [the paragraph goes on to the fix brief, HC's removal, the result and its land, through line 1509]

- **What happens:** the check releases the lock when it exits red. The slow set then queues for it again, now beside loops this same iteration has just dispatched.
- **Cost:** each loop gate ahead of it holds the lock for roughly 16 to 20 minutes. The slow set then runs for about 510 s, the one measured time for it run apart. The wait is capped at 3600 s, after which it exits 75.
- **What is held up:** the result's land, the end of the iteration, the collection of finished loops, and the dispatch of the fix brief into a free slot.
- **Why only Low:** it is bounded and fails loudly. Red runs were 9 of 48, and only those with a red fast set take this path. The lock is right: without it, `health-check.bats` inside the slow set would wait with no limit.
- **Not the accepted item:** "no time limit on the wait for the check" covers the check itself, not this second queue.

**Recommendation:** Accept for this merge. If the watch shows it happening, shorten `-w` for this command (the exit 75 path already records that the slow set did not run), or write and land the fix brief before the slow set.

#### 2. The slow-set command fixes `--jobs 8`, where the check lowers it to the core count

**Severity:** Informational
**Location:** `skills/dev-cycle/SKILL.md:1488`; compare `scripts/health-check.sh:417-422`
**Move:** 10, price the deployment environment
**Classification:** Micro / Cold path
**Confidence:** High on the difference, Low on any effect
**Baseline:** no baseline available — flagged as speculative
**Legibility-target:** for-author

**Evidence:** "`scripts/run-tests.sh --slow --jobs 8`" against "`(( cores < jobs )) && jobs=$cores`" [inside `check_bats`, which goes on to run both sets]

The check uses 8 jobs or `nproc` when lower, and honours `HEALTH_CHECK_JOBS`. This command does neither. `nproc` is 16 here, so nothing changes today. On a machine with fewer than 8 cores it would oversubscribe and make load flakes likelier during triage.

**Recommendation:** None needed now.

### Checked, and not findings
- **Recursion:** the slow-set command does not set `HEALTH_CHECK_SKIP_BATS=1`, which `check_bats` does set. The slow suite that runs the whole script, `test/scripts/health-check.bats`, exports it itself at line 19, so there is no nested full run.
- **The new "starts at once" wait rule:** I found no spin. It needs an uncollected notification, or a free slot plus a fix brief "that step 10 can dispatch", and either is used up by the next iteration.
- **The extra land:** one more commit and gate pass per checked iteration. It reads as `chore`, so it does not itself cause another check (verified by the branch's own test).
- **HC's lifetime:** it is longer only by the triage, any slow set run apart, and any gap between the check's exit and step 10. Each exit path in steps 1 and 10 names its removal.
- **New tests:** the five took about 2.6 s in total here (50, 42, 1094, 340 and 1051 ms, all passing), at a 1-minute load of 1.6. Their file is not the one that bounds the fast set (136 s against 358 s in run 1).
- **Accepted items:** I found no reason to reopen any of them.

### Endorsements (evidence-gated)
- The check starts in step 1, and the text puts the dispatch and its land before the wait, so the main wait no longer precedes the dispatch. `[read: skills/dev-cycle/SKILL.md:495-498, 1471-1483]`
- The slow-set command takes the same lock file as the check, with a bounded wait and exit 75. `[fact-check: the flock line, run with a stub runner — verified]`

### Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | Known red can wait up to an hour for the lock before its fix is dispatched | Low | `skills/dev-cycle/SKILL.md:1485-1493` | Medium |
| 2 | `--jobs 8` fixed, not lowered to the core count | Informational | `skills/dev-cycle/SKILL.md:1488` | High |

### Overall Assessment
The change moves an 18-minute wait from before the dispatch to after it and adds no unbounded work of its own. Its price is overlap load and a later reaction to a real red; both are written down, and the watch in the research doc counts the overlap's effect. Finding 1 is the only added wait I found that is not already on the accepted list. The saving itself is unproven until the watch has its ten iterations.

## Endorsed claims for verification
- The slow set run apart cannot start a nested full suite run, because `health-check.bats` exports `HEALTH_CHECK_SKIP_BATS=1` itself: `test/scripts/health-check.bats:19`, `scripts/health-check.sh:406-409`. I read this and did not run it.
- A run under `HEALTH_CHECK_LOCK_HELD=1` takes no lock, so suites inside the slow set do not wait on their own holder: `scripts/health-check.sh:1074`. Read only.
- `flock -o` closes the lock's descriptor in the child, so a process a suite leaves behind does not keep the lock: `skills/dev-cycle/SKILL.md:1488`, `scripts/health-check.sh:1066-1068`. Read only.
- After a red fast set, `check_bats` returns and shellcheck and the later checks still run, so running only the slow set apart covers what was missed: `scripts/health-check.sh:434-438, 1105-1114`. Read only.

## Goal-Alignment Note
- **Success criterion:** "every meaningful cost, wait, contention or resource-lifecycle problem the diff introduces, with severity, or a clear statement that there is none."
- **Answered:** yes. One Low, one Informational, nothing that blocks.
- **Out of scope:** what the check runs and how fast it is; the accepted items listed in shared2.md.
- **Escalate:** nothing.

Cleanup: my one probe (the five new tests, under `timeout`) has exited. I changed nothing in the checkout.
