Commit: 628d7ae5

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-23-installer-test-hidden-process
**Scope:** main...628d7ae5: comments in `test/install-host.bats`, the five commit messages, `docs/working/research-2026-12-23-installer-test-hidden-process.md` (below: RD). `docs/reviews/` not checked.
**Checked:** 2026-12-23
**Total claims checked:** 28
**Summary:** 26 verified, 1 mostly accurate, 1 stale, 0 incorrect, 0 unverifiable

No claim matches a logged entry in `docs/reviews/hallucination-patterns.md`.

**Executed runs cited below.** Scratch dir F2 = `/tmp/claude-1000/s/660792527168/scratchpad/2026-12-23-installer-test-hidden-process/f2`. All ran on a `git archive HEAD` copy in `F2/tree` unless stated. No hidden-cwd process was started, and the old T92 was not run.

| Run | Command (cwd) | UTC time | Exit | Output |
|---|---|---|---|---|
| E1 | `timeout 550 bash p.sh` (F2): changed installers, no Landlock, EINVAL, no setpriv, no ctypes, empty ruleset, cross-directory rename/link, cwd reads | 19:01:35 to 19:02:11 | 0 | `F2/p.log`, `F2/mut-*.log` |
| E2 | `timeout 200 python3 i.py` (F2): interrupts on T88 and T92, a failing T88; then a "refuse only when blind" installer | from 19:02:36 | per-case lines, not recorded separately | `F2/i.log` |
| E3 | `timeout 100 bats -f '^T(88\|91\|92) ' test/install-host.bats` (worktree) | 19:03:07 | 0 | `F2/i.log`, end |
| E4 | `bash z.sh` (F2): six T92 at once, three times, on the worktree file; output listing; claude-home after a real install | 19:04:12 to 19:04:45 | per-case lines, not recorded separately | `F2/z.log`, `F2/ls.log` |

"Pass logs" are the builder's logs in F2's parent directory. "Transcripts" are the agents' JSONL files; I extracted the relevant commands to `F2/t2.txt` and `F2/tr.txt`.

---

## Claim 1: start_bg/stop_bg comment: "set BG to its PID once it is running … teardown does that for a test that failed or was interrupted, and the kernel stops the process if the test's shell dies without a teardown (--pdeathsig)"

**Location:** `test/install-host.bats:86-90`
**Type:** Behavioral / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers failure, INT and TERM to the group, KILL to the test shell, TERM to bats, and an early death of the process; does not establish the tiny window before `setpriv` has set the death signal, nor anything about T92's second process (Claim 2).
**Legibility-target:** for-author

`(cd "$1" && exec setpriv --pdeathsig TERM sleep 300) >/dev/null 2>&1 3>&- &` (`:92`) keeps the test shell as the direct parent. E2 on T88 left nothing after a failure, INT-group, TERM-group and KILL-test (all 0.0 s), or TERM-bats (4.8 s, when the orphaned test finished).

Early death: `kill -0 "$BG" 2>/dev/null || break` (`:97`). With `setpriv` absent (E1), T88 and T91 both failed within 1.5 s in total, printing "PID … did not become 'sleep 300' (is util-linux setpriv installed?)".

**Evidence:** `test/install-host.bats:86-128`; E1; E2

---

## Claim 2: T92's second process is started and stopped by the wrapper, and the installer can place it

**Location:** `test/install-host.bats:1682-1685`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the normal run and all four interrupts; does not establish an immediate stop when the test shell alone is killed. The wrapper outlives that shell, so the process ends when the wrapper does.
**Legibility-target:** for-author

The wrapper runs `"$@"; rc=$?; kill "$!"; exit "$rc"` (`:1685`). The process is the wrapper's child, so it is a sibling of the installer. `in_lineage` therefore does not exempt it, and it is skipped because its cwd reads and lies outside the checkout: `case "$cwd" in "$root"|"$root"/*) kind=in ;; *) continue ;; esac` (`devcontainer-config/install.sh`, `procs_in_checkout`, whole function read).

