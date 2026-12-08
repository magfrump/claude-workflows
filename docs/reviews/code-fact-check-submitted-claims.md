Commit: 5f42828d

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-test-run-resume (branch feat/test-run-resume)
**Scope:** branch diff `git diff main...HEAD` (HEAD 5f42828d); submitted claims 17-21 only (Stage 2.5, no harvested claims)
**Checked:** 2026-12-08
**Total claims checked:** 5
**Summary:** 4 verified, 1 mostly accurate, 0 stale, 0 incorrect, 0 unverifiable

Execution logs are kept outside the repo, in `/home/node/.claude/jobs/34c110b8/tmp/fc-submitted-logs/`, because this pass may edit no repo file except this report. Every probe ran under `timeout` in its own `mktemp -d` directory under `$TMPDIR`. Each directory was removed afterwards, and the one background lock holder was stopped by PID. Nothing touched `/workspace/.bats`. No claim matches a pattern in `docs/reviews/hallucination-patterns.md`.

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

## Claims Requiring Attention

### Incorrect
(none)

### Stale
(none)

### Mostly Accurate
- **Claim 21** (`test/scripts/run-tests.bats:513-676`): the 5 new tests add about 1.9 s here (per-test sum ~1.8 s), not about 2.8 s. Restate the figure as about 2 s.

### Unverifiable
(none)

## Goal-Alignment Note
- Success criterion (restated verbatim): A markdown report saved to /workspace/.worktrees/wt-test-run-resume/docs/reviews/code-fact-check-submitted-claims.md (first line `Commit: 5f42828d`) containing a `## Submitted Claims` section with one verdict per claim below, per the code-fact-check skill's "Submitted claims" section.
- Answered: yes. Claims 17-21 each have an executed verdict: 4 Verified, 1 Mostly accurate (Claim 21).
- Out of scope: harvesting new claims. The Claim 19 residue (unresolved duplicates are still printed twice, against the "printed once" clause of the `run_log_folded` comment) is recorded only in that claim's Scope.
- Escalate: Claim 19 residue. The `run_log_folded` docstring (`scripts/lib/run-log.sh:19-22`) says a test bats listed twice is printed once, but that holds only for resolved tests. Also one 3.1 s outlier in the unchanged "--failed re-runs only…" test, seen on 2 of 5 HEAD runs and none of 5 main runs. The sample is too small to call it a regression.
- Decisions I made: execution logs went outside the repo (job tmp dir) because the brief allows editing no file but this report. I overwrote the stale `code-fact-check-submitted-claims.md` left from another branch (Commit 201a4f87).
