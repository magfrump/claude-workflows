Commit: 6afd43e7

# Security Review: research/fix-drift-unverified-claim-score (final confirming pass)

(Returned as a message by the security-reviewer agent of the final pass; saved by the orchestrator, condensed.)

**Scope:** `git diff 73dcbd30..6afd43e7`, 21 files: the four Python scripts in full, `searches.sh.txt` / `searches.txt`, the research doc's security-adjacent claims, and the seven pass-1 review files (checked for secrets and personal data).
**Date:** 2026-12-15

## Trust Boundary Map

- B1: replay model replies → `extract-replay-rows.py` regex split and `json.load` → `replay-rows.json`.
- B2: `replay-rows.json` + hand-written `replay-verdicts.tsv` → `build-replay-table.py` vocabulary/coverage checks → `replay-scored.tsv`.
- B3: scored TSVs → `appendix.py` `cell()` → markdown appendix.
- B4: operator CLI paths → read-mode `open()` → stdout only.
- B5: fixed SHAs in `searches.sh.txt` → read-only git → `searches.txt`.
- B6: the doc's "For the dev cycle" claims → owner and dev cycle → future briefs.

Model text enters only as data; nothing executes, fetches, writes files or unpickles; nothing gates, reviews or bounds a change, so H1 does not apply.

## Findings

#### 1. Stale side finding: `harness-feedback.py pending` already exits 3 for an unreadable file on main

**Severity:** Informational
**Location:** `docs/working/research-2026-12-15-fix-drift-unverified-claim-score.md:198` (also :165)
**Evidence:** doc :198 "`scripts/harness-feedback.py`'s docstring says `pending` exits 3 on an unreadable file; the code exits 2 for a permission-denied one (see Gotchas)."; `git show 73dcbd30:scripts/harness-feedback.py`: `except OSError as exc:   # a file this process may not open`
**Confidence:** High
**Legibility-target:** for-author

True at 847b9f6f, but 95ec963b1 (2026-11-26, an ancestor of 73dcbd30) added the `OSError` branch, so the bullet hands the cycle a defect that no longer exists. Recommendation: drop the bullet, or say the gap existed at 847b9f6f and was fixed in 95ec963b1.

#### 2. Model text reaches the markdown appendix with only `|` escaped

**Severity:** Informational
**Location:** `runs/fix-drift-unverified-score-2026-12-15/appendix.py:13-15`
**Evidence:** `s = " ".join(s.split()).replace("|", "\\|")`
**Confidence:** High
**Legibility-target:** for-orchestrator-synthesis

Only inert placeholder tags (`<model>`, `<N>`, `<ext>`, `<report>`) reach the output; frozen data, read locally. No change needed for a one-off script.

## Endorsement Claims

- The four scripts import only `csv`, `json`, `sys`, `os`, `re`, `glob`, `collections`, `datetime`, `fractions`; no subprocess, `os.system`, eval/exec, pickle, yaml or network module (read-static).
- Every `open()` is read mode; output goes to stdout (read-static).
- `searches.sh.txt` passes only fixed literals to read-only git commands, under `set -eu` (read-static).
- The diff adds no credentials, tokens, keys, email addresses or home-directory paths, including the pass-1 review files (executed grep; one session scratch path in the pass-1 fact-check report, not a secret).
- The doc's S1 statement matches `docs/constraints.md` on main (executed).

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---|---|---|---|---|
| 1 | Stale side finding: `pending` exits 3 on main since 95ec963b1 | Informational | B6 | doc :198 (:165) | High |
| 2 | Model text in the appendix with only `|` escaped (inert) | Informational | B3 | appendix.py:13-15 | High |

## Overall Assessment

Research-only change with no security reason to block the merge. The one item worth acting on is a correctness point: the stale side finding at :198.

## Goal-Alignment Note
- Success criterion (restated verbatim): "a security review in the skill's format, returned as your final message."
- Answered: yes
- Out of scope: the numbers' correctness; the pre-existing replay envelopes; operator git config (S1); f6793415's message.
- Escalate: nothing
- Decisions I made: checked the side finding against main as well as 847b9f6f, because the doc presents it as current work for the cycle.
