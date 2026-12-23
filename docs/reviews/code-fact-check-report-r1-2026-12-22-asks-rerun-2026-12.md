# Code Fact-Check Report

**Commit:** bbf646dc

**Repository:** /workspace/.worktrees/wt-2026-12-22-asks-rerun-2026-12 (claude-workflows)
**Scope:** `git diff main...HEAD -- docs/working/`, one file: `docs/working/research-2026-12-22-asks-rerun-2026-12.md` (called DOC below), read whole at bbf646dc. Data read at cd7435d0.
**Checked:** 2026-12-22 (runs 2026-12-23 00:54 to 01:03 UTC)
**Total claims checked:** 22
**Summary:** 20 verified, 2 mostly accurate, 0 stale, 0 incorrect, 0 unverifiable

As the brief asked, the claims that need attention come first and in full, and Verified claims are short. Verified claims without a quote are `paraphrased — no quote available because the evidence is counts computed over many entries or commits`; the command or output file is named.

**Provenance for every `executed` claim.** The working directory was the checkout above and every run was under `timeout`. All runs exited 0 between 00:54 and 01:03 UTC. Outputs are in `S` = `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-asks-rerun-2026-12/fc2-r1/`:
- `S/a.out`: appendix A, copied from DOC:351-373 (`python3 S/a.py`)
- `S/counts.out`: `scripts/questions.sh counts` on eight windows
- `S/b.out`: the window's entries with their `Blocks:` lines. This run hit its 110 s limit after printing the list; its waits were redone in `w.py`.
- `S/w.out`: waits, per-day table, landings
- `S/floor.out`: appendix B on all 26 entries
- `S/floor-briefs.txt`: the drafted `floor` line on the Q-490 and Q-491 briefs

Appendix C, the reask scan and the `git log -S` line were run inline; their results are quoted here and not saved to a file.

`docs/reviews/hallucination-patterns.md` was read in part (first 60 lines requested). No claim was matched to a logged pattern.

---

## Claim 1: "list the paths its acceptance criteria tell the loop to change, leaving out paths it only reads, cites or puts out of scope, and the brief's own working docs and review files … every path free and matched by no glob: the brief fires this watch"

**Location:** `docs/working/research-2026-12-22-asks-rerun-2026-12.md:409-411`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** the later dev-cycle agent that reads watch Q-482
**Scope:** Covers whether the drafted test, followed literally, matches the Q-490 and Q-491 briefs and none of the nine later ones; does not establish how a future agent will read "own working docs".

The test gives the intended result only if the reader also drops the brief file itself, and the text does not say to.

Every brief's acceptance criteria end with an instruction to change the brief. For example, the Q-490 brief at caba75bb says: "In the change that merges this work, change this brief's status line from open to done." That brief's `Paths:` line lists the brief file too. The floor refuses that path (`S/floor-briefs.txt`):

```
free hooks/guard-trusted-writes.py
free test/hooks/guard-trusted-writes.bats
free guides/bare-host-hook-wiring.md
free docs/working/research-2026-12-15-guard-taint-check-fail-closed.md
refused: cycle  docs/working/briefs/2026-12-15-guard-taint-check-fail-closed.md
free devcontainer-config/init-firewall.sh
free devcontainer-config/egress/android.txt
free docs/working/research-2026-12-15-firewall-residual-gradle-front-end.md
refused: cycle  docs/working/briefs/2026-12-15-firewall-residual-gradle-front-end.md
```

A reader who lists the brief therefore gets one refused path. "Every path free" is then false, and both known slips are cleared. The same would happen to every future brief, so the watch could never fire.

"The brief's own working docs" does not clearly cover the brief file. In the code, a brief's own files are only these (`scripts/lib/dev-cycle-read.sh`, `ownfile`; excerpt is one line, whole function read):

```
^docs/working/(research|plan|checkpoint|handoff|test-strategy)-(.+)\.md$
```

DOC's own appendix B names the exemption separately: "except the brief itself" (DOC:376).

