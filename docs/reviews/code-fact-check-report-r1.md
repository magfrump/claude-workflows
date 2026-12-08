Commit: 5f42828d

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-test-run-resume (branch feat/test-run-resume)
**Scope:** `git diff main...HEAD` (docs/working/questions.md, scripts/lib/run-log.sh, scripts/run-tests.sh, scripts/test-run-report.sh, test/scripts/run-tests.bats, test/skills/eval-helpers-gating.bats) plus the commit message of 5f42828d
**Checked:** 2026-12-08
**Total claims checked:** 29
**Summary:** 19 verified, 6 mostly accurate, 0 stale, 2 incorrect, 2 unverifiable

Hallucination-pattern log (`docs/reviews/hallucination-patterns.md`) read first. Its recurring class is "a specific test count quoted in a commit message that the suites do not contain". Every count in this branch was checked against that pattern (5 new tests, 2,807, 2435 fast), and all of them match `bats --count`.

Execution provenance: all probes ran in `/tmp/cfc.macyk5` (a `mktemp -d` dir; `good/`, `mut/` and `mut2/` are `git archive 5f42828d` copies). Captured output sits in that dir: `decode.out`, `reallog.txt`, `count-timing.out`, `good-tests.out`, `mut-tests.out`, `mut2.out`, `myprobe.out`, `lint.out`, `fastcount.out`, with timestamps in `*.ts`. I was told not to write any file but this report, so the logs were not copied to `docs/reviews/execution-logs/`, and they are ephemeral. No probe process was left running; I checked with `ps` before reporting.

---

## Claim 1: "The run log under `.bats/` keeps each result as its test ends … To stop a stuck run, use `kill -TERM` on its bats process, not Ctrl-C, which makes bats delete the log."

**Location:** `docs/working/questions.md:166`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers bats 1.8.2 writing a log line per test at test end, deleting the log on SIGINT and keeping it on TERM to the top process. Does not establish what Ctrl-C does under `scripts/confine-tests.sh` (bwrap/unshare may change signal delivery), and the host run was not reproduced.

bats appends a line as each test ends: `printf "%s %s\t%s\n" "$state" "$BATS_TEST_FILENAME" "$BATS_TEST_NAME" >>"$BATS_RUNLOG_FILE"` (`/usr/libexec/bats-core/bats-exec-test:186`). On SIGINT, `trap 'BATS_INTERRUPTED=true' INT` (`bats-exec-suite:301`) feeds the exit trap:

```bash
# /usr/libexec/bats-core/bats-exec-suite:355-358
  if [[ -d "$BATS_RUN_LOGS_DIRECTORY" && -n "${BATS_INTERRUPTED:-}" ]]; then
    # aborting a test run with CTRL+C does not save the runlog file
    rm "$BATS_RUNLOG_FILE"
  fi
```
(excerpt ends :358; enclosing `bats_suite_exit_trap` continues to :360 — read)

Executed: the branch's tests TERM a hung run (`kill -TERM "$pid"`, `test/scripts/run-tests.bats:547`) and then read 3 recorded results from the surviving log (`:562`). They pass (`good-tests.out`, `ok` for all 43; command `timeout 500 bats test/scripts/run-tests.bats test/skills/eval-helpers-gating.bats`, cwd `/tmp/cfc.macyk5/good`, rc=0, 2026-12-08T21:06Z).

**Evidence:** `/usr/libexec/bats-core/bats-exec-test:186`, `/usr/libexec/bats-core/bats-exec-suite:301,331-360`, `test/scripts/run-tests.bats:539-552,562`, `/tmp/cfc.macyk5/good-tests.out`

---

## Claim 2a: "2,807 tests"

**Location:** `docs/working/questions.md:172`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the runner's expected count for `--all` at main's current tip. Does not establish main's tip at the moment the host ran, or that the host had no generated reports.
**Legibility-target:** for-orchestrator-synthesis

On this branch, `bats --count` over all 138 files gives 2847 (`count-timing.out`). The branch adds 5 tests, so main has 2842. Report gating leaves out `test/skills/code-review-format.bats` (17) and `test/skills/draft-review-format.bats` (18), 35 tests in total, and 2842 − 35 = 2807. That is the `expected=` the runner writes (`scripts/run-tests.sh:517`: `expected="$(bats --count "${files[@]}" 2>/dev/null)"`, over the files left after gating). The per-suite split also adds up: 3 + 6 + 13 + 1 = 23. `test/guides-paste-check.bats` holds 13 tests, and the named test exists at `test/scripts/build-loop-check.bats:298`.

**Evidence:** `scripts/run-tests.sh:383-425,517`, `test/scripts/build-loop-check.bats:298`, `/tmp/cfc.macyk5/count-timing.out`

