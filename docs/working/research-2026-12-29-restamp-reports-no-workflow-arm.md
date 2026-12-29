# Research: re-stamp the 174 report stamps written before the no-workflow arm

- **Goal**: The health check prints no "the shared harness … changed since generation" warning for the stored skill reports: 174 `.stamp` files get the current harness hash in place of the previous one, and no report is generated again.
- **Problem framing**: The stamps record a harness hash from before a change (the no-workflow arm) that leaves the default arm's `claude` runs as they were, so the warning is noise that hides a new one. Considered and discarded: the reports are stale and need regenerating (the probe in P2 finds every run's inputs identical before and after, so regenerating would add only run-to-run churn; the brief also rules it out).
- **Project state**: Third re-stamp of report stamps · follows the 2026-11-20 one (81 stamps, 88c695fd) and the 2026-11-25 one (5 stamps, fb75ff9e) · not blocked (cite: d579db1d)
- **Task status**: complete (re-stamped in 72047e93, tested; the review is in `docs/reviews/code-review-rubric-2026-12-29-restamp-reports-no-workflow-arm.md`)

Brief: `docs/working/briefs/2026-12-29-restamp-reports-no-workflow-arm.md` at b6ca485b · Branch: `test/restamp-reports-no-workflow-arm` (dispatched at b6ca485b) · Date: 2026-12-29

## What exists