With the brief file left out, the test works as claimed:
- Every path the Q-490 and Q-491 briefs name to change is free.
- Both briefs say `Policy: review`, and neither holds the string `review by choice:` with its colon.
- Eight of the nine later briefs are `Policy: self-merge`.
- The ninth, `override-log-silent-skips`, gives `refused: instr`, `refused: record` and `refused: record` on three of its paths.

**Suggested correction** (DOC:409): "…leaving out the brief file itself (the floor always answers `refused: cycle` for it), paths it only reads, cites or puts out of scope, and the brief's own working docs and review files."

**Evidence:** `S/floor-briefs.txt`, `scripts/lib/dev-cycle-read.sh:1091-1108`, DOC:376, DOC:409-411

---

## Claim 2: "the cycle lets an Idea ride with another unit only if it is a few lines and no open watch names it, and [16] is neither"

**Location:** `docs/working/research-2026-12-22-asks-rerun-2026-12.md:288`
**Type:** Behavioral / Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** the later agent deciding whether [16] may ride with the `Open points` unit
**Scope:** Covers the rider rule in step 8 and [16]'s standing under it at cd7435d0; does not establish how large [16] would be once built.

The conclusion holds: [16] cannot ride. One of the two stated reasons is not yet true, and a deciding test is missing.

The rule has four tests (`skills/dev-cycle/SKILL.md`, step 8, "Riders", within :1069-1151). An Idea may ride if its own text:
- "(a) says it rides with, or waits for, a unit that touches a path this brief changes"
- "(b) calls its change one sentence, clause, line, field or table row, or a few lines"
- "(c) names only paths inside the brief's `Paths:`…"
- "(d) asks for no owner call, host step or new file, and is named by no open entry or watch"

Against the Idea's text (`docs/roadmap.md:112`):
- **(a) fails.** The Idea names no unit it rides with or waits for. DOC does not mention this test.
- **(b) fails.** The text describes "a check that runs the floor and the never globs over a review brief's paths". DOC is right here.
- **(d), the watch half, does not fail today.** No open watch names the Idea. Searching `docs/working/watching.md` for its title finds nothing, and Q-482's current text points to "the research doc's candidate 6" instead. The Idea names Q-482, not the reverse. A watch will name it only once DOC's own amendment is filed.

**Suggested correction:** "…only if the Idea's own text says it rides with such a unit and calls its change a few lines, and no open watch names it. [16]'s text says neither of the first two, and the amended Q-482 will name it."

**Evidence:** `skills/dev-cycle/SKILL.md:1069-1151`, `docs/roadmap.md:112`, `docs/working/watching.md` (Q-482)

---

## Claim 3: Table 3.1 (counts, per-day and per-cycle-day rates, answers, sittings)

**Location:** DOC:65-77
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** any reader of the load figures
**Scope:** Covers every row, the ratios, the 23/22, 10/4 and 6/2 answers, and the 11 and 16 sittings; does not establish that cycle days are the fairer measure.

All figures reproduce. The 11-20 to 11-25 row matches the November doc's own (32 merges at 16480344). Today's counter gives 33 for it, because the November count was taken on a part day, as DOC says.

**Evidence:** `S/a.out`, `S/counts.out`, `docs/working/research-2026-11-25-rerun-040-asks-research.md:85-89`

## Claim 4: Table 3.2, the days with no commits, gate shares, decision 040's trigger

**Location:** DOC:79-94
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** any reader
**Scope:** Covers each day's row, 18/26, 11/27 and 12/36, and 12, 13, 11 against 11, 2, 22, 11; does not establish why the gap happened.

**Evidence:** `S/w.out`, `docs/decisions/040-questions-doc-owner-only.md:96`

## Claim 5: Table 3.3 and its reading (1.00, 0.72, 0.65; 22 of 26 landed; the other four)

