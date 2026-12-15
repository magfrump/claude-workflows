Commit: 40aa0f2c
# Code Fact-Check Report

**Repository:** claude-workflows (worktree `/workspace/.worktrees/wt-2026-12-15-health-check-getcwd-warning`)
**Scope:** branch `test/health-check-getcwd-warning`, full branch `git diff 09be70c8..40aa0f2c -- test docs/working` (7 bats suites, 1 research doc) plus the five commit messages (`git log --format=%B 09be70c8..40aa0f2c`). The branch's `docs/reviews/` files are pass-1 review output, read as context only.
**Checked:** 2026-12-15
**Commit:** 40aa0f2c
**Replication:** final confirming pass, replicate r1 of 3
**Total claims checked:** 28 (27 numbered, one of them split into a/b)
**Summary:** 27 verified, 0 mostly accurate, 1 stale, 0 incorrect, 0 unverifiable

Hallucination-pattern log (`docs/reviews/hallucination-patterns.md`) read first. The closest logged class is a per-suite test tally in a commit or doc that the suites do not hold ("mode1-equiv 33 ... holds 25", "the fast suite (2481 ok ...) holds 2435", "All 85 tests"). Every per-suite count in this branch was re-run here from each suite's own output file, with the `1..N` plan line quoted (Claims 6, 15, 26); all match. One name-asserted-from-memory class ("`build-loop.sh --check-answer`") was checked by running each named command (Claims 16a, 17). No claim matches a logged pattern.

Execution logs (every run under `timeout`; every process I started had exited before this report was written): `FC=/tmp/claude-1000/s/019119643728/scratchpad/2026-12-15-health-check-getcwd-warning/fc-final-r1/`. The 09be70c8 tree was exported with `git archive 09be70c8 | tar -x -C $FC/base` (no worktree added, repo metadata untouched). `$FC/run-suites.sh <root> <label> <outdir>` runs the seven suites, one `timeout 400 bats --tap` process each, in parallel, each to its own file `$FC/runs/<label>-<suite>.txt` with a trailing `exit=N` line. Base run 2026-12-15T19:53Z to 19:58:24Z (cwd `$FC/base`); head run from 19:58:24Z (cwd the worktree, HEAD 40aa0f2c). getcwd lines were counted with `grep -cF 'getcwd() failed'` (a bare `getcwd` pattern also matches the scratch path, which holds the word).

---

## Claim 1: "Project state: the health check passes with 110 getcwd lines at cd05da1f (cite: docs/working/briefs/2026-12-15-health-check-getcwd-warning.md); 09be70c8 changes no file under test/ since then, and the seven suites below sum to 110 there."

**Location:** `docs/working/research-2026-12-15-health-check-getcwd-warning.md:5`
**Type:** Reference / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the brief's 110-at-cd05da1f figure, the absence of test/ changes between cd05da1f and 09be70c8, and the seven-suite sum at 09be70c8; does not establish a full health-check run at 09be70c8 (none exists) or a re-read of the cd05da1f log itself (not available; the figure rests on the brief).

The brief says so: `docs/working/briefs/2026-12-15-health-check-getcwd-warning.md:12` reads "The health check passed at a244ef44 and again at cd05da1f (2870 `ok`, none `not ok`), but each log holds 110 such lines". `git merge-base --is-ancestor cd05da1f 09be70c8` succeeds and `git diff --stat cd05da1f 09be70c8 -- test` prints nothing. The seven suites at 09be70c8 give 49 + 37 + 10 + 5 + 5 + 2 + 2 = 110 `getcwd() failed` lines (Claim 6).

**Evidence:** `docs/working/briefs/2026-12-15-health-check-getcwd-warning.md:12`; `$FC/runs/base-*.txt`

**Legibility-target:** for-orchestrator-synthesis

---

## Claim 2: "Failure-pattern grep: no matches found" (grep `grep -inE 'getcwd|deleted-cwd|teardown|rm-guard|warning-every-run|noise' docs/failure-patterns.md`)

**Location:** `docs/working/research-2026-12-15-health-check-getcwd-warning.md:12-13`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the quoted grep against `docs/failure-patterns.md` at 40aa0f2c; does not establish that no failure pattern is relevant under other wording.

Command (cwd the worktree, HEAD 40aa0f2c, 2026-12-15T20:01:18Z): the quoted `grep -inE ...` printed nothing, `exit=1` (no match).

**Evidence:** `docs/failure-patterns.md` (whole file, no match); `$FC/failure-pattern-grep.txt`

**Legibility-target:** for-orchestrator-synthesis

---

## Claim 3: "The warning only shows in a Claude Code shell. Outside one, `rm` is `/bin/rm` (an ELF binary, which does not call getcwd at start) and the same suites print nothing."

**Location:** `docs/working/research-2026-12-15-health-check-getcwd-warning.md:15`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers this container with the rm-guard directory dropped from PATH: the probe file and three affected suites at 09be70c8 (cc-verify, generate-reports-web-grant, cc-push); does not establish the user's host shell, nor auto-approve, cc-isolated, generate-reports or guard-trusted-writes run without the guard.

`file` reports the guard as "POSIX shell script" and `/bin/rm` as "ELF 64-bit LSB pie executable" (`$FC/probe-output.txt`, section E). In a deleted cwd, `rm -f nonexistent` prints `sh: 0: getcwd() failed: No such file or directory` with the guard on PATH (section F) and nothing with it dropped (section G). At 09be70c8 with the guard dropped: cc-verify 15 ok / 0 getcwd, web-grant 5 ok / 0, cc-push 48 ok / 0 (`$FC/runs/base-noguard-*.txt`), against 2, 5 and 2 with the guard on PATH (`$FC/runs/base-cc-verify.txt`, `base-generate-reports-web-grant.txt`, `base-cc-push.txt`).

