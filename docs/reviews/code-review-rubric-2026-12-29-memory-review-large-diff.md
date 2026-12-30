Commit: 1fe1614a
Fact-check runs: 1

# Code Review Rubric

**Scope:** `main...fix/memory-review-large-diff`, full branch (pass 1, a loop pass) | **Reviewed:** 2026-12-29 | **Status: 🟡 CONDITIONAL PASS** — fixes made after pass 1; the confirming pass is due

---

## 🔴 Must Fix

| # | Finding | Domain | Severity | Source | Location | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|---|---|
| R1 | A discard moved the mounted memory folder away, so a running container kept the discarded memory and the next session read it. On main already; this branch sends more changes to the discard | Security | High | security 1 | `devcontainer-config/cc-isolated.sh`, `memory_discard` | for-author | — | Fixed: the folder is emptied in place. A host check is owed (research doc, "For the dev cycle") |

---

## 🟡 Must Address

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | The new ERROR line told the owner to move the store aside while the container still had it mounted, and said "nothing was started" although the container was | Security, API | Medium / Inconsistent | security 2, api 1, fact-check 3a and 3b | for-author | — | Fixed: "not starting Claude Code", and the line names the command that recreates the container | — |
| A2 | No test failed when only the shown diff, or only the count, failed; two docs said there was one | Accuracy | Incorrect | fact-check 7, 13b, 5 | for-author | — | Fixed: rows `count` and `shown` | — |
| A3 | A discard that failed halfway did not say where the memory went | API | Inconsistent | api 2 | for-author | — | Fixed: the message names the folder; test | — |
| A4 | The research doc said the owner must change permissions before moving the store | Accuracy | Incorrect | fact-check 21 | for-author | — | Fixed: the discard now restores the permission, and the note is gone | — |
| A5 | "Only through `run`" was not true of two calls in the old tests | Accuracy | Incorrect | fact-check 11 | for-author | — | Fixed | — |
| A6 | The list of paths that end the launcher left out output that cannot be written; the new handler's own `echo` could end it | Error handling | Mostly accurate / Informational | fact-check 14, security 6 | for-author | — | Fixed: `\|\| :` on the handler, row added | — |
| A7 | Doc wording: Ctrl-C at the question, the pipe table, a second launcher, "about 800 KB" | Accuracy | Mostly accurate | fact-check 6, 16, 18b, 23 | for-author | — | Fixed | — |
| A8 | Commit 1fe1614a says 141 follows "past that size"; just past it the result varied and the cut was silent. Its trailer says the install probe runs the launcher, but the probe exits before the review | Accuracy | Mostly accurate | fact-check 24, 25 | for-author | — | Fixed: stated right in the research doc and in the next commit's trailer | — |
| A9 | A `.gitattributes` with `ident` hides text from the review | Security | Medium | security 3 | for-orchestrator-synthesis | — | Acknowledged | On main, not touched here. Follow-up filed in the research doc's "For the dev cycle" and in the ready marker. Reopen when `mgit` or `memory_prepare` changes |
| A10 | Keep accepts bytes that were not shown | Security | Medium | security 4 | for-orchestrator-synthesis | — | Acknowledged | The brief asks that keep work on a long change. The notice gives the exact amount before the question, and the default is discard. Reopen if a kept long change ever holds something the owner did not expect |
| A11 | A process left in the container can change memory after it was shown | Security | Medium | security 5 | for-orchestrator-synthesis | — | Acknowledged | On main, not touched here. Follow-up filed in the same two places. Reopen when the keep step changes |

---

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | The "unlistable folder" message names the whole tree, not the folder | api 3 | Minor | for-author | — | Acknowledged: the kept copy can be looked through; no line to spare |
| C2 | Whole-launcher tests used `main:` where the sibling file uses `launch:` | api 4 | Minor | for-author | — | Fixed |
| C3 | The comment did not say what a non-zero status means | api 5 | Informational | for-author | — | Fixed |
| C4 | The usage guide does not describe the memory review | api 6 | Informational | for-orchestrator-synthesis | — | Deferred: older gap, outside `Paths:`; in "For the dev cycle" |
| C5 | A single file over about 1 GB cannot be diffed, so its review never finishes | performance 1 | Low | for-orchestrator-synthesis | — | Acknowledged: the same before; now in the plan's risks and in "For the dev cycle" |
| C6 | Very large changes take about 1.3 to 2.2 times as long; memory use is unchanged; the tests add about 2 s | performance 2 to 5 | Informational | for-author | — | Acknowledged: no change advised |
| C7 | Two claims about other tools in the design table (`awk`, shell variables) were not verified | fact-check 18a | Unverifiable | for-author | — | Acknowledged: the decision rests on other reasons |

---

## ↩️ Considered Overrides

Scan: pre-filter, 95 of 1205 rows

No prior overrides matched this diff.

---

## ✅ Confirmed Good

Left to the confirming pass.

---

## ⚠️ Unverified Findings

All findings' evidence resolved.

---

## ⏭️ Skipped Core Critics

All core critics ran; no skips applied.

---

## 🧩 Composition check

| Cluster | File / lines | Fragments | Disposition |
|---|---|---|---|
| 1 | `devcontainer-config/cc-isolated.sh`, the two calls in `main` | A1, A6 | distinct defects: a wrong instruction, and an unguarded `echo` |
| 2 | `devcontainer-config/cc-isolated.sh`, `memory_discard` | R1, A3 | distinct defects: each states its own cause and fix |
| 3 | `devcontainer-config/cc-isolated.sh`, the diffs in `memory_review` | A2, A9, A10 | distinct defects: a test gap, an attribute, and the limit itself |

---

To pass review: all 🔴 items must be resolved. All 🟡 items must be either fixed or
carry a qualifying author note (a discoverable TODO or a concrete revisit trigger; see
"Qualifying author note" in `skills/code-review/references/rubric.md`). 🟢 items are optional.
