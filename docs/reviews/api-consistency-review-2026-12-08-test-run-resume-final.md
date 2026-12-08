Commit: d6fb1187

# API Consistency Review — feat/test-run-resume (final confirming pass)

**Scope:** `git diff main...HEAD` at d6fb1187 (docs/reviews excluded): the CLI surface of `scripts/run-tests.sh --resume`, `scripts/test-run-report.sh`'s output and exit codes, `scripts/lib/run-log.sh`, and the operator docs (`guides/test-hermeticity.md`, Q-429 in `docs/working/questions.md`)
**Date:** 2026-12-08
**Based on:** shared context `shared-block3.md`; prior passes `docs/reviews/api-consistency-review-2026-12-08.md` and `docs/reviews/code-review-rubric-2026-12-08-feat-test-run-resume.md` (context only)

> ⚠️ **No code fact-check report provided.** API documentation claims have not been
> independently verified against implementation. For full verification, run the
> `code-fact-check` skill first or use the code-review orchestrator.

(No fact-check report for d6fb1187 was handed to this pass. The claims this report relies on were executed in a scratch copy of the scripts under `/home/node/.claude/jobs/34c110b8/tmp/api-final/p.YYwJ/`, with two small fixture suites; every probe ran under `timeout` and none is still running.)

## Baseline Conventions

- **Runner flags** (`scripts/run-tests.sh`): long-only `--word` flags. Mode flags (`--failed`) take no category flag and no FILE. A usage conflict prints a one-line reason plus `usage` on stderr and exits 2. An unknown flag exits 1, which predates the branch. A refusal to run, such as no recorded run or an incomplete log, prints `--<mode>: <reason>; <what to run instead>` on stderr and exits 1. "Nothing to do" prints on stdout and exits 0.
- **Warnings and errors**: `WARNING:` and `ERROR:` prefixes, on stderr. Counts in messages are written `test(s)` and `file(s)` (`scripts/run-tests.sh:343`, `:496`).
- **Help**: `-h|--help` prints the header comment up to its first blank line (`sed -n '2,/^$/…'`). The same idiom appears in both scripts.
- **lib naming**: each lib file uses one function prefix (`rt_` in `runtime-log.sh`, `rubric_` in `rubric-check.sh`, `mig_`/`conv_` in `migrations.sh`), and every lib file has a shebang.
- **Report scripts**: `scripts/skill-usage-report.sh` follows the `<noun>-report.sh` pattern.

## Name-Pattern Audit

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `--resume` | CLI flag | `--failed`, `--jobs`, `--all` | `scripts/run-tests.sh:166-196` | Consistent: a long-only flag, a mode flag with `--failed`'s rules (no category, no FILE, combines with `--jobs`) |
| `scripts/test-run-report.sh` | script | `scripts/skill-usage-report.sh`, `scripts/run-tests.sh` | `scripts/*.sh` | Consistent: `<noun>-report.sh` |
| `scripts/lib/run-log.sh` | lib file | `runtime-log.sh`, `log-format.sh` | `scripts/lib/*.sh` | Consistent. The near-collision with `runtime-log.sh` is now called out in the file's header (prior C4, fixed) |
| `run_log_newest`, `run_log_folded`, `run_log_results`, `run_log_count`, `run_log_encode`, `run_log_names` | lib functions | `rt_open`, `rubric_parse`, `mig_reset` | `scripts/lib/{runtime-log,rubric-check,migrations}.sh` | Consistent: one prefix per lib, snake_case |
| `RUN_LOG_TEST_RE`, `RUN_LOG_TEST_RE_COMMENT` | lib globals | `RUN_LOG_DIR`, `RUN_LOG_ANCHOR` | `scripts/run-tests.sh:150-151` | Consistent |
| `test_file_path` | runner function | `newest_log`, `collect_tests` | `scripts/run-tests.sh:278, 376` | Consistent |
| `prev-log=` (last-run field) | record field | `expected=` | `.bats/last-run` writer, `scripts/run-tests.sh:547-551` | Consistent: `key=value` lines, kebab key. Not new on this branch: `--failed` already read it |

## Findings

#### 1. The report still says "Every test passed." when a test's earlier result is unresolved, contradicting its own count line (Stage 1 finding, reconfirmed)

