Commit: 4ad9bf7c

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-test-run-resume (branch feat/test-run-resume)
**Scope:** `git diff main...HEAD` (docs/reviews excluded) at 4ad9bf7c, plus commit fe6e2ec7's body. Confirming pass, Stage 1 replicate r2.
**Checked:** 2026-12-08
**Total claims checked:** 32
**Summary:** 24 verified, 7 mostly accurate, 0 stale, 1 incorrect, 0 unverifiable

Probe logs are under `/home/node/.claude/jobs/34c110b8/tmp/cfc4-r2/logs/` (called `LOGS/` below). Every probe ran in a `git archive` copy (`cfc4-r2/wt.HePx`, HEAD 4ad9bf7c; `cfc4-r2/d6.*`, d6fb1187) or with read-only `bats -f` on two files in the worktree. Nothing touched `/workspace/.bats`. No probe process is left running: `ps` shows no `cfc4-r2` or `bats-run-` process. The behavioural probe source is in `LOGS/probe-cfc4.bats.txt`. It reuses the helpers from `test/scripts/run-tests.bats:1-120,515-557` and adds scenarios A to F.

Hallucination-pattern log: read. The nearest prior pattern is "the fast suite (2481 ok, --jobs 8) claimed in commit f4f3fe78, but the fast suite holds 2435", a miscounted gate figure. This commit's figures were recounted (Claim 27) and the pattern does not recur.

---

## Claim 1a: "A full confined run takes hours, and a pipe into `tail` … shows nothing until it ends, so send its output to a file. `scripts/test-run-report.sh` reports the results so far … and `scripts/run-tests.sh --resume` … runs only the tests a stopped run left without a result. Stop a stuck run by its process group, never with Ctrl-C, which makes bats delete the log; while the run goes, `scripts/test-run-report.sh` says how."

**Location:** `guides/test-hermeticity.md:144`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers tail's buffering, the report and --resume behaviour, bats' Ctrl-C log deletion, and that the report's in-progress output gives the stop instructions. Does not establish the "takes hours" duration (host timing) or the grep half of the sentence (Claim 1b).
**Legibility-target:** for-orchestrator-synthesis

bats deletes the log on Ctrl-C: `if [[ -d "$BATS_RUN_LOGS_DIRECTORY" && -n "${BATS_INTERRUPTED:-}" ]]; then … rm "$BATS_RUNLOG_FILE"` (`/usr/libexec/bats-core/bats-exec-suite:355-358`). Probe A (a run killed partway) printed `Recorded 3 of 5 tests … Next: scripts/run-tests.sh --resume`, and the `--resume` that followed ran `1..2` (`ok 1 h2`, `not ok 2 h3`) only. The in-progress branch prints `To stop the run, TERM its process group …` (`scripts/test-run-report.sh:139-140`). The `tail -10` part is standard behaviour: tail prints only at EOF (paraphrased — no quote available because this is coreutils behaviour, not repo code).

Command: `PROBE_OUT=LOGS/probe.out timeout 600 bats test/scripts/probe-cfc4.bats`, cwd `cfc4-r2/wt.HePx`, exit 0, 2026-12-08T22:39:39Z.

**Evidence:** `guides/test-hermeticity.md:144`, `/usr/libexec/bats-core/bats-exec-suite:355-358`, `scripts/test-run-report.sh:139-140`, `LOGS/probe.out` (section A), `LOGS/probe-tap.out`

---

## Claim 1b: "a pipe into … `grep` shows nothing until it ends"

**Location:** `guides/test-hermeticity.md:144`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a bats run piped into grep, with grep writing to a terminal. Does not establish the case where grep's own output goes to another pipe or a file (stdio then block-buffers it), or the advice to send output to a file, which stays sound.
**Legibility-target:** for-author

bats writes each TAP line as its test ends, and grep writing to a terminal prints each match as it arrives. A two-test bats file whose second test sleeps 3 s was piped into `grep ok` under a pty. `ok 1 one` appeared at t=…639.728 and `ok 2 two` at t=…642.744, about 3 s apart, before the run ended. The earlier `| tail -10` pipeline did show nothing until the end. A `| grep 'not ok'` pipeline shows failures live. Suggested precise text: "a pipe into `tail` shows nothing until it ends, and anything piped is lost with the terminal".

Command: `timeout 30 script -qfc "bash -c 'bats $D/t.bats 2>&1 | grep ok'" /dev/null`, cwd `cfc4-r2/pipe.*`, exit 0, 2026-12-08T22:40:3xZ. A control with a plain `(echo; sleep 3; echo) | grep` gave the same timing (`LOGS/grep-pipe.out`).

**Evidence:** `guides/test-hermeticity.md:144`, `LOGS/bats-grep-pipe.out`, `LOGS/grep-pipe.out`

---

## Claim 2: "A log line is "<state> <absolute file>\t<encoded test name>", <state> being passed, failed, or "status-filtered <filter>": a test a --filter-status run (--failed, --resume) skipped for its result in the log before, or carried over from that log's own status-filtered lines for the same filter."

**Location:** `scripts/lib/run-log.sh:5-8`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the line format and both sources of status-filtered lines in bats 1.8.2. Does not establish other bats versions.
**Legibility-target:** for-orchestrator-synthesis

