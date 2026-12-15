Commit: 6afd43e7

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-15-fix-drift-unverified-claim-score
**Scope:** branch diff 73dcbd30..6afd43e7 (research doc, the run dir `runs/fix-drift-unverified-score-2026-12-15/`, the pass-1 rubric's claims about this branch, and the messages of f6793415, ce9b6914, 6afd43e7)
**Checked:** 2026-12-15
**Replication:** k=3 (final confirming pass)
**Total claims checked:** 44
**Summary:** 38 verified, 3 mostly accurate, 1 stale, 0 incorrect, 2 unverifiable

**Bottom line:** I found no Incorrect claim. Every number in the doc's Short answer, Rates tables, wrong-rows table, Proposal, Choices, For the dev cycle and owner question matches a fresh `rates.txt`, `searches.txt`, or a python3 recount of the TSVs. All four generated outputs and the doc's appendix regenerate identically. Three claims are Mostly accurate:
- "at least 16 weeks": the computed figure is 15.6.
- "rates.py computes every … share": a few doc counts are still hand-counted. They are correct.
- One SAME-group label: the pairing is a judgment, and it does not change any count.

The f6793415 message's "83 of 96" is Stale. ce9b6914 corrects it.

Hallucination-pattern log read (`docs/reviews/hallucination-patterns.md`). The class "a specific measured value quoted from an artifact set that does not contain it" was checked against every number below. No claim matches it.

Execution provenance:
- Scratch dir: `/tmp/claude-1000/s/019119643728/scratchpad/2026-12-15-fix-drift-unverified-claim-score/review/fcf-r1/` (below: `$S`).
- Regeneration ran at 2026-12-15T20:25:25Z, cwd `runs/fix-drift-unverified-score-2026-12-15`.
- The searches ran at 20:25:47Z from the worktree root.
- The mutations ran at 20:30:11Z in `$S/mut`.
- Every process ran under `timeout` and has exited. None is still running.

---

## Claim 1: "Fix-drift lite check over the fixes (f6793415..ce9b6914): declined, "diff is 232KB > --max-diff-kb 192""

**Location:** `docs/reviews/code-review-rubric-2026-12-15-fix-drift-unverified-claim-score.md:8`
**Type:** Configuration / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the diff size and the default cap. It does not establish that the decline message was printed on that run, since that is session output.
**Legibility-target:** for-orchestrator-synthesis

`git diff f6793415 ce9b6914 | wc -c` gives `238296` bytes, which is 232 KiB. The cap's default is `ap.add_argument("--max-diff-kb", type=int, default=192,` (`scripts/lite-review.py:270`). The message format is `f"lite-review: diff is {len(diff)//1024}KB > --max-diff-kb "` (`scripts/lite-review.py:281`). Command run from the worktree root, exit 0, at 20:25Z; the output was shown inline. It is not saved because it is a single number.

**Evidence:** `scripts/lite-review.py:270`, `scripts/lite-review.py:281`

---

## Claim 2: Rubric A1–A6 author notes on what ce9b6914 changed (154 not 160; `caught_elsewhere` column, "5 of 13"; 15/121, Sonnet unpriced, Haiku 30 runs/$4 and 50 runs/$0.62; group split and H45-r9-4 set to "other"; both strict readings; trigger verbatim; SAME check exits; one denominator 84/97)

**Location:** `docs/reviews/code-review-rubric-2026-12-15-fix-drift-unverified-claim-score.md:27-32`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers each "before" value at f6793415 and each "after" value at 6afd43e7. It does not establish the pass-1 reviewers' reasoning.
**Legibility-target:** for-orchestrator-synthesis

The "before" values at f6793415, from the research doc at that commit:
- `:35` "The last search lists 160 commits."
- `:122` "So four wrong claims were found by nothing but this check: H55-r4-4, R38, R43 and R60."
- `:137` "Line numbers are 15 of 104 rows (about 14%)…"
- `:138` "about 52 runs … about $10"
- `:139` "about 12 weeks at the recorded rate of 1.3 line-number rows a week"
- `:175` "about 5 in 6"

The SAME group at f6793415 was `{"H45-r9-2", "H45-r9-5", "H55-r9-1"}` (f6793415 `rates.py:72`).

The "after" values:
- The SAME groups at 6afd43e7 are `{"H45-r9-2", "H55-r9-1"}` and `{"H45-r9-4", "R40"}` (`rates.py:43-44`).
- `git diff f6793415..ce9b6914 -- replay-verdicts.tsv` shows `-H45-r9-4 holds list` and `+H45-r9-4 holds other`.
- `rates.txt:52`, `:54-55` and `:58-63` print the counts the notes claim.
- The SAME check is `fail(f"SAME group disagrees on verdict, extent or shape: …")` (`rates.py:66-67`).

**Evidence:** `rates.py:31-45`, `rates.py:63-67`, `rates.txt:52-63`, f6793415:`docs/working/research-2026-12-15-fix-drift-unverified-claim-score.md:35,122,137-139,175`

---

## Claim 3: C4 "replaced with the counted 13 of 65 (9 matched by hand, 4 not at all)"; C13 "all added; every output regenerates (`replay-rows.json` byte-identical)"

**Location:** `docs/reviews/code-review-rubric-2026-12-15-fix-drift-unverified-claim-score.md:43,52`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the regeneration of all four outputs and the presence of each self-check named in C13. It does not establish that the checks are exhaustive.
**Legibility-target:** for-orchestrator-synthesis

Every regenerated output matched the committed file under `cmp`: `replay-rows.json`, `replay-scored.tsv`, `rates.txt` and `appendix.md.txt`. Each of these self-checks fired on a mutation and exited 1 with empty stdout (see Claims 35–37):
- the verdict vocabulary;
- the recorded-ID match;
- the cycle set;
- SAME membership and agreement;
- the wrong-row dicts;
- the findings.json cross-check.

Commands run in the run dir:
- `python3 -I extract-replay-rows.py ../fix-drift-replay-2026-12-15`
- `build-replay-table.py replay-rows.json replay-verdicts.tsv`
- `rates.py …`
- `appendix.py …`

All exited 0 at 2026-12-15T20:25:25Z. For 13/9/4, see Claim 26.

**Evidence:** `$S/replay-rows.json`, `$S/replay-scored.tsv`, `$S/rates.txt`, `$S/appendix.md.txt`, `$S/mutations.log`

---

## Claim 4: "121 rows found, 113 scored: 94 hold (94/113, 83%), 19 are wrong (9 … material), 8 cannot be told … 84 of 97 distinct claims holding (87%) and 13 wrong (6 material)"

**Location:** `docs/working/research-2026-12-15-fix-drift-unverified-claim-score.md:10`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers agreement with a fresh `rates.txt` and with python3 percentages. It does not re-score the rows' verdicts.
**Legibility-target:** for-orchestrator-synthesis

The fresh `rates.txt:1` reads `rows 121  holds 94/113 (83%)  wrong 19/113 (material 9)  cannot tell 8`. Line `:51` reads `holds 84/97 (87%)  wrong 13/97 (material 6)  cannot tell 8`. In python3, 84/97 = 86.6%.

**Evidence:** `rates.txt:1,51`, `$S/rates.txt`, `$S/weeks.log`

---

## Claim 5: "Three of the four shapes the prompt names have such a row … The fourth, another file's order, has one row in all, and it is wrong. Only the residue ("other") passes the rule"

**Location:** `docs/working/research-2026-12-15-fix-drift-unverified-claim-score.md:12`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the `caught_elsewhere` and shape columns as committed. It does not establish that the yes/no judgments themselves are right (see Claim 21).
**Legibility-target:** for-orchestrator-synthesis

The uncaught wrong rows by shape (`rates.txt:31-49`):
- contents: H55-r4-4, H55-r5-4/R38;
- a line number: R43;
- list: R25, R60.

The order shape is `rows 1 holds 0/1` (`:18`). The other shape's only wrong row is `H55-r7-1 … caught elsewhere: yes` (`:36`).

**Evidence:** `rates.txt:18,20,31-49`

---

## Claim 6: "Of the 19 rows whose outcome a fix-drift commit body records, I score 16 of 17 as holding, with 2 I cannot tell; the loops said 18 of 19"

**Location:** `docs/working/research-2026-12-15-fix-drift-unverified-claim-score.md:13`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the cycle set's verdicts and loop outcomes in the TSVs. It does not re-check the outcome texts in the commit bodies beyond the 7 bodies read.
**Legibility-target:** for-orchestrator-synthesis

`rates.txt:27` reads `the cycle's 19 commit-body rows rows 19 holds 16/17 (94%) wrong 1/17 (material 1) cannot tell 2`. In my join of the TSVs (cannot tell: R09, R33; wrong: R38):
- the loop outcome is "holds" for 18 rows;
- it is "wrong (finding true)" for R38.

R38 matches 8f6f1b0cc's body: "one unverified-claim finding … true, fixed here by adding the quote".

**Evidence:** `rates.py:27-28`, `recorded-rows.tsv`, `recorded-verdicts.tsv`, `git log -1 8f6f1b0cc`

---

## Claim 7: "Of the 65 recorded rows, mine agree with the loop's on 57 and contradict it on 1 (R36 …). On 7 I cannot tell. One more loop verdict (R42) was "holds" until the next review pass corrected it."

**Location:** `docs/working/research-2026-12-15-fix-drift-unverified-claim-score.md:14`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the `agree` column counts and R42's two record states. It does not re-check the 57 agreeing verdicts.
**Legibility-target:** for-orchestrator-synthesis

`rates.txt:28` reads `agree 57, contradict 1, open (I cannot tell) 7`. The contradicting row is R36 and the open rows are R09, R26–R29, R33 and R61.

R42's first record is in 605064072:`docs/working/research-2026-12-01-decision-records-match-what-runs.md:62`: "The history file holds the probe command (line 15) and the raw result (line 7) (holds)". At 73dcbd30 the same line reads "…not the raw result (partly wrong; fixed in pass 2, B1)".

**Evidence:** `rates.txt:28`, `recorded-verdicts.tsv`, 605064072 and 73dcbd30 `research-2026-12-01-decision-records-match-what-runs.md:62`

---

## Claim 8: "Sonnet 5.5 became the default on 2026-12-14 (e48e454c). In the replay its rows hold 13 of 19 times (68%), against 52 of 58 (90%) for the recorded rows, most of which ran on Haiku 4.5."

**Location:** `docs/working/research-2026-12-15-fix-drift-unverified-claim-score.md:15`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the default-model history of `scripts/lite-review.py` and the rates. It does not establish which model each individual loop actually ran, since a loop could pass `--model`.
**Legibility-target:** for-orchestrator-synthesis

Commit e48e454c (2026-12-14) is "feat(lite-review): default model is claude-sonnet-5-5". Before it, `DEFAULT_MODEL = "claude-haiku-4-5-20251001"` (e48e454c^:`scripts/lite-review.py:91`). No other commit in 821d26d46..e48e454c changes the default.

`rates.txt:8` reads `holds 13/19 (68%)` and `:4` reads `holds 52/58 (90%)`.

**Evidence:** e48e454c^:`scripts/lite-review.py:91`, `rates.txt:4,8`

---

## Claim 9: "`workflows/review-fix-loop.md` (§ Fix-commit drift check) names no trailer or fixed subject."

**Location:** `docs/working/research-2026-12-15-fix-drift-unverified-claim-score.md:19`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the section at 73dcbd30 (`:125` onward). It does not cover other workflow files.
**Legibility-target:** for-orchestrator-synthesis

The section starts at `## Fix-commit drift check (lite)` (73dcbd30:`workflows/review-fix-loop.md:125`). A grep of lines 125–170 for "trailer|subject|commit message" finds nothing. The only "record" mention is "(note that with the check's result, where the loop records it)".

**Evidence:** 73dcbd30:`workflows/review-fix-loop.md:125-170`

---

## Claim 10: "The search returns 80 commits. Only 7 of their bodies name an unverified-claim outcome: 1163216d6 (4 rows), 930026608 (2), 6100db706 (3), 4b1253977 (3), 5149d84ee (4), c20c7bc92 (2) and 8f6f1b0cc (1)… Three more bodies record outcomes without the label: 60c403468, 605064072 and 43ef08d71." Plus "821d26d46 is the last fix commit … merged on 2026-10-28 (68287ee22)"

**Location:** `docs/working/research-2026-12-15-fix-drift-unverified-claim-score.md:25`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the 80-commit count, which bodies say "unverified", the per-body row counts and membership of the three extra commits. It does not establish that no other body records an unlabelled outcome.
**Legibility-target:** for-orchestrator-synthesis

The search gives `80` (`searches.txt:2`, regenerated identically).

Ten of the 80 bodies contain "unverified". Three of those (f2ae09fcb, 637a84e23, 3af99c0f3) use the word in other senses, which leaves the seven named. Their texts give 4+2+3+3+4+2+1 = 19 rows, for example:
- 1163216d6: "four Low "unverified claim" rows";
- 6100db706: "three Low "unverified claim" rows".

All three of 60c40346, 60506407 and 43ef08d7 are in the 80. Each body describes fix-drift notes without the label.

Branch order: 821d26d46 "fix: address review iteration 1 of the fix-drift widening" (2026-10-25), then 3af99c0f3 "docs: confirming-pass wording…" and 4695470b9 "handoff: ready". The merge is 68287ee22, dated 2026-10-28.

**Evidence:** `searches.txt:2`, `$S/searches.txt`, `git log -1` of each named SHA

---

## Claim 11: "The last search lists 154 commits. Every search above is in `searches.sh.txt`, and its output, the counts as printed, is `searches.txt`."

**Location:** `docs/working/research-2026-12-15-fix-drift-unverified-claim-score.md:35`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the four searches and their counts at the fixed SHAs. It does not establish that the searches are complete as a way of finding records.
**Legibility-target:** for-orchestrator-synthesis

`sh runs/fix-drift-unverified-score-2026-12-15/searches.sh.txt` ran from the worktree root and exited 0 at 20:25:47Z. Its output is identical to `searches.txt`: 80, 228, 2954, 154.

The four doc searches (`:22`, `:30-32`) match the script's commands. The script adds `--format=%h` and `| wc -l`.

**Evidence:** `runs/fix-drift-unverified-score-2026-12-15/searches.sh.txt:9-20`, `searches.txt:1-8`, `$S/searches.txt`

---

## Claim 12a: "29 with at least one finding labelled "unverified claim", giving 59 rows (R01–R59); 2 whose findings fit the class but are not labelled, giving 6 rows (R60–R65)"; "R26–R29 are four notes whose text no record keeps"

**Location:** `docs/working/research-2026-12-15-fix-drift-unverified-claim-score.md:38-39,43`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the distinct ranges in `recorded-rows.tsv` and R26–R29's empty text. It does not establish that the reading of every record was complete.
**Legibility-target:** for-orchestrator-synthesis

python3 over `recorded-rows.tsv`, stripping the "~" and "(inferred)" markers, gives:
- 29 distinct ranges for R01–R59;
- 2 distinct ranges for R60–R65.

R26–R29 have `prose_at_B` `'not recoverable'` and claims such as `'note 2 of 5 (contents not recorded)'`. Their shape is empty and their verdict is "cannot tell".

**Evidence:** `recorded-rows.tsv`, `recorded-verdicts.tsv`

---

## Claim 12b: "24 with no findings (counted while reading the records; no file here lists them)"

**Location:** `docs/working/research-2026-12-15-fix-drift-unverified-claim-score.md:40`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers only the arithmetic: 29+2+24+6 = 61, and Gotchas `:158-164` lists six other-type runs. It does not establish the 24.
**Legibility-target:** for-orchestrator-synthesis

The doc says itself that no committed file lists the 24 runs. Checking the count would take re-reading every record found by the `:30-32` searches. Pass 1 acknowledged this (rubric C1).

**Evidence:** `docs/working/research-2026-12-15-fix-drift-unverified-claim-score.md:40,158-164`

---

## Claim 13: "`runs/fix-drift-replay-2026-12-15/` holds 30 runs … the 6 rows the script's parser dropped are kept, and marked unparsed. This gives 56 rows: Haiku 4.5 10, Haiku 5.5 26, Sonnet 5.5 20."

**Location:** `docs/working/research-2026-12-15-fix-drift-unverified-claim-score.md:45`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the envelope count, the per-model row counts and the parsed flag. It does not establish that the extractor's regex catches every possible reply layout; it does catch every row findings.json kept.
**Legibility-target:** for-orchestrator-synthesis

- There are 10 `raw-envelope.json` files per model directory.
- In `replay-scored.tsv`: `Counter({'H55': 26, 'S55': 20, 'H45': 10})` and `parsed` False ×6. The six unparsed rows are H45-r6-1, H45-r6-2, H55-r1-1, H55-r5-4, H55-r5-5 and H55-r9-1.
- `rates.txt:2-3` shows rows 56 and 50.

**Evidence:** `replay-scored.tsv`, `rates.txt:2-3`, `$S/replay-rows.json`

---

## Claim 14: "Six research subagents ran the per-row checks … I then re-checked 11 rows by hand: H55-r2-1, H55-r4-4, H55-r4-5, H55-r8-1, S55-r6-1, R25, R60 (wrong or cannot tell), and R17, R31, R43, H45-r9-2 (holds and wrong). All 11 agreed."

**Location:** `docs/working/research-2026-12-15-fix-drift-unverified-claim-score.md:54`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers only the fit of the 11 IDs to their stated groups. The subagent process and the hand re-checks are session history and are not established here.
**Legibility-target:** for-orchestrator-synthesis

The TSV verdicts fit the stated groups:
- H55-r2-1, H55-r4-4, H55-r4-5, H55-r8-1, R25 and R60 are wrong, and S55-r6-1 is cannot tell (7 rows);
- R17, R31 and H45-r9-2 hold, and R43 is wrong (4 rows).

That makes 11. The process is not recorded in any commit.

**Evidence:** `replay-scored.tsv`, `recorded-verdicts.tsv`

---

## Claim 15: "`rates.py` computes every rate, count, share, weekly rate and cost estimate below with python3" (doc), and "every derived number the research doc quotes" (docstring)

**Location:** `docs/working/research-2026-12-15-fix-drift-unverified-claim-score.md:60`; `runs/fix-drift-unverified-score-2026-12-15/rates.py:2-4`
**Type:** Architectural
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers which doc numbers appear in `rates.txt`. It does not cover the git counts, which the doc correctly places in `searches.txt`.
**Legibility-target:** for-author

Every rate, cost and weekly figure is printed by `rates.py`. A few doc counts and one share are not:
- "19 of the 65 recorded rows (29%)" (`:170`);
- "13 of the 65 … 9 … 4" (`:140`);
- the 61-run breakdown 29/2/24/6 (`:38-41`).

I recomputed each one that is checkable with python3 and all are correct: 19/65 = 29.2%; 9 "~" rows plus 4 not recoverable = 13; 29+2+24+6 = 61. A precise version would read "every rate and estimate, and most counts". This is the residue of pass-1 TD1.

**Evidence:** `rates.py:1-10`, `rates.txt`, `$S/weeks.log`

---

## Claim 16: The Rates tables (nine slice rows and six shape rows)

**Location:** `docs/working/research-2026-12-15-fix-drift-unverified-claim-score.md:66-86`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every cell against the fresh `rates.txt`. It does not re-score the verdicts.
**Legibility-target:** for-orchestrator-synthesis

Every cell matches `rates.txt:1-27,51`. Spot quotes:
- `shape: another file's contents rows 64 holds 53/64 (83%) wrong 11/64 (material 4)`, with recorded 30/33 and replay 23/31;
- `shape: what a list includes … holds 6/11 (55%) wrong 5/11 (material 4) cannot tell 1`;
- `shape: other … holds 21/22 (95%) … cannot tell 3`.

Contents wrong rows (11, 4 material) per `:31-49`:
- H55-r2-1, H55-r3-1, H55-r4-4, H55-r5-4(m), H55-r8-1(m);
- S55-r2-3, S55-r3-3, S55-r8-1(m);
- R36, R38(m), R42.

**Evidence:** `rates.txt:1-27,31-51`

---

## Claim 17: "Thirteen groups of rows flag the same prose at the same commit … (R36, R38, R40)"; "the ten ranges after which a full pass found faults (decision-log row 92's answer key)"

**Location:** `docs/working/research-2026-12-15-fix-drift-unverified-claim-score.md:90-91`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the group count and row 92's "ten runs a pass followed". For whether each group is truly the same prose, see Claim 38.
**Legibility-target:** for-orchestrator-synthesis

`SAME = [` lists 13 sets (`rates.py:31-45`). The three that contain a recorded row contain R36, R38 and R40. Decision-log row 92 at 73dcbd30 reads "Over the ten runs a pass followed, that pass found 52 rows in the fixes' lines".

**Evidence:** `rates.py:31-45`, 73dcbd30:`docs/decisions/log.md:115`

---

## Claim 18: "R36 … The file is 187 bytes of ASCII text left from a PNG: it has no `0x89` signature and its highest byte is 126. The next pass's fact-check rated it Mostly accurate (rubric A17)."

**Location:** `docs/working/research-2026-12-15-fix-drift-unverified-claim-score.md:96`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the fixture bytes at 125fe9fc and rubric A17's verdict. It does not judge minor against material.
**Legibility-target:** for-orchestrator-synthesis

I ran `git show 125fe9fc:test/skills/fact-check/fixtures/tc-7.3-binary-content.md | python3 -I -c …` from the worktree root; it exited 0 at 20:27Z and printed `187 126 False b'PNG\n\nIHDR…'`. The prose at 125fe9fc:`test/skills/fact-check/expected-verdicts.bash:143` is "(187 bytes of a PNG file)".

Rubric A17 reads: `| A17 | "187 bytes of a PNG file": the fixture is 187 bytes of ASCII text left from a PNG header … | Documentation | Mostly accurate |`. The output was shown inline (one line); its values are quoted here.

**Evidence:** 125fe9fc:`test/skills/fact-check/expected-verdicts.bash:143`, 73dcbd30:`docs/reviews/code-review-rubric-2026-11-26-report-fixtures-review-fix-loop.md` (row A17)

---

## Claim 19: "R42 … The loop's first record (605064072) said the history file holds "the raw result" (holds). The next pass's fact-check (row B1) found that it holds a one-line summary, and the record was amended to "partly wrong"."

**Location:** `docs/working/research-2026-12-15-fix-drift-unverified-claim-score.md:97`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers both record states and row B1. Row B1 sits in the research doc's own review table, not in a separate rubric file; the TSV's "rubric B1 (decision-records)" label refers to that table.
**Legibility-target:** for-orchestrator-synthesis

At 73dcbd30, `research-2026-12-01-decision-records-match-what-runs.md:73` reads: `| B1 | 🟡 | Row 76 called the history file's line 7 (an agent's one-line summary) the "raw result" (fact-check, all three; security 1)`. For `:62`, see Claim 7.

**Evidence:** 73dcbd30:`docs/working/research-2026-12-01-decision-records-match-what-runs.md:62,73`

---

## Claim 20: The wrong-rows table: 13 distinct claims, their member rows, shapes, severities and "Also found by"

**Location:** `docs/working/research-2026-12-15-fix-drift-unverified-claim-score.md:107-121`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the member IDs, shapes and extents against the TSVs, the cited rubric rows' existence and content at 73dcbd30, and spot checks of R43 and R60 at B. It does not re-score the minor rows.
**Legibility-target:** for-orchestrator-synthesis

Counts:
- The 13 table rows cover all 19 wrong rows in `rates.txt:31-49`.
- The 6 material claims are H55-r4-5 group, S55-r5-1, C18, H55-r8-1, R43 and R60.

Cited rubric rows at 73dcbd30:
- A15: "The first lines of the four committed fact-check tc-7.x reports".
- A25: "187 bytes of text left from a PNG file's header" (Mostly accurate).
- A14: "the research doc's section "For the dev cycle" still read "(filled in at the end)"".
- A44: `classify_path`'s docstring … CLAUDE.md.
- R1: "a pass "whose file opens with the Carried forward table" starts a new loop".

Spot check of R43, executed: override-log.md at 0299e77b has the "rows 88, 89, 161" texts on file lines 88, 89 and 161. Those are table data rows 16, 17 and 89, which matches the TSV evidence.

Spot check of R60, executed: `git diff --numstat c06241f6..657d6aa4` outside docs/ lists `scripts/lib/rubric-check.sh`, `test/scripts/build-loop-check.bats` and `workflows/pr-prep.md`. bfb38833's rubric `:221` names only the comment clause and the `@test` name.

**Evidence:** `rates.txt:31-49`, 73dcbd30:`docs/reviews/code-review-rubric-2026-11-26-*.md` (rows cited), `$S/ol.md`

---

## Claim 21: "So five wrong claims were found by nothing but this check: H55-r4-4, R25, R38, R43 and R60 (`rates.txt` prints the count from the `caught_elsewhere` column)."

**Location:** `docs/working/research-2026-12-15-fix-drift-unverified-claim-score.md:123`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the count and the set as `caught_elsewhere` gives them, R25's commits, and R38's commit. `rates.txt` names the C18 group by its representative H55-r5-4, not R38; the two are one SAME group, so the set is the same. It does not establish that a full pass would have missed R25, R38, R43 or R60, which the doc itself says is unknown.
**Legibility-target:** for-orchestrator-synthesis

`rates.txt:52` reads `distinct wrong claims caught by no other pass: 5 of 13: H55-r4-4, H55-r5-4, R25, R43, R60`. `rates.py:40` lists `{"H55-r5-4", "R38"}` as one group.

R25's commits:
- db8ec47e's research doc `:97` adds "…`test/scripts/fixture-git-env.bats` and thirteen more files)."
- 60c40346's body says "the fix-drift check over db8ec47e asked for that count".
- 60c40346's rubric A4 reads "About fifteen files … sixteen files, eight with it" and "The candidate list's "two lines … and thirteen more files" got the same correction in the commit that adds this file".
- My count at db8ec47e: 17 test files hold the GIT_CONFIG pin. One is the branch's new `test/hooks/hermetic-git.bash`, which leaves 16, and 8 of those also hold the unset line.

**Evidence:** `rates.txt:52`, `rates.py:40,123-125`, db8ec47e and 60c40346 (`docs/working/research-2026-11-25-hook-tests-that-cannot-fail.md:97`, `docs/reviews/code-review-rubric-2026-11-25-hook-tests-that-cannot-fail.md:43`)

---

## Claim 22: Proposal per-shape statements (53/64, 11 wrong; 6/11 "lowest … but order"; 14/15 "the highest of the named shapes"; under the 30-row bar; Other 21/22, 22 scored rows) and "FP-153 in `docs/failure-patterns.md`"

**Location:** `docs/working/research-2026-12-15-fix-drift-unverified-claim-score.md:127-134`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the numbers, the ordering of rates, and the FP-153 reference. It does not cover the judgment that "other" is not a named shape. That judgment is consistent with the prompt's parenthetical (`scripts/lite-review.py` PROMPT_FIX_DRIFT: "(another file's contents or ordering, a line number, what a list includes)").
**Legibility-target:** for-orchestrator-synthesis

