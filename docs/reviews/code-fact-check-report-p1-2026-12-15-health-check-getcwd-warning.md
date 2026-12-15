Commit: 49977f32
# Code Fact-Check Report

**Repository:** claude-workflows (worktree `/workspace/.worktrees/wt-2026-12-15-health-check-getcwd-warning`)
**Scope:** branch `test/health-check-getcwd-warning`, `git diff 09be70c8..49977f32` (8 files: 7 bats suites, 1 research doc) plus the commit message of 49977f32
**Checked:** 2026-12-15
**Commit:** 49977f32
**Replication:** k=1 (loop pass, decision 031)
**Total claims checked:** 19 (17 numbered, two of them split into a/b)
**Summary:** 15 verified, 4 mostly accurate, 0 stale, 0 incorrect, 0 unverifiable

Hallucination-pattern log (`docs/reviews/hallucination-patterns.md`) read first. The closest logged class is a wrong per-suite test count in a commit or doc ("mode1-equiv 33 ... holds 25", "the fast suite (2481 ok ...) holds 2435"); every per-suite count in this diff was re-run and matches (Claims 3, 13). No claim matches a logged pattern.

Not verdicted, noted only: the research doc carries two unfilled placeholders, `HEALTH_CHECK_RESULT_PLACEHOLDER` (`docs/working/research-2026-12-15-health-check-getcwd-warning.md:76`, expected per the brief) and `OTHER_WARNINGS_PLACEHOLDER` (`docs/working/research-2026-12-15-health-check-getcwd-warning.md:82`, the "Other warnings or flakes seen in these runs" line). The second one was not named in the brief as expected-to-fill; it needs filling before merge as well.

Execution logs (all runs under `timeout`, all processes exited before this report): `/tmp/claude-1000/s/019119643728/scratchpad/2026-12-15-health-check-getcwd-warning/fc-p1/`. The 09be70c8 tree was exported with `git archive 09be70c8 | tar -x -C fc-p1/base` (no worktree created); `run7.sh` there runs the seven suites, one `bats --tap` process each, in parallel.

---

## Claim 1: "Project state: health check passes with 110 getcwd lines at cd05da1f and 09be70c8 (cite: docs/working/briefs/2026-12-15-health-check-getcwd-warning.md)"

**Location:** `docs/working/research-2026-12-15-health-check-getcwd-warning.md:5`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the brief's 110-at-cd05da1f figure and the 110 sum of the seven suites at 09be70c8; does not establish a full health-check run at 09be70c8 (none was run here) nor that the other 119 fast suites print 0 at 09be70c8.

The cited brief supports only cd05da1f: `docs/working/briefs/2026-12-15-health-check-getcwd-warning.md:12` at 09be70c8 reads "The health check passed at a244ef44 and again at cd05da1f (2870 `ok`, none `not ok`), but each log holds 110 such lines". It names no count at 09be70c8. The 09be70c8 figure is nonetheless consistent: `git diff --name-only cd05da1f 09be70c8 | grep -c '^test/'` prints `0` (no test file changed between the two), and the seven suites run at 09be70c8 sum to 110 (Claim 3). Precise version: "110 at cd05da1f (brief); 09be70c8 changes no test file and the seven suites sum to 110 there."

**Evidence:** `docs/working/briefs/2026-12-15-health-check-getcwd-warning.md:12` (at 09be70c8); fc-p1/base-*.txt

**Legibility-target:** for-author

---

## Claim 2: "Outside one, `rm` is `/bin/rm` (an ELF binary, which does not call getcwd at start) and the same suites print nothing."

**Location:** `docs/working/research-2026-12-15-health-check-getcwd-warning.md:15`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the probe file and one affected suite (generate-reports-web-grant.bats at 09be70c8) run with the rm-guard directory dropped from PATH in this container; does not establish behavior on the user's host shell, nor the other six suites without the guard.

`/bin` is a symlink to `usr/bin` and `/bin/rm` starts with the ELF magic (`head -c 4 /bin/rm | od -c` prints `177 E L F`). With the rm-guard dir removed from PATH, `command -v rm` prints `/usr/bin/rm`; the probe then prints only `ok 1` / `ok 2` (fc-p1/probe-noguard.txt), and generate-reports-web-grant.bats at 09be70c8 prints 0 getcwd lines and 5 `ok` (fc-p1/base-noguard-web-grant.txt), against 5 getcwd lines for the same file with the guard on PATH (fc-p1/base-generate-reports-web-grant.txt).

