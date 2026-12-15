Commit: c2a2d07c
Fact-check runs: 1, 3

# Code Review Rubric

**Scope:** `feat/answers-file-range-line`, full branch `main...HEAD` (pass 1, a loop pass, at 553328f2: fact-check k=1, security, performance and api-consistency critics; pass 2, run as the confirming pass, at c2a2d07c: fact-check k=3 and the same three critics; delivery mode inline, the diff by file path with the enclosing functions self-read) | **Reviewed:** 2026-12-15 | **Status: 🟡 CONDITIONAL PASS** — 0 amber item(s) awaiting resolution or justification (pass 2 was not clean: its one red and its ambers are fixed in 5af9ef61 or acknowledged below; a third pass, the confirming one, has not run, so the loop is not closed)

Reports (pass 2's, at c2a2d07c, in commit 3ac5bd13; they replace pass 1's files of the same names, which are in ca93239b; the three fact-check replicates are `code-fact-check-report-2026-12-15-feat-answers-file-range-line-r1.md`, `-r2.md` and `-r3.md`): `code-fact-check-report-2026-12-15-feat-answers-file-range-line.md`, `security-review-2026-12-15-feat-answers-file-range-line.md`, `performance-review-2026-12-15-feat-answers-file-range-line.md`, `api-consistency-review-2026-12-15-feat-answers-file-range-line.md`. Stage 2.5 (the critics' endorsement claims) did not run on pass 2 either: the pass was decided by its red before that stage, so it is left to the third pass. Pass 2's fact-check merge: 35 claims, 23 Verified, 2 Incorrect, 2 Stale, 7 Mostly accurate, 1 Unverifiable; the three runs agreed on 27. Its three escalations (all to the orchestrator, all claim 11) are actioned by row R1. The contextual critics were not selected: tests changed with the source, the diff is 6 files and 478 lines, no manifest or UI file, and no module boundary or public data model moves.

---

## 🔴 Must Fix

Issues that must be resolved before merge. Draft cannot pass review with any red items
unresolved.

| # | Finding | Domain | Severity | Source | Location | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|---|---|
| R1 | Row 24's printed remedy, "(a line of its own, ID: [N], answers it)", added in 7339d4d4 for C8, is false: with the entry's line in another answers file the range's row still returns the same skip, and in the range's own file a line with another option meets row 17. An owner who follows the skip in the day's answers file stays blocked. Executed by all three fact-check runs in throwaway repos. | Fact-check (printed contract text) | Incorrect (high confidence), behavioural | Fact-check pass 2 (claim 11; r1, r2 and r3) | `scripts/lib/dev-cycle-read.sh` `check_answer`, row 24's echo and table row | for-author | — | ✅ Fixed (5af9ef61: the text says to add the entry's line to that answers file, and to take the entry out of the range when the option differs; three assertions in t21 pin a line elsewhere leaving the skip and each half of the remedy; research doc, design choice 5) |

Pass 1 found no red item.

---

## 🟡 Must Address

Issues that should be fixed, or carry a qualifying author note.

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | Text on the line under a range (`except Q-466, hold that one`) is read for nothing, so the excepted entry reads the range's option; the owner writes notes under answer lines. `scripts/lib/dev-cycle-read.sh` ANSWERS_FILE_AWK (the range branch sets `pend = 0`). Reproduced by the orchestrator in a throwaway repo: `keep Q-466 from …:1`. | Security | Medium | security-reviewer (finding 1, executed) | for-author | — | ✅ Fixed (7339d4d4) | A range that reads an option becomes `noted` when the next line that is not blank is text or a fence line, and row 23 refuses it; test t22. |
| A2 | A mistyped correction of one entry in a range (`Q-466.: [2]`, a looks-like line by the branch's own rule) is hidden: row 25 fires only when no file line answered the entry, and the range did. `check_answer`, the test after the row loop. Reproduced by the orchestrator: `keep Q-466 from …:1`. | Security | Medium | security-reviewer (finding 2, executed) | for-author | — | ✅ Fixed (7339d4d4) | Row 25 now holds for an open entry with no `Q-NNN:` line of its own, one a range answers included; test t22. |
| A3 | A wrong digit in a well-formed range (`Q-453..469` for `Q-463..469`) answers every older open entry it then spans, of any route, up to the 20-entry width; the window and the presence rule both pass older entries. `ANSWERS_FILE_AWK`'s width test is the only bound. | Security | Medium | security-reviewer (finding 3, executed; confidence Medium) | for-author | — | 🟡 Acknowledged | No new bound (research doc, design choice 3: a same-day bound refuses blocks the cycle offers across a day boundary and stops only part of the slip; a merge-only bound refuses Q-463 of the owner's own 2026-12-14 line). The limit is stated in `check_answer`'s Why comment, pre-mortem row 16 and "For the dev cycle". Revisit trigger: a range line closes an entry the owner did not mean, or a repo gains a second author. |
| A4 | The legend labels t20 and t21 collide with `feat/git-exec-state-answer-filter`, which adds its own t20 after t19 in the same comment; the contract-table test does not check that a label is used once. | API consistency | Inconsistent | api-consistency-reviewer (finding 1) | for-author | — | ✅ Fixed (7339d4d4) | The labels are t21 and t22, and the contract-table test fails on a legend label used twice. |
| A5 | Against an answered entry with a line of its own, a refused range prints row 17 as "reads unrecognized" for a line that literally reads `[1]`, hiding the range's reason (over 20 entries, text after the option). `check_answer`, the range block and row 17's echo. | API consistency | Inconsistent | api-consistency-reviewer (finding 2, executed) | for-author | — | ✅ Fixed (7339d4d4) | Row 17 prints " (a range line that WHY)" after `unrecognized`; test t22. |
| A6 | The `--check-answer` header of `scripts/dev-cycle.sh` says any other range line an open entry is in is a skip; an entry whose window passes the file over prints `open`, and an undated one row 12's skip or `open`. | Docs | Mostly Accurate | Fact-check (claim 15); api-consistency-reviewer (finding 7, Informational: loose, an agent acting on the printed word does nothing wrong) | for-author | — | ✅ Fixed (7339d4d4, and 5af9ef61 for the two limits it left out: row A12) | The header names every limit and points to rows 23 to 25 for when a skip prints. |
| A7 | `skills/dev-cycle/SKILL.md` step 7: "each open entry it reaches prints a skip" and "each open entry with no other answer prints a skip" leave out the same window and undated-entry cases. | Docs | Mostly Accurate | Fact-check (claim 31); api-consistency-reviewer (finding 7) | for-author | — | ✅ Fixed (7339d4d4) | Step 7 says "when the file is read for that entry (the window above)" and "no `Q-NNN:` line of its own". |
| A8 | The research doc says the looks-like detector was checked over "the 31 answers files on the default branch"; there are 28 (at 3f64b5a6 and at main). | Docs | Incorrect (high confidence), on a doc only | Fact-check (claim 7a, executed) | for-author | — | ✅ Fixed (7339d4d4) | 28. |
| A9 | The research doc's Task status still reads "in-progress (research and plan written; tests next)" and "What was built" and "Actual context cost" are placeholders, with the tests and the code committed. | Docs | Stale | Fact-check (claim 1) | for-author | — | ✅ Fixed (7339d4d4) | Task status, "What was built" and the actual context cost are filled in; the status line changes once more when the loop closes. |
| A10 | An exception or correction that names an entry but is not next to its range is not seen, and the range's option stands for that entry: a note above the range, under a later answer line, under the second of two ranges or in another answers file, and a correction in a shape the reader takes for nothing (`* Q-466: [2]`, `Q-466 : [2]`, `Q-0466: [2]`). The residue of A1 and A2. Executed by the critic. | Security | Medium | security-reviewer pass 2 (finding 1, and its untested candidate) | for-author | — | 🟡 Acknowledged | No rule added (research doc, design choice 4): a single line's answer stands against the same notes and corrections (executed by the orchestrator), the two likely places are covered by A1's fix, and 1 line in 1,414 of the owner's answers files names another entry. The limit is stated in `check_answer`'s "Why" comment, pre-mortem rows 7 and 15 (whose "for single lines too" is corrected) and "For the dev cycle". Revisit trigger: an applied range answer that turns out not to be the owner's, or an answers file on the default branch that names an ID inside a range's span on another line; the mention rule the critic proposes is listed under "Not done here". |
| A11 | Row 20's skip names causes that did not happen ("deleted, changed, or the file gone") when an entry closed from a range meets that range refused later, by a note put under it; the reason sat in `rw`, printed only by row 17. Fails closed; the board, the rubric check and the re-ask scan carry the misleading text. Executed by the critic. | API consistency | Inconsistent | api-consistency-reviewer pass 2 (finding 1) | for-author | — | ✅ Fixed (5af9ef61) | Row 20 prints "P:L, a range line, WHY" in place of the three causes when a refused range line for the ID is in the cited file; a single line's text is unchanged; tests in t21 (a note after the close, and the range made prose). That a note un-closes the entries is kept, as a single line that stops reading its option does (research doc, under Limits). |
| A12 | The `--check-answer` header's parenthesis of limits leaves out "B not below A" and the presence rule (row 24). | Docs | Mostly Accurate | Fact-check pass 2 (claim 16; 3 of 3) | for-author | — | ✅ Fixed (5af9ef61) | Both added. |
| A13 | SKILL step 7 says a looks-like line is a skip "for each open entry the file is read for"; the code also names one in a file added before the entry's `Opened:` date and changed on or after it. | Docs | Mostly Accurate | Fact-check pass 2 (claim 17; 1 of 3) | for-author | — | ✅ Fixed (5af9ef61) | "each open entry opened on or before the file's last change for which no `Q-NNN:` line of its own is read". |
| A14 | The comment in `answers_index` gives each commit's log token as "\001DATE"; the format this branch set is `%x01%cs %H`. | Docs (code comment) | Stale | Fact-check pass 2 (claim 34; 1 of 3) | for-author | — | ✅ Fixed (5af9ef61) | "\001DATE SHA". |
| A15 | Row 25 prints "ID has no line of its own" for an entry whose own line is in a file the window passes over. | Fact-check (printed text) | Mostly Accurate | Fact-check pass 2 (claim 35; 1 of 3) | for-author | — | ✅ Fixed (5af9ef61) | "no line of ID's own (ID: [N]) is read", in the code, the table row and t22. |
| A16 | This rubric marked C8 Fixed for a remedy that does not work, and overstated C1 (the 20-digit test did not pin the cap) and A6 (two limits missing). A Status cell a reader acts on. | Loop record | Incorrect in 1 of 3 runs, Mostly Accurate in 2 | Fact-check pass 2 (claim 33) | for-author | — | ✅ Fixed (this revision) | C8, C1 and A6 now cite 5af9ef61 and say what pass 2 found. |
| A17 | The bodies of b472f351 and 553328f2 say a looks-like line is a skip "on each open entry with no other answer"; since 7339d4d4 it is each open entry for which no line of its own is read. A claim about what the code does, in commits not yet merged. | Loop record (commit message) | Stale | Fact-check pass 2 (claim 31; 3 of 3) | for-author | `fix/fact-check-report-names` 2026-12-14, four rows (same kind: a commit body no new commit can edit; they are recorded `Accepted-immutable`). Kept as Acknowledged here, since these commits are unmerged. | 🟡 Acknowledged | The dispatch forbids moving the branch, so the bodies stand; each was true of its own commit, and the body of 5af9ef61 states the correction. Revisit trigger: if this branch is ever rebased or squashed before it lands, correct the two bodies then. |
| A18 | The research doc's Rollback paragraph says a single line clears row 20's skip; only one with the same option in the cited answers file does. Its pre-mortem row 1 claims a test for the length cap that the test did not pin, and row 6 says "a list" where only a line starting with a range is seen. | Loop record (claims about what the code and tests do) | Mostly Accurate | Fact-check pass 2 (claims 26 and 27; 1 and 2 of 3) | for-author | — | ✅ Fixed (5af9ef61) | The three sentences are corrected, and the test now pins the cap (C1). |

---

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | Pre-mortem rows 1 and 5 of the research doc name a test for families no test covers (a long queried ID, a code span). A loop record's loose wording. | Fact-check (claim 11) | Mostly Accurate | for-author | — | ✅ Fixed (7339d4d4: a 20-digit queried ID and a code-span line are tested; 5af9ef61: the ID is now one that wraps to 1 inside a span holding Q-1, so the assertion fails without the length cap, as pass 2's claim 27 asked) |
| C2 | The research doc's "For the dev cycle" bullet says every waiting entry with no other answer prints the looks-like skip; only dated entries whose window holds the file do. A loop record's loose wording. | Fact-check (claim 13a) | Mostly Accurate | for-author | — | ✅ Fixed (7339d4d4) |
| C3 | Commit 553328f2's body says "each other case is a skip"; that holds for open entries the file is read for. A loop record's loose wording; the message cannot change without a rebase. | Fact-check (claim 39) | Mostly Accurate | for-author | — | 🟢 Acknowledged (a commit body cannot change without a rebase, which this loop may not do; the fix commit's body and the contract table carry the rule) |
| C4 | K, the commit that last changed an answers file, is the merge commit when the file reaches the default branch in a merge, so entries filed before the merge pass row 24. Not a live path (165 of 166 first-parent commits on `docs/human-author/` are direct). | security-reviewer (finding 4, static) | Informational | for-orchestrator-synthesis | — | ✅ Fixed (7339d4d4: named among the comment's known limits) |
| C5 | A range matches an entry by number, a single line by its string (`Q-7..7: [1]` answers Q-007, `Q-7: [1]` does not); the terms paragraph leaves the single-line rule implicit. | api-consistency-reviewer (finding 3) | Minor | for-author | — | ✅ Fixed (7339d4d4: the terms paragraph says a single line matches the ID's own string) |
| C6 | Rows 16, 17, 19 and 20 are pinned for a range line by a test cited only in prose; row 12 for a range (an undated entry in a span) has no test. | api-consistency-reviewer (finding 4) | Minor | for-author | — | ✅ Fixed (7339d4d4: the rows' own columns cite the tests; row 12 has a range case) |
| C7 | Row 25's text reads "at most 6 digits a number"; rows 23 and 25 list `[1], [2] or [3]` where `plain()` also takes the bare digits and the words. | api-consistency-reviewer (finding 5) | Minor | for-author | — | ✅ Fixed (7339d4d4: "per number"; the skip lists the three bracket forms by choice, `plain()`'s full set is in ANSWERS_FILE_AWK's comment) |
| C8 | Row 24's skip names the cause (commit K) but no remedy, and no owner-facing text gives one. | api-consistency-reviewer (finding 6) | Minor | for-author | — | ✅ Fixed (5af9ef61, through row R1: the remedy 7339d4d4 added was wrong) |
| C9 | The skill's final-message template still offers `all but Q-236: [1]`, which an answers file reads in silence; session and file ranges have different limits and neither text says which apply where. | api-consistency-reviewer (finding 8) | Informational | for-author | — | 🟢 Acknowledged (the research doc's "For the dev cycle" lists it for the roadmap; the final-message template is outside this brief) |
| C10 | One looks-like line makes every waiting entry in its window list `UNREADABLE` on the board (exit 1). The cost design choice 1 accepted; nothing misparses. | api-consistency-reviewer (finding 9) | Informational | for-orchestrator-synthesis | — | 🟢 Acknowledged (design choice 1's accepted cost; "For the dev cycle" tells the owner what the board shows) |
| C11 | `entry_at` re-reads the 1.7 MB archive at K for an entry it does not find in `questions.md`: about 30 ms per entry on row 24's path, 2.5 to 4.6 ms in the common case. A per-call cache would never be hit (the callers run `check_answer` in a subshell). | performance-reviewer (F1, measured) | Low | for-orchestrator-synthesis | `fix/board-review-fix-loop` / 2026-11-26, `opened_of` re-parse (Defer): inherited | 🟢 Acknowledged (no change asked; revisit trigger: the questions archive passes about 10 MB) |
| C12 | `ans_names` costs about 5 µs per row; the here-string `read` that predates the branch (about 28 µs per row) dominates the walk. A prefix test on the raw row is the lever if ANS_ROWS reaches thousands of rows (about 170 today). | performance-reviewer (F2, measured) | Informational | for-orchestrator-synthesis | — | 🟢 Acknowledged (no change asked; revisit trigger: ANS_ROWS reaches thousands of rows) |
| C13 | Three range-like shapes the detector does not see read as nothing: `Q-463..Q469: [1]`, `* Q-463..469: [1]`, `1. Q-463..469: [1]`. Each fails toward `open`. Executed. | security-reviewer pass 2 (finding 2) | Low | for-author | — | ✅ Fixed (5af9ef61: "Q9" for "Q-9" is a looks-like line, tested; a line under `* ` or `1. ` is left as it is, since it is not read for a single line either: the research doc lists it under "Not done here", to revisit when an owner's answers file on the default branch has an answer line under another bullet) |
| C14 | `entry_at` does not compare the heading it finds at K with the queried entry's, so a renumbered ID could pass row 24. Contrived: it needs an archived entry of the same ID at K that is gone from both files now. | security-reviewer pass 2 (coverage note) | Informational | for-orchestrator-synthesis | — | 🟡 Acknowledged. Revisit trigger: question IDs are ever renumbered or reused. |
| C15 | "2 more after a blank line" in the research doc's Limits table and in 7339d4d4's Notes is 3 if the range line itself counts as text. Loose wording in loop records. | Fact-check pass 2 (claims 22 and 32) | Mostly Accurate | for-author | — | ✅ Fixed (5af9ef61: the table says the range line is not counted; the commit's body carries the same correction for 7339d4d4, whose own body cannot change) |
| C16 | The research doc's token figures cannot be checked from the repository. | Fact-check pass 2 (claim 30; 3 of 3) | Unverifiable | for-orchestrator-synthesis | — | 🟡 Acknowledged: they are the task notifications' own totals, copied when each arrived. No revisit trigger: nothing acts on them. |

Coverage notes with no row: the range and looks-like regexes are linear under mawk (performance F3) and `answers_index` and a single call show no cost difference on real data (F4). Pass 2's performance critic found nothing new (`note()` costs about 90 ns per answers-file line, the two new variables about 0.25 µs per row, end-to-end output identical to 553328f2's) and restated C11 and C12. Pass 2's security critic checked A1's, A2's and A5's fixes for the shapes they model (a no-break or zero-width space, an HTML comment, a sub-bullet, a CR line ending and a fence each refuse the range; no stale reason in row 17), the shell safety of the changed lines, and that A3's recorded reasoning holds under S1. Pass 2's API critic found no consumer that reads past the `skip ID: ` prefix or the ` from PATH:LINE` suffix, and that the gap at t20 in the legend is harmless.

---

## ↩️ Considered Overrides

Rows lifted from `docs/reviews/override-log.md` that matched the current diff per the
Step 3.5 scan. Each row records how the current run treated the prior call.

| Override (PR ref / Date) | Prior finding | Original → Override | Reason | This run's treatment |
|---|---|---|---|---|
| `fix/fact-check-report-names` / 2026-12-14 (four rows) | A claim in a commit message that no new commit can edit (fact-check Incorrect on a commit body) | 🟡 Must Address → Accepted-immutable | "the commit cannot be edited without moving the branch" | Matched by kind (row A17, pass 2). The same treatment in substance: the row stays 🟡 and closes by a record, not a fix. The status word here is Acknowledged, since the rubric reference reserves Accepted-immutable for merged commits. |
| `fix/board-review-fix-loop` / 2026-11-26 | `opened_of` re-parses the live questions file once per shown entry, `scripts/lib/board-collect.sh` (performance, Low, measured) | 🟢 Consider → Defer | "The cheap fix is in `check_answer`, outside this unit. Revisit trigger: a registered repo's live questions file passes 1 MB with over 40 open entries." | Inherited: C11 is the same class (a questions file re-read per entry) and stays 🟢; the performance critic's own trigger (the archive past about 10 MB) is recorded there. |
| `feat/build-loop-u3b2` / 2026-10-12 | The answer labels live in two copies, ANSWER_AWK and ANSWERS_AWK (architecture, Minor) | 🟢 Consider → Defer | "Revisit trigger: the next change to --check-answer's labels" | Not applicable: this branch adds no answer label and leaves both copies alone. |

---

## ✅ Confirmed Good

Left to the third pass: passes 1 and 2 produce no ✅ rows (the critics' endorsement claims are pending verification by Stage 2.5, which neither pass ran).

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
| 4 | `scripts/lib/dev-cycle-read.sh`, `check_answer`'s range block to its last line (pass 2) | R1, A11, A15, fact-check claims 11 and 35 | distinct defects: three printed texts (rows 24, 20 and 25), each wrong for its own reason; no two compose into a further defect, and each fix is a text or one variable. |
| 5 | `scripts/lib/dev-cycle-read.sh`, ANSWERS_FILE_AWK (pass 2) | A10, C13 | distinct: what a note elsewhere does (A10, a stated limit) and which shapes count as looks-like (C13). |
| 2 | `scripts/lib/dev-cycle-read.sh`, `check_answer`'s range block to its last line | A2, A5, C7, C8, C11, fact-check claims 20 to 25 | distinct defects: a condition (A2), a message (A5), wording (C7, C8) and a cost (C11), none implied only by the others |
| 3 | `scripts/dev-cycle.sh` header and `skills/dev-cycle/SKILL.md` step 7 | A6, A7 (fact-check and api-consistency each) | distinct defects: one finding seen by two sources in two documents, already one row each |

---

To pass review: all 🔴 items must be resolved. All 🟡 items must be either fixed or
carry a qualifying author note (a discoverable TODO or a concrete revisit trigger; see
"Qualifying author note" in `skills/code-review/references/rubric.md`). 🟢 items are optional.