- Named-shape rates are 83%, 0%, 93% and 55% (`rates.txt:12,15,18,23`).
- 73dcbd30:`docs/failure-patterns.md:295` reads `- **FP-153** 2026-09-12 symptom:counts-written-from-recollection-not-command-output cause:unverified-claim …`.

**Evidence:** `rates.txt:12-25`, 73dcbd30:`docs/failure-patterns.md:295`

---

## Claim 23: "The records show 65 in 7.3 weeks (2026-10-25 to 2026-12-15), about 9 a week … it catches about one false claim in seven distinct ones (13 of 97), 6 of them material, and five that no other pass caught."

**Location:** `docs/working/research-2026-12-15-fix-drift-unverified-claim-score.md:136`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the arithmetic. It does not establish that 65 recorded rows are all the findings the check made, since 24 runs are unlisted and R26–R29 have no text.
**Legibility-target:** for-orchestrator-synthesis

`rates.txt:63` reads `recorded rows: 65 in 7.29 weeks, 8.9 a week`. In python3, 51 days / 7 = 7.286 and 13/97 = 0.134, about 1 in 7.5.

**Evidence:** `rates.py:156-160`, `rates.txt:51-52,63`, `$S/weeks.log`

---

## Claim 24: "Line numbers are 15 of the 121 rows (12.4%; 14 of 105 distinct claims) … about 121 more findings … Sonnet 5.5 … 20 replay rows include no line-number claim … Haiku 4.5 (5 in 10 runs) needs about 30 runs, about $4 at list price ($0.135 a call), and Haiku 5.5 (3 in 10) about 50 runs, about $0.62"

