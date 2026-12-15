Commit: f6793415

# Tech-debt triage: fix-drift unverified-claim score branch (73dcbd30..f6793415)

(Returned as a message by the tech-debt-triage agent of review pass 1; saved by the orchestrator, condensed.)

The agent re-ran the whole pipeline in its scratch dir: every script reproduces its committed output byte for byte; the doc's appendix equals `appendix.md.txt`; every SAME, `cycle` and dict ID exists; every wrong row has a severity and an also-found-by value; `agree` is consistent on all 65 recorded rows. Nothing runs these scripts automatically, so no item has failure cost.

| # | Debt Item | Carrying Cost | Cost of Deferral | Fix Cost | Urgency | Recommendation |
|---|---|:---:|:---:|:---:|:---:|---|
| TD1 | Doc arithmetic outside `rates.py` (:135, :137, :139, :145) while :59 says `rates.py` computes every count | Medium | +0 after merge | under 1 hour | This fix round | Fix opportunistically |
| TD2 | "Caught by nothing else" rests on free-text `also_found_by`, so four against five is disputed (:122, :171) | Medium | +0 after merge | under 1 hour | This fix round | Fix opportunistically: add a structured `caught_elsewhere` value, print the count |
| TD3 | SAME and `cycle` groupings unvalidated; the doc's 13-row wrong-rows table is a separate grouping | Medium | +0 after merge | under 1 hour | This fix round (84/97) | Fix opportunistically: split the faulty group, assert IDs exist |
| TD4 | Headline numbers copied into 5+ doc sites (:10, :68, :166, :171, :175, "5 in 6", "one in seven") | Low | +0 after merge | a search | None | Carry; search for old values after any `rates.py` change |
| TD5 | Replay severity and also-found-by in Python dicts, no completeness check | Low | silent miscount on re-score | minutes | Option [3] or a re-score | Defer and monitor; add a guard first |
| TD6 | Appendix committed twice (doc and `appendix.md.txt`) | Low | +0 | minutes | None | Carry; regenerate both together |
| TD7 | Loop outcome in two TSVs; `agree` hand-held | Low | +0 | under 1 hour | None | Carry |
| TD8 | Hard-coded replay layout and heuristic `" | "` parser | Low | +0 | n/a | New replay | Carry |

Legibility-targets: TD1, TD2, TD4, TD6, TD7, TD8 for-author; TD3 for-orchestrator-synthesis; TD5 for-automated-gate.

Evidence (verbatim):
- TD1 :59 `- **Arithmetic.** \`rates.py\` computes every count and percentage below with python3. Its output is \`rates.txt\`.`; :139 `about 12 weeks at the recorded rate of 1.3 line-number rows a week.`
- TD2 `build-replay-table.py:23` `"H55-r4-4": "none: the sentence is unchanged on main (...)"`; R25 `rubric A4 (hook-tests) records the same correction`; :122 `So four wrong claims were found by nothing but this check: H55-r4-4, R38, R43 and R60.`
- TD3 `rates.py:72` `{"H45-r9-2", "H45-r9-5", "H55-r9-1"},     # build-loop-check.bats line cites at 6c431b84`
- TD5 `build-replay-table.py:49-50` `v, SEVERITY.get(i, "") if v == "wrong" else "", s,`

## Recommended Order

In the next fix commit: correct SAME and add the ID assertion (TD3); add `caught_elsewhere` and settle R25 (TD2); move the strict rate and line-number share into `rates.py` (TD1); re-run `rates.py` and `appendix.py`; search the doc for old values (TD4) and regenerate both appendix copies (TD6). TD5, TD7, TD8 need nothing unless option [3] is chosen.

## Goal-Alignment Note
- Success criterion (restated verbatim): "a tech-debt triage in the skill's format, returned as your final message."
- Answered: yes
- Out of scope: re-checking verdicts and naming the faulty SAME group (Stage 1 owns those); changes outside the brief's Paths.
- Escalate: nothing
- Decisions I made: treated the doc as freezing at merge (+0 deferral after merge); scored TD1–TD3 urgency by their overlap with the Stage-1 fixes.
