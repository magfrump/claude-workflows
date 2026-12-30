# Code Fact-Check Report

**Commit:** 27b8024c
**Replication:** k=1 (text-only scope, decision log 100)
**Repository:** /workspace/.worktrees/wt-2026-12-29-fact-check-replicates-yield (research/fact-check-replicates-yield)
**Scope:** `git diff main...HEAD -- docs/working/` (one new file) and the messages of `git log main..HEAD`
**Checked:** 2026-12-29 (runs stamped 2026-12-30 UTC)
**Total claims checked:** 26
**Summary:** 19 verified, 5 mostly accurate, 0 stale, 1 incorrect, 1 unverifiable

DOC = `docs/working/research-2026-12-29-fact-check-replicates-yield.md`. No claim matches an entry in the first 40 lines of `docs/reviews/hallucination-patterns.md` (the part I read).

**Main result:** the headline figures hold: 11 of 29 reds, 86% of 154 claims, the savings, and the owner question. One new error: the script misses three passes that made three runs, so the table of what was counted is wrong (153 passes, not 150). With the three added, no red figure and no agreement figure on full reports moves.

**Provenance for `executed` claims.** cwd: the worktree. S = `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-fact-check-replicates-yield/fc2`. All runs exited 0 between 05:28 and 05:33 UTC on 2026-12-30, except where a row says otherwise. All probes load the DOC's own script (`S/lib.py`, the block without its last line) at 5f88b7d8.

| ID | Command | Output |
|---|---|---|
| E1 | `python3 -I S/count.py 5f88b7d8a732d8b8c99242f1f1a477951e63eae7`, diffed against the printed block | `S/out.txt`, `S/printed.txt` |
| E2 | `python3 -I S/fixed.py 5f88b7d8`: the script with a stricter file filter, and with a report that names no replication but has three run reports counted as three-run | `S/fixed.out` |
| E3 | `python3 -I S/p1.py`, `S/p2.py`: run lists per build, reports per build, unreadable cells | `S/p1.out`, `S/p2.out` |
| E4 | `python3 -I S/p9.py`: stated against computed agreement, 75 reports | `S/p9.out` |
| E5 | `python3 -I S/p5.py`, `S/p6.py`, `S/p7.py`, `S/p8.py`: reds, sources, stated counts, status notes | `S/p5.out` to `S/p8.out` |
| E6 | `timeout 300 python3 -I S/tok.py`: per-agent tokens with `loop-spend.py`'s own functions | shown in my session only, not saved |
| E7 | `python3 -I S/p10.py`, and a sorted diff of DOC at 1e7e90ca and bfcc9d97 | shown in my session only, not saved |

---

## Claim 1: "(A change to instructions or documents alone gets one run a pass, and is not in this count.)"

**Location:** `docs/working/research-2026-12-29-fact-check-replicates-yield.md:3`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers today's rule; does not establish that no text-only branch made three runs before 2026-12-28, when the rule was new.
**Legibility-target:** for-orchestrator-synthesis

Row 100 says "one fact-check run, the security critic and the API-consistency critic on each pass" (`docs/decisions/log.md:123`). The workflow says "It makes one fact-check run" (`/home/node/.claude/workflows/review-fix-loop.md:81`).

**Evidence:** `docs/decisions/log.md:123`, `/home/node/.claude/workflows/review-fix-loop.md:79-85`

---

## Claim 2: "11 of the 29 were found by one run only, 4 by two, 14 by all three … about 9 … about 4"; "three reds in ten … one in eight"; "seven of the eleven single-run reds had no other reviewer"

**Location:** `docs/working/research-2026-12-29-fact-check-replicates-yield.md:9`, `:72-74`, `:123`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the counts, the averages and each red's Source cell; does not establish what a run would find on a repeat, or defects that all three missed.
**Legibility-target:** for-orchestrator-synthesis

The output reads `29 rows: 1 run 11, 2 runs 4, 3 runs 14; missed by one run 8.7 (30%), by two 3.7 (13%)` (DOC `:459`). I read the Source cells of all 29 (E5). None of the 15 marked "no other reviewer" names one, and all 14 others do. The figures are the same with the three missing passes added (E2).

**Evidence:** E1, E2, E5; `S/p5.out`

