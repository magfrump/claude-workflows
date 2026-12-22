Commit: a4b6d300

# API Consistency Review: research/single-live-option-entries

**Scope:** `git diff 48f27327...HEAD` at a4b6d300, one file: `docs/working/research-2026-12-22-single-live-option-entries.md` ("the doc")
**Date:** 2026-12-21
**Based on:** fact-check summary fcsum1.md (its rows are cited only where they have a further consequence)
**Contract reviewed:** the merge-entry grammar. Agents write it from `skills/dev-cycle/SKILL.md` ("SKILL"); the owner reads it.

No finding is Breaking: nothing in `skills/` or `scripts/` changes here. Findings 1-6 are defects in the drafted text or its worked examples. Fix them in the doc before the follow-up unit copies the text.

## Baseline Conventions

- **Line form.** Entry lines the cycle adds are `**Label:** WHAT`, and WHAT is defined in prose (`**If you say no:**` SKILL:115, `**What an attacker would want here:**` SKILL:929, `**How it was reviewed:**` SKILL:952). The global grammar's own lines are bullets, `- **Why it's yours:**` (global-instructions/CLAUDE.md:247).
- **Paragraph form.** A rule paragraph opens with the label in bold ("**How it was reviewed.** Every merge entry, …", SKILL:951) and is pinned phrase by phrase at `test/scripts/build-loop-orchestrator.bats:1583-1597`.
- **Sourcing.** `How it was reviewed` is built from "the gate's `rubric` lines in plain words and nothing else" (SKILL:952-953). It separates loop faults from environment faults ("this time", SKILL:958-959).
- **Order.** Question, `If you say no`, the lines needed to decide, the table, the closing lines, then verbatim text (SKILL:141-144).
- **Options.** [1] merge, [2] drop, [3] changes needed. [4] appears only when a loop's pick "needs the owner by the Rules' test" (SKILL:945).
- **Portability.** The skill serves every repo that installs it. Its settings template reads `Build-loop policy: review` (SKILL:164).

## Name-Pattern Audit

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `**Your call:**` | entry line | `**If you say no:**`, `**How it was reviewed:**`, `**Why it's yours:**` | SKILL:115, 951; global-instructions/CLAUDE.md:247 | Form is consistent. The word is not: "owner call" already means "a decision the owner must make" (finding 1) |
| "none that the record shows; you are asked because REASON" | value form | "no review record is committed that the gate could read" | SKILL:961-963 | Consistent in reporting only what was read; clashes with its label (finding 1) |
| "not checked: WHY" | value form | `not checked: why` | SKILL:682, 1230, 1314 | Consistent |
| "the brief chose review: WHY" | reason form | `review by choice: REASON`, `(review: REASON)` | SKILL:1112, 1126-1129 | Close to a counted phrase but not equal to it; acceptable. Its coverage is wrong (finding 2) |

## Findings

#### 1. "Your call: none" reads as the clearance that C3 forbids

**Severity:** Inconsistent
**Location:** doc:199, 217, 238
**Move:** 2 (naming), 8 (the empty value)
**Confidence:** High on the collision, Medium on how the owner would read it
**Legibility-target:** for-author

Precedent: "owner call" = a decision the owner must make, used in skills/dev-cycle/SKILL.md:813, 826, 1075, 1138, 1466

Evidence:
- doc:238: "**Your call:** none that the record shows; you are asked because …"
- doc:139 (C3): "the drafted text has no form that says "nothing to decide" or "safe""
- SKILL:1075: "An owner call holds an item only when a questions-file entry asks it"

The label and value together say "you have no call here", which is "nothing to decide" in other words. The ban at doc:222 covers the two literal phrases, but the default form carries the same meaning. What the line really lists is what the doc itself calls "open points" (doc:38, 86). In the Match table, C3 is the reason candidate 1 fails ("⚠ reads as clearance") while candidate 6 gets a ✓, so the pick's main advantage over candidate 1 depends on this wording.

**Recommendation:** Name the line for its content, for example `**Open points:** none that the record shows; …`, or "**Reasons to pick something other than [1]:**". Then re-score C3 for candidate 6 against the final wording.

#### 2. REASON gives a false statement in any repo whose policy is `review`

**Severity:** Inconsistent
**Location:** doc:217-222
**Move:** 3 (consumer contract), 8
**Confidence:** High
**Legibility-target:** for-author

