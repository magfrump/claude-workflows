Commit: 824f2d66

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-test-run-resume (branch feat/test-run-resume)
**Scope:** branch diff `git diff main...HEAD` (merge base 0da91d33), docs/reviews/ excluded; plus the body of commit 8d2abc86. Confirming pass, Stage 1 replicate r1.
**Checked:** 2026-12-08
**Total claims checked:** 33
**Summary:** 29 verified, 2 mostly accurate, 0 stale, 0 incorrect, 2 unverifiable

Execution provenance. Every probe ran in a temp copy made with `git archive 824f2d66` under `/home/node/.claude/jobs/34c110b8/tmp/cfc5-r1/`. Nothing ran in the worktree or in `/workspace/.bats`. Captured output is in `/home/node/.claude/jobs/34c110b8/tmp/cfc5-r1/logs/`, and the probe scripts are in the same directory as `*-probe.sh.txt`. Probes ran under bats 1.8.2 between 2026-12-08T23:03Z and 23:20Z, from their own `mktemp -d` dirs. Every background process was stopped by PID or process group. Hallucination-pattern log (`docs/reviews/hallucination-patterns.md`) was read: no claim here matches a logged pattern.

Log-state matrix (brief item 1). `matrix-probe.sh.txt` builds a fresh fixture repo per state from the copy's scripts, then runs the report, `--failed` and `--resume` on the same `.bats/` snapshot (restored between modes). Command: `timeout 600 bash matrix-probe.sh.txt <copy> <workdir>`. The cwd was `cfc5-r1/matrix.p0ezd7`, exit 0, started 2026-12-08T23:04:56Z, output in `logs/matrix.txt`. `misc-probe.sh.txt` (output in `logs/misc-probe.txt`, exit 0, 23:07:48Z) adds three cases: a `--failed` log whose earlier log is gone, a file that does not parse, and the empty-log case. Results:

| State | Report label / Next | `--failed` | `--resume` | Agree? |
|---|---|---|---|---|
| partial (2 of 4) | stopped… / `--resume` | exit 1, "Run --resume to finish" | runs `1..2`, exit 0 | yes |
| unresolved, count complete (4 missed) | (ended) / full run, "4 test(s)" | exit 1, "holds 4 test(s)… in no remaining log" | exit 1, same | yes |
| short-and-unresolved | stopped… / full run, "1 test(s)" | exit 1, "holds 1 test(s)" | exit 1, "holds 1 test(s)" | yes |
| complete with failures | (ended) / `--failed` re-runs 1 | runs `1..1` | exit 0 "nothing to resume" | yes |
| all passed | (ended) / "Every test passed." | exit 0 "nothing to re-run" | exit 0 "nothing to resume" | yes |
| setup_file failure (1 of 2) | stopped… / `--resume`, "If a resume adds no result, a setup_file failed" | exit 1 "recorded 1 of 2" | runs `1..1`, "not ok 1 setup_file failed", and the next report is still 1 of 2 | yes |
| expected=08, 8 results | stopped… / `--resume`; no "without a result" clause | exit 1 "recorded 8 of 08" | runs `1..0`, exit 0, rewrites `expected=8` | yes (fails closed, no bash octal error) |
| `--failed` log, prev log gone (status-filtered failed unresolved) | (ended) / `--failed` re-runs 1; counts the status-filtered pass as passed | runs `1..1` | exit 0 "nothing to resume" | yes |

---

## Claim 1a: "A full confined run takes hours"

**Location:** `guides/test-hermeticity.md:144`
**Type:** Configuration
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers only whether the duration claim can be checked here; does not establish the host run's wall time, which needs the confinement primitive this container lacks.
**Legibility-target:** for-orchestrator-synthesis

The claim is about the host's confined run. The only evidence in the diff is the owner-reported note in `docs/working/questions.md:174`: "the second sat on that same test for 15+ minutes". That note does not give a full-run duration. Confinement needs bwrap or `unshare -rn` (paraphrased — no quote available because that requirement is stated in `docs/working/questions.md:163`, a different file from the claim). Verifying needs a timed host run.

**Evidence:** `guides/test-hermeticity.md:144`, `docs/working/questions.md:163-181`

---

## Claim 1b: "a pipe into `tail` shows nothing until it ends … `scripts/test-run-report.sh` reports the results so far … `--resume` … runs only the tests a stopped run left without a result. Stop a stuck run by its process group, never with Ctrl-C, which makes bats delete the log; while the run goes, `scripts/test-run-report.sh` says how."

**Location:** `guides/test-hermeticity.md:144`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the report working mid-run and after a stop, `--resume` running only result-less tests, group-TERM releasing the run, Ctrl-C deleting the log (bats source) and the report naming the stop procedure; does not establish behaviour under `scripts/confine-tests.sh` itself.
**Legibility-target:** for-orchestrator-synthesis

bats deletes the log on SIGINT:

```bash
# /usr/libexec/bats-core/bats-exec-suite:355-358
  if [[ -d "$BATS_RUN_LOGS_DIRECTORY" && -n "${BATS_INTERRUPTED:-}" ]]; then
    # aborting a test run with CTRL+C does not save the runlog file
    rm "$BATS_RUNLOG_FILE"
  fi
```

(excerpt ends :358; enclosing EXIT handling continues to :359 `exit "$bats_exec_suite_status"` — read)

In `term-probe.sh.txt` (`timeout 120 bash term-probe.sh.txt <copy> <dir>`, cwd `cfc5-r1/term.wQu3pw`, exit 0, 2026-12-08T23:07:29Z, `logs/term-probe.txt`), the report printed "(in progress)" mid-run. A TERM to the process group returned rc 143 and freed the lock. Matrix row "partial" shows `--resume` running only the 2 tests with no result (`1..2`). The running-state Next line that "says how" is Claim 26.

