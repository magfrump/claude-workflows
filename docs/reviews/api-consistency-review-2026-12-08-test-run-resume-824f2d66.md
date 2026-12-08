Commit: 824f2d66

# API Consistency Review: feat/test-run-resume (confirming pass, Stage 2)

**Scope:** `git diff main...HEAD` at 824f2d66 (docs/reviews excluded). The fix round since the prior pass is 8d2abc86. This pass covers the CLI surface of `scripts/run-tests.sh --resume`, the output and exit codes of `scripts/test-run-report.sh`, `scripts/lib/run-log.sh`, and the operator docs.
**Date:** 2026-12-08
**Based on:** Stage 1 fact-checks `docs/reviews/code-fact-check-report-r1.md`, `-r2.md` and `-r3.md` at 824f2d66. They found 0 Incorrect claims, and they confirmed that the report, `--failed` and `--resume` agree in seven log states. Shared context: `shared-block5.md`. The prior pass (`api-consistency-review-2026-12-08-test-run-resume-4ad9bf7c.md`) and the rubric were used as context only.

All probes ran under `timeout` in `/home/node/.claude/jobs/34c110b8/tmp/api5/p.QIxy/`:
- `bats.out`: `test/scripts/run-tests.bats` run in the worktree. All 41 tests passed, rc 0.
- `setupfile-parse.out`: a failing `setup_file` and a file that does not parse, each run, reported, resumed and reported again.
- `readonly.out`: `--resume` with a read-only `.bats/` directory.

No probe process is still running, and `/workspace/.bats` was not touched.

## Baseline Conventions

These are unchanged from the prior pass:
- **Runner modes:** flags are long-only. A mode flag takes no category flag and no FILE. A usage conflict prints a one-line reason plus `usage` on stderr and exits 2. A refusal prints `--<mode>: <reason>; <what to run instead>` on stderr and exits 1. "Nothing to do" goes to stdout and exits 0.
- **Help text:** each mode's help lists that mode's own refusals. The lock and the unwritable-`.bats/` case are left to the header's shared paragraphs (`scripts/run-tests.sh:90-95`). `--failed`'s help (`:35-38`) is the precedent.
- **One shared decision:** both consumers act on `run_log_verdict`: the runner at `scripts/run-tests.sh:313` and the report at `scripts/test-run-report.sh:74`.
- **Lib naming:** one `run_log_` prefix for the lib. Functions are snake_case, and constants are `RUN_LOG_*` in upper case.

## Name-Pattern Audit

Only one public name is new since 4ad9bf7c. The rest were audited at d6fb1187 and 4ad9bf7c and have not changed.

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `RUN_LOG_COUNT_RE` | lib constant (regex) | `RUN_LOG_TEST_RE`, `RUN_LOG_TEST_RE_COMMENT`, `LOCK_RE` | `scripts/lib/run-log.sh:85-86`, `scripts/build-loop.sh:2160` | Consistent: the lib prefix plus an `_RE` suffix |
| Report label "stopped before its end, or a setup_file failed" | output text | `--failed`'s partial refusal "it did not complete, or a setup_file failed or a file did not parse" | `scripts/run-tests.sh:323` | Consistent in substance (see What Looks Good). The label leaves out "did not parse", but bats itself prints a parse failure as `setup_file failed` (`setupfile-parse.out`) |

## Findings

#### 1. Two shared runner-header lines still name only `--failed` where `--resume` behaves the same

**Severity:** Minor
**Location:** `scripts/run-tests.sh:93-95`, `:283`; `:39-46` for the help it backs
**Move:** 3 (documentation drift)
**Confidence:** High (read; the exit-1 path at `:279-281` was read in full)

Stage 1 noted that the `--resume` help's exit-1 list leaves out an unwritable `.bats/` and a missing flock. On its own that matches the baseline, because `--failed`'s help leaves the same cases to the header's shared lock paragraph. The problem is that the shared paragraph has not followed the change:
- It ends "the runner warns and runs without the lock or recording, and --failed exits 1" (`:95`). `--resume` exits 1 there too, and with the same message, through `mode_flag` (`:279-281`).
- The plain-run warning says "(--failed will not see this run)" (`:283`). Such a run is also invisible to `--resume` and `scripts/test-run-report.sh`.

So the case Stage 1 found missing from the `--resume` help is not documented anywhere for `--resume`.

**Recommendation:** Change `:95` to "and --failed and --resume exit 1". Change the warning at `:283` to "(--failed, --resume and the report will not see this run)". The `--resume` help then needs no change.

