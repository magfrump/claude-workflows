Commit: bab4242c
Fact-check runs: 1

# Code Review Rubric

**Scope:** fix/review-loop-exit-texts, main...HEAD | **Reviewed:** 2026-12-23 | **Status: 🟡 CONDITIONAL PASS** — no red; A1 stands with its note, the fixes to the rest are not yet reviewed

- **Pass 1** (iteration 1 of 3, `--loop-pass`, full branch at bab4242c): one fact-check run, then security and API consistency in parallel, self-read delivery from one shared block. No red. Rows A1 to A3 and C1 to C6.

---

## 🔴 Must Fix

None.

---

## 🟡 Must Address

"Research doc" is `docs/working/research-2026-12-23-review-loop-exit-texts.md`. "Pass 1's fix commit" is the one that adds this file.

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | `scripts/build-loop.sh`, `loop_prompt`: the ready line names the exit conditions but not the cap gate's written decision, which pr-prep's checklist also accepts | API consistency | Inconsistent | api-consistency 1, security 1, fact-check claim 11 | for-author | — | Acknowledged | The brief's criterion 2 asks for the exit conditions only. A `Split` or owner-waived row is closed, so exit 2 then normally holds, and a stricter reading ends in a blocked marker, never in less review. Tracked in the research doc, "For the dev cycle" item 3, with wording. Revisit trigger: a loop ends blocked after a cap split for this reason |
| A2 | Research doc: the named tests are said to cover the ladder's rules; they hold rules 4, 5 and 1's skip-note case | Docs | Mostly accurate | fact-check claim 2 | for-author | — | Fixed in pass 1's fix commit | — |
| A3 | Research doc: "its rubric gets no such line" is firmer than the skill, which leaves "clean" undefined; one older rubric has the line on a conditional pass | Docs | Mostly accurate | fact-check claim 9a | for-author | — | Fixed in pass 1's fix commit | — |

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

---

## ↩️ Considered Overrides

Scan: pre-filter, 335 of 1150 rows

| Override (PR ref / Date) | Prior finding | Original → Override | Reason | This run's treatment |
|---|---|---|---|---|
| `docs/one-clean-pass-ends-loop` / 2026-12-23 | The loop prompt allows the ready marker "once the review-fix loop is clean" | 🟡 Must-Address → Defer | outside that brief | Discharged: this branch makes the change. |
| `docs/one-clean-pass-ends-loop` / 2026-12-23 | The next-action ladder can print "merge" where a loop needs another pass | 🟢 Consider → Defer | outside that brief | Discharged: this branch makes the change. |

---

## ✅ Confirmed Good

| Item | Verdict | Evidence | Source | Legibility-target |
|---|---|---|---|---|
| Each new pin fails on its own old wording | ✅ Confirmed | `test/skills/review-fix-discipline.bats`, `test/scripts/build-loop-dispatch.bats`: fact-check claims 13 and 14 (executed) | fact-check | for-orchestrator-synthesis |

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
| 1 | `scripts/build-loop.sh`, the ready line | claim 11, api-consistency 1, security 1 | distinct defects: each states the same whole finding (A1) |

---

To pass review: all 🔴 items must be resolved. All 🟡 items must be either fixed or
carry a qualifying author note (a discoverable TODO or a concrete revisit trigger; see
"Qualifying author note" in `skills/code-review/references/rubric.md`). 🟢 items are optional.
