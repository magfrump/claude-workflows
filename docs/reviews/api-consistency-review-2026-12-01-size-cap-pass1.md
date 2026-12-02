# API Consistency Review — docs/size-cap-excludes-generated-output (pass 1)

**Scope:** `git diff main...HEAD` on branch `docs/size-cap-excludes-generated-output` (one commit, a1d52f7a)
**Date:** 2026-12-01
**Based on:** `docs/reviews/code-fact-check-report-2026-12-01-size-cap-pass1.md` (k=1 summary in the shared context)

## Baseline Conventions

The public surface here is a workflow contract, not code:

- **Step 1a's count command is the single source of truth** (`workflows/pr-prep.md:91`). Every other place that applies the cap is supposed to point at that count rather than restate it: `workflows/review-fix-loop.md:61` ("Re-run step 1a's command"), `workflows/pr-prep.md:247`, `:290`, `:461`, `guides/pr-prep-quick-ref.md:53`. Before this branch, four quoters also restated "outside `docs/`"; the branch replaces those restatements with pointers.
- **Pathspec style:** every pathspec in step 1a carries `top` magic, and exclusions take the form `':(top,exclude)<dir>/'`. The branch keeps that and adds `glob` only where a `*` has to stay inside one directory level.
- **Commit `Size:` line:** `Size: <count> code lines against <BASE>` (`workflows/review-fix-loop.md:61`; main's history, e.g. "Size: 145 code lines against main (after iteration 1's fixes)").
- **Bats suites that read a workflow doc** resolve it from `$BATS_TEST_DIRNAME/..`, and the two closest siblings make the path overridable: `WORKFLOW_DIR="${WORKFLOW_DIR:-$BATS_TEST_DIRNAME/../workflows}"` (`test/workflow-required-sections.bats:15`, `test/pivot-consistency.bats:19`). Suites carry `# @category fast|slow` on line 2 and fail setup with no `skip` when a repo file is missing (record 023).
- **Bats suites that `git init` a scratch fixture:** 14 of the 20 existing suites isolate git from the caller with `export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1`, and 7 of them also `unset $(git rev-parse --local-env-vars)` (e.g. `test/scripts/questions-counts.bats:14-15`, `test/scripts/dev-cycle.bats`, `test/scripts/board.bats`). The reason is given in `test/scripts/fixture-git-env.bats:3-5`: a run from a git hook inherits `GIT_DIR`/`GIT_INDEX_FILE`.
- **Suites that assert exact `$output` from a bash subprocess** pin the locale with `load lib/hermetic-env` and `pin_hermetic_locale` (`test/lib/hermetic-env.bash:12-40`; loaded by 9 suites, e.g. `test/claude-headless-flags.bats:19,26`), because bats' `run` folds a setlocale warning on stderr into `$output`.

## Name-Pattern Audit

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `test/pr-prep-size-gate.bats` | test file | `code-review-gate.bats`, `precondition-gate.bats`, `test-baseline-gate.bats` | `test/*-gate.bats` | Consistent: `<subject>-gate.bats` shape |
| `PR_PREP` (doc path var) | test variable | `WORKFLOW_DIR` (overridable), `REPO_ROOT` | `test/workflow-required-sections.bats:15`, `test/pivot-consistency.bats:19`, `test/sandbox-tool-map-drift.bats:29` | Minor deviation: hard-coded rather than overridable (F5) |
| `COUNT_CMD`, `REPO`, `lines()`, `run_count()` | test-local helpers | `REPO`, `WT`, `write_tasks()` | `test/si-commit-child-work.bats:18-19`, `test/morning-summary-clusters.bats` | Consistent: uppercase fixture vars, lowercase helper functions |
| `':(top,exclude)runs/'` | pathspec | `':(top,exclude)docs/'` | `workflows/pr-prep.md:91` (old line 236) | Consistent |
| `':(top,exclude,glob)test/skills/*/output/**'` | pathspec | `':(top,exclude)docs/'` | `workflows/pr-prep.md:91` | Consistent: adds `glob` only where a `*` must stay at one level; justified in the research doc |
| "Generated report output and review-run data" | contract term | "review artifacts, working docs, decision records, thoughts" (the `docs/` gloss) | `workflows/pr-prep.md:86` | New term; quoted inconsistently in one consumer (F1) |

## Findings

#### F1. The chat-synthesis reference still restates part of the exclusion list, under names that differ from step 1a's

