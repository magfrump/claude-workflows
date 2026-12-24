# Code Fact-Check Report

**Commit:** cbfac005
**Replication:** k=3
**Repository:** claude-workflows, branch fix/installer-test-hidden-process
**Scope:** main...cbfac005: comments in `test/install-host.bats`, the six commit messages, `docs/working/research-2026-12-23-installer-test-hidden-process.md`, and six claims submitted by the critics (Claims 33 to 38)
**Checked:** 2026-12-23
**Total claims checked:** 41
**Summary:** 31 verified, 6 mostly accurate, 0 stale, 0 incorrect, 4 unverifiable

Merged from three runs, kept in git history at d0e40d88 as `-r1`, `-r2` and `-r3` of this file: run 1's text, the most severe verdict of the three, and the scope notes of the other two. "E1" and the like, and the short path names, are run 1's (see its header) unless a claim was found by run 2 or run 3 alone. A claim number inside a claim's text is that run's own number.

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

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers start, early death, stop, a killed parent and a deleted `$S`; T92's second process is not started by this helper (Claim 21)." · r3: "Covers start, early death, teardown and `--pdeathsig` for the `start_bg` process; does not cover a KILL in the moment between the fork and `setpriv`'s prctl, or T92's second process (Claim 5)."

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

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers start, early death, stop, a killed parent and a deleted `$S`; T92's second process is not started by this helper (Claim 21)." · r3: "Covers the deletion and the test shell being alive after it; does not establish that the test then reaches its last line (Claim 21b). The fd 3 half is by reading (`3>&-`) and by the tests ending promptly."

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

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers `--yes` runs from the fixture repo, where the directory starts absent; does not hold for an installer changed to stop making the mirror." · r3: "Covers "nothing staged means nothing installed" for a `--yes` run without a terminal; an installer that stopped for another reason before staging would also leave nothing staged, which the status and message checks cover."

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

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers this kernel (6.18, Landlock ABI 7) and this 8-byte ruleset; a ruleset with only a newer `scoped` field was also accepted, so "must handle some right" is strict only for the form used here." · r3: "Covers this kernel (6.18). The refusal is wider than the comment says: `exe`, `root`, `fd/*`, `environ` and `maps` are refused too, while `cmdline`, `status` and `stat` stay readable. Does not establish behaviour on other kernels."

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

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers this kernel (6.18, Landlock ABI 7) and this 8-byte ruleset; a ruleset with only a newer `scoped` field was also accepted, so "must handle some right" is strict only for the form used here." · r3: "Covers this kernel (6.18). The refusal is wider than the comment says: `exe`, `root`, `fd/*`, `environ` and `maps` are refused too, while `cmdline`, `status` and `stat` stay readable. Does not establish behaviour on other kernels."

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

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers this kernel (6.18, Landlock ABI 7) and this 8-byte ruleset; a ruleset with only a newer `scoped` field was also accepted, so "must handle some right" is strict only for the form used here." · r3: "Covers this kernel (6.18). The refusal is wider than the comment says: `exe`, `root`, `fd/*`, `environ` and `maps` are refused too, while `cmdline`, `status` and `stat` stay readable. Does not establish behaviour on other kernels."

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

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers the helper's own exits; a wrapped command that itself exits 77 would look the same, but T92 probes with `true`." · r3: "Covers the helper's own exits; ENOSYS was run, EOPNOTSUPP and EPERM were read only. A command that itself exits 77 would pass through, but T92 tests 77 only with `true`."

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

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers readers of the same user without special rights ("every reader" leaves out root); the old behaviour is from logs." · r3: "Covers the unmodified installer, the refusal's cause and other readers; "used to" rests on main's code and the old logs, not a rerun."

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

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Rests on proc(5) and the kernel's `task_dump_owner` as I know them, as the brief directs; not tested on such a process." · r3: "Rests on kernel knowledge plus indirect log evidence; not tried live, as the brief requires."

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

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers normal runs and the signals in Claim 8a; after KILL to the test's shell it lives until the installer ends, not less." · r3: "Covers placement, the start and stop by the wrapper, and the reason for the second process; "must not name" is checked by PID only."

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

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers the logged run and the names in the cycle's logs; the reproduction was not rerun (forbidden here)." · r3: "Covers the saved log and script; not rerun, by instruction."

---

## Claim 12: RD section 2: files run side by side with each file's tests serial; `--jobs` alone also runs tests within a file side by side; T93 and T94 failed in all three runs; the hidden process was seen in at most two samples, 0.1 to 0.2 s apart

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

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers the runner's flags and the logs; does not establish the exact lifetime of the old process." · r3: "Covers these three facts; not the `--jobs` values (10b)."

