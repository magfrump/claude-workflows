# Code Fact-Check Report

**Commit:** 752f7855
**Replication:** k=1 (text-only scope, decision log 100)
**Repository:** /workspace/.worktrees/wt-2026-12-29-fact-check-replicates-yield (research/fact-check-replicates-yield)
**Scope:** `git diff main...HEAD -- docs/working/` (one new file) and the messages of `git log main..HEAD`
**Checked:** 2026-12-29 (local time, UTC-8)
**Total claims checked:** 19
**Summary:** 15 verified, 3 mostly accurate, 0 stale, 0 incorrect, 1 unverifiable

DOC = `docs/working/research-2026-12-29-fact-check-replicates-yield.md`. No claim matches an entry in `docs/reviews/hallucination-patterns.md`.

**Main result:** the script reproduces its printed output exactly, and every figure edited since pass 2 matches it. I found no old figure left behind. There are three things to tighten, and none of them moves a red figure, an agreement figure or a rounded total percentage:
- 16 ambers come from passes where only two runs reported (claim 5).
- One amber still counts a severity as a number of runs (claim 6).
- The owner question gives 45% and 19% as faults "seen but rated lower", but about half of each was not seen at all (claim 16).

**Provenance for `executed` claims.** cwd: the worktree. S = `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-fact-check-replicates-yield/fc3`. All commands exited 0 between 21:39 and 21:44 -08:00 on 2026-12-29. Probes load the DOC's own script (`S/lib.py`, the block without its last line) at 5f88b7d8.

| ID | Command | Output |
|---|---|---|
| E1 | `timeout 300 python3 -I S/count.py 5f88b7d8a732d8b8c99242f1f1a477951e63eae7`, less its `  RED k=` lines, diffed against the printed block (identical) | `S/out.txt`, `S/exp.txt` |
| E2 | `python3 -I S/a.py`: files the filter drops, headers with no run count, reports with no verdict lines | terminal only |
| E3 | `python3 -I S/b.py`: skipped cells, missing reports, unusual run lists | `S/b.out` |
| E4 | `python3 -I S/c.py`: the 24 sampled rows, and every row that states its runs | `S/c.out` |
| E5 | `python3 -I S/d.py`, `S/e.py`: what the severity rule changes, rows from two-run passes | `S/d.out`, `S/e.out` |
| E6 | `python3 -I S/f.py`: the 11 reds, the 29 notes, the refuted-word search | `S/f.out` |
| E7 | `python3 -I S/g.py`, `S/h.py`: stated agreement, hand-read reports, second passes | `S/g.out`, `S/h.out` |
| E8 | `PYTHONDONTWRITEBYTECODE=1 timeout 400 python3 -I S/../fc2/tok.py`: pass 2's script, which I read first; it uses `scripts/loop-spend.py`'s own functions | `S/tok.out` |

---

## Claim 1: "29 red findings … 11 of the 29 were found by one run only, 4 by two, 14 by all three … about 9 … about 4"; "named 4 of those 11, and 2 of the 4 … about 5 and about 2"; the red table rows

**Location:** `docs/working/research-2026-12-29-fact-check-replicates-yield.md:9-10`, `:73-75`, `:124`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the counts, averages and conditional low end; does not establish what a repeat run would find, or that the other reviewers would have found those reds unaided.
**Legibility-target:** for-orchestrator-synthesis

The output reads `29 rows: 1 run 11, 2 runs 4, 3 runs 14; missed by one run 8.7 (30%), by two 3.7 (13%)` and `15 rows: 1 run 7, 2 runs 2, 3 runs 6; … 5.3 (36%), by two 2.3 (16%)` (DOC `:462-463`). No counted red comes from a two-run pass.

**Evidence:** E1, E5; `S/out.txt`

---

## Claim 2: "153, in 99 builds"; "75, in 51 builds: 2,418 claims"; "64: 588 claims"; "14"; "27 older versions"; "59%"

