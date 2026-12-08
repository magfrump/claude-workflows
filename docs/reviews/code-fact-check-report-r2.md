Commit: 824f2d66

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-test-run-resume (branch feat/test-run-resume)
**Scope:** `git diff main...HEAD` at 824f2d66, docs/reviews excluded: guides/test-hermeticity.md, docs/working/questions.md, scripts/lib/run-log.sh, scripts/run-tests.sh, scripts/test-run-report.sh, test/scripts/run-tests.bats, test/skills/eval-helpers-gating.bats, plus the body of commit 8d2abc86. Confirming pass, Stage 1 replicate r2.
**Checked:** 2026-12-08
**Total claims checked:** 40
**Summary:** 32 verified, 6 mostly accurate, 0 stale, 0 incorrect, 2 unverifiable

Hallucination-pattern log read (`docs/reviews/hallucination-patterns.md`). The relevant prior pattern is "a test tally in a commit message taken from a combined count" (f4f3fe78's "2481 ok", first seen 2026-12-08). Following its guard, every tally in 8d2abc86 was checked against the `1..N` plan line of a separate run of that suite (Claims 38 and 39). It does not recur.

**Execution provenance.** Every run was in a fresh clone of the branch at 824f2d66 or in per-probe `mktemp -d` trees under `/home/node/.claude/jobs/34c110b8/tmp/cfc5-r2/`. Nothing ran in `/workspace/.bats`. The probe scripts and their captured output are in that directory, named `<probe>.sh.txt` and `<probe>.out`. bats 1.8.2 (`/usr/bin/bats`). Times are UTC on 2026-12-08:

| Probe | Command (cwd) | Exit | Time | Output |
|---|---|---|---|---|
| gate | `bash gate.sh.txt <clone>`: `scripts/run-tests.sh <suite>` for run-tests.bats, eval-helpers-gating.bats and health-check.bats, then `scripts/run-tests.sh --fast --jobs 8` (clone.1d5XMI/repo) | 0 each | 23:04:04–23:11:38 | gate-summary.txt, gate-*.out |
| states | `timeout 300 bash states.sh.txt <clone>/repo <scratch>`: seven log states × report / `--failed` / `--resume` | 0 | 23:04:32–23:04:43 | states.out |
| verdict | `timeout 30 bash verdict.sh.txt <clone>/repo`: `run_log_verdict` edge values, with the old order for comparison | 0 | 23:05:12 | verdict.out |
| sff | `timeout 120 bash sff.sh.txt …`: an unresolved `status-filtered failed` line | 0 | 23:05:28 | sff.out |
| mutation | `timeout 300 bats -f "…" test/scripts/run-tests.bats` with the old verdict order (mut.Tv3brv/repo) | 1 | 23:05:38 | mutation.out |
| kill | `timeout 120 bash kill.sh.txt …`: kill a leaf, TERM bats alone, TERM the process group | 0 | 23:07:46 | kill.out |
| names | `timeout 300 bash names.sh.txt <clone>/repo {C.UTF-8,C}`: `run_log_names`/`run_log_count` against `bats-preprocess` | 0 | ~23:06 | names-C.UTF-8.out, names-C.out |
| misc | size count (pr-prep 1a pathspec), shellcheck, `scripts/hermeticity-lint --root .`, encoder, empty-loop redirect, count at main | 0 | 23:09:00 | misc.out, hlint.out |
| parse | `timeout 120 bash parse.sh.txt …`: a file that does not parse | 0 | 23:09:53 | parse.out |

Every probe process ended before this report was written; `ps` checked. The bats processes still running then were under `cfc5-r1/` and belong to another replicate.

---

## Claim 1: "If one test hangs, kill that test's own process, the leaf under `bats-exec-test` … bats ends that test and goes on, recording it as the test returns (usually failed) … To stop the whole run, TERM its process group … A TERM to the bats process alone leaves the run and its lock alive. Never Ctrl-C, which makes bats delete the log."

**Location:** `docs/working/questions.md:166`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers a leaf `sleep` killed under `bats-exec-test`, a TERM to the top bats pid, a TERM to the process group, and bats' SIGINT handling. It does not establish leaf-kill behaviour for a test that traps TERM, or anything under `confine-tests.sh` (no bwrap/unshare here).

The kill probe started the runner under `setsid` on a fixture with `@test "k1" { sleep 60; }`. It killed the `sleep` leaf. The log then held `failed test/k.bats	test_k1` and `passed test/k.bats	test_k2`, and the next test's `sleep` appeared ("run went on: yes"). A TERM to the bats pid alone left `bats-exec-suite`, `bats-exec-file`, `bats-exec-test` and the next `sleep` alive, and `flock -n .bats/lock` reported "lock HELD". `kill -TERM -- -<pgid>` ended every process and freed the lock. Ctrl-C deletes the log: `/usr/libexec/bats-core/bats-exec-suite:355-357`, `if [[ -d "$BATS_RUN_LOGS_DIRECTORY" && -n "${BATS_INTERRUPTED:-}" ]]; then … rm "$BATS_RUNLOG_FILE"`.

**Evidence:** `docs/working/questions.md:166`, `/usr/libexec/bats-core/bats-exec-suite:351-357`, kill.out

---

## Claim 2: "two attempts each recorded about 1,200 of the 2,807 tests, with the same 23 failures …"

**Location:** `docs/working/questions.md:172`
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** Low
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers only whether 2,807 matches the repository's test count. It does not establish the host runs' recorded counts or failures, which exist only on the owner's host.

`bats --count` over every `test/**/*.bats` gives 2842 at main's current tip (0da91d33) and 2852 at 824f2d66 (misc.out, counts.txt). Neither is 2,807. The host run used "main's tip" on an earlier day, so 2,807 may have been right then. Checking it needs the host's `.bats/last-run` (`expected=`) and run logs.

**Evidence:** `docs/working/questions.md:172`, misc.out, counts.txt

---

## Claim 3: "A full confined run takes hours"

**Location:** `guides/test-hermeticity.md:144`
**Type:** Performance
**Verdict:** Unverifiable
**Confidence:** Low
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers what the repository records about run duration. It does not establish a confined run's wall time, because confinement is unavailable here.

The only in-repo timing is the override-log row for `feat/run-tests-jobs` (shared context): "full suite at `--jobs 8` 179 s against 451 s serial", unconfined. The questions entry says the piped attempt "showed nothing for hours" (`docs/working/questions.md:166`). It also says the second attempt "sat on that same test for 15+ minutes" (`:172`). So the hours may come from a hang, not from the suite's length. Checking needs a timed confined run on the host.

**Evidence:** `guides/test-hermeticity.md:144`, `docs/working/questions.md:166,172`

---

## Claim 4: "a pipe into `tail` shows nothing until it ends … `scripts/test-run-report.sh` reports the results so far from the run log, while the run goes or after it stopped, and `scripts/run-tests.sh --resume` … runs only the tests a stopped run left without a result. Stop a stuck run by its process group, never with Ctrl-C, which makes bats delete the log; while the run goes, `scripts/test-run-report.sh` says how."

**Location:** `guides/test-hermeticity.md:144`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the report mid-run and after a stop, a `--resume` after a partial log, and the running-state advice. It does not establish behaviour under `confine-tests.sh` itself.

The `tail` part follows from `tail -10` printing only at EOF. In the kill probe, the report printed `Run log: … (in progress)` mid-run. In the states probe, state 1 printed `(stopped before its end, or a setup_file failed)` / `Recorded 2 of 4 tests`. `--resume` then ran `1..2` (b1, b2 only). The running-state advice is `scripts/test-run-report.sh:137`, `"Next: wait for the run. … To stop the run, TERM its process group: kill -TERM -- -<pgid> …"`. Ctrl-C: see Claim 1.

**Evidence:** `guides/test-hermeticity.md:144`, `scripts/test-run-report.sh:136-137`, states.out, kill.out

---

## Claim 5: "A log line is "<state> <absolute file>\t<encoded test name>", <state> being passed, failed, or "status-filtered <filter>": a test a --filter-status run (--failed, --resume) skipped for its result in the log before, or carried over from that log's own status-filtered lines for the same filter."

**Location:** `scripts/lib/run-log.sh:5-8`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers bats 1.8.2's writes to the run log. It does not establish other bats versions.

`/usr/libexec/bats-core/bats-exec-suite:262-274`:

```bash
      if bats_filter_test_by_status "$line" && ! bats_binary_search "$line" last_filtered_tests; then
        ...
      else
        printf "status-filtered %s %s\n" "$filter_status" "$line" >>"$BATS_RUNLOG_FILE"
      ...
    for test_line in "${last_filtered_tests[@]}"; do
      printf "status-filtered %s %s\n" "$filter_status" "$test_line"
    done >>"$BATS_RUNLOG_FILE"
```

`last_filtered_tests` is filled only from `"status-filtered $filter_status"*` lines (`:247-248`). Other filters' lines are ignored (`:250`).

**Evidence:** `/usr/libexec/bats-core/bats-exec-suite:204-274`, `scripts/lib/run-log.sh:5-8`

---

## Claim 6: "bats takes the first name of `ls -1r` in <dir>, whatever its suffix; listing only *.log is the same pick while the runner keeps <dir> to logs (the fold's temp file is elsewhere). `sed -n 1p` reads all input, so sort cannot SIGPIPE."

**Location:** `scripts/lib/run-log.sh:10-13`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers `run_log_newest` (`:14-17`) and where the fold puts its temp file. It does not establish that nothing else writes into the log directory.

bats: `read … BATS_PREVIOUS_RUNLOG_FILE < <(ls -1r "$BATS_RUN_LOGS_DIRECTORY")` (`bats-exec-suite:227`). The fold's temp file is `mktemp "$REPO_ROOT/.bats/fold.XXXXXX"` (`scripts/run-tests.sh:304`). That is `.bats/`, not `.bats/.bats/run-logs/`.

**Evidence:** `scripts/lib/run-log.sh:10-17`, `scripts/run-tests.sh:304`, `/usr/libexec/bats-core/bats-exec-suite:227`

---

## Claim 7: "run_log_folded … replaced by that result, once per test … No <prev> file: <log>." and "a --failed or --resume run that skipped nothing and ended no test leaves an empty log; with that as <prev> NR == FNR would hold for every line of <log>."

**Location:** `scripts/lib/run-log.sh:19-32`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the whole awk program (`:33-43`) and how an empty log arises. It does not establish the fold's result when `<prev>` itself holds unresolved lines; such a line passes through and then counts as unresolved downstream.

`:39-40`: `t = $0; sub(/^status-filtered [a-z]+ /, "", t)` / `if (t in r) { if (!(t in shown)) print r[t]; shown[t] = 1; next }`. That gives once per test. The `FILENAME == ARGV[1]` guard is `:34`. Empty log: bats' carry-over loop ends in `done >>"$BATS_RUNLOG_FILE"` (`bats-exec-suite:274`). That redirection runs even with zero iterations. The probe `for t in "${x[@]}"; do :; done >> f` created a 0-byte `f` (misc.out). The test at `test/scripts/run-tests.bats:741` covers the empty-`<prev>` case and passed in the gate.

**Evidence:** `scripts/lib/run-log.sh:19-44`, `/usr/libexec/bats-core/bats-exec-suite:272-274`, misc.out, gate-run-tests.out

---

## Claim 8: "run_log_results … one line per test of the files <last-run> lists … the last line wins for a test written twice. Its line count is the number of tests the run recorded … <state> is passed, failed, or "status-filtered <filter>" for a line the fold could not resolve."

**Location:** `scripts/lib/run-log.sh:46-51`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers `:52-60`. It does not establish that the recorded count is comparable with `expected` after a suite edit, which is a documented Won't-Fix.

`:56-58`: `FILENAME == ARGV[1] { want[$0] = 1; next }` / `($2 in want) { r[$2 "\t" $3] = $1 }`. A later assignment overwrites, so the last line wins. Only files listed in last-run are kept. The states probe printed matching counts in every state (for example state 3: `Recorded 1 of 4 … 1 skipped by --resume with no earlier result, 3 without a result`).

**Evidence:** `scripts/lib/run-log.sh:46-60`, states.out

---

## Claim 9: ".bats/last-run, written before each recorded run: "expected=<bats --count>", "prev-log=<newest log then>", then one selected file per line. <key> is a literal (it is put in a sed script)."

**Location:** `scripts/lib/run-log.sh:62-64`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the writer (`scripts/run-tests.sh:525-530`) and `run_log_field`/`run_log_files`. It does not establish the format of last-run files written by older runners.

`scripts/run-tests.sh:526-529`: `echo "expected=$expected"` / `echo "prev-log=$(newest_log)"` / `printf '%s\n' "${files[@]}"`. `run_log_field() { sed -n "s/^$2=//p" "$1"; }`: the key is put into the sed script.

**Evidence:** `scripts/lib/run-log.sh:62-66`, `scripts/run-tests.sh:521-531`

---

## Claim 10: "unresolved: a skipped test's earlier result is gone; bats carries the line into every later resume, so only a full run helps." (and the order: unresolved is tested before the count)

**Location:** `scripts/lib/run-log.sh:69-70,77`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the order of `run_log_verdict` and bats' carry-over for `--filter-status missed`. It does not establish what a later `--failed` would do with the carried line, because the runner refuses that path before bats runs.

`:77-78`: `if grep -q $'^status-filtered missed\t' <<< "$1"; then echo unresolved` / `elif [[ ! "$2" =~ $RUN_LOG_COUNT_RE || "$n" -ne "$2" ]]; then echo partial`. In verdict.out, an unresolved line gives `unresolved` with expected 1, 4 or `?`. The old order gives `partial` for the short case. Carry-over: `bats-exec-suite:247-248` and `:272-274` (Claim 5). States 2 and 3 show the report, `--failed` and `--resume` all ask for a full run.

**Evidence:** `scripts/lib/run-log.sh:68-80`, verdict.out, states.out

---

## Claim 11: "partial: results do not match the count: a stopped run, or a failed setup_file no resume fills in."

**Location:** `scripts/lib/run-log.sh:70-71`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the cases that produce `partial`. It does not establish how often each case happens.

The two named causes are right. In states.out (state 6), a failing `setup_file` leaves `c.bats`'s tests without lines, and the resume adds none (`1..2`, `not ok 1 setup_file failed`). A file that does not parse is also covered: bats reports it as `not ok … setup_file failed` (parse.out). The list omits two more causes. One is a count that is missing or not decimal: `?` from a failed `bats --count` (`scripts/run-tests.sh:525`), or a hand-edited `08` (verdict.out, states.out state 7). The other is a count changed by a suite edit. A precise version: "results do not match a valid count: a stopped run, a failed setup_file (or unparsable file) no resume fills in, or a missing or invalid count."

**Evidence:** `scripts/lib/run-log.sh:68-80`, `scripts/run-tests.sh:525`, states.out, parse.out, verdict.out

---

## Claim 12: "RUN_LOG_COUNT_RE: a count bash compares as decimal." (`'^(0|[1-9][0-9]{0,17})$'`)

**Location:** `scripts/lib/run-log.sh:72-73`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the regex and its two users (`run_log_verdict`, `scripts/test-run-report.sh:76,83`). It does not establish the `-eq`/`-ne` comparisons in `scripts/test-run-report.sh:101,103` (`have`, `total`), which use `^[0-9]+$` or no check on counts the script computes itself.

verdict.out: `4` is accepted; `04`, `08`, `''`, `?`, `+4`, ` 4`, `4 ` and anything of 19 or more digits are rejected. The longest accepted value, 18 digits, is below 2^63. The old check, `^[0-9]+$` with `-ne 08`, printed `value too great for base (error token is "08")` and then returned `complete`.

**Evidence:** `scripts/lib/run-log.sh:73-80`, verdict.out

---

## Claim 13: "The two test lines bats 1.8.2's preprocessor recognises, copied from bats-preprocess … (BATS_TEST_PATTERN_COMMENT, unanchored as there)."

**Location:** `scripts/lib/run-log.sh:82-86`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers that the two regexes are the same strings as bats 1.8.2's. It does not establish later bats versions.

`/usr/libexec/bats-core/bats-preprocess:34-35`: `BATS_TEST_PATTERN="^[[:blank:]]*@test[[:blank:]]+(.*[^[:blank:]])[[:blank:]]+\{(.*)\$"` and `BATS_TEST_PATTERN_COMMENT="[[:blank:]]*([^[:blank:]()]+)…@test[[:blank:]]*\$"`. They match `:85-86` character for character once the double quotes are removed. The comment pattern has no `^`.

**Evidence:** `scripts/lib/run-log.sh:85-86`, `/usr/libexec/bats-core/bats-preprocess:34-35`

---

## Claim 14: "a copy of bats_encode_test_name in bats-preprocess … decoding a log name is not: in a UTF-8 locale "!90" and "←" both encode as "-2190"."

**Location:** `scripts/lib/run-log.sh:91-94`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the encoder in C.UTF-8 and C. It does not establish other multibyte locales.

misc.out: `C.UTF-8: !90=test_-2190 ←=test_-2190` and `C: !90=test_-2190 ←=test_-e2-86-90`. The two collide only in the UTF-8 locale, as the comment now says. The function body matches `bats-preprocess:4-32` line for line.

**Evidence:** `scripts/lib/run-log.sh:91-116`, `/usr/libexec/bats-core/bats-preprocess:4-32`, misc.out

---

## Claim 15: "run_log_names … found and named as bats' preprocessor does (either test line, quotes around the name stripped, CRs dropped)" / "run_log_count <file>: how many tests bats would find in it."

**Location:** `scripts/lib/run-log.sh:88,118-121`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers all 138 test files at 824f2d66 in two locales. It does not establish files with `BATS_TEST_FILTER` tag filtering or with NUL bytes, where `$(<file)` in the preprocessor differs.

names.sh.txt compares `bats-preprocess` output (the encoded names in its `bats_test_function` lines and the `bats_test_begin` descriptions) with `run_log_names` and `run_log_count` for every file. Result: `locale=C.UTF-8 total=2852 enc_mismatch_files=0 count_mismatch_files=0`, and the same for `C`. No name-column differences.

**Evidence:** `scripts/lib/run-log.sh:88-136`, names-C.UTF-8.out, names-C.out

---

## Claim 16: "--resume … No category flag, FILE or --failed (exit 2). Exit 1: no run or log of its own, a last-run file outside test/ or none left, or a lost earlier result (see "Resumed logs"); 0 when nothing is left. A failed setup_file's tests stay without a result; a Ctrl-C'd run cannot resume (bats deletes its log)."

**Location:** `scripts/run-tests.sh:39-46`
**Type:** Error-handling
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers every exit path in `--resume` mode (`:186-197`, `:272-351`). It does not establish exits after bats starts, other than the test results themselves.

Each listed case holds. Exit 2: the usage-error test passes in the gate. No run: `:290-292`. No log of its own: `:296-298`. Outside test/: `:340-343`, covered by the test at `:699`. None left: `:346-348`. Lost result: `:317-319`, states 2 and 3. Exit 0: `:328-330`, states 4 and 5. Setup_file: state 6. Ctrl-C: Claim 1.

The exit-1 list omits two refusals the runner makes in `--resume` mode. The first is `:279-281`, `elif [[ "$failed_only" == true || "$resume" == true ]]; then echo "ERROR: $mode_flag: cannot write the run log … (or flock is missing)" … exit 1`. The second is the lock held by another run (`:274-276`). `--failed`'s help omits the lock case too. Add "the run log cannot be written" to the list.

**Evidence:** `scripts/run-tests.sh:39-46,272-351`, states.out, gate-run-tests.out

---

## Claim 17: "Resumed logs: … Before --failed or --resume reads the newest log, the runner folds it: each such line becomes the test's result in the log that run filtered from (prev-log), itself folded before, while no log of the chain is removed (none is pruned). A line it cannot resolve may hide a failure, so --failed and --resume refuse that log (run_log_verdict)."

**Location:** `scripts/run-tests.sh:83-88`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the fold (`:302-310`), the verdict and both kinds of status-filtered line. It does not establish chains in which a log was edited by hand.

The fold part is accurate (`:302-310`, Claim 7). The refusal sentence is broader than the code: only an unresolved `status-filtered missed` line is refused (`scripts/lib/run-log.sh:77`). An unresolved `status-filtered failed` line is accepted. sff.out: after a `--failed` run whose previous log was removed, the log `status-filtered failed test/b.bats test_b1` / `failed … test_b2` gives `(ended)`, `1 passed, 1 failed`, and `--resume` "recorded all 2 tests". verdict.out shows the same: `unresolved status-filtered failed, expected 1: complete`. This is correct behaviour. bats writes `status-filtered failed` only for a test in the previous log's passed set (`bats-exec-suite:206-208`, `! bats_binary_search "$1" "passed_tests"`), so that line cannot hide a failure. The sentence should say "an unresolved `status-filtered missed` line may hide a failure".

**Evidence:** `scripts/run-tests.sh:83-88,302-320`, `scripts/lib/run-log.sh:77`, `/usr/libexec/bats-core/bats-exec-suite:204-218`, sff.out, verdict.out

---

## Claim 18: "When .bats/ cannot be written (or flock is missing), the runner warns and runs without the lock or recording, and --failed exits 1."

**Location:** `scripts/run-tests.sh:93-95`
**Type:** Error-handling
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the recording-unavailable branch (`:272-284`). It does not establish behaviour when `mkdir` succeeds but the lock file is read-only (override row K7).

This sentence is unchanged context from main, but the branch made it incomplete: `--resume` now exits 1 on the same branch. `:279-281`: `elif [[ "$failed_only" == true || "$resume" == true ]]; then echo "ERROR: $mode_flag: cannot write the run log …"; exit 1`. Neither this paragraph nor `--resume`'s help (Claim 16) says so. The warning at `:283`, "(--failed will not see this run)", applies to `--resume` too. Precise version: "--failed and --resume exit 1."

**Evidence:** `scripts/run-tests.sh:93-95,272-284`

---

## Claim 19: "The temp file sits outside the log directory (bats takes its first name as the previous log), is removed if the fold fails, and gets the log's mode."

**Location:** `scripts/run-tests.sh:300-301`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers `:302-310` under `set -euo pipefail`. It does not establish cleanup on SIGKILL, and it was not run with an injected awk failure.

`:304-309`: `fold_tmp="$(mktemp "$REPO_ROOT/.bats/fold.XXXXXX")"` / `trap 'rm -f -- "$fold_tmp"' EXIT` / `run_log_folded … > "$fold_tmp"` / `chmod --reference="$RUN_LOG_DIR/$last_log" -- "$fold_tmp"` / `mv -f …` / `trap - EXIT`. A failing awk makes `set -e` exit, and the EXIT trap removes the file. These are the only `trap` lines in the runner (`grep -n trap`).

**Evidence:** `scripts/run-tests.sh:134,300-310`

---

## Claim 20: "The same results and verdict the report reads (lib/run-log.sh)." / "The log as one record, as the runner's --failed and --resume checks read it."

**Location:** `scripts/run-tests.sh:311`; `scripts/test-run-report.sh:63`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers that both call `run_log_results` and `run_log_verdict` with the same arguments. It does not establish that they read the same log when a run starts between the two reads, which is a documented Won't-Fix.

`scripts/run-tests.sh:312-313` and `scripts/test-run-report.sh:64,74` call `run_log_results "$RUN_LOG_DIR/$last_log" "$RUN_LOG_DIR/$prev_log" "$LAST_RUN"` and `run_log_verdict "$results" "$expected"`. They agreed in all seven states (see Claim 40).

**Evidence:** `scripts/run-tests.sh:311-313`, `scripts/test-run-report.sh:63-74`, states.out

---

## Claim 21: "Each must still pass the FILE check: a checkout copied with its .bats/ would otherwise run the original's suites as its own."

**Location:** `scripts/run-tests.sh:332-333`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers `test_file_path` on last-run entries (`:334-345`). It does not establish behaviour for a path that is a symlink into this test/, which is accepted by design.

`:340-343`: `path="$(test_file_path "$file")" || { echo "--resume: .bats/last-run names a file this checkout does not run…"; exit 1; }`. The test "--resume refuses a .bats/last-run that names a file outside test/" passed in the gate (1..41, 0 not ok).

**Evidence:** `scripts/run-tests.sh:221-238,332-349`, gate-run-tests.out

---

## Claim 22: "It prints how many tests have a result and how many failed, which files are complete, partway or not started, each failed test's name, and what comes next, by the runner's own rule (run_log_verdict in lib/run-log.sh)."

**Location:** `scripts/test-run-report.sh:9-11`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the report's sections and the source of its Next line. It does not establish the per-file totals after a suite edit (a documented Won't-Fix).

