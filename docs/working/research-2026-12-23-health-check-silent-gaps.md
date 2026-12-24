# Research and plan: the health check says what it stopped at or skipped

- **Goal**: `scripts/health-check.sh` and `scripts/run-tests.sh` never stop, or skip part of their work, without saying so.
- **Problem framing**: five known gaps, and the wider question of what else ends the run early. Considered and discarded: "make check 11 pass on odd docs" (fix only the reported line), because the same `grep` shape sits in three other checks.
- **Project state**: this branch delivers the change, its tests and this doc · follow-up to the missing-tools build · not blocked (cite: docs/working/research-2026-12-23-health-check-missing-tools.md)
- **Task status**: complete

## What exists

- The script runs under `set -euo pipefail`. In `x="$(... | grep ... | ...)"` a `grep` that finds nothing gives the assignment status 1, and the script ends there. [observed: the new cases fail this way on the old script]
- Checks 1 and 4 find directories with globs, which skip one they cannot enter. [observed]
- `run-tests.sh` read `find` through a process substitution, which drops its exit status. [observed]
- `shellcheck -x` looks for sourced files in the directory it is started in. [observed]
- `guides/subtraction-checklist.md` greps for "Workflow complexity"; dc6a65aed removed that check. [observed]

## Invariants

- The files linted, their order and the verdict lines stay the same when started in the repo root. [observed, `cmp`]
- FILE arguments and `--resume` of `run-tests.sh` behave as before. `--failed` lists the files too, so it now also refuses when that fails. [tested]
- H2 in `docs/constraints.md` (a gate fails closed and names what it could not check).

## Prior art

`_list_shell_files` and its three tries in check 6: list, and count the listing only when `find` reported no error and every listed file is still there. `run-tests.sh` now does the same. The code is repeated, about ten lines, not shared: a shared helper belongs in `scripts/lib/`, which the brief puts out of scope.

## Gotchas

- Failure-pattern grep: FP-129, FP-147, FP-174, FP-182 (see Prior failures section)
- `[[ -r dir ]]` is not enough: a directory with mode 444 lists its names, but nothing in it can be reached, so `-f` is false for each. Checks 1 and 4 ask for both read and search permission. [observed]
- `/workspace` is a poor place to test the starting directory from: it holds the same files as a worktree, so the old lint passes there too. From `/` it fails. [observed]

## Prior failures

`grep -inE 'find-|health-check|glob|pipefail|silent|run-tests|errexit|process-substitution' docs/failure-patterns.md`; these bear on the design:

- FP-129 and FP-182: a `grep` or an optional read that finds nothing ends a `set -e` script silently. The shape of item 1.
- FP-147: an exit status read through a process substitution was lost. The shape of item 3.
- FP-174: a `find` failed when another process deleted an entry during the walk. The reason for the retry.

## Where an error could end the health check, or be skipped

Ended the run at a `grep` that found nothing. Fixed, each with a case:

| Check | Input | Now |
|---|---|---|
| 11 | A doc with no date in `Last verified`, or no path in `Relevant paths` | The warning the code already had |
| 1 | Frontmatter without any `key:` line | The missing-field failures, then the next skill |
| 3 | A file with no workflow references beside one that has some | The difference is listed as a failure |
| 4 | An `expected-verdicts.bash` with no `EXPECTED_VERDICT["..."]` entry | A failure naming it. Not just "carry on": with an empty `fixtures/` it would have printed a pass |

These places let only `grep`'s status 1 (no match) through. A `grep` or `sort` that fails partway still counts: check 4 fails and says so, the others end the run and the trap names them.

Skipped or passed, though not checked. Found in review, same on main, fixed here because each is one or two lines and is the brief's goal; each has a case:

| Check | Input | Now |
|---|---|---|
| 4 | An `expected-verdicts.bash` with no `fixtures/` beside it | Fails |
| 1 | A directory in `skills/` with no `SKILL.md`, or a dangling one | Warns. Not a failure, because leftovers of a deleted skill can look like this |
| 8 | A `hooks/wiring.json` that `jq` cannot read to its end, or with no command | Warns, where it printed a pass for the commands it had read, none included |
| 11 | An unreadable directory, `docs/` included; an unreadable doc (a thoughts doc was skipped, another ended the run); a failing `git log`, which read as "fresh" | The directory fails, as in checks 1 and 4; the others warn |

