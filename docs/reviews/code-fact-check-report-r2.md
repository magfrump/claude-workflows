Commit: fea67298

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-test-run-resume (branch feat/test-run-resume)
**Scope:** branch diff `git diff main...HEAD` at fea67298 (docs/reviews excluded), plus commit messages of f4f3fe78 and 5f42828d; final confirming pass, Stage 1 replicate r2
**Checked:** 2026-12-08
**Total claims checked:** 40
**Summary:** 30 verified, 6 mostly accurate, 0 stale, 1 incorrect, 3 unverifiable

Hallucination-pattern log read first (`docs/reviews/hallucination-patterns.md`). One match: Claim 37 (a test tally in a commit message that the tree does not hold) resembles the logged patterns "All 85 tests across the code-review suites pass claimed in commit 59ca38f … but the suites hold 97" and "mode1-equiv 33 claimed in commit 37c5ea9's test tally but … holds 25". No other claim matches a logged pattern.

Execution provenance (all runs, cwd and timestamps given per claim). Scratch dir: `/home/node/.claude/jobs/34c110b8/tmp/code-fact-check-report-r2/` (below: `$S`). Captured output is in `$S/exec-logs/`. Probe scripts: `$S/probe_names.sh`, `$S/probe_signals.sh`, `$S/probe_sigint.sh`, `$S/shim/bats` (a counting shim: passes `--count` to the real bats, otherwise prints how many tests the runner would have run). Every probe ran under `timeout` in a `mktemp -d` copy. `ps` afterwards showed no probe process left.

---

## Claim 1: "[1] waive to ~650 at the first review (491 lines with two reds open), raised to ~720 after the fix round (702 lines)."

**Location:** `docs/working/questions-archive.md:13312`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the 491 (5f42828d) and 702 (f4f3fe78 and fea67298) counts under the size-gate command in `workflows/pr-prep.md` step 1a. Does not establish what the owner answered, which is a record of the owner's words.

The count uses step 1a's own command:

```bash
# workflows/pr-prep.md:90
git diff --numstat "$BASE"...HEAD -- ':(top)' ':(top,exclude)docs/' ':(top,exclude)runs/' ':(top,exclude,glob)test/skills/*/output/**' | awk '{ n += $1 + $2 } END { print n+0 }'
```

With HEAD replaced by each revision, run in cwd `/workspace/.worktrees/wt-test-run-resume` at 2026-12-08T21:46Z, exit 0, the output is `5f42828d 491`, `f4f3fe78 702` and `fea67298 702`. The output was read inline and was not captured to a file. It can be reproduced with the command above.

**Evidence:** `workflows/pr-prep.md:87-91`, `docs/working/questions-archive.md:13312`

---

## Claim 2: "kill that test's own process, the leaf under `bats-exec-test` in `ps -ef --forest`: bats records it failed and goes on"

**Location:** `docs/working/questions.md:166` (same advice at `scripts/run-tests.sh:52-54` and `scripts/test-run-report.sh:149`)
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a test hung in a foreground command (the leaf is a child of `bats-exec-test`; killing it makes the test fail and the run go on). Does not establish the outcome when the hung leaf runs in the background behind a `wait`, inside `run`, or under `|| true`. In those cases the test can pass.

The process layout is as described: the test body runs in the `bats-exec-test` process and the hung command is its child. The forest from `$S/exec-logs/signals-leaf.txt` shows:

```
2680986 2680900 bash /usr/libexec/bats-core/bats-exec-test --dummy-flag …/test/h.bats test_h2 2 2 1
2680992 2680900 sleep 30
```

Killing a foreground leaf (`@test "h2" { …; sleep 30; }`) gives `not ok 2 h2 … failed with status 143`, then `ok 3 h3`, a log of `passed/failed/passed`, and the lock free afterwards. That matches the claim.

