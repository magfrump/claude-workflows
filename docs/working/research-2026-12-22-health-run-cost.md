# Research: what a health run costs the dev cycle, and what to change first

**Dispatch before the check ends. That is the change to make first.** On 2026-12-22 the cycle's full runs took about 18 minutes each once they had the lock, and one also queued 17 minutes for it. The cycle started its next loops only after each run ended. The check does not protect anything by going first: the code it tests is already on main, and five of the nine red runs in the last ten records were followed by a dispatch anyway. Moving the wait behind the dispatch drops no check and shortens the wait on every run, whatever makes the run slow.

The runs are slow for two reasons. Most of the machine's load comes from outside this container, which the repo cannot change. And a few long test files keep the last workers busy while the rest sit idle. One of those files runs the whole repo's static checks three times, which is cheap to fix and should come second.

- **Goal**: Say where a full health run's time goes when the dev cycle runs it beside build loops, and pick the change that gives back the most waiting without dropping a check.
- **Problem framing**: the cost is the waiting, not the compute. Considered and discarded: "make the suites faster". The best schedule priced below still leaves a run of several minutes on a busy machine, and the dispatch would still wait for it.
- **Project state**: this branch delivers this doc · the first step of the roadmap item "cut what a health run costs the cycle" · not blocked (cite: docs/working/briefs/2026-12-22-health-run-cost.md)
- **Task status**: complete

"Records" are the cycle's own logs, `docs/working/cycles/cycle-*.md`, read at main's commit 45b5dff4. A "loop" is a build loop working on one brief; three can run at once, each in a "slot". "Red" means the check failed.

## 1. Where the time goes

Two full runs were started for this work, one after the other, from this branch's worktree at 45b5dff4. A sampler read the clock, `/sys/fs/cgroup/cpu.stat` (this container), `/proc/stat` (the whole machine) and the running test files once a second, and stamped each output line. "Share" is the container's part of the CPU the whole machine used over the same span; it counts other loops' work in this container too.

**Run 1: 8 jobs (the default), beside other loops, load average 25 to 35. Green, 2925 tests.**

| Part | Time | Of the run | Container's share of busy cores |
|---|---|---|---|
| Waiting for the lock | 0 s | 0% | |
| Static checks before the suites (1 to 4) | 2 s | 0.3% | too short to say |
| Fast suites | 398 s | 55% | 49% of 12.4 |
| Slow suites | 262 s | 36% | 40% of 7.0 |
| Shellcheck (check 6) | 58 s | 8% | 58% of 3.2 |
| Static checks after it (7 to 14) | 1 s | 0.2% | too short to say |
| **Whole run** | **721 s** | | **47% of 9.7** |

