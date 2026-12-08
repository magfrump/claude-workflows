Commit: fea67298

# Code Fact-Check Report

**Repository:** claude-workflows (worktree /workspace/.worktrees/wt-test-run-resume, branch feat/test-run-resume)
**Scope:** branch diff `git diff main...HEAD` (docs/reviews excluded), plus the messages of 5f42828d and f4f3fe78 (`git log main..HEAD`). This is the final confirming pass, Stage 1 replicate r1.
**Checked:** 2026-12-08
**Total claims checked:** 41
**Summary:** 30 verified, 4 mostly accurate, 0 stale, 5 incorrect, 2 unverifiable

Hallucination-pattern log read first (`docs/reviews/hallucination-patterns.md`). Claim 31b matches the logged class "a specific measured value quoted from a checked-in artifact set that does not contain it" (first seen 2026-08-19; see the "All 85 tests" entry, 2026-09-12).

Execution logs and probe scripts live in the scratch dir `/home/node/.claude/jobs/34c110b8/tmp/code-fact-check-report-r1/` (shortened to `$S/` below). The brief forbids editing any file except this report, so they are not under `docs/reviews/execution-logs/`. Every probe ran in its own `mktemp -d` dir under /tmp, under `timeout`. All probe dirs were removed by literal path, and no probe process is left (checked with `ps -ef`).

---

## Claim 1: "[1] waive to ~650 at the first review (491 lines with two reds open), raised to ~720 after the fix round (702 lines)"

**Location:** `docs/working/questions-archive.md:13312`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the two line counts, taken with the size-gate command of `workflows/pr-prep.md:90` at 5f42828d and f4f3fe78. Does not establish the owner's answer itself, which is a record of a human decision.
**Legibility-target:** for-orchestrator-synthesis

The gate command `git diff --numstat "$BASE"...HEAD -- ':(top)' ':(top,exclude)docs/' ':(top,exclude)runs/' ':(top,exclude,glob)test/skills/*/output/**' | awk '{ n += $1 + $2 } END { print n+0 }'` (`workflows/pr-prep.md:90`) printed 491 for `main...5f42828d`, and 702 for both `main...f4f3fe78` and `main...HEAD`. Command run in the worktree, exit 0, 2026-12-08T21:44Z.

**Evidence:** `workflows/pr-prep.md:87-91`; `docs/working/questions-archive.md:13312`

---

## Claim 2a: "If one test hangs, kill that test's own process, the leaf under `bats-exec-test` in `ps -ef --forest`: bats records it failed and goes on."

**Location:** `docs/working/questions.md:166`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers what bats 1.8.2 records after the leaf process of a hung test is killed with TERM, for four test shapes. Does not establish what happens under `scripts/confine-tests.sh` (no bwrap or unshare here), or what the Q-429 hanging test would record.
**Legibility-target:** for-author

"Goes on" holds. "Records it failed" does not hold in general. bats records the test's own result after the killed process exits:

```bash
# /usr/libexec/bats-core/bats-exec-test:186
    printf "%s %s\t%s\n" "$state" "$BATS_TEST_FILENAME" "$BATS_TEST_NAME" >>"$BATS_RUNLOG_FILE"
```

Here `state` is `failed` only when the test function did not complete (`bats-exec-test:136`), not because a child process was signalled. Results of killing the leaf `sleep` (`$S/leaf-variants.out`, `$S/kill-probe-leaf.out`, `$S/kill-probe-busyleaf.out`):

- `@test "h2" { sleep 31; }` gives `failed ... test_h2`.
- `@test "h2" { run sleep 31; [ "$status" -ne 0 ]; }` gives `passed ... test_h2`.
- `@test "h2" { sleep 31 & wait; }` gives `passed ... test_h2`. This is the branch's own `hang_fixture` shape: a bare `wait` returns 0.
- A busy loop inside the test, where the leaf is `bats-exec-test` itself, gives `failed`.

In every case the run went on to h3. A reader who kills a hung test expecting it to be marked failed can get a `passed` line. `--failed` would then never re-run that test, and the report would count it as a pass.

Commands: `timeout 200 bash $S/leaf-variants.sh /workspace/.worktrees/wt-test-run-resume` (exit 0, 2026-12-08T21:43:20Z), and `timeout 120 bash $S/kill-probe.sh <wt> leaf|busyleaf` (exit 0, 21:42:13Z and 21:42:54Z), run from the worktree. Each probe builds a copy of the repo layout in its own temp dir.

**Evidence:** `/usr/libexec/bats-core/bats-exec-test:114-186`, `/usr/libexec/bats-core/bats-exec-test:312-322`; `$S/leaf-variants.out`; `$S/kill-probe-leaf.out`; `$S/kill-probe-busyleaf.out`

---

## Claim 2b: "To stop the whole run, TERM its process group: `kill -TERM -- -<pgid>`, with the pgid from `ps -o pgid= -p <bats pid>`." (the run stops, the lock is released, the log survives)

**Location:** `docs/working/questions.md:166`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a runner started in its own process group (with `setsid`, as an interactive shell job would be): after the group TERM, every process ends, `.bats/lock` is free, the log keeps its lines, and `--resume` then runs. Does not establish behaviour under `confine-tests.sh`'s bwrap or `unshare -rn`. A static read finds no `--new-session` or pid namespace there (`scripts/confine-tests.sh:89-112`), but it was not executed.
**Legibility-target:** for-orchestrator-synthesis

`$S/kill-probe-pgid.out` shows these lines after the TERM: "processes in pgid … (none)", then "LOCK: free", then the log still holding `passed …\ttest_h1`. The test that was running (h2) got no line, so `--resume` ran it again ("1..2"). bats-exec-suite deletes the log only on INT:

