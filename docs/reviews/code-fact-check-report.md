# Code Fact-Check Report

**Commit:** 5f42828d
**Replication:** k=3
**Repository:** /workspace/.worktrees/wt-test-run-resume (branch feat/test-run-resume)
**Scope:** `git diff main...HEAD` plus the commit message of 5f42828d; merged from `code-fact-check-report-r1.md`, `-r2.md`, `-r3.md` (most-severe-wins, annotations by union)
**Checked:** 2026-12-08
**Total claims checked:** 21 (16 merged + 5 submitted)
**Summary:** 8 verified, 10 mostly accurate, 0 stale, 2 incorrect, 1 unverifiable

---

## Claim 1: "To stop a stuck run, use `kill -TERM` on its bats process" (and the same advice in the --resume help and the report's Next line)

**Location:** `docs/working/questions.md:166`, `scripts/run-tests.sh:49`, `scripts/test-run-report.sh:137`
**Type:** Behavioral / Error-handling
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a TERM sent to the top `bats` PID the runner `exec`s into. It does not establish what a group TERM does under `confine-tests.sh`, which could not be run here.
**Replicate verdicts:** r1=Verified · r2=Incorrect · r3=Incorrect
**Replicate annotations:** r2+r3: "the new tests pass only because `runner_bg` TERMs `timeout`, which signals the whole process group" · r2+r3: "the log does survive the TERM" · r3: "fix: name the process group, e.g. `kill -TERM -- -<pgid>`"

The top `bats` runs `bats-exec-suite` as a pipeline child (`/usr/libexec/bats-core/bats:459`). It traps only INT. So a TERM to that one PID ends it with 143, while `bats-exec-suite`, the hung test, its `sleep` and the `.bats/lock` flock all live on. The report then still says "(in progress)" (r3 `probe-term.out`, r2 logs), and `--resume` would exit 1 with "another run-tests.sh run is in progress".

**Evidence:** `scripts/run-tests.sh:528` `exec bats "${bats_args[@]}" "${files[@]}"`; `/usr/libexec/bats-core/bats:454-464`; `/home/node/.claude/jobs/34c110b8/tmp/cfc-r3/probe-term.out`
**Legibility-target:** for-author

---

## Claim 2: "only two-digit printable ASCII codes are decoded, since a wider code point cannot be told from the digits that follow it" / "a non-ASCII character shows as bats wrote it ("-2014" for an em dash, say)"

**Location:** `scripts/lib/run-log.sh:47-50`, `scripts/test-run-report.sh:22-23`, commit 5f42828d Notes
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `run_log_decode` on names that bats 1.8.2 actually logged. It does not establish how many failed tests in a real run are affected.
**Replicate verdicts:** r1=Incorrect · r2=Incorrect · r3=Incorrect
**Replicate annotations:** r1+r2+r3: "an em dash (`-2014`) prints as ` 14`, `→` as `!92`, `…` as ` 26`" · r1+r3: "198 @test lines contain non-ASCII characters" · r3: "the test Q-429 hung on ends in `…`, so it prints `walk fails 26`" · r1: "display only; no count or next-command choice changes"

The decoder maps any `-XX` whose two digits are 20–7e, so it eats the first two digits of a wider code point.

**Evidence:** `scripts/lib/run-log.sh:59` `else if (c == "-" && (substr(s, 2, 2) in chr))`; `/tmp/cfc.macyk5/decode.out` (r1), `/home/node/.claude/jobs/34c110b8/tmp/cfc-r3/decode.out`
**Legibility-target:** for-author

---

## Claim 3: "bats writes " " as "_" and any other non-alphanumeric character as "-<hex code point>""

**Location:** `scripts/lib/run-log.sh:47-48`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `bats_encode_test_name` in `/usr/libexec/bats-core/bats-preprocess:4-31`.
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Incorrect (compound with claim 2)
**Replicate annotations:** r1+r2+r3: "for a name made only of letters, digits, spaces, `_` and `-`, bats writes `_` as `-5f` and then escapes that `-`, giving `-2d5f`; the decoder prints `-5f`, so `a_b-c` becomes `a-5fb-c` (67 test names)" · r1: "under the C locale bats writes bytes, not code points"

**Evidence:** `/usr/libexec/bats-core/bats-preprocess:10-11` `name="${name//_/-5f}"` then `name="${name//-/-2d}"`
**Legibility-target:** for-author

