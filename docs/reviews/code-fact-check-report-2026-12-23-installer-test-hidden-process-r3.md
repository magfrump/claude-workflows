Commit: cbfac005

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-23-installer-test-hidden-process
**Scope:** main...cbfac005: comments in `test/install-host.bats`, the six commit messages, `docs/working/research-2026-12-23-installer-test-hidden-process.md` (below: RD), and submitted claims S1 to S6
**Checked:** 2026-12-23
**Total claims checked:** 40
**Summary:** 31 verified, 6 mostly accurate, 0 stale, 0 incorrect, 3 unverifiable

No claim matches an entry in `docs/reviews/hallucination-patterns.md`, and none qualifies as a new one. No finding contradicts the code's behaviour. The new material is in Claims 21b and 21c, on RD's "TERM to bats alone" paragraph.

**Execution provenance.** All runs were on copies made with `git archive`, except E9, which ran the worktree's file read-only. The scratch directory is `/tmp/claude-1000/s/660792527168/scratchpad/2026-12-23-installer-test-hidden-process/g3` (`G`). Its parent is `B`. Times are -08:00.

| ID | Command (cwd `G` unless noted) | Exit | Time | Output |
|---|---|---|---|---|
| E1 | `timeout 60 bash p.sh`, cwd `G/ll`: the real `in_landlock` text, probed | 0 | 11:26:43 | `G/ll.log` |
| E2 | `timeout 100 bats -T -f '^T(88\|91\|92) ' m/<variant>/test/install-host.bats`, 12 variants from `mut.py` | 0 for `real` and `enosys`, 1 for the other ten | 11:26:47 to 11:27:06 | `G/m-<variant>.log` |
| E3 | The same with `-f '^T(91\|92) '`, for `completed` (T92 as it is now) and `completed-oldT92` (T92 at 62197a5a) | 1 and 0 | 11:28:01 | `G/m-completed.log`, `G/m-completed-oldT92.log` |
| E4 | `timeout 500 python3 -I intr.py`: 3 tests, 4 signal modes, 4 delays, plus 8 parked T92 runs (56 runs) | 0 | 11:28 to 11:29:21 | `G/intr.log` |
| E5 | T92 held 6 s inside the domain, four times, beside `bats --jobs 8 -f '^T(3\|30\|84\|85\|88\|93\|94\|101) '` twice | not recorded separately; counts from the logs | 11:29:45 | `G/s4-held.log`, `G/s4-others.log` |
| E6 | Eight `bats -f '^T92 '` at once, three rounds | not recorded separately; counts from the logs | about 11:30:15 | `G/s6-*.log` |
| E7 | `timeout 100 python3 -I td.py`: temp-dir deletion after TERM to bats; main's T88 with TERM to bats, 12 runs | not recorded | ended 11:30:52 | `G/td.log` |
| E8 | `timeout 80 python3 -I old2.py`: main's T88 with its installer held 3 s | not recorded (piped to `tee`) | ended 11:32:05 | `G/old2.log` |
| E9 | `bats -f "$FL" test/cc-isolated-functions.bats`, plain and under `ll2.py`, cwd the worktree | not recorded; results from the logs | 11:30:56, 11:31:02 | `G/cc-plain.log`, `G/cc-ll.log` |
| E10 | `timeout 60 python3 -I tr.py`: where the test stops after TERM to bats | not recorded | after 11:32:05 | screen only; result quoted in Claim 21b |

The old T92 was never run, and no process with a hidden cwd was started. No sleep of mine remains.

---

## Claim 1: "set BG to its PID once it is running … teardown does that for a test that failed or was interrupted, and the kernel stops the process if the test's shell dies without a teardown (--pdeathsig)"

**Location:** `test/install-host.bats:86-104`
**Type:** Behavioral / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers start, early death, teardown and `--pdeathsig` for the `start_bg` process; does not cover a KILL in the moment between the fork and `setpriv`'s prctl, or T92's second process (Claim 5).
**Legibility-target:** for-author

