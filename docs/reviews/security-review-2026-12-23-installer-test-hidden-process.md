# Security Review — T92 isolation, `fix/installer-test-hidden-process` (pass over the last fixes)

**Scope:** `git diff main...HEAD` (code: `test/install-host.bats`; also the research doc)
**Date:** 2026-12-23
**Based on:** the three fact-check reports `docs/reviews/code-fact-check-report-2026-12-23-installer-test-hidden-process-r{1,2,3}.md` (at 628d7ae5), the rubric and the earlier security review (at 9d0ab767)
**User goal:** a review of this branch before it lands.
Commit: cbfac005

**Summary**
- **Protection:** T92 still fails when the installer ignores unreadable processes, and when it refuses only if it can read no other process. Two narrower installer changes get past it (findings 1 and 2). Neither exists in the installer today.
- **Wrong reason:** I found no wrong-reason pass on the current installer. A broken Landlock helper now fails T92 instead of skipping it.
- **Harm to other sessions, or outliving the test:** none seen. In 12 interrupt runs, every `sleep 300` was gone within 3 s.
- One Low finding and one Informational. Neither has to block landing.

## Trust Boundary Map

```
B1: [other same-uid processes: /proc/PID/cwd, cmdline] → [procs_in_checkout / agent_gate]    → [installer refuses or goes ahead]
B2 (new): [T92's Landlock domain]                      → [kernel refuses readlink cwd]       → [installer's "unknown" branch]
B3 (new): [Landlock helper exit code 77]               → [T92 skip decision]                 → [test gate counts T92 as ok]
B4 (moved): [T88/T91/T92 background processes]         → [start_bg / stop_bg, --pdeathsig]   → [machine-wide /proc other sessions scan]
B5: [installer output, listing others' command lines]  → [T91/T92 assertions]                → [pass or fail, and the failure log]
```

```
S1: other processes' command lines   — runtime-mutable — UNTRUSTED for text matching; never executed by these tests
S2: Landlock syscall result, errno   — run time        — trusted for "is the domain on"; three errnos trusted for "not offered"
S3: $BG, $BG_RUNNING, wrapper's $!   — run time        — trusted for kill: PIDs this test started
S4: $S/inside-pid                    — runtime-mutable — trusted for comparison only; never used for kill
S5: syscall numbers, python and bash bodies — code-constant — trusted (all sinks)
```

The "cannot read" condition used to be a property every reader on the machine saw. It now sits on one installer. The PID to stop no longer passes through the filesystem, so deleting the temp directory cannot lose it.

## Findings

#### 1. T92's ownership check looks for a line of text, so a second ownership filter gets past it

**Severity:** Low
**Location:** `test/install-host.bats:1678-1680`
**Boundary:** B1, B2
**Move:** 11 (bypasses of a guardrail)
**Confidence:** High that T92 passes (executed). Medium that a truly hidden process would then be skipped: inferred from kernel behaviour, because that run is barred.
**Legibility-target:** the author, and whoever later edits `procs_in_checkout`
**Evidence:** `grep -qF '[ -O "$d" ] || continue' "$INSTALL"`

- Replacing the line with a check on `"$d/cmdline"` now fails T92, so rubric row C3's fix works.
- Keeping the line and adding `[ -O "$d/cmdline" ] || continue` below it passes T88, T91 and T92.
- The kernel gives the files under a hidden process's `/proc` directory to root. The added filter would therefore skip exactly the process Q-064 is about.
- It is Low because the installer has no such filter, and someone would have to add one.
- The test comment ("No process here shows that") and the research doc (`:82`) already state that this is only a text check.

**Recommendation:** Accept as is. If you want it tighter, also assert that `[ -O ` appears exactly once inside `procs_in_checkout`. Do not bring the hidden process back.

#### 2. T92 misses an installer that stops listing unreadable processes after the first one it can read

**Severity:** Informational
**Location:** `test/install-host.bats:1684-1687`
**Boundary:** B1, B2
**Move:** 11 (bypasses of a guardrail)
**Confidence:** High (executed)
**Legibility-target:** the author
**Evidence:** `# refuse over a process it cannot place, not only when it can place none.`

- The scan walks `/proc/[0-9]*` in name order. T92's unreadable process starts first, so it normally comes before the readable one.
- I changed the scan to skip unreadable processes once it had read any other. T92 passed.
- When the same decision is made after the whole scan, T92 fails, as the comment says it should.
- This needs an unusual, order-dependent edit, so it is a limit of the test and not a flaw.

**Recommendation:** No change needed.

## Untested bypass candidates

- **A truly hidden process against the current installer.** Barred by the brief.
- **Landlock refused by a seccomp filter (EPERM).** By reading, T92 skips and prints the error. I had no such environment.
- **A process that hides or moves after the scan.** Outside this diff.
- **An unreadable process that appears only at a later `agent_gate` call.** T92 exercises the first call only; that was already so.

Changes tested in a scratch copy of cbfac005:

| Change | T88 | T91 | T92 |
|---|---|---|---|
| None (control) | pass | pass | pass |
| Installer skips every unreadable process | pass | fails | fails |
| `agent_gate` leaves unreadable processes out of its decision | pass | fails | fails |
| Installer refuses only if it could read no other process | pass | pass | **fails** |
| Same, but decided during the scan | pass | pass | pass (finding 2) |
| Ownership asked of `cmdline` instead of the directory | pass | pass | **fails** |
| The same filter added, original line kept | pass | pass | pass (finding 1) |
| Helper passes an invalid Landlock attribute | pass | pass | **fails** (it skipped before) |
| Helper never enters the domain | pass | pass | **fails** |
| Landlock call does not exist | pass | pass | skips: "Function not implemented" |

## Endorsement Claims

The installer's unreadable-cwd check as a whole is not endorsed, because of the candidates above.

- **Claim:** At cbfac005, T92 fails when the installer skips every unreadable process, and when it refuses only if a completed scan read no other process.
  **Location:** `test/install-host.bats:1671-1696`
  **Evidence:** executed
  **Verified:** both changed installers in a `git archive` copy; T92 failed at `[ "$status" -eq 1 ]` each time, and the control passed.
  **Not verified:** the later `agent_gate` calls in the same installer run.
  **route: code-fact-check**
- **Claim:** A Landlock helper that passes an invalid attribute, or never enters the domain, makes T92 fail and not skip.
  **Location:** `test/install-host.bats:1650-1677`
  **Evidence:** executed
  **Verified:** both changes made in the copy; bats exited 1 each time.
  **Not verified:** the EPERM path, which skips by design.
  **route: code-fact-check**
- **Claim:** After TERM to bats alone, INT or KILL to the group, or KILL to the test's shell, no `sleep 300` started by T88, T91 or T92 remains 3 s later.
  **Location:** `test/install-host.bats:93-109`, `:1686-1687`
  **Evidence:** executed
  **Verified:** one run of each of the 12 combinations, with the scan slowed by 3 s so the signal landed while the sleeps were alive (two in T92). The slowest took 3.0 s.
  **Not verified:** a kill in the instant before `setpriv` sets the death signal. By reading, a survivor would have a readable cwd and end within 300 s.
  **route: code-fact-check**
- **Claim:** An outside process of the same uid can read the cwd of a process inside such a Landlock domain.
  **Location:** `test/install-host.bats:1650-1662`
  **Evidence:** executed
  **Verified:** one outside `readlink` of a `sleep` started through `ll2.py`, which makes the same system calls. The earlier security review made 200 such reads.
  **Not verified:** the moment between entering the domain and the exec.
  **route: code-fact-check**
- **Claim:** `stop_bg` and T92's wrapper signal PIDs taken from `$!` in the same shell.
  **Location:** `test/install-host.bats:93-109`, `:1686-1687`
  **Evidence:** read-static
  **Verified:** both bodies read whole.
  **Not verified:** PID reuse if a `sleep` ends by itself after 300 s, before the stop.

## Primitive sweep

Primitive: process exec and kill in the changed code

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `:94` `exec setpriv … sleep 300` | S5; `$1` is a test path | quoted `cd "$1"` | cleared: fixed command |
| `:99` `kill -0 "$BG"` | S3 | own child | cleared: sends no signal |
| `stop_bg`: `kill "$BG_RUNNING"` | S3 | empty check, cleared after use | cleared |
| `in_landlock`: `python3 -c '…' "$@"`, `os.execvp` | S5 | static body, separate argv | cleared: fits record 018 |
| `:1686` `bash -c '…' "$S/inside-pid" env …` | S4, S5 | static body, values as `$0` and `"$@"` | cleared |
| `:1687` `kill "$!"` | S3 | own child | cleared |

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---|---|---|---|---|
| 1 | Ownership check matches text, so an added filter passes | Low | B1, B2 | `test/install-host.bats:1678-1680` | High / Medium |
| 2 | A skip decided during the scan passes | Informational | B1, B2 | `test/install-host.bats:1684-1687` | High |

## Overall Assessment

The design is sound: the restriction sits on the reader, so other sessions see only ordinary processes. The earlier review's findings 1 to 3 (rubric C1 to C3) are fixed as described. Its finding 4 stands as the rubric records it: a failing T91 or T92 prints other sessions' command lines, so do not commit such a log unread. The most important remaining limit is finding 1, which the test and the doc already disclose. No finding above Low within the code paths read; endorsement claims are pending execution verification by the fact-checker.

**Not run:** the whole test file, the old T92, and any process with a hidden cwd. A final `/proc` scan found no process still working in my scratch directory, and the worktree's `git status` is clean. My scripts are `mut.py`, `mut2.py` and `kill.py` in `/tmp/claude-1000/s/660792527168/scratchpad/2026-12-23-installer-test-hidden-process/sec2`.

## Goal-Alignment Note

- **Answers the goal:** yes. It covers protection kept, wrong-reason pass or skip, and harm or leftovers.
- **Out of scope, left alone:** `install.sh`, the test runner, `docs/failure-patterns.md`.
- **For the merging agent:** neither finding needs another fix round. Finding 1 can be accepted as a disclosed limit.
