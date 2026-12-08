Commit: 5f42828d

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-test-run-resume (branch feat/test-run-resume)
**Scope:** branch diff `git diff main...HEAD` (docs/working/questions.md, scripts/lib/run-log.sh, scripts/run-tests.sh, scripts/test-run-report.sh, test/scripts/run-tests.bats, test/skills/eval-helpers-gating.bats) plus the commit message of 5f42828d; bats 1.8.2 sources under /usr/libexec/bats-core read as the callee
**Checked:** 2026-12-08
**Total claims checked:** 30
**Summary:** 17 verified, 6 mostly accurate, 0 stale, 5 incorrect, 2 unverifiable

Hallucination-pattern log (`docs/reviews/hallucination-patterns.md`) read first. No claim here matches a logged pattern, and none of the Incorrect verdicts is a fabricated symbol, API or option (they are behaviour mismatches), so nothing qualifies for the log. The brief allowed no edits beyond this report in any case.

**Execution provenance (shared by every `executed` claim).** All probes ran on a `git archive 5f42828d` copy, never in the worktree or in /workspace/.bats. The working directory was `/home/node/.claude/jobs/34c110b8/tmp/cfc-r3/repo`, or `.../cfc-r3/mut` for the mutation copy. Captured output and the probe scripts are in `/home/node/.claude/jobs/34c110b8/tmp/cfc-r3/`; each claim cites its file. A first scratch dir under /tmp was deleted by something outside this pass partway through, so every probe was re-run in the job dir above. The copies were removed afterwards and no probe process is left running (checked with `ps`).