**Evidence:** `guides/test-hermeticity.md:144`, `/usr/libexec/bats-core/bats-exec-suite:355-358`, `scripts/test-run-report.sh:138`, `logs/term-probe.txt`, `logs/matrix.txt`

---

## Claim 2: "A log line is "<state> <absolute file>\t<encoded test name>", <state> being passed, failed, or "status-filtered <filter>": a test a --filter-status run (--failed, --resume) skipped for its result in the log before, or carried over from that log's own status-filtered lines for the same filter."

**Location:** `scripts/lib/run-log.sh:5-8`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the three line forms bats 1.8.2 writes and where status-filtered lines come from; does not establish the format of other bats versions.
**Legibility-target:** for-orchestrator-synthesis

```bash
# /usr/libexec/bats-core/bats-exec-test:186
    printf "%s %s\t%s\n" "$state" "$BATS_TEST_FILENAME" "$BATS_TEST_NAME" >>"$BATS_RUNLOG_FILE"
# /usr/libexec/bats-core/bats-exec-suite:262-274
    for line in "${all_tests[@]}"; do
      if bats_filter_test_by_status "$line" && ! bats_binary_search "$line" last_filtered_tests; then
        ...
      else
        printf "status-filtered %s %s\n" "$filter_status" "$line" >>"$BATS_RUNLOG_FILE"
      fi
    done >"$TESTS_LIST_FILE"
    # save filtered tests to exclude them again in next round
    for test_line in "${last_filtered_tests[@]}"; do
      printf "status-filtered %s %s\n" "$filter_status" "$test_line"
    done >>"$BATS_RUNLOG_FILE"
```

`last_filtered_tests` is filled only from `"status-filtered $filter_status"*` lines of the previous log (`bats-exec-suite:247-248`), which is the "same filter" carry-over. Files are absolute because the runner passes realpath'd or `find "$TEST_DIR"` paths (`scripts/run-tests.sh:234`, `:256`).

**Evidence:** `/usr/libexec/bats-core/bats-exec-test:186`, `/usr/libexec/bats-core/bats-exec-suite:204-274`, `scripts/run-tests.sh:234-256`

---

## Claim 3: "bats takes the first name of `ls -1r` in <dir>, whatever its suffix; listing only *.log is the same pick while the runner keeps <dir> to logs (the fold's temp file is elsewhere). `sed -n 1p` reads all input, so sort cannot SIGPIPE."

**Location:** `scripts/lib/run-log.sh:10-13`
**Type:** Behavioral / Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers bats' pick, the fold's temp-file location and the no-SIGPIPE property; does not establish that `ls -1r` and `sort -r` collate identically in every locale (log names are ASCII timestamps, so they do here).
**Legibility-target:** for-orchestrator-synthesis

bats: `read -d $'\n' -r BATS_PREVIOUS_RUNLOG_FILE < <(ls -1r "$BATS_RUN_LOGS_DIRECTORY")` (`bats-exec-suite:227`). The temp file is created in `.bats/`, not the log directory: `fold_tmp="$(mktemp "$REPO_ROOT/.bats/fold.XXXXXX")"` (`scripts/run-tests.sh:304`). `sed -n 1p` has no early quit, so it reads its whole input.

**Evidence:** `scripts/lib/run-log.sh:14-17`, `/usr/libexec/bats-core/bats-exec-suite:227`, `scripts/run-tests.sh:304`

---

## Claim 4: "run_log_folded <log> <prev>: <log> with each status-filtered line whose test has a result in <prev> … replaced by that result, once per test … No <prev> file: <log>." / "FILENAME, not NR == FNR, tells the files apart: a --failed or --resume run that skipped nothing and ended no test leaves an empty log; with that as <prev> NR == FNR would hold for every line of <log>."

**Location:** `scripts/lib/run-log.sh:19-23`, `scripts/lib/run-log.sh:30-32`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the replacement, the once-per-test dedup, the missing-prev passthrough, and that a filtering run that skipped nothing leaves an empty log before its first test ends; does not establish behaviour when <prev> itself holds unresolved lines (they are not looked through; the runner folds each log before the next run reads it).
**Legibility-target:** for-orchestrator-synthesis

```awk
# scripts/lib/run-log.sh:37-47
    FILENAME == ARGV[1] {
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

The empty log comes from the `>>"$BATS_RUNLOG_FILE"` redirect on the carry-over loop (`bats-exec-suite:272-274`). bash opens that redirect even when the loop body runs zero times. Executed: `misc-probe.sh.txt` section A (cwd `cfc5-r1/misc.qGkXBZ`, exit 0, 2026-12-08T23:07:48Z, `logs/misc-probe.txt`) started a real `--failed` run over an all-failed log and paused its only test. While it was paused, the new log existed at size `0`. The renamed bats test for this case (`test/scripts/run-tests.bats:741`) passes (`ok 40`, `logs/gate-run-tests.tap`).

**Evidence:** `scripts/lib/run-log.sh:24-47`, `/usr/libexec/bats-core/bats-exec-suite:272-274`, `logs/misc-probe.txt`, `logs/gate-run-tests.tap`

---

## Claim 5: "one line per test of the files <last-run> lists, "<state>\t<file>\t<encoded name>", from <log> folded over <prev>; the last line wins for a test written twice. Its line count is the number of tests the run recorded. The runner and the report both read a run's results through it."

**Location:** `scripts/lib/run-log.sh:46-51`
**Type:** Behavioral / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the output shape, the last-wins rule, the file filter and both callers; does not establish the order of results beyond the sort on file and name.
**Legibility-target:** for-orchestrator-synthesis

`($2 in want) { r[$2 "\t" $3] = $1 }` overwrites per key, so the last line wins (`scripts/lib/run-log.sh:57`). The two callers are `results="$(run_log_results "$RUN_LOG_DIR/$last_log" "$RUN_LOG_DIR/$prev_log" "$LAST_RUN")"` at `scripts/run-tests.sh:312` and `scripts/test-run-report.sh:64`.

**Evidence:** `scripts/lib/run-log.sh:52-60`, `scripts/run-tests.sh:312`, `scripts/test-run-report.sh:64`

---

## Claim 6: ".bats/last-run, written before each recorded run: "expected=<bats --count>", "prev-log=<newest log then>", then one selected file per line. <key> is a literal (it is put in a sed script)."

**Location:** `scripts/lib/run-log.sh:62-64`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the file's three-part layout and that the key is interpolated into a sed regex; does not establish what happens if a caller passes a key containing regex metacharacters (none does: `expected`, `prev-log`).
**Legibility-target:** for-orchestrator-synthesis

```bash
# scripts/run-tests.sh:525-530
  expected="$(bats --count "${files[@]}" 2>/dev/null)" || expected="?"
  {
    echo "expected=$expected"
    echo "prev-log=$(newest_log)"
    printf '%s\n' "${files[@]}"
  } > "$LAST_RUN"
