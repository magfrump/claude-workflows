Commit: 628d7ae5

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-23-installer-test-hidden-process (branch fix/installer-test-hidden-process)
**Scope:** main...HEAD: `test/install-host.bats`, `docs/working/research-2026-12-23-installer-test-hidden-process.md`, the five commit messages. `docs/reviews/` not checked.
**Checked:** 2026-12-23
**Total claims checked:** 23
**Summary:** 18 verified, 3 mostly accurate, 0 stale, 1 incorrect, 1 unverifiable

**The one that matters is Claim 14b.** After TERM to bats alone, T88 can leave its `sleep 300` running and hang on it. This happened in 8 of 30 runs of the unmodified file. The research doc says nothing was left.

**Paths and provenance**
- `F` = `/tmp/claude-1000/s/660792527168/scratchpad/2026-12-23-installer-test-hidden-process/f1`. `P` = its parent directory.
- `O` = `/tmp/claude-1000/s/660792527168/scratchpad/dev-cycle-orchestrator`.
- `M` = `/tmp/claude-1000/s/660792527168/scratchpad/2026-12-23-mod-check-at-launch`.
- All probes ran in copies under `F`, never in the worktree. I started no process with a hidden cwd, and none of my processes remain.
- E1: `timeout 500 bash F/run1.sh`, cwd `F/base` and the changed-installer copies, exit 0, 2026-12-23T19:01:43Z, `F/run1.log`
- E2: `timeout 550 bash F/run2.sh`, cwd `F/*`, exit 0, 19:02:39Z, `F/run2.log`
- E3: `timeout 450 bash F/run3.sh`, cwd `F/base`, exit code not recorded, 19:03:00Z, `F/run3.log`
- E4: `timeout 500 python3 F/intr.py F`, cwd `F/oldt`, exit 0, 19:03:31Z, `F/intr.log`
- E5: `timeout 500 python3 F/hang.py F`, cwd of the calling shell, exit 0, 19:05:51Z, `F/hang.log`

`docs/reviews/hallucination-patterns.md` was read. No claim here matches a logged pattern.

---

## Claim 1: start_bg: "set BG to its PID once it is running"; "stops at once if the process dies"; waits up to 60 s

**Location:** `test/install-host.bats:86-102`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers normal start and a process that dies at once; does not establish behaviour if the 60 s limit is reached.

The loop is `for _i in $(seq 600)` with `sleep 0.1`, and it leaves on `kill -0 "$BG" 2>/dev/null || break` (`:95-99`). With a stub `setpriv` that exits 3, `start_bg` returned 1 after 0.007 s and printed its message.

**Evidence:** `test/install-host.bats:91-102`, E2 "ZY" (`F/run2.log`)

---

## Claim 2: "teardown does that for a test that failed or was interrupted, and the kernel stops the process if the test's shell dies without a teardown (--pdeathsig)"

**Location:** `test/install-host.bats:88-89`
**Type:** Behavioral / Error-handling
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers TERM and INT to the group and KILL to the test, for T88, T91 and T92; does not hold for an interruption by TERM to bats alone (Claim 14b).

- **What holds:** group TERM, group INT and test KILL left nothing for T88 and T91 (0.0 s). For T92, group signals left nothing at once. After KILL, its second process went when the installer ended (9.7 s, with a 6 s delay I added).
- **What is missing:** `stop_bg` begins `[ -f "$S/bg-pid" ] || return 0` (`:104`). If bats has already deleted `$S`, neither `stop_bg` nor `teardown` stops anything.
- **Precise version:** teardown stops it as long as the test's temp directory still exists. Otherwise it lives until the test's shell exits.

**Evidence:** `test/install-host.bats:91-112`, E4 (`F/intr.log`)

---

## Claim 3: T91's and T92's last check: judge by what was staged; nothing staged means nothing installed

**Location:** `test/install-host.bats:1637-1638`, `:1693`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Establishes that no `devcontainer-config/claude-home` in the checkout means neither target was installed; does not establish that nothing was written to the private temp stage, which is filled just before the mirror.

