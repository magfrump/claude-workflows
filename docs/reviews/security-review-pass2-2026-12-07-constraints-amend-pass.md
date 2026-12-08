# Security Review — branch docs/constraints-amend-pass (loop pass 2, fix commit)

**Scope:** `git diff 4b3512c0..a630b8fd -- docs/working/research-2026-12-07-constraints-amend-pass.md` (the fixes for pass 1); rest of the file read as context
**Date:** 2026-12-07
**Based on:** `docs/reviews/code-fact-check-report-pass2-2026-12-07-constraints-amend-pass.md` (k=1); `docs/reviews/security-review-pass1-2026-12-07-constraints-amend-pass.md`; threat model from `git show main:docs/constraints.md` (H1, H2, S1)
Commit: a630b8fdd8b3e53d9b008e9fb64847fa585e8092

Constraint lines are written "the S3 line", "the H1 line" below, so they do not clash with this skill's input-source labels (S1…S3).

## Trust Boundary Map

```
B1: [proposed S3 sentence, once owner-ratified]       → [every loop's design ranking]                       → [image-build / install.sh / host-tool changes that self-merge and reach the host at release (H1 interim exception)]
B2: [this doc's statements about security residuals]  → [drafted owner question, "Findings (not constraints)"] → [owner's ratification decision]
B3: [agent-writable git config / attributes (filters)] → [gate git calls, pinned for reads by 999a9f3e]         → [gate verdicts and writes in the owner's main checkout]
```

B3 is not changed by this diff; it is mapped because the fix commit rewrites the doc's claim about its residuals (pass-1 Finding 2).

| Label | Source | Mutability | Trust classification |
|---|---|---|---|
| S1 | `main:docs/constraints.md` (H1, H2, S1 lines) | owner-committed | trusted for the threat model |
| S2 | loop research docs, review reports, watch/questions entries cited by the fixes | runtime-mutable, agent-written | evidence only; untrusted as authority toward the owner's decision |
| S3 | `hooks/live-verify-gate.sh`, `guides/devcontainer-setup.md` (what the trailer gate actually requires) | repo code at the merge base | trusted as the description of enforcement, read to check the doc's claim about it |

The fix commit adds no code. What crosses a level is wording at B2: the owner is now told the security cost of option [1] and the safeguard that still applies. The question for this pass is whether that safeguard is stated as it actually is.

## Findings

#### 1. The new security-cost sentence overstates the safeguard: the trailer gate accepts `Live-verified: no`, so no live check is required before self-merge, and the motivating host tool needs a different trailer

**Severity:** Low
**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:181`
**Boundary:** B2 (about B1)
**Move:** 2 (implicit assumption: the owner assumes a live check gates the merge), 5 (invert: what does the trailer gate not stop?)
**Confidence:** High
**Legibility-target:** for-author
**Evidence:** `:181` "The security cost it discounts: an image-build change goes through `install.sh` or the Dockerfile, and a self-merged `install.sh` reaches your host at the next release (the known interim exception in hard constraint H1). Such a change still needs its `Live-verified:` trailer and live check." `guides/devcontainer-setup.md:258-260`: "Either the hash `--list` shows after a passing probe, or `Live-verified: no — <why, and what will run it>`. The gate does not judge the answer; it refuses to let the question go unasked." `hooks/live-verify-gate.sh:227`: `Live-verified: no — <reason>; run cc-isolated --probe-only <repo> after install.sh`. `:124`: `host_tools='^devcontainer-config/(cc-exit-scan\.sh|cc-gitdir\.sh|cc-push\.sh|cc-verify\.sh)'`, which need `Host-tool-tested:` instead. The C2 brief itself: "carries a `Live-verified:` trailer (`no`, naming the host run, is acceptable) ... A change to `cc-exit-scan.sh` itself carries a `Host-tool-tested:` trailer" (`docs/working/briefs/2026-12-07-git-exec-state-c2.md:21`).

The fix correctly adds the H1 interim-exception cost pass 1 asked for. But the sentence after it presents the trailer as a pre-merge safeguard that includes a live check. The gate only requires the question be answered; `Live-verified: no` passes, and its own suggested wording defers the probe to "after install.sh", which is the point at which the self-merged change has already reached the host. So the residual the owner is asked to accept is a bit larger than stated: an honest-slip image-build change can self-merge with the live check still owed, and is first exercised on the host. Separately, the Q-424 reuse that motivates the ranking builds on `cc-exit-scan.sh`, a host tool, whose trailer is `Host-tool-tested:` (also accepts `no`), not `Live-verified:` (fact-check pass 2 noted this in its scope). Not a breach: the gate behaves as designed and S1 accepts a stated residual. Rated Low, not Medium, because it misstates an already-accepted, already-stated mechanism (the H1 interim exception) rather than naming a new one, the same call pass 1 made for its Finding 2.

**Recommendation:** Replace the last sentence with something like: "Such a change carries a `Live-verified:` trailer (`Host-tool-tested:` for a host tool such as `cc-exit-scan.sh`); the gate accepts `no` with a reason, so the live check can still be owed when it merges." Same length class, and the owner sees the real residual.

#### 2. Filter-driver residual list reads as complete but names two of eight

**Severity:** Informational
**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:167`
**Boundary:** B2, B3
**Move:** 2
**Confidence:** High
**Legibility-target:** for-author
**Evidence:** `:167` "its research doc (`docs/working/research-2026-12-03-gate-pin-filter-drivers.md`, "Residuals") states what is left (filters in the three write calls, relocated submodule work trees)." The cited section (`research-2026-12-03-gate-pin-filter-drivers.md:45-55`) also lists global lfs config (the fast-forward "writes lfs pointer files where the owner's own git writes content"), the enumeration window, a failing or hanging filter that "can stop the fast-forward part way through", false refusals, cost and other config families. Fact-check pass 2 claim 10: Mostly accurate, same point.

