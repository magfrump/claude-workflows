Commit: 63555aa3
# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-23-health-check-load-and-skips
**Scope:** branch diff `main...HEAD` (base 525aa083), its commit messages and the research doc
**Checked:** 2026-12-23
**Total claims checked:** 28
**Summary:** 24 verified, 2 mostly accurate, 0 stale, 0 incorrect, 2 unverifiable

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
## Claim 2: "Size: 264 code lines" / "Size: 266 code lines"; plain `timeout` "sent TERM, which the case itself ignores"
**Location:** commits b18bbfb4, 63555aa3, fd37b562 (message bodies)
**Type:** Configuration / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the two diff counts (264, 266) and the ignored signal; does not establish that the old test file as a whole hung.
**Legibility-target:** for-orchestrator-synthesis
**Evidence:** `workflows/pr-prep.md:86-92`, `test/scripts/health-check.bats:388-391`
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
## Claim 4: "`*` also matches across `/`"; "warns about a path outside parentheses that is neither in git's index nor in the branch's history"
**Location:** `guides/doc-freshness.md:41`, `guides/doc-freshness.md:62`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers globs, `./Makefile` against `Makefile`, a wrapped line, parentheses, and staged, untracked and other-branch paths; does not cover nested parentheses (the rest is still named) or a word whose only `.` closes it (dropped).
**Legibility-target:** for-orchestrator-synthesis
**Evidence:** `scripts/health-check.sh:921-928`, `scripts/health-check.sh:1002-1022`, L/paths.txt
## Claim 5: "hypothesis logs, a count of workflow size, and usage reports"
**Location:** `guides/README.md:23`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the checklist's three evidence sources; does not establish that each still produces output.
**Legibility-target:** for-orchestrator-synthesis
**Evidence:** `guides/subtraction-checklist.md:18-75`
## Claim 6: "A red set also prints how loaded the machine was when its tests failed; ... changes no verdict"
**Location:** `scripts/health-check.sh:62-64`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers FAIL=1 after red and FAIL=0 after green sets, with and without load files; does not say that only the first three readings are kept, or that with no failed test in the log the reading is from after the run (the output says so).
**Legibility-target:** for-orchestrator-synthesis
**Evidence:** `scripts/health-check.sh:512-576`, L/real.txt, L/load-new.txt
## Claim 7: "Plain variables, so a test can point them at stub files after sourcing this"
**Location:** `scripts/health-check.sh:446-448`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three variables set after sourcing; does not make them settable from the environment (sourcing overwrites them).
**Legibility-target:** for-orchestrator-synthesis
**Evidence:** `test/scripts/health-check.bats:388-391`, L/load-new.txt
## Claim 8: "the share of time in which some thread waited for a CPU"
**Location:** `scripts/health-check.sh:450`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the parsed `some` averages and the not-read text; does not establish whose threads count, which depends on the file.
**Legibility-target:** for-orchestrator-synthesis
**Evidence:** `scripts/health-check.sh:450-459`, L/watch.txt, L/load-new.txt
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
## Claim 10: "The count can include the thread that takes it"; "cat's status says nothing"; "The state follows the last ")""
**Location:** `scripts/health-check.sh:462-466`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers names holding blanks and `)` through the stub files, and a live reading; does not make the count an instant snapshot.
**Legibility-target:** for-orchestrator-synthesis
**Evidence:** `scripts/health-check.sh:463-476`, `test/scripts/health-check.bats:374-375`, L/watch.txt
## Claim 11: "adds a reading ... more failed tests than at the last call, or is a new one that holds any, up to three readings. The first call only notes what is there."
**Location:** `scripts/health-check.sh:478-480`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the first call, a new log, an unchanged log and the cap of three over five increases; does not cover a new log whose name sorts below the previous one.
**Legibility-target:** for-orchestrator-synthesis
**Evidence:** `scripts/health-check.sh:482-492`, L/watch.txt
## Claim 12: "bats writes a test's line as the test ends, also under --jobs, where its output comes much later"
**Location:** `scripts/health-check.sh:480-481`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a real `--jobs` run (first log line seen 15:02:39, its output 15:02:52 local time); does not cover a retried test or a failed setup_file, which write no line then.
**Legibility-target:** for-orchestrator-synthesis
**Evidence:** `/usr/libexec/bats-core/bats-exec-test:185-186`, L/real.txt
## Claim 13: "as bats picks it"
**Location:** `scripts/health-check.sh:484`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the same first-name-of-`ls -1r` rule in bats and in run_log_newest's comment; does not say that bats uses it to find the previous log rather than the current one.
**Legibility-target:** for-orchestrator-synthesis
**Evidence:** `/usr/libexec/bats-core/bats-exec-suite:227-228`, `scripts/lib/run-log.sh:11-18`
## Claim 14: "whole, or not at all"
**Location:** `scripts/health-check.sh:491`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the `seen` file, written under a per-process name in the same directory and renamed; does not cover the `load` file, where a KILL between the two writes could repeat a reading.
**Legibility-target:** for-orchestrator-synthesis
**Evidence:** `scripts/health-check.sh:482-510`
## Claim 15: "returns the runner's status"; "Ends by itself if this script is killed"; "a reader of either does not wait for the last sleep"
**Location:** `scripts/health-check.sh:494-502`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers statuses 0, 1, 7 and 143, a SIGKILLed script, and a pipe that closed after 1 s with an 8 s poll; one orphaned `sleep` can outlive the run by up to LOAD_POLL seconds, holding neither output.
**Legibility-target:** for-orchestrator-synthesis
**Evidence:** `scripts/health-check.sh:496-510`, L/watch.txt
## Claim 16: "TERM may be ignored, by inheritance"; "a failure since the last look"; _say_load's comment and messages
**Location:** `scripts/health-check.sh:506-520`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a prompt return with TERM ignored, and the hang when KILL is replaced by TERM; does not cover a watcher in uninterruptible sleep.
**Legibility-target:** for-orchestrator-synthesis
**Evidence:** `scripts/health-check.sh:496-522`, L/watch.txt, L/term.txt
## Claim 17: "a listed path or glob found in neither git's index nor this branch's history, and a date that is no real day (soft warning; only a directory it cannot read fails)"
**Location:** `scripts/health-check.sh:70-72`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers unknown paths, bad dates and failed git lookups, all with FAIL=0; the unreadable-directory half was read, not run, and the header does not mention that paths in parentheses are not named.
**Legibility-target:** for-orchestrator-synthesis
**Evidence:** `scripts/health-check.sh:930-1042`, L/paths.txt, L/load-new.txt
## Claim 18: "Accepts the three spellings the docs use ... Keeps a "*" in the value: a glob."
**Location:** `scripts/health-check.sh:900-902`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three spellings and `**/a.sh` after a blank; does not cover a glob with no blank after the colon, whose leading stars are stripped.
**Legibility-target:** for-orchestrator-synthesis
**Evidence:** `scripts/health-check.sh:903-919`, L/paths.txt
## Claim 19: "those with a "/", a "." or a "*" ... less a closing "." or "-""; "A real day, written YYYY-MM-DD"
**Location:** `scripts/health-check.sh:921-924`, `scripts/health-check.sh:985`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `dir/`, globs, a closing `?` or `.`, and 2021-02-30; does not cover other characters (`src/[ab].sh` is split) or a future date (reads as fresh).
**Legibility-target:** for-orchestrator-synthesis
**Evidence:** `scripts/health-check.sh:925-928`, `scripts/health-check.sh:985-990`, L/paths.txt, L/load-new.txt
## Claim 20: "A path in neither the index nor this branch's history cannot make the doc stale, so it is named, and the doc is not called fresh. A word in (plain) parentheses ... is not named."
**Location:** `scripts/health-check.sh:1002-1004`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers tracked, staged, once-tracked, side-branch, other-branch and untracked paths, and each of the two git lookups failing; does not cover nested parentheses, which "plain" excludes.
**Legibility-target:** for-orchestrator-synthesis
**Evidence:** `scripts/health-check.sh:1005-1022`, L/paths.txt
## Claim 21: "one with no tag, or with any other category, fails the run before a test starts"; "Any other category would run under neither --fast nor --slow."
**Location:** `scripts/run-tests.sh:3-4`, `scripts/run-tests.sh:398`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `--fast`, `--slow` and `--all` with `fsat` and with a trailing blank; the untagged half was read, and files outside a FILE or `--resume` selection are not checked.
**Legibility-target:** for-orchestrator-synthesis
**Evidence:** `scripts/run-tests.sh:383-420`, L/cat-new.txt, L/cat-old.txt
## Claim 22: research doc facts: run-log format, old check 11 behaviour, "the same seven lines, with the same counts", `--full-history`, FP-174/175/182, no enforcement file, "about 260 changed lines"
**Location:** `docs/working/research-2026-12-23-health-check-load-and-skips.md:8-61`, `docs/working/research-2026-12-23-health-check-load-and-skips.md:76`, `docs/working/research-2026-12-23-health-check-load-and-skips.md:113`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers identical check 11 output old against new, the side-branch case, the FP rows, the gate's file pattern and the count (266); does not establish the recorded thread figures (57 against 1435).
**Legibility-target:** for-orchestrator-synthesis
**Evidence:** L/fresh-old.txt, L/fresh-new.txt, L/paths.txt, L/real.txt, `docs/failure-patterns.md:316-324`, `hooks/live-verify-gate.sh:116`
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
## Claim 24: "Each new case fails on the old scripts (525aa083) and passes on the new" (whole table)
**Location:** `docs/working/research-2026-12-23-health-check-load-and-skips.md:80-87`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all four cases on both versions, with the old output as described; does not cover the rest of either suite.
**Legibility-target:** for-orchestrator-synthesis
**Evidence:** L/load-old.txt, L/load-new.txt, L/cat-old.txt, L/cat-new.txt
## Claim 25: "two readings, 6 s apart, before the end of the run"; "both load cases are killed at their time limit and fail"; lint exit 0; probe exit 3
**Location:** `docs/working/research-2026-12-23-health-check-load-and-skips.md:89-92`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers an independent rerun of each (readings 15:02:41 and 15:02:47, end 15:02:52 local time); does not establish hermeticity beyond what the lint checks.
**Legibility-target:** for-orchestrator-synthesis
**Evidence:** L/real.txt, L/term.txt, L/lint.txt
## Claim 26: `health-check-lock.bats` "copies it with only three of the libraries. [observed: sourcing a fourth failed its three tests ...]"
**Location:** `docs/working/research-2026-12-23-health-check-load-and-skips.md:21`, commit 63555aa3 (message body)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers 3 of 3 passing with 63555aa3's script and 3 of 3 failing with fd37b562's, on the missing `run-log.sh`; does not establish that a full run found it (claim 3).
**Legibility-target:** for-orchestrator-synthesis
**Evidence:** `test/scripts/health-check-lock.bats:11`, L/lock-new.txt, L/lock-mid.txt
## Claim 27: "check 11 still does not see the second line of a list that wraps, ... or a date in the future"; "It splits a `[ab]` glob"; "No doc here has one of these."
**Location:** `docs/working/research-2026-12-23-health-check-load-and-skips.md:114`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each named gap and the seven docs' fields; is not a complete list of what check 11 misses.
**Legibility-target:** for-orchestrator-synthesis
**Evidence:** L/paths.txt, L/fresh-new.txt
## Claim 28: test comments: "sets the machine's load, for the runner too"; "is not this run's"; "lowers the load only once the failure's reading is there"; "A deleted path was tracked once"
**Location:** `test/scripts/health-check.bats:368-370`, `test/scripts/health-check.bats:384`, `test/scripts/health-check.bats:395`, `test/scripts/health-check.bats:969`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the stubs' flow in passing runs; with no reading after 200 looks (about 20 s) the runner lowers the load anyway, and the case then fails. The run-tests.bats change adds no comment.
**Legibility-target:** for-orchestrator-synthesis
**Evidence:** `test/scripts/health-check.bats:368-417`, `test/scripts/health-check.bats:945-977`, L/load-new.txt
## Claims Requiring Attention
### Mostly Accurate
- **Claim 1** (commit d4e152b5): "never tracked" should read "in neither the index nor this branch's history"; the files are already right.
- **Claim 23** (`docs/working/research-2026-12-23-health-check-load-and-skips.md:76`): the edited guides and scripts are in the installed payload, so after an image build a revert needs another build.
### Unverifiable
- **Claim 3** (commits 63555aa3, b18bbfb4): compare the rubric ids with the rubric, and read the full run's log.
- **Claim 9** (`scripts/health-check.sh:461`): compare the two pressure files on a host outside a container.
## Goal-Alignment Note
- **Success criterion:** a report saved to the output path, structured per the code-fact-check skill.
- **Answered:** all ten points of the brief, by running the code where this sandbox allows it.
- **Out of scope:** the full suite and full health check, the branch's other reviews, code quality.
- **Escalate:** nothing on factual grounds blocks the merge. The execution logs exist only in session scratch.
