# Research: the git exec-state accept rule as a filter on the answer reader

- **Goal**: Land the digest's git exec-state section (section 7c) with an accept rule that writes the baseline only when `check_answer`, the cycle's own answer reader, prints keep for the entry.
- **Problem framing**: Three accept rules each parsed the owner's answer beside `check_answer`, and each review found a case where the two disagree, so the rule must take that reader's result instead of reading the entry itself. Considered and discarded: "the added-lines rule has one more local bug (R3) and one more fix closes it", which is how each of the last three dispatches read the review before it.
- **Project state**: this branch delivers section 7c with the rebuilt rule · fourth brief of the unit "Git exec-state flag in the digest" (after C1, C2 and the added-lines rule) · not blocked (cite: docs/working/briefs/2026-12-15-git-exec-state-answer-filter.md)
- **Task status**: complete (plan steps 1 to 4 done; the review-fix loop exited at iteration 3, see Review)

Date: 2026-12-14 · Brief: `docs/working/briefs/2026-12-15-git-exec-state-answer-filter.md` · Branch: `feat/git-exec-state-answer-filter` · Dispatched at: 5913dbe1

The design record is the unit's research doc, continued as the brief asks: `docs/working/research-2026-12-07-git-exec-state-c2.md`, section 9 (the rule, the divergent design, one-line choices, residuals, where a range-line reader would touch it, size). Its sections 1 to 5, 7, the two pre-mortems, Residuals and "For the dev cycle" still hold for the unit; sections 6 and 8 are the record of the two rules this one replaces.

## What exists

- `scripts/lib/git-exec-state.sh` (257 lines at the carry-over commit a51fee8b): the section (`ges_section`), the snapshot and its filter (`ges_snapshot`, `GES_PERL`), and the baseline mode (`ges_baseline`). Lines 109 to 253 are the added-lines rule: four awk programs that read the entry and the answers files (`GES_OK_AWK`, `GES_ENTRY_AWK`, `GES_ADDED_AWK`, `GES_FILE_AWK`) and seven functions (`ges_entry`, `ges_at`, `ges_filed`, `ges_files`, `ges_refuse`, `ges_decline`, `ges_baseline`). [observed]
- `check_answer` (in `scripts/lib/dev-cycle-read.sh`) prints one line per ID from the default branch's commit: `keep|drop|done|unrecognized ID` for an entry marked ANSWERED, `open ID`, `OPTION ID from PATH:LINE` for an open entry an answers file answers, or `skip ID: WHY` (its table, rows 1 to 22). For every result but a skip it sets `ANSWER_HEADING` to the entry's heading text. [observed]
- `ges_baseline` calls `check_answer` only to learn that the entry is valid, then lets `keep`, `done`, `drop`, `unrecognized` and two conflict skips (matched by their wording) all go on to its own reading (`git-exec-state.sh:217-224`). That arm is where R3 accepted over a `drop`. [observed]
- `build-loop.sh`'s `approval()` (`scripts/build-loop.sh:1990-2009`) is the gate's reader for a merge entry: `check_answer` in its own shell with its output to a file, `keep ID` required once `answer_word` has dropped an answers file's ` from PATH:LINE` suffix (so it also takes an open entry a file answers), and `ANSWER_HEADING` compared whole with `ID · merge-STEM-SHA12`, so the answer is pinned to one tip by the entry's heading. [observed]
- `check_answer` reads `seen` as `unrecognized` (test t3 in `dev-cycle.bats`, "reads a you: fyi's seen as no option"). [observed]
- The skill's 7c paragraph (`skills/dev-cycle/SKILL.md:445-448`) tells the cycle when to file the entry and when to run the baseline mode. The rider sentence (brief criterion 11) is already in the carried skill text at step 9. [observed]

## Invariants