Evidence:
- Draft: "When no rule holds a path and the brief gives no such sentence, REASON is "the brief chose review: WHY; no gate rule holds these paths"."
- SKILL:1096-1100: "`Policy: self-merge` only when `--settings` prints `policy self-merge set` … else `Policy: review`"
- SKILL:1111: only "A review brief the policy rules above would let self-merge" carries the `review by choice:` sentence.

With `Build-loop policy: review`, or with the policy unset (which defaults to review), every brief is a review brief with no by-choice sentence. Every entry with no open point would then say the brief chose review, when the repo's setting did. This repo is set to `self-merge` (`docs/dev-cycle.md:7`), so the 26-entry sample could not show it.

**Recommendation:** Add a REASON case ahead of the by-choice one: "this repo's `Build-loop policy:` is review (or unset)", read from `--settings`. Add it to the planned bats pin.

#### 3. Two of the three worked examples do not follow the drafted bullets

**Severity:** Inconsistent
**Location:** doc:240-245 (Q-488), 247-252 (Q-462), 208-209
**Move:** 7 (rule and example disagree)
**Confidence:** High for Q-488, Medium-High for Q-462
**Legibility-target:** for-author

The bullet reads: "the marker names a pick, a departure from the brief, or a defect or residual it leaves ([4], else [3])".

- **Q-488**, "One point holds." Its marker (commit 8386920a) also says: "After this merges, each such loop's next pass reviews the whole branch and misses the old file's "short-circuit used" marker." The entry's own [1] row prices this: "open loops may skip reviewers once (A20)". That is a residual the merge leaves, and the example omits it.
- **Q-462**, "Two points held." Its marker (2461f5f8) says "9 ambers, all fixed but one", the wrong claim in commit 7bdc445a's message. That is a named, unfixed defect.