Commands: `PATH="$NOGUARD_PATH" timeout 300 bats --tap test/<suite>.bats`, cwd `$FC/base`, 2026-12-15T19:59Z, exit 0 each.

**Evidence:** `$FC/probe-output.txt`, `$FC/runs/base-noguard-cc-verify.txt`, `$FC/runs/base-noguard-generate-reports-web-grant.txt`, `$FC/runs/base-noguard-cc-push.txt`

**Legibility-target:** for-orchestrator-synthesis

---

## Claim 4: "Reproduction: `cd <worktree> && timeout 300 bats --tap test/cc-verify.bats 2>&1 | grep -c getcwd` (2 before the fix, 0 after)."

**Location:** `docs/working/research-2026-12-15-health-check-getcwd-warning.md:19`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers cc-verify.bats at 09be70c8 and at 40aa0f2c in this container's Claude Code shell; does not establish the count when the command is run from a cwd whose path contains "getcwd" (the bare `grep -c getcwd` would then also count path text if any test printed it; none did here).

`$FC/runs/base-cc-verify.txt`: `1..15`, 15 ok, 2 `getcwd() failed` lines, `exit=0`. `$FC/runs/head-cc-verify.txt`: `1..15`, 15 ok, 0 lines, `exit=0`.

**Evidence:** `$FC/runs/base-cc-verify.txt`, `$FC/runs/head-cc-verify.txt`

**Legibility-target:** for-orchestrator-synthesis

---

## Claim 5: "All 126 fast suites were run one file at a time with `bats --tap` under `timeout 300`, each to its own output file"

**Location:** `docs/working/research-2026-12-15-health-check-getcwd-warning.md:21`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the number of fast suites (126) at 09be70c8; does not establish that the author's runs happened as described (their output files are not in the review scratch I was pointed at).

`git grep -l '^# @category fast' 09be70c8 -- test/ | grep -c '\.bats$'` prints `126`, and `scripts/run-tests.sh:3` says "Each .bats file must contain a \"# @category fast|slow\" tag comment." The health log agrees: it lists 124 suites under `=== Running fast tests ===` plus 2 under `=== NOT RUN: 2 report-dependent suite(s)` (`hc/health.txt:78-80`, `:83-207`).

**Evidence:** `scripts/run-tests.sh:3`; `/tmp/claude-1000/s/019119643728/scratchpad/2026-12-15-health-check-getcwd-warning/hc/health.txt:78-207`

**Legibility-target:** for-orchestrator-synthesis

---

## Claim 6: Per-file table (generate-reports 49, auto-approve 37, cc-isolated 10, web-grant 5, guard-trusted-writes 5, cc-push 2, cc-verify 2, every other fast suite 0), "Total 110", and "The four suites whose basenames collide ... were rerun under distinct output names: 0 each."