---

## Claim 2b: "two attempts each recorded about 1,200 of the 2,807 tests, with the same 23 failures … the second sat on that same test for 15+ minutes. It passes in about a second without confinement"

**Location:** `docs/working/questions.md:172`
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers nothing beyond the internal arithmetic and test existence (Claim 2a). Does not establish the host results, which live in the host's `.bats/` logs.
**Legibility-target:** for-orchestrator-synthesis

The results are host observations, and this container has no confinement primitive (paraphrased — no quote available because the claim covers absence of host data in this sandbox). Checking them needs the host's `.bats/.bats/run-logs/*.log`, or `scripts/test-run-report.sh` run on the host.

**Evidence:** `docs/working/questions.md:172`

---

## Claim 3: "A log line is "<state> <absolute file>\t<encoded test name>", <state> being passed, failed, or "status-filtered <filter>" for a test that a --filter-status run … did not run because of its result in the run before."

**Location:** `scripts/lib/run-log.sh:6-9`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the line shapes bats 1.8.2 writes. Does not establish the file part's absoluteness when bats is handed relative paths outside the runner (the runner always passes absolute paths).
**Legibility-target:** for-orchestrator-synthesis

bats writes results at `bats-exec-test:186` (quoted in Claim 1) and filtered lines as `printf "status-filtered %s %s\n" "$filter_status" "$line" >>"$BATS_RUNLOG_FILE"` (`bats-exec-suite:267`). A real run wrote `passed /tmp/cfc.macyk5/r/t.bats\ttest_a_-2014_b` (`reallog.txt`). One addition the comment leaves out: bats also re-emits the previous log's same-filter `status-filtered` lines, for files outside this run as well (`bats-exec-suite:271-274`). So a status-filtered line can stand for an earlier filtered line as well as an earlier result.

**Evidence:** `/usr/libexec/bats-core/bats-exec-suite:261-274`, `/tmp/cfc.macyk5/reallog.txt`

---

## Claim 4: "run_log_newest <dir>: the name of the newest run log, as bats picks it (the first of `ls -1r`)"

**Location:** `scripts/lib/run-log.sh:11-17`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers equivalence when the directory holds only regular `*.log` files. Does not establish equivalence when other entries are present, or `ls`/`sort` collation differences across locales.
**Legibility-target:** for-author

```bash
# scripts/lib/run-log.sh:14-17
run_log_newest() {
  [[ -d "$1" ]] || return 0
  find "$1" -maxdepth 1 -type f -name '*.log' -printf '%f\n' | sort -r | sed -n 1p
}
```

bats takes the first entry of `ls -1r` whatever its type or suffix (`IFS='' read -d $'\n' -r BATS_PREVIOUS_RUNLOG_FILE < <(ls -1r "$BATS_RUN_LOGS_DIRECTORY")`, `bats-exec-suite:227`). This helper keeps only regular `*.log` files. The two agree only while the directory holds nothing else, which the runner keeps true (Claim 10). The precise version is "as bats picks it, given only .log files in the directory". The text was moved from `scripts/run-tests.sh` unchanged.

**Evidence:** `scripts/lib/run-log.sh:11-17`, `/usr/libexec/bats-core/bats-exec-suite:227`

---

## Claim 5: "run_log_folded <log> <prev>: print <log> with each "status-filtered ..." line replaced by that test's result line in <prev> …; a test with no result in <prev> keeps its line, and a test bats listed twice is printed once. With no <prev> file, <log> as it is."

**Location:** `scripts/lib/run-log.sh:19-22`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the awk logic in `run_log_folded` (whole function, :28-45). Does not establish dedupe of an unresolved status-filtered line, which is printed each time bats wrote it.
**Legibility-target:** for-orchestrator-synthesis

```awk
# scripts/lib/run-log.sh:35-43
    NR == FNR {
      if ($0 ~ /^(passed|failed) /) { t = $0; sub(/^[a-z]+ /, "", t); r[t] = $0 }
      next
    }
    /^status-filtered [a-z]+ / {
      t = $0; sub(/^status-filtered [a-z]+ /, "", t)
      if (t in r) { if (!(t in shown)) print r[t]; shown[t] = 1; next }
    }
    { print }
```

With no prev file, `if [[ ! -f "$prev" ]]; then cat -- "$log"` (:30-33). A resolved duplicate prints once through `shown`. An unresolved one falls through to `{ print }` every time, which the comment's "a test bats listed twice is printed once" does not cover. Both consumers dedupe downstream: `sort -u` at `scripts/run-tests.sh:317` and the `r[...]` map at `scripts/test-run-report.sh:74`.

