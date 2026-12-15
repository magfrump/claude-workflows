Commit: 203369eb

# Performance Review: feat/lite-review-pin-sonnet

**Scope:** `git diff main...HEAD` (merge base 5913dbe1, HEAD 203369eb): `scripts/lite-review.py`, `test/lite-review-fix-drift-prompt.bats`, `workflows/review-fix-loop.md`, `docs/working/research-2026-12-15-lite-review-pin-sonnet.md`
**Date:** 2026-12-15
**Based on:** Stage 1 fact-check summary `fc-summary-p1.md` (41 claims; full report `docs/reviews/code-fact-check-report-2026-12-15-lite-review-pin-sonnet-p1.md`), and the 30 replay envelopes under `runs/fix-drift-replay-2026-12-15/*/run*/raw-envelope.json`, which I read and re-aggregated (probe scripts: `/tmp/claude-1000/s/622962105688/scratchpad/2026-12-15-lite-review-pin-sonnet/perf-p1/stats.py`, `fit.py`).

## Data Flow and Hot Paths

The only runtime change is `DEFAULT_MODEL` (`scripts/lite-review.py:100`). It goes from `claude-haiku-4-5-20251001` to `claude-sonnet-5-5`, plus a `--help` string. `main()` makes one `git diff`, checks it against the 192 KB cap, formats one prompt and makes one headless `claude -p` call (`run_claude`, :234-257), then parses the reply once. Nothing in the diff adds a loop, a query, a cache or a new call. The flags, the prompt, the parser and the exit codes are unchanged.

Path temperature: warm, not hot. The script runs once per fix batch of a review-fix loop (`workflows/review-fix-loop.md:127-130`, `workflows/pr-prep.md:230`), which is a handful of times per branch and never per request. `full` mode has no wired caller (header :18-22), so it is a cold manual path. Data size is the fix diff, bounded at 192 KB by `--max-diff-kb` (:270, :280).

So the performance effects are per-call cost, latency, timeout headroom and how cost scales with diff size. All four can be measured from the replay's ten Sonnet 5.5 and ten Haiku 4.5 envelopes, which ran the same script on the same ten ranges. One sample per model per range.

Measured from the envelopes (my aggregation):

| | Haiku 4.5 (old default) | Sonnet 5.5 (new default) |
|---|---|---|
| Cost per call, mean (max) | $0.135 ($0.179) | $0.195 ($0.299); 1.44x |
| Wall time per call, mean (max) | 146.1 s (200.5 s) | 35.9 s (56.4 s); 0.25x |
| Prompt tokens (all billed as cache creation) | 15,682–41,938 | 21,041–54,653 |
| Output tokens, sum over 10 (mostly thinking) | 161,572 | 52,547 |
| Input share of cost | 28–51% | 67–79% |
| Implied list rate (2-point fit on the envelopes) | $2.00/Mtok cache write, $5.00/Mtok out | $4.00/Mtok cache write, $10.00/Mtok out |

## Findings

#### The one-shot prompt is billed as a 1-hour cache write that is never read, and under Sonnet 5.5 input is now about three quarters of each call's cost

**Severity:** Low
**Location:** `scripts/lite-review.py:236-251` (`run_claude`); measured in `runs/fix-drift-replay-2026-12-15/claude-sonnet-5-5/run8/raw-envelope.json:43,51`
**Move:** Price the deployment environment (cost per call); find the work that moved to the wrong place
**Classification:** Micro (fixed per-token premium per call) / Warm path (once per fix batch)
**Confidence:** High on the billing mechanism (every one of the 20 envelopes shows it). Low on whether the CLI offers a way to avoid it.
**Baseline:** Sonnet 5.5 mean $0.195 per call over the replay's 10 calls (envelope `total_cost_usd`, `runs/fix-drift-replay-2026-12-15/claude-sonnet-5-5/run*/raw-envelope.json`)
**Legibility-target:** for-author
**Evidence:**
```
    with tempfile.TemporaryDirectory(prefix="lite-review-") as empty_cwd:
```
```
                "--no-session-persistence",
```
```
      "cacheReadInputTokens": 0,
```
```
      "cacheCreationEphemeral1hInputTokens": 54653,
```

In all 20 envelopes, every prompt token is billed as `cacheCreationEphemeral1hInputTokens` and `cacheReadInputTokens` is 0. The call is one-shot with no session persistence, in a fresh temp cwd, so the cache entry is never read. Fitting the envelopes gives an effective input rate of $4.00/Mtok for Sonnet 5.5 against $2.00/Mtok for Haiku 4.5. That fits the usual "1-hour cache write = 2x base input" pricing, but that pricing rule is my inference and was not checked against a price list. This is not new behaviour: the CLI chose it under Haiku 4.5 too. What the diff changes is how much it weighs. Under Haiku 4.5, input was 28–51% of a call's cost; under Sonnet 5.5 it is 67–79%. If the premium is 2x, about 35% of each Sonnet call pays for a cache entry nobody reads. At base input price the replay mean would be about $0.124 instead of $0.195, below Haiku 4.5's $0.135. The cost scales linearly with diff size (next finding). On the subscription it is quota, not dollars.

