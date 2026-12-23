# Research: one clean pass, or the cap, ends a review-fix loop

- **Goal**: Make every workflow text give the same answer to when a review-fix loop may stop: after a pass that raises no new Must Fix or Must Address finding, or at the three-pass cap.
- **Problem framing**: `workflows/review-fix-loop.md` let a loop stop once a pass's findings were fixed, while a checklist line in `workflows/pr-prep.md` asked for a last pass with none. Considered and discarded: "loops need fewer passes"; the owner chose the stricter reading knowing it adds some.
- **Project state**: this branch delivers the wording and its test pins · standalone, from the owner's answer to Q-504 (which of the two texts wins: `[2]`, the checklist) · not blocked (cite: docs/working/briefs/2026-12-23-one-clean-pass-ends-loop.md)
- **Task status**: in-progress (built, in review)

## What exists

The main places that stated the exit before this change (`workflows/pr-prep.md`'s first line of step 3 and `guides/README.md` also said "until clean" or "when clean", and `workflows/parallel-worktrees.md` "as soon as it is clean"; all three changed):

| Place | What it said |
|---|---|
| `workflows/review-fix-loop.md`, "Exit conditions", rule 1 | stop once findings are fixed or acknowledged |
| `workflows/pr-prep.md`, step 3e, first sentence | the same |
| `workflows/pr-prep.md`, step 3 checklist | the last pass raised nothing new; two more lines said what rule 1 said |
| `guides/pr-prep-quick-ref.md`, "Exit Criteria" | findings fixed or acknowledged; "3–4 loops" before rethinking |
| `guides/completion-signals.md` and `guides/pr-review-doc-inclusion.md` | Must Fix resolved; Must Address resolved or acknowledged (the second guide: resolved only) |
| `workflows/review-fix-loop.md`, "Accept and document" for a finding that comes back | exit at once |

`skills/code-review/` links to the exit conditions and does not state the old rule. Its `references/rubric.md` calls shipping on a conditional pass "review-fix-loop's exit 2", so exit 2 keeps its number.

## Invariants

- The heading "Exit conditions (iterations 1–3)" stays: the skill and two tests link to its anchor.
- The cap of three, its gate, the split rules and the fix-drift check do not change.
- Two clean passes in a row are not required (Q-397 `[1]`, the owner's earlier answer).

## Prior art

The code-review skill already points to the exit conditions instead of restating them, with a test that keeps it so. The other places now do the same.

## Gotchas

- Failure-pattern grep: FP-085, FP-093 (the two that bear on this work, of 16 entries that `instruction-drift|review-fix-loop|exit.rule|contradict` returns; most of the rest only cite a file with `review-fix-loop` in its name)
  - FP-093: three instruction texts contradicted one rule. The same fault as here, so the fix leaves one text that states the rule.
  - FP-085: a rule about one case was read as permission for less in another. Exit 2 could be read that way: a loop whose findings were all fixed, with one Consider item left, met its old wording. The limits above the list now send such a loop to another pass, except after the last one.

## What changed

1. **Limits that hold for every exit** come first: only a confirming pass can end the loop, a pass whose Must Fix or Must Address findings were fixed is followed by another unless it was the last, and a loop that ends on fixes no pass read says so.
2. **Exit 1** is a pass that raised no such finding, with none open. **Exit 2** is one that leaves a finding unfixed: one it raised itself and closed another way, or a Must Address still open. **Exit 3** is the last pass with all its findings fixed. The rubric's status words say what closes a row, so an owner's waiver or a split does not send a loop to the cap. "Finding" in the three exits means a Must Fix or Must Address one, said once above them.
3. **Exit 3 names what already happened.** The old exit 1 let a loop end once its third pass's findings were fixed. "Converged cleanly" would be untrue of it, so it has its own outcome line.
4. `workflows/pr-prep.md` step 3e and its checklist, and three guides, point to the exit conditions.
5. **Rider, confirming pass:** the drafted sentence is in `workflows/pr-prep.md` step 3d, with a pin. Two phrases there also changed: the last allowed pass is always a confirming one, and a loop that a later session continues reviews the range the skill gives (an override-log row of 2026-11-26 deferred that to the next edit of the step).
6. **Rider, stray probes:** `.apir5-probe.sh` and `.apir5-probe2.sh` are deleted. Both are one-off review probes of the launcher's manifest (`cc-isolated.sh --bless`); the second also reads the firewall's listing. `git grep apir5-probe` finds them named only under `docs/`.

Choices with fewer than three viable options:

- The rule on unread fixes sits above the list, not in one exit, because a last pass can also end on exit 2 with some findings fixed.
- The last pass is always a confirming one. Without that, a loop could end with critics that never read the branch. The last pass of all 50 loops counted on 2026-12-22 made three fact-check runs, as a confirming pass does.
- The checklist line became a pointer, not a second copy of the rule: the line as it stood is false for exits 2 and 3, and the brief asks for one source.

## Tests

- The three new cases in `test/skills/review-fix-discipline.bats` fail on the texts at 39a21299 and pass on the new ones.
- `scripts/hermeticity-lint --root .` passes.
- `scripts/confine-tests.sh --probe` exits 3; its first line is "confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run." So the tests ran through `scripts/run-tests.sh`, unconfined.

## For the dev cycle

1. **`skills/code-review/` does not state the old rule.** One line gives a loop competing advice: `references/chat-synthesis.md`, next-action rule 5, "**merge** — 0 🔴 items AND ≤2 🟡 items open without a qualifying author note." A pass that raises one amber prints "merge", and a loop that then fixes it needs another pass. Suggested clause: "inside a review-fix loop, its exit conditions decide".
2. **The loop prompt asks for a "clean" loop.** `scripts/build-loop.sh`, `loop_prompt`: `"handoff: ready", once the review-fix loop is clean`. A loop that ends on exit 2 or 3 may land too. Suggested: "once the review-fix loop has ended on an exit condition".
3. **Expect more passes.** On the 50 loops counted in `docs/working/research-2026-12-22-fix-discipline-passes.md`, 11 stopped after a second pass with findings. Ten of them fixed at least one and would now run a third pass; more loops will reach the cap.
4. **Fixing an amber before the last pass costs another pass; acknowledging it does not.** That follows from the owner's choice. Watch for ambers acknowledged that a small fix would have closed.

## Files read

Last verified: 2026-12-23

`workflows/review-fix-loop.md`, `workflows/pr-prep.md`, `skills/code-review/SKILL.md` and its `references/`, `guides/pr-prep-quick-ref.md`, `guides/completion-signals.md`, `guides/pr-review-doc-inclusion.md`, `test/skills/review-fix-discipline.bats`, `docs/working/research-2026-12-22-fix-discipline-passes.md`, `docs/human-author/answers-12-23-26.txt`, `docs/failure-patterns.md`.