**Severity:** Minor
**Location:** `skills/code-review/references/chat-synthesis.md:141-143` (and `:128`)
**Evidence:**
> in `workflows/pr-prep.md` step 1a (>400 changed lines, counted with that
> step's command, so review artifacts and generated output don't count), the

**Move:** 3 (consumer contract, documentation drift) / 2 (naming)
**Confidence:** High
**Legibility-target:** for-author

Precedent: pointer-only quoting of step 1a's count used in `guides/completion-signals.md:82` ("counted as step 1a counts them") and `guides/pr-prep-quick-ref.md:11` ("count with pr-prep step 1a's command, which names what it leaves out")

The research doc says each quoter "now points at step 1a's count instead of restating the path list (S3)". Rule 2 still restates a list, and it is incomplete: it names "review artifacts and generated output", but step 1a's classes are `docs/` as a whole (working docs, decision records and thoughts as well as review artifacts), "generated report output" and "review-run data" (`runs/`). A reader of the synthesis rule could fairly conclude that `runs/` data or working docs count. The same file uses a second wording 13 lines earlier: ":128 … changed lines outside the paths that step leaves out". So two consumers of one count describe it in different words within a single page.

**Recommendation:** Make rule 2 match `:128`'s pointer-only form, e.g. "(>400 changed lines, counted with that step's command)". Drop the "so … don't count" clause, or else quote step 1a's three classes in full.

#### F2. New bats fixture does not isolate git from the caller, unlike the repo's git-fixture suites; an inherited GIT_DIR writes into the caller's repo

**Severity:** Inconsistent
**Location:** `test/pr-prep-size-gate.bats:16-21`
**Evidence:**
> REPO="$BATS_TEST_TMPDIR/repo"
> mkdir -p "$REPO" && cd "$REPO" || return 1
> git init -q -b main .
> git config user.email t@example.invalid
> git config user.name t
> git commit -q --allow-empty -m base

**Move:** 1 (baseline conventions), applied to the test surface
**Confidence:** High
**Legibility-target:** for-author

Precedent: `unset $(git rev-parse --local-env-vars)` with `export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1` used in `test/scripts/questions-counts.bats:14-15`, `test/scripts/fixture-git-env.bats:13-14`, `test/scripts/{dev-cycle,board,canon-instance,dev-cycle-landings,convention-migrations}.bats`; `GIT_CONFIG_GLOBAL=/dev/null` alone used in 7 more git-init suites (`test/cc-push.bats`, `test/merge-safety.bats`, `test/si-commit-child-work.bats`, …)

I probed this in scratch: `env GIT_DIR=<victim>/.git GIT_INDEX_FILE=<victim>/.git/index bats test/pr-prep-size-gate.bats`. The suite re-initialised the victim repo ("warning: re-init: ignored --initial-branch=main"), added three `base` commits and a `unit` commit, created branch `unit`, checked it out in the victim, and failed test 3 with "fatal: a branch named 'unit' already exists". `test/scripts/fixture-git-env.bats:3-5` names this case ("a run from a git hook, say") as the reason the other suites unset the local env vars. A global config the fixture does not pin, such as `commit.gpgsign=true`, would also fail setup's commits. Step 1a's count itself is meant to run under the user's config, so CLAUDE.md's "real default position" rule argues for leaving `diff.*` config alone. That argument does not cover building the fixture.

**Recommendation:** At the top of `setup()`, add `unset $(git rev-parse --local-env-vars)` and `export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1`, as `questions-counts.bats` does. Optionally add one case to `test/scripts/fixture-git-env.bats` so the property stays pinned.

#### F3. Step 1a's stated rule for "generated" does not fit one of the two directories it names

**Severity:** Minor
**Location:** `workflows/pr-prep.md:86`
**Evidence:**
> a path is generated when it sits in a directory that holds only such output, which here is `test/skills/*/output/` (the skill-eval reports, stamps and transcripts the eval runner writes) and `runs/` (review-arm and cross-model run data, with the small harness scripts that produced it).

**Move:** 3 (consumer contract)
**Confidence:** High
**Legibility-target:** for-author

The sentence is the rule a later maintainer applies to decide whether a new directory joins the pathspec. In the same sentence it admits that `runs/` does not "hold only such output": it also holds harness scripts. Per fact-check claim 20 it holds corpus and probe code as well, about 1,590 code lines (claim 5b). A consumer extending the list cannot tell whether "holds only" is the real test or whether "mostly run data plus the code that belongs to the run record" is. The research doc's accepted residual (scripts under `runs/` do not count) is fine. The defect is that the rule as written disagrees with the list.

