Commit: 064f4614
Fact-check runs: 1

# Code Review Rubric

**Scope:** main...HEAD (full branch) | **Reviewed:** 2026-12-23 | **Status: 🟡 CONDITIONAL PASS** — every amber fixed in the commit that added this file, except A4 (a commit message, which cannot be edited); the confirming pass is still to come

Iteration 1 of 3 (`--loop-pass`). One fact-check run and the api-consistency critic, each reading one shared block. A self-eval of the workflow ran beside them.

---

## 🔴 Must Fix

None.

---

## 🟡 Must Address

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | The research doc said each fixture has one surviving option; the old skill-arm reports keep four each | Docs | Incorrect (doc only) | Fact-check 6 | for-author | — | ✅ Fixed | In the commit that adds this row |
| A2 | The doc said glyphs repeated the words beside them; true of the risk column only | Docs | Incorrect (doc only) | Fact-check 10 | for-author | — | ✅ Fixed | In the commit that adds this row |
| A3 | The doc said the fixtures cannot test the runner-up part; the old dd1 and dd3 reports show it | Docs | Incorrect (doc only) | Fact-check 12 | for-author | — | ✅ Fixed | In the commit that adds this row |
| A4 | Commit 064f4614's note says "one surviving option per fixture" | Docs | Incorrect (doc only) | Fact-check 25b | for-author | — | Accepted-immutable | [auto: code-review] The loop may only add commits; the research doc has the exact account |
| A5 | The doc misdescribed record 036's "scorecard" and what the structure gate checked, and did not list the dropped soft-constraint count | Docs | Mostly accurate | Fact-check 5, 11 | for-author | — | ✅ Fixed | In the commit that adds this row |
| A6 | `patterns/requesting-user-input.md:93` gave the comparison one home per path; the block carries it on all of them | Docs | Mostly accurate | Fact-check 17 | for-author | — | ✅ Fixed | In the commit that adds this row |
| A7 | Two example hypotheses drifted from the form step 4 requires | Workflow text | Mostly accurate | Fact-check 20b | for-author | — | ✅ Fixed | In the commit that adds this row |
| A8 | The workflow said step 5 reuses the hypothesis; only Path B does | Workflow text | Mostly accurate | Fact-check 21 | for-author | — | ✅ Fixed | In the commit that adds this row |
| A9 | Path B took its question from "the block's first line", which no rule asked for | Workflow text | Mostly accurate | Fact-check 24, self-eval 3 | for-author | — | ✅ Fixed | In the commit that adds this row: what is being decided is on the list |
| A10 | The block no longer named the stress-test move, which step 5's record requires | API | Inconsistent | api-consistency 1, self-eval 2 | for-author | — | ✅ Fixed | In the commit that adds this row |
| A11 | The runner-up part had no stated form; with a name in it, the dd1 check passes a wrong pick and the dd3 check fails a right one. "Close" and "within ~1 cell" were two wordings, and the second had lost its scale | API | Inconsistent | api-consistency 2, fact-check 10, self-eval 1 and 6 | for-author | — | ✅ Fixed | In the commit that adds this row: ID-only form given, "close" defined once |

---

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | Order after the first option was undefined, and Path B's four-option cap depends on it | api-consistency 3, self-eval 4 | Minor | for-author | — | ✅ Fixed |
| C2 | `coverage` was not defined at the block | api-consistency 4, self-eval 7 | Minor | for-author | — | ✅ Fixed; dropping the soft count is recorded as a choice |
| C3 | The closing checklist restated part of the list and left out confidence and the three axes | api-consistency 5 | Minor | for-author | — | ✅ Fixed: it points to the list |
| C4 | `med` against `medium`, and calibrated ratings that could reach the block | api-consistency 6, self-eval 5 | Informational | for-orchestrator-synthesis | — | ✅ Fixed |
| C5 | About eleven places in step 4 that were already unclear on main, such as Path B or C when the session is interactive but the user is away | self-eval 8-18 | Not rated | for-author | — | Deferred: outside the brief; named in the research doc for the dev cycle |

---

## ↩️ Considered Overrides

Scan: pre-filter, 89 of 1150 rows

| Override (PR ref / Date) | Prior finding | Original → Override | Reason | This run's treatment |
|---|---|---|---|---|
| `skill-fixtures` / 2026-09-24 | Fixtures depend on live repo files with no provenance hash (`test/skills/divergent-design/runner.bash:19`) | 🟢 Consider → Deferred | Live coupling is intended; record file hashes when reports are compared across time | Inherited. This unit does compare reports across time, so the research doc records the workflow's commit for each side |

---

## ✅ Confirmed Good

Left to the confirming pass.

---

## ⚠️ Unverified Findings

All findings' evidence resolved.

---

## ⏭️ Skipped Core Critics

| Critic | Reason | Signal |
|---|---|---|
| security-reviewer | Prose only, with no shell, path, auth or input-handling text changed | `git diff --stat` lists three Markdown files; Path C's "never prompts" rule is unchanged (fact-check 23) |
| performance-reviewer | Prose only | the same |

---

## 🧩 Composition check

| Cluster | File / lines | Fragments | Disposition |
|---|---|---|---|
| 1 | `workflows/divergent-design.md:247-272` | A7, A8, A9, A10, A11, C1, C2 | distinct defects: each states its own missing field and fix; the critic already names the shared cause (the token key also defined fields later steps read) |

---

To pass review: all 🔴 items must be resolved. All 🟡 items must be either fixed or
carry a qualifying author note (a discoverable TODO or a concrete revisit trigger; see
"Qualifying author note" in `skills/code-review/references/rubric.md`). 🟢 items are optional.
