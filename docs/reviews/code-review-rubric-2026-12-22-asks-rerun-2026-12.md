Commit: 9be64be4
Fact-check runs: 1

# Code Review Rubric

**Scope:** `main...HEAD` (research/asks-rerun-2026-12) | **Reviewed:** 2026-12-22 | **Status: 🟡 CONDITIONAL PASS** — 0 red; 10 amber fixed after pass 1, not yet re-reviewed

Pass 1 (9be64be4, a loop pass) ran one fact-check, the security critic and the API-consistency critic.

---

## 🔴 Must Fix

| # | Finding | Domain | Severity | Source | Location | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|---|---|

None in any pass.

---

## 🟡 Must Address

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | Said Q-482's search misses the two slips because their briefs lack the words; it reads cycle records, which list them as an enforcement-file review | Accuracy | Incorrect (high), doc only | Fact-check 1 | for-author | — | 🟡 Fixed | Reworded in 3 places |
| A2 | The drafted Q-482 test "any path the brief names" would not match the two briefs it cites | Accuracy | Incorrect (high), doc only | Fact-check 2 | for-author | — | 🟡 Fixed | Now the paths the criteria tell the loop to change |
| A3 | Q-469 and Q-486 also change the override log, so candidate 2b+2c removes 2 asks and, with 2e, 3 | Accuracy | Mostly accurate | Fact-check 3 | for-author | — | 🟡 Fixed | Counts corrected in 5 places |
| A4 | "The bars sit above every value" is false for half of the second bar | Accuracy | Mostly accurate | Fact-check 4 | for-author | — | 🟡 Fixed | Reworded |
| A5 | Q-468 overwrote the shared reports too | Accuracy | Mostly accurate | Fact-check 5 | for-author | — | 🟡 Fixed | Added |
| A6 | The drafted check reads a failed `floor` call as "refused" and so clears the brief | Security | Medium | Security 1 | for-author | — | 🟡 Fixed | `walk` and `case` now mean the check failed; the setup is spelled out |
| A7 | The drafted check names no source for a review brief's paths, nor the arguments | API | Inconsistent | API 1 | for-author | — | 🟡 Fixed | Source and arguments named |
| A8 | Candidate [16] both waits for a slip and may ride with another unit | API | Inconsistent | API 2 | for-author | — | 🟡 Fixed | Riding removed, with the reason |
| A9 | Forced merge entries go uncounted once Q-446 closes | API | Inconsistent | API 3 | for-author | — | 🟡 Fixed | The Interim says what the closing step adds; blind spots listed in section 8 |
| A10 | Condition 1 lost its sources and dating rule | API | Inconsistent | API 5, Security 2 | for-author | — | 🟡 Fixed | Restored, with commands |

---

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | Condition 1's source list dropped | Security 2 | Low | for-author | — | 🟢 Fixed with A10 |
| C2 | Decision 040's trigger silenced until the watch is filed, with no bound | Security 3 | Low | for-author | — | 🟢 Fixed |
| C3 | Entries left out of condition 3 are not recorded; dated line's contents open | Security 4, API 7 | Low, Minor | for-author | — | 🟢 Fixed |
| C4 | Condition 4 cannot see a pause caused by load | Security 5 | Informational | for-author | — | 🟢 Fixed (section 8 says so) |
| C5 | "First further slip" outlives Q-482's ten records | API 4 | Minor | for-author | — | 🟢 Fixed |
| C6 | No stated end for the new watch | API 6 | Minor | for-author | — | 🟢 Fixed |
| C7 | Roadmap notes not ready to paste | API 8 | Minor | for-author | — | 🟢 Fixed |
| C8 | "Three research docs" not named in the entry | API 9 | Minor | for-author | — | 🟢 Fixed |

---

## ↩️ Considered Overrides

No prior overrides matched this diff.

---

## ✅ Confirmed Good

| Item | Verdict | Evidence | Source | Legibility-target |
|---|---|---|---|---|
| The count tables of sections 3, 4 and 8 reproduce | ✅ Confirmed | appendix command A run as printed; `scripts/questions.sh counts` over 8 windows | Fact-check 6 to 13, 19, 20, 24 | for-orchestrator-synthesis |
| Nine entries were held by no path rule | ✅ Confirmed | `floor` run over all 26 branches' changed paths | Fact-check 14 | for-orchestrator-synthesis |

---

## ⚠️ Unverified Findings

All findings' evidence resolved.

---

## ⏭️ Skipped Core Critics

| Critic | Reason | Signal |
|---|---|---|
| performance-reviewer | Prose only: one research document, no logic, query or dependency change; no fact-check claim in its domain | `git diff --stat main...HEAD -- docs/working/` shows only the research document |

---

## 🧩 Composition check

| Cluster | File / lines | Fragments | Disposition |
|---|---|---|---|
| 1 | the research doc, the drafted Q-482 lines | A2, A6, A7 | composed: one rewrite of the drafted text names the path source, the arguments and the failed-check case together |
| 2 | the research doc, the drafted watch's condition 1 | A10, C1 | the same finding from two critics; one fix |

---

To pass review: all 🔴 items must be resolved. All 🟡 items must be either fixed or
carry a qualifying author note (a discoverable TODO or a concrete revisit trigger; see
"Qualifying author note" in `skills/code-review/references/rubric.md`). 🟢 items are optional.
