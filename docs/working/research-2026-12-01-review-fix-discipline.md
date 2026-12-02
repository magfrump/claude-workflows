# Research: review-fix loop fix discipline, record-finding tier, one exit rule

- **Date**: 2026-12-01
- **Brief**: `docs/working/briefs/2026-12-01-review-fix-discipline.md` (read at 1ef81488)
- **Branch**: `feat/review-fix-discipline`, dispatched at 1ef81488
- **Task status**: implementation complete; review below.

## Sources read (all at 1ef81488)

- `docs/working/research-2026-12-01-review-loop-cap-research.md`, all of it (the evidence: 76 of 97 re-review red and amber rows in the loop's own fixes and records; a narrowing fix chain in all five loops; the skill and the workflow disagree on the exit rule; a re-dispatched loop restarted its counter).
- `workflows/review-fix-loop.md`, `workflows/pr-prep.md` step 3, `skills/code-review/SKILL.md` (Step 1's loop-pass range, Stage 1's replication paragraph, the short-circuit's once-per-loop mechanic, Important Reminders), `skills/code-review/references/rubric.md` (header lines, Unified Severity Mapping).
- Decision 031 (`docs/decisions/031-review-loop-tier-and-factcheck-policy.md`), decision-log row 63, `docs/constraints.md`.

## Findings

- `skills/code-review/SKILL.md` said the loop "requires **2 consecutive clean passes**" (Stage 1), "the first of 2-clean's two clean passes" (Step 1) and "paired with the 2-consecutive-clean rule" (Important Reminders). The workflow's exit conditions never had that rule: condition 1 needs no red open and every amber fixed or acknowledged. Decision 031 C2 chose 2-clean; the workflow never adopted it.
- `test/skills/code-review-factcheck-replication.bats` pinned the 2-clean wording in Stage 1, so it had to change with the skill.
- The cap section said the counter is per loop and resets on a different branch, and said nothing of a re-dispatch on the same branch, which is how the every-pass unit restarted at "Iteration 1 of 3".

## Gotchas

- Failure-pattern grep: FP-197, FP-198 (grep of `docs/failure-patterns.md` for `first-fix`; both are a first fix that narrowed instead of removing the cause, the pattern this unit's fix discipline aims at. The cap research doc's grep also lists FP-199 to FP-201, defects its re-review loops found.)
- Failure-pattern skip: any fix commits on this branch correct this unit's own prose after review; none is a new failure class beyond FP-197's and FP-198's.
- A `Loop closed at` line starts a new loop for Step 1's review range and the short-circuit marker. The counter rule says that line does not reset the iteration counter, so the two do not read as contradicting.
- `docs/constraints.md` labels (S3) are repo-local; the workflow is installed in other repos, so its new section says "the rule's one source" without the label.

## Design notes (no choice here had 3+ viable options)

- Exit rule: the brief fixes it (the skill points to the workflow's exit conditions). The k=1 rationale sentence now attributes the across-pass resampling argument to decision 031 instead of to "the 2-clean rule".
- Counter carry: the brief fixes it (carries across dispatches on one branch). The counter belongs to the branch; another branch, a split's included, starts at zero.
- Record-finding tier: placed in the rubric's Unified Severity Mapping next to decision 031's subject-scoped fact-check red, the analogous demotion. The tell is "what would a reader do differently": a wrong tier, Status cell, count, line a script or a later pass parses, or claim about the code or a fix keeps its tier, and it applies before the immutable-history exception.
- Fix discipline: a section in `workflows/review-fix-loop.md` before the fix-drift check, linked from pr-prep step 3b in one clause; the section intro list names it.
- Rider (Fact-check runs line in the code-review skill): included, one clause in the short-circuit's once-per-loop mechanic, where the skill says a new dated file copies the marker line.
- Rider (link pr-prep 3a to the skill's Step 1): included, the pointer is now a link.
- Size: at 684c34b7, 30 added and 12 removed lines outside tests and `docs/` (rubric 8, workflow 12, skill 8, pr-prep 2 added); review fixes moved it to 38 added and 22 removed. Always-loaded context does not change: these files load on demand.

## Verification

- `test/skills/review-fix-discipline.bats` (new, 5 cases) pins the fix-discipline section, the pr-prep link, the record-finding tier sentence, the counter carry and past-cap rule, and the skill's exit-rule link with no clean-pass count. Run against the four files at 1ef81488, all five cases fail; with a clean-pass count appended to the new skill, case 5 fails.
- `scripts/confine-tests.sh --probe` exit 3, first line: `confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run.` So the touched suites ran with `scripts/run-tests.sh` plus `scripts/hermeticity-lint --root .` (pass).

## Review

Rubric: `docs/reviews/code-review-rubric-2026-12-01-feat-review-fix-discipline.md`.

- Iteration 1 (loop pass at 684c34b7, full scope): 0 red, 7 amber, 3 green. Fixed: the counter's owner (per branch), the `0R+0A` wording in the skill's short-circuit (now a link to the exit conditions; the pin also bans it), the k=1 rationale's proviso, the record list (commit messages, and lines a pass reads), and four research-doc lines. One amber (a commit message's "pins all of the above") is Accepted-immutable with an override-log row.
- Iteration 2 (loop pass over `684c34b7..eff35199`): 0 red, 6 amber, 5 green, all in the fixes, text a fix made inconsistent, or the loop's records. Two re-fired (the research doc's critic-draw sentence; the record tier's machine-read lines), and both got the deeper fix: the residual stated as no in-pass replication, and the class "a line a script or a later pass parses" in place of a list. The rubric's subject-scoped red lost its "so it is still fixed" clause, which no longer held under exit condition 2.

- Iteration 3 (final confirming pass, full branch at d9d796c5, fact-check k=3, full panel, performance skipped as out of domain): 0 red, 7 amber, 8 green. Fixed in the iteration-3 fix commit: the record tier now applies before the immutable-history exception, so the A7 row is re-tiered 🟢 (C9) and its override-log row struck (A14, the third firing of that chain); the past-cap sentence now covers a branch at its cap with no recorded decision (A19); the line-number rule covers a record's prose and the duplicate record list is gone (A18); two SKILL.md Step 1 restatements deleted (A20, C10); stale record lines (A15 to A17). That fix commit is iteration 3's own and no pass has read it; the loop exits by condition 2 at the cap, with author notes in the rubric, rather than open an iteration 4.

## For the dev cycle

- **Decision 031's fourth revisit trigger fired again** (the fix-drift check misses what the next pass finds: ten of ten runs, per the cap research doc's finding 5). `docs/decisions/` is the owner's file and this branch does not edit it; the merge entry should name it.
- **Decision 031 C2 paired k=1 with 2-clean** ("2-clean is what makes k=1 safe"). The workflow never adopted 2-clean, and after this unit no instruction states it. Decision-log row 63's k=3 final pass now supplies a replicated draw for the fact-check only; the critics, security included, are never replicated within a pass. The decision record still says 2-clean; reconciling it (an amendment or log row) is the owner's, in `docs/decisions/`.
- Falsifier for the unit (from the cap research doc): the share of re-review red and amber rows in loop-written lines and records over the next five loops, against 78%; at or above 70% means the discipline did not take.
- **The counter carry reaches auto send-backs.** A branch that used three iterations and is sent back after a merge of main now meets the cap gate before its next pass, and in an away-mode loop that gate can file an owner question (api-consistency final 2, security final 2). This branch is one: it used all three. The merge entry should name it.
