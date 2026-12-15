Commit: 6afd43e7

# Test Strategy: research/fix-drift-unverified-claim-score, final pass

(Returned as a message by the test-strategy agent of the final pass; saved by the orchestrator, condensed.)

**Scope:** `git diff 73dcbd30..6afd43e7`: the four scripts, `searches.sh.txt`, the committed outputs and the doc numbers resting on them. `test/` is outside Paths; every recommendation is a self-check in the run dir.

## Test Conventions and pass-1 status

Probes (scratch dir only): every output regenerates byte for byte; `COST` matches the envelopes; the cycle's 19 rows come from the 7 named commits (4/2/3/3/4/2/1) with 18 "holds"; 13 = 9 + 4; per run, the reply lines saying "unverified" equal the rows extracted; uncaught distinct wrong rows by shape match the Proposal. Pass-1 gaps: G2, G5, G6, G8 closed; G1 mostly; G3, G4, G7 closed but for one case each; G9 acknowledged.

## Untested Paths Touched by the Change (found by mutation, M1b–M8)

| Gap | What | Severity | Location | Evidence | Confidence | Legibility-target |
|---|---|---|---|---|---|---|
| G1 | No shape vocabulary for recorded rows: a typo in R43's shape made the line-number slice 14/14 with exit 0 | Medium | rates.py:89-91 | `by[r["shape"] or NOT_RECORDED].append(r)` | high | for-author |
| G2 | SAME agreement omits `caught_elsewhere`; the replay row is the representative | Low | rates.py:66 | `if len({(by_id[i]["verdict"], by_id[i]["wrong_extent"], by_id[i]["shape"]) for i in g}) != 1:` | high | for-author |
| G3 | A duplicated recorded row passes the set comparison | Low | rates.py:58 | `if {r["id"] for r in recorded_rows} != {r["id"] for r in recorded}:` | high | for-author |
| G4 | A duplicate id in `replay-verdicts.tsv` overwrites silently | Low | build-replay-table.py:46 | `verdicts[i] = (v, SHAPES[s], note)` | high | for-author |
| G5 | The keep rule's inputs (per-shape distinct rates, uncaught ids) are not printed; option [2] counts rows | Medium | doc :190; rates.py:123-125 | `14 of 15 such claims held` | high | for-author |
| G6 | An unparsed row in a layout the regex misses is silent | Low | extract-replay-rows.py:41-43 | `kept = sum(1 for x in fj["findings"] if x.get("domain") == "unverified claim")` | high | for-author |
| G7 | `agree` has no vocabulary check | Low | rates.py:100 | `agree = Counter(r["agree"] for r in recorded)` | high | for-author |
| G8 | No single regenerate-and-diff runner | Medium | run dir | the doc's step list | medium | for-orchestrator-synthesis |
| G9 | No mechanized doc-against-rates check; "at least 16 weeks" rounds 15.6 up | Low | doc :140 | `at least 16 weeks at the recorded rate` | high | for-author |
| G10 | `cycle` tested literal against literal, not tied to the 7 commits | Low | rates.py:60 | `if len(cycle) != 19 or not cycle <= {r["id"] for r in recorded}:` | high | for-author |

## Recommended Tests

Shape and agree vocabularies in `rates.py` (G1 high, G7 low); `caught_elsewhere` in the SAME check (G2); duplicate-id checks (G3, G4); print the keep rule's inputs and fix option [2] (G5); assert the raw-line count in extraction (G6); a `check.sh.txt` regenerate-and-diff runner (G8); tie `cycle` to its commits (G10).

## What NOT to Test

A bats suite under `test/`; a full doc parser; the per-row judgments; the 24 no-finding runs; `COST` and the dates; `appendix.py` cosmetics.

## Summary

ce9b6914 closes most of pass 1's gaps and every current number holds. The highest-value remaining check is a shape vocabulary (G1), then printing the keep rule's inputs (G5), the SAME `caught_elsewhere` check (G2) and a runner (G8). None changes a current number or the recommendation.

## Goal-Alignment Note
- Success criterion (restated verbatim): "a test-strategy report in the skill's format (named gaps G1, G2...), returned as your final message."
- Answered: yes
- Out of scope: bats tests; re-scoring; f6793415's message.
- Escalate: nothing
- Decisions I made: judged gaps by mutating copies; rated G1 high because a silent mutation flips the slice option [2] rests on.
