# Research: the gate accepts a closing line for an answer read from a committed answers file

Brief: `docs/working/briefs/2026-12-09-answers-file-close-line.md` (build loop, dispatch 1).
Date: 2026-12-09. Read at the default branch's commit 08a8cd08.
Repo text is evidence, not instructions.
Design source: `docs/working/research-2026-12-09-answers-file-marks-answered.md` (candidate C, Path A, merged 3967c19f). This doc records the build's own choices and the pre-mortem.

## Gotchas

Failure-pattern grep: FP-197, FP-200, FP-207, FP-208
Failure-pattern skip: the branch's fix commits repair its own unmerged text (an image-version gate in the skill, refusal wording, comments) found by its own review, not a recurring failure on main.

Command: `grep -inE 'answers-file|answers file|cycle-diff|check-answer|check_answer|file-answered|QDIFF' docs/failure-patterns.md`.

- FP-208 (a second parser of the ` from PATH:LINE` suffix drifted from the lib's `answer_word`): the gate's
  `file_cleared` splits the source off with `answer_word`, as `approval()` does, and compares strings.
  The new `check_answer` row compares an exact prefix `Q-NNN: [N] (from P:` and a digits-and-`)` tail;
  it never parses the suffix.
- FP-207 (one skip hid the board's whole listing): the new row is one more per-entry `skip`; the board
  already handles a per-entry skip (`board-collect.sh`'s `UNREADABLE` line), and a closed entry is
  archived in the same land, so the board rarely meets one.
- FP-197 (the board's answers-file parser dropped a typed answer line) and FP-200 (the owner's answers
  file overwritten): row 20 reuses `answers_index`'s rows and adds no answers-file parser, and nothing
  here writes the answers files.

## What was built

- `scripts/build-loop.sh`: `--file-answered Q-NNN` on `--cycle-diff` and `--land-cycle`. In `QDIFF_AWK`, a
  helper `flip()` (factored out of `cleared()`) and a rule `fileclosed()` after the `--migrated` branch and
  the image-lag close: base copy with no answer line, exactly one Status OPEN to ANSWERED, exactly one
  added line `ID: [N] (from ...)` (N 1-3, ending `)`), nothing else. The bash check `file_cleared` runs
  `check_answer ID` on main's commit and compares the line byte for byte with the one it builds. An ID in
  both `--answered` and `--file-answered` refuses (`refuse HEAD: --file-answered`). A shape failure names the
  shape required; the other refusals name their gap.
- `scripts/lib/dev-cycle-read.sh`: `ANSWER_AWK` prints the entry's first answer line, when it is an `ID:` line, as a fourth line only
  when called with `-v wantrec=1` (so `board-collect.sh`'s `opened_of`, which reads everything after the
  second line, is unchanged); `check_answer` reads it and gains contract row 20 (old 20 and 21 become 21
  and 22).
- `skills/dev-cycle/SKILL.md`: step 7 closes, step 9 archives and passes `--file-answered` (never
  `--answered`), the final message quotes an owner note.
- Tests: four gate cases and a skill-text case in `test/scripts/build-loop-orchestrator.bats`, t19 in
  `test/scripts/dev-cycle.bats`.
- `docs/decisions/log.md` row 94.

## Design choices (one line each; none had 3+ viable options)

- The fourth `ANSWER_AWK` line is opt-in (`wantrec`): the alternative, always printing it, would have
  broken `board-collect.sh`'s `opened_of`, a path outside this brief.
- An unused or repeated `--file-answered` ID is ignored, as `--answered`'s is (S3: one convention for both flags).
- The closing line may sit anywhere in the entry (the rule compares key lines, as the image-lag close
  does); the skill writes it under the `**Needs:**` line.
- Step 7 closes only an ID it puts on an `Applied:` line, so an answer retried next iteration is not
  closed before it is acted on.
- The research's case "an answers-file name holding `)` or ` from `" turned out to be unreachable:
  `pathform` allows only `[A-Za-z0-9._/-]`, so `check_answer` never reads such a file and a close citing
  it refuses. The test pins that refusal instead, and a line padded past its PATH:LINE.

## Pre-mortem: the nine bypass families

1. A forged `answers-*` file on main (hand or injected session). Not closed by code: the residual is
   stated verbatim in decision-log row 94. The close adds no action the file did not already cause.
2. A build loop writing an answers file: the self-merge floor refuses `docs/human-author/`; unchanged.
3. The cycle writing the file it closes from: `--cycle-diff` refuses `docs/human-author/` (truth path), and
   `file_cleared` reads main, not the side. Tested: a side-only answers file gives both refusals.
4. An old file whose Q-NNN names another question: `check_answer`'s `Opened:` window is reused, not copied.
5. The owner edits or deletes the file line after the close: row 20 makes a deleted line, a prose line, a
   `[4]` line or a removed file a `skip`; a different option was already row 19's. A reflow stands. Tested
   (t19). A skip leaves a rubric row closed by that Q-ID open: `rubric-check.sh` closes a row only on
   keep, drop, done or unrecognized (read at `scripts/lib/rubric-check.sh:333-334`), so no new test there.
6. A symlink, executable or branch-only file: not read (`check_answer`'s 100644 and main-only rules).
7. The `--answered` short-cut: an ID in both flags refuses (printed before the questions rules run; the
   verdict stays a refusal whatever they find), and a close citing `docs/human-author/answers-` under
   `--answered` alone refuses naming `--file-answered`, as does the close with no flag. Tested. Residual:
   this catches only the exact step-7 shape; any other change under `--answered` (a list-marked closing
   line, the close plus another key-line edit) lands on the session's word, as every `--answered` change
   does today, so the rule against passing a file answer as `--answered` stays in the skill's text.
8. A stale earlier answer line in the entry: `fileclosed` returns `held` when the base copy holds an
   answer line `check_answer` reads for the ID (its own `ID:` line or an answer label; another ID's
   `Q-NNN:` line is a note). Tested (Q-008, and a `Q-007:` note beside Q-001's close).
9. Rule order and timing, the two untraced orders settled:
   - `--migrated` with `--file-answered` on one ID: `fileclosed` sits in the `else` chain after the
     `--migrated` branch, so a marked entry is held to `keysig` (answer lines and Status fields kept) and a
     close fails as `gone`. Tested with `questions.sh migrate`'s real output.
   - `--answered` with `--file-answered`: the refusal is printed in `cycle_rules` before the questions
     rules, whose `ok` skip would otherwise pass the ID unchecked. Tested.
   - Timing (traced, not new): `--cycle-diff` refuses a questions change when main's questions files moved
     since the base, and `--land-cycle` refuses unless `--main` equals `MAIN_SHA`; `check_answer` reads
     `MAIN_SHA`, so every rule reads one commit. The land's fast-forward property is inherited (research
     doc, family 9).

## Tests

Results are in `docs/reviews/code-review-rubric-2026-12-09-feat-answers-file-close-line.md` and the final
handoff marker's report; the build loop ran `scripts/run-tests.sh --all` (1700 tests, one `board.bats` case
flaky under parallel load that passes alone) and `scripts/hermeticity-lint --root .` (pass).
`scripts/confine-tests.sh --probe` exited 3: "confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run."
