Commit: 3147a00a

# Performance Review: feat/no-workflow-baseline-arm, final confirming pass (full branch)

**Scope:** full branch `git diff 9c29f339...3147a00a`: `test/skills/generate-reports.bash`, `test/skills/runner-contract.bash`, `test/generate-reports-arm.bats`, `docs/working/research-2026-12-15-no-workflow-baseline-arm.md`, and the generated outputs under `test/skills/divergent-design/output/` (the outputs only as committed bytes). `docs/reviews/*` is context, not under review.
**Date:** 2026-12-15
**Based on:** the stage-1 merged code-fact-check (k=3; `docs/reviews/code-fact-check-report.md`, Commit 3147a00a) and the settled override rows in the review-3 stage-2 brief.

## Data Flow and Hot Paths

Nothing in this branch runs on a hot path. The generator is an operator-run batch script: one invocation per skill, and one headless `claude -p` model run per fixture. That model run dominates the cost by orders of magnitude, and its count does not change. The no-workflow arm is opt-in (`REPORT_ARM=no-workflow`), and the default arm's argv is unchanged.

- **Arm selection (`generate-reports.bash:136-144`, read whole).** One `case` per invocation, before any fixture work. A bad value exits before `mkdir -p "$OUTPUT_DIR"` (line 212) and before any model run. Cold.
- **`generate_one` (`generate-reports.bash:214-407`, read whole).** Runs once per fixture. The branch adds:
  - the `out_stem` name build (lines 219-234);
  - one string append to the stamp (line 239);
  - an `if` around `--system-prompt-file` (lines 270-274);
  - an extra condition on `fixture_base` (line 309).

  All of these are O(1) per fixture. `report_stamp` (`runner-contract.bash:230-237`) still hashes `skills/<skill>/` and the harness for the no-workflow arm, although that arm does not read the skill. That is the same per-fixture hashing the skill arm already does, and it is negligible next to the model run. In the no-workflow arm, skipping `fixture_base` means one fewer `cp` per fixture. Cold, N = fixtures per skill (5 for divergent-design).
- **Fixture collection (`generate-reports.bash:409-428`, read whole).** One `[[ == *.no-workflow ]]` test per directory entry, with `exit 1` before the `generate_one` loop at line 439. So a misnamed fixture stops the whole invocation before any paid run. Cold.
- **`skill_has_reports` (`runner-contract.bash:144-151`, read whole).** Callers, all opened in the prior pass and re-located by `rg` in this one:
  - `scripts/run-tests.sh:429`, once per report-dependent suite;
  - `test/skills/eval-helpers.bash:58`, per report load;
  - `test/skills/helpers.bash:39`, per report load.

  The branch adds one in-process pattern test per globbed file, and the early `return 0` on the first skill-arm report is kept. The worst case is the number of `*.no-workflow.report.md` files sorted ahead of the first skill-arm report in one skill's output dir. That is at most 5 today (divergent-design). Called per test, with N in single digits: effectively cold.
- **`test/generate-reports-arm.bats` (218 lines, read whole).** Eight `@category fast` tests against a strict `claude` stub. Each generator run copies three harness files into a temp dir, and the stub runs one `find` over a temp repo of a few files. This is the only path with a measured cost (below).
- **Committed outputs.** The branch adds 15 no-workflow files to `test/skills/divergent-design/output/`: 5 transcripts (95,457 bytes), 5 reports (16,673 bytes) and 5 stamps (1,570 bytes). It also regenerates the five skill-arm transcripts, now 700,859 bytes in total. Committing outputs is existing policy (Q-071 [1], `generate-reports.bash:19-22`), and these files sit under `test/skills/*/output/`, which the research doc's option (c) row says is outside the repo's size cap.
- The research doc is prose and has no runtime. Its token and cost table (skill arm 231,304 tokens / 1.47 USD, baseline 46,463 / 0.22 USD) is the experiment's result, not code under review. The fact-check owns those numbers (claim 13 adjusts "the same" to "about the same").

