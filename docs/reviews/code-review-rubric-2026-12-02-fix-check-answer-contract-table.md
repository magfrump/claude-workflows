Commit: b2808465
Fact-check runs: 1, 1, 3
# Code Review Rubric

**Scope:** pass 1 `2c4304e1..bd211152` (full branch); pass 2 `bd211152..006fc160` (pass 1's fixes); both `--loop-pass`, k=1; final confirming pass `2c4304e1..b2808465` (full branch), k=3 | **Reviewed:** 2026-12-02 | **Status: conditional pass** (pass 1: 0 red, 6 amber: 5 fixed in the next commit, A3 accepted-immutable, corrected in that commit's message; pass 2: 0 red, 4 amber, all fixed in the commit after 006fc160; final pass: 0 red, 4 amber, A11-A13 fixed after b2808465 in comment, doc and test-title text only, A14 accepted-immutable; the loop is not closed because those fixes were not re-reviewed) | single-sample review; absence of findings is not an attestation

Delivery mode: self-read (each agent ran its own `git diff` and read the enclosing files). Critics: security-reviewer, performance-reviewer, api-consistency-reviewer (opus); security got H1 and S1 from `docs/constraints.md` on main. No contextual critic matched (tests changed with the source; 5 files, under 500 lines; no UI, manifest or module-structure change). Stage 2.5 skipped (loop pass); its routed claims stay pending execution verification. Considered overrides: no prior overrides matched this diff (the log's check_answer rows, 224 and 226, are about a since-resolved working-tree read and main_by_name, not these hunks).

---

## 🔴 Must Fix

| # | Finding | Domain | Severity | Source | Location | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|---|---|
| — | none | — | — | — | — | — | — | — |

---

## 🟡 Must Address

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | The contract table listed the duplicate-heading row before the three fence rows; within one file the code refuses on a fence problem first (ANSWER_AWK's END order) | Docs / contract | Incorrect (high, comment only: every row involved is a skip) | Fact-check pass 1 claim 23a (probe A) | for-author | — | Fixed | Duplicate heading is now row 8, after rows 5-7 |
| A2 | "The first row that matches decides" omitted that rows 3-9 run file by file and that the window row (16) is checked line by line with 17 and 18 | Docs / contract | Mostly Accurate | Fact-check pass 1 claim 23b (probes B, C) | for-author | — | Fixed | The order sentence names the three qualifiers |
| A3 | Commit bd211152 says "first match wins" for the table | Records | Incorrect (commit message) | Fact-check pass 1 claim 30 | for-author | — | Accepted-immutable | An unmerged branch's commit is kept, never rewritten (no rebase); the next commit's message corrects it |
| A4 | The `--merge` usage text attached " (from PATH:LINE)" only to the heading refusal; the option 2, option 3 and unread-answer refusals carry it too | Docs / contract | Mostly Accurate + Minor | Fact-check pass 1 claims 16, 32 + api-consistency F1 | for-author | — | Fixed | Usage text: "each of the last two WHYs ends ..." |
| A5 | Research doc: the test-name check counts matches in the legend's named file, not across `test/scripts/*.bats` | Docs | Mostly Accurate | Fact-check pass 1 claim 8 | for-author | — | Fixed | Reworded |
| A6 | Research doc: the suffix is computed before the `case`, not after; it is appended only in the arms | Docs | Mostly Accurate | Fact-check pass 1 claim 14 | for-author | — | Fixed | Reworded; also names the second message change (a tree listing a name twice) |
| A7 | Usage text's "each of the last two WHYs" counts refusals by position; the sentence's literal WHYs are the skip and option ones, so a reader can put the suffix on a skip and miss the heading refusal | Docs / contract | Mostly Accurate + Minor | Fact-check pass 2 claim 10 + api-consistency pass 2 F1 | for-author | — | Fixed | Names the three refusals; the placeholder is FILE:LINE (api-consistency pass 2 F2: PATH already names a worktree path in that block) |
| A8 | Research doc: "appended only inside the refusal arms" misses the heading refusal after the `case` | Docs | Mostly Accurate | Fact-check pass 2 claim 9 | for-author | — | Fixed | Names the heading check |
| A9 | Rubric: "all fixed" while A3 is accepted; the composition line placed A1/A2 in build-loop.sh | Records | Mostly Accurate | Fact-check pass 2 claims 3, 6 | for-author | — | Fixed | Both sentences corrected |
| A10 | No test pinned the fence-before-duplicate order the table now states; a reorder of ANSWER_AWK's END would leave the table wrong with nothing failing | Tests | Gap (fact-check pass 2 claim 17 scope note) | Fact-check pass 2 | for-author | — | Fixed | New dev-cycle.bats case (t18 in the legend) pins rows 5 and 8 in one file and rows 8 and 5 across the two files |
| A11 | Research doc: "the one Incorrect" while the rubric marks A1 and A3 Incorrect; the second wording change applies to a copy neither 100644 nor 100755, not "not 100644" | Docs | Mostly Accurate | Fact-check final pass (r1 claim 11, r2, r3) | for-author | — | Fixed | Both sentences and the pass 1 record corrected |
| A12 | isanswers comment "(an empty MODE is none of them)" ambiguous; the ANS_BAD comment omitted main_entry's error for a tree listing a name twice | Docs / contract | Mostly Accurate | Fact-check final pass (r1 claim 19, r2, r3) + api-consistency final F2 | for-author | — | Fixed | "an empty MODE is false too"; the ANS_BAD list names the twice-listed name and says the mode is checked first |
| A13 | t18's title said "rows 5-9" and "either in questions.md outranks the archive", but the test asserts only the duplicate in questions.md against the archive's fence | Tests | Mostly Accurate | Fact-check final pass (r1 claim 27) | for-author | — | Fixed | Title narrowed; the legend prefix is unchanged, so the contract-table case still matches |
| A14 | Commit bd211152's Notes count one wording change; there are two (the twice-listed tree entry) | Records | Mostly Accurate (commit message) | Fact-check final pass (r1 claim 32b) | for-author | — | Accepted-immutable | Branch commits are kept, never rewritten; the research doc records both changes |

---

## 🟢 Consider

| # | Finding | Source | Status | Author note |
|---|---|---|---|---|
| C1 | Without MODE, `isanswers` is the path rule alone; a future caller that forgets the mode gets any mode (`dev-cycle-read.sh:242`) | security F1 (Informational), api-consistency F4 | Fixed | The comment now says the one-argument form is for listing and a call that decides what is read passes the mode |
| C2 | A discarded `entry_why` subshell for an executable entry | performance F1 (Informational) | Fixed | The 100755 test comes first |
| C3 | Provenance in two shapes: ` from P:L` (check_answer) and ` (from P:L)` (refusal) | api-consistency F2 | Won't-Fix | Follows the WHY's own trailing-parenthetical style (`$g`); no consumer extracts it |
| C5 | Pass 1 item numbers cited in this rubric cannot be checked from the repo (the reports came back as messages) | Fact-check pass 2 claim 5 (Unverifiable) | Won't-Fix | Subagent report files are refused in this harness; the build loop saves what it needs here |
| C4 | A non-regular entry with a bad name form now reads "not a regular file" | api-consistency F3 | Won't-Fix | Recorded in the research doc; both refuse, main has none |
| C6 | Usage text names the suffix `FILE:LINE` where approval's comment says `PATH:LINE` | api-consistency final F1 (Minor) | Won't-Fix | Chosen in pass 2 (A7): PATH already names a worktree path in that usage block; the sentence glosses it as check_answer's PATH:LINE |

## ⏭️ Skipped Core Critics

None.

## 🧩 Composition check

Pass 1: A4 (usage text, fact-check + api-consistency F1): one cluster, `scripts/build-loop.sh:580-585`, two sources — distinct defects: both sources state the same mechanism and fix completely. A1/A2 (`scripts/lib/dev-cycle-read.sh`, the table) are fact-check only. No other multi-source cluster qualified. Pass 2: A7 (usage text, fact-check + api-consistency F1/F2): one cluster, distinct defects stated completely by each source. Final pass: A12 (the ANS_BAD comment, fact-check + api-consistency F2): one cluster, both sources name the same omission; security and performance found nothing.

## Considered overrides

No prior overrides matched this diff.
