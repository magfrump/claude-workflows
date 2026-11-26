# API Consistency Review — branch `work` (`board.sh answer-file`)

Commit: e69bb568
**Scope:** `git diff main...HEAD` (ad2dcd30..e69bb568), 6 files, in the clone `scratchpad/q377/target-skill`
**Date:** 2026-11-25
**Based on:** the merged Stage 1 code-fact-check report (`skill-out/code-fact-check-report.md`, summarised in `shared-block-stage2.md`)

## Baseline Conventions

I read `scripts/board.sh` (whole file), `scripts/lib/board-answer.sh` (`log_run`, `nope`, `project_line`, `run_answer`, `answer`, through to its final `exit 0` at :274), the new `scripts/lib/board-answer-file.sh`, `guides/cross-project-board.md`, and these siblings for the CLI baseline: `scripts/questions.sh` (subcommand dispatch :931-937, `--since`/`--until` :848-849), `scripts/archive-working-docs.sh` (:26-35), `scripts/run-tests.sh` (:140-156), `scripts/confine-tests.sh` (:64-65), `scripts/cross-model-review.py` (argparse `--dry-run` :418), and `scripts/lib/dev-cycle-read.sh` (answers-file reader, :1210-1370).

- **Subcommands.** Bare lowercase words, hyphenated when compound: `questions.sh init|check|index|archive|migrate|next-id|open`, `harness-feedback.py init|next-id|check|pending`, `board.sh answer`.
- **Flags.** GNU-style long flags, parsed by a loop over every argument so position does not matter: `archive-working-docs.sh` takes `-n|--dry-run` anywhere; `run-tests.sh`, `confine-tests.sh`, `flag-removal-candidates.sh` use `case` loops; `cross-model-review.py` uses argparse. `--dry-run` is the established spelling (two scripts), with `-n` as its short form in one.
- **board.sh output vocabulary.** `NOT WRITTEN to PROJ: REASON` + `Paste this into that repo's session instead:` + the line (`nope`); `WRITTEN to P: SLUG on MAIN at SHA` + the line; refusals are `board: refusing to run: …` on stderr with exit 2; footers end `; exit N`; plurals are computed (`project%s`, `watch%s`).
- **Exit codes.** 0 / 1 / 3 / 2 as documented in `board.sh:24-30` and the guide's exit list; 2 always means "refused before reading any repo".
- **Run log.** `~/.local/state/claude-board/runs.log`, one line per run: the listing writes `projects=N open=N unreadable=N exit=N` (`board.sh:172`), `answer` writes `answer Q-NNN written|printed` (`log_run`).
- **The term "answers file".** Already a defined term in this codebase: the owner's `docs/human-author/answers-NAME` files that `check_answer` reads (`dev-cycle-read.sh:1217-1222`, `build-loop.sh:194`, `dev-cycle.sh:75`), and `answer` names it in a refusal (`board-answer.sh:211`).

## Name-Pattern Audit

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `answer-file` | subcommand | `answer`, `next-id`, `archive` | `scripts/board.sh:56`, `scripts/questions.sh:931-937` | Consistent — lowercase, hyphenated compound like `next-id`; groups with `answer` |
| `--dry-run` | flag | `-n\|--dry-run`, `--dry-run` | `scripts/archive-working-docs.sh:31`, `scripts/cross-model-review.py:418` | Spelling consistent; position-only parsing is not (F2) |
| "answers file" (the saved listing) | user-facing term | "the owner's answers file" (`docs/human-author/answers-NAME`) | `scripts/lib/dev-cycle-read.sh:1217`, `scripts/lib/board-answer.sh:211` | Inconsistent — same term, different artifact (F3) |
| `WOULD WRITE to P: SLUG on MAIN[, in place in R]` | output line | `WRITTEN to …`, `NOT WRITTEN to …` | `scripts/lib/board-answer.sh:24,269` | Consistent — same `VERB to TARGET:` shape, line to be written below it |
| `IGNORED LINE N: …` | output line | `REGISTRY LINE N: WHY: LINE` | `scripts/board.sh:148` | Consistent — same upper-case `… LINE N:` prefix |
| `W written, N not written, I ignored line(s); exit X` | footer | `N projects, N open for you, N unreadable or refused; exit N` | `scripts/board.sh:177-178` | Consistent — counts, computed plural, `; exit N` |
| `--dry-run, nothing written: …; exit X` | footer | same | `scripts/board.sh:177` | Consistent |
| `answer-file written=W not=N ignored=I exit=X` | run-log line | `projects=… exit=…`, `answer Q-NNN written` | `scripts/board.sh:172`, `scripts/lib/board-answer.sh:25,273` | Consistent — mode word like `answer`, key=value like the listing; `not=` is terse but readable |
| `board: FILE holds no answered line (…)` | message | `board: the registry REG lists no project` (stdout) | `scripts/board.sh:176` | Consistent — the closest analog also goes to stdout |
| `refusing to run: FILE is not a readable file` | refusal | `refusing to run: … is missing` | `scripts/board.sh:54,59-60` | Consistent — prefix, stderr, exit 2 |
| `NOT WRITTEN … slug differs: …` | refusal reason | other `nope` reasons | `scripts/lib/board-answer.sh:188-254` | Consistent — goes through `nope`, so it carries the paste line |
| `NOT WRITTEN … answered more than once … (lines A and B)` | refusal | `nope` | `scripts/lib/board-answer.sh:24` | Deliberate deviation (no paste line; research doc says why) — see F5 on its run-log side |
| `run_answer`, `project_line` | internal functions | `answer`, `nope`, `log_run`, `read_main` | `scripts/lib/board-answer.sh` | Consistent — snake_case verb/noun; internal, not consumer surface |
| `board_line`, `entry_line`, `answer_file` | internal functions | `render_text`, `collect_repo`, `open_rows` | `scripts/board.sh:110`, `scripts/lib/board-collect.sh` | Consistent |
| `DRY`, `WANT_SLUG`, `AFILE`, `AFILE_LIB` | globals | `IDENT`, `REG`, `TMP`, `ANSWER`, `COLLECT` | `scripts/board.sh:46-51,91,102` | Consistent — upper-case bare globals; not inherited from the environment (reset at `board.sh:73`) |

