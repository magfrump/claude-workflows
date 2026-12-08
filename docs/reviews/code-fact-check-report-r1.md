Commit: d6fb1187

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-test-run-resume (branch feat/test-run-resume)
**Scope:** branch diff `git diff main...HEAD` (merge base 0da91d33, HEAD d6fb1187), docs/reviews excluded; plus the commit messages of main..HEAD. Final confirming pass, Stage 1 replicate r1.
**Checked:** 2026-12-08
**Total claims checked:** 34 (31 numbered, with 4 and 31 split into sub-claims)
**Summary:** 24 verified, 4 mostly accurate, 2 stale, 3 incorrect, 1 unverifiable

Execution logs (captured output, one file per probe, with a matching `.ts` file holding the UTC start time and command) are under `/home/node/.claude/jobs/34c110b8/tmp/cfc3-r1/logs/`, called `LOGS/` below. The probe scripts are the `probe-*.txt` files next to it. Every probe ran in a temp copy (`git archive HEAD`) or a temp fixture repo under `/home/node/.claude/jobs/34c110b8/tmp/cfc3-r1/`, never in `/workspace/.bats`. The probes left no processes running; this was checked with `pgrep`/`ps` afterwards.

Hallucination-pattern log (`docs/reviews/hallucination-patterns.md`, 11 entries) checked. Its test-count entries ("2481 ok", "85 tests", "mode1-equiv 33") are the nearest pattern to this branch's commit-message figures. Every figure below was recounted with `bats --count` or a re-run, and none repeats the pattern. The one Incorrect harvested here (claims 13 and 29) is an invalid worked example, not a fabricated symbol, so it does not qualify for the log. In any case this pass edits no other file.

---

## Claim 1: "`scripts/run-tests.sh --help` says how" (to stop a stuck run)

**Location:** `guides/test-hermeticity.md:144`
**Type:** Reference / Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers what `run-tests.sh --help` prints at HEAD about stopping a run; does not establish what the report's Next line says (claim 25).

The guide sentence was added in f4f3fe78. At that commit the `--resume` help did carry the advice (`git show f4f3fe78:scripts/run-tests.sh`, lines 51-58: "To end a stuck test, kill that test's own process … To stop the whole run, TERM its process group (kill -TERM -- -<pgid>; …)"). d4f0ae69 (A11) moved that advice out of the help. HEAD's help only points to the report:

```
# scripts/run-tests.sh:50-52
#             A Ctrl-C'd run cannot be resumed: bats deletes its log.
#             scripts/test-run-report.sh reports a run's results so far and,
#             while it runs, how to stop a stuck test or the whole run.
```

`bash scripts/run-tests.sh --help | grep -i -E 'TERM|group|kill|Ctrl-C|stop'` finds no process-group or kill instruction, only the Ctrl-C line and the pointer. The precise sentence would be: "`scripts/test-run-report.sh`, run while the run goes, says how."

Command: `cd <temp copy> && bash scripts/run-tests.sh --help | grep -n -i -E 'TERM|group|kill|Ctrl-C|stop'`, exit 0, 2026-12-08T22:11:39Z.

**Evidence:** `guides/test-hermeticity.md:144`, `scripts/run-tests.sh:39-52`, `LOGS/help-and-exit2.out`

---

## Claim 2: "send its output to a file … `scripts/test-run-report.sh` reports the results so far from the run log, while the run goes or after it stopped, and `scripts/run-tests.sh --resume` (under the same wrapper) runs only the tests a stopped run left without a result. Stop a stuck run by its process group, never with Ctrl-C, which makes bats delete the log"

**Location:** `guides/test-hermeticity.md:144`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the report working mid-run and after a stop, --resume running only result-less tests, group TERM stopping the run with its log kept, and SIGINT deleting the log, all run with bats 1.8.2 and no confinement wrapper. Does not establish the same behaviour under `scripts/confine-tests.sh` (bwrap `--unshare-pid` or `unshare -rn`), which was not run here.

Probes (fixture repo, real bats 1.8.2):
- The report during a hung run printed "Run log: … (in progress)" and exit 0. After a group TERM it printed "(stopped before its end) … Recorded 4 of 6 tests" (`LOGS/probe-leaf.out`, `LOGS/probe-group.out`).
- `--resume` printed `1..2` and ran only h3 and h4 (`LOGS/probe-resume.out`).
- `kill -INT -- -<pgid>` left `.bats/.bats/run-logs/` empty, from bats' `rm "$BATS_RUNLOG_FILE"` (`/usr/libexec/bats-core/bats-exec-suite:354-357`, quoted in claim 15) (`LOGS/probe-int.out`).

Commands: `bash probe-leaf.txt`, `probe-int.txt` (timeout 120-150), and the group TERM on a live run, 2026-12-08T22:06-22:08Z. Exit codes are in each log.

**Evidence:** `guides/test-hermeticity.md:144`, `LOGS/probe-leaf.out`, `LOGS/probe-group.out`, `LOGS/probe-resume.out`, `LOGS/probe-int.out`

---

## Claim 3: Q-429's stop advice: "kill that test's own process, the leaf under `bats-exec-test` in `ps -ef --forest`: bats ends that test and goes on, recording it as the test returns (usually failed; check it in the report). To stop the whole run, TERM its process group: `kill -TERM -- -<pgid>`, with the pgid from `ps -o pgid= -p <bats pid>`. A TERM to the bats process alone leaves the run and its lock alive. Never Ctrl-C, which makes bats delete the log." and "rerun the same line with `--resume` … (it appends to the same output file)"

**Location:** `docs/working/questions.md:166`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers each stop method's effect on the run, the lock and the log, in an unconfined fixture run, plus the `>>` append. Does not establish the process tree or signal delivery inside `confine-tests.sh`'s bwrap/unshare wrapper, which `exec`s (`scripts/confine-tests.sh:253,285,292`) and so should not add a process, but was not run.