Commands (cwd `fc-p1/` and `fc-p1/base/`): `PATH="$NOGUARD" timeout 60 bats --tap probe.bats` exit 0, 2026-12-15T19:34:07Z; `PATH="$NOGUARD" timeout 300 bats --tap test/generate-reports-web-grant.bats` exit 0, 2026-12-15T19:40:12Z.

**Evidence:** fc-p1/probe-noguard.txt, fc-p1/base-noguard-web-grant.txt, fc-p1/base-generate-reports-web-grant.txt

**Legibility-target:** for-orchestrator-synthesis

---

## Claim 3: "Reproduction: ... `bats --tap test/cc-verify.bats 2>&1 | grep -c getcwd` (2 before the fix, 0 after)" and the per-file table "generate-reports 49, auto-approve-allowed-commands 37, cc-isolated-functions 10, generate-reports-web-grant 5, guard-trusted-writes 5, cc-push 2, cc-verify 2 ... Total 110"

**Location:** `docs/working/research-2026-12-15-health-check-getcwd-warning.md:19-34`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the seven listed suites' getcwd counts at 09be70c8 and at 49977f32 in this container's Claude Code shell; does not establish the "every other fast suite | 0" row or the four colliding-basename reruns (not re-run here).

Command: `timeout 590 ./run7.sh "$D/base" "$D/base"` (cwd fc-p1, 09be70c8 tree), exit 0, started 2026-12-15T19:38:26Z; per file `grep -c getcwd`: auto-approve-allowed-commands 37, cc-isolated-functions 10 (213 ok), cc-push 2, cc-verify 2, generate-reports-web-grant 5, generate-reports 49, guard-trusted-writes 5. Sum computed with `python3 -c 'print(49+37+10+5+5+2+2)'` → `110`. At 49977f32 (`timeout 600 ./run7.sh <worktree> "$D/head"`, exit 0, started 2026-12-15T19:34:40Z) every file prints 0, including cc-verify (2 → 0, the Reproduction line).

**Evidence:** fc-p1/base-*.txt, fc-p1/head-*.txt, fc-p1/run7.sh

**Legibility-target:** for-orchestrator-synthesis

---

## Claim 4: "All 126 fast suites were run one file at a time ... The four suites whose basenames collide (`dimensions.bats`, `dimensions-skill.bats` under cowen-critique and yglesias-critique)"

**Location:** `docs/working/research-2026-12-15-health-check-getcwd-warning.md:21`, `:34`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the count of `# @category fast` suites under `test/` and the four colliding basenames; does not establish that the author ran them all (only the outcome sum in Claim 3 bears on that).

`rg -l '^# @category fast' -g '*.bats' test | wc -l` prints `126` in the 09be70c8 tree (the 136 repo-wide includes 10 under `archive/benchmark/test/`, which `scripts/run-tests.sh` does not collect). Duplicate fast basenames are exactly `dimensions-skill.bats` and `dimensions.bats`, at `test/skills/cowen-critique/` and `test/skills/yglesias-critique/` (paraphrased — no quote available because the claim is about file layout; output of `rg --files -g 'dimensions*.bats'` and `basename | sort | uniq -d`).

**Evidence:** `scripts/run-tests.sh:362-364` (category tag extraction), test/skills/cowen-critique/, test/skills/yglesias-critique/

**Legibility-target:** for-orchestrator-synthesis

---

## Claim 5: "One line prints per test whose process ends inside a deleted dir. The line goes to stderr while the `ok N` lines go through bats' TAP stream ... the test numbers below are the `ok` line just before each warning, so treat them as approximate."

**Location:** `docs/working/research-2026-12-15-health-check-getcwd-warning.md:36`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers one-line-per-test and the stdout/fd-3 split in bats 1.8.2; does not establish how often the interleaving actually shifts a number under the health check's parallel runner.

The `ok` line goes to fd 3 and the `rm` runs afterwards in the same function:

```bash
# /usr/libexec/bats-core/bats-exec-test:175-176 (inside bats_exit_trap, :114-201 — read)
    printf 'ok %d %s%s\n' "$BATS_SUITE_TEST_NUMBER" "${BATS_TEST_NAME_PREFIX:-}${BATS_TEST_DESCRIPTION}${BATS_TEST_TIME}" \
      "$exit_metadata" >&3
```

