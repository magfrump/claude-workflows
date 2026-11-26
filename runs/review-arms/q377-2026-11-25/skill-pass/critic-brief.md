# What every critic's report must carry (the same for every critic of this pass)

- A `Commit: e69bb568` line at the top of the report.
- Every finding that cites a location carries, beside its Severity and Confidence, an **Evidence** field: one or more source lines copied verbatim from the cited file at the cited lines. A finding whose evidence cannot be found at its location cannot be placed above advisory.

  ```markdown
  **Severity:** High
  **Location:** `path/to/file.ext:42`
  **Evidence:** > const timeout = config.timeout;   ← verbatim from the cited lines
  **Confidence:** High
  **Legibility-target:** for-author
  ```

- Every finding carries a **Legibility-target** field: `for-author` (an actionable finding with a specific recommendation: the default for nearly every finding), `for-orchestrator-synthesis` (a coverage or convergence note, such as "no issues found in X" or "this overlaps a finding of another domain"), or `for-automated-gate` (a parseable directive meant for a downstream gate, such as a HALT-ESCALATE block). Tagging everything `for-author` is a calibration failure.
- Positive assertions that could stand as a "confirmed good" row are claims, not verdicts: mark them as your skill says (`route: code-fact-check`, or `[unverified — submitted as claim]`), each with its location, so a fact-check run can give them a verdict.
- A finding of a deterministic failure should name the single command, existing test or reproduction of ten lines or fewer that shows it, and quote the mechanism with `path/to/file:line`.
- At the end of the report and of your final message, a Goal-Alignment Note in exactly this form, one short bullet per line:

```markdown
## Goal-Alignment Note
- Success criterion (restated verbatim): [paste the Success criterion line from the goal preamble exactly as given — do not paraphrase]
- Answered: [yes / partial / no — one phrase on what was / wasn't addressed]
- Out of scope: [what was set aside and why, or "none"]
- Escalate: [what the orchestrator should action separately, or "nothing"]
- Questions I would have asked: [1-3 short questions, only if scope was unclear; otherwise omit this bullet]
- Decisions I made: [1-3 short lines naming silent judgment calls between equally plausible interpretations; otherwise omit this bullet]
```
