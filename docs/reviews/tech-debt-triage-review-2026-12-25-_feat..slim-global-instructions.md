Commit: 6fd504cc

# Tech Debt Triage: feat/slim-global-instructions, confirming pass

HEAD is 6fd504cc. I read the diff, the new global file, the map, the fact-check and the affected guides and check code. I ran no tests. The branch removes more debt than it adds. One item (D1) is worth fixing before the merge; none blocks it.

## Triage Summary

| # | Debt item | Carrying | Deferral | Failure cost | Fix cost | Urgency | Recommendation |
|---|---|:---:|:---:|:---:|:---:|:---:|---|
| D1 | The owner's two choices are recorded only in the map | Low | +0, inert | | Minutes | At merge | Fix now |
| D2 | The routing table is held in two places, and the guide lacks row 12 | Medium | +1 guide edit per routing change | | Minutes to add the row | None | Fix opportunistically (file) |
| D3 | The 15,000-byte limit leaves 1,927 bytes | Low | At most about +160 bytes per day; 0 since early November | | Minutes each time | When the test fails | Carry intentionally (accept) |
| D4 | The closing rule and a few question rules are stated twice | Low | +0, inert | | Minutes | None | Carry intentionally (accept) |
| D5 | The map's lifespan | Low | +0, inert | | None | None | Carry intentionally (accept) |

---

## D1: The owner's two choices are recorded only in the map

**Location:** `docs/working/rule-map-2026-12-25-slim-global-instructions.md:7-12`
**Nature:** documentation; decision state kept in a review aid
**Cost of Deferral:** +0, inert, but the prompt to answer goes away at merge
**Legibility-target:** for-author

**Evidence:**
- Map `:9`: "Each has an interim, so the branch is complete as it stands."
- Map `:12`: "Recommended: yes", for a change to `docs/dev-cycle.md`, where line 11 still reads `Self-merge never: workflows/`.
- `docs/decisions/log.md:121` (row 98) mentions neither the push permission nor the never line.
- `docs/roadmap.md:49-50` lists what to do at merge: close two Ideas. It doesn't mention the choices.
- I found no entry for either in `docs/working/questions.md` or `watching.md`.

### Carrying Cost: Low
If the owner approves the merge without answering, both interims become permanent. "Never the default branch" becomes a standing rule with no decision-log line. Build loops can keep changing `guides/owner-questions.md`, against the map's own recommendation.

### Fix Cost
- **Scope:** localized; one roadmap sentence, plus a clause in row 98 once answered
- **Effort:** minutes
- **Risk:** low
- **Incremental?** yes

### Urgency Triggers
- The merge itself.

### Recommendation
**Recommendation:** Fix now

Add to the roadmap item's merge steps: "record the owner's answers to the map's two choices in row 98, and change the never line if they say yes". If either is unanswered at merge, file it as its own question entry. This is a proposal for the orchestrator. It doesn't reopen the choices.

---

## D2: The routing table is held in two places, and the guide lacks row 12

**Location:** `global-instructions/CLAUDE.md:11-26`; `guides/workflow-selection.md:7-55`
**Nature:** duplication
**Cost of Deferral:** +1 guide edit per routing change
**Legibility-target:** for-author

**Evidence:**
- `global-instructions/CLAUDE.md:11` now sends readers to the guide "For close calls".
- `global-instructions/CLAUDE.md:26` has row 12, the `dev-cycle` skill. The guide's tree ends at `branch-strategy` (`:52-54`), and `dev-cycle` appears nowhere in the guide.
- The gap is on main too, so this branch did not cause it. The branch did have to edit both copies for row 9 (guide `:44`).
- `guides/workflow-selection.md:5` limits the harm: "If this guide and CLAUDE.md conflict, CLAUDE.md wins."
- I found no test or script that compares the two.

### Carrying Cost: Medium
The copies have already diverged, and the branch makes the guide more prominent. The practical effect is small. A session reads the global table first, and "run the dev cycle" is not a close call.

### Fix Cost
- **Scope:** localized; one branch in the guide's tree
- **Effort:** minutes. Replacing the guide's tree with a pointer to the table would end the duplication, but the tree keeps recognition cues that the global file dropped, such as "bug list, feedback batch" (`:16`).
- **Risk:** low
- **Incremental?** yes

### Urgency Triggers
- The next row added, removed or reordered in the global table.

### Recommendation
**Recommendation:** Fix opportunistically

File it, or add the missing row if the guide is being edited for the accepted fixes anyway. A sync test isn't worth its upkeep while the guide yields to the global file.

---

## D3: The 15,000-byte limit leaves 1,927 bytes

