# Code Fact-Check Report

Commit: 63555aa3

**Commit:** 63555aa3
**Replication:** k=3

**Repository:** /workspace/.worktrees/wt-2026-12-23-health-check-load-and-skips
**Scope:** branch diff `main...HEAD` (base 525aa083), its commit messages and the research doc
**Checked:** 2026-12-23
**Total claims checked:** 28 (merged; r1 checked 28, r2 25, r3 26; text and numbering are r1's)
**Summary:** 23 verified, 3 mostly accurate, 0 stale, 0 incorrect, 2 unverifiable

No claim matches an entry of `docs/reviews/hallucination-patterns.md`.
Execution logs: `P/` is `/tmp/claude-1000/s/660792527168/scratchpad/2026-12-23-health-check-load-and-skips/p3r1/` and `L/` is `P/log/` (session scratch, not kept in the repo). `P/new`, `P/old`, `P/mid` and `P/term` are clones with the scripts of 63555aa3, 525aa083, fd37b562, and 63555aa3 with KILL changed to TERM. Times are UTC, 2026-12-23.

| Log | Command (working directory) | Exit | Time |
|---|---|---|---|
| L/fresh-new.txt, L/fresh-old.txt | source `scripts/health-check.sh`, then `check_doc_freshness` (P/new, P/old) | 0, 0 | 23:02, 23:04 |
| L/lock-new.txt, L/lock-mid.txt | `bats test/scripts/health-check-lock.bats` (P/new, P/mid) | 0, 1 | 23:02, 23:06 |
| L/load-new.txt, L/load-old.txt | `HEALTH_CHECK_LOCK_HELD=1 bats -f '<the two new gate 5 cases and the new gate 11 case>' test/scripts/health-check.bats` (P/new, P/old; exact filter in the log) | 0, 1 | 23:03, 23:05 |
| L/cat-new.txt, L/cat-old.txt | `bats -f 'neither fast nor slow' test/scripts/run-tests.bats` (P/new, P/old) | 0, 1 | 23:04, 23:06 |
| L/term.txt | the two gate 5 cases (P/term) | 1 | 23:06 |
| L/real.txt | `bash P/e.sh`: real runner and bats (throwaway repo P/e/repo) | 0 | 23:02 |
| L/paths.txt | `bash P/g.sh`: check 11 path cases (throwaway repo P/g) | 0 | 23:02 |
| L/watch.txt | `bash P/f.sh`: the load functions (P/f) | 0 | 23:03 |
| L/lint.txt | `scripts/hermeticity-lint --root .`, then `scripts/confine-tests.sh --probe` (worktree) | 0, 3 | 23:03 |

---
## Claim 1: "warns about a path git never tracked"
**Location:** commit d4e152b5 (message body)
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers which unknown paths are named; does not cover the header, warning, comment, guide and research doc at HEAD, which all say it correctly (claims 4, 17, 20, 22).
**Legibility-target:** for-author
The check looks in the index and in the history of HEAD only: `log -1 --full-history --format=%h -- "$path"` (`scripts/health-check.sh:1009`; excerpt ends inside the lookup loop, enclosing check_doc_freshness() continues to its summary line — read).
In the probe, `other.sh`, committed only on another branch, was warned about: "lists other.sh, which matches nothing in git's index or this branch's history" (L/paths.txt). Git does track that file.
Precise version: "a path in neither git's index nor this branch's history". Commit 63555aa3 already corrects the files; only this message keeps the older wording.
**Evidence:** `scripts/health-check.sh:1002-1022`, L/paths.txt
**Replicate verdicts:** r1=Mostly accurate · r2=— · r3=Mostly accurate
**Replicate annotations:** r1: "Covers which unknown paths are named; does not cover the header, warning, comment, guide and research doc at HEAD, which all say it correctly (claims 4, 17, 20, 22)." · r3 (claim 1): "Covers what check 11 names as unknown; does not establish anything about the texts at HEAD, which all say index and branch history (Claim 21)."

## Claim 2: "Size: 264 code lines" / "Size: 266 code lines"; plain `timeout` "sent TERM, which the case itself ignores"
**Location:** commits b18bbfb4, 63555aa3, fd37b562 (message bodies)
**Type:** Configuration / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the two diff counts (264, 266) and the ignored signal; does not establish that the old test file as a whole hung.
**Legibility-target:** for-orchestrator-synthesis
**Evidence:** `workflows/pr-prep.md:86-92`, `test/scripts/health-check.bats:388-391`
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Covers the two diff counts (264, 266) and the ignored signal; does not establish that the old test file as a whole hung." · r2 (claim 1): "Covers the lock suite (3 of 3 fail at fd37b562's script, 3 of 3 pass at HEAD), `timeout` with TERM ignored (5 s against a limit of 2), the KILL form, both sizes, and that never-tracked paths are warned about; does not establish that only those are (a path tracked on another branch is warned about too)." · r3 (claim 2, 3): "Covers the code of both commits, the size count and the `timeout` TERM/KILL difference (limit shortened to 5 s for the probe); does not establish the rubric row numbers they cite (reviews not read, by brief)." / "Covers 3 of 3 failing with fd37b562's script and 3 of 3 passing at HEAD, plus the count; does not establish that the author's own full run showed it, nor the rubric row numbers."

## Claim 3: "A full health check found ..."; "(rubric R1, A6, A7, C5)"; "A1 to A4, C1 to C3 of the rubric"
**Location:** commits 63555aa3, b18bbfb4 (message bodies)
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** High
**Verification mode:** static
**Scope:** Covers nothing beyond the mechanism, which claim 26 confirms; does not establish what the rubric rows say or that a full run was the discoverer.
**Legibility-target:** for-orchestrator-synthesis
paraphrased — no quote available because the brief bars reading this branch's other reviews and running the full health check. To verify: compare the row ids with the rubric, and read that run's log.
**Evidence:** commits 63555aa3, b18bbfb4
**Replicate verdicts:** r1=Unverifiable · r2=Unverifiable · r3=—
**Replicate annotations:** r1: "Covers nothing beyond the mechanism, which claim 26 confirms; does not establish what the rubric rows say or that a full run was the discoverer." · r2 (claim 2): "Covers nothing beyond the code changes in claim 1; does not establish that the rubric's ids match them."

## Claim 4: "`*` also matches across `/`"; "warns about a path outside parentheses that is neither in git's index nor in the branch's history"
**Location:** `guides/doc-freshness.md:41`, `guides/doc-freshness.md:62`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers globs, `./Makefile` against `Makefile`, a wrapped line, parentheses, and staged, untracked and other-branch paths; does not cover nested parentheses (the rest is still named) or a word whose only `.` closes it (dropped).
**Legibility-target:** for-orchestrator-synthesis
**Evidence:** `scripts/health-check.sh:921-928`, `scripts/health-check.sh:1002-1022`, L/paths.txt
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Covers globs, `./Makefile` against `Makefile`, a wrapped line, parentheses, and staged, untracked and other-branch paths; does not cover nested parentheses (the rest is still named) or a word whose only `.` closes it (dropped)." · r2 (claim 4, 5): "Covers `src/*.sh` matching `src/deep/d.sh` through git; does not establish `:(glob)` pathspecs or bracket globs, which check 11 splits." / "Covers the word rule, `./Makefile`, the parentheses exclusion and the index/history lookup; does not establish that a word whose only dot is its last character is taken (`Makefile.` is dropped), or that a thought with only `Relevant paths` is read (selection is on `Last verified`)." · r3 (claim 5, 6): "Covers `*` in git's default pathspec (`x/*.sh` found `x/y/z.sh`); does not establish `[ab]` globs in check 11, which it splits (Claim 23)." / "Covers the doc set, the one-line reading, the word rule, `./Makefile` and the lookup; does not establish that every word inside nested parentheses is spared (`(a (b) c.d)` still names `c.d`), nor a word whose only `.` closes it, which is dropped."

## Claim 5: "hypothesis logs, a count of workflow size, and usage reports"
**Location:** `guides/README.md:23`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the checklist's three evidence sources; does not establish that each still produces output.
**Legibility-target:** for-orchestrator-synthesis
**Evidence:** `guides/subtraction-checklist.md:18-75`
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Covers the checklist's three evidence sources; does not establish that each still produces output." · r2 (claim 3): "Covers the three inputs against the checklist's sections; does not establish the pre-existing promise of a rewritten version." · r3 (claim 4): "Covers the three evidence sources the checklist lists; does not establish the unchanged sentence on the deep audit's future rewrite."

## Claim 6: "A red set also prints how loaded the machine was when its tests failed; ... changes no verdict"
**Location:** `scripts/health-check.sh:62-64`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers FAIL=1 after red and FAIL=0 after green sets, with and without load files; does not say that only the first three readings are kept, or that with no failed test in the log the reading is from after the run (the output says so).
**Legibility-target:** for-orchestrator-synthesis
**Evidence:** `scripts/health-check.sh:512-576`, L/real.txt, L/load-new.txt
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Covers FAIL=1 after red and FAIL=0 after green sets, with and without load files; does not say that only the first three readings are kept, or that with no failed test in the log the reading is from after the run (the output says so)." · r2 (claim 6): "Covers red sets with a failed test in the run log, unchanged FAIL, and no retry; does not establish the time for a red set with no logged failure, where the load is read after the run and the output says so." · r3 (claim 7): "Covers a red set with failed tests in the run log, and `fail` being called before and apart from the load lines; does not establish a reading at the failure for a fourth and later look, or for a set red with no failed test logged, where it is taken after the run and the output says so."

## Claim 7: "Plain variables, so a test can point them at stub files after sourcing this"
**Location:** `scripts/health-check.sh:446-448`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three variables set after sourcing; does not make them settable from the environment (sourcing overwrites them).
**Legibility-target:** for-orchestrator-synthesis
**Evidence:** `test/scripts/health-check.bats:388-391`, L/load-new.txt
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Covers the three variables set after sourcing; does not make them settable from the environment (sourcing overwrites them)." · r2 (claim 8): "Covers use of all three variables by the load functions and the tests; does not establish an exact interval, since each look adds its own time; covers that the `some` line's avg10 and avg60 are what is printed; does not establish the kernel's own accounting, taken from general knowledge." · r3 (claim 9): "Covers the three variables and their use by the tests; does not establish an exact interval: the time of the look itself is added to the sleep."

## Claim 8: "the share of time in which some thread waited for a CPU"
**Location:** `scripts/health-check.sh:450`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the parsed `some` averages and the not-read text; does not establish whose threads count, which depends on the file.
**Legibility-target:** for-orchestrator-synthesis
**Evidence:** `scripts/health-check.sh:450-459`, L/watch.txt, L/load-new.txt
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Covers the parsed `some` averages and the not-read text; does not establish whose threads count, which depends on the file." · r2 (claim 8): "Covers use of all three variables by the load functions and the tests; does not establish an exact interval, since each look adds its own time; covers that the `some` line's avg10 and avg60 are what is printed; does not establish the kernel's own accounting, taken from general knowledge." · r3 (claim 10): "Covers that the `some` line's avg10 and avg60 are the numbers printed; the meaning of `some` is the kernel's and was taken from general knowledge, not from its documentation."

## Claim 9: "Outside a container both describe the machine."
**Location:** `scripts/health-check.sh:461-462`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers which files are read; does not establish what they hold on a bare host.
**Legibility-target:** for-orchestrator-synthesis
The first line reads `"$LOAD_PROC"/[0-9]*/task/[0-9]*/stat` and `"$LOAD_CGROUP/cpu.pressure"` (`scripts/health-check.sh:467-469`; excerpt ends :469, enclosing _load_reading() continues to :476 — read).
Execution is required and blocked: no host outside a container is reachable from here. Nothing seen contradicts the claim. To verify: compare `/sys/fs/cgroup/cpu.pressure` with `/proc/pressure/cpu` on a bare host.
**Evidence:** `scripts/health-check.sh:461-476`
**Replicate verdicts:** r1=Unverifiable · r2=Unverifiable · r3=Unverifiable
**Replicate annotations:** r1: "Covers which files are read; does not establish what they hold on a bare host." · r2 (claim 9): "Covers that both lines are read from system paths; does not establish what `/sys/fs/cgroup/cpu.pressure` holds on a host." · r3 (claim 12): "Covers nothing beyond the paths read; does not establish what the root cgroup's `cpu.pressure` holds on a host, or that it exists there."

## Claim 10: "The count can include the thread that takes it"; "cat's status says nothing"; "The state follows the last ")""
**Location:** `scripts/health-check.sh:462-466`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers names holding blanks and `)` through the stub files, and a live reading; does not make the count an instant snapshot.
**Legibility-target:** for-orchestrator-synthesis
**Evidence:** `scripts/health-check.sh:463-476`, `test/scripts/health-check.bats:374-375`, L/watch.txt
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Covers names holding blanks and `)` through the stub files, and a live reading; does not make the count an instant snapshot." · r2 (claim 10): "Covers `cat` seeing itself in state R and names holding blanks and ")"; does not establish that the count is atomic across threads." · r3 (claim 11): "Covers two lines, the last-`)` parsing (stub names `a) S b` and `R x`) and the race with ending threads; does not establish the 'Outside a container' sentence (Claim 12)."

## Claim 11: "adds a reading ... more failed tests than at the last call, or is a new one that holds any, up to three readings. The first call only notes what is there."
**Location:** `scripts/health-check.sh:478-480`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the first call, a new log, an unchanged log and the cap of three over five increases; does not cover a new log whose name sorts below the previous one.
**Legibility-target:** for-orchestrator-synthesis
**Evidence:** `scripts/health-check.sh:482-492`, L/watch.txt
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Covers the first call, a new log, an unchanged log and the cap of three over five increases; does not cover a new log whose name sorts below the previous one." · r2 (claim 11): "Covers an older log's failure being ignored, a new log, and two rises in one log; the cap of three rests on reading; does not establish a single reading per failure if KILL lands between the reading and the state file." · r3 (claim 13): "Covers all these branches, called directly; does not establish one reading per failure: failures between two looks share one, and a look killed after its reading but before its state file could be repeated by the last look."

## Claim 12: "bats writes a test's line as the test ends, also under --jobs, where its output comes much later"
**Location:** `scripts/health-check.sh:480-481`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a real `--jobs` run (first log line seen 15:02:39, its output 15:02:52 local time); does not cover a retried test or a failed setup_file, which write no line then.
**Legibility-target:** for-orchestrator-synthesis
**Evidence:** `/usr/libexec/bats-core/bats-exec-test:185-186`, L/real.txt
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Covers a real `--jobs` run (first log line seen 15:02:39, its output 15:02:52 local time); does not cover a retried test or a failed setup_file, which write no line then." · r2 (claim 12): "Covers bats 1.8.2 with --jobs 2: failures at 15:04:21 and 15:04:27, read at :22 and :28, output at :33; does not establish it for a failed setup_file, which leaves no line." · r3 (claim 14): "Covers bats 1.8.2 with `--jobs` through the real runner (first failure logged at 15:04:35.9, its output at 15:04:49.8); does not establish a failed `setup_file`, which logs no line."

## Claim 13: "as bats picks it"
**Location:** `scripts/health-check.sh:484`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the same first-name-of-`ls -1r` rule in bats and in run_log_newest's comment; does not say that bats uses it to find the previous log rather than the current one.
**Legibility-target:** for-orchestrator-synthesis
**Evidence:** `/usr/libexec/bats-core/bats-exec-suite:227-228`, `scripts/lib/run-log.sh:11-18`
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Covers the same first-name-of-`ls -1r` rule in bats and in run_log_newest's comment; does not say that bats uses it to find the previous log rather than the current one." · r2 (claim 13): "Covers the same `ls -1r`, first name, as bats and as run_log_newest's comment describes; does not establish that bats itself reads a previous log without --filter-status." · r3 (claim 15): "Covers the same first name of `ls -1r` as bats and `run_log_newest`; does not establish that this is the log bats writes, which it names by the clock (a clock set back would differ), nor equal order under different locales."

## Claim 14: "whole, or not at all"
**Location:** `scripts/health-check.sh:491`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the `seen` file, written under a per-process name in the same directory and renamed; does not cover the `load` file, where a KILL between the two writes could repeat a reading.
**Legibility-target:** for-orchestrator-synthesis
**Evidence:** `scripts/health-check.sh:482-510`
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Covers the `seen` file, written under a per-process name in the same directory and renamed; does not cover the `load` file, where a KILL between the two writes could repeat a reading." · r2 (claim 14): "Covers write to a per-process name, then rename in the same directory; does not establish removal of the temporary file after a KILL (the caller's `rm -rf` does that)." · r3 (claim 16): "Covers readers of `seen`: a rename in one directory, from a name that `$BASHPID` makes different for the watcher and the script; does not establish that a killed look leaves no `seen.<pid>` file (check 5 removes the directory)."

## Claim 15: "returns the runner's status"; "Ends by itself if this script is killed"; "a reader of either does not wait for the last sleep"
**Location:** `scripts/health-check.sh:494-502`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers statuses 0, 1, 7 and 143, a SIGKILLed script, and a pipe that closed after 1 s with an 8 s poll; one orphaned `sleep` can outlive the run by up to LOAD_POLL seconds, holding neither output.
**Legibility-target:** for-orchestrator-synthesis
**Evidence:** `scripts/health-check.sh:496-510`, L/watch.txt
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Covers statuses 0, 1, 7 and 143, a SIGKILLed script, and a pipe that closed after 1 s with an 8 s poll; one orphaned `sleep` can outlive the run by up to LOAD_POLL seconds, holding neither output." · r2 (claim 15, 16): "Covers status 7 returned with TERM ignored and not; does not establish behaviour outside an errexit-suppressed caller." / "Covers the watcher being gone 6 s after a KILL of the script; the output part rests on reading (1 and 2 go to /dev/null, 3 is closed); does not establish that the last `sleep` dies with the watcher: it can live up to 2 s more." · r3 (claim 17): "Covers status 3 returned, a piped reader done in 77 ms with a 2 s poll, the watcher gone within 3.5 s of a SIGKILL of the script, and the hang with TERM in place of KILL; does not establish that the last `sleep` ends with the watcher (it can live up to 2 s more), nor that the runner ends when the script is killed (it does not)."

## Claim 16: "TERM may be ignored, by inheritance"; "a failure since the last look"; _say_load's comment and messages
**Location:** `scripts/health-check.sh:506-520`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a prompt return with TERM ignored, and the hang when KILL is replaced by TERM; does not cover a watcher in uninterruptible sleep.
**Legibility-target:** for-author
**Evidence:** `scripts/health-check.sh:496-522`, L/watch.txt, L/term.txt
**Replicate verdicts:** r1=Verified · r2=Mostly accurate · r3=Verified
**Replicate annotations:** r1: "Covers a prompt return with TERM ignored, and the hang when KILL is replaced by TERM; does not cover a watcher in uninterruptible sleep." · r2 (claim 17, 18): "Covers the hang coming back when KILL is swapped for TERM; does not establish which real callers ignore TERM." / "Covers both branches of `_say_load`; does not establish anything about the printed wording, which is right in both." · r3 (claim 17, 18): "Covers status 3 returned, a piped reader done in 77 ms with a 2 s poll, the watcher gone within 3.5 s of a SIGKILL of the script, and the hang with TERM in place of KILL; does not establish that the last `sleep` ends with the watcher (it can live up to 2 s more), nor that the runner ends when the script is killed (it does not)." / "Covers both branches, noted readings and the reading after the run; does not establish why no failed test was logged." · r2 (claim 18): "_say_load also takes a reading itself when nothing was noted; the printed text is right"

## Claim 17: "a listed path or glob found in neither git's index nor this branch's history, and a date that is no real day (soft warning; only a directory it cannot read fails)"
**Location:** `scripts/health-check.sh:70-72`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers unknown paths, bad dates and failed git lookups, all with FAIL=0; the unreadable-directory half was read, not run, and the header does not mention that paths in parentheses are not named.
**Legibility-target:** for-orchestrator-synthesis
**Evidence:** `scripts/health-check.sh:930-1042`, L/paths.txt, L/load-new.txt
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Covers unknown paths, bad dates and failed git lookups, all with FAIL=0; the unreadable-directory half was read, not run, and the header does not mention that paths in parentheses are not named." · r2 (claim 7): "Covers deleted, staged, merged-side-branch, other-branch, untracked and never-existing paths and 2021-02-30, all with FAIL=0; does not establish anything for paths in parentheses, which are not named." · r3 (claim 8): "Covers the two new warnings with FAIL=0, also with a corrupt index; does not mention, or establish, the exemption for words in parentheses."

## Claim 18: "Accepts the three spellings the docs use ... Keeps a "*" in the value: a glob."
**Location:** `scripts/health-check.sh:900-902`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three spellings and `**/a.sh` after a blank; does not cover a glob with no blank after the colon, whose leading stars are stripped.
**Legibility-target:** for-orchestrator-synthesis
**Evidence:** `scripts/health-check.sh:903-919`, L/paths.txt
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Covers the three spellings and `**/a.sh` after a blank; does not cover a glob with no blank after the colon, whose leading stars are stripped." · r2 (claim 19): "Covers the three spellings in the seven docs and `src/*.sh`; does not establish a value that starts with `*` directly after the colon, with no blank; covers `dir/`, globs, a closing `?`, and `e.g.`; does not establish that a word whose only dot is the closing one counts (the strip comes first)." · r3 (claim 19): "Covers the three spellings and `**/a.s?`; does not establish a glob that follows the colon with no blank (`paths:*.md`), whose first `*` is taken as bold."

## Claim 19: "those with a "/", a "." or a "*" ... less a closing "." or "-""; "A real day, written YYYY-MM-DD"
**Location:** `scripts/health-check.sh:921-924`, `scripts/health-check.sh:985`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `dir/`, globs, a closing `?` or `.`, and 2021-02-30; does not cover other characters (`src/[ab].sh` is split) or a future date (reads as fresh).
**Legibility-target:** for-orchestrator-synthesis
**Evidence:** `scripts/health-check.sh:925-928`, `scripts/health-check.sh:985-990`, L/paths.txt, L/load-new.txt
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Covers `dir/`, globs, a closing `?` or `.`, and 2021-02-30; does not cover other characters (`src/[ab].sh` is split) or a future date (reads as fresh)." · r2 (claim 19): "Covers the three spellings in the seven docs and `src/*.sh`; does not establish a value that starts with `*` directly after the colon, with no blank; covers `dir/`, globs, a closing `?`, and `e.g.`; does not establish that a word whose only dot is the closing one counts (the strip comes first)." · r3 (claim 20): "Covers the rule as written; does not establish that a word whose only `.` closes it is kept (the `.` goes first, then the word is dropped)."

## Claim 20: "A path in neither the index nor this branch's history cannot make the doc stale, so it is named, and the doc is not called fresh. A word in (plain) parentheses ... is not named."
**Location:** `scripts/health-check.sh:1002-1004`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers tracked, staged, once-tracked, side-branch, other-branch and untracked paths, and each of the two git lookups failing; does not cover nested parentheses, which "plain" excludes.
**Legibility-target:** for-orchestrator-synthesis
**Evidence:** `scripts/health-check.sh:1005-1022`, L/paths.txt
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Covers tracked, staged, once-tracked, side-branch, other-branch and untracked paths, and each of the two git lookups failing; does not cover nested parentheses, which "plain" excludes." · r2 (claim 20): "Covers every path kind of claim 7 and a parenthesised unknown path; does not establish the "could not look up" branch, which no probe reached (a bad path fails the earlier `git log`)." · r3 (claim 21): "Covers tracked, staged, deleted, deleted on a merged side branch, other-branch-only and untracked paths, `dir/`, globs and a failing `ls-files`, with the run going on each time; the header, warning, guide and research doc agree with it; does not establish nested parentheses."

## Claim 21: "one with no tag, or with any other category, fails the run before a test starts"; "Any other category would run under neither --fast nor --slow."
**Location:** `scripts/run-tests.sh:3-4`, `scripts/run-tests.sh:398`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `--fast`, `--slow` and `--all` with `fsat` and with a trailing blank; the untagged half was read, and files outside a FILE or `--resume` selection are not checked.
**Legibility-target:** for-orchestrator-synthesis
**Evidence:** `scripts/run-tests.sh:383-420`, L/cat-new.txt, L/cat-old.txt
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Covers `--fast`, `--slow` and `--all` with `fsat` and with a trailing blank; the untagged half was read, and files outside a FILE or `--resume` selection are not checked." · r2 (claim 21): "Covers --fast, --slow and --all with `fsat` and `fast `; does not establish it for files outside the selection when FILE or --resume narrows it." · r3 (claim 25): "Covers `--fast`, `--slow` and `--all` over the whole of test/; does not establish files left out by FILE or `--resume`, which are not looked at."

## Claim 22: research doc facts: run-log format, old check 11 behaviour, "the same seven lines, with the same counts", `--full-history`, FP-174/175/182, no enforcement file, "about 260 changed lines"
**Location:** `docs/working/research-2026-12-23-health-check-load-and-skips.md:8-61`, `docs/working/research-2026-12-23-health-check-load-and-skips.md:76`, `docs/working/research-2026-12-23-health-check-load-and-skips.md:113`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers identical check 11 output old against new, the side-branch case, the FP rows, the gate's file pattern and the count (266); does not establish the recorded thread figures (57 against 1435).
**Legibility-target:** for-orchestrator-synthesis
**Evidence:** L/fresh-old.txt, L/fresh-new.txt, L/paths.txt, L/real.txt, `docs/failure-patterns.md:316-324`, `hooks/live-verify-gate.sh:116`
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Covers identical check 11 output old against new, the side-branch case, the FP rows, the gate's file pattern and the count (266); does not establish the recorded thread figures (57 against 1435)." · r2 (claim 23, 24): "Covers the marked observations, the same seven lines from old and new script, no change to `scripts/lib/`, the three FP entries, and container threads far below system-wide (112 against 1794 now); does not establish the exact 57 and 1435, a past snapshot." / "Covers about 1 s of delay in one real run and the `--full-history` difference; does not establish the bound on an overloaded machine, which the doc itself excepts; covers every row and bullet, rerun here; does not establish the author's own runs." · r3 (claim 22, 23): "Covers the old behavior of both scripts, the same seven lines before and after, container against system-wide figures, the FP rows and the grep that finds them; does not establish the historical '57 against 1435' (the same gap was seen: about 108 against 2537 threads) or the kernel point marked from memory." / "Covers option 5's timing (read 1 to 2 s after each failure), option 1 as fallback, `--full-history`, and the four listed limits (wrapped line, `Makefile`, future date, `[ab]`), none present in the seven docs; does not establish that the brief is done (brief not in scope)."

## Claim 23: "**Rollback:** `git revert -m 1` of the merge commit; nothing installed or stored changes."
**Location:** `docs/working/research-2026-12-23-health-check-load-and-skips.md:76`
**Type:** Architectural
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers whether the edited files belong to the installed payload; does not dispute that the revert restores the repo or that nothing is stored.
**Legibility-target:** for-author
The edited `guides/` and `scripts/` files are in the installed payload, whose source list names both directories: `skills workflows guides patterns hooks scripts` (`devcontainer-config/install.sh:146`, part of one line — whole line read).
The merge changes no installed copy by itself, but an image built after it carries the new files, and a revert reaches that copy only with another build.
Precise version: "nothing stored changes; an image built in between keeps the new guides and scripts until the next build".
**Evidence:** `devcontainer-config/install.sh:146`, `devcontainer-config/link-claude-home.sh:50`
**Replicate verdicts:** r1=Mostly accurate · r2=— · r3=— · single-replicate detection
**Replicate annotations:** r1: "Covers whether the edited files belong to the installed payload; does not dispute that the revert restores the repo or that nothing is stored."

## Claim 24: "Each new case fails on the old scripts (525aa083) and passes on the new" (whole table)
**Location:** `docs/working/research-2026-12-23-health-check-load-and-skips.md:80-87`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all four cases on both versions, with the old output as described; does not cover the rest of either suite.
**Legibility-target:** for-orchestrator-synthesis
**Evidence:** L/load-old.txt, L/load-new.txt, L/cat-old.txt, L/cat-new.txt
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Covers all four cases on both versions, with the old output as described; does not cover the rest of either suite." · r2 (claim 24): "Covers about 1 s of delay in one real run and the `--full-history` difference; does not establish the bound on an overloaded machine, which the doc itself excepts; covers every row and bullet, rerun here; does not establish the author's own runs." · r3 (claim 24): "Covers every row of the plan and test tables and each listed result, reproduced (readings at 15:04:37 and 15:04:43); does not establish a full health check, which was not run here."

## Claim 25: "two readings, 6 s apart, before the end of the run"; "both load cases are killed at their time limit and fail"; lint exit 0; probe exit 3
**Location:** `docs/working/research-2026-12-23-health-check-load-and-skips.md:89-92`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers an independent rerun of each (readings 15:02:41 and 15:02:47, end 15:02:52 local time); does not establish hermeticity beyond what the lint checks.
**Legibility-target:** for-orchestrator-synthesis
**Evidence:** L/real.txt, L/term.txt, L/lint.txt
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Covers an independent rerun of each (readings 15:02:41 and 15:02:47, end 15:02:52 local time); does not establish hermeticity beyond what the lint checks." · r2 (claim 24): "Covers about 1 s of delay in one real run and the `--full-history` difference; does not establish the bound on an overloaded machine, which the doc itself excepts; covers every row and bullet, rerun here; does not establish the author's own runs." · r3 (claim 24): "Covers every row of the plan and test tables and each listed result, reproduced (readings at 15:04:37 and 15:04:43); does not establish a full health check, which was not run here."

## Claim 26: `health-check-lock.bats` "copies it with only three of the libraries. [observed: sourcing a fourth failed its three tests ...]"
**Location:** `docs/working/research-2026-12-23-health-check-load-and-skips.md:21`, commit 63555aa3 (message body)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers 3 of 3 passing with 63555aa3's script and 3 of 3 failing with fd37b562's, on the missing `run-log.sh`; does not establish that a full run found it (claim 3).
**Legibility-target:** for-orchestrator-synthesis
**Evidence:** `test/scripts/health-check-lock.bats:11`, L/lock-new.txt, L/lock-mid.txt
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Covers 3 of 3 passing with 63555aa3's script and 3 of 3 failing with fd37b562's, on the missing `run-log.sh`; does not establish that a full run found it (claim 3)." · r2 (claim 1, 23): "Covers the lock suite (3 of 3 fail at fd37b562's script, 3 of 3 pass at HEAD), `timeout` with TERM ignored (5 s against a limit of 2), the KILL form, both sizes, and that never-tracked paths are warned about; does not establish that only those are (a path tracked on another branch is warned about too)." / "Covers the marked observations, the same seven lines from old and new script, no change to `scripts/lib/`, the three FP entries, and container threads far below system-wide (112 against 1794 now); does not establish the exact 57 and 1435, a past snapshot." · r3 (claim 3, 22): "Covers 3 of 3 failing with fd37b562's script and 3 of 3 passing at HEAD, plus the count; does not establish that the author's own full run showed it, nor the rubric row numbers." / "Covers the old behavior of both scripts, the same seven lines before and after, container against system-wide figures, the FP rows and the grep that finds them; does not establish the historical '57 against 1435' (the same gap was seen: about 108 against 2537 threads) or the kernel point marked from memory."

## Claim 27: "check 11 still does not see the second line of a list that wraps, ... or a date in the future"; "It splits a `[ab]` glob"; "No doc here has one of these."
**Location:** `docs/working/research-2026-12-23-health-check-load-and-skips.md:114`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each named gap and the seven docs' fields; is not a complete list of what check 11 misses.
**Legibility-target:** for-orchestrator-synthesis
**Evidence:** L/paths.txt, L/fresh-new.txt
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Covers each named gap and the seven docs' fields; is not a complete list of what check 11 misses." · r2 (claim 25): "Covers each gap and the seven docs' field lines; does not establish that the list of gaps is complete." · r3 (claim 23): "Covers option 5's timing (read 1 to 2 s after each failure), option 1 as fallback, `--full-history`, and the four listed limits (wrapped line, `Makefile`, future date, `[ab]`), none present in the seven docs; does not establish that the brief is done (brief not in scope)."

## Claim 28: test comments: "sets the machine's load, for the runner too"; "is not this run's"; "lowers the load only once the failure's reading is there"; "A deleted path was tracked once"
**Location:** `test/scripts/health-check.bats:368-370`, `test/scripts/health-check.bats:384`, `test/scripts/health-check.bats:395`, `test/scripts/health-check.bats:969`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the stubs' flow in passing runs; with no reading after 200 looks (about 20 s) the runner lowers the load anyway, and the case then fails. The run-tests.bats change adds no comment.
**Legibility-target:** for-orchestrator-synthesis
**Evidence:** `test/scripts/health-check.bats:368-417`, `test/scripts/health-check.bats:945-977`, L/load-new.txt
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Covers the stubs' flow in passing runs; with no reading after 200 looks (about 20 s) the runner lowers the load anyway, and the case then fails. The run-tests.bats change adds no comment." · r2 (claim 22): "Covers all four new cases, which pass; does not establish that "a path git does not know" is the whole rule: one held only by another branch is warned about too." · r3 (claim 26): "Covers the helper and the three cases; does not establish the wait past 200 tries (about 20 s), after which the runner lowers the load anyway and the case fails."

## Escalations

None. No replicate found a factual reason to hold the merge.

## Verdict stability

- Clusters: 28. Agreed among the replicates that surfaced them: 27. Disagreed: 1.
- Claim 16: r1=Verified · r2=Mostly accurate · r3=Verified
- Agreement rate: 96%.

## Submitted Claims

Checked 2026-12-23. 5 claims: 5 verified. The probes ran on `git archive 63555aa3` copies under `/tmp/claude-1000/s/660792527168/scratchpad/2026-12-23-health-check-load-and-skips/p3sc` (cwd of every command, called $P below), with stub runners and a stub `bats`. Neither the real suites nor `scripts/health-check.sh` as a whole was run. Scripts and raw output are in $P, a scratch directory that is not kept, so the figures that matter are repeated here.

### S1: `_run_suites` passes a non-zero runner status on, so a red set sets FAIL=1; also when the temporary directory is gone, the run-log directory is missing, or `rm -rf` fails

**Submitted by:** security-reviewer
**Location:** `scripts/health-check.sh:496-511`, `scripts/health-check.sh:554-571`
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the fast and the slow set with each of the three faults, a runner killed by a signal, and a red set whose log holds a failed test; does not establish that `run-tests.sh` itself returns non-zero for every failure, nor the behaviour on a full disk.

The status is taken before anything else can change it and is returned last: `HEALTH_CHECK_SKIP_BATS=1 "$@" || rc=$?` (`scripts/health-check.sh:505`) and `return "$rc"` (`:509`). Both callers test it with `if`, which switches `set -e` off inside, so a failing `_note_load` cannot end or change the run. `fail` comes before `_say_load` and `rm -rf` in both branches (`:555-557`, `:568-571`), and the removal is guarded: `rm -rf "$nr_dir" || warn "could not remove $nr_dir"` (`:571`).

| Probe | Set | Result |
|---|---|---|
| Runner exits 7 / exits 3 | fast / slow | FAIL=1, exit 1 |
| Runner killed with KILL | fast | FAIL=1, exit 1 |
| Runner deletes the temporary directory, then fails | fast, slow | FAIL=1, exit 1, plus a "No such file or directory" line from `:491` |
| No run-log directory | fast, slow | FAIL=1, exit 1 |
| `rm -rf` fails (a read-only subdirectory) | fast, slow | FAIL=1, exit 1, "could not remove" warning |
| Red, with a failed test in the log | fast | FAIL=1, exit 1, one reading printed |

Beside the claim: when `mktemp -d` itself fails (`:552`), the script stops at once with status 1 through `set -e`. That is red too, but FAIL is not set.

**Evidence:** `scripts/health-check.sh:482-576`; `bash c125.sh "$P"`, 2026-12-23T23:35:46Z, exit 0, output `out-c125.txt`; `bash extra.sh "$P"`, 23:36:41Z, exit 0, output `out-extra.txt`
**Legibility-target:** the person deciding whether this branch can merge

### S2: Stopping the watching loop does not hang the run where TERM is ignored, and the loop ends by itself after the script is killed with KILL

**Submitted by:** security-reviewer
**Location:** `scripts/health-check.sh:503-507`
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a normal stop with TERM ignored, and the loop's end once the killed script has been reaped by its parent or by PID 1 of this container; does not cover a parent that never reaps it (the loop then goes on), a process id reused within one look, or the test runner, which goes on after the script is killed.

The loop is stopped with a signal that cannot be ignored: `kill -KILL "$watcher" 2>/dev/null || true` (`:506`). With `trap '' TERM`, a look every 20 s and the output read through a pipe, a green and a red run each ended in 0.2 s, so neither the `wait` nor the leftover `sleep` held them.

The loop's own condition is `while sleep "$LOAD_POLL" && kill -0 "$$"` (`:503`). `kill -0` still succeeds on a killed process that nobody has reaped:

| Script killed with KILL | Loop |
|---|---|
| Not yet reaped (state Z), after two more looks | Still running |
| Then reaped, look every 0.3 s / 2 s | Gone after 0.25 s / 0.15 s (at most one look) |
| Its parent already gone, so PID 1 reaps it | Gone when checked 2 s later |

In a normal run the parent is `flock` or a shell, which waits for the script (paraphrased — no quote available because the reaping is done by those programs, not by this repo's code).

**Evidence:** `scripts/health-check.sh:494-510`, `scripts/health-check.sh:1285-1309`; `bash c125.sh "$P"` (as S1); `python3 c2kill.py "$P"`, 2026-12-23T23:36:04Z, exit 0, output `out-c2kill.txt`; `out-extra.txt` (as S1)
**Legibility-target:** the person deciding whether this branch can merge

### S3: A `# @category` other than fast or slow ends scripts/run-tests.sh with status 1 before a test starts, with --fast, --slow and --all

**Submitted by:** security-reviewer
**Location:** `scripts/run-tests.sh:398-420`
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the first line starting with `# @category ` in each file the run considers; does not cover a second, mistyped tag below a good one (ignored) or, when files are named, a mistyped file that is not among them (not looked at).

The check is `if [[ "$tag" != fast && "$tag" != slow ]]; then` (`scripts/run-tests.sh:399`), before the filter on the wanted category. The failure ends the run at `matched=$(collect_tests "$category") || exit 1` (`:420`), ahead of both calls of bats (`:561`, `:572`).

A stub `bats` counted its calls. With each of `--fast`, `--slow` and `--all`, these gave exit 1 and no call: `fsat`, `Fast`, `fast` with a carriage return, `fast` with a trailing blank, and `fast slow`. An empty tag, a tab after `@category`, an indented tag and a NUL byte above the tag also gave exit 1 and no call, through the older "no tag" error. `fsat` did the same with no flag and with `--jobs 4 --fast`.

Exit 0, as the scope says: `# @category fast` followed by `# @category fsat`, and `--fast test/good.bats` with the mistyped file elsewhere under `test/`.

**Evidence:** `scripts/run-tests.sh:382-425`, `scripts/run-tests.sh:557-572`; `bash c3.sh "$P/k"`, 2026-12-23T23:36:18Z, exit 0, output `out-c3.txt`
**Legibility-target:** the person deciding whether this branch can merge

### S4: For a listed path that `git ls-files` finds, check 11 starts no `git log --full-history`

**Submitted by:** performance-reviewer
**Location:** `scripts/health-check.sh:1008-1009`
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the number of `--full-history` calls per listed path (file, `dir/`, glob, staged new file); does not say check 11 is free for such a path (one `git ls-files` each, plus one `git log --since` per doc) and measures no time.

The second lookup runs only when the first succeeded with nothing found: `|| { [[ -z "$found" ]] \` (`:1008`), continued by `&& ! found="$(git -C "$REPO_ROOT" log -1 --full-history --format=%h -- "$path" 2>/dev/null)"; }; then` (`:1009`).

A `git` wrapper logged every call of `check_doc_freshness` in a small repo:

| Listed | `--full-history` calls |
|---|---|
| `src/a.sh` | 0 |
| `src/, src/*.sh, src/new.sh` (the last only staged) | 0 |
| `src/a.sh (nope.sh)` | 0 |
| `gone.sh` (deleted) | 1 |
| `nope.sh` (never tracked) | 1 |
| `src/a.sh, gone.sh` | 1, for `gone.sh` |

**Evidence:** `scripts/health-check.sh:962-1032`; `bash c4.sh "$P"`, 2026-12-23T23:36:20Z, exit 0, output `out-c4.txt`
**Legibility-target:** the person deciding whether this branch can merge

### S5: When both test sets are green and no failed test appears in the run log, check 5 takes no load reading

**Submitted by:** performance-reviewer
**Location:** `scripts/health-check.sh:482-510`, `scripts/health-check.sh:554-570`
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers calls of `_load_reading`; does not say the watching is free (every 2 s the loop still lists the log directory and counts failed lines), and does not hold if the newest log is removed during a set and an older one with failures becomes the newest.

`_load_reading` has two callers. `_say_load` is called only in the two red branches (`:556`, `:569`). `_note_load` calls it only behind `if (( n > ${seen:-$n} ))` (`:488`), where `n` counts the failed lines of the newest log and the first look only records it.

With `_load_reading` wrapped to count its calls, and a failed test in an earlier run's log:

| Both sets green | Readings |
|---|---|
| New logs with only passed tests | 0 |
| No run-log directory | 0 |
| Temporary directory deleted during the run | 0 |
| Contrast: a failed line is added to each new log | 2 |
| Newest log removed during each set, an older one has a failed line | 2 (not printed) |

The last row was forced by the stub runner; no path in this repo that does it in a green run was looked for.

**Evidence:** `scripts/health-check.sh:461-576`; `bash c125.sh "$P"` (as S1), output `out-c125.txt`
**Legibility-target:** the person deciding whether this branch can merge
