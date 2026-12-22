Commit: b16bad91

# API Consistency Review — research/single-live-option-entries, full branch at b16bad91 (confirming pass)

**Scope:** `git diff 48f27327...HEAD`; one file under review, `docs/working/research-2026-12-22-single-live-option-entries.md` ("doc"). Contract: the merge-entry grammar.
**Date:** 2026-12-22
**Based on:** fcsum2.md (F1-F8 not re-reported), shared2.md, and the pass 1 rubric.

**Result:** no Breaking finding. 3 Inconsistent, 2 Minor, 1 Informational, all in draft wording for a later owner-reviewed unit. The pick is not affected. All 11 earlier API rows are fixed. The brief's six criteria are met, with one weakness in a worked example (finding 1).

## Baseline Conventions

- **Entry order** (`skills/dev-cycle/SKILL.md:141-146`): question, `**If you say no:**`, the lines needed to decide, the options table, the grammar's closing lines, then verbatim text.
- **Labels** are bold, sentence case, ending in a colon: `**If you say no:**`, `**How it was reviewed:**`, `**What an attacker would want here:**`, `**Why it's yours:**`.
- **Unreadable is never empty** (`SKILL.md:951-970`): the `How it was reviewed` line has its own wording for a failed read, for "no rubric", and for "docs only: no rubric expected".
- **Answers are bare numbers.** "a bare `[2]` is a complete instruction, and everything needed to act on it must already be in the entry" (global grammar). `docs/audiences/owner.md` gives about 73% bare numbers.
- **Why a brief is review** has a fixed home (`SKILL.md:1111-1131`): by-choice briefs say it in the brief. Path-held briefs need not, and the cycle record's `8.` line carries the reason.

## Name-Pattern Audit

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `**Open points:**` | entry line | `**If you say no:**`, `**How it was reviewed:**`, `**Why it's yours:**` | `skills/dev-cycle/SKILL.md:115,952`; `global-instructions/` grammar | Consistent in shape. "Open" already means an unfixed rubric row and an unanswered entry, but the uses are related and the line's text separates them |
| `You are asked because REASON.` | fixed clause | `**Why it's yours:**` | global grammar | Consistent. It replaces that line for merge entries only, and says so |
| `none that the record shows` | value | "none open", "docs only: no rubric expected" | `SKILL.md:954,967` | Consistent, properly hedged |
| `not checked: WHY` | value | "the gate could not check PATH: REASON" | `SKILL.md:956-959` | Consistent in intent. See findings 2 and 4 for where it is dropped or over-applied |
| `STAMP`, `PATHS`, `WHAT`, `REASON` | placeholders | `WHAT`, `REASON`, `TIP`, `SHA12` | `SKILL.md:919,952,988` | Consistent |

## Findings

#### 1. REASON can say "without giving a reason" when the skill records one elsewhere, and the Q-462 example does

**Severity:** Inconsistent
**Location:** doc:233-237 (draft), doc:267 (example)
**Move:** 3 (consumer contract), 7 (asymmetry)
**Confidence:** High
**Legibility-target:** for-author

