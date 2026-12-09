# API Consistency Review — post-hoc review of hand merge f975ba97cb2c (test-run resume), pass 1

**Scope:** `git diff f975ba97cb2c^1 f975ba97cb2c -- scripts test guides docs/working/questions.md`. This covers the CLI surface of `scripts/run-tests.sh --resume`, the flags, exit codes and messages of `scripts/test-run-report.sh`, the function interface of `scripts/lib/run-log.sh`, `guides/test-hermeticity.md`, and the Q-429 hunk. These files are unchanged on HEAD (8289e352). Line numbers are at HEAD.
**Date:** 2026-12-09
**Based on:** docs/reviews/code-fact-check-report-2026-12-09-post-hoc-test-run-resume-p1.md (k=1; 33 claims: 30 Verified, 1 Mostly accurate, 2 Unverifiable)
**Context only, not re-filed:** rubric docs/reviews/code-review-rubric-2026-12-08-feat-test-run-resume.md (A1-A24 and C1-C23) and the considered overrides in the brief (unknown-flag exit 1, C12, C19, C21, C22, report per-file totals).

## Baseline Conventions

- **Runner flag grammar** (`scripts/run-tests.sh:25-58`, before the merge): long flags only. The mode flags are adjectives (`--fast`, `--slow`, `--all`, `--failed`), plus `--jobs N`. A flag combination that is not allowed is a usage error: exit 2, with a one-line reason and then `usage` on stderr (`:199-203`, existing `--failed` rule). An unknown flag exits 1 (predates the merge; considered override).
- **Runner messages for a mode:** they start with the mode flag and no `ERROR:` (`--failed: no recorded run …`, `--failed: the last run (…) recorded …`). Infrastructure failures start with `ERROR:` (`ERROR: no such test file`, `ERROR: --failed: cannot write the run log`). Warnings start with `WARNING:` and go to stderr. A "nothing to do" outcome goes to stdout and exits 0 (`--failed: no failed tests … nothing to re-run`, `:477-478`).
- **Banners:** one `=== … ===` line per mode, then the file list (`:487-497`).
- **Help:** `-h|--help` prints the header comment block and exits 0. Sibling scripts do the same (`scripts/confine-tests.sh:67-72`, `scripts/live-verify-trailer-scan.sh:85`). A bad argument to a sibling script names the argument (`confine-tests: unknown flag: $1`, `scripts/confine-tests.sh:75`; `Unknown option: $arg`, `scripts/skill-usage-report.sh:29`; `Unknown flag: $1`, `scripts/run-tests.sh:181`).
- **Exit codes in this repo's scripts:** 0 means ok or nothing to do, 1 means a refused or failed state, 2 means usage (`confine-tests.sh:77`, `board.sh:64`, `live-verify-trailer-scan.sh:83`).
- **Shell lib interface** (`scripts/lib/*.sh`): every function in a file shares a snake_case prefix (`rt_*` in runtime-log.sh, `mig_*`/`conv_*` in migrations.sh, `rubric_*` in rubric-check.sh). Positional args, results on stdout. Lib globals use the uppercase form of the prefix, and callers use the same prefix for their own globals (`RT_LOG` in `runtime-log.sh:20`, `RT_SHOWN` in `board.sh:155`).
- **Report scripts:** named `<noun>-report.sh` (`scripts/skill-usage-report.sh`).

