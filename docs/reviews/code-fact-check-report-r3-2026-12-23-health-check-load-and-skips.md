Commit: fd37b562

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-23-health-check-load-and-skips
**Scope:** `git diff main...HEAD` (525aa083 to fd37b562), other reviews in docs/reviews/ excluded; replicate 3
**Checked:** 2026-12-23
**Total claims checked:** 24
**Summary:** 19 verified, 3 mostly accurate, 0 stale, 0 incorrect, 2 unverifiable

`$S` is the scratch directory of this replicate (the parent of the log paths below); `$S/new` and `$S/old` are exports of fd37b562 and 525aa083. No claim matches an entry of `docs/reviews/hallucination-patterns.md`.

## Claim 1: "A red set also prints how loaded the machine was when its tests failed; that is for the reader's triage and changes no verdict"
**Location:** `scripts/health-check.sh:62-63`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a red fast or slow set, FAIL and the returned status; does not establish a failure-time reading when no failed test reached the log (it is then read after the run, and the output says so).
**Evidence:** `timeout 110 bash probe-real.sh $S`, cwd `$S`, exit 0, 2026-12-23T22:36:44Z, `/tmp/claude-1000/s/660792527168/scratchpad/2026-12-23-health-check-load-and-skips/fcr3/logs/real.txt`; `timeout 60 bash probe-status.sh $S`, cwd `$S`, exit 0, 2026-12-23T22:37:12Z, `/tmp/claude-1000/s/660792527168/scratchpad/2026-12-23-health-check-load-and-skips/fcr3/logs/status.txt`
**Legibility-target:** for-orchestrator-synthesis

## Claim 2: "flag stale spikes, onboarding and thoughts docs, a listed path or glob that git never tracked, and a date that is no real day (soft warning; only a directory it cannot read fails)"
**Location:** `scripts/health-check.sh:70-72`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the warnings and FAIL=0 for each; does not establish that paths inside parentheses are named (they are not), nor the unreadable-directory failure, which was read only.
**Evidence:** `timeout 100 bash probe-path.sh $S`, cwd `$S`, exit 0, 2026-12-23T22:36:10Z, `/tmp/claude-1000/s/660792527168/scratchpad/2026-12-23-health-check-load-and-skips/fcr3/logs/path.txt`; `timeout 200 bats -f <case> test/scripts/<file>.bats`, cwd `$S/new` (exit 0) and `$S/old` (exit 1), 2026-12-23T22:33:44Z to 22:37:16Z, `/tmp/claude-1000/s/660792527168/scratchpad/2026-12-23-health-check-load-and-skips/fcr3/logs/newcases.txt`
**Legibility-target:** for-orchestrator-synthesis

## Claim 3: "Where the load is read, and the seconds between two looks at the run log. Plain variables, so a test can point them at stub files after sourcing this. / the share of time in which some thread waited for a CPU / The count can include the thread that takes it. ... A thread can end between the glob and the read, so cat's status says nothing. The state follows the last ")": a thread's name can hold blanks and ")"."
**Location:** `scripts/health-check.sh:448-450`, `scripts/health-check.sh:452`, `scripts/health-check.sh:464-468`
**Type:** Configuration / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three variables and their use by the tests; does not establish an exact interval, since a look also takes time on a busy machine. Covers which line (`some`) and fields (avg10, avg60) are read; does not establish the kernel's own accounting. Covers the parse on stub names with blanks and `)`, vanished threads and missing files; does not establish an exact count on a live machine.
**Evidence:** `timeout 200 bats -f <case> test/scripts/<file>.bats`, cwd `$S/new` (exit 0) and `$S/old` (exit 1), 2026-12-23T22:33:44Z to 22:37:16Z, `/tmp/claude-1000/s/660792527168/scratchpad/2026-12-23-health-check-load-and-skips/fcr3/logs/newcases.txt`; `scripts/health-check.sh:452-461`; `timeout 110 bash probe-real.sh $S`, cwd `$S`, exit 0, 2026-12-23T22:36:44Z, `/tmp/claude-1000/s/660792527168/scratchpad/2026-12-23-health-check-load-and-skips/fcr3/logs/real.txt`
**Legibility-target:** for-orchestrator-synthesis

