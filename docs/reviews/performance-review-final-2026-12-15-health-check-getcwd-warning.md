Commit: e0a384c2

# Performance Review — test/health-check-getcwd-warning (final confirming pass)

**Scope:** full branch, `git diff 09be70c8..e0a384c2 -- test docs/working` (seven bats `setup()`/`teardown()` edits and the research doc); the branch's `docs/reviews/` files are context only
**Date:** 2026-12-15
**Based on:** `docs/reviews/code-fact-check-report-final-2026-12-15-health-check-getcwd-warning.md` (Stage 1, k=3: 0 Incorrect, 1 Stale and 1 Mostly accurate, both doc wordings fixed at e0a384c2)

## Data Flow and Hot Paths

The code change is two kinds of line, plus comments:

1. `cd /` just before the `rm -rf` of the temp dir in seven `teardown()`s (49977f32). At e0a384c2 it sits at `test/auto-approve-allowed-commands.bats:37`, `test/cc-isolated-functions.bats:77`, `test/cc-push.bats:50`, `test/cc-verify.bats:86`, `test/generate-reports-web-grant.bats:75`, `test/generate-reports.bats:48` and `test/hooks/guard-trusted-writes.bats:49`. `test/cc-verify.bats`'s one-line teardown is also split across lines, with the same commands in the same order.
2. `TEST_TMPDIR=` as the first line of `setup()` in `test/cc-isolated-functions.bats:24` (9756087e). This was added after the pass-1 performance review (`performance-review-p1-...`, at 49977f32), so this pass is the first to price it.

Call frequency: each `setup()` and `teardown()` runs once per test. The seven files hold 37 + 213 + 48 + 15 + 5 + 49 + 118 = 485 `@test`s (counted with `grep -c '^@test'` at e0a384c2), so a full pass of the seven runs 485 teardowns. bats 1.8.2 runs each test in its own process (`bats-exec-file`'s `bats_run_test_with_retries` calls `"$BATS_LIBEXEC/bats-exec-test" "$@" "$try_number"` once per test), so the new `cd /` cannot leak into the next test. These suites run inside `scripts/health-check.sh` (through `scripts/run-tests.sh`), about once per dev-cycle iteration or merge gate.

**Path temperature: cold.** This is test-harness setup and teardown. It is not a request handler, a production loop or a user-facing command, and nothing latency-sensitive waits on one teardown.

The cost that could move is downstream of teardown. bats' `bats_exit_trap` runs `rm -f "$BATS_OUT"` (`/usr/libexec/bats-core/bats-exec-test:199`). In a Claude Code shell, that `rm` and each teardown's `rm -rf` are the rm guard, a `#!/bin/sh` script. Its only read of the cwd is `if cd -P . 2>/dev/null; then case "$PWD" in /*) here=$PWD;; esac; fi` (`/home/node/.claude/rm-guard/9940524362cd179ff6bbb6f55066f999/rm:129`, inside `worst_rank()`). `$here` is used only for operands that do not start with `/` (`*) if [ -z "$here" ]; then note 6; continue; fi; p=$here/$a;;`). An empty operand is skipped before that (`'') continue;;`). I read `worst_rank()` from its start to the operand loop (`:115-165`); the excerpt ends inside the function. Every operand in this path is absolute (`$BATS_OUT`, and a `mktemp -d` path), or empty in the failed-setup case below. So moving the cwd to `/` does not change the guard's per-call work.

Data sizes: the diff adds no collection, loop, cache, query or serialization. The temp trees that teardown removes are the same before and after.

## Findings

No findings.

(The brief asks each finding to carry Severity, Location, verbatim Evidence, Confidence and Legibility-target. With no findings, those fields have nothing to attach to. The verbatim evidence for this verdict is in the section above and in the Endorsements below.)

## Endorsements (evidence-gated)

- The fix delivers its observable effect at no cost to the test results. Per-file getcwd lines go from 110 (49/37/10/5/5/2/2) to 0 in each of the seven suites, with ok/not-ok of 37/0, 213/0, 48/0, 15/0, 5/0, 49/0 and 118/0. The full health check shows exit 0, 2870 ok and 0 getcwd lines. That is about 110 fewer stderr lines in each health-check log run from a Claude Code shell. [fact-check: Verdict-stability rows "Seven suites alone: 0 getcwd; 37/213/48/15/5/49/118 ok" and "Health check: exit 0, 2870 ok, 0 not ok, 0 getcwd" — Verified ×3]
- The added per-test work is one bash builtin, with no new process. The added line is literally `  cd /` at each of the seven locations listed above, and bats runs test files under bash, where `cd` is a builtin. [read: test/cc-verify.bats:81-88]
- 9756087e's `TEST_TMPDIR=` is one shell assignment per test, and it bounds the failed-setup path. Before it, a `setup()` that failed before `TEST_TMPDIR=$(mktemp -d)` (`:34`) left an inherited `TEST_TMPDIR` in place. Teardown then ran `chmod -R u+rwx "$TEST_TMPDIR"` and `rm -rf "$TEST_TMPDIR"` over the caller's tree, at a cost that grows with that tree's size. Now teardown gets an empty operand: `chmod -R ""` fails at once (swallowed by `|| true`), and `rm -rf ""` removes nothing. [fact-check: Verdict-stability row "Setup comment `TEST_TMPDIR=` (`chmod -R ""` fails, swallowed; `rm -rf ""` no-op; canary kept)" — Verified ×3]
- Claim for checking: in the rm guard, the cwd is read only at `:129`, and `$here` only for operands with no leading `/`. Empty operands are skipped first. So `cd /` before the teardown's `rm -rf` and bats' `rm -f "$BATS_OUT"` leaves the guard's per-call work unchanged, including with the empty `TEST_TMPDIR` operand. [unverified — submitted as claim]

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| — | No findings | — | — | — |

## Overall Assessment

The branch has no measurable performance cost. It adds one builtin `cd /` to each of 485 teardowns, and one variable assignment to each of the 213 `setup()` runs in `test/cc-isolated-functions.bats`, all on a cold test path. It starts no new process, and it allocates, loops, caches and serializes nothing. It does not change the rm guard's per-call work, because every `rm` operand involved is absolute or empty. The one change in cost goes down: 9756087e turns a failed setup's teardown from a recursive `chmod`/`rm` over a caller's tree into two calls on an empty operand. The fact-check confirmed this by execution with a canary. No timing baseline for the health check exists in the brief, the research doc or the review files, so any claim that the branch is faster or slower would be speculative, and none is made. Nothing needs profiling.

## Goal-Alignment Note

The PR's goal is to stop the 110 `sh: 0: getcwd() failed` lines per health check by changing only the tests, with no assertion changed. Pass 1 added one hardening fix to `setup()`. From a performance view, the branch does this at the cheapest point available: one line in each suite's existing `teardown()`, and one assignment in one `setup()`. The alternatives in the research doc's design notes were a `cd` in each test, a shared `test/lib/` helper, or a change to the rm guard or bats. Each would cost more lines or more sourcing, or would fall outside `test/`. Nothing on the branch works against the goal, and this pass found nothing to fix before the self-merge.
