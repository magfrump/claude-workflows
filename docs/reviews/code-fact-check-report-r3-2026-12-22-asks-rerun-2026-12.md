# Code Fact-Check Report

**Commit:** 4547453a

**Repository:** /workspace/.worktrees/wt-2026-12-22-asks-rerun-2026-12 (HEAD 4547453a; counts read at cd7435d0; local main at 2468c24c)
**Scope:** `git diff main...HEAD -- docs/working/`, one file: `docs/working/research-2026-12-22-asks-rerun-2026-12.md` ("the doc"). The branch's own records under `docs/reviews/` were not read (their names appear in the diff stat).
**Checked:** 2026-12-22 (runs about 2026-12-23T01:11Z to 01:17Z)
**Total claims checked:** 24
**Summary:** 22 verified, 2 mostly accurate, 0 stale, 0 incorrect, 0 unverifiable

Provenance for every `executed` claim:
- The cwd is the checkout above, and each run was under `timeout`.
- Files are in `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-asks-rerun-2026-12/fc3-r3/`, called `$S` below.
- `A.py` and `B.sh` are the appendix blocks, extracted byte for byte.
- Saved output: `$S/A.out` (`python3 $S/A.py`, exit 0), `$S/B.out` (`bash $S/B.sh STEM TIP` for all 26 entries), `$S/counts.out` (`scripts/questions.sh counts`, five windows).
- **Provenance gap:** helper runs (`A2.py`, `w.py`, `c.py`, `sm.py`, the reask scan, `--settings`, the bad-tip run) printed to the terminal only. The scripts are kept in `$S` so they can be rerun. The reask scan and `--settings` are repo commands.

The report is ordered by severity, as the brief asks, not by line. Neither "Mostly accurate" claim affects a number or the pick. Both concern false fires of the second drafted watch.

---

## Claim 1: "Other `refused: review` lines do not count, because a self-merge loop would have named those files correctly."

**Location:** `docs/working/research-2026-12-22-asks-rerun-2026-12.md:430` (same reasoning at :140 and :315)
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** the dev-cycle agent that runs the second watch
**Scope:** Covers `refused: review` lines for shared files under `docs/reviews/`; does not establish how often a future branch will change such a file with no other refused path.

The reason holds for a misnamed per-branch report. It does not hold for a shared file with a fixed name.
- `floor` refuses anything under `docs/reviews/` that is not the brief's own file: `elif [[ "$lp" == docs/reviews/* ]] && ! ownfile "$lp" "$2" "$3"; then FLOOR_WHY=review` (`scripts/lib/dev-cycle-read.sh:1098`; excerpt of `floor()`, which runs :1091-1108, read).
- Appendix B prints `refused: review docs/reviews/override-log.md` for Q-469 and Q-486 (`$S/B.out`). No loop can rename that file.
- The doc says so itself at :221: "Q-469 also changes the shared override log, which stays refused".

Followed literally, a non-gate branch whose only real refusal is the override log reads `nothing forced`. That fires the watch and moves the Idea to Now, although the floor did hold the branch. This happens to none of the 26 entries, because Q-469 and Q-486 also carry `refused: instr skills/code-review/SKILL.md`.

**Suggested correction:** after "another unit's review record;" add: "if a `refused: review` line names a shared file that no loop can rename, such as `docs/reviews/override-log.md`;". Then: "Other `refused: review` lines do not count, …".

**Evidence:** `scripts/lib/dev-cycle-read.sh:1091-1108`, `$S/B.out`, the doc at :145, :221, :223, :430

---

## Claim 2: The second watch "fires on" an entry "for a branch that could have merged itself", and the first such entry should move the Idea "Flag a review brief that nothing forces to review" to Now

**Location:** `docs/working/research-2026-12-22-asks-rerun-2026-12.md:426-432`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static (plus one listing run over past entries)
**Legibility-target:** the dev-cycle agent that runs the second watch
**Scope:** Covers which briefs the check applies to; does not establish that a self-merge fall-through will occur in the watch's ten records.

