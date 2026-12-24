# Research: every text a review loop reads leaves its end to the exit conditions

- **Goal**: Make every text a review loop reads about when to stop point to the exit conditions in `workflows/review-fix-loop.md`.
- **Problem framing**: The exit rule changed at cde93201 and texts that say "merge" or "clean" were left behind. Considered and discarded: "the next-action verdicts are wrong"; they are right for a review outside a loop, so they stay.
- **Project state**: this branch delivers wording and its test pins · follows the one-clean-pass change · not blocked (cite: docs/working/briefs/2026-12-23-review-loop-exit-texts.md)
- **Task status**: in-progress (built, in review)

## What exists

| Place | What it said | Now |
|---|---|---|
| `skills/code-review/references/chat-synthesis.md`, next-action rule 5 | "merge" with no red and at most two open ambers [observed] | adds that inside a review-fix loop neither it nor rule 4 decides what comes next; the loop's exit conditions do |
| `scripts/build-loop.sh`, `loop_prompt` | ready "once the review-fix loop is clean" [observed] | ready once the loop has ended on one of the exit conditions in `workflows/review-fix-loop.md` |
| `workflows/parallel-worktrees.md`, step 4, item 2 | "An item that converges merges" [observed] | "An item whose loop has ended merges" |

## Invariants

- The five next-action values, the rules that pick them and the worked examples do not change. The "Next-action derivation" tests in `test/skills/code-review-assurance-contract.bats` cover the rules [observed].
- No code path in `scripts/build-loop.sh` changes: the diff is one line inside the prompt's heredoc [observed].
- The exit conditions are stated only in `workflows/review-fix-loop.md` (S3 in `docs/constraints.md`: one source of truth per rule).

## Prior art

Rule 2 of the same ladder already hands later loop passes to the loop's size re-check, by name. cde93201 replaced restated exits with links to the exit conditions. Both edits here do the same.

## Gotchas

- Failure-pattern grep: FP-085, FP-093 (the two that bear on this work, of those that `instruction-drift|review-fix-loop|exit.rule|contradict` returns)
  - FP-093: three instruction texts contradicted one rule. The same fault as here, so each text points to the one that owns the rule.
  - FP-085: a rule about one case was read as permission for less in another. "Merge" for a review outside a loop could be read that way by a loop.
- Failure-pattern skip: this is FP-093's cause and fix again (a rule changed and texts that repeated it did not), so a new entry would add nothing to search for.

## Plan

1. Add one sentence to rule 5, reword the prompt line, and reword the batch workflow's line.
2. Pin each in the test file that covers its neighbours, and check that each pin fails on the old wording.
3. Rollback: revert the merge commit.

Choices with fewer than three viable options:

- The sentence sits in rule 5, the rule that says "merge", and names rule 4 too: on a loop's last pass "re-review" is as wrong as "merge" is earlier.
- The prompt names the workflow file by its repo path, as its review line names the rubric file.

## The search

Searched `skills/`, `workflows/`, `guides/` and `scripts/` (tracked files, without eval output and JSON), once line by line and once with line breaks collapsed. The patterns were: a loop, review, pass, branch, unit or item that "is clean", "is green" or "is done"; "until/once/when clean, green, converged, approved"; "converges"; red, amber, Must Fix or Must Address near "resolved", "fixed", "remain" or "addressed"; "re-review until"; "clean pass"; "exit the loop" and its variants; "next action: merge".

Read and left as they are:

- `workflows/pr-prep.md` step 1a, "merges once green", and the heading "Merge when green" in `workflows/parallel-worktrees.md`: green names the test gate, which still applies after the loop.
- `workflows/pr-prep.md` step 3d, "the one you run to *confirm* the branch is clean": what the pass is for, not when the loop ends.
- `skills/code-review/references/rubric.md`, "To pass review": the rubric's status, not a loop's end. It already names exit 2.
- `guides/`: the texts that name a loop's end link to the exit conditions.

## For the dev cycle

1. **`global-instructions/CLAUDE.md` still gives the old rule in three places.** Row 9 of the workflow table: "re-review until clean". "Batch fan-out", step 4: "merges as soon as it is clean". "How workflows compose", first bullet: "merges when clean". It is outside the four directories the brief names, and it is the owner's always-loaded file, so it was not edited. Suggested: "re-review until the loop ends" and "merges as soon as its loop has ended". This is a wording change.
2. **`Loop closed at` is written only by a clean confirming pass** (`skills/code-review/SKILL.md` step 1 and `skills/code-review/references/rubric.md`). A loop that ends on exit 2 (ships with known issues) or exit 3 (last pass's findings fixed) is over too, but its rubric gets no such line. Two things follow: a later loop pass reviews only what changed since the last stamp, which after exit 3 usefully covers the fixes no pass read; and the block in `workflows/review-fix-loop.md` that lets a sent-back branch skip the cap decision refuses, because it needs the line. This changes what a pass reviews, so it needs its own brief.
3. **`skills/dev-cycle/SKILL.md` needs no change for this rule.** Its uses of "clean" are about worktrees and the rubric reader's `clean` line.

## Files read

Last verified: 2026-12-23

`workflows/review-fix-loop.md`, `workflows/pr-prep.md`, `workflows/parallel-worktrees.md`, `workflows/research-plan-implement.md`, `skills/code-review/SKILL.md`, `skills/code-review/references/chat-synthesis.md`, `skills/code-review/references/rubric.md`, `scripts/build-loop.sh`, `test/skills/review-fix-discipline.bats`, `test/skills/code-review-assurance-contract.bats`, `test/scripts/build-loop-dispatch.bats`, `docs/working/research-2026-12-23-one-clean-pass-ends-loop.md`, `docs/failure-patterns.md`.
