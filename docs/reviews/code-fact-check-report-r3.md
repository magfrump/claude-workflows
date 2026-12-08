Commit: fea67298

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-test-run-resume (branch feat/test-run-resume)
**Scope:** branch diff `git diff main...HEAD` (docs/reviews excluded), plus commit messages of f4f3fe78 and 5f42828d; final confirming pass, Stage 1 replicate
**Checked:** 2026-12-08
**Total claims checked:** 33
**Summary:** 24 verified, 3 mostly accurate, 0 stale, 4 incorrect, 2 unverifiable

Probe outputs are in `/home/node/.claude/jobs/34c110b8/tmp/code-fact-check-report-r3/` (abbreviated `$S/` below). Every probe ran under `timeout` in its own `mktemp -d` directory, which it then removed; none touched `/workspace/.bats`. Prior pattern log read (`docs/reviews/hallucination-patterns.md`): claim 26 resembles entries at lines 28 and 30 (test counts in commit messages).

### New finding the fix round introduced (Claims 7b, 8b, 11c)

`run_log_folded`'s awk uses `NR == FNR` to tell the first file from the second. When `<prev>` exists but is **empty**, every line of `<log>` is consumed as "prev", so nothing is printed. bats does create empty logs: `bats-exec-suite:271-273` opens `>>"$BATS_RUNLOG_FILE"` for the carry-over loop even when that loop has no iterations. A `--failed` run with nothing to filter (every test failed before) that is killed before its first test ends leaves an empty newest log. Once `--resume` finishes the run, the report says "Recorded 0 of 2 … (stopped before its end)", and `--failed` refuses a log that holds both results (`$S/probe-emptyprev.out`). The fix round made `run_log_results` (fold over prev on every count) the single counter, which is how this reaches the counts.

---

## Claim 1: "kill that test's own process, the leaf under `bats-exec-test` in `ps -ef --forest`: bats records it failed and goes on"

**Location:** `docs/working/questions.md:166` (also `scripts/run-tests.sh:51-54`, `scripts/test-run-report.sh:149`)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a test hung in a foreground leaf process (`sleep`) whose test fails on a non-zero status, run serially through the runner; does not establish the outcome for a test whose assertions accept the killed command's status (e.g. `run cmd` and then checking `status -ne 0`), or for a leaf whose parent retries or loops. Behaviour under the bwrap/unshare wrapper was not run.

Probe A started the copied runner with `setsid`. The `--forest` listing showed `bats-exec-test … test_p2_hangs` → `sleep 40`. A `kill -TERM` to the sleep made bats print `not ok 2 p2 hangs … failed with status 143`, then `ok 3 p3`. The log held `passed …test_p1`, `failed …test_p2_hangs`, `passed …test_p3`, and the lock was free afterwards (paraphrased — no quote available because the evidence is probe output, captured in the file named on the Evidence line).

Command: `timeout 200 bash $S/probe-kill.sh`, cwd `/workspace/.worktrees/wt-test-run-resume`, exit 0, 2026-12-08T21:40:27Z.

**Evidence:** `$S/probe-kill.out` (section A), `$S/probe-kill.sh`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 2: "To stop the whole run, TERM its process group: `kill -TERM -- -<pgid>` … A TERM to the bats process alone leaves the run and its lock alive. Never Ctrl-C, which makes bats delete the log."

**Location:** `docs/working/questions.md:166` (also `scripts/run-tests.sh:54-57`, `scripts/test-run-report.sh:149`)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers serial runs and `--jobs 2` runs started in their own process group, outside any confinement wrapper. Under `--jobs`, GNU parallel puts each job in its own pgid, but parallel forwards the TERM, so the run still ended. Does not establish behaviour under bwrap (its pid namespace and session flags were not exercised). The Ctrl-C part rests on reading the code, not on sending SIGINT.

- **Probe B (TERM to bats alone):** bats died. The rest of the process group was still alive: `bats-exec-suite`, `bats-exec-file`, `bats-exec-test`, `sleep 40`. The lock was `held`, and `--resume` printed `another run-tests.sh run is in progress in this checkout` with rc 1. "--resume refuses until they end" holds.
- **Probe C (TERM to the pgid):** the runner exited 143, no group members were left, and the lock was `free`. The log survived with `passed …test_p1`, and the report printed "(stopped before its end)".
- **`--jobs 2` probe:** the parallel jobs had their own pgids (2659000, 2659001). After the pgid TERM, nothing was left in the session, the lock was free, and the log survived.

(The bullets above are paraphrased — no quote available because they summarise probe output captured in the Evidence files.)