**Location:** `docs/working/research-2026-12-15-fix-drift-unverified-claim-score.md:138-139`
**Type:** Behavioral / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the shares, the run counts, and the per-call means from the 30 envelopes' `total_cost_usd`. "At list price" rests on Claude Code's own cost field; I did not check it against a price sheet. It also does not establish that a new replay on new ranges would yield line-number rows at the same per-run rate.
**Legibility-target:** for-orchestrator-synthesis

`rates.txt:58-62`:
- `line-number rows: 15 of 121 rows (12.4%); 14 of 105 distinct claims (13.3%)`
- `replay on H45: 5 line-number rows in 10 runs; 30 runs, about $4.06`
- `replay on H55: 3 … 50 runs, about $0.62`
- `replay on S55: 0 line-number rows in 10 runs (20 unverified rows); no estimate`

Envelope means from `$S/costs.log`: H45 0.1353, H55 0.0124, S55 0.1951, matching `COST = {"H45": 0.1353, "H55": 0.0124, "S55": 0.1951}` (`rates.py:147`).

**Evidence:** `rates.py:137-155`, `rates.txt:58-62`, `runs/fix-drift-replay-2026-12-15/*/run*/raw-envelope.json`, `$S/costs.log`

---

## Claim 25: "at least 16 weeks at the recorded rate of 7 line-number rows in 7.3 weeks (0.96 a week) … so 16 weeks is a floor" (also option [3] "re-score in 16 weeks or more", and ce9b6914's "16 weeks or more at 0.96 a week")

