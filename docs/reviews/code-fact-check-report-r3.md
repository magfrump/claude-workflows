Commit: d6fb1187

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-test-run-resume (branch feat/test-run-resume)
**Scope:** branch diff `git diff main...HEAD` (HEAD d6fb1187), docs/reviews excluded; commit messages main..HEAD. Final confirming pass, Stage 1 replicate r3.
**Checked:** 2026-12-08
**Total claims checked:** 30
**Summary:** 20 verified, 4 mostly accurate, 2 stale, 3 incorrect, 1 unverifiable

Execution logs live in this replicate's scratch dir, `/home/node/.claude/jobs/34c110b8/tmp/cfc3-r3/`, abbreviated `$S` below (the review rules let this pass write only this report). All probes ran on bats 1.8.2 under `timeout` in `mktemp -d` copies of the tree (`git archive d6fb1187`, plus `f4f3fe78` and `5f42828d` for the counts). Every probe process was stopped and every temp dir removed before this report was written. The hallucination pattern log was read; the one match is noted at Claim 26. Per the review rules this pass did not append to it.

---

## Claim 1: "[1] waive to ~650 at the first review (491 lines with two reds open), raised to ~720 after the fix round (702 lines)" (plus d4f0ae69 "720 changed code lines", f4f3fe78 "702 changed code lines")

**Location:** `docs/working/questions-archive.md:13312`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three code-line counts at 5f42828d, f4f3fe78 and d4f0ae69, taken with `workflows/pr-prep.md` step 1a's exact command. Does not establish the owner's answer itself, which is a record.
**Legibility-target:** for-orchestrator-synthesis

Command (cwd `/workspace/.worktrees/wt-test-run-resume`, 2026-12-08T22:10Z, exit 0), quoted from `workflows/pr-prep.md:90`: `git diff --numstat "$BASE"...HEAD -- ':(top)' ':(top,exclude)docs/' ':(top,exclude)runs/' ':(top,exclude,glob)test/skills/*/output/**' | awk '{ n += $1 + $2 } END { print n+0 }'`, with HEAD replaced by each commit. It printed 491 at `5f42828d`, 702 at `f4f3fe78` and 720 at `d4f0ae69`. The per-file numstat at d4f0ae69 was 2+127+188+156+245+2.

**Evidence:** `workflows/pr-prep.md:86-90`; captured output: this report's command transcript (the three numbers above; the tool output was not written to a file because the command printed only these numbers)

---

## Claim 2: Q-429 stop/resume advice: "kill that test's own process … bats ends that test and goes on, recording it as the test returns (usually failed…)", "TERM its process group", "A TERM to the bats process alone leaves the run and its lock alive", "Never Ctrl-C, which makes bats delete the log", "rerun the same line with `--resume` … (it appends to the same output file)"

**Location:** `docs/working/questions.md:166`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers bats 1.8.2 run directly, with no confinement wrapper and no `--jobs`. Does not establish how `scripts/confine-tests.sh`'s primitive (bwrap or `unshare`) or GNU parallel's own process groups change which processes a group TERM reaches on the host.
**Legibility-target:** for-orchestrator-synthesis

- **Leaf kill.** The probe `$S/leafkill.sh` (run 2026-12-08T22:08:28Z, exit 0) TERMed the `sleep` of two tests. `@test "plain" { sleep 30; }` was recorded `failed … test_plain` with status 143. `@test "under_run" { run sleep 30; }` was recorded `passed`, and the next test still ran (`ok 3 after`). So "goes on" holds, and "usually failed" is the right hedge.
- **TERM to bats alone.** The probe `$S/termbats.sh` (2026-12-08T22:08:59Z) TERMed the `bash /usr/libexec/bats-core/bats t.bats` process. Afterwards `ps` still showed `bats-exec-suite`, `bats-exec-file`, `bats-exec-test … test_hang` and `sleep 25`, and the probe printed `lock: held`. A group TERM then ended them all, and the log kept `passed … test_a`.
- **Ctrl-C.** Quoted from bats itself: `if [[ -d "$BATS_RUN_LOGS_DIRECTORY" && -n "${BATS_INTERRUPTED:-}" ]]; then # aborting a test run with CTRL+C does not save the runlog file; rm "$BATS_RUNLOG_FILE"` (`/usr/libexec/bats-core/bats-exec-suite:355-358`).
- **Append.** The command line in the entry uses `>> .bats/q429-run.out 2>&1` (`docs/working/questions.md:169`).
- **Result per test.** Quoted: `printf "%s %s\t%s\n" "$state" "$BATS_TEST_FILENAME" "$BATS_TEST_NAME" >>"$BATS_RUNLOG_FILE"` (`/usr/libexec/bats-core/bats-exec-test:186`).

**Evidence:** `/usr/libexec/bats-core/bats-exec-suite:355-358`, `/usr/libexec/bats-core/bats-exec-test:186`; `$S/leafkill.out`, `$S/termbats.out`

---

## Claim 3: "two attempts each recorded about 1,200 of the 2,807 tests, with the same 23 failures …"

**Location:** `docs/working/questions.md:172`
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers nothing beyond the arithmetic. Does not establish the host runs' counts or failure list.
**Legibility-target:** for-orchestrator-synthesis

