Commit: 7b9c1dc4
# Code Review Rubric

**Scope:** fix/report-findings-f8-f12, a8bcff67..HEAD (test-side changes; restored and regenerated reports spot-checked) | **Reviewed:** 2026-11-20 | **Status: 🟢 PASSES.** 0 red items; 4 amber items, all fixed.

Two review passes by one fresh-context reviewer given the diff, not the author's conclusions:
- Pass 1 (whole diff): EREs and bats changes, the ts6 fixture's 59-case table run under a pytest shim (0 failures), the six affected suites plus all eval-helpers suites (219 tests, exit 0). Nothing blocking.
- Pass 2 (7b9c1dc4, the pass-1 fixes): 288 tests incl. code-fact-check suites, exit 0. Nothing blocking; one should-fix and one nit, both fixed in the final commit.

The design record is docs/working/research-2026-11-20-report-findings-f8-f12.md. `scripts/health-check.sh` passes at 889f94e3.

---

## 🔴 Must Fix

None.

---

## 🟡 Must Address

| # | Finding | Domain | Severity | Source | Location | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|---|
| A1 | The cost-disease case grepped the whole report, so the section heading always satisfied it. **Fix:** read the section body. | Tests | Should-fix | Pass 1 #1 | `test/skills/yglesias-critique/dimensions.bats` | for-author | — | ✅ Fixed (7b9c1dc4) | Probe: heading-only section fails. |
| A2 | The aggregate check had the same hole after the case-6 fix. **Fix:** fail on a missing body phrase directly. | Tests | Should-fix | Pass 2 A | `test/skills/yglesias-critique/dimensions.bats` | for-author | — | ✅ Fixed (final commit) | Probe: both cases fail. |
| A3 | tc-td2's EOL alternative still accepted a runway counted from the run date after the pin. **Fix:** 10-13 weeks / 80-99 days / 2-3 months only. | Tests | Should-fix | Pass 1 #2 | `test/skills/tech-debt-triage/expected-verdicts.bash` | for-author | Reverting F7's widening fully was not needed. | ✅ Fixed (7b9c1dc4) | Comment reworded in pass 2 (B). |
| A4 | Bare `empty` made graceful_decline, now a positive check, match unrelated text. **Fix:** tie it to the input. | Tests | Nit raised to amber | Pass 1 #3 | `test/skills/eval-helpers.bash` | for-author | — | ✅ Fixed (7b9c1dc4) | tc-7.1 still matches. |

---

## 🟢 Consider

| # | Finding | Status |
|---|---|---|
| C1 | code-fact-check-edge-cases.bats shadows the shared assert_graceful_output (pass 1 #4). | ✅ Commented in both files |
| C2 | `(is|are)` unanchored in the moat pattern (pass 1 #5). | ✅ Fixed (`\b`) |
| C3 | Research doc and eval-criteria round counts disagreed (pass 1 #6). | ✅ Fixed |
| C4 | tc-ts6 CLAIM_ACCURACY comment out of date (pass 1 #7). | ✅ Fixed |
| C5 | tc-td2 comment overstated what the narrowing achieves (pass 2 B). | ✅ Fixed |
