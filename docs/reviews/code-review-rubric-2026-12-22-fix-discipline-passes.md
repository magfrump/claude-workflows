Commit: 80416c5d
Fact-check runs: 1

# Code Review Rubric

**Scope:** `main...HEAD` (research/fix-discipline-passes) | **Reviewed:** 2026-12-22 | **Status: 🟡 CONDITIONAL PASS** — pass 1's fixes wait for the confirming pass

Pass 1 (80416c5d, a loop pass over the whole branch) ran one fact-check, the security, performance and tech-debt critics. The agents returned their reports as messages, so this rubric is the record.

---

## 🔴 Must Fix

| # | Finding | Domain | Severity | Source | Location | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|---|---|

None in any pass.

---

## 🟡 Must Address

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | The script dropped every row whose ID letter is not R, A, C or D, without a word: 13 new-side and 18 old-side rows in bf101977, 999a9f3e and c62c12bc | Accuracy | Incorrect (high), doc only | Fact-check claim 11; tech-debt D2 | for-author | — | ✅ Fixed | Any letter is read; rows whose ID is not understood are listed (none) |
| A2 | 94b16ee1 did commit all three passes; the script did not follow the rubric's rename | Accuracy | Incorrect (high), doc only | Fact-check claims 12, 18 | for-author | — | ✅ Fixed | Earlier names are read too |
| A3 | Candidate 3 as worded reaches 8 loops and 9 passes, not 7 and 7 | Accuracy | Incorrect (high), doc only | Fact-check claim 23 | for-author | — | ✅ Fixed | All candidates are replayed over all 50 loops. This showed that 3b and 5 each lose a red |
| A4 | "At cap, so no pass read the last fixes" is false for f6571bd0 | Accuracy | Incorrect (high), doc only | Fact-check claim 8 | for-author | — | ✅ Fixed | The last pass must have raised rows |
| A5 | Figures that shift with A1 and A2; the record tier's exception left out; the board loop's five-number line; the 12-01 window; "fixed them"; "near 760" | Accuracy | Mostly accurate | Fact-check claims 3, 6, 9, 16, 21, 25, 29 | for-author | — | ✅ Fixed | Reworded or recounted |
| A6 | The lever ends a loop after fixes no critic reads; in 6dbe468b those fixes changed the merge gate | Security | Medium | Security 1 | for-author | — | ✅ Fixed | Guarded files are excluded, and fixes that change an executable line |
| A7 | Both critic rows the lever would lose are security ones, and the bar tolerated more | Security | Medium | Security 2 | for-author | — | ✅ Fixed | Said in the table and the stress test; the bar is tighter and the unseen rows are read by hand |
| A8 | The watch's filter took an empty or unknown Source for the fact-check | Security | Medium | Security 3; tech-debt D1 | for-author | — | ✅ Fixed | A row must name the fact-check and nothing else; unclear Sources are counted (14, none in the five loops) |
| A9 | The rule cannot tell silent critics from absent ones | Security | Medium | Security 4 | for-author | — | ✅ Fixed | Each core critic needs a report or a recorded skip |
| A10 | "The data arrives free" hid a wait of weeks, and the watch had no end | Performance | Medium | Performance 1; tech-debt D4 | for-author | — | ✅ Fixed | Wait stated, five loops, ends after 100 |
| A11 | 7c60c192's pass 7 found a gap in the checkout guard, tiered as wording, which the lever would have missed | Accuracy | Medium | Orchestrator, on reading the unseen rows | for-author | — | ✅ Fixed | The reason for the guarded-file condition |

---

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | Git failures were ignored and counts still printed | Security 5; tech-debt D2 | Low | for-author | — | 🟢 Fixed |
| C2 | The saving counted passes, not fact-check runs | Performance 2 | Low | for-author | — | 🟢 Fixed |
| C3 | "About 25 seconds" is the best case | Performance 3 | Informational | for-author | — | 🟢 Fixed |
| C4 | Most blame calls come from rows that name no file | Performance 4 | Informational | for-author | — | 🟢 Won't-Fix: within the brief's minute |
| C5 | Two output lines changed order between runs | Performance 5 | Informational | for-author | — | 🟢 Fixed |
| C6 | A second rubric parser beside `scripts/lib/rubric-check.sh` | Tech-debt D3 | Low | for-orchestrator-synthesis | — | 🟢 Won't-Fix: a one-off that needs cells the shared parser does not give |
| C7 | A Severity cell opening with "Incorrect" hides a critic's Medium | Tech-debt D5 | Low | for-author | — | 🟢 Fixed: the watch reads the rows by hand |
| C8 | Git reads honour the checkout's config | Security 6 | Informational | for-orchestrator-synthesis | — | 🟢 Out of scope (constraint S1: gates defend against honest slips) |

---

## ↩️ Considered Overrides

No prior overrides matched this diff.

---

## ✅ Confirmed Good

| Item | Verdict | Evidence | Source | Legibility-target |
|---|---|---|---|---|

Pending the confirming pass.

---

## ⚠️ Unverified Findings

All findings' evidence resolved.

---

## ⏭️ Skipped Core Critics

| Critic | Reason | Signal |
|---|---|---|
| api-consistency-reviewer | No public surface: one research document; no exported name, schema, flag or config key changes | `git diff --stat main...HEAD` shows only the research document |

---

## 🧩 Composition check

| Cluster | File / lines | Fragments | Disposition |
|---|---|---|---|
| 1 | the research doc, the drafted exit rule | A6, A7, A8, A9, A11 | distinct defects: each names its own missing condition; one rewrite of the draft carries all |

---

To pass review: all 🔴 items must be resolved. All 🟡 items must be either fixed or
carry a qualifying author note (a discoverable TODO or a concrete revisit trigger; see
"Qualifying author note" in `skills/code-review/references/rubric.md`). 🟢 items are optional.
