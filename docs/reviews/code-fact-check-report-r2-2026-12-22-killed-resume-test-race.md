Commit: 27a59ed6

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-22-killed-resume-test-race
**Scope:** `git diff main...HEAD` (research doc, `scripts/test-run-report.sh`, two bats files) and the four commit messages. `docs/reviews/` reports excluded as briefed.
**Checked:** 2026-12-22 (runs 2026-12-23T04:00Z to 04:08Z)
**Total claims checked:** 23 (22 numbers, 17 split)
**Summary:** 16 verified, 4 mostly accurate, 0 stale, 1 incorrect, 2 unverifiable

**Main finding:** the fix does what it says, in serial and `--jobs` runs. The explanation of the race ("unless the process reading bats' output died first") holds only for serial runs. Under `--jobs`, a test's fd 3 is GNU parallel's temp file, so there is no reader. The old fixture was still recorded as failed in some runs and not in others (Claims 1, 14, 17b). The one Incorrect is a commit-message line count that HEAD's own message already corrects.

**Execution provenance.** All logs are in R = `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-killed-resume-test-race/r2`. WT is the checkout. The cwd is R unless stated. The author's scripts were copied into R unchanged. "Before" code is `git archive main`, in `R/base`.

| Log | Command | Exit | Start (UTC) |
|---|---|---|---|
| orders.log | `bash order.sh WT exec {group,reader-first,leaf-first} 5`; `bash order.sh WT old {leaf-first,test-first,reader-first} 5` | 0 (last command's) | 04:00:03 |
| slow.log | `bash slow.sh WT exec 8`; `bash slow.sh WT old 12` | 0, 0 | 04:00:28 |
| slowfile.log | `bash slowfile.sh <WT or R/base>/test/scripts/run-tests.bats 'killed\|removed since the run\|results are gone' 45` | 0, 0 | 04:00:59 |
| user.log | `bash user.sh WT` | 0 | 04:03:29 |
| tree2.log | `bash R/tree.sh WT`, 3 times | 0 each | 04:07:10 |
| par.log | `bash par.sh WT` (my probe: `--jobs 2` run with the committed PARK, group TERM, 3 times) | 0 | 04:03:38 |
| parold.log | `bash parold.sh WT` (same, old fixture body, 3 times) | 0 | 04:07:13 |
| partrace.log | `bash R/partrace.sh WT` (same, plus fd 3 target, teardown and SIGPIPE trace, 6 times) | 0 | 04:07:40 |
| parkill.log | `bash parkill.sh WT` (`--jobs 2`, group KILL, once) | 0 | 04:07:23 |
| auto.log | cwd WT: `bats -f 'Bash deny rules\|Edit' test/auto-approve-allowed-commands.bats`; `scripts/hermeticity-lint --root .` | bats 0; lint exit not captured, it printed "no unstubbed network spawns" | 04:03:45 |
| suite.log | `bats WT/test/scripts/run-tests.bats` (41 ok, 0 not ok) | 0 | 04:05:16 |

An earlier `tree.log` run used a relative path, so its trace file was never written. Ignore it; tree2.log replaces it.

---

## Claim 1: "a TERM to `timeout` goes to the run's whole process group. ... The trap prints the `not ok` line to fd 3, the pipe to the process that reads bats' output, and only after that appends `failed ...` to the run log."

**Location:** `docs/working/research-2026-12-22-killed-resume-test-race.md:10`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the trap's write order, and fd 3 and process groups in serial and `--jobs 2` runs; does not establish other bats versions.

- **Order is right.** `/usr/libexec/bats-core/bats-exec-test:159` is `printf 'not ok %d %s%s\n' ... >&3`. Line 186 is `printf "%s %s\t%s\n" "$state" ... >>"$BATS_RUNLOG_FILE"` (excerpts from `bats_exit_trap`, whole function read).
- **Serial runs match.** tree.log shows the test's fd 3 as `pipe:[27459005]`.
- **`--jobs` runs differ on both points.** partrace.log shows `fd3: /tmp/parkNIgb.par (deleted)`, a file. The parked test is also outside timeout's group: `timeout pgid 461318; sleep pgid  463298` (par.log).
- **Precise version:** add "in a serial run". Under `--jobs`, GNU parallel gives each job its own group and an output file.

**Evidence:** `/usr/libexec/bats-core/bats-exec-test:114-202`, `R/tree.log`, `R/partrace.log`, `R/par.log`

---

## Claim 2: "H1 ... result: refuted · learned: `h2` is recorded as **passed**, 5 of 5, since a bare `wait` returns 0, and `h3` then runs."

**Location:** `docs/working/research-2026-12-22-killed-resume-test-race.md:16`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the old fixture with its sleep killed first in a serial run; does not establish other test bodies.

orders.log: `old leaf-first:       5 h2=passed h3=failed`. The hypothesis matches the brief's "If its `sleep` dies before the bats process above it does, `h2` returns non-zero" (`docs/working/briefs/2026-12-22-killed-resume-test-race.md`, Motive).

**Evidence:** `R/orders.log`

---

## Claim 3: "H2: `h2`'s own bash takes the TERM and its EXIT trap runs. If the output reader is already dead, the trap's write to fd 3 ends it by SIGPIPE before it reaches the log; if the reader is still alive, `h2` is recorded as failed"

**Location:** `docs/working/research-2026-12-22-killed-resume-test-race.md:17`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the serial mechanism, sub-results (a) and (b), and the signature in (c); does not establish the exact "2 of 15" in (c), or `--jobs` runs (see 17b).

- (a) tree2.log, 3 of 3: `teardown 1797998831.392179254` then `PIPE`, with no log line.
- (b) orders.log: `old reader-first:       5 h2= h3=` and `old test-first:       5 h2=failed h3=failed`.
- (c) slow.log: `5 h2=failed h3=` of 12. The rate differs from 2 of 15, but the signature is the same.
- The quoted report text reproduced on the real file: `Recorded 4 of 5 tests: 2 passed, 2 failed, 1 without a result` (slowfile.log).

**Evidence:** `R/tree2.log`, `R/orders.log`, `R/slow.log`, `R/slowfile.log`

---

## Claim 4: "It ran the six tests matching `killed|removed since the run|results are gone`. All six kill a run."

**Location:** `docs/working/research-2026-12-22-killed-resume-test-race.md:21`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the match count and that each match kills a run; does not cover the seventh test that kills one, "a run while another holds the lock" (`:323`), which the pattern leaves out.

slowfile.log: `count: 6`. The tests are at `test/scripts/run-tests.bats:294, 426, 564, 613, 676, 723`. The first two run `kill -TERM "$pid"` themselves; the other four call `kill_hung_run`.

**Evidence:** `test/scripts/run-tests.bats:294-309`, `:426-442`, `:547-562`, `R/slowfile.log`

---

## Claim 5: counts "Before, slowed reader | 42 | 26", "After, slowed reader | 60 | 0", the three plain-load rows, and "load average was 22 to 35" (also commit fd988c1c: "26 of 42 failed before, 0 of 60 after")

**Location:** `docs/working/research-2026-12-22-killed-resume-test-race.md:25-31`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the direction of the slowed-reader result, which reproduced; does not establish the exact historical numbers, the plain-load rows (not re-run) or the load range.

The doc says why they cannot be checked: "These counts were read off the terminal; no log is kept in the repo" (`:31`). A smaller re-run with the same script agrees: before, `TOTAL ok=3 not_ok=3`; after, `TOTAL ok=12 not_ok=0` (load 55 to 57). To verify the figures you would need the original output.

**Evidence:** `R/slowfile.log`

---

## Claim 6: "The forced orders with the committed `PARK` line, `h2` recorded: none in 15 (slowed reader), 5 (plain), 5 (reader first) and 5 (the sleep killed first)."

**Location:** `docs/working/research-2026-12-22-killed-resume-test-race.md:31`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers `h2` having no result in all four orders, serial; does not establish that later tests stay unrun when only the sleep is killed (`h3` ran there).

The author's output, `park-orders.txt`, has the same counts, starting `exec group-slow-reader:      15 h2= h3=`. My re-run found no `h2` result in 5, 5, 5 and 8 (slowed). In both, the sleep-first order gives `h2= h3=failed`. The doc speaks only of `h2`, so it is right.

**Evidence:** `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-killed-resume-test-race/park-orders.txt`, `R/orders.log`, `R/slow.log`

---

## Claim 7: "Shown with the documented `kill -TERM -- -<pgid>`, no `timeout`, and the reader held (SIGSTOP) through the TERM: the report listed `h2` as failed, `--resume` ran only `h3`, and `--failed` then ran `h2` again and it passed."

**Location:** `docs/working/research-2026-12-22-killed-resume-test-race.md:35`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers this forced serial scenario; does not establish how often a user meets it.

user.log shows, in order: `test/hang.bats: h2` under Failed, then `ok 1 h3` from the resume, then `ok 1 h2` from `--failed`.

**Evidence:** `R/user.log`

---

## Claim 8: "the false result is a failure, never a pass, and `--failed` clears it. ... Fix: one sentence in the report's "Next:" text for a stopped run, and two header lines. `scripts/run-tests.sh` is unchanged."

**Location:** `docs/working/research-2026-12-22-killed-resume-test-race.md:37`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers a TERM to the group and the diff's extent; does not prove "never a pass" for every interleaving or test body, and does not cover killing only a test's child (Claim 2 shows that can record a pass).

- No group-TERM run here recorded a killed test as passed, in serial or `--jobs` runs.
- Numstat for the report is `3 1 scripts/test-run-report.sh`. `git diff --stat main...HEAD -- scripts/run-tests.sh` is empty.

**Evidence:** `R/orders.log`, `R/slow.log`, `R/partrace.log`, `R/user.log`, `scripts/test-run-report.sh:17-18`, `:142`

---

## Claim 9: ""--failed refuses the log of a run killed partway" already accepted "1 or 2 of 3" for this race. With the new fixture it asserts 1 again."

**Location:** `docs/working/research-2026-12-22-killed-resume-test-race.md:46`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the old and new assertion; does not establish the assertion's earlier history ("again").

The removed line was `recorded "[12]" of 3 tests`. The new one, `test/scripts/run-tests.bats:308`, is `recorded 1 of 3 tests: it did not complete`. It passes in suite.log.

**Evidence:** `test/scripts/run-tests.bats:294-309`, `R/suite.log`

---

## Claim 10: "Failure-pattern grep: FP-009, FP-174, FP-175" with "Pattern: `flake|race-condition|run-tests|under-load|sigpipe`" and the two descriptions

**Location:** `docs/working/research-2026-12-22-killed-resume-test-race.md:50`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the hits and the summaries at `:62-63` against the entries' text; does not establish that the pattern finds every related entry.

The pattern hits four lines: those three entries and the vocabulary line for `race-condition`. FP-175 reads `flake-under-load-echo-pipe-grep-q-sigpipe-141` and FP-009 reads `sigpipe-exit-141` with no load. That fits "for FP-175 under load". FP-174 reads `when-another-process-deletes-an-entry-mid-listing-gate-flakes-under-parallel-load`.

**Evidence:** `docs/failure-patterns.md:151`, `:316`, `:317`

---

## Claim 11: "The pid file must be written after the first `exec`. Written before it, a TERM could still reach the bash that holds the trap."

**Location:** `docs/working/research-2026-12-22-killed-resume-test-race.md:56`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the ordering argument; the losing order was not run.

The trap is set before the test body: `bats-exec-test:314` is `trap "bats_teardown_trap as-exit-trap $BATS_killer_pid" EXIT` (excerpt from `bats_perform_test`, whole function read). It stays until the first `exec` replaces that bash.

**Evidence:** `/usr/libexec/bats-core/bats-exec-test:293-323`, `test/scripts/run-tests.bats:107`

---

## Claim 12: "GNU parallel puts jobs in their own groups, which a group KILL misses"

**Location:** `docs/working/research-2026-12-22-killed-resume-test-race.md:72`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers GNU parallel 20221122 as installed here, one KILL run; does not establish other versions.

After `kill -KILL -- -<pgid>` the parked test survived and still held the lock: `sleep alive: yes`, `846067  845789  845789 sleep 20` (parkill.log).

**Evidence:** `R/parkill.log`, `R/par.log`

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

---

## Claim 14: "A test killed with the run can count as failed: on a TERM bats' exit trap records it unless the process reading bats' output died first." (also commit fd988c1c: "that trap records the test as failed unless the process reading bats' output is already dead")

**Location:** `scripts/test-run-report.sh:17-18`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers serial and `--jobs 2` runs on this machine; does not establish why a `--jobs` run sometimes leaves no result.

- "Can count as failed" is right in both modes.
- The "unless" is right for a serial run (Claim 3), which is the default.
- Under `--jobs` it is not the deciding condition. fd 3 is a file, the trap ran in 6 of 6 (`trace: td test_s2`) with no SIGPIPE, yet the old-form test was recorded as failed in 2 of 6 and left without a result in 4 (partrace.log). parold.log gave 1 of 3.
- I did not establish the `--jobs` cause. GNU parallel's own termination sequence is a candidate, not tested.
- **Precise version:** "in a serial run, unless the process reading bats' output died first; under --jobs it can go either way."

The user's next step is the same either way.

**Evidence:** `R/partrace.log`, `R/parold.log`, `R/user.log`, `/usr/libexec/bats-core/bats-exec-test:114-202`

---

## Claim 15: "A test killed with the run can be listed as failed; --failed re-runs it once the run is complete."

**Location:** `scripts/test-run-report.sh:142`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the text and the `--failed` gate; does not cover runs that can never complete (a failing setup_file), where `--failed` keeps refusing.

`scripts/run-tests.sh` refuses while the verdict is partial: `if [[ "$verdict" == partial ]]; then` followed by `echo "--failed: the last run ($last_log) recorded $recorded of ...` (excerpt; the enclosing block was read). `run_log_verdict` in `scripts/lib/run-log.sh` returns `complete` only when the counts match. In user.log, `--failed` re-ran `h2` after the resume. The new assertion passes in suite.log.

**Evidence:** `scripts/test-run-report.sh:141-142`, `scripts/run-tests.sh` (`--failed` block), `scripts/lib/run-log.sh` (`run_log_verdict`), `R/user.log`, `R/suite.log`

---

## Claim 16: "Bash deny rules in the settings files no longer change the hook's decision (Q-092)"

**Location:** `test/auto-approve-allowed-commands.bats:188`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers well-formed Bash deny rules; a malformed `deny` value still makes the hook approve nothing, and an `Edit` deny rule does change the decision.

The only deny rule the hook acts on is Edit: `(select(any((.deny // [])[]; type == "string" and test("^Edit(\\(|$)"))) | "E")` (`hooks/auto-approve-allowed-commands.sh:294`; excerpt from `SETTINGS_RULES_JQ`, which I read whole). The renamed test and the three Edit deny tests pass.

**Evidence:** `hooks/auto-approve-allowed-commands.sh:277-298`, `test/auto-approve-allowed-commands.bats:188-199`, `R/auto.log`

---

## Claim 17a: "The test's process execs into the sleep, so a TERM to the run always leaves the test without a result."

**Location:** `test/scripts/run-tests.bats:100-102`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers a TERM sent once `$T/sleep.pid` exists, serial and `--jobs 2`; does not establish that no later test runs if only the sleep is killed.

- Only bats' trap path writes the result line (`bats-exec-test:186`), and `exec` removes that bash.
- No result for the parked test in 23 serial kills (orders.log 15, slow.log 8), in 3 `--jobs` kills (par.log: `test_s1 test_g`, sleep gone, lock free within 165 ms), or in 12 slowed real-file tests.

**Evidence:** `test/scripts/run-tests.bats:107`, `/usr/libexec/bats-core/bats-exec-test:186`, `R/orders.log`, `R/slow.log`, `R/par.log`, `R/slowfile.log`

---

## Claim 17b: "it would run bats' EXIT trap on the TERM, which records the test as failed whenever the process reading bats' output outlives the trap's write to it"

**Location:** `test/scripts/run-tests.bats:102-105`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the old fixture body in serial and `--jobs 2` runs; does not establish the `--jobs` cause.

Right for serial runs (Claim 3). `sleeper_fixture` is also used in the `--jobs 2` test (`:426-428`), where the write goes to a file and the result still varied (Claim 14). **Precise version:** "in a serial run, ...". The reason for the `exec` is unaffected.

**Evidence:** `R/orders.log`, `R/partrace.log`, `test/scripts/run-tests.bats:426-428`

---

## Claim 18: "The pid is written after the first exec, when that trap is already gone, so once the file exists a TERM is safe."

**Location:** `test/scripts/run-tests.bats:105-106`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the ordering and that the pid is the sleep's; "safe" means no result is recorded, not that the file already has content the moment it exists.

`PARK='exec bash -c '\''echo $$ > "$1"; exec sleep 20'\'' _ ...` (`:107`). The write happens in the replacement bash, and the second `exec` keeps the pid. par.log confirms it: `comm sleep` for the recorded pid.

**Evidence:** `test/scripts/run-tests.bats:107`, `R/par.log`

---

## Claim 19: Both fixtures park with PARK ("a fast suite whose second test parks"; "parks (see PARK) while $T/hang exists and passes otherwise"), and no killed test depends on which process dies first

**Location:** `test/scripts/run-tests.bats:109-110`, `:524-525`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers all seven tests that kill a run; does not establish immunity to the 10 s `wait_for` and `wait_unlocked` limits under extreme load.

- `:114` is `"@test \"s2\" { $PARK; }"` and `:529` ends `then $PARK; fi; }"`. No other fixture in the file parks.
- The `--jobs 2` test accepts any count: `recorded "*" of 4 tests`. The lock test asserts no count.
- The whole file passes: 41 ok, 0 not ok.

**Evidence:** `test/scripts/run-tests.bats:111-117`, `:323-338`, `:426-442`, `:526-532`, `R/suite.log`

---

## Claim 20: "Notes: Size: 24 changed code lines against main."

**Location:** commit e8f54cb9, message body
**Type:** Configuration
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the non-docs diff against main; does not affect any file at HEAD.

Numstat is `3 1`, `1 1` and `17 11`: 21 added, 13 removed. No reading gives 24. HEAD's message already corrects it, so no action is needed.

**Evidence:** `git diff --numstat main...HEAD`

---

## Claim 21: "Corrects e8f54cb9's Size note: the code change is 21 lines added and 13 removed, not 24."

**Location:** commit 27a59ed6, message body
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the three code and test files; excludes docs.

3+1+17 = 21 added and 1+1+11 = 13 removed, from the numstat in Claim 20. The subject line ("name the brief's file") also matches its one-line diff.

**Evidence:** `git diff --numstat main...HEAD`, `git show 27a59ed6`

---

## Claim 22: "Review pass 1 (k=1 fact-check, security, performance) found no red; the four ambers are wording in the research doc."

**Location:** commit e8f54cb9, message body
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers only that the commit edits four lines of the research doc; does not establish the reviews' verdicts.

The commit's research-doc diff changes four lines (4 added, 4 removed), which fits "four statements". The rest needs the first-pass rubric, which my brief told me not to read. You can check it there.

**Evidence:** `git show e8f54cb9 -- docs/working`

---

## Claims Requiring Attention

### Incorrect
- **Claim 20** (commit e8f54cb9): "24 changed code lines" is 21 added and 13 removed. Already corrected in 27a59ed6; no action.

### Stale
- None.

### Mostly Accurate
- **Claim 1** (`docs/working/research-2026-12-22-killed-resume-test-race.md:10`): say the pipe and the whole-group TERM describe a serial run.
- **Claim 13** (`docs/working/research-2026-12-22-killed-resume-test-race.md:88`): the list omits this branch's own fact-check report.
- **Claim 14** (`scripts/test-run-report.sh:17-18`): limit "unless the process reading bats' output died first" to serial runs.
- **Claim 17b** (`test/scripts/run-tests.bats:102-105`): same qualifier.

### Unverifiable
- **Claim 5** (`docs/working/research-2026-12-22-killed-resume-test-race.md:25-31`): exact counts need the original terminal output. The direction reproduced.
- **Claim 22** (commit e8f54cb9): needs the first-pass rubric.

**Hallucination log:** I read the header and the entries in `docs/reviews/hallucination-patterns.md`; no claim here names a symbol, option or behaviour that does not exist, so there is nothing to append. Claim 20 is a miscount.

**Probe notes:**
- The checkout is unchanged (`git status` clean).
- The two `slowfile.sh` runs took about two and a half minutes together, and the full bats file had a 170 s limit, so both went past the one-minute guideline. Busy loops never exceeded 2.
- My group-KILL probe left one `bats-exec-file` process (pid 845789). I ended it by PID, and a later check found nothing from my directory running.

## Goal-Alignment Note

- **Success criterion:** "a fact-check report on every checkable claim in the diff and the commit messages, returned as your final message."
- **Answered:** all five items under "Claims that need checking", plus the commit messages. The fix's central claim holds in serial and `--jobs` runs. No finding affects the behaviour of the fix.
- **Out of scope:** code quality, the first-pass review files, and why a `--jobs` run sometimes leaves the old-form test without a result.
- **Escalate:** nothing blocking. The one author decision is whether to add "in a serial run" at Claims 1, 14 and 17b. Claim 14 matters most, because it is user-facing header text.