The probe printed exactly one warning, after `ok 1` of the offending test (fc-p1/probe-guard.txt). In the 09be70c8 runs, the `ok` line before each warning in cc-isolated-functions was 118 where the doc lists 117 (Claim 7), which the "approximate" caveat covers.

**Evidence:** `/usr/libexec/bats-core/bats-exec-test:114-201`, fc-p1/probe-guard.txt, fc-p1/base-cc-isolated-functions.txt

**Legibility-target:** for-orchestrator-synthesis

---

## Claim 6: "`setup()` itself `cd`s into the temp dir (`cd "$TEST_TMPDIR"` at line 19 of the first two, `cd "$PROJECT"` at line 28 of the third, a dir under `$TEST_TMPDIR`), and `teardown()` runs `rm -rf "$TEST_TMPDIR"`."

**Location:** `docs/working/research-2026-12-15-health-check-getcwd-warning.md:38`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the three setup `cd` line numbers at 09be70c8 and that `$PROJECT` is under `$TEST_TMPDIR`; does not establish that no test in these files `cd`s elsewhere before ending (the 49/5/37 counts in Claim 3 show none does).

At 09be70c8: `test/generate-reports.bats:19` and `test/generate-reports-web-grant.bats:19` are `  cd "$TEST_TMPDIR" || return 1`; `test/auto-approve-allowed-commands.bats:18` is `  PROJECT="$TEST_TMPDIR/project"` and `:28` is `  cd "$PROJECT" || return 1`.

**Evidence:** `test/generate-reports.bats:19`, `test/generate-reports-web-grant.bats:19`, `test/auto-approve-allowed-commands.bats:18-28` (all at 09be70c8)

**Legibility-target:** for-orchestrator-synthesis

---

## Claim 7: "cc-isolated-functions.bats (10, near tests 4, 21, 40, 117, 121, 122, 141, 142, 144, 151): those tests `cd` into a dir under `$TEST_TMPDIR`."

**Location:** `docs/working/research-2026-12-15-health-check-getcwd-warning.md:39`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the test numbers of the tests that contain a top-level `cd` and the `ok` numbers preceding each warning at 09be70c8; does not establish that `$SCAN_WS` is under `$TEST_TMPDIR` beyond the observed warnings.

The test containing the `cd` is test 118, not 117: `test/cc-isolated-functions.bats:1743` (at 09be70c8) is `  cd "$SCAN_WS"   # the launcher's cwd is often the repo itself`, inside the 118th `@test`, and the 09be70c8 run shows the warning after `ok 118` (fc-p1/base-cc-isolated-functions.txt). The full 09be70c8 run puts the 10 warnings after `ok` 4, 21, 40, 118, 121, 122, 141, 142, 144, 151. The other nine match: top-level `cd` lines sit in tests 4 (`:111`), 21 (`:263`), 40 (`:563`), 121 (`:1774`), 122 (`:1789`), 141 (`:2042`), 142 (`:2065`), 144 (`:2093`), 151 (`:2194`). The doc flags the numbers as approximate, so this is a tightening, not an error that misleads.

**Evidence:** `test/cc-isolated-functions.bats:111,263,563,1743,1774,1789,2042,2065,2093,2194` (at 09be70c8), fc-p1/base-cc-isolated-functions.txt

**Legibility-target:** for-author

---

## Claim 8: "cc-push.bats (near tests 3 and 47) and cc-verify.bats (tests 6 and 15: `cd "$R"` at lines 157 and 265 before the fix, `$R` under `$T`)"

**Location:** `docs/working/research-2026-12-15-health-check-getcwd-warning.md:40`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the test numbers, the two cc-verify line numbers at 09be70c8 and `$R`'s location; does not establish anything about other `cd` sites in these files.

At 09be70c8, `test/cc-verify.bats:156-157` reads `@test "a relative REPO is resolved before cc-verify changes into its run dir" {` / `  cd "$R"` (the 6th `@test`), and `:265` is `  cd "$R"; run "$T/cfg/cc-verify.sh" --check "$T/check" "" feat/x <<< y` inside the 15th `@test` (`:253`). `:57` sets `  R="$T/repo"`. cc-push's top-level `cd` lines are `:131` (test 3) and `:790` (test 47), both `cd "$T/co"`. The 09be70c8 runs show warnings after `ok 3`, `ok 47` (cc-push) and `ok 6`, `ok 15` (cc-verify).

