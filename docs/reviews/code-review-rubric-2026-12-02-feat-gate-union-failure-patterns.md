Commit: 7254e45b
Loop closed at 7254e45b
Fact-check runs: 1, 3, 1

# Code Review Rubric

**Scope:** feat/gate-union-failure-patterns; pass 1 (`--loop-pass`): full branch 4ede9fb3..8b04f56f; final confirming pass (no `--loop-pass`): full branch 4ede9fb3..7254e45b | **Reviewed:** 2026-12-02 | **Status: 🟢 CLEAN** — final pass found no Must Fix or Must Address finding; its wording items were fixed in f9980843 and the commit after it, the first checked by a one-replicate fact-check of that delta (the third `Fact-check runs:` entry)

Pass 1 (`--loop-pass`, fact-check k=1, security, performance, api-consistency; no contextual critic selected: tests changed with the source, 4 files, under 500 lines, no module or manifest change). Final pass: fact-check k=3 (0 Incorrect, 0 Stale after merging), the same three core critics, same selection. Agent reports were kept out of the repo, in the build loop's scratch dir, as the override-log union branch did (the shared `docs/reviews/code-fact-check-report.md` and dated critic files would conflict across parallel branches). Delivery mode: inline-diff-only (agents read one saved diff file and the enclosing code themselves). Considered overrides: no prior overrides matched this diff.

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
| F1 | The `UNION_LOGS` comment said `--main-log`'s clean_merge "checks neither rule", but fp_form runs there through gate_merge | final fact-check (all 3 replicates), security 1, api 1 | ✅ Fixed in f9980843; narrowed after the delta fact-check (a non-entry line the second parent inserts where the library conflicts) in the commit after it |
| F2 | Research item 1 said "Residual: none on those callers", contradicting item 7; plan labels U8-U12 matched no test name | final fact-check, security 2 | ✅ Fixed in f9980843 |
| F3 | Usage text names the union set several ways and uses the internal name fp_gaps | api 2 | ✅ Fixed: `--merge` says "the logs --check names" (f9980843); the usage says "failure-pattern gap(s)", as `--check`'s gap lines do, in place of fp_gaps (the commit after it) |
| F4 | The entry-form refusal points at reformatting; a prose line naming FP-NNN needs a by-hand merge of main instead | api 3 | Noted in the research doc's "For the dev cycle" (no code change: the reason already says only entry lines union-merge) |
| F5 | Main-side non-entry line beside the branch's entry lands a duplicate (stated residual, research item 7) | security 3 | Noted (accepted residual; exists at the base without a conflict) |
| F6 | ~10 forks per library conflict on cold paths; fp_form re-diffs the pair inserts_only diffed (16 ms measured) | performance 1, 2 | Noted (cold path; no change) |
