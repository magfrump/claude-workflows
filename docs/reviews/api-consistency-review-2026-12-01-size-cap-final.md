# API Consistency Review — docs/size-cap-excludes-generated-output, final confirming pass

**Scope:** `git diff main...HEAD` (full branch; the pass-1 and pass-2 review artifacts under `docs/reviews/` read as context only)
**Date:** 2026-12-02
**Based on:** the merged stage-1 fact-check, `docs/reviews/code-fact-check-report-2026-12-01-size-cap-final-r{1,2,3}.md` (clusters M1-M7)

## Baseline Conventions

- **Quoting step 1a's count.** Before this branch, quoters restated the path list ("outside `docs/`"). The established pointer form, already used by `workflows/review-fix-loop.md:61` and `workflows/pr-prep.md:247,290`, is "re-run step 1a's command/count" with no path list. Decision-log row 62 still restates "counted outside `docs/`" (dev cycle's file, deferred by the rubric).
- **The count command.** One fenced line in step 1a, every pathspec carrying `top` magic so the count is cwd-independent; `BASE` set on the line above. The pre-mortem trigger's `LOC_TOTAL` (`workflows/pr-prep.md:138`) and step 0's `git diff --stat` (`:43`) are separate, all-files counts and say so.
- **Workflow-doc suites.** `# @category fast` tag (required by `scripts/run-tests.sh:3`), `WORKFLOW_DIR="${WORKFLOW_DIR:-$BATS_TEST_DIRNAME/../workflows}"` (`test/pivot-consistency.bats:19`, `test/workflow-required-sections.bats:15`), `load lib/hermetic-env` + `pin_hermetic_locale` from `test/` (17 suites).
- **Git isolation in scratch repos.** `pin_hermetic_git` (`test/hooks/hermetic-git.bash:35-42`), loaded by four `test/hooks/*.bats` suites as `load hermetic-git`; the inline pair in `test/scripts/*.bats`.

## Name-Pattern Audit

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `':(top,exclude)runs/'`, `':(top,exclude,glob)test/skills/*/output/**'` | pathspec in the count command | `':(top,exclude)docs/'` | `workflows/pr-prep.md:91` (main: `:258`) | Consistent — same `top,exclude` magic; `glob` added only where a wildcard needs one-level `*`, pinned by case 3 |
| "Generated report output and review-run data do not count" | contract sentence (grepped by the suite) | "leaving out `docs/` (review artifacts, ...)" | `workflows/pr-prep.md:86` | Consistent — same "leave out" verb as every quoter |
| `test/pr-prep-size-gate.bats` | test file | `test/pivot-consistency.bats`, `test/workflow-required-sections.bats`, `test/merge-safety.bats` | `test/*.bats` | Consistent — kebab-case `<subject>-<check>` |
| `COUNT_CMD`, `PR_PREP`, `REPO` | suite globals | `WORKFLOW_DIR`, `BATS_TEST_TMPDIR`-based fixture vars | `test/workflow-required-sections.bats:15` | Consistent — upper-case suite globals |
| `lines`, `run_count` | suite helpers | lower-case helpers in `test/scripts/*.bats` | `test/scripts/board.bats` | Consistent |

## Findings

#### F1. The suite is the first consumer of `pin_hermetic_git` outside `test/hooks/`, and the helper's documented load contract does not cover it

**Severity:** Informational
**Location:** `test/pr-prep-size-gate.bats:9` (caller); `test/hooks/hermetic-git.bash:3-7,30-32` (contract, unchanged by the branch)
**Evidence:**
> load hooks/hermetic-git

against the helper's header:

> # ... Load it from a suite in test/hooks/ with
> #
> #   load hermetic-git

> # test/scripts/ has its own copy of the unset and the two config pins, in
> # test/lib/build-loop-fixtures.bash. This file is here, not in test/lib/,
> # because the brief that added it was held to test/hooks/.

**Move:** 3 (consumer contract: documentation drift)
**Confidence:** High
**Legibility-target:** for-author