**Location:** `docs/working/research-2026-12-15-fix-drift-unverified-claim-score.md:140,191`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the computed wait at the recorded rate. It does not establish the rate under Sonnet 5.5, which the doc correctly calls likely lower.
**Legibility-target:** for-author

`rates.txt:63` reads `line-number rows 7, 0.96 a week, 15.6 weeks to 15 more`. At the stated rate the computed floor is 15.6 weeks. "At least 16" rounds the floor up, so it overstates it by about half a week. The rate and the direction ("a floor") are right. A precise version reads "about 16 weeks (15.6)" or "at least 15.6 weeks". This has no effect on the recommendation.

**Evidence:** `rates.txt:63`, `$S/weeks.log`

---

## Claim 26: "13 of the 65 recorded rows could not be tied to a file line from their record alone; 9 were matched by hand (marked "~" in A2) and 4 not at all (R26–R29)."

**Location:** `docs/working/research-2026-12-15-fix-drift-unverified-claim-score.md:140`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the `prose_at_B` markers. A2 also marks "~" on three more rows (R05, R39, R40), but only in the range column; their file lines came from the record.
**Legibility-target:** for-orchestrator-synthesis

The `prose_at_B` cells that start with "~" belong to R01, R19–R23 and R63–R65, which is 9 rows. R26–R29 read `'not recoverable'`. 9 + 4 = 13.

