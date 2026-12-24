# Research: trim divergent design's display template

- **Goal:** make `workflows/divergent-design.md` stop prescribing the exact look of a decision, while keeping what the prescription still earns the reader.
- **Problem framing:** step 4 spends about 80 lines on how a decision must look, and the no-workflow baseline wrote readable decisions with none of it. Considered and discarded: "the step-4 output is too long, so shorten the output". The brief asks what each part does for the reader, and one part (the hypotheses of the options not recommended) was missing from the old output, not surplus.
- **Project state:** trims one block of one workflow · standalone, from the baseline's "For the dev cycle" proposal · not blocked (cite: docs/working/briefs/2026-12-23-dd-trim-display-template.md)
- **Task status:** in-progress (edit made, review and fixture runs to come)

## What exists

- Step 4's "Decision presentation" held a token key, three regions (a glyph-scored grid, a boxed card per candidate, a drill-down protocol), a recommendation line and a three-item "Acceptance checklist (structure gate)".
- Text elsewhere in the workflow named those parts: the output-discipline intro and step 3's console note, the `matrix-analysis` calibration section (it mapped ratings to glyphs), one stress-test callout, Paths A, B and C, the option cap, and items of step 4's closing checklist.
- `test/skills/divergent-design/expected-verdicts.bash` reads `step 1 diverge` and `recommend [N]`. No check needs a glyph, a box or a card.
- Old committed reports (skill arm): all three routed fixtures show the grid, one card and the recommendation line. The card is only for the recommended option, and a non-interactive reader cannot ask for another, so the falsifiable hypotheses of the other survivors appear nowhere in the three reports.

## Invariants

- `step 1 diverge` and `recommend [N]` stay, and no check in `expected-verdicts.bash` changes.
- Paths A, B and C keep their meaning: only B prompts, C files a questions entry, A documents and proceeds.
- Path B's question is built from each survivor's key downside and verbatim hypothesis, and step 5's record from the stress-test results, so the block carries all three for each survivor.
- Steps 1 to 3's console lines, step 5 and the variants are out of scope beyond a reference that would dangle.

## Prior art

- `docs/decisions/` searched for "scorecard", "glyph" and "structure gate": only record 036, which uses the word "scorecard" for its own content.
- `docs/working/research-2026-12-15-no-workflow-baseline-arm.md` holds the evidence for the trim and its limit (one survivor per fixture).

## Gotchas

- Failure-pattern grep: FP-008
  - FP-008 (a removal left a dangling reference that a test then failed on): search the repo for every name of a removed part, not only the workflow.
  - Command: `grep -inE 'divergent|display|template|dangling|generate-reports|transcript' docs/failure-patterns.md`. It also returned FP-167 (a tracked symlink to a host path), which matches only on the word "dangling".
- An example is copied. Its decision must not resemble a fixture's, or the runs would measure the example. Feature flags is in none of the five.
- A report stamp does not cover the workflow that `fixture_base` copies, so the eval would pass on the old reports. The runs have to be made on purpose.

## What goes and what stays, by what it does for the reader

| Part | What it did for the reader | Verdict |
|---|---|---|
| Token key | Nothing: it explained the template to the writer | gone |
| Glyphs and their legend | Repeated the words beside them (`● low`), and needed a legend | gone |
| Boxes, regions, fixed columns | Layout the baseline chose well unaided | gone |
| Drill-down protocol | Hid the other options' hypotheses behind a request | gone; each survivor's are shown |
| Structure gate | Checked agreement between three views; there is now one | gone |
| "No `<...>` slot may survive" | Guarded a template with slots | gone with the slots |
| Recommended option first and marked | Tells the reader the answer | stays |
| Key downside, hypothesis, stress-test result | What the choice turns on; step 5 and Path B reuse them | stays, for every survivor |

Kept against the motive, one line each:

- The `▶ recommend [ID] name · confidence N%` line: Path A turns on the confidence, the ID ties it to the step-1 list, and the fixture checks read it.
- Runner-up and axis on that line when it is close: it tells the reader where they might disagree, which one-survivor fixtures cannot test.
- "Shown before step 5, as one block": it fixes when the user sees the decision, not how it looks.
- Path B's ~12-line preview limit: it comes from the prompt tool cutting long previews, not from taste.
- Path B's "the block stays complete": it keeps data out of a pane that may be missing.