## Claim 4: "Outside a container both describe the machine."
**Location:** `scripts/health-check.sh:463-464`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers only that nothing here contradicts it; does not establish what `/sys/fs/cgroup/cpu.pressure` holds at a host's root cgroup, or on a cgroup v1 host.
**Evidence:** `scripts/health-check.sh:463-478`
**Legibility-target:** for-orchestrator-synthesis

The code reads a fixed path: `LOAD_PROC=/proc LOAD_CGROUP=/sys/fs/cgroup LOAD_POLL=2` (`scripts/health-check.sh:450`). Whether that file exists at the root cgroup and carries system-wide figures is a property of the host kernel. Blocker: this sandbox is a container and has no host to run on. If the file is missing, the output says `CPU pressure not read`, so an error here is not silent.

## Claim 5: "adds a reading to <dir>/load when the newest run log holds more failed tests than at the last call, up to three readings"
**Location:** `scripts/health-check.sh:480-481`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the comparison and the cap of three; does not establish behaviour if the loop is killed between writing `load` and `seen`.
**Evidence:** `timeout 60 bash probe-status.sh $S`, cwd `$S`, exit 0, 2026-12-23T22:37:12Z, `/tmp/claude-1000/s/660792527168/scratchpad/2026-12-23-health-check-load-and-skips/fcr3/logs/status.txt`
**Legibility-target:** for-author

True while the newest log stays the same. When the newest log changes, the count restarts at 0: `[[ "$log" == "$seen_log" || -z "$seen" ]] || seen=0` (`scripts/health-check.sh:489`). A new log with one failure therefore adds a reading even when the last call saw more: the probe went from a log with 6 failed lines to a new one with 1 and got `1 failed so far:`. Precise version: "holds more failed tests than at the last call, or is a new log that holds any".

## Claim 6: "The first call only notes what is there. bats writes a test's line as the test ends, also under --jobs, where its output comes much later. / whole, or not at all"
**Location:** `scripts/health-check.sh:481-483`, `scripts/health-check.sh:493`
**Type:** Behavioral / Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers bats 1.8.2 with GNU parallel, `--jobs 8` lowered to 2 files: failures were logged at 14:36:49 and 14:36:55, and all output came at 14:37:00; does not establish other bats versions. Covers `seen`, written to `seen.new` and renamed; does not establish the same for `load`, which is appended in place.
**Evidence:** `timeout 110 bash probe-real.sh $S`, cwd `$S`, exit 0, 2026-12-23T22:36:44Z, `/tmp/claude-1000/s/660792527168/scratchpad/2026-12-23-health-check-load-and-skips/fcr3/logs/real.txt`; `timeout 60 bash probe-status.sh $S`, cwd `$S`, exit 0, 2026-12-23T22:37:12Z, `/tmp/claude-1000/s/660792527168/scratchpad/2026-12-23-health-check-load-and-skips/fcr3/logs/status.txt`; `scripts/health-check.sh:484-494`
**Legibility-target:** for-orchestrator-synthesis

