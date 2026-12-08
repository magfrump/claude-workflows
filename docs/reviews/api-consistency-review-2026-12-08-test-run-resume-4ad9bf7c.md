Commit: 4ad9bf7c

# API Consistency Review: feat/test-run-resume (confirming pass, Stage 2)

**Scope:** `git diff main...HEAD` at 4ad9bf7c (docs/reviews excluded). Covers the CLI surface of `scripts/run-tests.sh --resume`, the output and exit codes of `scripts/test-run-report.sh`, `scripts/lib/run-log.sh`, and the operator docs. The code is identical to fe6e2ec7.
**Date:** 2026-12-08
**Based on:** Stage 1 fact-checks `docs/reviews/code-fact-check-report-r1.md`, `-r2.md` and `-r3.md` at 4ad9bf7c (r1 Claim 11b, r3 Claim 14, r1 15b / r2 12b / r3 11); shared context `shared-block4.md`. The prior pass (`api-consistency-review-2026-12-08-test-run-resume-final.md`, d6fb1187) and the rubric were used as context only.

All probes ran under `timeout` in `/home/node/.claude/jobs/34c110b8/tmp/api4/p.rVxW/`, using copies of the three scripts and hand-built fixture suites. `a0.out` runs gap (a) with the code as it is, `a1.out` runs gap (a) with `unresolved` tested first, and `b.out` runs gap (b). Each probe killed its own run by process group. No probe process is still running, and `/workspace/.bats` was not touched.

## Baseline Conventions

- **Runner modes:** long-only flags. A mode flag (`--failed`, `--resume`) takes no category flag and no FILE. A usage conflict prints a one-line reason plus `usage` on stderr and exits 2. A refusal prints `--<mode>: <reason>; <what to run instead>` on stderr and exits 1. "Nothing to do" goes to stdout and exits 0. The help text lists each mode's own refusals. It does not list the lock, an unwritable `.bats/` or bats' own failing exit, which the header's shared paragraphs cover. `--failed`'s exit list at `scripts/run-tests.sh:35-38` is the precedent.
- **Shared decision:** since fe6e2ec7, the runner (`scripts/run-tests.sh:322`) and the report (`scripts/test-run-report.sh:75`) both call `run_log_verdict`, so they reach the same verdict for a log: `partial`, `unresolved` or `complete`. This review checks how each consumer acts on the verdict: the report's label and Next line, `--failed`'s refusal, and `--resume`'s refusal or run.
- **Messages:** `WARNING:`/`ERROR:` prefixes on stderr. Variable counts are written `test(s)`/`file(s)`.
- **Lib naming:** one prefix per lib file, with snake_case function names.

## Name-Pattern Audit

Only three names are new since the prior pass. The rest were audited at d6fb1187 and have not changed.

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `run_log_verdict` | lib function | `run_log_results`, `rubric_parse`, `rt_refused` | `scripts/lib/{run-log,rubric-check,runtime-log}.sh` | Consistent: the lib prefix, snake_case |
| `run_log_field` | lib function | `get_frontmatter_field`, `run_log_files` | `scripts/lib/md-utils.sh:26` | Consistent: a `<noun>_field <file> <key>` getter |
| `run_log_files` | lib function | `run_log_names`, `rubric_lines` | `scripts/lib/run-log.sh`, `scripts/lib/rubric-check.sh:281` | Consistent |
| `partial` / `unresolved` / `complete` | verdict values | `ok`/`not ok`, `passed`/`failed` | bats run log; `scripts/run-tests.sh` | Consistent: lower-case bare words, internal to the lib and its two callers |

## Findings

#### 1. Gap (a): test `unresolved` before `partial`. A short log with unresolved lines is sent to a `--resume` whose result has to be thrown away

**Severity:** Inconsistent
**Location:** `scripts/lib/run-log.sh:71-77`; `scripts/test-run-report.sh:76-80, 141-144`; `scripts/run-tests.sh:326-333`
**Move:** 7 (asymmetry: advice vs acceptance), 4
**Confidence:** High (executed)

