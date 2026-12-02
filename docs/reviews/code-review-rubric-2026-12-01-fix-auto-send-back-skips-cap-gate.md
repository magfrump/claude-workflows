Commit: 20624360
Fact-check runs: 1, 1, 3
# Code Review Rubric

**Scope:** `fix/auto-send-back-skips-cap-gate`; pass 1 full branch `main...91cea010` (`--loop-pass`, fact-check k=1; no earlier rubric for this branch slug); pass 2 `91cea010..2e41610f` (`--loop-pass`, k=1); pass 3, the final confirming pass, full branch `main...20624360` (no `--loop-pass`, fact-check k=3); delivery mode inline (shared block read from a scratch file) | **Reviewed:** 2026-12-01 | **Status: 🟡 CONDITIONAL PASS** — 3 amber item(s) awaiting resolution or justification (A10, A11, A13; each carries an author note; the loop is at its cap, so they ship as known issues under exit condition 2)

Pass 1: fact-check k=1 (`docs/reviews/code-fact-check-report.md`), security (`docs/reviews/security-review-2026-12-01-auto-send-back.md`), performance (`docs/reviews/performance-review-2026-12-01-auto-send-back.md`), api-consistency (`docs/reviews/api-consistency-review-2026-12-01-auto-send-back.md`). No contextual critic matched (tests changed with the doc; no module structure). Pass 2: fact-check k=1 (`docs/reviews/code-fact-check-report.md`, now at 2e41610f), security (`docs/reviews/security-review-2026-12-01-auto-send-back-pass2.md`), performance (`docs/reviews/performance-review-2026-12-01-auto-send-back-pass2.md`, no findings), api-consistency (`docs/reviews/api-consistency-review-2026-12-01-auto-send-back-pass2.md`). Pass 3: fact-check k=3 (merged `docs/reviews/code-fact-check-report.md`; replicates `docs/reviews/code-fact-check-report-auto-send-back-final-r1.md` to `-r3.md`), security (`docs/reviews/security-review-2026-12-01-auto-send-back-final.md`), performance (`docs/reviews/performance-review-2026-12-01-auto-send-back-final.md`, no findings), api-consistency (`docs/reviews/api-consistency-review-2026-12-01-auto-send-back-final.md`).

---

## 🔴 Must Fix

No red findings.

---

