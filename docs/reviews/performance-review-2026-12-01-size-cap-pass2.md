# Performance Review — docs/size-cap-excludes-generated-output (pass 2)

**Scope:** `git diff a1d52f7a..HEAD` (iteration 1's fix commit dcbac065), excluding the pass-1 review artifacts under `docs/reviews/`; commit a1d52f7a is context only
**Date:** 2026-12-01
**Based on:** `docs/reviews/code-fact-check-report-2026-12-01-size-cap-pass2.md` (11 Verified, 1 Mostly Accurate), and pass 1's `docs/reviews/performance-review-2026-12-01-size-cap-pass1.md`

## Data Flow and Hot Paths

The fix commit changes four files. Three are prose: the step 1a rule sentence in `workflows/pr-prep.md:86`, a trimmed restatement in `skills/code-review/references/chat-synthesis.md:141-142`, and figures in the research doc. None of them changes the step 1a count command, so the count's cost is what pass 1 measured (0.004 s wall for one `git diff --numstat` run on this branch, cold path, a few runs per unit).

The only executable change is `test/pr-prep-size-gate.bats` (`# @category fast`, so it runs on every fast test-gate run). In `setup()`, which runs once per test (three tests), it adds:

- `pin_hermetic_locale` from `test/lib/hermetic-env.bash`: up to four `locale_installed` checks, each reading `locale -a` once. The same helper is already loaded by 16 other suites under `test/`.
- `unset $(git rev-parse --local-env-vars)`: one extra git process per test. Measured here at 0.86 ms per call (mean of 10 runs, 2026-12-01).
- Two exported env vars and a `WORKFLOW_DIR` default: no process cost.

Case 3 adds one more 3-line fixture file (`test/skills/a/b/output/x.md`), so the scratch repo grows from 2 to 3 files.

Whole-file wall time measured after the fix: 0.286 s (`timeout 120 bats test/pr-prep-size-gate.bats`, 3/3 ok, run 2026-12-01 from the perf scratch dir), against pass 1's 0.211 s. Both are single runs, so the ~75 ms difference is within run-to-run noise plus the added `locale -a` and `git rev-parse` calls. It is a fixed cost and does not scale with any input.

No request path, unbounded loop, cache, query or long-lived resource is added or changed.

## Findings

No findings.

Reasoning: every addition is a fixed per-test cost (one `git rev-parse`, a bounded `locale -a` scan, one more fixed-size file), multiplied by exactly three tests. Nothing scales with repo size, unit size or data volume. The scratch repo stays in `BATS_TEST_TMPDIR`, which bats removes after each test, so nothing accumulates. The one non-Verified fact-check item (Claim 8: the `runs/` parenthetical under-names probes and merge tooling) is about wording accuracy and has no cost angle. Because no finding was raised, no finding carries Severity, Location, Evidence, Confidence or Legibility-target fields.

## Endorsements

- The git-isolation lines in `setup()` (`unset $(git rev-parse --local-env-vars)`, `GIT_CONFIG_GLOBAL=/dev/null`, `GIT_CONFIG_NOSYSTEM=1`) keep the scratch repo's git calls off an inherited `GIT_DIR`/`GIT_INDEX_FILE`/`GIT_WORK_TREE`, so the test does its fixed-size work in its own scratch repo, not in the caller's repo. `[fact-check: claim 9 — Verified (executed)]`
- The locale pin reuses the shared `pin_hermetic_locale` helper rather than adding a separate probe. Its cost is bounded: at most four `locale -a` scans per test, and the first installed candidate returns early. `[read: test/lib/hermetic-env.bash:27-80]`
- The added case-3 fixture is 3 lines in one file, so the test stays fixed-size, and the whole file measured 0.286 s, consistent with its `fast` category. `[read: test/pr-prep-size-gate.bats:69-78]`

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| — | No findings | — | — | — |

## Overall Assessment

The fix commit has negligible performance impact. The only runtime change is a few milliseconds of fixed setup per test in a fast-category bats file (0.286 s measured for the file), and the step 1a count command is unchanged from pass 1. No profiling is needed, and nothing in this pass blocks the merge on performance grounds. The fact-check's open item (Claim 8 wording) belongs to the doc author.

## Goal-Alignment Note
- Success criterion (restated verbatim): a report saved to /workspace/.worktrees/wt-2026-12-01-size-cap-excludes-generated-output/docs/reviews/performance-review-2026-12-01-size-cap-pass2.md, structured per the performance-reviewer skill.
- Answered: yes — the fix commit's runtime changes (test setup additions, one fixture file) were measured and cost-assessed; prose changes have no cost.
- Out of scope: commit a1d52f7a (context only, covered by pass 1); wording accuracy of Claim 8 (fact-check and doc author).
- Escalate: nothing
