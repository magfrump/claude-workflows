# Code Fact-Check Report

Commit: 628d7ae5

**Repository:** /workspace/.worktrees/wt-2026-12-23-installer-test-hidden-process
**Scope:** main...628d7ae5: comments in test/install-host.bats, five commit messages, docs/working/research-2026-12-23-installer-test-hidden-process.md (docs/reviews/ excluded)
**Checked:** 2026-12-23
**Total claims checked:** 30
**Summary:** 24 verified, 3 mostly accurate, 0 stale, 0 incorrect, 3 unverifiable

No Incorrect or Stale claims. No claim matches a pattern in docs/reviews/hallucination-patterns.md, and there is nothing to add to it.

**Short names used below**
- `R` = docs/working/research-2026-12-23-installer-test-hidden-process.md
- `T` = test/install-host.bats
- `I` = devcontainer-config/install.sh
- `S` = /tmp/claude-1000/s/660792527168/scratchpad/2026-12-23-installer-test-hidden-process
- `L` = `S`/f3/logs (my captured output)

**Provenance of executed claims.** All ran 2026-12-23, 19:01:45Z to 19:05:55Z, on kernel 6.18.58.1 WSL2 with Bats 1.8.2. Load was about 22 when the timings were taken.

| Log | Command | cwd | Exit |
|---|---|---|---|
| base.log | `timeout 100 bats -T --show-output-of-passing-tests -f '^T(88\|91\|92) ' test/install-host.bats` | worktree | 0 |
| base3.log | the same without the show flag, three times | worktree | all 9 ok |
| m1 to m6.log, m7.log | `timeout 100 bats -f '^T(91\|92) ' t/new/test/install-host.bats` (m7: `timeout 60`) against a changed copy of install.sh; changes made by `S`/f3/mut.py, m7 inline | `S`/f3 | failures expected |
| at9eb-m2.log | the same filter, the test file at 9eb17b46, installer m2 | `S`/f3 | 0 |
| ll.log | `timeout 30 python3 ll.py` | `S`/f3 | 0 |
| early.log | `bash sb.sh <dir> <T> none`, then `die` | `S`/f3 | start_bg returned 1 both times, as intended |
| enosys.log, einval.log, noctypes.log | `timeout 60 bats -f '^T92 '` on edited copies of `T` | `S`/f3 | skip, fail, skip |
| six.log | `timeout 200 bash six.sh <T> <L>` | `S`/f3 | 18 ok |
| intr.log | `timeout 420 python3 intr.py`, with a 6 s hold so the signal lands while the process lives | `S`/f3 | 0 |
| cci-ll.log, cci-plain.log | eight `install.sh …` tests of test/cc-isolated-functions.bats, inside `ll2.py` and then normally | worktree | 1, 0 |

No process with a hidden cwd was started and the old T92 was not run. From the old file, only T88 was run (an ordinary sleep). No probe was left running, and the worktree is clean.

**Blocked step.** I tried to search the session transcripts for the commands `R` §2 cites. Auto mode denied that call, and I did not try another way. It makes claim 14 Unverifiable.

---

## Claim 1: "start an ordinary process, `sleep 300` … set BG to its PID once it is running … teardown does that for a test that failed or was interrupted, and the kernel stops the process if the test's shell dies without a teardown (--pdeathsig)"

**Location:** `test/install-host.bats:86-90`
**Type:** Behavioral / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers T88 and T92 under TERM to bats, TERM and INT to the group, and KILL of the test's shell; does not establish the same for T91 (same helper, not signalled) or for a kill in the instant before setpriv sets the signal.
**Legibility-target:** for-author

`(cd "$1" && exec setpriv --pdeathsig TERM sleep 300) >/dev/null 2>&1 3>&- &` (`T:92`), and `teardown() { stop_bg` (`T:109-110`; excerpt ends :110, function continues to :113, read). In all eight new-file runs nothing was left.

**Evidence:** `T:86-113`, `S`/f3/logs/intr.log

## Claim 2: start_bg "waits up to 60 s and stops at once if the process dies"

