Commit: 27a59ed6

# Code Fact-Check Report

**Repository:** claude-workflows
**Scope:** git diff main...HEAD and the four commit messages, pass 2 (the final confirming pass)
**Checked:** 2026-12-22
**Total claims checked:** 26
**Summary:** 15 verified, 3 unverifiable, 7 mostly accurate, 0 stale, 1 incorrect
**Commit:** 27a59ed6
**Replication:** k=3

Merged from three replicates, the most severe verdict winning. `R`, `R1` and `R2` in the text are the replicates' scratch directories, which are not kept. Each replicate's own claim numbers are used inside its text.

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

**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Verified
**Replicate annotations:** r2: "Covers the trap's write order, and fd 3 and process groups in serial and `--jobs 2` runs; does not establish other bats versions." · r3: "Covers write order, fd 3's target and the trap running on TERM in a serial run; does not establish that a group TERM directly reaches `--jobs` jobs, which sit in other process groups (Claim 12)."
(Text from r1, claim 1.)

---

## Claim 2: "bats 1.8.2 runs each test in its own bash (`bats-exec-test`) with an EXIT trap, `bats_exit_trap`."

**Location:** `docs/working/research-2026-12-22-killed-resume-test-race.md:10`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers which trap is installed while a test body runs; does not affect the race mechanism, which holds (1b).
**Legibility-target:** for-author

During the test body the installed trap is `bats_teardown_trap`, at `/usr/libexec/bats-core/bats-exec-test:314`:
`trap "bats_teardown_trap as-exit-trap $BATS_killer_pid" EXIT`
It runs `teardown`, then calls the named function at `:108`: `bats_exit_trap "$killer_pid"`. `bats_exit_trap` becomes the EXIT trap itself only after the body completes (`:321`). The doc's own H2 evidence ("the teardown ran") depends on this. Precise version: "an EXIT trap, `bats_teardown_trap`, which runs the teardown and then `bats_exit_trap`".

**Evidence:** `/usr/libexec/bats-core/bats-exec-test:86-109`, `:114-203`, `:290-323`

**Replicate verdicts:** r1=— · r2=— · r3=Mostly accurate · single-replicate detection
**Replicate annotations:** none
(Text from r3, claim 1a.)

---

## Claim 3: "Reproduction: `slowfile.sh` below (the real bats file, with each nested run's output reader at idle priority beside two busy loops on one CPU)"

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

**Replicate verdicts:** r1=Mostly accurate · r2=— · r3=— · single-replicate detection
**Replicate annotations:** none
(Text from r1, claim 2.)

---

## Claim 4: "H1 ... result: refuted · learned: `h2` is recorded as **passed**, 5 of 5, since a bare `wait` returns 0, and `h3` then runs"

**Location:** `docs/working/research-2026-12-22-killed-resume-test-race.md:16`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the old fixture body with a TERM to the sleep alone; does not establish outcomes for tests that use `wait $!` or a foreground child.
**Legibility-target:** for-orchestrator-synthesis

My re-run gave `old leaf-first:       5 h2=passed h3=failed` (`R1/leaf-old.txt`).

**Evidence:** `R1/leaf-old.txt`

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers the old fixture with its sleep killed first in a serial run; does not establish other test bodies." · r3: "Covers TERM to the old fixture's sleep alone, then the group 0.3 s later; does not cover tests that run a foreground command."
(Text from r1, claim 3.)

---

## Claim 5: "H2 ... (a) the teardown ran and the write got SIGPIPE; (b) reader first: no result, 5 of 5; test first: failed, 5 of 5"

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

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers the serial mechanism, sub-results (a) and (b), and the signature in (c); does not establish the exact "2 of 15" in (c), or `--jobs` runs (see 17b)." · r3: "Covers the mechanism, both forced orders (5 of 5 each) and the slowed-reader signature; does not establish the exact "2 of 15" figure or that the original health-check failure was this race."
(Text from r1, claim 4.)

---

## Claim 6: "(c) `h2` failed and `h3` without a result in 2 of 15 ... On the real file the same load gave the report's exact text"; "Before, slowed reader 42 / 26; After 60 / 0"; the three plain-load rows; "Machine load average was 22 to 35 throughout"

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