---

## Claim 4: "Folding changes no outcome for --failed: a test filtered out as passed is written as passed."

**Location:** `scripts/run-tests.sh:94-95`, commit 5f42828d
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers bats-exec-suite:204-274 and the mutation run.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Mostly accurate
**Replicate annotations:** r3: "true only for logs a --failed run wrote; for a resumed log, folding does change what --failed picks, which is its purpose" · r3: "the commit's 'after a resume, --failed would re-run every earlier pass' is imprecise: without the fold the runner keeps only files with a new failed line, so earlier failures are silently dropped and earlier passes are re-run only in those files"

**Evidence:** `scripts/run-tests.sh:94` "outcome for --failed: a test filtered out as passed is written as passed."
**Legibility-target:** for-author

---

## Claim 5: "a chain of resumes ends in a log that holds every test's result"

**Location:** `scripts/run-tests.sh:93`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers runner-started runs.
**Replicate verdicts:** r1=Mostly accurate · r2=Verified · r3=Verified
**Replicate annotations:** r1: "true once that log is folded; on disk the fold waits for the next --failed or --resume (the report folds in memory)" · r1: "tests bats writes no line for (a failed setup_file, a file that does not parse) never get a result"

**Evidence:** `scripts/run-tests.sh:300-306` (fold before read)
**Legibility-target:** for-author

---

## Claim 6: "run_log_newest <dir>: the name of the newest run log, as bats picks it (the first of `ls -1r`)"

**Location:** `scripts/lib/run-log.sh:11-13`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the function body and `bats-exec-suite:227`.
**Replicate verdicts:** r1=Mostly accurate · r2=— · r3=Mostly accurate
**Replicate annotations:** r1+r3: "the function lists only `*.log`; bats takes the first entry of `ls -1r` whatever its name, so they agree only while the directory holds nothing else"

**Evidence:** `scripts/lib/run-log.sh:16` `find "$1" -maxdepth 1 -type f -name '*.log'`
**Legibility-target:** for-author

---

## Claim 7: "<state> being passed, failed, or "status-filtered <filter>" for a test that a --filter-status run (--failed, --resume) did not run because of its result in the run before"

**Location:** `scripts/lib/run-log.sh:6-9`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers bats-exec-suite:247-274.
**Replicate verdicts:** r1=Verified · r2=— · r3=Mostly accurate
**Replicate annotations:** r3: "status-filtered lines also come from bats carrying over the previous log's status-filtered lines for the same filter, not only from a result"

**Evidence:** `/usr/libexec/bats-core/bats-exec-suite:271-274` (carry-over loop)
**Legibility-target:** for-author

---

## Claim 8: "Counting a file's tests takes `bats --count` per file (about 5 s for the whole suite)."

**Location:** `scripts/test-run-report.sh:21-22`
**Type:** Performance
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Measured under load average 6–17 on 16 cores.
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Unverifiable
**Replicate annotations:** r1: "15.4 s per-file, 15.9 s as one call" · r2: "11.4 s" · r3: "13–17 s per-file; the runner's own single call 9–14 s, against the same 5 s claim in its header" · r1+r2: "per-file costs about the same as the runner's single call"

**Evidence:** `scripts/test-run-report.sh:21` "Counting a file's tests takes `bats --count` per file (about 5 s for the"
**Legibility-target:** for-author

---

## Claim 9: "Exit status: 0 when a report was printed, 1 when there is no recorded run."

**Location:** `scripts/test-run-report.sh:25`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the argument case statement.
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** r1+r2+r3: "omits exit 2 for a bad argument"

**Evidence:** `scripts/test-run-report.sh:37` `*) echo "Usage: $0" >&2; exit 2 ;;`
**Legibility-target:** for-author

---

## Claim 10: "kill_hung_run: start the runner on alpha + hang in the background, …, then TERM it."

**Location:** `test/scripts/run-tests.bats` (kill_hung_run comment)
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the helper and its three callers.
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** r1+r2+r3: "runs whatever files the caller passes; one caller adds gamma" · r1: "its TERM goes to `timeout`, which passes it on to the group"

**Evidence:** `test/scripts/run-tests.bats` `runner_bg "$BATS_TEST_TMPDIR/killed.out" "$@"`
**Legibility-target:** for-author

---

## Claim 11: "That log was folded in turn before its own successor started, so one level always suffices"

