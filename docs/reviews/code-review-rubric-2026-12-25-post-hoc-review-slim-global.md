Commit: c8f8fc14
Loop closed at c8f8fc14
Fact-check runs: 1, 3, 3

# Code Review Rubric

**Scope:** `80541c27..c9669a5f`, limited to 16608b6f, a4c01bdb and the merge's own combination (pass 1: code already on main; its rows say what to change, and nothing is fixed on this branch), then this branch's report and records (passes 2 and 3, `git diff main...HEAD`) | **Reviewed:** 2026-12-25 | **Status: ✅ PASSES REVIEW** — single-sample review; absence of findings is not an attestation

F-numbers are the findings in `docs/working/research-2026-12-25-post-hoc-review-slim-global.md`. R1, A1 to A6, C1 to C7, the Confirmed Good rows and the composition check come from pass 1, whose fact-check report is at a8557a03 under the merged report's name; A7 to A17 come from pass 2, whose merged report is at 6c8bff74, and A18 to A26 and C8 from pass 3. The loop ended on exit 3 of the review-fix loop: the last pass's findings are fixed, and no pass read those fixes. A `Split` row names follow-up unit 1 or 2 in that report's "For the dev cycle" section. The ready marker carries both units for the cycle to file on the roadmap, which this branch may not edit; until then they are tracked only there.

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
| A7 | Report: it gave "no network here" as the reason a `gh` claim was not run; `gh` reaches GitHub, and only a login is missing | Docs | Incorrect (high), doc only | Pass 2 fact-check 14 | for-author | — | ✅ Fixed in 6c8bff74 | — |
| A8 | Rubric: the `Split` and `Deferred` cells did not say where the follow-up is tracked | Docs | Mostly accurate | Pass 2 fact-check 1, 3 | for-author | — | ✅ Fixed in 6c8bff74 | — |
| A9 | Rubric C4 and the report called two lines over-cautious that also delete the remote branch | Docs | Mostly accurate | Pass 2 fact-check 4, 25 | for-author | — | ✅ Fixed in 6c8bff74 | — |
| A10 | Report: it left out files that 16608b6f changed | Docs | Mostly accurate | Pass 2 fact-check 8 | for-author | — | ✅ Fixed in 6c8bff74 | — |
| A11 | Report: "None of the reviewed files has changed" missed `docs/roadmap.md` | Docs | Mostly accurate | Pass 2 fact-check 10 | for-author | — | ✅ Fixed in 6c8bff74 | — |
| A12 | Report: F2's fix left `workflows/branch-strategy.md:397` contradicting it | Docs | Mostly accurate | Pass 2 fact-check 15 | for-author | — | ✅ Fixed in 6c8bff74 | — |
| A13 | Report: F3's fix broke a quotation at `:366`, and its range would have dropped words to keep | Docs | Mostly accurate | Pass 2 fact-check 16, 17 | for-author | — | ✅ Fixed in 6c8bff74 | — |
| A14 | Report: F5's proposed words forbade the ordinary pushes to a draft that Q-544 [1] allows | Docs | Mostly accurate | Pass 2 fact-check 20 | for-author | — | ✅ Fixed in 6c8bff74 | — |
| A15 | Report: F8 missed the guide's own check, and that 16608b6f reworked the `code-simplifier` line | Docs | Mostly accurate | Pass 2 fact-check 23, 24 | for-author | — | ✅ Fixed in 6c8bff74 | — |
| A16 | Report: the pointer tables missed three files that name a mode or the debugging defaults (all resolve) | Docs | Mostly accurate | Pass 2 fact-check 29 | for-author | — | ✅ Fixed in 6c8bff74 | — |
| A17 | Report: the reason given for no plan document was wrong | Docs | Mostly accurate | Pass 2 fact-check 34 | for-author | — | ✅ Fixed in 6c8bff74 | — |
| A18 | Report: F2 told a session to close the refresh PR without asking, which "Operating Modes" does not allow in /active mode and F3 contradicts | Approval rule | Medium | Pass 3 security 1 | for-author | — | ✅ Fixed after c8f8fc14, in the commit that closes the loop (not read by a further pass) | — |
| A19 | Report: F1's `--body` placeholder invited PR titles into a double-quoted shell string | Shell safety | Medium | Pass 3 security 2 | for-author | — | ✅ Fixed after c8f8fc14, in the commit that closes the loop (not read by a further pass) | — |
| A20 | Report: F2 said to close the PR "once `dev` is promoted"; the refresh is promoted to `dev` | Docs | Mostly accurate | Pass 3 fact-check 15 | for-author | — | ✅ Fixed after c8f8fc14, in the commit that closes the loop (not read by a further pass) | — |
| A21 | Report: F2 left `workflows/branch-strategy.md:252` and `:440` saying every PR head is merged | Docs | Mostly accurate | Pass 3 fact-check 14 | for-author | — | ✅ Fixed after c8f8fc14, in the commit that closes the loop (not read by a further pass) | — |
| A22 | Report: the k=1 fact-check report was said to be in `docs/reviews/`; it is only at a8557a03 | Docs | Stale | Pass 3 fact-check 9 | for-author | — | ✅ Fixed after c8f8fc14, in the commit that closes the loop (not read by a further pass) | — |
| A23 | Report: "these commits" took in the merge, which also brought in `skills/dev-cycle/SKILL.md`, changed since | Docs | Mostly accurate | Pass 3 fact-check 10 | for-author | — | ✅ Fixed after c8f8fc14, in the commit that closes the loop (not read by a further pass) | — |
| A24 | Report: F5 quoted `:94` for `:434` too, and gave no words for that row | Docs | Mostly accurate | Pass 3 fact-check 19 + security 3 | for-author | — | ✅ Fixed after c8f8fc14, in the commit that closes the loop (not read by a further pass) | — |
| A25 | Report: F7 and F8 counted as three fixes; the guide's own check makes four | Docs | Mostly accurate | Pass 3 fact-check 32 | for-author | — | ✅ Fixed after c8f8fc14, in the commit that closes the loop (not read by a further pass) | — |
| A26 | Rubric: the Confirmed Good rows and composition check also use pass 1's claim numbers | Docs | Mostly accurate | Pass 3 fact-check 1 | for-author | — | ✅ Fixed after c8f8fc14, in the commit that closes the loop (not read by a further pass) | — |

