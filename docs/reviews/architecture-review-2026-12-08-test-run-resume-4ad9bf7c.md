Commit: 4ad9bf7c

# Architecture Review: feat/test-run-resume (confirming pass after fe6e2ec7)

**Scope:** `git diff main...HEAD` in `/workspace/.worktrees/wt-test-run-resume` (HEAD 4ad9bf7c; the last code commit is fe6e2ec7), with docs/reviews excluded. In scope: `scripts/lib/run-log.sh`, `scripts/test-run-report.sh`, `scripts/run-tests.sh`. Prose and test bodies were read as context only.
**Date:** 2026-12-08
**Based on:** context only: the prior pass `docs/reviews/architecture-review-2026-12-08-test-run-resume-final.md` (Commit: d6fb1187), the rubric `docs/reviews/code-review-rubric-2026-12-08-feat-test-run-resume.md`, and the Stage 1 fact-check's two verdict-ordering gaps, as the orchestrator relayed them.

**Scope check:** applies. The diff adds a module and a CLI, and it changes a persisted contract: the runner rewrites the run log in place, and `.bats/last-run` has readers in three files.

**Trust-boundary cross-reference:** the scan found `docs/reviews/security-review-2026-12-08-test-run-resume-final.md`. This pass files no module-boundary finding that relocates a crossing, so the cross-reference changes nothing here.

## Dependency Map

```
scripts/run-tests.sh ──sources──▶ scripts/lib/run-log.sh ◀──sources── scripts/test-run-report.sh
   │ writes .bats/last-run (inline, :536-540)        │ readers: run_log_field, run_log_files
   │ folds the newest log in place under the lock    │ results: run_log_folded → run_log_results
   └──exec──▶ bats 1.8.2                             │ decision: run_log_verdict (partial | unresolved | complete)
                                                     │ display: run_log_names / run_log_count / run_log_encode (copy of bats-preprocess)
```

- Dependencies point one way. `run-log.sh` is a leaf, and there is no cycle.
- The library now owns the data (results), the record's layout (its readers) and the decision (the verdict). The runner still owns the only writes: the `last-run` writer and the fold. The report presents and writes nothing.
- Two pieces of the rules still sit in each script. Both are consistent today:
  - The "the run left no log of its own" check (`last_log == prev_log`): `run-tests.sh:302` and `test-run-report.sh:55`.
  - The display count of unresolved lines: `run-tests.sh:325` greps `status-filtered missed`. The report counts `^status-filtered` at `:72` and `^status-filtered missed$` at `:144`.

## Prior findings: do they hold at fe6e2ec7?

- **Prior F1 (one shared verdict; rubric R4): holds.** `run_log_verdict` (`run-log.sh:71-77`) is the only place where "complete / partial / unresolved" is decided. The runner branches on it (`run-tests.sh:322, 326, 331, 337`), and so does the report: its label at `:76-80` and its Next line at `:139-149`. The probe in the prior pass's report no longer reproduces: all three consumers refuse an unresolved log, or advise a full run for it. The test "--failed, --resume and the report all refuse a resumed log whose earlier results are gone" checks all three.
- **Prior F2 (one reader for `last-run`; rubric A15): holds for the readers.**
  - `run_log_field` and `run_log_files` (`run-log.sh:64-65`) are the only parsers: the runner uses them at `:300-301, 335, 355`, the report at `:43-46`, and `run_log_results` at `:58`. The library's `FNR > 2` copy is gone.
  - The writer is still inline in the runner (`:536-540`). That is now two places that know the format, one writer and one set of readers, with the layout documented above the readers. A header change touches both files. That is acceptable at this size; see Informational F3.
- **Prior F3 (copy of bats internals): unchanged**, still Informational. No action is needed.
- **New from the fix.** No new dependency, cycle or layer crossing. Moving the verdict into the library turned both fact-check gaps below into one-function questions: each gap is now consistent across every consumer and can be fixed in one place.