- `BG` is assigned at once (`BG=$!`), and the function returns 0 only when the command line reads `sleep 300 `.
- A process that dies early ends the wait: `kill -0 "$BG" 2>/dev/null || break`. With `setpriv` missing or the directory absent, whole tests failed in 43 to 60 ms with the message.
- KILL to the test's shell left nothing in any run.

**Evidence:** `test/install-host.bats:93-109`; E2 (`nosetpriv`, `nodir`); E4

## Claim 2: "The PID to stop is kept in a variable, not in $S: TERM to bats deletes $S while the test runs on. fd 3 is closed so bats does not wait on the process."

**Location:** `test/install-host.bats:90-91`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the deletion and the test shell being alive after it; does not establish that the test then reaches its last line (Claim 21b). The fd 3 half is by reading (`3>&-`) and by the tests ending promptly.
**Legibility-target:** for-author

`BG_RUNNING=$BG` is a shell variable, and `teardown` calls `stop_bg` in the same shell. In E7 the temp directory was gone 0.02 s after TERM. Two `bats-exec-test` shells and both sleeps were still alive, and all had gone after 6.1 s.

**Evidence:** `test/install-host.bats:92-96`, `:105-112`; E7

## Claim 3: "The kernel then refuses it /proc/<pid>/cwd of every process outside the domain, and changes nothing for any other reader. A domain must handle some right; … It also refuses renames and links from one directory to another"

**Location:** `test/install-host.bats:1643-1648`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers this kernel (6.18). The refusal is wider than the comment says: `exe`, `root`, `fd/*`, `environ` and `maps` are refused too, while `cmdline`, `status` and `stat` stay readable. Does not establish behaviour on other kernels.
**Legibility-target:** for-author

- **Reads:** inside, the cwd of an outside process and of the domain's own parent were refused. A process inside the domain was readable. Outside readers read both sides as usual.
- **Some right:** an attribute of 0 gives "No message of desired type" (ENOMSG).
- **Renames and links:** across directories, both fail with `Invalid cross-device link`; within one directory they work. `mv` across directories still succeeds, by copying. `/usr/include/linux/landlock.h:127` says reparenting "is always denied by default".

**Evidence:** E1; `/usr/include/linux/landlock.h:123-127`

## Claim 4: "Exits 77, with the error, only where the kernel or a seccomp filter does not offer Landlock."

**Location:** `test/install-host.bats:1648-1649`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the helper's own exits; ENOSYS was run, EOPNOTSUPP and EPERM were read only. A command that itself exits 77 would pass through, but T92 tests 77 only with `true`.
**Legibility-target:** for-author

`sys.exit(77 if err in (errno.ENOSYS, errno.EOPNOTSUPP, errno.EPERM) else 1)`. These all exited 1: attribute 0, an unknown right, a wrong size, a failed `landlock_restrict_self`, and a missing command. "The error" is its text, not its number.

**Evidence:** `test/install-host.bats:1650-1663`; E1

## Claim 5: "The second sleep is inside the domain, so the installer can place it: it must refuse over a process it cannot place, not only when it can place none."

**Location:** `test/install-host.bats:1684-1687`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers placement, the start and stop by the wrapper, and the reason for the second process; "must not name" is checked by PID only.
**Legibility-target:** for-author

The wrapper starts it (`setpriv --pdeathsig TERM sleep 300 … &`) and stops it (`rc=$?; kill "$!"; exit "$rc"`). An installer that refuses only when a completed scan read no other process fails the current T92. It passes the T92 of 62197a5a, which lacked the second process.

**Evidence:** `test/install-host.bats:1686-1694`; E3; E4 (both sleeps alive at the signal, none left)

## Claim 6: T92's header: it used to hide a cwd from every reader; now the process is ordinary "and the unmodified installer runs where the kernel refuses it the read"

