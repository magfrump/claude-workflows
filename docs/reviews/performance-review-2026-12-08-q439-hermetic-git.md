Commit: 6311d1ca

# Performance Review — fix/q439-hermetic-git

**Scope:** `git diff main...HEAD` at 6311d1ca: `test/cc-isolated-functions.bats` (+11 lines), `test/hooks/hermetic-git.bash` (+1 comment line). 7cdbf844 adds review reports only.
**Date:** 2026-12-08
**Based on:** docs/reviews/code-fact-check-report-r1.md, -r2.md, -r3.md (all at 6310aa15; 6311d1ca reworded the one comment they found incorrect, with no code change)

## Data Flow and Hot Paths

The change runs once per test, in `setup()` of `test/cc-isolated-functions.bats` (208 tests). The new per-test work is `pin_hermetic_git` (`test/hooks/hermetic-git.bash`): one `mkdir -p`, one fork of `git rev-parse --local-env-vars` inside a command substitution, and some `unset`/`export` builtins. Then `unset GIT_TEMPLATE_DIR`, a builtin. N is fixed at the test count. It grows only when someone adds a test, and only linearly. No production or request path is touched. This is test-harness setup, so the path is **cold**: per test, not per item. The suite's own git work (`git init`, commits, pushes) costs far more than the helper.

Two side effects of the change affect speed:
- `GIT_CONFIG_GLOBAL=/dev/null`, `GIT_CONFIG_NOSYSTEM=1` and `XDG_CONFIG_HOME=<empty dir>` mean each later git call in the test reads less config. The effect is negligible, and if anything it makes those calls faster.
- `unset GIT_TEMPLATE_DIR` puts back git's stock templates, which main also used when the runner had no `init.templateDir`. So each `git init` copies the same `*.sample` hooks as on main. That cost does not change. On a host whose global `init.templateDir` points at a larger template, it shrinks.

Measurements (container, git 2.39.5, bats 1.8.2; probes in `/home/node/.claude/jobs/34c110b8/tmp/q439perf/`):
- `unset $(git rev-parse --local-env-vars)` ×208: **149 ms**, about 0.7 ms each. `mkdir -p` ×208: **131 ms** (`fork.sh`). The helper adds roughly 0.3 s per suite run.
- Whole suite, from `git archive` trees, run in alternation: main **85.4 s** and **97.0 s**; HEAD **86.9 s** and **87.0 s**. All four runs gave 1..208 with 0 not ok (`run-main.out`, `run-head.out` hold the last pair). Another session's bats run (q439h scratch, `hermetic-git.bats`) was running at the same time, so the spread between runs, up to about 12 s, is load noise. The roughly 0.3 s the helper adds is well inside it.

## Findings

No findings.

## Endorsements (evidence-gated)

- The helper's cost to the suite is one `git rev-parse` fork and one `mkdir` per test, about 1.3 ms combined in this container. That is under 0.5% of a measured 85–97 s suite run and smaller than the run-to-run noise. [unverified — submitted as claim]
- The extra work stays in `setup()`, once per test, and moves nothing into a loop. `pin_hermetic_git` has no loop and calls git once. [read: test/hooks/hermetic-git.bash:33-40, test/cc-isolated-functions.bats:21-26]
- `unset GIT_TEMPLATE_DIR` keeps per-`git init` template copying the same as on main for a runner with no global `init.templateDir`. Under the helper's empty template dir, the 8 tests that expect `.git/hooks` failed (the fact-check reports verified this). The fix chose correctness at no added cost. [unverified — submitted as claim]

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| — | No findings | — | — | — |

## Overall Assessment

From a performance view, the change is neutral. It adds constant, cold-path work, one short-lived git fork per test (Micro × Cold, which would rate Informational at most). The measured cost is about 0.3 s against an 85–97 s suite, and the before and after timings cannot be told apart through the noise. Nothing grows with data size, nothing is cached or held, and no resource outlives the test: the empty dir lives under `BATS_TEST_TMPDIR`, which bats removes. Nothing needs fixing, and no further profiling is needed.

## Goal-Alignment Note
- Success criterion (restated verbatim): A markdown report at /workspace/.worktrees/wt-q439-hermetic/docs/reviews/performance-review-2026-12-08-q439-hermetic-git.md, structured per the performance-reviewer skill, first line `Commit: 6311d1ca`.
- Answered: yes — reviewed the whole test-only diff for performance and measured the fork cost and the suite runtime on main vs HEAD.
- Out of scope: correctness of the hermetic pins and the override-log trigger (fixture-git-env.bats test owed?), which belong to the fact-check and other critics.
- Escalate: nothing
- Decisions I made: reported "No findings" rather than an Informational finding for the ~0.3 s fork cost, because it is below the measured noise.
