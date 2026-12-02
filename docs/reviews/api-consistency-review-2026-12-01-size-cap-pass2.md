# API Consistency Review — docs/size-cap-excludes-generated-output, loop pass 2

**Scope:** `git diff a1d52f7a..HEAD` (iteration 1's fix commit dcbac065), pass-1 review artifacts excluded; the rest of the branch read as context
**Date:** 2026-12-01
**Based on:** `docs/reviews/code-fact-check-report-2026-12-01-size-cap-pass2.md` (11 Verified, 1 Mostly Accurate)

## Baseline Conventions

- **Quoting step 1a's count.** Consumers name the command and leave the path list to step 1a: `guides/completion-signals.md:82` ("counted as step 1a counts them"), `guides/pr-prep-quick-ref.md:11` ("count with pr-prep step 1a's command, which names what it leaves out"), `workflows/pr-prep.md:155` ("which leaves out the paths step 1a names"), `skills/code-review/references/chat-synthesis.md:128` ("changed lines outside the paths that step leaves out"), and `workflows/review-fix-loop.md:61` (a link to step 1a). The verb across all of them is "leaves out".
- **Workflow-doc path override in suites.** `WORKFLOW_DIR="${WORKFLOW_DIR:-$BATS_TEST_DIRNAME/../workflows}"` in `test/pivot-consistency.bats:19` and `test/workflow-required-sections.bats:15`.
- **Locale.** `load lib/hermetic-env` followed by `pin_hermetic_locale`, used in about 16 suites (for example `test/code-review-gate.bats` and `test/merge-safety.bats`).
- **Git isolation for scratch repos.** Two forms exist. The first is the inline pair `unset $(git rev-parse --local-env-vars)` plus `export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1`, with the same `# shellcheck disable=SC2046` comment, in `test/scripts/{dev-cycle,canon-instance,questions-counts,fixture-git-env,dev-cycle-landings,board}.bats`. The second is the fuller helper `pin_hermetic_git` (`test/hooks/hermetic-git.bash:35-42`), which also pins `GIT_ATTR_NOSYSTEM`, `XDG_CONFIG_HOME` and `GIT_TEMPLATE_DIR`. Its header says why: the global ignore and attributes files "are not config: git finds them under XDG_CONFIG_HOME".
- **Suite header.** `# @category fast|slow` on line 2 (42 fast, 6 slow under `test/*.bats`).

## Name-Pattern Audit

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `WORKFLOW_DIR` (env override) | test env var | `WORKFLOW_DIR` (same name and default), `WORKFLOWS_DIR` (script-facing, plural) | `test/pivot-consistency.bats:19`, `test/workflow-required-sections.bats:15`; `test/scripts/skill-usage-report.bats:20` | Consistent: matches the two workflow-doc suites exactly. The plural form belongs to scripts, not doc-reading suites |
| `load lib/hermetic-env` / `pin_hermetic_locale` | helper use | the same call in sibling top-level suites | `test/code-review-gate.bats`, `test/merge-safety.bats`, `test/rubric-selection.bats` | Consistent |
| `unset $(git rev-parse --local-env-vars)` + `GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1` | test isolation idiom | the inline pair; `pin_hermetic_git` | `test/scripts/dev-cycle.bats:13-14`; `test/hooks/hermetic-git.bash:35-42` | Consistent with the inline form; narrower than the helper (F1) |
| test name "…still counts an output/ directory outside test/skills/*/" | test name | case 2's "…not docs/, runs/ or test/skills/*/output/" | `test/pr-prep-size-gate.bats:52` | Consistent: both now spell the glob form |
| "a path is left out when it sits in a directory that holds the record of an eval or review run rather than code the harness ships" | contract term (step 1a rule) | the "leaves out" phrasing every quoter uses | `guides/pr-prep-quick-ref.md:11`, `workflows/pr-prep.md:155`, `skills/code-review/references/chat-synthesis.md:128` | Consistent: replaces "a path is generated when", so the rule and its quoters now use the same verb |
| "counted with that step's command" (chat-synthesis rule 2) | quote of the count | pointer-only quotes | `guides/completion-signals.md:82`, `guides/pr-prep-quick-ref.md:11` | Consistent: answers pass-1 F1 (the restated partial list) |

## Findings

#### F1. The suite's git isolation leaves out the global ignore and attributes files, which a caller's setup can use to fail case 3

**Severity:** Minor
**Location:** `test/pr-prep-size-gate.bats:12-16`
**Evidence:**
> # Shield the scratch repo from the caller's git: an inherited GIT_DIR (a run
> # from a git hook) or a global config would otherwise reach it.
> unset $(git rev-parse --local-env-vars)
> export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1

**Move:** 1 (baseline: test isolation convention) / 3 (consumer contract: the comment's claim)
**Confidence:** High (probe executed)
**Legibility-target:** for-author

The fix copies the inline isolation pair from `test/scripts/*.bats`. The repo also has a fuller form, `pin_hermetic_git` (`test/hooks/hermetic-git.bash:35-42`), and its header gives the gap this pair leaves: git reads the global ignore and attributes files from `XDG_CONFIG_HOME` whatever `GIT_CONFIG_GLOBAL` says. Probe: I copied the suite unchanged and pointed `XDG_CONFIG_HOME` at a directory holding `git/attributes` = `*.md -diff` and `git/ignore` = `x.md`. Cases 1 and 2 pass and case 3 fails at line 77 (`[ "$output" = "16" ]`), because the iteration-1 fixture `test/skills/a/b/output/x.md` is ignored, or counted as binary (0 lines). Without the override, all three cases pass. The failure is spurious, not a false pass: a widened glob still fails case 3. The comment, though, promises a shield from "the caller's git", and one class of caller setting still gets through. This matters most for the `.md` fixture, since `.md` is the file type a developer is most likely to give a global attribute.

**Recommendation:** Add `export GIT_ATTR_NOSYSTEM=1 XDG_CONFIG_HOME="$BATS_TEST_TMPDIR/xdg"` (an empty directory) next to the existing pins, as `pin_hermetic_git` does. Or `load hooks/hermetic-git` (the path from `test/`) and call `pin_hermetic_git`. At minimum, narrow the comment to what the pair actually covers.

#### F2. Step 1a uses "harness" for both shipped code and the run scripts it leaves out

**Severity:** Informational
**Location:** `workflows/pr-prep.md:86`
**Evidence:**
> a path is left out when it sits in a directory that holds the record of an eval or review run rather than code the harness ships, which here is `test/skills/*/output/` (the skill-eval reports, stamps and transcripts the eval runner writes) and `runs/` (review-arm and cross-model run data, with the harness scripts and corpus fixtures of those runs, which review still reads but the count leaves out)

**Move:** 2 (naming: contract term) / 3 (documentation accuracy, building on fact-check Claim 8)
**Confidence:** Medium
**Legibility-target:** for-author

Precedent: "harness" meaning the shipped workflow/skill code, used in `test/skills/runner-contract.bash:273` ("the shared harness (generate-reports.bash, transcript.jq, runner settings)") and in the research doc's own "not shipped harness code" (`docs/working/research-2026-12-01-size-cap-excludes-generated-output.md:29`)

The rule draws its line with "code the harness ships". The parenthetical then names "the harness scripts … of those runs" as things on the other side of that line. A reader applying the rule to a new directory must notice that "harness" has two meanings in one sentence. The fact-check (Claim 8, Mostly Accurate) also found that `runs/` holds probes (`*.mjs`, for example `runs/review-arms/e8-evidence-pipeline/mfc-hygiene/evidence/sc-connection-reuse-probe.mjs`) and merge tooling (`runs/review-arms/q377-2026-11-25/skill-pass/tools/fc_merge.py`), which "harness scripts and corpus fixtures" under-names. Neither point changes what the command counts, because the pathspec is a closed list. The informal rule is what a future editor reads when deciding whether a new directory qualifies.

**Recommendation:** Call the run-side code something other than "harness", such as "the run scripts, probes and corpus fixtures of those runs", which also takes up the fact-check's suggested wording.

## What Looks Good

- Pass-1 F1 is resolved. Chat-synthesis rule 2 now points at the command and no longer restates a partial list, so every quoter of the count uses pointer-only wording, and rule 2 agrees with line 128 of the same file.
- The step 1a rule now uses "left out", matching the command sentence ("The command's pathspec leaves out all three") and every quoter's verb. The test's pinned phrase "Generated report output and review-run data do not count" survived the rewording, so case 1 still guards the contract sentence.
- `WORKFLOW_DIR` matches the two existing workflow-doc suites in name and default exactly. `pin_hermetic_locale` follows the shared helper's documented usage.
- The isolation pair, including its `SC2046` disable comment, is the same text as the six `test/scripts/` suites, so a later move to a shared helper can find it by grep.
- Case 3's new nested fixture pins the glob's one-level `*`, which is the behaviour the pathspec's `glob` magic exists for. Its test name now spells `test/skills/*/` the same way case 2 does.
- Not a finding: rule 2's rewrap leaves a short line ("step's command), the"). It renders correctly as Markdown.

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | Git isolation leaves out global ignore/attributes (`XDG_CONFIG_HOME`), and a caller's setup fails case 3 | Minor | `test/pr-prep-size-gate.bats:12-16` | High |
| 2 | "harness" means both shipped code and the run scripts the rule leaves out | Informational | `workflows/pr-prep.md:86` | Medium |

## Overall Assessment

The fix commit brings the contract surface into line. Every consumer of step 1a's count now points at the command with the same verb, the rule sentence no longer contradicts what `runs/` holds, and the suite adopts the repo's existing locale and `WORKFLOW_DIR` conventions verbatim. The one substantive gap is F1. The isolation copies the narrower of the repo's two git-isolation forms, and I showed by probe that a developer's global `.md` attribute or ignore fails case 3. It is fixable in place with one export line, and it produces only false failures, never a false pass. F2 is wording only and does not affect the count. Consumer impact on the workflow contract is nil, and nothing here is breaking.

## Goal-Alignment Note
- Success criterion (restated verbatim): a report saved to /workspace/.worktrees/wt-2026-12-01-size-cap-excludes-generated-output/docs/reviews/api-consistency-review-2026-12-01-size-cap-pass2.md, structured per the api-consistency-reviewer skill.
- Answered: yes. Covered step 1a's revised rule and command, every quoter of the count (chat-synthesis :128 and :141, completion-signals, pr-prep-quick-ref, pr-prep :155/:290, review-fix-loop), and the bats suite's new setup against `test/scripts/*` and `test/hooks/hermetic-git.bash`.
- Out of scope: the research doc's figures (the fact-check owns them); `skills/dev-cycle/SKILL.md` (not edited by design); decision-log row 62 (not this loop's to edit); a hostile author (S1).
- Escalate: none. F1 is a false-failure risk only.
- Decisions I made: treated the suite's test-env idioms as part of the public surface, per the brief. Filed F1 at Minor rather than Inconsistent, because the inline form it copies is itself an established convention in `test/scripts/`. Ran the XDG probe in my own scratch directory against a copy of the suite.
