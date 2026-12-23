# Performance Review — fix/installer-test-hidden-process

Commit: 9d0ab767

**Scope:** `git diff main...HEAD` (`test/install-host.bats`, `docs/working/research-2026-12-23-installer-test-hidden-process.md`)
**Date:** 2026-12-23
**Based on:** `docs/reviews/code-fact-check-report-2026-12-23-installer-test-hidden-process.md` as summarised in `shared.md` (it ran one commit earlier; I did not open the full report)

### Data Flow and Hot Paths

This is all cold-path test code. Each of T88, T91 and T92 starts one `sleep 300`, polls until it has exec'd, runs the installer, then kills it.

The installer's `procs_in_checkout` walks every process of this uid. For each one whose cwd it cannot read, it also runs `in_lineage` (two parent-chain walks with a fork per step) and a `tr`. In T92 that is now every process outside the Landlock domain, not one. N is the number of same-uid processes on the machine: 50 to 57 during my runs.

What I ran: `bats -T -f '^T(88|91|92) '` three times, 1-minute load 16 to 17. All 9 passed.

| Test | Run 1 | Run 2 | Run 3 |
|---|---|---|---|
| T88 | 1814 ms | 1786 ms | 2475 ms |
| T91 | 1651 ms | 1487 ms | 1808 ms |
| T92 | 1785 ms | 1632 ms | 1933 ms |

No `sleep 300` was left afterwards.

### Findings

#### 1. T92 can now fail because of another process's command line

**Severity:** Low
**Location:** `test/install-host.bats:1686` (the scan is `devcontainer-config/install.sh:1334-1343`)
**Evidence:** `[[ "$output" != *'BLESS-STUB'* ]]`
**Move:** Find the contention point (shared machine state: `/proc`)
**Classification:** Macro (depends on every process of the uid) / Cold path (one test)
**Confidence:** High on the mechanism, which I read in the code; I did not make the test fail this way. Low on how often it happens.
**Baseline:** 48 of 49 same-uid processes had an unreadable cwd inside a Landlock domain (my probe, 2026-12-23, using `ll2.py`)
**Legibility-target:** the author of T92, and whoever triages a T92 failure in a parallel run

- **Mechanism:** Inside the domain the installer prints the full command line of nearly every same-uid process (`printf '%s %s %s\n' "$kind" "$pid" "${cmd% }"`). T92 then requires that `BLESS-STUB` appear nowhere in that output. The old T92 listed only processes that were really hidden, so this exposure is new to T92.
- **Trigger:** An agent's shell running something like `grep BLESS-STUB test/install-host.bats`, or a headless prompt that carries this diff, fails T92 if it is alive during the scan.
- **It is realistic:** My own `ps` count found 2 processes with that string in their command line, namely my shell and its `awk`. The longest command line at that moment was 12,640 characters.
- **Existing case:** T91 (line 1636) already has the same weakness, since its edited installer can read no cwd at all.
- **Smaller case:** The check on `inside-pid` (line 1685) scans the same output. It needs another command line to hold that exact number between spaces, which is far less likely.

I did not reproduce it, because a process carrying that string could fail T91 or T92 in other sessions.

**Recommendation:** In T92, and ideally T91, check the effect and not the text. T88 already does this with `[ ! -e "$ROOT/devcontainer-config/claude-home" ]`. A marker file written by the stub would also work.

#### 2. The start-up wait dropped from 60 s to 10 s, undoing a limit raised for loaded hosts

**Severity:** Low
**Location:** `test/install-host.bats:95-100`
**Evidence:** `for _i in $(seq 100); do`
**Move:** Find the contention point (time limit under parallel load)
**Classification:** Micro / Cold path
**Confidence:** Medium
**Baseline:** 1-minute load 26.60, the highest in `pairs.log`; all 8 whole-file runs logged there passed
**Legibility-target:** the maintainer of the parallel gate

