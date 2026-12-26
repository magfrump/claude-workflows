Commit: 80541c27

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-slim-global (`feat/slim-global-instructions`)
**Scope:** `git diff main...HEAD`, leaving out `docs/reviews/`; old global file read at b73ac8a7
**Checked:** 2026-12-25
**Total claims checked:** 20 (Claim 1 is split into 1a and 1b; several claims are grouped)
**Summary:** 10 verified, 7 mostly accurate, 0 stale, 2 incorrect, 1 unverifiable

HEAD was 80541c27 and the tree was clean at the start and end. "Old:N" means line N of `git show b73ac8a7:global-instructions/CLAUDE.md`. "Map" means `docs/working/rule-map-2026-12-25-slim-global-instructions.md`. Captured output is in `/tmp/claude-1000/s/981769693536/scratchpad/slim-review/p3/r1/` ("R1/" below). I did not read `docs/reviews/`, so I did not compare claims against `hallucination-patterns.md`.

---

## Claim 1a: 'Questions such as "X or Y?" … still go to their rows (3 …)'

**Location:** `docs/working/rule-map-2026-12-25-slim-global-instructions.md:24`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers what the table text matches; does not establish what a session does when the `divergent-design` skill's own description also triggers.

An "X or Y?" question names two options. The old row matched it by keyword: "with 3+ viable approaches, **or keywords**: … "X vs Y", "should we use X or Y"" (Old:23). The new row needs three: "A design choice with 3+ viable options that differ on a tradeoff" (`global-instructions/CLAUDE.md:17`).

By the new text, a two-option question matches no row. "Answer a question directly unless a row matches it" (`:7`) then says to answer it directly. The skill description still lists "X vs Y" as a trigger, but its own test also asks for 3+ options (`skills/divergent-design/SKILL.md:4-8`).

This is also a narrowing the map does not disclose. Point 1 presents the keyword lists as "pushes to use a workflow", but in row 3 they were an alternative condition ("or").

Fix one of these:
- **The map:** say that two-option questions no longer match row 3.
- **The row:** add "or an 'X or Y?' question".

**Evidence:** Old:23, `global-instructions/CLAUDE.md:7,17`, `skills/divergent-design/SKILL.md:4-8`

## Claim 1b: '"why does this happen?" and "can this work?" still go to their rows (4 and 8)', and the rest of point 2

**Location:** `docs/working/rule-map-2026-12-25-slim-global-instructions.md:24`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the text of rows 4 and 8, the quoted sentence and the default-row change; does not establish how sessions read "explain".

Row 4 reads "The goal is to explain or generate hypotheses, not to build", and row 8 keeps "can this work?" (`global-instructions/CLAUDE.md:18` and the row 8 line).

Cold-read note: read literally, row 4 also matches a plain "how does this function work?". The old row had the same first words, but its keywords ("why does", "what's causing") narrowed it. The new "unless a row matches" now rests on that wording.

**Evidence:** `global-instructions/CLAUDE.md:7,18`, Old:24, Old:28

---

## Claim 2: 'Pushing in /away mode is narrowed to the feature branch made for a draft PR, which is all the old file implied'

**Location:** commit message of 80541c27
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers what the old file's text implied; does not judge which push rule is right.

The old file implied more than that, in two places:
- The sample confirmation: "I will commit and push autonomously after each completed step." (Old:190).
- "Pushing to remote" needed approval only in the /active list (Old:198-200). The list that applies "regardless of mode" names only "Force-push" (Old:223-224).

The map quotes the first of these correctly, so the owner's reading aid does not repeat this error. Only the commit message is wrong. If it stays, the merge message could correct it.

**Evidence:** Old:190, Old:198-200, Old:217-225

---

## Claim 3: Choice 1, 'The old file was unclear …' and options [1] to [3]

**Location:** `docs/working/rule-map-2026-12-25-slim-global-instructions.md:11-16`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the account of the old text and that the interim matches the new file; does not establish future repo practice on pushing.

Every statement made is true. The interim matches `global-instructions/CLAUDE.md:103`: "pushing the feature branch you made for one is part of that; ask before any other push".