**Evidence:** `scripts/lib/run-log.sh:28-45`, `scripts/run-tests.sh:315-317`, `scripts/test-run-report.sh:71-76`

---

## Claim 6: "bats' status-filtered line keeps only the filter, not the result, so a resumed run's log alone cannot say which earlier tests failed, and bats' own --filter-status failed would count every one of them as not passed."

**Location:** `scripts/lib/run-log.sh:24-27`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `status-filtered missed` lines read by a later `--filter-status failed`. Does not establish the behaviour for `status-filtered failed` lines (bats carries those over and excludes them).
**Legibility-target:** for-orchestrator-synthesis

bats ignores status-filtered lines of another filter: `"status-filtered "*) # ignore other status-filtered lines` (`bats-exec-suite:250`). Under `failed`, it runs every test not in `passed_tests` (`! bats_binary_search "$1" "passed_tests"`, :207-209).

Executed: in `mut2/` I left the runner's on-disk fold out (replaced the `mv` at `scripts/run-tests.sh:308` with `rm`). I then ran `timeout 300 bats -f 'folded log serves --failed' test/scripts/run-tests.bats` (cwd `/tmp/cfc.macyk5/mut2`, exit 1, 2026-12-08T21:09Z). The `--failed` run re-ran `ok 1 h1` (a pass, status-filtered by the resume) alongside `h3`. It also dropped `alpha.bats` entirely, losing the `alpha flaky` failure, because the runner's own `failed_files` reads only `failed ` lines (`scripts/run-tests.sh:457`).

**Evidence:** `/usr/libexec/bats-core/bats-exec-suite:206-219,247-251`, `scripts/run-tests.sh:457`, `/tmp/cfc.macyk5/mut2.out`

---

## Claim 7a: "bats writes " " as "_" and any other non-alphanumeric character as "-<hex code point>""

**Location:** `scripts/lib/run-log.sh:48-49`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `bats_encode_test_name` in bats 1.8.2 under C.UTF-8 and C. Does not establish the encoding under other locales.
**Legibility-target:** for-author

```bash
# /usr/libexec/bats-core/bats-preprocess:9-13
  if [[ ! "$name" =~ [^[:alnum:]\ _-] ]]; then
    name="${name//_/-5f}"
    name="${name//-/-2d}"
    name="${name// /_}"
    result+="$name"
```
(excerpt ends :13; enclosing `bats_encode_test_name` continues to :32 — read; the else branch writes `-%02x` per character)

Two gaps:

- **Fast path:** a name made only of alphanumerics, spaces, `_` and `-` takes the branch above. There `_` becomes `-5f`, and the second substitution then turns its dash into `-2d`, so `_` is written `-2d5f`. A real bats run logged `test_under-2d5fscore-2ddash` for "under_score-dash" (`reallog.txt`). 67 test names in this repo take this path and contain `_`.
- **Locale:** under C locale a non-ASCII character is written byte by byte (`-e2-80-94` for an em dash), not as a code point (`decode.out`).

**Evidence:** `/usr/libexec/bats-core/bats-preprocess:4-32`, `/tmp/cfc.macyk5/decode.out`, `/tmp/cfc.macyk5/reallog.txt`

---

## Claim 7b: "only two-digit printable ASCII codes are decoded, since a wider code point cannot be told from the digits that follow it."

**Location:** `scripts/lib/run-log.sh:49-50`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `run_log_decode` on names bats actually logged. Does not establish how many logged failures in a real run contain affected characters.
**Legibility-target:** for-author

```awk
# scripts/lib/run-log.sh:53,59
    BEGIN { for (i = 32; i < 127; i++) chr[sprintf("%02x", i)] = sprintf("%c", i) }
        else if (c == "-" && (substr(s, 2, 2) in chr)) { out = out chr[substr(s, 2, 2)]; s = substr(s, 4) }
```

The decoder cannot tell a wider code point apart, so it decodes its first two digits whenever they fall in 20–7e.

Executed: `LC_ALL=C.UTF-8 bash -c 'source scripts/lib/run-log.sh; run_log_decode'` on real log names (cwd `/tmp/cfc.macyk5`, rc 0, 2026-12-08T21:05Z) printed:
- `a  14 b` for "a — b" (`-2014`)
- `x !92 y` for "x → y" (`-2192`)
- `under-5fscore-dash` for "under_score-dash", from the double encoding in Claim 7a

So wider code points are not left alone as the comment implies: any code point from U+2000 to U+7EFF, which includes dashes, arrows, ellipses and ≥, is garbled. 198 `@test` lines in this repo contain non-ASCII characters.