## Claim 7: "runs them with _note_load looking on, and returns the runner's status / Ends by itself if this script is killed. Its output, and bats' own fd 3, are closed, so a reader of either does not wait for the last sleep. / TERM may be ignored, by inheritance"
**Location:** `scripts/health-check.sh:496-497`, `scripts/health-check.sh:503-504`, `scripts/health-check.sh:508`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers statuses 0, 1, 7 and 124; does not establish behaviour when the runner itself hangs (no time limit is claimed). Covers a SIGKILLed script: the loop was gone 4 s later; the output is redirected to /dev/null and fd 3 closed (read). Does not establish that nothing outlives the run: after a normal end a `sleep 2` with parent 1 was seen, for at most one poll. Covers the inherited-ignore case: with KILL both cases pass, with TERM both hang to their limit; does not establish anything about the runner's own children.
**Evidence:** `timeout 60 bash probe-status.sh $S`, cwd `$S`, exit 0, 2026-12-23T22:37:12Z, `/tmp/claude-1000/s/660792527168/scratchpad/2026-12-23-health-check-load-and-skips/fcr3/logs/status.txt`; `timeout 116 bash mut2.sh $S` (setup_file stubbed in the copies), cwd `$S/mut` (exit 1, 1), `$S/mutb` (exit 137), `$S/new` (exit 0), 2026-12-23T22:43:23Z, `/tmp/claude-1000/s/660792527168/scratchpad/2026-12-23-health-check-load-and-skips/fcr3/logs/mut-1.txt`, `/tmp/claude-1000/s/660792527168/scratchpad/2026-12-23-health-check-load-and-skips/fcr3/logs/mut-2.txt`, `/tmp/claude-1000/s/660792527168/scratchpad/2026-12-23-health-check-load-and-skips/fcr3/logs/mutb-2.txt`, `/tmp/claude-1000/s/660792527168/scratchpad/2026-12-23-health-check-load-and-skips/fcr3/logs/new-2.txt`
**Legibility-target:** for-orchestrator-synthesis

## Claim 8: "what _run_suites noted ... No failed test was seen in a run log. How loaded the machine was after the run"
**Location:** `scripts/health-check.sh:514-520`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a runner with no log and a real failed `setup_file`; does not establish why no failed test was logged.
**Evidence:** `timeout 110 bash probe-real.sh $S`, cwd `$S`, exit 0, 2026-12-23T22:36:44Z, `/tmp/claude-1000/s/660792527168/scratchpad/2026-12-23-health-check-load-and-skips/fcr3/logs/real.txt`; `timeout 200 bats -f <case> test/scripts/<file>.bats`, cwd `$S/new` (exit 0) and `$S/old` (exit 1), 2026-12-23T22:33:44Z to 22:37:16Z, `/tmp/claude-1000/s/660792527168/scratchpad/2026-12-23-health-check-load-and-skips/fcr3/logs/newcases.txt`
**Legibility-target:** for-orchestrator-synthesis

## Claim 9: "Accepts the three spellings the docs use: **Name:** value · Name: value · `Name`: value. Keeps a "*" in the value: a glob. / those with a "/", a "." or a "*" ("dir/" and globs too) and a letter, digit or "_", less a closing "." or "-""
**Location:** `scripts/health-check.sh:902-904`, `scripts/health-check.sh:923-926`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all three spellings, and values that start with `*` or `**/`; does not establish a bold field with a glob right after the colon and no blank, whose leading `*` is dropped (read). Covers `dir/`, `*`, `**`, `?`, hidden files and a closing `.`; does not establish `[ab]` globs, which are cut into other words.
**Evidence:** `timeout 100 bash probe-path.sh $S`, cwd `$S`, exit 0, 2026-12-23T22:36:10Z, `/tmp/claude-1000/s/660792527168/scratchpad/2026-12-23-health-check-load-and-skips/fcr3/logs/path.txt`
**Legibility-target:** for-orchestrator-synthesis

## Claim 10: "A real day, written YYYY-MM-DD"
**Location:** `scripts/health-check.sh:987`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers 2021-02-30 refused; does not establish a date in the future being refused (2099-01-01 reads as fresh).
**Evidence:** `timeout 200 bats -f <case> test/scripts/<file>.bats`, cwd `$S/new` (exit 0) and `$S/old` (exit 1), 2026-12-23T22:33:44Z to 22:37:16Z, `/tmp/claude-1000/s/660792527168/scratchpad/2026-12-23-health-check-load-and-skips/fcr3/logs/newcases.txt`; `timeout 100 bash probe-path.sh $S`, cwd `$S`, exit 0, 2026-12-23T22:36:10Z, `/tmp/claude-1000/s/660792527168/scratchpad/2026-12-23-health-check-load-and-skips/fcr3/logs/path.txt`
**Legibility-target:** for-orchestrator-synthesis

