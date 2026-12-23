Commit: cbab1902

# API Consistency Review: feat/merge-entry-open-points

**Scope:** `git diff main...HEAD`, mainly `skills/dev-cycle/SKILL.md` (Rules and steps 7-10 read in full), `docs/audiences/owner.md`, and the questions grammar in `global-instructions/CLAUDE.md`
**Date:** 2026-12-22
**Based on:** the Stage 1 fact-check summary in shared-p1.md (28 claims). The five "mostly accurate" ones are not repeated here.

**Result:** nothing Breaking. 5 Inconsistent, 6 Minor, 2 Informational. Findings 1-3 are the ones to fix before the merge. Most fixes shorten the text.

### Baseline Conventions

- **Entry order** (Rules, "One decision per entry"): question, `**If you say no:**`, lines needed to decide, table, grammar's closing lines, then verbatim text.
- **Quotes:** loop text and quoted owner words go in table cells or on `> ` lines, never at column 0.
- **Options:** `--check-answer` maps [1], [2], [3] to keep, drop, done. On a merge entry, `done` re-dispatches. A [4] reads `unrecognized` and also re-dispatches.
- **What settles a call:** the Rules list three sources: a questions answer line, an answers file, or a `docs/decisions/` record. Step 7 refers to them as "an owner answer the Rules name".
- **Placeholders:** TIP is the full branch tip. WT is the cycle's worktree. WHAT, WHY and REASON are local slots.
- **Main:** commands write `refs/heads/main`, prose says "the default branch".

### Name-Pattern Audit

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `**Open points:** WHAT` | entry line | `**If you say no:** WHAT`, `**How it was reviewed:** WHAT` | `skills/dev-cycle/SKILL.md:115`, `:956` | Consistent |
| `You are asked because REASON` | entry clause | `**Why it's yours:**`, `> Reason: REASON` | `global-instructions/CLAUDE.md:247`; `skills/dev-cycle/SKILL.md`, step 7's blocked/stopped paragraph | Consistent; the replacement is stated |
| STAMP | placeholder | TIP, MAIN, BASE; rubric.md's "`Commit:` stamp" | `skills/dev-cycle/SKILL.md`, `skills/code-review/references/rubric.md:19` | Consistent |
| `not checked: WHY` | value form | `not checked: why` | step 9's record template | Consistent |
| `settled by you: POINT (Q-NNN [N], PATH:LINE)` | value form | "quoting it with its PATH:LINE" | Rules `:130-134`, step 7 `:945-946` | Narrower than its precedent (finding 4) |
| `none that the record shows` | value form | "none open" (`clean` line) | `skills/dev-cycle/SKILL.md:958` | Consistent, and rightly weaker than clearance |
| "starts no new pass" | term | "dispatch", "loop run" | `skills/dev-cycle/SKILL.md`, steps 7 and 10 | Inconsistent (finding 6) |

### Findings

#### 1. A bare [3] on a "none" entry still reaches the loop with nothing

