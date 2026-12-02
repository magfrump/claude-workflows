Commit: ccf305cb

# Security Review: feat/dev-cycle-one-decision-entries (loop pass 4)

**Scope:** `git diff 1f0a4929..ccf305cb -- skills/dev-cycle/SKILL.md test/scripts/build-loop-orchestrator.bats docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md` (bd471767); the skill was read at ccf305cb
**Date:** 2026-12-01

Saved by the orchestrator from the agent's final message, abridged. Pass-3 findings 1 and 2 are closed.

## Findings

#### 1. A rewritten pick item still titled "apply Q-NNN" is read again and re-dated every iteration
**Severity:** Low
**Location:** `skills/dev-cycle/SKILL.md:965`, `:984-987`, `:776`
**Confidence:** Medium
**Legibility-target:** for-author
**Evidence:**
```
  `drop` or `done` rewrites it as agent work applying that option (filed that day, step 7),
```
**Recommendation:** The rewritten item must not keep the `apply Q-NNN` title, or step 7 reads only the exact title. Set the filed date once.

#### 2. An `unrecognized` pick answer is later reached by step 3's stale rule, which can override the owner's words or ask again
**Severity:** Low
**Location:** `skills/dev-cycle/SKILL.md:623-628`, `:986-987`
**Confidence:** Medium
**Legibility-target:** for-author
**Evidence:**
```
- Read Now's agent work items. One filed before the last cycle record, and named by no open entry,
```
**Recommendation:** Keep the item out of step 3's mechanical path, and cap pick entries at three options.

#### 3. The pick entry renumbers the loop's options while the quoted marker body keeps the loop's numbers
**Severity:** Low
**Location:** `skills/dev-cycle/SKILL.md:913-916`, `:958`
**Confidence:** Medium
**Legibility-target:** for-author
**Evidence:**
```
  by the Rules' test, it gets its own `you: judgment` entry, the loop's options with its pick
```
**Recommendation:** Say on the owner's screen that the numbers are this entry's, giving the loop's number for each.

#### 4. Step 3's exception covers any item naming an open entry, even only in passing
**Severity:** Informational
**Location:** `skills/dev-cycle/SKILL.md:623`
**Confidence:** Medium
**Legibility-target:** for-author
**Evidence:**
```
- Read Now's agent work items. One filed before the last cycle record, and named by no open entry,
```
**Recommendation:** Narrow it, or reuse step 6's "in passing" wording.

## Primitive sweep

No dangerous primitives in scope.

## Goal-Alignment Note
- Success criterion (restated verbatim): a security critique in the security-reviewer skill's format, returned in full as your final message.
- Answered: yes.
- Out of scope: a hostile loop (S1).
- Escalate: Findings 1-3 confirm the fact-check escalations.