**Location:** `docs/working/research-2026-12-29-fact-check-replicates-yield.md:23-32`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers which merged reports count as three-run reports after the filter change; does not establish that 75% is the right cut between full and part.
**Legibility-target:** for-orchestrator-synthesis

- **Report filter** (`if not f.startswith('code-fact-check-report') or 'submitted' in f: continue`, `:233`). It drops nine file versions that hold the words: three submitted-claims reports, and six reviews or rubrics of `fix/fact-check-report-names`. All nine are rightly out.
- **Three-run test** (`r['rep'].startswith('k=3') or not r['rep'] and len(r['nrepl']) == 3`, `:244`). It adds exactly 3dd981f and 2299e1f.
- **Five other reports have no `Replication:` line and stay out:** ce4da07, a4b6d30, be3cc29, 0c8fab1 and 1f45a2b. Each is the pass its rubric lists as 1. For example, ce4da07 says "review pass 3 (`--loop-pass`)" and its list reads `1, 3, 1, …`.

**Evidence:** E1, E2, E3

---

## Claim 3: "The rubrics … record 219 passes of three runs … For about 70 of them no merged report was found"

**Location:** `docs/working/research-2026-12-29-fact-check-replicates-yield.md:33`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the run lists as the rubrics write them; one of the 219 (pass 1 of `questions-feedback-guard`) was three runs on three separate areas, not on one text.
**Legibility-target:** for-orchestrator-synthesis

Counted build by build, 66 of the 219 have no report. The replacement of `7` by `1, 3, 3` (`:417`) touches one rubric only, `refused-range-line-conflict`. Its two three-run reports, dc0a1cb and 9e19b98, exist.

**Evidence:** E1, E3; `S/b.out`

---

## Claim 4: The agreement tables, way d ("how the code-review skill defines the rate"), and "Row 63's condition is not met … by all four ways of counting"

**Location:** `docs/working/research-2026-12-29-fact-check-replicates-yield.md:12`, `:38-65`, `:480`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the parsing, the sums, way d against the skill's text and row 63's wording; does not establish which way of counting row 63 meant.
**Legibility-target:** for-orchestrator-synthesis

- **Way d:** the skill asks for "total clusters, clusters where all reporting replicates agreed … and the resulting agreement rate" (`/home/node/.claude/skills/code-review/SKILL.md:722-724`). A claim that one run judged is then agreed and stays in the total. The code does this: `pct(sum(a) + len(cl) - len(a), len(cl))` (`:386`, the last line of `agree()`, read whole).
- **Row 63:** "if final-pass replicate agreement on untouched code stays ≥90% over ≥20 claims" (`docs/decisions/log.md:86`). The four figures are 132/154, 127/172, 118/132 and 150/172, all under 90%.
- **Untouched claims:** all 172 code claims, and all 454 with documents included, carry a line number. The shortcut for files that no commit changed therefore lets in no claim without a line.
- **Nearest figure:** 305/338 is 90.2%.

**Evidence:** E1, E3

---

## Claim 5: "Among 725 amber findings (should be addressed), one run would have missed 32% and two runs 12%"; the amber rows; "Left out of the ambers: 556 …, 481 …, and 229"

**Location:** `docs/working/research-2026-12-29-fact-check-replicates-yield.md:11`, `:76-78`, `:82-83`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the printed figures and which passes the 725 rows come from; the two rounded total percentages hold either way.
**Legibility-target:** for-author

The figures match the output. But 16 of the 725 ambers come from passes where only two runs reported. The doc leaves out a red for exactly that reason: "1 from a pass where a run hung and only two reported" (`:82`). The ambers of the same pass are counted, and the text does not say so.

| Rubric | Rows | What the rubric says |
|---|---|---|
| `2026-12-22-merge-entry-open-points` | A11 to A14 | "two of three fact-check runs reported, one hung" (line 10) |
| `2026-12-22-dev-cycle-skill-split-design` | A17 to A25 | "Two of its three fact-checks reported" (line 10) |
| `2026-12-25-loop-wrong-brief-stop` | A11 to A13 | `Fact-check runs: 1, 2, 3`; the rows cite r1 and r2 of pass 2 |

