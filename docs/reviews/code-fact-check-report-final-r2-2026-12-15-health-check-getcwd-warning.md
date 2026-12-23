Commit: 40aa0f2c
# Code Fact-Check Report

**Repository:** claude-workflows (worktree `/workspace/.worktrees/wt-2026-12-15-health-check-getcwd-warning`, branch `test/health-check-getcwd-warning`)
**Scope:** full branch `git diff 09be70c8..40aa0f2c -- test docs/working` (7 bats suites, 1 research doc) plus the commit messages of the five branch commits; `docs/reviews/` pass-1 files read as context only
**Checked:** 2026-12-15
**Commit:** 40aa0f2c
**Replication:** final pass, replicate r2 of 3
**Total claims checked:** 29 (28 numbered, one split into a/b)
**Summary:** 28 verified, 0 mostly accurate, 1 stale, 0 incorrect, 0 unverifiable

The hallucination-pattern log (`docs/reviews/hallucination-patterns.md`) was read first. The closest logged class is a per-suite count or test tally quoted in a doc or commit that the suites do not hold ("mode1-equiv 33", "All 85 tests", "the fast suite (2481 ok)"). Every per-suite count here was re-run from the `1..N` plan line at both 09be70c8 and 40aa0f2c, and each one matches (Claims 5, 6, 16, 27). No claim matches a logged pattern.

Execution scratch dir (all captured output): `/tmp/claude-1000/s/019119643728/scratchpad/2026-12-15-health-check-getcwd-warning/fc-final-r2/` (called `$D` below). The 09be70c8 tree was exported with `git archive 09be70c8 | tar -x -C $D/base-tree`, so the repo's git metadata was not touched. `git diff --quiet 09be70c8 40aa0f2c -- scripts hooks devcontainer-config skills` reports no change outside the reviewed paths. Every process was started under `timeout`. All of them exited, and `ps` showed none of mine still running before this report was written.

---

## Claim 1: "a test leaves its process in a temp dir that teardown deletes, and bats then runs `rm` ... Considered and discarded: \"a background or trap call in a test outlives teardown\" (the brief's lead); the probe below shows bats' own exit trap is the caller, with no background job involved."