Ctrl-C deletes the log because of this code:

```bash
# /usr/libexec/bats-core/bats-exec-suite:355-358
  if [[ -d "$BATS_RUN_LOGS_DIRECTORY" && -n "${BATS_INTERRUPTED:-}" ]]; then
    # aborting a test run with CTRL+C does not save the runlog file
    rm "$BATS_RUNLOG_FILE"
  fi
```

`BATS_INTERRUPTED` is set only by the INT trap (`bats-exec-suite:301`).

Commands: `timeout 200 bash $S/probe-kill.sh` (21:40:27Z, exit 0) and `timeout 120 bash $S/probe-jobs.sh` (21:40:42Z, exit 0), both with cwd as in Claim 1.

**Evidence:** `$S/probe-kill.out` (B, C), `$S/probe-jobs.out`, `/usr/libexec/bats-core/bats-exec-suite:301,355-358`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 3: "rerun the same line with `--resume` in place of `--all` (it appends to the same output file)"; "The run log under `.bats/` keeps each result as its test ends"

**Location:** `docs/working/questions.md:166-169`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the `>>` redirection in the quoted command and per-test log writes; does not establish anything about the host's wrapper.

The command is `scripts/confine-tests.sh -- scripts/run-tests.sh --all >> .bats/q429-run.out 2>&1; scripts/test-run-report.sh` (`docs/working/questions.md:169`), so swapping `--all` for `--resume` appends. Probe C's log held p1's line after a kill during p2, so results are written as each test ends (paraphrased — no quote available because this is probe output, `$S/probe-kill.out`).

**Evidence:** `docs/working/questions.md:169`, `$S/probe-kill.out`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 4: "two attempts each recorded about 1,200 of the 2,807 tests, with the same 23 failures …"

**Location:** `docs/working/questions.md:172`
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** Low
**Verification mode:** static
**Scope:** Covers nothing about the host runs; does not establish the counts or failure names.

This describes host runs whose logs are not in this container (paraphrased — no quote available because the subject is host state). For comparison, `test/` holds 2842 tests on main by the `@test` pattern. The 2,807 figure plausibly excludes report-gated suites, but that was not checked. Verifying it needs the host's `.bats/` run logs.

**Evidence:** `docs/working/questions.md:172`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 5: "Stop a stuck run by its process group, never with Ctrl-C …; `scripts/run-tests.sh --help` says how."

**Location:** `guides/test-hermeticity.md:144`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the help output containing the stop advice; its correctness is Claims 1-2.

`bash scripts/run-tests.sh --help | grep -n "pgid\|Ctrl-C\|leaf"` printed help lines 50-54, including `(kill -TERM -- -<pgid>; \`ps -o pgid= -p <bats pid>\`)`. The help prints the header from line 2 to the first empty line, `sed -n '2,/^$/…'` (`scripts/run-tests.sh:196`), and the header has none before line 155.

Command run in the worktree at 2026-12-08 ~21:45Z, exit 0. The output is quoted inline here; no file was captured.

**Evidence:** `scripts/run-tests.sh:50-57,196`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 6: "bats takes the first name of `ls -1r` in <dir>, whatever its suffix; this lists only *.log files, which is the same pick as long as the runner keeps <dir> to logs (its fold writes its temp file elsewhere). `sed -n 1p` reads all of its input …"

**Location:** `scripts/lib/run-log.sh:14-18`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers bats' pick and the fold's temp path; does not establish identical collation when the report runs in a different locale from bats (log names differ only in characters that both C and UTF-8 collation order the same way).

bats picks the previous log with `read … < <(ls -1r "$BATS_RUN_LOGS_DIRECTORY")` (`bats-exec-suite:227`). The fold's temp file is created by `mktemp "$REPO_ROOT/.bats/fold.XXXXXX"` (`scripts/run-tests.sh:332`), outside `.bats/.bats/run-logs`.

**Evidence:** `/usr/libexec/bats-core/bats-exec-suite:227`, `scripts/lib/run-log.sh:19-22`, `scripts/run-tests.sh:332`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 7a: "print <log> with each status-filtered line whose test has a result line in <prev> … replaced by that result line, printed once however often bats listed the test. A status-filtered line whose test has no result in <prev> is printed as it is, as often as it occurs. With no <prev> file, <log> as it is."

**Location:** `scripts/lib/run-log.sh:24-28`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a non-empty `<prev>` and a missing `<prev>`; does not cover an existing empty `<prev>` (Claim 7b).

The code:

```awk
# scripts/lib/run-log.sh:45-49
    /^status-filtered [a-z]+ / {
      t = $0; sub(/^status-filtered [a-z]+ /, "", t)
      if (t in r) { if (!(t in shown)) print r[t]; shown[t] = 1; next }
    }
    { print }
```

A missing `<prev>` takes the `cat -- "$log"` branch (`:36-39`). In `$S/probe-mode.out`, the folded log turned `status-filtered missed …test_a` into `passed …test_a`.

Command: `timeout 200 bash $S/probe-mode.sh`, exit 0, 21:44:37Z.

**Evidence:** `scripts/lib/run-log.sh:34-51`, `$S/probe-mode.out`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 7b: (same sentence, read for an existing but empty <prev>) "print <log> …"

**Location:** `scripts/lib/run-log.sh:24-28`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers an existing zero-byte `<prev>`, a state bats itself creates; does not establish how often this arises on the host.

The first-file test is `NR == FNR` (`scripts/lib/run-log.sh:41`). With an empty first file, it stays true for every line of `<log>`, so those lines go into `r[]` and nothing is printed.

The unit probe printed `folded lines: 0 (log has 2)`. End to end:

1. A `--failed` run with nothing to filter, killed during its first test, left `0 … 2026-12-08 21:42:34 UTC.log`.
2. A completed `--resume` wrote `failed …test_h1` and `failed …test_f2`.
3. The report then printed `Recorded 0 of 2 tests … (stopped before its end)`.

bats creates the empty file because `done >>"$BATS_RUNLOG_FILE"` opens the file even when the loop has no iterations (`bats-exec-suite:271-273`). The fix would be to treat an empty `<prev>` like a missing one (e.g. test `-s`), or to use an awk first-file test that does not rely on `NR == FNR`.

Command: `timeout 200 bash $S/probe-emptyprev.sh`, cwd worktree, exit 0, 2026-12-08T21:42:33Z.

**Evidence:** `scripts/lib/run-log.sh:36-50`, `/usr/libexec/bats-core/bats-exec-suite:271-273`, `$S/probe-emptyprev.out`
**Legibility-target:** for-author

---

## Claim 8a: "the last line wins for a test written twice … which the runner's --failed and --resume checks and the report both use"

**Location:** `scripts/lib/run-log.sh:53-58`
**Type:** Behavioral / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the overwrite in `r[]` and both call sites; does not cover the runner's file selection for `--failed`, which reads the log directly (Claim 27).

The overwrite is `($2 in want) { r[$2 "\t" $3] = $1 }` (`scripts/lib/run-log.sh:64`). The two callers are `results="$(run_log_results …)"` at `scripts/run-tests.sh:341` and `scripts/test-run-report.sh:74`.

**Evidence:** `scripts/lib/run-log.sh:59-67`, `scripts/run-tests.sh:341-343`, `scripts/test-run-report.sh:74-78`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 8b: "Its line count is the number of tests the run recorded"

**Location:** `scripts/lib/run-log.sh:55-56`
**Type:** Invariant
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Wrong whenever the last run's `prev-log` is an existing empty file (Claim 7b); holds otherwise, as the 39 passing tests show.

`run_log_results` pipes `run_log_folded "$log" "$prev"` (`:61`), so an empty prev yields 0 lines. In the probe, a log holding 2 results counted 0 (`results lines: 0`), and `--failed` refused with `recorded 0 of 2 tests`.

Command: as in Claim 7b.

**Evidence:** `scripts/lib/run-log.sh:59-67`, `$S/probe-emptyprev.out`
**Legibility-target:** for-author

---

## Claim 9: "The @test line bats 1.8.2's preprocessor recognises (BATS_TEST_PATTERN in bats-preprocess), and an ERE for grep with the same match."

**Location:** `scripts/lib/run-log.sh:69-72`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers BATS_TEST_PATTERN only, which is what the comment names; the second, comment-style pattern is Claim 10's residue.

`BATS_TEST_PATTERN="^[[:blank:]]*@test[[:blank:]]+(.*[^[:blank:]])[[:blank:]]+\{(.*)\$"` (`bats-preprocess:34`) is the same string as `RUN_LOG_TEST_RE` (`run-log.sh:71`). The ERE drops only the trailing `(.*)$`, which does not change what matches. Over all 155 `.bats` files, the grep counts equalled bats-preprocess's test counts in C.UTF-8 and in C.

Command: `LC_ALL=$L timeout 600 bash $S/probe-names.sh` for `L` in C.UTF-8 and C, exit 0, 21:41:03Z.

