Commit: f6793415

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-15-fix-drift-unverified-claim-score
**Scope:** Branch diff `73dcbd30..f6793415`: `docs/working/research-2026-12-15-fix-drift-unverified-claim-score.md`, `runs/fix-drift-unverified-score-2026-12-15/*.py` (docstrings and comments), and the message of commit f6793415
**Checked:** 2026-12-15
**Replication:** k=1 (loop pass, decision 031)
**Total claims checked:** 50
**Summary:** 35 verified, 6 mostly accurate, 0 stale, 4 incorrect, 5 unverifiable

Scratch and captured output are in `/tmp/claude-1000/s/019119643728/scratchpad/2026-12-15-fix-drift-unverified-claim-score/review/fc-p1/` (written as `$S` below). Every executed command ran with cwd `$S` (scripts and data passed by absolute path) or in the worktree for git commands, under `timeout`. All exited 0 unless noted. None is still running.

I read `docs/reviews/hallucination-patterns.md`. Claim 11 (a commit count that does not reproduce) fits the logged family of counts stated in commit messages that do not match a fresh count (lines 28, 30 and 33 of that file). It is a miscount, not a fabricated symbol, so it does not qualify for a new log entry. I wrote nothing to the repo.

---

## Claim 1: "121 rows found, 113 scored: 94 hold (94/113, 83%), 19 are wrong (9 of those in a material way), 8 cannot be told. … 83 of 96 distinct claims holding (86%) and 13 wrong (6 material)."

**Location:** `docs/working/research-2026-12-15-fix-drift-unverified-claim-score.md:10`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the arithmetic over the committed TSVs, as `rates.py` computes it. It does not establish that the per-row verdicts are right (sampled in Claims 19–22) or that the distinct-claim grouping is exact (Claim 18).

I ran `python3 -I $D/rates.py $D/replay-scored.tsv $D/recorded-verdicts.tsv > rates.out` at 2026-12-15T20:01:55Z, cwd `$S`, exit 0. `cmp` against the committed `rates.txt` printed RATES_SAME. Quoted from the output: `all  rows 121  holds 94/113 (83%)  wrong 19/113 (material 9)  cannot tell 8` and `distinct claims (duplicates once)  rows 104  holds 83/96 (86%)  wrong 13/96 (material 6)  cannot tell 8` (`rates.txt:1`, `:51`).

**Evidence:** `runs/fix-drift-unverified-score-2026-12-15/rates.txt:1-53`, `$S/rates.out`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 2: "Decision-log row 77 … says to narrow it if it does. About one claim in seven that it flags is false."

**Location:** `docs/working/research-2026-12-15-fix-drift-unverified-claim-score.md:11`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers row 77's revisit text and the 13/96 ratio. It does not establish whether "almost always" was met; that is a judgment.

Row 77 at 73dcbd30 reads: "Revisit (narrow the class) if unverified-claim findings almost always check out". 13/96 = 0.135, which is about 1/7.4.

**Evidence:** `docs/decisions/log.md` row 77 at 73dcbd30, `$S/arith.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 3: "Three of the four shapes the prompt names have such a row: another file's contents, a line number, and what a list includes. The fourth, another file's order, has one row in all, and it is wrong."

**Location:** `docs/working/research-2026-12-15-fix-drift-unverified-claim-score.md:12`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers what the prompt says and the shape counts. It does not establish the "caught by no full pass" attributions beyond those checked in Claims 22–23.

The prompt in `scripts/lite-review.py:121` at 73dcbd30 says: "(another file's contents or ordering, a line number, what a list includes)". `rates.txt:24` gives `shape: other file's order  rows 1  holds 0/1`. The uncaught wrong rows are R38 or H55-r4-4 (contents), R43 (line number) and R60 (list).

**Evidence:** `scripts/lite-review.py:121` at 73dcbd30, `rates.txt:12-25`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 4: "Of the 19 rows whose outcome a fix-drift commit body records, I score 16 of 17 as holding, with 2 I cannot tell; the loops said 18 of 19. That tally covered only 19 of the 65 recorded rows"

**Location:** `docs/working/research-2026-12-15-fix-drift-unverified-claim-score.md:13`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the id set, the counts and the loops' outcomes. It does not re-score the 19 rows.

`rates.txt:27` reads `the cycle's 19 commit-body rows  rows 19  holds 16/17 (94%)  wrong 1/17 (material 1)  cannot tell 2`. Grouping the `(body)` records in `recorded-rows.tsv` gives 1163216d6 R51–R54, 930026608 R55–R56, 6100db706 R57–R59, 4b1253977 R31–R33, 5149d84ee R06–R09, c20c7bc92 R03–R04 and 8f6f1b0cc R38. That is exactly `rates.py:47-48`'s set. 60c403468 (R25–R29) is correctly left out, because its body has no label. The only loop outcome in the set other than "holds" is R38's "wrong (finding true)", so the loops' tally was 18/19.

**Evidence:** `rates.py:47-49`, `recorded-rows.tsv`, `$S/rates.out`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 5: "Of the 65 recorded rows, mine agree with the loop's on 57 and contradict it on 1 (R36 …). On 7 I cannot tell. One more loop verdict (R42) was 'holds' until the next review pass corrected it."

**Location:** `docs/working/research-2026-12-15-fix-drift-unverified-claim-score.md:14`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the agree column counts and R42's record history. It does not re-check the 57 agreeing verdicts individually.

`rates.txt:28` reads `agree 57, contradict 1, open (I cannot tell) 7`. R42's record at 605064072 said "the raw result (line 7) (holds)". At 73dcbd30 it says "a one-line record of the result (line 7), not the raw result (partly wrong; fixed in pass 2, B1)" (`docs/working/research-2026-12-01-decision-records-match-what-runs.md:62`).

