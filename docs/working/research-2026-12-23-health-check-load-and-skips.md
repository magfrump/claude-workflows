# Research and plan: a red health check says how loaded the machine was, and three more skips are named

- **Goal**: a red `scripts/health-check.sh` says how loaded the machine was when a test failed, and a mistyped test category and an unusable freshness path or date are named.
- **Problem framing**: a person cannot tell a failure caused by load from a real one, and three skips say nothing. Considered and discarded: "make the suites pass under load" (retries, longer timeouts), because the brief rules out anything that turns a red check green.
- **Project state**: this branch delivers the change, its tests and this doc · follow-up to the silent-gaps build · not blocked (cite: docs/working/research-2026-12-23-health-check-silent-gaps.md)
- **Task status**: complete

## What exists

- Check 5 (`check_bats`) starts `run-tests.sh --fast`, then `--slow`, each with `--jobs`. With `--jobs`, a file's output appears only after the file and all before it end. [observed: header of `scripts/run-tests.sh`]
- bats writes one line per test to `.bats/.bats/run-logs/<time>.log` as the test ends, also with `--jobs`. A failed one starts with `failed `. The lines hold no time. [observed]
- `/proc/pressure/cpu` is system-wide also inside a container; the container's own figures are in `/sys/fs/cgroup/cpu.pressure`. The fourth field of `/proc/loadavg` is running/total threads, system-wide. `/proc/<pid>/task` shows only the container's threads. [observed here: 57 against 1435]
- `run-tests.sh` read a tag and compared it with the wanted category, so `fsat` matched only `--all`. [observed]
- Check 11 dropped a bare `dir/`, removed every `*` from the field before reading it (`src/*.sh` became `src/.sh`), and tested a date by its shape only. [observed]

## Invariants

- The load lines change no verdict and nothing retries. [tested]
- Which docs check 11 reads, and what makes one stale: any commit to a listed path since the date. The seven docs here give the same seven lines, with the same counts, as before. [observed]
- A bad path or date stays a warning. [tested]
- `scripts/lib/` is not edited (gate code), and `health-check.sh` sources nothing new: `test/scripts/health-check-lock.bats`, outside the brief's paths, copies it with only three of the libraries. [observed: sourcing a fourth failed its three tests in a full run]

## Prior art

`run_log_newest` in `scripts/lib/run-log.sh` already finds the newest run log. Check 5 does not use it, for the reason above, but takes the first name of `ls -1r`, which is how that function says bats picks it. The missing-tag error in `collect_tests` is the pattern for the mistyped one.

## Gotchas