**Location:** DOC:96-111
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** any reader
**Scope:** Covers all rows, the five 12-21 landings, Q-462 `[2]`, and the chains Q-468→Q-480, Q-483→Q-487 and Q-464→Q-479; does not establish hand merges outside the two subjects.

**Evidence:** `S/a.out`, `S/w.out`, `docs/working/questions-archive.md` (Q-462, Q-464, Q-468, Q-480, Q-483, Q-487), `docs/working/questions.md` (Q-479)

## Claim 6: Waits, the six counted entries, "under 12 hours" for the rest

**Location:** DOC:113-127
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** any reader
**Scope:** Covers the 111 h, 110 h, about 6 days and over 7 days figures, and the longest other wait (Q-480, 10.3 h); does not establish when the owner actually read an entry.

The landings are at 19:51 on 12-21. Q-475 is also open, but its `Blocks:` line says "nothing now", so the wording excludes it correctly.

**Evidence:** `S/w.out`, `docs/working/watching.md` (Q-381, 2026-12-21 reading)

## Claim 7: `Blocks:` lines by window (6/20, 4/36, 13/27, 26/26), and which of the six hold other work

**Location:** DOC:129-136
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** any reader
**Scope:** Covers the counts, Q-479's later trim, and Q-486, Q-487 and Q-491 in the 0208 record; does not establish that no other item was held unrecorded.

`docs/working/cycles/cycle-2026-12-21.md:218` reads: "the pre-filter fix on Q-486; the Gradle note on Q-491; the `Open points` line on Q-487".

**Evidence:** `S/a.out`, `S/b.out`, `docs/working/cycles/cycle-2026-12-21.md:198-218`

## Claim 8: Why each of the 26 reached the owner; nine held by no path rule

**Location:** DOC:138-148
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** any reader, and agents reusing the classification
**Scope:** Covers `floor` and the never line on each branch's changed paths, with misnamed review files set aside as DOC states; does not establish that each of the nine would have self-merged.

The nine are exactly Q-453, 464, 465, 466, 467, 468, 480, 490 and 491. Two notes, neither changing a count:
- Q-452's branch also changes `docs/reviews/override-log.md`, which its row does not list.
- For Q-468 and Q-483 the printed BASE is the tip itself, as appendix B warns.

**Evidence:** `S/floor.out`, `docs/dev-cycle.md` ("Self-merge never: workflows/")

## Claim 9: The quoted brief reasons; none of the twelve meets the bound; seven of nine predate it

**Location:** DOC:150-161
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** any reader, and the owner
**Scope:** Covers each brief's first committed version read against step 8's text; does not establish the entries' own merits (Q-470's entry held a real model pick, though its brief's reason is one the bound excludes).

- Q-464's brief: "the run spends the owner's model quota".
- Q-490's and Q-491's briefs: "It is not held for review by choice."
- Q-453's brief has a bare `Policy: review`.
- Q-480 was filed at 00:18 on 12-15; the bound merged at 00:58.
- Q-464, Q-466 and Q-468 do overwrite shared fact-check reports.

**Evidence:** briefs at 7536a05e, dfcea810, c32b1c9c, 84f3e83a, fcee528b, caba75bb, 259ad177, 0859857d8, 6473b5d7, c7a09232, 88770d8b; `skills/dev-cycle/SKILL.md:1113-1135`

## Claim 10: Timings of the two slips, and "nine briefs, no slip"

**Location:** DOC:162-163
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** the agent reading Q-482
**Scope:** Covers 12:57, 13:22, 15:37, the one plus eight later briefs, eight self-merge and one refused by the floor; does not establish that those briefs' finished branches will stay on free paths.

The two on the same kinds of file are `auto-approve-narrowing` (`hooks/`) and `cc-mod-check-build` (`devcontainer-config/Dockerfile`).

**Evidence:** `git log --diff-filter=A` over `docs/working/briefs/`; `docs/working/cycles/cycle-2026-12-21.md:53`

## Claim 11: Worth of the bound (17, 37, 9.3) and table 3.6