The counts, failed names and verdict-driven Next are as stated (`:74`, `next="$(run_log_verdict "$results" "$expected")"`). "Not started" is imprecise. `:101-102`, `if [[ "$have" -eq 0 ]]; then untouched+=…`, labels a file "not started" whenever it has no result. That includes a file that ran but whose `setup_file` failed or that did not parse. states.out state 6 shows `Not started: test/c.bats (2)` after the run printed `not ok 3 setup_file failed` for that file, and parse.out shows the same for `test/p.bats`. The label line names setup_file as a possibility (Claim 25), but the file list does not.

**Evidence:** `scripts/test-run-report.sh:9-11,86-118`, states.out, parse.out

---

## Claim 23: "It reads .bats/last-run and the last two run logs and writes nothing. It tries the run lock for an instant, so a run started then can fail to lock. A file's total is counted from the file as it is now, as bats' preprocessor finds tests, running no bats and no test code … A failed name no longer in its file shows in bats' encoding."

**Location:** `scripts/test-run-report.sh:12-16`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the reads, the lock probe, the totals and the name fallback. It does not establish that "the last two" is always newest plus second-newest: the second log is last-run's `prev-log`, normally the second-newest.

Reads: `:42-45` and `:64`. No write redirection in the file. Lock: `:49-52`, `! flock -n "$RUN_LOCK" true`. The runner fails to lock on `flock -n 9` (`scripts/run-tests.sh:274-276`). Totals: `total="$(run_log_count "$f")"`, a pure-bash read (Claim 15). Name fallback: `:132`, `${name_of["$f"$'\t'"$id"]:-$id}`.