---

## Claim 13: "The failing runs called `bats --jobs 8` or `--jobs 4` directly"

**Location:** RD:26
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the three reviewers' commands only; the cycle's own reruns are recorded as `--jobs 4` in `O/iter16.py:90`.
**Legibility-target:** for-author

The doc says the commands are in transcripts, which this brief excludes. The logs do not record them (paraphrased — no quote available because the claim is an absence in the logs).

**Evidence:** the three logs in Claim 12a

**Replicate verdicts:** r1=Unverifiable · r2=Unverifiable · r3=Unverifiable
**Replicate annotations:** r2: "Covers only the commands used; the effect of `--jobs` within a file is not in doubt." · r3: "Covers the commands only; the doc itself cites transcripts, which I was told not to search."

---

## Claim 14: RD section 3: the table, the cycle's later logs, and T93's earlier failure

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

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers what the logs show; does not prove the cause for T30, T93 and T94, which the doc says itself." · r3: "Covers which tests failed and what they printed; that both T92s ran "in that minute" is supported by file times only."

---

## Claim 15: RD section 4: constraints, options table, Landlock paragraph

**Location:** RD:49-77
**Type:** Architectural / Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the checkable cells; "8 dominates 7" is judgment, and the "prior pruning grep" names no files, so it was not checked.
**Legibility-target:** none needed

`unshare` fails here with "Operation not permitted". `[ -O "$d" ] || continue` skips other users. `test/cc-isolated-functions.bats` runs the installer in eight tests and is outside the brief's paths.

**Evidence:** E2; `devcontainer-config/install.sh:1328-1345`; `test/cc-isolated-functions.bats:881-1000`

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers the factual cells I could test (options 3, 5, 7, 8 and 9); does not judge the choice, and the "prior pruning grep" names no file, so it was not repeated." · r3: "Covers the checkable cells; options 4, 6, 7 and 10 are design reasoning, and the "no matches found" grep was not reproduced."

---

## Claim 16: RD "What T92 no longer shows"

**Location:** RD:79-84
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** The kernel half carries Claim 9's limit; "the old T92 passed here today" is from logs.
**Legibility-target:** none needed

`P/pA.log` and `P/pB.log` show the old T92 "ok". T92 checks only that the ownership line exists: `grep -qF '[ -O "$d" ] || continue' "$INSTALL"` (`test/install-host.bats:1680`).

**Evidence:** `P/pA.log`; `P/pB.log`; E1

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers what T92 checks now, and the kernel facts from known documentation; the kernel facts were not tested on a hidden process." · r3: "Covers the two losses and the remaining proof; the kernel facts themselves are as in Claim 7."

---

## Claim 17: RD section 5 results table (except the first watcher row) and the later rounds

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

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers all rows except the two in Claim 7b; the whole-file rounds were read from logs, not rerun." · r3: "Covers pass, fail and skip counts and loads; for "six at once, three times" only the last round's logs remain, so 6 of 18 are on record, and my own 24 passes support the rest."

---

## Claim 18: "A watcher for hidden processes during those rounds | saw none" (the first four rounds)

**Location:** RD:92
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers only the first four rounds; the two later watcher logs exist and are empty.
**Legibility-target:** for-author

`pairs.sh` writes `> mon2.log` on every call, so later runs overwrote that log.

**Evidence:** `P/pairs.sh`; `P/mon2.log`; `P/mon2-9d0ab767.log`

**Replicate verdicts:** r1=Unverifiable · r2=Unverifiable · r3=Unverifiable
**Replicate annotations:** r2: "Covers only the recorded figures; the behaviour itself holds in later evidence." · r3: "The later two pairs of rounds are confirmed; the first four rounds are not, because their watcher log was overwritten."

---

## Claim 19: RD "Stopping processes": TERM and INT to the group and KILL to the test left nothing; the second process the same

**Location:** RD:102
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all three tests and T92's second process; same gap as Claim 1 for a KILL before `setpriv` takes effect.
**Legibility-target:** none needed

E3 was clean in every such run. After KILL to T92's shell with the installer delayed, the second sleep went after 3.3 s, when its wrapper finished.

**Evidence:** E3; `P/f3/logs/intr.log`

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers T88, T91 and T92 under TERM, INT and KILL to the group, TERM to bats, and KILL to the test's shell; does not cover a KILL landing in the instant between the fork and `setpriv` taking effect." · r3: "Covers the `start_bg` process and, in the runs, both of T92's; after KILL to the test's shell the second one lives until its wrapper ends (up to 1.5 s in my held runs)."

---

