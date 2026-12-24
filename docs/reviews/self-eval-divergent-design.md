# Self-Evaluation: divergent-design

**Target:** `workflows/divergent-design.md` | **Type:** Workflow | **Evaluated:** 2026-12-23
**Evaluator:** Automated (self-eval skill) — human review required for flagged dimensions

Read at 064f4614. Condensed by the build loop from the evaluator's returned report. The places in step 4 it found unclear are handled in `code-review-rubric-2026-12-23-dd-trim-display-template.md`.

---

## Automated Assessments

| Dimension | Score | Justification |
|---|---|---|
| Testability investment | Adequate | The artifacts have checkable structure (8+ candidates, `success:` lines, one hypothesis per survivor, a `▶ recommend [ID]` line), and fixtures with a planted hard constraint have a known wrong answer. Whether wider divergence led to a better decision still needs human judgment, and step 4's free layout can be checked only for content, not shape. |
| Trigger clarity | Adequate | The "3+ viable options that differ on a tradeoff axis" test is sharp, and both negative fixtures stay unrouted. But the phrase list includes "X vs Y" and "should we use X or Y", which name two options, and a bare "architecture". `matrix-analysis` claims nearly the same phrases for options the user has already named, and this file never says which of the two to use then. |
| Overlap and redundancy | Adequate | No other tool covers the whole diverge, diagnose, match, decide sequence. The overlaps are in sub-steps with stated boundaries: `matrix-analysis` owns the evaluation sub-step while DD owns diverge/diagnose/decide; `what-if-analysis` and `pre-mortem` are called from the stress test; `design-space-situating` is used only after the Double Diamond fails. |
| Test coverage | Strong | Five fixtures with committed reports (`test/skills/divergent-design-eval.bats`; all five pass; dd1 has failed one of four runs on the trimmed text and one of three on the old under the same CLI version, see `docs/working/research-2026-12-23-dd-trim-display-template.md`) plus router, section and pivot suites. Real use: 10 `docs/working/dd-*.md` docs and 13 decision records with a "Pruned candidates" section. |
| Pipeline readiness | Strong | Works standalone through its router skill. RPI step 2 calls it as a sub-procedure, spike hands off in both directions, and the dev cycle routes choices among 3+ approaches to it. |

---

## Flagged for Human Review

### Counterfactual Gap

**What the tool does:** it makes an agent generate 8-15 candidates, state constraints with observable success lines, prune on a matrix, stress-test the survivors, show one decision block, and resolve by one of three paths. A record keeps the pruned options and the revisit triggers.

**What generic prompting achieves:** measured once (`docs/working/research-2026-12-15-no-workflow-baseline-arm.md`, one run per fixture). With no workflow the model reached the same recommendation on 3 of 3 decisions with 20% of the tokens. It weighed only the user's own options, added no do-nothing option where none was listed, and stated no confidence. The right answers there could be reached by checking the user's options against the user's constraints, so they cannot show whether divergence changes a harder decision.

**What built-in tools cover:** plan mode and `AskUserQuestion` cover planning and asking. Neither requires divergence, falsifiable hypotheses or a record of pruned options.

**Questions for the reviewer:**
- How much of the value is the wider candidate set, and how much is the durable record?
- Has a candidate you had not thought of ever won, or changed the winner?

### User-Specific Fit

**Triggering situations:** architecture choices, library selection, a design fork found during RPI research, competing explanations of a behaviour, a contested problem statement, and choices a build loop makes without a human.

**Questions for the reviewer:**
- How often do you read the decision block live, and how often only the record or the filed question?
- Do you use the epistemic and Double Diamond variants enough to justify loading them on every run?

### Failure Mode Gracefulness

**Potential silent failures:**
- Effort, risk and confidence are the model's own estimates, and the 80% line decides whether the user is asked at all.
- A stress test that changed nothing looks the same as one that was skipped, unless the block names the moves (it now has to).
- A hypothesis can have the right form and a threshold nobody will measure.

**Pipeline mitigations:** Path C files a question instead of deciding silently. Revisit triggers and pruned candidates are searchable. Nothing checks the confidence number itself.

**Questions for the reviewer:**
- Have Path A decisions been reversed later, and was the stated confidence above 80%?
- Would you notice a stress test that was claimed but not done?

### Condition for Value

**Stated or inferred conditions:** the decision has 3+ options with a real tradeoff, a wrong choice costs more than the run, and later work reads the record.

**Automated findings:**
- Router skill, RPI and spike hand-offs, `matrix-analysis`, `design-space-situating`, `docs/constraints.md`: EXIST.
- Per-criterion calibration: no separate `docs/reviews/matrix-analysis-{topic}.md` report exists. `docs/working/dd-015-step4-isolation-mechanism.md` (section 4.1) and two archived divergent-design docs show it used, with the detail folded in.

**Questions for the reviewer:**
- Is the calibration section used often enough to stay?

---

## Key Questions

1. **Confidence decides whether you are asked.** Above 80% the workflow documents and proceeds, and nothing checks that number. Would you accept that threshold for a choice you would be annoyed to discover later?
2. **DD's main cost is divergence, and its benefit there is unmeasured.** Is it worth building a fixture where the choice is contested, before trimming or defending more of the workflow?
