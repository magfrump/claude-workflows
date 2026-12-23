# Security Review — T92 isolation, `fix/installer-test-hidden-process`

**Scope:** `git diff main...HEAD` (`test/install-host.bats`, the research doc and the fact-check report)
**Date:** 2026-12-23
**Based on:** docs/reviews/code-fact-check-report-2026-12-23-installer-test-hidden-process.md (at 9eb17b46, one commit before the reviewed one)
**User goal:** a review of this branch before it lands.
Commit: 9d0ab767

**Summary**
- **Protection:** T92 still catches the two important ways to break the installer's unreadable-cwd rule. It loses one narrower check (finding 3).
- **Wrong reason:** I found no wrong-reason pass on the current installer. T92 can skip for a wrong reason (finding 1), and it can fail because of another session's command line (finding 2).
- **Harm to other sessions:** I found none from the processes it starts.
- Three Low findings and one Informational. None shows a flaw in the installer.

## Trust Boundary Map

```
B1: [other same-uid processes: /proc/PID/cwd, cmdline]  → [procs_in_checkout / agent_gate]    → [installer refuses or goes ahead]
B2 (new): [T92's Landlock domain, kernel ptrace check]  → [readlink /proc/PID/cwd refused]    → [installer's "unknown" branch]
B3 (new): [Landlock helper exit code 77]                → [T92 skip decision]                 → [test gate counts T92 as ok]
B4 (moved): [T88/T91/T92 background processes]          → [start_bg / stop_bg, --pdeathsig]   → [machine-wide /proc other sessions scan]
B5: [installer output, with every unplaced command line] → [T92's substring assertions]       → [pass or fail, and the failure log]
```

```
S1: other processes' command lines  — runtime-mutable — UNTRUSTED for text matching (any session writes them);
                                                        not used by T92 as exec input
S2: Landlock syscall result, errno  — runtime         — trusted for "is the domain on"; NOT trusted for
                                                        "is Landlock absent", since any errno gives 77
S3: $S/bg-pid, $S/inside-pid        — runtime-mutable — trusted for kill and compare: private bats temp dir
S4: syscall numbers, attr, python body — code-constant — trusted (all sinks)
```

The installer reads other processes' state from `/proc`. The change moves the "cannot read" condition from a machine-wide process property into a domain around one installer. The main new trust step is B3: the test believes exit 77 means "this kernel has no Landlock".

## Findings

#### 1. Any failure to create the Landlock ruleset becomes a skip, including a broken helper

**Severity:** Low
**Location:** `test/install-host.bats:1651-1654`, `:1670`
**Boundary:** B3
**Move:** 3 (error path)
**Confidence:** High (executed)
**Legibility-target:** the author, and whoever later edits `in_landlock`
**Evidence:** `if fd < 0:` … `sys.exit(77)`, then `[ "$status" -ne 77 ] || skip "$output"`

- `landlock_create_ruleset` can fail for reasons other than "not offered". Examples are EINVAL from a wrong attribute and EMFILE.
- I changed the attribute in a scratch copy to an invalid bit (`1 << 62`). T92 reported `ok 1 … # skip no Landlock here: Invalid argument`, and bats exited 0.
- An honest slip in the helper would therefore switch off T92 under a green result. The message would also be false, because the kernel here does have Landlock.
- The research doc (`:138`) says "any other failure of the Landlock helper fails the test". That is not true for this call.
- It is Low because the helper is right today, the skip prints the errno, and T91 still covers the fully blind scan.

**Recommendation:** Exit 77 only for `ENOSYS` and `EOPNOTSUPP`, plus `EPERM` if a seccomp filter should count as "not offered". Exit 1 otherwise. Or correct the sentence at `:138`.

#### 2. Another session's command line can fail T92

**Severity:** Low
**Location:** `test/install-host.bats:1686`, also `:1685`; the same pattern was already in T91 at `:1636`
**Boundary:** B5
**Move:** 2 (implicit sanitization assumption)
**Confidence:** High (executed)
**Legibility-target:** the author, and anyone reading a red T92 during parallel work
**Evidence:** `[[ "$output" != *'BLESS-STUB'* ]]`

