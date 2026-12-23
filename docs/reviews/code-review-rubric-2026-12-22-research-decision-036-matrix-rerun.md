Commit: 7f8401a4
Fact-check runs: 1

# Code Review Rubric

**Scope:** research/decision-036-matrix-rerun, full branch (pass 1, loop pass) | **Reviewed:** 2026-12-22 | **Status: 🟡 CONDITIONAL PASS** — every row below is fixed; the confirming pass is still to run

Pass 1 (7f8401a4): one fact-check run and the security critic, over one research doc with no code change. A wrong statement in a doc is amber, not red (decision 031, comment and doc findings do not block as behaviour).

---

## 🔴 Must Fix

No red items.

## 🟡 Must Address

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | "The workflows side now loads a sandbox file, so neither half can run its tests alone": neither could before a51fee8b either | Accuracy | Incorrect (high) | Fact-check 1 | for-author | — | ✅ Fixed in the pass 1 fix commit | — |
| A2 | The trigger's text does not call 1 of 43 the both-sides count; only the brief does | Accuracy | Incorrect (medium) | Fact-check 3b | for-author | — | ✅ Fixed in the pass 1 fix commit | — |
| A3 | The link did not start running both ways at a51fee8b: `hooks/live-verify-gate.sh` and `scripts/lib/runtime-log.sh` are older ties | Accuracy | Incorrect (high) | Fact-check 14, Security 1 | for-author | — | ✅ Fixed in the pass 1 fix commit | — |
| A4 | Copying or moving the scan alone does not repair H4; `hooks/wiring.json` and two log writers are needed too | Accuracy | Incorrect (high) | Fact-check 23b | for-author | — | ✅ Fixed in the pass 1 fix commit | — |
| A5 | The working doc does have a criterion the ledger friction bears on (S1) | Accuracy | Incorrect (medium) | Fact-check 24b | for-author | — | ✅ Fixed in the pass 1 fix commit | — |
| A6 | The candidate snippet lists commits while the draft trigger counts landings, and prints nothing outside the root directory | Correctness | Incorrect (medium) | Fact-check 27b, Security 2 | for-author | — | ✅ Fixed in the pass 1 fix commit | — |
| A7 | Smaller wording: the `LEDGER` list, what 7de62b97's skill edits do, "commit" against "landing", how the watching file is split, FP-088's cause | Accuracy | Mostly accurate | Fact-check 6, 10b, 11, 17, 25 | for-author | — | ✅ Fixed in the pass 1 fix commit | — |

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | The H4 repair options should name H1 and S3 of `docs/constraints.md` | Security 3 | Informational | for-author | — | ✅ Fixed in the pass 1 fix commit |
| C2 | The reproduction recipe deletes by bare directory name | Security 4 | Informational | for-author | — | ✅ Fixed in the pass 1 fix commit |
| C3 | Say whether the draft trigger leaves out `hooks/` and `scripts/` on purpose | Security 1 | Low | for-author | — | ✅ Fixed in the pass 1 fix commit |

## ↩️ Considered Overrides

No prior overrides matched this diff.

## ✅ Confirmed Good

| Item | Verdict | Evidence | Source | Legibility-target |
|---|---|---|---|---|
| Every count in sections 1 and 3 is what the appendix script prints, "had to" rows aside | ✅ Confirmed | script extracted from the doc and run; all cells compared | Fact-check 2, 5, 7, 13 (executed) | for-orchestrator-synthesis |
| The H4 table's five results | ✅ Confirmed | each suite re-run in fresh `git archive` copies: 13 ok, 11 not ok, 17 ok, 17 not ok, 13 not ok | Fact-check 22 (executed) | for-orchestrator-synthesis |

## ⚠️ Unverified Findings

All findings' evidence resolved.

## ⏭️ Skipped Core Critics

| Critic | Reason | Signal |
|---|---|---|
| performance-reviewer | Docs only, no logic, query or dependency change | `git diff --stat main...HEAD`: one `docs/*.md` file |
| api-consistency-reviewer | No public surface touched | same |

## 🧩 Composition check

| Cluster | File / lines | Fragments | Disposition |
|---|---|---|---|
| 1 | the research doc, section 3's link paragraph | A3, C3 | distinct defects: each states its own fix |
| 2 | the research doc, the candidate snippet | A6 (both sources) | distinct defects: one finding, already merged |

---

To pass review: all 🔴 items must be resolved. All 🟡 items must be either fixed or
carry a qualifying author note. 🟢 items are optional.