The figures come from host runs whose logs are not in this tree (paraphrased — no quote available because the claim covers host state absent from the repository). The arithmetic is consistent: 3+6+13+1 = 23. Checking the rest needs the host's `.bats/.bats/run-logs/`.

**Evidence:** `docs/working/questions.md:172`

---

## Claim 4: "`scripts/test-run-report.sh` reports the results so far from the run log, while the run goes or after it stopped, and `scripts/run-tests.sh --resume` (under the same wrapper) runs only the tests a stopped run left without a result."

**Location:** `guides/test-hermeticity.md:144`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the report's in-progress and stopped modes and `--resume`'s missed-only selection, as exercised by the new bats tests. Does not establish behaviour under the confinement wrapper.
**Legibility-target:** for-orchestrator-synthesis

The suite run `bats test/scripts/run-tests.bats test/skills/eval-helpers-gating.bats` (cwd: the temp copy of d6fb1187, 2026-12-08T22:05:55Z, exit 0) printed `1..47` and 47 `ok` lines. Those include the `kill_hung_run` check that the report says `(in progress)` mid-run, and the assertion `[[ "$output" == *"1..2"* ]]` that the resume runs only h2 and h3 (`test/scripts/run-tests.bats:581-584`).

**Evidence:** `test/scripts/run-tests.bats:541-605`; `$S/run-tests-bats.out`

---

## Claim 5: "Stop a stuck run by its process group, never with Ctrl-C, which makes bats delete the log; `scripts/run-tests.sh --help` says how."

**Location:** `guides/test-hermeticity.md:144`
**Type:** Reference / Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers what `--help` prints at d6fb1187. Does not dispute the stop advice itself (Claim 2).
**Legibility-target:** for-author

At f4f3fe78, when this sentence was written, the `--resume` help held the advice: `To stop the whole run, TERM its process group (kill -TERM -- -<pgid>; ps -o pgid= -p <bats pid>)` (`git show f4f3fe78:scripts/run-tests.sh`, lines 54-56). d4f0ae69 (A11) replaced that with a pointer: `scripts/test-run-report.sh reports a run's results so far and, while it runs, how to stop a stuck test or the whole run.` (`scripts/run-tests.sh:51-52`).

`bash scripts/run-tests.sh --help` (temp copy, exit 0, 144 lines) has no line matching `pgid|process group|kill` other than "a kill, a crash" and "was killed". The how-to now lives only in the report's in-progress `Next:` line (`scripts/test-run-report.sh:149`). To fix, point the guide at `scripts/test-run-report.sh` (run while the run goes), or say the help points there.

**Evidence:** `scripts/run-tests.sh:39-52`, `scripts/test-run-report.sh:148-149`; `$S/help.out`

---

## Claim 6: "A log line is "<state> <absolute file>\t<encoded test name>", <state> being passed, failed, or "status-filtered <filter>": a test a --filter-status run … did not run because of its result in the log before, or one bats carried over from that log's own status-filtered lines for the same filter."

**Location:** `scripts/lib/run-log.sh:8-12`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers bats 1.8.2's writers of run-log lines. Does not establish the "absolute" part for a bats run started outside this runner, which passes realpath'd files.
**Legibility-target:** for-orchestrator-synthesis

Quoted from bats: `printf "status-filtered %s %s\n" "$filter_status" "$line" >>"$BATS_RUNLOG_FILE"` for a filtered test (`bats-exec-suite:267`). The carry-over is `for test_line in "${last_filtered_tests[@]}"; do printf "status-filtered %s %s\n" …; done >>"$BATS_RUNLOG_FILE"` (`bats-exec-suite:271-274`), filled only from `"status-filtered $filter_status"*` lines (`:247-248`). The result line is at `bats-exec-test:186` (quoted in Claim 2).

**Evidence:** `/usr/libexec/bats-core/bats-exec-suite:240-274`, `/usr/libexec/bats-core/bats-exec-test:186`

---

## Claim 7: "bats takes the first name of `ls -1r` in <dir>, whatever its suffix; listing only *.log is the same pick while the runner keeps <dir> to logs (the fold's temp file is elsewhere). `sed -n 1p` reads all input, so sort cannot SIGPIPE."

**Location:** `scripts/lib/run-log.sh:14-17`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers bats' pick, where the fold's temp file goes, and the pipe. Does not establish that `ls` and `sort` agree under every collation, though both read the same environment because the runner execs bats.
**Legibility-target:** for-orchestrator-synthesis

Quoted from bats: `if IFS='' read -d $'\n' -r BATS_PREVIOUS_RUNLOG_FILE < <(ls -1r "$BATS_RUN_LOGS_DIRECTORY"); then` (`bats-exec-suite:227`). The temp file is `fold_tmp="$(mktemp "$REPO_ROOT/.bats/fold.XXXXXX")"` (`scripts/run-tests.sh:322`), which is in `.bats/`, not `.bats/.bats/run-logs/`. `sed -n 1p` consumes its whole input.

**Evidence:** `/usr/libexec/bats-core/bats-exec-suite:227`, `scripts/run-tests.sh:322`, `scripts/lib/run-log.sh:18-21`