```

(excerpt ends :530; enclosing `if [[ "$recording" == true ]]` closes at :531 — read) `run_log_field() { sed -n "s/^$2=//p" "$1"; }` (`scripts/lib/run-log.sh:65`).

**Evidence:** `scripts/run-tests.sh:521-531`, `scripts/lib/run-log.sh:65-66`

---

## Claim 7: "unresolved: a skipped test's earlier result is gone; bats carries the line into every later resume, so only a full run helps. partial: results do not match the count: a stopped run, or a failed setup_file no resume fills in. complete: otherwise." (and the new order: unresolved tested first)

**Location:** `scripts/lib/run-log.sh:68-80`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the unresolved-before-partial order, bats' carry-over of `status-filtered missed`, and a setup_file failure staying short after a resume; does not establish an exhaustive list of partial causes (a malformed count such as `08` is also partial, per the RUN_LOG_COUNT_RE clause; a file that does not parse also leaves a short log, and bats reports it as "setup_file failed"), and "a skipped test" covers only `--resume`-skipped (`missed`) lines, not unresolved `status-filtered failed` ones (see Claim 13).
**Legibility-target:** for-orchestrator-synthesis

```bash
# scripts/lib/run-log.sh:77-79
  if grep -q $'^status-filtered missed\t' <<< "$1"; then echo unresolved
  elif [[ ! "$2" =~ $RUN_LOG_COUNT_RE || "$n" -ne "$2" ]]; then echo partial
  else echo complete; fi
