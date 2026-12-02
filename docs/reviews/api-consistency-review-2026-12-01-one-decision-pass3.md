Commit: 1f0a4929

# API Consistency Review: feat/dev-cycle-one-decision-entries (loop pass 3, delta c17bcbb8..1f0a4929)

**Scope:** `git diff c17bcbb8..1f0a4929 -- skills/dev-cycle/SKILL.md test/scripts/build-loop-orchestrator.bats docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md` (e8e1f655)
**Date:** 2026-12-01
**Based on:** the pass-3 fact-check (k=1) and the pass-2 critique (N1-N8)

Saved by the orchestrator from the agent's final message, abridged.

## Pass-2 status

N1 is partly closed (F1, F2 below). N2-N7 are closed. N8 was declined, with its reason recorded.

## Findings

#### F1. The pick-entry outcome needs facts `--check-answer` does not print: which option was the loop's pick, and a PATH:LINE for a questions-file answer
**Severity:** Inconsistent
**Location:** `skills/dev-cycle/SKILL.md:983-985`, `:913-914`, `:962-966`
**Confidence:** High
**Legibility-target:** for-author
**Evidence:**
> "the loop's options with its pick as the interim" (:913-914)

The pick can be any number. `unrecognized` and options past [3] have no outcome. An in-entry answer prints no line.
**Recommendation:** Pin the pick to [1], name the `unrecognized` outcome, and cite the entry's ID for an in-entry answer.

#### F2. An answer in the questions file reaches step 6 before step 7, and step 6 may move or park the item
**Severity:** Inconsistent
**Location:** `skills/dev-cycle/SKILL.md:776-779` against `:983-985`
**Confidence:** Medium
**Legibility-target:** for-author
**Evidence:**
> "- finished (its last step merged or ran, or its hold was answered and nothing follows):"
**Recommendation:** Step 6 leaves `apply Q-NNN` items to step 7.

#### F3. Step 3's stale-agent-work rule does not exempt an item an open entry holds, and the rewritten item's filed date is unstated
**Severity:** Minor
**Location:** `skills/dev-cycle/SKILL.md:623-627`, `:985`
**Confidence:** Medium
**Legibility-target:** for-author
**Evidence:**
> "One filed before the last cycle record is stale and gets an action now"
**Recommendation:** Add "one an open entry names waits for it", and state the rewritten item's date.

#### F4. "After the signal (Now, Next: the motive)" gives no place for a Done default
**Severity:** Minor
**Location:** `skills/dev-cycle/SKILL.md:120-122`
**Confidence:** Medium
**Legibility-target:** for-author
**Evidence:**
> "as `Default DATE: WHAT` after the signal (Now, Next: the motive) on its roadmap line"
**Recommendation:** Add "Done: after what finished it".

#### F5. Where the marker body goes relative to the TIP and `--check` lines is not stated
**Severity:** Informational
**Location:** `skills/dev-cycle/SKILL.md:893-894`, `:916`
**Confidence:** Medium
**Legibility-target:** for-author
**Evidence:**
> "the grammar's closing lines below it, then the TIP and `--check`'s lines"
**Recommendation:** Write "then the TIP, `--check`'s lines and any marker body".

## Goal-Alignment Note
- Success criterion (restated verbatim): an API-consistency critique in the api-consistency-reviewer skill's format, returned in full as your final message.
- Answered: yes.
- Out of scope: security and performance; commits outside the delta.
- Escalate: F1 and F2.