**Evidence:** `scripts/test-run-report.sh:12-16,42-52,94-133`

---

## Claim 24: "Exit status: 0 when a report or a one-line state was printed, 1 when .bats/last-run is missing, 2 for a bad argument."

**Location:** `scripts/test-run-report.sh:18-19`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the explicit exits (`:28-32,37-40,60`) and normal ends. It does not establish exits from `set -e` failures of internal commands.

`:31`: `*) echo "Usage: $0" >&2; exit 2 ;;`. `:37-39` exits 1 when last-run is missing; the gate test asserts `[ "$status" -eq 1 ]` / `"No recorded run"`. Every report in states.out ended `[exit 0]`.

**Evidence:** `scripts/test-run-report.sh:18-40,53-61`, states.out, gate-run-tests.out

---

## Claim 25: "The runner's verdict decides what is next; the count, the label." and the label "(stopped before its end, or a setup_file failed)"

**Location:** `scripts/test-run-report.sh:73-78`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the label in all seven states and the parse case. It does not establish the label for a log with more results than `expected`; that case was not run.

The split is as stated: `:76-77`, `[[ "$expected" =~ $RUN_LOG_COUNT_RE && "$recorded" -eq "$expected" ]] || verdict="stopped before its end, or a setup_file failed"`. The label is right for a stopped run, a setup_file failure and a parse failure, which bats itself reports as `setup_file failed` (parse.out). It is also shown for a count that is not valid. In states.out state 7 (`expected=08`, all 8 tests recorded and passed), the report printed `(stopped before its end, or a setup_file failed)` / `Recorded 8 of 08 tests: 8 passed, 0 failed`. It also drops the "without a result" clause there (`:83`). Since `expected=?` comes from a failed `bats --count` (`scripts/run-tests.sh:525`), the label can misname a completed run. The label could add "or its count is missing".