Evidence:
- doc:234-236: `the brief's own stated reason for review, given as the brief's ("its brief says ..."), or "its brief says review, without giving a reason"`
- `skills/dev-cycle/SKILL.md:1124-1126`: `A path the floor or a never glob refuses is not a choice: that brief is review without the sentence, and the record's `8.` line gives the path or the rule that refuses it, as `(review: REASON)`.`
- `docs/working/cycles/cycle-2026-12-14.md:98`: `2026-12-15-remove-out-of-loop-check.md` (review: gate code)`
- doc:267: `You are asked because its brief says review, without giving a reason.`

By the skill's own rule, a brief with no by-choice sentence is one that a path rule holds. The draft's last fallback therefore reports a missing reason in exactly the cases where the `8.` line gives one.

Q-462 is a `merge-gate-` entry. Its original text named four gate-code files under "Self-merge floor". The redrafted example tells the owner there was no reason, under a heading that says gate code. The owner's first question is "Is this mine to decide?", so this is the least useful answer available. It also contradicts step 7's required per-path note in the same entry, which F2 covers from the other side.

I read the policy text of all 26 briefs. Seven give no reason (Q-442, 450, 452, 453, 460, 462, 469). All those written after the bound do, but no rule requires it.

**Recommendation:**
- Add a REASON case before the fallback: the record's `8.` line for that brief, quoted as the record's ("the cycle record says: gate code").
- Allow the plain statement "it changes gate code (PATH)" when the heading is `merge-gate-`, since a printed `path` line matching GATE_CODE proves it.
- Redo the Q-462 example.
- Do not present the `8.` line as a gate verdict. Q-490's and Q-491's `8.` lines say "an enforcement file", which is the slip the doc found.

#### 2. The final-message clause drops "not checked", so an unchecked entry looks the same as a "none" entry

**Severity:** Inconsistent
**Location:** doc:244, against doc:229-232 and doc:196
**Move:** 8 (nullability), 7 (asymmetry)
**Confidence:** High on the text, Medium on how a cycle would read it
**Legibility-target:** for-author

Evidence:
- doc:244: `becomes "(merge entries marked, with their open points if any; …".`
- doc:229-232: `A point whose source could not be read (...) reads "not checked: WHY". When no point holds and none is "not checked", WHAT is "none that the record shows".`

The entry line has three states: a named point, "not checked" and "none". The message clause carries only the first. An entry whose only content is "not checked" has no open point, so the message says nothing about it. The same sentence then offers `Q-235..237: [1]` for a batch approval. This is the read-as-nothing shape (FP-184) that the doc guards against inside the entry.

**Recommendation:** Word it "(merge entries marked, with their open points and anything not checked, if any; …". Add that wording to the planned bats case.

#### 3. `[3]` is offered as the option that acts on a point, but a bare `[3]` may not say what to do, or may do nothing

**Severity:** Inconsistent
**Location:** doc:208, 212, 222 (draft), doc:260 (Q-488 example)
**Move:** 3 (consumer contract)
**Confidence:** Medium-High
**Legibility-target:** for-author

Evidence:
- doc:260: `[3] has them reviewed first. The loop also says ... ([3] if you want that closed first).`
- `SKILL.md:930-931`: `**[3] changes needed** (the answer's note goes back to the loop)`
- `SKILL.md:1442-1443`: the re-dispatch line defines `[4] applies that row's option`, and nothing for a bare [3].
- Q-486's table (`questions.md` at 48f27327): `**[3] changes needed** | Recorded only: the brief has used its 4 dispatches, so no loop picks up your note`

Today [3] means "send my note". The new line gives it a specific effect ("has them reviewed first"), which invites a bare `Q-488: [3]`.
- **Two points on [3]:** the loop then gets an answer with no note and two candidate instructions.
- **Brief at the dispatch cap:** the line would name an option that acts on nothing. The doc never mentions the cap.

**Recommendation:** Add two sentences to the draft.
- When a point names [3], the [3] row says what a bare [3] asks for (by default, every point marked [3]).
- When the brief has used its last dispatch, the line says that [3] is only recorded.

#### 4. With no rubric, the "unreviewed" point always reads "not checked"

**Severity:** Minor
**Location:** doc:209-213, 229-231
**Move:** 4 (error consistency)
**Confidence:** Medium
**Legibility-target:** for-author

Evidence:
- doc:229-231: `(no usable STAMP, a failed git call, ...) reads "not checked: WHY"`
- `SKILL.md:966-968`: `The docs-only `none`: "docs only: no rubric expected"; the `none` of a branch that changes no path: "no change to review".`

STAMP comes from a rubric, so a missing rubric is an unusable STAMP.
- **Docs-only review brief:** the neighbouring line says no rubric is expected, while this one reports a failed check on every such entry.
- **Code branch with no rubric:** the first bullet already names it with [3], and the second adds "not checked" for the same fact.

None of the 26 entries appears to be this case. Five older ones (Q-315, 329, 333, 335, 337) are the second kind.

**Recommendation:** Say that with a `none` rubric line the unreviewed point is skipped. The first bullet covers code, and a docs-only change says "docs only: no rubric expected".

#### 5. "Leave out" a settled point, but "cite the answer": the draft does not say where

**Severity:** Minor
**Location:** doc:227-228
**Move:** 8 (contract clarity)
**Confidence:** High
**Legibility-target:** for-author

Evidence: `Leave out a point that an owner answer on the default branch settles, never one a marker or the branch reports as settled; cite the answer by its ID, option and PATH:LINE.`

If the point is left out, the line has nowhere to put the citation. If the citation goes in, the line is no longer the bare "none that the record shows". Q-486 is the real case (settled by Q-484 [2]), and none of the three examples shows it. Two cycles could write it two ways, and the owner may not learn that a known gap was dropped from the line.

**Recommendation:** Fix one form, for example "none that the record shows, apart from the gap you deferred in Q-484 [2] (PATH:LINE)". Show Q-486 as a short fourth example, or put it in place of Q-491.

#### 6. The examples never show the "not checked", pick or deny-line forms

**Severity:** Informational
**Location:** doc:246-269
**Move:** 1 (baseline)
**Confidence:** High
**Legibility-target:** for-author

The three examples cover "none", "unreviewed", "limit" and "removes". The forms a cycle is likeliest to improvise ("not checked: WHY", a [4] point, quoted `deny` lines) appear only as rules. The brief asked for three examples, so this is not a gap against it.

**Recommendation:** In the build unit, add one-line specimens of these forms to the skill text or the bats case.

## Earlier API rows (pass 1)

| Row | Check at b16bad91 | Verdict |
|---|---|---|
| A4 | "pick" is tied to [4], and "departs, limit" is a separate point that excludes flaws only in a message, record or comment (doc:94-95, 219-222). Examples redone | Fixed |
| A9 | The plain line stays and points are added only if any (doc:196, 244) | Fixed; leaves finding 2 |
| A11 | Label is "Open points", with the reason at doc:194 | Fixed |
| A12 | Policy case at doc:234 matches the `Build-loop policy:` key (`SKILL.md:178`) | Fixed |
| A13 | "the loop's pick, when [4] is offered for it" (doc:219) matches `SKILL.md:944-946` | Fixed |
| A14 | The line always ends with REASON (doc:206) | Fixed; its last fallback is finding 1 |
| A15 | Claim withdrawn, roadmap Idea named (doc:84, 301) | Fixed |
| C3 | `unread` split into a file fault and a failed read (doc:209, 230), as in `SKILL.md:956-959` | Fixed |
| C4 | "a commit named under one point is not named again" (doc:208) | Fixed |
| C5 | Register paragraph listed (doc:275); watch scheduled (doc:299) | Fixed |
| C6 | "all three with the Rules' `log.showSignature` pin" (doc:216-217) | Fixed |

## The brief's six acceptance criteria

1. **Motive, list, counts, commands: met** (doc:28-84, appendix A-B). It says the "real alternative" reading is one reader's.
2. **Test, wrong cases, cost of a wrong label: met** (doc:86-115). F7 and finding 4 are edges of the test, not gaps in the criterion.
3. **Divergent design over the six named candidates, checked against constraints and the gate: met** (candidates 0-5, plus seven more; doc:117-196).
4. **Exact text, three real entries, files to change, falsifier: met, with a weakness.** The Q-462 example follows the draft but gives the owner a misleading reason (finding 1). The change list is otherwise complete: I found no other bats pin on the step 10 phrase, and the pins at `build-loop-orchestrator.bats:474`, `519` and `532` still hold with the new line.
5. **No question the record answers: met.** None is asked.
6. **Doc with a "For the dev cycle" section naming unit, paths and policy: met** (doc:296-301).

Still owed at landing: the brief reads `Status: open`. Its last bullet asks for `done` in the change that merges this work.

## What Looks Good

- One line on every merge entry avoids an ambiguous absence, matching how `How it was reviewed` works.
- Nothing the gate parses changes: heading, option numbers and `--check-answer` stay as they are.
- The new line sits among "the lines needed to decide", so the Rules' order holds without an edit.
- Overriding `Why it's yours` for merge entries only leaves the global grammar and other repos alone.
- "None that the record shows", with the ban on "nothing to decide" and "safe", fits constraint H4.

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---|---|---|---|
| 1 | REASON says "without giving a reason" though the record's `8.` line has one | Inconsistent | doc:233-237, 267 | High |
| 2 | Final message drops "not checked" | Inconsistent | doc:244 | High / Medium |
| 3 | A bare [3] is ambiguous with two points, and inert at the cap | Inconsistent | doc:208-222, 260 | Medium-High |
| 4 | No rubric always gives "not checked" | Minor | doc:209-213, 229-231 | Medium |
| 5 | Settled point is both left out and cited | Minor | doc:227-228 | High |
| 6 | Some forms have no specimen | Informational | doc:246-269 | High |

## Overall Assessment

The drafted line fits the merge-entry grammar in name, place and shape, and the earlier API rows are really fixed. What remains is at the edges, where the line meets three other parts of the skill: step 8's home for the review reason, step 10's message, and what [3] does. Each is one or two sentences of draft wording and can be fixed in place. By effect none blocks merging a research doc. Findings 1 to 3 should be fixed here or listed for the follow-up unit, because that unit will copy this text.

## Goal-Alignment Note

- **Success criterion:** "an API-consistency review structured per the skill, each finding with severity, location, verbatim evidence, confidence and a specific recommendation."
- **Answered:** the drafted line against the entry grammar, steps 7-10, the Rules, owner.md and the bats pins; the 11 earlier API rows; the six acceptance criteria.
- **Out of scope:** fact-check rows F1-F8 (cited only where they touch a finding), re-running the draft's git commands, security and performance.
- **Escalate:** nothing needs the owner. The orchestrator chooses between fixing findings 1-3 now and handing them to the follow-up unit.
- **Decisions I made:** I rated findings 1-3 Inconsistent, not Breaking, because nothing consumes the draft yet. I wrote no files, and started no agents or background processes.
