Commit: 8e7c2f85
Loop closed at 8e7c2f85
Fact-check runs: 1, 2, 3

# Code Review Rubric

**Scope:** feat/loop-wrong-brief-stop against main | **Reviewed:** 2026-12-25 | **Status: ✅ PASSES REVIEW** — no red item; every amber fixed or noted
Fix-commit drift check: a0bbdf4a..5fc8858b, one finding (the owner case at the last dispatch did not match step 10's cap entry), fixed in 40bc942a; 40bc942a..c15d6f87, two findings (one clause of the prompt, a doubled `Commit:` line in a report), fixed; 8e7c2f85..e6e7c5fe, none

---

## 🔴 Must Fix

None.

---

## 🟡 Must Address

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | The survivor list drops candidate 11 on a soft constraint alone (research doc). | Docs | Incorrect (doc) | code-fact-check 12 | for-author | — | Fixed (46db83ca) | Weighed under Decide; the pick stands. |
| A2 | The owner-decision outcome also fits the rewrite and drop outcomes, with no order given (`skills/dev-cycle/SKILL.md`, step 7). | Behaviour | Mostly accurate | code-fact-check 23b; self-eval 1 | for-author | — | Fixed (46db83ca) | Read in order, the owner's case first of those that hold; a test pins the order. |
| A3 | "The only case that asks the owner" overlooks the cap entry. | Docs | Mostly accurate | code-fact-check 23a; self-eval 4 | for-author | — | Fixed (46db83ca) | Now: the only case where the claim goes to the owner. |
| A4 | Three inexact lines in the research doc: "two other lines", "once per tip", "only its ready bullets". | Docs | Mostly accurate | code-fact-check 3, 5, 7a | for-author | — | Fixed (46db83ca) | — |
| A5 | Commit a0bbdf4a says "No gate code changes"; it changes gate code files, though not the gate's logic. | Docs | Mostly accurate | code-fact-check 28 | for-author | — | Accepted-immutable | Commit a0bbdf4a (message body); corrected in 46db83ca's message. |
| A6 | A self-merge brief lands with a criterion unmet after the cycle found the loop's claim false. | Security | Medium | security-reviewer 1 | for-author | — | Fixed (46db83ca) | A claim that fails is sent back, unmerged; at the last dispatch it is a merge entry. |
| A7 | After the owner's [1], two last lines for the prompt match (step 10). | API Consistency | Inconsistent | api-consistency-reviewer F1 | for-author | — | Fixed (46db83ca) | Chosen by the `auto@` item and its `7.` line. |
| A8 | The owner entry has no answer for "you are right, change the work". | API Consistency | Inconsistent | api-consistency-reviewer F2; self-eval 3 | for-author | — | Fixed (46db83ca) | [2] says the work left goes to the roadmap on the true facts, and the question names the decision. |
| A9 | At DISPATCHED 4 with work left, rewrite and drop both match. | API Consistency | Inconsistent | api-consistency-reviewer F3 | for-author | — | Fixed (46db83ca) | The rewrite needs DISPATCHED under 4. |
| A10 | A bare [3] asks for a criterion the check found wrong. | API Consistency | Inconsistent | api-consistency-reviewer F4; self-eval 5 | for-author | — | Fixed (46db83ca) | Marked [3] only when the claim fails. |
| A11 | A self-merge brief's held entry cannot be filed: its `--check` refuses from an edited worktree, and its reason line would say "its brief says review" (`skills/dev-cycle/SKILL.md`, step 7). | Behaviour | Incorrect (medium confidence) | code-fact-check pass 2, r1 8b, r2 13a and 13b | for-author | — | Fixed (3988b61b) | The check runs from a gate checkout; the reason list has the case. |
| A12 | "The merge goes ahead" on a skip, and the "departure ([3])" rule, had no exception for a criterion called wrong. | Behaviour | Mostly accurate | code-fact-check pass 2, r1 17, r2 11 | for-author | — | Fixed (3988b61b) | — |
| A13 | The prompt and the research doc left out an outcome, a cap exception and three gate checks. | Docs | Mostly accurate | code-fact-check pass 2, r1 5, 7, 9, 11, r2 6 | for-author | — | Fixed (3988b61b) | — |
| A14 | The owner's [2] promises a roadmap item that no answer step creates. | API Consistency | Inconsistent | api-consistency-reviewer pass 2 F1 | for-author | — | Fixed (3988b61b) | — |
| A15 | A ready branch whose criterion claim holds, sent back for a conflict or a gap, is told "unchanged: build it" (`skills/dev-cycle/SKILL.md`, step 10). | Behaviour | Mostly accurate | code-fact-check pass 3 (claim 22) | for-author | — | Fixed (e6e7c5fe) | A third wording leaves the criterion unmet. |
| A16 | When a held self-merge brief's `--check` refuses paths, two rules give two different entries. | Behaviour | Mostly accurate | code-fact-check pass 3 (claim 21) | for-author | — | Fixed (e6e7c5fe) | It is still the merge entry. |
| A17 | The research doc left out the merge-entry case, one more place that names a stop, and a condition on "gained a path". | Docs | Mostly accurate | code-fact-check pass 3 (claims 4, 9, 10) | for-author | — | Fixed (e6e7c5fe and the commit that closes this loop) | — |
| A18 | Commit 3988b61b's subject says "four smaller gaps"; its diff closes more. | Docs | Mostly accurate | code-fact-check pass 3 (claim 25) | for-author | — | Accepted-immutable | Commit 3988b61b (message subject). |

---

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | A rewrite can widen `Paths:` or the scope unseen. | security-reviewer 2 | Low | for-author | — | Fixed |
| C2 | Dropped work can lose the brief's reason for the owner's review. | security-reviewer 3 | Low | for-author | — | Fixed |
| C3 | Loop text can reach the record and the next prompt in the loop's own words. | security-reviewer 4 | Informational | for-author | — | Fixed |
| C4 | The cap bullet still matches a brief just dropped. | api-consistency-reviewer F5 | Minor | for-author | — | Fixed |
| C5 | At DISPATCHED 4 the owner's [1] cannot run and leads to a second question. | api-consistency-reviewer F6 | Minor | for-author | — | Fixed |
| C6 | No rule for an unmet criterion that carries out an owner decision. | api-consistency-reviewer F7 | Minor | for-author | — | Fixed |
| C7 | Evidence given as command output cannot be checked under the skill's Rules. | self-eval 2 | Advisory | for-author | — | Fixed |
| C8 | A shortened read of the research doc looks like missing evidence. | self-eval 6 | Advisory | for-author | — | Fixed |
| C9 | Step 10's `ok BRIEF BRANCH DIR` bullet holds several last-line wordings in one nested parenthesis. | self-eval 7 | Advisory | for-author | — | Deferred |
| C10 | An owner answer that the claim doubts could be read as settling the doubt. | security-reviewer pass 2, 1 | Low | for-author | — | Fixed |
| C11 | Work dropped at the last dispatch can start again with a count of 0. | security-reviewer pass 2, 2 | Low | for-author | — | Fixed |
| C12 | A merge entry need not say that the unmet criterion was the owner's decision. | security-reviewer pass 2, 3 | Low | for-author | — | Fixed |
| C13 | A ready brief at DISPATCHED 4 matched both the merge entry and the cap entry. | api-consistency-reviewer pass 2 F2 | Minor | for-author | — | Fixed |
| C14 | A refusal on the same tip hid a failed claim from the loop. | api-consistency-reviewer pass 2 F3 | Informational | for-author | — | Fixed |
| C15 | A merge entry answered in session but not yet applied would get a cap entry as well. | code-fact-check pass 3 (claim 23), scope note | Advisory | for-author | — | Fixed |
| C16 | A merge entry's [1] could be read, at the next tip, as settling the doubt against the loop. | api-consistency-reviewer pass 3 F1 | Minor | for-author | — | Fixed |

---

## ↩️ Considered Overrides

Scan: pre-filter, 422 of 1189 rows

| Override (PR ref / Date) | Prior finding | Original → Override | Reason | This run's treatment |
|---|---|---|---|---|
| `fix/loops-follow-installed-workflows` / 2026-12-24 | The loop prompt grows with each fix (tech-debt TD1) | 🟢 Consider → Defer | "Revisit when a brief next adds a prompt line" | The trigger is met: this brief asks for a prompt line. Still deferred: moving standing rules to a file is its own change. |
| `fix/loops-follow-installed-workflows` / 2026-12-24 | The list of stop conditions leaves out three stops stated elsewhere (tech-debt TD-B) | 🟢 Consider → Defer | "Revisit with the next change to the prompt" | The trigger is met, but other stop conditions are out of this brief's scope. Named for the dev cycle in the research doc. |

---

## ✅ Confirmed Good

| Item | Verdict | Evidence | Source | Legibility-target |
|---|---|---|---|---|
| The wrong-brief stop's text tells the cycle to merge nothing. | ✅ Confirmed | `skills/dev-cycle/SKILL.md:963` — "and merge nothing on its branch"; covers the text of the bullet and its four outcomes, not a gate | code-fact-check (submitted claim 27) | for-orchestrator-synthesis |
| By the skill's text, a self-merge brief's criterion claim that fails or cannot be checked is sent back, or gets a merge entry at the last dispatch. | ✅ Confirmed | `skills/dev-cycle/SKILL.md:1010` — "A claim that fails is not merged: add"; covers the written route only | code-fact-check (submitted claim 28) | for-orchestrator-synthesis |
| A test pins the order of the outcomes, the owner's case first of those that hold. | ✅ Confirmed | `test/scripts/build-loop-orchestrator.bats:1878` — "the outcomes are out of order"; executed, and it fails when the order is changed | code-fact-check (submitted claim 29) | for-orchestrator-synthesis |
| The prescribed rewrite and drop pass `--cycle-diff`, and the count runs on. | ✅ Confirmed | `test/scripts/build-loop-orchestrator.bats` — "dispatched 2"; executed by all three runs in throwaway repositories | code-fact-check (claims 7, 18) | for-orchestrator-synthesis |
| Both new tests fail on main's text. | ✅ Confirmed | executed by all three runs: `missing: - **blocked** or **stopped** (but for a wrong brief, next):` | code-fact-check (claim 24) | for-orchestrator-synthesis |

---

## ⚠️ Unverified Findings

All findings' evidence resolved.

---

## ⏭️ Skipped Core Critics

| Critic | Reason | Signal |
|---|---|---|
| performance-reviewer | Prompt and skill text only, no logic change | `git diff main...HEAD -- scripts` changes only comments and one here-document |

---

## 🧩 Composition check

| Cluster | File / lines | Fragments | Disposition |
|---|---|---|---|
| 1 | `skills/dev-cycle/SKILL.md:961-987` | A2, A3, A8, A9, C1, C2, C5 | distinct defects: A2 already states the missing order and its fix; the rest each name another condition |
| 2 | `skills/dev-cycle/SKILL.md:999-1003` | A6, A10, C6 | distinct defects: what a failed claim does, what a bare [3] asks for, and whose decision it is |
| 3 | `skills/dev-cycle/SKILL.md:1548-1569` | A7, C3, C4 | distinct defects: which line, whose words, and which briefs |
| 4 | `skills/dev-cycle/SKILL.md:1004-1011` | A11, A12, C12 | distinct defects: where the check runs, which rule wins, and what the entry says |
| 5 | `skills/dev-cycle/SKILL.md:1568-1583` | A15, C15, C16 | distinct defects: what the loop is told, and which briefs get a cap entry |

---

To pass review: all 🔴 items must be resolved. All 🟡 items must be either fixed or
carry a qualifying author note. 🟢 items are optional.