**Evidence:** `scripts/test-run-report.sh:73-84`, `scripts/run-tests.sh:523-525`, states.out, parse.out

---

## Claim 26: Counts: "status-filtered failed" counted as passed; only "status-filtered missed" counted as "skipped by --resume with no earlier result"; "N without a result" = expected − recorded

**Location:** `scripts/test-run-report.sh:69-71,81-83`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers unresolved lines of both filters and the arithmetic. It does not establish the meaning of a `status-filtered failed` line written by a bats version other than 1.8.2.

`:69`: `passed="$(count_state '^(passed|status-filtered failed)$')"`. `:71`: `unresolved="$(count_state '^status-filtered missed$')"`. sff.out: an unresolved `status-filtered failed` line is reported as `1 passed, 1 failed`, with no unresolved clause. Counting it as passed is sound, because bats writes it only for tests in the previous log's passed set (Claim 17). states.out state 2 gives `0 passed, 0 failed, 4 skipped by --resume with no earlier result, 0 without a result`. State 3 gives `1 skipped … 3 without a result`: 1 + 3 = 4, so unresolved lines count as recorded and are not counted twice.

**Evidence:** `scripts/test-run-report.sh:66-84`, `/usr/libexec/bats-core/bats-exec-suite:206-208`, sff.out, states.out

