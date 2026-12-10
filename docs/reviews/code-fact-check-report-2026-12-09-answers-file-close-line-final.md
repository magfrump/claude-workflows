Commit: fbc0b3a1

# Code Fact-Check Report

**Repository:** claude-workflows
**Scope:** `git diff 08a8cd08..fbc0b3a1 -- . ':!docs/reviews'` (feat/answers-file-close-line, pass 2)
**Checked:** 2026-12-09
**Total claims checked:** 8 clusters needing attention (r1: 35 claims, r2: 30, r3: 32; all others Verified by every replicate that surfaced them)
**Summary:** 1 incorrect, 1 stale, 6 mostly accurate after merging most-severe-wins
**Commit:** fbc0b3a1
**Replication:** k=3

Replicate reports: `code-fact-check-report-2026-12-09-answers-file-close-line-final-r1.md`, `-r2.md`, `-r3.md`. Only the clusters below differ from Verified; the replicates' reports hold every verified claim and its evidence.

## Claim 1: SKILL.md step 7's new skip clause says "an entry closed from a file (below)"

**Location:** `skills/dev-cycle/SKILL.md:1014`
**Type:** Reference
**Verdict:** Incorrect
**Confidence:** High
**Evidence:** The close is described above, at `:1005-1009`; nothing below describes it.
**Replicate verdicts:** r1=Incorrect · r2=Mostly Accurate · r3=Mostly Accurate
**Replicate annotations:** none
**Scope:** the pointer word only.
**Status after fix:** fixed ("(above)").

## Claim 2: decision-log row 94 amends plan D8

**Location:** `docs/decisions/log.md:117`; `docs/working/plan-build-loop-handoff.md:96`
**Type:** Reference
**Verdict:** Stale
**Confidence:** High
**Evidence:** the plan's D8 note still read "every other answer line still needs `--answered` (decision log row 82)".
**Replicate verdicts:** r1=Stale · r2=— · r3=— · single-replicate detection
**Replicate annotations:** none
**Scope:** the plan's D8 note.
**Status after fix:** fixed (an "Amended 2026-12-09" note under D8).

## Claim 3: row 94, "the cycle writes no answer line but the two the gate re-checks itself"

**Location:** `docs/decisions/log.md:117`
**Type:** Behavioral
**Verdict:** Mostly Accurate
**Confidence:** High
**Evidence:** D8 already lets the cycle write in-session answers under `--answered`.
**Replicate verdicts:** r1=Mostly Accurate · r2=— · r3=Mostly Accurate
**Replicate annotations:** none
**Scope:** the sentence's quantifier.
**Status after fix:** fixed (qualifier added).

## Claim 4: the `unflagged` refusal names `--file-answered` for any `(from ...)` close with no flag

**Location:** `scripts/build-loop.sh:3115`, `:2747`
**Type:** Behavioral
**Verdict:** Mostly Accurate
**Confidence:** High
**Evidence:** probe: `Q-001: [1] (from the chat)` with no flag was told "closed as from an answers file ... never --answered", though `--answered` lands it.
**Replicate verdicts:** r1=— · r2=Mostly Accurate · r3=Mostly Accurate
**Replicate annotations:** r2+r3: "still refuses, so nothing lands unchecked; the message misdirects"
**Scope:** the no-flag branch's condition.
**Status after fix:** fixed: the no-flag branch also requires the line to cite `docs/human-author/answers-`; test `cd_is "$(GONE Q-001)"` for the session-shaped line.

## Claim 5: header and commit fbc0b3a1, the close with no flag "refuses naming --file-answered"

**Location:** `scripts/build-loop.sh:259-261`; commit fbc0b3a1
**Type:** Behavioral
**Verdict:** Mostly Accurate
**Confidence:** High
**Evidence:** an entry a `--migrated` pattern marks refuses as `gone` (the `mk` branch comes first).
**Replicate verdicts:** r1=Mostly Accurate · r2=— · r3=Mostly Accurate
**Replicate annotations:** r3: "'in neither list' also needs no mk mark"
**Scope:** header and awk comment.
**Status after fix:** header and QDIFF comment fixed; the commit message is history (accepted, row C-history in the rubric).

## Claim 6: research doc family 7, a close citing an answers file under `--answered` alone refuses

**Location:** `docs/working/research-2026-12-09-answers-file-close-line.md:71-73`; commit fbc0b3a1
**Type:** Behavioral
**Verdict:** Mostly Accurate
**Confidence:** High
**Evidence:** probes: a list-marked closing line, or the close plus a Needs change, under `--answered` alone returns `ok`.
**Replicate verdicts:** r1=— · r2=Mostly Accurate · r3=Mostly Accurate
**Replicate annotations:** r3: "fits --answered being an honour-system flag, but the residual should be stated"
**Scope:** the refusal's reach.
**Status after fix:** residual stated in the research doc and the QDIFF comment.

## Escalations

None.

## Verdict stability

Clusters with a non-Verified verdict: 6. All reporting replicates agreed on 3 (Claims 3, 5, 6 among those that surfaced them); Claim 1 split Incorrect/Mostly Accurate/Mostly Accurate; Claims 2 and 4 were not surfaced by every replicate. Every other claim the replicates surfaced was Verified by each.
