Commit: c8e396a6
Fact-check runs: 1, 3, 3

# Code Review Rubric

**Scope:** fix/review-loop-exit-texts, main...HEAD | **Reviewed:** 2026-12-23 | **Status: ✅ PASSES REVIEW** — single-sample review; absence of findings is not an attestation

- **Pass 1** (iteration 1 of 3, `--loop-pass`, full branch at bab4242c): one fact-check run, then security and API consistency in parallel, self-read delivery from one shared block. No red. Rows A1 to A3 and C1 to C6.
- **Pass 2** (iteration 2 of 3, confirming, full branch at 64a7c304): three fact-check runs (24 of 26 claims agreed), then security (no findings) and API consistency (one Informational) in parallel, self-read delivery from one shared block. No red. New rows A4, C7 and C8. The fixes to A2, A3, C1, C2, C3, C5 and C6 were read; A3's left the wrong count that is now A4.
- **Pass 3** (iteration 3 of 3, confirming and last, full branch at c8e396a6): three fact-check runs (19 of 21 claims agreed), then security and API consistency in parallel, neither with a finding. No red. New row A5. The fixes to A4 and C8 were read and hold.
- **Loop outcome:** ended on exit 3, the last pass's findings fixed. No pass read the fixes to 0 Must Fix, 1 Must Address (A5) and 0 Consider findings; the fix is one sentence of the research doc. A1 ships as a documented known issue. There is no `Loop closed at` line, because the confirming pass was not clean (research doc, "For the dev cycle" item 2).

---

## 🔴 Must Fix

None.

---

## 🟡 Must Address

"Research doc" is `docs/working/research-2026-12-23-review-loop-exit-texts.md`. "Pass 1's fix commit" is 64a7c304, the one that added this file; "pass 2's fix commit" is c920ba33; "pass 3's fix commit" is the one that adds row A5.

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | `scripts/build-loop.sh`, `loop_prompt`: the ready line names the exit conditions but not the cap gate's written decision, which pr-prep's checklist also accepts | API consistency | Inconsistent | api-consistency 1, security 1, fact-check claim 11 | for-author | — | Acknowledged | The brief's criterion 2 asks for the exit conditions only. A `Split` or owner-waived row is closed, so exit 2 then normally holds, and a stricter reading ends in a blocked marker, never in less review. Tracked in the research doc, "For the dev cycle" item 3, with wording. Revisit trigger: a loop ends blocked after a cap split for this reason |
| A2 | Research doc: the named tests are said to cover the ladder's rules; they hold rules 4, 5 and 1's skip-note case | Docs | Mostly accurate | fact-check claim 2 | for-author | — | Fixed in pass 1's fix commit | — |
| A3 | Research doc: "its rubric gets no such line" is firmer than the skill, which leaves "clean" undefined; one older rubric has the line on a conditional pass | Docs | Mostly accurate | fact-check claim 9a | for-author | — | Fixed in pass 1's fix commit | — |
| A4 | Research doc, "For the dev cycle" item 2: "One rubric" has `Loop closed at` on a conditional pass; at least six do. A wrong count that the next brief's author would act on, so it keeps its mapped tier | Docs | Mostly accurate | fact-check claim 14b (all three runs) | for-author | — | Fixed in pass 2's fix commit | — |
| A5 | Research doc, "Tests and checks": lists `code-review-format` among the suites that passed; the runner skipped it (no generated reports), and the 73 tests are the other four suites'. It misstates what was tested, so it keeps its mapped tier | Docs | Mostly accurate | fact-check claim 6 (all three runs) | for-author | — | Fixed in pass 3's fix commit | — |

