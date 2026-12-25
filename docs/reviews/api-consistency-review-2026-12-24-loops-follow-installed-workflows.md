Commit: 331b7dc9

# API Consistency Review — fix/loops-follow-installed-workflows

**Scope:** `git diff main...HEAD` at 331b7dc9 (loop prompt text, `Workflow file:` line and its rubric.md entry, nine routers' hand-off sentence, FP-226)
**Date:** 2026-12-24
**Based on:** fc3-summary.md (merged Stage 1 fact-check, k=3)

### Baseline Conventions
- **Record lines** are `<Kind>: <subject> ..., <reason>`, unbolded, directly under the rubric's `**Scope:**` line, and written only when something departs from the norm. Siblings:
  - `Skill file: <name> from <path>, not installed` (`skills/code-review/SKILL.md:56`)
  - `Fix-commit drift check: not done for <range>, <reason>` (`workflows/review-fix-loop.md:182`)
- **Which copy to follow:** the installed one, never the reviewed worktree's. `skills/code-review/SKILL.md:41-48` says a branch's edited copy "is then what the agent reviews, not what it follows".
- **Loop prompt:** installed files are written `~/.claude/...`, the dispatch commit is `$MAIN_SHA`, and a loop ends with one of three markers (`handoff: ready`, `blocked`, `stopped: REASON`).
- **Routers:** one shared hand-off sentence, pinned by `test/skills/workflow-routers.bats`.
- **Failure patterns:** `- **FP-NNN** YYYY-MM-DD symptom: cause: fix: ref:`, reusing the listed categories.

### Name-Pattern Audit

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `Workflow file: NAME from <sha>, not installed` | record line | `Skill file: <name> from <path>, not installed`; `Fix-commit drift check: not done for <range>, <reason>` | `skills/code-review/SKILL.md:56`, `workflows/review-fix-loop.md:182` | Consistent: same shape; the source is a commit because the fallback is one |
| `(or "not readable")` | reason value | `not installed` | `skills/code-review/SKILL.md:56` | Consistent: same slot, a second cause the brief asks for |
| `~/.claude/workflows/NAME.md` | path placeholder | `~/.claude/workflows/<name>.md` in the routers; `VALUE`, `REASON` in the prompt | `skills/pr-prep/SKILL.md:20`, `scripts/build-loop.sh:2483` | Consistent: capitals are the prompt's placeholder style |
| `except in a build loop` | router condition | `when working inside claude-workflows` | `skills/*/SKILL.md` (nine routers) | Consistent: identical in all nine; the prompt says "You are the build loop for" |
| `FP-226` | log entry | `FP-223` to `FP-225` | `docs/failure-patterns.md` | Consistent: next number, no duplicate, both categories already in the vocabulary, `ref:` file exists |

### Findings

No findings.

Points considered and not raised, with the reason:
- **Skill files and workflow files have different missing-file rules** (`scripts/build-loop.sh:2480` and `:2482`). Already a Defer row in `docs/reviews/override-log.md`, with a revisit trigger, and in the research doc's "To file" item. The `:2482` sentence is older than this branch.
- **No order is given between `Workflow file:` and `Fix-commit drift check:`** (`rubric.md:65-67`). Both are placed "after any `Skill file:` line". The fact-check found that `rubric_parse` prints the same with or without the new line, and a human reader loses nothing in either order.
- **The `handoff: stopped` bullet (`:2494`) does not list the new stop.** The prompt already states other stops only where they arise, such as the 30-minute wait and an unresolvable merge conflict. The new one follows that pattern and gives the marker's exact form.
- **FP-226's symptom wording and date.** Already a Won't-Fix row: the brief orders the entry as drafted.

### What Looks Good
- **Additive for existing consumers.** Older rubrics stay valid, the merge gate's parse is unchanged, and no marker's grammar changes.
- **The router change is narrow.** A person's session keeps the choice it had, and "Never follow a same-named file that belongs to another project" is intact in all nine (checked with line breaks folded).
- **The prompt no longer mixes path forms.** The ready line now names `~/.claude/workflows/review-fix-loop.md`, matching the prompt's existing `~/.claude/skills/code-review/references/rubric.md`.
- **The scope of the linked-files rule holds.** The prompt covers "the skill, guide and pattern files those workflows link". I resolved the workflows' `../` links against the installed copy: only three `docs/` links do not resolve, and the prompt's list leaves `docs/` out, as the code-review skill does ("The `docs/` files a skill names are the project's").
- **The writer and format sides agree.** The prompt's "under its Scope line after any "Skill file:" line" matches `rubric.md:67`, and each side has a test.

### Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| — | none | — | — | — |

### Overall Assessment
The change is consistent with the conventions around it. The new line copies its nearest sibling's form, the routers stay uniform, the prompt gains a rule the code-review skill already states for skill files, and FP-226 fits the schema. No existing consumer breaks. The remaining asymmetry, a safer fallback for workflow files than for skill files, is deliberate and recorded.

## Goal-Alignment Note
- **Success criterion restated:** a returned markdown report structured per the api-consistency-reviewer skill, every finding grounded in quoted lines.
- **Answered:** yes. All four named surfaces were compared with their siblings, and there are no findings. This was a read-only review; I ran no bats tests and relied on the fact-check for executed behaviour.
- **Independence caveat:** while reading the tail of `docs/reviews/override-log.md` (part of the diff) I saw this branch's six rows, which summarise earlier passes' dispositions. I did not open the excluded review files.
- **Out of scope:** the wording of the workflows, the merge gate's checks, the generated eval output, and the commit-message errors the fact-check found.
- **Escalate:** nothing new. The skill-file fallback follow-up still has to be filed by the dev cycle, as the research doc says.
