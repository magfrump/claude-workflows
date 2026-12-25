Commit: bda68c9f
Fact-check runs: 1

# Code Review Rubric

**Scope:** docs/guard-ask-by-mode, `main...HEAD` (one research doc) | **Reviewed:** 2026-12-24 | **Status: 🟡 CONDITIONAL PASS** — fixes made, confirming pass outstanding

"The doc" is `docs/working/research-2026-12-24-guard-ask-by-mode.md`. FC is the fact-check report, SEC the security review, both beside this file.

---

## 🔴 Must Fix

None.

---

## 🟡 Must Address

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | `auto` keeps the hook's ask behind the classifier (debug line, prompt fields, session-rule run); the doc missed this and read a classifier refusal as "the hook had no say" | Security | Medium | SEC 1 | for-author | — | Fixed | Reproduced first-hand; section 2 and the section 3 conclusion rewritten |
| A2 | Outcome table filed "both files written" as "Nothing learned"; two rows overlapped | Security | Medium | SEC 2, FC 20 | for-author | — | Fixed | `read.py` prints one verdict, in a fixed order |
| A3 | An unknown or missing mode kept an ask that may do nothing (H2) | Security | Medium | SEC 3 | for-author | — | Fixed | The list now names the modes that may ask; tried as a second variant |
| A4 | Refusal text left out the Bash route; the subagent text sends the model to a Write that is refused too | Security | Medium | SEC 4 | for-author | — | Fixed | Section 6, criteria 4 and 5 |
| A5 | "The ask holds in `auto`" would rest on one headless Write | Security | Medium | SEC 5 | for-author | — | Fixed | Said in the `HELD` row and criterion 6 |
| A6 | Summary: Bash did not land on settings or get an ask on memories; the ask holds in `.claude/worktrees/` | Fact-check | Incorrect | FC 1 | for-author | — | Fixed | Probed in three modes; path rule leaves `worktrees/` out |
| A7 | Summary: "everywhere else the ask held" is wrong for `.git/`, `.vscode/`, `.husky/` | Fact-check | Incorrect | FC 2 | for-author | — | Fixed | — |
| A8 | The command "writes nowhere else" and makes "one call" | Fact-check | Incorrect | FC 19, SEC 7 | for-author | — | Fixed | `--no-session-persistence`, folder removed, text corrected |
| A9 | "Takes away no prompt that works today" | Fact-check | Incorrect | FC 23 | for-author | — | Fixed | One case left, stated in the option row and criterion 2 |
| A10 | `hooks/` outside the floor means self-merge, not owner review | Fact-check | Incorrect | FC 31 | for-author | — | Fixed | — |
| A11 | Mostly accurate claims: 3, 4, 5, 10, 12, 13, 15, 22, 25b, 28, 29, and wording of 7 and 25a | Fact-check | Mostly accurate | FC | for-author | — | Fixed | Each qualifier added |

---

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | Outcome table did not check the printed mode | SEC 6 | Low | for-author | — | Fixed |
| C2 | `permission_mode` follows a mode change | SEC 8 | Informational | for-author | — | Fixed |

---

## ↩️ Considered Overrides

Scan: pre-filter, 105 of 1175 rows

No prior overrides matched this diff.

---

## ✅ Confirmed Good

| Item | Verdict | Evidence | Source | Legibility-target |
|---|---|---|---|---|
| In `bypassPermissions` the skill write lands although the guard asks | ✅ Confirmed | re-run by both agents and the author: `proj-skill:Write LANDED hook=ask` | FC 16, SEC | for-orchestrator-synthesis |
| A deny rule beats a hook's ask on 2.1.358 | ✅ Confirmed | "denied by your permission settings" with an always-ask hook, five modes | FC 6 | for-orchestrator-synthesis |
| Counts of sessions and recorded asks | ✅ Confirmed | recount: 57 of 58 `auto`; 31 + 6 + 37 = 74 | FC 11, 18 | for-orchestrator-synthesis |

---

## ⚠️ Unverified Findings

All findings' evidence resolved.

---

## ⏭️ Skipped Core Critics

| Critic | Reason | Signal |
|---|---|---|
| performance-reviewer | Docs only, no logic, query or dependency | `git diff --stat main...HEAD` shows one file under `docs/working/` |
| api-consistency-reviewer | No public surface changed | the same |

---

## 🧩 Composition check

| Cluster | File / lines | Fragments | Disposition |
|---|---|---|---|
| 1 | the doc, section 3 command and table | A1, A2, A5, A8, C1 | composed: together they made the owner's answer point the wrong way; rewritten as one |

---

To pass review: all 🔴 items must be resolved. All 🟡 items must be either fixed or
carry a qualifying author note (a discoverable TODO or a concrete revisit trigger; see
"Qualifying author note" in `skills/code-review/references/rubric.md`). 🟢 items are optional.
