Commit: 420f3e21
Loop closed at 420f3e21
Fact-check runs: 1, 3

# Code Review Rubric

**Scope:** research/health-run-cost, full branch | **Reviewed:** 2026-12-23 | **Status: ✅ PASSES REVIEW**, every row fixed. Single-sample review; absence of findings is not an attestation.

Pass 1 (eac5c708): one fact-check run, the security critic and the performance critic, over one research doc with no code change. 
Confirming pass (420f3e21): three fact-check runs, the same two critics, then one check of the claims the critics submitted and of the fixed text. All three fact-check runs found A12.

A wrong statement in a doc is amber, not red (decision 031, comment and doc findings).

---

## 🔴 Must Fix

No red items.

## 🟡 Must Address

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | Section 5's second land changes the landed `1.` line, which `record_kept` in `scripts/build-loop.sh` refuses, so the unit could not land | Correctness | Incorrect (high) | Fact-check 20, 25 | for-author | — | ✅ Fixed in eaceb784, finished in 420f3e21 | — |
| A2 | On the `10.` line the result needs an exact, same-commit skip rule and a second land that always happens | Correctness | Medium | Security 3, Fact-check 21 | for-author | — | ✅ Fixed in eaceb784 | — |
| A3 | Step 7's merges and the release entry also go ahead of the result | Accuracy | Medium | Security 1 | for-author | — | ✅ Fixed in eaceb784 | — |
| A4 | A red after dispatch lasts longer, and a red fast set turns the slow suites off meanwhile | Correctness | Medium | Security 2 | for-author | — | ✅ Fixed in eaceb784 | — |
| A5 | The 7-minute test number could fail the change even when it works | Correctness | High | Performance 1 | for-author | — | ✅ Fixed in eaceb784 | — |
| A6 | "About 330 of 485 minutes" is the top of a range that starts near 200 | Accuracy | High | Performance 2 | for-author | — | ✅ Fixed in eaceb784 | — |
| A7 | Fewer jobs was pruned on a replay that holds file times fixed | Accuracy | Medium | Performance 3 | for-author | — | ✅ Fixed in eaceb784, finished in 420f3e21 | — |
| A8 | Parallel lint was measured but left out of the comparison | Completeness | Medium | Performance 4 | for-author | — | ✅ Fixed in eaceb784 | — |
| A9 | Combinations were not replayed; splitting files adds nothing after option C at 8 jobs | Completeness | Medium | Performance 5 | for-author | — | ✅ Fixed in eaceb784 | — |
| A10 | The idle time's median is 9 minutes, not 15, on the basis the sentence before it uses | Accuracy | Mostly accurate | Fact-check 15 | for-author | — | ✅ Fixed in eaceb784 | — |
| A11 | Smaller wording: whose load, the load ranges of both runs, the slow-down range, 17 to 74 seconds, the 9% clock gap, `health-check.bats` missing from the suites that read `docs/` | Accuracy | Mostly accurate | Fact-check 2, 3, 5, 8, 14, 17, 22 | for-author | — | ✅ Fixed in eaceb784 | — |
| A12 | The new skip rule dropped today's condition that only `chore` commits reached main since the run, so it would skip after step 7 merged code | Correctness | Incorrect (high) | Fact-check 17b, 20, 17 | for-author | — | ✅ Fixed in 157b0982 | — |
| A13 | The dispatch counts would land only after the check, so a session that died in the wait would lose them | Correctness | Medium | Security 1, 2 | for-author | — | ✅ Fixed in 157b0982 | — |
| A14 | The test number also rises when the check itself gets longer | Correctness | Medium | Performance 1 | for-author | — | ✅ Fixed in 157b0982 | — |
| A15 | Nine runs "that day" became eleven later in the evening | Accuracy | Stale | Fact-check 5 | for-author | — | ✅ Fixed in 157b0982 | — |
| A16 | Wording: "anyway", 24 of 27, 55 of 139, the 22-minute basis, the check's own dispatches in A's high end, B's 204 on another basis, G within error, "and filed", none of five | Accuracy | Mostly accurate | Fact-check 2, 8, 9, 11, 12a, 13, 14, 16, 18, 19b, 22 | for-author | — | ✅ Fixed in 157b0982 | — |

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | "No" is too strong for option B, since `docs/` holds scripts | Security 4 | Low | for-author | — | ✅ Fixed in eaceb784 |
| C2 | The 90 s target conflicts with keeping a whole-script exit test | Security 5 | Low | for-author | — | ✅ Fixed in eaceb784 |
| C3 | Every stop from step 2 to 10 can now meet a running check | Security 6 | Low | for-author | — | ✅ Fixed in eaceb784 |
| C4 | Savings of 6% and 8% are within the replay's error | Performance 6 | Low | for-author | — | ✅ Fixed in eaceb784 |
| C5 | The flake alarm has little power | Performance 7 | Low | for-author | — | ✅ Fixed in eaceb784 |
| C6 | What option A leaves keeps some of option B's value; a carry-over variant was not named | Performance 8 | Low | for-author | — | ✅ Fixed in eaceb784 |
| C7 | The "alone" CPU shares and the 16 s lint time have no saved output | Fact-check 7, 27 | Unverifiable | for-author | — | ✅ Fixed in eaceb784: the doc says how each was taken; the shares were in the session's output |
| C8 | The roadmap note compared a 4-job time with an 8-job one | Performance 2 | Low | for-author | — | ✅ Fixed in 157b0982 |
| C9 | The short answer stated outside load as a cause | Performance 3 | Low | for-author | — | ✅ Fixed in 157b0982 |
| C10 | Options A and C were never in one unit | Performance 4 | Informational | for-author | — | ✅ Fixed in 157b0982 |
| C11 | No wording for a check that ended without a verdict | Security 3 | Informational | for-author | — | ✅ Fixed in 157b0982 |
| C12 | The three reruns of the failed file have no saved output | Fact-check 10, 12b | Unverifiable | for-author | — | ✅ Fixed in 157b0982 |
| C13 | A refused result land needs step 1 to read the record from the default branch, and one "second land" was left over | Submitted claims 31b | Mostly accurate | for-author | — | ✅ Fixed in 608d8d5a |

