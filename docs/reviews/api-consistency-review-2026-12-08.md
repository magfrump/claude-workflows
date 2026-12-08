Commit: 5f42828d

# API Consistency Review: feat/test-run-resume

**Scope:** `git diff main...HEAD` in `/workspace/.worktrees/wt-test-run-resume` (HEAD 5f42828d). The public surface is the new `--resume` flag and the changed messages in `scripts/run-tests.sh`, the new `scripts/test-run-report.sh` CLI, and the function names in `scripts/lib/run-log.sh`.
**Date:** 2026-12-08
**Based on:** `docs/reviews/code-fact-check-report.md` (merged k=3, 16 claims). Its Claims 1, 2 and 9 bear on this surface and are cited, not re-verified.

## Baseline Conventions

- **Runner flags** (`scripts/run-tests.sh:25-62`, `:161-192`): bare lowercase long flags (`--fast`, `--slow`, `--all`, `--failed`, `--jobs N`). Usage errors print a one-line reason, then `usage`, then exit 2. An unknown flag exits 1 (`:185-189`); that is older behaviour, not from this branch. A mode refusal starts with the flag (`--failed: ...`). A refusal goes to stderr with exit 1. A nothing-to-do outcome goes to stdout with exit 0 (`:467`). A non-fatal condition is `WARNING: ...` on stderr (`:283`, `:509`).
- **Sibling CLIs:** `scripts/confine-tests.sh` exits 2 for bad usage (`:76-77`, `:203-204`), and `-h|--help` prints the header comment (`:67`). `run-tests.sh` prints its help with `sed -n '2,/^$/{...}' "$0"` (`:180-182`). The `*-report.sh` name has a precedent in `scripts/skill-usage-report.sh`.
- **`scripts/lib/*.sh`:** kebab-case file names. All 12 other `.sh` files open with a shebang (`#!/bin/bash` or `#!/usr/bin/env bash`) and a header comment saying what the file is for. Functions carry a per-file prefix where the file defines a family: `rubric_parse`/`rubric_lines` (`rubric-check.sh`), `mig_*`/`conv_*` (`migrations.sh`), `rt_*` (`runtime-log.sh`). Mode 100644.
- **Callers:** `scripts/health-check.sh:416-447` calls the runner as `--fast --jobs N` and `--slow --jobs N`. It reads only the exit status and `RUN_TESTS_NOT_RUN_FILE`, and parses no message. `workflows/pr-prep.md:245` and `:351` name `scripts/run-tests.sh --failed` ("which runs serially"). `guides/test-hermeticity.md:139` shows `scripts/confine-tests.sh -- scripts/run-tests.sh --all`. In tests, `test/scripts/run-tests.bats:243, 252, 271, 282, 301, 416, 433` match `--failed` message text. `test/init-firewall-rules.bats:926` greps "did not complete", but that is an unrelated script.

## Name-Pattern Audit

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `--resume` | CLI flag | `--failed`, `--all`, `--jobs` | `scripts/run-tests.sh:162-168` | Consistent: a bare-word mode flag. Mutually exclusive with `--failed`, with the same no-category, no-FILE rule as `--failed` |
| `--resume: ...` message prefix | message | `--failed: no recorded run ...`, `--failed: no failed tests ...` | `scripts/run-tests.sh:292, 467` | Consistent. The new `mode_flag` makes the shared refusals print the right flag |
| `scripts/test-run-report.sh` | CLI | `skill-usage-report.sh`, `run-tests.sh`, `confine-tests.sh` | `scripts/*.sh` | Consistent: `<noun>-report.sh` |
| `test-run-report.sh -h/--help` | CLI flag | `run-tests.sh -h/--help`, `confine-tests.sh -h/--help` | `scripts/run-tests.sh:180-182`, `scripts/confine-tests.sh:67` | Consistent: the same `sed` idiom |
| `scripts/lib/run-log.sh` | lib file | `runtime-log.sh`, `log-format.sh`, `rubric-check.sh` | `scripts/lib/*.sh` | Consistent kebab-case. Near-collision with `runtime-log.sh` (finding 8) |
| `run_log_newest`, `run_log_folded`, `run_log_decode` | functions | `rubric_parse`, `rubric_lines`; `rt_open`, `rt_section`; `mig`, `conv_check` | `scripts/lib/rubric-check.sh`, `scripts/lib/runtime-log.sh`, `scripts/lib/migrations.sh` | Consistent: a per-file prefix. The suffixes mix adjective and verb, as `rubric_parse`/`rubric_lines` already do |
| `newest_log` (kept as a wrapper) | function | the same name on main | `scripts/run-tests.sh:264` (main: same) | Consistent: the old name stays, so no in-file caller changes |