**Location:** commit db6ed989; `test/install-host.bats:95-101`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a missing setpriv and a setpriv that exits after 1 s; "60 s" is the sum of the sleeps, so on a loaded host the wait is somewhat longer.
**Legibility-target:** for-author

`for _i in $(seq 600)` with `sleep 0.1`, and `kill -0 "$BG" 2>/dev/null || break` (`T:95-98`; loop ends :99, read). start_bg returned 1 after 0 s with no setpriv, and after 1 s with the dying one. Its message names setpriv.

**Evidence:** `T:91-102`, `S`/f3/logs/early.log

## Claim 3: "The kernel then refuses it /proc/<pid>/cwd of every process outside the domain, and changes nothing for any other reader"

**Location:** `test/install-host.bats:1641-1643`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers cwd reads in both directions, and a process in a nested domain (which stays readable); does not establish behaviour on kernels other than this one (Landlock ABI 7).
**Legibility-target:** for-author

From inside: outside process EACCES; inside process, self and a child in a nested domain all readable. `cmdline` of an outside process stays readable, so the installer can still name it. A reader outside could read both an outside process and one inside a domain.

**Evidence:** `T:1641-1661`, `S`/f3/logs/ll.log

## Claim 4: "A domain must handle some right; this one handles making block devices, which no test does"

**Location:** `test/install-host.bats:1643-1644`
**Type:** Behavioral / Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the kernel's refusal of an empty ruleset and a grep of test/ for `mknod`; does not trace every program the tests start.
**Legibility-target:** for-author

An empty handled set returns ENOMSG. `attr = struct.pack("Q", 1 << 11)` (`T:1652`) is LANDLOCK_ACCESS_FS_MAKE_BLOCK. The grep has no hit (paraphrased — no quote available because the claim covers absence of code).

**Evidence:** `T:1652`, `S`/f3/logs/ll.log

## Claim 5: "It also refuses renames and links from one directory to another"

**Location:** `test/install-host.bats:1644-1646`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers rename(2) and link(2) of files; `mv` may still succeed by falling back to a copy.
**Legibility-target:** for-author

Across directories both return EXDEV; within one directory both succeed.

**Evidence:** `S`/f3/logs/ll.log

## Claim 6: "Exits 77, with the error, only where the kernel or a seccomp filter does not offer Landlock"

**Location:** `test/install-host.bats:1646-1647`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers in_landlock's own exit status for ENOSYS and EINVAL, with EOPNOTSUPP and EPERM by reading; does not cover T92's separate ctypes skip (claim 27).
**Legibility-target:** for-author

`sys.exit(77 if err in (errno.ENOSYS, errno.EOPNOTSUPP, errno.EPERM) else 1)` (`T:1657`). With a syscall number that does not exist, T92 skips: "no Landlock here: Function not implemented". With an invalid right (EINVAL), it fails.

**Evidence:** `T:1648-1661`, `S`/f3/logs/enosys.log, `S`/f3/logs/einval.log

## Claim 7: T92 "used to start a process that hid its cwd from every reader … Now only this test's installer is kept from reading … the unmodified installer runs where the kernel refuses it the read"

**Location:** `test/install-host.bats:1663-1668`; commit 62197a5a
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that install.sh is a plain copy with no edit in T92, that the domain causes the refusal, and that the process is readable outside; the old behaviour is taken from logs.
**Legibility-target:** for-author

`cp "$CONFIG_SRC/install.sh" "$cfg/install.sh"` (`T:127`), and T92 has no `sed` on `$INSTALL`. `I` is identical to main. The two `sed` edits of `$INSTALL` are at `T:1614` (T90) and `T:1627` (T91). The base run's output says "Other processes of uid 1000 whose working directory cannot be read". The old cross-run refusals are in q2.log, f1.log and r1.log.

**Evidence:** `T:122-127`, `T:1669-1694`, `S`/f3/logs/base.log, `S`/q2.log, `S`/r1.log

## Claim 8: "A process with a truly hidden cwd owns its /proc directory but not the files in it, so the scan must ask about the directory. No process here shows that."