---

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | `skills/code-review/references/chat-synthesis.md`: the loop caveat for rule 4 sits inside rule 5 | api-consistency 2 | Minor | for-author | — | Fixed in pass 1's fix commit: its own paragraph under the ladder |
| C2 | Same place: the caveat does not say that the line is still printed, nor what rules 1 to 3 mean in a loop | api-consistency 3 | Minor | for-author | — | Fixed in pass 1's fix commit: the line is still printed; only rules 4 and 5 are handed over |
| C3 | `workflows/parallel-worktrees.md`, step 4 item 2: names a loop's end without a link, so "ended" could be read to cover a split or an abandoned change | api-consistency 4, security 2 | Informational | for-author | — | Fixed in pass 1's fix commit |
| C4 | The global instructions keep the old rule in three places | api-consistency 5 | Informational | for-orchestrator-synthesis | — | Deferred: outside the brief; research doc, "For the dev cycle" item 1 |
| C5 | Research doc and the message of bab4242c: "each points to the exit conditions" was true of two of the three texts | fact-check claims 4b, 16a | Mostly accurate, own records | for-author | — | Fixed in pass 1's fix commit: the third text now has the link |
| C6 | Research doc: exit 2 is named in the rubric file's status-line rules, not in "To pass review" | fact-check claim 7b | Mostly accurate, own records | for-author | — | Fixed in pass 1's fix commit |
| C7 | `workflows/parallel-worktrees.md`, step 4 item 2: the merge line leaves out the cap gate, as A1's line does | api-consistency 1 | Informational | for-orchestrator-synthesis | — | Deferred: with A1; research doc, "For the dev cycle" item 3 now names both lines |
| C8 | Research doc: the search list left out two harmless lines of `skills/code-review/SKILL.md`, and stated as fact that "green" in pr-prep step 1a means the test gate | fact-check claims 10 and 11, annotations | Verified with a caveat, own records | for-author | — | Fixed in pass 2's fix commit |

---

## ↩️ Considered Overrides

Scan: pre-filter, 342 of 1153 rows

| Override (PR ref / Date) | Prior finding | Original → Override | Reason | This run's treatment |
|---|---|---|---|---|
| `docs/one-clean-pass-ends-loop` / 2026-12-23 | The loop prompt allows the ready marker "once the review-fix loop is clean" | 🟡 Must-Address → Defer | outside that brief | Discharged: this branch makes the change. |
| `fix/review-loop-exit-texts` / 2026-12-23 | A1, C4 and C7 of this rubric | 🟡 and 🟢 → Defer | outside this brief | Still deferred; pass 3 brought no new evidence against them. |
| `docs/one-clean-pass-ends-loop` / 2026-12-23 | The next-action ladder can print "merge" where a loop needs another pass | 🟢 Consider → Defer | outside that brief | Discharged: this branch makes the change. |

---

## ✅ Confirmed Good

| Item | Verdict | Evidence | Source | Legibility-target |
|---|---|---|---|---|
| Each new pin fails on its own old wording | ✅ Confirmed | `test/skills/review-fix-discipline.bats`, `test/scripts/build-loop-dispatch.bats`: fact-check claims 7, 15 and 16 (executed) | fact-check | for-orchestrator-synthesis |

---

## ⚠️ Unverified Findings

All findings' evidence resolved.

---

## ⏭️ Skipped Core Critics

| Critic | Reason | Signal |
|---|---|---|
| performance-reviewer | No logic, query, loop or dependency changes | `git diff --stat`: one prompt line, two instruction texts, text pins in two `.bats` files, one working doc |

---

## 🧩 Composition check

| Cluster | File / lines | Fragments | Disposition |
|---|---|---|---|
| 1 | `scripts/build-loop.sh`, the ready line | pass 1: claim 11, api-consistency 1, security 1; pass 2: claim 17; pass 3: claim 13 | distinct defects: each states the same whole finding (A1) |

---

To pass review: all 🔴 items must be resolved. All 🟡 items must be either fixed or
carry a qualifying author note (a discoverable TODO or a concrete revisit trigger; see
"Qualifying author note" in `skills/code-review/references/rubric.md`). 🟢 items are optional.
