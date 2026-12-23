# Research: the killed-resume test race

- Goal: the tests that kill a running test run give the same result whatever the machine's load.
- Problem framing: a race in the fixtures, whose killed test records its own result. Considered and discarded: "the assertions are too strict", because loosening them would drop what they check (a killed test has no result).
- Project state: branch `fix/killed-resume-test-race`, dispatched at 0bbf7dab (cite: docs/working/briefs/2026-12-22-killed-resume-test-race.md).
- Task status: complete (rubric: docs/reviews/code-review-rubric-2026-12-22-killed-resume-test-race.md)

## What exists

`runner_bg` in `test/scripts/run-tests.bats` starts the copied runner under `timeout`; a TERM to `timeout` goes to the run's whole process group. bats 1.8.2 runs each test in its own bash (`bats-exec-test`) with an EXIT trap, which runs the teardown and then `bats_exit_trap`. That function prints the `not ok` line to fd 3 and only after that appends `failed ...` to the run log. bash runs an EXIT trap when a TERM ends it. In a serial run fd 3 is the pipe to the process that reads bats' output. Under `--jobs` it is GNU parallel's temporary file, and each job has its own process group.

## Hypothesis log

Reproduction: a throwaway script, not kept, that repeats the real bats file under `timeout`. A helper puts each nested run's output reader (the process whose stdin is `bats-exec-suite`'s stdout) at idle priority with `chrt -i -p 0` and pins it with `taskset` to one CPU, beside two busy loops there.

- H1: `h2`'s `sleep` dies before the bats process above it, so `h2` returns non-zero and is recorded as failed (the brief's cause) · tested: TERM to the `sleep` alone, the group 0.3 s later, 5 times · result: refuted · learned: `h2` is recorded as **passed**, 5 of 5, since a bare `wait` returns 0, and `h3` then runs. That is not the reported failure.
- H2: `h2`'s own bash takes the TERM and its EXIT trap runs. If the output reader is already dead, the trap's write to fd 3 ends it by SIGPIPE before it reaches the log; if the reader is still alive, `h2` is recorded as failed · tested: (a) a traced `teardown`, (b) each order forced, (c) a plain group TERM with the reader slowed · result: confirmed · learned: (a) the teardown ran and the write got SIGPIPE; (b) reader first: no result, 5 of 5; test first: failed, 5 of 5; (c) `h2` failed and `h3` without a result in 2 of 15, the reported signature. On the real file the same load gave the report's exact text, "Recorded 4 of 5 tests: 2 passed, 2 failed, 1 without a result".

## Counts

One script for before and after, about 55 s a run, two busy loops on one CPU, all ended by PID. It ran the six tests matching `killed|removed since the run|results are gone`. All six kill a run.

| | Results | Failed |
|---|---|---|
| Before, slowed reader | 42 | 26 |
| After, slowed reader | 60 | 0 |
| Before, the one test, no added load, 25 s | 10 | 0 |
| Before, the one test, 8 busy processes, 50 s | 11 | 0 |
| Before, the one test and 3 busy processes on one CPU, 60 s | 9 | 0 |

These counts were read off the terminal; no log is kept in the repo. Reviewers' smaller re-runs agreed: 7 of 18 failed before, 0 of 30 after. Plain load did not reproduce it in about two minutes, so the reader was slowed instead. Machine load average was 22 to 35 throughout, from other sessions. The forced orders with the committed `PARK` line, `h2` recorded: none in 15 (slowed reader), 5 (plain), 5 (reader first) and 5 (the sleep killed first).

## What a user who stops a run gets (criterion 2)

Yes, a test that was only killed can be recorded as failed. Shown with the documented `kill -TERM -- -<pgid>`, no `timeout`, and the reader held (SIGSTOP) through the TERM: the report listed `h2` as failed, `--resume` ran only `h3`, and `--failed` then ran `h2` again and it passed.