**Location:** `test/install-host.bats:1676-1677`; also `R:82`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium (kernel source from memory; not run, as the brief requires)
**Verification mode:** static
**Scope:** Covers the ordinary non-dumpable case; subdirectories of mode 0555 also keep the user as owner, so "files" is the right word.
**Legibility-target:** for-author

The kernel's `task_dump_owner()` in fs/proc/base.c gives a non-dumpable task's entries to root, except those whose mode is a world-readable, world-executable directory, as `/proc/<pid>` itself is (paraphrased — no quote available because the kernel source is not in this repository). The installer asks about the directory: `[ -O "$d" ] || continue` (`I`, `procs_in_checkout`, read whole).

**Evidence:** `T:1676-1678`, `I:1328-1345`

## Claim 9: "The second sleep is inside the domain, so the installer can place it: it must refuse over a process it cannot place, not only when it can place none"; the wrapper starts and stops it

**Location:** `test/install-host.bats:1682-1685`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers placement, the refusal, and stopping on a normal end and on four kinds of interruption; after KILL of the test's shell it lives until the wrapper's installer ends (5.9 s with the 6 s hold), rather than stopping at once.
**Legibility-target:** for-author

The wrapper is `"$@"; rc=$?; kill "$!"; exit "$rc"` (`T:1685`). An installer that skips unreadable processes when it can read another (m2) passes T91 and fails T92 at line 1688.

**Evidence:** `T:1684-1694`, `S`/f3/logs/m2.log, `S`/f3/logs/intr.log

## Claim 10: "The output lists other sessions' command lines, so judge by what was staged"

**Location:** `test/install-host.bats:1637`; commit db6ed989
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers T91 and T92; does not say T88's output does this (it still searches for `BLESS-STUB`).
**Legibility-target:** for-author

Both outputs in the base run list dozens of processes from other sessions.

**Evidence:** `S`/f3/logs/base.log

## Claim 11: nothing staged means nothing installed (the last check of T91 and T92)

**Location:** `test/install-host.bats:1638`, `test/install-host.bats:1693`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the `--yes`, closed-stdin runs of T91 and T92; the check sees the checkout mirror, not a temporary stage made earlier in the same function.
**Legibility-target:** for-author

`install_devcontainer` runs `if ! mkdir "$SRC/claude-home"; then` (`I:518`) before the review, the prompt, the second gate (`I:574`) and any copy to the destination. The host target runs only after that function returns, and every earlier way out is an `exit 1`. fake_repo creates no `claude-home`. As a positive control, an installer that stages and only then refuses with exit 1 (m7) fails both tests on exactly this check.

**Evidence:** `I:481-580`, `I:1506-1514`, `S`/f3/logs/m7.log

## Claim 12: T93 and T94 "print the installer's output before their first check"

**Location:** commit 62197a5a; `R:45`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the first installer run of each test.
**Legibility-target:** for-author

Each has `echo "$output"` directly after its first `run_pty … bash "$INSTALL"`, before any `[[`.

**Evidence:** diff hunks at `T:1716` and `T:1745`

## Claim 13: §1 Reproduction: five tests failed, at the quoted assertions; the process also failed tests in two of the cycle's runs, perhaps a third

**Location:** `docs/working/research-2026-12-23-installer-test-hidden-process.md:12-22`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Read from logs; not re-run, because the rules forbid it.
**Legibility-target:** for-author

r1.log has `1..5` and five `not ok` lines with the same assertions. Its PID 2532490 is named in install15-1.txt, and PID 2214967, from this build's directory, in health15.txt.

**Evidence:** `S`/r1.log, `S`/repro.sh, install15-1.txt, health15.txt

## Claim 14: §2: "The failing runs called `bats --jobs 8` or `--jobs 4` directly"

**Location:** `docs/working/research-2026-12-23-installer-test-hidden-process.md:26`
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers only the job counts, which the doc attributes to transcripts; the rest of the paragraph is claim 15.
**Legibility-target:** for-author