**Run 2: 4 jobs, load average falling to about 4. Red after 370 s**, on one fast test, so the slow suites did not run. The fast suites took 313 s (container's share 81% of 5.7) and shellcheck 55 s (51% of 2.5). Section 3 explains the failure.

**The ten slowest files** are 58% of all file time in run 1. A file's time is from the first sample that saw it running to the last.

| File | Run 1 | Of all file time | Container's share | Run 2 | Container's share |
|---|---|---|---|---|---|
| `test/cc-isolated-functions.bats` | 358 s | 11.2% | 51% | 163 s | 83% |
| `test/scripts/health-check.bats` (slow) | 250 s | 7.8% | 40% | alone: 177 s | 37% |
| `test/install-host.bats` (slow) | 217 s | 6.8% | 43% | alone: 188 s | 16% |
| `test/scripts/git-exec-state.bats` | 190 s | 6.0% | 51% | 83 s | 81% |
| `test/scripts/dev-cycle.bats` | 175 s | 5.5% | 54% | 73 s | 79% |
| `test/scripts/build-loop-check.bats` | 172 s | 5.4% | 50% | 72 s | 84% |
| `test/scripts/build-loop-orchestrator.bats` | 136 s | 4.3% | 50% | 62 s | 82% |
| `test/init-firewall-rules.bats` | 130 s | 4.1% | 50% | 51 s | 82% |
| `test/scripts/board.bats` (slow) | 126 s | 3.9% | 49% | alone: 147 s | 12% |
| `test/hooks/guard-trusted-writes.bats` | 102 s | 3.2% | 52% | 44 s | 83% |

"Alone" is the file run by itself with `bats --timing`, because run 2 never reached the slow suites.

What the tables show:

- **Load roughly doubles a file's time.** The seven fast files in the table took 2.2 to 2.5 times as long in run 1. Run 2 also had fewer jobs, so this does not separate the outside load from the run's own.
- **One file bounds each set.** `cc-isolated-functions.bats` ran for 358 of the fast set's 398 seconds, and `health-check.bats` for 250 of the slow set's 262. In the slow set fewer than 8 files were running for the last 241 seconds.
- **`health-check.bats` lints the whole repo three times**: once in its `setup_file`, and once each in "detects skill file with no YAML frontmatter" and "detects skill file with missing description field" (54 s and 57 s alone). Those two only need check 1. With check 6 itself, a health run lints the repo's 400 shell files four times, one file at a time.

**The cycle's own runs that day were slower.** Its logs were still in the session's scratch directory, and a log's creation and last-write times give the run's length. The nine runs by the cycle and its loops that got through both sets took 976 to 1180 s after the lock, median 1075 s. No CPU sample exists for them, so how much was outside load is not known. (The tenth, at 0359, stopped at a red fast set after 761 s, and its slow suites were then run apart for 510 s.)

**The lock queue is real but not the main cost.** Three of those ten runs waited for it: 1006 s (the cycle, at 0141), 490 s and 378 s (loops). Each wait is the overlap with the log of the run ahead.

## 2. How often each cost was paid

Counted by the script in the appendix over the last ten records (2026-12-03 to 2026-12-22):

| | Count |
|---|---|
| Full runs by the cycle | 48 |
| ...with only `docs/` changed since the run before | 18 |
| ...red | 9 |
| ...red with no change to blame | 3 |
| ...followed by a dispatch, so a slot stood free while it ran | 31 |

- **Checked by hand** on records 2026-12-15 (6 runs, 2 docs-only, 4 with a dispatch) and 2026-12-22 (7, 4, 6), against the records' `1.` and `10.` lines and `git diff --name-only`. Both agree.
- **The three with no change to blame** (2026-12-07-0533, 2026-12-23-0141 and -0359) were read by hand: each failed one test that then passed alone. The other six had three real causes: one broken suite, one shellcheck finding seen in four runs, and another shellcheck finding. Two of those six also had a flaky `board.bats` failure.
- **A free slot is counted by its result.** The records do not log slot state during the check, so this counts runs whose iteration dispatched afterwards. A slot that was free with no brief ready is not counted.

**The wait.** From an iteration's start to its first dispatch took a median of 13.6 minutes in the 31 iterations that ran the check, and 2.2 in the 24 that did not. Most of the second group were light passes, with less other work, so the gap overstates the check's part. The 2026-12-22 files say it more directly: in all six iterations that dispatched after a run, the dispatch came 18 to 74 seconds after the check (or its re-run) ended. The orchestrator had written its last edit script during the check a median of 15 minutes before that dispatch (3 to 22 minutes, 76 in total). Some of that time may have been thinking rather than idling.

## 3. A second cause of red runs: the clock steps back

Run 2's failure was not load. `test/scripts/build-loop-dispatch.bats` failed at "`--ended`'s ENDTIME is in the future": the test notes the time, then calls `build-loop.sh`, which refuses a time later than now. The container's wall clock steps back 1.6 s and then forward 4.4 s about every 33 seconds (seen in a 50 s probe and in both runs' samples), and one such step fell in the span when that file was running. The file then passed 3 of 3 alone. That the step caused this failure is inferred from the timing, not caught in the act.

So any test that compares two readings of the wall clock can fail here, on a quiet machine too. It also means a single time in this doc can be off by about 4 seconds.

## 4. The options

Divergent design, seeded with `docs/constraints.md` and the brief's own limits. The hard lines that bite are H2 (a gate fails closed; a cost-saving step falls through to the full one) and the brief's rule that no check is dropped or thinned for a code change. S7 (measure before budgeting a saving) and S8 (small, revertible units) rank what is left.

The schedule savings come from replaying run 1's file times on N workers. The replay gives 611 s for today's order where the run took 660, so read them as proportions. The two docs-only and dispatch figures come from section 2.

| Option | Expected saving | What a wrong pick lets through | Drops a check for code? |
|---|---|---|---|
| **A. Land and dispatch before the check ends** | About 330 of the 485 minutes the 31 dispatches waited, if a dispatch then comes at 5 minutes | Up to three loops start from a main that turns out red | No: the same run, reported later |
| B. Skip the rerun when only `docs/` changed since the last green run | 15 of 48 runs, 11 of them with a dispatch waiting (203 minutes, less the checks that must stay) | A docs change that breaks a suite nobody listed as reading `docs/` | No: any other path runs everything |
| C. Fast and slow sets at once | 8% of suite time; 35% if the longest files also start first | Nothing. A red fast set no longer stops the slow one, so a broken tree takes longer to say so | No: both sets always run |
| D. Split the slowest files (three in each set, halved) | 25% of suite time | A test lost in the move, unless the count is compared | No, if the test count stays the same |
| E. Trim `health-check.bats`'s two whole-repo runs | 111 s of its 177 alone; 6% of suite time, because `install-host.bats` then bounds the slow set | Nothing: check 1 still has to report each broken skill | No: the same assertions on check 1 |
| F. Fewer jobs while loops run | None: 4 jobs is 47% longer in the replay | Longer runs hold the lock longer | No: the same suites |
| G. Leave it | None | | No |

**Why A.**

- It is the only option whose saving does not depend on the load or the lock. The others make the wait shorter; A takes the dispatch out of it.
- What it gives up is small. The check runs on main as it was when the iteration began, so it never stood between a bad merge and main. Step 10 has no rule that a red check stops a dispatch, and in practice five of the nine red runs were followed by one.
- A later red means this for loops already dispatched: a flake changes nothing. For a real failure, they are left running. Their own full run shows the same failure, which they triage as pre-existing, and they merge main once the fix is in. The fix takes the next free slot. In the ten records that would have been three real causes in 48 runs.
- The cost is load: loops started earlier work beside the check, which could bring more load flakes. The number in section 5 watches for that.

**Why not the others first.**

- **B** loses most of its value once A is in: what remains is machine time and a shorter lock queue. It is also the only one that can miss something. Checks that read `docs/` and would have to stay: shellcheck (147 of its files are under `docs/`), doc freshness (11), the questions files (14), and at least five suites: `lever-measurement-drift`, `install-host`, `build-loop-read`, `build-loop-check` and `code-review-factcheck-replication`. Two of those are among the ten slowest, so the kept part is not short. The list came from file access times in run 1 and a search of the tests; it is not proven complete, because files read before the run do not show. None of the 18 docs-only runs found a new real failure.
- **C and D** are worth a unit each if runs still hurt after A. C with the longest files first gives more than D and moves no tests, but needs an order kept somewhere.
- **E** is small, tests only, and independent of A. It is the second unit.
- **F** is pruned. It would lengthen every run to relieve a load that is about half ours.

One option clearly leads on the brief's goal, so this is a decision and not a tentative pick. Scores were not taken from separate reviewers.

## 5. The first unit

- **Files:** `skills/dev-cycle/SKILL.md` (steps 1, 9 and 10) and `test/scripts/build-loop-orchestrator.bats`, which already pins sentences of that skill.
- **Policy:** review. `skills/dev-cycle/` is gate code and never self-merges.
- **Change:** step 1 starts the check as today and does not wait. The first land's `1.` line reads `health check running at SHA`. After step 10's dispatch the iteration waits for the check, triages it, removes the health checkout, writes the result on the `1.` line and lands again (step 10 already has a second land).
- **It fails safe:** the next iteration skips the check only when that line reads `passed at` or `unchanged since`. A session that dies in between leaves `running at`, so the check runs again.
- **Tests:** cases pinning the new order, the `running at` wording and that it is not one of the two skip words, and the rule for a red that comes after a dispatch.
- **The number that would show it did not work:** over the first ten iterations that both run the check and dispatch, the median time from the iteration's start to its first dispatch lock. It is 13.6 minutes over the ten records and 20.8 on 2026-12-22. Above 7, the change did not work. Also count the red runs with no change to blame: more than 1 in those ten (3 in 48 today) means the earlier loops are costing us in flakes.
- **What it leaves:** the iteration still ends after the check, so a loop that finishes during it waits for the next iteration.

## Gotchas

- Failure-pattern grep: FP-174, FP-175 (`grep -niE 'timing|flake|under-load|health-check|parallel' docs/failure-patterns.md`)
- FP-174 (another process deleting a file mid-listing) and FP-175 (a pipe that breaks under load) are both tests or checks that failed only beside other work. Both were fixed in the code and not by lowering the load, which is also the case against option F.
- The wall clock steps (section 3), so time a run by many samples or by long spans, not by two close readings.

## What exists, invariants, prior art

- `scripts/health-check.sh` takes the lock, runs checks 1 to 4, the suites, shellcheck, then the rest. `scripts/run-tests.sh` gives files to `bats --jobs` in path order and keeps each file's tests serial.
- Invariants the first unit keeps: the check runs from its own checkout, a red fast set still stops the slow one, one run at a time per repository, and a cycle record only ever changes its own iteration's block.
- Prior art: `docs/working/research-2026-11-10-cycle-overhead-numbers.md` (a quiet full iteration took 2.4 minutes without the check, which is where the 5-minute assumption for option A comes from, with room added) and decision-log row 61 (run the final test gate on a quiet machine, and re-run a failure alone before blaming a change).

## Files read

Last verified: 2026-12-22

- scripts/health-check.sh
- scripts/run-tests.sh
- scripts/test-run-report.sh
- scripts/build-loop.sh
- scripts/lib/dev-cycle-read.sh
- skills/dev-cycle/SKILL.md
- test/scripts/health-check.bats
- test/scripts/build-loop-dispatch.bats
- docs/working/cycles/
- docs/working/research-2026-11-10-cycle-overhead-numbers.md
- docs/working/research-2026-11-11-light-pass.md
- docs/constraints.md
- docs/failure-patterns.md
- docs/decisions/log.md

## Appendix: the count script

`python3 count.py REPO 45b5dff4`. "Replay" asks which runs option B would have skipped, starting from the last green run.

```python
#!/usr/bin/env python3
"""count.py REPO COMMIT: health runs in the last ten cycle records at COMMIT."""
import re, statistics as st, subprocess, sys
from datetime import datetime as D
repo, at = sys.argv[1:]
def git(*a, ok=False):
    p = subprocess.run(["git", "-C", repo, *a], capture_output=True, text=True, check=not ok)
    return p.returncode == 0 if ok else p.stdout
def commit(sha, block):  # one record mistypes its short name: fall back on "Main at:"
    for c in (sha, *re.findall(r"(?m)^Main at: ([0-9a-f]{8,40})", block)):
        if git("cat-file", "-e", c + "^{commit}", ok=True): return c
def docs_only(a, b): return all(n.startswith("docs/") for n in git("diff", "--name-only", a, b).splitlines())
runs, waits = [], {True: [], False: []}
prev = green = None
for rec in sorted(git("ls-tree", "--name-only", at, "docs/working/cycles/").split())[-10:]:
    for b in re.split(r"(?m)^(?=## Iteration )", git("show", f"{at}:{rec}"))[1:]:
        it = b.split()[2]
        one, ten = ("".join(re.findall(rf"(?m)^{n}\. .*", b)) for n in ("1", "10"))
        m = re.search(r"health check (?:passed|failed)[^.;:]*? at ([0-9a-f]{8,40})", one) or \
            re.search(r"from a detached checkout at ([0-9a-f]{8,40})", one)
        lock = re.search(r"lock UTC (\S+)Z", ten)
        wait = (D.fromisoformat(lock[1]) - D.strptime(it, "%Y-%m-%d-%H%M")).total_seconds() / 60 if lock else None
        if wait is not None and wait >= 0: waits[bool(m)].append(wait)
        if not m: continue
        red = bool(re.search("health check failed|Some checks failed", one)); sha = commit(m[1], b)
        kind = "first" if not prev else "docs" if docs_only(prev, sha) else "code"
        skip = bool(green) and docs_only(green, sha)   # replay: skip if only docs/ moved since the last green run
        runs.append((it, "red" if red else "green", sha[:8], kind, "skip" if skip else "run", "" if wait is None else f"{wait:.0f}"))
        prev = sha
        if not red and not skip: green = sha
print("iteration\tresult\tcommit\tsince last run\treplay\tminutes to first dispatch")
for r in runs: print(*r, sep="\t")
n = lambda f: sum(1 for r in runs if f(r))
print(f"runs {len(runs)}, red {n(lambda r: r[1]=='red')}, docs only {n(lambda r: r[3]=='docs')}, "
      f"replay skips {n(lambda r: r[4]=='skip')} ({n(lambda r: r[4]=='skip' and r[5])} with a dispatch), dispatch after the check {n(lambda r: r[5])}")
for k, w in waits.items(): print("with a run" if k else "no run", len(w), "dispatches, median", round(st.median(w), 1), "min, total", round(sum(w)))
```

## For the dev cycle

Nothing here is done yet. In order:

1. **Brief: dispatch before the health check ends** (review unit; section 5 has the files, tests and the number that would show it failed). Text for the brief: "Step 1 starts the health check and goes on without waiting. Steps 2 to 10 run beside it. The first land records `health check running at SHA`; after step 10's dispatch the iteration waits for the check, triages it as today, and lands the result. A red check that is not a flake becomes a fix brief that takes the next free slot, ahead of every other brief. Loops already running are not stopped."
2. **Brief: stop `test/scripts/health-check.bats` linting the whole repo for two check-1 tests** (self-merge, tests only). Run check 1 alone against the broken copy, as the file's other negative tests do, and keep the assertions that it fails and names the skill. One test should still show that a failed check makes the whole script exit non-zero. It worked if the file takes under 90 s alone (177 s today).
3. **Brief: the `--ended` test fails when the wall clock steps back** (section 3; self-merge if the fix stays in the test). First step: list the tests that compare two readings of the wall clock. The `2026-12-22-scrub-test-load-flake` brief covers time limits under load, not this.
4. **Later, only if runs still hurt after 1 and 2:** run both sets at once with the longest files first (option C), then lint files in parallel. Eight at a time took 16 s against 55 to 58 s, on a fairly quiet machine.
5. **For the roadmap item's text:** the timings in `scripts/health-check.sh` (171 s and 154 s) are from 2026-10-14 and are now well under what a run takes, even on a quiet machine for the fast set at 4 jobs (313 s).