**Evidence:** `/usr/libexec/bats-core/bats-preprocess:34`, `scripts/lib/run-log.sh:71-72`, `$S/probe-names.out`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 10: "run_log_count … counted the way its preprocessor finds them" / run_log_names "found and named as bats' preprocessor does"

**Location:** `scripts/lib/run-log.sh:74-75,111-113`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Exact for `@test` syntax (0 differences over 3005 tests in 155 files, two locales); does not cover bats' second form, which these helpers miss.

The preprocessor matches `[[ "$line" =~ $BATS_TEST_PATTERN ]] || [[ "$line" =~ $BATS_TEST_PATTERN_COMMENT ]]` (`bats-preprocess` main loop). The second form is a function line ending in `# @test`, and the helpers match only the first. No file in the repo uses that form (`rg '\{[[:blank:]]+#[[:blank:]]*@test'` found nothing). A precise version would say "for `@test` lines (not bats' `fn() { # @test` form)".

**Evidence:** `/usr/libexec/bats-core/bats-preprocess:35,83`, `scripts/lib/run-log.sh:76-78,114-124`, `$S/probe-names.out`
**Legibility-target:** for-author

---

## Claim 11 (run_log_encode): "a copy of bats_encode_test_name in bats-preprocess … an em dash is -2014 … decoding a log name is not [exact]"

**Location:** `scripts/lib/run-log.sh:80-87`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers equivalence of the encoding for every test name in the repo, in two locales; does not establish names outside the repo.

A `diff` of the two function bodies shows only variable renames (`hex_code` → `hex`, `length` inlined) and `\'"$char"` → `"'$char"`, which are the same argument. run_log_names' encodings matched bats-preprocess's `bats_test_function` names for all 3005 tests, with 0 differing files in both C.UTF-8 and C. Test 37 (em dash, underscores) passes.

Commands: as in Claim 9, plus `timeout 600 bats test/scripts/run-tests.bats` (cwd worktree, rc=0, 21:39:58Z).

**Evidence:** `scripts/lib/run-log.sh:88-109`, `/usr/libexec/bats-core/bats-preprocess:4-32`, `$S/probe-names.out`, `$S/bats-run-tests.out`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 11a: --resume help: the stop advice

**Location:** `scripts/run-tests.sh:51-57`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Same as Claims 1-2.

The help text says "A TERM to the bats process alone ends only that process: the suite and the run lock live on, and --resume refuses until they end." (`:55-57`). Probe B observed exactly this.

**Evidence:** `$S/probe-kill.out`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 11b: --resume help: modes, exits, last-run validation

**Location:** `scripts/run-tests.sh:39-50`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers usage exits (2), no-run (1), all-recorded (0), removed-file warning, and the outside-test/ refusal; the list of exit-1 causes is not exhaustive (e.g. "none of the last run's files exists any more", `:377-380`).

These paths are at `:209-218`, `:315-318`, `:358-361` and `:365-376`. Tests 34-38 pass, and the A1 mutation fails test 38 (Claim 29).

**Evidence:** `scripts/run-tests.sh:209-223,313-383`, `$S/bats-run-tests.out`, `$S/probe-mut.out`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 11c: "A resumed run's log, once folded …, holds a result for every test bats ran, so --failed and a further --resume work from it as from an uninterrupted run."

**Location:** `scripts/run-tests.sh:48-50`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Wrong for a chain whose `prev-log` is an empty log (Claim 7b); holds in the tested chains (tests 32, 33).

After a completed `--resume` whose predecessor was an empty `--failed` log, the log held both results. `--failed` still exited 1 with `recorded 0 of 2 tests: it did not complete`, so it did not work from the log as it would from an uninterrupted run.

Command: as in Claim 7b.

**Evidence:** `scripts/run-tests.sh:341-348`, `$S/probe-emptyprev.out`
**Legibility-target:** for-author

---

## Claim 12: "Resumed logs" header — one-level fold, relies on logs never being pruned, "--failed refuses a log that still holds one", folding-outcome sentences

**Location:** `scripts/run-tests.sh:96-110`
**Type:** Behavioral / Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the on-disk fold and the `--failed` outcomes; the "holds a result for every test" sentence is about the file contents, which stay true even in Claim 7b's case, where only the counting breaks; does not cover bats runs outside this runner.

