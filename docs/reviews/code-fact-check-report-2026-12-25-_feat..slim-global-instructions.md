Commit: 80541c27

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-slim-global (claude-workflows)
**Scope:** `git diff main...HEAD`, without `docs/reviews/`; the old global file at b73ac8a7
**Checked:** 2026-12-25
**Commit:** 80541c27
**Replication:** k=3
**Total claims checked:** 26
**Summary:** 11 verified, 10 mostly accurate, 1 stale, 3 incorrect, 1 unverifiable

Merged from three independent replicates, most severe verdict wins. No approval, stop or destructive-operation rule was lost.

---

## Claim 1a: Questions such as "X or Y?" still go to row 3

**Location:** `docs/working/rule-map-2026-12-25-slim-global-instructions.md:24`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers what the row's text matches. Does not establish what a session does when the skill's own description or `hooks/dd-routing-reminder.sh` also fires.
**Replicate verdicts:** r1=Incorrect · r2=Verified (compound) · r3=Incorrect
**Replicate annotations:** r1+r3: `divergent-design`'s own test also asks for 3+ options

Old row 3 matched on "3+ viable approaches, **or keywords**", among them "X vs Y" and "should we use X or Y". The new row has only "A design choice with 3+ viable options that differ on a tradeoff", so a two-option question matches no row and is answered directly. The map does not disclose this and says the opposite.

**Evidence:** `global-instructions/CLAUDE.md:7`, `:17`; b73ac8a7 `global-instructions/CLAUDE.md:23`; `skills/divergent-design/SKILL.md`

---

## Claim 1b: "why does this happen?" and "can this work?" still go to rows 4 and 8

**Location:** `docs/working/rule-map-2026-12-25-slim-global-instructions.md:24`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the rows as written.
**Replicate verdicts:** r1=Verified · r2=Verified (compound) · r3=Verified
**Replicate annotations:** r1+r2+r3: row 4, "The goal is to explain", can match an ordinary "explain this function"; the old row had the same first words

Both rows still say so.

**Evidence:** `global-instructions/CLAUDE.md:18`, `:22`

---

## Claim 2: Commit 80541c27: the narrowed push rule "is all the old file implied"

**Location:** `commit 80541c27`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers that clause only.
**Replicate verdicts:** r1=Incorrect · r2=Incorrect · r3=Incorrect
**Replicate annotations:** none

The old sample confirmation read "I will commit and push autonomously after each completed step". The map says this correctly; only the commit message is wrong.

**Evidence:** b73ac8a7 `global-instructions/CLAUDE.md:190`; `docs/working/rule-map-2026-12-25-slim-global-instructions.md:11`

---

## Claim 3: Choice 1's account of pushing

**Location:** `docs/working/rule-map-2026-12-25-slim-global-instructions.md:11-16`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the wording of both files.
**Replicate verdicts:** r1=Mostly accurate · r2=Verified · r3=Verified
**Replicate annotations:** r1: this favours option [2] · r2: "slightly favours the interim's reading"; the new sentence doesn't say whether later pushes to the same draft PR need asking · r2+r3: a pushed `origin/proposal/…` branch exists

Every statement is true. It leaves out that the old file listed "Pushing to remote" as needing approval under /active only.

**Evidence:** b73ac8a7 `global-instructions/CLAUDE.md:190-224`; `global-instructions/CLAUDE.md:103`

---

## Claim 4: Choice 2: build loops, the guide and the settings line

**Location:** `docs/working/rule-map-2026-12-25-slim-global-instructions.md:17`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Does not run a full `--merge` with that line.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