**Evidence:** `rates.txt:28`, `docs/working/research-2026-12-01-decision-records-match-what-runs.md:62` at 605064072 and at 73dcbd30
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 6: "Sonnet 5.5 became the default on 2026-12-14 (e48e454c). In the replay its rows hold 13 of 19 times (68%), against 52 of 58 (90%) for the recorded rows, most of which ran on Haiku 4.5."

**Location:** `docs/working/research-2026-12-15-fix-drift-unverified-claim-score.md:15`
**Type:** Reference / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the commit, its date and the rates. It does not establish which model each recorded run used.

e48e454c is dated `2026-12-14 21:42:17 -0800`, and its diff changes `-DEFAULT_MODEL = "claude-haiku-4-5-20251001"` to `+DEFAULT_MODEL = "claude-sonnet-5-5"`. The previous pin dates from ad33ce201 (2026-08-20). One residue: that time is 2026-12-15 in UTC, and `workflows/review-fix-loop.md` calls Haiku 4.5 "the default until 2026-12-15". The doc's date matches the commit's author date.

**Evidence:** `git show e48e454c -- scripts/lite-review.py`, `rates.txt:4,8`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 7: "`workflows/review-fix-loop.md` (§ Fix-commit drift check) names no trailer or fixed subject."

**Location:** `docs/working/research-2026-12-15-fix-drift-unverified-claim-score.md:19`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the section at lines 125–172 at 73dcbd30. It does not establish what other files might prescribe.

The section prescribes the command, how findings are handled and "(note that with the check's result, where the loop records it)". It names no trailer and no subject form (paraphrased, no quote available because the claim is about the absence of text across the 48-line section).

**Evidence:** `workflows/review-fix-loop.md:125-172` at 73dcbd30
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 8: "git log --no-merges -i --grep=fix-drift 821d26d46..73dcbd30 … The search returns 80 commits."

**Location:** `docs/working/research-2026-12-15-fix-drift-unverified-claim-score.md:22-25`
**Type:** Behavioral
**Verification mode:** executed
**Verdict:** Verified
**Confidence:** High
**Scope:** Covers the quoted command's count. It does not establish that the range start is right (Claim 9).

Command run at 2026-12-15T20:07:44Z in the worktree, exit 0. Output: `80`.

