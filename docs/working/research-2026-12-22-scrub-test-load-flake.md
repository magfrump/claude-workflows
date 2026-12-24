# Research: the digest scrub test times out on a loaded machine

- **Goal**: Make the digest scrub test give the same verdict on a busy machine as on an idle one, while it still fails if the scrub becomes slow again.
- **Problem framing**: The test means to limit work, but it limits elapsed time, which also counts waiting for other processes. Considered and discarded: "the scrub got slower" (no code changed since the last green run, and its CPU time is still about 1/30 of the old algorithm's).
- **Project state**: this branch changes one test in `test/scripts/dev-cycle.bats` · standalone, from the roadmap item "the digest scrub test times out on a loaded machine" · not blocked (cite: docs/working/briefs/2026-12-22-scrub-test-load-flake.md)
- **Task status**: complete

## What exists

- `scrub` in `scripts/lib/dev-cycle-read.sh` is one perl process that strips control sequences from every output line. It cuts a line at 4096 bytes, and after each deletion it resumes 3 bytes before the deletion. The old algorithm restarted the line instead, so its cost grew with the square of the nesting depth. [observed]
- `scrub_reexec` in the same file runs `dev-cycle.sh` as a child whose stdout and stderr each pass through a `scrub`. `dev-cycle.sh` sets `-e` and `pipefail`, so a killed scrub ends the run with the scrub's own status. [observed]
- The test "the scrub strips C0, C1, bidi and tag characters from stdout and stderr" had two limited runs: `timeout 20` with one 80 KB line (fixture 003), and `timeout 10` with 1200 lines of 1300 nested layers added (fixture 004). The second one failed in the dev cycle. [observed]

## Invariants

- What the test asserts about stripped characters, and the fixtures, stay as they are (brief, criterion 6). [observed: the diff touches only the two limited runs, their status checks and comments]
- `scripts/dev-cycle.sh` and `scripts/lib/` do not change. [observed]
- A hang still ends. [observed: the outer `timeout`]

## Prior art

- `ulimit -t` is already used to bound CPU in the arithmetic-eval skill (`ulimit -t 5 … timeout 5`), next to a wall limit. No test in `test/` bounded CPU before this. [observed]

## Gotchas

- Failure-pattern grep: FP-174, FP-175
  - FP-174: a gate flaked under parallel load because another process deleted a listed file. FP-175: a pipe into `grep -q` flaked under load. Both failed only under load, but through a race or a signal, not a time limit, so neither fix applies here.
- Failure-pattern skip: the entry is drafted below for the dev cycle, because docs/failure-patterns.md is outside this brief's Paths
- CPU time is not fully independent of load: busy neighbours on shared cores slow each CPU second. The comments and the limit allow for it (see the measurements).
- A killed scrub cannot pass unseen: the run then ends with status 137, also when the scrub is killed after the digest's body has ended (3 of 3 in the review's fact-check). So the status check is enough. [observed]

## Measurements

16 CPUs (i7-13620H, WSL2). Other build loops kept the machine busy, except for two quiet moments, at 21:17 to 21:19 and from 22:30: the load average was 35 to 45 before any load of mine. "Heavy" adds 32 busy loops, each under `timeout`, stopped by PID, none left afterwards. All CPU figures are user + system.

### What the two limits measured (criterion 1)

| Command | Load average | Wall | CPU, all processes |
|---|---|---|---|
| 80 KB line (was `timeout 20`) | quiet, 3 runnable | 2.98 (first run), 0.23, 0.26 s | 0.31, 0.29, 0.33 s |
| same | 36 | 1.26, 1.19, 1.06 s | 0.74, 0.77, 0.75 s |
| same | 65, heavy | 2.41, 2.36, 2.39 s | 0.77, 0.73, 0.83 s |
| 1200 nested lines (was `timeout 10`) | quiet, 3 to 4 runnable | 2.23, 2.13, 2.19 s | 2.55, 2.43, 2.51 s |
| same | 36 to 40 | 7.63, 7.55, 6.48 s | 6.52, 6.65, 6.19 s |
| same | 64, heavy | 13.5, 26.1, 28.5 s | 7.44, 7.01, 7.28 s |
| 1200 nested lines, old algorithm | 40 | 127 s | 110 s |