bats writes `printf "%s %s\t%s\n" "$state" "$BATS_TEST_FILENAME" "$BATS_TEST_NAME"` (`bats-exec-test:186`). For a skipped test it writes `printf "status-filtered %s %s\n" "$filter_status" "$line"` (`bats-exec-suite:267`). It carries over `last_filtered_tests` with the same printf (`bats-exec-suite:272-275`), after collecting them from `"status-filtered $filter_status"*` lines of the previous log (`:247-248`). The logs dumped in probes B and E show exactly these forms (`status-filtered missed …\ttest_alpha_steady`, `passed …\ttest_h2`).

**Evidence:** `/usr/libexec/bats-core/bats-exec-test:186`, `/usr/libexec/bats-core/bats-exec-suite:244-275`, `LOGS/probe.out` (B, E "LOG FILES")

---

## Claim 3: "bats takes the first name of `ls -1r` in <dir>, whatever its suffix; listing only *.log is the same pick while the runner keeps <dir> to logs (the fold's temp file is elsewhere). `sed -n 1p` reads all input, so sort cannot SIGPIPE."

**Location:** `scripts/lib/run-log.sh:10-13`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers bats' pick and the location of the fold's temp file. Does not establish that nothing else (a user, another tool) writes non-.log files into the run-log directory.
**Legibility-target:** for-orchestrator-synthesis

bats: `read … BATS_PREVIOUS_RUNLOG_FILE < <(ls -1r "$BATS_RUN_LOGS_DIRECTORY")` (`bats-exec-suite:227`). The fold's temp file: `fold_tmp="$(mktemp "$REPO_ROOT/.bats/fold.XXXXXX")"` (`scripts/run-tests.sh:313`), which is in `.bats/`, not `.bats/.bats/run-logs/`. The pipeline ends in `sed -n 1p` (`scripts/lib/run-log.sh:16`), which reads to EOF.

**Evidence:** `scripts/lib/run-log.sh:14-17`, `scripts/run-tests.sh:313`, `/usr/libexec/bats-core/bats-exec-suite:227`

---

## Claim 4: "run_log_folded <log> <prev>: <log> with each status-filtered line whose test has a result in <prev> … replaced by that result, once per test; other lines as they are. No <prev> file: <log>."

**Location:** `scripts/lib/run-log.sh:19-23`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the awk at `:33-43` and the no-prev branch at `:26-29`. Does not establish behaviour on log lines bats never writes.
**Legibility-target:** for-orchestrator-synthesis

```awk
# scripts/lib/run-log.sh:38-42
/^status-filtered [a-z]+ / {
  t = $0; sub(/^status-filtered [a-z]+ /, "", t)
  if (t in r) { if (!(t in shown)) print r[t]; shown[t] = 1; next }
}
{ print }
```

(excerpt ends :42; enclosing `run_log_folded` continues to :44 — read). `r` holds only the passed/failed lines of `<prev>` (`:34-37`). Probe A's resume and the gate test "--resume of a killed resume …" (which passed) both depend on the fold.

**Evidence:** `scripts/lib/run-log.sh:24-44`, `LOGS/run-tests.out` (1..40, 0 not ok), `LOGS/probe.out` (A)

---

## Claim 5: "bats leaves an empty log when a run ends no test and carries nothing over"

**Location:** `scripts/lib/run-log.sh:30-32`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers when bats 1.8.2 creates an empty run log. Does not establish anything about the FILENAME fix itself, which the gate test exercises and which is correct.
**Legibility-target:** for-author

Only a `--filter-status` run creates its log before any test ends, through the carry-over loop's `done >>"$BATS_RUNLOG_FILE"` (`bats-exec-suite:274`). Even with nothing to carry over, that redirect creates the file. The log is empty only if that run also skipped nothing, because each skipped test writes a status-filtered line at `:267`. A plain run that ends no test leaves no log at all.

Probe F: a `--failed` run that skipped nothing, killed in its first test, left `…22:39:43 UTC.log size=0`. A plain run killed in its first test left no new file. More precise: "a --filter-status run that skipped nothing and was killed before any test ended leaves an empty log". The test's own comment at `test/scripts/run-tests.bats:745-746` already says that.

Command: as in Claim 1a (probe F), exit 0, 2026-12-08T22:39:39Z.

**Evidence:** `scripts/lib/run-log.sh:30-32`, `/usr/libexec/bats-core/bats-exec-suite:262-275`, `LOGS/probe.out` (F)

---

## Claim 6: "run_log_results <log> <prev> <last-run>: one line per test of the files <last-run> lists, "<state>\t<file>\t<encoded name>", from <log> folded over <prev>; the last line wins for a test written twice. … The runner and the report both read a run's results through it. <state> is passed, failed, or "status-filtered <filter>" for a line the fold could not resolve."