**Evidence:** `test/cc-verify.bats:57,156-157,253,265`, `test/cc-push.bats:131,790` (at 09be70c8), fc-p1/base-cc-push.txt, fc-p1/base-cc-verify.txt

**Legibility-target:** for-orchestrator-synthesis

---

## Claim 9: "guard-trusted-writes.bats (5, near tests 54, 56, 88, 90, 91) ... test 90 ("a relative path with a deleted cwd", line 1014 before the fix) removes its own cwd on purpose"

**Location:** `docs/working/research-2026-12-15-health-check-getcwd-warning.md:41`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the five test numbers and test 90's line; "line 1014" is the `mkdir … rmdir` line, while the `@test` header is at `:1010`.

At 09be70c8, `test/hooks/guard-trusted-writes.bats:1010` is `@test "worktree taint: a relative path with a deleted cwd fails closed, no crash (review M1)" {` (the 90th `@test`) and `:1014` is `  mkdir -p "$gone" && cd "$gone" && rmdir "$gone"`. Tests 54 (`:539`), 56 (`:568`), 88 (`:992-997`), 91 (`:1022`) hold top-level `cd` lines under `$HOME` or `$REPO`, both in `$TEST_TMPDIR` (`:33` `  export HOME="$TEST_TMPDIR/home"`). The 09be70c8 run shows warnings after `ok 54 56 88 90 91`.

**Evidence:** `test/hooks/guard-trusted-writes.bats:33,539,568,992-997,1010-1017,1022` (at 09be70c8), fc-p1/base-guard-trusted-writes.txt

**Legibility-target:** for-orchestrator-synthesis

---

## Claim 10: "`bats --tap` prints `ok 1`, then `sh: 0: getcwd() failed: No such file or directory`, then `ok 2`. With the rm-guard directory dropped from PATH it prints no such line."

**Location:** `docs/working/research-2026-12-15-health-check-getcwd-warning.md:54`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the four-line probe in this container with bats 1.8.2 and the current rm guard; does not establish behavior under other bats versions.

The doc's probe, copied verbatim to fc-p1/probe.bats, run as `timeout 60 bats --tap probe.bats` (cwd fc-p1, exit 0, 2026-12-15T19:34:07Z) printed `1..2` / `ok 1 cd into T` / `sh: 0: getcwd() failed: No such file or directory` / `ok 2 next`; with the guard dir filtered out of PATH it printed no warning (Claim 2).

**Evidence:** fc-p1/probe.bats, fc-p1/probe-guard.txt, fc-p1/probe-noguard.txt

**Legibility-target:** for-orchestrator-synthesis

---

## Claim 11: "After teardown, bats 1.8.2's `bats_exit_trap` (..., the `rm -f "$BATS_OUT"` line just before `exit "$status"`) runs `rm` from the test's process ... the first `rm` on PATH is `/home/node/.claude/rm-guard/<id>/rm`, a `#!/bin/sh` script ... dash calls getcwd when it starts and prints the warning to the inherited stderr, which bats does not capture at that point. A PATH shim named `sh` did not fire"

**Location:** `docs/working/research-2026-12-15-health-check-getcwd-warning.md:56`
**Type:** Behavioral / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the call path teardown → `bats_exit_trap` → `rm -f`, the guard's shebang, `/bin/sh` being dash, the uncaptured stderr and the shim result; "dash calls getcwd when it starts" is inferred from the `sh: 0:` message form, not traced in dash's source.

The test body and teardown run in the bats-exec-test shell itself, not a subshell, so a `cd` in either persists:

```bash
# /usr/libexec/bats-core/bats-exec-test:314-322 (inside bats_perform_test; enclosing function continues to :323 — read)
  trap "bats_teardown_trap as-exit-trap $BATS_killer_pid" EXIT
  BATS_TEST_START_TIME=$(get_mills_since_epoch)
  "$BATS_TEST_NAME" >>"$BATS_OUT" 2>&1 4>&1
  BATS_TEST_COMPLETED=1
  trap "bats_exit_trap $BATS_killer_pid" EXIT
  bats_teardown_trap "" "$BATS_killer_pid" # pass empty parameter to signify call outside trap
```

