Commit: 6afd43e7

# Performance Review (final pass): research branch wt-2026-12-15-fix-drift-unverified-claim-score

(Returned as a message by the performance-reviewer agent of the final pass; saved by the orchestrator, condensed.)

**Scope:** `git diff 73dcbd30..6afd43e7`: the scripts and every cost and scaling estimate in the research doc and its owner question.
**Date:** 2026-12-15

## Data Flow and Hot Paths

All cold: hand-run scripts over fixed small inputs. `searches.sh.txt` 1.35 s, `rates.py` 0.016 s, outputs identical to the committed files. `COST` equals the envelopes' mean `total_cost_usd`, and `costBasis` is `"list"`.

## Findings

#### 1. Replay run and cost estimates are linear extrapolations from rows that cluster in one or two ranges

**Severity:** Low
**Location:** `runs/fix-drift-unverified-score-2026-12-15/rates.py:146-155`; doc `:139`
**Evidence:** `runs = need / (ml / 10)`; doc: "Haiku 4.5 (5 in 10 runs) needs about 30 runs, about $4 at list price ($0.135 a call), and Haiku 5.5 (3 in 10) about 50 runs, about $0.62"
**Confidence:** High (clustering) / Medium (impact)
**Legibility-target:** for-author

Haiku 4.5's 5 line-number rows: 4 from run 9 (`32e8678d..6c431b84`), 1 from run 10; Haiku 5.5's 3 from two ranges. Even Poisson 95% intervals are about 13-92 runs ($1.74-$12.50) and 17-242 runs ($0.21-$3.00). Recommendation: say the rows cluster and give a wide range.

#### 2. "16 weeks is a floor" is not one-sided

**Severity:** Low
**Location:** doc `:140`, `:191`; `rates.py:156-160`
**Evidence:** "under Sonnet 5.5 it is likely lower, so 16 weeks is a floor"; "re-score in 16 weeks or more"
**Confidence:** Medium
**Legibility-target:** for-author

All 7 recorded line-number rows come from records dated 2026-11-25 to 2026-12-14, the last ~2.7 of the 7.3 weeks (over that stretch about 2.6 a week, about 6 weeks). And option [3]'s fuller recording would raise the recorded rate, the opposite of the Sonnet effect. Recommendation: a range (roughly 6-16 weeks, depending on loop activity and model) naming both biases; option [3] could say "once 30 line-number rows exist".

#### 3. The cost of more data prices only the calls, not scoring the rows they produce

**Severity:** Informational
**Location:** doc `:138-139`
**Evidence:** "Fifteen more line-number rows (to reach 30) means about 121 more findings at that share."
**Confidence:** Medium
**Legibility-target:** for-author

A Haiku 4.5 replay gives ~30 rows to score, Haiku 5.5 ~130; scoring, not the API dollars, is the larger cost. Recommendation: one clause saying so.

## Endorsements

- `COST` equals each model's mean `total_cost_usd`, at list price.
- `rates.py`'s input checks all precede its first `print`.
- All regeneration paths run in under 2 s and reproduce the committed outputs.

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---|---|---|---|
| 1 | Replay estimates extrapolate from clustered rows | Low | rates.py:146-155; doc :139 | High / Medium |
| 2 | "16 weeks is a floor" not one-sided | Low | doc :140, :191 | Medium |
| 3 | Cost of more data omits scoring | Informational | doc :138-139 | Medium |

## Overall Assessment

No performance concern in the scripts; the pass-1 numbers hold. What is left is framing of the estimates, each fixable with a sentence; none changes the recommendation. Finding 2 matters most because "16 weeks or more" sits in option [3].

## Goal-Alignment Note
- Success criterion (restated verbatim): "a performance review in the skill's format, returned as your final message."
- Answered: yes
- Out of scope: verdicts, shapes, SAME groupings, and the fact-check's wording items.
- Escalate: nothing
- Decisions I made: used Poisson intervals as an illustrative lower bound on the uncertainty; did not file unclosed `open()` handles on a cold path.
