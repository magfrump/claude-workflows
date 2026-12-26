Commit: 0c69bc8a

# API Consistency Review — docs/push-rule-in-workflows (confirming pass)

**Scope:** `git diff main...HEAD`; the "API" is the workflow and guide text sessions follow
**Date:** 2026-12-25
**Based on:** `fc-findings.md` (three fact-check replicates, merged)

### Baseline Conventions

- The approval rule lives once, in "Operating Modes" (`global-instructions/CLAUDE.md:81`). Workflows restate only the part they need and name the section.
- A step is echoed in its "Done when" items and in a quick-reference row. The echoes are shorter, but must not permit more than the step does.
- Gated actions carry their gate in the quick-reference row, e.g. `workflows/branch-strategy.md:454` "(user approval required)" and `:457` "(lightweight, gated force-push)".

### Name-Pattern Audit

The diff introduces no new public names: no command, flag, file, heading or placeholder. `dev-refresh-<YYYY-MM-DD>` and `#<a>, #<b>` were already in use.

### Findings

#### 1. The "Open PR" row leaves out the force-push limit that its step and its sibling quick reference state

**Severity:** Minor
**Location:** `workflows/branch-strategy.md:452` (step at `:94-97`)
**Move:** 7, asymmetry (summary against step)
**Confidence:** High that the text differs; Low that a session would act wrongly, since the step and the global rule both state the limit
**Legibility-target:** for-author

**Evidence:**
- Row, `workflows/branch-strategy.md:452`: `| Open PR | Push feature branch, PR targets main (/away: only a draft goes without asking; /active: ask first) |`
- Step, `workflows/branch-strategy.md:96-97`: `If a rebase rewrote commits you had / already pushed, the push is a force-push, which needs approval in either mode.`
- Sibling, `guides/pr-prep-quick-ref.md:65`: `(/active: ask first; a force-push after a rebase: ask first in either mode)`

This branch added the force-push sentence to the step and to the pr-prep quick reference, but not to this row. Read alone, the row could suggest that a rebased draft branch may be pushed again in /away mode without asking. The brief's criterion 6 asks that this table say the same as the steps it summarises. The fix adds no approval, because the rule already requires it.

**Recommendation:** Replace the row's bracket with: `(/away: only a draft goes without asking; /active: ask first; a force-push after a rebase: ask first in either mode)`. This is optional and should not hold the merge.

### What Looks Good

I read each of these against the whole step or section.

- **The rule's strength matches everywhere it is stated.** `workflows/branch-strategy.md:94-97` and `workflows/pr-prep.md:28` both say "only a draft PR, and ordinary pushes to it while it stays one, go without asking". `workflows/pr-prep.md:314` and `guides/pr-prep-quick-ref.md:16`, `:65` agree. None is looser or stricter than "Operating Modes".
- **The refresh list is consistent.** These all describe the same set:
  - step 1 (`:232-242`) and step 3 ("on the recorded list", `:257`)
  - "Done when" (`:413`, `:415`) and the quick-reference rows (`:458-459`)
  - `workflows/pr-prep.md:105`

  I ran the filter with `jq -r`. It dropped `dev-refresh-2026-12-01` and kept `feat/dev-refresh-x` and `dev-refresh-2fa`.
- **Step 7 and its "Done when" item cover the same cases.** `:419` allows a draft PR, an approved push without one, or a user told that the PR could not be created. Those are the cases at `:332-346`.
- **The sample prompt matches its lead-in and the paragraph that quotes it.**
  - `:384` quotes "nothing more is pushed", the wording at `:375`.
  - "Promote now" (`:371`) names the refresh branch the user is approving.
  - The reset procedure's `git push --force-with-lease origin dev` (`:185`) is correctly different, because local `dev` has just been replaced there.
  - `patterns/requesting-user-input.md:143` still describes this gate correctly.
- **Pointers hold.** Row 12 in `global-instructions/CLAUDE.md:7` is the dev-cycle row, which includes a question form ("what should we work on next"). The skill guide's first check lists 12 skills, matching its new "left out on purpose" comment.

**Considered, not filed**
- "All open PRs" in the purpose sentences (`workflows/branch-strategy.md:197`, `:202`, `:221`; `workflows/pr-prep.md:500`; `guides/workflow-selection.md:133`) is a description. Step 1 governs, and no session would act wrongly on it.
- After "Promote now", the session's own local `dev` is still the old one. The prompt's "teammates with `dev` checked out must reset to the new tip" already covers that.
- The three record-only fact-check items belong to the orchestrator.

### Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | "Open PR" row omits the force-push limit its step states | Minor | `workflows/branch-strategy.md:452` | High (text), Low (impact) |

### Overall Assessment

The changed text is consistent with the owner's rule and with itself. Steps, "Done when" items, the sample prompt and the cross-file summaries agree in meaning and strength. The one gap is a summary row that is shorter than its step, fixable in place with one clause. Nothing breaks an existing reader, and nothing here should block the merge.

## Goal-Alignment Note
- Success criterion (restated verbatim): every claim or finding is checked against the actual text or by execution, with verbatim evidence and `path:line`, in the format your skill file sets.
- Answered: yes, one Minor finding
- Out of scope: the rule's own wording; settled rows A6 and A9; other reports in `docs/reviews/`
- Escalate: nothing
