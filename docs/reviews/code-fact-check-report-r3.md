Commit: 4ad9bf7c

# Code Fact-Check Report

**Repository:** claude-workflows (worktree `/workspace/.worktrees/wt-test-run-resume`, branch `feat/test-run-resume`)
**Scope:** `git diff main...HEAD` (HEAD 4ad9bf7c; code identical to fe6e2ec7), docs/reviews excluded; claims in `scripts/run-tests.sh`, `scripts/lib/run-log.sh`, `scripts/test-run-report.sh`, `guides/test-hermeticity.md`, `test/scripts/run-tests.bats`, and commit fe6e2ec7's body. Confirming pass, Stage 1 replicate 3.
**Checked:** 2026-12-08
**Total claims checked:** 23
**Summary:** 17 verified, 4 mostly accurate, 0 stale, 1 incorrect, 1 unverifiable

Hallucination-pattern log read before checking (`docs/reviews/hallucination-patterns.md`). One logged pattern is relevant: **"the fast suite (2481 ok, --jobs 8)" claimed in commit f4f3fe78, but the fast suite holds 2435**. Claim 21 below (fe6e2ec7's gate figures) was checked against it.

Probe provenance. All probes ran under `timeout`, in temp copies under `/home/node/.claude/jobs/34c110b8/tmp/cfc4-r3/`. `/workspace/.bats` was not touched. Captured output is in `/home/node/.claude/jobs/34c110b8/tmp/cfc4-r3/logs/`:

| Log | Command (cwd) | Exit | Time (UTC) |
|---|---|---|---|
| `probe-verdict2.out` | `TMPDIR=$S bash probe-verdict.sh /workspace/.worktrees/wt-test-run-resume $S/logs/probe-verdict2.out` (cwd `$S` = `.../cfc4-r3`). It builds a mini-repo from copies of the three scripts and makes one real run for bats' log format. Then it crafts six logs: partial; unresolved; partial and unresolved; complete with a failure; complete and passing; no log of its own. On each it runs the report, `--resume` and the report again, and `--failed`, restoring the state between modes. Script: `$S/probe-verdict.sh` | 0 | 2026-12-08T22:33:19Z–22:33:20Z |
| `gate-exit.txt`, `run-tests.tap`, `eval-helpers-gating.tap`, `health-check.tap` | `timeout 1200 bats --tap <suite>`, each suite alone (cwd `$S/copy.asDoMK`, a `git archive HEAD` copy) | 0, 0, 0 | 2026-12-08T22:31:59Z–22:34:40Z |
| `mutation.tap`, `mutation.time` | the `unresolved` branch deleted from `run_log_verdict` in a copy (`$S/mut.*`), then `timeout 600 bats --tap -f 'all refuse a resumed log' test/scripts/run-tests.bats` | 1 (test fails) | 2026-12-08T22:33:48Z |
| `encoder.out` | `run_log_encode` and bats-preprocess's `bats_encode_test_name` on `!90` and `←`, under C.UTF-8 and C | 0 | 2026-12-08T22:33:32Z, 22:33:41Z |
| `counts.out` | `bats --count` over all 138 `.bats` files, over the fast files, and over the fast files left after report gating; `run_log_count` against `bats --count` per file (cwd copy) | 0 | 2026-12-08T22:34:02Z |
| `names.out` | `run_log_names` encoded names against `bats-preprocess`'s `bats_test_function` names for every file, under C.UTF-8 and C (cwd copy) | 0 | 2026-12-08T22:35Z |
| `hist-counts.out` | `bats --count` on `git show <c>:test/scripts/run-tests.bats` and `eval-helpers-gating.bats` for d4f0ae69 and fe6e2ec7 | 0 | 2026-12-08T22:35Z |
| `emptylog.out` | a plain `bats` run and a `bats --filter-status failed` run that skips nothing, each killed with `timeout -s TERM 3 setsid bats …` before its test ends (cwd `$S/emptylog.*`). The leftover `sleep` processes were then stopped by pgid. | 124, 124 | 2026-12-08T22:35:15Z |
| `grep-pipe.out` | `script -qfc "bash -c '(echo ok 1; sleep 3; echo ok 2) \| grep ok'" /dev/null`, with each line timestamped on arrival | 0 | 2026-12-08T22:36Z |
| `lint.out`, `hlint.out` | `shellcheck -x` on the three scripts; `scripts/hermeticity-lint --root .` (cwd copy) | 0, 0 | 2026-12-08T22:37:40Z |
| `report-args.out` | `bash scripts/test-run-report.sh foo`; `… --help` (cwd worktree, read-only) | 2, 0 | 2026-12-08T22:36Z |
| `fast.out`, `fast.time` | `timeout 1500 bash scripts/run-tests.sh --fast --jobs 8` (cwd copy) | see Claim 21 | started 2026-12-08T22:34:58Z |

---

## Claim 1: "A log line is "<state> <absolute file>\t<encoded test name>", <state> being passed, failed, or "status-filtered <filter>": a test a --filter-status run (--failed, --resume) skipped for its result in the log before, or carried over from that log's own status-filtered lines for the same filter."

**Location:** `scripts/lib/run-log.sh:5-8`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the line format bats 1.8.2 writes and the two origins of a status-filtered line; does not establish the format for any other bats version.

bats writes `printf "%s %s\t%s\n" "$state" "$BATS_TEST_FILENAME" "$BATS_TEST_NAME" >>"$BATS_RUNLOG_FILE"` (`/usr/libexec/bats-core/bats-exec-test:186`). Filtered tests get `printf "status-filtered %s %s\n" "$filter_status" "$line" >>"$BATS_RUNLOG_FILE"` (`bats-exec-suite:267`). Carried lines come from `"status-filtered $filter_status"*) last_filtered_tests+=(…)` (`:247-248`) and are re-written at `:272-274`. Other filters' status-filtered lines are ignored (`:250`). The real run in `probe-verdict2.out` produced `passed <abs>/test/a.bats<TAB>test_t1`.

**Evidence:** `/usr/libexec/bats-core/bats-exec-test:186`, `/usr/libexec/bats-core/bats-exec-suite:227-274`, logs/probe-verdict2.out

---

## Claim 2: "bats takes the first name of `ls -1r` in <dir>, whatever its suffix … `sed -n 1p` reads all input, so sort cannot SIGPIPE."

**Location:** `scripts/lib/run-log.sh:10-17`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers bats' pick of the previous log and the pipeline's tail; does not establish that the runner keeps only `*.log` files in that directory (only that the fold's temp file goes elsewhere, `run-tests.sh:313`).

`if IFS='' read -d $'\n' -r BATS_PREVIOUS_RUNLOG_FILE < <(ls -1r "$BATS_RUN_LOGS_DIRECTORY")` (`bats-exec-suite:227`) takes the first name, whatever its suffix. `find "$1" -maxdepth 1 -type f -name '*.log' -printf '%f\n' | sort -r | sed -n 1p` (`run-log.sh:16`) ends in `sed -n 1p`, which reads to EOF. The temp file is `mktemp "$REPO_ROOT/.bats/fold.XXXXXX"` (`run-tests.sh:313`), which is outside `.bats/.bats/run-logs/`.

**Evidence:** `scripts/lib/run-log.sh:14-17`, `/usr/libexec/bats-core/bats-exec-suite:227`, `scripts/run-tests.sh:313`

---

## Claim 3: "FILENAME, not NR == FNR, tells the files apart: bats leaves an empty log when a run ends no test and carries nothing over" (and the renamed test "a resume whose previous log is empty (a run that ended no test and carried nothing over) is counted in full")

**Location:** `scripts/lib/run-log.sh:30-32`; `test/scripts/run-tests.bats:741`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers when bats 1.8.2 creates an empty log and why FILENAME is needed; does not establish behaviour under parallel `--jobs` runs.

The FILENAME rationale holds. With an empty `<prev>`, `NR == FNR` would hold for every line of `<log>`. The awk now tests `FILENAME == ARGV[1]` (`run-log.sh:34`). The test at `:741` passes (`run-tests.tap` ok 40).

The condition is imprecise. Only a `--filter-status` run creates an empty log. Its carry-over loop opens the log for append whether or not it writes anything: `done >>"$BATS_RUNLOG_FILE"` (`bats-exec-suite:272-274`). A plain run that ends no test leaves no log at all. In `emptylog.out`, the killed plain run left the run-log directory empty, and the killed `--filter-status failed` run that skipped nothing left a 0-byte `2026-12-08 22:35:18 UTC.log`. A `--resume` that skips any test also writes status-filtered lines (`:267`), so its log is not empty.

Precise version: "bats leaves an empty log when a --filter-status run skips no test, carries no line over, and ends no test". The test body's own comment already says this: "What a --failed run that skipped nothing and was killed before its first test ended leaves" (`run-tests.bats:745-746`).

**Evidence:** `scripts/lib/run-log.sh:30-43`, `/usr/libexec/bats-core/bats-exec-suite:264-274`, `test/scripts/run-tests.bats:741-760`, logs/emptylog.out

---

## Claim 4: "run_log_folded <log> <prev>: <log> with each status-filtered line whose test has a result in <prev> … replaced by that result, once per test; other lines as they are. No <prev> file: <log>."

**Location:** `scripts/lib/run-log.sh:19-23`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the awk program's replacement and dedupe and the missing-prev branch; does not establish the fold of a `<prev>` that itself holds unresolved status-filtered lines (those are not results, so they stay unresolved).

`if [[ ! -f "$prev" ]]; then cat -- "$log"` (`:26-28`). Results come only from `/^(passed|failed) /` lines of prev (`:35`). `if (t in r) { if (!(t in shown)) print r[t]; shown[t] = 1; next }` (`:40`) prints each result once, and `{ print }` (`:42`) passes other lines through. The branch test "--resume of a killed resume finishes the run with every earlier result kept" passes (`run-tests.tap` ok 33).

**Evidence:** `scripts/lib/run-log.sh:24-44`, logs/run-tests.tap

---

## Claim 5: "run_log_results … one line per test of the files <last-run> lists … the last line wins for a test written twice. Its line count is the number of tests the run recorded. The runner and the report both read a run's results through it."

**Location:** `scripts/lib/run-log.sh:46-51`
**Type:** Behavioral / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the function and its callers in the branch; does not establish anything about tests with duplicate encoded names (both collapse to one key, the documented encoder ambiguity).

`($2 in want) { r[$2 "\t" $3] = $1 }` (`:57`) keeps the last state per file and name, restricted to `run_log_files "$last_run"` (`:58`). Its callers are `run-tests.sh:321` and `test-run-report.sh:65`. Both then take `wc -l <<< "$results"` as the recorded count (`run-tests.sh:324`, `test-run-report.sh:69`).

**Evidence:** `scripts/lib/run-log.sh:52-60`, `scripts/run-tests.sh:321-325`, `scripts/test-run-report.sh:65-69`

---

## Claim 6: "run_log_field and run_log_files read .bats/last-run for the runner, the report and run_log_results" (fe6e2ec7, A15), with run-log.sh's description of last-run: ""expected=<bats --count>", "prev-log=<newest log then>", then one selected file per line."

**Location:** `scripts/lib/run-log.sh:62-65`
**Type:** Architectural / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers every reader of `.bats/last-run` in `scripts/`, `hooks/` and `test/lib`, plus the one writer; does not establish the format of a last-run file written by a pre-branch runner (same three-part format, unchanged writer).

The writer is unchanged: `echo "expected=$expected"`, `echo "prev-log=$(newest_log)"`, `printf '%s\n' "${files[@]}"` (`run-tests.sh:536-540`). The readers are `run_log_field() { sed -n "s/^$2=//p" "$1"; }` and `run_log_files() { sed '1,2d' "$1"; }` (`run-log.sh:64-65`). A grep of `scripts`, `hooks`, `test/lib` and `test/skills/*.bash` for `LAST_RUN|last_run|expected=|prev-log|1,2d` finds no other parse site.

- Runner: `run_log_field … expected` and `prev-log` (`run-tests.sh:300-301`), `run_log_files` (`:335`, `:355`), `run_log_results` (`:321`). The only other use, `! -f "$LAST_RUN"` (`:296`), is an existence check.
- Report: `:43-44`, `:46`, `:65`.
- Library: `run_log_results` reads last-run through `run_log_files` (`:58`).
- Tests read last-run directly with `sed -n 1p` and `sed -n 3p` (`run-tests.bats:222-223,399,585`). Those are assertions, not readers.

**Evidence:** `scripts/lib/run-log.sh:58,64-65`, `scripts/run-tests.sh:296-355,536-540`, `scripts/test-run-report.sh:38-65`

---

## Claim 7: "run_log_verdict <results> <expected>: the one rule runner and report apply. partial: fewer results than tests (or no count); --resume finishes it. unresolved: a test a --resume skipped has no earlier result (its log is gone) and may hide a failure; only a full run helps. complete: otherwise."

**Location:** `scripts/lib/run-log.sh:67-77`
**Type:** Behavioral / Architectural
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the function body, its three call paths, and their output on the six crafted logs; does not establish the outcome when results exceed the expected count, which only a hand-edited or same-second-appended log could produce.

There is one rule, and all three callers apply it. The runner uses `verdict="$(run_log_verdict "$results" "$expected")"` (`run-tests.sh:322`), and the report uses `next="$(run_log_verdict "$results" "$expected")"` (`test-run-report.sh:75`). The probe outputs match the rule:

| Log | Report | `--resume` | `--failed` |
|---|---|---|---|
| partial | "(stopped before its end)", Next `--resume` | ran the 1 missing test (`1..1`, `ok 1 t3`), exit 0 | "recorded 2 of 3 … Run --resume", exit 1 |
| unresolved (count complete, prev log removed) | "(ended)", "Next: run the full selection again. 2 test(s)…" | "holds 2 test(s) a --resume skipped…", exit 1 | same message, exit 1 |
| complete with a failure | "Next: scripts/run-tests.sh --failed re-runs the 1 failed tests." | "recorded all 3 tests; nothing to resume", exit 0 | re-ran `t2` only (`1..1`, `not ok 1 t2`), exit 1 |
| complete, all passed | "Every test passed." | nothing to resume, exit 0 | "nothing to re-run", exit 0 |

Two imprecisions remain:

1. **The `partial` wording.** The code is `if [[ ! "$2" =~ ^[0-9]+$ || "$n" -ne "$2" ]]; then echo partial` (`:74`), so more results than expected is also `partial`, not "complete: otherwise".
2. **Rule order.** `partial` is tested before `unresolved`. A log that is both short and holds unresolved lines gets `partial`, so `--resume` runs it. See Claim 14 for that case's effect.

**Evidence:** `scripts/lib/run-log.sh:71-77`, `scripts/run-tests.sh:321-340`, `scripts/test-run-report.sh:75-80,139-149`, logs/probe-verdict2.out

---

## Claim 8: "The two test lines bats 1.8.2's preprocessor recognises, copied from bats-preprocess … (BATS_TEST_PATTERN_COMMENT, unanchored as there)" / "run_log_count <file>: how many tests bats would find in it."

**Location:** `scripts/lib/run-log.sh:79-86`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers byte-equality of the two regexes and the counts on this repo's 138 suites; does not establish the count for suites with generated tests (`bats_test_function` written by hand), which the regexes do not see.

`bats-preprocess:34-35` holds `BATS_TEST_PATTERN="^[[:blank:]]*@test[[:blank:]]+(.*[^[:blank:]])[[:blank:]]+\{(.*)\$"` and the unanchored `BATS_TEST_PATTERN_COMMENT="[[:blank:]]*([^[:blank:]()]+)…@test[[:blank:]]*\$"`. These are identical to `run-log.sh:82-83`. In `counts.out`, `run_log_count` summed to 2851 against `bats --count` 2851, with 0 files differing.

**Evidence:** `scripts/lib/run-log.sh:82-86`, `/usr/libexec/bats-core/bats-preprocess:34-35`, logs/counts.out

---

## Claim 9: "a copy of bats_encode_test_name in bats-preprocess. Encoding a known name and matching it is exact; decoding a log name is not: "!90" and "←" both encode as "-2190"."

**Location:** `scripts/lib/run-log.sh:88-91`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the example under a UTF-8 locale and name-for-name agreement with bats on all 2851 tests in C.UTF-8 and C; does not establish the collision under C, where `←` encodes as `-e2-86-90` (no collision).

In `encoder.out`, both the library and bats' own `bats_encode_test_name` give `!90 -> test_-2190` and `← -> test_-2190` under C.UTF-8. Under C, both give `← -> test_-e2-86-90`. The function body matches `bats-preprocess:4-31` line for line, quirks included: `a_b-c` encodes as `test_a-2d5fb-2dc` in both. In `names.out`, the encoded names equal `bats-preprocess`'s `bats_test_function` names for all 2851 tests, with 0 files differing, in C.UTF-8 and in C.

**Evidence:** `scripts/lib/run-log.sh:92-113`, `/usr/libexec/bats-core/bats-preprocess:4-31`, logs/encoder.out, logs/names.out

---

## Claim 10: "--resume … run only the tests of its files its log holds no result for (bats --filter-status missed). Like --failed it takes no category flag or FILE, and combines with --jobs, not with --failed (exit 2). … exit 0 when nothing is left. A file since removed is left out with a warning. A Ctrl-C'd run cannot be resumed: bats deletes its log."

**Location:** `scripts/run-tests.sh:39-46`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers these sub-claims except the exit-1 list (Claim 11); does not establish `--resume` under `--jobs` (not probed here).

- **Filter.** `bats_args+=(--filter-status missed)` (`:510`). bats' `missed` filter runs tests found in neither `failed_tests` nor `passed_tests` (`bats-exec-suite:215-218`).
- **Usage errors.** Exit 2 for `--resume --failed`, `--resume --fast` and `--resume test/alpha.bats` (`:192-201`; `run-tests.tap` ok 35).
- **Nothing left.** A complete log exits 0 with "nothing to resume" (`probe-verdict2.out`).
- **Removed file.** It gets "WARNING: --resume: $file no longer exists; left out" (`:346-348`; ok 36).
- **Ctrl-C.** `if [[ -d "$BATS_RUN_LOGS_DIRECTORY" && -n "${BATS_INTERRUPTED:-}" ]]; then … rm "$BATS_RUNLOG_FILE"` (`bats-exec-suite:355-357`).

**Evidence:** `scripts/run-tests.sh:192-201,344-358,510`, `/usr/libexec/bats-core/bats-exec-suite:215-218,355-357`, logs/run-tests.tap, logs/probe-verdict2.out

---

## Claim 11: "Exit 1: no run recorded, no log of its own, a last-run file outside test/, or a log --failed refuses (see "Resumed logs")"

**Location:** `scripts/run-tests.sh:43-45`
**Type:** Behavioral / Error-handling
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers each exit-1 path of `--resume` before bats runs; does not cover bats' own exit 1 when a resumed test fails.

The first three paths hold:

| Path | Code | Probe or test |
|---|---|---|
| No run recorded | `:296-298` | ok 34 |
| No log of its own | `:302-304` | probe no-own-log, exit 1 |
| A last-run file outside test/ | `:350-352` | ok 38 |

"A log --failed refuses" is broader than the code. `--failed` refuses both partial and unresolved logs (`:326-333`). `--resume` refuses only unresolved ones (`:326-328`) and runs partial ones; that is its purpose. The probe's partial case shows `--failed` exit 1 and `--resume` running `1..1`, exit 0.

There is also one more exit-1 path, not listed: "none of the last run's files exists any more" (`:356-358`).

Precise version: "…or a log run_log_verdict calls unresolved (see "Resumed logs"); also when none of its files is left".

**Evidence:** `scripts/run-tests.sh:294-361`, logs/probe-verdict2.out, logs/run-tests.tap

---

## Claim 12: "bats writes a test a --filter-status run (--failed, --resume) skipped as a "status-filtered <filter>" line, which keeps no result. Before --failed or --resume reads the newest log, the runner folds it … itself folded before, so one level suffices while every log of the chain is there (logs are never pruned). A folded log then holds a result for every test bats ran, and --failed sees a resumed run's earlier failures."

**Location:** `scripts/run-tests.sh:85-92`
**Type:** Behavioral / Invariant
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the fold's trigger and the one-level argument for chains made only of runner invocations; does not establish chains in which bats was run directly (`--filter-status` outside the runner), which nothing folds.

**The trigger.** The fold runs when `[[ -n "$prev_log" && -f "$RUN_LOG_DIR/$prev_log" ]] && grep -q '^status-filtered ' …` (`:311-312`), before bats runs.

**The one-level argument.** Every prev-log of a filter run was the newest log when that run started. If it held status-filtered lines and its own prev existed, the runner folded it in place then (`:313-317`). So it holds results when it is later read as prev.

**Executed evidence.** These `run-tests.tap` cases pass:
- ok 32: the killed run, then `--resume`, then `--failed` re-runs only the two failures. The folded log has no `status-filtered missed` line.
- ok 33: a killed resume of a killed run.

Confidence is Medium because the chain invariant is argued from call order rather than exhaustively executed.

**Evidence:** `scripts/run-tests.sh:306-319`, logs/run-tests.tap

---

## Claim 13: "The temp file sits outside the log directory … The temp file is removed if the fold fails, and the folded log keeps the log's own mode (mktemp creates 0600)."

**Location:** `scripts/run-tests.sh:306-310`
**Type:** Error-handling / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the trap and chmod within the block; does not establish cleanup on SIGKILL (no trap can).

The block is `fold_tmp="$(mktemp "$REPO_ROOT/.bats/fold.XXXXXX")"`, `trap 'rm -f -- "$fold_tmp"' EXIT`, the fold, `chmod --reference="$RUN_LOG_DIR/$last_log" -- "$fold_tmp"`, `mv -f`, then `trap - EXIT` (`:313-318`). Under `set -euo pipefail` (`:139`), a failing fold or chmod exits through the EXIT trap.

**Evidence:** `scripts/run-tests.sh:139,311-319`

---

## Claim 14: "An unresolved "status-filtered missed" line may hide a failure, so --failed and --resume refuse such a log (run_log_verdict)." Also fe6e2ec7's body: "--failed and --resume both refuse an unresolved log, and the report advises a full run."

**Location:** `scripts/run-tests.sh:92-93`; commit fe6e2ec7 body (R4)
**Type:** Behavioral / Error-handling
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers logs whose result count equals `expected` (refused) and logs that are also short (not refused); does not establish how often the second case arises on a host.

When the log's count is complete, both modes refuse and the report says to run a full selection. In the probe's unresolved case, both exit 1 with "holds 2 test(s) a --resume skipped…", and the report prints "Next: run the full selection again." The branch test passes (ok 39).

A log that holds unresolved lines **and** is short of `expected` is not refused by `--resume`. `run_log_verdict` returns `partial` first (`run-log.sh:74`). The probe's partial-and-unresolved case shows the whole sequence:

1. The report says "(stopped before its end)", counts "2 skipped by --failed/--resume with no earlier result, 1 without a result", and prints "Next: scripts/run-tests.sh --resume".
2. `--resume` runs the missing test (`1..1`, `ok 1 t3`), exit 0.
3. Only then does the report say "Next: run the full selection again", and both modes refuse.

On a host this is the sequence of a killed run, then a killed resume, then the first log removed. The user is sent to finish a multi-hour resume whose result must be thrown away for a full run.

Precise version: "…so --failed refuses such a log, and --resume refuses it once nothing is left to run".

**Evidence:** `scripts/lib/run-log.sh:71-77`, `scripts/run-tests.sh:322-340`, `scripts/test-run-report.sh:141-144`, logs/probe-verdict2.out (CASE partial-and-unresolved)

---

## Claim 15: "test_file_path <arg>: print <arg> (absolute, or relative to the repo root) fully resolved, so no symlink leads out of test/, or say why it is not a test file and return 1. Used for FILE and for --resume's last-run files."

**Location:** `scripts/run-tests.sh:225-227`
**Type:** Behavioral / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the function and its two callers; does not establish TOCTOU safety between the check and bats' open (out of scope per constraints S1).

The function does `path="$(realpath -e -- "$path")"`, then `[[ "$path" != "$(realpath -e -- "$TEST_DIR")"/* ]]` → "ERROR: not under test/" and `return 1` (`:239-243`). Its callers are `:251` (FILE) and `:350` (`--resume`). Test ok 38 passes. In `probe-verdict.out`, the first, discarded probe ran a copied repo whose last-run named the original's file and got "ERROR: not under test/" and exit 1, which is the case the comment at `:341-343` describes.

**Evidence:** `scripts/run-tests.sh:228-245,251,350`, logs/run-tests.tap, logs/probe-verdict.out

---

## Claim 16: "# run_log_results lines are "<state>\t<absolute file>\t<test id>"." (the --failed pick)

**Location:** `scripts/run-tests.sh:474-475`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the field order the awk reads; does not establish the pre-existing comment at `:468-472`, which describes the log, not `$results`.

`run_log_results` prints `r[k] "\t" k` with k = `$2 "\t" $3` (`run-log.sh:57-58`). `awk -F'\t' '$1 == "failed" { print $2 }'` (`:475`) reads that order. In the probe's complete-with-failure case, `--failed` kept `a.bats` and ran only `t2`.

**Evidence:** `scripts/run-tests.sh:473-488`, `scripts/lib/run-log.sh:57-59`, logs/probe-verdict2.out

---

## Claim 17: Report header: "It prints how many tests have a result and how many failed, which files are complete, partway or not started, each failed test's name, and what comes next, by the runner's own rule (run_log_verdict in lib/run-log.sh). It reads .bats/last-run and the newest run log and writes nothing; it tries the run lock for an instant … A file's total is counted from the file as it is now, as bats' preprocessor finds tests, running no bats and no test code … A failed name no longer in its file shows in bats' encoding."

**Location:** `scripts/test-run-report.sh:9-17`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the printed sections, the verdict source, the counting method and the name fallback; does not establish that "reads … the newest run log" is the whole read set. It also reads the prev log (`:65`) and each listed test file (`:101`, `:131`).

- **Verdict source.** `next="$(run_log_verdict "$results" "$expected")"` (`:75`).
- **Counting.** `run_log_count` (`:101`) is pure bash. Claim 8 shows its counts agree with bats.
- **Name fallback.** `${name_of["$f"$'\t'"$id"]:-$id}` (`:134`).
- **Writes nothing.** No redirection to a file in the script. `flock -n "$RUN_LOCK" true` runs only when `-f "$RUN_LOCK"` (`:50-51`).
- **Printed sections.** All appear in `probe-verdict2.out`.

**Evidence:** `scripts/test-run-report.sh:43-149`, logs/probe-verdict2.out

---

## Claim 18: "Exit status: 0 when a report or a one-line state was printed, 1 when .bats/last-run is missing, 2 for a bad argument."

**Location:** `scripts/test-run-report.sh:19-20`
**Type:** Behavioral / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the argument, missing-last-run, one-line and full-report paths; does not establish exit status on an unreadable log or test file under `set -e`.

| Case | Result |
|---|---|
| `foo` | "Usage: …", rc=2 (`report-args.out`) |
| Missing last-run | exit 1 (`:38-41`; test ok 34) |
| One-line state | exit 0 (`:55-61`; probe no-own-log) |
| Full reports | exit 0 in all five probe cases |

**Evidence:** `scripts/test-run-report.sh:29-41,55-62`, logs/report-args.out, logs/probe-verdict2.out

---

## Claim 19: Report "Next" lines: mid-run "… To stop the run, TERM its process group …; a TERM to the bats process alone leaves the run and its lock alive. Not Ctrl-C, which makes bats delete this log. Then scripts/run-tests.sh --resume, under the same wrapper as the run."; partial → "--resume runs the tests without a result"; unresolved → "… so --failed and --resume refuse this log."; failures → "--failed re-runs the N failed tests."; else "Every test passed."

**Location:** `scripts/test-run-report.sh:139-149`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers each branch against the runner's actual response; does not establish the leaf-kill advice's "usually failed" outcome, which depends on the test.

| Next line | What the runner then did (`probe-verdict2.out`) |
|---|---|
| Partial | `--resume` ran the rest |
| Unresolved | Shown only when the count is complete, and both modes then refused |
| Failures | `--failed` re-ran only `t2` |
| All pass | "Every test passed." |

The mid-run line is asserted by `kill_hung_run` (`run-tests.bats` "(in progress)", "Not Ctrl-C…", "kill -TERM -- -<pgid>").

`emptylog.out` shows the TERM-to-bats-alone sub-claim. After `timeout -s TERM` signalled a `setsid`'d `bats`, the `bats`, `bats-exec-*` and `sleep 30` processes all remained in its process group until the group was TERMed.

**Evidence:** `scripts/test-run-report.sh:138-149`, `/usr/libexec/bats-core/bats-exec-suite:355-357`, logs/probe-verdict2.out, logs/emptylog.out

---

## Claim 20a: "A full confined run takes hours, and a pipe into `tail` … shows nothing until it ends, so send its output to a file."

**Location:** `guides/test-hermeticity.md:144`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers `tail`'s behaviour (it prints its last lines only at EOF, so the no-output half holds); does not establish "takes hours", which needs a confined run on the host (no confinement primitive here).

`tail -10` must see EOF before it knows the last ten lines (paraphrased — no quote available because this is coreutils behaviour, not repo code). The hours figure rests on Q-429's host attempts ("two attempts each recorded about 1,200 of the 2,807 tests", `docs/working/questions.md`), which cannot be reproduced here.

**Evidence:** `guides/test-hermeticity.md:144`, `docs/working/questions.md:166-170`

---

## Claim 20b: "… a pipe into … `grep` shows nothing until it ends"

**Location:** `guides/test-hermeticity.md:144`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** Medium
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers GNU grep writing to a terminal; does not establish grep piped onward or `grep -c`, which do hold output until EOF.

GNU grep on a terminal prints each matching line as it arrives. In `grep-pipe.out`, `(echo ok 1; sleep 3; echo ok 2) | grep ok` under a pty printed `ok 1` at 1796769386 and `ok 2` at 1796769389, three seconds apart.

The guide's advice (send output to a file) still stands for the crash case. The stated mechanism is true for `tail`, not for `grep`. The stakes are low: a reader would only avoid grep.

Precise version: "a pipe into `tail` shows nothing until it ends, and a pipe loses everything when the machine resets".

**Evidence:** `guides/test-hermeticity.md:144`, logs/grep-pipe.out

---

## Claim 21: fe6e2ec7 body: "Gate, each suite run alone, its own plan line: run-tests.bats 1..40, eval-helpers-gating.bats 1..7, health-check.bats 1..40, fast suite 1..2435 (0 not ok in each); shellcheck and hermeticity-lint pass. Names and counts match bats-preprocess for all 2851 tests (C.UTF-8 and C), 0 differences." Also "Correction to d4f0ae69's body: its "1..47" was the plan line of run-tests.bats and eval-helpers-gating.bats run together; run-tests.bats alone was 1..40."

**Location:** commit fe6e2ec7 body
**Type:** Reference / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers each plan line, the 0-not-ok results of the three named suites, the 2851 name/count match, both lints, and the d4f0ae69 correction; for the fast suite's "0 not ok", see the note below.

Checked against the logged pattern "fast suite (2481 ok) … holds 2435". This commit does not repeat it.

| Figure | Result | Log |
|---|---|---|
| run-tests.bats 1..40 | 1..40, 40 ok, 0 not ok | `run-tests.tap` |
| eval-helpers-gating.bats 1..7 | 1..7, 7 ok, 0 not ok | `eval-helpers-gating.tap` |
| health-check.bats 1..40 | 1..40, 40 ok, 0 not ok | `health-check.tap` |
| Fast suite 1..2435 | Raw fast files count 2470; after the runner's report gating drops `code-review-format.bats` and `draft-review-format.bats`, 2435 | `counts.out` |
| 2851 tests, 0 differences | 2851 by `bats --count` and by `run_log_count`; names match in C.UTF-8 and C | `counts.out`, `names.out` |
| shellcheck, hermeticity-lint | rc 0 each | `lint.out`, `hlint.out` |
| d4f0ae69 correction | At d4f0ae69: run-tests=40, gating=7, both=47 | `hist-counts.out` |

**The fast suite run.** `timeout 1500 bash scripts/run-tests.sh --fast --jobs 8` in the copy printed `1..2435`, 2434 ok, 1 not ok, rc=1, from 22:34:58Z to 22:39:12Z (`fast.out`, `fast.time`). The one failure is an artifact of this probe, not of the branch. `convention-migrations.bats` "merge check: the registry is append-only…" needs `refs/heads/main`, but the copy is a fresh `git init` whose only branch is the default `master`: "fatal: Not a valid object name refs/heads/main". The branch touches no file that suite checks. So the 2435 plan line is confirmed by execution, and "0 not ok" holds for every test this environment can run.

**Evidence:** logs/run-tests.tap, logs/eval-helpers-gating.tap, logs/health-check.tap, logs/counts.out, logs/names.out, logs/lint.out, logs/hlint.out, logs/hist-counts.out, logs/fast.out, logs/fast.time

---

## Claim 22: fe6e2ec7 body: "719 changed code lines" and "The existing test now checks all three. With the "unresolved" branch removed from run_log_verdict, it fails." (with the test "--failed, --resume and the report all refuse a resumed log whose earlier results are gone")

**Location:** commit fe6e2ec7 body; `test/scripts/run-tests.bats:717-739`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the line count (additions plus deletions in `main...HEAD` outside `docs/`), the test's three checks and the mutation; does not establish that the test catches the partial-and-unresolved case of Claim 14 (it does not build one).

**Line count.** `git diff --numstat main...HEAD -- . ':!docs'` sums to 673 + 46 = 719, and the code is unchanged between fe6e2ec7 and HEAD.

**The test's three checks.** Lines 728-738 check `--failed` ("holds 3 test(s)…", no `1..2`), `--resume` (exit 1, "holds 3 test(s)") and the report ("(ended)", "Next: run the full selection again. 3 test(s)", and neither "Every test passed" nor "--failed re-runs").

**The mutation.** With `elif grep -q $'^status-filtered missed\t' … echo unresolved` deleted, the test fails at line 730: `--failed` re-ran `h1` and `h3` instead of refusing (`mutation.tap`). Unmutated, it passes (ok 39).

**Evidence:** `test/scripts/run-tests.bats:717-739`, logs/mutation.tap, logs/mutation.time, logs/run-tests.tap

---

## Claims Requiring Attention

### Incorrect
- **Claim 20b** (`guides/test-hermeticity.md:144`): GNU grep on a terminal shows matching lines as they arrive. Only `tail` (or grep piped onward) shows nothing until the run ends. Drop "or `grep`", or say the risk is losing piped output when the machine resets.

### Mostly Accurate
- **Claim 3** (`scripts/lib/run-log.sh:30-32`, `test/scripts/run-tests.bats:741`): only a `--filter-status` run that skips no test, carries nothing over and ends no test leaves an empty log. A plain run that ends no test leaves none.
- **Claim 7** (`scripts/lib/run-log.sh:67-70`): `partial` is "result count ≠ expected (or no count)", and it is tested before `unresolved`.
- **Claim 11** (`scripts/run-tests.sh:43-45`): `--resume` refuses only unresolved logs, not every log `--failed` refuses (it runs partial ones). "None of its files is left" is a further exit-1 path.
- **Claim 14** (`scripts/run-tests.sh:92-93`; fe6e2ec7 body): a log that is both short and unresolved is resumed first and refused only afterwards. The report points to `--resume` for it, so a user can finish a long resume that must then be replaced by a full run. This is new since the fix round, in the sense that the shared verdict's order sets it.

### Unverifiable
- **Claim 20a** (`guides/test-hermeticity.md:144`): "a full confined run takes hours" needs a confined host run.

## Goal-Alignment Note
- Success criterion (restated verbatim): A markdown report saved to /workspace/.worktrees/wt-test-run-resume/docs/reviews/code-fact-check-report-r3.md, structured per the code-fact-check skill, with `Commit: 4ad9bf7c` as its first line.
- Answered: yes. All six claim groups the brief named were checked, most by execution: the verdict on four log states plus a fifth (partial and unresolved), every last-run reader, the condensed comments, the encoder example and the empty-log wording, the guide paragraph, fe6e2ec7's figures and the mutation, and the changed tests.
- Out of scope: the hallucination-pattern log was not updated, because the brief allows no edit but this report. Claim 20b is a tool-behaviour error, not a fabricated symbol, so it would not qualify anyway.
- Escalate: Claim 14. A log that is both short and unresolved gets "Next: --resume" from the report, and `--resume` runs it before anything refuses. The orchestrator may want a critic to judge whether `run_log_verdict` should test `unresolved` first. The fix rounds have not covered this case.
- Decisions I made: The renamed test name and the run-log.sh comment, which share the empty-log wording, are verdicted together as Claim 3. The guide sentence is split into tail (20a) and grep (20b) because the two parts earn different verdicts.
