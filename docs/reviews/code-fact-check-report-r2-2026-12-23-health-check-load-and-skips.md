Commit: 63555aa3

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-23-health-check-load-and-skips
**Scope:** branch diff `main...HEAD` (base 525aa083), without this branch's other reviews
**Checked:** 2026-12-23
**Total claims checked:** 25
**Summary:** 22 verified, 1 mostly accurate, 0 stale, 0 incorrect, 2 unverifiable

No claim matches an entry of `docs/reviews/hallucination-patterns.md`.

**Execution record.** Logs and scripts are in `/tmp/claude-1000/s/660792527168/scratchpad/2026-12-23-health-check-load-and-skips/p3r2/`, outside the repo because this report is the one file allowed there; each log holds its start time. Copies: `new/` is HEAD, `old/` has both scripts of 525aa083, `mid/` has fd37b562's health-check.sh, `term/` stops the watcher with TERM. In `new/`, `old/` and `term/` the suite's cached whole-script run was stubbed; the cases run here do not read it.

| Id | Command | Working directory | Exit | Start (2026-12-23, -08:00) |
|---|---|---|---|---|
| E1 | `bats -f 'gate 5: a red set\|gate 5: with no failed\|gate 11: dir/' test/scripts/health-check.bats`; `bats -f 'a category that is neither' test/scripts/run-tests.bats` | `new/`, `old/` | 0, 1 | 15:02:20 |
| E1 | `bats test/scripts/health-check-lock.bats` | `new/`, `mid/` | 0, 1 | 15:04:46 |
| E2 | `bash load.sh` (real runner, bats --jobs 2 and load files) | scratch | 0 | 15:04:16 |
| E3 | `bash fresh.sh <worktree>`; `bash d11.sh` | scratch | 0, 0 | 15:02:49 |
| E4 | `bash life.sh` | scratch | 0 | 15:04:33 |
| E5 | `bats -f 'gate 5: a red set\|gate 5: with no failed' test/scripts/health-check.bats` | `term/` | 1 | 15:04:46 |
| E6 | `bash last.sh` | scratch | not recorded | 15:07:29 |
| lint | `scripts/hermeticity-lint --root .`; `scripts/confine-tests.sh --probe` | worktree | 0, 3 | in `lint.log` |

---

