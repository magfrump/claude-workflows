Commit: 20af4b11

# Code Fact-Check Report

**Commit:** 20af4b11
**Replication:** k=3
**Repository:** branch research/fix-drift-replay
**Scope:** full branch, `git diff 76d4b930..20af4b11` (runs/ read as evidence), and the four commit messages
**Checked:** 2026-12-15
**Total claims checked:** 24 (r1), 24 (r2), 31 (r3), clustered below
**Summary (merged, most severe wins):** 5 incorrect clusters (all on the research doc or the pass-1 record), 1 stale, 6 mostly accurate, 1 unverifiable cluster (four items), the rest verified (corrected after pass 3, which found the first version said 4 and 3)

The orchestrator's record of three opus replicates, each returned as its final message. Clusters condensed to verdict, replicate verdicts and point.

| Cluster | Location | Merged verdict | Replicate verdicts | Point |
|---|---|---|---|---|
| R4 cell partial | research doc, R4 row | Incorrect (medium) | r1=Incorrect · r2=Verified · r3=Verified | Sonnet's finding faults a different clause of the usage text; near-miss under the doc's rule |
| Sonnet total 8/25 | research doc, totals | Incorrect (medium) | r1=Incorrect · r2=Mostly accurate · r3=Verified | 7 by r1's R4 call; 9 by r2's dropped A27 row; 8 counting both |
| Dropped A27 row | research doc, A27 row | Incorrect (medium) | r1=— · r2=Incorrect · r3=— · single-replicate detection | The parser dropped Sonnet's row naming A27's places and `-`/`*` fault; 14 of 98 rows dropped in all |
| Pass-1 record claim 9 | p1 record | Incorrect (medium) | r1=Incorrect · r2=Incorrect · r3=Verified | Follows from the two above |
| "docstring's model note" | owner question | Incorrect (high) | r1=Incorrect · r2=— · r3=— · single-replicate detection | `lite-review.py`'s docstring names no model |
| f1adf7e6's split | commit message | Stale | r1=Verified · r2=Stale · r3=Verified | Superseded; the doc's note says so |
| "one or two rows" | research doc :23 | Mostly accurate | r1=Mostly · r2=Mostly · r3=Mostly | The 2026-12-02 caveat covers any gain under 5 |
| Parsed vs raw counts | research doc :20, :98 | Mostly accurate | r1=Verified · r2=Mostly · r3=Verified | 10/32/42 are parsed; replies hold 13/41/44 |
| Haiku 4.5 extras wording | research doc :98 | Mostly accurate | r1=Mostly · r2=— · r3=Mostly | About half, not most, on line numbers |
| "(scored for ...)" labels | research doc table | Mostly accurate | r1=— · r2=— · r3=Mostly | Reads opposite to the method |
| OpenRouter id form | research doc :108 | Mostly accurate | r1=Mostly · r2=Mostly · r3=Mostly | The judge default is `anthropic/claude-sonnet-5` |
| "(six)" suites | research doc :118 | Mostly accurate | r1=Verified · r2=Verified · r3=Mostly | The glob matches seven; one is report-gated |
| Probe, CLI version, tokenizer, OpenRouter slug | :10, :37-38, :125, cross-model :69 | Unverifiable | all three | No committed artifact or no egress |
| Costs, tokens, times, ratios, envelopes, key, row 92, S7, lite-review flags, tests (149), lint, FP grep, SKILL.md labels, pass-1 fixes | various | Verified | all three (executed where numeric) | Recomputed from the envelopes; tests and lint run |

## Escalations

None.

## Verdict stability

14 clusters; 7 with all reporting replicates agreeing (50%). Disagreements: R4 cell, Sonnet total, pass-1 claim 9, f1adf7e6 split, parsed counts, "(six)", Haiku 4.5 wording (one replicate silent).