---

## Claim 27: Running Next line: "To end a stuck test, kill that test's own process (the leaf under bats-exec-test in ps -ef --forest); bats ends the test and goes on, recording it as the test returns (usually failed). To stop the run, TERM its process group: kill -TERM -- -<pgid> (ps -o pgid= -p <bats pid>); a TERM to the bats process alone leaves the run and its lock alive. Not Ctrl-C, which makes bats delete this log."

**Location:** `scripts/test-run-report.sh:137`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the same experiments as Claim 1, with the runner exec'ing bats so that the bats pid is the group leader. It does not establish anything under `confine-tests.sh`.

kill.out: `ps -o pgid= -p <runner pid>` gave the group leader, which is `bash /usr/libexec/bats-core/bats …` after `exec`. The leaf kill recorded `failed … test_k1` and the run went on. A TERM to bats alone left the run and "lock HELD". A group TERM freed it. Ctrl-C: Claim 1.

**Evidence:** `scripts/test-run-report.sh:136-137`, kill.out

---

## Claim 28: Partial Next line: "scripts/run-tests.sh --resume runs the tests without a result … If a resume adds no result, a setup_file failed or a file did not parse: the run's output names it."

**Location:** `scripts/test-run-report.sh:139`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers a stopped run, a setup_file failure and a parse failure. It does not establish the `expected=08`/`?` case, where a resume also adds no result for neither named reason (it runs `1..0` and rewrites a valid count; states.out state 7).

