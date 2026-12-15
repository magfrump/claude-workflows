Commit: 30cb8387

# Performance Review — feat/lite-review-pin-sonnet (final confirming pass)

**Scope:** `git diff main...HEAD` in the branch worktree (merge base 5913dbe1, HEAD 30cb8387), less the four `docs/reviews/*-p1.md` pass-1 reports (context only)
**Date:** 2026-12-15
**Based on:** Stage 1 fact-check of this pass (three replicates at 30cb8387: 57 clusters, 0 Incorrect, 0 Stale), plus the replay's 30 committed envelopes under `runs/fix-drift-replay-2026-12-15/`, re-read and re-fitted for this report (probes in the scratch directory, no live call)

## Data Flow and Hot Paths

The only behavioural change is `DEFAULT_MODEL` (`scripts/lite-review.py:100`) moving from `claude-haiku-4-5-20251001` to `claude-sonnet-5-5`, plus `--help` text. The script makes one headless `claude -p` call per run. Its wired caller is the review-fix loop's fix-drift check, run once per fix batch. `full` mode has no wired caller. The prompt, parser, flags, the 192 KB diff cap and the 600 s timeout are unchanged. The parse path (`_parse`, `unparsed_rows`) is linear in the reply, and the reply's size stays small (2.7k–8.0k output tokens on Sonnet 5.5).

**Path temperature: cold.** The call runs at most a few times per review loop, from a CLI the operator or the loop starts. Nothing is per-request or per-item at scale. Under the skill's hot-path gate and the calibration matrix, no finding here can rise above Low. What does change is the cost and latency of each call, so this report prices both from the measured envelopes.

Measured from the ten Sonnet 5.5 envelopes, re-read here:

- Input: 21,043 to 54,655 tokens.
- Output: 2,666 to 8,016 tokens.
- Cost: $0.1228 to $0.2988, mean $0.1951. The Haiku 4.5 mean is $0.1353, so the ratio is 1.44.
- Wall time: 18.5 to 56.4 s, mean 35.9 s.
- Every call reports `cache_read_input_tokens` 0.

Every call's `total_cost_usd` equals (input + cache-creation tokens) × $4/M + output tokens × $10/M to four decimals. So the cost model is exact, not a fit. Input tokens follow 14,822 + 0.428 × diff chars (r = 0.994).

## Findings

#### 1. Every call pays a one-hour cache-write premium on its whole prompt, and nothing reads the cache back (carried from pass 1, C9; now confirmed exactly)

