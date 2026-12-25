# Performance Review — feat/guard-refuse-by-mode

Commit: 1f45a2ba

**Scope:** `git diff main...HEAD` (the guard hook, its tests, the guides)
**Date:** 2026-12-24
**Based on:** `docs/reviews/code-fact-check-report-2026-12-24-guard-refuse-by-mode.md`

**Result:** no finding against the hook. One Informational finding on the new test file's run time, which need not block landing.

### Data Flow and Hot Paths

The guard starts as a new Python process before every Bash, Edit, Write and MultiEdit call, and blocks that call. That makes it a hot path, but each run handles one small JSON payload.

The change adds:
- one dictionary read per call;
- a membership test on a five-name tuple, reached only by a soft write in a marked (or unreadable) session, or by a hard Bash refusal;
- text formatting on the refusal path only;
- 3,458 characters of source, mostly comments and refusal text. A script run by path is compiled on every start, so this is the only cost every call pays.

There is no new import, file read, regex, loop or subprocess in the guard diff.

**Measurement.** `bench.py` ran old guard, old guard again (a control) and new guard, in shuffled order: 6 payloads × 30 rounds, 180 runs per guard. It read user + system CPU time from `wait4`.

| Guard | Median CPU ms | Mean | Min |
|---|---|---|---|
| old | 64.4 | 69.2 | 50.0 |
| old (control) | 65.8 | 68.9 | 50.7 |
| new | 65.6 | 68.9 | 47.8 |

| Paired difference from old | Median ms | Mean ms | Standard error of the mean |
|---|---|---|---|
| control | +0.41 | -0.24 | 1.62 |
| new | -0.09 | -0.27 | 1.87 |

- **Noise:** very high. The load average was about 81 on 16 cores, and the standard deviation per case was 8 to 29 ms. The new guard differs from the old by no more than the old differs from itself.
- **What it can show:** this run would catch a slowdown of about 4 ms or more, not one below 1 ms.
- **Compile alone:** median 6.17 ms old and 5.69 ms new; minimum 4.86 and 4.98 ms. In proportion to size (+6.5%), I estimate the real added cost at about 0.3 ms per call, roughly 0.5% of a run. That is an estimate, not a measured difference, and too small to file.
- **By payload:** no case (ordinary Bash, ordinary Write, soft ask, the two `bypassPermissions` soft writes, hard Bash) stood out from the noise. The `old` guard asks where the `new` one refuses in the two `bypassPermissions` cases, so those compare different answers.

### Findings

#### 1. The new test file runs the guard for every mode × file pair, though the rule reads only the mode

**Severity:** Informational
**Location:** `test/hooks/guard-ask-modes.bats:90-94`, `:100-104`, `:109-111`
**Move:** Count the hidden multiplications
**Classification:** Micro (fixed per-process cost × a fixed count) / Cold path (test suite, not the hook)
**Confidence:** High on the cost; Medium on whether trimming is worth it
**Baseline:** 36.1 s CPU (30.2 user + 5.9 system) for one serial `bats` run of the file, measured 2026-12-24 at a load average of about 74
**Legibility-target:** for-author

**Evidence:**
```bash
for m in "${REFUSING[@]}"; do
  for f in "${SOFT[@]}"; do expect '0 deny' "$m" marked Write "$f"; done
  for t in Edit MultiEdit; do expect '0 deny' "$m" marked "$t" "${SOFT[0]}"; done
```
(excerpt ends :102; the test continues to :105, read)

By my count from the loops, the file starts the guard about 216 times, each with one or more `jq` processes. Tests 1, 2 and 3 account for 120 of those (55, 50 and 15). `soft_gate` decides on `mode in ASK_MODES`, which does not depend on the file, so most pairs repeat the same proof.

| File | Serial wall | CPU, serial | CPU, `--jobs 8` | Wall, `--jobs 8` |
|---|---|---|---|---|
| `guard-ask-modes.bats` (new, 11 tests) | 53.1 s | 36.1 s | 37.7 s | 11.0 s |
| `guard-subagent-deny.bats` (11 tests) | 30.7 s | 23.4 s | not run | not run |
| `guard-trusted-writes.bats` (127 tests) | not run | not run | 102.6 s | 34.3 s |

Three limits keep this Informational:
- The suite runs whole files side by side, and its slowest file bounds the wall time (`scripts/run-tests.sh:109-114`). The new file costs about a third of the CPU of `guard-trusted-writes.bats`, so it is unlikely to set that bound. I did not run the full suite.
- The file is tagged `fast`, which `scripts/run-tests.sh:27` describes as "<1s each". Eight of its eleven tests took longer (up to 13.0 s) on this loaded machine. `guard-subagent-deny.bats`, which predates the branch, also has tests over 1 s (up to 13.2 s), so this follows existing practice.
- The full grid does guard against a later rule that depends on the folder.

**Recommendation:** Optional. Cross all modes with one file and one command, and cross all files, tools and commands with one mode (`default` for asks, `bypassPermissions` for refusals). Tests 1 to 3 drop from 120 guard runs to about 40, some 37% of the file's runs, and every mode, file and tool is still covered. Leave tests 6 and 7 as they are. If you want the full grid as protection against a folder-based rule, keeping it is reasonable.

### Endorsements (evidence-gated)

- The mode is one value read from the parsed payload, and the check is a membership test on a five-item tuple. `[read: hooks/guard-trusted-writes.py:330, :366, :849]`
- `soft_gate` returns for an unmarked session before it formats any refusal text. `[read: hooks/guard-trusted-writes.py:304-325, :357-366]`
- The refusal branch calls `emit`, which exits, before the ask that calls `fetch_summary`. A refused write therefore skips the read of up to 64 KB of the fetch log that the ask makes. `[read: hooks/guard-trusted-writes.py:241-246, :265-302, :357-397]`

### Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | Test file runs every mode × file pair | Informational | `test/hooks/guard-ask-modes.bats:90` | High (cost), Medium (worth trimming) |

### Overall Assessment

The hook change shows no measurable cost: any slowdown is below what this loaded machine can resolve, and the code adds nothing that grows with input. Nearly all of the 50 to 65 ms per call was there before the branch. The only cost worth naming is the test file's, which is fixable in place and optional. A quieter machine could narrow the per-call figure below 1 ms, but nothing in the diff makes that necessary before landing.

## Goal-Alignment Note

**Success criterion:** a review structured per the performance-reviewer skill, returned in full.

**Answered:**
- Per-call CPU, old guard against new, over 180 runs each, with a control and the noise stated.
- The new test file's run time, serial and with `--jobs 8`, beside two existing guard test files.
- All eleven tests passed in both of my runs.

**Out of scope:** correctness, security and wording. I did not redo the fact-check, run the full suite, or measure on a quiet machine.

**Escalate:** nothing. I changed nothing in the worktree, and a process check afterwards found none of my probes running. The scripts and two small temp folders are in `/tmp/claude-1000/s/408617057420/scratchpad/2026-12-24-guard-refuse-by-mode/perf-p1/`. My first `bench.py` run stopped at once on a relative path to the old guard; the figures come from the corrected run.
