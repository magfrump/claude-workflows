Commit: 2e082865

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-22-killed-resume-test-race
**Scope:** git diff main...HEAD (4 files), plus the two commit messages
**Commit:** 2e082865
**Replication:** k=1 (loop pass, decision 031)
**Checked:** 2026-12-22 (log timestamps are UTC, 2026-12-23)
**Total claims checked:** 17
**Summary:** 12 verified, 4 mostly accurate, 0 stale, 0 incorrect, 1 unverifiable

No claim matches an entry in `docs/reviews/hallucination-patterns.md`.

**Provenance for executed claims.** Logs are in `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-killed-resume-test-race/fc1/` ("fc1"), which was also the cwd unless stated. "W" is the checkout. The probe scripts are copies of the author's, changed in two ways: CPU 3 became CPU 5, and `order.sh` gained a `park` form that uses the committed `PARK` line verbatim. "Old" is `git archive main`, unpacked in fc1/old.

| Log | Command | Exit | Started (UTC) |
|---|---|---|---|
| order.log | `bash fc1/order.sh W <form> <order> 3`, six combinations | 0 each | 03:11:56 |
| user.log | `bash user.sh W` | 0 | 03:11:40 |
| tree.log | `bash fc1/tree.sh W` | 1 (final `cat` of a log that rightly does not exist) | 03:12:07 |
| before.log | `bash fc1/slowfile.sh fc1/old/test/scripts/run-tests.bats 'killed\|removed since the run\|results are gone' 45` | 0 | 03:12:11 |
| after.log | the same with `W/test/scripts/run-tests.bats` | 0 | 03:13:18 |
| hook.log | cwd W: `bats -f 'Bash deny rules\|an Edit deny\|Edit deny counts' test/auto-approve-allowed-commands.bats` | 0 | 03:14:26 |

---

## Claim 1: "`runner_bg` ... a TERM to `timeout` goes to the run's whole process group. bats 1.8.2 runs each test in its own bash ... The trap prints the `not ok` line to fd 3, the pipe to the process that reads bats' output, and only after that appends `failed ...` to the run log. bash runs an EXIT trap when a TERM ends it."

**Location:** `docs/working/research-2026-12-22-killed-resume-test-race.md:10`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a serial run with bash 5.2.15 and bats 1.8.2; does not establish the same for `--jobs N`, where GNU parallel gives each job its own process group and relays the TERM itself.

The order inside `bats_exit_trap` is `printf 'not ok %d %s%s\n' ... >&3`, then the stack trace and failed command (also `>&3`), then `printf "%s %s\t%s\n" "$state" ... >>"$BATS_RUNLOG_FILE"` (`/usr/libexec/bats-core/bats-exec-test`, excerpts from inside `bats_exit_trap`, which continues to `exit "$status"`; read). In tree.log every process has `timeout`'s pgid, and the test's fd 3 is the same pipe as the reader's stdin. The trace shows `teardown ...` then `PIPE`.

**Evidence:** `/usr/libexec/bats-core/bats-exec-test`, `test/scripts/run-tests.bats:77-84`, fc1/tree.log

---

## Claim 2: "H1 ... refuted · learned: `h2` is recorded as **passed**, 5 of 5, since a bare `wait` returns 0, and `h3` then runs."

**Location:** `docs/working/research-2026-12-22-killed-resume-test-race.md:16`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the outcome and the refutation of the brief's cause (3 of 3 here); does not establish the author's exact count of 5.

order.log: `old leaf-first: 3 h2=passed h3=failed`.

**Evidence:** fc1/order.log

---

## Claim 3: "H2 ... confirmed · (a) the teardown ran and the write got SIGPIPE; (b) reader first: no result; test first: failed; (c) `h2` failed and `h3` without a result in 2 of 15"

**Location:** `docs/working/research-2026-12-22-killed-resume-test-race.md:17`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the mechanism, (a), and both forced orders in (b); does not establish the 2 of 15 rate in (c), or the exact quoted report line on the real file, which my run did not print.

order.log: `old reader-first: 3 h2= h3=` and `old test-first: 3 h2=failed h3=failed`. tree.log: `teardown ...` then `PIPE`, with no run log written. On the real old file, the slowed reader broke the "3 of 5 ... 2 without a result" assertion (before.log).

**Evidence:** fc1/order.log, fc1/tree.log, fc1/before.log

---

## Claim 4: "It ran the six tests matching `killed|removed since the run|results are gone`. All six kill a run."

**Location:** `docs/working/research-2026-12-22-killed-resume-test-race.md:21`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the six matched tests; does not establish that they are all the tests that kill a run. A seventh, "a run while another holds the lock exits 1 and runs nothing", also does (`kill -TERM "$pid"`, `test/scripts/run-tests.bats:334`), but asserts nothing about results after the kill.