The floor refuses instruction files, no floor rule names `guides/`, and `--settings` accepts the proposed line.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1009-1019`; `docs/dev-cycle.md:11`, `:44-51`

---

## Claim 5: The headings that other files name are kept

**Location:** `docs/decisions/log.md:121`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers tracked files outside dated records.
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Verified
**Replicate annotations:** r1: decision record 020 also names "Autonomous Commit Format"

Seven headings are gone. `docs/audiences/owner.md:17-18` still names "Returning to /active", in a list of evidence read. The map says "live pointer"; row 98 has no such qualifier.

**Evidence:** `docs/audiences/owner.md:17-18`

---

## Claim 6: /away: "Kept, every item"

**Location:** `docs/working/rule-map-2026-12-25-slim-global-instructions.md:62`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers an item-by-item comparison.
**Replicate verdicts:** r1=Mostly accurate · r2=— · r3=Verified (compound)
**Replicate annotations:** none

The old permission was for "ambiguous-but-low-risk implementation details"; the new one says "low-risk details", which is wider.

**Evidence:** b73ac8a7 `global-instructions/CLAUDE.md:221`; `global-instructions/CLAUDE.md:103`

---

## Claim 7: The decision-tree row's list of kept notes

**Location:** `docs/working/rule-map-2026-12-25-slim-global-instructions.md:47`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers where each row's notes went.
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Verified (compound)
**Replicate annotations:** none

The table also keeps notes in rows 3, 4, 5, 8 and 9, and the guide keeps row 7's. The error overstates the loss.

**Evidence:** `global-instructions/CLAUDE.md:15-26`; `guides/workflow-selection.md:95-119`

---

## Claim 8: The composition row's list of small edits

**Location:** `docs/working/rule-map-2026-12-25-slim-global-instructions.md:54`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers a line diff of the section.
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate (compound) · r3=Mostly accurate
**Replicate annotations:** none

Two are missing: "Each workflow's" became "Most workflows have a 'When to pivot' section", and the debugging bullet now points to the Debugging defaults for the handoff file.

**Evidence:** `guides/workflow-selection.md:117-119`

---

## Claim 9: The map accounts for every old rule

**Location:** `docs/working/rule-map-2026-12-25-slim-global-instructions.md:3`
**Type:** Invariant
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers a rule-by-rule pass over old lines 1-333. Claims 1a, 3 and 6 to 8 are the other gaps.
**Replicate verdicts:** r1=— · r2=Mostly accurate · r3=Verified (compound)
**Replicate annotations:** r1: "The owner copies the file to claude-workflows" and the batch list being restated for the user are in guides now

Also undisclosed: the UI review row lost its file types ("TSX, JSX, CSS, SCSS, Tailwind classes, Unity C# UI components"), and the workflow guide's default row changed with the global file's.

**Evidence:** `global-instructions/CLAUDE.md:55`; b73ac8a7 `global-instructions/CLAUDE.md:95`; `guides/workflow-selection.md:9`

---

## Claim 10: "It loads into every session and every subagent"

**Location:** `global-instructions/CLAUDE.md:3`
**Type:** Architectural
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers documented behaviour, from a search summary; not tested.
**Replicate verdicts:** r1=Mostly accurate · r2=— · r3=— · single-replicate detection
**Replicate annotations:** none

Claude Code's docs say the built-in Explore and Plan subagents start without CLAUDE.md files, so "most subagents".

**Evidence:** `global-instructions/CLAUDE.md:3`; code.claude.com/docs/en/sub-agents

---

## Claim 11: The trigger guide "compares them"

**Location:** `global-instructions/CLAUDE.md:51`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers which skills the guide mentions.
**Replicate verdicts:** r1=— · r2=Mostly accurate · r3=— · single-replicate detection
**Replicate annotations:** none

The guide leaves out 12 of 37 skills: 8 routers, `audience-profiles`, `constraints-builder`, `dev-cycle` and `reader-testing`. The gap predates this branch.

**Evidence:** `guides/skill-trigger-guide.md:5`

---

## Claim 12: `code-simplifier` is a plugin skill

**Location:** `guides/skill-trigger-guide.md:126`
**Type:** Reference
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the installed 1.0.0 copy.
**Replicate verdicts:** r1=— · r2=— · r3=Incorrect · single-replicate detection
**Replicate annotations:** none

That plugin ships an agent, not a skill: its folder holds a licence and `agents/code-simplifier.md`. The old file had the same error.

**Evidence:** `guides/skill-trigger-guide.md:119-128`

---

## Claim 13: "Add a routing entry to your CLAUDE.md skill table"

**Location:** `guides/cross-project-setup.md:19`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers this unchanged line.
**Replicate verdicts:** r1=— · r2=— · r3=Stale · single-replicate detection
**Replicate annotations:** none

`guides/skill-creation.md:43` now says most skills need no entry.

**Evidence:** `guides/cross-project-setup.md:17-20`

---

## Claim 14: The roadmap item's status and counts

**Location:** `docs/roadmap.md:42-55`
**Type:** Staleness
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the count, the paths and the two Ideas to close.
**Replicate verdicts:** r1=Mostly accurate · r2=Verified · r3=Mostly accurate
**Replicate annotations:** r3: "about 13 of 401"

"reviewed twice" becomes three times when this pass is recorded. "14 of 401" reproduces for entries with no `**[1]` row; other patterns give 13.

**Evidence:** `docs/roadmap.md:42-55`, `:145`

---

## Claim 15: "Read these closely", every other statement

**Location:** `docs/working/rule-map-2026-12-25-slim-global-instructions.md:19-31`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Does not establish the predicted risks.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

Quotes, rows and counts match.

**Evidence:** `global-instructions/CLAUDE.md:7-138`

---

## Claim 16: "Smaller changes of meaning"

**Location:** `docs/working/rule-map-2026-12-25-slim-global-instructions.md:35-40`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the bullets listed.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

All six match both texts.

**Evidence:** `hooks/wiring.json:60`; `guides/sandbox-tool-map.md:35`

---

## Claim 17: The other rows of "Every section"

**Location:** `docs/working/rule-map-2026-12-25-slim-global-instructions.md:46-67`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Excludes Claims 6 to 8.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

Line ranges, outcomes and destinations match.

**Evidence:** `workflows/parallel-worktrees.md:20-75`

---

## Claim 18: "Other files changed" and "If it goes badly"

**Location:** `docs/working/rule-map-2026-12-25-slim-global-instructions.md:71-91`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** No install was run.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

Every changed file is listed except the map itself.

**Evidence:** `devcontainer-config/install.sh:146`

---

## Claim 19: The rest of row 98

**Location:** `docs/decisions/log.md:121`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Does not establish that the cut is wise.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

Sizes, moves, the test, Q-456 and the baseline run are right.

**Evidence:** `docs/working/questions-archive.md:14429`

---

## Claim 20: Changed pointers, and "unchanged except" in the question guide

**Location:** `guides/owner-questions.md:3`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the changed pointers.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

Each pointer leads to its rule, and the diff shows exactly the stated edits.

**Evidence:** `guides/owner-questions.md:7-57`; `skills/dev-cycle/SKILL.md:1440-1443`

---

## Claim 21: Paths, skills and scripts named; the other changed guides

**Location:** `global-instructions/CLAUDE.md:3-144`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Excludes Claims 10 to 13.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r3: row 6 comes before row 7, so a task across subsystems matches row 6 first, as in the old file

All exist and hold what is claimed. No sentence contradicts another.

**Evidence:** `global-instructions/CLAUDE.md`

---

## Claim 22: Health check 13 and its comment

**Location:** `scripts/health-check.sh:1227-1230`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the function called directly.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

The new version flags only the global file's extra skill, and main's version names 13 skills twice on this tree.

**Evidence:** `scripts/health-check.sh:1181-1249`

---

## Claim 23: The size test and its comment

**Location:** `test/agents-gemini-sync.bats:120-145`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers 2026-09-11 to 2026-11-06.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

All six tests pass, and the growth figure is right.

**Evidence:** `test/agents-gemini-sync.bats:120-145`

---

## Claim 24: The other commit-message statements

**Location:** `commits 24b8a144, 4c6fcff7, 6fd504cc`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** The count of 12 rests on pass 1's reports.
**Replicate verdicts:** r1=Unverifiable · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** none

Early statements ("under 13 KB", "rule by rule account") were overtaken by later commits.

**Evidence:** `git log main..HEAD`

---

## Claim 25: The allowlist line

**Location:** `global-instructions/CLAUDE.md:140`
**Type:** Configuration
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers agreement with the guide.
**Replicate verdicts:** r1=Unverifiable · r2=— · r3=— · single-replicate detection
**Replicate annotations:** none

It matches the guide; the live list is on the host.

**Evidence:** `guides/sandbox-tool-map.md:75-82`

---

## Claims Requiring Attention

### Incorrect
- **Claim 1a** (`docs/working/rule-map-2026-12-25-slim-global-instructions.md:24`)
- **Claim 2** (`commit 80541c27`)
- **Claim 12** (`guides/skill-trigger-guide.md:126`)

### Stale
- **Claim 13** (`guides/cross-project-setup.md:19`)

### Mostly accurate
- **Claim 3** (`docs/working/rule-map-2026-12-25-slim-global-instructions.md:11-16`)
- **Claim 5** (`docs/decisions/log.md:121`)
- **Claim 6** (`docs/working/rule-map-2026-12-25-slim-global-instructions.md:62`)
- **Claim 7** (`docs/working/rule-map-2026-12-25-slim-global-instructions.md:47`)
- **Claim 8** (`docs/working/rule-map-2026-12-25-slim-global-instructions.md:54`)
- **Claim 9** (`docs/working/rule-map-2026-12-25-slim-global-instructions.md:3`)
- **Claim 10** (`global-instructions/CLAUDE.md:3`)
- **Claim 11** (`global-instructions/CLAUDE.md:51`)
- **Claim 14** (`docs/roadmap.md:42-55`)
- **Claim 24** (`commits 24b8a144, 4c6fcff7, 6fd504cc`)

### Unverifiable
- **Claim 25** (`global-instructions/CLAUDE.md:140`)

## Escalations

- `docs/working/rule-map-2026-12-25-slim-global-instructions.md:24` (Claim 1a), raised by r1 and r3, addressee `orchestrator`: the document the owner reads in place of the diff hides a routing change.
- commit 80541c27 (Claim 2), raised by r1, r2 and r3, addressee `orchestrator`: it misdescribes the old rule behind an open owner choice.
- `global-instructions/CLAUDE.md:103` (Claims 3 and 6), raised by r1, addressee `orchestrator`: both concern what a session may do without asking.

## Verdict stability

26 claims; the reporting replicates agreed on 18 and disagreed on 8 (69% agreement).

- Claim 1a: r1=Incorrect · r2=Verified (compound) · r3=Incorrect
- Claim 3: r1=Mostly accurate · r2=Verified · r3=Verified
- Claim 5: r1=Mostly accurate · r2=Mostly accurate · r3=Verified
- Claim 6: r1=Mostly accurate · r2=— · r3=Verified (compound)
- Claim 7: r1=Mostly accurate · r2=Mostly accurate · r3=Verified (compound)
- Claim 9: r1=— · r2=Mostly accurate · r3=Verified (compound)
- Claim 14: r1=Mostly accurate · r2=Verified · r3=Mostly accurate
- Claim 24: r1=Unverifiable · r2=Mostly accurate · r3=Mostly accurate

## Goal-Alignment Note
- Success criterion: verdict every checkable claim in the map, row 98, the changed guides, comments and commit messages, and list any old rule whose change is not disclosed.
- Answered: yes
- Out of scope: whether the cuts are wise; `docs/reviews/`
- Escalate: Claims 1a, 2, 3 and 6, above
