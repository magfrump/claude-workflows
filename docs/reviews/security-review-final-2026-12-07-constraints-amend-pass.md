# Security Review — branch docs/constraints-amend-pass (final confirming pass, full branch)

**Scope:** `git diff main...HEAD` at ce133901; under review `docs/working/research-2026-12-07-constraints-amend-pass.md` (read whole); `docs/reviews/*` in the diff read as the loop's own records
**Date:** 2026-12-07
**Based on:** merged code-fact-check (k=3, non-Verified items in the brief); `security-review-pass1-…` and `security-review-pass2-…`; threat model from `git show main:docs/constraints.md` (H1, S1)
Commit: ce13390185d740ca41a7c31f41a7c680c60e3fa2

Constraint lines are written "the S3 line", "the H1 line" below, so they do not clash with this skill's input-source labels (S1…S3).

## Trust Boundary Map

```
B1: [proposed S3 sentence, once owner-ratified]        → [every loop's design ranking]                   → [image-build / install.sh / host-tool changes that self-merge and reach the host at release (H1 interim exception)]
B2: [this doc's statements about safeguards/residuals] → [drafted owner question, "Findings", "Left out"] → [owner's ratification decision]
B3: [loop commits in build-loop worktrees]             → [hooks/live-verify-gate.sh (own worktree only) + scripts/live-verify-trailer-scan.sh (post-merge, detective)] → [main]
```

B3 is not changed by this diff; it is mapped because the doc's security-cost sentence (`:181`) describes it.

| Label | Source | Mutability | Trust classification |
|---|---|---|---|
| S1 | `main:docs/constraints.md` (H1, S1 lines) | owner-committed | trusted as the threat model |
| S2 | loop research docs, review reports, questions/watch entries the doc cites | runtime-mutable, agent-written | evidence only; untrusted as authority toward the owner's decision |
| S3 | `hooks/live-verify-gate.sh`, `scripts/live-verify-trailer-scan.sh` at HEAD | repo code | trusted as the description of enforcement, read to check `:181` |

The branch adds no code and does not change `docs/constraints.md` (`git diff --quiet main...HEAD -- docs/constraints.md` succeeds). What crosses a level is wording at B2: the owner ratifies a ranking change (B1) on the strength of the doc's description of its security cost. This pass checks that description against the code once more, after the pass-2 fix commit ce133901.

## Findings

#### 1. Security-cost sentence still overstates the trailer safeguard: the hook checks only the trailer's name, and does not see build-loop commits at all

