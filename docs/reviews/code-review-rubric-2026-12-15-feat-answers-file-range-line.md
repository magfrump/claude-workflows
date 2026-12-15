Commit: 553328f2
Fact-check runs: 1

# Code Review Rubric

**Scope:** `feat/answers-file-range-line`, full branch `main...HEAD` (pass 1, a loop pass, at 553328f2: fact-check k=1, security, performance and api-consistency critics; delivery mode inline, the diff by file path with the enclosing functions self-read) | **Reviewed:** 2026-12-15 | **Status: 🟡 CONDITIONAL PASS** — 0 amber item(s) awaiting resolution or justification (8 fixed and 1 acknowledged after pass 1; the confirming pass has not run)

Reports (all at 553328f2): `code-fact-check-report-2026-12-15-feat-answers-file-range-line.md`, `security-review-2026-12-15-feat-answers-file-range-line.md`, `performance-review-2026-12-15-feat-answers-file-range-line.md`, `api-consistency-review-2026-12-15-feat-answers-file-range-line.md`. Stage 2.5 (the critics' endorsement claims) is left to the confirming pass, as on any loop pass. The contextual critics were not selected: tests changed with the source, the diff is 6 files and 478 lines, no manifest or UI file, and no module boundary or public data model moves.

---

## 🔴 Must Fix

Issues that must be resolved before merge. Draft cannot pass review with any red items
unresolved.

No red items: the fact-check found no behavioural defect, and no critic finding maps to this tier.

---

## 🟡 Must Address

Issues that should be fixed, or carry a qualifying author note.

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | Text on the line under a range (`except Q-466, hold that one`) is read for nothing, so the excepted entry reads the range's option; the owner writes notes under answer lines. `scripts/lib/dev-cycle-read.sh` ANSWERS_FILE_AWK (the range branch sets `pend = 0`). Reproduced by the orchestrator in a throwaway repo: `keep Q-466 from …:1`. | Security | Medium | security-reviewer (finding 1, executed) | for-author | — | ✅ Fixed (the `fix(dev-cycle)` commit after ca93239b) | A range that reads an option becomes `noted` when the next line that is not blank is text or a fence line, and row 23 refuses it; test t22. |
| A2 | A mistyped correction of one entry in a range (`Q-466.: [2]`, a looks-like line by the branch's own rule) is hidden: row 25 fires only when no file line answered the entry, and the range did. `check_answer`, the test after the row loop. Reproduced by the orchestrator: `keep Q-466 from …:1`. | Security | Medium | security-reviewer (finding 2, executed) | for-author | — | ✅ Fixed (the `fix(dev-cycle)` commit after ca93239b) | Row 25 now holds for an open entry with no `Q-NNN:` line of its own, one a range answers included; test t22. |
| A3 | A wrong digit in a well-formed range (`Q-453..469` for `Q-463..469`) answers every older open entry it then spans, of any route, up to the 20-entry width; the window and the presence rule both pass older entries. `ANSWERS_FILE_AWK`'s width test is the only bound. | Security | Medium | security-reviewer (finding 3, executed; confidence Medium) | for-author | — | 🟡 Acknowledged | No new bound (research doc, design choice 3: a same-day bound refuses blocks the cycle offers across a day boundary and stops only part of the slip; a merge-only bound refuses Q-463 of the owner's own 2026-12-14 line). The limit is stated in `check_answer`'s Why comment, pre-mortem row 16 and "For the dev cycle". Revisit trigger: a range line closes an entry the owner did not mean, or a repo gains a second author. |
| A4 | The legend labels t20 and t21 collide with `feat/git-exec-state-answer-filter`, which adds its own t20 after t19 in the same comment; the contract-table test does not check that a label is used once. | API consistency | Inconsistent | api-consistency-reviewer (finding 1) | for-author | — | ✅ Fixed (the `fix(dev-cycle)` commit after ca93239b) | The labels are t21 and t22, and the contract-table test fails on a legend label used twice. |
| A5 | Against an answered entry with a line of its own, a refused range prints row 17 as "reads unrecognized" for a line that literally reads `[1]`, hiding the range's reason (over 20 entries, text after the option). `check_answer`, the range block and row 17's echo. | API consistency | Inconsistent | api-consistency-reviewer (finding 2, executed) | for-author | — | ✅ Fixed (the `fix(dev-cycle)` commit after ca93239b) | Row 17 prints " (a range line that WHY)" after `unrecognized`; test t22. |
| A6 | The `--check-answer` header of `scripts/dev-cycle.sh` says any other range line an open entry is in is a skip; an entry whose window passes the file over prints `open`, and an undated one row 12's skip or `open`. | Docs | Mostly Accurate | Fact-check (claim 15); api-consistency-reviewer (finding 7, Informational: loose, an agent acting on the printed word does nothing wrong) | for-author | — | ✅ Fixed (the `fix(dev-cycle)` commit after ca93239b) | The header names the limits in brief and points to rows 23 to 25 for when a skip prints. |
| A7 | `skills/dev-cycle/SKILL.md` step 7: "each open entry it reaches prints a skip" and "each open entry with no other answer prints a skip" leave out the same window and undated-entry cases. | Docs | Mostly Accurate | Fact-check (claim 31); api-consistency-reviewer (finding 7) | for-author | — | ✅ Fixed (the `fix(dev-cycle)` commit after ca93239b) | Step 7 says "when the file is read for that entry (the window above)" and "no `Q-NNN:` line of its own". |
| A8 | The research doc says the looks-like detector was checked over "the 31 answers files on the default branch"; there are 28 (at 3f64b5a6 and at main). | Docs | Incorrect (high confidence), on a doc only | Fact-check (claim 7a, executed) | for-author | — | ✅ Fixed (the `fix(dev-cycle)` commit after ca93239b) | 28. |
| A9 | The research doc's Task status still reads "in-progress (research and plan written; tests next)" and "What was built" and "Actual context cost" are placeholders, with the tests and the code committed. | Docs | Stale | Fact-check (claim 1) | for-author | — | ✅ Fixed (the `fix(dev-cycle)` commit after ca93239b) | Task status, "What was built" and the actual context cost are filled in; the status line changes once more when the loop closes. |

---

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | Pre-mortem rows 1 and 5 of the research doc name a test for families no test covers (a long queried ID, a code span). A loop record's loose wording. | Fact-check (claim 11) | Mostly Accurate | for-author | — | ✅ Fixed (the `fix(dev-cycle)` commit after ca93239b: a 20-digit queried ID and a code-span line are tested) |
| C2 | The research doc's "For the dev cycle" bullet says every waiting entry with no other answer prints the looks-like skip; only dated entries whose window holds the file do. A loop record's loose wording. | Fact-check (claim 13a) | Mostly Accurate | for-author | — | ✅ Fixed (the `fix(dev-cycle)` commit after ca93239b) |
| C3 | Commit 553328f2's body says "each other case is a skip"; that holds for open entries the file is read for. A loop record's loose wording; the message cannot change without a rebase. | Fact-check (claim 39) | Mostly Accurate | for-author | — | 🟢 Acknowledged (a commit body cannot change without a rebase, which this loop may not do; the fix commit's body and the contract table carry the rule) |
| C4 | K, the commit that last changed an answers file, is the merge commit when the file reaches the default branch in a merge, so entries filed before the merge pass row 24. Not a live path (165 of 166 first-parent commits on `docs/human-author/` are direct). | security-reviewer (finding 4, static) | Informational | for-orchestrator-synthesis | — | ✅ Fixed (the `fix(dev-cycle)` commit after ca93239b: named among the comment's known limits) |
| C5 | A range matches an entry by number, a single line by its string (`Q-7..7: [1]` answers Q-007, `Q-7: [1]` does not); the terms paragraph leaves the single-line rule implicit. | api-consistency-reviewer (finding 3) | Minor | for-author | — | ✅ Fixed (the `fix(dev-cycle)` commit after ca93239b: the terms paragraph says a single line matches the ID's own string) |
| C6 | Rows 16, 17, 19 and 20 are pinned for a range line by a test cited only in prose; row 12 for a range (an undated entry in a span) has no test. | api-consistency-reviewer (finding 4) | Minor | for-author | — | ✅ Fixed (the `fix(dev-cycle)` commit after ca93239b: the rows' own columns cite the tests; row 12 has a range case) |
| C7 | Row 25's text reads "at most 6 digits a number"; rows 23 and 25 list `[1], [2] or [3]` where `plain()` also takes the bare digits and the words. | api-consistency-reviewer (finding 5) | Minor | for-author | — | ✅ Fixed (the `fix(dev-cycle)` commit after ca93239b: "per number"; the skip lists the three bracket forms by choice, `plain()`'s full set is in ANSWERS_FILE_AWK's comment) |
| C8 | Row 24's skip names the cause (commit K) but no remedy, and no owner-facing text gives one. | api-consistency-reviewer (finding 6) | Minor | for-author | — | ✅ Fixed (the `fix(dev-cycle)` commit after ca93239b: row 24's text ends with the remedy, a line of the entry's own) |
| C9 | The skill's final-message template still offers `all but Q-236: [1]`, which an answers file reads in silence; session and file ranges have different limits and neither text says which apply where. | api-consistency-reviewer (finding 8) | Informational | for-author | — | 🟢 Acknowledged (the research doc's "For the dev cycle" lists it for the roadmap; the final-message template is outside this brief) |
| C10 | One looks-like line makes every waiting entry in its window list `UNREADABLE` on the board (exit 1). The cost design choice 1 accepted; nothing misparses. | api-consistency-reviewer (finding 9) | Informational | for-orchestrator-synthesis | — | 🟢 Acknowledged (design choice 1's accepted cost; "For the dev cycle" tells the owner what the board shows) |
| C11 | `entry_at` re-reads the 1.7 MB archive at K for an entry it does not find in `questions.md`: about 30 ms per entry on row 24's path, 2.5 to 4.6 ms in the common case. A per-call cache would never be hit (the callers run `check_answer` in a subshell). | performance-reviewer (F1, measured) | Low | for-orchestrator-synthesis | `fix/board-review-fix-loop` / 2026-11-26, `opened_of` re-parse (Defer): inherited | 🟢 Acknowledged (no change asked; revisit trigger: the questions archive passes about 10 MB) |
| C12 | `ans_names` costs about 5 µs per row; the here-string `read` that predates the branch (about 28 µs per row) dominates the walk. A prefix test on the raw row is the lever if ANS_ROWS reaches thousands of rows (about 170 today). | performance-reviewer (F2, measured) | Informational | for-orchestrator-synthesis | — | 🟢 Acknowledged (no change asked; revisit trigger: ANS_ROWS reaches thousands of rows) |

Coverage notes with no row: the range and looks-like regexes are linear under mawk (performance F3) and `answers_index` and a single call show no cost difference on real data (F4).

---

## ↩️ Considered Overrides

Rows lifted from `docs/reviews/override-log.md` that matched the current diff per the
Step 3.5 scan. Each row records how the current run treated the prior call.

| Override (PR ref / Date) | Prior finding | Original → Override | Reason | This run's treatment |
|---|---|---|---|---|
| `fix/board-review-fix-loop` / 2026-11-26 | `opened_of` re-parses the live questions file once per shown entry, `scripts/lib/board-collect.sh` (performance, Low, measured) | 🟢 Consider → Defer | "The cheap fix is in `check_answer`, outside this unit. Revisit trigger: a registered repo's live questions file passes 1 MB with over 40 open entries." | Inherited: C11 is the same class (a questions file re-read per entry) and stays 🟢; the performance critic's own trigger (the archive past about 10 MB) is recorded there. |
| `feat/build-loop-u3b2` / 2026-10-12 | The answer labels live in two copies, ANSWER_AWK and ANSWERS_AWK (architecture, Minor) | 🟢 Consider → Defer | "Revisit trigger: the next change to --check-answer's labels" | Not applicable: this branch adds no answer label and leaves both copies alone. |

---

## ✅ Confirmed Good

Left to the confirming pass: a loop pass produces no ✅ rows (the critics' endorsement claims are pending execution verification by Stage 2.5).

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
| 1 | `scripts/lib/dev-cycle-read.sh`, ANSWERS_FILE_AWK's range and looks-like branches | A1, A3, performance F3, fact-check claims 16 to 18 | distinct defects: A1 (the next line) and A3 (the span's reach) each state their own mechanism and fix |
| 2 | `scripts/lib/dev-cycle-read.sh`, `check_answer`'s range block to its last line | A2, A5, C7, C8, C11, fact-check claims 20 to 25 | distinct defects: a condition (A2), a message (A5), wording (C7, C8) and a cost (C11), none implied only by the others |
| 3 | `scripts/dev-cycle.sh` header and `skills/dev-cycle/SKILL.md` step 7 | A6, A7 (fact-check and api-consistency each) | distinct defects: one finding seen by two sources in two documents, already one row each |

---

To pass review: all 🔴 items must be resolved. All 🟡 items must be either fixed or
carry a qualifying author note (a discoverable TODO or a concrete revisit trigger; see
"Qualifying author note" in `skills/code-review/references/rubric.md`). 🟢 items are optional.