**Evidence:** `recorded-rows.tsv` (column `prose_at_B`)

---

## Claim 27: "A strict reading … gives 94/103 (91%) if the minor-wrong rows are left out, or 104/113 (92%) if they count as holding … every named shape but "order" has a material wrong row that no full pass caught: R38, R43 and R60." Also "it barely moves (37/49 against 42/55)"

**Location:** `docs/working/research-2026-12-15-fix-drift-unverified-claim-score.md:147-148`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the strict-reading arithmetic and the extent, shape and caught columns of R38, R43 and R60. It does not cover the material/minor judgments.
**Legibility-target:** for-orchestrator-synthesis

- `rates.txt:54-55`: `holds 94/103 (91%)` and `104/113 (92%)`.
- `rates.txt:46,48,49`: R38 is material/contents/no, R43 is material/line/no, R60 is material/list/no.
- 37/49 = 75.5% and 42/55 = 76.4%.

**Evidence:** `rates.txt:2-3,46-49,54-55`

---

## Claim 28: "Failure-pattern grep: FP-211 … The grep was `grep -inE 'lite-review|fix-drift' docs/failure-patterns.md` … The cause tag `unverified-claim` … is a cause category"

**Location:** `docs/working/research-2026-12-15-fix-drift-unverified-claim-score.md:154-157`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the grep's single hit at 73dcbd30 and the tag usage. It does not cover later versions of the file.
**Legibility-target:** for-orchestrator-synthesis

