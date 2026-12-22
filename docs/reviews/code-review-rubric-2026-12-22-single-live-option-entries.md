Commit: a4b6d300
Fact-check runs: 1

# Code Review Rubric

**Scope:** `48f27327...HEAD` (research/single-live-option-entries) | **Reviewed:** 2026-12-22 | **Status: 🟡 CONDITIONAL PASS** — pass 1 of at most 3; all rows fixed, fixes not yet reviewed

Pass 1 ran one fact-check, the security critic and the API-consistency critic. "Doc" is `docs/working/research-2026-12-22-single-live-option-entries.md`; its line numbers are those at a4b6d300.

---

## 🔴 Must Fix

| # | Finding | Domain | Severity | Source | Location | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|---|---|

No red items.

---

## 🟡 Must Address

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | Doc:254 says Q-462's entry did not mention 43d30b21; it does, as the commit the suite passed at | Accuracy | Incorrect (doc only) | Fact-check 25 | for-author | — | 🟡 Fixed | Reworded |
| A2 | Doc:71 "no other rule holding the work" omits the review-file naming rule | Accuracy | Mostly accurate | Fact-check 10 | for-author | — | 🟡 Fixed | Named, with Q-466's five shared reports |
| A3 | Doc:12, :284 leave out Q-487's partial floor slip | Accuracy | Mostly accurate | Fact-check 13b | for-author | — | 🟡 Fixed | Added as a third case |
| A4 | The "pick" point is applied more narrowly than written (Q-465, Q-462, Q-488) | Accuracy | Mostly accurate / Inconsistent | Fact-check 15, API 3 | for-author | — | 🟡 Fixed | Points redefined; table, counts and examples redone |
| A5 | REASON does not yield the worked example, since the floor refuses Q-491's review files | Accuracy | Mostly accurate | Fact-check 23 | for-author | — | 🟡 Fixed | REASON may name a gate rule only from a gate line |
| A6 | The unreviewed-code command misses hand-resolved merges and side branches | Security | Medium | Security 1 | for-author | — | 🟡 Fixed | `--remerge-diff` command added; side branches listed as a limit |
| A7 | Leaving out all of `docs/` hides an unreviewed deliverable (Q-466, Q-467) and constraint edits | Security | Medium | Security 2 | for-author | — | 🟡 Fixed | Only `docs/reviews/` and `docs/working/` are left out, and a document deliverable is counted |
| A8 | REASON can deny a refusal the gate just made | Security | Medium | Security 3 | for-author | — | 🟡 Fixed | `deny` lines come first; no claim about rules the gate did not print |
| A9 | The final-message clause builds the batch block the doc rejects, and drops what would merge | Security + API | Medium | Security 4, API 9 | for-author | — | 🟡 Fixed | The plain line stays; open points added only when there are any |
| A10 | A skipped or silent marker reads as "none"; loop claims unattributed; settled answers have no source rule | Security | Medium | Security 5 | for-author | — | 🟡 Fixed | "not checked", "the loop says", and default-branch answers only |
| A11 | "Your call: none" reads as clearance | API | Inconsistent | API 1 | for-author | — | 🟡 Fixed | Renamed to "Open points" |
| A12 | REASON is false in a repo whose policy is review | API | Inconsistent | API 2 | for-author | — | 🟡 Fixed | Policy case added |
| A13 | "pick" ignores step 7's test for a pick that needs the owner | API | Inconsistent | API 4 | for-author | — | 🟡 Fixed | Tied to [4] being offered |
| A14 | An entry with an open point loses its "why me" | API | Inconsistent | API 5 | for-author | — | 🟡 Fixed | The line always ends with REASON |
| A15 | No permitted command prints a floor verdict for a review brief, so "would have shown this" overclaims | API | Inconsistent | API 6 | for-author | — | 🟡 Fixed | Claim withdrawn; the roadmap Idea is named as the fix |

---

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | STAMP used without a hex and ancestor check | Security 6 | Low | for-author | — | 🟢 Fixed |
| C2 | Quoted owner answers in running text | Security 7 | Informational | for-author | — | 🟢 Fixed |
| C3 | `unread` has two meanings | API 7 | Minor | for-author | — | 🟢 Fixed |
| C4 | The same commit named under two points | API 8 | Minor | for-author | — | 🟢 Fixed |
| C5 | Change list misses the owner profile's Register text; nothing schedules the falsifier | API 10 | Minor | for-orchestrator-synthesis | — | 🟢 Fixed |
| C6 | `show` lacks the signature pin | API 11 | Informational | for-author | — | 🟢 Fixed |

---

## ↩️ Considered Overrides

No prior overrides matched this diff.

---

## ✅ Confirmed Good

Left to the final pass.

---

## ⚠️ Unverified Findings

All findings' evidence resolved.

---

## ⏭️ Skipped Core Critics

| Critic | Reason | Signal |
|---|---|---|
| performance-reviewer | Prose only: one research document, no logic, query or dependency change | `git diff --stat` shows only `docs/working/research-2026-12-22-single-live-option-entries.md` |

---

## 🧩 Composition check

No multi-source co-located clusters qualified.

---

To pass review: all 🔴 items must be resolved. All 🟡 items must be either fixed or
carry a qualifying author note (a discoverable TODO or a concrete revisit trigger; see
"Qualifying author note" in `skills/code-review/references/rubric.md`). 🟢 items are optional.