## Name-Pattern Audit

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `--resume` | CLI flag | `--failed`, `--all`; `claude --resume` (the CLI's resume of a stopped session) | `scripts/run-tests.sh:29-38`; `test/install-host.bats:932` | Consistent. It is a verb among adjectives, but it means what operators already know from `claude --resume`. Its exclusivity rules and exit 2 mirror `--failed` |
| `scripts/test-run-report.sh` | script | `skill-usage-report.sh`, `run-tests.sh` | `scripts/*-report.sh` | Consistent (`<noun>-report.sh`) |
| `scripts/lib/run-log.sh` | lib file | `runtime-log.sh`, `log-format.sh` | `scripts/lib/*.sh` | Consistent. It is a near-name of `runtime-log.sh`, which the header disambiguates (C4, fixed) |
| `run_log_newest`, `run_log_folded`, `run_log_results`, `run_log_field`, `run_log_files`, `run_log_verdict`, `run_log_count`, `run_log_names`, `run_log_encode` | lib functions | `rt_open`/`rt_section`, `mig`/`conv_check`, `rubric_parse`/`rubric_lines` | `scripts/lib/{runtime-log,migrations,rubric-check}.sh` | Consistent: one shared file prefix, snake_case, positional args, stdout. Exception: `run_log_encode <name> <var>` returns through an out-variable (`printf -v "$2"`, `run-log.sh:116`), the first lib function to do so (none found in `scripts/lib/`). Its only caller is `run_log_names`, and it avoids a subshell per name (C17). Acceptable as internal |
| `RUN_LOG_COUNT_RE`, `RUN_LOG_TEST_RE`, `RUN_LOG_TEST_RE_COMMENT` | lib globals | `RT_LOG`, `RT_PINS`; caller `RUN_LOG_DIR`, `RUN_LOG_ANCHOR` | `scripts/lib/runtime-log.sh:20-21`; `scripts/board.sh:155` | Consistent. Lib and caller share the prefix as `RT_*` does |
| verdicts `partial` / `unresolved` / `complete` | enum (stdout of `run_log_verdict`) | report label `ended` / `in progress` / `stopped before its end…` | `scripts/test-run-report.sh:75-78` | New category, with no existing enum in `scripts/lib/` (`none — searched scripts/lib/*.sh`). The report's labels are display text, not the same enum (C21, deferred) |
| `test_file_path` | runner-internal function | `newest_log`, `collect_tests` | `scripts/run-tests.sh:266, 357` | Consistent (bare snake_case, like the runner's other helpers) |
| `.bats/last-run` keys `expected=`, `prev-log=` | file format | unchanged | `scripts/run-tests.sh:528-532` | No new names; now read only through `run_log_field`/`run_log_files` (A15) |

## Findings

#### 1. `--failed`'s help entry still lists only the pre-merge refusals; the new "lost earlier result" refusal is documented under `--resume` only

**Severity:** Minor
**Location:** `scripts/run-tests.sh:35-38` (the `--failed` help), against `:41-43` (the `--resume` help) and `:319-321` (the shared refusal)
**Move:** 3 (documentation drift), 7 (asymmetry)
**Confidence:** High
**Legibility-target:** for-author

Evidence, `--failed` help (unchanged by the merge):
```
#             Exits 1 when no run is recorded or the last run's log does not
#             hold a result for every test it selected (see "Run logs"); 0
```
`--resume` help (added by the merge):
```
#             flag, FILE or --failed (exit 2). Exit 1: no run or log of its
#             own, a last-run file outside test/ or none left, a lost earlier
#             result (see "Resumed logs"), or .bats/ unwritable; 0 when nothing
```
Behaviour (new in the merge; it applies to both modes):
```
  if [[ "$verdict" == unresolved ]]; then
    echo "$mode_flag: the last run ($last_log) holds $unresolved test(s) a --resume skipped whose earlier result is in no remaining log; run the full selection without $mode_flag" >&2
    exit 1
  fi
```
Before the merge, `--failed` exited 1 only for "no run" or a short count. The merge gave it a third refusal: a log whose count is complete but which holds an unresolved `status-filtered missed` line. "Run logs" (`:72-73`) counts a status-filtered line as a result ("holds a result (passed, failed or status-filtered)"). So by its own entry, `--failed` accepts that log. The `--resume` entry names the case and points to "Resumed logs". The `--failed` entry does not. The full `--help` text does carry the rule in "Resumed logs" (`:88-90`: "--failed and --resume refuse that log"), so a reader who reads the whole header finds it. Only the per-flag exit list is incomplete. That list is also the place the `--resume` entry teaches readers to look.

**Recommendation:** Add "or a lost earlier result (see "Resumed logs")" to the `--failed` entry's exit-1 sentence, so the two entries list the same shared refusal.

#### 2. `--resume` on a run whose files are now all report-gated announces a resume, runs nothing, exits 0, and names a category the mode does not take; the report then keeps advising `--resume`

**Severity:** Informational
**Location:** `scripts/run-tests.sh:352, 482-485`; `scripts/test-run-report.sh:139-140`
**Move:** 4 (error/message consistency)
**Confidence:** High (executed)
**Legibility-target:** for-author

Evidence (code):
```
    echo "=== Resuming $last_log: $recorded of ${expected:-?} tests recorded; running the rest ==="
```
```
if [[ -z "$matched" ]]; then
  echo "No runnable test files after report-gating for category: $category"
  exit 0
fi
```
Executed in a hermetic copy (`/tmp/tmp.UhaCgjNUD4/2026-12-09-post-hoc-review-test-run-resume/api/p1.*`). `last-run` named one `# @needs-reports alpha` suite, the log held 1 of its 2 tests, and alpha's `output/` was then removed:
```
=== Resuming 2026-12-09-000000.log: 1 of 2 tests recorded; running the rest ===
=== NOT RUN: 1 report-dependent suite(s) — no generated reports for their skill ===
  gated.bats [alpha]
...
No runnable test files after report-gating for category: all
exit=0
```
After that, `scripts/test-run-report.sh` still ends with `Next: scripts/run-tests.sh --resume runs the tests without a result … If a resume adds no result, a setup_file failed or a file did not parse`. That repeats the same no-op loop and gives the wrong cause. `--resume` rejects every category flag (`:194-197`), so "for category: all" names an input the operator never gave. This is related to C19(a), but not the same: C19(a) is the report advising `--resume` where the runner then exits 1 "with its own clear message". Here the runner exits 0, and its message names neither the mode nor the cause. To reach it, the committed reports of a gated skill must be removed between the stopped run and the resume. That is a deliberate act, and the NOT RUN block above the message names the suite. No wrong test result follows.

**Recommendation:** Optional. Word the gating message by mode (for example, "--resume: every remaining file is report-gated now; nothing to run"), or leave it as is and record it alongside C19.

#### 3. `--resume` prints two `===` banners where every other mode prints one

**Severity:** Informational
**Location:** `scripts/run-tests.sh:352` and `:489-490`
**Move:** 7 (asymmetry across modes)
**Confidence:** High (executed)
**Legibility-target:** for-author

Evidence (code): `:352` `echo "=== Resuming $last_log: $recorded of ${expected:-?} tests recorded; running the rest ==="`, then `:489-490` `elif [[ "$resume" == true ]]; then` / `echo "=== Running the rest of the last run ==="`. Executed output on a runnable fixture:
```
=== Resuming 2026-12-09-000000.log: 1 of 2 tests recorded; running the rest ===
=== Running the rest of the last run ===
  plain.bats
```
`--failed` prints one banner (`:488` `=== Re-running failed $category tests ===`), and so does a plain run (`:492`). The second banner adds nothing to the first. This is separate from C22, which covers the file list under the banner, not the doubled header. It is cosmetic. The test asserts only the first line (`test/scripts/run-tests.bats:580`).

**Recommendation:** Optional. Drop the `:490` banner and let the `:352` line head the file list, or keep both. No consumer parses either.

#### 4. The `--resume` help, its banner and the report count an unresolved `status-filtered failed` line as "recorded", but bats' `missed` filter re-runs that test (fact-check Claim 13a, carried)

**Severity:** Informational
**Location:** `scripts/run-tests.sh:39-40, 316-317, 352`; `scripts/test-run-report.sh:68-69`
**Move:** 3 (contract vs behaviour)
**Confidence:** High (executed by the fact-check, E6)
**Legibility-target:** for-author

Evidence: help `#   --resume  Finish a stopped run: run only the tests of its files its log` / `#             holds no result for (bats --filter-status missed).`. Count: `[[ -n "$results" ]] && recorded="$(wc -l <<< "$results")"`, which includes every `run_log_results` line, unresolved `status-filtered failed` lines among them. bats ignores another filter's lines (`bats-exec-suite:250`, quoted in the fact-check). In the fact-check's E6, the runner printed `1 of 2 tests recorded; running the rest` and bats then ran `1..2`. The surface over-reports what is done by the number of such lines, and the extra run is of a test that already passed. It is reachable only after a log of the chain is deleted by hand (logs are never pruned, override C7).

**Recommendation:** No code change needed. If the help is touched again, use the fact-check's precise wording ("…plus any test whose only line is a status-filtered failed line no remaining log resolves").

#### 5. The report's bad-argument message names neither the argument nor `--help`

**Severity:** Informational
**Location:** `scripts/test-run-report.sh:31`
**Move:** 4 (message consistency)
**Confidence:** High (executed: `Usage: scripts/test-run-report.sh`, `exit=2`)
**Legibility-target:** for-author

Precedent: the bad argument is named in the message in `scripts/confine-tests.sh:75` (`confine-tests: unknown flag: $1`), `scripts/run-tests.sh:181` (`Unknown flag: $1`), and `scripts/skill-usage-report.sh:29` (`Unknown option: $arg`)

Evidence: `  *) echo "Usage: $0" >&2; exit 2 ;;`. The exit code 2 matches the repo's usage convention and the report's own header (`:18-19`). Only the text differs from its siblings. The script takes no arguments, so the message is unambiguous, and the cost to an operator is close to nil.

**Recommendation:** Optional: `echo "Unknown argument: $1" >&2; echo "Usage: $0 [--help]" >&2`.

## What Looks Good

- `--resume`'s exclusivity rules copy `--failed`'s exactly: no category flag and no FILE, exit 2 with a reason and then `usage` (`run-tests.sh:189-203`). The combined `--failed --resume` message gives the order to run them in ("--resume first, then --failed"). [unverified — submitted as claim]
- The mode-prefixed messages under `$mode_flag` keep the existing `--failed:` style for both modes. The unwritable `.bats/` message, the no-log message and the unresolved message are written once and name whichever mode was asked for (`:282, 293, 299, 320`). [unverified — submitted as claim]
- "Nothing to resume" goes to stdout with exit 0 and points to the report and to `--failed`, the same contract as `--failed`'s "nothing to re-run" (`:331-332` vs `:477-478`). [unverified — submitted as claim]
- `test_file_path` gives FILE arguments and `--resume`'s last-run files one shared validation and one set of `ERROR:` messages (`:225-242`). The extra `--resume:` line after it says which input was bad (`:343`). [unverified — submitted as claim]
- `run-log.sh` has a coherent lib interface: one prefix, positional paths, stdout results, and one verdict function (`run_log_verdict`) that both consumers call. That is the reason runner and report no longer disagree (R4, A2). [unverified — submitted as claim]
- The report follows the repo's 0/1/2 exit convention, and its `-h|--help` prints the header as its siblings do (`test-run-report.sh:18-19, 28-32`). [unverified — submitted as claim]
- The guide paragraph (`guides/test-hermeticity.md:144`) and Q-429 use the same terms as the scripts ("results so far", "under the same wrapper", process-group TERM, never Ctrl-C). The Q-429 command appends (`>>`), which matches its "appends to the same output file". [unverified — submitted as claim]
- `test/skills/eval-helpers-gating.bats` copies `scripts/lib/run-log.sh` next to the runner, so the fixture keeps the runner's new source dependency. Without the copy the suite would fail.

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | `--failed` help omits the new lost-earlier-result exit 1 that `--resume`'s help lists | Minor | `scripts/run-tests.sh:35-38` (vs `:41-43`, `:319-321`) | High |
| 2 | `--resume` with all files report-gated now: "Resuming…", then "…for category: all", exit 0; the report keeps advising `--resume` | Informational | `scripts/run-tests.sh:352, 482-485`; `scripts/test-run-report.sh:139-140` | High (executed) |
| 3 | Two `===` banners under `--resume`; one in every other mode | Informational | `scripts/run-tests.sh:352, 489-490` | High (executed) |
| 4 | Unresolved `status-filtered failed` counted as recorded; bats re-runs it (Claim 13a) | Informational | `scripts/run-tests.sh:39-40, 316-317, 352`; `scripts/test-run-report.sh:68-69` | High |
| 5 | Report's bad-argument message names neither the argument nor `--help` | Informational | `scripts/test-run-report.sh:31` | High (executed) |

## Overall Assessment

The merge is consistent with the runner's existing CLI conventions. `--resume` mirrors `--failed` in its exclusivity rules, its exit codes, its message style and its "nothing to do" contract. The report follows the repo's report naming and its 0/1/2 exit convention. `run-log.sh` follows the lib prefix convention and gives runner and report one shared verdict. No breaking change: the only pre-existing behaviour that changed is that `--failed` also refuses an unresolved log. It now exits 1 in a state where before it would silently skip a hidden failure, and its refusal message is clear. No red. The one Minor is a single help sentence that did not keep up with that new refusal. The rest are Informational message and wording polish, each fixable in place, and none leads an operator into a wrong action. Probes: two hermetic runs in the scratch dir above, both finished, none left running (the bats processes visible in `ps` belonged to other sessions' paths).

## Goal-Alignment Note
- Success criterion (restated verbatim): A report saved to docs/reviews/api-consistency-review-2026-12-09-post-hoc-test-run-resume-p1.md, structured per the api-consistency-reviewer skill, every finding with verbatim Evidence and file:line.
- Answered: The report is saved at that path in the worktree (not committed, per brief), with Baseline, Name-Pattern Audit, 5 findings (0 Breaking, 0 Inconsistent, 1 Minor, 4 Informational), What Looks Good, Summary Table and Overall Assessment. Each finding carries verbatim evidence, a file:line, Severity, Confidence and Legibility-target. Findings 2, 3 and 5 were executed hermetically.
- Out of scope: the considered overrides (unknown-flag exit 1, C12, C19, C21, C22, per-file totals), not re-filed. Finding 2 is distinct from C19(a): exit 0 and a category-named message, against C19(a)'s exit 1 with a clear message. Locale-dependent failed-name encoding (fact-check residue on Claims 11 and 22) is correctness, not interface. The Q-429 `>> .bats/q429-run.out` on a checkout with no `.bats/` (Claim 28 residue) cannot happen on the owner's host checkout, which already holds `.bats/` from two attempts. Security, performance and architecture belong to the other critics.
- Escalate: nothing. No red, and no finding needs an owner decision. Finding 1 is a one-line help fix the author can make.