## Findings

#### F1. The documented exit-code and footer contract of `answer-file` does not hold on `run_answer`'s "stopped before moving main" path

**Severity:** Inconsistent
**Location:** `scripts/lib/board-answer.sh:176-181`
**Evidence:**
> `  set +e; ( set -e; answer ); rc=$?; set -e`
> `    ( nope "the board stopped (exit $rc) before moving $PROJ's main" ); return 1`
**Move:** 3 (consumer contract)
**Confidence:** High
**Legibility-target:** for-orchestrator-synthesis

The guide (`guides/cross-project-board.md:120-136`) promises a footer on every run, one `answer-file` run-log line, and exit "3 … whatever else happened". `run_answer` re-enables errexit at :176 before the `( nope … )` subshell at :181, so when `answer` stops with an exit above 1 before main moves, the subshell's exit 1 ends the whole process: the remaining lines never run, no footer or `answer-file` log line appears, and an earlier exit 3 is reported as 1. Reproduction of the mechanism (10 lines or fewer): `bash -c 'f(){ local - rc; set +e; ( set -e; exit 2 ); rc=$?; set -e; if [[ $rc -gt 1 ]]; then ( exit 1 ); return 1; fi; }; set +e; f; echo "after f rc=$?"'` prints nothing and exits 1 (run here). The single `answer` mode is unaffected (it exits 1 either way, as at base). This is the fact-check's escalation E1; I file it only for its contract side, so the orchestrator can merge it with the correctness critics' finding.

**Recommendation:** Make that path `nope`'s output without errexit (for example `( nope … ) || true; return 1`, or `set +e` before it), and add the missing test the fact-check names (an `answer` that exits >1 unmoved inside `answer-file`, followed by a line that still runs).

#### F2. `--dry-run` is accepted only as the last argument, unlike every other flag-taking script here

**Severity:** Minor
**Location:** `scripts/board.sh:56-57`
**Evidence:**
> `[[ $# -eq 0 || ( $# -eq 4 && "$1" == answer ) || ( "$1" == answer-file && ( $# -eq 2 || ( $# -eq 3 && "$3" == --dry-run ) ) ) ]] \`
**Move:** 2 (naming/CLI form against the grain)
**Confidence:** High
**Legibility-target:** for-author

Precedent: position-free flag parsing (a `case` loop over every argument, `-n|--dry-run`) used in `scripts/archive-working-docs.sh:29-35`, `scripts/run-tests.sh:140-156`, `scripts/confine-tests.sh:64-65`, `scripts/cross-model-review.py:418` (argparse)

`board.sh answer-file --dry-run FILE` is refused with the usage line (exit 2), and `-n` is not accepted. Nothing is written in that case, so the cost is one retry, but an owner who knows `archive-working-docs.sh -n` or habitually puts flags first gets a refusal that looks like a typo in the file name. The usage text does show the order, which keeps this Minor.

**Recommendation:** Accept `--dry-run` in either position after `answer-file` (two extra arms in the guard, and pick FILE as the non-flag argument); `-n` is optional. If the fixed order is kept on purpose, say so in the guide's `answer-file` block.

#### F3. "Answers file" now names two different things, and `answer`'s refusals use the old meaning inside an `answer-file` run

**Severity:** Minor
**Location:** `scripts/board.sh:70`, `guides/cross-project-board.md:5,62`
**Evidence:**
> `# The answers file by its real path, before the cd below. DRY and WANT_SLUG` (`scripts/board.sh:70`)
> `(or an answers file that is not a readable file)` (`guides/cross-project-board.md:62`)
> `    *" $QID from "*) nope "$QID is already answered by the owner's answers file ${r#* from } on $MAIN" ;;` (`scripts/lib/board-answer.sh:211`)
**Move:** 2 (naming)
**Confidence:** High
**Legibility-target:** for-author

