Commit: 9a63d685

# Code Fact-Check Report

**Commit:** 9a63d685
**Replication:** k=3
**Repository:** /workspace/.worktrees/wt-2026-12-23-parallel-shellcheck
**Scope:** main...9a63d685 without docs/reviews: research doc (RD), scripts/health-check.sh (HC), test/scripts/health-check.bats (HB), commit messages
**Checked:** 2026-12-23
**Total claims checked:** 30
**Summary:** 19 verified, 8 mostly accurate, 0 stale, 3 incorrect, 0 unverifiable

Merged from the three replicate reports `docs/reviews/code-fact-check-report-r1-2026-12-23-parallel-shellcheck.md`, `-r2-` and `-r3-`, the most severe verdict winning. Claim text and evidence come from r3 unless another replicate assigned the winning verdict. The three Incorrect claims are wording in a comment and the research doc; no gate behaviour was found wrong.

RD = `docs/working/research-2026-12-23-parallel-shellcheck.md`. S = `/tmp/claude-1000/s/660792527168/scratchpad/2026-12-23-parallel-shellcheck`. L = `S/fc/r3/logs`; its commands are in r3's provenance table.

## Claim 1: the timing tables, medians and savings ("The median saving is 35.7 s"; "30 to 65 s shorter")
**Location:** RD:10-30, RD:131
**Type:** Performance
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every table cell, load and median against the raw logs; does not re-time anything or establish the gain of a whole health run.
**Legibility-target:** for-orchestrator-synthesis

All cells match. Recomputed: saving 35.7 s; check 6 medians 81.4 and 15.1 s; differences 47.9 to 67.1 s busy, about 28 s in the best quiet run. The harness uses `time.monotonic()` (S/time-gate.py:6).
**Evidence:** S/timing.txt, S/timing-gate.txt, S/timing-gate-waitn.txt
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "I did not re-time the repo, and 'while other loops worked' is not in the logs"

## Claim 2: "What exists" (two `find` calls, one caller, "a health run lints the repo twice", `check_bats` job choice)
**Location:** RD:34-36
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers callers and whole-repo lints; does not cover fixture lints of a few files.
**Legibility-target:** for-orchestrator-synthesis

The only production call is `check_shellcheck` at HC:1127. The other whole-repo lint is `setup_file() { _run_and_cache }` (HB:34). The two other whole-script runs use a stub (HB:171).
**Evidence:** `scripts/health-check.sh:473-557`, `scripts/health-check.sh:1127`, `test/scripts/health-check.bats:26-36`
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

## Claim 3: "The files, the options, the lines printed, their order and the exit status stay as they were", with the colour difference
**Location:** RD:40, RD:103-112
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers captured stdout and FAIL, old against new, plus the stated new message and colour change; does not cover stderr text or whole-script runs.
**Legibility-target:** for-orchestrator-synthesis

- My 20-file fixture with one fault: `cmp` identical, both exit 0, FAIL=1.
- The saved 403-line and 424-line outputs also compare identical.
- On a pty, old prints `^[[33m`, new does not; the words are the same.
- `set -e`: the `wait -n` loop has `|| true`, each lint has `|| rc=$?`, and a bare `wait` returns 0 (HC:533-544). No other background job exists in the script for `wait` or `jobs` to pick up.

**Evidence:** L/fixtures2.log, S/compare4.txt, `scripts/health-check.sh:528-557`
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Stderr text differs when a lint is killed" · r2: "the whole-repo comparison is from compare4.txt, taken before 9a63d685, which changed only a comment and the `rm` line"

## Claim 4: "No script here runs its own pool"; run-tests.sh needs GNU parallel and falls back to serial
**Location:** RD:46
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers scripts/ and hooks/ on main; on this branch the same `rg` now matches the new code.
**Legibility-target:** for-author

