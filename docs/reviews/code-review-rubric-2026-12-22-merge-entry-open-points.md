Commit: cbab1902
Fact-check runs: 1

# Code Review Rubric

**Scope:** `main...HEAD` (feat/merge-entry-open-points) | **Reviewed:** 2026-12-22 | **Status: 🟡 CONDITIONAL PASS**: pass 1 of at most 3, no red; every amber fixed, the fixes not yet reviewed

Pass 1 (cbab1902, a loop pass, full branch since no rubric existed) ran one fact-check (28 claims: 23 verified, 5 mostly accurate), the security critic and the API-consistency critic.

---

## 🔴 Must Fix

| # | Finding | Domain | Severity | Source | Location | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|---|---|

No red items.

---

## 🟡 Must Address

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | The research doc's list of departures leaves out four; a side branch confined to the two record directories no longer counts | Accuracy | Mostly accurate | Fact-check 8, 9, 28 | for-author | — | 🟡 Fixed | Listed, and the options table qualified. The commit message of cbab1902 stays as written |
| A2 | The research doc's paragraph size counts a blank line the draft's figure does not | Accuracy | Mostly accurate | Fact-check 11 | for-author | — | 🟡 Fixed | 42 lines and 3,565 bytes; the size after review added |
| A3 | "`--sparse` changed nothing" is true of the commits listed with a diff, not of the output | Accuracy | Mostly accurate | Fact-check 15 | for-author | — | 🟡 Fixed | Reworded |
| A4 | "None that the record shows" ignores the loop's research doc, where departures are written, and an empty marker is reported as "the loop named no departure or limit" though the loop is asked for a body only for a question | Security + API | Medium / Inconsistent | Security 1, API 5 | for-author | — | 🟡 Fixed | The research doc is a source; the empty-marker words are cut |
| A5 | A rubric row the gate counts as closed can have a Status outside the five listed words (`Open`, `Stands`, `Fixed in part`) | Security | Medium | Security 2, API 12 | for-author | — | 🟡 Fixed | Any Status but a plain `Fixed` or `Resolved` counts |
| A6 | The git command prints whole patches (98,678 bytes on one tip): a shortened read loses commits, and unreviewed text enters the session | Security + API | Medium | Security 3, API 9 | for-author | — | 🟡 Fixed | Output goes to a file and a filter prints hashes, headers and counts; the test runs both |
| A7 | Step 10 passes on a bare [3] only when the [3] row explains it, though step 7 names the ID for every [3] | API | Inconsistent | API 1 | for-author | — | 🟡 Fixed | Every [3] on a merge entry is passed on; the row asks for a note when no point names [3] |
| A8 | The line is told to quote the owner and the loop at column 0, which the Rules ban | API | Inconsistent | API 2 | for-author | — | 🟡 Fixed | "in the cycle's own words, never a quote"; an approval is named by its Q-ID |
| A9 | No command is named for reading the rubric on the branch | API | Inconsistent | API 3 | for-author | — | 🟡 Fixed | `git -C WT show 'TIP:PATH'`, for the rubric and the research doc |
| A10 | The settled form is narrower than the Rules' list of owner answers and overlaps the removal point | API | Inconsistent | API 4 | for-author | — | 🟡 Fixed | One rule, pointing at the Rules |

---

## 🟢 Consider

| # | Finding | Severity | Source | Status |
|---|---|---|---|---|
| C1 | "A commit under one point only" can hide that it was not reviewed | Low | Security 4 | 🟢 Fixed: named once, with every point it meets |
| C2 | A commit that edits only another brief prints nothing; an octopus merge prints only a warning | Low | Security 5 | 🟢 Fixed in part: a warning is "not checked"; the brief case is a known limit in the research doc |
| C3 | `refs/heads/main` in a `master` repo | Informational | Security 6 | 🟢 Fixed: "(or `refs/heads/master`)" |
| C4 | The last-dispatch sentence leaves out [4] and says "pass" | Minor | API 6 | 🟢 Fixed |
| C5 | "The record's `8.` line" is an earlier record's | Minor | API 7 | 🟢 Fixed |
| C6 | Docs-only: "no rubric expected" beside "no review record" as an open point | Minor | API 8 | 🟢 Fixed: worded "no review pass read it (docs only, so none was required)"; the point stays, by the design |
| C7 | "Is not one" is ambiguous in the path note | Minor | API 10 | 🟢 Fixed |
| C8 | "The weightiest first" has no test | Minor | API 11 | 🟢 Won't-Fix: a reading, and nothing reads the order; the design's own examples rank by case |
| C9 | `docs/audiences/owner.md` has no `Changes` note | Informational | API 13 | 🟢 Fixed |

---

## ↩️ Considered Overrides

Scan: pre-filter, 301 of 1099 rows

The filter ran from the default branch's copy of the script, since the installed skills do not have it yet. No row is about the line itself. The nearest is the 2026-12-14 row on text added to a skill each iteration reads (`fix/bound-review-by-choice`, Won't-Fix): no critic raised it here.

---

## ✅ Confirmed Good

| Claim | Evidence |
|---|---|
| The git command lists exactly the unread commits: text, binary and modify/delete conflicts kept by hand, side branches, code commits; not records or what main brought in | Fact-check 22, executed |
| On 68 real merges it names the same commits as the draft's commands | Fact-check 17, executed |
| The new test fails on the old text and on two mutated commands | Fact-check 18, executed |
| No script reads the line; `--check-answer` reads an entry holding it as before | Fact-check 5, executed |
| The F21 row equals its source | Fact-check 3 |

---

## ⏭️ Skipped Core Critics

- performance-reviewer: the change is instruction text, one test case and documents; no path that runs changes. The cost of a longer skill is in the brief's own size report.

---

To pass review: all 🔴 items must be resolved; all 🟡 items must be fixed or carry an author note. 🟢 items are optional.