E1 read the cwd of a child inside the same domain. E2 left neither process after any interrupt. KILL-test took 5.2 s, because my copy delays the installer by 5 s.

**Evidence:** `test/install-host.bats:1684-1692`; `devcontainer-config/install.sh:1328-1345`; E1; E2

---

## Claim 3: "The kernel then refuses it /proc/<pid>/cwd of every process outside the domain, and changes nothing for any other reader"

**Location:** `test/install-host.bats:1641-1643`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers this kernel (6.18, Landlock ABI 7) and an ordinary same-uid target; does not test other kernels.
**Legibility-target:** for-author

E1: `readlink /proc/<outside pid>/cwd` inside the domain gave exit 1. The same link read normally from outside before, and again after.

**Evidence:** E1 (`== cwd`)

---

## Claim 4: "A domain must handle some right; this one handles making block devices, which no test does"

**Location:** `test/install-host.bats:1643-1644`
**Type:** Invariant / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the 8-byte filesystem-only ruleset used here; does not cover newer attributes, where a network right or a scope also satisfies the rule.
**Legibility-target:** for-author

An empty ruleset returned -1, "No message of desired type" (E1). `1 << 11` is `LANDLOCK_ACCESS_FS_MAKE_BLOCK` (`:1652`). `mknod` has no hit under `test/` (paraphrased — no quote available because the claim covers absence of code).

**Evidence:** `test/install-host.bats:1652`; E1

---

## Claim 5: "It also refuses renames and links from one directory to another"

**Location:** `test/install-host.bats:1644-1646`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the rename and link system calls; does not establish that `mv` fails, since `mv` can fall back to a copy.
**Legibility-target:** for-author

E1: both gave `[Errno 18] Invalid cross-device link`; a rename within one directory succeeded.

**Evidence:** E1 (`== refer`)

---

## Claim 6: "Exits 77, with the error, only where the kernel or a seccomp filter does not offer Landlock"

**Location:** `test/install-host.bats:1646-1647`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the helper's own exits; ENOSYS and EINVAL were run, EOPNOTSUPP and EPERM only read. A wrapped command that itself exits 77 is not distinguished.
**Legibility-target:** for-author

`sys.exit(77 if err in (errno.ENOSYS, errno.EOPNOTSUPP, errno.EPERM) else 1)` (in `in_landlock`, read whole). With a missing syscall, T92 skipped with "no Landlock here: Function not implemented". With an invalid ruleset (EINVAL), T92 failed.

**Evidence:** `test/install-host.bats:1648-1661`; E1

---

## Claim 7: T92's header: it used to make other tests' installers refuse; now the process is ordinary and "the unmodified installer runs where the kernel refuses it the read"

**Location:** `test/install-host.bats:1663-1668`, `:1680`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers why the installer refuses and that others can read the process; the old behaviour rests on existing logs, not a rerun.
**Legibility-target:** for-author

`fake_repo` copies the installer unedited: `cp "$CONFIG_SRC/install.sh" "$cfg/install.sh"`. T92 makes no `sed` edit to it. T92 also asserts that the cwd reads from outside (`:1681`). It passes in E3, and an installer that skips unreadable processes makes it fail with status ≠ 1 (E1). The old effect is in `r1.log`, where T84, T94 and T101 name the `t92-hidden` process.

**Evidence:** `test/install-host.bats:1669-1694`; `r1.log`; E1; E3

---

## Claim 8: "A process with a truly hidden cwd owns its /proc directory but not the files in it, so the scan must ask about the directory. No process here shows that."

**Location:** `test/install-host.bats:1676-1677`; RD:82
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the kernel rule as I know it and the text check on the installer's line; does not reproduce a hidden process, which the brief forbids.
**Legibility-target:** for-author

In the kernel's `task_dump_owner` (fs/proc), a process that is not dumpable has its files given to root, but directories with mode 0555 are exempt, and `/proc/<pid>` is one (paraphrased — no quote available because the kernel source is not in this sandbox). The installer asks `[ -O "$d" ] || continue`. E1 confirms the second sentence: seen from the domain, an ordinary process's `cmdline` is still owned by the user. Changing the line to ask about `$d/cmdline` fails T92 at its `grep`.

