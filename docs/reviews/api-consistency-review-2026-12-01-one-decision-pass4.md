Commit: ccf305cb

# API Consistency Review: feat/dev-cycle-one-decision-entries, pass 4 (delta 1f0a4929..ccf305cb)

**Scope:** `git diff 1f0a4929..ccf305cb -- skills/dev-cycle/SKILL.md test/scripts/build-loop-orchestrator.bats docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md` (bd471767); the skill was read at ccf305cb
**Date:** 2026-12-01

Saved by the orchestrator from the agent's final message, abridged. Pass-3 F2, F4 and F5 are closed; F1 and F3 are closed as worded, and residuals follow.

## Findings

#### F1. Pick items have no once-only record, so `unrecognized` and rewritten items recur, and step 3 can file a second entry; how the item is recognised is undefined
**Severity:** Inconsistent
**Location:** `skills/dev-cycle/SKILL.md:965`, `:984-987`, `:999-1002`, `:623-627`
**Confidence:** High
**Legibility-target:** for-author
**Evidence:**
> "`unrecognized`: the record and the final message." (:986-987)
**Recommendation:** Recognise the item by its title; a rewrite drops it; exempt the item from step 3.

#### F2. The pick entry renumbers the loop's options against the quoted body's numbers
**Severity:** Inconsistent
**Location:** `skills/dev-cycle/SKILL.md:914-918` against `:958`
**Confidence:** Medium
**Legibility-target:** for-author
**Evidence:**
> "the loop's options with its pick first, as [1] and the interim" (:914-915)
**Recommendation:** Give each option's loop number.

#### F3. On a pick entry the answer words act as option numbers, and options past [3] have no outcome
**Severity:** Inconsistent
**Location:** `skills/dev-cycle/SKILL.md:966-968`, `:982-987`
**Confidence:** Medium
**Legibility-target:** for-author
**Evidence:**
> "likewise 2 or `drop`, 3 or `done`; anything else, `unrecognized`" (:967)
**Recommendation:** Cap pick entries at three options, and say `drop`/`done` mean [2]/[3] there.

#### F4. Step 3's new predicate drops "or watch" and the "in passing" rule
**Severity:** Minor
**Location:** `skills/dev-cycle/SKILL.md:623-630`
**Confidence:** Medium
**Legibility-target:** for-author
**Evidence:**
> "One filed before the last cycle record, and named by no open entry," (:623)
**Recommendation:** Reuse the "no open entry or watch" wording.

#### F5. "Filed that day" has no antecedent
**Severity:** Minor
**Location:** `skills/dev-cycle/SKILL.md:985`
**Confidence:** Medium
**Legibility-target:** for-author
**Evidence:**
> "(filed that day, step 7)" (:985)
**Recommendation:** "filed with this iteration's date".

#### F6. A Done default may have no anchor
**Severity:** Informational
**Location:** `skills/dev-cycle/SKILL.md:120-122`
**Confidence:** Low
**Legibility-target:** for-author
**Evidence:**
> "Done: what finished it" (:122)
**Recommendation:** "at the line's end".

#### F7. The size paragraph's counts are the file's
**Severity:** Informational
**Location:** research doc `:67`
**Confidence:** High
**Legibility-target:** for-author
**Evidence:**
> "The 22-line Rules bullet is most of it (60 lines added, 24 removed)."
**Recommendation:** Label them as the file's.

## Goal-Alignment Note
- Success criterion (restated verbatim): an API-consistency critique in the api-consistency-reviewer skill's format, returned in full as your final message.
- Answered: yes.
- Out of scope: security and performance; S2's budget.
- Escalate: F1 and F3.
