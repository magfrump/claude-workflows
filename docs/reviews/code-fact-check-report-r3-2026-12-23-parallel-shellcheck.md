Commit: 9a63d685

# Code Fact-Check Report

**Commit:** 9a63d685
**Repository:** /workspace/.worktrees/wt-2026-12-23-parallel-shellcheck
**Scope:** main...9a63d685 without docs/reviews: research doc (RD), scripts/health-check.sh (HC), test/scripts/health-check.bats (HB), commit messages
**Checked:** 2026-12-23
**Total claims checked:** 27
**Summary:** 21 verified, 4 mostly accurate, 0 stale, 1 incorrect, 1 unverifiable

No false behavioural claim about the gate. The one Incorrect is a doc sentence.

**Paths.** RD = `docs/working/research-2026-12-23-parallel-shellcheck.md`. S = `/tmp/claude-1000/s/660792527168/scratchpad/2026-12-23-parallel-shellcheck`. L = `S/fc/r3/logs`.

**Provenance.** Run 2026-12-23, 09:27 to 09:35 -08:00, bash 5.2.15, ShellCheck 0.9.0. Every harness exited 0 except where a claim says otherwise.

| Log | Command | cwd |
|---|---|---|
| L/miss.log, codes.log, fixtures.log | inline probes, copied into the logs only as output | S/fc/r3 |
| L/fixtures2.log | `bash fx2.sh` | S/fc/r3 |
| L/pool2.log | `bash fx3.sh` | S/fc/r3 |
| L/mutants.log | `python3 S/mutants.py S/fc/r3 W` | S/fc/r3 |
| L/int.log | `python3 int.py …` (^C on a pty), `python3 mem8.py W` | S/fc/r3 |
| L/mem.log | `python3 mem.py` | worktree |
| L/bats.log | `bats -f 'gate 6\|detects skill file' test/scripts/health-check.bats` | worktree |

W is the worktree. Ignore the "old" and "first commit" parts of fixtures.log: those copies lacked `lib/`. fixtures2.log redoes them.

---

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

---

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

---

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

---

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

---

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

---

## Claim 6: "The review reproduced the miss … under `bash -c` … and for killed lints"
**Location:** RD:52
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers bash 5.2.15 with simulated jobs; does not establish other bash versions.
**Legibility-target:** for-author

- `bash -c`: 0 of 40 already-ended jobs reported.
- Script file: 40 of 40 for normal ends.
- Script file, `shellcheck` killed but its recorder alive (the out-of-memory case): 40 of 40, **no miss**.
- Script file, recorder killed: 0 of 40.

Precise wording: "and when the background job recording the status is itself killed". The 40.0, 15.5 and 21.2 s figures match. "Keeps the pool full" is near enough: a lint ending between the count and `wait -n` leaves a slot idle briefly (mean 7.5 to 7.9 of 8).
**Evidence:** L/miss.log, L/pool2.log, S/timing-gate-waitn.txt

---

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

---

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

---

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

---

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

---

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

---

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

---

## Claim 13: memory: "about 3 GB, where one needed about 1 GB"; "20 GB"
**Location:** RD:133
**Type:** Performance
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the 8 hungriest of the 22 largest files, started together; if all peaks coincided the sum would be 4.8 GB.
**Legibility-target:** for-orchestrator-synthesis

Peak summed RSS was 3326 and 3238 MB; the largest single lint was 918 MB.
**Evidence:** L/int.log, L/mem.log

---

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

---

## Claim 15: "No doc outside this brief's paths needs an edit"
**Location:** RD:132
**Type:** Staleness
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers phrases about one-at-a-time linting and the removed timings; differently worded mentions could be missed.
**Legibility-target:** for-author

The remaining hits are dated records, the roadmap item to close, and the brief (paraphrased — no quote available because the claim covers absence).
**Evidence:** `docs/roadmap.md:58`, `docs/working/research-2026-12-22-health-run-cost.md:54`

---

## Claim 16: starting big files first saves "about 2.6 s a lint (simulated in review)"
**Location:** RD:135
**Type:** Performance
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers only that the review record states 2.6 s; does not establish the number.
**Legibility-target:** for-author

The performance review says it "would save about 2.6 s a lint". Checking it needs that simulation's input times, or a rerun over the whole repo, which my brief excludes.
**Evidence:** `docs/reviews/performance-review-2026-12-23-parallel-shellcheck.md:62`

---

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

---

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

---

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

---

## Claim 20: "It can miss a lint that has already ended (seen under `bash -c`, as the tests run this, and for killed lints)"
**Location:** `scripts/health-check.sh:523-525`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** As claim 6; costs time only, never a result.
**Legibility-target:** for-author

True under `bash -c`. In a script file "killed lints" holds only when the recording job is killed, not when `shellcheck` is. Suggested: "and when the job itself is killed".
**Evidence:** L/miss.log

---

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

---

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

---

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

---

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

---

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

---

## Claim 26: commit 041c6424 (own status file, list order, medians, "about 130 code lines")
**Location:** commit 041c6424
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the message against code and logs; "The first pool" follows the ordered window in time, so it means the first `wait -n` pool.
**Legibility-target:** for-author

Numstat gives 138 changed lines, 121 of them added.
**Evidence:** `scripts/health-check.sh:528-557`, S/timing-gate.txt

---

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

---

## Claims Requiring Attention

### Incorrect
- **Claim 8** (RD:65): `jobs` also matches record 015's pruned section; name it. No effect on the decision.

### Stale
None.

### Mostly Accurate
- **Claims 6, 20** (RD:52, `scripts/health-check.sh:524-525`): "killed lints" should say the recording job is killed.
- **Claim 17** (RD:137): "means" should be "usually means".
- **Claim 27** (commit 9a63d685): 139 lines, not about 145. Not worth a rewrite.

### Unverifiable
- **Claim 16** (RD:135): the 2.6 s simulation needs its input times.

## Goal-Alignment Note
- Success criterion (restated verbatim): A code fact-check report in your final message, structured per the code-fact-check skill, with a verdict on every checkable claim in the diff.
- Answered: all six areas of the brief, mostly by execution. I read the review records only after reaching my verdicts.
- Out of scope: code quality; the full health check and a whole-repo comparison (not run by me; one bats `setup_file` linted the repo and passed). "It happened twice while writing this change" is history I could not check.
- Escalate: nothing blocking. The brief file still says `Status: open`; its own rule is to change that in the merging change. No hallucination-log entry qualifies. My probes have stopped and the worktree is clean.