**Severity:** Low
**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:181`
**Boundary:** B2 (about B1, B3)
**Move:** 2 (implicit assumption), 5 (invert: what does the gate not stop?)
**Confidence:** High
**Legibility-target:** for-author
**Evidence:** `:181` "Such a change carries a `Live-verified:` trailer (`Host-tool-tested:` for a host tool such as `cc-exit-scan.sh`), and the gate accepts "no" with a reason, so its live check can still be owed when it merges." `hooks/live-verify-gate.sh:208-210`: `has_trailer() { grep -Eq "(^|[[:space:]\"'])$1:" <<< "$msg"; }` (name only, value not judged). `hooks/live-verify-gate.sh:60-67`: "A commit in any other checkout, `git -C DIR commit` or `cd DIR && git commit` with DIR in another repository or another worktree … is not checked … Build loops and the dev cycle commit this way." `scripts/live-verify-trailer-scan.sh:2-6`: lists commits on the default branch "whose message lacks that file's trailer … the hook does not see a commit made from another directory"; `:35-36` "The line's place and its value are not judged". Fact-check scope note (all three readers): same two points.

Pass-2 Finding 1 is fixed in substance: the sentence now names `Host-tool-tested:` and says the live check can still be owed at merge, which is the residual that matters. Two smaller overstatements remain. "the gate accepts "no" with a reason" implies a reason is required; nothing checks the value, so `Live-verified: no` alone, or any text, passes. And "carries a trailer" reads as enforced at commit time, while the self-merging build-loop commits that option [1] would steer toward image-build changes are made in other worktrees, which the hook does not see; the only check on them is `live-verify-trailer-scan.sh`, a detective scan of main after merge. Neither is a breach (S1 accepts a stated residual; the scan exists), and the conclusion the owner needs, "the live check can still be owed when it merges", is correct. Rated Low, not Medium: it misdescribes an existing, already-documented mechanism (the hook's own KNOWN GAP comment) rather than naming a new path, the same call passes 1 and 2 made.

**Recommendation:** e.g. "Such a change should carry a `Live-verified:` trailer (`Host-tool-tested:` for a host tool such as `cc-exit-scan.sh`); the commit hook checks only that the trailer is present, not its value, and does not see build-loop commits (a scan of main lists missing ones after merge), so the live check can still be owed when it merges."

#### 2. "Left out" row says the owner kept the S1 and S2 clauses; only the S10 clause was put to the owner

**Severity:** Informational
**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:122` (cf. `:85`)
**Boundary:** B2
**Move:** 2
**Confidence:** High (on the fact-check's Incorrect verdict, r1; not re-read in the questions archive this pass)
**Legibility-target:** for-author
**Evidence:** `:122` "promote the prohibition-shaped clauses of the S1, S2 and S10 lines to hard lines | no outcome changed since the owner kept them (Q-282, Q-283, 2026-11-13)". `:85` of the same doc: "The owner kept the S10 and S8 clauses as they are on 2026-11-13 (Q-282 [1], Q-283 [1])". Fact-check (:122, r1): "Q-282 is about S8's no-growth clause and S1/S2 were never put to the owner. Only S10 (Q-283 [1]) is right."

Security bearing: the S1 line's "no restriction may stop all self-merges" clause is the threat-model clause that bounds how strict gates may get. The row presents it as owner-reaffirmed when the owner was never asked. It changes no proposal (nothing is promoted), and `:85` in the same doc states it correctly, so the owner is not misled into a decision; it is an internal inconsistency in owner-facing text.

**Recommendation:** "…no outcome changed; the owner kept the S10 clause (Q-283 [1], 2026-11-13), and the S1 and S2 clauses have not been asked about; re-asking without new evidence spends attention."

No other finding. Pass-2 Finding 2 is resolved: `:167` now says "states eight residuals that are left, among them …" (the fact-check notes the eighth bullet is "none found", so seven; a count wording, no security bearing). The other fact-check items (`:73`, `:77`, `:155`, `:140-155` tallies) have no security bearing.

## Untested bypass candidates

None. The diff adds or modifies no guardrail, matcher, sanitizer or filter (move 11 not engaged). The trailer hook is described, not changed; its name-only match and worktree scope were read in code and are the subject of Finding 1.

## Endorsement Claims

- **Claim:** The copy-ready block (`:20-43`) differs from `main:docs/constraints.md` only in the S3 line (plus a trailing newline); the H1 and S1 threat-model lines are byte-identical to main.
  **Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:20-43`
  **Evidence:** executed
  **Verified:** `diff <(git show main:docs/constraints.md) <(sed -n 20,43p …)` shows hunk 17 (S3) and a no-newline-at-EOF difference only.
  **Not verified:** that the owner commits the block verbatim (the ratifying commit is outside this branch).

- **Claim:** The branch does not change `docs/constraints.md` or any code; the diff is eight markdown files under `docs/`.
  **Location:** branch diff
  **Evidence:** executed
  **Verified:** `git diff --quiet main...HEAD -- docs/constraints.md` (exit 0); `git diff main...HEAD --name-only`.
  **Not verified:** the dev cycle's later filing of the drafted question into `docs/working/questions.md`.

- **Claim:** The drafted owner question names the H1 interim exception (self-merged `install.sh` reaches the host at the next release) as the cost option [1] discounts, and option [1]'s "If it's wrong" cell names the image-build case.
  **Location:** `:181`, `:187`
  **Evidence:** read-static
  **Verified:** read both lines against main's H1 text.
  **Not verified:** whether the filed entry keeps `:181` when the cycle copies it.

## Primitive sweep

Primitive sweep: no dangerous primitives in scope (documentation-only diff; no exec, fetch, deserialization, path construction or interpolation).

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| 1 | Security-cost sentence implies the hook requires a reason and sees the commit; it checks only the trailer name and misses build-loop worktree commits (post-merge scan only) | Low | B2 | `research-2026-12-07-constraints-amend-pass.md:181` | High |
| 2 | "Left out" row cites the S1 and S2 clauses as owner-kept; only S10 was asked (contradicts `:85`) | Informational | B2 | `:122` | High |

## Overall Assessment

A docs-only branch that leaves `docs/constraints.md` and all code untouched; the proposed block changes only the S3 line and keeps the H1 and S1 threat-model lines verbatim. All pass-1 and pass-2 security findings are resolved in substance. The one Low remaining is a wording overstatement in the owner-facing security-cost sentence (`:181`): the trailer hook matches the trailer's name only and does not see the build-loop commits option [1] would steer toward image-build changes, which are caught only after merge by `scripts/live-verify-trailer-scan.sh`. The sentence's conclusion (the live check can still be owed at merge) is right, so the owner would not ratify against a wrong residual; it is a one-sentence fix in place, not an architectural issue, and not a merge blocker under S1. No findings within the paths read reach Medium; read-static endorsement claims stay scoped as stated.

## Goal-Alignment Note

- Success criterion (restated verbatim): a markdown report saved to /workspace/.worktrees/wt-2026-12-07-constraints-amend-pass/docs/reviews/security-review-final-2026-12-07-constraints-amend-pass.md, structured per the security-reviewer skill.
- Answered: yes — full branch reviewed at ce133901; research doc read whole; `:181` re-checked against `hooks/live-verify-gate.sh` and `scripts/live-verify-trailer-scan.sh`; the copy-ready block diffed against main.
- Out of scope: the `docs/reviews/` loop records (context only); fact-check items without security bearing (`:73`, `:77`, `:155`, `:167` count, tallies); the C2 reuse build itself.
- Escalate: nothing.
- Decisions I made: rated Finding 1 Low, not Medium, because it misdescribes an existing, documented gap (the hook's KNOWN GAP comment and the trailer scan) and the stated conclusion is correct (alternative: Medium as an overstated mitigation in ratification text); took the fact-check's Incorrect verdict on `:122` without re-reading the archive entries Q-282/Q-283.