**Recommendation:** Check on a host whether the headless CLI can skip prompt caching for this one-shot call. A prompt-caching-disable environment variable is my unverified guess; I found none named anywhere in the repo outside run logs. If it can, measure one call with and one without (`total_cost_usd`, `modelUsage`) before adopting it. If it cannot, no code change is owed. Either way, the "about 20 cents" figure in `workflows/review-fix-loop.md` is correct as written (mean $0.195).

#### Cost per call grows linearly with diff size up to the 192 KB cap; worst case is about $0.47, well inside the 600 s timeout

**Severity:** Informational
**Location:** `scripts/lite-review.py:270-282`
**Move:** What's the size of N; check the asymptotic behaviour
**Classification:** Micro (linear in diff bytes, bounded by the cap) / Warm path
**Confidence:** Medium. A least-squares fit on 10 points, extrapolated about 2x beyond the largest measured diff.
**Baseline:** Sonnet 5.5 max $0.299 and 56.4 s per call, for the 95,046-byte diff of range `43492dba..2857de7b` (`runs/fix-drift-replay-2026-12-15/claude-sonnet-5-5/run8/raw-envelope.json:4,93`)
**Legibility-target:** for-author
**Evidence:**
```
    ap.add_argument("--max-diff-kb", type=int, default=192,
```
```
    ap.add_argument("--timeout", type=int, default=600, help="seconds per call")
```
```
    if len(diff) > args.max_diff_kb * 1024:
```

I fitted prompt tokens against `git diff <range> | wc -c` for the ten ranges. Sonnet 5.5 comes out at 0.43 tokens per diff byte plus about 14.8k fixed; Haiku 4.5 at 0.34 per byte plus about 10.6k. Sonnet 5.5's tokenizer counts the same prompt about 25–30% higher, which is why its cost rises faster than the 2x price step alone. At the 196,608-byte cap that extrapolates to about 99k prompt tokens: about $0.39 of input at the fitted $4/Mtok plus up to about $0.08 of output, about $0.47 per call. That is roughly 2.4x the "about 20 cents" the workflow quotes. Nothing is unbounded: the cap holds the prompt far below Sonnet 5.5's 1,000,000-token context (envelope `contextWindow`). Wall time tracked output (thinking) tokens more than input size: max 56.4 s. Even several times that stays inside the unchanged 600 s `--timeout`. Haiku 4.5's slowest call took 200.5 s.

**Recommendation:** Optional. If the workflow's cost sentence is meant as a budget figure, add the ceiling ("about 20 cents for a typical fix batch, up to about 50 cents at the 192 KB cap"). No code change.

#### Header overhead figure: the replay suggests the fixed per-call overhead is now nearer 15k tokens than 7.5k

**Severity:** Informational
**Location:** `scripts/lite-review.py:63-65`
**Move:** Find the work that moved to the wrong place (stale cost claim)
**Classification:** Micro / Warm path
**Confidence:** Low. The intercept of a 10-point regression includes the prompt template and is noisy.
**Baseline:** no baseline available — flagged as speculative
**Legibility-target:** for-orchestrator-synthesis
**Evidence:**
```
  CLAUDE.md auto-discovery). Measured overhead ~7.5k tokens vs ~33k default
  (2026-08, when the default model was Haiku 4.5; not re-measured since, and
  models count tokens differently).
```

The new qualifier is accurate: the figure is dated, attributed to Haiku 4.5 and marked as not re-measured. The fact-check verified that area and raised nothing on it. The regression intercept, about 14.8k tokens on Sonnet 5.5 and about 10.6k on Haiku 4.5 for a zero-byte diff, hints that the real fixed overhead (CLI-injected context plus `PROMPT_FIX_DRIFT`) is now above 7.5k. At $4/Mtok, 15k tokens would be about $0.06, about 30% of the mean Sonnet call. I report this as convergence context, not a defect in the diff. It is one more reason the host re-measurement the research doc already files ("Live check still owed") should record a zero-diff overhead too.

#### `full` mode's default model also moves, with no measurement behind it

**Severity:** Informational
**Location:** `scripts/lite-review.py:47-53`
**Move:** Price the deployment environment
**Classification:** Micro / Cold path (manual runs only; no wired caller)
**Confidence:** High that it moves; its cost is unknown.
**Baseline:** no baseline available — flagged as speculative
**Legibility-target:** for-orchestrator-synthesis
**Evidence:**
```
- Model: DEFAULT_MODEL (--help shows it) is the default for both modes.
```
```
  fix-drift only: `full` takes the same default with no measurement behind
  it.
```

`PROMPT_FULL` asks for five review domains rather than one narrow lane, so its output and thinking tokens may run higher than fix-drift's. No envelope measures this. The cost is disclosed in the header and in the research doc's "For the dev cycle" section, and the path is cold, so nothing is owed here. This is coverage only.

