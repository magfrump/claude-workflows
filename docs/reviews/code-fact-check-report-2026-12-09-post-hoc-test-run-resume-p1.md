Commit: 8289e352

# Code Fact-Check Report

**Repository:** claude-workflows (worktree wt-2026-12-09-post-hoc-review-test-run-resume, HEAD 8289e352)
**Scope:** `git diff f975ba97cb2c^1 f975ba97cb2c -- scripts test guides docs/working/questions.md` (partial, labelled: post-hoc review of the hand merge of feat/test-run-resume; docs/reviews/* of the merge are context only)
**Checked:** 2026-12-09
**Replication:** k=1 (loop pass, decision 031)
**Total claims checked:** 33
**Summary:** 30 verified, 1 mostly accurate, 0 stale, 0 incorrect, 2 unverifiable

Hallucination log (`docs/reviews/hallucination-patterns.md`, 11 entries) read first; no claim below matches a logged pattern.

## Execution provenance

All executed probes ran with cwd `/tmp/tmp.UhaCgjNUD4/2026-12-09-post-hoc-review-test-run-resume/fc` (written `$S` below) against copies of the worktree's scripts in temp repos under `$S`, `TMPDIR=$S/tmp`, locale C.UTF-8, bats 1.8.2. Every probe ran under `timeout`; no process of this pass remained afterwards (checked with `pgrep -af $S`).

| ID | Command | Exit | Time (UTC) | Output |
|---|---|---|---|---|
| E1 | `TMPDIR=$S/tmp timeout 600 bats -f 'resume\|test-run-report\|resumed' <wt>/test/scripts/run-tests.bats` | 0 (10/10 ok) | 2026-12-09T09:22:28Z | `$S/logs/bats-resume.txt` |
| E2 | `bash probe1.txt <wt>` (regex/encode/count-regex/verdict/fold/results/names) | 0 | 09:22:43Z | `$S/logs/probe1.txt` (script `$S/probe1.txt`) |
| E3 | `timeout 120 bash probe2.txt <wt> $S` (leaf kill, report while running, TERM to bats alone, TERM to the group) | 0 | 09:23:03Z | `$S/logs/probe2.txt` |
| E4 | `timeout 90 bash probe3.txt <wt> $S` (SIGINT to the run's group, then --resume and report) | 0 | 09:23:30Z | `$S/logs/probe3.txt` |
| E5 | `timeout 120 bash probe4.txt <wt> $S` (fold failure and fold success, temp file and mode) | 0 | 09:23:41Z | `$S/logs/probe4.txt` |
| E6 | `timeout 60 bash probe5.txt <wt> $S` (--resume over an unresolved `status-filtered failed` line) | 0 | 09:25:02Z | `$S/logs/probe5.txt` |
| E7 | `timeout 500 bash probe6.txt <wt>` (run_log_count vs `bats --count` for all 138 repo .bats files) | 0 | 09:25:52Z | `$S/logs/probe6.txt` |

---

## Claim 1: "A log line is "<state> <absolute file>\t<encoded test name>", <state> being passed, failed, or "status-filtered <filter>": a test a --filter-status run (--failed, --resume) skipped for its result in the log before, or carried over from that log's own status-filtered lines for the same filter."

**Location:** `scripts/lib/run-log.sh:5-8`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the line format bats 1.8.2 writes for results and for status-filtered lines, and the same-filter carry-over; does not establish formats of other bats versions.

bats-exec-test writes results as `printf "%s %s\t%s\n" "$state" "$BATS_TEST_FILENAME" "$BATS_TEST_NAME" >>"$BATS_RUNLOG_FILE"` (`/usr/libexec/bats-core/bats-exec-test:186`), `$state` being `failed` (:176) or `passed` (:182); `BATS_TEST_NAME` is the encoded function name (`line="${line#* }"`, `/usr/libexec/bats-core/bats-exec-suite:126`) and the file is made absolute by `expand_path "$filename" 'filename'` (`/usr/libexec/bats-core/bats:416`). Skipped tests: `printf "status-filtered %s %s\n" "$filter_status" "$line" >>"$BATS_RUNLOG_FILE"` (bats-exec-suite:267); carry-over: `"status-filtered $filter_status"*) ... last_filtered_tests+=(...)` (:247-248) re-written at :272-274, while `"status-filtered "*) # ignore other status-filtered lines` (:250) drops other filters' lines.

**Evidence:** `/usr/libexec/bats-core/bats-exec-test:176-186`, `/usr/libexec/bats-core/bats-exec-suite:120-127,240-274`, `/usr/libexec/bats-core/bats:415-416`

---

## Claim 2: "bats takes the first name of `ls -1r` in <dir>, whatever its suffix; listing only *.log is the same pick while the runner keeps <dir> to logs (the fold's temp file is elsewhere). `sed -n 1p` reads all input, so sort cannot SIGPIPE."

**Location:** `scripts/lib/run-log.sh:10-13`
**Type:** Behavioral / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers bats' pick, the location of the runner's temp file, and sed's full read; does not establish equality for hand-placed dot-files or non-regular entries in the log directory (excluded by the "keeps <dir> to logs" qualifier).

bats: `read ... BATS_PREVIOUS_RUNLOG_FILE < <(ls -1r "$BATS_RUN_LOGS_DIRECTORY")` (`/usr/libexec/bats-core/bats-exec-suite:227`). The runner's temp file: `fold_tmp="$(mktemp "$REPO_ROOT/.bats/fold.XXXXXX")"` (`scripts/run-tests.sh:306`), while `RUN_LOG_DIR="$REPO_ROOT/.bats/.bats/run-logs"` (`scripts/run-tests.sh:141`), so the temp file is in `.bats/`, not the log directory. `sed -n 1p` has no `q`, so it reads to EOF (`scripts/lib/run-log.sh:16`).

**Evidence:** `scripts/lib/run-log.sh:14-17`, `scripts/run-tests.sh:141,306`, `/usr/libexec/bats-core/bats-exec-suite:227`

---

## Claim 3: "run_log_folded <log> <prev>: <log> with each status-filtered line whose test has a result in <prev> ... replaced by that result, once per test; other lines as they are. No <prev> file: <log>."

**Location:** `scripts/lib/run-log.sh:19-21`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers replacement, de-duplication of replaced tests, pass-through of unresolved lines, and the missing/directory/empty `<prev>` cases; does not establish behaviour when `<log>` and `<prev>` are the same path (output is empty, E2), which both callers exclude (`scripts/run-tests.sh:298`, `scripts/test-run-report.sh:54`).

Code: `if (t in r) { if (!(t in shown)) print r[t]; shown[t] = 1; next }` (`scripts/lib/run-log.sh:40`), `if [[ ! -f "$prev" ]]; then cat -- "$log"` (:26-27). E2: a log with two `status-filtered missed ... test_a` lines over a prev holding `failed ... test_a` printed `failed ... test_a` once, kept the unresolved `test_b` line and the `passed test_c` line; prev given as `"$d/"` (a directory, as `run-tests.sh:314` passes when prev-log is empty) and an empty prev both returned the log unchanged.

**Evidence:** `scripts/lib/run-log.sh:24-44`, `$S/logs/probe1.txt` (E2)

---

## Claim 4: "FILENAME, not NR == FNR, tells the files apart: a --failed or --resume run that skipped nothing and ended no test leaves an empty log; with that as <prev> NR == FNR would hold for every line of <log>."

**Location:** `scripts/lib/run-log.sh:30-32`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the empty-prev case and that bats creates such an empty file; does not establish behaviour when prev and log are the same path (see Claim 3).

bats opens the log for append even with no lines to write: `done >>"$BATS_RUNLOG_FILE"` (`/usr/libexec/bats-core/bats-exec-suite:274`), so an empty file exists. The awk keys on `FILENAME == ARGV[1]` (`scripts/lib/run-log.sh:34`); E2's empty-prev fold returned all four log lines; E1 test 9 ("a resume whose previous log is empty") passed.

**Evidence:** `scripts/lib/run-log.sh:33-43`, `/usr/libexec/bats-core/bats-exec-suite:270-274`, `$S/logs/probe1.txt`, `$S/logs/bats-resume.txt`

---

## Claim 5: "run_log_results ...: one line per test of the files <last-run> lists, "<state>\t<file>\t<encoded name>", from <log> folded over <prev>; the last line wins for a test written twice. Its line count is the number of tests the run recorded."

**Location:** `scripts/lib/run-log.sh:46-51`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers format, file filter, last-wins, and sort; "recorded" includes tests whose only line is an unresolved status-filtered line (by design, see Claim 15), and does not establish behaviour for file paths containing a tab.

`($2 in want) { r[$2 "\t" $3] = $1 }` then `END { for (k in r) print r[k] "\t" k }` piped to `sort -t$'\t' -k2,2 -k3,3` (`scripts/lib/run-log.sh:57-59`). E2 output: three lines `failed/status-filtered missed/passed` for test_a/b/c, one per test, sorted.

**Evidence:** `scripts/lib/run-log.sh:52-60`, `$S/logs/probe1.txt`

---

## Claim 6: ".bats/last-run, written before each recorded run: "expected=<bats --count>", "prev-log=<newest log then>", then one selected file per line."

**Location:** `scripts/lib/run-log.sh:62-64`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the writer; does not establish anything about runs that exit before the writer (e.g. --failed with nothing to re-run), which write no last-run.

`echo "expected=$expected"; echo "prev-log=$(newest_log)"; printf '%s\n' "${files[@]}"` inside `if [[ "$recording" == true ]]` (`scripts/run-tests.sh:523-533`), just before `exec bats` (:538); `run_log_files() { sed '1,2d' "$1"; }` (`scripts/lib/run-log.sh:66`).

**Evidence:** `scripts/run-tests.sh:523-538`, `scripts/lib/run-log.sh:65-66`

---

## Claim 7: "run_log_verdict ...: unresolved: a skipped test's earlier result is gone; bats carries the line into every later resume, so only a full run helps. partial: results do not match the count (or none was recorded) ... complete: otherwise."

**Location:** `scripts/lib/run-log.sh:68-73`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the three outcomes and their order (unresolved before partial); "or none was recorded" yields partial only when the expected count is non-zero (expected 0 with no results is complete, E2 `v2=complete`).

`if grep -q $'^status-filtered missed\t' ... echo unresolved; elif [[ ! "$2" =~ $RUN_LOG_COUNT_RE || "$n" -ne "$2" ]]; then echo partial; else echo complete` (`scripts/lib/run-log.sh:78-80`). Carry-over into later `missed` runs: bats-exec-suite:247-248,272-274. E2: `v1=complete`, `v3=unresolved`, `v4=partial` (expected `01`). E1 tests 8 and 10 exercise unresolved, incl. short+unresolved.

**Evidence:** `scripts/lib/run-log.sh:75-81`, `$S/logs/probe1.txt`, `$S/logs/bats-resume.txt`

---

## Claim 8: "RUN_LOG_COUNT_RE: a count bash compares as decimal."

**Location:** `scripts/lib/run-log.sh:73-74`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers leading zeros (rejected, so no octal reading) and the 18-digit bound (below 2^63); does not establish anything about counts above 18 digits (rejected → partial).

`RUN_LOG_COUNT_RE='^(0|[1-9][0-9]{0,17})$'` (`scripts/lib/run-log.sh:74`). E2: `0` and `999999999999999999` accepted; `00`, `007`, `08`, `1000000000000000000`, `9223372036854775807`, `-1`, empty rejected.

**Evidence:** `scripts/lib/run-log.sh:74`, `$S/logs/probe1.txt`

---

## Claim 9: "The two test lines bats 1.8.2's preprocessor recognises, copied from bats-preprocess: `@test "name" {` (BATS_TEST_PATTERN) and `fn() { # @test` (BATS_TEST_PATTERN_COMMENT, unanchored as there)."

**Location:** `scripts/lib/run-log.sh:83-87`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers string identity of both patterns with the installed bats-preprocess after bash quoting; does not establish identity with other bats versions.

E2 sourced both and compared the expanded strings: `TEST_RE identical`, `COMMENT_RE identical`. Source: `BATS_TEST_PATTERN_COMMENT="[[:blank:]]*([^[:blank:]()]+)..."` (`/usr/libexec/bats-core/bats-preprocess:35`), no `^`, as in `scripts/lib/run-log.sh:87`.

**Evidence:** `scripts/lib/run-log.sh:86-87`, `/usr/libexec/bats-core/bats-preprocess:34-35`, `$S/logs/probe1.txt`

---

## Claim 10: "run_log_count <file>: how many tests bats would find in it."

**Location:** `scripts/lib/run-log.sh:89`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers unfiltered counts for all 138 .bats files in this repo; does not establish equality under bats tag/name filters, files with NUL bytes, or files whose bodies print a line starting `bats_test_function`.

E7: for each of 138 files, `run_log_count` equalled `bats --count`: `files=138 mismatches=0`.

**Evidence:** `scripts/lib/run-log.sh:90,123-137`, `$S/logs/probe6.txt`

---

## Claim 11: "run_log_encode ...: set <var> to bats 1.8.2's log name for a test named <name>, a copy of bats_encode_test_name in bats-preprocess. ... in a UTF-8 locale "!90" and "←" both encode as "-2190"."

**Location:** `scripts/lib/run-log.sh:92-95`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers identity with bats' function for ASCII, `_`, `-`, quotes, em dash, `←`, `é` in C.UTF-8 and C; does not establish that the report's locale equals the run's (encoding is locale-dependent: `é` is `test_é` in C.UTF-8 and `test_-c3-a9` in C, so a report run under another locale than the run shows encoded names).

E2 ran both functions on 8 names in 2 locales: all `same`; `!90` → `test_-2190` and `←` → `test_-2190` in C.UTF-8. The only textual difference is `"'$char"` vs `\'"$char"` (`scripts/lib/run-log.sh:111` vs `/usr/libexec/bats-core/bats-preprocess:25`), the same argument.

**Evidence:** `scripts/lib/run-log.sh:96-117`, `/usr/libexec/bats-core/bats-preprocess:4-32`, `$S/logs/probe1.txt`

---

## Claim 12: "run_log_names ...: found and named as bats' preprocessor does (either test line, quotes around the name stripped, CRs dropped)"

**Location:** `scripts/lib/run-log.sh:119-122`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers both line forms, one leading/trailing quote stripped, CR removal, and a last line without newline; does not establish NUL-byte handling (bats' `$(<file)` drops NULs).

Code mirrors preprocess: `line="${line//$'\r'/}"`, `name="${BASH_REMATCH[1]#[\'\"]}"`, `name="${name%[\'\"]}"` (`scripts/lib/run-log.sh:126,130-131`; preprocess :81,83-84). E2: `@test "q1" {\r`, `'q2'`, unquoted `q3`, and an unterminated `fn() { # @test` gave `q1 q2 q3 fn`, count 4.

**Evidence:** `scripts/lib/run-log.sh:123-137`, `/usr/libexec/bats-core/bats-preprocess:79-113`, `$S/logs/probe1.txt`

---

## Claim 13a: "--resume  Finish a stopped run: run only the tests of its files its log holds no result for (bats --filter-status missed)."

**Location:** `scripts/run-tests.sh:39-40`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Incorrect-class:** n/a (Mostly accurate; comment/help text, behaviour harmless)
**Scope:** Covers the normal chain (results and folded status-filtered lines); does not hold for a test whose only line is an unresolved `status-filtered failed` line, which the runner counts as a result but bats' `missed` filter ignores and re-runs.

bats' `missed` filter skips only tests in `failed_tests`/`passed_tests` or same-filter carry-over, and `"status-filtered "*) # ignore other status-filtered lines` (`/usr/libexec/bats-core/bats-exec-suite:216-218,250`); the runner counts every line of `run_log_results`, unresolved `status-filtered failed` included (`scripts/run-tests.sh:316-317`). E6: a log holding only `status-filtered failed ... test_a` whose prev-log was deleted: report said `Recorded 1 of 2 tests: 1 passed`, the runner printed `1 of 2 tests recorded; running the rest`, then bats ran `1..2`, `ok 1 a`, `not ok 2 b`. Reachable only after a log of the chain is deleted by hand (none is pruned); the extra re-run is of a test that passed. Precise version: "...holds no result for, plus any test whose only line is a status-filtered failed line no remaining log resolves".

**Evidence:** `scripts/run-tests.sh:314-317,502`, `/usr/libexec/bats-core/bats-exec-suite:216-218,240-268`, `$S/logs/probe5.txt` (E6)

---

## Claim 13b: "No category flag, FILE or --failed (exit 2). Exit 1: no run or log of its own, a last-run file outside test/ or none left, a lost earlier result (see "Resumed logs"), or .bats/ unwritable; 0 when nothing is left."

**Location:** `scripts/run-tests.sh:40-44`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers each listed exit path; does not establish an exhaustive list (a held lock exits 1 per the lock paragraph; a failing fold exits with awk's status 2, E5; bats' own status follows a run).

Paths: :189-198 (exit 2), :281-283, :292-301, :319-321, :342-345, :348-351 (exit 1), :330-333 (exit 0). E1 tests 3, 4, 7, 8 assert 1/2/0 outcomes; E5 shows the fold-failure exit `rc=2`.

**Evidence:** `scripts/run-tests.sh:189-198,281-351`, `$S/logs/bats-resume.txt`, `$S/logs/probe4.txt`

---

## Claim 13c: "A failed setup_file's tests stay without a result; a Ctrl-C'd run cannot resume (bats deletes its log)."

**Location:** `scripts/run-tests.sh:44-45`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Ctrl-C part executed; setup_file part static (no run-log write on bats-exec-file's setup_file failure path); does not establish setup_file behaviour under --jobs.

`rm "$BATS_RUNLOG_FILE"` when `BATS_INTERRUPTED` (`/usr/libexec/bats-core/bats-exec-suite:355-357`, set by `trap 'BATS_INTERRUPTED=true' INT` :301). E4: SIGINT to the run's group left `logs after INT: []`; `--resume` then exited 1 (`no recorded run`). The setup_file failure path prints `not ok ... failed` (bats-exec-file:148) and writes no run-log line (the only writer is bats-exec-test:186).

**Evidence:** `/usr/libexec/bats-core/bats-exec-suite:301,355-357`, `/usr/libexec/bats-core/bats-exec-file:129-154`, `$S/logs/probe3.txt`

---

## Claim 14: "Resumed logs: ... Before --failed or --resume reads the newest log, the runner folds it: each such line becomes the test's result in the log that run filtered from (prev-log), itself folded before ... An unresolved "missed" line may hide a failure, so --failed and --resume refuse that log (run_log_verdict); an unresolved "failed" line was a pass."

**Location:** `scripts/run-tests.sh:84-90`
**Type:** Behavioral / Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers fold timing, the "itself folded before" chain (prev was the newest log when the producing --failed/--resume run started, and that start folded it), refusal of unresolved missed, and "failed line was a pass" (bats writes `status-filtered failed` only for tests in `passed_tests` or same-filter carry-over); does not establish what --resume does with an unresolved failed line (see 13a).

Fold at `scripts/run-tests.sh:304-312` precedes `run_log_verdict` (:315) and `exec bats` (:538); refusal at :319-321. Filter `failed`: `! bats_binary_search "$1" "passed_tests"` (bats-exec-suite:206-208). E1 tests 1, 2, 8 pass; E5 shows the on-disk fold resolving `status-filtered missed` lines.

**Evidence:** `scripts/run-tests.sh:304-321`, `/usr/libexec/bats-core/bats-exec-suite:204-274`, `$S/logs/bats-resume.txt`, `$S/logs/probe4.txt`

---

## Claim 15: "When .bats/ cannot be written (or flock is missing), the runner warns and runs without the lock or recording, and --failed and --resume exit 1."

**Location:** `scripts/run-tests.sh:95-97`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the branch; does not establish the warn-and-run text for --failed/--resume (they error instead, as the sentence says).

`elif [[ "$failed_only" == true || "$resume" == true ]]; then echo "ERROR: $mode_flag: ..."; exit 1; else echo "WARNING: ... running without recording ..."` (`scripts/run-tests.sh:281-286`).

**Evidence:** `scripts/run-tests.sh:273-286`

---

## Claim 16: "--failed needs a complete run, --resume an incomplete one; both read the log bats' --filter-status will read, folded first"

**Location:** `scripts/run-tests.sh:288-289`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the verdict gates and the fold; does not establish bats' pick in the same-second case (refused at :298).

`--failed` exits on `partial` (:324-326), `--resume` exits 0 on `complete` (:330-333); both read `newest_log` (`run_log_newest`, Claim 2) and fold at :304-312.

**Evidence:** `scripts/run-tests.sh:290-333`

---

## Claim 17: "The temp file sits outside the log directory (bats takes its first name as the previous log), is removed if the fold fails, and gets the log's mode."

**Location:** `scripts/run-tests.sh:302-303`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers location, removal under `set -e` via the EXIT trap, and mode; the trap clobbers no earlier EXIT trap (none is set in run-tests.sh or the sourced hermetic-env.bash/run-log.sh before :307); does not establish removal on SIGKILL.

`trap 'rm -f -- "$fold_tmp"' EXIT` ... `chmod --reference=...` ... `mv -f` ... `trap - EXIT` (`scripts/run-tests.sh:307-311`); grep found no other `trap` in run-tests.sh, test/lib/hermetic-env.bash, scripts/lib/run-log.sh. E5: with prev unreadable, awk failed, runner exited 2 and `.bats/` held no `fold.*`; on success the folded log kept mode `-rw-------` and held `passed`/`failed` lines.

**Evidence:** `scripts/run-tests.sh:304-312`, `$S/logs/probe4.txt`

---

## Claim 18: "The same results and verdict the report reads (lib/run-log.sh)."

**Location:** `scripts/run-tests.sh:313`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers identical calls; does not establish identical inputs when the runner has just folded the log on disk (the report re-folds in memory, which yields the same lines).

Runner: `run_log_results "$RUN_LOG_DIR/$last_log" "$RUN_LOG_DIR/$prev_log" "$LAST_RUN"` and `run_log_verdict "$results" "$expected"` (`scripts/run-tests.sh:314-315`); report: same two calls (`scripts/test-run-report.sh:64,74`).

**Evidence:** `scripts/run-tests.sh:314-315`, `scripts/test-run-report.sh:64,74`

---

## Claim 19: "Each must still pass the FILE check: a checkout copied with its .bats/ would otherwise run the original's suites as its own."

**Location:** `scripts/run-tests.sh:334-335`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the outside-test/ refusal; does not establish handling of a file inside this test/ that was renamed.

`path="$(test_file_path "$file")" || { echo "--resume: .bats/last-run names a file this checkout does not run..."; exit 1; }` (`scripts/run-tests.sh:342-345`). E1 test 7 passed.

**Evidence:** `scripts/run-tests.sh:225-242,336-347`, `$S/logs/bats-resume.txt`

---

## Claim 20: "It prints how many tests have a result and how many failed, which files are complete, partway or not started, each failed test's name, and what comes next, by the runner's own rule (run_log_verdict in lib/run-log.sh)."

**Location:** `scripts/test-run-report.sh:9-11`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the printed parts and that Next follows `run_log_verdict` when stopped; while running, Next is the running advice whatever the verdict.

`next="$(run_log_verdict "$results" "$expected")"` (`scripts/test-run-report.sh:74`), branches :137-147. E1 tests 1, 3, 6, 8, 10 assert these lines.

**Evidence:** `scripts/test-run-report.sh:64-147`, `$S/logs/bats-resume.txt`

---

## Claim 21: "It reads .bats/last-run and the last two run logs and writes nothing. It tries the run lock for an instant, so a run started then can fail to lock."

**Location:** `scripts/test-run-report.sh:12-13`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the file accesses and the lock probe (only when the lock file exists, so flock creates nothing); does not establish that prev-log is always the second-newest name (same-second runs exit early at :54).

`flock -n "$RUN_LOCK" true` guarded by `[[ -f "$RUN_LOCK" ]]` (`scripts/test-run-report.sh:49-50`); reads at :42-45, :64; no redirect to a file anywhere in the script.

**Evidence:** `scripts/test-run-report.sh:37-64`

---

## Claim 22: "A file's total is counted from the file as it is now, as bats' preprocessor finds tests, running no bats and no test code; after an edit it can differ from the run's. A failed name no longer in its file shows in bats' encoding."

**Location:** `scripts/test-run-report.sh:14-16`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the counting (Claim 10) and the encoded-name fallback; does not establish the other case of encoded output: a report run under a locale other than the run's encodes non-ASCII names differently (Claim 11), so those names also show encoded.

`total="$(run_log_count "$f")"` (:99); `echo "  ...: ${name_of["$f"$'\t'"$id"]:-$id}"` (:132). E1 test 6 shows decoded non-ASCII names; E7 counts match bats.

**Evidence:** `scripts/test-run-report.sh:95-133`, `$S/logs/bats-resume.txt`, `$S/logs/probe6.txt`

---

## Claim 23: "Exit status: 0 when a report or a one-line state was printed, 1 when .bats/last-run is missing, 2 for a bad argument."

**Location:** `scripts/test-run-report.sh:18-19`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the three designed exits; does not establish statuses of `set -e` aborts (e.g. an unreadable test file).

`exit 2` (:31), `exit 1` (:39), `exit 0` (:60) and normal end. E1 test 3 (`[ "$status" -eq 1 ]` with no run), E4 (`report rc=0` one-line state).

**Evidence:** `scripts/test-run-report.sh:28-61`, `$S/logs/bats-resume.txt`, `$S/logs/probe3.txt`

---

## Claim 24: "The last run left no log of its own: it was stopped before any test ended, a Ctrl-C deleted it, or it started in the same second as the run before."

**Location:** `scripts/test-run-report.sh:58`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the Ctrl-C cause (executed) and the others statically; does not establish the cause in a given case.

E4 printed this line after a SIGINT run. Same-second: bats writes `${BATS_RUNLOG_DATE}-$count.log` ranking below (bats-exec-suite:229-231).

**Evidence:** `scripts/test-run-report.sh:54-61`, `$S/logs/probe3.txt`

---

## Claim 25: "To end a stuck test, kill that test's own process (the leaf under bats-exec-test in ps -ef --forest); bats ends the test and goes on, recording it as the test returns (usually failed). To stop the run, TERM its process group ...; a TERM to the bats process alone leaves the run and its lock alive. Not Ctrl-C, which makes bats delete this log."

**Location:** `scripts/test-run-report.sh:138`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers an unconfined run started in its own process group; does not establish the process-group layout under `scripts/confine-tests.sh` (bwrap `--unshare-pid`/unshare, not available here), and "usually failed" depends on the test (E3's fixture used a bare `wait`, so h2 was recorded `passed`).

E3: killing h2's `sleep` → log gained `passed ... test_h2` and h3 started (run went on); the report said `(in progress)`; `kill -TERM <bats pid>` → `bats process gone`, `lock HELD`, bats-exec-suite/file/test still in the group; `kill -TERM -- -<pgid>` → `lock FREE`, 0 processes, log kept. Cause: `exec bats-exec-suite ... | bats_test_count_validator | formatter` runs as children of the bats process (`/usr/libexec/bats-core/bats` tail), which has no TERM handling. E4 covers Ctrl-C.

**Evidence:** `scripts/test-run-report.sh:137-138`, `/usr/libexec/bats-core/bats` (final `exec bats-exec-suite` pipeline), `$S/logs/probe2.txt`, `$S/logs/probe3.txt`

---

## Claim 26: "If a resume adds no result, a setup_file failed or a file did not parse" / "$unresolved test(s) a --resume skipped have no earlier result (a log of the chain is gone)"

**Location:** `scripts/test-run-report.sh:140,142`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the causes bats offers for a missing line (only bats-exec-test:186 writes results) and the unresolved cause; does not establish a resume that is itself stopped again (also adds no result).

Unresolved: a `status-filtered missed` line survives the fold only when prev lacks the result (`scripts/lib/run-log.sh:35-40`).

**Evidence:** `scripts/test-run-report.sh:139-142`, `/usr/libexec/bats-core/bats-exec-test:186`

---

## Claim 27a: "A full confined run takes hours, and a pipe into `tail` shows nothing until it ends"

**Location:** `guides/test-hermeticity.md:144`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Low
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** The `tail` half follows from `tail -10` printing at EOF; the duration needs a confined host run (no bwrap/unshare primitive here).

Paraphrased — no quote available because the duration is a host observation recorded in Q-429, not code.

**Evidence:** `guides/test-hermeticity.md:144`, `docs/working/questions.md` (Q-429)

---

## Claim 27b: "`scripts/test-run-report.sh` reports the results so far ..., and `scripts/run-tests.sh --resume` (under the same wrapper) runs only the tests a stopped run left without a result. Stop a stuck run by its process group, never with Ctrl-C, which makes bats delete the log; while the run goes, `scripts/test-run-report.sh` says how."

**Location:** `guides/test-hermeticity.md:144`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Same as Claims 13a, 25 and 13c (incl. 13a's unresolved-failed edge); does not establish behaviour inside the confinement wrapper.

See E1, E3, E4; running advice at `scripts/test-run-report.sh:137-138`.

**Evidence:** `guides/test-hermeticity.md:144`, `$S/logs/probe2.txt`, `$S/logs/probe3.txt`

---

## Claim 28: Q-429: "rerun the same line with `--resume` in place of `--all` (it appends to the same output file). If one test hangs, kill that test's own process ...: bats ends that test and goes on ... To stop the whole run, TERM its process group ... A TERM to the bats process alone leaves the run and its lock alive. Never Ctrl-C, which makes bats delete the log." with the command `... scripts/run-tests.sh --all >> .bats/q429-run.out 2>&1; scripts/test-run-report.sh`

**Location:** `docs/working/questions.md` (Q-429 hunk, lines 166-170)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers `>>` appending and the stop/resume mechanics (unconfined, E3/E4); does not establish the command on a checkout with no `.bats/` yet (the shell opens `.bats/q429-run.out` before the runner creates the directory, so the line fails there; the host checkout already has `.bats/` from two recorded attempts), nor confined process-group layout.

The command uses `>>` (append). Mechanics as in Claim 25.

**Evidence:** `docs/working/questions.md` (Q-429), `scripts/run-tests.sh:274`, `$S/logs/probe2.txt`, `$S/logs/probe3.txt`

---

## Claim 29: Q-429: "two attempts each recorded about 1,200 of the 2,807 tests, with the same 23 failures ... The first run also failed `build-loop-check.bats` "floor fails closed when main's walk fails…", and the second sat on that same test for 15+ minutes."

**Location:** `docs/working/questions.md` (Q-429 hunk, line 172)
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** Low
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Named files and the test exist (`test/scripts/build-loop-check.bats:310`, `test/auto-approve-allowed-commands.bats`, `test/cc-isolated-functions.bats`, `test/guides-paste-check.bats`, `test/scripts/board.bats`); the counts are host results (today's `bats --count` over all files is 2853, after later additions).

Paraphrased — no quote available because the figures come from host runs not in this repo.

**Evidence:** `test/scripts/build-loop-check.bats:310`

---

## Claim 30: "hang_fixture <path>: a fast suite whose second test parks in a sleep (pid in $T/sleep.pid) while $T/hang exists and passes otherwise, and whose third fails."

**Location:** `test/scripts/run-tests.bats:517-519`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the fixture body; nothing beyond.

`if [ -f "$BATS_TEST_DIRNAME/../hang" ]; then sleep 20 & echo $! > "$BATS_TEST_DIRNAME/../sleep.pid"; wait; fi` and `@test "h3" { false; }`, with the fixture in `$T/test/` (`fixture()`, :47-51).

**Evidence:** `test/scripts/run-tests.bats:47-51,520-525`

---

## Claim 31: "kill_hung_run ...: The TERM goes to timeout, which passes it to the whole process group (a TERM to bats alone would leave the run and its lock)." / runner_bg: "$! is timeout's pid afterwards. A TERM to timeout reaches its whole process group"

**Location:** `test/scripts/run-tests.bats:536-539`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers GNU timeout without `--foreground`, as runner_bg uses it; the parenthetical executed in E3.

`timeout -s TERM 60 env -i ... bash "$T/scripts/run-tests.sh" "$@" ... &` (:83-85); tests 1, 2, 5, 8 call kill_hung_run, assert `rc -eq 143` and `wait_unlocked`, and pass (E1).

**Evidence:** `test/scripts/run-tests.bats:76-92,536-553`, `$S/logs/bats-resume.txt`, `$S/logs/probe2.txt`

---

## Claim 32: Test-internal comments: "its log holds only bats' status-filtered lines for the three tests the first run recorded" (test 2); "Only the two failures re-run: the earlier segment's passes were folded in as passes" (test 1); "What a --failed run that skipped nothing and was killed before its first test ended leaves: an empty log" (test 9); "A resume's log that skipped gamma ... and was stopped before beta ended" (test 10); report(): "run the copied test-run-report.sh as in_runner runs the runner".

**Location:** `test/scripts/run-tests.bats:521-781` (comments within the new tests)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers that each test does what its comment says and passes; test 9's "empty log" relies on bats-exec-suite:274 creating the file.

All ten new tests pass (E1); test 1 asserts `1..2` with only `alpha flaky` and `h3`; test 9 builds the empty log with `: >`; report() uses the same `env -i` PATH stripping as in_runner (:59-69 vs :528-535).

**Evidence:** `test/scripts/run-tests.bats:59-69,527-535`, `$S/logs/bats-resume.txt`

---

## Claims Requiring Attention

### Incorrect
(none)

### Stale
(none)

### Mostly Accurate
- **Claim 13a** (`scripts/run-tests.sh:39-40`): "--resume runs only the tests its log holds no result for" — a test whose only line is an unresolved `status-filtered failed` line is counted as a result (recorded, a pass) but bats' `missed` filter ignores that line and re-runs the test (E6: "1 of 2 tests recorded; running the rest" then `1..2`). Help/comment text only; reachable only after a chain log is deleted by hand; the re-run test is one that passed. Add the qualifier or leave as is.

### Unverifiable
- **Claim 27a** (`guides/test-hermeticity.md:144`): "a full confined run takes hours" needs a confined host run.
- **Claim 29** (`docs/working/questions.md`, Q-429): host-run counts (1,200 of 2,807, 23 failures, 15+ minute hang) need the host's output.

## Goal-Alignment Note
- Success criterion (restated verbatim): Every checkable claim in the scoped diff's comments, help text, guide and question text is verdicted with evidence, in the code-fact-check schema, saved to the report path above.
- Answered: 33 claims across run-log.sh, run-tests.sh, test-run-report.sh, run-tests.bats, the guide and Q-429, 30 Verified (26 with executed evidence or bats source), 1 Mostly accurate (13a), 2 Unverifiable (host data). All 12 brief items covered: bats-exec-suite/preprocess/exec-test source compared; patterns and encoder string- and output-identical; fold edge cases (empty prev, prev as directory, same path) executed; temp-file trap, removal and mode executed; leaf kill, TERM to bats alone, TERM to the group and Ctrl-C executed.
- Out of scope: Considered overrides (no pruning, GNU find/bash 4.4, teardown_file, leftover process, report lock probe, per-file totals now, two booleans, 5f42828d message) not re-filed; design quality; docs/reviews/* of the merge.
- Escalate: None. Two residues worth a line for the synthesis, not findings: (1) the report encodes non-ASCII failed names differently when run under a locale other than the run's (Claims 11, 22 Scope); (2) the Q-429 command line fails on a checkout without `.bats/` (the redirect opens first), harmless on the host, which has it (Claim 28 Scope). Confined (bwrap/unshare) process-group behaviour was not executable here.
