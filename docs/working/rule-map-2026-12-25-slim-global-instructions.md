# What happened to each rule: slim global instructions

A reading aid for reviewing `feat/slim-global-instructions`. The diff of `global-instructions/CLAUDE.md` is nearly a full rewrite, so this lists the old file's rules and where each one went. Old line numbers refer to the file at b73ac8a7 (`git show b73ac8a7:global-instructions/CLAUDE.md`).

Size: 39,237 bytes before, about 13 KB after. It keeps every old section heading that a live pointer in another file names, and the full text of "Gloss every reference".

## Two choices for you

Each has an interim, so the branch is complete as it stands.

1. **How much may a session push without asking in /away mode?** The old file was unclear. Its /away list allowed "Opening draft PRs", which needs a push, but didn't mention pushing. It listed "Pushing to remote" as needing approval under /active only, and its sample confirmation for a mode switch said "I will commit and push autonomously after each completed step". So the interim is stricter than the old text suggests.
   - **[1] Only to open a draft PR (the interim, recommended).** A session may push the feature branch it made for that PR, and push ordinary updates to it while the PR is a draft, unfinished commits included. It asks before any other push. The branch-strategy workflow's integration branch would then need a draft PR, or asking. You merge this repo locally, without PRs, so nothing gets pushed here.
   - **[2] Any feature branch it made, with or without a PR.** Work is backed up on the remote sooner, but more unreviewed work leaves your machine.
   - **[3] Never without asking.** Draft PRs then need asking too.

   Under all three, a force-push still needs your approval, even after a rebase. A pushed secret counts as leaked, even if the branch is deleted later.

   One more thing to weigh: away is the default mode, so a subagent that wasn't told you switched to active mode follows the /away rules. That was already true of commits and draft PRs.
2. **Should build loops need your review to change `guides/owner-questions.md`?** The rules in it used to sit in the global file, which a build loop can never merge a change to by itself. In `guides/` it can, if its brief lists the file, including to rules such as what counts as your answer and when an entry may be closed. **Interim:** `docs/dev-cycle.md` is your settings file, so it is unchanged and build loops can. To require your review, change its never line to `Self-merge never: workflows/ guides/owner-questions.md`. Recommended: yes. The composition notes and the plugin list moved to guides in the same way. They matter less, so I'd leave those open to build loops.

## Read these closely

These are the changes most likely to alter how sessions behave.

1. **Dropped: the pushes to use a workflow.** Row 2's "The bar is low: if you can name 2+ items ... fan out" and "Do NOT collapse a batch", row 2's cues for spotting a batch ("a bug list, a 'few things:' enumeration"), and the trigger keyword lists in rows 3, 4, 5, 9, 10 and 12 (row 12 keeps two examples). This is the exception to Q-456 [1], your 2026-12-14 decision to measure before cutting instructions. **Risk:** a workflow gets missed more often.
2. **Added: "Answer a question directly, unless it is the kind row 3, 4 or 8 describes, and make a small edit without a workflow; the approval rules in Operating Modes still apply."** The default row changed to match: research-plan-implement is now for a non-trivial task that no row matches. The old file implied both by saying "non-trivial tasks". A choice among three or more options (row 3), "why does this happen?" (row 4) and "can this work?" (row 8) still go to their workflows. **A question with only two options no longer matches row 3.** The old row also matched the words "X vs Y" and "should we use X or Y", whatever the number of options; the new one needs three, as the divergent-design skill's own test does. The reminder hook and that skill's description still react to those words. **Risk:** a session calls something small that isn't, or answers one of those questions without its workflow. The second is likelier now that the keyword lists are gone.
3. **Dropped: the decision-helper table** (7 skills, old lines 101-113). Their own descriptions still load in every session, and `guides/skill-trigger-guide.md` covers all seven. **Risk:** these skills trigger less often.
4. **Moved: the question-entry rules** to `guides/owner-questions.md`. **Risk:** a session writes or closes an entry without opening the guide. `questions.sh check` catches grammar mistakes, not a weak question or a missing options table. The rule against closing an entry by inference stays in the global file too, in one sentence, because breaking it can do real harm.
5. **Added: the session's own tool instructions win** over the Tools section when the two disagree. One rule holds regardless: after a sandbox or permission failure, never retry the command verbatim, and never disable the sandbox as a first resort. **Risk:** a session uses `cat` or `sed` more freely where its permissions allow that.
6. **Changed: approvals are grouped differently.** The "always needs approval" list now sits above both modes instead of inside /away. The items are the same.
7. **Changed: `docs/thoughts/`.** "Read them at the start of a session if they exist" is now "Read the ones that bear on your task at the start of a session".
8. **Widened: when `pr-prep` and `code-review` apply.** Row 9 was "ready to open a PR" and is now "ready to land or to open as a PR". The code-review row changed the same way. You merge locally, so the old wording could be read as not applying.
9. **Softened: session hygiene.** "One task per session" and "start a new session for the actual coding" are now preferences: "Prefer one task per session, and a fresh session for implementation". You often run several tasks in one session.

## Smaller changes of meaning

- Debugging rule 5 keeps the `tested:` and `learned:` fields but not their definitions ("the prediction the experiment ran", "the region of the search space the refutation eliminates").
- Tooling discovery no longer says to lead with tools you might not know exist.
- The UI review row no longer lists file types ("TSX, JSX, CSS, SCSS, Tailwind classes, Unity C# UI components"). It says "UI or any visual rendering code".
- The skill table drops its timing notes: UI review "before PR", and security review "During implementation or review".
- Batch fan-out no longer mentions the hook that reminds a session of row 2. The hook still runs.
- "Review Artifacts" now covers all fact-checks, critiques and rubrics, code reviews included. The old text named only writing reviews.
- The Tools section lists `sed` as off the allowlist. The old file said only `sed -n`; `guides/sandbox-tool-map.md` already said `sed`.