Judged safe:

| Place | Why |
|---|---|
| Check 1, `desc_text`, `req_block` | `sed` and `tr` exit 0 on no match |
| Check 1, `bare_entries`, `name_entries`; check 2, `extract_workflows`; every `grep` in check 13 | In an `if`, or end in `\|\| true` |
| Checks 1, 4, 7, `grep` in an `if` | A condition does not end the script |
| Check 3, `comm`; check 5, `nproc` and the counts; check 6, statuses and `wait -n`; check 12, the date read from a skill; check 14 | Exit 0 on no match, or guarded |

Can still end the run, but not silently, because the trap names the check, and in all but one case the tool prints its own error: a skill file (checks 1 and 12) or an instruction file (check 13) that cannot be read, a `hooks/wiring.json` that is not JSON, has another shape or cannot be read, no temporary directory in check 5, a failing `date` in check 12, a failing `rm`, `cat` or `sort` in checks 5 and 6. The one without its own message: a frontmatter field repeated so often that `head -1` stops reading before `sed` has finished (checks 7 and 12; a race, seen at 12 KB on a busy machine, not in 300 tries on a quieter one). About 1000 dates on one `Last verified` line do the same in check 11 (350 do not). This list was made by reading; the trap is what the goal rests on.

**The trap.** `main` sets an `EXIT` trap that prints `✗ The run stopped early, in "<check>"` unless the summary was reached, for an error or a signal. Nothing can print after a SIGKILL (an out-of-memory kill, say), so `take_lock`, which waits for the run, reports any exit status above 128. Three cases stay silent: a SIGKILL of a run that took no lock (`HEALTH_CHECK_LOCK_HELD=1`, or outside a git repository), a SIGKILL that also reaches the waiting process, and a signal to the waiting process alone, which leaves the run itself going. The brief did not list it. It is there because its goal is that the run never stops without saying so, and a list of known places cannot promise that.

## Choices

No choice had three or more viable options.

- **Unreadable directory:** test it with `-r` and `-x` beside the glob. Replacing the globs with `find` would change what is found and in what order.
- **Lint:** start each `shellcheck` in the repo root, in its own subshell. `--source-path` would leave the starting directory in the search, and changing directory for the whole script would break a relative `TMPDIR`.
- **`run-tests.sh` runs nothing after a failed listing**, where check 6 still lints what it found: a partial test run would record a run log that looks complete to `--failed`.
- **Guide:** a loop with `wc -l` and `grep -c '^### '` that prints the workflows over 200 lines or 15 headers. Run here, it prints nine.

## Plan

1. Failing cases in `test/scripts/health-check.bats` and `test/scripts/run-tests.bats`.
2. The fixes in both scripts, their headers, and the guide.
3. Compare the lint from two directories, review, run the full health check.

| Failure to prevent | Guard |
|---|---|
| A new `grep` ends the run silently again | The trap's case |
| A deletion during the listing makes test runs flaky | The case that deletes a directory, then a file, with the real `find` |

