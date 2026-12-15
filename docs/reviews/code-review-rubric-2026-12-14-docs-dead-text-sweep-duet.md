Commit: a905603c
Fact-check runs: 1
# Code Review Rubric

**Scope:** docs/dead-text-sweep-duet, ec055635...a905603c (full branch, first loop pass) | **Reviewed:** 2026-12-14 | **Status: 🟡 PASSES WITH CONDITIONS** — 0 red, 3 amber (all fixed in the commit after a905603c)

---

## 🔴 Must Fix

None.

---

## 🟡 Must Address

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | Retired-loop residue left in pr-prep step 6b ("This re-attempts a Round 1 rejection (commit `3dbcd78`)", `workflows/pr-prep.md:376`), making the research doc's "Nothing else in pr-prep pointed at the loop" untrue | Docs accuracy | Incorrect (medium, doc-only, tier T) | Fact-check claim 2; api-consistency #2 | for-author | — | ✅ Fixed | Round and commit pointer removed, rationale kept; research doc item 1 corrected |
| A2 | Decision 012's Q-038 note (`docs/decisions/012-hypothesis-grammar-for-user-surfaced-evaluation.md:108`) still says DD Path C "keeps the round claim as the machine copy", which the branch removed | API consistency | Inconsistent | api-consistency #1 | for-author | — | ✅ Fixed | Dated 2026-12-14 note appended after it; old note left unedited, as 012 was amended before |
| A3 | New SSH sandbox note says "until you allow it" without the residual risk (keys readable to every sandboxed command, undoing the credential `denyRead`) that S1 asks a relaxation to state (`guides/bare-host-hook-wiring.md:127-131`) | Security | Low | security-reviewer #1 | for-author | — | ✅ Fixed | Note now prefers running that `git` outside the sandbox and states the risk |

---

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | FP-029 gloss says "file or anchor"; the entry is file-only (`docs/working/research-2026-12-14-dead-text-sweep.md`) | Fact-check claim 10 (Mostly accurate) | Minor | for-author | — | ✅ Fixed |
| C2 | Removing DD's last Done-when item dropped the blank line before `## Variant: Epistemic Reasoning` | Fact-check / api-consistency | Cosmetic | for-author | — | ✅ Fixed |
| C3 | pr-prep 1c's pre-mortem fallback skip glob matches any `docs/working/pre-mortem-*.md`, and a tracked one always exists, so the fallback never fires (on main before this branch) | security-reviewer #2 (Informational) | Info | for-author | — | Deferred: recorded in the research doc's "For the dev cycle" |
| C4 | Step 1.1 uses `rg` on `docs/decisions/` while step 1.0 uses `grep` on `docs/decisions/*.md`; same files since the directory is flat | api-consistency #3 | Info | for-orchestrator-synthesis | — | No action |
| C5 | Saved eval transcripts and `runs/dd-cross-model-2026-07-30/prompt.md` still hold the old DD text; they are records of past runs | api-consistency #4 | Info | for-orchestrator-synthesis | — | No action |
| C6 | A targeted `rg` on `log.md` still returns tens of KB for common keywords, since each row is one long line | Fact-check side note | Info | for-orchestrator-synthesis | — | No action (still far below the 157 KB full read) |

## ↩️ Considered Overrides

No prior overrides matched this diff.

## ✅ Confirmed Good

None asserted on this loop pass (Stage 2.5 skipped on `--loop-pass`; routed endorsements pending execution verification).

## ⏭️ Skipped Core Critics

| Critic | Reason | Signal |
|---|---|---|
| performance-reviewer | Copy-only diff, no domain evidence | Diff touches only markdown in `workflows/`, `guides/`, `docs/working/`; no fact-check claim in the performance domain |

## 🧩 Composition check

- `workflows/pr-prep.md:376` / research doc line 20: fact-check claim 2 and api-consistency #2 — distinct sources, same defect each states fully: `distinct defects` (one finding, listed once as A1).