`git grep` on main returned nothing (paraphrased — no quote available because the claim is absence). The fallback prints "running serially" (`scripts/run-tests.sh:519`).
**Evidence:** `scripts/run-tests.sh:516-519`
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

## Claim 5: a `# shellcheck` comment is read as a directive; both versions fail two clean files from one directory up
**Location:** RD:51, RD:53
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the parser behaviour and the two named files; does not establish "It happened twice" or that only two files fail.
**Legibility-target:** for-author

The comment gives SC1073 and SC1072, exit 1. The two files exit 0 from the repo root and 1 from its parent.
**Evidence:** L/fixtures.log
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

## Claim 6: "The review reproduced the miss … under `bash -c` … and for killed lints"
**Location:** RD:52
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers bash 5.2.15 with simulated jobs; does not establish other bash versions.
**Legibility-target:** for-author

As claim 20. With only `shellcheck` killed, a script-file run had 0 misses in 160; with the recording subshell killed, 6 or 7 of 160 (r2).
**Evidence:** r2's scratch logs `shape.log`, `miss.log`; `scripts/health-check.sh:534-542`
**Replicate verdicts:** r1=Mostly accurate · r2=Incorrect · r3=Mostly accurate
**Replicate annotations:** r2: "Only killing the recording subshell causes misses in a script file"; precise wording "and when the background process that records the status is killed" · r1: "No result depends on it"

## Claim 7: the summaries of FP-147, FP-174 and FP-190
**Location:** RD:57-61
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three summaries and that the grep finds them; does not judge whether other entries bear on the design.
**Legibility-target:** for-author

For example, FP-147 reads `exit-status-read-through-process-substitution-is-lost`.
**Evidence:** `docs/failure-patterns.md:289`, `docs/failure-patterns.md:316`, `docs/failure-patterns.md:332`
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

## Claim 8: prior-pruning grep for `parallel`, `xargs`, `jobs`, `lint`: "only record 017 …, for `lint`"
**Location:** RD:65
**Type:** Reference
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers sections headed "Pruned candidates"; the missed match does not affect the decision.
**Legibility-target:** for-author

`jobs` also matches record 015, under `## Pruned candidates and why` (line 69): "kept as complement for high-risk autonomous jobs" (`docs/decisions/015-cc-process-isolation-docker-devcontainer.md:74`). It means agent jobs, so it is irrelevant. Fix: "record 017 for `lint` and record 015 for `jobs`, neither relevant".
**Evidence:** `docs/decisions/015-cc-process-isolation-docker-devcontainer.md:69-74`, `docs/decisions/017-polyglot-test-hermeticity.md:125`
**Replicate verdicts:** r1=Incorrect · r2=Mostly accurate · r3=Incorrect
**Replicate annotations:** r1+r2+r3: the extra match, record 015 for `jobs`, is irrelevant to the decision

## Claim 9: the option table
**Location:** RD:69-80
**Type:** Performance / Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers option 3's times and median (24.0 s), option 8's "serial inside the tool" and the stub's refusal; options 4 to 7 are reasoned, not run, and the doc marks option 4 "Expected".
**Legibility-target:** for-orchestrator-synthesis

One call with three files used 15.6 s CPU in 16.3 s wall. The stub requires `[ $# -eq 8 ]` (HB:166).
**Evidence:** S/timing-gate-window.txt, L/mem.log
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "options 4 to 7 were not built, and the doc says 'expected' for 4" · r2: untimed options "were not verdicted"

## Claim 10: constant-8 rationale, "One new message", and not an enforcement file
**Location:** RD:82-84, RD:99
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the message, the old bare `✗ path`, and the gate's boundary pattern.
**Legibility-target:** for-author

Killed: old `✗ f 13.sh`; new adds "(exit status: 137)". A bad `HEALTH_CHECK_JOBS` fails check 5. The `enforcement` pattern lists only `devcontainer-config/` files (paraphrased — no quote available because the regex is long).
**Evidence:** L/fixtures2.log, `hooks/live-verify-gate.sh:116`
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

