# Research: split `scripts/board.sh` under the S8 line cap

**Date:** 2026-11-24 · **Brief:** `docs/working/briefs/2026-11-23-board-split.md` · **Branch:** refactor/board-split · **Design note:** `docs/working/design-2026-11-23-board-html-and-answers-file.md`

Failure-pattern grep: board|split|sourc|beside|missing over `docs/failure-patterns.md` → FP-158 (a missing payload source must fail closed, not warn: the board's exit-2 refusal now covers the two new files, and `install.sh` fails closed on a missing payload path anyway); FP-175 (SIGPIPE under pipefail) and FP-177 (identity from the environment), both cited in board.sh's code, move verbatim. No entry matches a refactor split.
Failure-pattern skip: no fix(...) commits on this branch; the change is a behaviour-preserving split plus tests and docs.

## What was read

- `scripts/board.sh` (516 lines) in full; `test/scripts/board.bats` (734 lines, 41 cases); `guides/cross-project-board.md`; the design note; `scripts/lib/dev-cycle-read.sh` (`scrub_reexec`, `git_harden`, `resolve_main`, `main_entry`, `check_answer`); `devcontainer-config/install.sh` lines 125-360 (`CLAUDE_HOME_SRC`, `extract_commit`, `assemble`); `docs/constraints.md` (S3, S8).
- **How `install.sh` ships the files** (AC3, checked, not assumed): `CLAUDE_HOME_SRC=(… hooks scripts)` stages the whole committed `scripts` tree with `git archive`, `scripts/lib/` included, under `~/.claude/scripts/`; `extract_commit` refuses a missing payload path and any symlink. So any committed file under `scripts/lib/` reaches the host beside `board.sh` at the next release, with no `install.sh` change. Both new files are plain 644 files like the other libs.

## The seam (AC2)

Shape of the old file: preamble and argument checks (1-80), the shared readers (`first_refusal`, `read_main`, `open_rows`, `main_dir`), the feedback and weekly lines, `repo()` (which read a project and printed its block in one pass), the whole `answer` write path (234-463, about 230 lines), the harness-repo discovery (top-level code), the listing loop and footer.

Options for where to cut:

| Option | What it means | Fails |
|---|---|---|
| **A. records file per repo** | the reader appends typed records to `$TMP/N.rec`; a text renderer prints the block from them | none of the hard lines |
| B. functions moved as they are | `repo()` keeps printing as it reads; answer moves out | AC2: unit 3 would reparse text or re-cut |
| C. records in shell variables | the reader sets globals, a renderer prints | each project is read in its own subshell (it cds and sets `MAIN_*`), so globals die with it; the HTML page needs all projects at once |
| D. collection in python3, JSON out | rewrite the reader | the no-behaviour-change goal (a rewrite, not a split), S8's one-revert unit |

Path A (one option dominates): **A**. B fails the brief's own AC2; C cannot carry records past the per-repo subshell; D is a rewrite.

**Picked:** three files.

- `scripts/board.sh` (161 lines): preamble, argument and file checks, sources, `render_text` (the listing from one records file), the `answer` dispatch, the registry loop and the footer.
- `scripts/lib/board-collect.sh` (198): `rec`, the shared readers, `feedback`, `weekly`, `collect_repo` (was `repo`), `trim`, `find_harness` (the top-level harness discovery, now a function).
- `scripts/lib/board-answer.sh` (239): `log_run` and the answer path unchanged (`nope`, `gitdir_link`, `wt_scan`, `w_check`, `behind`, `state_is`, `EDIT_AWK`, `ALLOW_AWK`, `answer`).

**Records format** (documented in `board-collect.sh`'s header): one record per NUL-ended string, fields tab-joined, type first; `head PATH`, `unreadable TEXT`, `main DAY WATCHES`, `feedback TEXT`, `weekly TEXT`, `entry ID ROUTE SLUG`, `end SHOWN`. Records are written in the order the listing shows them (entries buffered until after the weekly line, as `lines` was), so `render_text` is a straight map and a read that stops part way renders exactly what the old code had printed by then. NUL ends records because no bash string can hold one, so a slug or message holding a tab or newline cannot split a record; ID and route come from a tab split and hold no tab, so only the last field (slug, text) may hold one, and the renderer splits with parameter expansion, never `read` with an IFS (which would strip tabs). The loop appends the "stopped reading this repo" line as an `unreadable` record before rendering, so the HTML page sees it too.

Unit 3 (the HTML page) reads every `$TMP/N.rec` after the loop and renders from them; unit 2 (the answers file) calls `answer` per line from `board-answer.sh`. Not records yet: the `REGISTRY LINE N` lines and the footer facts, which the loop prints itself; unit 3 adds a registry-level record if its page needs them (out of scope here: no change to what the board prints).

Other choices, one line each:
- **Text rendering stays in board.sh**, not a fourth file: it is 20 lines, and the design note's three parts are separate functions either way.
- **Both libs are sourced on every run** (not answer's only in answer mode): one existence check covers both, and AC3 asks that the exit-2 refusal cover the new files.
- **`feedback` and `weekly` moved verbatim**, their output captured and its three-space indent stripped into the record, rather than rewritten to emit records: the moved code stays reviewable as a pure move. They ran in `||` context before (errexit off), and do in the command substitution now; they set no variable the caller reads.
- **`find_harness`**: the top-level block wrapped in a function, its scratch variables made local; it still sets `CW`, `CWKEY`, `CWWHY` and `STORED` as globals.

## No behaviour change (AC4)

- Output, exit codes, run-log lines and writes: unchanged by construction (the same code, the same order of stdout lines). stdout and stderr were already separate pipes through `scrub` (`scrub_reexec`), so a project's stderr now lands before its block rather than within it; their interleaving was never ordered.
- **One deliberate wording change:** the exit-2 refusal's parenthetical now lists all five files that must sit beside board.sh (`questions.sh, harness-feedback.py, lib/dev-cycle-read.sh, lib/board-collect.sh and lib/board-answer.sh`). The test matches only `refusing to run: PATH is missing`.
- **Tests changed** (each names where moved code now lives, the brief's allowed kind):
  - "board.sh calls no LLM and no network tool": its grep now covers the two libs as well as board.sh, since the code it guards moved there.
  - "feedback: pending failing in an unmodelled way": its copy of the script directory now copies the two new libs; without them the copy refuses with exit 2 before reading anything.
- **Tests added:** a board library missing beside the script refuses both the listing and `answer` with exit 2 and moves no ref (with a positive control: the complete copy lists); and the listing's blocks byte for byte (entry order and format, `1 open watch` / `2 open watches`, `nothing open for you`), which had no exact test and which `render_text` now produces. Both new cases pass against the original board.sh run from a copy (differential check, scratch only): the byte-for-byte case passed there, the missing-library case fails there as it must.

## Review-fix loop

Round 1 (one fresh code-review subagent, given the diff, not this doc): no red. It ran the suite against the old and new scripts with every `board` call logged, 113 calls matching except the refusal wording and commit SHAs, and injected a `check_answer` failure into both with the same bytes out. Fixed:
- A1, the stopped-read path (the parent appends a record after the child's partial ones) had no test: added "a read that stops part way…" (an injected `check_answer` exit 7; exact block, exit 1, run-log `unreadable=1`).
- A2, no exact test of main, feedback, weekly, entries in one block: added "a block's lines in order, byte for byte…"; it passes against the original script too.
- G2, file-wide SC2154 disables in the libs that covered nothing: removed. G1 (two SC2034 disables said to be inert): one is needed (shellcheck flags `IDENT` without it), so it is now scoped to the one command that assigns it.
- G4, an unknown record type would end the run before the footer and run-log line: `render_text` now names it, renders the rest, and the loop counts the project unreadable.
- G5, an unquoted glob-shaped argument in the new test: now quoted.
- Not taken: G6 (source the libs after `scrub_reexec`): moving them made shellcheck lose sight of `IDENT`'s use, and the files are the same trusted copies; G3 is the stated wording change.

## Verification

- `bats test/scripts/board.bats`: 45/45 ok after round 1 (43 before it). `scripts/run-tests.sh test/scripts/board.bats test/scripts/dev-cycle.bats`: exit 0 (board alone again after round 1: exit 0).
- `scripts/hermeticity-lint --root .`: exit 0 (152 files, no unstubbed network spawns).
- `scripts/confine-tests.sh --probe`: exit 3, first line `confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run.`, so the suites ran unconfined through `scripts/run-tests.sh` plus the lint, as the brief allows.
- `shellcheck -x -e SC1091 -s bash -S warning` on the three files: clean. `scripts/health-check.sh` on the first commit: "All checks passed." Again on 15b6e69d, after the review-fix rounds: "All checks passed." (exit 0).
- Review pass 2 (on the round-1 fixes): no red or amber; rubric at `docs/reviews/code-review-rubric-2026-11-23-board-split.md`.
