Commit: 4cdad66f
Loop closed at 4cdad66f
Fact-check runs: 1, 1, 3
# Code Review Rubric

**Scope:** `fix/counts-refusal-tests-and-comment`, pass 1 full branch `main...HEAD` at 4341c2c9; pass 2 `4341c2c9..687f1d8a` (each k=1 fact-check, three core critics); final confirming pass full branch `main...HEAD` at 4cdad66f (k=3 fact-check, three core critics, submitted-claims check) | **Reviewed:** 2026-12-09 | **Status: ✅ PASSES REVIEW** — single-sample review; absence of findings is not an attestation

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
| A5 | Commit bodies state Opened's source wrongly: 15b761a0 "Opened comes from the cycle's UTC iteration stamp", 83bf05d8 "usually the archiving commit's local date" (final pass) | Documentation | Incorrect (high), commit bodies only | Fact-check final claims 1, 2 (r1, r2, r3) | for-author | — | 🟡 Acknowledged | History cannot be edited without a rewrite; 83bf05d8's and 4cdad66f's bodies each correct the earlier one, and HEAD's comment is right. Revisit trigger: none applies to code; the marker body carries the correction |
| A6 | Research doc :11 quotes the pass-1 comment wording ("usually the same local date"); the comment now says "its opening commit's local date" (final pass) | Documentation | Stale | Fact-check final claim 3 (r2 only); api-consistency final F3 | for-author | — | 🟡 Acknowledged | Loop record; the code comment and figures are right. Revisit trigger: when the shared-row-contract follow-up (C4) is briefed, its research reads this doc and should cite the comment, not :11 |
| A7 | The performance critic's endorsement "on the normal path the branch adds only the linear guard check" is refuted: the tab substitution is also added on every run (2.6 ms today, 151 ms at 10x the archive) | Performance | Incorrect (high), critic prose only | performance final endorsement, refuted by fact-check (submitted claim 13a, executed) | for-author | — | 🟡 Acknowledged | No branch text carries the claim; the code comment already names the substitution's cost and its LC_ALL=C dependency. Revisit trigger: reopen if `counts` takes over 30 s for a weekly window |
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

| C7 | The header's "\037 ... in an entry's heading, Needs line or summary" is broader than the fields the guard reads: a \037 in a third heading part, an extra Needs field or past the summary's 107-byte cut is counted (harmlessly; no field shifts) (final pass) | Fact-check final claim 4 (r1, r2, r3); api-consistency final F1 (Minor) | Mostly accurate / Minor | for-author | — | Won't-Fix: no input is miscounted; revisit with C4, where the row contract decides which fields exist |
| C8 | A \037 inside the heading's ID part names the heading text ("Q-104 x"), not a bare ID (final pass) | Fact-check final claim 5 (r2; r1, r3 as annotation); api-consistency final F2; security final 2 | Mostly accurate / Informational | for-author | — | Won't-Fix: the existing malformed-Needs refusal names such an ID the same way, and `check`'s heading regex refuses the heading |
| C9 | Research doc :12's list of other tab readers omits `archive` (reads only Status, unaffected) (final pass) | Fact-check final claim 6 (r1, r2, r3) | Mostly accurate | for-author | — | Deferred: input to C4's follow-up |
| C10 | A tab inside Status still re-classes an entry silently (`OPEN<TAB>merge-x` counts as a merge, exit 0), on main and HEAD; disclosed in the comment (final pass) | security final 1 | Low | for-author | — | Deferred: pre-existing; with C4 (fix the delimiter in the shared row contract) |
| C11 | Refusal messages print heading text to stderr unescaped (new refusal at `scripts/questions.sh:972`; pre-existing at :979) | security final 2 | Informational | for-orchestrator-synthesis | — | Won't-Fix: agent-written text to the operator's own terminal; constraint S1 |
| C12 | The refusal's ID lookup `r="${entries%%$'\037'*}"` is quadratic in input size even under LC_ALL=C (6 ms today, 2.3 s at 16x); `%` instead of `%%` is linear but names the last stray byte (final pass) | performance final 1 | Informational | for-author | — | Deferred: runs only on the refusal path, at most once per run; revisit if the archive grows 4x |
| C13 | Endorsement wording: main refused an empty-slug entry with no summary already (only the summary case is a behaviour change); a \037 only in the archive is refused after the live file's rows were read (nothing printed) | Submitted claims 11b, 12 (executed) | Mostly accurate | for-orchestrator-synthesis | — | Noted: research doc :8 says only the summary case was silent; no branch text overstates it |
---

## ↩️ Considered Overrides

No prior overrides matched this diff.

---

## ✅ Confirmed Good

| Item | Verdict | Evidence | Source | Legibility-target |
|---|---|---|---|---|
| An entry with an empty slug is refused by ID whether its summary begins `merge-`, is plain, or is absent | ✅ Confirmed | executed probe: exit 1, "no slug in its heading"; bats case 12 passes at HEAD | Submitted claim 11a (security endorsement) | for-orchestrator-synthesis |
| The guard costs 0.03-2.9 ms per file under the script's LC_ALL=C and runs before the substitution | ✅ Confirmed | executed timings at today's size and 10x | Submitted claim 13b | for-orchestrator-synthesis |
| The separator change starts no subprocess and adds no per-row cost | ✅ Confirmed | executed: ~11.5 ms for 401 rows either way | Submitted claim 14 | for-orchestrator-synthesis |
| Each behaviour-change case fails before its fix (missing slug on main; separator byte on 444f5853) and all 16 pass at HEAD; run-tests 76 ok | ✅ Confirmed | executed by r1, r2, r3 | Fact-check final claim 9 | for-orchestrator-synthesis |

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
| 5 | `scripts/questions.sh:961-975` (final) | fact-check final 4, 5, 7; api final F1, F2; security final 1, 2; performance final 1; submitted 12, 13a | distinct defects: guard scope wording (C7), ID-part naming (C8), tab-in-Status residual (C10), stderr echo (C11), lookup cost (C12) each state their own mechanism |