- Inside the domain every outside process is "unknown", so the installer prints the command line of every other process of this uid. My failing run listed 36.
- T92 then searches that whole text for `BLESS-STUB`. A grep, editor or agent shell in another session with that word on the first line of its command makes T92 fail, although the installer refused correctly.
- I proved it with a private marker instead of the real word, so no other session was affected. The control run passed. With one ordinary process carrying the marker in its arguments, T92 failed at that assertion.
- The old T92 listed only processes that were really unreadable, so this exposure is new to T92. It is a smaller form of the cross-session failure this branch removes.
- `:1685` has the same shape: `" <pid> "` can match inside another command's arguments. That is much less likely.
- It fails closed, so it costs a false red and never a false pass.

**Recommendation:** Match installer output only, not the listed processes. For example, assert that no line *starts* with `BLESS-STUB`, after checking how the stub prints it. Anchor the PID check to the start of a listed line. T91 deserves the same fix.

#### 3. T92 no longer catches an installer that decides ownership from a file a hidden process does not own

**Severity:** Low
**Location:** `test/install-host.bats:1666-1687`; `docs/working/research-2026-12-23-installer-test-hidden-process.md:82-84`
**Boundary:** B1, B2
**Move:** 11 (bypasses of a guardrail)
**Confidence:** Medium: the new test's miss was executed; that the old test would have caught it is inferred from kernel behaviour, because running it is barred
**Legibility-target:** the owner, who accepts this loss by merging
**Evidence:** "Both are facts about the kernel, not about the installer, so losing them is acceptable."

- For a truly hidden (non-dumpable) process, the kernel gives most files under `/proc/<pid>` to root. The `/proc/<pid>` directory itself keeps the user's id.
- The installer's filter is `[ -O "$d" ] || continue`. If someone changed it to `[ -O "$d/cmdline" ]`, the installer would silently skip exactly the hidden process Q-064 is about.
- I made that change in a scratch copy: T88, T91 and T92 all passed. A Landlock refusal does not change file ownership, so T92 cannot see it.
- Which path the installer tests is installer behaviour, so the doc's sentence is too strong.
- It is below Medium because the current installer uses the right path. A future edit is needed before anything is exposed.

**Recommendation:** Do not bring the hidden process back. Reword the doc, and either accept the loss explicitly or add a cheap check that the installer copy still contains `[ -O "$d" ] || continue`.

#### 4. On failure, T92 writes every same-uid command line to the test log

**Severity:** Informational
**Location:** `test/install-host.bats:1681` (`echo "$output"` after the installer run)
**Boundary:** B5
**Move:** 6 (follow the secrets)
**Confidence:** High for the mechanism; I did not look for a real secret
**Legibility-target:** the author
**Evidence:** `echo "$output"`

A failing T92 prints the first line of each other process's command line, so a token passed as an argument would land in a saved log. The same user can already read these through `/proc`, and T91 already does this. It matters only if a log is committed or shared.

**Recommendation:** No change needed. Do not paste a failing T91 or T92 log into a tracked file unread.

## Untested bypass candidates

- **A truly hidden process against the current installer.** Not run: the brief bars it.
- **A process that changes its cwd or hides between the scan and the install.** Outside this diff; T92 tests a static state.
- **Landlock present but blocked by a seccomp filter (EPERM).** By reading, T92 would skip. No such environment was available.

Installer changes I tested in a scratch copy:

| Change | T91 | T92 |
|---|---|---|
| Skip every process whose cwd cannot be read | fails | fails |
| Refuse only when no other process can be read | passes | **fails** |
| Test ownership on `cmdline` instead of the directory | passes | passes (finding 3) |

## Endorsement Claims

The unreadable-cwd check itself is not endorsed, because of the untested candidates above.

