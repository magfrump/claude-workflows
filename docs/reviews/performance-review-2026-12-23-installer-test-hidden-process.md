# Performance Review — fix/installer-test-hidden-process

Commit: cbfac005

**Scope:** `git diff main...HEAD` (`test/install-host.bats`, `docs/working/research-2026-12-23-installer-test-hidden-process.md`; `docs/reviews/` read only as context)
**Date:** 2026-12-23
**Based on:** the pass 2 rubric (fact-check at 628d7ae5), the pass 1 performance review, and the run logs named in `shared.md`. I did not open the three fact-check reports themselves.

**Result: nothing blocks landing.** There are two Informational findings; neither needs a code change. Both Low findings of the pass 1 performance review are fixed in the code.

### Data Flow and Hot Paths

All of this is cold-path test code. T88, T91 and T92 each start one `sleep 300`, poll until it has exec'd, run the installer once (T88 twice), and stop the process. The installer's `procs_in_checkout` scans every process of this uid. In T91 and T92 almost all of them count as unreadable, so each costs parent-chain walks and a `tr`.

I ran `timeout 100 bats -T -f '^T(88|91|92) ' test/install-host.bats` three times, at 1-minute load 12.76 with 19 to 21 same-uid processes. All 9 passed, with no skip:

| Test | Run 1 | Run 2 | Run 3 |
|---|---|---|---|
| T88 | 527 ms | 502 ms | 502 ms |
| T91 | 282 ms | 291 ms | 299 ms |
| T92 | 368 ms | 332 ms | 327 ms |

I also ran `start_bg`, copied verbatim, on its own:

| Case | Result |
|---|---|
| Normal start, five times | returned in 1.98 to 2.13 ms, so it never reached the 0.1 s sleep |
| `setpriv` missing from PATH | returned 1 with its message in about 2 ms |
| Working directory does not exist | returned 1 with its message in about 2 ms |

The 60 s limit is therefore spent only when the process is alive but has not yet exec'd. No `sleep 300` of this uid was left afterwards.

### Findings

#### 1. T92's time grows with the number of processes on the machine

**Severity:** Informational
**Location:** `test/install-host.bats:1686-1687` (the scan is `procs_in_checkout` in `devcontainer-config/install.sh`)
**Evidence:** `"$@"; rc=$?; kill "$!"; exit "$rc"' "$S/inside-pid" env -u CLAUDECODE bash "$INSTALL" --yes </dev/null`
**Move:** Ask "what's the size of N?"
**Classification:** Macro (linear in same-uid processes, times parent-chain depth) / Cold path (one test, one scan)
**Confidence:** High on the cause; Medium on the size, because load and process count changed together between the two measurements
**Baseline:** T92 took 327 ms, the fastest of my three runs, at load 12.76 with about 20 same-uid processes
**Legibility-target:** whoever later wonders why T92 is slow on a busy machine

Inside the Landlock domain every outside process is unreadable, so each one costs the full lineage check. The old T92 paid that for one process. Pass 1 measured 1.6 to 1.9 s at about 50 processes and load 16 to 17. Both are small against the 280 s serial file. T91 already had the same cost. The scan runs once, because the first gate refuses. This is rubric row C6, already recorded in the research doc.

**Recommendation:** None.

#### 2. `--pdeathsig` does not cover the first moment after the fork

**Severity:** Informational
**Location:** `test/install-host.bats:94` (comment at 88-89; the same pattern at 1686)
**Evidence:** `(cd "$1" && exec setpriv --pdeathsig TERM sleep 300) >/dev/null 2>&1 3>&- &`
**Move:** Trace the memory lifecycle (process lifetime)
**Classification:** Micro / Cold path
**Confidence:** Medium: read from the code and from how `PR_SET_PDEATHSIG` works; not reproduced
**Baseline:** about 2 ms from fork to a running `sleep`, measured on five `start_bg` calls at load about 13; it will be longer under heavier load
**Legibility-target:** the maintainer of `start_bg`

If the test's shell is killed with KILL before `setpriv` has made its call, the kernel has nothing to deliver and the `sleep` runs on. It ends by itself within 300 s. Its cwd is readable and lies in that test's own temp directory, so it should not make another test's installer refuse. The comment "the kernel stops the process if the test's shell dies without a teardown" is slightly too strong for this window.

**Recommendation:** None needed. A parent check after the call would add more code than the case is worth.

### Checked for new flakiness, nothing filed

- **Other sessions' command lines (pass 1 finding 1):** T91 and T92 now check that `claude-home` was not staged, and no longer search the output for `BLESS-STUB`.
- **The `inside-pid` check (line 1694):** the installer's `awk` keeps only lines whose first word is the wanted tag. A continuation line of someone's multi-line command line is dropped, unless it begins with that tag.
- **Time limit (pass 1 finding 2):** back to `seq 600`, with an early exit on a dead process.
- **Whole file under load:** `pairs3.log` records 420 passes, no failure and no skip, from two rounds of two copies at once at `--jobs 8`, at load 16.69 and 19.28 and 62.7 to 72.0 s per copy. The research doc says these ran after the last helper change; I did not run them.
- **TERM to bats alone:** `hang2.log` shows 52 runs, all `clean`, the slowest after 3.4 s. Six of them used a copy with a 2 s gap before `stop_bg`, which widens the window that used to leak.

### Endorsements

- T92's background process has a cwd that every process outside the Landlock domain can read, so T92 causes no refusal in another test or run. `[unverified — submitted as claim]`
- Keeping the PID in `BG_RUNNING` lets `stop_bg` stop the process after bats has deleted `$S`, so T88's `wait "$BG"` no longer waits out the 300 s. `[unverified — submitted as claim]`
- `start_bg` returns within milliseconds when `setpriv` is missing or the directory does not exist, and does not wait out its 60 s limit. `[unverified — submitted as claim]`
- T92s running at the same time do not break each other, because each asserts only on its own two PIDs and its own staging directory. `[unverified — submitted as claim]`

### Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---|---|---|---|
| 1 | T92's time grows with same-uid processes | Informational | `test/install-host.bats:1686-1687` | High (cause), Medium (size) |
| 2 | `--pdeathsig` leaves a window of about 2 ms after the fork | Informational | `test/install-host.bats:94` | Medium |

### Overall Assessment

The change removes a machine-wide cause of failures, and I found no new way to flake that is likely in practice. The three tests together take about 1.1 to 1.2 s at the load I measured. The polling loop costs almost nothing when things go well, fails at once when the process dies, and allows 60 s for a stall. No structural problem and no further profiling needed.

### Goal-Alignment Note

- **Request as received:** a performance review of `main...HEAD` covering test time, polling and time limits under heavy parallel load, process lifecycle, and new ways to flake.
- **Covered:** all four. My own runs cover test time and the helper's normal and failing starts. Whole-file behaviour under load and the TERM runs rest on the recorded logs.
- **Not done:** I did not run the whole file or the old T92 (both forbidden), repeat the interrupt and kill runs, reproduce finding 2, or measure T92 at a controlled process count.
- **Out of scope, not reported as findings:** `devcontainer-config/install.sh`, `scripts/run-tests.sh`, `scripts/health-check.sh`, `docs/failure-patterns.md`.
- **State left behind:** nothing written in the worktree; no probe still running. Small probe files remain in `/tmp/claude-1000/s/660792527168/scratchpad/2026-12-23-installer-test-hidden-process/perf2`.