The cause is that `single` (`:355`) tests only for a pass listed as 1: `rl[int(m.group(1)) - 1] == 1`. Five of the 16 count as one run and eleven as two. Without them there are 709 ambers (254, 170, 285): one run misses 31.9% and two miss 11.9%, so 32% and 12% stand.

To fix it, drop the 16 and reprint, or say in `:83` that 16 ambers from three two-run passes are included and move neither percentage.

**Evidence:** E5; `S/d.out` ("exactly two runs"), `S/e.out`

---

## Claim 6: "397 of the 725 ambers say it themselves ("r1 and r3", "2 of 3"). The other 328 were matched"; the severity rule in `stated()`

**Location:** `docs/working/research-2026-12-29-fact-check-replicates-yield.md:84`, `:336-351`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers what the new rule changes, and the stated rows whose cells pair a severity with a count or run name; does not re-read all 397 rows.
**Legibility-target:** for-author

The rule drops nothing it should not. It changes exactly four rows (A16, A21 and A22 of `answers-file-range-line`, A9 of `push-rule-in-workflows`), and each is then matched to a claim that all three runs reported.

It misses one row of the same kind: A23 of `2026-11-26-feat-code-review-every-pass`. Its Severity reads "Stale (one replicate), Mostly accurate (two)" (line 97), so all three runs reported it. The later test `\bone (run|replicate)\b` (`:344`) returns 1. The precise split is 258, 181 and 286, and the percentages do not move. With claim 5's 16 rows also out, it is 253, 170 and 286 of 709, still 32% and 12%.

**Evidence:** E4, E5; `S/d.out` ("sev rule changes")

---

## Claim 7: "The rubrics hold 71 reds and 1,991 ambers, after 78 copies …"; the reds left out (27, 10, 3, 1, 1); "3 from a pass that gave each run its own files"

**Location:** `docs/working/research-2026-12-29-fact-check-replicates-yield.md:82`, `:154`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the sums and the split-files exclusion; does not re-derive each of the 27 one-run reds.
**Legibility-target:** for-orchestrator-synthesis

- 27 + 10 + 3 + 1 + 1 = 42, and 71 less 42 is 29.
- The split-files exclusion is right, and it does not reach that build's ambers. Pass 1 ran "three runs, one per code area". The 16 counted ambers (A36 to A51) come from pass 3, "Three code-fact-check replicates on one brief" (`docs/reviews/code-review-rubric-2026-11-26-questions-feedback-guard-review-fix-loop.md:30`).

**Evidence:** E1, E5; `S/e.out`

---

## Claim 8: The by-claim table (160, 77, 721, 156) and "Of the 160 Incorrect claims, 92 were called Incorrect by one run only; in most of those another run saw the problem and rated it lower. With one run, 45% … and with two, 19%."

**Location:** `docs/working/research-2026-12-29-fact-check-replicates-yield.md:87-96`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the figures against the output; a run that skipped a claim counts as not reporting it, which the table does not say.
**Legibility-target:** for-orchestrator-synthesis

All four rows match DOC `:454-458`. In 53 of the 92, another run gave a verdict other than Verified. In the 160 Incorrect claims, the 117 cells that did not report are 68 Verified and 49 skipped.

**Evidence:** E1, E3; `S/b.out`

---

## Claim 9: The table of eleven reds that one run found; "Most are false-pass faults"; "In both reds of `memory-review-large-diff`, the merged report says the run that found it had tried something the other two did not"

**Location:** `docs/working/research-2026-12-29-fact-check-replicates-yield.md:98-114`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each row's file, description and "other reviewer" cell against its rubric row, and both merged reports; "most" rests on my reading of the rows.
**Legibility-target:** for-orchestrator-synthesis