Probe results:
- **Leaf kill.** At h2 the forest showed `bats-exec-test` → `sleep 30` as the leaf. Killing a foreground leaf (h3, `sleep 30`) gave `not ok 3 h3 … failed with status 143`, and bats went on to h4. Killing h2's leaf, a backgrounded `sleep 30 &` followed by `wait`, gave `ok 2 h2` (passed), because bare `wait` returns 0. So "usually failed" is the accurate hedge (`LOGS/probe-leaf.out`).
- **TERM to bats alone.** After `kill -TERM 224779` (the main bats), `bats-exec-suite`, `bats-exec-file`, `bats-exec-test` and `sleep 30` were still alive and the lock was HELD (`LOGS/probe-batsonly2.out`).
- **Group TERM.** After `kill -TERM -- -224776`, no process remained in the group, the lock was FREE, and the log was kept with 4 lines (`LOGS/probe-group.out`).
- **SIGINT to the group.** The log was deleted and the run-log directory was empty (`LOGS/probe-int.out`).
- **Append.** The command line uses `>> .bats/q429-run.out 2>&1` (`docs/working/questions.md:169`), so rerunning it with `--resume` appends.

**Evidence:** `docs/working/questions.md:166-169`, `LOGS/probe-leaf.out`, `LOGS/probe-batsonly2.out`, `LOGS/probe-group.out`, `LOGS/probe-int.out`

---

## Claim 4a: "about 1,200 of the 2,807 tests, with the same 23 failures: 3 in `auto-approve-allowed-commands.bats`, 6 … in `cc-isolated-functions.bats`, 13 in `guides-paste-check.bats`, 1 in `scripts/board.bats`" (internal arithmetic and test total)

**Location:** `docs/working/questions.md:172`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers 3+6+13+1 = 23 and the 2,807 total being main's ungated suite count. Does not establish that a host run's report gating matched this container's, and does not establish the host results themselves (4b).

3+6+13+1 = 23. At 5f42828d the ungated suite counts 2812 (`LOGS/probe-fastcount.out`). That commit added the 5 first `--resume` tests, which leaves 2807 for main's tip. The named test `floor fails closed when main's walk fails…` exists (`test/scripts/build-loop-check.bats:298`: `@test "floor fails closed when main's walk fails, saying where, …`).

Command: `timeout 300 bash probe-fastcount.txt` (runner gating rules replicated, `bats --count`), exit 0, 2026-12-08T22:09Z.

**Evidence:** `docs/working/questions.md:172`, `test/scripts/build-loop-check.bats:298`, `LOGS/probe-fastcount.out`

## Claim 4b: The host runs' outcomes (the failures recorded, "sat on that same test for 15+ minutes", "passes in about a second without confinement")

**Location:** `docs/working/questions.md:172`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Low
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers nothing beyond the claim's existence; host-run outcomes need the host's run logs.

paraphrased — no quote available because the claim reports results of host runs (WSL, under confinement) whose logs are not in this container. Verifying it needs the host's `.bats/.bats/run-logs/` and `q429-run.out`.

**Evidence:** `docs/working/questions.md:172`

---

## Claim 5: Q-438 "[1] waive to ~650 at the first review (491 lines with two reds open), raised to ~720 after the fix round (702 lines)", and d4f0ae69's "720 changed code lines"

**Location:** `docs/working/questions-archive.md:13312`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the three line counts under pr-prep step 1a's command; does not establish the owner's answer itself (a record of a conversation).

Step 1a's command (`workflows/pr-prep.md:91`) against main gave 5f42828d = 491, f4f3fe78 = 702, d4f0ae69 = 720, HEAD = 720.

Command: `git diff --numstat main...$c -- ':(top)' ':(top,exclude)docs/' ':(top,exclude)runs/' ':(top,exclude,glob)test/skills/*/output/**' | awk '{n+=$1+$2} END{print n+0}'`, cwd the worktree, exit 0, 2026-12-08T22:10Z. Output inline in this session (491/702/720/720); the command is deterministic and re-runnable.

**Evidence:** `docs/working/questions-archive.md:13312`, `workflows/pr-prep.md:91`

---

## Claim 6: "A log line is "<state> <absolute file>\t<encoded test name>", <state> being passed, failed, or "status-filtered <filter>": a test a --filter-status run (--failed, --resume) did not run because of its result in the log before, or one bats carried over from that log's own status-filtered lines for the same filter."

**Location:** `scripts/lib/run-log.sh:8-12`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers bats 1.8.2's writers of run-log lines; does not establish other bats versions.

