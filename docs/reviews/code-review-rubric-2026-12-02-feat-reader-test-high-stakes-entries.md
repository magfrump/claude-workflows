Commit: 21cae484
Loop-pass short-circuit: used at 21cae484
Fact-check runs: 1

# Code Review Rubric: feat/reader-test-high-stakes-entries

**Scope:** `git diff 1f326f56...HEAD` (full branch, pass 1 of the review-fix loop, `--loop-pass`): `skills/dev-cycle/SKILL.md`, `test/scripts/build-loop-orchestrator.bats`, `docs/working/research-2026-12-03-reader-test-high-stakes-entries.md`.
**Pass 1:** code-fact-check k=1 (23 claims: 19 Verified, 2 Mostly accurate, 2 Incorrect). Delivery mode: inline-diff-only (one shared patch file). The Incorrect claim sits in the skill's instruction text, which the cycle acts on, so it was counted as a behavioral red and the pass short-circuited before the critics.
**Considered overrides:** no prior overrides matched this diff.
**Agent reports:** returned as messages; this branch lands only its own review record, so the fact-check report is not committed.
**Reviewed:** 2026-12-02 | **Status: 🔴 DOES NOT PASS** — 1 red item unresolved at 21cae484 (fixed at 370c184b, for the next pass to confirm)

## 🔴 Must Fix

| # | Finding | Source | Severity | Location | Status |
|---|---|---|---|---|---|
| R1 | "Step 10's entries (settings faults) are never high stakes": step 10 also files `capped-STEM-N` keep-or-drop entries (`skills/dev-cycle/SKILL.md` step 10, the DISPATCHED-4 bullet) | fact-check claims 20, 5b | Incorrect | `skills/dev-cycle/SKILL.md` step 9; research doc Findings and Gotchas | Fixed at 370c184b (both kinds named, with why neither is tested; test pin updated) |

## 🟡 Must Address

| # | Finding | Source | Severity | Location | Status |
|---|---|---|---|---|---|
| A1 | B10 "quote" was a paraphrase; the step list left out step 1b | fact-check claims 1, 5a | Mostly accurate | research doc :9, :17 | Fixed at 370c184b |
| A2 | The `rg` pattern is case-sensitive (misses "Hard") and names no input | fact-check claim on the step's grep (Verified, with annotation) | Verified (caveat) | `skills/dev-cycle/SKILL.md` step 9 | Fixed at 370c184b (`-i`, "run over the entry alone") |

## 🟢 Consider

None.

## ↩️ Considered Overrides

No prior overrides matched this diff.

## ✅ Confirmed Good

None this pass (short-circuited; ✅ rows are terminal-pass output).

## ⏭️ Skipped Core Critics

| Critic | Reason |
|---|---|
| security-reviewer | loop-pass short-circuit (behavioral red confirmed) |
| performance-reviewer | loop-pass short-circuit (behavioral red confirmed) |
| api-consistency-reviewer | loop-pass short-circuit (behavioral red confirmed) |

## 🧩 Composition check

No multi-source co-located clusters qualified.