**Evidence:** `$S/git-counts.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 9: "821d26d46 is the last commit of the change behind row 77 (2026-10-25)."

**Location:** `docs/working/research-2026-12-15-fix-drift-unverified-claim-score.md:25`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the commit order on `feat/widen-fix-drift-check`. It does not establish that the 80 count changes materially; 3af99c0f3 falls inside the range either way.

821d26d46 is "fix: address review iteration 1 of the fix-drift widening". Two more commits of the same change follow it: 3af99c0f3 ("docs: confirming-pass wording; brief 2026-10-25-widen-fix-drift-check done", which edits `workflows/review-fix-loop.md`) and 4695470b9 ("handoff: ready"). The branch merged to main as 68287ee22 on 2026-10-28. A precise version would say "the last fix commit of the change".

**Evidence:** `$S/git-counts.txt` (ancestry-path listing)
**Legibility-target:** for-author

---

## Claim 10: "Only 7 of their bodies name an unverified-claim outcome: 1163216d6 (4 rows), 930026608 (2), 6100db706 (3), 4b1253977 (3), 5149d84ee (4), c20c7bc92 (2) and 8f6f1b0cc (1). … Three more bodies record outcomes without the label: 60c403468, 605064072 and 43ef08d71."

**Location:** `docs/working/research-2026-12-15-fix-drift-unverified-claim-score.md:25`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the bodies among the 80 that contain "unverified" and the three named unlabelled bodies. It does not establish that no other unlabelled body records an outcome.

Grepping the 80 bodies for "unverified" gives the seven named commits plus f2ae09fcb (a dev-cycle record of this task), 637a84e23 ("unverified in the sandbox", unrelated) and 3af99c0f3 (wording). None of those three records an outcome. The counts match the bodies, for example 1163216d6: "four Low "unverified claim" rows". 60c403468 says "its other four notes checked out", 605064072 says "Fix-drift check finding 3", and 43ef08d71 says "gave three Low notes". All three are in the 80.

**Evidence:** `git log -1 --format=%B` of each named commit
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 11: "The last search lists 160 commits."

**Location:** `docs/working/research-2026-12-15-fix-drift-unverified-claim-score.md:32-35`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the quoted `git log -G` command over `821d26d46..73dcbd30`. It does not establish which variant the author ran.

Run as quoted at 2026-12-15T20:07:44Z, exit 0, it prints `154`. The same count comes back with `-E`, with `-P`, and with merges included. Without `-i` it is 152, without the pathspec 161, and with the range ending at HEAD 155. No variant gives 160. This matches the logged family of counts that do not reproduce (hallucination-patterns lines 28, 30 and 33). Fix: state 154.

**Evidence:** `$S/git-counts.txt`
**Legibility-target:** for-author

---

## Claim 12a: "29 with at least one finding labelled "unverified claim", giving 59 rows (R01–R59); 2 whose findings fit the class but are not labelled, giving 6 rows (R60–R65)"

**Location:** `docs/working/research-2026-12-15-fix-drift-unverified-claim-score.md:37-39`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the run count implied by `recorded-rows.tsv`'s range column. It does not establish that the search found every recorded run.

R01–R59 have 29 distinct values in the `range` column (`sort -u | wc -l` gives 29). R60–R62 come from 43ef08d71 and R63–R65 from ca946f2a7.

**Evidence:** `runs/fix-drift-unverified-score-2026-12-15/recorded-rows.tsv`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 12b: "61 distinct fix-drift runs … 24 with no findings; 6 with findings of another or unclear type, listed in Gotchas."

**Location:** `docs/working/research-2026-12-15-fix-drift-unverified-claim-score.md:37-41`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers that the arithmetic sums (29+2+24+6 = 61) and that Gotchas (`:154-160`) lists six runs. It does not establish the 24 no-finding runs.

Nothing in the branch lists the 24 no-finding runs (paraphrased, no quote available because the claim is about the absence of any such list in the committed files). Verifying them would need that list, or a re-read of the 160- (in fact 154-) commit search.

**Evidence:** `docs/working/research-2026-12-15-fix-drift-unverified-claim-score.md:154-160`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 13: "runs/fix-drift-replay-2026-12-15/ holds 30 runs … I took the rows from each run's whole reply … the 6 rows the script's parser dropped are kept … 56 rows: Haiku 4.5 10, Haiku 5.5 26, Sonnet 5.5 20."

**Location:** `docs/working/research-2026-12-15-fix-drift-unverified-claim-score.md:45`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers completeness against every line of each `result` that mentions "unverified", and agreement of the parsed flag with findings.json. It does not establish behaviour on reply shapes not present in these 30 runs.

I re-ran `extract-replay-rows.py` (2026-12-15T20:01:55Z, exit 0); its output is byte-identical to `replay-rows.json` (ROWS_SAME). My own check (`check_extract.py`) found, for every one of the 30 runs, that the count of `result` lines containing "unverified" equals the count of extracted rows. It also found that the count of findings.json entries with an "unverified" domain equals the count of extracted rows with `parsed: true`. Totals: `Counter({'H55': 26, 'S55': 20, 'H45': 10}) 56 unparsed 6`.

**Evidence:** `$S/extract-check.txt`, `$S/rows.out`, `extract-replay-rows.py:13-37`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 14: "Six research subagents ran the per-row checks … I then re-checked 11 rows by hand … All 11 agreed."

**Location:** `docs/working/research-2026-12-15-fix-drift-unverified-claim-score.md:54`
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** High
**Verification mode:** static
**Scope:** Covers nothing about the process. My independent re-checks of 7 of the 11 named rows (H55-r2-1, H55-r4-4, H55-r4-5, H55-r8-1, R25, R43, H45-r9-2) agree with the TSV verdicts.

The subagents' transcripts are not committed (paraphrased, no quote available because the claim concerns session history outside the repo).

**Evidence:** n/a (session history)
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 15: Rates table (all, distinct, recorded, replay, parsed-only, per model, cycle's 19)

**Location:** `docs/working/research-2026-12-15-fix-drift-unverified-claim-score.md:63-75`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every cell against the freshly regenerated `rates.txt`. It does not establish that the verdicts are right.

Each row matches `rates.txt:1-8,27,51`. For example `replay, parsed rows only  rows 50  holds 37/49 (76%)  wrong 12/49 (material 5)  cannot tell 1` and `replay, model S55  rows 20  holds 13/19 (68%)  wrong 6/19 (material 3)  cannot tell 1`. `rates.py:23` defines `scored = h + w`, so cannot-tell rows are excluded, as `:63` says.

**Evidence:** `$S/rates.out`, `rates.py:19-26`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 16: By-shape table

**Location:** `docs/working/research-2026-12-15-fix-drift-unverified-claim-score.md:79-86`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each cell and the wrong-row material counts. It does not establish that the shape assignments are right; one same-prose pair has two shapes (Claim 18).

All cells match `rates.txt:10-25`. For example `shape: list includes  rows 13  holds 7/12 (58%)  wrong 5/12 (material 4)  cannot tell 1`, with recorded 5/7 and replay 2/5. Contents material 4 = H55-r5-4, H55-r8-1, S55-r8-1, R38.

**Evidence:** `rates.txt:10-25,30-49`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 17: "They are the ten ranges after which a full pass found faults (decision-log row 92's answer key)."

**Location:** `docs/working/research-2026-12-15-fix-drift-unverified-claim-score.md:89`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the provenance of the ten ranges. It does not establish the claimed effect on the hold rate.

Row 92: "Over the ten runs a pass followed, that pass found 52 rows". The replay doc: "scoring each against row 92's own answer key" (`docs/working/research-2026-12-15-fix-drift-replay.md:3`).

**Evidence:** `docs/decisions/log.md` row 92, `docs/working/research-2026-12-15-fix-drift-replay.md:3,27` at 73dcbd30
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 18: "Thirteen groups of rows flag the same prose at the same commit … The "distinct claims" line counts each group once."

**Location:** `docs/working/research-2026-12-15-fix-drift-unverified-claim-score.md:90`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all 13 groups in `rates.py:60-74`. It does not establish that no ungrouped rows share prose.

Twelve groups are the same prose. One is not: `{"H45-r9-2", "H45-r9-5", "H55-r9-1"}  # build-loop-check.bats line cites at 6c431b84` (`rates.py:72`) merges two different sentences in two files. H45-r9-2 is rubric row A11 (`code-review-rubric-2026-11-26-feat-code-review-every-pass.md:59` at 6c431b84: "the calls are at `:1281`, `:1455` and `:1557`"). H45-r9-5 is the override-log row (`override-log.md:952`: "`fcris` (`…:1449`) copies the verdict assertion of `rubis` (`:1181`)…"). The precise count is 14 distinct prose groups among these rows, which gives 84/97 rather than 83/96; all are "holds", so the direction is unchanged.

A second issue: the group `{"H45-r9-4","R40"}` carries two shapes, "list includes" and "other". My consistency check printed `MIXED {('holds','','other'), ('holds','','list includes')}`. The same prose is therefore counted under two shapes in Claim 16's table.