## Claim 11: "A path in neither the index nor this branch's history cannot make the doc stale, so it is named, and the doc is not called fresh. A word in (plain) parentheses is likely commentary ("e.g."), so it is not named."
**Location:** `scripts/health-check.sh:1004-1006`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers tracked, staged, deleted, side-branch-only, untracked, glob and `dir/` paths, and `ls-files` or `log` failing (a warning, and the run goes on under `set -e`); does not establish nested parentheses, or a doc whose only unknown path is in parentheses (it is called fresh).
**Evidence:** `timeout 100 bash probe-path.sh $S`, cwd `$S`, exit 0, 2026-12-23T22:36:10Z, `/tmp/claude-1000/s/660792527168/scratchpad/2026-12-23-health-check-load-and-skips/fcr3/logs/path.txt`
**Legibility-target:** for-orchestrator-synthesis

## Claim 12: "using hypothesis logs, a count of workflow size, and usage reports"
**Location:** `guides/README.md:23`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the three evidence sources in the checklist; does not establish that the checklist's own commands work.
**Evidence:** `guides/README.md:23`, `guides/subtraction-checklist.md:18-78`
**Legibility-target:** for-orchestrator-synthesis

## Claim 13: "In a glob, `*` also matches across `/`, as in `git log -- '<glob>'` / It reads the `Relevant paths:` line only, takes the words on it that hold a `/`, a `.` or a `*` and at least one letter, digit or `_` (list `Makefile` as `./Makefile`), and warns about a path outside parentheses that git never tracked."
**Location:** `guides/doc-freshness.md:41`, `guides/doc-freshness.md:62`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `src/*.sh` matching `src/sub/b.sh` in git log and ls-files; does not establish `:(glob)` pathspecs. Covers each part, `./Makefile` included; does not say that a word in parentheses still counts for staleness (it does), or that "never tracked" means this branch's history and index.
**Evidence:** `timeout 100 bash probe-path.sh $S`, cwd `$S`, exit 0, 2026-12-23T22:36:10Z, `/tmp/claude-1000/s/660792527168/scratchpad/2026-12-23-health-check-load-and-skips/fcr3/logs/path.txt`; `timeout 30 bash paren.sh $S`, cwd the worktree, exit 0, 2026-12-23 about 22:40Z, `/tmp/claude-1000/s/660792527168/scratchpad/2026-12-23-health-check-load-and-skips/fcr3/logs/paren.txt`
**Legibility-target:** for-orchestrator-synthesis

## Claim 14: "one with no tag, or with any other category, fails the run before a test starts / Any other category would run under neither --fast nor --slow."
**Location:** `scripts/run-tests.sh:3-4`, `scripts/run-tests.sh:398`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `--fast`, `--slow` and `--all`; does not establish it for a run of named files, which checks only those files (`test/b.bats` ran beside a mistyped `typo.bats`). Covers the old runner: `fsat` ran only under `--all` (or when named, read); does not establish anything beyond the tag filter.
**Evidence:** `timeout 30 scripts/run-tests.sh <flag>` with the old and new runner, cwd the throwaway repo `$S/real.Hs76`, exit 0 with the old runner, 1 with the new for the three flags and 0 for a named file, 2026-12-23T22:47:50Z, `/tmp/claude-1000/s/660792527168/scratchpad/2026-12-23-health-check-load-and-skips/fcr3/logs/oldtag.txt`; `timeout 200 bats -f <case> test/scripts/<file>.bats`, cwd `$S/new` (exit 0) and `$S/old` (exit 1), 2026-12-23T22:33:44Z to 22:37:16Z, `/tmp/claude-1000/s/660792527168/scratchpad/2026-12-23-health-check-load-and-skips/fcr3/logs/newcases.txt`
**Legibility-target:** for-orchestrator-synthesis