`bats_teardown_trap` (`:86-109`) runs `  teardown >>"$BATS_OUT" 2>&1 || bats_teardown_trap_status="$?"` (`:99`), redirecting only teardown, then `  bats_exit_trap "$killer_pid"` (`:108`); `bats_exit_trap` ends `  rm -f "$BATS_OUT"` / `  exit "$status"` (`:199-200`), with no redirection on that `rm`. `command -v rm` prints `/home/node/.claude/rm-guard/9940524362cd179ff6bbb6f55066f999/rm`, whose lines 1-2 are `#!/bin/sh` / `# Stand-in for rm, first on PATH for Claude's shell commands (src/utils/shell/rmGuard.ts).`; `readlink -f /bin/sh` prints `/usr/bin/dash`. A shim `fc-p1/shim/sh` that appends to `shim-fired.txt` was put first on PATH and the probe rerun (`PATH="$D/shim:$PATH" timeout 60 bats --tap probe.bats`, exit 0): the warning still printed and `shim-fired.txt` was never created.

**Evidence:** `/usr/libexec/bats-core/bats-exec-test:86-109,114-201,314-322`, `/home/node/.claude/rm-guard/9940524362cd179ff6bbb6f55066f999/rm:1-2`, fc-p1/probe-shim.txt

**Legibility-target:** for-orchestrator-synthesis

---

## Claim 12a: "Every assertion is kept: the only teardown with one (auto-approve-allowed-commands.bats, `[ "$ran" -eq 0 ]`) reads an absolute path, before and after the `cd`."

**Location:** `docs/working/research-2026-12-15-health-check-getcwd-warning.md:62`
**Type:** Invariant
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers all seven teardowns before and after the diff; does not establish anything about `setup()` or test bodies (unchanged).

Every assertion is kept, but the wording is imprecise. The path is read once, before the `cd`; only the variable is compared after it:

```bash
# test/auto-approve-allowed-commands.bats:31-40 (whole teardown)
teardown() {
  local ran=0
  [ -e "$TEST_TMPDIR/curl.ran" ] && ran=1
  # Leave the dir before removing it: ...
  cd /
  rm -rf "$TEST_TMPDIR"
  [ "$ran" -eq 0 ]
}
```

(comment lines 34-36 elided in the quote). `$TEST_TMPDIR` is the output of `mktemp -d` (`:10`), so it is absolute. "The only teardown with one" holds for explicit test assertions. The other six also keep their status contract. cc-verify's was `teardown() { chmod -R u+rwx "$T" 2>/dev/null; rm -rf "$T"; }` and is now the same two commands on separate lines with `cd /` between them (`test/cc-verify.bats:81-88`), so the status is still `rm -rf`'s. cc-isolated-functions keeps `  chmod -R u+rwx "$TEST_TMPDIR" 2>/dev/null || true` (`test/cc-isolated-functions.bats:70`). In all seven the last command is still the `rm -rf`, or the `[ "$ran" -eq 0 ]` in auto-approve. Precise version: "the check reads an absolute path before the `cd`; its result is compared after."

**Evidence:** `test/auto-approve-allowed-commands.bats:10,31-40`, `test/cc-verify.bats:81-88`, `test/cc-isolated-functions.bats:68-76`, `test/cc-push.bats:46-52`, `test/generate-reports-web-grant.bats:71-77`, `test/generate-reports.bats:44-50`, `test/hooks/guard-trusted-writes.bats:45-51`

**Legibility-target:** for-author

---

## Claim 12b: "Test 90's own deleted cwd is covered too, since teardown leaves it before bats' `rm` runs."

**Location:** `docs/working/research-2026-12-15-health-check-getcwd-warning.md:62`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers guard-trusted-writes.bats at 49977f32 (0 getcwd lines, 118 ok); does not establish what test 90 asserts.

`cd /` takes an absolute path, so it works from a deleted cwd. The 49977f32 run of guard-trusted-writes.bats prints 0 getcwd lines (5 at 09be70c8), with `ok 90` present (fc-p1/head-guard-trusted-writes.txt).

**Evidence:** `test/hooks/guard-trusted-writes.bats:45-51`, fc-p1/head-guard-trusted-writes.txt, fc-p1/base-guard-trusted-writes.txt

**Legibility-target:** for-orchestrator-synthesis

---

## Claim 13: "The seven changed files alone (`bats --tap`, one process each): getcwd 0 in each; ok/not ok 37/0, 213/0, 48/0, 15/0, 5/0, 49/0, 118/0; exit 0 each."

