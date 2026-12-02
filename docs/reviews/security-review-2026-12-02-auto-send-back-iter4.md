# Security Review — fix/auto-send-back-skips-cap-gate (iteration 4 of 4, final confirming pass)

**Scope:** full branch, `git diff main...HEAD` (main=747d6ddb, HEAD=81056794), docs/reviews/ records left out; context read in `workflows/pr-prep.md` Phase 2 and `skills/dev-cycle/SKILL.md` step 7 "Auto send-back"
**Date:** 2026-12-02
**Based on:** merged code-fact-check report (k=3), `docs/reviews/code-fact-check-report.md`; prior security passes `docs/reviews/security-review-2026-12-01-auto-send-back*.md`

Commit: 81056794

Threat model: `docs/constraints.md` on main, H1 and S1 as pasted in the brief. Gates defend against honest slips by a same-uid loop; findings that need a deliberately hostile author or loop are out of scope.

## Trust Boundary Map

```
B1: [loop-written rubric file (RUBRIC path, Commit:/Loop closed at lines)] → [block lines 4-7: hex check, stamp match, ancestor check] → [REVIEWED sha the exemption trusts]
B2: [loop's checkout state (HEAD, index, MERGE_HEAD, refs/heads/main)]     → [block lines 2-3, 8-10: status, merge-tree, diff]          → [exit 0 = "code unchanged since review"]
B3: [block exit 0 + loop's test result]                                    → [loop's own reading of review-fix-loop.md:47]               → [Cap-exempt commit, then pr-prep Phase 2 and the merge gate] (moved in 75662ca2)
```

| Label | Source | Mutability | Trust classification |
|---|---|---|---|
| S1 | rubric file named by `RUBRIC` | runtime-mutable (loop-written) | UNTRUSTED toward the exemption decision: the block validates shape and ties it to `Commit:`; trusted only as a slip-prone record |
| S2 | checkout git state (HEAD, index, MERGE_HEAD, `refs/heads/main`) | runtime-mutable (loop, and other sessions for `main`) | UNTRUSTED for the exemption; checked by the block at run time only |
| S3 | the loop's test-run outcome | request-time (per pass) | not read by the block at all; only the prose at line 47 could bind it |
| S4 | the block text itself in `workflows/review-fix-loop.md` | code-constant on the branch | trusted for its logic; pinned by the bats run case |

What crosses: a loop-written rubric line and the loop's checkout decide whether a past-cap pass needs an owner's cap decision. The block hardens B1 and B2 well (all prior shape and staging slips fail closed). The newest commit moved B3: the block now runs after the tests, but the exit-0 sentence no longer says what a failed test does, so the test result (S3) no longer reaches the decision.

## Findings

#### 1. A send-back pass whose tests fail still records `Cap-exempt` and proceeds to Phase 2, where the fix lands with no review and no cap decision

**Severity:** Medium
**Location:** `workflows/review-fix-loop.md:47`
**Boundary:** B3
**Move:** #3 (error path), #11 (bypass enumeration)
**Confidence:** Medium
**Legibility-target:** the loop agent reading line 47 during an auto send-back

**Evidence:** "The loop commits the merge or the fix and runs its tests, then runs the block; on exit 0 it records `Cap-exempt: <REVIEWED sha>` in the body of an empty commit (`git commit --allow-empty`, nothing staged) and proceeds to Phase 2 of pr-prep."