**Location:** `test/agents-gemini-sync.bats:123-148`
**Nature:** testing; a limit that will need a decision when reached
**Cost of Deferral:** at most about +160 bytes per day, the rate from 2026-09-11 to 2026-11-06 (30,343 to 39,240 bytes, from the fact-check). Growth since then is about zero: main is at 39,237.
**Legibility-target:** for-orchestrator-synthesis

**Evidence:**
- The file is 13,073 bytes.
- Pass 1's fixes added 473 bytes (12,600 at 24b8a144).
- The failure message gives both ways out: "move detail to a guide, or raise the limit here and say why in the commit" (`:130-131`).

### Carrying Cost: Low
At the old peak rate the room lasts about 12 days; at the recent rate it lasts indefinitely. Hitting the limit is what the test is for. The number is stated in the test and in row 98, so raising it leaves row 98 as history, which is normal for the log.

### Fix Cost
- **Scope:** localized
- **Effort:** minutes, each time it is reached
- **Risk:** low; raising it by habit would defeat it
- **Incremental?** yes

### Urgency Triggers
- The limit raised twice without anything moving out.

### Recommendation
**Recommendation:** Carry intentionally

It replaces unnoticed growth with a visible choice. The one-direction skill check (`scripts/health-check.sh:1227-1241`) also lowers upkeep: it removes a warning that would print on every run, and its test uses a fixture, so routine skill changes won't break it.

---

## D4: The closing rule and a few question rules are stated twice

**Location:** `global-instructions/CLAUDE.md:115-117`; `guides/owner-questions.md:7`, `:42-45`, `:51`, `:54`
**Nature:** deliberate duplication
**Cost of Deferral:** +0, inert
**Legibility-target:** for-orchestrator-synthesis

**Evidence:**
- Global `:117`: "if its closing condition names something to be observed, it stays open until someone has observed it".
- Guide `:51`: "if it asks to see something, it stays open until someone has seen it".
- Also in both: what belongs in the questions doc, running `check`, and a bare `[2]` being a complete instruction.

### Carrying Cost: Low
The copies agree today. The global ones are short and point to the guide. The drift risk is one-sided: under the interim a build loop can change the guide but not the global file. Answering "yes" to choice 2 mostly closes that.

### Fix Cost
- **Scope:** localized
- **Effort:** minutes
- **Risk:** medium; removing the global sentence would undo a fix from pass 1
- **Incremental?** yes

### Urgency Triggers
- A change to the guide's closing or answering rules.

### Recommendation
**Recommendation:** Carry intentionally

The repeated sentence protects the one rule whose breach does real harm.

---

## D5: The map's lifespan

**Location:** `docs/working/rule-map-2026-12-25-slim-global-instructions.md`
**Nature:** documentation with a short useful life
**Cost of Deferral:** +0, inert
**Legibility-target:** for-orchestrator-synthesis

**Evidence:**
- Its line numbers are pinned to a commit: "Old line numbers refer to the file at b73ac8a7" (`:3`). They won't go stale.
- Row 98 cites it as its full record.
- Its "Signs to watch for in the first two weeks" (`:79`) have no watch entry. Row 98's "Revisit if sessions start missing a workflow, or if question entries arrive without their options table" covers most of them, and the dev cycle prints every decision-log row that mentions revisiting (`skills/dev-cycle/SKILL.md:624-627`).

### Carrying Cost: Low
After the merge it is dated history. Its present-tense lines, such as "about 13 KB", describe that date.

### Fix Cost
- **Scope:** none needed
- **Effort:** none
- **Risk:** low; deleting it would break row 98's link
- **Incremental?** yes

### Urgency Triggers
- None identified, once D1 moves the two choices out of it.

### Recommendation
**Recommendation:** Carry intentionally

Keep it unmaintained as the record of the change.

---

## Debt this branch removes
- About 26 KB loaded into every session and subagent (39,237 to 13,073 bytes).
- The three "until clean" phrases that contradicted the review loop's other exits (`docs/roadmap.md:526`).
- A second full copy of the batch procedure, which now lives in `workflows/parallel-worktrees.md`.

## Recommended Order
D1 before the merge. D2 with any edit to that guide, otherwise filed. D3, D4 and D5 need nothing.

## Goal-Alignment Note
- **Success criterion:** a short report in the skill's format on the debt added or removed (rules in two places, upkeep of checks and tests, the map's lifespan), each item with evidence, costs, urgency, a recommendation and a Legibility-target.
- **Answered:** yes.
- **Out of scope:** the longer AGENTS.md and GEMINI.md text, showing whether sessions open the guide, the fact-check's findings, and whether the cuts are wise. I did not read pass 1's reports, so I can't say whether D1-D5 overlap its items.
- **Escalate:** D1, to the orchestrator: make sure the owner's answers to the map's two choices are recorded somewhere that outlives the review.
