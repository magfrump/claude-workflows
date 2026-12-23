Commit: 6afd43e7

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-15-fix-drift-unverified-claim-score
**Scope:** Full branch `73dcbd30..6afd43e7`: `docs/working/research-2026-12-15-fix-drift-unverified-claim-score.md`; the docstrings and comments in `runs/fix-drift-unverified-score-2026-12-15/*.py` and `searches.sh.txt`; the messages of f6793415, ce9b6914 and 6afd43e7; and the pass-1 rubric's claims about this branch. I read the other pass-1 review files only to check the tallies that 6afd43e7 quotes.
**Checked:** 2026-12-15
**Replication:** k=3 (final confirming pass)
**Total claims checked:** 63
**Summary:** 55 verified, 5 mostly accurate, 0 stale, 1 incorrect, 2 unverifiable

The scratch directory is `/tmp/claude-1000/s/019119643728/scratchpad/2026-12-15-fix-drift-unverified-claim-score/review/fcf-r3/` (`$S` below). `$S/exec-log.txt` lists every executed command (E1 to E7), with its cwd, exit status and output file. The run started at 2026-12-15T20:25:20Z. All probes ran under `timeout`, and none is still running. `docs/reviews/hallucination-patterns.md` was read first. No claim matches a logged pattern, and no fabrication was found, so the log needs no new entry. The one Incorrect verdict is a superseded count, not a fabrication.

**Regeneration result (backs many claims below; E1, E2):** these regenerated identically to the committed files (`cmp`): `replay-rows.json` (byte-identical), `replay-scored.tsv`, `rates.txt`, `appendix.md.txt` and `searches.txt` (80, 228, 2954, 154). The research doc ends byte-for-byte with `appendix.md.txt`.

---

## Claim 1: "declined, "diff is 232KB > --max-diff-kb 192; use the full review path""

**Location:** `docs/reviews/code-review-rubric-2026-12-15-fix-drift-unverified-claim-score.md:8`
**Type:** Configuration / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the diff size of f6793415..ce9b6914 and lite-review's limit and message at 73dcbd30. It does not establish that the lite check was actually invoked (session history).
**Legibility-target:** for-orchestrator-synthesis

`git diff f6793415..ce9b6914` is 238296 bytes, and `len//1024` gives 232. The script has `ap.add_argument("--max-diff-kb", type=int, default=192,` (`scripts/lite-review.py:270` at 73dcbd30) and `sys.exit(f"lite-review: diff is {len(diff)//1024}KB > --max-diff-kb "` (`:281`).

**Evidence:** `scripts/lite-review.py:270-282` (73dcbd30); `$S/exec-log.txt`

---

## Claim 2: "The rubric's file name drops the branch's `research-` prefix so that the self-merge gate reads it as this brief's own file" (also doc `:149` and the 6afd43e7 Notes)

**Location:** `docs/reviews/code-review-rubric-2026-12-15-fix-drift-unverified-claim-score.md:10`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers `ownfile()`'s name rule. It does not establish the gate's other conditions (the review must be an added file, the name must be lower case).
**Legibility-target:** for-orchestrator-synthesis

`ownfile()` keys on the brief stem: `[[ "$3" == A && "$1" == docs/reviews/* && "$b" != */* && ( "$b" == "$2.md" || "$b" == *"-$2.md" ) ]]` (`scripts/lib/dev-cycle-read.sh:1053` at 73dcbd30). The stem is `2026-12-15-fix-drift-unverified-claim-score`, and every review file ends `-2026-12-15-fix-drift-unverified-claim-score.md`.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1042-1054`, `scripts/build-loop.sh:510-520` (73dcbd30)

---

## Claim 3a: Rubric A1–A5, what ce9b6914 changed (searches recorded; `caught_elsewhere` column with the count of 5 of 13 printed; line-number cost printed by `rates.py`; dates as constants; SAME group split, H45-r9-4 set to "other", both strict readings, trigger verbatim, SAME-agreement exit)

**Location:** `docs/reviews/code-review-rubric-2026-12-15-fix-drift-unverified-claim-score.md:27-31`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each stated change against `git diff f6793415..ce9b6914` and the regenerated outputs. It does not re-verdict the pass-1 findings themselves.
**Legibility-target:** for-orchestrator-synthesis

- The diff changes one line of `replay-verdicts.tsv`: `-H45-r9-4	holds	list` / `+H45-r9-4	holds	other`.
- In `rates.py`, the group `{"H45-r9-2", "H45-r9-5", "H55-r9-1"}` became `{"H45-r9-2", "H55-r9-1"}`.
- `rates.py:157` has `weeks = (date(2026, 12, 15) - date(2026, 10, 25)).days / 7`.
- `rates.py:66-67` exits with `"SAME group disagrees on verdict, extent or shape"`; mutation E3 triggered it.
- `rates.txt` prints `distinct wrong claims caught by no other pass: 5 of 13` and both strict lines.

**Evidence:** `runs/fix-drift-unverified-score-2026-12-15/rates.py:31-67,128-160`; `rates.txt`; `$S/exec-log.txt` (E1, E3)

---

## Claim 3b: "One denominator now (84/97, about 6 in 7)" (rubric A6)

**Location:** `docs/reviews/code-review-rubric-2026-12-15-fix-drift-unverified-claim-score.md:32`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the denominators used in the owner question (doc `:176-194`). It does not judge whether the remaining mix matters to the owner.
**Legibility-target:** for-author

The headline line uses distinct claims: "84 of 97 distinct flagged claims were true (about 6 in 7)" (doc `:184`). Option [2] in the same entry uses the row count: "14 of 15 such claims held" (doc `:190`). Counted as distinct claims, line numbers are 13 of 14 holding (E7: rows 15/14 hold; distinct 14/13 hold). That is because H45-r9-2 and H55-r9-1 form one SAME group (`rates.py:43`). The precise version would be "13 of 14 such claims held", or "14 of 15 such rows".

**Evidence:** doc `:184,190`; `rates.py:43`; `$S/exec-log.txt` (E7)

---

## Claim 4: Rubric C3, C4, C5, C6, C8, C10, C12, C13 "Fixed (ce9b6914)"

**Location:** `docs/reviews/code-review-rubric-2026-12-15-fix-drift-unverified-claim-score.md:42-52`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the presence of each named change at 6afd43e7. It does not establish that the acknowledged rows (C1, C2, C7, C9, C11, C14, C15) were right to stay open.
**Legibility-target:** for-orchestrator-synthesis

- C3: the R33 note now says what is missing (doc `:100`).
- C4: doc `:140` gives 13 of 65.
- C5: the header has `"finding_severity"` and `"wrong_extent"` (`build-replay-table.py:58-59`).
- C6: the shape names match the brief, and blank shapes print `"(text not recorded)"` (`rates.py:88`).
- C8 and C10: doc `:202-206` gives the file list and run order.
- C12: doc `:174`.
- C13: all six self-checks exist, and three were triggered by mutation (E3).

**Evidence:** doc `:100,140,174,202-206`; `build-replay-table.py:57-59`; `rates.py:51-67,88`; `$S/exec-log.txt`

---

## Claim 5: "$0.195 per Sonnet 5.5 call matches the replay envelopes (mean 0.1951)."

**Location:** `docs/reviews/code-review-rubric-2026-12-15-fix-drift-unverified-claim-score.md:71`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the mean of the ten `total_cost_usd` values. It does not establish that the CLI's figure equals list price.
**Legibility-target:** for-orchestrator-synthesis

The mean over `claude-sonnet-5-5/run*/raw-envelope.json` is 0.1951 (E5).

**Evidence:** `runs/fix-drift-replay-2026-12-15/claude-sonnet-5-5/run{1..10}/raw-envelope.json`; `$S/exec-log.txt` (E5)

---

## Claim 6: "121 rows found, 113 scored: 94 hold (94/113, 83%), 19 are wrong (9 of those in a material way), 8 cannot be told. ... 84 of 97 distinct claims holding (87%) and 13 wrong (6 material)."

**Location:** `docs/working/research-2026-12-15-fix-drift-unverified-claim-score.md:10`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the arithmetic over the committed TSVs. It does not re-verdict individual rows (judgments), apart from those spot-checked in Claims 24–31.
**Legibility-target:** for-orchestrator-synthesis

A fresh `rates.txt` prints `all rows 121 holds 94/113 (83%) wrong 19/113 (material 9) cannot tell 8` and `distinct claims (repeats once) rows 105 holds 84/97 (87%) wrong 13/97 (material 6) cannot tell 8`.

**Evidence:** `runs/fix-drift-unverified-score-2026-12-15/rates.txt:1,48`; `$S/rates.txt`

---

## Claim 7: "About one claim in seven that it flags is false."

**Location:** `docs/working/research-2026-12-15-fix-drift-unverified-claim-score.md:11`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers 13/97 = 0.134 (1 in 7.5). It does not cover the row-level rate (19/113, about 1 in 6).
**Legibility-target:** for-orchestrator-synthesis

The python3 result is 13/97 = 0.13402 (E6).

**Evidence:** `rates.txt:48`; `$S/exec-log.txt` (E6)

---

## Claim 8: "Three of the four shapes the prompt names have such a row ... The fourth, another file's order, has one row in all, and it is wrong. Only the residue ("other") passes the rule"

**Location:** `docs/working/research-2026-12-15-fix-drift-unverified-claim-score.md:12`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the `caught_elsewhere` and shape columns. It does not establish the correctness of the `caught_elsewhere` judgments beyond Claims 29–31.
**Legibility-target:** for-orchestrator-synthesis

`rates.txt` lists rows that are wrong and `caught elsewhere: no`, by shape:
- contents: H55-r4-4, H55-r5-4/R38;
- line: R43;
- list: R25, R60.

The output also shows `shape: another file's order rows 1 holds 0/1`, and `other`'s only wrong row, H55-r7-1, is `caught elsewhere: yes`.

