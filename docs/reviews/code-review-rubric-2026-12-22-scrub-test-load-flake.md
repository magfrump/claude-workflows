Commit: 047b7c28
Fact-check runs: 1

# Code Review Rubric

**Scope:** `main...HEAD` (pass 1, full branch) | **Reviewed:** 2026-12-22 | **Status: 🟡 CONDITIONAL PASS** — 0 red; every amber fixed, final confirming pass to follow

---

## 🔴 Must Fix

None.

---

## 🟡 Must Address

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | A comment said a scrub killed late can leave status 0. The script's `pipefail` and `-e` return the scrub's own 137 | Correctness of comment | Incorrect (doc only) | Fact-check claim 19, security finding 2 | for-author | — | ✅ Fixed | Comment and the extra check it explained removed |
| A2 | The research doc said the same in two places | Doc | Incorrect (doc only) | Fact-check claims 2, 5 | for-author | — | ✅ Fixed | Both rewritten |
| A3 | The research doc said no quiet moment was found; the watcher had found one at 21:17 | Doc | Incorrect (doc only) | Fact-check claim 6 | for-author | — | ✅ Fixed | Quiet figures added. Commit 047b7c28's message still says it; the fixing commit's message corrects it |
| A4 | The survey gave `mode1-equiv.py` a 5 s limit it strips before running | Doc | Incorrect (doc only) | Fact-check claim 14 | for-author | — | ✅ Fixed | Row corrected |
| A5 | The survey's `health-check-lock.bats` row was imprecise | Doc | Mostly accurate | Fact-check claim 15 | for-author | — | ✅ Fixed | Reworded |
| A6 | The survey missed `CC_FIREWALL_LOCK_WAIT=1`, two 20 s sleeps and the fixed waits in `install-host.bats` | Doc | Mostly accurate | Fact-check claim 16 | for-author | — | ✅ Fixed | Added |
| A7 | The comment's CPU figures held only on a busy machine | Correctness of comment | Mostly accurate | Fact-check claim 21, performance finding 3 | for-author | — | ✅ Fixed | Quiet and busy figures both given |

---

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | Slow work spread over many processes, or slow without CPU, passes unless it reaches 300 s: `ulimit -t` counts CPU per process | performance 1, security 1 | Low | for-author | — | ✅ Fixed (stated in the comment and the research doc) |
| C2 | A blocking hang holds a test slot for 300 s; 120 would do | performance 2 | Low | for-author | — | Won't-Fix: the slowest good run took 28.5 s at load 64, and 300 keeps the wall limit out of reach of load. Revisit if a hang here ever costs a health-check run |
| C3 | The limit on the 80 KB run cannot tell a fast scrub from a slow one; nor could `timeout 20` | performance 4 | Informational | for-orchestrator-synthesis | — | Won't-Fix: its output check is the point; the limit only ends a hang. Revisit if that fixture changes |
| C4 | A scrub up to about 9 times slower passes on a quiet machine | performance 5 | Informational | for-orchestrator-synthesis | — | Won't-Fix: the same as before in kind; the test targets the old algorithm. Revisit if a smaller slowdown ever matters |
| C5 | Five earlier runs in the same test have no time limit | performance 6 | Informational | for-orchestrator-synthesis | — | Won't-Fix: not changed by this branch, no hang seen. Revisit if one hangs |
| C6 | The timing tables' raw output was not kept | Fact-check claim 7 | Unverifiable | for-author | — | Won't-Fix: the fact-check reproduced the pattern. Revisit if the 12 s limit is retuned |

---

## ↩️ Considered Overrides

Scan: pre-filter, 191 of 1099 rows

No prior overrides matched this diff.

The installed pre-filter was missing (`~/.claude/scripts/override-log-prefilter.py`), so `main`'s copy ran.

---

## ✅ Confirmed Good

Left to the final pass.

---

## ⚠️ Unverified Findings

All findings' evidence resolved.

---

## ⏭️ Skipped Core Critics

| Critic | Reason | Signal |
|---|---|---|
| api-consistency-reviewer | No public surface touched | the diff is one test body and a working doc |

---

## 🧩 Composition check

| Cluster | File / lines | Fragments | Disposition |
|---|---|---|---|
| 1 | `test/scripts/dev-cycle.bats:169-187` | A1, A7, C1 | distinct defects: each names its own wrong or missing statement and its fix |

---

To pass review: all 🔴 items must be resolved. All 🟡 items must be either fixed or carry a qualifying author note. 🟢 items are optional.