---

## Claim 8: run_log_folded: "replaced by that result line, printed once however often bats listed the test. A status-filtered line whose test has no result in <prev> is printed as it is, as often as it occurs. With no <prev> file, <log> as it is." and the "Why" paragraph

**Location:** `scripts/lib/run-log.sh:23-32`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the fold over a normal, a missing and an empty prev, duplicated resolved lines, duplicated unresolved lines, and the "--filter-status failed would count every one of them as not passed" rationale. Does not establish behaviour for a prev path whose name awk would read as a `var=value` assignment (not possible for bats' log names).
**Legibility-target:** for-orchestrator-synthesis

The probe `$S/fold-probe.sh` (2026-12-08T22:11:24Z, exit 0) folded a log holding `status-filtered missed …t1` twice, `t2` once and `t9` twice over a prev holding `passed t1` and `failed t2`. The output was `passed …t1` once, `failed …t2` once, and the `t9` line twice. With a missing or an empty prev, the log came out unchanged.

The code is `if (t in r) { if (!(t in shown)) print r[t]; shown[t] = 1; next }` (`run-log.sh:49`). The rationale holds: under `failed`, bats runs every test `! bats_binary_search "$1" "passed_tests"` (`bats-exec-suite:207-209`) and ignores other filters' lines (`"status-filtered "*) # ignore other status-filtered lines`, `:250`).

**Evidence:** `scripts/lib/run-log.sh:33-53`, `/usr/libexec/bats-core/bats-exec-suite:205-251`; `$S/fold-probe.out`

---

## Claim 9: "bats can leave an empty log (a --failed run killed before its first test ends)" (also d4f0ae69 R3 "an empty prev-log, which bats leaves when a --failed run is killed before its first test ends"; the test name and comment at `test/scripts/run-tests.bats:734,738-739`)

**Location:** `scripts/lib/run-log.sh:39-41`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers when a `--filter-status failed` run's log is empty before its first test ends. Does not affect the FILENAME fix, which is right for an empty prev of any origin.
**Legibility-target:** for-author

bats creates the log at once, because the redirect on `done >>"$BATS_RUNLOG_FILE"` (`bats-exec-suite:274`) runs even when the loop is empty. But it first writes a `status-filtered failed` line for every test that passed before (`:267`). So the log is empty only when no test of the re-run files is filtered, that is, when every test in them failed.

The probe `$S/failedlog.sh` (2026-12-08T22:09:41Z) ran a two-test file once (p passed, f failed), then started `bats --filter-status failed` with f parked in a sleep. Its new log already held `status-filtered failed …\ttest_p` before any test ended. A precise wording: "an empty log (a --failed run killed before its first test ends, when none of its files' tests had passed)". The test at `:734` builds the empty log by hand (`: > "$LOG_DIR/2000-01-01 00:00:02 UTC.log"`, `:740`) after a run in which both tests passed, a state such a --failed run would not leave.

**Evidence:** `/usr/libexec/bats-core/bats-exec-suite:261-274`, `test/scripts/run-tests.bats:734-753`; `$S/failedlog.out`, `$S/mutation.out`

---

## Claim 10: run_log_results: "one line per test of the files <last-run> lists … the last line wins for a test written twice. Its line count is the number of tests the run recorded. The runner's --failed and --resume checks, its --failed file pick and the report all read a run's results through it."

**Location:** `scripts/lib/run-log.sh:55-60`
**Type:** Behavioral / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the output format, the restriction to the files last-run lists, last-wins, an empty log, the prev-log-empty path (prev given as the log directory), and the three call sites. Does not establish behaviour for file paths containing a tab or newline.
**Legibility-target:** for-orchestrator-synthesis

From the probe (`$S/fold-probe.out`): `passed … t3` followed by `failed … t3` came out as `failed<TAB>/x/a.bats<TAB>t3`, and a line for `/x/b.bats` (not in last-run) was dropped. An empty log printed nothing (rc 0). With prev `"$D/"` (what `"$RUN_LOG_DIR/$prev_log"` becomes when prev-log is empty) it read the log unfolded.

The callers are `results="$(run_log_results …)"` at `scripts/run-tests.sh:331` and `scripts/test-run-report.sh:74`, and the file pick `awk -F'\t' '$1 == "failed" { print $2 }' <<< "$results"` at `scripts/run-tests.sh:486`. The awk is mawk 1.3.4, the system awk here.

**Evidence:** `scripts/lib/run-log.sh:61-69`, `scripts/run-tests.sh:331,486`, `scripts/test-run-report.sh:74`; `$S/fold-probe.out`

---

## Claim 11: "The two test lines bats 1.8.2's preprocessor recognises, copied from bats-preprocess: `@test "name" {` (BATS_TEST_PATTERN) and `fn() { # @test` (BATS_TEST_PATTERN_COMMENT, unanchored as there)." / run_log_names "found and named as bats' preprocessor does (either test line, quotes around the name stripped, CRs dropped)" / run_log_count "how many tests bats would find"

**Location:** `scripts/lib/run-log.sh:71-80`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers string equality of both regexes with bats-preprocess, and names plus per-file counts for every .bats file in the tree under C.UTF-8 and C. Does not establish agreement when the report runs under a different locale from the run (see Claim 17).
**Legibility-target:** for-orchestrator-synthesis

`eval "$(sed -n 34,35p /usr/libexec/bats-core/bats-preprocess)"` and a comparison with `$RUN_LOG_TEST_RE` and `$RUN_LOG_TEST_RE_COMMENT` printed `RE-same` and `RE2-same`. bats strips the quotes the same way: `name="${BASH_REMATCH[1]#[\'\"]}"; name="${name%[\'\"]}"` (`bats-preprocess:83-84`). It drops CRs with `line="${line//$'\r'/}"` (`:81`), and its input `<<<"$(<"$test_file")"$'\n'` (`:113`) also handles a final line with no newline, as `|| [[ -n "$line" ]]` does here.

`$S/cmp-names.sh` compared `run_log_names` and `run_log_count` per file with the `bats_test_function` lines of `BATS_ROOT=/usr bats-preprocess`. It printed `LC_ALL=C.UTF-8 total=2851 name-diff-files=0 count-diff-files=0` and the same for `LC_ALL=C` (2026-12-08T22:06:44Z, exit 0).

**Evidence:** `/usr/libexec/bats-core/bats-preprocess:34-35,79-87,113`, `scripts/lib/run-log.sh:71-80,113-127`; `$S/cmp-names-C.UTF-8.out`, `$S/cmp-names-C.out`

---

## Claim 12: "run_log_encode … a copy of bats_encode_test_name in bats-preprocess."

**Location:** `scripts/lib/run-log.sh:82-83`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the function body against bats-preprocess:4-32 and the same 2851-test comparison as Claim 11. Does not cover the ambiguity example on the next line (Claim 13).
**Legibility-target:** for-orchestrator-synthesis

A `diff` of the two bodies shows only renames. `local length` is inlined as `${#name}`. bats' `printf -v 'hex_code' -- '-%02x' \'"$char"` becomes `printf -v hex -- '-%02x' "'$char"` (`run-log.sh:101`), which passes the same argument. Both end `printf -v "$2" '%s' "$result"`.

**Evidence:** `/usr/libexec/bats-core/bats-preprocess:4-32`, `scripts/lib/run-log.sh:86-107`; `$S/cmp-names-*.out`

---

## Claim 13: "decoding a log name is not, as "-e91" can be U+0E91 or "é" followed by "1"."

**Location:** `scripts/lib/run-log.sh:84-85`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the example under the two locales this container has (C.UTF-8 and C). Does not dispute that decoding is ambiguous in general.
**Legibility-target:** for-author

The general claim holds: the `-%02x` hex width varies. But the stated example never arises in either locale here. Both characters are `[[:alnum:]]` in C.UTF-8 and are kept literally. In C they are encoded byte by byte.

`run_log_encode` printed:
- `C.UTF-8: é1=test_é1 U+0E91=test_ຑ`
- `C: é1=test_-c3-a91 U+0E91=test_-e0-ba-91`

A case that does occur in C.UTF-8 is `"!90"` and `"←"` (U+2190): both encode to `test_-2190` (executed). This is the same class as rubric row C14, which this text replaced.

**Evidence:** `scripts/lib/run-log.sh:96-104`; command transcript in this pass (`LC_ALL=C.UTF-8 bash -c 'source scripts/lib/run-log.sh; run_log_encode …'`, cwd the worktree, exit 0, 2026-12-08T22:12Z)

---

## Claim 14: --resume help: "Exits 1 when no run is recorded or the last run left no log of its own; 0 with a message when the last run recorded every test. A file .bats/last-run names must still be a .bats file under test/ (else exit 1); one since removed is left out with a warning. A resumed log, once folded …, serves --failed and a further --resume as an uninterrupted run's does. A Ctrl-C'd run cannot be resumed: bats deletes its log."

**Location:** `scripts/run-tests.sh:39-52`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each listed exit path and the folded-log statement as the new tests exercise them. Does not establish that the listed exit-1 causes are exhaustive (an unwritable `.bats/`, or no surviving file, also exits 1), and "as an uninterrupted run's does" holds only while every log of the chain survives (the header states this; `--failed` refuses otherwise).
**Legibility-target:** for-orchestrator-synthesis

The code paths are `--resume: no recorded run` → `exit 1` (`:305-307`), `left no log of its own` → `exit 1` (`:311-313`), `recorded all $expected tests; nothing to resume` → `exit 0` (`:348-350`), `WARNING: --resume: $file no longer exists; left out` (`:357-359`), and the `test_file_path` failure → `exit 1` (`:361-364`). Each is asserted by a passing test (`test/scripts/run-tests.bats:638-733`; the gate printed 47/47 ok). The Ctrl-C deletion is quoted in Claim 2.

**Evidence:** `scripts/run-tests.sh:303-373`; `$S/run-tests-bats.out`

---

## Claim 15: "Resumed logs" header: "Before --failed or --resume reads the newest log, the runner folds it … That log was folded before its own successor started, so one level suffices, provided every log of the chain is still there … An unresolved "status-filtered missed" line may hide an earlier failure, so --failed refuses such a log. For a log --failed wrote, folding changes no outcome (filtered as passed is written as passed)…"

**Location:** `scripts/run-tests.sh:89-100`
**Type:** Behavioral / Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the fold's trigger, one-level sufficiency across a chain of filtered runs (the "killed resume" test), and the `--failed` refusal. Does not establish the "logs are never pruned" premise beyond this runner (override C7), and "folded before its successor started" holds only when that successor was a `--failed`/`--resume` run. A plain run's log needs no fold, having no status-filtered lines.
**Legibility-target:** for-orchestrator-synthesis

Quoted: `if [[ -n "$prev_log" && -f "$RUN_LOG_DIR/$prev_log" ]] && grep -q '^status-filtered ' "$RUN_LOG_DIR/$last_log"; then` … `mv -f -- "$fold_tmp" "$RUN_LOG_DIR/$last_log"` (`:320-326`), which runs before the exec of bats (`:557`). The refusal is `unresolved="$(grep -c $'^status-filtered missed\t' <<< "$results" || true)"` (`:341`). The tests "--resume of a killed resume finishes the run with every earlier result kept" and "--failed refuses a resumed log whose earlier results are gone" pass. Under `failed`, bats filters only tests in `passed_tests`, plus carried `status-filtered failed` lines (`bats-exec-suite:207-209,264`), so every resolved line is `passed`.

**Evidence:** `scripts/run-tests.sh:315-345`, `/usr/libexec/bats-core/bats-exec-suite:205-274`; `$S/run-tests-bats.out`

---

## Claim 16: "The temp file is removed if the fold fails, and the folded log keeps the log's own mode (mktemp creates 0600)." / "The temp file sits outside the log directory"

**Location:** `scripts/run-tests.sh:315-319`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers removal on any non-zero exit between `trap` and `trap - EXIT` under `set -e`, and the mode copy. Does not establish removal on SIGKILL, which no trap can handle.
**Legibility-target:** for-orchestrator-synthesis

Quoted:

```bash
# scripts/run-tests.sh:322-327
fold_tmp="$(mktemp "$REPO_ROOT/.bats/fold.XXXXXX")"
trap 'rm -f -- "$fold_tmp"' EXIT
run_log_folded … > "$fold_tmp"
chmod --reference="$RUN_LOG_DIR/$last_log" -- "$fold_tmp"
mv -f -- "$fold_tmp" "$RUN_LOG_DIR/$last_log"
trap - EXIT
```

`set -euo pipefail` (`:146`) turns any failure in these lines into an exit, which fires the EXIT trap.

**Evidence:** `scripts/run-tests.sh:146,320-328`

---

## Claim 17: "# Log lines are "failed <absolute file>\t<test id>"."

**Location:** `scripts/run-tests.sh:485`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the comment against the line it annotates. Does not dispute the file pick's behaviour, which is correct (Claim 10).
**Legibility-target:** for-author

The comment describes the raw log format, which the old code read (`sed -n 's/^failed //p' "$RUN_LOG_DIR/$last_log" | cut -f1`, removed in this diff). After A14 (d4f0ae69), the next line reads `run_log_results` output instead: `failed_files="$(awk -F'\t' '$1 == "failed" { print $2 }' <<< "$results" | sort -u)"` (`:486`). Those lines are `<state>\t<file>\t<encoded name>` (`run-log.sh:56`). Read against the old format, `$1 == "failed"` with `-F'\t'` would never match, since field 1 there is `failed /abs/file`.

The comment above it (`:479-483`, "status-filtered (skipped by an earlier --failed because it had passed)") also predates the fold. It holds after folding, because the only status-filtered lines left are unresolved `failed` ones, and `--failed` refuses `missed` ones.

**Evidence:** `scripts/run-tests.sh:479-498`, `scripts/lib/run-log.sh:55-60`

---

## Claim 18: test_file_path: "print <arg> … fully resolved, or say why it is not a test file and return 1 … --resume checks .bats/last-run's files with it too."

**Location:** `scripts/run-tests.sh:232-236`
**Type:** Behavioral / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both call sites and the outside-test/ refusal. Does not establish TOCTOU safety (out of scope under S1).
**Legibility-target:** for-orchestrator-synthesis

The call sites are `path="$(test_file_path "$arg")" || exit 1` (`:260`) and `path="$(test_file_path "$file")" || {` (`:361`). The test "--resume refuses a .bats/last-run that names a file outside test/" passes, asserting `ERROR: not under test/:`.

**Evidence:** `scripts/run-tests.sh:237-254,260,361`; `$S/run-tests-bats.out`

---

## Claim 19: "It writes nothing and does not wait for the run lock; to say whether a run is in progress it tries the lock for an instant, so a run started in that instant can exit 1 with "another run-tests.sh run is in progress"."

**Location:** `scripts/test-run-report.sh:16-19`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the report's own writes and its lock probe. Does not establish the report's consistency against a concurrent writer (override row, Won't-Fix).
**Legibility-target:** for-orchestrator-synthesis

The probe is `if [[ -f "$RUN_LOCK" ]] && command -v flock > /dev/null && ! flock -n "$RUN_LOCK" true 2>/dev/null; then` (`:59-60`). The `-f` guard means flock never creates the lock file. The runner's message is `"another run-tests.sh run is in progress in this checkout"` → `exit 1` (`run-tests.sh:289-290`). The quote in the header is a prefix of it. The script has no other redirect to a file.

**Evidence:** `scripts/test-run-report.sh:57-62`, `scripts/run-tests.sh:286-292`

---

## Claim 20: "A file's test total is counted from the file as it is now, with the @test pattern bats' preprocessor uses (run_log_count), so it runs no bats and no test code … A failed test's name is found by encoding each name in its file as bats does and matching (run_log_names); a name no longer in the file shows in bats' encoding."

**Location:** `scripts/test-run-report.sh:21-26`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the counter and the name matching when the report runs in the run's locale. Does not establish exact names when the report's locale differs from the run's (for instance when the runner pinned `LC_ALL=C.UTF-8` over an uninstalled ambient locale and the report runs unpinned): `[[:alnum:]]` and the encoding then differ, and the name falls back to bats' encoding, as for a removed name.
**Legibility-target:** for-orchestrator-synthesis

Quoted: `[[ -f "$f" ]] && total="$(run_log_count "$f")"` (`:110`) and `echo "  ${f#"$REPO_ROOT"/}: ${name_of["$f"$'\t'"$id"]:-$id}"` (`:143`). The fallback is `:-$id`. The 2851-test comparison (Claim 11) and the passing test "test-run-report.sh names failed tests exactly, non-ASCII, underscores and the # @test form included…" confirm the rest. The locale dependence was shown at Claim 13 (`é` is encoded differently in C and C.UTF-8).

**Evidence:** `scripts/test-run-report.sh:106-145`; `$S/cmp-names-*.out`, `$S/run-tests-bats.out`

---

## Claim 21: "Exit status: 0 when a report was printed, 1 when there is no recorded run, 2 for a bad argument."

**Location:** `scripts/test-run-report.sh:28-29`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three designed exits. Does not establish exit codes for unexpected failures under `set -e` (any non-zero), and counts the "left no log of its own" message, which exits 0, as a report.
**Legibility-target:** for-orchestrator-synthesis

Quoted: `*) echo "Usage: $0" >&2; exit 2 ;;` (`:41`), and `echo "No recorded run in this checkout (.bats/last-run is missing)." >&2; exit 1` (`:48-49`). The no-log message branch ends with `exit 0` (`:70`). The tests assert `report` status 1 with no run (`run-tests.bats:642-644`) and 0 otherwise.

**Evidence:** `scripts/test-run-report.sh:38-50,64-71`; `$S/run-tests-bats.out`

---

## Claim 22: Report's running `Next:` line: "kill that test's own process (the leaf under bats-exec-test in ps -ef --forest); bats ends the test and goes on, recording it as the test returns (usually failed). To stop the run, TERM its process group … a TERM to the bats process alone leaves the run and its lock alive. Not Ctrl-C, which makes bats delete this log."

**Location:** `scripts/test-run-report.sh:149`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Same evidence and residue as Claim 2: plain bats only, not the confinement wrapper or `--jobs` with GNU parallel.
**Legibility-target:** for-orchestrator-synthesis

The probes are `$S/leafkill.out` (plain sleep → `failed`; `run sleep` → `passed`; next test ran) and `$S/termbats.out` (after a TERM to the bats pid: suite, test and sleep alive; `lock: held`). Ctrl-C is quoted from `bats-exec-suite:355-358` in Claim 2.

**Evidence:** `scripts/test-run-report.sh:148-156`; `$S/leafkill.out`, `$S/termbats.out`

---

## Claim 23: hang_fixture: "a fast suite whose second test parks in a sleep (pid in $T/sleep.pid) while $T/hang exists and passes otherwise, and whose third fails." / report: "run the copied test-run-report.sh as in_runner runs the runner."

**Location:** `test/scripts/run-tests.bats:517-535`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the fixture body and the environment of `report`. Does not cover the other helpers.
**Legibility-target:** for-orchestrator-synthesis

Quoted: `'@test "h2" { if [ -f "$BATS_TEST_DIRNAME/../hang" ]; then sleep 20 & echo $! > "$BATS_TEST_DIRNAME/../sleep.pid"; wait; fi; }'` and `'@test "h3" { false; }'`. `BATS_TEST_DIRNAME` is `$T/test`. `report` uses the same `env -i PATH=<stripped> HOME TMPDIR` plus `LC_ALL="$WORKING_LOCALE"` and `3>&-` as `in_runner`/`runner` (`:59-74`).

**Evidence:** `test/scripts/run-tests.bats:59-74,520-535`

---

## Claim 24: kill_hung_run: "The TERM goes to timeout, which passes it to the whole process group (a TERM to bats alone would leave the run and its lock)."

**Location:** `test/scripts/run-tests.bats:537-540`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers GNU timeout without `--foreground` (as `runner_bg` invokes it) and the outcome the tests assert (rc 143, lock released). Does not establish timeout's source-level mechanism beyond that observed outcome.
**Legibility-target:** for-orchestrator-synthesis

`runner_bg` runs `timeout -s TERM 60 env -i … bash "$T/scripts/run-tests.sh" "$@" … &` (`:83-85`). `kill_hung_run` asserts `[ "$rc" -eq 143 ]` and then `wait_unlocked` (`:553-555`). These pass in five tests (47/47 ok). The parenthesis matches `$S/termbats.out`.

**Evidence:** `test/scripts/run-tests.bats:80-92,541-556`; `$S/run-tests-bats.out`, `$S/termbats.out`

---

## Claim 25: "Only the two failures re-run: the earlier segment's passes were folded in as passes, not left as bats' result-less status-filtered lines." / "The resume hangs at h2 again and is killed: its log holds only bats' status-filtered lines for the three tests the first run recorded."

**Location:** `test/scripts/run-tests.bats:596-597,611-612`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both comments against the passing assertions and bats' writer. The first comment names the passes. The fold also carries `alpha flaky`'s failure, which the `ok 1 alpha flaky` assertion depends on. That is unstated but not contradicted.
**Legibility-target:** for-orchestrator-synthesis

The assertions `[[ "$output" == *"1..2"* ]]`, `*"ok 1 alpha flaky"*` and `*"not ok 2 h3"*` pass (`:600-603`). In the second test, the report after the killed resume prints `Recorded 3 of 5 …` (`:625`). That is consistent with three `status-filtered missed` lines written before any test (`bats-exec-suite:267`) and no result for h2.

**Evidence:** `test/scripts/run-tests.bats:558-636`; `$S/run-tests-bats.out`

---

## Claim 26: d4f0ae69 gate figures: "run-tests.bats + eval-helpers-gating.bats 1..47, 0 not ok; fast suite 1..2435 …; health-check.bats 1..40 … The encoder and the counter match bats-preprocess for all 2851 tests (C.UTF-8 and C), 0 differences."

**Location:** commit `d4f0ae69` message body
**Type:** Configuration / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the plan counts at d6fb1187, which has the same tree outside docs/reviews as d4f0ae69 (`git diff --stat d4f0ae69 d6fb1187` lists only the rubric), the 47-test pass, and the 2851 comparison. The fast-suite and health-check figures are `bats --count` values over the runner's selection. This pass did not re-run the fast suite.
**Legibility-target:** for-orchestrator-synthesis

Results:
- `bats test/scripts/run-tests.bats test/skills/eval-helpers-gating.bats` gave `1..47`, 47 ok, exit 0.
- `$S/count.sh`, which replicates the runner's fast selection with report gating, printed `fast files 123` / `2435`, `all files 138` / `2851`, and `health-check.bats` / `40`.
- `$S/cmp-names.sh` printed 0 differences in both locales.

This pass uses the guard the hallucination log asks for after the "2481 ok" entry: each `1..N` plan line is quoted. The figures here do not repeat that pattern.

**Evidence:** `$S/run-tests-bats.out`, `$S/counts.out`, `$S/cmp-names-C.UTF-8.out`, `$S/cmp-names-C.out`

---

## Claim 27: d4f0ae69: "They now test FILENAME == ARGV[1]. New test; with NR == FNR put back, it fails."

**Location:** commit `d4f0ae69` message body (R3)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the mutation of both awk programs in `run-log.sh` against the named test. Does not cover other tests under the mutation.
**Legibility-target:** for-orchestrator-synthesis

The mutation was `sed -i 's/FILENAME == ARGV\[1\]/NR == FNR/' scripts/lib/run-log.sh` in a temp copy, then `bats -f 'previous log is empty' test/scripts/run-tests.bats` (2026-12-08T22:07:13Z, exit 1). The test reported `not ok 1 …`, with the report showing `Recorded 0 of 2 tests: 0 passed, 0 failed, 2 without a result`, which is exactly the R3 symptom.

**Evidence:** `scripts/lib/run-log.sh:43,65`; `$S/mutation.out`

---

## Claim 28: d4f0ae69: "C14: the ambiguity example in the encoder comment is now a real case."

**Location:** commit `d4f0ae69` message body
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers C.UTF-8 and C, the locales the commit itself names and the only ones installed here. Does not establish whether some other UTF-8 locale classes both `é` and U+0E91 as non-alnum.
**Legibility-target:** for-author

See Claim 13. In C.UTF-8 neither character is encoded (`test_é1`, `test_ຑ`). In C both become multi-byte escapes (`test_-c3-a91`, `test_-e0-ba-91`). Neither locale yields `-e91`. A real case is `"!90"` and `"←"`, both `test_-2190` in C.UTF-8. Confidence is Medium only because other locales were not available.

**Evidence:** `scripts/lib/run-log.sh:84-85,96-104`; command transcript (Claim 13)

---

## Claim 29: f4f3fe78 R1: "kill the hung test's own process (bats records it failed and goes on)" and R2 "Checked against bats-preprocess for all 2847 tests of the repo"

**Location:** commit `f4f3fe78` message body
**Type:** Behavioral / Reference
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the R1 mechanism (Incorrect, and the most severe part) and the R2 tally (Mostly accurate on its own: 2847 is the count at the parent, 5f42828d, before this commit's three new tests). Both are history: d4f0ae69 (A11) and its 2851 check already supersede them, so no code or doc change follows.
**Legibility-target:** for-author

- **R1.** `$S/leafkill.out` shows a test whose leaf is killed under `run sleep 30` recorded `passed`, so "records it failed" does not always hold. d4f0ae69 rewords it to "usually failed".
- **R2.** `bats --count` over every .bats file gives 2847 at `5f42828d` and 2850 at `f4f3fe78`, which adds the three tests (`$S/counts-f4f3fe78.out`). The check was therefore run without them, including the em-dash name test.

**Evidence:** `$S/leafkill.out`, `$S/counts-f4f3fe78.out`

---

## Claim 30: f4f3fe78: "the fast suite (2481 ok, --jobs 8)" and "This replaces the "about 5 s" (measured 11-17 s)"

**Location:** commit `f4f3fe78` message body
**Type:** Configuration
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** "2481 ok" is Incorrect: the fast suite is 1..2435 at f4f3fe78. It is already acknowledged in rubric row A12 and logged in hallucination-patterns.md, so nothing new to do. The "11-17 s" timing is Unverifiable as stated: it is machine- and load-dependent.
**Legibility-target:** for-author

- **Fast suite.** `$S/counts-f4f3fe78.out` printed `fast files 123` / `2435`. This matches the existing pattern-log entry "the fast suite (2481 ok, --jobs 8) claimed in commit f4f3fe78, but the fast suite holds 2435".
- **Timing.** Here, under concurrent review load, one `bats --count` over all 138 files took 6.97 s and per-file calls took 8.27 s in total (`$S/timing.out`). That neither confirms nor refutes 11-17 s on the author's run.

**Evidence:** `$S/counts-f4f3fe78.out`, `$S/timing.out`, `docs/reviews/hallucination-patterns.md` (last entry)

---

## Claims Requiring Attention

### Incorrect
- **Claim 28** (commit `d4f0ae69`, C14 bullet): the encoder comment's new example still cannot occur in C.UTF-8 or C. History only; the fix belongs in the comment (Claim 13).
- **Claim 29** (commit `f4f3fe78`): "bats records it failed" is refuted by `run`. 2847 was the parent's count. Both are already superseded by d4f0ae69; no action.
- **Claim 30** (commit `f4f3fe78`): "2481 ok" is already logged as A12; no action.

### Stale
- **Claim 5** (`guides/test-hermeticity.md:144`): "`scripts/run-tests.sh --help` says how" is no longer true since d4f0ae69 moved the stop advice into the report. Point at `scripts/test-run-report.sh` instead.
- **Claim 17** (`scripts/run-tests.sh:485`): "Log lines are "failed <absolute file>\t<test id>"" now annotates code that reads `run_log_results`' `<state>\t<file>\t<name>` lines. Update the comment to that format.

### Mostly Accurate
- **Claim 9** (`scripts/lib/run-log.sh:39-41`; d4f0ae69 R3; test name and comment at `test/scripts/run-tests.bats:734,738`): a killed `--failed` run's log is empty only when none of its files' tests had passed. Otherwise bats writes `status-filtered failed` lines first.
- **Claim 13** (`scripts/lib/run-log.sh:84-85`): the `-e91` example is not realizable in C.UTF-8 or C. Use, for example, `"-2190"`, which is `"←"` or `"!"` followed by `"90"`.

### Unverifiable
- **Claim 3** (`docs/working/questions.md:172`): host run figures; needs the host's run logs.

---

## Goal-Alignment Note

- **Success criterion (verbatim):** "A markdown report saved to /workspace/.worktrees/wt-test-run-resume/docs/reviews/code-fact-check-report-r3.md, structured per the code-fact-check skill, with `Commit: d6fb1187` as its first line."
- **Answered:** All six focus areas were checked, most of them by running code:
  - run-log.sh fold and results with empty, missing and normal prev; last-wins; regexes and encoder against bats-preprocess for all 2851 tests.
  - run-tests.sh help, fold, refusal and file pick.
  - The report's header, exit codes and stop advice, using leaf-kill and bats-only TERM probes.
  - Q-429, Q-438 and the guide paragraph.
  - Commits d4f0ae69 (all gate figures, 720, the mutation) and f4f3fe78.
  - The new test comments and names (47/47 pass).
  - The earlier fixes (R3, A11, A12, A13, A14) hold. The fix rounds introduced two Stale comments (Claims 5 and 17) and one unrealizable example (Claims 13 and 28).
- **Out of scope:** Behaviour under `scripts/confine-tests.sh` and GNU parallel process groups on the host. Re-running the full fast suite (its count was verified, not its pass). Code-quality judgments.
- **Escalate:** None. All findings are for-author comment and doc fixes; nothing is blocking-grade.
- **Questions/Decisions:** Execution logs are in `/home/node/.claude/jobs/34c110b8/tmp/cfc3-r3/`, not `docs/reviews/execution-logs/`, and hallucination-patterns.md was not appended to. Both follow from the review rule to edit no file but this report. Claim 28 is a misstatement about an example, not a fabricated symbol, so it would not qualify for the log anyway.
