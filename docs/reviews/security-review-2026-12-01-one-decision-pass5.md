Commit: 292e1adb

# Security Review: feat/dev-cycle-one-decision-entries (loop pass 5)

**Scope:** `git diff ccf305cb..292e1adb -- skills/dev-cycle/SKILL.md test/scripts/build-loop-orchestrator.bats docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md` (d86ddbcb)
**Date:** 2026-12-01

Saved by the orchestrator from the agent's final message, abridged. Pass-4 findings 1-3 are closed; finding 4 is carried.

## Findings

#### 1. Step 8 can brief an `apply ... STEM's pick` item whose prose answer is `unrecognized`
**Severity:** Low
**Location:** `skills/dev-cycle/SKILL.md:1013-1014`
**Confidence:** Medium
**Legibility-target:** for-author
**Evidence:**
```
Take the Now items whose first step needs no open choice (no open `you: judgment` names
```
**Recommendation:** Give step 8 the same exception as steps 3 and 6.

#### 2. An `unrecognized` pick answer has no reachable exit (an answers file cannot override a prose answer; options past [3] cannot be named)
**Severity:** Low
**Location:** `skills/dev-cycle/SKILL.md:986-987`; `scripts/lib/dev-cycle-read.sh:1380`
**Confidence:** High
**Legibility-target:** for-author
**Evidence:**
```
  the record and each final message until it is answered by number.
```
**Recommendation:** Apply the merge entry's different-pick rule (`:917-918`).

#### 3. After an answers-file drop or done, a retitled item that keeps Q-NNN stays held by an entry that never closes
**Severity:** Informational
**Location:** `skills/dev-cycle/SKILL.md:985-986`
**Confidence:** Medium
**Legibility-target:** for-author
**Evidence:**
```
  citing `from PATH:LINE` if printed, else Q-NNN (answered, so it holds nothing); `unrecognized`:
```
**Recommendation:** The retitled item does not name Q-NNN.

#### 4. Step 3 counts an open ID named only in passing (carried)
**Severity:** Informational
**Location:** `skills/dev-cycle/SKILL.md:623-624`
**Confidence:** Medium
**Legibility-target:** for-author
**Evidence:**
```
- Read Now's agent work items. One filed before the last cycle record, named by no open entry or watch and
```
**Recommendation:** Reuse step 6's "in passing" wording.

## Primitive sweep

No dangerous primitives in scope.

## Goal-Alignment Note
- Success criterion (restated verbatim): a security critique in the security-reviewer skill's format, returned in full as your final message.
- Answered: yes.
- Out of scope: a hostile loop (S1).
- Escalate: Findings 1-3 confirm the fact-check escalations.