**Evidence:** `rates.py:60-74`, rubric `:59` and `override-log.md:952` at 6c431b84
**Legibility-target:** for-author

---

## Claim 19: R36: "The loop checked the size and first bytes and called it true. The file is 187 bytes of ASCII text left from a PNG: it has no `0x89` signature and its highest byte is 126. The next pass's fact-check rated it Mostly accurate (rubric A17)."

**Location:** `docs/working/research-2026-12-15-fix-drift-unverified-claim-score.md:95`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the blob at 125fe9fc and 82db3ab8 (the same blob, d79083d1) and rubric A17. It does not establish the "minor" severity, which is a judgment.

`git show 125fe9fc:test/skills/fact-check/fixtures/tc-7.3-binary-content.md`, measured with python3: `187 first b'P' max 126 IDAT at 52 after IDAT 131`. The loop's record: "`wc -c` and its first bytes confirm it" (`research-2026-11-26-report-fixtures-review-fix-loop.md:179`). A17: "187 bytes of ASCII text left from a PNG header … Mostly accurate". The "131 of 187 bytes after IDAT at offset 52" figure in the H55-r3-1 evidence also checks out.

**Evidence:** `$S/tc73-125fe9fc.bin`, `docs/reviews/code-review-rubric-2026-11-26-report-fixtures-review-fix-loop.md:74,82` at 73dcbd30
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 20: R42: "The loop's first record (605064072) said the history file holds "the raw result" (holds). The next pass's fact-check (row B1) found that it holds a one-line summary, and the record was amended"

**Location:** `docs/working/research-2026-12-15-fix-drift-unverified-claim-score.md:96`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the two versions of the record. It does not re-open the history file itself.

Quoted in Claim 5 from `:62` at 605064072 and at 73dcbd30 ("partly wrong; fixed in pass 2, B1").

**Evidence:** `docs/working/research-2026-12-01-decision-records-match-what-runs.md:62`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 21: R33: "read literally, the line is 948 characters. The loop clarified the prose afterwards (4b125397)."

**Location:** `docs/working/research-2026-12-15-fix-drift-unverified-claim-score.md:99`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the clarification commit. It does not establish the 948 figure.

The clarification checks out. 4b1253977's diff changes "…at 5ff17c20, 1,115 of them, piped" to "…at 5ff17c20, written out for a fixture like this one, 1,115 positions, piped" (`test/scripts/build-loop-orchestrator.bats` at c4a6e020 → 4b1253977). I did not identify and measure which line at 5ff17c20 is "the line" (paraphrased, no quote available because the doc does not name the file or line it measured). That identification is what verifying 948 would need.

**Evidence:** `git show 4b1253977 -- test/scripts/build-loop-orchestrator.bats`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 22: Wrong-row table attributions: A17, A25, A15, A14 (for H55-r4-5, S55-r4-3, S55-r5-1), A44, R1, B1; R38 and R43 fixed in the next commit; R60 fixed in the same commit; and each row's "wrong" verdict

**Location:** `docs/working/research-2026-12-15-fix-drift-unverified-claim-score.md:106-120`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers each wrong row's verdict, re-checked at its B with `git show B:PATH`, and each rubric row at 73dcbd30. R25 is excluded and handled in Claim 23. It does not establish the severity labels, which are judgments.

- S55-r2-6: at 125fe9fc, tc-7.2's and tc-7.4's quoted sentences sit on report line 3, not line 1. A15 says "for tc-7.2 and tc-7.4 the quoted sentence is the report's third line".
- H55-r4-4: at efbaf62c, `:117` glosses S1 as "concurrency between sessions and outside parties' text". `docs/constraints.md:15` has neither phrase. The same sentence is at `:117` on main (1061f90f).
- H55-r4-5, S55-r4-3: at efbaf62c, `:196-198` reads "## For the dev cycle / (filled in at the end)".
- S55-r5-1: at 2fdc37e8, `:223-225` reads the same. A14: "still read "(filled in at the end)" at 8f6f1b0c".
- H55-r5-4 / R38: rubric C18 at 2fdc37e8 says "The lite check's output line is now quoted in the research doc". `:173` has only "Lite fix-drift check over `c4ffb10d..efbaf62c`: no findings." 8f6f1b0c, the next commit, adds the quote.
- H55-r7-1: `_is_hard` returns True for `cand.name == "CLAUDE.md" and cand.parent == HOME` whatever `dirs` is (`hooks/guard-trusted-writes.py:255-256` at 81147a4d). A `..` spelling of `~/CLAUDE.md` therefore classifies "hard-dotdot" outside the config dir. A44 says the same.
- H55-r8-1 / S55-r8-1: `rubric.md:16-17` at 2857de7b says "A new date mid-loop is a continuation … opens with the Carried forward table". That contradicts `:42-43`. R1 is "Incorrect".
- R43: the record says "file line numbers, not row numbers (wrong; reworded in the next commit)".
- R60: `git diff --stat c06241f6 657d6aa4` lists `scripts/lib/rubric-check.sh`, `test/scripts/build-loop-check.bats` and `workflows/pr-prep.md` outside docs/. The rubric sentence named two of them. 43ef08d71 adds the pr-prep sentence.

**Evidence:** the rubric rows at 73dcbd30 (`report-fixtures…:72,74,82`, `fix-egress…:71`, `questions-feedback-guard…:141`, `feat-code-review-every-pass…:56`); the files above at each B
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 23: R25 "also found by … rubric A4 records the same correction" and "So four wrong claims were found by nothing but this check: H55-r4-4, R38, R43 and R60" (repeated in the owner question: "4 of the false ones were caught by nothing else")

