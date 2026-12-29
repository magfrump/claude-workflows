Commit: ea65edaf
Fact-check runs: 1, 3

# Code Review Rubric

**Scope:** `main...feat/text-only-review`, full branch in both passes (pass 1 a loop pass, pass 2 a confirming pass) | **Reviewed:** 2026-12-28 | **Status: 🟡 CONDITIONAL PASS** — 0 red; every amber is fixed, and a third and last pass follows
Fix-commit drift check: run after each fix batch; the second ran on the fixes without `docs/reviews/`, whose reports took the diff over the tool's size limit. All five findings are fixed.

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
| A9 | A merge entry showed the owner `1, 1` without "text-only" (`skills/dev-cycle/SKILL.md` step 7), and the gate does not run the path test itself | API consistency, security | Inconsistent; Medium | api 5, security 4 | for-author | — | Fixed: the merge entry says "a text-only review". The gate still does not run the test | — |
| A10 | The scope text said "test folder" and "test file" more broadly than the command (`skills/code-review/SKILL.md`) | Accuracy | Mostly accurate | fact-check 12b | for-author | — | Fixed with C1 | — |
| A11 | "Five merged branches whose changes ... pin it": one also took two unrelated test fixes later (research doc) | Accuracy | Mostly accurate | fact-check 3 | for-author | — | Fixed | — |
| A12 | A test comment gave the wrong reason for isolating global git config | Accuracy | Mostly accurate | fact-check 16 | for-author | — | Fixed: points to the helper | — |
| A13 | "About 33 of 36 for about half the tokens" counted a branch that the rule now sends to the full review (`workflows/review-fix-loop.md`, row 100, roadmap, research doc) | Accuracy | Incorrect (doc only) | fact-check 2 (pass 2) | for-author | — | Fixed: 19 of 21 at 46% on the four branches covered, 34 of 36 at 60% over all five | — |
| A14 | The rule that a wrong instruction is red was not in `rubric.md`, where build loops take severity from, and lacked "high confidence" | API consistency, security, accuracy | Inconsistent; Medium; Mostly accurate | api 1, security 2, fact-check 11 (pass 2) | for-author | — | Fixed: moved to `rubric.md`, linked from the skill | — |
| A15 | The closing re-check repeated only the path test, did not say to commit first, and gave no way on after a third pass (`workflows/review-fix-loop.md`) | Security, accuracy | Medium; Low; Mostly accurate | security 1, 5, fact-check 18 (pass 2) | for-author | — | Fixed: both conditions, on the committed tip | — |
| A16 | The last-pass bullets overlapped, and the cap after a clean first pass could be read as one or two (same section) | API consistency, accuracy | Inconsistent; Mostly accurate | api 2, fact-check 17 (pass 2) | for-author | — | Fixed: the cap is a number, and the records-only bullet is about the first pass alone | — |
| A17 | A symlink or submodule named like a test, and product code with a test's name, printed `text-only` (`skills/code-review/SKILL.md`) | Security, accuracy | Low; Mostly accurate | security 4, fact-check 9 (pass 2) | for-author | — | Fixed: modes are checked on both, and condition 2 names the last case | — |
| A18 | "A `.md` file that a script reads for settings" also described each loop's own brief | Accuracy | Mostly accurate | fact-check 10 (pass 2) | for-author | — | Fixed: the brief is excepted | — |
| A19 | The test could not fail when a failed git printed `full`, and had no `.md` to `.sh` rename | Accuracy | Mostly accurate | fact-check 14 (pass 2) | for-author | — | Fixed | — |
| A20 | Commit ee0dfcd5 says a symlink means the full review; that held for `.md` names only | Accuracy | Mostly accurate | fact-check 20 (pass 2) | for-author | — | Fixed: A17's fix makes it true | — |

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
| C8 | The closing re-check left no record (pass 2) | security 3 | Low | for-automated-gate | — | Fixed: its commit goes on the Scope line |
| C9 | Frontmatter that grants tools was not named (pass 2) | security 6 | Low | for-author | — | Fixed |
| C10 | A branch that turns text-only mid-loop had no fitting last pass (pass 2) | security 7 | Informational | for-author | — | Fixed |
| C11 | The rubric template's mirror and its Scope line lacked the change (pass 2) | api 3, 5 | Minor | for-author | — | Fixed |
| C12 | "3" stood in the header rule, pr-prep 3e and the quick reference (pass 2) | api 4 | Minor | for-author | — | Fixed |
| C13 | With a user present each text-only pass could pause at the Fact-Check Gate (pass 2) | api 6 | Minor | for-author | — | Fixed: `--no-gate` |
| C14 | `architecture-review` was not clearly left out (pass 2) | api 7 | Minor | for-author | — | Fixed |
| C15 | The command prints `full`, and `--full` is a scope flag (pass 2) | api 8 | Informational | for-author | — | Acknowledged: no change needed, says the critic |
| C16 | Row 63 and the `Loop closed at` paragraph lacked the exception (pass 2) | api 9 | Informational | for-author | — | Fixed |
| C17 | An escalation to a critic that never runs becomes an amber (pass 2) | api 10 | Informational | for-orchestrator-synthesis | — | Fixed: the brief names the critics that run |

## ↩️ Considered Overrides

Scan: pre-filter, 388 of 1205 rows

No prior overrides matched this diff.

## ✅ Confirmed Good

| Item | Verdict | Evidence | Source | Legibility-target |
|---|---|---|---|---|
| The review costs in the research doc match the logs of every review agent | ✅ Confirmed | `scripts/loop-spend.py` run on all of them | Fact-check 7 (executed) | for-orchestrator-synthesis |

The security critic's routed claims (pass 1's three, pass 2's one) go to the third pass's fact-check as submitted claims.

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
| 2 | `workflows/review-fix-loop.md`, "Text-only branches" (pass 2) | A13, A15, A16 | distinct defects: the figures, the closing check and the cap |
| 3 | `skills/code-review/SKILL.md`, "Text-only scope" | A5, A7, A10, A17, A18, C1 | distinct defects: each states its own mechanism and fix |