**Location:** `scripts/lib/run-log.sh:46-51`
**Type:** Behavioral / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the output shape, the last-wins rule, the filter by last-run files and both callers. Does not establish that the count equals `bats --count` after a suite is edited between run and read (owner Won't-Fix, architecture F3).
**Legibility-target:** for-orchestrator-synthesis

`($2 in want) { r[$2 "\t" $3] = $1 }` overwrites earlier states, and `END { for (k in r) print r[k] "\t" k }` prints one line per key (`scripts/lib/run-log.sh:57-58`). The callers are `scripts/run-tests.sh:321` and `scripts/test-run-report.sh:65`, the only ones (paraphrased — no quote available because this is the result of an `rg run_log_results` sweep). The unresolved states appear in probes B (`3 skipped by --failed/--resume with no earlier result`) and E (`status-filtered failed` left after its first log was removed).

**Evidence:** `scripts/lib/run-log.sh:52-60`, `scripts/run-tests.sh:321`, `scripts/test-run-report.sh:65`, `LOGS/probe.out` (B, E)

---

## Claim 7: ".bats/last-run, written before each recorded run: "expected=<bats --count>", "prev-log=<newest log then>", then one selected file per line." (with fe6e2ec7's "run_log_field and run_log_files read .bats/last-run for the runner, the report and run_log_results")

**Location:** `scripts/lib/run-log.sh:62-65`
**Type:** Behavioral / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the writer's format and every production reader of last-run. Does not establish the test suite's own direct `sed -n 1p/3p` checks (`test/scripts/run-tests.bats:222-223,399,585`), which read the file as a fixture, not as production code.
**Legibility-target:** for-orchestrator-synthesis

Writer: `echo "expected=$expected"`, `echo "prev-log=$(newest_log)"`, `printf '%s\n' "${files[@]}"` into `"$LAST_RUN"`, inside `if [[ "$recording" == true ]]`, just before `exec bats` (`scripts/run-tests.sh:534-546`). `rg 'last-run|LAST_RUN|last_run'` outside docs/ found these production reads only: `run_log_field` (`scripts/run-tests.sh:300-301`, `scripts/test-run-report.sh:43-44`), `run_log_files` (`scripts/run-tests.sh:335,355`, `scripts/test-run-report.sh:46`, `scripts/lib/run-log.sh:58`), and the existence tests `-f "$LAST_RUN"` (`scripts/run-tests.sh:296`, `scripts/test-run-report.sh:38`). No raw `sed` on last-run is left in production code. The probe B dump shows the format (`expected=5`, `prev-log=2000-01-01 00:00:01 UTC.log`, two file lines).

**Evidence:** `scripts/run-tests.sh:534-541`, `scripts/lib/run-log.sh:64-65`, `LOGS/probe.out` (B "== last-run")

---

## Claim 8a: "partial: fewer results than tests (or no count)"

**Location:** `scripts/lib/run-log.sh:68`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the comparison in `run_log_verdict`. Does not establish whether a log can in practice hold more results than `expected` (none was constructed here).
**Legibility-target:** for-author

```bash
# scripts/lib/run-log.sh:74
if [[ ! "$2" =~ ^[0-9]+$ || "$n" -ne "$2" ]]; then echo partial
```

The test is "not equal", so more results than tests also yields `partial`. Precise text: "a result count other than the test count (or no count)".

**Evidence:** `scripts/lib/run-log.sh:71-77`

---

## Claim 8b: "run_log_verdict <results> <expected>: the one rule runner and report apply. … unresolved: a test a --resume skipped has no earlier result (its log is gone) and may hide a failure; only a full run helps. complete: otherwise."

**Location:** `scripts/lib/run-log.sh:67,69-70`
**Type:** Behavioral / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the unresolved and complete branches, both runner modes and the report on partial, unresolved, complete-with-failures and all-passed logs. Does not establish behaviour for an unresolved `status-filtered failed` line, which the rule deliberately leaves `complete` (probe E: those tests passed earlier, and --failed still works).
**Legibility-target:** for-orchestrator-synthesis

`elif grep -q $'^status-filtered missed\t' <<< "$1"; then echo unresolved` (`scripts/lib/run-log.sh:75`). The callers are `verdict="$(run_log_verdict "$results" "$expected")"` (`scripts/run-tests.sh:322`) and `next="$(run_log_verdict "$results" "$expected")"` (`scripts/test-run-report.sh:75`).

Probe outputs for the four requested states:
- **Partial (A).** The report says `(stopped before its end)` and gives Next `--resume`. --failed exits 1 with `Run --resume to finish…`. --resume runs 1..2.
- **Unresolved (B, earlier log removed).** The report says `(ended)` and `Next: run the full selection again. 3 test(s)…`. --failed and --resume both exit 1 with `holds 3 test(s) a --resume skipped…`.
- **Complete with failures (C).** The report gives `Next: scripts/run-tests.sh --failed re-runs the 1 failed tests.` --resume exits 0 with `nothing to resume`. --failed re-runs 1..1.
- **Passed in full (D).** The report says `Every test passed.` --resume exits 0 with `nothing to resume`. --failed exits 0 with `nothing to re-run`.

**Evidence:** `scripts/lib/run-log.sh:71-77`, `scripts/run-tests.sh:320-362`, `scripts/test-run-report.sh:74-80,138-149`, `LOGS/probe.out` (A–E)

---

## Claim 9: "The two test lines bats 1.8.2's preprocessor recognises, copied from bats-preprocess … (BATS_TEST_PATTERN_COMMENT, unanchored as there)."

**Location:** `scripts/lib/run-log.sh:79-83`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the regexes match bats-preprocess's character for character. Does not establish other bats versions.
**Legibility-target:** for-orchestrator-synthesis

`BATS_TEST_PATTERN="^[[:blank:]]*@test[[:blank:]]+(.*[^[:blank:]])[[:blank:]]+\{(.*)\$"` and `BATS_TEST_PATTERN_COMMENT="[[:blank:]]*([^[:blank:]()]+)…@test[[:blank:]]*\$"` (`/usr/libexec/bats-core/bats-preprocess:34-35`) match `RUN_LOG_TEST_RE` and `RUN_LOG_TEST_RE_COMMENT` (`scripts/lib/run-log.sh:82-83`) once shell quoting is removed. Neither COMMENT pattern starts with `^`.

**Evidence:** `scripts/lib/run-log.sh:82-83`, `/usr/libexec/bats-core/bats-preprocess:34-35`

---

## Claim 10: "a copy of bats_encode_test_name in bats-preprocess. Encoding a known name and matching it is exact; decoding a log name is not: "!90" and "←" both encode as "-2190"."

**Location:** `scripts/lib/run-log.sh:88-91`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the copy and the example under C.UTF-8 and C. Does not establish behaviour under other UTF-8 locales beyond the shared mechanism (`printf '%02x' "'c"` prints the code point in a UTF-8 locale).
**Legibility-target:** for-author

The copy is faithful (`bats-preprocess:4-32` against `scripts/lib/run-log.sh:92-113`), and both encoders produce `test_-2190 test_-2190` under C.UTF-8. Under `LC_ALL=C`, `run_log_encode "←"` gives `test_-e2-86-90`, because each byte is encoded separately. The runner leaves an installed C locale alone, so the collision holds only in a UTF-8 locale. Precise text: "… both encode as "-2190" in a UTF-8 locale". The ambiguity point stands.

Command: `LC_ALL=$loc bash -c 'source scripts/lib/run-log.sh; run_log_encode "!90" a; run_log_encode "←" b; echo …'` for C.UTF-8 and C, plus bats' own `bats_encode_test_name`. cwd `cfc4-r2/wt.HePx`, exit 0, 2026-12-08T22:3xZ. The output is shown in this session's transcript and was not saved to a file. Rerun the command to reproduce.

**Evidence:** `scripts/lib/run-log.sh:88-113`, `/usr/libexec/bats-core/bats-preprocess:4-32`

---

## Claim 11: "run_log_names <file> [--count]: print "<encoded name>\t<name>" for each test of a .bats file, found and named as bats' preprocessor does …" (with fe6e2ec7's "Names and counts match bats-preprocess for all 2851 tests (C.UTF-8 and C), 0 differences.")

**Location:** `scripts/lib/run-log.sh:115-118`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every .bats file in the repo at 4ad9bf7c: encoded names, display names and counts against bats-preprocess. Does not establish files with test lines that are not valid UTF-8, of which the repo has none.
**Legibility-target:** for-orchestrator-synthesis

For each of 138 files, `LOGS/cmp.sh.txt` compares `run_log_names` (both columns) and `run_log_count` with `bats-preprocess`'s `bats_test_function` names and `bats_test_begin "<name>"` strings. Result: `LC_ALL=C.UTF-8 total=2851 files_differing=0` and `LC_ALL=C total=2851 files_differing=0`. `bats --count` over all 138 files also gives 2851.

Command: `LC_ALL=$loc timeout 600 bash cmp.sh`, cwd `cfc4-r2/wt.HePx`, exit 0 for each, 2026-12-08T22:3xZ.

**Evidence:** `scripts/lib/run-log.sh:115-133`, `LOGS/cmp-C.UTF-8.out`, `LOGS/cmp-C.out`, `LOGS/cmp.sh.txt`

---

## Claim 12a: "--resume Finish the last recorded run after it was stopped partway …: run only the tests of its files its log holds no result for (bats --filter-status missed). Like --failed it takes no category flag or FILE, and combines with --jobs, not with --failed (exit 2). … exit 0 when nothing is left. A file since removed is left out with a warning. A Ctrl-C'd run cannot be resumed: bats deletes its log. scripts/test-run-report.sh shows a run's results so far and how to stop a stuck test or run."

**Location:** `scripts/run-tests.sh:39-48`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the help text apart from its exit-1 list (Claim 12b). The report gives the stop instructions only while a run holds the lock. `--resume --jobs N` was not run here: no exclusion exists in the argument checks at `:192-205`.
**Legibility-target:** for-orchestrator-synthesis

`[[ "$resume" == true ]] && bats_args+=(--filter-status missed)` (`scripts/run-tests.sh:510`). The usage-error test, the removed-file test and the nothing-to-resume test pass in the gate run (1..40, 0 not ok). Probes C and D show `exit 0` with `nothing to resume`. For Ctrl-C, see the bats source in Claim 1a.

**Evidence:** `scripts/run-tests.sh:192-205,337-362,510`, `LOGS/run-tests.out`, `LOGS/probe.out` (C, D)

---

## Claim 12b: "Exit 1: no run recorded, no log of its own, a last-run file outside test/, or a log --failed refuses (see "Resumed logs")"

**Location:** `scripts/run-tests.sh:43-45`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers --resume's exit-1 paths in the runner. Does not establish wording preferences.
**Legibility-target:** for-author

--failed refuses two kinds of log: partial (`if [[ "$verdict" == partial ]]` at `:331`) and unresolved. --resume refuses only the unresolved kind (`:326-329`), and a partial log is exactly what it runs (probe A). Read literally, "a log --failed refuses" would include partial logs. The list also omits other exit-1 paths: `none of the last run's files exists any more` (`:356-359`), a held lock, an unwritable `.bats/`, and bats' own exit 1 when a resumed test fails (probe A exit 1). Precise text: "… or a log with unresolved skipped tests (see "Resumed logs")".

**Evidence:** `scripts/run-tests.sh:278-288,320-362`, `LOGS/probe.out` (A, B)

---

## Claim 13: "Resumed logs: … Before --failed or --resume reads the newest log, the runner folds it: each such line becomes the test's result from the log that run filtered from (prev-log in .bats/last-run), itself folded before, so one level suffices while every log of the chain is there (logs are never pruned). … An unresolved "status-filtered missed" line may hide a failure, so --failed and --resume refuse such a log (run_log_verdict)."

**Location:** `scripts/run-tests.sh:85-93`
**Type:** Behavioral / Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the fold, the one-level chain over two resumes, the absence of log pruning and the refusal in both modes. Does not establish chains whose intermediate log a user edited by hand.
**Legibility-target:** for-orchestrator-synthesis

The fold rewrites the newest log in place (`mv -f -- "$fold_tmp" "$RUN_LOG_DIR/$last_log"`, `:317`) before a filtered run starts. A later run's previous log is therefore always already folded. The gate test "--resume of a killed resume finishes the run with every earlier result kept" passes. Removing logs: the runner's only `rm` is `rm -f -- "$fold_tmp"` in a trap (`:314`) (paraphrased — no quote available because this is a whole-file `rm` grep). Refusal: probe B (both modes exit 1 with "holds 3 test(s)").

On "may hide a failure": with the unresolved branch removed (Claim 26), --failed re-ran only `hang.bats` and missed `alpha flaky`'s failure.

**Evidence:** `scripts/run-tests.sh:306-329`, `LOGS/run-tests.out`, `LOGS/probe.out` (B), `LOGS/mutation.out`

---

## Claim 14: "test_file_path <arg>: print <arg> (absolute, or relative to the repo root) fully resolved, so no symlink leads out of test/, or say why it is not a test file and return 1. Used for FILE and for --resume's last-run files."

**Location:** `scripts/run-tests.sh:224-227`
**Type:** Behavioral / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the function body and its two callers. Does not establish TOCTOU behaviour between the check and bats opening the file (out of scope under S1).
**Legibility-target:** for-orchestrator-synthesis

`path="$(realpath -e -- "$path")"` then `if [[ "$path" != "$(realpath -e -- "$TEST_DIR")"/* ]]; then echo "ERROR: not under test/: $arg" >&2; return 1` (`:240-244`). The callers are `path="$(test_file_path "$arg")" || exit 1` (FILE loop) and `path="$(test_file_path "$file")" || {` (--resume loop, `:350`). The gate test "--resume refuses a .bats/last-run that names a file outside test/" passes.

**Evidence:** `scripts/run-tests.sh:228-246,252,350-353`, `LOGS/run-tests.out`

---

## Claim 15: "Fold only when there is a status-filtered line and a log it came from. The temp file sits outside the log directory … The temp file is removed if the fold fails, and the folded log keeps the log's own mode (mktemp creates 0600)."

**Location:** `scripts/run-tests.sh:306-310`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the guard, the temp file's location, the EXIT trap under `set -e`, and `chmod --reference`. Does not establish behaviour when `chmod` or `mv` fails on an unusual filesystem (the trap removes the temp file and the log is left unfolded).
**Legibility-target:** for-orchestrator-synthesis

```bash
# scripts/run-tests.sh:311-319
if [[ -n "$prev_log" && -f "$RUN_LOG_DIR/$prev_log" ]] &&
   grep -q '^status-filtered ' "$RUN_LOG_DIR/$last_log"; then
  fold_tmp="$(mktemp "$REPO_ROOT/.bats/fold.XXXXXX")"
  trap 'rm -f -- "$fold_tmp"' EXIT
  run_log_folded … > "$fold_tmp"
  chmod --reference="$RUN_LOG_DIR/$last_log" -- "$fold_tmp"
  mv -f -- "$fold_tmp" "$RUN_LOG_DIR/$last_log"
  trap - EXIT
fi
```

`set -euo pipefail` is at `:139`, so a failing step exits and fires the trap.

**Evidence:** `scripts/run-tests.sh:139,306-319`

---

## Claim 16: "The same results and verdict the report reads (lib/run-log.sh)." / "The log as one record, as the runner's --failed and --resume checks read it." / "The runner's --failed and --resume apply the same verdict."

**Location:** `scripts/run-tests.sh:320`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that both scripts call `run_log_results` and `run_log_verdict` with the same arguments, and that their outputs agree in probes A to E (`scripts/test-run-report.sh:64,74` are the matching comments). Does not establish agreement while a concurrent run rewrites the log (the report runs without the lock: owner Won't-Fix, F3/F4).
**Legibility-target:** for-orchestrator-synthesis

Runner: `results="$(run_log_results "$RUN_LOG_DIR/$last_log" "$RUN_LOG_DIR/$prev_log" "$LAST_RUN")"` (`:321`). Report: the identical call at `scripts/test-run-report.sh:65`. The runner folds on disk first, and the report folds the same pair in memory. In every probe state the report's Next line matched the runner's action (Claim 8b).

**Evidence:** `scripts/run-tests.sh:320-322`, `scripts/test-run-report.sh:64-65,74-75`, `LOGS/probe.out`

---

## Claim 17: "--failed: … Its log holds a line for every test of every file it covered (checked above): passed, failed, or status-filtered (skipped by an earlier --failed because it had passed). So "has a failed line" is exactly bats' "did not pass"." / "run_log_results lines are "<state>\t<absolute file>\t<test id>"."

**Location:** `scripts/run-tests.sh:466-473`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the --failed file pick on folded results. Unresolved `status-filtered missed` never reaches this point because the runner refuses it at `:326`. Does not establish the teardown_file limit (owner-acknowledged).
**Legibility-target:** for-orchestrator-synthesis

`failed_files="$(awk -F'\t' '$1 == "failed" { print $2 }' <<< "$results" | sort -u)"` (`:474`). In probe E, the only status-filtered line left after the fold was `status-filtered failed …\ttest_alpha_steady`, a test that passed in the run before. --failed then re-ran just `alpha flaky` (1..1).

**Evidence:** `scripts/run-tests.sh:466-487`, `LOGS/probe.out` (E)

---

## Claim 18: "It reads .bats/last-run and the newest run log and writes nothing; it tries the run lock for an instant to tell a run in progress, so a run started in that instant can exit 1 with "another run-tests.sh run is in progress"."

**Location:** `scripts/test-run-report.sh:12-14`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers what the report reads and writes and the lock probe. Does not establish the rest of the header's description (prints, per-file totals), which probes A–D match.
**Legibility-target:** for-author

The report also reads the previous log: `run_log_results "$RUN_LOG_DIR/$last_log" "$RUN_LOG_DIR/$prev_log" …` (`:65`) folds over it. It also reads the selected .bats files (`run_log_count`, `run_log_names`, `:101,131`), as the next header sentence says. "Writes nothing" holds: the only lock access is `flock -n "$RUN_LOCK" true`, and only when the file already exists (`:50-51`). The runner's message is exactly `"another run-tests.sh run is in progress in this checkout"` (`scripts/run-tests.sh:280`). Precise text: "It reads .bats/last-run, the newest run log and the log it filtered from, …".

**Evidence:** `scripts/test-run-report.sh:43-65,101,131`, `scripts/run-tests.sh:277-282`

---

## Claim 19: "Exit status: 0 when a report or a one-line state was printed, 1 when .bats/last-run is missing, 2 for a bad argument."

**Location:** `scripts/test-run-report.sh:19-20`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the four paths probed: --help, a bad argument, no last-run, and a one-line state. Does not establish exits from unexpected command failures under `set -e`.
**Legibility-target:** for-orchestrator-synthesis

The probe printed: `--help` rc=0 (prints the header), `bogus` rc=2 (`Usage: …`), no last-run rc=1 (`No recorded run in this checkout …`), last-run with no log rc=0 (one-line state). Full reports exited 0 in probes A–E.

Commands: `bash scripts/test-run-report.sh [--help|bogus|]`, cwd `cfc4-r2/rep.gHCe`, 2026-12-08T22:41:50Z.

**Evidence:** `scripts/test-run-report.sh:29-41,55-62`, `LOGS/report-cli.out`

---

## Claim 20: "The last run left no log of its own: it was stopped before any test ended, or a Ctrl-C deleted it. Run the tests again."

**Location:** `scripts/test-run-report.sh:59`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the causes for `last_log` being empty or equal to `prev_log`. Does not establish the same-second case by execution: it rests on reading bats' naming code.
**Legibility-target:** for-author

bats names a plain run's log by the second, `BATS_RUNLOG_FILE="$BATS_RUN_LOGS_DIRECTORY/${BATS_RUNLOG_DATE}.log"` (`bats-exec-suite:198-199`), and writes with `>>`. A plain run that starts in the same UTC second as the one before therefore appends its results to that log, and `last_log == prev_log` again. The runner's matching message names this cause (`started in the same second as the run before it`, `scripts/run-tests.sh:304`). The report's message omits it, and in that case it wrongly says no test ended. The two listed causes hold (probe F: `report-after-plain-kill` printed this line after a plain run was killed in its first test).

**Evidence:** `scripts/test-run-report.sh:55-62`, `/usr/libexec/bats-core/bats-exec-suite:196-199`, `scripts/run-tests.sh:302-305`, `LOGS/probe.out` (F)

---

## Claim 21: "Next: wait for the run. To end a stuck test, kill that test's own process (the leaf under bats-exec-test in ps -ef --forest); bats ends the test and goes on, recording it as the test returns (usually failed). To stop the run, TERM its process group …; a TERM to the bats process alone leaves the run and its lock alive. Not Ctrl-C, which makes bats delete this log. Then scripts/run-tests.sh --resume, under the same wrapper as the run."

**Location:** `scripts/test-run-report.sh:140`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers leaf kill, group TERM, a TERM to bats alone, and Ctrl-C (bats source). Does not establish "usually failed" in general: it depends on the test body, and the probe fixture's test passed because it ends in a bare `wait`. Under the confinement wrapper on the host it was not run.
**Legibility-target:** for-orchestrator-synthesis

- **Probe G (leaf kill).** Killing the `sleep` leaf of h2 let the run go on: `ok 2 h2`, `not ok 3 h3`, and the log held all three results. The fixture's `sleep & …; wait` returns 0, so h2 was recorded as passed, which the "usually" hedge allows.
- **Probe H (TERM to bats alone).** After a TERM to the bats pid, `bats-exec-suite`, `bats-exec-file`, `bats-exec-test` and `sleep 20` were still alive in the process group, and the lock was still held (`bats alive=no lock held=yes sleep alive=yes`). A TERM to the group left 0 processes.

Commands: `timeout 300 bats test/scripts/probe2-cfc4.bats` (G and H), then a revised H, cwd `cfc4-r2/wt.HePx`. G exited 0 at 2026-12-08T22:40:59Z. The revised H exited 0 at 2026-12-08T22:41:16Z (the first H run failed only on its own cleanup step, because `timeout` had already exited). The probe files were removed after the run, and their logs remain.

**Evidence:** `scripts/test-run-report.sh:138-140`, `LOGS/probe2.out`, `LOGS/probe2-tap.out`, `LOGS/probe3.out`, `LOGS/probe3-tap.out`

---

## Claim 22: The Next lines for partial, unresolved, failures and all-passed: "Next: scripts/run-tests.sh --resume runs the tests without a result …", "Next: run the full selection again. N test(s) a --resume skipped have no earlier result (that log is gone), so --failed and --resume refuse this log.", "Next: scripts/run-tests.sh --failed re-runs the N failed tests.", "Every test passed."

**Location:** `scripts/test-run-report.sh:141-148`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each branch against what the runner then does, in probes A–D. Does not establish the advice when an unresolved `status-filtered failed` line exists. There (probe E) the report gives the --failed line, and --failed works.
**Legibility-target:** for-orchestrator-synthesis

- **A (partial).** The --resume line, and --resume then runs.
- **B (unresolved).** The full-run line, and both modes refuse.
- **C (failures).** The --failed line, and --failed re-runs 1..1.
- **D (all passed).** "Every test passed.", and --failed has `nothing to re-run`.

**Evidence:** `scripts/test-run-report.sh:141-149`, `LOGS/probe.out` (A–E)

---

## Claim 23: Test "--failed, --resume and the report all refuse a resumed log whose earlier results are gone"

**Location:** `test/scripts/run-tests.bats:717`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that the test asserts all three refusals and passes at HEAD. Does not establish that the test catches a regression in the report alone (the mutation removes the shared branch).
**Legibility-target:** for-orchestrator-synthesis

The body checks `runner --failed` (status 1, "holds 3 test(s)…", no `1..2`), `runner --resume` (status 1, "holds 3 test(s)"), and `report` (`(ended)`, `Next: run the full selection again. 3 test(s)`, and neither `Every test passed` nor `--failed re-runs`) (`:728-738`). The gate run passes it, and probe B reproduces the same outputs.

**Evidence:** `test/scripts/run-tests.bats:717-739`, `LOGS/run-tests.out`, `LOGS/probe.out` (B)

---

## Claim 24: Test title "a resume whose previous log is empty (a run that ended no test and carried nothing over) is counted in full"

**Location:** `test/scripts/run-tests.bats:741`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the parenthetical condition. Does not affect what the test checks, which is correct and passes.
**Legibility-target:** for-author

As in Claim 5, a run that "ended no test and carried nothing over" leaves an empty log only if it was a --filter-status run that skipped nothing. A plain run leaves no log at all (probe F). The comment inside the test states it precisely: `What a --failed run that skipped nothing and was killed before its first test ended leaves` (`:745-746`). The title is looser than that comment.

**Evidence:** `test/scripts/run-tests.bats:741-760`, `LOGS/probe.out` (F)

---

## Claim 25: "A complete-count log holding unresolved "status-filtered missed" lines … made the report say "Every test passed." or advise --failed, and --resume say "nothing to resume ... --failed re-runs its failures". In both cases --failed then refuses."

**Location:** commit fe6e2ec7 body (R4)
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the "advise --failed" branch and the --resume message at d6fb1187 in the unresolved scenario. Does not establish the "Every test passed." branch, which needs an unresolved log with no failures and was not constructed.
**Legibility-target:** for-orchestrator-synthesis

Probe B, run against a `git archive d6fb1187` copy: the report said `(ended)` and `Next: scripts/run-tests.sh --failed re-runs the 1 failed tests.`. --failed exited 1 with `holds 3 test(s) a --resume skipped…`. --resume exited 0 with `recorded all 5 tests; nothing to resume (… --failed re-runs its failures)`.

Command: `timeout 300 bats -f 'B unresolved' test/scripts/probe-cfc4.bats`, cwd `cfc4-r2/d6.*`, exit 0, 2026-12-08T22:42:24Z.

**Evidence:** `LOGS/probe-d6.out`, `LOGS/probe-d6-tap.out`

---

## Claim 26: "The existing test now checks all three. With the "unresolved" branch removed from run_log_verdict, it fails."

**Location:** commit fe6e2ec7 body (R4)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the mutation of `scripts/lib/run-log.sh:75`, applied in a temp copy and then restored, which `cmp` confirmed. Does not establish other mutations.
**Legibility-target:** for-orchestrator-synthesis

With the `elif … echo unresolved` line deleted, the test failed at `:730`. The --failed output was `1..2 / ok 1 h1 / not ok 2 h3`: it re-ran `hang.bats` only and lost `alpha flaky`.

Command: `timeout 300 bats -f 'all refuse a resumed log' test/scripts/run-tests.bats`, cwd `cfc4-r2/wt.HePx` (mutated), exit 1, 2026-12-08T22:39:55Z.

**Evidence:** `LOGS/mutation.out`

---

## Claim 27: "Gate, each suite run alone, its own plan line: run-tests.bats 1..40, eval-helpers-gating.bats 1..7, health-check.bats 1..40, fast suite 1..2435 (0 not ok in each); shellcheck and hermeticity-lint pass."

**Location:** commit fe6e2ec7 body
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every figure at 4ad9bf7c, whose code equals fe6e2ec7's (4ad9bf7c changes only the rubric). The fast suite ran in a `git archive` copy with no `.git`. Its 2 `not ok` there (convention-migrations "registry is append-only…", eval-helpers-freshness "reports … tracked, not gitignored") both need git, and both pass when run in the worktree. Does not establish a fast run inside a git checkout end to end.
**Legibility-target:** for-orchestrator-synthesis

- `test/scripts/run-tests.bats`: 1..40, 0 not ok, rc 0.
- `test/skills/eval-helpers-gating.bats`: 1..7, 0 not ok, rc 0.
- `test/scripts/health-check.bats`: 1..40, 0 not ok, rc 0.
- Fast suite (`scripts/run-tests.sh --fast --jobs 8`): 1..2435. Recomputing the gating in the worktree gives 123 files and 2435 tests.
- shellcheck on the three scripts: rc 0.
- `scripts/hermeticity-lint --root .`: rc 0.

Commands, all in cwd `cfc4-r2/wt.HePx`: `timeout 900 bats <suite>` at 2026-12-08T22:32:38Z; `timeout 1500 scripts/run-tests.sh --fast --jobs 8` at 22:42:47Z, rc 1 for the 2 copy-only failures above; lint at 22:4xZ. The two git-dependent tests, run with `bats -f` in the worktree at 22:45:25Z: rc 0 each, and `git status` was unchanged.

**Evidence:** `LOGS/run-tests.out`, `LOGS/eval-helpers-gating.out`, `LOGS/health-check.out`, `LOGS/fast.out`, `LOGS/git-tests.out`, `LOGS/lint.out`

---

## Claim 28: "Comments condensed to stay inside the owner's ~720-line waiver (Q-438): 719 changed code lines."

**Location:** commit fe6e2ec7 body
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the count by pr-prep step 1a's command at fe6e2ec7 and at HEAD. Does not establish any other counting method: without `guides/` the count is 717.
**Legibility-target:** for-orchestrator-synthesis

`git diff --numstat main...<rev> -- ':(top)' ':(top,exclude)docs/' ':(top,exclude)runs/' ':(top,exclude,glob)test/skills/*/output/**' | awk '{ n += $1 + $2 } END { print n+0 }'` printed `719` for fe6e2ec7 and for HEAD. The 719 is the scripts and tests (717) plus `guides/test-hermeticity.md` (+2). cwd: the worktree; exit 0; 2026-12-08T22:4xZ. The output is shown in this session's transcript and was not saved to a file. Rerun the command to reproduce.

**Evidence:** `workflows/pr-prep.md:86-91`

---

## Claim 29: "Correction to d4f0ae69's body: its "1..47" was the plan line of run-tests.bats and eval-helpers-gating.bats run together; run-tests.bats alone was 1..40."

**Location:** commit fe6e2ec7 body
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the test counts of both files at d4f0ae69. Does not establish how d4f0ae69's author actually ran them.
**Legibility-target:** for-orchestrator-synthesis

`bats --count` on `git show d4f0ae69:` copies: run-tests.bats 40, eval-helpers-gating.bats 7, both together 47. d4f0ae69's body does say "run-tests.bats re-run after it, 1..47", which is the error being corrected.

Command: `bats --count`, cwd `cfc4-r2/d4.*`, exit 0, 2026-12-08T22:4xZ. The output is shown in this session's transcript and was not saved to a file. Rerun the command to reproduce.

**Evidence:** commit d4f0ae69 body lines 29-30

---

## Claims Requiring Attention

### Incorrect
- **Claim 1b** (`guides/test-hermeticity.md:144`): a bats run piped into `grep` shows each matching line as its test ends, not nothing until the end. Drop "or `grep`", or say what is actually lost (everything, with the terminal).

### Mostly Accurate
- **Claim 5** (`scripts/lib/run-log.sh:30-32`): an empty log comes only from a --filter-status run that skipped nothing; a plain run that ends no test leaves no log.
- **Claim 8a** (`scripts/lib/run-log.sh:68`): `partial` is "result count ≠ test count", not "fewer".
- **Claim 10** (`scripts/lib/run-log.sh:90-91`): "!90" and "←" collide only in a UTF-8 locale; under C, "←" encodes as `-e2-86-90`.
- **Claim 12b** (`scripts/run-tests.sh:43-45`): --resume refuses only an unresolved log, not every log --failed refuses (partial logs are what it runs); other exit-1 paths are unlisted.
- **Claim 18** (`scripts/test-run-report.sh:12`): the report also reads the prev-log it folds over.
- **Claim 20** (`scripts/test-run-report.sh:59`): the one-line state omits the same-second case, where a plain run appended to the previous log; the runner's message names it.
- **Claim 24** (`test/scripts/run-tests.bats:741`): the title's condition is looser than the test's own comment (needs "a --failed run that skipped nothing").

Not appended to `docs/reviews/hallucination-patterns.md`: no claim is a fabricated symbol or API, and this pass was told to edit no other file.

## Goal-Alignment Note
- Success criterion (restated verbatim): A markdown report saved to /workspace/.worktrees/wt-test-run-resume/docs/reviews/code-fact-check-report-r2.md, structured per the code-fact-check skill, with `Commit: 4ad9bf7c` as its first line.
- Answered: yes. All six requested claim groups were checked, by execution where possible, including the four log states for runner and report.
- Out of scope: questions.md and questions-archive.md prose (docs/working, owner-facing records). Execution logs stay in the scratch dir, not `docs/reviews/execution-logs/`, because only this report may be edited.
- Escalate: Claim 1b (Incorrect guide sentence) and the seven Mostly-accurate wording items, all comment or text fixes with no behaviour change.
- Decisions I made: treated the guide's tail/grep sentence as two atoms, because the verdicts diverge; ran the fast suite in a git-less copy and re-ran its two git-dependent failures in the worktree; graded the C-locale encoder caveat as Mostly accurate, not Verified.
