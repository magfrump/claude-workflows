Commit: d6fb1187

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-test-run-resume (branch feat/test-run-resume)
**Scope:** branch diff `git diff main...HEAD` (docs/reviews excluded), plus commit messages main..HEAD; final confirming pass, Stage 1 replicate r2
**Checked:** 2026-12-08
**Total claims checked:** 34
**Summary:** 23 verified, 5 mostly accurate, 2 stale, 3 incorrect, 1 unverifiable

Execution provenance: every executed claim ran in a throwaway copy of the tree (`git archive HEAD` into a `mktemp -d` dir under `/tmp`), never in the worktree or `/workspace/.bats`. Captured output lives in the scratch dir `/home/node/.claude/jobs/34c110b8/tmp/cfc3-r2/` (named per claim below; not in the repo, because this pass may write only this report). bats 1.8.2 sources read: `/usr/libexec/bats-core/{bats,bats-exec-suite,bats-exec-test,bats-preprocess}`. glibc 2.36, locales C, C.UTF-8. Hallucination-pattern log `docs/reviews/hallucination-patterns.md` was read first; matches are noted per claim. It is not updated here (no new fabrication-class Incorrect, and this pass edits no other file).

---

## Claim 1: "A log line is "<state> <absolute file>\t<encoded test name>", <state> being passed, failed, or "status-filtered <filter>": a test a --filter-status run (--failed, --resume) did not run because of its result in the log before, or one bats carried over from that log's own status-filtered lines for the same filter."

**Location:** `scripts/lib/run-log.sh:8-12`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the three line shapes bats 1.8.2 writes and both sources of a status-filtered line; does not establish anything about `#` comment lines, which bats also accepts in a prev log.
**Legibility-target:** for-orchestrator-synthesis

The result line: `printf "%s %s\t%s\n" "$state" "$BATS_TEST_FILENAME" "$BATS_TEST_NAME" >>"$BATS_RUNLOG_FILE"` (`/usr/libexec/bats-core/bats-exec-test:186`). The two status-filtered sources, `/usr/libexec/bats-core/bats-exec-suite:263-274`:

```bash
if bats_filter_test_by_status "$line" && ! bats_binary_search "$line" last_filtered_tests; then
  ...
else
  printf "status-filtered %s %s\n" "$filter_status" "$line" >>"$BATS_RUNLOG_FILE"
fi
...
for test_line in "${last_filtered_tests[@]}"; do
  printf "status-filtered %s %s\n" "$filter_status" "$test_line"
done >>"$BATS_RUNLOG_FILE"
```

`last_filtered_tests` holds only `"status-filtered $filter_status"*` lines of the previous log (`bats-exec-suite:247-248`).

**Evidence:** `/usr/libexec/bats-core/bats-exec-test:186`, `/usr/libexec/bats-core/bats-exec-suite:227-274`

---

## Claim 2: "bats takes the first name of `ls -1r` in <dir>, whatever its suffix; listing only *.log is the same pick while the runner keeps <dir> to logs (the fold's temp file is elsewhere). `sed -n 1p` reads all input, so sort cannot SIGPIPE."