- **One level suffices:** the runner folds the newest log before recording `prev-log` and exec'ing bats (`:330-338` precede `:559`). A filtered run's predecessor was therefore folded before it started.
- **"For a log a --failed run wrote …":** for filter `failed`, bats carries `status-filtered failed` lines forward (`bats-exec-suite:247-248,271-273`), and the fold writes them as the prev's `passed` lines. Both forms are filtered alike.
- **"… for a resumed log it is what lets --failed see the earlier segment's failures at all":** bats ignores `status-filtered missed` under filter `failed` (`:250`), and the runner selects files only from `failed` lines (`:496`).

(The bullets above are paraphrased — no quote available because the invariant is inferred from several call sites in two files.)

Executed support: tests 32, 33 and 39 pass, and with the fold disabled at 5f42828d, tests 32 and 33 fail (Claim 31).

**Evidence:** `scripts/run-tests.sh:96-110,330-355,496,556-561`, `/usr/libexec/bats-core/bats-exec-suite:240-276`, `$S/probe-mut.out`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 13: test_file_path: "print <arg> … fully resolved, or say why it is not a test file and return 1 … --resume checks .bats/last-run's files with it too."

**Location:** `scripts/run-tests.sh:242-246`
**Type:** Behavioral / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the function and its two callers; does not establish TOCTOU behaviour.

The function runs `realpath -e`, checks the path is under `"$(realpath -e -- "$TEST_DIR")"/*`, and prints it (`:258-263`). Its callers are `:270` and `:371`.

**Evidence:** `scripts/run-tests.sh:247-264,270,371`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 14: "The temp file sits outside the log directory … The temp file is removed if the fold fails, and the folded log keeps the log's own mode (mktemp creates 0600)."

**Location:** `scripts/run-tests.sh:326-329`
**Type:** Behavioral / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers mode preservation and the absence of a leftover temp file after a successful fold (executed), and removal on a failing fold under `set -e` (static); does not cover removal when the runner is killed by a signal mid-fold (an EXIT trap does not run on an untrapped TERM). The comment does not claim that case.

The fold block:

```bash
# scripts/run-tests.sh:332-337
    fold_tmp="$(mktemp "$REPO_ROOT/.bats/fold.XXXXXX")"
    trap 'rm -f -- "$fold_tmp"' EXIT
    run_log_folded "$RUN_LOG_DIR/$last_log" "$RUN_LOG_DIR/$prev_log" > "$fold_tmp"
    chmod --reference="$RUN_LOG_DIR/$last_log" -- "$fold_tmp"
    mv -f -- "$fold_tmp" "$RUN_LOG_DIR/$last_log"
    trap - EXIT
```

After the fold, the log was still `644`, and `.bats/` held only `last-run lock run-log-anchor`.

Command: `timeout 200 bash $S/probe-mode.sh`, exit 0, 21:44:37Z.

**Evidence:** `scripts/run-tests.sh:330-338`, `$S/probe-mode.out`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 15: "an unresolved missed line may hide an earlier failure that --failed would then skip" (refusal)

**Location:** `scripts/run-tests.sh:349-355`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `status-filtered missed` lines only; unresolved `status-filtered failed` lines are not refused, which is consistent with the header (those stand for passes).

The refusal counts `grep -c $'^status-filtered missed\t' <<< "$results"` and exits 1 when the count is above 0. Test 39 passes, and it fails when the guard is mutated to `unresolved=0`.

**Evidence:** `scripts/run-tests.sh:351-355`, `$S/probe-mut.out`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 16: "Each must still pass the FILE check: last-run is a record, and a checkout copied with its .bats/ would otherwise run the original's suites as its own."

**Location:** `scripts/run-tests.sh:362-364`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the check and its test; does not cover a removed file that is a dangling symlink (it takes the "no longer exists" warning path).

The check is `path="$(test_file_path "$file")" || { … exit 1; }` (`:371-374`). Test 38 passes, and it fails with the guard removed.

**Evidence:** `scripts/run-tests.sh:365-376`, `$S/probe-mut.out`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 17: "It writes nothing and does not wait for the run lock; … tries the lock for an instant, so a run started in that instant can exit 1 with 'another run-tests.sh run is in progress'."

**Location:** `scripts/test-run-report.sh:14-19`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the report's own writes and lock use; does not establish atomicity of its reads (already an override-log row).

The probe is `[[ -f "$RUN_LOCK" ]] && command -v flock … && ! flock -n "$RUN_LOCK" true` (`:59-60`). The `-f` guard means flock never creates the file. The runner answers a contended lock with `flock -n 9` → `another run-tests.sh run is in progress in this checkout` and exit 1 (`run-tests.sh:298-300`). No redirection in the report writes to a file (paraphrased — no quote available because this is the absence of writes across the whole script).