- **Order:** `main` runs `agent_gate "Nothing was staged or installed."` (`install.sh:1506`), then `install_devcontainer`, then `install_claude_home`.
- **Before any write to `$DEST`:** `install_devcontainer` does `rm -rf "$SRC/claude-home"`, then `if ! mkdir "$SRC/claude-home"` with an exit on failure (`:517-521`). `mkdir -p "$DEST" "$BIN_DIR"` comes later in the function. The host target runs only after this function returns.
- **Executed:** the mirror is absent before an ordinary `--yes` install and present after it.

**Evidence:** `devcontainer-config/install.sh:480-600`, `:1500-1515`, E2 "ZZ" (`F/run2.log`)

---

## Claim 4: "The output lists other sessions' command lines"

**Location:** `test/install-host.bats:1637`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers T91's blind scan and T92's domain; does not say what those lines contain on another machine.

Every same-uid process with an unreadable cwd is printed by `printf '%s %s %s\n' "$kind" "$pid" "${cmd% }"` (in `procs_in_checkout`, `install.sh:1328-1345`). In the domain, one refusal listed 38 processes.

**Evidence:** `devcontainer-config/install.sh:1328-1345`, E2 "ZX" (`F/run2.log`)

---

## Claim 5: in_landlock: the kernel refuses `/proc/<pid>/cwd` of every process outside the domain and changes nothing for other readers; a domain must handle some right; this one handles making block devices; it refuses renames and links between directories

**Location:** `test/install-host.bats:1641-1646`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers this kernel (6.18, Landlock ABI 7); the comment does not claim to list everything a domain restricts.

- **Outside process:** `readlink: ... Permission denied` from inside the domain. An ordinary reader got the path at the same moment. A process inside the domain was readable.
- **No right handled:** creating the ruleset fails with "No message of desired type".
- **Between directories:** `os.rename` and `ln` both give "Invalid cross-device link". A rename within one directory works. `mv` still succeeds because it falls back to copying, so "renames" is the exact word.
- **The right:** bit 11 is `LANDLOCK_ACCESS_FS_MAKE_BLOCK` (paraphrased — no quote available because this is from knowledge of the kernel header, not a file in the repo).

**Evidence:** `test/install-host.bats:1641-1662`, E2 "kernel" (`F/run2.log`)

---

## Claim 6: "Exits 77, with the error, only where the kernel or a seccomp filter does not offer Landlock"

**Location:** `test/install-host.bats:1646-1647`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the helper's own exits, with ENOSYS and EINVAL run and EOPNOTSUPP and EPERM only read; does not cover a wrapped command that itself exits 77.

The line is `sys.exit(77 if err in (errno.ENOSYS, errno.EOPNOTSUPP, errno.EPERM) else 1)` (`:1657`). With a syscall number that does not exist, T92 skips with "no Landlock here: Function not implemented". With EINVAL forced, T92 fails.

**Evidence:** `test/install-host.bats:1648-1661`, E2 "noll" and "eperm" (the second forces EINVAL despite its name; `F/run2.log`)

---

## Claim 7: T92's header: the old process hid its cwd from every reader; now the process is ordinary and every other test can place it; the installer is unmodified and refuses because of the domain

**Location:** `test/install-host.bats:1663-1668`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers T92 as committed; does not cover branches that still carry the old T92.

- `fake_repo` does `cp "$CONFIG_SRC/install.sh" "$cfg/install.sh"`, and T92 has no `sed`. A probe `cmp` of the copy against the source passed.
- T92 asserts `[ "$(readlink "/proc/$BG/cwd")" = ... ]` outside the domain, and it passes.
- `O/health15.txt:2947` shows the old process refusing another run's T52.

**Evidence:** `test/install-host.bats:1669-1694`, E1, E2 "ZX", `O/health15.txt:2938-2949`

---

## Claim 8: "A process with a truly hidden cwd owns its /proc directory but not the files in it, so the scan must ask about the directory. No process here shows that."

**Location:** `test/install-host.bats:1676-1677`; research doc line 82
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the kernel rule as I know it and the installer's use of it; I did not observe it on a live process, because the brief forbids making one and none was present.

