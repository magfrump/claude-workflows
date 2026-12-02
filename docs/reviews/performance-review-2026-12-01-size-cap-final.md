# Performance Review — docs/size-cap-excludes-generated-output (pass 3, final)

**Scope:** full branch, `git diff main...HEAD` (review artifacts under `docs/reviews/` left out); commits a1d52f7a, dcbac065, a0d39980, d8faba25
**Date:** 2026-12-01
**Based on:** Stage 1 merged fact-check summary (k=3; `docs/reviews/code-fact-check-report-2026-12-01-size-cap-final-r{1,2,3}.md`) as quoted in the pass-3 shared context

## Data Flow and Hot Paths

The branch changes one shell pipeline and adds one test file; the rest is prose.

- `workflows/pr-prep.md:253-261`: step 1a's count is `git diff --numstat "$BASE"...HEAD` with pathspecs, piped to `awk`. It runs once per review unit before the review-fix loop, and again at each size re-check. That is a **cold path**: a handful of runs per branch, operator- or agent-invoked, and nothing waits on it for latency. The change adds two exclude pathspecs (`':(top,exclude)runs/'`, `':(top,exclude,glob)test/skills/*/output/**'`). Git matches pathspecs against changed paths before it computes per-file diffs. Excluding more paths therefore means less diff work, not more.
- `test/pr-prep-size-gate.bats` (new, `# @category fast`): 3 cases. Each case runs `git init` plus one or two commits in `BATS_TEST_TMPDIR`, writes ≤ 300-line files with `seq`, and runs the count once. It runs once per `scripts/run-tests.sh --fast`/`--all` invocation. That is a cold path for production, but it sits in the fast suite, whose stated budget is "<1s each" (`scripts/run-tests.sh:26`).
- The guide, checklist and chat-synthesis edits are prose and run nothing.

Measured in this pass (scratch: `.../pass3/perf/bats-run.txt`, `.../pass3/perf/count-timing.txt`):
- The whole new bats file: 0.296 s wall for the three cases together, inside the fast-suite budget.
- The count on this branch: 0.004 s (old pathspec) against 0.003 s (new pathspec), both printing 93.
- The new count over merge 4f1e4150 (16,087 old-count lines, all `test/skills/*/output/`): 0.002 s, printing 0.

## Findings

No findings.

Reasoning:
- **Hidden multiplication.** The count runs once per gate check, and nothing calls it in a loop. The test's `setup()` repeats `git init` and one `grep` per case (3 cases). The measured total is 0.3 s.
- **Size of N.** N is the number of changed paths in one unit. The largest recent unit was about 16k changed lines, and the count over it takes milliseconds. The exclusions shrink N for data-only units.
- **Wrong place.** No work moved toward a hotter path. The doc's count line is read once in `setup()` per case, which is trivial.
- **Memory and resources.** `awk` keeps one scalar. Bats removes the scratch repos with `BATS_TEST_TMPDIR`, and no process outlives a case. The test starts no background process.
- **Asymptotics.** Pathspec matching is linear in changed paths times pathspec count (now 4). The `glob` magic adds one fnmatch per path and no recursion beyond the single `**` suffix.
- **Fact-check.** None of the non-Verified clusters (M1 to M7) makes a performance claim. M6 (`GIT_LITERAL_PATHSPECS=1` gives a false red) is a correctness and hermeticity note with no cost.

## Endorsements

- Adding exclude pathspecs to step 1a's `git diff --numstat` does not make the count slower: git filters paths before it computes per-file diffs, so excluded data-only paths are never diffed. Measured once here at 0.003 s against 0.004 s (one run each, not a benchmark) `[unverified — submitted as claim]`
- `test/pr-prep-size-gate.bats` fits the `fast` category budget (<1s per test): it measured 0.296 s wall for all three cases in one run on this host `[unverified — submitted as claim]`

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| — | No findings | — | — | — |

## Overall Assessment

The change has no performance cost worth raising. The only executable change is a cold-path count command that now diffs fewer paths. The new test is a sub-second fast-suite file with per-test scratch repos that bats cleans up. Nothing here needs profiling. The single-run timings above are offered as claims for the fact-check intake, not as a benchmark.

## Goal-Alignment Note
- Success criterion (restated verbatim): a report saved to /workspace/.worktrees/wt-2026-12-01-size-cap-excludes-generated-output/docs/reviews/performance-review-2026-12-01-size-cap-final.md, structured per the performance-reviewer skill.
- Answered: yes — full branch reviewed for performance; no findings, two endorsements submitted as claims
- Out of scope: prose-only accuracy issues (M1–M7) belong to fact-check and the other critics; hostile-author cases (S1)
- Escalate: nothing