It is harmless: the false result is a failure, never a pass, and `--failed` clears it. It is not worth a change to the runner, but the report listed the test as failed with no hint. Fix: one sentence in the report's "Next:" text for a stopped run, and two header lines. `scripts/run-tests.sh` is unchanged.

Under `--jobs 2` a killed test of the old form was also recorded as failed in some runs and not in others (reviewers' probes); why it varies was not traced. The `PARK` line left no result there either.

## Invariants

- The assertions keep their meaning: a killed test has no result, earlier results are kept.
- A stopped run's lock is released (`wait_unlocked`), so nothing may outlive the TERM.

## Prior art

"--failed refuses the log of a run killed partway" already accepted "1 or 2 of 3" for this race. With the new fixture it asserts 1 again.

## Gotchas

Failure-pattern grep: FP-009, FP-174, FP-175 (see Prior failures)

Failure-pattern skip: one is earned, but docs/failure-patterns.md is out of this brief's scope; the entry is drafted below for the dev cycle.

Draft entry: `symptom:killed-test-recorded-as-failed-under-load-bats-exit-trap-races-the-output-reader-on-a-group-term cause:race-condition fix:remove-the-path ref:docs/working/research-2026-12-22-killed-resume-test-race.md`

- A failure at the second `wait_for "$T/sleep.pid"` of the killed-resume test, before the change, is this race and not a slow start: once the first run has recorded `h2`, the resume skips it and nothing parks. In 60 s of the old test alone with the reader slowed, 6 of 7 runs failed: 4 at that line (616 on main) and 2 at the "Recorded 3 of 5" assertion.
- The pid file must be written after the first `exec`. Written before it, a TERM could still reach the bash that holds the trap.

### Prior failures

Pattern: `flake|race-condition|run-tests|under-load|sigpipe`.

- FP-009, FP-175: SIGPIPE deciding a result, for FP-175 under load. Here SIGPIPE hid the race: the usual pass depended on it.
- FP-174: a gate that flakes under parallel load because of another process. Not the same cause.

## Design choice: how a killed fixture test stays without a result

Constraints: H3 (hermetic tests), S8 (small), and the brief's "do not weaken a check".

| Option | Verdict |
|---|---|
| Park by `exec` into the sleep, so no EXIT trap is left | **Chosen.** One definition, used by both fixtures, and the runs are still stopped by the TERM the report documents |
| KILL the group instead of TERM | No trap runs either, but the tests would no longer use the documented stop, and GNU parallel puts jobs in their own groups, which a group KILL misses |
| Stop the group, kill the test, TERM, continue | Keeps TERM, but takes several steps in every test |
| Accept either count | Pruned: weakens the check |

Path A: the first dominates. For the report text, the alternative was to advise KILL, which would skip the teardown of the test it stops; one line, no divergent design.

## Plan

1. `PARK` in `test/scripts/run-tests.bats`, used by `sleeper_fixture` and `hang_fixture`; tighten the "1 or 2" assertion.
2. The sentence in `scripts/test-run-report.sh`, with an assertion.
3. Rename the test in `test/auto-approve-allowed-commands.bats` (criterion 5).

Test strategy: the changed tests are the tests; the counts above are the evidence.

## For the dev cycle

The old test name "deny rules in the settings files no longer change the hook's decision (Q-092)" is still quoted in `docs/reviews/` (four `code-fact-check-report-q092b-*` reports and one `q092a` one) and in `runs/probe-rerun-2-1-348-2026-12-15/` and `runs/probe-rerun-2-1-354-2026-12-22/` (`results/retest/corpus-bats.txt`), in `docs/working/research-2026-12-22-hook-and-egress-text-fixes.md`, which asked for the rename, and in the brief, `docs/working/briefs/2026-12-22-killed-resume-test-race.md`. This branch's own fact-check reports quote it too. All are records, left as they are.

## Files read

Last verified: 2026-12-22

test/scripts/run-tests.bats
scripts/run-tests.sh
scripts/test-run-report.sh
test/auto-approve-allowed-commands.bats
docs/failure-patterns.md