## Findings

### Ruling on the Stage 1 verdict-ordering gaps

Neither gap is **Structural**. Both sit inside one function, `run_log_verdict`, which every consumer shares, so the runner and the report agree in both cases. Neither is drift between modules. (a) is a precedence choice that a reorder fixes. (b) is a limit of the data source, bats' run log, that the verdict cannot see past. Both are rated below.

#### F1. "partial" outranks "unresolved", so a log that is both sends the operator into a --resume that cannot finish the run

**Severity:** Minor
**Location:** `scripts/lib/run-log.sh:71-77` (consumers: `scripts/run-tests.sh:326-340`, `scripts/test-run-report.sh:139-144`)
**Move:** 2 (responsibility: what the verdict promises), 8 (where the rule lives)
**Confidence:** High (executed)

The verdict checks the count first, so a short log with an unresolved `status-filtered missed` line is "partial".

Under `--filter-status missed`, bats skips a test that the previous log lists as `status-filtered missed` and writes the line again (`/usr/libexec/bats-core/bats-exec-suite:245-247, 259-268`). The line therefore carries forward forever, and no `--resume` can resolve it.

Probe in `arch4/probeA.*`. The setup: `expected=3` and a prev-log that is gone. The newest log holds t1 as `status-filtered missed`, t2 as `passed`, and nothing for t3.
1. The report said "(stopped before its end) … Next: scripts/run-tests.sh --resume".
2. `--failed` refused and also pointed to `--resume`.
3. `--resume` ran t3, and its log carried t1's `status-filtered missed` line again, twice.
4. The report then said "Next: run the full selection again", and a second `--resume` exited 1.

The end state fails closed, so no failure is hidden. The cost is one wasted `--resume`, which on the Q-429 suite (the hours-long confined host run this branch exists to recover) can mean hours. The trigger needs a broken fold chain (a deleted log; override C7 means logs are never pruned) plus a stop, so it is rare.

The verdict's own comment already states the right precedence: "unresolved … only a full run helps". The code applies it only when the count is complete.

**Recommendation:** In `run_log_verdict`, test for `status-filtered missed` before the count, so that unresolved dominates partial. Every consumer inherits the change with no other edit. Add a case to the existing unresolved test in which the resumed log is also short.

#### F2. After a setup_file failure, "partial" never resolves, and the report labels a finished run as stopped and keeps advising --resume

**Severity:** Minor
**Location:** `scripts/lib/run-log.sh:67-77` (partial); `scripts/test-run-report.sh:76-80, 141-142`
**Move:** 2 (responsibility boundaries: what the verdict can know)
**Confidence:** High (executed)

bats writes no log line for the tests of a file whose `setup_file` fails, or of a file that does not parse. From the log alone, those tests look exactly like tests that were never reached.

Probe in `arch4/probeB.*`. The setup: two files, one with a failing `setup_file`.
1. A full run, and then two `--resume` runs, each ended with "Recorded 1 of 3".
2. Each time, the report said "(stopped before its end)", "0 failed", and "Next: scripts/run-tests.sh --resume". The runs had in fact ended, and each had a failure.
3. `--failed` refused, as on main.

The cause is not structural. It is the same class as the documented `teardown_file` limit (override row 2026-09-28, U1 F1 remainder): telling these states apart would need TAP parsing or an end-of-run marker, and the runner cannot write one because it `exec`s bats. The verdict is honest that the run is incomplete.

Two things are new on this branch:
- The report now gives operator advice, and its "partial" branch names only the "stopped" cause.
- `--resume` makes a loop possible: the same count after each resume, with nothing that says progress stopped.

The runner's `--failed` message already names both causes (rubric C1). The report's label and Next line do not.

**Recommendation:** No restructuring. Change the report's partial wording to name both causes, as `--failed`'s message does. For example: "stopped, or a setup_file failed / a file did not parse (see Not started / Partway); if a --resume leaves the same count, fix those files." Optionally, the report could flag "no progress" when the newest log adds no result over prev-log. That needs only data the report already reads.

