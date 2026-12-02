Commit: 684c34b7
Fact-check runs: 1
# Code Review Rubric

**Scope:** `feat/review-fix-discipline`, full branch `main...684c34b7` (pass 1, `--loop-pass`, delivery mode: self-read) | **Reviewed:** 2026-12-01 | **Status: 🟡 CONDITIONAL PASS** — 7 amber item(s) awaiting resolution or justification

Pass 1: fact-check k=1 (`docs/reviews/code-fact-check-report-review-fix-discipline-pass1.md`), security (`docs/reviews/security-review-2026-12-01-review-fix-discipline.md`), api-consistency (`docs/reviews/api-consistency-review-2026-12-01-review-fix-discipline.md`). Full scope (no earlier rubric for this branch). Delivery mode was self-read although the diff alone (about 28 KB) was inside the 25k-token budget: each agent ran `git diff main...HEAD` at the same pinned commit instead of receiving it pasted.

---

## 🔴 Must Fix

No red findings.

---

## 🟡 Must Address

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | The counter's owner is "the loop instance" in the unchanged per-loop paragraph and "the branch" in the new one; "Only a split's new branch starts a fresh counter" also contradicts the reset for an unrelated branch (`workflows/review-fix-loop.md`, § Hard cap, the per-loop paragraph and the counter-carry paragraph) | API consistency | Inconsistent; Mostly accurate | api-consistency A1, fact-check claim 25 | for-author | — | Fixed in the pass-1 fix commit (the commit after b3f0b794) | — |
| A2 | "0R+0A" in SKILL.md short-circuit mechanics 4 and 5 is a second, stricter exit statement beside the workflow's exit condition 2, against the brief's goal of one exit rule (`skills/code-review/SKILL.md`, First-red short-circuit) | API consistency | Inconsistent; Informational | api-consistency A2, security 3, fact-check escalation | for-author | — | Fixed in the pass-1 fix commit (the commit after b3f0b794) | — |
| A3 | Stage 1 keeps decision 031's across-pass resampling argument for k=1 without its proviso (more than one clean pass) or its replacement; and the research doc says row 63's k=3 final pass supplies "a second, replicated draw", which holds for the fact-check only, not the critics (`skills/code-review/SKILL.md`, Stage 1 "Replication is loop-aware"; research doc, "For the dev cycle") | API consistency / Security | Inconsistent; Mostly accurate; Low | api-consistency A3, fact-check claim 15, security 1 | for-author | — | Fixed in the pass-1 fix commit (the commit after b3f0b794) | — |
| A4 | The rubric's record-finding list (rubric, research doc, override-log rows) leaves out commit messages, which the workflow's fix-discipline list and the evidence's record class include (`skills/code-review/references/rubric.md`, "Findings about the loop's own records") | API consistency | Mostly accurate; Minor | fact-check claim 20, api-consistency A4 | for-author | — | Fixed in the pass-1 fix commit (the commit after b3f0b794) | — |
| A5 | The research doc's `Failure-pattern grep:` line names a grep that returns other IDs and misses FP-199 to FP-201, and describes all five as narrowed first fixes; only FP-197 and FP-198 are (research doc, Gotchas) | Fact-check | Incorrect (high), doc only | fact-check claim 5 | for-author | — | Fixed in the pass-1 fix commit (the commit after b3f0b794) | — |
| A6 | The research doc's size line says "outside tests" but the count also leaves out `docs/` (research doc, Design notes, the Size line) | Fact-check | Mostly accurate | fact-check claim 8 | for-author | — | Fixed in the pass-1 fix commit (the commit after b3f0b794) | — |
| A7 | Commit 684c34b7's message says the new suite "pins all of the above"; the two riders are not pinned | Fact-check | Mostly accurate | fact-check claim 27 | for-author | — | Accepted-immutable | Commit 684c34b7 sits below this loop's commits, and the loop may not rewrite its branch; override-log row of 2026-12-01 (`feat/review-fix-discipline`). The research doc's Verification section states what the suite pins. |

---

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | The record-finding tier's tell names what a reader does, but records also hold lines a pass or gate reads (the `Commit:` stamp, marker lines, `Fact-check runs:`), which a "typo" reading could demote (`skills/code-review/references/rubric.md`, the same paragraph) | security 2 | Low | for-author | — | Fixed in the pass-1 fix commit (the commit after b3f0b794) |
| C2 | The carried counter names no place to read it from; `Fact-check runs:` restarts after `Loop closed at` (`workflows/review-fix-loop.md`, the counter-carry paragraph) | api-consistency A5 | Minor | for-author | — | Fixed in the pass-1 fix commit (the commit after b3f0b794) |
| C3 | Mechanic 6's consequence clause says "so the marker carries forward" after adding the `Fact-check runs:` line (`skills/code-review/SKILL.md`, First-red short-circuit mechanic 6) | api-consistency A6 | Informational | for-author | — | Fixed in the pass-1 fix commit (the commit after b3f0b794) |

---

## ↩️ Considered Overrides

No prior overrides matched this diff.

---

## ✅ Confirmed Good

| Item | Verdict | Evidence | Source | Legibility-target |
|---|---|---|---|---|
| Every new link resolves | ✅ Confirmed | `#exit-conditions-iterations-13` → `### Exit conditions (iterations 1–3)`; `#fix-discipline` → `## Fix discipline`; `SKILL.md#step-1-determine-scope` → `### Step 1: Determine scope` (fact-check claims 14, 23, static, scope covers the slugs) | fact-check | for-orchestrator-synthesis |
| No instruction file states a clean-pass count after the branch | ✅ Confirmed | `rg` over `workflows/`, `skills/`, `guides/`, `global-instructions/`, `AGENTS.md`, `CLAUDE.md` finds none (fact-check claim 12, executed) | fact-check | for-orchestrator-synthesis |
| The new pin fails without the change | ✅ Confirmed | all 5 cases fail on the four files at 1ef81488; case 5 fails when a clean-pass count is appended (fact-check claim 9, executed) | fact-check | for-orchestrator-synthesis |

---

## ⚠️ Unverified Findings

All findings' evidence resolved.

---

## ⏭️ Skipped Core Critics

| Critic | Reason | Signal |
|---|---|---|
| performance-reviewer | No corroborating evidence in domain | fact-check made no performance claim; the diff is workflow and skill prose plus two bats files with fixed-string greps and no loops or queries |

---

## 🧩 Composition check

| Cluster | File / lines | Fragments | Disposition |
|---|---|---|---|
| 1 | `skills/code-review/SKILL.md`, Stage 1 replication paragraph | fact-check 15, api-consistency A3, security 1 | distinct defects merged into one row (A3): each states its own mechanism and fix; no unstated root |
| 2 | `workflows/review-fix-loop.md`, § Hard cap counter paragraphs | fact-check 24, 25, api-consistency A1, A5 | distinct defects: A1 is the owner conflict, C2 the missing source |
| 3 | `skills/code-review/references/rubric.md`, record-finding paragraph | fact-check 20, api-consistency A4, security 2 | distinct defects: A4 is list membership, C1 is lines machinery reads |

---

To pass review: all 🔴 items must be resolved. All 🟡 items must be either fixed or
carry a qualifying author note (a discoverable TODO or a concrete revisit trigger; see
"Qualifying author note" in `skills/code-review/references/rubric.md`). 🟢 items are optional.
