Commit: 57528709
Fact-check runs: 1, 2, 3

# Code Review Rubric

**Scope:** `main...HEAD` (feat/merge-entry-open-points) | **Reviewed:** 2026-12-23 | **Status: 🟡 CONDITIONAL PASS**: no red or amber open; pass 3's fixes are not reviewed (three passes is the cap)

Pass 1 (cbab1902, a loop pass, full branch) ran one fact-check, the security critic and the API-consistency critic.

Pass 2 (7c56d451, full branch) did not finish: two of three fact-check runs reported, one hung, and no critic ran. Its reports are in git at 97b402c0.

Pass 3 (57528709, full branch after a merge of main, the confirming pass) finished: three fact-check runs (28 claims merged, 3 more from critics), the security, API-consistency and tech-debt critics. No red. Its rows are A15 to A17 and C11 to C19. The fixes came after it, so the `Open points` git command lists their commit as unread; the test case covers the git parts, and each of those two fixes fails the case when taken out.

---

## 🔴 Must Fix

| # | Finding | Domain | Severity | Source | Location | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|---|---|
| R1 | The git command misses a merge that kept the branch's own side once main has moved past the merged commit, so the line can read "none that the record shows" over an unread merge | Accuracy | Incorrect (behavioral, high) | Fact-check pass 2, r1 18b and r3 24a, both executed | `skills/dev-cycle/SKILL.md:986` | for-author | — | 🔴 Fixed: `--sparse` is back; the test's fixture moves main on and fails without the flag; the real case d6395450 is found |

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
| A11 | The research doc calls `--sparse` redundant, says every rule of the draft holds, and gives d6395450 a result its stated base does not give | Accuracy | Incorrect (doc only) | Fact-check pass 2, r1 5, 8a, 9, 12b; r3 6, 7, 13a, 18 | for-author | — | 🟡 Fixed | Corrected. The same words in cbab1902's message stay as written |
| A12 | Loose facts in the documents: the draft's four commands, 144 of 148, S2, the stamp comparison, unlisted small changes, the pointer line's list | Accuracy | Stale / Mostly accurate | Fact-check pass 2, r1 3, 8b, 9, 17b; r3 9, 14, 16, 22a | for-author | — | 🟡 Fixed | Each reworded |
| A13 | A NUL byte in a patch makes the filter print no hashes, with exit 0 | Accuracy | Mostly accurate | Fact-check pass 2, r1 18c | for-author | — | 🟡 Fixed | `grep -aE` |
| A15 | A research doc or rubric too long for one Bash read comes back as a 2 KB preview with exit 0, so the line can read "none that the record shows" over a named limit (25 of 98 recent research docs are over 30,000 bytes) | Security | Medium | Security pass 3, 1 | for-author | — | 🟡 Fixed | Both sources go to a file and are read to their end; a file not read to its end is "not checked". Not reviewed |
| A16 | A hand edit in a merge of three or more parents is not listed, and git's warning, on stdout, is dropped by the filter | Accuracy | Mostly accurate | Fact-check pass 3, 20 | for-author | — | 🟡 Fixed | The filter passes `diff: warning`, which reads "not checked"; tested. Not reviewed |
| A17 | The research doc: "no option adds a script", two tips "not merged", what the loop prompt forbids, one behavioural defect in pass 2 | Accuracy | Incorrect (doc only) / Stale / Mostly accurate | Fact-check pass 3, 7, 11, 9, 15 | for-author | — | 🟡 Fixed | Each reworded |
| A14 | "No review pass read it" claims more than the gate's docs-only line shows | Accuracy | Mostly accurate | Fact-check pass 2, r3 25 | for-author | — | 🟡 Fixed | "no review record (docs only, so none was required)" |

---

## 🟢 Consider