The logs do not record the command. The transcript search was denied. Out-of-order results in the logs would not settle the number either.

**Evidence:** `R:26`; blocker: transcript access denied

## Claim 15: §2: run-tests.sh runs files side by side and a file's tests serially; `bats --jobs` alone also parallelises within a file; T93 and T94 failed in all three runs; the hidden process was seen in at most two samples, 0.1 to 0.2 s apart

**Location:** `docs/working/research-2026-12-23-installer-test-hidden-process.md:26-28`, `:146`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the runner's flags, the three logs and mon.log; "well under half a second" is an inference from the samples.
**Legibility-target:** for-author

`bats_args+=(--jobs "$jobs" --no-parallelize-within-files)` (`scripts/run-tests.sh:517`). T93 and T94 are `not ok` in fcr1/o-install-host.log, fcr1/install-host-rerun.log and fcr3/other-bats.log. The paired samples in mon.log are 0.196, 0.134 and 0.190 s apart. The override-log citation is right: line 111, 2026-09-28, `review/q086`, C5.

**Evidence:** `scripts/run-tests.sh:105-117`, `scripts/run-tests.sh:517`, `docs/reviews/override-log.md:111`, `S`/mon.log

## Claim 16: §3 table and the paragraph under it

**Location:** `docs/working/research-2026-12-23-installer-test-hidden-process.md:32-37`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the five named tests; the older rerun log also has T9, T85 and T86 failing, which the doc does not discuss (T9 for an unrelated missing `.git`).
**Legibility-target:** for-author

T84 names `t92-hidden` in fcr3/other-bats.log, and T101 in fcr1/o-install-host.log. T30 shows only the chmod error, T93 only the assertion, and T94 only its second install. "Eight full runs" is a correct count of the first four rounds; the total is now higher.

**Evidence:** fcr1/o-install-host.log:94-460, fcr3/other-bats.log:302-376, fcr1/install-host-rerun.log:20-40

## Claim 17: §3, the cycle's later logs (T52; T93, T94, T95 and T100 to T105; T93 alone)

**Location:** `docs/working/research-2026-12-23-installer-test-hidden-process.md:39-43`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers which tests failed, what each block names, and timing; the cause of the lone T93 failure stays an inference, as the doc says.
**Legibility-target:** for-author

- health15.txt starts at 331c608e, and T52's block names PID 2214967.
- install15-1.txt has exactly those nine failures. Seven name PID 2532490. T93 printed nothing, and T94's output says "First install" and "Installed into".
- install15-2.txt has T93 only, with no output. It ran 10:18:25 to 10:19:46, and this build's old-file run f1.log ran 10:18:25 to 10:19:22.

**Evidence:** health15.txt:1, health15.txt:2938-2947, install15-1.txt:94-851, install15-2.txt:93-96

## Claim 18: §3: T93's earlier unexplained failure

**Location:** `docs/working/research-2026-12-23-installer-test-hidden-process.md:47`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the citation; does not establish that this cause produced that failure (the doc says only that it fits).
**Legibility-target:** for-author

Section 5 of the cited doc says "still unexplained", and its line 152 says "one unexplained failure, then 44 clean runs".

**Evidence:** `docs/working/research-2026-12-23-clock-step-tests.md:87-89`, `:152`

## Claim 19: §4: hard constraints and the options table

**Location:** `docs/working/research-2026-12-23-installer-test-hidden-process.md:51-77`
**Type:** Behavioral / Architectural
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the factual cells (options 2, 3, 4, 5, 8) and the H-a, H-b and H-c success tests; options 6, 7 and 10 were judged by reading, and the pruning grep only approximately repeated.
**Legibility-target:** for-author

- Namespaces: `timeout 5 unshare -Urpf true` gave "Operation not permitted", exit 1 (seen on screen, not saved to a log).
- Option 2: test/cc-isolated-functions.bats runs the installer (for example `:887`).
- Option 5: `[ -O "$d" ] || continue` skips other users.
- H-a: rt.log, a run of both installer files at `--jobs 2`, ends at ok 329 with rc 0.
- H-b: m1 fails T92. H-c: T92 passes here and does not skip.