No new environment variables, files under `.bats/` or exit-code meanings are added, apart from those named in the findings.

## Findings

#### 1. The documented stop-and-resume path does not lead to a resumable state

**Severity:** Minor (cross-reference. The fact-check already escalated this as Claim 1, so it should be fixed once, not twice)
**Location:** `scripts/test-run-report.sh:137`, `scripts/run-tests.sh:48-49`, `docs/working/questions.md:166`
**Move:** 3 (consumer contract)
**Confidence:** High (this rests on the fact-check's executed probe, which this review did not repeat)
**Legibility-target:** for-author

Evidence:
```
echo "Next: wait for the run, or stop it with kill -TERM on its bats process (Ctrl-C makes bats delete this log), then scripts/run-tests.sh --resume."
```
The fact-check, Claim 1, ran this. A TERM to the top `bats` PID leaves `bats-exec-suite`, the hung test and the `.bats/lock` flock alive. The report then still says "(in progress)", and the `--resume` it recommends exits 1 with "another run-tests.sh run is in progress". The report's `Next:` line is the CLI's guidance to its user, and in the exact Q-429 case it points to a command that refuses to run. From the API side, the three surfaces must change together. They are the report's Next line, the `--resume` help text and the Q-429 entry.

**Recommendation:** Name the process group (for example, `kill -TERM -- -<pgid>`) or the `bats-exec-suite` PID, in the same words on all three surfaces.

#### 2. `--failed`'s refusal now points to `--resume` for causes `--resume` cannot fix

**Severity:** Minor
**Location:** `scripts/run-tests.sh:319-321`
**Move:** 3 (consumer contract), 4 (error messages)
**Confidence:** Medium (reasoned from the code. A setup_file failure was not run.)
**Legibility-target:** for-author

Evidence:
```
      echo "--failed: the last run ($last_log) recorded $recorded of ${expected:-?} tests: it did not complete, or a setup_file failed or a file did not parse; run --resume to finish it, or the full selection without --failed" >&2
```
The message names three causes, then suggests `--resume` first for all of them. If a `setup_file` failed or a file did not parse, `--resume` (`--filter-status missed`) runs that file again. It most likely fails the same way and leaves the log incomplete again. The user then loops between `--failed` refusing and `--resume`. The text tests depend on is unaffected: `run-tests.bats:301` and `:433` match `*"... it did not complete"*`, which comes before the changed part. Both pass (run here, see What Looks Good).

**Recommendation:** Tie the hint to the cause, for example "run --resume to finish a stopped run; for a setup_file or parse failure, fix it and run the full selection".

#### 3. The "file no longer exists" notice goes to stdout with no `WARNING:` prefix

**Severity:** Minor
**Location:** `scripts/run-tests.sh:335`
**Move:** 4 (error consistency)
**Confidence:** High
**Legibility-target:** for-author

Evidence:
```
        echo "--resume: $file no longer exists; left out"
```
The runner's other non-fatal conditions are `WARNING: ...` lines on stderr (`scripts/run-tests.sh:283`, `:509`). This one goes to stdout among the TAP output. A caller that keeps stderr apart, as the Q-429 line now does by sending both to one file, or that scans for `WARNING:`, does not see it as a warning. The test at `run-tests.bats:673` matches on `$output`, which `run` merges, so moving the line to stderr keeps the test green.

**Recommendation:** `echo "WARNING: --resume: $file no longer exists; left out" >&2`. The informational `=== Resuming ... ===` header correctly stays on stdout.

#### 4. The report's documented exit status leaves out exit 2

**Severity:** Minor
**Location:** `scripts/test-run-report.sh:25`, `:37`
**Move:** 3 (documentation drift)
**Confidence:** High (fact-check Claim 9, all three replicates)
**Legibility-target:** for-author

Evidence:
```
# Exit status: 0 when a report was printed, 1 when there is no recorded run.
...
  *) echo "Usage: $0" >&2; exit 2 ;;
```
**Recommendation:** Add ", 2 for an argument other than -h/--help".

#### 5. `scripts/lib/run-log.sh` has no shebang, unlike every other lib shell file

**Severity:** Minor
**Location:** `scripts/lib/run-log.sh:1`
**Move:** 1 (baseline)
**Confidence:** High
**Legibility-target:** for-author

Evidence:
```
# shellcheck shell=bash
# Shared readers for the bats run logs scripts/run-tests.sh records in
```
All 12 other `scripts/lib/*.sh` files open with `#!/bin/bash` or `#!/usr/bin/env bash` (for example `scripts/lib/md-utils.sh:1` and `scripts/lib/runtime-log.sh:1`). The behaviour is the same: `health-check.sh:529` passes `-s bash`, and the file is only sourced. But it is the one lib file that differs.

**Recommendation:** Use `#!/usr/bin/env bash` like the newer libs, or leave it as is, knowing it sets a second convention.

#### 6. The report's failed-test names are an output contract that prints garbled text

**Severity:** Informational (cross-reference. Already escalated as fact-check Claim 2.)
**Location:** `scripts/lib/run-log.sh:59`, `scripts/test-run-report.sh:22-23`, `:128-132`
**Move:** 3
**Confidence:** High (fact-check, executed)
**Legibility-target:** for-author

Evidence:
```
        else if (c == "-" && (substr(s, 2, 2) in chr)) { out = out chr[substr(s, 2, 2)]; s = substr(s, 4) }
```
The header promises that a non-ASCII character "shows as bats wrote it ("-2014" for an em dash, say)". The code prints ` 14`. The owner is asked to send this report back for Q-429, whose hung test name ends in `…`. That makes the failure list the part of the output a person actually reads. This is noted here only because it is user-facing output. The fix belongs to the Claim 2 escalation.

#### 7. The two scripts now disagree on the exit code for a bad argument

**Severity:** Informational
**Location:** `scripts/test-run-report.sh:37` vs `scripts/run-tests.sh:185-189`
**Move:** 4
**Confidence:** High
**Legibility-target:** for-author

Evidence:
```
  *) echo "Usage: $0" >&2; exit 2 ;;            # test-run-report.sh
    -*)
      echo "Unknown flag: $1" >&2
      usage
      exit 1                                     # run-tests.sh (pre-existing)
```
The report follows `confine-tests.sh:76-77` (exit 2) and the runner's own other usage errors (exit 2). `run-tests.sh`'s unknown-flag exit 1 is the outlier, and it predates this branch. Nothing to change here. This is noted so nobody "fixes" the report to match.

#### 8. `run-log.sh` sits next to `runtime-log.sh`

**Severity:** Informational
**Location:** `scripts/lib/run-log.sh`
**Move:** 2 (naming)
**Confidence:** Medium
**Legibility-target:** for-author

Precedent: `<subject>-log.sh` as a lib name, used in `scripts/lib/runtime-log.sh` (the digest's runtime evidence, prefix `rt_`)

Evidence:
```
scripts/lib/run-log.sh
scripts/lib/runtime-log.sh
```
The name follows the kebab pattern, and the function prefixes (`run_log_` vs `rt_`) keep the two apart in code. The file names differ by four letters, though, and cover unrelated subjects, so tab completion or a quick `rg --files` can return the wrong one. No change is needed. A more specific name (`bats-run-log.sh`) would be clearer, but that is optional.

#### 9. The other docs that name the confined full run and the re-run commands do not mention the new tools

**Severity:** Informational
**Location:** `guides/test-hermeticity.md:139`, `workflows/pr-prep.md:351`
**Move:** 3 (documentation drift)
**Confidence:** High
**Legibility-target:** for-author

Evidence:
```
scripts/confine-tests.sh -- scripts/run-tests.sh --all
```
This is the command that hung and was lost in Q-429. The guide still shows it with no hint to send its output to a file or to use `test-run-report.sh`/`--resume`. `pr-prep.md:351`'s "`scripts/run-tests.sh --failed`, which runs serially" is still accurate, because `--failed` without `--jobs` is serial. No existing contract breaks.

**Recommendation:** Optionally, add one line to the guide pointing at `scripts/test-run-report.sh` and `--resume` for long confined runs.

#### 10. The Q-429 "rerun the same line" instruction overwrites the first attempt's output file

**Severity:** Informational
**Location:** `docs/working/questions.md:166`, `:169`
**Move:** 9 (idempotency of the documented operation)
**Confidence:** High
**Legibility-target:** for-owner

Evidence:
```
If it stops partway, rerun the same line with `--resume` in place of `--all`.
...
cd /home/magfrump/claude-workflows && scripts/confine-tests.sh -- scripts/run-tests.sh --all > .bats/q429-run.out 2>&1; scripts/test-run-report.sh
```
The `>` truncates `.bats/q429-run.out`, so the first attempt's TAP output is gone once the resume starts. The run log, which is what the report reads, survives, so the requested report is unaffected. Only the raw output is lost.

**Recommendation:** Use `>>` in the resume line, or a different file name.

## What Looks Good

- `--resume` copies `--failed` exactly. It is a bare flag, rejects category flags and FILE (exit 2 with a reason, then `usage`), combines with `--jobs`, and refuses to combine with `--failed`. The `mode_flag` variable makes every shared refusal name the flag the user typed, and the `--failed` texts stay byte-identical except for the incomplete-log hint.
- The exit codes follow the `--failed` pattern. Nothing to do is stdout with exit 0 (`:326` mirrors `:467`). No recorded run or no log of its own is stderr with exit 1.
- No caller breaks. `health-check.sh` uses only `--fast/--slow --jobs` and the exit status. `pr-prep.md`'s `--failed` references still hold. Every test that matches a changed message matches a part that did not change. A run here of `bats --filter 'killed partway|--resume' test/scripts/run-tests.bats` gave 7 of 7 ok, the two older `--failed` refusal tests included.
- `test-run-report.sh` matches its siblings: the `<noun>-report.sh` name, the same `-h/--help` idiom as `run-tests.sh`, exit 2 for bad usage like `confine-tests.sh`, and wording that matches the runner's ("Recorded N of M tests" against "recorded N of M tests").
- `lib/run-log.sh` follows the lib pattern of a per-file function prefix, and `run-tests.sh` keeps its `newest_log` name as a thin wrapper, so nothing inside the runner was renamed.

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | The documented TERM-then-`--resume` path refuses (fact-check Claim 1) | Minor (cross-ref) | `scripts/test-run-report.sh:137`, `scripts/run-tests.sh:48-49`, `docs/working/questions.md:166` | High |
| 2 | `--failed` refusal suggests `--resume` for setup_file and parse failures | Minor | `scripts/run-tests.sh:320` | Medium |
| 3 | "no longer exists; left out" goes to stdout with no `WARNING:` | Minor | `scripts/run-tests.sh:335` | High |
| 4 | Report's exit-status doc leaves out exit 2 | Minor | `scripts/test-run-report.sh:25` | High |
| 5 | `lib/run-log.sh` has no shebang, unlike the other lib files | Minor | `scripts/lib/run-log.sh:1` | High |
| 6 | Failed-test names garbled in report output (fact-check Claim 2) | Informational (cross-ref) | `scripts/lib/run-log.sh:59` | High |
| 7 | Bad-argument exit code: report 2, runner's unknown flag 1 (pre-existing) | Informational | `scripts/test-run-report.sh:37` | High |
| 8 | `run-log.sh` near-collides with `runtime-log.sh` | Informational | `scripts/lib/run-log.sh` | Medium |
| 9 | Hermeticity guide and pr-prep do not point to the report or `--resume` | Informational | `guides/test-hermeticity.md:139` | High |
| 10 | Q-429 resume line overwrites the first output file | Informational | `docs/working/questions.md:169` | High |

## Overall Assessment

The branch fits the codebase's CLI conventions well. `--resume` copies `--failed`'s grammar, exit codes and message prefixes. `test-run-report.sh` matches its sibling scripts in name, help and usage exit code. The lib's function prefix follows the lib pattern. No existing caller or test breaks: `health-check.sh` parses no runner message, and the changed `--failed` refusal keeps the part the tests match. Nothing here is Breaking or Inconsistent. The consumer-facing risk is in the guidance the new surfaces print. The stop-and-resume advice is already escalated by the fact-check. The `--failed` hint is too broad, and one warning goes to the wrong stream with the wrong prefix. All of these are one-line fixes in place.

## Goal-Alignment Note

- **Success criterion (verbatim):** "A markdown report saved to /workspace/.worktrees/wt-test-run-resume/docs/reviews/api-consistency-review-2026-12-08.md (first line `Commit: 5f42828d`), structured per the api-consistency-reviewer skill."
- **Answered:** Yes. The report is at that path with that first line, and has the skill's sections (Baseline, Name-Pattern Audit, Findings, What Looks Good, Summary Table, Overall Assessment). Each finding carries Severity, Location, a verbatim Evidence block, Confidence and Legibility-target. The callers named in the brief were checked: `health-check.sh` parses no message, `pr-prep.md`'s `--failed` references still hold, and every test that matches the changed `--failed` refusal passes (run here, 7/7).
- **Out of scope:** Whether the fold and resume logic is correct (fact-check, other critics). Performance of `bats --count` per file in the report. Security of the `.bats/fold.*` temp file. A hostile-author framing (S1).
- **Escalate:** None new. Findings 1 and 6 repeat the fact-check's existing escalations (Claims 1 and 2) and are linked to them, not re-filed.
- **Questions/Decisions:** None.
