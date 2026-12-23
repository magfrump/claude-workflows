Commit: 078a0b9a

# Security Review — fix/clock-step-tests, main...HEAD at 078a0b9a

**Scope:** full branch diff (five files under `test/`, one research doc; `docs/reviews` left out), plus the guards those tests cover: `devcontainer-config/cc-first-open.sh`, `devcontainer-config/install.sh`, `fgit` in `scripts/build-loop.sh`
**Date:** 2026-12-23
**Based on:** the Stage 1 code fact-check (k=3, at 8f6ee5f5) summarised in `shared2.md`
**Commit:** 078a0b9a

**Answers to the two direct questions**
- **Can a clock step fail the new check?** Not in any run I made: 33 single steps back (1, 2 and 3 s, at 11 moments each) and 8 runs with the clock alternating by 1 s every 0.7 s all passed.
- **Can a stopped clock pass it?** No, if the clock is stopped before or at the point where the test's stand-in `fo_jq` is called. Yes, if it is stopped or reset inside the real `fo_jq`, `fo_cmd` or `fo_tree`. The first test replaces or never reaches those functions, and the second no longer notices. The old second test caught such faults. This is Finding 1; the fix is one number.

## Trust Boundary Map

```
B1: [checkout under first-open check] → [fo_scan / fo_due deadline, tested by cc-first-open.bats] → [project settings on or off in claude]
B2: [repo tree, wall clock]           → [install.sh swap, stamp and prune, tested by T8 and T38]   → [host ~/.claude]
B3: [loop branch, git config]         → [build-loop gate and release paste, tested through commit_all] → [main; host install]
```

```
S1: checkout files            — request-time  — UNTRUSTED (all sinks); unchanged by this diff
S2: wall clock (SECONDS,date) — runtime       — UNTRUSTED for ordering and deadlines; trusted for display
S3: fixture literals          — code-constant — trusted (all sinks)
S4: $S / BATS_TEST_TMPDIR, `command -v date` — test-run environment — trusted for test-local exec
S5: fixture git config filters — code-constant (written by the test) — trusted; run only in throwaway repos
```

No production boundary is added, moved or removed. The diff changes only how well the tests watch B1 to B3. The assumption that matters is that supplying the clock (S2) in a test does not hide a fault in the script's own use of it.

## Findings

#### 1. Both deadline tests now pass a clock that is stopped or reset inside the per-file readers

**Severity:** Low
**Location:** `test/cc-first-open.bats:54` (first use at :237)
**Boundary:** B1
**Move:** 11 (enumerate bypasses), 3 (error path)
**Confidence:** High (executed)
**Legibility-target:** for-author

Evidence, verbatim: `test/cc-first-open.bats:54` `hold_clock() { unset SECONDS; SECONDS=0; }`

The held clock starts at 0, so a script that sets `SECONDS` back to 0 changes almost nothing the test can see. The first test's new movement check cannot help here, because it replaces `fo_jq` with its own function.

I put each fault into a scratch copy of `cc-first-open.sh` and ran both deadline tests:

| Fault | Old tests | New tests | New tests, clock held from 100 |
|---|---|---|---|
| none | pass | pass | pass |
| `unset SECONDS; SECONDS=0` in the real `fo_jq` | **fail** (3 of 3 runs) | pass | **fail** |
| `SECONDS=0` in the real `fo_jq` | fail in 1 of 2 runs (depends on timing) | pass | **fail** |
| `SECONDS=0` in `fo_cmd` and `fo_tree` | **fail** (1 run) | pass | **fail** |
| `local SECONDS=0` in the real `fo_jq` | pass | pass | **fail** |
| limit fixed at 60 s | fail | fail | fail |

`SECONDS=0` is the usual bash way to time a block, so this is a plausible honest slip. The effect in production would be a deadline that restarts or never comes due, so a large checkout could hold the launch past FO_TIMEOUT. It would not turn project settings on by itself: `fo_launch` starts narrowed and widens only after a completed check.