**Location:** `docs/working/research-2026-12-15-health-check-getcwd-warning.md:23-34`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the seven named suites and the four colliding-basename suites at 09be70c8; does not establish the "every other fast suite | 0" row for the remaining 115 suites (not re-run; the seven-suite sum equal to the brief's 110 bears on it).

At 09be70c8 (`$FC/runs/base-<suite>.txt`): generate-reports `1..49` 49 ok, 49 lines; auto-approve `1..37` 37 ok, 37; cc-isolated `1..213` 213 ok, 10; web-grant `1..5` 5 ok, 5; guard-trusted-writes `1..118` 118 ok, 5; cc-push `1..48` 48 ok, 2; cc-verify `1..15` 15 ok, 2; all `exit=0`. Sum 110. The four `test/skills/{cowen,yglesias}-critique/dimensions{,-skill}.bats` at 09be70c8: 8, 3, 8, 4 ok, 0 lines each, exit 0 (`$FC/runs/base-*-dimensions*.txt`). The third yglesias file, `dimensions-conditional.bats`, has no namesake, so "four" is right.

**Evidence:** `$FC/runs/base-*.txt`

**Legibility-target:** for-orchestrator-synthesis

---

## Claim 7: "One line prints per test whose process ends inside a deleted dir. The line goes to stderr while the `ok N` lines go through bats' TAP stream, so the two interleave and a line sits next to its test's `ok N`, give or take one"

**Location:** `docs/working/research-2026-12-15-health-check-getcwd-warning.md:36`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers bats 1.8.2's `ok` write and the warning's position in this replicate's runs; does not establish the ordering in the author's runs (the doc's numbers are from their run, and it says to treat them as approximate).

The `ok` line is written to fd 3: `/usr/libexec/bats-core/bats-exec-test:179-180` `printf 'ok %d %s%s\n' ... "$exit_metadata" >&3`. In my base runs the `ok` just before each warning is: cc-isolated 3, 20, 40, 118, 121, 122, 141, 142, 144, 151; guard-trusted-writes 54, 55, 88, 90, 91; cc-verify 5, 15; cc-push 3, 47. Against the tests that hold the `cd` (Claim 9) four are one lower (4→3, 21→20, 56→55, 6→5), within the stated "give or take one". One warning per affected test: each suite's count equals its number of cd-holding tests (Claim 9) or its test total where setup does the `cd` (Claim 8).

**Evidence:** `/usr/libexec/bats-core/bats-exec-test:179-180`; `$FC/runs/base-*.txt`

**Legibility-target:** for-orchestrator-synthesis

---

## Claim 8: "`setup()` itself `cd`s into the temp dir (`cd \"$TEST_TMPDIR\"` at line 19 of the first two, `cd \"$PROJECT\"` at line 28 of the third, a dir under `$TEST_TMPDIR`), and `teardown()` runs `rm -rf \"$TEST_TMPDIR\"`."

**Location:** `docs/working/research-2026-12-15-health-check-getcwd-warning.md:38`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the three setups and teardowns at 09be70c8 (unchanged at HEAD above teardown); does not establish anything about tests that `cd` elsewhere afterwards.

At 09be70c8: `test/generate-reports.bats:19` `cd "$TEST_TMPDIR" || return 1`; `test/generate-reports-web-grant.bats:19` `cd "$TEST_TMPDIR" || return 1`; `test/auto-approve-allowed-commands.bats:28` `cd "$PROJECT" || return 1`, with `PROJECT="$TEST_TMPDIR/project"` at `:18`. The three teardowns end in `rm -rf "$TEST_TMPDIR"` (HEAD `test/generate-reports.bats:49`, `test/generate-reports-web-grant.bats:76`, `test/auto-approve-allowed-commands.bats:38`).

**Evidence:** `test/generate-reports.bats:9-50`, `test/generate-reports-web-grant.bats:12-77`, `test/auto-approve-allowed-commands.bats:9-40`

**Legibility-target:** for-orchestrator-synthesis

---

## Claim 9: Test identities: cc-isolated "near tests 4, 21, 40, 118, 121, 122, 141, 142, 144, 151"; cc-push "near tests 3 and 47"; cc-verify "tests 6 and 15: `cd \"$R\"` at lines 157 and 265 before the fix"; guard-trusted-writes "near tests 54, 56, 88, 90, 91 ... test 90 (\"a relative path with a deleted cwd\", line 1014 before the fix) removes its own cwd on purpose"

**Location:** `docs/working/research-2026-12-15-health-check-getcwd-warning.md:39-41`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every top-level `cd` (not in a subshell or command substitution) inside an `@test` body of the four suites at 09be70c8, mapped to its test index; does not establish that tests reached only through `run` or subshells leave the cwd unchanged beyond those I read (subshell `cd`s in cc-isolated test 83, 183, 189, 190 and cc-push 1, 34-36, 48 do not move the test's process).

An awk map over `git show 09be70c8:<file>` (index = count of `^@test` lines; `bats --count` equals that count for all seven: 49, 37, 213, 5, 118, 48, 15) gives: cc-isolated tests 4 (`:111` `cd "$TEST_TMPDIR/proj"`), 21 (`:263`), 40 (`:563`), 118 (`:1743` `cd "$SCAN_WS"`), 121, 122, 141, 142, 144, 151; cc-push 3 (`:131` `cd "$T/co"`) and 47 (`:790`); cc-verify 6 (`:157` `cd "$R"`, then `:161` `cd "$T"`, still under `$T`) and 15 (`:265` `cd "$R"; run ...`); guard-trusted-writes 54 (`:539`), 56 (`:568`), 88 (`:992-997`), 90 (`:1014` `mkdir -p "$gone" && cd "$gone" && rmdir "$gone"`), 91 (`:1022` `cd "$REPO"`). Test 90's title at `:1010` is `"worktree taint: a relative path with a deleted cwd fails closed, no crash (review M1)"`. These are exactly the doc's numbers.

**Evidence:** `test/cc-isolated-functions.bats`, `test/cc-push.bats`, `test/cc-verify.bats:156-161,253-265`, `test/hooks/guard-trusted-writes.bats:1010-1017` (all at 09be70c8)

**Legibility-target:** for-orchestrator-synthesis

---

## Claim 10: "A four-line bats file reproduces it ... `bats --tap` prints `ok 1`, then `sh: 0: getcwd() failed: No such file or directory`, then `ok 2`. With the rm-guard directory dropped from PATH it prints no such line."

**Location:** `docs/working/research-2026-12-15-health-check-getcwd-warning.md:45-54`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the quoted four-line file in this container with and without the guard dir; does not establish other bats versions.

`$FC/probe.bats` is the doc's four lines verbatim. Run A (guard on PATH): `1..2`, `ok 1 cd into T`, `sh: 0: getcwd() failed: No such file or directory`, `ok 2 next`, exit 0. Run B (guard dir removed from PATH): `1..2`, `ok 1`, `ok 2`, exit 0. Run C (`cd /` added before `rm -rf` in teardown, guard on PATH): no warning. Command `timeout 60 bats --tap probe.bats`, cwd `$FC`, 2026-12-15T19:52:34Z.

**Evidence:** `$FC/probe.bats`, `$FC/probe-fixed.bats`, `$FC/probe-output.txt`

**Legibility-target:** for-orchestrator-synthesis

---

## Claim 11: "After teardown, bats 1.8.2's `bats_exit_trap` (`/usr/libexec/bats-core/bats-exec-test`, the `rm -f \"$BATS_OUT\"` line just before `exit \"$status\"`) runs `rm` from the test's process, whose cwd teardown has just deleted. In a Claude Code shell the first `rm` on PATH is `/home/node/.claude/rm-guard/<id>/rm`, a `#!/bin/sh` script ... dash calls getcwd when it starts and prints the warning to the inherited stderr, which bats does not capture at that point. A PATH shim named `sh` did not fire, which fits: the kernel runs the shebang's absolute `/bin/sh`."

**Location:** `docs/working/research-2026-12-15-health-check-getcwd-warning.md:56`
**Type:** Behavioral / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers bats 1.8.2 as installed (`bats --version` prints `Bats 1.8.2`), the rm guard on this session's PATH and `/bin/sh -> dash`; does not establish later bats versions or a guard installed under a different shebang.

The call (whole `bats_exit_trap`, `:114-201`, read): `/usr/libexec/bats-core/bats-exec-test:199-200` `rm -f "$BATS_OUT"` / `exit "$status"`. Teardown's own output is redirected (`:99` `teardown >>"$BATS_OUT" 2>&1 || bats_teardown_trap_status="$?"`), but the later `rm` at `:199` is not, so its stderr is the inherited one. `command -v rm` prints `/home/node/.claude/rm-guard/9940524362cd179ff6bbb6f55066f999/rm`, whose first two lines are `#!/bin/sh` and `# Stand-in for rm, first on PATH for Claude's shell commands (src/utils/shell/rmGuard.ts).`; `ls -l /bin/sh` shows `/bin/sh -> dash`. A logging `rm` shim placed ahead of the guard recorded, for test 1 of the probe, `rm -rf <T>` with a live cwd (teardown) and then `rm -f <BATS_OUT>` with a dead cwd, and the warning printed (`$FC/probe-shim-output.txt`). `/bin/sh -c true` in a deleted cwd prints the same line (`$FC/probe-output.txt`, D). An `sh` shim first on PATH logged 0 calls while the warning still printed (`$FC/probe-teardown-sh-output.txt`).

**Evidence:** `/usr/libexec/bats-core/bats-exec-test:86-109,114-201`; `$FC/probe-shim-output.txt`, `$FC/probe-output.txt`, `$FC/probe-teardown-sh-output.txt`

**Legibility-target:** for-orchestrator-synthesis

---

## Claim 12: "In each of the seven `teardown()`s, `cd /` just before the `rm -rf` that deletes the temp dir, with a three-line comment saying why. Every assertion is kept: the only teardown with one (auto-approve-allowed-commands.bats, `[ \"$ran\" -eq 0 ]`) reads an absolute path before the `cd` and compares the result after it. Test 90's own deleted cwd is covered too, since teardown leaves it before bats' `rm` runs."

**Location:** `docs/working/research-2026-12-15-health-check-getcwd-warning.md:62`
**Type:** Behavioral / Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the seven teardowns at 40aa0f2c, their return status (last command) versus 09be70c8, and the test bodies' unchanged assertions; does not establish behavior with a relative `TMPDIR` (then `mktemp -d` returns a relative path and the `rm -rf` after `cd /` would resolve it against `/`; TMPDIR is absolute in this harness).

`git diff 09be70c8..40aa0f2c -- test` changes only the seven teardowns plus the cc-isolated setup (Claim 21): no `@test` body changes. Each teardown now has the three comment lines, `cd /`, then its `rm -rf` (e.g. `test/cc-push.bats:46-52`). The one teardown assertion: `test/auto-approve-allowed-commands.bats:32-39`

```
  local ran=0
  [ -e "$TEST_TMPDIR/curl.ran" ] && ran=1
  ...
  cd /
  rm -rf "$TEST_TMPDIR"
  [ "$ran" -eq 0 ]
```

(comment lines elided; unit `:31-40` read). `TEST_TMPDIR` comes from `TEST_TMPDIR=$(mktemp -d)` at `:10`. Return status: in bats 1.8.2 teardown is called inside an `||` list (`bats-exec-test:99`), so errexit does not stop it and its status is its last command's. A probe confirms: `teardown() { false; touch marker; }` ends `ok` with the marker made, and `teardown() { true; false; }` ends `not ok` (`$FC/probe-teardown-sh-output.txt`). Every teardown's last command is the same before and after (`rm -rf`, or auto-approve's `[ "$ran" -eq 0 ]`). Test 90: its cwd is gone before teardown, and the `cd /` in `test/hooks/guard-trusted-writes.bats:49` precedes the exit trap's `rm`; the head run of that suite prints 0 warnings (Claim 15).

**Evidence:** `test/auto-approve-allowed-commands.bats:9-40`; `/usr/libexec/bats-core/bats-exec-test:99`; `$FC/probe-teardown-sh-output.txt`; `$FC/runs/head-guard-trusted-writes.txt`

**Legibility-target:** for-orchestrator-synthesis

---

## Claim 13: "cc-isolated-functions.bats's `setup()` ran two fallible steps before its `mktemp -d`, and bats runs teardown after a failed setup, so teardown could `chmod -R` and `rm -rf` a `TEST_TMPDIR` the caller's shell exported. Its `setup()` now starts with `TEST_TMPDIR=` (9756087e); the suite alone still gives 213 ok, 0 not ok, 0 getcwd lines. The other six suites assign their temp dir on their first fallible line."

**Location:** `docs/working/research-2026-12-15-health-check-getcwd-warning.md:64`
**Type:** Behavioral / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers cc-isolated's setup at 09be70c8 and 40aa0f2c, a failed-setup probe in both shapes, the head run of the suite, and the first fallible line of the other six setups; does not establish a failure inside the file-level `load hooks/hermetic-git` (outside setup) or a caller-exported `T` in cc-push/cc-verify (each assigns `T` from `mktemp` before any fallible step).

The two steps: `test/cc-isolated-functions.bats:25` `pin_hermetic_git` (whose `mkdir -p "$empty" || return 1` at `test/hooks/hermetic-git.bash:39` can fail) and `:33` `source "$CONFIG_SRC/cc-isolated.sh"`, both before `:35` `TEST_TMPDIR=$(mktemp -d)`; `:29-30` (`unset`, an assignment) cannot fail. Teardown after a failed setup: setup runs inside the test function, and `bats_perform_test` sets `trap "bats_teardown_trap as-exit-trap ..." EXIT` before calling it (`bats-exec-test:314-316`). Probe (`$FC/probe-setupfail-output.txt`): with `TEST_TMPDIR` exported to a sentinel dir and a setup that fails before `mktemp`, the old shape removed the sentinel ("sentinel-old exists? NO") and the new shape kept it ("sentinel-new exists? yes"). Head run: `$FC/runs/head-cc-isolated-functions.txt` `1..213`, 213 ok, 0 not ok, 0 `getcwd() failed`, `exit=0`. First fallible lines of the other six: auto-approve `:10`, generate-reports `:10`, web-grant `:13`, guard-trusted-writes `:32` are each `TEST_TMPDIR=$(mktemp -d)` as setup's first line; cc-push `:16` `T="$(mktemp -d)"` after only the assignment `CC_PUSH=...` at `:15`; cc-verify `:10` `T="$(mktemp -d)"; ...` after only `SRC=...` at `:9`.

**Evidence:** `test/cc-isolated-functions.bats:21-79`; `test/hooks/hermetic-git.bash:37-44`; `/usr/libexec/bats-core/bats-exec-test:294-323`; `$FC/probe-setupfail-output.txt`; `$FC/runs/head-cc-isolated-functions.txt`

**Legibility-target:** for-orchestrator-synthesis

---

## Claim 14: Design notes: "in each test that `cd`s (dozens of sites, and test 90 must keep its deleted cwd)"; "`/` always exists, needs no variable and cannot fail"; "Only some of the seven source a lib file"

**Location:** `docs/working/research-2026-12-15-health-check-getcwd-warning.md:68-70`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the count of `cd` sites and which suites load a `test/lib/` file; does not verdict the design rationale itself (out of scope for this skill).

Top-level `cd` sites inside tests (Claim 9's map): 10 + 2 + 3 + 9 = 24 lines across four suites, plus every test of the three setup-`cd` suites (91 tests) if fixed per test: "dozens" holds. Lib loads (`grep -nE '^load|^\s+load |source '`): only `test/hooks/guard-trusted-writes.bats:23` `load ../lib/hermetic-env` loads from `test/lib/`; `test/cc-isolated-functions.bats:19` loads `hooks/hermetic-git` (in `test/hooks/`), and the rest source only suite-specific scripts.

**Evidence:** `test/hooks/guard-trusted-writes.bats:23-24`, `test/cc-isolated-functions.bats:19`

**Legibility-target:** for-orchestrator-synthesis

---

## Claim 15: "The seven changed files alone (`bats --tap`, one process each): getcwd 0 in each; ok/not ok 37/0, 213/0, 48/0, 15/0, 5/0, 49/0, 118/0; exit 0 each."

**Location:** `docs/working/research-2026-12-15-health-check-getcwd-warning.md:75`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers one run of each suite at 40aa0f2c in this container (alphabetical order of the doc's figures: auto-approve, cc-isolated, cc-push, cc-verify, web-grant, generate-reports, guard-trusted-writes); does not establish flake-freedom across repeated runs.

Head run (cwd the worktree, HEAD 40aa0f2c, 2026-12-15T19:58:24Z to 20:00:38Z, `timeout 400 bats --tap test/<file>` per suite via `$FC/run-suites.sh`), each file's plan line, ok / not ok, `getcwd() failed` count, exit: auto-approve `1..37` 37/0, 0, `exit=0`; cc-isolated `1..213` 213/0, 0, `exit=0`; cc-push `1..48` 48/0, 0, `exit=0`; cc-verify `1..15` 15/0, 0, `exit=0`; web-grant `1..5` 5/0, 0, `exit=0`; generate-reports `1..49` 49/0, 0, `exit=0`; guard-trusted-writes `1..118` 118/0, 0, `exit=0`. All seven match the doc.

**Evidence:** `$FC/runs/head-*.txt`

**Legibility-target:** for-orchestrator-synthesis

---

## Claim 16a: "`scripts/hermeticity-lint --root .`: exit 0, \"140 test file(s) checked, no unstubbed network spawns.\" No test added or changed a stub"

**Location:** `docs/working/research-2026-12-15-health-check-getcwd-warning.md:76`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the lint at 40aa0f2c and the absence of stub changes in the diff; does not establish hermeticity beyond the lint's triage (it says so itself).

Command `timeout 120 scripts/hermeticity-lint --root .`, cwd the worktree, HEAD 40aa0f2c, 2026-12-15T19:54:27Z: first line `hermeticity-lint: 140 test file(s) checked, no unstubbed network spawns.`, `exit=0`. No `+`/`-` line in `git diff 09be70c8..40aa0f2c -- test` touches a stub (the diff is the seven teardowns and three setup lines; shared.md lines 123-241).

**Evidence:** `$FC/lint-output.txt`

**Legibility-target:** for-orchestrator-synthesis

---

## Claim 16b: "the changed lines are a `cd /` and comments, and cc-verify.bats's one-line teardown is split across lines with the same commands in the same order."

**Location:** `docs/working/research-2026-12-15-health-check-getcwd-warning.md:76`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the enumeration of changed test lines at 40aa0f2c; does not affect the lint result (16a) or the hermeticity conclusion, since the extra line is not a stub.

Accurate when written (49977f32, reworded in 0a6fc9a9), but 9756087e later added a non-comment line: `test/cc-isolated-functions.bats:24` `TEST_TMPDIR=` (with its two comment lines at `:22-23`). The full branch's changed test lines are now `cd /`, comments, the cc-verify split (old `teardown() { chmod -R u+rwx "$T" 2>/dev/null; rm -rf "$T"; }` at 09be70c8 `:81`; new `:81-88`, same two commands in the same order with `cd /` between) and that one assignment. The doc's Fix section (`:64`) does name the setup line, so a reader of the whole doc is not misled about the change; this sentence alone is. Precise version: "... the changed lines are a `cd /`, comments, cc-verify.bats's split teardown and cc-isolated's `TEST_TMPDIR=` (9756087e)".

**Evidence:** `test/cc-isolated-functions.bats:22-24`; `test/cc-verify.bats:81-88`; `git show 9756087e`

**Legibility-target:** for-author

---

## Claim 17: "`scripts/confine-tests.sh --probe`: exit 3, first line \"confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run.\""

**Location:** `docs/working/research-2026-12-15-health-check-getcwd-warning.md:77`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers this container at 2026-12-15T19:54:59Z; does not establish confinement on a host or CI runner.

Command `timeout 60 scripts/confine-tests.sh --probe`, cwd the worktree: first output line `confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run.`, `exit=3`.

**Evidence:** `$FC/probe-confine-output.txt`

**Legibility-target:** for-orchestrator-synthesis

---

## Claim 18: "`scripts/health-check.sh` (full run, output to a file): exit 0 at 49977f32 (the fix commit), 2870 `ok` and 0 `not ok` (the same 2870 as at cd05da1f), and **0** lines holding `getcwd` (110 at cd05da1f). No other stray line sits among the TAP output ... Its BATS lines and last lines: [quoted block]"

**Location:** `docs/working/research-2026-12-15-health-check-getcwd-warning.md:78-88`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the log `hc/health.txt` and `hc/health.done` (read-only); does not establish which commit was checked out from the log itself (it records none; the timestamps fit 49977f32), nor the cd05da1f figures beyond the brief.

Counts over `/tmp/claude-1000/s/019119643728/scratchpad/2026-12-15-health-check-getcwd-warning/hc/health.txt` (3559 lines): `^ok ` 2870, `not ok` 0, `getcwd` 0. `hc/health.done` holds `exit=0`. Log mtime 2026-12-15 11:41 PST; 49977f32 is dated 11:32:59 and the next commit, 774f3759, 11:41:58, so the run sat at the fix commit. 2870 at cd05da1f: brief `:12` "(2870 `ok`, none `not ok`)". Quoted lines are present: `:2696` `✓ Fast BATS suites passed (excluding 2 report-dependent suite(s) not run)`, `:3097` `✓ Slow BATS suites passed`, `:3098` `⚠ 2 report-dependent BATS suite(s) NOT RUN — ...` (abbreviated in the doc with `(...)`), and the log's last lines `── Running questions ──`, `✓ questions: structure valid, indexes current`, blank, `All checks passed.` Stray lines: excluding TAP lines, `✓`/`⚠`/`──` status lines, blanks and suite-name listing lines, what remains is the header, the runner's `===` section and `Generate with:` lines, and the Coverage/Freshness/Persona-freshness/MD-file summary lines (`:3527`, `:3539`, `:3546`, `:3549-3551`): all check or runner output, none a warning.

**Evidence:** `hc/health.txt:2696,3097-3098,3527-3559`; `hc/health.done`; `docs/working/briefs/2026-12-15-health-check-getcwd-warning.md:12`

**Legibility-target:** for-orchestrator-synthesis

---

## Claim 19: "For the dev cycle" lines: the proposed guide line ("bats runs `rm` after teardown, and in a Claude Code shell `rm` is a `/bin/sh` script that prints `sh: 0: getcwd() failed` from a deleted cwd, once per test, in every health-check log"), "left unedited", and "The log's other `⚠` lines are standing advisories ...: 2 report-dependent suites not run (code-review-format, draft-review-format), skills lacking fixtures, 7 stale spike or thoughts docs, and 3 personas last sampled 226 days ago. No test failed or flaked in the per-file runs or the health check."

**Location:** `docs/working/research-2026-12-15-health-check-getcwd-warning.md:92-94`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the proposed line's mechanism (Claims 10-11), that `guides/test-hermeticity.md` is untouched, and the `⚠` lines in `hc/health.txt`; does not establish that those advisories predate the branch from an older log (none read), nor the author's per-file runs (mine show 0 not ok).

`git diff --stat 09be70c8..40aa0f2c` lists no `guides/` file. The proposed line's "once per test" reads in its own context (a test that `cd`ed into the dir), matching Claim 7. `⚠` lines in the log: `:3098` (2 report-dependent suites; `:79-80` name `skills/code-review-format.bats` and `skills/draft-review-format.bats`), `:3528` (skills lacking fixtures), `:3531-3537` (3 `docs/spikes/` + 4 `docs/thoughts/` STALE = 7), `:3542-3544` (3 personas, "last sampled 226 days ago"). None of those files is in the branch diff. `not ok` count 0 in the log and in every one of my runs.

**Evidence:** `hc/health.txt:79-80,3098,3528-3544`; `$FC/runs/*.txt`

**Legibility-target:** for-orchestrator-synthesis

---

## Claim 20: Seven teardown comments: "Leave the dir before removing it: bats runs rm after teardown, and an rm that is a /bin/sh script (Claude Code's rm guard) prints 'sh: 0: getcwd() failed' from a deleted cwd (research-2026-12-15-health-check-getcwd-warning)."

**Location:** `test/auto-approve-allowed-commands.bats:34-36` (same text at `test/cc-isolated-functions.bats:74-76`, `test/cc-push.bats:47-49`, `test/cc-verify.bats:83-85`, `test/generate-reports-web-grant.bats:72-74`, `test/generate-reports.bats:45-47`, `test/hooks/guard-trusted-writes.bats:46-48`)
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the mechanism under bats 1.8.2 with the rm guard on PATH, each comment's placement directly before `cd /` and the `rm -rf`, and the cited doc's existence; does not establish other bats versions (a later bats that runs no external `rm` after teardown would make the comment's first half stale).

Mechanism: Claims 10-11 (bats' `rm -f "$BATS_OUT"` at `bats-exec-test:199` after teardown; guard is `#!/bin/sh`; dash prints the line from a deleted cwd; dropping the guard removes it). Placement: each comment is followed by `cd /` and then the suite's `rm -rf` (e.g. `test/cc-verify.bats:86-87` `cd /` / `rm -rf "$T"`). Reference: `docs/working/research-2026-12-15-health-check-getcwd-warning.md` exists. Effect: 0 warnings in each head run (Claim 15).

**Evidence:** the seven locations above; `/usr/libexec/bats-core/bats-exec-test:199`; `$FC/probe-output.txt`, `$FC/probe-shim-output.txt`

**Legibility-target:** for-orchestrator-synthesis

---

## Claim 21: "Clear an inherited value first: teardown runs even when a step below fails before mktemp, and must not chmod or remove a caller's TEST_TMPDIR." (followed by `TEST_TMPDIR=`)

**Location:** `test/cc-isolated-functions.bats:22-24`
**Type:** Error-handling / Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a setup failure at any step from `:25` to `:35` with an exported `TEST_TMPDIR`, under both the rm guard and `/bin/rm`; does not establish a failure in the file-level `load` at `:19`, which runs before any setup.

With `TEST_TMPDIR` empty, teardown (`:71-79`, read whole) runs `chmod -R u+rwx "" 2>/dev/null || true` — `chmod: cannot access '': No such file or directory`, exit 1, swallowed by `|| true` — then `cd /`, then `rm -rf ""`, which exits 0 and removes nothing with both the guard and `/bin/rm` (run in an empty scratch dir; listing empty afterwards). The assignment keeps the variable exported if the caller exported it, but with an empty value. Failed-setup probe: old shape deleted the caller's dir, new shape kept it (`$FC/probe-setupfail-output.txt`). The test still reports `not ok` from setup in both shapes, so no failure is masked.

**Evidence:** `test/cc-isolated-functions.bats:21-79`; `$FC/probe-setupfail-output.txt`

**Legibility-target:** for-orchestrator-synthesis

---

## Claim 22: cc-verify's teardown split keeps its commands and return status ("same commands in the same order", research `:76`; "no assertion changes", 49977f32)

**Location:** `test/cc-verify.bats:81-88`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the old one-liner at 09be70c8 `:81` versus HEAD `:81-88` and their return status under bats 1.8.2; does not establish behavior if `cd /` could fail (it cannot in this environment).

Old: `teardown() { chmod -R u+rwx "$T" 2>/dev/null; rm -rf "$T"; }`. New: `chmod -R u+rwx "$T" 2>/dev/null` (`:82`), comment (`:83-85`), `cd /` (`:86`), `rm -rf "$T"` (`:87`). Both return the `rm -rf` status (teardown status is its last command, Claim 12's probe); `chmod` keeps its lack of `|| true` in both. Head run 15/15 ok, 0 warnings.

**Evidence:** `test/cc-verify.bats:81-88`; `git show 09be70c8:test/cc-verify.bats` line 81; `$FC/runs/head-cc-verify.txt`

**Legibility-target:** for-orchestrator-synthesis

---

## Claim 23: Commit 49977f32 message ("Seven suites end tests with the process inside a temp dir that teardown deletes. bats 1.8.2 then runs `rm -f \"$BATS_OUT\"` in its exit trap, and in a Claude Code shell rm is the rm guard, a /bin/sh script, so dash prints \"sh: 0: getcwd() failed\" once per such test: 110 lines a health check. Each teardown now runs `cd /` before its rm -rf; no assertion changes. Research doc records the per-file counts and the probe." Notes: "fix placed in teardown rather than each cd site (covers test 90 of guard-trusted-writes, which deletes its own cwd on purpose).")

**Location:** commit `49977f32` (message body)
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every factual statement in the message against the commit's diff and the runs above; does not establish the health-check figure at 49977f32 from this message (that is Claim 18).

Mechanism: Claims 10-11. 110: Claim 6. `git show --stat 49977f32` lists the seven suites and the research doc; no `@test` body changes (Claim 12). The doc at 49977f32 holds the per-file table (`:25-31`) and the probe (`:48`). Test 90: Claim 9.

**Evidence:** `git show 49977f32`; `$FC/runs/base-*.txt`

**Legibility-target:** for-orchestrator-synthesis

---

## Claim 24: Commit 774f3759 subject "docs(research): health check after the fix: 0 getcwd lines (110 before)"

**Location:** commit `774f3759` (subject)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers what the commit changes (research doc only) and its figures; the figures themselves are checked in Claim 18.

`git show --stat 774f3759`: one file, `docs/working/research-2026-12-15-health-check-getcwd-warning.md`, 12 insertions, 2 deletions, replacing `HEALTH_CHECK_RESULT_PLACEHOLDER` and `OTHER_WARNINGS_PLACEHOLDER`. No placeholder remains at HEAD (`grep -c PLACEHOLDER` prints 0).

**Evidence:** `git show 774f3759`

**Legibility-target:** for-orchestrator-synthesis

---

## Claim 25: Commit 0a6fc9a9 ("fix four wordings the pass-1 fact-check flagged: Project-state cite, cc-isolated test 118, the auto-approve assertion order, and cc-verify's teardown split. Doc only.")

**Location:** commit `0a6fc9a9` (message body)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the commit's diff against the pass-1 report's four Mostly-accurate items; does not re-verdict the pass-1 report.

`git show --stat 0a6fc9a9`: one file, the research doc, 4 insertions and 4 deletions: lines 5 (project state), 39 (117→118), 62 (auto-approve wording) and 76 (cc-verify split). They map one-to-one to `docs/reviews/code-fact-check-report-p1-2026-12-15-health-check-getcwd-warning.md:388-391` (Claims 1, 7, 12a, 14b of that report).

**Evidence:** `git show 0a6fc9a9`; `docs/reviews/code-fact-check-report-p1-2026-12-15-health-check-getcwd-warning.md:387-391`

**Legibility-target:** for-orchestrator-synthesis

---

## Claim 26: Commit 9756087e ("setup ran two fallible steps before mktemp, and bats runs teardown after a failed setup, so teardown could chmod -R and rm -rf a TEST_TMPDIR exported by the caller's shell. Suite alone: 213 ok, 0 not ok, 0 getcwd lines.")

**Location:** commit `9756087e` (message body)
**Type:** Error-handling / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the commit's diff (one file, 3 insertions) and the suite at 40aa0f2c (whose cc-isolated file equals 9756087e's: `git diff 9756087e 40aa0f2c -- test` is empty); does not establish a run at exactly 9756087e beyond that equality.

`git show --stat 9756087e`: `test/cc-isolated-functions.bats`, 3 insertions (`:22-24`). Mechanism: Claims 13 and 21. Head run: `$FC/runs/head-cc-isolated-functions.txt` `1..213`, 213 ok, 0 not ok, 0 `getcwd() failed`, `exit=0`.

**Evidence:** `git show 9756087e`; `$FC/runs/head-cc-isolated-functions.txt`

**Legibility-target:** for-orchestrator-synthesis

---

## Claim 27: Commit 40aa0f2c ("docs(review): pass-1 review (loop pass, k=1): 5 amber fixed, 0 open" / "Rubric, fact-check, security and performance reports for pass 1; the research doc names the setup hardening from security finding 1.")

**Location:** commit `40aa0f2c` (message)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the files the commit adds and the rubric's amber tally; does not re-verdict the pass-1 reports' content.

`git show --stat 40aa0f2c`: `code-fact-check-report-p1-...`, `code-review-rubric-...`, `performance-review-p1-...`, `security-review-p1-...` under `docs/reviews/`, and 2 lines added to the research doc (`:64`, the setup-hardening paragraph naming "the pass-1 security review (finding 1 ...)"). The rubric rows A1-A5 (`docs/reviews/code-review-rubric-2026-12-15-health-check-getcwd-warning.md:22-26`) are the five ambers, each marked "✅ Fixed in" 0a6fc9a9 or 9756087e, and `:6` reads "0 red, 0 amber open".

**Evidence:** `git show 40aa0f2c`; `docs/reviews/code-review-rubric-2026-12-15-health-check-getcwd-warning.md:6,22-26`

**Legibility-target:** for-orchestrator-synthesis

---

## Claims Requiring Attention

### Incorrect
(none)

### Stale
- **Claim 16b** (`docs/working/research-2026-12-15-health-check-getcwd-warning.md:76`): "the changed lines are a `cd /` and comments, and cc-verify's ... split" predates 9756087e, which added `TEST_TMPDIR=` at `test/cc-isolated-functions.bats:24`; add it to the list (the doc's `:64` already describes it, and the lint result is unaffected).

### Mostly Accurate
(none)

### Unverifiable
(none)

## Goal-Alignment Note
- Success criterion (restated verbatim): a code-fact-check report saved to docs/reviews/code-fact-check-report-final-r1-2026-12-15-health-check-getcwd-warning.md in that worktree, first line `Commit: 40aa0f2c`, every claim tagged with Legibility-target, ending with a Goal-Alignment Note; and your report also returned in your final message.
- Answered: yes. All five named areas were checked by running the code that exercises them: (1) teardown comments: bats 1.8.2 source, `command -v rm`, the probe with and without the guard, plus a logging `rm` shim (Claims 10, 11, 20); (2) the cc-isolated setup comment and the empty-string `chmod`/`rm` behavior, with a failed-setup probe in old and new shapes (Claims 13, 21); (3) assertions and teardown statuses, including errexit-in-teardown behavior (Claims 12, 22); (4) every factual line of the research doc, with the seven suites re-run at 09be70c8 and at 40aa0f2c (Claims 1-19); (5) the five commit messages (Claims 23-27).
- Out of scope / not done: the "every other fast suite | 0" row (115 suites not re-run; the seven-suite sum matches 110); no full health-check run of my own (the log was read, not regenerated); four of the seven suites were not run without the guard.
- Escalate: nothing blocking. One for-author wording fix (Claim 16b, Stale, doc-only).
- Decisions I made: exported 09be70c8 with `git archive` into my scratch dir rather than adding a worktree; grouped the seven identical teardown comments into one claim (20); counted warnings with `grep -cF 'getcwd() failed'` because my scratch path contains the word "getcwd".
