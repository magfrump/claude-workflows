# Research: every text a review loop reads leaves its end to the exit conditions

- **Goal**: Make every text a review loop reads about when to stop point to the exit conditions in `workflows/review-fix-loop.md`.
- **Problem framing**: The exit rule changed at cde93201 and texts that say "merge" or "clean" were left behind. Considered and discarded: "the next-action verdicts are wrong"; they are right for a review outside a loop, so they stay.
- **Project state**: this branch delivers wording and its test pins · follows the one-clean-pass change · not blocked (cite: docs/working/briefs/2026-12-23-review-loop-exit-texts.md)
- **Task status**: complete (built and reviewed; waits for the owner to merge, since the policy in the brief is review)

## What exists

| Place | What it said | Now |
|---|---|---|
| `skills/code-review/references/chat-synthesis.md`, next-action rule 5 | "merge" with no red and at most two open ambers [observed] | a paragraph under it: inside a review-fix loop the line is still printed, but the loop's exit conditions decide what follows rule 4 or 5 |
| `scripts/build-loop.sh`, `loop_prompt` | ready "once the review-fix loop is clean" [observed] | ready once the loop has ended on one of the exit conditions in `workflows/review-fix-loop.md` |
| `workflows/parallel-worktrees.md`, step 4, item 2 | "An item that converges merges" [observed] | "An item whose loop has ended merges", with a link to the exit conditions |

## Invariants

- The five next-action values, the rules that pick them and the worked examples do not change. The diff shows it [observed]; the tests in `test/skills/code-review-assurance-contract.bats` hold only rules 4 and 5 and rule 1's skip-note case.
- No code path in `scripts/build-loop.sh` changes: the diff is one line inside the prompt's heredoc [observed].
- The exit conditions are stated only in `workflows/review-fix-loop.md` (S3 in `docs/constraints.md`: one source of truth per rule).

## Prior art

Rule 2 of the same ladder already hands later loop passes to the loop's size re-check, by name. cde93201 replaced restated exits with links to the exit conditions. The three edits here do the same.

## Gotchas

- Failure-pattern grep: FP-085, FP-093 (the two that bear on this work, of those that `instruction-drift|review-fix-loop|exit.rule|contradict` returns)
  - FP-093: three instruction texts contradicted one rule. The same fault as here, so each text points to the one that owns the rule.
  - FP-085: a rule about one case was read as permission for less in another. "Merge" for a review outside a loop could be read that way by a loop.
- Failure-pattern skip: this is FP-093's cause and fix again (a rule changed and texts that repeated it did not), so a new entry would add nothing to search for.

## Plan

1. Add one sentence under rule 5, reword the prompt line, and reword the batch workflow's line.
2. Pin each in the test file that covers its neighbours, and check that each pin fails on the old wording.
3. Rollback: revert the merge commit.

Choices with fewer than three viable options:

- The sentence sits directly under rule 5, the rule that says "merge", where the note both rules share already is. It covers rule 4 too: on a loop's last pass "re-review" is as wrong as "merge" is earlier.
- The prompt names the workflow file by its repo path, as its review line names the rubric file.

## The search

Searched `skills/`, `workflows/`, `guides/` and `scripts/` (tracked files, without eval output and JSON), once line by line and once with line breaks collapsed. The patterns were: a loop, review, pass, branch, unit or item that "is clean", "is green" or "is done"; "until/once/when clean, green, converged, approved"; "converges"; red, amber, Must Fix or Must Address near "resolved", "fixed", "remain" or "addressed"; "re-review until"; "clean pass"; "exit the loop" and its variants; "next action: merge".

Read and left as they are:

- `workflows/pr-prep.md` step 1a, "merges once green", and the heading "Merge when green" in `workflows/parallel-worktrees.md`: read as naming the test gate, which still applies after the loop. Step 1a does not define the word itself.
- `workflows/pr-prep.md` step 3d, "the one you run to *confirm* the branch is clean": what the pass is for, not when the loop ends.
- `skills/code-review/references/rubric.md`, "To pass review": the rubric's status, not a loop's end. The file's status-line rules already name exit 2.
- `workflows/parallel-worktrees.md`, front matter, "as soon as it passes", and `skills/code-review/SKILL.md`, "declare the branch clean", "the terminal clean check" and "the final, otherwise-clean pass": summaries, not exit rules.
- `guides/`: the texts that name a loop's end link to the exit conditions.

