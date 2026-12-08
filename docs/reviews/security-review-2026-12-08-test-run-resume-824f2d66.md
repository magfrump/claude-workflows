Commit: 824f2d66

# Security Review: feat/test-run-resume (confirming pass after the fourth fix round)

**Scope:** branch diff `git diff main...HEAD` at 824f2d66 (scripts/run-tests.sh, scripts/lib/run-log.sh, scripts/test-run-report.sh, test/scripts/run-tests.bats, test/skills/eval-helpers-gating.bats, guides/test-hermeticity.md, docs/working/questions.md, docs/working/questions-archive.md). docs/reviews/ is context only. Focus: what 8d2abc86 changed (`RUN_LOG_COUNT_RE`, the verdict order, the report's label and counts).
**Date:** 2026-12-08
**Based on:** Stage 1 code-fact-check at 824f2d66 (`docs/reviews/code-fact-check-report-r1..r3.md`: 0 Incorrect, comment wording only); prior pass `docs/reviews/security-review-2026-12-08-test-run-resume-4ad9bf7c.md` and rubric `docs/reviews/code-review-rubric-2026-12-08-feat-test-run-resume.md` (context only); threat model `main:docs/constraints.md` S1/H1 as pasted in the review brief.

**User goal:** Get a comprehensive code review of branch feat/test-run-resume before merging it to main.

## Trust Boundary Map

```
B1: [.bats/last-run file list]                    → [--resume: -e, then test_file_path (realpath -e, under test/), run-tests.sh:334-350] → [exec bats, run-tests.sh:536]
B2: [newest run log + prev-log named in last-run] → [lock held; run_log_folded → mktemp in .bats/ → chmod --reference → mv, run-tests.sh:302-310] → [log bats' --filter-status reads]
B3: [.bats/last-run expected= + results count]    → [run_log_verdict, run-log.sh:73-80: unresolved first, then RUN_LOG_COUNT_RE and -ne] → [--failed / --resume gate, report "Next:" line] (moved: order and guard changed in 8d2abc86)
B4: [.bats/last-run expected= in the report]      → [RUN_LOG_COUNT_RE before -eq and $(( )), test-run-report.sh:76, 83] → [report label and "without a result" count] (moved: guard changed in 8d2abc86)
B5: [.bats/last-run text]                         → [run_log_field: literal key in a sed script, run-log.sh:65] → [expected / prev_log values]
B6: [argv: --resume/--failed/category/FILE]       → [mutual-exclusion checks, run-tests.sh:187-201] → [mode selection]
```

Input sources:

```
S1: argv to run-tests.sh / test-run-report.sh    — request-time    — trusted (same-uid operator/loop); validated for shape
S2: .bats/last-run (expected=, prev-log=, files)  — runtime-mutable — UNTRUSTED toward exec (bats file args), bash arithmetic
                                                    and gate decisions; display-only in the report. Written only by the runner
                                                    (expected= from `bats --count`, or "?"); honest-slip reach: a copied checkout, a hand edit
S3: run-log contents (bats-written lines)         — runtime-mutable — UNTRUSTED toward the fold output and the verdict
S4: run-log file names                            — runtime-mutable — path construction under RUN_LOG_DIR only
S5: test-file contents under test/                — code in checkout — same trust as the branch (H1 interim exception)
S6: REPO_ROOT / TEST_DIR (pwd -P of script dir)   — deploy-time     — trusted
S7: run_log_field's key argument                  — code-constant   — trusted: literals `expected` / `prev-log` at all 4 call sites
```

What enters: 8d2abc86 did not add a boundary. It tightened the guard on S2's `expected=` before every arithmetic use (B3, B4) to `^(0|[1-9][0-9]{0,17})$`, which rejects leading zeros and anything past 18 digits, so bash never parses the value as octal and never overflows. It also moved the `unresolved` test ahead of the count test, so a log with a lost earlier result is refused whatever its count. Both changes move the gate toward refusal.

## Findings

#### F1: A hand-written `.bats/last-run` or planted run log still steers the fold and the verdict (out of scope)

**Severity:** Informational, out of scope (constraints S1)
**Location:** `scripts/run-tests.sh:292-352`, `scripts/lib/run-log.sh:24-80`
**Boundary:** B1, B2, B3
**Move:** #1 (runtime-mutable ⇒ compromise-reachable)
**Confidence:** High

This is the prior passes' F3, unchanged. Same-uid code that deliberately writes `prev-log=../..`, plants `passed` lines or sets a low `expected=` can make `--failed` or `--resume` accept a log they should refuse. That needs a deliberately hostile loop or planted files, so it is out of scope (constraints S1) and does not count toward any HALT.

**Recommendation:** None for this branch.

No other findings. The prior pass's F1 (the octal and overflow fail-open) is fixed, as shown below. Its F2 (`run_log_field` puts its key into a sed script) is now marked in the comment at `run-log.sh:62-64` ("<key> is a literal"), and all 4 call sites still pass literals. It stays latent hardening and is not re-filed.

## Untested bypass candidates

Guardrails 8d2abc86 changed: `RUN_LOG_COUNT_RE` in `run_log_verdict` (B3) and in the report (B4), and the unresolved-before-partial order (B3). Every candidate was tested. None is untested:

- `expected=` as `08`, `09`, `02`, empty, `?`, ` 2`, two lines (`2\n2`), `a[$(echo PWNED>&2)]`, a 19-digit value, a 20-digit value that wraps to 2 (`18446744073709551618`) and an 18-digit value, all against 2 results: **executed** (sourced `run-log.sh`, bash 5). Each returned `partial`. `2` returned `complete`. Before 8d2abc86, `08` and the 20-digit value returned `complete` (the prior F1). Nothing printed `PWNED`.
- An unresolved `status-filtered missed` line with a count that is short, exact, or `08`: **executed**. Each returned `unresolved`. The order change holds.
- Empty results with `expected=0` returned `complete`. With `expected=1` they returned `partial`. The runner writes `expected=0` only for a selection with no tests, where "nothing to resume" is true.
- End to end, in a scratch checkout under the probe dir, with `expected=08` and a log holding 1 of 3 results: **executed**. The report printed "(stopped before its end, or a setup_file failed)", "Recorded 1 of 08 tests" with no bash error, and "Next: …--resume". `--failed` refused ("recorded 1 of 08 tests … Run --resume"). `--resume` went ahead ("Resuming … 1 of 08 tests recorded") and stopped only at the scratch fixture's missing category tag. So the gate fails closed.
- Branch tests: **executed**. The 10 new tests in `test/scripts/run-tests.bats` (filter `resume|test-run-report|resumed log|short and with`) all passed under `TMPDIR` in the probe dir. That includes "a log both short and with a lost earlier result gets a full run, not a --resume" (the order change) and "--resume refuses a .bats/last-run that names a file outside test/" (B1).

## Endorsement Claims

- **Claim:** For every `expected=` value outside `^(0|[1-9][0-9]{0,17})$`, `run_log_verdict` returns `partial` or `unresolved`, never `complete`, and the report evaluates no arithmetic on it.
  **Location:** `scripts/lib/run-log.sh:73-80`, `scripts/test-run-report.sh:76, 83`
  **Evidence:** executed
  **Verified:** the 14 values listed above against the sourced function, and the end-to-end `expected=08` probe of the report, `--failed` and `--resume`.
  **Not verified:** values containing NUL or invalid UTF-8 bytes (bash `=~` under a non-C locale). These are untested, and the regex anchors would still have to match the whole string.
  **route: code-fact-check**

- **Claim:** A results set that holds a `status-filtered missed` line makes `--failed` and `--resume` exit 1 and the report advise a full run, whether the count is short or exact.
  **Location:** `scripts/lib/run-log.sh:77`, `scripts/run-tests.sh:313-319`, `scripts/test-run-report.sh:140-141`
  **Evidence:** executed
  **Verified:** branch tests 8 and 10 (exact and short count), and the function probes.
  **Not verified:** a chain of three or more resumes in which a middle log was removed (only one level is folded; tests cover the two-level case).
  **route: code-fact-check**

- **Claim:** `--resume` passes to bats only paths that `test_file_path` resolved with `realpath -e` to under `$(realpath -e "$TEST_DIR")/`. 8d2abc86 changed only the comments at this site.
  **Location:** `scripts/run-tests.sh:223-241, 334-350`
  **Evidence:** executed
  **Verified:** `git diff 4ad9bf7c..HEAD -- scripts/run-tests.sh` shows only comment and message changes here; branch test 7 passed.
  **Not verified:** a `test/` directory that is itself a symlink swapped between the check and `exec bats` (a TOCTOU that needs a concurrent hostile writer, out of scope under S1).

## Primitive sweep

Primitive: arithmetic evaluation of read values (`[[ -ne/-eq/-gt/-ge ]]`, `$(( ))`)
| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `scripts/lib/run-log.sh:78` `"$n" -ne "$2"` | S2 expected | `RUN_LOG_COUNT_RE` (short-circuit `\|\|`) | cleared (executed): prior F1 fixed |
| `scripts/test-run-report.sh:76` `"$recorded" -eq "$expected"` | S2 expected | `RUN_LOG_COUNT_RE` (short-circuit `&&`) | cleared (executed) |
| `scripts/test-run-report.sh:83` `$((expected - recorded))` | S2 expected | `RUN_LOG_COUNT_RE` | cleared (executed) |
| `scripts/test-run-report.sh:82, 101, 103-104`; `run-log.sh:127` | wc/awk counts, S5-derived totals (`^[0-9]+$`) | numeric by construction | cleared |

Primitive: sed program text built from a variable
| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `scripts/lib/run-log.sh:65` `sed -n "s/^$2=//p"` | S7 | callers pass literals; comment now says so | cleared (prior F2, latent) |
| `scripts/run-tests.sh:294-295`, `scripts/test-run-report.sh:42-43` | S7 | literal keys | cleared |

Primitive: process exec with file-path arguments
| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `scripts/run-tests.sh:536` `exec bats … "${files[@]}"` (resume path) | S2 | `-e` + `test_file_path` + category filter | cleared (executed, test 7) |
| `scripts/run-tests.sh:536` (FILE / full-run path) | S1, S5 | `test_file_path` / `find "$TEST_DIR"` | cleared |
| `scripts/run-tests.sh:525` `bats --count "${files[@]}"` | S2, S5 | same file set | cleared |

Primitive: file write / rename
| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `scripts/run-tests.sh:304-308` mktemp, chmod --reference, mv over the log | S3, S4 | lock held; tmp outside the log dir; EXIT trap | cleared (code unchanged since 4ad9bf7c; tests 1, 2 exercise it) |

Primitive: shell re-parse (`eval`, `sh -c`): none in the diff's code (`rg` over the three scripts).

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| 1 | Hand-written last-run or planted log steers the fold and verdict | Informational, out of scope (constraints S1) | B1, B2, B3 | `scripts/run-tests.sh:292-352` | High |

## Overall Assessment

The fourth fix round holds and adds no security surface. `RUN_LOG_COUNT_RE` closes the prior pass's F1. `08`, `09` and wrapping 20-digit values now give `partial`, so the runner's `--failed` refuses and `--resume` goes ahead, in both cases toward doing more work, and the report's arithmetic no longer errors. Executed in function probes and end to end. Checking unresolved before partial means a log with a lost earlier result is refused at any count. That is stricter, not looser, and branch test 10 covers it. The report's label now uses the same guard and count as the verdict, so the two cannot disagree on a malformed count. B1 and the fold's write path changed only in comments. No HALT pattern matched. There are no findings at Medium or above within the code paths read. Endorsements 1 to 3 are executed, each with its next hop named. Safe to merge on security grounds.

Side observation, not about the branch's code: `git status` in this worktree shows `docs/reviews/code-fact-check-report-r1..r3.md` staged as deleted and also untracked. Another session's index operation probably did this. This pass did not touch them. The orchestrator should check before committing.

## Goal-Alignment Note
- Success criterion (restated verbatim): A markdown report at /workspace/.worktrees/wt-test-run-resume/docs/reviews/security-review-2026-12-08-test-run-resume-824f2d66.md, structured per the security-reviewer skill, first line `Commit: 824f2d66`.
- Answered: yes. 8d2abc86's fixes hold: RUN_LOG_COUNT_RE fails closed, and the unresolved-first order was executed. Nothing new above Informational.
- Out of scope: hostile-author steering of `.bats/` (F1, constraints S1). Won't-Fix rows were not re-raised, because the code under them is unchanged or now stricter.
- Escalate: nothing (no HALT). The staged-deletion state of the r1..r3 fact-check reports in the worktree index is worth a check before committing.
- Decisions I made: I did not re-file the prior pass's F2 (sed key), because its comment fix landed and the call sites are unchanged. I treated `expected=0` with empty results as `complete`, which is correct for an empty selection.
