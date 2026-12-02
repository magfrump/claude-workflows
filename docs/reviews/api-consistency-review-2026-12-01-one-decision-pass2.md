Commit: c17bcbb8

# API Consistency Review: feat/dev-cycle-one-decision-entries (loop pass 2, delta 5be5d979..c17bcbb8)

**Scope:** `git diff 5be5d979..c17bcbb8 -- skills/dev-cycle/SKILL.md test/scripts/build-loop-orchestrator.bats docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md` (dcb0cf3b's fixes)
**Date:** 2026-12-01
**Based on:** the pass-2 fact-check (k=1), pass 1's critique and pass 1's rubric

Saved by the orchestrator from the agent's final message. Findings and evidence are kept. The baseline and name audit are abridged.

## Baseline

- A question ID is read only through `--check-answer` (SKILL.md:229). Answers files are read only by step 7's `--check-answer` call (:392). The digest counts an ID as answered only when its Status in `docs/working/questions.md` is `ANSWERED` (scripts/dev-cycle.sh:500-512).
- Agent work line: `- **Agent: TITLE** (filed YYYY-MM-DD, step N).`, then motive and first step (:138-139). Step 3 reads the filed date (:621-625). Step 8 briefs Now items that no open judgment names (:1006-1008).
- Step 6 has four outcomes for items no open entry names (:764-775).
- "In session" is an existing answer channel (:361, :988-990, :1265).
- Only Ideas lines carry `Signal:`. Now and Next lines carry a motive.

## Pass-1 findings: status

| Pass-1 | Status | Note |
|---|---|---|
| F1 pick entry has no reader | Partly closed | See N1 |
| F2 overrule promise | Closed | "in session" matches :988 |
| F3 Default placement | Partly closed | See N3, N4 |
| F4 two tests | Closed | |
| F5 `> Reason:` exception | Closed | |
| F6 merge entry order | Mostly closed | See N6 |
| F7, F9, F11 | Declined, recorded | Acceptable |
| F8 reference forms | Closed | |
| F10 standing pick location | Closed | |

## Findings

#### N1. An answer to a pick entry is not read when it is in an answers file, and step 6 has no outcome for a different pick
**Severity:** Inconsistent
**Location:** `skills/dev-cycle/SKILL.md:908-914`, `:229`, `:392`, `:764-775`; `scripts/dev-cycle.sh:506-512`; research doc `:54`
**Confidence:** High
**Legibility-target:** for-author
**Evidence:**
> "as the interim, and a Now item `- **Agent: apply Q-NNN, STEM's pick**` that step 6 acts on once it is answered"
> "A question ID from a brief is read only through `--check-answer`." (:229)

The digest frees the item only when the entry's own Status says ANSWERED. Step 7's `--check-answer` call takes only `Asked:` items and merge entries, so an answers-file reply such as `Q-NNN: [2]` is never read. Step 6 has no outcome for a different pick; step 8 is the reader in practice.
**Recommendation:** Add the pick IDs to step 7's `--check-answer` call, and say Done when the answer is the pick, otherwise agent work for step 8.

#### N2. The pick's Now item is written as a partial agent-work line
**Severity:** Minor
**Location:** `skills/dev-cycle/SKILL.md:910-911` against `:138-139`
**Confidence:** Medium
**Legibility-target:** for-author
**Evidence:** > "a Now item `- **Agent: apply Q-NNN, STEM's pick**` that step 6 acts on"

The `(filed DATE, step N).` suffix that step 3's staleness test reads is missing.
**Recommendation:** Add `(filed YYYY-MM-DD, step 7).`.

#### N3. "After the signal" has no anchor on Now, Next or Done lines
**Severity:** Minor
**Location:** `skills/dev-cycle/SKILL.md:120-123`
**Confidence:** Medium
**Legibility-target:** for-author
**Evidence:** > "written after the signal on that item's roadmap line as `Default DATE: WHAT`"
**Recommendation:** "after the signal, or after the motive on a Now or Next line". Move the loop's-pick pointer out of the roadmap-line clause.

#### N4. "A friction Idea: step 6" points at a step silent on defaults
**Severity:** Minor
**Location:** `skills/dev-cycle/SKILL.md:123`; research doc `:48`
**Confidence:** Medium
**Legibility-target:** for-author
**Evidence:** > "(a friction Idea: step 6; a loop's pick: step 7)"
**Recommendation:** State in the Rules that a friction Idea takes no default.

#### N5. Step 7 restates the apply-an-answer rule without the source limit and PATH:LINE
**Severity:** Minor
**Location:** `skills/dev-cycle/SKILL.md:908-910` against `:126-129`
**Confidence:** Medium
**Legibility-target:** for-author
**Evidence:** > "one an owner answer or decision on record settles is applied, one line of the merge entry … quoting those words;"
**Recommendation:** "one the Rules say settles it … quoting it with its PATH:LINE".

#### N6. The merge-entry parenthetical, read literally, puts the grammar's closing lines above the table
**Severity:** Minor
**Location:** `skills/dev-cycle/SKILL.md:891-892`
**Confidence:** Low
**Legibility-target:** for-author
**Evidence:** > "(every line above the table but the TIP and `--check`'s lines, which go last)"
**Recommendation:** Name the closing lines as below the table, then the TIP, `--check`'s lines and any marker body.

#### N7. The unit replaced for `<!--` in a cell or owner quote is unclear
**Severity:** Informational
**Location:** `skills/dev-cycle/SKILL.md:134-135`
**Confidence:** Medium
**Legibility-target:** for-author
**Evidence:** > "a `<!--` in them replaced as step 7 replaces one in a reason."
**Recommendation:** Name the unit and keep the quote's PATH:LINE.

#### N8. Defaults and applied answers can be overruled only in session
**Severity:** Informational
**Location:** `skills/dev-cycle/SKILL.md:1261`
**Confidence:** Medium
**Legibility-target:** for-author
**Evidence:** > "one line from you, in session, overrules any of them"

Accurate. A default has no ID, so there is no asynchronous route. Noted only so that the asymmetry is deliberate.
**Recommendation:** None required.

## What Looks Good

F2, F4, F5 and F8 are closed exactly. The PATH:LINE quote form matches `--check-answer`'s `OPTION Q-NNN from PATH:LINE`. The count rule is keyed on the installer. The bats pins are scoped to the bullet and pass (1/1).

## Goal-Alignment Note
- Success criterion (restated verbatim): an API-consistency critique in the api-consistency-reviewer skill's format, returned in full as your final message.
- Answered: yes.
- Out of scope: security and performance; commits outside the delta.
- Escalate: N1, which widens the fact-check escalation to the answers-file route.