The block reads no test result (S3), and since 75662ca2 the sentence no longer routes a failed test anywhere (the removed text was "a code fix after a failed test means the cap decision"; fact-check claim 2). The honest-slip path: a clean textual merge of main breaks the branch semantically (the research doc's own first residual risk), the tests fail, the loop changes nothing, the block exits 0, the loop writes `Cap-exempt` and goes to Phase 2. There `workflows/pr-prep.md:347` says a failure "Caused by this branch" is "Fix before merging", so the loop writes a code fix that no critic reads, after the exemption, with no re-run of the block and no owner cap decision. Before this branch, the same send-back met the cap decision first. Phase 2 fixes in an ordinary clean loop are also unreviewed (pre-existing), which is why confidence is Medium, not High: the new part is that a past-cap branch now reaches that path without the owner. The health check and the self-merge floor still run on the final tip, so the fix is tested, but not reviewed.

**Recommendation:** Make test success part of the condition in the same sentence: "runs its tests; if they pass, it runs the block", and route a failure to the cap decision (one clause, no new mechanism). That restores the pre-75662ca2 meaning while keeping the new ordering.

#### 2. Out of scope: a rubric of an already-merged branch, read from a checkout on main, passes the block

**Severity:** Informational
**Location:** `workflows/review-fix-loop.md:35-44`
**Boundary:** B1, B2
**Move:** #11
**Confidence:** High (executed)
**Legibility-target:** none needed; recorded so it is not re-derived

**Evidence:** "git merge-base --is-ancestor \"$REVIEWED\" HEAD || exit 1"

Probe (scratch repo, git as installed): with `RUBRIC` set to an old, merged branch's rubric and the block run from a checkout on `main`, it exits 0. It needs two independent slips (wrong rubric and wrong checkout), and the resulting `Cap-exempt` commit would land on `main`'s checkout, where it is plainly wrong; with only one of the two slips it exits 1 (see bypass table). Two-slip exposure of the same kind as A7's remainder, already accepted. No action.

## Bypass candidates for the block (move #11)

| # | Candidate | Dispatch | Outcome |
|---|---|---|---|
| 1 | Tests fail, no code change, block run anyway | traced (read-static) | exit 0; Finding 1 |
| 2 | `RUBRIC` names another, already-merged branch's rubric, run in the branch's own checkout | executed (scratch probe) | exit 1 (merge-tree from the merge base equals main's side; the branch's whole code diff remains) |
| 3 | Correct rubric, block run from a checkout on `main` (shared-checkout slip) | traced | exit 1: REVIEWED is not an ancestor of main's HEAD before merge |
| 4 | Wrong rubric and wrong checkout together | executed | exit 0; Finding 2 (Informational) |
| 5 | `Loop closed at` and `Commit:` both unresolvable hex (typo) | traced | `rev-parse` gives "" for both, the equality passes, then `merge-base --is-ancestor` on a bad object exits 128 and the block exits 1 |
| 6 | `refs/heads/main` moved by another session mid-block | traced | merge base is computed once inside the merge-tree line; no reread, no TOCTOU between lines 8 and 10 |
| 7 | Test run modifies a tracked code file (formatter, generated file) | traced | `git status` guard sees it, exit 1 (strict, fails closed) |
| 8 | Staged change in the gap between exit 0 and the empty commit | not re-tested | settled residual (A10 remainder, fact-check claim 1); not re-filed |

## Untested bypass candidates

- Candidate 8 above: anything staged between the block's exit 0 and `git commit --allow-empty`. Not tested because it is a settled, recorded residual (research doc "Residual risk", last bullet) and nothing on this pass changed it.

## Endorsement Claims

- **Claim:** The block, as extracted by the bats file from `workflows/review-fix-loop.md` at 81056794, exits non-zero on each of the run case's ten refusal fixtures and zero on its two exempt fixtures.
  **Location:** `test/skills/review-fix-discipline.bats` ("the send-back block exits 0 only for an unchanged code diff")
  **Evidence:** executed
  **Verified:** `bats test/skills/review-fix-discipline.bats` at 81056794: 7/7 ok.
  **Not verified:** a failed-test fixture; the block does not read tests, so no fixture could cover Finding 1.
  **route: code-fact-check**
- **Claim:** A wrong rubric on its own (another merged branch's) fails the block in the branch's checkout.
  **Location:** `workflows/review-fix-loop.md:41-44`
  **Evidence:** executed
  **Verified:** scratch probe, candidate 2 above, exit 1.
  **Not verified:** a rubric from a superseded loop on the same branch whose `Loop closed at` names a tip later fixes left unchanged outside `docs/` (traced only).

Primitive sweep: no dangerous primitives in scope. The block runs `git` and `grep`/`cut` with values quoted as single argv elements (`"$REVIEWED^{commit}"`, `"$STAMP^{commit}"`); `REVIEWED` is hex-checked before use, and `STAMP` reaches only `rev-parse --verify`, whose failure gives an empty string that the ancestor check then refuses.

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| 1 | Failed tests at a send-back still lead to `Cap-exempt` and an unreviewed Phase 2 fix | Medium | B3 | `workflows/review-fix-loop.md:47` | Medium |
| 2 | Wrong rubric plus wrong checkout passes (two slips; out of scope as an action item) | Informational | B1, B2 | `workflows/review-fix-loop.md:35-44` | High |

## Overall Assessment

The block itself holds up in this pass: every single-slip bypass I tried or traced fails closed, and the run case passes. The one live issue comes from the prose in 75662ca2. In moving the tests before the block, it dropped the rule that sent a failed test to the cap decision. So a semantically broken merge can now pass the exemption and get an unreviewed fix in pr-prep Phase 2. The fix is one clause in the same sentence ("if the tests pass"). It needs no architectural change and no gate change. The rest of the exposure is the residual risk the research doc already records (the loop runs and records its own exemption, nothing recomputes it, and the gap before the empty commit). No findings within the code paths read beyond Finding 1. The endorsement claims rest on execution, but they cover only the fixtures listed.

## Goal-Alignment Note

The goal is to land the branch after a final confirming pass. Finding 1 is the only thing that bears on that. It is a one-clause prose fix inside the branch's own scope, and it restores a rule the branch had until its last fix commit. If the loop cannot take another fix past iteration 4, the alternative is to ship it as a documented known issue next to A10 and A11. Moving the check into `scripts/build-loop.sh` stays out of the brief's scope, and this review does not ask for it.
