Commit: 824f2d66

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-test-run-resume (branch feat/test-run-resume)
**Scope:** branch diff `git diff main...HEAD` (docs/reviews excluded), plus the body of commit 8d2abc86. Confirming pass, Stage 1 replicate 3.
**Checked:** 2026-12-08
**Total claims checked:** 50
**Summary:** 44 verified, 4 mostly accurate, 0 stale, 0 incorrect, 2 unverifiable

Hallucination-pattern log (`docs/reviews/hallucination-patterns.md`) read first. One entry applies to this branch: "the fast suite (2481 ok, --jobs 8) claimed in commit f4f3fe78, but the fast suite holds 2435". Commit 8d2abc86 now says 1..2435, and that count holds (Claim 46). No claim in this pass matches a logged fabrication.

Execution environment and provenance. Every executed probe ran outside /workspace and outside `/workspace/.bats`, with captured output under `/home/node/.claude/jobs/34c110b8/tmp/cfc5-r3/logs/` (called `$S/logs` below):

- **E1 gate suites.** cwd `$S/wt.7727GL`, a `git archive HEAD` copy. Commands: `timeout 900 bats test/scripts/run-tests.bats`, `… test/skills/eval-helpers-gating.bats` and `… test/scripts/health-check.bats`, each alone. All three exited 0, 2026-12-08T23:02:47Z–23:05:40Z. Output: `$S/logs/gate-run-tests.out`, `gate-eval-helpers-gating.out`, `gate-health-check.out`, `gate-exits.txt`.
- **E2 log-state probe.** cwd `$S`. Command: `timeout 600 bash $S/probe-states-v2.sh $S/wt.7727GL $S`. Exit 0 at 2026-12-08T23:05:16Z. For each state it builds a throwaway repo, runs `test-run-report.sh`, then runs `run-tests.sh --failed` on it and `--resume` on an identical copy. Output: `$S/logs/probe-states-v2.out`.
- **E3 mutation.** cwd `$S/mut.*`, a copy whose `run_log_verdict` had its first two branches swapped (`$S/mutate-order.py`). Command: `timeout 300 bats --filter 'a log both short and with a lost earlier result' test/scripts/run-tests.bats`. Exit 1 at 2026-12-08T23:05:42Z. Output: `$S/logs/mutation-old-order.out`. The unmutated copy passed: `$S/logs/mutation-head-order.out` and E1's `ok 41`.
- **E4 names.** cwd `$S`. Command: `env LC_ALL=C.UTF-8 bash $S/probe-names.sh $S/wt.7727GL`, then the same with `LC_ALL=C`. Both exited 0 at 2026-12-08T23:06:12Z. Output: `$S/logs/names.out`.
- **E5 counts.** cwd `$S/wt.7727GL`. Command: `bats --count` over all, over fast and over fast-after-gating `.bats` files. Exit 0, 2026-12-08 ≈23:04Z. Output: `$S/logs/counts.txt`.
- **E6 fast suite.** cwd `$S/clone`, a `git clone --branch feat/test-run-resume` at 824f2d66. Command: `timeout 1800 scripts/run-tests.sh --fast --jobs 8`. It exited 1 (one environment failure, see Claim 46), 2026-12-08T23:05:56Z–23:09:50Z. Rerun after `git branch main origin/main`: `timeout 300 bats test/scripts/convention-migrations.bats`, exit 0 at 23:10:22Z. Output: `$S/logs/fast-suite.out`, `fast-rerun-convention-migrations.out`, `fast.ts`.
- **E7 lint.** cwd `$S/clone`. Commands: `shellcheck scripts/run-tests.sh scripts/test-run-report.sh scripts/lib/run-log.sh` and `scripts/hermeticity-lint --root .`. Both exited 0 at 2026-12-08T23:10:44Z. Output: `$S/logs/lint.out`.
- **E8 size.** cwd: the worktree. Command: pr-prep step 1a's `git diff --numstat main...<rev> -- ':(top)' ':(top,exclude)docs/' ':(top,exclude)runs/' ':(top,exclude,glob)test/skills/*/output/**' | awk …`. Exit 0, 2026-12-08 ≈23:11Z. Output: `$S/logs/size.out`.
- **E9 encoder.** Command: `LC_ALL=<C.UTF-8|C> bash -c 'source run-log.sh; run_log_encode "!90" a; run_log_encode "←" b'`. Exit 0, ≈23:07Z. Output: `$S/logs/encode.out`.
- **E10 empty log.** cwd `$S/emptylog.*`. Command: `timeout 30 bats --count --filter-status failed ./a.bats`, with a previous log holding only a `failed` line. Exit 0 at 2026-12-08T23:08:00Z. Output: `$S/logs/emptylog.out`.
- **E11 parse/bad-arg probe.** cwd `$S/parse.*`. A runner run over a file with a bash syntax error, then the report, then `test-run-report.sh --bogus`. Run ≈23:08:47Z (the log's own name). Output: `$S/logs/parse-probe.out`.
- **E12 stop-advice probe.** cwd `$S`. Command: `timeout 170 bash $S/probe-kill2.sh $S/wt.7727GL $S`. Exit 0 at 2026-12-08T23:09:48Z. Scenario A kills one test's leaf, then TERMs the group. Scenario B TERMs the bats pid alone. Output: `$S/logs/kill2.out`; an earlier combined run is `$S/logs/kill.out`.

---

## Claim 1: "The run log under `.bats/` keeps each result as its test ends, so `scripts/test-run-report.sh` reports the results so far, from another terminal while the run goes or after it stopped. If it stops partway, rerun the same line with `--resume` in place of `--all` (it appends to the same output file). If one test hangs, kill that test's own process … To stop the whole run, TERM its process group … Never Ctrl-C, which makes bats delete the log."

**Location:** `docs/working/questions.md:166-168`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers per-test logging, the report reading a live or stopped run, `>>` appending, a leaf kill letting the run go on, a group TERM stopping it, and Ctrl-C deleting the log. Does not cover the sentence "A TERM to the bats process alone leaves the run and its lock alive" (Claim 38), or how the run behaves on the host under `confine-tests.sh`.

bats writes each test's line when the test ends: `printf "%s %s\t%s\n" "$state" "$BATS_TEST_FILENAME" "$BATS_TEST_NAME" >>"$BATS_RUNLOG_FILE"` (`/usr/libexec/bats-core/bats-exec-test:186`). The command line appends: `scripts/run-tests.sh --all >> .bats/q429-run.out 2>&1; scripts/test-run-report.sh` (`docs/working/questions.md:168`). On interrupt, bats deletes the log: `if [[ -d "$BATS_RUN_LOGS_DIRECTORY" && -n "${BATS_INTERRUPTED:-}" ]]; then … rm "$BATS_RUNLOG_FILE"` (`/usr/libexec/bats-core/bats-exec-suite:355-357`). In E12 scenario A, the report called a running run `(in progress)` (E1 also checks this). Killing k2's leaf let the run reach k3 (`A: run went on to k3`). The group TERM ended it: `A: procs in group: 0`, `A: lock free`.

**Evidence:** `docs/working/questions.md:166-168`, `/usr/libexec/bats-core/bats-exec-test:186`, `/usr/libexec/bats-core/bats-exec-suite:355-357`, `/home/node/.claude/jobs/34c110b8/tmp/cfc5-r3/logs/kill2.out`, `/home/node/.claude/jobs/34c110b8/tmp/cfc5-r3/logs/gate-run-tests.out`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 2: "two attempts each recorded about 1,200 of the 2,807 tests, with the same 23 failures … the second sat on that same test for 15+ minutes. It passes in about a second without confinement"

**Location:** `docs/working/questions.md:172`
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers whether the figures can be checked here. Does not establish any of the host-run figures.

These are observations of host runs under confinement. Their logs and outputs are not in this container (paraphrased — no quote available because the claim is about runs whose artifacts live only on the host). For context, main's tip (0da91d33) now holds 2842 tests by `bats --count` (`$S/logs/main-count.out`), so 2,807 would be the count at an earlier tip; it cannot be checked here. Verifying it needs the host's `.bats/` logs and run output.

**Evidence:** `docs/working/questions.md:172`, `/home/node/.claude/jobs/34c110b8/tmp/cfc5-r3/logs/main-count.out`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 3: "A full confined run takes hours"

**Location:** `guides/test-hermeticity.md:144`
**Type:** Performance
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers whether the duration can be checked here. Does not establish the duration of an unconfined run or of a run on any host.

`scripts/confine-tests.sh` needs bwrap or `unshare -rn`, which this container lacks (`docs/working/questions.md:163`, quoted in the diff: "needs a confinement primitive (bwrap or `unshare -rn`) this container does not have"). The only evidence is the host report in Claim 2. Verifying it needs a timed confined run on the host.

**Evidence:** `guides/test-hermeticity.md:144`, `docs/working/questions.md:163-172`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 4: "a pipe into `tail` shows nothing until it ends, so send its output to a file. `scripts/test-run-report.sh` reports the results so far from the run log, while the run goes or after it stopped, and `scripts/run-tests.sh --resume` (under the same wrapper) runs only the tests a stopped run left without a result. Stop a stuck run by its process group, never with Ctrl-C, which makes bats delete the log; while the run goes, `scripts/test-run-report.sh` says how."

**Location:** `guides/test-hermeticity.md:144`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `tail` without `-f` printing only at EOF, the report on live and stopped runs, `--resume` running only missed tests, Ctrl-C deleting the log, and the running report giving stop advice. Does not cover behaviour under the confinement wrapper.

`tail -N` prints the last lines only at end of input. That is the tool's documented behaviour, and the claim covers no code (paraphrased — no quote available because the property belongs to coreutils `tail`, not to repo code). `--resume` passes `[[ "$resume" == true ]] && bats_args+=(--filter-status missed)` (`scripts/run-tests.sh:500`). In E2's "partial" state it ran only `1..1` / `ok 1 beta one`, the one test without a result. The running report's Next line begins `Next: wait for the run. To end a stuck test, …` (`scripts/test-run-report.sh:137-138`). E12 printed it during a live run. Ctrl-C deletion: see Claim 1.

**Evidence:** `guides/test-hermeticity.md:144`, `scripts/run-tests.sh:500`, `scripts/test-run-report.sh:137-138`, `/home/node/.claude/jobs/34c110b8/tmp/cfc5-r3/logs/probe-states-v2.out`, `/home/node/.claude/jobs/34c110b8/tmp/cfc5-r3/logs/kill2.out`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 5: "A log line is "<state> <absolute file>\t<encoded test name>", <state> being passed, failed, or "status-filtered <filter>": a test a --filter-status run (--failed, --resume) skipped for its result in the log before, or carried over from that log's own status-filtered lines for the same filter."

**Location:** `scripts/lib/run-log.sh:5-8`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers bats 1.8.2's three line kinds and both sources of a status-filtered line. Does not cover bats versions other than the installed 1.8.2.

bats writes a skipped test as `printf "status-filtered %s %s\n" "$filter_status" "$line" >>"$BATS_RUNLOG_FILE"` (`bats-exec-suite:267`). It collects the previous log's same-filter lines with `"status-filtered $filter_status"*) last_filtered_tests+=(…)` (`:247-248`) and writes them again: `for test_line in "${last_filtered_tests[@]}"; do printf "status-filtered %s %s\n" … done >>"$BATS_RUNLOG_FILE"` (`:271-274`). Result lines come from `bats-exec-test:186` (Claim 1). The E2 logs show exactly these shapes.

**Evidence:** `/usr/libexec/bats-core/bats-exec-suite:240-274`, `/usr/libexec/bats-core/bats-exec-test:186`, `scripts/lib/run-log.sh:5-8`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 6: "bats takes the first name of `ls -1r` in <dir>, whatever its suffix; listing only *.log is the same pick while the runner keeps <dir> to logs (the fold's temp file is elsewhere). `sed -n 1p` reads all input, so sort cannot SIGPIPE."

**Location:** `scripts/lib/run-log.sh:10-13`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers bats' previous-log pick and where the fold's temp file goes. Does not cover a run-logs directory that a person or another tool has filled with non-log files.

bats: `read … BATS_PREVIOUS_RUNLOG_FILE < <(ls -1r "$BATS_RUN_LOGS_DIRECTORY")` (`bats-exec-suite:227`). The fold's temp file is `fold_tmp="$(mktemp "$REPO_ROOT/.bats/fold.XXXXXX")"` (`scripts/run-tests.sh:304`), which is in `.bats/`, not `.bats/.bats/run-logs/`. The function is `find "$1" -maxdepth 1 -type f -name '*.log' -printf '%f\n' | sort -r | sed -n 1p` (`scripts/lib/run-log.sh:16`).

**Evidence:** `scripts/lib/run-log.sh:14-17`, `scripts/run-tests.sh:304`, `/usr/libexec/bats-core/bats-exec-suite:227`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 7: "<log> with each status-filtered line whose test has a result in <prev> … replaced by that result, once per test; other lines as they are. No <prev> file: <log>. … folded, it is a complete record."

**Location:** `scripts/lib/run-log.sh:19-23`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the replacement, the once-per-test dedupe and the pass-through when `<prev>` is missing. "complete record" holds only when `<prev>` has a result for every skipped test. When it does not, the unresolved lines are left in place, and Claim 12 covers what the runner and report do with them.

```bash
# scripts/lib/run-log.sh:26-43
  if [[ ! -f "$prev" ]]; then
    cat -- "$log"
    return
  fi
  …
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

bats can write one test's status-filtered line twice: once at `:267`, and again from the carry loop at `:271-274`. The `shown` set prints the result once. E1 test 33, "--resume of a killed resume finishes the run with every earlier result kept", exercises a two-level chain and passes.

**Evidence:** `scripts/lib/run-log.sh:24-44`, `/usr/libexec/bats-core/bats-exec-suite:262-274`, `/home/node/.claude/jobs/34c110b8/tmp/cfc5-r3/logs/gate-run-tests.out`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 8: "FILENAME, not NR == FNR, tells the files apart: a --failed or --resume run that skipped nothing and ended no test leaves an empty log; with that as <prev> NR == FNR would hold for every line of <log>."

**Location:** `scripts/lib/run-log.sh:30-32`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers bats creating an empty log for a filtered run with nothing to skip, and the awk reasoning. Does not cover a plain (unfiltered) run killed before any test ends, which leaves no file at all.

The carry loop's redirection `done >>"$BATS_RUNLOG_FILE"` (`bats-exec-suite:274`) opens the file even when the loop runs zero times. In E10, `bats --count --filter-status failed ./a.bats` (nothing skipped, no test run) left `2026-12-08 23:08:00 UTC.log: 0 bytes`. With an empty first file, awk's NR and FNR are equal for every line of the second file, which is the stated hazard. E1 test 40 (the empty previous log case) passes.

**Evidence:** `scripts/lib/run-log.sh:30-43`, `/usr/libexec/bats-core/bats-exec-suite:271-274`, `/home/node/.claude/jobs/34c110b8/tmp/cfc5-r3/logs/emptylog.out`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 9: "run_log_results <log> <prev> <last-run>: one line per test of the files <last-run> lists, "<state>\t<file>\t<encoded name>", from <log> folded over <prev>; the last line wins for a test written twice. Its line count is the number of tests the run recorded. The runner and the report both read a run's results through it."

**Location:** `scripts/lib/run-log.sh:46-51`
**Type:** Behavioral / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the format, the last-wins key on file+name, the filter to last-run's files, and both callers. Does not establish that the line count equals bats' own count after a suite edit (documented separately, override row architecture F3).

```bash
# scripts/lib/run-log.sh:54-59
  run_log_folded "$log" "$prev" |
    sed -nE 's/^(passed|failed|status-filtered [a-z]+) (.*)$/\1\t\2/p' |
    awk -F'\t' 'FILENAME == ARGV[1] { want[$0] = 1; next }
                ($2 in want) { r[$2 "\t" $3] = $1 }
                END { for (k in r) print r[k] "\t" k }' <(run_log_files "$last_run") - |
    sort -t$'\t' -k2,2 -k3,3
```

Callers: `results="$(run_log_results "$RUN_LOG_DIR/$last_log" "$RUN_LOG_DIR/$prev_log" "$LAST_RUN")"` at `scripts/run-tests.sh:312` and `scripts/test-run-report.sh:64`.

**Evidence:** `scripts/lib/run-log.sh:52-60`, `scripts/run-tests.sh:312`, `scripts/test-run-report.sh:64`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 10: ".bats/last-run, written before each recorded run: "expected=<bats --count>", "prev-log=<newest log then>", then one selected file per line. <key> is a literal (it is put in a sed script)."

**Location:** `scripts/lib/run-log.sh:62-64`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the writer's format and the reader's sed use of `<key>`. Does not cover a last-run written by an older runner version.

Writer: `echo "expected=$expected"`, `echo "prev-log=$(newest_log)"`, `printf '%s\n' "${files[@]}"`, inside `if [[ "$recording" == true ]]`, just before `exec bats` (`scripts/run-tests.sh:521-530`). Reader: `run_log_field() { sed -n "s/^$2=//p" "$1"; }` (`scripts/lib/run-log.sh:65`). The key is spliced into the sed script, so the "literal" caveat is accurate.

**Evidence:** `scripts/run-tests.sh:521-531`, `scripts/lib/run-log.sh:65-66`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 11: "run_log_verdict <results> <expected>: the one rule runner and report apply."

**Location:** `scripts/lib/run-log.sh:68`
**Type:** Architectural / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the seven log states the brief named: the report's label, counts and Next line, the runner's `--failed` and its `--resume`, each run from the same state. Does not cover a run still in progress, where the report's Next line comes from the lock and not the verdict, by design (`scripts/test-run-report.sh:137`).

Runner: `verdict="$(run_log_verdict "$results" "$expected")"` (`scripts/run-tests.sh:313`). Report: `next="$(run_log_verdict "$results" "$expected")"` (`scripts/test-run-report.sh:74`). What E2 produced (quoted from `$S/logs/probe-states-v2.out`):

| State | Report label / Next | `--failed` | `--resume` |
|---|---|---|---|
| partial (beta's line dropped) | `(stopped before its end, or a setup_file failed)` / `Next: scripts/run-tests.sh --resume …` | exit 1, `recorded 2 of 3 … Run --resume to finish a run that was stopped` | exit 0, `1..1`, `ok 1 beta one` |
| unresolved, count matches | `(ended)`, `2 skipped by --resume with no earlier result, 0 without a result` / `Next: run the full selection again. 2 test(s)…` | exit 1, `holds 2 test(s) … in no remaining log` | exit 1, same message |
| short and unresolved | `(stopped before its end, or a setup_file failed)` / `Next: run the full selection again. 1 test(s)…` | exit 1, `holds 1 test(s)` | exit 1, `holds 1 test(s)` |
| complete with failures | `(ended)` / `Next: scripts/run-tests.sh --failed re-runs the 1 failed tests.` | exit 1, `1..1`, `not ok 1 alpha flaky` | exit 0, `recorded all 3 tests; nothing to resume` |
| all passed | `(ended)` / `Every test passed.` | exit 0, `no failed tests … nothing to re-run` | exit 0, `nothing to resume` |
| setup_file failure (real bats run) | `(stopped before its end, or a setup_file failed)`, `2 without a result` / `Next: … --resume … If a resume adds no result, a setup_file failed …` | exit 1, `recorded 2 of 4 … or a setup_file failed` | exit 1, `1..2`, `not ok 1 setup_file failed`; report afterwards: still `Recorded 2 of 4` |
| expected=08 | `(stopped before its end, or a setup_file failed)`, `Recorded 3 of 08`, no "without a result" clause / `Next: … --resume` | exit 1, `recorded 3 of 08 tests` | exit 0, `1..0`; afterwards last-run holds `expected=3` and the report says `(ended)` / `--failed` |

All three agree in every state. The setup_file row shows a resume adding no result, as the report's Next line warns. For expected=08 there is no bash octal error: `--resume` runs nothing and writes a decimal count, so the state heals itself.

**Evidence:** `scripts/lib/run-log.sh:68-80`, `scripts/run-tests.sh:312-351`, `scripts/test-run-report.sh:64-84,136-147`, `/home/node/.claude/jobs/34c110b8/tmp/cfc5-r3/logs/probe-states-v2.out`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 12: "unresolved: a skipped test's earlier result is gone; bats carries the line into every later resume, so only a full run helps."

**Location:** `scripts/lib/run-log.sh:69-70`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the test order (unresolved before the count), bats' carry-over of `status-filtered missed` lines under `--filter-status missed`, and the result that a short, unresolved log cannot be finished by `--resume`. Does not cover unresolved `status-filtered failed` lines, which this branch does not treat as unresolved (Claim 22).

```bash
# scripts/lib/run-log.sh:77-79
  if grep -q $'^status-filtered missed\t' <<< "$1"; then echo unresolved
  elif [[ ! "$2" =~ $RUN_LOG_COUNT_RE || "$n" -ne "$2" ]]; then echo partial
  else echo complete; fi
```

Carry-over: a test in `last_filtered_tests` fails the run condition `bats_filter_test_by_status "$line" && ! bats_binary_search "$line" last_filtered_tests` (`bats-exec-suite:263`), and is written again by `:271-274`. So `--resume` never runs it, and the line moves into each new log. A plain run passes no `--filter-status`, so it skips this block (`:204`). E2's short-and-unresolved state gives the full-run advice from all three tools (Claim 11). E3: with the old order, the new test fails at its report assertion, and the report says `Next: scripts/run-tests.sh --resume …`.

**Evidence:** `scripts/lib/run-log.sh:74-80`, `/usr/libexec/bats-core/bats-exec-suite:204-274`, `/home/node/.claude/jobs/34c110b8/tmp/cfc5-r3/logs/mutation-old-order.out`, `/home/node/.claude/jobs/34c110b8/tmp/cfc5-r3/logs/probe-states-v2.out`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 13: "partial: results do not match the count: a stopped run, or a failed setup_file no resume fills in. complete: otherwise."

**Location:** `scripts/lib/run-log.sh:70-72`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the count test and both named causes, including the claim that a resume adds no result after a setup_file failure. The cause list is not exhaustive: an invalid or "?" count also gives partial, and that case is covered by "do not match the count". In bats 1.8.2 a file that does not parse is reported as a setup_file failure (E11).

E2's setup_file state: the resume ran `not ok 1 setup_file failed`, and the report afterwards still said `Recorded 2 of 4`. E11: a file with a bash syntax error ran as `not ok 2 setup_file failed`, followed by `# p repo/test/b.bats: line 3: syntax error near unexpected token 'then'`. The log got no line for its test, and the report called the run partial.

**Evidence:** `scripts/lib/run-log.sh:78-79`, `/home/node/.claude/jobs/34c110b8/tmp/cfc5-r3/logs/probe-states-v2.out`, `/home/node/.claude/jobs/34c110b8/tmp/cfc5-r3/logs/parse-probe.out`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 14: "RUN_LOG_COUNT_RE: a count bash compares as decimal." / `RUN_LOG_COUNT_RE='^(0|[1-9][0-9]{0,17})$'`

**Location:** `scripts/lib/run-log.sh:72-73`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers rejection of leading zeros, empty, "?", padded, exponent and 19-digit values, and that every accepted value is below 2^63. Does not cover the separate `^[0-9]+$` check on a file's total at `scripts/test-run-report.sh:103`, which compares a count the script computes itself.

At most 18 digits means at most 999,999,999,999,999,999, which is below 9,223,372,036,854,775,807. E2's verdict table (n=3): `0`, `03`, `08`, `999999999999999999`, `1000000000000000000`, `9223372036854775807`, `''`, `?`, `' 3'`, `'3 '` and `1e3` each gave `partial`, and `3` gave `complete`, with no bash error output. Both uses (`scripts/lib/run-log.sh:78`, `scripts/test-run-report.sh:76,83`) put the regex test before any arithmetic.

**Evidence:** `scripts/lib/run-log.sh:73-79`, `scripts/test-run-report.sh:76-83`, `/home/node/.claude/jobs/34c110b8/tmp/cfc5-r3/logs/probe-states-v2.out`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 15: "The two test lines bats 1.8.2's preprocessor recognises, copied from bats-preprocess: `@test "name" {` (BATS_TEST_PATTERN) and `fn() { # @test` (BATS_TEST_PATTERN_COMMENT, unanchored as there)."

**Location:** `scripts/lib/run-log.sh:82-86`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers character-for-character equality with the installed `bats-preprocess`. Does not cover other bats versions.

bats: `BATS_TEST_PATTERN="^[[:blank:]]*@test[[:blank:]]+(.*[^[:blank:]])[[:blank:]]+\{(.*)\$"` and `BATS_TEST_PATTERN_COMMENT="[[:blank:]]*([^[:blank:]()]+)[[:blank:]]*\(?\)?[[:blank:]]+\{[[:blank:]]+#[[:blank:]]*@test[[:blank:]]*\$"` (`/usr/libexec/bats-core/bats-preprocess:34-35`). Inside double quotes, the `\$` is a literal `$`, which gives exactly the single-quoted strings at `scripts/lib/run-log.sh:85-86`. The comment pattern has no `^` in either place.

**Evidence:** `scripts/lib/run-log.sh:85-86`, `/usr/libexec/bats-core/bats-preprocess:34-35`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 16: "run_log_count <file>: how many tests bats would find in it." / "run_log_names … found and named as bats' preprocessor does (either test line, quotes around the name stripped, CRs dropped)"

**Location:** `scripts/lib/run-log.sh:88-89,118-121`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers count, encoded name and display name for all 138 `.bats` files in the tree, in C.UTF-8 and in C. Does not cover `BATS_TEST_FILTER` (the report never sets it) or files outside this repo.

E4 compared each file's `run_log_names` and `run_log_count` with `bats-preprocess` output: the `bats_test_function` list, and the `<enc>() { bats_test_begin "<name>"; ` prefix. Result: `LC_ALL=C.UTF-8 files=138 ours_total=2852 preprocess_total=2852 mismatches=0`, and the same for `LC_ALL=C`. The loop's per-line steps mirror bats': `line="${line//$'\r'/}"`, then `name="${BASH_REMATCH[1]#[\'\"]}"` and `name="${name%[\'\"]}"` (`scripts/lib/run-log.sh:125,129-130`; bats `:81,83-84`).

**Evidence:** `scripts/lib/run-log.sh:122-136`, `/usr/libexec/bats-core/bats-preprocess:78-90`, `/home/node/.claude/jobs/34c110b8/tmp/cfc5-r3/logs/names.out`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 17: "a copy of bats_encode_test_name in bats-preprocess. Encoding a known name and matching it is exact; decoding a log name is not: in a UTF-8 locale "!90" and "←" both encode as "-2190"."

**Location:** `scripts/lib/run-log.sh:91-94`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the copy and the collision in a UTF-8 locale (and its absence in C). Does not cover other multibyte locales.

Same logic as `bats_encode_test_name` (`bats-preprocess:4-32`). Only local variable names differ. E9 output: `C.UTF-8: !90=test_-2190 ←=test_-2190` and `C: !90=test_-2190 ←=test_-e2-86-90`. The "in a UTF-8 locale" qualifier is right: in C the arrow encodes byte by byte.

**Evidence:** `scripts/lib/run-log.sh:95-116`, `/usr/libexec/bats-core/bats-preprocess:4-32`, `/home/node/.claude/jobs/34c110b8/tmp/cfc5-r3/logs/encode.out`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 18: "--resume  Finish a stopped run: run only the tests of its files its log holds no result for (bats --filter-status missed). No category flag, FILE or --failed (exit 2)."

**Location:** `scripts/run-tests.sh:39-41`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the filter, the file source (last-run) and the three usage errors. Does not cover `--jobs` with `--resume`, which the help line does not mention and this pass did not run.

Usage checks: `if [[ "$failed_only" == true && "$resume" == true ]]; then … exit 2` and `if [[ "$resume" == true ]] && { [[ "$category_set" == true ]] || [[ ${#requested[@]} -gt 0 ]]; }; then … exit 2` (`scripts/run-tests.sh:187-196`). Files come from `done < <(run_log_files "$LAST_RUN")` (`:345`), and the filter from `:500`. E1 test 35 ("--resume with --failed, a category flag or FILE is a usage error") passes. E2's partial state ran only the missed test.

**Evidence:** `scripts/run-tests.sh:187-196,334-345,500`, `/home/node/.claude/jobs/34c110b8/tmp/cfc5-r3/logs/gate-run-tests.out`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 19: "Exit 1: no run or log of its own, a last-run file outside test/ or none left, or a lost earlier result (see "Resumed logs"); 0 when nothing is left."

**Location:** `scripts/run-tests.sh:41-43`
**Type:** Error-handling
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each listed case, all of which exit 1 as stated, and the exit 0 for a complete log. Does not make the list complete: other `--resume` paths also exit 1 and are not listed.

Each listed case, with its code:
- No run: `:290-292`, E1 test 34.
- No log of its own: `:296-299`.
- A file outside test/: `:340-343`, E1 test 38.
- None left: `:346-349`.
- A lost result: `:317-319`, E2.
- Nothing left (exit 0): `:328-330`, E2.

Unlisted `--resume` exits with status 1:
- Another run holds the lock: `echo "another run-tests.sh run is in progress in this checkout" >&2; exit 1` (`:274-276`).
- `.bats/` cannot be written, or flock is missing: `elif [[ "$failed_only" == true || "$resume" == true ]]; then echo "ERROR: $mode_flag: cannot write the run log …" >&2; exit 1` (`:279-281`).
- An untagged or badly tagged suite: `:384`, `:435-437`.
- Any failing resumed test, because the runner `exec`s bats. In E2, the "short and unresolved" copy resumed with `not ok 2 alpha flaky` and `[exit 1]`.

Precise version: "Exit 1 also when another run holds the lock, `.bats/` is not writable, or a resumed test fails."

**Evidence:** `scripts/run-tests.sh:271-351,384,435-437,536`, `/home/node/.claude/jobs/34c110b8/tmp/cfc5-r3/logs/probe-states-v2.out`
**Legibility-target:** for-author

---

## Claim 20: "A failed setup_file's tests stay without a result; a Ctrl-C'd run cannot resume (bats deletes its log). scripts/test-run-report.sh shows results so far and how to stop a stuck test or run."

**Location:** `scripts/run-tests.sh:43-46`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers bats writing no line for a failed setup_file's tests even across resumes, Ctrl-C deleting the log, and the report's stop advice. Does not cover a Ctrl-C that bats does not see, such as a signal the confinement wrapper intercepts.

Setup_file: see E2 (Claim 11, setup_file row). Ctrl-C: `bats-exec-suite:355-357` (Claim 1). Once the log is deleted, the newest log is the previous one, so `[[ "$last_log" == "$prev_log" ]]` sends `--resume` down its "no log of its own" exit (`scripts/run-tests.sh:296-299`). Stop advice: `scripts/test-run-report.sh:138`.

**Evidence:** `scripts/run-tests.sh:296-299`, `/usr/libexec/bats-core/bats-exec-suite:355-357`, `/home/node/.claude/jobs/34c110b8/tmp/cfc5-r3/logs/probe-states-v2.out`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 21: "Resumed logs: a test a --filter-status run skipped is a "status-filtered <filter>" line, with no result. Before --failed or --resume reads the newest log, the runner folds it: each such line becomes the test's result in the log that run filtered from (prev-log), itself folded before, while no log of the chain is removed (none is pruned)."

**Location:** `scripts/run-tests.sh:83-87`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the in-place fold and the "itself folded before" induction: the run that wrote the newest log was itself a `--failed`/`--resume` run, and it folded its own newest log before bats read it. Does not cover what happens to lines the fold cannot resolve (Claim 22).

```bash
# scripts/run-tests.sh:302-310
  if [[ -n "$prev_log" && -f "$RUN_LOG_DIR/$prev_log" ]] &&
     grep -q '^status-filtered ' "$RUN_LOG_DIR/$last_log"; then
    fold_tmp="$(mktemp "$REPO_ROOT/.bats/fold.XXXXXX")"
    trap 'rm -f -- "$fold_tmp"' EXIT
    run_log_folded "$RUN_LOG_DIR/$last_log" "$RUN_LOG_DIR/$prev_log" > "$fold_tmp"
    chmod --reference="$RUN_LOG_DIR/$last_log" -- "$fold_tmp"
    mv -f -- "$fold_tmp" "$RUN_LOG_DIR/$last_log"
    trap - EXIT
  fi
```

Only `--filter-status` runs write status-filtered lines (Claim 5), and every such run starts with this block. E1 tests 32 and 33 (a killed run, then a killed resume, then a resume, then `--failed`) pass.

**Evidence:** `scripts/run-tests.sh:286-312`, `/home/node/.claude/jobs/34c110b8/tmp/cfc5-r3/logs/gate-run-tests.out`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 22: "A line it cannot resolve may hide a failure, so --failed and --resume refuse that log (run_log_verdict)."

**Location:** `scripts/run-tests.sh:87-88`
**Type:** Behavioral / Error-handling
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers what happens to each kind of unresolved line. The refusal covers unresolved `status-filtered missed` lines only. An unresolved `status-filtered failed` line is accepted and treated as a pass.

`run_log_verdict` checks only `grep -q $'^status-filtered missed\t'` (`scripts/lib/run-log.sh:77`). E2 state 8 was a `--failed` run's log whose previous log had been removed, leaving `status-filtered failed test/alpha.bats	test_alpha_steady` unresolved. The report said `(ended)`, `Recorded 2 of 2 tests: 1 passed, 1 failed`. `--failed` ran (`1..1`), and `--resume` said `recorded all 2 tests; nothing to resume`. Neither refused. The code is right for that line kind: bats writes `status-filtered failed` only for a test it found in an earlier log's passed set (`bats_filter_test_by_status() { ! bats_binary_search "$1" "passed_tests"; }`, `bats-exec-suite:206-208`) or carried over from such a line. So that line cannot hide a failure, and the comment's general wording ("a line it cannot resolve") covers more than the code checks. Precise version: "An unresolved "status-filtered missed" line may hide a failure, so --failed and --resume refuse that log." The text this commit replaced said exactly that: "An unresolved "status-filtered missed" line may hide a failure" (8d2abc86's diff, removed line).

**Evidence:** `scripts/run-tests.sh:87-88`, `scripts/lib/run-log.sh:77`, `/usr/libexec/bats-core/bats-exec-suite:204-208,240-250`, `/home/node/.claude/jobs/34c110b8/tmp/cfc5-r3/logs/probe-states-v2.out`
**Legibility-target:** for-author

---

## Claim 23: "When .bats/ cannot be written (or flock is missing), the runner warns and runs without the lock or recording, and --failed exits 1."

**Location:** `scripts/run-tests.sh:93-95`
**Type:** Error-handling
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the unwritable `.bats/` or missing flock branch for plain runs, `--failed` and `--resume`. The line itself predates the branch. This branch added `--resume` to the exit-1 path without updating it.

```bash
# scripts/run-tests.sh:279-284
elif [[ "$failed_only" == true || "$resume" == true ]]; then
  echo "ERROR: $mode_flag: cannot write the run log under ${RUN_LOG_DIR#"$REPO_ROOT"/} (or flock is missing)" >&2
  exit 1
else
  echo "WARNING: cannot write … running without recording (--failed will not see this run)" >&2
fi
```

`--resume` also exits 1 here, and neither its help entry (Claim 19) nor this paragraph says so. Precise version: "…and --failed and --resume exit 1."

**Evidence:** `scripts/run-tests.sh:93-95,271-284`
**Legibility-target:** for-author

---

## Claim 24: "--failed needs a complete run, --resume an incomplete one; both read the log bats' --filter-status will read, folded first ("Resumed logs")."

**Location:** `scripts/run-tests.sh:286-287`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the verdict gates of both modes and the log they read. Does not cover a newest log that an unrelated bats run (outside the runner) wrote between the check and `exec`. The lock rules that out for runner runs only.

`--failed` exits on `partial` (`:322-325`), and `--resume` exits 0 on `complete` (`:328-331`). Both read `last_log="$(newest_log)"` (`:289`), which is the same pick bats makes (Claim 6). E2's table (Claim 11) shows each gate.

**Evidence:** `scripts/run-tests.sh:286-331`, `/home/node/.claude/jobs/34c110b8/tmp/cfc5-r3/logs/probe-states-v2.out`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 25: "The temp file sits outside the log directory (bats takes its first name as the previous log), is removed if the fold fails, and gets the log's mode."

**Location:** `scripts/run-tests.sh:300-301`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers placement, the EXIT-trap removal under `set -e` and the mode copy. Does not cover a SIGKILL during the fold, which no trap catches.

See the block quoted in Claim 21 (`:304-309`). `set -euo pipefail` (`:134`) makes a failing `run_log_folded` exit the script, and `trap 'rm -f -- "$fold_tmp"' EXIT` then removes the file. `chmod --reference` copies the log's mode.

**Evidence:** `scripts/run-tests.sh:134,300-310`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 26: "The same results and verdict the report reads (lib/run-log.sh)."

**Location:** `scripts/run-tests.sh:311`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the shared calls. Does not mean the runner and report always see byte-identical input: the runner folds in place first, and the report folds in memory. Because the fold resolves each line from the same prev-log, the result is the same either way.

Runner: `results="$(run_log_results …)"` and `verdict="$(run_log_verdict "$results" "$expected")"` (`:312-313`). Report: `:64,74`, with the same arguments.

**Evidence:** `scripts/run-tests.sh:311-313`, `scripts/test-run-report.sh:63-74`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 27: "Each must still pass the FILE check: a checkout copied with its .bats/ would otherwise run the original's suites as its own."

**Location:** `scripts/run-tests.sh:332-333`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the refusal of a last-run entry that resolves outside this checkout's test/. Does not cover a removed file, which is left out with a warning (`:336-339`, E1 test 36).

`path="$(test_file_path "$file")" || { echo "--resume: .bats/last-run names a file this checkout does not run; …" >&2; exit 1; }` (`:340-343`). `test_file_path` refuses `"$path" != "$(realpath -e -- "$TEST_DIR")"/*` (`:235-238`). E1 test 38 ("--resume refuses a .bats/last-run that names a file outside test/") passes.

**Evidence:** `scripts/run-tests.sh:223-240,332-345`, `/home/node/.claude/jobs/34c110b8/tmp/cfc5-r3/logs/gate-run-tests.out`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 28: "run_log_results lines are "<state>\t<absolute file>\t<test id>"."

**Location:** `scripts/run-tests.sh:464`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the field order `--failed`'s file selection relies on. Does not cover the older surrounding comment at `:458-462`, which this branch did not change.

`failed_files="$(awk -F'\t' '$1 == "failed" { print $2 }' <<< "$results" | sort -u)"` (`:465`) matches the emitter's `print r[k] "\t" k`, where `k` is `$2 "\t" $3` (`scripts/lib/run-log.sh:57-58`).

**Evidence:** `scripts/run-tests.sh:463-478`, `scripts/lib/run-log.sh:57-58`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 29: "Report the results so far of the last scripts/run-tests.sh run … while it is still running, after it finished, or after it was stopped partway … It prints how many tests have a result and how many failed, which files are complete, partway or not started, each failed test's name, and what comes next, by the runner's own rule (run_log_verdict in lib/run-log.sh)."

**Location:** `scripts/test-run-report.sh:2-4,9-11`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the printed sections and the verdict-driven Next line. Does not cover the running state's Next line, which comes from the lock (Claim 37) by design.

Sections: `echo "Run log: …"` (`:80`), counts (`:81-84`), `Files: …` (`:109`), `Failed (…)` (`:119-134`) and Next (`:136-147`). E2 and E1 tests 32-41 print each section. The decoded failed-test names (`test/alpha.bats: alpha flaky`) appear in E2.

**Evidence:** `scripts/test-run-report.sh:63-147`, `/home/node/.claude/jobs/34c110b8/tmp/cfc5-r3/logs/probe-states-v2.out`, `/home/node/.claude/jobs/34c110b8/tmp/cfc5-r3/logs/gate-run-tests.out`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 30: "It reads .bats/last-run and the last two run logs and writes nothing."

**Location:** `scripts/test-run-report.sh:12`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers that no file is written or created. "The last two run logs" means the newest log plus the one last-run names as `prev-log`, which is normally the second newest. When the run started in the same second as the one before, the two are the same and the report stops early (`:54`).

Reads: `run_log_newest`, `run_log_field … prev-log`, `run_log_files` and `run_log_results` on those two logs (`:42-45,64`), and each selected `.bats` file for totals and names (`:99,129`). The only file operation besides reading is `flock -n "$RUN_LOCK" true`, guarded by `[[ -f "$RUN_LOCK" ]]` (`:49-50`), so flock never creates the lock file. No redirection writes a file.

**Evidence:** `scripts/test-run-report.sh:42-64,99,129`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 31: "It tries the run lock for an instant, so a run started then can fail to lock."

**Location:** `scripts/test-run-report.sh:12-13`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the race between the report's probe and the runner's non-blocking lock. Does not cover how often it happens (override row security F4).

Report: `! flock -n "$RUN_LOCK" true` (`:50`). Runner: `if ! flock -n 9; then echo "another run-tests.sh run is in progress in this checkout" >&2; exit 1` (`scripts/run-tests.sh:274-276`).

**Evidence:** `scripts/test-run-report.sh:47-52`, `scripts/run-tests.sh:272-278`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 32: "A file's total is counted from the file as it is now, as bats' preprocessor finds tests, running no bats and no test code; after an edit it can differ from the run's. A failed name no longer in its file shows in bats' encoding."

**Location:** `scripts/test-run-report.sh:14-16`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the pure-bash count and the encoded-name fallback. Does not cover a file renamed since the run, which shows `?` (`:98-99`).

`[[ -f "$f" ]] && total="$(run_log_count "$f")"` (`:99`). `run_log_count` is a bash read loop (Claim 16, E4: equal to bats-preprocess for all 2852 tests). Fallback: `${name_of["$f"$'\t'"$id"]:-$id}` (`:132`).

**Evidence:** `scripts/test-run-report.sh:95-108,123-133`, `/home/node/.claude/jobs/34c110b8/tmp/cfc5-r3/logs/names.out`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 33: "Exit status: 0 when a report or a one-line state was printed, 1 when .bats/last-run is missing, 2 for a bad argument."

**Location:** `scripts/test-run-report.sh:18-19`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three documented statuses and `--help` (exit 0). Does not cover `set -e` failures from an unreadable file, which the header does not promise to handle.

`*) echo "Usage: $0" >&2; exit 2 ;;` (`:31`). E11's `--bogus` gave `[exit 2]`. Missing last-run is `exit 1` (`:37-40`), checked in E1 test 34. One-line states are `exit 0` (`:60`). Every report in E2 ended `[exit 0]`.

**Evidence:** `scripts/test-run-report.sh:28-40,54-61`, `/home/node/.claude/jobs/34c110b8/tmp/cfc5-r3/logs/parse-probe.out`, `/home/node/.claude/jobs/34c110b8/tmp/cfc5-r3/logs/probe-states-v2.out`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 34: "The last run left no log of its own: it was stopped before any test ended, a Ctrl-C deleted it, or it started in the same second as the run before."

**Location:** `scripts/test-run-report.sh:58`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the three causes of `last_log` being empty or equal to `prev_log`. Does not cover a log deleted by hand, which the message does not list.

A plain run names its log by the second (`BATS_RUNLOG_DATE=$(date -u '+%Y-%m-%d %H:%M:%S UTC')`, `bats-exec-suite:198`), so a run in the same second appends to the previous log. A filtered run writes `"${BATS_RUNLOG_DATE}-$count.log"` (`:229-231`), which `ls -1r` ranks below it. Either way the newest name equals `prev-log`. Ctrl-C: `:355-357`. A plain run killed before any test ended writes no line, so it creates no file.

**Evidence:** `scripts/test-run-report.sh:54-61`, `/usr/libexec/bats-core/bats-exec-suite:196-199,227-231,355-357`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 35: The report's counts: "passed" includes `status-filtered failed`; "skipped by --resume with no earlier result" counts only `status-filtered missed`; "without a result" is expected minus recorded.

**Location:** `scripts/test-run-report.sh:69-71,81-83`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three counts in the states E2 built. Does not establish that a `status-filtered failed` line could never stand for a failure in some bats version other than 1.8.2.

```bash
# scripts/test-run-report.sh:69-71
passed="$(count_state '^(passed|status-filtered failed)$')"
failed="$(count_state '^failed$')"
unresolved="$(count_state '^status-filtered missed$')"
```

Counting a `status-filtered failed` line as a pass matches bats, which writes it only for a test in an earlier log's passed set (`bats-exec-suite:206-208`). E2 state 8 shows that state as `1 passed, 1 failed`. E2's unresolved state: `Recorded 3 of 3 tests: 1 passed, 0 failed, 2 skipped by --resume with no earlier result, 0 without a result`. Unresolved lines count as recorded, not as "without a result". The short-and-unresolved state: `1 skipped by --resume with no earlier result, 2 without a result`. Only `--resume` writes `status-filtered missed`, because `bats_args+=(--filter-status missed)` is added only for it (`scripts/run-tests.sh:500`), so the label is accurate.

**Evidence:** `scripts/test-run-report.sh:66-84`, `scripts/run-tests.sh:499-500`, `/usr/libexec/bats-core/bats-exec-suite:204-218`, `/home/node/.claude/jobs/34c110b8/tmp/cfc5-r3/logs/probe-states-v2.out`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 36: "The runner's verdict decides what is next; the count, the label." and the label "(stopped before its end, or a setup_file failed)"

**Location:** `scripts/test-run-report.sh:73-78`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the label being based on the count only, and both causes it names. Does not cover a hand-edited count (expected=08), where the label is printed for a run that ended. The runner never writes such a value (`bats --count` prints decimal).

`verdict=ended` / `[[ "$expected" =~ $RUN_LOG_COUNT_RE && "$recorded" -eq "$expected" ]] || verdict="stopped before its end, or a setup_file failed"` / `[[ "$state" == running ]] && verdict="in progress"` (`:75-78`). E2: the unresolved full-count log is labelled `(ended)` and advised a full run, and the short-and-unresolved log is labelled `(stopped …)` and given the same advice, so the Next line follows the verdict and the label follows the count. In bats 1.8.2 a file that does not parse is itself reported as `setup_file failed` (E11), so the two causes cover it.

**Evidence:** `scripts/test-run-report.sh:73-80`, `/home/node/.claude/jobs/34c110b8/tmp/cfc5-r3/logs/probe-states-v2.out`, `/home/node/.claude/jobs/34c110b8/tmp/cfc5-r3/logs/parse-probe.out`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 37: "To end a stuck test, kill that test's own process (the leaf under bats-exec-test in ps -ef --forest); bats ends the test and goes on, recording it as the test returns (usually failed)."

**Location:** `scripts/test-run-report.sh:138` (same advice: `docs/working/questions.md:166`)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the run going on and recording the test's own result. The "usually failed" hedge is borne out only for tests whose own status follows the killed command. A test that ignores that status is recorded as passed.

E12 scenario A: after the k2 leaf (`sleep`) was killed, `A: run went on to k3`, and the log held `passed test/k.bats	test_k2`. The fixture's bare `wait` returns 0 whatever the child's status, so the result reflects the test's own status, as stated ("as the test returns"). A hung test whose last command is the killed process exits non-zero and fails.

**Evidence:** `scripts/test-run-report.sh:137-138`, `/home/node/.claude/jobs/34c110b8/tmp/cfc5-r3/logs/kill2.out`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 38: "a TERM to the bats process alone leaves the run and its lock alive."

**Location:** `scripts/test-run-report.sh:138` (same claim: `docs/working/questions.md:166`, and "a TERM to bats alone would leave the run and its lock" at `test/scripts/run-tests.bats:539-540`)
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers what remains after a TERM to the exec'd bats process: the lock and the process group stay, and the run stops making progress. Does not cover a TERM sent while bats is between tests, or under the confinement wrapper.

E12 scenario B, a TERM to the bats pid (`bash /usr/libexec/bats-core/bats …`) during k2's 12 s sleep:

- From t+1 s to t+20 s: `bats gone, lock held, procs 7, leaf2 no`.
- k2's sleep ended at about t+12 s, yet k3 never started and k2's result was never written. The log held only `passed test/k.bats	test_k1`.
- bats' temp files were gone: `bats-exec-suite: line 368: bats-run-…/suite.out: No such file or directory`.

The group stayed until the group TERM. The earlier combined probe (`kill.out`) shows the same thing: after a TERM to bats, a leaf kill gave `not ok 2 k2` in the output, with no log line and no k3. So the lock and the processes stay alive, but the run no longer runs or records tests. Precise version: "a TERM to the bats process alone leaves its processes and the lock behind, and the run records nothing more." The advice built on it, to TERM the group, is unaffected (Claim 39).

**Evidence:** `scripts/test-run-report.sh:138`, `docs/working/questions.md:166`, `test/scripts/run-tests.bats:536-540`, `/home/node/.claude/jobs/34c110b8/tmp/cfc5-r3/logs/kill2.out`, `/home/node/.claude/jobs/34c110b8/tmp/cfc5-r3/logs/kill.out`
**Legibility-target:** for-author

---

## Claim 39: "To stop the run, TERM its process group: kill -TERM -- -<pgid> (ps -o pgid= -p <bats pid>) … Not Ctrl-C, which makes bats delete this log. Then scripts/run-tests.sh --resume, under the same wrapper as the run."

**Location:** `scripts/test-run-report.sh:138`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the group TERM ending every process and freeing the lock, the log surviving it, and Ctrl-C deletion. Does not cover the pgid lookup inside `confine-tests.sh`'s namespace.

E12 scenario A: `kill -TERM -- -"$PG"` gave `A: procs in group: 0` and `A: lock free`, and the log kept `passed … test_k1` and `passed … test_k2`. E1 tests 32 and 33 then resume from such a log. Ctrl-C: Claim 1.

**Evidence:** `scripts/test-run-report.sh:138`, `/home/node/.claude/jobs/34c110b8/tmp/cfc5-r3/logs/kill2.out`, `/home/node/.claude/jobs/34c110b8/tmp/cfc5-r3/logs/gate-run-tests.out`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 40: "Next: scripts/run-tests.sh --resume runs the tests without a result (…). If a resume adds no result, a setup_file failed or a file did not parse: the run's output names it."

**Location:** `scripts/test-run-report.sh:140`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both causes and that bats' output names them. Does not cover a resume that adds no result because the selected files were all report-gated, which runs nothing and prints its NOT RUN list instead.

E2's setup_file row: the resume printed `not ok 1 setup_file failed` / `# (from function 'setup_file' in test file … sf.bats, line 3)` and added no result. E11, a parse error: `not ok 2 setup_file failed` / `# … b.bats: line 3: syntax error near unexpected token 'then'`.

**Evidence:** `scripts/test-run-report.sh:139-140`, `/home/node/.claude/jobs/34c110b8/tmp/cfc5-r3/logs/probe-states-v2.out`, `/home/node/.claude/jobs/34c110b8/tmp/cfc5-r3/logs/parse-probe.out`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 41: "Next: run the full selection again. $unresolved test(s) a --resume skipped have no earlier result (a log of the chain is gone), so --failed and --resume refuse this log."

**Location:** `scripts/test-run-report.sh:142`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the count printed and both refusals, in the full-count and the short unresolved states. Does not cover unresolved `status-filtered failed` lines, which do not reach this branch (Claim 22).

E2: the report said `2 test(s)` (full count) and `1 test(s)` (short), and `--failed` and `--resume` each exited 1 with `holds 2 test(s)` and `holds 1 test(s)`.

**Evidence:** `scripts/test-run-report.sh:141-142`, `/home/node/.claude/jobs/34c110b8/tmp/cfc5-r3/logs/probe-states-v2.out`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 42: "The TERM goes to timeout, which passes it to the whole process group"

**Location:** `test/scripts/run-tests.bats:536-540`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers GNU `timeout` (no `--foreground`) relaying the TERM so that bats' children end and the lock frees. The comment's parenthetical about a TERM to bats alone is verdicted in Claim 38.

`kill_hung_run` checks `[ "$rc" -eq 143 ]` and then `wait_unlocked` (`:553-554`). It is used by E1 tests 32, 33, 36 and 39, which all pass, so the lock freed after the TERM to timeout.

**Evidence:** `test/scripts/run-tests.bats:536-556`, `/home/node/.claude/jobs/34c110b8/tmp/cfc5-r3/logs/gate-run-tests.out`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 43: Renamed tests: "--failed, --resume and the report agree on a resumed log whose earlier results are gone" and "a resume whose previous log is empty (a --failed run that skipped nothing and ended no test) is counted in full"

**Location:** `test/scripts/run-tests.bats:717,741`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the titles against their bodies, and both tests passing. In the second test, the empty log is planted by hand (`: > …`) and does not come from a real `--failed` run. E10 shows bats creating such a file.

The first test checks all three tools on one log: `--failed` (`holds 3 test(s)`), `--resume` (`holds 3 test(s)`), and the report (`(ended)` plus `Next: run the full selection again. 3 test(s)`), so "agree" fits. The second plants an empty newest log with `prev-log` set to the full run, then asserts `1..2` and `Recorded 2 of 2`. E1: `ok 39` and `ok 40`.

**Evidence:** `test/scripts/run-tests.bats:717-760`, `/home/node/.claude/jobs/34c110b8/tmp/cfc5-r3/logs/gate-run-tests.out`, `/home/node/.claude/jobs/34c110b8/tmp/cfc5-r3/logs/emptylog.out`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 44: "a log both short and with a lost earlier result gets a full run, not a --resume" / "A resume's log that skipped gamma (whose result is in no remaining log) and was stopped before beta ended."

**Location:** `test/scripts/run-tests.bats:762-781`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the fixture matching its comment, the assertions matching the title, a pass at HEAD and a fail under the old order. The `--failed` leg asserts only status 1, not which refusal message it prints.

The fixture is built by `sed -n '/gamma/s/^passed /status-filtered missed /p'` from the full log, followed by `rm` of that log and `prev-log` pointed at it. That leaves only gamma's line, so beta has no result, which matches the comment. The assertions are: the report label `(stopped …)` together with `Next: run the full selection again. 1 test(s)`; `--resume` exits 1 with `holds 1 test(s)` and no `1..1`; `--failed` exits 1. E1 `ok 41`. E3, old order: `not ok 1 …` at line 775, the report assertion, because the report advised `--resume`.

**Evidence:** `test/scripts/run-tests.bats:762-781`, `/home/node/.claude/jobs/34c110b8/tmp/cfc5-r3/logs/mutation-old-order.out`, `/home/node/.claude/jobs/34c110b8/tmp/cfc5-r3/logs/gate-run-tests.out`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 45: "A18: run_log_verdict now tests for an unresolved "status-filtered missed" line before the count. … The report, --failed and --resume now all ask for a full run from the start. New test; with the old order it fails."

**Location:** commit 8d2abc86 message body (A18 bullet)
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the order change, the agreement of the three tools, and the mutation result. Does not cover mutations other than swapping the two branches.

See Claims 12 and 44. The commit's diff swaps the two branches (`-  if [[ ! "$2" =~ ^[0-9]+$ || …]]; then echo partial` / `+  if grep -q $'^status-filtered missed\t' …; then echo unresolved`). E3 reproduces the mutant failing.

**Evidence:** `scripts/lib/run-log.sh:77-79`, `/home/node/.claude/jobs/34c110b8/tmp/cfc5-r3/logs/mutation-old-order.out`, `/home/node/.claude/jobs/34c110b8/tmp/cfc5-r3/logs/probe-states-v2.out`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 46: "Gate, each suite alone, its own plan line: run-tests.bats 1..41, eval-helpers-gating.bats 1..7, health-check.bats 1..40, fast suite 1..2435 (0 not ok in each)"

**Location:** commit 8d2abc86 message body (Gate paragraph)
**Type:** Configuration / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the four plan lines and 0 `not ok` at 824f2d66, whose code equals 8d2abc86's (824f2d66 changes only `docs/reviews/`). Does not cover the author's own run, which was on their checkout.

E1: `1..41 ok=41 notok=0`, `1..7 ok=7 notok=0`, `1..40 ok=40 notok=0`. E5: there are 125 fast files holding 2470 tests, and report gating removes 2, leaving `count=2435`. E6: `1..2435` with 2434 ok. The one `not ok 1180` came from this clone lacking a local `main` branch (`fatal: Not a valid object name refs/heads/main`, convention-migrations.bats:47). After `git branch main origin/main`, that file ran `1..15` with 0 not ok. A real checkout has `refs/heads/main`. This matches the logged pattern "the fast suite holds 2435" (hallucination-patterns.md); the earlier 2481 figure is now corrected.

**Evidence:** `/home/node/.claude/jobs/34c110b8/tmp/cfc5-r3/logs/gate-run-tests.out`, `/home/node/.claude/jobs/34c110b8/tmp/cfc5-r3/logs/gate-eval-helpers-gating.out`, `/home/node/.claude/jobs/34c110b8/tmp/cfc5-r3/logs/gate-health-check.out`, `/home/node/.claude/jobs/34c110b8/tmp/cfc5-r3/logs/counts.txt`, `/home/node/.claude/jobs/34c110b8/tmp/cfc5-r3/logs/fast-suite.out`, `/home/node/.claude/jobs/34c110b8/tmp/cfc5-r3/logs/fast-rerun-convention-migrations.out`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 47: "Names and counts match bats-preprocess for all 2852 tests (C.UTF-8 and C)."

**Location:** commit 8d2abc86 message body (Gate paragraph)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all 138 `.bats` files at HEAD in both locales: count, encoded name and display name. Does not cover the author's own comparison method.

E4: `files=138 ours_total=2852 preprocess_total=2852 mismatches=0` in each locale. E5: `bats --count` over all files is `total=2852`.

**Evidence:** `/home/node/.claude/jobs/34c110b8/tmp/cfc5-r3/logs/names.out`, `/home/node/.claude/jobs/34c110b8/tmp/cfc5-r3/logs/counts.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 48: "Size: 731 changed code lines against the owner's ~720 waiver (Q-438)."

**Location:** commit 8d2abc86 message body (Size paragraph)
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers step 1a's count at 8d2abc86 and at HEAD, and the waiver figure. Does not decide whether 731 is within "~720", which is the owner's call.

E8: `8d2abc86: 731` and `HEAD: 731`. Per file outside `docs/`: 2+136+171+147+273+2. The answer in the diff reads "raised to ~720 after the fix round (702 lines)" (`docs/working/questions-archive.md`, Q-438 answer line).

**Evidence:** `/home/node/.claude/jobs/34c110b8/tmp/cfc5-r3/logs/size.out`, `docs/working/questions-archive.md:13312`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 49: "shellcheck and hermeticity-lint pass."

**Location:** commit 8d2abc86 message body (Gate paragraph)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers shellcheck on the three changed scripts and the repo-wide hermeticity lint at HEAD. Does not cover shellcheck on the changed `.bats` files, which the claim does not name.

E7: `shellcheck exit=0`. The lint printed `hermeticity-lint: 139 test file(s) checked, no unstubbed network spawns.` and gave `lint exit=0`.

**Evidence:** `/home/node/.claude/jobs/34c110b8/tmp/cfc5-r3/logs/lint.out`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 50: "A20: counts are checked with RUN_LOG_COUNT_RE, ^(0|[1-9][0-9]{0,17})$, so no leading zero (read as octal) or overflowing value passes."

**Location:** commit 8d2abc86 message body (A20 bullet)
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both uses of `expected` in arithmetic (the verdict and the report's label and "without a result"). Does not cover the report's per-file `total`, which uses `^[0-9]+$` on a value the script counts itself (`scripts/test-run-report.sh:103`).

See Claim 14. Without the regex, `08` would be an invalid octal number in `-ne`. With it, E2's expected=08 state gives `partial` and no bash error, and `$((expected - recorded))` is skipped (`Recorded 3 of 08 tests: 2 passed, 1 failed`, with no "without a result" clause).

**Evidence:** `scripts/lib/run-log.sh:73-79`, `scripts/test-run-report.sh:76,83`, `/home/node/.claude/jobs/34c110b8/tmp/cfc5-r3/logs/probe-states-v2.out`
**Legibility-target:** for-orchestrator-synthesis

---

## Claims Requiring Attention

### Incorrect
(none)

### Stale
(none)

### Mostly Accurate
- **Claim 19** (`scripts/run-tests.sh:41-43`): the `--resume` exit-1 list leaves out a held lock, an unwritable `.bats/` or missing flock, and a failing resumed test (bats' own exit 1).
- **Claim 22** (`scripts/run-tests.sh:87-88`): "A line it cannot resolve … refuse that log" is too broad. Only unresolved `status-filtered missed` lines are refused, and an unresolved `status-filtered failed` line is accepted as a pass, which is right. It should say "An unresolved "status-filtered missed" line", as the text before this commit did.
- **Claim 23** (`scripts/run-tests.sh:93-95`): "and --failed exits 1" should be "--failed and --resume exit 1". `:279` exits 1 for both.
- **Claim 38** (`scripts/test-run-report.sh:138`, `docs/working/questions.md:166`, `test/scripts/run-tests.bats:539-540`): after a TERM to bats alone, the processes and the lock stay, but the run records nothing more. "Leaves the run … alive" overstates it. The advice to TERM the group stands.

### Unverifiable
- **Claim 2** (`docs/working/questions.md:172`): host-run figures (1,200 of 2,807 tests, 23 failures, a 15-minute stall). Checking them needs the host's run logs.
- **Claim 3** (`guides/test-hermeticity.md:144`): "A full confined run takes hours". Checking it needs a timed confined run on the host. There is no bwrap or `unshare -rn` here.

## Goal-Alignment Note
- Success criterion (restated verbatim): A markdown report saved to /workspace/.worktrees/wt-test-run-resume/docs/reviews/code-fact-check-report-r3.md, structured per the code-fact-check skill, with `Commit: 824f2d66` as its first line.
- Answered: yes. All six focus areas were checked, five of them by execution: the seven-state agreement table, the comments, the report counts, the guide paragraph, the 8d2abc86 body (gates, 2852, 731, mutation) and the new and renamed tests.
- Out of scope: host-only figures and durations (Claims 2-3), left Unverifiable; `--jobs` combined with `--resume` was not run; docs/reviews records were read only as context.
- Escalate: four Mostly-accurate comment fixes (Claims 19, 22, 23, 38), all wording, no code defect. The fast-suite gate needs a local `refs/heads/main`, so a fresh clone without one shows one false failure (convention-migrations.bats:47).
- Decisions I made: rated Claim 22 Mostly accurate rather than Incorrect, because the refused line kind is the only one that can hide a failure, so the code follows the comment's stated reason. Ran the fast suite in a `git clone` (not the archive copy) so that git-dependent tests had a repo.