**Location:** DOC:165-176
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** any reader
**Scope:** Covers the arithmetic and the alternate readings; does not establish that all nine would have landed alone, which DOC calls a ceiling.

**Evidence:** `S/a.out`, `S/w.out`

## Claim 12: Section 4: kinds table, eight send-backs, loop picks against answers

**Location:** DOC:178-195
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** the owner and the roadmap reader
**Scope:** Covers the 39-entry sort, the review-cap subject of all eight, and the picks; does not establish that Q-384 caused the growth (tagged inferred).

- Picks named and answered: Q-449 [1]→[3], Q-459 lean [1]→[3], Q-463 [1]→[1], Q-484 [1]→[2]. That is one followed and three overruled.
- Q-448, Q-451 and Q-454 name no pick. Q-479 names one and is open, so "5 name one today" (DOC:231) is right.

**Evidence:** `docs/working/questions-archive.md`, `docs/working/questions.md` (Q-479)

## Claim 13: Section 5: overlap with the single-live-option doc

**Location:** DOC:197-202
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** any reader
**Scope:** Covers 11 of 26, the five overlapping entries, the six held by path rules, and the statement that the line cannot catch the slip; does not re-judge that doc's count (a second reader got 10, per `docs/roadmap.md:544`).

That doc says the bound "reaches 4 of the 11". DOC's five adds Q-491, filed after the bound, which "when followed" covers. It also says the line "cannot catch the slip, because for a review brief `--check` prints no floor verdict".

**Evidence:** `docs/working/research-2026-12-22-single-live-option-entries.md:10,46-71,84`

## Claim 14: Section 6.1: what each candidate would have removed

**Location:** DOC:212-236
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** any reader weighing the options
**Scope:** Covers 2b+2c = 2 (Q-470, Q-488), 2e = 1 (Q-473), their sum of 3, and rows 1, 2a, 8, 9, 16, 17, 18 and 20; does not establish owner behaviour under any of them.

- Taking 2b+2c and 2e together frees nothing more: Q-471 also changes `CLAUDE.md`, Q-486 the override log, and Q-460 decision 012.
- The reask scan printed `would-carry=0`, with Q-480 as `code-changed`.
- The Q-453 wait (111 h) is under five days, so row 20's count of 5 holds.

**Evidence:** `S/floor.out`; `scripts/approval-reask-scan.sh --since 2026-12-02` (inline)

## Claim 15: Prune table, stress test and quoted owner answers

**Location:** DOC:238-282
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** any reader
**Scope:** Covers Q-323 [2], Q-444 [2], Q-384 [1], Q-477 [1], Q-484 [2] and Q-493 [3], "asked for by hand", and the 5-of-12 and 17 figures for 12-14; does not judge the ✓/⚠ scores, which are opinion.

- Q-477 says "It is the unit you asked for by hand on 2026-12-14".
- Q-493 reads "[3] for now; this week is double usage with a free reset, we can revisit on 12/27".

**Evidence:** `docs/working/questions-archive.md`, `docs/constraints.md:3-23`

## Claim 16: The Idea "Check whether the fix discipline cut review passes" asks about this and has not been run

**Location:** DOC:290
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** the roadmap reader
**Scope:** Covers the Idea's text; does not establish that running it would reduce send-backs.

The Idea says "nothing has checked whether they did".

**Evidence:** `docs/roadmap.md:136`

## Claim 17: Section 8 back-test table and "highest value so far is 3"

**Location:** DOC:296-310
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** the agent reading the new watch
**Scope:** Covers all 21 cells at the seven digests and the Q-422/Q-424 maximum; does not establish that the bars are well chosen.

**Evidence:** `S/a.out`, `S/counts.out`, appendix C as described (inline)

## Claim 18: Appendix commands A, B and C run and do what the text says

**Location:** DOC:346-378
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** a later rerun
**Scope:** Covers A as printed and B and C built from their descriptions; does not establish behaviour at another revision.

**Evidence:** `S/a.out`, `S/floor.out`