**Severity:** Inconsistent
**Location:** `skills/dev-cycle/SKILL.md:1490-1493` (against step 7's merge-entry answer bullet, and `:1007`)
**Move:** Trace the consumer contract; asymmetry
**Confidence:** High
**Legibility-target:** for-author

Evidence:
> included, whose answer carries a note for the loop or that offered [4], or that is [3] on an entry whose [3] row says
> what a bare [3] asks for, given as "Q-NNN (...

Step 7: "`done` re-dispatches it, naming the ID". Line 1007: "When a point names [3], the [3] row says what a bare [3] asks for".

The [3] row carries that text only when a point names [3]. If the entry says "none that the record shows" and the owner answers a bare `[3]`, step 10's condition is false. The re-dispatched loop is then not given the ID, although step 7 says it is. The branch rewrites this clause to close exactly that hole and leaves this case open. The "that" also switches referent from answer to entry to answer.

**Recommendation:** Make the condition the option alone: "whose answer carries a note for the loop or is a merge entry's [3], or that offered [4]". It is shorter and matches step 7. When no point names [3], have the row say that the owner should add a note. Update the pinned phrase in the bats file (`:535`).

#### 2. The line is told to quote, at column 0, text the Rules ban there

**Severity:** Inconsistent
**Location:** `skills/dev-cycle/SKILL.md:992`, `:997`, `:1012-1013`
**Move:** Baseline conventions
**Confidence:** High on the owner's words, Medium on the loop's
**Legibility-target:** for-author

Evidence:
> that the marker ("the loop says ..."), a red or amber rubric row closed without a fix
> removal ([2]); an earlier approval that only foresaw it is quoted here and settles nothing;

The Rules (`:145-148`):
> Loop text and quoted owner words sit in table cells or on `> ` lines, never at column 0

`**Open points:**` is a single column-0 line. "Is quoted here" therefore contradicts the Rules outright, and "the loop says ..." invites a verbatim quote. Step 7 allows attributed paraphrase in the entry's own lines, and the design doc's Q-462 example paraphrases the approval.

**Recommendation:** Change "is quoted here" to "is named here by its Q-ID", and add "in the cycle's own words, never a quote" once, beside "in plain words".

#### 3. Reading the rubric at TIP is required, but no command is named for it

**Severity:** Inconsistent
**Location:** `skills/dev-cycle/SKILL.md:986`, `:992-993`
**Move:** Trace the consumer contract (can the cycle do it with what it has?)
**Confidence:** Medium-High
**Legibility-target:** for-author

Evidence:
> STAMP being the `Commit:` line of the newest rubric a `rubric` line names, hex only and an
> ancestor of TIP.

The Rules: "Run only commands this skill names".

The gate's `rubric` lines print neither the `Commit:` line nor rows closed as `Acknowledged`, `Deferred` and so on; a `clean` line gives only counts. The rubric exists on the loop's branch, not in WT, so the `--check-path` route skips it. Until now merge entries needed only the gate's lines. A cycle following the text must improvise a command, or wrongly report "not checked".

**Recommendation:** Name it once: "read with `git -C WT show TIP:PATH`, PATH as the `rubric` line prints it (`?`: not checked)". Also say which rubric counts when lines name several with different slugs, since "newest" is undefined for two of the same date.

#### 4. The settled rule restates the Rules' test more narrowly, and overlaps the removal point

**Severity:** Inconsistent
**Location:** `skills/dev-cycle/SKILL.md:996-997`, `:1001-1003`
**Move:** Asymmetry; duplicated rule (S3)
**Confidence:** Medium-High
**Legibility-target:** for-author

Evidence:
> - the unit removes or loosens a check, a refusal or a review, and no owner answer asks for that
>   removal ([2]);

> One that an owner answer on the default branch settles, never one only the marker or the branch calls
> settled, reads "settled by you: POINT (Q-NNN [N], PATH:LINE)"

- **Narrower:** the Rules also accept a `docs/decisions/` record naming the owner's call. The form `(Q-NNN [N], PATH:LINE)` cannot cite one.
- **Two outputs for one case:** when the owner asked for a removal, the point does not hold, so the line reads "none that the record shows". The general rule would instead give "none open; settled by you: ...". The second is more useful to the owner.

**Recommendation:** Drop "and no owner answer asks for that removal" and let the general rule cover it. Write that rule as "One that an owner answer the Rules name settles reads "settled by you: POINT (WHERE)", WHERE its Q-ID and option, if any, and PATH:LINE". The "never one only the marker..." clause can then go, because the Rules already say it.

#### 5. The empty-marker sentence conflicts with the exact "none" form

**Severity:** Inconsistent
**Location:** `skills/dev-cycle/SKILL.md:994-995`, `:1004-1005`
**Move:** Nullability contract
**Confidence:** High
**Legibility-target:** for-author

Evidence:
> An empty marker body
> adds "the loop named no departure or limit";

> With no point, none "not checked" and none settled,
> WHAT is "none that the record shows";

With no points and an empty marker, WHAT must be exactly "none that the record shows" and must also gain a clause. Two cycles would write two different lines. The loop prompt also asks for a ready body only for a tentative pick's question, so an empty body is normal and says little.

**Recommendation:** Delete the sentence, which is shorter. If it stays, give the combined form: "none that the record shows; the loop named no departure or limit".

#### 6. The last-dispatch clause covers [3] but not [4], and says "pass"

**Severity:** Minor
**Location:** `skills/dev-cycle/SKILL.md:1008-1009`
**Move:** Asymmetry; naming
**Confidence:** High
**Legibility-target:** for-author

Precedent: "dispatch", and the cap as "DISPATCHED 4 (the cap, D1) or more", used in `skills/dev-cycle/SKILL.md` steps 7 and 10

Evidence:
> when the brief has used its last dispatch, the line says that [3]
> starts no new pass.

A [4] also works by re-dispatch, so at the cap it starts nothing either. "Pass" means a review pass elsewhere, including in this same paragraph.

**Recommendation:** "at DISPATCHED 4 (the cap) the line says that [3] and [4] start no new loop run".

#### 7. "The record's `8.` line" points at the wrong record

**Severity:** Minor
**Location:** `skills/dev-cycle/SKILL.md:1013-1014`
**Move:** Naming against the grain
**Confidence:** Medium
**Legibility-target:** for-author

Precedent: "the record" meaning the current iteration's record, used in `skills/dev-cycle/SKILL.md` steps 7-10

Evidence:
> the brief's stated reason ("its brief says ..."); the reason in the record's `8.` line
> ("the cycle record says ...");

The `(review: REASON)` text is on the `8.` line of the iteration that wrote the brief, normally an earlier one. A cycle that looks in its own record finds nothing and falls through to "without giving a reason", which would be false.

**Recommendation:** "the reason on the `8.` line of the iteration that wrote the brief".

#### 8. A docs-only branch gets two adjacent lines that disagree

**Severity:** Minor
**Location:** `skills/dev-cycle/SKILL.md:988-989` against `:970-971`
**Move:** Trace the consumer contract
**Confidence:** Medium
**Legibility-target:** for-orchestrator-synthesis

Evidence:
> The docs-only `none` is this point, as "no review record,
>   docs only";

> `none`: "docs only: no rubric expected"

One line says no rubric is expected. The other lists its absence as an open point with [3]. The gate's own words are "so no rubric is needed". Such an entry can never read "none that the record shows", which also feeds the falsifier's "8 of the first 10 lines say the same thing". The design doc drafted it this way, so it may be deliberate.

**Recommendation:** Either drop the sentence and leave the fact to `How it was reviewed`, or keep it and word it as "no review pass read it (docs only, so none was required)".

#### 9. The command's output can be far larger than a tool call shows

**Severity:** Minor
**Location:** `skills/dev-cycle/SKILL.md:983-985`
**Move:** Trace the consumer contract
**Confidence:** Medium
**Legibility-target:** for-author

Evidence:
> every hash followed by a
>   `diff --git` line (under a merge, a file resolved by hand) in the output of

`-p` prints whole patches. Over up to 60 recent build-loop merges with a usable stamp, I measured the output size: the largest were 98,678, 29,511 and 29,054 bytes. If a reader sees only part of it, commits go missing without a failed git call, so "not checked" does not trigger.

`-p` cannot simply be replaced by `--stat`. In a scratch repo, a modify/delete conflict kept by hand printed a `diff --git` line under `-p` and nothing under `--stat`.

**Recommendation:** Add "sent to a file in the orchestrator's directory, then its hash, `diff --git` and `changed` lines read". Avoid a bare pipe, which hides git's exit code.

#### 10. "Is not one" has no clear antecedent

**Severity:** Minor
**Location:** `skills/dev-cycle/SKILL.md:929-932`
**Move:** Naming and clarity
**Confidence:** Medium
**Legibility-target:** for-author

Evidence:
> a note on each path
>   that is an instruction or prompt file, a dot path or gate code, which self-merge's floor
>   would have refused (rows 680, 683; an enforcement file outside gate code is not one unless a
>   gate line says so)

"One" could mean a noted path, a floor path or gate code. An enforcement file that is also a dot path is on the floor, yet the clause reads as excluding it.

**Recommendation:** "(rows 680, 683; being an enforcement file alone does not put a path on the floor)". The bats case pins the present words.

#### 11. "The weightiest first" gives no test

**Severity:** Minor
**Location:** `skills/dev-cycle/SKILL.md:978`
**Move:** Trace the consumer contract
**Confidence:** Low
**Legibility-target:** for-author

Evidence:
> WHAT names each point below that holds for TIP, the weightiest first, in plain
> words

The bullets are not in weight order: the design doc's Q-462 example puts the removal, fifth in the list, ahead of the unread lines, second. Order is therefore left to taste. That does no harm to scripts, since none reads the line.

**Recommendation:** Accept it, or use list order after moving the removal and revert points to the top.

#### 12. The five status words restate rubric.md

**Severity:** Informational
**Location:** `skills/dev-cycle/SKILL.md:992-993`
**Move:** One source of truth (S3)
**Confidence:** Medium
**Legibility-target:** for-author

Evidence:
> a red or amber rubric row closed without a fix
>   (`Acknowledged`, `Deferred`, `Won't-Fix`, `Waived`, `Split`)

`skills/code-review/references/rubric.md:230-235` owns this vocabulary, and also has `Carried` and `Accepted-immutable`. Leaving those two out is right: `Carried` moves to the newer rubric, and `Accepted-immutable` covers text no commit can edit. A new status word would be missed here, though.

**Recommendation:** "closed without a fix" carries the rule alone. Cutting the parenthesis saves most of a line; the bats case pins it.

#### 13. The owner profile's own upkeep fields were not touched

**Severity:** Informational
**Location:** `docs/audiences/owner.md:3-8`, `:137-139`
**Move:** Documentation drift
**Confidence:** Medium
**Legibility-target:** for-author

Evidence:
> **Refresh this profile when** the questions grammar or the dev cycle's message rules change;

This branch meets that trigger and edits the ratified success test, but the `**Changes:**` field gets no entry. There is precedent for skipping it: 810ed35f edited the profile on 2026-11-20 and `**Changes:**` lists only 2026-11-18. The edited success-test line was also not re-wrapped.

**Recommendation:** Add a short dated `**Changes:**` note and re-wrap the line.

### What Looks Good

- **Placement is consistent.** The line directly after `**If you say no:**` fits the Rules' one-screen order, the replacement of `Why it's yours` is explicit, and owner.md points to the skill without restating the rule.
- **Option references are otherwise right.** [2] on a removal means drop, [3] means re-dispatch, and [4] is named only when offered. No verdict or heading changes, so `--approved` and `--check-answer` are unaffected.
- **"Not checked: WHY" fails loudly**, matching H2 and the skill's existing use of the phrase.
- **REASON is an ordered first-match list with a default**, so it always yields one answer.
- **Terms match.** TIP, WT and `refs/heads/main` are used as elsewhere, and the `log.showSignature=false` pin follows the Rules.
- **The final-message clause** fits the existing parenthesis without adding a stop.

### Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---|---|---|---|
| 1 | Bare [3] on a "none" entry gives the loop no ID | Inconsistent | `skills/dev-cycle/SKILL.md:1490` | High |
| 2 | Quoted owner and loop words at column 0 | Inconsistent | `skills/dev-cycle/SKILL.md:997` | High / Medium |
| 3 | No command named for reading the rubric at TIP | Inconsistent | `skills/dev-cycle/SKILL.md:986` | Medium-High |
| 4 | Settled rule narrower than the Rules; overlaps the removal point | Inconsistent | `skills/dev-cycle/SKILL.md:996`, `:1001` | Medium-High |
| 5 | Empty-marker clause conflicts with the "none" form | Inconsistent | `skills/dev-cycle/SKILL.md:994` | High |
| 6 | Last-dispatch clause omits [4], says "pass" | Minor | `skills/dev-cycle/SKILL.md:1008` | High |
| 7 | "The record's `8.` line" is an earlier record | Minor | `skills/dev-cycle/SKILL.md:1013` | Medium |
| 8 | Docs-only: "no rubric expected" beside an open point | Minor | `skills/dev-cycle/SKILL.md:988` | Medium |
| 9 | Output up to 98,678 bytes; a partial read loses commits | Minor | `skills/dev-cycle/SKILL.md:983` | Medium |
| 10 | "Is not one" is ambiguous | Minor | `skills/dev-cycle/SKILL.md:931` | Medium |
| 11 | "Weightiest first" has no test | Minor | `skills/dev-cycle/SKILL.md:978` | Low |
| 12 | Status words restated | Informational | `skills/dev-cycle/SKILL.md:993` | Medium |
| 13 | owner.md `Changes:` not updated | Informational | `docs/audiences/owner.md:6` | Medium |

### Overall Assessment

The new line fits the entry contract, breaks no script or existing consumer, and uses the skill's vocabulary well. The problems are at the joins with rules already in the skill: step 7's "naming the ID", the column-0 quoting ban, the Rules' definition of a settling answer, and the "only commands this skill names" rule. All can be fixed in place, and findings 1, 4, 5 and 12 make the text shorter. Several fixes touch phrases pinned in `test/scripts/build-loop-orchestrator.bats`, so text and test must change together.

## Goal-Alignment Note

- **Success criterion:** "a critique structured per the api-consistency-reviewer skill, returned as the final message."
- **Answered:**
  - Contradiction or duplication with other rules: findings 1, 2, 4, 8, 12. No contradiction found with the global instructions' questions section or with owner.md's content.
  - Terms: findings 6, 7; the rest are consistent.
  - Whether a cycle can carry out each instruction: findings 3, 7, 9.
  - Option meanings: findings 1, 6; the rest are correct.
  - One unambiguous line: findings 4, 5, 11.
- **Out of scope:** the research doc's figures (fact-check claims 8, 9, 11, 15), the F21 row's accuracy, and test quality beyond the pinned phrases. I did not run the bats suite. The hard-coded `refs/heads/main` matches the skill's other commands, so I filed no finding on it.
- **Escalate:** finding 8, to the orchestrator: is a docs-only branch meant always to show an open point?
- **Decisions:** I rated finding 1 Inconsistent, not Breaking, because the old text already had the gap and the branch only narrows it. During the review the checkout showed an uncommitted edit to `docs/working/research-2026-12-22-merge-entry-open-points.md` and an untracked fact-check report. Neither is mine, and this review covers the committed text. I stopped the one probe that hung, by its task ID.