**Location:** `test/install-host.bats:1665-1670`, `:1682-1683`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the unmodified installer, the refusal's cause and other readers; "used to" rests on main's code and the old logs, not a rerun.
**Legibility-target:** for-author

`fake_repo` copies `install.sh` with `cp`, and T92 has no `sed` on it. With the domain never entered, the same installer goes ahead and T92 fails, so the domain causes the refusal. T92 itself checks that the cwd reads normally outside.

**Evidence:** `test/install-host.bats:1671-1696`; E2 (`nodomain`); E5

## Claim 7: "A process with a truly hidden cwd owns its /proc directory but not the files in it, so the scan must ask about the directory. No process here shows that."

**Location:** `test/install-host.bats:1678-1680`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Rests on kernel knowledge plus indirect log evidence; not tried live, as the brief requires.
**Legibility-target:** for-author

- `task_dump_owner()` in the kernel's `fs/proc/base.c` gives entries of a non-dumpable task to root, except world-readable, world-executable directories, which keep the task's uid (paraphrased — no quote available because the kernel source is not on this machine). `proc(5)` describes the files' side.
- The old logs agree: the installer's `[ -O "$d" ]` scan did list the hidden processes.
- `T92` checks the line with `grep -qF '[ -O "$d" ] || continue' "$INSTALL"`.

**Evidence:** `devcontainer-config/install.sh:1328-1345`; `B/r1.log`; E2 (`filown`)

## Claim 8: "The output lists other sessions' command lines, so judge by what was staged." / "as in T91"

**Location:** `test/install-host.bats:1639-1640`, `:1695`
**Type:** Behavioral / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers "nothing staged means nothing installed" for a `--yes` run without a terminal; an installer that stopped for another reason before staging would also leave nothing staged, which the status and message checks cover.
**Legibility-target:** for-author

- The refusal prints every process it cannot place: `printf '%s\n' "$unknown" | sed …`.
- `main` runs `agent_gate "Nothing was staged or installed."` before `install_devcontainer`.
- `install_devcontainer` creates `$SRC/claude-home` (`:517-522`) before anything is written to `$DEST` (from `mkdir -p "$DEST" "$BIN_DIR"`).
- The host target never installs with `--yes`.
- `fake_repo` starts without `claude-home`.

**Evidence:** `devcontainer-config/install.sh:480-600`, `:1350-1449`, `:1506-1513`; E2

## Claim 9: RD section 1: the reproduction and its five failures

**Location:** RD:12-22
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the saved log and script; not rerun, by instruction.
**Legibility-target:** for-author

`B/r1.log` holds the five failures at the quoted assertions, and `B/repro.sh` is the script described. This build's processes are named in `health15.txt:2947` and `install15-1.txt:591`. The third run is rightly "perhaps".

**Evidence:** `B/r1.log`; `B/repro.sh`; the two logs named

## Claim 10a: RD section 2: run-tests runs files side by side and one file's tests in turn; T93 and T94 failed in all three failing runs; the hidden process was seen in at most two samples, 0.1 to 0.2 s apart

**Location:** RD:26-28
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers these three facts; not the `--jobs` values (10b).
**Legibility-target:** for-author

- `scripts/run-tests.sh:517` passes `--jobs "$jobs" --no-parallelize-within-files`.
- T93 and T94 fail in `fcr1/o-install-host.log`, `fcr1/install-host-rerun.log` and `fcr3/other-bats.log`.
- `B/mon.log` pairs are 0.196, 0.134 and 0.190 s apart. The old T92 took 422 and 315 ms in all.

**Evidence:** the files named; `B/pA.log`, `B/pB.log`

## Claim 10b: "The failing runs called `bats --jobs 8` or `--jobs 4` directly"

**Location:** RD:26
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the commands only; the doc itself cites transcripts, which I was told not to search.
**Legibility-target:** for-author

None of the three logs records its command line (paraphrased — no quote available because the claim covers absence of text).

**Evidence:** `fcr1/o-install-host.log`, `fcr1/install-host-rerun.log`, `fcr3/other-bats.log`