**Severity:** Inconsistent
**Location:** `scripts/test-run-report.sh:83-84, 150-156`
**Move:** 7 (asymmetry: report advice vs runner acceptance)
**Confidence:** High

This pass reconfirms the Stage 1 finding at d6fb1187 by running it. The run is a.bats with tests a1, a2 (fails) and a3, plus b.bats. It is stopped after a2, finished with `--resume`, and then the stopped run's log is removed, which is the broken chain that override C7's revisit trigger names. The report then prints `Recorded 5 of 5 tests: 3 passed, 0 failed, 2 skipped by --failed/--resume with no earlier result, 0 without a result` and ends with `Every test passed.`, although a2 failed. `--failed` on the same state exits 1 with "holds 2 test(s) a --resume skipped whose earlier result is no longer in …". `complete` checks only `recorded == expected`, while `--failed` also requires `unresolved == 0` (`run-tests.sh:341-345`). The same gap makes the report suggest `--failed` when there are both failures and unresolved lines, and `--failed` refuses that too.

**Recommendation:** Treat `unresolved > 0` as its own state before the `failed`/"Every test passed." branches, and give the runner's own advice: "run the full selection". Better still, have the runner and the report call one shared predicate in `run-log.sh`, so the advice cannot drift again (prior A2 moved the counting into the lib but not the decision).

#### 2. The runner's own `--resume` "nothing to resume" message points to `--failed`, which refuses the same log

**Severity:** Inconsistent
**Location:** `scripts/run-tests.sh:348-350`
**Move:** 7 (asymmetry), 4 (error consistency)
**Confidence:** High

This is the same mismatch as finding 1, but inside the runner, and Stage 1 did not list it. In the probe state from finding 1, `scripts/run-tests.sh --resume` exits 0 with "recorded all 5 tests; nothing to resume (scripts/test-run-report.sh reports it; --failed re-runs its failures)". The very next `--failed` exits 1 because of the 2 unresolved lines. So the runner hands the operator a command it then refuses, and the report it points to says "Every test passed." An operator following the advice ends up at a refusal, or with a false all-clear, and never learns that a2 failed. The test "--failed refuses a resumed log whose earlier results are gone" (`test/scripts/run-tests.bats:717`) asserts only `--failed`'s refusal, not what `--resume` or the report advise in that state.

**Recommendation:** In the `--resume` complete branch, check `status-filtered missed` lines as `--failed` does. When there are any, say the earlier results are gone and point to the full selection. Extend the test at line 717 to assert the `--resume` and report advice too.

#### 3. The hermeticity guide says `run-tests.sh --help` explains how to stop a run; it does not

**Severity:** Minor
**Location:** `guides/test-hermeticity.md:144`; `scripts/run-tests.sh:51-52`
**Move:** 3 (documentation drift)
**Confidence:** High

The guide ends: "Stop a stuck run by its process group, never with Ctrl-C …; `scripts/run-tests.sh --help` says how." The help text holds no TERM, pgid or process-group guidance (`grep 'TERM\|pgid' scripts/run-tests.sh` matches nothing). It says only that `scripts/test-run-report.sh` reports "while it runs, how to stop a stuck test or the whole run", and the report prints that advice only while the lock is held. Only Q-429 (`docs/working/questions.md:166`) and the report's running branch carry the actual commands. A reader who follows the guide's pointer finds another pointer.

**Recommendation:** Point the guide at `scripts/test-run-report.sh`, run while the run goes, or put the one-line `kill -TERM -- -<pgid>` recipe into the runner's `--resume` help paragraph.

#### 4. The report's running-state advice drops "under the same wrapper" from its `--resume`

**Severity:** Minor
**Location:** `scripts/test-run-report.sh:149` vs `:151`
**Move:** 7 (asymmetry)
**Confidence:** High

The stopped-state advice says "under the same wrapper as the run, e.g. scripts/confine-tests.sh -- scripts/run-tests.sh --resume". The guide and Q-429 say the same. The running-state advice, which is what the Q-429 operator sees mid-run, ends with a bare "Then scripts/run-tests.sh --resume." If that is followed literally after a confined run, the rest of the suite runs unconfined, and the hermeticity result Q-429 exists to collect is lost for those tests without any sign of it.

**Recommendation:** End line 149 with the same "under the same wrapper as the run" clause as line 151.