---

## Claim 3: "Other reviewers … also named 4 of those 11, and 2 of the 4 that two runs found. If they would have found every red they named unaided, the averages fall to about 5 and about 2."

**Location:** `docs/working/research-2026-12-29-fact-check-replicates-yield.md:10`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the counts and the conditional averages; does not establish that the reviewers would have found those reds alone (the DOC says so at `:79`).
**Legibility-target:** for-orchestrator-synthesis

The output has `critic too 14 rows: 1 run 4, 2 runs 2, 3 runs 8` and `no critic 15 rows … 5.3 (36%), by two 2.3 (16%)` (DOC `:460-461`).

**Evidence:** E1; `S/out.txt`

---

## Claim 4: The amber figures: "Among 721 amber findings … 33% … 12%", the amber table rows, and "568 from one-run passes"

**Location:** `docs/working/research-2026-12-29-fact-check-replicates-yield.md:11`, `:75-77`, `:82`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers two sources of miscounted ambers; does not re-read all 721 rows (I sampled 60 of the 397 that state their runs).
**Legibility-target:** for-author

The printed figures match the output. Two small errors sit under them:

- **Four rows count a severity, not who reported.** The DOC counts a run as reporting when its verdict "was anything but Verified" (`:68`). `stated()` takes the first "1 of 3" it meets: `m = re.search(r'\b(1|2|one|two) ?(?:of|/) ?(?:3|three)\b', s, re.I)` (`:339`; excerpt ends `:339`, `stated()` continues to `:348`, read). Three rows say all three runs reported but count as one run:
  - A16 of `2026-12-15-feat-answers-file-range-line`: "Incorrect in 1 of 3 runs, Mostly Accurate in 2"
  - A22 of the same rubric
  - A9 of `2026-12-25-push-rule-in-workflows`

  A21 of the first rubric ("2 of 3 Incorrect") counts as two. In all four, the matched claim gives three runs.
- **Three missed passes** (claim 6): 12 of the 568 "one-run" ambers came from three-run passes, and four more rows get a number.

With the four rows corrected, the split is 258, 181 and 282, and one run misses 32% where the DOC says 33%. Two runs still miss 12%. The precise version is "about a third". "Misses are, if anything, undercounted" (`:84`) does not hold for these four rows, which overcount.

**Evidence:** E2, E5; `S/p7.out`, `S/p8.out`, `S/fixed.out`

---

## Claim 5: "The reopening condition of decision-log row 63 is not met … 90% … 86% over 154 claims", with every figure under "Row 63's figure" and "For the dev cycle" item 1

**Location:** `docs/working/research-2026-12-29-fact-check-replicates-yield.md:12`, `:54-64`, `:477`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers row 63's text, the blame rule, "last pass", the spread and all three ways of counting; does not establish which way of counting row 63 meant.
**Legibility-target:** for-orchestrator-synthesis

- **The condition:** row 63 says "if final-pass replicate agreement on untouched code stays ≥90% over ≥20 claims" (`docs/decisions/log.md:86`).
- **The figures:** 132/154, 127/172 and 118/132, all under 90%. The six 100% builds and the six from 67% to 82% are in the SPREAD line (DOC `:450`).
- **Blame rule:** I read `state()` whole (`:253-275`). A claim in a file that no commit of the build changed counts as untouched before its line is looked at (`if q not in changed: st.append('untouched'); continue`, `:267`). That could let a claim with no line number in. It lets in none: all 154 have a line.
- **Last pass:** in 50 of 51 builds the last full report is also the build's last report. In `feat/answers-file-range-line` a later part report exists, which "the last full report" allows.
- **The three missing passes** have no full report, so none of these figures moves (E2).

**Evidence:** E1, E2, E5; `S/p5.out`, `S/p7.out`

---

## Claim 6: "passes with three runs | 150, in 96 builds"; "part … 63: 568 claims"; "no verdict line per claim … 12"; "33 older versions of a report on the same commit"

**Location:** `docs/working/research-2026-12-29-fact-check-replicates-yield.md:25-30`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers which merged reports the script takes as three-run fact-check reports; does not change the full reports (75, 51 builds, 2,418 claims), the 102 builds or the 278 commits, which hold.
**Legibility-target:** for-author