```

(excerpt ends :79; `run_log_verdict` closes at :80 — read) Carry-over: `"status-filtered $filter_status"*) last_filtered_tests+=(...)` (`bats-exec-suite:247-248`), re-written at `:272-274`. Executed: `oldorder-probe.sh.txt` (old order patched in, cwd `cfc5-r1/oldorder.*`, exit 0, 2026-12-08T23:05:40Z, `logs/oldorder.txt`). On a short-and-unresolved log, the old-order `--resume` ran the missing test and wrote a new log that still held `status-filtered missed test_gamma_one`. With the new order, matrix rows "unresolved" and "short-and-unresolved" refuse in all three tools. Matrix row "setup_file failure": after one `--resume` the report still says "Recorded 1 of 2". A non-parsing file shows "not ok 1 setup_file failed … syntax error" and a short log (`logs/misc-probe.txt` section C).

**Evidence:** `scripts/lib/run-log.sh:68-80`, `/usr/libexec/bats-core/bats-exec-suite:238-274`, `logs/oldorder.txt`, `logs/matrix.txt`, `logs/misc-probe.txt`

---

## Claim 8: "RUN_LOG_COUNT_RE: a count bash compares as decimal." (`'^(0|[1-9][0-9]{0,17})$'`)

**Location:** `scripts/lib/run-log.sh:72-73`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers rejection of leading zeros, empty, `?` and 19+ digit values, and that 18 digits fit in bash's signed 64-bit arithmetic; does not establish anything about counts above 10^18 (none exist).
**Legibility-target:** for-orchestrator-synthesis

`logs/misc-probe.txt` section D: `'0' accepted`, `'8' accepted`, `'08' rejected`, `'00' rejected`, `'123456789012345678' accepted`, `'1234567890123456789' rejected`, `'?' rejected`, `'' rejected`. The largest accepted value, 999999999999999999, is below 9223372036854775807. Matrix row "expected=08" ran without a bash "value too great for base" error.

**Evidence:** `scripts/lib/run-log.sh:73`, `logs/misc-probe.txt`, `logs/matrix.txt`

---

## Claim 9: "The two test lines bats 1.8.2's preprocessor recognises, copied from bats-preprocess … (BATS_TEST_PATTERN_COMMENT, unanchored as there)."

**Location:** `scripts/lib/run-log.sh:82-90`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the regex text and its effect over every .bats file in the branch; does not establish parity with other bats versions.
**Legibility-target:** for-orchestrator-synthesis

`BATS_TEST_PATTERN_COMMENT="[[:blank:]]*([^[:blank:]()]+)[[:blank:]]*\(?\)?[[:blank:]]+\{[[:blank:]]+#[[:blank:]]*@test[[:blank:]]*\$"` (`/usr/libexec/bats-core/bats-preprocess:35`) matches `RUN_LOG_TEST_RE_COMMENT` (`scripts/lib/run-log.sh:90`). Both are unanchored at the start. Counts over all 138 files agree (Claim 11).

**Evidence:** `/usr/libexec/bats-core/bats-preprocess:34-35`, `scripts/lib/run-log.sh:89-90`, `logs/names-probe.txt`

---

## Claim 10: "a copy of bats_encode_test_name in bats-preprocess. Encoding a known name and matching it is exact; decoding a log name is not: in a UTF-8 locale "!90" and "←" both encode as "-2190"."

**Location:** `scripts/lib/run-log.sh:92-95`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the collision example under C.UTF-8 and its absence under C; does not establish other locales.
**Legibility-target:** for-orchestrator-synthesis

`logs/misc-probe.txt` section D: `UTF-8: !90->test_-2190 ←->test_-2190` and `C: !90->test_-2190 ←->test_-e2-86-90`. So the added "in a UTF-8 locale" qualifier is needed and correct.

**Evidence:** `scripts/lib/run-log.sh:96-117`, `/usr/libexec/bats-core/bats-preprocess:4-32`, `logs/misc-probe.txt`

---

## Claim 11: "run_log_names <file> [--count]: print "<encoded name>\t<name>" for each test of a .bats file, found and named as bats' preprocessor does"

**Location:** `scripts/lib/run-log.sh:119-122`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers encoded names and counts for all 2852 tests in the branch's 138 files under C.UTF-8 and C; does not establish files with NUL bytes, where `$(<file)` in bats-preprocess and `read` here could differ.
**Legibility-target:** for-orchestrator-synthesis

Command: `LC_ALL=<loc> timeout 600 bash names-probe.sh.txt <copy>`. It ran from the copy dir with exit 0 for both locales at 2026-12-08T23:04:05Z, and compared `bats-preprocess`'s `bats_test_function` names with `run_log_names` and `run_log_count` per file. Output: `locale=C.UTF-8 files=138 tests=2852 name_mismatch=0 count_mismatch=0`, and the same for `C`.

**Evidence:** `scripts/lib/run-log.sh:123-136`, `logs/names-probe.txt`

---

## Claim 12: "--resume  Finish a stopped run: run only the tests of its files its log holds no result for (bats --filter-status missed). No category flag, FILE or --failed (exit 2). Exit 1: no run or log of its own, a last-run file outside test/ or none left, or a lost earlier result (see "Resumed logs"); 0 when nothing is left. A failed setup_file's tests stay without a result; a Ctrl-C'd run cannot resume (bats deletes its log)."

**Location:** `scripts/run-tests.sh:39-46`
**Type:** Behavioral / Error-handling
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each listed exit 2 / exit 1 / exit 0 case and the setup_file and Ctrl-C notes; does not establish completeness. One exit-1 path that names `--resume` is missing from the list and from the header's recording paragraph.
**Legibility-target:** for-author

Every listed case holds. Usage errors exit 2 (test `ok 35`). "no run" (`ok 34`), "outside test/" (`ok 38`), "lost earlier result" (matrix rows unresolved and short-and-unresolved), "nothing left" exit 0 (matrix rows all-passed and complete-with-failures) and setup_file (matrix row) all pass. The list reads as the full set of exit-1 causes, but it omits this one:

```bash
# scripts/run-tests.sh:279-281
elif [[ "$failed_only" == true || "$resume" == true ]]; then
  echo "ERROR: $mode_flag: cannot write the run log under ${RUN_LOG_DIR#"$REPO_ROOT"/} (or flock is missing)" >&2
  exit 1
```

(excerpt ends :281; the enclosing if/elif/else closes at :284 — read) The header's recording paragraph names only `--failed` for this case: "the runner warns and runs without the lock or recording, and --failed exits 1" (`scripts/run-tests.sh:94-95`). The lock-held exit 1 (`:274-276`) is general and documented at `:93`. Precise version: add "the run log cannot be written" to the exit-1 list, or say "--failed and --resume exit 1" at `:95`.

**Evidence:** `scripts/run-tests.sh:39-46`, `scripts/run-tests.sh:93-95`, `scripts/run-tests.sh:271-284`, `logs/gate-run-tests.tap`, `logs/matrix.txt`

---

## Claim 13: "Resumed logs: a test a --filter-status run skipped is a "status-filtered <filter>" line, with no result. Before --failed or --resume reads the newest log, the runner folds it: each such line becomes the test's result in the log that run filtered from (prev-log), itself folded before, while no log of the chain is removed (none is pruned). A line it cannot resolve may hide a failure, so --failed and --resume refuse that log (run_log_verdict)."

**Location:** `scripts/run-tests.sh:83-88`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the fold before both modes, the chain argument (prev-log was the newest log, folded, when that run started) and no pruning; the last sentence holds only for `status-filtered missed` lines. Does not establish refusal for unresolved `status-filtered failed` lines, which the runner accepts.
**Legibility-target:** for-author

The fold runs at `scripts/run-tests.sh:302-310` before last-run is rewritten at `:525-530`. So the next run's prev-log is the log just folded. The only `rm` in the runner is the temp-file trap (`:305`), so nothing is pruned. The final sentence covers every "such line", and the paragraph's first sentence defines those as both filters. But only `missed` lines are refused:

```bash
# scripts/lib/run-log.sh:77
  if grep -q $'^status-filtered missed\t' <<< "$1"; then echo unresolved
