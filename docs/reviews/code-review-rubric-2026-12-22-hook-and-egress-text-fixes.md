Commit: b025acdd
Fact-check runs: 1, 3

# Code Review Rubric

**Scope:** main...b025acdd (pass 2, full branch) | **Reviewed:** 2026-12-22 | **Status: ✅ PASSES** — no red items; both amber rows fixed in d155b96d; a further confirming pass follows

---

## 🔴 Must Fix

None.

---

## 🟡 Must Address

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | "other writers get through" was wider than the evidence: the hook does not check them, but Claude Code denies a literal `>`, and `dd`, `rsync`, `rm` and others were not measured (`guides/bare-host-hook-wiring.md`) | Docs | Mostly accurate | Fact-check, pass 2 (r1, r3; r2 Verified) | for-author | — | ✅ Fixed in d155b96d | The restatement is gone; the guide points to the hook header |
| A2 | "an argument ... is not literal" left out `cd -`, which the hook also declines (`guides/bare-host-hook-wiring.md`) | Docs | Mostly accurate | Fact-check, pass 2 (r1; r2, r3 Verified with the caveat) | for-author | — | ✅ Fixed in d155b96d | As A1; the research doc's table names `cd -` |

---

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | The bare-host guide let a reader take an `Edit` deny as a full stop on Bash writes (`guides/bare-host-hook-wiring.md`) | security-reviewer, pass 1 | Informational | for-author | — | ✅ Fixed in a720d781, reworded in d155b96d |
| C2 | The usage guide left out that both Gradle probes requested `/` only (`guides/cc-isolated-usage.md`) | security-reviewer, pass 1 | Informational | for-author | — | ✅ Fixed in a720d781 |
| C3 | The research doc's status line named this rubric before it existed | Fact-check, pass 1 | Unverifiable | for-author | — | ✅ Fixed by this file |
| C4 | The guide limited the `install` / `ln -sf` gap to a literal path; a `$HOME` path runs too (`guides/bare-host-hook-wiring.md`) | security-reviewer, pass 2 | Low | for-author | — | ✅ Fixed in d155b96d |
| C5 | The Gradle texts did not name the likeliest untried Host, another Gradle site (`devcontainer-config/egress/android.txt`, `guides/cc-isolated-usage.md`) | security-reviewer, pass 2 | Informational | for-author | — | ✅ Fixed in d155b96d |
| C6 | b025acdd's message cites a drift check with no output on record | Fact-check, pass 2 (r1, r2, r3) | Unverifiable | for-author | — | ✅ Fixed: recorded below |

Drift checks (`lite-review.py --mode fix-drift`), all "unverified claim", Low, each checked against its source and correct. Over 4f3af792..a720d781: decision-log row 76 and the Q-393 entry read as the research doc says; the 2.1.354 `install`/`ln -sf` statement matches the hook header; both probe commands request `/` only. Over b025acdd..d155b96d: the hook's `cd` clause does name `cd -` (`lit_word == "-"`).