## Claim 15: "A failed test in the log of an earlier run is not this run's. ... The runner lowers the load only once the failure's reading is there. / A deleted path was tracked once, and what is in parentheses is commentary."
**Location:** `test/scripts/health-check.bats:368-395`, `test/scripts/health-check.bats:969`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the stubs and the wait loop; does not establish the order if no reading comes in 20 s, when the runner goes on and the case fails. Covers `gone.sh` and `(e.g. was/here.sh)` in the case; does not establish other shapes of commentary.
**Evidence:** `timeout 200 bats -f <case> test/scripts/<file>.bats`, cwd `$S/new` (exit 0) and `$S/old` (exit 1), 2026-12-23T22:33:44Z to 22:37:16Z, `/tmp/claude-1000/s/660792527168/scratchpad/2026-12-23-health-check-load-and-skips/fcr3/logs/newcases.txt`; `test/scripts/health-check.bats:368-401`
**Legibility-target:** for-orchestrator-synthesis

## Claim 16: "in-progress (built and tested, review next)"
**Location:** `docs/working/research-2026-12-23-health-check-load-and-skips.md:6`
**Type:** Staleness
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the review state the branch's own commits record; does not establish what the coming pass will decide.
**Evidence:** `docs/working/research-2026-12-23-health-check-load-and-skips.md:6`, commit b18bbfb4
**Legibility-target:** for-author

At fd37b562 a first review has already happened: the commit before it is titled "never hang on an ignored TERM, and close the first review's findings" (commit b18bbfb4), and it edited this doc. Precise version: "first review's findings closed, final review and full check next".

## Claim 17: "With `--jobs`, a file's output appears only after the file and all before it end ... A failed one starts with `failed `. The lines hold no time. ... [observed here: 57 against 1435]"
**Location:** `docs/working/research-2026-12-23-health-check-load-and-skips.md:10-14`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the log format, the held-back output, container against system-wide counts differing (17 against 69 running, 185 threads against 2025) and check 11's and the tag filter's old behaviour; does not establish the exact 57 and 1435, a past reading.
**Evidence:** `timeout 110 bash probe-real.sh $S`, cwd `$S`, exit 0, 2026-12-23T22:36:44Z, `/tmp/claude-1000/s/660792527168/scratchpad/2026-12-23-health-check-load-and-skips/fcr3/logs/real.txt`; `timeout 200 bats -f <case> test/scripts/<file>.bats`, cwd `$S/new` (exit 0) and `$S/old` (exit 1), 2026-12-23T22:33:44Z to 22:37:16Z, `/tmp/claude-1000/s/660792527168/scratchpad/2026-12-23-health-check-load-and-skips/fcr3/logs/newcases.txt`
**Legibility-target:** for-orchestrator-synthesis

## Claim 18: "The load lines change no verdict and nothing retries. ... The seven docs here give the same seven lines, with the same counts, as before. ... A bad path or date stays a warning."
**Location:** `docs/working/research-2026-12-23-health-check-load-and-skips.md:18-20`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the seven docs, byte for byte equal under both scripts; does not establish equal results for docs that use `dir/`, globs or bad dates, which change on purpose.
**Evidence:** `check_doc_freshness` of each script version with REPO_ROOT set to the worktree, cwd `$S`, exit 0 and 0, 2026-12-23T22:36:03Z, `/tmp/claude-1000/s/660792527168/scratchpad/2026-12-23-health-check-load-and-skips/fcr3/logs/fresh.txt`; `timeout 60 bash probe-status.sh $S`, cwd `$S`, exit 0, 2026-12-23T22:37:12Z, `/tmp/claude-1000/s/660792527168/scratchpad/2026-12-23-health-check-load-and-skips/fcr3/logs/status.txt`
**Legibility-target:** for-orchestrator-synthesis

## Claim 19: "One more look follows the end of the set."
**Location:** `docs/working/research-2026-12-23-health-check-load-and-skips.md:54`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the final call in `_run_suites`; does not establish anything for the printed result, which is the same either way.
**Evidence:** `scripts/health-check.sh:498-512`
**Legibility-target:** for-author

