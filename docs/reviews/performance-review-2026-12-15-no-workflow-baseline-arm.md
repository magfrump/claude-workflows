Commit: 9bcb7e1f

# Performance Review: feat/no-workflow-baseline-arm, lines changed in 19b702d5

**Scope:** partial: `git diff 3147a00a..19b702d5` (4 files, +12/-12), read as those lines stand at HEAD 9bcb7e1f. The rest of the branch is context only.
**Date:** 2026-12-23
**Based on:** the stage-1 merged code-fact-check summary (k=3) in the shared review block.

## Data Flow and Hot Paths

The diff changes three kinds of line, none on a hot path:

- **Two `unset` lines** (`test/generate-reports.bats:18`, `test/generate-reports-web-grant.bats:18`). Each adds one name to a shell builtin that runs once per test in `setup()`: 49 and 5 tests. No process is started. Cold.
- **Comments** in `test/generate-reports-arm.bats` (header and the note above the stub). They sit outside the stub's heredoc, so they are not in the generated stub either. No runtime.
- **Prose** in the research doc. No runtime.

`generate-reports.bash` and `runner-contract.bash` are not in the diff. With `REPORT_ARM` unset, the generator takes its default `skill` arm (`generate-reports.bash:136`), which does the same work these two suites did before when nothing was exported.

The `cd /` that the later merges added to two teardowns does not interact with the `unset` lines.

**Measured** (`bats --timing`, one run each, 2026-12-23, this sandbox, HEAD 9bcb7e1f; sums of per-test times):

| Suite | Tests | Result | Sum | Slowest test |
|---|---|---|---|---|
| `generate-reports-arm.bats` | 8 | all pass | 2,433 ms | 587 ms |
| `generate-reports-web-grant.bats` | 5 | all pass | 1,186 ms | 375 ms |
| `generate-reports.bats` | 49 | all pass | 15,651 ms | 3,190 ms |

These are the current cost of the suites, not a before/after comparison; no run was made at 3147a00a. Sibling review agents were running the same suites at about the same time, so the times may be inflated.

## Findings

No findings.

The fact-check's cost item (Claim 5) is an accuracy point in prose, not a performance problem. The committed dd4 baseline transcript gives 0.0354664 USD, which rounds to 0.035, where the doc says 0.036. The other three figures round as written (0.0333632, 0.0213838, 0.01831). It stays with the fact-check stage.

## Endorsements

- Adding `REPORT_ARM` to the existing `unset` line extends a shell builtin and starts no process, so it adds no measurable time to either suite's `setup()`. `[unverified — submitted as claim]`
- With `REPORT_ARM` unset, the generator falls to the `skill` arm by default. `[read: test/skills/generate-reports.bash:136-138]`

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| - | No findings | - | - | - |

## Overall Assessment

The commit has no performance surface beyond one more name in a per-test `unset`. Nothing needs a fix, a profile or a benchmark before merge.

## Goal-Alignment Note
- Success criterion (restated verbatim): A markdown report saved to the output path below, structured per the performance-reviewer skill.
- Answered: yes, no findings on the scoped diff
- Out of scope: the rest of the branch; accuracy of the doc's figures and comments (fact-check stage)
- Escalate: nothing
