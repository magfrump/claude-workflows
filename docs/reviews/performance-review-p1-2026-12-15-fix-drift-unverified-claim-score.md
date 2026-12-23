Commit: f6793415

# Performance Review: wt-2026-12-15-fix-drift-unverified-claim-score

(Returned as a message by the performance-reviewer agent of review pass 1; saved by the orchestrator, lightly condensed.)

**Scope:** `git diff 73dcbd30..HEAD`: the five Python scripts under `runs/fix-drift-unverified-score-2026-12-15/`, plus the cost and scaling claims in `docs/working/research-2026-12-15-fix-drift-unverified-claim-score.md`
**Date:** 2026-12-15
**Based on:** Stage-1 fact-check summary (pass 1, k=1)

## Data Flow and Hot Paths

One-off research scripts run by hand on committed data; all on a cold path. `extract-replay-rows.py` reads 30 replay run directories (about 420 KB) and writes 56 rows; the others work over 121 rows. Measured: each script takes about 0.01–0.02 s wall time, and the outputs are byte-identical to the committed `replay-rows.json`, `rates.txt` and `appendix.md.txt` (`cmp`). Nothing needs to scale. The only "cost" surface is the doc's estimate of what more data would cost, which feeds the owner question's options.

## Findings

#### 1. The cost estimate for a Sonnet replay assumes line-number rows that Sonnet 5.5 never produced

**Severity:** Medium
**Location:** `docs/working/research-2026-12-15-fix-drift-unverified-claim-score.md:137-138`
**Evidence:**
> Line numbers are 15 of 104 rows (about 14%). Fifteen more scored rows (to reach 30) means about 104 more findings.
> - **A new replay on Sonnet 5.5:** about 52 runs at 2 unverified rows a run, about $10 at list price ($0.195 a call in the 2026-12-15 replay)
**Confidence:** High
**Legibility-target:** for-author

The 14% share is pooled over every source and model. None of the 20 Sonnet 5.5 replay rows has shape "line number" (contents 13, list 3, other 3, order 1); the replay's 8 line-number rows came from Haiku 4.5 (5 of 10) and Haiku 5.5 (3 of 26). At Sonnet's observed yield, 52 runs would give about 0 line-number rows, so the estimate is a best case. A Haiku 4.5 replay ($0.135 a call, 0.5 line-number rows a run) would take about 30 runs and about $4, but those rows would not represent the current default. Recommendation: say Sonnet 5.5 produced 0 of 20, and price the replay as unbounded at that yield or on a model that produces the shape, with the caveat; note that if the default model rarely emits line-number claims, dropping the shape saves little, which supports option [1].

#### 2. The live-loop wait (12 weeks) uses an overstated rate and ignores the model change

**Severity:** Low
**Location:** `docs/working/research-2026-12-15-fix-drift-unverified-claim-score.md:139` and `:177` (option [3])
**Evidence:**
> - **Waiting for live loops:** about 12 weeks at the recorded rate of 1.3 line-number rows a week.
**Confidence:** Medium
**Legibility-target:** for-author

7 recorded line-number rows over about 7.3 weeks is about 0.96 a week, so about 16 weeks; and the historical rows ran mostly on Haiku 4.5 while the new default flagged no line-number claims in the replay, so 16 weeks is a floor. Recommendation: correct the rate and weeks in both places and say the wait is a lower bound.

## Endorsements

- Every script reproduces its committed output byte for byte in about 0.01–0.02 s. [read: rates.py, appendix.py, extract-replay-rows.py; timed `cmp` runs]
- $0.195 per Sonnet 5.5 call matches the replay envelopes (mean `total_cost_usd` 0.1951 over 10 runs). [read: the ten Sonnet raw-envelope.json files]
- `extract-replay-rows.py` makes one pass per envelope and uses a set for the parsed check. [read: extract-replay-rows.py:13-37]

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---|---|---|---|
| 1 | Sonnet replay estimate assumes a line-number yield Sonnet 5.5 showed as 0/20 | Medium | doc:137-138 | High |
| 2 | 12-week wait uses an overstated rate (about 0.96/week, about 16 weeks) and ignores the model change | Low | doc:139,177 | Medium |

## Overall Assessment

No performance concerns in the scripts. Both findings are about the doc's data-cost estimates, which feed the owner question; both are fixable with a few sentences. A few `json.load(open(...))` calls leave file handles to refcounting; no effect on a cold path, not filed.

## Goal-Alignment Note
- Success criterion (restated verbatim): "a performance review in the skill's format, returned as your final message."
- Answered: yes: all five scripts timed and checked; every cost and scaling claim in the doc checked.
- Out of scope: verdict re-scoring and non-cost numbers (the fact-check owns those).
- Escalate: nothing
- Decisions I made: treated the data-gathering estimates as the cost surface; filed Finding 2 though the fact-check flagged the arithmetic, because the model-shift point is new.
