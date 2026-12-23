# Research: two tests-only fixes to the suites every health run runs

**`test/scripts/health-check.bats` alone now takes 64 s instead of 146 s, and the `--ended` test no longer fails when the clock steps back 2 s.** No script changed. Four other tests can fail on such a step, and two more only at midnight; section 3 lists them, unchanged.

- **Goal**: Stop `health-check.bats` linting the whole repository for two check-1 tests, and make the `--ended` test in `build-loop-dispatch.bats` pass when the wall clock steps back.
- **Problem framing**: the tests are at fault, not the code they test. Considered and discarded: "`build-loop.sh` should tolerate an ENDTIME slightly in the future". Its refusal is right, and the test is what hands it a time from a clock that then moved.
- **Project state**: this branch delivers both test fixes and the list · items 2 and 3 of the health-run-cost research · not blocked (cite: docs/working/briefs/2026-12-23-health-suite-cost-and-clock.md)
- **Task status**: complete

## 1. The two check-1 tests

**Change.** Both tests now run the whole script through `_run_linted_by_stub`, which puts a stub `shellcheck` first on `PATH` for that one run. Their three checks each (run, non-zero exit, the message naming the fixture) are unchanged. Every other test in the file keeps the real tool, the gate 6 ones included.

**The stub is strict.** It exits 0 only for the exact options `check_shellcheck` passes and one file that exists. For anything else it exits 2 and prints a line. A failed lint makes the script exit non-zero, which would satisfy the tests' own exit check for the wrong reason, so the helper fails the test when that line shows.

**Time of the file alone** (`CLOCK_MONOTONIC_RAW`, which no clock step moves): [observed]

| | Time | Load average (1, 5, 15 min) before | The two tests |
|---|---|---|---|
| Before | 146.4 s | 1.2, 7.7, 12.4 | 45.6 s and 48.4 s |
| After | 64.0 s | 2.8, 7.1, 11.0 | 2.2 s and 2.4 s |

The totals are the timer's printed lines; only the 64.0 s one was kept in a log. The target was under 90 s. A first run after the change took 137.0 s while other loops pushed the load from 1 to 27, so it says nothing about the file and is given only for completeness. Most of what is left is `setup_file`, which runs the real lint once.

**Each still fails when check 1 is broken.** In a scratch clone the call `check_skill_frontmatter` in `main` was replaced with `:`: [observed]

```
not ok 1 detects skill file with no YAML frontmatter
#   `[ "$status" -ne 0 ]' failed
not ok 2 detects skill file with missing description field
#   `[ "$status" -ne 0 ]' failed
```

With check 1 off the script ended "All checks passed", so nothing else in the run was making it exit non-zero. With the clone intact both passed.

**The stub refuses a changed call.** With `-S warning` changed to `-S error` in the clone's script, both tests failed with `shellcheck stub: unexpected call: -x -e SC1091 -s bash -S error ...`. [observed]

## 2. The `--ended` test

**Cause.** The test took ENDTIME as now, then started `build-loop.sh`, which refuses an ENDTIME later than its own now. An 80 s probe on this machine saw three steps, each 1.7 s back and then 4.4 s forward 0.1 to 0.2 s later, 33 s apart. A script started inside that short window reads a time before the test's. [observed]

**Change.** The three places that used now use 30 seconds ago. The order the test needs still holds with room to spare: the loop's commit is 3 minutes old and the later lock 1 minute old, both before ENDTIME. The future case still passes a time an hour ahead and is still refused, and the LOCKTIME comparison is unchanged.

**What it gives up.** An ENDTIME of exactly now is no longer tried, so a script that wrongly refused one would pass. That fault can only refuse too much, and the old test caught it only when both readings fell in the same second.

**Proof.** A stub `date` first on `PATH` returns now 2 s behind and leaves given times alone. In this test only the script reads now without `-d`, so every reading the script takes is 2 s behind the test's: [observed]

| | Clock stepped back 2 s | Real clock |
|---|---|---|
| Old test | fails: `--ended's ENDTIME is in the future` | passes |
| New test | passes | passes |

**Choices.** Neither had three viable options, so divergent design was not run. For the clock: a margin in the test was the only one that keeps the script reading the real clock; noting the time once does not help, because the script's own reading is the one that moves. For the lint: the brief named a stub on `PATH`.

## 3. Other tests that a 2 s step back can break

Not changed. Found by searching `test/` and the scripts it runs for every way they read a clock or compare file times, then reading each hit. "Can it fail here" uses the step seen on this machine: 1.7 s back for about 0.2 s, every 33 s. The spacings and the "3 of 8" below were read off the screen on a quiet machine and no log of them was kept; under load the spacings are longer.

