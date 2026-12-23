# Code Fact-Check Report

**Commit:** 4547453a

**Repository:** /workspace/.worktrees/wt-2026-12-22-asks-rerun-2026-12 (HEAD 4547453a; data read at cd7435d0; main now 2468c24c)
**Scope:** `docs/working/research-2026-12-22-asks-rerun-2026-12.md` ("the doc"), whole file
**Checked:** 2026-12-22 (runs at 2026-12-23 01:11 to 01:17 UTC)
**Total claims checked:** 24
**Summary:** 22 verified, 1 mostly accurate, 0 stale, 1 incorrect, 0 unverifiable

The findings come first, as the brief asks, so claim numbers do not follow line order. I compared the claims with `docs/reviews/hallucination-patterns.md` (its first entries only) and found no match. I did not read this loop's own review records.

**Provenance for every `executed` claim.** The working directory was the checkout. Outputs are in `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-asks-rerun-2026-12/fc3-r1/` ("S/"):

| Command | Exit | Output |
|---|---|---|
| `python3 S/A.py` (appendix A, extracted verbatim), 01:11 UTC | 0 | S/A.out |
| `scripts/questions.sh counts --since D1 --until D2`, nine windows, 01:11 UTC | not recorded per window; every table printed | S/counts.out |
| `bash S/B.sh STEM TIP` (appendix B, verbatim), all 26 entries, 01:13 UTC | 0 for 24; 1 for Q-468 and Q-483 | S/B-all.out |

Other short commands are quoted where used. Their output was read in session and not saved to a file.

---

## Claim 1: "Other `refused: review` lines do not count, because a self-merge loop would have named those files correctly." (second watch, "The check"), and so an entry with nothing else refused is `nothing forced`

**Location:** `docs/working/research-2026-12-22-asks-rerun-2026-12.md:430`, `:432`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High on the mechanism; Medium on how often it will happen
**Verification mode:** static
**Scope:** Covers what the drafted check returns for an entry whose brief was self-merge and fell through to review, and for `docs/reviews/override-log.md`. Does not establish that such an entry has occurred: none of the 26 is one (Claim 2).

The watch never reads the brief's own `Policy:` line, but not every merge entry comes from a review brief. `skills/dev-cycle/SKILL.md:899-910` says of a ready self-merge brief:

> A refusal of the paths ("K of N changed paths refused", `deny` lines following) falls through to review: a merge entry as below

`docs/dev-cycle.md` (Policy bullet, about `:20-27`) adds a second cause. A self-merge lands "only when every changed path is listed in the brief's `Paths:` line or is one of the brief's own files", and "A self-merge refused for a path falls through to review".

So a self-merge brief can correctly produce a merge entry in two ways that the check reads as `nothing forced`:

- **A misnamed or shared review file.** Appendix B prints only `refused: review`, which the watch discards. The stated reason, that a self-merge loop would have named the file correctly, is false in exactly this case.
- **A changed path missing from `Paths:`.** Appendix B prints `free`, because it runs `floor` only and never reads `Paths:`.

The reason also fails for `docs/reviews/override-log.md`, a fixed shared name that no loop can rename. `ownfile` accepts a review only when it is added and named by the stem (`scripts/lib/dev-cycle-read.sh:1053`):

```
[[ "$3" == A && "$1" == docs/reviews/* && "$b" != */* && ( "$b" == "$2.md" || "$b" == *"-$2.md" ) ]]
```

A direct `floor` call printed `refused review docs/reviews/override-log.md`. The doc itself treats that file as a real refusal: "Q-469 also changes the shared override log, which stays refused" (`:221`).

**Consequence:** the watch fires on "the first `nothing forced`" and moves the Idea "Flag a review brief that nothing forces to review" to Now. A correct self-merge brief would trigger that, although candidate [16] only looks at review briefs and would not have flagged it.

**Suggested correction:**
- In "When it is read", or as the first test, add: "Only entries whose brief says `Policy: review` are checked. One whose brief says `Policy: self-merge` fell through at the gate, and its line says `forced`, naming the refused path."
- In "The check", add: "`refused: review docs/reviews/override-log.md` does count: it is a shared file that no loop can rename."

**Evidence:** `skills/dev-cycle/SKILL.md:899-910`, `docs/dev-cycle.md:20-27`, `scripts/lib/dev-cycle-read.sh:1049-1054`, `scripts/lib/dev-cycle-read.sh:1091-1108`

