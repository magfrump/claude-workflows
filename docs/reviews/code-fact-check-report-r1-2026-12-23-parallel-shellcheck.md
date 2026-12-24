Commit: 9a63d685

# Code Fact-Check Report

**Commit:** 9a63d685
**Repository:** claude-workflows, /workspace/.worktrees/wt-2026-12-23-parallel-shellcheck
**Scope:** main...9a63d685 without docs/reviews
**Checked:** 2026-12-23
**Total claims checked:** 20 (grouped; 5 and 19 are split)
**Summary:** 16 verified, 5 mostly accurate, 0 stale, 1 incorrect, 0 unverifiable

No code defect found. One doc sentence is wrong (Claim 7).

**Provenance for every "executed" claim.** Logs and scripts are in `R=/tmp/claude-1000/s/660792527168/scratchpad/2026-12-23-parallel-shellcheck/fc/r1`. `W` is the checkout and `B` is the parent scratch directory. Cwd was `R`, except hermeticity-lint, which ran in `W`. All exits were 0, on 2026-12-23 between 09:27 and 09:34 -0800.

| Log | Command |
|---|---|
| mutants.log | `python3 -I B/mutants.py R/ms W` |
| waitn.log | `bash waitn.sh R` |
| killed.log | `killed.sh` loop |
| probe.log | `bash probe.sh R W B/oldtree/scripts/health-check.sh` |
| ctrlc.log | `python3 -I ctrlc.py R W` |
| mem.log, conc.log | `mem.py W`, `conc.py W R/mem.log` |
| nowait.log, stubcases.log | `bats -f …` on copies |
| herm.log | `scripts/hermeticity-lint --root .` |
| sim.log | `sim.py B/perf/p1/b.log` |

Doc = `docs/working/research-2026-12-23-parallel-shellcheck.md`.

---

## Claim 1: "The median saving is 35.7 s" and both timing tables
**Location:** Doc:12-30
**Type:** Performance
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers transcription and medians against the raw logs; does not re-time anything.
**Legibility-target:** for-orchestrator-synthesis

Every cell matches timing.txt and timing-gate.txt. Medians: 47.4 - 11.7 = 35.7 s, and 81.4 s against 15.1 s. "43.8 to 44.4 s at a load near 2" matches the old runs in timing-gate-waitn.txt (load 1.5 to 3.1). The harness alternates versions with `time.monotonic()` (`B/time-gate.py:7`).
**Evidence:** `B/timing.txt`, `B/timing-gate.txt`, `B/timing-gate-waitn.txt`

## Claim 2: What exists, invariants, prior art, gate triggers; "a health run lints the repo twice"
**Location:** Doc:34-46, Doc:99
**Type:** Architectural / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the repo facts stated; does not establish other suites' indirect linting beyond a grep for `health-check.sh` in test/.
**Legibility-target:** for-orchestrator-synthesis

- Real-lint runs of the whole repo: `check_shellcheck` in `main`, and `setup_file() { _run_and_cache }` (`test/scripts/health-check.bats:34-36`). The two "detects skill file" cases use the stub, and both pass (stubcases.log).
- `git grep` on main finds no `wait -n` or `xargs -P` pool.
- The enforcement regex (`hooks/live-verify-gate.sh:116`) covers only `devcontainer-config/` paths.

**Evidence:** `test/scripts/health-check.bats:27-36`, `:160-173`, `hooks/live-verify-gate.sh:116`, `R/stubcases.log`

## Claim 3: "The files, the options, the lines printed, their order and the exit status stay as they were", except terminal colour
**Location:** Doc:40, Doc:103-112
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers old against new on a 22-file faulty fixture (stdout, stderr, exit) and on a pty, plus the author's 400-file log; I did not re-run the whole repo. Stderr text differs when a lint is killed.
**Legibility-target:** for-orchestrator-synthesis

- The fixture output is byte-identical. The pty output differs, and matches once colour is stripped.
- compare4.txt matches the table (403/400/0/0 and 424/397/3/1; indexes 3, 200 and 398 are the 4th, 201st and 399th). It predates 9a63d685, whose only code change is `rm -rf "$out" || warn …`.
- `oldtree` equals e2eca848, which equals main's script.
- Under `set -euo pipefail` (`scripts/health-check.sh:65`), each fallible step is guarded, and bare `wait` followed the last start in every run. No caller tests the function's return value.