- Failure-pattern grep: FP-174, FP-175, FP-182 (see Prior failures section)
- Load averages in `/proc/loadavg` also count threads waiting for the disk, so the pressure figure and the running threads are printed instead. [inferred from the kernel's documentation, from memory]
- A `*` in a git path also matches `/`. [observed: `**/a.sh` and `src/*.sh` both work]

## Prior failures

`grep -inE 'load|pressure|glob|pathspec|doc_freshness|category|health-check' docs/failure-patterns.md`; these bear on the design:

- FP-174 and FP-175: checks that failed only under load. The motive.
- FP-182: an optional read that finds nothing ends a `set -e` script silently. So every load read is guarded.

## Choice: when to read the load

Divergent design, with the constraints of `docs/constraints.md` and the brief as filters. The hard line is the brief's: the reading must describe the time of the failure.

| Option | Describes the failure's time | Other |
|---|---|---|
| 1. Read once after the run | No: the slow set can go on for minutes after a failure | Cheapest |
| 2. Difference of the pressure file's `total` before and after | No: an average over the whole set; gives no thread count | No background process |
| 3. Sample steadily, print the busiest moment | No: the busiest moment need not be the failure's, so it can blame load wrongly | Background loop |
| 4. Read the runner's output, sample at each `not ok` | Not with `--jobs`: output is held back until files end | Changes what bats sees as its output |
| 5. Watch the run log, sample when a failed test appears | Yes, within one look | Background loop |

Option 5 is the only one that meets the hard line, so it is chosen (Path A, one survivor). Option 1 is the fallback where the log shows no failed test (the runner refused to start, a `setup_file` failed), and the output says so.

**How it works.** While a set runs, a background loop looks at the newest run log every 2 s. When the count of failed tests has gone up, it writes down the time and a reading, for the first three such looks. One more look follows the end of a red set. A test's failure is therefore read at most about 2 s late (more if the machine is too busy to run the loop on time), and the 10 s pressure average then covers the failure itself. The readings are printed only when the set is red.

Other choices, none with three viable options:

- **Test seam:** three plain variables set after sourcing, as `REPO_ROOT` already is, not new environment variables that need documenting.
- **Which unknown paths are named:** those outside parentheses. Words such as "e.g." look like paths. Paths inside parentheses still count for staleness, as before.
- **A doc with an unknown path and no newer commit** is not called fresh, and counts under "missing fields", as a bad date already does.
- **Ever tracked:** `git log --full-history`, because the default leaves out a file that was added and deleted on a merged side branch. A file that only another branch holds is still named, and the warning says where it looked.

## Plan

1. Failing cases in the two test files. 2. The changes in both scripts, their headers and the two guides. 3. Review, then the full health check.

| Failure to prevent | Guard |
|---|---|
| The reading describes the end of the run | The case whose runner lowers the load after the failure |
| A failure of an earlier run counts as this one's | The stub log directory of each case holds such a log |
| A newly sourced library breaks a test that copies the script | The full health check found it; nothing new is sourced |
| The background loop outlives the run or holds its output open | It is killed and waited for; it ends by itself when the script is gone; its output is closed |
| The background loop cannot be stopped, and the run hangs, where TERM is ignored | It is stopped with KILL; each load case runs with TERM ignored |
| An unreadable load file ends the run | The case with no stub files |

`/pre-mortem` and `/architecture-review`: not triggered (small, reverts cleanly, no enforcement file, no module boundary). **Rollback:** `git revert -m 1` of the merge commit; nothing stored changes, but an image built in between keeps the new files until the next build.

## Tests

Each new case fails on the old scripts (525aa083) and passes on the new:

| Criterion | Case | On the old code |
|---|---|---|
| 1 | gate 5: a red set prints the load at the time of the failure, not after the run | Only `✗ Fast BATS suites failed` |
| 1 | gate 5: with no failed test in the log the load is read after the run; files it cannot read are named; a green set prints none | Only `✗ Slow BATS suites failed` |
| 2 | a category that is neither fast nor slow fails the run and names the file and the tag | `--fast` runs the other files and does not mention it |
| 3 | gate 11: `dir/` and globs are followed; a path git does not know and a date that is no real day are warned about | `dir/` reads as missing, `src/*.sh` and the mistyped `scr/` as fresh, 2021-02-30 is accepted |

- With the real `run-tests.sh`, bats and load files, in a throwaway repo with two failing tests 6 s apart: two readings, 6 s apart, before the end of the run.
- With the loop stopped by TERM instead of KILL, both load cases are killed at their time limit and fail.
- Full `HEALTH_CHECK_LOCK_WAIT=3600 scripts/health-check.sh` at 63555aa3, the last commit that changes a script or test: "All checks passed.", exit 0. An earlier one, at fd37b562, was red: see the `scripts/lib/` line above.
- `scripts/hermeticity-lint --root .`: exit 0.
- `scripts/confine-tests.sh --probe`: exit 3, "confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run." So hermeticity rests on the lint and the runner here.
- Failure-pattern skip: no new shape; the dropped inputs are the silent skips the last build recorded, and the load lines are a feature

## Files read

Last verified: 2026-12-23
- scripts/health-check.sh
- scripts/run-tests.sh
- scripts/lib/run-log.sh
- test/scripts/health-check-lock.bats
- test/scripts/health-check.bats
- test/scripts/run-tests.bats
- guides/doc-freshness.md
- guides/README.md
- guides/subtraction-checklist.md
- docs/constraints.md
- docs/failure-patterns.md
- docs/working/research-2026-12-23-health-check-silent-gaps.md

## For the dev cycle

- Every item of the brief is done, item 3 included: about 260 changed lines outside `docs/`.
- Idea, small: check 11 still does not see the second line of a list that wraps, a name with neither `/` nor `.` (`Makefile`; the guide now says to write `./Makefile`), or a date in the future, which reads as fresh for years. It splits a `[ab]` glob: `src/[ab].sh` is read as `src/` and `.sh`, and `.sh` is warned about. No doc here has one of these.