**Evidence:** `rates.txt:15-46`

---

## Claim 9: "Of the 19 rows whose outcome a fix-drift commit body records, I score 16 of 17 as holding, with 2 I cannot tell; the loops said 18 of 19. That tally covered only 19 of the 65 recorded rows"

**Location:** `docs/working/research-2026-12-15-fix-drift-unverified-claim-score.md:13`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the `cycle` set in `rates.py` against `recorded-verdicts.tsv`. It does not establish the cycle's original count (it lives in the cycle record).
**Legibility-target:** for-orchestrator-synthesis

`rates.txt` prints `the cycle's 19 commit-body rows rows 19 holds 16/17 (94%) ... cannot tell 2`. In `loop_says`, 18 of the 19 cycle rows say "holds", and R38 says "wrong (finding true)". The two rows I cannot tell are R09 and R33.

**Evidence:** `rates.py:27-28`; `recorded-verdicts.tsv`; `rates.txt:34`

---

## Claim 10: "mine agree with the loop's on 57 and contradict it on 1 (R36 ...). On 7 I cannot tell. One more loop verdict (R42) was "holds" until the next review pass corrected it."

**Location:** `docs/working/research-2026-12-15-fix-drift-unverified-claim-score.md:14`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the `agree` column. It does not establish the column's per-row correctness.
**Legibility-target:** for-orchestrator-synthesis

`rates.txt` prints `agree 57, contradict 1, open (I cannot tell) 7`. The only `agree=no` row is R36. The open rows are R09, R26–R29, R33 and R61. R42's `loop_says` is `partly wrong (first recorded as holds)`.

**Evidence:** `rates.txt:35`; `recorded-verdicts.tsv`

---

## Claim 11: "Sonnet 5.5 became the default on 2026-12-14 (e48e454c). In the replay its rows hold 13 of 19 times (68%), against 52 of 58 (90%) for the recorded rows, most of which ran on Haiku 4.5."

**Location:** `docs/working/research-2026-12-15-fix-drift-unverified-claim-score.md:15`
**Type:** Reference / Configuration
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the date, the commit and the two rates, plus `DEFAULT_MODEL` being Haiku 4.5 from ad33ce20 (2026-08-20) to e48e454c^. It does not establish which model each loop actually ran, since `--model` could override the default.
**Legibility-target:** for-orchestrator-synthesis

- e48e454c is dated 2026-12-14, and its message says "DEFAULT_MODEL moves from claude-haiku-4-5-20251001 to claude-sonnet-5-5".
- `git log -G'DEFAULT_MODEL *='` shows only ad33ce20 and e48e454c.
- `rates.txt` prints `replay, model S55 ... holds 13/19 (68%)` and `recorded ... holds 52/58 (90%)`.

**Evidence:** `git show e48e454c`; `scripts/lite-review.py:91` at e48e454c^; `rates.txt:4,8`

---

## Claim 12: "The search returns **80 commits**", with 821d26d46 as the last fix commit of row 77's change, followed by a wording commit and the handoff marker, merged 2026-10-28 (68287ee22)

**Location:** `docs/working/research-2026-12-15-fix-drift-unverified-claim-score.md:22-25`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the count and the branch history. It does not establish that "fix-drift" in a body always means the check ran.
**Legibility-target:** for-orchestrator-synthesis

- `searches.txt` regenerates with `80`.
- `68287ee22^1..68287ee22^2` lists, in this order: c830ae35c feat, 26c1af680 docs, `821d26d46 ... fix: address review iteration 1 of the fix-drift widening`, `3af99c0f3 docs: confirming-pass wording`, `4695470b9 handoff: ready`.
- 68287ee22 is dated 2026-10-28.

**Evidence:** `searches.txt:2`; `git log 68287ee22^1..68287ee22^2`

---

## Claim 13: "Only 7 of their bodies name an unverified-claim outcome: 1163216d6 (4 rows), 930026608 (2), 6100db706 (3), 4b1253977 (3), 5149d84ee (4), c20c7bc92 (2) and 8f6f1b0cc (1). ... Three more bodies record outcomes without the label: 60c403468, 605064072 and 43ef08d71."