## Claim 20: RD "TERM to bats alone is harder…": PID file, wait of up to 300 s, 8 of 30 runs, 52 runs left nothing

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

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers T88, T91 and T92 under TERM, INT and KILL to the group, TERM to bats, and KILL to the test's shell; does not cover a KILL landing in the instant between the fork and `setpriv` taking effect." · r3: "Covers these four facts. Six of the 52 used an edited copy with a 2 s pause, and in two (T92 at 0.30 and 0.35 s) the process was already gone at the first look after the signal."

---

## Claim 21: "Before the helper, … KILL left the process running"

**Location:** RD:104
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers main's T88 and T91; the old T92 was not run.
**Legibility-target:** none needed

KILL to the test left the sleep in 4 of 4 runs, watched for 6 s each.

**Evidence:** E4 (`G/run2.log`)

**Replicate verdicts:** r1=Verified · r2=Verified (part of a compound claim) · r3=Verified (part of a compound claim)
**Replicate annotations:** r2: "Covers main's T88 and T91; the old T92 was not run." · r3: "Covers main's T88 only; the old T91 and T92 were not run."

---

## Claim 22: "Before the helper, TERM to bats alone … left the process running"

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

**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** r2: "Covers main's T88 and T91; the old T92 was not run." · r3: "Covers main's T88 only; the old T91 and T92 were not run."

---

## Claim 23: RD time table: sums, end loads, before-times, 1.7 s, 58 s and 63 to 86 s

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

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers the sums, the single-test times from the whole-file runs, the "after" loads and the 58 s and 63 to 86 s rows; supports no before/after speed claim, which the doc also disclaims." · r3: "Covers the figures below; not those in Claim 23."

---

## Claim 24: load "about 10 and 11" before; T92 "0.42 to 0.59 s, three runs"; "load 9 at the start"

**Location:** RD:111, :113, :114
**Type:** Performance / Reference
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers these three figures only.
**Legibility-target:** for-author

No log holds them. They are plausible: my T92 took 370 ms on a quiet start, and other logs show up to about 1.9 s under load.

**Evidence:** E1 (`## base`); absence in `P/*.log`

**Replicate verdicts:** r1=Unverifiable · r2=Unverifiable · r3=Unverifiable
**Replicate annotations:** r2: "Covers the figures with no log; does not suggest they are wrong." · r3: "Covers figures no log I found holds. The overlap is supported by file times, and the earlier reports derive 57.6 s and loads near these from sources I did not open."

---

## Claim 25: RD section 6: no other test starts a process the check would refuse in another test; at least five `cc-isolated-functions.bats` tests failed when blocked

**Location:** RD:118-122
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the doc's search terms over `test/`; the blocked runs are from a reviewer's saved log.
**Legibility-target:** none needed

The hits are `setsid` and long sleeps with readable cwds outside any other test's fake repo (paraphrased — no quote available because it covers some 15 hits in 9 files). `P/f1/run3.log` shows all eight blocked tests failing.

**Evidence:** `test/init-firewall-rules.bats:908`; `test/cc-isolated-functions.bats:2975`; `test/scripts/run-tests.bats:107`; `P/f1/run3.log`

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers the listed search words under `test/`; does not cover a helper program that hides its own cwd without them." · r3: "Covers the listed words in `test/` and eight installer tests; a process hidden by some other means would not be found by these words."

---

## Claim 26: RD "What exists", "Invariants" and "Prior art"

**Location:** RD:124-137
**Type:** Architectural / Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the scan's exemptions, the four gate calls, the unchanged installer and the `setpriv` need.
**Legibility-target:** none needed

`agent_gate` is called at `install.sh:1506` (startup), `:574` and `:1130` (after prompts), and `:848` (before host staging). The diff of `devcontainer-config` against main is empty. Without `setpriv`, `start_bg` fails and names it.

**Evidence:** `devcontainer-config/install.sh:574`, `:848`, `:1130`, `:1328-1345`, `:1506`; `test/install-host.bats:150-152`; E1

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers the branch diff and `setpriv` being absent; does not cover a `setpriv` too old for `--pdeathsig` beyond "it fails with the message"." · r3: "Covers the diff and the missing-`setpriv` message for all three tests."

---

## Claim 27: RD Plan and Gotchas, and the drafted failure-pattern entry

**Location:** RD:139-172
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the skip conditions, the FP-174 grep, the override-log citation and the entry's grammar and vocabulary.
**Legibility-target:** none needed

The grep gives one hit, FP-174 (`docs/failure-patterns.md:316`). `race-condition` is at `:39` and `remove-the-path` at `:99`. Override log row 111 is `review/q086`, C5, dated 2026-09-28.

