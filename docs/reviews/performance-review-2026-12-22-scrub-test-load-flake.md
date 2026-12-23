Commit: 047b7c28

# Performance Review: fix/scrub-test-load-flake

**Scope:** `git diff main...HEAD` (test/scripts/dev-cycle.bats, docs/working/research-2026-12-22-scrub-test-load-flake.md)
**Date:** 2026-12-22
**Based on:** docs/reviews/code-fact-check-report-2026-12-22-scrub-test-load-flake.md (pass 1)

Probe scripts are in `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-scrub-test-load-flake/a-perf` (`p.sh`, `q.sh`). They were run once each at a load average of 11 to 21 on the 16-CPU machine, with no load loops added. No probe is left running.

## Data Flow and Hot Paths

The diff changes how one bats test bounds two runs of `scripts/dev-cycle.sh`. Each run is a tree of processes: the outer shell, a body (bash plus many short awk, sed and git children) and two perl scrubs, one per output stream. `ulimit -t 12` is inherited by every process and counted for each one separately. `timeout 300` bounds the whole tree. The path is **cold**: test code, run once per suite, in a file tagged `fast` that the health check runs with up to 8 jobs.

Direct answers:

- **Is a CPU limit sound here?** Yes. The regression guarded against is CPU work in one perl process, which is what the limit counts.
- **Is 12 s well placed?** Yes. It must sit between the worst fast reading (4.72 s, every CPU busy) and the best slow one (50.3 s, quiet). The geometric middle is 15.4 s, or 12.9 s if the authoring host's old 35 s figure is the slow end.

| Machine | Present scrub | Room before a false failure | Restart-per-layer scrub |
|---|---|---|---|
| this one, quiet | 1.2 to 1.4 s | 8.7 to 9.8 times | 50.3 s, 4.2 times over |
| this one, every CPU busy | up to 4.72 s | 2.5 times | about 109 s, 9 times over |
| 4.2 times faster than this one, quiet | about 0.3 s (scaled) | about 40 times | passes: the check goes silent |
| 2.5 times slower than this one, every CPU busy | about 12 s (scaled) | none: a false failure | fails |

## Findings

#### 1. Slow work spread over many processes is no longer caught

**Severity:** Low
**Location:** `test/scripts/dev-cycle.bats:173`
**Move:** Count the hidden multiplications
**Classification:** Macro (cost grows with the number of children) / Cold path (test)
**Confidence:** High
**Baseline:** 39.9 s wall for a passing run of the 80 KB fixture (`q.sh`, load average 11)
**Legibility-target:** for-author

Evidence:
```bash
bounded() { timeout 300 bash -c 'ulimit -t 12 || exit 99; exec bash "$1"' _ "$DC"; }
```
The old limits covered the total time of the run, so they also caught a slow digest body. The new limit resets for each child. I added 40 short perl children to a scratch copy of `dev-cycle.sh`: the run used 36.5 s of CPU and 39.9 s of wall time and ended 0 with section 8 present. The same copy failed `timeout 20` and `timeout 10` with 124. A real change of this shape would be a new fork per digest line, on 1200 lines. The same blind spot covers a run that sleeps or waits for less than 300 s. The test is named for the scrub, so this loss is acceptable, but neither the comment nor the research doc's candidate table states it.

**Recommendation:** Add a few words to the comment, for example "slow work split over many processes is not caught". No code change is needed.

#### 2. A hang now holds a test slot for 300 s instead of 10 or 20 s

**Severity:** Low
**Location:** `test/scripts/dev-cycle.bats:173`, `:181`, `:187`
**Move:** Find the contention point
**Classification:** Micro (fixed cost, only on failure) / Cold path (test)
**Confidence:** Medium
**Baseline:** 140 s for one full suite run at `--jobs 8` (comment in `scripts/health-check.sh`, line 393)
**Legibility-target:** for-orchestrator-synthesis

Evidence:
```bash
{ echo "status $status (137 = a process passed 12 s of CPU, 124 = hung for 300 s, 99 = no CPU limit set), or the digest was cut short"; return 1; }
```
A blocking hang costs up to 300 s, about twice a full suite run, while the health check holds its lock and other sessions wait. It is paid once at most, because `finished` fails the test at the first bad run. A hang that spins in one process ends at 12 s of CPU, so only a blocked process or an endless chain of short children reaches 300 s. A smaller value would do: the slowest good run recorded for this command is 28.5 s, so 120 s leaves about 4 times that.

**Recommendation:** Optional: lower 300 to 120. Keeping 300 is defensible, since the cost arises only when the code is already broken.

#### 3. Room for a slower, contended machine is 2.5 times, and the test does not say what to do when it runs out

**Severity:** Low
**Location:** `test/scripts/dev-cycle.bats:183-184`, `docs/working/research-2026-12-22-scrub-test-load-flake.md` ("Falsifier")
**Move:** Price the deployment environment
**Classification:** Micro (constant factor) / Cold path (test)
**Confidence:** Medium
**Baseline:** 4.72 s of CPU for the scrub with every CPU busy (research doc; the raw log was not kept, fact-check claim 7)
**Legibility-target:** for-author

Evidence:
```bash
# scrub took 3.4 to 4.7 s of CPU; restarting each line per layer took 109 s.
```
CPU seconds for the same work varied from 1.2 s (quiet) to 4.72 s (busy) on this one machine. A machine 2.5 times slower, equally busy, would fail with 137 on good code. The comment gives only the busy figures, so a reader cannot see that 12 s sits between 1.2 to 4.7 s and 50 to 109 s. The research doc names the fallback (compare the CPU of two inputs), but the test does not point there.

