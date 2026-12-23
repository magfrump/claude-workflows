Commit: 041c6424

# Performance Review — fix/parallel-shellcheck (041c6424)

**Commit:** 041c6424
**Scope:** branch diff, check 6 of `scripts/health-check.sh` and its new tests
**Date:** 2026-12-23
**Based on:** fc-summary.md (pass 1)

### Data Flow and Hot Paths
Check 6 lints 400 files, once in the gate and once in `health-check.bats`'s `setup_file`. This is a cold batch path, but every dev cycle and build loop waits on it. Durations are skewed: median 0.085 s, maximum 6.2 s. All measurements are mine, on 16 cores at load 17 to 20. I linted the whole repo once.

**Pacing works in both modes.** I replayed the recorded durations with a sleeping stub, twice per mode. While files remained to start:

| Mode | Mean jobs running | Pacing waits |
|---|---|---|
| `bash script` | 7.74 to 7.83 of 8 | 392 |
| `bash -c 'source …'` | 7.83 of 8 | 297 to 308 |

That is under one wait per file, so there was no spin. Occupancy never stayed low, so there was no stall.

### Findings

No Critical, High or Medium findings.

#### 1. Constant 8 ignores core count and multiplies peak memory
**Severity:** Low
**Location:** `scripts/health-check.sh:526`
**Move:** Price the deployment environment
**Classification:** Micro / Cold; raised from Informational because an OOM kill turns the gate red
**Confidence:** High on the numbers, Medium on impact
**Baseline:** 3018 MB peak summed RSS, sampled with the 8 most memory-hungry files linted together
**Legibility-target:** for-author

Evidence: `local workers=8 out i rc relpath`. `check_bats` in the same script caps its own count (line 420): `(( cores < jobs )) && jobs=$cores`.

- The largest single lint (`test/cc-isolated-functions.bats`) peaks at 934 MB, so the old loop needed about 1 GB. The new one can need about 3 GB.
- Pinned to 2 cores, the same 8 files still peaked at 3242 MB. A small machine pays the full memory cost for little parallel gain.
- This host has 20 GB and about 3.8 GB of swap in use. A lint killed for memory fails closed with the new message, so the risk is a false red, not a false green.
- During check 5, the `setup_file` lint now runs up to 8 processes beside up to 7 other suites, where it used to run 1.
- The health-check lock allows one run per repository, so only runs in different repositories or clones stack.

**Recommendation:** Accept as is, or cap at `nproc` as `check_bats` does, without reading `HEALTH_CHECK_JOBS`. The research doc rejects sharing that knob, not capping by cores. Not a merge blocker.

#### 2. The biggest files start last, leaving slots idle at the end
**Severity:** Informational
**Location:** `scripts/health-check.sh:531`
**Move:** Asymptotic behavior (scheduling)
**Classification:** Macro (scheduling order) / Cold; below the Low default because it is only a missed gain
**Confidence:** High
**Baseline:** 21.0 s wall for the real run, about 5 s of it after the last start
**Legibility-target:** for-author

Evidence: `for i in "${!shell_files[@]}"; do`. The `.bats` files are appended after the `.sh` files and include the slowest lints. Occupancy fell from 5.0 to 1.7 over the last 5 seconds. Simulating 8 slots with the recorded durations gives:

| Start order | Time |
|---|---|
| List order | 17.9 s |
| Largest file first | 15.3 s |
| Longest first (best case) | 14.8 s |

**Recommendation:** Optional follow-up. Starting by file size would save about 2.6 s a lint; verdicts already read in list order, so output would not change.

#### 3. Extra forks per file
**Severity:** Informational
**Location:** `scripts/health-check.sh:532,547`
**Move:** Hidden multiplications
**Classification:** Micro / Cold
**Confidence:** High
**Baseline:** 2354 ms median for check 6 with an instant stub, against 604 ms for the old loop (3 runs each)
**Legibility-target:** for-author

Evidence: `while (( $(jobs -rp | wc -l) >= workers )); do wait -n || true; done` and `rc="$(cat "$out/$i.status" 2>/dev/null)" || rc=""`.

The added cost is about 1.8 s per 400 files, growing linearly. It is small against a saving of tens of seconds, and part of it overlaps running lints.

**Recommendation:** None needed. Keep the recount, since it is what prevents lost slots.

#### 4. Temp directory survives an interrupted run
**Severity:** Informational
**Location:** `scripts/health-check.sh:555`
**Move:** Trace the memory lifecycle
**Classification:** Micro / Cold
**Confidence:** High (the Ctrl-C case is the fact-check's; I did not re-run it)
**Baseline:** no baseline available — flagged as speculative
**Legibility-target:** for-author

Evidence: `rm -rf "$out"` is the only cleanup and there is no trap. Each interrupted run leaves up to 800 tiny files. `check_bats`'s `nr_dir` already behaves the same way. My completed runs left nothing.

**Recommendation:** Accept. Correct the research doc's Ctrl-C sentence, as the fact-check says.

### New tests: cost and flakiness
**Legibility-target:** for-orchestrator-synthesis

I ran them from a copy without `setup`/`setup_file`, so the repo was not linted again.
- The five new cases took 814, 181, 115, 194 and 57 ms, about 1.4 s in total.
- I ran them 24 times, 6 at once, at load 17 to 18. All 144 results passed (the filter also matched one existing case).
- `(( most > 1 && most <= 8 ))` could only fail falsely low if no two of 20 lints overlapped, each sleeping 0.1 to 0.3 s. I did not see that.

### Endorsements
**Legibility-target:** for-orchestrator-synthesis
- The pool averages at least 7.7 of 8 running jobs until the last file starts, in both invocation modes. `[unverified — submitted as claim]`
- The pacing loop blocks in `wait -n` and does not spin: at most 392 waits for 400 files. `[unverified — submitted as claim]`
- The temp directory is removed on every run that completes. `[unverified — submitted as claim]`
- The five new tests pass repeatedly at load 17 to 18. `[unverified — submitted as claim]`

### Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---|---|---|---|
| 1 | Constant 8: about 3 GB peak, no core cap | Low | `health-check.sh:526` | High / Medium |
| 2 | Biggest files start last | Informational | `:531` | High |
| 3 | About 1.8 s of extra forks | Informational | `:532,547` | High |
| 4 | Temp directory left on interrupt | Informational | `:555` | High |

### Overall Assessment
The change delivers its speedup and the pacing is sound. Nothing here blocks the merge. The one trade worth a conscious decision is memory: about 1 GB before, about 3 GB now, whatever the core count. No further profiling is needed.

## Goal-Alignment Note
- Success criterion (restated verbatim): "A performance critique in your final message, structured per the performance-reviewer skill."
- Answered: pacing in both modes, stall and spin, memory, the constant 8, temp files, test cost and flakiness.
- Out of scope: correctness of verdicts, and `rm -rf` failing under `set -e` (already escalated by the fact-check).
- Escalate: nothing blocking. Finding 1 is an accept-or-cap choice for the author. Not measured: a full health run, or timing effects on other suites beside the 8-way `setup_file` lint.
