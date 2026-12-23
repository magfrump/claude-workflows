Commit: 27a59ed6

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-22-killed-resume-test-race
**Scope:** `git diff main...HEAD` (merge base 0bbf7dab): research doc, `scripts/test-run-report.sh`, two test files, four commit messages. The `docs/reviews/*killed-resume-test-race.md` files were excluded as instructed.
**Checked:** 2026-12-22 (executions 2026-12-23T04:00Z to 04:08Z)
**Total claims checked:** 25
**Summary:** 17 verified, 4 mostly accurate, 0 stale, 1 incorrect, 3 unverifiable

The one Incorrect is a commit-message line count that the branch's own last commit already corrects. The main live finding is Claim 13. In `--jobs` runs a test's output goes to GNU parallel's temp file, not a pipe, so the header's "unless the reader died first" condition does not hold there.

**Execution provenance.** Logs are in `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-killed-resume-test-race/r1/`, called `R1/` below. Each holds the exact command, cwd, UTC start time and exit code. The scripts there are unmodified copies of the author's; `jobs.sh` and `jobs2.sh` are mine. `W` is the checkout.

| Log | Command | cwd | Start (UTC) | Exit |
|---|---|---|---|---|
| leaf-old.txt | `order.sh W old leaf-first 5` | R1 | 04:00:07 | 0 |
| test-old.txt | `order.sh W old test-first 5` | R1 | 04:00:14 | 0 |
| reader-old.txt | `order.sh W old reader-first 5` | R1 | 04:00:18 | 0 |
| leaf-new.txt | `order.sh W exec leaf-first 5` | R1 | 04:00:22 | 0 |
| reader-new.txt | `order.sh W exec reader-first 5` | R1 | 04:00:26 | 0 |
| group-new.txt | `order.sh W exec group 5` | R1 | 04:00:31 | 0 |
| user.txt | `user.sh W` | R1 | 04:00:34 | 0 |
| tree.txt | `tree.sh W` | R1 | in log | 1 (its last `cat` finds no log, as expected) |
| jobs-old.txt | `jobs.sh W old` | R1 | 04:01:09 | 0 |
| jobs-new.txt | `jobs.sh W new` | R1 | 04:01:20 | 0 |
| slow-before.txt | `slowfile.sh` on the 0bbf7dab copy, 50 s | R1 | 04:01:30 | 0 |
| slow-after.txt | `slowfile.sh` on HEAD, 50 s | R1 | 04:02:34 | 0 |
| suite.txt | `bats test/scripts/run-tests.bats test/auto-approve-allowed-commands.bats` | W | 04:03:34 | 0 |
| jobs-reader.txt | `jobs2.sh W old reader` | R1 | 04:07:09 | 0 |
| jobs-kill.txt | `jobs2.sh W new kill` | R1 | 04:07:18 | 0 |

No claim matches an entry in `docs/reviews/hallucination-patterns.md`.

---

## Claim 1: "a TERM to `timeout` goes to the run's whole process group. ... The trap prints the `not ok` line to fd 3, the pipe to the process that reads bats' output, and only after that appends `failed ...` to the run log."

**Location:** `docs/working/research-2026-12-22-killed-resume-test-race.md:10`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the write order in `bats_exit_trap` and fd 3 in serial runs; does not hold for `--jobs` runs, where fd 3 is a file and the test is outside the run's process group.
**Legibility-target:** for-author

The write order is right. `/usr/libexec/bats-core/bats-exec-test`, inside `bats_exit_trap`:

```bash
printf 'not ok %d %s%s\n' "$BATS_SUITE_TEST_NUMBER" ... >&3
...
printf "%s %s\t%s\n" "$state" "$BATS_TEST_FILENAME" "$BATS_TEST_NAME" >>"$BATS_RUNLOG_FILE"
```
(excerpt from inside `bats_exit_trap`; whole function read)

- **Serial run:** fd 3 is the pipe. `R1/tree.txt`: `3 -> pipe:[26895640]`.
- **`--jobs 2` run:** `R1/jobs-reader.txt` shows `test fd3 -> /tmp/parHnYOV.par (deleted)`, and `R1/jobs-old.txt` shows `run pgid=325556 sleep pgid= 326881`.