**Ruling: yes, test `unresolved` first.** An unresolved `status-filtered missed` line never resolves later. When bats reads the previous log under `--filter-status missed`, it puts every `status-filtered missed` line into `last_filtered_tests` and skips that test again, then writes the line again into the new log (`/usr/libexec/bats-core/bats-exec-suite:247-248, 263-274`). The runner's fold cannot resolve it either, because the earlier result is gone. So a log that is both short and unresolved can only end as an `unresolved` log that every mode refuses. Testing `partial` first delays that refusal until after a resume, which on the Q-429 host can take hours.

Executed with the code as it is (`a0.out`). The run is killed in `a.bats` after a1 passes and a2 fails. A `--resume` is then killed the same way, and the first log is removed.
1. The report prints "(stopped before its end)", "2 skipped by --failed/--resume with no earlier result, 2 without a result" and `Next: scripts/run-tests.sh --resume`.
2. `--failed` refuses, saying "Run --resume to finish a run that was stopped". That is a second pointer to the same dead end.
3. `--resume` runs `1..2` and exits 0.
4. Only then does the report say "run the full selection again", and both modes refuse.

a2's failure is shown nowhere at any step ("0 failed").

Executed with the two tests swapped (`a1.out`). The report, `--failed` and `--resume` agree from the first step: all say to run the full selection, and both modes exit 1.

The swap needs two companion changes:
- **The report's label.** `case "$state:$next"` (`test-run-report.sh:76-80`) labels only `stopped:partial` as stopped, so with the swap a log that is short of its count reads "(ended)" (`a1.out`). Base the label on the count (`recorded < expected`) rather than on the verdict.
- **The message wording.** The swap also makes the refusal text accurate. With the current order, after step 3 the runner says the earlier result "is no longer in 2026-12-08 22:51:03 UTC.log" and the report says "(that log is gone)", but that log still exists (`a0.out`). The removed log is one step further back. After the swap, no run can be stacked on an unresolved log, so `prev-log` is always the missing log.

**Recommendation:** Swap the two tests in `run_log_verdict` and change its comment to "partial: fewer results than tests, and nothing unresolved". In the report, decide "stopped before its end" by the count, not the verdict. Add a run-tests.bats case for the short-and-unresolved state, asserting all three consumers. r3 noted that the existing refusal test builds only the complete-count case. A larger alternative, outside this pass: for `--resume`, drop unresolved `missed` lines from the folded log so that bats treats them as missed and re-runs them. That would turn the full-run dead end into a resume. Only weigh it if a log ever goes missing on a host, since rubric override C7 says logs are never pruned.

#### 2. Gap (b): after a `setup_file` failure, the report calls an ended run "stopped", advises `--resume` forever and shows no failure

**Severity:** Inconsistent
**Location:** `scripts/test-run-report.sh:76-80, 141-142`; `scripts/lib/run-log.sh:68`; `scripts/run-tests.sh:39-41`
**Move:** 7 (asymmetry), 3 (documentation drift)
**Confidence:** High (executed, `b.out`)

`c.bats` has a failing `setup_file`, and `d.bats` passes. The run ends with `not ok 1 setup_file failed` and exits 1. The report then says "(stopped before its end)", "Recorded 1 of 3 tests: 1 passed, 0 failed, 2 without a result", lists `test/c.bats (2)` as "Not started", and gives `Next: scripts/run-tests.sh --resume`. Each `--resume` re-runs c.bats, hits the same `setup_file failed` and exits 1, and the report after it is identical. That was two rounds in the probe, and it goes on indefinitely. The runner's own `--failed` refusal already names this cause ("it did not complete, or a setup_file failed or a file did not parse", `run-tests.sh:332`). The report's label, its Next line, the verdict comment ("--resume finishes it") and the `--resume` help ("Finish the last recorded run after it was stopped partway") do not. The worst effect is on Q-429's flow, where the output goes to a file and the operator reads the report. The only failure in the run appears nowhere in the report ("0 failed"), and the advice keeps the operator re-running a run that has in fact ended.