```bash
# /usr/libexec/bats-core/bats-exec-test:186
    printf "%s %s\t%s\n" "$state" "$BATS_TEST_FILENAME" "$BATS_TEST_NAME" >>"$BATS_RUNLOG_FILE"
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

`last_filtered_tests` is filled only from `"status-filtered $filter_status"*` lines (`bats-exec-suite:247-248`), i.e. the same filter.

**Evidence:** `/usr/libexec/bats-core/bats-exec-test:186`, `/usr/libexec/bats-core/bats-exec-suite:240-274`

---

## Claim 7: "run_log_newest <dir>: the newest run log's name, or empty. bats takes the first name of `ls -1r` in <dir>, whatever its suffix; listing only *.log is the same pick while the runner keeps <dir> to logs (the fold's temp file is elsewhere). `sed -n 1p` reads all input, so sort cannot SIGPIPE."

**Location:** `scripts/lib/run-log.sh:14-21`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the pick with *.log plus a non-.log file, a missing dir, and the fold temp path; does not establish ls/sort collation agreeing in every locale (both sort by the same locale).

bats picks `ls -1r` (`bats-exec-suite:227`: `read ... < <(ls -1r "$BATS_RUN_LOGS_DIRECTORY")`). The probe ran on a dir holding `…UTC.log`, `…UTC-1.log` and `zz.tmp`: run_log_newest gave `2000-01-01 00:00:01 UTC.log`, while `ls -1r` gave `zz.tmp`. That is exactly the qualifier the comment states. A missing dir returned empty with rc 0. The fold's temp file is `mktemp "$REPO_ROOT/.bats/fold.XXXXXX"` (`scripts/run-tests.sh:322`), outside `.bats/.bats/run-logs/`.

Command: `timeout 60 bash probe-lib.txt`, exit 0, 2026-12-08T22:08Z.

**Evidence:** `scripts/lib/run-log.sh:18-21`, `scripts/run-tests.sh:322`, `LOGS/probe-lib.out`

---

## Claim 8: run_log_folded: each status-filtered line whose test has a result in <prev> is "replaced by that result line, printed once however often bats listed the test. A status-filtered line whose test has no result in <prev> is printed as it is, as often as it occurs. With no <prev> file, <log> as it is."

**Location:** `scripts/lib/run-log.sh:23-27`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers normal, missing, empty and directory (`prev_log` empty) <prev>, duplicate resolved lines and duplicate unresolved lines; does not establish behaviour when <prev> itself holds two result lines for a test (the last one wins in `r[t]`).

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

In the probe, a log with test_x listed twice was folded over a prev holding x passed and y failed. It printed `passed … test_x` once, `failed … test_y`, the unresolved `status-filtered missed … test_z` twice, and the trailing result lines unchanged. A missing prev, an empty prev, and `"$RUN_LOG_DIR/"` (a directory, which is what the call gets when `prev_log` is empty) each returned the log byte-for-byte (`LOGS/probe-lib.out`). awk here is mawk (`/usr/bin/mawk`).

**Evidence:** `scripts/lib/run-log.sh:33-53`, `LOGS/probe-lib.out`

---

## Claim 9: "FILENAME, not NR == FNR, tells the files apart: bats can leave an empty log (a --failed run killed before its first test ends), and with an empty <prev> NR == FNR would hold for every line of <log>."

**Location:** `scripts/lib/run-log.sh:39-41`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the NR == FNR failure mode (it is real and the fix holds) and when bats leaves an empty log. Does not establish other ways an empty log arises.

The mechanism is right. bats creates the new log as soon as a filtered run starts, because the carry-over loop's redirect `done >>"$BATS_RUNLOG_FILE"` (`bats-exec-suite:272-274`) opens the file even when the loop has nothing to write. The NR == FNR failure is also real: with it put back, the new test fails with "Recorded 0 of 2 tests" (`LOGS/mut-nrfnr.out`).

The qualifier is missing, though. A killed `--failed` run leaves an empty log only when it filtered no test, i.e. no test of the files it re-ran had passed before. When some had passed, bats writes their `status-filtered failed` lines at the start, before any test runs.

Probe: a `--failed` run, hung in its first test, after a prev log holding only failures had a 0-byte log. The same run after a prev log that also held a pass had 98 bytes: `status-filtered failed … test_p1` (`LOGS/probe-empty.out`).

Precise version: "(a --failed run killed before its first test ends, when none of the tests it selected had passed)".

Commands: `timeout 120 bash probe-empty.txt` (the probe exited 1 only because a final `pgrep` found no leftover processes), 2026-12-08T22:08:33Z. The mutation run was `sed -i 's/FILENAME == ARGV\[1\]/NR == FNR/' scripts/lib/run-log.sh; timeout 300 bats -f 'previous log is empty' test/scripts/run-tests.bats`, exit 1, 2026-12-08T22:06Z.

**Evidence:** `scripts/lib/run-log.sh:39-52`, `/usr/libexec/bats-core/bats-exec-suite:272-274`, `LOGS/probe-empty.out`, `LOGS/mut-nrfnr.out`

---

## Claim 10: run_log_results: "one line per test of the files <last-run> lists, "<state>\t<file>\t<encoded name>", from <log> folded over <prev>; the last line wins for a test written twice. Its line count is the number of tests the run recorded. The runner's --failed and --resume checks, its --failed file pick and the report all read a run's results through it."

**Location:** `scripts/lib/run-log.sh:55-60`
**Type:** Behavioral / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers dedup and last-wins, the last-run file filter (`FNR > 2`), empty log and empty prev, and the three call sites. Does not establish how a test name containing a tab would behave (bats encodes names, so none does).

```bash
# scripts/lib/run-log.sh:63-68
  run_log_folded "$log" "$prev" |
    sed -nE 's/^(passed|failed|status-filtered [a-z]+) (.*)$/\1\t\2/p' |
    awk -F'\t' 'FILENAME == ARGV[1] { if (FNR > 2) want[$0] = 1; next }
                ($2 in want) { r[$2 "\t" $3] = $1 }
                END { for (k in r) print r[k] "\t" k }' "$last_run" - |
    sort -t$'\t' -k2,2 -k3,3
