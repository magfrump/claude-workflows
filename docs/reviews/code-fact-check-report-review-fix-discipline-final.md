**Commit:** d9d796c5
**Replication:** k=3

# Code Fact-Check Report

**Repository:** claude-workflows
**Scope:** `git diff main...HEAD` on `feat/review-fix-discipline` (base 1ef81488), and the branch's commit messages; final confirming pass (iteration 3 of 3)
**Checked:** 2026-12-01
**Total claims checked:** 51 (r1), 37 (r2), 43 (r3); merged below as the 13 clusters any replicate marked other than Verified, plus a Verified tally
**Summary:** 1 Incorrect, 4 Stale, 8 Mostly accurate after the most-severe-wins merge; every other claim Verified by all reporting replicates; no Unverifiable

Merged by the orchestrator from `code-fact-check-report-review-fix-discipline-final-r1.md`, `-r2.md` and `-r3.md` (each `Commit: d9d796c5`). Verdicts only are merged; evidence and Scope lines are in the replicate reports, which this report cites by claim number. This is mechanical collation: no claim or evidence here is the orchestrator's own.

---

## Claim 1: The override-log row for 684c34b7's message records `Fact-check Incorrect` as its Original verdict

**Location:** `docs/reviews/override-log.md`, the branch's added row
**Type:** Reference
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the row against `skills/code-review/references/override-log.md`'s schema and rubric.md's immutable-history exception. Does not establish whether the row should exist at all.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate (claim 9) · r2=Incorrect (claim 8) · r3=Mostly accurate (claim 6)
**Replicate annotations:** r2: "the Accepted-immutable mechanism covers only fact-check Incorrects. Either drop the row and tier A7 like C5 (🟢 under the record tier), or keep the row and state the real verdict" · r2: "The A7 rubric row sits in the 🟡 table although rubric.md says an Accepted-immutable item does not raise it as 🔴/🟡 except where the log cannot be edited" · r3: "appended at the bottom against the log's 'add new entries at the top' comment, as was the row before it" · r1: "follows the efbaf62c precedent"

The verdict was Mostly accurate, which the row's Reason discloses; the exception it invokes covers Incorrect verdicts only.

---

## Claim 2: The rubric's status line says 6 amber items await resolution

**Location:** `docs/reviews/code-review-rubric-2026-12-01-feat-review-fix-discipline.md`, status line
**Type:** Reference
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the status line against the A8-A13 Status cells.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Stale (3) · r2=Stale (3) · r3=Stale (2)
**Replicate annotations:** r3: "It is a misstated verdict line, so it keeps its tier under the record rule. The confirming pass rewrites it."

---

## Claim 3: The research doc's design note says "Only a split's new branch starts fresh"

**Location:** `docs/working/research-2026-12-01-review-fix-discipline.md`, Design notes, the counter-carry bullet
**Type:** Reference
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the note against `workflows/review-fix-loop.md` § Hard cap at HEAD.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Stale (15) · r2=— · r3=Stale (12) · single-replicate detection not applicable (two replicates)
**Replicate annotations:** none

---

## Claim 4: The research doc's size line ("30 added and 12 removed ... rubric 8, workflow 12, skill 8, pr-prep 2")

**Location:** research doc, Design notes, the Size line
**Type:** Configuration
**Verdict:** Stale
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `git diff --numstat main...HEAD` outside tests and `docs/` at d9d796c5: 38 added, 20 removed (rubric 10, workflow 15, skill 11, pr-prep 2).
**Legibility-target:** for-author
**Replicate verdicts:** r1=Stale (18) · r2=Stale (13) · r3=Stale (14a)
**Replicate annotations:** r3: "A count keeps its mapped tier."

---

## Claim 5: The research doc's tell for the record tier omits the parsed-line class

**Location:** research doc, Design notes, the record-finding tier bullet
**Type:** Reference
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the note against rubric.md's tier paragraph at HEAD.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate (16) · r2=Stale (12) · r3=Mostly accurate (13)
**Replicate annotations:** none

---

## Claim 6: The rubric's preamble says the diff "(about 28 KB) was inside the 25k-token budget"

**Location:** rubric file, the paragraph under the status line
**Type:** Configuration
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** True of pass 1's range (about 27 KB); pass 2's range diff was about 105 KB.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate (4) · r2=Mostly accurate (4) · r3=Mostly accurate (4)
**Replicate annotations:** none

---

## Claim 7: The pass-2 rows' Status cells say "Fixed in the pass-2 fix commit"

**Location:** rubric file, rows A8-A13, C4, C6, C7
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** The fixes are in d9d796c5; the status-words table asks for the commit once known.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate (6b) · r2=— · r3=Mostly accurate (3b)
**Replicate annotations:** none

---

## Claim 8: The research doc's Review section: iteration 2's rows are "all in the fixes or the loop's records"

**Location:** research doc, Review, iteration 2 bullet
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** A11 sits in older text that a fix made inconsistent.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate (22) · r2=— · r3=Mostly accurate (17b)
**Replicate annotations:** r1: "the class still carries an example list" · r2 (claim 37): "C4 is a class with examples, not a class instead of a list"

