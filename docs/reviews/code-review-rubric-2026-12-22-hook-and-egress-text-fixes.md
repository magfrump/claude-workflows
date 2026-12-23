Commit: 4f3af792
Fact-check runs: 1

# Code Review Rubric

**Scope:** main...4f3af792 (loop pass 1, full branch) | **Reviewed:** 2026-12-22 | **Status: ✅ PASSES** — no red or amber items; the final confirming pass follows

---

## 🔴 Must Fix

None.

---

## 🟡 Must Address

None.

---

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | The bare-host guide let a reader take an `Edit` deny as a full stop on Bash writes, though the hook header lists other writers and a literal `install` or `ln -sf` as getting through (`guides/bare-host-hook-wiring.md`) | security-reviewer | Informational | for-author | — | ✅ Fixed in the commit after 4f3af792 |
| C2 | The usage guide left out that both Gradle probes requested `/` only (`guides/cc-isolated-usage.md`) | security-reviewer | Informational | for-author | — | ✅ Fixed in the commit after 4f3af792 |
| C3 | The research doc's status line named this rubric before it existed | code-fact-check | Unverifiable | for-author | — | ✅ Fixed by this file |
