Commit: bfc4deeb
Fact-check runs: 1, 1, 3

# Code Review Rubric

**Scope:** fix/counts-bats-sc2154, `main...HEAD` at bfc4deeb (pass 3, final confirming pass, k=3; pass 1 full branch at 59b67711, pass 2 `59b67711..9e99c6db`) | **Reviewed:** 2026-12-09 | **Status: 🟡 CONDITIONAL PASS** — 0 red; 2 amber open with author notes (A4, A5), 1 accepted-immutable (A3); single-sample review; absence of findings is not an attestation

Name note: this file uses the brief's stem (`2026-12-09-counts-bats-sc2154`) instead of the branch slug `fix-counts-bats-sc2154`, because the build loop's own-file rule admits only an added `docs/reviews/NAME-STEM.md` on this self-merge brief.

---

## 🔴 Must Fix

None.

---

## 🟡 Must Address

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | Research doc says gate 6 lints "every .bats file"; discovery prunes .git/, .claude/, .worktrees/, external/, archive/ (`scripts/health-check.sh:511-513`) | Docs | Mostly Accurate | Fact-check (Claim 5) | for-author | — | Fixed (9e99c6db) | — |
| A2 | Research doc glosses S3 as "one source of truth per pattern"; S3 says "Reuse the existing reviewed mechanism ... one source of truth per rule or grammar" (`docs/constraints.md:17`) | Docs | Mostly Accurate | Fact-check (Claim 8) | for-author | — | Fixed (9e99c6db) | — |
| A3 | Commit 9e99c6db message says "quote S3 by its own wording"; the doc abridges S3 unquoted and the parenthetical drops "existing" | Docs | Mostly Accurate | Fact-check pass 2 (Claim 5) | for-author | — | Accepted-immutable | Commit message on a branch that may only gain commits (no rebase); the research doc itself is accurate (pass 2 Claim 3). This row is the record, as the override log is off this self-merge brief's paths. |
| A4 | Research doc (`:12`, `:38`) presents `test/scripts/dev-cycle.bats` as placing the SC2154 directive on the first `$stderr` read and as suppressing the warning; its five directives are not on first reads (`:152` has none; `:513` precedes `:519`) and are redundant there (all five stripped, gate 6 still exits 0). The fix itself is unaffected: in questions-counts.bats the directive sits on the first read and is load-bearing | Docs | Incorrect (high), doc-only | Fact-check final pass (Claim 7; r2 Incorrect, r1/r3 Mostly accurate) | for-author | — | 🟡 Open | Ships open: found on iteration 3 of 3 (the review-fix loop's cap), where a fix would need a fourth pass. Correct reading, for anyone using the doc's pattern line: put the directive on the first `$stderr` reference in the file, as shellcheck reports SC2154 there (final report Claim 5); dev-cycle.bats only shares the directive text. Revisit trigger: the next edit to this research doc or the next bats file that copies the pattern. |
| A5 | Research doc `:32` quotes `not ok 1 ... line 122` for the pre-f32e3bff run; that number is from a `bats -f` filtered run (in a full run the test is `not ok 6`) | Docs | Mostly Accurate | Fact-check final pass (Claim 12; r2) | for-author | — | 🟡 Open | Ships open (iteration cap, as A4); the doc names the filtered command's result only in passing, and the fail/pass conclusion reproduces in all three replicates. Revisit trigger: as A4. |

---

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | Research doc line 40 holds `HEALTH_PLACEHOLDER`; fill with the real health-check result | Fact-check (non-claim observation, Escalate) | Low | for-author | — | Fixed (bfc4deeb) |
| C2 | Health-check exit 0 at 0a068d93 is Unverifiable to the replicates (told not to start a 15+ minute run); the orchestrator's run log (exit 0, `All checks passed.`) is in the session scratchpad, not the repo | Fact-check final pass (Claim 15) | Low | for-orchestrator-synthesis | — | 🟢 Open |

---

## ↩️ Considered Overrides

No prior overrides matched this diff.

---

## ⏭️ Skipped Core Critics

| Critic | Reason | Signal |
|---|---|---|
| security-reviewer | Diff is copy-only: a shell comment (shellcheck directive) and a markdown doc; no string literal in a shell/HTML/SQL/regex/path context; no fact-check claim in the domain | `git diff --stat`: research doc +38, `test/scripts/questions-counts.bats` +1 (comment line) |
| performance-reviewer | Diff is copy-only, no logic, loop, query or dependency change; no fact-check claim in the domain | same |
| api-consistency-reviewer | No public surface touched (no exported function, flag, schema or config key) | same |

Passes 2 and 3 applied the same gate with the same result: every later change is to the research doc, the brief's Status line or review records (copy-only), and no fact-check claim fell in a security, performance or API domain.

## 🧩 Composition check

No multi-source co-located clusters qualified.