#### 5. The report recommends `--resume` in two states where `--resume` exits 1

**Severity:** Informational
**Location:** `scripts/test-run-report.sh:105-119, 150-151`; `scripts/run-tests.sh:355-370`
**Move:** 7 (asymmetry)
**Confidence:** High (first case executed); Medium (second, read from code)

(a) Every file in `.bats/last-run` has been removed since the run. The report lists them as "Not started (?)" and says `Next: scripts/run-tests.sh --resume`. `--resume` warns per file, then exits 1 with "none of the last run's files exists any more" (executed). (b) `.bats/last-run` names a file outside `test/`, as in a checkout copied with its `.bats/` (prior A1). `--resume` refuses it through `test_file_path`, which the report does not apply. Both states are rare, and the runner's refusal says what to do. Each is still one more place where the report's "Next" and the runner's acceptance rules are separate code.

**Recommendation:** None needed on its own. Folding the "what comes next" decision into a shared lib predicate (finding 1) would cover these too.

#### 6. With an unknown test count (`expected=?`), the report calls a complete run "stopped before its end"

**Severity:** Informational
**Location:** `scripts/test-run-report.sh:83-88`
**Move:** 7 (asymmetry)
**Confidence:** High (executed)

When `bats --count` failed at run start, the runner records `expected=?` (`run-tests.sh:546`). The report then prints "(stopped before its end)" and advises `--resume`, even when every file is listed as complete. `--resume` accepts the advice: it runs bats with nothing to do (`1..0`, exit 0) and rewrites `last-run` with a real count, after which the report says "ended". So the path works, but the verdict misstates what happened, and the operator runs a no-op resume to learn that.

**Recommendation:** Optional: when `expected` is not numeric, print "test count unknown" in place of "stopped before its end".

#### 7. Count wording: "re-runs the 1 failed tests", "recorded all 1 tests"

**Severity:** Informational
**Location:** `scripts/test-run-report.sh:153`; `scripts/run-tests.sh:349`
**Move:** 2 (naming/wording against the grain)
**Confidence:** High

Precedent: `test(s)` / `file(s)` used in `scripts/run-tests.sh:343` and `scripts/run-tests.sh:496`

The runner's own messages write variable counts as `test(s)`. The two new messages write a bare plural, so they read "the 1 failed tests" (executed). The test at `test/scripts/run-tests.bats:651` asserts the "recorded all 1 tests" form, so a change also touches that test.

**Recommendation:** Use `test(s)` in both, matching the runner's existing messages.

#### 8. The report treats "last-run but no log at all" as a printed report (exit 0); the runner treats it as no recorded run (exit 1)

**Severity:** Informational
**Location:** `scripts/test-run-report.sh:28-29, 47-50, 64-71`; `scripts/run-tests.sh:305-308`
**Move:** 4 (error/exit consistency)
**Confidence:** High