**Location:** `scripts/run-tests.sh:91-93`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers runs started through the runner; only --failed and --resume write status-filtered lines, and each folds first.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r3: "with the runner's fold disabled, the report's single-level fold is not enough and the resume-of-a-killed-resume test fails"

**Evidence:** `scripts/run-tests.sh:300-306`; mutation runs (r1 `mut-tests.out`, r3 `mut.out`)
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 12: "bats takes the first name of `ls -1r` there as the previous log, whatever its suffix"

**Location:** `scripts/run-tests.sh:301-302`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers bats-exec-suite:227.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

**Evidence:** `/usr/libexec/bats-core/bats-exec-suite:227` `read ... BATS_PREVIOUS_RUNLOG_FILE < <(ls -1r "$BATS_RUN_LOGS_DIRECTORY")`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 13: --resume help: exit codes 1/0/2, "combines with --jobs", "A Ctrl-C'd run cannot be resumed: bats deletes its log"

**Location:** `scripts/run-tests.sh:38-50`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the flag parsing, the shared check block, a `--resume --jobs 2` probe and bats-exec-suite:355-358.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Q-429's rerun line redirects to the same `.bats/q429-run.out` and overwrites the first attempt's output; the run log is unaffected"

**Evidence:** `/usr/libexec/bats-core/bats-exec-suite:355-358` `rm "$BATS_RUNLOG_FILE"`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 14: test-run-report.sh "writes nothing", tries the lock "for an instant", next-command choice

**Location:** `scripts/test-run-report.sh:15-19`, `:134-143`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the script body; the in-progress Next line's advice is Claim 1.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

**Evidence:** `scripts/test-run-report.sh:55` `! flock -n "$RUN_LOCK" true 2>/dev/null`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 15: Commit body: "5 new tests … with the fold disabled, the two fold tests fail … run-tests.bats and eval-helpers-gating.bats pass, as do shellcheck and hermeticity-lint"; Q-429 "2,807" and "3 + 6 + 13 + 1 = 23"

**Location:** commit 5f42828d; `docs/working/questions.md:170`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the counts and runs reproducible in the container.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified (compound; r3 sub-claim 21a "after a resume, --failed would re-run every earlier pass" = Mostly accurate, carried in Claim 4)
**Replicate annotations:** r1: "2,807 = 2842 tests on main minus 35 gated" · r1+r2+r3: "the fast suite holds 2435 tests (counted, not re-run)"

**Evidence:** `git log -1 --format=%B 5f42828d`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 16: Q-429 host observations (about 1,200 recorded, per-file failure split, the 15-minute stall) and "The fast suite passes: 2435 ok"

**Location:** `docs/working/questions.md:170`; commit 5f42828d
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** Low
**Verification mode:** static
**Scope:** Needs the host's run logs and a full fast-suite run.
**Replicate verdicts:** r1=Unverifiable · r2=Unverifiable · r3=Unverifiable
**Replicate annotations:** none

**Evidence:** none reachable from the review sandbox
**Legibility-target:** for-orchestrator-synthesis

---

## Claims Requiring Attention

- **Incorrect:** Claim 1 (kill -TERM advice), Claim 2 (name decoding)
- **Mostly accurate:** Claims 3, 4, 5, 6, 7, 8, 9, 10, 15

## Escalations

- `docs/working/questions.md:166`, `scripts/test-run-report.sh:137`: the TERM advice leaves a stuck run holding the lock, which is the Q-429 case. Raised by r2 and r3; addressee: orchestrator (author fix).
- `scripts/lib/run-log.sh:59`: garbled failed-test names in the report. Raised by r1 and r3; addressee: orchestrator (author fix).

## Verdict stability

16 clusters. All replicates agreed on 9 of them. They disagreed on 7: Claim 1 (V/I/I), Claim 3 (MA/MA/I compound), Claim 4 (V/V/MA), Claim 5 (MA/V/V), Claim 7 (V/—/MA), Claim 8 (MA/MA/U) and Claim 15 (V/V/V-with-MA-subclaim). Agreement rate: 9/16 = 56%.

---

## Submitted Claims

## Claim 17: "`bats --count` in bats 1.8.2 only preprocesses the files as text and runs none of their code, so test-run-report.sh (which runs outside the confinement wrapper) executes no suite code."

