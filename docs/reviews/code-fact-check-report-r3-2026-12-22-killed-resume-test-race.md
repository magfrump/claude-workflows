Commit: 27a59ed6

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-22-killed-resume-test-race (branch fix/killed-resume-test-race)
**Scope:** `git diff main...HEAD` (test, script and research-doc changes) plus the four commit messages. The first-pass reports under `docs/reviews/` were not read, as instructed.
**Checked:** 2026-12-22
**Total claims checked:** 25
**Summary:** 20 verified, 1 mostly accurate, 0 stale, 1 incorrect, 3 unverifiable

**Execution provenance.** All probes ran in `R` = `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-killed-resume-test-race/r3/p`, on copies of the author's scripts. `W` is the checkout. The captured outputs are kept there. No probe process was left running and the checkout is clean.

| Log | Command | Start (-08:00) | Exit |
|---|---|---|---|
| `R/orders.txt` | `timeout 60 bash order.sh W <form> <order> 5`, six combinations | 19:59:57 | 0 each |
| `R/user.txt` | `timeout 60 setsid -w bash user.sh W` | 20:00:26 | 0 |
| `R/tree.txt` | `timeout 40 setsid -w bash R/tree.sh W` | 20:00:52 | 1 (final `cat` of a log that rightly does not exist) |
| `R/jobs.txt` | `timeout 58 bash jobs.sh W exec 3`, then `old 3` (my script, `--jobs 2`) | right after `tree.txt` | runs 143, as expected from TERM |
| `R/slow-after.txt` | `timeout 110 bash R/slowfile.sh W/test/scripts/run-tests.bats "<filter>" 40` | 20:01:01 | 0 |
| `R/slow-before.txt` | same, on `/workspace/test/scripts/run-tests.bats` (identical to the merge base) | 20:02:36 | 0 |
| `R/deny.txt` | `timeout 110 bats -f deny test/auto-approve-allowed-commands.bats` (cwd W) | 20:03:39 | 0 |
| `R/slowgroup.txt` | `timeout 58 bash R/slow.sh W old 15`, then `exec 15` | 20:04:43 | 0, 0 |
| `R/oldgroup.txt` | `timeout 58 bash R/order.sh W old group 15` | 20:05:50 | 0 |

No claim matches an entry in `docs/reviews/hallucination-patterns.md`.

---

## Claim 1a: "bats 1.8.2 runs each test in its own bash (`bats-exec-test`) with an EXIT trap, `bats_exit_trap`."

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

---

## Claim 1b: "a TERM to `timeout` goes to the run's whole process group ... The trap prints the `not ok` line to fd 3, the pipe to the process that reads bats' output, and only after that appends `failed ...` to the run log. bash runs an EXIT trap when a TERM ends it."

**Location:** `docs/working/research-2026-12-22-killed-resume-test-race.md:10`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers write order, fd 3's target and the trap running on TERM in a serial run; does not establish that a group TERM directly reaches `--jobs` jobs, which sit in other process groups (Claim 12).
**Legibility-target:** for-orchestrator-synthesis

The order is `:159` `printf 'not ok %d %s%s\n' ... >&3`, then `:186` `printf "%s %s\t%s\n" "$state" "$BATS_TEST_FILENAME" "$BATS_TEST_NAME" >>"$BATS_RUNLOG_FILE"` (excerpts from `bats_exit_trap`; whole function `:114-203` read). In `tree.txt` the test's fd 3 is `pipe:[26854199]`, which is stdin of a bats process in the same group. The trace shows `teardown ...` then `PIPE` after the TERM.

**Evidence:** `/usr/libexec/bats-core/bats-exec-test:159`, `:186`, `test/scripts/run-tests.bats:80-86`, `R/tree.txt`

---

## Claim 2: "H1 ... result: refuted · learned: `h2` is recorded as **passed**, 5 of 5, since a bare `wait` returns 0, and `h3` then runs."