**Recommendation:** Give both ranges in the comment: 1.2 s quiet to 4.7 s busy, against 50 s to 109 s. This also settles fact-check claim 21. Keep 12 s.

#### 4. The limit on the 80 KB run cannot tell a fast scrub from a slow one

**Severity:** Informational
**Location:** `test/scripts/dev-cycle.bats:167-168`, `:180-181`
**Move:** Ask "what's the size of N?"
**Classification:** Micro / Cold path (test)
**Confidence:** High
**Baseline:** 0.49 s of CPU for the whole 80 KB run with the restart-per-layer scrub (`p.sh`, load average 14)
**Legibility-target:** for-author

Evidence:
```bash
# 1000 nested layers inside the cut are removed entirely; a 80 KB line is cut
# (which is what bounds the scrub's work) and the run stays fast.
```
The fixture has one nested line of 1000 layers, and its 80 KB line has no nesting. The present scrub's run used 0.56 s of CPU and the slow scrub's 0.49 s, so neither the old 20 s nor the new 12 s separates them. Moving this run from `timeout 20` to `bounded` therefore loses no scrub detection. What it loses is finding 1's total-time check on the body. The run's value is its output assertion at line 182, which does check the cut.

**Recommendation:** None required. If the comment is edited, say that the speed check is the 1200-line run.

#### 5. Moderate slowdowns pass, as they did before

**Severity:** Informational
**Location:** `test/scripts/dev-cycle.bats:186-187`
**Move:** Check the asymptotic behavior, not just the constant
**Classification:** Micro (constant factor) / Cold path (test)
**Confidence:** Medium
**Baseline:** 2.02 s of CPU for the present scrub alone on the 1200 lines (load average 21)
**Legibility-target:** for-orchestrator-synthesis

Evidence:
```bash
run --separate-stderr bounded
finished
```
A scratch scrub that resumes 80 bytes back instead of 3 took 12.3 s of CPU, about 6 times the present one. The new limit stopped it (137), and so did the old 10 s limit (124). On a quiet machine a slowdown must reach about 9 times before 12 s trips, so a scrub 5 times slower passes there. The old limit had a similar gap: the present run took 3.0 s of wall time against 10 s, with 2 s of that in the scrub. The test catches a change of complexity class, which is its stated purpose, and not a constant factor.

**Recommendation:** None. Candidate 5 in the research doc would be the way to tighten this, and nothing calls for it now.

#### 6. Five earlier runs in the same test have no limit at all

**Severity:** Informational
**Location:** `test/scripts/dev-cycle.bats:163-164` (not changed by this branch)
**Move:** Trace the lifecycle (of the process)
**Classification:** Micro / Cold path (test)
**Confidence:** High
**Baseline:** no baseline available — flagged as speculative
**Legibility-target:** for-orchestrator-synthesis

Evidence:
```bash
for env in "" PERL_UNICODE=SDA PERL5OPT=-CSD PERLIO=:utf8 PERLIO=:raw:utf8; do
    run --separate-stderr env $env bash "$DC"
```
A hang that does not depend on the large fixtures would block here, before `bounded` is defined, and never end. The 300 s limit covers only hangs that fixtures 003 or 004 trigger. This was already so on main.

**Recommendation:** Out of scope for this branch. No action.

## Endorsements (evidence-gated)

- The limit counts CPU per process, reaches the scrub's perl, ignores waiting, and kills with SIGKILL. `[fact-check: claim 18 — Verified]`
- With the restart-per-layer scrub, the new test fails at the 1200-line run with status 137. `[fact-check: claim 9 — Verified]`
- Under 32 busy loops the new test passed where the old one failed (3 of 3 each in the rerun). `[fact-check: claim 8 — Verified]`
- If the CPU limit cannot be set, the run ends 99 instead of continuing unbounded. `[fact-check: claim 20 — Verified]`

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | Slow work spread over many processes is no longer caught | Low | `test/scripts/dev-cycle.bats:173` | High |
| 2 | A hang holds a test slot for 300 s | Low | `test/scripts/dev-cycle.bats:173` | Medium |
| 3 | 2.5 times room on a busy machine; comment gives only busy figures | Low | `test/scripts/dev-cycle.bats:183-184` | Medium |
| 4 | The 80 KB run's limit cannot detect a slow scrub | Informational | `test/scripts/dev-cycle.bats:180-181` | High |
| 5 | Moderate slowdowns pass, as before | Informational | `test/scripts/dev-cycle.bats:186-187` | Medium |
| 6 | Five earlier runs have no limit (existing) | Informational | `test/scripts/dev-cycle.bats:163-164` | High |

## Overall Assessment

The change is sound and nothing here blocks the merge. The CPU limit measures the quantity the test cares about, and 12 s is close to the middle of the measured gap. A slow scrub now costs about 12 s of CPU before the test fails. The real loss is the total-time check on the digest body (finding 1), which was incidental and deserves a few words in the comment. The most useful edit is to that comment: state the quiet and busy ranges and what the limit does not catch. No further benchmarking is needed.

## Goal-Alignment Note

- **Success criterion:** a markdown report saved to docs/reviews/performance-review-2026-12-22-scrub-test-load-flake.md in the worktree, structured per the performance-reviewer skill.
- **Answered:** whether a CPU limit is sound; where 12 s sits for faster, slower and contended machines; what the per-process limit misses, including the 80 KB run; what a hang and a slow run cost the suite.
- **Out of scope:** the survey of other tests' limits, the doc's factual errors (fact-check claims 2, 5, 6, 14, 19), and the unbounded runs at lines 163-164.
- **Escalate:** nothing.