**Evidence:** `scripts/lib/run-log.sh:51-64`, `/tmp/cfc.macyk5/decode.out`, `/tmp/cfc.macyk5/reallog.txt`

---

## Claim 8a: "--resume … run, in the files it selected, only the tests its log holds no result for (bats --filter-status missed). Like --failed it takes no category flag and no FILE …; it cannot be combined with --failed (exit 2). Exits 1 when no run is recorded or the last run left no log of its own; 0 with a message when the last run recorded every test."

**Location:** `scripts/run-tests.sh:39-46`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the listed exits. Does not establish that they are the only ones: --resume also exits 1 when the lock is held or unwritable (:274-281), when no selected file still exists (:338-341), and with bats' own status when a resumed test fails. A last-run `expected=?` never reads as complete (:325).
**Legibility-target:** for-orchestrator-synthesis

The checks are `if [[ "$failed_only" == true && "$resume" == true ]]; then … exit 2` (:194-198), the no-run and no-own-log exits 1 (:291-300), and `recorded all $expected tests; nothing to resume` with `exit 0` (:325-328). `bats_args+=(--filter-status missed)` is set at :492. Executed: tests 3 and 4 of the new section pass (`good-tests.out`), and their assertions cover exit 1 with no run, exit 0 after a complete run and the three exit-2 combinations.

**Evidence:** `scripts/run-tests.sh:194-208,289-344,492`, `test/scripts/run-tests.bats:634-664`, `/tmp/cfc.macyk5/good-tests.out`

---

## Claim 8b: "and combines with --jobs"

**Location:** `scripts/run-tests.sh:42-43`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `--resume --jobs 2` over two files with GNU parallel 20221122. Does not establish behaviour with the non-GNU-parallel fallback.
**Legibility-target:** for-orchestrator-synthesis

I added a probe test to a copy (`good/`) and ran `timeout 300 bats -f MYPROBE test/scripts/run-tests.bats` (cwd `/tmp/cfc.macyk5/good`, exit 0, 2026-12-08T21:07:34Z). The probe kills a hung run, runs `runner --resume --jobs 2`, and asserts `1..2`, `ok 1 h2`, `not ok 2 h3`, and then `Recorded 5 of 5 tests: 3 passed, 2 failed`. It passed (`myprobe.out`).

**Evidence:** `scripts/run-tests.sh:490-511`, `/tmp/cfc.macyk5/myprobe.out`

---

## Claim 8c: "A Ctrl-C'd run cannot be resumed: bats deletes its log; stop a stuck run with kill -TERM instead."

**Location:** `scripts/run-tests.sh:48-49`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Same coverage as Claim 1, plus the runner's refusal when the newest log equals prev-log. Does not establish that a Ctrl-C'd *resume* is unresumable: its predecessor's log survives, so `--resume` of the earlier run still works after a later step.
**Legibility-target:** for-orchestrator-synthesis

With the log removed (Claim 1), `newest_log` returns the previous log, and the runner refuses with `the last run left no log of its own` (:297-300). TERM is executed in tests 1, 2 and 5 (`good-tests.out`).

**Evidence:** `/usr/libexec/bats-core/bats-exec-suite:355-358`, `scripts/run-tests.sh:297-300`, `/tmp/cfc.macyk5/good-tests.out`

---

## Claim 9a: "That log was folded in turn before its own successor started, so one level always suffices"

**Location:** `scripts/run-tests.sh:92-93`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers chains of runner-started runs, where only --failed/--resume runs write status-filtered lines and each such run folds its predecessor first (:304-309). Does not establish the invariant when logs are pruned by hand (a missing prev leaves lines unresolved) or when bats is run with --filter-status outside the runner.
**Legibility-target:** for-orchestrator-synthesis

A log holds status-filtered lines only if its run used `--filter-status` (`bats-exec-suite:267,273`). The runner passes that flag only for `--failed`/`--resume` (:491-492). Those modes fold the newest log before bats starts:

```bash
# scripts/run-tests.sh:304-309
  if [[ -n "$prev_log" && -f "$RUN_LOG_DIR/$prev_log" ]] &&
     grep -q '^status-filtered ' "$RUN_LOG_DIR/$last_log"; then
    fold_tmp="$(mktemp "$REPO_ROOT/.bats/fold.XXXXXX")"
    run_log_folded "$RUN_LOG_DIR/$last_log" "$RUN_LOG_DIR/$prev_log" > "$fold_tmp"
    mv -f -- "$fold_tmp" "$RUN_LOG_DIR/$last_log"
  fi
```
(excerpt ends :309; enclosing `if` block continues to :344 — read)