**Location:** `docs/working/research-2026-12-15-health-check-getcwd-warning.md:73`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the seven files at 49977f32 in this container, run in parallel one process each; does not establish the full health-check run (placeholder, not yet filled).

`timeout 600 ./run7.sh /workspace/.worktrees/wt-2026-12-15-health-check-getcwd-warning "$D/head"` (cwd fc-p1, exit 0, started 2026-12-15T19:34:40Z), in diff order: auto-approve-allowed-commands 37/0, cc-isolated-functions 213/0, cc-push 48/0, cc-verify 15/0, generate-reports-web-grant 5/0, generate-reports 49/0, guard-trusted-writes 118/0; getcwd 0 and `exit=0` in each file. The `@test` counts agree (`grep -c '^@test'`: 37, 213, 48, 15, 5, 49, 118).

**Evidence:** fc-p1/head-*.txt, fc-p1/run7.sh

**Legibility-target:** for-orchestrator-synthesis

---

## Claim 14a: "`scripts/hermeticity-lint --root .`: exit 0, "140 test file(s) checked, no unstubbed network spawns." No test added or changed a stub"

**Location:** `docs/working/research-2026-12-15-health-check-getcwd-warning.md:74`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the lint at 49977f32 and that the diff touches no stub; does not establish confinement (Claim 15).

`timeout 120 scripts/hermeticity-lint --root .` (cwd worktree, exit 0, 2026-12-15T19:38:29Z) first line: `hermeticity-lint: 140 test file(s) checked, no unstubbed network spawns.` The diff's test hunks touch only teardowns (shared review block, `git diff 09be70c8..49977f32`).

**Evidence:** fc-p1/lint.txt

**Legibility-target:** for-orchestrator-synthesis

---

## Claim 14b: "the changed lines are a `cd /` and comments."

**Location:** `docs/working/research-2026-12-15-health-check-getcwd-warning.md:74`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the seven test hunks; does not establish anything beyond the diff.

True for six files. In cc-verify.bats the one-line teardown `-teardown() { chmod -R u+rwx "$T" 2>/dev/null; rm -rf "$T"; }` was also rewritten as a multi-line function (`test/cc-verify.bats:81-88`). The same commands run in the same order, so behavior is unchanged apart from the added `cd /`. Precise version: "a `cd /` and comments (cc-verify's one-line teardown is also split across lines)."

**Evidence:** `test/cc-verify.bats:81-88`

**Legibility-target:** for-author

---

## Claim 15: "`scripts/confine-tests.sh --probe`: exit 3, first line "confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run.""

**Location:** `docs/working/research-2026-12-15-health-check-getcwd-warning.md:75`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the probe in this container at check time; does not establish availability elsewhere.

`timeout 60 scripts/confine-tests.sh --probe` (cwd worktree, exit 3, 2026-12-15T19:38:29Z) first line: `confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run.`

**Evidence:** fc-p1/confine.txt

**Legibility-target:** for-orchestrator-synthesis

---

## Claim 16: Teardown comment, seven copies: "Leave the dir before removing it: bats runs rm after teardown, and an rm that is a /bin/sh script (Claude Code's rm guard) prints 'sh: 0: getcwd() failed' from a deleted cwd (research-2026-12-15-health-check-getcwd-warning)." The same claim is repeated in the proposed guide line at `docs/working/research-2026-12-15-health-check-getcwd-warning.md:80`.

**Location:** `test/auto-approve-allowed-commands.bats:34-36` (identical at `test/cc-isolated-functions.bats:71-73`, `test/cc-push.bats:47-49`, `test/cc-verify.bats:83-85`, `test/generate-reports-web-grant.bats:72-74`, `test/generate-reports.bats:45-47`, `test/hooks/guard-trusted-writes.bats:46-48`)
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers "bats runs rm after teardown" (bats 1.8.2, same process), the guard printing the line from a deleted cwd, `cd /` removing it in each of the seven files, and the referenced doc existing; does not establish the rm run on bats' retry path (`rm -r "$BATS_TEST_TMPDIR"`, `:157`, only when retries are configured).