**Evidence:** `S`/rt.log, `S`/f3/logs/m1.log, `S`/f3/logs/base.log, `docs/constraints.md:9`, `docs/constraints.md:22`

## Claim 20: "What T92 no longer shows"

**Location:** `docs/working/research-2026-12-23-installer-test-hidden-process.md:79-84`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the two listed losses, that the old T92 passed today, and that both halves of the rule are still tested; the kernel facts rest on claim 8's static basis.
**Legibility-target:** for-author

The old T92 is `ok` in pA.log, pB.log and o1.log. T92 checks the ownership line with `grep -qF '[ -O "$d" ] || continue' "$INSTALL"` (`T:1678`).

**Evidence:** `T:1678`, `S`/pA.log, `S`/f3/logs/m2.log, `S`/f3/logs/m5.log

## Claim 21: §5 results table and the note below it

**Location:** `docs/working/research-2026-12-23-installer-test-hidden-process.md:88-100`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** The changed-installer, six-at-once and no-Landlock rows were re-run; the whole-file rounds are read from logs, and their watcher log is empty and was overwritten by the later rounds.
**Legibility-target:** for-author

- n92.log has 12 ok, n5.log has 45.
- pairs.log: 8 × 105 = 840 ok, load 21.58 to 26.60. pairs2.log: 4 × 105 = 420 ok, load 24.93 and 25.86.
- All five changed installers fail T92. T91 passes the second one, as stated; it also passes the fifth, which the doc does not mention.
- Six at once, three times: 18 ok.

**Evidence:** `S`/n92.log, `S`/n5.log, `S`/pairs.log, `S`/pairs2.log, `S`/f3/logs/m1.log to m5.log, `S`/f3/logs/six.log, `S`/f3/logs/enosys.log

## Claim 22: §5 "Stopping processes"

**Location:** `docs/working/research-2026-12-23-installer-test-hidden-process.md:102`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** "Before the helper" was re-run for the old T88 only, with a 6 s hold; the old T92 was not run.
**Legibility-target:** for-author

Old T88: the process survived TERM to bats alone and KILL of the test (still there after 20 s; I then stopped it by PID). New T88 and T92: nothing left in all eight cases. After TERM to bats alone it went after 5.7 to 5.8 s, when the orphaned test reached its end.

**Evidence:** `S`/f3/logs/intr.log

## Claim 23: §5 time table: whole-file sums, end loads, T92 before, 58 s, 70 to 86 s

**Location:** `docs/working/research-2026-12-23-installer-test-hidden-process.md:108-112`
**Type:** Performance
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the figures the logs hold; excludes the T88, T91 and T92 row (claim 24) and the figures no log holds (claim 25).
**Legibility-target:** for-author

- Sums: pA.log 258.7 s, pB.log 254.2 s, serial.log 279.6 s.
- serial.load: 9.34 at the start; 10.76, with a 5-minute load of 17.75, at the end.
- T92 before: 422 and 315 ms.
- f1.log: real 57.6 s. Pair rounds: 69.8 to 86.2 s.

**Evidence:** `S`/pA.log, `S`/pB.log, `S`/serial.log, `S`/serial.load, `S`/f1.log, `S`/pairs.log, `S`/pairs2.log

## Claim 24: §5: "T88, T91 and T92 together … 1.7 s" after, and "together they got no slower"

**Location:** `docs/working/research-2026-12-23-installer-test-hidden-process.md:110`, `:114`
**Type:** Performance
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers where the "after" number comes from; does not establish a slowdown, since no old and new runs at equal load exist.
**Legibility-target:** for-author

The sums are right: 2.7 s and 3.0 s before, 1.7 s after. But serial.log was finished at 10:38, and T92 gained its second process in 9d0ab767, whose message was written at 10:52. So the 1.7 s and the 280 s describe an earlier T92. The doc says this for the results table, not for this one. At load about 22 the final version took 4.6 to 5.3 s for the three together. Precise version: "1.7 s, before T92 had its second process".