- The reads run nothing the checkout configures, and a failed read is "NOT checked" (H1, H2; the last three tests of `test/scripts/git-exec-state.bats`: the scan beside a link, the reads run nothing, a comparison that fails). This dispatch does not touch the snapshot.
- `--git-exec-baseline` prints one line and exits 0: `baseline written: HASH`, `changed again: ...`, `declined: ...` or `refuse baseline: WHY` (the `--git-exec-baseline` lines of `scripts/dev-cycle.sh`'s usage block; the skill reads those words).
- `check_answer` is unchanged: what it reads as keep, drop or done, and its printed lines (brief, out of scope; `dev-cycle.bats` t1 to t19, and since the merge of main t21 and t22, pin it).
- `GATE_CODE` and its copies (the skill's PATHS line, the release paste's count, `build-loop.sh`'s header) stay as carried; tests pin them.
- The baseline file `cw-git-exec-state` in the common git dir is written only by `ges_baseline` (the baseline-mode test's "writes only its own file").

## Prior art

`approval()` above: the same job (does the owner's answer on main approve this object?) done with `check_answer`'s printed line and its heading value, with no second read of the entry. The new rule is that pattern with a fingerprint in place of a tip, and without its answers-file acceptance: an open entry a file answers refuses here until the cycle closes it.

## Gotchas

- `ANSWER_HEADING` does not leave a `$(...)`: the call runs in the reader's shell with its output to a file (`dev-cycle-read.sh:36-42`).
- A caller that classifies the ` from PATH:LINE` suffix with its own glob misreads a skip whose text holds the ID and " from " (FP-208); the lib's `answer_word` is the one classifier.
- `seen` cannot accept under the brief's property, and the questions file's `you: fyi` section header tells the owner to answer `seen`: the entry and the skill must name the accept words.

Failure-pattern grep: FP-033, FP-197, FP-202, FP-207, FP-208 (`grep -inE 'second.?(parser|reader|implementation)|answer.?reader|check_answer|check-answer|heading|drift|denylist|narrow' docs/failure-patterns.md`, read by hand; see Prior failures)

### Prior failures

- FP-033 and FP-197 (a denylist or shape list over text with no closed grammar): the class the first two rules were in. The filter reads no free text.
- FP-202 (a fence-aware writer beside readers that were not): two readers of one grammar drift; this dispatch removes the second reader (`GES_ENTRY_AWK`).
- FP-207 (one entry's skip hid every other entry): a skip here refuses one ID and prints why, nothing more.
- FP-208 (a caller's own glob for the ` from ` suffix): `ges_baseline` compares the printed line whole and uses `answer_word` for the suffix.

Failure-pattern skip: no fix in this branch repairs a defect that shipped; every fix(...) commit here corrects code this unit adds before it merges.

Rider: already in the carried skill text (two changed lines in step 9 of `skills/dev-cycle/SKILL.md`, from the 2026-12-09 dispatch); this dispatch leaves it as it is.

## Plan

Approach: replace lines 109 to 253 of the lib with a `ges_baseline` built as `approval()` is, print the entry heading to use in section 7c, and rewrite the two accept-rule tests as one differential corpus. Nothing in the snapshot, the section's comparison, the image staging or `GATE_CODE` changes.

Steps (one commit each):

1. Tests first: in `test/scripts/git-exec-state.bats`, the `entry` helper files the pinned heading; tests 6 and 7 become one differential test over a corpus (below); test 9's refusals follow the new words. They fail on the carried lib.
2. `scripts/lib/git-exec-state.sh`: delete the four awk programs and `ges_entry`, `ges_at`, `ges_filed`, `ges_files`; rewrite `ges_baseline`; `ges_section` prints `Entry heading: Q-NNN · git-exec-state-HASH16` when it reports a change or a first run. `scripts/lib/dev-cycle-read.sh`: drop the two comments that describe the removed copy and the row wording. `scripts/dev-cycle.sh`: the mode's header lines (A23) and the ID check's digit class (C20).
3. `skills/dev-cycle/SKILL.md`: the 7c paragraph (A20).
4. Research doc section 9, and section 8 marked as replaced (A23's research lines).

Implementation order: `1 → 2 → [3, 4]`.

Size estimate: the lib loses about 125 lines and gains about 25; the test file stays near its size; the unit goes from 752 code lines to about 650. No file passes 500 lines that did not already.

Estimated context cost: Research ~60k, Implementation ~40k, Review ~150k (three or more `/code-review` passes).

Actual context cost (post-implementation): filled in at the end of the Review section.

Test specification (manual: the brief's criterion 3 fixes the design, a differential corpus, so the `test-strategy` skill was not run):

| Test case | Expected behavior | Level | Diagnostic expectation |
|---|---|---|---|
| Differential corpus: each case builds an entry text and history, then runs `--git-exec-baseline` and `--check-answer` on the same commit | The baseline is written if and only if `--check-answer` prints `keep Q-001` (the heading pinned to the current hash in every case); each case's outcome word is as listed | integration | the case label, both output lines |
| The A19 examples of the 2026-12-09 brief after `Q-001: seen`, R2's case, R3's case, `seen, but revert it` | declined or refused, no baseline file | integration | the case label and the line printed |
| At least the plain accept shapes (`Q-001: [1]`, `Q-001: keep`, a file answer's close) | `baseline written: HASH` | integration | the line printed |
| A heading that is not the pinned one, or pins another hash | `refuse baseline: ... heading must read ...`, `changed again: ...` | integration | the line printed |
| Section 7c on a change or a first run | prints `Entry heading: Q-NNN · git-exec-state-` and the hash's first 16 digits | integration | the section |

Failure modes considered:

| Failure mode | Guard |
|---|---|
| The rule accepts where `check_answer` does not print keep | Structural: the only path to the write tests the printed line whole against `keep ID`; the differential test asserts it over the corpus |
| A skip whose text holds "keep", the ID or " from " is read as an answer (FP-208) | Whole-line comparison and `answer_word`; a corpus case with a conflict skip |
| An answer for an older fingerprint writes today's state | The heading pin: `changed again` unless the heading names the current hash's first 16 digits; a case of the baseline-mode test |
| A `check_answer` output shape the rule does not model | The `*)` arm refuses, naming the ID and saying the line has no known shape (H2); the line itself is `--check-answer`'s output for that ID |
| The heading value is lost in a subshell, so nothing ever accepts | The accept cases of the corpus fail |

`/pre-mortem`: not run as a skill; the rule's bypass families are listed below, as the two earlier dispatches did (this dispatch changes no enforcement file beyond the copy in a51fee8b, which carries both trailers). `/architecture-review`: the trigger fires (scripts, skills, test), and it runs as a critic inside each `/code-review` pass on the diff; the plan removes structure and adds none.

Risks: the cycle must file the entry under the pinned heading, which is skill text an agent follows (the section prints the heading, and a wrong one refuses loudly). `seen` no longer accepts, against the habit the `you: fyi` route teaches. (The review's fix round answers this one by filing the entry as `you: judgment`: see "For the dev cycle".)

## Rollback

`git revert -m 1` of this branch's merge commit on main undoes the unit: it adds one lib, one mode and one digest section, and changes no data format a later commit depends on. The baseline file `.git/cw-git-exec-state` is the only state it leaves; it is read only by the removed code, so it can stay or be deleted by hand. The image picks the revert up at the next release (`devcontainer-config/install.sh`, then a new sandbox launch), as it picked the unit up.

## Pre-mortem: the accept rule, by bypass family

1. **The rule reads the answer differently from the cycle's reader**: it has no reading of its own; the write follows `keep ID` printed by `check_answer` in the same process, on the same commit. Covered (differential test).
2. **An objection beside an accept word** (`Q-001: [1]` with `No, revert this.` below it, or `Q-001: [1], but revert it`): `check_answer` reads the first answer line's leading token, here keep, as it does for a merge entry; the rule follows it. Not covered, by design: residual in section 9, with a revisit trigger.
3. **An objection in an answers file**: a `Q-NNN:` line that reads another option is a conflict skip in `check_answer` (rows 17 to 19), which refuses here. A line in another shape is not read by `check_answer`, so not here. Covered as far as the reader goes.
4. **A stale answer** (the state changed after the entry was filed or answered): the heading pin, `changed again`. Covered (tested).
5. **An entry for something else answered keep** (a merge entry's ID passed by mistake): the heading is not a 7c heading, refused. Covered (tested).
6. **An open entry**: `open ID` and `OPTION ID from PATH:LINE` refuse. Covered (tested).
7. **Out of scope (S1 in `docs/constraints.md`: gates defend against honest slips, not a hostile loop)**: a loop that writes the baseline file itself or forges an answered entry on main.

## For the dev cycle

- Unchanged from the unit doc's "For the dev cycle" (`docs/working/research-2026-12-07-git-exec-state-c2.md`): the unit takes effect at the next image release; the decision-log row for the two host tools that are now gate code; and the two host checks, one `you: terminal` entry after the release (the `stat` line inside the released container, and a `cc-isolated` launch and clean exit on the host).
- New with this rule: the 7c entry is filed under the heading the section prints (`Q-NNN · git-exec-state-` and 16 hex digits), and the owner accepts with `Q-NNN: [1]` or `Q-NNN: keep` (`Q-NNN: [2]` declines). `seen` no longer accepts, in session or in a file: `check_answer` reads it as no option. This narrows the owner's Q-434 [2] ("only `seen`, `[1]` or `keep`") to its last two words, which the owner's Q-459 [3] (a filter on `--check-answer`) forces.
- Rubric rows A21 (the rule matched `check_answer`'s conflict rows by their wording) and A22 (no test held the lib's copy of the entry grammar to `ANSWER_AWK`) of `docs/reviews/code-review-rubric-2026-12-14-feat-git-exec-state-accept-rule.md`: both are closed by removal, the matched wording and the copy are gone, so there is nothing to file for either.
- The 7c entry is now a `you: judgment` entry with `[1] accept` and `[2] drop` (`drop` since the final pass: the reader's own word, as merge entries label it), changed in the review's fix round (rubric rows A1 and A2 of `docs/reviews/code-review-rubric-2026-12-15-feat-git-exec-state-answer-filter.md`; the design is in the unit doc's section 9, "the entry's route"). The 2026-12-07 brief's criterion 6 said `you: fyi`, and the owner passed over "a judgment entry" in Q-434 when an fyi answered `seen` was the alternative; `seen` cannot accept under the filter, so the owner's cost is one option word either way. Going back is one word and one sentence of the skill.
- Scan cost, for the roadmap: section 7c runs the exit scan's walk on every digest. The performance review measured 7 to 9 s warm and 19.75 s on a cold cache on this checkout (77 `.git` entries at 70 to 90 ms each; sections 1 to 7b take 1.4 s), and each worktree or cloned repo adds about 0.1 s. The override-log row of 2026-09-27 (`integrate/q076`, "revisit if a real checkout exceeds ~10 s per snapshot") is at its trigger. The section now prints its elapsed seconds, so the 2026-09-27 row's trigger can be read off a digest; no other threshold is set. The cut the review names, not walking standard loop worktrees in tag mode, moves the layout decision from the lib into the scan and needs a security read (rubric rows A7 and A8). The final pass adds a second, smaller cut: tag mode walks an embedded repo's common git dir again in each of its worktree contexts when a worktree's `.git` is listed before the repo's own (about 0.8 s of a 5 s snapshot here; the hash does not change; rubric C31).
- Revisit triggers recorded in `docs/reviews/override-log.md` by this loop (its rows of 2026-12-15 for this branch). The config values' unsalted 16-digit hashes (rubric row C5) no longer reach a committed file: the skill has the cycle cut them from the records the entry quotes (final pass, rubric A27), since the checkout has a GitHub origin. The differential test's run time has a detector: the test refuses past 150 cases.
- A roadmap candidate, from review pass 2 (rubric rows A13 and A14): have `check_answer` report an option that is followed by other text, and a later answers-file line that picks no option against a recorded one, as readings of their own, for every caller. Today both read `keep`; for a 7c entry the skill's sentences are the only guard on the first and nothing guards the second (the unit doc's section 9, "What still reads as accept"). Since main's range-line reader, the second also covers a later range line `Q-A..B: [2]` with text after its option or a line of text under it: the reader takes a range line it refuses as prose, so beside a recorded `[1]` it reads `keep` and the baseline is written, where `Q-NNN: [2]` refuses (the post-merge final pass, rubric A32; a corpus case holds it). The fix belongs in the reader: a refused range line whose leading option differs from the recorded one would be a conflict skip. (Done 2026-12-22 for the range case, brief `2026-12-22-refused-range-line-conflict`: `check_answer`'s row 26, and the corpus case now expects a refusal. The rest of this bullet stands.)

## Review

Three iterations of pr-prep's review-fix loop, each a `/code-review` run over this unit against the default branch; the rubric is `docs/reviews/code-review-rubric-2026-12-15-feat-git-exec-state-answer-filter.md` (`Fact-check runs: 1, 1, 3`).

- Iteration 1 (pass 1, `--loop-pass`, full branch at c74f03ff): 0 red, 12 amber, 15 green. The two that changed the design were A1 (an objection beside an accept word writes) and A2 (a `you: fyi` entry is answered `seen`, which declines): the route design in the unit doc's section 9 answers both. Fixed in b1c37eac and 7397ff0e.
- Iteration 2 (pass 2, `--loop-pass`, the fix commits at 2b75de53): 0 red, 8 amber (A13 to A20), 5 green. Fixed in 84d52584 and b7091240; A14 (a prose retraction in an answers file after a recorded `[1]`) acknowledged with a revisit trigger.
- Iteration 3 (the final confirming pass, without `--loop-pass`, three fact-check runs, at dffa3867): 0 red, 11 amber (A21 to A31), 14 green (C21 to C34). All amber fixed in the round-3 fix commit; the green ones are fixed, carry an override-log row, or match a settled one. Re-fires (divergence detection): A16's "the messages never say what the cycle does next" re-fired as A21 (`changed again:` still said "file a new entry"), and A11/A16's accept-word list as A22. The cause in both was a message restating a rule whose source is elsewhere (the skill's action, the reader's option rule); the round-3 fix removes the restatement rather than narrowing it again.
- Exit: clean convergence at iteration 3 (no red, every amber fixed or acknowledged). The round-3 fixes are covered by the fix-drift check (`scripts/lite-review.py --mode fix-drift`) and the tests, not by a fourth pass.
- Iteration 4 (dispatch 3: the gate refused the branch for conflicting with the default branch; merged main at fe2dd03c, which brought in `check_answer`'s range-line reader, then a final confirming pass without `--loop-pass`, three fact-check runs, full branch): 0 red, 2 amber (A32, the range-line retraction case above, acknowledged with the A14 trigger widened; A33, statements made stale by the merge, fixed), green rows C35 to C39. The filter property held in every range-line history the reviewers ran; the corpus now holds five range-line cases.

Size: 735 code lines against the default branch (pr-prep step 1a's count) after iteration 4; 728 after the round-3 fixes; 699 at dffa3867; 752 at the carry-over commit a51fee8b. Limit ~800.

Plan drift: the plan's steps 1 to 4 landed as planned. Unplanned: the entry's route (`you: judgment`, review pass 1), the timing line (A8), the tie test, the scan-side comments and a record-template registry line in `scripts/lib/migrations.sh` (passes 1 and 3), and the heading check moved ahead of the answer's word (pass 3, C21). The plan's size estimate (about 650 lines) was low by the review's additions.

Actual context cost (post-implementation): not measured across the two dispatches; the review was the bulk of it, as estimated.

Rider: already in the carried skill text (step 9 of `skills/dev-cycle/SKILL.md`), unchanged.

## Files read

Last verified: 2026-12-14
scripts/lib/git-exec-state.sh
scripts/lib/dev-cycle-read.sh
scripts/dev-cycle.sh
scripts/build-loop.sh
scripts/questions.sh
scripts/lib/board-answer.sh
skills/dev-cycle/SKILL.md
test/scripts/git-exec-state.bats
test/scripts/dev-cycle.bats
docs/working/research-2026-12-07-git-exec-state-c2.md
docs/working/research-2026-12-09-git-exec-state-accept-rule.md
docs/working/research-2026-12-03-git-hooks-config-writes-design.md
docs/reviews/code-review-rubric-2026-12-14-feat-git-exec-state-accept-rule.md
docs/working/briefs/closed/2026-12-07-git-exec-state-c2.md
docs/working/briefs/closed/2026-12-09-git-exec-state-accept-rule.md
docs/working/questions-archive.md
docs/human-author/answers-12-14-26.txt
docs/failure-patterns.md
docs/constraints.md
workflows/research-plan-implement.md
workflows/divergent-design.md
workflows/review-fix-loop.md