## ↩️ Considered Overrides

No prior overrides matched this diff.

## ✅ Confirmed Good

| Item | Verdict | Evidence | Source | Legibility-target |
|---|---|---|---|---|
| The phase table, the ten-file table and the ten-run timings in section 1 | ✅ Confirmed | each cell recomputed from the raw samples and log times | Fact-check 4, 6, 10 (executed) | for-orchestrator-synthesis |
| Section 2's counts, and that the printed script is the one run | ✅ Confirmed | script re-run; every unmatched `1.` line listed and read, none a missed run | Fact-check 11 (executed) | for-orchestrator-synthesis |
| The gate accepts a second change to the landed `10. dispatch:` line and refuses one to the `1.` line; no script parses the text after the label | ✅ Confirmed | `record_kept` run on six small records; scripts/ and hooks/ searched | Submitted claim 32 (executed) | for-orchestrator-synthesis |

## ⚠️ Unverified Findings

All findings' evidence resolved.

## ⏭️ Skipped Core Critics

| Critic | Reason | Signal |
|---|---|---|
| api-consistency-reviewer | No public surface touched | `git diff --stat main...HEAD`: one `docs/*.md` file |

## 🧩 Composition check

| Cluster | File / lines | Fragments | Disposition |
|---|---|---|---|
| 1 | the research doc, section 5 | A1, A2, A5 | distinct defects: where the result goes, when it may be trusted, and what is measured |
| 3 | the research doc, section 5's skip rule and lands | A12, A13 | distinct defects: when a result may be trusted, and what the wait can lose |
| 2 | the research doc, section 4's table and reasons | A3, A6, A7, C1 | distinct defects: each states its own fix |

---

To pass review: all 🔴 items must be resolved. All 🟡 items must be either fixed or
carry a qualifying author note. 🟢 items are optional.