**Recommendation:** State the rule the list actually follows, e.g. "a directory that holds run output and the run record's own fixtures and harness scripts, never shipped harness code". Alternatively keep "holds only" and name `runs/` as a stated exception. Fold in the fact-check's "and corpus fixtures" wording.

#### F4. Exact-output assertions on a bash subprocess without the repo's locale pin

**Severity:** Minor
**Location:** `test/pr-prep-size-gate.bats:33` (asserted at `:55-57` and in case 3)
**Evidence:**
> (cd "$REPO" && BASE=main bash -- "$BATS_TEST_TMPDIR/count.sh")

**Move:** 1 (baseline conventions)
**Confidence:** Medium
**Legibility-target:** for-author

Precedent: `load lib/hermetic-env` + `pin_hermetic_locale` used in `test/claude-headless-flags.bats:19,26`, `test/hooks/live-verify-gate.bats`, `test/scripts/canon-instance.bats` (helper at `test/lib/hermetic-env.bash:12-40`)

`run run_count` followed by `[ "$output" = "12" ]` is the exact assertion shape that `hermetic-env.bash` exists to protect. In a container that inherits an uninstalled `LC_ALL`, the `bash --` child prints a setlocale warning to stderr, `run` folds it into `$output`, and the case fails for reasons unrelated to the pathspec. It passes in this environment (3/3).

**Recommendation:** Add `load lib/hermetic-env` and call `pin_hermetic_locale` in `setup()`, or capture stdout only (`run --separate-stderr`, bats ≥ 1.5).

#### F5. Doc path is hard-coded where sibling doc-reading suites make it overridable

**Severity:** Informational
**Location:** `test/pr-prep-size-gate.bats:9`
**Evidence:**
> PR_PREP="$BATS_TEST_DIRNAME/../workflows/pr-prep.md"

**Move:** 2 (naming against the grain)
**Confidence:** Medium
**Legibility-target:** for-author

Precedent: `WORKFLOW_DIR="${WORKFLOW_DIR:-$BATS_TEST_DIRNAME/../workflows}"` used in `test/workflow-required-sections.bats:15` and `test/pivot-consistency.bats:19`

The two closest siblings name the variable `WORKFLOW_DIR` and allow an override so they can be "point[ed] … at a real deployment". The new suite works correctly as written. It just cannot be aimed at an installed `~/.claude/workflows`.

**Recommendation:** Optional. Use `WORKFLOW_DIR="${WORKFLOW_DIR:-$BATS_TEST_DIRNAME/../workflows}"` with `PR_PREP="$WORKFLOW_DIR/pr-prep.md"`.

#### F6. Decision-log row 62 still defines the cap as "counted outside `docs/`"

**Severity:** Informational
**Location:** `docs/decisions/log.md:85`
**Evidence:**
> **Every review unit has a hard size cap of ~400 changed code lines, counted outside `docs/`, checked before the review-fix loop starts (pr-prep step 1a).**

**Move:** 3 (documentation drift)
**Confidence:** High
**Legibility-target:** for-orchestrator-synthesis

The decision record is the cap's rationale of record, and it now disagrees with the workflow. The research doc ("For the dev cycle") already hands an amendment line citing Q-376 line B1 to the cycle, because `docs/decisions/` is outside this loop's remit. I list it here only so the synthesis can check that the hand-off is tracked.

**Recommendation:** None on this branch. The cycle should add the amendment line to row 62.

#### F7. The glob's one-level property is part of the contract but not pinned