- **Kernel:** `task_dump_owner` gives a non-dumpable task's `/proc` entries to root, except world-readable and executable directories (mode 0555), which `/proc/<pid>` is (paraphrased — no quote available because the kernel source is not in this repo).
- **Installer:** it asks `[ -O "$d" ] || continue` about the directory (in `procs_in_checkout`, `install.sh:1328-1345`).
- **Executed part:** an installer asking about `"$d/status"` passes T91 and fails T92 only at the `grep`.

**Evidence:** `devcontainer-config/install.sh:1328-1345`, `test/install-host.bats:1678`, E1 "mfile" (`F/run1.log`)

---

## Claim 9: T92's second process is inside the domain, so the installer can place it and must not name it; the wrapper starts and stops it

**Location:** `test/install-host.bats:1682-1692`; research doc line 84
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers normal end, group signals, KILL to the test and TERM to bats; does not cover KILL to the wrapper itself (there `--pdeathsig` applies).

The wrapper runs `"$@"; rc=$?; kill "$!"; exit "$rc"` (`:1685`). An installer that reports unreadable processes only when it can read no other passes T91 and fails T92, so the second process does its job.

**Evidence:** `test/install-host.bats:1684-1692`, E2 "mother2" (`F/run2.log`), E4 (`F/intr.log`)

---

## Claim 10: Research doc section 1: all five tests failed in the reproduction, at the quoted assertions; this build's runs failed tests in two cycle runs and perhaps a third

**Location:** `docs/working/research-2026-12-23-installer-test-hidden-process.md:12-22`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the saved log; the reproduction was not rerun, as instructed.

`P/r1.log` has five `not ok` lines with the quoted assertions. `O/health15.txt` and `O/install15-1.txt` name processes under this build's scratch directory. `O/install15-2.txt` names none.

**Evidence:** `P/r1.log`, `P/repro.sh`, `O/health15.txt:2947`, `O/install15-1.txt:591`, `O/install15-2.txt:94`

---

## Claim 11: Research doc section 2: run-tests.sh keeps a file's tests serial; the failing runs called `bats --jobs 8` or `4` directly; T93 and T94 failed in all three; the hidden process was seen in at most two samples, 0.1 to 0.2 s apart

**Location:** `docs/working/research-2026-12-23-installer-test-hidden-process.md:26-28`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the three logs, the runner's flags and the monitor log; the doc itself marks the causal link as inferred.

- `bats_args+=(--jobs "$jobs" --no-parallelize-within-files)` (`scripts/run-tests.sh:517`).
- T93 and T94 are `not ok` in `M/fcr1/install-host-rerun.log`, `M/fcr1/o-install-host.log` and `M/fcr3/other-bats.log`.
- In `P/mon.log` no PID has more than two samples. The gaps are 0.13 to 0.20 s.

**Evidence:** `scripts/run-tests.sh:105-117`, `:507-519`, the logs above

---

## Claim 12: Research doc section 3: the table, the cycle's later logs, T93's earlier failure

**Location:** `docs/working/research-2026-12-23-installer-test-hidden-process.md:30-47`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers what the logs show; "the one before it had been refused" (T94) and "in that minute" (T93) are fair inferences, not log lines.

- **T84 and T101 name the process:** `M/fcr3/other-bats.log:362`, `M/fcr1/o-install-host.log:460`.
- **Full health check:** `O/health15.txt:1` gives 331c608e, and only T52 is `not ok`.
- **First rerun:** nine tests failed (T93, T94, T95, T100 to T105). Seven name PID 2532490. T94 shows one install, ending "Installed into".
- **Second rerun:** only T93 failed, with no output.
- **Earlier T93 failure:** the clock-step doc says "still unexplained" (its line 89).

**Evidence:** the logs named above, `docs/working/research-2026-12-23-clock-step-tests.md:87-89`, `:152`

---

## Claim 13: Research doc section 4: constraints, options table, Landlock, "What T92 no longer shows"

**Location:** `docs/working/research-2026-12-23-installer-test-hidden-process.md:49-84`
**Type:** Architectural / Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the rows that can be tested here (3, 5, 7, 8, 9) and the H3 and S8 references; rows 2, 6 and 10 are reasoning about designs that were not built.