```

Executed (`logs/misc-probe.txt` section B): a `--failed` log of `status-filtered failed … test_alpha_steady` plus `failed … test_alpha_flaky`, with its earlier log deleted. The report said `(ended)` and "1 passed, 1 failed". `--failed` ran `1..1`. `--resume` exited 0 with "nothing to resume". No refusal. The behaviour is sound, because a `status-filtered failed` line is one bats wrote for a test that passed (`bats-exec-suite:206-209`), so it cannot hide a failure. Only the sentence is too broad. The pre-8d2abc86 text said "An unresolved "status-filtered missed" line"; the condensed version dropped the qualifier. Precise version: "A "status-filtered missed" line it cannot resolve may hide a failure, so …".

**Evidence:** `scripts/run-tests.sh:83-88`, `scripts/run-tests.sh:300-320`, `scripts/lib/run-log.sh:77`, `/usr/libexec/bats-core/bats-exec-suite:206-209`, `logs/misc-probe.txt`

---

## Claim 14: "The temp file sits outside the log directory (bats takes its first name as the previous log), is removed if the fold fails, and gets the log's mode."

**Location:** `scripts/run-tests.sh:300-301`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the location, the EXIT-trap cleanup under `set -e`, and `chmod --reference`; does not establish cleanup on SIGKILL.
**Legibility-target:** for-orchestrator-synthesis

```bash
# scripts/run-tests.sh:304-309
    fold_tmp="$(mktemp "$REPO_ROOT/.bats/fold.XXXXXX")"
    trap 'rm -f -- "$fold_tmp"' EXIT
    run_log_folded "$RUN_LOG_DIR/$last_log" "$RUN_LOG_DIR/$prev_log" > "$fold_tmp"
    chmod --reference="$RUN_LOG_DIR/$last_log" -- "$fold_tmp"
    mv -f -- "$fold_tmp" "$RUN_LOG_DIR/$last_log"
    trap - EXIT
```

(excerpt ends :309; the enclosing `if` closes at :310 — read) `set -euo pipefail` is at `:134`, so a failing fold exits the script through the EXIT trap.

**Evidence:** `scripts/run-tests.sh:134`, `scripts/run-tests.sh:302-310`

---

## Claim 15: "The same results and verdict the report reads (lib/run-log.sh)." and the unresolved message "… holds N test(s) a --resume skipped whose earlier result is in no remaining log; run the full selection without <flag>"

**Location:** `scripts/run-tests.sh:311-320`
**Type:** Architectural / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that runner and report call the same two functions and agree across the eight matrix states; does not establish agreement while a run is live (the report reads without the lock, override-log row F3/F4).
**Legibility-target:** for-orchestrator-synthesis

`scripts/run-tests.sh:312-313` and `scripts/test-run-report.sh:64`, `:74` call `run_log_results` and `run_log_verdict` with the same arguments. "in no remaining log" holds because the fold reads only prev-log, and the refusal fires only when that lookup fails (matrix rows unresolved and short-and-unresolved: prev-log deleted).

**Evidence:** `scripts/run-tests.sh:311-320`, `scripts/test-run-report.sh:63-74`, `logs/matrix.txt`

---

## Claim 16: "--failed: the last run (…) recorded N of M tests: it did not complete, or a setup_file failed or a file did not parse. Run --resume to finish a run that was stopped; otherwise run the full selection without --failed"

**Location:** `scripts/run-tests.sh:321-325`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the partial refusal for a stopped run, a setup_file failure and a non-parsing file; does not establish a separate wording for a malformed count (`08` gets the same message, "recorded 8 of 08").
**Legibility-target:** for-orchestrator-synthesis

Matrix rows "partial", "setup_file failure" and "expected=08" all print this message with exit 1. A non-parsing file leaves a short log (`logs/misc-probe.txt` section C, "Recorded 1 of 2").

**Evidence:** `scripts/run-tests.sh:321-326`, `logs/matrix.txt`, `logs/misc-probe.txt`

---

## Claim 17: "Each must still pass the FILE check: a checkout copied with its .bats/ would otherwise run the original's suites as its own."

**Location:** `scripts/run-tests.sh:332-333`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that every last-run file goes through `test_file_path` and that one outside test/ exits 1; does not establish the handling of a last-run file that exists but has no category tag (that one exits 1 from `collect_tests`).
**Legibility-target:** for-orchestrator-synthesis

`path="$(test_file_path "$file")" || { echo "--resume: .bats/last-run names a file this checkout does not run; …" >&2; exit 1; }` (`scripts/run-tests.sh:340-343`). Test `ok 38` ("--resume refuses a .bats/last-run that names a file outside test/") passes.

**Evidence:** `scripts/run-tests.sh:223-240`, `scripts/run-tests.sh:334-349`, `logs/gate-run-tests.tap`

---

## Claim 18: "run_log_results lines are "<state>\t<absolute file>\t<test id>"."

**Location:** `scripts/run-tests.sh:464`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the field layout that `awk -F'\t' '$1 == "failed" { print $2 }'` reads; does not establish relative-path inputs (last-run only holds absolute paths).
**Legibility-target:** for-orchestrator-synthesis

`END { for (k in r) print r[k] "\t" k }` with `k = $2 "\t" $3` (`scripts/lib/run-log.sh:57-58`).

**Evidence:** `scripts/run-tests.sh:463-478`, `scripts/lib/run-log.sh:55-59`

---

## Claim 19: "It prints how many tests have a result and how many failed, which files are complete, partway or not started, each failed test's name, and what comes next, by the runner's own rule (run_log_verdict in lib/run-log.sh)."

**Location:** `scripts/test-run-report.sh:9-11`
**Type:** Behavioral / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the printed sections and that Next comes from `run_log_verdict` (except the running state, which comes first); does not establish the label, which comes from the count (Claim 24).
**Legibility-target:** for-orchestrator-synthesis

`next="$(run_log_verdict "$results" "$expected")"` (`scripts/test-run-report.sh:74`) selects the Next branches at `:137-147`. All sections appear in `logs/matrix.txt`.

**Evidence:** `scripts/test-run-report.sh:63-147`, `logs/matrix.txt`

---

## Claim 20: "It reads .bats/last-run and the last two run logs and writes nothing. It tries the run lock for an instant, so a run started then can fail to lock."

**Location:** `scripts/test-run-report.sh:12-13`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the files read (newest log and last-run's prev-log, normally the two newest) and the `flock -n` probe, which is guarded by `-f "$RUN_LOCK"` so flock never creates the lock file; does not establish that prev-log is the second-newest log when logs were renamed by hand. The report also reads the selected .bats files to count and name tests.
**Legibility-target:** for-orchestrator-synthesis

```bash
# scripts/test-run-report.sh:48-52
state=stopped
if [[ -f "$RUN_LOCK" ]] && command -v flock > /dev/null &&
   ! flock -n "$RUN_LOCK" true 2>/dev/null; then
  state=running
