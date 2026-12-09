# Research: post-hoc review of the test-run-resume merge (f975ba97cb2c)

Brief: `docs/working/briefs/2026-12-09-post-hoc-review-test-run-resume.md` (at 92e1dc6c). Branch `review/post-hoc-test-run-resume`.

## Question

The hand merge f975ba97cb2c (`Merge branch 'feat/test-run-resume'`) reached main outside the build loop. It added `scripts/run-tests.sh --resume`, `scripts/test-run-report.sh` and `scripts/lib/run-log.sh` (the gate's own code). The cycle digest could not read row A11 of its rubric (11 cells against a 9-cell header). Did every red and amber row of that rubric really close, and does a fresh review of the merge find anything left?

## What was checked

The three files reviewed are unchanged on main since the merge (`git log f975ba97cb2c..92e1dc6c -- scripts/lib/run-log.sh scripts/run-tests.sh scripts/test-run-report.sh test/scripts/run-tests.bats guides/test-hermeticity.md` prints nothing), so the merge's code is main's code. Line numbers below are main's at 92e1dc6c.

### Rubric rows (acceptance criterion 1)

Every red and amber row of `docs/reviews/code-review-rubric-2026-12-08-feat-test-run-resume.md` reads Fixed. Each fix checked against main:

| Row | Fix in place on main (file:line) |
|---|---|
| R1 TERM advice | `scripts/test-run-report.sh:138` advises a TERM to the process group and says a TERM to bats alone leaves the run and lock alive; `test/scripts/run-tests.bats:537-540` (kill_hung_run comment) |
| R2 garbled names | no decoder left (`run_log_decode` absent); the report encodes each test's real name and matches it, `scripts/lib/run-log.sh:92-117`, `scripts/test-run-report.sh:122-133` |
| R3 empty prev-log fold | `scripts/lib/run-log.sh:30-34` splits inputs by `FILENAME == ARGV[1]`, not `NR == FNR` |
| R4 two decisions | one verdict, `run_log_verdict` `scripts/lib/run-log.sh:75-81`, used by `scripts/test-run-report.sh:74` and `scripts/run-tests.sh:315` |
| A1 resume path check | `scripts/run-tests.sh:342` runs each last-run file through `test_file_path` (must resolve under `test/`) |
| A2 rules coded twice | both read `run_log_results` (`scripts/lib/run-log.sh:52-60`; `scripts/run-tests.sh:314`; `scripts/test-run-report.sh:64`) |
| A3 fold depends on no pruning | the dependency is stated (`scripts/run-tests.sh:84-90`, "none is pruned"), and a broken chain is refused: `unresolved` verdict, `scripts/lib/run-log.sh:78`, `scripts/run-tests.sh:319-322` |
| A4, A5 fold wording | the "changes no outcome" and "holds every test's result" sentences are gone (`rg` finds neither); `scripts/run-tests.sh:84-90` |
| A6 run_log_newest wording | `scripts/lib/run-log.sh:10-13` |
| A7 carry-over wording | `scripts/lib/run-log.sh:5-8`, `:19-21` |
| A8 "about 5 s" | the report's per-file `bats --count` and its "About 5 s" are gone; report header `scripts/test-run-report.sh:14-16` (the runner's own older "about 5 s" for its single count, `scripts/run-tests.sh:69`, is another subject) |
| A9 exit 2 | `scripts/test-run-report.sh:18-19` |
| A10 kill_hung_run comment | `test/scripts/run-tests.bats:537-540` ("with <args>") |
| A11 leaf-kill advice | `scripts/test-run-report.sh:138` "recording it as the test returns (usually failed)"; same in the Q-429 entry |
| A12 2481 vs 2435 | a record, not code: corrected in d4f0ae69's body ("The fast suite is 1..2435") |
| A13 comment test form, count ERE | `scripts/lib/run-log.sh:86-87` (both patterns, `(.*)$` tail) |
| A14 "one reader" | `--failed`'s file pick reads `run_log_results`, `scripts/run-tests.sh:466-467` |
| A15 last-run parsed at six sites | `run_log_field` / `run_log_files`, `scripts/lib/run-log.sh:65-66`; no other `sed '1,2d'` or `s/^expected=` in `scripts/` |
| A16, A21 stale text | guide `guides/test-hermeticity.md:144` (pipe into `tail` only; report and `--resume` named) |
| A17 bare --resume | `scripts/test-run-report.sh:138`, `:140` ("under the same wrapper") |
| A18 unresolved before partial | `scripts/lib/run-log.sh:78-79` |
| A19 setup_file cause | `scripts/test-run-report.sh:77`, `:140` |
| A20 count guard | `RUN_LOG_COUNT_RE`, `scripts/lib/run-log.sh:74`, used at `:79` and `scripts/test-run-report.sh:76`, `:83` |
| A22 sed key | every `run_log_field` caller passes a literal (`expected`, `prev-log`); comment `scripts/lib/run-log.sh:63-64` |
| A23 unwritable .bats/ | `scripts/run-tests.sh:43`, `:97`, `:282`, `:285` |
| A24 unresolved wording | `scripts/run-tests.sh:88-90` |