Precise version: add "in a serial run". The doc notes the separate groups only later, at `:72`.

**Evidence:** `/usr/libexec/bats-core/bats-exec-test` (`bats_exit_trap`), `R1/tree.txt`, `R1/jobs-old.txt`, `R1/jobs-reader.txt`

---

## Claim 2: "Reproduction: `slowfile.sh` below (the real bats file, with each nested run's output reader at idle priority beside two busy loops on one CPU)"

**Location:** `docs/working/research-2026-12-22-killed-resume-test-race.md:14`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the script's described behaviour and whether the reference resolves; does not establish the failure rate.
**Legibility-target:** for-author

The description is right. The session scratchpad's `slowfile.sh` runs `chrt -i -p 0 $c; taskset -cp 3 $c` on the reader and starts two loops with `taskset -c 3`.

"Below" does not resolve. The script's name appears nowhere else in the doc and the file is not in the repo (paraphrased — no quote available because this is an absence of matches). The Counts section says only "One script for before and after" (`:21`), without naming it. Precise version: say it was a throwaway script that is not kept, or include it.

**Evidence:** `docs/working/research-2026-12-22-killed-resume-test-race.md:14`, `docs/working/research-2026-12-22-killed-resume-test-race.md:21`, `R1/slow-before.txt`

---

## Claim 3: "H1 ... result: refuted · learned: `h2` is recorded as **passed**, 5 of 5, since a bare `wait` returns 0, and `h3` then runs"

**Location:** `docs/working/research-2026-12-22-killed-resume-test-race.md:16`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the old fixture body with a TERM to the sleep alone; does not establish outcomes for tests that use `wait $!` or a foreground child.
**Legibility-target:** for-orchestrator-synthesis

My re-run gave `old leaf-first:       5 h2=passed h3=failed` (`R1/leaf-old.txt`).

**Evidence:** `R1/leaf-old.txt`

---

## Claim 4: "H2 ... (a) the teardown ran and the write got SIGPIPE; (b) reader first: no result, 5 of 5; test first: failed, 5 of 5"

**Location:** `docs/working/research-2026-12-22-killed-resume-test-race.md:17`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers parts (a) and (b) in serial runs; does not cover part (c) (Claim 5) or `--jobs` runs.
**Legibility-target:** for-orchestrator-synthesis

- (a) `R1/tree.txt` trace: `teardown 1797998469.134960444`, then `PIPE`, and no run log was written.
- (b) `old reader-first:       5 h2= h3=` (`R1/reader-old.txt`) and `old test-first:       5 h2=failed h3=failed` (`R1/test-old.txt`).

**Evidence:** `R1/tree.txt`, `R1/reader-old.txt`, `R1/test-old.txt`

---

## Claim 5: "(c) `h2` failed and `h3` without a result in 2 of 15 ... On the real file the same load gave the report's exact text"; "Before, slowed reader 42 / 26; After 60 / 0"; the three plain-load rows; "Machine load average was 22 to 35 throughout"

**Location:** `docs/working/research-2026-12-22-killed-resume-test-race.md:17`, `docs/working/research-2026-12-22-killed-resume-test-race.md:25-31`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers whether the direction reproduces; does not establish the exact historical counts or the load range.
**Legibility-target:** for-orchestrator-synthesis

The doc itself says "no log is kept in the repo" (`:31`). The direction reproduced at a load average of about 55, but on a small sample:

- **Before:** `TOTAL ok=4 not_ok=2` (`R1/slow-before.txt`). Only one of the two failures is consistent with the race: test 5, `*"1..2"*`. The other is a fixture start-up timeout, `wait_for "$T/sleep.pid"' failed`.
- **After:** `TOTAL ok=6 not_ok=0` (`R1/slow-after.txt`).

I did not re-run the plain-load rows or the 2-of-15 test.

**Evidence:** `R1/slow-before.txt`, `R1/slow-after.txt`

---