The grep on 73dcbd30's `docs/failure-patterns.md` gives one line, `:353`: `- **FP-211** 2026-12-14 symptom:lite-review-dropped-numbered-finding-rows-it-could-not-parse-without-notice…`. `unverified-claim` occurs 11 times, always as a `cause:` tag (for example at `:295`).

**Evidence:** 73dcbd30:`docs/failure-patterns.md:295,353`, `$S/fp.md`

---

## Claim 29: "`scripts/harness-feedback.py`'s docstring says `pending` exits 3 when a file cannot be read. At 847b9f6f a permission-denied file gives exit 2, because `pending` catches only `Usage`."

**Location:** `docs/working/research-2026-12-15-fix-drift-unverified-claim-score.md:165,198`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a permission-denied FILE argument to `pending` at 847b9f6f. It does not cover other unreadable cases (missing, symlink, non-UTF-8), which raise `Usage` and do return 3.
**Legibility-target:** for-orchestrator-synthesis

The docstring says "pending exits 3 when a file cannot be read or compared" (847b9f6f:`scripts/harness-feedback.py:28`). `parsed()` has `except Usage as exc:` only (`:603-606`). `open(path, "rb")` in `read_text` raises OSError (`:92`), and that reaches `main`'s `except OSError … return 2` (`:678-680`).

Run: `python3 -I ../hf.py pending ./f.md /x /y` on a mode-000 file as uid 1000, cwd `$S/hfp`, at 20:28Z. It exited 2 with `harness-feedback: [Errno 13] Permission denied: './f.md'`.

**Evidence:** 847b9f6f:`scripts/harness-feedback.py:28,84-100,592-616,667-680`, `$S/hfp/out.txt`

---

## Claim 30: Row 77's trigger "reads "Revisit (narrow the class) if unverified-claim findings almost always check out""; "13 of 19 under the current default model"; "19 of the 65 recorded rows (29%)"

**Location:** `docs/working/research-2026-12-15-fix-drift-unverified-claim-score.md:170`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the verbatim quote at 73dcbd30 and the arithmetic. It does not cover the trigger's second clause ("T4 still fires on a miss…"), which the doc does not quote.
**Legibility-target:** for-orchestrator-synthesis

The row at 73dcbd30:`docs/decisions/log.md:100` contains "Revisit (narrow the class) if unverified-claim findings almost always check out; T4 still fires…". The quote is verbatim, and the row is dated 2026-10-25. 19/65 = 29.2%.

**Evidence:** 73dcbd30:`docs/decisions/log.md:100`, `rates.txt:8`

---

## Claim 31: Owner question numbers: "84 of 97 distinct flagged claims were true (about 6 in 7). 13 were false, 6 of them badly, and 5 … caught by nothing else"; "[2] … 14 of 15 such claims held"; Q-194 [2] answered 2026-10-22

**Location:** `docs/working/research-2026-12-15-fix-drift-unverified-claim-score.md:172,182-190`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the numbers and the Q-194 answer and date. The entry uses one denominator, distinct claims, apart from [2]'s 14/15, which is all rows. That is a slice, not a mixing of denominators.
**Legibility-target:** for-orchestrator-synthesis

- The numbers match `rates.txt:12,51-52`. 84/97 = 0.866, against 6/7 = 0.857.
- The Q-194 archive entry at 73dcbd30 reads "**Answered (docs/human-author/answers-10-22-26.txt): [2], widen the drift check.**" (`docs/working/questions-archive.md`, section starting `:4421`).

**Evidence:** `rates.txt:12,51-52`, 73dcbd30:`docs/working/questions-archive.md:4421-4425`

---

## Claim 32: "[2] means a prompt change to `PROMPT_FIX_DRIFT` in `scripts/lite-review.py`, its pinned test, and a decision-log row amending row 77."

**Location:** `docs/working/research-2026-12-15-fix-drift-unverified-claim-score.md:194`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the constant and a pinning test exist. The test pins the clause wording but not the shape list. A narrowing would not break it; it would need a new or changed assertion to pin the narrowed list.
**Legibility-target:** for-orchestrator-synthesis

- The constant is defined as `PROMPT_FIX_DRIFT = """The diff below is a FIX COMMIT…` (73dcbd30:`scripts/lite-review.py:118`).
- The shape list is in its body: "(another file's contents or ordering, a line number, what a list includes)".
- The pin is 73dcbd30:`test/lite-review-fix-drift-prompt.bats:61`: `[[ "$prompt" == *'domain "unverified claim"'* ]]`. No assertion names "a line number".
- Row 77 says "Pinned in `test/lite-review-fix-drift-prompt.bats`".

**Evidence:** 73dcbd30:`scripts/lite-review.py:118-140`, 73dcbd30:`test/lite-review-fix-drift-prompt.bats:54-64`, 73dcbd30:`docs/decisions/log.md:100`

---

## Claim 33: "The constraint-S1 gloss in `docs/working/research-2026-11-26-egress-android-review-fix-loop.md:117` is still wrong on main. S1 does not mention "concurrency between sessions and outside parties' text"" (also wrong-rows table, H55-r4-4, "the sentence is still on main")

**Location:** `docs/working/research-2026-12-15-fix-drift-unverified-claim-score.md:112,197`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the sentence at 73dcbd30 and current main, and S1's text. It does not establish that every later pass of that loop read line 117. "No pass found it" rests on no rubric under `docs/reviews` naming it at 73dcbd30.
**Legibility-target:** for-orchestrator-synthesis

- Line 117 at 73dcbd30 reads "(constraint S1 in `docs/constraints.md`: gates defend against honest slips by a same-uid loop, concurrency between sessions and outside parties' text, not a deliberately hostile loop)".
- S1 (73dcbd30:`docs/constraints.md:15`) reads "Gates defend against honest slips by a same-uid loop, not a deliberately hostile one…".
- `concurrency` occurs 0 times in constraints.md.
- Current `main:…:117` still contains "outside parties".
- Passes 2 and final of that loop (2b5bd342, 54d2de34) came after efbaf62c.

