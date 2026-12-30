Commit: a6310a79
Loop-pass short-circuit: used at e7c918b7
Fact-check runs: 1, 3

# Code Review Rubric

**Scope:** `main...fix/spend-figures-one-meaning`, full branch (pass 2, a confirming pass; pass 1 was a loop pass at e7c918b7) | **Reviewed:** 2026-12-29 | **Status: 🔴 DOES NOT PASS** — every row is fixed or closed, and the last pass is due

---

## 🔴 Must Fix

| # | Finding | Domain | Severity | Source | Location | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|---|---|
| R1 | Three made-up folder layouts give a plain total that is low: a second folder with only the agent's log, one with only an agent it started, and one with an unfinished record and no log beside a finished one | Correctness | Incorrect (high confidence) | Pass 1, fact-check claim 1 | `scripts/loop-spend.py`, `find_tree` and `read_agent` | for-author | — | ✅ Fixed in a6310a79 |
| R2 | Two folders both mark an agent finished and one of its logs is empty: a plain total, where the old script printed `?` | Correctness | Incorrect (high confidence) | Pass 2, fact-check r3 claim 1 | `scripts/loop-spend.py`, `read_agent` | for-author | — | ✅ Fixed in the commit that adds this row |

---

## 🟡 Must Address

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | The research doc's Tests section is empty | Docs | Incorrect | Pass 1, fact-check claim 2 | for-author | — | ✅ Fixed in a6310a79 | — |
| A2 | The docstring's checks and its "all their folders" hold only in folders the script opens; its list of what passes unseen is short | Docs | Mostly accurate | Pass 1, fact-check claims 3 to 6; pass 2, all three runs | for-author | — | ✅ Fixed, same commit as R2 (a6310a79 fixed it in part) | — |
| A3 | The research doc's agent count does not match its own table, and it does not say what counts as a build | Docs | Mostly accurate, Unverifiable | Pass 1, fact-check claims 7 and 9 | for-author | — | ✅ Fixed in a6310a79 | — |
| A4 | A closed session's run with no marker waits for a later run; the search does not print the lock time the rule needs | Skill text | Mostly accurate | Pass 1, fact-check claim 8 | for-author | — | ✅ Fixed in a6310a79 | — |
| A5 | A comment says an unreadable record of ours is refused; one alone in another folder is skipped | Docs | Incorrect | Pass 2, fact-check r1 1, r2 1, r3 2 | for-author | — | ✅ Fixed, same commit as R2: the comment and docstring say so | — |
| A6 | The comment on the ID and the glob is out of date | Docs | Stale | Pass 2, fact-check r1 claim 3 | for-author | — | ✅ Fixed, same commit | — |
| A7 | Step 8 drops a build whose tool count or minutes read `?` though its tokens are known | Skill text | Inconsistent | Pass 2, API consistency 1 | for-author | — | ✅ Fixed, same commit | — |
| A8 | A second run logged in the old form, before the image release, reads as run 1's and is logged again | Skill text | Inconsistent | Pass 2, API consistency 2 | for-author | — | ✅ Fixed, same commit | — |
| A9 | The research doc: final runs not there yet, "every build that ended that day", and what passes unseen | Docs | Incorrect, Mostly accurate | Pass 2, fact-check r1 2, r3 1 and 6 | for-author | — | ✅ Fixed, same commit | — |
| A10 | The message of a6310a79 says every folder with a file of a started agent is opened; one with an unreadable record is not | Docs | Mostly accurate | Pass 2, fact-check r2 4, r3 5 | for-author | — | Accepted-immutable (commit message) | — |

---

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | A momentary read failure becomes a build's permanent `?` | Security 1 | Low | for-author | — | ✅ Fixed, same commit as R2: the script is run twice |
| C2 | A deeply nested unrelated record stops every count | Security 2 | Informational | for-author | — | ✅ Fixed, same commit |
| C3 | A folder that cannot be listed is passed over unmarked | Security 3 | Informational | for-author | — | ✅ Fixed, same commit: the docstring says so |
| C4 | Size is unclear when a brief was asked about twice | API consistency 3 | Minor | for-author | — | ✅ Fixed, same commit |
| C5 | No value for the last context without a notification | API consistency 4 | Informational | for-author | — | ✅ Fixed, same commit |
| C6 | The 80-line cap is under two days at the busiest pace seen | Performance 3 | Low | for-author | — | Won't-Fix |
| C7 | Every run reads the records of every session (0.06 s), and the search adds up to about 14 KB to a cycle's context | Performance 1 and 2 | Informational | for-author | — | Won't-Fix |

---

## ↩️ Considered Overrides

Scan: pre-filter, 305 of 1205 rows

No prior overrides matched this diff.

---

## ⏭️ Skipped Core Critics

All core critics ran in pass 2; no skips applied.