**Submitted by:** security-reviewer
**Location:** `scripts/test-run-report.sh:105`
**Type:** Behavioral / Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers bats 1.8.2's `--count` path for the given files: no top-level code, no `$(...)` in test names or bodies, no `setup_file`, no `setup_suite.bash` and no test bodies run. It does not establish which `bats` binary `test-run-report.sh` finds on PATH. It also does not establish that the report's other reads (`.bats/last-run`, the run logs) are free of side effects, which was not part of the claim.

The report calls `bats --count` once per selected file:

```bash
# scripts/test-run-report.sh:105
  total="$(bats --count "$f" 2>/dev/null)" || total="?"
```

In bats 1.8.2, test gathering reads each file only through the text preprocessor. It keeps only the `bats_test_function` lines the preprocessor prints:

```bash
# /usr/libexec/bats-core/bats-exec-suite:122-124, :172
      if [[ ! "$line" =~ ^bats_test_function\  ]]; then
        continue
      fi
...
    done < <(BATS_TEST_FILTER="$filter" bats-preprocess "$filename")
```

`bats-preprocess` reads the file as one string, `<<<"$(<"$test_file")"` (`/usr/libexec/bats-core/bats-preprocess:110`), and prints lines with `printf`. Its only `eval` writes the fixed name `test_tags` or `file_tags` (`bats-preprocess:43-47`). The count mode exits before any file is sourced:

```bash
# /usr/libexec/bats-core/bats-exec-suite:285-288
if [[ -n "$count_only_flag" ]]; then
  printf '%d\n' "${test_count}"
  exit
fi
```

`setup_suite.bash` is sourced only later, at `bats-exec-suite:390-402` (`source "$setup_suite_file"`), and `bats-exec-file` is started only after that.

The executed probe used a `.bats` file with a top-level `touch`, a top-level `$(touch …)`, a `setup_file`, a `$(...)` inside a test name and a body that touches a file, plus a `setup_suite.bash` next to it that touches a file when sourced and when run. `bats --count` printed `2` and created no marker. The control run (plain `bats`) created all seven markers. Run 2026-12-08T21:24:24Z in a temp dir, exit 0.

**Evidence:** `scripts/test-run-report.sh:105`, `/usr/libexec/bats-core/bats-exec-suite:120-181`, `/usr/libexec/bats-core/bats-exec-suite:285-288`, `/usr/libexec/bats-core/bats-exec-suite:390-402`, `/usr/libexec/bats-core/bats-preprocess:43-47`, `/usr/libexec/bats-core/bats-preprocess:78-118`, /home/node/.claude/jobs/34c110b8/tmp/fc-submitted-logs/claim17-bats-count.log
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 18: "The fold runs only after `flock -n 9` has succeeded."

**Submitted by:** security-reviewer
**Location:** `scripts/run-tests.sh:272-284`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the order of the lock and the fold in `scripts/run-tests.sh` (`--failed` and `--resume`). It does not establish that `test-run-report.sh` holds the lock. That script reads and folds in memory without the lock and never writes the fold back, as its header says. It also does not cover a writer that ignores the flock.

Every path past the lock block either holds the lock or exits before the fold:

```bash
# scripts/run-tests.sh:272-284
if command -v flock > /dev/null && mkdir -p "$RUN_LOG_DIR" 2>/dev/null &&
   { : > "$RUN_LOG_ANCHOR"; } 2>/dev/null && { exec 9> "$RUN_LOCK"; } 2>/dev/null; then
  if ! flock -n 9; then
    echo "another run-tests.sh run is in progress in this checkout" >&2
    exit 1
  fi
  recording=true
elif [[ "$failed_only" == true || "$resume" == true ]]; then
  echo "ERROR: $mode_flag: cannot write the run log under ${RUN_LOG_DIR#"$REPO_ROOT"/} (or flock is missing)" >&2
  exit 1
else
  echo "WARNING: ...; running without recording (--failed will not see this run)" >&2
fi
```

(The excerpt is complete for the block; the third echo is shortened, not cut.) The fold sits inside `if [[ "$failed_only" == true || "$resume" == true ]]` at `:289`, further down:

```bash
# scripts/run-tests.sh:304-309
  if [[ -n "$prev_log" && -f "$RUN_LOG_DIR/$prev_log" ]] &&
     grep -q '^status-filtered ' "$RUN_LOG_DIR/$last_log"; then
    fold_tmp="$(mktemp "$REPO_ROOT/.bats/fold.XXXXXX")"
    run_log_folded "$RUN_LOG_DIR/$last_log" "$RUN_LOG_DIR/$prev_log" > "$fold_tmp"
    mv -f -- "$fold_tmp" "$RUN_LOG_DIR/$last_log"
  fi
```

The only path that runs without the lock is the `else` (warning) branch, and it is reachable only when neither mode flag is set, so the fold block is skipped on it.

The executed probe used a temp copy of the runner with a two-log fixture whose newest log holds a `status-filtered missed` line. Another process held `.bats/lock` (`flock .bats/lock sleep 15`). `run-tests.sh --resume` exited 1 with "another run-tests.sh run is in progress", the log's sha256 was unchanged, and no `fold.*` temp file was left behind. With the holder stopped by PID, the same command folded the line to `passed` and ran the one missing test (exit 0). Run 2026-12-08T21:24:55Z.

**Evidence:** `scripts/run-tests.sh:272-284`, `scripts/run-tests.sh:286-309`, /home/node/.claude/jobs/34c110b8/tmp/fc-submitted-logs/claim18-lock-before-fold.log
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 19: "The fold replaces a status-filtered line only with a passed/failed line from the previous log; an unresolved line stays as it is and is never turned into passed."

**Submitted by:** security-reviewer
**Location:** `scripts/lib/run-log.sh:28-45`
**Type:** Behavioral / Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the line mapping of `run_log_folded`: what replaces a resolved line, that an unresolved line is kept, and the exact key match on file plus test. It does not establish the comment's other clause, "a test bats listed twice is printed once". That holds only for resolved tests: the probe shows an unresolved test listed twice is still printed twice, which the runner's `sort -u` and the report's per-key `awk` then absorb. When the previous log holds both a `passed` and a `failed` line for one test, the later line wins.

```bash
# scripts/lib/run-log.sh:34-44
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

(Excerpt ends :44; the enclosing `run_log_folded` closes at :45, read.) The table `r` is filled only from `passed` and `failed` lines of `<prev>` and stores each line exactly as written. An unresolved line falls through to `{ print }`. With no `<prev>` file, the function `cat`s the log unchanged (`:30-33`).

The executed probe sourced the branch's `scripts/lib/run-log.sh`. The previous log held a passed test, a failed test, one test with only a `status-filtered` line, and one test with both passed and failed lines. The new log held status-filtered lines for all of them, plus an unknown test (twice) and one plain passed line. Output: passed→`passed`, failed→`failed`, both the unknown test and the test that was only status-filtered before kept their `status-filtered missed` lines (the unknown one twice), the double-result test became `failed` (the last line), and the plain passed line was printed as it was. No unresolved line became `passed`. Run 2026-12-08T21:24:45Z, exit 0.

**Evidence:** `scripts/lib/run-log.sh:19-45`, /home/node/.claude/jobs/34c110b8/tmp/fc-submitted-logs/claim19-fold.log
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 20: "Under --resume, files whose tests all have results must still be handed to bats, because bats writes the status-filtered lines the fold needs only for tests it was handed; dropping them would leave the resumed log incomplete. Finished files run no setup_file or tests (bats-exec-file exits early when nothing is selected)."

**Submitted by:** performance-reviewer
**Location:** `scripts/run-tests.sh:330-338`; `/usr/libexec/bats-core/bats-exec-file:261-283`, `/usr/libexec/bats-core/bats-exec-file:338-352`
**Type:** Behavioral / Performance
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers bats 1.8.2 writing status-filtered lines for the tests it was handed, and the early exit of `bats-exec-file` for a file with nothing selected (no `setup_file`, no tests). It does not establish that a finished file costs nothing. It is still preprocessed during test gathering, and a `bats-exec-file` process still starts for it before exiting. It also does not cover how the category and report gating further down in the runner treat these files.

bats writes a `status-filtered` line for each gathered test it filters out. It gathers tests only from the files it is handed:

```bash
# /usr/libexec/bats-core/bats-exec-suite:259-273
    filtered_tests=()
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

Lines are carried over (`last_filtered_tests`) only for lines that were already `status-filtered` with the same filter in the previous log, not for its `passed`/`failed` lines. After the runner's fold, those carried lines are exactly the ones the fold could not resolve, so they cannot supply a dropped file's results. The runner hands bats every file of the last run that still exists:

