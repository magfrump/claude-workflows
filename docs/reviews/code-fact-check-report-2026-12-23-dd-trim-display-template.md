# Code Fact-Check Report

**Repository:** claude-workflows
**Commit:** 768c3193
**Replication:** k=3
**Scope:** `git diff main...HEAD` and the commit messages
**Checked:** 2026-12-24
**Total claims checked:** 27, 27 and 25 in the three replicates
**Summary:** 4 incorrect and 7 mostly accurate after merging; the rest verified

Merged most-severe-wins from the replicate reports beside this file (`-r1-`, `-r2-`, `-r3-`), which hold every claim with its evidence. Only the findings are listed here, in the numbering the rubric uses. The final pass replaces this file.

Incorrect (all doc-only)
- F1 docs/reviews/self-eval-divergent-design.md:63 (and its question at :66), repeated in the research doc :190: "nothing committed shows [the matrix-analysis calibration section] has been used". docs/working/dd-015-step4-isolation-mechanism.md:175-177 and two archived DD docs record a use. (r1, r2)
- F2 research doc :166, old run 1 "no, recommended only": its block shows one hypothesis, but its printed working doc gives the other three. (r1, r2, r3)
- F3 research doc :125 "The old reports are of ... workflow text of 716971cc": they were made on f9aeebed's text, which differs in 5 added and 8 removed lines outside the display section. (r3)
- F4 commit 064f4614 note, "one surviving option per fixture": already accepted, not editable.
Mostly accurate
- F5 self-eval :17 "one of three on the old" lacks "under the same CLI". (r1, r2)
- F6 research doc :139 old reports did give stress-test changes for other options in dd3's working doc; new dd2's [7] and [6] name a move without what it changed. (r3)
- F7 research doc :140 effort for two survivors is also in the answer body. (all)
- F8 research doc :143, :174: the instructions for the step trail are the same, wording around them changed. (r1, r2)
- F9 research doc :155: six scratch copies, not two. (all)
- F10 research doc :179: "new run 1" is first by label; new run 2 started first. (r2)
- F11 workflows/divergent-design.md:218 and :380 say the per-criterion ratings go back into the matrix; :215 says only the risk rating does. (r2, r3)
Escalations: none addressed to a critic.
Verified with a caveat: the filled example names one stress-test move each for [2] and [7], while the text above asks for 2-4 moves applied; the "every field a later step reads is on the list" check does not establish that a model follows it.

## Verdict stability

Replicates disagreed on eight findings: F1 (r3 verified the file count, not the conclusion), F3 (r3 alone), F5 (r3 verified), F6 (r3 alone), F8 (r3 verified), F10 (r2 alone), F11 (r1 verified) and nothing else of substance. F2, F4, F7 and F9 were found by all three.