- **Claim:** At 9d0ab767, T92 fails when the installer skips every unreadable process, and when it refuses only if it can read no other process.
  **Location:** `test/install-host.bats:1666-1687`
  **Evidence:** executed
  **Verified:** both changed installers in a `git archive` copy; T92 failed at `[ "$status" -eq 1 ]` each time, and the unchanged installer passed.
  **Not verified:** the same changes with the installer run through a pty, as T93 does.
  **route: code-fact-check**
- **Claim:** A process inside such a Landlock domain keeps a cwd that an outside process of the same uid can read.
  **Location:** `test/install-host.bats:1159-1171` in the diff's `in_landlock`, now `:1647-1660`
  **Evidence:** executed
  **Verified:** 200 outside reads of a `sleep` in a domain built by `ll2.py` (same syscalls and attribute): 200 readable, 0 unreadable.
  **Not verified:** the short moment between entering the domain and the exec.
  **route: code-fact-check**
- **Claim:** Killing T92's test shell and its inner wrapper with SIGKILL leaves neither `sleep 300` running.
  **Location:** `test/install-host.bats:82-97`, `:1678-1679`
  **Evidence:** executed
  **Verified:** one run with the installer slowed by 6 s; both sleeps were alive before the kill and gone 2 s after.
  **Not verified:** a kill in the instant before `setpriv` sets the death signal. A survivor would end within 300 s and have a readable cwd.
  **route: code-fact-check**
- **Claim:** The PIDs that `stop_bg` and T92's wrapper signal are ones the same test recorded, not ones found by name.
  **Location:** `test/install-host.bats:93-97`, `:1678-1679`
  **Evidence:** read-static
  **Verified:** both bodies read whole; `$BG` comes from `$!`, and `$!` is used directly in the wrapper.
  **Not verified:** PID reuse if the sleep ends before `stop_bg` runs, for example after 300 s on a stalled machine.

## Primitive sweep

Primitive: process exec and kill in the changed code

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `start_bg`: `exec setpriv … sleep 300` | S4, `$1` a test path | quoted `cd "$1"` | cleared: fixed command |
| `stop_bg`: `kill "$(cat "$S/bg-pid")"` | S3 | file must exist | cleared: own recorded PID |
| `in_landlock`: `python3 -c '…' "$@"`, `os.execvp` | S4 | static body, argv passed separately | cleared: matches record 018 |
| T92: `bash -c '…' "$S/inside-pid" env …` | S3, S4 | static body, values as `$0` and `"$@"` | cleared |
| T92 wrapper: `kill "$!"` | S3 | own child | cleared |

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---|---|---|---|---|
| 1 | Any ruleset failure becomes a skip | Low | B3 | `test/install-host.bats:1651-1654`, `:1670` | High |
| 2 | Another session's command line can fail T92 | Low | B5 | `test/install-host.bats:1686` | High |
| 3 | Ownership-path regression no longer caught | Low | B1, B2 | `test/install-host.bats:1666-1687` | Medium |
| 4 | Failing T92 logs all command lines | Informational | B5 | `test/install-host.bats:1681` | High |

## Overall Assessment

The design is sound: the restriction sits on the reader, so other sessions see only ordinary processes. All findings can be fixed in place. Finding 1 matters most, because it is the one way T92 can go quiet while the gate stays green. Finding 2 is worth fixing in the same edit, because it leaves a small version of the problem this branch exists to remove. I found nothing above Low within the code paths read. The endorsement claims marked for routing still await the fact-checker's verdict.

**Not run:** the whole test file, the old T92, and any process with a hidden cwd. The last `ps` checks after my probes showed none of my processes left, and `git status` in the worktree is clean. My scratch copy and logs are in `/tmp/claude-1000/s/660792527168/scratchpad/2026-12-23-installer-test-hidden-process/sec1`.

## Goal-Alignment Note

- **Answers the goal:** yes. It covers all three questions asked: protection kept, wrong-reason pass or skip, and harm to other sessions.
- **Out of scope, left alone:** `install.sh`, the test runner and `docs/failure-patterns.md`. T91's copy of finding 2 predates this branch.
- **For the merging agent:** nothing here has to block landing by severity. Findings 1 and 2 are small edits to the test; finding 3 needs at least a wording fix in the research doc.