The log alone cannot tell this apart from a stop, because bats writes no line for those tests. So the fix belongs in the wording, plus at most a hint. There is one cheap signature for a run that is not live. In a serial run, a selected file with no result whose later files in `last-run` order do have results was passed over by bats, not interrupted. That holds in `b.out`. Under `--jobs` the signature is weaker, and `last-run` does not record the jobs count.

**Recommendation:** Name both causes wherever `partial` is acted on, as the runner's `--failed` message already does:
- **Label:** "short of its count: stopped before its end, or a setup_file failed or a file did not parse".
- **Next line:** "… --resume runs the tests without a result. If the same files stay Not started after a --resume, their setup_file failed or they did not parse: the run's output says which (`setup_file failed`, `Executed N instead of expected M`)."
- **`--resume` help and the verdict comment:** carry the same caveat. r1 Claim 11b gives the precise wording.
- **Optional:** flag "Not started" files that have later files with results.

#### 3. The `--resume` help's exit-1 list names one refusal too many and omits one

**Severity:** Minor
**Location:** `scripts/run-tests.sh:43-45` vs `:326-333, 356-359`
**Move:** 3 (documentation drift), 4
**Confidence:** High (executed: `a0.out` and `b.out` show `--resume` running partial logs; the prior pass executed the all-files-gone exit)

The help says "Exit 1: no run recorded, no log of its own, a last-run file outside test/, or a log --failed refuses". `--failed` refuses partial logs (`:331-333`). `--resume` runs exactly those, and running them is its purpose. The only refusal the two modes share is the unresolved one (`:326-329`). The list also omits the mode's own refusal "none of the last run's files exists any more" (`:356-359`). It leaves out the lock, an unwritable `.bats/` and a failing resumed test, but that matches `--failed`'s help (`:35-38`), whose list also names only its own refusals, so it is not a finding. All three Stage 1 replicates reported the same gap (r1 15b, r2 12b, r3 11).

**Recommendation:** "Exit 1: no run recorded, no log of its own, a last-run file outside test/, none of its files left, or a log holding a test a --resume skipped whose earlier result is gone (see "Resumed logs"); exit 0 when nothing is left." Once finding 1 is fixed, this list also covers the short-and-unresolved log.

#### 4. The report's messages against the runner's: two small mismatches remain

**Severity:** Informational
**Location:** `scripts/test-run-report.sh:55-61, 84`; `scripts/run-tests.sh:302-304`
**Move:** 4 (message consistency)
**Confidence:** High (read; the no-log state was executed in the prior pass)

- **The "no log of its own" state.** The report gives the causes as "stopped before any test ended, or a Ctrl-C deleted it. Run the tests again." The runner gives "killed before any test ended, or started in the same second as the run before it; run the full selection without --resume". Each names a cause the other leaves out. "Run the tests again" and "run the full selection" mean the same thing in different words. The same-second cause is the one that can happen without any operator mistake, so the report should carry it.
- **The skipped count.** The count line counts every `status-filtered` line as "skipped by --failed/--resume with no earlier result" (`:72, 84`). The unresolved Next line and the verdict count only `missed` lines. An unresolved `status-filtered failed` line is a test that passed in a log now gone. The verdict deliberately treats such a log as `complete` (r2, probe E). So one report can print "N … with no earlier result" followed by "Every test passed.", with no word on why those N do not count against it.

**Recommendation:** Optional. Add the same-second cause to the report's message. Split the count line, for example as "…, M skipped by --failed (passed before)", so that it matches what the verdict counts.

Everything else matches the runner's messages:
- The unresolved Next line and the runner's refusal give the same reason and the same remedy.
- The partial Next line and `--failed`'s partial refusal both point to `--resume`. Finding 1 changes this for the unresolved overlap, and finding 2 changes the wording.
- The running Next line now carries "under the same wrapper as the run" (prior F4, fixed).
- `--resume`'s "nothing to resume" branch is reached only on `complete`, so its pointer to `--failed` now holds (prior F2, fixed).

## What Looks Good

