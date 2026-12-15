Commit: 40aa0f2c
# Code Fact-Check Report

**Repository:** claude-workflows (worktree `/workspace/.worktrees/wt-2026-12-15-health-check-getcwd-warning`)
**Scope:** branch `test/health-check-getcwd-warning`, `git diff 09be70c8..40aa0f2c -- test docs/working` (7 bats suites, 1 research doc) plus the five branch commit messages; `docs/reviews/` pass-1 files read as context only
**Checked:** 2026-12-15
**Commit:** 40aa0f2c
**Replication:** final pass, replicate r3 of 3
**Total claims checked:** 30 (29 numbered, one split into a/b)
**Summary:** 28 verified, 1 mostly accurate, 1 stale, 0 incorrect, 0 unverifiable

Hallucination-pattern log (`docs/reviews/hallucination-patterns.md`) read first. The closest logged class is a per-suite test or tally count in a commit message or doc that the suites do not hold ("All 85 tests", "mode1-equiv 33", "the fast suite (2481 ok ...)"). Every count in this branch was re-run from each suite's own `1..N` plan line and `^ok`/`^not ok`/`getcwd` greps, one file per output file. All match (Claims 7, 15, 17, 20, 27). No claim matches a logged pattern.

Scratch and captured output: `/tmp/claude-1000/s/019119643728/scratchpad/2026-12-15-health-check-getcwd-warning/fc-final-r3/` (abbreviated `$S` below). The base tree was exported with `git archive 09be70c8 -- . ':!docs' ':!runs'` into `$S/base` so the repo's git metadata stays untouched. Every suite run used `timeout 400 bats --tap <file>`, with cwd `$S/base` for base runs and the worktree for head runs, and wrote to its own file under `$S/runs/`.

---

## Claim 1: "Problem framing: a test leaves its process in a temp dir that teardown deletes, and bats then runs `rm` ... the probe below shows bats' own exit trap is the caller, with no background job involved" (with "110 lines a run" in the Goal line)

**Location:** `docs/working/research-2026-12-15-health-check-getcwd-warning.md:3-4`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers which process calls the printing `rm` (bats-exec-test, after teardown, no background job) and the 110 count at 09be70c8. It does not establish that no other harness ever calls `rm` from a deleted cwd outside these seven suites.

A recording `rm` shim placed first on PATH logged every `rm` during the four-line probe. Each test's process makes two calls: teardown's `rm -rf /tmp/tmp.…` and then `rm -f /tmp/bats-run-…/bats.N.out`. The parent of both is `bash /usr/libexec/bats-core/bats-exec-test`, and no other process makes any call (`$S/shim-log.txt`, quoted):

```
rm -rf /tmp/tmp.f7nU7uuUQQ | ppid-cmd=bash /usr/libexec/bats-core/bats-exec-test --dummy-flag /tmp
rm -f /tmp/bats-run-zJIPx1/bats.3960974.out | ppid-cmd=bash /usr/libexec/bats-core/bats-exec-test --dummy-flag /tmp
```

The 110 figure is the sum of the seven base-suite counts in Claim 7.

Command: `PATH="$S/shim:$PATH" timeout 60 bats --tap probe.bats`, cwd `$S`, exit 0, 2026-12-15T19:52:43Z.

**Evidence:** `/usr/libexec/bats-core/bats-exec-test:199`, `$S/shim-log.txt`, `$S/shim-out.txt`, `$S/shim/rm`

---

## Claim 2: "Project state: the health check passes with 110 getcwd lines at cd05da1f (cite: docs/working/briefs/2026-12-15-health-check-getcwd-warning.md); 09be70c8 changes no file under test/ since then, and the seven suites below sum to 110 there." / "Brief: ... (at 09be70c8)"

**Location:** `docs/working/research-2026-12-15-health-check-getcwd-warning.md:5-8`
**Type:** Reference / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the brief's cited figure, the empty `test/` diff from cd05da1f to 09be70c8, and the 110 sum at 09be70c8. It does not establish that a health-check run at 09be70c8 itself printed 110; that rests on the sum plus the unchanged tests.

The brief at 09be70c8 says "The health check passed at a244ef44 and again at cd05da1f (2870 `ok`, none `not ok`), but each log holds 110 such lines" (`docs/working/briefs/2026-12-15-health-check-getcwd-warning.md`, Motive). `git diff --stat cd05da1f 09be70c8 -- test` prints nothing (rc 0), and cd05da1f is an ancestor of 09be70c8. The seven base runs sum to 37+10+2+2+5+49+5 = 110 (Claim 7).

**Evidence:** `docs/working/briefs/2026-12-15-health-check-getcwd-warning.md:11-13` (at 09be70c8), `$S/runs/summary.txt`

---

## Claim 3: "Failure-pattern grep: no matches found ... Failure-pattern skip: no fix(...) commit on this branch; the change is `test(...)`"

**Location:** `docs/working/research-2026-12-15-health-check-getcwd-warning.md:12-14`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the quoted grep at both 09be70c8 and the worktree, and the five commit subjects. It does not establish whether a broader grep would match.

The quoted `grep -inE 'getcwd|deleted-cwd|teardown|rm-guard|warning-every-run|noise' docs/failure-patterns.md` returns rc 1 (no match) in the worktree and on `git show 09be70c8:docs/failure-patterns.md`. The commit subjects are `test:`, `docs(research):` ×2, `test(cc-isolated):` and `docs(review):`, with no `fix(` among them (`git log --format=%s 09be70c8..40aa0f2c`).

