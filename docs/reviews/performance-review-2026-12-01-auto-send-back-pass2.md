# Performance Review — fix/auto-send-back-skips-cap-gate, loop pass 2

**Scope:** `git diff 91cea010..2e41610f` (`workflows/review-fix-loop.md` § Hard cap, `test/skills/review-fix-discipline.bats`, `docs/working/research-2026-12-01-auto-send-back-skips-cap-gate.md`)
**Date:** 2026-12-01
**Based on:** `docs/reviews/code-fact-check-report.md` (Stage 1, k=1), as summarised in the shared review block, plus timings measured for this pass (below)

## Data Flow and Hot Paths

The range makes two changes that cost something to run:

1. **The 4-line bash block in § Hard cap.** It runs once per send-back pass, and only on a branch that has already used its three iterations. That path is cold. The dev cycle caps send-backs per brief, so each brief runs the block at most a few times (pass 1 report, endorsement 1). The block runs one `sed` over the rubric, `git merge-base --is-ancestor`, `git merge-base`, one `git merge-tree --write-tree --name-only --no-messages`, a `grep` over the conflicted-path list, and one `git diff --quiet` limited to paths outside `docs/`. Each git step costs in proportion to the paths that changed between the merge base and the tips, not to the length of history.
   - **Measured:** about 0.014–0.039 s wall per run. Method: 3 runs on each path in a `--shared` scratch clone of this branch (5,196 commits, 5,437 tracked files). Paths: the ancestor-reject path (exit 1), the full path with REVIEWED = HEAD (exit 0), and the full path after merging the current `/workspace` main into the branch (exit 0). Host load average was about 7.7 on 16 cores. The send-back pass also runs a test suite, and the block is negligible next to it.
2. **The new bats case "the send-back block exits 0 only for an unchanged code diff".** It runs every time the file runs, so it runs on every `scripts/run-tests.sh --fast` invocation. The case builds a scratch repo with about 15 commits, 7 merges, resets and checkouts, and runs the extracted block seven times. In total it starts about 60–80 short git processes.
   - **Measured:** 3 runs of each, all under `timeout`, at the same host load:
     - the new case alone (`bats -f "only for an unchanged"`): 0.453–0.471 s wall
     - the neighbouring string-pin case alone (`bats -f "skips the cap decision"`): 0.136–0.151 s wall
     - the whole file (7/7 pass): 0.739–0.786 s wall
   - So the new case adds roughly 0.3 s to the file.
   - The `fast` category is defined as "pure function tests, <1s each" (`scripts/run-tests.sh:26`). The case runs under 0.5 s, so it meets that limit with room to spare, even on a loaded host.
   - Many other `# @category fast` files already build scratch git repos: `test/scripts/build-loop-check.bats`, `build-loop-merge.bats`, `dev-cycle.bats` and `fixture-git-env.bats`, among others. So the tag matches the repo's practice.

Pass 1's two performance findings:
- **Finding 1 (reach: conflict send-backs, and gap fixes made without merging main):** addressed by A1/A2. The run case's first two outcomes exercise exactly those two passes and expect exit 0.
- **Finding 2 (`--write-tree` leaves unreferenced loose objects):** applies unchanged to the new block. The new block calls `--write-tree` once per run, as the old command did. It is not re-filed here.

## Findings

No findings.

## Endorsements (evidence-gated)

- The block skips `merge-tree` and `diff` when REVIEWED is missing or not an ancestor of HEAD. Its first line ends in `|| exit 1`, so the reject path costs one `sed` and one `merge-base`. [read: workflows/review-fix-loop.md:35]
- The conflicted-path filter runs over `merge-tree`'s output, which it already holds in memory. It starts no second merge or diff, so handling the docs-only conflict case adds no extra git process to the block. [read: workflows/review-fix-loop.md:36-38]
- The run case keeps all its git state in `$BATS_TEST_TMPDIR` and needs no network, so its cost stays local and bounded. [read: test/skills/review-fix-discipline.bats:83-139]. Note that fact-check Claim 26, under an inherited `GIT_DIR`, is a hermeticity issue, not a cost issue, and is owned by the test-strategy escalation.

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| — | No findings | — | — | — |

## Overall Assessment

The fix costs very little to run. The workflow block takes tens of milliseconds, on a cold path that runs a few times per brief at most. The new bats case adds about 0.3 s to a `fast` file, and the whole file stays under 0.8 s, inside the category's "<1s each" limit. Both figures were measured, not estimated. The fix also closes the reach gap that pass 1's Low finding priced: conflict send-backs and gap fixes without a merge can now exit 0, so they no longer pay a review pass and an owner question. The loose objects from `merge-tree --write-tree` remain as pass 1 described them: Informational, and pruned by gc. Nothing needs profiling.

## Goal-Alignment Note
- Success criterion (restated verbatim): a markdown report saved to docs/reviews/performance-review-2026-12-01-auto-send-back-pass2.md in the worktree, structured per the performance-reviewer skill.
- Answered: yes. I measured the run case against the `fast` category limit and timed the block on three paths. Both are well within budget.
- Out of scope: the hermeticity of the run case under `GIT_DIR` (Claim 26), and the accuracy of the rubric sha (Claims 2b and 8b). Neither is a cost question, and both are escalated elsewhere. Findings that assume a hostile author are also out of scope (S1).
- Escalate: nothing.
- Decisions I made: I did not re-file pass 1's Informational finding about loose objects, because the new block behaves the same way. I took "<1s each" from `scripts/run-tests.sh:26` as the `fast` threshold.
