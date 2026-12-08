Commit: 4ad9bf7c

# Code Fact-Check Report

**Repository:** claude-workflows (worktree /workspace/.worktrees/wt-test-run-resume, branch feat/test-run-resume)
**Scope:** branch diff `git diff main...HEAD` at 4ad9bf7c (docs/reviews excluded), plus the commit bodies of fe6e2ec7 and d4f0ae69. Confirming pass, Stage 1 replicate r1.
**Checked:** 2026-12-08
**Total claims checked:** 40
**Summary:** 29 verified, 7 mostly accurate, 0 stale, 1 incorrect, 3 unverifiable

Execution provenance: every executed probe ran under `timeout` in copies of the tree at 4ad9bf7c (`git archive 4ad9bf7c`), never in the worktree or `/workspace/.bats`. Working directories are under the scratch dir `S=/home/node/.claude/jobs/34c110b8/tmp/cfc4-r1/` (`$S/repo` = full copy at HEAD, `$S/repo2` = runner, report and lib only, with hand-built fixture suites, `$S/repo3` = HEAD copy with a mutation, `$S/repo-main` = copy at the merge base 0da91d33, `$S/repo-d4` = test/ at d4f0ae69). Captured outputs (each ends with its exit code and a UTC timestamp) are the `$S/*.out` files named in each claim's Evidence line, and the probe scripts are next to them (`$S/probe.sh`, `probe2.sh`, `probe3.sh`, `names.sh`, `counts.sh`, `fastgate.sh`, `allgate.sh`, `gate.sh`, `enc.sh`). All probe processes were stopped or had exited before this report was written. No pattern in `docs/reviews/hallucination-patterns.md` matched a claim in this pass. The nearest is the "test tally in a commit message taken from a combined count" family (the f4f3fe78 "2481 ok" entry), and fe6e2ec7's gate figures were checked against it (Claim 29): each figure is a per-suite plan line.

---

## Claim 1a: "A full confined run takes hours"

**Location:** `guides/test-hermeticity.md:144`
**Type:** Performance
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers whether anything in the repo backs the duration; does not establish the host's confined run time, which needs the host with bwrap or `unshare -rn`.
**Legibility-target:** for-orchestrator-synthesis

The duration rests on the host runs recorded in Q-429: `two attempts each recorded about 1,200 of the 2,807 tests` (`docs/working/questions.md:172`) and `the first attempt piped it into tail, showed nothing for hours` (`docs/working/questions.md:166`). This container has no confinement primitive (paraphrased — no quote available because the claim is about this sandbox's missing bwrap/unshare, not a snippet), so the duration cannot be measured here.

**Evidence:** `docs/working/questions.md:166`, `docs/working/questions.md:172`

---

## Claim 1b: "a pipe into `tail` ... shows nothing until it ends"

**Location:** `guides/test-hermeticity.md:144`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers `| tail -N`, which can print only once its input reaches EOF; does not cover `tail -f` on a file, which the guide does not mention.
**Legibility-target:** for-orchestrator-synthesis

`tail -10` (the form Q-429 used: `scripts/run-tests.sh --all 2>&1 | tail -10`, the removed line in the `docs/working/questions.md` hunk) has to read to EOF to know which lines are the last ten, so it prints nothing until the run ends (paraphrased — no quote available because this is coreutils `tail` semantics, not repo code).

**Evidence:** `docs/working/questions.md:166-170` (diff hunk)

---

## Claim 1c: "a pipe into ... `grep` shows nothing until it ends" (also fe6e2ec7's body: "a pipe shows nothing until a run ends")

**Location:** `guides/test-hermeticity.md:144`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `bats ... | grep` with grep writing to a terminal (the interactive case the guide warns about); does not establish grep's behaviour when its own output goes to a file or another pipe, where it block-buffers.
**Legibility-target:** for-author

bats writes each TAP line as its test ends, and GNU grep line-buffers its output when that output is a terminal, so matches show up as tests end rather than when the run ends. Executed: `timeout 60 script -qfc "bats $D/t.bats 2>&1 | grep ok" /dev/null` on a three-test file whose tests each `sleep 2`, run from `D=$S/grepbats` at 2026-12-08T22:3x UTC, exit 0, printed

```
23.02 ok 1 a
25.08 ok 2 b
27.12 ok 3 c
```

which is one line every two seconds, as each test ended. The same holds for a plain shell pipeline (`$S/grep-probe.out`). The `tail` half of the sentence holds (Claim 1b), and so does the advice to send output to a file. The over-broad part is "or `grep`", and the same over-broad wording is in fe6e2ec7's A16 bullet ("a pipe shows nothing until a run ends"). Precise version: "a pipe into `tail` shows nothing until the run ends, and a pipe loses everything when the terminal or machine goes away."

**Evidence:** `guides/test-hermeticity.md:144`; `$S/grep-bats-probe.out`; `$S/grep-probe.out`; `$S/grepprobe.sh`

---

## Claim 2: "`scripts/test-run-report.sh` reports the results so far from the run log, while the run goes or after it stopped, and `scripts/run-tests.sh --resume` (under the same wrapper) runs only the tests a stopped run left without a result. Stop a stuck run by its process group, never with Ctrl-C, which makes bats delete the log; while the run goes, `scripts/test-run-report.sh` says how."

**Location:** `guides/test-hermeticity.md:144`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the report while a run is live and after it stopped, the resume's selection, Ctrl-C's log deletion and the report's running-state Next line; does not establish behaviour under `scripts/confine-tests.sh`, which this container cannot run.
**Legibility-target:** for-orchestrator-synthesis

While a run was parked in a sleeping test, the report printed `Run log: 2026-12-08 22:34:32 UTC.log (in progress)` and a Next line starting `Next: wait for the run. To end a stuck test, kill that test's own process` (`$S/probe-kill.out`). After a group TERM it printed `(stopped before its end)` and `Recorded 1 of 3 tests` (same file). `--resume` after a partial log ran `1..3`, the three tests without a result, and not the two recorded ones (`$S/probe-verdict.out`, step 2). Ctrl-C deletion is bats' own code:

```bash
# /usr/libexec/bats-core/bats-exec-suite:355-358
  if [[ -d "$BATS_RUN_LOGS_DIRECTORY" && -n "${BATS_INTERRUPTED:-}" ]]; then
    # aborting a test run with CTRL+C does not save the runlog file
    rm "$BATS_RUNLOG_FILE"
  fi
```

(excerpt ends :358; the enclosing suite-exit block continues to :360 `exit "$bats_exec_suite_status"` — read). The Next line is at `scripts/test-run-report.sh:139-140`: `if [[ "$state" == running ]]; then echo "Next: wait for the run. ... To stop the run, TERM its process group: kill -TERM -- -<pgid> ..."`.

**Evidence:** `scripts/test-run-report.sh:48-53`, `scripts/test-run-report.sh:139-140`, `/usr/libexec/bats-core/bats-exec-suite:355-358`; `$S/probe-kill.out`, `$S/probe-verdict.out`

---

## Claim 3: Q-429's stop instructions: kill the leaf under `bats-exec-test` and "bats ends that test and goes on, recording it as the test returns (usually failed ...)"; "A TERM to the bats process alone leaves the run and its lock alive"; TERM the process group; "Never Ctrl-C, which makes bats delete the log"

**Location:** `docs/working/questions.md:166`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a run started in its own process group (as from an interactive terminal), a leaf `sleep` kill, a TERM to the exec'd runner/bats pid, and a group TERM; does not establish the pgid a non-interactive launcher gives the run (rubric C18, Won't-Fix) or behaviour under confinement.
**Legibility-target:** for-orchestrator-synthesis