**Evidence:** 73dcbd30:`docs/working/research-2026-11-26-egress-android-review-fix-loop.md:117`, 73dcbd30:`docs/constraints.md:15`

---

## Claim 34: Appendix run order and regeneration ("Run the scripts from that directory, in this order …"; "Every script runs with `python3 -I` and writes to standard output"; "The tables below are generated by `appendix.py`")

**Location:** `docs/working/research-2026-12-15-fix-drift-unverified-claim-score.md:202-210`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the four steps run as written, and the doc's `:212-345` against `appendix.md.txt`. It does not cover running from another cwd.
**Legibility-target:** for-orchestrator-synthesis

- All four steps exited 0 and gave `cmp`-identical outputs (Claim 3).
- `sed -n '211,345p'` of the doc, diffed against `appendix.md.txt`, differs only by the doc's leading blank line 211. The tables are identical.
- None of the four scripts calls `open(..., "w")`; output goes through `print`, `json.dump(rows, sys.stdout…)` or `csv.writer(sys.stdout…)` (`extract-replay-rows.py:45`, `build-replay-table.py:57`).

**Evidence:** `$S/doc-appendix.txt`, `$S/appendix.md.txt`, `runs/fix-drift-unverified-score-2026-12-15/*.py`

---

## Claim 35: "The three dicts below hold the judgments made on the wrong rows …; the script exits if they do not cover exactly the rows scored wrong."

**Location:** `runs/fix-drift-unverified-score-2026-12-15/build-replay-table.py:6-7`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a missing key and an extra wrong verdict. Both exit 1 before any output. It does not check that a dict value is the right judgment.
**Legibility-target:** for-orchestrator-synthesis

The check is `if set(d) != wrong: sys.exit(f"{name} keys differ from the wrong rows: …")` (`build-replay-table.py:51-54`). It runs before `w = csv.writer(sys.stdout…)` (`:57`).

Two mutations:
- Dropping `"S55-r5-1"` from WRONG_EXTENT gave `WRONG_EXTENT keys differ from the wrong rows: ['S55-r5-1']`, exit 1, 0 bytes of stdout.
- Setting H45-r3-1 to wrong gave `['H45-r3-1']`, exit 1, 0 bytes.

**Evidence:** `build-replay-table.py:37-56`, `$S/mutations.log`

---

## Claim 36: "It exits if a run's findings.json holds an unverified-claim row the reply text did not give."

**Location:** `runs/fix-drift-unverified-score-2026-12-15/extract-replay-rows.py:7`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a count mismatch between findings.json's unverified-claim rows and the reply rows marked parsed. Matching is by count, and a row counts as parsed by `(path, title)` against any finding. Two reply rows sharing a path and title could mask one missing row. Not exercised.
**Legibility-target:** for-orchestrator-synthesis

The check is `if kept != found: sys.exit(f"{d}: findings.json has {kept} unverified-claim rows, the reply gave {found}")` (`extract-replay-rows.py:41-44`). It sits inside the run loop, before `json.dump` at `:45`.

Mutation: I added a phantom `{"domain":"unverified claim",…}` row to a scratch copy's `claude-haiku-5-5/run1/findings.json`. The run printed `findings.json has 1 unverified-claim rows, the reply gave 0` and exited 1 with 0 bytes of stdout.

**Evidence:** `extract-replay-rows.py:14-46`, `$S/mutations.log`

---

## Claim 37: "The input checks at the top exit before anything is printed, so a bad edit cannot regenerate rates.txt quietly."

**Location:** `runs/fix-drift-unverified-score-2026-12-15/rates.py:8-9`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the checks at `:47-67`, which all run before the first `print` at `:80`. Under `> rates.txt` the shell still truncates the file; the failure is loud (exit 1, stderr), not absent. It does not cover runtime errors after printing starts, such as a zero line-number count.
**Legibility-target:** for-orchestrator-synthesis

Mutation: changing R36's shape to "other" printed `rates.py: SAME group disagrees on verdict, extent or shape: ['H55-r2-1', 'R36', 'S55-r2-3']`, exit 1, 0 bytes of stdout.

**Evidence:** `rates.py:47-80`, `$S/mutations.log`

---

## Claim 38: "Rows about the same prose at the same commit … count once in "distinct claims"" (the 13 SAME groups and their comments)

**Location:** `runs/fix-drift-unverified-score-2026-12-15/rates.py:29-45`
**Type:** Invariant
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers each group's ranges, paths and claim texts. Every group shares one range end, and 12 of 13 plainly flag one sentence. It does not establish the right partner for H55-r9-1.
**Legibility-target:** for-author

All 13 groups share their range. The exception is in the group `{"H45-r9-2", "H55-r9-1"},  # rubric A11's build-loop-check.bats line cites at 6c431b84` (`rates.py:43`):
- H55-r9-1's location is "…:1181, :1281, :1455, :1557 (cited in the rubric A11 and override-log rows)".
- Its claim ends "Check those four lines and that `fcris` is at 1449".
- `fcris` at :1449 is the override-log row 952 prose that H45-r9-5 flags: "`fcris` (`…:1449`) copies the verdict assertion of `rubis` (`:1181`), and … (`:1281`, `:1455`, `:1557`…)".

So H55-r9-1 covers both pieces of prose, and pairing it with H45-r9-2 rather than H45-r9-5 is a judgment. Either pairing gives 97 distinct claims, and all three rows hold with shape "a line number". No number in the doc changes. The comment could say H55-r9-1 spans both rows.

**Evidence:** `rates.py:31-45`, `replay-scored.tsv` (H45-r9-2, H45-r9-5, H55-r9-1), 6c431b84:`docs/reviews/override-log.md:952`

---

## Claim 39: "Replay cost per call: mean total_cost_usd of each model's ten envelopes (2026-12-15 replay)."

**Location:** `runs/fix-drift-unverified-score-2026-12-15/rates.py:146-147`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three means to 4 decimals. For "list price", see Claim 24.
**Legibility-target:** for-orchestrator-synthesis

The recomputed means are H45 0.1353, H55 0.0124 and S55 0.1951, each over 10 envelopes. They equal `COST` at `rates.py:147`.

**Evidence:** `rates.py:147`, `$S/costs.log`

---

## Claim 40: H45-r9-4's shape changed to "other" (ce9b6914; rubric A5 "H45-r9-4 set to "other" like R40")

**Location:** `runs/fix-drift-unverified-score-2026-12-15/replay-verdicts.tsv:42`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the change and its fit with the Method's "other: counts" and with R40. It does not re-check the 206/224 counts.
**Legibility-target:** for-orchestrator-synthesis

