Commit: 8746af78
Fact-check runs: 1

# Code Review Rubric

**Scope:** `main...feat/text-only-review`, full branch (pass 1, a loop pass) | **Reviewed:** 2026-12-28 | **Status: 🟡 CONDITIONAL PASS** — 0 red; pass 1's ambers are fixed but for A9, and a confirming pass follows

## 🔴 Must Fix

None.

## 🟡 Must Address

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | The third pass hung on one fact-check run rating a fault Incorrect, as one of three runs did, so "about 33 of 36" and "A15 is kept" did not follow (`workflows/review-fix-loop.md`, "Text-only branches"; research doc) | Behaviour, accuracy | Medium; Incorrect (doc only); Mostly accurate | security 2, fact-check 6a, 6b | for-author | — | Fixed: a count of three is a second trigger, and a wrong instruction is rated as behavior | — |
| A2 | A fix after the last pass could add a script that no pass reads (same section) | Security | Medium | security 1 | for-author | — | Fixed: the scope command runs again before the loop ends | — |
| A3 | One pass can be the whole review; not measured, and row 100 said "two passes" (`docs/decisions/log.md`) | Security, accuracy | Medium; Mostly accurate | security 3, fact-check 1 | for-author | — | Fixed: stated in row 100, the workflow and the research doc | — |
| A4 | No way on when the last pass, the second, meets no exit, or when a branch is sent back after it | Behaviour | Inconsistent; Medium; Mostly accurate | api 1, security 5, fact-check 18 | for-author | — | Fixed: the last pass is the cap | — |
| A5 | "`--loop-pass` changes nothing but the pause" against Stage 2.5 and Step 6 (`skills/code-review/SKILL.md`) | API consistency | Inconsistent; Mostly accurate | api 2, fact-check 14 | for-author | — | Fixed | — |
| A6 | `workflows/pr-prep.md` step 3d still told every non-final pass to use `--loop-pass` | API consistency | Inconsistent; Mostly accurate | api 3, fact-check 17 | for-author | — | Fixed | — |
| A7 | Nothing removed an old `Loop closed at` line on a pass without the flag | API consistency | Inconsistent | api 4 | for-author | — | Fixed | — |
| A8 | The rubric did not show that the smaller review was allowed (`skills/code-review/references/rubric.md`) | Security, API consistency | Medium; Inconsistent | security 4, api 5 | for-author | — | Fixed: `text-only at <sha>` on the Scope line, and a `1, 1` example | — |
| A9 | A merge entry shows the owner `1, 1` without "text-only" (`skills/dev-cycle/SKILL.md` step 7), and the gate does not run the path test itself | API consistency, security | Inconsistent; Medium | api 5, security 4 | for-author | — | Deferred | The rubric carries it. Revisit at the next edit of step 7's `How it was reviewed` line, or at the first merge entry of a text-only loop |
| A10 | The scope text said "test folder" and "test file" more broadly than the command (`skills/code-review/SKILL.md`) | Accuracy | Mostly accurate | fact-check 12b | for-author | — | Fixed with C1 | — |
| A11 | "Five merged branches whose changes ... pin it": one also took two unrelated test fixes later (research doc) | Accuracy | Mostly accurate | fact-check 3 | for-author | — | Fixed | — |
| A12 | A test comment gave the wrong reason for isolating global git config | Accuracy | Mostly accurate | fact-check 16 | for-author | — | Fixed: points to the helper | — |

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | The command took `deploy_test.sh`, `app.test.json`, fixture folders, symlinks, executables, submodules, deleted tests and a run with `diff.relative` set as text-only | security 6, fact-check 12a | Low | for-author | — | Fixed, each tested but the submodule |
| C2 | Markdown that scripts read, or that holds a gate's commands, counted as text | security 7 | Low | for-author | — | Fixed: condition 2 names them |
| C3 | The performance skip named no signal | api 6 | Minor | for-author | — | Fixed |
| C4 | `--all-critics` was defined two ways | api 7 | Minor | for-author | — | Fixed |
| C5 | The old rule stood in Step 4's critic list and the loop prompt's comment | api 8 | Minor | for-author | — | Fixed; `guides/skill-trigger-guide.md` is a summary and stays |
| C6 | Past `spent:` totals overstate the next text-only loop | api 9 | Informational | for-orchestrator-synthesis | — | Acknowledged: new totals correct it |
| C7 | Several clauses had no test | fact-check 15 | Low | for-author | — | Fixed for the scope, last-pass and pr-prep clauses |

## ↩️ Considered Overrides

Scan: pre-filter, 388 of 1205 rows

No prior overrides matched this diff.

## ✅ Confirmed Good

| Item | Verdict | Evidence | Source | Legibility-target |
|---|---|---|---|---|
| The review costs in the research doc match the logs of every review agent | ✅ Confirmed | `scripts/loop-spend.py` run on all of them | Fact-check 7 (executed) | for-orchestrator-synthesis |

The security critic's three routed claims are pending until the confirming pass.

## ⚠️ Unverified Findings

All findings' evidence resolved.

## ⏭️ Skipped Core Critics

| Critic | Reason | Signal |
|---|---|---|
| performance-reviewer | Instruction text, tests and one line of a printed prompt | `git diff --stat main...HEAD`: the one script line is inside a heredoc |

`tech-debt-triage` was not run though 11 files changed: four are records or tests, and the diff is 253 lines.

## 🧩 Composition check

| Cluster | File / lines | Fragments | Disposition |
|---|---|---|---|
| 1 | `workflows/review-fix-loop.md`, "Text-only branches" | A1, A2, A4 | distinct defects: the trigger, the late fix and the missing cap each have their own fix |
| 2 | `skills/code-review/SKILL.md`, "Text-only scope" | A5, A7, A10, C1 | distinct defects: each states its own mechanism and fix |