fi
```

No redirect into a repo path and no `rm`, `mv` or `mkdir` appear in the script (paraphrased — no quote available because the claim is about absence; checked with `grep -n 'rm \|mv \|mkdir\|> "' scripts/test-run-report.sh`, no write target).

**Evidence:** `scripts/test-run-report.sh:41-52`, `scripts/test-run-report.sh:64`

---

## Claim 21: "A file's total is counted from the file as it is now, as bats' preprocessor finds tests, running no bats and no test code; after an edit it can differ from the run's. A failed name no longer in its file shows in bats' encoding."

**Location:** `scripts/test-run-report.sh:14-16`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `run_log_count` and `run_log_names` (pure bash reading, Claim 11) and the `${…:-$id}` fallback; does not establish the totals of a file edited since the run.
**Legibility-target:** for-orchestrator-synthesis

`echo "  ${f#"$REPO_ROOT"/}: ${name_of["$f"$'\t'"$id"]:-$id}"` (`scripts/test-run-report.sh:132`). `[[ -f "$f" ]] && total="$(run_log_count "$f")"` (`:99`).

**Evidence:** `scripts/test-run-report.sh:95-134`, `logs/names-probe.txt`

---

## Claim 22: "Exit status: 0 when a report or a one-line state was printed, 1 when .bats/last-run is missing, 2 for a bad argument." and the no-log line "…stopped before any test ended, a Ctrl-C deleted it, or it started in the same second as the run before."

**Location:** `scripts/test-run-report.sh:18-19`, `scripts/test-run-report.sh:58`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three statuses and the three named causes of a missing own log; does not establish statuses under I/O errors (set -e would exit non-zero).
**Legibility-target:** for-orchestrator-synthesis

Exit 1 with no last-run: test `ok 34`. Exit 0: every matrix report shows `[exit 0]`. The same-second cause: a non-filter run in the same second gets the same `${BATS_RUNLOG_DATE}.log` name (`bats-exec-suite:198-199`), so newest equals prev-log. A Ctrl-C removes the log (`:355-358`).

**Evidence:** `scripts/test-run-report.sh:18-31`, `scripts/test-run-report.sh:54-61`, `/usr/libexec/bats-core/bats-exec-suite:198-231`, `logs/gate-run-tests.tap`, `logs/matrix.txt`

---

## Claim 23: report counts — "status-filtered failed" counted as passed; only "status-filtered missed" counted as "skipped by --resume with no earlier result"; "without a result" = expected − recorded

**Location:** `scripts/test-run-report.sh:66-84`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three counts across the matrix and probe B; does not establish a negative "without a result" value if a log ever held more results than the count (no case found).
**Legibility-target:** for-orchestrator-synthesis

```bash
# scripts/test-run-report.sh:69-71
passed="$(count_state '^(passed|status-filtered failed)$')"
failed="$(count_state '^failed$')"
unresolved="$(count_state '^status-filtered missed$')"
```

Counting `status-filtered failed` as a pass is right: bats writes it only for a test not failed before, `bats_filter_test_by_status() { ! bats_binary_search "$1" "passed_tests"; }` (`bats-exec-suite:207-209`), or carries it over. Probe B: "Recorded 2 of 2 tests: 1 passed, 1 failed, 0 without a result". Matrix row unresolved: "0 passed, 0 failed, 4 skipped by --resume with no earlier result, 0 without a result". The no-count case (`08`) omits the clause ("Recorded 8 of 08 tests: 8 passed, 0 failed").

**Evidence:** `scripts/test-run-report.sh:66-84`, `/usr/libexec/bats-core/bats-exec-suite:204-224`, `logs/misc-probe.txt`, `logs/matrix.txt`

---

## Claim 24: "The runner's verdict decides what is next; the count, the label." / label "(stopped before its end, or a setup_file failed)"

**Location:** `scripts/test-run-report.sh:73-78`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the split (label from the count, Next from the verdict) and the label on stopped, setup_file-failed and non-parsing runs; does not establish an accurate label for a malformed count, where `expected=08` with all 8 results also gets "stopped before its end, or a setup_file failed".
**Legibility-target:** for-orchestrator-synthesis

```bash
# scripts/test-run-report.sh:74-78
next="$(run_log_verdict "$results" "$expected")"
verdict=ended
[[ "$expected" =~ $RUN_LOG_COUNT_RE && "$recorded" -eq "$expected" ]] ||
  verdict="stopped before its end, or a setup_file failed"