So a filtered log L(n) always has a folded L(n−1). A plain run as successor leaves its filtered predecessor unfolded, but that predecessor is no longer newest and is never read. Executed: test 2 (resume of a killed resume, a two-level chain) passes (`good-tests.out`) and fails with the fold disabled (`mut-tests.out`).

**Evidence:** `scripts/run-tests.sh:289-309,491-492`, `/tmp/cfc.macyk5/good-tests.out`, `/tmp/cfc.macyk5/mut-tests.out`

---

## Claim 9b: "and a chain of resumes ends in a log that holds every test's result"

**Location:** `scripts/run-tests.sh:93-94`
**Type:** Invariant
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the folded view of the last log. Does not establish the on-disk file, or tests bats never writes a line for.
**Legibility-target:** for-author

The fold runs only when a later `--failed`/`--resume` starts (:304-309), and `test-run-report.sh` folds only in memory (`scripts/test-run-report.sh:71`). So on disk, the chain's final log still holds `status-filtered missed` lines until the next `--failed`/`--resume`. Also, a test whose `setup_file` fails or whose file does not parse never gets a line (header :78-80). A resume re-runs it, but if it keeps failing, no chain completes. The precise version is "ends in a log that, once folded, holds every result bats wrote".

**Evidence:** `scripts/run-tests.sh:74-84,304-309`, `scripts/test-run-report.sh:71`

---

## Claim 9c: "Folding changes no outcome for --failed: a test filtered out as passed is written as passed."

**Location:** `scripts/run-tests.sh:94-95`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers logs written by a --failed run, whose `status-filtered failed` lines come from passes or earlier same-filter lines, and the runner's `failed_files` and recorded counts. Does not establish behaviour if a prev log holds both a passed and a failed line for one test (same-second append).
**Legibility-target:** for-orchestrator-synthesis

Under `failed`, a test is filtered when it is in `passed_tests` or in `last_filtered_tests` (`bats-exec-suite:207-209,263`). With the prev log folded (Claim 9a), the fold writes the first kind as `passed` and keeps the second kind as it is. Either way bats excludes them again, and the runner's `recorded` count (:315-317) and `failed_files` (:457) are unchanged, since neither kind becomes `failed`.

**Evidence:** `/usr/libexec/bats-core/bats-exec-suite:204-274`, `scripts/run-tests.sh:315-317,455-470`, `scripts/lib/run-log.sh:34-44`

---

## Claim 10: "The temp file sits outside the log directory: bats takes the first name of `ls -1r` there as the previous log, whatever its suffix."

**Location:** `scripts/run-tests.sh:302-303`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers bats' prev-log pick and the temp path. Does not establish cleanup of `fold_tmp` if the script dies between `mktemp` and `mv`.
**Legibility-target:** for-orchestrator-synthesis

bats reads `ls -1r "$BATS_RUN_LOGS_DIRECTORY"` (`bats-exec-suite:227`). The temp file is `mktemp "$REPO_ROOT/.bats/fold.XXXXXX"` (:306), one level above `.bats/.bats/run-logs`, so it is on the same filesystem and the `mv` stays a rename.

**Evidence:** `/usr/libexec/bats-core/bats-exec-suite:227-232`, `scripts/run-tests.sh:306-308`

---

## Claim 11: "It reads .bats/last-run (the run's files and test count) and the newest log in .bats/.bats/run-logs/"

**Location:** `scripts/test-run-report.sh:14-16`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the reads at :48-51 and :71. Does not mention, though the code does, that it also reads the prev-log named in last-run (for the fold) and each selected test file (via `bats --count`).
**Legibility-target:** for-orchestrator-synthesis

The reads are `expected="$(sed -n 's/^expected=//p' "$LAST_RUN")"`, `last_log="$(run_log_newest "$RUN_LOG_DIR")"`, `mapfile -t files < <(sed '1,2d' "$LAST_RUN")` (:48-51), and `run_log_folded "$RUN_LOG_DIR/$last_log" "$RUN_LOG_DIR/$prev_log"` (:71).

**Evidence:** `scripts/test-run-report.sh:48-51,71,105`

---

## Claim 12: "It writes nothing"

**Location:** `scripts/test-run-report.sh:16`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers files in the checkout: the fold is in memory and there are no redirections to files. Does not cover bats' own temp dirs under `$TMPDIR` during `bats --count`, which bats creates and removes.
**Legibility-target:** for-orchestrator-synthesis

The script has no `>` to a file, no `mv` and no `mktemp`; output goes to stdout or stderr only (paraphrased — no quote available because the claim covers absence of code across the whole 144-line script). `bats --count "$f"` (:105) passes no `--filter-status`, so no status-filtered lines are written, and it reaches its exit before any test runs (`bats-exec-suite:285-288`).