| Test | What it compares | Can it fail here? |
|---|---|---|
| `test/cc-first-open.bats:211` "reading the matched files past FO_TIMEOUT..." | bash's `SECONDS`, which follows the wall clock, across a 2 s sleep, against a 1 s limit (`fo_due` in `devcontainer-config/cc-first-open.sh`) | **Yes, rarely**: when a check falls in the 0.2 s window. Seen failing under a stepping clock |
| `test/cc-first-open.bats:221` "the deadline holds inside one file's records..." | the same | **Yes, rarely**. Fails when the step is put in by hand |
| `test/install-host.bats:779` T38 "backups are capped at the last 3 installs" | the epoch each install writes; the oldest is pruned. Installs are 1.5 to 2 s apart on a quiet machine | **Yes, rarely**: 3 of 8 runs failed with installs 2 to 4 reading 2 s behind the first |
| `test/install-host.bats:285` T8 "a host install writes nothing outside the host destination" | file times: everything in the test's home but the destination must be older than a stamp made just after it | **Yes, rarely**: the step must fall between the two. Fails with the stamp set 2 s back |
| `test/scripts/board.bats:305` "answer writes one answers-class commit..." | the date the board wrote against the date read after it | **Only in a step across local midnight** (inferred). The ordinary passing of midnight breaks it too |
| `test/scripts/health-check.bats:520` "gate 12: a persona last sampled long ago..." | today's date in the test against the script's | **Only in a step across local midnight**: it then reads -1 days. The ordinary passing of midnight breaks it too (both shown by the fact-check with a stub `date`) |

Looked at and safe on a 2 s step back:

- `test/install-host.bats:1677` T94 picks the newest backup by file time. The two are 2.8 to 3.1 s apart, so 2 s does not reorder them, but 3 s would.
- `test/cc-isolated-functions.bats` (two size-cap tests), `test/test_cc_sni_proxy.py` and the `SECONDS` loops in `test/install-host.bats` only set upper limits, which a step back lengthens.
- `test/scripts/build-loop-dispatch.bats`'s other lock tests compare against a 2-hour limit.
- `test/scripts/run-tests.bats` reads logs named by the second, but renames each one to a fixed old time between runs.
- `test/scripts/board.bats`'s "today is the local date" test retries when the date moves. `test/scripts/dev-cycle.bats`'s uses of today's date only ever widen the window when the clock goes back.
- `test/guides-paste-check.py` uses the monotonic clock. `test/guides-paste-check.bats:89` waits 0.4 s on zsh's `SECONDS`, which follows the wall clock, under a 3 s limit; the suite still passes with that wait set to 2.4 s.
- Git lists commits on different branches by commit time. `test/scripts/live-verify-trailer-scan.bats` already allows either order.

**Cross-check.** A preloaded library made `time`, `gettimeofday` and `clock_gettime` alternate between true and 2 s behind.

| Run | Rhythm | Result |
|---|---|---|
| All 2925 tests, new versions | every 1 s | none failed: 2915 passed, 10 were skipped, none of them about a clock |
| 14 clock-related suites and the old `--ended` file, 845 tests | every 0.7 s | 1 failed: `cc-first-open.bats:211` |
| the same | every 1.5 s | 1 failed: `install-host.bats` T93 (below) |
| the same | every 2.3 s | 1 failed: the old `--ended` test, with "ENDTIME is in the future" |

So the check can find such a failure, but it misses most on any one run: a 2 s wait sees no change at a 1 s rhythm, for example. It does not move file times, and a program started with a cleared environment escapes it. A clean run is weak evidence; the reading above is what the list rests on. [observed]

**T93 is not explained.** `test/install-host.bats` T93 failed once at the 1.5 s rhythm, on its first check of the installer's output, at a load near 15. That output was not kept, so which text was missing is not known. It then passed 24 of 24 alone (8 each at the true clock, 1.5 s and 0.7 s). It compares no times in its own text, so load is the likelier cause, but that is a guess. [inferred]

## What exists

- `check_shellcheck` in `scripts/health-check.sh` lints every `.sh`, `.bash` and `.bats` file outside `.git/`, `.claude/`, `.worktrees/`, `external/` and `archive/`, one at a time, and drops the tool's stderr. `check_skill_frontmatter` is check 1. `main` runs all checks and exits non-zero if any failed.
- `test/scripts/health-check.bats` runs the script once in `setup_file`, and its first 11 tests of 40 read that output. The two check-1 tests each run it again with a broken copy of `skills/`.
- `scripts/build-loop.sh` parses `--ended LOCKTIME ENDTIME`: ENDTIME later than now, or before LOCKTIME, is a usage error.

