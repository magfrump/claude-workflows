Commit: 63555aa3

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-23-health-check-load-and-skips
**Scope:** `git diff main...HEAD` (base 525aa083), without docs/reviews/, and the four commit messages
**Checked:** 2026-12-23
**Total claims checked:** 26
**Summary:** 24 verified, 1 mostly accurate, 0 stale, 0 incorrect, 1 unverifiable

No claim matches a pattern in `docs/reviews/hallucination-patterns.md`.

**Execution logs.** All in `/tmp/claude-1000/s/660792527168/scratchpad/2026-12-23-health-check-load-and-skips/p3r3/`, which is also the working directory of each run. `new`, `term`, `lib` and `old` are copies of the tree at HEAD; `term` has TERM for KILL, `lib` fd37b562's health-check.sh, `old` both scripts of 525aa083. In new, old and term, `setup_file`'s whole health-check run was replaced by a stub. Times are UTC, 2026-12-23.

| Log | Command | Exit | Time |
|---|---|---|---|
| A-old.txt, A-new.txt | `check_doc_freshness` of the old and new script, on the worktree | 0, 0 | 23:04:28, 23:04:30 |
| B-jobs.txt, B-sf.txt | `bash realbats.sh <dir> jobs`, then `sf`: `check_bats` with the real runner and bats | 0 (FAIL=1 each) | 23:04:49, 23:04:50 |
| E.txt | `timeout 100 bash gitsem.sh <dir>` | 0 | 23:06:52 |
| F.txt | `timeout 60 bash life.sh <dir>` | 0 | 23:06:40 |
| G.txt | `timeout 60 bash note.sh <dir>` | 0 | 23:07:22 |
| H-ttA.txt, H-ttB.txt | `timeout -s KILL 25 bats -f 'gate 5: a red set prints'`, b18bbfb4's and HEAD's test, watcher stopped by TERM | 137 (hung), 1 | 23:07:26 |
| new-hc.log, old-hc.log | `timeout 110 bats -f` with the three new gate cases of health-check.bats | 0, 1 (3 of 3 fail) | 23:02:15 |
| new-rt.log, old-rt.log | `timeout 110 bats -f 'neither fast nor slow'` on run-tests.bats | 0, 1 | 23:02:15 |
| term.log | `timeout 150 bats -f` with the two load cases | 1 (2 of 2 fail) | 23:04:30 |
| lock-new.log, lock-lib.log | `timeout 150 bats <copy>/test/scripts/health-check-lock.bats` | 0, 1 (3 of 3 fail) | 23:04:30 |

---

## Claim 1: "a path git never tracked"
**Location:** `commit d4e152b5 (message)`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers what check 11 names as unknown; does not establish anything about the texts at HEAD, which all say index and branch history (Claim 21).
**Legibility-target:** for-author

The check looks in the index and in the history of the checked-out branch only:

```bash
# scripts/health-check.sh:1008-1009
if ! found="$(git -C "$REPO_ROOT" ls-files -- "$path" 2>/dev/null)" || { [[ -z "$found" ]] \
        && ! found="$(git -C "$REPO_ROOT" log -1 --full-history --format=%h -- "$path" 2>/dev/null)"; }; then
```
(excerpt ends :1009; enclosing `check_doc_freshness()` continues to its end, read.) Log E: a file committed only on another branch is still warned about (`other.md: lists only-other.txt, which matches nothing in git's index or this branch's history`). Precise version: "a path in neither git's index nor this branch's history". Later commits corrected the texts; only this commit message keeps the wording, so there is nothing to edit in the tree.

