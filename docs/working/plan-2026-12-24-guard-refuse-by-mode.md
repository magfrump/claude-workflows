# Plan: the write guard refuses where its question can be lost

- **Goal**: The write guard refuses, in place of asking, in any permission mode where its question is not expected to stop the write, and the texts that say a hook's "ask" overrides a deny rule are corrected.
- **Project state**: this branch delivers the guard change, its tests and its guide text · builds option 3 of the study merged at f41a7d8f · not blocked (cite: docs/working/research-2026-12-24-guard-ask-by-mode.md)
- **Task status**: complete (steps 1 to 5; step 6 is the review record and the brief's status line)

Research: docs/working/research-2026-12-24-guard-refuse-by-mode.md

## Approach

`soft_gate` gets the call's permission mode. When it would ask and the mode is not in `ASK_MODES`, it denies with a text that names the mode and the way on.

## Steps

1. `ASK_MODES`, the shared Bash text and `soft_gate` in the guard (~60 lines).
2. The header's "Modes" part and the #39344 texts the study's section 5 marks (~30 lines).
3. New `test/hooks/guard-ask-modes.bats` (~200 lines); see the new refusals fail on the old guard. The older tests' payloads name a mode (~10 lines).
4. Guides and README (~20 lines).
5. Replay recorded calls through both guards; run real Claude Code with the study's probe.
6. Review through pr-prep; close the brief.

Implementation order: `1 → [2, 3, 4, 5] → 6`

**Estimated context cost**: Research ~90k, Implementation ~40k, Review ~80k
**Actual context cost (post-implementation)**: Research ~120k, Implementation ~50k, Review: see the rubric

## Test specification

| Test case | Expected behavior | Level | Diagnostic expectation |
|---|---|---|---|
| Listed mode, soft write, marked session | ask | unit | mode, session, tool, target, wanted and actual answer |
| Other mode, empty, missing, not a string | deny | unit | the same |
| Mark unreadable | ask in a listed mode, else deny naming the error | unit | the reason |
| Unmarked session, ordinary file, own scratch | no answer in any mode | unit | the same as the first |
| Hard file | the same decision in every mode | unit | the same as the first |
| Refusal texts | name the mode and the way on, and no false way out | unit | the text that lacks or holds the phrase |

## Failure modes considered

`docs/working/pre-mortem-2026-12-24-guard-refuse-by-mode.md`