**Location:** `docs/working/research-2026-12-15-health-check-getcwd-warning.md:4`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the caller of the warning-printing `rm` (bats-exec-test, from the test's own process) and the brief's lead wording; does not establish that no other suite outside the seven has a background-job cause (the post-fix health check's 0 count bears on that, Claim 19).

The brief's lead exists as quoted: `09be70c8:docs/working/briefs/2026-12-15-health-check-getcwd-warning.md:16` says "such as a `cd` into a `mktemp -d` that teardown deletes while a background or trap call still runs." A recording `rm` shim placed first on PATH logged every `rm` the four-line probe made, along with its parent process (`$D/rm-calls.txt`):

```
rm args: -rf /tmp/tmp.vMEmvzM4C9 | caller: bash /usr/libexec/bats-core/bats-exec-test --dummy-flag ...
rm args: -f /tmp/bats-run-HuRYHJ/bats.3960346.out | caller: bash /usr/libexec/bats-core/bats-exec-test --dummy-flag ...
```

The second call is bats' own `rm -f "$BATS_OUT"` (`/usr/libexec/bats-core/bats-exec-test:199`). The probe starts no background job.

Execution: `PATH="$D/shim:$PATH" timeout 60 bats --tap probe.bats`, cwd `$D`, exit 0, 2026-12-15T19:52Z.

**Evidence:** `/usr/libexec/bats-core/bats-exec-test:199`, `09be70c8:docs/working/briefs/2026-12-15-health-check-getcwd-warning.md:16`, `$D/out-shim.txt`, `$D/rm-calls.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 2: "the health check passes with 110 getcwd lines at cd05da1f (cite: ...brief); 09be70c8 changes no file under test/ since then, and the seven suites below sum to 110 there."

**Location:** `docs/working/research-2026-12-15-health-check-getcwd-warning.md:5`
**Type:** Reference / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the brief's 110/cd05da1f statement, the absence of test/ changes between cd05da1f and 09be70c8, and the seven-suite sum at 09be70c8; does not independently re-run the cd05da1f health check.

The brief says at `09be70c8:docs/working/briefs/...md:12`: "The health check passed at a244ef44 and again at cd05da1f (2870 `ok`, none `not ok`), but each log holds 110 such lines". `git diff --stat cd05da1f 09be70c8 -- test` prints nothing. The seven suites run at 09be70c8 give 49+37+10+5+5+2+2 = 110 getcwd lines (Claim 6).

**Evidence:** `09be70c8:docs/working/briefs/2026-12-15-health-check-getcwd-warning.md:12`, `$D/runs/base-*.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 3: "Failure-pattern grep: no matches found ... Failure-pattern skip: no fix(...) commit on this branch; the change is `test(...)`"

**Location:** `docs/working/research-2026-12-15-health-check-getcwd-warning.md:12-14`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the quoted grep at 40aa0f2c and the branch's commit prefixes; does not establish anything about failure-pattern entries that use other words.

`grep -inE 'getcwd|deleted-cwd|teardown|rm-guard|warning-every-run|noise' docs/failure-patterns.md` gives no output and exit 1 (cwd: the worktree, 2026-12-15T20:01Z). The branch commits are `test:`, `docs(research):` ×2, `test(cc-isolated):` and `docs(review):`, so none is a `fix(...)` (paraphrased: no quote available because this is the five subject lines of `git log 09be70c8..40aa0f2c`, listed in Claims 24-28).

**Evidence:** `$D/failure-pattern-grep.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 4: "The warning only shows in a Claude Code shell. Outside one, `rm` is `/bin/rm` (an ELF binary, which does not call getcwd at start) and the same suites print nothing."

**Location:** `docs/working/research-2026-12-15-health-check-getcwd-warning.md:15`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the probe and cc-verify.bats at 09be70c8 with the rm-guard dir removed from PATH, plus the ELF rm run from a deleted cwd; does not cover the other six suites without the guard, or hosts where `rm` resolves to some other script.

With the rm-guard entry dropped from PATH, `command -v rm` resolves to `/usr/bin/rm`, which `file` reports as "ELF 64-bit LSB pie executable". `/bin` is a symlink to `usr/bin`, so this is the same file as `/bin/rm`. In that state, `cc-verify.bats` at 09be70c8 prints 15 ok and 0 getcwd lines (`$D/runs/base-cc-verify-noguard.txt`, exit 0, 2026-12-15T19:59:32Z), against 2 with the guard on PATH. Run from a deleted cwd, `/usr/bin/rm -f` printed nothing and `/bin/sh -c true` printed the warning (`$D/dash-start.txt`).

**Evidence:** `$D/runs/base-cc-verify-noguard.txt`, `$D/dash-start.txt`, `$D/out-without-guard.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 5: "Reproduction: `cd <worktree> && timeout 300 bats --tap test/cc-verify.bats 2>&1 | grep -c getcwd` (2 before the fix, 0 after)."

**Location:** `docs/working/research-2026-12-15-health-check-getcwd-warning.md:19`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers cc-verify.bats at 09be70c8 and 40aa0f2c in this Claude Code shell; does not cover a shell without the rm guard (0 both ways there, Claim 4).

`timeout 400 bats --tap test/cc-verify.bats` (stdout and stderr to a file) gives 2 getcwd lines at 09be70c8 (cwd `$D/base-tree`) and 0 at 40aa0f2c (cwd the worktree), each `1..15`, 15 ok, exit 0, run 2026-12-15T19:54-19:58Z.

**Evidence:** `$D/runs/base-test_cc-verify.bats.txt`, `$D/runs/head-test_cc-verify.bats.txt`, `$D/runs/exits.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 6: "All 126 fast suites were run one file at a time ... The line count per file, at 09be70c8: [generate-reports 49, auto-approve 37, cc-isolated 10, web-grant 5, guard-trusted-writes 5, cc-push 2, cc-verify 2, every other fast suite 0]. Total 110 ... The four suites whose basenames collide (`dimensions.bats`, `dimensions-skill.bats` under cowen-critique and yglesias-critique) were rerun under distinct output names: 0 each."

**Location:** `docs/working/research-2026-12-15-health-check-getcwd-warning.md:21-34`
**Type:** Configuration / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the seven per-file counts at 09be70c8 (re-run), the 126 fast-tagged count and the four colliding basenames; the "every other fast suite 0" row is established by arithmetic (the seven make up the brief's whole 110), not by re-running the other 119 suites, and the author's run mechanics (8 at once) are not re-observed.

Seven runs at 09be70c8 (`timeout 400 bats --tap <suite>`, cwd `$D/base-tree`, all exit 0, 2026-12-15T19:54:01Z-19:58:43Z):

```
base-test_auto-approve-allowed-commands.bats.txt   plan=1..37  ok=37  notok=0 getcwd=37
base-test_cc-isolated-functions.bats.txt           plan=1..213 ok=213 notok=0 getcwd=10
base-test_cc-push.bats.txt                         plan=1..48  ok=48  notok=0 getcwd=2
base-test_cc-verify.bats.txt                       plan=1..15  ok=15  notok=0 getcwd=2
base-test_generate-reports-web-grant.bats.txt      plan=1..5   ok=5   notok=0 getcwd=5
base-test_generate-reports.bats.txt                plan=1..49  ok=49  notok=0 getcwd=49
base-test_hooks_guard-trusted-writes.bats.txt      plan=1..118 ok=118 notok=0 getcwd=5
```

The sum is 110. `rg -l --glob '*.bats' '^# @category fast' test | wc -l` gives 126. The only duplicated basenames are `dimensions.bats` and `dimensions-skill.bats`, each under `test/skills/cowen-critique/` and `test/skills/yglesias-critique/`. The run-tests selector keys on that tag: `scripts/run-tests.sh:364` reads `tag=$(grep -m1 '^# @category ' "$file" ...)`.

**Evidence:** `$D/runs/base-*.txt`, `$D/runs/exits.txt`, `scripts/run-tests.sh:356-375`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 7: "One line prints per test whose process ends inside a deleted dir. The line goes to stderr while the `ok N` lines go through bats' TAP stream, so the two interleave and a line sits next to its test's `ok N`, give or take one"

**Location:** `docs/working/research-2026-12-15-health-check-getcwd-warning.md:36`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the fd split in `bats_exit_trap` and the observed placement in the 09be70c8 runs; does not establish a fixed placement, which the claim itself says varies.

`bats_exit_trap` prints the result line to fd 3 and then runs `rm` with the inherited stderr:

```bash
# /usr/libexec/bats-core/bats-exec-test:178-179, :199-200
    printf 'ok %d %s%s\n' "$BATS_SUITE_TEST_NUMBER" "${BATS_TEST_NAME_PREFIX:-}${BATS_TEST_DESCRIPTION}${BATS_TEST_TIME}" \
      "$exit_metadata" >&3
...
  rm -f "$BATS_OUT"
  exit "$status"
}
```

(excerpt ends :200, the end of `bats_exit_trap`, which starts at :114 — read.) In the 09be70c8 cc-verify run, the warning for test 6 came out before `ok 6`, and for cc-push test 47 it came between `ok 46` and `ok 47`. Each run's warning count equals its number of cd-ing tests (Claims 6, 9).

**Evidence:** `/usr/libexec/bats-core/bats-exec-test:114-200`, `$D/runs/base-test_cc-verify.bats.txt`, `$D/runs/base-test_cc-push.bats.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 8: "generate-reports.bats (all 49 tests), generate-reports-web-grant.bats (all 5) and auto-approve-allowed-commands.bats (all 37): `setup()` itself `cd`s into the temp dir (`cd \"$TEST_TMPDIR\"` at line 19 of the first two, `cd \"$PROJECT\"` at line 28 of the third, a dir under `$TEST_TMPDIR`), and `teardown()` runs `rm -rf \"$TEST_TMPDIR\"`."

**Location:** `docs/working/research-2026-12-15-health-check-getcwd-warning.md:38`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three setups' cd lines (identical at 09be70c8 and 40aa0f2c, since the branch changes only their teardowns) and the all-tests counts; does not cover tests that cd elsewhere afterwards, which would not change the count.

`test/generate-reports.bats:19` and `test/generate-reports-web-grant.bats:19` read `cd "$TEST_TMPDIR" || return 1`. `test/auto-approve-allowed-commands.bats:28` reads `cd "$PROJECT" || return 1`, and `:18` sets `PROJECT="$TEST_TMPDIR/project"`. The getcwd counts at 09be70c8 equal the test counts: 49/49, 5/5 and 37/37 (Claim 6).

**Evidence:** `test/generate-reports.bats:9-19`, `test/generate-reports-web-grant.bats:12-19`, `test/auto-approve-allowed-commands.bats:9-28`, `$D/runs/base-*.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 9: "cc-isolated-functions.bats (10, near tests 4, 21, 40, 118, 121, 122, 141, 142, 144, 151) ... cc-push.bats (near tests 3 and 47) and cc-verify.bats (tests 6 and 15: `cd \"$R\"` at lines 157 and 265 before the fix ...) ... guard-trusted-writes.bats (5, near tests 54, 56, 88, 90, 91) ... test 90 (\"a relative path with a deleted cwd\", line 1014 before the fix) removes its own cwd on purpose (`mkdir -p \"$gone\" && cd \"$gone\" && rmdir \"$gone\"`)"

**Location:** `docs/working/research-2026-12-15-health-check-getcwd-warning.md:39-41`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each listed test number, mapped statically from its in-test `cd` line at 09be70c8, and the two cited line numbers; does not establish which test emitted which warning at run time (interleaving, Claim 7).

Mapping each in-test `cd` to the number of `@test`s at or above it in the 09be70c8 files gives: cc-isolated t4 (L111), t21 (L263), t40 (L563), t118 (L1743 `cd "$SCAN_WS"`), t121, t122, t141, t142, t144, t151; cc-push t3 (L131) and t47 (L790); guard t54 (L539), t56 (L568), t88 (L992-997), t91 (L1022), plus t90. At 09be70c8, `test/cc-verify.bats:157` is `  cd "$R"` inside test 6 (header :156) and `:265` is `  cd "$R"; run "$T/cfg/cc-verify.sh" ...` inside test 15 (header :253). `test/hooks/guard-trusted-writes.bats:1010` is `@test "worktree taint: a relative path with a deleted cwd fails closed, no crash (review M1)"`, the 90th `@test`, and `:1014` is `  mkdir -p "$gone" && cd "$gone" && rmdir "$gone"`. In the executed 09be70c8 runs each warning sits within one `ok` line of these numbers.

**Evidence:** `09be70c8:test/cc-verify.bats:156-157,253-265`, `09be70c8:test/hooks/guard-trusted-writes.bats:1010-1014`, `$D/runs/base-test_cc-isolated-functions.bats.txt`, `$D/runs/base-test_cc-push.bats.txt`, `$D/runs/base-test_hooks_guard-trusted-writes.bats.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 10: "A four-line bats file reproduces it ... `bats --tap` prints `ok 1`, then `sh: 0: getcwd() failed: No such file or directory`, then `ok 2`. With the rm-guard directory dropped from PATH it prints no such line."

**Location:** `docs/working/research-2026-12-15-health-check-getcwd-warning.md:45-54`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the exact four-line probe under bats 1.8.2 with and without the guard; does not establish the output order under other bats versions.

The probe was written verbatim to `$D/probe.bats`. With the guard first on PATH (`/home/node/.claude/rm-guard/9940524362cd179ff6bbb6f55066f999`) it printed:

```
1..2
ok 1 cd into T
sh: 0: getcwd() failed: No such file or directory
ok 2 next
```

With the guard entry removed from PATH it printed `1..2`, `ok 1 cd into T` and `ok 2 next` only. Both runs: `timeout 60 bats --tap probe.bats`, cwd `$D`, exit 0, 2026-12-15T19:52:32Z. The same probe with `cd /` added before teardown's `rm -rf` printed no warning.

**Evidence:** `$D/out-with-guard.txt`, `$D/out-without-guard.txt`, `$D/out-fixed-with-guard.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 11: "bats 1.8.2's `bats_exit_trap` (... the `rm -f \"$BATS_OUT\"` line just before `exit \"$status\"`) runs `rm` from the test's process ... the first `rm` on PATH is `/home/node/.claude/rm-guard/<id>/rm`, a `#!/bin/sh` script (\"Stand-in for rm, first on PATH for Claude's shell commands\"). dash calls getcwd when it starts and prints the warning to the inherited stderr, which bats does not capture at that point. A PATH shim named `sh` did not fire"

**Location:** `docs/working/research-2026-12-15-health-check-getcwd-warning.md:56`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the bats 1.8.2 exit-trap line, the guard's shebang and header, dash's start-up warning and the `sh` shim result; does not establish which getcwd call inside dash prints the warning (start-up is enough to reproduce it).

`bats --version` prints `Bats 1.8.2`, and `/usr/libexec/bats-core/bats-exec-test:199-200` reads `  rm -f "$BATS_OUT"` / `  exit "$status"`. Teardown's own output is redirected (`:99` `teardown >>"$BATS_OUT" 2>&1 || bats_teardown_trap_status="$?"`), but the `rm` at `:199` is not, so its stderr is the inherited one. The guard begins:

```sh
# /home/node/.claude/rm-guard/9940524362cd179ff6bbb6f55066f999/rm:1-2
#!/bin/sh
# Stand-in for rm, first on PATH for Claude's shell commands (src/utils/shell/rmGuard.ts).
```

(excerpt ends :2; the rest of the script was not read beyond its header, and that part has no bearing on start-up.) `/bin/sh` resolves to `/usr/bin/dash`. From a deleted cwd, `/bin/sh -c true` alone prints `sh: 0: getcwd() failed: No such file or directory` with exit 0 (`$D/dash-start.txt`). A bash `sh` shim first on PATH logged 0 calls while the warning still printed (`$D/sh-calls.txt` empty, `$D/out-shshim.txt`).

**Evidence:** `/usr/libexec/bats-core/bats-exec-test:86-108,199-200`, `$D/dash-start.txt`, `$D/out-shshim.txt`, `$D/sh-calls.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 12: "So the trigger is in the tests ..., the printer is the harness's rm guard, and the caller is bats. Nothing outside `test/` needs to change."

**Location:** `docs/working/research-2026-12-15-health-check-getcwd-warning.md:58`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the seven suites at 40aa0f2c giving 0 warnings with no change outside test/ and docs/; does not re-run the full health check at 40aa0f2c (Claim 19 covers 49977f32).

`git diff --quiet 09be70c8 40aa0f2c -- scripts hooks devcontainer-config skills` reports no change, and all seven suites at 40aa0f2c give getcwd 0 (Claim 16).

**Evidence:** `$D/runs/head-*.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 13: "In each of the seven `teardown()`s, `cd /` just before the `rm -rf` that deletes the temp dir, with a three-line comment saying why. Every assertion is kept: the only teardown with one (auto-approve-allowed-commands.bats, `[ \"$ran\" -eq 0 ]`) reads an absolute path before the `cd` and compares the result after it. Test 90's own deleted cwd is covered too, since teardown leaves it before bats' `rm` runs."

**Location:** `docs/working/research-2026-12-15-health-check-getcwd-warning.md:62`
**Type:** Behavioral / Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the seven teardown bodies at 40aa0f2c, the auto-approve assertion order and guard-trusted-writes at 40aa0f2c (0 warnings); does not establish anything about assertions inside test bodies, which the diff does not touch.

All seven teardowns at 40aa0f2c put `cd /` on the line right after the three comment lines and right before the `rm -rf` (`test/auto-approve-allowed-commands.bats:37-38`, `test/cc-isolated-functions.bats:77-78`, `test/cc-push.bats:50-51`, `test/cc-verify.bats:86-87`, `test/generate-reports-web-grant.bats:75-76`, `test/generate-reports.bats:48-49`, `test/hooks/guard-trusted-writes.bats:49-50`). The auto-approve teardown in full:

```bash
# test/auto-approve-allowed-commands.bats:31-40
teardown() {
  local ran=0
  [ -e "$TEST_TMPDIR/curl.ran" ] && ran=1
  # Leave the dir before removing it: ...
  ...
  cd /
  rm -rf "$TEST_TMPDIR"
  [ "$ran" -eq 0 ]
}
```

`TEST_TMPDIR` is `$(mktemp -d)` (`:10`), an absolute path. guard-trusted-writes at 40aa0f2c gives 118 ok and 0 getcwd lines, so test 90 is covered too.

**Evidence:** `test/auto-approve-allowed-commands.bats:9-40`, the seven teardown line ranges above, `$D/runs/head-test_hooks_guard-trusted-writes.bats.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 14: "cc-isolated-functions.bats's `setup()` ran two fallible steps before its `mktemp -d`, and bats runs teardown after a failed setup, so teardown could `chmod -R` and `rm -rf` a `TEST_TMPDIR` the caller's shell exported. Its `setup()` now starts with `TEST_TMPDIR=` (9756087e); the suite alone still gives 213 ok, 0 not ok, 0 getcwd lines. The other six suites assign their temp dir on their first fallible line."

**Location:** `docs/working/research-2026-12-15-health-check-getcwd-warning.md:64`
**Type:** Error-handling / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers setup failing at `source` (the second step) with an exported TEST_TMPDIR, before and after the fix, the 40aa0f2c suite tally and the first fallible line of the other six setups; does not cover a failure in file-level `load` lines, which run before setup (guard-trusted-writes `:23-24`, cc-isolated `:19`).

The two steps before mktemp at 09be70c8 were `pin_hermetic_git` (whose body has `mkdir -p "$empty" || return 1`, `test/hooks/hermetic-git.bash:39`) and `source "$CONFIG_SRC/cc-isolated.sh"`. To force the failure, the suite file was copied, without `devcontainer-config/`, into `$D/{head,base}/test/` next to `hooks/hermetic-git.bash`, so the `source` in setup fails. It was then run with `TEST_TMPDIR=$D/canary2-<v>` exported (`timeout 120 bats --tap -f "resolve_workspace returns the git toplevel" ...`, cwd `$D`, 2026-12-15T20:01:08Z). The 09be70c8 copy exits 1 and removes the canary. The 40aa0f2c copy exits 1 and leaves it in place:

```
head bats exit 1
head: canary survives
base bats exit 1
base: canary REMOVED
```

The 40aa0f2c suite run gives `1..213`, 213 ok, 0 not ok, 0 getcwd lines, exit 0. Each of the other six setups assigns its temp dir on its first fallible line: auto-approve `:10`, generate-reports `:10` and web-grant `:13` `TEST_TMPDIR=$(mktemp -d)`; guard `:32` `TEST_TMPDIR=$(mktemp -d)`; cc-push `:16` `T="$(mktemp -d)"` after the plain assignment `CC_PUSH=...`; cc-verify `:10` `T="$(mktemp -d)"` after `SRC=...`. Even a failing assignment overwrites the old value: `bash -c 'T=keep; T=$(false); echo "status=$? T=[$T]"'` prints `status=1 T=[]`.

**Evidence:** `test/cc-isolated-functions.bats:21-35`, `test/hooks/hermetic-git.bash:37-44`, `$D/setup-fail2-head.txt`, `$D/setup-fail2-base.txt`, `$D/runs/head-test_cc-isolated-functions.bats.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 15: "in each test that `cd`s (dozens of sites ...) ... The teardown is the one place each suite already has ... Only some of the seven source a lib file"

**Location:** `docs/working/research-2026-12-15-health-check-getcwd-warning.md:68-70`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the factual parts of the design notes (site count, pre-existing teardowns, lib sourcing); does not judge the design rationale.

All seven files had a `teardown()` at 09be70c8, and the diff modifies each one rather than adding it (shared.md diff hunks). The cd sites number 21 in-test `cd` lines plus 3 setup `cd`s, about two dozen (Claim 9 and Claim 8). Only `test/hooks/guard-trusted-writes.bats:23` loads from `test/lib/` (`load ../lib/hermetic-env`). cc-isolated loads `hooks/hermetic-git` (`test/cc-isolated-functions.bats:19`), and the other five load nothing.

**Evidence:** `test/hooks/guard-trusted-writes.bats:23-24`, `test/cc-isolated-functions.bats:19`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 16: "The seven changed files alone (`bats --tap`, one process each): getcwd 0 in each; ok/not ok 37/0, 213/0, 48/0, 15/0, 5/0, 49/0, 118/0; exit 0 each."

**Location:** `docs/working/research-2026-12-15-health-check-getcwd-warning.md:75`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the seven suites at 40aa0f2c in this shell; the figures are in the diff's file order (auto-approve, cc-isolated, cc-push, cc-verify, web-grant, generate-reports, guard); does not cover the suites under confinement (unavailable, Claim 18).

`timeout 400 bats --tap <suite>`, cwd the worktree, 2026-12-15T19:54-19:58Z, every exit 0:

```
head-test_auto-approve-allowed-commands.bats.txt   plan=1..37  ok=37  notok=0 getcwd=0
head-test_cc-isolated-functions.bats.txt           plan=1..213 ok=213 notok=0 getcwd=0
head-test_cc-push.bats.txt                         plan=1..48  ok=48  notok=0 getcwd=0
head-test_cc-verify.bats.txt                       plan=1..15  ok=15  notok=0 getcwd=0
head-test_generate-reports-web-grant.bats.txt      plan=1..5   ok=5   notok=0 getcwd=0
head-test_generate-reports.bats.txt                plan=1..49  ok=49  notok=0 getcwd=0
head-test_hooks_guard-trusted-writes.bats.txt      plan=1..118 ok=118 notok=0 getcwd=0
```

**Evidence:** `$D/runs/head-*.txt`, `$D/runs/exits.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 17a: "`scripts/hermeticity-lint --root .`: exit 0, \"140 test file(s) checked, no unstubbed network spawns.\""

**Location:** `docs/working/research-2026-12-15-health-check-getcwd-warning.md:76`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the lint at 40aa0f2c; does not establish runtime hermeticity (the lint says itself that it is triage).

`timeout 120 scripts/hermeticity-lint --root .`, cwd the worktree, 2026-12-15T19:57:33Z, exit 0, first line `hermeticity-lint: 140 test file(s) checked, no unstubbed network spawns.` The author's own capture at `.../hc/lint.txt` matches.

**Evidence:** `$D/lint-r2.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 17b: "No test added or changed a stub; the changed lines are a `cd /` and comments, and cc-verify.bats's one-line teardown is split across lines with the same commands in the same order."

**Location:** `docs/working/research-2026-12-15-health-check-getcwd-warning.md:76`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the full branch diff of test/ at 40aa0f2c; does not affect the lint result (Claim 17a), which is unchanged at 40aa0f2c.

The stub part holds. The list of changed lines was complete when 0a6fc9a9 wrote it, but 9756087e later added a non-comment line that is neither `cd /` nor part of the cc-verify split:

```bash
# test/cc-isolated-functions.bats:21-24
setup() {
  # Clear an inherited value first: teardown runs even when a step below fails
  # before mktemp, and must not chmod or remove a caller's TEST_TMPDIR.
  TEST_TMPDIR=
```

The same doc names this line at `:64`. The precise version: "the changed lines are a `cd /` in each teardown, `TEST_TMPDIR=` at the start of cc-isolated-functions' `setup()`, and comments, ...".

**Evidence:** `test/cc-isolated-functions.bats:21-24`, `git show --stat 9756087e`
**Legibility-target:** for-author

---

## Claim 18: "`scripts/confine-tests.sh --probe`: exit 3, first line \"confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run.\""

**Location:** `docs/working/research-2026-12-15-health-check-getcwd-warning.md:77`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the probe in this container; does not establish confinement status on a host or CI runner.

`timeout 120 scripts/confine-tests.sh --probe`, cwd the worktree, 2026-12-15T19:57:33Z, exit 3, first line `confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run.`

**Evidence:** `$D/probe-r2.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 19: "`scripts/health-check.sh` (full run, output to a file): exit 0 at 49977f32 (the fix commit), 2870 `ok` and 0 `not ok` (the same 2870 as at cd05da1f), and **0** lines holding `getcwd` (110 at cd05da1f). No other stray line sits among the TAP output ... Its BATS lines and last lines: [quoted block]"

**Location:** `docs/working/research-2026-12-15-health-check-getcwd-warning.md:78-88`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the content of the captured log the caller supplied (read-only) and its exit marker; does not re-run the health check, which the brief limited to single suites, and so does not establish a fresh 40aa0f2c run. The 40aa0f2c state of the changed suites is covered by Claim 16.

In `/tmp/claude-1000/s/019119643728/scratchpad/2026-12-15-health-check-getcwd-warning/hc/health.txt`, `grep -c '^ok '` gives 2870, `grep -c '^not ok '` gives 0 and `grep -c getcwd` gives 0. `hc/health.done` holds `exit=0`. The log's mtime is 11:41:36 -0800, which falls after 49977f32 (committed 11:32:59) and before 774f3759 (11:41:58), so the log matches "at 49977f32". The brief gives 2870 at cd05da1f (`09be70c8:docs/working/briefs/...md:12`). The quoted lines are present: `:2696` `  ✓ Fast BATS suites passed (excluding 2 report-dependent suite(s) not run)`, `:3097` `  ✓ Slow BATS suites passed`, `:3098` the `⚠ 2 report-dependent ...` line, and the closing lines `── Running questions ──`, `  ✓ questions: structure valid, indexes current` and `All checks passed.` A filter for lines that are not TAP, check, section or suite-list lines leaves only the title, a "Generate with:" hint and per-check summary lines (`:81`, `:3527`, `:3539`, `:3546`, `:3549-3551`), so no line is stray.

**Evidence:** `hc/health.txt:77,81,2696,3097-3098,3527-3559`, `hc/health.done`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 20: "Proposed line for `guides/test-hermeticity.md` (left unedited ...): \"... bats runs `rm` after teardown, and in a Claude Code shell `rm` is a `/bin/sh` script that prints `sh: 0: getcwd() failed` from a deleted cwd, once per test, in every health-check log.\" ... The log's other `⚠` lines are standing advisories ...: 2 report-dependent suites not run (code-review-format, draft-review-format), skills lacking fixtures, 7 stale spike or thoughts docs, and 3 personas last sampled 226 days ago. No test failed or flaked in the per-file runs or the health check."

**Location:** `docs/working/research-2026-12-15-health-check-getcwd-warning.md:92-94`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the proposed line's mechanism, the guide being unedited, the ⚠ inventory in the captured log and the absence of failures in the log and in this replicate's 15 suite runs; does not establish whether the author's original per-file runs had flakes (not re-observable), or the claim that the advisories predate the branch beyond the fact that the branch does not touch their sources.

The mechanism is the one shown in Claims 10-11, once per test that ends in a deleted cwd. `guides/test-hermeticity.md` exists and is not in `git diff --stat 09be70c8 40aa0f2c`. The log's ⚠ lines are `:3098` (2 report-dependent suites; the runner list names `skills/code-review-format.bats [code-review]` and `skills/draft-review-format.bats [draft-review]`), `:3528` (skills lacking fixtures), `:3531-3537` (3 `docs/spikes/` and 4 `docs/thoughts/` STALE, 7 in all) and `:3542-3544` (3 personas, "last sampled 226 days ago"). The log has 0 `not ok`, and none of this replicate's runs at 09be70c8 or 40aa0f2c had a `not ok`.

**Evidence:** `hc/health.txt:3098,3528-3544`, `$D/runs/*.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 21: "# Leave the dir before removing it: bats runs rm after teardown, and an rm that is a /bin/sh script (Claude Code's rm guard) prints 'sh: 0: getcwd() failed' from a deleted cwd (research-2026-12-15-health-check-getcwd-warning)."

**Location:** `test/auto-approve-allowed-commands.bats:34-36` (identical at `test/cc-isolated-functions.bats:74-76`, `test/cc-push.bats:47-49`, `test/cc-verify.bats:83-85`, `test/generate-reports-web-grant.bats:72-74`, `test/generate-reports.bats:45-47`, `test/hooks/guard-trusted-writes.bats:46-48`)
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers bats 1.8.2's post-teardown `rm`, the guard being a `/bin/sh` script first on PATH, the warning with and without the guard and the fix's effect, plus the cited doc existing; does not cover other bats versions or other rm wrappers.

`/usr/libexec/bats-core/bats-exec-test:322` calls `bats_teardown_trap`, whose `:107` calls `bats_exit_trap`, which runs `rm -f "$BATS_OUT"` at `:199` unconditionally. On the retry path, `:157` adds `rm -r "$BATS_TEST_TMPDIR"`. `command -v rm` gives `/home/node/.claude/rm-guard/9940524362cd179ff6bbb6f55066f999/rm`, whose line 1 is `#!/bin/sh`. The probe prints the warning with the guard and not without it. After `cd /` is added to teardown it prints nothing, and the seven suites go from 110 to 0 (Claims 6, 10, 16). `docs/working/research-2026-12-15-health-check-getcwd-warning.md` exists on the branch.

**Evidence:** `/usr/libexec/bats-core/bats-exec-test:86-108,154-200,314-323`, `$D/out-with-guard.txt`, `$D/out-without-guard.txt`, `$D/out-fixed-with-guard.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 22: "no assertion changes" / every assertion and teardown return status kept in the seven suites (commit 49977f32 body; PR intent)

**Location:** `test/auto-approve-allowed-commands.bats:31-40`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each teardown's last command (its return status), the auto-approve `curl.ran` check and the cc-verify split, plus the effect on following steps; does not cover test bodies, which the diff does not touch.

The diff adds lines only, except for cc-verify. Each teardown still ends with its old last command. Six end with `rm -rf "$TEST_TMPDIR"` or `rm -rf "$T"`, and auto-approve ends with `[ "$ran" -eq 0 ]` (`:39`), whose `ran` comes from the absolute-path check at `:33`, read before `cd /` at `:37`. cc-verify went from `teardown() { chmod -R u+rwx "$T" 2>/dev/null; rm -rf "$T"; }` (09be70c8 `:81`) to this:

```bash
# test/cc-verify.bats:81-88
teardown() {
  chmod -R u+rwx "$T" 2>/dev/null
  # Leave the dir before removing it: ...
  ...
  cd /
  rm -rf "$T"
}
```

The commands are the same and in the same order, and the return status is still that of `rm -rf`. The new line splits do not change error handling, because bats calls teardown under `||`: `/usr/libexec/bats-core/bats-exec-test:99` `teardown >>"$BATS_OUT" 2>&1 || bats_teardown_trap_status="$?"`. The `cd /` does not reach later tests, because each test runs in its own bats-exec-test process (`$D/rm-calls.txt` shows a distinct `bats.<pid>.out` per test). It does not break bats' own paths either, because those are absolute (`/tmp/bats-run-*/bats.N.out` in `$D/rm-calls.txt`). The suites at 40aa0f2c pass with the same plans as at 09be70c8 (Claims 6, 16).

**Evidence:** `test/auto-approve-allowed-commands.bats:31-40`, `test/cc-verify.bats:81-88`, `09be70c8:test/cc-verify.bats:81`, `/usr/libexec/bats-core/bats-exec-test:99`, `$D/rm-calls.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 23: "# Clear an inherited value first: teardown runs even when a step below fails before mktemp, and must not chmod or remove a caller's TEST_TMPDIR."

**Location:** `test/cc-isolated-functions.bats:22-24`
**Type:** Error-handling / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers teardown running after a setup failure at `source` and the empty-value teardown path (`chmod -R u+rwx ""`, `cd /`, `rm -rf ""`) under both the rm guard and ELF rm; does not cover a failure before setup (file-level `load`) or a caller who passes an empty TEST_TMPDIR on purpose.

Teardown runs after a failed setup (`trap "bats_teardown_trap as-exit-trap ..." EXIT`, `/usr/libexec/bats-core/bats-exec-test:314`), and in the canary run the 09be70c8 suite removed an exported `TEST_TMPDIR` while 40aa0f2c did not (Claim 14). With the value empty, teardown runs:

```bash
# test/cc-isolated-functions.bats:71-79
teardown() {
  # The exit-scan tests make dirs unlistable (chmod 0311); rm -rf needs them back.
  chmod -R u+rwx "$TEST_TMPDIR" 2>/dev/null || true
  ...
  cd /
  rm -rf "$TEST_TMPDIR"
}
```

`chmod -R u+rwx ""` prints `chmod: cannot access '': No such file or directory` with exit 1. Teardown discards that message and status (`2>/dev/null || true`). `rm -rf ""` exits 0 with no output, both through the rm guard and through `/usr/bin/rm` (run from `$D`, 2026-12-15T19:53:15Z), and removes nothing. The only side effect left is the `cd /`.

**Evidence:** `test/cc-isolated-functions.bats:21-35,71-79`, `/usr/libexec/bats-core/bats-exec-test:314`, `$D/chmod-empty.txt`, `$D/rm-empty-guard.txt`, `$D/rm-empty-real.txt`, `$D/setup-fail2-*.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 24: Commit 49977f32 message ("Seven suites end tests with the process inside a temp dir that teardown deletes. bats 1.8.2 then runs `rm -f \"$BATS_OUT\"` in its exit trap, and in a Claude Code shell rm is the rm guard, a /bin/sh script, so dash prints \"sh: 0: getcwd() failed\" once per such test: 110 lines a health check. Each teardown now runs `cd /` before its rm -rf; no assertion changes. Research doc records the per-file counts and the probe." Notes: "covers test 90 of guard-trusted-writes, which deletes its own cwd on purpose")