**Evidence:** `scripts/health-check.sh:1005-1014`, log E
## Claim 2: closes a glob's '?', walks history only for a path the index lacks, KILL, state file replaced whole; Size 264; TERM hang in the test's `timeout`
**Location:** `commits b18bbfb4, fd37b562 (messages)`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the code of both commits, the size count and the `timeout` TERM/KILL difference (limit shortened to 5 s for the probe); does not establish the rubric row numbers they cite (reviews not read, by brief).
**Legibility-target:** for-orchestrator-synthesis
**Evidence:** log H-ttA, log H-ttB, `workflows/pr-prep.md:91`
## Claim 3: "sourcing run-log.sh broke the three tests of health-check-lock.bats, which copy the script with three libraries only; Size 266"
**Location:** `commit 63555aa3 (message)`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers 3 of 3 failing with fd37b562's script and 3 of 3 passing at HEAD, plus the count; does not establish that the author's own full run showed it, nor the rubric row numbers.
**Legibility-target:** for-orchestrator-synthesis
**Evidence:** log lock-new, log lock-lib, `test/scripts/health-check-lock.bats:11`
## Claim 4: matching review: hypothesis logs, a count of workflow size, and usage reports
**Location:** `guides/README.md:23`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the three evidence sources the checklist lists; does not establish the unchanged sentence on the deep audit's future rewrite.
**Legibility-target:** for-orchestrator-synthesis
**Evidence:** `guides/subtraction-checklist.md:20-75`
## Claim 5: "In a glob, `*` also matches across `/`, as in `git log -- '<glob>'`"
**Location:** `guides/doc-freshness.md:41`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `*` in git's default pathspec (`x/*.sh` found `x/y/z.sh`); does not establish `[ab]` globs in check 11, which it splits (Claim 23).
**Legibility-target:** for-orchestrator-synthesis
**Evidence:** log E (`cross.md`)
## Claim 6: "check 11 runs this for spike records, onboarding docs and the shared thoughts that carry the fields ... warns about a path outside parentheses that is neither in git's index nor in the branch's history"
**Location:** `guides/doc-freshness.md:62`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the doc set, the one-line reading, the word rule, `./Makefile` and the lookup; does not establish that every word inside nested parentheses is spared (`(a (b) c.d)` still names `c.d`), nor a word whose only `.` closes it, which is dropped.
**Legibility-target:** for-orchestrator-synthesis
**Evidence:** `scripts/health-check.sh:900-1040`, log E
## Claim 7: "A red set also prints how loaded the machine was when its tests failed; that is for the reader's triage and changes no verdict"
**Location:** `scripts/health-check.sh:62-63`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a red set with failed tests in the run log, and `fail` being called before and apart from the load lines; does not establish a reading at the failure for a fourth and later look, or for a set red with no failed test logged, where it is taken after the run and the output says so.
**Legibility-target:** for-orchestrator-synthesis
**Evidence:** logs new-hc, B-jobs, B-sf
## Claim 8: "flag ... a listed path or glob found in neither git's index nor this branch's history, and a date that is no real day (soft warning; only a directory it cannot read fails)"
**Location:** `scripts/health-check.sh:70-72`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the two new warnings with FAIL=0, also with a corrupt index; does not mention, or establish, the exemption for words in parentheses.
**Legibility-target:** for-orchestrator-synthesis
**Evidence:** logs new-hc, E; `scripts/health-check.sh:940-942`
## Claim 9: "Where the load is read, and the seconds between two looks at the run log. Plain variables, so a test can point them at stub files after sourcing this"
**Location:** `scripts/health-check.sh:446-448`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three variables and their use by the tests; does not establish an exact interval: the time of the look itself is added to the sleep.
**Legibility-target:** for-orchestrator-synthesis
**Evidence:** `scripts/health-check.sh:502`, `test/scripts/health-check.bats:389-390`, log new-hc
## Claim 10: "the share of time in which some thread waited for a CPU"
**Location:** `scripts/health-check.sh:450`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers that the `some` line's avg10 and avg60 are the numbers printed; the meaning of `some` is the kernel's and was taken from general knowledge, not from its documentation.
**Legibility-target:** for-orchestrator-synthesis
**Evidence:** `scripts/health-check.sh:451-459`
## Claim 11: "the load now, in two lines. [...] The count can include the thread that takes it. [...] The state follows the last ")""
**Location:** `scripts/health-check.sh:461-467`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers two lines, the last-`)` parsing (stub names `a) S b` and `R x`) and the race with ending threads; does not establish the 'Outside a container' sentence (Claim 12).
**Legibility-target:** for-orchestrator-synthesis
**Evidence:** logs new-hc, B-jobs
## Claim 12: "Outside a container both describe the machine."
**Location:** `scripts/health-check.sh:461-462`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Low
**Verification mode:** static
**Scope:** Covers nothing beyond the paths read; does not establish what the root cgroup's `cpu.pressure` holds on a host, or that it exists there.
**Legibility-target:** for-orchestrator-synthesis