I rated this Low, not Medium. The shipped script has no such fault (`SECONDS` appears only at `cc-first-open.sh:215` and `:274`), so no property is violated today. What is lost is detection.

**Recommendation:** Start the held clock well above zero: `hold_clock() { unset SECONDS; SECONDS=100; }`, with a few words saying that a reset to 0 then shows. I ran this: the intact script passes both tests and every fault above is caught, including one the old tests missed. Section 4 of the research doc says the first test covers a stopped clock "in all three ways tried". That is true, but it should mention this fourth placement.

## Untested bypass candidates

- **A forward clock step longer than FO_TIMEOUT (60 s) during the first `launch`.** By reading, `fo_due` would stop the loop before `fo_jq` runs, so the test would fail. That is a false alarm, not a missed fault, and it is outside the brief (steps back).
- **Repeated small steps that hold `SECONDS` at one value for all 40 polls (about 4 s).** By reading, this would fail the test. It is not the reported shape of this machine's fault.
- **Removal of one of the three in-loop deadline checks.** Neither version catches it. The gap predates this branch and the research doc already records it. I relied on the author's `mut3.out` and did not re-run it.

## Endorsement Claims

- **Claim:** The movement check at `test/cc-first-open.bats:219-224` fails when the clock is stopped at source time, in `fo_launch`, or for the whole process.
  **Location:** `test/cc-first-open.bats:219-224`
  **Evidence:** executed
  **Verified:** `unset SECONDS; SECONDS=0` at source, `local -i SECONDS=0` in `fo_launch`, and a preloaded constant system clock each fail the first test. For the last, the failing line was `launch; [ -e "$TEST_TMPDIR/moved" ]`. A clock value cached inside `fo_due`, and FO_END taken from EPOCHSECONDS, fail both tests.
  **Not verified:** stops placed after the stand-in `fo_jq` returns, beyond those in Finding 1.
  **route: code-fact-check**
  **Legibility-target:** for-orchestrator-synthesis

- **Claim:** A single step back of 1 to 3 s does not fail the first deadline test.
  **Location:** `test/cc-first-open.bats:215-230`
  **Evidence:** executed
  **Verified:** 33 runs with the step at 0.3 to 2.4 s after the run started, and 8 runs with alternating steps, all passed under the author's `stepf.so`. I confirmed separately that the preload moves `SECONDS` (0 to -2).
  **Not verified:** a real kernel clock step.
  **route: code-fact-check**
  **Legibility-target:** for-orchestrator-synthesis

- **Claim:** The `commit_all` change does not hide the loss of the merge gate's filter-driver pin.
  **Location:** `test/lib/build-loop-fixtures.bash:34`; guard at `scripts/build-loop.sh:1110`
  **Evidence:** executed
  **Verified:** `--renormalize` rewrites the index and runs clean filters, so it could have masked these tests. With the pin removed from `fgit`, all six filter tests I selected (check 3, merge 1, dispatch 1, free 1) fail under both the old and the new fixture. All six pass with the guard intact.
  **Not verified:** gate faults outside `fgit`'s pin.
  **route: code-fact-check**
  **Legibility-target:** for-orchestrator-synthesis

