Commit: 679c64bd

# Code Fact-Check Report

**Commit:** 679c64bd
**Replication:** k=3
**Repository:** branch research/fix-drift-replay
**Scope:** full branch, `git diff 76d4b930..679c64bd` (runs/ read as evidence), and the six commit messages
**Checked:** 2026-12-15
**Total claims checked:** 34 (r1), 30 (r2), 30 (r3), clustered below
**Summary (merged, most severe wins):** 3 Incorrect clusters (doc and record wording), 1 Stale, 5 Mostly accurate, 1 Unverifiable cluster, the rest verified; no behavioural claim wrong

The orchestrator's record of three opus replicates, each returned as its final message. Every number, cell and total was recomputed by all three from the committed envelopes (two ran `parse_findings` from `scripts/lite-review.py` on every reply); the tests (149 of 149) and the lint (140 files) were re-run by all three.

| Cluster | Location | Merged verdict | Replicate verdicts | Point |
|---|---|---|---|---|
| R4 rescore leftovers | research doc :49, :137, :162 | Incorrect (high) | r1=Stale · r2=Incorrect · r3=Incorrect | The partial list, Prior failures and a cycle item still had R4 as partial or Sonnet at 8 |
| Rubric A8 "Fixed" | rubric A8 | Incorrect (high) | r1=Mostly · r2=Mostly · r3=Incorrect | Follows from the row above |
| p2 summary counts | p2 record :11 | Incorrect (medium) | r1=Mostly · r2=Incorrect · r3=Incorrect | Said 4 incorrect, 3 unverifiable; table has 5 and 1 cluster |
| f1adf7e6, 20af4b11 splits | commit messages | Stale | r1=Verified · r2=Verified · r3=Stale | Superseded; the doc's note says so |
| Dropped-row causes ("most") | research doc :99 | Mostly accurate | r1=Verified (noted) · r2=Mostly · r3=Mostly | About half; row labels and a missing field are the rest |
| H2 paraphrase | research doc :159 | Mostly accurate | r1=— · r2=— · r3=Mostly · single-replicate detection | Left out H2's pre-step carve-out |
| "docstring names no model" | research doc :155 | Mostly accurate | r1=Verified (noted) · r2=Mostly · r3=Verified (noted) | Names no model id; mentions "a Sonnet pass" |
| C7 "420 KB" | rubric C7 | Mostly accurate | r1=Mostly · r2=— · r3=— · single-replicate detection | Disk usage; files total about 297 KB |
| "checked by the final pass" | research doc :101 | Mostly accurate | r1=Verified (noted) · r2=Unverifiable (attribution) · r3=Verified | Substance verified by all three; attribution had no record |
| Probe, CLI version, cache date, tokenizer, OpenRouter slug | :10, :37-38, :132, cross-model :69 | Unverifiable | all three | No committed artifact or no egress |
| Cells, totals 0/2/7, R4 near-miss, 14 dropped rows, run-9 NONE, A27 partial (8/25), costs, tokens, times, ratios, envelopes, key, row 92, S7, flags, labels, id form, tests, lint, FP grep | various | Verified | all three | Recomputed or re-read |

## Escalations

None.

## Verdict stability

11 clusters; 2 with all reporting replicates agreeing on the same verdict (18%), counting single-replicate clusters as not agreeing. Most disagreements are Stale against Incorrect, or Mostly against Verified-with-a-note, on the same defect; no replicate disputed another's evidence.