The rubric's parser now reads all 28 rows as fixed (`rubric_parse` in `scripts/lib/rubric-check.sh`, run on the corrected file: every row `fixed`, `runs ok 3, 3, 3, 3, 3`).

Test baseline before any change: `scripts/run-tests.sh test/scripts/run-tests.bats test/skills/eval-helpers-gating.bats`, exit 0, 48 tests, 0 not ok.

### Row A11 (acceptance criterion 2)

Cause: the Finding cell holds the code span `` `|| true` ``, whose two pipes split the row into 11 cells. `rubric-check.sh`'s `cells` turns `\|` into `/` before splitting, so escaping them as `\|\| true` keeps the row at 9 cells and GitHub Markdown renders it as `|| true`. No verdict or claim changed; a dated correction line sits under the rubric. Commit 8289e352.

### Review pass (acceptance criterion 3)

One `/code-review --loop-pass --range f975ba97cb2c^1..f975ba97cb2c` pass at 8289e352, limited to the merge's code and prose (the `docs/reviews/*` files it carried are the earlier review's records). Rubric: `docs/reviews/code-review-rubric-2026-12-09-review-post-hoc-test-run-resume.md`. Fact-check k=1 (35 claim sections, its header says 33: 32 Verified, most executed against bats 1.8.2's source and hermetic runs; 1 Mostly accurate; 2 Unverifiable, both host results) and all five critics (security, performance, api-consistency, architecture, tech-debt-triage).

- Red: none. Nothing to fix, so no code or test changed on this branch.
- Amber, recorded with a revisit trigger (the brief says to record ambers):
  - A1: the `--resume` help (`scripts/run-tests.sh:39-40`) says it runs only tests with no result; a test whose only line is an unresolved `status-filtered failed` line is counted as a pass yet re-run by bats. Needs a log deleted by hand; costs one re-run of a passed test. Goes with the deferred C21 change of the 2026-12-08 rubric.
  - A2: `GATE_CODE` (`scripts/lib/dev-cycle-read.sh:1063`) covers all of `scripts/lib/`, so `run-log.sh`, which no gate uses, counts as gate code: its fixes are refused self-merge and the image check counts it as gate drift. At least four other libraries already share the mismatch (`log-format.sh`, `md-utils.sh`, `skill-paths.sh`, `preflight.sh`; eight if `board.sh` is not gate code). A choice for the cycle (move the file, or narrow GATE_CODE, an enforcement-file change); outside this brief.
- Green: 16 rows (help wording, banners, a path join with no basename check that only a hand edit reaches, unpinned bats version, `run-tests.sh` past 500 lines, the report at 4.87 s against C17's 2.4 s).

### Final confirming pass

`/code-review` without `--loop-pass` over `main...HEAD` at f70d17e1: k=3 fact-check (`docs/reviews/code-fact-check-report-2026-12-09-post-hoc-test-run-resume-final.md`), 0 Incorrect, 3 Mostly accurate, all wording in this doc and the rubric: the pass-1 claim count, the GitHub rendering sentence and the count of other libraries under `scripts/lib/` no gate uses. Fixed in this doc and the rubric in the closing commit; f70d17e1's body keeps "33 claims" (history is not rewritten). Security, performance and api-consistency were skipped (docs-only diff), and tech-debt-triage was not dispatched (review records, no code).

### Tests and docs (acceptance criteria 4, 5)

No test or script changed, so no confined run was needed; the touched-suite run above (`test/scripts/run-tests.bats`, `test/skills/eval-helpers-gating.bats`, exit 0, 48 ok) is the test record. No fix changes behaviour, so no doc change was needed (usage text and `guides/test-hermeticity.md` unchanged).

### Fixed on this branch

Only row A11 of the 2026-12-08 rubric (8289e352).

Failure-pattern skip: no fix(...) commit on this branch; the only correction is a table escape in a review record.

## Design choices

None with three or more viable options. One-line notes:
- A11 fix: escape the pipes (the parser's own convention, `cells` in `scripts/lib/rubric-check.sh:115`) over rewording the cell, which would change the claim's text.
- Review scope: the merge's code and prose (`scripts/`, `test/`, the guide, the Q-429 hunk); the merge's `docs/reviews/*` files are records of the earlier review, read as context only.

## Gotchas

- Failure-pattern grep: FP-102
  - FP-102 (resume predicate in a different harness, the cross-model sweep) matched only on the word "resume"; it is unrelated to the test runner's `--resume`.