- **Row 3:** `unshare -Ur true` and `unshare -p -f true` both fail with "Operation not permitted" (run directly, exit 1 each, no log kept).
- **Row 5:** the installer skips other users by `[ -O "$d" ]`.
- **Row 8, H-b:** T92 fails against an installer that skips an unreadable process, and passes, not skips, on the real one.
- **Rows 2 and H-a:** `test/cc-isolated-functions.bats` does run the installer.
- **Q-064:** the question was "Should it refuse instead?" and the answer was [2] (`docs/working/questions-archive.md:1715`).

**Evidence:** `docs/constraints.md:9`, `:22`, `devcontainer-config/install.sh:1328-1345`, E1 (`F/run1.log`), E3 (`F/run3.log`)

---

## Claim 14a: Research doc section 5: the results table, the added two rounds, and the time table

**Location:** `docs/working/research-2026-12-23-installer-test-hidden-process.md:88-100`, `:104-114`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every number in both tables except the first watcher result (Claim 15); the times are for a busy machine, as the doc says.

- **Passes:** 12 in `n92.log` and 45 in `n5.log`. `pairs.log` has 8 runs of 105 (840), load 21.58 to 26.60, no skip. `pairs2.log` has 4 runs of 105 (420), load 24.93 and 25.86.
- **Six at once:** the author's transcript shows three rounds of "6 ok". The six logs left on disk are from a later run, one round only.
- **All five changed installers fail T92:** I rebuilt them, and T91 misses the "only when another can be read" one, as stated. T91 also misses the file-owner one. The doc says nothing about T91 for that row.
- **Whole-file times:** sums are 258.7, 254.2 and 279.6 s. `serial.load` is 9.34, then 10.76 with a 5-minute 17.75.
- **Three tests together:** 2.73, 2.99 and 1.74 s.
- **T92 alone:** the author's three runs were 587, 465 and 424 ms. Mine were 0.92 to 1.01 s at load 16, which fits "grows with load".
- **`--jobs 8`:** 57.6 s before, at load 8.87; 69.8 to 86.2 s after.

**Evidence:** `P/pairs.log`, `P/pairs2.log`, `P/n92.log`, `P/n5.log`, `P/pA.log`, `P/pB.log`, `P/serial.log`, `P/serial.load`, E1, E2 (`F/run1.log`, `F/run2.log`)

---

## Claim 14b: "It is stopped by its PID when the test ends, fails or is interrupted. ... Tried on T88 and T92 with TERM to bats, ...: nothing was left. After TERM to bats alone, bats' orphaned test first runs to its end."

**Location:** `docs/working/research-2026-12-23-installer-test-hidden-process.md:102`; also commit 62197a5a ("stopped when the test fails, is interrupted or is killed")
**Type:** Behavioral / Error-handling
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Refutes the claim for T88 after TERM to bats alone; the claim holds for T91 and T92, for group signals and for KILL, and "before the helper, KILL left the process running" is confirmed.

**What happens**
1. TERM to bats runs its exit trap, which does `rm -rf "$BATS_RUN_TMPDIR"` (`/usr/libexec/bats-core/bats:304`). That deletes `$S/bg-pid` while T88 is still running.
2. T88 then calls `stop_bg`, which does nothing: `[ -f "$S/bg-pid" ] || return 0` (`test/install-host.bats:104`).
3. If the installer's gate had already refused, T88's checks pass, and it reaches `wait "$BG" 2>/dev/null || true` (`:1594`). It waits for the live `sleep 300`.
4. The test's shell is alive, so `--pdeathsig` does not fire. Both stay until the sleep ends, up to 300 s.

**How often**
- Unmodified file, TERM 0 to 0.28 s after the sleep appears: left in 8 of 30 runs, all with a delay of 0.10 s or less, checked for 6 s each.
- With a 2 s pause added before `stop_bg`: left in 2 of 2, checked for 20 s.
- In E4's single T88 run it was still there after 25 s.
- A separate sweep of 8 T88 runs hit it 0 times, so a few tries can miss it.

**Not in the old T88 by this route:** main's T88 killed `"$helper"` from a shell variable, so a deleted directory did not matter there. It did leave the process in other ways, as the doc says.