```bash
# /usr/libexec/bats-core/bats-exec-suite:355-358
  if [[ -d "$BATS_RUN_LOGS_DIRECTORY" && -n "${BATS_INTERRUPTED:-}" ]]; then
    # aborting a test run with CTRL+C does not save the runlog file
    rm "$BATS_RUNLOG_FILE"
  fi
```

(excerpt ends :358; enclosing `bats_suite_exit_trap` continues to :360 — read)

Command: `timeout 120 bash $S/kill-probe.sh <wt> pgid`, exit 0, 2026-12-08T21:42:45Z.

**Evidence:** `/usr/libexec/bats-core/bats-exec-suite:331-360`; `$S/kill-probe-pgid.out`

---

## Claim 2c: "A TERM to the bats process alone leaves the run and its lock alive."

**Location:** `docs/working/questions.md:166`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a TERM to the `bash /usr/libexec/bats-core/bats` process (the runner's exec target). Does not establish the effect of a TERM to the other bats-named pipeline subshell.
**Legibility-target:** for-orchestrator-synthesis

bats runs bats-exec-suite as a pipeline (`exec bats-exec-suite … | bats_test_count_validator | formatter`, `/usr/libexec/bats-core/bats:464-466`), so killing the parent leaves the pipeline running. In `$S/kill-probe-batsonly.out`, 3 s after the TERM, bats-exec-suite, bats-exec-file, bats-exec-test and `sleep 30` are still alive, reparented to PID 1. The probe also shows "LOCK: held", a `--resume` attempt answering "another run-tests.sh run is in progress in this checkout", and the report saying "(in progress)". Command: `kill-probe.sh <wt> batsonly`, exit 0, 21:42:17Z.

**Evidence:** `/usr/libexec/bats-core/bats:454-466`; `scripts/run-tests.sh:296-301`; `$S/kill-probe-batsonly.out`

---

## Claim 2d: "Never Ctrl-C, which makes bats delete the log." / "rerun the same line with `--resume` in place of `--all` (it appends to the same output file)"

**Location:** `docs/working/questions.md:166`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers an INT sent to the run's process group (what a terminal Ctrl-C does) deleting the run log, and the `>>` redirect in the command at `docs/working/questions.md:169`. Does not establish an interactive-terminal Ctrl-C under the confinement wrapper.
**Legibility-target:** for-orchestrator-synthesis

After `kill -INT -- -<pgid>`, `$S/kill-probe-int.out` shows an empty `run-logs/` and "# Received SIGINT, aborting ...". The cause is `bats-exec-suite:355-358`, quoted in Claim 2b. The Q-429 command line is `scripts/confine-tests.sh -- scripts/run-tests.sh --all >> .bats/q429-run.out 2>&1; scripts/test-run-report.sh`, so swapping in `--resume` appends. Command: `kill-probe.sh <wt> int`, exit 0, 21:42:49Z.

**Evidence:** `/usr/libexec/bats-core/bats-exec-suite:301,355-358`; `docs/working/questions.md:169`; `$S/kill-probe-int.out`

---

## Claim 3: "two attempts each recorded about 1,200 of the 2,807 tests, with the same 23 failures: 3 … 6 … 13 … 1 …"

**Location:** `docs/working/questions.md:172`
**Type:** Configuration
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers only the internal arithmetic: 3+6+13+1 = 23, but the sentence also names a fifth failure from the first run, `build-loop-check.bats`. Does not establish the host run's counts.
**Legibility-target:** for-orchestrator-synthesis

The figures come from host runs whose logs are not in this sandbox. Paraphrased — no quote available because the claim covers host run output that exists nowhere in the repo. The part list sums to 23. Checking the rest needs the host's `.bats/.bats/run-logs/`.

**Evidence:** `docs/working/questions.md:172`

---

## Claim 4: "`scripts/test-run-report.sh` reports the results so far … `scripts/run-tests.sh --resume` … runs only the tests a stopped run left without a result. Stop a stuck run by its process group, never with Ctrl-C … `scripts/run-tests.sh --help` says how."

**Location:** `guides/test-hermeticity.md:144`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers what the sentence says the scripts do, and that `--help` prints the advice. The advice itself is checked in Claims 2a-2d and 15a/15b. Does not repeat the leaf-kill sentence, so it does not carry Claim 2a's error.
**Legibility-target:** for-orchestrator-synthesis

`--help` runs `sed -n '2,/^$/{ s/^# //; s/^#$//; p }' "$0"` (`scripts/run-tests.sh:196`). The header has no blank line before :155, so the help includes lines 51-57, which give the process-group advice.

**Evidence:** `scripts/run-tests.sh:51-57,195-198`; `scripts/run-tests.sh:531`

---

## Claim 5: "A log line is "<state> <absolute file>\t<encoded test name>" … "status-filtered <filter>": a test a --filter-status run … did not run because of its result in the log before, or one bats carried over from that log's own status-filtered lines for the same filter."

**Location:** `scripts/lib/run-log.sh:8-12`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the line formats bats 1.8.2 writes. Does not establish formats of any other bats version.
**Legibility-target:** for-orchestrator-synthesis

```bash
# /usr/libexec/bats-core/bats-exec-suite:262-274
    for line in "${all_tests[@]}"; do
      if bats_filter_test_by_status "$line" && ! bats_binary_search "$line" last_filtered_tests; then
        ...
      else
        printf "status-filtered %s %s\n" "$filter_status" "$line" >>"$BATS_RUNLOG_FILE"
      fi
    done >"$TESTS_LIST_FILE"
    for test_line in "${last_filtered_tests[@]}"; do
      printf "status-filtered %s %s\n" "$filter_status" "$test_line"
    done >>"$BATS_RUNLOG_FILE"
```

`test_line` is `"%s\t%s" "$filename" "$line"` (`bats-exec-suite:165`). Result lines come from `bats-exec-test:186`, quoted in Claim 2a.

**Evidence:** `/usr/libexec/bats-core/bats-exec-suite:165,240-274`; `/usr/libexec/bats-core/bats-exec-test:186`

---

## Claim 6: "bats takes the first name of `ls -1r` in <dir>, whatever its suffix; this lists only *.log files, which is the same pick as long as the runner keeps <dir> to logs (its fold writes its temp file elsewhere). `sed -n 1p` reads all of its input…"

**Location:** `scripts/lib/run-log.sh:14-18`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers bats' pick (`bats-exec-suite:227`) and the fold's temp path. Does not establish the same pick when `ls` and `sort` run under different collation locales, for example the report run in a user locale against a log dir with "-N.log" names.
**Legibility-target:** for-orchestrator-synthesis

bats reads `read … < <(ls -1r "$BATS_RUN_LOGS_DIRECTORY")` (`bats-exec-suite:227`). The fold uses `fold_tmp="$(mktemp "$REPO_ROOT/.bats/fold.XXXXXX")"` (`scripts/run-tests.sh:332`), which is outside `.bats/.bats/run-logs`.

**Evidence:** `scripts/lib/run-log.sh:19-22`; `/usr/libexec/bats-core/bats-exec-suite:227`; `scripts/run-tests.sh:332`

---

## Claim 7: run_log_folded "replaced by that result line, printed once however often bats listed the test. A status-filtered line whose test has no result in <prev> is printed as it is, as often as it occurs. With no <prev> file, <log> as it is."

**Location:** `scripts/lib/run-log.sh:24-28`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the awk program's three branches. Does not establish which of several result lines in <prev> is used: the last one wins (`r[t] = $0`).
**Legibility-target:** for-orchestrator-synthesis

```awk
# scripts/lib/run-log.sh:45-49
    /^status-filtered [a-z]+ / {
      t = $0; sub(/^status-filtered [a-z]+ /, "", t)
      if (t in r) { if (!(t in shown)) print r[t]; shown[t] = 1; next }
    }
    { print }
```

The no-prev branch is `cat -- "$log"` (:36-38). The fold probe (`$S/fold-probe.out`, exit 0, 21:46:28Z) turned two `status-filtered missed` lines into `passed … test_a` and `failed … test_b`.

**Evidence:** `scripts/lib/run-log.sh:34-51`; `$S/fold-probe.out`

---

## Claim 8: "bats' status-filtered line keeps only the filter, not the result, so a resumed run's log alone cannot say which earlier tests failed, and bats' own --filter-status failed would count every one of them as not passed."

**Location:** `scripts/lib/run-log.sh:30-33`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers bats' handling of `status-filtered missed` lines under the `failed` filter. Does not establish the runner's own file pre-filter, which only reads `^failed ` lines (`scripts/run-tests.sh:496`).
**Legibility-target:** for-orchestrator-synthesis

Under `failed`, `"status-filtered "*) # ignore other status-filtered lines` (`bats-exec-suite:250`) drops the missed lines, so those tests are absent from `passed_tests`, and `! bats_binary_search "$1" "passed_tests"` (:206) selects them.

**Evidence:** `/usr/libexec/bats-core/bats-exec-suite:203-221,240-254`

---

## Claim 9: run_log_results "the last line wins for a test written twice. Its line count is the number of tests the run recorded, which the runner's --failed and --resume checks and the report both use."

**Location:** `scripts/lib/run-log.sh:53-58`
**Type:** Behavioral / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the overwrite in the awk program and the two callers. Does not establish that the runner's later `--failed` file selection (`scripts/run-tests.sh:496`) uses it: that step reads the folded log directly.
**Legibility-target:** for-orchestrator-synthesis

`($2 in want) { r[$2 "\t" $3] = $1 }` (`scripts/lib/run-log.sh:64`) keeps the last state. The callers are `results="$(run_log_results …)"` at `scripts/run-tests.sh:341` and `scripts/test-run-report.sh:74`, each followed by `wc -l <<< "$results"`.

**Evidence:** `scripts/lib/run-log.sh:59-67`; `scripts/run-tests.sh:341-343`; `scripts/test-run-report.sh:74-78`

---

## Claim 10: "The @test line bats 1.8.2's preprocessor recognises (BATS_TEST_PATTERN in bats-preprocess), and an ERE for grep with the same match."

**Location:** `scripts/lib/run-log.sh:69-72`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers equality with BATS_TEST_PATTERN, and grep/bash match equality over all 138 .bats files of the repo in C.UTF-8 and C. Does not cover BATS_TEST_PATTERN_COMMENT (see Claim 11).
**Legibility-target:** for-orchestrator-synthesis

`BATS_TEST_PATTERN="^[[:blank:]]*@test[[:blank:]]+(.*[^[:blank:]])[[:blank:]]+\{(.*)\$"` (`/usr/libexec/bats-core/bats-preprocess:34`) expands inside double quotes to exactly `RUN_LOG_TEST_RE` (`run-log.sh:71`). `$S/enc-compare.sh` compared `run_log_count` with the number of `bats_test_function` lines bats-preprocess emits, file by file: "files=138 tests=2850 … count-diff-files=0" in both locales. Commands: `LC_ALL=C.UTF-8|C timeout 600 bash $S/enc-compare.sh "$PWD"`, cwd = worktree, exit 0, 21:40:33Z / 21:40:42Z.

**Evidence:** `/usr/libexec/bats-core/bats-preprocess:34,82`; `scripts/lib/run-log.sh:71-72`; `$S/enc-compare-C.UTF-8.out`; `$S/enc-compare-C.out`

---

## Claim 11: "run_log_count <file>: how many tests bats finds in a .bats file, counted the way its preprocessor finds them"

**Location:** `scripts/lib/run-log.sh:74-75`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers @test-form tests, which are all the tests in this repo. Does not establish counts for files using bats' comment form, which the preprocessor also accepts.
**Legibility-target:** for-author

The preprocessor matches two forms:

```bash
# /usr/libexec/bats-core/bats-preprocess:82
    if [[ "$line" =~ $BATS_TEST_PATTERN ]] || [[ "$line" =~ $BATS_TEST_PATTERN_COMMENT ]]; then
```

`run_log_count` greps only `RUN_LOG_TEST_ERE`. No repo file uses the `name() { # @test` form: `rg '#[[:blank:]]*@test[[:blank:]]*$' -g '*.bats' test` returned nothing. Today's counts therefore match exactly (Claim 10). A precise version would say "the @test-block form bats' preprocessor finds (not the `# @test` comment form)".

**Evidence:** `/usr/libexec/bats-core/bats-preprocess:34-35,82`; `scripts/lib/run-log.sh:76-78`; `$S/enc-compare-C.UTF-8.out`

---

## Claim 12a: run_log_encode is "a copy of bats_encode_test_name in bats-preprocess", with the described encoding ("_" as -5f, then "-" as -2d … an em dash is -2014)

**Location:** `scripts/lib/run-log.sh:80-85`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers byte-for-byte output equality with bats for all 2850 test names in the repo, in C.UTF-8 and C, plus the described examples. Does not establish equality in other locales.
**Legibility-target:** for-orchestrator-synthesis

The bodies match line for line (`bats-preprocess:4-32` vs `run-log.sh:88-109`). The only textual difference is `"'$char"` against `\'"$char"`, which give printf the same argument. `$S/enc-compare.sh` reported "name-diff-files=0" in both locales. `$S/encode-examples.out` (exit 0, 21:46:37Z) shows `a — b => test_a_-2014_b` and `under_score-x => test_under-2d5fscore-2dx`.

**Evidence:** `/usr/libexec/bats-core/bats-preprocess:4-32`; `scripts/lib/run-log.sh:88-109`; `$S/enc-compare-C.UTF-8.out`; `$S/enc-compare-C.out`; `$S/encode-examples.out`

---

## Claim 12b: "decoding a log name is not [exact], as "-2014" cannot be told from "-20" followed by "14"."

**Location:** `scripts/lib/run-log.sh:85-87`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the example given. Does not dispute the conclusion that decoding is ambiguous.
**Legibility-target:** for-author

The conclusion holds. For example, "‐a" (U+2010 then "a") and U+2010A, a non-alphanumeric code point, would both encode as "-2010a". The example given cannot occur, though: "-20" is the code of a space, and the encoder writes a space as `'_'` in both branches (`run-log.sh:93,98-99`). A precise version would use an example such as "-2010a".

**Evidence:** `scripts/lib/run-log.sh:90-106`

---

## Claim 13: "run_log_names <file>: … found and named as bats' preprocessor does (quotes around the name stripped, CRs dropped)."

**Location:** `scripts/lib/run-log.sh:111-113`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers @test-form tests: the name and encoding are identical to bats for all 2850 repo tests. Does not cover comment-form tests (same gap as Claim 11). For those, the report would print the raw function name through its `${…:-$id}` fallback.
**Legibility-target:** for-author

The CR strip and quote trimming are copied from `bats-preprocess:81,84-85`, and the encoded-name comparison showed 0 differences (Claim 12a). The function matches only `$RUN_LOG_TEST_RE` (`run-log.sh:118`), not `BATS_TEST_PATTERN_COMMENT`.

**Evidence:** `scripts/lib/run-log.sh:114-124`; `/usr/libexec/bats-core/bats-preprocess:79-87`

---

## Claim 14: --resume help: "run, in the files it selected, only the tests its log holds no result for … cannot be combined with --failed (exit 2). Exits 1 when no run is recorded or the last run left no log of its own; 0 with a message when the last run recorded every test. A file .bats/last-run names must still be a .bats file under test/ (else exit 1); one since removed is left out with a warning. A resumed run's log, once folded, holds a result for every test bats ran…"

**Location:** `scripts/run-tests.sh:39-50`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each stated exit and behaviour, through the branch's tests run in this sandbox. Does not establish behaviour with `--jobs` together with `--resume`, which only a static read covers (`bats_args` is shared, :530-546).
**Legibility-target:** for-orchestrator-synthesis

`timeout 900 bats test/scripts/run-tests.bats` (cwd = worktree, exit 0, finished 2026-12-08T21:40:25Z) passed all 39 tests, among them tests 32-39, which pin each of these paths. Code: `exit 2` at :209-213, the no-run and no-own-log exits at :315-323, `exit 0` at :358-360, and the file check at :365-376.

**Evidence:** `scripts/run-tests.sh:209-218,313-383`; `$S/run-tests-bats.out`

---

## Claim 15a: "To end a stuck test, kill that test's own process (the leaf under bats-exec-test in `ps -ef --forest`): bats records it failed and goes on."

**Location:** `scripts/run-tests.sh:51-54`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Same as Claim 2a: this is the same sentence in the runner's help.
**Legibility-target:** for-author

bats records the test's own result. Killing the leaf of a test that tolerates the failure (`run …`, a bare `wait`) records `passed` (`$S/leaf-variants.out`; mechanism at `bats-exec-test:136,186`, quoted in Claim 2a). A precise version: "bats ends that test and goes on; the test is recorded as it then returns, usually failed, but passed if it tolerates the killed command's failure".

**Evidence:** `/usr/libexec/bats-core/bats-exec-test:114-186`; `$S/leaf-variants.out`

---

## Claim 15b: "A Ctrl-C'd run cannot be resumed: bats deletes its log. … To stop the whole run, TERM its process group … A TERM to the bats process alone ends only that process: the suite and the run lock live on, and --resume refuses until they end."

**Location:** `scripts/run-tests.sh:51,54-57`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Same evidence and limits as Claims 2b-2d.
**Legibility-target:** for-orchestrator-synthesis

The probes are in `$S/kill-probe-{pgid,batsonly,int}.out`. In the bats-only case, `--resume` printed "another run-tests.sh run is in progress in this checkout".

**Evidence:** `$S/kill-probe-pgid.out`; `$S/kill-probe-batsonly.out`; `$S/kill-probe-int.out`

---

## Claim 16: "Resumed logs" header: the fold, "one level always suffices", "relies on every log of the chain still being there: run logs are never pruned, and only this runner writes filtered logs", "--failed refuses a log that still holds one", and the two folding-outcome sentences

**Location:** `scripts/run-tests.sh:96-110`
**Type:** Behavioral / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers: the fold runs before both modes read the log (:330-338); a grep of the repo outside docs/ found no other code that prunes run-logs or passes `--filter-status`; the unresolved-missed refusal; and outcome equivalence for --failed-written logs. Does not establish that a user never deletes logs by hand, which is the case the refusal exists for.
**Legibility-target:** for-orchestrator-synthesis

The prev-log is recorded after the fold, just before exec (`echo "prev-log=$(newest_log)"`, :559), so every log a filtered run reads was folded before its successor started. For a --failed-written log, "status-filtered failed X" lines are already excluded by bats through `last_filtered_tests` (`bats-exec-suite:247-248,263`). Folded to "passed X", they are excluded through `passed_tests` instead, so the selection is the same. With the fold disabled, tests 32 and 33 fail (`$S/mutations.out`, M1). The repo grep was `rg -n 'run-logs|\.bats/\.bats'` and `rg -n 'filter-status'` outside docs/ and the three branch files: no hits. The log is gitignored, a premise of the override-log row "C7 … never pruned".

**Evidence:** `scripts/run-tests.sh:96-110,325-356,559`; `/usr/libexec/bats-core/bats-exec-suite:240-274`; `$S/mutations.out`

---

## Claim 17: test_file_path: "Fully resolved (directory and file symlinks alike), so a symlink cannot lead out of test/ and an alias path to a real suite is accepted. --resume checks .bats/last-run's files with it too."

**Location:** `scripts/run-tests.sh:242-246`
**Type:** Behavioral / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the `realpath -e` check and the two callers (:270, :371). Does not re-test the symlink cases, which earlier suites cover (run-tests.bats tests pass, Claim 14).
**Legibility-target:** for-orchestrator-synthesis

`path="$(realpath -e -- "$path")"; if [[ "$path" != "$(realpath -e -- "$TEST_DIR")"/* ]]` (:258-259). The resume loop calls `path="$(test_file_path "$file")" || {` (:371).

**Evidence:** `scripts/run-tests.sh:247-264,270,371`

---

## Claim 18: "The temp file sits outside the log directory … The temp file is removed if the fold fails, and the folded log keeps the log's own mode (mktemp creates 0600)."

**Location:** `scripts/run-tests.sh:325-329`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a fold that fails because awk cannot read prev (temp removed, log untouched) and a fold that succeeds (mode 644 kept). Does not establish cleanup when the runner is killed by a signal mid-fold.
**Legibility-target:** for-orchestrator-synthesis

`trap 'rm -f -- "$fold_tmp"' EXIT` … `chmod --reference="$RUN_LOG_DIR/$last_log" -- "$fold_tmp"` (:333-335). `$S/fold-probe.out` (`LC_ALL=C.UTF-8 timeout 150 bash $S/fold-probe.sh <wt>`, exit 0, 21:46:28Z) shows two things. In the failure case: "awk: cannot open … (Permission denied)", runner rc=2, "fold temp files left: 0", log unchanged. In the success case: `644` on the folded log and 0 temp files left. Incidental, and no comment's subject: a failed fold exits 2, the code the header otherwise uses for usage errors.

**Evidence:** `scripts/run-tests.sh:330-338`; `$S/fold-probe.out`

---

## Claim 19: "an unresolved missed line may hide an earlier failure that --failed would then skip" (the refusal)

**Location:** `scripts/run-tests.sh:349-355`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the refusal and its test, plus the mutation. Does not establish refusal for unresolved `status-filtered failed` lines, which are not checked. By Claim 16 those cannot hide a failure.
**Legibility-target:** for-orchestrator-synthesis

`unresolved="$(grep -c $'^status-filtered missed\t' <<< "$results" || true)"` (:351). Test 39 passes. With `if [[ "$unresolved" -gt 0 ]]` replaced by `if false`, test 39 fails (`$S/mutations.out` M2: rc=1, 21:45:26Z, in a temp clone at fea67298).

**Evidence:** `scripts/run-tests.sh:349-355`; `$S/run-tests-bats.out`; `$S/mutations.out`

---

## Claim 20: "Each must still pass the FILE check: last-run is a record, and a checkout copied with its .bats/ would otherwise run the original's suites as its own."

**Location:** `scripts/run-tests.sh:362-376`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the outside-test/ refusal and the removed-file warning. Does not establish behaviour for a listed path that exists but is not a regular file.
**Legibility-target:** for-orchestrator-synthesis

Tests 36 and 38 pass. With the `test_file_path … || { … exit 1; }` replaced by `path="$file"`, test 38 fails (`$S/mutations.out` M3, rc=1, 21:45:28Z). Removed files take `[[ ! -e "$file" ]]` → `WARNING: --resume: $file no longer exists; left out` (:367-369).

**Evidence:** `scripts/run-tests.sh:362-380`; `$S/mutations.out`; `$S/run-tests-bats.out`

---

## Claim 21: test-run-report.sh header: writes nothing; tries the lock for an instant; per-file totals "counted from the file as it is now, with the @test pattern bats' preprocessor uses (run_log_count), so it runs no bats and no test code"; name lookup by encoding; "Exit status: 0 when a report was printed, 1 when there is no recorded run, 2 for a bad argument."

**Location:** `scripts/test-run-report.sh:2-29`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the whole script body (:31-156): no writes, no bats call, the `flock -n … true` probe, and the exits 0/1/2 (tests 34 and 37 exercise 0 and 1). Does not cover exit codes from unexpected errors under `set -euo pipefail`, `--help` (exit 0), or the "no log of its own" message (exit 0). The "pattern bats' preprocessor uses" carries Claim 11's comment-form gap.
**Legibility-target:** for-orchestrator-synthesis

`[[ -f "$f" ]] && total="$(run_log_count "$f")"` (:110). The only external commands are sed, find, sort, awk, grep, wc and flock. Missing `last-run` gives `exit 1` (:47-50), and a bad argument gives `exit 2` (:41).

**Evidence:** `scripts/test-run-report.sh:31-156`; `$S/run-tests-bats.out`

---

## Claim 22a: Next line: "To end a stuck test, kill that test's own process (the leaf under bats-exec-test in ps -ef --forest); bats records it failed and goes on."

**Location:** `scripts/test-run-report.sh:149`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Same as Claim 2a.
**Legibility-target:** for-author

This is the same sentence as Claims 2a and 15a. A leaf kill records `passed` when the test tolerates the failure (`$S/leaf-variants.out`).

**Evidence:** `/usr/libexec/bats-core/bats-exec-test:186`; `$S/leaf-variants.out`

---

## Claim 22b: Next line: "To stop the run, TERM its process group: kill -TERM -- -<pgid> (ps -o pgid= -p <bats pid>); a TERM to the bats process alone leaves the run and its lock alive. Not Ctrl-C, which makes bats delete this log."

**Location:** `scripts/test-run-report.sh:149`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Same as Claims 2b-2d.
**Legibility-target:** for-orchestrator-synthesis

The report printed this line while the bats-only-TERM probe's run was still alive (`$S/kill-probe-batsonly.out`, "(in progress)"). The behaviour it describes is confirmed in the pgid and INT probes.

**Evidence:** `$S/kill-probe-pgid.out`; `$S/kill-probe-batsonly.out`; `$S/kill-probe-int.out`

---

## Claim 23: hang_fixture "a fast suite whose second test parks in a sleep (pid in $T/sleep.pid) while $T/hang exists and passes otherwise, and whose third fails."

**Location:** `test/scripts/run-tests.bats:517-519`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the fixture text. Does not establish that the fixture hangs in a way a leaf kill would record as failed: per Claim 2a, its `sleep & wait` records passed. The tests never kill the leaf.
**Legibility-target:** for-orchestrator-synthesis

`'@test "h2" { if [ -f "$BATS_TEST_DIRNAME/../hang" ]; then sleep 20 & echo $! > …/sleep.pid; wait; fi; }'` and `'@test "h3" { false; }'` (:522-523).

**Evidence:** `test/scripts/run-tests.bats:520-524`

---

## Claim 24: "report: run the copied test-run-report.sh as in_runner runs the runner."

**Location:** `test/scripts/run-tests.bats:527`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the env -i and PATH stripping, which are the same as `in_runner` (:59-70) plus `LC_ALL` as in `runner()`. Does not cover anything beyond the environment.
**Legibility-target:** for-orchestrator-synthesis

`run env -i PATH="$path" HOME="$HOME" TMPDIR="$BATS_TEST_TMPDIR" LC_ALL="$WORKING_LOCALE" bash "$T/scripts/test-run-report.sh" 3>&-` (:533-534).

**Evidence:** `test/scripts/run-tests.bats:528-535,59-74`

---

## Claim 25: kill_hung_run: "The TERM goes to timeout, which passes it to the whole process group (a TERM to bats alone would leave the run and its lock)."

**Location:** `test/scripts/run-tests.bats:537-540`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers GNU timeout run in the background (not `--foreground`), as `runner_bg` starts it. Does not establish behaviour with `timeout --foreground`.
**Legibility-target:** for-orchestrator-synthesis

The tests using it (32, 33, 36, 38, 39) pass, including `[ "$rc" -eq 143 ]` and `wait_unlocked` (:552-553). The parenthetical matches `$S/kill-probe-batsonly.out` (Claim 2c).

**Evidence:** `test/scripts/run-tests.bats:541-556,80-86`; `$S/run-tests-bats.out`; `$S/kill-probe-batsonly.out`

---

## Claim 26: "Only the two failures re-run: the earlier segment's passes were folded in as passes, not left as bats' result-less status-filtered lines."

**Location:** `test/scripts/run-tests.bats:596-597`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the asserted `1..2` and the absence of missed lines in log 02. Does not cover chains longer than one resume (Claim 27 covers two).
**Legibility-target:** for-orchestrator-synthesis

Test 32 passes. With the fold disabled it fails (`$S/mutations.out` M1).

**Evidence:** `test/scripts/run-tests.bats:598-605`; `$S/run-tests-bats.out`; `$S/mutations.out`

---

## Claim 27: "The resume hangs at h2 again and is killed: its log holds only bats' status-filtered lines for the three tests the first run recorded."

**Location:** `test/scripts/run-tests.bats:611-612`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the test passing, and the same log shape seen in the pgid probe's resume log (`status-filtered missed … test_h1` only). Does not cover the log contents directly, which the test does not assert.
**Legibility-target:** for-orchestrator-synthesis

Test 33 passes. The report shows 3 of 5 after the second kill, which means the killed resume's log added no result. Paraphrased — no quote available because the log is transient test state not printed by the passing test.

**Evidence:** `test/scripts/run-tests.bats:613-635`; `$S/kill-probe-pgid.out`

---

## Claim 28: "A record copied from another checkout: one file outside this test/, and a total the log does not reach, so --resume has work to do."

**Location:** `test/scripts/run-tests.bats:704-705`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the setup lines and the test's pass. Does not cover anything else.
**Legibility-target:** for-orchestrator-synthesis

`sed -i 's/^expected=1$/expected=2/'` plus the appended outside path (:706-707). Without the bumped total, `--resume` would exit 0 at `scripts/run-tests.sh:358-360` before reaching the check. Test 38 passes.

**Evidence:** `test/scripts/run-tests.bats:706-713`; `scripts/run-tests.sh:358-374`

---

## Claim 29: "The killed run's log, the only record of alpha flaky's failure."

**Location:** `test/scripts/run-tests.bats:723`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the test's sequence: log 01 has no status-filtered lines, so the `--resume` never folded it, and log 02 is unfolded until `--failed`. Does not cover anything else.
**Legibility-target:** for-orchestrator-synthesis

The fold runs only when `grep -q '^status-filtered '` matches the newest log (`scripts/run-tests.sh:330-331`). Test 39 passes and asserts "holds 3 test(s)".

**Evidence:** `test/scripts/run-tests.bats:715-730`; `scripts/run-tests.sh:330-338`

---

## Claim 30: Commit 5f42828d message: "5 new in test/scripts/run-tests.bats", "with the fold disabled, the two fold tests fail", "The fast suite passes: 2435 ok (--jobs 8)", "(kill -TERM keeps the log)", "the test that was running when the run stopped runs again", "Test names decode only two-digit ASCII escapes"

**Location:** `commit 5f42828d (message body)`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each listed figure and behaviour, at 5f42828d's tree or reproduced at HEAD. Does not re-file the "would re-run every earlier pass" sentence, which override-log row 2026-12-08 (fact-check r3) already accepts as Mostly accurate.
**Legibility-target:** for-orchestrator-synthesis

- 8 new tests now minus the 3 that f4f3fe78 adds (`git diff 5f42828d f4f3fe78 | grep -c '^+@test'` = 3) gives 5.
- The fast suite has 2435 tests: a static count gives 2435, and an executed `--fast --jobs 8` run printed `1..2435` (Claim 31b).
- The fold mutation is reproduced (`$S/mutations.out` M1).
- A process-group TERM keeps the log, and the running test re-runs (`$S/kill-probe-pgid.out`).
- The old decoder's comment reads "only two-digit printable ASCII codes are decoded" (`git show 5f42828d:scripts/lib/run-log.sh`:49).

**Evidence:** `$S/mutations.out`; `$S/fast-run.out`; `$S/kill-probe-pgid.out`

---

## Claim 31a: Commit f4f3fe78: "Checked against bats-preprocess for all 2847 tests of the repo, in C.UTF-8 and C: 0 differences."

**Location:** `commit f4f3fe78 (message body, R2)`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the count and the zero-difference result. Does not dispute the encoder's correctness.
**Legibility-target:** for-author

At f4f3fe78 (whose test tree is identical to HEAD) the repo has 2850 tests. 2847 is the count at 5f42828d, before the commit's own 3 new tests. My comparison over all 2850 reproduced 0 differences in both locales (`$S/enc-compare-*.out`). A precise version: "2850 tests".

**Evidence:** `$S/enc-compare-C.UTF-8.out`; `$S/enc-compare-C.out`

---

## Claim 31b: Commit f4f3fe78: "Gate: … the fast suite (2481 ok, --jobs 8) all pass."

**Location:** `commit f4f3fe78 (message body, Tests paragraph)`
**Type:** Reference
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the figure 2481, checked against the fast suite at f4f3fe78. Does not establish whether the fast suite passed on the author's machine.
**Legibility-target:** for-author

The fast suite at f4f3fe78 holds 2435 tests, so 2481 ok lines are impossible. Two report-gated suites (draft-review-format, code-review-format) are NOT RUN, with 35 tests between them, and even with those the total would be 2470.

Command: `timeout 1200 scripts/run-tests.sh --fast --jobs 8`, run in a temp clone checked out at f4f3fe78 (2026-12-08T21:41:48Z to 21:46:02Z, exit 1). It printed `1..2435`, 2434 ok and 1 not ok. The failure was `convention-migrations.bats` "merge check…", which says "fatal: Not a valid object name refs/heads/main" because the clone has no local main: an artifact of the clone, not of the branch. The figure matches 5f42828d's correct "2435 ok". This matches the hallucination-pattern class of the "All 85 tests" entry.

**Evidence:** `$S/fast-run.out`; `$S/fast-run.meta`; `$S/fast-count.sh`

---

## Claim 31c: Commit f4f3fe78 R1: "kill the hung test's own process (bats records it failed and goes on)"

**Location:** `commit f4f3fe78 (message body, R1)`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Same as Claim 2a.
**Legibility-target:** for-author

The commit message carries the same sentence as Claims 2a, 15a and 22a. See `$S/leaf-variants.out`.

**Evidence:** `$S/leaf-variants.out`

---

## Claim 31d: Commit f4f3fe78: "This replaces the "about 5 s" (measured 11-17 s)"

**Location:** `commit f4f3fe78 (message body)`
**Type:** Performance
**Verdict:** Unverifiable
**Confidence:** Low
**Verification mode:** static
**Scope:** Covers nothing beyond noting that the old per-file `bats --count` path is gone.
**Legibility-target:** for-orchestrator-synthesis

The timing is of 5f42828d's report on a full-suite log on the author's machine. Checking it needs that version run against a full run log on comparable hardware. Paraphrased — no quote available because the measured code path no longer exists at HEAD.

**Evidence:** `scripts/test-run-report.sh:110`

---

## Claim 31e: Commit f4f3fe78, the rest: A1, A2, A3; "3 new tests: exact names with an em dash and underscores, a last-run file outside test/, and a resumed log whose earlier results are gone"; "with each of the two guards removed, its test fails"; "run-tests.bats + eval-helpers-gating.bats, shellcheck, hermeticity-lint … pass"; "The fold removes its temp file on failure and keeps the log's mode"; "702 changed code lines"; "C8, C11, C12 and C13 are Won't-Fix, with override-log rows"

**Location:** `commit f4f3fe78 (message body)`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each listed item at fea67298, whose code is identical to f4f3fe78. Does not cover the fast-suite figure (Claim 31b), the R1 wording (31c) or the timing (31d).
**Legibility-target:** for-orchestrator-synthesis

- run-tests.bats: 39/39 ok (`$S/run-tests-bats.out`).
- eval-helpers-gating.bats: rc=0 at 21:45:56Z (`$S/eval-helpers-gating.out`).
- shellcheck on the three scripts: rc=0 (`$S/mutations.out`).
- hermeticity-lint: "139 test file(s) checked, no unstubbed network spawns", rc=0 (`$S/hermeticity.out`).
- Guard mutations M2 and M3 each fail their test.
- Fold behaviour as in Claim 18; 702 lines as in Claim 1.
- Rubric rows C8, C11, C12 and C13 read "Won't-Fix (override-log row 2026-12-08)" (`docs/reviews/code-review-rubric-2026-12-08-feat-test-run-resume.md:47,50-52`), and the shared context lists four matching override rows.

**Evidence:** `$S/run-tests-bats.out`; `$S/eval-helpers-gating.out`; `$S/hermeticity.out`; `$S/mutations.out`; `$S/fold-probe.out`

---

## Claims Requiring Attention

### Incorrect
- **Claim 2a** (`docs/working/questions.md:166`): killing a hung test's leaf does not make bats record it failed. bats records whatever the test then returns, and a test that tolerates the failure, or bare `sleep & wait` as in the branch's own fixture, is recorded passed. Say "bats ends that test and goes on; it is recorded as the test then returns (usually failed)".
- **Claim 15a** (`scripts/run-tests.sh:51-54`): the same sentence in the `--resume` help.
- **Claim 22a** (`scripts/test-run-report.sh:149`): the same sentence in the report's running-state Next line.
- **Claim 31b** (commit f4f3fe78): "fast suite (2481 ok, --jobs 8)". The fast suite at f4f3fe78 has 2435 tests (`1..2435`), so 2481 ok is impossible.
- **Claim 31c** (commit f4f3fe78 R1): the same leaf-kill sentence.

### Mostly Accurate
- **Claim 11** (`scripts/lib/run-log.sh:74-75`): `run_log_count` misses bats' `# @test` comment form. No repo file uses that form today.
- **Claim 12b** (`scripts/lib/run-log.sh:85-87`): the decoding-ambiguity example is impossible, because "-20" is a space and spaces encode as "_". The conclusion holds; use an example like "-2010a".
- **Claim 13** (`scripts/lib/run-log.sh:111-113`): the same comment-form gap as Claim 11.
- **Claim 31a** (commit f4f3fe78): "2847 tests" should be 2850. The 0-difference result reproduces.

### Unverifiable
- **Claim 3** (`docs/working/questions.md:172`): host-run counts. Checking them needs the host's run logs.
- **Claim 31d** (commit f4f3fe78): "measured 11-17 s". Checking it needs the old code path timed on the author's hardware.

---

## Goal-Alignment Note

- **Success criterion (restated verbatim):** A markdown report saved to /workspace/.worktrees/wt-test-run-resume/docs/reviews/code-fact-check-report-r1.md, structured per the code-fact-check skill, with `Commit: fea67298` as its first line.
- **Answered:** All six claim groups in the brief: the stop-a-stuck-run advice (executed against real bats 1.8.2, in five kill modes and three test shapes), the run-log.sh helper comments (with an encoder and counter comparison over all 2850 repo tests in two locales), the runner header and comments, the report header, the two commit messages (counts recomputed, fast suite executed, mutations re-run), and the new test comments.
- **Out of scope:** Behaviour under `scripts/confine-tests.sh` (no bwrap or unshare in this sandbox; read statically only); the Q-429 host figures; code quality or design.
- **Escalate:** The leaf-kill sentence (Claims 2a, 15a, 22a, 31c) is user-facing advice in three places and can make a killed test read as passed, which `--failed` would then never re-run. The commit's "2481 ok" (31b) is a false gate figure. It matches a logged hallucination-pattern class, but this pass was told to edit no file but this report, so `docs/reviews/hallucination-patterns.md` was not appended. The orchestrator should decide whether to log it.
- **Questions/Decisions:** Before this write, `docs/reviews/code-fact-check-report-r1.md` showed as deleted in the worktree (` D`), so this file replaces in the working tree the first review's r1 report, committed in 56e3f75a.