**Evidence:** `devcontainer-config/install.sh:1328-1345`; `test/install-host.bats:1678`; E1

---

## Claim 9: "it must refuse over a process it cannot place, not only when it can place none" (and commit 9d0ab767: such an installer passed both T91 and T92 before)

**Location:** `test/install-host.bats:1682-1683`; commit 9d0ab767
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers an installer whose own scan decides whether anything was readable; an installer that tests readability by a separate read is caught by T91 too.
**Legibility-target:** for-author

E2: with that installer, T91 passes and T92 fails at `[ "$status" -eq 1 ]`. Before the second process, both passed (pass log `fc1/mut-blindonly.log`).

**Evidence:** E2 (`== blind-only mutant`); `fc1/mut-blindonly.log`

---

## Claim 10: "The output lists other sessions' command lines"

**Location:** `test/install-host.bats:1637`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers same-uid processes outside the installer's lineage, in T91 and T92; other users' processes are not listed.
**Legibility-target:** for-author

E4: a marker process started outside bats appeared in the refusal output of both tests.

**Evidence:** `F2/ls.log:38`, `F2/ls.log:86`

---

## Claim 11: The last check of T91 and T92: no `claude-home` means nothing was staged, so nothing was installed

**Location:** `test/install-host.bats:1637-1638`, `:1693`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `--yes` without a terminal, as both tests run it. The reverse does not hold: `claude-home` can exist with nothing installed.
**Legibility-target:** for-author

`main` runs `agent_gate "Nothing was staged or installed."` before `install_devcontainer`. That function makes the mirror with `mkdir "$SRC/claude-home"` (`:518`), and the first write to the destination, `mkdir -p "$DEST" "$BIN_DIR"`, comes later. Nothing removes the mirror afterwards: `dc_unwind` removes only `$DEST` items (function read whole). E4: after a real install (T89) the directory exists.

**Evidence:** `devcontainer-config/install.sh:454-600`, `:1506`; E4

---

## Claim 12: Commit 62197a5a

**Location:** commit 62197a5a
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the stated changes, the stop on failure, interruption and kill, and the skip with the errno; the cross-run effect of the old T92 rests on logs.
**Legibility-target:** for-author

See Claims 1, 6 and 7. T93 and T94 each have `echo "$output"` directly after their first `run_pty`.

**Evidence:** `test/install-host.bats` T93, T94; E1; E2

---

## Claim 13: Commits 9eb17b46 and 628d7ae5 ("Size: 117 code lines against main"; the reasons are in section 4)

**Location:** commits 9eb17b46, 628d7ae5
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the size and the references; the fix-drift check itself was not re-run.
**Legibility-target:** for-author

`git diff --numstat main...HEAD` gives 84 added and 33 removed in `test/install-host.bats`, which is 117. RD section 4 holds the options and reasons.

**Evidence:** `git diff --numstat main...HEAD`; RD:49-84

---

## Claim 14a: Commit db6ed989, except its statement on skipping

**Location:** commit db6ed989
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the five changed installers, the 60 s wait and the early stop. "Instead of searching output" covers only the dropped `BLESS-STUB` search; both tests still search the output for the PID and message.
**Legibility-target:** for-author

T92 failed on all five changed installers (four in E1, the blind-only one in E2) and passed on the real one. The wait is `for _i in $(seq 600)` with `sleep 0.1`.

**Evidence:** `test/install-host.bats:95-99`; E1; E2

## Claim 14b: "T92 skips only without Landlock" / "skips only on the three errors that mean Landlock is not offered"

**Location:** commit db6ed989 (subject and body); RD:139
**Type:** Error-handling
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every skip in T92; the statement is right for skips caused by Landlock, but not for T92 as a whole.
**Legibility-target:** for-author