- **R3:** "r1 found the three Incorrect claims by running the launcher with a line changed … r2 and r3 read those tests against their names" (merged report at 7794c8f).
- **R4:** "r2 found both Incorrect claims by trying something the other two did not: a `head` that fails" (merged report at 5404332f).
- **"Most":** at least six of the eleven are a check, test or report that said all was well: test-run-resume R4, prefilter R4 to R6, reprobe R2 and memory R3.

**Evidence:** E6, E7; `S/f.out`, `S/g.out`

---

## Claim 10: "The records do not say … found no case"; "230 of 259 ambers, 89%, against 252 of 285, 88%"; "All 11 single-run reds were fixed"; the 29 notes

**Location:** `docs/working/research-2026-12-29-fact-check-replicates-yield.md:118-120`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the counts, the "Carried" row and the notes, with my own word list for the search; does not establish that each fix works.
**Legibility-target:** for-orchestrator-synthesis

- The one search hit (A3 of `parallel-shellcheck`) says the text was wrong, not the finding.
- R6 of the prefilter reads "Carried: … (fix 36a87982)".
- The 29 unfixed ambers are acknowledged, deferred, open at the cap or accepted as immutable. None calls the finding false.

**Evidence:** E1, E6; `S/f.out`

---

## Claim 11: "eight passes made three runs … 11.52M weighted tokens, 0.39M to 0.67M each"; the savings (3.8M, 9%; 7.7M, 18%); "219 … about 105M tokens, or 29M to 45M for each red"

**Location:** `docs/working/research-2026-12-29-fact-check-replicates-yield.md:13`, `:126-134`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers this machine's logs for the seven builds and the arithmetic; does not establish that 0.48M fits passes before 2026-12-29.
**Legibility-target:** for-orchestrator-synthesis

- **Builds:** 7.36, 3.36, 4.79, 10.18, 9.83, 6.44 and 1.82 sum to 43.78M.
- **Agents:** the 24 agents sum to 11.52M, from 0.394M to 0.674M.
- **Shares:** one third is 8.8% of the total, two thirds 17.5%.
- **All passes:** 219 × 0.48 = 105.1. Divided by 11/3 and by 7/3, that is 28.7 and 45.1.

**Evidence:** E8; `S/tok.out`

---

## Claim 12: "S7 … allows a cut in the review pipeline only when it loses no findings by construction or passes a measured check"

**Location:** `docs/working/research-2026-12-29-fact-check-replicates-yield.md:136`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the wording; does not judge whether this count is the check S7 intends.
**Legibility-target:** for-orchestrator-synthesis

S7: "a cost cut in the review pipeline is recall-neutral by construction or gated on a measured recall check" (`docs/constraints.md:27`).

**Evidence:** `docs/constraints.md:27`

---

## Claim 13: The hand checks: the five reports; "72 match … The other three (1163216, 3147a00, 3700664) differ by one or two claims"; "191 of 212 (90%) … averages 2.00 and 1.92"; what the reads changed

**Location:** `docs/working/research-2026-12-29-fact-check-replicates-yield.md:144-157`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the stated features and the comparison; I did not recompute the two averages or the earlier 158 of 181, and no record shows that the five were read line by line.
**Legibility-target:** for-orchestrator-synthesis

- **Hand-read reports:** fe2dd03 has 37 claims, 15 of them judged by one run. e347e3d has three unreadable cells. 3fa1b1b lists 8 claims and its header says 28.
- **The three that differ:** 1163216 states 23 clusters where its report has 22. 3700664 states 16 agreed against 17. 3147a00 states "28/34 clusters with 2+ reporting replicates" against the script's 28 of 32.
- **e347e3d matches:** it states "23 in full agreement", and way d gives 23.
- My automatic comparison of the other 71 is loose: it looks for the figure anywhere in the stability section. All of them pass it.

**Evidence:** E1, E7; `S/g.out`, `S/h.out`

---

## Claim 14: "24 matched ambers, picked at random: each was matched to a claim about the same text. By rubric and row: …"