| Log | Command | Exit | Time (UTC) |
|---|---|---|---|
| `tests.out` | `timeout 600 bats -f 'resume' test/scripts/run-tests.bats` | 0 (5/5 ok) | 2026-12-08T21:10:15Z |
| `mut.out` | same, fold disabled (`if false && [[ -n "$prev_log" ...` in run-tests.sh:304) | 1 (tests 1, 2 fail) | 2026-12-08T21:10:19Z |
| `probes.out`, `probe-jobs.out`, `probe-int.out`, `probe-term.out` | `timeout 300 bats -f 'PROBE' test/scripts/run-tests.bats`, with three probe tests appended (`probes-source.bats.txt`) | 0 | 2026-12-08T21:10:39Z |
| `decode.out` | `bash decode.sh.txt` (bats' own `bats_encode_test_name`, extracted from bats-preprocess, then `run_log_decode`, LC_ALL=C.UTF-8) | 0 | 2026-12-08T21:10:05Z |
| `writes.out` | `bash writes.sh.txt` (record one run, touch a marker, run the report, list newer files; then bad argument) | runner 0, report 0, bad arg 2 | 2026-12-08T21:11:29Z |
| `lock.out` | hold `.bats/lock` with `flock ... sleep 3`, start the runner | runner 1 | 2026-12-08T21:12:10Z |
| `count.out` | `bash count.sh.txt` (per-file vs one-call `bats --count`, uptime) | 0 | 2026-12-08T21:12:05Z |
| `gates.out`, `gates-bats.out`, `gates-lint.out` | `bash gates.sh.txt` (bats run-tests.bats + eval-helpers-gating.bats, shellcheck, hermeticity-lint, fast-test count) | 0 | 2026-12-08T21:12:51Z–21:13:38Z |
| `all.out` | `bash all.sh.txt` (whole-suite count after report gating) | 0 | ~2026-12-08T21:14Z |

---

## Claim 1a: "The run log under `.bats/` keeps each result as its test ends … not Ctrl-C, which makes bats delete the log."

**Location:** `docs/working/questions.md:166`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers bats 1.8.2 appending one line per test as it ends and deleting the run log on SIGINT. It does not establish how the confinement wrapper (`scripts/confine-tests.sh`) passes a terminal Ctrl-C through, which could not be run here.

bats appends the line from the test process as each test ends: `printf "%s %s\t%s\n" "$state" "$BATS_TEST_FILENAME" "$BATS_TEST_NAME" >>"$BATS_RUNLOG_FILE"` (`/usr/libexec/bats-core/bats-exec-test:186`). On interrupt the suite's exit trap removes the file:

```bash
# /usr/libexec/bats-core/bats-exec-suite:355-358
  if [[ -d "$BATS_RUN_LOGS_DIRECTORY" && -n "${BATS_INTERRUPTED:-}" ]]; then
    # aborting a test run with CTRL+C does not save the runlog file
    rm "$BATS_RUNLOG_FILE"
  fi
```

(excerpt ends :358; enclosing `bats_suite_exit_trap` continues to :360, `exit "$bats_exec_suite_status"` — read)

Executed: a run parked in h2 and sent `kill -INT` to its process group. `probe-int.out` lists `2026-12-08 21:10:40 UTC.log` before the signal and an empty directory after it. A following `--resume` printed `--resume: no recorded run …` and exited 1.

**Evidence:** `/usr/libexec/bats-core/bats-exec-test:186`, `/usr/libexec/bats-core/bats-exec-suite:301,331-360`, `/home/node/.claude/jobs/34c110b8/tmp/cfc-r3/probe-int.out`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 1b: "To stop a stuck run, use `kill -TERM` on its bats process"

**Location:** `docs/working/questions.md:166`
**Type:** Behavioral / Error-handling
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a TERM sent to the run's top `bats` process, which is the PID the runner `exec`s into. It does not establish what a TERM sent to the whole process group does under `confine-tests.sh` (not runnable here), or what a TERM to an inner bats process does.

The runner `exec`s bats (`exec bats "${bats_args[@]}" "${files[@]}"`, `scripts/run-tests.sh:528`). bats then runs the suite as a pipeline child (`exec bats-exec-suite "${flags[@]}" "${filenames[@]}" |`, `/usr/libexec/bats-core/bats:459`). The top `bats` traps only INT (`trap 'BATS_INTERRUPTED=true' INT`, `bats:454`), so a TERM kills that one process and nothing else.

Executed (`probe-term.out`): with h2 parked, `kill -TERM <top bats pid>` made it exit 143. Two seconds later the group still held `bats-exec-suite`, `bats-exec-file`, `bats-exec-test … test_h2` and `sleep 20`. `flock -n` reported `lock HELD`, and `test-run-report.sh` printed `(in progress)`. A single-PID TERM therefore leaves the hung test, the lock and the run alive, which is exactly the situation Q-429 describes. The log does survive (see Claim 7b). The bats tests pass only because `runner_bg` sends the TERM to `timeout`, which signals the whole group (`test/scripts/run-tests.bats:76-79`). For the fix, the text should name the process group, e.g. `kill -TERM -- -<pgid of the run>`. The same wording appears at `scripts/run-tests.sh:49` (Claim 7c) and in the report's `Next:` line (`scripts/test-run-report.sh:137`).

**Evidence:** `scripts/run-tests.sh:528`, `/usr/libexec/bats-core/bats:454-464`, `test/scripts/run-tests.bats:76-86`, `/home/node/.claude/jobs/34c110b8/tmp/cfc-r3/probe-term.out`
**Legibility-target:** for-author

---

## Claim 2a: "two attempts each recorded about 1,200 of the 2,807 tests"; "the same 23 failures: 3 … 6 … 13 … 1"

**Location:** `docs/working/questions.md:172`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the 2,807 denominator, the 3+6+13+1 = 23 arithmetic, and the existence of the named files and test. It does not establish the host-side counts themselves (Claim 2b).

`all.out`: summing `bats --count` per file over the suite after report gating (the runner's own `skill_has_reports` rule) gives `2812` at 5f42828d. Subtracting the branch's 5 new tests leaves `2807`, main's count. 3+6+13+1 = 23. Each named file exists: `test/auto-approve-allowed-commands.bats`, `test/cc-isolated-functions.bats` (89 `@test "exit scan: …"` tests), `test/guides-paste-check.bats` (13 tests, so "13" means all of them), `test/scripts/board.bats` and `test/scripts/build-loop-check.bats:298` (`@test "floor fails closed when main's walk fails, …`).

**Evidence:** `test/scripts/build-loop-check.bats:298`, `test/cc-isolated-functions.bats:1634`, `/home/node/.claude/jobs/34c110b8/tmp/cfc-r3/all.out`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 2b: "about 1,200 … recorded", the per-file failure counts, "sat on that same test for 15+ minutes", "passes in about a second without confinement"

**Location:** `docs/working/questions.md:172`
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers only that these are observations from the owner's host runs. It does not establish any of them: neither host log is in the repo, and this sandbox has no confinement primitive.

paraphrased — no quote available because the claim covers absence of code: the host's `.bats/` logs are not in the checkout. Checking would need the host's `.bats/.bats/run-logs/*.log`, or a confined run.

**Evidence:** `docs/working/questions.md:172`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 3: "<state> being passed, failed, or "status-filtered <filter>" for a test that a --filter-status run (--failed, --resume) did not run because of its result in the run before."

**Location:** `scripts/lib/run-log.sh:6-9`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the three line shapes bats writes. It does not establish anything about lines a non-runner bats invocation might add (comment lines `#…` are accepted by bats' reader).

The shapes are right (`printf "status-filtered %s %s\n" "$filter_status" "$line"`, `bats-exec-suite:267`). The reason is incomplete. bats also writes the line for a test that was itself status-filtered (with the same filter) in the run before, which is a carried-over line with no result behind it:

```bash
# /usr/libexec/bats-core/bats-exec-suite:271-274
    # save filtered tests to exclude them again in next round
    for test_line in "${last_filtered_tests[@]}"; do
      printf "status-filtered %s %s\n" "$filter_status" "$test_line"
    done >>"$BATS_RUNLOG_FILE"
```

A more precise wording: "…did not run because of its result, or its own status-filtered line, in the run before."

**Evidence:** `/usr/libexec/bats-core/bats-exec-suite:240-274`
**Legibility-target:** for-author

---

## Claim 4: "run_log_newest <dir>: the name of the newest run log, as bats picks it (the first of `ls -1r`) … `sed -n 1p` reads all of its input, so a long listing cannot SIGPIPE sort under pipefail."

**Location:** `scripts/lib/run-log.sh:11-13`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the selection rule and the SIGPIPE note. It does not establish that `ls -1r` and `sort -r` collate identically in every locale.

The helper keeps only regular `*.log` files: `find "$1" -maxdepth 1 -type f -name '*.log' -printf '%f\n' | sort -r | sed -n 1p` (`scripts/lib/run-log.sh:16`). bats takes the first entry of the whole directory, whatever its kind: `read … BATS_PREVIOUS_RUNLOG_FILE < <(ls -1r "$BATS_RUN_LOGS_DIRECTORY")` (`bats-exec-suite:227`). The two agree only while the directory holds nothing but `*.log` files. run-tests.sh:302-303 relies on exactly that difference. The `sed -n 1p` note is right: `sed -n 1p` prints line 1 and keeps reading to EOF, so `sort` never writes to a closed pipe. A more precise wording: "as bats picks it while the directory holds only *.log files".

**Evidence:** `scripts/lib/run-log.sh:14-17`, `/usr/libexec/bats-core/bats-exec-suite:227`
**Legibility-target:** for-author

---

## Claim 5: run_log_folded "print <log> with each "status-filtered ..." line replaced by that test's result line in <prev> … a test with no result in <prev> keeps its line, and a test bats listed twice is printed once … bats' own --filter-status failed would count every one of them as not passed."

**Location:** `scripts/lib/run-log.sh:19-27`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the awk transform and what bats does with an unfolded resumed log. It does not establish that the runner's file-level `--failed` selection (run-tests.sh:455-470) would re-run every one of them. That selection drops files with no `failed` line, as Claim 21a notes.

```awk
# scripts/lib/run-log.sh:34-44
    NR == FNR {
      if ($0 ~ /^(passed|failed) /) { t = $0; sub(/^[a-z]+ /, "", t); r[t] = $0 }
      next
    }
    /^status-filtered [a-z]+ / {
      t = $0; sub(/^status-filtered [a-z]+ /, "", t)
      if (t in r) { if (!(t in shown)) print r[t]; shown[t] = 1; next }
    }
    { print }
```

A resolved line prints once (`shown`). An unresolved one falls through to `{ print }` and is kept, duplicates included. With no `<prev>` file the function runs `cat -- "$log"` (`:30-33`). On the bats side, `--filter-status failed` ignores lines of another filter (`"status-filtered "*) # ignore other status-filtered lines`, `bats-exec-suite:250`) and runs every test not in `passed_tests` (`! bats_binary_search "$1" "passed_tests"`, `:207`). A test carrying only a `status-filtered missed` line therefore counts as not passed. Executed (`mut.out`), with the fold disabled: `--failed` after a resume re-ran h1, an earlier pass, and test 1 failed at `run-tests.bats:599`.

**Evidence:** `scripts/lib/run-log.sh:28-45`, `/usr/libexec/bats-core/bats-exec-suite:204-276`, `/home/node/.claude/jobs/34c110b8/tmp/cfc-r3/mut.out`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 6: "bats writes " " as "_" and any other non-alphanumeric character as "-<hex code point>"; only two-digit printable ASCII codes are decoded, since a wider code point cannot be told from the digits that follow it."

**Location:** `scripts/lib/run-log.sh:47-50`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers bats 1.8.2's `bats_encode_test_name` and `run_log_decode` on the six names probed. It does not establish how the names render in a non-UTF-8 locale. Both parts are wrong, so one verdict covers both.

(a) The description of bats' encoding is wrong for `_`. A name made only of alphanumerics, spaces, `_` and `-` takes bats' fast path, which substitutes in sequence:

```bash
# /usr/libexec/bats-core/bats-preprocess:9-13
  if [[ ! "$name" =~ [^[:alnum:]\ _-] ]]; then
    name="${name//_/-5f}"
    name="${name//-/-2d}"
    name="${name// /_}"
    result+="$name"
```

(excerpt ends :13; enclosing `bats_encode_test_name` continues to :32 — read)

The second substitution re-escapes the `-` of `-5f`, so `_` is written as `-2d5f`, not `-5f`. Executed (`decode.out`): `a_b-c` is written `test_a-2d5fb-2dc` and decodes as `a-5fb-c`. `run_log_folded keeps order` decodes as `run-5flog-5ffolded keeps order`. 67 `@test` names in this repo take that path with an underscore (e.g. "An inherited GIT_DIR does not redirect …").

(b) Wider code points are decoded wrongly, not left alone. The decoder accepts any `-` followed by two hex digits in 20–7e: `else if (c == "-" && (substr(s, 2, 2) in chr))` (`scripts/lib/run-log.sh:59`). The first two digits of a wider code point often fall in that range. Executed: the em dash `-2014` decodes as `" 14"`, and the ellipsis in the Q-429 test name (`…walk fails-2026`) decodes as `walk fails 26`. 198 test names in the repo contain non-ASCII characters.

**Evidence:** `/usr/libexec/bats-core/bats-preprocess:4-32`, `scripts/lib/run-log.sh:51-64`, `/home/node/.claude/jobs/34c110b8/tmp/cfc-r3/decode.out`
**Legibility-target:** for-author

---

## Claim 7a: "--resume … Like --failed it takes no category flag and no FILE, and combines with --jobs; it cannot be combined with --failed (exit 2). Exits 1 when no run is recorded or the last run left no log of its own; 0 with a message when the last run recorded every test."

**Location:** `scripts/run-tests.sh:39-46`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the listed refusals, the usage errors, the all-recorded exit 0 and a `--jobs 2` resume. It does not establish that these are the only exit-1 paths: the lock is busy (`:274-276`), recording is impossible (`:279-281`), every file was removed (`:338-341`), or a resumed test fails.

The checks are at `:194-203` (usage, `exit 2`), `:291-299` (no run, no log of its own, `exit 1`) and `:325-327` (`recorded all $expected tests; nothing to resume`, `exit 0`). Executed: `tests.out` tests 3-4 pass. In `probe-jobs.out`, `runner --resume --jobs 2` printed `1..2 / ok 1 h2 / not ok 2 h3` with no `--jobs` fallback warning, and the report then read `Recorded 5 of 5 tests: 3 passed, 2 failed`.

**Evidence:** `scripts/run-tests.sh:194-211,289-343`, `/home/node/.claude/jobs/34c110b8/tmp/cfc-r3/tests.out`, `/home/node/.claude/jobs/34c110b8/tmp/cfc-r3/probe-jobs.out`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 7b: "A Ctrl-C'd run cannot be resumed: bats deletes its log"

**Location:** `scripts/run-tests.sh:48-49`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers SIGINT to the run's process group and the runner's refusal that follows. It does not establish the confined (host) path.

Same mechanism and probe as Claim 1a. After the INT the log directory was empty, and `--resume` exited 1 (`probe-int.out`). A Ctrl-C'd resume instead leaves newest == prev-log, which hits the "left no log of its own" refusal (`scripts/run-tests.sh:297-299`). That is also exit 1.

**Evidence:** `/usr/libexec/bats-core/bats-exec-suite:355-358`, `scripts/run-tests.sh:291-299`, `/home/node/.claude/jobs/34c110b8/tmp/cfc-r3/probe-int.out`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 7c: "stop a stuck run with kill -TERM instead."

**Location:** `scripts/run-tests.sh:49`
**Type:** Behavioral / Error-handling
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a TERM to the runner's PID (the top bats after `exec`). It does not establish group-wide TERM under the confinement wrapper. The narrower implication, that TERM keeps the log, is Verified (`probe-term.out` shows the log intact).

See Claim 1b. `kill -TERM` sent to the run's PID exits that one process (rc 143). The suite, the hung test and the lock all survive, and the report keeps saying `(in progress)` (`probe-term.out`). Only a TERM to the process group stops the run. The help text should say so.

**Evidence:** `scripts/run-tests.sh:528`, `/usr/libexec/bats-core/bats:454-464`, `/home/node/.claude/jobs/34c110b8/tmp/cfc-r3/probe-term.out`
**Legibility-target:** for-author

---

## Claim 8a: "That log was folded in turn before its own successor started, so one level always suffices, and a chain of resumes ends in a log that holds every test's result."

**Location:** `scripts/run-tests.sh:92-94`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers chains in which every log-writing run went through the runner. Only `--failed`/`--resume` runs write `status-filtered` lines, and each folds its predecessor first (`:304-309`). It does not establish this for bats invoked directly, for a predecessor log deleted by hand (its lines then stay unresolved), or for the on-disk state of the final resume's log. That log stays unfolded until the next `--failed`/`--resume`; `test-run-report.sh` folds it on the fly.

The induction holds. Only a `--filter-status` run writes `status-filtered` lines (`bats-exec-suite:262-274`), and the runner adds `--filter-status` only for `--failed`/`--resume` (`:491-492`). Those runs fold the newest log against its `prev-log` before bats starts:

```bash
# scripts/run-tests.sh:304-309
  if [[ -n "$prev_log" && -f "$RUN_LOG_DIR/$prev_log" ]] &&
     grep -q '^status-filtered ' "$RUN_LOG_DIR/$last_log"; then
    fold_tmp="$(mktemp "$REPO_ROOT/.bats/fold.XXXXXX")"
    run_log_folded "$RUN_LOG_DIR/$last_log" "$RUN_LOG_DIR/$prev_log" > "$fold_tmp"
    mv -f -- "$fold_tmp" "$RUN_LOG_DIR/$last_log"
  fi
```

So any log that has `status-filtered` lines was read, after the fold, by a predecessor that has none left to resolve. Executed: `tests.out` test 2 (a resume of a killed resume) reports `Recorded 5 of 5 tests: 3 passed, 2 failed`. With the runner's fold disabled, the report's single-level fold is no longer enough and the same assertion fails at `run-tests.bats:631` (`mut.out`), which confirms the one-level reasoning depends on the earlier fold.

**Evidence:** `scripts/run-tests.sh:289-343,489-492`, `/usr/libexec/bats-core/bats-exec-suite:227-274`, `/home/node/.claude/jobs/34c110b8/tmp/cfc-r3/tests.out`, `/home/node/.claude/jobs/34c110b8/tmp/cfc-r3/mut.out`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 8b: "Folding changes no outcome for --failed: a test filtered out as passed is written as passed."

**Location:** `scripts/run-tests.sh:94-95`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers logs written by a `--failed` run (`status-filtered failed` lines). It does not cover resumed logs (`status-filtered missed` lines), where folding deliberately changes what `--failed` selects.

For a `--failed`-written log the sentence holds. `status-filtered failed X` is written only for X in the prior `passed_tests` or the prior same-filter lines (`bats-exec-suite:262-274`), so it folds to `passed X`. bats excludes X either way: through `last_filtered_tests` unfolded, through `passed_tests` folded (`:207,262`). The one difference is that, once folded, bats stops carrying the line over for files outside the run, which changes no selection. For a resumed log the outcome does change, and that is the purpose of the fold (Claims 5, 21a). Read literally ("no outcome for --failed"), the sentence contradicts the paragraph's own motivation. A more precise wording: "For a log --failed wrote, folding changes no outcome: …".

**Evidence:** `/usr/libexec/bats-core/bats-exec-suite:204-276`, `scripts/run-tests.sh:88-95,450-470`
**Legibility-target:** for-author

---

## Claim 9: "The temp file sits outside the log directory: bats takes the first name of `ls -1r` there as the previous log, whatever its suffix."

**Location:** `scripts/run-tests.sh:302-303`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers bats 1.8.2's choice of previous log and the temp file's location. It does not establish what happens under concurrent runs (excluded by the lock).

`if IFS='' read -d $'\n' -r BATS_PREVIOUS_RUNLOG_FILE < <(ls -1r "$BATS_RUN_LOGS_DIRECTORY"); then` (`/usr/libexec/bats-core/bats-exec-suite:227`) applies no suffix filter. The temp file is `mktemp "$REPO_ROOT/.bats/fold.XXXXXX"` (`scripts/run-tests.sh:306`), which is in `.bats/`, not in `.bats/.bats/run-logs/`.

**Evidence:** `/usr/libexec/bats-core/bats-exec-suite:227-232`, `scripts/run-tests.sh:146,306-308`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 10: "It prints … which files are complete, partway or not started, each failed test's file and name, and the command that comes next: --resume when the run stopped before its end, --failed when it ended with failures."

**Location:** `scripts/test-run-report.sh:9-12`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the branch structure and the outputs in the tests. It does not establish that the failed-test names print correctly, which they do not for many names (Claim 6).

```bash
# scripts/test-run-report.sh:136-144
if [[ "$state" == running ]]; then
  echo "Next: wait for the run, or stop it with kill -TERM ... then scripts/run-tests.sh --resume."
elif [[ "$complete" != true ]]; then
  echo "Next: scripts/run-tests.sh --resume runs the tests without a result ..."
elif [[ "$failed" -gt 0 ]]; then
  echo "Next: scripts/run-tests.sh --failed re-runs the $failed failed tests."
else
  echo "Every test passed."
fi
```

(quoted with the long lines elided by `...`) Executed: `tests.out` tests 1 and 3, `probe-jobs.out`, and `writes.out` (`Every test passed.`).

**Evidence:** `scripts/test-run-report.sh:99-144`, `/home/node/.claude/jobs/34c110b8/tmp/cfc-r3/tests.out`, `/home/node/.claude/jobs/34c110b8/tmp/cfc-r3/writes.out`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 11: "It reads .bats/last-run (the run's files and test count) and the newest log … It writes nothing and does not wait for the run lock"

**Location:** `scripts/test-run-report.sh:14-17`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers writes into the checkout and lock waiting. It does not cover `bats --count`'s own temp directories under `$TMPDIR`, which bats creates and removes. The report also reads the `prev-log` log for the fold.

The reads are at `:48-51`. The lock probe is non-blocking: `! flock -n "$RUN_LOCK" true` (`:56`). Executed (`writes.out`): after a recorded run, `find . -newer marker` over the checkout listed nothing once the report had run. Only the `$TMPDIR` directory's mtime changed.

**Evidence:** `scripts/test-run-report.sh:43-58,71-76,105`, `/home/node/.claude/jobs/34c110b8/tmp/cfc-r3/writes.out`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 12: "to say whether a run is in progress it tries the lock for an instant, so a run started in that instant can exit 1 with "another run-tests.sh run is in progress"."

**Location:** `scripts/test-run-report.sh:17-19`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the runner's non-blocking refusal while anyone holds `.bats/lock`. It does not measure how long the report holds it.

The runner refuses on a held lock: `if ! flock -n 9; then echo "another run-tests.sh run is in progress in this checkout" >&2; exit 1` (`scripts/run-tests.sh:274-276`). Executed (`lock.out`): with the lock held briefly by `flock`, the runner printed that message and exited 1.

**Evidence:** `scripts/run-tests.sh:272-278`, `scripts/test-run-report.sh:55-58`, `/home/node/.claude/jobs/34c110b8/tmp/cfc-r3/lock.out`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 13: "Counting a file's tests takes `bats --count` per file (about 5 s for the whole suite)."

**Location:** `scripts/test-run-report.sh:21-22`
**Type:** Performance
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the per-file loop (`:105`) and timings measured on this shared, loaded container. It does not establish host timing.

The per-file loop is there: `total="$(bats --count "$f" 2>/dev/null)" || total="?"` (`:105`, inside the `for f in "${files[@]}"` loop that runs from `:101` to `:114`). Executed (`count.out`), 138 files at load average 6.6–8.4 on 16 cores: per-file counting took 17.1 s. The runner's single `bats --count` call, which the runner header also calls "about 5 s", took 14.0 s. An earlier pair gave 13.2 s and 8.8 s. The 5 s figure could not be reproduced here, but per-file counting costs about the same as the runner's single call, so the figure is as accurate as the runner's own.

**Evidence:** `scripts/test-run-report.sh:99-114`, `scripts/run-tests.sh:72-73,517`, `/home/node/.claude/jobs/34c110b8/tmp/cfc-r3/count.out`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 14: "Test names are decoded from bats' log encoding; a non-ASCII character shows as bats wrote it ("-2014" for an em dash, say)."

**Location:** `scripts/test-run-report.sh:22-23`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers how `run_log_decode` renders the names in the report's `Failed` list. It does not establish rendering for non-ASCII letters, which bats keeps literally in a UTF-8 locale (`café` printed correctly).

An em dash shows as `" 14"`, not `-2014`. `-20` matches the space entry of the decoder's table (`chr[sprintf("%02x", i)]` for i in 32..126, `scripts/lib/run-log.sh:53`). Executed (`decode.out`): `em — dash` → `test_em_-2014_dash` → `em  14 dash`. The Q-429 test that hung renders as `… walk fails 26`. Underscored names are garbled too (Claim 6).

**Evidence:** `scripts/lib/run-log.sh:51-64`, `scripts/test-run-report.sh:125-133`, `/home/node/.claude/jobs/34c110b8/tmp/cfc-r3/decode.out`
**Legibility-target:** for-author

---

## Claim 15: "Exit status: 0 when a report was printed, 1 when there is no recorded run."

**Location:** `scripts/test-run-report.sh:25`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the documented paths and the undocumented usage exit. It does not cover `set -e` aborts from failing helpers.

`exit 1` happens only when `.bats/last-run` is missing (`:43-46`), and the no-log branch exits 0 (`:60-66`). An unknown argument exits 2 (`*) echo "Usage: $0" >&2; exit 2 ;;`, `:37`), which the header omits. Executed (`writes.out`): `report bogus-arg exit=2`, plus 0 for a report.

**Evidence:** `scripts/test-run-report.sh:34-46,60-67`, `/home/node/.claude/jobs/34c110b8/tmp/cfc-r3/writes.out`
**Legibility-target:** for-author

---

## Claim 16: "hang_fixture <path>: a fast suite whose second test parks in a sleep (pid in $T/sleep.pid) while $T/hang exists and passes otherwise, and whose third fails."

**Location:** `test/scripts/run-tests.bats:517-519`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the fixture as used, at `test/hang.bats`. It does not cover a path in a subdirectory, where `$BATS_TEST_DIRNAME/..` would not be `$T`.

`'@test "h2" { if [ -f "$BATS_TEST_DIRNAME/../hang" ]; then sleep 20 & echo $! > "$BATS_TEST_DIRNAME/../sleep.pid"; wait; fi; }'` and `'@test "h3" { false; }'` (`:522-523`). For `test/hang.bats`, `$BATS_TEST_DIRNAME/..` is `$T`. Executed: `ok 1 h2` once `$T/hang` is removed, and `not ok 2 h3` (`tests.out`, `probe-jobs.out`).

**Evidence:** `test/scripts/run-tests.bats:517-524`, `/home/node/.claude/jobs/34c110b8/tmp/cfc-r3/probe-jobs.out`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 17: "report: run the copied test-run-report.sh as in_runner runs the runner."

**Location:** `test/scripts/run-tests.bats:527`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the environment and PATH handling. It does not establish anything about the report's output.

`report` strips `$BATS_LIBEXEC` from PATH and runs `env -i PATH="$path" HOME="$HOME" TMPDIR="$BATS_TEST_TMPDIR" LC_ALL="$WORKING_LOCALE" bash "$T/scripts/test-run-report.sh" 3>&-` (`:528-534`). That matches `in_runner` (`:59-70`) with the `runner()` locale (`:72-74`).

**Evidence:** `test/scripts/run-tests.bats:59-74,527-534`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 18: "kill_hung_run: start the runner on alpha + hang in the background, wait for h2 to park, check the report calls it in progress, then TERM it."

**Location:** `test/scripts/run-tests.bats:537-538`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the helper body and its three callers. It does not establish what the TERM does beyond the process group of `timeout` (see Claim 1b).

The helper runs the caller's files, not a fixed pair: `runner_bg "$BATS_TEST_TMPDIR/killed.out" "$@"` (`:540`). The third caller also passes `test/gamma.bats` (`:668`). The rest matches (`wait_for "$T/sleep.pid"`, `report`, `*"(in progress)"*`, `kill -TERM "$pid"`, `[ "$rc" -eq 143 ]`, `:542-549`). `$pid` is `timeout`'s PID, and `timeout` passes the TERM to the whole group (`:76-79`). A more precise wording: "start the runner on the given files (alpha + hang, …)".

**Evidence:** `test/scripts/run-tests.bats:76-86,537-552,666-675`
**Legibility-target:** for-author

---

## Claim 19: "Only the two failures re-run: the earlier segment's passes were folded in as passes, not left as bats' result-less status-filtered lines."

**Location:** `test/scripts/run-tests.bats:593-594`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the assertions at `:596-600` and what they detect. It does not establish coverage of `--failed` across files outside the resumed run.

Executed: the test passes as committed (`tests.out`). With the fold disabled it fails at `:599` (`[[ "$output" == *"ok 1 alpha flaky"* ]]`, `mut.out`). Unfolded, `alpha.bats` has no `failed` line, so the runner drops it and bats re-runs the earlier pass h1. The assertions therefore detect the missing fold.

**Evidence:** `test/scripts/run-tests.bats:592-601`, `/home/node/.claude/jobs/34c110b8/tmp/cfc-r3/mut.out`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 20: "The resume hangs at h2 again and is killed: its log holds only bats' status-filtered lines for the three tests the first run recorded."

**Location:** `test/scripts/run-tests.bats:608-609`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the bats 1.8.2 lines written at the start of a `missed` run. It does not cover a first log with prior `status-filtered missed` lines, which would add carried-over lines.

With filter `missed`, a test is skipped when it is in `failed_tests` or `passed_tests` (`bats-exec-suite:216-219`), and skipped tests are written `status-filtered missed …` before any test runs (`:262-268`). The first log has no `status-filtered` lines, so nothing is carried over (`:271-274`). h2 is killed before its line is written. That leaves three lines: alpha steady, alpha flaky and h1.

**Evidence:** `/usr/libexec/bats-core/bats-exec-suite:216-274`, `test/scripts/run-tests.bats:603-621`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 21a: (commit 5f42828d) "So after a resume, --failed would re-run every earlier pass." … "--failed's outcomes do not change."

**Location:** `git:5f42828d` (commit message body, "Folding" bullet)
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the runner plus bats on an unfolded resumed log, and the fold's effect on `--failed`-written logs. It does not cover direct bats use.

The mechanism (result-less lines count as not passed at the bats level) is right (Claim 5). The consequence is imprecise. The runner keeps only files with a `failed` line (`scripts/run-tests.sh:455-470`), so an unfolded log re-runs earlier passes only in files that failed after the resume, and it drops earlier failures entirely. In `mut.out`, h1 re-ran, `alpha flaky` was lost and `alpha steady` did not re-run. "--failed's outcomes do not change" holds only for `--failed`-written logs (Claim 8b).

**Evidence:** `scripts/run-tests.sh:450-470`, `/home/node/.claude/jobs/34c110b8/tmp/cfc-r3/mut.out`
**Legibility-target:** for-author

---

## Claim 21b: (commit 5f42828d) "That log was folded before its own successor started, so one level is enough, and a chain of resumes is covered."

**Location:** `git:5f42828d` (commit message body, "Folding" bullet)
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Same as Claim 8a (runner-driven chains; the final log is folded lazily).

paraphrased — no quote available because the claim restates `scripts/run-tests.sh:92-94`, verified with quotes and execution in Claim 8a.

**Evidence:** `scripts/run-tests.sh:304-309`, `/home/node/.claude/jobs/34c110b8/tmp/cfc-r3/tests.out`, `/home/node/.claude/jobs/34c110b8/tmp/cfc-r3/mut.out`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 22: (commit 5f42828d) "Tests: 5 new … Mutation check: with the fold disabled, the two fold tests fail. run-tests.bats and eval-helpers-gating.bats pass, as do shellcheck and hermeticity-lint. The fast suite passes: 2435 ok (--jobs 8)." It also says --resume "combines with --jobs".

**Location:** `git:5f42828d` (commit message body, "Tests" paragraph)
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the test count, the mutation result, the two suites, shellcheck and hermeticity-lint, and the fast-suite test count (2435 after report gating). It does not establish that a full `--fast --jobs 8` run passes today: that run was not repeated, only its count was.

The diff adds 5 `@test` blocks (`test/scripts/run-tests.bats:554,603,634,655,666`). `mut.out`: fold disabled, tests 1-2 fail and 3-5 pass. `gates.out`: `bats run-tests+eval-helpers exit=0` (43 ok), `shellcheck exit=0`, `hermeticity-lint exit=0` ("139 test file(s) checked, no unstubbed network spawns"), and `fast tests after gating=2435`. For `--jobs`, see `probe-jobs.out`.

**Evidence:** `test/scripts/run-tests.bats:554-675`, `/home/node/.claude/jobs/34c110b8/tmp/cfc-r3/gates.out`, `/home/node/.claude/jobs/34c110b8/tmp/cfc-r3/gates-bats.out`, `/home/node/.claude/jobs/34c110b8/tmp/cfc-r3/mut.out`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 23: (commit 5f42828d) "Test names decode only two-digit ASCII escapes, so a non-ASCII character shows encoded."

**Location:** `git:5f42828d` (commit message body, Notes)
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Same as Claims 6 and 14.

A non-ASCII punctuation character shows partly decoded (`—` → `" 14"`, `…` → `" 26"`), not encoded. `_` in fast-path names also shows as `-5f` (`decode.out`).

**Evidence:** `scripts/lib/run-log.sh:51-64`, `/home/node/.claude/jobs/34c110b8/tmp/cfc-r3/decode.out`
**Legibility-target:** for-author

---

## Claim 24: (commit 5f42828d) "bats 1.8.2 deletes its log on SIGINT … (kill -TERM keeps the log) … The resume granularity is the test: the test that was running when the run stopped runs again."

**Location:** `git:5f42828d` (commit message body, Notes)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers log retention under INT versus TERM and the re-run of the interrupted test. It does not cover whether TERM *stops* the run, which it does not for a single PID (Claim 1b).

`probe-int.out`: the log was deleted on INT. `probe-term.out`: after TERM the log was intact, with lines for the 3 tests that had ended. `tests.out` test 1: the resume ran `ok 1 h2`, the test that was running at the kill.

**Evidence:** `/usr/libexec/bats-core/bats-exec-suite:355-358`, `/home/node/.claude/jobs/34c110b8/tmp/cfc-r3/probe-int.out`, `/home/node/.claude/jobs/34c110b8/tmp/cfc-r3/probe-term.out`, `/home/node/.claude/jobs/34c110b8/tmp/cfc-r3/tests.out`
**Legibility-target:** for-orchestrator-synthesis

---

## Claims Requiring Attention

### Incorrect
- **Claim 1b** (`docs/working/questions.md:166`): "kill -TERM on its bats process" does not stop a stuck run. TERM to the top bats PID leaves the suite, the hung test and the lock alive, and the report keeps saying "in progress". Name the process group (`kill -TERM -- -<pgid>`).
- **Claim 6** (`scripts/lib/run-log.sh:47-50`): bats writes `_` as `-2d5f` on its fast path, and the decoder partly decodes wider code points (`-2014` → `" 14"`). It does not leave them alone.
- **Claim 7c** (`scripts/run-tests.sh:49`): same as 1b in the `--resume` help. The report's `Next:` line (`scripts/test-run-report.sh:137`) repeats it.
- **Claim 14** (`scripts/test-run-report.sh:22-23`): an em dash shows as `" 14"`, not `-2014`. The Q-429 hung test's name renders with a stray `26`.
- **Claim 23** (commit 5f42828d Notes): "a non-ASCII character shows encoded" is false for the same reason.

### Mostly Accurate
- **Claim 3** (`scripts/lib/run-log.sh:6-9`): status-filtered lines also come from carried-over status-filtered lines, not only from results.
- **Claim 4** (`scripts/lib/run-log.sh:11-13`): bats takes any directory entry. The helper takes `*.log` regular files only, so they match only while the directory holds nothing else.
- **Claim 8b** (`scripts/run-tests.sh:94-95`): "changes no outcome for --failed" holds for `--failed`-written logs. For resumed logs the fold changes the outcome on purpose.
- **Claim 15** (`scripts/test-run-report.sh:25`): the header omits exit 2 for an unknown argument.
- **Claim 18** (`test/scripts/run-tests.bats:537`): the helper runs the caller's files (one caller adds gamma), not a fixed alpha + hang.
- **Claim 21a** (commit 5f42828d): without the fold, `--failed` re-runs earlier passes only in files with a new failure, and it silently drops earlier failures.

### Unverifiable
- **Claim 2b** (`docs/working/questions.md:172`): the host counts (~1,200 recorded, the failure split, the 15-minute hang) need the host's run logs.
- **Claim 13** (`scripts/test-run-report.sh:21-22`): "about 5 s" measured 13–17 s here under load (the runner's single call took 9–14 s). A quiet-host timing is needed.

---

## Goal-Alignment Note

**Success criterion (verbatim):** A markdown report saved to /workspace/.worktrees/wt-test-run-resume/docs/reviews/code-fact-check-report-r3.md, structured per the code-fact-check skill, with `Commit: 5f42828d` as its first line.

**Answered:** All eight claim groups in the brief got verdicts: the fold header, the --resume help, the temp-file comment, run_log_folded, run_log_decode, the report header, the commit message and Q-429 text, and the test comments. bats 1.8.2's `--filter-status` code was read end to end, and the claims were executed against a scratch copy: the five new tests, the fold mutation, `--jobs`, SIGINT, single-PID TERM, the name decoding, the lock, the write check, the timings and the gates. 30 claims: 17 verified, 6 mostly accurate, 5 incorrect, 2 unverifiable.

**Out of scope:** code-quality or design judgments; behaviour under `scripts/confine-tests.sh` (no confinement primitive in this container); host-side Q-429 figures.

**Escalate:** (1) The documented way to stop a stuck run (`kill -TERM` on "its bats process") does not stop it when sent to the one PID; the run, its hung test and the lock survive. This is the exact Q-429 situation, and the owner will act on that text. (2) The report's failed-test names come out garbled for names containing `_` (67 tests) or non-ASCII punctuation (198), including the test Q-429 hung on. Both are for-author fixes before merge.

**Questions/Decisions:** none.
