Commit: 849705e3

# Security Review — fix/orchestrator-bats-sc2120

**Scope:** branch diff f67a6b00..849705e3 (`test/scripts/build-loop-orchestrator.bats` lines 1207-1211; new prose doc `docs/working/research-2026-12-09-orchestrator-bats-sc2120.md`)
**Date:** 2026-12-09
**Based on:** Stage 1 code-fact-check (k=1) supplied in the review brief: 12 Verified, 2 Mostly accurate, 1 Incorrect (all three non-verified claims are in the research doc, none security-relevant)

## Trust Boundary Map

The diff touches no production code. The only boundary it is near is the one the tests exercise: an answers-file path (owner-written, committed on main) read by the gate under test. The fixture helper `fa` builds the test-side input for that boundary.

```
B1: [answers-file path + contents on main (fixture-written)] → [dev-cycle.sh --check-answer / build-loop.sh --cycle-diff --file-answered path form check] → [gate verdict: land or refuse]
B2: [fa positional argument $1 (test-author, removed)]       → [fa: A="docs/human-author/answers-${1:-...}"]                                     → [fixture answers-file path]  (removed)
```

Input-source classification:

```
S1: fixture A value docs/human-author/answers-12-09-26.txt — code-constant — trusted (all sinks; test fixture literal)
S2: fa's former $1 (NAME)                                  — code-constant (test author) — trusted; no caller ever passed it (removed)
S3: test-local A override 'docs/human-author/answers-a) from b.txt' (line 1277) — code-constant — trusted fixture; it is the hostile-shaped input the gate must refuse
```

The diff removes B2, a parameter no caller used, and fixes S1 at the old default value. S3, the only odd-name fixture for the gate's path-form check, is set by its own test after `fa` returns and does not pass through the removed parameter.

## Findings

No findings.

Key question from the brief (does dropping the argument drop coverage of the gate's path handling?): no. At the base commit f67a6b00 the only `fa` calls are bare `fa` at lines 1223, 1240 and 1273, so `${1:-12-09-26.txt}` always took the default and the parameter never fed any test a non-default path. The odd-path case is built in the test itself:

Evidence (`test/scripts/build-loop-orchestrator.bats:1275-1278`, full test is 1272-1279):
```
    git reset -q --hard; git checkout -q main; printf 'Q-001: [1]\n' > 'docs/human-author/answers-a) from b.txt'; git rm -q "$A"; commit_all odd
    git checkout -q chore/dev-cycle-2026-10-12; git reset -q --hard main
    A='docs/human-author/answers-a) from b.txt'; close Q-001 "$(FL Q-001 1 1)"
    cd_is "refuse docs/working/questions.md: Q-001 is in --file-answered, but --check-answer reads \"skip Q-001: an answers file on or after its Opened: date cannot be read: $A is not an allowed path form\" on the default branch, not keep, drop or done from an answers file" --file-answered Q-001
```
Line 1275's `git rm -q "$A"` still names the default file `fa` created, which is unchanged. Line 1244's foreign-path case (`answers-x.txt`) and lines 1248-1250 (`answers-side.txt`) are literal strings too, independent of `fa`'s parameter. Legibility-target: reviewer of the merge.

## Untested bypass candidates

None. The diff adds or changes no guardrail (move #11 not engaged); the guardrail it is near (the answers-file path-form check) is unchanged and its tests run green (see Endorsement Claims).

## Endorsement Claims

- **Claim:** At base f67a6b00 and at 849705e3, every call of `fa` in the file is bare (`fa;` at lines 1223, 1240, 1273), so the removed `$1` never supplied a path to any test.
  **Location:** `test/scripts/build-loop-orchestrator.bats:1210-1211, 1223, 1240, 1273`
  **Evidence:** executed
  **Verified:** `grep -nE '(^|[;[:space:]])fa( |$|;)'` on the worktree file and on `git show f67a6b00:test/scripts/build-loop-orchestrator.bats`; both list only the three bare calls (plus the comment line at base).
  **Not verified:** other bats files defining or calling a same-named `fa` in a different scope (bats files do not load one another's helpers, so none would reach this one; not grepped repo-wide).
  Evidence quote (line 1211): `    mkdir -p docs/working docs/human-author; A=docs/human-author/answers-12-09-26.txt`
  Legibility-target: reviewer of the merge.

- **Claim:** The five `--file-answered` tests, which include the odd-path refusal and the foreign-path refusals, pass on 849705e3, and shellcheck at gate 6's flags exits 0 on the file.
  **Location:** `test/scripts/build-loop-orchestrator.bats:1222-1300`
  **Evidence:** executed
  **Verified:** `timeout 600 bats -f 'file-answered' test/scripts/build-loop-orchestrator.bats`: 5/5 ok, rc 0; `shellcheck -x -e SC1091 -s bash -S warning` on the file: rc 0. The brief's fact-check ran the whole file at 68/68.
  **Not verified:** the full `scripts/health-check.sh` run on this branch (only gate 6's shellcheck invocation and this file's tests were run here).
  **route: code-fact-check**
  Legibility-target: reviewer of the merge.

## Primitive sweep

Primitive sweep: no dangerous primitives in scope. The diff changes one fixture assignment and a comment. The fixture's file write (`> "$A"`, line 1215) now uses only S1, a code-constant, and runs inside the test's temp repo.

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| — | No findings | — | — | — | — |

## Overall Assessment

This is a test-only refactor with no security impact. Removing `fa`'s optional NAME argument deletes a parameter that no caller ever passed, so the fixture path is the same as before. Coverage of the gate's path handling is unchanged: the odd-name test (`answers-a) from b.txt`, lines 1272-1279) and the foreign-path cases (lines 1244, 1248-1250) set their paths themselves and pass. No enforcement file is touched, so neither H1 nor the live-verify trailer applies, and the change neither adds nor relaxes a restriction under S1. Safe to merge from a security standpoint. Both endorsement claims are `Evidence: executed`, and each names its unverified hop. The three research-doc inaccuracies in the fact-check are doc-only and not security-relevant.

## Goal-Alignment Note

**Success criterion (verbatim):** a markdown report saved to docs/reviews/security-review-2026-12-09-orchestrator-bats-sc2120.md in that worktree (first line "Commit: 849705e3"), structured per the security-reviewer skill, and its summary in your final message. Do NOT commit anything.

- **Answered:** whether dropping `fa`'s argument loses any test fixture for the gate's path handling. It does not: no caller passed it, and the odd and foreign path cases build their own paths (executed, 5/5 ok).
- **Out of scope:** the research doc's three non-verified claims (fact-check owns those); the correctness of the gate's path-form check itself (unchanged by this diff).
- **Escalate:** nothing.
