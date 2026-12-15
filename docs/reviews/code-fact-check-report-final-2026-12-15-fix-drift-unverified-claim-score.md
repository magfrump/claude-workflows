Commit: 6afd43e7

# Code Fact-Check Report

**Commit:** 6afd43e7
**Repository:** /workspace/.worktrees/wt-2026-12-15-fix-drift-unverified-claim-score
**Scope:** full branch 73dcbd30..6afd43e7 (final confirming pass): the research doc, the scripts and `searches.sh.txt` under `runs/fix-drift-unverified-score-2026-12-15/`, the messages of f6793415, ce9b6914 and 6afd43e7, and the pass-1 rubric's claims about this branch
**Checked:** 2026-12-15
**Replication:** k=3
**Total claims checked:** 11 merged clusters (from r1 44, r2 36, r3 63 atomic claims)
**Summary:** 4 verified, 5 mostly accurate, 0 stale, 1 incorrect, 2 unverifiable (clusters; Verified clusters below group many atomic claims)

Merged by the orchestrator, most-severe-wins, from three replicate reports returned as messages. r1 and r3 are saved verbatim beside this file (`code-fact-check-report-final-r1-…`, `-final-r3-…`); r2's verdicts are recorded in each cluster's Replicate verdicts line. All three replicates regenerated every output identically (`replay-rows.json` byte for byte, `replay-scored.tsv`, `rates.txt`, `appendix.md.txt`, `searches.txt` 80/228/2954/154) and found the doc's appendix equal to `appendix.md.txt`.

---

## Claim 1: Headline and table numbers (Short answer, Rates, By shape, wrong rows, Proposal, Choices, For the dev cycle, owner question) agree with `rates.txt`

**Location:** `docs/working/research-2026-12-15-fix-drift-unverified-claim-score.md:10-15,66-87,105-148,170-190`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every cell against a fresh `rates.py` run on the committed TSVs. It does not establish the per-row verdicts, which are the author's judgments.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1+r3: "rates.txt names H55-r5-4 where the doc says R38; one SAME group, the same claim"

94/113, 84/97, 13/97, 16/17, 57/1/7, the shape rows (6/11 list, 21/22 other), 94/103 and 104/113, 15 of 121 and 14 of 105, 30 runs/$4.06, 50 runs/$0.62, Sonnet 0 of 20, 65 in 7.29 weeks: all printed by `rates.py`.

**Evidence:** `runs/fix-drift-unverified-score-2026-12-15/rates.txt`, regenerated copies in each replicate's scratch dir
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 2: Git counts (80, 154) and the commit history of row 77's change and of R25

