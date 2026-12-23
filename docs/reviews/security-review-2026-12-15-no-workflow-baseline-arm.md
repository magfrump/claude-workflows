# Security Review — feat/no-workflow-baseline-arm, final confirming pass (3147a00a..19b702d5)

Commit: 9bcb7e1f

**Scope:** partial: `git diff 3147a00a..19b702d5` (4 files, +12/-12), read as those lines stand at HEAD 9bcb7e1f. The rest of the branch is context only; the earlier pass covered it at 3147a00a.
**Date:** 2026-12-23
**Based on:** merged stage-1 code-fact-check summary (k=3; 10 Verified, 4 Mostly accurate, 2 Unverifiable) and constraints H1, S1, S10, S11 from `main:docs/constraints.md`, as pasted in the review brief.

## Trust Boundary Map

```
B1: [caller's shell env: REPORT_ARM, CLAUDE_MODEL, CLAUDE_FLAGS (S1)] → [unset in each suite's setup() (changed: REPORT_ARM added in two suites)] → [generator under test]
B2: [generator argv (S2)]                                            → [PATH-shim claude stub (comment changed, code unchanged)]                  → [recorded calls in a mktemp dir; no live claude]
```

| Label | Source | Mutability | Trust classification |
|---|---|---|---|
| S1 | caller's exported env | per invocation | untrusted toward the argv and file names under test (a leftover export is an honest slip); cleared by `unset` |
| S2 | argv built by the generator copy in the temp dir | derived from repo code and per-test values | untrusted toward a live CLI; the stub is first on PATH |

The diff changes no production code: the changed lines are two `unset` lines, test comments and research-doc prose. The `unset` lines tighten B1. No boundary is added, moved or removed, and `test/skills/generate-reports.bash` and `test/skills/runner-contract.bash` are unchanged from 19b702d5 to HEAD.

## Findings

No findings.

## Untested bypass candidates

None left untested. The commit changes the environment guard (B1) and only the description of the stub (B2). Candidates tried:

- **B1, `REPORT_ARM=no-workflow` exported:** 62/62 tests pass across the three suites. Executed.
- **B1, invalid `REPORT_ARM=bogus` exported:** 62/62 pass. Executed.
- **B1, another caller variable reaching the generator:** `REPORT_ARM`, `CLAUDE_MODEL` and `CLAUDE_FLAGS` are the only environment variables it and `runner-contract.bash` read with a `:-` default, and all three are unset. Read-static (grep for that form).
- **B2, stub probed directly:** `--bare`, a positional prompt, an unknown flag, `--tools` with no value, an empty `--model`, `--allowedTools Bash` and `--tools=Bash` each exit 2. Executed.
- **B2, accepted by the stub:** a call without `-p`, a repeated `--model`, and `--model --bare` (the flag taken as the model's value) exit 0. Executed. This is not a finding: the comment does not claim to refuse them, the generator always starts its argv with `-p` and adds `--model` once, and no live CLI is reached either way.

## Endorsement Claims

- **Claim:** With `REPORT_ARM` exported as `no-workflow` or as an invalid value, the three generator suites pass at 9bcb7e1f.
  **Location:** `test/generate-reports.bats:18`, `test/generate-reports-web-grant.bats:18`
  **Evidence:** executed
  **Verified:** `REPORT_ARM=<value> bats` on the three suites, 62 ok and 0 not ok for each value. This includes the `cd /` teardown lines merged from main.
  **Not verified:** the pre-fix count of 29 failures out of 54 (the fact-check covers it).
  **route: code-fact-check**

- **Claim:** The arm suite's stub exits 2 on an unknown flag, `--bare`, a positional argument, and a missing `--tools` value.
  **Location:** `test/generate-reports-arm.bats:26-30`
  **Evidence:** executed
  **Verified:** the stub body extracted from the suite and run with each argv.
  **Not verified:** the comment's statement about CLI 2.1.347, which is not the installed version (fact-check Claims 10 and 11).
  **route: code-fact-check**

- **Claim:** The repo's hermeticity lint passes at HEAD.
  **Location:** `test/generate-reports*.bats`
  **Evidence:** executed
  **Verified:** `scripts/hermeticity-lint --root .` exits 0 (145 test files checked).
  **Not verified:** `scripts/confine-tests.sh`, the ground truth, which the research doc says cannot run here. I did not re-run its probe.

- **Claim:** The commit's diff and message match none of the credential patterns scanned (`sk-ant-`, `Bearer`, `oauth`, `ghp_`, private-key headers).
  **Location:** commit 19b702d5
  **Evidence:** executed
  **Verified:** `rg` over `git show 19b702d5`.
  **Not verified:** secret formats outside those patterns.

## Primitive sweep

Primitive sweep: no dangerous primitives in scope. The changed lines hold no exec, fetch, deserialization, SQL or path construction.

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| — | No findings | — | — | — | — |

## Overall Assessment

No findings within the code paths read. The change is test isolation, comments and documentation. Its one behavioural effect is that a leftover `REPORT_ARM` export no longer reaches two suites, which I confirmed by running them with it set. The corrected statement that a failed run still writes its report and is caught by the `.failed` marker agrees with the generator code at HEAD (`test/skills/generate-reports.bash:243`, `:332-348`). The fact-check's remaining wording items are accuracy points with no security consequence. Every endorsement claim is executed and names its unverified hop.

## Goal-Alignment Note
- Success criterion (restated verbatim): A markdown report saved to the output path below, structured per the security-reviewer skill.
- Answered: yes, report saved with no findings
- Out of scope: branch content outside 3147a00a..19b702d5; hostile-author scenarios (constraint S1); the fact-check's doc-wording items
- Escalate: nothing