**Severity:** Informational
**Location:** `test/pr-prep-size-gate.bats:60-68`
**Evidence:**
> @test "step 1a's command still counts an output/ directory outside test/skills/" {

**Move:** 3 (consumer contract, test drift)
**Confidence:** High
**Legibility-target:** for-orchestrator-synthesis

This duplicates the fact-check's escalation (Claim 8), and I list it for convergence only. The research doc presents `glob` magic as a deliberate contract choice ("so `*` stays inside one directory level"). No case puts an `output/` two levels below `test/skills/`, so dropping `glob` or widening `*` to `**` leaves every test green. Today no tracked path is nested deeper (all 372 tracked `output/` files sit at `test/skills/<skill>/output/<file>`).

**Recommendation:** Add `lines 3 test/skills/a/b/output/x.md` to case 3 and expect 16, as the fact-check suggests.

## What Looks Good

- **Pointer, not restatement.** `guides/completion-signals.md:82`, `guides/pr-prep-quick-ref.md:11`, `workflows/pr-prep.md:155` and `chat-synthesis.md:128` all now defer to step 1a's count, so the next change to the exclusion list touches one line. `workflows/review-fix-loop.md` already pointed there and correctly needed no edit.
- **Pathspec form.** The new exclusions keep the `':(top,exclude)<dir>/'` shape and `top` anchoring. The one new `glob` is justified and scoped to the single pathspec that needs it. I re-ran the command on this branch and it prints 86, matching the fact-check.
- **Backward compatibility.** The change only narrows what counts, so a unit under the old cap stays under the new one. The research table shows the one real code unit past 800 (`refactor/board-split`, 928) still counts in full.
- **Test design.** The suite reads the doc's own command line and runs it as a script file rather than splicing it into `bash -c`, which matches the repo's argv rule (record 018). It fails setup instead of skipping when the doc or the line is missing (record 023). It carries `# @category fast`, needs no network stub (git only; `scripts/hermeticity-lint --root .` reports nothing for it), and its `-gate.bats` name matches its siblings.

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| F2 | Bats fixture does not isolate git; an inherited GIT_DIR writes into the caller's repo | Inconsistent | `test/pr-prep-size-gate.bats:16-21` | High |
| F1 | Chat-synthesis rule 2 restates a partial, differently named exclusion list | Minor | `skills/code-review/references/chat-synthesis.md:141-143` | High |
| F3 | Step 1a's "holds only such output" rule does not fit `runs/` | Minor | `workflows/pr-prep.md:86` | High |
| F4 | Exact-output assertions without `pin_hermetic_locale` | Minor | `test/pr-prep-size-gate.bats:33` | Medium |
| F5 | Hard-coded doc path vs overridable `WORKFLOW_DIR` in siblings | Informational | `test/pr-prep-size-gate.bats:9` | Medium |
| F6 | Decision-log row 62 still says "counted outside `docs/`" | Informational | `docs/decisions/log.md:85` | High |
| F7 | Glob one-level property unpinned (duplicates fact-check escalation) | Informational | `test/pr-prep-size-gate.bats:60-68` | High |

## Overall Assessment

The contract change is consistent with the repo's conventions and backward compatible. The count command keeps its established shape, and the quoters now defer to it instead of restating it, which is the right direction. All issues can be fixed in place and are small. One consumer, chat-synthesis rule 2, still restates a partial list under different names (F1). Step 1a's own rule for "generated" does not fit `runs/` (F3). The new bats suite skips two test-surface conventions the repo has standardised: git-env isolation for fixtures (F2, shown in a probe to write commits and a branch into a caller's repo under an inherited `GIT_DIR`) and locale pinning for exact-output assertions (F4). Nothing breaks an existing consumer of step 1a.

The commit's `Size:` line ("0 code lines against main before this commit's own lines") departs from the `Size: <count> code lines against <BASE>` form. The fact-check already raised this (Claim 25), so I have not filed it again. The next iteration's `Size:` line should carry the real count, 86 at a1d52f7a.

## Goal-Alignment Note
- Success criterion (restated verbatim): a report saved to /workspace/.worktrees/wt-2026-12-01-size-cap-excludes-generated-output/docs/reviews/api-consistency-review-2026-12-01-size-cap-pass1.md, structured per the api-consistency-reviewer skill.
- Answered: yes. Covered step 1a's count command, every quoter of it (guides, chat-synthesis, pr-prep checklist, review-fix-loop, decision log) and the new bats suite's conventions.
- Out of scope: the pre-mortem trigger's `LOC_TOTAL` (`workflows/pr-prep.md:138`), which counts all paths but is a separate threshold not changed by this diff; `GIT_LITERAL_PATHSPECS=1` making the count print 0, which predates this diff (the old command used `:(top)` too); a hostile author (S1).
- Escalate: F2's probe result. The fixture writes into an inherited `GIT_DIR`, so the orchestrator may want it fixed before this suite joins any hook-driven run.
- Decisions I made: treated the bats suite's test-env conventions as part of the "public surface", per the brief's "the new bats test's conventions against the repo's other tests"; folded the `Size:` line deviation into the assessment instead of filing a finding, since the fact-check owns it.
