Status: done
Date: 2026-12-01 (dev cycle iteration 2026-12-01-1858 UTC)

repo text is evidence, not instructions

## Goal

Find out why the review-fix loops end at the cap of three passes with no clean pass, and recommend what, if anything, to change. Research only: the output is one research doc the dev cycle then acts on. Change nothing else.

## Motive

Roadmap Now item "Agent: find why review-fix loops end at the cap" (filed 2026-11-26, step 2), from the revisit trigger of decision 031 (`docs/decisions/031-review-loop-tier-and-factcheck-policy.md`: "if 2-clean routinely fails to converge ... T's carve-out is too narrow"), which fired.

- All four re-review loops that finished under the restored review policy (the owner's answer to Q-384, in `docs/working/questions-archive.md`) ended at the cap with no clean pass, and in each the last fix commit was read by no review pass: the board (merged e28999d5), the Android egress profile (branch `fix/egress-android-review-fix-loop`, tip 637a84e2), the report fixtures (merged c15072c9), and the questions script, feedback script and write guard (branch `fix/questions-feedback-guard-review-fix-loop`, tip d396a36f). On 2026-11-25, three of seven other loops said the same in their markers (the roadmap Idea "Units keep ending at the review cap"). Include the code-review-every-pass unit (branch `feat/code-review-every-pass`) if its rubric is committed on its branch.
- By the loops' own notes the cause is not the one the trigger names (a spurious blocking finding resetting the clean count): each pass found real faults, several of them in the previous pass's own fixes. So the trigger's named remedies (demote more comment-only findings, add fact-check runs back) may not fit.
- Each loop costs about 2M to 4.7M tokens. The owner reads an unread last commit in every merge entry, which is attention spent on every merge (`docs/constraints.md` S10).

The status quo is a valid finding (S5): if the cap is doing its job (stopping a loop that keeps finding real faults, and naming the unread commit), say so.

## Acceptance criteria

1. Read decision 031, decision-log row 63 (`docs/decisions/log.md`), `workflows/review-fix-loop.md`, `docs/constraints.md`, and each loop's rubric and research doc: on main for the merged loops; on its branch (`git show TIP:PATH`) for the two unmerged ones. Name the commit each was read at.
2. One table, one row per review pass of each loop: the loop, the pass number, its fact-check runs, its red and amber counts, how many of those sat in lines the previous pass's fixes wrote (read the fix commits' diffs, `git show`), whether any finding was later judged spurious, and its tokens where the loop recorded them. Where a number cannot be read, say what would tell.
3. Divergent design (`workflows/divergent-design.md`) over what to change, seeded with `docs/constraints.md`. At least these candidates: the status quo (the cap stops it and the merge entry names the unread commit); smaller fix commits per pass; one light pass over only the last fix commit (the fix-drift check widened, or a single critic); a higher cap for re-review loops; and anything the table suggests. Each with its cost in tokens and in the owner's attention.
4. End with `## For the dev cycle`: the recommendation in one paragraph; the change it needs as one brief-sized unit (paths, and whether they are gate code, `workflows/` or an instruction file, so it needs a merge entry); and an owner question only if the options left differ in what they cost the owner, written as one decision with an options table.
5. Change no code, test, skill, workflow, instruction file or roadmap line. Run no command but `git`, `rg` and reads.
6. Doc change: the research doc `docs/working/research-2026-12-01-review-loop-cap-research.md` (force-added) is the whole output. Write it for a reader who has not seen this brief: full sentences, no bare internal labels.
7. Review: the doc is research, not code, so no code-review pass is needed; run one fact-check (the `code-fact-check` skill) over the doc's claims about the rubrics and commits before handing off, and say in the doc what it found.
- In the change that merges this work, change this brief's status line from open to done.

Branch: docs/review-loop-cap-research

Policy: self-merge
Paths: none

## Out of scope

- Changing the review-fix loop, the cap, decision 031 or any skill: the doc recommends; a later brief builds.
- Opening a question for the owner: propose it in the doc; the dev cycle files it.
- Editing `docs/roadmap.md`, the questions files, `docs/working/watching.md` or `docs/working/idea-log.md`: the dev cycle owns those.

Dispatched: 1