**Evidence:** `docs/failure-patterns.md:39`, `:99`, `:316`; `docs/reviews/override-log.md:111`; `test/install-host.bats:1674-1676`

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers the grep, FP-174, override-log C5 and the two category words; does not judge whether the entry is worth adding." · r3: "Covers the form and both words; not whether they are the best fit."

---

## Claim 28: Commit 62197a5a: "it skips, with the errno"

**Location:** commit 62197a5a
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers this phrase; the rest of the message is true at the branch tip. At that commit "stopped when … interrupted" had the T88 exception that cbfac005 fixes.
**Legibility-target:** for-author

It prints the error's text ("Function not implemented"), not the number. Already accepted as rubric row A12.

**Evidence:** `test/install-host.bats:1659`; E1

**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** r2: "Covers these two phrases at that commit; the message's other statements hold (Claims 1, 15, 19), and the first phrase is true at cbfac005." · r3: "Covers what the skip prints. Already accepted as rubric A12."

---

## Claim 29: Commits 9eb17b46, 9d0ab767, 628d7ae5 and cbfac005

**Location:** the four commit messages
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers their behaviour and figures; "found by the fix-drift check" has no log here.
**Legibility-target:** none needed

Size at 628d7ae5: 84 + 33 = 117 lines. The 52 runs and 8 of 30 are in Claim 19. The "read no other process" installer is in Claim 10.

**Evidence:** `git diff --numstat main 628d7ae5 -- test/install-host.bats`; E1; `P/term52.log`; `P/f1/hang.log`

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers the mechanism, "up to 300 s", 52 runs and 8 of 30; the 300 s bound follows from `sleep 300` and was not waited out." · r3: "Covers the size, the counts and the mechanism; not that a drift check found the plan line."

---

## Claim 30: Commit db6ed989, except its statement on skipping

**Location:** commit db6ed989
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers "judge by effect", the 60 s wait, the early stop, and five changed installers failing T92.
**Legibility-target:** none needed

`seq 600` with `sleep 0.1` gives at least 60 s (`test/install-host.bats:98-101`). All five changed installers fail T92 and the real one passes.

**Evidence:** E1

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified (part of a compound claim)
**Replicate annotations:** r2: "Covers the effect check, the ownership check, the wait and "each of five changed installers"." · r3: "Covers this sentence; the rest of the message is Verified. Already noted as rubric A9."

---

## Claim 31: "T92 skips only on the three errors that mean Landlock is not offered"

**Location:** commit db6ed989
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the commit message only; the research doc already names the extra case.
**Legibility-target:** for-author

T92 also skips without `ctypes`: `|| skip "python3 ctypes unavailable"` (`test/install-host.bats:1674`). Already rubric row A9.

**Evidence:** `test/install-host.bats:1674-1676`

**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** r2: "Covers T92's skip conditions; RD:141 states them correctly." · r3: "Covers this sentence; the rest of the message is Verified. Already noted as rubric A9."

---

## Claim 32: T93 and T94 print the installer's output before their first check

**Location:** RD:45; commit 62197a5a
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the first installer run of each test.
**Legibility-target:** none needed

Each has `echo "$output"` directly after its first `run_pty`.

**Evidence:** `test/install-host.bats`, T93 and T94

**Replicate verdicts:** r1=Verified · r2=— · r3=— · single-replicate detection
**Replicate annotations:** none

---

## Claim 33: S1. "T92 fails when the installer skips every unreadable process, and when it refuses only if a completed scan read no other process"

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

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers one implementation of each change, with the installer's own lineage left out of "other"; not every way to write them." · r3: "Covers both changes, the second with the installer's own lineage not counted as "other"; not every other way to weaken the scan."

---

## Claim 34: S2. "A Landlock helper that passes an invalid attribute, or never enters the domain, makes T92 fail and not skip"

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

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers an unknown right, a short size, an empty attribute, no restrict call, a bad descriptor and no `NO_NEW_PRIVS`; a wrong syscall number does skip (ENOSYS)." · r3: "Covers an empty attribute, an unknown right and a skipped `landlock_restrict_self`; a wrong size was tried on the helper alone. A wrong call number that does not exist does skip."

---

## Claim 35: S3. "After TERM to bats alone, INT or KILL to the group, or KILL to the test's shell, no `sleep 300` … outlives the installer run it accompanies"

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

**Replicate verdicts:** r1=Mostly accurate · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers 69 runs sampled about every 0.05 s, so "outlives" means by more than about 0.06 s; does not cover a KILL in the instant before `setpriv` takes effect." · r3: "Covers signals sent once the sleep, or `setpriv` starting it, was visible; not a KILL in the moment before `--pdeathsig` takes effect. After TERM or KILL to the shell, T92's second sleep lives until its installer run ends."