- **The R4 fix holds (executed).** For a log whose count is complete but which holds unresolved lines, the report, `--failed` and `--resume` all agree: each says to run the full selection, and both modes exit 1 (`a0.out`, last three steps). The decision now lives in one place, `run_log_verdict`. That is why the order fix in finding 1 is a two-line change that reaches all three consumers at once.
- **The prior API findings are fixed:** the running-state wrapper clause (F4), the guide's pointer to the report instead of `--help` (F3), and the "nothing to resume" pointer (F2).
- **The new helpers' names follow the lib's grain.** `run_log_field`/`run_log_files` match `get_frontmatter_field`, and one `run_log_` prefix covers the whole file.
- **`--resume`'s usage contract still mirrors `--failed`'s,** with the same exit-2 conflicts, the `mode_flag`-shared refusal messages and the stdout/exit-0 "nothing to do".

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---|---|---|---|
| 1 | Gap (a): test `unresolved` first. A short-and-unresolved log is sent to a `--resume` whose result is thrown away, and its failures stay hidden. The report label must then key on the count | Inconsistent | `scripts/lib/run-log.sh:71-77`, `scripts/test-run-report.sh:76-80` | High |
| 2 | Gap (b): after a `setup_file` failure the report says "stopped", shows 0 failed and advises `--resume` forever. Name the cause as `--failed`'s message does | Inconsistent | `scripts/test-run-report.sh:76-80, 141-142`, `scripts/run-tests.sh:39-41` | High |
| 3 | `--resume` help: "a log --failed refuses" includes partial logs, which it runs; "none of its files left" is missing | Minor | `scripts/run-tests.sh:43-45` | High |
| 4 | The report's no-log message omits the same-second cause; its skipped count includes `status-filtered failed` lines, which the verdict ignores | Informational | `scripts/test-run-report.sh:55-61, 84` | High |

## Overall Assessment

The surface is consistent with the codebase's conventions, and the shared verdict did what R4 asked: wherever the runner and the report see the same state, they now give the same advice. The two gaps Stage 1 raised are about which state the verdict names, not about drift between the consumers. (a) The order of the two tests is wrong. An unresolved `missed` line can never be resolved, because bats carries it forward on every resume, so `unresolved` has to win over `partial`. The swap is a two-line fix, plus basing the report's "stopped" label on the count. (b) `partial` conflates a stopped run with a `setup_file` or parse failure, which the log cannot tell apart. The runner's `--failed` message already names both causes, and the report, the `--resume` help and the verdict comment should too. Without that, the Q-429 operator, who reads only the report, sees "0 failed" and keeps resuming. All four findings can be fixed in place. Neither (a) nor (b) changes a passing path. (a) needs a removed log (override C7 territory). (b) needs a failing `setup_file`, and 5 test files in the repo define one.

## Goal-Alignment Note
- Success criterion (restated verbatim): A markdown report at /workspace/.worktrees/wt-test-run-resume/docs/reviews/api-consistency-review-2026-12-08-test-run-resume-4ad9bf7c.md, structured per the api-consistency-reviewer skill, first line `Commit: 4ad9bf7c`.
- Answered: yes. Gap (a) is ruled: test `unresolved` first, because bats re-carries `status-filtered missed` lines so they never resolve. A swapped-order probe showed all three consumers agreeing at once, and the swap needs a count-based report label. Gap (b) is ruled: a wording fix that names the cause, as `--failed` already does, since the log cannot distinguish the cause. The help's exit-1 list and the report's messages were checked against the runner's (findings 3 and 4).
- Out of scope: how often either state arises on the host. (a) needs a removed log, which override C7 governs. The drop-unresolved-lines alternative in finding 1 is only noted, not designed.
- Escalate: findings 1 and 2 together, as one fix round on `run_log_verdict` and the report's label and Next line.
- Decisions I made: I rated both Inconsistent rather than Breaking. Neither changes a passing path, and the runner's refusal messages are always accurate; only the advice before them misleads. I did not re-file the Won't-Fix rubric C19 items ("1 tests" wording, `expected=?`).
