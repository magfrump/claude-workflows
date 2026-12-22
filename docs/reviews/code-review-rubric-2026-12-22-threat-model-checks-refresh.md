Commit: 09132088
Fact-check runs: 1

# Code Review Rubric

**Scope:** `main...HEAD` (research/threat-model-checks-refresh) | **Reviewed:** 2026-12-22 | **Status: 🟡 IN PROGRESS** — pass 1 of the loop, no red; its fixes await the confirming pass

Pass 1 (09132088, a loop pass) ran one fact-check (28 claims, 22 Verified), the security critic and the API-consistency critic. "Doc" is `docs/working/research-2026-12-22-threat-model-checks-refresh.md`; line numbers are those at the pass that found the row. The agents returned their reports as messages; this rubric holds their findings.

---

## 🔴 Must Fix

| # | Finding | Domain | Severity | Source | Location | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|---|---|

No red items.

---

## 🟡 Must Address

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | Doc:3 leaves the November doc's §5 script line and closing note in force; both repeat the wrong "bound changed" claim. It also does not say that R2's trigger changes | Accuracy + consistency | Incorrect (doc only) / Inconsistent | Fact-check 1, API 2 | for-author | — | 🟡 Fixed | Both named as replaced; a new script line given |
| A2 | Doc:183 says the guard refuses `2>&1`; it does not | Accuracy | Incorrect (doc only) | Fact-check 25a | for-author | — | 🟡 Fixed | Example dropped |
| A3 | Doc:28 "the one real change" overlooks in-place edits to the deny rules and the guard | Accuracy | Mostly accurate | Fact-check 4b | for-author | — | 🟡 Fixed | Reworded, with two commits |
| A4 | Doc:28 the listed searches do not give the two sandbox commits, and one returns two | Accuracy | Mostly accurate | Fact-check 5 | for-author | — | 🟡 Fixed | Command added; "take the older" |
| A5 | Doc:82 "never for a Bash write" is too strong | Accuracy | Mostly accurate | Fact-check 12b | for-author | — | 🟡 Fixed | Reworded |
| A6 | Doc:160 plan line 109 also names F21 | Accuracy | Mostly accurate | Fact-check 23 | for-author | — | 🟡 Fixed | Added |
| A7 | Doc:91 prints a token held in a `url.<address>.insteadOf` key name | Security | Medium | Security 1 | for-author | — | 🟡 Fixed | Masked with `sed`; tried on a planted fake |
| A8 | Doc:86-98 reads good when the token is in the remote URL | Security | Medium | Security 2 | for-author | — | 🟡 Fixed | A count that prints no URL; tried on a planted fake. SSH agent and askpass variables added |
| A9 | Doc:100-107 drops the November doc's warning that a push by URL leaves no trace | Security | Medium | Security 3 | for-author | — | 🟡 Fixed | Limits line restored and widened |
| A10 | Doc:86-98 "the container holds nothing" is shown for one session, though `GH_TOKEN` is a launch option | Security | Medium | Security 4 | for-author | — | 🟡 Fixed | Bound limited to the session; a question for the owner added |
| A11 | Doc:39 shows neither the hook's matcher nor whether its script exists | Security | Medium | Security 5 | for-author | — | 🟡 Fixed | Matcher printed, `ls -l` added |
| A12 | Doc:127 contradicts the R8 row's trigger, which stays in force | Consistency | Inconsistent | API 1 | for-author | — | 🟡 Fixed | C8 now says how the two relate |
| A13 | Doc:60 cites Q-483 as the approval; the open entry is Q-487 | Consistency | Inconsistent | API 3 | for-author | — | 🟡 Fixed | Q-487 named, and what the warning does |

---

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | "No output" checks do not say that an error means "not checked" | Security 6 | Low | for-author | — | 🟢 Fixed |
| C2 | Untracked files git does not ignore are outside C2.4; per-worktree config is outside C2.3 | Security 7 | Informational | for-author | — | 🟢 Fixed for the first; the second needs a planted setting, out of scope under constraint S1 (`docs/constraints.md`: gates guard against honest slips, not a hostile author) |
| C3 | "Outside the sandbox" label brings back the word the doc corrects | API 4 | Minor | for-author | — | 🟢 Fixed |
| C4 | C8's start date breaks the "last walkthrough" rule | API 5 | Minor | for-author | — | 🟢 Fixed |
| C5 | S-numbers, steps 4 and 4b, Q-103 and Q-457 not glossed | API 6 | Minor | for-author | — | 🟢 Fixed |
| C6 | Two wordings of R2's bound, one unmarked | API 7 | Informational | for-author | — | 🟢 Fixed |

---

## ↩️ Considered Overrides

No prior overrides matched this diff.

---

## ✅ Confirmed Good

To be filled by the confirming pass.

---

## ⚠️ Unverified Findings

All findings' evidence resolved.

---

## ⏭️ Skipped Core Critics

| Critic | Reason | Signal |
|---|---|---|
| performance-reviewer | Prose only: one research document, no logic, query or dependency change | `git diff --stat` shows only `docs/working/research-2026-12-22-threat-model-checks-refresh.md` |

---

## 🧩 Composition check

| Cluster | File / lines | Fragments | Disposition |
|---|---|---|---|
| 1 | doc:3, 165 | Fact-check 1, API 2 | same finding from two sources (A1) |
| 2 | doc:86-98 | Security 1, 2, 4; fact-check 13 | distinct defects: each names its own mechanism and fix |

---

To pass review: all 🔴 items must be resolved. All 🟡 items must be either fixed or
carry a qualifying author note (a discoverable TODO or a concrete revisit trigger; see
"Qualifying author note" in `skills/code-review/references/rubric.md`). 🟢 items are optional.
