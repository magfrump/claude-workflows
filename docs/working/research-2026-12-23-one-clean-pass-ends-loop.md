# Research: one clean pass, or the cap, ends a review-fix loop

- **Goal**: Make every workflow text give the same answer to when a review-fix loop may stop: after a pass that raises no new Must Fix or Must Address finding, or at the three-pass cap.
- **Problem framing**: `workflows/review-fix-loop.md` let a loop stop once a pass's findings were fixed, while a checklist line in `workflows/pr-prep.md` asked for a last pass with none. Considered and discarded: "loops need fewer passes"; the owner chose the stricter reading knowing it adds some.
- **Project state**: this branch delivers the wording and its test pins · standalone, from the owner's answer to Q-504 (which of the two texts wins: `[2]`, the checklist) · not blocked (cite: docs/working/briefs/2026-12-23-one-clean-pass-ends-loop.md)
- **Task status**: in-progress (built, in review)

## What exists

The exit was stated in six places before this change:

| Place | What it said |
|---|---|
| `workflows/review-fix-loop.md`, "Exit conditions", rule 1 | stop once findings are fixed or acknowledged |
| `workflows/pr-prep.md`, step 3e, first sentence | the same |
| `workflows/pr-prep.md`, step 3 checklist | the last pass raised nothing new |
| `guides/pr-prep-quick-ref.md`, "Exit Criteria" | findings fixed or acknowledged; "3–4 loops" before rethinking |
| `guides/completion-signals.md` and `guides/pr-review-doc-inclusion.md` | findings fixed or acknowledged |

`skills/code-review/` links to the exit conditions and does not state the old rule. Its `references/rubric.md` calls shipping on a conditional pass "review-fix-loop's exit 2", so exit 2 keeps its number.

## Invariants

- The heading "Exit conditions (iterations 1–3)" stays: the skill and two tests link to its anchor.
- The cap, the split rules and the fix-drift check do not change.
- Two clean passes in a row are not required (Q-397 `[1]`, the owner's earlier answer).

## Prior art

The code-review skill already points to the exit conditions instead of restating them, with a test that keeps it so. The other places now do the same.

## Gotchas

- Failure-pattern grep: FP-085, FP-093 (keywords `instruction-drift|review-fix-loop|exit.rule|contradict`)
  - FP-093: three instruction texts contradicted one rule. The same fault as here, so the fix leaves one text that states the rule.
  - FP-085: a rule about one case was read as permission for less in another. Exit 2 could be read that way: a loop whose findings were all fixed, with one Consider item left, met its old wording. It now excludes a pass whose findings were fixed.

## What changed

1. **Exit 1** asks for a confirming pass that raised no new Must Fix or Must Address finding, with none open. A pass whose findings were fixed after it is followed by another, unless it was the third.
2. **Exit 2** (ship with known issues), before the third pass, is only for a pass after which no such finding was fixed.
3. **Exit 3 is new text for what already happened.** A loop whose third pass had findings, all now fixed or acknowledged, ends there with no fourth pass and no cap decision. Under the old text exit 1 covered it. Its outcome line now says that no pass read those fixes, because "converged cleanly" would be untrue.
4. `workflows/pr-prep.md` step 3e and its checklist, and the three guides, point to the exit conditions.
5. **Rider, confirming pass:** the drafted sentence is in `workflows/pr-prep.md` step 3d, with a pin.
6. **Rider, stray probes:** `.apir5-probe.sh` and `.apir5-probe2.sh` are deleted. Both are one-off review probes of the installer's manifest and the firewall's listing. `git grep apir5-probe` finds them named only under `docs/`.

Choices with fewer than three viable options:

- The cap case is its own numbered exit, not a clause in exit 1, because it is the one exit where fixes go unread and the record has to say so.
- The checklist line became a pointer, not a second copy of the rule: the line as it stood is false for exits 2 and 3, and the brief asks for one source.

## Tests

- The three new cases in `test/skills/review-fix-discipline.bats` fail on the texts at 39a21299 and pass on the new ones.
- `scripts/hermeticity-lint --root .` passes.
- `scripts/confine-tests.sh --probe` exits 3; its first line is "confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run." So the tests ran through `scripts/run-tests.sh`, unconfined.

## For the dev cycle

1. **`skills/code-review/` does not state the old rule**, so there is no line to quote.
2. **Expect more passes.** On the 50 loops counted in `docs/working/research-2026-12-22-fix-discipline-passes.md`, 11 stopped after a pass with findings. Each would now run one more, and more loops will reach the cap.

## Files read

Last verified: 2026-12-23

`workflows/review-fix-loop.md`, `workflows/pr-prep.md`, `skills/code-review/SKILL.md` and its `references/`, `guides/pr-prep-quick-ref.md`, `guides/completion-signals.md`, `guides/pr-review-doc-inclusion.md`, `test/skills/review-fix-discipline.bats`, `docs/working/research-2026-12-22-fix-discipline-passes.md`, `docs/human-author/answers-12-23-26.txt`, `docs/failure-patterns.md`.