Precedent: "answers file" = the owner's `docs/human-author/answers-NAME` files read by `check_answer`, used in `scripts/lib/dev-cycle-read.sh:1217-1222,1352`, `scripts/build-loop.sh:194,1743`, `scripts/dev-cycle.sh:75`, `scripts/lib/board-answer.sh:211`

The branch calls the saved, edited listing "an answers file" (and its design doc is `…-answers-file.md`). In an `answer-file` run, a line for an entry the owner already answered in a `docs/human-author/answers-*.txt` prints `NOT WRITTEN to alpha: Q-012 is already answered by the owner's answers file docs/human-author/answers-11-24-26.txt on main`, right after the owner ran the command on `~/answers.txt`; `skip …: …, so no answers file is read` (`dev-cycle-read.sh:1352`) can surface the same way through `nope "${r#skip }"`. The two files differ in format and route (one is read by the dev cycle on main, the other is consumed on the host), so sharing the noun invites "which file does it mean?". The surface the owner types, `answer-file`, is fine; the prose term is the issue.

**Recommendation:** Use a distinct noun in the new prose and comments ("the saved listing" / "a board answers sheet" / "the FILE"), leaving "answers file" to `docs/human-author/answers-NAME`. No code-path change is needed.

#### F4. `board.sh`'s header still says exit 3 is "answer only" and that each run writes one log line

**Severity:** Minor
**Location:** `scripts/board.sh:23-28`
**Evidence:**
> `# Run log: one line per run appended to ~/.local/state/claude-board/runs.log.`
> `# the run log not written (answer: not written, and the line to paste printed`
> `# with the reason); 3 (answer only) written to main, but the checkout with`
**Move:** 3 (documentation drift)
**Confidence:** High
**Legibility-target:** for-author

The usage block two lines up (:18-19) adds `answer-file … exit 3 > 1 > 0 as answer's`, and the guide was updated to "`3` (`answer` and `answer-file` only)" (guide :63), but the header's exit list kept "(answer only)" (fact-check Claim 33, Stale ×3), and "one line per run" is now false for `answer-file`, which appends one line per answered entry plus its own `answer-file` line. Likewise `board-answer.sh:2-6` still says "board.sh runs answer in a subshell and maps its exit" (Claim 46, Stale), which `run_answer` now does inside the lib. Readers of the script header (the place the repo's scripts document their contract) get the pre-branch contract.

**Recommendation:** Update `board.sh:23-30` to name `answer-file` beside `answer` for exit 3 and the run log, and `board-answer.sh:2-6` to say `run_answer` holds the subshell and mapping.

#### F5. A duplicate refusal leaves no per-answer run-log line, unlike every other `NOT WRITTEN`

**Severity:** Informational
**Location:** `scripts/lib/board-answer-file.sh:69-72`
**Evidence:**
> `      printf 'NOT WRITTEN to %s: %s is answered more than once in this file (lines %s), so none of them is written\n' "$PROJ" "$QID" "$lines"`
> `      nw=$((nw + 1)); continue`
**Move:** 7 (asymmetry)
**Confidence:** High
**Legibility-target:** for-author

Every other `NOT WRITTEN` goes through `nope`, which appends `answer Q-NNN printed` (`board-answer.sh:25`); the duplicate branch prints its own line and appends nothing, so the run log shows `answer-file … not=2` with no per-entry lines explaining which. Dropping the paste line is deliberate and documented (research doc :30); the log asymmetry is not mentioned. The guide's "one `answer-file` line beside each answer's own" (:120) is accurate only if a duplicate is not counted as "an answer".

**Recommendation:** Either log `answer Q-NNN duplicate` (the same `answer Q-NNN <state>` shape) for each refused line, or say in the guide that duplicates appear only in the summary line.

#### F6. A dry run's `NOT WRITTEN` lines still say "Paste this into that repo's session instead"

**Severity:** Informational
**Location:** `scripts/lib/board-answer.sh:24`
**Evidence:**
> `  printf 'NOT WRITTEN to %s: %s\nPaste this into that repo'"'"'s session instead:\n%s\n' "$PROJ" "$1" "$LINE"`
**Move:** 7 (asymmetry within a mode)
**Confidence:** Medium
**Legibility-target:** for-author