**Location:** `docs/working/research-2026-12-15-fix-drift-unverified-claim-score.md:117,122,171`
**Type:** Reference
**Verdict:** Incorrect
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers where R25's prose came from and what rubric A4 records. It does not change the doc's keep-the-class conclusion, because the list shape already has R60.

The "thirteen more files" prose was added by db8ec47e, the fix for A4: `+0. What the repo did before … and thirteen more files).` A4 itself flagged a different, earlier sentence ("About fifteen files … most with the unset too"). Its note says the "thirteen more files" correction came "after the fix-drift check asked for the count" (`code-review-rubric-2026-11-25-hook-tests-that-cannot-fail.md:43`). The correction landed in 60c40346, the same commit as the record. So no full pass ever saw R25's prose. Like R60, it was found by nothing but this check, which makes five such claims (H55-r4-4, R25, R38, R43, R60), not four. Medium confidence because one could argue that A4 caught "the same falsehood" in a sibling sentence. Fix: count R25 among the uncaught rows, or state that A4 flagged a different sentence.

**Evidence:** `git show db8ec47e`, `git show 60c403468`, `docs/reviews/code-review-rubric-2026-11-25-hook-tests-that-cannot-fail.md:43` at 73dcbd30, `recorded-verdicts.tsv` R25
**Legibility-target:** for-author

---

## Claim 24: "The constraint-S1 gloss in `docs/working/research-2026-11-26-egress-android-review-fix-loop.md:117` is still wrong on main. S1 does not mention "concurrency between sessions and outside parties' text"."

**Location:** `docs/working/research-2026-12-15-fix-drift-unverified-claim-score.md:111,182`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers main at 1061f90f and at 73dcbd30. It does not establish whether a later brief already exists.

`:117` reads "(constraint S1 in `docs/constraints.md`: gates defend against honest slips by a same-uid loop, concurrency between sessions and outside parties' text, not a deliberately hostile loop)". `docs/constraints.md:15` reads "Gates defend against honest slips by a same-uid loop, not a deliberately hostile one".

**Evidence:** both files at main and at 73dcbd30
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 25: "constraint S5 in `docs/constraints.md` counts the status quo as a valid outcome"

**Location:** `docs/working/research-2026-12-15-fix-drift-unverified-claim-score.md:126`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers S5's text only.

`docs/constraints.md:19`: "S5: … the status quo and deciding against a feature are valid outcomes".

**Evidence:** `docs/constraints.md:19` at 73dcbd30
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 26: "With 15 rows it is also under the brief's 30-row bar" / "the brief asks for one only at three or more" / the brief's drop-or-keep rule

**Location:** `docs/working/research-2026-12-15-fix-drift-unverified-claim-score.md:126,129,133`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the brief's acceptance criterion 4.

The brief says: "A shape whose rows almost always hold is a candidate to drop. A shape with even one wrong row that a full pass did not also catch is evidence to keep it. If the data is too thin to tell (say, under 30 scored rows)… Run divergent design only if three or more narrowings are viable."

**Evidence:** `docs/working/briefs/2026-12-15-fix-drift-unverified-claim-score.md` at 73dcbd30
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 27: "the prompt's general "specifics about material the diff does not show"" and "(`counts-written-from-recollection-not-command-output`, FP-153 in `docs/failure-patterns.md`)"

**Location:** `docs/working/research-2026-12-15-fix-drift-unverified-claim-score.md:131`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the quoted strings only.

The prompt says: "When such prose states specifics about material the diff does not show" (`scripts/lite-review.py:121`). `docs/failure-patterns.md:295` reads: "**FP-153** 2026-09-12 symptom:counts-written-from-recollection-not-command-output cause:unverified-claim".

**Evidence:** `scripts/lite-review.py:121`, `docs/failure-patterns.md:295` at 73dcbd30
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 28: "The records show about 9 a week (65 in a little over 7 weeks)"

**Location:** `docs/working/research-2026-12-15-fix-drift-unverified-claim-score.md:135`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers 2026-10-25..2026-12-15. It does not establish that the rate is uniform over the period.

python3 output: `weeks 7.29 rows/week 8.92`.

