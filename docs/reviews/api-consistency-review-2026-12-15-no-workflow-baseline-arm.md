Commit: 9bcb7e1f

# API Consistency Review: feat/no-workflow-baseline-arm, scoped pass (3147a00a..19b702d5)

**Scope:** partial. The lines changed by 19b702d5 (4 files, +12/-12), as they stand at HEAD 9bcb7e1f beside the two later merges of main.
**Date:** 2026-12-23
**Based on:** the stage-1 merged code-fact-check summary (k=3) in the shared review block. Its rows on the research doc's figures and wording are not re-raised here.

## Baseline Conventions

- **Generator environment inputs.** `test/skills/generate-reports.bash` reads three operator variables: `CLAUDE_MODEL`, `CLAUDE_FLAGS` and `REPORT_ARM`.
- **Generator test isolation.** Each suite that runs the generator clears those inputs in one `unset` line in `setup()`, because "the caller's environment must not reach the argv under test" (`test/generate-reports.bats:15`).
- **Strict stubs.** Both argv-parsing generator suites (`generate-reports-arm.bats`, `generate-reports-web-grant.bats`) refuse unknown flags, missing values, `--bare` and stray positionals with exit 2. A comment above each stub states its relation to the real CLI.
- **Report file contract.** Consumers build `output/<fixture>.report.md` from the fixture name (`eval-helpers.bash:55`, `helpers.bash:42`). Only `skill_has_reports` globs, and it skips `*.no-workflow.report.md` (`runner-contract.bash:146-147`).

## Name-Pattern Audit

The scoped diff introduces no new public names. It adds the existing `REPORT_ARM` to two `unset` lines and edits comments and prose.

## Findings

#### 1. The two sibling suites now describe the same stub behaviour in contradictory terms

**Severity:** Informational
**Location:** `test/generate-reports-web-grant.bats:23-25` (also `:7-8`); the corrected sibling is `test/generate-reports-arm.bats:28-30`
**Move:** 4 (error consistency), documentation drift
**Confidence:** High that the comments disagree. The CLI's behaviour itself rests on the fact-check, which rated the 2.1.347 claims Unverifiable with all available evidence agreeing.
**Legibility-target:** for-orchestrator-synthesis

Evidence (verbatim):
```
# test/generate-reports-web-grant.bats:23-25 (unchanged by the scoped commit)
  # A strict stub: every flag the generator may pass, with its arity; an
  # unknown flag, a missing value, --bare (which drops subscription auth) or a
  # stray positional argument exits 2, as a real CLI usage error would.
# test/generate-reports-arm.bats:28-30 (changed by it)
  # (which drops subscription auth) or a stray positional argument exits 2.
  # That is stricter than the real CLI (2.1.347 exits 1 on an unknown flag and
  # accepts --bare and a positional prompt), as a stub must be. It records each flag, the files in its
```

The scoped commit corrected this wording in one suite and left it in the other. A reader copying the older stub as the model would take exit 2, and the refusal of `--bare`, for real CLI behaviour. Both stubs behave the same and no test depends on the comment. The stale lines are outside the scoped diff and the fact-check already escalated them, so this is the same item, not a second one.

**Recommendation:** Optional and comment-only. Reword `generate-reports-web-grant.bats:7-8` and `:23-25` to match the arm suite. It need not hold the merge.

## What Looks Good

- **The previous pass's Finding 1 is closed.** All three generator suites now carry the identical line `unset CLAUDE_MODEL CLAUDE_FLAGS REPORT_ARM` (`generate-reports.bats:18`, `generate-reports-web-grant.bats:18`, `generate-reports-arm.bats:21`). `route: code-fact-check`
- **The isolation works.** The three suites pass 62/62 with `REPORT_ARM` unset, 62/62 with `REPORT_ARM=no-workflow` exported and 62/62 with `REPORT_ARM=bogus` exported, at HEAD with main's teardown lines in place. `route: code-fact-check`
- **The isolation is complete for the generator's documented operator inputs.** `CLAUDE_MODEL`, `CLAUDE_FLAGS` and `REPORT_ARM` are the only `CLAUDE_*` or `REPORT_ARM` variables it reads. `route: code-fact-check`
- **The merges do not disturb the reviewed lines.** Main added only a comment and `cd /` to the two older suites' `teardown()`. The `unset` runs in `setup()`, before any generator call. `route: code-fact-check`
- **The research doc's contract statement matches the code.** `skill_has_reports` skips `*.no-workflow.report.md`, so no baseline report can make it true. `route: code-fact-check`

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | Sibling suites describe the same stub behaviour in contradictory terms (already escalated by the fact-check) | Informational | `test/generate-reports-web-grant.bats:23-25` | High |

## Overall Assessment

The scoped change is consistent with the generator suites' conventions and changes no public surface. It extends the existing isolation line to the third environment input, in the same form everywhere, which closes the only substantive finding of the previous pass. The one remaining item is an optional comment fix in unchanged lines. There is no consumer impact and nothing here blocks the merge. The previous pass's optional test-placement note is outside this scope and is not carried forward.

## Goal-Alignment Note

- Success criterion (restated verbatim): A markdown report saved to the output path below, structured per the api-consistency-reviewer skill.
- Answered: yes, report saved with one Informational finding
- Out of scope: the rest of the branch; the research doc's cost, grep and eval-assertion claims (fact-check); the arm suite's missing `cd /` in teardown (already escalated by the fact-check)
- Escalate: nothing new