This goes beyond fact-check claim 25 (what Q-462's entry says of 43d30b21) and claim 15 (Q-465 only). The same gap now shows in three entries, so the "Open points found" column (doc:43-65) and "none 7 times … 19 times" (doc:179) rest on a narrower "pick" test than the drafted text. For Q-488, the owner would have been told of one point when the record held two.

**Recommendation:** Either narrow the bullet (for example "a defect or residual that takes effect on merge, not one confined to a commit message or a record") or apply it as written. Then redo the pick column and all three examples with the final wording.

#### 4. "pick" presents as the owner's call what step 7 says is not

**Severity:** Inconsistent
**Location:** doc:208-209
**Move:** 3
**Confidence:** High
**Legibility-target:** for-author

Evidence:
- SKILL:940-946: a tentative pick is "a default, never its own entry (Q-391)". The entry names it "in [1]'s cell and, **if it needs the owner by the Rules' test**, offers … **[4] merge with ALT**".
- The draft has no such condition: "the marker names a pick … ([4], else [3])".

A pick the Rules say does not need the owner would still be headed "Your call" and pointed at [3]. The owner profile lists "a stop that didn't need them" as a pain trigger (`docs/audiences/owner.md:121`). One entry would then carry two different tests for the same pick.

**Recommendation:** Reuse the existing test: name a pick as a point only when step 7 offers [4] for it. Otherwise leave it in [1]'s cell. Keep departures, defects and residuals as a separate bullet with [3].

#### 5. An entry that has an open point loses its "why me"

**Severity:** Inconsistent
**Location:** doc:11, 188, 198-201, 217-218, 245
**Move:** 7
**Confidence:** High
**Legibility-target:** for-author

The line replaces `Why it's yours` on every merge entry, but REASON is written only "When no point holds". So 19 of the 26 entries would drop the line that says why they reach the owner. Q-488's real line was "a skill prompt file, and a fix that only your review checks"; the example keeps only the second half. The profile says the owner asks "Is this mine to decide?" first, and it has the task "Why is this call yours, and not the agent's?" (owner.md, Task templates). Step 7's per-path note (SKILL:926-928) covers this in part, in a different place. doc:188 justifies the replacement as "two lines answering "why me"", but in the points form the new line does not answer that.

**Recommendation:** Always end the line with a short REASON clause, or keep `Why it's yours` when points hold.

#### 6. REASON needs a floor verdict that no permitted command prints

**Severity:** Inconsistent
**Location:** doc:12, 217-222, 323
**Move:** 4 (error and evidence consistency)
**Confidence:** High
**Legibility-target:** for-author

Evidence:
- `scripts/build-loop.sh`, the `check_line` header: `--check` applies the floor (the S rules) only to "a brief --status reads as self-merge". For a review brief, `--check` therefore prints plain `path` lines and no floor reason.
- SKILL:62 forbids "a `source`" of the scripts, and SKILL:27 limits the cycle to commands the skill names. The doc's own check (command D) sources the lib and calls `floor`, so a cycle may not run it.

So "The new line has to quote the rule that holds the branch, which would have shown this" (doc:12) overclaims. Q-491 did name a rule ("Paths self-merge's floor refuses … (an enforcement file)") and was still wrong. The draft asks the same model for the same judgment. Together with fact-check claim 23 (the floor does refuse Q-491's branch-named review files), the slip can go wrong both ways. Constraint S4 (put mechanical steps in scripts) points the same way.

**Recommendation:** State in the draft that REASON is the cycle's own reading, and soften doc:12. Also name the real fix in "For the dev cycle": the roadmap Idea "Flag a review brief that nothing forces to review" (`docs/roadmap.md:131`), a check that runs the floor over a review brief's paths. The doc does not mention it, although it covers the same defect.

#### 7. `unread` is sent to [3], but step 7 may class it as the environment's fault

**Severity:** Minor
**Location:** doc:90, 202-203, 215-216
**Move:** 4
**Confidence:** High
**Legibility-target:** for-author

The first bullet maps any `unread` line to [3]. The later clause says a point "that could not be read" is named "not checked: WHY". An `unread` line fits both. SKILL:916-917 and 958-959 treat an `unread` that names a failed read as the environment's ("this time"). Sending that to [3] spends a dispatch on something the loop cannot fix.

**Recommendation:** Say that an `unread` line naming a failed read is "not checked: WHY", and any other `unread` is [3].

#### 8. The same facts would appear twice

**Severity:** Minor
**Location:** doc:202-207
**Move:** 7
**Confidence:** Medium
**Legibility-target:** for-author

A `stale` line counts fix commits after the rubric's last change, and the next bullet lists code commits after its `Commit:` stamp. One late fix can trigger both. `open`, `stale`, `unread` and `none` are also already put into words by `How it was reviewed`. For Q-487, the `stale` lines belong to rubrics of earlier designs, yet the bullet would call each one an open point.

**Recommendation:** Add one clause: a commit named under one point is not named again, and a rubric point says only what is open and its option, leaving counts and paths to `How it was reviewed`.

#### 9. The step 10 clause drops the subject and works against the doc's own batch argument

**Severity:** Minor
**Location:** doc:229, 189
**Move:** 3
**Confidence:** Medium
**Legibility-target:** for-author

SKILL:1466 asks for "a plain line on what each asks". The draft makes that line, for merge entries, the `Your call` line. For a "none" entry the owner would read "none that the record shows; you are asked because …" with nothing saying what is being merged. It would also sit beside the batch offer (`Q-235..237: [1]`). doc:189 leaves the batch block unchanged because a block of "none" entries "would invite approving them unread", and this clause invites the same thing.

**Recommendation:** Word it as an addition: "(a merge entry's: what it merges, then its open points)".

#### 10. The change list misses text that describes the grammar, and the falsifier has no home

**Severity:** Minor
**Location:** doc:256-269, 281-285
**Move:** 3 (documentation drift)
**Confidence:** High
**Legibility-target:** for-orchestrator-synthesis

- `docs/audiences/owner.md:53-54` says which line the dev cycle adds to the grammar, and its refresh rule (line 19) fires when "the questions grammar or the dev cycle's message rules change". The list names only the success test.
- SKILL:141-143 (the "One screen" order) fixes what follows `If you say no`. The new line is compatible with it but unnamed there.
- The falsifier is to be read "at the first weekly digest with 10 or more merge entries answered", but nothing schedules that. This repo's home for a watched condition is `docs/working/watching.md` (SKILL:150-152), and "For the dev cycle" does not ask for a watch.

**Recommendation:** Add owner.md:53-54 to the list, and add a fourth "For the dev cycle" item: file a `trigger` watch with the falsifier when the unit merges.

#### 11. `show --shortstat` lacks the pin that the Rules give `log`

**Severity:** Informational
**Location:** doc:204-207
**Move:** 1
**Confidence:** Medium (from reading, not run)
**Legibility-target:** for-author

SKILL:95 pins `-c log.showSignature=false` "on a `log` whose output is read". Git's `show` honours the same setting, but the Rule names only `log`, so an agent following the draft literally may leave the pin off `show`.

**Recommendation:** Write "both with the Rules' `log.showSignature` pin".

## Design pass and acceptance criteria

| # | Criterion | Verdict |
|---|---|---|
| 1 | Motive first, list, counts, commands | Met. It states that "real alternative" is one reader's judgment and that the after-bound sample is 7 entries from one day |
| 2 | A test for "only [1] is live", where it is wrong, what a wrong label costs | Mostly met. The test is not applied as written (finding 3) and conflicts with step 7 on picks (finding 4). The wrong-cases and cost sections are good |
| 3 | Divergent design over six named options, constraints and gate | Met. All six are present (candidates 0-5), and the gate facts are checked. C3's ✓ for candidate 6 is not earned with the current label (finding 1) |
| 4 | Exact text, three real entries, scripts and tests, falsifier | Partly met. All parts exist, but two examples do not match the text (finding 3) and the change list has gaps (finding 10) |
| 5 | No question the record answers | Met. The reason for asking none is given (doc:183) |
| 6 | Doc with "For the dev cycle": unit, paths, policy | Met. `Policy: review` is right, since `skills/dev-cycle/` is gate code |

The brief also requires its status line to go from open to done in the merging change. The reviewed diff touches only the research doc, so that edit is still to come.

The choice of 6 over 0 and 7 holds: a line on every entry avoids an ambiguous absence, and one revert undoes it. The findings change the draft's wording, not the pick.

## What Looks Good

- The line's form, its place after `If you say no`, and the draft's position after "**How it was reviewed.**" match the neighbours.
- "not checked: WHY" reuses an existing phrase and keeps a failed read from looking like "none".
- The `:(top,exclude)docs/` boundary matches the gate's own "paths outside `docs/`".
- No script reads the line, so headings, `--check-answer` and `--approved` are unaffected. The global grammar stays as it is for other routes.
- The doc names the one existing bats pin its step 7 clause breaks. I found no pin on the step 10 phrase or on "One screen".

## Summary Table

| # | Finding | Severity | Location (doc line) | Confidence |
|---|---|---|---|---|
| 1 | "Your call: none" reads as clearance | Inconsistent | 199, 217, 238 | High / Medium |
| 2 | REASON is false under a `review` policy | Inconsistent | 217-222 | High |
| 3 | Q-488 and Q-462 examples omit a point | Inconsistent | 240-252 | High / Medium-High |
| 4 | "pick" ignores step 7's needs-the-owner test | Inconsistent | 208-209 | High |
| 5 | "Why me" is lost when a point holds | Inconsistent | 198-201, 217 | High |
| 6 | No permitted command gives the floor's reason | Inconsistent | 12, 217-222 | High |
| 7 | `unread` has two meanings | Minor | 202-203, 215-216 | High |
| 8 | Same facts named twice | Minor | 202-207 | Medium |
| 9 | Step 10 clause drops the subject | Minor | 229, 189 | Medium |
| 10 | Change list gaps; falsifier unscheduled | Minor | 256-285 | High |
| 11 | `show` lacks the signature pin | Informational | 204-207 | Medium |

## Overall Assessment

The research follows the repo's conventions in form and breaks nothing. The problems are in what the drafted line means. Its label contradicts its own "never reads as clearance" constraint, its reason is false in review-policy repos, and its pick rule and worked examples do not agree with step 7 or with the draft itself. All are fixable in place with wording changes and one more pass over the three examples and the "pick" column. Fix findings 1-6 before merging, because the follow-up unit is meant to copy this text.

## Goal-Alignment Note

- **Success criterion:** "an API-consistency review structured per the skill, each finding with severity, location, verbatim evidence, confidence and a specific recommendation."
- **Answered:** the drafted line against the existing entry lines, the options table, steps 7-10 and the Rules, the global grammar, owner.md and the test pins; the design-pass reasoning; all six acceptance criteria.
- **Out of scope:** re-checking the counts and table cells (fact-check's job); security and performance. I ran no gate modes and no tests: findings 2 and 6 come from reading the skill and `build-loop.sh`.
- **Escalate:** finding 2 affects other repos that use this skill, and this repo's own sample cannot show it.
- **Decisions I made:** I rated draft-text defects as Inconsistent rather than Breaking, because nothing live changes until the follow-up unit.
