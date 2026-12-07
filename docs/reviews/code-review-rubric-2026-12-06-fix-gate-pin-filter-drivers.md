Commit: ce44ea99
Loop closed at ce44ea99
Fact-check runs: 1, 3, 3, 3
# Code Review Rubric: fix/gate-pin-filter-drivers, pass 4 (final confirming pass after merging main)

**Scope:** full branch, `git diff refs/heads/main...HEAD` at ce44ea99 (after merging main at 0853c71f; no code conflict, the five conflicted files were shared review reports, kept under suffixed names) | **Reviewed:** 2026-12-06 | **Status: ✅ PASSES REVIEW** — single-sample review; absence of findings is not an attestation. No red; ambers B1-B6 fixed in 5679d4a5 after this pass (unreviewed); A7, B7, B8 are commit bodies the branch cannot rewrite, Acknowledged with a revisit trigger.

## ⤴️ Carried forward

From `docs/reviews/code-review-rubric-2026-12-03-fix-gate-pin-filter-drivers.md`:

| Prior ID | Tier | Now | Reason |
|---|---|---|---|
| A7 | 🟡 | A7 | commit body still unrewritable; Acknowledged below |

Prior passes 1-3 and their rows (A1-A10, C1-C27) are in `docs/reviews/code-review-rubric-2026-12-03-fix-gate-pin-filter-drivers.md`. This pass reviewed pass 3's unreviewed fix commit dad5f52e and the main merge, and re-checked the whole branch at k=3.

Reports: `code-fact-check-report-2026-12-06-gate-pin-filter-final.md` (merged; replicates `-r1/-r2/-r3.md`), `code-fact-check-submitted-claims-2026-12-06-gate-pin-filter-final.md`, `security-review-2026-12-06-gate-pin-filter-final.md`, `performance-review-2026-12-06-gate-pin-filter-final.md`, `api-consistency-review-2026-12-06-gate-pin-filter-final.md`. Pass 3's fact-check reports moved to `code-fact-check-report-2026-12-03-gate-pin-filter-pass3*.md` in the merge.

---

## 🔴 Must Fix

No red findings this pass.

---

## 🟡 Must Address

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A7 | Commit 80cadb08's "(git-lfs) content their own git would" holds only for repository-local filter config | Docs | Incorrect (fact-check r2; r1, r3 Mostly accurate) | Fact-check claim 1 | for-author | — | Acknowledged | Carried from pass 2. The commit is unmerged, so not Accepted-immutable, but the dispatch forbids rewriting the branch; 270999db's body, the code comment and the research doc are scoped. Revisit trigger: if the branch is ever rebased or squashed before landing, rewrite 80cadb08's body then. |
| B1 | --merge usage hung the raw-read note on the questions.md clause, whose refusal never carries it (`scripts/build-loop.sh:611-617`, refusals `:2031-2033`) | Docs | Mostly accurate (k=3 unanimous); Minor (api-consistency F1) | Fact-check claim 2, api-consistency F1 | for-author | — | Fixed | 5679d4a5. The note now follows the tracked-edits clause "(WHY names each such PATH ...)". Unreviewed fix. |
| B2 | fgit header "returns 125 without running git" and free_one "ran no git": fgit has run its own config and ls-files reads (`:1052`, `:2343`) | Docs | Mostly accurate | Fact-check claim 3 | for-author | — | Fixed | 5679d4a5. "without running the call", "ran no remove". Unreviewed fix. |
| B3 | --worktree-base usage did not name fgit's read-failure refusal wt_base now prints (`:746`, `:2303`) | Docs / API | Mostly accurate; Minor (api-consistency F2) | Fact-check claim 4, api-consistency F2 | for-author | — | Fixed | 5679d4a5. The refusal list names the unreadable filter drivers or submodules. --start/--prompt point at that list. Unreviewed fix. |
| B4 | Research doc's racily-clean way forward: an owner status in the same second does not clear it (`research ...:54`) | Docs | Mostly accurate | Fact-check claim 5 | for-author | — | Fixed | 5679d4a5. Doc says "a second or more after the write". Unreviewed fix. |
| B5 | Bats case name "passes every gated mode" asserts only --state and --check (`test/scripts/build-loop-check.bats:988`) | Tests | Mostly accurate | Fact-check claim 6 | for-author | — | Fixed | 5679d4a5. Renamed "passes --state and --check". |
| B6 | Research doc cost "about 0.03 s per 100k entries" measured 0.047-0.052 s here (`research ...:49`) | Docs | Mostly accurate | Fact-check claim 7 | for-author | — | Fixed | 5679d4a5. "about 0.02 to 0.05 s ..., by host". |
| B7 | bb7bf9da's body "--merge ... did not refuse it" too broad | Docs | Mostly accurate | Fact-check claim 8 | for-author | — | Acknowledged | Unmerged but the branch may only grow; dad5f52e's body already corrects it (C22). Revisit trigger: as A7, rewrite on any rebase or squash. |
| B8 | dad5f52e's body says the note hangs on the tracked-edits refusal; the usage text did not (B1) | Docs | Mostly accurate | Fact-check claim 9 | for-author | — | Acknowledged | Unmerged but the branch may only grow; B1's fix (5679d4a5) makes the usage text match the body. Revisit trigger: as A7. |

