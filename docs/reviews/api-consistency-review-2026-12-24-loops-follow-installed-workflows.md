Commit: 9bc367ce

# API Consistency Review — fix/loops-follow-installed-workflows

**Scope:** `git diff main...HEAD` at 9bc367ce. Covers the loop prompt text, the `Workflow file:` line and its rubric.md entry, nine routers' hand-off sentence, and FP-226.
**Date:** 2026-12-24
**Based on:** the merged Stage 1 fact-check summary (`fc2-summary.md`, k=3), not re-verified here

### Baseline Conventions

- **Provenance lines.** `skills/code-review/SKILL.md:56` and `skills/draft-review/SKILL.md:49` use `Skill file: <name> from <path>, not installed`. They add `; the branch could have edited it` when the path is in the reviewed repo.
- **Rubric placement.** `rubric.md` puts such lines directly under `**Scope:**`, with `Skill file:` first and `Fix-commit drift check:` after it.
- **Prompt style.** Marker and record lines are quoted literals with upper-case placeholders (`REASON`, `VALUE`, `NAME`). A failure ends in `handoff: stopped: REASON`.
- **Routers.** One hand-off sentence names the installed path, then the repo's own file, then "Never follow a same-named file".
- **Failure patterns.** `docs/failure-patterns.md:15-30` gives the form `- **FP-NNN** DATE symptom: cause: fix: ref:`. IDs are sequential and categories are reused.

### Name-Pattern Audit

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `Workflow file: NAME from SHA, not installed` | record line | `Skill file: <name> from <path>, not installed`; `Fix-commit drift check: not done for <range>, <reason>` | `skills/code-review/SKILL.md:56`, `workflows/review-fix-loop.md:182` | Consistent. Same label shape and slot order. The source slot holds a commit because the fallback is a commit. |
| `(or "not readable")` | line variant | `not installed` | `skills/code-review/SKILL.md:56` | Consistent extension. It separates two causes the prompt names. |
| `~/.claude/workflows/NAME.md` | path form | `~/.claude/skills/code-review/references/rubric.md`; the routers' `~/.claude/workflows/<name>.md` | `scripts/build-loop.sh:2482`, `skills/*/SKILL.md` | Consistent |
| `$MAIN_SHA:workflows/NAME.md` | git path form | `git show $MAIN_SHA:$a` | `scripts/build-loop.sh:2477` | Consistent |
| `except in a build loop` | router condition | `when working inside claude-workflows` | nine router `SKILL.md` files | Consistent. Same meaning in all nine; only line wraps differ. |
| `FP-226`, `boundary-too-wide`, `fix-the-path` | ID and categories | FP-225; 14 earlier `boundary-too-wide` entries; `fix-the-path` in the fix table | `docs/failure-patterns.md` | Consistent. Next number, both categories reused. |

### Findings

#### 1. Adjacent prompt lines give opposite fallbacks for a missing code-review skill

**Severity:** Minor
**Location:** `scripts/build-loop.sh:2480` and `:2482`
**Move:** #4 (error consistency), #7 (asymmetry)
**Confidence:** High that the texts differ. Low that a loop meets the case, since it needs an installation with that skill missing.
**Legibility-target:** for-author

**Evidence:**

The new line (:2480) puts skill files under the "never your worktree's" rule:
> "never your worktree's, which your branch can change. This holds for each workflow this prompt, a skill or another workflow sends you to, and for the skill, guide and pattern files those workflows link, in claude-workflows too"

Its fallback then covers only one kind of file:
> "If an installed workflow file is missing or cannot be read, never fall back to your worktree's copy"

Two lines later (:2482, already on main):
> "If the code-review skill is not installed, follow its "No installed copy" rule and put the "Skill file: ..." line it gives in your rubric"

That rule (`skills/code-review/SKILL.md:50-52`) can end at the worktree:
> "and, in claude-workflows only, the checkout's."

`pr-prep.md` and `review-fix-loop.md` both link code-review's files, so both prompt lines apply to that skill. One forbids the worktree's copy and the other can lead to it. The same condition, "installed file missing", therefore has two outcomes depending on file type. A linked guide or pattern file that is missing on its own has no stated fallback.

This gap is disclosed: the research doc's "To file, if wanted" bullet records it as a follow-up. The old sentence predates this branch; the overlap is new, because :2480 now claims skill files too. It breaks no consumer, and the `Skill file:` line keeps the fallback visible. It need not block the merge.

**Recommendation:** Either option resolves it.
- **Preferred, one clause in :2482:** after "follow its "No installed copy" rule", add that in claude-workflows the default branch's commit (`git show $MAIN_SHA:skills/...`) takes the place of the checkout's copy. The pin at `test/scripts/build-loop-dispatch.bats:112` holds that sentence and must change with it.
- **Otherwise:** keep the text and make sure the dev cycle files the research doc's follow-up, so the deferral is tracked outside that doc.

### What Looks Good

- **The new line reads like its sibling.** Anyone who knows `Skill file:` can read `Workflow file:` without a new grammar. The gate's readers are unaffected: the fact-check confirmed it changes nothing `rubric_parse` prints.
- **The change is additive for people's sessions.** The routers still offer the repo's own file inside claude-workflows. Sessions in other repos see no change in behaviour.
- **All nine routers changed together**, and `workflow-routers.bats` holds the key phrase equal across them.
- **Relative and installed paths no longer mix in the prompt.** The `handoff: ready` line now matches the installed form at :2482, and a test refuses a bare workflow path.
- **Failure handling reuses the existing vocabulary.** The no-copy case ends in `handoff: stopped: REASON`, not a new marker.
- **FP-226 matches the schema** field for field and is the drafted entry verbatim, with its number assigned.

**Considered and not raised:**
- **Order of `Workflow file:` and `Fix-commit drift check:`.** It is unspecified, but both are placed after `Skill file:` and no reader depends on the order.
- **The new stop is absent from the `handoff: stopped` bullet (:2494).** Two existing stops are also stated only where they arise, so this follows precedent.
- **FP-226's date.** It is the draft's date and is already waived in the override log.

### Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---|---|---|---|
| 1 | Adjacent prompt lines give opposite fallbacks for a missing code-review skill | Minor | `scripts/build-loop.sh:2480`, `:2482` | High (text), Low (occurrence) |

### Overall Assessment

The change is consistent with the repo's conventions and breaks no consumer. The new record line, router condition, path forms and failure-pattern entry each follow a close existing neighbour. The one finding is a disclosed edge case, fixable in place with one clause and its pin, or by filing the follow-up.

## Goal-Alignment Note

- **Success criterion:** a returned markdown report structured per the api-consistency-reviewer skill, with every finding grounded in quoted lines.
- **Answered:** yes. All four named surfaces were checked against their siblings. There is one Minor finding and nothing Breaking or Inconsistent.
- **Out of scope:** the generated eval output, the merge gate's checks, `skills/dev-cycle/`, and the earlier pass's review files (not read). No tests were run; execution results come from the fact-check summary.
- **Escalate:** nothing blocking. The orchestrator should choose between fixing finding 1 now and filing the follow-up.