#### 2. "Resumed logs" says every unresolved line is refused, but only `missed` lines are

**Severity:** Minor
**Location:** `scripts/run-tests.sh:87-88`; `scripts/lib/run-log.sh:69-72, 77`; `scripts/test-run-report.sh:69`
**Move:** 3 (documentation drift), 7 (asymmetry between the documented and the actual rule)
**Confidence:** High (Stage 1 comment item; read against `run_log_verdict`)

The header says: "A line it cannot resolve may hide a failure, so --failed and --resume refuse that log". The verdict refuses only `status-filtered missed` (`run-log.sh:77`). An unresolved `status-filtered failed` line marks a test that passed in an earlier log, and it cannot hide a failure. 8d2abc86 made the report count such lines as passed (`test-run-report.sh:69`). So the lib and the report agree, and only this header sentence states the wider rule. A reader who trusts the header would expect `--failed` to refuse a chain whose earlier `--failed` log is gone, but it runs.

**Recommendation:** Write "A `status-filtered missed` line it cannot resolve may hide a failure, so --failed and --resume refuse that log; an unresolved `status-filtered failed` line passed before and counts as passed."

#### 3. `--resume`'s file banner lists every file of the last run, not the files it will run

**Severity:** Informational
**Location:** `scripts/run-tests.sh:485-495`
**Move:** 7 (asymmetry with `--failed`)
**Confidence:** High (executed, `setupfile-parse.out`)

`--resume` prints "=== Running the rest of the last run ===" and then every file in `last-run`. That includes `d.bats`, which had already passed, and bats then runs `1..2` from `c.bats` alone. `--failed` narrows its banner to files with a failure (`:463-477`), so its list is exactly what runs. The plan line and the TAP output are correct, so nobody takes a wrong action, but after an hours-long confined run the banner can list hundreds of finished files.

**Recommendation:** Optional. Either keep it and rely on the "N of M tests recorded" banner at `:350`, or drop files the report would call complete. That would need `run_log_count` per file, which costs about 2 s on the full suite (rubric C17).

#### 4. A read-only `.bats/` directory surfaces as a raw `mktemp` error, not the mode's own refusal

**Severity:** Informational
**Location:** `scripts/run-tests.sh:272-281` vs `:304`
**Move:** 4 (error consistency)
**Confidence:** High (executed, `readonly.out`)

The steps to reach it:
1. `.bats/` is made read-only (`chmod a-w`) while its files and `.bats/.bats/run-logs/` stay writable.
2. The recording check passes, because `mkdir -p` finds an existing directory and the anchor and lock files are writable.
3. The fold's `mktemp "$REPO_ROOT/.bats/fold.XXXXXX"` then fails, and `set -e` exits 1 after printing `mktemp: failed to create file via template ...: Permission denied`.

Every other write failure on this path is reported as `ERROR: --resume: cannot write the run log under …`. The exit code is right and nothing is lost, and the state takes a deliberate `chmod`, so this is noted rather than filed for fixing. The same applies to `--failed`.

**Recommendation:** None needed. If the recording check is ever touched, it could also test that `.bats/` itself is writable.

## Prior findings (4ad9bf7c): status

- **F1, gap (a), unresolved before partial: fixed.**
  - `run_log_verdict` now tests `status-filtered missed` first (`run-log.sh:77-78`).
  - The report's label now keys on the count, not the verdict (`test-run-report.sh:75-78`), and uses the same `RUN_LOG_COUNT_RE` and record count as the verdict. So "(ended)" and "stopped…" are a function of the same condition that makes a log `partial`.
  - The new test "a log both short and with a lost earlier result gets a full run, not a --resume" asserts the report label and Next line, `--resume` exit 1 with no plan line, and `--failed` exit 1. It passes (`bats.out`, ok 41).
  - The refusal wording ("in no remaining log", "a log of the chain is gone") no longer names a log that still exists.
- **F2, gap (b), setup_file: fixed (executed).**
  - The label reads "(stopped before its end, or a setup_file failed)".
  - The partial Next line adds "If a resume adds no result, a setup_file failed or a file did not parse: the run's output names it".
  - The `--resume` help says "A failed setup_file's tests stay without a result", and the verdict comment says the same.
  - In `setupfile-parse.out`, the reports before and after a `--resume` are identical (Recorded 1 of 3), and the run's output names `setup_file failed` both times. So the Next line's test ("a resume adds no result") is one the operator can actually apply.
  - "0 failed" remains, because bats writes no log line for the failing `setup_file`. The label now says why the count is short.