## Claim 11: "Ten altered copies … all failed at least one of these cases"; five new cases; existing cases pass
**Location:** RD:97, RD:116-123
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers one rerun of all ten plus the unaltered copy; the no-`wait` copy depends on timing, so this does not prove a new case catches it every time.
**Legibility-target:** for-automated-gate

All ten failed a new case; the unaltered copy failed none. All 11 selected cases pass on the branch, and `hermeticity-lint --root .` exits 0.
**Evidence:** L/mutants.log, L/bats.log
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "The no-`wait` copy failed two cases in 7 of 7 runs"; a copy with one start per `wait -n` passes every case, as the doc says

## Claim 12: "Ctrl-C still stops the running lints at once, but leaves the temporary directory"
**Location:** RD:125
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers ^C on a pty with 8 real lints under `bash -c`; does not cover SIGTERM.
**Legibility-target:** for-orchestrator-synthesis

8 lints before, 0 after 0.1 s; the shell died of signal 2; one `tmp.*` directory stayed. `check_bats` likewise removes `nr_dir` only on its normal paths.
**Evidence:** L/int.log
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: does not cover SIGTERM or a signal to one PID

## Claim 13: memory: "about 3 GB, where one needed about 1 GB"; "20 GB"
**Location:** RD:133
**Type:** Performance
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the 8 hungriest of the 22 largest files, started together; if all peaks coincided the sum would be 4.8 GB.
**Legibility-target:** for-author

r1 measured 2.91, 3.67 and 3.56 GB for the 8 hungriest files of the 16 largest, and 0.96 GB for the largest single lint.
**Evidence:** r1's scratch logs `conc.log`, `mem.log`
**Replicate verdicts:** r1=Mostly accurate · r2=Verified · r3=Verified
**Replicate annotations:** r1: three runs peaked at 2.91, 3.67 and 3.56 GB; "'About 3 to 4 GB' is safer" · r2: peaks of 3.14, 3.14 and 3.32 GB, "an observed figure, not a bound"

## Claim 14: the `find` follow-up, "older than this branch"
**Location:** RD:134
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers an unreadable directory in both versions; the suggested fix is not assessed.
**Legibility-target:** for-orchestrator-synthesis

Both print `find: … Permission denied` (once per `find` call), then `✓ a.sh` and `FAIL=0`, with a faulty file unlisted.
**Evidence:** L/fixtures.log (new), L/fixtures2.log (old)
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1+r2: older than this branch; does not cover a directory that vanishes mid-listing

## Claim 15: "No doc outside this brief's paths needs an edit"
**Location:** RD:132
**Type:** Staleness
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers phrases about one-at-a-time linting and the removed timings; differently worded mentions could be missed.
**Legibility-target:** for-author

A second dated record says it: "lints every `.sh`, `.bash` and `.bats` file … one at a time". No edit needed; the brief asks for such docs to be listed.
**Evidence:** `docs/working/research-2026-12-23-health-suite-cost-and-clock.md:93`
**Replicate verdicts:** r1=Verified · r2=Mostly accurate · r3=Verified
**Replicate annotations:** r2: name `docs/working/research-2026-12-23-health-suite-cost-and-clock.md:93` too, a dated record that needs no edit

## Claim 16: starting big files first saves "about 2.6 s a lint (simulated in review)"
**Location:** RD:135
**Type:** Performance
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers only that the review record states 2.6 s; does not establish the number.
**Legibility-target:** for-author

r1's own simulation from the performance pass's measured times gives 3.1 s (17.9 to 14.8 s).
**Evidence:** r1's scratch log `sim.log`
**Replicate verdicts:** r1=Mostly accurate · r2=Verified · r3=Unverifiable
**Replicate annotations:** r1: "'About 3 s' fits both" (own simulation 3.1 s) · r2: own simulation 17.9 s to 15.3 s

