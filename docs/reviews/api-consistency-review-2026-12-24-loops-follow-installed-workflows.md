Commit: 5f6bf457

# API Consistency Review: fix/loops-follow-installed-workflows (pass 1)

Condensed by the build loop from the critic's returned report. 0 Breaking, 1 Inconsistent, 4 Minor, 2 Informational. By reading and searching; no tests run.

| # | Severity | Location | Finding | Confidence | Legibility-target |
|---|---|---|---|---|---|
| 1 | Inconsistent | `scripts/build-loop.sh:2480`, `skills/code-review/references/rubric.md:61-66` | `rubric.md` names and orders each line under Scope, but not `Workflow file:`; two lines both claim "directly under". The last unit fixed the same gap for its line | High | for-author |
| 2 | Minor | `scripts/build-loop.sh:2480` | The borrowed "No installed copy" rule is about skills, and "no copy found" has no outcome | High on the text | for-author |
| 3 | Minor | `scripts/build-loop.sh:2480` | The line goes only in the rubric, which may not exist when the first workflow is read | Medium | for-author |
| 4 | Minor | `scripts/build-loop.sh:2480` | It is unclear which label covers a skill, guide or pattern file a workflow links | Medium | for-author |
| 5 | Minor | `scripts/build-loop.sh:2480` and the nine routers | The loop is not told to pass the rule to its subagents | High on the gap, Low on frequency | for-orchestrator-synthesis |
| 6 | Informational | `docs/failure-patterns.md:369` | FP-226 is valid, but its symptom never says "workflow" and its date is the draft's; keep it as briefed | High | for-author |
| 7 | Informational | three routers | Hand-off lines over 100 characters | High | for-author |

What fits: the new line copies its sibling's shape; all nine routers changed together; the marker grammar and the gate's readers are untouched; the prompt and the rule ship in the same release.

## Goal-Alignment Note
- Answered: the prompt text, the rubric line, the routers' sentence and the log entry, each against its consumers.
- Out of scope: what the workflows say, `skills/dev-cycle/`, the gate's checks, the test pattern's blind spots.
- Escalate: finding 1 reverses a choice the research doc recorded.