The scrub process alone, on the same output:

| Scrub | Load | CPU |
|---|---|---|
| present | 35 to 53 (19 runs) | 3.37 to 3.83 s |
| present | heavy, up to 116 runnable (6 runs) | 3.90 to 4.72 s |
| old algorithm | 39 | 109 s |
| present | quiet, 2 to 3 runnable (3 runs) | 1.24 to 1.38 s |
| old algorithm | quiet, 3 runnable | 50.3 s |

Load therefore costs the scrub up to 3.8 times the CPU (shared cores), far less than it costs in waiting. The 10 s limit measured mostly how long the run waited for a CPU. The same work took from 2.1 s (quiet) to 28.5 s of wall time, and 2.4 s to 7.4 s of CPU.

### The fix under load (criterion 4)

Four rounds, each with 32 busy loops for 75 s: three with 4 copies of the new test and 4 of the old one at once (load average 50 to 86), and one after the review's fixes with 4 new, 2 old and 1 new test on the slow scrub (35 to 58). The new runs took 80 to 92 s, so their last seconds ran without the busy loops:

| Test | Passed | Failed |
|---|---|---|
| new | 16 | 0 |
| old | 0 | 14, all at the `timeout 10` run |

### The purpose holds (criterion 3)

A scratch copy with the resume line changed to `$i = 0;` (restart each line per layer):

| Load average | Result of the new test |
|---|---|
| quiet, 3 to 4 runnable | fails at the 1200-line run, status 137, after 14 s (a second run, by the review: 18 s) |
| 45 to 53 (other loops only) | fails at the 1200-line run, status 137, after 29 s |
| 35 to 80 (heavy), 3 runs | fails each time at the same line, status 137, after 62 to 85 s |

On a quiet machine (21:18) the slow scrub alone used 50.3 s of CPU, 4.2 times the limit, so the kernel ends it there too. At the second quiet moment (22:31), just after the slow copy's 14 s failure, the new test passed with the present scrub in 7 s, and so did the old test, in 6 s.

Not measured: load outside the WSL2 guest. This kernel keeps no steal time, so load on the Windows side may count as the scrub's CPU time (the review's reading of the kernel config).

## Design choice: how the test tells fast from slow

Prior pruning grep: no matches found for timeout, flak, CPU, test speed.