Executed `$S/probe3.sh` (cwd `$S/repo2`, `timeout 120`, exit 0, 2026-12-08T22:34:35Z). With a test `sleep 30 & echo $! > sleep.pid; wait`, killing the sleep let bats go on: `ok 2 h2` / `ok 3 h3`, runner exit 0. The test passed, which is the case "usually failed" hedges: a bare `wait` returns 0 (the documented A11 case). A TERM to the runner's pid (the runner execs bats) killed that pid, but `group members: 7` stayed and the report still said `(in progress)`, so the lock was still held. `kill -TERM -- -$PG` then left `group members: 0` and the report said `(stopped before its end)`. For Ctrl-C, see Claim 2.

**Evidence:** `docs/working/questions.md:166`; `$S/probe-kill.out`; `$S/probe3.sh`

---

## Claim 4a: "the 2,807 tests"

**Location:** `docs/working/questions.md:172`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the `--all` selection's test count at the merge base 0da91d33 after report gating; does not establish the count at the commit the host actually ran.
**Legibility-target:** for-orchestrator-synthesis

`$S/allgate.sh` (cwd `$S/repo-main`, a copy at 0da91d33) applies the runner's tag and report-gating rules, then runs `bats --count`. It printed `all (main 0da91d33) after gating: 136 files (2 gated) count: 2807`. Without gating it is 2842 (`files 138 count 2842`).

**Evidence:** `$S/counts.out`; `$S/allgate.sh`; `scripts/run-tests.sh:421-443`

---

## Claim 4b: "two attempts each recorded about 1,200 ... with the same 23 failures: 3 ..., 6 ..., 13 ..., 1 ..."; the build-loop-check test "passes in about a second without confinement"

**Location:** `docs/working/questions.md:172`
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers internal arithmetic only (3+6+13+1 = 23 holds); does not establish the host runs' figures, which live in host files this sandbox cannot see.
**Legibility-target:** for-orchestrator-synthesis

The per-file breakdown sums to the stated 23 (paraphrased — no quote available because this is arithmetic over the quoted sentence). The tallies come from host run logs that are not in this checkout.

**Evidence:** `docs/working/questions.md:172`

---

## Claim 5: "A log line is "<state> <absolute file>\t<encoded test name>", <state> being passed, failed, or "status-filtered <filter>": a test a --filter-status run (--failed, --resume) skipped for its result in the log before, or carried over from that log's own status-filtered lines for the same filter."

**Location:** `scripts/lib/run-log.sh:5-8`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers bats 1.8.2's three writers of run-log lines; does not establish other bats versions.
**Legibility-target:** for-orchestrator-synthesis

bats writes `printf "%s %s\t%s\n" "$state" "$BATS_TEST_FILENAME" "$BATS_TEST_NAME" >>"$BATS_RUNLOG_FILE"` (`/usr/libexec/bats-core/bats-exec-test:186`), `printf "status-filtered %s %s\n" "$filter_status" "$line" >>"$BATS_RUNLOG_FILE"` for a filtered test (`bats-exec-suite:267`), and re-emits `last_filtered_tests` for the same filter (`bats-exec-suite:247-248`, `:272-274`). A captured resume log shows both forms: `status-filtered missed /home/.../repo2/test/a.bats	test_a1` and `passed /home/.../repo2/test/a.bats	test_a3` (`$S/probe-verdict.out`, step 2).

**Evidence:** `/usr/libexec/bats-core/bats-exec-test:186`, `/usr/libexec/bats-core/bats-exec-suite:244-275`; `$S/probe-verdict.out`

---

## Claim 6: "bats takes the first name of `ls -1r` in <dir>, whatever its suffix; listing only *.log is the same pick while the runner keeps <dir> to logs (the fold's temp file is elsewhere). `sed -n 1p` reads all input, so sort cannot SIGPIPE."

