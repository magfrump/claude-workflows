Commit: 687f1d8a
Fact-check runs: 1, 1
# Code Review Rubric

**Scope:** `fix/counts-refusal-tests-and-comment`, pass 1 full branch `main...HEAD` at 4341c2c9; pass 2 `4341c2c9..687f1d8a` (each k=1 fact-check, three core critics; loop passes, Stage 2.5 skipped) | **Reviewed:** 2026-12-09 | **Status: 🟡 FIXES PENDING RE-REVIEW** (pass-2 rows fixed in the commit after 687f1d8a; the final confirming pass reviews the full branch)

---

## 🔴 Must Fix

None.

---

## 🟡 Must Address

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | The new `archive_dates` comment says "An entry's Opened is written from the cycle's UTC iteration stamp" as a rule (`scripts/questions.sh:888-889`); 180 of the 186 entries added across UTC midnight carry the local date, only Q-227, Q-228, Q-416 to Q-419 the UTC date. Same claim in the research doc :11 and commit 15b761a0's body | Documentation | Incorrect (high), comment/doc only | Fact-check claims 5, 11b, 15b; api-consistency F2 (Minor) | for-author | — | ✅ Fixed | Comment now: Opened is usually the same local date, the cycle has written some from its UTC stamp (Q-416), so the two can disagree by a day; research doc corrected. 15b761a0's body cannot be edited (no rewrite of history); the fix commit's body states the correction |
| A2 | A literal `\037` in Status or the slug shifts fields with no refusal: Status `OPEN\037merge-x` counted as a merge, exit 0 (`scripts/questions.sh:962-963`), against the header contract "a Status other than OPEN or ANSWERED stops the count"; the research doc's residual note said such shifts are refused | Correctness / documentation | Incorrect (high) on the doc; Minor on the code | Fact-check claim 8 (executed); api-consistency F1 (Minor); security F1 (Informational) | for-author | — | ✅ Fixed | A file holding a `\037` now stops the count (`die "$file holds a \037 byte, counts' field separator; nothing counted"`), with a bats case that fails on the pass-1 script; header contract and research doc updated |

| A3 | The new `cmd_counts` comment and research doc :21 say `check` refuses a tab inside a field; a tab in Status (`OPEN<TAB>merge-x`) passes `check` (rc 0) and `counts` counts it as a merge (rc 0), same as on main (pass 2) | Documentation | Incorrect (high), comment/doc only | Fact-check p2 claims 4b, 9c (executed); api-consistency p2 F1 (Minor); security p2 F1 (Informational) | for-author | — | ✅ Fixed | Comment and research doc now say a tab in Status passes `check` too and is not covered, as on main; the miscount goes with the shared-row-contract follow-up (C4), since a tab in a summary is legitimate |
| A4 | Commit 83bf05d8's body says Opened is "usually the archiving commit's local date"; it is the opening commit's date, and the comment's "that same local date" read the same way (pass 2) | Documentation | Incorrect (high), commit body; Mostly accurate, comment | Fact-check p2 claims 8, 12a; api-consistency p2 F3 (Minor) | for-author | — | ✅ Fixed | Comment now says "its opening commit's local date"; 83bf05d8's body cannot be edited, the fix commit's body corrects it |
---

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | The research doc's failure-pattern grep hit list omits FP-199 and FP-208 (both delimiter-handling, neither about IFS collapse) | Fact-check claim 7 | Mostly accurate | for-author | — | Fixed |
| C2 | A tab typed inside a field still cuts it short (slug `sl<TAB>ug` reads as `sl`); same on main; the new comment's "each field keeps its place" read as covering that | security F2 | Informational | for-author | — | Fixed (comment now says a tab inside a field still splits it and `check` refuses that) |
| C3 | `${entries//$'\t'/$'\037'}` is superlinear and cheap (3 ms) only under the script's `LC_ALL=C` (`scripts/questions.sh:84`); quadratic under a UTF-8 locale (1.1 s today) | performance 1 | Low | for-author | — | Fixed (comment ties the line to `LC_ALL=C`) |
| C4 | `counts` now reads the shared `parse_entries` row by field position while `check`, `index` and `open` still collapse an empty slug (`check`'s own missing-slug line has the FP-209 shape; `open` prints the summary in the slug column) | api-consistency F3 | Informational | for-orchestrator-synthesis | — | Deferred: other subcommands are out of the brief's scope; for the cycle to route (fix the delimiter in the shared row contract) |

| C5 | The `\037` guard scans only `parse_entries`' fields: it refuses a summary-only `\037` (which shifts nothing) and ignores one in a body line; the header said "a file ... that holds a \037 byte" (pass 2) | Fact-check p2 claims 4a, 7, 9b; api-consistency p2 F2; security p2 F2 | Mostly accurate / Minor | for-author | — | Fixed (header and comment now say "in an entry's heading, Needs line or summary" and name the summary case) |
| C6 | The `\037` refusal named only the file, with no locator, and `check` is silent on a summary-borne `\037` (pass 2) | api-consistency p2 F4 | Informational | for-author | — | Fixed (the refusal now names the entry's ID) |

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
| 3 | `scripts/questions.sh:960-970` (pass 2) | fact-check p2 4b, 9b, 9c; api p2 F1, F2, F4; security p2 F1, F2 | distinct defects: the tab-in-Status gap (A3) and the guard's scope (C5, C6) each state their own mechanism and fix |
| 4 | `scripts/questions.sh:886-895` (pass 2) | fact-check p2 8, 12a; api p2 F3 | distinct defects: one finding (A4), restated |
