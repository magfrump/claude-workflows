Commit: 9c81fdca
Fact-check runs: 1

# Code Review Rubric

**Scope:** `main...research/auto-approve-widening` (one new document) | **Reviewed:** 2026-12-23 | **Status: 🟡 fixes made after pass 1, confirming pass to follow**

"DOC" is `docs/working/research-2026-12-23-auto-approve-widening.md`. Line numbers are those of the reviewed commit.

---

## 🔴 Must Fix

| # | Finding | Domain | Severity | Source | Location | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|---|---|
| — | None | | | | | | | |

---

## 🟡 Must Address

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | "No approval can lift a guard ask": a `PermissionRequest` hook does, 9 of 9 (DOC `:13`, `:178`, `:262`) | Accuracy, security | Incorrect; Medium | Fact-check 5 and 38, security 6 | for-author | — | ✅ Fixed | Named in both fact tables and the draft, and rejected with reasons |
| A2 | "174 run an interpreter" counts `.sh` file names; about 100 (DOC `:131`) | Accuracy | Incorrect | Fact-check 20c | for-author | — | ✅ Fixed | |
| A3 | Claude Code's "cannot be checked" reason is given for 134 of 323, not "most" (DOC `:131`) | Accuracy | Incorrect | Fact-check 20d | for-author | — | ✅ Fixed | All three reason counts are given |
| A4 | "The classifier still sees each call" is false for most file-tool writes (DOC `:157`) | Security | Medium | Security 1 | for-author | — | ✅ Fixed | Replaced by a table of who judged each kind |
| A5 | Dropping the ask also opens a project's own settings and hooks, unsaid (DOC `:157`, `:267`) | Security | Medium | Security 2, fact-check 26 | for-author | — | ✅ Fixed | |
| A6 | The scratch exemption covered all of `jobs/`, which holds job state (DOC `:156`, `:266`) | Security | Medium | Security 3 | for-author | — | ✅ Fixed | Narrowed to `jobs/ID/tmp/` |
| A7 | The scratch exemption's risk is understated and its "today" cell is wrong for settings files (DOC `:156`, `:266`) | Security | Medium | Security 4, fact-check 37 | for-author | — | ✅ Fixed | |
| A8 | The Q-475 draft names two of three leaks (DOC `:237`) | Security | Medium | Security 5 | for-author | — | ✅ Fixed | |
| A9 | Small inaccuracies: what the 30 commands wrote, end time, the 24/6 split, hook time, the 8 rules' gain, "12 such calls", 23 and 2, the Dockerfile, the draft's title | Accuracy | Mostly accurate | Fact-check 2, 7b, 12, 18, 20a, 22, 29, 32, 33, 34 | for-author | — | ✅ Fixed | |

---

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | The guard draft quotes waits over an hour that belong to the shell commands (DOC `:259`) | performance 1 | Low | for-author | — | Fixed |
| C2 | The hook's cost per call is missing from the Q-475 draft (DOC `:228`, `:243`) | performance 2 | Low | for-author | — | Fixed |
| C3 | "The time saved is less" understates the saving (DOC `:98`) | performance 3 | Informational | for-author | — | Fixed |
| C4 | Claude Code's own check might still prompt on 6 of the 37 (DOC `:156`) | security 7 | Low | for-author | — | Fixed: 24 such writes ran in `auto` mode without a prompt |
| C5 | Design notes lack two path rules (DOC `:168`) | security 8 | Informational | for-author | — | Fixed |
| C6 | The marker invariant omits G4 (DOC `:195`) | security 9 | Informational | for-author | — | Fixed |
| C7 | Not checkable from the extracted data: the hook records behind 31 and 23, and four figures in the other-hooks table (DOC `:23`, `:88-92`) | fact-check 9, 17b | Unverifiable | for-orchestrator-synthesis | — | 🟢 Open |

---

## ↩️ Considered Overrides

Scan: pre-filter, 112 of 1124 rows

No prior overrides matched this diff.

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
| api-consistency-reviewer | No public surface touched | `git diff --stat main...HEAD` shows one new file under `docs/working/` |

---

## 🧩 Composition check

| Cluster | File / lines | Fragments | Disposition |
|---|---|---|---|
| 1 | DOC `:156-157` | fact-check 25, 26; security 1 to 4, 7 | distinct defects: each names its own wrong cell and fix |
| 2 | DOC `:257-268` | fact-check 36 to 38; security 2 to 4, 6; performance 1 | distinct defects: the same corrections carried into the draft |
| 3 | DOC `:98` | fact-check 18; performance 2, 3 | distinct defects: the figure, its absence from the draft, and the wording |

---

To pass review: all 🔴 items must be resolved. All 🟡 items must be either fixed or
carry a qualifying author note (a discoverable TODO or a concrete revisit trigger; see
"Qualifying author note" in `skills/code-review/references/rubric.md`). 🟢 items are optional.