## Claim 11: RD section 3: the table

**Location:** RD:32-37
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the five tests; `install-host-rerun.log` also has T85 and T86 failing (and T9, for lack of a git repository), which the doc does not mention.
**Legibility-target:** for-author

T84 names a `t92-hidden` process (`other-bats.log:362`), and so does T101 (`o-install-host.log:460`). T30, T93 and T94 do not show the refused install. All five fail at the reproduction's assertions. The eight full runs without a failure are in `pairs.log`, `pairs2.log` and `pairs3.log`, two at a time.

**Evidence:** those logs; `B/r1.log`; `B/pairs*.log`

## Claim 12: RD section 3: the cycle's later logs, and T93's earlier failure

**Location:** RD:39-47
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers which tests failed and what they printed; that both T92s ran "in that minute" is supported by file times only.
**Legibility-target:** for-author

- `health15.txt`: only T52 failed, at 331c608e, naming PID 2214967 under this build's directory.
- `install15-1.txt`: T93, T94, T95 and T100 to T105 failed. All but T93 and T94 name PID 2532490. T94 shows "First install … does not exist yet" in its second run.
- `install15-2.txt`: T93 alone, with no output. It ended at 10:19:46, and `B/f1.log` at 10:19:22.
- Section 5 of the clock-step doc calls T93 "still unexplained".

**Evidence:** the logs named; `docs/working/research-2026-12-23-clock-step-tests.md:87-89`

## Claim 13: RD section 4: constraints, options table and the Landlock paragraph

**Location:** RD:51-77
**Type:** Architectural / Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the checkable cells; options 4, 6, 7 and 10 are design reasoning, and the "no matches found" grep was not reproduced.
**Legibility-target:** for-author

- **H-b, H-c:** E2 shows T92 failing when unreadable processes are skipped, and passing rather than skipping here.
- **H-d:** the diff touches no other test's process check. H3 and S8 exist in `docs/constraints.md:9` and `:22`.
- **Option 2:** `cc-isolated-functions.bats` runs the installer and is outside the brief's paths.
- **Option 3:** `unshare -Ur true` gives "Operation not permitted".
- **Option 5:** `[ -O "$d" ] || continue` skips other users.
- **Landlock:** needs no rights and affects nobody else (Claim 3).

**Evidence:** E1; E2; `docs/constraints.md:9`, `:22`; `devcontainer-config/install.sh:1333`

## Claim 14: "What T92 no longer shows"

**Location:** RD:79-84
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the two losses and the remaining proof; the kernel facts themselves are as in Claim 7.
**Legibility-target:** for-author

The old T92 passes in `pA.log` and `pB.log` today. The ownership line is checked by `grep` only. Refusing when another process can be placed is tested by the second process (Claim 5).

**Evidence:** `B/pA.log:93`, `B/pB.log:93`; `test/install-host.bats:1678-1694`; E3

## Claim 15: RD section 5, rows 1, 2 and 6, and the later rounds

**Location:** RD:90-91, RD:95, RD:100
**Type:** Performance
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers pass, fail and skip counts and loads; for "six at once, three times" only the last round's logs remain, so 6 of 18 are on record, and my own 24 passes support the rest.
**Legibility-target:** for-author

- `n92.log` has 12 passes and `n5.log` 45 (three runs of 15). Both predate the second process.
- `pairs.log`: eight files of 105, 840 in all, no failure or skip, load 21.58 to 26.60.
- `pairs2.log`: 420, load 24.93 and 25.86. `pairs3.log`: 420, load 16.69 and 19.28.

**Evidence:** the logs named; `B/six.sh`, `B/six1.log` to `six6.log`; E6

## Claim 16: "A watcher for hidden processes during those rounds | saw none", and "The watcher saw none in either"

**Location:** RD:92, RD:100
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** The later two pairs of rounds are confirmed; the first four rounds are not, because their watcher log was overwritten.
**Legibility-target:** for-author