The check never reads the brief's `Policy:` line, but merge entries also come from **self-merge** briefs:
- `skills/dev-cycle/SKILL.md:905-907`: "A refusal of the paths … falls through to review: a merge entry as below".
- A misnamed review file causes such a refusal, and so does a path missing from `Paths:` (`scripts/build-loop.sh:1718`: "neither listed in the brief's Paths: line nor one of its own files").

Appendix B prints `refused: review` for the first and `free` for the second. The watch would call both `nothing forced`. The Idea it then promotes checks *review* briefs (`docs/roadmap.md:112`: "runs the floor and the never globs over a review brief's paths"), so it would not address either case.

This is unlikely on past evidence. Among merge entries opened since 2026-10-23, none came from a brief first committed as `Policy: self-merge` (`$S/sm.py`; one entry, Q-241, had no matching brief). All 26 in the window were review briefs.

**Suggested correction:** in "When it is read", add "whose brief says `Policy: review`". Or add an outcome, "`fell through` (the brief says `Policy: self-merge`)", that does not fire.

**Evidence:** `skills/dev-cycle/SKILL.md:899-918`, `scripts/build-loop.sh:1702-1718`, `docs/roadmap.md:112`

---

## Verified claims

All have verdict **Verified**. Confidence is High unless noted.

## Claim 3: Table 3.1, answers and sittings
**Location:** doc :67-77 · **Type:** Configuration · **Verdict:** Verified · **Confidence:** High · **Verification mode:** executed · **Legibility-target:** owner, later rerun · **Scope:** all five rows and rates; does not establish the November figures at 16480344 beyond matching that doc's text.
The window gives 26/8/5/7/0 = 46 over 4 cycle days = 11.5. Answers are 23 (22 first), 10 (4) and 6 (2). Sittings are 11 on 3 dates, and 16 on 7 dates in the window before. The counter now prints merge 33 for 11-20 to 11-25; the doc's 32 is correctly labelled as November's part-day figure.
**Evidence:** `$S/counts.out`, `$S/A.out`

## Claim 4: Table 3.2 and its notes
**Location:** doc :83-94 · **Type:** Configuration · **Verdict:** Verified · **Confidence:** High · **Verification mode:** executed · **Legibility-target:** later rerun · **Scope:** every cell, the no-commit days, the 18/26, 11/27 and 12/36 splits, and the 12, 13, 11 asks on 12-01 to 12-03; not whether "a cycle as a day" is the best reading of the trigger.
**Evidence:** `$S/A2.py`, `$S/A.out`

## Claim 5: Table 3.3, derived ratios and entries that did not land
**Location:** doc :100-111 · **Type:** Configuration · **Verdict:** Verified · **Confidence:** High · **Verification mode:** executed · **Legibility-target:** owner, later rerun · **Scope:** all ratios (1.00, 0.84, 0.72, 0.65, 0.71), the five self-merges briefed and landed on 12-21, the 22 landings and the re-ask chain; not landings after cd7435d0.
- Q-462 was answered `[2]`.
- Q-480 and Q-487 each state the gate's conflict refusal of the earlier tip.
- Q-464's stem returns as `blocked-2026-12-15-no-workflow-baseline-arm-1` (Q-479).
**Evidence:** `$S/A.out`, `docs/working/questions-archive.md` (Q-462, Q-480, Q-487), `docs/working/questions.md` (Q-479)

## Claim 6: Waits, and "every other judgment entry … in under 12 hours"
**Location:** doc :117-124 · **Type:** Configuration · **Verdict:** Verified · **Confidence:** High · **Verification mode:** executed · **Legibility-target:** owner · **Scope:** entries whose `Blocks:` line names something; does not cover Q-475, open since 12-14 with "Blocks: nothing now".
Q-453 waited 111.2 h and Q-454 110.0 h. The longest of the rest is Q-480 at 10.3 h.
**Evidence:** `$S/w.py`