`/pre-mortem`: not triggered (small, reverts cleanly, not an enforcement file by `hooks/live-verify-gate.sh`'s patterns). **Rollback:** `git revert -m 1` of the merge commit.

## Tests

All sixteen new cases fail on the old scripts (b63f3ec1) and pass on the new:

| Criterion | Case | On the old code |
|---|---|---|
| 1 | gate 11: a doc without a date, without paths or without either | No output after the first doc, no `FAIL=` line |
| 1 | gate 1: a frontmatter with no key at all | Stops after its own failures |
| 1 | gate 3: a file with no references beside ones that have some | Stops silently |
| 1 | gate 4: a verdicts file with no entry | Stops silently |
| 1 | gates 1, 4 and 11: a `grep` or `sort` that fails partway | Stops silently. (An earlier commit of this branch passed) |
| 1 | a run that stops partway names the check it stopped in | Exit 1, nothing said |
| 1 | a run killed outright is reported by the process that holds its lock | Exit 137, nothing said |
| 1 | gate 11: what it cannot read or compare; gate 1: no SKILL.md; gate 4: no fixtures/; gate 8b: a wiring file not read to its end | No message about it, or a pass |
| 2 | gates 1 and 4: a directory that cannot be read (modes 000 and 444) | Passes, or fails for another reason; the directory is not named |
| 3 | a directory under test/ the listing cannot read | Only `find`'s error; the tests run |
| 3 | a directory or a file deleted while the listing runs | One listing only: `bats` is handed the deleted file and refuses |
| 3 | a sort that fails partway through the listing | The files `sort` kept run, and pass |
| 5 | gate 6: the lint gives the same result from any starting directory | `✗ user.sh` outside the repo root |

- Lint of this repo started from `/`: the old script fails `docs/reviews/execution-logs/sec-5bdee46-iter4-probes.sh`; the new one passes, and its output is byte for byte that of a start in the repo root.
- `HEALTH_CHECK_LOCK_WAIT=3600 scripts/health-check.sh` at 75df2221, the final code: exit 0, "All checks passed.", no failing test.
- `scripts/hermeticity-lint --root .`: exit 0.
- `scripts/confine-tests.sh --probe`: exit 3, "confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run." So hermeticity rests on the lint and the runner here.

- Failure-pattern skip: no new shape; the silent stops are FP-129's and FP-182's, the lost `find` status is FP-147's

## Files read

Last verified: 2026-12-23
- scripts/health-check.sh
- scripts/run-tests.sh
- scripts/lib/md-utils.sh
- scripts/lib/skill-paths.sh
- test/scripts/health-check.bats
- test/scripts/run-tests.bats
- guides/subtraction-checklist.md
- docs/constraints.md
- docs/failure-patterns.md
- docs/working/research-2026-12-23-health-check-missing-tools.md
- docs/working/research-2026-12-23-parallel-shellcheck.md

## For the dev cycle

- All five items of the brief are done. The ideas "checks 1 and 4 skip an unreadable directory", "`run-tests.sh` does not read its `find`'s exit status", "the subtraction guide greps for a check that is gone" and "check 6 depends on its starting directory" can be closed.
- Idea, small: the three-tries listing now exists twice, in `health-check.sh` and `run-tests.sh`. Sharing it means a helper in `scripts/lib/`, which is gate code and goes to the owner's review.
- Small doc fix outside this brief's paths: `guides/README.md` line 23 still says the subtraction checklist uses "complexity warnings"; it now counts workflow size.
- Idea, small: symlinks are still skipped without a word. A dangling one in `skills/`, `workflows/`, `hooks/`, the docs check 11 reads or a `fixtures/` directory is not seen by the check that reads there (for a fixture, check 4 still says that all have verdicts), a symlinked shell file is not seen by check 6, and a symlinked directory by neither check 6 nor `run-tests.sh`. The repo has no symlink today.
- Idea, small: check 11 calls a doc fresh when a path it lists never existed, or is dropped beside another path: `dir/` alone, a glob, a name with neither a `/` nor a `.`, the second line of a list that wraps. An impossible date (`2026-99-99`) also reads as fresh. `guides/doc-freshness.md` recommends `dir/` and globs. No doc here is misreported today.
- Idea, small: `run-tests.sh` runs a suite with a mistyped category (`# @category fsat`) under neither `--fast` nor `--slow`, without a word. All suites are tagged correctly today.
- Idea, small: check 4 takes a fixture named only in a comment as having a verdict, and does not see an orphan entry spelled `['x']` or `[x]`; check 8 drops a wiring entry with an empty `command`.
- Idea, small: the older `|| true` in checks 1 and 13 and in `extract_workflows` (checks 2 and 3) also hides a tool that fails partway.
- Idea, small: `take_lock` takes a run that exits 75 for a held lock and starts it again. No command in the script is known to exit 75.
