Commit: 1f0a4929

# Security Review: feat/dev-cycle-one-decision-entries (loop pass 3)

**Scope:** `git diff c17bcbb8..1f0a4929 -- skills/dev-cycle/SKILL.md test/scripts/build-loop-orchestrator.bats docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md` (e8e1f655)
**Date:** 2026-12-01
**Based on:** the pass-3 fact-check (k=1), the pass-2 critique, and H1/S1 from main's `docs/constraints.md`

Saved by the orchestrator from the agent's final message, abridged.

## Pass-2 findings: closure

| Pass-2 # | Status |
|---|---|
| 1 (owner-word source allowlist by file) | Closed: answer line, answers file, or a decision record naming the owner's call; pinned |
| 2 (no outcome for a different pick) | Partly closed: residual is Finding 1 |

## Findings

#### 1. A questions-file answer frees the `apply Q-NNN` item in the digest, so step 6 can move it to Done before step 7 reads which option the owner picked
**Severity:** Low
**Location:** `skills/dev-cycle/SKILL.md:983-985`, `:776-777`; `scripts/dev-cycle.sh:500-511, 566-576`
**Confidence:** High
**Legibility-target:** for-author
**Evidence:**
```
  - finished (its last step merged or ran, or its hold was answered and nothing follows):
    → Done, with the commit or answer that finished it;
```
This is the normal path: an in-session answer is landed by step 9 as `--answered`, and step 6 of the next iteration meets the item first. The owner's choice is lost while the loop's merged pick stays. It is an honest slip, visible and reversible.
**Recommendation:** Step 6 leaves `apply Q-NNN` items to step 7.

#### 2. The pick-entry outcome needs the option number and a PATH:LINE that `--check-answer` does not supply for questions-file answers
**Severity:** Low
**Location:** `skills/dev-cycle/SKILL.md:962-967`, `:983-985`
**Confidence:** Medium
**Legibility-target:** for-author
**Evidence:**
```
Then answers, only through `--check-answer` (main's commit: an answer in a working tree is
```
A literal `drop` could close the item, and reading the questions file directly invites a working-tree read (D8).
**Recommendation:** Record or fix the pick's number; keep/drop/done mean [1]/[2]/[3]; `unrecognized` goes to the record and the final message; cite the ID for an in-entry answer.

## Primitive sweep

No dangerous primitives in scope.

## Goal-Alignment Note
- Success criterion (restated verbatim): a security critique in the security-reviewer skill's format, returned in full as your final message.
- Answered: yes.
- Out of scope: a hostile loop (S1); findings outside the delta.
- Escalate: Findings 1 and 2 confirm the fact-check escalations.