**Evidence:** `scripts/test-run-report.sh:1-144`, `/usr/libexec/bats-core/bats-exec-suite:285-288`

---

## Claim 13: "does not wait for the run lock; to say whether a run is in progress it tries the lock for an instant, so a run started in that instant can exit 1 with "another run-tests.sh run is in progress""

**Location:** `scripts/test-run-report.sh:16-19`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers `flock -n` and the runner's non-blocking lock. Does not establish behaviour on filesystems without flock support (the report then says "stopped").
**Legibility-target:** for-orchestrator-synthesis

The report probes with `[[ -f "$RUN_LOCK" ]] && command -v flock > /dev/null && ! flock -n "$RUN_LOCK" true 2>/dev/null` (:55-56). The runner takes `if ! flock -n 9; then echo "another run-tests.sh run is in progress in this checkout" >&2; exit 1` (`scripts/run-tests.sh:274-276`). The `-f` guard means `flock` never creates the lock file.

**Evidence:** `scripts/test-run-report.sh:53-58`, `scripts/run-tests.sh:272-277`

---

## Claim 14: "Counting a file's tests takes `bats --count` per file (about 5 s for the whole suite)."

**Location:** `scripts/test-run-report.sh:21`
**Type:** Performance
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers per-file vs single-call cost on this machine under load. Does not establish the figure on an idle host.
**Legibility-target:** for-author

The code does call `total="$(bats --count "$f" 2>/dev/null)" || total="?"` once per file (:105). I timed it with `bash -c` loops over the 138 files (cwd the worktree, rc 0, 2026-12-08T21:06Z, load average ~7–17 on 16 cores):
- per file: 2847 tests in 15.4 s
- one call: 15.9 s

So per-file counting costs about the same as the runner's single call, which its header also calls "about 5 s". The absolute figure depends on load; the precise version would say "about as long as the runner's own count (≈5 s idle)".

**Evidence:** `scripts/test-run-report.sh:101-114`, `/tmp/cfc.macyk5/count-timing.out`

---

## Claim 15: "a non-ASCII character shows as bats wrote it ("-2014" for an em dash, say)."