## Claim 17: a `could not start or did not finish` line "means the machine killed a lint …, not that the file is bad"
**Location:** RD:137
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the causes reproduced; does not rank their likelihood.
**Legibility-target:** for-author

The same line also appears when `shellcheck` cannot start (127) and when the temporary directory vanishes (`none`). "Usually means" would be exact.
**Evidence:** L/fixtures.log, L/fixtures2.log
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** r1: "the exit status tells which (137 = killed)" · r2: also 126/127, an unknown code, or `none`

## Claim 18: "Lint 8 files at a time"
**Location:** `scripts/health-check.sh:521`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers recorder jobs, capped by `>= workers` before each start; a lint orphaned by a killed recorder is not counted, so 9 could briefly run then.
**Legibility-target:** for-orchestrator-synthesis

^C test: 8 running. The case asserting `most <= 8` passes and the 9-worker copy fails it.
**Evidence:** L/int.log, L/mutants.log, `scripts/health-check.sh:533`
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

## Claim 19: "a status it reports or misses decides nothing"
**Location:** `scripts/health-check.sh:522-523`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers verdicts, not pacing.
**Legibility-target:** for-orchestrator-synthesis

`wait -n || true` discards it (HC:533). Verdicts come only from `cat "$out/$i.status"` (HC:548), after the bare `wait` (HC:544).
**Evidence:** `scripts/health-check.sh:533-555`
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

## Claim 20: "It can miss a lint that has already ended (seen under `bash -c`, as the tests run this, and for killed lints)"
**Location:** `scripts/health-check.sh:523-525`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** As claim 6; costs time only, never a result.
**Legibility-target:** for-author

When `shellcheck` is killed, the subshell around it survives, records 137 and exits normally, so as a script file `wait -n` misses nothing. Only a killed recording subshell is missed (r2, executed).
**Evidence:** r2's scratch logs `shape.log`, `miss.log`; `scripts/health-check.sh:524`
**Replicate verdicts:** r1=Mostly accurate · r2=Incorrect · r3=Mostly accurate
**Replicate annotations:** r2: "a killed `shellcheck` versus a killed recording subshell" · r1: true when the background job itself is killed

## Claim 21: "one start per `wait -n` would lose a slot at each miss"
**Location:** `scripts/health-check.sh:526`
**Type:** Performance
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a simulated pool; the size of the loss varies by run.
**Legibility-target:** for-author

With killed recorders in a script file, one start per `wait -n` fell to 3 of 8 running at the last start; counting ended at 8.
**Evidence:** L/fixtures2.log
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

## Claim 22: "[1-4] the codes shellcheck itself exits with"
**Location:** `scripts/health-check.sh:552`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers ShellCheck 0.9.0 and its man page (0 to 4); not crashes of its runtime.
**Legibility-target:** for-author

Produced: 1 (finding), 2 (missing file), 3 (bad flag), 4 (bad shell or format).
**Evidence:** L/codes.log
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

## Claim 23: fails closed for a killed lint, unstartable shellcheck, killed recorder, no temp dir, lost temp dir
**Location:** `scripts/health-check.sh:528-554`, RD:41
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers those five; does not cover files `find` never lists (claim 14) or a missing `shellcheck`, which still only warns, as on main.
**Legibility-target:** for-automated-gate

All give FAIL=1 with a message: 137, 127, `none`, "no temporary directory…", and `none` for all 20 files when the directory is deleted mid-run.
**Evidence:** L/fixtures.log, L/fixtures2.log, L/bats.log
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: does not cover a full disk or a failed output redirect with a working status write · r2: with the directory removed mid-run, six files kept genuine status files and passed

## Claim 24: "cleanup decides nothing"
**Location:** `scripts/health-check.sh:556`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a failing `rm` under `set -e`.
**Legibility-target:** for-orchestrator-synthesis