- **History:** `db341cb9` replaced T92's 5 s skip with a 60 s wait because of load in the parallel gate (Q-102, the question of running test gates in parallel by default). This change removes that comment and cuts the wait to 10 s, now for T88 and T91 too. Before, those two had no wait at all.
- **Why the risk is small:** `setpriv` then `sleep` starts much faster than `python3` with `ctypes`, and each poll also forks a `tr`, so the real limit stretches under load. Running out of time fails loudly and does not skip. The recorded runs show no such failure.
- **What remains:** A stall over 10 s, for example from memory pressure, now fails three tests. The longer limit costs nothing when things go well, because the loop returns on the first match.

**Recommendation:** Use `seq 600`, and leave the loop early when `kill -0 "$BG"` fails. Then a missing `setpriv` is reported at once and does not wait out the limit.

#### 3. T92's cost now grows with the number of processes on the machine

**Severity:** Informational
**Location:** `test/install-host.bats:1678-1679`
**Evidence:** `"$@"; rc=$?; kill "$!"; exit "$rc"' "$S/inside-pid" env -u CLAUDECODE bash "$INSTALL" --yes </dev/null`
**Move:** Ask "what's the size of N?"
**Classification:** Macro (linear in same-uid processes, times parent-chain depth) / Cold path
**Confidence:** High
**Baseline:** T92 took 1632 ms, the fastest of my three runs, at load 17 with about 50 same-uid processes

- **Cause:** Every process outside the domain now costs two parent-chain walks and a `tr`. The old T92 paid that for one process.
- **Size:** It is a single pass, because `agent_gate` exits at its first refusal. T91 already pays the same cost and took about as long in my runs. T92 also starts `python3` three times.
- **Effect:** At N near 50 this does not matter to a file that takes about 280 s serially. Hundreds of same-uid processes would add time in proportion.
- **The doc's figure:** The research doc gives T92 as "0.42 to 0.59 s". I measured 1.6 to 1.9 s at load 16 to 17, so that figure is specific to its conditions. T88 and T91 were slower than in `serial.log` by a similar or larger factor, so I do not read this as a regression.

**Recommendation:** None needed. If the doc is edited again, say that T92's time depends on load and process count.

### Endorsements

- T92's background process has a cwd every other test can read, so T92 no longer causes refusals in parallel runs. `[unverified — submitted as claim]`
- `--pdeathsig` plus `teardown` leaves no `sleep 300` behind on failure, interruption or kill, including T92's second process. `[unverified — submitted as claim]`
- T91 and T92 do not `wait` after `stop_bg`. The leftover zombie has an empty command line, so a parallel installer's scan skips it at `[ -n "$cmd" ] || continue` even if its cwd cannot be read. `[unverified — submitted as claim]`
- Two T92s running at once do not break each other: each lists the other's processes but asserts only on its own PIDs. The six-at-once runs in the research doc agree. `[unverified — submitted as claim]`

### Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---|---|---|---|
| 1 | T92 can fail on another process's command line | Low | `test/install-host.bats:1686` | High (mechanism), Low (frequency) |
| 2 | Start-up wait cut from 60 s to 10 s | Low | `test/install-host.bats:95-100` | Medium |
| 3 | T92's cost grows with same-uid processes | Informational | `test/install-host.bats:1678-1679` | High |

### Overall Assessment

I found nothing that should block landing on performance grounds. The change removes a cross-run failure that was observed, and leaves two narrower ways to fail. Finding 1 matters most: the output T92 checks now includes text from unrelated processes, and agents working on this very test are the likeliest to trigger it. Findings 1 and 2 are each a change of a line or two, in place. No further profiling is needed.

### Goal-Alignment Note

- **Request as received:** a performance review of `main...HEAD` covering test time, polling and time limits under load, process lifecycle, and new ways to flake.
- **Covered:** all four. Process lifecycle rests on reading the code, the recorded runs, and a check for leftovers after my own runs.
- **Not done:** I did not run the whole file or the old T92 (both forbidden), repeat the interrupt and kill tests, or reproduce finding 1.
- **Out of scope, not reported as findings:** `install.sh`, `scripts/run-tests.sh`, `scripts/health-check.sh`.