**Location:** `scripts/lib/run-log.sh:10-13`
**Type:** Behavioral / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers bats' pick and the fold's temp path; does not establish that `ls -1r` and `sort -r` collate alike under every locale (the runner pins one, and the report runs under the caller's).
**Legibility-target:** for-orchestrator-synthesis

bats: `read -d $'\n' -r BATS_PREVIOUS_RUNLOG_FILE < <(ls -1r "$BATS_RUN_LOGS_DIRECTORY")` (`bats-exec-suite:227`). The fold's temp file is `mktemp "$REPO_ROOT/.bats/fold.XXXXXX"` (`scripts/run-tests.sh:313`), one level above `.bats/.bats/run-logs`. The function is `find "$1" -maxdepth 1 -type f -name '*.log' -printf '%f\n' | sort -r | sed -n 1p` (`scripts/lib/run-log.sh:16`).

**Evidence:** `scripts/lib/run-log.sh:14-17`, `scripts/run-tests.sh:313`, `/usr/libexec/bats-core/bats-exec-suite:227`

---

## Claim 7: "run_log_folded <log> <prev>: <log> with each status-filtered line whose test has a result in <prev> ... replaced by that result, once per test; other lines as they are. No <prev> file: <log>."

**Location:** `scripts/lib/run-log.sh:19-23`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the replacement, de-duplication and missing-prev paths; does not establish fold correctness when `<prev>` itself is unfolded (that is Claim 16's chain invariant).
**Legibility-target:** for-orchestrator-synthesis

The awk program stores `r[t] = $0` for `passed|failed` lines of ARGV[1], and for a `status-filtered` line of `<log>` runs `if (t in r) { if (!(t in shown)) print r[t]; shown[t] = 1; next }`, otherwise `{ print }` (`scripts/lib/run-log.sh:33-43`). `if [[ ! -f "$prev" ]]; then cat -- "$log"; return; fi` (`:26-29`). Executed: after the partial run plus resume, the report counted `Recorded 5 of 5 tests: 4 passed, 1 failed` (step 2), with the earlier `failed ... test_a2` folded in. With the prev log removed (step 3), the lines stayed unresolved (`2 skipped by --failed/--resume with no earlier result`). Bats test 7 ("--resume of a killed resume ...") passed (`$S/bats-filtered.out`).

**Evidence:** `scripts/lib/run-log.sh:24-44`; `$S/probe-verdict.out`; `$S/bats-filtered.out`

---

## Claim 8: "bats leaves an empty log when a run ends no test and carries nothing over"

**Location:** `scripts/lib/run-log.sh:30-32`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers which bats runs create the log file; does not change the reason given for testing FILENAME rather than NR == FNR, which stands.
**Legibility-target:** for-author

Only a `--filter-status` run creates the log before any test ends. The carry-over loop's redirect creates it even when nothing is written: `for test_line in "${last_filtered_tests[@]}"; do ... done >>"$BATS_RUNLOG_FILE"` (`bats-exec-suite:272-274`). Otherwise the only writer is the per-test `>>"$BATS_RUNLOG_FILE"` at `bats-exec-test:186`. So a plain run that ends no test leaves no log at all, not an empty one. A filter run that skipped some test also writes `status-filtered` lines (`bats-exec-suite:267`). Precise version: "a --failed or --resume run leaves an empty log when it skipped no test, carried nothing over and ended no test". The test comment at `test/scripts/run-tests.bats:745-746` already says this ("a --failed run that skipped nothing and was killed before its first test ended").

**Evidence:** `scripts/lib/run-log.sh:30-32`, `/usr/libexec/bats-core/bats-exec-suite:261-274`, `/usr/libexec/bats-core/bats-exec-test:186`, `test/scripts/run-tests.bats:745-746`

---

## Claim 9: "run_log_results <log> <prev> <last-run>: one line per test of the files <last-run> lists, "<state>\t<file>\t<encoded name>", from <log> folded over <prev>; the last line wins for a test written twice. Its line count is the number of tests the run recorded. The runner and the report both read a run's results through it."

**Location:** `scripts/lib/run-log.sh:46-51`
**Type:** Behavioral / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the output shape, the file filter, last-wins and both callers; does not establish behaviour for file paths containing a tab.
**Legibility-target:** for-orchestrator-synthesis

`($2 in want) { r[$2 "\t" $3] = $1 } END { for (k in r) print r[k] "\t" k }` (`scripts/lib/run-log.sh:57-58`). Callers: `results="$(run_log_results "$RUN_LOG_DIR/$last_log" "$RUN_LOG_DIR/$prev_log" "$LAST_RUN")"` at `scripts/run-tests.sh:321` and `scripts/test-run-report.sh:65`. No other caller (paraphrased — no quote available because this is a grep result: `rg run_log_results` outside docs/ hits only these two and the definition). The report's and the runner's recorded counts agreed in every probe step (`$S/probe-verdict.out`).

**Evidence:** `scripts/lib/run-log.sh:52-60`, `scripts/run-tests.sh:321`, `scripts/test-run-report.sh:65`; `$S/probe-verdict.out`

---

## Claim 10: ".bats/last-run, written before each recorded run: "expected=<bats --count>", "prev-log=<newest log then>", then one selected file per line." (fe6e2ec7 A15: "run_log_field and run_log_files read .bats/last-run for the runner, the report and run_log_results")

**Location:** `scripts/lib/run-log.sh:62-65`
**Type:** Configuration / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the writer and every production reader outside docs/; does not cover test files, which read it raw with `sed -n 1p` (`test/scripts/run-tests.bats:222-223`, `:585`) to assert its layout.
**Legibility-target:** for-orchestrator-synthesis

Writer: `echo "expected=$expected"; echo "prev-log=$(newest_log)"; printf '%s\n' "${files[@]}"` into `"$LAST_RUN"` (`scripts/run-tests.sh:536-540`). Readers: `run_log_field "$LAST_RUN" expected` / `prev-log` (`scripts/run-tests.sh:300-301`, `scripts/test-run-report.sh:43-44`), `run_log_files "$LAST_RUN"` (`scripts/run-tests.sh:335`, `:355`, `scripts/test-run-report.sh:46`) and `<(run_log_files "$last_run")` (`scripts/lib/run-log.sh:58`). The other hits are existence checks (`-f "$LAST_RUN"`) and comments (paraphrased — no quote available because this is the result of `rg 'last-run|LAST_RUN|last_run' --glob '!docs/**'`).

**Evidence:** `scripts/lib/run-log.sh:62-65`, `scripts/run-tests.sh:296-355`, `scripts/run-tests.sh:536-540`, `scripts/test-run-report.sh:38-46`

---

## Claim 11a: "run_log_verdict <results> <expected>: the one rule runner and report apply. ... unresolved: a test a --resume skipped has no earlier result (its log is gone) and may hide a failure; only a full run helps. complete: otherwise." (fe6e2ec7 R4: "--failed and --resume both refuse an unresolved log, and the report advises a full run")

**Location:** `scripts/lib/run-log.sh:67-70`
**Type:** Behavioral / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all three verdicts as `--failed`, `--resume` and the report act on them, for a partial log, an unresolved log, a complete log with failures and a full pass; does not establish what the report says while a run is live (it shows "in progress" whatever the verdict).
**Legibility-target:** for-orchestrator-synthesis

The function is `if [[ ! "$2" =~ ^[0-9]+$ || "$n" -ne "$2" ]]; then echo partial; elif grep -q $'^status-filtered missed\t' <<< "$1"; then echo unresolved; else echo complete; fi` (`scripts/lib/run-log.sh:74-76`). Callers: `scripts/run-tests.sh:322` and `scripts/test-run-report.sh:75`. Executed `$S/probe.sh` (cwd `$S/repo2`, `timeout 300`, exit 0, 2026-12-08T22:33:09Z):

- **Complete with a failure:** report `(ended)` and `Next: scripts/run-tests.sh --failed re-runs the 1 failed tests.`; `--resume` printed `recorded all 5 tests; nothing to resume`, exit 0.
- **Partial** (lines removed from the log): report `(stopped before its end)` and `Next: scripts/run-tests.sh --resume runs the tests without a result`; `--failed` exit 1 with `Run --resume to finish a run that was stopped`; `--resume` ran `1..3`.
- **Unresolved** (the chain's earlier log removed after a resume): report `(ended)`, `Recorded 5 of 5 tests: 3 passed, 0 failed, 2 skipped by --failed/--resume with no earlier result` and `Next: run the full selection again. 2 test(s) ...`; `--failed` and `--resume` both exit 1 with `holds 2 test(s) a --resume skipped whose earlier result is no longer in ...`.
- **Full pass:** report `Every test passed.`; `--failed` printed `nothing to re-run`, exit 0; `--resume` printed `nothing to resume`, exit 0.

**Evidence:** `scripts/lib/run-log.sh:71-77`, `scripts/run-tests.sh:320-340`, `scripts/test-run-report.sh:74-80`, `scripts/test-run-report.sh:138-149`; `$S/probe-verdict.out`; `$S/probe.sh`

---

## Claim 11b: "partial: fewer results than tests (or no count); --resume finishes it."

**Location:** `scripts/lib/run-log.sh:68`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a stopped run, a no-count (`expected=?`) record and a failed `setup_file`; does not cover an unparsable file, which by the same mechanism (bats writes no line) should behave like the `setup_file` case but was not run.
**Legibility-target:** for-author

For a stopped run and for `expected=?`, `--resume` finishes it. Step 6 ran `1..0`, and the report then said `Recorded 5 of 5 tests ... Every test passed.` (`$S/probe-verdict2.out`). For a failed `setup_file`, bats writes no line for the file's tests, so the verdict is `partial` and stays `partial` after every `--resume`. Executed `$S/probe2.sh` (cwd `$S/repo2`, `timeout 300`, exit 0, 2026-12-08T22:33:27Z): the run ended `not ok 6 setup_file failed`. The report then said `(stopped before its end)` and `Next: scripts/run-tests.sh --resume ...`. `--resume` ran `1..1` / `not ok 1 setup_file failed`, and the report afterwards was identical (`Recorded 5 of 6 ... Next: ... --resume`). The runner's own `--failed` message already names this case (`it did not complete, or a setup_file failed or a file did not parse`, `scripts/run-tests.sh:332`; rubric C1). The verdict comment and the report's label and Next line do not. Precise version: "partial: fewer results than tests (or no count): a stopped run, which --resume finishes, or a setup_file failure or unparsable file, which it does not."

**Evidence:** `scripts/lib/run-log.sh:68`, `scripts/test-run-report.sh:76-80`, `scripts/test-run-report.sh:141-142`, `scripts/run-tests.sh:332`; `$S/probe-verdict2.out`; `$S/probe2.sh`

---

## Claim 12: "The two test lines bats 1.8.2's preprocessor recognises, copied from bats-preprocess: `@test "name" {` (BATS_TEST_PATTERN) and `fn() { # @test` (BATS_TEST_PATTERN_COMMENT, unanchored as there)."

**Location:** `scripts/lib/run-log.sh:79-83`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers byte equality with bats 1.8.2's two patterns; does not cover other bats versions.
**Legibility-target:** for-orchestrator-synthesis

bats: `BATS_TEST_PATTERN="^[[:blank:]]*@test[[:blank:]]+(.*[^[:blank:]])[[:blank:]]+\{(.*)\$"` and `BATS_TEST_PATTERN_COMMENT="[[:blank:]]*([^[:blank:]()]+)[[:blank:]]*\(?\)?[[:blank:]]+\{[[:blank:]]+#[[:blank:]]*@test[[:blank:]]*\$"` (`/usr/libexec/bats-core/bats-preprocess:34-35`). Once the double-quote escaping is removed, these equal `RUN_LOG_TEST_RE` and `RUN_LOG_TEST_RE_COMMENT` (`scripts/lib/run-log.sh:82-83`). The comment pattern has no `^`, as in bats.

**Evidence:** `scripts/lib/run-log.sh:82-83`, `/usr/libexec/bats-core/bats-preprocess:34-35`

---

## Claim 13: "a copy of bats_encode_test_name in bats-preprocess. Encoding a known name and matching it is exact; decoding a log name is not: "!90" and "←" both encode as "-2190"." (fe6e2ec7: "checked")

**Location:** `scripts/lib/run-log.sh:88-91`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the copy's equality with bats' function and the example in UTF-8 and C locales; does not establish other locales.
**Legibility-target:** for-author

The copy matches `bats_encode_test_name` line for line (`bats-preprocess:4-29` against `scripts/lib/run-log.sh:92-113`). Executed `$S/enc.sh` under `LC_ALL=C.UTF-8` and `LC_ALL=C`:

```
LC_ALL=C.UTF-8 name=!90 ours=test_-2190 bats=test_-2190
LC_ALL=C.UTF-8 name=← ours=test_-2190 bats=test_-2190
LC_ALL=C name=!90 ours=test_-2190 bats=test_-2190
LC_ALL=C name=← ours=test_-e2-86-90 bats=test_-e2-86-90
```

The example holds under a UTF-8 locale, which the runner uses whenever C.UTF-8 is installed. Under `C` (the runner's fallback, `scripts/run-tests.sh:216-218`), "←" encodes as `-e2-86-90`, and the collision is gone. The general point (decoding is not exact) holds in both. Missing qualifier: "in a UTF-8 locale".

**Evidence:** `scripts/lib/run-log.sh:88-113`, `/usr/libexec/bats-core/bats-preprocess:4-29`; `$S/enc.out`; `$S/enc.sh`

---

## Claim 14: "run_log_names <file> [--count]: print "<encoded name>\t<name>" for each test of a .bats file, found and named as bats' preprocessor does (either test line, quotes around the name stripped, CRs dropped)" (fe6e2ec7: "Names and counts match bats-preprocess for all 2851 tests (C.UTF-8 and C), 0 differences.")

**Location:** `scripts/lib/run-log.sh:115-118`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every .bats file in the tree at HEAD in two locales; does not establish files with a `BATS_TEST_FILTER` or constructs absent from the repo.
**Legibility-target:** for-orchestrator-synthesis

Executed `$S/names.sh` (cwd `$S/repo`, `timeout 600` per locale, exit 0). It compares `run_log_names | cut -f1` with the `bats_test_function` lines `/usr/libexec/bats-core/bats-preprocess` emits, and `run_log_count` with their number, for every file: `LC_ALL=C.UTF-8 total=2851 name-diff-files=0 count-diff-files=0` and `LC_ALL=C total=2851 name-diff-files=0 count-diff-files=0`. A last line with no newline is handled the same way on both sides: bats feeds `<<<"$(<"$test_file")"$'\n'` (`bats-preprocess:113`), and the copy reads with `|| [[ -n "$line" ]]` (`scripts/lib/run-log.sh:121`).

**Evidence:** `scripts/lib/run-log.sh:119-133`, `/usr/libexec/bats-core/bats-preprocess:79-113`; `$S/names.out`; `$S/names.sh`

---

## Claim 15a: --resume help: "run only the tests of its files its log holds no result for (bats --filter-status missed). Like --failed it takes no category flag or FILE, and combines with --jobs, not with --failed (exit 2). ... exit 0 when nothing is left. A file since removed is left out with a warning. A Ctrl-C'd run cannot be resumed: bats deletes its log."

**Location:** `scripts/run-tests.sh:39-48`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers selection, the usage errors, nothing-left, removed files and Ctrl-C; does not establish `--resume --jobs N` end to end (static only: `--jobs` is not refused, `scripts/run-tests.sh:192-206`).
**Legibility-target:** for-orchestrator-synthesis

bats test cases 6-10 and 14 passed in `$S/bats-filtered.out` (`timeout 600 bats --filter 'resume|report|refuse|empty' test/scripts/run-tests.bats`, cwd `$S/repo`, exit 0, 2026-12-08T22:32:05Z), including `--resume with --failed, a category flag or FILE is a usage error` and `--resume leaves out a file removed since the run`. Nothing left: `--resume: the last run (...) recorded all 5 tests; nothing to resume`, exit 0 (`$S/probe-verdict.out`). For Ctrl-C, see Claim 2. bats then finds the previous log newest, which equals `prev-log`, and the runner exits through `the last run left no log of its own` (`scripts/run-tests.sh:302-304`).

**Evidence:** `scripts/run-tests.sh:39-48`, `scripts/run-tests.sh:192-201`, `scripts/run-tests.sh:302-304`, `scripts/run-tests.sh:337-359`; `$S/bats-filtered.out`; `$S/probe-verdict.out`

---

## Claim 15b: "Exit 1: no run recorded, no log of its own, a last-run file outside test/, or a log --failed refuses (see "Resumed logs")"

**Location:** `scripts/run-tests.sh:43-45`
**Type:** Error-handling
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the listed exit-1 paths against the code; does not judge whether the list was meant to be exhaustive.
**Legibility-target:** for-author

Read literally, "a log --failed refuses" includes the partial log, which `--failed` refuses (`if [[ "$verdict" == partial ]]; then echo "--failed: ... Run --resume to finish a run that was stopped ..."; exit 1`, `scripts/run-tests.sh:331-333`) and `--resume` runs (it ran `1..3` on one, `$S/probe-verdict.out` step 2). The shared refusal is only the unresolved one (`scripts/run-tests.sh:326-329`), which the parenthetical points to. The list also leaves out other exit-1 paths `--resume` reaches: `none of the last run's files exists any more` (`:356-358`), `cannot write the run log` (`:284-286`) and, most often, a failing resumed test, where bats' status passes through `exec bats` (the bats test asserts `[ "$status" -eq 1 ]   # h3 fails`, `test/scripts/run-tests.bats` in the first --resume test). Precise version: "... or a log holding a test a --resume skipped with no earlier result (see "Resumed logs")".

**Evidence:** `scripts/run-tests.sh:43-45`, `scripts/run-tests.sh:284-286`, `scripts/run-tests.sh:326-359`; `$S/probe-verdict.out`

---

## Claim 16: "Resumed logs: ... each such line becomes the test's result from the log that run filtered from (prev-log in .bats/last-run), itself folded before, so one level suffices while every log of the chain is there (logs are never pruned). A folded log then holds a result for every test bats ran ... An unresolved "status-filtered missed" line may hide a failure, so --failed and --resume refuse such a log (run_log_verdict)."

**Location:** `scripts/run-tests.sh:85-93`
**Type:** Behavioral / Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the fold before each `--failed`/`--resume`, the chain of a killed resume, and the refusal; does not establish the invariant once a log is deleted by hand (then the refusal applies) or pruned by anything outside the runner.
**Legibility-target:** for-orchestrator-synthesis

Every `--failed`/`--resume` folds the newest log, under the lock and before `last-run` names it as `prev-log`, whenever it has a status-filtered line and its prev exists (`if [[ -n "$prev_log" && -f "$RUN_LOG_DIR/$prev_log" ]] && grep -q '^status-filtered ' ...; then ... mv -f -- "$fold_tmp" "$RUN_LOG_DIR/$last_log"`, `scripts/run-tests.sh:311-319`). So the prev log any later fold reads has already been folded, and one level suffices (paraphrased — no quote available because this invariant is inferred from the fold site plus the `prev-log=$(newest_log)` write at `:538`). A plain run's bats writes no status-filtered line, so it needs no fold. Executed: bats test 7 (a killed resume, then a resume) passed. Probe step 3 shows the refusal (`$S/probe-verdict.out`). Nothing in `scripts/` deletes run logs (paraphrased — no quote available because this is the absence of a matching grep for `rm` on `RUN_LOG_DIR`; prior row C7 records the never-pruned decision).

**Evidence:** `scripts/run-tests.sh:85-93`, `scripts/run-tests.sh:306-329`, `scripts/run-tests.sh:538`; `$S/bats-filtered.out`; `$S/probe-verdict.out`

---

## Claim 17: "test_file_path <arg>: print <arg> (absolute, or relative to the repo root) fully resolved, so no symlink leads out of test/, or say why it is not a test file and return 1. Used for FILE and for --resume's last-run files." and ": # filled from .bats/last-run once the lock is held, below"

**Location:** `scripts/run-tests.sh:225-227`, `scripts/run-tests.sh:257`
**Type:** Behavioral / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both callers and the ordering after the flock; does not establish behaviour for a last-run path that is relative (the runner writes only absolute ones, `scripts/run-tests.sh:539`).
**Legibility-target:** for-orchestrator-synthesis

`[[ "$path" == /* ]] || path="$REPO_ROOT/$path"`, then `-f` and `*.bats` checks, then `path="$(realpath -e -- "$path")"` and the `"$(realpath -e -- "$TEST_DIR")"/*` prefix test (`scripts/run-tests.sh:229-244`). Callers: `path="$(test_file_path "$arg")" || exit 1` (`:251`) and `path="$(test_file_path "$file")" || {` (`:350`). The latter is inside the `--resume` block that starts after `flock -n 9` (`:279`). bats test 12 (`--resume refuses a .bats/last-run that names a file outside test/`) passed (`$S/bats-filtered.out`).

**Evidence:** `scripts/run-tests.sh:225-262`, `scripts/run-tests.sh:277-283`, `scripts/run-tests.sh:341-355`; `$S/bats-filtered.out`

---

## Claim 18: "Fold only when there is a status-filtered line and a log it came from. The temp file sits outside the log directory ... The temp file is removed if the fold fails, and the folded log keeps the log's own mode (mktemp creates 0600)."

**Location:** `scripts/run-tests.sh:306-310`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers an awk/chmod/mv failure under `set -e` and the mode copy; does not establish cleanup on SIGKILL (no trap can run then).
**Legibility-target:** for-orchestrator-synthesis

`fold_tmp="$(mktemp "$REPO_ROOT/.bats/fold.XXXXXX")"; trap 'rm -f -- "$fold_tmp"' EXIT; run_log_folded ... > "$fold_tmp"; chmod --reference="$RUN_LOG_DIR/$last_log" -- "$fold_tmp"; mv -f -- "$fold_tmp" "$RUN_LOG_DIR/$last_log"; trap - EXIT` (`scripts/run-tests.sh:313-318`). `set -euo pipefail` (`:139`) makes any failing step exit through the EXIT trap. No other EXIT trap is set in the file (paraphrased — no quote available because this is the result of `grep -n trap scripts/run-tests.sh`, which hits only :314 and :318).

**Evidence:** `scripts/run-tests.sh:139`, `scripts/run-tests.sh:306-319`

---

## Claim 19: "The same results and verdict the report reads (lib/run-log.sh)." and "run_log_results lines are "<state>\t<absolute file>\t<test id>"." (fe6e2ec7 A16: "The --failed pick's comment matches run_log_results")

**Location:** `scripts/run-tests.sh:320`, `scripts/run-tests.sh:474`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the shared helper calls and the field the pick reads; does not establish that `$results` reflects the folded on-disk log byte for byte (it re-folds in memory, which is idempotent on a folded log).
**Legibility-target:** for-orchestrator-synthesis

`failed_files="$(awk -F'\t' '$1 == "failed" { print $2 }' <<< "$results" | sort -u)"` (`scripts/run-tests.sh:475`) reads field 2 of the `"<state>\t<file>\t<name>"` lines `run_log_results` prints (`scripts/lib/run-log.sh:55-58`). Executed: after the resume, `--failed` re-ran exactly the two failures (bats test 6 passed, `$S/bats-filtered.out`).

**Evidence:** `scripts/run-tests.sh:320-322`, `scripts/run-tests.sh:473-488`, `scripts/lib/run-log.sh:52-60`; `$S/bats-filtered.out`

---

## Claim 20: "last-run is a record, and a checkout copied with its .bats/ would otherwise run the original's suites as its own."

**Location:** `scripts/run-tests.sh:341-343`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a last-run entry outside this checkout's test/; does not establish the case where the original checkout's suites were removed (those are left out with a warning first, `:346-348`).
**Legibility-target:** for-orchestrator-synthesis

The entry goes through `test_file_path`, which refuses with `ERROR: not under test/:`, and then `--resume: .bats/last-run names a file this checkout does not run` (`scripts/run-tests.sh:350-352`). bats test 12 asserts both and that nothing ran (`[[ "$output" != *"1..1"* ]]`). It passed (`$S/bats-filtered.out`).

**Evidence:** `scripts/run-tests.sh:341-355`; `$S/bats-filtered.out`

---

## Claim 21: "It reads .bats/last-run and the newest run log and writes nothing; it tries the run lock for an instant to tell a run in progress, so a run started in that instant can exit 1 with "another run-tests.sh run is in progress". A file's total is counted from the file as it is now, as bats' preprocessor finds tests, running no bats and no test code ... A failed name no longer in its file shows in bats' encoding."

**Location:** `scripts/test-run-report.sh:12-17`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the files read and written, the lock probe and the per-file counter; does not establish the exact race window (inherent and already a Won't-Fix row).
**Legibility-target:** for-author

"Writes nothing": `find . -newer stamp` after a report run listed 0 files (`$S/report-exits.out`). The lock probe is `! flock -n "$RUN_LOCK" true` (`scripts/test-run-report.sh:50-51`), and the runner's concurrent check is `if ! flock -n 9; then echo "another run-tests.sh run is in progress in this checkout" >&2; exit 1` (`scripts/run-tests.sh:279-281`). The counter is pure bash (Claim 14). The name fallback is `${name_of["$f"$'\t'"$id"]:-$id}` (`scripts/test-run-report.sh:134`). What the header leaves out: the report also reads the previous log, `prev-log`, which it folds over the newest (`run_log_results "$RUN_LOG_DIR/$last_log" "$RUN_LOG_DIR/$prev_log" "$LAST_RUN"`, `:65`). That read decides the unresolved verdict. Precise version: "It reads .bats/last-run, the newest run log and the log before it, ...".

**Evidence:** `scripts/test-run-report.sh:12-17`, `scripts/test-run-report.sh:48-53`, `scripts/test-run-report.sh:65`, `scripts/test-run-report.sh:134`, `scripts/run-tests.sh:279-281`; `$S/report-exits.out`

---

## Claim 22: "Exit status: 0 when a report or a one-line state was printed, 1 when .bats/last-run is missing, 2 for a bad argument."

**Location:** `scripts/test-run-report.sh:19-20`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three documented exits and the two one-line states; does not cover failures `set -e` would surface (an unreadable suite or log), which the header does not claim to handle.
**Legibility-target:** for-orchestrator-synthesis

Executed in `$S/repo2` (2026-12-08T22:39:12Z): `--bogus` printed `Usage: scripts/test-run-report.sh` and exited 2. A normal report exited 0. With `last-run` moved away it printed `No recorded run in this checkout (.bats/last-run is missing).` and exited 1 (`$S/report-exits.out`). The one-line states both `exit 0` (`scripts/test-run-report.sh:55-62`). bats test 8 asserts the exit-1 path (`$S/bats-filtered.out`).

**Evidence:** `scripts/test-run-report.sh:29-41`, `scripts/test-run-report.sh:55-62`; `$S/report-exits.out`; `$S/bats-filtered.out`

---

## Claim 23: The report's Next lines (running; partial → `--resume` "under the same wrapper as the run"; unresolved → "run the full selection again ... so --failed and --resume refuse this log"; failures → `--failed re-runs the N failed tests`; else "Every test passed.") and "The runner's --failed and --resume apply the same verdict."

**Location:** `scripts/test-run-report.sh:74`, `scripts/test-run-report.sh:139-149`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each branch's text against what the runner then does; does not cover a `setup_file`/parse failure, where the partial branch's `--resume` advice does not finish the run (Claim 11b).
**Legibility-target:** for-orchestrator-synthesis

Each branch was printed in `$S/probe-verdict.out` and `$S/probe-kill.out`, and the runner then did what the line said: `--failed` re-ran the failures, `--resume` ran the rest, and both refused the unresolved log (Claim 11a). The A17 change is present: `Then scripts/run-tests.sh --resume, under the same wrapper as the run.` (`scripts/test-run-report.sh:140`).

**Evidence:** `scripts/test-run-report.sh:74-80`, `scripts/test-run-report.sh:138-149`; `$S/probe-verdict.out`; `$S/probe-kill.out`

---

## Claim 24: "kill_hung_run ... The TERM goes to timeout, which passes it to the whole process group (a TERM to bats alone would leave the run and its lock)."

**Location:** `test/scripts/run-tests.bats:536-540`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers GNU timeout without `--foreground` as `runner_bg` uses it; does not cover a `timeout --foreground` run.
**Legibility-target:** for-orchestrator-synthesis

`runner_bg` starts `timeout -s TERM 60 env -i ... bash "$T/scripts/run-tests.sh" "$@" ... &` (`test/scripts/run-tests.bats:83-85`), and the helper then requires `[ "$rc" -eq 143 ]` and `wait_unlocked` (lock free within 10 s). Tests 6, 7, 10 and 13 use it and passed (`$S/bats-filtered.out`). The parenthetical is confirmed independently in `$S/probe-kill.out` (a TERM to the bats pid left 7 group members and the lock held).

**Evidence:** `test/scripts/run-tests.bats:80-92`, `test/scripts/run-tests.bats:536-556`; `$S/bats-filtered.out`; `$S/probe-kill.out`

---

## Claim 25: test name "--failed, --resume and the report all refuse a resumed log whose earlier results are gone"

**Location:** `test/scripts/run-tests.bats:717`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers what the test asserts and whether it guards the shared rule; does not cover the report's behaviour on other verdicts.
**Legibility-target:** for-author

The test asserts that `--failed` and `--resume` each exit 1 with `holds 3 test(s)`. For the report it asserts `[ "$status" -eq 0 ]`, `(ended)`, `Next: run the full selection again. 3 test(s)`, and the absence of `Every test passed` and `--failed re-runs` (`test/scripts/run-tests.bats:731-736`). So the report does not refuse. It reports the log and advises a full run, as its own Next line says ("so --failed and --resume refuse this log"). Precise name: "... and the report advises a full run for ...". The test passed at HEAD (`$S/bats-filtered.out`, test 13). The comment `The killed run's log, the only record of alpha flaky's failure.` (`:725`) holds: alpha's results exist only in log `:01` before the resume (paraphrased — no quote available because this follows from the fixture sequence at `:718-726`).

**Evidence:** `test/scripts/run-tests.bats:717-737`; `$S/bats-filtered.out`

---

## Claim 26: renamed test "a resume whose previous log is empty (a run that ended no test and carried nothing over) is counted in full" and its comment "What a --failed run that skipped nothing and was killed before its first test ended leaves: an empty log, and last-run naming the log before."

**Location:** `test/scripts/run-tests.bats:741-746`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the comment's scenario against bats' writer and the test's pass; does not extend the name's shorthand to plain runs, which leave no log (see Claim 8).
**Legibility-target:** for-orchestrator-synthesis

A `--failed` run that skips nothing writes no `status-filtered` line. Its carry-over loop's `>>"$BATS_RUNLOG_FILE"` still creates the file (`bats-exec-suite:272-274`), so a kill before the first test ends leaves it empty. The test builds exactly that (`: > "$LOG_DIR/2000-01-01 00:00:02 UTC.log"`, `prev-log` set to `:01`) and passed (`$S/bats-filtered.out`, test 14). The name's shorthand is precise only together with the comment.

**Evidence:** `test/scripts/run-tests.bats:741-760`, `/usr/libexec/bats-core/bats-exec-suite:261-274`; `$S/bats-filtered.out`

---

## Claim 27: fe6e2ec7 R4 mutation claim: "The existing test now checks all three. With the "unresolved" branch removed from run_log_verdict, it fails."

**Location:** commit fe6e2ec7 body
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers deleting the `elif ... unresolved` line; does not establish the test's sensitivity to other mutations (e.g. the report's unresolved branch alone).
**Legibility-target:** for-orchestrator-synthesis

In `$S/repo3` (HEAD copy) a python edit removed `elif grep -q $'^status-filtered missed\t' <<< "$1"; then echo unresolved` from `scripts/lib/run-log.sh`. Then `timeout 300 bats --filter 'all refuse a resumed log' test/scripts/run-tests.bats` exited 1 (2026-12-08T22:33:42Z) with `not ok 1 --failed, --resume and the report all refuse ...`, failing at the `--failed` assertion (line 730). `--failed` had re-run `hang.bats` instead.

**Evidence:** `scripts/lib/run-log.sh:74-76`, `test/scripts/run-tests.bats:730`; `$S/mutation.out`

---

## Claim 28: fe6e2ec7: "Correction to d4f0ae69's body: its "1..47" was the plan line of run-tests.bats and eval-helpers-gating.bats run together; run-tests.bats alone was 1..40."

**Location:** commit fe6e2ec7 body
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the test counts at d4f0ae69; does not establish what gate file the author actually read.
**Legibility-target:** for-orchestrator-synthesis

`bats --count` on test/ at d4f0ae69 (`$S/repo-d4`): `d4f0ae69 run-tests: 40 gating: 7 both: 47`. d4f0ae69's body indeed says `run-tests.bats + eval-helpers-gating.bats 1..47` and later `run-tests.bats re-run after it, 1..47`. The second figure is the one the correction fixes.

**Evidence:** `$S/counts.out`; `git show -s d4f0ae69`

---

## Claim 29: fe6e2ec7: "Gate, each suite run alone, its own plan line: run-tests.bats 1..40, eval-helpers-gating.bats 1..7, health-check.bats 1..40, fast suite 1..2435 (0 not ok in each); shellcheck and hermeticity-lint pass."

**Location:** commit fe6e2ec7 body
**Type:** Configuration / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a re-run of each suite at 4ad9bf7c (whose code equals fe6e2ec7's: 4ad9bf7c touches only docs/reviews) in this container; does not establish the author's own run or a host run.
**Legibility-target:** for-orchestrator-synthesis

`$S/gate.sh` (cwd `$S/repo`, each suite under `timeout`) ran `bats` on each file and then `scripts/run-tests.sh --fast --jobs 8`. Results: run-tests.bats `1..40`, 0 `not ok`, exit 0 (`$S/gate-run-tests.out`); eval-helpers-gating.bats `1..7`, 0, exit 0; health-check.bats `1..40`, 0, exit 0 (22:36:01Z); fast suite `1..2435`, exit 1 at 22:40:06Z, with 2433 ok and 2 not ok (`$S/gate-fast.out`). Both failures came from the probe copy not being a git checkout (it was made with `git archive`). Test 1180 in `convention-migrations.bats` failed on `fatal: not a git repository`, and test 1962 in `eval-helpers-freshness.bats` on `output/*.report.md is gitignored`, a check that needs git. Re-run in a `git clone` checked out at 4ad9bf7c (`$S/clone`, `timeout 600 bats test/scripts/convention-migrations.bats test/skills/eval-helpers-freshness.bats`, exit 0, 22:42:42Z), the two files gave `1..48` with 0 not ok (`$S/gate-fast-rerun2.out`). The fast plan line matches the gated count independently: `fast after gating: 123 files (2 gated) count: 2435` (`$S/counts.out`; ungated it is 2470). `shellcheck scripts/run-tests.sh scripts/test-run-report.sh scripts/lib/run-log.sh` exited 0, and `scripts/hermeticity-lint --root .` exited 0 with `139 test file(s) checked, no unstubbed network spawns.` (`$S/lint.out`, `$S/hlint.out`, 22:36:31Z). Not the combined-count pattern logged for f4f3fe78.

**Evidence:** `$S/gate-run-tests.out`, `$S/gate-eval-helpers-gating.out`, `$S/gate-health-check.out`, `$S/gate-fast.out`, `$S/gate-fast-rerun2.out`, `$S/counts.out`, `$S/lint.out`, `$S/hlint.out`; `$S/gate.sh`

---

## Claim 30: fe6e2ec7: "Comments condensed to stay inside the owner's ~720-line waiver (Q-438): 719 changed code lines."

**Location:** commit fe6e2ec7 body
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `git diff --numstat main...<rev> -- . ':!docs'`, step 1a's exclusions (no test/skills/*/output or runs/ paths are in this diff); does not re-derive pr-prep's exact command.
**Legibility-target:** for-orchestrator-synthesis

At fe6e2ec7 and at 4ad9bf7c: `add 673 del 46 sum 719` (guide 2, run-log.sh 133, run-tests.sh 137+44, report 149, run-tests.bats 250+2, eval-helpers-gating.bats 2). At d4f0ae69 the sum is 720, which matches that commit's "720 changed code lines" (command output captured in this session's shell transcript and summarised here; paraphrased — no quote available because the numstat output was not saved to a file).

**Evidence:** `workflows/pr-prep.md:86`; `git diff --numstat main...fe6e2ec7 -- . ':!docs'`

---

## Claim 31: fe6e2ec7 A16: "The encoder's ambiguity example is a real one ("!90" and "←" both encode as -2190; checked). The empty-log wording says when bats leaves one. The report's exit-0 header covers its one-line states."

**Location:** commit fe6e2ec7 body
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three sub-items against Claims 8, 13 and 22; does not add new evidence beyond them.
**Legibility-target:** for-author

The exit-0 header holds (Claim 22). The example holds under a UTF-8 locale only (Claim 13). The empty-log wording names a necessary condition, not a sufficient one (Claim 8). Both of those are qualifier gaps, not wrong mechanisms.

**Evidence:** `scripts/lib/run-log.sh:30-32`, `scripts/lib/run-log.sh:88-91`, `scripts/test-run-report.sh:19-20`; `$S/enc.out`

---

## Claim 32: eval-helpers-gating.bats copies `scripts/lib/run-log.sh` so the runner it starts can source it

**Location:** `test/skills/eval-helpers-gating.bats:13-15`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the suite at HEAD; does not cover other suites that copy run-tests.sh (grep found only these two: `test/scripts/run-tests.bats:19-20` and this one).
**Legibility-target:** for-orchestrator-synthesis

`mkdir -p "$T/scripts/lib"` and `cp "$REPO_ROOT/scripts/lib/run-log.sh" "$T/scripts/lib/"` (`test/skills/eval-helpers-gating.bats:13`, `:15`) match the runner's `source "$REPO_ROOT/scripts/lib/run-log.sh"` (`scripts/run-tests.sh:265`). The suite passed `1..7` (`$S/gate-eval-helpers-gating.out`).

**Evidence:** `test/skills/eval-helpers-gating.bats:10-18`, `scripts/run-tests.sh:265`; `$S/gate-eval-helpers-gating.out`

---

## Claim 33: Q-429 command: "rerun the same line with `--resume` in place of `--all` (it appends to the same output file)"

**Location:** `docs/working/questions.md:166-170`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the redirect and that `--resume` takes no category flag; does not establish the confine wrapper's argument passing.
**Legibility-target:** for-orchestrator-synthesis

The line is `scripts/confine-tests.sh -- scripts/run-tests.sh --all >> .bats/q429-run.out 2>&1; scripts/test-run-report.sh`. `>>` appends. `--resume` must replace `--all`, because `--resume` with a category flag is a usage error (`scripts/run-tests.sh:197-201`).

**Evidence:** `docs/working/questions.md:168-170`, `scripts/run-tests.sh:197-201`

---

## Claim 34: "Partway (a run in order stopped, or is, in the last one)"; "Files: N selected, ... complete, ... partway, ... not started"

**Location:** `scripts/test-run-report.sh:88-119`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers a serial run; does not establish the "in the last one" reading under `--jobs N`, where several files can be partway at once (the label hedges with "a run in order").
**Legibility-target:** for-orchestrator-synthesis

A file is complete when `"$have" -ge "$total"`, partway when it has some results, and not started at 0 (`scripts/test-run-report.sh:103-109`). Probe step 2 printed `Files: 2 selected, 0 complete, 1 partway, 1 not started`, with `test/a.bats (2 of 3)` partway and `test/b.bats (2)` not started (`$S/probe-verdict.out`).

**Evidence:** `scripts/test-run-report.sh:88-119`; `$S/probe-verdict.out`

---

## Claim 35: "A full confined run ... `scripts/run-tests.sh --resume` (under the same wrapper)" and the report's partial Next "e.g. scripts/confine-tests.sh -- scripts/run-tests.sh --resume"

**Location:** `scripts/test-run-report.sh:142`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers whether the wrapped form works; does not establish it, because execution under `scripts/confine-tests.sh` needs a confinement primitive this container lacks.
**Legibility-target:** for-orchestrator-synthesis

The wrapped invocation is an executable guarantee, and the blocker is the missing bwrap / `unshare -rn` in this container (paraphrased — no quote available because the claim is about the sandbox's capabilities, recorded in Q-429's "Why it's yours" line at `docs/working/questions.md:163`). The unwrapped `--resume` is verified in Claim 15a.

**Evidence:** `scripts/test-run-report.sh:142`, `docs/working/questions.md:163`

---

## Claims Requiring Attention

### Incorrect
- **Claim 1c** (`guides/test-hermeticity.md:144`; same wording in fe6e2ec7's A16 bullet): "a pipe into `tail` or `grep` shows nothing until it ends". Executed: `bats | grep` at a terminal prints each result as its test ends. Fix: name `tail` only, or give the reason a pipe is lost (the terminal or machine going away).

### Mostly Accurate
- **Claim 8** (`scripts/lib/run-log.sh:30-32`): only a `--filter-status` run that skipped nothing, carried nothing over and ended no test leaves an empty log. A plain run leaves none.
- **Claim 11b** (`scripts/lib/run-log.sh:68`): "partial ... --resume finishes it" fails for a failed `setup_file` (executed: `--resume` re-hits it and the verdict stays partial). The report then labels a finished run "stopped before its end" and keeps advising `--resume`.
- **Claim 13** (`scripts/lib/run-log.sh:90-91`): "!90" and "←" collide only in a UTF-8 locale. Under the runner's `C` fallback, "←" is `-e2-86-90`.
- **Claim 15b** (`scripts/run-tests.sh:43-45`): "a log --failed refuses" literally includes partial logs, which `--resume` runs. Say "a log with an unresolved status-filtered missed line".
- **Claim 21** (`scripts/test-run-report.sh:12`): the report also reads the previous log (`prev-log`), which decides the unresolved verdict.
- **Claim 25** (`test/scripts/run-tests.bats:717`): the report does not refuse (it exits 0). It advises a full run.
- **Claim 31** (fe6e2ec7 body): the "checked" example and the empty-log wording carry the qualifier gaps of Claims 13 and 8.

### Unverifiable
- **Claim 1a** (`guides/test-hermeticity.md:144`): "takes hours" needs a host confined run.
- **Claim 4b** (`docs/working/questions.md:172`): the host run tallies (1,200 recorded, 23 failures) are in host files.
- **Claim 35** (`scripts/test-run-report.sh:142`): the wrapped `--resume` needs a confinement primitive.

## Goal-Alignment Note
- Success criterion (restated verbatim): A markdown report saved to /workspace/.worktrees/wt-test-run-resume/docs/reviews/code-fact-check-report-r1.md, structured per the code-fact-check skill, with `Commit: 4ad9bf7c` as its first line.
- Answered: yes. All six focus areas were checked, five of them executed (verdict probes for partial, unresolved, complete-with-failure and full-pass logs; mutation; gate re-run; name/count parity; encoder).
- Out of scope: host-only facts (confined run time, Q-429 tallies, the wrapped `--resume`), which need the host's confinement primitive; prior Won't-Fix rows were not re-filed.
- Escalate: Claim 1c (Incorrect, guide sentence plus commit wording) and Claim 11b (the report advises `--resume` forever after a `setup_file` failure, labelling a finished run "stopped"). The rest are wording tightenings.
- Decisions I made: overwrote the inherited, stale `code-fact-check-report-r1.md` (its Commit line was not 4ad9bf7c), per the code-review stale-replicate guard; kept execution logs in the job scratch dir rather than `docs/reviews/execution-logs/`, since the brief allows editing no file but this report; did not add a hallucination-pattern entry, because the one Incorrect is an over-broad behaviour claim, not a fabricated symbol.