The account leaves out one piece of evidence that favours option [2]: the old file listed "Pushing to remote" as needing approval under /active only (Old:200). More precise: add "and it listed 'Pushing to remote' as needing approval only in /active mode".

**Evidence:** Old:190, Old:200, Old:217-221, `global-instructions/CLAUDE.md:103`

---

## Claim 4: Choice 2, build loops and `guides/owner-questions.md`, and the settings line

**Location:** `docs/working/rule-map-2026-12-25-slim-global-instructions.md:17`
**Type:** Configuration / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the floor rules, the current setting and the grammar of the proposed line; does not include a run of the gate with that line.

- The setting today is `Self-merge never: workflows/` (`docs/dev-cycle.md:11`).
- The floor refuses instruction files: `elif isstart "$1"; then TRUTH_WHY="instr"` (`truthrule` in `scripts/lib/dev-cycle-read.sh`, read whole). No rule in `floor()` names `guides/`, and `docs/dev-cycle.md` says `guides/` can self-merge when the brief lists the file.
- The proposed two-entry line fits `list_entries`, which splits on single spaces, and `globform` (`scripts/build-loop.sh:1161-1196`).

**Evidence:** `docs/dev-cycle.md:11,44-60`, `scripts/lib/dev-cycle-read.sh:1065-1109`, `scripts/build-loop.sh:1161-1235`

---

## Claim 5: 'It keeps every old section heading that a live pointer in another file names'

**Location:** `docs/working/rule-map-2026-12-25-slim-global-instructions.md:5`; also `docs/decisions/log.md:121` ("The headings that other files point to by name stay")
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers a repo-wide search for the seven removed headings; does not cover pointers in other repos.

Seven old headings are gone: Plugin-shipped skills, Decision-helper skills, How workflows compose, How to switch modes, Acknowledgment protocol, Returning to /active, and Autonomous Commit Format.

One maintained file still names one of them: "the global CLAUDE.md's "Running questions document" and "Returning to /active"" (`docs/audiences/owner.md:17-18`). It is in the "Evidence read" list, so it reads as provenance more than as a pointer. Decision 020 (line 44) also names "Autonomous Commit Format", as a historical record.

The map's word "live" mostly covers these. Row 98 has no such qualifier.

The sizes are right: 39,237 bytes before and 13,176 after. The "Gloss every reference" bullet is byte-identical (checked by script).

**Evidence:** `docs/audiences/owner.md:17-18`, `docs/decisions/020-self-improvement-loop-dogfoods-repo-process.md:44`, R1/cmp.py

---

## Claim 6: '/away (213-233) | Kept, every item, plus the line on pushing'

**Location:** `docs/working/rule-map-2026-12-25-slim-global-instructions.md:62`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers an item-by-item comparison of old and new /away; does not establish any effect on sessions.

Every item is present, but one permission is worded more widely:
- **Old:** "Making judgment calls on ambiguous-but-low-risk **implementation** details" (Old:221)
- **New:** "make judgment calls on ambiguous but low-risk details" (`global-instructions/CLAUDE.md:103`)

Either restore "implementation" or list the change in the map.

**Evidence:** Old:221, `global-instructions/CLAUDE.md:103`

---

## Claim 7: 'Decision tree: … Examples, keywords and notes dropped, except: row 1 …, row 3 …, row 6 …, row 8 …, which are in `guides/workflow-selection.md`'

**Location:** `docs/working/rule-map-2026-12-25-slim-global-instructions.md:47`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers where each row's notes went; row 3's narrowed condition is Claim 1a.

All 12 rows are kept in order, and the four named notes are in the guide. The "except" list is too short, so it overstates what was dropped. These notes also survive:
- **In the global file:** row 3's precedence over brainstorming, row 4's "for a bug, reproduce it first", row 5's skip condition (in "Tooling discovery"), and row 9's "its review-fix loop is required".
- **In the guide:** row 7's distinction from row 2 ("implementation stays sequential", "Layered on top of RPI", `guides/workflow-selection.md:95-103`).