**Location:** `docs/working/research-2026-12-29-fact-check-replicates-yield.md:149`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that the 24 rows exist, that the script matched each to a claim, and that row and claim title concern the same text; does not establish that the pick was random.
**Legibility-target:** for-orchestrator-synthesis

The list has 24 entries. All are ambers with the source "matched to a claim", and all are linked by claim number. For example, row A8 of `gate-pin-filter-drivers` (12-03) goes to "--free-worktrees kept line". One label is ambiguous: `test-run-resume` has an A4 in both its 12-08 and 12-09 rubrics, and only the 12-08 one is a matched row. A "(12-08)" would settle it.

**Evidence:** E4; `S/c.out`

---

## Claim 15: "No review was run and no model was called to classify findings. The build agent read the reds and the samples itself."

**Location:** `docs/working/research-2026-12-29-fact-check-replicates-yield.md:162`
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers whether a committed record shows these acts; does not suggest that they did not happen.
**Legibility-target:** for-orchestrator-synthesis

The script calls only `git` (`subprocess.run(['git', *a], …)`, `:182`; excerpt ends `:182`, `git()` continues to `:184`, read). Who read the rows has no record (paraphrased — no quote available because the claim is about work that left no artifact). The build agent's session log would be needed.

**Evidence:** `docs/working/research-2026-12-29-fact-check-replicates-yield.md:162`, `:181-184`

---

## Claim 16: "Some faults would still be seen but rated lower: of 160 claims judged Incorrect, one run would have lost that verdict on 45%, and two runs on 19%."

**Location:** `docs/working/research-2026-12-29-fact-check-replicates-yield.md:497`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers what the 45% and 19% contain; the two figures themselves are right.
**Legibility-target:** for-author

The colon makes the owner read 45% and 19% as the share still seen but rated lower. Both figures also hold the claims that the remaining runs would not have reported at all.

| | Lost the Incorrect verdict | of these, not reported at all | of these, seen but rated lower |
|---|---|---|---|
| One run | 72.0 of 160, 45% | 39.0, 24% | 33.0, 21% |
| Two runs | 30.7 of 160, 19% | 13.0, 8% | 17.7, 11% |

The doc's own table has the 24% and 8% (`:91`), but the question does not. As written, it makes the loss look milder than it is.

A precise version: "Of 160 claims judged Incorrect, one run would have missed 24% and rated another 21% lower; two runs, 8% and 11%."

**Evidence:** E1, E3; `S/b.out` ("two-run lost"); DOC `:454-455`

---

## Claim 17: The rest of the owner question, its lead-in on Q-087, and item 3 on middle passes

**Location:** `docs/working/research-2026-12-29-fact-check-replicates-yield.md:481-503`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each figure, the September decision, the ranges, the savings, the middle-pass sentences and the closing lines; does not judge the recommendation.
**Legibility-target:** for-orchestrator-synthesis

- **September:** "Answered 2026-09-28: [2] k=3 on the final pass", at "~+300k tokens per loop" (`docs/working/questions-archive.md:2055`, `:2065`). That entry does not say how it counted, so the caveat is right. Two runs at 0.48M are 0.96M.
- **Middle passes:** three of the eight three-run passes had a third pass after them. 3 × 2 × 0.48 = 2.9M. By each build's last rubric, 58 of the 85 loops whose second pass made three runs have a third pass, so "usually" holds.
- **Ranges:** 2.3 to 3.7 and 5.3 to 8.7 round to 2 to 4 and 5 to 9. The low end's assumption is stated.
- **"If the answer differs":** the skill and row 63 would change, as it says. The list is not complete: `test/skills/code-review-factcheck-replication.bats` pins the number (row 63 says so), and decision 031 cites it (`:31`).
- Apart from claim 16, I found no sentence that would lead the owner to a conclusion the data does not support.

**Evidence:** E1, E7, E8; `docs/decisions/log.md:86`, `docs/decisions/031-review-loop-tier-and-factcheck-policy.md:31`