The diff line is `+H45-r9-4	holds	other	six changed suites 84+13+57+12+18+22=206; bats --count over seven = 224`. R40's shape is "other". The SAME check passes, since `rates.py` regenerates without exit.

**Evidence:** `git diff f6793415..ce9b6914 -- replay-verdicts.tsv`, `recorded-verdicts.tsv` (R40)

---

## Claim 41: Commit f6793415 message: "94 of 113 scored hold, 19 are wrong (9 material), 8 cannot be told; 83 of 96 distinct claims hold. Every named shape but "order" has a wrong row no full pass caught"

**Location:** commit f6793415 (message body)
**Type:** Behavioral
**Verdict:** Stale
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the message's numbers against the tip. The "every named shape" part held then and holds now.
**Legibility-target:** for-author

"83 of 96" was true of f6793415's SAME grouping, which joined H45-r9-5 with H45-r9-2 and H55-r9-1. ce9b6914 split that group, so the tip gives `84/97` (`rates.txt:51`). ce9b6914's message records the correction ("distinct claims are 84/97"), so no action is needed beyond that record. The other numbers in the message match the tip.

**Evidence:** f6793415:`runs/fix-drift-unverified-score-2026-12-15/rates.py:72`, `rates.txt:1,51`

---

## Claim 42: Commit ce9b6914 message ("154 commits, not 160"; "five … not four"; "84/97"; "15 of 121 rows; Sonnet 5.5 made no line-number claim in its 20 replay rows"; "now check their inputs and exit before printing on a bad edit"; "Every output regenerates; replay-rows.json is byte-identical")

**Location:** commit ce9b6914 (message body)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every listed fix. The "16 weeks or more" phrase carries Claim 25's rounding note.
**Legibility-target:** for-orchestrator-synthesis

See Claims 2, 3, 11, 21 and 24 and Claims 35–37. `replay-rows.json` is unchanged in ce9b6914's diffstat, and it regenerates byte-identically.

**Evidence:** `git diff --stat f6793415..ce9b6914`, `$S/mutations.log`, `$S/replay-rows.json`

---

## Claim 43: Commit 6afd43e7 message: "fact-check k=1 (50 claims; 4 Incorrect, all doc numbers) and five critics (security none; performance 2; api-consistency 10; test-strategy 9 gaps; tech-debt 8 items) … The fix-drift lite check declined the fix diff on size."

**Location:** commit 6afd43e7 (message body)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the tallies as recorded in the pass-1 report files. It does not re-run pass 1.
**Legibility-target:** for-orchestrator-synthesis

- The fact-check report has `**Total claims checked:** 50` and `**Summary:** 35 verified, 6 mostly accurate, 0 stale, 4 incorrect, 5 unverifiable`.
- The security report says "No findings."
- The performance report's summary table has rows 1–2.
- The API report's table has rows 1–10.
- The test-strategy report lists G1–G9.
- The tech-debt report lists TD1–TD8.
- For the size decline, see Claim 1.

**Evidence:** `docs/reviews/code-fact-check-report-p1-2026-12-15-fix-drift-unverified-claim-score.md:9-10`, `docs/reviews/security-review-p1-…:20`, `docs/reviews/performance-review-p1-…:46-51`, `docs/reviews/api-consistency-review-p1-…:30-44`, `docs/reviews/test-strategy-review-p1-…:14-24`, `docs/reviews/tech-debt-triage-review-p1-…:11-18`

---

## Claims Requiring Attention

### Incorrect
None.

### Stale
- **Claim 41** (commit f6793415): "83 of 96 distinct claims" was correct before ce9b6914 split one SAME group. The tip is 84/97, and ce9b6914's message records the change. No action needed.

### Mostly Accurate
- **Claim 15** (`docs/working/research-…:60`, `rates.py:2-4`): "computes every … count, share" overreaches. 19/65 (29%), 13/9/4 and the 61-run breakdown are hand counts, all correct. Say "every rate and estimate, and most counts", or have `rates.py` print them.
- **Claim 25** (`docs/working/research-…:140,191`; ce9b6914 message): the computed wait is 15.6 weeks. "At least 16" rounds the floor up. Say "about 16 (15.6)".
- **Claim 38** (`rates.py:43`): H55-r9-1 flags both the rubric-A11 line cites and the override-log row with `fcris` :1449, which is H45-r9-5's subject. The pairing is a judgment and the counts do not change. The comment could say so.

### Unverifiable
- **Claim 12b** (`docs/working/research-…:40`): the 24 no-finding runs are listed nowhere. Checking them would take re-reading every record. This was acknowledged in pass 1 (C1).
- **Claim 14** (`docs/working/research-…:54`): the six-subagent process and the 11 hand re-checks are session history. The 11 IDs fit their stated verdict groups.

No new hallucination-pattern entry: no claim is Incorrect.

---

## Goal-Alignment Note

- **Success criterion:** "a code-fact-check report in the skill's format, every claim verdicted and tagged, returned as your final message."
- **Answered:** All ten focus areas are verdicted.
  1. Doc numbers against a fresh `rates.txt`: Claims 4–8, 16, 22–27, 30, 31.
  2. Git counts against a fresh `searches.txt`: Claims 10, 11.
  3. The five uncaught claims: Claim 21.
  4. Costs and per-call means: Claims 24, 39.
  5. Weekly rates: Claims 23, 25.
  6. 13/9/4: Claim 26.
  7. SAME groups and H45-r9-4: Claims 38, 40.
  8. Self-checks and regeneration: Claims 3, 34–37.
  9. Pinned test and row 77 verbatim: Claims 30, 32.
  10. Pass-1 rubric statements: Claims 1–3.

  Pass 1's fixes hold, and no number in the doc disagrees with `rates.txt` or `searches.txt`. The only differences are the 15.6→16 rounding and R38 named for the H55-r5-4 group.
- **Out of scope:** I did not re-score row verdicts beyond spot checks (R25, R36, R42, R43, R60, H55-r4-4). Minor-against-material is a judgment. I did not review the critics' own reports, apart from their tallies. I did no code-quality assessment.
- **Escalate:** Nothing blocking. The three Mostly-accurate items are wording-grade and do not change the recommendation.
- **Decisions I made:**
  - I treated R38 in the doc against H55-r5-4 in `rates.txt` as the same claim, because they are one SAME group, so I verdicted it Verified, not Mostly accurate.
  - I treated "at list price" as resting on Claude Code's `total_cost_usd` field.
  - I counted the "~" in A2's range column as separate from the 9 "~" file-line matches.
