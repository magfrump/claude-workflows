Commit: 159378f9

# API Consistency Review: post-hoc review report, pass 3

**Scope:** the report `docs/working/research-2026-12-29-post-hoc-review-four-merges.md` at 159378f9, mainly what `3b713f7e..159378f9` changed
**Date:** 2026-12-29
**Based on:** reading, plus a pin search over the fact-checker's edited scratch copies (`fc3/copy1` to `copy3`; script `api3/pins.py`)

> ⚠️ **No code fact-check report provided.** This pass's fact-check was still running, so API documentation claims have not been independently verified against implementation.

**Result:** all ten findings of the last pass are closed. The three units can be briefed as written. There are three small findings, and none blocks a brief. I left out the security critic's five points and have no disagreement with them.

### Baseline Conventions

- **Pins:** tests quote skill wording as exact phrases, so a changed phrase needs its test in the same unit.
- **Answers:** an option number written only in an answers file, against a different recorded answer, reads as `skip`.
- **Merging:** no build loop can land `docs/dev-cycle.md`. Any `SKILL.md` change needs the owner's approval to merge.

### Last pass's findings

| # | Closed? | Where |
|---|---|---|
| 1. `docs/dev-cycle.md` in units | Yes | "By hand" paragraph; no unit lists it |
| 2. Orchestrator suite missing | Yes | Units 1 and 2 name it and its lines (one line too many: Finding 3) |
| 3. Owner's merge for all three | Yes | "write them `Policy: review`" |
| 4. F8 logs every old build | Yes | Two days' records, since the rule landed; earlier days left out of the total |
| 5. F4: N used twice, `?` rule, lines | Yes | C for the token figure; `?` and `+` rules kept; `:888` and `:891` |
| 6. F4 `:1485` | Yes | List kept, step 8 added |
| 7. Compactions counted twice | Yes | F7, and unit 2's test |
| 8. Docstring | Yes | F7 |
| 9. Tests assigned but not asked for | Yes | Units 1 and 2; F10's leftovers stated |
| 10. `awaiting go` label | Yes | Third label added (its wording: Finding 2) |

### Name-Pattern Audit

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `STEM run N spent:` | record line | `STEM dispatched N, task ID` | `skills/dev-cycle/SKILL.md:1648` | Consistent |
| `last context C tokens` | field | `last context N tokens` | `skills/dev-cycle/SKILL.md:891` | Consistent; ends the double use of N |
| `reapprove-N-STEM`, N one more than the highest | slug rule | `blocked-STEM-N` | `skills/dev-cycle/SKILL.md:1117-1118` | Consistent |
| `answers disagree: STEM` | `10.` label | `awaiting go: STEM`, `held: STEM` | `skills/dev-cycle/SKILL.md:1628` | Shape consistent; words too narrow (Finding 2) |

### Findings

#### 1. F2 leaves the final message telling the owner "[1] starts it"

**Severity:** Minor
**Location:** report `:64` (F2, last bullet); `skills/dev-cycle/SKILL.md:1707`
**Move:** Trace the consumer contract (3)
**Confidence:** High on the text; Medium on the effect
**Legibility-target:** for-author

**Evidence:**
- Report: "**At `:1307` change the end of the [3] text to:** "a later [1], given in session, starts it"
- Skill, final message: "the held briefs in roadmap order, each with its ID and "[1] starts it""

F2 adds "in session" at `:1307` and in `docs/dev-cycle.md`, but not in the line the owner sees every iteration. An owner who writes that [1] in an answers file gets `skip` when the [3] was given in session, and nothing starts. No test quotes "[1] starts it".

**Recommendation:** Add to F2's last bullet: "At `:1707` change '[1] starts it' to '[1], given in session, starts it'."

#### 2. `answers disagree` would be logged when an answers file only can't be read

**Severity:** Minor
**Location:** report `:61` (F2)
**Move:** Error consistency (4), naming (2)
**Confidence:** High
**Legibility-target:** for-author

No existing precedent in `skills/dev-cycle/SKILL.md` for a `10.` label for a `skip`. (Lowered one tier for this.)

**Evidence:**
- Report, F2: "or, on a `skip`, `answers disagree: STEM`"
- Report, F1: "Any other `skip` (a file that can't be read, a [1] against a [3])"
- Fact-checker's probe, `fc3/answers.txt`: "skip Q-130: an answers file on or after its Opened: date cannot be read: the code fence opened at line 2"

F1 separates these cases, but F2's label does not. One malformed file would mark every waiting brief as a disagreement, and the owner would look for one that does not exist.

**Recommendation:** Change the label to "`answer not read: STEM (WHY)`, WHY the `skip` line's reason".

#### 3. Unit 2 says the quote at `:890` changes, but it no longer does

**Severity:** Informational
**Location:** report `:231` (unit 2, Files)
**Move:** Trace the consumer contract (3), test drift
**Confidence:** High
**Legibility-target:** for-orchestrator-synthesis

**Evidence:**
- Report: "whose quotes at `:890`, `:1910` and `:1915` change with it"
- Pin search, unit 2: breaks at `:1910` and `:1915` only

This is left over from the version of F4 that removed the list. F4 now keeps it, so both phrases at `:890` still match. A loop told to change that quote might loosen a sound pin.

**Recommendation:** Change to "whose quotes at `:1910` and `:1915` change with it".

### What Looks Good

- **One place each:** F1 to F9 are each assigned once. F2's and F9's `docs/dev-cycle.md` parts are in the by-hand paragraph.
- **Unit 1's pins are right:** the search found breaks at `:1914` and `:1917` only.
- **Unit 3 needs no test file:** the search found no broken pin. The two text-only tests in `test/skills/code-review-factcheck-replication.bats` pass on the edited copy.
- **Search string:** `rg -n ' spent: '` matches both new line forms and not `Spent today:`.
- **Merge gate:** no unit lists a file the gate refuses from a build loop.

### Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---|---|---|---|
| 1 | Final message still says "[1] starts it" | Minor | report `:64` | High/Medium |
| 2 | `answers disagree` is wrong for an unreadable file | Minor | report `:61` | High |
| 3 | `:890` is listed as changing | Informational | report `:231` | High |

### Overall Assessment

The proposed words now agree with the other readers and writers of each format, apart from the two small gaps in F2. All three fixes are a few words in the report. None needs another review pass.

## Goal-Alignment Note

- **Success criterion (verbatim):** "a short report in the api-consistency-reviewer format, returned as your final message, each finding saying what words to change. No findings is a fine result."
- **Answered:** each of the ten earlier findings is closed; the new words were compared with their other readers and writers; the units were checked for coverage, files, pins and gate refusals.
- **Out of scope:** the security critic's five points, the rubric, and the review records.
- **Escalate:** nothing.
- **Decisions I made:** I searched for broken pins and ran only the two text-only tests. The fact-checker's full test run on the edited copies had not finished, so I do not report its result. The pin search sees only strings quoted on one line of a test.
