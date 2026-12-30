# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-29-fact-check-replicates-yield (branch research/fact-check-replicates-yield)
**Scope:** `git diff main...HEAD`: one new file, `docs/working/research-2026-12-29-fact-check-replicates-yield.md` (485 lines, "DOC" below), plus the two commit messages
**Checked:** 2026-12-29
**Total claims checked:** 29
**Summary:** 22 verified, 3 mostly accurate, 0 stale, 2 incorrect, 2 unverifiable
**Commit:** bfcc9d97
**Replication:** k=1 (text-only scope, decision log 100)

**No headline figure moves.** 11 of 29 reds, 86% over 154 claims, 33% and 12% of ambers, and 9% and 18% of tokens all reproduce. The two Incorrect claims share one cause: the count of 228 three-run passes counts about 10 passes twice, because rubrics copy their run list forward. That also inflates "78" and "about 109M".

**Execution provenance.** All commands ran in the worktree with exit 0, on 2026-12-29 (-0800). `S` is `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-fact-check-replicates-yield/fc1/`. The brief allowed scratch files only there, so the logs are not under `docs/reviews/`.

| Log | Command | Time |
|---|---|---|
| E1: `S/out.txt`, compared with `S/expected.txt` | `timeout 300 python3 -I S/count.py 5f88b7d8a732d8b8c99242f1f1a477951e63eae7` (the DOC's own fence, extracted) | 21:15:21 |
| E2: `S/p1.out`, `S/p2.out` | `python3 -I S/p1.py`, `S/p2.py` (the script's own functions; prints reds, sources, linked claims) | 21:16 |
| E3: `S/p3.out` | `python3 -I S/p3.py` (rubric run lists per build) | 21:16:50 |
| E4: `S/p4.out` | `python3 -I S/p4.py` (unfixed ambers, averages, last-pass check, stated agreement) | 21:17:27 |
| E5: `S/p5.out` | `python3 -I - < script` (stated agreement in detail, run-list dedupe, middle passes) | 21:18 |
| E6: `S/sp.out` | `python3 -I -B S/sp.py` (imports `scripts/loop-spend.py`, splits the seven builds by agent) | 21:20:25 |

Three more probes, `S/p6.py`, `S/p7.py` and `S/p8.py`, and the variant `S/nogap.py`, printed to the terminal only. Rerun the saved scripts to see their output. The same holds for the plain `git show` and `rg` reads cited below.

The hallucination log was read. Claim 9 resembles its family "a tally taken from a combined count", but nothing is fabricated, so no new entry is due.

---

## Claim 1: "Save the block as `count.py` and run …"; "It reads git only"; "The script takes about 15 seconds"; "Its output, without the list of the 29 reds"

**Location:** `docs/working/research-2026-12-29-fact-check-replicates-yield.md:143`, `:172`, `:431-470`
**Type:** Behavioral / Performance
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that the printed script reproduces the printed output at the named commit; does not establish that each figure means what the prose says (later claims do).
**Legibility-target:** for-orchestrator-synthesis

A `diff` of the run against the ```` ```text ```` block shows only the 29 `RED k=` lines, which the DOC says it leaves out. The run took 8.7 s here. The imports are `subprocess, re, collections, sys` and `concurrent.futures` (DOC:176-177), and every read goes through `subprocess.run(['git', *a], …)` (DOC:181; excerpt ends :181; `git()` continues to :183, read).

**Evidence:** E1; DOC:174-429

---

## Claim 2: "11 of the 29 were found by one run only, 4 by two, 14 by all three. With one run, about 9 … with two runs, about 4"; "about three reds in ten, two runs about one in eight"; "seven of the eleven … had no other reviewer"

**Location:** `docs/working/research-2026-12-29-fact-check-replicates-yield.md:9`, `:72-74`, `:123`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the counts, the averaging and the per-red run counts against rubrics and merged reports; does not establish that a missed red would have reached `main`.
**Legibility-target:** for-orchestrator-synthesis

- **Output:** `29 rows: 1 run 11, 2 runs 4, 3 runs 14; missed by one run 8.7 (30%), by two 3.7 (13%)`.
- **Averaging:** `one = sum(3 - k for k in ks) / 3; two = sum(k == 1 for k in ks) / 3` (DOC:376; excerpt ends :376; `miss()` continues to :377, read). That is the mean over the three single runs and over the three pairs. 26/3 = 8.67 (29.9%) and 11/3 = 3.67 (12.6%, one in 7.9).
- **No other reviewer:** `15 rows: 1 run 7`.

**Evidence:** E1, E2; DOC:375-377, DOC:456-458

---

## Claim 3: "Other reviewers also named 4 of those 11. If they would have found them unaided, the averages fall to about 5 and about 2."

**Location:** `docs/working/research-2026-12-29-fact-check-replicates-yield.md:10`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the arithmetic of the sentence; does not establish whether the reviewers would have found anything unaided.
**Legibility-target:** for-author

"Them" reads as those 4. Removing only those 4 gives 8.67 − 4 × 2/3 = **6.0** and 3.67 − 4 × 1/3 = 2.33. The 5.3 comes from the row "no other reviewer named it" (DOC:73), which also drops the two two-run reds that a reviewer named.

Precise version: "If they would have found every red they named (these 4 and two that two runs found), the averages fall to about 5 and about 2."

**Evidence:** E1; DOC:73-74

---

## Claim 4: "Among 721 amber findings … one run would have missed 33% and two runs 12%", and the Findings table

**Location:** `docs/working/research-2026-12-29-fact-check-replicates-yield.md:11`, `:68-77`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers every cell of the table, and "reported = anything but Verified" for rows matched to a claim; does not establish that each of the 721 numbers is right, since 397 rest on a pattern read of the row's own words.
**Legibility-target:** for-orchestrator-synthesis

- All six rows match the output.
- For matched rows the code takes `if v not in (None, 0, 'odd')` (DOC:330), where 0 is Verified. For rows that name their runs, the count is what the row says.
- I read 30 random "stated" rows and 14 random matched rows. All 30 counts fit their source cell, and all 14 matches are about the same text.

**Evidence:** E1; DOC:309-333, DOC:335-354; `S/p6.py`

---

## Claim 5: "The reopening condition of decision-log row 63 is not met. It asks for 90% agreement between the runs on code that no fix touched. The figure is 86% over 154 claims."

**Location:** `docs/working/research-2026-12-29-fact-check-replicates-yield.md:12`, `:64`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers row 63's wording and the figure by all three ways of counting; does not establish which way row 63 intends (it does not say).
**Legibility-target:** for-orchestrator-synthesis

Row 63: `Revisit, lowering this pass's k, if final-pass replicate agreement on untouched code stays ≥90% over ≥20 claims` (`docs/decisions/log.md:86`, an excerpt of the row).

- The three rates are 132/154 (85.7%), 127/172 (73.8%) and 118/132 (89.4%), all under 90%.
- "Last pass" means the last *full* report. In 50 of 51 builds it is also the build's last reported pass. Without the other build it is 123/145 (85%), with 73% and 89% by the other two ways.
- "The nearest figure, 90% (305 of 338)" is right for untouched text. The DOC states its condition: documents counted as code, skipped and compound claims left out.

**Evidence:** E1, E4; `docs/decisions/log.md:86`

---

## Claim 6: "about 3.8M of the 43.8M weighted tokens … (9%) … about 7.7M (18%)"; "eight passes made three runs … 24 agents at 11.52M … 0.39M to 0.67M each"; the savings table

**Location:** `docs/working/research-2026-12-29-fact-check-replicates-yield.md:13`, `:125-131`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the token figures, re-derived from this machine's transcripts, and the arithmetic; does not cover passes a missed finding would have added or saved (the DOC says so).
**Legibility-target:** for-orchestrator-synthesis

I split the seven build trees by agent with `loop-spend.py`'s own functions. The task IDs come from `docs/working/cycles/cycle-2026-12-29.md`.

- **Total:** 43.776M over the seven trees. The cycle record says `Spent today: 43.78M weighted` (`:1031`, an excerpt of the line).
- **The 24 agents:** restamp 3, pipes 3, memory 6, questions 6, spend-figures 6. They sum to 11.522M, from 0.394M to 0.674M, mean 0.480M.
- **Savings:** one third is 3.84M (8.8%) and two thirds is 7.68M (17.5%).
- The script prints one total per tree, so the per-agent split needs its functions and not its command line.

**Evidence:** E6; `scripts/loop-spend.py:291-323`

---

## Claim 7: The table of counted reports (102; 278; 150 in 96 builds; 75 full in 51 builds with 2,418 claims; 63 part with 568; 12 with none)

**Location:** `docs/working/research-2026-12-29-fact-check-replicates-yield.md:19-28`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the script's counts and its walk of first-parent merges since 2026-12-02; does not establish that no report exists outside `docs/reviews/` or on unmerged branches.
**Legibility-target:** for-orchestrator-synthesis

The output's first two lines give every figure, and 75 + 63 + 12 = 150. The walk is `git('log', '--first-parent', '--merges', '--since=2026-12-02T00:00:00Z', …)` (DOC:216), then each added or changed review file on the merged side (DOC:221).

**Evidence:** E1; DOC:215-250

---

## Claim 8: "33 older versions … and one stale copy … were left out"; "Agreement uses the full reports only … (58%)"; "Full or part is decided by size: at least 75% …"

**Location:** `docs/working/research-2026-12-29-fact-check-replicates-yield.md:30-32`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that the code applies the stated rule; does not establish that 75% is the best cut.
**Legibility-target:** for-orchestrator-synthesis

The rule is `'full' if n >= .75 * (mid or T or 999) and n >= .75 * T else 'part'` (DOC:250), with `mid` the middle run report's claim count and `T` the header total. No report was called "part" only because both numbers were missing. The part rate is 290/497 = 58%.

**Evidence:** E1; DOC:246-250; `S/p6.py`

---

## Claim 9: "The rubrics (the findings tables) record 228 passes of three runs. For 78 no merged report was found in the merged history."

**Location:** `docs/working/research-2026-12-29-fact-check-replicates-yield.md:33`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the pass count and the difference taken from it; does not affect any agreement or finding figure, since none uses 228.
**Legibility-target:** for-author

The script adds up the `Fact-check runs:` line of every rubric *file*. That line is cumulative, and a new day's file copies it: `creates it copies any marker line, and the [`Fact-check runs:` line](…), from the previous dated file, so both carry forward` (`skills/code-review/SKILL.md:839`, an excerpt of the sentence). So passes are counted twice in these builds:

| Build | Run lists in its rubrics | Counted twice |
|---|---|---|
| fix/gate-pin-filter-drivers | `1,3,3`, then `1,3,3,3` (its merged history holds 3 three-run reports; the lines sum to 5) | 2 |
| fix/auto-send-back-skips-cap-gate | `1,1,3`, then `1,1,3,3` | 1 |
| feat/override-log-prefilter | `1,1,3,3`, then `1,1,3,3,3` | 2 |
| research/probe-rerun-2-1-348 | `1,3` twice, same commit e55f1399 | 1 |
| feat/git-exec-state-answer-filter | c2: `1,3,3` (12-08), then `1,3,3,3,3`; accept-rule: `1,3,3`, then `1,3,3,3` | 4 |

That is about **218** distinct passes in the set the script sums, not 228.

"78" is 228 − 150, which also assumes that all 150 reports are among the 228. They are not:
- `restamp-reports-no-workflow-arm` has a three-run report, but its rubric has no red or amber row, so it is never summed.
- `fix/refused-range-line-conflict` has two such reports, and its line reads `7`.

Counting those three gives about 221 passes and about 70 without a report. The 218 rests on reading matching lists as carried forward. The Scope lines or commits of these rubrics bear that out for the first four builds and for accept-rule; for c2 it is inferred from the lists.

**Evidence:** E3, E5; `S/p8.py`; DOC:412-414; `skills/code-review/SKILL.md:839`

---

## Claim 10: The agreement tables (1,751 / 320 / 18; 147 / 25; 157; and 84%, 72%, 88% with 86%, 74%, 89%)

**Location:** `docs/working/research-2026-12-29-fact-check-replicates-yield.md:38-52`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that `agree()` computes ways a, b and c as described, and every cell; does not establish that the merging agents clustered claims correctly.
**Legibility-target:** for-orchestrator-synthesis

- The six cells sum to 2,418.
- Way a keeps claims with `sum(x is not None …) > 1`. Way b asks for one value and `len(c['v']) == 3`. Way c drops `compound` claims and any with an absent run (DOC:378-383).
- A cell that cannot be read as a verdict is turned into "did not judge" (DOC:389). The DOC does not say this.

**Evidence:** E1; DOC:378-383, DOC:387-394

---

## Claim 11: "Untouched", "code", "unknown" and "last pass" as defined, and the five figures under Row 63

**Location:** `docs/working/research-2026-12-29-fact-check-replicates-yield.md:56-62`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the blame rule, the code/docs rule and all figures and the spread; does not cover edits that arrive by merging `main`, which count as untouched.
**Legibility-target:** for-orchestrator-synthesis

- **Blame:** `fixes = set(git('rev-list', k, '^' + r['first'], '^' + base …))`, and a claim is touched `if any(x in fixes for x in memo[q][a - 1:z])` (DOC:258, :272; excerpts inside `state()`, :253-275, read).
- **First reviewed commit:** `first` is the first commit *with a report*. Where the rubric lists more passes than reports, an untouched claim becomes `unknown` (DOC:257, :274), as the DOC says.
- **Code:** `not c['path'].startswith('docs/')` (DOC:275).
- **Spread:** of the 12 builds, six are at 100% and six at 67, 71, 71, 80, 80 and 82%.

**Evidence:** E1; DOC:252-276, DOC:395-405

---

## Claim 12: "The true loss for reds lies between the "no other reviewer" row and the total."

**Location:** `docs/working/research-2026-12-29-fact-check-replicates-yield.md:79`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers what the two rows can bound; does not establish the loss itself.
**Legibility-target:** for-author

The range (5.3 to 8.7) bounds what the *reviewed pass* would have missed. It does not bound the "true loss", because the DOC itself lists as unknown `whether a later pass, a critic or a test would have caught what one run missed` (DOC:138). A later catch puts the loss below the lower end.

Precise version: "What that pass would have missed lies between …". The same applies to "for each red let through" (DOC:133).

**Evidence:** DOC:79, DOC:133, DOC:135-139

---

## Claim 13: "The rubrics hold 71 reds and 1,991 ambers, after 78 copies … dropped", the lists of what was left out, and "397 of the 721 … the other 324"

**Location:** `docs/working/research-2026-12-29-fact-check-replicates-yield.md:81-84`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the sums, and the by-hand reasons for the 3 split-file reds and the hung pass; does not re-judge the 10 reds with no fact-check source.
**Legibility-target:** for-orchestrator-synthesis

- **Reds:** 27 (26 + 1) + 10 + 3 + 1 + 1 = 42, and 71 − 42 = 29. **Ambers:** 568 + 481 + 221 = 1,270, and 1,991 − 1,270 = 721 = 397 + 324.
- **Hung pass:** the rubric says `two of three fact-check runs reported, one hung` (`code-review-rubric-2026-12-22-merge-entry-open-points.md`, Pass 2 note).
- **Split pass:** R1 to R3 of the questions-feedback-guard rubric cite one lettered report each (`fact-check G 11a`, `Q 9a`, `F 21`), all in pass 1.

**Evidence:** E1, E2; DOC:355-372; `S/p7.py`

---

## Claim 14: The by-claim table, and "Of the 157 Incorrect claims, 90 were called Incorrect by one run only; in most of those another run saw the problem and rated it lower … 45% … 19%"

**Location:** `docs/working/research-2026-12-29-fact-check-replicates-yield.md:86-95`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all cells and the "most" sentence; does not establish that a lower verdict from another run was about the same fault.
**Legibility-target:** for-orchestrator-synthesis

All four rows match the output. Of the 90, 53 (59%) had another run with a verdict other than Verified.

**Evidence:** E1, E4; DOC:406-410

---

## Claim 15: The table of eleven single-run reds, and "In both reds of `memory-review-large-diff`, the merged report says the run that found it had tried something the other two did not"

**Location:** `docs/working/research-2026-12-29-fact-check-replicates-yield.md:97-113`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers, for all 11, that the row exists, one run reported it, and the file, description and reviewer cells are right; does not re-test the underlying faults, and "most are false-pass faults" is a judgment.
**Legibility-target:** for-orchestrator-synthesis

| Row | Evidence that one run reported it | Other reviewer in the Source cell |
|---|---|---|
| test-run-resume R3 | `r1=— · r2=— · r3=Incorrect` | none |
| test-run-resume R4 | `r1=— · r2=Incorrect · r3=—` | architecture, API, security |
| auto-approve-narrowing R4 | `Fact-check pass 2, r3 claim 16a (executed)`; r3's report has the claim, and a search of r1 and r2 at 5949d959 found no such defect | none |
| override-log-prefilter R4 | `r1=Verified · r2=Incorrect · r3=Verified` | none |
| override-log-prefilter R5 | `r1=Mostly accurate · r2=— · r3=—` | none |
| override-log-prefilter R6 | `r1=Verified · r2=Incorrect · r3=Verified` | none |
| git-exec-state-accept-rule R1 | `r1=Incorrect · r2=— · r3=—` | security, API, architecture, tech debt |
| git-exec-state-accept-rule R3 | `r1=Incorrect · r2=— · r3=—` | architecture, security, API, tech debt |
| claude-version-reprobe R2 | `r1=Verified · r2=Incorrect · r3=Verified` | none |
| memory-review-large-diff R3 | merged table: r1 `Incorrect (mutant survives)`, r2 and r3 `Verified` | none |
| memory-review-large-diff R4 | merged table: r2 `Incorrect (a failing head is ignored)`, r1 and r3 `Verified` | security 1 |

- The descriptions are faithful to the rubric rows. In 5 of the 11, the other two runs did not judge the claim at all.
- **memory-review pass 2:** `r1 found the three Incorrect claims by running the launcher with a line changed … r2 and r3 read those tests against their names.`
- **memory-review pass 3:** `r2 found both Incorrect claims by trying something the other two did not: a head that fails, …`

**Evidence:** E2; `docs/reviews/code-fact-check-report-2026-12-29-memory-review-large-diff.md:85-95`, and the same file at 70bc3ec8, lines 90-101

---

## Claim 16: "The records do not say. No rubric has a field for a verdict later refuted. A word search … found no case."

**Location:** `docs/working/research-2026-12-29-fact-check-replicates-yield.md:117`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the status and note cells of the de-duplicated rows with a fact-check source; does not cover free text elsewhere in a rubric, or findings dropped without a row.
**Legibility-target:** for-orchestrator-synthesis

My own wider search (also "withdrawn", "mistaken", "does not hold", "rejected", "wrongly") gave 10 hits. None says the finding was false. For example, "was wrong" in parallel-shellcheck A3 is about pass 1's wording, not a refuted verdict. The word search is not in the appendix script, so a reader cannot rerun the DOC's own version.

**Evidence:** E4

---

## Claim 17: "232 of 261 ambers against 248 of 278, 89% each"; "All 11 single-run reds were fixed"; "the 29 single-run ambers not marked fixed: they defer, accept or cannot edit …, and none calls the finding false"

**Location:** `docs/working/research-2026-12-29-fact-check-replicates-yield.md:119`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the counts, the 11 status cells and all 29 rows; does not establish that "fixed" means the finding was right.
**Legibility-target:** for-orchestrator-synthesis

- The script prints `10/11` for single-run reds. The eleventh, override-log-prefilter R6, reads `Carried: … reviewed there at k=3 under Q-463 [1] (fix 36a87982)`, and its later row says `Fixed: 36a87982`. So 11 is right. A reader comparing with DOC:461 will see 10/11 with no explanation.
- I read all 29. They are Acknowledged, Deferred or Accepted-immutable, and one (counts-bats-sc2154 A5) is `🟡 Open` at the loop's cap. None disputes its finding.

**Evidence:** E1, E2, E4; `S/p8.py`

---

## Claim 18: "At 0.48M a run, one run fewer in all 228 recorded three-run passes would have saved about 109M tokens, or 30M to 48M for each red let through."

**Location:** `docs/working/research-2026-12-29-fact-check-replicates-yield.md:133`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the inputs and the arithmetic; does not establish that 0.48M, the mean of one day's builds, holds for the whole month.
**Legibility-target:** for-author

The multiplication is right (228 × 0.48 = 109.4), but 228 counts about 10 passes twice (Claim 9).

| Passes | Tokens saved | Per red (÷ 3.67 to ÷ 2.33) |
|---|---|---|
| 228, as printed | 109M | 30M to 47M (the DOC's 48 divides by the rounded 2.3) |
| 218, without the double count | about 105M | about 29M to 45M |
| 221, with the three reports the sum misses | about 106M | about 29M to 45M |

The order of magnitude and the recommendation do not change.

**Evidence:** E3, E5; DOC:133

---

## Claim 19: "S7 (`docs/constraints.md`) allows a cut in the review pipeline only when it loses no findings by construction or passes a measured check."

**Location:** `docs/working/research-2026-12-29-fact-check-replicates-yield.md:135`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the paraphrase; does not judge "both cuts fail it", since S7 names no pass mark.
**Legibility-target:** for-orchestrator-synthesis

`S7: Measure before budgeting a saving; a cost cut in the review pipeline is recall-neutral by construction or gated on a measured recall check.` (`docs/constraints.md:27`)

**Evidence:** `docs/constraints.md:27`

---

## Claim 20: The five reports checked by hand, as described (fe2dd03, e347e3d, 2f6eb18, 3fa1b1b, c8e396a)

**Location:** `docs/working/research-2026-12-29-fact-check-replicates-yield.md:145`, `:156`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that the five exist and have the stated features; does not establish that they were read line by line.
**Legibility-target:** for-orchestrator-synthesis

- **fe2dd03:** cells such as `r1=Stale (claim 1a)`, and 15 of 37 claims judged by one run.
- **e347e3d:** `r2=covered in the claim above · r3=covered in the claim above`. A third cell of the kind, `r2=same problem noted under its 11a` (claim 16), is also counted as skipped and is not mentioned.
- 2f6eb18 (26 claims) and c8e396a (21) parse as full reports. 3fa1b1b is in Claim 24.

**Evidence:** E5; `S/p7.py`

---

## Claim 21: "Ten reports against their own stated agreement: all ten match, once a claim that one run judged is counted as agreed, as those reports do."

**Location:** `docs/working/research-2026-12-29-fact-check-replicates-yield.md:146`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers whether ten such reports can be found; does not establish which ten were used or how they were picked, since the DOC names none.
**Legibility-target:** for-orchestrator-synthesis

- **Plausible:** well over ten full reports match under that rule, for example 51/57 (30cb838), 36/37 (fe2dd03), 29/30 (290fac8), 54/66 (dffa386) and 24/24 (cb15b98).
- **Not all full reports count that way:** 258c310 (57/65), 27c2635 (32/43), 9bcb7e1 (12/15) and 428b766 (20/25) leave out claims one run judged, and match way a instead. c2a2d07 (27/35) matches way b.
- **Two match no way:** 1163216 states 15 of 23 where the script finds 22 claims, and 3147a00 states 28 agreed and 6 disagreed where the script gives 28 of 32.

To verify: name the ten and how they were chosen.

**Evidence:** E4, E5; `S/p7.py`

---

## Claim 22: "the numbers agree in 188 of 213 (88%), and the differences go both ways (averages 1.98 and 1.93)"

**Location:** `docs/working/research-2026-12-29-fact-check-replicates-yield.md:147`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the count and both averages (stated 1.977, matched 1.934); does not say which way is right where they differ.
**Legibility-target:** for-orchestrator-synthesis

The script prints the 188/213. The two averages are not in its output, and I recomputed them from its data.

**Evidence:** E1, E4; DOC:424-425

---

## Claim 23: "24 matched ambers, picked at random: each was matched to a claim about the same text"; "All 29 reds were read by hand"; "no model was called to classify findings"

**Location:** `docs/working/research-2026-12-29-fact-check-replicates-yield.md:83`, `:148`, `:161`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers an independent sample; does not establish what the build agent did.
**Legibility-target:** for-orchestrator-synthesis

The 24 are not listed. My own random 14 (seed 5) were all matched to a claim about the same text. For the reds, only 9 of the 29 are labelled `read by hand`, 14 are `stated in the row` and 6 `matched to a claim` (DOC:455), because the script records only the reads that set a value. My own look at the 29 source cells, with the linked verdict lines where there were any, found no wrong run count.

**Evidence:** E2; `S/p6.py`

---

## Claim 24: What the hand check changed (3fa1b1b; 10 red rows; 158 of 181 to 132 of 154)

**Location:** `docs/working/research-2026-12-29-fact-check-replicates-yield.md:150-154`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each stated change that data can show; does not establish the order in which the author made them.
**Legibility-target:** for-orchestrator-synthesis

- **3fa1b1b:** 8 verdict lines, and the header says `28 (after clustering; Claims 9 to 28 are summarised together)`.
- **10 red rows:** output `'red changed by hand': 10`. The four from one build are reader-test-high-stakes R4 to R7, whose rubric gives a claim number from each of the three runs.
- **Compaction red (`loop-spend-count` R1): 2 is right.** The script linked claim 12, where all three said Incorrect, but r1's report never mentions the compaction record.
- **`spend-figures-one-meaning` R2: 2 is right,** although its row names r3 alone. r1 at a6310a79 also has `both marked finished, folder 2's log empty. Result: a plain 1.00M`.
- **158 of 181:** with the "unknown" rule switched off, the script prints `158/181 = 87%`.

**Evidence:** E1, E2; `S/nogap.py`; `docs/reviews/code-fact-check-report-r1-2026-12-29-spend-figures-one-meaning.md` at aa748b56, line 157

---

## Claim 25: FP-083 and FP-088 as described

**Location:** `docs/working/research-2026-12-29-fact-check-replicates-yield.md:165-168`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers both descriptions and that the script keys reports by `Commit:`; does not cover how rubrics are matched.
**Legibility-target:** for-orchestrator-synthesis

- `symptom:stale-replicate-matched-by-bare-glob` (`docs/failure-patterns.md:226`)
- `symptom:unanimity-overstated-across-families-and-replicates … fix:fix-the-denominator` (`docs/failure-patterns.md:231`)
- The script reads `re.match(r'[0-9a-f]{7}', head(t, 'Commit'))` (DOC:233).

**Evidence:** `docs/failure-patterns.md:226`, `docs/failure-patterns.md:231`; DOC:229-244

---

## Claim 26: "Row 63's revisit trigger can be recorded as checked and not fired …"; "they accepted about 300,000 more tokens a loop for three runs in Q-087"

**Location:** `docs/working/research-2026-12-29-fact-check-replicates-yield.md:474-475`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the figures repeated here and the owner's answer; does not record anything in the log.
**Legibility-target:** for-orchestrator-synthesis

`**Answered 2026-09-28: [2] k=3 on the final pass.**`, where option [2] cost `~+300k tokens per loop` (`docs/working/questions-archive.md`, the Q-087 entry starting at `:2052`).

**Evidence:** `docs/working/questions-archive.md:2052-2071`; `docs/decisions/log.md:86`

---

## Claim 27: The owner question: "A count over the builds merged since 2026-12-02 found 29 red findings from such passes; 11 of them were seen by one run only."

**Location:** `docs/working/research-2026-12-29-fact-check-replicates-yield.md:477-483`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the background sentence and the option rows; does not judge the recommendation.
**Legibility-target:** for-author

11, 29, 9%, 18%, "2 to 4" and "5 to 9" are right. But 29 is not every red from such passes. It is the reds a fact-check reported whose runs are known. Left out are 3 from a three-run pass that split its files, 1 from the hung pass, and 10 that no fact-check raised, which may come from three-run passes too. The Short answer has the qualifier (`whose reporters are known`, DOC:9), and the text the owner would read does not.

Precise version: "… found 29 red findings that the fact-checks of such passes reported and whose runs are known; …".

**Evidence:** E1; DOC:9, DOC:81, DOC:455

---

## Claim 28: "a loop's second pass now also makes three runs, though a third pass usually follows it … three of the eight three-run passes were such middle passes … about 3M tokens"

**Location:** `docs/working/research-2026-12-29-fact-check-replicates-yield.md:485`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers practice in the rubrics and the seven builds; does not say the written rule asks for it (row 63 keeps `--loop-pass` passes at one run).
**Legibility-target:** for-orchestrator-synthesis

- **Usually:** of the builds merged since 2026-12-22 whose second pass made three runs, 32 of 48 had a third pass (58 of 85 distinct run lists over the whole period).
- **Three of eight:** the second passes of memory-review, questions-script and spend-figures.
- **About 3M:** those nine agents used 4.345M, and two thirds of that is 2.90M.

**Evidence:** E5, E6

---

## Claim 29: Commit messages: "Reads 150 three-run review passes from git history …"; "Reds were read by hand; ambers were matched by script"; "order only"

**Location:** commits 1e7e90ca, bfcc9d97
**Type:** Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the 150 and the stated contents; does not establish the by-hand reading (Claim 23), and I did not diff the two commits to confirm "order only".
**Legibility-target:** for-orchestrator-synthesis

The output gives `with three runs 150`; 12 of those have no verdict line per claim. "Ambers were matched by script" is loose: the script took 397 from the row's own words and matched 324.

**Evidence:** E1; `git log main..HEAD`

---

## Claims Requiring Attention

### Incorrect
- **Claim 9** (`docs/working/research-2026-12-29-fact-check-replicates-yield.md:33`): 228 counts about 10 passes twice, because rubrics copy the `Fact-check runs:` line into the next dated file. About 218 distinct passes in the summed set (about 221 with three reports it misses), so about 70 without a report, not 78. Fix the count in the script and its output line, or drop both figures.
- **Claim 18** (`docs/working/research-2026-12-29-fact-check-replicates-yield.md:133`): "about 109M" and "30M to 48M" rest on 228. About 105M, and about 29M to 45M for each red.

### Stale
- None.

### Mostly Accurate
- **Claim 3** (`docs/working/research-2026-12-29-fact-check-replicates-yield.md:10`): setting aside only those 4 gives about 6, not 5. The 5.3 also leaves out two two-run reds that a reviewer named.
- **Claim 12** (`docs/working/research-2026-12-29-fact-check-replicates-yield.md:79`): "true loss" should be "what that pass would have missed". A later pass may still catch it, as DOC:138 says.
- **Claim 27** (`docs/working/research-2026-12-29-fact-check-replicates-yield.md:477`): the owner question drops the qualifier "whose reporters are known".

### Unverifiable
- **Claim 21** (`docs/working/research-2026-12-29-fact-check-replicates-yield.md:146`): name the ten reports and how they were picked. At least five other full reports use a different denominator, and two match no way of counting.
- **Claim 23** (`docs/working/research-2026-12-29-fact-check-replicates-yield.md:83`, `:148`, `:161`): what the build agent read by hand is not recorded. My own samples agree with it.

## Escalations

- **orchestrator:** Claims 9 and 18 need one fix in four places: DOC:33, DOC:133, the script's `PASSES` line (DOC:412-414) and its printed output (DOC:454). The verdict and the option table do not use 228.
- **orchestrator:** Claim 27 is text an owner may decide from, so correct it before the dev cycle files the question.
- **security-reviewer, api-consistency-reviewer:** none.

## Goal-Alignment Note
- Success criterion (restated verbatim): Every checkable claim in the changed text has a verdict backed by evidence a reader can re-check.
- Answered: all eleven points of the brief. The script was rerun, the figures compared, the logic read, all 11 single-run reds traced to their rubrics and reports, and the token figures re-derived from transcripts.
- Out of scope: whether three runs is the right choice, the design of the count, and whether the underlying reds were real faults.
- Escalate: the double-counted passes (Claims 9 and 18) and the owner question's missing qualifier (Claim 27), to the orchestrator.