- **Claim:** T8 still detects a write outside the destination.
  **Location:** `test/install-host.bats:296-309`
  **Evidence:** executed
  **Verified:** three added faults fail T8, old and new: a plain write into `$HOME`, a `cp -p` copy into `$HOME/.config`, and a new file backdated to 2000 (I take this one to show through the directory's own time).
  **Not verified:** a backdated in-place edit of an existing file, or a write outside `$HOME`. The old test's method has the same limits.
  **route: code-fact-check**
  **Legibility-target:** for-orchestrator-synthesis

- **Claim:** T38 is stricter about the installer's stamp than before.
  **Location:** `test/install-host.bats:794-809`
  **Evidence:** executed
  **Verified:** a constant stamp, and a stamp of date digits in place of an epoch, pass the old T38 and fail the new one.
  **Not verified:** the prune-count faults, for which I relied on the author's table.
  **route: code-fact-check**
  **Legibility-target:** for-orchestrator-synthesis

- **Claim:** `commit_all` returned 0 in each repository shape I tried.
  **Location:** `test/lib/build-loop-fixtures.bash:34`
  **Evidence:** executed
  **Verified:** an empty repository, the last file removed, a call from a subdirectory, and a commit after `git rm`. A mode-only change and a symlink were also staged as expected.
  **Not verified:** an unmerged index.
  **Legibility-target:** for-orchestrator-synthesis

- **Claim:** The release-paste edits still differ from M, so the refusal they test is still exercised.
  **Location:** `test/scripts/build-loop-orchestrator.bats:724,769`
  **Evidence:** read-static
  **Verified:** both edits write `bb` over `a`, and the expected refusal text and the `[ ! -e "$I" ]` checks are unchanged in the diff.
  **Not verified:** I did not run this test. The author's `mut2.out` and `orch.out` cover it.
  **Legibility-target:** for-orchestrator-synthesis

## Primitive sweep

Primitive: process exec through generated or re-parsed shell text

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `test/install-host.bats:62-63` (generated `date` stub, exec) | S3, S4 | paths double-quoted; two argument forms accepted, others exit 2 | cleared: test-local values, stricter than the real tool |
| `test/install-host.bats:799` (`env 'PATH=...'` re-parsed by `script -c`) | S3, S4 | single-quoted literal, expanded once in the inner shell | cleared: no outside text; same path as the other `run_pty` calls |
| `test/scripts/build-loop-check.bats:252-255` (`bash -c`) | S3 | static body, path passed as `"$1"` | cleared: only a literal changed |
| `test/lib/build-loop-fixtures.bash:34` (clean filters run by `--renormalize`) | S5 | throwaway repo, `GIT_CONFIG_GLOBAL=/dev/null` | cleared: filters are the test's own |

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| 1 | Deadline tests pass a clock stopped or reset inside the per-file readers | Low | B1 | `test/cc-first-open.bats:54` | High |

## Overall Assessment

The change adds no attack surface, and no shipped guard is altered. The installer and merge-gate tests still catch the faults I put in, and T38 catches two the old version missed. The newest commit does what it says, both for clock steps and for clocks stopped before the first read. One real loss of detection remains in the config-check tests. It is fixable in place by starting the held clock at 100, and that is the most important thing to address. It does not point to a wider design problem. I do not consider it a security blocker for the merge, but it is a direct "used to catch, now passes" case, which the brief rules out ("without loosening what they check"), so I recommend fixing it before landing. Beyond that: no findings within the code paths read. The one read-static claim (release paste) names what was not run.

**Probe notes:** all probes ran in scratch copies under `/tmp/claude-1000/s/660792527168/scratchpad/2026-12-23-clock-step-tests/sec2`, and none were left running. I did not touch the worktree; its one modified and three untracked `docs/reviews` files were there before I started. One probe command was refused by the policy-file hook because it named a CLAUDE.md as a copy source; I used a different file and nothing was lost.

## Goal-Alignment Note

- **Success criterion:** "a report structured per the security-reviewer skill, returned as your final message."
- **Answered:** the full-diff security design review; whether changed tests now let through faults they used to catch (yes, one class, Finding 1); whether a clock step can fail the new check (no, in 41 runs); whether a stopped clock can pass it (only when stopped or reset inside the real per-file readers).
- **Out of scope:** T93's unexplained failure, the owed failure-pattern entry, the existing gap for single in-loop deadline checks, and hostile-author scenarios (S1).
- **Escalate:** nothing to halt on. For the author: decide on the one-number change to `hold_clock` before landing.