States 1 and 6 and parse.out: `--resume` ran only the missing tests. When it added no result, its output named the file. For setup_file it printed `not ok 1 setup_file failed` / `# (from function 'setup_file' in test file test/c.bats, line 2)`. For the parse failure it printed `# …/test/p.bats: line 3: syntax error near unexpected token 'then'`.

**Evidence:** `scripts/test-run-report.sh:138-139`, states.out, parse.out

---

## Claim 29: Unresolved Next line: "run the full selection again. $unresolved test(s) a --resume skipped have no earlier result (a log of the chain is gone), so --failed and --resume refuse this log."

**Location:** `scripts/test-run-report.sh:141`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the complete-count and short-count unresolved states. It does not establish a chain with more than one missing log, though the logic does not depend on that.

states.out states 2 and 3: the report printed this line. `--failed` and `--resume` both exited 1 with `holds N test(s) a --resume skipped whose earlier result is in no remaining log`.

**Evidence:** `scripts/test-run-report.sh:140-141`, `scripts/run-tests.sh:317-320`, states.out

---

## Claim 30: Failed / all-passed Next lines: "scripts/run-tests.sh --failed re-runs the $failed failed tests." / "Every test passed."

**Location:** `scripts/test-run-report.sh:143,145`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers complete logs with and without failures. It does not establish a failed test in a suite that is now report-gated, which `--failed` lists as NOT RUN instead (override row K9).

State 4: the report said `re-runs the 1 failed tests`, `--failed` ran `1..1` / `not ok 1 b2`, and `--resume` said `nothing to resume` (exit 0). State 5: `Every test passed.`, `--failed` said `nothing to re-run` (exit 0), and `--resume` exited 0.

**Evidence:** `scripts/test-run-report.sh:142-146`, states.out

---

## Claim 31: "The TERM goes to timeout, which passes it to the whole process group (a TERM to bats alone would leave the run and its lock)." / runner_bg: "A TERM to timeout reaches its whole process group, so bats' children end too and the run lock is released."

**Location:** `test/scripts/run-tests.bats:537-541` (and `:76-79`)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers `runner_bg` (`timeout -s TERM 60 env -i … bash run-tests.sh`) and `kill_hung_run`. It does not establish `timeout --foreground`, which is not used.

The tests that use `kill_hung_run` assert `[ "$rc" -eq 143 ]` and `wait_unlocked`, and passed in the gate. The bracketed claim matches kill.out ("lock HELD" after a TERM to bats alone).

**Evidence:** `test/scripts/run-tests.bats:76-92,537-556`, gate-run-tests.out, kill.out

---

## Claim 32: Test title "--resume runs only the tests a killed run left without a result, and the folded log serves --failed" and comment "Only the two failures re-run: the earlier segment's passes were folded in as passes, not left as bats' result-less status-filtered lines."

**Location:** `test/scripts/run-tests.bats:558,596-597`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the assertions at `:558-605`. It does not establish the unfolded counterfactual by execution. That rests on `--filter-status failed` ignoring `status-filtered missed` lines (`bats-exec-suite:250`), so they would run.

The test asserts `1..2`, `ok 1 alpha flaky`, `not ok 2 h3` and `! grep -q '^status-filtered missed ' "$LOG_DIR/2000-01-01 00:00:02 UTC.log"`, the folded file. It passed in the gate and in the mutation run (`ok 1`).

**Evidence:** `test/scripts/run-tests.bats:558-605`, gate-run-tests.out, mutation.out

---

## Claim 33: Renamed test "--failed, --resume and the report agree on a resumed log whose earlier results are gone"

**Location:** `test/scripts/run-tests.bats:717`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the title against the body (`:717-739`). It does not establish the short-count variant, which is Claim 35's test.