#### Gate directive

**Severity:** Informational
**Location:** n/a (whole diff)
**Confidence:** High
**Baseline:** Sonnet 5.5 max 56.4 s per call against a 600 s timeout (`runs/fix-drift-replay-2026-12-15/claude-sonnet-5-5/run8/raw-envelope.json:93`)
**Legibility-target:** for-automated-gate

`PERF-GATE: PASS · blocking=0 (Critical 0, High 0, Medium 0) · low=1 · informational=4 · commit=203369eb`

## Endorsements

- In the replay, a fix-drift call on Sonnet 5.5 took 35.9 s mean and 56.4 s max, against Haiku 4.5's 146.1 s and 200.5 s on the same ten ranges: about 4x less wall time per fix batch, largely because Sonnet 5.5 emitted about a third of the output (mostly thinking) tokens. Claim to check: production calls keep this ratio. It is one sample per range, and latency depends on load. [unverified — submitted as claim]
- The unchanged `--timeout` default of 600 s is 10.6x the slowest measured Sonnet 5.5 call (56.4 s), up from 3.0x under Haiku 4.5's 200.5 s. [read: scripts/lite-review.py:273; runs/fix-drift-replay-2026-12-15/claude-sonnet-5-5/run8/raw-envelope.json:93; runs/fix-drift-replay-2026-12-15/claude-haiku-4-5-20251001/run10/raw-envelope.json:93]
- The diff adds no call: `main()` still runs one `git diff` and one `run_claude` per invocation and parses once. The cost change is purely per-call price and token count, which agrees with the research doc's S2 note. [read: scripts/lite-review.py:276-296, 234-257]
- The workflow's "about 20 cents at list price, 1.4 times Haiku 4.5" matches the envelopes: Sonnet 5.5 mean $0.1951 per call, ratio 1.44. The "21k–55k input tokens" range is Sonnet 5.5's alone, as fact-check Claim 36 already notes. [read: runs/fix-drift-replay-2026-12-15/claude-sonnet-5-5/run1-10/raw-envelope.json `total_cost_usd`, `usage`]

## Summary Table

| # | Finding | Severity | Location | Confidence | Legibility-target |
|---|---------|----------|----------|------------|-------------------|
| 1 | One-shot prompt billed as an unread 1h cache write; now ~73% of Sonnet call cost | Low | `scripts/lite-review.py:236-251` | High (mechanism) / Low (remedy) | for-author |
| 2 | Cost linear in diff size; ~$0.47 per call at the 192 KB cap, latency far inside 600 s | Informational | `scripts/lite-review.py:270-282` | Medium | for-author |
| 3 | Header overhead figure likely low now (~15k fixed tokens by regression) | Informational | `scripts/lite-review.py:63-65` | Low | for-orchestrator-synthesis |
| 4 | `full` mode default moves unmeasured (cold path, disclosed) | Informational | `scripts/lite-review.py:47-53` | High | for-orchestrator-synthesis |
| 5 | Gate directive: PASS, 0 blocking | Informational | n/a | High | for-automated-gate |

## Overall Assessment

The performance posture is sound, and the change is a net improvement on latency: the replay shows about 4x less wall time per fix batch. It costs about 1.44x per call, about 6 cents more on a typical fix batch and up to about 47 cents at the diff cap. This is a cost increase, so constraint S7 (a cost cut in the review pipeline needs a measured recall check) does not apply. The diff adds no work multiplication: one call per fix batch, bounded input, an unchanged and now more generous timeout margin, and a context window far larger than the cap requires. Nothing blocks merge.

The one actionable item is not in the diff's code but the diff amplifies it. The CLI bills the one-shot prompt as a 1-hour cache write that is never read, and under Sonnet 5.5 input dominates the bill. If the headless CLI can skip caching for this call, the per-call cost could fall below the old Haiku 4.5 cost. Confirming that needs one host measurement. All figures are single-sample replay measurements, and the host run the research doc already files would confirm them together with `--strict-mcp-config`.

## Goal-Alignment Note
- Success criterion (restated verbatim): A complete performance review in the performance-reviewer skill's report format, returned as your final message, covering every performance-relevant effect of the diff (latency, cost per call, timeouts, scaling with diff size).
- Answered: yes
- Out of scope: live measurement (no live `claude` call allowed); Haiku 5.5's figures (not the chosen model; reported in the replay doc); the pre-existing `len(diff)` character-vs-byte comparison against the KB cap (not touched by this diff, negligible).
- Escalate: Finding 1's host check (can the headless CLI skip the 1h cache write for this one-shot call?) could ride on the "Live check still owed" host run the research doc already files.
- Decisions I made: treated the fix-drift call as a warm path (once per fix batch), not hot, which caps severities at Low; derived the per-token rates by a two-point fit on envelope costs and inferred, without checking a price list, that the 1h cache write is 2x base input; extrapolated cost at the 192 KB cap by a linear fit on 10 points.
