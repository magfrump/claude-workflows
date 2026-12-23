# Security Review: fix/health-suite-cost-and-clock (final confirming pass)

Commit: 26824820

**Scope:** `git diff main...HEAD` (two bats files, one research doc; `docs/reviews/` excluded)
**Date:** 2026-12-23
**Based on:** the Stage 1 code fact-check results given in the brief (three replicates)

## Trust Boundary Map

```
B1: [change's own scripts/health-check.sh] → [bats tests, one stub shellcheck]  → [health gate verdict]
B2: [--ended LOCKTIME ENDTIME arguments]   → [build-loop.sh parsing and steal()] → [takeover of a locked worktree]
```

```
S1: shellcheck found on PATH   - per test run      - the stub is trusted for the two check-1 tests;
                                                     it is not evidence about lint
S2: skills dir copy + fixture  - per test run      - trusted (written by the test under BATS_TEST_TMPDIR)
S3: ENDTIME / LOCKTIME         - request-time      - UNTRUSTED toward the takeover decision; checked by
                                                     build-loop.sh, which this diff does not change
S4: wall clock                 - runtime-mutable   - can step back about 2 s here; the test now allows 30 s
```

The diff changes no shipped code. It changes the evidence two guards rest on: the lint gate (B1), where a stub replaces the tool in two tests, and the steal rule (B2), where the tested ENDTIME moves from now to 30 seconds ago. The threat model is S1 in `docs/constraints.md`: honest slips, not a hostile loop.

## Findings

#### 1. The stub accepts a file that exists but cannot be read, which the real shellcheck refuses

**Severity:** Informational
**Location:** `test/scripts/health-check.bats:166`
**Boundary:** B1
**Move:** Enumerate bypasses for every guardrail
**Confidence:** High
**Legibility-target:** the branch author, deciding whether a one-letter change is worth another commit

**Evidence:**

```
[ $# -eq 8 ] && [ "$1 $2 $3 $4 $5 $6 $7" = "-x -e SC1091 -s bash -S warning" ] && [ -f "$8" ] && exit 0
```

Run on a file of mode 000 with the gate's options, the stub exits 0 and the real tool exits 2 ("Permission denied"). This is a small departure from the repo's rule that a stub is at least as strict as the tool it replaces. It hides nothing in practice: the two tests that use the stub are about check 1, and the `setup_file` run lints the same tree with the real tool, so such a file would turn "health-check exits 0 on this repo" and the gate 6 test red.

**Recommendation:** None needed before merge. If the line is edited for another reason, add `[ -r "$8" ]`.

## Correction to a fact-check residue

The brief carries this residue: the stub compares its seven options as one joined string, so the same words split differently would pass. They would not. The expected string holds exactly six spaces, and joining seven arguments already uses six, so no argument can hold a space of its own and the split is unique. Checked by running the stub on all 1716 ways to cut the string at its spaces into at most seven arguments, padded with empty ones to seven: it accepted the correct split alone. No finding arises from it.

## Endorsement Claims

- **Claim:** Seven changed copies of `build-loop.sh`, each weakening or shifting one takeover refusal, all fail the new `--ended` test, and the unchanged script passes it.
  **Location:** `test/scripts/build-loop-dispatch.bats:216-268`
  **Evidence:** executed
  **Verified:** in a clone at 26824820: tip check `-ge` to `-gt`; tip compared with now in place of ENDTIME; tip check 20 s too lax; tip check off; LOCKTIME comparison off; future check off; ENDTIME-before-LOCKTIME check off. Each failed at the assertion for the refusal it broke.
  **Not verified:** a changed lock-reason match (`LOCK_RE`) and a changed `STEAL_AGE`; the diff leaves those cases as they were, apart from the ENDTIME they pass.
  **route: code-fact-check**

- **Claim:** The stub does not stay on `PATH` after `_run_linted_by_stub` returns, in the same test or the next.
  **Location:** `test/scripts/health-check.bats:161-173`
  **Evidence:** executed
  **Verified:** with the helper taken from the reviewed file, the script it ran resolved `shellcheck` to the stub; afterwards `PATH` and `command -v shellcheck` were as before, `HEALTH_CHECK_SKILLS_DIR` was unset, and the next test did not see the stub.
  **Not verified:** bats run with `--jobs`; the stub sits under the per-test `BATS_TEST_TMPDIR`.

- **Claim:** The helper fails the test when the script calls `shellcheck` with a changed option, a missing file, two files, or no options.
  **Location:** `test/scripts/health-check.bats:161-173`
  **Evidence:** executed
  **Verified:** those four calls each failed the helper; the gate's own call passed it.
  **Not verified:** a script that discards the tool's stdout, or stops calling it. The helper then has no line to see, and the gate 6 tests and the `setup_file` run, which use the real tool, are what cover it.

- **Claim:** The helper has two call sites, both in check-1 tests; the `setup_file` run and the gate 6 tests do not use it.
  **Location:** `test/scripts/health-check.bats:181, 194`
  **Evidence:** read-static
  **Verified:** search of the file for the helper's name; `_run_and_cache` runs `bash "$SCRIPT"` with no `PATH` change. Both check-1 tests pass at this commit.
  **Not verified:** the full lint was not run in this review.

## Primitive sweep

Primitive: process execution

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `test/scripts/health-check.bats:171` `run bash "$SCRIPT"` | S1, S2 | quoted; `PATH` prefix scoped to the call | cleared: no leak seen when run |
| `test/scripts/health-check.bats:164` stub heredoc | S1 | quoted `<<'STUB'`, no interpolation | cleared: static body (finding 1 is about its file test) |
| `test/scripts/build-loop-dispatch.bats:221-246`, the `dsp` calls that receive the changed ENDTIME | S3, S4 | quoted argv, or `read -ra` of fixed test strings | cleared: no outside text |

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| 1 | The stub accepts an existing file that cannot be read | Informational | B1 | `test/scripts/health-check.bats:166` | High |

## Overall Assessment

Nothing here blocks the merge, within the code paths read and run. The stub is confined to two tests about another check, refused every wrong call tried except an unreadable file, and did not leak. No regression tried against the steal rule got past the new test. The narrower coverage of an ENDTIME of exactly now is already settled in this loop's rubric and is not raised again; it can only hide a script that refuses too much. The one claim marked for routing extends the fact-check to seven changed copies and awaits its verdict.

## Goal-Alignment Note

- **Success criterion:** a security design review of the full branch diff at 26824820, saved at this path and structured per the security-reviewer skill.
- **Answered:** whether the stub or helper lets a broken health check pass (no such case found; one harmless laxity, finding 1); whether it leaks onto `PATH` for another test (no, when run); whether a real regression of the steal rule now passes (none of the seven tried).
- **Out of scope:** the other clock-sensitive tests the research doc lists, performance, the research doc's accuracy, and gaps that predate this diff.
- **Escalate:** nothing.
