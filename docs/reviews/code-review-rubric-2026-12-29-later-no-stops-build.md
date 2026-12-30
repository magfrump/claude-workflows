Commit: bd967e03
Fact-check runs: 1

# Code Review Rubric

**Scope:** `main...fix/later-no-stops-build`, full branch, text-only at bd967e03 | **Reviewed:** 2026-12-29 | **Status: 🔴 DOES NOT PASS** — the red was fixed after this pass; a second pass is due

The gap between this pass's fixes and the next is one commit, 79393d39. The fix-commit drift check over it found one unclear pointer in the research doc, now fixed.

---

## 🔴 Must Fix

| # | Finding | Domain | Severity | Source | Location | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|---|---|
| R1 | A "no" held in the go question's own entry is missed: a [2] beside a malformed answers file prints a `skip` that names no `drop`, and words that say stop print `keep` or `unrecognized`, so the merge goes ahead | Correctness | Incorrect (high), behavioral on a text-only scope; Medium (security) | fact-check 3, security 1, api-consistency 2 | `skills/dev-cycle/SKILL.md:929` | for-author | — | Fixed: 79393d39 |

---

## 🟡 Must Address

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | A no in words given in session stops the run and not the merge | Correctness | Medium | security 2 | for-author | — | Fixed: 79393d39 | Such words are not written down, so a later session does not see them; the final message asks for a plain [2] |
| A2 | No script enforces the go check: `--merge` and `--prompt` accept an open brief whose go was taken back | Enforcement | Medium | security 5, fact-check 7 | for-orchestrator-synthesis | — | Acknowledged | Out of the brief's scope. Follow-up for the cycle to file: the research doc's "For the dev cycle", item 3, and the ready marker. Revisit when a cycle record shows a merge or a run after a no |
| A3 | The check's timing leaves out the filing of a merge entry, and the bullet that files one has no pointer to it | Order | Mostly accurate; Inconsistent; Low | fact-check 5, api-consistency 3, security 4 | for-author | — | Fixed: 79393d39 | — |
| A4 | A `skip` that names a `drop` fits both `held:` and `answer not read:` on the `10.` line | Labels | Mostly accurate; Inconsistent | fact-check 17, api-consistency 1 | for-author | — | Fixed: 79393d39 | — |
| A5 | Two rows of the research doc's case table say more than the skill does | Accuracy, own record | Mostly accurate | fact-check 9 | for-author | — | Fixed: 79393d39 | Fixed in the skill, which now says both |
| A6 | The research doc says a `skip` always names both answers | Accuracy, own record | Mostly accurate | fact-check 2 | for-author | — | Fixed: 79393d39 | — |
| A7 | "Only the newest" stands beside "older ones too", and nothing says which ID an older entry's no carries | Wording | Mostly accurate; Minor | fact-check 14, api-consistency 4 | for-author | — | Fixed: 79393d39 | — |

---

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | The final message asks for the answer in session, which does not clear a hold that rests on a file line | security 3 | Low | for-author | — | Fixed: 79393d39 |
| C2 | "Held" covers both a [3] and a no, and the final message's list of held briefs could take in both | api-consistency 5 | Minor | for-author | — | Fixed: 79393d39 |
| C3 | "A later [1] is the go" lacks "in session" | api-consistency 6 | Informational | for-author | — | Fixed: 79393d39 |
| C4 | A go line deleted from its answers file stops runs and not the merge | security 6 | Informational | for-orchestrator-synthesis | — | Won't-Fix: override-log row |

---

## ↩️ Considered Overrides

Scan: pre-filter, 303 of 1222 rows

No prior overrides matched this diff.

---

## ✅ Confirmed Good

| Item | Verdict | Evidence | Source | Legibility-target |
|---|---|---|---|---|
| When an entry and an answers file read as two different options, the check prints a `skip` that names both | ✅ Confirmed | `scripts/lib/dev-cycle-read.sh` row 19, "its entry in $where reads $hit but $src reads $fr"; five pairs run | fact-check 16 (executed) | for-orchestrator-synthesis |

Seven positive claims the critics marked for a further check are put to the second pass's fact-check, since the fixes rewrote the text most of them quote. Until then they are pending execution verification.

---

## ⚠️ Unverified Findings

All findings' evidence resolved.

---

## ⏭️ Skipped Core Critics

| Critic | Reason | Signal |
|---|---|---|
| performance-reviewer | text-only scope | the scope command prints `text-only` |

---

## 🧩 Composition check

| Cluster | File / lines | Fragments | Disposition |
|---|---|---|---|
| 1 | `skills/dev-cycle/SKILL.md:926-938` | R1, A1, A3, C1 | distinct defects: each states its own gap and fix |
| 2 | `skills/dev-cycle/SKILL.md:1650-1655` | A4, C2 | distinct defects: one state with two labels, and one word with two meanings |

---

To pass review: all 🔴 items must be resolved. All 🟡 items must be either fixed or carry a qualifying author note (a discoverable TODO or a concrete revisit trigger; see "Qualifying author note" in `skills/code-review/references/rubric.md`). 🟢 items are optional.