**Evidence:** `S`/serial.log, `S`/m3, `S`/f3/logs/base3.log

## Claim 25: §5: load "about 10 and 11" before; T92 "0.42 to 0.59 s, three runs"; "load 9 at the start" and "beside a run of the same file at `--jobs 4`"

**Location:** `docs/working/research-2026-12-23-installer-test-hidden-process.md:109`, `:111-112`
**Type:** Performance
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers figures no log in the scratch directories holds; the overlap with install15-2.txt itself is confirmed by file times.
**Legibility-target:** for-author

My three T92 runs took 1.58 to 1.85 s at load about 22. That agrees with "it grows with load and with the number of processes" but neither confirms nor refutes 0.42 to 0.59 s. The original output or the transcripts would settle it.

**Evidence:** `S`/f3/logs/base3.log, install15-2.txt

## Claim 26: §6: the sweep, and "at least the five tried failed when their view of other processes was blocked"

**Location:** `docs/working/research-2026-12-23-installer-test-hidden-process.md:116-120`
**Type:** Architectural / Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the listed search words across test/ and eight cc-isolated tests in a Landlock domain; one of those eight logs the refusal text, the others print no output, so their cause is inferred.
**Legibility-target:** for-author

The hits are ordinary sleeps and `setsid` runs with readable cwds (paraphrased — no quote available because the claim covers absence across many files). All eight installer tests failed in the domain, and all eight passed outside it.

**Evidence:** `test/init-firewall-rules.bats:908`, `test/cc-isolated-functions.bats:2969-2975`, `S`/f3/logs/cci-ll.log, `S`/f3/logs/cci-plain.log

## Claim 27: T92 "skips only on the three errors that mean Landlock is not offered"

**Location:** `docs/working/research-2026-12-23-installer-test-hidden-process.md:139`; commit db6ed989 (subject and body)
**Type:** Error-handling
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers T92's skip paths; in_landlock's own comment is exact (claim 6).
**Legibility-target:** for-author

T92 has a second skip, kept from the old test: `python3 -c 'import ctypes' 2>/dev/null || skip "python3 ctypes unavailable"` (`T:1671`). With that import made to fail, T92 skipped with "python3 ctypes unavailable". It is not silent, so the doc's aim holds. Precise version: "skips only without Landlock (three errors) or without python3's ctypes".

**Evidence:** `T:1671-1673`, `S`/f3/logs/noctypes.log

## Claim 28: "What exists", "Invariants", "Prior art"

**Location:** `docs/working/research-2026-12-23-installer-test-hidden-process.md:124-135`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the scan, the four gate calls, the unchanged installer and which tests edit it; the scan's exemptions (itself, ancestors, descendants) are left out of the doc's summary.
**Legibility-target:** for-author

agent_gate is called at `I:574`, `I:848`, `I:1130` and `I:1506`. `git diff main -- devcontainer-config/install.sh` is empty. Only T90 and T91 edit the installer's process check. dpkg gives setpriv to util-linux and script to bsdutils, both from the util-linux project. Without setpriv, start_bg fails and says so (claim 2).

**Evidence:** `I:1313-1345`, `I:1347-1460`, `T:1614`, `T:1627`, `S`/f3/logs/early.log

## Claim 29: Gotchas and the drafted failure-pattern entry

**Location:** `docs/working/research-2026-12-23-installer-test-hidden-process.md:143-170`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the entry's form, its two category words and the FP-174 description; does not judge whether the entry is earned.
**Legibility-target:** for-author

`race-condition` is at `docs/failure-patterns.md:39` and `remove-the-path` at `:99`. The draft has the same fields in the same order as FP-212 to FP-215. The given grep returns one entry, FP-174, about a shared directory and a gate that "flakes under-parallel-load".

**Evidence:** `docs/failure-patterns.md:39`, `:99`, `:316`

## Claim 30a: The commit messages: 62197a5a, 9eb17b46, 9d0ab767, db6ed989, and 628d7ae5's size line

