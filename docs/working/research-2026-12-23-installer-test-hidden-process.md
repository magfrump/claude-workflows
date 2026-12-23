# Research: one installer test made the others fail

**T92 no longer makes any other installer test fail.** It used to start a process that hid its working directory from everyone. Now the process is an ordinary one, and only T92's own installer is kept from reading it. Only `test/install-host.bats` changed.

- **Goal**: Stop T92 of `test/install-host.bats` from making every other installer test that runs beside it fail.
- **Problem framing**: T92 creates machine-wide state that the installer rightly refuses over. Considered and discarded: "the installer refuses too much"; refusing a process it cannot place is the owner's decision (Q-064, which asked what to do with an unreadable working directory).
- **Project state**: this branch delivers the isolated T92 · standalone · not blocked (cite: fix/installer-test-hidden-process)
- **Task status**: complete

## 1. Reproduction

Reproduction: a script that starts one process with a hidden working directory (`prctl(PR_SET_DUMPABLE, 0)`, the old T92's own trick) and, while it lives, runs `bats --jobs 8 -f '^T(30|84|93|94|101) ' test/install-host.bats`. With the old file, all five failed: [observed]

```
not ok 1 T30 ...   `chmod a-w "$CLAUDE_HOME_DIR/scripts"' failed
not ok 2 T84 ...   `[[ "$output" == *'hook.pwn.command'* ]]' failed
not ok 3 T93 ...   `[[ "$output" == *'settings.json: the hooks/wiring.json merge this install applies'*... ]]' failed
not ok 4 T94 ...   `[[ "$output" == *'Nothing to install into'* ]]' failed
not ok 5 T101 ...  `[ "$(jq -c '[.hooks.PreToolUse[].hooks[].command]' ...)" = ... ]' failed
```

**Do not rerun it beside other builds.** Its process is refused by every installer test on the machine while it lives. This build's runs of it, and of the old file, failed tests in three of the dev cycle's runs on main (section 3).

## 2. Why it also happened inside one run

`scripts/run-tests.sh` runs whole files side by side, and the tests of one file one after another. The failing runs called `bats --jobs 8` or `--jobs 4` directly, which also runs the tests **within** a file side by side. T92 then runs at the same time as its neighbours, so T93 and T94 failed in all three of those runs. [observed: the commands are in the transcripts of the reviewers that ran them; the link to T93 and T94 is inferred]

The hidden process lived about 0.3 s in a serial run. [observed, sampled every 0.1 s or so]

## 3. Each test against the cause

| Test | Log names the hidden process | Fails at the same assertion in the reproduction |
|---|---|---|
| T84, T101 | yes | yes |
| T30, T93, T94 | no: the log does not show the refused install's output | yes |

No test was found to fail for another reason. For T30, T93 and T94 that rests on the reproduction, on the timing in section 2, and on no failure in eight full runs after the change. The old logs alone cannot prove it.

The cycle's later logs, all from while this build ran the old test:

- T52 failed in the full health check at 331c608e, and names this build's process.
- T93, T94, T95 and T100 to T105 failed in its first rerun. The log names this build's process for all but T93 and T94, which printed nothing.
- T93 failed alone in the second rerun. Both its own T92 and this build's were running in that minute; its log shows no output.

T93 and T94 now print the installer's output before their first check, so a later failure will say why.

T93 also has one earlier unexplained failure (`docs/working/research-2026-12-23-clock-step-tests.md`, section 5). This cause fits it, but no log of it was found.

## 4. The design choice

Divergent design, in short form. Prior pruning grep: no matches found for [lock, isolat, prctl] about tests.

**Hard constraints**

- H-a: no installer test fails because T92 runs. success: with T92 running, the installer tests in `test/install-host.bats` and in `test/cc-isolated-functions.bats` all pass.
- H-b: the unmodified installer refuses and names a process whose working directory it cannot read. success: T92 fails when `install.sh` is changed to skip such a process.
- H-c: it works in the sandbox without extra rights (repo H3). success: T92 passes, not skips, here.
- H-d: no other test's process check is turned off or filtered. success: the diff touches no other test's check.

Soft: little added time; nothing left behind; small (repo S8); as close to the kernel's real refusal as possible.

| # | Option | H-a | H-b | H-c | H-d | Verdict |
|---|---|---|---|---|---|---|
| 1 | Do nothing, rerun on failure | ✗ | ✓ | ✓ | ✓ | out |
| 2 | A lock: other tests share it, T92 takes it alone | ✗ | ✓ | ✓ | ✓ | out: `cc-isolated-functions.bats` also runs the installer and is outside this build's paths. T92 could also wait long behind several runs |
| 3 | A process namespace for T92 | ✗ | ✓ | ✗ | ✓ | out: the sandbox refuses namespaces, and the outer `/proc` still lists the process |
| 4 | A namespace for every other test | ~ | ✓ | ✗ | ✓ | out |
| 5 | A second user id for the hidden process | ✓ | ✗ | ✗ | ✓ | out: needs root, and the installer skips other users |
| 6 | Hide the process only while the installer reads it | ~ | ✓ | ✓ | ✓ | out: shorter window, not none |
| 7 | A `readlink` stub in T92 that fails for one PID | ✓ | ✓ | ✓ | ✓ | survives |
| 8 | Run T92's installer in a Landlock domain | ✓ | ✓ | ✓ | ✓ | **chosen** |
| 9 | Delete T92; T91 covers an edited copy | ✓ | ✗ | ✓ | ✓ | out |
| 10 | Other tests retry when refused | ~ | ✓ | ✓ | ✗ | out |

Landlock is a Linux feature that lets a process restrict itself without any rights. A process in a Landlock domain may not inspect processes outside it, so its read of `/proc/<pid>/cwd` fails. Nobody else is affected.

**8 dominates 7**, so no question goes to the owner: both use the unmodified installer and leak nothing, but in 8 the refusal comes from the kernel. Its cost is that T92 skips, with the error, on a kernel without Landlock. If it holds, no installer test log names a process started by T92 again; one that does is counter-evidence.

**What T92 no longer shows**

- That `prctl(PR_SET_DUMPABLE, 0)` makes a process's working directory unreadable to its own user. That is documented kernel behaviour, and the old T92 passed here today.
- That such a process's `/proc` directory still belongs to the user, which the installer needs in order not to skip it. This too was true today, and no test watches it now.
- That one unreadable process is refused when all others can be read. In the domain none outside can be read, as in T91, so T92 checks that its own process is named.

This is acceptable because all three are facts about the kernel or about which processes are readable. The installer's own rule, refuse and name what it cannot read, is still tested with a real refusal.

## 5. Results

| Check | Result |
|---|---|
| T92 over and over, with 15 installer tests beside it in another run | 12 and 45 passes, no failure |
| The whole file twice at once at `--jobs 8`, four rounds, load 21 to 27 | 840 passes, no failure, no skip |
| A watcher for hidden processes during those rounds | saw none |
| `install.sh` changed to skip an unreadable process; to leave it out of the list; to drop its command line | T92 fails each time |
| T92 where the Landlock call does not exist | skips: "no Landlock here: Function not implemented" |

All [observed].

**Stopping processes.** T88, T91 and T92 each start one `sleep 300` through a shared helper, `start_bg`. It is stopped by its PID when the test ends, fails or is interrupted. If the test's shell is killed outright, the kernel stops it (`setpriv --pdeathsig`). Tried on T88 and T92 with TERM to bats, TERM and INT to the group, and KILL to the test: nothing was left. Before the helper, TERM to bats alone and KILL left the process running. [observed]

**Time**

| | Before | After |
|---|---|---|
| Whole file, one test at a time (sum of bats' own times) | 259 s and 254 s, two runs side by side | 280 s |
| 1-minute load at the start and end of those runs | about 10 and 11 | 9 and 11, up to 18 between |
| T88, T91 and T92 together, from those runs | 2.7 s and 3.0 s | 1.7 s |
| Whole file at `--jobs 8` | 58 s, alone, load 9 | 70 to 80 s, two at once, load 21 to 27 |

The machine was busy throughout, so the whole-file rows show load more than the change. Only the three tests in the third row do different work now, and they got no slower. T93 and T94 each gained one `echo`. [observed]

## 6. The same leak elsewhere

Searched `test/` for `prctl`, `dumpable`, `ssh-agent`, `setsid`, `nohup` and long sleeps. **No other test starts a process the installer's check would refuse in another test.** T88's helper works inside its own throwaway checkout, and T91's is readable by everyone else.

Tests in `test/cc-isolated-functions.bats` that run the installer were also at risk from the old T92: at least the five tried failed when their view of other processes was blocked. They needed no edit.

## What exists

- `procs_in_checkout` in `devcontainer-config/install.sh` lists every process of this user under `/proc`, and tags one `unknown` when its working directory cannot be read. `agent_gate` refuses on any.
- `agent_gate` runs at startup and again after each prompt, so an installer test is exposed for its whole length.

## Invariants

- `install.sh` is unchanged. [observed]
- Every other test runs the real process check. [observed]

## Prior art

- T91 makes every working directory unreadable by editing the copy of the installer.
- `setpriv` and `script` both come from util-linux, which the file already needs.

## Plan

One commit: the helper, T92, and the two added `echo` lines. Failures to prevent: a T92 that passes for the wrong reason (the three changed installers above); a silent skip (it prints the error, and any other failure of the Landlock helper fails the test); a process left behind (the interrupt runs above).

## Gotchas

- Failure-pattern grep: FP-174 (`grep -inE 'parallel|/proc|hidden|dumpable|leak' docs/failure-patterns.md`)
  - FP-174 is a gate that flaked because it looked at a directory other processes share. Here the shared thing is `/proc`, and the test was at fault, not the gate.
- Failure-pattern skip: the fix earns an entry, but this brief may not edit that file; the entry is drafted under "For the dev cycle".
- `bats --jobs N` without `--no-parallelize-within-files` runs the tests of one file side by side. The override log foresaw this flake on 2026-09-28 (branch `review/q086`, finding C5).

## Files read

Last verified: 2026-12-23

- devcontainer-config/install.sh
- test/install-host.bats
- test/cc-isolated-functions.bats
- scripts/run-tests.sh
- scripts/confine-tests.sh
- docs/failure-patterns.md
- docs/working/research-2026-12-23-clock-step-tests.md

## For the dev cycle

1. **The roadmap item "find out why five installer tests fail only in parallel runs" can close.**
2. **Checkouts without this change still leak.** Until open branches merge main, their T92 can fail installer tests in any run on this machine. A log that names `t92-hidden` is that.
3. **A failure-pattern entry to add**, with the next free number:

```
- **FP-NNN** 2026-12-23 symptom:installer-tests-refused-only-in-parallel-runs-over-a-process-another-test-hid-from-every-reader-of-the-uid cause:race-condition fix:remove-the-path ref:docs/working/research-2026-12-23-installer-test-hidden-process.md
```

   Both category words are already in that file's lists.