---

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | F5: "Opening a PR" pushes and opens a PR without saying that only a draft goes without asking in /away mode (`workflows/branch-strategy.md:94-99`; older text) | security 3 | Low | for-author | — | 🟢 Open: in follow-up unit 1 |
| C2 | F6: step 5a pushes a rebased branch without saying it is a force-push that needs approval (`workflows/pr-prep.md:314`, `guides/pr-prep-quick-ref.md:65`; older text) | security 2 + API consistency F6 | Low | for-author | — | 🟢 Open: in follow-up unit 1 |
| C3 | F8: the trigger guide says it covers all skills; it names 25 of 37 (`guides/skill-trigger-guide.md:5`) | API consistency F5 | Minor | for-author | — | 🟢 Open: in follow-up unit 1 |
| C4 | `workflows/parallel-worktrees.md:62` asks for approval to delete merged branches, which Operating Modes exempts (older text; `workflows/branch-strategy.md:120` and `:436` also delete the remote branch, so they ask rightly) | API consistency F7 | Informational | for-orchestrator-synthesis | — | 🟢 Open: no change proposed, errs on the safe side |
| C5 | No text says whether a session may mark its draft PR ready in /away mode (`workflows/pr-prep.md:440`) | security 4 | Informational | for-orchestrator-synthesis | — | 🟢 Open |
| C6 | "Most subagents" load the global file: no repo file records which (`global-instructions/CLAUDE.md:3`) | Fact-check 6 | Unverifiable | for-orchestrator-synthesis | — | 🟢 Open |
| C7 | 16608b6f says the affected suites were rerun; no log is named. They pass on this tree | Fact-check 19b | Unverifiable | for-orchestrator-synthesis | — | 🟢 Open |
| C8 | Report: F6's words for `workflows/pr-prep.md:314` named approval only for the force-push, not for an ordinary push in /active mode | Pass 3 security 4 | Informational | for-author | — | ✅ Fixed after c8f8fc14 |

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
| security-reviewer (pass 2 only), api-consistency-reviewer (passes 2 and 3) | The diff is a report and its records; both critics read the code it reports on in pass 1 | `git diff --stat main...HEAD`: only files under `docs/` |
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