**Evidence:** `R/probe.log`, `B/compare4.txt`, `scripts/health-check.sh:527-557`

## Claim 4: "A comment line that starts with `# shellcheck` is read as a directive"; "both versions fail two clean files" one directory up
**Location:** Doc:51, Doc:53
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the directive error and those two files; does not establish that only two files fail, nor "happened twice while writing".
**Legibility-target:** for-author

The directive comment gave SC1073/SC1072, exit 1. Both named files exit 0 from the repo root and 1 from its parent.
**Evidence:** `R/probe.log`

## Claim 5a: `wait -n` misses ended lints under `bash -c`; as a script file it does not miss lints that ended normally
**Location:** Doc:52, `scripts/health-check.sh:522-526`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers bash 5.2.15 in isolated probes; does not establish that the real check ever lost slots (the doc says so too).
**Legibility-target:** for-orchestrator-synthesis

In three runs each: a script file returned 8 of 8 ended jobs, `bash -c` returned 0 of 8.
**Evidence:** `R/waitn.log`

## Claim 5b: "... and for killed lints"
**Location:** `scripts/health-check.sh:525`, Doc:52
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium (depends on what "lint" means)
**Verification mode:** executed
**Scope:** True when the background job itself is killed; does not hold when only `shellcheck` is killed and the check runs as a script file.
**Legibility-target:** for-author

The job is the `{ … } &` group, which survives a killed `shellcheck` and ends normally (`|| rc=$?`, `scripts/health-check.sh:540`). As a script file, with `shellcheck` killed, `wait -n` returned 8 of 8. With the recorder killed it returned 0 of 8. The doc's own tests use "a killed lint" for the first case and "a lint whose recording process is killed" for the second. Precise wording: "and when the process recording the status is killed". No result depends on it.
**Evidence:** `R/killed.log`, `scripts/health-check.sh:534-542`

## Claim 6: Prior-failure summaries FP-147, FP-174, FP-190
**Location:** Doc:57-61
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the three entries' text; does not judge whether other entries are relevant.
**Legibility-target:** for-orchestrator-synthesis

FP-147: `exit-status-read-through-process-substitution-is-lost` (`docs/failure-patterns.md:289`). FP-174 (`:316`) and FP-190 (`:332`) also match their summaries.
**Evidence:** `docs/failure-patterns.md:289`, `:316`, `:332`

## Claim 7: "Prior pruning grep for `parallel`, `xargs`, `jobs`, `lint` …: only record 017 …, for `lint`"
**Location:** Doc:65
**Type:** Reference
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers sections headed "Pruned candidates" in docs/decisions; does not affect the decision, since the extra match is irrelevant too.
**Legibility-target:** for-author

Record 015 also matches, for `jobs`. Under `## Pruned candidates and why` it reads "kept as complement for high-risk autonomous jobs" (`docs/decisions/015-cc-process-isolation-docker-devcontainer.md:74`; one long line, excerpt from its middle, read). Fix: "records 015 (`jobs`) and 017 (`lint`), neither relevant".
**Evidence:** `docs/decisions/015-cc-process-isolation-docker-devcontainer.md:68-74`, `docs/decisions/017-polyglot-test-hermeticity.md:125`, `R/prune.log`

## Claim 8: Option table and hard constraints
**Location:** Doc:67-78
**Type:** Performance / Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers option 3's figures (median 24.0 s at load 4.3 to 6.7, below the pool's), the strict stub refusing option 8, and a clean hermeticity lint; options 4 to 7 were not built, and the doc says "expected" for 4.
**Legibility-target:** for-orchestrator-synthesis

The hermeticity lint reports "no unstubbed network spawns".
**Evidence:** `B/timing-gate-window.txt`, `R/herm.log`

## Claim 9: "Ten altered copies … all failed at least one"; no final `wait` fails "one or two cases"
**Location:** Doc:97, Doc:114-123
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers these ten copies at 9a63d685; does not establish coverage of slot loss.
**Legibility-target:** for-orchestrator-synthesis