**Evidence:** Old:21-32, the table in `global-instructions/CLAUDE.md`, `guides/workflow-selection.md:95-119`

---

## Claim 8: 'How workflows compose … Moved … with small edits: …'

**Location:** `docs/working/rule-map-2026-12-25-slim-global-instructions.md:54`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers a line diff of the old and new sections; does not judge the edits.

The listed edits are right, including the three notes that joined. Two edits are not listed:
- "Each workflow's "When to pivot" section" is now "Most workflows have a "When to pivot" section". The new wording is the correct one: 6 of the 10 workflow files have that heading.
- The "Systematic debugging → RPI" bullet no longer gives the handoff-doc path and steps. It points to Debugging defaults, which has them.

Neither loses a rule.

**Evidence:** Old:117-127, `guides/workflow-selection.md:105-119`, R1/cmp.py

---

## Claim 9: 'It loads into every session and every subagent'

**Location:** `global-instructions/CLAUDE.md:3`; also `docs/decisions/log.md:121` and `test/agents-gemini-sync.bats:123`
**Type:** Architectural
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers Claude Code's documented behaviour, from a search summary of its docs on 2026-12-25; not tested on the installed version.

The docs say the built-in Explore and Plan subagents start without CLAUDE.md files, that the web-fetch agent also skips them, and that a custom agent can opt out with `omitClaudeMd`. (Source: [Create custom subagents](https://code.claude.com/docs/en/sub-agents); paraphrased — no quote available because I read a search summary, not the page.)

"Most subagents" is accurate. The reason for the cut still holds. The old roadmap Idea has the same wording.

**Evidence:** `global-instructions/CLAUDE.md:3`, the docs page above

---

## Claim 10: 'reviewed twice … Next: the owner reads it'

**Location:** `docs/roadmap.md`, the "shorter global instructions" item (about line 102)
**Type:** Staleness
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the review count and that the named files exist; does not cover rubric content.

This was true when written. It becomes "three times" when this pass is recorded, so update it in the same commit. The rubric, the tech-debt report and both Ideas it says to close exist (`docs/roadmap.md:144` and `:529`). All three "until clean" phrases that the second Idea names are gone from the global file.

**Evidence:** `docs/roadmap.md:42-53,144,529`

---

## Claim 11: Map, 'Read these closely', points 1 and 3-9

**Location:** `docs/working/rule-map-2026-12-25-slim-global-instructions.md:23-31`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the old and new wording, the counts and the `check` limitation; does not establish the predicted risks.

- **Quotes and line ranges:** they match the old file. The seven decision helpers are all in `guides/skill-trigger-guide.md`. The approval items in point 6 are the same.
- **Point 4, executed:** I ran `questions.sh init`, `index`, then `check` in a fresh temp repo holding an open `you: judgment` entry with no options table and no interim. It printed "✓ questions: structure valid, indexes current" and exited 0.

Provenance: `bash R1/show4.sh`, cwd the temp repo R1/q.w3kK, `check` exit 0, 2026-12-25 shortly after 10:29 UTC (exact time not recorded).

**Evidence:** Old:22-32, Old:101-113, Old:140-165, Old:223-225, R1/show4.out

---

## Claim 12: Map, 'Smaller changes of meaning' (all six)

**Location:** `docs/working/rule-map-2026-12-25-slim-global-instructions.md:35-40`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers each listed change; whether the list is complete is covered by "Changes the map does not disclose" below.

Each matches Old:44, 73, 95-96, 62, 148-152 and 324. The hook is still wired (`hooks/wiring.json:60`). `guides/sandbox-tool-map.md` says "`sed` removed from allowlist".

**Evidence:** Old lines above, `hooks/wiring.json:60`, `guides/sandbox-tool-map.md`

---

## Claim 13: Map, 'Every section', the remaining rows

**Location:** `docs/working/rule-map-2026-12-25-slim-global-instructions.md:46,48-53,55-61,63-67`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers line ranges, outcomes and named destinations; wording changes too small to alter a rule are listed after the claims.

- All line ranges are right.
- Log row 66 and `guides/skill-creation.md:87-91` explain router skills.
- The scaffolding audit does call the "1-2 hours" rule obsolete (its lines 12 and 47).
- The review loop does have other exits: "Ship with documented known issues" and "Last pass's findings fixed" (`workflows/review-fix-loop.md`).
- The two dropped tool asides are in `guides/sandbox-tool-map.md`.

**Evidence:** the files named above, Old:1-333

---

## Claim 14: Map, 'Other files changed' and 'If it goes badly'

**Location:** `docs/working/rule-map-2026-12-25-slim-global-instructions.md:71-85`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the diff of each listed file and the install route; no install was run.

Every changed file outside the global file and the map is listed. `devcontainer-config/install.sh` stages the file for the image and, as a second target, copies it to the host's `~/.claude` ("CLAUDE_HOME_SRC=(global-instructions/CLAUDE.md …", `:146`).

**Evidence:** `git diff --stat main...HEAD`, `devcontainer-config/install.sh:1-12,146`, `README.md:15-22`

---

## Claim 15: Health-check check 13, its comment, and 'the warning would print on every run'

**Location:** `scripts/health-check.sh`, `check_md_semantic_divergence` part 3; map `:76`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers check 13 run alone; `test/scripts/health-check.bats` was not run (the brief forbids it), so its new test was checked only by repeating its scenario.

- **HEAD's script, fixture:** warns for `only-global` against both siblings and never mentions `only-sibling`.
- **HEAD's script, real tree:** "No semantic divergence detected".
- **Main's script, real tree:** two warnings, each naming 13 skills. So the warning would have printed on every run.

Provenance: `bash R1/gate13.sh`, cwd its own temp dir, exit 0, 2026-12-25 10:29:47 UTC. Main's script on the real tree: `bash R1/show3.sh`, same day.

**Evidence:** R1/gate13.out, R1/show3.out

---

## Claim 16: The size test and its comment ('about 9 KB in two months')

**Location:** `test/agents-gemini-sync.bats:123-145`
**Type:** Behavioral / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the limit, the boundary and missing-file cases, and the growth figure for one eight-week window; growth has been flat since then.

All 6 tests pass. The file grew from 30,343 bytes (2026-09-11) to 39,240 (2026-11-06), which is 8.9 KB in eight weeks.

Provenance: `timeout 100 bats test/agents-gemini-sync.bats`, cwd the worktree, exit 0, 2026-12-25 between 10:29:47 and 10:29:51 UTC.

**Evidence:** R1/sync.out, R1/show3.out

---

## Claim 17: Decision-log row 98, the remaining statements

**Location:** `docs/decisions/log.md:121`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the destinations, Q-456 [1] and the baseline description; the headings and "every subagent" are Claims 5 and 9.

Q-456 [1] is "Measure first". The baseline had "three decisions with a planted hard constraint (dd1-dd3) and two negatives that must not route", and ran with `--safe-mode`, "dropping user skills, plugins and memory" (`docs/working/research-2026-12-15-no-workflow-baseline-arm.md`). So it never loaded this file.

**Evidence:** `docs/working/questions-archive.md:14427-14446`, the baseline research doc

---

## Claim 18: `guides/owner-questions.md` is 'unchanged except …', and the redirected pointers

**Location:** `guides/owner-questions.md:3`; `skills/dev-cycle/SKILL.md:124,134,608`; `skills/code-review/references/chat-synthesis.md:79-80`; `docs/audiences/owner.md:54,63,265-266`; `workflows/divergent-design.md:301`; `workflows/codebase-onboarding.md:360`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers a line diff of the moved text and each pointer's target; does not establish that sessions open the guide.

The diff shows exactly the stated edits, plus the "Gloss" bullet that stays in the global file, which the header says. Each pointer leads to the rule it names. `skills/dev-cycle/SKILL.md:1440-1443` does hold the "never inferred from "yes"" rule.

**Evidence:** R1/cmp.py output, `skills/dev-cycle/SKILL.md:1440-1443`

---

## Claim 19: Paths, skills, scripts and other statements in the new global file and changed guides

**Location:** `global-instructions/CLAUDE.md`; `guides/{README,cross-project-setup,skill-creation,skill-trigger-guide,workflow-selection}.md`; `profiles/interview/README.md:10`; `docs/roadmap.md:145`
**Type:** Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers existence of every `.md`, `.sh`, `.py` and `.bats` path named, and the main statements; plugin-install behaviour was not run.

- The only missing paths are templates or files other projects create.
- The harness-feedback grammar and commands are in the guide named.
- The roadmap's "401 archived" `you: judgment` entries is right. My own pattern finds 13 with no table where it says 14, which fits its "by a simple pattern".

**Evidence:** R1/cmp.py output, R1/show4.out, `guides/harness-feedback.md:22-33`

---

## Claim 20: Tool-allowlist line, and commit 6fd504cc's 'left out 12 changes … Four rules are restored'

**Location:** `global-instructions/CLAUDE.md:140`; commit message of 6fd504cc
**Type:** Configuration / Reference
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers this container's settings only; does not establish the host's allowlist or pass 1's counts.

This container's `~/.claude/settings.json` has an empty `permissions.allow`. "Not on the permission allowlist" is therefore true here, but equally true of `rg`. The host's settings would settle the general claim. The counts of 12 and 4 come from pass 1's reports, which I was told not to read.

**Evidence:** `~/.claude/settings.json` (0 allow rules, 8 deny rules), `guides/sandbox-tool-map.md`

---

## Changes the map does not disclose

**Worth adding to the map:**
1. Row 3 no longer matches a two-option "X or Y?" question (Claim 1a).
2. /away judgment calls: "implementation details" became "details" (Claim 6).
3. The old file required approval for "Pushing to remote" only under /active (Claim 3).

**Small, no rule lost (optional):**
- The two composition edits in Claim 8.
- The UI row's file-type list (TSX, JSX, CSS and so on) became "UI or any visual rendering code".
- "The owner copies the file to claude-workflows" is gone from Harness feedback; the guide has it.
- The batch list no longer says it is restated for the user to confirm; `workflows/parallel-worktrees.md` step 1 has it.

I compared every section of the old file and found no other changed rule.

**Cold read of the new file:** I found no sentence that contradicts another. The two weak spots are both in how `:7` meets the table: "X or Y?" (Claim 1a) and the breadth of "explain" in row 4 (Claim 1b).

## Claims Requiring Attention

### Incorrect
- **Claim 1a** (map `:24`): "X or Y?" does not match the new row 3, which needs 3+ options. Fix the map or the row.
- **Claim 2** (commit 80541c27): the old file implied wider pushing than a draft PR's branch. Only the commit message is wrong.

### Stale
- None.

### Mostly Accurate
- **Claim 3** (map `:11`): add that "Pushing to remote" needed approval only in /active.
- **Claim 5** (map `:5`, log `:121`): `docs/audiences/owner.md:18` still names "Returning to /active".
- **Claim 6** (map `:62`): "implementation" was dropped from the judgment-call permission.
- **Claim 7** (map `:47`): more notes survive than the "except" list says.
- **Claim 8** (map `:54`): two small edits are not listed.
- **Claim 9** (global file `:3`, log `:121`, test `:123`): Explore, Plan and web-fetch subagents skip CLAUDE.md files.
- **Claim 10** (`docs/roadmap.md`): "reviewed twice" needs updating when this pass is recorded.

### Unverifiable
- **Claim 20**: needs the host's settings and pass 1's reports.

## Goal-Alignment Note

- **Success criterion:** a report in the skill's format that gives a verdict on every checkable claim in the map, row 98, the changed guides, comments and commit messages, and lists undisclosed rule changes.
- **Answered:** all seven items in the brief. Similar Verified claims are grouped.
- **Out of scope:** `docs/reviews/`, code quality, and which way the owner should decide the two choices. I did not run the full health check, `test/scripts/health-check.bats` or an install.
- **Escalate:** Claim 1a first, because it is in the document the owner reads in place of the diff and it hides a routing change. Then Claims 3 and 6, because both concern what a session may do without asking.
