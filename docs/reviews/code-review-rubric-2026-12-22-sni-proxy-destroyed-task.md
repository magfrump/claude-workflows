Commit: 00e30e4f
Fact-check runs: 1

# Code Review Rubric

**Scope:** `main...HEAD` (research/sni-proxy-destroyed-task) | **Reviewed:** 2026-12-22 | **Status: 🟡 pass 1 done, fixes made, confirming pass due**

Pass 1 (00e30e4f, a loop pass, full branch) ran one fact-check, the security critic and the performance critic. The branch is one research document; line numbers below are at 00e30e4f.

---

## 🔴 Must Fix

| # | Finding | Domain | Severity | Source | Location | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|---|---|

None.

---

## 🟡 Must Address

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | Line 104 said a grep of the decisions had no matches; it has two, neither relevant | Accuracy | Incorrect (high), doc only | Fact-check 1 | for-author | — | 🟡 Fixed | Fixed in d3354100 |
| A2 | The 15-minute kernel timeout does not cover a path that dies after the end of file is acknowledged | Accuracy | Mostly accurate | Fact-check 2, Security 1, Performance 2 | for-author | — | 🟡 Fixed | Fixed in d3354100: keepalive added to the draft, with a test |
| A3 | The search inventory left out seven transcripts and misnamed a review | Accuracy | Mostly accurate | Fact-check 3 | for-author | — | 🟡 Fixed | Fixed in d3354100 |
| A4 | Only the first 2026-12-15 record says "teardown" | Accuracy | Mostly accurate | Fact-check 4 | for-author | — | 🟡 Fixed | Fixed in d3354100 |
| A5 | No bound on held relays, and exhaustion floods the log; the doc said neither | Security | Medium | Security 1, Performance 2 | for-author | — | 🟡 Fixed | Fixed in d3354100: stated with the measurements; a live upstream that never closes is named as unbounded, with a trigger |
| A6 | A reset does not end both sides while the other side is stalled | Performance | Medium | Performance 1, Security 3 | for-author | — | 🟡 Fixed | Fixed in d3354100: qualified in the table, the short answer and the cost |

---

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | At exhaustion a `FAIL` line names the wrong cause | Security 2, Performance 4 | Low | for-author | — | 🟢 Fixed in d3354100 |
| C2 | The `CLOSE_WAIT` watch has no reader | Security 2, Performance 4 | Low | for-author | — | 🟢 Fixed in d3354100 (called a manual check) |
| C3 | The warning rates are not used in the cost argument | Performance 3 | Low | for-author | — | 🟢 Fixed in d3354100 |
| C4 | Memory per relay not stated | Performance 5 | Informational | for-author | — | 🟢 Fixed in d3354100 |
| C5 | One fixed sleep in the drafted tests | Performance 6 | Informational | for-author | — | 🟢 Fixed in d3354100 |
| C6 | `natural.py` leaves a temp directory | Security 4 | Informational | for-author | — | 🟢 Fixed in d3354100 |

---

## ↩️ Considered Overrides

Scan: full read (a grep of the log for the proxy's file name and the doc's subject)

No prior overrides matched this diff.

---

## ✅ Confirmed Good

| Item | Verdict | Evidence | Source | Legibility-target |
|---|---|---|---|---|
| The state table reproduces, all rows, both modes | ✅ Confirmed | the checker's own extraction of `probe.py`, 20 states in 2 modes | Fact-check, executed | for-orchestrator-synthesis |
| The unmodified proxy drops a half-closed connection with no forced collection | ✅ Confirmed | `natural.py`, 3 runs, 655 to 658 connections | Fact-check, executed | for-orchestrator-synthesis |

---

## ⚠️ Unverified Findings

All findings' evidence resolved.

---

## ⏭️ Skipped Core Critics

| Critic | Reason | Signal |
|---|---|---|
| api-consistency-reviewer | No public surface: one research document; the draft changes no flag, log line shape or signature | `git diff --stat main...HEAD -- docs/working/` shows only the research document |

---

## 🧩 Composition check

| Cluster | File / lines | Fragments | Disposition |
|---|---|---|---|
| 1 | the research doc, 123-125 | A2, A5, C1, C2, C3, C4 | distinct defects: each states its own mechanism and fix; one rewrite of the paragraph covers them |
| 2 | the research doc, 112 and 271 | A6 | the same finding from two critics; one fix |

---

To pass review: all 🔴 items must be resolved. All 🟡 items must be either fixed or
carry a qualifying author note (a discoverable TODO or a concrete revisit trigger; see
"Qualifying author note" in `skills/code-review/references/rubric.md`). 🟢 items are optional.