All ten failed and the unaltered copy passed. The no-`wait` copy failed two cases in 7 of 7 runs, one new and one existing ("a shellcheck warning"), so I never saw the one-case outcome. A copy with one start per `wait -n` passes every case, which confirms "No test covers this".
**Evidence:** `R/mutants.log`, `R/nowait.log`

## Claim 10: "Ctrl-C still stops the running lints at once, but leaves the temporary directory"
**Location:** Doc:125
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a pty Ctrl-C under `bash -c` and under `flock … bash file`; does not cover SIGTERM or a signal to one PID.
**Legibility-target:** for-orchestrator-synthesis

Eight lints were running; all were gone within about 0.01 s, with one temporary directory left. `check_bats` also uses `nr_dir="$(mktemp -d)"` with no trap (`scripts/health-check.sh:431`).
**Evidence:** `R/ctrlc.log`

## Claim 11: "Check 6 is about 30 to 65 s shorter"; "No doc outside this brief's paths needs an edit"
**Location:** Doc:131-132
**Type:** Performance / Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Final-pool savings were 48 to 67 s on a busy machine; the low end is an estimate from quieter runs. The doc search covered docs, README, AGENTS, GEMINI, guides, skills and workflows, not global-instructions.
**Legibility-target:** for-orchestrator-synthesis

The remaining "one file at a time" text about this lint is the dated measurement and the roadmap item, both named by the doc.
**Evidence:** `B/timing-gate.txt`, `docs/working/research-2026-12-22-health-run-cost.md:53`, `docs/roadmap.md:58`

## Claim 12: "8 lints at once can need about 3 GB, where one needed about 1 GB"; "The machine has 20 GB"
**Location:** Doc:133
**Type:** Performance
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the 8 highest-memory files among the 16 largest, started together; does not establish a real run's peak.
**Legibility-target:** for-author

Three runs peaked at 2.91, 3.67 and 3.56 GB, and the largest single lint at 0.96 GB. "About 3 to 4 GB" is safer. If all 8 peaks coincided, the sum would be about 4.8 GB. MemTotal is 20,481,820 kB.
**Evidence:** `R/conc.log`, `R/mem.log`

## Claim 13: Unreadable directory: check 6 skips its files, prints only `find`'s error and passes; older than this branch
**Location:** Doc:134
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a mode-000 directory for old and new; does not cover a directory that vanishes mid-listing.
**Legibility-target:** for-orchestrator-synthesis

Both versions print `Permission denied` twice, then `✓ a.sh`, `FAIL=0`, and skip the faulty file inside.
**Evidence:** `R/probe.log`, `scripts/health-check.sh:498-511`

## Claim 14: "start the biggest files first, for about 2.6 s a lint (simulated …)"
**Location:** Doc:135
**Type:** Performance
**Verdict:** Mostly accurate
**Confidence:** Low
**Verification mode:** executed
**Scope:** Covers one simulation from another reviewer's measured durations; does not establish a real saving.
**Legibility-target:** for-author

My simulation gives 3.1 s (17.9 to 14.8 s). "About 3 s" fits both.
**Evidence:** `R/sim.log`

## Claim 15: "a `could not start or did not finish` line … means the machine killed a lint (memory, most likely)"
**Location:** Doc:137
**Type:** Error-handling
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers which causes print the message; does not establish which is most common.
**Legibility-target:** for-author

The same line also appears for an unstartable `shellcheck` (126/127), a lost temporary directory (`none`), or any status outside 0 to 4. Precise version: "usually means …; the exit status tells which (137 = killed)".
**Evidence:** `R/probe.log`, `scripts/health-check.sh:550-554`

## Claim 16: At most 8 at a time; `wait -n` status "decides nothing"; "one start per `wait -n` would lose a slot at each miss"
**Location:** `scripts/health-check.sh:520-533`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the pool in this shell; does not cover a caller with its own background jobs (none exists).
**Legibility-target:** for-orchestrator-synthesis

