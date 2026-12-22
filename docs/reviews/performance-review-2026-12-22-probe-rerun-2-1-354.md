Commit: 34b2a527

# Performance Review — research/probe-rerun-2-1-354 @ 34b2a527

**Scope:** `git diff main...HEAD` (54 new files). Focus: waits, orphaned processes, timeout reach, resource lifecycle, stored-output size.
**Date:** 2026-12-22

> ⚠️ **No code fact-check report provided.** Performance claims in comments and documentation
> have not been independently verified. For full verification, run the `code-fact-check` skill
> first or use the code-review orchestrator.

(The brief mentions a fact-check, but its text was not given to me.)

**Result: 0 Critical, 0 High, 0 Medium, 2 Low, 2 Informational. Nothing blocks landing.**

### Data Flow and Hot Paths
All scripts are cold: started by hand, about once per Claude Code version. Each starts a loopback fake API (or runs logged out), then runs `claude` sessions one after another under `timeout`, and writes text results.
- **Sizes:** 39 `run-all.sh` sessions, 22 corpus groups, 17 managed-flag phases.
- **Also read (outside the diff):** `run-probe.sh`, `driver.py`, `fakeapi.py` and the Edit-deny harness, because the new scripts' timeouts pass through them.

Paths below are under `runs/probe-rerun-2-1-354-2026-12-22/` unless they start with `docs/`.

### Findings

#### 1. An expired outer timeout, or a kill by PID, leaves the running session alive while the script goes on

**Severity:** Low
**Location:** `tools/rerun-retest.sh.txt:20-21`; same pattern at `tools/rerun-editdeny.sh.txt:22`
**Move:** Trace the resource lifecycle
**Classification:** Macro (process lifetime) / Cold path (manual one-off)
**Confidence:** High on the mechanism (reproduced with stand-in scripts); Low that it happens in normal use
**Baseline:** no baseline available — flagged as speculative (no stored run hit the timeout; the logs show `run-all exit: 0`)
**Legibility-target:** whoever re-runs these scripts on the next version

Evidence:
- `tools/rerun-retest.sh.txt:20-21`: `timeout 1500 ./run-all.sh > "$RES/run-all.txt" 2>&1` / `echo "run-all exit: $?"`
- `harness/run-all.sh.txt:8` (excerpt): `timeout 250 ./run-probe.sh "$@" >/dev/null || {`

GNU `timeout` puts itself in a new process group, so the outer signal reaches `run-all.sh` but not the nested `timeout 250` or anything under it.

I reproduced this shape with `sleep` stand-ins:
- After the outer timeout returned 124, the inner timeout, script, server stand-in and session stand-in were all still running. They ended only when their own inner limit expired.
- Sending TERM to a script that was running a nested `timeout` ran its EXIT trap (the server died), but the `timeout`ed child lived on.

In `rerun-retest.sh` the script does not stop on 124, so the corpus would start beside the leftover session. The overlap normally ends at the inner 120 s limit. Verdicts should not mix, because each session has its own temp dir, port and `out/` name. The practical risk is a leftover `claude` after someone stops a run by PID, as the doc says happened once.

A related case in the unchanged `driver.py` (`docs/working/research-2026-12-15-permission-premises-retest.md:631`, `p.wait(timeout=60)`): from reading, if `claude` does not exit within 60 s of its result, the exception ends the driver without killing `claude`, and the wrapping `timeout` then returns normally. I did not run this case.

**Recommendation:** No fix needed before landing. Next time the scripts are touched, exit when `run-all.sh` returns 124. Also add one line to "Re-running next time": after stopping a run, check `ps` for a leftover `claude` or `fakeapi.py`.

#### 2. No `timeout` has a `-k`, so each cap holds only if the child obeys TERM

**Severity:** Low
**Location:** `tools/modgap-managed-flag.sh.txt:30` (new script); also `tools/modgap-deny-fake.sh.txt:80`, `tools/modgap-load.sh.txt:27`, `tools/cr-fake.sh.txt:81-89`, `tools/cr-registry.sh.txt:37`, `tools/rerun-retest.sh.txt:20,26,32`
**Move:** Trace the resource lifecycle
**Classification:** Macro (wait with no hard bound) / Cold path
**Confidence:** High on `timeout` behaviour; Low that `claude` ever ignores TERM (not tested)
**Baseline:** no baseline available — flagged as speculative
**Legibility-target:** whoever re-runs these scripts on the next version

Evidence, `tools/modgap-managed-flag.sh.txt:30`: `timeout 180 claude "$@"`

Without `-k`, `timeout` sends TERM once and then waits for the child to exit. In a stand-in test, `timeout 1` around a child that ignores TERM took 4 s, the child's full lifetime. A `claude` build that hangs in its shutdown handler would therefore hang the probe for good, and new builds are exactly what these probes run.

**Recommendation:** Use `timeout -k 10 …` in the next copy of these scripts. Not worth re-running the probes for.

