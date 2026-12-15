# Research: score the fix-drift check's "unverified claim" findings

- **Goal**: score every recorded "unverified claim" finding of the fix-drift check (`scripts/lite-review.py --mode fix-drift`) against the files it was about, and say whether the class should be narrowed. Research only: no change to the script or its prompt.
- **Project state**: read at 73dcbd30, the default branch's commit at dispatch. Every verdict below was taken at the commit the claim was made at (`git show B:PATH`), never from a working tree.
- **Brief**: `docs/working/briefs/2026-12-15-fix-drift-unverified-claim-score.md`. Branch `research/fix-drift-unverified-claim-score`. Policy: self-merge.
- **Task status**: complete. No live `claude -p` call. Scripts and data are in `runs/fix-drift-unverified-score-2026-12-15/`.

## Short answer

- **121 rows found, 113 scored: 94 hold (94/113, 83%), 19 are wrong (9 of those in a material way), 8 cannot be told.** Counting prose that several rows flag only once, that is 84 of 97 distinct claims holding (87%) and 13 wrong (6 material).
- The class does not "almost always check out". Decision-log row 77 (the 2026-10-25 change that added the class) says to narrow it if it does. About one claim in seven that it flags is false.
- **Recommendation: keep the class as it is.** Under the brief's own rule, a shape stays when even one wrong row in it was not caught by a full pass as well. Three of the four shapes the prompt names have such a row: another file's contents, a line number, and what a list includes. The fourth, another file's order, has one row in all, and it is wrong. Only the residue ("other": counts, history, code behaviour) passes the rule, and it is not a shape the prompt names. So fewer than three narrowings are viable, and no divergent-design pass was run.
- The cycle's tally holds up on its own rows. Of the 19 rows whose outcome a fix-drift commit body records, I score 16 of 17 as holding, with 2 I cannot tell; the loops said 18 of 19. That tally covered only 19 of the 65 recorded rows, though, and it had no replay rows.
- **The loops' own verdicts are mostly right.** Of the 65 recorded rows, mine agree with the loop's on 57 and contradict it on 1 (R36, the "187 bytes of a PNG file"). On 7 I cannot tell. One more loop verdict (R42) was "holds" until the next review pass corrected it.
- **Under the current default model the hold rate is lower.** Sonnet 5.5 became the default on 2026-12-14 (e48e454c). In the replay its rows hold 13 of 19 times (68%), against 52 of 58 (90%) for the recorded rows, most of which ran on Haiku 4.5. Expect more wrong claims caught per run from now on, not fewer.

## What was counted (acceptance criterion 1)

**Fix-drift commits.** `workflows/review-fix-loop.md` (§ Fix-commit drift check) names no trailer or fixed subject. The loops write "fix-drift" in the subject or body, so the search was:

```
git log --no-merges -i --grep=fix-drift 821d26d46..73dcbd30
```

821d26d46 is the last fix commit of the change behind row 77 (2026-10-25); a wording commit and the handoff marker follow it on that branch, which merged on 2026-10-28 (68287ee22). The search returns **80 commits**. Only 7 of their bodies name an unverified-claim outcome: 1163216d6 (4 rows), 930026608 (2), 6100db706 (3), 4b1253977 (3), 5149d84ee (4), c20c7bc92 (2) and 8f6f1b0cc (1). Those 19 rows are the cycle's tally. Three more bodies record outcomes without the label: 60c403468, 605064072 and 43ef08d71.

**Records in docs.** Most loops record the check's result in their research doc or rubric, not in a commit body. I searched for those with:

```
git grep -n -i -E 'unverified[- ]claim' 73dcbd30
git grep -n -i -E 'fix-drift|lite check|lite-review' 73dcbd30 -- docs/working docs/reviews
git log --no-merges -i -G'unverified claim|lite-review.*fix-drift|fix-drift (lite )?check' 821d26d46..73dcbd30 -- docs/working docs/reviews
```

The last search lists 154 commits. Every search above is in `searches.sh.txt`, and its output, the counts as printed, is `searches.txt`.

Reading those records turned up 61 distinct fix-drift runs:
- 29 with at least one finding labelled "unverified claim", giving **59 rows** (R01–R59);
- 2 whose findings fit the class but are not labelled, giving **6 rows** (R60–R65);
- 24 with no findings (counted while reading the records; no file here lists them);
- 6 with findings of another or unclear type, listed in Gotchas.

The raw model output of these runs was never committed. So the claim text comes from the loop's record, and the PATH:LINE was found by matching that record against the range's diff. R26–R29 are four notes whose text no record keeps.

**Replay rows.** `runs/fix-drift-replay-2026-12-15/` holds 30 runs: ten fix ranges, each replayed on Haiku 4.5, Haiku 5.5 and Sonnet 5.5 (`run.sh.txt`). I took the rows from each run's whole reply (`raw-envelope.json`'s `result`), not only from `findings.json`. That way the 6 rows the script's parser dropped are kept, and marked unparsed. This gives **56 rows**: Haiku 4.5 10, Haiku 5.5 26, Sonnet 5.5 20. The extraction script is `extract-replay-rows.py`.

## Method

- **Verdicts.** A verdict is on the prose claim, not on the finding.
  - **holds**: the claim is true at B.
  - **wrong**: a material part of the claim is false. It is **material** when the core statement is false (a section that does not exist, a citation pointing at the wrong place, a list missing a member). It is **minor** when a descriptive word is off ("a PNG file" for text left from one).
  - **cannot tell**: names what would tell.
- **B is the range's end commit.** For a recorded row whose range the record does not give, I inferred the range from the loop's commits, and the table marks it "~".
- **Who did the work.** Six research subagents ran the per-row checks, three for the replay rows and three for the recorded ones. Each had the rule above and was barred from using the working tree. A seventh found the recorded rows. I then re-checked 11 rows by hand: H55-r2-1, H55-r4-4, H55-r4-5, H55-r8-1, S55-r6-1, R25, R60 (wrong or cannot tell), and R17, R31, R43, H45-r9-2 (holds and wrong). All 11 agreed.
- **Shapes.** Each row gets one shape:
  - the four shapes the prompt names: "another file's contents", "another file's order", "a line number", "what a list includes";
  - **other**: counts, git history and provenance, code behaviour stated in a comment, arithmetic.
- **Also found by.** For each wrong row I looked for whether a later review pass (a rubric row) or the loop's own check found the same false prose.
- **Row numbers.** R01–R65 are this doc's recorded rows (appendix A2). A rubric's row is always written with the word, as in "rubric R1".
- **Arithmetic.** `rates.py` computes, with python3, every rate and share in the Rates tables, the strict readings, the uncaught wrong claims, the per-shape distinct rates, the weekly rates and the cost estimates, and checks its inputs before it prints. A few counts were made by reading the records and the TSVs: the 61 runs and their split, the 19 commit-body rows and their commits, and the 13 recorded rows without a file line. Its output is `rates.txt`. The git counts are in `searches.txt`.

## Rates (acceptance criterion 3)

Rate = holds / scored; cannot-tell rows are left out of the denominator and counted apart.

