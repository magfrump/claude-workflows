# Performance Review — docs/size-cap-excludes-generated-output (pass 1)

**Scope:** branch diff `git diff main...HEAD` (commit a1d52f7a; 6 files, +153/-9)
**Date:** 2026-12-01
**Based on:** `docs/reviews/code-fact-check-report-2026-12-01-size-cap-pass1.md` (summary in the pass-1 shared context)

## Data Flow and Hot Paths

The diff is mostly prose: pr-prep step 1a's size-gate sentence, three restatements of the cap (two guides, the code-review chat-synthesis reference) and a research doc. The only executable parts are:

1. **The step 1a count command** (`workflows/pr-prep.md:238`): one `git diff --numstat "$BASE"...HEAD` with two more exclude pathspecs, piped to `awk`. It runs once per review unit, at the start of pr-prep and at each review-fix size re-check. Cold path: a handful of runs per unit, each well under a second. Measured here: 0.004 s wall for this branch's count (86 lines).
2. **`test/pr-prep-size-gate.bats`** (`# @category fast`): three tests, each creating a scratch git repo in `BATS_TEST_TMPDIR` with at most seven small files (`seq 1 N`, N ≤ 300). It runs in the fast suite on every test-gate run. Measured here: 0.211 s wall for the whole file (`timeout 120 bats test/pr-prep-size-gate.bats`, run 2026-12-01 in the worktree; output in the perf scratch dir).

No request path, loop over unbounded data, cache, query or long-lived resource is added or changed.

## Findings

No findings.

Reasoning: the count command stays one `git diff` invocation per gate check, so no hidden multiplication. N is the unit's changed-file count, and the new pathspecs only take paths away from what is counted. The test fixture is fixed-size (≤ 7 files, ≤ 300 lines each), and `BATS_TEST_TMPDIR` is removed by bats after each test, so nothing accumulates across runs. Its measured 0.211 s fits the fast category. The fact-check's Incorrect and Mostly Accurate items (the `runs/` line-count figure, the unpinned single-level glob) are about accuracy and test coverage, not cost, so they carry no performance angle for this critic.

## Endorsements

- Adding `':(top,exclude)runs/'` and `':(top,exclude,glob)test/skills/*/output/**'` should make the count *cheaper* on data-heavy units (for example 16,087 lines under `test/skills/*/output/` in merge 4f1e4150), because git applies pathspec filtering before it computes per-file numstat, so excluded blobs are never diffed. `[unverified — submitted as claim]`
- `test/pr-prep-size-gate.bats` reads the doc's count line once in `setup()` and writes it to a per-test script file, not a re-parsed string; each test builds one scratch repo with no network or external binaries, and the whole file ran in 0.211 s. `[read: test/pr-prep-size-gate.bats:1-68]`

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| — | No findings | — | — | — |

## Overall Assessment

This is a documentation and gate-definition change with negligible performance impact. The only executable changes are a cold-path `git diff` pathspec (four count runs per unit at most in practice, milliseconds each) and a fast-category bats file measured at 0.211 s. No profiling or benchmarking is needed. For performance, nothing blocks the merge. The fact-check's open items (the `runs/` code-line figure and the unpinned glob depth) belong to the doc and test owners, not this critic.

## Goal-Alignment Note

- **Goal:** step 1a's size count leaves out generated report output and review-run data (`test/skills/*/output/`, `runs/`), the cap's restatements point at that count, and a test pins it.
- **Does this review serve it?** Yes, narrowly. It confirms the changed gate adds no meaningful cost to pr-prep or the fast test suite. It does not assess whether the exclusions are correct or complete; that belongs to the fact-check and the other critics.
- **Out of scope / not covered:** whether the excluded paths should count (owner decision Q-376 line B1, the archived owner answer on whether reports count toward the cap), and test coverage of the glob depth (escalated by the fact-check to the test author).
