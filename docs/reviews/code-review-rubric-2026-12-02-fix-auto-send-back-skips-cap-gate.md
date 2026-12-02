Commit: 81056794
Fact-check runs: 1, 1, 3, 3
# Code Review Rubric

**Scope:** `fix/auto-send-back-skips-cap-gate`, pass 4 (iteration 4 of 4, the owner-granted round: Q-400 [3]), the final confirming pass, full branch `main...81056794` (main 747d6ddb), review records under `docs/reviews/` left out; no `--loop-pass`, fact-check k=3; delivery mode inline (shared block read from a scratch file, ~16k tokens). Passes 1 to 3 are in `docs/reviews/code-review-rubric-2026-12-01-fix-auto-send-back-skips-cap-gate.md`. | **Reviewed:** 2026-12-02 | **Status: 🟡 CONDITIONAL PASS** — 1 amber item open with an author note (A1, the owner's open question carried from A11); A2 to A5 were fixed after this pass, and no review pass read those fixes (the granted bound is spent)

Pass 4: fact-check k=3 (merged `docs/reviews/code-fact-check-report.md`; replicates `docs/reviews/code-fact-check-report-auto-send-back-iter4-r1.md` to `-r3.md`; submitted claims `docs/reviews/code-fact-check-submitted-claims.md`), security (`docs/reviews/security-review-2026-12-02-auto-send-back-iter4.md`), performance (`docs/reviews/performance-review-2026-12-02-auto-send-back-iter4.md`), api-consistency (`docs/reviews/api-consistency-review-2026-12-02-auto-send-back-iter4.md`). No contextual critic matched.

## ⤴️ Carried forward

From `docs/reviews/code-review-rubric-2026-12-01-fix-auto-send-back-skips-cap-gate.md`:

| Prior ID | Tier | Now | Reason |
|---|---|---|---|
| A10 | 🟡 | Fixed | 75662ca2 (block after the tests, record on an empty commit); its remainder is A5 here |
| A11 | 🟡 | A1 | still open: the owner's answer (Q-400 [3]) did not pick between [1] and [4] |
| A13 | 🟡 | Fixed | 75662ca2 (a refused send-back's commit stays) |

---

## 🔴 Must Fix

No red findings.

---

## 🟡 Must Address

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | The block needs a `Loop closed at` line, which only a clean final pass writes, so a loop that shipped with open 🟡 rows (Q-394's, and this one) never qualifies (`workflows/review-fix-loop.md`, the send-back block's fourth line) | API consistency | Inconsistent | carried from A11 (api-consistency 2026-12-01 final F1) | for-author | — | 🟡 Open | Ships open: it fails closed (the cap decision, today's behaviour). Whether the rubric's `Commit:` stamp may stand in is the owner's choice between the merge entry's [1] and [4], which the owner's answer left open; the loop's pick stays [1]. |
| A2 | The exempt path no longer says the tests must pass: the block reads only git state, so a pass whose tests fail exits 0, records `Cap-exempt:`, and pr-prep Phase 2 then fixes the failure as unreviewed code (`workflows/review-fix-loop.md`, the paragraph after the block) | Security / API consistency / Fact-check | Medium; Inconsistent; Mostly accurate | security iter4 #1; api-consistency iter4 F3; fact-check claim 2 | for-author | — | Fixed after the final pass ("once they pass, it runs the block") | — |
| A3 | A refused send-back has already merged and run tests before any cap decision, which the cap gate's "No further fix work, re-review, or test run" does not allow, and the text does not say whether that pass counts (same paragraph; § Iteration 4) | API consistency / Fact-check | Inconsistent; Mostly accurate | api-consistency iter4 F2; fact-check claim 3 | for-author | — | Fixed after the final pass (the commit and its test run stand as an uncounted pass; the cap decision comes before any further fix, review or test run) | — |
| A4 | The rule names only `scripts/build-loop.sh --check`, but `--merge` prints the same failure-pattern refusal and is the path self-merge send-backs take (same paragraph, first sentence) | API consistency / Fact-check | Inconsistent; Mostly accurate | api-consistency iter4 F1; fact-check claim 4 | for-author | — | Fixed after the final pass (`--check` or `--merge`) | — |
| A5 | `git commit --allow-empty` commits whatever is staged, and "nothing staged" was unchecked, so a change staged after the block's exit 0 rode into the `Cap-exempt:` commit (A10's remainder; same paragraph) | Fact-check | Mostly accurate | fact-check claim 1 (r1, r2, r3 executed) | for-author | — | Fixed after the final pass (`git commit --allow-empty --only`, which commits HEAD's tree and leaves the index out; probed) | — |

---

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | "at its cap" links to dev-cycle step 7, where "the cap" counts dispatches | api-consistency iter4 F4 | Minor | for-author | — | Fixed after the final pass ("at its review cap") |
| C2 | The send-back paragraph sets its own step order, which the file's header gives to pr-prep Step 3 (the pass is uncounted, so not its letter) | api-consistency iter4 F5 | Informational | for-orchestrator-synthesis | — | 🟢 Open |
| C3 | A refused send-back now pays one full test run before its cap decision (the cost of A10's fix) | performance iter4 | Informational | for-orchestrator-synthesis | — | 🟢 Open |
| C4 | Two slips together (another merged branch's rubric, run from a checkout on `main`) pass the block; either alone fails | security iter4 #2 | Informational | for-orchestrator-synthesis | — | 🟢 Open |
| C5 | A branch with only `docs/` changes, given another branch's rubric, passes the block (no code to review, so nothing unreviewed is exempted) | submitted claim 11 | Informational | for-orchestrator-synthesis | — | 🟢 Open |
| C6 | 81056794 dropped the research doc's `## Tests` heading; its lines sat under "Review iteration 4" | fact-check claim 5 | Mostly accurate | for-author | — | Fixed after the final pass |
| C7 | The research doc's iteration-3 paragraph said A10 and A13 were in Residual risk and For the dev cycle after 81056794 removed them | fact-check claim 6 | Stale | for-author | — | Fixed after the final pass |
| C8 | The prior rubric's Confirmed Good row said the run case covers "an empty or unset `RUBRIC`"; it tests only unset | fact-check claim 7 | Mostly accurate | for-author | — | Fixed (this file's row says unset) |
| C9 | 75662ca2's message says the empty commit "carries no code the block did not see"; that held only with nothing staged (a record finding about an unmerged commit message) | fact-check claim 1 | Mostly accurate | for-author | — | 🟢 Open |
| C10 | Fix-drift check over 894a0cab: "once they pass, it runs the block" claims a test check the block does not make | lite-review fix-drift | Medium (lite) | for-author | — | Dismissed: the sentence orders the loop's steps (tests, then the block), and makes no claim about the block's own checks |

---

## Considered overrides

No prior overrides matched this diff.

---

## ✅ Confirmed Good

| Item | Verdict | Evidence | Source | Legibility-target |
|---|---|---|---|---|
| The block, as the run case extracts it, exits non-zero on its ten refusal fixtures (a RUBRIC left unset among them) and 0 on its two exempt fixtures; removing any guard line, or using `refs/heads/main` for the merge base, fails the run case | ✅ Confirmed | `test/skills/review-fix-discipline.bats`, "the send-back block exits 0 only for an unchanged code diff" | submitted claim 10 (executed); fact-check claim 9 (mutants executed by r1, r2, r3) | for-orchestrator-synthesis |
| On this branch, another merged branch's rubric fails the block | ✅ Confirmed (scope: a branch with code outside `docs/`; see C5) | the block's last line, `git diff --quiet ... ':(top,exclude)docs/'` | submitted claim 11 (executed) | for-orchestrator-synthesis |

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
| `workflows/review-fix-loop.md` send-back paragraph, first sentence | :32 | A4, C1 | distinct defects: a missing refusal path and an ambiguous word |
| `workflows/review-fix-loop.md` paragraph after the block | :47 | A2, A3, A5, C3, C9 | distinct defects: each states its own mechanism (test result unread, pre-decision pass unstated, staged content committed) and fix |