**Severity:** Low
**Location:** `docs/working/research-2026-12-15-lite-review-pin-sonnet.md:122`
**Move:** Question the cache / Price the deployment environment
**Classification:** Micro (fixed premium on each call's input) / Cold path (once per fix batch)
**Confidence:** High
**Baseline:** $0.2988 for the most expensive Sonnet 5.5 call (range 43492dba..2857de7b), from the `total_cost_usd` in `runs/fix-drift-replay-2026-12-15/claude-sonnet-5-5/run8/raw-envelope.json`.
**Legibility-target:** for-orchestrator-synthesis
**Evidence:**
```
  - Nearly every prompt token of a call (all but about ten) is billed as a one-hour cache write (`cacheCreationEphemeral1hInputTokens`) and none is ever read back (`cacheReadInputTokens` 0 in all thirty envelopes), since each call is one shot in a fresh directory. The reviewer's fit puts Sonnet 5.5's input at $4 per million tokens, twice its list input price, so about a third of a Sonnet call pays for a cache entry nobody reads.
```

Pass 1 called the $4/M input rate a fit. This pass reproduced every Sonnet 5.5 envelope's `total_cost_usd` exactly as `cache_creation_input_tokens` × $4/M + `output_tokens` × $10/M, with only 2 uncached input tokens per call. The fact-check found the bundled model table lists $2/M input, so half of each call's input cost is the one-hour cache-write premium.

Input is 67.4% to 78.7% of a call's cost, so the premium is 34% to 39% of each call. That comes to about 7 cents of the 20-cent mean. The model move makes this matter more: the premium scales with the input price, and Sonnet 5.5 input costs more than Haiku 4.5's. The research doc records it accurately, and the disposition (C9, deferred to the owed host run) stands. This pass adds no new action, only exact confirmation of the figure.

**Recommendation:** Keep C9's disposition. When the host run happens, compare `total_cost_usd` on one call with the CLI's cache write disabled (if the headless CLI exposes a switch) against one without, on the same range.

#### 2. The cost at the diff cap is roughly 45 to 53 cents, about 2.4 times the average the workflow quotes

**Severity:** Informational
**Location:** `docs/working/research-2026-12-15-lite-review-pin-sonnet.md:123`; `workflows/review-fix-loop.md:156-158`
**Move:** Ask "what's the size of N?"
**Classification:** Macro (cost grows linearly with diff size, bounded by the cap) / Cold path
**Confidence:** Medium (an extrapolation from 13 KB to 95 KB inputs out to 197 KB)
**Baseline:** $0.2988 for a 94,583-character diff, the largest measured call (`run8/raw-envelope.json`).
**Legibility-target:** for-orchestrator-synthesis
**Evidence:**
```
  - The largest measured call cost $0.30 for a 95 KB diff. The script accepts diffs up to 192 KB, and the reviewer's straight-line estimate for one that size is about 47 cents [an estimate, not measured].
```
```
21k–55k input tokens and cost about 20 cents on average at list price, 1.4 times Haiku 4.5
```

The cap is 192 × 1024 = 196,608 characters. The input fit (14,822 + 0.428 × chars) predicts about 99k input tokens there, which is $0.396 of input at $4/M. With output between the replay's mean (5.3k) and its maximum (8.0k), a capped call costs $0.45 to $0.48. The fact-check's cost-on-bytes line gives about $0.53.

The doc's "about 47 cents" falls inside that range and is labelled as an estimate. The workflow sentence says the 20 cents is an average. Both are accurate, and the cost is bounded by the unchanged cap, so it cannot run away. This note confirms pass 1's C10 disposition (Won't-Fix) with a second method. It is not a new defect.

**Recommendation:** None for this branch. If the host run measures a large range, record its cost next to the estimate.

#### 3. The header's "~7.5k tokens" overhead looks low on both models, not just on Sonnet 5.5

**Severity:** Informational
**Location:** `scripts/lite-review.py:63-65`
**Move:** Check the asymptotic behaviour, not just the constant (the fixed term)
**Classification:** Micro (a fixed term in each call) / Cold path
**Confidence:** Low (the intercept includes the prompt template and system prompt, and the fit runs on ten points far from zero)
**Baseline:** no baseline available — flagged as speculative
**Legibility-target:** for-orchestrator-synthesis
**Evidence:**
```
  CLAUDE.md auto-discovery). Measured overhead ~7.5k tokens vs ~33k default
  (2026-08, when the default model was Haiku 4.5; not re-measured since, and
  models count tokens differently).
```

Pass 1's C11 put the Sonnet 5.5 fixed term at about 15k (this pass: 14,822). This pass also fitted the Haiku 4.5 envelopes over the same ten ranges and got an intercept of 10,613 tokens (r = 0.995). So the 7.5k figure probably no longer holds on the old default either, and the gap is not only a tokenizer difference.

The prompt template is a few hundred tokens, so it cannot explain a 3k to 7k gap. The header says "not re-measured since", which is accurate. The figure does not drive any limit or decision in code: the cap is in KB, not tokens. This adds one data point to C11's deferral.

**Recommendation:** Fold this into the owed host run (an empty-range or one-line call on the new default). It needs no change on this branch.

#### 4. "1.4 times" is a list-price ratio, and the call is billed to subscription quota

**Severity:** Informational
**Location:** `workflows/review-fix-loop.md:156-158`
**Move:** Price the deployment environment
**Classification:** Micro / Cold path
**Confidence:** Medium
**Baseline:** $0.1951 mean list-price cost per Sonnet 5.5 call, against $0.1353 for Haiku 4.5 (the ten envelopes per model).
**Legibility-target:** for-orchestrator-synthesis
**Evidence:**
```
21k–55k input tokens and cost about 20 cents on average at list price, 1.4 times Haiku 4.5
```

The workflow runs the call "on the subscription". The envelopes report `total_cost_usd` at list price, so the real cost is a share of the owner's subscription quota. How the subscription weights Sonnet 5.5 against Haiku 4.5 is not established here (fact-check scope caveat). The sentence says "at list price", so it is accurate. This is a coverage note only: the quota cost of the move is not measured.

**Recommendation:** None for this branch.

## Endorsements

- The model move cuts the check's latency. Sonnet 5.5's ten calls took 18.5 to 56.4 s, mean 35.9 s. Haiku 4.5's ten calls on the same ranges took 90.5 to 200.5 s, mean 146.1 s. That is about 110 s less wall time per fix batch on these ranges, at a steady ~142 to 154 output tokens/s. [read: runs/fix-drift-replay-2026-12-15/claude-sonnet-5-5/run1-10/raw-envelope.json and claude-haiku-4-5-20251001/run1-10/raw-envelope.json, `duration_ms` fields]
- The default `--timeout` of 600 s (`scripts/lite-review.py:273`, unchanged) leaves about 10× headroom over the slowest measured Sonnet 5.5 call. Even at the 192 KB cap the call should stay well under it, since wall time tracks output tokens and not input size. [unverified — submitted as claim: no capped-size call was measured]
- The workflow's figures match the envelopes: 21,043 to 54,655 input tokens, mean $0.1951 (about 20 cents), and a ratio of 1.44 to Haiku 4.5's $0.1353. [fact-check: Mechanics paragraph claims — Verified (all three replicates, by execution)]
- The diff adds no per-call work on the script's side: the only code change is a constant and an argparse `help` string, and the parse path is untouched. [read: scripts/lite-review.py:100, 267-268; diff hunks at :97 and :255]

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | One-hour cache-write premium on every call's whole prompt, never read back (C9, now exact) | Low | `docs/working/research-2026-12-15-lite-review-pin-sonnet.md:122` | High |
| 2 | Cost at the diff cap is about 45 to 53 cents against a 20-cent average (C10, confirmed by a second method) | Informational | `docs/working/research-2026-12-15-lite-review-pin-sonnet.md:123`; `workflows/review-fix-loop.md:156-158` | Medium |
| 3 | The "~7.5k" overhead looks low on Haiku 4.5 too (intercept 10.6k), not only on Sonnet 5.5 (C11) | Informational | `scripts/lite-review.py:63-65` | Low |
| 4 | "1.4 times" is list price; the quota cost is unmeasured | Informational | `workflows/review-fix-loop.md:156-158` | Medium |

PERF-GATE: PASS · blocking=0 (Critical 0, High 0, Medium 0) · low=1 · informational=3 · commit=30cb8387

## Overall Assessment

This is a cold-path cost and latency trade with no algorithmic or resource-lifecycle content:

- Cost: each fix-drift call costs about 1.44 times as much at list price (mean $0.195 against $0.135, ceiling about $0.45 to $0.53 at the 192 KB cap).
- Latency: each call takes about a quarter of the wall time (mean 36 s against 146 s).
- Recall: the owner's recall-driven choice stands on its own data. Constraint S7 (a cost cut in the review pipeline needs a measured recall check) does not gate a cost increase.

Every cost figure in the shipped text (the workflow's Mechanics sentence and the script header) matches the envelopes, and the header labels the one figure it did not re-measure. The only real inefficiency is older than this branch: the unread one-hour cache write, about 34% to 39% of each call. It is recorded and deferred to the owed host run. Nothing needs profiling before merge. The host run already filed would settle findings 1 and 3 together.

## Goal-Alignment Note
- Success criterion (restated verbatim): A complete performance review in the performance-reviewer skill's report format, returned as your final message, covering every performance-relevant effect of the diff (latency, cost per call, timeouts, scaling with diff size).
- Answered: yes
- Out of scope: the four pass-1 report files (context only, per the brief); subscription-quota weighting, which cannot be measured without a live call; the cost of `full` mode on the new default (no measurement exists, and C12 already records it).
- Escalate: nothing new. Findings 1 and 3 both fold into the host run the research doc already owes (C9, C11).
- Decisions I made: I treated the path as cold (once per fix batch), which caps every finding at Low. I tagged the carried findings for-orchestrator-synthesis, since they already have dispositions in the rubric. I took list prices ($2/$10 per M) from the fact-check summary's reading of the bundled model table, not from the table itself.