Under `--dry-run` the per-line verdict is `WOULD WRITE` for passes but the unchanged `NOT WRITTEN … Paste this …` for refusals, while the dry-run footer switches to "would be written, … would not" (`board-answer-file.sh:87`). The guide does promise "every check" and the real verdicts, so the refusal wording is defensible; the paste instruction is the odd part, since a dry run is the moment the owner is meant to fix the file and re-run, not paste.

**Recommendation:** Optional: on `DRY`, omit the paste line (or replace it with "fix the line and run again"). Leaving it is acceptable if the guide notes it.

## What Looks Good

- The subcommand name `answer-file` and the `--dry-run` spelling match existing names (`next-id`; `--dry-run` in two scripts). `[unverified — submitted as claim]` `scripts/board.sh:56`.
- Every new output line reuses an existing shape: `WOULD WRITE to` beside `WRITTEN to`/`NOT WRITTEN to`, `IGNORED LINE N:` beside `REGISTRY LINE N:`, the footer's `; exit N` and computed plural. `[unverified — submitted as claim]` `scripts/lib/board-answer.sh:238`, `scripts/lib/board-answer-file.sh:57-58,87-91`.
- Exit 2 keeps its one meaning (refused before reading any repo): bad arguments and an unreadable FILE are both refused before `cd /` and before any git call. `route: code-fact-check` (Claim 16 covers it) `scripts/board.sh:56-58,74-78`.
- The single-answer form is backward compatible: same argv, same Q-ID check (now `$# -ne 4 ||`, equivalent for the 4-arg form), same exits, same messages; `DRY` and `WANT_SLUG` are reset in `board.sh` so an inherited value cannot turn a single answer into a dry run or a slug check. Only the usage string changed, and its one consumer (`test/scripts/board.bats:150`) was updated. `[unverified — submitted as claim]` `scripts/board.sh:58,73,129-133`.
- Every answered line goes through `answer`'s own checks and `nope`, so refusal wording stays uniform with the single answer (one write path). `route: code-fact-check` (Claims 36-37, Mostly accurate) `scripts/lib/board-answer-file.sh:73-75`.
- A run-log append failure in `answer-file` warns on stderr and keeps the exit, matching `answer`'s documented "written, even if the run log then fails" rather than the listing's exit 1. `[unverified — submitted as claim]` `scripts/lib/board-answer-file.sh:90`.

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| F1 | Exit/footer contract broken on the "stopped before moving main" path (E1) | Inconsistent | `scripts/lib/board-answer.sh:176-181` | High |
| F2 | `--dry-run` only accepted last; no `-n` | Minor | `scripts/board.sh:56-57` | High |
| F3 | "answers file" reused for a different artifact | Minor | `scripts/board.sh:70`, `guides/cross-project-board.md:5,62` | High |
| F4 | Script headers keep the pre-branch exit/run-log contract | Minor | `scripts/board.sh:23-28`, `scripts/lib/board-answer.sh:2-6` | High |
| F5 | Duplicate refusal writes no per-answer log line | Informational | `scripts/lib/board-answer-file.sh:69-72` | High |
| F6 | Dry run still prints the paste instruction | Informational | `scripts/lib/board-answer.sh:24` | Medium |

## Overall Assessment

The new surface is consistent with the board's existing conventions: the subcommand name, flag spelling, output lines, footer, run-log line and exit-2 refusals all reuse established shapes, and the single-answer form is unchanged for its callers. The one contract-level problem is F1, the errexit path in `run_answer` that makes the documented `3 > 1 > 0` exit, footer and run-log line untrue when `answer` stops abnormally; it is a small fix plus one test, and other critics are likely to report it from the correctness side. The rest (flag position, the "answers file" term, stale script headers, two logging/wording asymmetries) are fixable in place without changing behaviour for existing consumers.

## Goal-Alignment Note
- Success criterion (restated verbatim): A markdown report saved to /tmp/claude-1000/-workspace/99be37fe-f3b3-40e0-9c02-7906117fda32/scratchpad/q377/skill-out/api-consistency-review-2026-11-25.md, structured per the api-consistency-reviewer skill.
- Answered: yes — CLI forms, flags, exit codes, printed lines and run-log lines audited against sibling scripts; six findings.
- Out of scope: parser edge cases (fact-check E2, silent skip of `slug[2]`) and the errexit defect's correctness side, left to the correctness and security critics; `install.sh` packaging (not in the diff).
- Escalate: F1 duplicates fact-check E1; merge with the correctness critics' finding rather than counting twice.
- Decisions I made: treated the "answers file" term as consumer surface because it reaches the owner through printed refusals; rated F1 Inconsistent (contract) and not Breaking, since single-answer callers are unaffected and the mode is new.
