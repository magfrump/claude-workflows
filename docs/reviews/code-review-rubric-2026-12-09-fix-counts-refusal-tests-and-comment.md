Commit: 4341c2c9
Fact-check runs: 1
# Code Review Rubric

**Scope:** `fix/counts-refusal-tests-and-comment`, pass 1 full branch `main...HEAD` at 4341c2c9 (k=1 fact-check, three core critics; loop pass, Stage 2.5 skipped) | **Reviewed:** 2026-12-09 | **Status: 🟡 FIXES PENDING RE-REVIEW** (every row below fixed in the commit after 4341c2c9; the next pass reviews that range)

---

## 🔴 Must Fix

None.

---

## 🟡 Must Address

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | The new `archive_dates` comment says "An entry's Opened is written from the cycle's UTC iteration stamp" as a rule (`scripts/questions.sh:888-889`); 180 of the 186 entries added across UTC midnight carry the local date, only Q-227, Q-228, Q-416 to Q-419 the UTC date. Same claim in the research doc :11 and commit 15b761a0's body | Documentation | Incorrect (high), comment/doc only | Fact-check claims 5, 11b, 15b; api-consistency F2 (Minor) | for-author | — | ✅ Fixed | Comment now: Opened is usually the same local date, the cycle has written some from its UTC stamp (Q-416), so the two can disagree by a day; research doc corrected. 15b761a0's body cannot be edited (no rewrite of history); the fix commit's body states the correction |
| A2 | A literal `\037` in Status or the slug shifts fields with no refusal: Status `OPEN\037merge-x` counted as a merge, exit 0 (`scripts/questions.sh:962-963`), against the header contract "a Status other than OPEN or ANSWERED stops the count"; the research doc's residual note said such shifts are refused | Correctness / documentation | Incorrect (high) on the doc; Minor on the code | Fact-check claim 8 (executed); api-consistency F1 (Minor); security F1 (Informational) | for-author | — | ✅ Fixed | A file holding a `\037` now stops the count (`die "$file holds a \037 byte, counts' field separator; nothing counted"`), with a bats case that fails on the pass-1 script; header contract and research doc updated |

---

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | The research doc's failure-pattern grep hit list omits FP-199 and FP-208 (both delimiter-handling, neither about IFS collapse) | Fact-check claim 7 | Mostly accurate | for-author | — | Fixed |
| C2 | A tab typed inside a field still cuts it short (slug `sl<TAB>ug` reads as `sl`); same on main; the new comment's "each field keeps its place" read as covering that | security F2 | Informational | for-author | — | Fixed (comment now says a tab inside a field still splits it and `check` refuses that) |
| C3 | `${entries//$'\t'/$'\037'}` is superlinear and cheap (3 ms) only under the script's `LC_ALL=C` (`scripts/questions.sh:84`); quadratic under a UTF-8 locale (1.1 s today) | performance 1 | Low | for-author | — | Fixed (comment ties the line to `LC_ALL=C`) |
| C4 | `counts` now reads the shared `parse_entries` row by field position while `check`, `index` and `open` still collapse an empty slug (`check`'s own missing-slug line has the FP-209 shape; `open` prints the summary in the slug column) | api-consistency F3 | Informational | for-orchestrator-synthesis | — | Deferred: other subcommands are out of the brief's scope; for the cycle to route (fix the delimiter in the shared row contract) |

---

## ↩️ Considered Overrides

No prior overrides matched this diff.

---

## ✅ Confirmed Good

None on a loop pass (Stage 2.5 runs on the final pass).

---

## ⚠️ Unverified Findings

All findings' evidence resolved.

---

## ⏭️ Skipped Core Critics

All core critics ran; no skips applied.

---

## 🧩 Composition check

| Cluster | File / lines | Fragments | Disposition |
|---|---|---|---|
| 1 | `scripts/questions.sh:959-963` | fact-check 8, api F1, security F1, security F2, performance 1 | distinct defects: the `\037` collision (A2), the tab-in-field residual (C2) and the locale cost (C3) each state their own mechanism and fix |
| 2 | `scripts/questions.sh:886-893` | fact-check 11b, api F2 | distinct defects: one finding (A1), restated |