**Location:** `scripts/test-run-report.sh:22-23`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers names logged under C.UTF-8 (the runner's pin) and C. Does not establish other locales.
**Legibility-target:** for-author

The report decodes failed names with `run_log_decode` (:128). An em dash logged as `-2014` prints as ` 14`: the decoder reads `-20` as a space and leaves `14` (`decode.out`, `reallog.txt`; see Claim 7b for the command and code). Only characters whose code point starts with hex digits outside 20–7e (é = `-e9`, or any byte-wise C-locale escape such as `-e2-80-94`) show as bats wrote them. Under a UTF-8 locale, é is alphanumeric and bats writes it literally.

**Evidence:** `scripts/test-run-report.sh:125-133`, `scripts/lib/run-log.sh:51-64`, `/tmp/cfc.macyk5/decode.out`

---

## Claim 16: "Exit status: 0 when a report was printed, 1 when there is no recorded run."

**Location:** `scripts/test-run-report.sh:25`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the branches at :34-46, :60-67 and the end. Does not establish exit codes from `set -e` failures in pipelines.
**Legibility-target:** for-author

The script also exits 2 on any argument other than `-h`/`--help`: `*) echo "Usage: $0" >&2; exit 2 ;;` (:37), which the header does not list. It also exits 0, not 1, when last-run exists but the run left no log of its own, after printing a message (:60-66), which is consistent with "a report was printed". Exits 0 and 1 are executed in test 3 (`good-tests.out`).

**Evidence:** `scripts/test-run-report.sh:34-46,60-67`, `test/scripts/run-tests.bats:638-652`

---

## Claim 17: "and the command that comes next: --resume when the run stopped before its end, --failed when it ended with failures."

**Location:** `scripts/test-run-report.sh:11-12`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the four branches at :135-144. Does not establish that "ended" (recorded == expected) excludes a failing teardown_file (the known limit at `scripts/run-tests.sh:84-86`).
**Legibility-target:** for-orchestrator-synthesis

The branches print `Next: wait … then scripts/run-tests.sh --resume` while running, `--resume` when incomplete, `--failed re-runs the $failed failed tests` and `Every test passed.` (:136-143). Each wording is asserted in tests 1 and 3, which pass (`good-tests.out`).

**Evidence:** `scripts/test-run-report.sh:135-144`, `test/scripts/run-tests.bats:546,566,590,652`

---

## Claim 18: "hang_fixture <path>: a fast suite whose second test parks in a sleep (pid in $T/sleep.pid) while $T/hang exists and passes otherwise, and whose third fails."

**Location:** `test/scripts/run-tests.bats:516-518`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the fixture text and `fixture()` (writes `$T/test/<path>`, so `$BATS_TEST_DIRNAME/..` is `$T`). Does not establish behaviour if the sleep outlives 20 s.
**Legibility-target:** for-orchestrator-synthesis

The fixture is `fixture "$1" fast …`. Test h2 runs `if [ -f "$BATS_TEST_DIRNAME/../hang" ]; then sleep 20 & echo $! > "$BATS_TEST_DIRNAME/../sleep.pid"; wait; fi` (:522), and h3 is `false`. `fixture` writes to `"$T/test/$1"` (:48). The resume tests observe `ok 1 h2` / `not ok 2 h3` (`good-tests.out`).

**Evidence:** `test/scripts/run-tests.bats:47-51,520-524`

---

## Claim 19: "kill_hung_run: start the runner on alpha + hang in the background, wait for h2 to park, check the report calls it in progress, then TERM it."

**Location:** `test/scripts/run-tests.bats:536-537`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the helper body (:539-552). Does not establish which process receives TERM beyond `timeout`'s relay.
**Legibility-target:** for-author

The helper runs `runner_bg "$BATS_TEST_TMPDIR/killed.out" "$@"` (:540), on whatever files the caller passes, not fixed to alpha + hang. The removed-file test passes `test/gamma.bats` too (:668). The TERM goes to `$!`, which is `timeout`'s pid per `runner_bg`'s own comment (:77-78), and `timeout` relays it to bats. The other steps match (`wait_for "$T/sleep.pid"`, `report`, `(in progress)`, `kill -TERM`, `rc -eq 143`).

**Evidence:** `test/scripts/run-tests.bats:76-86,539-552,668`

---

## Claim 20: "Only the two failures re-run: the earlier segment's passes were folded in as passes, not left as bats' result-less status-filtered lines."

**Location:** `test/scripts/run-tests.bats:592-593`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers this test's assertions with and without the on-disk fold. Does not establish more than the fixture's five tests.
**Legibility-target:** for-orchestrator-synthesis

With the fold, `--failed` runs `1..2` (`alpha flaky`, `h3`) and the log has no `status-filtered missed` line (:596-600; passes in `good-tests.out`). Without the on-disk fold (`mut2.out`, Claim 6), it ran `h1`, an earlier pass, and lost `alpha flaky`. So the assertions do detect the folding the comment describes.

**Evidence:** `test/scripts/run-tests.bats:592-600`, `/tmp/cfc.macyk5/mut2.out`, `/tmp/cfc.macyk5/good-tests.out`

---

## Claim 21: Commit 5f42828d body: "Before --failed or --resume reads the newest log, the runner replaces those lines with their results from prev-log. That log was folded before its own successor started, so one level is enough, and a chain of resumes is covered. --failed's outcomes do not change."

**Location:** `git log -1 --format=%B 5f42828d` (Folding bullet)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Same coverage and residue as Claims 9a and 9c. The commit says "covered", not "holds every result", so Claim 9b's on-disk caveat does not apply.
**Legibility-target:** for-orchestrator-synthesis

The fold code is quoted in Claim 9a (`scripts/run-tests.sh:304-309`), and test 2's pass and mutation failure are in Claim 9a's evidence.

**Evidence:** `scripts/run-tests.sh:304-309`, `/tmp/cfc.macyk5/good-tests.out`, `/tmp/cfc.macyk5/mut-tests.out`

---

## Claim 22a: Commit body: "Tests: 5 new in test/scripts/run-tests.bats … Mutation check: with the fold disabled, the two fold tests fail. run-tests.bats and eval-helpers-gating.bats pass, as do shellcheck and hermeticity-lint."

**Location:** `git log -1 --format=%B 5f42828d` (Tests paragraph)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers this sandbox at 2026-12-08T21:06–21:10Z. Does not establish the exact mutation the author used: I replaced `run_log_folded`'s body with `cat -- "$log"`, which disables both the on-disk and the in-memory fold.
**Legibility-target:** for-orchestrator-synthesis

- **New tests:** five `@test` blocks were added (`test/scripts/run-tests.bats:554,603,634,655,666`).
- **Suites:** `timeout 500 bats test/scripts/run-tests.bats test/skills/eval-helpers-gating.bats` (cwd `/tmp/cfc.macyk5/good`): `1..43`, all ok, rc=0.
- **Mutation:** `timeout 500 bats -f resume test/scripts/run-tests.bats` (cwd `/tmp/cfc.macyk5/mut`): tests 1 and 2 `not ok`, tests 3–5 ok, rc=1.
- **Lints:** `shellcheck` on the three scripts gave rc=0, and `scripts/hermeticity-lint --root .` gave rc=0 with "139 test file(s) checked" (`lint.out`, 2026-12-08T21:10Z).

Matches prior pattern class "test count claimed in a commit message" — checked, and this one holds.

**Evidence:** `/tmp/cfc.macyk5/good-tests.out`, `/tmp/cfc.macyk5/mut-tests.out`, `/tmp/cfc.macyk5/lint.out`

---

## Claim 22b: Commit body: "The fast suite passes: 2435 ok (--jobs 8)."

**Location:** `git log -1 --format=%B 5f42828d` (Tests paragraph)
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the count: fast-tagged, non-gated files hold exactly 2435 tests (`fastcount.out`). Does not establish that they all passed. I did not run the fast suite, because of its cost and a live host run sharing the machine.
**Legibility-target:** for-orchestrator-synthesis

I counted with a `bash -c` loop over the fast-tagged, non-gated files using `bats --count` (cwd `/tmp/cfc.macyk5/good`, rc 0): `fast_total=2435`. The count matches, so this does not repeat the logged count-fabrication pattern. Confirming the pass would take `scripts/run-tests.sh --fast --jobs 8` in a scratch copy.

**Evidence:** `/tmp/cfc.macyk5/fastcount.out`

---

## Claims Requiring Attention

### Incorrect
- **Claim 7b** (`scripts/lib/run-log.sh:49-50`): the decoder does not leave wider code points alone. It decodes their first two hex digits whenever those fall in 20–7e, so "—" becomes " 14" and "→" becomes "!92". It also turns bats' double-encoded `_` (`-2d5f`) into `-5f`.
- **Claim 15** (`scripts/test-run-report.sh:22-23`): an em dash prints as " 14", not "-2014". The report's failed-test names are garbled for many non-ASCII characters (198 test lines here) and for `_` in names on bats' fast encoding path (67 names).

### Mostly Accurate
- **Claim 4** (`scripts/lib/run-log.sh:11-13`): it matches bats' `ls -1r` pick only while the directory holds nothing but regular `*.log` files.
- **Claim 7a** (`scripts/lib/run-log.sh:48-49`): bats writes `_` as `-2d5f` in names made only of alnum/space/_/-, and writes bytes, not code points, under C locale.
- **Claim 9b** (`scripts/run-tests.sh:93-94`): the final log is complete only once folded (on disk, by the next --failed/--resume), and tests bats writes no line for never complete.
- **Claim 14** (`scripts/test-run-report.sh:21`): "about 5 s" depends on load. It measured 15.4 s here, the same as the runner's single call.
- **Claim 16** (`scripts/test-run-report.sh:25`): exit 2 on a bad argument is not listed.
- **Claim 19** (`test/scripts/run-tests.bats:536-537`): the helper runs on the caller's files, not fixed to alpha + hang, and the TERM goes to `timeout`, which relays it.

### Unverifiable
- **Claim 2b** (`docs/working/questions.md:172`): checking the host partial results needs the host's run logs.
- **Claim 22b** (commit body): the 2435 count matches, but the pass needs a fast-suite run.

## Goal-Alignment Note

- **Success criterion (restated verbatim):** A markdown report saved to /workspace/.worktrees/wt-test-run-resume/docs/reviews/code-fact-check-report-r1.md, structured per the code-fact-check skill, with `Commit: 5f42828d` as its first line.
- **Answered:** all 8 focus areas.
  - (1) Fold claims: one-level Verified; chain Mostly accurate; no-outcome-change Verified.
  - (2) --resume help: exits, --jobs and Ctrl-C/TERM all Verified, executed.
  - (3) Temp-file comment: Verified.
  - (4) run_log_folded rationale: Verified, executed by mutation.
  - (5) Decode comment: encoding Mostly accurate, decoding Incorrect.
  - (6) Report header: reads/writes-nothing/lock Verified; 5 s and exit status Mostly accurate; em dash Incorrect; next commands Verified.
  - (7) Commit and Q-429: fold, 5 tests, mutation and 2,807 Verified; host partial results and 2435-pass Unverifiable.
  - (8) Test comments: hang_fixture and assertion Verified; kill_hung_run Mostly accurate.
- **Out of scope:** code quality and design. One observation that is not a claim check: the Q-429 command redirects to `.bats/q429-run.out`, so re-running "the same line with `--resume`" overwrites the first attempt's output file. The run log is unaffected.
- **Escalate:** the decode defect (Claims 7b and 15) is the one author-facing correctness issue. It affects only the readability of failed-test names in the report, not any count or command choice.
