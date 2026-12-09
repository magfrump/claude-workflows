Commit: 9e99c6db
Fact-check runs: 1, 1

# Code Review Rubric

**Scope:** fix/counts-bats-sc2154, `59b67711..HEAD` (pass 2, `--loop-pass`; pass 1 was the full branch `main...HEAD` at 59b67711) | **Reviewed:** 2026-12-09 | **Status: 🟡 PASSES WITH CONDITIONS** — 0 amber item(s) open, 1 accepted-immutable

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

---

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | Research doc line 40 holds `HEALTH_PLACEHOLDER`; fill with the real health-check result | Fact-check (non-claim observation, Escalate) | Low | for-author | — | 🟢 Open |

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

## 🧩 Composition check

No multi-source co-located clusters qualified.