Only after a red set: `(( rc == 0 )) || _note_load "$dir"   # a failure since the last look` (`scripts/health-check.sh:510`). Precise version: "One more look follows the end of a red set".

## Claim 20: "A test's failure is therefore read at most about 2 s late ... for the first three such looks ... The readings are printed only when the set is red. / Paths inside parentheses still count for staleness, as before. ... counts under "missing fields" ... the default leaves out a file that was added and deleted on a merged side branch"
**Location:** `docs/working/research-2026-12-23-health-check-load-and-skips.md:54`, `docs/working/research-2026-12-23-health-check-load-and-skips.md:58-61`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers two real failures, logged 14:36:49 and 14:36:55 and read 14:36:51 and 14:36:57; does not establish a bound on an overloaded machine, as the doc says. Covers all three, and the three plain variables; does not establish octopus or rebased histories.
**Evidence:** `timeout 110 bash probe-real.sh $S`, cwd `$S`, exit 0, 2026-12-23T22:36:44Z, `/tmp/claude-1000/s/660792527168/scratchpad/2026-12-23-health-check-load-and-skips/fcr3/logs/real.txt`; `timeout 30 bash paren.sh $S`, cwd the worktree, exit 0, 2026-12-23 about 22:40Z, `/tmp/claude-1000/s/660792527168/scratchpad/2026-12-23-health-check-load-and-skips/fcr3/logs/paren.txt`; `timeout 100 bash probe-path.sh $S`, cwd `$S`, exit 0, 2026-12-23T22:36:10Z, `/tmp/claude-1000/s/660792527168/scratchpad/2026-12-23-health-check-load-and-skips/fcr3/logs/path.txt`
**Legibility-target:** for-orchestrator-synthesis

## Claim 21: "Each new case fails on the old scripts (525aa083) and passes on the new [and the table's old-code column] / With the real `run-tests.sh`, bats and load files, in a throwaway repo with two failing tests 6 s apart: two readings, 6 s apart, before the end of the run. / With the loop stopped by TERM instead of KILL, the second case is killed at its time limit and fails."
**Location:** `docs/working/research-2026-12-23-health-check-load-and-skips.md:79-88`, `docs/working/research-2026-12-23-health-check-load-and-skips.md:88`, `docs/working/research-2026-12-23-health-check-load-and-skips.md:89`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the four cases and what each printed on the old code; does not establish the rest of either suite. Covers a repeat with the same shape (14:36:51, 14:36:57, end 14:37:00); does not establish more than two files. Covers that mutation (failed at 60.1 s); does not say that the first case fails the same way, which it does. Also bears out commit fd37b562: with its parent's `timeout 60` the case never ended.
**Evidence:** `timeout 200 bats -f <case> test/scripts/<file>.bats`, cwd `$S/new` (exit 0) and `$S/old` (exit 1), 2026-12-23T22:33:44Z to 22:37:16Z, `/tmp/claude-1000/s/660792527168/scratchpad/2026-12-23-health-check-load-and-skips/fcr3/logs/newcases.txt`; `timeout 110 bash probe-real.sh $S`, cwd `$S`, exit 0, 2026-12-23T22:36:44Z, `/tmp/claude-1000/s/660792527168/scratchpad/2026-12-23-health-check-load-and-skips/fcr3/logs/real.txt`; `timeout 116 bash mut2.sh $S` (setup_file stubbed in the copies), cwd `$S/mut` (exit 1, 1), `$S/mutb` (exit 137), `$S/new` (exit 0), 2026-12-23T22:43:23Z, `/tmp/claude-1000/s/660792527168/scratchpad/2026-12-23-health-check-load-and-skips/fcr3/logs/mut-1.txt`, `/tmp/claude-1000/s/660792527168/scratchpad/2026-12-23-health-check-load-and-skips/fcr3/logs/mut-2.txt`, `/tmp/claude-1000/s/660792527168/scratchpad/2026-12-23-health-check-load-and-skips/fcr3/logs/mutb-2.txt`, `/tmp/claude-1000/s/660792527168/scratchpad/2026-12-23-health-check-load-and-skips/fcr3/logs/new-2.txt`
**Legibility-target:** for-orchestrator-synthesis