**Location:** `docs/working/research-2026-12-15-fix-drift-unverified-claim-score.md:25`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers which of the 80 bodies contain "unverified", and the per-body row counts in `recorded-rows.tsv`. It does not establish that no other body records an outcome in other words.
**Legibility-target:** for-orchestrator-synthesis

Ten of the 80 bodies contain "unverified". The three not listed (f2ae09fcb, 637a84e23, 3af99c0f3) mention it but record no outcome. For example, 3af99c0f3 says "an unverified claim may check out". All ten named SHAs are among the 80. The `record` column gives 4+2+3+3+4+2+1 = 19 rows for the seven.

**Evidence:** `git log -1 --format=%B` over the 80; `recorded-rows.tsv`

---

## Claim 14: "The last search lists 154 commits. Every search above is in `searches.sh.txt`, and its output ... is `searches.txt`."

**Location:** `docs/working/research-2026-12-15-fix-drift-unverified-claim-score.md:30-35`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all four quoted searches and their counts. It does not cover the doc's prose reading of the matched records.
**Legibility-target:** for-orchestrator-synthesis

Running `sh runs/fix-drift-unverified-score-2026-12-15/searches.sh.txt` from the repo root gives output identical to `searches.txt`, which ends in `154`. The script holds the four searches at doc `:22,30-32`.

**Evidence:** `runs/fix-drift-unverified-score-2026-12-15/searches.sh.txt:10-20`; `$S/searches.txt`

---

## Claim 15a: "29 with at least one finding labelled "unverified claim", giving 59 rows (R01–R59); 2 whose findings fit the class but are not labelled, giving 6 rows (R60–R65)"

**Location:** `docs/working/research-2026-12-15-fix-drift-unverified-claim-score.md:38-39`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers row counts and distinct ranges in `recorded-rows.tsv`, with a range used as a proxy for a run. It does not establish that two runs never share a range.
**Legibility-target:** for-orchestrator-synthesis

R01–R59 carry 29 distinct ranges once the "~" and "(inferred)" markers are stripped. R60–R62 are `657d6aa4..bfb38833` and R63–R65 are `~4e1f5004..1bf2bf6f`, so 2 runs.

**Evidence:** `recorded-rows.tsv`

---

## Claim 15b: "24 with no findings (counted while reading the records; no file here lists them)"

**Location:** `docs/working/research-2026-12-15-fix-drift-unverified-claim-score.md:40`
**Type:** Configuration
**Verdict:** Unverifiable
**Confidence:** High
**Verification mode:** static
**Scope:** Covers nothing beyond the doc's own disclosure. It does not establish 24 or the total of 61.
**Legibility-target:** for-orchestrator-synthesis

(paraphrased — no quote available because the claim is about the absence of a committed list) No committed file lists the 24 runs. Verifying the number would mean re-reading every record, as rubric C1 acknowledges.

**Evidence:** doc `:40`; rubric `:40`

---

## Claim 16: "R26–R29 are four notes whose text no record keeps."

**Location:** `docs/working/research-2026-12-15-fix-drift-unverified-claim-score.md:43`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers 60c403468's body. It does not establish that no uncommitted copy exists.
**Legibility-target:** for-orchestrator-synthesis

60c403468's body says "(its other four notes checked out against the files they cite)" and gives no text. `recorded-rows.tsv` has `prose_at_B` = `not recoverable` for R26–R29.

**Evidence:** `git show 60c403468`; `recorded-rows.tsv`

---

## Claim 17: "holds 30 runs: ten fix ranges, each replayed on Haiku 4.5, Haiku 5.5 and Sonnet 5.5 ... the 6 rows the script's parser dropped ... **56 rows**: Haiku 4.5 10, Haiku 5.5 26, Sonnet 5.5 20"

**Location:** `docs/working/research-2026-12-15-fix-drift-unverified-claim-score.md:45`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the directory layout, the distinct ranges per model, and the extraction counts. It does not establish that the extractor finds every unverified row in an unexpected layout.
**Legibility-target:** for-orchestrator-synthesis

Each model directory has run1–run10 with 10 distinct `range` values. `rates.txt` gives `replay rows 56` and `replay, parsed rows only rows 50` (56 − 50 = 6), with per-model counts of 10, 26 and 20.

**Evidence:** `runs/fix-drift-replay-2026-12-15/*/run*/findings.json`; `rates.txt:2-3,6-8`

---

## Claim 18: "Six research subagents ran the per-row checks ... I then re-checked 11 rows by hand ... All 11 agreed." (also the f6793415 Notes)

**Location:** `docs/working/research-2026-12-15-fix-drift-unverified-claim-score.md:54`
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the verdict categories the sentence gives the named rows. It does not establish the process, which is session history.
**Legibility-target:** for-orchestrator-synthesis

The bracket labels match the TSVs:
- H55-r2-1, H55-r4-4, H55-r4-5, H55-r8-1, R25 and R60 are wrong, and S55-r6-1 is "cannot tell".
- R17, R31 and H45-r9-2 hold, and R43 is wrong.

(paraphrased — no quote available because the process left no committed artefact) That the subagents ran and that the hand re-checks happened cannot be checked. I re-checked R25, R36, R43, R60 and H55-r4-4 myself (Claims 24, 28–31), and they agree with the TSVs.

**Evidence:** `replay-scored.tsv`; `recorded-verdicts.tsv`

---

## Claim 19: "`rates.py` computes every rate, count, share, weekly rate and cost estimate below with python3" (also `rates.py:2-4`: "every derived number the research doc quotes")

**Location:** `docs/working/research-2026-12-15-fix-drift-unverified-claim-score.md:60`
**Type:** Architectural
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers which doc numbers appear in `rates.txt`. Every number not printed was recomputed and is correct; the claim's breadth is what is imprecise.
**Legibility-target:** for-author

`rates.txt` prints the rates, shapes, strict readings, line-number shares, costs and weekly rates. Some doc numbers are not printed by `rates.py`:
- "19 of the 65 recorded rows (29%)" (doc `:170`; 19/65 = 0.292, correct);
- "the loops said 18 of 19" (`:13`);
- "13 of the 65 ... 9 ... 4" (`:140`);
- "61 / 29 / 2 / 24 / 6" runs (`:37-41`);
- "about 6 in 7" and "one in seven" (`:11,184`).

The precise version would be: "computes every rate and the cost and weekly estimates; the run and record counts were counted while reading."

**Evidence:** `rates.py:1-10`; `rates.txt`; `$S/exec-log.txt` (E6)

---

## Claim 20: Rates table (All 94/113 ... cycle 16/17)

**Location:** `docs/working/research-2026-12-15-fix-drift-unverified-claim-score.md:66-76`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every cell against a fresh `rates.txt`. It does not cover the row judgments.
**Legibility-target:** for-orchestrator-synthesis

All nine rows match `rates.txt` lines 1-8, 34 and 48 cell for cell. Examples: `replay, parsed rows only rows 50 holds 37/49 (76%) wrong 12/49 (material 5) cannot tell 1`, and `replay, model H55 rows 26 holds 19/26 (73%) wrong 7/26 (material 3)`.

