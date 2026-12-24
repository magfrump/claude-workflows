Commit: 91bab84c
Fact-check runs: 1, 3

# Code Review Rubric

**Scope:** `main...HEAD` (feat/dev-cycle-skill-read-back) | **Reviewed:** 2026-12-23 | **Status: 🟡 IN PROGRESS**: pass 2's findings fixed, last confirming pass to come

Pass 1 (26e12c37, a loop pass, full branch): one fact-check run (32 claims), the security critic and the API-consistency critic.
Pass 2 (91bab84c, a confirming pass, full branch): three fact-check runs (27 merged claims, 85% agreement) and the same two critics. It raised A6 to A10 and C4 to C7.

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
| A6 | The research doc says any other "cannot tell" means a broken script, but one of them also comes when only sessions without a dev cycle were summarized, so the watch could file a needless repair item (`docs/working/research-2026-12-23-dev-cycle-skill-read-back.md:96`, `:119`) | Accuracy | Incorrect (doc only) | Fact-check pass 2, claim 20 (r1 Incorrect, r2 Mostly accurate, r3 Verified) | for-author | — | 🟡 Fixed | Each message now has its own meaning and action |
| A7 | The watch compares the ranges the script prints, which are what was asked for, not what came back; a `+page` range has no end | Accuracy | Mostly accurate | Fact-check pass 2, claim 21 | for-author | — | 🟡 Fixed | Step 4 says what to look up |
| A8 | "the installer's own test" checks that the image holds the file: no test does | Accuracy | Mostly accurate | Fact-check pass 2, claim 19 | for-author | — | 🟡 Fixed | Says what the tests cover and what they do not |
| A9 | The test comment says that what the rule names is where it says, but step 9's land was not checked | Accuracy | Mostly accurate | Fact-check pass 2, claim 8 | for-author | — | 🟡 Fixed | Asserted; red when reworded |
| A10 | "under 3%" is the design's saving, not the skill's cost | Accuracy | Mostly accurate | Fact-check pass 2, claim 24 | for-author | — | 🟡 Fixed | Reworded |

---

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | The test does not pin the check that triggers the second stop, nor the "summary's own mention" clause | API 1 | Minor | for-author | — | 🟢 Fixed: both pinned, each red when removed |
| C2 | The new Wait sentence stands between "with a loop running" and "With none running" | API 2 | Informational | for-author | — | 🟢 Fixed: moved after the paragraph's second wakeup |
| C3 | The test titles do not open with `SKILL.md` as their neighbours do | API 3 | Informational | for-author | — | 🟢 Fixed |
| C4 | The wakeup sentence separates "Otherwise every thread waits" from the case it negates | API pass 2, 1 | Minor | for-author | — | 🟢 Fixed: moved to the first mention of a wakeup |
| C5 | The new tests flatten text without the neighbours' `tr -s ' '` | API pass 2, 2 | Informational | for-author | — | 🟢 Fixed |
| C6 | A Read whose output has left the conversation still counts as "Read" | Security pass 2, 1 | Informational | for-author | — | 🟢 Fixed: "and can still see", pinned |
| C7 | After a failed read-back the rules for the next wakeup are in the missing text | API pass 2, 3 | Informational | for-orchestrator-synthesis | — | 🟢 Accepted: needs the image's own file unreadable; the final message still tells the owner, and the critic recommends no change |

---

## ↩️ Considered Overrides

Scan: pre-filter, 172 of 1150 rows

| Override (PR ref / Date) | Prior finding | Original → Override | Reason | This run's treatment |
|---|---|---|---|---|
| `feat/dev-cycle-owner-facing-fixes` / 2026-11-26 | The skill's text grows, read once per iteration | 🟢 Consider → Won't-Fix | the critic recommended accepting it | Inherited: this branch adds about 1,100 characters; not re-flagged |

---

## ✅ Confirmed Good

Left to the last confirming pass.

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
| 1 | `docs/working/research-2026-12-23-dev-cycle-skill-read-back.md:94-119` | A3, A6, A7 | distinct defects: which message means what, and what a printed range shows |
| 2 | `test/scripts/build-loop-orchestrator.bats:1831-1853` | A4, A9, C1, C3, C5 | distinct defects: a title's claim, unpinned text, naming and flattening form |

---

To pass review: all 🔴 items must be resolved. All 🟡 items must be either fixed or
carry a qualifying author note (a discoverable TODO or a concrete revisit trigger; see
"Qualifying author note" in `skills/code-review/references/rubric.md`). 🟢 items are optional.
