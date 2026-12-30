Commit: e7c918b7
Loop-pass short-circuit: used at e7c918b7
Fact-check runs: 1

# Code Review Rubric

**Scope:** `main...fix/spend-figures-one-meaning`, full branch (pass 1, a loop pass) | **Reviewed:** 2026-12-29 | **Status: 🔴 DOES NOT PASS** — a confirming pass is due

---

## 🔴 Must Fix

| # | Finding | Domain | Severity | Source | Location | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|---|---|
| R1 | Three made-up folder layouts give a plain total that is low: a second folder with only the agent's log, one with only an agent it started, and one with an unfinished record and no log beside a finished one | Correctness | Incorrect (high confidence) | Fact-check claim 1 | `scripts/loop-spend.py`, `find_tree` and `read_agent` | for-author | — | ✅ Fixed in the commit that adds this file |

---

## 🟡 Must Address

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | The research doc's Tests section is empty | Docs | Incorrect | Fact-check claim 2 | for-author | — | ✅ Fixed, same commit | — |
| A2 | The docstring's checks and its "all their folders" hold only in folders the script opens; its list of what passes unseen is short | Docs | Mostly accurate | Fact-check claims 3 to 6 | for-author | — | ✅ Fixed, same commit | — |
| A3 | The research doc's agent count does not match its own table, and it does not say what counts as a build | Docs | Mostly accurate, Unverifiable | Fact-check claims 7 and 9 | for-author | — | ✅ Fixed, same commit | — |
| A4 | A closed session's run with no marker waits for a later run; the search does not print the lock time the rule needs | Skill text | Mostly accurate | Fact-check claim 8 | for-author | — | ✅ Fixed, same commit | — |