## Claim 7: The six blocking entries, the widened `Blocks:` row, and "four of six" hold other work
**Location:** doc :127-136 · **Type:** Configuration · **Verdict:** Verified · **Confidence:** High · **Verification mode:** executed · **Legibility-target:** later rerun · **Scope:** the counts 6/20, 4/36, 13/27, 26/26 and the cited `8.` line; not whether other entries hold unrecorded work.
"the pre-filter fix on Q-486; the Gradle note on Q-491; the `Open points` line on Q-487" (`docs/working/cycles/cycle-2026-12-21.md:218`).
**Evidence:** `$S/A.out`, `docs/working/cycles/cycle-2026-12-21.md:218`, `docs/working/watching.md` (Q-381's reading of 2026-12-21)

## Claim 8: Table 3.5, including the nine that no path rule held
**Location:** doc :142-148 · **Type:** Behavioral · **Verdict:** Verified · **Confidence:** High · **Verification mode:** executed · **Legibility-target:** owner, later rerun · **Scope:** all 26 entries under the stated convention of setting review-file refusals aside; does not establish that each of the nine would have self-merged.
Outside `refused: review` lines, Q-453, 464, 465, 466, 467, 480, 490 and 491 print only `free`, with no `workflows/` path. Q-468 prints `check failed`, as the appendix says, and is read through Q-480. Q-442's brief asks to "Fix row A11" of another branch's rubric.
**Evidence:** `$S/B.out`

## Claim 9: Quoted brief reasons, and none of the twelve meets the bound
**Location:** doc :150-160 · **Type:** Reference · **Verdict:** Verified · **Confidence:** Medium (the match is a judgment) · **Verification mode:** static · **Legibility-target:** owner · **Scope:** the briefs' first committed text against `skills/dev-cycle/SKILL.md:1114-1129`; not later edits to the briefs.
The bound excludes "quota the loop will spend", "a finding that may later lead to a change in what is theirs" and "the kind of path the work changes, or how many sessions run it". Q-453's brief gives no reason. Note: Q-464's sentence continues "so the owner reads its harness change before it lands"; the table drops that clause, and the verdict is the same.
**Evidence:** the briefs at their adding commits, `skills/dev-cycle/SKILL.md:1114-1135`

## Claim 10: Q-464, Q-466 and Q-468 overwrote shared reports
**Location:** doc :161 · **Type:** Behavioral · **Verdict:** Verified · **Confidence:** High · **Verification mode:** executed · **Legibility-target:** later rerun · **Scope:** the three branches' diffs; not the content lost.
Q-468's old tip shows `M docs/reviews/code-fact-check-report.md`.
**Evidence:** `$S/B.out`; `git diff --name-status 111bab28 0525e2f61cf0 -- docs/reviews`

## Claim 11: Timings of the bound and the two slips
**Location:** doc :160-162 · **Type:** Reference · **Verdict:** Verified · **Confidence:** High · **Verification mode:** static · **Legibility-target:** owner · **Scope:** commit times (aea56a73 00:58, caba75bb 12:57, 554c19a7 13:22, 259ad177 15:37); not when the image was installed on the host.
**Evidence:** git log; aea56a73 is an ancestor of 554c19a7

## Claim 12: "nine briefs, no slip"
**Location:** doc :163 · **Type:** Configuration · **Verdict:** Verified · **Confidence:** High · **Verification mode:** static · **Legibility-target:** owner · **Scope:** briefs added after 259ad177 up to cd7435d0: one on 12-15, five on 12-21, three on 12-22; not later briefs.
Eight are self-merge. Auto-approve touches `hooks/`, and cc-mod-check touches `devcontainer-config/Dockerfile`. The ninth is review: "the floor refuses `skills/code-review/SKILL.md`, …" (`docs/working/cycles/cycle-2026-12-22.md:118`).
**Evidence:** git log on `docs/working/briefs/`, `docs/working/cycles/cycle-2026-12-15.md:823`, `docs/working/cycles/cycle-2026-12-21.md:19,102,141`

## Claim 13: Value of the bound (17 merges, 37 asks, 9.3) and table 3.6
**Location:** doc :165, :171-176 · **Type:** Configuration · **Verdict:** Verified · **Confidence:** High · **Verification mode:** executed · **Legibility-target:** owner · **Scope:** the arithmetic (37/4 = 9.25); stated as a ceiling.
**Evidence:** `$S/A.out`

## Claim 14: Section 4, the kinds table and the eight send-backs
**Location:** doc :182-197 · **Type:** Reference · **Verdict:** Verified · **Confidence:** High · **Verification mode:** static · **Legibility-target:** owner · **Scope:** column sums, November's columns, picks and answers; the sort into kinds is one reader's.
- Picks are named in five: Q-449 [1], Q-459 ("Lean: [1]", in the quoted marker), Q-463 [1], Q-479 [1] and Q-484 [1].
- Answers to those are [3], [3], [1], open and [2], so the owner followed the pick once and overruled it three times.
- Q-448, Q-451 and Q-454 name none. An extra pass was granted in Q-448, Q-454 and Q-463: 3 of 7.
**Evidence:** `docs/working/questions-archive.md`, `docs/working/questions.md` (Q-479), November doc section 4

## Claim 15: Section 5, overlap with the single-live-option doc
**Location:** doc :199-202 · **Type:** Reference · **Verdict:** Verified · **Confidence:** High · **Verification mode:** static · **Legibility-target:** owner · **Scope:** the 11 "none" rows and the five shared with the nine; not that doc's own judgment.
The five are Q-465, 466, 467, 480 and 491. The other six are Q-441, 442, 445, 460, 469 and 486, each held by a path rule. That doc does say the line "cannot catch the slip".
**Evidence:** `docs/working/research-2026-12-22-single-live-option-entries.md`

## Claim 16: Table 6.1, asks each candidate would have removed
**Location:** doc :216-236 · **Type:** Configuration · **Verdict:** Verified · **Confidence:** High · **Verification mode:** executed · **Legibility-target:** owner · **Scope:** path-based counts and the scan's output; not real outcomes under each option.
- 2b+2c removes Q-470 and Q-488 only, and 2e removes Q-473 only.
- Together they stay at 3: Q-486 also changes the override log, Q-471 also changes `CLAUDE.md`, and Q-460 also changes decision 012.
- The scan prints `would-carry=0` (exit 0).
- [1] leaves 4 entries (four filing days), and [20] would approve 5.
**Evidence:** `$S/B.out`; `scripts/approval-reask-scan.sh --since 2026-12-02`

## Claim 17: Quoted owner answers and other quotes
**Location:** doc :35, :125, :245-249 · **Type:** Reference · **Verdict:** Verified · **Confidence:** High · **Verification mode:** static · **Legibility-target:** owner · **Scope:** Q-323 [2], Q-444 [2], Q-384 [1], Q-477 [1], Q-493 [3] "for now; this week is double usage with a free reset, we can revisit on 12/27", and 6d147331 "Tokens are the constraint again"; not the inferred cause of the gap.
**Evidence:** `docs/working/questions-archive.md`, `git show 6d147331`

## Claim 18: The rider rule as the decision states it
**Location:** doc :288 · **Type:** Reference · **Verdict:** Verified · **Confidence:** High · **Verification mode:** static · **Legibility-target:** dev-cycle agent · **Scope:** tests (a) and (b) as necessary conditions; the skill also requires (c) and (d), which the doc does not claim to list.
The Idea's text (`docs/roadmap.md:112`) meets neither test.
**Evidence:** `skills/dev-cycle/SKILL.md:1136-1150`, `docs/roadmap.md:112`

## Claim 19: Section 8 back-test
**Location:** doc :298-309 · **Type:** Configuration · **Verdict:** Verified · **Confidence:** High · **Verification mode:** executed · **Legibility-target:** later rerun · **Scope:** all three rows over the seven digests; not future windows.
The longest open entries are Q-422 and Q-424, with 3 later cycle days. Q-475 now has three and Q-479 two.
**Evidence:** `$S/A.out`, `$S/c.py`

## Claim 20: Appendix B runs and prints what the text says
**Location:** doc :376-390 · **Type:** Behavioral · **Verdict:** Verified · **Confidence:** High · **Verification mode:** executed · **Legibility-target:** dev-cycle agent · **Scope:** landed, dropped, unlanded, re-asked and unknown tips; not a failed import walk (`walk`) or `case`.
It exits 0 on 24 entries, including the dropped Q-462 and the unlanded Q-464. It prints `check failed`, exit 1, for Q-468 and Q-483. An unknown tip prints git's `fatal:` lines and then `check failed`, exit 1.
**Evidence:** `$S/B.out`

## Claim 21: First watch: the dating command and conditions 2 to 4
**Location:** doc :408-412 · **Type:** Behavioral · **Verdict:** Verified · **Confidence:** High · **Verification mode:** executed · **Legibility-target:** dev-cycle agent · **Scope:** the logic run over past digests, and the `git log -S` form on one sentence of Q-493 (printed `2026-12-22`); does not cover a sentence later reworded or moved.
**Evidence:** `$S/c.py`, `$S/A.out`, `$S/counts.out`

## Claim 22: The second watch over the window's 26 entries
**Location:** doc :426-433 · **Type:** Behavioral · **Verdict:** Verified · **Confidence:** High · **Verification mode:** executed · **Legibility-target:** dev-cycle agent · **Scope:** these 26 entries only; Claims 1 and 2 name shapes outside them that would misfire.
- The eight gate entries are excluded by heading, and all nine forced non-gate entries read `forced`.
- Q-453, 490 and 491 read `nothing forced`.
- Q-464 to 467 and Q-480 have no accepted reason. Q-468 reads `cannot tell` today, because its tip has since landed.
- `--settings` prints `policy self-merge set`.
- Note: an entry "left to Q-482" has no value among the watch's listed outcomes, so it would be re-read at every step 3. Adding "`left to Q-482`" to the list would close that.
**Evidence:** `$S/B.out`, briefs, `scripts/build-loop.sh --settings`

## Claim 23: What Q-482, Q-446 and Q-381 say
**Location:** doc :22, :33, :246, :308-309, :414, :420 · **Type:** Reference · **Verdict:** Verified · **Confidence:** High · **Verification mode:** static · **Legibility-target:** dev-cycle agent · **Scope:** the entries' text; not how they will be read later.
Q-482's `rg` matches only 2026-12-14 records, so it misses both slips. Q-446 may close earlier than four digests, once two are at or under 11; the draft's "closes without firing" covers that. Note: Q-491's record line reads `(review: an enforcement file, …init-firewall.sh)`, slightly longer than quoted.
**Evidence:** `docs/working/watching.md:275-297` and the Q-381 entry, `docs/working/cycles/cycle-2026-12-15.md:513,784`

## Claim 24: Sections agree with each other
**Location:** doc :19-28, :274, :286, :294-310, :396-450 · **Type:** Reference · **Verdict:** Verified · **Confidence:** Medium · **Verification mode:** static · **Legibility-target:** dev-cycle agent · **Scope:** condition numbers 1 to 5, which watch triggers [16], and the figures repeated in sections 1, 7 and the final message; not wording taste.
Notes:
- :274 speaks of a *brief* sent to review, while the watch sees only filed *entries*.
- :420 says "nobody has to judge a brief's wording", but the `by choice` outcome still needs its reason read.
**Evidence:** the doc, read whole

---

## Claims Requiring Attention

### Incorrect
- None.

### Stale
- None.

### Mostly Accurate
- **Claim 1** (`docs/working/research-2026-12-22-asks-rerun-2026-12.md:430`): shared files such as `docs/reviews/override-log.md` cannot be renamed by a loop. Count them as `forced`.
- **Claim 2** (`docs/working/research-2026-12-22-asks-rerun-2026-12.md:426-432`): limit the watch to `Policy: review` briefs, or add a non-firing `fell through` outcome.

### Unverifiable
- None.

## Goal-Alignment Note

- **Success criterion restated:** a code-fact-check report on the one new document, returned whole, so the doc can be trusted on main.
- **Answered:** all six weighted areas were checked against git, the questions files, the cycle records, the briefs' first versions and the counter. Appendix A was run as printed, B on all 26 entries, and C as described. The numbers and the pick stand. Two edits to the second watch are suggested.
- **Out of scope:** whether "no change" is the right pick; the branch's review records; any edit.
- **Escalate:** nothing for the owner.
- **Decisions I made:**
  - Rated the two watch gaps Mostly accurate, not Incorrect: neither misreads any of the 26 entries, and no past self-merge brief has fallen through since 2026-10-23.
  - Grouped agreeing table cells into one claim per table.
  - Kept logs in the scratch directory. No hallucination-pattern entry is due.
  - No repo file was changed, and no process I started is left running.