## 🟡 Must Address

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | The exemption cannot fire for a conflict send-back: merge-tree of `REVIEWED` with main hits the same conflict and exits 128 however the loop resolves it, docs-only conflicts in files `REVIEWED` changed included; the research doc's "Both remedies change no reviewed code" is false for a conflict (`workflows/review-fix-loop.md`, § Hard cap, send-back paragraph; research doc, What I read) | Fact-check / API consistency | Incorrect (high), doc; Inconsistent; Low | fact-check claims 10a, 3a; api-consistency F1; performance 1 | for-author | — | Fixed in the iteration-1 fix commit (conflicted paths filter; code conflicts keep the cap decision) | — |
| A2 | A gap-fix pass that does not merge main exits 1 whenever main moved code, because the command merges `REVIEWED` with the current main, not with the base HEAD holds (same paragraph) | Fact-check | Mostly accurate | fact-check claim 3b, 10b | for-author | — | Fixed in the iteration-1 fix commit (merge base of HEAD and main) | — |
| A3 | `REVIEWED` is hand-transcribed and nothing re-checks it: using HEAD, or a post-fix sha, after an unreviewed code edit exits 0 and skips both the cap decision and any review (same paragraph) | Security | Medium | security 1 | for-author | — | Fixed in the iteration-1 fix commit (read from the rubric, ancestor check); the rubric line's own slip is A7 | — |
| A4 | A non-counted pass leaves no header and no greppable record, while the counter is reconciled from artifacts (same paragraph against § Per-iteration header) | API consistency | Inconsistent | api-consistency F4 | for-author | — | Fixed in the iteration-1 fix commit (`Cap-exempt:` line) | — |
| A5 | "the gate" in "a failure-pattern gap the gate named" means the merge gate; elsewhere in the file "the gate" is the cap decision gate (same paragraph) | API consistency | Inconsistent | api-consistency F2 | for-author | — | Fixed in the iteration-1 fix commit | — |
| A6 | The block reads only HEAD, so run mid-merge or on an uncommitted code edit it exits 0 and the later commit carries an unreviewed resolution (`workflows/review-fix-loop.md`, send-back block) | Security | Medium | security pass 2 #1 | for-author | — | Fixed in the iteration-2 fix commit (a merge in progress or an uncommitted code change stops the block) | — |
| A7 | A `Loop closed at` line naming a ref (`HEAD`, `@`, a branch) or a later sha passes; the research doc and A3's note call this slip pre-existing ("narrows the next review's range"), but the line forces full-branch scope and nothing read its sha before (research doc, Review iteration 1; this rubric, A3) | Security / Fact-check | Medium; Incorrect | security pass 2 #2; fact-check pass 2 claims 2b, 8b | for-author | — | Fixed in the iteration-2 fix commit (hex sha matching the `Commit:` line; research doc corrected) | — |
| A8 | The bats run case has no git-environment guard: under an inherited `GIT_DIR` it commits to, re-branches and resets that repository and still passes (`test/skills/review-fix-discipline.bats`, the run case) | Security / API consistency | Medium; Inconsistent; Incorrect | security pass 2 #3; api-consistency pass 2 F1; fact-check pass 2 claim 26 | for-author | — | Fixed in the iteration-2 fix commit (`pin_hermetic_git`) | — |
| A9 | Both ✅ Confirmed Good rows describe 91cea010's one-line command and its string pin, which 2e41610f replaced (this rubric) | Fact-check | Stale | fact-check pass 2 claim 3 | for-author | — | Fixed in the iteration-2 fix commit | — |
| A10 | The `Cap-exempt:` commit comes after the check and nothing re-runs the block on it, so a code fix bundled into it (say after a failed test) skips the cap decision unless the loop follows the paragraph's parenthetical (`workflows/review-fix-loop.md`, the send-back paragraph's last sentences) | Security | Medium | security final #1 | for-author | — | 🟡 Open | Ships open: the paragraph already sends a code fix after a failed test to the cap decision; the remedy (re-run the block on the carrier commit) is one sentence but would start a fourth iteration past the cap. Routed in the marker body for the cycle to brief. |
| A11 | The block needs a `Loop closed at` line, which only a clean final pass writes, so a loop that shipped under exit condition 2 (open 🟡, like Q-394's and this one) never qualifies; the research doc and the proposed step-7 sentence did not say so (`workflows/review-fix-loop.md`, block line 4) | API consistency | Inconsistent | api-consistency final F1 | for-author | — | 🟡 Open | Ships open: it fails closed (cap decision, the status quo). Whether the rubric's `Commit:` stamp may stand in when the final pass was not clean is a design choice for the owner; filed as the marker's question. The research doc now names the gap. |
| A12 | A blank line split the 🟡 table, so the rubric parser saw A1–A5 only (this rubric) | Fact-check / API consistency | Incorrect; Minor | fact-check final claim 1; api-consistency final F2 | for-author | — | Fixed in the final record commit | — |
| A13 | The text does not say whether a send-back's merge or fix commit stands when the block then fails, or which commit carries `Cap-exempt:` (`workflows/review-fix-loop.md`, the counter-carry and send-back paragraphs) | Fact-check / API consistency | Mostly accurate; Minor | fact-check final claim 8; api-consistency final F3 | for-author | — | 🟡 Open | Ships open: the commit stands as ordinary branch history and the cap decision then governs the next pass, as for any branch at its cap; stating it is a one-clause follow-up routed with A10. |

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
| C11 | 2e41610f's `Size: 89 code lines against main`; step 1a's count was 81 (a record finding about an unmerged commit message) | fact-check pass 2 claim 24 | Incorrect | for-author | — | 🟢 Open |
| C12 | 2e41610f's message: "failed a gap fix that did not merge main" needs "once main moved code" | fact-check pass 2 claim 23 | Mostly accurate | for-author | — | 🟢 Open |
| C13 | "the merge gate" is not what dev-cycle step 7 or `scripts/build-loop.sh` call it | fact-check pass 2 claim 20 | Mostly accurate | for-author | — | Fixed in the iteration-2 fix commit (`scripts/build-loop.sh --check`) |
| C14 | The run case's comment calls the side commit "a docs-only commit on a side branch"; it is an empty unreferenced child of HEAD | fact-check pass 2 claim 17 | Mostly accurate | for-author | — | Fixed in the iteration-2 fix commit |
| C15 | The block reads `RUBRIC` but never checks it is set | api-consistency pass 2 F3 | Minor | for-author | — | Fixed in the iteration-2 fix commit (`${RUBRIC:?}`) |
| C16 | The counter-carry paragraph's "writes the cap decision before any further pass" does not point at the exemption | api-consistency pass 2 F4 | Minor | for-author | — | Fixed in the iteration-2 fix commit |
| C17 | The block's `sed -n` may be denied under the sandbox allowlist (`guides/sandbox-tool-map.md`) | api-consistency pass 2 F2 | Minor | for-author | — | Fixed in the iteration-2 fix commit (`grep` and `cut`) |
| C18 | `Cap-exempt: <REVIEWED sha>, exit 0` carries a fixed suffix; sibling lines carry a value only | api-consistency pass 2 F5 | Informational | for-author | — | Fixed in the iteration-2 fix commit |
| C19 | The run case exports over the suite's `RUBRIC` variable | api-consistency pass 2 F6 | Informational | for-author | — | Fixed in the iteration-2 fix commit (a local `rub`) |
| C20 | `sendback_block` does not stop at the end of its section | api-consistency pass 2 F7 | Informational | for-author | — | Fixed in the iteration-2 fix commit |
| C21 | The `Cap-exempt:` line is self-reported and nothing recomputes it (the brief declined the gate remedy) | security pass 2 #4 | Informational | for-orchestrator-synthesis | — | Fixed in the iteration-2 fix commit (named in the research doc's Residual risk) |
| C22 | The status line attributed A1–A5's fixes to the iteration-2 commit | fact-check final claim 6 | Mostly accurate | for-author | — | Fixed in the final record commit (status line rewritten) |
| C23 | Confirmed Good row 1 said each guard line's removal fails the run case; the `${RUBRIC:?}` line's does not | fact-check final claim 3 | Mostly accurate | for-author | — | Fixed in the final record commit (row narrowed) |
| C24 | The run case's last step empties `RUBRIC` (message says "unset") and cannot detect the `${RUBRIC:?}` guard's removal (`test/skills/review-fix-discipline.bats`, the run case) | fact-check final claim 4 | Mostly accurate | for-author | — | Fixed after the final pass, test only (the health check's shellcheck refused `RUBRIC= bash`): the step now runs with `RUBRIC` unset and checks the guard's message; the guard's mutant now fails it |
| C25 | The run case's comment says global config would "send the fixture's commits elsewhere"; it shapes them | fact-check final claim 7 | Mostly accurate | for-author | — | 🟢 Open |
| C26 | `hermetic-git` is loaded from `test/hooks/` and called inside the test, not `setup()`, against the helper's header | api-consistency final F4 | Minor | for-author | — | 🟢 Open |
| C27 | The unit is larger than the brief's "one or two sentences" and "a few lines outside tests" (a 10-line block); the growth came from A1–A7 | api-consistency final F5 | Informational | for-author | — | Fixed in the final record commit (stated in the research doc) |
| C28 | The block also refuses an untracked file outside `docs/`, a doubled `Loop closed at` line and mismatched stamps (4 of 53 closed rubrics have differing `Commit:` and `Loop closed at` shas) | fact-check final claim 5 | Mostly accurate | for-author | — | Fixed in the final record commit (named in the research doc's Residual risk) |
| C29 | pr-prep Phase 2 can rewrite history after the exemption (pre-existing) | security final #2 | Informational | for-orchestrator-synthesis | — | 🟢 Open |

---

## Considered overrides

No prior overrides matched this diff.

---

## ✅ Confirmed Good

| Item | Verdict | Evidence | Source | Legibility-target |
|---|---|---|---|---|
| The send-back block exits non-zero for a code edit, a code or modify/delete conflict, a pending merge or edit, a ref-named, mismatched, non-ancestor or missing `Loop closed at` sha, and an empty or unset `RUBRIC`, and exits 0 for the two exempt shapes | ✅ Confirmed | `test/skills/review-fix-discipline.bats`, the run case (twelve outcomes; removing any of the six guards or the merge base fails it) | fact-check final claim 10 (executed, k=3, 21 to 30 scenarios per replicate) | for-orchestrator-synthesis |
| The run case cannot reach an inherited `GIT_DIR` repository | ✅ Confirmed | `pin_hermetic_git` in the run case; a run with `GIT_DIR` at a scratch repo left it unchanged | fact-check final claim 13 (executed, k=3) | for-orchestrator-synthesis |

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
| `workflows/review-fix-loop.md` send-back paragraph, last sentences | :47 | A10, A13 | distinct defects: A10 is an unchecked carrier commit, A13 an unstated status of a failed send-back's commit; one follow-up sentence can address both |
