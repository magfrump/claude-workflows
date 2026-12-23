# API Consistency Review: research/asks-rerun-2026-12 (drafted watch texts and roadmap notes)

**Commit:** bbf646dc

**Scope:** `git diff main...HEAD -- docs/working/`, one file: `docs/working/research-2026-12-22-asks-rerun-2026-12.md` ("the doc")
**Date:** 2026-12-22
**Based on:** the fact-check summary in the brief to me. Its known items are not repeated.

**Verdict:** the decision is sound and the new watch files cleanly. The Q-482 amendment needs repair before anyone pastes it: it gives one event two different follow-ups, and it leaves one kind of slip uncounted. No Breaking findings, 3 Inconsistent, 5 Minor.

## Baseline Conventions

- **Watch grammar:** `### Q-NNN · slug`, then the `Needs / Opened / Status` line, a one-line question and labelled bullets. `questions.sh check` tests only the heading, route, date, status, section and index.
- **Closing a watch:** step 3 of the dev-cycle skill closes a met watch. It sets `ANSWERED`, adds a `Q-NNN: met — EVIDENCE` line and moves the entry under `## Closed`. One firing therefore ends the whole entry.
- **Readings:** periodic watches (Q-381, Q-446, Q-413) leave one dated line per reading, met or not. Each names its commands and what it files.
- **Q-482 today:** one window (the first ten cycle records after the install), one instrument (the records' `8.` lines), one remedy (candidate 6 of its own research doc, "the owner's word only").

## Name-Pattern Audit

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `asks-load-after-second-rerun` | watch slug | `asks-load-after-rerun`, `merge-approval-revisit-3` | `docs/working/watching.md:346`, `:275` | Consistent |
| Conditions 1 to 4 | condition numbers | Q-381's conditions 1 to 4 | `docs/working/watching.md:356-359` | Inconsistent: 3 and 4 swap meaning (finding 7) |
| L, M, C, T, D1, D2 | reading fields | the same letters in Q-381 | `docs/working/watching.md:355-359` | Consistent |
| P, N | reading fields | R, B in Q-381 | `docs/working/watching.md:358-359` | Consistent: new letters for new quantities |
| `Also counted (added DATE, from DOC)`, `How each path is checked`, `Reading it`, `Before the window` | bullet labels | `Window`, `Fires on`, `Second look` | `docs/working/watching.md:294-296` | Labels fine; the content conflicts (findings 1 to 3) |

## Findings

#### 1. The Q-482 amendment gives one brief two different follow-ups

**Severity:** Inconsistent
**Location:** doc `:409-411`, against `docs/working/watching.md:294-295`
**Move:** 3 (consumer contract)
**Confidence:** High

Evidence:
```
watching.md:294  A brief marked without the form `(review by choice: REASON)` counts as one whose reason names no choice.
watching.md:295  Fires on: the first by-choice brief in the window whose reason is one the bound names as not a reason (quota, ..., the kind of path ...), or that names no choice ... Then file agent work ... (the research doc's candidate 6).
doc:411          the brief fires this watch, and the work to file is the roadmap Idea "Flag a review brief that nothing forces to review", moved to Now, not candidate 6.
```
Take a record line `(review: an enforcement file)`. It is "marked without the form", and its reason is "the kind of path".
- An agent reading the old lines files candidate 6, which removes the cycle's right to choose review.
- An agent reading the new line moves the script Idea to Now.

The draft leaves both old lines in place and does not say it overrides them. It also does not say what happens to the rest of the watch. Step 3 closes a watch on its first firing, so one unlabelled slip would end the by-choice count the watch was filed for.

**Recommendation:** Start the first added line with: "This line, not the last sentence of Window or Fires on, governs a brief whose `Policy: review` carries no `review by choice:` sentence." Then say whether a firing closes the entry. I suggest: "It closes only this part; the by-choice count goes on to the tenth record."
**Legibility-target:** the step 3 agent that reads Q-482 with only `watching.md` open.

#### 2. A by-choice brief that the record labels plainly is counted by neither test

**Severity:** Inconsistent
**Location:** doc `:409`, against `docs/working/watching.md:294`
**Move:** 7 (asymmetry)
**Confidence:** High on the text; no such case found in the window so far

Evidence:
```
watching.md:294  Count with `rg -n '^8\. briefs: .*review by choice' docs/working/cycles/`
doc:409          For one with `Policy: review` and no `review by choice:`, list the paths ...
```
The old test looks in the cycle **record**. The new test excludes by what the **brief** says. A brief that holds `review by choice: quota`, listed in the record as `(review: ...)`, is missed by the `rg` and skipped by the new line. This is the blind spot the amendment exists to close.

**Recommendation:** Classify from the brief alone. For every `Policy: review` brief written in the window: if it holds `review by choice:`, judge its reason under "Fires on", whatever the record's `8.` line says. If not, run the path check.
**Legibility-target:** the step 3 agent, and the author of the closing count.

#### 3. "Every brief that an `8.` line in the window names" can pull in old briefs, and the window's first record is not stated

**Severity:** Inconsistent
**Location:** doc `:409`, `:412`
**Move:** 3
**Confidence:** Medium

Evidence:
```
doc:409                     Open every brief that an `8.` line in the window names.
cycle-2026-12-15.md:863     8. briefs: none; queue full (open briefs holding slots: ..., guard-taint-check-fail-closed, firewall-residual-gradle-front-end, ...)
watching.md:294             the first ten cycle record files ... dated after the release that carries aea56a73 is installed
```
An `8.` line also names briefs that hold slots or were passed over, not only those written in that iteration. Line 863 names the Q-490 and Q-491 briefs that way. A similar line inside the window would bring in a brief from before it.

The start is also open to two readings. The release was installed on 2026-12-15, the date of that record. An agent who counts that file as "after" fires at once. The "Before the window" line implies the other reading without saying so.

**Recommendation:** Write "every brief that an `8.` line in the window lists as **written that iteration**". Add: "The window's first record is `cycle-2026-12-21.md`; `cycle-2026-12-15.md` is before it."
**Legibility-target:** the step 3 agent counting to ten.

#### 4. "Cannot tell" has no way to be settled, and paths named only in the goal are missed

**Severity:** Minor
**Location:** doc `:409`, `:411`
**Move:** 8 (absent values)
**Confidence:** Medium

Evidence:
```
doc:409  list the paths its acceptance criteria tell the loop to change
doc:411  ... criteria that name no path: `cannot tell`, said in the cycle record, and this watch does not close as clean until it is settled.
```
No one is told how to settle it, so one vague brief could hold Q-482 open for good. Its Interim line says it "closes itself after the tenth record".

Criteria also do not always name the file. Criterion 2 of the Q-490 brief ("Fix. Hard-tier decisions must not depend on the taint check") gives no path, and criterion 3 says only "the rest of the hook". If the one refused path is named only in a brief's goal, every listed path reads free and the watch fires wrongly.

**Recommendation:** Take paths from the goal and the criteria together. Add: "Settle a `cannot tell` from the finished branch's changed paths (`git diff --name-only`) once it is ready or merged; if the brief is dropped, leave it out and say so."
**Legibility-target:** the step 3 agent at the tenth record.

#### 5. The Q-446 hand-off covers only one of its two endings and leaves the new bar to a step 3 agent

**Severity:** Minor
**Location:** doc `:400`, against `docs/working/watching.md:283-284`
**Move:** 3
**Confidence:** High on the gap, Medium on impact

Evidence:
```
doc:400          When Q-446 closes without firing, nothing counts merge entries by number any more: the step 3 that closes it adds such a condition here, or a dated line saying why none is needed.
watching.md:283  When it fires: file one `you: judgment` entry ... and close this watch.
```
Q-446 also closes when it **fires**. If the owner then says no a third time, nothing counts merge entries, and the draft is silent. In the other case, a cycle agent must invent a threshold in the middle of step 3. Every other bar here was back-tested, and the opening line says "one of the four conditions".

**Recommendation:** Write "When Q-446 closes, either way". Either give the condition now (for example Q-446's own bar, over 11 a week in 3 of the next 4 digests) or have that step file a small roadmap item to set it.
**Legibility-target:** the step 3 agent that closes Q-446.

#### 6. Condition 1 drops two clauses from Q-381 that settled real ambiguities

**Severity:** Minor
**Location:** doc `:395`, `:399`, against `docs/working/watching.md:356`, `:360`
**Move:** 3
**Confidence:** High

Evidence:
```
watching.md:356  Nor is a remark about one named entry (its length, its wording) that does not also speak of asks or merge entries in general.
doc:395          nor is a remark about one named entry.
watching.md:360  ... together with the days after it up to the sentence's date, and the item quotes the owner's sentence.
doc:399          (for condition 1, the latest digest's window and the days since)
```
Take the sentence "Q-512 is too long, and there are too many of these". It counts under Q-381. Under the draft, one agent excludes it because it names an entry, and another counts it. "The days since" also has no end date. The doc's section 8 explains its other changes but not these, so they look accidental.

**Recommendation:** Restore both clauses.
**Legibility-target:** the step 3 agent weighing an owner's note.

#### 7. Conditions 3 and 4 swap meanings between Q-381 and its replacement

**Severity:** Minor
**Location:** doc `:397-398`, against doc `:171-174` and `docs/working/watching.md:358-359`
**Move:** 2 (naming)
**Confidence:** High

Precedent: condition 3 = blocking entries left open, condition 4 = choices outnumber merges, used in `docs/working/watching.md:358-359`

Evidence:
```
watching.md:358  Condition 3, blocking entries left open
watching.md:359  Condition 4, choices outnumber merges
doc:397          Condition 3, decisions outnumber merges
doc:398          Condition 4, entries left open while cycles ran
```
The new watch tells its reader to read the doc's sections 3 and 8. There, "condition 3" (`:174`) and "the old condition 4" (`:308`) use Q-381's numbers. A reader who follows the link can attach the misfire story to the wrong condition.

**Recommendation:** Swap the two drafted conditions so the numbers keep their meaning. Update "conditions 2 to 4", the IDs "counted in condition 4", and the order of the back-test table.
**Legibility-target:** anyone comparing readings across the two watches.

#### 8. The fallback for decision 040's trigger sits where the agent it instructs will not look

**Severity:** Minor
**Location:** doc `:404`
**Move:** 3
**Confidence:** Medium

Evidence:
```
doc:404  If a later step 2 finds no such watch in `docs/working/watching.md`, it files the watch then and reads the trigger literally until it has.
```
This instruction is in none of the paste-ready texts, and it is not among the "Three things to file" (`:382`). Step 2 reads the digest's trigger text, not this doc, so it would not find the rule. "No such watch" is also unclear once the watch has fired: it is then under `## Closed`, and its Interim passes to the roadmap item.

**Recommendation:** Say "no such watch, open or closed". Add one clause for the roadmap Done line of this rerun, which the landing iteration writes anyway: "decision 040's trigger reads as answered by this doc and watch Q-NNN; if that watch was never filed, file it from the doc's last section."
**Legibility-target:** the step 2 agent in a later cycle.

## What Looks Good

- **The new watch files cleanly.** I put it into a scratch copy of `watching.md` with a test ID and ran `questions.sh index` and `check`. Both passed.
- **The `floor` snippet runs as written in `bash`.** It printed free for `hooks/live-verify-gate.sh` and `refused: instr` for the dev-cycle `SKILL.md`. It read `workflows/pr-prep.md` as free, so the by-eye check against the never line is needed, and the draft says so.
- **The counter's row names** (`merge`, `re-dispatch`, `real choice`) match the draft. My run for the window gave 26, 8 and 5, as the doc says.
- **The first reading is well defined:** only digests later than 2026-12-21, oldest first, with a retry on a failed command. This matches Q-381.
- **The roadmap notes fit the lists they join.** Both Ideas exist under those titles. Next holds two items, so the move stays under its limit of five.
- **Q-413 and Q-446 are otherwise left alone,** as they should be.

**Acceptance criteria of the brief**

| Criterion | Result |
|---|---|
| 1 to 5 | Met |
| 6 (replacement watch, how 040 reads afterwards) | Met in substance; findings 5, 6 and 8 are the loose ends |
| 7 (commands, judgment labelled) | No unmet case found; I did not trace every number |
| 8 (doc change) | "For the dev cycle" section present; I did not read the review records |
| Status line | The brief still reads `Status: open`; it must change to done in the merging change |

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---|---|---|---|
| 1 | One brief, two follow-ups in Q-482; closing unclear | Inconsistent | doc `:409-411` | High |
| 2 | By-choice brief with a plain record label is uncounted | Inconsistent | doc `:409` | High |
| 3 | "Names" is too wide; the window's first record is unstated | Inconsistent | doc `:409`, `:412` | Medium |
| 4 | "Cannot tell" cannot be settled; goal-only paths missed | Minor | doc `:409`, `:411` | Medium |
| 5 | Q-446 hand-off covers one ending, sets no bar | Minor | doc `:400` | High on the gap, Medium on impact |
| 6 | Condition 1 lost two clarifying clauses | Minor | doc `:395`, `:399` | High |
| 7 | Conditions 3 and 4 swap meaning | Minor | doc `:397-398` | High |
| 8 | 040 fallback is not in any pasted text | Minor | doc `:404` | Medium |

## Overall Assessment

The replacement for Q-381 follows the existing watch conventions closely and needs only small wording repairs. The weak part is the Q-482 amendment. It was written as an addition, but it overlaps two existing lines and does not say which one wins. All eight findings can be fixed in the drafted text, without new counts or a change to the decision. Fix 1 to 3 before the text is pasted.

## Goal-Alignment Note

- **Success criterion restated:** a critique in the skill's format, returned whole, that helps make this a trustworthy research doc that can land on main.
- **Answered:** conditions two agents would read differently (1, 3, 4, 6, 7); contradictions with the entries the drafts join, Q-482's window, fires-on and closing lines included (1 to 5); acceptance criteria (table above).
- **Out of scope:** the counts and tables (covered by the fact-check), the choice of [0] over [16], and the review records under `docs/reviews/`, which I did not read.
- **Escalate:** nothing for the owner. I changed nothing in the repo; scratch files are in `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-asks-rerun-2026-12/api2/`, and no process is left running.