**Effect:** the sleep's cwd is readable and in a deleted directory, so it does not make another installer test fail. The cost is a stray test and sleep for up to five minutes.

**What would make the claim true:** `stop_bg` stopping `$BG` when the file is gone, or the doc naming this case.

**Evidence:** `test/install-host.bats:103-107`, `:1578-1599`, `/usr/libexec/bats-core/bats:291-310`, E4 (`F/intr.log`), E5 (`F/hang.log`, process trees included)

---

## Claim 15: "A watcher for hidden processes during those rounds | saw none" (the first four rounds)

**Location:** `docs/working/research-2026-12-23-installer-test-hidden-process.md:92`
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers only the first four rounds; the later "the watcher saw none" (line 100) is supported by the empty `P/mon2.log`.

`P/pairs.sh` writes the watcher's output to `mon2.log` with `>`, so the second use overwrote the first. The empty file is timed 10:49, after the first rounds. The first run's log would be needed.

**Evidence:** `P/pairs.sh`, `P/mon2.log`, `P/mon.sh`

---

## Claim 16: Research doc section 6: no other test starts a process the check would refuse in another test; at least the five cc-isolated tests tried failed when blocked

**Location:** `docs/working/research-2026-12-23-installer-test-hidden-process.md:118-120`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the listed search terms and the background processes I found in `test/*.bats`; does not cover a program that makes itself non-dumpable without the test saying so.

- Repeating the search finds `prctl` and `dumpable` only in `install-host.bats`, and only for Landlock or in comments.
- `setsid` appears in three other files, on ordinary shells. `nohup` appears only as text in a command list.
- Inside a Landlock domain, all eight installer tests I selected in `cc-isolated-functions.bats` fail. All eight pass outside it.

**Evidence:** `test/init-firewall-rules.bats:904-908`, `test/cc-isolated-functions.bats:2975`, `test/scripts/build-loop-orchestrator.bats:745-748`, E3 (`F/run3.log`)

---

## Claim 17: "What exists": the scan, the refusal, and the four points where `agent_gate` runs

**Location:** `docs/working/research-2026-12-23-installer-test-hidden-process.md:124-125`
**Type:** Architectural
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers `procs_in_checkout` and every `agent_gate` call; does not cover the pgrep and docker checks, which refuse for other reasons.

- **Right:** the calls are at `install.sh:574`, `:848`, `:1130` and `:1506`: startup, after each prompt, and before the host files are staged.
- **Imprecise:** "scans every process of this user ... lists those". The code exempts itself, its ancestors and its descendants: `in_lineage "$pid" && continue` (in `procs_in_checkout`).
- **Precise version:** "every other process of this user, except the installer's own ancestors and descendants".

**Evidence:** `devcontainer-config/install.sh:1295-1345`, `:1350-1420`

---

## Claim 18: "Invariants" and "Prior art"

**Location:** `docs/working/research-2026-12-23-installer-test-hidden-process.md:129-135`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the diff and a failing `setpriv`; a truly absent `setpriv` was not run, though it takes the same path.

`git diff --numstat main...HEAD` lists no `devcontainer-config/` file. T90's and T91's `sed` lines are not in the diff. `need_script` skips when `script` is missing. With a `setpriv` that fails, `start_bg` fails and prints "is util-linux setpriv installed?".

**Evidence:** `test/install-host.bats:101`, `:1606-1633`, E2 "ZY" (`F/run2.log`)

---

## Claim 19: "skips only on the three errors that mean Landlock is not offered" (the plan); "T92 skips only without Landlock" (commit db6ed989's title and body)

**Location:** `docs/working/research-2026-12-23-installer-test-hidden-process.md:139`; commit db6ed989
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers T92's skip lines; the Landlock branch itself is confirmed in Claim 6.

T92 has a second skip, kept from before: `python3 -c 'import ctypes' 2>/dev/null || skip "python3 ctypes unavailable"` (`test/install-host.bats:1671`). The precise version is "skips only on those three errors, or where python3 has no ctypes".

**Evidence:** `test/install-host.bats:1671-1673`

---

