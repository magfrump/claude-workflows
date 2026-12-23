Commit: bbf646dc
Fact-check runs: 1, 3

# Code Review Rubric

**Scope:** `main...HEAD` (research/asks-rerun-2026-12) | **Reviewed:** 2026-12-22 | **Status: 🟡 CONDITIONAL PASS** — 0 red; all 18 amber fixed, the last 8 not yet re-reviewed

Pass 1 (9be64be4, a loop pass) ran one fact-check, the security critic and the API-consistency critic. Pass 2 (bbf646dc, full branch) ran three fact-checks and the same two critics; A11 to A18 and C9 to C14 are its findings. The drafted Q-482 lines that A2, A6, A7 and A13 to A18 are about were then replaced by a separate watch.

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
| A11 | Said the gap tripped both fired conditions; condition 2 stays over its bar without the gap (26 for 31), and the nine unforced entries are the other cause | Accuracy | Incorrect (high), doc only | Fact-check 1 of pass 2 (1 of 3 runs) | for-author | — | 🟡 Fixed | Corrected in sections 1, 3.3 and 3.6 |
| A12 | A gap can shift the approved share (0.65 against 0.71) | Accuracy | Mostly accurate | Fact-check 2 | for-author | — | 🟡 Fixed | Said in 3.3 and 8 |
| A13 | The drafted Q-482 test does not leave out the brief file, so read strictly it never fires | Accuracy | Mostly accurate | Fact-check 3 (2 of 3 runs) | for-author | — | 🟡 Fixed | Draft replaced; the new check leaves it out |
| A14 | The rider rule was stated incompletely | Accuracy | Mostly accurate | Fact-check 4 | for-author | — | 🟡 Fixed | Reworded |
| A15 | The drafted path check prints `free` when the library did not load | Security | Medium | Security 1 | for-author | — | 🟡 Fixed | The new block stops with `check failed`; run from the wrong directory and in zsh |
| A16 | The Q-482 lines give one brief two follow-ups, and one firing would end both counts | API | Inconsistent | API 1 | for-author | — | 🟡 Fixed | Q-482 is left unchanged; a separate watch instead |
| A17 | A by-choice brief with a plain record label is seen by neither test | API | Inconsistent | API 2, Security 2 | for-author | — | 🟡 Fixed | The new watch reads every merge entry, whatever the labels |
| A18 | "Every brief an `8.` line names" pulls in old briefs; the window's start is unstated | API | Inconsistent | API 3, Security 3 | for-author | — | 🟡 Fixed | The new watch counts merge entries opened on or after its own date |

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
| C9 | Self-merge being off also forces review | Security 4 | Low | for-author | — | 🟢 Fixed |
| C10 | `cannot tell` cannot be settled; paths named only in a goal are missed | API 4 | Minor | for-author | — | 🟢 Fixed (the diff is read, not the brief) |
| C11 | The Q-446 hand-off covers one ending and sets no bar | API 5 | Minor | for-author | — | 🟢 Fixed |
| C12 | Condition 1 lost two clarifying clauses | API 6 | Minor | for-author | — | 🟢 Fixed |
| C13 | Conditions 3 and 4 swap meaning against Q-381 | API 7 | Minor | for-author | — | 🟢 Fixed |
| C14 | The decision 040 fallback is in no pasted text | API 8 | Minor | for-author | — | 🟢 Fixed |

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