## Claim 6: "It ran the six tests matching `killed|removed since the run|results are gone`. All six kill a run."

**Location:** `docs/working/research-2026-12-22-killed-resume-test-race.md:21`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers those six tests; does not establish that they are all the tests that kill a run.
**Legibility-target:** for-orchestrator-synthesis

The filter matches exactly six `@test` lines. Two TERM a `sleeper_fixture` run and four call `kill_hung_run`, which does `kill -TERM "$pid"` (`test/scripts/run-tests.bats:557`).

A seventh test also TERMs a run but is not in the counts: "a run while another holds the lock exits 1 and runs nothing" (`:334`). It asserts nothing about recorded results.

**Evidence:** `test/scripts/run-tests.bats:294-309`, `test/scripts/run-tests.bats:323-337`, `test/scripts/run-tests.bats:426-440`, `test/scripts/run-tests.bats:547-562`

---

## Claim 7: "The forced orders with the committed `PARK` line, `h2` recorded: none in 15 (slowed reader), 5 (plain), 5 (reader first) and 5 (the sleep killed first)"

**Location:** `docs/working/research-2026-12-22-killed-resume-test-race.md:31`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `h2`; does not establish that the other tests are unaffected, since `h3` is recorded when the sleep dies well before the run.
**Legibility-target:** for-orchestrator-synthesis

I re-ran three of the four orders, all with no `h2` result:

- `exec group:       5 h2= h3=`
- `exec reader-first:       5 h2= h3=`
- `exec leaf-first:       5 h2= h3=failed`

The 15 slowed-reader repeats rest on the author's saved `park-orders.txt`: `exec group-slow-reader:      15 h2= h3=`.

**Evidence:** `R1/group-new.txt`, `R1/reader-new.txt`, `R1/leaf-new.txt`, `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-killed-resume-test-race/park-orders.txt`

---

## Claim 8: "Yes, a test that was only killed can be recorded as failed. Shown with the documented `kill -TERM -- -<pgid>`, no `timeout`, and the reader held (SIGSTOP) ... `--resume` ran only `h3`, and `--failed` then ran `h2` again and it passed." / "the false result is a failure, never a pass, and `--failed` clears it"

**Location:** `docs/working/research-2026-12-22-killed-resume-test-race.md:35-37`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the demonstrated sequence and the EXIT-trap path for a test interrupted mid-body; does not prove "never a pass" for a test that handles TERM itself, or whose child dies measurably before the test's own bash gets the TERM (Claim 3 shows that order gives "passed").
**Legibility-target:** for-orchestrator-synthesis

`R1/user.txt` shows, in order: `h2 recorded failed at try 1`, `Failed (1):` / `test/hang.bats: h2`, then `ok 1 h3` under `--resume`, then `ok 1 h2` under `--failed`.

"Never a pass" follows from the trap's branch for an unfinished body, `if [[ -z "$BATS_TEST_COMPLETED" || ...`, which ends in `local state=failed`. (excerpt from inside `bats_exit_trap`; whole function read)

**Evidence:** `R1/user.txt`, `/usr/libexec/bats-core/bats-exec-test` (`bats_exit_trap`)

---

## Claim 9: "one sentence in the report's "Next:" text for a stopped run, and two header lines. `scripts/run-tests.sh` is unchanged." / "already accepted "1 or 2 of 3" ... With the new fixture it asserts 1 again."

**Location:** `docs/working/research-2026-12-22-killed-resume-test-race.md:37`, `docs/working/research-2026-12-22-killed-resume-test-race.md:46`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the diff's contents; does not establish that the "Next:" branch fires only for stopped runs (it also fires for a failed `setup_file`).
**Legibility-target:** for-orchestrator-synthesis

- `git diff --numstat` gives `3	1	scripts/test-run-report.sh` and has no row for `run-tests.sh`.
- The old assertion was `recorded "[12]" of 3 tests`. The new one is `recorded 1 of 3 tests: it did not complete` (`test/scripts/run-tests.bats:308`).

**Evidence:** `scripts/test-run-report.sh:17-18`, `scripts/test-run-report.sh:142`, `test/scripts/run-tests.bats:308`