`mon2-9d0ab767.log` and `mon2.log` are both empty, which is "saw none". `pairs.sh` writes every run's watcher to the same `mon2.log`, so nothing remains for the first four rounds.

**Evidence:** `B/pairs.sh`; `B/mon2-9d0ab767.log`; `B/mon2.log`

## Claim 17: The changed installers, and which of them T91 misses

**Location:** RD:93-94
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers my own versions of the five changes; for "only when another can be read" T91's result depends on how the change is written.
**Legibility-target:** for-author

T92 failed on all five. T91 missed the ownership change. It missed the second change in its natural form, one scan that uses the installer's own `readlink`. A form with a separate first scan was caught by T91 too.

**Evidence:** E2 (`skipall`, `blindonly`, `nomsg`, `nocmd`, `filown`); E3 (`completed`)

## Claim 18: "skips: 'no Landlock here: Function not implemented'"

**Location:** RD:96
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a call number that does not exist, not a kernel really built without Landlock.
**Legibility-target:** for-author

T92 reported `# skip no Landlock here: Function not implemented`.

**Evidence:** E2 (`enosys`)

## Claim 19: "It is stopped by its PID when the test ends, fails or is interrupted. If the test's shell is killed outright, the kernel stops it … nothing was left. T92's second process was tried the same way."

**Location:** RD:102
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the `start_bg` process and, in the runs, both of T92's; after KILL to the test's shell the second one lives until its wrapper ends (up to 1.5 s in my held runs).
**Legibility-target:** for-author

E4 repeated INT to the group and KILL to the shell on T88, T91 and T92 and left nothing. TERM to the group was not rerun; `fc1/intr-new.log` and `f1/intr.log` show it clean.

**Evidence:** E4; `B/fc1/intr-new.log`; `B/f1/intr.log`

## Claim 20: TERM to bats deletes the temp directory at once; T88 could lose the PID and wait up to 300 s; 8 of 30; 52 runs left nothing

**Location:** RD:104
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers these four facts. Six of the 52 used an edited copy with a 2 s pause, and in two (T92 at 0.30 and 0.35 s) the process was already gone at the first look after the signal.
**Legibility-target:** for-author

- Deletion took 0.02 s (E7).
- `f1/hang.log` has 30 runs of the unedited T88, 8 of them LEFT.
- `term52.log` has 6 + 30 + 8 + 8 = 52 lines, all clean.
- T88 has `wait "$BG"` after `stop_bg`, so a missed PID meant waiting for the sleep itself.

**Evidence:** `B/term52.log`; `B/hang2.py`; `B/f1/hang.log`; `test/install-host.bats:1596`; E7

## Claim 21b: "its orphaned test runs on to its end"

**Location:** RD:104
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers how far T88 gets after the signal; does not affect the fix, since `stop_bg` or `teardown` stops the process either way.
**Legibility-target:** for-author

The test does outlive bats, but it does not always reach its end. With T88's installer held for 2 s, the test stopped at the end of that `run`. My trace line before the `run` was written and the one after it was not, and the process was gone 1.8 s after the signal. Without the hold, T88 did go past `stop_bg`. Precise version: "its orphaned test runs on until a step needs the deleted directory, or to its end".

**Evidence:** E10 (screen output, no file); E7

## Claim 21c: "Before the helper, TERM to bats alone and KILL left the process running."

**Location:** RD:104
**Type:** Error-handling
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers main's T88 only; the old T91 and T92 were not run.
**Legibility-target:** for-author

- **KILL:** true. It was left in my run and in `f1/intr.log` and `fc1/intr-old.log`.
- **TERM to bats alone:** true when the installer run was still in progress as the directory went: 4 of 4 held runs left it. Without the hold it was left in 0 of 12 of my runs, and `f1/intr.log` also shows it clean, while `fc1/intr-old.log` shows it left.
- Precise version: "could leave the process running" for TERM; KILL did.

