Commit: 2f16eca3
Loop closed at 2f16eca3
Fact-check runs: 1, 3, 3

# Code Review Rubric

**Scope:** `main...feat/loop-spend-approval`, full branch (pass 3, the last, k=3) | **Reviewed:** 2026-12-28 | **Status: 🟢 CLOSED AT THE CAP** — 0 red in pass 3; its findings are fixed in 8cdfeb62, which no later pass reviewed (its fix-drift check raised two Low "source not in the diff" notes, both sourced)

## 🔴 Must Fix

| # | Finding | Domain | Severity | Source | Location | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|---|---|
| R1 | A session [1] or [2] was said to replace an earlier answer, but an answers file's line that reads another option makes `--check-answer` skip, so the brief kept its slot | Behaviour | Incorrect | fact-check 14b (pass 2) | `skills/dev-cycle/SKILL.md` step 7, approve bullet | for-author | — | Fixed: the cycle names the line and asks the owner to change it; the new test pins the skip |

## 🟡 Must Address

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | Step 7's approve bullet: a session go lost a note the cycle could not apply | Security | Medium | security 1 | for-author | — | Fixed: the entry stays unanswered and gets no item | — |
| A2 | Step 7's approve bullet: a note on the lines under an answers-file `[1]` was missed | Security | Medium | security 2 | for-author | — | Fixed: those lines are read as the note | — |
| A3 | Step 8: one go covers a brief rewritten in place, even with changed paths or scope | Security | Medium | security 3 | for-author | — | Acknowledged | Same goal, never review to self-merge, cap of 4; named in the final message. Revisit if a rewritten brief spends a loop the owner would have refused |
| A4 | An approve answer that is neither [1] nor [2] got `=noted`, was never read again and held its slot | API consistency | Inconsistent | api 1, security 4 | for-author | — | Fixed: no `Applied:` item; a session answer replaces the line | — |
| A5 | Batch rule and final-message block disagreed on approve entries | API consistency | Inconsistent | api 2, security 5, fact-check 20 | for-author | — | Fixed: a block per kind, and labels for a session go or drop | — |
| A6 | A brainstorm request "in an answers file" was never read | API consistency | Inconsistent | api 4 | for-author | — | Fixed: in session only | — |
| A7 | `questions.sh counts` puts approve entries under "real choice" | API consistency | Inconsistent | api 3 | for-author | — | Deferred | Filed as a roadmap Idea, "Count go questions apart in the weekly ask counter" |
| A8 | A brief whose branch already exists started its first loop with no go | API consistency | Inconsistent | api 5 | for-author | — | Fixed: the go is tied to the first run | — |
| A9 | Commit 391df3ad says it differs from the proposal "in one place" | Docs | Mostly accurate | fact-check 26 | for-author | — | Won't-Fix | Commit message; the fix commit lists the differences |
| A10 | `guides/harness-feedback.md` described an automatic brainstorm | Docs | Stale | fact-check 9, api 6 | for-author | — | Fixed | — |
| A11 | Decision row 99: "third option", and "would have closed the brief" | Docs | Mostly accurate | fact-check 2a, 2c | for-author | — | Fixed | — |
| A12 | A [2] after the go but before the loop starts was never read | API consistency, Security | Inconsistent | api 1, security 2 (pass 2) | for-author | — | Fixed: the entry is read until the first run starts | — |
| A13 | An ID range could answer a merge and a go together | Security | Medium | security 1 (pass 2) | for-author | — | Fixed: go answers take no batch, and a range is offered only when it spans no other open entry. This replaces A5's second block | — |
| A14 | "Starts in the same iteration" and the label "started" ignored a busy slot | Docs | Mostly accurate | fact-check 15b, 26b (pass 2) | for-author | — | Fixed | — |
| A15 | A [2] given after the loop started was announced as "dropped" while the loop ran on | API consistency, Security | Inconsistent | api 1, security 2 (pass 3) | for-author | — | Fixed: the entry is read until the brief closes, and a [2] stops the loop; the new test runs the close and the refusals after it | — |
| A16 | Text added to an answers file after the go was not read, since `--check-answer` prints a bare `keep` | Security | Medium | security 1 (pass 3) | for-author | — | Fixed: the file's own lines are read until the first run starts | — |
| A17 | Watch Q-498 said watch Q-497 would still ask | Docs | Stale | fact-check 44 (pass 3) | for-author | — | Fixed | — |
| A18 | The spend figure was described as the loop's own spend | Docs | Mostly accurate | fact-check 13 (pass 3) | for-author | — | Fixed: described as the final context's size, with a measured example | — |
| A19 | "If you say no" said a [2] keeps the slot | Docs | Mostly accurate | fact-check 25 (pass 3) | for-author | — | Fixed | — |

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | The go is instruction text only; `--start` does not check it | security 6 | Informational | for-author | — | Won't-Fix |
| C2 | Record template and digest heading do not name the offer or the spend | api 6 | Minor | for-author | — | Won't-Fix |
| C3 | The loop model is set in shared skill text | api 7 | Minor | for-author | — | Deferred |
| C4 | Onboarding does not mention the go; `review` repos are asked twice | api 8 | Informational | for-author | — | Deferred |
| C5 | The spend figure "leaves out" nested agents: not measured | fact-check 13b | Unverifiable | for-author | — | Fixed: "may leave out" |
| C6 | The new test missed single edits to the new text | fact-check 25 | Low | for-author | — | Fixed: the go, drop, no-item and step 9 phrases are pinned |
| C7 | "DISPATCHED 0 on a branch made by hand" also matched a finished branch | api 2 (pass 2) | Minor | for-author | — | Fixed: only briefs in the queue |
| C8 | "Lines under it" was not limited to answers files | api 3 (pass 2) | Minor | for-author | — | Fixed |
| C9 | The `Applied:` exception named only `unrecognized` | api 4 (pass 2) | Minor | for-author | — | Fixed |
| C10 | The brainstorm offer has no questions entry | api 5 (pass 2) | Informational | for-author | — | Fixed: the text says it needs none |
| C11 | A merge range could span a go entry answered in session | security 3 (pass 3) | Low | for-author | — | Fixed |
| C12 | A go changed to [2] on the file's own line skips | api 2 (pass 3) | Minor | for-author | — | Fixed: the owner is asked for the same option in both places |
| C13 | A go entry stays open when its brief closes another way | api 3 (pass 3) | Minor | for-author | — | Fixed: listed as needing only a [2] to clear it |