**Location:** `49977f32` (commit message)
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each factual sentence of the body against the bats source, the probe and the suite runs, and the file list (`git show --stat 49977f32`: 7 bats files plus the research doc); does not cover the Confidence tag, which is a judgment.

Mechanism: Claims 10, 11 and 21. Seven suites and 110: Claim 6. `cd /` before rm -rf and no assertion changes: Claims 13 and 22. Test 90: Claims 9 and 13. The research doc in that commit holds the per-file table and the probe (paraphrased — no quote available because this refers to the doc's 49977f32 version, of which `:21-54` at 40aa0f2c still holds the table and the probe).

**Evidence:** `git log --format=%B -1 49977f32`, `git show --stat 49977f32`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 25: Commit 774f3759 message ("docs(research): health check after the fix: 0 getcwd lines (110 before)")

**Location:** `774f3759` (commit message)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the subject's counts against the captured log and the brief, and that the commit touches only the research doc; does not re-run the health check.

`git show --stat 774f3759` lists only the research doc (12 insertions, 2 deletions). The counts are 0 in `hc/health.txt` and 110 at cd05da1f per the brief (Claim 19).

**Evidence:** `git show --stat 774f3759`, `hc/health.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 26: Commit 0a6fc9a9 message ("fix four wordings the pass-1 fact-check flagged: Project-state cite, cc-isolated test 118, the auto-approve assertion order, and cc-verify's teardown split. Doc only.")

**Location:** `0a6fc9a9` (commit message)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the diff is exactly four changed lines in the research doc matching the four named items, and that they match rubric rows A1-A4; does not re-judge the pass-1 findings.

`git show -U0 0a6fc9a9` changes 4 lines of `docs/working/research-...md` only: the Project state line (cd05da1f cite), `117` → `118` in the cc-isolated list, "reads an absolute path before the `cd` and compares the result after it", and the added "cc-verify.bats's one-line teardown is split across lines ...". These match `docs/reviews/code-review-rubric-2026-12-15-health-check-getcwd-warning.md:22-25` (A1-A4, "✅ Fixed in 0a6fc9a9").

**Evidence:** `git show -U0 0a6fc9a9`, `docs/reviews/code-review-rubric-2026-12-15-health-check-getcwd-warning.md:22-25`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 27: Commit 9756087e message ("setup ran two fallible steps before mktemp, and bats runs teardown after a failed setup, so teardown could chmod -R and rm -rf a TEST_TMPDIR exported by the caller's shell. Suite alone: 213 ok, 0 not ok, 0 getcwd lines.")

**Location:** `9756087e` (commit message)
**Type:** Error-handling / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the pre-fix hazard (canary removed at 09be70c8), the fix and the suite tally at 40aa0f2c, which holds the same cc-isolated file as 9756087e; does not cover failures before setup.

See Claim 14 (canary run) and Claim 16 (`1..213`, 213 ok, 0 not ok, 0 getcwd). `git show --stat 9756087e` lists only `test/cc-isolated-functions.bats` (3 insertions), and the file is unchanged in 40aa0f2c (`git show --stat 40aa0f2c` lists no test file).

**Evidence:** `git show --stat 9756087e`, `$D/setup-fail2-*.txt`, `$D/runs/head-test_cc-isolated-functions.bats.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 28: Commit 40aa0f2c message ("docs(review): pass-1 review (loop pass, k=1): 5 amber fixed, 0 open. Rubric, fact-check, security and performance reports for pass 1; the research doc names the setup hardening from security finding 1.")

**Location:** `40aa0f2c` (commit message)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the commit's file list, the rubric's amber tally and the research-doc addition; does not re-judge the pass-1 reviews.

`git show --stat 40aa0f2c` lists four `docs/reviews/*-2026-12-15-health-check-getcwd-warning.md` files (code-fact-check p1, rubric, performance p1, security p1) and +2 lines in the research doc. Those 2 lines are the `:64` paragraph ("One more line, from the pass-1 security review (finding 1 ...") and a blank line. The rubric at `:6` reads "0 red, 0 amber open", and rows A1-A5 (`:22-26`) are each "✅ Fixed".

**Evidence:** `git show --stat 40aa0f2c`, `docs/reviews/code-review-rubric-2026-12-15-health-check-getcwd-warning.md:6,22-26`, `docs/working/research-2026-12-15-health-check-getcwd-warning.md:64`
**Legibility-target:** for-orchestrator-synthesis

---

## Claims Requiring Attention

### Incorrect
(none)

### Stale
- **Claim 17b** (`docs/working/research-2026-12-15-health-check-getcwd-warning.md:76`): "the changed lines are a `cd /` and comments, and cc-verify's ... split" was complete at 0a6fc9a9, but 9756087e then added `TEST_TMPDIR=` to cc-isolated-functions' `setup()`. Name it in the list, or scope the sentence to the teardown changes. The lint result is unaffected.

### Mostly Accurate
(none)

### Unverifiable
(none)

## Goal-Alignment Note
- Success criterion (restated verbatim): a code-fact-check report saved to docs/reviews/code-fact-check-report-final-r2-2026-12-15-health-check-getcwd-warning.md in that worktree, first line `Commit: 40aa0f2c`, every claim tagged with Legibility-target, ending with a Goal-Alignment Note; and your report also returned in your final message.
- Answered: yes. All five named areas were checked, each by execution where it could be run: the bats probe with and without the guard, an rm-call log, the canary setup-failure run before and after 9756087e, the seven suites at 09be70c8 and 40aa0f2c, and the lint and confine probe.
- Out of scope: the full health check was not re-run (brief limited runs to single suites); its claims rest on the supplied log. The other 119 fast suites were not re-run, and their 0 rests on the 110 sum.
- Escalate: Claim 17b, a one-line doc staleness, low severity. Nothing blocking.
- Decisions I made: I exported 09be70c8 with `git archive` into scratch rather than adding a worktree, to leave git metadata untouched. I forced the setup failure by copying the suite into scratch without `devcontainer-config/`, rather than editing any file. I grouped the seven identical teardown comments into one claim (21).