## Tests and checks

- `scripts/confine-tests.sh --probe` exits 3; its first line is "confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run." So the suites run unconfined, through `scripts/run-tests.sh`, with the hermeticity lint.
- `scripts/run-tests.sh` on `review-fix-discipline`, `build-loop-dispatch`, `code-review-assurance-contract` and `code-fact-check-format`: 73 ok, exit 0. `code-review-format` was asked for too, but the runner lists it as NOT RUN, because this checkout has no generated reports for the code-review skill. `scripts/hermeticity-lint --root .`: exit 0.
- Each new pin fails with its own old wording put back.
- pr-prep's fallback pre-mortem (step 1c) does not fire: its check looks for any `docs/working/pre-mortem-*.md`, and two from other work exist. On its merits it is not needed either: the change is a few lines of wording and their test pins, and most of the diff is review records.
- `/self-eval` (pr-prep step 3a, for changed skills and workflows) was not run: two sentences changed, which its whole-file scores would not show. The review passes read both sentences.

## For the dev cycle

1. **`global-instructions/CLAUDE.md` still gives the old rule in three places.** Row 9 of the workflow table: "re-review until clean". "Batch fan-out", step 4: "merges as soon as it is clean". "How workflows compose", first bullet: "merges when clean". It is outside the four directories the brief names, and it is the owner's always-loaded file, so it was not edited. Suggested: "re-review until the loop ends" and "merges as soon as its loop has ended". This is a wording change.
2. **`Loop closed at` is tied to a clean confirming pass, and "clean" is not defined for exits 2 and 3** (`skills/code-review/SKILL.md` step 1 and `skills/code-review/references/rubric.md`). A loop that ends on exit 2 (ships with known issues) or exit 3 (last pass's findings fixed) is over too, but nothing tells it to write the line. Several rubrics from before the rule change have the line on a conditional pass, for example `docs/reviews/code-review-rubric-2026-12-22-fix-refused-range-line-conflict.md`, `docs/reviews/code-review-rubric-2026-12-06-removal-stale-comments.md` and `docs/reviews/code-review-rubric-2026-12-15-critic-report-names.md`, so practice has been looser than the text; a brief should start from them. Without the line, two things follow: a later loop pass reviews only what changed since the last stamp, which after exit 3 usefully covers the fixes no pass read; and the block in `workflows/review-fix-loop.md` that lets a sent-back branch skip the cap decision refuses, because it needs the line. This changes what a pass reviews, so it needs its own brief.
3. **The ready marker's line names the exit conditions, not the cap gate.** `workflows/pr-prep.md`'s checklist also lets a loop end on the cap gate's written decision (the gate is what a loop meets when its third pass satisfies no exit). The brief asked for the exit conditions only. A `Split` or owner-waived row is closed, so exit 2 then normally holds, but a loop could read the line more strictly and stop with a blocked marker. Suggested, if that is ever seen: "or on the cap gate's `split`". Never the bare "cap gate's decision": `abandon` must not give ready. The merge line in `workflows/parallel-worktrees.md` step 4 item 2 leaves the gate out in the same way, so change both together.
4. **`skills/dev-cycle/SKILL.md` needs no change for this rule.** Its uses of "clean" are about worktrees and the rubric reader's `clean` line.

## Files read

Last verified: 2026-12-23

`workflows/review-fix-loop.md`, `workflows/pr-prep.md`, `workflows/parallel-worktrees.md`, `workflows/research-plan-implement.md`, `skills/code-review/SKILL.md`, `skills/code-review/references/chat-synthesis.md`, `skills/code-review/references/rubric.md`, `scripts/build-loop.sh`, `test/skills/review-fix-discipline.bats`, `test/skills/code-review-assurance-contract.bats`, `test/scripts/build-loop-dispatch.bats`, `docs/working/research-2026-12-23-one-clean-pass-ends-loop.md`, `docs/failure-patterns.md`.
