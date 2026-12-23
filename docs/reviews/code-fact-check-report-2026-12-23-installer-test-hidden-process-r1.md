Commit: cbfac005

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-23-installer-test-hidden-process (branch fix/installer-test-hidden-process)
**Scope:** main...HEAD: `test/install-host.bats`, `docs/working/research-2026-12-23-installer-test-hidden-process.md` ("RD"), six commit messages, six submitted claims. `docs/reviews/` was not checked.
**Checked:** 2026-12-23
**Total claims checked:** 36 (sub-claims counted separately)
**Summary:** 28 verified, 5 mostly accurate, 0 stale, 0 incorrect, 3 unverifiable

**Nothing is Incorrect.** The newest fix holds: 52 logged runs and my own runs of the final file left no process behind. Two points are new in this run:
- **Claim 20b:** the old T88 loses its process to TERM only if the signal lands before the installer starts.
- **Claim 31 (S3):** KILL to the test's shell has a small gap before `setpriv` takes effect.

**Paths:** `P` = `/tmp/claude-1000/s/660792527168/scratchpad/2026-12-23-installer-test-hidden-process`, `G` = `P/g1`, `O` = `/tmp/claude-1000/s/660792527168/scratchpad/dev-cycle-orchestrator`, `M` = `/tmp/claude-1000/s/660792527168/scratchpad/2026-12-23-mod-check-at-launch`.

**Execution provenance.** All exited 0. Each script changes to `G` (or a copy under it) itself. The copies come from `git archive cbfac005`.

