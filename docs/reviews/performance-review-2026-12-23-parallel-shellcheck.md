Commit: 9a63d685

# Performance Review: fix/parallel-shellcheck (9a63d685)

**Commit:** 9a63d685
**Scope:** `git diff main...HEAD`, excluding `docs/reviews`: `scripts/health-check.sh`, `test/scripts/health-check.bats`, the research doc
**Date:** 2026-12-23
**Based on:** the Stage 1 fact-check summary at 9a63d685 (k=3)

### Data Flow and Hot Paths
Check 6 lints 400 files. It runs once in the gate and once inside `health-check.bats`'s `setup_file`. This is a cold batch path, but build loops wait on it. N grows with the repo's shell files. The health-check lock allows one run per repository, so only runs in different repositories stack.

### Findings

No Critical, High, Medium or Low findings, and nothing blocks the merge.

#### 1. SIGTERM leaves up to 8 lints running, where the old loop left at most one
**Severity:** Informational
**Location:** `scripts/health-check.sh:531-544`
**Move:** Trace the memory lifecycle
**Classification:** Micro / Cold
**Confidence:** High on the new behaviour. The old loop's "at most one" is read from its code, not run.
**Baseline:** 8 lints still running after `kill -TERM` on the script (sleeping stub, one run)
**Legibility-target:** for-author

Evidence: `        } &` (line 542), and the only cleanup is `    rm -rf "$out" || warn "could not remove $out"  # cleanup decides nothing` (last line of the function).

This is new evidence next to rubric row C5 (interrupted runs), whose Ctrl-C account does not cover SIGTERM. The script exited 143. All 8 lints then ran to their own end, and one temporary directory stayed (300 KB on disk). Each orphan lives only as long as one lint, 6.2 s at most by pass 1's figures. A caller that times out and reruns at once would briefly run up to 16 lints.

**Recommendation:** None needed. If the doc's Ctrl-C sentence is edited again, add that SIGTERM lets the running lints finish.

### Every changed hunk
**Legibility-target:** for-orchestrator-synthesis

- **Pool, pacing:** I ran 400 stub lints sleeping 20 to 308 ms. "Ideal" is total stub time divided by 8.

| Case | Mode | Max | Mean running until last start | Span | Ideal |
|---|---|---|---|---|---|
| Normal | script | 8 | 7.85 | 8.47 s | 8.24 s |
| Normal | `bash -c` | 8 | 7.83 | 8.49 s | 8.24 s |
| Every 5th recorder killed | script | 8 | 7.84 | 8.47 s | 8.24 s |
| Every 5th recorder killed | `bash -c` | 8 | 7.78 | 8.56 s | 8.26 s |

  The killed-recorder rows are the case the fact-check says makes `wait -n` miss. The recount keeps the pool full there too, and all 80 killed files were reported as `none`. So the comment's wrong cause is a wording error with no pacing cost.
- **Fork cost:** with an instant stub, check 6 took 1.05 to 1.12 s against 0.26 to 0.32 s for the old loop (3 runs each, load about 4). That is about 0.8 s for 400 files. Pass 1 measured about 1.8 s at load 17 to 20. It is linear and small against a saving of tens of seconds.
- **Temporary files:** none were left after completed runs, including runs that ended `FAIL=1`. With a failing `rm`, the function warned, returned, and left `FAIL=0`, so the C1 fix works.
- **Memory:** I did not re-measure it. The fact-check's 2.9 to 3.7 GB binds. The host now shows 13 GB available of 19.
- **Tests:** the five new cases took 687, 92, 79, 88 and 26 ms, about 1 s in total. The comment-only test hunk has no cost.
- **`check_bats` comment hunk:** no runtime effect.
- **Research doc:** its "Check 6 itself" table matches `timing-gate.txt`, its xargs table matches `timing.txt`, and the 40.0/15.5/21.2 s and 23.9/24.3/24.0 s figures match their logs.

### Pass 1 findings: which stand
**Legibility-target:** for-orchestrator-synthesis

| Pass 1 finding | Now |
|---|---|
| 1. Constant 8, about 3 GB (C2) | Stands as Won't-Fix. The fact-check's range is slightly higher; that does not change the decision |
| 2. Biggest files start last (C3) | Stands, deferred. Not re-measured |
| 3. Extra forks (C4) | Stands. Cheaper at low load, about 0.8 s |
| 4. Directory left on interrupt (C5) | Stands. Finding 1 adds the SIGTERM behaviour |

### Endorsements
**Legibility-target:** for-orchestrator-synthesis

I executed the first three myself, but the skill lets only a fact-check verdict carry a categorical runtime claim, so they are tagged as submitted.
- The pool averages at least 7.7 of 8 running until the last start, in both modes, with or without killed recorders. `[unverified — submitted as claim]`
- A completed run removes its temporary directory, whether it passes or fails. `[unverified — submitted as claim]`
- The five new tests add about 1 s to the suite. `[unverified — submitted as claim]`

**Endorsement claims still unexecuted by me:** peak memory with real lints; a whole health run's gain; timing effects on suites running beside the 8-way `setup_file` lint; the size-order gain; Ctrl-C.

**Commands** (scratch `/tmp/claude-1000/s/660792527168/scratchpad/2026-12-23-parallel-shellcheck/perf/p2`):
- Overhead: `python3 ov.py`
- Pacing: `PATH=$P/slp:$PATH bash wrap.sh t_new/scripts/h.sh $P/root`, then `python3 occ.py script.log`. The killed-recorder runs use `kil/` in place of `slp/`.
- SIGTERM: `bash term.sh $P`
- Tests: `bats --timing -f 'gate 6' test/scripts/health-check.bats` gave 9 of 9 ok

No probe process was left running.

### Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---|---|---|---|
| 1 | SIGTERM leaves up to 8 short-lived lints | Informational | `scripts/health-check.sh:531-544` | High |

### Overall Assessment
The pool stays full, its overhead is about a second, and it cleans up after completed runs. The one real trade is memory, about 1 GB before and 3 to 4 GB now, and the rubric already accepts it. No further profiling is needed before the merge.

## Goal-Alignment Note
- Success criterion (restated verbatim): "A performance review report in your final message, structured per the performance-reviewer skill, covering every changed hunk."
- Answered: pacing, memory (from the fact-check), fork cost, test cost, temporary-file lifecycle, every hunk, and pass 1's findings.
- Out of scope: whole-repo timings, verdict correctness, and `find`'s unread exit status (A7).
- Escalate: nothing.
