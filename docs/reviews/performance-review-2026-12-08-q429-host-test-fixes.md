Commit: dc231859

# Performance Review — branch fix/q429-host-test-fixes

**Scope:** `git diff main...HEAD` (test/scripts/board.bats, test/scripts/build-loop-check.bats)
**Date:** 2026-12-08
**Based on:** docs/reviews/code-fact-check-report-r1.md, -r2.md, -r3.md (0 Incorrect)

## Data Flow and Hot Paths

The diff is test-only. No production script changes.

- `build-loop-check.bats` (`@category fast`): four `rm` → `rm -f` edits, each deleting one loose object file from a throwaway fixture repo under `$BATS_TEST_TMPDIR`. Each runs once per test run. The path is cold.
- `board.bats` (`@category slow`): one test ("repository shapes the checks do not model refuse…", `:487-515`) replaces a config-only reftable fixture with a guarded `git refs migrate` round trip. The guard is a `--dry-run` call. It fails fast on git before 2.46 (and, per fact-check r3 Claim 1, on 2.46–2.47 for a repo with reflogs). Where it succeeds, the test migrates to reftable, runs one `ans`/`refused` pair, and migrates back to files. That is three migrate invocations (dry run, forward, back), all on the `alpha` fixture from `mkrepo`/`offmain`: one commit and two branches (`main`, `work`), so about two refs plus HEAD and their reflogs. The path runs once per run of a slow-category test file. It is cold.

Measured here (git 2.39.5, scratch repo of the same shape, mean of 20 calls; `/home/node/.claude/jobs/34c110b8/tmp/q429perf/timing.txt`):
- `git refs migrate --ref-format=reftable --dry-run`, failing because 2.39 has no `refs` command: **9.81 ms/call**
- the old fixture's `git config` set plus `--unset` pair: **8.98 ms/pair**
- `git rev-parse main`, for scale: **5.30 ms/call**

So on old git the new guard adds about one git process start (~10 ms) to the test. The host's migrate path (git 2.55) could not be timed here because this git has no `refs` command and there is no network.

## Findings

#### Migrate path runs three ref migrations where two would suffice

**Severity:** Informational
**Location:** `test/scripts/board.bats:495-498`
**Move:** Count the hidden multiplications
**Classification:** Micro (constant per-run overhead: one extra migration) / Cold path (one test, once per run of a slow-category file)
**Confidence:** Medium
**Baseline:** no baseline available — flagged as speculative

On a git with a working `refs migrate`, the dry-run guard performs a full migration into a scratch directory under `.git` (fact-check r3 Claim 2, from docs, unverified). The real forward migration and the migration back follow. The work is proportional to the number of refs and reflog entries, which here is about two refs and their reflogs, so each run should cost a few process starts. Expect tens of milliseconds at most against a test that already makes several `board.sh answer` calls. The scratch directory stays inside `$BATS_TEST_TMPDIR`, so it is removed with the test and does not accumulate. This is not worth changing for speed. The dry run also selects the branch, and replacing it with "try the real migration and branch on its exit" would merge a fixture failure into the old-git fallback. That would weaken the "a git that can do neither still fails" property the commit claims (r3 Claim 15, Verified).

**Recommendation:** No change. If the host run on git 2.55 shows this test as unexpectedly slow, time the three `refs migrate` calls there before acting.

## Endorsements

- The `rm` → `rm -f` change removes an unbounded wait: with a tty on stdin, plain `rm` prompted on the read-only object and blocked the run indefinitely. `-f` makes each site a single unlink. [fact-check: claim 7 — Verified; claim 9 — Verified (r3)]
- All four object-deletion sites were changed, so no remaining `rm` in these hunks can prompt. [fact-check: claim 10 — Verified (r3)]
- On git without `refs migrate`, the guard costs about one failing git invocation (9.81 ms measured here on 2.39.5). That is the same order as the config set/unset pair it sits beside (8.98 ms). [unverified — submitted as claim: the guard's added cost on old git is one process start of ~10 ms; measured on a scratch repo of the fixture's shape, not inside the bats run]

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | Migrate path runs three ref migrations where two would suffice | Informational | `test/scripts/board.bats:495-498` | Medium |

## Overall Assessment

The change has no performance risk, and its net effect on run time is positive. The `rm -f` edits remove a tty-dependent indefinite hang, which the Q-429 host run hit for hours (r3 Claim 8, Unverifiable, from the commit message). The board.bats change adds a fixed ~10 ms on old git and, on the host's git 2.55, three ref migrations of a two-ref fixture in one cold test. Nothing scales with data or call count. No profiling is needed before merge. The host's next board.bats run will exercise the migrate path; if that test's time stands out there, that run is the place to measure it.

## Goal-Alignment Note
- Success criterion (restated verbatim): A markdown report at /workspace/.worktrees/wt-q429-fixes/docs/reviews/performance-review-2026-12-08-q429-host-test-fixes.md, structured per the performance-reviewer skill, first line `Commit: dc231859`.
- Answered: yes — the whole diff reviewed, including the cost of the dry-run plus two `refs migrate` calls on the host.
- Out of scope: whether the migrate path succeeds on git 2.55 (correctness, owned by the fact-check's Unverifiable Claims 2, 5 and 13 and the host run).
- Escalate: nothing.
- Decisions I made: timed the old-git guard on a scratch repo shaped like the fixture rather than inside bats, to keep clear of /workspace/.bats.