---

## Claim 2: "Each gets one dated line: its ID, `forced` with the path, `by choice` with the reason, `nothing forced`, or `cannot tell`" together with "A brief that watch Q-482 fires on is left to Q-482"

**Location:** `docs/working/research-2026-12-22-asks-rerun-2026-12.md:429-433`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the watch followed literally over the 26 entries, by one reader. Does not establish behavior for fallen-through self-merge briefs (Claim 1).

**What works.** None of the 26 is wrongly fired on as forced or unforced:

| Result | Entries |
|---|---|
| Skipped (`merge-gate-`) | the 8 gate entries |
| `forced` | Q-442 (its brief's criterion 2 edits another unit's rubric), Q-452, Q-460, Q-469, Q-470, Q-471, Q-473, Q-486, Q-488 |
| `nothing forced`, so it fires | Q-453, Q-490, Q-491 |
| No label defined (below) | Q-464, Q-465, Q-466, Q-467, Q-480 |
| `cannot tell` today | Q-468 (`check failed`); read as Q-480, as the appendix says |

Q-490's and Q-491's briefs contain "not held for review by choice" without the colon form, so the `review by choice:` test does not catch them. That is right.

**What is imprecise.** A brief that says `review by choice:` with an excluded reason (the Q-464 to Q-468 shape) has nothing forcing it and is not `by choice`. "Left to Q-482" is not one of the four labels. One agent would write `nothing forced` and fire the watch; another would write nothing, and the entry would be read again at every step 3. Section 7 (`:286`) says two follow-ups for one brief is what the design avoids. Q-482 can also close before this watch, since it is older and also covers ten records, and then nobody owns such a brief.

**Suggested correction:** add a fifth label: "`left to Q-482` when the brief says `review by choice:` with a reason the rule excludes; it does not fire this watch while Q-482 is open, and counts as `nothing forced` once Q-482 has closed."

**Evidence:** S/B-all.out, `docs/working/watching.md` (Q-482), first committed versions of the briefs (`git log --diff-filter=A`)

---

## Claim 3: Table 3.1 and its derived rates

**Location:** the doc `:67-77`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every count, the per-day and per-cycle-day rates, answers (23/22, 10/4, 6/2) and sittings (11 on 3 dates, 16 on 7); does not re-derive the November row at 16480344, which I matched to that doc's own table instead.

Today's counter gives 33 merges for 11-20 to 11-25. The doc's 32 is labelled as the November figure, so it stands.
**Evidence:** S/A.out, S/counts.out, `docs/working/research-2026-11-25-rerun-040-asks-research.md:85-89`

## Claim 4: Table 3.2, the days with no commit, gate against non-gate counts, and decision 040's trigger read by day

**Location:** the doc `:83-94`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all rows, 18 of 26 / 11 of 27 / 12 of 36, and 12, 13, 11 asks on 12-01 to 12-03; does not cover other readings of "cycle".
**Evidence:** S/A.out; command A's parser rerun per day

## Claim 5: Table 3.3 and its ratios (1.00, 0.84, 0.72, 0.65, 0.71)

**Location:** the doc `:100-110`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers landings, approved shares, the five approved landings at 19:51 on 12-21 and the five self-merges that day; does not establish cause.
**Evidence:** S/A.out; `git log --first-parent` at cd7435d0

## Claim 6: 22 of 26 entries landed; Q-462 dropped; Q-464, Q-468 and Q-483 refused for a conflict; Q-480, Q-487 and Q-479 follow them

**Location:** the doc `:111`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the outcome of each entry; does not cover what Q-479 will become.
**Evidence:** `docs/working/cycles/cycle-2026-12-14.md:805`, `docs/working/cycles/cycle-2026-12-15.md:19`, `:22`, `:97`, `:599`

## Claim 7: The wait table, and "archived as answered in under 12 hours" for the rest

**Location:** the doc `:117-124`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers commit author dates for every judgment entry of the window; does not establish when the owner actually answered.

I computed 111.2 h (Q-453) and 110.0 h (Q-454). The longest of the rest is 10.3 h (Q-480).
**Evidence:** `docs/working/questions.md`, `docs/working/questions-archive.md` (history at cd7435d0)

## Claim 8: The six counted entries; `Blocks:` lines at 6/20, 4/36, 13/27, 26/26; four of six hold other work

