# Code Fact-Check Report

**Commit:** bbf646dc

**Repository:** /workspace/.worktrees/wt-2026-12-22-asks-rerun-2026-12 (HEAD bbf646dc)
**Scope:** `docs/working/research-2026-12-22-asks-rerun-2026-12.md` ("the doc"), read whole. The branch's own `docs/reviews/*-2026-12-22-asks-rerun-2026-12.md` files were not read.
**Checked:** 2026-12-22 (runs between 2026-12-23T00:55Z and 01:02Z)
**Total claims checked:** 25
**Summary:** 22 verified, 2 mostly accurate, 0 stale, 1 incorrect, 0 unverifiable

As the brief asked, claims with problems come first and in full, and verified claims are short.

**Provenance for every `executed` claim.** Cwd is the checkout root unless stated. Outputs are in `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-asks-rerun-2026-12/fc2-r2/` ("S/").

| Run | Command | Exit | Output |
|---|---|---|---|
| R1 | `python3 S/a.py` (appendix A, extracted verbatim from doc lines 351-373) | 0 | S/a.out |
| R2 | `python3 S/a2.py S/a.py` (per-day and per-entry listing on A's own data) | 0 | S/a2.out |
| R3 | `bash scripts/questions.sh counts --since D1 --until D2`, nine windows | not captured per run; every table printed | S/counts.out |
| R4 | `timeout 300 bash S/b.sh S` (appendix B as described, all 26 entries) | 0 | S/b.out |
| R5 | `python3 S/c.py` (appendix C as described) | not captured separately | console only, quoted below |
| R6 | `python3 S/w.py` (filed and archived times, `Blocks:` lines, answers) | not captured separately | console only, quoted below |
| R7 | `timeout 120 bash scripts/approval-reask-scan.sh --since 2026-12-02` | not captured (piped to `tail`) | console only, quoted below |
| R8 | the drafted `floor` line, in `bash -c`, from this checkout, from `/workspace` and from a subdirectory | 0, 0, 1 | console only, quoted below |

No matching pattern: `docs/reviews/hallucination-patterns.md` was not consulted (see "Decisions I made").

---

## Claim 1: "As measures of load, both conditions were tripped by the five-day gap." (also "Merge entries per landing read 1.00 because the cycle stopped on 2026-12-15 with five finished branches waiting" and "The 1.00 is mostly where the window ends")

**Location:** `docs/working/research-2026-12-22-asks-rerun-2026-12.md:176`, also `:24` and `:109`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the causal claim for condition 2 (merge entries per landing over 0.75). It does not dispute the printed ratios, or the same claim for condition 3, which holds.

The gap delayed five landings, and those five alone do not bring condition 2 under its bar.

- R1 prints `2026-12-09 2026-12-20 ... merge 26 ... landings 26 approved 17` and `2026-12-09 2026-12-22 ... merge 26 ... landings 36 approved 22`.
- If the five waiting branches had landed inside the window, the ratio is 26 / 31 = **0.84**, still over 0.75. Condition 2 fires without the gap's effect.
- The doc reaches 0.72 only by also adding the five **self-merges** of 2026-12-21. The gap did not delay those. All five were briefed that same day, after the gap:
  - `probe-rerun-2-1-354`, `auto-approve-narrowing` and `single-live-option-entries` at 16:28 (c2fa3f10)
  - `threat-model-checks-refresh` at 17:25 (cfd24574)
  - `mod-gap-design` at 17:50 (8b5260cd)
- The doc's own section 3.6 holds the better explanation: "17 for 26 without the nine: not met" (`:173`). What put condition 2 over the bar, beyond the gap, is the nine entries no path rule held.

A later agent would act wrongly on this. It would conclude that condition 2 was an artifact of the window's end, when it also caught the real excess the doc is about.

**Suggested correction**
- `:176`: "Condition 3 was tripped by the five-day gap. Condition 2 was not tripped by the gap alone: with the five waiting branches landed in the window it reads 26 for 31 (0.84), still over 0.75. It falls under the bar only without the nine entries no path rule held (17 for 26), or with the five new self-merges of 12-21 added as well (26 for 36)."
- `:24`: say that the five waiting branches explain 1.00 against 0.84, and that 0.72 also counts five units briefed and landed on 12-21.
- `:109`: replace "mostly where the window ends" in the same way.
- `:23` ("Both conditions that fired overstate the load") can stay.

**Evidence:** `docs/working/research-2026-12-22-asks-rerun-2026-12.md:24`, `:107-109`, `:173`, `:176`; S/a.out; S/a2.out (landing list)

---

## Claim 2: "The share of landings that needed the owner cannot drift this way" / "The approved share counts one set of branches, so a gap cannot move it as it moved entries per landing."

**Location:** `docs/working/research-2026-12-22-asks-rerun-2026-12.md:110`, `:306`
**Type:** Invariant
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers whether a cycle gap can change the approved share for a window. It does not question the seven computed shares, which are right.

The narrow point holds: numerator and denominator are the same branches, so the filed-against-landed mismatch cannot occur. But a gap still moves the share, in the other direction. Approved branches wait on an owner answer and self-merges do not, so a window that ends in a gap drops waiting approved branches from both numbers.

- Here the printed share is 17 of 26 = 0.65. With the five waiting approved branches landed in the window it is 22 of 31 = **0.71**.
- Those five instead enter the next window, whose landings so far are 5 approved and 5 self-merged (S/a2.out, 2026-12-21: `'app': 5, 'self': 5`).

The new watch rests on this measure with a bar of 0.75. A reader should know that a gap lowers the share in one window and raises it in the next. Section 8's "What it does not see" (`:309`) covers part of this, with "still open", but does not say the share shifts.

**Suggested correction:** at `:306`, "so a gap cannot open a mismatch between entries and landings. It can still shift approved branches into the next window: here 0.65 would have been 0.71 had the five waiting branches landed." At `:110`, the same clause.

**Evidence:** `docs/working/research-2026-12-22-asks-rerun-2026-12.md:106-110`, `:302`, `:306`, `:309`; S/a.out; S/a2.out

---

## Claim 3: "the cycle lets an Idea ride with another unit only if it is a few lines and no open watch names it, and [16] is neither."

**Location:** `docs/working/research-2026-12-22-asks-rerun-2026-12.md:288`
**Type:** Reference / Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the rider tests in step 8 and whether this Idea passes them today. It does not dispute the conclusion that [16] cannot ride.

The two tests are real. `skills/dev-cycle/SKILL.md:1136-1142` says an Idea rides when its text "(a) says it rides with, or waits for, a unit that touches a path this brief changes, (b) calls its change one sentence, clause, line, field or table row, or a few lines, (c) names only paths inside the brief's `Paths:` …, and (d) asks for no owner call, host step or new file, and is named by no open entry or watch."

"Neither" is wrong for the second test today. No open watch names the Idea: `grep -n 'Flag a review brief\|nothing forces' docs/working/watching.md docs/working/questions.md` returns nothing. The link runs the other way, since the Idea names Q-482 (`docs/roadmap.md:112`). A watch will name it only once the amendment drafted in this doc is filed (`:411`).

The Idea does fail (a), because its text names no unit it rides with, and (b), because it calls its change "a check that runs the floor and the never globs over a review brief's paths".

**Suggested correction:** "…only if the Idea's own text says it rides with such a unit and calls its change a few lines, and [16]'s text does neither. Once Q-482 is amended as below, an open watch names it too."

**Evidence:** `skills/dev-cycle/SKILL.md:1136-1150`, `docs/roadmap.md:112`

---

## Verified claims (short form)

In this section each statement of fact is paraphrased — no quote available because it summarises command output held in the files named above, unless quoted.

## Claim 4: Table 3.1, asks by window, rates and cycle days
**Location:** doc `:67-79` · **Type:** Behavioral · **Verdict:** Verified · **Confidence:** High · **Verification mode:** executed
**Scope:** Covers every row at cd7435d0, the answers (23/22, 10/4, 6/2) and the sittings (11 on 3 dates, 16 on 7). Row 2's 47 is the November doc's part-day figure; the counter now gives 33 merges for those dates. Does not establish that a cycle day is the right denominator.
**Evidence:** S/a.out, S/counts.out, `docs/working/research-2026-11-25-rerun-040-asks-research.md` section 3.1

## Claim 5: Table 3.2, asks and landings per day, gate share, days with no commit, decision 040's trigger
**Location:** doc `:83-94` · **Type:** Behavioral · **Verdict:** Verified · **Confidence:** High · **Verification mode:** executed
**Scope:** Covers all rows, "18 of the 26 are not gate" (against 11 of 27 and 12 of 36), 12/13/11 asks on 12-01 to 12-03, and no first-parent commit on 12-11 to 12-13 or 12-16 to 12-20. Does not establish why the gap happened.
**Evidence:** S/a2.out

## Claim 6: Table 3.3, entries per landing and approved share, as numbers
**Location:** doc `:100-109` · **Type:** Behavioral · **Verdict:** Verified · **Confidence:** High · **Verification mode:** executed
**Scope:** Covers the printed counts and ratios. The causes given for them are Claims 1 and 2.
**Evidence:** S/a.out

## Claim 7: 22 of the 26 led to a landing; the four that did not, and the re-ask chain
**Location:** doc `:111` · **Type:** Behavioral · **Verdict:** Verified · **Confidence:** High · **Verification mode:** executed
**Scope:** Covers Q-462 `[2]`; Q-464, Q-468 and Q-483 approved and then refused for a conflict; Q-468→Q-480, Q-483→Q-487 and Q-464→Q-479. Does not judge whether the conflicts were avoidable.
**Evidence:** S/b.out; `docs/working/cycles/cycle-2026-12-14.md:805`; `docs/working/cycles/cycle-2026-12-15.md:22`, `:599`

## Claim 8: Waits in 3.4
**Location:** doc `:117-125` · **Type:** Behavioral · **Verdict:** Verified · **Confidence:** High · **Verification mode:** executed
**Scope:** Covers 111.2 h, 110.0 h, the five filed 14:18 to 16:20 and archived 12-22 13:57 (landed 12-21 19:51), Q-479 open, and every other blocking judgment entry under 12 h (longest is Q-480 at 10.3 h). Also the quotes from 6d147331 and Q-493. The cause of the gap is tagged inferred, and I did not establish it.
**Evidence:** R6 console output; `git show 6d147331`

## Claim 9: The six the watch counted, the widening of `Blocks:`, and which hold other work
**Location:** doc `:127-136` · **Type:** Behavioral · **Verdict:** Verified · **Confidence:** High · **Verification mode:** executed
**Scope:** Covers 6/20, 4/36, 13/27 and 26/26; 12-15 as the last date condition 3 admits; Q-479's named trim; and the 0208 UTC `8.` line naming Q-486, Q-487 and Q-491. "Four of six" is declared as one reader's judgment.
**Evidence:** S/a.out; `docs/working/cycles/cycle-2026-12-21.md:218`; `docs/working/watching.md:358`, `:364`

## Claim 10: Table 3.5, the five classes and the nine entries no path rule held
**Location:** doc `:142-148`, `:161` · **Type:** Behavioral · **Verdict:** Verified · **Confidence:** High · **Verification mode:** executed
**Scope:** Covers all 26 entries through the real `floor` plus `workflows/`, with misnamed added review files left out as the doc states. The nine are exactly Q-453, 464, 465, 466, 467, 468, 480, 490 and 491. Also confirms that Q-464, Q-466 and Q-468 overwrote shared fact-check reports. For Q-468 I used its pre-landing merge base, since B's base is the tip itself, as the appendix warns. Q-452 also changed the shared override log, which the row does not list; its class is unaffected.
**Evidence:** S/b.out

## Claim 11: Quoted brief reasons, and none of the twelve meets the bound
**Location:** doc `:150-160` · **Type:** Reference · **Verdict:** Verified · **Confidence:** High · **Verification mode:** static
**Scope:** Covers each brief's first committed version against `skills/dev-cycle/SKILL.md:1113-1130`. Q-453's brief has `Policy: review` and no reason. The briefs of Q-490 and Q-491 both say "It is not held for review by choice." Whether a reason meets the bound is still a reading; mine agrees on all twelve.
**Evidence:** first-add commits 0859857d, 7536a05e, dfcea810, c32b1c9c, 84f3e83a, fcee528b, caba75bb, 259ad177, 6473b5d7, c7a09232, 88770d8b

## Claim 12: Timings around the bound
**Location:** doc `:22`, `:160-162` · **Type:** Reference · **Verdict:** Verified · **Confidence:** High · **Verification mode:** static
**Scope:** Covers the bound at 00:58:36 on 12-15, seven of nine filed before it (Q-480 at 00:18), Q-490's brief at 12:57:27, 554c19a7 at 13:22:14 and Q-491's brief at 15:37:12. The exact install minute is not established; the owner's install is on record under Q-481.
**Evidence:** `git log --diff-filter=A` on each brief; `docs/working/questions-archive.md:16138`

## Claim 13: "Since then: nine briefs, no slip"
**Location:** doc `:163` · **Type:** Behavioral · **Verdict:** Verified · **Confidence:** High · **Verification mode:** static
**Scope:** Covers one brief on 12-15 (15:47) and eight on 12-21 and 12-22; eight self-merge; two on `hooks/` and `devcontainer-config/`; the ninth (`override-log-silent-skips`) refused by path. Does not cover the five briefs written between the bound and Q-491's other than Q-490's; the doc does not claim them.
**Evidence:** c6047f48, c2fa3f10, cfd24574, 8b5260cd, ca257fe3

## Claim 14: What the bound is worth (17 entries, 37 asks, 9.3 per cycle day) and Table 3.6's counts
**Location:** doc `:165`, `:171-174` · **Type:** Behavioral · **Verdict:** Verified · **Confidence:** High · **Verification mode:** executed
**Scope:** Covers the arithmetic and the other readings. The verdict sentence under the table is Claim 1.
**Evidence:** S/a.out

## Claim 15: Section 4, the kinds and the eight re-dispatch asks
**Location:** doc `:182-195` · **Type:** Behavioral · **Verdict:** Verified · **Confidence:** High · **Verification mode:** static
**Scope:** Covers 26/3/0/2/8 = 39; 0, 7 and 8 send-backs; and the cap in all eight. Loop's pick against the owner's answer: Q-449 [1]→[3], Q-459 [1]→[3], Q-463 [1]→[1], Q-484 [1]→[2]. Q-448, Q-451 and Q-454 name no pick, and Q-479 names one and is open. That Q-384 caused the growth is tagged inferred.
**Evidence:** the eight entries in `docs/working/questions.md` and `docs/working/questions-archive.md`

## Claim 16: Section 5, overlap with the single-live-option doc
**Location:** doc `:199-202` · **Type:** Reference · **Verdict:** Verified · **Confidence:** High · **Verification mode:** static
**Scope:** Covers the eleven (Q-441, 442, 445, 460, 465, 466, 467, 469, 480, 486, 491), the five shared with the nine, the other six held by a path rule, and that doc's own statement that the line cannot catch the slip. What the line will do to `[3]` answers is inferred.
**Evidence:** `docs/working/research-2026-12-22-single-live-option-entries.md`, "The entries" and "The floor claim in Q-487, Q-490 and Q-491"

## Claim 17: Table 6.1, what each candidate would have removed
**Location:** doc `:216-236` · **Type:** Behavioral · **Verdict:** Verified · **Confidence:** High · **Verification mode:** executed
**Scope:** Covers every count. 2b+2c is 2 (Q-470, Q-488), 2e is 1 (Q-473), and together 3: Q-460 also changes `docs/decisions/012…`, Q-471 also changes `CLAUDE.md`, and Q-486 also changes the override log. 2d adds none, since Q-442's unit was started by the cycle and not the owner. The scan prints `would-carry=0` and lists Q-468→Q-480 as `code-changed`. Counterfactuals stay inferred, as the doc says.
**Evidence:** S/b.out; R7 console output

## Claim 18: Prune table, stress test and quoted owner answers
**Location:** doc `:242-260`, `:277-282`, `:292` · **Type:** Reference · **Verdict:** Verified · **Confidence:** High · **Verification mode:** static
**Scope:** Covers Q-323 [2], Q-444 [2], Q-477 [1], Q-384 [1], Q-493 [3], "3 of 4", "3 of 7 and 4 of 7", five of 12-14's twelve merges, and the short-field skip in `workflows/divergent-design.md:178`. Does not assess the pick itself. Note: "the November doc's command" (`:210`) drops that command's final `|tip`; no effect on the result was checked.
**Evidence:** `docs/working/questions-archive.md`; `workflows/divergent-design.md:178`, `:209`

## Claim 19: Section 8's back-test
**Location:** doc `:298-309` · **Type:** Behavioral · **Verdict:** Verified · **Confidence:** High · **Verification mode:** executed
**Scope:** Covers all 21 cells, "three windows passed 12", and the highest value of 3 cycle days (Q-422 and Q-424). Does not establish that the bars are well placed.
**Evidence:** S/a.out; R5 console output

## Claim 20: Sections 1 and 2, what Q-381, Q-446, Q-482 and decision 040 say
**Location:** doc `:22`, `:32-40`, `:246`, `:309`, `:406` · **Type:** Reference · **Verdict:** Verified · **Confidence:** High · **Verification mode:** static
**Scope:** Covers each watch's text as the doc reports it, including that Q-482's `rg` finds only lines with "review by choice", so it passes over both lines that say "review: an enforcement file". Note: Q-446 can also close early, once two digests are at or under 11.
**Evidence:** `docs/working/watching.md:275-297`, `:346-364`; `docs/decisions/040-questions-doc-owner-only.md:96`; `docs/working/cycles/cycle-2026-12-15.md:513`, `:784`

## Claim 21: The drafted `floor` line runs and answers as described
**Location:** doc `:410` · **Type:** Behavioral · **Verdict:** Verified · **Confidence:** High · **Verification mode:** executed
**Scope:** Covers the line in bash at this checkout's root and at `/workspace`. It printed `free` for the files of Q-490 and Q-491, and `refused: instr`, `record`, `gate`, `cycle`, `user` and `dot` where due. From the code, `working`, `review`, `imported` and `below` are the other real refusals, and only `walk` (the import walk failed) and `case` (lower-casing failed) mean "could not tell". Not covered by the draft's wording: run from a subdirectory it exits 1 with a stderr message and prints neither word; that is a failed check too.
**Evidence:** R8 console output; `scripts/lib/dev-cycle-read.sh:1091-1108` (`floor`, read whole), `:1031-1043` (`truthwalk`), `:157-161` (`need_root`)

## Claim 22: The drafted `git log` commands (dating a sentence, finding C)
**Location:** doc `:394-395` · **Type:** Behavioral · **Verdict:** Verified · **Confidence:** Medium · **Verification mode:** executed
**Scope:** Covers one real sentence: `-S'double usage with a free reset'` on `questions-archive.md` printed one line, 2026-12-22. The C command reproduced the C values recorded in Q-381's three dated lines. Not established: a sentence holding an apostrophe breaks the single quotes, and a sentence answered in `questions.md` and archived later gets the archive commit's date if FILE is the archive.
**Evidence:** R5 console output; `docs/working/watching.md:362-364`

## Claim 23: Conditions 2 to 4 of the drafted watch run and give the stated history
**Location:** doc `:396-398` · **Type:** Behavioral · **Verdict:** Verified · **Confidence:** High · **Verification mode:** executed
**Scope:** Covers the commands and "so far" values. Does not predict the next digest (see Escalate).
**Evidence:** S/a.out, S/counts.out, R5 console output

## Claim 24: The drafted Q-482 test, followed literally
**Location:** doc `:409-412` · **Type:** Behavioral · **Verdict:** Verified · **Confidence:** High · **Verification mode:** executed
**Scope:** Covers the briefs of Q-490 and Q-491: `Policy: review`, no `review by choice:` with a colon, and every path their criteria tell the loop to change is free and off `workflows/`, including the optional `devcontainer-config/egress/android.txt`. So both match. Of the nine later briefs, eight are self-merge and the ninth's criteria name three refused paths, so none matches. Does not test a brief whose criteria name no path.
**Evidence:** both briefs' first versions (caba75bb, 259ad177); `docs/working/briefs/2026-12-22-override-log-silent-skips.md:16-31`; R8 console output

## Claim 25: The roadmap notes and the final-message text
**Location:** doc `:415-427` · **Type:** Reference · **Verdict:** Verified · **Confidence:** High · **Verification mode:** static
**Scope:** Covers that both Ideas exist under those names and that every number in the drafts matches the claims above. Does not assess whether moving the second Idea to Next is right.
**Evidence:** `docs/roadmap.md:112`, `:136`

---

## Claims Requiring Attention

### Incorrect
- **Claim 1** (`docs/working/research-2026-12-22-asks-rerun-2026-12.md:176`, `:24`, `:109`): the five-day gap did not trip condition 2. With the five waiting branches landed it is 26 for 31, or 0.84, still over 0.75. Say so, and name the nine unforced entries as the other cause.

### Stale
- None.

### Mostly Accurate
- **Claim 2** (`:110`, `:306`): a gap can move the approved share. It would have been 0.71, not 0.65, and the waiting approved branches fall into the next window.
- **Claim 3** (`:288`): no open watch names the Idea today. It fails the rider rule on tests (a) and (b).

### Unverifiable
- None.

---

## Goal-Alignment Note

- **Success criterion:** a report in the code-fact-check format, returned whole as my final message, in service of a trustworthy research doc that can land on main.
- **Answered:** all six weighted items. The tables, the nine entries, the re-ask chain, the eight send-backs, the candidate counts and the drafted commands all reproduce. One causal claim is wrong and two statements need a qualifier. None of the three changes the pick.
- **Out of scope:** whether "no change" is the right decision, whether the new bars are well placed, and the prose style.
- **Escalate:** the drafted condition 4 may fire soon. Q-475 (opened 12-14) already has 3 later cycle days and Q-479 (opened 12-15) has 2, and both are open. If neither is answered, the next digest will probably count both, and two is the bar. The doc says "none at any digest", which is true, but does not mention this.
- **Decisions I made:**
  - I listed problem claims first, as the brief asks, instead of in file order.
  - I grouped claims that share evidence and a verdict.
  - I did not read or update `docs/reviews/hallucination-patterns.md`: the checkout is read-only for me, and no claim here invents a symbol or option.
  - R5 to R8 output was printed to the console and not saved, and some exit codes were not captured, as the table shows. The R5 and R6 scripts are in S/ and can be rerun.
  - No process I started is still running. I made no edits, commits or branch switches, and I started no subagents.