- `report_stamp` (`test/skills/runner-contract.bash`) writes a `format 2` line, then `skill`, `runner`, `fixture` and `harness` hash lines. `check_report_stamp` fails on a changed format, skill, runner or fixture line and only warns on a changed harness line. [observed]
- `_stamp_harness_hash` (same file) hashes `generate-reports.bash` and `transcript.jq` with comment and blank lines dropped, plus the runner settings (`RUNNER_ALLOWED_TOOLS`, `reset_runner_settings`, `check_runner_settings`). It is one hash for the whole harness, so one code-line edit makes every stamp warn. [observed]
- The check runs once per test that loads a report (`load_eval_report` in `test/skills/eval-helpers.bash`, the format suites' loader in `test/skills/helpers.bash`), so one old stamp can print many lines. [observed]

## Invariants

- The warning must stay able to fire on a harness change that alters output (H2 in `docs/constraints.md`: a gate or boundary is never present but inert). Only data changes here; the case "a changed harness warns but does not fail; a comment-only edit is silent" in `test/skills/eval-helpers-freshness.bats` tests the warning and must stay green. [observed]
- A stamp's `skill`, `runner` and `fixture` lines tie a report to its inputs and are not touched. [observed]
- The ten stamps under `test/skills/divergent-design/output/` stay as they are (brief, out of scope).

## Preconditions (brief criterion 1)

All three hold, for all 22 skills. Commands ran at b6ca485b, in bash scripts in the session scratchpad.

### P1: every hashed difference between the old hash and the current one is accounted for: holds

A script took each commit's own `generate-reports.bash`, `transcript.jq` and `runner-contract.bash` (`git show <commit>:<path>`), sourced that commit's `runner-contract.bash` and called its `_stamp_harness_hash`:

```
8abd0b51     2c1d5c13a464cb4f8af9a996cf194501b0661017980e363f92b98a4247c73d9b
846eee77     2c1d5c13a464cb4f8af9a996cf194501b0661017980e363f92b98a4247c73d9b
0f0912f1^    2c1d5c13a464cb4f8af9a996cf194501b0661017980e363f92b98a4247c73d9b
0f0912f1     03fe0500a2b6381469c722af0735b4f878141dceeb98d582e6b89f2585f29086
a4d677a8     3cb4b7bfbe4b4d5e3ea1afe4d367027efbbf76f1d5c7e33202e389bdadf57b1b
3147a00a     1bc81a33e3018b63e98f0b521c10dbde6c899ea46c67a72167a65f0af1e70ea0
d579db1d^1   2c1d5c13a464cb4f8af9a996cf194501b0661017980e363f92b98a4247c73d9b
d579db1d     1bc81a33e3018b63e98f0b521c10dbde6c899ea46c67a72167a65f0af1e70ea0
HEAD         1bc81a33e3018b63e98f0b521c10dbde6c899ea46c67a72167a65f0af1e70ea0
live tree    1bc81a33e3018b63e98f0b521c10dbde6c899ea46c67a72167a65f0af1e70ea0
```

`2c1d5c13…` is the harness from the web-tools grant (8abd0b51, merged to main in 6c0563b5) up to the parent of 0f0912f1. The commits after 846eee77 that touch the three files are exactly three, plus merges:

```
$ git log --full-history --no-merges --format=%h 846eee77..HEAD -- test/skills/generate-reports.bash test/skills/transcript.jq test/skills/runner-contract.bash
3147a00a9
a4d677a8d
0f0912f1e
$ git diff --stat 846eee77 0f0912f1^ -- <the same three files>
(no output)
```

`git diff 0f0912f1^ HEAD -- <the same three files>` was read in full. `transcript.jq` does not change. In `runner-contract.bash` only comments and one line of `skill_has_reports` change, and neither is hashed. So the whole hashed difference is in `generate-reports.bash`:

| Hashed change | With `REPORT_ARM` unset |
|---|---|
| `REPORT_ARM` defaults to `skill`; a `case` sets `ARM_SUFFIX` or refuses another value | `ARM_SUFFIX` is empty |
| The four output paths come from `out_stem`, which ends in `ARM_SUFFIX` | the same paths |
| An `arm` line is appended to the stamp of another arm | not appended |
| `--system-prompt-file "$SKILL_FILE"` is added in an `if` for the skill arm | added, in the same position |
| `fixture_base` runs only for the skill arm | runs |
| A fixture whose name ends in `.no-workflow` is refused | no such fixture |
| The two progress lines name the arm; the closing hint is in an `if` | log text only |

### P2: the default arm's command, standard input, readable files and report content are unchanged: holds

A script ran the generator of 0f0912f1^ and the one of HEAD at the same absolute path, in a copy of the repo, with a clean environment (`env -i`, `REPORT_ARM` unset) and a stub `claude` first on `PATH`. The stub records each argument, the environment, every file, directory and symlink in its working directory with mode and sha256, the temp repo's commit and tree ids (commit dates pinned), and standard input. Its reply holds a hash of its arguments and input, so a changed input would also show in the report. No real `claude` ran. The brief asks for some runners; the script ran all 23, every fixture:

```
transcript.jq identical
old: calls 179, reports 179, stamps 179, transcripts 14, failed 0
new: calls 179, reports 179, stamps 179, transcripts 14, failed 0
```

For each skill, `diff -r` of the recorded calls prints nothing, `diff -r` of the output folder without the stamps prints nothing (same names, same reports, same transcripts), and the stamps differ only in the harness line, `2c1d5c13…` against `1bc81a33…`. Grouped by what the brief names:

| Case | Skills (fixtures) | Old against new |
|---|---|---|
| `inline` mode, no tools | ai-personas-critique 7, business-plan-critique-market-sizing 7, -moat 7, -unit-economics 7, cowen-critique 7, dependency-upgrade 6, design-space-situating 6, pre-mortem 7, tech-debt-triage 6, what-if-analysis 6, yglesias-critique 7 | same |
| `inline`, web tools | fact-check 23 | same; both pass `--tools WebSearch,WebFetch --allowedTools WebSearch,WebFetch` |
| `inline`, transcript | arithmetic-eval 5 (Bash, every call denied), matrix-analysis 4 (Agent) | same |
| `repo` mode | api-consistency-reviewer 8, architecture-review 7, code-fact-check 20, performance-reviewer 7, security-reviewer 8, test-strategy 6, ui-visual-review 8 | same |
| `tree` mode | self-eval 5; divergent-design 5 (transcript; its stamps are not changed here) | same |

Control: the same recorder on HEAD's generator with `REPORT_ARM=no-workflow` differs from the default arm in each of the three skills compared (fact-check, self-eval, arithmetic-eval: two arguments fewer), so the comparison can show a difference.

The probe says nothing about what the hash never covered: the CLI version, the model, `CLAUDE_FLAGS`, the host's git config.

### P3: the `skill`, `runner` and `fixture` lines of all 174 stamps match today: holds

A script compared the first four lines of each stamp holding the old hash with `report_stamp`'s output for the live tree, and checked that each has five lines:

```
old-hash stamps: 174; skill/runner/fixture or shape mismatch: 0; skills: 22
      5 harness 03fe0500a2b6381469c722af0735b4f878141dceeb98d582e6b89f2585f29086
      5 harness 1bc81a33e3018b63e98f0b521c10dbde6c899ea46c67a72167a65f0af1e70ea0
    174 harness 2c1d5c13a464cb4f8af9a996cf194501b0661017980e363f92b98a4247c73d9b
```

## Design choices

- How to edit: replace the full old value with the new one in the files that hold it, as both earlier re-stamps did. Regenerating is out of scope and rewriting each stamp from `report_stamp` gives the same bytes, so there are fewer than three viable options and no divergent design.
- Commit prefix `test(skills):`, as before: test data changes and no code defect is fixed.
- The plan is the section below; like the two earlier units, this one has no separate plan document.

## Plan

1. Replace the hash in exactly the 174 stamps, 1 line each, and check that every removed line is the old harness line and every added line the new one. One commit with the argument from P2 in its body.
2. Run the tests below and record the counts.
3. pr-prep's review-fix loop, then the brief's Status line to done.

| Check | Expected |
|---|---|
| `rg -l 2c1d5c13 -g '*.stamp' test/skills` | nothing, exit 1 |
| `git diff --numstat b6ca485b -- test/` | 174 files, 1 added and 1 removed line each |
| the 22 skills' report suites and `test/skills/eval-helpers-freshness.bats` | pass, no "changed since generation" line |
| `scripts/hermeticity-lint --root .` | exit 0 |
| `scripts/health-check.sh` | exit 0, no "changed since generation" line |

No new test: no behaviour changes, and the existing suites are the check. Failure modes: another file or line edited (guard: the numstat and per-line check); a mistyped value (guard: the warning would stay). `/pre-mortem` and `/architecture-review`: not triggered (generated data only, no enforcement file, no module boundary).

Rollback: `git revert` of the merge brings back the old lines and the warnings; nothing else changes.

## Counts

| | Before (b6ca485b) | After (72047e93) |
|---|---|---|
| stamps with `harness 2c1d5c13…` | 174 | 0 |
| stamps with `harness 1bc81a33…` | 5 | 179 |
| stamps with `harness 03fe0500…` (the other arm, untouched) | 5 | 5 |
| "changed since generation" lines in `scripts/health-check.sh` output | 643 | 0 |

## Tests

- `scripts/confine-tests.sh --probe`: exit 3, first line `confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run.` So the suites ran through `scripts/run-tests.sh` and the health check, plus the hermeticity lint.
- The edit: `git diff --numstat b6ca485b 72047e93` lists 174 files, all `test/skills/<skill>/output/*.stamp` in the 22 skills of the brief's `Paths:` line, each 1 added and 1 removed; the removed lines are 174 copies of the old harness line and the added ones 174 copies of the new.
- `check_report_stamp` on all 179 default-arm stamps: exit 0, no output.
- `scripts/run-tests.sh --all --jobs 8` on the eval and format suites of the 23 skills with a runner that have them, plus `test/skills/eval-helpers-freshness.bats` (46 files): exit 0, 650 `ok`, 0 `not ok`, 0 "changed since generation" lines. Seven tests skip by their own rules (three on a full critique that is not a skip note, four on opt-in grading).
- `scripts/hermeticity-lint --root .`: exit 0.
- `scripts/health-check.sh`: exit 0 and `All checks passed.` both before and after, 3078 `ok` and 0 `not ok` each time. With the `ok` lines left out, the two outputs differ only by the 643 warning lines.

## For the dev cycle: would something small stop it coming back? (brief criterion 4)

- **How often it really comes back.** The hash has had three values on main since it was introduced (2026-09-27, 2026-11-20, 2026-12-23), so there were two harness changes. The first needed two clean-ups because a branch brought back five older stamps. Each code-line change to the generator makes all stamps warn at once; that is by design.
- **One warning per run in place of one per test.** The volume is what hides a new warning. It would mean moving the warning out of `check_report_stamp` into one place that runs once (the health check or `scripts/run-tests.sh`), printing one line with the number of old stamps and the distinct old hashes. It still fires on any harness code change, so H2 (a check must never be present but inert) holds. Cost: about 20 to 30 lines and a test case, as a reviewed unit of its own. It makes the noise small but does not remove the need to re-stamp.
- **A step for whoever changes the generator.** The proof in P2 is mechanical: run both versions of the generator against a recording stub and compare. As a script that re-stamps only when every recorded call is the same, it would make the clean-up part of the change that causes it. Cost: about 100 lines plus tests and a call site, for something needed twice in three months.
- **Recommendation:** the first, when someone is next in those files; not the second at this rate. Leaving it as it is costs one small build loop per harness change and, until that loop runs, a health check whose real warnings are hard to see (six days this time, counted from the merge).
- The older idea of comparing the number of distinct harness lines with main's at landing (`docs/working/idea-log.md`) still works. When all default-arm stamps agree the number is 2, not the 1 that the 2026-11-25 research doc expects, because the `*.no-workflow.stamp` files keep `03fe0500…`.

## Gotchas

- Failure-pattern grep: no matches found (`grep -inE 'stamp|harness-hash|stale-report|generate-reports|test/skills|warning-noise|changed-since|re-stamp' docs/failure-patterns.md`)
- Failure-pattern skip: no fix(...) commit; the change replaces generated test data after a verified no-op harness change, and no reusable failure was diagnosed.
- The five `*.no-workflow.stamp` files hold the hash of 0f0912f1, the commit their reports were generated at. No test reads them.

## Files read

Last verified: 2026-12-29
docs/working/briefs/2026-12-29-restamp-reports-no-workflow-arm.md
docs/working/research-2026-11-25-restamp-test-strategy-reports.md
docs/working/research-2026-12-15-no-workflow-baseline-arm.md
docs/failure-patterns.md
docs/working/idea-log.md
test/skills/generate-reports.bash
test/skills/runner-contract.bash
test/skills/helpers.bash
test/skills/eval-helpers.bash
test/skills/eval-helpers-freshness.bats
test/generate-reports.bats
