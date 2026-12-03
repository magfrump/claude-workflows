# Research: check_answer's contract as a table, one answers-file mode rule, a named file in a refused --approved

Brief: `docs/working/briefs/2026-12-03-check-answer-contract-table.md` (Unit A of `docs/working/research-2026-12-02-check-answer-follow-ups.md`, items 1, 6 and 7).
Branch: fix/check-answer-contract-table, dispatched at 2c4304e1. Policy: review (gate code: `GATE_CODE` matches `scripts/build-loop.sh` and `scripts/lib/`).
Failure-pattern grep: FP-196 (a gate message naming a path the owner then acts on), FP-199 (a path with a line break splitting a line-based record); FP-197, FP-198, FP-200 are the board's and bind Unit B, not this unit.
Failure-pattern skip: the one fix(...) commit (bd211152) rewrites a contract comment and folds a duplicated rule, with no failure behind it; review's two Incorrects came from one slip, the table's row order (A1 in the comment, fixed; A3 the same claim in bd211152's message, kept, not rewritten): a transcription slip in a comment, caught by the fact-check and now pinned by a test, not a recurring mechanism.

## Sources

Read at 2c4304e1: the follow-ups research doc (items 1, 6, 7, "For the dev cycle"); `scripts/lib/dev-cycle-read.sh` (`isanswers` 239, `main_entry` 388, `entry_why` 412, `main_file` 597, `ANSWERS_FILE_AWK` 1236, `answers_index` 1275, the `check_answer` comment 1312-1353, `answer_word` 1357, `check_answer` 1362); `scripts/build-loop.sh` (`--merge` usage text 527-600, `approval` 1884, `log_class` 2445); `test/scripts/dev-cycle.bats` (the `--check-answer` cases 873-1136, 1234-1368, 1573-1728), `test/scripts/build-loop-merge.bats` (287-330), `test/scripts/build-loop-check.bats` (1340); `test/scripts/build-loop-orchestrator.bats` 215 (log_class's answers class, which already pins an executable answers file as other); `docs/constraints.md`.

Facts that shape the plan:

- `isanswers` has two callers, `answers_index` and `log_class`; none under `scripts/lib/board-*.sh` or `rubric-check.sh` (rg), so changing its signature touches no file the brief forbids.
- `answers_index` lists `docs/human-author/` with `git ls-tree` and today refuses mode 100755 by a literal check, then lets `main_file` refuse anything else (`main_entry` answers `blob` only for 100644 and 100755, so a symlink or directory reads `notfile`).
- `log_class`'s answers class checks `RAW_NM == 100644` and, for a modify, `RAW_OM == 100644`, then `isanswers PATH`.
- The paths in check_answer's ` from PATH:LINE` come only from `ANS_ROWS`, which holds a path only after `main_file` read it, and `main_file` runs `pathform` (via `main_entry`) first: a path there has only NAMECHARS (no newline, tab, space or shell metacharacter).
- Baseline: `--check-answer` over all 384 question IDs on main 83ea6281 printed 213 keep, 37 drop, 21 done, 99 unrecognized, 3 open, 11 skip.

## Design notes

- The contract's form (item 1): the follow-ups doc already ran divergent design over four forms and picked (a), a table in the lib comment with a check that each named test exists (Path A). Nothing since changes its inputs; taken as decided.
- The test reference form (two viable options, one-line note): name each test by a unique prefix of its `@test` title in a legend under the table, the check requiring exactly one match per prefix in the file the legend line names. The other option, renaming tests to carry row numbers, churns titles the review history cites.
- `isanswers PATH [MODE]` (one-line note): MODE given and not 100644 is false, an empty MODE included (fails closed). `answers_index` names a refused executable as today and any other refused mode with `entry_why notfile`'s words, so the existing test texts stay; one wording changes, for a symlink or directory whose name `pathform` also refuses (was "not an allowed path form", now "not a regular file"): both refuse, and main has no such entry. A second wording change, found in review: a tree listing an answers-NAME twice read "the tree of the default branch could not be read" and now reads "not a regular file" when the entry is neither 100644 nor 100755 (both refuse).
- The suffix (one-line note): ` (from PATH:LINE)` goes on every `--approved` refusal whose check_answer line carried ` from `: drop, done, unrecognized, and keep under the wrong heading. open and skip lines never carry it.

## Plan

1. Tests first: a `dev-cycle.bats` case that every test the table names exists (exactly one `@test` per prefix) and every row's test label has a legend line; a `dev-cycle.bats` case for `isanswers PATH [MODE]` (100644 true, 100755, 120000, 040000 and an empty MODE false, no MODE the path rule alone); `build-loop-merge.bats` 287 extended so a drop, an unrecognized and a wrong-heading keep from an answers file each end in ` (from docs/human-author/answers-a.txt:1)`.
2. `isanswers PATH [MODE]`; `answers_index` and `log_class` call it with the mode.
3. `approval` keeps the raw line and appends the suffix; the `--merge` usage text names it.
4. Rewrite the `check_answer` comment as the table.
5. Re-run the sweep against the base lib on the same main commit and require byte-identical output.

## Pre-mortem (gate code; bypass families)

- A mode rule moved to one place that a caller then skips: a caller calls `isanswers PATH` without MODE and reads an executable or symlinked file as answers. Guard: both callers pass the mode (the new bats case checks the function; the orchestrator test at 215 checks log_class's executable, and dev-cycle.bats 1092 answers_index's); a future third caller without MODE gets the path rule alone, which the comment says.
- An empty or unset MODE read as "no mode given": `isanswers P ""` must be false. Guard: the rule keys on `$#`, and the new case asserts the empty MODE.
- A message naming a path an attacker controls (FP-196): the suffix's PATH comes from `ANS_ROWS`, filled only after `pathform`; a name with a newline or tab never reaches it (it is named unreadable in `ANS_BAD` instead, with those bytes replaced). The suffix is appended to `MERGE_WHY`, which `--merge` prints on its one refusal line; no shell re-parses it.
- A changed decision: `approval` still decides on `answer_word`'s output; the suffix is computed before the `case` but appended only to refusals (the drop, done and not-read arms, and the heading check after the `case`), and takes no part in the selection. The sweep comparison checks check_answer itself.
- The table drifting from the code: the check pins only that named tests exist, not that a row is right; the review's fact-check reads each row against the code.

## Verification

- Sweep: base lib (2c4304e1) and this branch's lib run back to back over every ID on the same main commit, `cmp` of the two outputs.
- Suites: `test/scripts/dev-cycle.bats`, `build-loop-merge.bats`, `build-loop-check.bats`, `build-loop-orchestrator.bats` (log_class); `scripts/hermeticity-lint --root .`; shellcheck on the two scripts; the health check.
- Sweep result: base lib (2c4304e1) and the branch's lib, run back to back over all 384 IDs on main 83ea6281: byte-identical (`cmp`), counts as in the baseline above. The pass 1 fact-check reproduced it independently.
- Results: the four suites pass (292 cases at bd211152); shellcheck at warning level and `scripts/hermeticity-lint --root .` pass; the health check passes on the branch (006fc160, "All checks passed."). `scripts/confine-tests.sh --probe` exits 3: "confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run.", so the suites ran unconfined with the hermeticity lint as the check.

## Review record

Rubric: `docs/reviews/code-review-rubric-2026-12-02-fix-check-answer-contract-table.md`. Each pass was a code-review run (fact-check, then the security, performance and api-consistency critics, opus); loop passes at k=1, the final confirming pass at k=3.

- Pass 1 (full branch at bd211152): 0 red; 6 amber, two Incorrects from one slip, the table's row order (the duplicate-heading row listed before the fence rows; A1 fixed in the comment, A3 the same claim in bd211152's message, kept), plus wording in the usage text and this doc. Fixed in 006fc160.
- Pass 2 (bd211152..006fc160): 0 red; 4 amber, all wording (the usage text counted refusals by position) and a missing test for the fence-before-duplicate order. Fixed in 63a58e7a.
- Final confirming pass (full branch at b2808465, fact-check k=3, no --loop-pass): 0 red; 4 amber, all wording in comments, this doc and t18's title (no behaviour finding: the 384-ID sweep, the log_class equivalence and the suffix placement were each re-run and held). Fixed in the next commit, comment and doc text only; the security and performance critics found nothing, and api-consistency's FILE:LINE placeholder note stays as chosen in pass 2.

## For the dev cycle

- Done: the contract is a 21-row table (t1-t18 legend, checked by a dev-cycle.bats case); `isanswers PATH [MODE]` holds the 100644 rule for `answers_index` and `log_class`; a refused `--approved` read from an answers file ends " (from FILE:LINE)". check_answer's output is unchanged on main.
- Left: row 11 (the answers files cannot be listed) has no test; pinning it needs a git failure injected mid-listing. Unit B (the board and rubric-check as check_answer's callers) is untouched and still waits on Q-416.