Test numbers up to 6 appear in before.log, and after.log's 18 results are three rounds of six. Each of the six calls `kill_hung_run` or `kill -TERM "$pid"` (paraphrased — no quote available because the calls are spread over six tests; lines in Evidence).

**Evidence:** `test/scripts/run-tests.bats:299`, `:432`, `:566`, `:615`, `:623`, `:678`, `:725`; fc1/before.log, fc1/after.log

---

## Claim 5a: Slowed reader: failures before the change, none after ("26 of 42 failed before, 0 of 60 after", also in commit fd988c1c)

**Location:** `docs/working/research-2026-12-22-killed-resume-test-race.md:25-26`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the effect, reproduced independently at 9 of 18 failed before and 0 of 18 after; does not establish the author's exact tallies, for which no log was kept.

before.log: `TOTAL ok=9 not_ok=9`. after.log: `TOTAL ok=18 not_ok=0`, with `slowed readers: 36`, so the slowing was active. System load was about 27 to 32.

**Evidence:** fc1/before.log, fc1/after.log

---

## Claim 5b: The three unslowed "before" rows (10, 11 and 9 results, 0 failed) and "Machine load average was 22 to 35 throughout"

**Location:** `docs/working/research-2026-12-22-killed-resume-test-race.md:27-31`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers only that the stated durations sum to 135 s, matching "about two minutes"; does not establish the counts or the load range.

There is no captured output, and the 8-busy-process row exceeds the review's limit of 2 busy processes. The load I saw (17 to 32) is compatible with the stated range. (paraphrased — no quote available because the claim is about past runs with no log)

**Evidence:** `docs/working/research-2026-12-22-killed-resume-test-race.md:27-31`, fc1/after.log

---

## Claim 6: "The forced orders with the new fixture, `h2` recorded: none in 15 (slowed reader), 5 (plain), 5 (reader first) and 5 (the sleep killed first)."

**Location:** `docs/working/research-2026-12-22-killed-resume-test-race.md:31`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the outcome with the committed `PARK` in the plain, reader-first and sleep-first orders, 3 each; does not establish the author's counts or the forced slowed-reader order with `PARK`.

The conclusion holds: order.log has `h2=` empty in all nine `park` runs. The imprecision is "the new fixture". The surviving `order.sh` tests a different body, `echo "$BASHPID" > ".../sleep.pid"; exec sleep 20;`, which writes the pid before the only exec. That is the ordering the same doc's Gotchas (line 56) warn against. Precise version: "with a fixture that execs into its sleep", or re-run with `PARK`.

**Evidence:** `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-killed-resume-test-race/order.sh`, fc1/order.log

---

## Claim 7: "a test that was only killed can be recorded as failed ... `--resume` ran only `h3`, and `--failed` then ran `h2` again and it passed ... the false result is a failure, never a pass, and `--failed` clears it."

**Location:** `docs/working/research-2026-12-22-killed-resume-test-race.md:35-37`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a group TERM on a serial run with a foreground child; does not establish the result when only a test's child is killed (Claim 2 shows that can record a pass), or for tests that install their own TERM trap.

user.log: `h2 recorded failed at try 2`; the report lists `test/hang.bats: h2`; the resume runs `ok 1 h3`; `--failed` runs `ok 1 h2`. "Never a pass" follows from the trap: a killed test has not reached `BATS_TEST_COMPLETED=1`, so `if [[ -z "$BATS_TEST_COMPLETED" || ...` takes the `not ok` branch (`bats-exec-test`, excerpt from inside `bats_exit_trap`; whole function read).

**Evidence:** fc1/user.log, `/usr/libexec/bats-core/bats-exec-test`

---

## Claim 8: "already accepted "1 or 2 of 3" for this race. With the new fixture it asserts 1 again."

**Location:** `docs/working/research-2026-12-22-killed-resume-test-race.md:46`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the assertion's history; does not establish anything about other loosened assertions.

Commit de61bc28c replaced `recorded 1 of 3 tests` with `recorded "[12]" of 3 tests`, with a comment naming the same race. HEAD has `recorded 1 of 3 tests: it did not complete` (`test/scripts/run-tests.bats:308`).

**Evidence:** `test/scripts/run-tests.bats:308`, commit de61bc28c

---

## Claim 9a: "Failure-pattern grep: FP-009, FP-174, FP-175", with the stated pattern

**Location:** `docs/working/research-2026-12-22-killed-resume-test-race.md:50,60`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the set of FP entries the pattern matches; does not establish that no related entry exists under other words.

Re-running the grep matches these three entries and one vocabulary line, `docs/failure-patterns.md:39`: "`race-condition` — concurrent access to shared state without serialization".

**Evidence:** `docs/failure-patterns.md:39`, `:151`, `:316`, `:317`

---

## Claim 9b: "FP-009, FP-175: SIGPIPE deciding a result under load."