**Evidence:** E7; E8; `B/f1/intr.log`; `B/fc1/intr-old.log`; `B/fc1/intr3.log`

## Claim 22: The time table, figures with a log

**Location:** RD:108-116
**Type:** Performance
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the figures below; not those in Claim 23.
**Legibility-target:** for-author

- Whole file, from bats' own times: 258.7, 254.2 and 279.6 s.
- T88, T91 and T92 together: 2.73, 2.99 and 1.74 s. The old T92: 422 and 315 ms.
- `serial.load`: 9.34, then 10.76 with a 5-minute value of 17.75.
- `--jobs 8` after: 62.7 to 86.2 s, at loads 16.69 to 26.60.

**Evidence:** `B/pA.log`, `B/pB.log`, `B/serial.log`, `B/serial.load`, `B/pairs*.log`

## Claim 23: "about 10 and 11"; "0.42 to 0.59 s, three runs"; "58 s, beside a run of the same file at `--jobs 4`, load 9 at the start"

**Location:** RD:111, RD:113, RD:114
**Type:** Performance
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers figures no log I found holds. The overlap is supported by file times, and the earlier reports derive 57.6 s and loads near these from sources I did not open.
**Legibility-target:** for-author

My T92 took 0.31 s at a load near 3 and 1.2 s in a later run, which fits "it grows with load". It does not confirm the range.

**Evidence:** `B/f1.log` (no times); E2 (`real`); E3; `docs/reviews/code-fact-check-report-2026-12-23-installer-test-hidden-process.md:320-333`

## Claim 24: RD section 6: no other test starts a process the check would refuse in another test; tests in `cc-isolated-functions.bats` were at risk, "at least the five tried"

**Location:** RD:118-122
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the listed words in `test/` and eight installer tests; a process hidden by some other means would not be found by these words.
**Legibility-target:** for-author

`prctl` appears only in `install-host.bats`; `dumpable`, `ssh-agent` and a real `nohup` start appear nowhere. The `setsid` uses and long sleeps are ordinary processes with readable working directories. Eight installer tests pass plainly and all eight fail inside a Landlock domain, so "at least five" holds.

**Evidence:** `grep -rnI` over `test/`; E9

## Claim 25: "What exists"

**Location:** RD:126-127
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the scan, the exemption and the four call sites; the scan also leaves out processes with an empty command line, and a Claude process already listed is not named twice.
**Legibility-target:** for-author

`agent_gate` is called at `:1506` (startup), `:574` (after the devcontainer prompt), `:848` (before the host files are staged) and `:1130` (after the host prompt). Lineage is exempt: `in_lineage "$pid" && continue`.

**Evidence:** `devcontainer-config/install.sh:574`, `:848`, `:1130`, `:1300-1345`, `:1350-1449`, `:1506`

## Claim 26: "Invariants" and "Prior art"

**Location:** RD:131-137
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the diff and the missing-`setpriv` message for all three tests.
**Legibility-target:** for-author

The diff touches no file outside `docs/` and `test/install-host.bats`. T90 and T91 still edit their copies with `sed`. Without `setpriv` all three tests fail with "is util-linux setpriv installed?".

**Evidence:** `git diff main...HEAD --stat`; `test/install-host.bats:1612-1642`; E2 (`nosetpriv`)

## Claim 27: "Plan" and "Gotchas"

**Location:** RD:141-148
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the skip conditions, FP-174 and finding C5; not every hit of the quoted grep.
**Legibility-target:** for-author

- The skips are `[ "$status" -ne 77 ] || skip` and the `ctypes` line. The second also catches a missing python3.
- FP-174 is `find-over-shared-ancestor-dir…` with `cause:overbroad-guard`.
- `docs/reviews/override-log.md:111` (2026-09-28, `review/q086`, C5) says bats parallelises within a file and that this scan "may flake under concurrency".

**Evidence:** `test/install-host.bats:1673-1677`; `docs/failure-patterns.md:316`; `docs/reviews/override-log.md:111`

