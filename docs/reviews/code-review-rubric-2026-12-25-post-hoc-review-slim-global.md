Commit: d1f35fb1
Fact-check runs: 1

# Code Review Rubric

**Scope:** `80541c27..c9669a5f`, limited to 16608b6f, a4c01bdb and the merge's own combination (code already on main; the rows say what to change, and nothing is fixed on this branch) | **Reviewed:** 2026-12-25 | **Status: ✅ PASSES REVIEW** — single-sample review; absence of findings is not an attestation

F-numbers are the findings in `docs/working/research-2026-12-25-post-hoc-review-slim-global.md`. A `Split` row moves to the follow-up unit named in that report's "For the dev cycle" section and in this branch's ready marker, for the cycle to file.

---

## 🔴 Must Fix

| # | Finding | Domain | Severity | Source | Location | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|---|---|
| R1 | F1: `gh pr create` has no `--title` or `--body`, so with no terminal it exits 1 after the push has gone out, leaving a pushed branch with no draft PR | Behaviour | Incorrect (high), executed; security rates it Low, API consistency Inconsistent | Fact-check 17a. Convergence: security + API consistency | `workflows/branch-strategy.md:334` | for-author | — | Split: follow-up unit 1 of the report (on main already; `workflows/` needs the owner's review) |

---

## 🟡 Must Address

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | F2: step 1 lists the last refresh's draft PR as work to integrate, so the old branch is merged whole (`workflows/branch-strategy.md:229-237`, `:327-335`) | Behaviour | Stale (high); Inconsistent | Fact-check 17c + API consistency F1 | for-author | — | Split: follow-up unit 1 | — |
| A2 | F3: the Done-when item, the quick reference and the approval prompt don't mention the draft PR (`workflows/branch-strategy.md:401`, `:440`, `:356-358`) | Docs | Stale (high); Minor | Fact-check 17d + API consistency F3 | for-author | — | Split: follow-up unit 1 | — |
| A3 | F4: the direct-answer sentence leaves out row 12, whose example is a question (`global-instructions/CLAUDE.md:7`) | Docs | Mostly accurate | Fact-check 7 | for-author | — | Split: follow-up unit 2 | — |
| A4 | F7: the condition names `scripts/questions.sh`; the copied text runs `~/.claude/scripts/questions.sh` (`guides/cross-project-setup.md:7`) | Docs | Mostly accurate; Minor | Fact-check 12 + API consistency F4 | for-author | — | Split: follow-up unit 1 | — |
| A5 | F8: `code-simplifier` is described by goals its own file doesn't state (`guides/skill-trigger-guide.md:126`) | Docs | Mostly accurate | Fact-check 14b | for-author | — | Split: follow-up unit 1 | — |
| A6 | Commit a4c01bdb's message says the workflow "opens the integration branch as a draft PR"; the command doesn't yet | Docs | Mostly accurate | Fact-check 18a | for-author | — | Accepted-immutable | [auto: code-review] a merged commit message cannot be edited; R1 carries the fix |

---

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | F5: "Opening a PR" pushes and opens a PR without saying that only a draft goes without asking in /away mode (`workflows/branch-strategy.md:94-99`; older text) | security 3 | Low | for-author | — | Deferred: follow-up unit 1 |
| C2 | F6: step 5a pushes a rebased branch without saying it is a force-push that needs approval (`workflows/pr-prep.md:314`, `guides/pr-prep-quick-ref.md:65`; older text) | security 2 + API consistency F6 | Low | for-author | — | Deferred: follow-up unit 1 |
| C3 | F8: the trigger guide says it covers all skills; it names 25 of 37 (`guides/skill-trigger-guide.md:5`) | API consistency F5 | Minor | for-author | — | Deferred: follow-up unit 1 |
| C4 | Three lines ask for approval to delete merged branches, which Operating Modes exempts (`workflows/parallel-worktrees.md:62`, `workflows/branch-strategy.md:120`, `:436`; older text) | API consistency F7 | Informational | for-orchestrator-synthesis | — | Won't-Fix: errs on the safe side |
| C5 | No text says whether a session may mark its draft PR ready in /away mode (`workflows/pr-prep.md:440`) | security 4 | Informational | for-orchestrator-synthesis | — | 🟢 Open |
| C6 | "Most subagents" load the global file: no repo file records which (`global-instructions/CLAUDE.md:3`) | Fact-check 6 | Unverifiable | for-orchestrator-synthesis | — | 🟢 Open |
| C7 | 16608b6f says the affected suites were rerun; no log is named. They pass on this tree | Fact-check 19b | Unverifiable | for-orchestrator-synthesis | — | 🟢 Open |

---

## ↩️ Considered Overrides

Scan: pre-filter, 537 of 1192 rows

No prior overrides matched this diff.

---

## ✅ Confirmed Good

| Item | Verdict | Evidence | Source | Legibility-target |
|---|---|---|---|---|
| The /away push sentence says what Q-544 [1] chose | ✅ Confirmed | `global-instructions/CLAUDE.md:103` — "ask before any other push"; fact-check claim 9 | Fact-check | for-orchestrator-synthesis |
| The never line parses and covers `guides/owner-questions.md` | ✅ Confirmed | `docs/dev-cycle.md:11` — "Self-merge never: workflows/ guides/owner-questions.md"; fact-check claim 4 (a full refused merge was not run) | Fact-check | for-orchestrator-synthesis |

---

## ⚠️ Unverified Findings

All findings' evidence resolved.

---

## ⏭️ Skipped Core Critics

| Critic | Reason | Signal |
|---|---|---|
| performance-reviewer | Prose, one settings value and one test string; no logic, loop or query | `git show --stat` of 16608b6f and a4c01bdb |

---

## 🧩 Composition check

| Cluster | File / lines | Fragments | Disposition |
|---|---|---|---|
| 1 | `workflows/branch-strategy.md:327-358` | R1, A1, A2 | distinct defects: a missing flag, a missing exclusion and stale summaries, each with its own full fix |
| 2 | `global-instructions/CLAUDE.md:103` | security table, fact-check 9 | does not qualify: no 🔴 or 🟡 fragment |

---

To pass review: all 🔴 items must be resolved. All 🟡 items must be either fixed or
carry a qualifying author note (a discoverable TODO or a concrete revisit trigger; see
"Qualifying author note" in `skills/code-review/references/rubric.md`). 🟢 items are optional.