The qualifier is missing, though. With the leaf behind a bare `wait` (`sleep 30 & …; wait`, the form this branch's own `hang_fixture` uses), killing it gives `ok 2 h2` and the log records `passed`, because a bare `wait` returns 0 (`$S/exec-logs/signals-leafwait.txt`). A precise version would be: "bats records the test with whatever result the killed command's failure gives it; usually failed".

**Evidence:** `$S/exec-logs/signals-leaf.txt`, `$S/exec-logs/signals-leafwait.txt`. Command: `timeout 120 $S/probe_signals.sh /workspace/.worktrees/wt-test-run-resume leaf|leafwait`, cwd `$S`, 2026-12-08T21:41:42Z, exit 0 for both. `/usr/libexec/bats-core/bats-exec-test:186`

---

## Claim 3a: "To stop the whole run, TERM its process group: `kill -TERM -- -<pgid>`, with the pgid from `ps -o pgid= -p <bats pid>`" (stops the run, releases the lock, the log survives), for an unconfined run

**Location:** `docs/working/questions.md:166` (also `scripts/run-tests.sh:54-55`, `scripts/test-run-report.sh:149`)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `scripts/run-tests.sh` run directly, as a process-group leader: every process ends, `.bats/lock` is free, and the log keeps every result written so far. Does not establish behaviour under `scripts/confine-tests.sh` (Claim 3b), or for a test that starts processes in another process group.

`$S/exec-logs/signals-pgid.txt` shows `TERM pgid 2687415`, then `timeout/run rc=143` and `LOCK after: free`. The log keeps `passed …/h.bats	test_h1`. The report then says `Recorded 1 of 3 tests … (stopped before its end)` and names `--resume` as the next step. bats deletes its log only on SIGINT:

```bash
# /usr/libexec/bats-core/bats-exec-suite:355-358
  if [[ -d "$BATS_RUN_LOGS_DIRECTORY" && -n "${BATS_INTERRUPTED:-}" ]]; then
    # aborting a test run with CTRL+C does not save the runlog file
    rm "$BATS_RUNLOG_FILE"
  fi
```

(excerpt ends :358; enclosing bats_suite_exit_trap continues to :360 — read)

**Evidence:** `$S/exec-logs/signals-pgid.txt`. Command: `timeout 120 $S/probe_signals.sh … pgid`, cwd `$S`, 2026-12-08T21:41:56Z, exit 0. `/usr/libexec/bats-core/bats-exec-suite:331-360`

---

## Claim 3b: the same process-group advice for Q-429's run, which goes through `scripts/confine-tests.sh` (bwrap `--unshare-pid` or `unshare -rn`)

**Location:** `docs/working/questions.md:166-169`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers only whether `confine-tests.sh` changes the process group. Does not establish whether a TERM from the host ends bwrap's PID-namespace init and so frees the lock, because that was not executed.

`confine-tests.sh` passes no `--new-session`, so the job keeps the caller's process group:

```bash
# scripts/confine-tests.sh:253-263
  exec bwrap \
    --ro-bind / / \
    --dev /dev \
    --proc /proc \
    --tmpfs /tmp \
    --setenv TMPDIR /tmp \
    --bind "$PWD" "$PWD" \
    --unshare-net \
    --unshare-pid \
    --die-with-parent \
    --chdir "$PWD" \
```

(excerpt ends :263; the exec continues to :264 `-- "${cmd[@]}"` — read)

Under `--unshare-pid`, though, bwrap runs a PID-1 init inside the namespace. Whether a host TERM to the process group ends every holder of fd 9 (the lock) has to be executed to know. Blocker: this container has no working bwrap or `unshare -rn`, which is the reason Q-429 is a host run in the first place (`docs/working/questions.md:163`).

**Evidence:** `scripts/confine-tests.sh:253-264,285-292`, `docs/working/questions.md:163-169`

---

## Claim 4: "A TERM to the bats process alone leaves the run and its lock alive." / "ends only that process: the suite and the run lock live on, and --resume refuses until they end"

**Location:** `docs/working/questions.md:166` (also `scripts/run-tests.sh:55-57`, `scripts/test-run-report.sh:149`)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that the top `bats` process dies while bats-exec-suite, bats-exec-file, bats-exec-test and the leaf live on with `.bats/lock` held, and that the runner refuses while the lock is held. Does not establish that the surviving run still works: bats' EXIT trap removes `BATS_RUN_TMPDIR`, and the survivors then fail to write their output files.

`$S/exec-logs/signals-batsonly.txt` shows `TERM to bats pid 2685421 only`. The group listing afterwards still has `bats-exec-suite`, `bats-exec-file`, `bats-exec-test` and `sleep 30`, and the probe prints `LOCK: held`. The run also printed `bats-exec-suite: line 368: …/bats-run-HEmwE9/suite.out: No such file or directory`, because bats' main process runs its EXIT trap:

```bash
# /usr/libexec/bats-core/bats:310
trap bats_exit_trap EXIT
```

`bats_exit_trap` does `rm -rf "$BATS_RUN_TMPDIR"` (`/usr/libexec/bats-core/bats:304`). The refusal comes from the runner's lock check:

```bash
# scripts/run-tests.sh:298-301
  if ! flock -n 9; then
    echo "another run-tests.sh run is in progress in this checkout" >&2
    exit 1
  fi
```

The first attempt at this probe signalled `timeout`'s pid rather than bats'. That attempt only confirms Claim 30, and the rerun above is the evidence for this claim.

**Evidence:** `$S/exec-logs/signals-batsonly.txt`. Command: `timeout 120 $S/probe_signals.sh … batsonly`, cwd `$S`, 2026-12-08T21:41:55Z, exit 0. `/usr/libexec/bats-core/bats:291-310,454-466`

---

## Claim 5: "Never Ctrl-C, which makes bats delete the log."

**Location:** `docs/working/questions.md:166` (also `guides/test-hermeticity.md:144`, `scripts/run-tests.sh:51`, `scripts/test-run-report.sh:149`)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a SIGINT sent to the run's process group (what Ctrl-C does). Does not establish a SIGINT that reaches only some of the processes.

A SIGINT to the group, sent from Python with SIGINT reset to its default disposition, gives `log files before INT: ['2026-12-08 21:50:43 UTC.log']` and then `log files after INT:` (empty), plus `# Received SIGINT, aborting ...`. bats-exec-suite:355-358 deletes the file, as quoted in Claim 3a.

**Evidence:** `$S/exec-logs/sigint.txt`. Command: `timeout 90 $S/probe_sigint.sh /workspace/.worktrees/wt-test-run-resume`, cwd `$S`, 2026-12-08T21:50:43Z, exit 0.

---

## Claim 6: "If it stops partway, rerun the same line with `--resume` in place of `--all` (it appends to the same output file)."

**Location:** `docs/working/questions.md:166-169`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the redirection in the command and that `--resume` takes no category flag. Does not establish that the confined resume itself works on the host.

The command is `scripts/confine-tests.sh -- scripts/run-tests.sh --all >> .bats/q429-run.out 2>&1; scripts/test-run-report.sh` (`docs/working/questions.md:169`). `>>` appends. Swapping `--all` for `--resume` is the required form, because `--resume` refuses a category flag:

```bash
# scripts/run-tests.sh:214-218
if [[ "$resume" == true ]] && { [[ "$category_set" == true ]] || [[ ${#requested[@]} -gt 0 ]]; }; then
  echo "--resume runs the rest of the last run's own selection and takes no --fast/--slow/--all or FILE" >&2
  usage
  exit 2
fi
```

**Evidence:** `docs/working/questions.md:169`, `scripts/run-tests.sh:214-218`

---

## Claim 7: "two attempts each recorded about 1,200 of the 2,807 tests, with the same 23 failures …"

**Location:** `docs/working/questions.md:172`
**Type:** Configuration
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers nothing about the host run's results. Notes only that 2,807 is not this tree's count.

These figures come from the owner's host runs, and those logs are not in this sandbox. As a cross-check, `bats --count` over every `test/**/*.bats` gives 2842 on main (0da91d33) and 2850 at HEAD. Neither is 2,807. The host checkout at the time of the run may have differed. Command: `bats --count $(find test -name '*.bats' | sort)` in an archive copy of main (`$S/rev-main.*`), 2026-12-08T21:47Z, exit 0. Its output (`2842`) was read inline. Verifying the claim needs the host's `.bats/.bats/run-logs/`.

**Evidence:** `docs/working/questions.md:172`

---

## Claim 8: "`scripts/test-run-report.sh` reports the results so far from the run log … and `scripts/run-tests.sh --resume` (under the same wrapper) runs only the tests a stopped run left without a result. … `scripts/run-tests.sh --help` says how."

**Location:** `guides/test-hermeticity.md:144`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the report's and `--resume`'s behaviour as the branch's tests run them (39/39 pass), and that `--help` prints the stop advice. Does not establish behaviour under the confinement wrapper (Claim 3b).

`--help` prints the header from line 2 up to the first blank line:

```bash
# scripts/run-tests.sh:195-198
    -h|--help)
      sed -n '2,/^$/{ s/^# //; s/^#$//; p }' "$0"
      exit 0
      ;;
```

That range includes the stop advice at lines 51-57. `--resume` hands bats `--filter-status missed` (`scripts/run-tests.sh:531`). The full `test/scripts/run-tests.bats` passes in a temp copy with `1..39`, 39 ok, exit 0.

**Evidence:** `$S/exec-logs/bats-run-tests.txt`. Command: `timeout 900 bats test/scripts/run-tests.bats`, cwd `$S/wt-copy.*` (a `git archive HEAD` copy), 2026-12-08T21:42Z, rc=0.

---

## Claim 9: "A log line is "<state> <absolute file>\t<encoded test name>", <state> being passed, failed, or "status-filtered <filter>": a test a --filter-status run … did not run because of its result in the log before, or one bats carried over from that log's own status-filtered lines for the same filter."

**Location:** `scripts/lib/run-log.sh:8-12`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers bats 1.8.2's writers of run-log lines. Does not establish other bats versions.

```bash
# /usr/libexec/bats-core/bats-exec-test:186
    printf "%s %s\t%s\n" "$state" "$BATS_TEST_FILENAME" "$BATS_TEST_NAME" >>"$BATS_RUNLOG_FILE"
```

```bash
# /usr/libexec/bats-core/bats-exec-suite:262-275
    for line in "${all_tests[@]}"; do
      if bats_filter_test_by_status "$line" && ! bats_binary_search "$line" last_filtered_tests; then
        printf "%s\n" "$line"
        filtered_tests+=("$line")
      else
        printf "status-filtered %s %s\n" "$filter_status" "$line" >>"$BATS_RUNLOG_FILE"
      fi
    done >"$TESTS_LIST_FILE"

    # save filtered tests to exclude them again in next round
    for test_line in "${last_filtered_tests[@]}"; do
      printf "status-filtered %s %s\n" "$filter_status" "$test_line"
    done >>"$BATS_RUNLOG_FILE"
```

(excerpt ends :275; the enclosing `if [[ -n "$filter_status" ]]` block continues to :282 — read)

**Evidence:** `/usr/libexec/bats-core/bats-exec-test:186`, `/usr/libexec/bats-core/bats-exec-suite:202-282`

---

## Claim 10: "bats takes the first name of `ls -1r` in <dir>, whatever its suffix; this lists only *.log files, which is the same pick as long as the runner keeps <dir> to logs (its fold writes its temp file elsewhere). `sed -n 1p` reads all of its input, so a long listing cannot SIGPIPE sort under pipefail."

**Location:** `scripts/lib/run-log.sh:14-18`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers bats' pick, the fold's temp-file location and the SIGPIPE reasoning. Does not establish an identical pick for dot-named `*.log` files (which `find` lists and `ls` hides), or for listings sorted under different collation locales.

```bash
# /usr/libexec/bats-core/bats-exec-suite:227
  if IFS='' read -d $'\n' -r BATS_PREVIOUS_RUNLOG_FILE < <(ls -1r "$BATS_RUN_LOGS_DIRECTORY"); then
```

```bash
# scripts/run-tests.sh:332
    fold_tmp="$(mktemp "$REPO_ROOT/.bats/fold.XXXXXX")"
```

The temp file is in `.bats/`, not `.bats/.bats/run-logs/`. `sed -n 1p` prints the first line and keeps reading to EOF, so `sort` never writes to a closed pipe.

**Evidence:** `scripts/lib/run-log.sh:19-22`, `scripts/run-tests.sh:325-338`, `/usr/libexec/bats-core/bats-exec-suite:227-232`

---

## Claim 11: "replaced by that result line, printed once however often bats listed the test. A status-filtered line whose test has no result in <prev> is printed as it is, as often as it occurs. With no <prev> file, <log> as it is."

**Location:** `scripts/lib/run-log.sh:24-28`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the awk program's three branches. Does not establish what happens when `<prev>` holds two result lines for one test (the last one is kept, `r[t] = $0`).

```awk
# scripts/lib/run-log.sh:40-50
  awk '
    NR == FNR {
      if ($0 ~ /^(passed|failed) /) { t = $0; sub(/^[a-z]+ /, "", t); r[t] = $0 }
      next
    }
    /^status-filtered [a-z]+ / {
      t = $0; sub(/^status-filtered [a-z]+ /, "", t)
      if (t in r) { if (!(t in shown)) print r[t]; shown[t] = 1; next }
    }
    { print }
  ' "$prev" "$log"
```

A resolved line is printed once, guarded by `shown`. An unresolved line falls through to `{ print }` every time it occurs. With no `<prev>` file the function runs `cat -- "$log"` (`:36-39`).

**Evidence:** `scripts/lib/run-log.sh:34-51`

---

## Claim 12: "bats' status-filtered line keeps only the filter, not the result, so a resumed run's log alone cannot say which earlier tests failed, and bats' own --filter-status failed would count every one of them as not passed."

**Location:** `scripts/lib/run-log.sh:30-33`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers bats' `failed` filter reading a log of `status-filtered missed` lines. Does not establish the runner's own file selection, which reads only `failed` lines (`scripts/run-tests.sh:496`).

```bash
# /usr/libexec/bats-core/bats-exec-suite:204-208
  failed)
    bats_filter_test_by_status() { # <line>
      ! bats_binary_search "$1" "passed_tests"
    }
    ;;
```

```bash
# /usr/libexec/bats-core/bats-exec-suite:250-253
      "status-filtered $filter_status"*) # pick up tests that were filtered in the last round for the same status
        last_filtered_tests+=("${line#status-filtered "$filter_status" }")
        ;;
      "status-filtered "*) # ignore other status-filtered lines
```

(excerpt ends :253; the case continues to :258 — read)

A `status-filtered missed` line is ignored under `--filter-status failed`. The test is then not in `passed_tests`, so it counts as not passed.

**Evidence:** `/usr/libexec/bats-core/bats-exec-suite:202-260`

---

## Claim 13: "one line per test of the files <last-run> lists … the last line wins for a test written twice. Its line count is the number of tests the run recorded, which the runner's --failed and --resume checks and the report both use."

**Location:** `scripts/lib/run-log.sh:53-58`
**Type:** Behavioral / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the dedup rule, the `FNR > 2` skip of last-run's two header lines, and both call sites. Does not establish that the runner's `--failed` file selection uses it: that selection reads the folded raw log (`scripts/run-tests.sh:496`).

```awk
# scripts/lib/run-log.sh:63-65
    awk -F'\t' 'NR == FNR { if (FNR > 2) want[$0] = 1; next }
                ($2 in want) { r[$2 "\t" $3] = $1 }
                END { for (k in r) print r[k] "\t" k }' "$last_run" - |
```

The callers are `results="$(run_log_results "$RUN_LOG_DIR/$last_log" "$RUN_LOG_DIR/$prev_log" "$LAST_RUN")"` at `scripts/run-tests.sh:341` and the same call at `scripts/test-run-report.sh:74`. Both take `recorded` from `wc -l` of the result (`scripts/run-tests.sh:342-343`, `scripts/test-run-report.sh:77-78`).

**Evidence:** `scripts/lib/run-log.sh:59-67`, `scripts/run-tests.sh:339-343,496`, `scripts/test-run-report.sh:74-78`

---

## Claim 14: "The @test line bats 1.8.2's preprocessor recognises (BATS_TEST_PATTERN in bats-preprocess), and an ERE for grep with the same match."

**Location:** `scripts/lib/run-log.sh:69-72`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers RUN_LOG_TEST_RE against BATS_TEST_PATTERN (identical text) and the ERE against both on every test file in the repo (138 files, 0 differences) and on synthetic files. Does not establish equivalence on lines with an invalid UTF-8 byte after the `{` in a UTF-8 locale, where they differ.

`RUN_LOG_TEST_RE` is identical to `BATS_TEST_PATTERN="^[[:blank:]]*@test[[:blank:]]+(.*[^[:blank:]])[[:blank:]]+\{(.*)\$"` (`/usr/libexec/bats-core/bats-preprocess:35`). The ERE drops the trailing `(.*)$`. That only looks harmless: in a UTF-8 locale, `.` does not match an invalid byte. For a synthetic line `@test "bad tail" { echo \xff; }`, `run_log_count` gives 2 under C.UTF-8 while `bats --count` gives 1. Under C both give 2 (`$S/exec-logs/synth2.txt`). The precise version would be: "the same match, except a line whose text after `{` is not valid in the locale's encoding".

**Evidence:** `$S/exec-logs/synth2.txt`. Command: an inline `bash -c 'source …/run-log.sh; run_log_count …; bats --count …'` under `LC_ALL=C.UTF-8` and `LC_ALL=C`, cwd `$S`, 2026-12-08T21:41Z, exit 0. Also `$S/exec-logs/names-C.UTF-8.txt` and `$S/exec-logs/names-C.txt`.

---

## Claim 15: "run_log_count <file>: how many tests bats finds in a .bats file, counted the way its preprocessor finds them"

**Location:** `scripts/lib/run-log.sh:74-75`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every `.bats` file in the repo today (`run_log_count` equals `bats --count` for all 138 files, total 2850, in C.UTF-8 and C). Does not establish files that define a test in bats' second, function-comment form, which it misses.

bats' preprocessor matches two patterns:

```bash
# /usr/libexec/bats-core/bats-preprocess:91
    if [[ "$line" =~ $BATS_TEST_PATTERN ]] || [[ "$line" =~ $BATS_TEST_PATTERN_COMMENT ]]; then
```

(excerpt ends :91; the loop body continues to :103 — read)

A synthetic file holding `my_fn() { # @test` plus three `@test` lines gives `count=3` but `bats_count=4`. `run_log_names` also omits `test_my-2d5ffn` (`$S/exec-logs/synth.txt`). No file in the repo uses that form today: the probe found 0 differences, and `grep -rlE '\{[[:blank:]]+#[[:blank:]]*@test' test` finds nothing. The invalid-UTF-8 divergence of Claim 14 applies too.

**Evidence:** `$S/exec-logs/names-C.UTF-8.txt` and `names-C.txt`. Command: `timeout 600 $S/probe_names.sh /workspace/.worktrees/wt-test-run-resume <locale>`, cwd `$S`, 2026-12-08T21:40:26Z and 21:40:46Z, rc=0. Output: `files=138 bats_count_total=2850 count_diff_files=0 name_diff_files=0`. Also `$S/exec-logs/synth.txt`.

---

## Claim 16: "a copy of bats_encode_test_name in bats-preprocess. A name of only alphanumerics, spaces, "_" and "-" writes "_" as -5f, then "-" as -2d (so "_" ends up -2d5f), then " " as "_". … an em dash is -2014."

**Location:** `scripts/lib/run-log.sh:80-87`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the function body against bats 1.8.2's (same statements apart from local names), every test name in the repo in two locales, and the em-dash and underscore fixtures. Does not establish other bats versions.

The bodies match statement for statement: compare `scripts/lib/run-log.sh:89-108` with `/usr/libexec/bats-core/bats-preprocess:4-31`. The only difference is the spelling `"'$char"` against `\'"$char"`, and both pass `'<char>` to printf. The probe compared `run_log_names` output with bats-preprocess's `bats_test_function` names for all 138 files: `name_diff_files=0` in both locales. The synthetic `a_b` encodes as `test_a-2d5fb` on both sides (`$S/exec-logs/synth.txt`). The test "test-run-report.sh names failed tests exactly, non-ASCII and underscores included" passes (`$S/exec-logs/bats-run-tests.txt`).

**Evidence:** `$S/exec-logs/names-*.txt`, `$S/exec-logs/synth.txt`, `$S/exec-logs/bats-run-tests.txt` (provenance as in Claims 8 and 15)

---

## Claim 17: "run_log_names <file>: print "<encoded name>\t<name>" for each test of a .bats file, found and named as bats' preprocessor does (quotes around the name stripped, CRs dropped)."

**Location:** `scripts/lib/run-log.sh:111-113`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `@test`-form tests: quote stripping, CR removal and naming match bats exactly (0 differences repo-wide, plus the CRLF and single-quote synthetic cases). Does not establish function-comment-form tests, which it skips (see Claim 15).

```bash
# scripts/lib/run-log.sh:116-122
  while IFS= read -r line || [[ -n "$line" ]]; do
    line="${line//$'\r'/}"
    [[ "$line" =~ $RUN_LOG_TEST_RE ]] || continue
    name="${BASH_REMATCH[1]#[\'\"]}"
    name="${name%[\'\"]}"
    run_log_encode "$name" encoded
    printf '%s\t%s\n' "$encoded" "$name"
```

(excerpt ends :122; enclosing run_log_names continues to :124 — read)

The synthetic CRLF line gives `test_crlf_case	crlf case` and `'single q'` gives `test_single_q`, both equal to bats. `my_fn() { # @test` is missing.

**Evidence:** `$S/exec-logs/synth.txt`, `/usr/libexec/bats-core/bats-preprocess:86-103`

---

## Claim 18: --resume help: "run, in the files it selected, only the tests its log holds no result for (bats --filter-status missed). Like --failed it takes no category flag and no FILE, and combines with --jobs; it cannot be combined with --failed (exit 2). Exits 1 when no run is recorded or the last run left no log of its own; 0 with a message when the last run recorded every test. A file .bats/last-run names must still be a .bats file under test/ (else exit 1); one since removed is left out with a warning."

**Location:** `scripts/run-tests.sh:39-50`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each stated exit and selection rule as code and as the branch's tests exercise them. Does not establish `--resume --jobs N` with N>1 (no test runs it; statically, nothing in the `--resume` path removes the `--jobs` handling at `:536-550`). The exit-1 list is not exhaustive: the run also exits 1 when every listed file is gone (`:377-380`).

The code paths are `:209-213` (combined with `--failed`, exit 2), `:214-218` (category or FILE, exit 2), `:315-323` (no run, or no log of its own, exit 1), `:358-361` (all recorded, exit 0), `:365-376` (removed file left out with a WARNING, failing file exits 1) and `:531` (`--filter-status missed`). The six `--resume` tests and the refusal test pass (`$S/exec-logs/bats-run-tests.txt`, 39/39).

**Evidence:** `scripts/run-tests.sh:209-226,313-383,531`, `$S/exec-logs/bats-run-tests.txt` (provenance as in Claim 8)

---

## Claim 19: "That log was folded in turn before its own successor started, so one level always suffices, and a chain of resumes ends, once its last log is folded, in a log that holds a result for every test bats ran (none for a file whose setup_file failed or that did not parse)."

**Location:** `scripts/run-tests.sh:100-104`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers chains in which every `--failed`/`--resume` run went through this runner. Each such run folds the newest log (its own prev-log) before bats starts, as Claim 22 shows. The verdict includes a two-level chain (a killed run, then a killed resume, then a resume), which passes. Does not establish chains in which a filtered log was written by bats directly, or chains with a missing log (Claims 20 and 21 cover those).

Each filter run folds before it execs bats:

```bash
# scripts/run-tests.sh:330-338
  if [[ -n "$prev_log" && -f "$RUN_LOG_DIR/$prev_log" ]] &&
     grep -q '^status-filtered ' "$RUN_LOG_DIR/$last_log"; then
    fold_tmp="$(mktemp "$REPO_ROOT/.bats/fold.XXXXXX")"
    trap 'rm -f -- "$fold_tmp"' EXIT
    run_log_folded "$RUN_LOG_DIR/$last_log" "$RUN_LOG_DIR/$prev_log" > "$fold_tmp"
    chmod --reference="$RUN_LOG_DIR/$last_log" -- "$fold_tmp"
    mv -f -- "$fold_tmp" "$RUN_LOG_DIR/$last_log"
    trap - EXIT
  fi
```

The newest log, which this run folds, is the one bats will read as its previous log, so every filtered log is folded before a filtered successor reads it. The test "--resume of a killed resume finishes the run with every earlier result kept" passes.

**Evidence:** `scripts/run-tests.sh:313-338,552-567`, `$S/exec-logs/bats-run-tests.txt`

---

## Claim 20: "This relies on every log of the chain still being there: run logs are never pruned, and only this runner writes filtered logs."

**Location:** `scripts/run-tests.sh:104-105`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the repo's code. Nothing outside the three new scripts and run-tests.bats names `run-logs` or `--filter-status`. Does not establish what a person does by hand (deleting `.bats/`, running `bats --filter-status` directly).

`rg -n 'run-logs|filter-status' --glob '!docs/**'`, excluding `scripts/run-tests.sh`, `scripts/lib/run-log.sh`, `scripts/test-run-report.sh` and `test/scripts/run-tests.bats`, returns no lines (paraphrased — no quote available because the claim covers absence of code: no matching grep results). The prior override row C7 (2026-09-28) records that logs are never pruned.

**Evidence:** repo-wide grep (no hits), `scripts/run-tests.sh:96-110`

---

## Claim 21: "A "status-filtered missed" line the fold cannot resolve may stand for an earlier failure, so --failed refuses a log that still holds one."

**Location:** `scripts/run-tests.sh:105-107` (code `:349-355`)
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers unresolved `status-filtered missed` lines among the last run's files. Does not establish refusal for unresolved `status-filtered failed` lines, which the header limits itself to by wording and which stand for earlier passes.

```bash
# scripts/run-tests.sh:351-355
    unresolved="$(grep -c $'^status-filtered missed\t' <<< "$results" || true)"
    if [[ "$unresolved" -gt 0 ]]; then
      echo "--failed: the last run ($last_log) holds $unresolved test(s) a --resume skipped whose earlier result is no longer in ${prev_log:-a previous log}; run the full selection without --failed" >&2
      exit 1
    fi
```

Mutation M2 replaced the `if` condition with `false`. The test "--failed refuses a resumed log whose earlier results are gone" then fails, and the unmutated copy passes.

**Evidence:** `$S/exec-logs/mutations.txt`. Command: `timeout 300 bats -f 'earlier results are gone' test/scripts/run-tests.bats` on the mutated copy, cwd `$S/wt-copy.*`, 2026-12-08T21:43Z, M2 rc=1.

---

## Claim 22: "For a log a --failed run wrote, folding changes no outcome of the next --failed (a test filtered out as passed is written as passed); for a resumed log it is what lets --failed see the earlier segment's failures at all."

**Location:** `scripts/run-tests.sh:107-110`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both halves. The `failed` filter's status-filtered lines are tests in `passed_tests` (bats-exec-suite:204-207), so the fold writes them as passed. With the fold disabled, the resumed-log `--failed` tests fail. Does not establish the `--failed`-log half by execution (static only).

Mutation M3 discarded the fold's output (`mv` replaced by `rm`). The two tests that read a resumed log fail ("--resume runs only the tests a killed run left without a result, and the folded log serves --failed" and "--resume of a killed resume …"), and the other five pass.

**Evidence:** `$S/exec-logs/mutations.txt`. Command: `timeout 400 bats -f 'resume' test/scripts/run-tests.bats`, cwd `$S/wt-copy.*`, 2026-12-08T21:43Z, M3 rc=1. `/usr/libexec/bats-core/bats-exec-suite:204-207,262-269`

---

## Claim 23: "test_file_path <arg>: print <arg> … fully resolved, or say why it is not a test file and return 1. … so a symlink cannot lead out of test/ and an alias path to a real suite is accepted. --resume checks .bats/last-run's files with it too."

**Location:** `scripts/run-tests.sh:242-246`
**Type:** Behavioral / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the function body, its two callers (`:270` and `:371`) and the FILE and last-run tests. Does not establish a TOCTOU-free check, which the comment does not claim.

```bash
# scripts/run-tests.sh:258-263
  path="$(realpath -e -- "$path")"
  if [[ "$path" != "$(realpath -e -- "$TEST_DIR")"/* ]]; then
    echo "ERROR: not under test/: $arg" >&2
    return 1
  fi
  printf '%s\n' "$path"
```

(excerpt ends :263; enclosing test_file_path closes at :264 — read)

Mutation M1 (the last-run loop uses `path="$file"`) makes "--resume refuses a .bats/last-run that names a file outside test/" fail, while the FILE test still passes.

**Evidence:** `$S/exec-logs/mutations.txt` (M1 rc=1, 2026-12-08T21:43Z, cwd `$S/wt-copy.*`), `scripts/run-tests.sh:247-264,270,371`

---

## Claim 24: "The temp file sits outside the log directory … The temp file is removed if the fold fails, and the folded log keeps the log's own mode (mktemp creates 0600)."

**Location:** `scripts/run-tests.sh:326-329`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers removal through the EXIT trap on any `set -e` exit or a fatal signal between `mktemp` and `mv`, and mode copying. Does not establish that owner or group are kept (they are not copied; same-user files make this moot).

The code is quoted in Claim 19 (`:332-337`). A failing `run_log_folded` redirection exits under `set -euo pipefail` (`:156`), and the EXIT trap removes `$fold_tmp`. Bash runs EXIT traps on TERM too, as the probe in Claim 4 showed bats' own trap firing. `chmod --reference` copies the mode.

**Evidence:** `scripts/run-tests.sh:156,325-338`, `$S/exec-logs/signals-batsonly.txt`

---

## Claim 25: "Each must still pass the FILE check: last-run is a record, and a checkout copied with its .bats/ would otherwise run the original's suites as its own."

**Location:** `scripts/run-tests.sh:362-364`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers an existing file outside this checkout's `test/` (refused, exit 1) and a removed file (left out). Does not establish a file that exists but is untagged (handled later by collect_tests, exit 1).

```bash
# scripts/run-tests.sh:367-375
      if [[ ! -e "$file" ]]; then
        echo "WARNING: --resume: $file no longer exists; left out" >&2
        continue
      fi
      path="$(test_file_path "$file")" || {
        echo "--resume: .bats/last-run names a file this checkout does not run; run the tests without --resume" >&2
        exit 1
      }
      candidates+=("$path")
```

(excerpt ends :375; the loop continues to :376, then the empty check to :380 — read)

Without the check (M1), the test running a file from another checkout fails (Claim 23).

**Evidence:** `scripts/run-tests.sh:362-381`, `$S/exec-logs/mutations.txt`

---

## Claim 26: "It writes nothing and does not wait for the run lock; to say whether a run is in progress it tries the lock for an instant, so a run started in that instant can exit 1 with "another run-tests.sh run is in progress"."

**Location:** `scripts/test-run-report.sh:16-19`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the report's only interaction with the lock and its lack of writes (it only reads, through `sed`, `find`, `awk` and `grep`). Does not establish how likely the race is.

```bash
# scripts/test-run-report.sh:59-62
if [[ -f "$RUN_LOCK" ]] && command -v flock > /dev/null &&
   ! flock -n "$RUN_LOCK" true 2>/dev/null; then
  state=running
fi
```

The `-f` guard means flock never creates the file. A runner starting while the report holds the lock hits `flock -n 9` and exits 1 with that message (`scripts/run-tests.sh:298-300`).

**Evidence:** `scripts/test-run-report.sh:31-156`, `scripts/run-tests.sh:296-301`

---

## Claim 27: "A file's test total is counted from the file as it is now, with the @test pattern bats' preprocessor uses (run_log_count), so it runs no bats and no test code"

**Location:** `scripts/test-run-report.sh:21-24`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that the report runs no bats and sources or executes no test file (grep and read only), and that the count uses BATS_TEST_PATTERN. Does not establish counts for function-comment-form tests or invalid-UTF-8 lines (Claims 14 and 15). The wording "the @test pattern" names exactly the one pattern used.

```bash
# scripts/test-run-report.sh:110
  [[ -f "$f" ]] && total="$(run_log_count "$f")"
```

`run_log_count` is `grep -cE -- "$RUN_LOG_TEST_ERE" "$1" || true` (`scripts/lib/run-log.sh:77`). The file is not executed anywhere in the report: the only other reader is `run_log_names`, which reads it line by line (`:116-123`). The report tests print `test/hang.bats (1 of 3)` correctly (`$S/exec-logs/bats-run-tests.txt`).

**Evidence:** `scripts/test-run-report.sh:105-119`, `scripts/lib/run-log.sh:76-78,114-124`

---

## Claim 28: "A failed test's name is found by encoding each name in its file as bats does and matching (run_log_names); a name no longer in the file shows in bats' encoding."

**Location:** `scripts/test-run-report.sh:24-26`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the lookup and its fallback. Does not establish names of function-comment-form tests, which fall back to the encoding.

```bash
# scripts/test-run-report.sh:143
    echo "  ${f#"$REPO_ROOT"/}: ${name_of["$f"$'\t'"$id"]:-$id}"
```

The em-dash and underscore names print exactly in the passing test (`$S/exec-logs/bats-run-tests.txt`).

**Evidence:** `scripts/test-run-report.sh:130-145`

---

## Claim 29: "Exit status: 0 when a report was printed, 1 when there is no recorded run, 2 for a bad argument."

**Location:** `scripts/test-run-report.sh:28-29`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three explicit exits and the test-run cases (exit 1 with no last-run, 0 otherwise). Does not list `--help` (exit 0), and does not establish exits from unexpected `set -e` failures.

The exits are `*) echo "Usage: $0" >&2; exit 2` (`:41`), `exit 1` when `.bats/last-run` is missing (`:47-50`), `exit 0` for the no-own-log message (`:64-71`), and the end of script otherwise. The test "--resume after a complete run has nothing to do; with no run it is an error" asserts `report` status 1 and then 0, and passes.

**Evidence:** `scripts/test-run-report.sh:38-71`, `$S/exec-logs/bats-run-tests.txt`

---

## Claim 30: "start the runner in the background under `timeout` … A TERM to timeout reaches its whole process group, so bats' children end too and the run lock is released." / "The TERM goes to timeout, which passes it to the whole process group (a TERM to bats alone would leave the run and its lock)."

**Location:** `test/scripts/run-tests.bats:76-79` and `:537-540`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers GNU timeout (as installed) forwarding TERM to its process group, and the parenthetical about bats alone. Does not establish timeout started with `--foreground`, which these helpers do not use.

The first `batsonly` probe run signalled `timeout`'s pid by mistake. It gave `timeout/run rc=143` with every group member gone and `LOCK: free`, and the log kept `passed …	test_h1`. That is a direct observation of this comment. The parenthetical is Claim 4. The tests that use `kill_hung_run` assert `rc -eq 143` and `wait_unlocked`, and they pass.

**Evidence:** first-run output summarised here: the file `$S/exec-logs/signals-batsonly.txt` was overwritten by the corrected rerun, so the first run's raw output was not kept, and the rerun of `probe_signals.sh … pgid` (`$S/exec-logs/signals-pgid.txt`, 21:41:56Z, exit 0) shows the same group-wide result. Also `$S/exec-logs/bats-run-tests.txt`.

---

## Claim 31: "a fast suite whose second test parks in a sleep (pid in $T/sleep.pid) while $T/hang exists and passes otherwise, and whose third fails."

**Location:** `test/scripts/run-tests.bats:516-519`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the fixture text. Does not establish the outcome if the parked sleep is killed rather than the group: that would pass h2 (Claim 2).

```bash
# test/scripts/run-tests.bats:520-524 (hang_fixture body, from the shared diff)
  fixture "$1" fast \
    '@test "h1" { true; }' \
    '@test "h2" { if [ -f "$BATS_TEST_DIRNAME/../hang" ]; then sleep 20 & echo $! > "$BATS_TEST_DIRNAME/../sleep.pid"; wait; fi; }' \
    '@test "h3" { false; }'
```

**Evidence:** `test/scripts/run-tests.bats:516-524`

---

## Claim 32: test-body comments: "Only the two failures re-run: the earlier segment's passes were folded in as passes, not left as bats' result-less status-filtered lines." (`:596-597`); "its log holds only bats' status-filtered lines for the three tests the first run recorded." (`:611-612`); "The killed run's log, the only record of alpha flaky's failure." (`:723`)

**Location:** `test/scripts/run-tests.bats:596-597`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three comments as the tests run them. Does not establish anything outside these fixtures.

The first comment holds because with the fold disabled that test fails (M3, Claim 22). The second holds because bats writes `status-filtered missed` lines at start for the three tests with results (bats-exec-suite:262-269), and h2 never ends before the kill. The third holds because `age_logs` renames the killed run's log first (`00:00:01`) and the resume's second, and only the first holds `failed … test_alpha-2d5fflaky`. That test expects "holds 3 test(s)" (alpha steady, alpha flaky, h1) and passes.

**Evidence:** `$S/exec-logs/mutations.txt`, `$S/exec-logs/bats-run-tests.txt`, `test/scripts/run-tests.bats:100-108,596-614,716-726`

---

## Claim 33: "Checked against bats-preprocess for all 2847 tests of the repo, in C.UTF-8 and C: 0 differences."

**Location:** commit f4f3fe78 message (`git log -1 f4f3fe78`)
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the 0-differences result, re-run here over every test in the tree. Does not establish the exact count: the commit's own tree holds 2850 tests, because 2847 omits the 3 tests the same commit adds.

The rerun gives `bats_count_total=2850 … name_diff_files=0` in both locales (Claim 15). `git diff f4f3fe78^ f4f3fe78 -- test | grep -c '^+@test'` gives 3. The precise version would be: "all 2850 tests (2847 before this commit's 3)".

**Evidence:** `$S/exec-logs/names-C.UTF-8.txt`, `$S/exec-logs/names-C.txt`

---

## Claim 34: "Tests: 3 new tests … Mutation: with each of the two guards removed, its test fails."

**Location:** commit f4f3fe78 message
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the count of new `@test` lines and the M1/M2 mutations. Does not establish the author's exact mutation edits.

There are 3 `+@test` lines in the commit. M1 and M2 each fail their test (Claims 21 and 23).

**Evidence:** `$S/exec-logs/mutations.txt`

---

## Claim 35: "The unit is 702 changed code lines under the owner's ~720 waiver."

**Location:** commit f4f3fe78 message (Notes)
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** As Claim 1.

As Claim 1: step 1a's command gives 702 at f4f3fe78.

**Evidence:** see Claim 1

---

## Claim 36: "This replaces the "about 5 s" (measured 11-17 s), runs no bats outside the confinement wrapper"

**Location:** commit f4f3fe78 message
**Type:** Performance
**Verdict:** Unverifiable
**Confidence:** Low
**Verification mode:** static
**Scope:** Covers nothing about the timings. That the report runs no bats is verified in Claim 27.

The 11-17 s measurement was of a removed `bats --count`-per-file path on the author's machine, and no record of it is in the tree. Verifying it would need the pre-fix report re-timed on the same host.

**Evidence:** commit message only

---

## Claim 37: "Gate: run-tests.bats + eval-helpers-gating.bats, shellcheck, hermeticity-lint and the fast suite (2481 ok, --jobs 8) all pass."

**Location:** commit f4f3fe78 message
**Type:** Configuration
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the fast-suite tally against the tree at f4f3fe78. Does not establish the other gate items (run-tests.bats passes here, 39/39; shellcheck and hermeticity-lint were not re-run).

The fast suite at f4f3fe78 holds 2435 tests, not 2481. A full `--fast --jobs 8` run in an archive copy printed `1..2435` (2433 ok; the 2 `not ok` come from the copy not being a git repository: `fatal: not a git repository`). The counting shim gives `WOULD-RUN files=123 tests=2435` at f4f3fe78, 5f42828d and main alike. The branch's new tests are all in `test/scripts/run-tests.bats`, which is `# @category slow`. Adding the two report-gated fast suites (code-review-format 17 and draft-review-format 18) gives 2470, still not 2481, and the worktree has no reports for them. This matches the 5f42828d message's own "2435 ok". No run of this tree can print 2481 fast oks.

**Evidence:** `$S/exec-logs/fast-suite-f4f3fe78.txt`. Command: `timeout 1200 bash scripts/run-tests.sh --fast --jobs 8`, cwd `$S/rev-f4f3fe78.*`, 2026-12-08T21:47Z, rc=1 (the 2 environment failures). Also `$S/exec-logs/fast-counts.txt` (shim counts, 21:44:22Z).

---

## Claim 38: 5f42828d: "Tests: 5 new in test/scripts/run-tests.bats … Mutation check: with the fold disabled, the two fold tests fail. … The fast suite passes: 2435 ok (--jobs 8)."

**Location:** commit 5f42828d message
**Type:** Behavioral / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the 5 new tests, the 2435 fast-test count at 5f42828d, and the fold mutation, re-run at HEAD rather than at 5f42828d. Does not establish that all 2435 passed on the author's host.

`git diff 5f42828d^ 5f42828d -- test | grep -c '^+@test'` gives 5. The shim count at 5f42828d is 2435. With the fold disabled at HEAD, the two fold tests fail (M3).

**Evidence:** `$S/exec-logs/fast-counts.txt`, `$S/exec-logs/mutations.txt`

---

## Claim 39: 5f42828d: "So after a resume, --failed would re-run every earlier pass. … --failed's outcomes do not change."

**Location:** commit 5f42828d message
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the claim as the prior override row (2026-12-08, fact-check r3 sub-claim) settled it. Not re-filed: the runner header (Claim 22) now carries the corrected account.

Without the fold, `--failed` keeps only files with a `failed` line in the log (`scripts/run-tests.sh:496`). Earlier-segment failures are therefore dropped, and passes re-run only in files with a new failure. That matches the override row and is not every earlier pass.

**Evidence:** `scripts/run-tests.sh:489-509`, shared review context override row 26

---

## Claims Requiring Attention

### Incorrect
- **Claim 37** (commit f4f3fe78 message): "fast suite (2481 ok, --jobs 8)". The tree at f4f3fe78 holds 2435 fast tests (`1..2435`; unchanged from main and 5f42828d), so 2481 is not this tree's tally. Legibility-target: for-author.

### Stale
- (none)

### Mostly Accurate
- **Claim 2** (`docs/working/questions.md:166`, `scripts/run-tests.sh:52-54`, `scripts/test-run-report.sh:149`): "bats records it failed and goes on" holds for a foreground leaf. A leaf behind `& wait` (the branch's own hang_fixture form), inside `run`, or under `|| true` lets the test pass (executed: `ok 2 h2`). Add "usually" or "when its failure fails the test". Legibility-target: for-author.
- **Claim 14** (`scripts/lib/run-log.sh:69-70`): the ERE is not "the same match". With `(.*)$` dropped, in a UTF-8 locale it also matches lines with an invalid byte after `{`, which bats rejects (2 against 1). Legibility-target: for-author.
- **Claim 15** (`scripts/lib/run-log.sh:74-75`): "counted the way its preprocessor finds them" misses bats' second pattern (`fn() { # @test`). Executed: 3 against 4. The repo has no such test today. Legibility-target: for-author.
- **Claim 17** (`scripts/lib/run-log.sh:111-113`): "found and named as bats' preprocessor does" has the same comment-form gap. Legibility-target: for-author.
- **Claim 33** (commit f4f3fe78): "all 2847 tests" is the count before the commit's own 3 tests. The tree holds 2850, and the rerun still finds 0 differences. Legibility-target: for-author.
- **Claim 39** (commit 5f42828d): "would re-run every earlier pass" is already settled as Won't-Fix by the override row and is not re-filed. Legibility-target: for-author.

### Unverifiable
- **Claim 3b** (`docs/working/questions.md:166-169`): the process-group TERM under `confine-tests.sh` (bwrap `--unshare-pid` PID-1 init) needs a host with bwrap or `unshare -rn` to execute. Legibility-target: for-orchestrator-synthesis.
- **Claim 7** (`docs/working/questions.md:172`): Q-429's host-run figures (2,807 tests, 23 failures) need the host's run logs. Main counts 2842 here. Legibility-target: for-orchestrator-synthesis.
- **Claim 36** (commit f4f3fe78): "measured 11-17 s" needs a re-timing on the author's host. Legibility-target: for-orchestrator-synthesis.

### Legibility-target, remaining claims
- Verified (Claims 1, 3a, 4, 5, 6, 8-13, 16, 18-32, 34, 35, 38): for-orchestrator-synthesis.

Hallucination-pattern log: Claim 37 is a commit-message test tally the tree does not hold, the same shape as two logged entries. Per this pass's brief, no file other than this report was edited. The orchestrator may append "fast suite 2481 ok claimed in commit f4f3fe78 but the fast suite holds 2435" to `docs/reviews/hallucination-patterns.md`.

## Goal-Alignment Note

- **Success criterion (verbatim):** "A markdown report saved to /workspace/.worktrees/wt-test-run-resume/docs/reviews/code-fact-check-report-r2.md, structured per the code-fact-check skill, with `Commit: fea67298` as its first line."
- **Answered:** Yes. All six priority areas were checked, with execution wherever the sandbox allowed: bats 1.8.2 sources, signal probes (leaf, leaf behind `wait`, bats alone, process group, SIGINT), a name and count comparison over all 138 test files in two locales, mutations M1-M3, the full run-tests.bats run, and the fast suite at f4f3fe78. The fix round's R1 (stop advice) and R2 (exact names) hold. The new findings are one Incorrect commit tally and four Mostly accurate qualifiers.
- **Out of scope:** code quality and design; docs/reviews files (context only); shellcheck and hermeticity-lint re-runs; the confined (bwrap/unshare) execution path, which is blocked in this sandbox.
- **Escalate:** none blocking. Claim 3b, the confined process-group stop, is advice the owner will act on during Q-429's host run and cannot be checked here.
- **Questions/Decisions:** whether to append the Claim 37 pattern to `docs/reviews/hallucination-patterns.md` (orchestrator's call; this pass may edit only its report).
