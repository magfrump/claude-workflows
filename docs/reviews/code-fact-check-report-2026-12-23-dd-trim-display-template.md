# Code Fact-Check Report

**Repository:** claude-workflows
**Commit:** 74eac093
**Replication:** k=3
**Scope:** `git diff main...HEAD` and the commit messages (last pass)
**Checked:** 2026-12-24
**Total claims checked:** 28, 28 and 27 in the three replicates, plus 3 submitted claims
**Summary:** 0 new incorrect, 1 stale and 7 mostly accurate after merging; the rest verified

Merged most-severe-wins from the replicate reports beside this file (`-r1-`, `-r2-`, `-r3-`), which hold every claim with its evidence. Only the findings are listed here. The previous pass's report is in commit 74eac093.

- G1 Stale: research doc :6 says the confirming review is next; it ran and changed five phrases of step 4. (r1, r2, r3)
- G2 Mostly accurate: research doc :181 "three places in the optional calibration section": two are there, one is in step 4's closing checklist (all); "not because of a run" is too strong, since the review cited run output as well (r3).
- G3 Mostly accurate: workflows/divergent-design.md:380 still says the effort/risk/coverage *cells* were produced by sub-agents; :215 says only the risk cell takes a rating. (all; a leftover of rubric A20)
- G4 Mostly accurate: test/skills/divergent-design/eval-criteria.md:46 "passes"/"fails" should be "can pass"/"can fail": the patterns have a length limit. (all)
- G5 Mostly accurate: research doc :153 does not say that the scratch-copy count below it was corrected after the runs. (r1, r3)
- G6 Mostly accurate: research doc :174 "The missing step trail is not the trim's doing": the runs show only that it can go missing without the trim. (r3)
- G7 Mostly accurate: override-log row and rubric C5 say about eleven places are named in the research doc; it names four. (r3)
- G8 Mostly accurate: commit 89259c63's body, "shows for every option ... what the stress test changed", overstated for two dd2 options; not editable. (all)
Escalations: none to a critic.

## Verdict stability

G1, G3, G4 and G8 were found by all three. G2's place was found by all three and its reason by r3 alone. G5 was found by r1 and r3 (r2 verified the claim and noted the edit); G6 and G7 by r3 alone.

## Submitted claims

From api-consistency, checked in one run (`code-fact-check-submitted-claims-2026-12-23-dd-trim-display-template.md`): S1 (the checks still read the recommendation line) Verified, executed. S2 (Paths B and C draw on listed fields) Verified, static. S3 (no live reference to a removed part) Mostly accurate: one generic "the scorecard row" is kept on purpose in `patterns/requesting-user-input.md:84`.