```

In the probe, test_w was written `passed` and then `failed`, and the output shows `failed … test_w` (last wins). An empty log gave no lines, rc 0 (`LOGS/probe-lib.out`).

Callers: `scripts/run-tests.sh:331` (the checks), `scripts/run-tests.sh:486` (the file pick, `awk -F'\t' '$1 == "failed" { print $2 }' <<< "$results"`), and `scripts/test-run-report.sh:74`.

**Evidence:** `scripts/lib/run-log.sh:61-69`, `scripts/run-tests.sh:331,486`, `scripts/test-run-report.sh:74`, `LOGS/probe-lib.out`

---

## Claim 11: "The two test lines bats 1.8.2's preprocessor recognises, copied from bats-preprocess: `@test "name" {` (BATS_TEST_PATTERN) and `fn() { # @test` (BATS_TEST_PATTERN_COMMENT, unanchored as there)."

**Location:** `scripts/lib/run-log.sh:71-75`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers that the two regexes equal bats-preprocess's, character for character; does not establish other bats versions.

```bash
# /usr/libexec/bats-core/bats-preprocess:34-35
BATS_TEST_PATTERN="^[[:blank:]]*@test[[:blank:]]+(.*[^[:blank:]])[[:blank:]]+\{(.*)\$"
BATS_TEST_PATTERN_COMMENT="[[:blank:]]*([^[:blank:]()]+)[[:blank:]]*\(?\)?[[:blank:]]+\{[[:blank:]]+#[[:blank:]]*@test[[:blank:]]*\$"
```

These are the same as `RUN_LOG_TEST_RE` and `RUN_LOG_TEST_RE_COMMENT` (`scripts/lib/run-log.sh:74-75`); the `\$` in the double-quoted source is a literal `$`. The comment pattern is unanchored in both.

**Evidence:** `scripts/lib/run-log.sh:74-75`, `/usr/libexec/bats-core/bats-preprocess:34-35`

---

## Claim 12: "run_log_encode <name> <var>: set <var> to bats 1.8.2's log name for a test named <name>, a copy of bats_encode_test_name in bats-preprocess. Encoding a known name and matching it is exact"

**Location:** `scripts/lib/run-log.sh:82-84`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers byte-equal output against bats-preprocess for every test of the repo in C.UTF-8 and C; does not establish locales other than those two.

The function bodies match. The only differences are local variable names (`hex` against `hex_code`, an inlined `${#name}`) and the quoting `"'$char"` against `\'"$char"`, which produce the same argument (`bats-preprocess:4-32` against `run-log.sh:86-107`).

Run over all 155 tracked `.bats` files (3006 tests, a superset of test/'s 2851), the names from `bats-preprocess` and from `run_log_names` were identical. The counts matched too: C.UTF-8 `files_differing=0`, C `files_differing=0`, and `bats --count` = 3006 = the run_log_count sum.

Command: `timeout 300 bash probe-enc.txt`, exit 0, 2026-12-08T22:09Z.

**Evidence:** `scripts/lib/run-log.sh:86-107`, `/usr/libexec/bats-core/bats-preprocess:4-32`, `LOGS/probe-enc.out`

---

## Claim 13: "decoding a log name is not, as "-e91" can be U+0E91 or "é" followed by "1"."

**Location:** `scripts/lib/run-log.sh:84-85`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the comment's specific example in C.UTF-8 and C; does not dispute the general point that decoding is ambiguous.

Neither character encodes to `-e91` in either locale. The encoder hex-escapes only characters that fail `[[:alnum:]]` (`run-log.sh:98-102`). In C.UTF-8 both U+0E91 and "é" match `[[:alnum:]]`, so they pass through unencoded: `U+0E91 -> test_ຑ ; e-acute+1 -> test_é1`. In C they are escaped byte by byte: `test_-e0-ba-91` and `test_-c3-a91`.

A real case needs a non-alnum character: e.g. "§1" encodes to `test_-a71` in C.UTF-8 (`LOGS/enc-ambig.out`), and a decoder cannot tell `-a7`+"1" from a three-digit escape `-a71`. d4f0ae69 introduced the example as a fix for review row C14 (claim 29).

Command: `LC_ALL=<loc> bash -c 'source scripts/lib/run-log.sh; run_log_encode …'` for C.UTF-8 and C, exit 0, 2026-12-08T22:11:49Z.

**Evidence:** `scripts/lib/run-log.sh:84-85,94-104`, `LOGS/enc-ambig.out`

---

## Claim 14: "run_log_names <file> [--count]: print "<encoded name>\t<name>" for each test of a .bats file, found and named as bats' preprocessor does (either test line, quotes around the name stripped, CRs dropped); with --count, only how many there are." and run_log_count "how many tests bats would find"

**Location:** `scripts/lib/run-log.sh:77-79,109-112`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the repo's 3006 tests and the fixture with both forms; does not establish files holding NUL bytes (bats reads with `$(<file)`, this with `read`) or a `BATS_TEST_FILTER`.

The quote stripping and CR drop copy `bats-preprocess:81-84`: `line="${line//$'\r'/}"`, then `name="${BASH_REMATCH[1]#[\'\"]}"` and `name="${name%[\'\"]}"`. `run_log_names` has the same lines (`run-log.sh:116-121`). The new bats test "test-run-report.sh names failed tests exactly, … the # @test form included" passed (`LOGS/bats-run-tests.out`), and so did the probe over the whole repo (claim 12).

**Evidence:** `scripts/lib/run-log.sh:113-127`, `/usr/libexec/bats-core/bats-preprocess:79-87`, `LOGS/probe-enc.out`, `LOGS/bats-run-tests.out`

---

## Claim 15: --resume help: "run, in the files it selected, only the tests its log holds no result for (bats --filter-status missed). Like --failed it takes no category flag and no FILE, and combines with --jobs; it cannot be combined with --failed (exit 2). Exits 1 when no run is recorded or the last run left no log of its own; 0 with a message when the last run recorded every test. A file .bats/last-run names must still be a .bats file under test/ (else exit 1); one since removed is left out with a warning. … A Ctrl-C'd run cannot be resumed: bats deletes its log."

**Location:** `scripts/run-tests.sh:39-52`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers each listed exit path and the Ctrl-C deletion. Does not establish that the list of exit-1 causes is complete: the runner also exits 1 when the lock is busy, when no file of last-run still exists (`run-tests.sh:367-370`), and through bats' own status for failing tests.

The code paths are:
- usage errors exit 2 (`run-tests.sh:199-208`)
- no log or no last-run exits 1 (`:305-308`)
- `last_log == prev_log` exits 1 (`:311-314`)
- "recorded all … nothing to resume" exits 0 (`:348-351`)
- a removed file gives a WARNING and `continue` (`:357-360`)
- a `test_file_path` failure exits 1 (`:361-364`)

All six are covered by the new tests, which pass (`LOGS/bats-run-tests.out`, 1..47, 0 not ok). On Ctrl-C:

```bash
# /usr/libexec/bats-core/bats-exec-suite:354-357
  if [[ -d "$BATS_RUN_LOGS_DIRECTORY" && -n "${BATS_INTERRUPTED:-}" ]]; then
    # aborting a test run with CTRL+C does not save the runlog file
    rm "$BATS_RUNLOG_FILE"
  fi
```

The SIGINT probe confirmed the deletion, and `--resume` was then refused (busy lock at first; with no own log it is the `:311` path) (`LOGS/probe-int.out`).

Command: `timeout 600 bats test/scripts/run-tests.bats test/skills/eval-helpers-gating.bats`, cwd temp copy, exit 0, 2026-12-08T22:06:01Z.

**Evidence:** `scripts/run-tests.sh:199-214,303-373`, `LOGS/bats-run-tests.out`, `LOGS/probe-int.out`

---

## Claim 16: "Resumed logs" header: the runner folds the newest log before --failed or --resume reads it; "That log was folded before its own successor started, so one level suffices, provided every log of the chain is still there … A folded log holds a result for every test bats ran … An unresolved "status-filtered missed" line may hide an earlier failure, so --failed refuses such a log. For a log --failed wrote, folding changes no outcome (filtered as passed is written as passed); for a resumed log it lets --failed see the failures."

**Location:** `scripts/run-tests.sh:89-100`
**Type:** Behavioral / Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the fold running before bats is exec'd, the one-level chain over two resumes, and --failed after a resume re-running only failures. Does not establish the edge case of a prev log holding both a pass and a fail line for one test (same-second append), where bats' binary search and the fold's last-wins could disagree.

The fold (`run-tests.sh:320-328`) runs before `last-run` is rewritten with `prev-log=$(newest_log)` (`:547-551`) and before `exec bats` (`:557`). So the log a successor filters from has always been folded first.

In the probe, after a TERM'd run and a `--resume`, `--failed` folded the resume log in place: the 4 `status-filtered missed` lines became `passed a1 / failed a2 / passed h1 / passed h2`. It then re-ran only a2 and h4 (`1..2`) (`LOGS/probe-resume.out`, `LOGS/probe-fold-after.out`). The test "--resume of a killed resume finishes the run with every earlier result kept" passes.

For a --failed log, bats' `failed` filter skips exactly the tests in `passed_tests` (`bats-exec-suite:206-208`), so their resolved line is `passed`.

**Evidence:** `scripts/run-tests.sh:89-100,315-331,547-557`, `/usr/libexec/bats-core/bats-exec-suite:204-274`, `LOGS/probe-resume.out`, `LOGS/probe-fold-after.out`

---

## Claim 17: "test_file_path <arg>: print <arg> (absolute, or relative to the repo root) fully resolved, or say why it is not a test file and return 1. … --resume checks .bats/last-run's files with it too."

**Location:** `scripts/run-tests.sh:232-236`
**Type:** Behavioral / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers both callers and the outside-test/ refusal; does not establish TOCTOU behaviour between the check and bats' read.

Callers: `run-tests.sh:260` (FILE args) and `:361` (`path="$(test_file_path "$file")" || {`). In the mutation, `:361` was replaced with `path="$file"; false && {`. "--resume refuses a .bats/last-run that names a file outside test/" then failed at `[ "$status" -eq 1 ]` (`LOGS/mut-lastrunpath.out`).

Command: `timeout 300 bats -f 'names a file outside test' test/scripts/run-tests.bats` in a mutated copy, exit 1, 2026-12-08T22:11Z.

**Evidence:** `scripts/run-tests.sh:237-264,355-366`, `LOGS/mut-lastrunpath.out`

---

## Claim 18: "The temp file sits outside the log directory … The temp file is removed if the fold fails, and the folded log keeps the log's own mode (mktemp creates 0600)."

**Location:** `scripts/run-tests.sh:315-319`
**Type:** Error-handling / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the success path's mode and leftover check and, by reading, the failure path. A failing fold was not injected.

```bash
# scripts/run-tests.sh:322-327
    fold_tmp="$(mktemp "$REPO_ROOT/.bats/fold.XXXXXX")"
    trap 'rm -f -- "$fold_tmp"' EXIT
    run_log_folded "$RUN_LOG_DIR/$last_log" "$RUN_LOG_DIR/$prev_log" > "$fold_tmp"
    chmod --reference="$RUN_LOG_DIR/$last_log" -- "$fold_tmp"
    mv -f -- "$fold_tmp" "$RUN_LOG_DIR/$last_log"
    trap - EXIT
```

With `set -euo pipefail` (`:146`), a failing awk, chmod or mv exits the script and the EXIT trap removes the temp file. That part was read, not run. After a real fold, the folded log is `-rw-r--r--` and `.bats/` holds no `fold.*` (`LOGS/probe-fold-after.out`).

**Evidence:** `scripts/run-tests.sh:146,320-328`, `LOGS/probe-fold-after.out`

---

## Claim 19: "an unresolved missed line may hide an earlier failure that --failed would then skip" (and the refusal)

**Location:** `scripts/run-tests.sh:339-345`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the guard and its test; does not establish unresolved `status-filtered failed` lines, which the guard does not count (those were passes).

bats treats a `status-filtered missed` line in a `failed` run as "ignore other status-filtered lines" (`bats-exec-suite:250`), so that test is not in `passed_tests` and would run. With the guard disabled (`if false; then`), "--failed refuses a resumed log whose earlier results are gone" failed (`LOGS/mut-unresolved.out`).

Command: `timeout 300 bats -f 'earlier results are gone' test/scripts/run-tests.bats` in a mutated copy, exit 1, 2026-12-08T22:11Z.

**Evidence:** `scripts/run-tests.sh:339-345`, `LOGS/mut-unresolved.out`

---

## Claim 20: "# Log lines are "failed <absolute file>\t<test id>"."

**Location:** `scripts/run-tests.sh:485`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the comment against the line under it; does not affect behaviour.

The comment is unchanged from main (`git show main:scripts/run-tests.sh`, line 384), where the code ran `sed -n 's/^failed //p' "$RUN_LOG_DIR/$last_log" | cut -f1`. The line under it now reads `run_log_results`' output:

```bash
# scripts/run-tests.sh:486
  failed_files="$(awk -F'\t' '$1 == "failed" { print $2 }' <<< "$results" | sort -u)"
```

Those lines are `"<state>\t<file>\t<encoded name>"` (`run-log.sh:55-56`). On the raw log format the comment describes, `$1 == "failed"` would never match. Precise version: "Result lines are "failed\t<absolute file>\t<test id>" (run_log_results)."

**Evidence:** `scripts/run-tests.sh:485-486`, `scripts/lib/run-log.sh:55-56`

---

## Claim 21: Report header: "It prints how many of the run's tests have a result and how many failed, which files are complete, partway or not started, each failed test's file and name, and the command that comes next: --resume when the run stopped before its end, --failed when it ended with failures."

**Location:** `scripts/test-run-report.sh:9-12`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the stopped, ended-with-failures and all-passed branches; does not establish the per-file totals after a suite edit (a documented limit, override-log row).

The branches are at `test-run-report.sh:696-704`: running prints the wait advice, incomplete prints `--resume`, failures print `--failed`, otherwise "Every test passed.". Output from the probes: "Next: scripts/run-tests.sh --resume runs the tests without a result" after a group TERM (`LOGS/probe-group.out`); "Failed (1): test/alpha.bats: a2" (`LOGS/probe-group.out`). The bats tests assert the --failed and "Every test passed." lines (`LOGS/bats-run-tests.out`).

**Evidence:** `scripts/test-run-report.sh:91-104,678-704`, `LOGS/probe-group.out`, `LOGS/bats-run-tests.out`

---

## Claim 22: "It writes nothing and does not wait for the run lock; to say whether a run is in progress it tries the lock for an instant, so a run started in that instant can exit 1 with "another run-tests.sh run is in progress"."

**Location:** `scripts/test-run-report.sh:16-19`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the script's own writes and the lock probe; does not establish that `flock` opening an existing file never changes its timestamps (it opens it, which writes nothing).

```bash
# scripts/test-run-report.sh:59-62
if [[ -f "$RUN_LOCK" ]] && command -v flock > /dev/null &&
   ! flock -n "$RUN_LOCK" true 2>/dev/null; then
  state=running
fi
```

The runner's matching path is `if ! flock -n 9; then echo "another run-tests.sh run is in progress in this checkout" >&2; exit 1` (`scripts/run-tests.sh:288-291`). No redirection to a file and no `mv`/`rm`/`mkdir` occurs in the report (paraphrased — no quote available because the claim covers absence of code: `grep -n -E '>[^&]|mv |rm |mkdir|touch' scripts/test-run-report.sh` matches only `>&2`, `> /dev/null` and process substitutions).

**Evidence:** `scripts/test-run-report.sh:57-62`, `scripts/run-tests.sh:286-292`

---

## Claim 23: "A file's test total is counted from the file as it is now, with the @test pattern bats' preprocessor uses (run_log_count), so it runs no bats and no test code; … A failed test's name is found by encoding each name in its file as bats does and matching (run_log_names); a name no longer in the file shows in bats' encoding."

**Location:** `scripts/test-run-report.sh:21-26`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the counter and name lookup (claims 12 and 14) and the fallback; does not establish per-file totals agreeing after edits (documented limit).

```bash
# scripts/test-run-report.sh:691
    echo "  ${f#"$REPO_ROOT"/}: ${name_of["$f"$'\t'"$id"]:-$id}"
```

The fallback is the raw encoded `$id`. `run_log_count` calls only `run_log_names` (`run-log.sh:78-80`), which is pure bash `read`/`=~`, with no `bats` call.

**Evidence:** `scripts/test-run-report.sh:654-668,678-693`, `scripts/lib/run-log.sh:78-127`, `LOGS/probe-enc.out`

---

## Claim 24: "Exit status: 0 when a report was printed, 1 when there is no recorded run, 2 for a bad argument."

**Location:** `scripts/test-run-report.sh:28-29`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the exit 1, exit 2 and no-own-log paths; does not establish exit codes from `set -e` failures.

Exit 2: `bash scripts/test-run-report.sh --bogus` printed "Usage: scripts/test-run-report.sh", rc=2 (`LOGS/help-and-exit2.out`, 2026-12-08T22:11:39Z). Exit 1 with a missing last-run is asserted by the passing test (`run-tests.bats`, "--resume after a complete run has nothing to do; with no run it is an error").

The gap is a third outcome: when last-run exists but there is no log, or the newest log is the previous run's (a run killed before any test ended, or Ctrl-C'd), the script prints one line instead of a report and still exits 0:

```bash
# scripts/test-run-report.sh:64-71
if [[ -z "$last_log" || "$last_log" == "$prev_log" ]]; then
  if [[ "$state" == running ]]; then
    echo "A run is in progress and no test has ended yet (${#files[@]} files, ${expected:-?} tests)."
  else
    echo "The last run left no log of its own: it was stopped before any test ended, or a Ctrl-C deleted it. Run the tests again."
  fi
  exit 0
fi
```

The probe hit this path ("A run is in progress and no test has ended yet (2 files, 6 tests)." report exit=0, `LOGS/probe-int.out`). Precise version: "0 when a report or a no-results-yet message was printed".

**Evidence:** `scripts/test-run-report.sh:28-29,38-50,64-71`, `LOGS/help-and-exit2.out`, `LOGS/probe-int.out`

---

## Claim 25: Report Next line while running: "To end a stuck test, kill that test's own process (the leaf under bats-exec-test in ps -ef --forest); bats ends the test and goes on, recording it as the test returns (usually failed). To stop the run, TERM its process group: kill -TERM -- -<pgid> (ps -o pgid= -p <bats pid>); a TERM to the bats process alone leaves the run and its lock alive. Not Ctrl-C, which makes bats delete this log. Then scripts/run-tests.sh --resume."

**Location:** `scripts/test-run-report.sh:697`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Same as claim 3 (unconfined runs). Note that `ps` shows two processes named `bats`: the main one and the pipeline's validator subshell. Both are in the same process group, so either gives the right pgid. Does not establish the confined process tree.

The text is the same advice as Q-429. The same probes apply: leaf kill (foreground: failed 143; `sleep &`+`wait`: passed), TERM to bats alone (run and lock alive), group TERM (all ended, lock free, log kept), SIGINT (log deleted).

**Evidence:** `scripts/test-run-report.sh:696-697`, `LOGS/probe-leaf.out`, `LOGS/probe-batsonly2.out`, `LOGS/probe-group.out`, `LOGS/probe-int.out`

---

## Claim 26: Test helpers' comments: hang_fixture "second test parks in a sleep … while $T/hang exists and passes otherwise, and whose third fails"; kill_hung_run "The TERM goes to timeout, which passes it to the whole process group (a TERM to bats alone would leave the run and its lock)"; "Only the two failures re-run: the earlier segment's passes were folded in as passes, not left as bats' result-less status-filtered lines"; "The resume hangs at h2 again and is killed: its log holds only bats' status-filtered lines for the three tests the first run recorded"; "The killed run's log, the only record of alpha flaky's failure."

**Location:** `test/scripts/run-tests.bats:515-818`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the comments of the new section other than the empty-log one (claim 27); does not establish the tests' strength beyond the two mutations run.

All 10 new tests pass in 1..47, 0 not ok (`LOGS/bats-run-tests.out`). The fixture's `if [ -f …/hang ]; then sleep 20 & …; wait; fi` passes without the file. The timeout claim matches the group-TERM probe and the asserted `rc 143`. Without the fold, bats' `failed` filter ignores `status-filtered missed` lines (`bats-exec-suite:250`), so those passes would re-run (paraphrased — no quote available because this is inferred from the filter code plus the folded-log probe, not a separate unfolded run).

**Evidence:** `test/scripts/run-tests.bats:515-818`, `/usr/libexec/bats-core/bats-exec-suite:240-260`, `LOGS/bats-run-tests.out`, `LOGS/probe-group.out`

---

## Claim 27: Test name and comment: "a resume whose previous log is empty (a --failed run killed before its first test ended)" / "What such a --failed run leaves: an empty log of its own, and last-run naming the log it filtered from."

**Location:** `test/scripts/run-tests.bats:734-738`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers when bats leaves the simulated state; does not affect what the test checks (the fold with an empty prev).

This has the same missing qualifier as claim 9. A killed --failed run leaves an empty log only when none of its selected tests had passed. The fixture's earlier run passed both tests, so a real --failed run there would have exited 0 "nothing to re-run" without starting bats (`scripts/run-tests.sh:495-498`). The state is a simulation of a case that does occur, as `LOGS/probe-empty.out` shows (0 bytes when everything had failed).

**Evidence:** `test/scripts/run-tests.bats:734-753`, `LOGS/probe-empty.out`

---

## Claim 28: d4f0ae69 body: "New test; with NR == FNR put back, it fails." "Gate, each suite's own plan line: run-tests.bats + eval-helpers-gating.bats 1..47, 0 not ok; fast suite 1..2435, 0 not ok …; health-check.bats 1..40 … The encoder and the counter match bats-preprocess for all 2851 tests (C.UTF-8 and C), 0 differences." "720 changed code lines."

**Location:** commit `d4f0ae69` (message body)
**Type:** Configuration / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers every figure, recounted or re-run at HEAD, whose code tree equals d4f0ae69's outside docs/reviews. Does not establish the health-check.bats pass (only its 1..40 plan count) or the shellcheck/hermeticity-lint claims, which were not re-run.

- 1..47, 0 not ok, exit 0 (`LOGS/bats-run-tests.out`).
- The fast suite was re-run with `scripts/run-tests.sh --fast --jobs 8` in the temp copy, started 2026-12-08T22:10:58Z, exit 1. It printed `1..2435`: 2433 ok, 2 not ok (`LOGS/fast-suite.out`).
  - The two failures come from the environment, not the branch: the temp copy is a `git archive` extract, not a git checkout. `convention-migrations.bats` failed with "fatal: not a git repository", and `eval-helpers-freshness.bats` failed on the "tracked, not gitignored" check.
  - Re-run in the worktree (a real checkout): `timeout 300 bats test/scripts/convention-migrations.bats test/skills/eval-helpers-freshness.bats` gave 1..48, 0 not ok, exit 0, 2026-12-08T22:15:42Z (`LOGS/fast-2files.out`; the run left `git status` unchanged).
  - The plan count is 2435 at all three commits (`LOGS/probe-fastcount.out`).
- `bats --count test/scripts/health-check.bats` = 40.
- 2851 = `bats --count $(git ls-files 'test/*.bats')`. 0 differences on a 3006-test superset in both locales (claim 12).
- 720 (claim 5). NR == FNR mutation fails the new test (claim 9).

**Evidence:** commit d4f0ae69, `LOGS/bats-run-tests.out`, `LOGS/fast-suite.out`, `LOGS/fast-2files.out`, `LOGS/probe-fastcount.out`, `LOGS/probe-enc.out`, `LOGS/mut-nrfnr.out`

---

## Claim 29: d4f0ae69 body: "C14: the ambiguity example in the encoder comment is now a real case."

**Location:** commit `d4f0ae69` (message body); `scripts/lib/run-log.sh:84-85`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Same evidence as claim 13.

The new example ("-e91" as U+0E91 or "é"+"1") is not produced by the encoder in C.UTF-8 or C (`LOGS/enc-ambig.out`). Row C14 is therefore not actually fixed: the comment needs a non-alnum character, e.g. "§1" → `-a71`.

**Evidence:** `scripts/lib/run-log.sh:84-85`, `LOGS/enc-ambig.out`

---

## Claim 30: d4f0ae69 body (A11): "bats records whatever the test then returns. A test that waits on a background job, or runs the command under `run`, can pass."

**Location:** commit `d4f0ae69` (message body)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the background-job case run here; the `run` case is inferred from `run` capturing the status, not run.

h2 (`sleep 30 & …; wait`) passed when its leaf was killed (`ok 2 h2`, `passed … test_h2`), while h3 (a foreground sleep) failed with status 143 (`LOGS/probe-leaf.out`).

**Evidence:** `LOGS/probe-leaf.out`

---

## Claim 31a: f4f3fe78 body: "Mutation: with each of the two guards removed, its test fails."

**Location:** commit `f4f3fe78` (message body)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the two guards f4f3fe78 added (last-run file check, unresolved-missed refusal), mutated at HEAD; does not establish the mutation at f4f3fe78 itself.

Both mutated runs fail their test (claims 17 and 19; `LOGS/mut-lastrunpath.out`, `LOGS/mut-unresolved.out`).

**Evidence:** `LOGS/mut-lastrunpath.out`, `LOGS/mut-unresolved.out`

## Claim 31b: f4f3fe78 body: "Checked against bats-preprocess for all 2847 tests of the repo"

**Location:** commit `f4f3fe78` (message body)
**Type:** Configuration
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the test count; the 0-differences result holds at HEAD (claim 12).

At f4f3fe78, test/ holds 2850 tests. 2847 is the count at 5f42828d, before f4f3fe78's 3 new tests (`LOGS/probe-fastcount.out`: `all-files=2847` / `2850` / `2851`). d4f0ae69 re-checks 2851 with 0 differences, so the gap is closed by the later commit. Note that commit messages cannot be amended without a history rewrite.

**Evidence:** `LOGS/probe-fastcount.out`

## Claim 31c: f4f3fe78 body (R1): "kill the hung test's own process (bats records it failed and goes on)"

**Location:** commit `f4f3fe78` (message body)
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the "records it failed" part; already corrected by d4f0ae69 (A11) in all live text, so this concerns the commit record only.

A leaf kill of a `sleep &`+`wait` test was recorded `passed` (`LOGS/probe-leaf.out`). Every live text now says "usually failed" (claims 3 and 25).

**Evidence:** `LOGS/probe-leaf.out`

---

## Claims Requiring Attention

### Incorrect
- **Claim 13** (`scripts/lib/run-log.sh:84-85`): the "-e91 = U+0E91 or é+1" example does not happen. Both characters are `[[:alnum:]]` in C.UTF-8 and stay unencoded; in C they become `-e0-ba-91` and `-c3-a91`. Use a non-alnum example such as "§1" → `-a71`.
- **Claim 29** (commit d4f0ae69): "C14: the ambiguity example … is now a real case" is not true (same evidence), so rubric row C14 is not fixed.
- **Claim 31c** (commit f4f3fe78): "bats records it failed": a leaf kill can be recorded as passed. Already superseded by d4f0ae69 A11; no live text repeats it.

### Stale
- **Claim 1** (`guides/test-hermeticity.md:144`): "`scripts/run-tests.sh --help` says how" to stop a stuck run. d4f0ae69 moved that advice out of the help, which now points to `scripts/test-run-report.sh`. Point the guide there.
- **Claim 20** (`scripts/run-tests.sh:485`): "Log lines are "failed <absolute file>\t<test id>"" describes the raw log, but the line under it reads `run_log_results`' tab-separated `failed\t<file>\t<id>`.

### Mostly Accurate
- **Claim 9** (`scripts/lib/run-log.sh:39-41`): a killed --failed run leaves an empty log only when none of its selected tests had passed. Otherwise bats writes `status-filtered failed` lines at the start.
- **Claim 24** (`scripts/test-run-report.sh:28-29`): exit 0 also covers the one-line "no test has ended yet" and "left no log of its own" messages, which are not reports.
- **Claim 27** (`test/scripts/run-tests.bats:734-738`): the same qualifier as claim 9 for the empty-log test's name and comment.
- **Claim 31b** (commit f4f3fe78): "all 2847 tests" was the count before that commit's 3 new tests (2850). d4f0ae69's 2851 check supersedes it.

### Unverifiable
- **Claim 4b** (`docs/working/questions.md:172`): the host runs' recorded failures and the hang need the host's run logs and `q429-run.out`.

---

## Goal-Alignment Note

- **Success criterion (restated verbatim):** A markdown report saved to /workspace/.worktrees/wt-test-run-resume/docs/reviews/code-fact-check-report-r1.md, structured per the code-fact-check skill, with `Commit: d6fb1187` as its first line.
- **Answered:** All six claim groups in the brief were checked against bats 1.8.2's sources and by running probes:
  - run-log.sh: fold and results with empty, missing and normal prev; last-wins; both test forms; the encoder copy; run_log_newest.
  - run-tests.sh: --resume help and exits; the Resumed logs header; test_file_path; the fold's temp file and mode; the unresolved refusal; the file pick.
  - The report: header, exits, Next lines including the leaf, group, bats-only and Ctrl-C stop advice.
  - Q-429 and Q-438; the guide paragraph.
  - Commit messages d4f0ae69 and f4f3fe78 (figures re-counted or re-run).
  - The new test comments and names.
  - New findings from the fix rounds: claim 1 (guide pointer went stale when d4f0ae69 moved the stop advice), claims 13 and 29 (the C14 "real case" example is not real), claim 20 (a stale comment beside the A14 change).
- **Out of scope:** code quality and design (sibling critics); shellcheck and hermeticity-lint were not re-run; the stop advice was not probed under `scripts/confine-tests.sh` (no confinement primitive here); host-run outcomes (claim 4b).
- **Escalate:** none blocking. Claims 1, 13 and 20 are comment or doc one-liners for the author. Claim 29 means rubric row C14 should not stay marked Fixed.