## Claim 19: The drafted `floor` line runs; `walk` and `case` mean a failed check

**Location:** DOC:376, 406, 410
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** the agent reading Q-482
**Scope:** Covers the command from the checkout's root and the meaning of its words; does not cover the brief-file gap (Claim 1), or rules the gate applies outside `floor` (symlinks, `Paths:`).

- In a scratch repo with no default branch it printed `refused: walk`.
- `floor` sets `case` when it cannot lower-case a path. It lower-cases first, so an ordinary upper-case path does not trigger it.
- The other words are `instr`, `dot`, `cycle`, `user`, `record`, `gate`, `working`, `review`, `imported` and `below`. All are real refusals.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1009-1019`, `:1091-1108`, and `floor_why` just after

## Claim 20: Conditions 1 to 4 of the drafted watch: the commands work and the histories are right

**Location:** DOC:386-402
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** the agent reading the new watch
**Scope:** Covers the digest-commit, landing, `counts` and `git log -S` commands and the "so far" figures; does not establish the first future reading.

- All seven digests' first lines hold a `(D1 to D2)` pair.
- `git log -S` on Q-493's sentence dates it 2026-12-22.
- Note: for a sentence that has moved to the archive, the command on that file gives the archiving date, not the first-written date.

**Evidence:** `docs/working/weekly/*.md:1`, `S/counts.out`, `S/a.out`

## Claim 21: What Q-381, Q-446 and Q-482 say, and that Q-482's `rg` misses both slips

**Location:** DOC:22, 33, 246, 309, 400, 406
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** the dev cycle
**Scope:** Covers the watches' text and the two `8.` lines; does not establish the state after filing.

- The lines are `cycle-2026-12-15.md:513`, "(review: an enforcement file)", and `:784`, "(review: an enforcement file, `devcontainer-config/init-firewall.sh`)". The second is longer than DOC quotes, but the search misses it all the same.
- Q-482's window starts after the release, so "Before the window" is right for both.

**Evidence:** `docs/working/watching.md`, `docs/working/cycles/cycle-2026-12-15.md:513,784`

## Claim 22: Roadmap notes, final message and failure-pattern references

**Location:** DOC:53-59, 415-427
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** the owner and the roadmap reader
**Scope:** Covers both Idea titles, none→seven→eight, three of four, nine and two, and FP-084, 153, 176 and 212; does not establish other failure patterns that might apply.

**Evidence:** `docs/roadmap.md:112,136`, `docs/failure-patterns.md:226,295,318,354`

---

## Claims Requiring Attention

### Incorrect
None.

### Stale
None.

### Mostly Accurate
- **Claim 1** (DOC:409-411): the drafted Q-482 test does not say to leave out the brief file itself. The floor answers `refused: cycle` for it, so a literal reader clears Q-490, Q-491 and every later slip. Add the exemption. This matters most, because the watch is the doc's main deliverable.
- **Claim 2** (DOC:288): the rider rule also needs the Idea's own text to say it rides with such a unit, which [16]'s does not. "An open watch names it" becomes true only once this doc's amendment is filed.

### Unverifiable
None.

## Goal-Alignment Note

- **Success criterion, restated:** a report in the code-fact-check format, returned whole, so the research doc can be trusted on main.
- **Answered:** all six weighted areas. The tables, ratios, timings, entry lists, quoted answers and drafted commands reproduce from the data. Two sentences need a fix, one of which would stop a drafted watch from firing.
- **Out of scope:** whether "no change" is the right pick, how the bars were chosen, and the branch's own review records, which I did not open.
- **Escalate:** nothing for the owner.
- **Decisions I made:**
  - I rated Claim 1 Mostly accurate, not Incorrect, because "own working docs" can be read to include the brief, and on that reading the test works.
  - I accepted the one-reader judgments DOC labels as such where the text supports them.
  - I wrote nothing to the repo. No finding was a fabricated symbol, so the hallucination log needs no entry.
  - None of my processes is left running.