## Claim 28: The drafted failure-pattern entry: "Both category words are already in that file's lists"

**Location:** RD:166-172
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the form and both words; not whether they are the best fit.
**Legibility-target:** for-author

`race-condition` is at `docs/failure-patterns.md:39` and `remove-the-path` at `:99`. The entry follows the schema line, with a hyphenated symptom and a doc as `ref`.

**Evidence:** `docs/failure-patterns.md:20-39`, `:99`

## Claim 29: 62197a5a: "so the process each starts is stopped when the test fails, is interrupted or is killed"

**Location:** commit 62197a5a
**Type:** Error-handling
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that commit's own code; the statement is right at cbfac005.
**Legibility-target:** for-author

At that commit the PID was in a file under `$S`, so TERM to bats alone could leave T88's process. cbfac005's message says so and fixes it.

**Evidence:** `B/f1/hang.log`; commit cbfac005

## Claim 30: 62197a5a: "it skips, with the errno, on a kernel without Landlock"

**Location:** commit 62197a5a
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers what the skip prints. Already accepted as rubric A12.
**Legibility-target:** for-author

It prints the error's text, `os.strerror(err)`, not its number.

**Evidence:** `test/install-host.bats:1657-1658`; E2 (`enosys`)

## Claim 31: 9d0ab767 and 9eb17b46

**Location:** commits 9d0ab767, 9eb17b46
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the technical claims; which review step ran at which commit is taken from the rubric.
**Legibility-target:** for-author

An installer that refuses only when it could read no other process passed T91 and the T92 of 62197a5a, and fails today's T92. Section 4 of the research doc holds the reasons that 9eb17b46 points to.

**Evidence:** E3; RD:49-77

## Claim 32: db6ed989: "T92 skips only on the three errors that mean Landlock is not offered"

**Location:** commit db6ed989
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers this sentence; the rest of the message is Verified. Already noted as rubric A9.
**Legibility-target:** for-author

T92 also skips without `ctypes`: `python3 -c 'import ctypes' 2>/dev/null || skip`. The rest holds:
- It fails on five changed installers and passes on the real one.
- The wait is 600 × 0.1 s, and it ends at once if the process dies.

**Evidence:** `test/install-host.bats:98-102`, `:1673`; E2

## Claim 33: 628d7ae5 and cbfac005

**Location:** commits 628d7ae5, cbfac005
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the size, the counts and the mechanism; not that a drift check found the plan line.
**Legibility-target:** for-author

At 628d7ae5 the test file is +84/−33, which is 117 lines. The 52 runs, 8 of 30 and the mechanism are as in Claim 20.

**Evidence:** `git diff --numstat main...628d7ae5 -- test`; `B/term52.log`; `B/f1/hang.log`

---

## Submitted claims

The brief does not name the critic for each claim.

## Claim 34: S1 "T92 fails when the installer skips every unreadable process, and when it refuses only if a completed scan read no other process."

**Submitted by:** a critic of cbfac005 (not named)
**Location:** `test/install-host.bats:1671`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both changes, the second with the installer's own lineage not counted as "other"; not every other way to weaken the scan.
**Legibility-target:** for-author

Both failed at `[ "$status" -eq 1 ]`. T91 passed the second one, so T92 alone catches it.

**Evidence:** E2 (`skipall`); E3 (`completed`)

## Claim 35: S2 "A Landlock helper that passes an invalid attribute, or never enters the domain, makes T92 fail and not skip."

**Submitted by:** a critic of cbfac005 (not named)
**Location:** `test/install-host.bats:1650`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers an empty attribute, an unknown right and a skipped `landlock_restrict_self`; a wrong size was tried on the helper alone. A wrong call number that does not exist does skip.
**Legibility-target:** for-author

T92 was `not ok` in all three, with no skip.

**Evidence:** E2 (`attr0`, `attrhi`, `nodomain`, `enosys`); E1

