# What happened to each rule: slim global instructions

A reading aid for reviewing `feat/slim-global-instructions`. The diff of `global-instructions/CLAUDE.md` is nearly a full rewrite, so this lists the old file's rules and where each one went. Old line numbers refer to the file at b73ac8a7 (`git show b73ac8a7:global-instructions/CLAUDE.md`).

Size: 39,237 bytes before, about 12.6 KB after. The first draft was 9.8 KB. This version is longer because it keeps the old section headings, which other files point to by name, and the full text of "Gloss every reference".

## Read these closely

These are the changes most likely to alter how sessions behave. The rest is shortening or moving.

1. **Dropped: the pushes to use a workflow.** Row 2's "The bar is low: if you can name 2+ items ... fan out" and "Do NOT collapse a batch", and the trigger keyword lists in rows 3, 4, 5, 9, 10 and 12 (row 12 keeps two examples). This is the exception to Q-456 [1], your 2026-12-14 decision to measure before cutting instructions. **Risk:** a workflow gets missed more often.
2. **Added: "For a question or a small edit, just do it."** The old file implied this by saying "non-trivial tasks". It is now explicit. **Risk:** a session calls something small that isn't.
3. **Dropped: the decision-helper table** (7 skills, old lines 101-113). Their own descriptions still load in every session, and `guides/skill-trigger-guide.md` covers all seven. **Risk:** these skills trigger less often.
4. **Moved: the question-entry rules** to `guides/owner-questions.md`. **Risk:** a session writes an entry without opening the guide. `questions.sh check` catches grammar mistakes, not a weak question.
5. **Added: the session's own tool instructions win** over the Tools section when the two disagree. It says outright that this doesn't cover a denied command. **Risk:** a session uses `cat` or `sed` more freely where its permissions allow that.
6. **Changed: approvals are grouped differently.** The "always needs approval" list now sits above both modes instead of inside /away. The items are the same.
7. **Changed: `docs/thoughts/`.** "Read them at the start of a session if they exist" is now "Read the ones that bear on your task at the start of a session".

## Every section

| Old section (lines) | Outcome |
|---|---|
| Opening of Workflow & Skill Activation (7-13) | **Shortened.** Dropped: the note to the user on how to use the table, the pointer to `guides/parallel-sessions.md` (a guide for people), and the explanation of router skills (decision-log row 66 and `guides/skill-creation.md` have it) |
| Decision tree (15-32) | **All 12 rows kept, in the same order.** Examples, keywords and notes dropped, except: row 1 "don't redo onboarding", row 3 composition and helper skills, row 6 "skip to step 7" and row 8 spike seed, which are in `guides/workflow-selection.md` |
| Debugging defaults (34-47) | **All six kept.** Example commands and the good/bad hypothesis pair dropped; `guides/debugging-examples.md` has worked examples |
| Batch fan-out (49-62) | **Shortened** to splitting, grouping, routing, worktrees, separate review, and the "files or an order?" test. The rest is in `workflows/parallel-worktrees.md`. "Merges as soon as it is clean" is gone, because the review loop has other exits |
| Tooling discovery (64-75) | **Kept**, as one paragraph: the four places to look, the three choices, build only when chosen |
| Plugin-shipped skills (77-87) | **Moved** to `guides/skill-trigger-guide.md` |
| Skill routing (89-99) | **Kept**, as a shorter table. The code-review row now also names a branch about to merge, since this owner merges locally |
| Decision-helper skills (101-113) | **Dropped**; see point 3 above |
| How workflows compose (115-127) | **Moved** to `guides/workflow-selection.md` |
| Context Packing (129-138) | **Kept**, as one paragraph with the same four items |
| Session Hygiene (140-144) | **Shortened.** Dropped: "Effectiveness degrades after ~1-2 hours", which the scaffolding audit calls out of date, and the `/clear` advice, which only a user can act on |
| Review Artifacts (146-154) | **Shortened** |
| Shared Thoughts (156-167) | **Shortened**; see point 7 above |
| Harness feedback (169-171) | **Kept.** The script's commands are in the guide it names |
| Operating Modes: switching and acknowledging (175-192) | **Kept.** Dropped: the note that Claude Code may intercept `/away` typed alone, and the exact wording of the confirmation |
| /active (194-211) | **Kept**, every item |
| /away (213-233) | **Kept**, every item |
| Running questions document (235-289) | **Moved**, except the "Gloss every reference" rule, which stays unchanged, and a short statement of what goes where |
| Returning to /active (291-297) | **Kept**, as the last paragraph of /away |
| Autonomous Commit Format (299-306) | **Kept**, inside /away |
| General Principles (308-320) | **Kept**, every item, shortened |
| Tool Preferences (322-333) | **Kept with changes**; see point 5 above. Dropped: naming the Glob, Grep and WebFetch tools, which some sessions don't have |

## Other files changed

- `guides/owner-questions.md`: new, moved text.
- `guides/workflow-selection.md` and `guides/skill-trigger-guide.md`: receive the moved sections.
- `guides/README.md`, `guides/cross-project-setup.md`, `guides/skill-creation.md`: index line and descriptions of the new layout.
- `workflows/divergent-design.md` and `workflows/codebase-onboarding.md`: one pointer each.
- `docs/decisions/log.md`: one row recording the exception to Q-456.

## If it goes badly

Reverting the merge restores everything. It reaches sessions only at the next image install, so both the change and a revert need one. Signs to watch for in the first two weeks: a batch worked through one item at a time, a design choice made without comparing options, a question entry with no options table, or a bug fix with no `Reproduction:` line.