**Evidence:** `scripts/test-run-report.sh:31-156`, `scripts/run-tests.sh:296-302`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 18: "A file's test total is counted from the file as it is now … so it runs no bats and no test code … a name no longer in the file shows in bats' encoding."

**Location:** `scripts/test-run-report.sh:21-26`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the count source and name fallback; the count shares Claim 10's comment-style gap.

The count is `total="$(run_log_count "$f")"` (`:110`), and the name falls back with `${name_of["$f"$'\t'"$id"]:-$id}` (`:143`). No `bats` invocation appears in the script.

**Evidence:** `scripts/test-run-report.sh:106-119,133-145`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 19: "Exit status: 0 when a report was printed, 1 when there is no recorded run, 2 for a bad argument."

**Location:** `scripts/test-run-report.sh:28-29`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three documented paths; under `set -e`, an unexpected command failure would also exit non-zero, which is not documented.

Observed: rc 0 after a run (`$S/probe-mode.out`); rc 2 and `Usage: scripts/test-run-report.sh` for `bogus` (same file); status 1 with `No recorded run` in test 34.

**Evidence:** `scripts/test-run-report.sh:38-50`, `$S/probe-mode.out`, `$S/bats-run-tests.out`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 20: hang_fixture: "second test parks in a sleep (pid in $T/sleep.pid) while $T/hang exists and passes otherwise, and whose third fails"

**Location:** `test/scripts/run-tests.bats:517-519`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the fixture text only.

h2 is `if [ -f "$BATS_TEST_DIRNAME/../hang" ]; then sleep 20 & echo $! > …/sleep.pid; wait; fi;`, which passes when `hang` is absent. h3 is `{ false; }`.

**Evidence:** `test/scripts/run-tests.bats:520-525`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 21: kill_hung_run: "The TERM goes to timeout, which passes it to the whole process group (a TERM to bats alone would leave the run and its lock)."

**Location:** `test/scripts/run-tests.bats:537-540`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers GNU timeout without `--foreground` in a non-interactive shell; the parenthetical is Claim 2B.

`runner_bg` starts `timeout -s TERM 60 …` (`:80-86`). The tests that use it pass with `[ "$rc" -eq 143 ]` followed by `wait_unlocked` (`:553-554`), and probe B confirms the parenthetical.

**Evidence:** `test/scripts/run-tests.bats:80-86,541-556`, `$S/bats-run-tests.out`, `$S/probe-kill.out`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 22: "Only the two failures re-run: the earlier segment's passes were folded in as passes, not left as bats' result-less status-filtered lines."

**Location:** `test/scripts/run-tests.bats:596-597`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the test's assertion and its dependence on the fold.

The test passes at HEAD. With `run_log_folded` replaced by `cat` at 5f42828d, it fails.

**Evidence:** `test/scripts/run-tests.bats:596-605`, `$S/probe-mut.out`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 23: "The resume hangs at h2 again and is killed: its log holds only bats' status-filtered lines for the three tests the first run recorded."

**Location:** `test/scripts/run-tests.bats:611-612`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers what bats writes for a `missed` run killed in its first runnable test; the test's own log was not dumped.

bats writes `status-filtered missed` for each recorded test before running any (`bats-exec-suite:262-268`). h2 is the first runnable test. The analogous probe log held only `status-filtered missed …test_a` (`$S/probe-mode.out`).

**Evidence:** `/usr/libexec/bats-core/bats-exec-suite:262-273`, `$S/probe-mode.out`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 24: test 38 comment "A record copied from another checkout: one file outside this test/, and a total the log does not reach" and test 39 comment "The killed run's log, the only record of alpha flaky's failure."

**Location:** `test/scripts/run-tests.bats:704-705,723`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both fixtures as written.

Test 38 sets `expected=2` and appends a path outside test/. In test 39, the resume log holds `alpha flaky` only as `status-filtered missed`, so deleting log 00:00:01 leaves 3 unresolved lines, which matches its assertion. Both tests pass.

**Evidence:** `test/scripts/run-tests.bats:697-739`, `$S/bats-run-tests.out`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 25: f4f3fe78 R1/R2: "A TERM to the bats process alone ends only that process; the suite, the hung test and the run lock live on, and --resume then refuses." / "The decoder garbled wide code points and bats' double-encoded '_'."

**Location:** `git:f4f3fe78` (commit body)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** R1 by probe B; R2 by reading 5f42828d's decoder.

For R1, see probe B (Claim 2). For R2, 5f42828d's `run_log_decode` decoded any `-XX` in printable ASCII, `if (c == "-" && (substr(s, 2, 2) in chr))` (`git show 5f42828d:scripts/lib/run-log.sh`):