**Location:** `docs/working/research-2026-12-22-killed-resume-test-race.md:16`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers TERM to the old fixture's sleep alone, then the group 0.3 s later; does not cover tests that run a foreground command.
**Legibility-target:** for-orchestrator-synthesis

Re-run output: `old leaf-first:       5 h2=passed h3=failed`. `h3` is `{ false; }`, so its failure shows it ran.

**Evidence:** `R/orders.txt`, `/usr/libexec/bats-core/bats-exec-test:290-323`

---

## Claim 3: "H2: `h2`'s own bash takes the TERM and its EXIT trap runs. If the output reader is already dead, the trap's write to fd 3 ends it by SIGPIPE before it reaches the log; if the reader is still alive, `h2` is recorded as failed ... confirmed"

**Location:** `docs/working/research-2026-12-22-killed-resume-test-race.md:17`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the mechanism, both forced orders (5 of 5 each) and the slowed-reader signature; does not establish the exact "2 of 15" figure or that the original health-check failure was this race.
**Legibility-target:** for-orchestrator-synthesis

- Forced orders: `old reader-first:  5 h2= h3=` and `old test-first:  5 h2=failed h3=failed`.
- Slowed reader: `old group-slow-reader:  8 h2= h3=` and `7 h2=failed h3=`. This is the same signature at a higher rate than the doc's 2 of 15.
- The old form also failed 1 of 15 with a plain group TERM and no slowing (`oldgroup.txt`), at a high machine load.

**Evidence:** `R/orders.txt`, `R/slowgroup.txt`, `R/oldgroup.txt`, `R/tree.txt`

---

## Claim 4: Counts table ("Before, slowed reader | 42 | 26", "After, slowed reader | 60 | 0", and the three plain-load rows with 10, 11 and 9 results and 0 failures) and "Machine load average was 22 to 35 throughout"

**Location:** `docs/working/research-2026-12-22-killed-resume-test-race.md:25-31`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the direction (failures before, none after), which reproduced; does not establish the historical numbers or that every one of the 26 failures was the race.
**Legibility-target:** for-orchestrator-synthesis

The doc says so itself: "These counts were read off the terminal; no log is kept in the repo". Confirming the numbers would need the original output.

