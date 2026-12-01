Commit: 5be5d979

# Code Review Rubric

**Scope:** feat/dev-cycle-one-decision-entries, 129b8036...5be5d979 (`skills/dev-cycle/SKILL.md`, `test/scripts/build-loop-orchestrator.bats`, the research doc; prose instructions and one bats case, no script) | **Reviewed:** 2026-12-01 | **Status: 🟡 MUST ADDRESS** — every red and amber row below is fixed in dcb0cf3b; the next pass reviews those fixes

Fact-check runs: 1

- **Pass 1 of the loop** (`/code-review --loop-pass`, full branch: no earlier rubric for this branch). Delivery mode: self-read (the skill is 105 KB, over the shared-block budget; each agent ran `git diff 129b8036...HEAD`). Stage 1: one code-fact-check agent (k=1, opus), 22 claims: 17 Verified, 4 Mostly accurate, 1 Incorrect (a line count in the research doc; doc only, so no short-circuit), 0 Unverifiable. Stage 2, in parallel (opus): security (3 Low, 2 Informational), API consistency (4 Inconsistent, 5 Minor, 2 Informational). Performance skipped (below). Stage 2.5 skipped (loop pass). Tokens: fact-check 176k, security 122k, API consistency 112k, about 410k in agents.
- Reports: `docs/reviews/code-fact-check-report-one-decision-pass1.md`, `docs/reviews/security-review-2026-12-01-one-decision-pass1.md`, `docs/reviews/api-consistency-review-2026-12-01-one-decision-pass1.md`.

"Skill" is `skills/dev-cycle/SKILL.md`, "doc" the research doc `docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md`, "suite" `test/scripts/build-loop-orchestrator.bats`; line numbers are at 5be5d979.

---

## 🔴 Must Fix

None.

---

