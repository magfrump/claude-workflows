Commit: d6fb1187

# Architecture Review: feat/test-run-resume (final confirming pass)

**Scope:** `git diff main...HEAD` in `/workspace/.worktrees/wt-test-run-resume` (HEAD d6fb1187), docs/reviews excluded. In scope: `scripts/lib/run-log.sh` (new module), `scripts/test-run-report.sh` (new CLI), `scripts/run-tests.sh` (`--resume`, fold, shared reader). Prose (`docs/working/*`, `guides/test-hermeticity.md`) and test bodies were read as context only.
**Date:** 2026-12-08
**Based on:** this pass's Stage-1 replicates `docs/reviews/code-fact-check-report-r1.md`, `-r2.md`, `-r3.md` (Commit: d6fb1187; the merged report on disk is still pass 2's, Commit: fea67298); prior-pass records `docs/reviews/architecture-review-2026-12-08.md` (5f42828d) and `docs/reviews/code-review-rubric-2026-12-08-feat-test-run-resume.md`. These are context only.

**Scope check:** applies. The diff adds a module and a CLI, and it changes a persisted contract: the runner rewrites bats' run log in place, and `.bats/last-run` now has three readers.

**Trust-boundary cross-reference:** active. `docs/reviews/security-review-2026-12-08.md` (Commit: `5f42828d`, which predates this diff's fix rounds, so its boundaries may be stale) maps B3: `[.bats/last-run + run logs (no lock)] → [test-run-report.sh parsing] → [operator terminal / next command]`. Finding F1 sits on B3.

## Dependency Map

```
scripts/confine-tests.sh ─wraps─▶ scripts/run-tests.sh ──exec──▶ bats 1.8.2
                                     │ sources test/lib/hermetic-env.bash, test/skills/runner-contract.bash (pre-existing)
                                     │ sources scripts/lib/run-log.sh  (run_log_newest, run_log_folded, run_log_results)
                                     │ writes .bats/last-run, folds .bats/.bats/run-logs/<newest> in place, holds .bats/lock
scripts/test-run-report.sh ──sources──▶ scripts/lib/run-log.sh (run_log_newest, run_log_results, run_log_count, run_log_names)
                           ── reads .bats/last-run and the newest log; probes .bats/lock. It no longer runs bats.
scripts/lib/run-log.sh ── leaf: functions only. It copies two bats-preprocess regexes and bats_encode_test_name (bats 1.8.2).
```

- The dependency direction is sound. `run-log.sh` is a leaf with no project imports, both scripts depend on it, and there is no cycle.
- Since pass 1, the report has dropped its runtime dependency on the `bats` binary: `bats --count` per file became `run_log_count`. In exchange, the library now carries a copy of bats 1.8.2 internals (see F3).
- **One reader for recorded results.** `run_log_results` is now the only code that turns a log into per-test results. All four uses go through it: the runner's `--failed` gate (`run-tests.sh:331`), its `--resume` gate (same line), its `--failed` file pick (`:486`), and the report (`test-run-report.sh:74`). The pass-1 split, `sort -u` against a last-wins map, is gone.
- **Record rules still in two places.** Three things are still decided separately in each script: parsing `.bats/last-run`, judging whether the run is complete, and choosing the next command (F1, F2).

## Findings

#### F1. The decision about what to run next is still made in two places, and the report omits the runner's "unresolved missed" rule

**Severity:** Coupling
**Location:** `scripts/run-tests.sh:334-350` (gates); `scripts/test-run-report.sh:76-95, 147-156` (verdict and Next line)
**Move:** 2 (responsibility boundaries), 7 (coupling surface)
**Confidence:** High (executed)

The runner applies three acceptance rules to a log:
- (a) the log is not the previous run's log (`last_log != prev_log`);
- (b) the recorded count equals `expected`;
- (c) for `--failed` only, the log holds no unresolved `status-filtered missed` line (`:341-345`).

The report re-implements (a) and (b) itself (`:64`, `:84`) but not (c). Its `unresolved` count (`:81`) is display-only and never reaches the Next line.

I ran a probe in a scratch copy: `last-run` with expected=2 and a missing prev-log, and a newest log holding one unresolved `status-filtered missed` line and one `failed` line.
- The report printed `(ended)`, then `Next: scripts/run-tests.sh --failed re-runs the 1 failed tests.`
- The runner's `--failed` refused, with exit 1 and "run the full selection without --failed".
- With the second line `passed` in place of `failed`, the report printed `Every test passed.`, directly under its own line "1 skipped by --failed/--resume with no earlier result".

The runner disagrees with itself too. `--resume`'s "nothing to resume" branch (`:348-350`) checks only (b) and tells the user "--failed re-runs its failures", the command its own gate then refuses. So in this state the report and `--resume` both point the user to `--failed`, and `--failed` refuses.

This is the drift that pass-1 F1 (rubric row A2) predicted. A2 fixed the shared count. It did not move the verdict into the library, so the A3 fix landed in one consumer only. Stage-1 replicate r2 records the same residue (Claim 17b).

The trigger needs a broken fold chain, meaning a deleted log, which override C7's never-prune rule makes rare. Nothing is lost when it happens: the runner fails closed. But the report is the operator's guide for the Q-429 recovery (the host test run being recovered after a crash), and the next rule added to the runner will drift the same way.

This sits on `B3` from `docs/reviews/security-review-2026-12-08.md` (Commit: `5f42828d`, which predates this diff's fix rounds, so the boundary may be stale): the report's output is the operator's next command. The recommendation below narrows what crosses B3 and does not move it.

**Recommendation:**
- Add one `run_log_verdict` to `run-log.sh`, taking the results, `expected`, `last_log` and `prev_log`, and returning `none`, `partial`, `unresolved` or `complete`.
- Have the runner's `--failed` and `--resume` gates and the report's verdict and Next line all branch on it. For `unresolved`, the report's Next should say to run the full selection.
- Extend the test "--failed refuses a resumed log whose earlier results are gone" (`test/scripts/run-tests.bats:717`) to assert that the report does not advise `--failed` there.

#### F2. The `.bats/last-run` format is known at six sites in three files

**Severity:** Minor
**Location:** writer `scripts/run-tests.sh:547-551`; readers `scripts/run-tests.sh:309-310, 346, 366`, `scripts/lib/run-log.sh:65` (`FNR > 2`), `scripts/test-run-report.sh:52-55`
**Move:** 3 (module boundary / data contract)
**Confidence:** High

The record is two `key=` header lines followed by file paths. Every reader hard-codes that layout: `sed -n 's/^expected=//p'`, `sed -n 's/^prev-log=//p'` and `sed '1,2d'` in both scripts, and `FNR > 2` in the library.

Adding a header line would mean editing all of these sites. One example is the per-file counts that the C11 override row (the deferred plan to store per-file counts) would need. Missing a site does not fail the same way everywhere:
- A missed `FNR > 2` is harmless.
- A missed `sed '1,2d'` at `:366` sends the new header line through `test_file_path`, so `--resume` refuses every run.

The library already takes `$LAST_RUN` as an argument and parses its layout, so the format knowledge has crossed into the module without a reader to own it. Pass-1 F1 recommended that reader, and it was not taken.

**Recommendation:** Add `run_log_last_run <file>` to `run-log.sh` to set `expected`, `prev_log` and a `files` array. Use it in both scripts and inside `run_log_results`. If F1's `run_log_verdict` is added, it can share that reader.

#### F3. The report's names and per-file totals now depend on a copy of bats 1.8.2's preprocessor

**Severity:** Informational
**Location:** `scripts/lib/run-log.sh:71-127`
**Move:** 1 (dependency direction), 7 (coupling surface)
**Confidence:** Medium

`RUN_LOG_TEST_RE`, `RUN_LOG_TEST_RE_COMMENT` and `run_log_encode` copy bats-preprocess internals, which are not part of bats' interface. The trade is reasonable:
- It removed 11-17 s of `bats --count` per report and any execution of suite code.
- The copy is used only for display; the runner's gates still use `bats --count` and bats' own filter.
- The test at `test/scripts/run-tests.bats:681` runs real bats on fixtures, so drift for the covered forms after a bats upgrade would show as a red test, not a silent mislabel.

What is left is version coupling outside a manifest: nothing records that a bats upgrade must re-check these lines.

**Recommendation:** None required. Optionally, name `run-log.sh` in the Dockerfile comment (`devcontainer-config/Dockerfile`) next to the `bats` install line, so whoever upgrades bats sees the copy.

## Prior fixes: do they hold?

- **A2 / pass-1 F1 (shared reader): holds for counting, partial for verdicts.** `run_log_results` is the only results reader (four uses, listed in the Dependency Map). The verdict and `last-run` parsing are still duplicated (F1, F2 above).
- **A3 / pass-1 F2 (fold chain): holds in the runner.** The header names the never-prune dependency (`run-tests.sh:94-98`), and `--failed` fails closed on unresolved `missed` lines (`:341-345`, tested at `:717`). The report and `--resume` do not mirror it (F1).
- **A14 (`--failed` file pick through the shared reader): holds.** `:486` reads `$results`. The pick (results restricted to `last-run`'s files, last line wins) agrees with bats' own pick from the folded log, because a same-second appended log is refused earlier at `:311`. The comment at `:485` ("Log lines are `failed <absolute file>\t<test id>`") still describes the raw log, not `$results`' `<state>\t<file>\t<name>` rows. That is a stale comment, already recorded by replicates r2 (Claim 13) and r3 (Claim 17), and not a structural problem.
- **R3 (empty prev-log): holds structurally.** The `FILENAME == ARGV[1]` split is local to `run_log_folded`, and every consumer inherits it through `run_log_results`.
- **C11, C12 (Won't-Fix):** not made worse. `last-run`'s format is unchanged, and the mode checks are the same booleans at the same sites.

## What Looks Good

- `run_log_results` is a single, test-covered reader of results, and it carries its contract in its comment: one row per test, last line wins, unresolved lines passed through.
- The fold stays in the runner, under the lock, which is the only writer. The report folds in memory and writes nothing. The responsibilities split cleanly: the runner mutates, the library reads, the report presents.
- `test_file_path` turned an inline block into a named check that both FILE arguments and `--resume`'s record reuse, so the two paths cannot diverge.
- The report no longer runs bats or suite code, which shrinks its dependency surface to the library and two files.

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | Next-command verdict decided twice; report (and `--resume`'s message) omit the unresolved-missed rule and advise a `--failed` the runner refuses | Coupling | `scripts/test-run-report.sh:76-95,147-156`; `scripts/run-tests.sh:334-350` | High |
| 2 | `.bats/last-run` layout known at six sites in three files | Minor | `scripts/run-tests.sh:309-310,346,366,547-551`; `scripts/lib/run-log.sh:65`; `scripts/test-run-report.sh:52-55` | High |
| 3 | Copy of bats 1.8.2 preprocessor internals, guarded only by a fixture test | Informational | `scripts/lib/run-log.sh:71-127` | Medium |

## Overall Assessment

The fix rounds improved the structure. The shared library now owns the one thing both scripts must agree on most, the per-test results. Dependencies point one way, and the report lost its dependency on the bats binary.

The single important concern is F1. The library owns the data but not the decision, so the report and `--resume`'s message can still advise a command that the runner's `--failed` gate refuses. I reproduced this with a deleted log in the fold chain. The runner fails closed, so nothing is lost; the cost is wrong operator guidance, rare under the never-prune rule. A `run_log_verdict` in the library fixes it in place, about 15 lines plus one test assertion, with no restructuring. F2 is the same cleanup applied to the record's format, and F3 needs no action.

## Goal-Alignment Note
- Success criterion (restated verbatim): A markdown report saved to /workspace/.worktrees/wt-test-run-resume/docs/reviews/architecture-review-2026-12-08-test-run-resume-final.md, structured per the architecture-review skill, first line `Commit: d6fb1187`.
- Answered: yes. Prior fixes checked (A2, A3, A14, R3, C11, C12); the three focus areas are covered; one Coupling and one Minor residue found, F1 executed.
- Out of scope: the stale comment at `run-tests.sh:485` (a fact-check matter, already in r2/r3); prose files and test bodies.
- Escalate: F1 overlaps fact-check r2 Claim 17b, so deduplicate in the rubric.
- Decisions I made: rated F1 Coupling rather than Minor, because it is the pass-1 A2 drift recurring even though the trigger is rare; the alternative was Minor because the runner fails closed.