**Location:** `docs/working/research-2026-12-22-killed-resume-test-race.md:62`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the summary of the two entries; does not establish whether FP-009's failure was in practice load-sensitive.

SIGPIPE is right for both, but "under load" is recorded only for FP-175 (`symptom:false-missing-field-flake-under-load-echo-pipe-grep-q-sigpipe-141-under-pipefail`). FP-009 reads `symptom:sigpipe-exit-141-no-output-jq-sort-head`, and its commit a5a7058 describes a script abort without mentioning load. Precise version: "SIGPIPE deciding a result (FP-175 under load)".

**Evidence:** `docs/failure-patterns.md:151`, `:317`, commit a5a7058

---

## Claim 10a: "Park by `exec` ... Four lines, one place"

**Location:** `docs/working/research-2026-12-22-killed-resume-test-race.md:71`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the size of the fixture change; does not establish anything about the choice itself.

The mechanism is one code line, `PARK='exec bash -c ...` (`test/scripts/run-tests.bats:107`), under an eight-line comment, used in two changed fixture lines. No obvious count gives four lines in one place. Precise version: "one definition, used by both fixtures".

**Evidence:** `test/scripts/run-tests.bats:100-107`, `:113`, `:531`

---

## Claim 10b: "KILL the group ... No trap runs either, but ... GNU parallel puts jobs in their own groups, which a group KILL misses"

**Location:** `docs/working/research-2026-12-22-killed-resume-test-race.md:72`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers GNU parallel 20221122 as installed; does not establish other versions, and no group KILL was run.

parallel starts jobs through `open3_setpgrp`, which calls `setpgrp`. On TERM its handler calls `wait_and_exit(255)`, which calls `killall()`, commented "Kill all jobs by killing their process groups". KILL cannot be caught, so that relay would not run. This is also why the TERM-based `--jobs 2` test works.

**Evidence:** `parallel:5327-5330`, `:5488-5497`, `:10605`, `:10740` (the script at `command -v parallel`)

---

## Claim 11: "The old test name ... is still quoted in `docs/reviews/` (four `q092b-*` reports and one `q092a` one) and in `runs/...` ... All are records of past runs"

**Location:** `docs/working/research-2026-12-22-killed-resume-test-race.md:88`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers tracked files at HEAD via `git grep`; does not establish untracked or other-branch copies.

Every listed file is right, but the list is incomplete. It omits `docs/working/research-2026-12-22-hook-and-egress-text-fixes.md:61` (which suggested this rename) and the brief, `docs/working/briefs/2026-12-22-killed-resume-test-race.md:22`. The brief's criterion 5 asks for other files quoting the old name to be listed.

**Evidence:** `docs/working/research-2026-12-22-hook-and-egress-text-fixes.md:61`, `docs/working/briefs/2026-12-22-killed-resume-test-race.md:22`

---

## Claim 12: "A test killed with the run can count as failed: on a TERM bats' exit trap records it unless the process reading bats' output died first."

**Location:** `scripts/test-run-report.sh:17-18`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers serial runs in both directions; does not establish the `--jobs` case, where a job's output goes to parallel and not straight to bats' reader, or tests that have replaced their own process (as `PARK` does).

Reader alive: `h2=failed`. Reader dead: `h2=` empty (order.log, `old test-first` and `old reader-first`). user.log shows it with the documented group TERM.

**Evidence:** fc1/order.log, fc1/user.log

---

## Claim 13: "A test killed with the run can be listed as failed; --failed re-runs it once the run is complete."

**Location:** `scripts/test-run-report.sh:142`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers stop, then `--resume` to completion, then `--failed`; does not establish a path for runs a resume cannot complete (failed `setup_file`, unparsable file), which `--failed` keeps refusing.

`--failed` refuses while `"$verdict" == partial`. Afterwards it keeps files with `$1 == "failed"` results, which the fold carries over from the earlier log: `if ($0 ~ /^(passed|failed) /) { ... r[t] = $0 }` (`scripts/lib/run-log.sh`, excerpt from inside `run_log_folded`; whole function read). user.log shows the full sequence.

**Evidence:** `scripts/run-tests.sh`, `scripts/lib/run-log.sh`, fc1/user.log

---

## Claim 14: "Bash deny rules in the settings files no longer change the hook's decision (Q-092)"

**Location:** `test/auto-approve-allowed-commands.bats:188`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers well-formed Bash deny rules, for which the old name was too wide; does not establish malformed deny entries (separate tests say a NUL in a deny rule or a wrong-shaped file fails closed).

The hook's only deny test is `select(any((.deny // [])[]; type == "string" and test("^Edit(\\(|$)"))) | "E"` (`hooks/auto-approve-allowed-commands.sh:294`). The renamed test and the three Edit-deny tests pass (hook.log).