- "-2014" became a space followed by "14".
- bats encodes "_" as "-2d5f", which became "-5f".

**Evidence:** `$S/probe-kill.out`, `git show 5f42828d:scripts/lib/run-log.sh`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 26: f4f3fe78: "Checked against bats-preprocess for all 2847 tests of the repo, in C.UTF-8 and C: 0 differences."

**Location:** `git:f4f3fe78` (commit body)
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** The 0-differences property holds and was re-run more widely; the count does not match the commit's own tree.

`test/` holds 2847 tests at 5f42828d but 2850 at f4f3fe78, after the fix round's 3 new tests, and the whole repo, `archive/` included, holds 3005. This re-run found 0 differences over all 3005 in both locales. The precise version would say "2850 tests under test/". This resembles prior patterns (hallucination-patterns.md lines 28 and 30: commit-message test counts).

**Evidence:** `$S/probe-names.out`; per-commit counts from `git ls-tree` + `grep -cE "$RUN_LOG_TEST_ERE"` (main 2842, 5f42828d 2847, f4f3fe78 2850)
**Legibility-target:** for-author

---

## Claim 27: f4f3fe78 A2: "run_log_results in lib/run-log.sh is the one reader of a run's results."

**Location:** `git:f4f3fe78` (commit body)
**Type:** Architectural
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** True for the counting (the second sentence); the runner still reads failed lines from the log itself when selecting files.

The runner selects files with `failed_files="$(sed -n 's/^failed //p' "$RUN_LOG_DIR/$last_log" | cut -f1 | sort -u)"` (`scripts/run-tests.sh:496`). Precise version: "the one counter of a run's results".

**Evidence:** `scripts/run-tests.sh:341,496`, `scripts/test-run-report.sh:74`
**Legibility-target:** for-author

---

## Claim 28: f4f3fe78: replaces "about 5 s" (measured 11-17 s)

**Location:** `git:f4f3fe78` (commit body)
**Type:** Performance
**Verdict:** Unverifiable
**Confidence:** Low
**Verification mode:** static
**Scope:** Covers nothing about the timing; the "runs no bats" half is Claim 18.

Timing per-file `bats --count` against the old report code would need the 5f42828d report run on a recorded full run on the same machine (paraphrased — no quote available because this is a measurement that was not reproduced).

**Evidence:** `git show 5f42828d:scripts/test-run-report.sh`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 29: f4f3fe78: "3 new tests … Mutation: with each of the two guards removed, its test fails."; "The fold removes its temp file on failure and keeps the log's mode."; "702 changed code lines"; "C8, C11, C12 and C13 are Won't-Fix, with override-log rows"

**Location:** `git:f4f3fe78` (commit body)
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each listed number and the mutation outcome.

- **3 new tests:** `git diff f4f3fe78~1 f4f3fe78 -- test/scripts/run-tests.bats | grep -c '^+@test'` gives 3.
- **Mutations:** with the A1 guard replaced by `path="$file"`, test 38 fails. With `unresolved=0`, test 39 fails. Unmutated controls pass.
- **Fold:** mode and temp file as in Claim 14.
- **702 lines:** `git diff --numstat main...HEAD` outside docs/ gives 659 insertions + 43 deletions = 702.
- **Won't-Fix rows:** they are at `docs/reviews/override-log.md:1088-1091`.

Command: `timeout 900 bash $S/probe-mut.sh`, cwd worktree, exit 0, 2026-12-08T21:44:07Z.

**Evidence:** `$S/probe-mut.out`, `docs/reviews/override-log.md:1088-1091`, `docs/reviews/code-review-rubric-2026-12-08-feat-test-run-resume.md:47,50-52`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 30: f4f3fe78: "the fast suite (2481 ok, --jobs 8) all pass"

**Location:** `git:f4f3fe78` (commit body)
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** Low
**Verification mode:** executed
**Scope:** A re-run in a `git archive` export could not reproduce the commit's environment, so it neither confirms nor refutes the 2481 count or "all pass"; it does show that no fast test failed for a reason tied to this branch's code.

Command: `timeout 900 scripts/run-tests.sh --fast --jobs 8`, run in a `git archive f4f3fe78` export under `$TMPDIR` (since removed). Started 2026-12-08T21:41:55Z; rc=1. Result: `1..2435`, 2433 ok, 2 not ok:

- `merge check: the registry is append-only against the default branch's copy …`
- `stamp: reports and every sidecar the suites read are tracked, not gitignored`

