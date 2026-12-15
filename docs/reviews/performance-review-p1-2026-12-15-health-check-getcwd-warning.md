Commit: 49977f32

# Performance Review — test/health-check-getcwd-warning (loop pass 1)

**Scope:** `git diff 09be70c8..49977f32` (seven bats `teardown()`s plus the new research doc); 774f3759 read as context only (it fills the doc's two placeholders)
**Date:** 2026-12-15
**Based on:** `docs/reviews/code-fact-check-report-p1-2026-12-15-health-check-getcwd-warning.md` (Stage 1, k=1)

## Data Flow and Hot Paths

The diff adds one line of code per file, `cd /`, just before the `rm -rf` of the per-test temp dir in seven `teardown()`s, plus comments and a research doc. A `teardown()` runs once per test, so it runs 485 times per full pass of the seven suites (`@test` counts 37 + 213 + 48 + 15 + 5 + 49 + 118, the same as the fact-check's Claim 13). Those suites run inside `scripts/health-check.sh` (via `scripts/run-tests.sh`), about once per dev-cycle iteration or merge gate.

**Path temperature: cold.** This is test-harness teardown. It does not run in a request handler, a production loop or a user-facing command, and nothing latency-sensitive waits on one teardown.

The cost that matters is downstream: after teardown, bats' `bats_exit_trap` runs `rm -f "$BATS_OUT"` (`/usr/libexec/bats-core/bats-exec-test:199`). In a Claude Code shell that `rm` is the rm guard, a `#!/bin/sh` script (`/home/node/.claude/rm-guard/<id>/rm`). I read the guard in full to check whether moving the process's cwd from a deleted dir to `/` changes how much work it does. Its only cwd-dependent step under the settings in this session (`outcome=refused_local`, so `home` is set and `checked=0`) is one `cd -P .` at `:129`. The resulting `$here` is read only for operands that do not start with `/` (`:136-140`). The operands here are absolute: `rm -f "$BATS_OUT"`, where `BATS_OUT="$BATS_RUN_TMPDIR/suite.out"` (`bats-exec-suite:389`) and `BATS_RUN_TMPDIR=$(mktemp -d "${BATS_TMPDIR}/bats-run-XXXXXX")` (`bats:284`), and each teardown's `rm -rf` of a `mktemp -d` path. The guard's other cwd-dependent branches (`:38-43`, `:160`) run only when `checked=1`.

Data sizes: no collection, loop, cache, query or serialization is added. The temp trees that teardown removes are the same before and after the change.

## Findings

No findings.

## Endorsements (evidence-gated)

- The fix holds across the seven suites: getcwd lines go from 110 at 09be70c8 to 0 at 49977f32 in every file, and the ok/not-ok counts are unchanged. That is about 110 fewer stderr lines in each health-check log, and fewer spurious lines for anyone or any agent reading those logs. [fact-check: claims 3, 13 — Verified (executed)]
- The extra per-test cost is one shell builtin with no new process. bats runs test files under bash, where `cd` is a builtin, and the added line is literally `  cd /` at `test/auto-approve-allowed-commands.bats:37`, `test/cc-isolated-functions.bats:74`, `test/cc-push.bats:50`, `test/cc-verify.bats:86`, `test/generate-reports-web-grant.bats:75`, `test/generate-reports.bats:48` and `test/hooks/guard-trusted-writes.bats:49`. [read: test/cc-verify.bats:81-88]
- Claim for checking: in the rm guard, the cwd is used only at `:129` (`if cd -P . 2>/dev/null; then case "$PWD" in /*) here=$PWD;; esac; fi`), and `$here` is read only at `:139` for operands without a leading `/`. The operands of both the teardown `rm -rf` and bats' `rm -f "$BATS_OUT"` start with `/`, so moving the cwd to `/` leaves the guard's per-call work unchanged. [read: /home/node/.claude/rm-guard/9940524362cd179ff6bbb6f55066f999/rm:115-221]

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| — | No findings | — | — | — |

## Overall Assessment

The change has no measurable performance cost. It adds one builtin `cd /` to each of 485 teardowns on a cold test path and starts no new process. It allocates, loops, caches and serializes nothing. It does not change the rm guard's per-call work, because every `rm` operand involved is absolute. The only effect a reader would notice is about 110 fewer stderr lines per health-check log, which the fact-check confirmed by running the seven suites before and after. Nothing needs profiling, and there is no timing baseline for the health check in the brief, the research doc or 774f3759 to compare against. Any claim that the change is faster or slower would therefore be speculative, and none is made here.

## Goal-Alignment Note

The PR's goal is to stop the 110 `sh: 0: getcwd() failed` lines per health check by changing only the tests and no assertion. From a performance view, the change does that at the cheapest point available: one line in each suite's existing `teardown()`. The research doc's "Design notes" set out the alternatives: a `cd` in each test, a shared `test/lib/` helper, or a change to the rm guard or to bats. Each would cost more lines or more sourcing, or would sit outside `test/`. Nothing in the diff works against the goal, and the review found nothing to fix before the self-merge.