[[ "$state" == running ]] && verdict="in progress"
```

Matrix row "unresolved, count complete" is `(ended)` with Next full run, and "short-and-unresolved" is `stopped…` with Next full run: the label and Next are independent, as stated. A non-parsing file is reported by bats as "not ok 1 setup_file failed" (`logs/misc-probe.txt` section C), so the label covers it.

**Evidence:** `scripts/test-run-report.sh:73-78`, `logs/matrix.txt`, `logs/misc-probe.txt`

---

## Claim 25: Running-state Next line: "kill that test's own process (the leaf under bats-exec-test …); bats ends the test and goes on, recording it as the test returns (usually failed). To stop the run, TERM its process group …; a TERM to the bats process alone leaves the run and its lock alive. Not Ctrl-C, which makes bats delete this log."

**Location:** `scripts/test-run-report.sh:138`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers leaf kill → bats records and continues, bats-only TERM leaving later tests and the lock alive, group TERM ending everything, and Ctrl-C log deletion (source); does not establish that a killed test is recorded failed. That depends on the test body: the probe's fixture ended in a bare `wait`, which returns 0, so the test was recorded `passed`. This is consistent with the hedge "usually".
**Legibility-target:** for-orchestrator-synthesis

`logs/term-probe.txt` (command, cwd and exit as in Claim 1b): after `kill leaf 3679367`, the log held `passed … test_h1` and `passed … test_h2`, and h3 started. After `kill -TERM` to the bats pid 3678591: "bats alive? no", "sleep3 alive? yes", "lock HELD", and the report said "(in progress)". After `kill -TERM -- -3678576`: "leader rc=143", "lock FREE", and 0 processes were left in the group.

**Evidence:** `scripts/test-run-report.sh:137-138`, `logs/term-probe.txt`

---

## Claim 26: Partial Next: "scripts/run-tests.sh --resume runs the tests without a result … If a resume adds no result, a setup_file failed or a file did not parse: the run's output names it."

**Location:** `scripts/test-run-report.sh:139-140`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the resume running the remaining tests and a setup_file failure being named in the resume's output; does not establish wording for the malformed-count case, where the resume adds nothing (`1..0`) and only rewrites `expected`.
**Legibility-target:** for-orchestrator-synthesis

Matrix row "setup_file failure": `--resume` printed `not ok 1 setup_file failed` / `# (from function 'setup_file' in test file … sf.bats, line 3)`, and the following report was still "Recorded 1 of 2". The non-parsing file printed "syntax error near unexpected token" in the run output (`logs/misc-probe.txt` section C).

**Evidence:** `scripts/test-run-report.sh:139-140`, `logs/matrix.txt`, `logs/misc-probe.txt`

---

## Claim 27: Unresolved Next: "run the full selection again. N test(s) a --resume skipped have no earlier result (a log of the chain is gone), so --failed and --resume refuse this log." and the remaining Next lines ("--failed re-runs the N failed tests", "Every test passed.")

**Location:** `scripts/test-run-report.sh:141-147`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the unresolved, complete-with-failures and all-passed branches against the runner's actual behaviour; does not establish ordering against the running branch beyond the code's if-chain.
**Legibility-target:** for-orchestrator-synthesis

Matrix: unresolved and short-and-unresolved both print the full-run Next, and both modes then exit 1 with "holds N test(s)". Complete-with-failures prints "--failed re-runs the 1 failed tests.", and `--failed` ran `1..1`. All-passed prints "Every test passed.", and `--failed` reports "nothing to re-run".

**Evidence:** `scripts/test-run-report.sh:137-147`, `logs/matrix.txt`

---

## Claim 28: New test "a log both short and with a lost earlier result gets a full run, not a --resume" and the renamed tests "--failed, --resume and the report agree on a resumed log whose earlier results are gone" / "a resume whose previous log is empty (a --failed run that skipped nothing and ended no test) is counted in full"

**Location:** `test/scripts/run-tests.bats:717`, `test/scripts/run-tests.bats:741`, `test/scripts/run-tests.bats:762-781`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that each title matches what its body asserts and that all three pass; does not establish that the new test's `runner --failed` step checks its message (it asserts only `status -eq 1`), and the empty-log and short-unresolved logs are written by hand (the real-run origin of the empty log is Claim 4).
**Legibility-target:** for-orchestrator-synthesis

The new test asserts the report's `(stopped before its end, or a setup_file failed)` and "Next: run the full selection again. 1 test(s)". It also asserts `--resume` exits 1 with "holds 1 test(s)" and no `1..1`, and `--failed` exits 1 (`test/scripts/run-tests.bats:773-780`). The renamed "agree" test asserts the same refusal in all three tools (`:728-738`). Gate run: `ok 39`, `ok 40` and `ok 41` (`logs/gate-run-tests.tap`).

**Evidence:** `test/scripts/run-tests.bats:717-781`, `logs/gate-run-tests.tap`

---

## Claim 29: Commit 8d2abc86, A18: "bats carries such a line into every later resume, so a log both short and unresolved could never be finished by --resume. The report, --failed and --resume now all ask for a full run from the start. New test; with the old order it fails."

**Location:** `8d2abc86` (commit body)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the carry-over, the three tools' agreement on a short-and-unresolved log, and the mutation (old order with the new regex) failing the new test; does not establish failure against the full 4ad9bf7c tree (it would also fail on the older label text).
**Legibility-target:** for-orchestrator-synthesis

Mutation: only `run_log_verdict`'s two branches were swapped (`logs/mutation.diff`). `timeout 300 bats -f 'a log both short and with a lost earlier result' test/scripts/run-tests.bats` ran in cwd `cfc5-r1/mut.*` at 2026-12-08T23:05:31Z and exited 1: `not ok 1 … (in test file test/scripts/run-tests.bats, line 775)`, with the report's Next showing "--resume" (`logs/mutation-run.tap`). Carry-over: Claim 7. Agreement: matrix row "short-and-unresolved".

**Evidence:** `logs/mutation.diff`, `logs/mutation-run.tap`, `logs/oldorder.txt`, `logs/matrix.txt`

---

## Claim 30: Commit 8d2abc86: "Size: 731 changed code lines against the owner's ~720 waiver (Q-438)."

**Location:** `8d2abc86` (commit body)
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the count with `workflows/pr-prep.md` step 1a's command at 8d2abc86 and at HEAD; does not establish whether 731 is inside "~720" (an owner judgment; the commit says so).
**Legibility-target:** for-orchestrator-synthesis