**Location:** the doc `:127-136`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the counts and the cited `8.` line; "holds other work" stays one reader's judgment, as the doc says.
**Evidence:** S/A.out, `docs/working/cycles/cycle-2026-12-21.md:218`, `docs/working/watching.md` (Q-381)

## Claim 9: The 3.5 table: 8 gate, 3 skill prompt, 4 `workflows/`, 2 another unit's record, 9 with no path rule

**Location:** the doc `:140-148`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `floor` plus the never line, with misnamed review files set aside as the doc states; does not say the nine would have merged unaided.
**Evidence:** S/B-all.out

## Claim 10: The briefs' quoted reasons, and none of the twelve meets the bound

**Location:** the doc `:150-161`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the briefs' first committed text against `skills/dev-cycle/SKILL.md:1114-1134`; the application of the rule is my reading, and it agrees with the doc's. Includes that Q-464, Q-466 and Q-468 overwrote shared fact-check reports.
**Evidence:** first committed versions of the briefs; S/B-all.out; `git diff` at 0525e2f6

## Claim 11: The timings around the bound, and "nine briefs, no slip"

**Location:** the doc `:160-163`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers 00:58 (bound), 12:57, 13:22 and 15:37, seven of nine filed before the bound, and the nine later briefs up to cd7435d0; does not cover briefs after it.

Eight of the nine are self-merge. Two of those are on the same kinds of file (`hooks/auto-approve-allowed-commands.sh`, `devcontainer-config/Dockerfile`). The ninth is `2026-12-22-override-log-silent-skips`.
**Evidence:** `git log --diff-filter=A` per brief; `docs/working/cycles/cycle-2026-12-15.md:635`; `docs/working/cycles/cycle-2026-12-22.md:118`

## Claim 12: 17, 37 and 9.3 with all nine as self-merges; table 3.6

**Location:** the doc `:165-176`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the arithmetic and each alternative reading; the ceiling caveat is the doc's own.
**Evidence:** S/A.out

## Claim 13: The section 4 table (39 judgment entries by kind)

**Location:** the doc `:182-191`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers totals, membership and the November columns; the sort by kind is one reader's.
**Evidence:** S/entries.txt; `docs/working/research-2026-11-25-rerun-040-asks-research.md:217-221`

## Claim 14: The eight re-dispatch asks, the loop's picks and the owner's answers

**Location:** the doc `:193-195`, `:231-232`, `:255-256`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers picks and answers as recorded; does not establish the inferred link to Q-384.

- **Pick named and answered:** Q-449 (pick [1], answer [3]), Q-459 ("Its lean is [1]", answer [3]), Q-463 ([1], [1]), Q-484 ([1], [2]).
- **Pick named, still open:** Q-479, which makes five that name one.
- **No pick named:** Q-448, Q-451, Q-454.
- **Extra pass granted:** Q-448, Q-454, Q-463, so 3 right and 4 wrong of 7.

**Evidence:** S/entries.txt

## Claim 15: Section 5, the overlap with the single-live-option doc

**Location:** the doc `:199-202`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers 11 of 26, the five shared entries, the six held by a path rule, and "the line would not have stopped the two slips"; does not re-judge that doc's reading.
**Evidence:** `docs/working/research-2026-12-22-single-live-option-entries.md` (Criterion 1)

## Claim 16: What each candidate would have removed

**Location:** the doc `:216-236`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers 2a, 2b+2c, 2d, 2e, 8, 16, 17, 18 and 20 against the floor output; "would have" remains inference.

- **2b+2c = 2:** Q-470 and Q-488 have only a `SKILL.md` refused.
- **2e = 1:** only Q-473. Q-460 also changes decision 012, and Q-471 also changes `CLAUDE.md`.
- **Together = 3:** Q-486 stays held by the override log.
- **8:** the scan printed `would-carry=0` (exit 0).

**Evidence:** S/B-all.out; `scripts/approval-reask-scan.sh --since 2026-12-02`

## Claim 17: Quoted owner answers (Q-323 [2], Q-384 [1], Q-444 [2], Q-477 [1], Q-493 [3]) and 6d147331's opening words

**Location:** the doc `:35`, `:125`, `:246-249`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers answer text and dates; does not establish why the cycle paused, which the doc marks as inferred.
**Evidence:** `docs/working/questions-archive.md`; `git show 6d147331`

## Claim 18: The rider rule, and that the Idea's text meets neither test

