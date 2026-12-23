Commit: 74545b31
Fact-check runs: 1, 3

# Code Review Rubric

**Scope:** research/decision-036-matrix-rerun, full branch | **Reviewed:** 2026-12-22 | **Status: ✅ PASSES REVIEW** — single-sample review; absence of findings is not an attestation

Pass 1 (7f8401a4): one fact-check run and the security critic, over one research doc with no code change. Pass 2 (74545b31), the full confirming pass: three fact-check runs and the security critic. It found no red; its ambers (A8 to A15) are fixed in the commit that adds this text, which got the fix-drift check and re-runs of the script and snippet but **no further full pass**. Fact-check runs and claims that found a row are given as run/claim. A wrong statement in a doc is amber, not red (decision 031, comment and doc findings do not block as behaviour).

---

## 🔴 Must Fix

No red items.

## 🟡 Must Address

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | "The workflows side now loads a sandbox file, so neither half can run its tests alone": neither could before a51fee8b either | Accuracy | Incorrect (high) | Fact-check 1 | for-author | — | ✅ Fixed in 74545b31 | — |
| A2 | The trigger's text does not call 1 of 43 the both-sides count; only the brief does | Accuracy | Incorrect (medium) | Fact-check 3b | for-author | — | ✅ Fixed in 74545b31 | — |
| A3 | The link did not start running both ways at a51fee8b: `hooks/live-verify-gate.sh` and `scripts/lib/runtime-log.sh` are older ties | Accuracy | Incorrect (high) | Fact-check 14, Security 1 | for-author | — | ✅ Fixed in 74545b31 | — |
| A4 | Copying or moving the scan alone does not repair H4; `hooks/wiring.json` and two log writers are needed too | Accuracy | Incorrect (high) | Fact-check 23b | for-author | — | ✅ Fixed in 74545b31 | — |
| A5 | The working doc does have a criterion the ledger friction bears on (S1) | Accuracy | Incorrect (medium) | Fact-check 24b | for-author | — | ✅ Fixed in 74545b31 | — |
| A6 | The candidate snippet lists commits while the draft trigger counts landings, and prints nothing outside the root directory | Correctness | Incorrect (medium) | Fact-check 27b, Security 2 | for-author | — | ✅ Fixed in 74545b31 | — |
| A7 | Smaller wording: the `LEDGER` list, what 7de62b97's skill edits do, "commit" against "landing", how the watching file is split, FP-088's cause | Accuracy | Mostly accurate | Fact-check 6, 10b, 11, 17, 25 | for-author | — | ✅ Fixed in 74545b31 | — |
| A8 | "No longer half of it" holds by commit, not by landing (34 of 54) | Accuracy | Incorrect (medium) | Pass 2: 3/5 | for-author | — | ✅ Fixed in the pass 2 fix commit | — |
| A9 | f8245afa is one related unit with comment-only sandbox changes, not a batch of unrelated units | Accuracy | Incorrect (high) | Pass 2: 3/10a | for-author | — | ✅ Fixed in the pass 2 fix commit | — |
| A10 | Only the questions files are closed to every build loop, and the dev cycle does not write decision records | Accuracy | Incorrect (high) | Pass 2: 2/7c | for-author | — | ✅ Fixed in the pass 2 fix commit | — |
| A11 | The log-format tie dates from 4cb6e0e1 and 17b960b7, not d4ffb3ff | Accuracy | Incorrect (high) | Pass 2: 1/13, 2/15b, 3/15 | for-author | — | ✅ Fixed in the pass 2 fix commit | — |
| A12 | "Three ties" and "first direct load" are too strong: there are more ties, and a test loaded a sandbox script earlier (a re-fire of A3: the count is dropped, not corrected) | Accuracy | Incorrect (medium) | Pass 2: 1/14, 1/15, 2/13, 3/12 | for-author | — | ✅ Fixed in the pass 2 fix commit | — |
| A13 | The H4 repair list is still short (a re-fire of A4: the list is dropped, not extended) | Accuracy | Mostly accurate | Pass 2: 1/19, 2/24 | for-author | — | ✅ Fixed in the pass 2 fix commit | — |
| A14 | The reason for leaving `scripts/` out of the draft trigger does not hold, and leaving it out hides the scan-to-digest interface | Correctness | Mostly accurate; Low | Pass 2: 2/28a, 3/23, Security 1 | for-author | — | ✅ Fixed in the pass 2 fix commit: `scripts/` is in the trigger and the snippet | — |
| A15 | Smaller wording: the gate's trailers, "out of date" against "wrong when written", the `cp -r` statement, no command for the six gate commits | Accuracy | Mostly accurate | Pass 2: 1/24, 2/30, 2/31, 3/13, 3/25, 3/26 | for-author | — | ✅ Fixed in the pass 2 fix commit | — |

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | The H4 repair options should name H1 and S3 of `docs/constraints.md` | Security 3 | Informational | for-author | — | ✅ Fixed in 74545b31 |
| C2 | The reproduction recipe deletes by bare directory name | Security 4 | Informational | for-author | — | ✅ Fixed in 74545b31 |
| C3 | Say whether the draft trigger leaves out `hooks/` and `scripts/` on purpose | Security 1 | Low | for-author | — | ✅ Fixed in 74545b31 |
| C4 | An error or git's `diff.relative` setting could make the snippet print nothing | Security 2 (pass 2) | Informational | for-author | — | ✅ Fixed in the pass 2 fix commit |
| C5 | A change split across two landings is never listed | Security 3 (pass 2) | Informational | for-author | — | ✅ Fixed in the pass 2 fix commit: the doc says so |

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
