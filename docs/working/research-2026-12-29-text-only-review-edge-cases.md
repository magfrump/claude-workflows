# Text-only review: the three edge cases

- **Goal**: A change to text alone gets the smaller review the owner approved, also when a review saves its raw output or a late fix makes one more pass due, and a reader finds each rule where they need it.
- **Problem framing**: Three sentences missing or misplaced in two files. Considered and discarded: "the command is too strict, so loosen it", which the brief rules out and which would let a folder's contents go unjudged.
- **Project state**: branch fix/text-only-review-edge-cases · follows the smaller review merged at e14b31f8 · not blocked (cite: docs/working/research-2026-12-29-post-hoc-review-four-merges.md)
- **Task status**: complete

The brief is the plan (`docs/working/briefs/2026-12-29-text-only-review-edge-cases.md`); there is no plan document.

## What exists

- `skills/code-review/SKILL.md`, "Text-only scope": a command (condition 1) and a reading of the diff (condition 2) decide whether a change is text-only; a list says what the review then runs. Stage 1.5 decides which critics to skip. [observed]
- `workflows/review-fix-loop.md`, "Text-only branches": how many passes, and what is checked before the loop ends. [observed]
- `skills/code-review/references/rubric.md`: a pass that finds `Loop closed at` starts the `Fact-check runs:` line afresh. [observed]
- `test/skills/code-review-factcheck-replication.bats` runs the command on fixture branches and quotes both sections. [observed]

## What changed, and where it departs from the report

| Point | Report's proposal | Done | Why |
|---|---|---|---|
| F3, saved output | One sentence in the workflow's "Text-only branches" | The `.md` rule, but in the skill's list for a text-only scope, with "say so in each agent's brief" | Agents save the output, and the orchestrator that briefs them reads the skill at that moment; an agent never reads the workflow. A review outside a loop is covered too |
| F6, the count | Remove the `Loop closed at` line when a Consider fix makes another pass due; leave it on a send-back | As proposed, with the reason, after the sentence that names that case | - |
| F9's row, two critics | Move the sentence to the start of Stage 1.5 | Moved, and removed from the scope section. It stands right after the two signals that would skip a critic. "Fails condition 2" became "gets the full review because of its condition 2" | A doubt about condition 2 also means the full review, and "fails" left it open whether the critics stay then. "On each pass that reaches Stage 2" is left out: Stage 1.5 is not reached on a pass that skips the critics |

F3 had two live places for the sentence, and the command was out of scope, so divergent design was not run. No other choice had three viable options.

**Other places that say how to save output.** `skills/code-fact-check/SKILL.md` ("Provenance requirements") and `rubric.md` (the executable-defect channel) name the folder and no file type, so they agree. `skills/dependency-upgrade/SKILL.md` item (f) names a `.txt` file. It runs on a text-only scope only when asked for with `--include`, and "whatever file type its own skill names" settles that case. [observed]

`skills/ui-visual-review/references/runtime-verification.md` saves `.png` screenshots, also only with `--include` on a text-only scope. An image does not fit in a `.md` file, so the new rule does not help there. [observed]

**Not covered:** an image, a script or another non-text file that an agent saves and the branch commits still makes the scope `full`, as today. That errs toward more review.

## The report's table, walked through the new text

"The text-only rules, place by place":

| Place | Applies when | Passes | Ends |
|---|---|---|---|
| `skills/code-review/SKILL.md`, "Text-only scope" | The command is unchanged byte for byte, and so is condition 2, so no branch newly qualifies. A branch whose only other file is saved output qualifies because that file is now `.md`, which the command already took. A branch that commits a `.log` still prints `full` | Unchanged: points to the workflow | Unchanged |
| Same file, Stage 1.5 | A change kept out by condition 2 has the full review, and keeps the two critics as before; the sentence only moved. A doubt now clearly keeps them too, which is more review, not less | - | - |
| `workflows/review-fix-loop.md`, "Text-only branches" | Unchanged: points to the skill | Unchanged. Removing the line changes no pass count: the count belongs to the branch ("The counter carries across dispatches") | Unchanged. The pass after the late fix writes its own `Loop closed at` line if it is clean |
| `workflows/pr-prep.md` steps 3a, 3d, 3e | Not edited | Not edited | Not edited |
| `scripts/build-loop.sh`, the prompt | Not edited (out of scope) | Not edited | Not edited |

**F6 case by case** [inferred from the text]:

- Clean first pass, then a Consider fix to delivered text: the line goes, the second pass finds none, and the record reads `1, 1`.
- Clean first pass, and no fix or a fix to records only: the loop ends and the line stays.
- Sent back by the cycle: the line stays, the send-back block can read it, and the next pass starts a new count, as today.
- A loop under the full rules: not affected, because no pass follows its clean final pass.

## Invariants

- The send-back block in `workflows/review-fix-loop.md` needs a `Loop closed at` line equal to `Commit:`, or it exits 1. [observed]
- The scope command's text is run by a test, so a change to it would show there. [observed]

## Gotchas

- Failure-pattern grep: FP-064, FP-188
- FP-064 (a rubric overwritten by each run lost earlier findings) is the nearest relative of F6: state from one pass dropped by the next. FP-188 matched on the word "rubric" only.
- Failure-pattern skip: three wording gaps in review instructions, found by reading and not by a failure; no cause a later search would look for.

## Tests

- Each new rule has an assertion in `test/skills/code-review-factcheck-replication.bats` whose text is absent from both files at 01a51b2e (`grep -cF` prints 0 for each). [observed]
- Two fixture cases pin what F3 rests on: `docs/reviews/execution-logs/run.md` prints `text-only`, `run.log` prints `full`. Both pass on the old text too, since the command did not change.
- `scripts/confine-tests.sh --probe` exits 3: "confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run." So this relies on `scripts/run-tests.sh` and `scripts/hermeticity-lint --root .`.

## Files read

Last verified: 2026-12-29

- skills/code-review/SKILL.md
- skills/code-review/references/rubric.md
- skills/code-fact-check/SKILL.md
- skills/dependency-upgrade/SKILL.md
- workflows/review-fix-loop.md
- workflows/pr-prep.md
- test/skills/code-review-factcheck-replication.bats
- skills/ui-visual-review/references/runtime-verification.md
- docs/failure-patterns.md
- docs/working/research-2026-12-29-post-hoc-review-four-merges.md