These are the script's own numbers, but three merged three-run reports are not in them:

- **8f66744 (`fix/fact-check-report-names`).** The filter is `if 'fact-check-report' not in f or 'submitted' in f: continue` (`:232`). That branch's name contains the words, so `security-review-2026-12-14-fix-fact-check-report-names.md` passes as a report. It then replaces the real `k=3` one for the same commit. The real one is a part report with 20 claims.
- **3dd981f (`feat/guard-pass-scratch-files`) and 2299e1f (`feat/guard-refuse-by-mode`).** Their headers have no `Replication:` line, so `r['k3'] = r['rep'].startswith('k=3')` (`:243`) is false. They read "**Runs:** three independent runs on one commit" and "# Code Fact-Check Report (merged, 3 replicates)". Neither has per-claim verdict lines.

| | DOC | With the three |
|---|---|---|
| Passes with three runs | 150 in 96 builds | 153 in 99 |
| Part reports | 63, 568 claims | 64, 588 claims |
| No verdict line per claim | 12 | 14 |
| Older versions of a report | 33 | 27 (six of the 33 are other reviewers' files) |
| Agreement in part reports (`:31`) | 58% | 59% |

The by-claim table (`:88-93`) moves too: Incorrect 157 to 160, Mostly accurate 717 to 721. Its percentages stay the same. Fix the filter and the `k3` test and reprint, or name the three reports as missed.

**Evidence:** E2; `S/fixed.out` against `S/out.txt`; `S/p3.out` ("empty replication")

---

## Claim 7: "Full or part is decided by size: at least 75% …"; "Agreement uses the full reports only"; "one stale copy of another build's report"

**Location:** `docs/working/research-2026-12-29-fact-check-replicates-yield.md:30-32`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the rule as coded and its use; does not establish that 75% is the right cut.
**Legibility-target:** for-orchestrator-synthesis

The code is `'full' if n >= .75 * (mid or T or 999) and n >= .75 * T else 'part'` (`:250`), where `mid` is the middle run report's claim count and `T` the header's total. The three AGREE sets for Row 63 loop over `full` only (`:396`).

**Evidence:** E1

---

## Claim 8: "The rubrics … record 217 passes of three runs, with a list that a later day's rubric repeats counted once. For about 70 of them no merged report was found"

**Location:** `docs/working/research-2026-12-29-fact-check-replicates-yield.md:33`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every build with two or more run lists, and every list with a number other than 1 or 3; does not establish the runs of a pass whose rubric is wrong.
**Legibility-target:** for-author

- **The drop rule drops only repeats.** It fires 13 times: 12 on a rubric of the same unit under a new date or name, one on `feat-cc-mod-check` against `cc-mod-check-build`. Both of those describe the same passes, at c819b753 and 27c2635a. No repeat is left in, across builds or within one.
- **It misses two passes.** `code-review-rubric-2026-12-22-fix-refused-range-line-conflict.md` reads `Fact-check runs: 7`. That is a running total (earlier versions read 1, then 4), so it stands for 1, 3, 3. `v.count(3)` (`:417`) finds none. Both passes have a merged `k=3` report, dc0a1cb and 9e19b98.
- **The precise figure is 219.** Without a report: 219 less 153 is 66, so "about 70" holds.

**Evidence:** E3; `S/p1.out`, `S/p2.out`, `S/p3.out`

---

## Claim 9: The two agreement tables; "445 claims have such a mark"; "A cell that holds no readable verdict counts as skipped"

**Location:** `docs/working/research-2026-12-29-fact-check-replicates-yield.md:38-52`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the parsing of every verdict cell in full and part reports and the sums; does not establish that each merged report copied its runs' verdicts rightly.
**Legibility-target:** for-orchestrator-synthesis

- Every figure matches the output.
- `main()` turns an unreadable cell into a skipped one: `c['v'] = {i: None if v == 'odd' else v …}` (`:389`).
- Every claim's line gave all three runs, and only three cells could not be read (claim 22).

**Evidence:** E1, E3; `S/p2.out` ("odd cells")

---

## Claim 10: "The rubrics hold 71 reds and 1,991 ambers, after 78 copies …", the reds left out (27, 10, 3, 1, 1), 481 and 221 ambers left out, and "397 … The other 324"

**Location:** `docs/working/research-2026-12-29-fact-check-replicates-yield.md:81-83`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the sums and the reason for each of the 42 reds left out; the 568 one-run ambers, and the small shifts of 221 and 397 (to 229 and 401) once the missing passes are added, are in claims 4 and 6.
**Legibility-target:** for-orchestrator-synthesis

26 + 1 + 10 + 3 + 1 + 1 = 42, and 71 less 42 is 29. The Source cells of the 42 fit their reasons. The `merge-entry-open-points` rubric says "two of three fact-check runs reported, one hung".

**Evidence:** E1, E2, E5; `S/p5.out` ("excluded reds")

---

## Claim 11: "All 29 reds were read by hand; the script's output names the hand only where the reading set the number"; the values in `HAND`

**Location:** `docs/working/research-2026-12-29-fact-check-replicates-yield.md:83`, `:357-362`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the hand values against rubrics and run reports; does not establish that a person or agent read the other reds, which no record shows.
**Legibility-target:** for-orchestrator-synthesis

- **`loop-spend-approval` R1 = 3:** the merged report says "r1=Mostly accurate (its 19b) · r2=Mostly accurate (its 13b) · r3=Incorrect".
- **`loop-spend-count` R1 = 2:** claim 2 is `r1=— · r2=Incorrect · r3=Incorrect`; claim 9 is `r1=Verified`, then two non-Verified. Claim 12, which made the match say three, is about unknown log shapes.
- **`spend-figures-one-meaning` R2 = 2:** r3's layout L2 and r1's layout G are the same case, and both runs report it.
- **`questions-feedback-guard` R6 = 3:** "replicates 1 and 2 Incorrect, 3 Mostly accurate".
- **`reader-test-high-stakes` R4 to R7 = 3:** each Source names three claim numbers at k=3, and R7 gives one per run ("fc1 … fc2 … fc3").
- **`auto-approve-narrowing` R4 = 1** is not hand-set. In the run reports at 0a88f681, only r3 found that a silent git makes the hook trust the folder's own key. r1 judged the same sentence Mostly accurate for another reason.

**Evidence:** E5; `S/p6.out`, `S/p8.out`; `git show 0a88f681:docs/reviews/code-fact-check-report-r{1,2,3}-2026-12-22-auto-approve-narrowing.md`

---

## Claim 12: "What the pass would have missed lies between the "no other reviewer" row and the total. A later pass or a test might still have caught some of it."

**Location:** `docs/working/research-2026-12-29-fact-check-replicates-yield.md:79`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the bound for findings that these runs reported; does not cover defects that all three missed (the DOC says so at `:15`).
**Legibility-target:** for-orchestrator-synthesis

The low end assumes the other reviewers find all they named, the high end none of it (paraphrased — no quote available because this is a logical bound, not code).

**Evidence:** `docs/working/research-2026-12-29-fact-check-replicates-yield.md:72-79`

---

## Claim 13: "Of the 157 Incorrect claims, 90 were called Incorrect by one run only; in most of those another run saw the problem and rated it lower. With one run, 45% … with two, 19%."

**Location:** `docs/working/research-2026-12-29-fact-check-replicates-yield.md:86-95`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the script's set of reports and the table's match with the output; the 24 claims of the missing part report are in claim 6.
**Legibility-target:** for-orchestrator-synthesis

In 53 of the 90 (59%), at least one other run gave a verdict other than Verified.

**Evidence:** E1, E7

---

## Claim 14: The table of eleven reds that one run found; "Most are false-pass faults"; "In both reds of `memory-review-large-diff`, the merged report says the run that found it had tried something the other two did not"

**Location:** `docs/working/research-2026-12-29-fact-check-replicates-yield.md:97-113`
**Type:** Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the rows, the "other reviewer" column, and the merged report's sentence for R4; for R3 I did not find that sentence in the merged report at 70bc3ec8, only in the rubric row's source ("fact-check r1 10, 12").
**Legibility-target:** for-orchestrator-synthesis

- **R4:** "r2 found both Incorrect claims by trying something the other two did not: a `head` that fails" (merged report at 5404332f, "Verdict stability").
- **"Most":** by my reading at least six of the eleven are a check, test or report that said all was well (test-run-resume R4, prefilter R4 to R6, reprobe R2, memory R3). The two baseline reds and memory R4 are guards that let something through.

**Evidence:** E5; `S/p5.out`; `git show 5404332f:docs/reviews/code-fact-check-report-2026-12-29-memory-review-large-diff.md`

---

## Claim 15: "No rubric has a field for a verdict later refuted. A word search … found no case."

**Location:** `docs/working/research-2026-12-29-fact-check-replicates-yield.md:117`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the Status and Author-note cells of the rows with a fact-check source, with my own word list; the DOC's exact list is not printed.
**Legibility-target:** for-orchestrator-synthesis

One row hits: A3 of `2026-12-23-parallel-shellcheck`, "wording … was wrong". There the finding was right and the text was wrong, so it is no refuted verdict.

**Evidence:** E5; `S/p7.out` ("refuted words")

---

## Claim 16: "232 of 261 ambers against 248 of 278, 89% each"; "All 11 single-run reds were fixed (the script says 10 of 11, because one row reads "Carried" and names the fix commit)"; the 29 notes

**Location:** `docs/working/research-2026-12-29-fact-check-replicates-yield.md:119`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the counts, the Carried row and all 29 notes; does not establish that each recorded fix works.
**Legibility-target:** for-orchestrator-synthesis

The row is R6 of `2026-12-14-feat-override-log-prefilter`: "Carried: … reviewed there at k=3 under Q-463 [1] (fix 36a87982)". The later rubric marks it "Fixed: 36a87982". The 29 notes acknowledge, defer or accept as immutable, and none calls the finding false.

**Evidence:** E1, E5, E7; `S/p7.out`

---

## Claim 17: "11.52M weighted tokens, 0.39M to 0.67M each"; "eight passes made three runs"; the savings table (3.8M, 9%; 7.7M, 18%)

**Location:** `docs/working/research-2026-12-29-fact-check-replicates-yield.md:13`, `:125-131`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers this machine's logs for the seven builds and the arithmetic; does not cover passes that a missed finding would have added.
**Legibility-target:** for-orchestrator-synthesis

- The seven builds sum to 43.78M (7.36, 3.36, 4.79, 10.18, 9.83, 6.44, 1.82).
- The 24 agents sum to 11.522M, from 0.391M to 0.674M, mean 0.480M.
- One third is 3.84M (8.8%), two thirds 7.68M (17.5%).

**Evidence:** E6; `scripts/loop-spend.py:200-323`

---

## Claim 18: "At 0.48M a run, one run fewer in all 217 recorded three-run passes would have saved about 104M tokens, or 28M to 45M for each red that the pass would have missed."

**Location:** `docs/working/research-2026-12-29-fact-check-replicates-yield.md:133`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the arithmetic on the DOC's inputs; 219 passes (claim 8) would give 105M and the same range. It does not establish that 0.48M fits passes before 2026-12-29.
**Legibility-target:** for-orchestrator-synthesis

217 × 0.48 = 104.2. Divided by 3.7 and by 2.3, that is 28.2 and 45.3. With the unrounded 11/3 and 7/3 it is 28.4 and 44.6.

**Evidence:** E6 (arithmetic in the same session)

---

## Claim 19: "S7 … allows a cut in the review pipeline only when it loses no findings by construction or passes a measured check."

**Location:** `docs/working/research-2026-12-29-fact-check-replicates-yield.md:135`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the wording; does not judge whether this count is the check S7 intends.
**Legibility-target:** for-orchestrator-synthesis

S7: "a cost cut in the review pipeline is recall-neutral by construction or gated on a measured recall check" (`docs/constraints.md:27`).

**Evidence:** `docs/constraints.md:27`

---

## Claim 20: "The script takes about 15 seconds"; "run `python3 -I count.py …`"; "It reads git only"; "Its output, without the list of the 29 reds"; the five reports read by hand; "188 of 213 (88%) … averages 1.98 and 1.93"

**Location:** `docs/working/research-2026-12-29-fact-check-replicates-yield.md:143-147`, `:172`, `:434-473`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the printed block, the five reports' stated features and the comparison; does not establish that the five were read line by line.
**Legibility-target:** for-orchestrator-synthesis

- The run took 18.2 s with other work on the machine. Its output, less the RED lines, is identical to the printed block.
- fe2dd03 has 37 claims, 15 judged by one run, and cells such as `Stale (claim 1)`.
- 3fa1b1b lists 8 claims and its header says 28.
- The averages are 1.977 (stated) and 1.934 (matched), with 17 differences one way and 8 the other.

**Evidence:** E1, E5, E7

---

## Claim 21: "All 75 full reports against the agreement they state themselves …: 71 match. Most of them count a claim that one run judged as agreed. The other four (1163216, 3147a00, 3700664, e347e3d) differ by one or two claims."

**Location:** `docs/working/research-2026-12-29-fact-check-replicates-yield.md:146`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all 75 stated figures against the script's per-claim verdicts; does not establish how the author's own check, which is not printed, counted.
**Legibility-target:** for-author

I get 72 that match and three that differ.

- **e347e3d matches.** It states "23 in full agreement among the replicates that reported them, 7 not", and names claims 12, 14, 15, 16, 19, 25 and 30. The script's verdicts give the same seven, and 21 agreed plus 2 judged by one run is 23.
- **The three that differ:**
  - 1163216: 23 clusters stated, 22 in the report; 8 disputed against 7
  - 3700664: 16 agreed against 17
  - 3147a00: 28 of 34 against 28 of 32
- **"Most of them"** holds narrowly. About 36 of the 72 count a one-run claim as agreed, about 8 do not, and the rest have no such claim. "Most of those that have such a claim" is exact.

**Evidence:** E4; `S/p9.out`

---

## Claim 22: What the reads changed (3fa1b1b; 10 red rows; 158 of 181 to 132 of 154); "three cells in e347e3d point to another claim in place of a verdict and count as skipped"

**Location:** `docs/working/research-2026-12-29-fact-check-replicates-yield.md:150-156`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the 10 changed rows, the three cells and today's 132 of 154; I did not re-derive the earlier 158 of 181.
**Legibility-target:** for-orchestrator-synthesis

The cells are claim 9, r2 and r3 ("covered in the claim above"), and claim 16, r2 ("same problem noted under its 11a"). The output says `'red changed by hand': 10`.

**Evidence:** E1, E3; `S/p2.out`

---

## Claim 23: "24 matched ambers, picked at random: each was matched to a claim about the same text"; "No review was run and no model was called to classify findings. The build agent read the reds and the samples itself."

**Location:** `docs/working/research-2026-12-29-fact-check-replicates-yield.md:148`, `:161`
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers whether a record shows these acts; does not suggest that they did not happen.
**Legibility-target:** for-orchestrator-synthesis

The 24 rows are not named, and no committed record shows the reading (paraphrased — no quote available because the claim is about work that left no artifact). A list of the 24 row IDs would settle the first part.

**Evidence:** `docs/working/research-2026-12-29-fact-check-replicates-yield.md:148`

---

## Claim 24: "Failure-pattern grep: FP-083, FP-088", as glossed

**Location:** `docs/working/research-2026-12-29-fact-check-replicates-yield.md:165-168`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the two entries; "matched by their `Commit:` line here, not by name alone" is true, but the name filter before it let six other files in (claim 6).
**Legibility-target:** for-orchestrator-synthesis

"symptom:stale-replicate-matched-by-bare-glob" (`docs/failure-patterns.md:226`) and "symptom:unanimity-overstated-across-families-and-replicates … fix:fix-the-denominator" (`:231`).

**Evidence:** `docs/failure-patterns.md:226`, `docs/failure-patterns.md:231`

---

## Claim 25: The owner question, every sentence, with its lead-in on Q-087 and item 3 on middle passes

**Location:** `docs/working/research-2026-12-29-fact-check-replicates-yield.md:478-496`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each figure, the September decision, the text-only exception, the ranges, the savings and S7; does not judge the recommendation.
**Legibility-target:** for-orchestrator-synthesis

- **September:** "Answered 2026-09-28: [2] k=3 on the final pass", at "~+300k tokens per loop" (`docs/working/questions-archive.md:2055-2065`). "For the last pass" is the right scope, and the question says that its answer also covers middle passes.
- **"Most of those were checks that said all was well":** holds (claim 14).
- **Ranges:** 2.3 to 3.7 and 5.3 to 8.7, rounded to 2 to 4 and 5 to 9. The question states the low end's assumption and what the count cannot see.
- **Savings:** 9%, 18%, and 11.5M of 43.8M (claim 17).
- **Middle passes:** three of the eight had a third pass after them. Over all run lists, 61 of the 88 whose second pass made three runs have a third, so "usually" holds. One run in those three saves 3 × 2 × 0.48 = 2.9M.
- I found no sentence that would lead the owner to a conclusion the data does not support. The errors in claims 4, 6, 8 and 21 do not reach the question.

**Evidence:** E1, E5, E6; `S/p8.out`; `docs/decisions/log.md:86`, `docs/decisions/log.md:123`

---

## Claim 26: The four commit messages

**Location:** commits 1e7e90ca, bfcc9d97, f540145e, 27b8024c
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each factual sentence; the messages are history, so no edit is needed.
**Legibility-target:** for-author

- **1e7e90ca:** "Reads 150 three-run review passes" is what the script reads; 153 exist (claim 6).
- **bfcc9d97:** "order only" holds. The two versions have the same lines when sorted.
- **f540145e:** "it is 217, not 228" is short by two (claim 8), and this part carries the verdict. The four-column table and the limits are in the text.
- **27b8024c:** "seven Must Address and nine Consider items, no Must Fix" matches the rubric. Of the nine, C6 is Won't-Fix and C7 is open, so "fixes in f540145e" covers the other 14.

**Evidence:** E2, E3, E7; `docs/reviews/code-review-rubric-2026-12-29-fact-check-replicates-yield.md`

---

## Claims Requiring Attention

### Incorrect
- **Claim 6** (`docs/working/research-2026-12-29-fact-check-replicates-yield.md:25-30`): the script misses three merged three-run reports. It is 153 passes in 99 builds, 64 part reports with 588 claims, 14 with no verdict lines, and 27 older versions. No red figure and no full-report agreement figure moves.

### Stale
None.

### Mostly Accurate
- **Claim 4** (`docs/working/research-2026-12-29-fact-check-replicates-yield.md:11`, `:75-77`, `:82`): four ambers count a severity as the number of runs. One run misses 32%, not 33%.
- **Claim 8** (`docs/working/research-2026-12-29-fact-check-replicates-yield.md:33`): 219 passes, not 217. One rubric writes its list as the sum "7".
- **Claim 21** (`docs/working/research-2026-12-29-fact-check-replicates-yield.md:146`): 72 match and three differ; e347e3d matches.
- **Claim 26** (commit f540145e): "217, not 228" is short by two; no edit is possible.

### Unverifiable
- **Claim 23** (`docs/working/research-2026-12-29-fact-check-replicates-yield.md:148`, `:161`): name the 24 sampled rows to make it checkable.

## Escalations

- **orchestrator:** claim 6 is a wrong count in the delivered table, but it changes no conclusion and nothing in the owner question. A fix in the script (`:232`, `:243`) means reprinting the output and changing the amber, part-report and by-claim figures; `S/fixed.out` has those values. The smaller fix is one sentence that names the three missed reports and the rubric that reads "7".
- **orchestrator:** if the script is changed, fix the four ambers of claim 4 in the same edit, since both move the amber row.
- **security-reviewer, api-consistency-reviewer:** nothing.

No Incorrect verdict here is a fabricated symbol or behaviour, so the hallucination log needs no entry.

## Goal-Alignment Note
- Success criterion (restated verbatim): Every checkable claim in the changed text has a verdict backed by evidence a reader can re-check.
- Answered: all six items of the brief. The script reproduces its output. The text changed since pass 1, the owner question, the definitions and parsing, the hand-set values and the commit messages each have a verdict.
- Out of scope: whether three runs is the right choice; re-reading all 721 ambers (60 of the 397 that state their runs were sampled, plus every row whose two numbers disagree); the earlier figure 158 of 181. E6 and E7 were shown in my session and not saved to a file.
- Escalate: claim 6 to the orchestrator, with claims 4, 8 and 21 as small corrections to the same section of figures.