---

## Claim 10: "Failure-pattern grep: FP-009, FP-174, FP-175" with the pattern `flake|race-condition|run-tests|under-load|sigpipe`, and the descriptions of the three entries

**Location:** `docs/working/research-2026-12-22-killed-resume-test-race.md:50`, `docs/working/research-2026-12-22-killed-resume-test-race.md:60-63`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the pattern's matches in `docs/failure-patterns.md`; does not establish that no differently worded entry is relevant.
**Legibility-target:** for-orchestrator-synthesis

The pattern matches exactly those three entries, plus the taxonomy line `race-condition` at `docs/failure-patterns.md:39`. The descriptions fit:

- FP-009: `sigpipe-exit-141-no-output-jq-sort-head`
- FP-174: `gate-flakes-under-parallel-load`
- FP-175: `flake-under-load-echo-pipe-grep-q-sigpipe-141`

**Evidence:** `docs/failure-patterns.md:39`, `docs/failure-patterns.md:151`, `docs/failure-patterns.md:316-317`

---

## Claim 11: "GNU parallel puts jobs in their own groups, which a group KILL misses"

**Location:** `docs/working/research-2026-12-22-killed-resume-test-race.md:72`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the installed GNU parallel under `--jobs 2`; does not cover other versions.
**Legibility-target:** for-orchestrator-synthesis

`R1/jobs-kill.txt`: `run pgid=834455 sleep pgid= 836121`, then `after group KILL, sleep alive: yes`, in 2 of 2 runs.

**Evidence:** `R1/jobs-kill.txt`

---

## Claim 12: "The old test name ... is still quoted in `docs/reviews/` (four `q092b-*` reports and one `q092a` one) and in `runs/...`, in `docs/working/research-2026-12-22-hook-and-egress-text-fixes.md`, which asked for the rename, and in the brief"

**Location:** `docs/working/research-2026-12-22-killed-resume-test-race.md:88`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers exact-string matches outside this doc and this branch's own review reports; does not cover paraphrases of the old name.
**Legibility-target:** for-orchestrator-synthesis

A fixed-string grep finds:

- `q092b-2026-10-15`, `q092b-final-r1`, `-r2` and `-r3`, plus `q092a-final-r2`
- both `runs/probe-rerun-*/results/retest/corpus-bats.txt` files
- the hook-text research doc at `:61`, which says `"Bash deny rules" in the name would fix it`
- the brief at `:22`

This branch's own fact-check report also quotes the name. The list omits it.

**Evidence:** `docs/working/research-2026-12-22-hook-and-egress-text-fixes.md:61`, `docs/working/briefs/2026-12-22-killed-resume-test-race.md:22`

---

## Claim 13: "A test killed with the run can count as failed: on a TERM bats' exit trap records it unless the process reading bats' output died first."

**Location:** `scripts/test-run-report.sh:17-18`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers serial runs fully and the "can count as failed" conclusion in both modes; the "unless" condition does not describe `--jobs` runs.
**Legibility-target:** for-author

In a serial run the sentence is exact (Claim 4). In a `--jobs` run the test writes to GNU parallel's temp file, so there is no reader pipe to break (Claim 1).

- **Plain TERM, old fixture body, `--jobs 2`:** `failed test_s2` in 3 of 3 runs (`R1/jobs-old.txt`), with no slowed reader needed.
- **Reader killed first, `--jobs 2`:** `s2` was still recorded as failed in 1 of 2 runs, and was absent in the other (`R1/jobs-reader.txt`). I did not trace why it was absent.

This mode is in regular use: `scripts/health-check.sh:392-393` says "both runs pass --jobs HEALTH_CHECK_JOBS, default 8 or nproc when lower". Precise version: add "in a serial run", and say that a `--jobs` run usually records it as failed.

**Evidence:** `R1/jobs-old.txt`, `R1/jobs-reader.txt`, `R1/reader-old.txt`, `scripts/health-check.sh:392-393`

---

## Claim 14: "A test killed with the run can be listed as failed; --failed re-runs it once the run is complete."