| # | Finding | Severity | Source | Status |
|---|---|---|---|---|
| C1 | "A commit under one point only" can hide that it was not reviewed | Low | Security 4 | 🟢 Fixed: named once, with every point it meets |
| C2 | A commit that edits only another brief prints nothing; an octopus merge prints only a warning | Low | Security 5 | 🟢 Fixed in part: a warning is "not checked"; the brief case is a known limit in the research doc |
| C3 | `refs/heads/main` in a `master` repo | Informational | Security 6 | 🟢 Fixed: "(or `refs/heads/master`)" |
| C4 | The last-dispatch sentence leaves out [4] and says "pass" | Minor | API 6 | 🟢 Fixed |
| C5 | "The record's `8.` line" is an earlier record's | Minor | API 7 | 🟢 Fixed |
| C6 | Docs-only: "no rubric expected" beside "no review record" as an open point | Minor | API 8 | 🟢 Fixed: worded "no review record (docs only, so none was required)"; the point stays, by the design |
| C7 | "Is not one" is ambiguous in the path note | Minor | API 10 | 🟢 Fixed |
| C8 | "The weightiest first" has no test | Minor | API 11 | 🟢 Won't-Fix: a reading, and nothing reads the order; the design's own examples rank by case |
| C9 | `docs/audiences/owner.md` has no `Changes` note | Informational | API 13 | 🟢 Fixed |
| C11 | `diff.submodule=log` in a user's git config drops the `diff --git` line of a submodule change | Low | Security pass 3, 2 | 🟢 Fixed: `--submodule=short`; tested |
| C12 | A fix brief's review reason is on the next record's `0.` line after a refused land | Minor | API pass 3, 1 | 🟢 Fixed: named |
| C13 | Green rubric rows that name a limit are in neither line | Low | Security pass 3, 3 | 🟢 Won't-Fix: the design's choice; now a stated limit in the research doc |
| C14 | A `fact-check-runs` line with no count is not an open point | Informational | API pass 3, 2 | 🟢 Won't-Fix: `How it was reviewed` shows it |
| C15 | The search for unread commits is a command in prose, not a line the gate prints | Medium (advisory) | Tech-debt 1 | 🟢 Deferred: the brief rules out script changes; a roadmap Idea is drafted in the research doc |
| C16 | `stale` and this point define "after the review" differently | Low (advisory) | Tech-debt 2 | 🟢 Deferred with C15 |
| C17 | What a bare [3] means is said in three places | Low (advisory) | Tech-debt 3 | 🟢 Deferred to the next edit of step 7 |
| C18 | One test case holds the text pins and the command's behaviour | Low (advisory) | Tech-debt 4 | 🟢 Deferred to the next change of the command |
| C19 | An empty, blob or tree STAMP exits 0 in git, so only the "hex only and an ancestor" rule catches it | Mostly accurate | Submitted claim 29 | 🟢 Won't-Fix: the paragraph already states that rule and "no usable STAMP" |
| C10 | A context line that starts "3 files changed" passes the filter as a count (pass 2, r1 18c, r3 24c) | Mostly accurate | Fact-check | 🟢 Won't-Fix: it adds no hash and hides none |

---

## ↩️ Considered Overrides

Scan: pre-filter, 304 of 1126 rows

The filter ran from the default branch's copy of the script, since the installed skills do not have it yet. No row is about the line itself. The nearest is the 2026-12-14 row on text added to a skill each iteration reads (`fix/bound-review-by-choice`, Won't-Fix): no critic raised it here.

---

## ✅ Confirmed Good

| Claim | Evidence |
|---|---|
| The git command lists exactly the unread commits: text, binary and modify/delete conflicts resolved by hand (with R1's fix for a kept side), side branches, code commits; not records or what main brought in | Fact-check pass 3, 20, executed in all three runs |
| On 68 real merges it names the same commits as the draft's commands | Fact-check pass 3, 12, executed in all three runs |
| The new test fails on the old text and on each of three mutated flags | Fact-check pass 3, 13, executed in all three runs |
| No script reads the line or the one it replaces, and `questions.sh check` passes an entry holding it | Submitted claim 30, executed |
| The F21 row equals its source, and log rows 53 and 88 support it | Fact-check pass 3, 2 |

---

## ⚠️ Unverified Findings

All findings' evidence resolved.

---

## ⏭️ Skipped Core Critics

- performance-reviewer: the change is instruction text, one test case and documents; no path that runs changes. The cost of a longer skill is in the brief's own size report.

---

## 🧩 Composition check

| Cluster | File / lines | Fragments | Disposition |
|---|---|---|---|
| 1 | `skills/dev-cycle/SKILL.md:984-1009` | A15, A16, C11, C19 | distinct defects: each source fails in its own way and each finding states its own fix |
| 2 | `skills/dev-cycle/SKILL.md:1015-1026` | C12, C17 | no amber or red |

---

To pass review: all 🔴 items must be resolved; all 🟡 items must be fixed or carry an author note. 🟢 items are optional.