Both depend on git state that an archive export lacks (no `.git`). The export also gated out 2 report suites (`skills/code-review-format.bats`, `skills/draft-review-format.bats`) whose generated reports are not tracked, which plausibly accounts for the 46-test gap to 2481. Neither failure touches run-tests.sh or run-log.sh (paraphrased — no quote available because this summarises captured runner output). Verifying the claim needs a fast run in a real checkout of f4f3fe78 that has the untracked reports.

**Evidence:** `$S/fast.ts`, `$S/fast-run.out`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 31: 5f42828d: "Tests: 5 new … Mutation check: with the fold disabled, the two fold tests fail."

**Location:** `git:5f42828d` (commit body)
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers 5f42828d's own tree.

5f42828d adds 5 `+@test` lines. With `run_log_folded` replaced by `cat -- "$1"`, tests 1-2 of `--filter resume` fail and 3-5 pass.

Command: as in Claim 29.

**Evidence:** `$S/probe-mut.out`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 32: 5f42828d Notes: "Test names decode only two-digit ASCII escapes, so a non-ASCII character shows encoded."

**Location:** `git:5f42828d` (commit body)
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Scope:** Historical; the decoder was replaced in f4f3fe78, whose own R2 corrects this. Low priority.

The decoder turned the "-20" of "-2014" into a space, so an em dash showed as " 14", which is garbled, not encoded (Claim 25). The separate "--failed would re-run every earlier pass" sentence is already an override-log row (row 26) and is not re-filed.

**Evidence:** `git show 5f42828d:scripts/lib/run-log.sh`
**Legibility-target:** for-author

---

## Claims Requiring Attention

### Incorrect
- **Claim 7b** (`scripts/lib/run-log.sh:24-28`): when `<prev>` is an existing empty file (bats creates one for a filtered run killed before its first test ends), `NR == FNR` swallows `<log>` and nothing is printed. Treat an empty prev as missing.
- **Claim 8b** (`scripts/lib/run-log.sh:55-56`): the line count is 0 in that case, so the report prints "Recorded 0 of N" for a complete run.
- **Claim 11c** (`scripts/run-tests.sh:48-50`): in that chain, `--failed` refuses a complete resumed log ("recorded 0 of 2").
- **Claim 32** (`git:5f42828d`): the old decoder garbled non-ASCII names rather than showing them encoded (historical, superseded).

### Mostly Accurate
- **Claim 10** (`scripts/lib/run-log.sh:74-75,111-113`): the helpers match only `@test` lines, not bats' `fn() { # @test` form. Exact for this repo.
- **Claim 26** (`git:f4f3fe78`): "2847 tests" is the pre-fix-round count; f4f3fe78 has 2850 under test/ (3005 repo-wide). 0 differences holds.
- **Claim 27** (`git:f4f3fe78`): run_log_results is the one *counter*; `--failed` file selection still reads the log directly (`scripts/run-tests.sh:496`).

### Unverifiable
- **Claim 4** (`docs/working/questions.md:172`): host-run results; needs the host's logs.
- **Claim 28** (`git:f4f3fe78`): the 11-17 s timing; needs the old report timed on a full run.
- **Claim 30** (`git:f4f3fe78`): the export re-run gave 2433/2435 ok, with 2 git-state failures and 2 suites gated out; confirming 2481 needs a real checkout that has the untracked reports.

## Goal-Alignment Note

- **Success criterion (verbatim):** A markdown report saved to /workspace/.worktrees/wt-test-run-resume/docs/reviews/code-fact-check-report-r3.md, structured per the code-fact-check skill, with `Commit: fea67298` as its first line.
- **Answered:** All six claim groups in the brief were checked, most by execution. The stop-a-stuck-run advice holds in all its parts, serially and under `--jobs`. The encoder and @test pattern show 0 differences over 3005 tests. Both mutation claims and the fold-disabled claim reproduce. The 702-line count and the override rows check out. One new defect, introduced into the counting path by the fix round, was found and reproduced: an empty prev log makes the fold print nothing.
- **Out of scope:** behaviour under bwrap/unshare confinement (not available here); updating hallucination-patterns.md (the brief forbids editing other files, and no Incorrect verdict here is a fabrication).
- **Escalate:** Claims 7b/8b/11c are a real miscount on a reachable path: a `--failed` run with nothing to filter, killed before its first test ends, then finished with `--resume`. The orchestrator should decide whether it is a fix-before-merge item.
- **Questions/Decisions:** none. Claim 30 stays Unverifiable because the export lacks `.git` and the untracked reports; all probes have finished and their temp dirs are removed.
