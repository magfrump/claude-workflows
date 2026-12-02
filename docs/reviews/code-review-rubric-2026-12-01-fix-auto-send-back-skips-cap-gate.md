Commit: 91cea010
Fact-check runs: 1
# Code Review Rubric

**Scope:** `fix/auto-send-back-skips-cap-gate`; pass 1 full branch `main...91cea010` (`--loop-pass`, fact-check k=1; no earlier rubric for this branch slug); delivery mode inline (shared block read from a scratch file) | **Reviewed:** 2026-12-01 | **Status: ✅ PASSES REVIEW** — single-sample review; absence of findings is not an attestation (pass 1's 5 amber rows fixed; awaiting pass 2)

Pass 1: fact-check k=1 (`docs/reviews/code-fact-check-report.md`), security (`docs/reviews/security-review-2026-12-01-auto-send-back.md`), performance (`docs/reviews/performance-review-2026-12-01-auto-send-back.md`), api-consistency (`docs/reviews/api-consistency-review-2026-12-01-auto-send-back.md`). No contextual critic matched (tests changed with the doc; no module structure).

---

## 🔴 Must Fix

No red findings.

---

## 🟡 Must Address

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | The exemption cannot fire for a conflict send-back: merge-tree of `REVIEWED` with main hits the same conflict and exits 128 however the loop resolves it, docs-only conflicts in files `REVIEWED` changed included; the research doc's "Both remedies change no reviewed code" is false for a conflict (`workflows/review-fix-loop.md`, § Hard cap, send-back paragraph; research doc, What I read) | Fact-check / API consistency | Incorrect (high), doc; Inconsistent; Low | fact-check claims 10a, 3a; api-consistency F1; performance 1 | for-author | — | Fixed in the iteration-1 fix commit (conflicted paths filter; code conflicts keep the cap decision) | — |
| A2 | A gap-fix pass that does not merge main exits 1 whenever main moved code, because the command merges `REVIEWED` with the current main, not with the base HEAD holds (same paragraph) | Fact-check | Mostly accurate | fact-check claim 3b, 10b | for-author | — | Fixed in the iteration-1 fix commit (merge base of HEAD and main) | — |
| A3 | `REVIEWED` is hand-transcribed and nothing re-checks it: using HEAD, or a post-fix sha, after an unreviewed code edit exits 0 and skips both the cap decision and any review (same paragraph) | Security | Medium | security 1 | for-author | — | Fixed in the iteration-1 fix commit (read from the rubric, ancestor check; a wrong rubric line predates this change) | — |
| A4 | A non-counted pass leaves no header and no greppable record, while the counter is reconciled from artifacts (same paragraph against § Per-iteration header) | API consistency | Inconsistent | api-consistency F4 | for-author | — | Fixed in the iteration-1 fix commit (`Cap-exempt:` line) | — |
| A5 | "the gate" in "a failure-pattern gap the gate named" means the merge gate; elsewhere in the file "the gate" is the cap decision gate (same paragraph) | API consistency | Inconsistent | api-consistency F2 | for-author | — | Fixed in the iteration-1 fix commit | — |

---

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | "send-back" is a dev-cycle term used unlinked in the workflow | api-consistency F3 | Minor | for-author | — | Fixed in the iteration-1 fix commit (linked) |
| C2 | `REVIEWED` is a bare word inside a runnable command; pasted as written it exits 128 | api-consistency F5 | Minor | for-author | — | Fixed in the iteration-1 fix commit (`"$REVIEWED"`, set by the block) |
| C3 | "finishes" is not one of the file's exit terms (exit conditions say "Proceed to Phase 2 of pr-prep") | api-consistency F7 | Minor | for-author | — | Fixed in the iteration-1 fix commit ("proceeds to Phase 2 of pr-prep") |
| C4 | `refs/heads/main` is hardcoded in a rule worded for "the default branch" (matches § Size re-check's literal `main`) | api-consistency F6 | Informational | for-author | — | 🟢 Open |
| C5 | "the newest rubric" is looser than code-review Step 1's definition of the loop's rubric | api-consistency F8 | Informational | for-author | — | Fixed in the iteration-1 fix commit ("the loop's rubric", linked to Step 1) |
| C6 | Post-cap `docs/` content (docs-side resolutions, new files) lands with no critic read, bounded by the merge gate's self-merge path floor | security 2 | Informational | for-orchestrator-synthesis | — | Fixed in the iteration-1 fix commit (named in the research doc's Residual risk) |
| C7 | The research doc glosses S4 as "mechanical steps as a command"; S4 says "in tested scripts" | fact-check claim 12 | Mostly accurate | for-author | — | Fixed in the iteration-1 fix commit |
| C8 | Commit 91cea010's body says the diff is "against the last reviewed tip"; it is against `REVIEWED` merged with main (a record finding about an unmerged commit message) | fact-check claim 19 | Mostly accurate | for-author | — | 🟢 Open |
| C9 | `git merge-tree --write-tree` leaves loose objects; negligible at once per send-back | performance 2 | Informational | for-orchestrator-synthesis | — | 🟢 Open |
| C10 | The check runs plain `git merge-tree` under the checkout's own config and attributes (needs a hostile author; out of scope under constraint S1) | security 3 | Informational | for-orchestrator-synthesis | — | Out of scope (S1) |

---

## Considered overrides

No prior overrides matched this diff.

---

## ✅ Confirmed Good

| Item | Verdict | Evidence | Source | Legibility-target |
|---|---|---|---|---|
| The command fails closed on a conflict, a bad or empty sha, and a code edit | ✅ Confirmed | executed probes: conflict 128, bad sha 128, code edit 1 (`docs/reviews/code-fact-check-report.md`, claims 1, 2, 13, 14) | fact-check (executed) | for-orchestrator-synthesis |
| The bats case fails if the sentence, the command or the closing clause is removed | ✅ Confirmed | mutation runs on temp copies (fact-check claim 5) | fact-check (executed) | for-orchestrator-synthesis |

---

## ⚠️ Unverified Findings

All findings' evidence resolved.

---

## ⏭️ Skipped Core Critics

None skipped.

---

## 🧩 Composition check

| Cluster | Span | Fragments | Disposition |
|---|---|---|---|
| `workflows/review-fix-loop.md` send-back paragraph | :32 | A1, A2, A3, A4, A5, C2, C5 | distinct defects: each fragment states its own mechanism and fix |