`while (( $(jobs -rp | wc -l) >= workers )); do wait -n || true; done` (`:533`) discards the status. Under `bash -c`, one start per `wait -n` averaged 5 running and ended at 3; counting averaged 7 and ended at 8. The 9-worker copy fails the test.
**Evidence:** `R/waitn.log`, `R/mutants.log`

## Claim 17: "[1-4] the codes shellcheck itself exits with"; "cleanup decides nothing"
**Location:** `scripts/health-check.sh:552`, `:556`, Doc:84
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers observed codes 0 to 4 in 0.9.0 and a failing `rm`; does not cover runtime crash codes.
**Legibility-target:** for-orchestrator-synthesis

Observed: finding 1, missing file 2, bad option 3, bad format or shell 4. A failing `rm` printed `⚠ could not remove …`, with `FAIL=0` and exit 0.
**Evidence:** `R/probe.log`

## Claim 18: Fail-closed cases, and the test comments
**Location:** `scripts/health-check.sh:528-554`, `test/scripts/health-check.bats:155-160`, `:479-561`, Doc:41
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers killed lint, unstartable `shellcheck`, killed recorder, no and lost temporary directory; does not cover a full disk or a failed output redirect with a working status write.
**Legibility-target:** for-orchestrator-synthesis

- Results: 137; 126/127; `none`; "nothing was linted"; `none`. Each sets `FAIL=1`.
- The new stub makes the same 8-argument and file-exists test as `_run_linted_by_stub`. A refusal printed `(exit status: 99)`.
- 20 files is more than the 8 linted at once.

**Evidence:** `R/probe.log`, `R/mutants.log`

## Claim 19a: Commit messages: behaviour, medians, "warns instead of ending the script", A1-A6/C6/C1/A7
**Location:** commits 041c6424, 9a63d685
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the messages against the diff and rubric labels; does not verify that A2's correction is right (see Claim 7).
**Legibility-target:** for-orchestrator-synthesis

**Evidence:** `R/probe.log`, `B/timing-gate.txt`, `docs/reviews/code-review-rubric-2026-12-23-parallel-shellcheck.md:22-42`

## Claim 19b: "Size: about 130" and "about 145 code lines against main"
**Location:** commits 041c6424, 9a63d685
**Type:** Configuration
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers numstat for scripts/ and test/; does not know which lines the author counted.
**Legibility-target:** for-author

Added plus deleted lines are 138 and 139, so the second commit added one line, not 15. No action needed.
**Evidence:** `git diff --numstat main...041c6424`, `git diff --numstat main...HEAD`

## Claim 20: "Nothing is installed or stored"; "third unit from the health-run cost research"
**Location:** Doc:6, Doc:101
**Type:** Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the diff's file list and the two earlier merges (15637ffd, dba29313); does not test the revert.
**Legibility-target:** for-orchestrator-synthesis

**Evidence:** `git log main`, the diff's file list

## Claims Requiring Attention

### Incorrect
- **Claim 7** (Doc:65): record 015 also matches, for `jobs`; name both records.

### Stale
None.

### Mostly Accurate
- **Claim 5b** (`scripts/health-check.sh:525`, Doc:52): the miss needs the recording process killed, not just `shellcheck`.
- **Claim 12** (Doc:133): say about 3 to 4 GB.
- **Claim 14** (Doc:135): 2.6 s against my 3.1 s.
- **Claim 15** (Doc:137): the message has other causes too.
- **Claim 19b** (commit messages): size figures are loose.

### Unverifiable
None as a whole claim. "It happened twice while writing this change" (Doc:51) is author history.

## Goal-Alignment Note
- Success criterion (restated verbatim): A code fact-check report in your final message, structured per the code-fact-check skill, with a verdict on every checkable claim in the diff.
- Answered: all six areas of the brief, with related claims grouped.
- Out of scope: whole-repo lint, re-timing, code quality. I did not read or update `docs/reviews/hallucination-patterns.md` (docs/reviews was off limits before verdicts and the checkout is read-only); no fabricated symbol was found. I read this review's rubric rows only for Claim 19a. That was after the probes, but before I had settled Claim 7.
- Escalate: Claim 7 is a wrong correction from pass 1 (A2), so that row should not stay closed as is. No probes are left running, and the checkout is unchanged.