T92 has a second skip: `python3 -c 'import ctypes' 2>/dev/null || skip "python3 ctypes unavailable"` (`:1671`). With that import failing, E1 shows "# skip python3 ctypes unavailable". It is older than this branch and it prints its reason, so "a silent skip" is still prevented. Precise version: "skips only without python3's ctypes, or on the three errors …".

**Evidence:** `test/install-host.bats:1671-1673`; E1 (`== no ctypes`)

---

## Claim 15: Section 1: the reproduction, its five failures, and the runs it disturbed

**Location:** RD:12-22
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the script and its saved output; not re-run, by instruction.
**Legibility-target:** for-author

`repro.sh` runs `bats --jobs 8 -f '^T(30|84|93|94|101) '` beside a `prctl(4,0,…)` process. `r1.log` has the five `not ok` lines with the quoted assertions. The disturbed runs are `health15.txt` (process from this build's old-file run) and `install15-1.txt` (process from `repro.7e95`). The "perhaps" one is `install15-2.txt`.

**Evidence:** `repro.sh`; `r1.log`; `health15.txt:2938-2947`; `install15-1.txt:589-851`

---

## Claim 16: Section 2: `run-tests.sh` keeps a file's tests serial; the three failing runs used `--jobs 8` or `4` directly; T93 and T94 failed in all three; the hidden process lived well under half a second

**Location:** RD:24-28
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the commands, the failures and the samples; the causal link to T93 and T94 is inferred, as the doc says.
**Legibility-target:** for-author

`bats_args+=(--jobs "$jobs" --no-parallelize-within-files)` (`scripts/run-tests.sh:517`). The transcripts show `bats --jobs 4` for `fcr3/other-bats.log`, and `bats --jobs 8` for `fcr1/o-install-host.log` and `fcr1/install-host-rerun.log`. T93 and T94 are `not ok` in each. `mon.log` has at most two samples per PID, 0.13 to 0.20 s apart.

**Evidence:** `scripts/run-tests.sh:105-109`, `:514-517`; `F2/tr.txt`; `F2/t2.txt`; `mon.log`

---

## Claim 17: Section 3: the table and the later logs

**Location:** RD:30-47
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers what each log shows. "Eight full runs" counts only the first four rounds; the serial run and the two later rounds also had no failure.
**Legibility-target:** for-author

- T84 names the hidden process in `fcr3/other-bats.log:354-362`, and T101 does in `fcr1/o-install-host.log:274-460`. T30, T93 and T94 name none in the older logs.
- `health15.txt` starts with `331c608e…`, and T52 there names this build's process.
- `install15-1.txt` fails T93, T94, T95 and T100 to T105. All but T93 and T94 name PID 2532490. T94's visible install says "REPLACE symlink … with a copy", so it was a first install.
- `install15-2.txt` fails T93 alone, with no output. It ran `bats --jobs 4` and ended at 10:19:46, overlapping this build's old-file run (`f1.log`, about 10:18:24 to 10:19:22).
- The clock-step doc's section 5 calls T93 "still unexplained".

**Evidence:** the logs named above; `docs/working/research-2026-12-23-clock-step-tests.md:87-89`, `:152`

---

## Claim 18: Section 4: the options table and the Landlock paragraph

**Location:** RD:49-77
**Type:** Architectural / Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the checkable facts in the cells; rejected options were not built, and "dominates" is a judgment. The pruning grep's empty result holds only for test isolation: the words do occur in decisions on other subjects.
**Legibility-target:** for-author

- Option 2: `test/cc-isolated-functions.bats:887-1000` runs `bash "$root/devcontainer-config/install.sh"` eight times, and the brief's `Paths:` line does not include that file.
- Option 3: the build transcript shows `unshare failed: Operation not permitted`.
- Option 5: the scan skips other users with `[ -O "$d" ] || continue`.
- Option 8: E1 and E3.
- H-d: the diff changes no other test's check.
- H3 and S8 in `docs/constraints.md` match how they are cited.

**Evidence:** `docs/constraints.md:9`, `:22`; `F2/t2.txt`; the brief; E1; E3

---

## Claim 19: "What T92 no longer shows"

**Location:** RD:79-84
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers what T92 does and does not assert; the kernel facts rest on documentation as I know it (Claim 8).
**Legibility-target:** for-author

T92 only greps the ownership line (`:1678`). The old T92 passed today in `pA.log`, `pB.log`, `o1.log`, `q1.log` and `q3.log`. "Refuse and name … even when it can place another" is confirmed by E2.

**Evidence:** `test/install-host.bats:1676-1693`; the logs named; E2

---

## Claim 20: Section 5, results table and the paragraph after it

**Location:** RD:86-100
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every row. The whole-file rounds were not re-run by me, and all of them, including the two later rounds, predate db6ed989's edits to `start_bg` and T92.
**Legibility-target:** for-author

- 12 and 45 passes: `n92.log`, `n5.log`.
- 840 = 8 × 105, no skip, load 21.58 to 26.60: `pairs.log`. 420 = 4 × 105, load 24.93 and 25.86: `pairs2.log`.
- Watcher: the saved `mon2.log` is empty and belongs to the later rounds. For the first four, the transcript shows the same empty listing.
- Changed installers: T92 failed each time (E1, E2). "T91 misses the second" holds as scoped in Claim 9.
- Six at once, three times: 18 passes again in E4.
- No Landlock: the same skip text in E1.

**Evidence:** the logs named; `F2/t2.txt`; E1; E2; E4

---

## Claim 21: "Stopping processes", including the behaviour before the helper

**Location:** RD:102
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers T88 and T92, both processes. "The kernel stops it" is about `start_bg`'s process; after KILL the second one ends with its wrapper (Claim 2). T91 was not interrupted, but uses the same helper.
**Legibility-target:** for-author

E2 matches every listed signal. Before the helper, TERM to bats alone and KILL left the process: pass logs `fc1/intr-old.log` and `fc1/intr3.log`.

**Evidence:** E2; `fc1/intr-old.log`; `fc1/intr3.log`

---

## Claim 22: The time table

**Location:** RD:104-114
**Type:** Performance
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the figures against logs and transcripts; it does not isolate the change's effect from load, as the doc says.
**Legibility-target:** for-author

Summed with python3 from bats' own times:

| Log | Whole file | T88 + T91 + T92 |
|---|---|---|
| `pA.log` | 258.7 s | 2.73 s |
| `pB.log` | 254.2 s | 2.99 s |
| `serial.log` | 279.6 s | 1.74 s |

- T92 alone: 0.422 and 0.315 s before; 587, 465 and 424 ms after.
- `serial.load`: 9.34 at the start, 10.76 at the end with a 5-minute value of 17.75.
- Old file at `--jobs 8`: about 58 s, start load 8.87, overlapping `install15-2` at `--jobs 4`.
- After: 69.8 to 86.2 s.
- "About 10 and 11": transcript readings near those runs are 9.80, then 8.90 with a 5-minute value of 11.22, so this is approximate.

**Evidence:** the logs named; `pairs.log`; `pairs2.log`; `F2/t2.txt`

---

## Claim 23: Section 6: no other test starts a process the check would refuse in another test; at least five tests in `cc-isolated-functions.bats` failed when their view was blocked

**Location:** RD:116-120
**Type:** Architectural
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the listed search terms under `test/`; it cannot exclude a process hidden by a means none of those words would match.
**Legibility-target:** for-author

The same search finds only ordinary processes: `setsid` in `init-firewall-rules`, `cc-isolated-functions` and `build-loop-orchestrator`, and sleeps of 15 to 60 s. None uses `prctl` or `ssh-agent` (paraphrased — no quote available because the claim covers absence of code). `fc1/ccland.log` has five `not ok`, and `fc1/ccplain.log` has the same five `ok`.

**Evidence:** `test/init-firewall-rules.bats:908`; `test/cc-isolated-functions.bats:2969-2975`; `fc1/ccland.log`; `fc1/ccplain.log`

---

## Claim 24: "What exists": `procs_in_checkout`, `agent_gate`, "any of four points"

**Location:** RD:122-125
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the scan and the gate's call sites; the installer's own lineage is exempt from "every process", which the doc does not say.
**Legibility-target:** for-author

`agent_gate` is called at `install.sh:574`, `:848`, `:1130` and `:1506`: after the first prompt, before the host files are staged, after the second prompt, and at startup.

**Evidence:** `devcontainer-config/install.sh:1328-1440`, `:574`, `:848`, `:1130`, `:1506`

---

## Claim 25: "Invariants" and "Prior art"

**Location:** RD:127-135
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the branch diff and the `setpriv` failure; T92 without `setpriv` was read, not run (it calls the same `start_bg` first).
**Legibility-target:** for-author

`git diff main...HEAD` has no file under `devcontainer-config/`. T90 and T91 still edit their installer with `sed`. `need_script` skips without `script`. E1 shows the failure text without `setpriv`.

**Evidence:** `test/install-host.bats:115-117`, `:1610-1628`; E1

---

## Claim 26: Plan: "One commit: the helper, T92, and the two added `echo` lines"

**Location:** RD:139
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the commit count only; the listed contents are right. It sits under "Plan", so a reader may take it as intent.
**Legibility-target:** for-author

True when 62197a5a was made. The test file has since changed again in 9d0ab767 and db6ed989, so the code is in three commits on a five-commit branch.

**Evidence:** `git log main..HEAD`

---

## Claim 27: Gotchas and the drafted failure-pattern entry

**Location:** RD:143-146, RD:164-170
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the grep, the override-log citation, the entry's form and its two categories; not whether another category would fit better.
**Legibility-target:** for-author

I ran the quoted grep (`bash F2/s.sh`, which changes to the worktree first; output seen in session, not saved to a file). It returns only FP-174, `docs/failure-patterns.md:316`. `docs/reviews/override-log.md:111` is dated 2026-09-28, `review/q086`, C5, and names this scan "may flake under concurrency". `race-condition` is at `:39` and `remove-the-path` at `:99`. The entry follows the schema; the last entry is FP-215.

**Evidence:** `docs/failure-patterns.md:39`, `:99`, `:316`; `docs/reviews/override-log.md:111`

---

## Claims Requiring Attention

### Incorrect
None.

### Stale
- **Claim 26** (`docs/working/research-2026-12-23-installer-test-hidden-process.md:139`): the Plan says "One commit"; the code is now in three. Drop the count or say three.

### Mostly Accurate
- **Claim 14b** (`docs/working/research-2026-12-23-installer-test-hidden-process.md:139`; commit db6ed989): T92 also skips when python3 has no ctypes (`test/install-host.bats:1671`). Add that to the doc's sentence. It is an older skip and prints its reason.

### Unverifiable
None.

## Goal-Alignment Note

The goal is a review of this branch before it lands. No comment, commit message or research claim is wrong in a way that should hold the merge. The two rows above are small wording fixes in one line of the research doc.

The central claims were run, not only read:
- Only T92's installer is refused the read.
- T92 fails on all five changed installers.
- Nothing is left behind on failure or interruption.

**Not covered:**
- I did not run the whole file at 628d7ae5. The recorded whole-file rounds predate db6ed989's last edits. `rt.log` ends with test 329 ok and `rc 0`, and covers this file and `cc-isolated-functions.bats`. I read only its start and end.
- The hidden-cwd ownership rule (Claim 8) rests on kernel knowledge, because the brief forbids making such a process.

**For the orchestrator:** at 11:05 local a `sleep 300` (PID 2650054, parent 1) was alive. It came from the f1 reviewer's run of the pre-helper T88 (`f1/oldt/test/install-host.bats`), not from my probes. It is an ordinary process in a deleted directory, so no installer test refuses over it. I left it alone; it ends by itself within 5 minutes. I saw none of my own probes' sleeps in that listing, and `git status` in the worktree showed no changes.
