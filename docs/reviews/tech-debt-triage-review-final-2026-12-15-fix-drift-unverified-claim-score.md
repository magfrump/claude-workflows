Commit: 6afd43e7

# Tech-debt triage (final pass): fix-drift unverified-claim score, 73dcbd30..6afd43e7

(Returned as a message by the tech-debt-triage agent of the final pass; saved by the orchestrator, condensed.)

The agent re-ran the pipeline: all four outputs byte-identical; the doc's appendix matches `appendix.md.txt`; `searches.sh.txt` reproduces 80; `COST` matches the envelopes' means.

## Status of pass 1's items

| Pass-1 item | Status after ce9b6914 |
|---|---|
| TD1 doc arithmetic outside `rates.py` | Mostly closed; some hand counts remain under :60's "every" (N1) |
| TD2 uncaught count in free text | Closed (`caught_elsewhere`, checked, printed "5 of 13") |
| TD3 SAME groups unvalidated | Closed; one small gap (N2) |
| TD4 headline numbers in 5+ sites | Open, carried; all agree with `rates.txt` |
| TD5 replay dicts unchecked | Closed |
| TD6 appendix twice | Open, carried; identical |
| TD7 loop outcome twice; `agree` by hand | Open, carried (N3) |
| TD8 hard-coded replay layout | Open; part of N4 |

## Triage Summary

| # | Debt Item | Carrying Cost | Cost of Deferral | Failure Cost | Fix Cost | Urgency | Recommendation |
|---|---|:---:|:---:|:---:|:---:|:---:|---|
| N1 | Hand counts (19/65, 61 runs, 13 groups, 9 "~", option [2]'s 14/15) under :60's "computes every …"; "~" marks two sets in A2; option [2] counts rows | Low | +0 | | Minutes | None | Fix opportunistically |
| N2 | SAME agreement check at `rates.py:66` leaves out `caught_elsewhere`; the distinct row is the first in file order | Low | +0 | | Minutes | Re-score | Fix opportunistically |
| N3 | Loop outcome in two TSVs; `agree` by hand | Low | +0 | | < 1 hour | None | Carry intentionally |
| N4 | Snapshot constants (appendix heading counts, `COST`, dates, 10 runs, `cycle`) | Low | +0; ~1 hour at a re-score | | < 1 hour | Option [3] | Defer and monitor: a re-score brief copies the scripts to a new dated run dir |
| N5 | The doc's 13-row wrong-claims table is a hand-held copy | Low | +0 | | ~1 hour | None | Carry intentionally |

Legibility-targets: N1, N3, N4, N5 for-author; N2 for-automated-gate. All Confidence high.

Evidence (verbatim): `rates.py:66` `if len({(by_id[i]["verdict"], by_id[i]["wrong_extent"], by_id[i]["shape"]) for i in g}) != 1:`; doc :190 `14 of 15 such claims held`.

For orchestrator synthesis: the brief's Status line still reads `open`; the final change sets it to done.

## Goal-Alignment Note
- Success criterion (restated verbatim): "a tech-debt triage in the skill's format, returned as your final message."
- Answered: yes
- Out of scope: verdict re-checks; f6793415's message; anything outside Paths.
- Escalate: nothing
- Decisions I made: treated the doc and scripts as a snapshot frozen at merge; rated N2 fix-opportunistically because the keep rule's number rests on it.
