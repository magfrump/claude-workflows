Commit: 292e1adb

# API Consistency Review: feat/dev-cycle-one-decision-entries, pass 5 (delta ccf305cb..292e1adb)

**Scope:** `git diff ccf305cb..292e1adb -- skills/dev-cycle/SKILL.md test/scripts/build-loop-orchestrator.bats docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md` (d86ddbcb)
**Date:** 2026-12-01

Saved by the orchestrator from the agent's final message, abridged. Pass-4 F1-F7 are closed as worded; the residuals follow.

## Findings

#### F1. Step 8 lacks the pick-item exception that steps 3, 6 and 7 share
**Severity:** Inconsistent
**Location:** `skills/dev-cycle/SKILL.md:1013-1014`, `:1030-1032`
**Confidence:** High
**Legibility-target:** for-author
**Evidence:**
> "Take the Now items whose first step needs no open choice (no open `you: judgment` names them)" (:1013-1014)
**Recommendation:** Add the exception and pin it.

#### F2. A loop's fourth or later option is not offered and has no exit, unlike the merge entry's different-pick rule
**Severity:** Inconsistent
**Location:** `skills/dev-cycle/SKILL.md:914-918`, `:984-987`
**Confidence:** Medium
**Legibility-target:** for-author
**Evidence:**
> "a different pick the user names becomes a roadmap item." (:917-918)
**Recommendation:** Name the options left out below the table, and reuse the different-pick rule.

#### F3. After an answers-file drop or done, the entry stays OPEN and the retitle's new title is unspecified
**Severity:** Inconsistent
**Location:** `skills/dev-cycle/SKILL.md:984-987`
**Confidence:** Medium
**Legibility-target:** for-author
**Evidence:**
> "retitles it, without `STEM's pick`, as agent work applying that option" (:985)
**Recommendation:** Give the new title in full, with no Q-ID.

#### F4. Whether the `Applied:` rule covers pick entries is unclear
**Severity:** Minor
**Location:** `skills/dev-cycle/SKILL.md:999-1002`
**Confidence:** Medium
**Legibility-target:** for-author
**Evidence:**
> "Add each ID acted on to the brief's `Applied:` line as `Q-NNN=ACTION`" (:999)
**Recommendation:** "(a pick entry's item is its own record: no `Applied:` item)".

#### F5. The research doc still gives the old Done placement
**Severity:** Minor
**Location:** research doc `:56`
**Confidence:** High
**Legibility-target:** for-author
**Evidence:**
> "after what finished it on a Done line (pass 3)"
**Recommendation:** Update it.

## Goal-Alignment Note
- Success criterion (restated verbatim): an API-consistency critique in the api-consistency-reviewer skill's format, returned in full as your final message.
- Answered: yes.
- Out of scope: security, performance, S2.
- Escalate: F1, F2, F3.