The branch adopted the fuller isolation helper, as the pass-2 review (F1) recommended, and the suite passes (3 of 3, run in this pass). But the helper's header still documents a single load path from `test/hooks/` and gives a hook-only reason for its location. The cross-directory form `load hooks/hermetic-git` has no other user in `test/` (searched `test/**/*.bats` for `load hooks/` and `load ../hooks`): shared helpers used from more than one directory live in `test/lib/` (`hermetic-env.bash` documents both its `test/` and `test/hooks/` load forms). A later edit that treats the helper as hook-private, such as moving or narrowing it, would break this suite without the header warning anyone. It does not affect the count or the workflow contract.

**Recommendation:** No change needed before merge. Optionally add the `test/` load form (`load hooks/hermetic-git`) to the helper's header, as `test/lib/hermetic-env.bash:4-5` does, or file the helper's move to `test/lib/` as a roadmap item. `test/hooks/` is outside this unit's brief.

## What Looks Good

- **Every quoter now points rather than restates.** Completion-signals :82, quick-ref :11, chat-synthesis :128 and :141, pr-prep :155 all defer to step 1a for the path list, matching the pre-existing pointer form in review-fix-loop :61 and pr-prep :247/:290. A future change to the exclusions touches one line. The wording varies ("counted as step 1a counts them", "which names what it leaves out", "outside the paths that step leaves out"), but each resolves to the same command and the same verb, so it is not a finding.
- **The command stays backward-compatible in shape.** Same single line, same `BASE` variable, same `awk` sum, same output (one integer). The only behavioral change is the intended narrowing; the research table shows the one real code unit past 800 (board split, 928) still counts in full.
- **The `top` magic comment was updated with the pathspec** ("anchors every pathspec"), so the comment covers the two new ones.
- **The suite tests the contract, not its text.** It extracts the doc's own count line, asserts it is unique, and runs it as a script file (no `bash -c` splice, per CLAUDE.md's argv rule) against a scratch repo; it uses the repo's locale, `WORKFLOW_DIR`, `@category` and `BATS_TEST_TMPDIR` conventions verbatim.
- **Fact-check clusters touching the surface are already known.** M5 (dropping `:(top)` leaves the suite green, since `run_count` runs from the repo root) and M6 (`GIT_LITERAL_PATHSPECS=1` survives and gives a false red) are test-scope gaps that produce no false pass on the exclusions; I add no consistency finding on top of them.

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | First consumer of `pin_hermetic_git` outside `test/hooks/`; helper header documents only the hooks load path | Informational | `test/pr-prep-size-gate.bats:9`; `test/hooks/hermetic-git.bash:3-7` | High |

## Overall Assessment

The branch is consistent with the codebase's contract conventions. Step 1a's count keeps its shape and its sole output, the new pathspecs use the same magic as the existing one, and every place that used to restate "outside `docs/`" now points at step 1a with the same "leaves out" verb, so no quoter can drift from the command again. The one remaining note, F1, is a documentation gap in an unchanged helper outside the unit's brief; it has no consumer impact on the workflow contract. Nothing is breaking. The deferred decision-log row 62 wording remains the only stale restatement of the cap in the repo, and it belongs to the dev cycle.

## Goal-Alignment Note
- Success criterion (restated verbatim): a report saved to /workspace/.worktrees/wt-2026-12-01-size-cap-excludes-generated-output/docs/reviews/api-consistency-review-2026-12-01-size-cap-final.md, structured per the api-consistency-reviewer skill.
- Answered: yes. Covered step 1a's sentence, command and comment; every quoter of the count (completion-signals :82, pr-prep-quick-ref :11 and :53, chat-synthesis :128 and :141, pr-prep :43, :103, :155, :247, :290, review-fix-loop :61); a repo-wide grep for remaining "outside `docs/`" restatements and `exclude)docs` copies; and the bats suite against `test/*.bats`, `test/lib/hermetic-env.bash` and `test/hooks/hermetic-git.bash`.
- Out of scope: the research doc's figures and the immutable commit messages (fact-check M1-M4, M7); `skills/dev-cycle/SKILL.md` (its "outside `docs/`" lines are other path lists); decision-log row 62 (deferred, dev cycle's file); a hostile author (S1).
- Escalate: none.
- Decisions I made: treated the pre-mortem trigger's all-files `LOC_TOTAL` as a separate count rather than a quoter (it says it counts all files and has a different threshold). Filed F1 at Informational because the helper is unchanged by the branch and the caller works. Ran the suite once from the worktree under `timeout`, output in my scratch directory.