```bash
# scripts/run-tests.sh:330-338
    while IFS= read -r file; do
      [[ -z "$file" ]] && continue
      if [[ -f "$file" ]]; then
        candidates+=("$file")
      else
        echo "--resume: $file no longer exists; left out"
      fi
    done < <(sed '1,2d' "$LAST_RUN")
```

`bats-exec-file` exits before preprocessing, sourcing or `setup_file` when the test list holds nothing for its file:

```bash
# /usr/libexec/bats-core/bats-exec-file:343-347
# don't run potentially expensive setup/teardown_file
# when there are no tests to run
if [[ ${#tests_to_run[@]} -eq 0 ]]; then
  exit 0
fi
```

(`bats_preprocess_source` and `bats_run_setup_file` come after it, at `:352-355`.)

The executed probe used two files with marker-writing `setup_file`s and a previous log in which `done.bats` had all its tests passed. When bats was handed both files with `--filter-status missed`, the new log held `status-filtered missed …done.bats test_d1` plus `passed …todo.bats test_t1`, and only `todo-setup_file-ran` was created. When bats was handed only `todo.bats`, the new log held only the `todo.bats` line, with no record of `done.bats`. Run 2026-12-08T21:25:24Z, both runs exit 0.

**Evidence:** `scripts/run-tests.sh:330-338`, `/usr/libexec/bats-core/bats-exec-suite:207-283`, `/usr/libexec/bats-core/bats-exec-file:261-283`, `/usr/libexec/bats-core/bats-exec-file:338-360`, /home/node/.claude/jobs/34c110b8/tmp/fc-submitted-logs/claim20-finished-files.log
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 21: "The 5 new tests add about 2.8 s to test/scripts/run-tests.bats."

**Submitted by:** performance-reviewer
**Location:** `test/scripts/run-tests.bats:513-676`
**Type:** Performance
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers wall time and bats' per-test timing (`-T`) on this container at load average ≤1. It does not establish timings on the owner's host or under heavy load. It also does not explain one outlier in an unchanged test, noted below.

The order of magnitude is right, but on this container the figure is about 1.9 s, not 2.8 s, so 2.8 s overstates it by roughly 45%. Measurements:

- The 5 new tests alone (`bats -T --filter '^--resume'`), three runs: the per-test times sum to 1.81, 1.79 and 1.81 s. Wall time was 2.06, 2.05 and 2.07 s, which includes bats' fixed start-up cost, paid once per file either way.
- The whole file, main against HEAD, built from `git archive` of each commit: main walls were 5.64, 5.82, 5.86, 5.89 and 5.82 s (31 tests). Three of the five HEAD runs were clean, at 8.13, 7.81 and 7.72 s (36 tests). On the `-T` runs, the HEAD-minus-main difference in summed per-test time was 1.85 s and 1.80 s, of which the 5 `--resume` tests accounted for 1.78 and 1.81 s. The mean clean wall difference is about 1.9 s.
- The other two HEAD runs took 10.68 and 10.63 s. In the timed one, the unchanged test "--failed re-runs only the last run's failures, then reports none left" took 3155 ms instead of its usual ~270 ms. That is one slow run of an old test, not a cost of the new tests. It was not investigated.

The largest of the new tests are the two that start a run, wait for the hang fixture to park and kill it: about 0.6 s each (paraphrased — no quote available because these figures are bats `-T` output, which is in the captured logs, not source). A "precise version" would be "about 2 s".

Commands: `timeout 300 bats -T --filter '^--resume' test/scripts/run-tests.bats` in cwd `/workspace/.worktrees/wt-test-run-resume` (2026-12-08T21:25:35Z, exit 0 ×3), and `timeout 400 bats [-T] test/scripts/run-tests.bats` in temp copies of main and HEAD (2026-12-08T21:25:54Z and 21:26:32Z, bats exit 0 on every run).

**Evidence:** `test/scripts/run-tests.bats:513-676`, /home/node/.claude/jobs/34c110b8/tmp/fc-submitted-logs/claim21-timing.log, /home/node/.claude/jobs/34c110b8/tmp/fc-submitted-logs/claim21-full-file-main-vs-head.log, /home/node/.claude/jobs/34c110b8/tmp/fc-submitted-logs/claim21-full-file-timed.log
**Legibility-target:** for-author

---