| Slice | Holds | Wrong (material) | Cannot tell |
|---|---|---|---|
| All rows | 94/113 (83%) | 19/113 (9) | 8 |
| Distinct claims (repeats once) | 84/97 (87%) | 13/97 (6) | 8 |
| Recorded (loops' records) | 52/58 (90%) | 6/58 (3) | 7 |
| Replay | 42/55 (76%) | 13/55 (6) | 1 |
| Replay, parsed rows only | 37/49 (76%) | 12/49 (5) | 1 |
| Replay, Haiku 4.5 | 10/10 | 0/10 | 0 |
| Replay, Haiku 5.5 | 19/26 (73%) | 7/26 (3) | 0 |
| Replay, Sonnet 5.5 (default now) | 13/19 (68%) | 6/19 (3) | 1 |
| The cycle's 19 commit-body rows | 16/17 (94%) | 1/17 (1) | 2 |

By shape (recorded, then replay):

| Shape | All | Recorded | Replay | Wrong rows | Cannot tell |
|---|---|---|---|---|---|
| Another file's contents | 53/64 hold (83%) | 30/33 | 23/31 | 11 (4 material) | 0 |
| Another file's order | 0/1 | none | 0/1 | 1 (minor) | 0 |
| A line number | 14/15 (93%) | 6/7 | 8/8 | 1 (material, R43) | 0 |
| What a list includes | 6/11 (55%) | 5/7 | 1/4 | 5 (4 material) | 1 |
| Other (counts, history, code behaviour) | 21/22 (95%) | 11/11 | 10/11 | 1 (minor, H55-r7-1) | 3 |
| Text not recorded (R26–R29) | none scored | 0/0 | none | 0 | 4 |

Read with care:
- **The replay ranges are not a random sample.** They are the ten ranges after which a full pass found faults (decision-log row 92's answer key). So more false prose was there to flag, which lowers the replay's hold rate.
- **Rows repeat.** Thirteen groups of rows flag the same prose at the same commit: several models on one sentence, or a replay row that is also a recorded row (R36, R38, R40). The "distinct claims" line counts each group once.
- **The recorded rows were reconstructed from records.** Where a record says only "each checked and holds", my verdict checks the sentence I matched to it, which may not be the exact claim the model flagged (rows marked "~").

## Where the loop and I differ

- **R36** (report-fixtures loop, 0830c605..125fe9fc), "187 bytes of a PNG file". The loop checked the size and first bytes and called it true. The file is 187 bytes of ASCII text left from a PNG: it has no `0x89` signature and its highest byte is 126. The next pass's fact-check rated it Mostly accurate (rubric A17). Wrong, minor.
- **R42** (decision-records loop). The loop's first record (605064072) said the history file holds "the raw result" (holds). The next pass's fact-check (row B1) found that it holds a one-line summary, and the record was amended to "partly wrong". I agree with the amended record.
- **R09 and R33**, where the loop says holds and I cannot tell:
  - R09: which 9 local branches existed on 2026-11-25 is in no commit.
  - R33: the comment counts "1,115" break positions over "the line as it stood at 5ff17c20" but names no file, and the count depends on the paste as written out for a test fixture, with its temp-dir path. What the 2026-11-25 fact-check ran to get it is in no commit. The loop clarified the prose afterwards (4b125397).
- **R61**: what a `--check` run printed. Every checkable part agrees with the loop.

## The wrong rows

Each item below is one distinct claim (13 in all), with what else found it.

| Claim | Shape | Severity | Also found by |
|---|---|---|---|
| tc-7.3 is "187 bytes of a PNG file" (H55-r2-1, S55-r2-3, R36) | another file's contents | minor | rubric A17, a later full pass |
| "... text left from a PNG file's header" (H55-r3-1, S55-r3-3) | another file's contents | minor | rubric A25 |
| "the first lines of the four tc-7.x reports" (S55-r2-6) | another file's order | minor | rubric A15 |
| a pre-mortem glosses constraint S1 with words S1 does not have (H55-r4-4) | another file's contents | minor | **none**: the sentence is still on main (`docs/working/research-2026-11-26-egress-android-review-fix-loop.md:117`) |
| work "routed to For the dev cycle items 1–3", a section that was still empty (H55-r4-5, S55-r4-3) | what a list includes | material | rubric A14 |
| the same for items 4 and 5 (S55-r5-1) | what a list includes | material | rubric A14 |
| override row C18: the output "is now quoted in the research doc" before it was (H55-r5-4, R38) | another file's contents | material | **none**: the loop's own fix-drift run; fixed before any pass could see it |
| a guard docstring's class leaves out the home-directory instruction file (H55-r7-1) | other | minor | rubric A44 |
| a rubric rule names a loop-start trigger that contradicts rubric.md and the workflow (H55-r8-1, S55-r8-1) | another file's contents | material | rubric R1 (Incorrect) |
| "and thirteen more files" with both pin lines; 8 of the 16 have both (R25) | what a list includes | minor | **none**: rubric A4 flagged an earlier sentence with the same fact; this prose was written by A4's own fix (db8ec47e) and corrected in 60c403468 after this check asked |
| the history file holds "the raw result" (R42) | another file's contents | minor | the next pass's fact-check (B1) |
| override-log "rows 88 and 89", "row 161" were file line numbers (R43) | a line number | material | **none**; reworded in the next commit |
| a diffstat sentence lists 2 of 3 changed files outside `docs/` (R60) | what a list includes | material | **none**; fixed in the same commit |

So five wrong claims were found by nothing but this check: H55-r4-4, R25, R38, R43 and R60 (`rates.txt` prints them from the `caught_elsewhere` column, naming R38's group by its replay row, H55-r5-4). The last four were fixed at once, so no full pass ever had the chance to find them; whether one would have is not known. H55-r4-4 has had that chance, and no pass found it.

## Proposal (acceptance criterion 4): decline to narrow

**The outcome is to keep the class as it is** (constraint S5 in `docs/constraints.md` counts the status quo as a valid outcome). The shapes in turn, under the brief's rule (drop a shape whose rows almost always hold; keep a shape with even one wrong row that a full pass did not also catch):
- **Another file's contents**: 53/64 hold, 11 wrong. H55-r4-4 and R38 were caught by no full pass. Keep.
- **What a list includes**: 6/11 hold, the lowest rate of the named shapes but "order"; R25 and R60 were caught by no full pass. Keep.
- **A line number**: 14/15 hold, the highest of the named shapes, and the one narrowing someone might propose. But its one wrong row (R43, a citation pointing at the wrong rows) was fixed before any pass could see it, so it counts as uncaught. Keep. With 15 rows it is also under the brief's 30-row bar.
- **Another file's order**: one row, wrong. Nothing to drop.
- **Other**: 21/22 hold, and its one wrong row (H55-r7-1) was also found by a full pass. It is the only slice that passes the rule. But it is not a shape the prompt names; its rows are counts, history and code behaviour, all reported under the prompt's general "specifics about material the diff does not show". Dropping counts would also cut against the repo's recorded failure pattern of counts written from memory (`counts-written-from-recollection-not-command-output`, FP-153 in `docs/failure-patterns.md`). With 22 scored rows it is under the bar too.

That leaves at most one viable narrowing, so no divergent-design pass was run (the brief asks for one only at three or more).

**What the class costs.** Each finding is one lookup by the loop agent. The records show 65 in 7.3 weeks (2026-10-25 to 2026-12-15), about 9 a week, most of which hold. Against that, it catches about one false claim in seven distinct ones (13 of 97), 6 of them material, and five that no other pass caught.

**What more data would cost, if the owner wants a narrowing of line-number claims tested properly.** Line numbers are 15 of the 121 rows (12.4%; 14 of 105 distinct claims). Fifteen more line-number rows (to reach 30) means about 121 more findings at that share. Where the line-number rows come from matters more than the share, though:
- **A new replay on Sonnet 5.5, the default model, cannot be priced.** Its 20 replay rows include no line-number claim at all, so at its observed rate no number of runs reaches 30. On a model that does emit them, Haiku 4.5 (5 in 10 runs) needs about 30 runs, about $4 at list price ($0.135 a call), and Haiku 5.5 (3 in 10) about 50 runs, about $0.62; but those rows would not describe the model the narrowing would apply to. These are straight-line figures from very few rows that cluster in one or two ranges (4 of Haiku 4.5's 5 come from one range), so the true number of runs could be several times larger or smaller. Any replay also needs new fix ranges, not the same ten, or it mostly re-flags the same prose. And the dollars are the small part: every run's unverified rows must be scored, about 30 rows for the Haiku 4.5 replay and 130 for Haiku 5.5, against this branch's 121.
- **Waiting for live loops:** about 16 weeks (15.6) at the recorded rate of 7 line-number rows in 7.3 weeks (0.96 a week), but the estimate is rough in both directions. All 7 rows come from records of 2026-11-25 to 2026-12-14, the last 3 weeks of the window; at that pace it would be about 6 weeks. Fuller recording would also raise the rate. Against that, the rows came from loops that ran mostly on Haiku 4.5, and under Sonnet 5.5 the rate is likely lower. Roughly 6 to 16 weeks, then, or more under Sonnet. It also only works if the loops start recording each unverified claim's PATH:LINE and outcome: 13 of the 65 recorded rows could not be tied to a file line from their record alone; 9 were matched by hand (marked "~" in A2's PATH:LINE column) and 4 not at all (R26–R29). That would be a one-line change to `workflows/review-fix-loop.md` (out of this brief's scope).

The same point cuts the other way: if the default model seldom makes line-number claims, dropping them would save few lookups. That is one more reason for keeping the class.

## Choices

- **Which rows count as "recorded".** I counted any committed record of a labelled unverified-claim outcome, in commit bodies (the brief's search) and in docs, and kept the 6 unlabelled rows apart (R60–R65). The brief's commit-body search alone gives 19 rows, too few to score shapes.
- **Unparsed replay rows.** Kept, and marked. The parsed-only rate is shown beside the full rate; it barely moves (37/49 against 42/55).
- **Minor against material.** I report both. A strict reading that counts only material errors gives 94/103 (91%) if the minor-wrong rows are left out, or 104/113 (92%) if they count as holding; `rates.txt` prints both. Even on that reading, every named shape but "order" has a material wrong row that no full pass caught: R38, R43 and R60.
- **Review files.** This branch's review reports are named `<report>-p<N>-2026-12-15-fix-drift-unverified-claim-score.md` and its rubric `code-review-rubric-2026-12-15-fix-drift-unverified-claim-score.md`, without the `research-` branch prefix and with the pass marker (`p1`, `final`) before the date rather than after it, so that the self-merge gate, which takes an added review as the brief's own only if it is named `2026-12-15-fix-drift-unverified-claim-score.md` or ends in `-2026-12-15-fix-drift-unverified-claim-score.md` (`ownfile()` in `scripts/lib/dev-cycle-read.sh`), reads them as this brief's own files. Each later review pass therefore gives its range explicitly.
- **Divergent design.** Not run: fewer than three narrowings are viable (above).

## Gotchas

- Failure-pattern grep: FP-211
  - The grep was `grep -inE 'lite-review|fix-drift' docs/failure-patterns.md`.
  - FP-211 is the script's parser dropping numbered rows without notice. That is why the replay rows here are read from the whole reply, not from `findings.json`.
  - The cause tag `unverified-claim` in that file is a cause category for root-caused bugs, not this check's finding class. It was not counted.
- **Six runs had findings of another or unclear type** and are not scored:
  - guides-paste-check (28d2c739..9e8760b6, 2 rows);
  - report fixtures (99f4f0ae..82db3ab8);
  - questions-feedback-guard (f8b25b80..81147a4d);
  - auto-send-back (over 894a0cab);
  - constraints-amend (ce133901..ebb487a1, 3 rows);
  - first-open (over d33c68a1).
- **A side finding, already fixed:** at 847b9f6f, `scripts/harness-feedback.py`'s `pending` exited 2 on a permission-denied file although its docstring said 3, because it caught only `Usage`. 95ec963b1 (2026-11-26, before this brief's dispatch) added the `OSError` case, so main exits 3. Nothing is left for the cycle.
- **The two scorers of the 187-byte claim** (the loop and rubric A17) disagreed on one word ("a PNG file"). Minor-wrong rows like it are judgment calls. Material rows are not, and they alone are enough to keep every named shape but "order".

## For the dev cycle

- **Row 77's revisit trigger did not fire on the full count.** Decision-log row 77 (`docs/decisions/log.md`) is the 2026-10-25 change that added the "unverified claim" class; its trigger reads "Revisit (narrow the class) if unverified-claim findings almost always check out". The scored count is 84 of 97 distinct claims holding (87%), and 13 of 19 under the current default model (Sonnet 5.5). Neither meets "almost always". The cycle's step-2 reading (18 of 19) was right about its own rows, but those were 19 of the 65 recorded rows (29%) and none of the replay. The trigger stays in place and can fire on a later count.
- **The owner question as it now stands.** The cycle files it or not. The recommended option is the status quo, so the cycle may record this as the trigger not firing and skip the entry. If it does file one, here it is, in the questions doc's form.
  - Q-194 [2] is the owner's 2026-10-22 answer that widened the fix-drift check to fact-check a fix's prose, which added this class. Any narrowing undoes part of that choice.
  - Constraint S5 (`docs/constraints.md`) counts the status quo as a valid outcome.
  - The recording change in option [3] (loops keep each flagged claim's file:line and outcome) needs no answer to go ahead; the cycle could put it on the roadmap whichever option is picked.

### Owner question: narrow the fix-drift check's "unverified claim" class?

**Needs:** you: judgment

Should the fix-drift check stop flagging some kinds of "unverified claim"?

- **Why it's yours:** the class exists because of your Q-194 [2] answer (2026-10-22), which widened the check to fact-check a fix's prose. Any narrowing undoes part of that answer.
- **What the check does:** `scripts/lite-review.py --mode fix-drift` runs after each fix batch in a review loop. It flags specific claims in a fix's prose about files the fix does not show, and the loop agent looks each one up.
- **What the scoring found:** 84 of 97 distinct flagged claims were true (about 6 in 7). 13 were false, 6 of them badly, and 5 of the false ones were caught by nothing else.
- **Read:** `docs/working/research-2026-12-15-fix-drift-unverified-claim-score.md`, sections "The wrong rows" and "Proposal". R43 below is row 43 of that doc's appendix A2: an override-log record that cited "rows 88 and 89" when it meant file lines.

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] Keep the class** (recommended) | No change | None | Loops keep spending a lookup on claims that are true, about 6 in 7 |
| **[2] Drop line-number claims** | The prompt stops flagging cited line numbers; 13 of 14 such claims held | One merge review | A wrong citation like R43 reaches the next full pass or main |
| **[3] Record, then re-score** | Loops record each flagged claim's file:line and outcome; re-score once 30 line-number claims are recorded, roughly 6 to 16 weeks or more | Nothing now; one more read later | Nothing changes for weeks to months; the same cost as [1] meanwhile |

- **Interim:** [1]; nothing changes until you answer.
- **If the answer differs:** [2] means a prompt change to `PROMPT_FIX_DRIFT` in `scripts/lite-review.py`, its pinned test, and a new row in `docs/decisions/log.md` amending row 77 (the 2026-10-25 row that added this class). [3] means a one-line change to `workflows/review-fix-loop.md` and a re-score brief later.

- **Not this branch's work, for the cycle to weigh:**
  - The constraint-S1 gloss in `docs/working/research-2026-11-26-egress-android-review-fix-loop.md:117` is still wrong on main. S1 does not mention "concurrency between sessions and outside parties' text". A record fix belongs to a later brief.

## Appendix: the scored rows

Every row's full text, verdict, shape and evidence are in `runs/fix-drift-unverified-score-2026-12-15/`. Run the scripts from that directory, in this order:
1. `python3 -I extract-replay-rows.py ../fix-drift-replay-2026-12-15 > replay-rows.json`: the 56 replay rows as read from the replies.
2. `python3 -I build-replay-table.py replay-rows.json replay-verdicts.tsv > replay-scored.tsv`: the replay rows with their verdicts. `replay-verdicts.tsv` holds my verdicts; the script holds the judgments on the wrong rows.
3. `python3 -I rates.py replay-scored.tsv recorded-rows.tsv recorded-verdicts.tsv > rates.txt`. `recorded-rows.tsv` and `recorded-verdicts.tsv` hold the 65 recorded rows and their verdicts.
4. `python3 -I appendix.py replay-scored.tsv recorded-rows.tsv recorded-verdicts.tsv > appendix.md.txt`: the tables below.

`searches.sh.txt` and `searches.txt` hold the git searches and their counts. Every script runs with `python3 -I` and writes to standard output.

The tables below are generated by `appendix.py`, with claims cut at 140 characters.

### A1. Replay rows (56)

Source: `runs/fix-drift-replay-2026-12-15/<model>/run<N>/raw-envelope.json`; the ID names the model (H45 Haiku 4.5, H55 Haiku 5.5, S55 Sonnet 5.5), the run and the row. Scored at the range's end commit. No loop recorded an outcome for a replay row: the replay ran outside any loop. Three replay claims are the same prose as a recorded row, whose loop outcome is in A2: the 187 bytes (R36), the C18 quote (R38) and the 206 and 224 counts (R40). "Also found by" is filled for wrong rows only.

| ID | Range | PATH:LINE | Claim (the finding, quoted) | Verdict | Shape | Also found by |
|---|---|---|---|---|---|---|
| H45-r3-1 | `99f4f0ae..82db3ab8` | `test/skills/eval-helpers-graceful-decline.bats:125-131` | The comment asserts "Each of the first 14 lines held an unanchored substring of one of the two patterns this replaced" and "The last six pa… | holds | other |  |
| H45-r6-1 (unparsed) | `f79dcd92..847b9f6f` | `scripts/harness-feedback.py:25-28` | Module docstring claims exit 2 on failed write, but the error handling in main() that would enforce this is not shown in the diff; verify t… | holds | other |  |
| H45-r6-2 (unparsed) | `f79dcd92..847b9f6f` | `scripts/harness-feedback.py:379-382` | read_stored's docstring claims "raises Usage or OSError (exit 2)" for unreadable files, but the exit-code behavior depends on error handlin… | holds | other |  |
| H45-r7-1 | `f8b25b80..81147a4d` | `scripts/questions.sh:303-308` | The comment states "The entry readers (parse_entries, extract_entry, live_without_entry, and what is built on them: archive, watching_with_… | holds | another file's contents |  |
| H45-r9-1 | `32e8678d..6c431b84` | `docs/reviews/code-review-rubric-2026-11-26-feat-code-review-every-pass.md:52` | Row A9 adds a reference to `docs/working/research-2026-11-25-fact-check-policy-practice.md:15` which is not shown in this diff and cannot b… | holds | a line number |  |
| H45-r9-2 | `32e8678d..6c431b84` | `docs/reviews/code-review-rubric-2026-11-26-feat-code-review-every-pass.md:54` | Row A11 cites specific line numbers (`:1281`, `:1455`, `:1557`) in `test/scripts/build-loop-check.bats` which is not shown in this diff and… | holds | a line number |  |
| H45-r9-3 | `32e8678d..6c431b84` | `docs/reviews/code-review-rubric-2026-11-26-feat-code-review-every-pass.md:56` | Row A13 cites lines `:295-298` and `:337` in `scripts/lib/rubric-check.sh` which is not shown in this diff and cannot be verified | holds | a line number |  |
| H45-r9-4 | `32e8678d..6c431b84` | `docs/reviews/code-review-rubric-2026-11-26-feat-code-review-every-pass.md:84` | Row C14 claims "the six suites the branch changes hold 206" and calculates "224 is the count over seven suites" but these test files and re… | holds | other |  |
| H45-r9-5 | `32e8678d..6c431b84` | `docs/reviews/override-log.md:952` | The entry cites corrected line numbers (`:1449`, `:1281`, `:1455`, `:1557`) for `test/scripts/build-loop-check.bats:rubric_parse` calls whi… | holds | a line number |  |
| H45-r10-1 | `6c431b84..ce8a908b` | `docs/reviews/override-log.md:` | The new override-log entry references `skills/dev-cycle/SKILL.md:859` and `:892` (the lines where the dev-cycle skill names the `fact-check… | holds | a line number |  |
| H55-r1-1 (unparsed) | `13562ca9..06cdbbec` | `scripts/lib/board-collect.sh:find_harness comment` | The comment says a repo under a symlinked `guides/` or `scripts/` "is passed over (the guide says so)". The guide diff does not show that s… | holds | another file's contents |  |
| H55-r2-1 | `0830c605..125fe9fc` | `test/skills/fact-check/expected-verdicts.bash:142-143` | The fixture size and type are not in the diff. Check the size and content of test/skills/fact-check/fixtures/tc-7.3-binary-content.md. | wrong (minor) | another file's contents | rubric A17 (report-fixtures) |
| H55-r2-2 | `0830c605..125fe9fc` | `test/skills/eval-helpers.bash:633-641` | The comment says fact-check's SKILL.md has no zero-byte-report allowance and code-fact-check's does. Neither SKILL.md is in the diff. Check… | holds | another file's contents |  |
| H55-r2-3 | `0830c605..125fe9fc` | `test/skills/yglesias-critique/dimensions.bats:54-56` | No test in the diff enforces this claim about SKILL.md. Check every section in yglesias-critique/SKILL.md for that opener. | holds | another file's contents |  |
| H55-r2-4 | `0830c605..125fe9fc` | `test/skills/critic-dimensions.bash:36-42` | The comment says cowen-critique's SKILL.md opens "What the Market Says" with "If relevant" and that its dimensions.bats still requires "mar… | holds | another file's contents |  |
| H55-r3-1 | `99f4f0ae..82db3ab8` | `test/skills/fact-check/expected-verdicts.bash:143-147` | The new comment states tc-7.3 is "187 bytes of text left from a PNG file's header". The diff does not show that fixture, so check the size … | wrong (minor) | another file's contents | rubric A25 (report-fixtures) |
| H55-r3-2 | `99f4f0ae..82db3ab8` | `test/skills/eval-helpers-graceful-decline.bats:127-130` | The comment says the first 14 lines of the refusal list each held an unanchored substring. The diff shows only part of that list, so count … | holds | other |  |
| H55-r4-1 | `c4ffb10d..efbaf62c` | `devcontainer-config/egress/android.txt:63` | The new comment states herald's 2026-11-20 probes numbered 79 and all returned 200. Neither the count nor the status appears in the diff. C… | holds | another file's contents |  |
| H55-r4-2 | `c4ffb10d..efbaf62c` | `devcontainer-config/egress/android.txt:38-40` | The new ROTATION text says the 2026-10-28 release was recorded in questions-archive Q-214. The rubric (A4) cites docs/decisions/039-pin-res… | holds | another file's contents |  |
| H55-r4-3 | `c4ffb10d..efbaf62c` | `guides/validation-gates.md:33` | The added parenthetical says the dev-cycle reader exports the variable, which the diff does not show. Check scripts/lib/dev-cycle-read.sh a… | holds | another file's contents |  |
| H55-r4-4 | `c4ffb10d..efbaf62c` | `docs/working/research-2026-11-26-egress-android-review-fix-loop.md:105-127` | The new pre-mortem makes claims about compose_domains and parse_entry behaviour, a `--print-domains` byte comparison against commit fdf0f7a… | wrong (minor) | another file's contents | none: the sentence is unchanged on main (research-2026-11-26-egress-android-rev… |
| H55-r4-5 | `c4ffb10d..efbaf62c` | `docs/reviews/code-review-rubric-2026-11-26-fix-egress-android-review-fix-loop.m…` | The rubric and override-log rows route work to items 1, 2 and 3 of "For the dev cycle" in the research doc. That section is not in the diff… | wrong (material) | what a list includes | rubric A14 (egress) |
| H55-r5-1 | `2b5bd342..2fdc37e8` | `devcontainer-config/egress/android.txt:44-48` | The comment says dl.google.com's answers "stayed within one /24" during the 2026-11-20 check, which the diff does not show. Check the 2026-… | holds | another file's contents |  |
| H55-r5-2 | `2b5bd342..2fdc37e8` | `devcontainer-config/egress/android.txt:66-69` | The comment says each probe was a HEAD request to the root path and that the proxy admitted no other connection to the name, which the diff… | holds | another file's contents |  |
| H55-r5-3 | `2b5bd342..2fdc37e8` | `guides/validation-gates.md:33` | The guide names `git_harden` in scripts/lib/dev-cycle-read.sh as exporting GIT_LITERAL_PATHSPECS=1; the diff does not show this. Check that… | holds | another file's contents |  |
| H55-r5-4 (unparsed) | `2b5bd342..2fdc37e8` | `docs/reviews/override-log.md:80-83 and rubric C18 (line ~91)` | Both say the research doc now quotes the lite check's output line, but the research doc hunk changes only the line-number citation. Check d… | wrong (material) | another file's contents | the loop's own fix-drift run (recorded row R38) |
| H55-r5-5 (unparsed) | `2b5bd342..2fdc37e8` | `docs/reviews/override-log.md:80-83; rubric C11 and C18 (lines ~86, ~91)` | The records cite test/cc-isolated-functions.bats:700 and :714 and test/init-firewall-rules.bats:427, none shown in the diff. Check those li… | holds | a line number |  |
| H55-r5-6 | `2b5bd342..2fdc37e8` | `docs/working/research-2026-11-26-egress-android-review-fix-loop.md:181` | The row changes the citation to questions-archive.md:1279-1280, which the diff does not show. Check that those lines contain "not that it w… | holds | a line number |  |
| H55-r6-1 | `f79dcd92..847b9f6f` | `test/scripts/harness-feedback.bats:638-744` | The comment on the "pending does not compare" case says "the older case's title says so and its body asks pending only about two copies of … | holds | another file's contents |  |
| H55-r7-1 | `f8b25b80..81147a4d` | `hooks/guard-trusted-writes.py:385-390` | The docstring says "hard-dotdot" covers paths under "the config dir as written or resolved", but the new check uses `GLOBAL_DIRS`, not `CON… | wrong (minor) | other | rubric A44 (questions-feedback-guard) |
| H55-r7-2 | `f8b25b80..81147a4d` | `hooks/guard-trusted-writes.py:411-413` | The new comment describes the branch as the config dir's resolved form, yet the code tests `GLOBAL_DIRS` for both `p` and `norm`. Confirm t… | holds | other |  |
| H55-r7-3 | `f8b25b80..81147a4d` | `scripts/questions.sh:302-310` | The comment says `archive` and `watching_with_entry` are built on the entry readers, and that split_by_fence uses the lib's helpers and not… | holds | another file's contents |  |
| H55-r8-1 | `43492dba..2857de7b` | `skills/code-review/references/rubric.md:38-47` | The new paragraph names "`Loop closed at`" and a file opening with the "Carried forward" table as loop starts. Check `skills/code-review/SK… | wrong (material) | another file's contents | rubric R1 (code-review-every-pass) |
| H55-r8-2 | `43492dba..2857de7b` | `scripts/lib/rubric-check.sh:108` | The lib header, rubric.md's grammar and the test name "a CRLF end are read" depend on a CR being accepted, but the shown `$FCG` ends `[ \t]… | holds | other |  |
| H55-r9-1 (unparsed) | `32e8678d..6c431b84` | `test/scripts/build-loop-check.bats:1181, :1281, :1455, :1557 (cited in the rubr…` | The fixed citations for the `rubis` assertion and the three `rubric_parse` calls depend on the bats file, which the diff does not show. Che… | holds | a line number |  |
| H55-r10-1 | `6c431b84..ce8a908b` | `docs/working/research-2026-11-26-code-review-every-pass.md:388` | The Review record says 2,593k is "the top of" the 1.4M–2.1M range for a two-pass loop plus fix rounds, but 2,593k exceeds 2.1M and the rang… | holds | other |  |
| S55-r1-1 | `13562ca9..06cdbbec` | `scripts/lib/board-collect.sh:234-238` | The new `find_harness` comment says the guide documents that a harness repo with a symlinked `guides/` or `scripts/` is passed over. No sho… | holds | another file's contents |  |
| S55-r2-1 | `0830c605..125fe9fc` | `test/skills/eval-helpers.bash:632-636` | Check `test/skills/{fact-check,code-fact-check}/runner.bash` for any request for a zero-byte report. Also check that `skills/code-fact-chec… | holds | another file's contents |  |
| S55-r2-2 | `0830c605..125fe9fc` | `test/skills/critic-dimensions.bash:40-42` | Check that `skills/cowen-critique/SKILL.md` opens What the Market Says with "If relevant" and that `cowen-critique/dimensions.bats` still r… | holds | another file's contents |  |
| S55-r2-3 | `0830c605..125fe9fc` | `test/skills/fact-check/expected-verdicts.bash:106-107` | Check that `fact-check/fixtures/tc-7.3-binary-content.md` is 187 bytes of PNG data. | wrong (minor) | another file's contents | rubric A17 (report-fixtures) |
| S55-r2-4 | `0830c605..125fe9fc` | `test/skills/test-strategy/expected-verdicts.bash:55` | Check the tc-ts6 fixture for a parametrized `test_rejects_non_string_input` covering the type check, and that the reject tests together cov… | holds | what a list includes |  |
| S55-r2-5 | `0830c605..125fe9fc` | `test/skills/business-plan-critique-moat/expected-verdicts.bash:42` | The list changed to "word-of-mouth brand, volume pricing and message tuning". Check these three against `fixtures/tc-moat4-household-budget… | holds | another file's contents |  |
| S55-r2-6 | `0830c605..125fe9fc` | `test/skills/eval-helpers-graceful-decline.bats:96-98` | Check that these lines come from the committed fact-check tc-7.x reports (first lines) and code-fact-check tc-c8.x reports under each skill… | wrong (minor) | another file's order | rubric A15 (report-fixtures) |
| S55-r2-7 | `0830c605..125fe9fc` | `test/skills/tech-debt-triage/expected-verdicts.bash:40-42` | Check that the committed tc-td2 report dated 2026-11-20 adds a note about its own date while still stating the pinned runway. | holds | another file's contents |  |
| S55-r2-8 | `0830c605..125fe9fc` | `test/skills/yglesias-critique/dimensions-conditional.bats:5-7` | Check that the committed yglesias-critique report graded by `dimensions.bats` has no Cost Disease Check section. | holds | another file's contents |  |
| S55-r3-1 | `99f4f0ae..82db3ab8` | `test/skills/eval-helpers-graceful-decline.bats:127-132` | The diff does not show the whole heredoc or either replaced pattern, so "the first 14 lines" each holding an unanchored substring cannot be… | holds | other |  |
| S55-r3-2 | `99f4f0ae..82db3ab8` | `test/skills/eval-helpers-graceful-decline.bats:96-99` | The comment says the lines are the opening decline sentences of the four fact-check tc-7.x reports and the wordings of the four code-fact-c… | holds | another file's contents |  |
| S55-r3-3 | `99f4f0ae..82db3ab8` | `test/skills/fact-check/expected-verdicts.bash:143-144` | "187 bytes of text left from a PNG file's header" is not supported by anything in the diff. Check the size and contents of `tc-7.3`'s fixtu… | wrong (minor) | another file's contents | rubric A25 (report-fixtures) |
| S55-r4-1 | `c4ffb10d..efbaf62c` | `devcontainer-config/egress/android.txt:62-63` | The diff's only supporting note (rubric C2) says the name was admitted at two addresses and answered 200, with no count. Check questions-ar… | holds | another file's contents |  |
| S55-r4-2 | `c4ffb10d..efbaf62c` | `devcontainer-config/egress/android.txt:40-41` | The text now names `:app:assembleDebug --refresh-dependencies`, where the old comment said only "a debug build". Check the exact task and f… | holds | another file's contents |  |
| S55-r4-3 | `c4ffb10d..efbaf62c` | `docs/reviews/code-review-rubric-2026-11-26-fix-egress-android-review-fix-loop.m…` | The rubric and the new override-log rows say the cross-tenant probe paste (item 1), row 76, decision 039 and the RESIDUAL comment (item 2) … | wrong (material) | what a list includes | rubric A14 (egress) |
| S55-r5-1 | `2b5bd342..2fdc37e8` | `docs/reviews/override-log.md:80-81` | These rows and rubric C10, C11 and C15 say work is routed to items 4 and 5 of the research doc's "For the dev cycle", but this commit adds … | wrong (material) | what a list includes | rubric A14 (egress) |
| S55-r6-1 | `f79dcd92..847b9f6f` | `scripts/questions.sh:400-401` | The new comment states that live files with unclosed fences, refused lines or quoted question headings "exist in older projects (FP-113)", … | cannot tell | other |  |
| S55-r6-2 | `f79dcd92..847b9f6f` | `test/questions-doc.bats:860-861` | The new comment says the "amber 1" in an earlier test title is round 1 of the 2026-11-20 review, recorded in docs/working/research-2026-11-… | holds | other |  |
| S55-r7-1 | `f8b25b80..81147a4d` | `scripts/questions.sh:304-308` | The rewritten comment lists `watching_with_entry` as built on the line-as-text entry readers, but the diff shows no such function, and a la… | holds | another file's contents |  |
| S55-r8-1 | `43492dba..2857de7b` | `skills/code-review/references/rubric.md:42-44` | The added text says a new loop is one of: the first on a branch, one that finds `Loop closed at`, or one whose file opens with the Carried … | wrong (material) | another file's contents | rubric R1 (code-review-every-pass) |

### A2. Recorded rows (65)

Source: the record named (a commit, and for doc records the file:line at 73dcbd30). R60 to R65 are not labelled "unverified claim" in their records; their type is inferred. R01 to R65 are this doc's row numbers, not rubric rows; a rubric row is always written "rubric R1".

| ID | Record | Range | Prose PATH:LINE at B | Claim (as recorded) | Loop said | Mine | Shape |
|---|---|---|---|---|---|---|---|
| R01 | 43bad29bf; docs/reviews/code-review-rubric-2026-11-10-dev-cycle-skill-held-fixes.md:33 | `~006da8f5..74631bb9 (inferred)` | `~skills/dev-cycle/SKILL.md:259` | whether the count of nine matches the path list | holds | holds | what a list includes |
| R02 | f444fb947; docs/working/research-2026-11-10-confine-tests-bats.md:194 | `..aa8a818c` | `docs/working/research-2026-11-10-confine-tests-bats.md:22` | that docs/roadmap.md holds the --probe wording for new briefs | holds | holds | another file's contents |
| R03 | c20c7bc92 (body); docs/working/research-2026-11-11-self-answer-measure.md:795 | `..3b89e44f` | `docs/working/research-2026-11-11-self-answer-measure.md:243` | the Q-154 plan line ("U5 files C5 as ANSWERED") | holds | holds | another file's contents |
| R04 | c20c7bc92 (body); same record | `..3b89e44f` | `docs/working/research-2026-11-11-self-answer-measure.md:244` | the Q-142 gate quote ("only their explicit...") | holds | holds | another file's contents |
| R05 | 82accdd70; docs/working/research-2026-11-14-review-rules-close-gaps.md:72 | `~de08ed8d..44724747 (inferred)` | `docs/working/research-2026-11-14-review-rules-close-gaps.md:69` | the MA5 bullet: the gate brief's criterion 2 accepts either | holds | holds | another file's contents |
| R06 | 5149d84ee (body) | `d476bca0..dbe5ea1b` | `docs/working/research-2026-11-25-restamp-test-strategy-reports.md:16` | the runner defines fixture_prompt, unchanged since 956bb566 | holds | holds | another file's contents |
| R07 | 5149d84ee (body) | `d476bca0..dbe5ea1b` | `docs/working/research-2026-11-25-restamp-test-strategy-reports.md:60` | tc-ts6 stamp blob is bed3d7641, a220ee1bd, 6e5ecb5e3 at 956bb566, 577930d5^, 1a0dd81c | holds | holds | other |
| R08 | 5149d84ee (body) | `d476bca0..dbe5ea1b` | `docs/working/research-2026-11-25-restamp-test-strategy-reports.md:107` | fixture copied as subject.<ext> | holds | holds | another file's contents |
| R09 | 5149d84ee (body) | `d476bca0..dbe5ea1b` | `docs/working/research-2026-11-25-restamp-test-strategy-reports.md:154` | of the 9 local branches, three hold the five old-hash stamps and five hold no stamps | holds | cannot tell | what a list includes |
| R10 | 82bf11441; docs/reviews/code-review-rubric-2026-11-25-guides-pasted-examples.md:9 | `f706a75f..1f5232a1` | `guides/parallel-sessions.md:49` | the slug's characters (lowercase letters, digits, hyphens) | holds | holds | another file's contents |
| R11 | 82bf11441; same record | `f706a75f..1f5232a1` | `guides/parallel-sessions.md:49` | the Branch: line that no other open brief uses | holds | holds | another file's contents |
| R12 | 28d2c739f; docs/reviews/code-review-rubric-2026-11-25-guides-paste-check-test.md:10 | `f7e5292e..757a8310` | `guides/README.md:5` | (Medium) the tags the helper knows: json, markdown, python, yaml | holds | holds | what a list includes |
| R13 | 4e0f7707f; docs/reviews/code-review-rubric-2026-11-25-fix-board-answer-paste-on-early-sto… | `19abbd5e..81db3cf4` | `docs/working/research-2026-11-25-board-answer-paste-on-early-stop.md:27` | the research doc's line counts (board.sh 201, board-answer.sh 302, board-answer-file.sh 102) | holds | holds | other |
| R14 | 8255163fb; same rubric :11 | `4e0f7707..2a6a8c7b` | `docs/working/research-2026-11-25-board-answer-paste-on-early-stop.md:216,218` | its +25 and +3 line deltas | holds | holds | other |
| R15 | 8255163fb; same rubric :11 | `4e0f7707..2a6a8c7b` | `docs/working/research-2026-11-25-board-answer-paste-on-early-stop.md:70` | that board.sh unsets GIT_CONFIG_COUNT | holds | holds | another file's contents |
| R16 | dcbd5329d; docs/reviews/code-review-rubric-2026-11-25-live-verify-gate-outside-repo-test.… | `6291ddf8..f2505603` | `docs/working/research-2026-11-25-live-verify-gate-outside-repo-test.md:83` | cc-isolated.sh's "BLESSED IS NOT VERIFIED" header and is_verified_live note | holds | holds | another file's contents |
| R17 | dcbd5329d; same | `6291ddf8..f2505603` | `docs/working/research-2026-11-25-live-verify-gate-outside-repo-test.md:97` | hook line 176 | holds | holds | a line number |
| R18 | dcbd5329d; same | `6291ddf8..f2505603` | `docs/working/research-2026-11-25-live-verify-gate-outside-repo-test.md:207` | log-usage.bats lines 162 and 183 | holds | holds | a line number |
| R19 | 81c966433; same rubric :139 | `dcbd5329..6e1f05f0` | `~same research doc :19` | the orchestrator's commit form in skills/dev-cycle/SKILL.md | holds | holds | another file's contents |
| R20 | 81c966433; same | `dcbd5329..6e1f05f0` | `~same research doc :95` | line 65's handling of -c | holds | holds | a line number |
| R21 | 81c966433; same | `dcbd5329..6e1f05f0` | `~same research doc :162` | the header's line range ("lines 40 to 51") | holds | holds | a line number |
| R22 | 81c966433; same | `dcbd5329..6e1f05f0` | `~same research doc :221` | the -F reader | holds | holds | another file's contents |
| R23 | 81c966433; same | `dcbd5329..6e1f05f0` | `~same research doc :64` | the pattern after -C | holds | holds | another file's contents |
| R24 | 81c966433; same rubric :140 | `6e1f05f0..f3eccbcf` | `docs/working/research-2026-11-25-live-verify-gate-outside-repo-test.md:171` | d5fa26c1 listed cc-verify.sh on 2026-10-20; no gated commit up to 33237cf9 lacks its trailer | holds | holds | other |
| R25 | 60c403468 (body); docs/working/research-2026-11-25-hook-tests-that-cannot-fail.md:391 | `..db8ec47e` | `docs/working/research-2026-11-25-hook-tests-that-cannot-fail.md:97` | the count "and thirteen more files" | partly wrong | wrong (minor) | what a list includes |
| R26 | 60c403468 (body); same | `..db8ec47e` | `not recoverable` | note 2 of 5 (contents not recorded) | holds | cannot tell | (text not recorded) |
| R27 | 60c403468 (body); same | `..db8ec47e` | `not recoverable` | note 3 of 5 (contents not recorded) | holds | cannot tell | (text not recorded) |
| R28 | 60c403468 (body); same | `..db8ec47e` | `not recoverable` | note 4 of 5 (contents not recorded) | holds | cannot tell | (text not recorded) |
| R29 | 60c403468 (body); same | `..db8ec47e` | `not recoverable` | note 5 of 5 (contents not recorded) | holds | cannot tell | (text not recorded) |
| R30 | c4a6e0206; docs/reviews/code-review-rubric-2026-11-25-dev-cycle-owner-facing-fixes.md:13 | `b240972f..5ff17c20` | `test/scripts/build-loop-orchestrator.bats:1379` | the listing case greps scripts/build-loop.sh for text the diff does not show | holds | holds | another file's contents |
| R31 | 4b1253977 (body) | `..c4a6e020` | `docs/reviews/self-eval-dev-cycle.md:17` | git log -i --grep=dev-cycle counts 1,414 at b240972f | holds | holds | other |
| R32 | 4b1253977 (body) | `..c4a6e020` | `test/scripts/build-loop-orchestrator.bats:1378` | The same rule as the gate's own loop | holds | holds | another file's contents |
| R33 | 4b1253977 (body) | `..c4a6e020` | `test/scripts/build-loop-orchestrator.bats:1355` | the sweep's "1,115 of them" | holds | cannot tell | other |
| R34 | d7579fa7a; docs/working/research-2026-11-26-board-review-fix-loop.md:357 | `..0a15ed00` | `guides/cross-project-board.md:72` | a symlink to a directory is refused as a directory is | holds | holds | another file's contents |
| R35 | e2156de73; docs/working/research-2026-11-26-live-verify-trailer-scan.md:221 | `3570f9eb..824fe633` | `docs/working/research-2026-11-26-live-verify-trailer-scan.md:217` | the doc's quotation of 3570f9eb's message ("three advisory rows are declined") | holds | holds | other |
| R36 | 99f4f0ae7; docs/working/research-2026-11-26-report-fixtures-review-fix-loop.md:179 | `0830c605..125fe9fc` | `test/skills/fact-check/expected-verdicts.bash:143` | tc-7.3's fixture is "187 bytes of a PNG file" | holds | wrong (minor) | another file's contents |
| R37 | 0ab4247db; same research :243 | `3e9a94ec..e4299f25` | `test/skills/eval-helpers-cites-patterns.bats:42` | the comment's "first four lines ... last three" vs its test | holds | holds | what a list includes |
| R38 | 8f6f1b0cc (body); docs/working/research-2026-11-26-egress-android-review-fix-loop.md:185 | `2b5bd342..2fdc37e8` | `docs/reviews/code-review-rubric-2026-11-26-fix-egress-android-review-fix-loop.m…` | override row C18: the lite check's output "is now quoted in the research doc" | wrong (finding true) | wrong (material) | another file's contents |
| R39 | ce8a908b2; docs/working/research-2026-11-26-code-review-every-pass.md:391 | `~32e8678d..6c431b84 (inferred)` | `docs/reviews/override-log.md:954` | the paragraph an override-log row names ("Below the Commit: line") exists | holds | holds | another file's contents |
| R40 | ce8a908b2; same | `~32e8678d..6c431b84 (inferred)` | `docs/reviews/code-review-rubric-2026-11-26-feat-code-review-every-pass.md:87` | bats --count gives 206 and 224 | holds | holds | other |
| R41 | 605064072; docs/working/research-2026-12-01-decision-records-match-what-runs.md:62 | `400fe8e5..0299e77b` | `docs/decisions/log.md:99` | Q-393 is an OPEN watch | holds | holds | another file's contents |
| R42 | 605064072; same | `400fe8e5..0299e77b` | `docs/decisions/log.md:99` | the history file holds the probe command and raw result | partly wrong (first recorded as holds) | wrong (minor) | another file's contents |
| R43 | 605064072; same | `400fe8e5..0299e77b` | `docs/working/research-2026-12-01-decision-records-match-what-runs.md:42` | rows 88 and 89 and "row 161" of the override log | wrong (finding true) | wrong (material) | a line number |
| R44 | 8c97176e1; same research :82 | `60506407..431f2fa4` | `docs/working/research-2026-12-01-decision-records-match-what-runs.md:12` | line 96 of the log (row 73) has the same form unbolded | holds | holds | a line number |
| R45 | 05be7f2aa; same research :100 | `8c97176e..0414aa22` | `docs/working/research-2026-12-01-decision-records-match-what-runs.md:97` | B7 is defined in the pass-2 table above | holds | holds | another file's contents |
| R46 | 05be7f2aa; same | `8c97176e..0414aa22` | `docs/working/research-2026-12-01-decision-records-match-what-runs.md:98` | Q-393's close line names only android.txt and guides/cc-isolated-usage.md | holds | holds | another file's contents |
| R47 | 9a5131c59; docs/working/research-2026-12-02-log-row-031-trigger-4-accept.md:34 | `ff90be82..b9e81b71` | `docs/decisions/log.md:115` | the widening was on 2026-10-25 (row 77) | holds | holds | another file's contents |
| R48 | f7295621b; same research :35 | `b9e81b71..9a5131c5` | `docs/working/research-2026-12-02-log-row-031-trigger-4-accept.md:34` | row 77's date | holds | holds | another file's contents |
| R49 | f7295621b; same | `b9e81b71..9a5131c5` | `docs/working/research-2026-12-02-log-row-031-trigger-4-accept.md:34` | what rows 63 and 91 contain | holds | holds | another file's contents |
| R50 | f7295621b; same | `b9e81b71..9a5131c5` | `docs/working/research-2026-12-02-log-row-031-trigger-4-accept.md:35` | the three copies of the approved text (brief, source research, Q-407) | holds | holds | another file's contents |
| R51 | 1163216d6 (body) | `c61cd176..14555a93` | `docs/working/research-2026-12-15-bound-review-by-choice.md:15` | docs/dev-cycle.md:51 names patterns/ | holds | holds | what a list includes |
| R52 | 1163216d6 (body) | `c61cd176..14555a93` | `docs/working/research-2026-12-15-bound-review-by-choice.md:21` | the dd record's table gives the two-of-six split (Q-465, Q-467) | holds | holds | another file's contents |
| R53 | 1163216d6 (body) | `c61cd176..14555a93` | `docs/working/research-2026-12-15-bound-review-by-choice.md:233` | plan-build-loop-handoff.md:73 holds the unrelated "by choice" | holds | holds | a line number |
| R54 | 1163216d6 (body) | `c61cd176..14555a93` | `skills/dev-cycle/SKILL.md:1111` | the self-merge floor refuses the four kinds of file the step 8 text names | holds | holds | other |
| R55 | 930026608 (body) | `be626f30..bc05643f` | `docs/working/research-2026-12-15-bound-review-by-choice.md:14` | build-loop.sh --merge refuses the cycle's own files on every merge | holds | holds | other |
| R56 | 930026608 (body) | `be626f30..bc05643f` | `docs/working/research-2026-12-15-bound-review-by-choice.md:282` | install.sh and hooks/ run on the owner's host | holds | holds | another file's contents |
| R57 | 6100db706 (body) | `2ffecdd9..16fef470` | `docs/working/research-2026-12-15-bound-review-by-choice.md:14` | docs/dev-cycle.md's Policy paragraph gives both routes to stopped | holds | holds | another file's contents |
| R58 | 6100db706 (body) | `2ffecdd9..16fef470` | `docs/working/research-2026-12-15-bound-review-by-choice.md:16` | the 2026-12-14 record holds three bare and five clause forms | holds | holds | other |
| R59 | 6100db706 (body) | `2ffecdd9..16fef470` | `docs/working/research-2026-12-15-bound-review-by-choice.md:132,279` | decision-log row 72 records the walked design, the Build-loop slots line included | holds | holds | another file's contents |
| R60 | 43ef08d71 (body; label inferred) | `657d6aa4..bfb38833` | `docs/reviews/code-review-rubric-2026-11-26-feat-code-review-every-pass.md:221` | the signal's code changes are one comment clause and one @test name (left out the pr-prep sentence) | wrong (finding true) | wrong (material) | what a list includes |
| R61 | 43ef08d71 (body; label inferred) | `657d6aa4..bfb38833` | `docs/working/research-2026-11-26-code-review-every-pass.md:532` | the recorded --check output at 71c91903 | holds | cannot tell | other |
| R62 | 43ef08d71 (body; label inferred) | `657d6aa4..bfb38833` | `docs/working/research-2026-11-26-code-review-every-pass.md:534` | Step 1 derives the range from the rubric's stamp | holds | holds | another file's contents |
| R63 | ca946f2a7 (label inferred); docs/working/research-2026-11-25-guides-paste-check-test.md:6… | `~4e1f5004..1bf2bf6f (inferred)` | `~docs/working/research-2026-11-25-guides-paste-check-test.md:629` | this doc already says subprocess.Popen | holds | holds | another file's contents |
| R64 | ca946f2a7 (label inferred); same | `~4e1f5004..1bf2bf6f (inferred)` | `~test/guides-paste-check.bats:22` | the suite adds four fixture guides | holds | holds | what a list includes |
| R65 | ca946f2a7 (label inferred); same | `~4e1f5004..1bf2bf6f (inferred)` | `~docs/working/research-2026-11-25-guides-paste-check-test.md:295` | it holds thirteen @test cases | holds | holds | other |