`git diff --numstat main...<rev> -- ':(top)' ':(top,exclude)docs/' ':(top,exclude)runs/' ':(top,exclude,glob)test/skills/*/output/**' | awk '{ n += $1 + $2 } END { print n+0 }'` ran in the worktree at 2026-12-08T23:03Z and printed `8d2abc86: 731` and `824f2d66: 731` (exit 0; output captured in this report, since the command prints one number).

**Evidence:** `workflows/pr-prep.md:86-91`

---

## Claim 31: Commit 8d2abc86: "Gate, each suite alone, its own plan line: run-tests.bats 1..41, eval-helpers-gating.bats 1..7, health-check.bats 1..40, fast suite 1..2435 (0 not ok in each); shellcheck and hermeticity-lint pass. Names and counts match bats-preprocess for all 2852 tests (C.UTF-8 and C)."

**Location:** `8d2abc86` (commit body)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every figure, re-run at 824f2d66 (same code as 8d2abc86: 824f2d66 changes only docs/reviews) in a temp copy, not the host or a confined run; does not establish results under `scripts/confine-tests.sh`.
**Legibility-target:** for-orchestrator-synthesis

`timeout 900 bats <file>` per suite, cwd = the temp copy, started 2026-12-08T23:03:11Z (`logs/gate-summary.txt`): `test/scripts/run-tests.bats exit=0` with `1..41` and `notok=0`; `eval-helpers-gating.bats exit=0` with `1..7`, 0 not ok; `health-check.bats exit=0` with `1..40`, 0 not ok. Fast suite: `timeout 1800 bash scripts/run-tests.sh --fast` in `cfc5-r1/fastcopy` recorded `expected=2435` in `.bats/last-run` (`logs/fast-select.out`, `logs/fast-args.txt`). The run (2026-12-08T23:04:28Z to 23:17:27Z) printed `1..2435` with 2434 ok and 1 not ok, exit 1 (`logs/fast-run.tap`, `logs/fast-run.meta`). The one failure was `convention-migrations.bats` "merge check: the registry is append-only…", with "fatal: Not a valid object name refs/heads/main". That came from my probe copy, whose `git init` branch was `master`. After `git branch -m main` the file alone ran `1..15`, 0 not ok, exit 0, at 23:17:39Z (`logs/fast-rerun-convention-migrations.tap`). So the claimed 0 not ok holds in a checkout that has `main`. `shellcheck -x` on the three scripts exited 0 with empty output (`logs/shellcheck.txt`). `scripts/hermeticity-lint --root .` exited 0: "139 test file(s) checked, no unstubbed network spawns." (`logs/hermeticity-lint.txt`). 2852: Claim 11.

**Evidence:** `logs/gate-summary.txt`, `logs/gate-run-tests.tap`, `logs/gate-eval-helpers-gating.tap`, `logs/gate-health-check.tap`, `logs/fast-run.tap`, `logs/fast-run.meta`, `logs/fast-rerun-convention-migrations.tap`, `logs/shellcheck.txt`, `logs/hermeticity-lint.txt`, `logs/names-probe.txt`

---

## Claim 32: "Partial results, 2026-12-08: two attempts each recorded about 1,200 of the 2,807 tests, with the same 23 failures …"

**Location:** `docs/working/questions.md:181`
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers only that this is a host observation; does not establish the counts or failures, which need the host's run logs.
**Legibility-target:** for-orchestrator-synthesis

The run logs are on the owner's host (paraphrased — no quote available because the evidence is outside this container). The branch itself has 2852 tests (Claim 11) against the 2,807 quoted. That fits main's tip at the time of the host run, before this branch added 16 `@test` lines to `test/scripts/run-tests.bats` (`git show main:test/scripts/run-tests.bats | grep -c '@test'` gives 45 against 61 here; other differences not traced).

**Evidence:** `docs/working/questions.md:174-181`

---

## Claims Requiring Attention

### Incorrect
(none)

### Stale
(none)

### Mostly Accurate
- **Claim 12** (`scripts/run-tests.sh:39-46`): `--resume`'s exit-1 list omits "the run log cannot be written (or flock is missing)" (`:279-281`), and `:95` names only `--failed` for that case. Add it to either place.
- **Claim 13** (`scripts/run-tests.sh:87-88`): "A line it cannot resolve may hide a failure, so --failed and --resume refuse that log" covers both filters, but only unresolved `status-filtered missed` lines are refused. Unresolved `status-filtered failed` lines (earlier passes) are accepted, correctly. Restore the "missed" qualifier the condensing dropped.

### Unverifiable
- **Claim 1a** (`guides/test-hermeticity.md:144`): "takes hours" needs a timed host confined run.
- **Claim 32** (`docs/working/questions.md:181`): the host partial-run figures need the host's run logs.

## Goal-Alignment Note
- Success criterion (restated verbatim): A markdown report saved to /workspace/.worktrees/wt-test-run-resume/docs/reviews/code-fact-check-report-r1.md, structured per the code-fact-check skill, with `Commit: 824f2d66` as its first line.
- Answered: yes. All six brief items checked: the 7-state matrix plus one extra state was executed, and so were the mutation, the gates and the 2852-test name check.
- Out of scope: the confined/host run (no primitive here); review records in docs/reviews/ (context only).
- Escalate: two Mostly-accurate comment fixes (Claims 12, 13), both for-author and non-blocking. The worktree index shows staged deletions of docs/reviews/code-fact-check-report-r1..r3.md that predate this pass; this report re-creates r1 on disk.
- Decisions I made: put the "Code Fact-Check Report" heading on line 3 so that `Commit: 824f2d66` is line 1, against the skill's first-heading rule; tested the "old order" mutation with the new RUN_LOG_COUNT_RE kept, not the whole 4ad9bf7c tree.