**Location:** the doc `:288`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers rider tests (a) and (b) against the Idea; tests (c) and (d) are not claimed.
**Evidence:** `skills/dev-cycle/SKILL.md:1136-1150`, `docs/roadmap.md:112`

## Claim 19: The section 8 back-test table, and "no window met any"

**Location:** the doc `:300-309`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all 21 cells, the maximum of 3 cycle days (Q-422, Q-424), and Q-475 at three and Q-479 at two so far; does not predict the next digest.
**Evidence:** S/A.out; appendix C rerun over the seven digests

## Claim 20: Appendix B's behavior and failure output

**Location:** the doc `:376-390`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers landed tips, unlanded tips (Q-462, Q-464), tips inside a later one (Q-468, Q-483), an unknown tip and a wrong directory; does not cover `refused: walk` or `refused: case`, which never appeared.

The two failure probes printed `check failed` and exited 1. Git's or bash's own error also appears on stderr.
**Evidence:** S/B-all.out; `git merge-base --is-ancestor` for the four tips

## Claim 21: The first watch's commands

**Location:** the doc `:407-412`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the digest-commit command, the date pair, the landing count (26), the `counts` columns, condition 3's count and the `git log -S` dating command (tried on a phrase of Q-493's answer, giving 2026-12-22); does not cover an owner sentence that is later reworded.
**Evidence:** S/counts.out; `docs/working/weekly/2026-12-21.md:1`

## Claim 22: What Q-381, Q-446 and Q-482 say

**Location:** the doc `:22`, `:33`, `:246`, `:308-309`, `:414`, `:420`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers conditions, bars, closing rules and Q-482's `rg` pattern missing the two briefs' `8.` lines; does not judge whether Q-482 should change.

Note: Q-491's line reads `(review: an enforcement file, `devcontainer-config/init-firewall.sh`)`, a little longer than quoted.
**Evidence:** `docs/working/watching.md`; `docs/working/cycles/cycle-2026-12-15.md:513`, `:784`

## Claim 23: The sections agree with each other (condition numbers, which watch does what, the roadmap notes)

**Location:** the doc, sections 1, 7, 8 and "For the dev cycle"
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers cross-references and repeated figures; excludes the override-log inconsistency reported in Claim 1.

Note (wording only): "the four working days from 2026-12-09 to 12-15" means cycle days, since Friday 12-11 had none.
**Evidence:** the doc `:21-28`, `:286-310`, `:396-450`

## Claim 24: The pruning and failure-pattern greps, decision 040's trigger text, and the constraint glosses

**Location:** the doc `:32`, `:55-59`, `:206-210`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that the commands run and return the cited items, and the wording of H1 to H4, S1, S3 to S6 and S10; does not check completeness of the prior art.
**Evidence:** `docs/failure-patterns.md:226`, `:295`, `:318`, `:354`; `docs/constraints.md:3-23`; `docs/decisions/040-questions-doc-owner-only.md:96`

---

## Claims Requiring Attention

### Incorrect
- **Claim 1** (`docs/working/research-2026-12-22-asks-rerun-2026-12.md:430`): the second watch would fire falsely on a self-merge brief that the gate sent to review for a review file or an unlisted path. Limit it to `Policy: review` briefs, and count `override-log.md` as a real refusal.

### Stale
- None.

### Mostly Accurate
- **Claim 2** (`docs/working/research-2026-12-22-asks-rerun-2026-12.md:429-433`): a brief with an excluded by-choice reason has no label and an unclear outcome. Add `left to Q-482`, and say what happens once Q-482 closes.

### Unverifiable
- None.

## Goal-Alignment Note

- **Success criterion:** a report in the code-fact-check format, returned whole as the final message.
- **Answered:** all six weighted areas. The numbers, the decision and the first watch hold up. Both findings are in the drafted text of the second watch, and neither changes a count or the pick.
- **Out of scope:** whether "no change" is the right pick, the wording, and this loop's own review records.
- **Escalate:** nothing for the owner. The loop can fix both findings in the draft.
- **Decisions I made:**
  - I rated Claim 1 Incorrect, not Mostly accurate, because its stated reason fails in the case that matters and a later agent would move a roadmap item on it. No such entry exists in the window.
  - I put findings before verified claims, as the brief asks, instead of in line order.
  - I wrote nothing to `docs/reviews/hallucination-patterns.md`: the checkout is read-only for this task, and neither finding is a fabricated symbol.
  - All processes ended. The checkout is unchanged.
