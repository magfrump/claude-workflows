**Commit:** ce133901

# Code Fact-Check Report

**Repository:** claude-workflows
**Scope:** `git diff main...HEAD` at ce133901; under review: `docs/working/research-2026-12-07-constraints-amend-pass.md`
**Checked:** 2026-12-07
**Total claims checked:** 41 to 50 per replicate (r1 47, r2 41, r3 50); merged clusters below list every claim not Verified by all reporting replicates
**Summary:** 1 Incorrect, 4 Mostly accurate, 1 Unverifiable; all other clusters Verified
**Replication:** k=3

Merged most-severe-wins from `code-fact-check-report-final-r1-2026-12-07-constraints-amend-pass.md`, `-r2-` and `-r3-` (all `Commit: ce133901`). Verified clusters are in the replicate reports and are not restated here.

---

## Claim 1: "the owner kept them (Q-282, Q-283, 2026-11-13)" for the S1, S2 and S10 prohibition-shaped clauses

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:122`
**Type:** Reference
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the Left-out row and entries Q-281 to Q-284; does not affect the row's "no outcome changed" reasoning.
**Replicate verdicts:** r1=Incorrect · r2=— · r3=— · single-replicate detection
**Replicate annotations:** r1: "Q-282 is about the S8 no-growth clause, not S1 or S2 (`questions-archive.md:7036`). None of Q-281 to Q-284 asked about S1 or S2. Only the S10 part is true (Q-283 [1]); line 85 already states it correctly."
**Legibility-target:** for-author

**Evidence:** `docs/working/questions-archive.md` entries Q-282, Q-283.

---

## Claim 2: e4977f85 row, "label only"

**Location:** `:77`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers both design choices of the record; does not re-judge the picks.
**Replicate verdicts:** r1=Mostly accurate · r2=Verified · r3=Verified
**Replicate annotations:** r1: "the 'label only' verdict does not explain the first design choice's option 4 (hold the merge), which was pruned on S10 alone (`research-2026-11-26-dev-cycle-one-decision-entries.md:44`)."
**Legibility-target:** for-author

**Evidence:** `docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md:44`

---

## Claim 3: 42e61464 row, "[6] would stop every loop commit"

**Location:** `:73`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the quote against `research-2026-11-25-live-verify-gate-outside-repo-test.md:122`.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Mostly accurate
**Replicate annotations:** r3: "The source says 'would ask for a trailer on all of them or stop them'. Suggested wording: 'ask for a trailer on, or stop, every loop commit'."
**Legibility-target:** for-author

**Evidence:** `docs/working/research-2026-11-25-live-verify-gate-outside-repo-test.md:122`

---

## Claim 4: "states eight residuals that are left"

**Location:** `:167`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the Residuals section `research-2026-12-03-gate-pin-filter-drivers.md:45-55`.
**Replicate verdicts:** r1=Verified · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** r2+r3: "the eighth bullet ('Other config families ... none found') reports nothing left open; seven residuals."
**Legibility-target:** for-author

**Evidence:** `docs/working/research-2026-12-03-gate-pin-filter-drivers.md:55`

---

## Claim 5: "The H3 and S11 lines decided nothing and pruned nothing in sixteen docs"

**Location:** `:155`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers keyword greps over the sixteen docs; does not re-count the tally.
**Replicate verdicts:** r1=Unverifiable · r2=Mostly accurate · r3=Unverifiable
**Replicate annotations:** r2: "H3 with H1 for option [12] (`research-2026-11-26-code-review-every-pass.md:161`); S11 with H2 for option [3] (`research-2026-11-19-area-b-ask-habituation.md:122`). Precise: 'pruned nothing alone'." · r3: "H3 appears in 11 of the 16 docs, unclassified; S11's only reason-style use is beside H2 at area-b :122."
**Legibility-target:** for-author

**Evidence:** as annotated.

---

## Claim 6: reader B's tally table and "The S3 and S8 lines pulled apart three times"

**Location:** `:140-154`
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** Low
**Verification mode:** static
**Scope:** The doc says the tally was not re-counted; does not establish completeness.
**Replicate verdicts:** r1=Unverifiable · r2=Unverifiable · r3=Unverifiable
**Replicate annotations:** r1: "The approval-carries case names S3 only, not S8 (`:127`)." · r2+r3: the three named cases exist.
**Legibility-target:** for-author

**Evidence:** `docs/working/research-2026-12-02-approval-carries-to-unchanged-tip.md:127`

---

## Escalations

- Security-cost sentence (`:181`), r1+r2+r3, addressee security-reviewer: the live-verify hook checks only that the trailer is present (a "no" passes without a reason), and r1: it does not see build-loop commits made in other worktrees.

## Verdict stability

Clusters not Verified by every reporting replicate: 6. Agreement: Claim 6 (3/3 Unverifiable); Claim 4 (2 of 3 Mostly accurate); Claims 1, 2, 3 single-replicate detections; Claim 5 split (Mostly accurate / Unverifiable). All other clusters were Verified by every replicate that surfaced them.