"bats runs rm after teardown": `bats_teardown_trap` calls `teardown` (`/usr/libexec/bats-core/bats-exec-test:99`) and then `bats_exit_trap` (`:108`), which runs `  rm -f "$BATS_OUT"` (`:199`) in the same process (Claim 11). "an rm that is a /bin/sh script ... prints ... from a deleted cwd": shown by the probe with and without the guard on PATH (Claims 2, 10). The fix works in every file: 09be70c8 total 110 → 49977f32 total 0, all seven files (Claims 3, 13); fc-p1/probe-fixed.bats (teardown `cd /; rm -rf "$T"`) prints no warning (fc-p1/probe-fixed-guard.txt, exit 0). The reference resolves: `docs/working/research-2026-12-15-health-check-getcwd-warning.md` exists at 49977f32.

**Evidence:** `/usr/libexec/bats-core/bats-exec-test:99,108,199`, fc-p1/probe-*.txt, fc-p1/base-*.txt, fc-p1/head-*.txt

**Legibility-target:** for-orchestrator-synthesis

---

## Claim 17: Commit message of 49977f32: "Seven suites end tests with the process inside a temp dir that teardown deletes. bats 1.8.2 then runs `rm -f "$BATS_OUT"` in its exit trap, and in a Claude Code shell rm is the rm guard, a /bin/sh script, so dash prints "sh: 0: getcwd() failed" once per such test: 110 lines a health check. Each teardown now runs `cd /` before its rm -rf; no assertion changes. Research doc records the per-file counts and the probe. ... Notes: fix placed in teardown rather than each cd site (covers test 90 of guard-trusted-writes, which deletes its own cwd on purpose)."

**Location:** commit 49977f32 (`git log -1 --format=%B 49977f32`)
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each sentence against the runs and code above; "110 lines a health check" is verified as the brief's cd05da1f figure plus the seven-suite sum, not by a health-check run here.

Seven suites: Claims 3, 13. The `rm -f "$BATS_OUT"` in the exit trap: `/usr/libexec/bats-core/bats-exec-test:199` (Claim 11). Guard and dash: Claim 11. Once per such test: Claim 5. 110: Claims 1, 3. `cd /` before each rm -rf and no assertion change: Claim 12a. Research doc contents: per-file table at `docs/working/research-2026-12-15-health-check-getcwd-warning.md:23-32`, probe at `:47-52`. Test 90: Claims 9, 12b.

**Evidence:** `/usr/libexec/bats-core/bats-exec-test:199`, `docs/working/research-2026-12-15-health-check-getcwd-warning.md:23-52`

**Legibility-target:** for-orchestrator-synthesis

---

## Claims Requiring Attention

### Incorrect
(none)

### Stale
(none)

### Mostly Accurate
- **Claim 1** (`docs/working/research-2026-12-15-health-check-getcwd-warning.md:5`): the cited brief gives 110 only at cd05da1f. The 09be70c8 figure rests on "no test file changed since" plus the seven-suite sum, so cite that instead.
- **Claim 7** (`docs/working/research-2026-12-15-health-check-getcwd-warning.md:39`): cc-isolated-functions test 117 should be 118 (the `cd "$SCAN_WS"` at `:1743` is in test 118, and the warning follows `ok 118`).
- **Claim 12a** (`docs/working/research-2026-12-15-health-check-getcwd-warning.md:62`): "reads an absolute path, before and after the `cd`" should say the path is read before the `cd` and the result compared after.
- **Claim 14b** (`docs/working/research-2026-12-15-health-check-getcwd-warning.md:74`): cc-verify's teardown was also reformatted from one line to several (no behavior change).

### Unverifiable
(none)

## Goal-Alignment Note
- Success criterion (restated verbatim): a code-fact-check report saved to docs/reviews/code-fact-check-report-p1-2026-12-15-health-check-getcwd-warning.md in that worktree, first line `Commit: 49977f32`, header including `**Replication:** k=1 (loop pass, decision 031)`, every claim tagged with Legibility-target, ending with a Goal-Alignment Note; and your report also returned in your final message.
- Answered: yes. All five named claim areas were checked. Every per-suite count was re-run at 09be70c8 and at 49977f32.
- Out of scope: the "every other fast suite \| 0" row and the colliding-basename reruns were not re-run (119 suites; the 110 sum match bears on it); the full health-check run (placeholder still to be filled).
- Escalate: `OTHER_WARNINGS_PLACEHOLDER` at `docs/working/research-2026-12-15-health-check-getcwd-warning.md:82` is a second unfilled placeholder besides the health-check line.
- Decisions I made: I exported 09be70c8 with `git archive` into scratch rather than adding a worktree, to leave the repo's git metadata untouched. I grouped the seven identical teardown comments into one claim (16).
