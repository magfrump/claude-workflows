Commit: cbfac005

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-23-installer-test-hidden-process
**Scope:** `main...cbfac005`: comments in `test/install-host.bats`, the six commit messages, `docs/working/research-2026-12-23-installer-test-hidden-process.md` ("RD" below), and six submitted claims. `docs/reviews/` was not checked.
**Checked:** 2026-12-23
**Total claims checked:** 37 (sub-claims counted singly)
**Summary:** 29 verified, 4 mostly accurate, 0 stale, 0 incorrect, 4 unverifiable

**Provenance.**
- Every command ran in `/tmp/claude-1000/s/660792527168/scratchpad/2026-12-23-installer-test-hidden-process/g2` (`G`). `S` is its parent directory.
- `G/base` and `G/sig` are `git archive cbfac005` copies.
- No process with a hidden cwd was started, and the old T92 was not run. None of my processes is left, and the worktree is clean.

| ID | Command | UTC start | Exit | Output |
|---|---|---|---|---|
| E1 | `timeout 60 bash dom.sh` (Landlock facts) | 19:26:53 | not recorded | `G/dom.log` |
| E2 | `timeout 90 bash bg.sh` (start_bg/stop_bg lifted from the file) | about 19:26:54 | not recorded; per-call codes in log | `G/bg.log` |
| E3 | `timeout 100 bats -T -f '^T(88\|91\|92) ' base/test/install-host.bats` | 19:26:54 | 0 | `G/ok3.log` |
| E4 | `timeout 500 python3 mut.py` (5 changed installers, 7 changed helpers) | 19:27:32 | 0 | `G/mut.log` |
| E5 | `timeout 560 python3 sig.py new` (69 signal runs) | 19:28:11 | 0 | `G/sig-new.log` |
| E6 | `timeout 200 python3 sig.py old` (main's T88 and T91 only) | 19:29:53 | 0 | `G/sig-old.log` |
| E7 | `timeout 200 python3 oldgap.py x` (main's T88 with a 3 s pause added) | 19:31:15 | 0 | `G/oldgap.log` |
| E8 | six T92 at once, twice | 19:30:19 | not recorded; 12 of 12 ok | `G/six.log` |
| E9 | T92 with an unimportable `ctypes` | 19:30:31 | not recorded | `G/noct.log` |
| E10 | `cc-isolated-functions.bats` installer tests, in a Landlock domain and plain | 19:30:32 | not recorded | `G/ccl.log` |
| E11 | `python3 m2.py` (9eb17b46's tests against the "only if none readable" installer) | 19:33:12 | 0 | `G/m2.log` |
| E12 | `bats --show-output-of-passing-tests -f '^T(91\|92) '` beside an ordinary `sleep 77` | 19:33:14 | not checked | `G/show.log` |
| E13 | `timeout 5 unshare -Urpf true` | 19:33:16 | 1, as claimed | `G/ns.log` |

No claim matches an entry in `docs/reviews/hallucination-patterns.md`.

---

## Claim 1: Section 1, the reproduction and its five failures; the runs it disturbed

**Location:** `docs/working/research-2026-12-23-installer-test-hidden-process.md:10-22`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the logged run and the names in the cycle's logs; the reproduction was not rerun (forbidden here).

`S/r1.log` holds `not ok 1` to `not ok 5` for T30, T84, T93, T94 and T101, each at the assertion the doc quotes. `S/repro.sh` runs `bats --jobs 8 -f '^T(30|84|93|94|101) '`. `health15.txt:2947` and `install15-1.txt:591` name this build's processes.

**Evidence:** `S/r1.log`, `S/repro.sh`, `health15.txt:2938-2947`, `install15-1.txt:591-851`

---

## Claim 2a: Section 2: files side by side, a file's tests serial; T93 and T94 failed in all three runs; the hidden process was seen in at most two samples, 0.1 to 0.2 s apart

**Location:** RD:26-28
**Type:** Behavioral / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the runner's flags and the logs; does not establish the exact lifetime of the old process.

- `scripts/run-tests.sh:517`: `bats_args+=(--jobs "$jobs" --no-parallelize-within-files)`.
- T93 and T94 are `not ok` in `fcr1/o-install-host.log`, `fcr1/install-host-rerun.log` and `fcr3/other-bats.log`.
- `S/mon.log` has at most two lines per PID, 0.13 to 0.20 s apart.

**Evidence:** `scripts/run-tests.sh:105-117`, `:517`, `S/mon.log`, the three logs

---

## Claim 2b: "The failing runs called `bats --jobs 8` or `--jobs 4` directly"

**Location:** RD:26
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers only the commands used; the effect of `--jobs` within a file is not in doubt.

The doc cites transcripts, which this brief excludes. The logs do not hold the commands (paraphrased — no quote available because the claim is about absent text). Out-of-order results in the logs (T103 before T100) fit parallel runs.

**Evidence:** `fcr1/o-install-host.log`, `fcr3/other-bats.log`

---

## Claim 3: Section 3, the table and the later logs

**Location:** RD:30-47
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers what the logs show; does not prove the cause for T30, T93 and T94, which the doc says itself.

- T84 (`fcr3/other-bats.log:362`) and T101 (`fcr1/o-install-host.log:460`) name a `t92-hidden` process. T30, T93 and T94 do not.
- `health15.txt:1` has `331c608e`; only T52 fails there among the installer tests.
- `install15-1.txt` fails T93, T94, T95 and T100 to T105. All but T93 and T94 name PID 2532490, this build's.
- T94's block shows a first install (`First install — ...`, `Installed into`).
- `install15-2.txt` fails T93 alone, with no output. Its run overlaps `S/f1.log` by file times.
- "Eight full runs": `S/pairs.log` has 4 rounds of 2.

The T93 history is in `docs/working/research-2026-12-23-clock-step-tests.md:87-89`. "No log of it was found" was not re-searched.

**Evidence:** the files named above

---

## Claim 4: Section 4, constraints, options table and the Landlock paragraph

**Location:** RD:49-77
**Type:** Behavioral / Architectural
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the factual cells I could test (options 3, 5, 7, 8 and 9); does not judge the choice, and the "prior pruning grep" names no file, so it was not repeated.

- Namespaces are refused: `unshare failed: Operation not permitted` (E13).
- The installer skips other users: `[ -O "$d" ] || continue` (`devcontainer-config/install.sh`, `procs_in_checkout`).
- In a domain, an outside process's cwd cannot be read, while others still read it (E1).
- T92 passes here and does not skip (E3).

**Evidence:** `G/ns.log`, `G/dom.log`, `G/ok3.log`

---

## Claim 5: "If it holds, no installer test log names a process started by T92 again; one that does is counter-evidence."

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

---

## Claim 6: "What T92 no longer shows"

**Location:** RD:79-84
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers what T92 checks now, and the kernel facts from known documentation; the kernel facts were not tested on a hidden process.

- T92 checks the ownership line by text only: `grep -qF '[ -O "$d" ] || continue' "$INSTALL"` (`test/install-host.bats:1680`).
- An installer that refuses only when it can read no other process fails T92 (E4).
- The old T92 passed today (`S/pA.log`, `S/pB.log`).

**Evidence:** `G/mut.log`, `test/install-host.bats:1671-1696`

---

## Claim 7a: Section 5 results table, and the added rounds

**Location:** RD:86-100
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all rows except the two in Claim 7b; the whole-file rounds were read from logs, not rerun.

- 12 and 45 passes: `S/n92.log`, `S/n5.log`.
- Four rounds, 8 × 105 = 840 ok, 0 skip, load 21.58 to 26.60: `S/pairs.log`.
- Later rounds: 420 at load 24.93 and 25.86, and 420 at 16.69 and 19.28. Both watcher logs for these are empty.
- The changed installers: T92 fails on all five. T91 passes on "only if none readable" and on "file instead of directory", and fails on the other three (E4).
- Missing syscall: `# skip no Landlock here: Function not implemented` (E4).

**Evidence:** `G/mut.log`, `S/pairs.log`, `S/pairs2-9d0ab767.log`, `S/pairs3.log`, `S/mon2.log`, `S/mon2-9d0ab767.log`

---

## Claim 7b: "A watcher ... saw none" (first four rounds); "T92 six times at once, three times | 18 passes"

**Location:** RD:92, RD:95
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers only the recorded figures; the behaviour itself holds in later evidence.

- The first four rounds' watcher log was overwritten: `pairs.sh` writes `> mon2.log` each time.
- `six.sh` overwrites `six$i.log` each round, so 6 of the 18 passes remain.
- My repeat gave 12 of 12 (E8).

A kept log of each would settle it.

**Evidence:** `S/pairs.sh`, `S/six.sh`, `S/six1.log` to `S/six6.log`, `G/six.log`

---

## Claim 8a: "Stopping processes", and the "TERM to bats alone" paragraph up to "left nothing"

**Location:** RD:102-104
**Type:** Behavioral / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers T88, T91 and T92 under TERM, INT and KILL to the group, TERM to bats, and KILL to the test's shell; does not cover a KILL landing in the instant between the fork and `setpriv` taking effect.

- `S/term52.log` has 52 lines, all `clean`: T88 32, T91 10, T92 10. The file it ran, `S/h/base/test/install-host.bats`, is identical to the reviewed one.
- "8 of 30": `S/f1/hang.log` has 8 `LEFT` lines among its 30 unmodified runs, with the helper's cwd shown as `(deleted)`.
- My 69 runs left nothing, 15 of them with a 3 s hold before the installer (E5).

**Evidence:** `S/term52.log`, `S/f1/hang.log`, `G/sig-new.log`, `test/install-host.bats:86-115`

---

## Claim 8b: "Before the helper, TERM to bats alone and KILL left the process running."

**Location:** RD:104
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers main's T88 and T91; the old T92 was not run.

- KILL to the test's shell: left every time, with parent PID 1 (E6, one run each for T88 and T91).
- TERM to bats alone: main's unmodified T88 and T91 were clean in 12 of 12 runs (E6).
- It was left when the signal landed well before the installer ran: 4 of 4 with a 3 s pause before it. With the pause after it, 0 of 2 (E7).

Precise version: "Before the helper, KILL left the process running, and TERM to bats alone could." As written, a reader would expect the old tests to leave it on every TERM.

**Evidence:** `G/sig-old.log`, `G/oldgap.log`, `S/fc1/intr3.log`

---

## Claim 9a: Time table, the logged figures

**Location:** RD:106-116
**Type:** Performance
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the sums, the single-test times from the whole-file runs, the "after" loads and the 58 s and 63 to 86 s rows; supports no before/after speed claim, which the doc also disclaims.

- Sums: 258.7 s, 254.2 s and 279.6 s.
- T88 + T91 + T92: 2.727, 2.991 and 1.737 s. Old T92: 0.422 and 0.315 s.
- `S/serial.load`: 9.34 then 10.76, with a 5-minute load of 17.75 at the end.
- `S/f1.log`: `real 0m57.578s`. Pair rounds took 62.7 to 86.2 s, at load 16.69 to 26.60.
- T93 and T94 each gained one `echo` (the diff).

**Evidence:** `S/pA.log`, `S/pB.log`, `S/serial.log`, `S/serial.load`, `S/f1.log`, `S/pairs*.log`

---

## Claim 9b: "about 10 and 11"; "0.42 to 0.59 s, three runs"; "beside a run of the same file at `--jobs 4`, load 9 at the start"

**Location:** RD:111, RD:113-114
**Type:** Performance
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the figures with no log; does not suggest they are wrong.

I found no log of these loads, of the three T92 runs, or of the other run's `--jobs` value. My one timed T92 took 425 ms (E3), inside the stated range.

**Evidence:** `G/ok3.log`, `S/timing.md`

---

## Claim 10: Section 6, the sweep and the five `cc-isolated-functions.bats` tests

**Location:** RD:118-122
**Type:** Architectural
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the listed search words under `test/`; does not cover a helper program that hides its own cwd without them.

- A repeat of the search finds `prctl` and `dumpable` only in `install-host.bats`. Other hits are ordinary `setsid`, `sleep` and `flock` uses with readable cwds (paraphrased — no quote available because it spans many files).
- T88's process works in `$ROOT/skills`, inside its own temp checkout.
- 8 of 8 installer tests in `cc-isolated-functions.bats` fail inside a Landlock domain and pass outside it (E10). "At least the five tried" holds.

**Evidence:** `G/ccl.log`, `test/cc-isolated-functions.bats:881-1000`

---

## Claim 11: "What exists"

**Location:** RD:124-127
**Type:** Behavioral / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers `procs_in_checkout`, `agent_gate` and its four call sites; leaves out that a process with no command line is also skipped.

- Lineage: `in_lineage "$pid" && continue`.
- Call sites: `install.sh:1506` (startup), `:574` (after the config prompt), `:848` (before the host files are staged) and `:1130` (after the host prompt).

**Evidence:** `devcontainer-config/install.sh:574`, `:848`, `:1130`, `:1313-1345`, `:1350-1440`, `:1506`

---

## Claim 12: "Invariants" and "Prior art"

**Location:** RD:129-137
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the branch diff and `setpriv` being absent; does not cover a `setpriv` too old for `--pdeathsig` beyond "it fails with the message".

- `git diff 61efe931..HEAD --stat -- devcontainer-config` is empty.
- T90 and T91 edit their own copy with `sed -i`, as before.
- Without `setpriv`, `start_bg` prints `(is util-linux setpriv installed?)` and returns 1 (E2).
- `setpriv` appears nowhere else in `test`, `scripts`, `hooks` or `devcontainer-config`.

**Evidence:** `G/bg.log`, `test/install-host.bats:117-119`, `:1612-1641`

---

## Claim 13: "Plan": T92 skips only on three errors, or without `ctypes`, and prints the reason

**Location:** RD:139-141
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both skip paths; EPERM and EOPNOTSUPP were read, not provoked.

- `sys.exit(77 if err in (errno.ENOSYS, errno.EOPNOTSUPP, errno.EPERM) else 1)`.
- E9 gives `# skip python3 ctypes unavailable`.
- EINVAL and ENOMSG fail the test (E4).

**Evidence:** `test/install-host.bats:1650-1663`, `:1671-1677`, `G/noct.log`, `G/mut.log`

---

## Claim 14: "Gotchas" and the drafted failure-pattern entry

**Location:** RD:143-148, RD:166-172
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the grep, FP-174, override-log C5 and the two category words; does not judge whether the entry is worth adding.

- The quoted grep, reduced to IDs, returns only FP-174, which reads `find-over-shared-ancestor-dir-exits-nonzero...`.
- `race-condition` and `remove-the-path` are both listed (`docs/failure-patterns.md:39`, `:99`). The entry matches the format of FP-215, the last one.
- `docs/reviews/override-log.md:111`: `review/q086`, 2026-09-28, C5, "may flake under concurrency".

**Evidence:** `docs/failure-patterns.md:39`, `:99`, `:316`, `docs/reviews/override-log.md:111`

---

## Claim 15: start_bg/stop_bg's comment, with the PID variable and a process that dies early

**Location:** `test/install-host.bats:86-91`
**Type:** Behavioral / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers start, early death, stop, a killed parent and a deleted `$S`; T92's second process is not started by this helper (Claim 21).

- Start: returns 0 in 2 ms, command line `sleep 300`, cwd the given directory (E2). `BG` is set just before the wait and returned once the process runs.
- Early death: `kill -0 "$BG" 2>/dev/null || break` ends the wait. A missing directory, a missing `setpriv` and a failing `setpriv` each return 1 with the message in 2 ms (E2).
- Killed parent shell: the sleep stops (E2, E5).
- `BG_RUNNING=$BG` is a shell variable, so deleting `$S` does not matter. bats deletes `$S` while the test runs on (`S/f1/hang.log`).

**Evidence:** `test/install-host.bats:92-115`, `G/bg.log`, `G/sig-new.log`

---

## Claim 16: T91's and T92's last check: "The output lists other sessions' command lines, so judge by what was staged"; nothing staged means nothing installed

**Location:** `test/install-host.bats:1639-1640`, `:1695`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `--yes` runs from the fixture repo, where the directory starts absent; does not hold for an installer changed to stop making the mirror.

- The output listed unrelated processes, such as `138964 sleep 172` and a session's `/bin/zsh -c source ...` (E12).
- `install_devcontainer` makes `$SRC/claude-home` (`install.sh:517-522`) before the first write to `$DEST` (`:595`). The host target runs after it.
- `install.sh` first fills a private temp directory. A stop between the two would leave that and no `claude-home`, and still nothing installed.

**Evidence:** `devcontainer-config/install.sh:481-640`, `:1506-1514`, `G/show.log`

---

## Claim 17: in_landlock's comment, up to the renames and links

**Location:** `test/install-host.bats:1643-1648`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers this kernel (6.18, Landlock ABI 7) and this 8-byte ruleset; a ruleset with only a newer `scoped` field was also accepted, so "must handle some right" is strict only for the form used here.

- Inside: 2 processes readable, its own shell and child, and 24 not. A process in a sibling domain was refused too. Outside, both were read as usual.
- Empty rights: `No message of desired type`. `1 << 11`: accepted.
- Rename and link from one directory to another: `Invalid cross-device link`. Within one directory both work.

**Evidence:** `G/dom.log`, `G/dom.sh`

---

## Claim 18: "Exits 77, with the error, only where the kernel or a seccomp filter does not offer Landlock"

**Location:** `test/install-host.bats:1648-1649`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the helper's own exits; a wrapped command that itself exits 77 would look the same, but T92 probes with `true`.

ENOSYS gave 77 and a skip. EINVAL, ENOMSG, a bad ruleset descriptor and a missing `NO_NEW_PRIVS` each failed the test (E4).

**Evidence:** `G/mut.log`, `test/install-host.bats:1650-1663`

---

## Claim 19: T92's header comment

**Location:** `test/install-host.bats:1665-1670`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers readers of the same user without special rights ("every reader" leaves out root); the old behaviour is from logs.

- The installer is not edited in T92: there is no `sed -i`, unlike T90 and T91.
- With the domain call removed, the installer is not refused and T92 fails (E4), so the refusal comes from the domain.
- The process is ordinary and readable from outside; T92 asserts that itself.

**Evidence:** `test/install-host.bats:1671-1696`, `G/mut.log`, `G/dom.log`, `S/mon.log`

---

## Claim 20: "A process with a truly hidden cwd owns its /proc directory but not the files in it, so the scan must ask about the directory. No process here shows that."

**Location:** `test/install-host.bats:1678-1679`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Rests on proc(5) and the kernel's `task_dump_owner` as I know them, as the brief directs; not tested on such a process.

The kernel gives the entries under `/proc/<pid>` to root when the process is not dumpable, except world-readable, world-executable directories, which include `/proc/<pid>` itself (paraphrased — no quote available because the kernel source is not on this machine). "Files" is right; a few subdirectories also stay with the user. T92 passes neither process through this case, and catches the changed line only by its `grep` (E4).

**Evidence:** `test/install-host.bats:1678-1680`, `G/mut.log`

---

## Claim 21: "The second sleep is inside the domain, so the installer can place it"; the wrapper starts and stops it

**Location:** `test/install-host.bats:1684-1687`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers normal runs and the signals in Claim 8a; after KILL to the test's shell it lives until the installer ends, not less.

- A child of a process in the domain is readable from inside it (E1).
- The wrapper starts it with `setpriv --pdeathsig TERM sleep 300 ... &` and ends with `kill "$!"`.
- With a 3 s hold, both sleeps were present and none was left after any signal (E5).

**Evidence:** `G/dom.log`, `G/sig-new.log`, `test/install-host.bats:1686-1694`

---

## Claim 22: Commit 62197a5a: "stopped when the test fails, is interrupted or is killed"; "it skips, with the errno"

**Location:** commit 62197a5a
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers these two phrases at that commit; the message's other statements hold (Claims 1, 15, 19), and the first phrase is true at cbfac005.

- The skip prints the error's text (`os.strerror(...)`), not the number.
- With that commit's PID file, TERM to bats alone could leave T88's process (`S/f1/hang.log`, 8 of 30). cbfac005 says so and fixes it.

**Evidence:** `S/f1/hang.log`, `test/install-host.bats:1656-1659`

---

## Claim 23: Commits 9eb17b46, 9d0ab767 and 628d7ae5 (its size line)

**Location:** the three commit messages
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all statements except the one in Claim 26.

- An installer that refuses only when it can read no other process passes both T91 and T92 as they stood at 9eb17b46 (E11), and fails T92 now (E4).
- 628d7ae5: 84 added and 33 deleted lines in the test file, 117 in all.
- Section 4 of RD holds the reasons 9eb17b46 points to.

**Evidence:** `G/m2.log`, `G/mut.log`, `git diff --numstat 61efe931..628d7ae5 -- test`

---

## Claim 24a: Commit db6ed989, all but its statement on skipping

**Location:** commit db6ed989
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the effect check, the ownership check, the wait and "each of five changed installers".

T92 fails on all five and passes on the real one (E4). The wait is `seq 600` × `sleep 0.1`, so about 60 s, and ends at once on a dead process (E2).

**Evidence:** `G/mut.log`, `G/bg.log`, `test/install-host.bats:97-101`

---

## Claim 24b: "T92 skips only without Landlock"

**Location:** commit db6ed989, title and body
**Type:** Error-handling
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers T92's skip conditions; RD:141 states them correctly.

T92 also skips when python3 has no `ctypes`: `|| skip "python3 ctypes unavailable"` (E9).

**Evidence:** `test/install-host.bats:1673`, `G/noct.log`

---

## Claim 25: Commit cbfac005

**Location:** commit cbfac005
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the mechanism, "up to 300 s", 52 runs and 8 of 30; the 300 s bound follows from `sleep 300` and was not waited out.

The old helper was `[ -f "$S/bg-pid" ] || return 0`. T88 then reaches `wait "$BG"` with the process alive. The figures match `S/term52.log` and `S/f1/hang.log`. Rubric rows A7 to A11 are the ones it names.

**Evidence:** `test/install-host.bats:92-109`, `:1596`, `S/term52.log`, `S/f1/hang.log`

---

## Claim 26: "found by the fix-drift check over 9eb17b46..db6ed989"

**Location:** commit 628d7ae5
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** Low
**Verification mode:** static
**Scope:** Covers only how the change was found, not its content.

I found no record of that check outside the message. A saved output would settle it.

**Evidence:** commit 628d7ae5

---

## Submitted claims

The brief does not say which critic sent which claim, so "Submitted by" gives its label only.

## Claim 27: S1. "T92 fails when the installer skips every unreadable process, and when it refuses only if a completed scan read no other process."

**Submitted by:** critic of cbfac005 (not named), S1
**Location:** `test/install-host.bats:1671-1696`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers one implementation of each change, with the installer's own lineage left out of "other"; not every way to write them.

Both fail at `[ "$status" -eq 1 ]`. T91 catches the first and misses the second.

**Evidence:** `G/mut.log`, `G/mut.py`

---

## Claim 28: S2. "A Landlock helper that passes an invalid attribute, or never enters the domain, makes T92 fail and not skip."

**Submitted by:** critic of cbfac005 (not named), S2
**Location:** `test/install-host.bats:1650-1663`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers an unknown right, a short size, an empty attribute, no restrict call, a bad descriptor and no `NO_NEW_PRIVS`; a wrong syscall number does skip (ENOSYS).

All six make T92 `not ok`, with no skip.

**Evidence:** `G/mut.log`

---

## Claim 29: S3. "After TERM to bats alone, INT or KILL to the group, or KILL to the test's shell, no `sleep 300` started by T88, T91 or T92 outlives the installer run it accompanies."

**Submitted by:** critic of cbfac005 (not named), S3
**Location:** `test/install-host.bats:92-115`, `:1686-1687`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers 69 runs sampled about every 0.05 s, so "outlives" means by more than about 0.06 s; does not cover a KILL in the instant before `setpriv` takes effect.

- None was left. The largest gap was 0.06 s (T88, TERM to bats, with the hold), which is `stop_bg` running after the installer.
- After KILL to T92's shell, the second sleep went with the installer.

**Evidence:** `G/sig-new.log`, `G/sig.py`

---

## Claim 30: S4. "A process of the same uid outside the domain can read the cwd of a process inside it, so T92 makes no other test's installer refuse."

**Submitted by:** critic of cbfac005 (not named), S4
**Location:** `test/install-host.bats:1682-1687`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers installers running outside any domain; T91 and other T92s refuse over it, as they are meant to.

- From outside, the cwd of a process in the domain read normally (E1).
- All 8 whole-file rounds at `--jobs 8`, two runs at once, had no failure.

**Evidence:** `G/dom.log`, `S/pairs.log`, `S/pairs2-9d0ab767.log`, `S/pairs3.log`

---

## Claim 31: S5. "start_bg returns at once, with its message, when setpriv is missing or the directory does not exist."

**Submitted by:** critic of cbfac005 (not named), S5
**Location:** `test/install-host.bats:93-104`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both cases, run outside bats; for a missing directory the message still suggests `setpriv`, not the directory.

Both returned 1 in 2 ms with the message.

**Evidence:** `G/bg.log`

---

## Claim 32: S6. "T92s running at the same time do not break each other."

**Submitted by:** critic of cbfac005 (not named), S6
**Location:** `test/install-host.bats:1671-1696`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers six at once, twice, in separate bats runs; not higher numbers.

12 of 12 passed. Each T92 looks for its own PIDs, so another's `sleep 300` in its output does no harm.

**Evidence:** `G/six.log`, `test/install-host.bats:1692-1694`

---

## Claims Requiring Attention

### Incorrect
- None.

### Stale
- None.

### Mostly Accurate
- **Claim 5** (`docs/working/research-2026-12-23-installer-test-hidden-process.md:77`): a failing T91 or T92 names T92's process by design, so such a log is not counter-evidence. Say "no installer test other than T91 and T92 is refused over a process started by T92".
- **Claim 8b** (`docs/working/research-2026-12-23-installer-test-hidden-process.md:104`): before the helper, KILL left the process, but TERM to bats alone only could. Main's T88 and T91 were clean in 12 of 12 unmodified runs, and T88 left it in 4 of 4 with a pause before the installer.
- **Claim 22** (commit 62197a5a): the skip prints the error's text, not the errno. "Stopped when interrupted" had an exception that cbfac005 fixes. Messages are not rewritten here (rubric A12).
- **Claim 24b** (commit db6ed989): T92 also skips without `ctypes`. The doc already says so (rubric A9).

### Unverifiable
- **Claim 2b** (RD:26): the `--jobs` values of the three failing runs are only in transcripts.
- **Claim 7b** (RD:92, RD:95): the first four rounds' watcher log and 12 of the 18 passes were overwritten. My repeat gave 12 of 12.
- **Claim 9b** (RD:111, RD:113-114): no log for the "before" loads, T92's three timed runs, or the neighbouring run's `--jobs 4`.
- **Claim 26** (commit 628d7ae5): no record of the fix-drift check.

## Goal-Alignment Note

- **Goal served:** a review of this branch before it lands.
- **Result:** nothing found contradicts the change. T92 no longer affects other tests, still catches the five changed installers, and leaves no process after the signals tried.
- **Worth fixing before landing:** two one-line wording changes in the research doc (Claims 5 and 8b). The rest needs no action.
- **Not covered:** the old T92, a truly hidden process, kernels without Landlock (only simulated), and rerunning the whole file.
- **Not done:** I found no fabricated symbol, so nothing is owed to the hallucination log. I wrote no report file, as the brief asked.