## Claim 1: "Commit messages: 63555aa3 (health-check-lock.bats broke because a fourth library was sourced), fd37b562 (TERM is ignored, KILL holds), b18bbfb4, d4e152b5, and the sizes 266 and 264"
**Location:** `commit 63555aa3`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the lock suite (3 of 3 fail at fd37b562's script, 3 of 3 pass at HEAD), `timeout` with TERM ignored (5 s against a limit of 2), the KILL form, both sizes, and that never-tracked paths are warned about; does not establish that only those are (a path tracked on another branch is warned about too).
**Evidence:** E1 `lock-new.log`, `lock-mid.log`; E6 `last.log`
**Legibility-target:** for-orchestrator-synthesis
## Claim 2: "A1 to A4, C1 to C3 of the rubric ... A5 stays for the dev cycle; (rubric R1, A6, A7, C5); the fix-drift check's one finding"
**Location:** `commit b18bbfb4`
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** High
**Verification mode:** static
**Scope:** Covers nothing beyond the code changes in claim 1; does not establish that the rubric's ids match them.
**Evidence:** `docs/reviews/code-review-rubric-2026-12-23-health-check-load-and-skips.md` (not opened)
**Legibility-target:** for-orchestrator-synthesis

The shared brief forbids reading this branch's other reviews, so the ids could not be resolved (paraphrased — no quote available because the file was out of bounds). Needed: compare the ids with the rubric.
## Claim 3: "a count of workflow size"
**Location:** `guides/README.md:23`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the three inputs against the checklist's sections; does not establish the pre-existing promise of a rewritten version.
**Evidence:** `guides/subtraction-checklist.md:36-73`
**Legibility-target:** for-orchestrator-synthesis
## Claim 4: "In a glob, `*` also matches across `/`, as in `git log -- '<glob>'`"
**Location:** `guides/doc-freshness.md:41`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `src/*.sh` matching `src/deep/d.sh` through git; does not establish `:(glob)` pathspecs or bracket globs, which check 11 splits.
**Evidence:** E6 `last.log`
**Legibility-target:** for-orchestrator-synthesis
## Claim 5: "check 11 ... runs this for spike records, onboarding docs and the shared thoughts that carry the fields ... neither in git's index nor in the branch's history"
**Location:** `guides/doc-freshness.md:62`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the word rule, `./Makefile`, the parentheses exclusion and the index/history lookup; does not establish that a word whose only dot is its last character is taken (`Makefile.` is dropped), or that a thought with only `Relevant paths` is read (selection is on `Last verified`).
**Evidence:** E3 `d11.log`; `scripts/health-check.sh:925-928`, `scripts/health-check.sh:954-957`
**Legibility-target:** for-orchestrator-synthesis
## Claim 6: "A red set also prints how loaded the machine was when its tests failed; ... changes no verdict"
**Location:** `scripts/health-check.sh:63-65`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers red sets with a failed test in the run log, unchanged FAIL, and no retry; does not establish the time for a red set with no logged failure, where the load is read after the run and the output says so.
**Evidence:** E2 `load.log`; E1 `c-new.log`; E6 `last.log`
**Legibility-target:** for-orchestrator-synthesis
## Claim 7: "a listed path or glob found in neither git's index nor this branch's history, and a date that is no real day (soft warning ...)"
**Location:** `scripts/health-check.sh:74-76`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers deleted, staged, merged-side-branch, other-branch, untracked and never-existing paths and 2021-02-30, all with FAIL=0; does not establish anything for paths in parentheses, which are not named.
**Evidence:** E3 `d11.log`; E1 `c-new.log`
**Legibility-target:** for-orchestrator-synthesis
## Claim 8: "Where the load is read, and the seconds between two looks ... Plain variables, so a test can point them at stub files / the share of time in which some thread waited for a CPU"
**Location:** `scripts/health-check.sh:446-448`, `scripts/health-check.sh:450`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers use of all three variables by the load functions and the tests; does not establish an exact interval, since each look adds its own time; covers that the `some` line's avg10 and avg60 are what is printed; does not establish the kernel's own accounting, taken from general knowledge.
**Evidence:** E1 `c-new.log`; `test/scripts/health-check.bats:388-390`; `scripts/health-check.sh:451-459`
**Legibility-target:** for-orchestrator-synthesis
## Claim 9: "Outside a container both describe the machine"
**Location:** `scripts/health-check.sh:461-462`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers that both lines are read from system paths; does not establish what `/sys/fs/cgroup/cpu.pressure` holds on a host.
**Evidence:** `scripts/health-check.sh:448`, `scripts/health-check.sh:469`
**Legibility-target:** for-orchestrator-synthesis

The first line is read from `"$LOAD_CGROUP/cpu.pressure"` (`scripts/health-check.sh:469`). On a host with cgroup v2 mounted there that should be the root group, so the claim is plausible, but this session runs inside a container. Needed: one reading on a host.
## Claim 10: "The count can include the thread that takes it; cat's status says nothing; the state follows the last ")""
**Location:** `scripts/health-check.sh:462-466`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `cat` seeing itself in state R and names holding blanks and ")"; does not establish that the count is atomic across threads.
**Evidence:** E6 `last.log`; E1 `c-new.log`
**Legibility-target:** for-orchestrator-synthesis
## Claim 11: "_note_load: adds a reading when the newest run log holds more failed tests than at the last call, or is a new one that holds any, up to three readings. The first call only notes what is there"
**Location:** `scripts/health-check.sh:478-480`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers an older log's failure being ignored, a new log, and two rises in one log; the cap of three rests on reading; does not establish a single reading per failure if KILL lands between the reading and the state file.
**Evidence:** E2 `load.log`; E1 `c-new.log`; `scripts/health-check.sh:481-492`
**Legibility-target:** for-orchestrator-synthesis
## Claim 12: "bats writes a test's line as the test ends, also under --jobs, where its output comes much later"
**Location:** `scripts/health-check.sh:480-481`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers bats 1.8.2 with --jobs 2: failures at 15:04:21 and 15:04:27, read at :22 and :28, output at :33; does not establish it for a failed setup_file, which leaves no line.
**Evidence:** E2 `load.log`; `/usr/libexec/bats-core/bats-exec-test:186`
**Legibility-target:** for-orchestrator-synthesis
## Claim 13: "as bats picks it"
**Location:** `scripts/health-check.sh:484`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the same `ls -1r`, first name, as bats and as run_log_newest's comment describes; does not establish that bats itself reads a previous log without --filter-status.
**Evidence:** `/usr/libexec/bats-core/bats-exec-suite:227`; `scripts/lib/run-log.sh:11-18`
**Legibility-target:** for-orchestrator-synthesis
## Claim 14: "whole, or not at all"
**Location:** `scripts/health-check.sh:491`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers write to a per-process name, then rename in the same directory; does not establish removal of the temporary file after a KILL (the caller's `rm -rf` does that).
**Evidence:** `scripts/health-check.sh:491`, `scripts/health-check.sh:557-573`
**Legibility-target:** for-orchestrator-synthesis
## Claim 15: "_run_suites: runs them with _note_load looking on, and returns the runner's status"
**Location:** `scripts/health-check.sh:494-495`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers status 7 returned with TERM ignored and not; does not establish behaviour outside an errexit-suppressed caller.
**Evidence:** E4 `life.log`
**Legibility-target:** for-orchestrator-synthesis
## Claim 16: "Ends by itself if this script is killed. Its output, and bats' own fd 3, are closed, so a reader of either does not wait for the last sleep"
**Location:** `scripts/health-check.sh:501-502`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the watcher being gone 6 s after a KILL of the script; the output part rests on reading (1 and 2 go to /dev/null, 3 is closed); does not establish that the last `sleep` dies with the watcher: it can live up to 2 s more.
**Evidence:** E4 `life.log`; `scripts/health-check.sh:503`
**Legibility-target:** for-orchestrator-synthesis
## Claim 17: "TERM may be ignored, by inheritance"
**Location:** `scripts/health-check.sh:506`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the hang coming back when KILL is swapped for TERM; does not establish which real callers ignore TERM.
**Evidence:** E5 `term.log`
**Legibility-target:** for-orchestrator-synthesis
## Claim 18: "_say_load <dir>: what _run_suites noted, for the person who triages the failure"
**Location:** `scripts/health-check.sh:512`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both branches of `_say_load`; does not establish anything about the printed wording, which is right in both.
**Evidence:** `scripts/health-check.sh:513-521`; E6 `last.log`
**Legibility-target:** for-author

True only when something was noted. Otherwise the function takes a reading itself:

```bash
# scripts/health-check.sh:517-520
    else
        echo "    No failed test was seen in a run log. How loaded the machine was after the run (for triage only):"
        _load_reading
    fi
```

(excerpt starts inside `_say_load()`, 513-521 — read.) Precise version: "what _run_suites noted, or, when it noted nothing, the load now".
## Claim 19: "_freshness_field: Accepts the three spellings the docs use ... Keeps a "*" in the value: a glob / _listed_paths: ... with a "/", a "." or a "*" ... and a letter, digit or "_", less a closing "." or "-""
**Location:** `scripts/health-check.sh:900-902`, `scripts/health-check.sh:921-924`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three spellings in the seven docs and `src/*.sh`; does not establish a value that starts with `*` directly after the colon, with no blank; covers `dir/`, globs, a closing `?`, and `e.g.`; does not establish that a word whose only dot is the closing one counts (the strip comes first).
**Evidence:** E3 `d11.log`, `fresh-new.log`; E3 `d11.log`; E1 `c-new.log`
**Legibility-target:** for-orchestrator-synthesis
## Claim 20: "A path in neither the index nor this branch's history cannot make the doc stale, so it is named, and the doc is not called fresh. A word in (plain) parentheses ... is not named"
**Location:** `scripts/health-check.sh:1002-1004`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every path kind of claim 7 and a parenthesised unknown path; does not establish the "could not look up" branch, which no probe reached (a bad path fails the earlier `git log`).
**Evidence:** E3 `d11.log`
**Legibility-target:** for-orchestrator-synthesis
## Claim 21: "one with no tag, or with any other category, fails the run before a test starts; Any other category would run under neither --fast nor --slow"
**Location:** `scripts/run-tests.sh:3-4`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers --fast, --slow and --all with `fsat` and `fast `; does not establish it for files outside the selection when FILE or --resume narrows it.
**Evidence:** E1 `c-new-rt.log`, `c-old-rt.log`
**Legibility-target:** for-orchestrator-synthesis
## Claim 22: "Test comments and titles: _run_with_load, "not this run's", "only once the failure's reading is there", "was tracked once", the four new case names"
**Location:** `test/scripts/health-check.bats:368-969`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all four new cases, which pass; does not establish that "a path git does not know" is the whole rule: one held only by another branch is warned about too.
**Evidence:** E1 `c-new.log`, `c-new-rt.log`; E3 `d11.log`
**Legibility-target:** for-orchestrator-synthesis
## Claim 23: "What exists, Invariants, Prior art and Gotchas"
**Location:** `docs/working/research-2026-12-23-health-check-load-and-skips.md:8-39`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the marked observations, the same seven lines from old and new script, no change to `scripts/lib/`, the three FP entries, and container threads far below system-wide (112 against 1794 now); does not establish the exact 57 and 1435, a past snapshot.
**Evidence:** E3 `fresh-new.log`, `fresh-old.log`; E6 `last.log`; `docs/failure-patterns.md:316-324`
**Legibility-target:** for-orchestrator-synthesis
## Claim 24: "Choice and How it works: every 2 s, first three looks, one more look, at most about 2 s late; `--full-history` because the default leaves out a file added and deleted on a merged side branch / Plan guards and Tests: each new case fails on 525aa083 and passes on the new; the table's old-code column; two readings 6 s apart; TERM instead of KILL fails both load cases; lint exit 0; probe exit 3"
**Location:** `docs/working/research-2026-12-23-health-check-load-and-skips.md:40-61`, `docs/working/research-2026-12-23-health-check-load-and-skips.md:63-93`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers about 1 s of delay in one real run and the `--full-history` difference; does not establish the bound on an overloaded machine, which the doc itself excepts; covers every row and bullet, rerun here; does not establish the author's own runs.
**Evidence:** E2 `load.log`; E3 `d11.log`; E1, E2, E5; `lint.log`
**Legibility-target:** for-orchestrator-synthesis
## Claim 25: "about 260 changed lines outside docs/; check 11 still does not see a wrapped second line, `Makefile`, a future date; it splits `src/[ab].sh`; No doc here has one of these"
**Location:** `docs/working/research-2026-12-23-health-check-load-and-skips.md:111-114`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each gap and the seven docs' field lines; does not establish that the list of gaps is complete.
**Evidence:** E3 `d11.log`; E6 `last.log`
**Legibility-target:** for-orchestrator-synthesis
## Claims Requiring Attention

### Incorrect
None.

### Stale
None.

### Mostly Accurate
- **Claim 18** (`scripts/health-check.sh:512`): say that it reads the load itself when nothing was noted.

### Unverifiable
- **Claim 2** (`commit b18bbfb4`): compare the ids with the rubric.
- **Claim 9** (`scripts/health-check.sh:461-462`): take one reading on a host, outside a container.

## Goal-Alignment Note

- **Success criterion restated:** a report saved to the output path, structured per the code-fact-check skill, on the full branch diff.
- **Answered:** all ten points of the brief. Every text on where check 11 looks agrees with the code: git's index, then this branch's history.
- **Out of scope:** code quality, which docs check 11 reads, `scripts/lib/`, time limits, and this branch's other reviews.
- **Escalate:** nothing blocks. Claim 9 needs a host to settle.