---

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C28 | wt_base appended the raw-read note to a "not ignored" refusal caused only by untracked entries, in any repository with a filter key (`:2305`) | api-consistency F3 | Minor | for-author | — | Fixed (5679d4a5): the note follows only when status lists a tracked (non-`??`) entry; new assertions in the dispatch bats case (the untracked one fails at ce44ea99) |
| C29 | --start's stray-variable refusal ends "; give --dir" where siblings say to unset the variable (`:2260`) | api-consistency F4 | Informational | for-author | — | Won't-Fix: --dir is the existing suffix for every wt_base refusal there, and the variable's name leads the line |
| C30 | `out="$(cat ...)"` forks cat, about +1 ms per dispatch (`:2301`) | performance F1 | Informational | for-author | — | Fixed (5679d4a5, `$(<file)`) |
| C31 | wt_base whole-index scan and processes per submodule (C3, C4) | performance F2, F3 | Informational | for-orchestrator-synthesis | — | Deferred, as C3/C4 |
| C32 | dad5f52e's "(280 ok)" names no suite | Fact-check claim 10 | Unverifiable | for-orchestrator-synthesis | — | Won't-Fix (uneditable body); this pass ran the seven build-loop suites in full |
| C33 | If reading `$GATE_TMP/wb` fails after fgit succeeds, `out` is empty and the check passes on check-ignore alone | security (residual note) | Informational | for-orchestrator-synthesis | — | Deferred: GATE_TMP is the gate's own fresh temp dir; a failed read of a file just written there is not an honest-slip case (S1) |

---

## ↩️ Considered Overrides

No prior overrides matched this diff beyond the two inherited in the 2026-12-03 rubric (free_one's trust of assume-unchanged bits; the orchestrator's own plain git calls), both unchanged by this pass.

---

## ✅ Confirmed Good

| Item | Verdict | Evidence | Source | Legibility-target |
|---|---|---|---|---|
| A failed fgit filter-name read reaches the --worktree-base refusal line | ✅ Confirmed | `scripts/build-loop.sh:2300-2306`; git shim exiting 3 printed `refuse worktree-base: the filter drivers configured in <repo> could not be read (git config exit 3)`, rc 2; dad5f52e^ printed the generic line | Submitted claim 13 (security endorsement, executed) | for-orchestrator-synthesis |
| --worktree-base runs no clean filter on a stale tracked file where the owner's status does | ✅ Confirmed | `scripts/build-loop.sh:2300`; marker absent at ce44ea99, present under main's script and the owner's `git status` | Submitted claim 14 (security endorsement, executed) | for-orchestrator-synthesis |
| Only the three write calls can run a filter | ✅ Confirmed (k=3 unanimous) | every git call enumerated; checkout-index `:2140`, merge --ff-only `:2150`, worktree add `:2264` | Fact-check claim 11 (executed) | for-orchestrator-synthesis |

## Pass 4 notes

Pass 4 (k=3, verdict agreement 7/12 clusters; Stage 2.5 on 2 routed security endorsements, both Verified): no red; security found nothing at any severity and confirmed the merge left build-loop.sh and git_harden byte-identical; performance 3 Informational; api-consistency 3 Minor, 1 Informational. The 10 filter cases pass at ce44ea99 and 9 of 10 fail at main. Fixes B1-B6, C28 and C30 landed after this pass and are unreviewed; the full build-loop suites ran after them.

## ⏭️ Skipped Core Critics

None skipped. Contextual critics not selected: architecture (fgit is a helper inside build-loop.sh, no module or public-API change), test-strategy (tests changed with the source), tech-debt-triage (code diff 5 files, about 235 lines; the other files are review artifacts).

## 🧩 Composition check

| Cluster | Span | Fragments | Disposition |
|---|---|---|---|
| `scripts/build-loop.sh` 611-617 / 2031-2033 | --merge usage | fact-check claim 2, api-consistency F1, fact-check claim 9 | distinct defects: one misplaced phrase; each fragment states it and its fix |
| `scripts/build-loop.sh` 2296-2306 | wt_base | api-consistency F2, F3, performance F1, security residual, submitted claims 13-14 | distinct defects: usage text, note condition, a fork and a read-failure edge are separate mechanisms |