#### 3. The new managed-flag probe has no overall cap

**Severity:** Informational
**Location:** `tools/modgap-managed-flag.sh.txt:77-107`
**Move:** Count the hidden multiplications
**Classification:** Macro (sequential sessions, fixed N) / Cold path
**Confidence:** High
**Baseline:** 10.5 s between the first and last debug timestamps in `results/mod-gap/2e-managed-flag.txt` (00:34:18.334 to 00:34:28.870)
**Legibility-target:** whoever re-runs these scripts on the next version

The script runs 17 phases plus 2 version checks, each capped at 180 s. If every call hung, that is 19 × 180 s = 57 minutes. A phase that times out prints `rc=124` and the script moves on, so a broken build would use up every cap. This resembles the corpus-loop cap already closed as won't-fix, but it is in a new script. The real run took seconds.

**Recommendation:** None required. If wanted, lower the per-call cap to about 30 s, or stop when the `control` phase returns 124.

#### 4. The mod-gap and `cr-*` probes keep their work dirs

**Severity:** Informational
**Location:** `tools/modgap-managed-flag.sh.txt:20,108`; `tools/modgap-deny-fake.sh.txt:18,115`; likewise the other `mktemp -d "$BASE/…"` scripts
**Move:** Trace the resource lifecycle
**Classification:** Micro / Cold path
**Confidence:** High
**Baseline:** 55 MB in this run's scratch `tmp/` (`du -sh`, 2026-12-22)
**Legibility-target:** whoever re-runs these scripts on the next version

Evidence: `W=$(mktemp -d "$BASE/mgflag.XXXXXX") || exit 1`, ending with `echo "workdir: $W"`.

Keeping the dir looks deliberate, since the path is printed for inspection. Each managed-flag run keeps 4 to 8 MB, and five such dirs are there now. Everything is in the session scratchpad, not the repo.

**Recommendation:** None required. Delete the scratch dir after the branch lands.

### Endorsements (evidence-gated)
- The fake API server is killed by an EXIT trap set before it starts, in all three scripts that start one directly. `[read: tools/modgap-deny-fake.sh.txt:20-21,62-63; tools/cr-registry.sh.txt:15-21; tools/cr-fake.sh.txt:15-16,27-31]`
- The wait for the server's port is bounded at 50 tries of 0.1 s, and a missing port file aborts the script. `[read: tools/modgap-deny-fake.sh.txt:64-65; tools/cr-registry.sh.txt:22-23; tools/cr-fake.sh.txt:32-33]`
- `rerun-retest.sh` now takes stdin from `/dev/null` before starting anything, which addresses the recorder's `in=$(cat)` wait at its source. `[read: tools/rerun-retest.sh.txt:6-8; docs/working/research-2026-12-15-permission-premises-retest.md:817]`
- Claim to check: raising the re-test cap from 600 s to 1500 s leaves ample room for the 7 added P9 sessions. The doc says each harness takes under two minutes. `[unverified — submitted as claim]`

### Repo-size cost (measured; no finding)
- The 54 files total 412,045 bytes raw, and 60,960 bytes when each is gzipped alone, which approximates git's cost before deltas.
- That is about 1.4% of the 29.6 MB already tracked under `runs/`.
- `corpus-plan.json.txt` and `compare-all.out.txt` are byte-identical to the 2.1.348 copies, so git stores no new blob for them.
- `expected/retest-verdicts.tsv` (24.5 KB) regenerates exactly from `results/retest/run-all.txt` with `verdicts.py`. It is still worth storing, as the baseline for the next diff.

### Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | Expired outer timeout or PID kill leaves the session running | Low | `tools/rerun-retest.sh.txt:20-21` | High (mechanism) |
| 2 | No `-k` on any `timeout` | Low | `tools/modgap-managed-flag.sh.txt:30` | High (mechanism) |
| 3 | No overall cap on the managed-flag probe | Informational | `tools/modgap-managed-flag.sh.txt:77-107` | High |
| 4 | Work dirs kept | Informational | `tools/modgap-managed-flag.sh.txt:20,108` | High |

### Overall Assessment
The resource posture suits one-off probes, and storage cost is small. The two Low findings are failure-path gaps in how nested timeouts end, not problems seen in the stored runs. Both can wait for the next copy of the scripts, and no profiling is needed. A `ps` check during this review found no leftover `fakeapi`, `driver.py` or fake-model `claude` process.

## Goal-Alignment Note
- **Success criterion restated:** a report in the skill's format on waits, orphans, timeout reach, resource lifecycle and stored-output size, each finding with severity, path:line, quoted evidence and Legibility-target.
- **Answered:** all five focus areas. I read every new or changed script in full, plus the harness files they call. The timeout behaviour was tested with stand-ins, not with `claude`. The worktree was not modified, and my test processes have ended.
- **Out of scope:** the edit-deny duplication and corpus-loop cap (already closed), doc wording, and whether the probe verdicts are correct.
- **Escalate:** nothing.