## 🟡 Must Address

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | The new tentative-pick `you: judgment` entry has no reader: step 7 reads answers only for `Asked:` items and merge headings, so an owner's different pick is never applied (skill `:901-910`, `:949-958`) | Contract | Inconsistent | Pass 1: API consistency F1; security 4; fact-check escalation | for-author | — | ✅ Fixed in dcb0cf3b | A Now item `- **Agent: apply Q-NNN, STEM's pick**` names the entry; step 6 acts on it once answered. Not `Asked:`, which would stop the tip's merge |
| A2 | The final message promises "one line from you overrules any of them" for defaults that have no ID, so no reader takes an overrule (skill `:1255-1256`) | Contract | Inconsistent | Pass 1: API consistency F2 | for-author | — | ✅ Fixed in dcb0cf3b | Now "one line from you, in session, overrules any of them": a session instruction the cycle acts on, as for any roadmap change |
| A3 | `Default DATE: WHAT` has no stated place relative to `Signal:`; a WHAT holding "parked" before it reads as parked, and a friction Idea "left as it is" is moved again next iteration (skill `:119-122`) | Contract | Inconsistent | Pass 1: API consistency F3 | for-author | — | ✅ Fixed in dcb0cf3b | Written after the signal, never saying parked or dropped; a friction Idea's case points to step 6 |
| A4 | Step 6's own test for an owner call ("reorder their stated priorities, or a choice only they can make") is narrower than the Rules' test (skill `:787-790`) | Contract | Inconsistent | Pass 1: API consistency F4 | for-author | — | ✅ Fixed in dcb0cf3b | Step 6 now points at the Rules' test |
| A5 | "Step 6 and step 7's pick text shrank or held even": step 7's grew by two lines (doc `:61-62`) | Docs | Incorrect | Pass 1: fact-check claim 15 | for-author | — | ✅ Fixed in dcb0cf3b | Size paragraph rewritten with the new totals (+29) |
| A6 | `questions.sh index` also takes its summary from the first prose line and does not track fences (doc `:27`) | Docs | Mostly accurate | Pass 1: fact-check claim 9 | for-author | — | ✅ Fixed in dcb0cf3b | Reworded |
| A7 | `--marker` writes an empty line as a bare `>` (doc `:29`) | Docs | Mostly accurate | Pass 1: fact-check claim 11 | for-author | — | ✅ Fixed in dcb0cf3b | Reworded |
| A8 | The blocked/stopped order keeps the loop-quoted `> Reason:` line above the table, against the Rules' "quoted verbatim goes last", with no exception in the skill (skill `:944-950`, `:128-131`) | Contract | Mostly accurate / Minor | Pass 1: fact-check claim 20; API consistency F5 | for-author | — | ✅ Fixed in dcb0cf3b | The Rules name the one-line reason as the exception |
| A9 | The new case's comments claim the phrases are checked in the Rules and that steps point at the rule; it matched the whole file and pinned only step 7's pointer (suite `:491`, `:499`) | Tests | Mostly accurate | Pass 1: fact-check claim 22 | for-author | — | ✅ Fixed in dcb0cf3b | Rules phrases now matched against the bullet alone; steps 3, 4b and 6 pointers pinned |

---

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | The count rule keyed on `/opt/claude-workflows` names would count, not list, `global-instructions/CLAUDE.md`, which the installer ships as every session's instructions (skill `:303-305`; `devcontainer-config/install.sh:146`) | Pass 1: security 1 | Low | for-author | — | ✅ Fixed in dcb0cf3b: keyed on what the installer reads (`devcontainer-config/` and `CLAUDE_HOME_SRC`), pinned |
| C2 | Owner words "on record" that settle an item have no named source, and an applied pick on the self-merge path never reached the final message (skill `:120-126`, `:902-910`, `:1256`) | Pass 1: security 2 | Low | for-author | — | ✅ Fixed in dcb0cf3b: default branch's questions files, answers files or `docs/decisions/`, never a loop's branch or marker, quoted with PATH:LINE; the final message names applied answers |
| C3 | Loop options restated above the quote, and quoted owner words, had no `<!--` or column-0 rule; a slip fails closed at `--cycle-diff` (probe run) (skill `:946-951`) | Pass 1: security 3 | Low | for-author | — | ✅ Fixed in dcb0cf3b: loop text and quoted owner words sit in table cells or on `> ` lines, a `<!--` replaced as in the reason line |
| C4 | An Idea's own "closed" text keeps it out of Now with no checkable reason (skill `:790-792`) | Pass 1: security 5 | Informational | for-author | — | ✅ Fixed in dcb0cf3b: the `6.` line names the commit or entry that closed it |
| C5 | The merge entry body does not place the How-it-was-reviewed line and path notes (skill `:887-891`) | Pass 1: API consistency F6 | Minor | for-author | — | ✅ Fixed in dcb0cf3b: every line above the table but the TIP and `--check`'s lines |
| C6 | `review by choice:` looks like a key line but nothing reads it, and it sits outside the `brief` fingerprint (skill `:1044-1045`) | Pass 1: API consistency F7 | Minor | for-author | — | Declined: the brief asks for a sentence holding those words; placed outside the fingerprinted block so no migration line in gate code is needed (doc, design notes) |
| C7 | The diff named the new bullet three ways ("one decision per entry: the Rules", "the Rules' one-screen order", the quoted name) (skill `:619-620`, `:887`) | Pass 1: API consistency F8 | Minor | for-author | — | ✅ Fixed in dcb0cf3b: the quoted name throughout |
| C8 | The Rules said a loop's pick goes on a roadmap line; step 7 writes it on the `7.` line (skill `:121-122`, `:908`) | Pass 1: API consistency F10 | Minor | for-author | — | ✅ Fixed in dcb0cf3b: the Rules now say "a loop's pick: step 7", which says where |
| C9 | The bullet's name differs from the global rule's ("One judgment per entry") | Pass 1: API consistency F9 | Informational | for-author | — | Declined: the bullet names the global rule it applies |
| C10 | The re-ranking entry (unchanged text) does not point at the new rule | Pass 1: API consistency F11 | Informational | for-author | — | Declined: a re-ranking is one decision |

---

## ↩️ Considered Overrides

Step 3.5 scan of `docs/reviews/override-log.md`: rows 940-947 (`feat/dev-cycle-owner-facing-fixes`, 2026-11-26) name `skills/dev-cycle/SKILL.md`. Row 940 (the skill's size growth, Won't-Fix) matches by substance: this branch grows the skill by 29 lines, recorded in the doc's size paragraph under the brief's 30-line aim; treatment: inherited. Rows 941-947 concern step 0.1's grep, riders and the Rules' list filter, which this diff does not touch; no match.

---

## ✅ Confirmed Good

None claimed on a loop pass (Stage 2.5 runs on the final pass).

---

## ⚠️ Unverified Findings

None.

---

## ⏭️ Skipped Core Critics

| Critic | Reason | Signal |
|---|---|---|
| performance-reviewer | Diff is copy-only | `git diff --stat 129b8036...HEAD`: two markdown files and one bats case of string assertions; no loop, query or dependency; no fact-check claim in the domain |

---

## 🧩 Composition check

| Cluster | File / lines | Fragments | Disposition |
|---|---|---|---|
| 1 | skill `:901-910`, `:949-958` | fact-check escalation, security 4, API consistency F1 | distinct defects: each fragment states the whole finding (the same one); one row, A1 |
| 2 | skill `:944-950` | fact-check 20, API consistency F5 | distinct defects: each states the whole finding; one row, A8 |
| 3 | skill `:120-126` | security 2, security 3, API consistency F3 | distinct defects: source of owner words, column-0 placement, Default placement; rows C2, C3, A3 |