**Measured:** `timeout 300 bats --timing test/generate-reports-arm.bats` at 3147a00a, run 2026-12-15 in this sandbox, passed 8/8. The per-test times sum to **5,446 ms**. The range is 153 ms (test 7, reserved-suffix refusal) to 1,030 ms (test 3, two generator runs and argv diffs). The output is in `/tmp/claude-1000/s/793368012320/scratchpad/2026-12-15-no-workflow-baseline-arm/review-3/perf/bats.txt`. Each test also printed a harmless `sh: 0: getcwd() failed` line, from teardown removing the directory the test had `cd`'d into. `ps` showed no bats, stub or generator process left running.

## Findings

No findings.

Every change is Micro × Cold: O(1) work per fixture or per globbed file, on an operator-run batch path or a per-test helper. The skill's calibration places that at Informational, which is below the bar for reporting. No change adds a loop with an unbounded N, a resource left held, a new boundary crossing or a cache. The committed-output bytes, about 114 KB new plus the regenerated skill-arm transcripts, follow the existing commit-the-outputs policy (Q-071 [1]) and are not a new performance pattern.

Fact-check items with a possible performance reading, checked:
- **Claim 23 / E1 (the refuted `.failed` gap).** This is a correctness and wording issue. Under the brief it is not to be re-raised as a code finding, and it has no cost effect: a failed run writes no extra work.
- **Claim 33a (the harness hash moving on code edits).** The no-workflow stamp's harness line only produces a warning (`runner-contract.bash:279-281`), and nothing reads the `arm` line. So a stale harness hash triggers no regeneration or extra work.
- **The settled override rows** (CLAUDE_FLAGS word-splitting, runner scope, the RETURN trap, variadic `--tools`, naming) are outside this mandate and are not re-raised.

## Endorsements

- The `.no-workflow` fixture-name check sits in the fixture-collection loop, and that loop finishes before the `generate_one` loop at line 439 starts. So a misnamed fixture refuses the whole invocation before any paid `claude -p` run, rather than after fixtures sorted ahead of it have run. Test 7 asserts that the stub recorded no call for either arm, measured at 153 ms. `[read: test/skills/generate-reports.bash:409-441]`
- An unknown `REPORT_ARM` exits at line 142, before `mkdir -p "$OUTPUT_DIR"` (line 212) and before any fixture is examined. So a typo costs no model run and creates no directory. `[read: test/skills/generate-reports.bash:136-144, 212]`
- `skill_has_reports` keeps its early return and adds only an in-process `[[ ]]` pattern test per file, with no subprocess. So the complexity class of all three callers is unchanged: O(files in one skill's output dir). `[read: test/skills/runner-contract.bash:144-151]`
- The no-workflow arm skips `fixture_base`, so it copies no workflow file into the temp repo. Per fixture, it does strictly no more filesystem work than the skill arm. `[read: test/skills/generate-reports.bash:307-326]`
- The research doc reports the baseline arm at 46,463 tokens and 0.22 USD for 5 calls, against the skill arm's 231,304 tokens and 1.47 USD. If that holds, adding this arm to a regeneration costs about 15% of the skill arm's spend. `[unverified — submitted as claim]` (the totals are CLI-reported in the transcripts' result events; I did not re-sum them)

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| — | No findings | — | — | — |

## Overall Assessment

On performance, the branch adds an opt-in arm to a cold, operator-run batch generator. The expensive unit (one model run per fixture per arm) is unchanged for the default arm. The new arm sends less input than the skill arm: no system-prompt file and no copied workflow. Both new refusals (a bad arm value, a reserved fixture name) fail before any model run, so they can only prevent spend. The new fast suite costs about 5.4 s of stub-backed time, measured. The committed outputs follow existing policy. Nothing needs profiling or a fix before merge.

## Goal-Alignment Note

- **Success criterion (verbatim):** "A markdown report saved to /workspace/.worktrees/wt-2026-12-15-no-workflow-baseline-arm/docs/reviews/performance-review-2026-12-15.md, structured per the performance-reviewer skill."
- **Answered:** Yes. This report overwrites pass 2's report at that path. It reviews the full branch 9c29f339...3147a00a and has:
  - no findings;
  - one measured baseline (bats `--timing`, 5,446 ms for 8 tests);
  - four `[read:]`-tagged endorsements and one `[unverified — submitted as claim]` endorsement.
- **Out of scope:**
  - whether the research doc's token and cost figures and transcript citations are correct (fact-check stage);
  - the `.failed`-gap wording (claim 23, E1);
  - the settled override rows;
  - `docs/reviews/*`.
- **Escalate:** None.