---

## Claim 36: S4. "A process of the same uid outside the domain can read the cwd of a process inside it, so T92 makes no other test's installer refuse"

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

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers installers running outside any domain; T91 and other T92s refuse over it, as they are meant to." · r3: "Covers this kernel and eight installer tests beside a held T92; not checkouts that still have the old T92."

---

## Claim 37: S5. "start_bg returns at once, with its message, when setpriv is missing or the directory does not exist"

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

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers both cases, run outside bats; for a missing directory the message still suggests `setpriv`, not the directory." · r3: "Covers both cases in all three tests; the message suggests `setpriv` in both, which is not the cause when the directory is missing."

---

## Claim 38: S6. "T92s running at the same time do not break each other"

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

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers six at once, twice, in separate bats runs; not higher numbers." · r3: "Covers up to eight at once on this machine."

---

## Claim 39: "If it holds, no installer test log names a process started by T92 again; one that does is counter-evidence."

**Location:** RD:77
**Type:** Invariant
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the literal wording; the intended point, that no other test is refused over T92's process, holds (Claim 35).

Two installer tests still name such a process by design, and print it when they fail:
- T92's own output names its `sleep 300`: `#            183979 sleep 300`.
- T91's scan is blind, so it lists every process of the user. It named an unrelated `183382 sleep 77` whose cwd is readable.

A log of either kind would be read as counter-evidence and is not. Precise version: "no installer test other than T91 and T92 is refused over a process started by T92".

**Evidence:** `G/show.log`, `test/install-host.bats:1626-1641`, `:1671-1696`

**Replicate verdicts:** r1=— · r2=Mostly accurate · r3=— · single-replicate detection
**Replicate annotations:** none

---

## Claim 40: "its orphaned test runs on to its end"

**Location:** RD:104
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers how far T88 gets after the signal; does not affect the fix, since `stop_bg` or `teardown` stops the process either way.
**Legibility-target:** for-author

The test does outlive bats, but it does not always reach its end. With T88's installer held for 2 s, the test stopped at the end of that `run`. My trace line before the `run` was written and the one after it was not, and the process was gone 1.8 s after the signal. Without the hold, T88 did go past `stop_bg`. Precise version: "its orphaned test runs on until a step needs the deleted directory, or to its end".

**Evidence:** E10 (screen output, no file); E7

**Replicate verdicts:** r1=— · r2=— · r3=Mostly accurate · single-replicate detection
**Replicate annotations:** none

---

## Claim 41: "found by the fix-drift check over 9eb17b46..db6ed989"

**Location:** commit 628d7ae5
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** Low
**Verification mode:** static
**Scope:** Covers only how the change was found, not its content.

I found no record of that check outside the message. A saved output would settle it.

**Evidence:** commit 628d7ae5

**Replicate verdicts:** r1=— · r2=Unverifiable · r3=— · single-replicate detection
**Replicate annotations:** r1: "found by the fix-drift check has no log here" · r3: "not that a drift check found the plan line"

---

## Claims Requiring Attention

### Incorrect
None.

### Stale
None.

### Mostly Accurate
- **Claim 22: "Before the helper, TERM to bats alone … left the process running"**
- **Claim 28: Commit 62197a5a: "it skips, with the errno"**
- **Claim 31: "T92 skips only on the three errors that mean Landlock is not offered"**
- **Claim 35: S3. "After TERM to bats alone, INT or KILL to the group, or KILL to the test's shell, no `sleep 300` … outlives the installer run it accompanies"**
- **Claim 39: "If it holds, no installer test log names a process started by T92 again; one that does is counter-evidence."**
- **Claim 40: "its orphaned test runs on to its end"**

### Unverifiable
- **Claim 13: "The failing runs called `bats --jobs 8` or `--jobs 4` directly"**
- **Claim 18: "A watcher for hidden processes during those rounds | saw none" (the first four rounds)**
- **Claim 24: load "about 10 and 11" before; T92 "0.42 to 0.59 s, three runs"; "load 9 at the start"**
- **Claim 41: "found by the fix-drift check over 9eb17b46..db6ed989"**

What was done about each is in the rubric beside this file.

## Escalations

None. All three runs report nothing that should hold the merge.

## Verdict stability

41 claims. 36 had the same verdict in every run that gave one, 4 came from one run alone, and 1 differed:

- Claim 35 (r1 numbering: 31): r1=Mostly accurate · r2=Verified · r3=Verified
