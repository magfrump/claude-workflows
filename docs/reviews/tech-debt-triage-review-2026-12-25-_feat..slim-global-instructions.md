Commit: 80541c27

# Tech debt triage: feat/slim-global-instructions, pass 3 (advisory)

HEAD is 80541c27. Only `docs/reviews/` files are modified in the worktree. I found two new items, neither blocking. I ran no tests and changed nothing.

**Debt the newest fixes removed**
- `guides/workflow-selection.md:56-58` gains the missing dev-cycle question.
- `guides/skill-creation.md:43` no longer tells authors to add every new skill to the table that every session loads. That instruction was one way the global file could grow back.
- `guides/cross-project-setup.md:7` now names the dependency on "Operating Modes".

## Tech Debt Triage: line-number pointers from the owner profile into the dev-cycle skill

**Location:** `docs/audiences/owner.md:240` and `:265`
**Nature:** Documentation; brittle references
**Cost of Deferral:** `+1 re-pointing of 2 references per substantial dev-cycle skill edit above them`. Main has 85 commits to that file since 2026-11-25.
**Legibility-target:** for-author

### Carrying Cost: Medium
The rating is Medium because the debt has already caused a defect. The impact is small: a reader lands on the wrong text.

- **The fix repaired one of two stale pointers.** It changed `:265` from `skills/dev-cycle/SKILL.md:876-880` to `skills/dev-cycle/SKILL.md:1440-1443`, which is correct today.
- **The other is still stale.** Line 240 says: "Final messages aren't kept (`skills/dev-cycle/SKILL.md:805`)". Line 805 is now about moving briefs to `closed/`. The supporting text, "final messages are not kept", is at `skills/dev-cycle/SKILL.md:1233`.
- **Both were right when written.** At 15a5bc60 (2026-11-18), lines 805 and 876-880 held the cited text. The new number will drift the same way.

Line 240 is outside this branch's diff, so the stale pointer predates the branch. The branch only re-created the same pattern at line 265.

### Fix Cost
- **Scope:** localized, two references in one file
- **Effort:** minutes
- **Risk:** low; prose only
- **Incremental?** yes

### Urgency Triggers
- The next `audience-profiles` refresh or `reader-testing` run that uses this profile as its source.
- None imminent.

### Recommendation

**Recommendation:** Fix now (in the caller's terms: fix now, with the wording fixes already planned)

Replace both numbers with a short quoted phrase, as `owner.md:266` already does for `guides/owner-questions.md`:
- line 240: `skills/dev-cycle/SKILL.md`, "final messages are not kept"
- line 265: `skills/dev-cycle/SKILL.md`, "counts only when the user's own message names its ID and an option"

The second phrase is split across two lines in the skill, so a one-line search needs a shorter piece, such as "names its ID and an option". If the next commit shouldn't touch this file, accepting it is reasonable. It isn't worth another review pass.

## Tech Debt Triage: the workflow guide's second copy of the routing table has no drift check

**Location:** `guides/workflow-selection.md:9-59`, against `global-instructions/CLAUDE.md:11-26`
**Nature:** Duplication
**Cost of Deferral:** `+1 guide edit per change to a routing row's meaning`
**Legibility-target:** for-orchestrator-synthesis

### Carrying Cost: Medium
The guide restates all 12 rows and the default as questions. This copy had already drifted:
- it had no question for row 12 until this commit;
- this branch had to change its default row, its pr-prep question and its ending to match the global file.

Main has 23 commits to the global file since 2026-09-25 and one to this guide. Health check 13 compares the global file with AGENTS.md and GEMINI.md, not with this guide.

The branch makes the copy matter slightly more, because `global-instructions/CLAUDE.md:11` now sends sessions to this guide for close calls. The damage is limited: `guides/workflow-selection.md:5` says "If this guide and CLAUDE.md conflict, CLAUDE.md wins."

This is separate from the accepted items (AGENTS.md and GEMINI.md, and the question rules stated twice).

### Fix Cost
- **Scope:** localized. Delete the tree block and point to the global table, keeping the comparisons and composition notes. `test/guides-paste-check.py:87` names the block's first line, so its entry would need to go too.
- **Effort:** under an hour
- **Risk:** low. The guide would lose its standalone tree for people who read it without the global file.
- **Incremental?** yes

### Urgency Triggers
- The next change to a row's trigger or order.
- None imminent.

### Recommendation

**Recommendation:** Fix opportunistically (in the caller's terms: accept on this branch)

The two copies agree now and the guide says which one wins. Remove the block the next time a routing row changes. Doing it here would add a structural edit after the last review pass. I don't think it needs a roadmap entry.

## Triage Summary

| # | Debt Item | Carrying Cost | Cost of Deferral | Failure Cost | Fix Cost | Urgency | Recommendation |
|---|-----------|:---:|:---:|:---:|:---:|:---:|---|
| 1 | Line-number pointers in `docs/audiences/owner.md` | Medium | +1 re-pointing per substantial skill edit above them | | Minutes | None | Fix now |
| 2 | Second copy of the routing table in the workflow guide | Medium | +1 guide edit per routing change | | Under an hour | None | Fix opportunistically |

### Recommended Order
Do item 1 with the planned wording fixes. Leave item 2 for the next routing change.

## Goal-Alignment Note
- **Success criterion:** assess debt added or removed by `6fd504cc..80541c27`, and anything on the full branch the existing decisions don't cover, with evidence, costs, urgency, a recommendation and a Legibility-target for each item.
- **Answered:** yes. Two new items, neither blocking.
- **Out of scope:** the decisions listed as already made, the fact-check's accepted fixes, `docs/reviews/` apart from the merged fact-check, and whether the cuts are wise.
- **Escalate:** nothing needs the owner. For the orchestrator: `docs/audiences/owner.md:240` has a stale pointer that the fact-check didn't list.