## Invariants

- "gate 6: shellcheck linted the repo's scripts and flagged none" reads the `setup_file` run, which has the real tool. [observed]
- The refusals for an ENDTIME in the future and for one before LOCKTIME keep their cases. [observed]
- No file under `scripts/` changes. [observed]

## Prior art

- `_run_check_bats` in the same file puts a stub `nproc` first on `PATH` for one run; the new helper follows it.
- `test/scripts/board.bats` compares file times as epoch values for the same reason: a clock that steps back changed how `ls` printed them.

## Plan

One step per suite, each its own edit: the stub and helper (about 20 lines), the three ENDTIME values (3 lines). Failures it had to prevent: a stub that hides a broken gate 1 (shown above), a stub whose refusal passes as the expected failure (the helper's check), and a margin that crosses the commit or lock times (30 s against 60 s).

## Gotchas

- Failure-pattern grep: FP-155, FP-174, FP-175 (`grep -niE 'timing|flake|under-load|health-check|parallel|clock|stub' docs/failure-patterns.md`; see Prior failures)
- Bash's `SECONDS` is not a steady clock: it follows the wall clock.

### Prior failures

- FP-174 (a file deleted mid-listing) and FP-175 (a pipe that breaks under load) are flakes fixed in the code, not by lowering the load. Here the fault is in the test, so the test is fixed.
- FP-155 is about links between documents and matched only on the word "stub".

## Files read

Last verified: 2026-12-23

- docs/working/research-2026-12-22-health-run-cost.md
- scripts/health-check.sh
- scripts/build-loop.sh
- scripts/run-tests.sh
- scripts/dev-cycle.sh
- scripts/board.sh
- scripts/lib/
- devcontainer-config/cc-first-open.sh
- devcontainer-config/install.sh
- test/
- docs/failure-patterns.md

## Appendix: the stepping clock

`gcc -shared -fPIC -O2 -DHALF=700 -o step700.so step.c`, then `LD_PRELOAD=.../step700.so bats FILE`. `HALF` is the rhythm in milliseconds.

```c
#define _GNU_SOURCE
#include <time.h>
#include <sys/time.h>
#include <sys/syscall.h>
#include <unistd.h>
static long off(void){ struct timespec m; syscall(SYS_clock_gettime, CLOCK_MONOTONIC_RAW, &m); return ((m.tv_sec*1000L + m.tv_nsec/1000000L) / HALF & 1) ? -2 : 0; }
int clock_gettime(clockid_t c, struct timespec *t){ int r=syscall(SYS_clock_gettime,c,t); if(!r && (c==CLOCK_REALTIME||c==CLOCK_REALTIME_COARSE)) t->tv_sec+=off(); return r; }
int gettimeofday(struct timeval *restrict v, void *restrict z){ struct timespec t; (void)z; clock_gettime(CLOCK_REALTIME,&t); if(v){v->tv_sec=t.tv_sec; v->tv_usec=t.tv_nsec/1000;} return 0; }
time_t time(time_t *p){ struct timespec t; clock_gettime(CLOCK_REALTIME,&t); if(p)*p=t.tv_sec; return t.tv_sec; }
int timespec_get(struct timespec *t,int b){ clock_gettime(CLOCK_REALTIME,t); return b; }
```

## For the dev cycle

1. **Candidate: steady the four tests that can fail on any step** (section 3, first four rows; tests only except where noted). T38 needs installs more than 3 s apart, or stamps it writes itself. T8 needs its stamp made a few seconds after the home directory, or the directory's time set back. The two `cc-first-open.bats` tests need sleeps of 4 s or more; the cause is `SECONDS` in `devcontainer-config/cc-first-open.sh`, which also means a real launch's read limit can be off by a few seconds, harmless at its default of 60.
2. **Candidate: a failure-pattern entry** for "a test hands a script a time from now, and the clock steps back before the script reads it". It is not added here because `docs/failure-patterns.md` would send a self-merge branch to the owner's review.
3. **Watch: `install-host.bats` T93** if it turns a health run red. One unexplained failure is on record here.
4. **The health run's slow set is now bounded by `install-host.bats`**, as the 2026-12-22 research expected, so a whole health run may end little sooner: that research put this change at about 6% of suite time, within its error. No full run was timed before and after. The next saving in the slow set is in `install-host.bats`.