Constraints: load alone cannot fail it (hard; success: 10 or more passes with every CPU busy); the old algorithm fails it, idle or loaded (hard; success: the scratch copy fails in both); a hang ends (hard; success: an outer `timeout` stays); no change outside the test (hard; success: the diff names only the brief's Paths). Soft: few lines (repo S8), reuse of a known mechanism (S3), little added run time.

| # | Candidate | Load cannot fail it | Old algorithm fails it | Hang ends | Verdict |
|---|---|---|---|---|---|
| 1 | Do nothing | ✗ 0 of 14 passed | ✓ | ✓ | out |
| 2 | Longer wall limit | ⚠ fast took 28.5 s loaded; slow took about 35 s on the authoring host | ~ no gap to put a limit in | ✓ | out |
| 3 | CPU limit per process (`ulimit -t`) | ✓ | ✓ | ✓ with an outer limit | **picked** |
| 4 | CPU total, read with `times` or `time` | ✓ | ✓ but only after the slow run ends, 110 s of CPU | ✓ | dominated by 3 |
| 5 | Compare the CPU of two inputs: 1200 lines of 1300 layers against 12000 of 130 | ✓ present algorithm: 1.1 times | ✓ old: 7.6 times | ✓ | works; second digest run and more lines |
| 6 | Smaller input | ~ shrinks fast and slow alike | ✗ weaker | ✓ | out |
| 7 | Retry on timeout | ⚠ load lasts longer than a retry | ✓ | ✓ | out |
| 8 | Skip when the load is high | ⚠ hides a slow scrub | ✗ | ✓ | out |
| 9 | Count loop steps inside the scrub (ideal) | ✓ | ✓ | ✓ | out: changes `scripts/lib/` |

Decision (one option dominates): **3**. It takes the fewest lines, adds no run time, and stops a slow scrub after 12 s of CPU instead of letting it finish. Candidate 5 is the only one that also cancels the machine's own speed; it is the fallback if a slower machine ever fails the test.

- **Why 12 s per process.** The scrub is the costliest process of the run. Its worst reading was 4.7 s with every CPU busy, 2.5 times under the limit. The old algorithm's best was 50.3 s on the quiet machine, 4.2 times over it (about 35 s on the authoring host, by the old comment).
- **Why 300 s outside.** It only ends a hang. The slowest single run timed took 28.5 s.
- **What it no longer catches.** Slowness that uses little CPU in any one process: waiting, or work split over many processes. The old limits caught it by accident; now only the 300 s limit does. The scrub is one process that waits only for its input, so this matters only if it is redesigned.
- **Falsifier.** If this is right, the test never again fails with status 137 or 124 on unchanged scrub code; one such failure means the limit is too close, and candidate 5 replaces it.
- The `timeout 20` run uses the same helper. It had room (2.4 s at worst), but one helper is simpler than two rules.

## Plan

1. In the test, add `bounded` (outer `timeout 300`, `ulimit -t 12`), use it for both limited runs, and rewrite the comments. About 15 lines. Done.
2. Measure as above. Done.
3. Run the whole file, the hermeticity lint and the confinement probe. See "Tests".
4. Review with `/code-review`, then set the brief to done.

Implementation order: `1 → 2 → 3 → 4`.

## Tests

- `scripts/hermeticity-lint --root .`: passes, 143 files checked.
- `scripts/confine-tests.sh --probe`: exit 3, first line `confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run.` So the runs below are unconfined.
- `scripts/run-tests.sh test/scripts/dev-cycle.bats`: 116 of 116 pass (load average about 50).

## Other wall-clock limits of 20 s or less in test/ (criterion 5)

Found by searching for `timeout N`, `--timeout`, `timeout=`, `SECONDS`, `deadline` and polling loops. Times are whole tests at a load average of about 45. "Unlikely" means load would have to slow the command by the factor given.

### Limits on how long a command may take

| Where | Limit | Could load alone fail it? |
|---|---|---|
| `test/lite-review-grammar.bats`, `parse_timed` | 20 s | Unlikely: 0.2 to 0.4 s, so 50 times. Same kind as this test (guards against a slow regex), with a wide gap |
| `test/hermeticity-lint.bats`, "does not backtrack exponentially" | 10 s | Unlikely: 0.2 s, 50 times |
| `test/cross-model-review-parse.bats`, "parses fast" | 5 s | Unlikely: 0.3 s, about 18 times, the least room of the three slow-regex guards |
| `test/cc-first-open.bats`, "a link to a device is never read" | 20 s | Unlikely: 1.0 s for the whole test. Guards against a hang |
| `test/cc-push.bats`, the FIFO `HEAD` case | 10 s | Unlikely: 0.5 s for the whole test. Guards against a hang |
| `test/cc-isolated-functions.bats`, the FIFO `gitdir` back-pointer case | 20 s | Unlikely: one scan, about 1 s. Guards against a hang |
| `test/cc-isolated-functions.bats`, two "exit scan size cap" cases (`SECONDS - t0 -lt 20`) | 20 s | Unlikely: 1.0 to 1.4 s for the whole test |
| `test/guides-paste-check.bats`, `setup_file`'s `--timeout 3` | 3 s a block | Possible: each fixture block must start zsh and finish in 3 s, and the expected results are exact. |
| `test/cc-first-open.bats`, two cases with `FO_TIMEOUT=1` | 1 s | Possible under extreme load: each `find` walk must also end within 1 s, or the check prints another message than the one the case expects |
| `test/skills/arithmetic-eval/mode1-equiv.py`, `timeout=10` | 10 s | Unlikely: a python start and one expression |
| `test/test_cc_sni_proxy.py`, proxy start (5 s), connection (5 s), `proc.wait(5)` | 5 s | Possible under extreme load: a python process must start and listen within 5 s |

### Polling loops that give up after 20 s or less

Load fails these when a background process has not reached a state in time.

| Where | Limit | Could load alone fail it? |
|---|---|---|
| `test/scripts/run-tests.bats`, `wait_unlocked` and `wait_for` | 10 s | Possible: waits for a nested bats run to start |
| `test/cc-isolated-functions.bats`, the interrupted exit scan | 10 s | Possible: waits for a whole launcher run to reach its scan |
| `test/init-firewall-rules.bats`, "SIGTERM mid-resolution" | 10 s | Unlikely: waits for a stubbed `dig` to start |
| `test/guides-paste-check.bats`, "told to stop mid-run" | 10 s | Unlikely: waits for one zsh to start |
| `test/install-host.bats`, the `seq 200` feeds (6 places) | 20 s, one 10 s | Possible: waits for the installer to stage its files |
| `test/install-host.bats`, `tmpdir_writer` | 20 s | No: the cases then pass, but without the tampering they are meant to test |
| `test/install-host.bats`, fixed waits of 1.5 to 2 s before a tamper (4 places) | 2 s | Possible: the installer must have reached its next stage by then |
| `test/scripts/run-tests.bats` and `test/init-firewall-rules.bats`, a stub's `sleep 20` | 20 s | Unlikely: the test must act on the parked process within 20 s |
| `test/scripts/build-loop-dispatch.bats`, the held dispatch lock | 5 s to see the lock, held 20 s | Unlikely: the lock is taken at once, but `--start` must reach it within 20 s |

### Limits a test wants to be reached

Load only makes these fire sooner, so it cannot fail them: the 0.2 s socket timeouts that are retried in `test/test_cc_sni_proxy.py`, and `CC_FIREWALL_LOCK_WAIT=1` in `test/init-firewall-rules.bats` (3 places).

`test/scripts/health-check-lock.bats` is different. Its `HEALTH_CHECK_LOCK_WAIT` case sleeps 0.5 s for `flock` to start and holds the lock 4 s, so a start slower than either could fail it (possible). In its first case the second run must reach the lock while the first holds it (possible).

Not limits: `timeout 5` as text in `test/hermeticity-lint.bats`, `test/skills/mode1-equiv.bats` and `test/skills/arithmetic-eval-gate.bats` (a fixture or a pattern to match), the `timeout 5` text in `test/skills/arithmetic-eval/mode1-equiv.py`, which strips it before running the program, and `--timeout 0` in `test/guides-paste-check.bats` (a usage error).

## For the dev cycle

- **Limits to watch.** None of the others failed here. If one flakes under load, the likeliest are `FO_TIMEOUT=1` in `test/cc-first-open.bats`, `--timeout 3` in `test/guides-paste-check.bats`, the 0.5 s and 4 s waits in `test/scripts/health-check-lock.bats`, and the 10 s waits in `test/scripts/run-tests.bats`. A longer limit is enough for each, because none has to tell fast code from slow. None needs work now.
- **A gap the review found, also in main.** The 1200-line run checks only the exit status. A scrub that gave up after 1201 deletions in a line would leave a control sequence in the output and pass. The present scrub leaves none. A follow-up could also assert that this run's output holds no `$'\xc2\x9b'`; this brief keeps the assertions as they are.
- **Drafted failure-pattern entry**, for `docs/failure-patterns.md` with the next free number and the date (that file is outside this brief's Paths):
  `- **FP-NNN** DATE symptom:test-with-a-10-s-timeout-fails-with-status-124-only-on-a-loaded-machine-wall-clock-limit-used-to-tell-a-fast-algorithm-from-a-slow-one cause:resource-cap-wrong fix:adjust-the-cap ref:docs/working/research-2026-12-22-scrub-test-load-flake.md`

## Files read

Last verified: 2026-12-22
test/scripts/dev-cycle.bats
scripts/dev-cycle.sh
scripts/lib/dev-cycle-read.sh
docs/failure-patterns.md
docs/decisions/
test/lite-review-grammar.bats
test/hermeticity-lint.bats
test/cross-model-review-parse.bats
test/cc-first-open.bats
test/cc-push.bats
test/cc-isolated-functions.bats
test/guides-paste-check.bats
test/skills/arithmetic-eval/mode1-equiv.py
test/test_cc_sni_proxy.py
test/scripts/run-tests.bats
test/init-firewall-rules.bats
test/install-host.bats
test/scripts/build-loop-dispatch.bats
test/scripts/health-check-lock.bats
