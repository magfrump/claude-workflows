Commit: d1551d1f
Loop-pass short-circuit: used at c5fc0674
Fact-check runs: 1, 3, 3
# Code Review Rubric

**Scope:** pass 3 (iteration 3 of 3, confirming pass: full branch `main...d1551d1f`, three fact-check runs, all core critics); pass 1 was a loop pass at c5fc0674, pass 2 a full pass at 78a24e95 | **Reviewed:** 2026-12-22 | **Status: ✅ PASSES REVIEW** — single-sample review; absence of findings is not an attestation. The last three ambers were fixed after this pass, in b74eb930, which changes comments and the research doc only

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
| A7 | The script header says any line that is not one dated row refuses, and that an unread row is never "no rows"; a row joined to a dated one passes when its own date is missing or not `YYYY-MM-DD`, and if only `branch` or `nopath` reaches it, it is not printed, exit 0 (DATED_RE, `scripts/override-log-prefilter.py`). A narrower form of A4. Convergence: fact-check + security + api-consistency | Correctness (H2), as documented | Incorrect (medium confidence); Informational (security); Minor (api-consistency) | Fact-check claim 14 (executed), security F1, api-consistency F1 | for-author | — | Fixed: b74eb930 | The header now states the limit; the security and API critics and all three replicates offer that wording as a fix. The shape itself stays: C7 |
| A8 | The research doc says the old script skipped a `\|---` line "wherever it stood"; only below the table header | Documentation | Mostly accurate | Fact-check claim 6a | for-author | — | Fixed: b74eb930 | — |
| A9 | HEADER_RE's comment says nothing else may stand on the header line; it accepts any cells of letters and spaces | Documentation | Mostly accurate | Fact-check claim 16 | for-author | — | Fixed: b74eb930 | — |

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
| C7 | The code still reads the A7 shape as one row; with a form feed as the joiner the script at cd7435d0 refused it, with a missing newline it did not | Fact-check claim 14 | Informational | for-author | — | Won't-Fix: override-log row 2026-12-22 (C7) |

---

## ↩️ Considered Overrides

Scan: pre-filter, 360 of 1104 rows

(Run by hand; no copy is installed. The script at cd7435d0 and this branch's print the same rows. The rows below are those naming the script, without this loop's own six.)

| Override (PR ref / Date) | Prior finding | Original → Override | Reason | This run's treatment |
|---|---|---|---|---|
| `feat/override-log-prefilter` / 2026-12-15 | `read_rows` skips `\|---` lines and splits with `splitlines()` (rubric A1) | 🟡 Must Address → Defer | Owner's Q-484 [2]: merge, then fix in a follow-up unit | This unit is that follow-up |
| `feat/override-log-prefilter` / 2026-12-14 and 2026-12-15 (16 other rows) | match rules, output size, timings, commit messages, `Scan:` line | per row | per row | Inherited, not re-raised |

---

## ✅ Confirmed Good

| Item | Verdict | Evidence | Source | Legibility-target |
|---|---|---|---|---|
| A dated row behind an in-line separator on or above the table header makes the script exit 2 | ✅ Confirmed | `scripts/override-log-prefilter.py` — `elif "\|" in line:` and `HEADER_RE.fullmatch(line)`; FC claim 20 (executed, all three replicates) | security-reviewer (pass 2), fact-check | for-orchestrator-synthesis |
| HEADER_RE and RULE_RE fail in linear time on a near-miss line | ✅ Confirmed | FC claim 21 (executed, all three replicates): about 7 ms at 800,000 characters | performance-reviewer (pass 2), fact-check | for-orchestrator-synthesis |
| Output on the real log is byte-identical to the cd7435d0 script's on five merged ranges | ✅ Confirmed | FC claim 11 (executed): 6977b1a4, 20ad388c, 209ecfdb, 411fa72c, 54f4eb4c | fact-check | for-orchestrator-synthesis |
| Each new bats case but the CR LF one fails on the code before its fix, and all 14 pass at d1551d1f | ✅ Confirmed | FC claims 10 and 18 (executed) | fact-check | for-orchestrator-synthesis |

Pass 3's security report routes two more endorsements (15 refusals of built logs; the suite and the real-log run). They got no Stage 2.5 run of their own: FC claims 18 and 20 executed the suite and most of those shapes, and no row above rests on the rest.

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
| 1 | `scripts/override-log-prefilter.py:136-154` | fact-check 14b, security F1 and F2, api-consistency F1, performance F1 | distinct defects: each fragment states its own mechanism and fix; the convergent ones are one row, A4 |
| 2 | `scripts/override-log-prefilter.py:26-30`, `:155` | fact-check 14, security F1, api-consistency F1 (pass 3) | distinct defects: one convergent finding, each fragment states it whole: A7 |

---

## Loop outcome

Review converged in 3 iterations; 1 Must Fix resolved, 9 Must Address resolved. `Loop closed at` is not set, because comments and the research doc changed after the pass.