**Evidence:** `$S/arith.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 29: "Line numbers are 15 of 104 rows (about 14%). Fifteen more scored rows (to reach 30) means about 104 more findings."

**Location:** `docs/working/research-2026-12-15-fix-drift-unverified-claim-score.md:137`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the share and the derived finding count. It does not establish the right share for a future Sonnet replay (Claim 30).

The fraction mixes two denominators. The 15 line-number rows are out of all 121 rows: `rates.txt:12` gives `shape: line number  rows 15`. The 104 is the distinct-claim count (`rates.txt:51`), and among distinct claims there are 13 line-number rows, because the r9 group merges 3. Consistent shares are 15/121 = 12.4% or 13/104 = 12.5%, giving about 120 more findings, not 104. python3 output: `findings for 15 more: at 15/104 104.0, at 15/121 121.0, at 13/104 120.0`.

**Evidence:** `$S/arith.txt`, `rates.txt:12,51`
**Legibility-target:** for-author

---

## Claim 30: "A new replay on Sonnet 5.5: about 52 runs at 2 unverified rows a run, about $10 at list price ($0.195 a call in the 2026-12-15 replay)"

**Location:** `docs/working/research-2026-12-15-fix-drift-unverified-claim-score.md:138`
**Type:** Behavioral / Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the per-run row rate, the per-call cost and the product. It does not establish that a Sonnet replay would yield line-number rows at all.

These parts check out:
- Sonnet's replay has 20 rows over 10 runs, so 2 a run.
- The replay doc gives "Sonnet 5.5 $1.95" over ten runs (`research-2026-12-15-fix-drift-replay.md:10`), which is $0.195 a call.
- 52 × 0.195 = 10.14.

Two problems:
- The 52 inherits Claim 29's 104. It should be about 60 runs, or about $12.
- Sonnet 5.5's own replay rows include 0 line-number rows out of 20 (`line-number rows: … S55 0 / 20`). The pooled share, which comes from Haiku and the recorded rows, may not carry over to a Sonnet replay.

**Evidence:** `$S/arith.txt`, `docs/working/research-2026-12-15-fix-drift-replay.md:10` at 73dcbd30
**Legibility-target:** for-author

---

## Claim 31: "Waiting for live loops: about 12 weeks at the recorded rate of 1.3 line-number rows a week." (and option [3]'s "re-score in about 12 weeks")

**Location:** `docs/working/research-2026-12-15-fix-drift-unverified-claim-score.md:139,177`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the recorded line-number rate over 2026-10-25..2026-12-15. It does not establish future rates.

The recorded rows include 7 line-number rows: R17, R18, R20, R21, R43, R44, R53. Over 7.29 weeks that is 0.96 a week, so 15 more rows take about 16 weeks. The 1.3 figure is 9 a week × the mixed 15/104 share from Claim 29: `9*15/104=1.30 -> weeks 11.6`. That is not the recorded rate. python3 output: `recorded line rows/week 0.96 weeks-to-15 15.6`. Option [3] in the owner question carries the same 12.

**Evidence:** `$S/arith.txt`, `recorded-verdicts.tsv`
**Legibility-target:** for-author

---

## Claim 32: "today about half the records keep only "each checked and holds""

**Location:** `docs/working/research-2026-12-15-fix-drift-unverified-claim-score.md:139`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers nothing. Checking it would need all 61 records classified.

Neither TSV has a column marking which records give claim text (paraphrased, no quote available because the claim concerns the absence of such a column). Verifying it would mean reading each record cited in `recorded-rows.tsv`'s `record` column.

**Evidence:** `recorded-rows.tsv` header
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 33: "a strict reading (material only) gives a hold rate of 94/103 … The strict count comes from `rates.txt`'s material column."

**Location:** `docs/working/research-2026-12-15-fix-drift-unverified-claim-score.md:145`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the arithmetic. It does not establish which reading the owner would choose.

94/103 = holds/(holds + 9 material), which drops the 10 minor-wrong rows from the denominator. Counting minor-wrong rows as holds, the plainer "material only" reading, gives 104/113 = 92% (python3: `94/103=0.913 104/113=0.920`). The conclusion does not change. The sentence should say which reading it uses. The "Even on that reading … R38, R43 and R60" part is verified.

**Evidence:** `$S/arith.txt`, `rates.txt:1`
**Legibility-target:** for-author

---

## Claim 34: FP-211 "is the script's parser dropping numbered rows without notice"; the grep; "The cause tag `unverified-claim` in that file is a cause category"

**Location:** `docs/working/research-2026-12-15-fix-drift-unverified-claim-score.md:150-153`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the FP-211 line and the cause tag.

`docs/failure-patterns.md:353` reads: "**FP-211** 2026-12-14 symptom:lite-review-dropped-numbered-finding-rows-it-could-not-parse-without-notice-and-printed-FINDINGS-NONE…". The grep `lite-review|fix-drift` matches only that line. FP-153 shows `cause:unverified-claim` as a cause tag.

**Evidence:** `docs/failure-patterns.md:295,353` at 73dcbd30
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 35: "`scripts/harness-feedback.py`'s docstring says `pending` exits 3 when a file cannot be read. At 847b9f6f a permission-denied file gives exit 2, because `pending` catches only `Usage`."

**Location:** `docs/working/research-2026-12-15-fix-drift-unverified-claim-score.md:161,183`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `pending` on a chmod-000 FILE and on a missing FILE at 847b9f6f. It does not establish behaviour at main.

The docstring says "pending exits 3 when a file cannot be read or compared" (`scripts/harness-feedback.py:28`). `parsed()` catches only `except Usage as exc:` (`:603`). `read_text`'s `open(path, "rb")` raises PermissionError, which reaches `main`'s `except OSError … return 2` (`:677-679`).

I ran `python3 -I $S/hf.py pending ./denied.md /cw ./src` (uid 1000, file chmod 000) at 2026-12-15T20:05:21Z, cwd `$S/probe-hf`. Exit 2: `harness-feedback: [Errno 13] Permission denied: './denied.md'`. A missing file exits 3: `feedback UNREADABLE: …no such file`.

**Evidence:** `$S/probe-hf/hf-out.txt`, `$S/probe-hf/hf-out2.txt`, `scripts/harness-feedback.py:28,85-99,592-629,667-679` at 847b9f6f
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 36: "Decision-log row 77 … is the 2026-10-25 change that added the "unverified claim" class; its trigger is "narrow the class if unverified-claim findings almost always check out". … The cycle's step-2 reading (18 of 19) … those were a third of the recorded rows"

**Location:** `docs/working/research-2026-12-15-fix-drift-unverified-claim-score.md:166`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers row 77's text and the 19/65 share.

The quoted trigger is not verbatim. Row 77 reads "Revisit (narrow the class) if unverified-claim findings almost always check out"; the meaning is the same. "A third" is 19/65 = 29%; `:13` states the exact "19 of the 65". "83 of 96" and "13 of 19" are verified.

**Evidence:** `docs/decisions/log.md` row 77 at 73dcbd30, `$S/arith.txt`
**Legibility-target:** for-author

---

## Claim 37: "Q-194 [2] is the owner's 2026-10-22 answer that widened the fix-drift check to fact-check a fix's prose, which added this class. Any narrowing undoes part of that choice."

**Location:** `docs/working/research-2026-12-15-fix-drift-unverified-claim-score.md:168`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers Q-194's answer and row 77's rationale. It does not establish that option [2]'s text named the unverified-claim class; the class came in when the answer was implemented.

`questions-archive.md:4424` says "**Answered (docs/human-author/answers-10-22-26.txt): [2], widen the drift check.**", and option [2] is "The fix-drift lite check also fact-checks prose that fixes add". Row 77 says "User answer to Q-194 ([2]) … A diff-only fact-check alone would not have caught D1, hence the unverified-claim class."

**Evidence:** `docs/working/questions-archive.md:4421-4439`, `docs/decisions/log.md` row 77 at 73dcbd30
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 38: Owner-question figures: "claims that are true, about 5 in 6" and "14 of 15 such claims held"

**Location:** `docs/working/research-2026-12-15-fix-drift-unverified-claim-score.md:175-176`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers these two figures. The "4 of the false ones" and "about 12 weeks" figures are verdicted in Claims 23 and 31.

83/96 = 0.865, about 5/6 (0.833). `rates.txt:12` reads `holds 14/15`.

**Evidence:** `$S/arith.txt`, `rates.txt:12`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 39: "The tables below are generated by `appendix.py` from those files, with claims cut at 140 characters." / "replay-scored.tsv holds the 56 replay rows … recorded-rows.tsv and recorded-verdicts.tsv hold the 65 recorded rows"

**Location:** `docs/working/research-2026-12-15-fix-drift-unverified-claim-score.md:187-192`
**Type:** Behavioral
**Verification mode:** executed
**Verdict:** Verified
**Confidence:** High
**Scope:** Covers byte-identity of the regenerated appendix with `appendix.md.txt` and with the doc's lines 194–327. It does not establish that the TSVs are right.

`python3 -I $D/appendix.py …replay-scored.tsv …recorded-rows.tsv …recorded-verdicts.tsv > appendix.out` ran at 2026-12-15T20:01:55Z, exit 0. `cmp` with `appendix.md.txt` printed APPX_SAME. `diff` of the doc's lines 194 to the end against `appendix.md.txt` printed DOC_APPX_SAME (134 lines each). The TSVs have 57 and 66 lines including headers.

**Evidence:** `$S/appendix.out`, `$S/docappx.out`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 40: "Three replay claims are the same prose as a recorded row … the 187 bytes (R36), the C18 quote (R38) and the 206 and 224 counts (R40)."

**Location:** `docs/working/research-2026-12-15-fix-drift-unverified-claim-score.md:196`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the replay/recorded pairs in `SAME`. Claim 18 notes the shape mismatch inside the R40 pair.

`rates.py:61,69,73` pair R36, R38 and R40 with replay rows. Both members of each pair cite the same sentence at the same B (rubric C14 at 6c431b84 for R40).

**Evidence:** `rates.py:60-74`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 41: appendix.py docstring: "Print the research doc's appendix tables (markdown) from the scored TSVs. … Claims are cut at 140 characters"

**Location:** `runs/fix-drift-unverified-score-2026-12-15/appendix.py:2-5`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the claim cut and the output. Path, record and loop-says cells use other widths (80, 90, 50), which the docstring does not claim.

`def cell(s, n=140): … return s if len(s) <= n else s[: n - 1] + "…"` (`appendix.py:13-15`) gives at most 140 characters. The run is the one in Claim 39.

**Evidence:** `appendix.py:13-15`, `$S/appendix.out`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 42: build-replay-table.py docstring and comments: "VERDICTS.tsv: id, verdict, shape, evidence note (tab-separated, no header)" and ""none" means nothing on main records it"

**Location:** `runs/fix-drift-unverified-score-2026-12-15/build-replay-table.py:2-6,17-18`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the join and the input format. It does not establish that the SEVERITY and ALSO_FOUND judgments are right beyond Claims 22–23.

`python3 -I $D/build-replay-table.py $D/replay-rows.json $D/replay-verdicts.tsv > scored.out` ran at 2026-12-15T20:01:55Z, exit 0, and is byte-identical to `replay-scored.tsv` (SCORED_SAME). A header line would raise KeyError on `SHAPES[s]` (`:38`), so the 56-line file has no header. The only "none" entry is H55-r4-4, whose sentence is on main (Claim 24).

**Evidence:** `$S/scored.out`, `build-replay-table.py:32-41`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 43: extract-replay-rows.py docstring: "Reads each run's raw-envelope.json `result` text …, not only findings.json, so rows the script's parser dropped are kept and marked parsed=False."

**Location:** `runs/fix-drift-unverified-score-2026-12-15/extract-replay-rows.py:2-6`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the 30 committed runs. It does not establish correctness for reply shapes absent here: rows whose fields are split by `|` without spaces, or a non-unverified finding sharing (path, title) with a dropped unverified row, which would mark that row parsed.

`parsed_titles = {(x["path"], x["title"]) for x in fj["findings"]}` and `"parsed": (path.strip(), title) in parsed_titles` (`:18,36`). The per-run counts match (Claim 13).

**Evidence:** `$S/extract-check.txt`, `extract-replay-rows.py:13-37`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 44: rates.py docstring: "A rate is holds / scored, where scored = holds + wrong (cannot-tell rows are listed apart)."

**Location:** `runs/fix-drift-unverified-score-2026-12-15/rates.py:2-5`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `line()`.

`h, w, t = c["holds"], c["wrong"], c["cannot tell"] … scored = h + w` (`rates.py:21-23`). The usage line reproduces `rates.txt` (Claim 1).

**Evidence:** `rates.py:19-26`, `$S/rates.out`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 45: rates.py comment: "The cycle's tally: the 19 rows whose outcome a fix-drift commit body records."

**Location:** `runs/fix-drift-unverified-score-2026-12-15/rates.py:46`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Same as Claim 4.

The id set at `:47-48` equals the labelled `(body)` records (Claim 4).

**Evidence:** `rates.py:46-49`, `recorded-rows.tsv`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 46: rates.py comment: "Rows about the same prose at the same commit (several models, or a replay row and a recorded row) count once here"

**Location:** `runs/fix-drift-unverified-score-2026-12-15/rates.py:58-59`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Same as Claim 18.

The group at `:72` (`{"H45-r9-2", "H45-r9-5", "H55-r9-1"}`) joins rubric A11's sentence with the override-log row's sentence, which are different prose with the same citations. One distinct claim is undercounted.

**Evidence:** `rates.py:72`
**Legibility-target:** for-author

---

## Claim 47: Commit f6793415 message: "Scores 121 rows (65 recorded … 56 from the 2026-12-15 replay) …: 94 of 113 scored hold, 19 are wrong (9 material), 8 cannot be told; 83 of 96 distinct claims hold."

**Location:** commit f6793415 (message body)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Same as Claim 1. The 83/96 carries Claim 18's grouping residue.

These match `rates.txt:1,4,2,51`.

**Evidence:** `git log -1 --format=%B f6793415`, `$S/rates.out`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 48: Commit f6793415 message: "Every named shape but "order" has a wrong row no full pass caught … the material-only reading gives the same conclusion."

**Location:** commit f6793415 (message body)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Same as Claims 3, 22 and 23.

R38 (contents, material), R43 (line, material) and R60 (list, material) were each fixed before any pass saw them (Claim 22).

**Evidence:** `recorded-verdicts.tsv` R38, R43, R60
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 49: Commit f6793415 message: "per-row checks ran in six research subagents, 11 rows re-checked by hand (all agreed); recorded rows were reconstructed from loop records because raw outputs were never committed"

**Location:** commit f6793415 (message body)
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** High
**Verification mode:** static
**Scope:** Same as Claim 14. The "raw outputs never committed" part matches the records, for example "its output was not saved" (`research-2026-12-01-decision-records-match-what-runs.md:62`).

This rests on session history outside the repo (paraphrased, no quote available because no transcript is committed).

**Evidence:** n/a
**Legibility-target:** for-orchestrator-synthesis

---

## Claims Requiring Attention

### Incorrect
- **Claim 11** (`docs/working/research-2026-12-15-fix-drift-unverified-claim-score.md:35`): the quoted `-G` search lists 154 commits, not 160. State 154.
- **Claim 23** (`…:117,122,171`): R25's "thirteen more files" was added by A4's own fix and caught only by the fix-drift check (A4 flagged a different sentence). Five wrong claims were found by nothing else, not four; the owner question repeats the 4.
- **Claim 29** (`…:137`): "15 of 104" mixes all-row and distinct-row denominators. It should be 15/121 or 13/104 (about 12.5%), so about 120 more findings, not 104.
- **Claim 31** (`…:139,177`): the recorded line-number rate is 7 rows in 7.3 weeks (about 0.96 a week, about 16 weeks), not 1.3 a week and 12 weeks. 1.3 comes from the mixed share. Option [3] repeats the 12.

### Stale
- None.

### Mostly Accurate
- **Claim 9** (`…:25`): 821d26d46 is the last fix commit; 3af99c0f3 and 4695470b9 follow on the branch, which merged 2026-10-28 (68287ee22).
- **Claim 18** (`…:90`) / **Claim 46** (`rates.py:58-59,72`): one SAME group joins two different sentences (rubric A11 and the override-log row), which gives 84/97, not 83/96. The H45-r9-4/R40 pair carries two shapes.
- **Claim 30** (`…:138`): the arithmetic is right but inherits the 104 (about 60 runs or about $12). Sonnet's own replay had 0 line-number rows out of 20.
- **Claim 33** (`…:145`): 94/103 drops minor-wrong rows from the denominator; counting them as holds gives 104/113. Say which reading is used.
- **Claim 36** (`…:166`): row 77's trigger is quoted non-verbatim; "a third" is 29%.

### Unverifiable
- **Claim 12b** (`…:37-41`): the 24 no-finding runs are not listed anywhere committed.
- **Claim 14** (`…:54`) / **Claim 49** (commit f6793415): the subagent process and the 11 hand re-checks are session history. The 7 I re-checked independently agree.
- **Claim 21** (`…:99`): the line measured as 948 characters is not named.
- **Claim 32** (`…:139`): "about half the records" would need every record classified.

## Goal-Alignment Note

SKILL.md has no canonical template for this note, so it uses the three fields of the brief.
- **User goal:** land a research branch whose numbers and claims are right, through a review-fix loop.
- **Current task:** fact-check every checkable claim in the research doc, the scripts' docstrings and comments, and commit f6793415's message.
- **Success criterion:** every claim verdicted and tagged, in the skill's format. Met: 50 atomic claims, all tagged.

Alignment: the headline numbers, all rate and shape tables, the appendix regeneration, the extraction, the commit-search count of 80, the side finding and every sampled wrong-row and holds-row verdict reproduce. The defects are in four places:
- the 160 count;
- the R25 "also found by" attribution, which makes the "4 caught by nothing else" figure in the owner question 5;
- the "what more data would cost" arithmetic (mixed 15/104 share, 1.3 a week, 12 weeks), which also feeds option [3]'s "about 12 weeks";
- one over-merged SAME group (83/96 should be 84/97).

None of these reverses the keep-the-class recommendation. The cost figures and the owner-facing counts are what the owner would act on, so they are for-author fixes before merge.