With `rm` stubbed to fail: `⚠ could not remove …`, and the caller continues (exit 0). At 041c6424 the shell ended with exit 1.
**Evidence:** L/fixtures.log, L/fixtures2.log
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

## Claim 25: test comments ("more than it lints at once"; stub as strict as `_run_linted_by_stub`'s; "a refusal exits 99, which the gate reports"; kills the recording process)
**Location:** `test/scripts/health-check.bats:293-300`, `test/scripts/health-check.bats:479-484`, `test/scripts/health-check.bats:514`, `test/scripts/health-check.bats:548`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the stub's condition and refusal path; "how many run beside it" counts the call itself.
**Legibility-target:** for-author

Both stubs use the same three-part test (count, options, file exists). Exit 99 prints "(exit status: 99)" and FAIL=1. The dropped-option copy fails. The old stub's code is unchanged.
**Evidence:** L/fixtures.log, L/mutants.log
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

## Claim 26: commit 041c6424 (own status file, list order, medians, "about 130 code lines")
**Location:** commit 041c6424
**Type:** Behavioral / Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the message against code and logs; "The first pool" follows the ordered window in time, so it means the first `wait -n` pool.
**Legibility-target:** for-author

`git diff --numstat` gives 138 changed lines, not about 130. The message's other statements hold.
**Evidence:** `git diff --numstat main...041c6424`
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Verified
**Replicate annotations:** r1+r2: numstat gives 138 changed lines, not about 130

## Claim 27: commit 9a63d685 (corrects A1 to A6 and C6, C1 fix, "about 145 code lines against main")
**Location:** commit 9a63d685
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the C1 fix and the size; not each rubric row.
**Legibility-target:** for-author

C1 is as described. Against main it is 122 added and 17 removed, 139 in all, one more than before. A2's correction is still inaccurate (claim 8).
**Evidence:** `git diff --numstat main...HEAD`, L/fixtures2.log
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** r1+r2: numstat gives 139, not about 145

## Claim 28: "Check 6 is about 30 to 65 s shorter, more on a busy machine"
**Location:** RD:131
**Type:** Performance
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the range against the logs; the low end is an estimate from quieter runs.
**Legibility-target:** for-author

The final version's measured pairs save 66.4, 67.1 and 47.9 s; the lint alone saved 35.2 to 36.0 s. Precise: "about 35 to 67 s".
**Evidence:** S/timing-gate.txt, S/timing.txt
**Replicate verdicts:** r1=Verified · r2=Mostly accurate · r3=Verified (compound)
**Replicate annotations:** none

## Claim 29: "shellcheck passes on all .sh/.bash files"
**Location:** `scripts/health-check.sh:55`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the header's file list; older than this branch.
**Legibility-target:** for-author

The check also lints `.bats` files.
**Evidence:** `scripts/health-check.sh:55`
**Replicate verdicts:** r1=— · r2=Mostly accurate · r3=— · single-replicate detection
**Replicate annotations:** none

## Claim 30: "Nothing is installed or stored"; "third unit from the health-run cost research"
**Location:** RD:6, RD:101
**Type:** Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the diff's file list and the two earlier merges; does not test the revert.
**Legibility-target:** for-author

Matches the diff and `git log main` (15637ffd, dba29313).
**Evidence:** `git log main`
**Replicate verdicts:** r1=Verified · r2=— · r3=— · single-replicate detection
**Replicate annotations:** none

## Escalations

- RD:65, the wrong correction from pass 1 (rubric row A2) must be reopened (r1). Addressee: orchestrator.
- `scripts/health-check.sh:524` and RD:52, reword "killed lints" (r2). Addressee: orchestrator.

## Verdict stability

- Clusters seen by two or more replicates: 28. All agreed: 20. Agreement rate: 71%.
- Disagreed: claims 6, 8, 13, 15, 16, 20, 26 and 28; each lists its verdicts.
- Seen by one replicate only: claims 29 and 30.