Command run in the worktree at about 2026-12-15T19:58Z, exit 1 (the grep's no-match status). Output was printed inline: `grep rc=1`, `base grep rc=1`.

**Evidence:** `docs/failure-patterns.md`, `git log 09be70c8..40aa0f2c`

---

## Claim 4: "The warning only shows in a Claude Code shell. Outside one, `rm` is `/bin/rm` (an ELF binary, which does not call getcwd at start) and the same suites print nothing."

**Location:** `docs/working/research-2026-12-15-health-check-getcwd-warning.md:15`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers that `/bin/rm` is ELF and that the probe prints no warning with the rm-guard dir removed from PATH. It does not establish this by running the seven suites themselves without the guard; I chose not to run whole suites with the safety guard removed.

`file /bin/rm` gives "ELF 64-bit LSB pie executable". With the guard dir dropped from PATH the probe prints only `1..2`, `ok 1 cd into T`, `ok 2 next` (`$S/probe-out.txt`, section "guard off PATH, unfixed"). "The same suites print nothing" is inferred from the mechanism in Claims 1 and 12, not run (paraphrased — no quote available because the claim covers absence of output in runs I deliberately did not make).

Command: `PATH="$NOGUARD" timeout 60 bats --tap probe.bats`, cwd `$S`, exit 0, 2026-12-15T19:52:37Z.

**Evidence:** `$S/probe-out.txt`, `/bin/rm`

---

## Claim 5: "Reproduction: `cd <worktree> && timeout 300 bats --tap test/cc-verify.bats 2>&1 | grep -c getcwd` (2 before the fix, 0 after)."

**Location:** `docs/working/research-2026-12-15-health-check-getcwd-warning.md:19`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the cc-verify count at 09be70c8 (2) and at 40aa0f2c (0). It does not establish counts run outside a Claude Code shell.

`$S/runs/summary.txt`: `runs/base-cc-verify.txt ok=15 notok=0 getcwd=2 plan=1..15 exit=0` and `runs/head-cc-verify.txt ok=15 notok=0 getcwd=0 plan=1..15 exit=0`.

Commands: `timeout 400 bats --tap test/cc-verify.bats`, cwd `$S/base` and the worktree, exit 0 both, 2026-12-15T19:54:02Z–19:58:35Z.

**Evidence:** `$S/runs/base-cc-verify.txt`, `$S/runs/head-cc-verify.txt`

---

## Claim 6: "All 126 fast suites were run one file at a time ... | every other fast suite | 0 | ... The four suites whose basenames collide (`dimensions.bats`, `dimensions-skill.bats` under cowen-critique and yglesias-critique) were rerun under distinct output names: 0 each."

**Location:** `docs/working/research-2026-12-15-health-check-getcwd-warning.md:21`, `:32`, `:34`
**Type:** Configuration / Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the count of 126 fast-tagged suites, the four colliding files (run: 0 each), and the "every other 0" row by inference. It does not establish the author's own run procedure ("8 at once") or a direct run of the other 115 suites at 09be70c8.

`git grep -l '^# @category fast' 09be70c8 -- 'test/*.bats' 'test/**/*.bats'` lists 126 files. The health log's fast listing names 124 suites, plus the 2 report-dependent suites listed as NOT RUN (`hc/health.txt:78-80`). Duplicate basenames among them are exactly `dimensions.bats` and `dimensions-skill.bats`, in `test/skills/cowen-critique/` and `test/skills/yglesias-critique/`. Each of the four printed 0 getcwd lines at base (`$S/runs/collide-summary.txt`). For example: `test/skills/cowen-critique/dimensions.bats ok=8 notok=0 getcwd=0 exit=0`.

The "every other fast suite: 0" row is an inference (paraphrased — no quote available because it covers absence across 115 suites I did not each run). The seven suites sum to the health check's whole total of 110 at cd05da1f, and test/ is unchanged since then (Claim 2). That leaves no count for any other suite.

Command: `timeout 300 bats --tap <file>` for the four files, cwd `$S/base`, exit 0 each, finished 2026-12-15T20:00:03Z.

**Evidence:** `$S/fast-list.txt`, `$S/runs/collide-summary.txt`, `hc/health.txt:78-84`

---

## Claim 7: Per-file getcwd counts at 09be70c8: generate-reports 49, auto-approve-allowed-commands 37, cc-isolated-functions 10, generate-reports-web-grant 5, guard-trusted-writes 5, cc-push 2, cc-verify 2; "Total 110, the health check's count."

**Location:** `docs/working/research-2026-12-15-health-check-getcwd-warning.md:23-34`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers each listed count at 09be70c8, run one file per process in a Claude Code shell. It does not establish counts when the suites run in parallel inside `run-tests.sh` (the health check's 110 at cd05da1f matches the sum, which bears on it).

From `$S/runs/summary.txt`:

```
runs/base-auto-approve-allowed-commands.txt ok=37 notok=0 getcwd=37 plan=1..37 exit=0
runs/base-cc-isolated-functions.txt ok=213 notok=0 getcwd=10 plan=1..213 exit=0
runs/base-cc-push.txt ok=48 notok=0 getcwd=2 plan=1..48 exit=0
runs/base-cc-verify.txt ok=15 notok=0 getcwd=2 plan=1..15 exit=0
runs/base-generate-reports-web-grant.txt ok=5 notok=0 getcwd=5 plan=1..5 exit=0
runs/base-generate-reports.txt ok=48 notok=0 getcwd=49 plan=1..49 exit=0
runs/base-guard-trusted-writes.txt ok=118 notok=0 getcwd=5 plan=1..118 exit=0
```

Sum: 110. The base generate-reports `ok=48` against `1..49` is an interleaving artifact, not a missing test. One warning split a line: `$S/runs/base-generate-reports.txt:48` reads `sh: 0: ok 24 a successful run writes a stamp …`, and the count of `ok [0-9]` anywhere is 49.

Commands: `timeout 400 bats --tap test/<file>`, cwd `$S/base`, exit 0 each, 2026-12-15T19:54:02Z–19:58:35Z.

**Evidence:** `$S/runs/base-*.txt`, `$S/runs/summary.txt`

---

## Claim 8: "One line prints per test whose process ends inside a deleted dir. The line goes to stderr while the `ok N` lines go through bats' TAP stream, so the two interleave and a line sits next to its test's `ok N`, give or take one"

**Location:** `docs/working/research-2026-12-15-health-check-getcwd-warning.md:36`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers one warning per affected test, the stderr/fd-3 split, and the ±1 placement. It does not establish an exact test number from output position alone, which is why the doc's numbers were also checked against `cd` sites (Claim 10).

`bats_exit_trap` writes the result line to fd 3 before the `rm`: `printf 'ok %d %s%s\n' "$BATS_SUITE_TEST_NUMBER" … >&3` (`/usr/libexec/bats-core/bats-exec-test:166-167`, inside `bats_exit_trap` :114-201, read). It then runs `rm -f "$BATS_OUT"` with no redirect (`:199`). In the stderr-only probe run, the warning is the only line (`$S/probe-out.txt`, "stderr only, guard on"). In the base runs, the preceding `ok` number is sometimes one below the owning test. For example, cc-isolated warnings follow `ok 3`, `ok 20` where the `cd` tests are 4 and 21. In auto-approve two warnings follow `ok 1`, `ok 14` and `ok 23` each, and none follows `ok 2`, `ok 15` or `ok 24` (paraphrased — no quote available because the mapping was computed by an awk pass over `$S/runs/base-*.txt`, printed inline).

**Evidence:** `/usr/libexec/bats-core/bats-exec-test:114-201`, `$S/runs/base-*.txt`

---

## Claim 9: "generate-reports.bats (all 49 tests), generate-reports-web-grant.bats (all 5) and auto-approve-allowed-commands.bats (all 37): `setup()` itself `cd`s into the temp dir (`cd "$TEST_TMPDIR"` at line 19 of the first two, `cd "$PROJECT"` at line 28 of the third, a dir under `$TEST_TMPDIR`), and `teardown()` runs `rm -rf "$TEST_TMPDIR"`."

**Location:** `docs/working/research-2026-12-15-health-check-getcwd-warning.md:38`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the three setup `cd` lines and the teardown targets. These lines precede the changed teardowns, so they are the same at 09be70c8 and HEAD. It does not establish that no test `cd`s elsewhere before ending; the 49/5/37 counts in Claim 7 show none does.

```
test/generate-reports.bats:19:   cd "$TEST_TMPDIR" || return 1
test/generate-reports-web-grant.bats:19:   cd "$TEST_TMPDIR" || return 1
test/auto-approve-allowed-commands.bats:18:   PROJECT="$TEST_TMPDIR/project"
test/auto-approve-allowed-commands.bats:28:   cd "$PROJECT" || return 1
```

Teardowns: `rm -rf "$TEST_TMPDIR"` at `test/generate-reports.bats:49`, `test/generate-reports-web-grant.bats:76` and `test/auto-approve-allowed-commands.bats:38`. `bats --count` gives 49, 5 and 37.

**Evidence:** `test/generate-reports.bats:9-50`, `test/generate-reports-web-grant.bats:12-77`, `test/auto-approve-allowed-commands.bats:9-40`

---

## Claim 10: Test numbers and line numbers: cc-isolated "near tests 4, 21, 40, 118, 121, 122, 141, 142, 144, 151"; cc-push "near tests 3 and 47"; cc-verify "tests 6 and 15: `cd "$R"` at lines 157 and 265 before the fix, `$R` under `$T`"; guard-trusted-writes "near tests 54, 56, 88, 90, 91", test 90 "a relative path with a deleted cwd", line 1014 before the fix, `mkdir -p "$gone" && cd "$gone" && rmdir "$gone"`

**Location:** `docs/working/research-2026-12-15-health-check-getcwd-warning.md:39-41`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers each named test's top-level `cd` into a dir under the deleted temp dir, and the two "before the fix" line numbers at 09be70c8. It does not establish the order of the warning lines in the output, which the doc itself marks approximate.

An awk pass counting `@test` headers and listing top-level `cd` lines (not `(cd …)` subshells) gives the following.

- cc-isolated: tests 4 (`:118 cd "$TEST_TMPDIR/proj"`), 21, 40, 118, 121, 122, 141, 142, 144 and 151 (`cd "$SCAN_WS"`). `SCAN_WS="$(git -C "$TEST_TMPDIR/proj" rev-parse --show-toplevel)"` is set at `test/cc-isolated-functions.bats:1713`.
- cc-push: tests 3 (`:135 cd "$T/co"`) and 47 (`:794 cd "$T/co"`).
- cc-verify: at 09be70c8, `157:  cd "$R"` is in test 6 (`@test` at 156, the sixth header) and `265:  cd "$R"; run …` is in test 15 (`@test` at 253). `R="$T/repo"` is set at `test/cc-verify.bats:57`.
- guard-trusted-writes: at 09be70c8, test 90 is `1010:@test "worktree taint: a relative path with a deleted cwd fails closed, no crash (review M1)"`, with `1014:  mkdir -p "$gone" && cd "$gone" && rmdir "$gone"`. Tests 54, 56, 88 and 91 `cd` under `$HOME` (= `$TEST_TMPDIR/home`) or `$REPO` (= `$TEST_TMPDIR/repo`, `:664`).

The base-run neighbours (54 56 88 89 91; cc-isolated 3 20 40 118 …) sit within one of these.

**Evidence:** `test/cc-isolated-functions.bats:118,270,570,1750,1781,1796,2049,2072,2100,2201`, `test/cc-push.bats:135,794`, `git show 09be70c8:test/cc-verify.bats` lines 156-161 and 253-265, `git show 09be70c8:test/hooks/guard-trusted-writes.bats` lines 1010-1017

---

## Claim 11: "A four-line bats file reproduces it ... `bats --tap` prints `ok 1`, then `sh: 0: getcwd() failed: No such file or directory`, then `ok 2`. With the rm-guard directory dropped from PATH it prints no such line."

**Location:** `docs/working/research-2026-12-15-health-check-getcwd-warning.md:45-54`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the quoted probe verbatim, with and without the guard on PATH. It does not establish behavior under other bats versions.

`$S/probe.bats` is the doc's four lines verbatim. Its output (`$S/probe-out.txt`):

```
== guard on PATH, unfixed
1..2
ok 1 cd into T
sh: 0: getcwd() failed: No such file or directory
ok 2 next
exit=0
== guard off PATH, unfixed
1..2
ok 1 cd into T
ok 2 next
exit=0
```

A copy with `cd /;` before the `rm -rf` in teardown prints no warning with the guard on.

Commands: `timeout 60 bats --tap probe.bats`, and the same with `PATH="$NOGUARD"`, cwd `$S`, exit 0 each, 2026-12-15T19:52:37Z.

**Evidence:** `$S/probe.bats`, `$S/probe-fixed.bats`, `$S/probe-out.txt`

---

## Claim 12: "After teardown, bats 1.8.2's `bats_exit_trap` (`/usr/libexec/bats-core/bats-exec-test`, the `rm -f "$BATS_OUT"` line just before `exit "$status"`) runs `rm` from the test's process ... the first `rm` on PATH is `/home/node/.claude/rm-guard/<id>/rm`, a `#!/bin/sh` script ("Stand-in for rm, first on PATH for Claude's shell commands"). dash calls getcwd when it starts and prints the warning to the inherited stderr, which bats does not capture at that point. A PATH shim named `sh` did not fire"

**Location:** `docs/working/research-2026-12-15-health-check-getcwd-warning.md:56`
**Type:** Behavioral / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the bats version and line, the call order teardown → `bats_exit_trap` → `rm`, the guard's path, shebang and header, `/bin/sh` being dash, the uncaptured stderr, and the `sh` shim not firing. It does not establish dash's internals beyond the observed message.

`bats --version` gives `Bats 1.8.2`. In `bats_teardown_trap` (`/usr/libexec/bats-core/bats-exec-test:86-109`, read), `teardown >>"$BATS_OUT" 2>&1 || bats_teardown_trap_status="$?"` (`:99`) is followed by `bats_exit_trap "$killer_pid"` (`:108`). `bats_exit_trap` (`:114-201`, read) ends:

```
  rm -f "$BATS_OUT"
  exit "$status"
}
```

That is `:199-201`, with no redirect on the `rm`. `command -v rm` gives `/home/node/.claude/rm-guard/9940524362cd179ff6bbb6f55066f999/rm`, whose first two lines are `#!/bin/sh` and `# Stand-in for rm, first on PATH for Claude's shell commands (src/utils/shell/rmGuard.ts).`. `ls -l /bin/sh` gives `/bin/sh -> dash`.

A bash `sh` shim first on PATH logged 0 calls while the probe still printed the warning. The shebang is absolute (`$S/shsh-out.txt`, `shim log lines: 0`).

Commands: `PATH="$S/shsh:$PATH" timeout 60 bats --tap probe.bats`, cwd `$S`, exit 0, 2026-12-15T19:59:25Z.

**Evidence:** `/usr/libexec/bats-core/bats-exec-test:86-109,114-201`, `/home/node/.claude/rm-guard/9940524362cd179ff6bbb6f55066f999/rm:1-2`, `$S/shsh-out.txt`, `$S/shsh-log.txt`

---

## Claim 13: "So the trigger is in the tests ..., the printer is the harness's rm guard, and the caller is bats. Nothing outside `test/` needs to change."

**Location:** `docs/working/research-2026-12-15-health-check-getcwd-warning.md:58`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers that a test-only change removes every warning: the seven suites at HEAD print 0, and the health log after the fix holds 0. It does not establish that the health check at 40aa0f2c (after 9756087e) was re-run as a whole.

`git diff --stat 09be70c8 40aa0f2c` touches only `test/*.bats` and `docs/`. All seven head runs show `getcwd=0` (`$S/runs/summary.txt`), and `grep -c getcwd hc/health.txt` gives 0.

**Evidence:** `$S/runs/head-*.txt`, `/tmp/claude-1000/s/019119643728/scratchpad/2026-12-15-health-check-getcwd-warning/hc/health.txt`

---

## Claim 14: "In each of the seven `teardown()`s, `cd /` just before the `rm -rf` that deletes the temp dir, with a three-line comment saying why. Every assertion is kept: the only teardown with one (auto-approve-allowed-commands.bats, `[ "$ran" -eq 0 ]`) reads an absolute path before the `cd` and compares the result after it. Test 90's own deleted cwd is covered too"

**Location:** `docs/working/research-2026-12-15-health-check-getcwd-warning.md:62`
**Type:** Behavioral / Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers placement in all seven teardowns, unchanged test bodies, unchanged assertions, and unchanged teardown return status (the last command is the same in all seven). It does not establish teardown behavior if `cd /` itself failed, which cannot happen on a normal filesystem.

The diff adds only a comment, `cd /`, and (in cc-verify) a reflow, in each teardown. No `@test` body changes (`git diff 09be70c8 40aa0f2c -- test`). auto-approve's teardown (`test/auto-approve-allowed-commands.bats:31-40`, full unit):

```
  local ran=0
  [ -e "$TEST_TMPDIR/curl.ran" ] && ran=1
  # Leave the dir ...
  cd /
  rm -rf "$TEST_TMPDIR"
  [ "$ran" -eq 0 ]
```

The stub writes to that same absolute path: `printf '#!/bin/sh\necho "curl stub ran" >> "%s/curl.ran"\nexit 1\n' "$TEST_TMPDIR"` (`:25`).

Return status: bats calls `teardown >>"$BATS_OUT" 2>&1 || bats_teardown_trap_status="$?"` (`bats-exec-test:99`). Because of the `||`, errexit is off inside teardown, so its status is its last command's. That last command is unchanged in all seven: `[ "$ran" -eq 0 ]` in auto-approve, and `rm -rf "$X"` in the other six. cc-verify's old `chmod -R u+rwx "$T" 2>/dev/null; rm -rf "$T"` becomes the same two commands in the same order, with `cd /` between (`test/cc-verify.bats:81-88`). No other teardown has an assertion: they contain only `chmod … || true`/`chmod … 2>/dev/null`, `cd /` and `rm -rf` (`test/cc-isolated-functions.bats:74-82`, `test/cc-push.bats:46-52`, `test/generate-reports*.bats`, `test/hooks/guard-trusted-writes.bats:45-51`).

All seven head suites pass with 0 not ok, so the curl.ran check still passes (37/0). guard-trusted-writes prints 0 getcwd lines, test 90 included.

Commands: the seven head runs in Claim 17.

**Evidence:** `test/auto-approve-allowed-commands.bats:25,31-40`, `test/cc-verify.bats:81-88`, `/usr/libexec/bats-core/bats-exec-test:99`, `$S/runs/head-*.txt`

---

## Claim 15: "cc-isolated-functions.bats's `setup()` ran two fallible steps before its `mktemp -d`, and bats runs teardown after a failed setup, so teardown could `chmod -R` and `rm -rf` a `TEST_TMPDIR` the caller's shell exported. Its `setup()` now starts with `TEST_TMPDIR=` (9756087e); the suite alone still gives 213 ok, 0 not ok, 0 getcwd lines. The other six suites assign their temp dir on their first fallible line."

**Location:** `docs/working/research-2026-12-15-health-check-getcwd-warning.md:64`
**Type:** Behavioral / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the two fallible steps, teardown running after a setup failure with the inherited value (pre-fix) and an empty value (post-fix), the 213/0/0 run, and the other six setups' first fallible line. It does not establish other suites' exposure to inherited variables other than their temp dir.

In `test/cc-isolated-functions.bats:21-69` (full `setup()`), the lines before `TEST_TMPDIR=$(mktemp -d)` (`:35`) are `pin_hermetic_git` (`:25`) and `source "$CONFIG_SRC/cc-isolated.sh"` (`:33`). `pin_hermetic_git` contains `mkdir -p "$empty" || return 1` (`test/hooks/hermetic-git.bash`). The other lines before mktemp, `unset GIT_TEMPLATE_DIR` and `CONFIG_SRC=…`, cannot fail.

bats calls `setup` from `bats_test_begin` (`/usr/lib/bats-core/test_functions.bash:329-335`), inside the test function, after `trap "bats_teardown_trap as-exit-trap …" EXIT` is armed (`bats-exec-test:314`). A probe with `TEST_TMPDIR=/caller/exported/dir` exported and `false` before `mktemp` logged the following (`$S/setupfail-old.out` / `.log`, `$S/setupfail-new.out` / `.log`):

```
old: teardown ran, TEST_TMPDIR=[/caller/exported/dir]
new: teardown ran, TEST_TMPDIR=[]
```

Head run: `runs/head-cc-isolated-functions.txt ok=213 notok=0 getcwd=0 plan=1..213 exit=0`. The other six assign the temp dir on the first fallible line: `T="$(mktemp -d)"` (`test/cc-push.bats:16`, after the string assignment at `:15`), `T="$(mktemp -d)"; export …` (`test/cc-verify.bats:10`, after `SRC=` at `:9`), and `TEST_TMPDIR=$(mktemp -d)` as the first line of setup in `test/generate-reports.bats:10`, `test/generate-reports-web-grant.bats:13`, `test/auto-approve-allowed-commands.bats:10` and `test/hooks/guard-trusted-writes.bats:32`.

Commands: `TEST_TMPDIR=/caller/exported/dir timeout 60 bats --tap setupfail-{old,new}.bats`, cwd `$S`, exit 1 each (setup failed by design), 2026-12-15T19:59:05Z.

**Evidence:** `test/cc-isolated-functions.bats:21-35`, `test/hooks/hermetic-git.bash` (`pin_hermetic_git`), `/usr/lib/bats-core/test_functions.bash:329-335`, `/usr/libexec/bats-core/bats-exec-test:314`, `$S/setupfail-old.bats`, `$S/setupfail-new.bats`, `$S/setupfail-old.log`, `$S/setupfail-new.log`

---

## Claim 16: Design notes: "`/` always exists, needs no variable and cannot fail"; "Only some of the seven source a lib file"; "test 90 must keep its deleted cwd"

**Location:** `docs/working/research-2026-12-15-health-check-getcwd-warning.md:68-70`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the factual parts of the design notes. It does not verdict the rationale ("reads as if the location mattered", "dozens of sites"), which is opinion.

Only two of the seven load a helper: `test/cc-isolated-functions.bats:19: load hooks/hermetic-git`, and `test/hooks/guard-trusted-writes.bats:23-24: load ../lib/hermetic-env` / `load hermetic-git`. A grep over the other five finds no `load` (paraphrased — no quote available because the claim covers absence of matching grep results). Test 90's subject is its deleted cwd: `mkdir -p "$gone" && cd "$gone" && rmdir "$gone"` (`test/hooks/guard-trusted-writes.bats:1018`).

**Evidence:** `test/cc-isolated-functions.bats:19`, `test/hooks/guard-trusted-writes.bats:23-24,1018`

---

## Claim 17: "The seven changed files alone (`bats --tap`, one process each): getcwd 0 in each; ok/not ok 37/0, 213/0, 48/0, 15/0, 5/0, 49/0, 118/0; exit 0 each."

**Location:** `docs/working/research-2026-12-15-health-check-getcwd-warning.md:75`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the seven suites at 40aa0f2c, in the listed order (alphabetical by path). It does not establish results outside a Claude Code shell or run confined.

```
runs/head-auto-approve-allowed-commands.txt ok=37 notok=0 getcwd=0 plan=1..37 exit=0
runs/head-cc-isolated-functions.txt ok=213 notok=0 getcwd=0 plan=1..213 exit=0
runs/head-cc-push.txt ok=48 notok=0 getcwd=0 plan=1..48 exit=0
runs/head-cc-verify.txt ok=15 notok=0 getcwd=0 plan=1..15 exit=0
runs/head-generate-reports-web-grant.txt ok=5 notok=0 getcwd=0 plan=1..5 exit=0
runs/head-generate-reports.txt ok=49 notok=0 getcwd=0 plan=1..49 exit=0
runs/head-guard-trusted-writes.txt ok=118 notok=0 getcwd=0 plan=1..118 exit=0
```

Commands: `timeout 400 bats --tap test/<file>`, cwd the worktree, exit 0 each, 2026-12-15T19:54:02Z–19:58:35Z.

**Evidence:** `$S/runs/head-*.txt`, `$S/runs/summary.txt`

---

## Claim 18a: "`scripts/hermeticity-lint --root .`: exit 0, "140 test file(s) checked, no unstubbed network spawns." No test added or changed a stub"

**Location:** `docs/working/research-2026-12-15-health-check-getcwd-warning.md:76`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the lint's exit and first line at 40aa0f2c, and that no stub line changed in the diff. It does not establish runtime hermeticity, which the lint itself calls triage.

`$S/lint-out.txt` begins `hermeticity-lint: 140 test file(s) checked, no unstubbed network spawns.` and ends `exit=0`. No line of `git diff 09be70c8 40aa0f2c -- test` touches a stub (paraphrased — no quote available because the claim covers absence in a diff whose every added line is quoted in Claims 14 and 19).

Command: `timeout 120 scripts/hermeticity-lint --root .`, cwd the worktree, exit 0, 2026-12-15T19:57:46Z.

**Evidence:** `$S/lint-out.txt`

---

## Claim 18b: "the changed lines are a `cd /` and comments, and cc-verify.bats's one-line teardown is split across lines with the same commands in the same order."

**Location:** `docs/working/research-2026-12-15-health-check-getcwd-warning.md:76`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the list of changed test lines at 40aa0f2c. It does not change Claim 18a: the added line is not a stub, and the lint at HEAD still passes.

The sentence was accurate when 0a6fc9a9 wrote it. 9756087e later added a non-comment, non-`cd` line to `test/cc-isolated-functions.bats`, setup's `TEST_TMPDIR=` (`:24`), along with its two comment lines (`:22-23`). The precise version: "the changed lines are a `cd /` and comments in each teardown, cc-verify.bats's one-line teardown split across lines with the same commands in the same order, and cc-isolated-functions.bats's new first setup line `TEST_TMPDIR=` (see Fix)." This is low severity: the Fix section at `:64` already names the line.

**Evidence:** `test/cc-isolated-functions.bats:21-24`, `git show 9756087e`

---

## Claim 19: "`scripts/confine-tests.sh --probe`: exit 3, first line "confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run.""

**Location:** `docs/working/research-2026-12-15-health-check-getcwd-warning.md:77`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the probe's exit and first line in this sandbox, as of 2026-12-15T19:57Z. It does not establish the result on a host with a confinement primitive.

`$S/confine-out.txt` starts `confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run.` and ends `exit=3`.

Command: `timeout 120 scripts/confine-tests.sh --probe`, cwd the worktree, exit 3, 2026-12-15T19:58:07Z.

**Evidence:** `$S/confine-out.txt`

---

## Claim 20: "`scripts/health-check.sh` (full run, output to a file): exit 0 at 49977f32 (the fix commit), 2870 `ok` and 0 `not ok` (the same 2870 as at cd05da1f), and **0** lines holding `getcwd` (110 at cd05da1f). No other stray line sits among the TAP output: every line of the log outside the TAP and section lines is a check's own status line." plus the quoted BATS and last lines

**Location:** `docs/working/research-2026-12-15-health-check-getcwd-warning.md:78-88`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the log's counts, its exit marker, the quoted lines, and the absence of stray lines. "At 49977f32" is supported only by timestamps, since the log names no commit. It does not establish a health-check run at 40aa0f2c, which postdates 9756087e's setup change.

Read-only tallies of `hc/health.txt` (3559 lines): `ok=2870 notok=0 getcwd=0`. The sibling marker `hc/health.done` reads `exit=0`. `scripts/health-check.sh:1117-1122` (end of main, read) prints `All checks passed.` only when `$FAIL -eq 0` and then `exit "$FAIL"`.

The log was written at 11:41:36 -0800. 49977f32 was committed at 11:32:59 -0800, and the next commit (774f3759, doc only) at 11:41:58 -0800, so the run's test files are 49977f32's (paraphrased — no quote available because the attribution is inferred from file mtimes and `git log --format=%ci`). The brief gives the 2870 and the 110 at cd05da1f (Claim 2).

Inside the BATS section (`hc/health.txt:77-3099`), every non-TAP line is the runner's own output: section headers (`=== Running fast tests ===`, `=== NOT RUN: … ===`), its indented suite-name listing, blank lines and the three ✓/⚠ status lines. There are 0 `# ` diagnostic lines. The rest of the log is ✓/⚠/section lines and indented info lines. So "status line" holds in the broad sense of the check's own output. The quoted lines match `hc/health.txt:2696`, `:3097`, `:3098` (shortened with "(...)") and `:3556-3559`.

Commands: `grep -c` tallies over the log, cwd `$S`, about 2026-12-15T19:58Z, exit 0.

**Evidence:** `/tmp/claude-1000/s/019119643728/scratchpad/2026-12-15-health-check-getcwd-warning/hc/health.txt`, `/tmp/claude-1000/s/019119643728/scratchpad/2026-12-15-health-check-getcwd-warning/hc/health.done`, `scripts/health-check.sh:1110-1122`

---

## Claim 21: Proposed guide line: "A teardown that deletes a temp dir a test may have `cd`ed into runs `cd /` first: bats runs `rm` after teardown, and in a Claude Code shell `rm` is a `/bin/sh` script that prints `sh: 0: getcwd() failed` from a deleted cwd, once per test, in every health-check log."

**Location:** `docs/working/research-2026-12-15-health-check-getcwd-warning.md:92`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the mechanism (verified in Claims 11-12) and that `guides/test-hermeticity.md` exists and is outside the brief's Paths. It does not establish "every health-check log": a log from a host shell holds none (Claim 4).

The mechanism is right. "In every health-check log" overreaches. The same doc says outside a Claude Code shell "the same suites print nothing" (`:15`), and the probe without the guard prints none (`$S/probe-out.txt`). A precise version: "...once per test that ends in that dir, in every health-check log run from a Claude Code shell." `guides/test-hermeticity.md` exists. The brief's `Paths:` line lists only `test/`, the brief and the research doc.

**Evidence:** `docs/working/research-2026-12-15-health-check-getcwd-warning.md:15,92`, `$S/probe-out.txt`, `docs/working/briefs/2026-12-15-health-check-getcwd-warning.md` (Paths)

---

## Claim 22: "The log's other `⚠` lines are standing advisories ...: 2 report-dependent suites not run (code-review-format, draft-review-format), skills lacking fixtures, 7 stale spike or thoughts docs, and 3 personas last sampled 226 days ago. No test failed or flaked in the per-file runs or the health check."

**Location:** `docs/working/research-2026-12-15-health-check-getcwd-warning.md:94`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the enumeration against the log, the health check's 0 not ok, and my 18 suite runs (0 not ok). It does not establish that the advisories predate the branch from a pre-branch log, or the author's own per-file runs.

`grep -n '⚠' hc/health.txt` gives: `:3098` (2 report-dependent suites, listed at `:79-80` as `skills/code-review-format.bats [code-review]` and `skills/draft-review-format.bats [draft-review]`), `:3528` (`Skills lacking fixtures: …`), `:3531-3537` (7 lines, `docs/spikes/…` ×3 and `docs/thoughts/…` ×4, each `STALE`), and `:3542-3544` (3 personas, `persona last sampled 226 days ago (2026-05-03, threshold 180)`). The persona date and the spike/thoughts paths are outside this diff.

**Evidence:** `/tmp/claude-1000/s/019119643728/scratchpad/2026-12-15-health-check-getcwd-warning/hc/health.txt:79-80,3098,3528,3531-3537,3542-3544`

---

## Claim 23: Teardown comment, identical in all seven suites: "Leave the dir before removing it: bats runs rm after teardown, and an rm that is a /bin/sh script (Claude Code's rm guard) prints 'sh: 0: getcwd() failed' from a deleted cwd (research-2026-12-15-health-check-getcwd-warning)."

**Location:** `test/auto-approve-allowed-commands.bats:34-36` (same text at `test/cc-isolated-functions.bats:74-76`, `test/cc-push.bats:47-49`, `test/cc-verify.bats:83-85`, `test/generate-reports-web-grant.bats:72-74`, `test/generate-reports.bats:45-47`, `test/hooks/guard-trusted-writes.bats:46-48`)
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the order (bats' `rm` after teardown), that an `sh`-script rm prints the warning from a deleted cwd while an ELF rm does not, that each comment sits directly above `cd /` and the `rm -rf`, and that the referenced research doc exists. It does not establish behavior under bats versions other than 1.8.2.

The call order is `teardown` (`bats-exec-test:99`) → `bats_exit_trap` (`:108`) → `rm -f "$BATS_OUT"` (`:199`). The probe shows the warning with the guard (a `#!/bin/sh` script) on PATH and none without it (Claim 11). The recording shim shows the `rm` comes from bats-exec-test after teardown's own `rm` (Claim 1). In each of the seven files the comment is immediately followed by `cd /` and then the `rm -rf` of the temp dir (diff hunks; for example `test/cc-push.bats:50-51`: `cd /` / `rm -rf "$T"`). `docs/working/research-2026-12-15-health-check-getcwd-warning.md` exists.

Commands: as in Claims 1 and 11.

**Evidence:** `/usr/libexec/bats-core/bats-exec-test:99,108,199`, `$S/probe-out.txt`, `$S/shim-log.txt`, the seven teardowns listed in Location

---

## Claim 24: "Clear an inherited value first: teardown runs even when a step below fails before mktemp, and must not chmod or remove a caller's TEST_TMPDIR." (with `TEST_TMPDIR=` as setup's first line)

**Location:** `test/cc-isolated-functions.bats:22-24`
**Type:** Error-handling / Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers teardown running after a pre-mktemp setup failure, and that teardown then sees an empty value. `chmod -R u+rwx ""` fails harmlessly and its error is silenced, `cd /` succeeds, and an empty operand names no file. It does not establish the exact exit status of `rm -rf ""` through the guard. My direct `rm -rf ""` probe was refused by Claude Code's built-in rm safety check; I did not work around it.

The setup-failure probe (Claim 15) shows teardown runs and sees `TEST_TMPDIR=[]` after the fix, against `[/caller/exported/dir]` before it. With an empty value, teardown (`test/cc-isolated-functions.bats:72-82`, full unit) runs:

```
  chmod -R u+rwx "$TEST_TMPDIR" 2>/dev/null || true
  ...
  cd /
  rm -rf "$TEST_TMPDIR"
```

`chmod -R u+rwx ""` prints `chmod: cannot access '': No such file or directory` with exit 1 (`$S/empty-arg-out.txt`). In teardown that is silenced and absorbed by `2>/dev/null || true`. `rm -rf ""` gets an empty pathname, which the kernel resolves to no file (ENOENT). So no directory, the caller's included, can be removed (paraphrased — no quote available because the direct run was blocked by the safety check, as stated in Scope). Its status can only affect a test already failed by its setup.

Commands: `chmod -R u+rwx ""`, cwd `$S`, exit 1, 2026-12-15T19:53:00Z. The setup-fail probes are in Claim 15.

**Evidence:** `test/cc-isolated-functions.bats:21-35,72-82`, `$S/empty-arg-out.txt`, `$S/setupfail-new.log`

---

## Claim 25: Commit 49977f32 message: "Seven suites end tests with the process inside a temp dir that teardown deletes. bats 1.8.2 then runs `rm -f "$BATS_OUT"` in its exit trap, and in a Claude Code shell rm is the rm guard, a /bin/sh script, so dash prints "sh: 0: getcwd() failed" once per such test: 110 lines a health check. Each teardown now runs `cd /` before its rm -rf; no assertion changes. Research doc records the per-file counts and the probe." Notes: "covers test 90 of guard-trusted-writes, which deletes its own cwd on purpose"

**Location:** commit `49977f32` (message body)
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers each factual statement against the code and the runs in Claims 7, 11-12 and 14. It does not establish a health-check count at that exact commit beyond Claim 20.

The commit touches the seven suites plus the research doc (`git show --stat 49977f32`: 8 files). Mechanism: Claim 12. Count: Claim 7. "No assertion changes": Claim 14. Test 90: Claim 10, and guard-trusted-writes prints 0 at head.

**Evidence:** `git show 49977f32`, `$S/runs/summary.txt`

---

## Claim 26: Commit 774f3759 message: "docs(research): health check after the fix: 0 getcwd lines (110 before)"

**Location:** commit `774f3759` (subject)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the two figures against the health log and the brief. It does not establish anything beyond Claim 20.

The commit changes only the research doc (`git show --stat 774f3759`: 1 file, +12 −2). Figures: 0 (`grep -c getcwd hc/health.txt`), and 110 at cd05da1f (the brief).

**Evidence:** `git show 774f3759`, `/tmp/claude-1000/s/019119643728/scratchpad/2026-12-15-health-check-getcwd-warning/hc/health.txt`

---

## Claim 27: Commit 0a6fc9a9 message: "fix four wordings the pass-1 fact-check flagged ... Project-state cite, cc-isolated test 118, the auto-approve assertion order, and cc-verify's teardown split. Doc only."

**Location:** commit `0a6fc9a9` (message body)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers that exactly those four wordings changed, in the research doc only, matching pass-1 fact-check claims 1, 7, 12a and 14b (rubric rows A1-A4). It does not verdict the pass-1 report itself.

`git show 0a6fc9a9` changes 1 file, `docs/working/research-2026-12-15-health-check-getcwd-warning.md`, in four hunks. Project state now cites cd05da1f. `117` becomes `118`. "reads an absolute path, before and after the `cd`" becomes "reads an absolute path before the `cd` and compares the result after it". The lint bullet gains "and cc-verify.bats's one-line teardown is split …". The rubric maps these as `A1 … Fact-check claim 1`, `A2 … claim 7`, `A3 … claim 12a` and `A4 … claim 14b`, each `✅ Fixed in 0a6fc9a9` (`docs/reviews/code-review-rubric-2026-12-15-health-check-getcwd-warning.md:22-25`).

**Evidence:** `git show 0a6fc9a9`, `docs/reviews/code-review-rubric-2026-12-15-health-check-getcwd-warning.md:22-25`

---

## Claim 28: Commit 9756087e message: "Pass-1 security review finding 1 (pre-existing): setup ran two fallible steps before mktemp, and bats runs teardown after a failed setup, so teardown could chmod -R and rm -rf a TEST_TMPDIR exported by the caller's shell. Suite alone: 213 ok, 0 not ok, 0 getcwd lines."

**Location:** commit `9756087e` (message body)
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the same facts as Claim 15, plus the one-file, three-line diff. It does not verdict the pass-1 security report's severity.

`git show --stat 9756087e` shows `test/cc-isolated-functions.bats | 3 +++`: the two comment lines and `TEST_TMPDIR=`. The facts and the 213/0/0 run are in Claim 15. Rubric row A5 names security-reviewer F1 (`docs/reviews/code-review-rubric-2026-12-15-health-check-getcwd-warning.md:26`).

**Evidence:** `git show 9756087e`, `$S/runs/head-cc-isolated-functions.txt`, `$S/setupfail-old.log`, `$S/setupfail-new.log`

---

## Claim 29: Commit 40aa0f2c message: "docs(review): pass-1 review (loop pass, k=1): 5 amber fixed, 0 open ... Rubric, fact-check, security and performance reports for pass 1; the research doc names the setup hardening from security finding 1."

**Location:** commit `40aa0f2c` (message)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the commit's file list, the rubric's amber tally, and the research-doc addition. It does not verdict the pass-1 reports' content, which is out of scope.

`git show --stat 40aa0f2c` lists four `docs/reviews/` files: the fact-check, the rubric, and two `…-review-p1-…` (security and performance). It also adds 2 lines to the research doc, the paragraph at `:64` beginning "One more line, from the pass-1 security review (finding 1 …". The rubric header reads `Status: 🟢 PASSES** — 0 red, 0 amber open`. Rows A1-A5 are each `✅ Fixed`, and its scope line says `pass 1 (`--loop-pass`, k=1)` (`docs/reviews/code-review-rubric-2026-12-15-health-check-getcwd-warning.md:6,22-26`).

**Evidence:** `git show 40aa0f2c`, `docs/reviews/code-review-rubric-2026-12-15-health-check-getcwd-warning.md:6,22-26`

---

## Claims Requiring Attention

### Incorrect
(none)

### Stale
- **Claim 18b** (`docs/working/research-2026-12-15-health-check-getcwd-warning.md:76`): "the changed lines are a `cd /` and comments, and cc-verify's split" predates 9756087e, which added `TEST_TMPDIR=` as cc-isolated-functions' first setup line. Add that line to the list. Low severity: the Fix section names it and it is not a stub.

### Mostly Accurate
- **Claim 21** (`docs/working/research-2026-12-15-health-check-getcwd-warning.md:92`): the proposed guide line's "in every health-check log" holds only for runs from a Claude Code shell (the doc's own `:15`). Say "in every health-check log run from a Claude Code shell", and "once per test that ends in that dir".

### Unverifiable
(none)

## Goal-Alignment Note
- Success criterion (restated verbatim): a code-fact-check report saved to docs/reviews/code-fact-check-report-final-r3-2026-12-15-health-check-getcwd-warning.md in that worktree, first line `Commit: 40aa0f2c`, every claim tagged with Legibility-target, ending with a Goal-Alignment Note; and your report also returned in your final message.
- Answered: yes. All five named areas were checked. All seven suites were re-run at 09be70c8 (git-archive export) and at 40aa0f2c, and the bats/rm-guard mechanism, the setup-failure path and the `sh` shim were each probed.
- Out of scope: I did not run the other 115 fast suites individually at 09be70c8 (the "0" row rests on the 110 sum, Claim 6). I did not run the seven suites with the rm guard removed (only the probe), and I did not re-run the health check (the log was read as given).
- Escalate: `rm -rf ""` could not be executed. Claude Code's built-in rm safety check refused it, and Claim 24 rests on the empty-operand reasoning instead. The brief asks for its status line to go from open to done "in the change that merges this work"; the branch does not do that yet.
- Decisions I made: I grouped the seven identical teardown comments into one claim (23). I split the lint bullet (18a Verified, 18b Stale) because its two parts earn different verdicts.