---

## Claim 9: rubric.md's record tier ("whatever its mapped tier") states no order against the immutable-history exception or the Escalation Rule

**Location:** `skills/code-review/references/rubric.md`, "Findings about the loop's own records are 🟢"
**Type:** Architectural
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Both rules cover a finding about a commit message; this rubric's A7 and C5 took different paths.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate (36) · r2=— (raised under Caveats) · r3=Mostly accurate (28b)
**Replicate annotations:** r2: "whether [the Escalation Rule's Incorrect lift] can lift a record finding back above 🟢 is not said. Whether this rises to a finding is a critic's or the orchestrator's call."

---

## Claim 10: SKILL.md Step 1's "Cost to recall" says the narrower range "weakens" decision 031's argument

**Location:** `skills/code-review/SKILL.md`, Step 1, Loop-pass default range
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Stage 1 now says the argument's proviso is unmet, so "weakens" understates.
**Legibility-target:** for-author
**Replicate verdicts:** r1=— · r2=Mostly accurate (17) · r3=—
**Replicate annotations:** single-replicate detection

---

## Claim 11: SKILL.md Step 1: "Every earlier pass in the loop takes the delta range"

**Location:** `skills/code-review/SKILL.md`, Step 1
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** The first pass takes full scope; the same was true at main, and the branch edited the sentence.
**Legibility-target:** for-author
**Replicate verdicts:** r1=— · r2=— · r3=Mostly accurate (21) · single-replicate detection
**Replicate annotations:** none

---

## Claim 12: The past-cap sentence in review-fix-loop.md § Hard cap

**Location:** `workflows/review-fix-loop.md`, the counter-carry paragraph
**Type:** Invariant
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Silent on a branch whose cap decision is already recorded (an escalate grant for "Iteration 4 of N", or a split's repurposed integration branch).
**Legibility-target:** for-author
**Replicate verdicts:** r1=— · r2=— · r3=Mostly accurate (32b) · single-replicate detection
**Replicate annotations:** r2 (pass 2 claim 19, earlier pass): "a cap-gate split that reuses the current branch as the integration branch keeps that branch's past-cap count"

---

## Claim 13: Commit messages 684c34b7, eff35199, d9d796c5

**Location:** the three commits' messages
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** 684c34b7 (settled as A7) and eff35199 (settled as C5) not re-raised; d9d796c5's A8 line ("machine-row form") leaves a wrong verdict cell (Claim 1), and its C4 line says "a class instead of a list" where the class carries examples.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate (47, 49) · r2=Mostly accurate (33, 35, 37) · r3=Mostly accurate (35, 37)
**Replicate annotations:** r1 (49): "the 'corrected' size line's numbers were already stale at eff35199"

---

## Escalations

- `skills/code-review/references/rubric.md`, record-tier paragraph: precedence against the immutable-history exception and the Escalation Rule (r1, r2, r3) — addressee: api-consistency-reviewer.
- `workflows/review-fix-loop.md` § Hard cap: past-cap sentence and recorded cap decisions (r3) — addressee: orchestrator.

## Verdict stability

- Clusters in this report: 13. All reporting replicates agreed on the verdict in 9 (claims 2, 3, 4, 6, 7, 8, 13 and the single-replicate claims 10, 11, 12 counted as agreement among reporters: 3 of those are single-replicate). Disagreed: claim 1 (r1 Mostly accurate, r2 Incorrect, r3 Mostly accurate), claim 5 (r1 Mostly accurate, r2 Stale, r3 Mostly accurate), claim 9 (r1 and r3 Mostly accurate, r2 a caveat with no verdict).
- Clusters surfaced by all three replicates: 6 of 13. Agreement rate on verdicts among clusters with two or more reporters: 8 of 10.
- Verified claims (the rest of each replicate's report: about 40 of r1's 51, 28 of r2's 37, 32 of r3's 43) agreed across the replicates that checked them; none was contradicted by another replicate's non-Verified verdict outside the clusters above.

## Goal-Alignment Note
- Success criterion (restated verbatim): A merged code-fact-check report for the final confirming pass, most-severe-wins over three replicates.
- Answered: yes — three substantive replicates merged.
- Out of scope: per-claim evidence is cited by replicate claim number, not copied.
- Escalate: the two entries under Escalations.

## Submitted Claims

Stage 2.5 (one fact-check agent, opus, k=1) over the security critic's three routed endorsement claims; full verdicts in `docs/reviews/code-fact-check-submitted-claims-review-fix-discipline.md`.

- Claim 14 (security-reviewer): no enforcement or host-tool file is in the diff. **Verdict:** Verified, executed.
- Claim 15 (security-reviewer): both touched bats files pass (23 ok). **Verdict:** Verified, executed.
- Claim 16a (security-reviewer): no cap or iteration counter exists in `scripts/build-loop.sh` or `scripts/lib/rubric-check.sh`. **Verdict:** Incorrect, static (`DISPATCH_CAP=4` per brief exists).
- Claim 16b (security-reviewer): no script implements the review-fix iteration counter. **Verdict:** Verified, static.