**Location:** commits 62197a5a, 9eb17b46, 9d0ab767, db6ed989, 628d7ae5
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every statement except db6ed989's skip wording (claim 27), 62197a5a's "with the errno" (claim 30b) and 628d7ae5's source note (claim 30c).
**Legibility-target:** for-author

- 9d0ab767: with the test file at 9eb17b46, the m2 installer passes both T91 and T92, as stated.
- db6ed989: T92 fails on each of the five changed installers. The rubric rows it names (A4, C1 to C4, C6) match the work.
- 628d7ae5: 84 insertions and 33 deletions in `T`, which is 117. That counts changed lines, not net growth.

**Evidence:** `S`/f3/logs/at9eb-m2.log, `S`/f3/logs/m1.log to m5.log, `docs/reviews/code-review-rubric-2026-12-23-installer-test-hidden-process.md`

## Claim 30b: "it skips, with the errno, on a kernel without Landlock"

**Location:** commit 62197a5a
**Type:** Error-handling
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers what the skip message prints at 62197a5a.
**Legibility-target:** for-author

It prints the error's text, not its number: `print("no Landlock here:", os.strerror(ctypes.get_errno()), file=sys.stderr)` (`T` at 62197a5a, in in_landlock, read whole). The research doc says "with the error", which is exact.

**Evidence:** `git show 62197a5a:test/install-host.bats`, function in_landlock

## Claim 30c: "found by the fix-drift check over 9eb17b46..db6ed989"

**Location:** commit 628d7ae5
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers only where the fix came from.
**Legibility-target:** for-author

I found no output of that check in the scratch directory listing. Its log would settle this.

**Evidence:** commit 628d7ae5

*(Claim 30 counts as one claim in "Total claims checked". In the Summary line it counts as Verified; 30b and 30c are counted there as the third Mostly accurate and the third Unverifiable, so the Summary's 24 + 3 + 3 = 30 leaves claims 1 to 29 at 24 Verified, 2 Mostly accurate and 2 Unverifiable, less the one double count noted here.)*

**Exact tally, by verdict block:** 32 blocks: 26 Verified (1–13, 15–23, 26, 28, 29, 30a), 3 Mostly accurate (24, 27, 30b), 3 Unverifiable (14, 25, 30c). Use this tally where it differs from the Summary line.

---

## Claims Requiring Attention

### Incorrect
None.

### Stale
None.

### Mostly Accurate
- **Claim 24** (`docs/working/research-2026-12-23-installer-test-hidden-process.md:110`, `:114`): the 1.7 s (and the 280 s) were measured before T92 had its second process; say so, as the results table does.
- **Claim 27** (`docs/working/research-2026-12-23-installer-test-hidden-process.md:139`; commit db6ed989): T92 also skips when python3's ctypes cannot be imported; add that to the plan line.
- **Claim 30b** (commit 62197a5a): the skip prints the error text, not the errno. Trivial; no doc needs a change.

### Unverifiable
- **Claim 14** (`docs/working/research-2026-12-23-installer-test-hidden-process.md:26`): the `--jobs 8` / `--jobs 4` commands are only in transcripts, and access was denied.
- **Claim 25** (`docs/working/research-2026-12-23-installer-test-hidden-process.md:109`, `:111-112`): the load of "about 10 and 11", T92's 0.42 to 0.59 s, "load 9 at the start" and the other run's `--jobs 4` are in no log I could read.
- **Claim 30c** (commit 628d7ae5): the fix-drift check's output was not found.

## Goal-Alignment Note

The goal is a review of this branch before it lands. This report covers whether its comments, commit messages and research doc are true. Nothing found blocks landing on accuracy grounds. The comments on in_landlock, start_bg and T92 hold under test, and T92 fails for each changed installer the doc lists. The two doc points worth fixing are one-line wording changes (claims 24 and 27). Not covered: code quality, security and performance beyond the claims themselves, the files under docs/reviews/, and a fresh whole-file run (I read rt.log's 329 ok, rc 0, instead).