---

## Claim 18: "(A change to instructions or documents alone gets one run a pass …)"; "run `python3 -I count.py …`"; "It reads git only"; "Its output, without the list of the 29 reds"; "about 15 seconds"; the FP-083 and FP-088 glosses

**Location:** `docs/working/research-2026-12-29-fact-check-replicates-yield.md:3`, `:144`, `:164-173`, `:437`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the command, its output and the cited entries; run time depends on load.
**Legibility-target:** for-orchestrator-synthesis

- The printed block, extracted and run, gives the printed output with no difference. It took 6.2 s here.
- Row 100 says "one fact-check run, the security critic and the API-consistency critic on each pass" (`docs/decisions/log.md:123`).
- The glosses fit `symptom:stale-replicate-matched-by-bare-glob` and `symptom:unanimity-overstated-across-families-and-replicates` (`docs/failure-patterns.md:226`, `:231`).

**Evidence:** E1; `docs/failure-patterns.md:226`, `docs/failure-patterns.md:231`

---

## Claim 19: The commit messages of e3012718 and 752f7855, and the four earlier ones

**Location:** commits 1e7e90ca, bfcc9d97, f540145e, 27b8024c, e3012718, 752f7855
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the two new messages in full; the old counts in 1e7e90ca (150 passes) and f540145e (217) are corrected by e3012718, and f540145e's is rubric row A13.
**Legibility-target:** for-orchestrator-synthesis

- **e3012718:** each statement holds: one security review taken for a report, two headers with no run count, 153 and not 150, four ambers, 219 and not 217. "No red figure and no agreement figure on full reports moved" matches the diff from 27b8024c.
- **752f7855:** "no Must Fix, six Must Address, seven Consider" matches rows A8 to A13 and C10 to C16.

**Evidence:** E1, E2, E5; `git diff 27b8024c..e3012718 -- docs/working`

---

## Claims Requiring Attention

### Incorrect
None.

### Stale
None.

### Mostly Accurate
- **Claim 5** (`docs/working/research-2026-12-29-fact-check-replicates-yield.md:11`, `:76-83`): 16 of the 725 ambers come from three passes where only two runs reported, though a red was left out for that reason. Drop them (709; 254, 170, 285) or disclose them; 32% and 12% hold.
- **Claim 6** (`docs/working/research-2026-12-29-fact-check-replicates-yield.md:84`, `:344`): A23 of `feat-code-review-every-pass` counts as one run, and all three reported it. No percentage moves.
- **Claim 16** (`docs/working/research-2026-12-29-fact-check-replicates-yield.md:497`): 45% and 19% include claims not reported at all (24% and 8%). Only 21% and 11% would be "seen but rated lower".

### Unverifiable
- **Claim 15** (`docs/working/research-2026-12-29-fact-check-replicates-yield.md:162`): no committed record shows who read the reds and the samples.

## Escalations

- **To api-consistency-reviewer:** the owner question's "If the answer differs" line (`:500`) names the skill and row 63 but not the test that pins the number or decision 031 (claim 17). Is that enough by the owner-entry convention?
- **To orchestrator:** claim 16 is in text the owner may decide from, so I would fix it before filing. Claims 5 and 6 can be fixed in the script or with one sentence of disclosure.

Nothing for security-reviewer.

## Goal-Alignment Note
- Success criterion (restated verbatim): Every checkable claim in the changed text has a verdict backed by evidence a reader can re-check.
- Answered: all five points of the brief. The script was rerun and its output compared, the new filter, three-run test and severity rule were checked, and the owner question was read sentence by sentence. The 24 sampled rows were looked up and the commit messages checked.
- Out of scope: whether keeping three runs is the right choice, and the records under `docs/reviews/`. I did not re-read all 397 stated ambers or recompute the 2.00 and 1.92 averages.
- Escalate: claim 16 to the orchestrator before the question is filed; the "If the answer differs" line to api-consistency-reviewer.
