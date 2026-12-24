Commit: 26e12c37
Fact-check runs: 1

# Code Review Rubric

**Scope:** `main...HEAD` (feat/dev-cycle-skill-read-back) | **Reviewed:** 2026-12-23 | **Status: 🟡 IN PROGRESS**: pass 1's findings fixed, confirming pass to come

Pass 1 (26e12c37, a loop pass, full branch): one fact-check run (32 claims), the security critic and the API-consistency critic.

---

## 🔴 Must Fix

| # | Finding | Domain | Severity | Source | Location | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|---|---|

---

## 🟡 Must Address

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | A read-back with a hole in the middle passes the rule's check: only the last sentence is looked for, so a middle range that came back short, or an earlier Read of the tail alone, reads as whole (`skills/dev-cycle/SKILL.md:24`) | Security | Medium | Security 1 | for-author | — | 🟡 Fixed | Whole now means no gap from the copy to the last sentence; a short range is read again, and a gap that stays is a stop. Pinned by the test |
| A2 | The research doc says the commits since ecc696df changed only step 7 | Accuracy | Incorrect (doc only) | Fact-check 6 | for-author | — | 🟡 Fixed | Step 10's bullet and the final message named |
| A3 | "cannot tell" is said to mean a broken script, but a DAY with no record yet prints it too, so the watch could file a false repair item | Accuracy | Mostly accurate | Fact-check 20 | for-author | — | 🟡 Fixed | Both places say which one means "run it again later" |
| A4 | The second test's title says the prompt does not load the skill again, which was seen only up to Claude Code 2.1.337 | Accuracy | Mostly accurate | Fact-check 30, API 3 | for-author | — | 🟡 Fixed | The title names the prompt only |
| A5 | Loose facts in the research doc: a word count, a kept wording listed as a change, "the only place that describes", what the script prints | Accuracy | Mostly accurate | Fact-check 9, 10, 13b, 19 | for-author | — | 🟡 Fixed | Each reworded or removed |

---

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | The test does not pin the check that triggers the second stop, nor the "summary's own mention" clause | API 1 | Minor | for-author | — | 🟢 Fixed: both pinned, each red when removed |
| C2 | The new Wait sentence stands between "with a loop running" and "With none running" | API 2 | Informational | for-author | — | 🟢 Fixed: moved after the paragraph's second wakeup |
| C3 | The test titles do not open with `SKILL.md` as their neighbours do | API 3 | Informational | for-author | — | 🟢 Fixed |

---

## ↩️ Considered Overrides

Scan: pre-filter, 169 of 1150 rows

| Override (PR ref / Date) | Prior finding | Original → Override | Reason | This run's treatment |
|---|---|---|---|---|
| `feat/dev-cycle-owner-facing-fixes` / 2026-11-26 | The skill's text grows, read once per iteration | 🟢 Consider → Won't-Fix | the critic recommended accepting it | Inherited: this branch adds about 1,100 characters; not re-flagged |

---

## ✅ Confirmed Good

Left to the confirming pass (a loop pass skips Stage 2.5).

---

## ⚠️ Unverified Findings

All findings' evidence resolved.

---

## ⏭️ Skipped Core Critics

| Critic | Reason | Signal |
|---|---|---|
| performance-reviewer | Prose and two small tests that read one file; no logic, query or dependency change | `git diff --stat main...HEAD`: SKILL.md, one `.bats` file, one research doc |

---

## 🧩 Composition check

| Cluster | File / lines | Fragments | Disposition |
|---|---|---|---|
| 1 | `test/scripts/build-loop-orchestrator.bats:1831-1853` | A4, C1, C3 | distinct defects: a title's claim, an unpinned clause, a naming form |

---

To pass review: all 🔴 items must be resolved. All 🟡 items must be either fixed or
carry a qualifying author note (a discoverable TODO or a concrete revisit trigger; see
"Qualifying author note" in `skills/code-review/references/rubric.md`). 🟢 items are optional.