**Evidence:** `hooks/auto-approve-allowed-commands.sh:294`, fc1/hook.log

---

## Claim 15: "The test's process execs into the sleep, so a TERM to the run always leaves the test without a result. ... The pid is written after the first exec, when that trap is already gone, so once the file exists a TERM is safe."

**Location:** `test/scripts/run-tests.bats:100-106`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a TERM sent once `sleep.pid` exists, in the forced orders and the real tests, `--jobs 2` included; does not establish a TERM before the pid file exists, or that later tests in the file have no result (killing only the sleep lets `h3` run and record).

bats runs the test function in the `bats-exec-test` process itself (`"$BATS_TEST_NAME" >>"$BATS_OUT" 2>&1 4>&1`), so `exec` replaces the process holding the trap, and that function is the only writer of the test's passed or failed line. The redirect creating the pid file is inside the exec'd `bash -c`, which has no trap. `$$` survives the second exec, so the recorded pid is the sleep's. order.log: `h2=` empty in 9 of 9 `park` runs; after.log: 0 of 18 failed.

**Evidence:** `test/scripts/run-tests.bats:107`, `/usr/libexec/bats-core/bats-exec-test`, fc1/order.log, fc1/after.log

---

## Claim 16: "Left as a bash waiting for a background sleep, it would run bats' EXIT trap on the TERM, which records the test as failed whenever the process reading bats' output outlives the trap's write to it"

**Location:** `test/scripts/run-tests.bats:102-105`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the mechanism and direction of the race; "the trap's write" is really several writes to fd 3 before the log line, all of which the reader must outlive.

Shown by Claims 1 and 3: `old test-first` gives `h2=failed`, `old reader-first` gives nothing.

**Evidence:** `/usr/libexec/bats-core/bats-exec-test`, fc1/order.log, fc1/tree.log

---

## Claim 17: Every killed fixture parks through `PARK` (`sleeper_fixture`: "whose second test parks"; `hang_fixture`: "parks (see PARK)"; plan item 1; commit "The parked test now execs into its sleep")

**Location:** `test/scripts/run-tests.bats:109-115`, `:524-533`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all seven tests in the file that kill a run (three with `sleeper_fixture`, four with `hang_fixture`); does not establish other test files.

Both fixtures expand `$PARK` (`"@test \"s2\" { $PARK; }"` and `... then $PARK; fi; }"`), and no `sleep 20 &` fixture is left in the file. In the `--jobs 2` test parallel relays the TERM to its jobs' groups (Claim 10b), and its assertion is still the loose `recorded "*" of 4 tests`. It passed in every slowed round.

**Evidence:** `test/scripts/run-tests.bats:113`, `:295`, `:324`, `:428`, `:531`, `:565`, `:614`, `:677`, `:724`; fc1/after.log

---

## Claims Requiring Attention

### Incorrect
None.

### Stale
None.

### Mostly Accurate
- **Claim 6** (`docs/working/research-2026-12-22-killed-resume-test-race.md:31`): the forced-order script's "new fixture" is not the committed `PARK`; it writes the pid before the exec. The result holds with the real `PARK` (9 of 9 here).
- **Claim 9b** (`docs/working/research-2026-12-22-killed-resume-test-race.md:62`): "under load" is recorded for FP-175 only, not FP-009.
- **Claim 10a** (`docs/working/research-2026-12-22-killed-resume-test-race.md:71`): "Four lines, one place" does not match the diff: one definition line, used by two fixtures.
- **Claim 11** (`docs/working/research-2026-12-22-killed-resume-test-race.md:88`): the list omits `docs/working/research-2026-12-22-hook-and-egress-text-fixes.md:61` and the brief.

### Unverifiable
- **Claim 5b** (`docs/working/research-2026-12-22-killed-resume-test-race.md:27-31`): the unslowed counts and the load range have no saved output; captured logs or a re-run with 8 busy processes would be needed.

## Legibility targets

- **for-author:** Claims 6, 9b, 10a, 11
- **for-orchestrator-synthesis:** Claims 1, 2, 3, 4, 5a, 5b, 7, 8, 9a, 10b, 12, 13, 14, 15, 16, 17

## Goal-Alignment Note

- **Success criterion (verbatim):** "a fact-check report on every checkable claim in the diff, returned as your final message."
- **Answered:** All five groups of claims in the shared context. The central claims (no EXIT trap after `exec`, no result for a killed test, the report's new sentence) hold when run. All four corrections are wording in the research doc; none touches code, tests or the report text.
- **Out of scope:** Code quality and design. I did not re-run the full suites or `hermeticity-lint`; the author's `gate.txt` tail shows only `ok` lines. The hallucination log needs no entry. The checkout is unchanged, and no probe of mine is still running.
- **Escalate:** Nothing blocking. The brief's status line is still "open", and the brief asks for "done" in the change that merges this work.
