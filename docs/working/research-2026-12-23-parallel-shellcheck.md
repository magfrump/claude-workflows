# Research and plan: lint 8 files at a time in the health check

- **Goal**: Check 6 of `scripts/health-check.sh` runs `shellcheck` on up to 8 files at once and reports exactly what it reported one file at a time.
- **Problem framing**: the check waits on one file at a time while most cores are idle. Considered and discarded: "lint fewer files" (skip unchanged ones), which would change what the check covers.
- **Project state**: this branch delivers the change, its tests and this doc · the third unit from the health-run cost research · not blocked (cite: docs/working/research-2026-12-22-health-run-cost.md)
- **Task status**: complete

## The timing

Both tables use a steady clock (Python's `time.monotonic`), alternate the two versions, and lint the same 400 files on 16 cores while other loops worked. Load is the one-minute average before and after.

**The lint alone**, `xargs -0 -P1` or `-P8` with `-n1` and check 6's options, before any change:

| Run | One at a time | Load | 8 workers | Load |
|---|---|---|---|---|
| 1 | 46.1 s | 1.3 to 1.8 | 10.1 s | 1.8 to 2.9 |
| 2 | 47.4 s | 2.9 to 2.3 | 11.7 s | 2.3 to 3.1 |
| 3 | 47.7 s | 3.1 to 2.9 | 12.5 s | 2.9 to 4.2 |

The median saving is 35.7 s, above the brief's floor of 15 s.

**Check 6 itself**, the old function and the new one:

| Run | Old | Load | New | Load |
|---|---|---|---|---|
| 1 | 86.3 s | 2.8 to 9.4 | 19.9 s | 9.4 to 11.6 |
| 2 | 81.4 s | 11.6 to 10.6 | 14.3 s | 10.6 to 10.3 |
| 3 | 63.0 s | 10.3 to 6.9 | 15.1 s | 6.9 to 8.1 |

The machine was busier here than for the first table. The old function took 43.8 to 44.4 s at a load near 2.

## What exists

- `check_shellcheck` in `scripts/health-check.sh` builds its list with two `find` calls (`.sh` and `.bash`, then `.bats`) and leaves out five directories. It ran `shellcheck -x -e SC1091 -s bash -S warning FILE` for each, with stderr dropped: exit 0 printed `✓ path`, anything else `✗ path` and set `FAIL=1`. [observed]
- `main` calls it once, after the suites. `test/scripts/health-check.bats` also runs the whole script once in `setup_file`, so a health run lints the repo twice. [observed]
- `check_bats` in the same script picks the test runner's job count from `HEALTH_CHECK_JOBS`, 8 or `nproc`. [observed]

## Invariants

- The files, the options, the lines printed, their order and the exit status stay as they were. [observed, see "Same output"] One difference on a terminal: `shellcheck` no longer colours its findings, because it now writes to a file. The words are the same.
- H2 in `docs/constraints.md` (a gate fails closed): a lint with no clean result is a failure. [observed, see "Tests"]
- `_run_linted_by_stub`, the strict stub in `test/scripts/health-check.bats`, still accepts every call: seven options and one existing file. Its code is unchanged. [observed]

## Prior art

No script here runs its own pool: `rg 'wait -n|xargs.*-P' scripts hooks` found none. `scripts/run-tests.sh` hands parallel work to `bats --jobs`, which needs GNU parallel and falls back to serial without it.

## Gotchas

- Failure-pattern grep: FP-147, FP-174, FP-190 (see Prior failures section)
- A comment line that starts with `# shellcheck` is read as a directive, and the lint then fails on the script that runs it. It happened twice while writing this change; the check caught both.
- `wait -n` can miss a process that has already ended, so its status must not decide anything, and it cannot be the only count of free slots. The first version of the pool started one lint per `wait -n`; it took 40.0, 15.5 and 21.2 s, at a load near 2, which fits slots lost one by one. The review reproduced the miss in bash 5.2.15 under `bash -c`, which is how the timing script and the tests run the check, and when the background job that records the status is itself killed. Run as a script file, as the real health check is, bash did not miss jobs that ended normally, nor a job whose `shellcheck` was killed. So the real check may never have lost slots. Counting the running lints before each start keeps the pool close to full either way. No test covers this: it costs time, never a result.
- The lint depends on the directory the script is started from, in the old version too: `shellcheck -x` looks for sourced files there. Started one directory up, both versions fail two clean files (`test/cc-first-open.bats` and `docs/reviews/execution-logs/sec-5bdee46-iter4-probes.sh`). Out of scope here.

## Prior failures

`grep -inE 'parallel|xargs|worker|exit-status|swallow|shellcheck|health-check|vacuous|fails-open' docs/failure-patterns.md` also returns many entries about assertions that cannot fail. These three bear on the design:

- FP-147: an exit status read through a process substitution was lost. Here each status is written to a file and read back.
- FP-174: a `find` over a shared directory failed when another process deleted an entry mid-listing. The output directory here is private to the run.
- FP-190: a failure inside a command substitution was swallowed and the value went silently empty. Here an empty status is a failure.

## Decision: how to run 8 at once

Divergent design, seeded with `docs/constraints.md` and the brief. Prior pruning grep for `parallel`, `xargs`, `jobs`, `lint` in the records' "Pruned candidates" sections: record 017 (`docs/decisions/017-polyglot-test-hermeticity.md`) for `lint`, about the hermeticity lint, and record 015 (`docs/decisions/015-cc-process-isolation-docker-devcontainer.md`) for `jobs`, about agent jobs. Neither is relevant here.

Hard constraints: same lines in the same order (success: `cmp` of old and new output); fails closed, H2 (success: a bats case each for a killed lint, one that cannot start, and a missing result); hermetic tests, H3 (success: `scripts/hermeticity-lint --root .` is clean); no new dependency (success: only bash and coreutils are called). Soft: S7 (measured saving), S8 (small), S3 (reuse).

| # | Option | Result |
|---|---|---|
| 1 | Do nothing | Leaves about 36 s a lint |
| 2 | Pool in bash: at most 8 running, `wait -n` between starts, each lint writes its status to its own file, verdicts are read in list order | **Chosen** |
| 3 | Ordered window: file i starts when file i-8 has been waited for, status from `wait PID` | Built and measured first: 23.9, 24.3 and 24.0 s, because starts stall behind a slow file. No status files needed, but slower: a median of 24.0 s against the pool's 15.1 s, which was timed at a higher load |
| 4 | `xargs -0 -P8 -n2` with a static `sh -c` body that writes the same status files | Expected to be as fast (only plain `xargs` was timed). Adds a second shell with its own quoting, and still needs the status files, so it is 2 with more parts |
| 5 | `wait -n -p` (bash 5.1), statuses kept in an array | A process `wait -n` misses would turn a clean file red |
| 6 | GNU parallel with `--keep-order` | Optional on a machine today; the check would need a second path without it |
| 7 | Split the list into 8 fixed parts | The slowest part sets the time; needs the same status files |
| 8 | One `shellcheck` call with all files | Serial inside the tool, one status for all files, and the strict stub refuses it |

Option 2 dominates (more than 80% confidence, Path A). If it is right, check 6 takes under 20 s on a machine with idle cores; a full-run log where it takes over 40 s with idle cores would count against it.

**Number of workers (one line):** a constant 8, because it is simpler than sharing `check_bats`'s choice, which would tie the lint to a knob whose bad values fail another check.

**One new message.** A lint that ends with a status `shellcheck` never uses (it exits 0 to 4), or that leaves none, prints `✗ path: shellcheck could not start or did not finish (exit status: N)`, with `none` when there is no status. Before, such a file printed the bare `✗ path`. The brief asks for the check to say so.

## Plan

1. `scripts/health-check.sh`: replace the loop in `check_shellcheck` with option 2; remove the 171 s and 154 s timings.
2. `test/scripts/health-check.bats`: five new check 6 cases; drop "about 45 s a test" from a comment.
3. Compare old and new output, run the suites, review, run the full health check.

| Failure to prevent | Guard |
|---|---|
| A failing file's status is dropped | Status file per lint; the "one failing file among many" case |
| A killed or unstartable lint passes | Any status but 0 fails; a case for each |
| No status is read as clean | The case that kills the process recording it |
| Verdicts are read before the last lints end | The final `wait`; the removed-`wait` copy below fails one or two cases, depending on timing |

`/pre-mortem`: not triggered (small, reverts cleanly, not an enforcement file by `hooks/live-verify-gate.sh`'s patterns). `/architecture-review`: not triggered (one function). The test cases came from the brief's criterion 3, so `/test-strategy` was not run.

**Rollback:** `git revert -m 1` of this branch's merge commit. Nothing is installed or stored, so nothing else needs undoing.

## Same output

`old` is the script at e2eca848, `new` is this branch's. Each version's check 6 ran on the repo, and on a scratch copy with a planted SC2155 fault in the 4th, 201st and 399th of the 400 files. `cmp` found no difference in either case:

| Tree | Lines | `✓` | `✗` | `FAIL` |
|---|---|---|---|---|
| The repo | 403 | 400 | 0 | 0 |
| Three faults | 424 | 397 | 3 | 1 |

The counts include the harness's own `FAIL=` line. Both versions must start in the repo root for this (see Gotchas).

## Tests

The new cases run 20 files, with spaces in the names and the root, through a stub as strict as the existing one:

- one failing file among many: named once, in list order, under its own finding, with more than 1 and at most 8 lints at once;
- a killed lint; a `shellcheck` that cannot start; a lint whose recording process is killed; no temporary directory.

An empty list keeps its existing case. The existing cases pass unchanged.

Ten altered copies of the script, one change each, all failed at least one of these cases: status always 0, an unknown status passes, a missing status reads as 0, 1 worker, 9 workers, no final `wait`, an unquoted path, a dropped option, a missing temporary directory passes, the finding not printed. The unaltered copy passed.

What changes for someone watching: the verdict lines now appear together once all files are linted, not one by one. Ctrl-C still stops the running lints at once, but leaves the temporary directory (lint output only) behind, as `check_bats` does with its own. A SIGTERM to the script leaves the directory too, and up to 8 running lints, which end by themselves within seconds.

One full `scripts/health-check.sh` run on d8d7b232, the last commit that changed code, ended "All checks passed.", exit 0, in 6 min 13 s. It includes all of `test/scripts/health-check.bats`. `scripts/hermeticity-lint --root .` is clean.

- Failure-pattern skip: no bug was fixed here; the branch makes a check faster

## Files read

Last verified: 2026-12-23
- scripts/health-check.sh
- scripts/run-tests.sh
- test/scripts/health-check.bats
- hooks/live-verify-gate.sh
- docs/constraints.md
- docs/failure-patterns.md
- docs/working/research-2026-12-22-health-run-cost.md
- docs/working/briefs/2026-12-23-parallel-shellcheck.md

## For the dev cycle

- Check 6 was 48 to 67 s shorter in the paired runs on a busy machine; the lint alone, on a quieter one, 35 to 36 s. The lint inside `test/scripts/health-check.bats` gains the same. How much a whole health run gains was not measured: that suite runs beside others.
- No doc outside this brief's paths needs an edit. Two say the lint takes one file at a time, both as dated records: `docs/working/research-2026-12-22-health-run-cost.md` and `docs/working/research-2026-12-23-health-suite-cost-and-clock.md`. The roadmap item "lint 8 files at a time in the health check" can be closed.
- **Memory:** 8 lints at once can need 3 to 4 GB, where one needed about 1 GB (2.9 to 3.7 GB measured in review with the 8 most memory-hungry files). The machine has 20 GB. A lint killed for memory fails the check, never passes it.
- **Follow-up, older than this branch:** if `find` cannot read a directory, check 6 skips the files in it, prints only `find`'s error and passes, because the exit status of `find` is not read. That breaks constraint H2 (a gate fails closed). It was reproduced in review with an unreadable directory. This brief leaves out which files are linted, so it needs its own brief; the fix must tolerate a directory that vanishes mid-listing (FP-174 in `docs/failure-patterns.md`).
- **Follow-up for the same brief, also older:** with no `shellcheck` installed, check 6 warns, lints nothing and passes, where H2 says a missing dependency must refuse. The devcontainer image installs `shellcheck`, so this is unlikely here.
- Idea: start the biggest files first, for about 3 s a health run's lint (simulated in review from measured times).
- Idea: make check 6 independent of the directory it starts in (see Gotchas); today a run from elsewhere fails two clean files.
- Watch: a `could not start or did not finish` line in a health run usually means the machine killed a lint (exit status 137; memory, most likely), not that the file is bad. Rerun before changing the file. 126 or 127 means `shellcheck` could not start; `none` means the status was never written. One case has no such line: if a lint's output file cannot be opened, the check fails with a bare `✗ path`, and bash's own error goes to stderr.