## Claim 20: "Gotchas": the FP-174 grep, FP-174's meaning, and the override log's C5 of 2026-09-28

**Location:** `docs/working/research-2026-12-23-installer-test-hidden-process.md:143-146`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the quoted grep and the cited row; does not judge whether FP-174 is the closest entry.

The quoted grep returns one entry, FP-174 (`docs/failure-patterns.md:316`), about a `find` over a shared directory. `docs/reviews/override-log.md:111` is `review/q086`, C5: the scan "may flake under concurrency".

**Evidence:** as cited

---

## Claim 21: The drafted failure-pattern entry; "Both category words are already in that file's lists"

**Location:** `docs/working/research-2026-12-23-installer-test-hidden-process.md:164-170`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the format and both words; the number is left open, and the last entry is now FP-215.

`race-condition` is at `docs/failure-patterns.md:39` and `remove-the-path` at `:99`. The entry matches the `FP-NNN YYYY-MM-DD symptom: cause: fix: ref:` form.

**Evidence:** `docs/failure-patterns.md:18-39`, `:99`

---

## Claim 22: The other statements in the five commit messages

**Location:** commits 62197a5a, 9eb17b46, 9d0ab767, db6ed989, 628d7ae5
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers everything except 62197a5a's "interrupted" (Claim 14b) and db6ed989's "skips only" (Claim 19); that the drift check found 628d7ae5's edit is process history I did not trace.

- "T92 fails on each of five changed installers and passes on the real one": reproduced.
- "Size: 117 code lines": 84 added and 33 removed.
- 9d0ab767's gap was real: T91 still passes that installer, and T92 now fails it.
- The rubric rows cited in db6ed989 (A4, C1 to C4, C6) match its changes. The review files are headed 9eb17b46 for the fact-check and 9d0ab767 for the critics, as stated.
- T93 and T94 each gained one `echo "$output"` before their first check.

**Evidence:** `git diff --numstat main...HEAD`, `docs/reviews/code-review-rubric-2026-12-23-installer-test-hidden-process.md`, E1, E2 (`F/run1.log`, `F/run2.log`)

---

## Claims Requiring Attention

### Incorrect
- **Claim 14b** (`docs/working/research-2026-12-23-installer-test-hidden-process.md:102`, commit 62197a5a): after TERM to bats alone, T88 can keep its `sleep 300` for up to 300 s. bats deletes `$S/bg-pid`, `stop_bg` does nothing, and T88 waits on the live process (8 of 30 unmodified runs). Make `stop_bg` stop `$BG` without the file, or have the doc name the case. This also bears on acceptance criterion 8 (any process a test starts is stopped by its PID, also when interrupted). Legibility-target: for-author

### Stale
- None.

### Mostly Accurate
- **Claim 2** (`test/install-host.bats:88`): teardown stops the process only while the test's temp directory exists. Fixing 14b in `stop_bg` makes the comment right. Legibility-target: for-author
- **Claim 17** (research doc `:124`): the scan exempts the installer's own ancestors and descendants. Legibility-target: for-author
- **Claim 19** (research doc `:139`, commit db6ed989): T92 also skips where python3 has no ctypes. Legibility-target: for-author

### Unverifiable
- **Claim 15** (research doc `:92`): the watcher log for the first four rounds was overwritten by the later run. Legibility-target: for-author

**Legibility-target for all other claims:** none needed (Verified). The skill's format has no such field, so it is given here once instead of in each block.

No Incorrect verdict is a fabricated symbol or API, so nothing goes in the hallucination log.

## Goal-Alignment Note
- **Served:** the goal was a review before landing. The change's main claims hold: T92's process no longer affects other tests, the unmodified installer is really refused by the kernel, and T92 fails on all five changed installers.
- **Open before landing:** Claim 14b, a small fault in the new helper that the doc says was tested. It does not bring back the original flake.
- **Not done:** no run of the whole file and no rerun of the old T92 or the reproduction, as the brief required. Those rest on saved logs.
- **Also seen:** two untracked files, `docs/reviews/code-fact-check-report-2026-12-23-installer-test-hidden-process-r2.md` and `-r3.md`, appeared in the worktree while I worked. They are not mine and I did not read them.