- **F3, the `--resume` help's exit-1 list: fixed.** It now names "no run or log of its own, a last-run file outside test/ or none left, or a lost earlier result", and no longer says "a log --failed refuses". What remains (the unwritable `.bats/` case) is finding 1 above, a drift in the shared paragraph.
- **F4, the report's messages against the runner's: fixed.**
  - The no-log message now names the same-second cause.
  - The skipped count counts only `missed` lines, labelled "skipped by --resume with no earlier result".
  - `status-filtered failed` lines count as passed, so "Every test passed." can no longer follow an unexplained "with no earlier result" count.

## What Looks Good

- **The three consumers act on one rule in every state probed.** Stage 1 found agreement in seven states. This pass also ran the setup_file and parse-failure states: the report says `--resume` with the caveat, `--failed` refuses and points to `--resume` "to finish a run that was stopped; otherwise run the full selection", and `--resume` runs and exits 1 through bats. The label and the Next line say the same thing in each state.
- **The new label covers parse failures without saying so.** bats 1.8.2 reports a file that does not parse as `not ok 1 setup_file failed` (`setupfile-parse.out`, `e.bats`). So "or a setup_file failed" matches the line the operator will find in the run's output. Writing "did not parse" in the Next line as well does no harm.
- **The Next lines are consistent with the operator docs.** The running-state Next line, the Q-429 entry in `docs/working/questions.md` and `guides/test-hermeticity.md` give the same three steps: kill the leaf process, TERM the process group, never Ctrl-C. They also say the same thing about running under the same wrapper. The unresolved Next line and the runner's refusal now share the "no remaining log" reason.
- **`RUN_LOG_COUNT_RE` is shared, not copied.** The verdict, the label and the "without a result" count all use it, so they cannot disagree on a count such as `08`.
- **The `--resume` usage contract still mirrors `--failed`'s,** with the same exit-2 conflicts, the refusals shared through `mode_flag`, and "nothing to do" on stdout with exit 0.

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---|---|---|---|
| 1 | The header's lock paragraph and the no-recording warning name only `--failed`; `--resume` (and the report) are affected the same way, so the case is documented nowhere for `--resume` | Minor | `scripts/run-tests.sh:95, 283` | High |
| 2 | "Resumed logs" says any unresolvable line is refused; only `status-filtered missed` is | Minor | `scripts/run-tests.sh:87-88` | High |
| 3 | `--resume`'s banner lists every last-run file, while `--failed`'s lists only the files it runs | Informational | `scripts/run-tests.sh:485-495` | High |
| 4 | A read-only `.bats/` directory gives a raw `mktemp` error from the fold, not `ERROR: --resume: cannot write …` | Informational | `scripts/run-tests.sh:272-281, 304` | High |

## Overall Assessment

The fix round holds. All four findings from 4ad9bf7c are fixed, three of them confirmed by execution. The report's new label is driven by the same count and regex as the verdict, and its Next lines match the runner's refusals and the operator docs in every state probed, including setup_file and parse failures. What remains is wording:
- Two header sentences in `run-tests.sh` were not widened when `--resume` joined `--failed` (findings 1 and 2, both Stage 1 comment items seen from the consumer side).
- Two Informational output asymmetries need no action (findings 3 and 4).

None of these changes what an operator does, and none blocks the merge. Findings 1 and 2 are each a one-line comment or message edit.

## Goal-Alignment Note
- Success criterion (restated verbatim): A markdown report at /workspace/.worktrees/wt-test-run-resume/docs/reviews/api-consistency-review-2026-12-08-test-run-resume-824f2d66.md, structured per the api-consistency-reviewer skill, first line `Commit: 824f2d66`.
- Answered: yes. F1-F4 from 4ad9bf7c are confirmed fixed. F1 and F2 were confirmed by execution, including a new parse-failure probe. The new label and the Next lines were checked against the runner and the docs. Two Minor wording drifts and two Informational asymmetries are new.
- Out of scope: Won't-Fix rubric rows C8, C11, C12, C17, C18 and C19, which were not re-filed. How often a read-only `.bats/` arises on the host was not assessed.
- Escalate: nothing blocking. Findings 1 and 2 can go into one comment-only fix or be logged as for-author rows.
- Decisions I made: I rated finding 1 Minor rather than Informational, because it leaves a real exit-1 case of `--resume` documented nowhere. I filed Stage 1's two comment items under findings 1 and 2 instead of repeating them separately. I rated finding 4 Informational because it takes a deliberate `chmod`.
