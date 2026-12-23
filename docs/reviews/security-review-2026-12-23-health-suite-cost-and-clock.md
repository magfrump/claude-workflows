# Security Review: fix/health-suite-cost-and-clock

Commit: dee2225a

**Scope:** `git diff main...HEAD` (two bats files, one research doc)
**Date:** 2026-12-23
**Based on:** the Stage 1 code fact-check results given in the brief

## Trust Boundary Map

```
B1: [change's own scripts/health-check.sh] → [bats tests, one stub shellcheck]  → [health gate verdict]
B2: [--ended LOCKTIME ENDTIME arguments]   → [build-loop.sh parsing and steal()] → [takeover of a locked worktree]
```

```
S1: shellcheck found on PATH   - per test run      - the stub is trusted only for the two check-1 tests;
                                                     not evidence about lint
S2: skills dir copy + fixture  - per test run      - trusted (written by the test under BATS_TEST_TMPDIR)
S3: ENDTIME / LOCKTIME         - request-time      - UNTRUSTED toward the takeover decision; checked by
                                                     build-loop.sh, which this diff does not change
S4: wall clock                 - runtime-mutable   - can step back about 2 s here; trusted only to that margin
```

The diff changes no shipped code. It changes the evidence two guards rest on: the lint gate (B1), where a stub now stands in for the tool in two tests, and the steal rule (B2), where the tested ENDTIME moves from now to 30 seconds ago. The threat model is S1 in `docs/constraints.md`: honest slips, not a hostile loop.

## Findings

#### 1. The `--ended` test no longer notices an "in the future" check that refuses a recent ENDTIME

**Severity:** Informational
**Location:** `test/scripts/build-loop-dispatch.bats:221` (also 240, 244)
**Boundary:** B2
**Move:** Check the error path; enumerate bypasses for a guardrail
**Confidence:** High
**Legibility-target:** the author of the branch, deciding whether to record the narrower coverage

**Evidence:**

```
    e="$(u '-30 seconds')"; f="$(u '+1 hour')"; o="$(u '-1 hour')"
```

against the unchanged check at `scripts/build-loop.sh:953`:

```
        [[ "$ENDED_AT" -le "$(date -u +%s)" ]] || usage "--ended's ENDTIME is in the future"
```

Two changed copies of that check failed the old test and pass the new one: `-le` changed to `-lt`, and now changed to now minus 20 seconds. Either would refuse a caller that passes an ENDTIME of this second, or of the last 20 seconds. No security property is lost: both errors refuse a legitimate takeover, and neither lets a live loop's lock be taken. The old test caught the `-lt` form only while the script started within the same second as the test's `date`, so that coverage was itself a race.

**Recommendation:** None needed before merge. If the exact-now case matters, test it with a stub `date` that returns a fixed now, not with the real clock.

## Untested bypass candidates

- A file that exists but cannot be read: the stub's `-f` passes it, and the real tool should fail on it. Not run. It affects only the two check-1 tests; the gate 6 tests use the real tool.

## Endorsement Claims

- **Claim:** The five changed copies of `build-loop.sh` that weaken or shift the takeover refusals and that the old `--ended` test caught, other than the two in finding 1, are also caught by the new test.
  **Location:** `test/scripts/build-loop-dispatch.bats:216-268`
  **Evidence:** executed
  **Verified:** old and new test run against each copy, both failing for all five: tip check `-ge` to `-gt`; tip compared with now in place of ENDTIME; tip check off; future check off; ENDTIME-before-LOCKTIME check off. Both pass on the unchanged script. An eighth copy, which accepts an ENDTIME up to 60 s ahead, passes both tests, so that gap predates this diff.
  **Not verified:** changed copies of the lock-reason and LOCKTIME comparisons in `steal()`; the diff leaves those cases' logic alone and only moves the ENDTIME they pass.
  **route: code-fact-check**

- **Claim:** The stub does not stay on `PATH` after `_run_linted_by_stub` returns, in the same test or the next one.
  **Location:** `test/scripts/health-check.bats:161-173`
  **Evidence:** executed
  **Verified:** the helper, copied verbatim into a probe file: the script it ran saw the stub; afterwards `PATH` and `command -v shellcheck` were as before, `HEALTH_CHECK_SKILLS_DIR` was unset, and the next test found `/usr/bin/shellcheck`.
  **Not verified:** bats run with `--jobs`; the stub path is under the per-test `BATS_TEST_TMPDIR`.
  **route: code-fact-check**

- **Claim:** The two check-1 tests fail when check 1 is removed from `main`, and fail when the script's shellcheck options change.
  **Location:** `test/scripts/health-check.bats:175-199`
  **Evidence:** executed
  **Verified:** in a clone, `check_skill_frontmatter` replaced with `:` failed both; `-S warning` changed to `-S error` failed both; the intact clone passed both.
  **Not verified:** a `check_shellcheck` that stops calling the tool at all; the helper's text check has nothing to see then, and only the gate 6 tests cover it.
  **route: code-fact-check**

- **Claim:** The stub exits 2 for nine calls that differ from the gate's call, and 0 for the gate's call.
  **Location:** `test/scripts/health-check.bats:164-169`
  **Evidence:** executed
  **Verified:** no arguments; file only; options only; missing file; two files; a directory; `-S error`; reordered options; an extra excluded code. All gave 2. A refused call also failed the helper through its message on stdout.
  **Not verified:** the unreadable-file case listed above.

- **Claim:** The gate 6 tests, and the cached run they and the "exits 0" test read, do not go through the stub.
  **Location:** `test/scripts/health-check.bats:27-37, 446-479`
  **Evidence:** read-static
  **Verified:** the helper's two call sites are lines 181 and 194; `_run_and_cache` runs `bash "$SCRIPT"` with no `PATH` change.
  **Not verified:** the real lint was not run over the whole repository in this review.
  **route: code-fact-check**

## Primitive sweep

Primitive: process execution

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `test/scripts/health-check.bats:171` `run bash "$SCRIPT"` | S1, S2 | quoted; `PATH` prefix scoped to the call | cleared: no leak seen when run |
| `test/scripts/health-check.bats:164` stub heredoc | S1 | quoted `<<'STUB'`, no interpolation | cleared: static body |
| `test/scripts/build-loop-dispatch.bats:240` and the other `dsp` calls | S3, S4 | quoted argv, or `read -ra` of fixed test strings | cleared: finding 1 is about coverage, not injection |

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| 1 | The `--ended` test no longer notices a future check that refuses a recent ENDTIME | Informational | B2 | `test/scripts/build-loop-dispatch.bats:221` | High |

## Overall Assessment

No finding blocks the merge within the code paths read. The stub does not weaken the lint gate: it is confined to two tests about another check, refuses any other call, and did not leak. The steal rule keeps its tested refusals; the one loss is in the direction of refusing too much. Endorsement claims marked for routing are pending the fact-checker's own run. The errors Stage 1 found are all in the research doc and change none of this.

## Goal-Alignment Note

- **Success criterion:** a security design review of the branch diff, saved at this path and structured per the security-reviewer skill.
- **Answered:** whether the stub weakens the gate (no weakening found), whether it leaks onto `PATH` (not in the runs made), and whether an `--ended` assertion is weaker (one is, in the fail-closed direction only: finding 1).
- **Out of scope:** the other clock-sensitive tests the research doc lists, performance, the research doc's accuracy, and the 60-second gap that predates this diff.
- **Escalate:** nothing.