**Replicate verdicts:** r1=Unverifiable · r2=Unverifiable · r3=Unverifiable
**Replicate annotations:** r2: "Covers the direction of the slowed-reader result, which reproduced; does not establish the exact historical numbers, the plain-load rows (not re-run) or the load range." · r3: "Covers the direction (failures before, none after), which reproduced; does not establish the historical numbers or that every one of the 26 failures was the race."
(Text from r1, claim 5.)

---

## Claim 7: "It ran the six tests matching `killed|removed since the run|results are gone`. All six kill a run."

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

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers the match count and that each match kills a run; does not cover the seventh test that kills one, "a run while another holds the lock" (`:323`), which the pattern leaves out." · r3: "Covers the match count and that each match kills a run; does not say these are all the killing tests. A seventh, "a run while another holds the lock..." (`:323`), also TERMs a run (`:334`) but asserts nothing about results."
(Text from r1, claim 6.)

---

## Claim 8: "The forced orders with the committed `PARK` line, `h2` recorded: none in 15 (slowed reader), 5 (plain), 5 (reader first) and 5 (the sleep killed first)"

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

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers `h2` having no result in all four orders, serial; does not establish that later tests stay unrun when only the sleep is killed (`h3` ran there)." · r3: "Covers `h2` in serial runs; does not say nothing else is recorded. When the sleep dies first, bats goes on and `h3` is recorded as failed."
(Text from r1, claim 7.)

---

## Claim 9: "Yes, a test that was only killed can be recorded as failed. Shown with the documented `kill -TERM -- -<pgid>`, no `timeout`, and the reader held (SIGSTOP) ... `--resume` ran only `h3`, and `--failed` then ran `h2` again and it passed." / "the false result is a failure, never a pass, and `--failed` clears it"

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

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers this forced serial scenario; does not establish how often a user meets it." · r3: "Covers a serial run with the reader artificially held; does not establish how often a user sees it."
(Text from r1, claim 8.)

---

## Claim 10: "one sentence in the report's "Next:" text for a stopped run, and two header lines. `scripts/run-tests.sh` is unchanged." / "already accepted "1 or 2 of 3" ... With the new fixture it asserts 1 again."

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

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers a TERM to the group and the diff's extent; does not prove "never a pass" for every interleaving or test body, and does not cover killing only a test's child (Claim 2 shows that can record a pass)." · r2: "Covers the old and new assertion; does not establish the assertion's earlier history ("again")." · r3: "Covers a test stopped by a TERM to the run's group; does not cover killing only a test's child process, which with a bare `wait` records a false pass (Claim 2)." · r3: "Covers the assertion's history and current text only."
(Text from r1, claim 9.)

---

## Claim 11: "Failure-pattern grep: FP-009, FP-174, FP-175" with the pattern `flake|race-condition|run-tests|under-load|sigpipe`, and the descriptions of the three entries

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

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers the hits and the summaries at `:62-63` against the entries' text; does not establish that the pattern finds every related entry." · r3: "Covers the hit list, the descriptions and the draft entry's vocabulary; does not judge whether an entry is earned."
(Text from r1, claim 10.)

---

## Claim 12: "GNU parallel puts jobs in their own groups, which a group KILL misses"

**Location:** `docs/working/research-2026-12-22-killed-resume-test-race.md:72`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the installed GNU parallel under `--jobs 2`; does not cover other versions.
**Legibility-target:** for-orchestrator-synthesis

`R1/jobs-kill.txt`: `run pgid=834455 sleep pgid= 836121`, then `after group KILL, sleep alive: yes`, in 2 of 2 runs.

**Evidence:** `R1/jobs-kill.txt`

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers GNU parallel 20221122 as installed here, one KILL run; does not establish other versions." · r3: "Covers separate process groups and the single `PARK` definition; a group KILL itself was not run, and the table's preferences are design rationale."
(Text from r1, claim 11.)

---

## Claim 13: "The old test name ... is still quoted in `docs/reviews/` (four `code-fact-check-report-q092b-*` reports and one `q092a` one) and in ... All are records, left as they are."

**Location:** `docs/working/research-2026-12-22-killed-resume-test-race.md:88`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers an exact-string `git grep` at HEAD; does not cover paraphrases of the old name.

Every listed file exists and quotes the name. One `docs/reviews/` file is missing from the list: this branch's own `docs/reviews/code-fact-check-report-2026-12-22-killed-resume-test-race.md`, added in e8f54cb9 (paraphrased — no quote available because its content is excluded by my brief; only its name was seen in grep output). It is also a record, so nothing else changes. **Precise version:** add it, or say "outside this branch's own files".