#### F3. The `.bats/last-run` writer stays in the runner while its readers moved to the library

**Severity:** Informational
**Location:** `scripts/run-tests.sh:536-540`; `scripts/lib/run-log.sh:62-65`
**Move:** 3 (module boundary / data contract)
**Confidence:** High

The format is documented once, above the readers, and is written once. A third header line would mean editing both files. Missing the writer is safe, but missing the readers' `1,2d` would send the new header line through `test_file_path`. With one writer and one reader set, this is a reasonable stopping point.

**Recommendation:** None required. If the format ever changes (for example C11's per-file counts), move the writer into the library as `run_log_record` at the same time.

## Out of scope, noted for the rubric

- `run-tests.sh:327`'s unresolved message says the earlier result "is no longer in <prev_log>". In probe A, prev-log exists and never held the result; the missing log is further back in the chain. This is wording, so it goes to the fact-check.
- The report's display count of unresolved lines (`:72`, `^status-filtered`) also counts an unresolved `status-filtered failed` line, which the verdict treats as resolved. Only the display line is affected.

## What Looks Good

- The library now owns data, layout and decision, while the runner keeps the only writes. The split by responsibility (mutate / read and decide / present) is clean.
- The fix made both fact-check gaps single-site questions. Neither is drift, and each is a one-function change.
- The shared verdict is pinned by one test across all three consumers. Per the fix commit, the test fails when the branch is removed.
- `test_file_path` keeps the FILE and `--resume` admission paths identical.

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | "partial" checked before "unresolved": a short, unresolved log gets a `--resume` that cannot complete it (fact-check gap a) | Minor | `scripts/lib/run-log.sh:71-77` | High |
| 2 | After a setup_file failure "partial" never resolves; the report says "stopped" and loops on `--resume` (fact-check gap b; a data-source limit) | Minor | `scripts/lib/run-log.sh:67-77`; `scripts/test-run-report.sh:76-80,141-142` | High |
| 3 | `last-run` writer in the runner, readers in the library | Informational | `scripts/run-tests.sh:536-540`; `scripts/lib/run-log.sh:62-65` | High |

## Overall Assessment

The fix rounds hold. Prior F1 and F2 are resolved: one verdict and one set of `last-run` readers in the library, used by every consumer, with dependencies still pointing one way. The fix introduced no structural problem.

Neither Stage 1 gap is structural. Both live inside the now-shared `run_log_verdict`, so the runner and the report agree, and both fail closed.
- (a) is a precedence bug in one function. Checking "unresolved" first fixes it everywhere and saves a potentially hours-long wasted `--resume`.
- (b) is the inherited "bats writes no line" limit. It needs report wording, not restructuring.

The most important residue is F1, because it is a one-line reorder with a concrete time cost on the Q-429 run. No finding blocks a merge.

## Goal-Alignment Note
- Success criterion (restated verbatim): A markdown report at /workspace/.worktrees/wt-test-run-resume/docs/reviews/architecture-review-2026-12-08-test-run-resume-4ad9bf7c.md, structured per the architecture-review skill, first line `Commit: 4ad9bf7c`.
- Answered: yes. Prior F1 and F2 were checked and both hold. Both fact-check gaps were ruled on (neither is structural; each is Minor) and both were reproduced with probes. Nothing new is structural.
- Out of scope: the wording of `run-tests.sh:327` (fact-check) and the report's display count of unresolved lines; prose files and test bodies.
- Escalate: F1 and F2 duplicate the Stage 1 gaps (a) and (b), so dedupe them in the rubric. Rule (b) against the existing teardown_file override row, not as a new limit.
- Decisions I made: rated (a) Minor rather than Coupling, because after fe6e2ec7 it is a single-site precedence choice, not cross-module drift. Rated (b) Minor rather than Informational, because the report's advice can loop.
