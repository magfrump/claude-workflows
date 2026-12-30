Commit: 7c65e7f9
Fact-check runs: 1

# Code Review Rubric

**Scope:** `main...HEAD` (fix/questions-script-two-fixes) | **Reviewed:** 2026-12-29 | **Status: 🟡 CONDITIONAL PASS** — pass 1 raised no red; its nine ambers are fixed and wait for the confirming pass

Pass 1 (7c65e7f9, a loop pass, full branch) ran one fact-check and the security, performance and API-consistency critics. Every agent read the same context file (delivery: the diff in a shared file, since the enclosing files are over the budget). No contextual critic was triggered.

---

## 🔴 Must Fix

| # | Finding | Domain | Severity | Source | Location | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|---|---|

None in any pass.

---

## 🟡 Must Address

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | The comment above `cmd_next_id` says naming a malformed heading is `check`'s job; `check` reads only lines starting `### Q-` and passes `#### Q-041 · a-slug` | Docs | Incorrect (high), comment only | Fact-check 20; security 2; API 1 | for-author | — | ✅ Fixed e13c114d | the sentence is gone |
| A2 | The research doc gives the same claim as a reason for not refusing | Docs | Incorrect (high), doc only | Fact-check 7b | for-author | — | ✅ Fixed e13c114d | narrowed; the gap in `check` is item 3 for the dev cycle |
| A3 | A test comment says three headings gave an error or a wrong ID on the old script; the last gave the right one | Docs | Incorrect (high), comment only | Fact-check 24 | for-author | — | ✅ Fixed e13c114d | — |
| A4 | "The old code printed an ID … when one could not be read" is false for watching.md | Docs | Mostly accurate | Fact-check 8 | for-author | — | ✅ Fixed e13c114d | — |
| A5 | "all seven commands" were probed; there are eight | Docs | Mostly accurate | Fact-check 12 | for-author | — | ✅ Fixed e13c114d | — |
| A6 | The wait columns leave out a go question still open | Docs | Mostly accurate | Fact-check 13b | for-author | — | ✅ Fixed e13c114d | reworded once more after the drift check |
| A7 | The `Failure-pattern grep:` line names one entry; the grep returns nine | Docs | Mostly accurate | Fact-check 15 | for-author | — | ✅ Fixed e13c114d | — |
| A8 | `archive` with a backslash in the ID adds a blank line to the archive, not nothing | Docs | Mostly accurate | Fact-check 18 | for-author | — | ✅ Fixed e13c114d | — |
| A9 | "Past 18 digits bash arithmetic wraps": it can wrap, from 2^63 | Docs | Mostly accurate | Fact-check 22 | for-author | — | ✅ Fixed e13c114d | — |

---

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | `next-id` passes over a `watching.md` that is a dangling link or a directory and prints an ID that may be in use there | Security 1 | Low | for-author | — | Fixed e13c114d |
| C2 | The usage text does not say which headings `next-id` counts | API 1 | Minor | for-author | — | Fixed e13c114d |
| C3 | The usage text does not name the new refusals | API 2 | Minor | for-author | — | Fixed e13c114d |
| C4 | The refusals do not name the files | API 3 | Minor | for-author | — | Fixed e13c114d |
| C5 | Watch Q-498's hand subtraction of go entries must go when this merges, or they are taken out twice | API 4 | Minor | for-orchestrator-synthesis | — | Deferred (the brief keeps the watch with the dev cycle; wording in the research doc) |
| C6 | `counts` reads the whole archive once per answered judgment entry, `scripts/questions.sh` `cmd_counts` | Performance 1 | Informational | for-orchestrator-synthesis | — | Won't-Fix (older than this branch) |
| C7 | An ID zero-padded to 19 digits or more is refused, though its value is small | Fact-check 22; API 3 | Informational | for-author | — | Won't-Fix |
| C8 | `next-id` does not see an ID in a heading such as `### **Q-041**`, a quoted, listed or underlined heading, or one after a byte-order mark | Fact-check 23; security's bypass table | Informational | for-author | — | Won't-Fix |

---

## ↩️ Considered Overrides

Scan: pre-filter, 432 of 1205 rows

| Override (PR ref / Date) | Prior finding | Original → Override | Reason | This run's treatment |
|---|---|---|---|---|
| `feat/loop-spend-approval` / 2026-12-28 | `ask_class` counts `approve-` entries as "real choice" | 🟡 → Defer | gate code, filed as a roadmap Idea | Settled: this branch does it |
| `feat/git-exec-state-answer-filter` / 2026-12-15 | `git-exec-state-…` entries count as "real choice" | 🟢 → Won't-Fix | two options, which that row counts | Inherited, not re-flagged |
| `fix/questions-feedback-guard-review-fix-loop` / 2026-11-26 | the entry readers read fenced lines as text | 🟢 → Defer | unifying them is a redesign | Inherited; the usage text now says fenced headings count |

---

## ✅ Confirmed Good

Written by the confirming pass.

---

## ⚠️ Unverified Findings

All findings' evidence resolved.

---

## ⏭️ Skipped Core Critics

All core critics ran; no skips applied.

---

## 🧩 Composition check

| Cluster | File / lines | Fragments | Disposition |
|---|---|---|---|
| 1 | `scripts/questions.sh` `cmd_next_id` and its comment | A1, A9, C1, C4, C7 | distinct defects: each states its own cause and fix |