**Evidence:** `docs/working/research-2026-12-22-killed-resume-test-race.md:88`; `git grep -lF` output

**Replicate verdicts:** r1=Verified · r2=Mostly accurate · r3=Verified
**Replicate annotations:** r1: "Covers exact-string matches outside this doc and this branch's own review reports; does not cover paraphrases of the old name." · r3: "Covers tracked files at HEAD."
(Text from r2, claim 13.)

---

## Claim 14: "A test killed with the run can count as failed: on a TERM bats' exit trap records it unless the process reading bats' output died first."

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

**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Verified
**Replicate annotations:** r2: "Covers serial and `--jobs 2` runs on this machine; does not establish why a `--jobs` run sometimes leaves no result." · r3: "Covers tests whose process is still bats' own bash; does not cover a test that has exec'd away, which leaves no result."
(Text from r1, claim 13.)

---

## Claim 15: "A test killed with the run can be listed as failed; --failed re-runs it once the run is complete."

**Location:** `scripts/test-run-report.sh:142`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers stop, `--resume`, then `--failed`; does not cover a log that no resume can complete (failed `setup_file`, lost earlier result), where `--failed` keeps refusing.
**Legibility-target:** for-orchestrator-synthesis

`run-tests.sh` refuses `--failed` on an incomplete log: `if [[ "$verdict" == partial ]]; then` ... `it did not complete` ... `exit 1`. Once complete, it re-runs the files with a failed line. (excerpt from the script's main body; read to the end) `R1/user.txt` shows the full sequence ending in `ok 1 h2`.

**Evidence:** `scripts/run-tests.sh` (`--failed` checks), `scripts/lib/run-log.sh` (`run_log_verdict`), `R1/user.txt`

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers the text and the `--failed` gate; does not cover runs that can never complete (a failing setup_file), where `--failed` keeps refusing." · r3: "Covers kill, then `--resume`, then `--failed`; does not cover a run that can never complete (a failed `setup_file`), where `--failed` keeps refusing."
(Text from r1, claim 14.)

---

## Claim 16: "Bash deny rules in the settings files no longer change the hook's decision (Q-092)"

**Location:** `test/auto-approve-allowed-commands.bats:190`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers well-formed Bash deny strings; does not cover a malformed `permissions.deny` (not an array, or holding a NUL), which the hook rejects, or `Edit` deny rules, which do change the decision.
**Legibility-target:** for-orchestrator-synthesis

The settings reader emits a deny record only for Edit rules: `test("^Edit(\\(|$)"))) | "E")` (`hooks/auto-approve-allowed-commands.sh:294`). The header at `:69-71` says the Bash deny reading "is gone". The test puts `Bash(*.credentials.json*)`, `Bash` and `Bash(ls:*)` in deny and still expects approval. It passes (`R1/suite.txt`, 89 of 89).

**Evidence:** `hooks/auto-approve-allowed-commands.sh:69-71`, `hooks/auto-approve-allowed-commands.sh:287-294`, `test/auto-approve-allowed-commands.bats:190-202`, `R1/suite.txt`

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers well-formed Bash deny rules; a malformed `deny` value still makes the hook approve nothing, and an `Edit` deny rule does change the decision." · r3: "Covers well-formed Bash deny rules; a malformed deny value (not an array, or a NUL in a string) still makes the hook approve nothing, and an `Edit` deny does change decisions."
(Text from r1, claim 15.)

---

## Claim 17: "The test's process execs into the sleep, so a TERM to the run always leaves the test without a result."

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

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers a TERM sent once `$T/sleep.pid` exists, serial and `--jobs 2`; does not establish that no later test runs if only the sleep is killed." · r3: "Covers a TERM sent after the pid file exists, serial and `--jobs 2`; does not cover a TERM before the first exec (the comment limits itself to "once the file exists") or a slow start that exceeds `wait_for`'s 10 s."
(Text from r1, claim 16.)

---

## Claim 18: "it would run bats' EXIT trap on the TERM, which records the test as failed whenever the process reading bats' output outlives the trap's write to it"

**Location:** `test/scripts/run-tests.bats:102-105`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the old fixture body in serial and `--jobs 2` runs; does not establish the `--jobs` cause.

Right for serial runs (Claim 3). `sleeper_fixture` is also used in the `--jobs 2` test (`:426-428`), where the write goes to a file and the result still varied (Claim 14). **Precise version:** "in a serial run, ...". The reason for the `exec` is unaffected.

**Evidence:** `R/orders.log`, `R/partrace.log`, `test/scripts/run-tests.bats:426-428`

**Replicate verdicts:** r1=Verified · r2=Mostly accurate · r3=Verified
**Replicate annotations:** r1: "Covers the stated sufficient condition; does not establish that the reader's death prevents the record under `--jobs`, where fd 3 is a file and no such race applies (Claim 13)." · r3: "Covers a TERM sent after the pid file exists, serial and `--jobs 2`; does not cover a TERM before the first exec (the comment limits itself to "once the file exists") or a slow start that exceeds `wait_for`'s 10 s."
(Text from r2, claim 17b.)

---

## Claim 19: "The pid is written after the first exec, when that trap is already gone, so once the file exists a TERM is safe." (also research doc `:56`)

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

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers the ordering argument; the losing order was not run." · r2: "Covers the ordering and that the pid is the sleep's; "safe" means no result is recorded, not that the file already has content the moment it exists." · r3: "Covers the ordering in `PARK`; the window itself was not forced."
(Text from r1, claim 18.)

---

## Claim 20: "a fast suite whose second test parks (see PARK) while $T/hang exists and passes otherwise, and whose third fails" / "a fast suite whose second test parks and whose third fails" (every killed fixture uses `PARK`)

**Location:** `test/scripts/run-tests.bats:109-116`, `test/scripts/run-tests.bats:524-531`
**Type:** Behavioral / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both fixtures and all their callers in the file; does not establish that the killing tests are free of other load-dependent timeouts.
**Legibility-target:** for-orchestrator-synthesis

`"@test \"s2\" { $PARK; }"` (`:114`) and `"... then $PARK; fi; }"` (`:529`) are the only places a fixture parks. All the `runner_bg` callers use one of the two fixtures. The `--jobs` kill test asserts `recorded "*" of 4 tests` (`:439`), so it did not depend on the parked test's result. The suite passes (`R1/suite.txt`).

**Evidence:** `test/scripts/run-tests.bats:114`, `test/scripts/run-tests.bats:439`, `test/scripts/run-tests.bats:529`, `R1/suite.txt`

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers all seven tests that kill a run; does not establish immunity to the 10 s `wait_for` and `wait_unlocked` limits under extreme load." · r3: "Covers both fixtures and that every killed run in the file uses one of them."
(Text from r1, claim 19.)

---

## Claim 21: "fix(tests): a test killed with its run never records a result"

**Location:** commit fd988c1c, subject
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** True of this file's fixtures; false of tests in general, as the same commit's body says.
**Legibility-target:** for-author

For the fixtures it holds (Claim 16). For an ordinary test it does not: `R1/user.txt` shows `h2 recorded failed at try 1`, and the commit body says "a test killed with a run can be listed as failed". Precise version: "a parked fixture test killed with its run never records a result".

**Evidence:** `R1/user.txt`, commit fd988c1c

**Replicate verdicts:** r1=Mostly accurate · r2=— · r3=Verified
**Replicate annotations:** r3: "Covers the fixtures; the subject line "a test killed with its run never records a result" is true of the fixture tests only, since a user's killed test still can be recorded (Claim 7)."
(Text from r1, claim 20.)

---

## Claim 22: "On a TERM that trap records the test as failed unless the process reading bats' output is already dead ... The parked test now execs into its sleep, so no trap is left. ... the runner is unchanged"

**Location:** commit fd988c1c, body
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers serial runs, the mode of the reported failure; does not hold as a condition under `--jobs` (Claim 13).
**Legibility-target:** for-orchestrator-synthesis

The evidence is that of Claims 4, 9 and 16: `old test-first:       5 h2=failed h3=failed`, `old reader-first:       5 h2= h3=`, and no `run-tests.sh` row in the numstat.

**Evidence:** `R1/test-old.txt`, `R1/reader-old.txt`, `R1/group-new.txt`

**Replicate verdicts:** r1=Verified · r2=— · r3=Verified
**Replicate annotations:** r3: "Covers the fixtures; the subject line "a test killed with its run never records a result" is true of the fixture tests only, since a user's killed test still can be recorded (Claim 7)."
(Text from r1, claim 21.)

---

## Claim 23: "Repeats with the output reader slowed: 26 of 42 failed before, 0 of 60 after."

**Location:** commit fd988c1c, body
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers agreement with the research doc and the direction of the effect; does not establish the exact counts.
**Legibility-target:** for-orchestrator-synthesis

The numbers match the doc's table (`:25-26`) and are multiples of the six tests. No log was kept. My single pass each way gave 2 of 6 failed before (one consistent with the race, one a start-up timeout) and 0 of 6 after.

**Evidence:** `R1/slow-before.txt`, `R1/slow-after.txt`, `docs/working/research-2026-12-22-killed-resume-test-race.md:25-26`

**Replicate verdicts:** r1=Unverifiable · r2=Unverifiable · r3=Unverifiable
**Replicate annotations:** r2: "Covers the direction of the slowed-reader result, which reproduced; does not establish the exact historical numbers, the plain-load rows (not re-run) or the load range." · r3: "Covers the direction, which reproduced (2 of 6 failed before, 0 of 12 after); does not establish the stated numbers."
(Text from r1, claim 22.)

---

## Claim 24: "Size: 24 changed code lines against main."

**Location:** commit e8f54cb9, body
**Type:** Reference
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the line count for `scripts/` and `test/`; does not imply any code problem.
**Legibility-target:** for-author

`git diff --numstat main...HEAD -- scripts test` gives `3 1`, `1 1` and `17 11`: 21 added and 13 removed. The code has not changed since fd988c1c. Commit 27a59ed6 already corrects this, so no action is needed unless history is being rewritten. It is a miscount, not a fabricated symbol, so it does not qualify for the hallucination log.

**Evidence:** commit e8f54cb9, commit 27a59ed6

**Replicate verdicts:** r1=Incorrect · r2=Incorrect · r3=Incorrect
**Replicate annotations:** r2: "Covers the non-docs diff against main; does not affect any file at HEAD." · r3: "Covers the count only; the size is far under the 400-line cap either way."
(Text from r1, claim 23.)

---

## Claim 25: "Review pass 1 (k=1 fact-check, security, performance) found no red; the four ambers are wording in the research doc."

**Location:** commit e8f54cb9, body
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers that the commit adds four review files and edits the research doc; does not establish what the reports found.
**Legibility-target:** for-orchestrator-synthesis

The commit adds a fact-check report, a rubric, a performance review and a security review, and changes four lines of the research doc (`8 +-`). Checking the red and amber counts needs the rubric, which my brief told me not to read.

**Evidence:** commit e8f54cb9 (`git show --stat`)

**Replicate verdicts:** r1=Unverifiable · r2=Unverifiable · r3=Unverifiable
**Replicate annotations:** r2: "Covers only that the commit edits four lines of the research doc; does not establish the reviews' verdicts." · r3: "Not assessed; the only sources are the first-pass reports I was told not to read."
(Text from r1, claim 24.)

---

## Claim 26: "The forced-order counts were re-run with the committed fixture line and came out the same." / "the code change is 21 lines added and 13 removed, not 24."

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

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers the three code and test files; excludes docs." · r3: "Covers the number of edited statements and the re-run result." · r3: "Covers the count; "From the fix-drift check" is process history and was not checked."
(Text from r1, claim 25.)

---

## Escalations

- r1, r3 (r2 as a scope note), to the orchestrator, `test/scripts/run-tests.bats:94`: a pre-change run failed on `wait_for "$T/sleep.pid"`, read as a start-up timeout that could still happen. Answered in the rubric, row C2.
- r1, r2, to the orchestrator, `scripts/test-run-report.sh:17`: the header's condition holds for serial runs only. Rubric row A5.

## Verdict stability

26 clusters: 21 with every reporting replicate in agreement, 5 with a disagreement (81% agreement).

- Claim 1: r1=Mostly accurate · r2=Mostly accurate · r3=Verified
- Claim 13: r1=Verified · r2=Mostly accurate · r3=Verified
- Claim 14: r1=Mostly accurate · r2=Mostly accurate · r3=Verified
- Claim 18: r1=Verified · r2=Mostly accurate · r3=Verified
- Claim 21: r1=Mostly accurate · r2=— · r3=Verified

## Submitted Claims

## Claim 27: "A parked fixture test whose sleep expires makes its bats run exit non-zero."

**Submitted by:** security-reviewer
**Location:** `test/scripts/run-tests.bats:107`
**Type:** Behavioral / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a parked test that expires with no kill, under direct `bats`, `scripts/run-tests.sh` and `scripts/run-tests.sh --jobs 2` (whole files in parallel), with bats 1.8.2 and output to a file. Does not establish that the expired test itself is reported: it gets no `ok`/`not ok` line and no run-log line. It also does not establish what the outer tests in `run-tests.bats` do on an expiry, the terminal (pretty) formatter, bats' within-file parallelism, or other bats versions.

**Mechanism.** The parked test replaces its own process, so it ends as a `sleep` that exits 0:

```bash
# test/scripts/run-tests.bats:107
PARK='exec bash -c '\''echo $$ > "$1"; exec sleep 20'\'' _ "$BATS_TEST_DIRNAME/../sleep.pid"'
```

`bats-exec-file` treats that exit 0 as success and goes on to the next test:

```bash
# /usr/libexec/bats-core/bats-exec-file:218-219
    if "$BATS_LIBEXEC/bats-exec-test" "$@" "$try_number"; then
      should_try_again=0
```
(excerpt ends :219; enclosing `bats_run_test_with_retries()` continues to :232 — read)

The non-zero exit comes only from the test-count check, because no result line was printed:

```bash
# /usr/lib/bats-core/validator.bash:29-32
    if [[ "${actual_number_of_tests}" != "${expected_number_of_tests}" ]]; then
      printf '# bats warning: Executed %s instead of expected %s tests\n' "$actual_number_of_tests" "$expected_number_of_tests"
      return 1
    fi
```
(excerpt ends :32; enclosing `bats_test_count_validator()` continues to :37 — read)

That status reaches the caller in two steps:
- bats sets `set -o pipefail execfail` (`/usr/libexec/bats-core/bats:456`) before the pipeline that contains the validator (`:464-466`).
- The runner ends in `exec bats "${bats_args[@]}" "${files[@]}"` (`scripts/run-tests.sh:538`), so bats' status is the runner's status.

**Confound removed.** The committed fixture's third test is `@test "s3" { false; }` (`test/scripts/run-tests.bats:115`), which alone makes a run exit 1. An exit 1 from the unmodified fixture therefore proves nothing about the expiry. I repeated each run with a passing third test and with no third test.

**Results.** The sleep was shortened to 1 s except where noted. Each cell gives the exit code, then the "Executed N instead of expected M" counts.

| Third test | direct `bats` | runner | runner `--jobs 2`, parked file first | runner `--jobs 2`, parked file last |
|---|---|---|---|---|
| passes | 1 (2 of 3) | 1 (2 of 3) | 1 (3 of 4) | 1 (3 of 4) |
| none (parked test is last) | 1 (1 of 2) | 1 (1 of 2) | 1 (2 of 3) | 1 (2 of 3) |
| `false`, as committed | 1 (2 of 3) | 1 (2 of 3) | 1 (3 of 4) | 1 (3 of 4) |

- **Real 20 s sleep:** runner, passing third test: exit 1 (2 of 3).
- **Controls:** with the parked test's body replaced by `true`, the runner and `--jobs 2` both exit 0. The non-zero exit is therefore due to the expiry.
- **`--jobs 2`:** two files were passed and the runner printed no "running serially" warning, so GNU parallel was used.
- **Run log:** in every expiry run through the runner, the log has no line for `s2`.

**Provenance.**
- Command: `timeout 110 bash /tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-killed-resume-test-race/sub/expiry.sh /workspace/.worktrees/wt-2026-12-22-killed-resume-test-race`
- Working directory: started in the checkout. The nested runs used a temporary copied layout, `sub/exp.YPNpSn`, removed at exit.
- Exit code: 0 for the script. Each nested run's exit code, command and start time is in the log.
- Time: 2026-12-23T04:15:15Z to 04:15:56Z.

**Evidence:** `test/scripts/run-tests.bats:107`, `test/scripts/run-tests.bats:111-116`, `scripts/run-tests.sh:499-538`, `/usr/libexec/bats-core/bats:456-467`, `/usr/libexec/bats-core/bats-exec-file:214-232`, `/usr/libexec/bats-core/bats-exec-suite:415-434`, `/usr/lib/bats-core/validator.bash:3-37`; captured output: `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-killed-resume-test-race/sub/expiry.log`
