# Research: the `sh: 0: getcwd() failed` lines in the health check

Goal: find the suites that make `scripts/health-check.sh` print `sh: 0: getcwd() failed: No such file or directory` (110 lines a run) and stop them, in the tests only.
Problem framing: a test leaves its process in a temp dir that teardown deletes, and bats then runs `rm`, which in a Claude Code shell is a `/bin/sh` script. Considered and discarded: "a background or trap call in a test outlives teardown" (the brief's lead); the probe below shows bats' own exit trap is the caller, with no background job involved.
Project state: the health check passes with 110 getcwd lines at cd05da1f (cite: docs/working/briefs/2026-12-15-health-check-getcwd-warning.md); 09be70c8 changes no file under test/ since then, and the seven suites below sum to 110 there.
Task status: done; review-fix loop clean (pass 1 and the final confirming pass, rubric docs/reviews/code-review-rubric-2026-12-15-health-check-getcwd-warning.md).

Brief: `docs/working/briefs/2026-12-15-health-check-getcwd-warning.md` (at 09be70c8). Branch `test/health-check-getcwd-warning`.

## Gotchas

- Failure-pattern grep: no matches found
  - Grep: `grep -inE 'getcwd|deleted-cwd|teardown|rm-guard|warning-every-run|noise' docs/failure-patterns.md`.
- Failure-pattern skip: no fix(...) commit on this branch; the change is `test(...)`, and the shape is recorded below as a line for the test guide rather than a library entry.
- The warning only shows in a Claude Code shell. Outside one, `rm` is `/bin/rm` (an ELF binary, which does not call getcwd at start) and the same suites print nothing. A host run of the health check is therefore no evidence either way.

## Which suites, which tests

Reproduction: `cd <worktree> && timeout 300 bats --tap test/cc-verify.bats 2>&1 | grep -c getcwd` (2 before the fix, 0 after).

All 126 fast suites were run one file at a time with `bats --tap` under `timeout 300`, each to its own output file (8 at once, each a separate process). The line count per file, at 09be70c8:

| File | getcwd lines |
|---|---|
| test/generate-reports.bats | 49 |
| test/auto-approve-allowed-commands.bats | 37 |
| test/cc-isolated-functions.bats | 10 |
| test/generate-reports-web-grant.bats | 5 |
| test/hooks/guard-trusted-writes.bats | 5 |
| test/cc-push.bats | 2 |
| test/cc-verify.bats | 2 |
| every other fast suite | 0 |

Total 110, the health check's count. The four suites whose basenames collide (`dimensions.bats`, `dimensions-skill.bats` under cowen-critique and yglesias-critique) were rerun under distinct output names: 0 each.

One line prints per test whose process ends inside a deleted dir. The line goes to stderr while the `ok N` lines go through bats' TAP stream, so the two interleave and a line sits next to its test's `ok N`, give or take one; the test numbers below are the `ok` line just before each warning, so treat them as approximate. The fix does not depend on them (see Fix).

- generate-reports.bats (all 49 tests), generate-reports-web-grant.bats (all 5) and auto-approve-allowed-commands.bats (all 37): `setup()` itself `cd`s into the temp dir (`cd "$TEST_TMPDIR"` at line 19 of the first two, `cd "$PROJECT"` at line 28 of the third, a dir under `$TEST_TMPDIR`), and `teardown()` runs `rm -rf "$TEST_TMPDIR"`.
- cc-isolated-functions.bats (10, near tests 4, 21, 40, 118, 121, 122, 141, 142, 144, 151): those tests `cd` into a dir under `$TEST_TMPDIR`.
- cc-push.bats (near tests 3 and 47) and cc-verify.bats (tests 6 and 15: `cd "$R"` at lines 157 and 265 before the fix, `$R` under `$T`): same shape.
- guard-trusted-writes.bats (5, near tests 54, 56, 88, 90, 91): `cd` under `$TEST_TMPDIR`; test 90 ("a relative path with a deleted cwd", line 1014 before the fix) removes its own cwd on purpose (`mkdir -p "$gone" && cd "$gone" && rmdir "$gone"`), which is what it tests.

## The call that prints it

A four-line bats file reproduces it (probe in the scratchpad, not committed):

```
setup() { T=$(mktemp -d); }
teardown() { rm -rf "$T"; }
@test "cd into T" { cd "$T"; true; }
@test "next" { true; }
```

`bats --tap` prints `ok 1`, then `sh: 0: getcwd() failed: No such file or directory`, then `ok 2`. With the rm-guard directory dropped from PATH it prints no such line.

The `sh` is not one the tests start. After teardown, bats 1.8.2's `bats_exit_trap` (`/usr/libexec/bats-core/bats-exec-test`, the `rm -f "$BATS_OUT"` line just before `exit "$status"`) runs `rm` from the test's process, whose cwd teardown has just deleted. In a Claude Code shell the first `rm` on PATH is `/home/node/.claude/rm-guard/<id>/rm`, a `#!/bin/sh` script ("Stand-in for rm, first on PATH for Claude's shell commands"). dash calls getcwd when it starts and prints the warning to the inherited stderr, which bats does not capture at that point. A PATH shim named `sh` did not fire, which fits: the kernel runs the shebang's absolute `/bin/sh`.

So the trigger is in the tests (they leave the process in a dir teardown deletes), the printer is the harness's rm guard, and the caller is bats. Nothing outside `test/` needs to change.

## Fix

In each of the seven `teardown()`s, `cd /` just before the `rm -rf` that deletes the temp dir, with a three-line comment saying why. Every assertion is kept: the only teardown with one (auto-approve-allowed-commands.bats, `[ "$ran" -eq 0 ]`) reads an absolute path before the `cd` and compares the result after it. Test 90's own deleted cwd is covered too, since teardown leaves it before bats' `rm` runs.

One more line, from the pass-1 security review (finding 1, pre-existing, not caused by the `cd /`): cc-isolated-functions.bats's `setup()` ran two fallible steps before its `mktemp -d`, and bats runs teardown after a failed setup, so teardown could `chmod -R` and `rm -rf` a `TEST_TMPDIR` the caller's shell exported. Its `setup()` now starts with `TEST_TMPDIR=` (9756087e); the suite alone still gives 213 ok, 0 not ok, 0 getcwd lines. The other six suites assign their temp dir on their first fallible line.

Design notes (no choice here has 3 or more viable options, so no divergent design run):

- Where to fix: in each teardown (chosen), or in each test that `cd`s (dozens of sites, and test 90 must keep its deleted cwd), or outside `test/` (the rm guard or bats; out of the brief's paths). The teardown is the one place each suite already has, and it covers future tests in the same file.
- Where to `cd`: `/` always exists, needs no variable and cannot fail; `$BATS_TEST_DIRNAME` would do as well but reads as if the location mattered.
- A shared helper in `test/lib/`: not used. Only some of the seven source a lib file, and a one-line `cd /` is smaller than the sourcing it would add.
- No new bats case: the observable is the health check's getcwd count, and a case that proves it would have to run the seven suites under an `sh`-script `rm`. The count before and after is below.

## Checks

- The seven changed files alone (`bats --tap`, one process each): getcwd 0 in each; ok/not ok 37/0, 213/0, 48/0, 15/0, 5/0, 49/0, 118/0; exit 0 each.
- `scripts/hermeticity-lint --root .`: exit 0, "140 test file(s) checked, no unstubbed network spawns." No test added or changed a stub; the changed lines are a `cd /` and comments in each teardown, cc-verify.bats's one-line teardown split across lines with the same commands in the same order, and cc-isolated-functions.bats's `TEST_TMPDIR=` at the start of `setup()` (9756087e). The lint result above is from before 9756087e; that line adds no network spawn.
- `scripts/confine-tests.sh --probe`: exit 3, first line "confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run." So the changed files were not run confined; the check rests on the unconfined runs above, `scripts/run-tests.sh` (inside the health check) and the lint.
- `scripts/health-check.sh`, second full run at e0a384c2 (after the setup hardening and doc fixes): exit 0, 2870 `ok`, 0 `not ok`, 0 `getcwd` lines, "All checks passed."
- `scripts/health-check.sh` (full run, output to a file): exit 0 at 49977f32 (the fix commit), 2870 `ok` and 0 `not ok` (the same 2870 as at cd05da1f), and **0** lines holding `getcwd` (110 at cd05da1f). No other stray line sits among the TAP output: every line of the log outside the TAP and section lines is a check's own status line. Its BATS lines and last lines:

  ```
    ✓ Fast BATS suites passed (excluding 2 report-dependent suite(s) not run)
    ✓ Slow BATS suites passed
    ⚠ 2 report-dependent BATS suite(s) NOT RUN — no generated reports for their skill (...)
  ── Running questions ──
    ✓ questions: structure valid, indexes current

  All checks passed.
  ```

## For the dev cycle

- Proposed line for `guides/test-hermeticity.md` (left unedited; outside this brief's paths): "A teardown that deletes a temp dir a test may have `cd`ed into runs `cd /` first: bats runs `rm` after teardown, and in a Claude Code shell `rm` is a `/bin/sh` script that prints `sh: 0: getcwd() failed` from a deleted cwd, once per test that ends in that dir, in every health-check log run from a Claude Code shell."
- The pattern to avoid, in one line: never let a bats test end with its cwd inside a dir teardown removes.
- Other warnings or flakes seen in these runs: none new. The log's other `⚠` lines are standing advisories that predate this branch and that this change does not touch: 2 report-dependent suites not run (code-review-format, draft-review-format), skills lacking fixtures, 7 stale spike or thoughts docs, and 3 personas last sampled 226 days ago. No test failed or flaked in the per-file runs or the health check.

## Files read

- `scripts/health-check.sh` (check_bats), `scripts/run-tests.sh` (header)
- `/usr/libexec/bats-core/bats-exec-test` (bats_exit_trap, bats_teardown_trap)
- `/home/node/.claude/rm-guard/<id>/rm` (header)
- The seven suites' `setup()`/`teardown()` and the `cd` lines named above