Pass-1 Finding 2 is substantively fixed: the doc no longer says "fixed ... nothing remains" about the gate, names the most security-relevant residual (filters still running in the three write calls in the owner's checkout) and points at the full list. The parenthetical still reads as the whole list; an owner who stops there misses the global-lfs and partial-fast-forward residuals, both in the owner's main checkout. Low impact because the pointer is exact and the conclusion (no constraint line needed) holds.

**Recommendation:** "states what is left, among it filters in the three write calls and relocated submodule work trees" (the fact-check's one-word fix).

No finding on pass-1 Finding 3: `:132` and `:198` now point at watch Q-301, which exists and is OPEN at `docs/working/watching.md:85` (also on main), and the fyi Q-300 reference matches pass 1's evidence.

## Untested bypass candidates

None. The diff adds no guardrail, matcher, sanitizer or filter (move 11 not engaged). The trailer gate is described, not changed; its accept-`no` behaviour was read in `hooks/live-verify-gate.sh` and the guide, and is the subject of Finding 1.

## Endorsement Claims

- **Claim:** Option [1]'s "If it's wrong" cell now names the image-build case ("A reuse that grows a big file or changes the image build wins where a new small unit was safer"), and `:181` names H1's interim exception as the cost, addressing pass-1 Finding 1's recommendation.
  **Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:181, :187`
  **Evidence:** read-static
  **Verified:** read both lines in the diff and compared with main's H1 text (`git show main:docs/constraints.md`, line 3).
  **Not verified:** how the dev cycle copies this draft into the filed `you: judgment` entry (a later commit outside this branch).

- **Claim:** The fix commit does not touch the copy-ready constraints block or `docs/constraints.md`; the only hunks are at lines 13, 66, 76-77, 82, 108, 132, 167, 175-198 and 209 of the research doc.
  **Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md`
  **Evidence:** executed
  **Verified:** `git diff 4b3512c0..a630b8fd -- docs/working/research-2026-12-07-constraints-amend-pass.md`; no hunk falls in the block at `:20-43`.
  **Not verified:** the later commit a3acdbcc (review-file renames), outside scope.

- **Claim:** The H2 `unshare` pointer now names an existing open watch.
  **Location:** `:132, :198`
  **Evidence:** executed
  **Verified:** `docs/working/watching.md:85` holds "Q-301 · test-confinement-fallback-reachable", Status OPEN; `git show main:docs/working/watching.md` has it at line 85.
  **Not verified:** that Q-301's trigger wording still matches the current `scripts/confine-tests.sh` fallback.

## Primitive sweep

Primitive sweep: no dangerous primitives in scope (documentation-only diff; no exec, fetch, deserialization, path construction or interpolation).

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| 1 | Security-cost sentence says the change "still needs its `Live-verified:` trailer and live check"; the gate accepts `no` (check deferred to after install), and the motivating host tool needs `Host-tool-tested:` | Low | B2 | `research-2026-12-07-constraints-amend-pass.md:181` | High |
| 2 | Filter-driver residual parenthetical names two of eight residuals as if complete | Informational | B2, B3 | `:167` | High |

## Overall Assessment

The fix commit addresses all three pass-1 findings: the owner question now prices in the H1 interim-exception cost, the filter-driver gap is no longer called closed, and the H2 pointer names the live watch. It adds no code and does not touch the constraints block. One new wording problem came in with the first fix: the reassurance sentence presents the `Live-verified:` trailer and a live check as a pre-merge safeguard, while the gate accepts `Live-verified: no` and its own suggested text defers the probe to after `install.sh`. The motivating `cc-exit-scan.sh` reuse also falls under `Host-tool-tested:`, not `Live-verified:`. Both remaining items are one-sentence fixes in place and indicate no architectural problem. The most important is Finding 1, so the owner ratifies the ranking against the residual as it really is. No findings within the paths read reach Medium; read-static endorsement claims stay scoped as stated.

## Goal-Alignment Note
- Success criterion (restated verbatim): a markdown report saved to /workspace/.worktrees/wt-2026-12-07-constraints-amend-pass/docs/reviews/security-review-pass2-2026-12-07-constraints-amend-pass.md, structured per the security-reviewer skill.
- Answered: yes — each pass-1 finding's fix checked (1 and 3 resolved; 2 resolved in substance, Informational remainder), and the new sentence reviewed against the gate's actual behaviour.
- Out of scope: the fix commit's count and wording corrections at `:13, :66, :76-77, :82, :108, :209` (no security bearing); the review-file renames in a3acdbcc; the C2 build itself.
- Escalate: nothing.
- Decisions I made: rated Finding 1 Low rather than Medium under the floor rule, because it misstates the safeguard on an already-stated, S1-accepted residual (H1's interim exception) rather than naming a new mechanism (alternative: Medium as an overstated mitigation in owner-facing ratification text).
