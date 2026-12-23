Commit: c5fc0674
Loop-pass short-circuit: used at c5fc0674
Fact-check runs: 1
# Code Review Rubric

**Scope:** pass 1 (loop pass): full branch `main...c5fc0674` | **Reviewed:** 2026-12-22 | **Status: 🟡 CONDITIONAL PASS**: the red is fixed; the critics have not run yet

---

## 🔴 Must Fix

| # | Finding | Domain | Severity | Source | Location | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|---|---|
| R1 | A dated row behind an in-line separator (\f, lone \r, U+2028) on a non-table line between `## Entries` and the table header goes unread with exit 0 and "no row reaches this diff"; the old script refused it. A row on the header line itself is printed but not counted | Correctness (H2) | Incorrect (high confidence) | Fact-check claim 21b (executed) | `scripts/override-log-prefilter.py` read_rows | for-author | 2026-12-15 row for rubric A1 (Defer): the gap this unit fixes | Fixed: f1d02740 |

---

## 🟡 Must Address

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | The script header's exit-2 list leaves out the missing-heading and missing-header refusals | Documentation | Mostly accurate | Fact-check claim 21a | for-author | — | Fixed: f1d02740 | — |
| A2 | `skills/code-review/SKILL.md` overview names only a refusal; Step 3.5 also reads in full on a crash, a missing copy or a scope that is not a git range | Documentation | Mostly accurate | Fact-check claim 24 | for-author | — | Fixed: f1d02740 | — |
| A3 | The research doc says the old copy of the script runs until the next release; today's image has no copy, so reviews read in full | Documentation | Incorrect (high), doc only | Fact-check claim 20a | for-author | — | Fixed: f1d02740 | — |

---

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | The research doc says the log has one `\|---` line; it has one after `## Entries` and one in the format table above | Fact-check claim 10b | Mostly accurate | for-author | — | Fixed: f1d02740 |
| C2 | Commit a30c6f42's message says any other non-blank undated line refuses (true below the header only) and that a row lost its end (only when the tail started `\|---`) | Fact-check claim 26a | Mostly accurate | for-author | — | Won't-Fix: override-log row 2026-12-22 |

---

## ↩️ Considered Overrides

Scan: pre-filter, 355 of 1099 rows

(Run by hand from main's copy of the script, cd7435d0; no copy is installed. The rows below are those naming the script.)

| Override (PR ref / Date) | Prior finding | Original → Override | Reason | This run's treatment |
|---|---|---|---|---|
| `feat/override-log-prefilter` / 2026-12-15 | `read_rows` skips `\|---` lines and splits with `splitlines()` (rubric A1) | 🟡 Must Address → Defer | Owner's Q-484 [2]: merge, then fix in a follow-up unit | This unit is that follow-up |
| `feat/override-log-prefilter` / 2026-12-14 and 2026-12-15 (16 other rows) | match rules, output size, timings, commit messages, `Scan:` line | per row | per row | Inherited, not re-raised |

---

## ✅ Confirmed Good

Loop pass: rows come with the final pass.

---

## ⚠️ Unverified Findings

All findings' evidence resolved.

---

## ⏭️ Skipped Core Critics

| Critic | Reason | Signal |
|---|---|---|
| security-reviewer, performance-reviewer, api-consistency-reviewer | loop-pass short-circuit (behavioral red confirmed) | Fact-check claim 21b |

---

## 🧩 Composition check

No multi-source co-located clusters qualified.