**Location:** doc `:22-35`, `:118-123`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the counts, 821d26d46's place on its branch, and R25's provenance (db8ec47e, 60c403468, rubric A4's note). It does not establish whether a later full pass would have caught R25, R38, R43 or R60; the doc says this is unknown.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

**Evidence:** `searches.txt`, `git show db8ec47e`, `git show 60c403468`, `docs/reviews/code-review-rubric-2026-11-25-hook-tests-that-cannot-fail.md:43`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 3: Scripts' self-checks run before any output, and the outputs regenerate

**Location:** `rates.py:8-10,46-63`, `build-replay-table.py:4-7,39-56`, `extract-replay-rows.py:7,40-45`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the order of checks and their exit on mutated copies (r1, r3). It does not establish per-row identity in the extraction check.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "for extract-replay-rows.py the check compares counts per run, not rows. A missed parsed row could be offset by a second reply row that matches the same (path, title) pair, and a reply row in an unrecognised layout that the parser also dropped goes unseen."

**Evidence:** mutation runs in `fcf-r1/mut`, `fcf-r3`; `regen-cmp.txt` in `fcf-r2`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 4: The owner question's references: Q-194 [2] (2026-10-22), row 77's trigger quoted verbatim, the pinned test for `PROMPT_FIX_DRIFT`

**Location:** doc `:170,180-194`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the quoted text and the existence of `test/lite-review-fix-drift-prompt.bats`. It does not establish what else a prompt change would touch.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

**Evidence:** `docs/decisions/log.md:100`, `docs/working/questions-archive.md:4421-4424`, `scripts/lite-review.py:118` at 73dcbd30
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 5: Commit f6793415's message, "83 of 96 distinct claims hold"

**Location:** commit f6793415 message
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the figure against both commits' `rates.txt`. Non-actionable: a commit message cannot be amended on a branch that only adds commits.
**Replicate verdicts:** r1=Stale · r2=Stale · r3=Incorrect
**Replicate annotations:** r1+r2+r3: "ce9b6914's message records the correction (84/97)"

The over-merged SAME group gave 83/96 when written; ce9b6914 split it.

**Evidence:** `git show f6793415:runs/fix-drift-unverified-score-2026-12-15/rates.txt`, `rates.txt:41`
**Legibility-target:** for-author

---

## Claim 6: "at least 16 weeks … so 16 weeks is a floor" (and option [3]'s "16 weeks or more")

**Location:** doc `:140`, `:191`; ce9b6914 message
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the computed wait. It does not establish the lower Sonnet rate, an inference.
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Verified
**Replicate annotations:** r3: "treated as Verified under whole-week counting"

`rates.txt:56` prints 15.6 weeks; "about 16 (15.6)" is precise.

**Evidence:** `rates.txt:56`
**Legibility-target:** for-author

---

## Claim 7: Option [2], "14 of 15 such claims held", beside the entry's distinct-claim counts; rubric A6's "One denominator now"

**Location:** doc `:190`; rubric `:32`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the line-number count by rows and by distinct claims.
**Replicate verdicts:** r1=— · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** none

14 of 15 is a row count; counted as distinct claims, like the rest of the entry, it is 13 of 14.

**Evidence:** `rates.txt:14,50`
**Legibility-target:** for-author

---

## Claim 8: "`rates.py` computes every rate, count, share, weekly rate and cost estimate below" (doc), "every derived number the research doc quotes" (docstring)

**Location:** doc `:60`; `rates.py:2-4`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers which doc numbers `rates.py` prints. All hand counts named are correct.
**Replicate verdicts:** r1=Mostly accurate · r2=— · r3=Mostly accurate
**Replicate annotations:** none

19/65 (29%), the loops' 18 of 19, 13/9/4 and the 61/29/2/24/6 run breakdown are counted outside it.

**Evidence:** `rates.txt`, `recorded-rows.tsv`
**Legibility-target:** for-author

---

## Claim 9: "9 were matched by hand (marked "~" in A2) and 4 not at all (R26–R29)"

**Location:** doc `:140`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the counts (correct) and the marker's reference.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Mostly accurate
**Replicate annotations:** r1+r2: "A2's Range column also uses "~" for inferred ranges (R01, R05, R39, R40, R63–R65); the 9 are the PATH:LINE column's"

Say "in A2's PATH:LINE column".

**Evidence:** `recorded-rows.tsv`
**Legibility-target:** for-author

---

## Claim 10: `rates.py` SAME comment and grouping of H55-r9-1 with H45-r9-2 ("rubric A11's build-loop-check.bats line cites")

**Location:** `rates.py:43`
**Type:** Invariant
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the group's members and prose. Counts change by at most 1 in the distinct denominator either way; all three rows hold.
**Replicate verdicts:** r1=Mostly accurate · r2=Verified · r3=Verified
**Replicate annotations:** r1+r2: "H55-r9-1 cites both rubric A11 and the override-log row (H45-r9-5's subject); the pairing is a judgment" · r2: "S55-r2-3 and H45-r9-4 cite the wrong line for the same prose (model mis-citations)"

**Evidence:** `replay-scored.tsv` H45-r9-2, H45-r9-5, H55-r9-1
**Legibility-target:** for-author

---

## Claim 11: Session-history and unlisted-run claims (the 24 no-finding runs; six subagents and 11 hand re-checks)

**Location:** doc `:40`, `:54`; f6793415 message
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** High
**Verification mode:** static
**Scope:** Covers what is checkable: the 29 and 2 run ranges, and the 11 IDs' verdict groups. Already acknowledged in pass 1 (rubric C1, C2).
**Replicate verdicts:** r1=Unverifiable · r2=Unverifiable · r3=Unverifiable
**Replicate annotations:** none

**Evidence:** `recorded-rows.tsv`
**Legibility-target:** for-orchestrator-synthesis

---

## Escalations

None. No replicate raised an escalation or handed off a risk to a critic.

## Verdict stability

11 clusters. All reporting replicates agreed on 5 (Claims 1, 2, 3, 4, 11). Disagreed on 6:
- Claim 5: r1=Stale · r2=Stale · r3=Incorrect
- Claim 6: r1=Mostly accurate · r2=Mostly accurate · r3=Verified
- Claim 7: r1=— · r2=Mostly accurate · r3=Mostly accurate
- Claim 8: r1=Mostly accurate · r2=— · r3=Mostly accurate
- Claim 9: r1=Verified · r2=Verified · r3=Mostly accurate
- Claim 10: r1=Mostly accurate · r2=Verified · r3=Verified

Agreement rate: 5/11 (45%). Every disagreement is between adjacent severities or a replicate not surfacing the claim; none touches a headline number.

## Goal-Alignment Note
- Success criterion (restated verbatim): "a code-fact-check report in the skill's format, every claim verdicted and tagged, returned as your final message."
- Answered: yes: three replicates, merged
- Out of scope: per-row verdict judgments beyond the spot checks (R25, R33, R36, R38, R42, R43, R60, H55-r4-4)
- Escalate: nothing