The body asserts that `--failed` and `--resume` exit 1 with `holds 3 test(s)`, and that the report prints `Next: run the full selection again. 3 test(s)` without `--failed re-runs`. "Agree" fits: the report exits 0 while the runner exits 1, so the old title's "all refuse" did not. The test passed in the gate.

**Evidence:** `test/scripts/run-tests.bats:717-739`, gate-run-tests.out

---

## Claim 34: Renamed test "a resume whose previous log is empty (a --failed run that skipped nothing and ended no test) is counted in full"

**Location:** `test/scripts/run-tests.bats:741`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the title's account of where an empty log comes from and the test's assertions. It does not establish that the fixture's `: >` reproduces every way bats can leave an empty log.

The empty-log origin is the zero-iteration `done >>"$BATS_RUNLOG_FILE"` (Claim 7). Under `--filter-status failed`, "skipped nothing" means no passed tests in the previous log. The body asserts `1..2`, then `Recorded 2 of 2 tests: 2 passed, 0 failed`, then `nothing to re-run`. It passed in the gate and in the mutation run.

**Evidence:** `test/scripts/run-tests.bats:741-760`, `/usr/libexec/bats-core/bats-exec-suite:272-274`, gate-run-tests.out

---

## Claim 35: New test "a log both short and with a lost earlier result gets a full run, not a --resume" and its comment "A resume's log that skipped gamma (whose result is in no remaining log) and was stopped before beta ended."

**Location:** `test/scripts/run-tests.bats:762-783`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the fixture, the assertions, a pass at HEAD and a failure under the old verdict order. It does not establish that `runner --failed`'s exit 1 (`:781-782`) comes from the unresolved branch rather than the partial one, because the test asserts only the status. Under both orders `--failed` exits 1.

The fixture `sed -n '/gamma/s/^passed /status-filtered missed /p'` writes only gamma's line as `status-filtered missed`, deletes the first log, and points `prev-log` at it. That matches the comment. At HEAD it passed (gate 1..41, 0 not ok). With `run_log_verdict`'s two branches swapped (mut.Tv3brv), the bats `-f` run printed `not ok 4 a log both short and with a lost earlier result…`. The report there said `Next: scripts/run-tests.sh --resume…`, and the other three tests still passed.

**Evidence:** `test/scripts/run-tests.bats:762-783`, gate-run-tests.out, mutation.out

---

## Claim 36: 8d2abc86 A18–A22: "run_log_verdict now tests for an unresolved "status-filtered missed" line before the count. bats carries such a line into every later resume, so a log both short and unresolved could never be finished by --resume. The report, --failed and --resume now all ask for a full run from the start. New test; with the old order it fails." … A19 (label, advice, help, verdict comment) … A20 ("counts are checked with RUN_LOG_COUNT_RE … so no leading zero (read as octal) or overflowing value passes") … A21 (the listed wording fixes; "the report counts "status-filtered failed" as passed and only "missed" lines as without an earlier result") … A22 (run_log_field's comment)

**Location:** commit `8d2abc86` (message body, A18–A22)
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers each described change against `git diff 4ad9bf7c 8d2abc86` and its behaviour. It does not endorse the accuracy of the reworded comments themselves, which are verdicted separately above (Claims 11, 16, 17, 25 are Mostly accurate).

Every listed change is in that diff. A18: the swapped branches, and the new test that fails under the old order (Claim 35). "Never be finished": the carry-over keeps the line forever (Claim 10). A19: the label, the advice sentence, the `--resume` help line "A failed setup_file's tests stay without a result", and the verdict comment. A20: verdict.out. A21: `tail` without `grep` in the guide; the exit-1 list; "in a UTF-8 locale"; "same second"; "in no remaining log"; `count_state '^(passed|status-filtered failed)$'` / `'^status-filtered missed$'`; the "agree" title. A22: the `<key> is a literal` line.

**Evidence:** `git diff 4ad9bf7c 8d2abc86`, mutation.out, verdict.out, states.out

---

## Claim 37: "Size: 731 changed code lines against the owner's ~720 waiver (Q-438)."

**Location:** commit `8d2abc86` (message body, Size paragraph)
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the count from pr-prep step 1a's exact command and the waiver figure in Q-438. It does not settle whether 731 is within "~720", which is the owner's call. pr-prep says the 400 cap's "~" "marks a round number, not a tolerance band".

`git diff --numstat main...HEAD -- ':(top)' ':(top,exclude)docs/' ':(top,exclude)runs/' ':(top,exclude,glob)test/skills/*/output/**' | awk '{ n += $1 + $2 } END { print n+0 }'` printed `731`, and the same at `8d2abc86` (misc.out). The parts are 2 + 136 + 171 + 147 + 273 + 2. Q-438's answer reads "raised to ~720 after the fix round (702 lines)" (`docs/working/questions-archive.md`).

**Evidence:** `workflows/pr-prep.md:86-96`, `docs/working/questions-archive.md` (Q-438), misc.out

---

## Claim 38: "Gate, each suite alone, its own plan line: run-tests.bats 1..41, eval-helpers-gating.bats 1..7, health-check.bats 1..40, fast suite 1..2435 (0 not ok in each)"

**Location:** commit `8d2abc86` (message body, Gate paragraph)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers a re-run of each suite alone at 824f2d66 (same code as 8d2abc86; only a rubric file differs) in a clone. It does not establish the result on the author's machine, or under confinement.

gate-summary.txt shows each suite run alone, with its plan line and `not ok` count from that suite's own output file. `test/scripts/run-tests.bats … rc=0 plan=1..41 notok=0`; `test/skills/eval-helpers-gating.bats … rc=0 plan=1..7 notok=0`; `test/scripts/health-check.bats … rc=0 plan=1..40 notok=0`; `--fast --jobs 8 … rc=0 plan=1..2435 notok=0`. The fast suite's 2435 is 2470 fast-tagged tests minus the 2 report-gated suites listed as NOT RUN. This does not repeat the logged combined-count pattern.

