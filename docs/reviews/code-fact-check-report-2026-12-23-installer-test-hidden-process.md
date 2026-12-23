# Code Fact-Check Report

Commit: 9eb17b46
**Replication:** k=1 (loop pass, decision 031)

**Repository:** claude-workflows, worktree /workspace/.worktrees/wt-2026-12-23-installer-test-hidden-process
**Scope:** branch diff main...HEAD: `test/install-host.bats`, `docs/working/research-2026-12-23-installer-test-hidden-process.md`, commit messages 62197a5a and 9eb17b46
**Checked:** 2026-12-23
**Total claims checked:** 35
**Summary:** 23 verified, 8 mostly accurate, 0 stale, 4 incorrect, 0 unverifiable

The change's central claims hold. T92 runs the unmodified installer, and the installer refuses because of the Landlock domain. Without the domain, the same test installs normally. The four Incorrect claims are three in the research doc and one in a code comment.

Conventions:
- `RD` = `docs/working/research-2026-12-23-installer-test-hidden-process.md`.
- `SP` = `/tmp/claude-1000/s/660792527168/scratchpad`. `BL` = `SP/2026-12-23-installer-test-hidden-process` (the build's logs). `FC` = `BL/fc1` (my logs).
- My mutant, control and interruption runs used `FC/tree`, a `git archive` of 9eb17b46. Nothing in the worktree was changed.
- I never ran the old T92 or a non-dumpable process. My last check found none of the background sleeps my probes start (60 s and 300 s).
- `docs/reviews/hallucination-patterns.md` was read. No claim matches a logged pattern, and none of the Incorrect verdicts is a fabricated symbol, so no entry is due.

---

## Claim 1: "With the old file, all five failed" (the reproduction and its five assertions)

**Location:** `RD:12-20`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the match between the doc and the kept log and script; does not establish a fresh reproduction, which this pass was barred from running.

`BL/repro.sh` starts the `prctl(4,0,0,0,0)` process and runs `timeout 50 bats --jobs 8 -f '^T(30|84|93|94|101) ' "$1"`. `BL/r1.log` holds `1..5` and five `not ok` lines. The failing assertions are the ones quoted in the doc, for example ``#   `chmod a-w "$CLAUDE_HOME_DIR/scripts"' failed`` for T30. T84, T94 and T101 print the refusal and name PID 2532490 `.../repro.7e95/t92-hidden`.

**Evidence:** `BL/repro.sh`, `BL/r1.log`

---

## Claim 2: "This build's runs of it, and of the old file, failed tests in three of the dev cycle's runs on main"

**Location:** `RD:22`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers attribution of the three dev-cycle logs; does not establish which process refused T93 in the third.

- Two runs are proven. `health15.txt:2947` names `.../2026-12-23-installer-test-hidden-process/bats-run-opRNcE/test/92/t92-hidden`. `install15-1.txt` names the reproduction's PID 2532490.
- The third is not. `install15-2.txt:94-96` has only T93's assertion line and names no process.
- The doc says so itself at `RD:43`: "Both its own T92 and this build's were running in that minute; its log shows no output."

Precise version: "in two of the dev cycle's runs, and possibly a third".

**Evidence:** `SP/dev-cycle-orchestrator/health15.txt:2938-2947`, `SP/dev-cycle-orchestrator/install15-1.txt:591`, `SP/dev-cycle-orchestrator/install15-2.txt:94-96`

---

## Claim 3: "`scripts/run-tests.sh` runs whole files side by side ... The failing runs called `bats --jobs 8` or `--jobs 4` directly, which also runs the tests within a file side by side ... T93 and T94 failed in all three of those runs"

**Location:** `RD:26`
**Type:** Behavioral / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the runner's flags, bats 1.8.2's within-file branch, the three commands and their T93/T94 results; does not establish that the runs' own T92 caused T93 and T94, which the doc marks as inferred.

- The runner passes `bats_args+=(--jobs "$jobs" --no-parallelize-within-files)` (`scripts/run-tests.sh:517`).
- bats' `bats-exec-file:294-296` reads `if [[ "$num_jobs" != 1 && "${BATS_NO_PARALLELIZE_WITHIN_FILE-False}" == False ]]; then ... bats_run_tests_in_parallel` (excerpt ends :296; the enclosing `bats_run_tests()` goes on to a serial `else` branch, read to :300 only).
- The reviewers' transcripts hold `timeout 150 bats --jobs 4 test/$f.bats` (fcr3), and `timeout 280 bats --jobs 8 test/$f.bats` and `timeout 250 bats --jobs 8 test/install-host.bats` (fcr1).
- T93 and T94 are `not ok` in all three logs.

**Evidence:** `scripts/run-tests.sh:105-109`, `scripts/run-tests.sh:517`, `SP/2026-12-23-mod-check-at-launch/fcr3/other-bats.log:373-378`, `SP/2026-12-23-mod-check-at-launch/fcr1/o-install-host.log:94-99`, `SP/2026-12-23-mod-check-at-launch/fcr1/install-host-rerun.log:35-40`

---

## Claim 4: "The hidden process lived about 0.3 s in a serial run. [observed, sampled every 0.1 s or so]"

**Location:** `RD:28`
**Type:** Performance
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers what the samples and test times bound; does not establish the lifetime itself.

No process appears in more than two samples of `BL/mon.log`. The gaps between paired samples are 0.196 s, 0.134 s and 0.190 s (for example `10:14:16.888` and `10:14:17.084`, PID 2214967). The whole of T92 took 422 ms and 315 ms in the two serial runs (`pA.log`, `pB.log`). So 0.3 s is an inference near the upper bound, not an observed value. Precise version: "roughly 0.1 to 0.3 s".

**Evidence:** `BL/mon.log`, `BL/mon.sh`, `BL/pA.log`, `BL/pB.log`

---

## Claim 5: The table: T84 and T101 name the hidden process; T30, T93 and T94 do not show the refused install's output; all fail at the same assertion in the reproduction

**Location:** `RD:32-35`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the five tests in the older logs against `r1.log`; does not establish the cause for T30, T93 and T94, which the doc says rests on inference.

- T84: `other-bats.log:362` names `2626446 python3 ... /tmp/bats-run-tgqxZj/test/92/t92-hidden`.
- T101: `o-install-host.log:460` names `2665431 ... fcr3/bats-run-C2zbED/test/92/t92-hidden`, a process of another run.
- T30, T93 and T94 have no such line. All five assertion lines match those in `r1.log`.

**Evidence:** `SP/2026-12-23-mod-check-at-launch/fcr3/other-bats.log:302-378`, `SP/2026-12-23-mod-check-at-launch/fcr1/o-install-host.log:94-99`, `SP/2026-12-23-mod-check-at-launch/fcr1/o-install-host.log:274-460`, `BL/r1.log`

---

## Claim 6: "No test was found to fail for another reason ... no failure in eight full runs after the change"

**Location:** `RD:37`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the five named tests and the eight pair runs; does not hold for every test in the cited logs.

- The eight runs check out: each `pair*.log` has 105 `ok` and 0 `not ok`.
- As worded, "No test" is contradicted by one of the logs. `install-host-rerun.log:20` has `not ok 9 T9`, with `# fatal: not a git repository (or any of the parent directories): .git`. That came from running in an archive copy without `.git`.

Precise version: "None of the five was found to fail for another reason".

**Evidence:** `SP/2026-12-23-mod-check-at-launch/fcr1/install-host-rerun.log:20-23`, `BL/pairs.log`

---

## Claim 7: "T52 failed in the full health check at 331c608e, and names this build's process"

**Location:** `RD:41`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the commit, the test and the process named; does not establish anything about other checks in that health run.

`health15.txt:1` is `start 2026-12-23T18:07:48Z 331c608e0a1f...`. Line 2938 is `not ok 121 T52`. Line 2947 names PID 2214967 in this build's scratch directory, the same PID as in `mon.log`.

**Evidence:** `SP/dev-cycle-orchestrator/health15.txt:1`, `SP/dev-cycle-orchestrator/health15.txt:2938-2947`, `BL/mon.log`

---

## Claim 8a: "T93, T94, T95 and T100 to T105 failed in its first rerun. The log names this build's process for all but T93 and T94"

**Location:** `RD:42`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the failing set and which failures name PID 2532490; does not cover the "printed nothing" clause (8b).

`install15-1.txt` has nine `not ok` lines: T93, T94, T95, T103, T100, T102, T104, T105 and T101. Each of the last seven is followed by a line naming `2532490 ... repro.7e95/t92-hidden`.

**Evidence:** `SP/dev-cycle-orchestrator/install15-1.txt:94-851`

---

## Claim 8b: "... all but T93 and T94, which printed nothing"

**Location:** `RD:42`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Scope:** Covers T93's and T94's output in `install15-1.txt`; does not affect the inferred cause.

- T93 printed nothing.
- T94 printed about 160 lines, from `:100` to `:263`: `# n`, `# y`, `# Checking for running cc-isolated containers`, then `# First install — ...` and `# Installed into /tmp/bats-run-NDYXZu/test/94/home/.claude.`
- That is the **second** install succeeding as a first install, which is useful evidence that the first one had been refused. The old T94 echoed only after its second run.

The table at `RD:35` words this correctly ("does not show the refused install's output"). Fix: "T93 printed nothing, and T94 printed only its second, successful install".

**Evidence:** `SP/dev-cycle-orchestrator/install15-1.txt:94-263`

---

## Claim 9: "T93 failed alone in the second rerun. Both its own T92 and this build's were running in that minute; its log shows no output"

**Location:** `RD:43`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the single failure, the missing output and the overlap of the two whole-file runs; does not establish the exact moment either T92 ran.

- `install15-2.txt` has one `not ok`, T93, with two comment lines.
- That run was `bats --jobs 4`, between 10:18:25 and 10:19:46 (the end times of the two rerun logs).
- This build's old-file run, `f1.log`, took 57.6 s and ended at 10:19:22, so it lies inside that window.

**Evidence:** `SP/dev-cycle-orchestrator/install15-2.txt:94-96`, `BL/f1.log`

---

## Claim 10: "T93 also has one earlier unexplained failure (`research-2026-12-23-clock-step-tests.md`, section 5)"

**Location:** `RD:47`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the reference; does not establish that this cause explains that failure, or that no log of it exists.

Section 5 of that doc says "It is left as it is, still unexplained", and its line 152 says "**T93 stays a watch**: one unexplained failure, then 44 clean runs across the two loops."

**Evidence:** `docs/working/research-2026-12-23-clock-step-tests.md:87-89`, `docs/working/research-2026-12-23-clock-step-tests.md:152`

---

## Claim 11: The options table and the Landlock paragraph

**Location:** `RD:62-77`
**Type:** Behavioral / Architectural
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the factual reasons for options 2, 3, 5, 7, 8 and 9 and the Landlock description; does not cover the weighting, the pruning-grep line, or options 4, 6 and 10 beyond plausibility.

- Option 2: `test/cc-isolated-functions.bats:887` and later lines run `bash "$root/devcontainer-config/install.sh"`, and that file is not in the brief's `Paths:`.
- Option 3: `unshare -Upf --mount-proc true` gave "Operation not permitted", exit 1. I saw this in the terminal and did not log it.
- Option 5: `[ -O "$d" ] || continue                     # this uid's processes only` (`devcontainer-config/install.sh:1333`; excerpt of `procs_in_checkout`, which continues to :1345 — read).
- Option 8: executed under claims 24 and 29.

**Evidence:** `devcontainer-config/install.sh:1328-1345`, `test/cc-isolated-functions.bats:881-1000`, `docs/working/briefs/2026-12-23-installer-test-hidden-process.md`

---

## Claim 12a: "What T92 no longer shows": the three bullets

**Location:** `RD:81-83`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all three stated losses, the third by mutant; does not establish that the list is complete.

- Bullets 1 and 2 follow from the old T92 passing in `pA.log` and `pB.log`. The installer skips a directory that fails `-O`, so naming the process required the `/proc` directory to be owned by the user.
- Bullet 3 I ran. I changed `install.sh` to refuse only when **no** outside working directory is readable, and otherwise skip the unreadable ones. T91 and T92 both still pass.

Command: `python3 ../mut.py blindonly; timeout 100 bats -f '^T(91|92) ' test/install-host.bats`. cwd `FC/tree`, exit 0, batch started 2026-12-23T18:41:43Z.

**Evidence:** `FC/mut-blindonly.log`, `FC/mut.py`, `BL/pA.log`, `BL/pB.log`

---

## Claim 12b: "This is acceptable because all three are facts about the kernel or about which processes are readable. The installer's own rule, refuse and name what it cannot read, is still tested"

**Location:** `RD:85`
**Type:** Invariant
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers whether the third loss is a fact about the environment or about the installer; does not judge whether the loss is acceptable.

- The third loss is installer behaviour. "One unreadable process among readable ones is refused" is decided by `procs_in_checkout`'s per-process branch: `else` / `kind=unknown` (`devcontainer-config/install.sh:1336-1337`; excerpt, function continues to :1345 — read).
- The mutant in 12a breaks exactly that rule, and T91 and T92 both miss it. It would let an install proceed past a single hidden process, the case Q-064 [2] is about.
- By reading, the old T92 would have caught it: its process was hidden while the others were readable. I did not run that, as instructed.
- The rule is still tested only for the case where nothing outside is readable. I ran only T91 and T92 against the mutant, so another test could still catch it.

Fix: say the third is installer behaviour no longer covered by T91 or T92, and give a reason for accepting that, or cover it. Command, cwd, exit code and time as in 12a.

**Evidence:** `devcontainer-config/install.sh:1328-1345`, `FC/mut-blindonly.log`

---

## Claim 13: The section 5 checks table (12 and 45 passes; 840 passes at load 21 to 27; watcher saw none; three changed installers fail T92; skip message)

**Location:** `RD:89-97`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the kept logs for rows 1 to 3 and my own runs for rows 4 and 5; does not establish behaviour on other kernels or loads.

- Row 1: `n92.log` has 12 `ok`; `n5.log` has 45 `ok` (15 tests, 3 times).
- Row 2: 8 logs of 105 `ok`, no failure and no skip, which is 840. The loads were 21.58, 26.60, 23.38 and 22.52.
- Row 3: `mon2.log` is empty. The same script did record hidden processes in `mon.log`, so the watcher works.
- Row 4: my versions of the three changes (skip, leave out of the list, drop the command line) each gave `not ok` for T92, exit 1.
- Row 5: with the syscall number changed to 999, T92 printed `# skip no Landlock here: Function not implemented`. I saw this in the terminal; the build's equivalent file is `BL/new/test/nolandlock.bats`.
- The build's test copy differs from the commit only in T92's comment, so rows 1 and 2 apply to the committed code.

Command: `python3 ../mut.py <skip|noprint|nocmd>; timeout 100 bats -f '^T(91|92) ' test/install-host.bats`. cwd `FC/tree`, exit 1 each, batch started 2026-12-23T18:41:43Z.

**Evidence:** `BL/n92.log`, `BL/n5.log`, `BL/pairs.log`, `BL/mon2.log`, `FC/mut-skip.log`, `FC/mut-noprint.log`, `FC/mut-nocmd.log`

---

## Claim 14: "Stopping processes": stopped on end, failure, interruption; kernel stops it if the shell is killed; before the helper, TERM to bats alone and KILL left it running

**Location:** `RD:99`
**Type:** Behavioral / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers T88 and T92 under four signals, and main's T88 under all four; does not cover T91, or the old T92, which was not run.

- **New file:** TERM and INT to the group, and KILL to the test, left nothing at once.
- **New file, TERM to bats alone:** the process is not stopped at once. The orphaned test runs on, and the process goes when that test ends. In my runs, parked for 25 s, that took 24.4 s and 24.6 s. The doc does not mention this delay.
- **Main's T88:** TERM to bats alone left `sleep 300` running after 45 s, and KILL left it running after 8 s.

Commands, cwd `FC/tree`:
- `python3 ../intr2.py test/park.bats T88 T92` and `python3 ../intr2.py test/oldpark.bats T88`, 2026-12-23T18:42:34Z. The exit code was not recorded, because the output went through `tee`.
- `python3 ../intr3.py <file> <test> <pipe|null>`, 2026-12-23T18:44:03Z. These ran in the background, so the exit code was not recorded either.

**Evidence:** `FC/intr-new.log`, `FC/intr-old.log`, `FC/intr3.log`

---

## Claim 15a: Time table: 259 s, 254 s and 280 s serial; 2.7 s, 3.0 s and 1.7 s for the three tests; 70 to 80 s for two at once

**Location:** `RD:105-108`
**Type:** Performance
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the sums of bats' own times and the pair times; does not establish a like-for-like comparison, which the doc disclaims.

Summing the `in Nms` fields gives 258.668 s (`pA.log`), 254.217 s (`pB.log`) and 279.578 s (`serial.log`). T88, T91 and T92 sum to 2.727 s, 2.991 s and 1.737 s. The pair times run from 69.8 to 79.6 s.

**Evidence:** `BL/pA.log`, `BL/pB.log`, `BL/serial.log`, `BL/pairs.log`

---

## Claim 15b: "Whole file at `--jobs 8` | 58 s, alone, load 9"

**Location:** `RD:108`
**Type:** Performance
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Scope:** Covers "alone"; the 58 s (57.578 s) and a load near 9 just before the run (8.87 at 10:18:19) are right.

- The run was not alone. `f1.log` took 57.6 s and ended at 10:19:22, so it started at about 10:18:24.
- The dev cycle's `install15-2` ran the same whole file at `--jobs 4` from 10:18:25 to 10:19:46, which covers almost all of it.
- `RD:43` relies on that same overlap, so the doc contradicts itself.

Fix: "58 s, beside another whole-file run at `--jobs 4`, load 9 at the start".

**Evidence:** `BL/f1.log`, `SP/dev-cycle-orchestrator/install15-1.txt`, `SP/dev-cycle-orchestrator/install15-2.txt` (file times)

---

## Claim 15c: "1-minute load at the start and end of those runs | about 10 and 11 | 9 and 11, up to 18 between"

**Location:** `RD:106`
**Type:** Performance
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers where each number comes from; does not establish the actual peak.

The start and end figures match: 9.80 and 10.93 before, 9.34 and 10.76 after. The "18" is not a 1-minute reading. `serial.load` is `9.34 16.63 14.19` and `10.76 17.75 15.83`, and 17.75 is the **5-minute** average at the end. The 1-minute load must have reached at least that at some point, but no log shows the peak. Precise version: "5-minute load 18 at the end".

**Evidence:** `BL/serial.load`

---

## Claim 16: "No other test starts a process the installer's check would refuse in another test"

**Location:** `RD:114`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers a grep of the `.bats`, `.bash`, `.py` and `.sh` files under `test/` for the doc's terms; does not establish that no program a test calls ever makes itself non-dumpable.

- The other hits are ordinary processes, for example `sleep 60` at `test/cc-isolated-functions.bats:2969`, `setsid` at `:2975`, and `setsid bash "$FW"` at `test/init-firewall-rules.bats:908`.
- Outside `test/install-host.bats` no test file mentions `prctl`, `dumpable` or `ssh-agent` (paraphrased — no quote available because the claim covers absence of matches).
- The empty `mon2.log` agrees, for this file.

**Evidence:** `test/cc-isolated-functions.bats:2969-2975`, `test/init-firewall-rules.bats:904-908`, `BL/mon2.log`

---

## Claim 17: "at least the five tried failed when their view of other processes was blocked. They needed no edit"

**Location:** `RD:116`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers five `cc-isolated-functions.bats` installer tests; my filter may not pick exactly the build's five, and it does not count how many tests in the file are exposed in all.

Inside a Landlock domain, 5 of 5 failed. Outside it, the same 5 passed.

Command: `timeout 110 python3 BL/ll2.py bats -f '^install.sh (names every|assembles|stages committed|review diff shows the|treats a payload)' test/cc-isolated-functions.bats`, then the same without `ll2.py`. cwd `FC/tree`, about 2026-12-23T18:42Z. Exit codes were not recorded; the verdict rests on the `ok` and `not ok` lines.

**Evidence:** `FC/ccland.log`, `FC/ccplain.log`

---

## Claim 18: "`procs_in_checkout` ... lists every process of this user under `/proc`, and tags one `unknown` ... `agent_gate` refuses on any"; "runs at startup and again after each prompt, so an installer test is exposed for its whole length"

**Location:** `RD:120-121`
**Type:** Architectural
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers what the function prints and where the gate is called; does not cover the gate's pgrep and docker branches.

- The function **scans** every process of the user but **prints** only those inside the checkout or unreadable: `case "$cwd" in "$root"|"$root"/*) kind=in ;; *) continue ;; esac` (`devcontainer-config/install.sh:1335`; excerpt, function continues to :1345 — read). It also skips the installer's own lineage and processes with no command line. As written, "lists every process ... refuses on any" would mean it always refuses.
- The gate runs at four points: startup (`:1506`), after the first prompt (`:574`), before the host target stages (`:848`), and after the host prompt (`:1130`). A test is exposed at those points, not continuously.

**Evidence:** `devcontainer-config/install.sh:574`, `devcontainer-config/install.sh:848`, `devcontainer-config/install.sh:1130`, `devcontainer-config/install.sh:1313-1345`, `devcontainer-config/install.sh:1506`

---

## Claim 19: "Every other test runs the real process check. [observed]"

**Location:** `RD:126`
**Type:** Invariant
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers whether other tests edit the process check; that this change alters no other test's check is right.

T90 and T91 both run an edited check, as they did before this change:
- T90: `sed -i 's|\[ -d /proc/self \] \|\| return 2|[ -d /nonexistent/self ] \|\| return 2|' "$INSTALL"`
- T91: `sed -i 's|readlink "\$d/cwd"|readlink "\$d/cwd-hidden"|' "$INSTALL"`

`RD:130` says so for T91. Precise version: "This change turns off or filters no other test's process check".

**Evidence:** `test/install-host.bats` (T90 and T91 bodies), `git diff main...HEAD`

---

## Claim 20: "`setpriv` and `script` both come from util-linux, which the file already needs"

**Location:** `RD:131`
**Type:** Configuration
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the source of both tools and how the file treats their absence; does not cover other distributions' packaging.

- Both are util-linux tools upstream. Here Debian ships them in two packages: `util-linux: /usr/bin/setpriv` and `bsdutils: /usr/bin/script`.
- "Already needs" is too strong. Tests that use `script` skip without it: `command -v script >/dev/null || skip "util-linux script not installed (needed for a pty)"`.
- `setpriv` is a new hard need for T88, T91 and T92. Without it, `start_bg` returns 1 and the test fails. T88 and T91 needed neither tool before.

**Evidence:** `test/install-host.bats:86-102`, `test/install-host.bats` (`need_script`)

---

## Claim 21: Gotchas: the grep finds FP-174 only; the override log foresaw this flake on 2026-09-28 (branch `review/q086`, finding C5)

**Location:** `RD:139-142`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the grep result and the cited row; does not establish that no other pattern is relevant under other words.

The quoted grep returns one line, FP-174 (`docs/failure-patterns.md:316`). `docs/reviews/override-log.md:111` reads: "C5: `bats --jobs N` in 1.8.2 also parallelises within each file (`bats-exec-file:294-296`), and `install-host.bats`'s real-/proc scan in `install.sh` `procs_in_checkout` may flake under concurrency".

**Evidence:** `docs/failure-patterns.md:316`, `docs/reviews/override-log.md:111`

---

## Claim 22: The drafted failure-pattern entry; "Both category words are already in that file's lists"

**Location:** `RD:160-166`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the schema form and both word lists; does not judge whether `race-condition` is the best category, or check any script that parses the file.

The entry has the form `- **FP-NNN** YYYY-MM-DD symptom: cause: fix: ref:` with hyphenated values and no spaces. The lists hold `race-condition` (`docs/failure-patterns.md:39`, starter set) and `remove-the-path` (`docs/failure-patterns.md:99`). The `ref:` path exists.

**Evidence:** `docs/failure-patterns.md:16-39`, `docs/failure-patterns.md:99`

---

## Claim 23: start_bg's comment ("set BG to its PID once it is running ... teardown does that for a test that failed or was interrupted, and the kernel stops the process if the test's shell dies without a teardown (--pdeathsig)")

**Location:** `test/install-host.bats:86-90`
**Type:** Behavioral / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers start-up, teardown and parent death for T88 and T92; does not cover a shell that dies before `setpriv` has set the signal, and "interrupted" by TERM to bats alone means stopped when the orphaned test ends, not at once.

`(cd "$1" && exec setpriv --pdeathsig TERM sleep 300) >/dev/null 2>&1 3>&- &` (`:92`) keeps the PID in `$!` through both execs, and the test's shell is the parent. The loop returns 0 only when the command line equals `'sleep 300 '` (`:96`). `teardown` calls `stop_bg` first. The KILL and group-signal runs of claim 14 left nothing. T88, T91 and T92 pass as committed.

Command: `timeout 200 bats -f '^T(88|91|92) ' test/install-host.bats`. cwd the worktree, exit 0, 2026-12-23T18:40:25Z. The interruption runs are those of claim 14.

**Evidence:** `test/install-host.bats:86-112`, `FC/run.log`, `FC/intr-new.log`, `FC/intr3.log`

---

## Claim 24: "The kernel then refuses it /proc/<pid>/cwd of every process outside the domain, and changes nothing for any other reader"

**Location:** `test/install-host.bats:1638-1640`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers reads of an outside process, reads of a child inside the domain, and an outside reader before and after; does not cover kernels other than 6.18 (Landlock ABI 7).

- Inside the domain, `readlink` of an outside process's cwd failed (rc 1). Its `/proc` directory was still owned by the user and its `cmdline` still readable, which the installer needs in order to name it.
- A child inside the domain could be read.
- The outside reader got the same path before and after.

Command: `timeout 60 bash a.sh`. cwd `FC/t`, exit 0; the log's first line has the time.

**Evidence:** `FC/landlock.log`, `FC/t/a.sh`

---

## Claim 25: "The one right the domain handles (making block devices) is one no test uses"

**Location:** `test/install-host.bats:1640-1641`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the right requested, its use here, and the domain's implicit limits; does not list every Landlock restriction (mounts, for example).

- The bit is right: `LANDLOCK_ACCESS_FS_MAKE_BLOCK (1ULL << 11)` (`/usr/include/linux/landlock.h:162`). No `mknod` appears in the test file or in `install.sh` (paraphrased — no quote available because the claim covers absence of matches).
- It is not the only right the domain enforces. The kernel header calls `LANDLOCK_ACCESS_FS_REFER` "always implicitly handled" (`:29-30`), so that "reparenting a file hierarchy is always denied by default".
- Inside the domain, `rename` and `link` from one directory to another failed with errno 18, `EXDEV`. A rename within a directory worked. `mv` across directories still succeeded by copying.
- For T92 as written this has no effect, because the installer refuses before it moves anything. It would matter to anyone reusing `in_landlock` for an install that proceeds, since `install.sh` moves files between directories (`:296`, `:1171`).
- The helper also sets NO_NEW_PRIVS, which the comment beside the call says.

Precise version: add "it also refuses renames and links from one directory to another (EXDEV), which `mv` works around by copying".

Command: `timeout 60 bash a.sh`. cwd `FC/t`, exit 0; the log's first line has the time.

**Evidence:** `/usr/include/linux/landlock.h:27-32`, `/usr/include/linux/landlock.h:121-138`, `FC/landlock.log`, `devcontainer-config/install.sh:296`, `devcontainer-config/install.sh:1171`

---

## Claim 26: "without a handled right the kernel creates no domain"

**Location:** `test/install-host.bats:1641-1642`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the 8-byte filesystem-only structure this helper passes; does not cover a longer structure that sets only network rights or scopes.

`landlock_create_ruleset` with a zero mask returned -1 with errno 42 (`ENOMSG`).

Command: `timeout 60 bash a.sh`. cwd `FC/t`, exit 0; the log's first line has the time.

**Evidence:** `FC/landlock.log`

---

## Claim 27: "Exits 77, with the errno, where the kernel or a seccomp filter does not offer Landlock"

**Location:** `test/install-host.bats:1642-1643`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers a failing first call, whatever the errno; a filter that blocks only `landlock_restrict_self` exits 1 and fails T92 instead of skipping.

`if fd < 0:` prints `"no Landlock here:", os.strerror(ctypes.get_errno())` and calls `sys.exit(77)` (`:1652-1654`; excerpt, `in_landlock` continues to :1658 — read). T92 then runs `[ "$status" -ne 77 ] || skip "$output"`. The printed text is the errno's message, not its number. With a nonexistent syscall number, T92 skipped with "Function not implemented" (seen in the terminal; see claim 13).

**Evidence:** `test/install-host.bats:1646-1658`, `BL/new/test/nolandlock.bats`

---

## Claim 28: "The syscall numbers are the same on every architecture but alpha"

**Location:** `test/install-host.bats:1643-1644`
**Type:** Configuration
**Verdict:** Incorrect
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the numbers user space passes to `syscall()`; the numbers 444 and 446 are right for x86-64 and the generic table (arm64, riscv).

- Local headers confirm 444 and 446 for x86-64 and the generic table.
- MIPS also differs. Its table entry is 444, but user space adds a base of 4000, 5000 or 6000. A web search summary of a syscall reference gives mips64 5444, mipsn32 6444, mipso32 4444 and alpha 554. I did not open the page, and no MIPS header is installed here, hence Medium.
- The effect is small: by inference, on MIPS call 444 would not exist and T92 would skip.

Fix: "the same on x86-64, arm64 and most others; alpha and MIPS differ, and there the test skips".

**Evidence:** `/usr/include/asm-generic/unistd.h:869-873`, `/usr/include/x86_64-linux-gnu/asm/unistd_64.h:359-361`, https://syscall.sh/x64/landlock_create_ruleset/ (search summary only)

---

## Claim 29: T92's comment and inline comment ("only this test's installer is kept from reading ... the unmodified installer runs where the kernel refuses it the read"; "Outside the domain its cwd reads as usual, so no other test is refused over it")

**Location:** `test/install-host.bats:1660-1690`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that the installer is unmodified, that the domain causes the refusal, and that the process is readable outside; does not establish that a lone unreadable process among readable ones is refused (claim 12b).

- `fake_repo` runs `cp "$CONFIG_SRC/install.sh" "$cfg/install.sh"` (`:126`), and T92 never edits it. `devcontainer-config/install.sh` is not in the branch diff.
- Control: with `in_landlock` removed from the install line only, T92 fails at `[ "$status" -eq 1 ]`, and the output reaches `BLESS-STUB --bless`, so the install went through. The refusal therefore comes from the domain.
- T92 asserts that the outside `readlink` equals the real path before it runs the installer.

Commands:
- As committed: `timeout 200 bats -f '^T(88|91|92) ' test/install-host.bats`, cwd the worktree, exit 0, 2026-12-23T18:40:25Z.
- Control: `timeout 100 bats -f '^T92 ' test/ctl.bats`, cwd `FC/tree`, exit 1, batch started 2026-12-23T18:41:43Z.

**Evidence:** `test/install-host.bats:121-146`, `test/install-host.bats:1660-1690`, `FC/run.log`, `FC/ctl.log`

---

## Claim 30: Commit message 62197a5a

**Location:** commit 62197a5a
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers each sentence, resting on claims 14, 23, 24, 27 and 29; "T92 no longer shows that prctl ... hides a cwd" is true but is only one of the three losses the doc lists.

T93 gained `echo "$output"` directly after its first run. T94 gained one after its first install, which comes before its first assertion.

**Evidence:** `git diff main...HEAD -- test/install-host.bats`, `FC/intr-new.log`, `FC/ctl.log`

---

## Claim 31: Commit message 9eb17b46 ("Landlock chosen over a readlink stub and a shared lock; the reasons are in the doc's section 4")

**Location:** commit 9eb17b46
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that section 4 holds both reasons; does not judge them.

Row 2 rejects the lock because "`cc-isolated-functions.bats` also runs the installer and is outside this build's paths". `RD:77` gives "**8 dominates 7** ... in 8 the refusal comes from the kernel".

**Evidence:** `RD:65-77`

---

## Claims Requiring Attention

### Incorrect
- **Claim 8b** (`RD:42`): T94 did not print nothing. It printed its second install, about 160 lines. Say "T93 printed nothing, and T94 printed only its second, successful install".
- **Claim 12b** (`RD:85`): the third loss is installer behaviour, not a fact about the kernel or about which processes are readable. An installer that refuses only when every outside cwd is unreadable passes both T91 and T92. Correct the reason, or cover the case.
- **Claim 15b** (`RD:108`): the 58 s run was not alone. The dev cycle's second rerun of the same file overlapped nearly all of it.
- **Claim 28** (`test/install-host.bats:1643-1644`): MIPS syscall numbers differ too, not only alpha's. The test would skip there.

### Stale
- None.

### Mostly Accurate
- **Claim 2** (`RD:22`): two dev-cycle runs are proven, the third is only possible.
- **Claim 4** (`RD:28`): 0.3 s is inferred; the samples support roughly 0.1 to 0.3 s.
- **Claim 6** (`RD:37`): limit it to "none of the five"; T9 failed for another reason in one of those logs.
- **Claim 15c** (`RD:106`): the "18" is a 5-minute average.
- **Claim 18** (`RD:120-121`): the function scans every process but lists only those inside the checkout or unreadable; exposure is at four points, not continuous.
- **Claim 19** (`RD:126`): T90 and T91 run an edited check, as before.
- **Claim 20** (`RD:131`): tests that need `script` skip without it; `setpriv` is a new hard need for T88, T91 and T92.
- **Claim 25** (`test/install-host.bats:1640-1641`): the domain also refuses renames and links between directories. No effect on T92 as written.

### Unverifiable
- None.

## Goal-Alignment Note

- **Goal served:** a review of this branch before it lands. Every item in the brief's five-point list was checked. `SKILL.md` defines no Goal-Alignment Note, so this section follows your request.
- **What matters most for landing:** claim 12b. The other three Incorrect claims are wording or record fixes that change no behaviour. Claim 12b is a gap in what T91 and T92 cover, and the doc gives a wrong reason for accepting it. The brief's criterion 3 asks for "why that is acceptable".
- **Not done:** the old T92 and the hidden-process reproduction were not run, as instructed, so claims about them rest on logs. The whole test file was not run. Some exit codes were not recorded (claims 14 and 17). The MIPS numbers come from a search summary.
