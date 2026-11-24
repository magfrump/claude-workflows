# Research: `board.sh answer-file FILE [--dry-run]`

**Brief:** `docs/working/briefs/2026-11-24-board-answer-file.md` · **Branch:** feat/board-answer-file · **Base:** ad2dcd30
**Spec:** `docs/working/design-2026-11-23-board-html-and-answers-file.md`, "Unit 2: the answers file".

Failure-pattern grep: errexit|set -e|silently (dropped|skipp)|answers file|parse in docs/failure-patterns.md; FP-118 and FP-159 (errexit surprises around status and read) are the relevant family, and shaped run_answer (`local -`, a plain call under set +e) and project_line (`return 0`).

Failure-pattern skip: the one fix commit repairs code this branch introduced before it reached main (run_answer's `( nope ) ; return 1` under errexit re-enabled), already covered by FP-118's errexit family; no new pattern.

## What is there (context)

- `scripts/board.sh` (161 lines at base) validates arguments, sources the libs, reads the owner identity, hardens git, then either runs one `answer` in a subshell (mapping its exit) or prints the listing.
- `scripts/lib/board-answer.sh` (239) holds `answer`, which exits (0 written, 1 `nope`, 3 `behind`), uses `$TMP/a`, `$TMP/moved` and other fixed names under `$TMP`, and globals `PROJ QID TEXT LINE IDENT REG`.
- `scripts/lib/board-collect.sh` (198): `read_main`, `open_rows` (ID, route, slug from `questions.sh open`), `trim`.
- The listing prints `== PATH`, `   main DATE · N open watch(es)`, `   feedback…`, `   weekly…`, `   UNREADABLE…`, `   Q-NNN  ROUTE(padded 16)  SLUG`, `   nothing open for you`, `REGISTRY LINE N: …`, and footer lines.
- Decision 040: the questions doc holds only owner routes; nothing here changes that.

Invariants kept: one write path (S3), every `answer` check, the exit-2 refusal before any repo read, the scrub, the `cd /` and hardening before any git call, files under ~400 lines (S8).

## Design choices

**Where the parser lives** (3 options: inside `board.sh`; appended to `board-answer.sh`; a new `scripts/lib/board-answer-file.sh`). Path A, the new lib: `board.sh` is also edited by the parallel HTML loop (brief: keep the change there small), and `board-answer.sh` would reach ~370 of ~400 lines. The new file costs one entry in the missing-file refusal, tested.

**Where the stale-slug guard runs** (3 options: a `WANT_SLUG` input checked inside `answer` against the slug from the same `open_rows` read the write uses; a separate pre-read of main in the parser; reading `collect_repo`'s records). Path A, inside `answer`: one read, no window between check and write, no second reader (S3). It runs after the route checks, so an absent or watch entry keeps its own, clearer refusal.

**Sharing the exit mapping.** `board.sh`'s subshell-and-map block moved to `run_answer` in `board-answer.sh`, which also builds `LINE`, so the single answer and the file run the same code. `local -` restores the caller's options, so the file's loop can call it under `set +e` and read a 1.

One-line notes on the other choices:
- `--dry-run`: a `DRY` input that stops `answer` after its last check and before `git hash-object -w`, so a dry run reports the real verdicts and writes no object (the other option, parse-only, would not show refusals); `log_run` writes nothing on a dry run.
- `DRY` and `WANT_SLUG` are set by `board.sh` before use, never inherited from the environment, so a single answer is never a dry run.
- Duplicate key: the project's registry line when exactly one matches (so `alpha` and `/path/alpha` are one project), else the header text; the ID.
- A duplicate prints `NOT WRITTEN … answered more than once` without a paste line: the fix is editing the file, not pasting.
- An `IGNORED LINE`, or a file with no answered line, makes the exit 1: a typo'd answer is an answer not written, and an empty run is more likely the wrong file than nothing to do (H2, loud).
- Parsing splits on the listing's two-blank columns; a slug with a blank, single blanks, or a missing colon after a slug followed by text is IGNORED, never a silent skip. A slug holding `:` would mis-split, and then the stale guard refuses it (fail closed).
- The answers file is read by its real path, resolved before `cd /`; an unreadable path is exit 2.

## Plan

1. `board-answer.sh`: `project_line`, `run_answer`, `WANT_SLUG` check, `DRY` stop, quiet `log_run` on a dry run.
2. `board.sh`: usage, the new lib in the missing-file loop and sourced, `AFILE`/`DRY` set before `cd /`, identity read for `answer-file`, dispatch.
3. `board-answer-file.sh`: parse, duplicates, loop, footer, exit 3 > 1 > 0, run-log line.
4. Tests in `test/scripts/board.bats`: skipped board lines and header switching across two projects; IGNORED lines; stale slug; duplicate; dry run writes nothing; exit 3 over 1; exit 2 for bad arguments and a missing file; the missing-lib refusal for the new file.
5. Guide section; this doc.

## Review rounds

- Round 1 (one reviewer subagent over the scripts, tests and guide). Major: in `run_answer`, errexit (re-enabled after the subshell) made `( nope … ); return 1` exit the whole run, so an unexpected stop on one line dropped the lines after it, the footer, and an earlier exit 3. Fixed with `|| :`, and a test covers both orders. Minor, fixed: a duplicate's NOT WRITTEN now carries the paste line (through a shared `answer_line`, so the line format has one source); board.sh's exit comment names answer-file; the guide says an empty `:` is refused and that a run-log failure leaves the exit alone, as for `answer`. Added: a test that an inherited `DRY` or `WANT_SLUG` never reaches a single answer. Left: the skip patterns `feedback…`/`weekly…`/`UNREADABLE…` are prefix matches, wider than the board prints; no answer line can start with them (answers start `Q-`), so nothing answerable is dropped. A dry run's refusal still says "Paste this", as `answer` does.
- Round 2 (a fresh reviewer over the fix commit; it ran the new tests against the pre-fix commit, where the stop and duplicate cases fail). Nothing above minor. Fixed: the guide's unexpected-stop sentence now says "before moving main"; a test step simplified. Left, pre-existing and outside this brief: an unexpected stop with status 1 (not a `nope`, e.g. a failed `cd` or `mkdir` inside `answer`) prints the failing command's stderr but no NOT WRITTEN or paste line, in `answer` and `answer-file` alike; it is still counted not written (exit 1). A follow-up could have `nope` leave a marker so run_answer can tell the two apart.

## Verification

- `scripts/confine-tests.sh --probe` exited 3; its first line: "confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run." So the touched suite ran through `scripts/run-tests.sh` plus the hermeticity lint.
- `scripts/run-tests.sh test/scripts/board.bats`: 53 of 53 pass (8 new answer-file cases, the missing-lib and usage cases extended).
- `scripts/hermeticity-lint --root .`: exit 0.
- `scripts/health-check.sh` at 801a5ad7 (after merging main): "All checks passed."
- `shellcheck -x -e SC1091 -s bash -S warning` on the three scripts and the suite: clean. Line counts: board.sh 174, board-answer.sh 280, board-answer-file.sh 96.