**Evidence:** `rates.txt`; `$S/rates.txt`

---

## Claim 21: Shape table (contents 53/64 ... text not recorded 4)

**Location:** `docs/working/research-2026-12-15-fix-drift-unverified-claim-score.md:80-87`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every cell. It does not cover the shape assignments, which are judgments.
**Legibility-target:** for-orchestrator-synthesis

`rates.txt:10-27` matches every row. Examples: `shape: what a list includes rows 12 holds 6/11 (55%) wrong 5/11 (material 4) cannot tell 1` (recorded `5/7`, replay `1/4`), and `shape: other rows 25 holds 21/22 (95%) ... cannot tell 3`.

**Evidence:** `rates.txt:10-27`

---

## Claim 22: "They are the ten ranges after which a full pass found faults (decision-log row 92's answer key)."

**Location:** `docs/working/research-2026-12-15-fix-drift-unverified-claim-score.md:90`
**Type:** Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers row 92's description. It does not establish that the replay's ten ranges are exactly row 92's ten; that would need the replay research doc.
**Legibility-target:** for-orchestrator-synthesis

Row 92 says "Over the ten runs a pass followed, that pass found 52 rows in the fixes' lines" (`docs/decisions/log.md:115` at 73dcbd30). The replay has 10 distinct ranges per model.

**Evidence:** `docs/decisions/log.md:115` (73dcbd30)

---

## Claim 23: "Thirteen groups of rows flag the same prose ... or a replay row that is also a recorded row (R36, R38, R40)."

**Location:** `docs/working/research-2026-12-15-fix-drift-unverified-claim-score.md:91`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the count and the recorded members. Group correctness is Claim 53.
**Legibility-target:** for-orchestrator-synthesis

`SAME` has 13 sets (`rates.py:32-44`). The only recorded members are R36, R38 and R40. Total rows 121, minus 16 merged, gives 105 distinct.

**Evidence:** `rates.py:31-45`; `rates.txt:48`

---

## Claim 24: R36: "The file is 187 bytes of ASCII text left from a PNG: it has no `0x89` signature and its highest byte is 126. The next pass's fact-check rated it Mostly accurate (rubric A17)."

**Location:** `docs/working/research-2026-12-15-fix-drift-unverified-claim-score.md:96`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the fixture at 125fe9fc and rubric A17 at 73dcbd30. It does not cover the minor-versus-material label.
**Legibility-target:** for-orchestrator-synthesis

`git show 125fe9fc:test/skills/fact-check/fixtures/tc-7.3-binary-content.md` is 187 bytes, starts `b'PNG\n\nIHD'`, has max byte 126, and does not start with 0x89. A17 reads "the fixture is 187 bytes of ASCII text left from a PNG header ... | Mostly accurate".

**Evidence:** `test/skills/fact-check/expected-verdicts.bash:143` (125fe9fc); `docs/reviews/code-review-rubric-2026-11-26-report-fixtures-review-fix-loop.md` A17

---

## Claim 25: R42: "The loop's first record (605064072) said the history file holds "the raw result" (holds). The next pass's fact-check (row B1) found that it holds a one-line summary, and the record was amended to "partly wrong"."

**Location:** `docs/working/research-2026-12-15-fix-drift-unverified-claim-score.md:97`
**Type:** Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the record at 605064072 and the amended record at 73dcbd30. The B1 row itself was read only through the research doc's B4 entry.
**Legibility-target:** for-orchestrator-synthesis

The record at 605064072 has: "The history file holds the probe command (line 15) and the raw result (line 7) (holds)". At 73dcbd30 it reads "a one-line record of the result". `| B4 | ... said "(holds)" of the "raw result" item | Fixed: "partly wrong; fixed in pass 2, B1"` (`docs/working/research-2026-12-01-decision-records-match-what-runs.md:76`).

**Evidence:** `docs/working/research-2026-12-01-decision-records-match-what-runs.md:62,76` (73dcbd30); `git show 605064072`

---

## Claim 26: R33: "the comment counts "1,115" break positions over "the line as it stood at 5ff17c20" but names no file ... The loop clarified the prose afterwards (4b125397)."

**Location:** `docs/working/research-2026-12-15-fix-drift-unverified-claim-score.md:100`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the comment at c4a6e020 and 4b125397's change. It does not establish R09's "in no commit" (absence not searched) or the 1,115 count itself.
**Legibility-target:** for-orchestrator-synthesis

At c4a6e020, `test/scripts/build-loop-orchestrator.bats:1355` reads `# that is a path (a break at every character position of the line as it stood at 5ff17c20, 1,115 of them, piped`. 4b125397 (dated after it) changes that line, and its subject is "test: say which line the paste case's sweep comment counts".

**Evidence:** `test/scripts/build-loop-orchestrator.bats:1353-1356` (c4a6e020); `git show 4b125397`

---

## Claim 27: The wrong-rows table: 13 distinct claims, with their shapes, severities and "also found by" rubric rows (A14, A15, A17, A25, A44, R1 (Incorrect), B1)

**Location:** `docs/working/research-2026-12-15-fix-drift-unverified-claim-score.md:107-121`
**Type:** Reference / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the table against `rates.txt`'s wrong-row list and the existence and subject of each cited rubric row at 73dcbd30. It does not re-verdict the minor/material labels.
**Legibility-target:** for-orchestrator-synthesis