The report's header promises exit 1 "when there is no recorded run". It checks only for `.bats/last-run`, though. When `last-run` exists but the log directory has no log, for a run killed before its first test ended, it prints "left no log of its own … Run the tests again." and exits 0. `--resume` and `--failed` call the same state "no recorded run" and exit 1. The report's message also leaves out the "started in the same second as the run before it" cause, which the runner's equivalent message (`run-tests.sh:312`) names. Nothing gates on the report's exit status today (Q-429's line uses `;`), so this is wording and contract tidiness only.

**Recommendation:** Optional: exit 1 in that branch, or make the header say "1 when there is no `.bats/last-run`". Copy the same-second cause into the message.

## What Looks Good

- **Fixes from the prior API pass hold:**
  - `--failed`'s refusal now reads "Run --resume to finish a run that was stopped; otherwise run the full selection" (prior F2/C1).
  - The removed-file notice is `WARNING: --resume: … left out` on stderr (prior F3/C2, executed).
  - `run-log.sh` has a shebang and a header that tells it apart from `runtime-log.sh` (C3/C4).
  - The report's header documents exit 2 (A9).
  - Q-429 appends with `>>` (C6).
  - The guide names both new tools (C5).
- **The stop advice is right now.** Both the report's running branch and Q-429 say to TERM the process group and warn that a TERM to bats alone leaves the run and its lock alive (R1). The leaf-kill advice says "recording it as the test returns (usually failed)" (A11).
- **Failed-test names print readably.** The probe shows `test/a.bats: a2`, found by encoding the file's names, not by decoding the log (R2).
- **The `--resume` usage contract matches `--failed`'s exactly:**
  - Combined with `--failed`, a category flag or FILE, it exits 2 with a one-line reason plus `usage`.
  - `--resume --jobs 0` exits 2 (executed).
  - The usage line in the header and in `usage()` both read `[--failed|--resume]`.
  - The conflict message says which order to run them in.
- **Exit codes line up across the modes:** "nothing to do" exits 0 on stdout for both `--failed` and `--resume`, and refusals exit 1 on stderr with `--<mode>:` prefixes, sharing `mode_flag` for the common messages.
- **The happy paths agree end to end (executed).** After a complete run with failures, the report suggests `--failed` and `--failed` accepts. After a stopped run, the report suggests `--resume` and `--resume` finishes it. After the resume, the report and `--failed` both see a2's failure through the fold.

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---|---|---|---|
| 1 | Report says "Every test passed." (or suggests `--failed`) with unresolved missed lines; `--failed` refuses (Stage 1, reconfirmed) | Inconsistent | `scripts/test-run-report.sh:83-84, 150-156` | High |
| 2 | `--resume`'s "nothing to resume" points to `--failed`, which refuses the same log | Inconsistent | `scripts/run-tests.sh:348-350` | High |
| 3 | Guide says `run-tests.sh --help` explains stopping a run; it does not | Minor | `guides/test-hermeticity.md:144` | High |
| 4 | Running-state advice omits "under the same wrapper" for `--resume` | Minor | `scripts/test-run-report.sh:149` | High |
| 5 | Report recommends `--resume` when every last-run file is gone, or one is outside `test/`; `--resume` exits 1 | Informational | `scripts/test-run-report.sh:150-151` | High / Medium |
| 6 | `expected=?` makes a complete run read "stopped before its end" | Informational | `scripts/test-run-report.sh:83-88` | High |
| 7 | "the 1 failed tests" / "all 1 tests" vs the runner's `test(s)` | Informational | `scripts/test-run-report.sh:153`, `scripts/run-tests.sh:349` | High |
| 8 | Report exits 0 for last-run-without-log; runner calls it "no recorded run" (exit 1) | Informational | `scripts/test-run-report.sh:64-71` | High |

## Overall Assessment

The new surface follows the codebase's conventions. `--resume` copies `--failed`'s rules, exit codes and message shapes. The lib uses a single prefix. Every fix from the earlier passes that this review covers holds under execution. What remains is the class the caller asked about: the report's "Next" advice, and now one runner message, are decided apart from the runner's acceptance rules. The unresolved-missed state shows the drift twice. The report's "Every test passed." and `--resume`'s "--failed re-runs its failures" both send the operator to a `--failed` that refuses, and in that state a real failure stays hidden. Findings 1 and 2 can be fixed in place with one shared "what comes next" check in `scripts/lib/run-log.sh`, plus an extension of the existing broken-chain test. That check would also absorb findings 5 and 6. Findings 3 and 4 are one-line doc fixes. The pre-existing exit-code split for a bad argument (runner 1, report 2; prior F7) is unchanged and was not re-filed.

## Goal-Alignment Note
- Success criterion (restated verbatim): A markdown report saved to /workspace/.worktrees/wt-test-run-resume/docs/reviews/api-consistency-review-2026-12-08-test-run-resume-final.md, structured per the api-consistency-reviewer skill, first line `Commit: d6fb1187`.
- Answered: yes. The three surfaces were checked, prior fixes reconfirmed, and one new advice/acceptance mismatch was found (finding 2) besides Stage 1's.
- Out of scope: the reachability of the broken-chain state (it needs a pruned or removed log; override C7 governs that), and the pre-existing unknown-flag exit 1 (prior F7).
- Escalate: findings 1 and 2 together. The fix should be one shared predicate, so the report and both runner modes give the same advice for an unresolved log.
- Decisions I made: I rated finding 2 Inconsistent, not Breaking, because its trigger needs override C7's revisit condition (a removed log in the chain). No fact-check report was provided for this commit, so the claims rest on scratch-copy executions.