**Location:** `scripts/lib/run-log.sh:14-17`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers bats' pick, the runner's temp-file location and the SIGPIPE reasoning; does not establish that `sort -r` (caller's locale) and bats' `ls -1r` (runner's locale) collate identically when the report runs under a different locale than the run.

bats: `read -d $'\n' -r BATS_PREVIOUS_RUNLOG_FILE < <(ls -1r "$BATS_RUN_LOGS_DIRECTORY")` (`bats-exec-suite:227`). The fold's temp file: `fold_tmp="$(mktemp "$REPO_ROOT/.bats/fold.XXXXXX")"` (`scripts/run-tests.sh:322`), one directory above `.bats/.bats/run-logs`. `sed -n 1p` has no `q`, so it reads to EOF.

**Evidence:** `scripts/lib/run-log.sh:18-21`, `scripts/run-tests.sh:151,322`, `/usr/libexec/bats-core/bats-exec-suite:227`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 3: "run_log_folded <log> <prev>: print <log> with each status-filtered line whose test has a result line in <prev> ... replaced by that result line, printed once however often bats listed the test. A status-filtered line whose test has no result in <prev> is printed as it is, as often as it occurs. With no <prev> file, <log> as it is."

**Location:** `scripts/lib/run-log.sh:23-27`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers resolution, de-duplication, pass-through of unresolved lines and the missing-prev branch (including `prev_log` empty, where the path is the directory itself); does not establish which line wins when <prev> itself holds two result lines for one test (the later one, by `r[t] = $0`).
**Legibility-target:** for-orchestrator-synthesis

```awk
# scripts/lib/run-log.sh:43-51
FILENAME == ARGV[1] {
  if ($0 ~ /^(passed|failed) /) { t = $0; sub(/^[a-z]+ /, "", t); r[t] = $0 }
  next
}
/^status-filtered [a-z]+ / {
  t = $0; sub(/^status-filtered [a-z]+ /, "", t)
  if (t in r) { if (!(t in shown)) print r[t]; shown[t] = 1; next }
}
{ print }
```

The missing-prev branch is `if [[ ! -f "$prev" ]]; then cat -- "$log"; return; fi` (`:35-38`). Executed through the runner: a log with a duplicated `status-filtered missed` line for one test folded to a single `passed` line (fold-mode probe, below).

Command: `timeout 120 bash probe-fold-mode.sh <scratch> /tmp/cfc3r2c.l3zt` (runs `bash scripts/run-tests.sh --failed` on a crafted log), cwd `/tmp/cfc3r2c.l3zt`, exit 0, 2026-12-08T22:12:39Z.

**Evidence:** `scripts/lib/run-log.sh:33-53`; `/home/node/.claude/jobs/34c110b8/tmp/cfc3-r2/fold-mode.out`

---

## Claim 4: "FILENAME, not NR == FNR, tells the files apart: bats can leave an empty log (a --failed run killed before its first test ends), and with an empty <prev> NR == FNR would hold for every line of <log>."

**Location:** `scripts/lib/run-log.sh:39-41`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the awk mechanism and that bats can leave an empty filter-run log; does not establish that every killed `--failed` run leaves an empty log (only one that filtered no test does; see Claim 27).
**Legibility-target:** for-orchestrator-synthesis

A `--filter-status` run opens its log before any test runs: `for test_line in "${last_filtered_tests[@]}"; do ... done >>"$BATS_RUNLOG_FILE"` (`bats-exec-suite:272-274`) creates it even with zero iterations, so a run that filtered nothing and was killed before its first test ended leaves it empty. With line 43 mutated back to `NR == FNR`, the branch's empty-prev test fails with the report saying `Recorded 0 of 2 tests`.

Command: `sed -i '43s/FILENAME == ARGV\[1\]/NR == FNR/' scripts/lib/run-log.sh; timeout 300 bats -f 'previous log is empty' test/scripts/run-tests.bats`, cwd `/tmp/cfc3r2c.l3zt`, exit 1 (test fails as claimed), 2026-12-08T22:08:14Z; file restored afterwards.

**Evidence:** `scripts/lib/run-log.sh:42-52`, `/usr/libexec/bats-core/bats-exec-suite:272-274`; `/home/node/.claude/jobs/34c110b8/tmp/cfc3-r2/mutation-fold.out`

---

## Claim 5: "run_log_results <log> <prev> <last-run>: one line per test of the files <last-run> lists ... the last line wins for a test written twice. Its line count is the number of tests the run recorded. The runner's --failed and --resume checks, its --failed file pick and the report all read a run's results through it."

**Location:** `scripts/lib/run-log.sh:55-60`
**Type:** Behavioral / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the per-test keying, last-wins overwrite, file filter and the three callers; does not establish that "recorded" excludes unresolved status-filtered lines (it counts them, and the runner then checks them separately for `--failed`).
**Legibility-target:** for-orchestrator-synthesis

```bash
# scripts/lib/run-log.sh:63-68
run_log_folded "$log" "$prev" |
  sed -nE 's/^(passed|failed|status-filtered [a-z]+) (.*)$/\1\t\2/p' |
  awk -F'\t' 'FILENAME == ARGV[1] { if (FNR > 2) want[$0] = 1; next }
              ($2 in want) { r[$2 "\t" $3] = $1 }
              END { for (k in r) print r[k] "\t" k }' "$last_run" - |
  sort -t$'\t' -k2,2 -k3,3
```

Callers: `results="$(run_log_results ...)"` at `scripts/run-tests.sh:331` (checks), `failed_files="$(awk -F'\t' '$1 == "failed" { print $2 }' <<< "$results" | sort -u)"` at `:486` (file pick), and `scripts/test-run-report.sh:74`.

**Evidence:** `scripts/lib/run-log.sh:61-69`, `scripts/run-tests.sh:331,486`, `scripts/test-run-report.sh:74`

---

## Claim 6: "The two test lines bats 1.8.2's preprocessor recognises, copied from bats-preprocess: `@test "name" {` (BATS_TEST_PATTERN) and `fn() { # @test` (BATS_TEST_PATTERN_COMMENT, unanchored as there)."

**Location:** `scripts/lib/run-log.sh:71-75`
**Type:** Reference / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers byte-equivalence of both regexes after shell quoting and identical matching over every `.bats` file in the tree; does not establish behaviour against a bats version other than 1.8.2.
**Legibility-target:** for-orchestrator-synthesis

bats-preprocess: `BATS_TEST_PATTERN="^[[:blank:]]*@test[[:blank:]]+(.*[^[:blank:]])[[:blank:]]+\{(.*)\$"` and `BATS_TEST_PATTERN_COMMENT="[[:blank:]]*([^[:blank:]()]+)[[:blank:]]*\(?\)?[[:blank:]]+\{[[:blank:]]+#[[:blank:]]*@test[[:blank:]]*\$"` (`/usr/libexec/bats-core/bats-preprocess:34-35`). In double quotes `\{` and `\(` stay literal and `\$` becomes `$`, giving exactly the single-quoted strings at `scripts/lib/run-log.sh:74-75`. The encoder probe (Claim 8) found 0 name or count differences over 138 files.

**Evidence:** `scripts/lib/run-log.sh:74-75`, `/usr/libexec/bats-core/bats-preprocess:34-35`; `/home/node/.claude/jobs/34c110b8/tmp/cfc3-r2/encoder.out`

---

## Claim 7a: "run_log_encode <name> <var>: set <var> to bats 1.8.2's log name for a test named <name>, a copy of bats_encode_test_name in bats-preprocess. Encoding a known name and matching it is exact; decoding a log name is not"

**Location:** `scripts/lib/run-log.sh:82-84`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the copy (same branches, same `printf -- '-%02x'` of the code point) and exact matching for all 2851 tests under C.UTF-8 and C; does not establish a match when the report runs under a different locale than bats ran under (non-ASCII names then encode differently and fall back to the encoded id).
**Legibility-target:** for-orchestrator-synthesis

The two bodies differ only in local names; bats: `printf -v 'hex_code' -- '-%02x' \'"$char"` (`bats-preprocess:22`), ours: `printf -v hex -- '-%02x' "'$char"` (`scripts/lib/run-log.sh:101`), the same argument string.

Command: `LC_ALL=$l timeout 500 bash probe-encoder.sh /tmp/cfc3r2c.l3zt` for l in C.UTF-8, C (compares `run_log_names | cut -f1` and `run_log_count` with `bats-preprocess` output per file), cwd the scratch dir, exit 0 both, 2026-12-08T22:11:20Z. Result: `total=2851 name-diff-files=0 count-diff-files=0` in both locales.

**Evidence:** `scripts/lib/run-log.sh:86-107`, `/usr/libexec/bats-core/bats-preprocess:4-31`; `/home/node/.claude/jobs/34c110b8/tmp/cfc3-r2/encoder.out`

---

## Claim 7b: "as "-e91" can be U+0E91 or "é" followed by "1"."

**Location:** `scripts/lib/run-log.sh:84-85`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the example's two named inputs under C.UTF-8 and C on glibc 2.36; does not establish that no other locale could encode them that way (none installed here does).
**Legibility-target:** for-author

The point (decoding is ambiguous) holds, but the example cannot occur: both "é" and U+0E91 are `[[:alnum:]]` in C.UTF-8, so the encoder keeps them literally, and in C they are multi-byte:

```
C.UTF-8: test_é1 test_ຑ
C:       test_-c3-a91 test_-e0-ba-91
```

A real collision found by brute force under C.UTF-8: `",2"` and U+02C2 `"˂"` both encode to `test_-2c2` (also `".5"` and U+02E5). This replaces the C14 example ("-20 followed by 14") with another impossible one. Matches prior pattern class only loosely (a stated example that the code cannot produce), not a fabricated symbol.

Command: `LC_ALL=$loc bash -c 'source scripts/lib/run-log.sh; run_log_encode "é1" a; run_log_encode $'ຑ' b; ...'`, cwd `/tmp/cfc3r2.L9C1`, exit 0, 2026-12-08T22:07Z; collision search in `/tmp/cfc3r2b.*` (output inline in this report: `MATCH: [,2] vs U+02c2 [˂] -> test_-2c2`).

**Evidence:** `scripts/lib/run-log.sh:84-85,94-104`

---

## Claim 8: "run_log_names <file> [--count]: print "<encoded name>\t<name>" for each test of a .bats file, found and named as bats' preprocessor does (either test line, quotes around the name stripped, CRs dropped); with --count, only how many there are." / "run_log_count <file>: how many tests bats would find (run_log_names --count)."

**Location:** `scripts/lib/run-log.sh:77,109-112`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both test forms, quote stripping, CR removal, the count path and agreement with bats-preprocess on every file in the tree; does not establish agreement with bats' `--filter` (the runner passes none) or on a file with NUL bytes (bats reads via `$(<file)`).
**Legibility-target:** for-orchestrator-synthesis

```bash
# scripts/lib/run-log.sh:115-126
while IFS= read -r line || [[ -n "$line" ]]; do
  line="${line//$'\r'/}"
  [[ "$line" =~ $RUN_LOG_TEST_RE || "$line" =~ $RUN_LOG_TEST_RE_COMMENT ]] || continue
  n=$((n + 1))
  [[ "${2:-}" == --count ]] && continue
  name="${BASH_REMATCH[1]#[\'\"]}"
  name="${name%[\'\"]}"
  ...
done < "$1"
```

Same steps as `bats-preprocess:80-86`. Probe as in Claim 7a: 0 count differences, 2851 tests.

**Evidence:** `scripts/lib/run-log.sh:78-80,113-127`; `/home/node/.claude/jobs/34c110b8/tmp/cfc3-r2/encoder.out`

---

## Claim 9: "--resume ... Exits 1 when no run is recorded or the last run left no log of its own; 0 with a message when the last run recorded every test. A file .bats/last-run names must still be a .bats file under test/ (else exit 1); one since removed is left out with a warning. ... cannot be combined with --failed (exit 2). ... A Ctrl-C'd run cannot be resumed: bats deletes its log. scripts/test-run-report.sh reports a run's results so far and, while it runs, how to stop a stuck test or the whole run."

**Location:** `scripts/run-tests.sh:39-52`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each named exit path, the last-run file check, removed-file warning, Ctrl-C deletion and the pointer to the report; does not establish that the list of exit-1 causes is exhaustive (lock contention, an unwritable `.bats/`, and "none of the last run's files exists any more" also exit 1).
**Legibility-target:** for-orchestrator-synthesis

Paths: `exit 2` on both flags (`:196-200`, executed: `--failed and --resume cannot be combined`, rc=2), no recorded run / no own log (`:305-314`), complete run `exit 0` (`:348-351`), `WARNING: --resume: $file no longer exists; left out` (`:357-360`), `test_file_path ... || { ...; exit 1; }` (`:361-364`). Ctrl-C: `rm "$BATS_RUNLOG_FILE"` when `BATS_INTERRUPTED` is set (`bats-exec-suite:355-357`). The report prints stop advice only when the lock is held (`scripts/test-run-report.sh:696-697`). The full `test/scripts/run-tests.bats` passed in a copy, including the resume tests that exercise these paths.

Command: `timeout 600 bats test/scripts/run-tests.bats`, cwd `/tmp/cfc3r2c.l3zt`, exit 0, `1..40`, 2026-12-08T22:07:02Z; `bash scripts/run-tests.sh --resume --failed`, exit 2, 2026-12-08T22:12:22Z.

**Evidence:** `scripts/run-tests.sh:196-210,293-372`; `/home/node/.claude/jobs/34c110b8/tmp/cfc3-r2/run-tests-bats.out`, `/home/node/.claude/jobs/34c110b8/tmp/cfc3-r2/report-exit.out`

---

## Claim 10: "Resumed logs: ... Before --failed or --resume reads the newest log, the runner folds it ... That log was folded before its own successor started, so one level suffices, provided every log of the chain is still there (logs are never pruned; only this runner writes filtered logs). ... An unresolved "status-filtered missed" line may hide an earlier failure, so --failed refuses such a log. For a log --failed wrote, folding changes no outcome (filtered as passed is written as passed)"

**Location:** `scripts/run-tests.sh:89-100`
**Type:** Behavioral / Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the fold trigger, one-level sufficiency for chains this runner writes, the refusal, and the no-change claim for `--failed` logs; does not establish behaviour when logs are deleted by hand (the refusal then covers `missed` lines only, and the report does not refuse; see Claim 17b).
**Legibility-target:** for-orchestrator-synthesis

Fold trigger: `if [[ -n "$prev_log" && -f "$RUN_LOG_DIR/$prev_log" ]] && grep -q '^status-filtered ' "$RUN_LOG_DIR/$last_log"; then` (`:320-321`); the filter run that follows always reads that same newest log (`bats-exec-suite:227`), so each filtered log's predecessor was folded first. Refusal: `unresolved="$(grep -c $'^status-filtered missed\t' <<< "$results" || true)"` then `exit 1` (`:341-345`). No other writer of filtered logs: `rg 'filter-status'` outside the three scripts and the test finds none (paraphrased — no quote available because the claim covers absence of code). A bats `--filter-status failed` run filters only tests in `passed_tests` (`bats-exec-suite:207-209`), so folding writes `passed` for each. Executed in the tests of Claim 9 ("--resume of a killed resume ...", "--failed refuses a resumed log whose earlier results are gone").

**Evidence:** `scripts/run-tests.sh:315-345`, `/usr/libexec/bats-core/bats-exec-suite:204-274`; `/home/node/.claude/jobs/34c110b8/tmp/cfc3-r2/run-tests-bats.out`

---

## Claim 11: "test_file_path <arg>: print <arg> (absolute, or relative to the repo root) fully resolved, or say why it is not a test file and return 1. ... --resume checks .bats/last-run's files with it too."

**Location:** `scripts/run-tests.sh:232-236`
**Type:** Behavioral / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three refusals, resolution and both callers; does not establish behaviour for a last-run entry that is a dangling symlink (it is reported as removed by the `-e` check first).
**Legibility-target:** for-orchestrator-synthesis

The function body (`:237-254`) checks `-f`, `*.bats`, then `realpath -e` under `$(realpath -e -- "$TEST_DIR")/*`, each failure `echo ... >&2; return 1`. Callers: `:260` (FILE args) and `:361` (`--resume`). With the `:361` call replaced by `path="$file"`, the test "--resume refuses a .bats/last-run that names a file outside test/" fails (guards probe).

Command: `timeout 700 bash probe-guards.sh <scratch> /tmp/cfc3r2c.l3zt`, cwd `/tmp/cfc3r2c.l3zt`, exit 0 (both mutated tests rc=1, file restored and `cmp`-equal), 2026-12-08T22:14:49Z.

**Evidence:** `scripts/run-tests.sh:237-262,355-366`; `/home/node/.claude/jobs/34c110b8/tmp/cfc3-r2/guards.out`

---

## Claim 12: "The temp file sits outside the log directory ... The temp file is removed if the fold fails, and the folded log keeps the log's own mode (mktemp creates 0600)."

**Location:** `scripts/run-tests.sh:315-319`
**Type:** Error-handling / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers removal via the EXIT trap under `set -e` and mode preservation on success; does not establish behaviour if the runner is killed by SIGKILL mid-fold (no trap runs; the temp file stays in `.bats/`, outside the log dir).
**Legibility-target:** for-orchestrator-synthesis

```bash
# scripts/run-tests.sh:322-327
fold_tmp="$(mktemp "$REPO_ROOT/.bats/fold.XXXXXX")"
trap 'rm -f -- "$fold_tmp"' EXIT
run_log_folded "$RUN_LOG_DIR/$last_log" "$RUN_LOG_DIR/$prev_log" > "$fold_tmp"
chmod --reference="$RUN_LOG_DIR/$last_log" -- "$fold_tmp"
mv -f -- "$fold_tmp" "$RUN_LOG_DIR/$last_log"
trap - EXIT
```

Executed: a 0644 log stayed 0644 after the fold, and `.bats/` held no `fold.*` file (`before: 644`, `after: 644`, `fold temp files left: 0`). Command and provenance as Claim 3.

**Evidence:** `scripts/run-tests.sh:320-328`; `/home/node/.claude/jobs/34c110b8/tmp/cfc3-r2/fold-mode.out`

---

## Claim 13: "Log lines are "failed <absolute file>\t<test id>"."

**Location:** `scripts/run-tests.sh:485`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the comment against the line directly below it; does not establish anything about the surrounding block comment at `:479-483`, which still holds.
**Legibility-target:** for-author

The comment describes raw log lines, but since d4f0ae69 (rubric A14) the code below reads `run_log_results` output, whose lines are `"<state>\t<file>\t<encoded name>"`:

```bash
# scripts/run-tests.sh:485-486
  # Log lines are "failed <absolute file>\t<test id>".
  failed_files="$(awk -F'\t' '$1 == "failed" { print $2 }' <<< "$results" | sort -u)"
```

The precise version: results lines are `failed\t<absolute file>\t<encoded name>`, so field 2 is the file.

**Evidence:** `scripts/run-tests.sh:479-499`, `scripts/lib/run-log.sh:55-60`

---

## Claim 14: "It prints how many of the run's tests have a result and how many failed, which files are complete, partway or not started, each failed test's file and name, and the command that comes next: --resume when the run stopped before its end, --failed when it ended with failures."

**Location:** `scripts/test-run-report.sh:9-12`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the printed sections and the ordinary Next choices; the residue is the complete-count log with unresolved `status-filtered missed` lines, where "--failed" is suggested but the runner refuses it (detail in Claim 17b).
**Legibility-target:** for-author

```bash
# scripts/test-run-report.sh:696-704
if [[ "$state" == running ]]; then
  echo "Next: wait for the run. ..."
elif [[ "$complete" != true ]]; then
  echo "Next: scripts/run-tests.sh --resume runs the tests without a result ..."
elif [[ "$failed" -gt 0 ]]; then
  echo "Next: scripts/run-tests.sh --failed re-runs the $failed failed tests."
else
  echo "Every test passed."
fi
```

`complete` counts unresolved lines as recorded (`:78,84`), so the `--failed` branch is reached for a log the runner's `:341-345` refuses. Precise version: "--failed when it ended with failures and every skipped test's earlier result is still on record".

**Evidence:** `scripts/test-run-report.sh:76-95,696-704`, `scripts/run-tests.sh:341-345`; `/home/node/.claude/jobs/34c110b8/tmp/cfc3-r2/report-unresolved-failed.out`

---

## Claim 15: "It writes nothing and does not wait for the run lock; to say whether a run is in progress it tries the lock for an instant, so a run started in that instant can exit 1 with "another run-tests.sh run is in progress"." / "A file's test total is counted from the file as it is now ... (run_log_count), so it runs no bats and no test code ... A failed test's name is found by encoding each name in its file as bats does and matching (run_log_names); a name no longer in the file shows in bats' encoding."

**Location:** `scripts/test-run-report.sh:16-26`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the read-only behaviour, the instant lock probe and its consequence, the counting and name lookup; does not establish exact names when the report runs under a different locale than the run (non-ASCII names then show encoded, the same fallback as a removed name).
**Legibility-target:** for-orchestrator-synthesis

Lock probe: `! flock -n "$RUN_LOCK" true 2>/dev/null` guarded by `[[ -f "$RUN_LOCK" ]]` (`:59-60`), and the runner's `flock -n 9` prints `another run-tests.sh run is in progress in this checkout` and exits 1 (`scripts/run-tests.sh:288-290`). Totals: `[[ -f "$f" ]] && total="$(run_log_count "$f")"` (`:658`). Names: `name_of[...]` filled from `run_log_names "$f"`, printed as `${name_of["$f"$'\t'"$id"]:-$id}` (`:686-691`). No redirection in the script targets a file (paraphrased — no quote available because the claim covers absence of writes across the whole script).

**Evidence:** `scripts/test-run-report.sh:57-62,654-692`, `scripts/run-tests.sh:286-291`

---

## Claim 16: "Exit status: 0 when a report was printed, 1 when there is no recorded run, 2 for a bad argument."

**Location:** `scripts/test-run-report.sh:28-29`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three documented paths; does not establish exit codes from an unexpected `set -e` failure, and counts the "no log of its own" message (exit 0) as a printed report.
**Legibility-target:** for-orchestrator-synthesis

`*) echo "Usage: $0" >&2; exit 2 ;;` (`:41`), `exit 1` when `.bats/last-run` is missing (`:47-50`). Executed: `--bogus` → rc=2; no last-run → status 1 in the branch test "--resume after a complete run has nothing to do; with no run it is an error".

Command: `timeout 20 bash scripts/test-run-report.sh --bogus`, cwd `/tmp/cfc3r2c.l3zt`, exit 2, 2026-12-08T22:12:22Z.

**Evidence:** `scripts/test-run-report.sh:38-50`; `/home/node/.claude/jobs/34c110b8/tmp/cfc3-r2/report-exit.out`, `/home/node/.claude/jobs/34c110b8/tmp/cfc3-r2/run-tests-bats.out`

---

## Claim 17a: "Next: wait for the run. To end a stuck test, kill that test's own process (the leaf under bats-exec-test in ps -ef --forest); bats ends the test and goes on, recording it as the test returns (usually failed). To stop the run, TERM its process group: kill -TERM -- -<pgid> (ps -o pgid= -p <bats pid>); a TERM to the bats process alone leaves the run and its lock alive. Not Ctrl-C, which makes bats delete this log. Then scripts/run-tests.sh --resume."

**Location:** `scripts/test-run-report.sh:697`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers leaf-kill outcomes (failed for a plain command, passed for a `wait` on a background job or a command under `run`), the bats-alone TERM leaving the suite and lock alive, and Ctrl-C deletion; does not establish that the run stays healthy after a TERM to bats alone: bats' EXIT trap removes `BATS_RUN_TMPDIR` (`/usr/libexec/bats-core/bats:291-310`), so later tests of that run break and go unrecorded.
**Legibility-target:** for-orchestrator-synthesis

Executed in a copy with a 4-test probe file: killing each leaf `sleep` gave `failed ... test_p1_plain_sleep` and `passed ... test_p2_waits_on_bg`; a separate run gave `passed ... test_p3_under_run`. After `kill -TERM <bats pid>`: `alive=no lock_free=no exec-test-running=4`, and the next test printed `bats.247373.out: No such file or directory`. Ctrl-C: `rm "$BATS_RUNLOG_FILE"` (`bats-exec-suite:355-357`). The branch test `kill_hung_run` covers the group TERM (via timeout's group signal; exit 143, lock released).

Commands: `setsid timeout -s TERM 200 bash scripts/run-tests.sh test/zz-probe.bats` with per-leaf `kill -TERM`, then `kill -TERM <bats pid>`, cwd `/tmp/cfc3r2c.l3zt`, 2026-12-08T22:08:51Z (the probe shell ended with status 144 at its final group-kill step; the processes were confirmed gone afterwards); second run `timeout -s TERM 60 bash scripts/run-tests.sh test/zz-probe.bats`, exit 0.

**Evidence:** `scripts/test-run-report.sh:696-697`, `/usr/libexec/bats-core/bats:291-310,454-466`; `/home/node/.claude/jobs/34c110b8/tmp/cfc3-r2/stop-probe.out`, `/home/node/.claude/jobs/34c110b8/tmp/cfc3-r2/stop-probe-run.out`, `/home/node/.claude/jobs/34c110b8/tmp/cfc3-r2/stop-probe2.out`

---

## Claim 17b: "Every test passed." / "Next: scripts/run-tests.sh --failed re-runs the $failed failed tests."

**Location:** `scripts/test-run-report.sh:700-703`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the stopped/complete-count state with unresolved `status-filtered missed` lines (reachable when a log of a resume chain is deleted, the case of the branch's test "--failed refuses a resumed log whose earlier results are gone"); does not establish any error in the ordinary states, where both lines are right.
**Legibility-target:** for-author

With a log of 3 tests (2 unresolved `missed`, 1 `passed`), the report says, in one run:

```
Recorded 3 of 3 tests: 1 passed, 0 failed, 2 skipped by --failed/--resume with no earlier result, 0 without a result
...
Every test passed.
```

and with the third line `failed`, it says `Next: scripts/run-tests.sh --failed re-runs the 1 failed tests.` while `scripts/run-tests.sh --failed` on the same log exits 1: `holds 2 test(s) a --resume skipped whose earlier result is no longer in ...`. The unresolved tests have no known result (the runner's own header says they "may hide an earlier failure"), so "Every test passed" is not established and the suggested `--failed` is refused. The `else` branch at `:702-703` checks only `$failed`, not `$unresolved` (`:81`).

Command: `timeout 120 bash probe-unresolved.sh <scratch> /tmp/cfc3r2c.l3zt passed|failed`, cwd `/tmp/cfc3r2c.l3zt`, report exit 0, `--failed` exit 1, 2026-12-08T22:11:00Z.

**Evidence:** `scripts/test-run-report.sh:79-95,696-704`, `scripts/run-tests.sh:339-345`; `/home/node/.claude/jobs/34c110b8/tmp/cfc3-r2/report-unresolved-passed.out`, `/home/node/.claude/jobs/34c110b8/tmp/cfc3-r2/report-unresolved-failed.out`

---

## Claim 18a: Q-429 run instructions: "The run log under `.bats/` keeps each result as its test ends ... If it stops partway, rerun the same line with `--resume` in place of `--all` (it appends to the same output file). If one test hangs, kill that test's own process ...: bats ends that test and goes on, recording it as the test returns (usually failed; check it in the report). To stop the whole run, TERM its process group ... A TERM to the bats process alone leaves the run and its lock alive. Never Ctrl-C, which makes bats delete the log."

**Location:** `docs/working/questions.md:166-170`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the same mechanisms as Claim 17a and the `>>` append in the command; does not establish the host-side history (first attempt piped into `tail`, WSL reset), which is outside the repo, nor that `.bats/` exists on the host before the redirection opens `.bats/q429-run.out` (it does if an earlier run created it).
**Legibility-target:** for-orchestrator-synthesis

Command line: `scripts/confine-tests.sh -- scripts/run-tests.sh --all >> .bats/q429-run.out 2>&1; scripts/test-run-report.sh` (`:169`); substituting `--resume` keeps `>>`. Stop advice executed as in Claim 17a.

**Evidence:** `docs/working/questions.md:166-170`, `scripts/run-tests.sh:303-372`; `/home/node/.claude/jobs/34c110b8/tmp/cfc3-r2/stop-probe.out`

---

## Claim 18b: "Partial results, 2026-12-08: two attempts each recorded about 1,200 of the 2,807 tests, with the same 23 failures: 3 in `auto-approve-allowed-commands.bats`, 6 "exit scan" tests in `cc-isolated-functions.bats`, 13 in `guides-paste-check.bats`, 1 in `scripts/board.bats`. ... It passes in about a second without confinement"

**Location:** `docs/working/questions.md:172`
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers only that the named files and the named build-loop-check test exist and that 3+6+13+1 = 23; does not establish the host results or the 2,807 total, which come from host runs not on this machine.
**Legibility-target:** for-orchestrator-synthesis

The named test exists: `@test "floor fails closed when main's walk fails, saying where, ..."` (`test/scripts/build-loop-check.bats:298`). `bats --count` over main's 138 files gives 2842 today (paraphrased — no quote available because the count is command output, not a file line), so 2,807 would be an earlier main; verifying it needs the host's run logs.

**Evidence:** `docs/working/questions.md:172`, `test/scripts/build-loop-check.bats:298`

---

## Claim 19: Q-438: "Answer (2026-12-08): [1] waive to ~650 at the first review (491 lines with two reds open), raised to ~720 after the fix round (702 lines)." / "only you can waive the size gate (`workflows/pr-prep.md` step 1a)"

**Location:** `docs/working/questions-archive.md:13298-13312`
**Type:** Reference / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the line counts with step 1a's own command at 5f42828d (491) and f4f3fe78 (702), and the waiver authority; does not establish when the owner answered.
**Legibility-target:** for-orchestrator-synthesis

Step 1a: "Only the user can waive it." (`workflows/pr-prep.md:96`). Its command `git diff --numstat "$BASE"...HEAD -- ':(top)' ':(top,exclude)docs/' ':(top,exclude)runs/' ':(top,exclude,glob)test/skills/*/output/**' | awk '{ n += $1 + $2 } END { print n+0 }'` (`workflows/pr-prep.md:91`) gives `5f42828d 491`, `f4f3fe78 702`, `d4f0ae69 720`, `HEAD 720`. `questions.sh check` passes.

Command: that pipeline per revision, cwd `/workspace/.worktrees/wt-test-run-resume` (read-only git), exit 0, 2026-12-08T22:13Z (output quoted inline here; read-only command, no file written).

**Evidence:** `docs/working/questions-archive.md:13298-13312`, `workflows/pr-prep.md:86-96`

---

## Claim 20a: "A full confined run takes a long time and prints little until it ends, so send its output to a file, not a pipe."

**Location:** `guides/test-hermeticity.md:144`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers what a serial `run-tests.sh --all` prints while it runs; does not dispute the advice (a file, not a pipe into `tail`), which holds on other grounds.
**Legibility-target:** for-author

bats prints a TAP line per test as each ends: `printf 'ok %d %s%s\n' ... >&3` and `printf 'not ok %d ...' >&3` in the test's exit path (`/usr/libexec/bats-core/bats-exec-test:158,177-178`), and the probe's captured output held `not ok 1 p1 plain sleep` and `ok 2 p2 waits on bg` while later tests were still running. `confine-tests.sh` `exec`s the command (`scripts/confine-tests.sh:253,285,292`) and adds no buffering. What showed nothing for hours in Q-429 was `| tail -10`, which prints only at EOF. A precise version: "takes a long time, and a pipe into `tail` shows nothing until it ends". Only under `--jobs N` is output held back per file.

Provenance as Claim 17a.

**Evidence:** `/usr/libexec/bats-core/bats-exec-test:155-182`, `scripts/confine-tests.sh:253-292`; `/home/node/.claude/jobs/34c110b8/tmp/cfc3-r2/stop-probe-run.out`

---

## Claim 20b: "Stop a stuck run by its process group, never with Ctrl-C, which makes bats delete the log; `scripts/run-tests.sh --help` says how."

**Location:** `guides/test-hermeticity.md:144`
**Type:** Staleness / Reference
**Verdict:** Stale
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers what `--help` prints at HEAD; does not dispute the process-group and Ctrl-C advice itself (Claim 17a).
**Legibility-target:** for-author

The sentence was written in f4f3fe78, when the `--resume` help held the `kill -TERM -- -<pgid>` advice. d4f0ae69 moved it to the report; `--help` at HEAD has no `pgid`, `process group` or `TERM` line, only: `scripts/test-run-report.sh reports a run's results so far and, while it runs, how to stop a stuck test or the whole run.` (`scripts/run-tests.sh:51-52`). Precise version: "`scripts/test-run-report.sh`, run while the run goes, says how".

Command: `timeout 30 bash scripts/run-tests.sh --help`, cwd `/tmp/cfc3r2c.l3zt`, exit 0, 2026-12-08T22:10Z; `grep -n -i 'pgid\|process group\|TERM'` over it finds none.

**Evidence:** `scripts/run-tests.sh:39-52`, `git show f4f3fe78:scripts/run-tests.sh` lines 50-58; `/home/node/.claude/jobs/34c110b8/tmp/cfc3-r2/help.out`

---

## Claim 20c: "`scripts/test-run-report.sh` reports the results so far from the run log, while the run goes or after it stopped, and `scripts/run-tests.sh --resume` (under the same wrapper) runs only the tests a stopped run left without a result."

**Location:** `guides/test-hermeticity.md:144`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the report's live/stopped modes and `--resume`'s missed-only selection; does not establish behaviour after a Ctrl-C (no log to report or resume).
**Legibility-target:** for-orchestrator-synthesis

`bats_args+=(--filter-status missed)` (`scripts/run-tests.sh:521`); the report's `(in progress)` and `(stopped before its end)` states (`scripts/test-run-report.sh:85-89`) are asserted by the passing branch tests (Claim 9's run).

**Evidence:** `scripts/run-tests.sh:521`, `scripts/test-run-report.sh:85-89`; `/home/node/.claude/jobs/34c110b8/tmp/cfc3-r2/run-tests-bats.out`

---

## Claim 21: d4f0ae69: "Gate, each suite's own plan line: run-tests.bats + eval-helpers-gating.bats 1..47, 0 not ok; fast suite 1..2435, 0 not ok ...; health-check.bats 1..40; shellcheck and hermeticity-lint pass. The encoder and the counter match bats-preprocess for all 2851 tests (C.UTF-8 and C), 0 differences." / "720 changed code lines"

**Location:** commit d4f0ae69 (message body)
**Type:** Reference / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each count (47, 2435, 40, 2851, 720), the encoder/counter agreement, shellcheck and hermeticity-lint, and run-tests.bats passing; does not establish health-check.bats passing (only its count was checked) or the fast suite's "0 not ok" (in a non-git copy, 2 tests that need a git checkout failed; see FAST-SUITE below).
**Legibility-target:** for-orchestrator-synthesis

`bats --count test/skills/eval-helpers-gating.bats test/scripts/run-tests.bats` → 47; `bats --count test/scripts/health-check.bats` → 40; fast files after report gating (the runner's rule via `skill_has_reports`) → `kept 123: 2435`; all 138 files → 2851; step 1a count → 720. Encoder probe 0 differences (Claim 7a). `shellcheck -x` on the three scripts → rc=0; `scripts/hermeticity-lint --root .` → `139 test file(s) checked, no unstubbed network spawns.` FAST-SUITE: `timeout 900 scripts/run-tests.sh --fast --jobs 8` in a `git archive` copy printed `1..2435` with 2 `not ok`, both caused by the copy having no `.git`: `convention-migrations.bats` "fatal: not a git repository" and `eval-helpers-freshness.bats` "output/*.report.md is gitignored" (a git check). Neither touches the branch's files. The plan line is confirmed; "0 not ok" needs a run in a git checkout (cwd `/tmp/cfc3r2l.W6gg`, exit 1, 2026-12-08T22:14:04Z to 22:16:45Z).

Commands: as listed, cwd `/tmp/cfc3r2c.l3zt` and `/tmp/cfc3r2l.W6gg`, 2026-12-08T22:07-22:14Z.

**Evidence:** `/home/node/.claude/jobs/34c110b8/tmp/cfc3-r2/lint.out`, `/home/node/.claude/jobs/34c110b8/tmp/cfc3-r2/encoder.out`, `/home/node/.claude/jobs/34c110b8/tmp/cfc3-r2/run-tests-bats.out`, `/home/node/.claude/jobs/34c110b8/tmp/cfc3-r2/fast-suite.out`

---

## Claim 22: d4f0ae69: "(before the comment-only condensing; run-tests.bats re-run after it, 1..47)"

**Location:** commit d4f0ae69 (message body)
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the plan-line figure against the suite named; does not establish what was actually re-run.
**Legibility-target:** for-author

`test/scripts/run-tests.bats` alone prints `1..40` (executed, Claim 9); `1..47` is the pair with eval-helpers-gating.bats. Either the re-run was the pair or the figure is wrong. Resembles the logged pattern "the fast suite (2481 ok, --jobs 8)" (a tally attributed to a suite that does not hold it; first seen 2026-12-08), though here the pair is named one sentence earlier, so it reads as shorthand rather than a fabricated figure.

**Evidence:** `/home/node/.claude/jobs/34c110b8/tmp/cfc3-r2/run-tests-bats.out`

---

## Claim 23: d4f0ae69: "R3: run_log_folded and run_log_results told their two inputs apart with NR == FNR. ... the report said "Recorded 0 of N" and --failed refused after the --resume that finished such a run. They now test FILENAME == ARGV[1]. New test; with NR == FNR put back, it fails."

**Location:** commit d4f0ae69 (message body)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the fold's mutation (test fails, report shows `Recorded 0 of 2`); does not establish that the `run_log_results` change is test-covered: with only that awk put back to `NR == FNR` the test passes, since its first input, `.bats/last-run`, always has at least two lines.
**Legibility-target:** for-orchestrator-synthesis

Mutation of `scripts/lib/run-log.sh:43` → exit 1, `Recorded 0 of 2 tests: 0 passed, 0 failed, 2 without a result`. Mutation of `:65` alone → exit 0.

Commands: as Claim 4, plus `sed -i '65s/FILENAME == ARGV\[1\]/NR == FNR/' ...; timeout 300 bats -f 'previous log is empty' test/scripts/run-tests.bats`, exit 0, 2026-12-08T22:08Z.

**Evidence:** `scripts/lib/run-log.sh:43,65`; `/home/node/.claude/jobs/34c110b8/tmp/cfc3-r2/mutation-fold.out`, `/home/node/.claude/jobs/34c110b8/tmp/cfc3-r2/mutation-results.out`

---

## Claim 24: d4f0ae69: "an empty prev-log, which bats leaves when a --failed run is killed before its first test ends" (also the test comment "What such a --failed run leaves: an empty log of its own")

**Location:** commit d4f0ae69 (message body); `test/scripts/run-tests.bats:738-739`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers when bats creates and fills a filter run's log; does not establish how often the empty case arises in practice.
**Legibility-target:** for-author

A `--filter-status failed` run writes a `status-filtered failed` line for every test it skips (each passed one) and every carried-over one, before any test runs (`bats-exec-suite:263-274`). Its log is empty when killed before the first test ends only if it skipped none: every test of the files it re-runs had failed and the previous log had no carried lines. Precise version: "which bats leaves when a --failed run that skipped no test is killed before its first test ends".

**Evidence:** `/usr/libexec/bats-core/bats-exec-suite:259-274`, `test/scripts/run-tests.bats:734-753`

---

## Claim 25a: f4f3fe78: "kill the hung test's own process (bats records it failed and goes on)"

**Location:** commit f4f3fe78 (message body, R1)
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the commit message only; the help, report and Q-429 text were corrected in d4f0ae69 (rubric A11), so nothing in the tree carries it.
**Legibility-target:** for-author

Executed: a test that `wait`s on a killed background `sleep` and one that runs it under `run` are recorded `passed` (Claim 17a). Superseded by d4f0ae69's "usually failed"; record only.

**Evidence:** `/home/node/.claude/jobs/34c110b8/tmp/cfc3-r2/stop-probe.out`, `/home/node/.claude/jobs/34c110b8/tmp/cfc3-r2/stop-probe2.out`

---

## Claim 25b: f4f3fe78: "Checked against bats-preprocess for all 2847 tests of the repo, in C.UTF-8 and C: 0 differences."

**Location:** commit f4f3fe78 (message body, R2)
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the count against the commit's own tree; does not re-establish the result at f4f3fe78 (it holds at HEAD, Claim 7a).
**Legibility-target:** for-author

The f4f3fe78 tree holds 2850 tests (`bats --count` over its 138 files); 2847 is the count before that commit's 3 new run-tests.bats tests (run-tests.bats has 36 `@test` lines at 5f42828d, 39 at f4f3fe78). The check was likely run before the tests were added. Same class as the logged commit-tally entries, but the zero-difference result itself holds (at HEAD, 2851 tests).

Command: `git archive f4f3fe78 | tar -x` into `/tmp/cfc3r2f.l4Nk`, then `bats --count` over all `.bats` files → `2850`, 2026-12-08T22:13Z (output quoted inline; no capture file).

**Evidence:** `test/scripts/run-tests.bats` at 5f42828d / f4f3fe78

---

## Claim 25c: f4f3fe78: "Mutation: with each of the two guards removed, its test fails." / "The unit is 702 changed code lines"

**Location:** commit f4f3fe78 (message body)
**Type:** Behavioral / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the two guards named in A1/A3 (last-run file check, unresolved-missed refusal) at HEAD and the 702 count at f4f3fe78; does not re-run the mutation at f4f3fe78 itself.
**Legibility-target:** for-orchestrator-synthesis

With `if [[ "$unresolved" -gt 0 ]]` replaced by `if false`, "--failed refuses a resumed log whose earlier results are gone" fails, and `--failed` re-runs `h1` and `h3` while skipping the real failure `alpha flaky`. With the `test_file_path` call replaced, "--resume refuses a .bats/last-run that names a file outside test/" fails. Count 702 as Claim 19.

**Evidence:** `scripts/run-tests.sh:341-345,361-364`; `/home/node/.claude/jobs/34c110b8/tmp/cfc3-r2/guards.out`

---

## Claim 26: Test comments: hang_fixture ("second test parks in a sleep (pid in $T/sleep.pid) while $T/hang exists and passes otherwise, and whose third fails"), kill_hung_run ("The TERM goes to timeout, which passes it to the whole process group (a TERM to bats alone would leave the run and its lock)"), and the resume-of-a-resume comment ("its log holds only bats' status-filtered lines for the three tests the first run recorded")

**Location:** `test/scripts/run-tests.bats:517-520,537-540,611-612`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three comments against the fixture code, GNU timeout's group signalling (it runs its child in its own process group and signals the group) and bats' filter writes; does not establish the comments of pre-existing tests.
**Legibility-target:** for-orchestrator-synthesis

Fixture: `'@test "h2" { if [ -f "$BATS_TEST_DIRNAME/../hang" ]; then sleep 20 & echo $! > "$BATS_TEST_DIRNAME/../sleep.pid"; wait; fi; }'` and `'@test "h3" { false; }'` (`:523-524`). `runner_bg` wraps the runner in `timeout -s TERM 60` (`:83-85`) and `kill_hung_run` asserts `[ "$rc" -eq 143 ]` then `wait_unlocked` (`:553-554`). The resume filters alpha steady, alpha flaky and h1 (results in the first log) and, its h2 killed, writes nothing else (`bats-exec-suite:263-274`). All pass (Claim 9's run).

**Evidence:** `test/scripts/run-tests.bats:76-86,517-556,607-636`; `/home/node/.claude/jobs/34c110b8/tmp/cfc3-r2/run-tests-bats.out`

---

## Claim 27: Test comment "Only the two failures re-run: the earlier segment's passes were folded in as passes, not left as bats' result-less status-filtered lines." and test names of the new section

**Location:** `test/scripts/run-tests.bats:596-597` (names at `:558-734`)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the assertion lines under that comment and that each test name matches what its body asserts; does not establish coverage beyond those assertions (for example, Claim 17b's report state is not tested).
**Legibility-target:** for-orchestrator-synthesis

The assertions `[[ "$output" == *"1..2"* ]]`, `*"ok 1 alpha flaky"*`, `*"not ok 2 h3"*` and `! grep -q '^status-filtered missed ' "$LOG_DIR/2000-01-01 00:00:02 UTC.log"` (`:599-604`) check exactly that. Each of the nine new test names describes its body (read in full, `:558-753`); all pass in the copy.

**Evidence:** `test/scripts/run-tests.bats:558-753`; `/home/node/.claude/jobs/34c110b8/tmp/cfc3-r2/run-tests-bats.out`

---

## Claims Requiring Attention

### Incorrect
- **Claim 17b** (`scripts/test-run-report.sh:700-703`): with unresolved `status-filtered missed` lines and a complete count, the report prints "Every test passed." or suggests `--failed`, which the runner refuses; the branch should check `$unresolved` (e.g. say the run must be re-run in full).
- **Claim 20a** (`guides/test-hermeticity.md:144`): a serial run prints a TAP line per test; "prints little until it ends" describes the `| tail` pipe, not the run.
- **Claim 25a** (commit f4f3fe78): "bats records it failed": a leaf kill can record a pass; already corrected in the tree by d4f0ae69 (record only).

### Stale
- **Claim 13** (`scripts/run-tests.sh:485`): the comment still describes raw log lines; the code now reads `run_log_results` lines `failed\t<file>\t<name>`.
- **Claim 20b** (`guides/test-hermeticity.md:144`): "`scripts/run-tests.sh --help` says how" to stop a run; since d4f0ae69 the help points to the report, which says how.

### Mostly Accurate
- **Claim 7b** (`scripts/lib/run-log.sh:84-85`): the "-e91" example cannot occur ("é" and U+0E91 are alnum in C.UTF-8); a real case is `",2"` vs U+02C2, both `test_-2c2`.
- **Claim 14** (`scripts/test-run-report.sh:9-12`): "--failed when it ended with failures" needs "and no skipped test's earlier result is missing" (see 17b).
- **Claim 22** (commit d4f0ae69): "run-tests.bats re-run after it, 1..47": that suite alone is 1..40.
- **Claim 24** (commit d4f0ae69; `test/scripts/run-tests.bats:738-739`): a killed `--failed` run leaves an empty log only if it skipped no test.
- **Claim 25b** (commit f4f3fe78): "all 2847 tests": that commit's tree holds 2850.

### Unverifiable
- **Claim 18b** (`docs/working/questions.md:172`): the host run's partial results and its 2,807 total need the host's run logs.

---

## Goal-Alignment Note

- **Success criterion (verbatim):** A markdown report saved to /workspace/.worktrees/wt-test-run-resume/docs/reviews/code-fact-check-report-r2.md, structured per the code-fact-check skill, with `Commit: d6fb1187` as its first line.
- **Answered:** All six claim groups in the brief were checked, executing where possible in throwaway copies: run-log.sh (fold, results, empty/missing prev, last line wins, both test forms, encoder copy, run_log_newest); run-tests.sh (--resume help, Resumed logs header, test_file_path, the fold's temp-file removal and mode, the unresolved refusal, the file pick); the report header, exit codes and Next lines; Q-429, Q-438 and the guide paragraph; d4f0ae69 and f4f3fe78 figures and mutation claims; the new tests' comments and names. The R3, A11, A12, A13 and A14 fixes hold. Found since the fix rounds: one Incorrect report output (17b) and two Stale comments (13, 20b) left by d4f0ae69's moves. The guide sentence (20a) and the encoder example (7b) are also wrong.
- **Out of scope:** code quality, security and performance (sibling critics); docs/reviews/ files (context only). The hallucination-pattern log was not updated: no Incorrect here is a fabricated symbol, and this pass edits only its report.
- **Escalate:** none. Claim 17b is for the author (a display gap in an edge state the runner already refuses), not an owner decision.
