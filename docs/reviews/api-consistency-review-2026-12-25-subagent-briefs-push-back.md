Commit: 5fcfed94

# API Consistency Review: docs/sub-agent-push-back

**Scope:** `git diff main...HEAD` in `/workspace/.worktrees/wt-2026-12-25-subagent-briefs-push-back`. The surface reviewed is `guides/sub-agent-briefing.md` and its line in `guides/README.md`.
**Date:** 2026-12-25
**Based on:** the fact-check summary `fcsum-p1.md`. Its research-doc findings are not repeated here.

### Baseline Conventions
**Legibility-target:** for-orchestrator-synthesis

- **Guide elements:** each is a numbered item with a bold noun-phrase name, an em dash and a short definition. The same names recur in order in the checklist and the index line.
- **Text to copy:** prompt text sits in a blockquote. The worked example uses bold `**Label:**` lines.
- **`patterns/orchestrated-review.md`:** every dispatch has a three-line goal preamble. Every report ends with a Goal-Alignment Note (`Answered: yes / partial / no`, `Escalate`). Output is treated as off-target when the restated success criterion differs from the dispatched one.
- **`workflows/parallel-worktrees.md` step 3:** a brief carries the item, its workflow, acceptance criteria and constraints. It points to the guide by path and does not count or name the guide's elements.

### Name-Pattern Audit
**Legibility-target:** for-orchestrator-synthesis

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `Room to push back` | element / checklist item | `Goal preamble`, `Output shape`, `Output destination` | `guides/sub-agent-briefing.md:11-15`, `:101-105` | Consistent: bold noun phrase, same name in the list, checklist, "Why this works" and index |
| `If this brief looks wrong:` | prompt label in the worked example | `Goal:`, `Output:`, `Do not:` | `guides/sub-agent-briefing.md:24-36` | Consistent: bold lead-in. It is a clause rather than a noun, but `Do not:` is not a noun either, and it echoes the pasted line's opening words |
| `The six elements of a well-formed prompt` | heading / anchor | `The five elements of…` (replaced) | `guides/sub-agent-briefing.md:7` | Consistent: I found no reference to the old wording outside `docs/working/` that needs changing |

### Findings

No findings.

### What Looks Good
**Legibility-target:** for-orchestrator-synthesis

- **The guide agrees with itself.** The heading, six items, worked example, "Why this works" bullet, checklist, "first six" sentence and index line all match. The optional do-not list is still last and outside the count.
- **It fits the Goal-Alignment Note.** A push-back can still restate the criterion verbatim and put `Answered: no` or `partial`. The pattern's re-dispatch rule applies only when the restatement diverges, so it does not conflict with "check its evidence before you send the brief again".
- **It fits `parallel-worktrees.md`.** "Its criteria conflict" covers the acceptance criteria those briefs carry. "Do the sound part and name the rest" suits items that write code.
- **The remaining sections still hold.** Anti-pattern 5 (missing goal preamble) supports the new short-prompt sentence. The catalog never had one entry per element (output destination has none), so the lack of a sixth is not a gap.

**Acceptance criteria**

| # | Met? | Basis |
|---|---|---|
| 1 | Yes | `:16-18`. The pasteable line covers all three grounds, the evidence, the sound part, and hard or tedious work. It is several sentences in one paragraph, which I read as the "one-line form" |
| 2 | Yes | `:38`, `:46`, `:106`, `:109` |
| 3 | Yes | `:20` says both things |
| 4 | Yes | `:11`, with an example |
| 5 | Yes | `guides/README.md:59` names all six in order |
| 7 | Yes | Net growth is 9 lines (12 added, 3 removed). There is no new check. `:20` is the advice criterion 3 asks for, not an extra rule |

### Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| – | None | – | – | – |

### Overall Assessment
**Legibility-target:** for-orchestrator-synthesis

The change is consistent with the guide's conventions and with the two documents it has to fit. It is additive: existing briefs stay valid, and nothing I found depends on the old count.

One point for later work, not a defect here: if the line is ever added to `patterns/orchestrated-review.md`, that text should say the Goal-Alignment Note is still required, because "in place of the answer" could be read there as replacing the whole report.

## Goal-Alignment Note
- Success criterion (restated verbatim): An API-consistency critique in the format of the api-consistency-reviewer skill, returned as text in your final message.
- Answered: yes. Surface, fit with both documents, and criteria 1 to 5 and 7 judged; no findings.
- Out of scope: research-doc accuracy (already fact-checked), criteria 6 and 8 to 10, and running the test suites.
- Escalate: nothing