## Claim 22: "`scripts/hermeticity-lint --root .`: exit 0. `scripts/confine-tests.sh --probe`: exit 3"
**Location:** `docs/working/research-2026-12-23-health-check-load-and-skips.md:90-91`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both statuses and the quoted message; does not establish hermeticity itself.
**Evidence:** `timeout 160 scripts/hermeticity-lint --root .` (exit 0) and `timeout 10 scripts/confine-tests.sh --probe` (exit 3), cwd the worktree, 2026-12-23T22:48:11Z, `/tmp/claude-1000/s/660792527168/scratchpad/2026-12-23-health-check-load-and-skips/fcr3/logs/lint.txt`
**Legibility-target:** for-orchestrator-synthesis

## Claim 23: "about 260 changed lines outside `docs/` ... the header of `scripts/lib/run-log.sh` names two scripts that source it; `scripts/health-check.sh` is now a third ... check 11 still does not see [five shapes]"
**Location:** `docs/working/research-2026-12-23-health-check-load-and-skips.md:111-113`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers 264 lines (242 added, 22 removed), also commit b18bbfb4's "264 code lines", the header, and each blind spot; does not say that `src/[ab].sh` is misread as `src/` and `.sh`, and warned about.
**Evidence:** `timeout 100 bash probe-path.sh $S`, cwd `$S`, exit 0, 2026-12-23T22:36:10Z, `/tmp/claude-1000/s/660792527168/scratchpad/2026-12-23-health-check-load-and-skips/fcr3/logs/path.txt`; `scripts/lib/run-log.sh:2-4`
**Legibility-target:** for-orchestrator-synthesis

## Claim 24: "A1 to A4, C1 to C3 of the rubric: the load watcher is stopped with KILL, its state file is replaced whole, check 11 keeps a glob's closing "?" and walks history only for a path the index lacks"
**Location:** `commit b18bbfb4`
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the four code changes, all present; does not establish that they are findings A1 to A4 and C1 to C3.
**Evidence:** `scripts/health-check.sh:493`, `scripts/health-check.sh:508`, `scripts/health-check.sh:928-929`, `scripts/health-check.sh:1010-1011`
**Legibility-target:** for-orchestrator-synthesis

The changes are there, for example `kill -KILL "$watcher" 2>/dev/null || true` (`scripts/health-check.sh:508`) and `[A-Za-z0-9_./*?-]+` (`scripts/health-check.sh:928`). The mapping to rubric numbers could not be checked: this task forbids reading the branch's other reviews. Anyone who may open the rubric can settle it.

## Claims Requiring Attention
### Incorrect
- none
### Stale
- none
### Mostly Accurate
- **Claim 5** (`scripts/health-check.sh:480-481`): say that a new log restarts the count.
- **Claim 16** (`docs/working/research-2026-12-23-health-check-load-and-skips.md:6`): a first review has already been closed.
- **Claim 19** (`docs/working/research-2026-12-23-health-check-load-and-skips.md:54`): the last look happens only after a red set.
### Unverifiable
- **Claim 4** (`scripts/health-check.sh:463-464`): needs a run on a host outside a container.
- **Claim 24** (`commit b18bbfb4`): needs the rubric, which this task may not open.

## Goal-Alignment Note
- **Success criterion:** a report saved to the output path, structured per the code-fact-check skill, for the full branch diff.
- **Answered:** the brief's seven areas, by running the code where that was possible; no claim is Incorrect or Stale.
- **Out of scope:** the other review files of this branch, code quality, and the full suite and full health check (not run, as told).
- **Escalate:** nothing blocks. The three Mostly accurate claims are wording fixes.