The first line is read from `$LOAD_CGROUP/cpu.pressure` with `LOAD_CGROUP=/sys/fs/cgroup` (`scripts/health-check.sh:448`, `scripts/health-check.sh:469`), the second from `$LOAD_PROC/pressure/cpu` (`scripts/health-check.sh:474`). On a host the first is the root cgroup's file. This session runs in a container, so the claim could not be observed. Blocker: a host. To verify: on the host, compare `/sys/fs/cgroup/cpu.pressure` with `/proc/pressure/cpu`. If the file is missing there, the output says "CPU pressure not read", so nothing false is printed.

**Evidence:** `scripts/health-check.sh:448`, `scripts/health-check.sh:469-475`
## Claim 13: "adds a reading ... when the newest run log holds more failed tests than at the last call, or is a new one that holds any, up to three readings. The first call only notes what is there."
**Location:** `scripts/health-check.sh:478-481`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all these branches, called directly; does not establish one reading per failure: failures between two looks share one, and a look killed after its reading but before its state file could be repeated by the last look.
**Legibility-target:** for-orchestrator-synthesis
**Evidence:** log G
## Claim 14: "bats writes a test's line as the test ends, also under --jobs, where its output comes much later"
**Location:** `scripts/health-check.sh:479-481`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers bats 1.8.2 with `--jobs` through the real runner (first failure logged at 15:04:35.9, its output at 15:04:49.8); does not establish a failed `setup_file`, which logs no line.
**Legibility-target:** for-orchestrator-synthesis
**Evidence:** logs B-jobs, B-sf; `/usr/libexec/bats-core/bats-exec-test:186`
## Claim 15: "as bats picks it"
**Location:** `scripts/health-check.sh:484`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the same first name of `ls -1r` as bats and `run_log_newest`; does not establish that this is the log bats writes, which it names by the clock (a clock set back would differ), nor equal order under different locales.
**Legibility-target:** for-orchestrator-synthesis
**Evidence:** log G; `/usr/libexec/bats-core/bats-exec-suite:227`, `scripts/lib/run-log.sh:11-18`
## Claim 16: "whole, or not at all"
**Location:** `scripts/health-check.sh:491`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers readers of `seen`: a rename in one directory, from a name that `$BASHPID` makes different for the watcher and the script; does not establish that a killed look leaves no `seen.<pid>` file (check 5 removes the directory).
**Legibility-target:** for-orchestrator-synthesis
**Evidence:** `scripts/health-check.sh:491`, `scripts/health-check.sh:497-509`
## Claim 17: "runs them with _note_load looking on, and returns the runner's status. Ends by itself if this script is killed. Its output, and bats' own fd 3, are closed, so a reader of either does not wait for the last sleep. TERM may be ignored, by inheritance"
**Location:** `scripts/health-check.sh:494-506`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers status 3 returned, a piped reader done in 77 ms with a 2 s poll, the watcher gone within 3.5 s of a SIGKILL of the script, and the hang with TERM in place of KILL; does not establish that the last `sleep` ends with the watcher (it can live up to 2 s more), nor that the runner ends when the script is killed (it does not).
**Legibility-target:** for-orchestrator-synthesis
**Evidence:** logs F, term
## Claim 18: "what _run_suites noted, for the person who triages the failure"
**Location:** `scripts/health-check.sh:512`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both branches, noted readings and the reading after the run; does not establish why no failed test was logged.
**Legibility-target:** for-orchestrator-synthesis
**Evidence:** logs new-hc, B-sf
## Claim 19: "Accepts the three spellings the docs use [...] Keeps a "*" in the value: a glob."
**Location:** `scripts/health-check.sh:900-902`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three spellings and `**/a.s?`; does not establish a glob that follows the colon with no blank (`paths:*.md`), whose first `*` is taken as bold.
**Legibility-target:** for-orchestrator-synthesis
**Evidence:** `scripts/health-check.sh:903-919`, logs new-hc, E
## Claim 20: "the path-like words of the field on stdin [...] with a "/", a "." or a "*" [...] and a letter, digit or "_", less a closing "." or "-""
**Location:** `scripts/health-check.sh:921-924`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the rule as written; does not establish that a word whose only `.` closes it is kept (the `.` goes first, then the word is dropped).
**Legibility-target:** for-orchestrator-synthesis
**Evidence:** `scripts/health-check.sh:925-928`, logs new-hc, E
## Claim 21: "A path in neither the index nor this branch's history cannot make the doc stale, so it is named, and the doc is not called fresh. A word in (plain) parentheses is likely commentary ("e.g."), so it is not named."
**Location:** `scripts/health-check.sh:1002-1004`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers tracked, staged, deleted, deleted on a merged side branch, other-branch-only and untracked paths, `dir/`, globs and a failing `ls-files`, with the run going on each time; the header, warning, guide and research doc agree with it; does not establish nested parentheses.
**Legibility-target:** for-orchestrator-synthesis
**Evidence:** `scripts/health-check.sh:1005-1022`, logs new-hc, E
## Claim 22: What exists, Invariants, Gotchas and Prior failures
**Location:** `docs/working/research-2026-12-23-health-check-load-and-skips.md:8-38`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the old behavior of both scripts, the same seven lines before and after, container against system-wide figures, the FP rows and the grep that finds them; does not establish the historical '57 against 1435' (the same gap was seen: about 108 against 2537 threads) or the kernel point marked from memory.
**Legibility-target:** for-orchestrator-synthesis
**Evidence:** logs A-old, A-new, old-hc, old-rt; `docs/failure-patterns.md:316-324`
## Claim 23: Choice: when to read the load; How it works; Ever tracked; For the dev cycle
**Location:** `docs/working/research-2026-12-23-health-check-load-and-skips.md:40-63 and :111-114`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers option 5's timing (read 1 to 2 s after each failure), option 1 as fallback, `--full-history`, and the four listed limits (wrapped line, `Makefile`, future date, `[ab]`), none present in the seven docs; does not establish that the brief is done (brief not in scope).
**Legibility-target:** for-orchestrator-synthesis
**Evidence:** logs B-jobs, B-sf, E
## Claim 24: Each new case fails on the old scripts (525aa083) and passes on the new; two readings, 6 s apart; TERM instead of KILL fails both load cases; hermeticity-lint exit 0; confine-tests --probe exit 3
**Location:** `docs/working/research-2026-12-23-health-check-load-and-skips.md:65-93`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every row of the plan and test tables and each listed result, reproduced (readings at 15:04:37 and 15:04:43); does not establish a full health check, which was not run here.
**Legibility-target:** for-orchestrator-synthesis
**Evidence:** logs new-hc, old-hc, new-rt, old-rt, B-jobs, term; lint and probe run in the worktree at about 23:03Z, exits 0 and 3
## Claim 25: "one with no tag, or with any other category, fails the run before a test starts; Any other category would run under neither --fast nor --slow"
**Location:** `scripts/run-tests.sh:3-4 and :398`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `--fast`, `--slow` and `--all` over the whole of test/; does not establish files left out by FILE or `--resume`, which are not looked at.
**Legibility-target:** for-orchestrator-synthesis
**Evidence:** `scripts/run-tests.sh:383-418`, logs new-rt, old-rt
## Claim 26: "check_bats in a throwaway repo, with stub load files [...] A failed test in the log of an earlier run is not this run's. [...] The runner lowers the load only once the failure's reading is there. [...] A deleted path was tracked once"
**Location:** `test/scripts/health-check.bats:368-395 and :969`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the helper and the three cases; does not establish the wait past 200 tries (about 20 s), after which the runner lowers the load anyway and the case fails.
**Legibility-target:** for-orchestrator-synthesis
**Evidence:** `test/scripts/health-check.bats:368-410`, `:945-976`, log new-hc

## Claims Requiring Attention

### Incorrect
None.

### Stale
None.

### Mostly Accurate
- **Claim 1** (commit d4e152b5): "a path git never tracked" should read "in neither git's index nor this branch's history"; the texts at HEAD already do. No edit needed.

### Unverifiable
- **Claim 12** (`scripts/health-check.sh:461`): needs a look at `/sys/fs/cgroup/cpu.pressure` on a host.

## Goal-Alignment Note

- **Success criterion restated:** a report at the given output path, structured per the code-fact-check skill, that fact-checks the full branch diff before it merges.
- **Answered:** all ten items of the brief. No claim in the tree is Incorrect or Stale.
- **Out of scope:** code quality; this branch's other reviews and the rubric rows the commits cite (not read, by instruction); the build brief; a full health check.
- **Escalate:** nothing blocks. Claim 12 can only be settled on the host.