**Location:** `scripts/test-run-report.sh:142`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers stop, `--resume`, then `--failed`; does not cover a log that no resume can complete (failed `setup_file`, lost earlier result), where `--failed` keeps refusing.
**Legibility-target:** for-orchestrator-synthesis

`run-tests.sh` refuses `--failed` on an incomplete log: `if [[ "$verdict" == partial ]]; then` ... `it did not complete` ... `exit 1`. Once complete, it re-runs the files with a failed line. (excerpt from the script's main body; read to the end) `R1/user.txt` shows the full sequence ending in `ok 1 h2`.

**Evidence:** `scripts/run-tests.sh` (`--failed` checks), `scripts/lib/run-log.sh` (`run_log_verdict`), `R1/user.txt`

---

## Claim 15: "Bash deny rules in the settings files no longer change the hook's decision (Q-092)"

**Location:** `test/auto-approve-allowed-commands.bats:190`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers well-formed Bash deny strings; does not cover a malformed `permissions.deny` (not an array, or holding a NUL), which the hook rejects, or `Edit` deny rules, which do change the decision.
**Legibility-target:** for-orchestrator-synthesis

The settings reader emits a deny record only for Edit rules: `test("^Edit(\\(|$)"))) | "E")` (`hooks/auto-approve-allowed-commands.sh:294`). The header at `:69-71` says the Bash deny reading "is gone". The test puts `Bash(*.credentials.json*)`, `Bash` and `Bash(ls:*)` in deny and still expects approval. It passes (`R1/suite.txt`, 89 of 89).

**Evidence:** `hooks/auto-approve-allowed-commands.sh:69-71`, `hooks/auto-approve-allowed-commands.sh:287-294`, `test/auto-approve-allowed-commands.bats:190-202`, `R1/suite.txt`

---

## Claim 16: "The test's process execs into the sleep, so a TERM to the run always leaves the test without a result."

**Location:** `test/scripts/run-tests.bats:100-102`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the parked test once its pid file exists, in serial and `--jobs 2` runs; does not cover a TERM before the pid file exists, or the results of sibling tests.
**Legibility-target:** for-orchestrator-synthesis

Results are written only by `bats_exit_trap`, in the `bats-exec-test` bash that `exec` replaces. `bats-exec-file` writes no run-log line (paraphrased — no quote available because this is an absence of code; whole file read).

There was no result for the parked test in 15 of 15 serial runs (three orders, five each) or in 3 of 3 `--jobs 2` runs. `R1/jobs-new.txt` lists only `test_g` and `test_s1`.

**Evidence:** `R1/group-new.txt`, `R1/reader-new.txt`, `R1/leaf-new.txt`, `R1/jobs-new.txt`, `test/scripts/run-tests.bats:107`

---

## Claim 17: "Left as a bash waiting for a background sleep, it would run bats' EXIT trap on the TERM, which records the test as failed whenever the process reading bats' output outlives the trap's write to it"

**Location:** `test/scripts/run-tests.bats:102-105`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the stated sufficient condition; does not establish that the reader's death prevents the record under `--jobs`, where fd 3 is a file and no such race applies (Claim 13).
**Legibility-target:** for-orchestrator-synthesis

With the reader alive the old body was recorded as failed in 5 of 5 serial runs (`R1/test-old.txt`) and 3 of 3 `--jobs 2` runs (`R1/jobs-old.txt`). With the reader dead first it had no result in 5 of 5 serial runs (`R1/reader-old.txt`).

**Evidence:** `R1/test-old.txt`, `R1/reader-old.txt`, `R1/jobs-old.txt`

---

## Claim 18: "The pid is written after the first exec, when that trap is already gone, so once the file exists a TERM is safe." (also research doc `:56`)

**Location:** `test/scripts/run-tests.bats:105-107`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the ordering of trap removal and file creation; does not establish that the file is non-empty the instant it exists, since the shell creates it before `echo` writes.
**Legibility-target:** for-orchestrator-synthesis

```bash
PARK='exec bash -c '\''echo $$ > "$1"; exec sleep 20'\'' _ "$BATS_TEST_DIRNAME/../sleep.pid"'
```
(`test/scripts/run-tests.bats:107`, complete line)

The redirection runs inside the new `bash -c`, which has no bats traps. `$$` stays the same across the second `exec`, so the recorded pid is the sleep's: `R1/jobs-new.txt` shows `comm=sleep`.

**Evidence:** `test/scripts/run-tests.bats:107`, `R1/jobs-new.txt`

---

## Claim 19: "a fast suite whose second test parks (see PARK) while $T/hang exists and passes otherwise, and whose third fails" / "a fast suite whose second test parks and whose third fails" (every killed fixture uses `PARK`)

**Location:** `test/scripts/run-tests.bats:109-116`, `test/scripts/run-tests.bats:524-531`
**Type:** Behavioral / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both fixtures and all their callers in the file; does not establish that the killing tests are free of other load-dependent timeouts.
**Legibility-target:** for-orchestrator-synthesis

`"@test \"s2\" { $PARK; }"` (`:114`) and `"... then $PARK; fi; }"` (`:529`) are the only places a fixture parks. All the `runner_bg` callers use one of the two fixtures. The `--jobs` kill test asserts `recorded "*" of 4 tests` (`:439`), so it did not depend on the parked test's result. The suite passes (`R1/suite.txt`).

**Evidence:** `test/scripts/run-tests.bats:114`, `test/scripts/run-tests.bats:439`, `test/scripts/run-tests.bats:529`, `R1/suite.txt`

---

## Claim 20: "fix(tests): a test killed with its run never records a result"

**Location:** commit fd988c1c, subject
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** True of this file's fixtures; false of tests in general, as the same commit's body says.
**Legibility-target:** for-author

For the fixtures it holds (Claim 16). For an ordinary test it does not: `R1/user.txt` shows `h2 recorded failed at try 1`, and the commit body says "a test killed with a run can be listed as failed". Precise version: "a parked fixture test killed with its run never records a result".

**Evidence:** `R1/user.txt`, commit fd988c1c

---

## Claim 21: "On a TERM that trap records the test as failed unless the process reading bats' output is already dead ... The parked test now execs into its sleep, so no trap is left. ... the runner is unchanged"

**Location:** commit fd988c1c, body
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers serial runs, the mode of the reported failure; does not hold as a condition under `--jobs` (Claim 13).
**Legibility-target:** for-orchestrator-synthesis

The evidence is that of Claims 4, 9 and 16: `old test-first:       5 h2=failed h3=failed`, `old reader-first:       5 h2= h3=`, and no `run-tests.sh` row in the numstat.

**Evidence:** `R1/test-old.txt`, `R1/reader-old.txt`, `R1/group-new.txt`

---

## Claim 22: "Repeats with the output reader slowed: 26 of 42 failed before, 0 of 60 after."

**Location:** commit fd988c1c, body
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers agreement with the research doc and the direction of the effect; does not establish the exact counts.
**Legibility-target:** for-orchestrator-synthesis

The numbers match the doc's table (`:25-26`) and are multiples of the six tests. No log was kept. My single pass each way gave 2 of 6 failed before (one consistent with the race, one a start-up timeout) and 0 of 6 after.

**Evidence:** `R1/slow-before.txt`, `R1/slow-after.txt`, `docs/working/research-2026-12-22-killed-resume-test-race.md:25-26`

---

## Claim 23: "Size: 24 changed code lines against main."

**Location:** commit e8f54cb9, body
**Type:** Reference
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the line count for `scripts/` and `test/`; does not imply any code problem.
**Legibility-target:** for-author

`git diff --numstat main...HEAD -- scripts test` gives `3 1`, `1 1` and `17 11`: 21 added and 13 removed. The code has not changed since fd988c1c. Commit 27a59ed6 already corrects this, so no action is needed unless history is being rewritten. It is a miscount, not a fabricated symbol, so it does not qualify for the hallucination log.

**Evidence:** commit e8f54cb9, commit 27a59ed6

---

## Claim 24: "Review pass 1 (k=1 fact-check, security, performance) found no red; the four ambers are wording in the research doc."

**Location:** commit e8f54cb9, body
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers that the commit adds four review files and edits the research doc; does not establish what the reports found.
**Legibility-target:** for-orchestrator-synthesis

The commit adds a fact-check report, a rubric, a performance review and a security review, and changes four lines of the research doc (`8 +-`). Checking the red and amber counts needs the rubric, which my brief told me not to read.

**Evidence:** commit e8f54cb9 (`git show --stat`)

---

## Claim 25: "The forced-order counts were re-run with the committed fixture line and came out the same." / "the code change is 21 lines added and 13 removed, not 24."

**Location:** commits e8f54cb9 and 27a59ed6, bodies
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the saved re-run output and the line count; does not cover the "fix-drift check" that 27a59ed6 cites as its source.
**Legibility-target:** for-orchestrator-synthesis

- `order.sh` reads the committed line: `eval "$(grep '^PARK=' "$wt/test/scripts/run-tests.bats")"`. The saved `park-orders.txt` has no `h2` result in 15, 5, 5 and 5 runs, and my re-runs of three orders agree.
- The line count is confirmed in Claim 23.

**Evidence:** `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-killed-resume-test-race/park-orders.txt`, `R1/group-new.txt`, `R1/reader-new.txt`, `R1/leaf-new.txt`

---

## Claims Requiring Attention

### Incorrect
- **Claim 23** (commit e8f54cb9): says 24 changed code lines; the count is 21 added and 13 removed. Already corrected in 27a59ed6.

### Stale
- None.

### Mostly Accurate
- **Claim 13** (`scripts/test-run-report.sh:17-18`): the "unless the process reading bats' output died first" condition is true only of serial runs. Under `--jobs`, output goes to a temp file and the killed test was recorded as failed in 3 of 3 plain TERMs.
- **Claim 1** (`docs/working/research-2026-12-22-killed-resume-test-race.md:10`): "whole process group" and "fd 3, the pipe" need "in a serial run".
- **Claim 2** (`docs/working/research-2026-12-22-killed-resume-test-race.md:14`): "`slowfile.sh` below" points to nothing in the doc or the repo.
- **Claim 20** (commit fd988c1c, subject): true of the parked fixture tests, not of any test killed with its run.

### Unverifiable
- **Claim 5** (`docs/working/research-2026-12-22-killed-resume-test-race.md:17`, `:25-31`): exact counts and load range need the original logs, which were not kept. The direction reproduced.
- **Claim 22** (commit fd988c1c): same counts, same reason.
- **Claim 24** (commit e8f54cb9): needs the pass-1 rubric, which I was told not to read.

## Goal-Alignment Note

**Success criterion:** "a fact-check report on every checkable claim in the diff and the commit messages, returned as your final message."

**Answered:** All five items under "Claims that need checking":
1. PARK comment: Claims 16-18.
2. Every killed fixture uses `PARK`, and the `--jobs 2` test: Claims 16 and 19.
3. Report header and "Next:" text: Claims 13-14.
4. Renamed test: Claim 15.
5. Research doc: Claims 1-12.

The commit messages are Claims 20-25. Both changed suites pass, 89 of 89. The checkout was left unmodified (`git status --short` was empty after the runs).

**Out of scope:** The `docs/reviews/*killed-resume-test-race.md` files, code quality and design choices. I did not re-run the three plain-load rows, the 2-of-15 test, the 15 slowed-reader `PARK` repeats, or `scripts/hermeticity-lint`.

**Escalate:**
- **Header wording (Claim 13):** this is text users see through `--help`, and the health check runs with `--jobs`. A short qualifier fixes it.
- **Another load-dependent failure remains possible.** The doc's goal is "the same result whatever the machine's load" (`:3`). At a load average of about 55, one "before" run failed because `wait_for "$T/sleep.pid"` hit its 10 s limit, not because of the race. `wait_for` is unchanged on this branch, so that failure can still happen. I did not see it in the one "after" pass (6 of 6).