| ID | Command | Started (UTC, 2026-12-23) | Output |
|---|---|---|---|
| E1 | `timeout 580 bash G/run1.sh` (changed installers, broken helpers, `start_bg` edge cases) | 19:27:25 | `G/run1.log` |
| E2 | `timeout 100 bash G/kern.sh` (kernel behaviour, fd 3) | 19:28:13 | `G/kern.log` |
| E3 | `timeout 560 python3 G/intr.py` (signals) | 19:28:48 | `G/intr.log` |
| E4 | `timeout 400 bash G/run2.sh` (six at once; outside reader; main's T88 and T91 only) | 19:30:30 | `G/run2.log` |
| E5 | `timeout 200 python3 G/run3.py` (main's T88, TERM) | 19:31:46 | `G/run3.log` |
| E6 | `timeout 80 bash G/last.sh` (order of mirror and install) | 19:32:35 | `G/last.log` |

I started no process with a hidden cwd and never ran the old T92. `docs/reviews/hallucination-patterns.md`: I read its opening entries only (first 40 lines, long lines cut), and none of those matches a claim here.

---

## Claim 1: start_bg/stop_bg: "set BG to its PID once it is running … teardown does that for a test that failed or was interrupted, and the kernel stops the process if the test's shell dies without a teardown (--pdeathsig)"

**Location:** `test/install-host.bats:86-90`
**Type:** Behavioral / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers normal end, failure, INT, TERM and KILL once `setpriv` has run, and a process that dies early; does not cover the test's shell being killed before `setpriv` has set the signal (Claim 31).
**Legibility-target:** none needed

- `teardown() { stop_bg` (`:142-143`) runs in the test's shell, where `BG_RUNNING=$BG` was set (`:96`).
- Early death: `kill -0 "$BG" 2>/dev/null || break` (`:100`). It returned 1 with its message in about 0.01 s.
- E3: 45 runs of the unmodified T88, T91 and T92 under five signals were all clean.

**Evidence:** `test/install-host.bats:86-148`; E1 (`G/run1.log`, `## edge`); E3 (`G/intr.log`)

---

## Claim 2: "The PID to stop is kept in a variable, not in $S: TERM to bats deletes $S while the test runs on. fd 3 is closed so bats does not wait on the process."

**Location:** `test/install-host.bats:91-92`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers bats 1.8.2 as installed here; does not establish other bats versions.
**Legibility-target:** none needed

- bats' exit trap runs `rm -rf "$BATS_RUN_TMPDIR"` (`/usr/libexec/bats-core/bats:304`). `P/f1/hang.log` shows a live test whose helper's cwd is "(deleted)".
- fd 3: a test with a background `sleep 6` took 6 s with fd 3 open and 0 s with it closed.

**Evidence:** `/usr/libexec/bats-core/bats:291-310`; `P/f1/hang.log`; E2 (`G/kern.log`)

---

## Claim 3: T91's and T92's last check: "The output lists other sessions' command lines, so judge by what was staged" (nothing staged means nothing installed)

**Location:** `test/install-host.bats:1639-1640`, `:1695`
**Type:** Behavioral / Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the `--yes` path on a fresh fake repo; "staged" means the mirror `devcontainer-config/claude-home`, not the private temp stage, which is written slightly earlier.
**Legibility-target:** none needed

- `mkdir "$SRC/claude-home"` (`devcontainer-config/install.sh:518`) precedes `mkdir -p "$DEST" "$BIN_DIR"` in the same function. The host target runs after that function.
- E6 logged every `cp`: the first had the mirror and no destination, and none had a destination without the mirror.
- Output listing: one T92-style refusal listed 33 processes, 32 of them not the test's.

**Evidence:** `devcontainer-config/install.sh:481-600`, `:1506-1514`; E1; E6

---

## Claim 4: in_landlock: "The kernel then refuses it /proc/<pid>/cwd of every process outside the domain, and changes nothing for any other reader"

**Location:** `test/install-host.bats:1643-1645`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers cwd reads on this kernel (6.18, Landlock ABI 7); "every" rests on the kernel's ptrace rule as known, not on a sweep.
**Legibility-target:** none needed

Inside the domain: `readlink: /proc/4011353/cwd: Permission denied`. An outside reader read the same link, and the domain could read its own child.

**Evidence:** E2 (`G/kern.log`)

---

## Claim 5: "A domain must handle some right; this one handles making block devices, which no test does"

**Location:** `test/install-host.bats:1645-1646`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the 8-byte ruleset used here; as a statement about Landlock in general it needs "or a scope", since a scope-only ruleset was accepted on ABI 7.
**Legibility-target:** none needed

A zero-rights ruleset fails with "No message of desired type"; `1 << 11` succeeds. No `mknod` or `makedev` in the file (paraphrased — no quote available because the claim is an absence of matches).

**Evidence:** `test/install-host.bats:1655`; E2

---

## Claim 6: "It also refuses renames and links from one directory to another"

**Location:** `test/install-host.bats:1646-1647`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers rename(2) and link(2); `mv` still succeeds because it falls back to copying.
**Legibility-target:** none needed

`rename [Errno 18] Invalid cross-device link`; `ln` failed the same way. A rename within one directory worked.

**Evidence:** E2

---

## Claim 7: "Exits 77, with the error, only where the kernel or a seccomp filter does not offer Landlock"

**Location:** `test/install-host.bats:1648-1649`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the helper's own exits; a wrong syscall number would also give ENOSYS and so 77, and EPERM was read, not provoked.
**Legibility-target:** none needed

`sys.exit(77 if err in (errno.ENOSYS, errno.EOPNOTSUPP, errno.EPERM) else 1)` (`:1660`). E1: a missing syscall skips; ENOMSG and EINVAL fail.

**Evidence:** `test/install-host.bats:1651-1664`; E1

---

## Claim 8: T92's header: it used to hide its cwd from every reader, so other tests were refused; now only this test's unmodified installer is kept from reading, because of the domain

**Location:** `test/install-host.bats:1666-1671`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** The old behaviour rests on saved logs; the new behaviour was run.
**Legibility-target:** none needed

- Old: `P/r1.log` shows other tests refused over a hidden process.
- New: T92 never edits `$INSTALL`, and `fake_repo` copies it from the checkout. With the domain never entered, T92's installer went ahead and the test failed. So the refusal comes from the domain.

**Evidence:** `P/r1.log`; `test/install-host.bats:1672-1696`; E1 (`h_never`)

---

## Claim 9: "A process with a truly hidden cwd owns its /proc directory but not the files in it, so the scan must ask about the directory. No process here shows that."

**Location:** `test/install-host.bats:1678-1679`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Rests on knowledge of Linux `task_dump_owner()` in `fs/proc/base.c`; not reproduced, as the brief requires. A few mode-0555 subdirectories also stay the user's.
**Legibility-target:** none needed

The kernel gives a non-dumpable task's `/proc` entries to root, except directories with mode 0555, such as `/proc/<pid>` (paraphrased — no quote available because the kernel source is not in this sandbox). The scan asks `[ -O "$d" ] || continue` with `$d` as the directory (`devcontainer-config/install.sh`, `procs_in_checkout`).

**Evidence:** `devcontainer-config/install.sh:1328-1345`; `test/install-host.bats:1680`

---

## Claim 10: "The second sleep is inside the domain, so the installer can place it: it must refuse over a process it cannot place, not only when it can place none"; the wrapper starts and stops it

**Location:** `test/install-host.bats:1684-1687`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the running case and all five signals with the installer delayed; does not establish that T92 notices if the second sleep itself dies early.
**Legibility-target:** none needed

An installer changed to refuse only when it read no other process passed T91 and failed T92. The wrapper ends with `kill "$!"; exit "$rc"` (`:1687`). E3's delayed runs saw both sleeps, and both went.

**Evidence:** E1 (`m_onlynone`); E3 (`slow.bats` rows)

---

## Claim 11: RD section 1 and intro: five tests failed in the reproduction, at the quoted assertions; the build disturbed two of the cycle's runs, perhaps a third

**Location:** RD:12-22
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Read from saved logs; the reproduction was not rerun, as the brief requires.
**Legibility-target:** none needed

`P/r1.log` has the five failures and assertions. `O/health15.txt` and `O/install15-1.txt` name this build's processes. `O/install15-2.txt` shows only T93 and no output.

**Evidence:** `P/repro.sh`; `P/r1.log`; `O/health15.txt:2938-2947`; `O/install15-1.txt`; `O/install15-2.txt:94`

---

## Claim 12a: RD section 2: files run side by side with each file's tests serial; `--jobs` alone also runs tests within a file side by side; T93 and T94 failed in all three runs; the hidden process was seen in at most two samples, 0.1 to 0.2 s apart

**Location:** RD:26-28
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the behaviour and the three logs; not the commands that produced them (12b).
**Legibility-target:** none needed

- `bats_args+=(--jobs "$jobs" --no-parallelize-within-files)` (`scripts/run-tests.sh:517`).
- T93 and T94 are "not ok" in all three logs. `P/mon.log` pairs are 0.13 to 0.20 s apart.
- One of the three also shows T9, T85 and T86 failing, which the doc does not mention. T9 failed for another reason ("not a git repository").

**Evidence:** `M/fcr1/o-install-host.log:94-97`; `M/fcr1/install-host-rerun.log:35-38`; `M/fcr3/other-bats.log:373-376`; `P/mon.log`

---

## Claim 12b: "The failing runs called `bats --jobs 8` or `--jobs 4` directly"

**Location:** RD:26
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the three reviewers' commands only; the cycle's own reruns are recorded as `--jobs 4` in `O/iter16.py:90`.
**Legibility-target:** for-author

The doc says the commands are in transcripts, which this brief excludes. The logs do not record them (paraphrased — no quote available because the claim is an absence in the logs).

**Evidence:** the three logs in Claim 12a

---

## Claim 13: RD section 3: the table, the cycle's later logs, and T93's earlier failure

**Location:** RD:30-47
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers what the logs show; the cause of T30, T93 and T94 stays inferred, as the doc says.
**Legibility-target:** none needed

- T84 and T101 name a `t92-hidden` process; T30, T93 and T94 do not show the refusal.
- T52 failed at 331c608e and names this build. In the first rerun T93, T94, T95 and T100 to T105 failed; T94 printed "First install" from its second run.
- "Eight full runs" is now a floor: the logs hold 16 side-by-side runs and one serial run, all clean.

**Evidence:** `O/health15.txt:1`, `:2938-2947`; `O/install15-1.txt:94-851`; `docs/working/research-2026-12-23-clock-step-tests.md` section 5

---

## Claim 14: RD section 4: constraints, options table, Landlock paragraph

**Location:** RD:49-77
**Type:** Architectural / Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the checkable cells; "8 dominates 7" is judgment, and the "prior pruning grep" names no files, so it was not checked.
**Legibility-target:** none needed

`unshare` fails here with "Operation not permitted". `[ -O "$d" ] || continue` skips other users. `test/cc-isolated-functions.bats` runs the installer in eight tests and is outside the brief's paths.

**Evidence:** E2; `devcontainer-config/install.sh:1328-1345`; `test/cc-isolated-functions.bats:881-1000`

---

## Claim 15: RD "What T92 no longer shows"

**Location:** RD:79-84
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** The kernel half carries Claim 9's limit; "the old T92 passed here today" is from logs.
**Legibility-target:** none needed

`P/pA.log` and `P/pB.log` show the old T92 "ok". T92 checks only that the ownership line exists: `grep -qF '[ -O "$d" ] || continue' "$INSTALL"` (`test/install-host.bats:1680`).

**Evidence:** `P/pA.log`; `P/pB.log`; E1

---

## Claim 16: RD section 5 results table (except the first watcher row) and the later rounds

**Location:** RD:88-100
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Whole-file rounds are from logs, not rerun; the changed installers, the skip and six-at-once were rerun at cbfac005.
**Legibility-target:** none needed

- 12 passes in `n92.log`, 45 in `n5.log`. `pairs.log`: 8 × 105 = 840, load 21.58 to 26.60.
- `pairs2.log`: 420, load 24.93 and 25.86. `pairs3.log`: 420, load 16.69 and 19.28. Its watcher log is empty.
- All five changed installers fail T92. T91 misses "only when another can be read" and the file-owner one.
- Six at once, three times: 18 ok. The skip text matches word for word.

**Evidence:** `P/n92.log`; `P/n5.log`; `P/pairs.log`; `P/pairs2.log`; `P/pairs3.log`; `P/mon2.log`; E1; E4

---

## Claim 17: "A watcher for hidden processes during those rounds | saw none" (the first four rounds)

**Location:** RD:92
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers only the first four rounds; the two later watcher logs exist and are empty.
**Legibility-target:** for-author

`pairs.sh` writes `> mon2.log` on every call, so later runs overwrote that log.

**Evidence:** `P/pairs.sh`; `P/mon2.log`; `P/mon2-9d0ab767.log`

---

## Claim 18: RD "Stopping processes": TERM and INT to the group and KILL to the test left nothing; the second process the same

**Location:** RD:102
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all three tests and T92's second process; same gap as Claim 1 for a KILL before `setpriv` takes effect.
**Legibility-target:** none needed

E3 was clean in every such run. After KILL to T92's shell with the installer delayed, the second sleep went after 3.3 s, when its wrapper finished.

**Evidence:** E3; `P/f3/logs/intr.log`

---

## Claim 19: RD "TERM to bats alone is harder…": PID file, wait of up to 300 s, 8 of 30 runs, 52 runs left nothing

**Location:** RD:104
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers signals sent after the sleep first appears; not signals sent before it.
**Legibility-target:** none needed

- `P/f1/hang.log`: 8 LEFT and 22 clean among the unmodified runs.
- `P/term52.log`: 52 lines, all "clean" (34 for T88, 9 each for T91 and T92). Six of them had a 2 s pause added.
- The file those runs used is byte-identical to cbfac005's. `term52.log` is a copy of `hang2.log`, not a second set of runs.
- E3: 16 more TERM runs were clean.

**Evidence:** `P/term52.log`; `P/hang2.py`; `P/h/base/test/install-host.bats`; `P/f1/hang.log`; E3

---

## Claim 20a: "Before the helper, … KILL left the process running"

**Location:** RD:104
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers main's T88 and T91; the old T92 was not run.
**Legibility-target:** none needed

KILL to the test left the sleep in 4 of 4 runs, watched for 6 s each.

**Evidence:** E4 (`G/run2.log`)

---

## Claim 20b: "Before the helper, TERM to bats alone … left the process running"

**Location:** RD:104
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers main's T88 and T91; does not establish why the old test ends early in the failing case.
**Legibility-target:** for-author

It happens only if the signal lands before the installer run starts.
- **Unmodified:** 0 of 17 T88 runs and 0 of 5 T91 runs left it. The old test kept its PID in a variable too: `kill "$helper"`.
- **Pause added before the installer run:** left (1 of 1). The earlier reviewers' "left" results also used such a pause (`sleep 25`, `sleep 6`).
- **Pause added after the installer run:** clean.

Precise version: "could leave the process running, if the signal came before the installer started; KILL always did."

**Evidence:** E4; E5 (`G/run3.log`); `P/fc1/tree/test/oldpark.bats`; `P/f3/o/test/old88.bats`

---

## Claim 21a: RD time table: sums, end loads, before-times, 1.7 s, 58 s and 63 to 86 s

**Location:** RD:106-116
**Type:** Performance / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers figures with a log; not those in 21b.
**Legibility-target:** none needed

- Sums 258.7, 254.2 and 279.6 s. Three tests together 2.73, 2.99 and 1.74 s. Old T92 422 and 315 ms.
- `serial.load`: 9.34, then 10.76 with a 5-minute 17.75.
- `f1.log`: 57.6 s, inside the time of the cycle's `--jobs 4` rerun. Pairs: 62.7 to 86.2 s.

**Evidence:** `P/pA.log`; `P/pB.log`; `P/serial.log`; `P/serial.load`; `P/f1.log`; `P/pairs*.log`; `O/iter16.py:90`

---

## Claim 21b: load "about 10 and 11" before; T92 "0.42 to 0.59 s, three runs"; "load 9 at the start"

**Location:** RD:111, :113, :114
**Type:** Performance / Reference
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers these three figures only.
**Legibility-target:** for-author

No log holds them. They are plausible: my T92 took 370 ms on a quiet start, and other logs show up to about 1.9 s under load.

**Evidence:** E1 (`## base`); absence in `P/*.log`

---

## Claim 22: RD section 6: no other test starts a process the check would refuse in another test; at least five `cc-isolated-functions.bats` tests failed when blocked

**Location:** RD:118-122
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the doc's search terms over `test/`; the blocked runs are from a reviewer's saved log.
**Legibility-target:** none needed

The hits are `setsid` and long sleeps with readable cwds outside any other test's fake repo (paraphrased — no quote available because it covers some 15 hits in 9 files). `P/f1/run3.log` shows all eight blocked tests failing.

**Evidence:** `test/init-firewall-rules.bats:908`; `test/cc-isolated-functions.bats:2975`; `test/scripts/run-tests.bats:107`; `P/f1/run3.log`

---

## Claim 23: RD "What exists", "Invariants" and "Prior art"

**Location:** RD:124-137
**Type:** Architectural / Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the scan's exemptions, the four gate calls, the unchanged installer and the `setpriv` need.
**Legibility-target:** none needed

`agent_gate` is called at `install.sh:1506` (startup), `:574` and `:1130` (after prompts), and `:848` (before host staging). The diff of `devcontainer-config` against main is empty. Without `setpriv`, `start_bg` fails and names it.

**Evidence:** `devcontainer-config/install.sh:574`, `:848`, `:1130`, `:1328-1345`, `:1506`; `test/install-host.bats:150-152`; E1

---

## Claim 24: RD Plan and Gotchas, and the drafted failure-pattern entry

**Location:** RD:139-172
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the skip conditions, the FP-174 grep, the override-log citation and the entry's grammar and vocabulary.
**Legibility-target:** none needed

The grep gives one hit, FP-174 (`docs/failure-patterns.md:316`). `race-condition` is at `:39` and `remove-the-path` at `:99`. Override log row 111 is `review/q086`, C5, dated 2026-09-28.

**Evidence:** `docs/failure-patterns.md:39`, `:99`, `:316`; `docs/reviews/override-log.md:111`; `test/install-host.bats:1674-1676`

---

## Claim 25: Commit 62197a5a: "it skips, with the errno"

**Location:** commit 62197a5a
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers this phrase; the rest of the message is true at the branch tip. At that commit "stopped when … interrupted" had the T88 exception that cbfac005 fixes.
**Legibility-target:** for-author

It prints the error's text ("Function not implemented"), not the number. Already accepted as rubric row A12.

**Evidence:** `test/install-host.bats:1659`; E1

---

## Claim 26: Commits 9eb17b46, 9d0ab767, 628d7ae5 and cbfac005

**Location:** the four commit messages
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers their behaviour and figures; "found by the fix-drift check" has no log here.
**Legibility-target:** none needed

Size at 628d7ae5: 84 + 33 = 117 lines. The 52 runs and 8 of 30 are in Claim 19. The "read no other process" installer is in Claim 10.

**Evidence:** `git diff --numstat main 628d7ae5 -- test/install-host.bats`; E1; `P/term52.log`; `P/f1/hang.log`

---

## Claim 27a: Commit db6ed989, except its statement on skipping

**Location:** commit db6ed989
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers "judge by effect", the 60 s wait, the early stop, and five changed installers failing T92.
**Legibility-target:** none needed

`seq 600` with `sleep 0.1` gives at least 60 s (`test/install-host.bats:98-101`). All five changed installers fail T92 and the real one passes.

**Evidence:** E1

---

## Claim 27b: "T92 skips only on the three errors that mean Landlock is not offered"

**Location:** commit db6ed989
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the commit message only; the research doc already names the extra case.
**Legibility-target:** for-author

T92 also skips without `ctypes`: `|| skip "python3 ctypes unavailable"` (`test/install-host.bats:1674`). Already rubric row A9.

**Evidence:** `test/install-host.bats:1674-1676`

---

## Claim 28: T93 and T94 print the installer's output before their first check

**Location:** RD:45; commit 62197a5a
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the first installer run of each test.
**Legibility-target:** none needed

Each has `echo "$output"` directly after its first `run_pty`.

**Evidence:** `test/install-host.bats`, T93 and T94

---

## Submitted claims

## Claim 29: S1. "T92 fails when the installer skips every unreadable process, and when it refuses only if a completed scan read no other process"

**Submitted by:** critic not named in the brief
**Location:** `test/install-host.bats:1672-1696`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers one implementation of each change; not every possible wrong installer.
**Legibility-target:** none needed

Both failed at `[ "$status" -eq 1 ]`.

**Evidence:** E1 (`m_skip`, `m_onlynone`)

---

## Claim 30: S2. "A Landlock helper that passes an invalid attribute, or never enters the domain, makes T92 fail and not skip"

**Submitted by:** critic not named in the brief
**Location:** `test/install-host.bats:1651-1664`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a zero right, an unknown bit, a short size and a skipped restrict call; a wrong syscall number does skip (ENOSYS).
**Legibility-target:** none needed

All four broken helpers gave "not ok".

**Evidence:** E1 (`h_zero`, `h_badbit`, `h_short`, `h_never`, `h_nosys`)

---

## Claim 31: S3. "After TERM to bats alone, INT or KILL to the group, or KILL to the test's shell, no `sleep 300` … outlives the installer run it accompanies"

**Submitted by:** critic not named in the brief
**Location:** `test/install-host.bats:93-140`, `:1686-1687`
**Type:** Error-handling
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Holds for every signal sent once the sleep is running; not for KILL to the test's shell before `setpriv` has set its death signal.
**Legibility-target:** for-author

- **Real file:** clean in all runs. No sleep was ever seen without an installer process beside it.
- **The gap:** I slowed `setpriv` with a stub and killed the test's shell in that window. The sleep survived with parent 1. The real window is short: `start_bg` normally finishes in milliseconds.
- **Effect:** an ordinary process with a readable cwd, gone within 300 s. No other test is refused over it.

Precise version: add "once `setpriv` has run".

**Evidence:** E3 (`G/intr.log`, `win.bats` row)

---

## Claim 32: S4. "A process of the same uid outside the domain can read the cwd of a process inside it, so T92 makes no other test's installer refuse"

**Submitted by:** critic not named in the brief
**Location:** `test/install-host.bats:1682-1687`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers ordinary readers; another T92's installer, in its own domain, cannot read it but is meant to refuse anyway.
**Legibility-target:** none needed

An outside `readlink` returned the cwd of a `sleep` inside a domain. `n5.log` and the paired rounds show no refusals beside T92.

**Evidence:** E4; `P/n5.log`; `P/pairs3.log`

---

## Claim 33: S5. "start_bg returns at once, with its message, when setpriv is missing or the directory does not exist"

**Submitted by:** critic not named in the brief
**Location:** `test/install-host.bats:93-135`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both cases; for a missing directory the message still asks about `setpriv`.
**Legibility-target:** none needed

Both returned 1 with the message, in 0.013 s and 0.010 s.

**Evidence:** E1 (`ZA`, `ZB`)

---

## Claim 34: S6. "T92s running at the same time do not break each other"

**Submitted by:** critic not named in the brief
**Location:** `test/install-host.bats:1672-1696`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers six at once, three times, from one checkout.
**Legibility-target:** none needed

18 ok, no skip.

**Evidence:** E4 (`G/six11.log` to `G/six36.log`)

---

## Claims Requiring Attention

### Incorrect
None.

### Stale
None.

### Mostly Accurate
- **Claim 20b** (RD:104): before the helper, TERM to bats alone left the process only if it landed before the installer started (0 of 22 unmodified runs). Say "could leave". Legibility-target: for-author
- **Claim 31 / S3** (`test/install-host.bats:93-140`): KILL to the test's shell before `setpriv` has run leaves the sleep. Add that qualifier if the claim is recorded. Legibility-target: for-author
- **Claim 25** (commit 62197a5a): the skip prints the error's text, not the errno. Already accepted (A12). Legibility-target: for-author
- **Claim 27b** (commit db6ed989): T92 also skips without `ctypes`. Fixed in the doc (A9). Legibility-target: for-author

### Unverifiable
- **Claim 12b** (RD:26): needs the reviewers' commands, which are only in transcripts. Legibility-target: for-author
- **Claim 17** (RD:92): the first four rounds' watcher log was overwritten. Legibility-target: for-author
- **Claim 21b** (RD:111, :113, :114): needs a log of the two loads and the three T92 times. Legibility-target: for-author

No Incorrect verdict, so nothing goes in the hallucination log.

## Goal-Alignment Note

- **Served:** the goal is a review before landing. On accuracy, nothing found should hold the merge. The main claims were run at cbfac005: only T92's installer is refused the read, T92 fails on all five changed installers, and the PID-variable fix works.
- **Optional before landing:** the one-word change for Claim 20b.
- **Not done:** I did not run the whole file, the old T92 or the reproduction, as the brief requires. Those rest on saved logs.
- **State left behind:** none of my probes is running, and `git status` in the worktree is clean. Other `sleep 300` processes were visible while I worked; they were not mine and I left them alone.