**Evidence:** gate-summary.txt, gate-run-tests.out, gate-eval-helpers-gating.out, gate-health-check.out, gate-fast.out, counts.txt

---

## Claim 39: "shellcheck and hermeticity-lint pass. Names and counts match bats-preprocess for all 2852 tests (C.UTF-8 and C)."

**Location:** commit `8d2abc86` (message body, Gate paragraph)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers shellcheck on the three changed scripts, `hermeticity-lint --root .` and the names comparison. It does not establish shellcheck on the changed bats files, and the commit does not say which files it linted.

misc.out: `shellcheck scripts/run-tests.sh scripts/test-run-report.sh scripts/lib/run-log.sh` gave rc=0. hlint.out: `hermeticity-lint: 139 test file(s) checked, no unstubbed network spawns.`, rc=0. names-*.out: `total=2852 enc_mismatch_files=0 count_mismatch_files=0` in both locales. `bats --count` over all 138 files is also 2852 (counts.txt).

**Evidence:** misc.out, hlint.out, names-C.UTF-8.out, names-C.out, counts.txt

---

## Claim 40: (orchestrator-requested) The report, --failed and --resume agree in each log state: partial, unresolved, short-and-unresolved, complete with failures, all passed, a setup_file failure, expected=08

**Location:** `scripts/lib/run-log.sh:74-80`, `scripts/run-tests.sh:311-351`, `scripts/test-run-report.sh:73-146`
**Type:** Behavioral / Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the seven synthetic states listed, plus the unresolved-`status-filtered failed` and unparsable-file variants, on two-file fixtures. It does not establish agreement on logs with more results than `expected` (a suite edited after the run), and it does not endorse the wording of the label or advice in the `expected=08` state (Claims 25 and 28).

states.out, one state per row:

| State | Report label / Next | `--failed` | `--resume` |
|---|---|---|---|
| partial | stopped… / `--resume` | exit 1, "Run --resume to finish…" | runs `1..2` (the rest) |
| unresolved (count full) | `(ended)` / full run, 4 test(s) | exit 1, holds 4 | exit 1, holds 4 |
| short + unresolved | stopped… / full run, 1 test(s) | exit 1, holds 1 | exit 1, holds 1 |
| complete, failures | `(ended)` / `--failed` re-runs 1 | runs `1..1` | exit 0, nothing to resume |
| all passed | `(ended)` / Every test passed | exit 0, nothing to re-run | exit 0, nothing to resume |
| setup_file failure | stopped… / `--resume`, "if a resume adds no result…" | exit 1, partial | runs, adds no result; the report is unchanged |
| expected=08 | stopped… / `--resume` | exit 1, "recorded 8 of 08" | runs `1..0`, exit 0; then `expected=8` and the report says Every test passed |

All three agree in every state. The `expected=08` row is consistent but its wording is off: the label says the run stopped although it is complete, and `--resume` resolves it by running nothing and rewriting the count.

**Evidence:** states.out, sff.out, parse.out, verdict.out

---

## Claims Requiring Attention

### Incorrect
(none)

### Stale
(none)

### Mostly Accurate
- **Claim 11** (`scripts/lib/run-log.sh:70-71`): the list of `partial` causes omits a missing or invalid count (`?`, `08`) and a suite edit. Add "or a missing or invalid count".
- **Claim 16** (`scripts/run-tests.sh:39-46`): `--resume`'s exit-1 list omits "the run log cannot be written (or flock is missing)" (`:279-281`) and a held lock.
- **Claim 17** (`scripts/run-tests.sh:87-88`): "A line it cannot resolve may hide a failure, so … refuse" is broader than the code. Only an unresolved `status-filtered missed` line is refused, and correctly so. Say "an unresolved `status-filtered missed` line".
- **Claim 18** (`scripts/run-tests.sh:93-95,283`): the unchanged "and --failed exits 1" / "(--failed will not see this run)" now also applies to `--resume`. Make it "--failed and --resume".
- **Claim 22 / 25** (`scripts/test-run-report.sh:9-11,76-77`): a file whose setup_file failed or that did not parse is listed as "Not started". The "(stopped before its end, or a setup_file failed)" label also shows for an invalid count on a complete run (`expected=08` or `?`). Both are wording only; the Next decisions are right.

### Unverifiable
- **Claim 2** (`docs/working/questions.md:172`): the host figures (about 1,200 of 2,807, 23 failures) need the host's `.bats/` logs. 2,807 matches neither main (2842) nor the branch (2852) today.
- **Claim 3** (`guides/test-hermeticity.md:144`): "a full confined run takes hours" needs a timed confined run on the host. The only in-repo timing is 451 s serial, unconfined.

No hallucination-pattern entries to add: there are no Incorrect verdicts.

## Goal-Alignment Note
- Success criterion (restated verbatim): A markdown report saved to /workspace/.worktrees/wt-test-run-resume/docs/reviews/code-fact-check-report-r2.md, structured per the code-fact-check skill, with `Commit: 824f2d66` as its first line.
- Answered: yes. All six priority areas were checked, five of them by execution (the seven log states, comments, counts, guide paragraph, the 8d2abc86 body figures and mutation, the new and renamed tests).
- Out of scope: questions-archive.md's Q-438 entry beyond the waiver figure; eval-helpers-gating.bats' two setup lines (no checkable claim); behaviour under `confine-tests.sh` (no confinement primitive in this container).
- Escalate: nothing blocking. Four wording fixes are Mostly accurate (Claims 11, 16–18, 22/25). The most useful is Claim 17: the "Resumed logs" refusal sentence is broader than the code.
- Decisions I made: I counted the sibling replicate's processes (cfc5-r1) as not mine and left them running; I tested `expected=08` as a hand-edited last-run, since `bats --count` cannot print it.