My 40 s re-runs at load 55 to 58 gave:
- After: `ok=12 not_ok=0`.
- Before: `ok=4 not_ok=2`. One failure fits the race (the `*"1..2"*` assertion in "--resume leaves out a file removed since the run"). The other was `` `wait_for "$T/sleep.pid"' failed ``, a 10 s start-up timeout and not the race. So "Failed" in a slowed run can mix two causes.

The totals are consistent with six tests per round (42 = 7×6, 60 = 10×6).

**Evidence:** `R/slow-before.txt`, `R/slow-after.txt`

---

## Claim 5: "It ran the six tests matching `killed|removed since the run|results are gone`. All six kill a run."

**Location:** `docs/working/research-2026-12-22-killed-resume-test-race.md:21`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the match count and that each match kills a run; does not say these are all the killing tests. A seventh, "a run while another holds the lock..." (`:323`), also TERMs a run (`:334`) but asserts nothing about results.
**Legibility-target:** for-orchestrator-synthesis

The pattern matches the `@test` lines at `:294`, `:426`, `:564`, `:613`, `:676` and `:723`. The first two run `kill -TERM "$pid"` directly (`:299`, `:432`). The other four call `kill_hung_run`, which does so at `:557`.

**Evidence:** `test/scripts/run-tests.bats:294-309`, `:426-441`, `:547-562`, `:564-642`, `:676-685`, `:723-745`

---

## Claim 6: "The forced orders with the committed `PARK` line, `h2` recorded: none in 15 (slowed reader), 5 (plain), 5 (reader first) and 5 (the sleep killed first)."

**Location:** `docs/working/research-2026-12-22-killed-resume-test-race.md:31`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `h2` in serial runs; does not say nothing else is recorded. When the sleep dies first, bats goes on and `h3` is recorded as failed.
**Legibility-target:** for-orchestrator-synthesis

My re-run: `exec group: 5 h2= h3=`, `exec leaf-first: 5 h2= h3=failed`, `exec reader-first: 5 h2= h3=`, `exec group-slow-reader: 15 h2= h3=`. This matches the author's `park-orders.txt`.

**Evidence:** `R/orders.txt`, `R/slowgroup.txt`

---

## Claim 7: "a test that was only killed can be recorded as failed. Shown with the documented `kill -TERM -- -<pgid>`, no `timeout`, and the reader held (SIGSTOP) ...: the report listed `h2` as failed, `--resume` ran only `h3`, and `--failed` then ran `h2` again and it passed."

**Location:** `docs/working/research-2026-12-22-killed-resume-test-race.md:35`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a serial run with the reader artificially held; does not establish how often a user sees it.
**Legibility-target:** for-orchestrator-synthesis

Output: `h2 recorded failed at try 1`, `Recorded 2 of 3 tests: 1 passed, 1 failed, 1 without a result`, `ok 1 h3` from `--resume`, `ok 1 h2` from `--failed`.

**Evidence:** `R/user.txt`

---

## Claim 8: "It is harmless: the false result is a failure, never a pass, and `--failed` clears it. ... the report listed the test as failed with no hint. ... `scripts/run-tests.sh` is unchanged."

**Location:** `docs/working/research-2026-12-22-killed-resume-test-race.md:37`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers a test stopped by a TERM to the run's group; does not cover killing only a test's child process, which with a bare `wait` records a false pass (Claim 2).
**Legibility-target:** for-orchestrator-synthesis

On a TERM, `BATS_TEST_COMPLETED` is still empty, so `bats_exit_trap` takes its failure branch: `if [[ -z "$BATS_TEST_COMPLETED" || -z "$BATS_TEARDOWN_COMPLETED" ...` (excerpt; whole function read). No false pass appeared in 33 old-form group TERMs (15 plain, 15 slowed, 3 with `--jobs 2`). Confidence is medium because "never" rests on this trace plus sampling. The base report has no matching sentence, and `git diff --stat main...HEAD -- scripts/run-tests.sh` is empty (paraphrased — no quote available because the claims are about absence of text).

**Evidence:** `/usr/libexec/bats-core/bats-exec-test:114-203`, `:302-322`, `R/slowgroup.txt`, `R/oldgroup.txt`, `R/jobs.txt`, `R/user.txt`

---

## Claim 9: "\"--failed refuses the log of a run killed partway\" already accepted \"1 or 2 of 3\" for this race. With the new fixture it asserts 1 again."

**Location:** `docs/working/research-2026-12-22-killed-resume-test-race.md:46`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the assertion's history and current text only.
**Legibility-target:** for-orchestrator-synthesis

Commit de61bc28 changed `recorded 1 of 3 tests` to `recorded "[12]" of 3 tests`. `test/scripts/run-tests.bats:308` now reads `recorded 1 of 3 tests: it did not complete`.

**Evidence:** `test/scripts/run-tests.bats:294-309`, commit de61bc28

---

## Claim 10: "The pid file must be written after the first `exec`. Written before it, a TERM could still reach the bash that holds the trap."

**Location:** `docs/working/research-2026-12-22-killed-resume-test-race.md:56`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the ordering in `PARK`; the window itself was not forced.
**Legibility-target:** for-orchestrator-synthesis

`PARK='exec bash -c '\''echo $$ > "$1"; exec sleep 20'\'' _ ...'` (`test/scripts/run-tests.bats:107`) writes the pid inside the replacement bash. The trap from `bats-exec-test:314` is shell state and does not survive that exec.

**Evidence:** `test/scripts/run-tests.bats:107`, `/usr/libexec/bats-core/bats-exec-test:314`

---

## Claim 11: Failure-pattern grep: "FP-009, FP-174, FP-175" for `flake|race-condition|run-tests|under-load|sigpipe`, with their descriptions

**Location:** `docs/working/research-2026-12-22-killed-resume-test-race.md:50-63`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the hit list, the descriptions and the draft entry's vocabulary; does not judge whether an entry is earned.
**Legibility-target:** for-orchestrator-synthesis

The pattern hits exactly those three entries, plus the vocabulary line for `race-condition` (`:39`):
- FP-009: `symptom:sigpipe-exit-141-no-output-jq-sort-head`, with no mention of load.
- FP-175: `...flake-under-load-echo-pipe-grep-q-sigpipe-141...`.
- FP-174: `...another-process-deletes-an-entry-mid-listing-gate-flakes-under-parallel-load`.

The draft's `race-condition` and `remove-the-path` are both existing vocabulary (`:39`, `:99`).

**Evidence:** `docs/failure-patterns.md:39`, `:99`, `:151`, `:316-317`

---

## Claim 12: "GNU parallel puts jobs in their own groups, which a group KILL misses"; chosen option is "One definition, used by both fixtures"

**Location:** `docs/working/research-2026-12-22-killed-resume-test-race.md:71-72`
**Type:** Behavioral / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers separate process groups and the single `PARK` definition; a group KILL itself was not run, and the table's preferences are design rationale.
**Legibility-target:** for-orchestrator-synthesis

With `--jobs 2`: `timeout pgid=306672 sleep pgid= 307031`. The groups differed in all six runs. `$PARK` is defined at `:107` and used at `:114` and `:529`.

**Evidence:** `R/jobs.txt`, `test/scripts/run-tests.bats:107`, `:114`, `:529`

---

## Claim 13: The list of files that still quote the old test name

**Location:** `docs/working/research-2026-12-22-killed-resume-test-race.md:88`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers tracked files at HEAD.
**Legibility-target:** for-orchestrator-synthesis

`git grep -lF` finds:
- four `q092b` reports and one `q092a` report;
- the two `corpus-bats.txt` files;
- `docs/working/research-2026-12-22-hook-and-egress-text-fixes.md`, which asked for the rename: `"Bash deny rules" in the name would fix it` (`:61`);
- the brief (`:22`);
- this doc itself.

Two more hits, the renamed test and the first pass's report, match only because the new name contains the old one as a substring.

**Evidence:** `docs/working/research-2026-12-22-hook-and-egress-text-fixes.md:61`, `docs/working/briefs/2026-12-22-killed-resume-test-race.md:22`

---

## Claim 14: "A test killed with the run can count as failed: on a TERM bats' exit trap records it unless the process reading bats' output died first."

**Location:** `scripts/test-run-report.sh:17-18`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers tests whose process is still bats' own bash; does not cover a test that has exec'd away, which leaves no result.
**Legibility-target:** for-orchestrator-synthesis

Both branches reproduced: `old test-first: 5 h2=failed` and `old reader-first: 5 h2=` (Claim 3).

**Evidence:** `R/orders.txt`, `/usr/libexec/bats-core/bats-exec-test:159`, `:186`

---

## Claim 15: "A test killed with the run can be listed as failed; --failed re-runs it once the run is complete."

**Location:** `scripts/test-run-report.sh:142`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers kill, then `--resume`, then `--failed`; does not cover a run that can never complete (a failed `setup_file`), where `--failed` keeps refusing.
**Legibility-target:** for-orchestrator-synthesis

While the log is partial, `--failed` refuses: `if [[ "$verdict" == partial ]]; then` ... `exit 1` (`scripts/run-tests.sh:324-327`). Once complete, files with a failed line are kept (`:465-480`) and bats gets `--filter-status failed` (`:501`). In `user.txt` this ended in `ok 1 h2`.

**Evidence:** `scripts/run-tests.sh:290-354`, `:465-501`, `scripts/lib/run-log.sh:75-81`, `R/user.txt`

---

## Claim 16: "Bash deny rules in the settings files no longer change the hook's decision (Q-092)"

**Location:** `test/auto-approve-allowed-commands.bats:188`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers well-formed Bash deny rules; a malformed deny value (not an array, or a NUL in a string) still makes the hook approve nothing, and an `Edit` deny does change decisions.
**Legibility-target:** for-orchestrator-synthesis

The hook's only use of deny contents is `test("^Edit(\\(|$)")` (`hooks/auto-approve-allowed-commands.sh:294`), beside a shape check (`:288`). The renamed test passes, as do the tests for the `Edit` case and for "a NUL inside a settings deny or ask rule fails closed".

**Evidence:** `hooks/auto-approve-allowed-commands.sh:69-86`, `:276-298`, `R/deny.txt`

---

## Claim 17: The PARK comment ("The test's process execs into the sleep, so a TERM to the run always leaves the test without a result. Left as a bash ... it would run bats' EXIT trap on the TERM, which records the test as failed whenever the process reading bats' output outlives the trap's write to it ... once the file exists a TERM is safe.")

**Location:** `test/scripts/run-tests.bats:100-106`
**Type:** Behavioral / Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a TERM sent after the pid file exists, serial and `--jobs 2`; does not cover a TERM before the first exec (the comment limits itself to "once the file exists") or a slow start that exceeds `wait_for`'s 10 s.
**Legibility-target:** for-orchestrator-synthesis

No parked test was recorded in 33 exec-form kills: 30 serial and 3 with `--jobs 2`. With `--jobs 2`, where the job is in another process group, the sleep was gone and the lock free within 139 ms. The old form under `--jobs 2` recorded `failed test_s2` in 1 of 3, so the race also existed there. `$$` is kept across the second exec, so the pid in the file is the sleep's.

**Evidence:** `test/scripts/run-tests.bats:107`, `R/orders.txt`, `R/slowgroup.txt`, `R/jobs.txt`

---

## Claim 18: "a fast suite whose second test parks and whose third fails" / "whose second test parks (see PARK) while $T/hang exists and passes otherwise, and whose third fails"

**Location:** `test/scripts/run-tests.bats:109-110`, `:524-525`
**Type:** Behavioral / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers both fixtures and that every killed run in the file uses one of them.
**Legibility-target:** for-orchestrator-synthesis

The fixture lines are `"@test \"s2\" { $PARK; }"` (`:114`) and `"@test \"h2\" { if [ -f \"\$BATS_TEST_DIRNAME/../hang\" ]; then $PARK; fi; }"` (`:529`). The five kill sites (`:299`, `:334`, `:432`, `:557`, `:623`) all follow a `wait_for "$T/sleep.pid"` on one of these fixtures. The `--jobs 2` kill test asserts only `recorded "*" of 4 tests` (`:440`), so it does not depend on the order of deaths.

**Evidence:** `test/scripts/run-tests.bats:111-116`, `:294-337`, `:426-441`, `:526-562`, `:613-628`

---

## Claim 19a: Commit fd988c1c, mechanism: "On a TERM that trap records the test as failed unless the process reading bats' output is already dead ... The parked test now execs into its sleep, so no trap is left"; "the runner is unchanged"

**Location:** commit fd988c1c
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the fixtures; the subject line "a test killed with its run never records a result" is true of the fixture tests only, since a user's killed test still can be recorded (Claim 7).
**Legibility-target:** for-orchestrator-synthesis

Same evidence as Claims 3, 8 and 17: `exec group-slow-reader: 15 h2= h3=` against `7 h2=failed` for the old form.

**Evidence:** `R/slowgroup.txt`, `R/orders.txt`, `test/scripts/run-tests.bats:107`

---

## Claim 19b: Commit fd988c1c: "Repeats with the output reader slowed: 26 of 42 failed before, 0 of 60 after."

**Location:** commit fd988c1c
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the direction, which reproduced (2 of 6 failed before, 0 of 12 after); does not establish the stated numbers.
**Legibility-target:** for-orchestrator-synthesis

No log of the original runs exists (see Claim 4).

**Evidence:** `R/slow-before.txt`, `R/slow-after.txt`

---

## Claim 20a: Commit e8f54cb9: "correct four statements in the killed-resume research doc"; "The forced-order counts were re-run with the committed fixture line and came out the same."

**Location:** commit e8f54cb9
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the number of edited statements and the re-run result.
**Legibility-target:** for-orchestrator-synthesis

The commit's research-doc diff replaces four lines (Counts, FP-009/FP-175, the design row, the old-name list). `park-orders.txt` holds the re-run (15, 5, 5, 5, no `h2`), and my own re-run agrees (Claim 6).

**Evidence:** `docs/working/research-2026-12-22-killed-resume-test-race.md:31`, `:62`, `:71`, `:88`, `R/orders.txt`

---

## Claim 20b: Commit e8f54cb9: "Review pass 1 (k=1 fact-check, security, performance) found no red; the four ambers are wording in the research doc."

**Location:** commit e8f54cb9
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** High
**Verification mode:** static
**Scope:** Not assessed; the only sources are the first-pass reports I was told not to read.
**Legibility-target:** for-orchestrator-synthesis

Someone allowed to open the rubric can check it in one look (paraphrased — no quote available because the source files are excluded from this review).

**Evidence:** `docs/reviews/code-review-rubric-2026-12-22-killed-resume-test-race.md` (not read)

---

## Claim 20c: Commit e8f54cb9: "Size: 24 changed code lines against main."

**Location:** commit e8f54cb9
**Type:** Reference
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the count only; the size is far under the 400-line cap either way.
**Legibility-target:** for-author

`git diff --numstat main...HEAD` outside `docs/` gives 3/1, 1/1 and 17/11, so 21 added plus 13 removed, or 34. The repo's size rule counts both: "Added and removed lines both count" (`docs/decisions/log.md:85`). **The branch already corrects this** in 27a59ed6, so no further action is needed unless history is rewritten.

**Evidence:** `docs/decisions/log.md:85`, `scripts/test-run-report.sh:17-18`, `:142`, `test/auto-approve-allowed-commands.bats:188`, `test/scripts/run-tests.bats:100-116`

---

## Claim 21: Commit 27a59ed6: "Corrects e8f54cb9's Size note: the code change is 21 lines added and 13 removed, not 24."

**Location:** commit 27a59ed6
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the count; "From the fix-drift check" is process history and was not checked.
**Legibility-target:** for-orchestrator-synthesis

Numstat: 3+1+17 = 21 added and 1+1+11 = 13 removed. The commit's only file change replaces "in this brief" with the brief's path, matching its subject.

**Evidence:** `docs/working/research-2026-12-22-killed-resume-test-race.md:88`

---

## Claims Requiring Attention

### Incorrect
- **Claim 20c** (commit e8f54cb9): says 24 changed code lines; it is 21 added and 13 removed. Already corrected by 27a59ed6.

### Stale
- None.

### Mostly Accurate
- **Claim 1a** (`docs/working/research-2026-12-22-killed-resume-test-race.md:10`): the EXIT trap during a test body is `bats_teardown_trap`, which calls `bats_exit_trap`.

### Unverifiable
- **Claim 4** (`docs/working/research-2026-12-22-killed-resume-test-race.md:25-31`): the exact counts and load figures have no log. The direction reproduced.
- **Claim 19b** (commit fd988c1c): same counts, same reason.
- **Claim 20b** (commit e8f54cb9): needs the first-pass rubric, which I was told not to read.

## Goal-Alignment Note

- **Success criterion:** "a fact-check report on every checkable claim in the diff and the commit messages, returned as your final message."
- **Answered:** All five groups in shared.md are covered. No claim about the code's behaviour was refuted: the exec fix, the cause (H2), the refuted cause (H1), the report's new text and the renamed test all held when run. The one Incorrect is a line count in a commit message that a later commit already corrects.
- **Out of scope:** Code quality, design preferences and the first-pass reports. I did not run the two full suites or `hermeticity-lint`; the diff and commit messages make no claim that they pass.
- **Escalate:** Nothing blocks the merge from this stage. One observation for synthesis: at load of about 55, one pre-change run failed on `wait_for "$T/sleep.pid"` (a 10 s limit). That limit is unchanged on the branch, so a very loaded machine could still fail these tests for that separate reason. It did not happen in my 12 after-change results.
