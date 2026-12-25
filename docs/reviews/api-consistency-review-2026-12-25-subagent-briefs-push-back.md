Commit: 6a59b57e

# API Consistency Review — docs/sub-agent-push-back

**Scope:** `git diff main...HEAD` at 6a59b57e. The surface is `guides/sub-agent-briefing.md` and its index line in `guides/README.md`, read against `patterns/orchestrated-review.md` and `workflows/parallel-worktrees.md`.
**Date:** 2026-12-25
**Based on:** the fact-check summary `fcsum-p2.md` (three runs). Its points are not repeated here.

### Baseline Conventions

- **Elements:** each has a bold noun-phrase name, an em dash, then what it is and why it matters. The checklist repeats the same names in the same order, with the optional do-not list last. The index line names every element in lower case, in order.
- **Worked example:** a blockquote with bold run-in labels (`Goal:`, `Examine:`, `Answer:`, `Output:`, `Do not:`), followed by a "Why this works" bullet for most parts.
- **Anti-pattern catalog:** it does not map one-to-one to the elements. Output destination already had no entry of its own, so a sixth element without one breaks nothing.
- **`patterns/orchestrated-review.md`:** every dispatch owes a Goal-Alignment Note at the end of its output, with an `Answered` line (yes / partial / no) and an `Escalate` line.
- **`workflows/parallel-worktrees.md`:** the only workflow, skill or pattern file that points to the guide. It does so by file name, with no element count or element names.

**Legibility-target:** for-orchestrator-synthesis

### Name-Pattern Audit

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `Room to push back` | element and checklist name | `Goal preamble`, `Output shape`, `Output destination` | `guides/sub-agent-briefing.md:11-15`, `:101-105` | Consistent: noun phrase, spelled the same in the element, checklist, "Why this works" list and index |
| `If this brief looks wrong:` | label in the worked example | `Do not:`, `Output:`, `Examine:` | `guides/sub-agent-briefing.md:24-36` | Consistent: bold run-in label. Existing labels also differ from their element names (`Examine:` for Exact paths) |
| `The six elements of a well-formed prompt` | heading | `The five elements of a well-formed prompt` | same heading on `main` | Consistent. I found no remaining "five elements" or "first five" reference to this guide in `guides/`, `skills/`, `workflows/`, `patterns/`, `global-instructions/`, `test/`, `scripts/`, the root `README.md` or `docs/roadmap.md` |

**Legibility-target:** for-orchestrator-synthesis

### Findings

No findings.

### What Looks Good

- **All five places agree.** The heading, element 6, the checklist, the closing count ("first six") and the index line match, in the same order.
- **The paste line and the tailored example keep the same contract.** Both ask for evidence, put the push-back in place of the answer, call it a complete result, have the sound part done, and exclude hard or tedious work.
- **The example fits its own prompt.** Its premise (one shared auth pipeline) comes from that prompt's Goal line, and the file:line evidence matches its Output line. Because the push-back goes "in place of the answers", it lands at the stated output destination.
- **Compatible with the callers.**
  - `parallel-worktrees.md` needs no edit.
  - The Goal-Alignment Note can still carry a push-back. The one possible misreading, that "in place of the answer" also replaces the note, only matters if the line is later put into that pattern. The research doc already says so in its "For the dev cycle" section.
- **The remaining sections still hold.** Anti-pattern 5 (missing goal preamble) supports the new sentence about short prompts. The "When to dispatch" section does not conflict with the new text.

**Legibility-target:** for-author

### Acceptance criteria (1 to 7 and 9)

| # | Met? | Basis |
|---|---|---|
| 1 | Yes | Line 18 has all three triggers, the evidence request, the sound-part rule and the hard-work exclusion. It is one paste block of several sentences; I read "one-line form" as that |
| 2 | Yes | Lines 38, 46, 106 and 109 |
| 3 | Yes | Line 20 |
| 4 | Yes | Line 11, with a short example that shows it |
| 5 | Yes | `guides/README.md:59` |
| 6 | Yes | The research doc gives 16 paths and the count, and the branch changes none of them. I did not recount; I relied on the fact-check, whose two "mostly accurate" notes do not change this |
| 7 | Yes | The guide grows by a net 9 lines (12 added, 3 removed). No check is added. The advice to the report's reader is what criterion 3 asks for |
| 9 | Yes | The research doc exists and ends with "For the dev cycle", which covers both ignored and misused |

**Legibility-target:** for-orchestrator-synthesis

### Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| – | None | – | – | – |

### Overall Assessment

The change is consistent with the guide's own conventions and with the two files it has to fit. It is additive: prompts written from the five-element version stay valid, and the only workflow that links to the guide is unaffected. Someone copying the paste line or the worked example gets the same instruction either way. From the consistency side, nothing needs fixing before merge.

**Legibility-target:** for-orchestrator-synthesis

## Goal-Alignment Note

- Success criterion (restated verbatim): An API-consistency critique in the format of the api-consistency-reviewer skill, returned as text in your final message.
- Answered: yes. The surface was reviewed and criteria 1 to 7 and 9 were judged.
- Out of scope: criteria 8 and 10, the prompt templates the research doc lists, and the accuracy of its counts (left to the fact-check). I ran no tests and did not read the earlier pass's reports.
- Escalate: nothing.