- The 13 items match `rates.txt`'s 19 wrong rows, collapsed by SAME. 6 are material.
- At 73dcbd30, A14 (egress: "For the dev cycle" still "(filled in at the end)"), A15 ("The first lines of the four ... tc-7.x reports"), A17, A25 ("187 bytes of text left from a PNG file's header") and A44 (`classify_path`'s docstring) all exist with matching subjects.
- Every-pass R1 carries `Incorrect (high confidence)`.

**Evidence:** `rates.txt:37-46`; the five rubric files at 73dcbd30

---

## Claim 28: H55-r4-4: "the sentence is still on main (`docs/working/research-2026-11-26-egress-android-review-fix-loop.md:117`)" and "S1 does not mention "concurrency between sessions and outside parties' text""

**Location:** `docs/working/research-2026-12-15-fix-drift-unverified-claim-score.md:112,197`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers line 117 at 73dcbd30 and on current main, and S1's text. It does not establish that no review pass ever discussed it.
**Legibility-target:** for-orchestrator-synthesis

Line 117 reads: "constraint S1 in `docs/constraints.md`: gates defend against honest slips by a same-uid loop, concurrency between sessions and outside parties' text, not a deliberately hostile loop". The phrase occurs once on main. S1 reads "Gates defend against honest slips by a same-uid loop, not a deliberately hostile one, and no restriction may stop all self-merges." (`docs/constraints.md:15`).

**Evidence:** `docs/working/research-2026-11-26-egress-android-review-fix-loop.md:117` (73dcbd30, main); `docs/constraints.md:15`

---

## Claim 29: R25: "rubric A4 flagged an earlier sentence with the same fact; this prose was written by A4's own fix (db8ec47e) and corrected in 60c403468 after this check asked"

**Location:** `docs/working/research-2026-12-15-fix-drift-unverified-claim-score.md:118`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the authorship of the "thirteen more files" prose and the correction. It does not recount the 8 of 16 files.
**Legibility-target:** for-orchestrator-synthesis

- `git log -S'thirteen more files'` gives only db8ec47e ("address the first review pass").
- At db8ec47e^, line 97 read "and about a dozen more".
- A4 (`:43` of the hook-tests rubric) flags the `:295` sentence "About fifteen files … most with the unset too" and notes the candidate list "got the same correction in the commit that adds this file, after the fix-drift check asked for the count".
- At 60c403468, line 97 reads "thirteen more files; eight of the sixteen have both lines".

**Evidence:** `docs/working/research-2026-11-25-hook-tests-that-cannot-fail.md:97` (db8ec47e^, db8ec47e, 60c403468); `docs/reviews/code-review-rubric-2026-11-25-hook-tests-that-cannot-fail.md:43`

---

## Claim 30: R43: "override-log "rows 88 and 89", "row 161" were file line numbers ... reworded in the next commit"

**Location:** `docs/working/research-2026-12-15-fix-drift-unverified-claim-score.md:120`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the override log at 0299e77b and the next commit. It does not count table rows by any other convention.
**Legibility-target:** for-orchestrator-synthesis

At 0299e77b, file lines 88, 89 and 161 of `docs/reviews/override-log.md` are the `fix/egress-android-review-fix-loop` ×2 and `review/q085` rows cited. The next commit on the doc is `60506407 docs(research): override-log citations name lines, not rows`.

**Evidence:** `docs/working/research-2026-12-01-decision-records-match-what-runs.md:42` (0299e77b); `git log 0299e77b..73dcbd30`

---

## Claim 31: R60: "a diffstat sentence lists 2 of 3 changed files outside `docs/`"

**Location:** `docs/working/research-2026-12-15-fix-drift-unverified-claim-score.md:121`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the numstat. It does not cover the "fixed in the same commit" timing.
**Legibility-target:** for-orchestrator-synthesis

`git diff --numstat c06241f6..657d6aa4` outside `docs/` gives three files: `scripts/lib/rubric-check.sh`, `test/scripts/build-loop-check.bats` and `workflows/pr-prep.md`.

**Evidence:** `git diff --numstat c06241f6..657d6aa4`

---

## Claim 32: "So five wrong claims were found by nothing but this check: H55-r4-4, R25, R38, R43 and R60 (`rates.txt` prints the count from the `caught_elsewhere` column)."

**Location:** `docs/working/research-2026-12-15-fix-drift-unverified-claim-score.md:123`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the count and the membership. `rates.txt` names the R38 group by H55-r5-4 (its sorted first member); both IDs are one SAME group, `{"H55-r5-4", "R38"}`. It does not cover the `caught_elsewhere` judgments beyond Claims 28–31.
**Legibility-target:** for-orchestrator-synthesis

`rates.txt` prints `distinct wrong claims caught by no other pass: 5 of 13: H55-r4-4, H55-r5-4, R25, R43, R60`. `rates.py:40` has `{"H55-r5-4", "R38"}`.

**Evidence:** `rates.txt:49`; `rates.py:40,111-125`

---

## Claim 33: Proposal per shape (53/64, 11 wrong; 6/11 "the lowest rate of the named shapes but 'order'"; 14/15 "the highest of the named shapes", under the 30-row bar; order one wrong row; other 21/22, only slice passing, 22 rows)

**Location:** `docs/working/research-2026-12-15-fix-drift-unverified-claim-score.md:127-134`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the numbers and orderings. It does not cover the rule's application, which is a judgment.
**Legibility-target:** for-orchestrator-synthesis

The named-shape rates are contents 83%, order 0%, line 93% and list 55% (`rates.txt:13-27`).

**Evidence:** `rates.txt:10-27`

---

## Claim 34: "`counts-written-from-recollection-not-command-output`, FP-153 in `docs/failure-patterns.md`"

**Location:** `docs/working/research-2026-12-15-fix-drift-unverified-claim-score.md:132`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the entry's existence and symptom. It does not judge its relevance.
**Legibility-target:** for-orchestrator-synthesis

The entry reads `- **FP-153** 2026-09-12 symptom:counts-written-from-recollection-not-command-output cause:unverified-claim ...` (`docs/failure-patterns.md:295` at 73dcbd30).

**Evidence:** `docs/failure-patterns.md:295` (73dcbd30)

---

## Claim 35: "The records show 65 in 7.3 weeks (2026-10-25 to 2026-12-15), about 9 a week ... about one false claim in seven distinct ones (13 of 97), 6 of them material, and five that no other pass caught."

**Location:** `docs/working/research-2026-12-15-fix-drift-unverified-claim-score.md:136`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the arithmetic. It does not establish that every one of the 65 rows falls inside those dates.
**Legibility-target:** for-orchestrator-synthesis

`rates.txt` prints `recorded rows: 65 in 7.29 weeks, 8.9 a week`. 51 days / 7 = 7.29 (E6).

**Evidence:** `rates.py:156-160`; `rates.txt:63`

---

## Claim 36: "Line numbers are 15 of the 121 rows (12.4%; 14 of 105 distinct claims). Fifteen more line-number rows (to reach 30) means about 121 more findings at that share."

**Location:** `docs/working/research-2026-12-15-fix-drift-unverified-claim-score.md:138`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the arithmetic. It does not cover whether the share is stable.
**Legibility-target:** for-orchestrator-synthesis

`rates.txt` prints `line-number rows: 15 of 121 rows (12.4%); 14 of 105 distinct claims (13.3%)` and `findings needed at the all-row share: 121`.

**Evidence:** `rates.txt:57-58`

---

## Claim 37: "Its 20 replay rows include no line-number claim at all ... Haiku 4.5 (5 in 10 runs) needs about 30 runs, about $4 at list price ($0.135 a call), and Haiku 5.5 (3 in 10) about 50 runs, about $0.62"

**Location:** `docs/working/research-2026-12-15-fix-drift-unverified-claim-score.md:139`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the counts, the `COST` constants against the envelopes, and the arithmetic. It does not establish that `total_cost_usd` equals list price.
**Legibility-target:** for-orchestrator-synthesis

- The envelope means are H45 0.1353, H55 0.0124 and S55 0.1951, equal to `COST = {"H45": 0.1353, "H55": 0.0124, "S55": 0.1951}` (`rates.py:147`).
- `rates.txt` prints `replay on H45: 5 line-number rows in 10 runs; 30 runs, about $4.06`, `replay on H55: 3 ...; 50 runs, about $0.62` and `replay on S55: 0 line-number rows in 10 runs (20 unverified rows)`.

**Evidence:** `rates.py:146-155`; `rates.txt:59-62`; `$S/exec-log.txt` (E5)

---

## Claim 38: "at least 16 weeks at the recorded rate of 7 line-number rows in 7.3 weeks (0.96 a week)"

**Location:** `docs/working/research-2026-12-15-fix-drift-unverified-claim-score.md:140`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the arithmetic. The computed wait is 15.6 weeks, so "at least 16" holds when counted in whole weeks (after 15 weeks, 14.4 rows). It does not establish the rate under Sonnet 5.5.
**Legibility-target:** for-orchestrator-synthesis

`rates.txt` prints `line-number rows 7, 0.96 a week, 15.6 weeks to 15 more`.

**Evidence:** `rates.txt:63`

---

## Claim 39: "13 of the 65 recorded rows could not be tied to a file line from their record alone; 9 were matched by hand (marked "~" in A2) and 4 not at all (R26–R29)."

**Location:** `docs/working/research-2026-12-15-fix-drift-unverified-claim-score.md:140`
**Type:** Configuration
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the counts in `recorded-rows.tsv`. The imprecision is the pointer "marked "~" in A2".
**Legibility-target:** for-author

The counts hold:
- 9 rows have "~" in `prose_at_B`: R01, R19–R23, R63, R64 and R65.
- R26–R29 have `not recoverable`.

The pointer is ambiguous, because "~" also marks inferred ranges in A2's Range column, which is the only use the Method explains ("the table marks it "~"", `:53`). R05, R39 and R40 carry "~" only on the range. A reader counting "~" rows in A2 gets 12, not 9. The precise version would be: "marked "~" in A2's PATH:LINE column".

**Evidence:** `recorded-rows.tsv`; doc `:53,140`

---

## Claim 40: "it barely moves (37/49 against 42/55)" and "94/103 (91%) ... or 104/113 (92%) ... every named shape but "order" has a material wrong row that no full pass caught: R38, R43 and R60."

**Location:** `docs/working/research-2026-12-15-fix-drift-unverified-claim-score.md:146-148`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the printed numbers and the material, uncaught rows per shape. It does not cover the material labels themselves.
**Legibility-target:** for-orchestrator-synthesis

`rates.txt` prints `material only, minor-wrong rows dropped: holds 94/103 (91%)` and `... counted as holding: 104/113 (92%)`. R38 (contents), R43 (line) and R60 (list) are `material` and `caught elsewhere: no`.

**Evidence:** `rates.txt:2-3,51-53,37-46`

---

## Claim 41: "Failure-pattern grep: FP-211 ... The cause tag `unverified-claim` in that file is a cause category"

**Location:** `docs/working/research-2026-12-15-fix-drift-unverified-claim-score.md:154-157`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the grep at 73dcbd30. It does not cover later entries.
**Legibility-target:** for-orchestrator-synthesis

`grep -inE 'lite-review|fix-drift'` matches only `FP-211 ... symptom:lite-review-dropped-numbered-finding-rows-it-could-not-parse-without-notice` (`:353`). The cause table has `| 9 | `unverified-claim` | a number, enumeration or artifact was asserted without being checked |` (`:67`).

**Evidence:** `docs/failure-patterns.md:67,353` (73dcbd30)

---

## Claim 42: "`scripts/harness-feedback.py`'s docstring says `pending` exits 3 when a file cannot be read. At 847b9f6f a permission-denied file gives exit 2, because `pending` catches only `Usage`."

**Location:** `docs/working/research-2026-12-15-fix-drift-unverified-claim-score.md:165,198`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the FILE argument at 847b9f6f. It does not cover the STORED copies (same `parsed()` path) or later commits.
**Legibility-target:** for-orchestrator-synthesis

- The docstring says `pending exits 3 when a file cannot be read or compared.` (`scripts/harness-feedback.py:28`).
- `parsed()` catches only `except Usage as exc:` (`:603`).
- `read_text` raises the OSError from `open(path, "rb")` (`:92`).
- `main` handles that error: `except OSError as exc: ... return 2` (`:677-679`).
- E4 ran `pending` on a mode-000 file as uid 1000. The output was exit 2, `[Errno 13] Permission denied`.

**Evidence:** `scripts/harness-feedback.py:28,85-99,592-613,667-679` (847b9f6f); `$S/hfprobe/out.txt`; `$S/exec-log.txt` (E4)

---

## Claim 43: Row 77's trigger "reads "Revisit (narrow the class) if unverified-claim findings almost always check out". The scored count is 84 of 97 ... 13 of 19 ... 19 of the 65 recorded rows (29%)"

**Location:** `docs/working/research-2026-12-15-fix-drift-unverified-claim-score.md:170`
**Type:** Reference / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the verbatim quote, the date and the numbers. It does not judge "almost always".
**Legibility-target:** for-orchestrator-synthesis

At 73dcbd30, row 77 (`docs/decisions/log.md:100`, dated 2026-10-25) contains the exact string "Revisit (narrow the class) if unverified-claim findings almost always check out". 19/65 = 0.292.

**Evidence:** `docs/decisions/log.md:100` (73dcbd30); `$S/exec-log.txt` (E6)

---

## Claim 44: "Q-194 [2] is the owner's 2026-10-22 answer that widened the fix-drift check"

**Location:** `docs/working/research-2026-12-15-fix-drift-unverified-claim-score.md:172,182`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the archive entry. It does not cover the answer file itself.
**Legibility-target:** for-orchestrator-synthesis

The archive has `### Q-194 · decision-031-t4-fix-drift-miss` and `**Answered (docs/human-author/answers-10-22-26.txt): [2], widen the drift check.**`. Row 77's rationale opens "User answer to Q-194 ([2])".

**Evidence:** `docs/working/questions-archive.md:4421-4425` (73dcbd30)

---

## Claim 45: "84 of 97 distinct flagged claims were true (about 6 in 7). 13 were false, 6 of them badly, and 5 of the false ones were caught by nothing else."

**Location:** `docs/working/research-2026-12-15-fix-drift-unverified-claim-score.md:184`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the numbers. 84/97 = 0.866 against 6/7 = 0.857. It does not cover option [2]'s denominator (Claim 46).
**Legibility-target:** for-orchestrator-synthesis

`rates.txt:48-49` supports all four numbers.

**Evidence:** `rates.txt:48-49`

---

## Claim 46: "**[2] Drop line-number claims** | The prompt stops flagging cited line numbers; 14 of 15 such claims held"

**Location:** `docs/working/research-2026-12-15-fix-drift-unverified-claim-score.md:190`
**Type:** Configuration
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the denominator. The direction and the rate (93% either way) are right.
**Legibility-target:** for-author

14 of 15 is the row count. The entry's headline counts distinct claims (84 of 97). As distinct claims, line numbers are 13 of 14 holding, because H45-r9-2 and H55-r9-1 are one SAME group (`rates.py:43`) and both hold. So the owner entry still mixes the two denominators that rubric A6 says were unified. The precise version would be "13 of 14 such claims held".

**Evidence:** doc `:184,190`; `rates.py:43`; `$S/exec-log.txt` (E7)

---

## Claim 47: "[2] means a prompt change to `PROMPT_FIX_DRIFT` in `scripts/lite-review.py`, its pinned test, and a decision-log row amending row 77."

**Location:** `docs/working/research-2026-12-15-fix-drift-unverified-claim-score.md:194`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the existence of the constant and the pinning test at 73dcbd30. It does not establish which test cases a narrowing would change.
**Legibility-target:** for-orchestrator-synthesis

The constant exists: `PROMPT_FIX_DRIFT = """The diff below is a FIX COMMIT ...` (`scripts/lite-review.py:118`). The test file says `# PROMPT_FIX_DRIFT makes it run, so these tests pin what the script actually` (`test/lite-review-fix-drift-prompt.bats:8`). Row 77 says "Pinned in `test/lite-review-fix-drift-prompt.bats`".

**Evidence:** `scripts/lite-review.py:118`; `test/lite-review-fix-drift-prompt.bats:8,58-60`; `docs/decisions/log.md:100` (all 73dcbd30)

---

## Claim 48: Appendix run order (steps 1–4) and "The tables below are generated by `appendix.py`"

**Location:** `docs/working/research-2026-12-15-fix-drift-unverified-claim-score.md:200-210`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the regeneration from the committed inputs and the doc's copy. It does not cover the judgment content of the TSVs.
**Legibility-target:** for-orchestrator-synthesis

Every step regenerates identically (E1). The doc ends byte-for-byte with `appendix.md.txt`.

**Evidence:** `$S/exec-log.txt` (E1); `$S/appendix.md.txt`

---

## Claim 49: "The three dicts below hold the judgments made on the wrong rows ...; the script exits if they do not cover exactly the rows scored wrong."

**Location:** `runs/fix-drift-unverified-score-2026-12-15/build-replay-table.py:6-7`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers key-set equality and the exit happening before any output. `CAUGHT_ELSEWHERE` is derived from `ALSO_FOUND`'s keys (`:31`), so its check can never fail independently.
**Legibility-target:** for-orchestrator-synthesis

The check is `if set(d) != wrong: sys.exit(f"{name} keys differ from the wrong rows: ...")` (`:53-54`), and it runs before `csv.writer` (`:57`). In E3, setting H55-r4-4 to "holds" gave exit 1, 0 bytes of stdout, and `WRONG_EXTENT keys differ from the wrong rows: ['H55-r4-4']`.

**Evidence:** `build-replay-table.py:1-65`; `$S/mut/b.err`

---

## Claim 50: "It exits if a run's findings.json holds an unverified-claim row the reply text did not give."

**Location:** `runs/fix-drift-unverified-score-2026-12-15/extract-replay-rows.py:7`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the stated case. The check compares counts (domain `"unverified claim"` rows in findings.json against extracted rows matched to any finding by path and title), so it also exits on the converse. It does not establish per-row identity when the two counts happen to offset.
**Legibility-target:** for-orchestrator-synthesis

The check is `kept = sum(1 for x in fj["findings"] if x.get("domain") == "unverified claim")` and `if kept != found: sys.exit(...)` (`:41-44`). It runs before `json.dump` (`:45`). In E3, adding one fake row to `claude-sonnet-5-5/run1/findings.json` gave exit 1, 0 bytes of stdout, and `findings.json has 2 unverified-claim rows, the reply gave 1`.

**Evidence:** `extract-replay-rows.py:1-46`; `$S/mut/ext.err`

---

## Claim 51: "The input checks at the top exit before anything is printed, so a bad edit cannot regenerate rates.txt quietly."

**Location:** `runs/fix-drift-unverified-score-2026-12-15/rates.py:8-9`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the checks at `:51-67` (verdict vocabulary, extent/caught against verdict, recorded IDs, the cycle set, SAME IDs and agreement), which all run before the first `print` at `:80`. It does not establish that a SAME group with wrong membership but agreeing columns would be caught.
**Legibility-target:** for-orchestrator-synthesis

In E3, giving S55-r2-3 `wrong_extent=material` gave exit 1, 0 bytes of stdout, and `rates.py: SAME group disagrees on verdict, extent or shape: ['H55-r2-1', 'R36', 'S55-r2-3']`.

**Evidence:** `rates.py:47-80`; `$S/mut/r.err`

---

## Claim 52: The `SAME` groups: "Rows about the same prose at the same commit" (and H45-r9-4 with shape "other")

**Location:** `runs/fix-drift-unverified-score-2026-12-15/rates.py:29-45`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers each group's range and PATH:LINE overlap and claim text, read from `replay-scored.tsv` and `recorded-rows.tsv`. It does not re-read every prose line at B.
**Legibility-target:** for-orchestrator-synthesis

- All 13 groups share one range.
- Each group names overlapping lines and the same quoted prose. Examples: all three 187-byte rows cite `expected-verdicts.bash` at 125fe9fc; `H45-r9-4` (`rubric ...:84`, "206 ... 224") and `R40` (`bats --count gives 206 and 224`) are both `other`.
- H55-r9-1's location reads "cited in the rubric A11 and override-log rows", so it straddles H45-r9-2's and H45-r9-5's prose. Joining it to either gives the same distinct count (105).

**Evidence:** `rates.py:31-45`; `replay-scored.tsv`; `recorded-rows.tsv`

---

## Claim 53: "Replay cost per call: mean total_cost_usd of each model's ten envelopes (2026-12-15 replay)."

**Location:** `runs/fix-drift-unverified-score-2026-12-15/rates.py:146-147`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all three constants to 4 decimals.
**Legibility-target:** for-orchestrator-synthesis

E5 gives 0.1353, 0.0124 and 0.1951, matching `COST = {"H45": 0.1353, "H55": 0.0124, "S55": 0.1951}`.

**Evidence:** `rates.py:147`; `$S/exec-log.txt` (E5)

---

## Claim 54: "Recorded rows span decision-log row 77 (2026-10-25) to dispatch (2026-12-15)."

**Location:** `runs/fix-drift-unverified-score-2026-12-15/rates.py:156`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the two dates. It does not establish that every row falls in the span.
**Legibility-target:** for-orchestrator-synthesis

Row 77 is dated `| 77 | 2026-10-25 |`. The brief is dated "2026-12-15".

**Evidence:** `docs/decisions/log.md:100` (73dcbd30); brief header

---

## Claim 55: "The SHAs are fixed, so the output does not change as main moves."

**Location:** `runs/fix-drift-unverified-score-2026-12-15/searches.sh.txt:4`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the hard-coded `from`/`to` and today's identical output. It does not establish that a history rewrite could not change it.
**Legibility-target:** for-orchestrator-synthesis

The script sets `from=821d26d46` and `to=73dcbd30` (`:7-8`). Re-running it today gives output identical to the committed file.

**Evidence:** `searches.sh.txt:7-8`; `$S/searches.txt`

---

## Claim 56: f6793415: "Scores 121 rows (65 recorded ..., 56 from the 2026-12-15 replay) ...: 94 of 113 scored hold, 19 are wrong (9 material), 8 cannot be told"

**Location:** commit f6793415 message
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers these numbers at both f6793415 and 6afd43e7. It does not cover the distinct count (Claim 57).
**Legibility-target:** for-orchestrator-synthesis

The current `rates.txt:1` agrees with the message.

**Evidence:** `rates.txt:1`

---

## Claim 57: f6793415: "83 of 96 distinct claims hold."

**Location:** commit f6793415 message
**Type:** Configuration
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the distinct count. The message matched its own output (`distinct claims (duplicates once) rows 104 holds 83/96`), but that output came from an over-merged SAME group. It does not need a fix: ce9b6914 corrected it, and commit messages are immutable.
**Legibility-target:** for-author

The correct count is 84/97. At f6793415, `{"H45-r9-2", "H45-r9-5", "H55-r9-1"}` joined two sentences, and ce9b6914 split it. Its message says "one SAME group joined two sentences: distinct claims are 84/97". This needs no action; it is recorded for the merge record.

**Evidence:** `git show f6793415:runs/fix-drift-unverified-score-2026-12-15/rates.txt` line 51; `git diff f6793415..ce9b6914 -- .../rates.py`

---

## Claim 58: f6793415: "Every named shape but "order" has a wrong row no full pass caught"

**Location:** commit f6793415 message
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Same as Claim 8.
**Legibility-target:** for-orchestrator-synthesis

The `caught elsewhere: no` rows are listed in `rates.txt:37-46`.

**Evidence:** `rates.txt:37-46`

---

## Claim 59a: ce9b6914 bullets: "154 commits, not 160"; "five ... not four (R25's prose came from rubric A4's own fix)"; "distinct claims are 84/97"; "15 of 121 rows; Sonnet 5.5 made no line-number claim in its 20 replay rows ... 16 weeks or more at 0.96 a week"; scripts "check their inputs and exit before printing"; "replay-rows.json is byte-identical"; the 24 no-finding runs unlisted

**Location:** commit ce9b6914 message
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each bullet against the regenerated outputs and the diff. `replay-rows.json` is absent from `git diff --stat f6793415..ce9b6914` and regenerates byte-identically. It does not cover the owner-question bullet (59b).
**Legibility-target:** for-orchestrator-synthesis

Claims 14, 29, 32, 36–38 and 49–51 cover the substance.

**Evidence:** `git diff --stat f6793415..ce9b6914`; `$S/exec-log.txt` (E1–E3)

---

## Claim 59b: ce9b6914: "the owner question now uses one denominator"

**Location:** commit ce9b6914 message
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Same finding as Claims 3b and 46.
**Legibility-target:** for-author

Option [2]'s "14 of 15 such claims" is a row count, while the rest of the entry counts distinct claims (13 of 14 as distinct).

**Evidence:** doc `:184,190`; `rates.py:43`

---

## Claim 60: 6afd43e7: "fact-check k=1 (50 claims; 4 Incorrect, all doc numbers) and five critics (security none; performance 2; api-consistency 10; test-strategy 9 gaps; tech-debt 8 items). Every amber row is fixed in ce9b6914 ... The fix-drift lite check declined the fix diff on size."

**Location:** commit 6afd43e7 message
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the tallies in the committed pass-1 files and the rubric's status cells. It does not establish that the reviews ran as described (session history).
**Legibility-target:** for-orchestrator-synthesis

- Fact-check: 50 `## Claim` headings; verdicts 35 Verified / 6 Mostly accurate / 4 Incorrect / 5 Unverifiable. The Incorrect ones are claims 11, 23, 29/30 and 31, all doc numbers.
- Performance: findings 1 and 2.
- API consistency: summary rows 1–10.
- Test strategy: G1–G9.
- Tech debt: TD1–TD8.
- Security: `No findings.`
- Rubric A1–A6 all say `✅ Fixed (ce9b6914)`. For the size decline, see Claim 1.

**Evidence:** `docs/reviews/*-p1-2026-12-15-fix-drift-unverified-claim-score.md`; rubric `:27-32`

---

## Claims Requiring Attention

### Incorrect
- **Claim 57** (commit f6793415 message): "83 of 96 distinct claims hold" came from the over-merged SAME group; the correct count is 84/97, already corrected in ce9b6914. Nothing to fix (commit messages are immutable).

### Stale
(none)

### Mostly Accurate
- **Claim 46** (research doc `:190`), with the same root in **Claim 3b** (rubric `:32`) and **Claim 59b** (ce9b6914): option [2]'s "14 of 15 such claims held" is a row count. In distinct claims, the entry's own denominator, it is 13 of 14. Change it to "13 of 14 such claims", or say "rows".
- **Claim 39** (research doc `:140`): the counts 13/9/4 hold, but "marked "~" in A2" is ambiguous, because A2 also uses "~" for inferred ranges (R05, R39, R40), giving 12 marked rows. Say "in A2's PATH:LINE column".
- **Claim 19** (research doc `:60`, `rates.py:2-4`): "every rate, count ..." / "every derived number" is broader than what `rates.py` prints. 19/65 (29%), the loops' 18 of 19, 13/9/4 and the 61/29/2/24/6 run counts were counted outside it. All are correct; narrow the sentence.

### Unverifiable
- **Claim 15b** (research doc `:40`): the 24 no-finding runs are listed nowhere (already acknowledged in rubric C1).
- **Claim 18** (research doc `:54`, f6793415 Notes): the subagent process and the 11 hand re-checks are session history. The verdict labels it names match the TSVs, and 5 of the rows agree on my own re-check.

---

## Goal-Alignment Note

- **Success criterion (verbatim):** "a code-fact-check report in the skill's format, every claim verdicted and tagged, returned as your final message."
- **Answered:**
  - All ten items in the brief were checked.
  - Every number in the doc's Short answer, both tables, the wrong-rows table, Proposal, Choices, For the dev cycle and the owner question agrees with a fresh `rates.txt`, apart from the [2]-row denominator mix (Claims 3b, 46 and 59b).
  - The git counts (80, 154, and the grep counts 228 and 2954) reproduce.
  - The five uncaught claims and the db8ec47e/60c403468 history hold.
  - The cost and weekly estimates reproduce from the envelopes.
  - The 13/9/4 counts hold.
  - The SAME groups and the H45-r9-4 shape hold.
  - All three self-checks were triggered by mutation and exit before any output, and all outputs regenerate identically.
  - The pinned test exists, and row 77's trigger is quoted verbatim.
  - The pass-1 rubric's statements about ce9b6914 hold, except A6's "one denominator".
  - The pass-1 fixes hold. No number in the doc disagrees with `rates.txt` or `searches.txt`.
- **Out of scope:** the per-row verdict judgments (minor/material, shape) beyond the rows I spot-checked (R25, R33, R36, R42, R43, R60, H55-r4-4); the pass-1 review files' own findings beyond the tallies quoted in 6afd43e7.
- **Escalate:** nothing blocking. The only for-author items are three Mostly-accurate wording fixes (Claims 46, 39, 19). None changes the doc's recommendation or any rate.
- **Decisions I made:**
  - I treated "at least 16 weeks" (computed 15.6) as Verified under whole-week counting.
  - I verdicted f6793415's 83/96 as Incorrect rather than Stale, because the grouping was wrong when written, but I marked it non-actionable.
  - I counted rates.txt naming H55-r5-4 where the doc says R38 as the same claim, since they are one SAME group.
