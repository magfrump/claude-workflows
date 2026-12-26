Commit: 282ac347

# Performance Review — feat/claude-version-reprobe

**Scope:** `git diff main...HEAD` at 282ac347
**Date:** 2026-12-25
**Based on:** the merged fact-check in `shared2.md` (its listed claims are not re-reported)

### Data Flow and Hot Paths
This is a cold path: a person or the dev cycle runs the script once per new Claude Code version. It runs 27 sessions one after another, each with a fake API, a driver and a `claude`. After each session it scans `/proc` and removes that session's folder. N is fixed by `probes.json` (242 calls), so nothing grows with use. The bats file belongs to the slow suite, so its cost and its limits recur on every such run.

Timings below are from a 16-core machine. Load is the 1-minute / 5-minute average.

| What | Time | Load |
|---|---|---|
| Whole bats file, 9 of 9 pass | 25.8 s wall, 13 s CPU | 23 / 106 at start, 18 / 98 at end |
| Longest tests: hung session / four guard modes | 6.1 s / 4.8 s | same run |
| Real script, 243 probes, `match` (a scratch copy with timing lines added) | 37.2 s wall, 29 s CPU | 20 / 93 at start, 25 / 86 at end |
| One real session, slowest and fastest | 2.26 s and 0.70 s | 20 to 25 |
| One stub session in the tests | 0.29 to 0.39 s | about 26 |
| `reap()` after a session | 0.05 to 0.07 s, about 1.5 s over 27 sessions | 20 to 27 |

I saw no 1-minute load above 27 while measuring, so nothing here is a direct measurement at load 100.

### Findings

#### 1. The hung-session test can fail only because the machine is slow

**Severity:** Low
**Classification:** Micro (fixed limit) / Cold path (slow test suite)
**Location:** `test/scripts/claude-version-reprobe.bats:125-126`
**Move:** Price the deployment environment
**Confidence:** High on the mechanism (reproduced), Low on how often it will happen
**Baseline:** 0.39 s for the slowest of three canary stub sessions, measured at load 26.7 with a timing line added to a scratch copy
**Legibility-target:** for-author

Evidence:
```
  REPROBE_SESSION_LIMIT=5 check 2 "could not run: 3 of 5 probes did not run"*
  [ -e "$BIN/hung" ]
```
The 5 s limit is meant for the hung `plan` session, but it applies to the whole run. It also caps the healthy canary session, the start of the fake API (`min(limit, 15)`) and `claude --version` (`min(limit, 30)`). I reproduced two failures by delay injection in scratch copies, at load 25 to 27:
- Canary stub 5.5 s late: `not ok` at the `check` line.
- `plan` stub 5.5 s late: `not ok` at `[ -e "$BIN/hung" ]`.

The margin is about 13 times (5 / 0.39). That is comfortable at the loads I saw but not guaranteed when load is above 100. It is the same shape as FP-221, a short limit that fails only on a loaded machine, which the research doc cites as the reason for the script's own 60 s limit. The result is a false red, never a false pass.

**Recommendation:** Raise the limit to 15, and change the `stopped after 5 seconds` pattern with it. That triples the margin and adds 10 s to the file. If 10 s is too much, 10 doubles the margin for 5 s.

#### 2. On a slow machine the TERM test passes without testing its case

**Severity:** Low
**Classification:** Micro (fixed wait) / Cold path (slow test suite)
**Location:** `test/scripts/claude-version-reprobe.bats:133-134`
**Move:** Price the deployment environment
**Confidence:** High on the mechanism (reproduced), Low on how often it will happen
**Baseline:** 24.3 s and `ok` for this test with the `plan` stub made 30 s late, measured at load 26 in a scratch copy
**Legibility-target:** for-author

Evidence:
```
  for _ in $(seq 200); do [ -e "$BIN/hung" ] && break; sleep 0.1; done
  kill "$pid"
```
The loop waits about 20 s for the stub to have started its TERM-ignoring child, then goes on whether or not the marker exists. If the wait runs out, the script is stopped before that child exists. All later assertions still hold, so the test reports `ok` without exercising the clean-up it is named for. This needs a far larger slowdown than finding 1.

**Recommendation:** Add `[ -e "$BIN/hung" ]` after the loop, as the hung-session test does. If that assertion can fail before the `kill`, end the background script first, so a failed test leaves no run behind.

#### 3. The total limit leaves about eight times today's run time

**Severity:** Informational
**Classification:** Micro / Cold path
**Location:** `scripts/claude-version-reprobe.sh:217`
**Move:** Price the deployment environment
**Confidence:** High
**Baseline:** 37.2 s wall for one full real run, measured at 1-minute load 20 to 25
**Legibility-target:** for-orchestrator-synthesis

Evidence: `end = time.monotonic() + int(os.environ.get("REPROBE_TOTAL_LIMIT") or 300)`

A machine about eight times slower than during my run would use up the 300 s. By my reading, the script then prints `out of time after N of 27 sessions`, lists the missing probes and exits 2. That is the honest outcome, and the slowest single session (2.26 s) is about 26 times under its own 60 s limit. The total limit therefore binds first under general load.

**Recommendation:** No change needed. If exit 2 with `out of time` appears on a busy day, run it again when the load is lower.

### Endorsements (evidence-gated)
- The per-session limit is cut to the time left in the run, so late sessions cannot each add a full 60 s. `[read: scripts/claude-version-reprobe.sh:251-256]`
- The documented maximum of about 6 minutes holds. `[fact-check: claim 11 — mostly accurate; "the maximum holds"]`
- Each session's folder is removed before the next one starts, so disk use stays at about one session's files. `[unverified — submitted as claim]`

### Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | Hung-session test can fail only because the machine is slow | Low | `test/scripts/claude-version-reprobe.bats:125` | High (mechanism) |
| 2 | TERM test passes without testing its case when the wait runs out | Low | `test/scripts/claude-version-reprobe.bats:133` | High (mechanism) |
| 3 | Total limit leaves about eight times today's run time | Informational | `scripts/claude-version-reprobe.sh:217` | High |

### Overall Assessment
Nothing here should block the merge on performance grounds. The script does a small, fixed amount of work on a cold path. The bats file adds about 26 s to a serial slow run, and 5 s of that is the deliberate hang. The two test findings are small edits in place, and finding 1 matters more because it can turn a gate red for no real reason. I found no other test that a moderate slowdown would break: the rest use the script's default limits (60 s a session, 300 s in total, 15 s for the fake API, 20 s for `git init`, 30 s for `--version`). How often finding 1 would occur at load above 100 is unmeasured.

**Clean-up:** the scan after my runs found no process with my scratch path in its environment and no `sleep 300`. I wrote only in my scratch folder. `git status` in the worktree shows modified files under `docs/reviews/`, which are not mine.

## Goal-Alignment Note
- **Success criterion:** "a markdown report, first line `Commit: 282ac347`, structured per the performance-reviewer skill."
- **Answered:** time limits, behaviour under load (measured to load 27, reasoned beyond), resource lifecycle, waits, bats file cost, and which tests can fail or pass wrongly only because the machine is slow.
- **Out of scope:** the fact-check's listed claims. I found no stated cause or fix among them to be wrong, but I did not re-test them.
- **Escalate:** none. Findings 1 and 2 are for the author and do not block.
