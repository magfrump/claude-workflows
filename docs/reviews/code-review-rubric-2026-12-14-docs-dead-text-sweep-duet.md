Commit: 454652d6
Fact-check runs: 1, 3
# Code Review Rubric

**Scope:** docs/dead-text-sweep-duet, full branch (pass 1 at a905603c, loop pass; pass 2 at 454652d6, k=3 fact-check, critics not rerun because its one amber changed the surface) | **Reviewed:** 2026-12-14 | **Status: 🟡 PASSES WITH CONDITIONS** — 0 red, 4 amber (all fixed: A1-A3 in 6a0c389b, A4 in fc28d1bf)

---

## 🔴 Must Fix

None.

---

## 🟡 Must Address

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | Retired-loop residue left in pr-prep step 6b ("This re-attempts a Round 1 rejection (commit `3dbcd78`)", `workflows/pr-prep.md:376`), making the research doc's "Nothing else in pr-prep pointed at the loop" untrue | Docs accuracy | Incorrect (medium, doc-only, tier T) | Fact-check claim 2; api-consistency #2 | for-author | — | ✅ Fixed | Round and commit pointer removed, rationale kept; research doc item 1 corrected |
| A2 | Decision 012's Q-038 note (`docs/decisions/012-hypothesis-grammar-for-user-surfaced-evaluation.md:108`) still says DD Path C "keeps the round claim as the machine copy", which the branch removed | API consistency | Inconsistent | api-consistency #1 | for-author | — | ✅ Fixed | Dated 2026-12-14 note appended after it; old note left unedited, as 012 was amended before |
| A4 | SSH note's new risk sentence said re-allowing `~/.ssh` would "undo the credential `denyRead` above"; that deny list (`hooks/wiring.json`) has no `~/.ssh` entry (`guides/bare-host-hook-wiring.md:131-133`) | Docs accuracy (security guidance) | Incorrect (doc-only, 3/3 replicates) | Fact-check pass 2 r1+r2+r3 | for-author | — | ✅ Fixed | Now says the denyRead does not list `~/.ssh`, so nothing else would keep the keys out |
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
| C7 | Step 6b's "An earlier version tried to auto-detect" overstated: it was a rejected attempt, never shipped | Fact-check pass 2 r1+r3 (Mostly accurate) | Minor | for-author | — | ✅ Fixed |
| C8 | Research doc details: Path C clause was line 419 not 418; S1 "asks" overstated; rg hit list incomplete; "until allowed" summary stale; FP skip reasoning | Fact-check pass 2 (Mostly accurate) | Minor | for-author | — | ✅ Fixed |
| C9 | `docs/roadmap.md:528` still lists the DD round-claim section as an open choice; pr-prep 6a filters `r<N>` branch tokens (loop naming leftover) | Fact-check pass 2 r1, r2 | Info | for-author | — | Deferred: research doc "For the dev cycle" (roadmap is the cycle's) |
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