## Design choices

Seeded with S4 (mechanical steps in scripts, prose only where it is needed), S3 (one source per rule) and S8 (small units) from `docs/constraints.md`, and the brief's criteria 1 to 4 as hard constraints.

**1. Which survivors get their hypothesis and stress-test result in the block?** Path A (one option dominates).

| # | Option | Verdict |
|---|---|---|
| 1 | Recommended only, others on request (the old rule) | Pruned: fails criterion 1 ("each surviving option's"), and a non-interactive reader cannot ask |
| 2 | Every survivor, a few lines each | **Pick** |
| 3 | Recommended in the block, the rest in the working doc | Pruned: same failure; the block no longer holds what Path B reuses |
| 4 | Every survivor, only on Paths B and C | Pruned: a second rule by path, and Path A's reader still sees options with no stated test |
| 5 | None in the block, all in step 5's record | Pruned: the user would choose before seeing them |

Cost of the pick: up to five survivors at about three lines each.

**2. How is the block specified?** Path A.

| # | Option | Verdict |
|---|---|---|
| 1 | Example only | Pruned: does not say which parts matter, so a different layout could drop one unnoticed |
| 2 | A list of what the reader must find, plus one filled example | **Pick** |
| 3 | List only | Pruned: criterion 1 asks for an example |
| 4 | Template with fewer slots | Pruned: still needs a key and a "no slot survives" rule |
| 5 | A rendering script | Pruned: S6 (a new script needs a benefit that could be shown false), for something the model does unaided |

Prior pruning grep for both: no matches found for [scorecard, glyph, structure gate] beyond record 036 above.

One-line choices: the `matrix-analysis` section keeps its Strong/Adequate/Weak ratings as words, since the glyphs they mapped to are gone; its heading says "matrix calibration" (nothing links to the old anchor).

## Search for text that names the removed parts

Command, over all tracked files: `git grep -l -i -E 'scorecard|structure gate|token key|acceptance checklist|decision presentation|decision block|candidate card|expanded card|recommended card|drill-down|drill down|recommendation banner|Region [123]|discoverability-on-creation|mapping-naturalness|conceptual-model'`

- `skills/`, `guides/`, `hooks/`, `scripts/`, `global-instructions/`: no hits.
- `test/`: `divergent-design-eval.bats` and `expected-verdicts.bash` say "recommendation banner", meaning the `▶ recommend` line, which stays. The other hits are fixture text on unrelated subjects and generated reports.
- `patterns/requesting-user-input.md`: its DD bullet said "scorecard row" twice; changed to "matrix row", a one-line pointer fix. Its general "the scorecard row" a few lines up is one example in a list of comparison data and does not point at DD; its "static decision block" is still true. Neither is changed.
- `docs/human-author/property-tests.json`: defines the three properties the structure gate borrowed; it does not mention DD, so nothing there dangles.
- `docs/decisions/036-cc-isolated-repo-split.md`, `archive/`, `runs/`, `docs/reviews/`, `docs/working/`, `docs/roadmap.md`: records of past or planned work, left alone.

## Plan

1. Edit the workflow and the pointer (done with this doc).
2. First `/code-review --loop-pass`, before the fixture runs. This swaps pr-prep's order (verify first, then review) because the brief allows one run per fixture: the run should measure the reviewed text.
3. Run the skill arm on the five fixtures, compare with the committed reports, commit the outputs.
4. Self-eval, then the final confirming review pass, tests, marker.

No pre-mortem: no enforcement file changes.

## Files read

Last verified: 2026-12-23
workflows/divergent-design.md
workflows/research-plan-implement.md
workflows/pr-prep.md
workflows/review-fix-loop.md
patterns/requesting-user-input.md
skills/divergent-design/SKILL.md
skills/code-review/
test/skills/divergent-design/
test/skills/generate-reports.bash
docs/working/research-2026-12-15-no-workflow-baseline-arm.md
docs/failure-patterns.md
