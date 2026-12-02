Commit: 8b04f56f
Fact-check runs: 1

# Code Review Rubric

**Scope:** feat/gate-union-failure-patterns; pass 1 (`--loop-pass`): full branch 4ede9fb3..8b04f56f | **Reviewed:** 2026-12-02 | **Status: 🟡 IN LOOP** — every pass-1 finding fixed or stated as a residual in 7a47c642; final confirming pass pending

Pass 1 (`--loop-pass`, fact-check k=1, security, performance, api-consistency; no contextual critic selected: tests changed with the source, 4 files, under 500 lines, no module or manifest change). Agent reports were kept out of the repo, in the build loop's scratch dir, as the override-log union branch did (the shared `docs/reviews/code-fact-check-report.md` and dated critic files would conflict across parallel branches). Delivery mode: inline-diff-only (agents read one saved diff file and the enclosing code themselves). Considered overrides: no prior overrides matched this diff.

---

## 🔴 Must Fix

| # | Finding | Domain | Severity | Source | Location | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|---|---|

None.

---

## 🟡 Must Address

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | The `UNION_LOGS` comment said the library meets the admission rule "on every caller"; `--main-log`'s `clean_merge` runs no duplicate check, so a hand-made union merge holding a number twice now reads chore (was other; probe at base and HEAD) | Docs / correctness | Incorrect (fact-check 8a), Low (security 2), Minor (api 1) | fact-check, security, api-consistency | for-author | none | ✅ Fixed in 7a47c642 | Comment names the two landing callers and states the `--main-log` residual; `--main-log` usage says fp_gaps does not run there. Not gated: it guards a report, and a non-conflicting hand-merge already read chore at the base (S1). |
| A2 | Research doc §4 item 6, "No new path", refuted by the same probe | Docs | Incorrect (fact-check 18) | fact-check | for-author | none | ✅ Fixed in 7a47c642 | Item 6 states the widened case as a residual. |
| A3 | `fp_form` checks only the branch's insertions; a non-entry line main took a number in can sit beside the branch's entry and land a duplicate; research item 7 called it out of scope under S1 | Security | Low (security 1) | security | for-author | none | ✅ Fixed in 7a47c642 | Stated as a residual in the comment and item 7: the same tree lands without the union once the loop merges main in; a stage-2 check would refuse with a line the branch cannot fix. |

---

## 🟢 Consider

| # | Finding | Source | Status |
|---|---|---|---|
| C1 | `--check` usage said fp_gaps refuses "a number the union holds twice"; the rule is twice or more and more often than main | fact-check 5, api 2 | ✅ Fixed in 7a47c642 |
| C2 | Comment said gate_merge refuses "a line naming FP-NNN"; only the branch's lines are checked | fact-check 8c | ✅ Fixed in 7a47c642 |
| C3 | Refusal reason nested brackets inside the ` (PATH: REASON)` slot | api 3 | ✅ Fixed in 7a47c642 (brackets dropped; the literal `- **FP-NNN**` form kept, as fp_gaps quotes it) |
| C4 | Two refusal shapes change: a shared number arrives as an fp_gaps gap, not a conflict; `--land-cycle` refuses the library path rather than the conflict; step 7's send-back already covers both | api 4 | Noted (no change) |
| C5 | Library conflicts now run the union pipeline (~12 ms fp_form, ~10 forks), per such merge under `--main-log`; fp_form re-diffs the pair inserts_only diffed | performance 1, 2 | Noted (cold path; no change) |

---

## ⏭️ Skipped Core Critics

None.
