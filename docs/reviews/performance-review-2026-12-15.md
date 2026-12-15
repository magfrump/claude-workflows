Commit: f732ad6c

# Performance Review — feat/no-workflow-baseline-arm, pass 2 (f9aeebed..f732ad6c)

**Scope:** partial: f9aeebed..f732ad6c only (fixes for review pass 1: `test/skills/generate-reports.bash`, `test/skills/runner-contract.bash`, `test/generate-reports-arm.bats`, `docs/working/research-2026-12-15-no-workflow-baseline-arm.md`). Commits 9c29f339..f9aeebed are context, not under review.
**Date:** 2026-12-15
**Based on:** pass-2 code-fact-check summary (k=1: no Incorrect, no Stale, one Mostly Accurate on research doc line 17) and the settled override rows in the review-2 stage-2 brief.

## Data Flow and Hot Paths

The range changes three code paths, all cold:

- **Fixture collection in `generate-reports.bash` (lines 409-428, read whole).** One loop over `$FIXTURE_DIR/*`, run once per operator invocation of the generator. It now also refuses any fixture whose name ends in `.no-workflow`, with `exit 1` before the `generate_one` loop at line 438 starts. N is the number of fixtures for one skill: 184 skill-arm and no-workflow reports exist across all `test/skills/*/output/`, and the largest single skill has 23 (`fact-check`), so N is in the tens. The expensive step, one headless `claude -p` model run per fixture, sits in `generate_one` and is not touched by this range.
- **`skill_has_reports` in `runner-contract.bash` (lines 144-151, read whole).** Called once per `@needs-reports` suite by `scripts/run-tests.sh:429`, and once per report load by `test/skills/eval-helpers.bash:58` and `test/skills/helpers.bash:39` (all callers opened). The change adds one string match per globbed file and skips `*.no-workflow.report.md`. The loop still returns on the first skill-arm report, so the worst case is the number of no-workflow reports for one skill: 5 today, for divergent-design.
- **`test/generate-reports-arm.bats`.** Two new tests and `run`-based negations, run against a strict `claude` stub. This is the only path with a measured cost (below).
- The research-doc hunks are prose and have no runtime.

Measured: `timeout 300 bats --timing test/generate-reports-arm.bats` at f732ad6c, 2026-12-15 in this sandbox, passed 8/8. The two tests this range adds took **293 ms** (reserved-infix refusal) and **958 ms** (`skill_has_reports` arm split), against **7,542 ms** for the eight tests together (sum of the per-test `--timing` figures). Output is in `/tmp/claude-1000/s/793368012320/scratchpad/2026-12-15-no-workflow-baseline-arm/review-2/perf/bats.txt`. No bats or stub process was left running afterwards (checked with `ps`).

## Findings

No findings.

None of the range's changes adds work on a hot path, a loop with an unbounded N, a resource left held, or a boundary crossing. The added cost is about 1.25 s of stub-backed fast-suite time (measured above) plus one string comparison per fixture or report file, all Micro × Cold, which the skill's calibration places at Informational. That is too small to report. The fact-check's two scope notes have no performance effect. On claim 20, a wrong-type `.no-workflow` entry is skipped by the `-d`/`-f` test before the new check, so it costs nothing and starts no run. On claim 25, nothing reads the stale harness hash in the no-workflow stamps, so they trigger no extra work.

## Endorsements

- The reserved-infix check sits in the fixture-collection loop, and that loop runs to completion before the `generate_one` loop starts. So a misnamed fixture stops the whole invocation before any paid `claude -p` run, rather than after the fixtures sorted ahead of it have already run. Test 7 asserts the stub recorded no call for either arm. `[read: test/skills/generate-reports.bash:409-439]`
- `skill_has_reports` keeps its early `return 0` on the first matching skill-arm report. The new exclusion is a single `[[ ... ]]` pattern test per file with no subprocess, so the call cost of all three callers is unchanged in complexity class (O(files in one skill's output dir), N ≤ 23 today). `[read: test/skills/runner-contract.bash:144-151]`
- The new bats test 8 makes two generator runs against the stub, and test 7 makes two refusals that return before any stub call. Their measured cost is 958 ms and 293 ms (bats `--timing`, this pass), which fits a `@category fast` suite. `[read: test/generate-reports-arm.bats:196-218]`

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| — | No findings | — | — | — |

## Overall Assessment

From a performance standpoint this range is a set of correctness and wording fixes on cold, operator-run paths. The expensive unit (one model run per fixture per arm) is unchanged, and the one behavioural addition, the reserved-infix refusal, fails before any model run, so it can only prevent spend. The added suite time is measured at about 1.25 s across two stub-backed tests. Nothing here needs profiling or a fix before merge. The settled override rows (CLAUDE_FLAGS word-splitting, runner scope, the RETURN trap, variadic `--tools`, naming) are outside this pass's performance mandate and are not re-raised.

## Goal-Alignment Note

- **Success criterion (verbatim):** "A markdown report saved to /workspace/.worktrees/wt-2026-12-15-no-workflow-baseline-arm/docs/reviews/performance-review-2026-12-15.md, structured per the performance-reviewer skill."
- **Answered:** Yes. Pass 1's report at that path is overwritten with this pass-2 review of f9aeebed..f732ad6c. It has no findings, one measured baseline (bats `--timing`) and three read-tagged endorsements.
- **Out of scope:** Commits 9c29f339..f9aeebed (the arm itself, the live DD runs, the research doc's original content). The cost of the model runs themselves, i.e. the token figure such as "20% of the tokens" in the research doc. That is the experiment's result, not code under review. Also out of scope are the settled override rows.
- **Escalate:** None.