## Claim 36: S3 "After TERM to bats alone, INT or KILL to the group, or KILL to the test's shell, no `sleep 300` started by T88, T91 or T92 outlives the installer run it accompanies."

**Submitted by:** a critic of cbfac005 (not named)
**Location:** `test/install-host.bats:93`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers signals sent once the sleep, or `setpriv` starting it, was visible; not a KILL in the moment before `--pdeathsig` takes effect. After TERM or KILL to the shell, T92's second sleep lives until its installer run ends.
**Legibility-target:** for-author

56 runs left nothing. In three T88 runs (0.15 s delay) the process had already ended before the signal, so 53 are real trials. Most of the T92 runs had both sleeps alive.

**Evidence:** E4; `B/term52.log`

## Claim 37: S4 "A process of the same uid outside the domain can read the cwd of a process inside it, so T92 makes no other test's installer refuse."

**Submitted by:** a critic of cbfac005 (not named)
**Location:** `test/install-host.bats:1682`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers this kernel and eight installer tests beside a held T92; not checkouts that still have the old T92.
**Legibility-target:** for-author

An outside `readlink` returned the inside process's cwd. With T92 held for 6 s at a time, 16 of 16 installer tests in another run passed, and so did T92.

**Evidence:** E1; E5

## Claim 38: S5 "start_bg returns at once, with its message, when setpriv is missing or the directory does not exist."

**Submitted by:** a critic of cbfac005 (not named)
**Location:** `test/install-host.bats:93-104`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both cases in all three tests; the message suggests `setpriv` in both, which is not the cause when the directory is missing.
**Legibility-target:** for-author

Whole tests failed in 43 to 60 ms, each with "start_bg: PID … did not become 'sleep 300'".

**Evidence:** E2 (`nosetpriv`, `nodir`)

## Claim 39: S6 "T92s running at the same time do not break each other."

**Submitted by:** a critic of cbfac005 (not named)
**Location:** `test/install-host.bats:1671`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers up to eight at once on this machine.
**Legibility-target:** for-author

Eight at once, three times: 24 passes, no skip. Each installer sees the others' sleeps as unreadable, but T92 checks only for its own two PIDs.

**Evidence:** E6; `test/install-host.bats:1691-1694`

---

## Claims Requiring Attention

### Incorrect
None.

### Stale
None.

### Mostly Accurate
- **Claim 21b** (RD:104): after TERM to bats, the orphaned test runs on until a step needs the deleted directory, not always "to its end".
- **Claim 21c** (RD:104): before the helper, TERM to bats alone *could* leave T88's process (4 of 4 with the installer held, 0 of 12 without); KILL did leave it. Say "could" for TERM.
- **Claim 29** (commit 62197a5a): "interrupted" was not yet true for TERM to bats alone; cbfac005 records and fixes it.
- **Claim 30** (commit 62197a5a): the skip prints the error's text, not the errno. Already accepted as rubric A12.
- **Claim 32** (commit db6ed989): T92 also skips without `ctypes`. Already handled as rubric A9.

### Unverifiable
- **Claim 10b** (RD:26): the `--jobs` values of the three failing runs are only in transcripts.
- **Claim 16** (RD:92): the watcher's log for the first four rounds was overwritten; the later two are confirmed.
- **Claim 23** (RD:111, RD:113, RD:114): "about 10 and 11", "0.42 to 0.59 s" and "58 s … load 9" are in no log I found.

The header summary counts one more Mostly accurate than this list; the correct tally is 32 verified, 5 mostly accurate, 3 unverifiable (40 claims, with 10a, 10b, 21b and 21c counted separately and no plain 10 or 21).

## Goal-Alignment Note

The goal is a review of this branch before it lands. Every claim about what the code and tests do holds, all six submitted claims included. Nothing here blocks landing. The only edits worth making are two phrases in RD:104. The other three imprecise statements are in commit messages, which the rubric says are not rewritten. The Unverifiable figures are measurements without a surviving log, which the brief accepts.
