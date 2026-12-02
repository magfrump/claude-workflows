# Research: sorting loop 2's check_answer follow-ups into units

Brief: `docs/working/briefs/2026-12-02-check-answer-follow-ups.md` (research only: no change to `scripts/`, `skills/` or tests).
Branch: research/check-answer-follow-ups, dispatched at 4ede9fb3.
Failure-pattern grep: FP-197, FP-198, FP-199, FP-201 (the board's answer-file and per-repo read patterns; they bind unit B below); none for check_answer itself beyond the loop's own list (FP-009, FP-129, FP-175, FP-182).

## Sources and baseline

Read at 4ede9fb3: section 7 and "For the dev cycle" of `docs/working/research-2026-12-02-cycle-readers-answers-review-fix-loop.md`; its rubric `docs/reviews/code-review-rubric-2026-12-02-cycle-readers-answers-review-fix-loop.md` (rows B6, C1, C5, C7-C9, C15, D1, D4, D8, D9, E3, G1, G4, G5); `scripts/lib/dev-cycle-read.sh` (`isanswers` 239, `realday` 246, `main_entry` 388-405, `ANSWERS_FILE_AWK` 1236-1251, `answers_index` 1252-1311, `check_answer` 1312-1428); `scripts/build-loop.sh` (`approval` 1839-1863, `log_class` 2407-2445); `scripts/board.sh` and its libs `scripts/lib/board-collect.sh` (199-205) and `scripts/lib/board-answer.sh` (233-239, 276-278); `scripts/lib/rubric-check.sh` (323-333); `docs/constraints.md`.

The measurements ran on main 8727da33 (main moved during the run: two cycle chore commits, no change under `scripts/`, `docs/human-author/` or `docs/working/questions.md` since 4ede9fb3, checked with `git diff --stat`). Every unit below touches gate code: `GATE_CODE` (`dev-cycle-read.sh:1058`) matches `scripts/build-loop.sh` and all of `scripts/lib/`, the board's libs included. So every unit is on the self-merge floor and needs policy **review**.

Probe data (scratch, not committed): 381 question entries on main; `--check-answer` over all of them prints 211 keep, 37 drop, 21 done, 99 unrecognized, 2 open, 11 skip. All 11 skips are disagreements between an archived entry (or one answers file) and an answers file line (Q-045, Q-069 to Q-071, Q-073, Q-103 to Q-106, Q-109, Q-116); none is a live entry, so the board never meets them.

## Item by item

### 1. The check_answer contract as a table of cases

- Still true: the contract is the prose comment at `dev-cycle-read.sh:1312-1353` (42 lines), the one spec the skill (step 7) and `dev-cycle.sh:89` point to. Each pass of loop 2 found errors in it or in text restating it (B1 "Incorrect", A4, A6, A8, A10, A11, A13, E1, E7, E9, E10; the other rows in those ranges were neighbouring text).
- Cost to leave: a confusing contract for the gate's approval reader; every future change to `check_answer` pays a fact-check round on the prose. No wrong output.
- Fix: rewrite the comment as a table (entry state × Opened × file result × hint → output), each row naming the bats case in `test/scripts/dev-cycle.bats` that pins it; no logic change. The loop also offered moving "which rows and unreadable files apply" into a helper: not taken here, because that is a logic change to the gate's reader for no failure (S5); a later unit can do it with the table in place.
- Files: `scripts/lib/dev-cycle-read.sh` (comment only), optionally a bats case that checks each named test exists in `dev-cycle.bats`. Size: about 50 lines replaced, plus 10-15 for the check.
- Gate code: yes (review).

Divergent design (four ways): (a) a table in the lib comment naming the bats cases; (b) move the spec to a doc and point the lib at it; (c) make table-driven bats cases the spec and shrink the comment to a pointer; (d) status quo. (b) adds a second file a change must keep level (S3 against the inline reader) and is off the path a reader of the code takes (S4). (c) is the most drift-proof, but `dev-cycle.bats` builds a git fixture per case, so a data-driven table there means a new harness in a 2,162-line, 110-case suite (S8). (d) leaves the recurring fact-check cost the loop measured. (a) plus a cheap "every named test exists" check keeps one source of truth in the place readers look, and the check catches a renamed test. Path A: (a).

### 2. Parse the questions files once per main commit

- Still true: `answers_index` caches only within one shell (`ANS_FOR`, `dev-cycle-read.sh:1279`), and every caller that wraps `check_answer` in `$(...)` rebuilds it: `board-collect.sh:200`, `rubric-check.sh:329`. Separately, each call re-reads both questions files with awk (`dev-cycle-read.sh:1367-1388`, the awk at 1375; the archive is 1,380,511 bytes).
- Measured (S7), load average 19-25 on 16 cores, so absolute times are high and noisy; the ratios are the finding:

| Pattern | IDs | Wall time | Per ID |
|---|---|---|---|
| `dev-cycle.sh --check-answer` with all IDs (index built once) | 381 | 30.2, 32.5, 37.1 s | about 80-100 ms |
| `$(check_answer)` per ID in one shell (the board's and rubric-check's form) | 381 | 210.2 s | about 550 ms |
| same | 20 | 8.4 s | about 420 ms |
| same, `answers_index` called once in the parent first | 20 | 2.0 s | about 100 ms |
| one cold `--check-answer Q-412` call | 1 | 0.68-1.11 s | |
| startup only (`--check-answer X`) | 1 | 0.11-0.14 s | |

  Outputs of the first two rows are byte-identical. The absolute times do not reproduce within a factor of two under changing load (the final review's 20-ID re-runs took 6.6 s and 15.4 s cold), but the ratio does: 4.3x and 6x with the index built first.
- Cost to leave: about 0.3-0.45 s per ID for the two `$(...)` callers. Today the board meets 2 live open entries in this repo, and rubric-check one call per distinct cited Q-ID (cached in `qdone`), so a few seconds per run at most. The remaining 80-100 ms per ID (the two questions-file reads, the `git ls-tree` lookups around them and `realday`'s `date` fork; not profiled further) matters only to a sweep of every ID, which no routine caller does.
- Fix: call `answers_index || :` once in the parent before each `$(check_answer)` loop. The `|| :` matters under errexit: in the board (`board.sh:207`) a bare failing call would end that project's read with only the generic "the board stopped reading this repo (exit 1)" line, its reason lost (FP-201's shape), and in rubric-check called from `build-loop.sh` (`set -euo pipefail`, :781) it would end the whole `--check` or `--merge` run (the dev cycle's digest calls it with `|| l=""`, `landings.sh:91`, where errexit is off); guarded, a failure is harmless, since `check_answer` retries and prints its own skip. About 4x per call by the measurement. Parsing the questions files once per MAIN_SHA as well is a new cache in the gate's reader for a cost nobody routinely pays: not worth a unit now.
- Files: `scripts/lib/board-collect.sh`, `scripts/lib/rubric-check.sh` (2-4 lines each). Gate code: yes.

Divergent design (three ways): (a) warm the index in the two callers; (b) a parse-once cache of both questions files keyed by MAIN_SHA, in the lib; (c) status quo. (b) is a larger change to approval-path code (H2: a stale cache is a new failure mode) for about 80 ms per ID; (c) leaves a measured 4x on the board's and rubric-check's calls. Path A: (a), folded into unit B, which already touches `board-collect.sh`.

### 3. Guard `Opened:` against a wrong but real day

- Still true: `realday` (`dev-cycle-read.sh:246`) rejects only a day that does not exist; the lib comment documents a wrong real day as a known limit (1260-1264, E3).
- Cost to leave, measured: the harm needs two slips at once, an earlier-than-true `Opened:` and an old answers file naming the same ID for another question. On main, `Opened:` rises with the ID in all 381 entries (no entry is dated before a lower ID), and none of the 124 answers-file lines sits in a file dated before its entry's `Opened:`. IDs are allocated in order (`questions.sh next-id`), so a current entry (Q-4xx) has no namesake in the old files (which name lower IDs). The risk is real only after an ID restart.
- Ways to fix: (a) status quo, documented; (b) bound `Opened:` below by the date of the commit that added the heading (a pickaxe log per ID: a slow call on the approval path); (c) bound it below by the highest `Opened:` of any lower ID, with a day or two of slack (cheap, inside the existing awk pass; zero hits on real data); (d) a write-time lint in `questions.sh check` (not a gate: main can receive an unchecked commit, H2). Among the fixes, (c) dominates. Against the status quo it buys protection from a two-slip case that cannot arise while IDs stay ordered, and adds a new skip path to the approval reader, whose false stops land on the owner (S10). Concurrent sessions that take IDs before midnight and write the entry after it would hit (c) without slack.
- Decision: **drop**, Path A for (a). Revisit when the probe above ("an answers-file line in a file dated before its entry's Opened:", or an `Opened:` earlier than a lower ID's) finds one, or IDs ever restart; (c) with two days' slack is then the fix.

### 4. A bare `Q-NNN:` line with the answer on the next line

- Still true: `ANSWERS_FILE_AWK` (`dev-cycle-read.sh:1236-1251`) gives a bare line a HINT, and `check_answer` (1419-1422) uses it only to refuse a recorded option.
- Count on main: **56** of 124 answers-file lines are bare (the brief and the loop's last pass said 53; the probe reads every unrecognized line and matches `^(- )?Q-[0-9]+:[[:space:]]*$`). Their next lines read, by the option rule: 47 prose, 3 a code fence (no hint), 3 keep, 2 drop, 1 done.
- What reading the next line as the answer would let through: the six non-prose next lines are Q-179 `[1] close this...`, Q-165 `[1], recalling...`, Q-038 `[2], and look for...`, Q-050 `[2] is intended...` (all four match what the cycle recorded), Q-068 `[3] has been my intent; I have been phasing toward re-running it but...` (recorded as prose; read as the answer while the entry was open, it would have been done), and Q-176 `1. denied`, the first line of a terminal result list (recorded as prose; read as the answer while open, it would have been **keep**, an answer the owner did not mean). Both entries are now recorded, so under a next-line reading they would turn into skips, like the 11 above. Only a bracketed option avoids the Q-176 case; Q-068 shows a bracket can still open a hedge, but the same line written after the colon is read the same way today.
- Cost to leave: none in safety. A bare-line answer reads `unrecognized ... from PATH:LINE`; the cycle reads the prose and records the option, so an answer reaches the gate one iteration later. For a merge entry that is one iteration of latency on a self-merge the owner has approved.
- Owner's call: yes. It changes which of the owner's own lines the gate reads as consent, including `[1]` on a merge entry (the decision that let the gate read answers files at all was the owner's, Q-345 [1]). It is worded below for the cycle to file; it is not filed here.

### 5. The board's handling of check_answer's output

- Still true, three parts:
  - C1: `board-collect.sh:204` turns any non-answer line into `UNREADABLE ID (check_answer: ...)` and `return "$RECORDED"`, which ends that project's listing. A disagreement between two answers is a skip too, so one conflicted live entry hides every other open question of the project behind one line. The line does name the reason. No live entry is conflicted today (the 11 skips are archived).
  - C5: `board-answer.sh:236-237` classifies the ` from ` suffix with its own globs instead of the lib's `answer_word`.
  - G4: the pre-check (236) lets an open entry answered by a prose file line through; if that line is a bare line whose next line is a different option, the post-write check (276-278) refuses after the commit object is made, before the ref moves (fails closed, but the case has no test and the message comes late).
- Cost to leave: C1 is the only one with a cost a user sees (a listing cut short by an answer conflict); C5 is a second parser of one suffix (S3); G4 is an untested fail-closed path.
- Fix: C1, show the entry (as open, with its skip reason on the row) and keep the alarm (the run's non-zero status) rather than ending the listing; C5, classify by comparing `answer_word "$r" "$QID"` with `$r` (no lib change) and keep `${r#* from }` for the message; G4, a bats case that pins the post-write refusal with the ref unmoved. FP-199 (a listing line read back as an entry) and FP-201 (an exit status overloaded across the per-repo read) bind the C1 change: the shown row must stay a row the answer tool can only refuse, and the alarm must not reuse `RECORDED`'s 87.
- Files: `scripts/lib/board-collect.sh`, `scripts/lib/board-answer.sh`, `test/scripts/board.bats`. Size: about 15 lines of code, 40-60 of tests. Gate code: yes (`scripts/lib/`).

Divergent design for C1 (three ways): (a) status quo; (b) list the entry with its skip reason and continue, alarm kept; (c) split `skip` into words (`skip` vs `conflict`) in `check_answer`'s output. (c) changes a line shape every consumer reads (approval, rubric-check, the skill, the board) for a distinction the reason text already carries. (a) hides other questions over one conflict. Path A: (b).

### 6. Fold the executable-file rule into `isanswers`

- Still true: `log_class` takes only mode 100644 for the answers class (`build-loop.sh:2435`), while `answers_index` refuses 100755 (`dev-cycle-read.sh:1304`) although `main_entry`, which it reaches next through `main_file`, allows it (404). The two agree because git stores no other regular-file mode, and both refuse a symlink (120000) (D1).
- Cost to leave: no failure; two forms of one rule (S3).
- Fix: `isanswers PATH [MODE]` (MODE given: true only for 100644), used by both. About 6 lines and one bats case per caller. Gate code: yes. Folded into unit A, which touches the same two files.

### 7. Name the answers file in a refused `--approved`

- Still true: `approval` drops the ` from PATH:LINE` suffix through `answer_word` before its `case` (`build-loop.sh:1852`), so "its answer on the default branch is option 2" (1857) does not say the answer came from an answers file, nor which line.
- Cost to leave: the owner reading a refused merge looks in the questions file and finds no answer there.
- Fix: keep the raw line, and when it differs from `answer_word`'s, append " (from PATH:LINE)" to `MERGE_WHY`. About 4 lines and a `build-loop-merge.bats` case. Gate code: yes. Unit A.

## For the dev cycle

Two units, no shared files.

**Unit A: check_answer's contract as a table, one answers-file mode rule, and a named file in a refused --approved** (items 1, 6, 7)

- Goal: rewrite the `check_answer` comment in `scripts/lib/dev-cycle-read.sh` as a table of cases, each naming the `dev-cycle.bats` case that pins it, with a bats check that every named case exists; no logic change. Fold the 100644 rule into `isanswers PATH [MODE]` and use it in `answers_index` and `log_class`. Make `approval`'s refusals for an answers-file answer end in " (from PATH:LINE)". `--check-answer` over every entry on main prints the same before and after.
- Paths: `scripts/lib/dev-cycle-read.sh`, `scripts/build-loop.sh`, `test/scripts/dev-cycle.bats`, `test/scripts/build-loop-merge.bats`, `test/scripts/build-loop-check.bats`.
- Size: about 80-120 lines changed. Policy: review (gate code).

**Unit B: the board and rubric-check as check_answer's callers** (item 5, and item 2's warm-up)

- Goal: the board's collector lists a live entry whose `check_answer` line is a skip, with the reason on its row, and keeps the run's alarm, instead of ending the project's listing; the answer tool classifies the ` from ` suffix through `answer_word`; a bats case pins the post-write refusal (ref unmoved) for a bare answers-file line whose next line is a different option. Call `answers_index || :` (guarded: the board and `build-loop.sh` call them under errexit) once before the `$(check_answer)` loops in `board-collect.sh` and `rubric-check.sh` (measured about 4x per call). FP-199 and FP-201 apply.
- Paths: `scripts/lib/board-collect.sh`, `scripts/lib/board-answer.sh`, `scripts/lib/rubric-check.sh`, `test/scripts/board.bats`, `test/scripts/dev-cycle-landings.bats`. rubric-check's own cases live in `test/scripts/build-loop-check.bats`, which is on Unit A's list: put Unit B's warm-up case in `dev-cycle-landings.bats`, or run the units one after the other.
- Size: about 20 lines of code, 60-80 of tests. Policy: review (gate code under `scripts/lib/`).

**Dropped**

- Item 2's parse-once cache of the questions files: about 80-100 ms per ID under heavy load, paid only by a sweep of every ID, which no routine caller makes; a cache on the approval path is a new stale-state risk (H2).
- Item 3, an `Opened:` guard: zero exposure on real data (dates rise with IDs in all 381 entries; no answers line predates its entry), and a new skip path whose false stops reach the owner. Revisit when an answers-file line in a file older than its entry's `Opened:`, or an `Opened:` earlier than a lower ID's, appears, or IDs restart; the fix then is a lower bound from the highest lower ID's date with two days' slack.
- The loop's item 8 list (C4, C16, C17, C14, C3/G2, C10) was not in this brief's seven and is not sorted here.

**Owner question (item 4), for the cycle to file; not filed here**

When the owner writes `Q-NNN:` alone on a line and the answer on the next line (56 of the 124 answer lines in the owner's answers files on main are written this way), should the gate read that next line as the answer? Today it reads it only as a refusal, and the cycle records the option from the prose one iteration later.

The data: 6 of the 56 next lines start with an option. Five are bracketed: four match what the cycle recorded (Q-179, Q-165, Q-038, Q-050), and Q-068's is "[3] has been my intent; ..." with a hedge after it. Q-176's is "1. denied", the first line of a list of terminal results, which would read as keep: an answer the owner did not mean.

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] Status quo** | A next line only refuses; the cycle records the option | none; a bare-line answer counts one cycle iteration later | a merge you approved that way waits one iteration |
| **[2] Bracket only** | A next line starting `[1]`, `[2]` or `[3]` is the answer | none; a hedged `[3] ...` reads as done, as it would after the colon | a hedge that opens with a bracket is read as that option |
| **[3] Any option** | The option rule as for a same-line answer (`1.`, `keep` too) | none | a numbered list under a bare line (Q-176's "1. denied") reads as keep |

Tentative pick: [1], with nothing to build. Tiebreaker: no safety gain, and [2] widens what the gate reads as your consent to save one iteration on 4 of 56 lines so far (it would change the reading of 5, Q-068 included). [2] is the cheap alternative if the latency matters to you; [3] is shown only to name the misread it would allow.

## Review record

Review artifacts stay in the session scratchpad (`docs/reviews/` is outside this brief's Paths); the results are recorded here. Core critics (security, performance, api-consistency) were skipped on every pass: the diff is one markdown file with no code, config or test change. No override-log row matched this diff.

- Pass 1 (loop pass, k=1 opus fact-check, at a5f533f5): 29 claims; 2 Incorrect, 7 Mostly accurate, 2 Unverifiable, rest Verified. Fixed in the next commit: "every touched file is gate code" (the bats files are not; every unit touches gate code), the Status-done sentence (now true only with the last commit), five line citations, the skip list (Q-072 reads unrecognized, not a skip), the suite size, the mode-rule order and symlink wording, and Unit B's warm-up, which must be `answers_index || :` under errexit (FP-201). Unverifiable in pass 1: the keep/drop/done/unrecognized tally (pass 2's own full sweep reproduced it) and the split of the warmed 80-100 ms (reworded as not profiled).
- Pass 2 (loop pass, k=1 opus fact-check, range a5f533f5..55090680): 18 claims; 0 Incorrect, 3 Mostly accurate, 1 Unverifiable (the model and k of pass 1, which its report header does not record; the dispatch was opus, k=1). Fixed in the next commit: `realday`'s fork added to the unprofiled list, the warm-up failure's effect narrowed to one project with a generic stop line, and this record's wording on pass 1's two unverifiable claims.
- Pass 3 (loop pass, k=1 opus, range 55090680..9b006653): 6 claims; 5 Verified, 1 Unverifiable (the same dispatch-record point). Clean.
- Final confirming pass (k=3 opus replicates, full scope, at 9b006653): 0 Incorrect, 0 Stale; merged most-severe-wins, 4 Mostly accurate (amber) and 2 Unverifiable. Every replicate re-ran the full sweep and reproduced the tally, the eleven skips, the Opened: order, the 56 bare lines and the six next-line readings; one reproduced G4 on a fixture repo. The ambers: the contract's row list named rows about neighbouring text; "both callers run under errexit" missed that rubric-check under build-loop.sh ends the whole run and under the digest has errexit off; the owner question said four bracketed lines where there are five (Q-068's too); Q-068 and Q-176 "would read" holds only while open. Unverifiable: the absolute times (re-runs differ by up to 2x; the ratio held at 4.3x and 6x) and the passes' model, which no report header records.
- Loop exit: iteration 3 (pass 3) was clean, and the final pass found no red, so the loop ends at its cap as a conditional pass (review-fix-loop's exit 2). The four ambers were fixed in the commit after 9b006653, which no review pass has read. Author note for each: wording only, no decision changes; the owner question's data lines are the ones to re-read before filing. Also added there: the measured time spread, and a note that rubric-check's tests sit in Unit A's `build-loop-check.bats`.
- Failure patterns (pr-prep Step 0): the grep line above. This branch has no fix(...) commits, so no entry is due.

## Plan and verification

This branch adds this doc and, in its last change, sets the brief's Status to done. Checks: `scripts/hermeticity-lint --root .` and the health check on the branch (criterion 7); pr-prep's failure-pattern advisory (Step 0) and its review-fix loop over the doc's claims.