## ↩️ Considered Overrides

Scan: pre-filter, 249 of 1198 rows

No prior overrides matched this diff.

## ✅ Confirmed Good

| Item | Verdict | Evidence | Source | Legibility-target |
|---|---|---|---|---|
| The gate takes a go given in session or in an answers file, a [2] drop and a fix brief's entry | ✅ Confirmed | four cases run through `--cycle-diff`, `--start` after each go | fact-check (executed) | for-orchestrator-synthesis |

## ⚠️ Unverified Findings

All findings' evidence resolved.

## ⏭️ Skipped Core Critics

| Critic | Reason | Signal |
|---|---|---|
| performance-reviewer | Instruction text, docs and one test; no code path changes | `git diff --stat`: no file under `scripts/` or `hooks/` |

## 🧩 Composition check

| Cluster | File / lines | Fragments | Disposition |
|---|---|---|---|
| 1 | `skills/dev-cycle/SKILL.md` step 7, approve bullet | security 1, 2, 4; api 1 | distinct defects: each states its own mechanism and fix |
| 2 | `skills/dev-cycle/SKILL.md` step 9 batch rule and Final message | fact-check 20; security 5; api 2 | distinct defects: the same finding, stated whole by each |
| 3 | `skills/dev-cycle/SKILL.md` step 7, approve bullet (pass 2) | R1; A12; C8 | distinct defects: each states its own mechanism and fix |

## Follow-up pass: the hold and the second ask

Commit reviewed: 5ab545de, range `c4baf0bd..5ab545de`, k=1, after the owner's answers of 2026-12-28. Reports: the three `*-followup-*` files of this key. Result: 0 Incorrect, 0 Breaking. All fixes are in the commit after it, which only its fix-drift check and the tests cover.

| # | Finding | Source | Severity | Status |
|---|---|---|---|---|
| F1 | A hold kept only as the brief's item could be undone by an answers-file [1], left entries open (watch Q-498) and broke the general answer rule | security 1, api 2, 4 | Medium | Fixed: a hold is written and closed like any answer |
| F2 | A go did not replace a hold item | api 1 | Inconsistent | Fixed: one item at a time |
| F3 | Work that turned out a substantial surprise could still merge itself | security 2, api 5 | Medium | Fixed: it gets a merge entry |
| F4 | Later text withholding a second go was not read | security 3 | Medium | Fixed |
| F5 | Several rules named only `approve-STEM` | security 4, api 3 | Medium | Fixed: one sentence in step 8 covers `reapprove-` |
| F6 | A [2] or [3] on the brief's older entry was ignored | security 5 | Medium | Fixed: taken as given on the newest |
| F7 | "Nothing ranked above them is waiting" could not be read from the files | api 6 | Informational | Fixed |
| F8 | A file [3] must change before a later [1] counts; the settings doc omitted held briefs | fact-check 13, 3 | Mostly accurate | Fixed |
| F9 | "Fast, as its siblings are": one of six is slow | fact-check 23 | Mostly accurate | Won't-Fix: a commit message |
