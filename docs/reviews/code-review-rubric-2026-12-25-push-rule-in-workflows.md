Commit: 8f652e9f
Fact-check runs: 1

# Code Review Rubric

**Scope:** `git diff main...HEAD` at 8f652e9f (pass 1, `--loop-pass`, full branch) | **Reviewed:** 2026-12-25 | **Status: 🟡 CONDITIONAL PASS** — pass 1's rows are closed; the confirming pass is still to run

F-numbers are the findings in `docs/working/research-2026-12-25-post-hoc-review-slim-global.md`.

---

## 🔴 Must Fix

None.

---

## 🟡 Must Address

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | The push sentence left out the rule's limit "while the PR is a draft" (`workflows/pr-prep.md`, the "GitHub PR" path) | Approval rule | Inconsistent; Low; Mostly accurate | API consistency 1. Convergence: security 2 + fact-check 23 | for-author | — | ✅ Fixed in the commit that adds this row | — |
| A2 | Three summaries said every open PR is listed, but step 1 now leaves out earlier refreshes' own (`workflows/branch-strategy.md` step 1 and "Done when", `workflows/pr-prep.md` step 1b) | Docs | Mostly accurate; Minor | Fact-check 19 + API consistency 2 | for-author | — | ✅ Fixed in the commit that adds this row | — |
| A3 | "Two lines beyond F1 to F8 changed": two quick-reference lines are not named by F1 to F8 either (commit 8f652e9f's message; research doc) | Docs | Mostly accurate | Fact-check 3 | for-author | — | ✅ Fixed in the research doc; Accepted-immutable in the commit message | Override-log row |
| A4 | "Eight places where the text around the rule is wrong": only five of the eight concern the rule (commit 8f652e9f's message; research doc) | Docs | Mostly accurate | Fact-check 1 | for-author | — | ✅ Fixed in the research doc; Accepted-immutable in the commit message | Override-log row |
| A5 | The branch-strategy router was said to point at the approval rules; it states only the shared-branch approval (research doc) | Docs | Mostly accurate | Fact-check 7 | for-author | — | ✅ Fixed in the commit that adds this row | — |
| A6 | Steps 3 and 5 of the refresh paste a PR's branch name into `git fetch` and `git merge`; git allows `;` and `$(…)` in one, so a name from outside could run a command (`workflows/branch-strategy.md`; older text) | Shell safety | Medium, executed | Security 1 | for-author | — | Deferred: override-log row | Older than this branch and outside the brief. Follow-up named in the research doc's "For the dev cycle". Revisit when the refresh steps are next edited, or when a repo that uses them takes PRs from outside authors |

---

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | Step 7 told the later refresh to report on a PR that its own list hides | API consistency 3 | Minor | for-author | — | Fixed: the sentence now names an earlier refresh's PR |
| C2 | The sample approval prompt assumes a draft PR, which "Done when" makes optional | API consistency 4 | Minor | for-author | — | Fixed: the lead-in says to leave it out |
| C3 | The stale-branch step rebases, then links to a section silent on the force-push | API consistency 5 + security 3 | Minor | for-author | — | Fixed in "Opening a PR" |
| C4 | The filter also dropped an ordinary PR from a branch such as `dev-refresh-docs` | API consistency 6 | Informational | for-author | — | Fixed: the filter needs a digit after the prefix |

---

## ↩️ Considered Overrides

Scan: pre-filter, 181 of 1192 rows

No prior overrides matched this diff.

---

## ✅ Confirmed Good

Left to the confirming pass; routed endorsement claims are not run on a loop pass.

---

## ⚠️ Unverified Findings

All findings' evidence resolved.

---

## ⏭️ Skipped Core Critics

| Critic | Reason | Signal |
|---|---|---|
| performance-reviewer | Text only, no logic that runs at any scale | `git diff --stat`: seven Markdown files and the research doc; no fact-check claim about performance |

---

## 🧩 Composition check

| Cluster | File / lines | Fragments | Disposition |
|---|---|---|---|
| 1 | `workflows/pr-prep.md:28` | fact-check 23, API 1, security 2 | distinct defects: one defect, stated in full by each |
| 2 | `workflows/branch-strategy.md:231-240` | fact-check 18 and 19, API 2 and 6 | distinct defects: a summary's wording and the filter's width |
| 3 | `workflows/branch-strategy.md:330-384` | fact-check 20 to 22, API 3 and 4, security 1 | distinct defects: each names its own sentence and fix |

---

To pass review: all 🔴 items must be resolved. All 🟡 items must be either fixed or
carry a qualifying author note (a discoverable TODO or a concrete revisit trigger; see
"Qualifying author note" in `skills/code-review/references/rubric.md`). 🟢 items are optional.
