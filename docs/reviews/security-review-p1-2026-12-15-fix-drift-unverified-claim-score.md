Commit: f6793415

# Security Review: research/fix-drift-unverified-claim-score

(Returned as a message by the security-reviewer agent of review pass 1; saved by the orchestrator, condensed.)

**Scope:** `git diff 73dcbd30..HEAD`: 12 added files: four Python scripts under `runs/fix-drift-unverified-score-2026-12-15/` (`appendix.py`, `build-replay-table.py`, `extract-replay-rows.py`, `rates.py`; the orchestrator's brief said five), their TSV/JSON/txt data, and the research doc.
**Date:** 2026-12-15

## Trust Boundary Map

- B1: replay model replies (`raw-envelope.json` `result`, `findings.json`) → `extract-replay-rows.py` regex split and `json.load` → `replay-rows.json` → `replay-scored.tsv`.
- B2: scored TSVs (model claim text, loop record text) → `appendix.py` `cell()` (whitespace collapse, `|` escape, 140-character cut) → markdown appendix in the research doc.
- B3: operator CLI paths → `open()` in all four scripts → local reads; output to stdout only.

Model text and agent-written records enter as data; no sink executes, fetches or deserializes beyond `json.load`.

## Findings

No findings.

## Untested bypass candidates (rendering only, tested against the committed data)

- Backticks in 30 replay claims; the 140-character cut can leave an unclosed code span.
- One raw `<ext>` (R08) reaches the appendix unescaped (`appendix.md.txt:77`).
- No `\|` sequence in any claim, so no table split.

## Endorsement Claims (read-static)

- The four scripts import only `csv`, `json`, `sys`, `os`, `re`, `glob`, `collections`, `fractions`; no subprocess, `os.system`, eval/exec, pickle, yaml or network module.
- Every script writes only to stdout; every `open()` is read mode.
- The docstrings say to run with `python3 -I`; no `.py` in the run dir shadows a stdlib name.
- The doc's statement that S1 lacks "concurrency between sessions and outside parties' text" matches `docs/constraints.md` on main.
- The `harness-feedback.py pending` exit-code side finding opens nothing at its one shell caller: `scripts/lib/board-collect.sh:152` treats any rc other than 0 or 3 as "feedback UNREADABLE".

## Primitive sweep

`open()` at `appendix.py:10`, `build-replay-table.py:32,34`, `extract-replay-rows.py:16-17`, `rates.py:12`: operator-chosen local paths, read-only, hand-run: cleared. `json.load`: plain types only: cleared. Markdown interpolation in `appendix.py:35-36,45-46` through `cell()`: rendering only: cleared.

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---|---|---|---|---|
| none | No findings | n/a | n/a | n/a | n/a |

## Overall Assessment

Research-only change: hand-run scripts reading committed JSON/TSV and printing to stdout; no subprocess, network, eval or unsafe deserialization; nothing touches a gate, hook or enforcement file, so H1 does not come into play. Nothing here is a security reason to block the merge.

## Goal-Alignment Note
- Success criterion (restated verbatim): "a security review in the skill's format, returned as your final message."
- Answered: yes
- Out of scope: the numbers' correctness (fact-check); `harness-feedback.py` beyond its one caller; the pre-existing replay directory.
- Escalate: nothing
- Decisions I made: treated committed model output as model text, not outside parties' text under S1; did not execute the scripts (the fact-check reports they regenerate).
