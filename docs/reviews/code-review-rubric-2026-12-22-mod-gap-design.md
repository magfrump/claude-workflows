Commit: 20ce8c04
Loop-pass short-circuit: used at 20ce8c04
Fact-check runs: 1

# Code Review Rubric

**Scope:** research/mod-gap-design, full branch | **Reviewed:** 2026-12-22 | **Status: ✅ PASSES REVIEW** — single-sample review; absence of findings is not an attestation

Pass 1 stopped after the fact-check (one behavioural red), so no critic has run yet.

## 🔴 Must Fix

| # | Finding | Domain | Severity | Source | Location | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|---|---|
| R1 | The check sketch reports "refused both planted mods" (exit 0) when the session stalls or dies after its liveness hook and before the mods load; its header promises exit 3 | Correctness | Incorrect (high) | Fact-check claim 21b, executed | `runs/mod-gap-design-2026-12-22/tools/cc-mod-check.sh.txt:8,30-34` | for-author | — | ✅ Fixed in 32b16c8d: "refused" also needs the session's result object; four stall and crash cases added |

## 🟡 Must Address

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | The 564 verdicts ran under the both-ids file, not the long-id file the doc picks | Accuracy | Mostly accurate | Fact-check 3 | for-author | — | ✅ Fixed in 32b16c8d | — |
| A2 | The launcher's second probe runs only when the first fails | Accuracy | Mostly accurate | Fact-check 8 | for-author | — | ✅ Fixed in 32b16c8d | — |
| A3 | "About 1.3 seconds" rested on one run | Accuracy | Mostly accurate | Fact-check 18 | for-author | — | ✅ Fixed in 32b16c8d | — |
| A4 | The list of files the Q-487 branch changes was partial | Accuracy | Mostly accurate | Fact-check 25 | for-author | — | ✅ Fixed in 32b16c8d | — |
| A5 | "Hooks run in every phase with the option" left out the `--safe-mode` phase | Accuracy | Mostly accurate | Fact-check 26 | for-author | — | ✅ Fixed in 32b16c8d | — |
| A6 | The re-run steps did not say where the tracer binary goes or that the order matters | Accuracy | Mostly accurate | Fact-check 28 | for-author | — | ✅ Fixed in 32b16c8d | — |
| A7 | The tracer's header claims every path call; it redirects open, stat, access and readlink calls | Accuracy | Mostly accurate | Fact-check 29 | for-author | — | ✅ Fixed in 32b16c8d | — |
| A8 | A label in `mod-check-cases.sh` named a "hangs up" case that did not run | Accuracy | Mostly accurate | Fact-check 30 | for-author | — | ✅ Fixed in 32b16c8d | — |
| A9 | The design did not answer the last probe doc's warning that older releases may ignore the long id | Design | Unrouted-Escalation | Fact-check 4 | for-author | — | ✅ Fixed in 32b16c8d | — |

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | The first draft and the LD_PRELOAD attempt are not stored, so those two history notes cannot be checked | Fact-check 31 | Unverifiable | for-orchestrator-synthesis | — | Won't-Fix: history notes, no result rests on them |

## ↩️ Considered Overrides

No prior overrides matched this diff.

## ✅ Confirmed Good

Left to the confirming pass.

## ⚠️ Unverified Findings

All findings' evidence resolved.

## ⏭️ Skipped Core Critics

| Critic | Reason | Signal |
|---|---|---|
| security, performance, api-consistency | loop-pass short-circuit (behavioral red confirmed) | fact-check claim 21b |

## 🧩 Composition check

No multi-source co-located clusters qualified.
