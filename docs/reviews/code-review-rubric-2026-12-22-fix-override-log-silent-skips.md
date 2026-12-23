Commit: 78a24e95
Loop-pass short-circuit: used at c5fc0674
Fact-check runs: 1, 3
# Code Review Rubric

**Scope:** pass 2 (iteration 2 of 3, run as a confirming pass: full branch `main...78a24e95`, three fact-check runs, all core critics); pass 1 was a loop pass at c5fc0674 | **Reviewed:** 2026-12-22 | **Status: 🟡 CONDITIONAL PASS**: every red and amber row is fixed; the fixes wait for pass 3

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
| A3 | The research doc says the old copy of the script runs until the next release; today's image has no copy, so reviews read in full | Documentation | Incorrect (high), doc only | Fact-check claim 20a (pass 1) | for-author | — | Fixed: f1d02740 | — |
| A4 | A log line holding two dated rows (joined by \f, a lone \r or U+2028, or by a missing final newline before an append) is judged as one row by the first PR ref, so a second row reached only by `branch` or `nopath` is not printed, with exit 0 (`scripts/override-log-prefilter.py` read_rows). Convergence: fact-check + security + api-consistency | Correctness (H2) | Incorrect (medium confidence); Low (security); Minor (api-consistency) | Fact-check claim 14b, security F1, api-consistency F1 (executed) | for-author | — | Fixed: 10a7c481 | — |
| A5 | `docs/working/research-2026-12-14-override-log-prefilter.md`, the design doc the script's header cites, still states the `\|---` gap as open | Documentation | Stale; Minor | Fact-check claim 21, api-consistency F2 | for-author | — | Fixed: 10a7c481 | — |
| A6 | The research doc's "To repeat" recipe names the branch; its case numbers hold only at a30c6f42 | Documentation | Stale | Fact-check claims 10a, 10b | for-author | — | Fixed: 10a7c481 | — |

---

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | The research doc says the log has one `\|---` line; it has one after `## Entries` and one in the format table above | Fact-check claim 10b | Mostly accurate | for-author | — | Fixed: f1d02740 |
| C2 | Commit a30c6f42's message says any other non-blank undated line refuses (true below the header only) and that a row lost its end (only when the tail started `\|---`) | Fact-check claim 26a | Mostly accurate | for-author | — | Won't-Fix: override-log row 2026-12-22 (C2) |
| C3 | Commit f1d02740's message says the old `splitlines()` "read" a row above the header; it saw the row and refused the log | Fact-check claim 19 | Mostly accurate | for-author | — | Won't-Fix: override-log row 2026-12-22 (C3) |
| C4 | A renamed header column, or a formatter-spaced `\| --- \|` line, is refused with a reason that can mislead (HEADER_RE, RULE_RE) | api-consistency-reviewer F3 | Informational | for-author | — | Won't-Fix: override-log row 2026-12-22 (C4) |
| C5 | A dated row above the `## Entries` heading, and prose without `\|` between it and the table, are skipped with exit 0 | security-reviewer F2, fact-check claim 14b | Informational | for-author | — | Won't-Fix: override-log row 2026-12-22 (C5) |
| C6 | One malformed log line makes every later pass read the whole log (about 123,000 tokens) until the line is repaired | performance-reviewer F1 | Informational | for-orchestrator-synthesis | — | Won't-Fix: override-log row 2026-12-22 (C6) |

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

Rows come with pass 3. Two critic endorsements (in-line separators on or above the header refuse; HEADER_RE and RULE_RE run in linear time) are pending execution verification there.

---

## ⚠️ Unverified Findings

All findings' evidence resolved.

---

## ⏭️ Skipped Core Critics

All core critics ran; no skips applied. (Pass 1 skipped the three critics by the loop-pass short-circuit. No contextual critic matched: outside `docs/reviews/` the diff is under 500 lines in 7 files.)

---

## 🧩 Composition check

| Cluster | File / lines | Fragments | Disposition |
|---|---|---|---|
| 1 | `scripts/override-log-prefilter.py:136-154` | fact-check 14b, security F1 and F2, api-consistency F1, performance F1 | distinct defects: each fragment states its own mechanism and fix; the first three convergent ones are one row, A4 |