## Every section

| Old section (lines) | Outcome |
|---|---|
| Opening of Workflow & Skill Activation (7-13) | **Shortened.** Dropped: the note to the user on how to use the table, the pointer to `guides/parallel-sessions.md` (a guide for people), and the explanation of router skills (decision-log row 66 and `guides/skill-creation.md` have it) |
| Decision tree (15-32) | **All 12 rows kept, in the same order**, with row 9 wider (point 8) and row 3 narrower (point 2). Most examples, keywords and notes dropped. The table still says that row 3 comes before brainstorming, that a bug in row 4 is reproduced first, and that row 9's review loop is required. Notes kept elsewhere: row 1 "don't redo onboarding", row 3 composition and helper skills, row 6 "skip to step 7" and row 8 spike seed, which are in `guides/workflow-selection.md`. Row 12's "User-started, no timer" is now "The user asks for" |
| Debugging defaults (34-47) | **All six kept.** Example commands and the good/bad hypothesis pair dropped; `guides/debugging-examples.md` has worked examples |
| Batch fan-out (49-62) | **Shortened** to splitting, grouping, routing, worktrees, separate review, and the "files or an order?" test. The rest is in `workflows/parallel-worktrees.md`, except the hook note. "Merges as soon as it is clean" is gone, because the review loop has other exits |
| Tooling discovery (64-75) | **Kept**, as one paragraph: that it applies however the task came in, the four places to look, the three choices, build only when chosen |
| Plugin-shipped skills (77-87) | **Moved** to `guides/skill-trigger-guide.md`, reworded |
| Skill routing (89-99) | **Kept**, as a shorter table and the check for whether a full review fits better; see point 8 |
| Decision-helper skills (101-113) | **Dropped**; see point 3 |
| How workflows compose (115-127) | **Moved** to `guides/workflow-selection.md`, with small edits: a batch item merges "once its review loop has ended", not "when clean"; three notes from the decision tree joined it, and a warning not to confuse batch fan-out with task decomposition is gone, because the guide compares the two elsewhere; "each workflow" has a "When to pivot" section became "most", which is true; and the debugging note points to the Debugging defaults for the handoff file |
| Context Packing (129-138) | **Kept**, as one paragraph with the same four items |
| Session Hygiene (140-144) | **Shortened and softened**; see point 9. Dropped: "Effectiveness degrades after ~1-2 hours", which the scaffolding audit calls out of date, and the `/clear` advice, which only a user can act on |
| Review Artifacts (146-154) | **Shortened**, and wider; see the smaller changes |
| Shared Thoughts (156-167) | **Shortened**; see point 7 |
| Harness feedback (169-171) | **Kept.** The script's commands are in the guide it names |
| Operating Modes: switching and acknowledging (175-192) | **Kept.** Dropped: the note that Claude Code may intercept `/away` typed alone, and the sample confirmations; see choice 1 for the one that mentioned pushing |
| /active (194-211) | **Kept**, every item |
| /away (213-233) | **Kept**, every item, plus the line on pushing (choice 1) |
| Running questions document (235-289) | **Moved**, except the "Gloss every reference" rule, which stays unchanged, one sentence on closing by inference, a short statement of what goes where, running `questions.sh check` before a commit, and `Q-NNN: [2]` being a complete instruction |
| Returning to /active (291-297) | **Kept**, as the last paragraph of /away |
| Autonomous Commit Format (299-306) | **Kept**, inside /away |
| General Principles (308-320) | **Kept**, every item, shortened |
| Tool Preferences (322-333) | **Kept with changes**; see point 5. Dropped: naming the Glob and Grep tools, which some sessions don't have, and two asides that are in `guides/sandbox-tool-map.md` (why a commit message needs a file, and an example test) |

## Other files changed

- `guides/owner-questions.md`: new, moved text.
- `guides/workflow-selection.md` and `guides/skill-trigger-guide.md`: receive the moved sections. The first also asks "ready to land, or to open as a PR?", to match row 9, gains the missing question for row 12, and has the same default row as point 2.
- `guides/README.md`, `guides/cross-project-setup.md`, `guides/skill-creation.md`: index line and descriptions of the new layout. None of them says any more to add every new skill to the routing table.
- `AGENTS.md` and `GEMINI.md`: the same wider `pr-prep` and `code-review` trigger. The rest of their longer text stays, for agents that don't get this repo's skill descriptions or hooks.
- Pointers to the moved question rules: `skills/dev-cycle/SKILL.md`, `skills/code-review/references/chat-synthesis.md`, `docs/audiences/owner.md` and `workflows/divergent-design.md`. `workflows/codebase-onboarding.md` has one to the moved composition notes.
- `scripts/health-check.sh`: no longer warns that AGENTS.md and GEMINI.md name skills the global file doesn't. That is now on purpose, and the warning would print on every run. It still warns the other way round. One new test in `test/scripts/health-check.bats`.
- `test/agents-gemini-sync.bats`: a new test fails if the global file passes 15,000 bytes, so it can't grow back unnoticed.
- `profiles/interview/README.md`: the size it quotes for this file.
- `docs/decisions/log.md`: row 98, recording the exception to Q-456.
- `docs/roadmap.md`: one Idea (show whether sessions open the new guide), and what to do when this merges, including recording your two answers.
- `docs/reviews/`: this branch's review reports.

## If it goes badly

Reverting the merge restores everything. A change here reaches sandbox sessions at the next image install, and host sessions when `install.sh` copies it there, so both the change and a revert need an install. Signs to watch for in the first two weeks: a batch worked through one item at a time, a design choice made without comparing options, a question entry with no options table, or a bug fix with no `Reproduction:` line.
