Commit: aeeb02ee
Fact-check runs: 1, 3, 3

# Code Review Rubric

**Scope:** `48f27327...HEAD` (research/single-live-option-entries) | **Reviewed:** 2026-12-22 | **Status: 🟡 CONDITIONAL PASS** — 3 of 3 passes run, no red in any; the last pass's fixes are not reviewed (A34)

Pass 1 (a4b6d300, a loop pass) ran one fact-check, the security critic and the API-consistency critic. Pass 2 (b16bad91, full branch) ran three fact-checks and the same two critics; it found A6, A9 and A10 only partly fixed, and A19 to A21 finish them. Pass 3 (aeeb02ee, full branch, the last) ran three fact-checks, the same two critics and a check of the two claims a critic submitted; it found A19 and A21 only partly fixed, and A25 and A26 finish them. The loop exits by the "ship with documented known issues" rule of `workflows/review-fix-loop.md`: the cap allows no fourth pass. "Doc" is `docs/working/research-2026-12-22-single-live-option-entries.md`; line numbers for A1 to A15 are those at a4b6d300, for A16 to A23 those at b16bad91, for later rows those at aeeb02ee.

---

## 🔴 Must Fix

| # | Finding | Domain | Severity | Source | Location | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|---|---|

No red items.

---

## 🟡 Must Address

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | Doc:254 says Q-462's entry did not mention 43d30b21; it does, as the commit the suite passed at | Accuracy | Incorrect (doc only) | Fact-check 25 | for-author | — | 🟡 Fixed | Reworded |
| A2 | Doc:71 "no other rule holding the work" omits the review-file naming rule | Accuracy | Mostly accurate | Fact-check 10 | for-author | — | 🟡 Fixed | Named, with Q-466's five shared reports |
| A3 | Doc:12, :284 leave out Q-487's partial floor slip | Accuracy | Mostly accurate | Fact-check 13b | for-author | — | 🟡 Fixed | Added as a third case |
| A4 | The "pick" point is applied more narrowly than written (Q-465, Q-462, Q-488) | Accuracy | Mostly accurate / Inconsistent | Fact-check 15, API 3 | for-author | — | 🟡 Fixed | Points redefined; table, counts and examples redone |
| A5 | REASON does not yield the worked example, since the floor refuses Q-491's review files | Accuracy | Mostly accurate | Fact-check 23 | for-author | — | 🟡 Fixed | REASON may name a gate rule only from a gate line |
| A6 | The unreviewed-code command misses hand-resolved merges and side branches | Security | Medium | Security 1 | for-author | — | 🟡 Fixed | `--remerge-diff` command added; side branches listed as a limit |
| A7 | Leaving out all of `docs/` hides an unreviewed deliverable (Q-466, Q-467) and constraint edits | Security | Medium | Security 2 | for-author | — | 🟡 Fixed | Only `docs/reviews/` and `docs/working/` are left out, and a document deliverable is counted |
| A8 | REASON can deny a refusal the gate just made | Security | Medium | Security 3 | for-author | — | 🟡 Fixed | `deny` lines come first; no claim about rules the gate did not print |
| A9 | The final-message clause builds the batch block the doc rejects, and drops what would merge | Security + API | Medium | Security 4, API 9 | for-author | — | 🟡 Fixed | The plain line stays; open points added only when there are any |
| A10 | A skipped or silent marker reads as "none"; loop claims unattributed; settled answers have no source rule | Security | Medium | Security 5 | for-author | — | 🟡 Fixed | "not checked", "the loop says", and default-branch answers only |
| A11 | "Your call: none" reads as clearance | API | Inconsistent | API 1 | for-author | — | 🟡 Fixed | Renamed to "Open points" |
| A12 | REASON is false in a repo whose policy is review | API | Inconsistent | API 2 | for-author | — | 🟡 Fixed | Policy case added |
| A13 | "pick" ignores step 7's test for a pick that needs the owner | API | Inconsistent | API 4 | for-author | — | 🟡 Fixed | Tied to [4] being offered |
| A14 | An entry with an open point loses its "why me" | API | Inconsistent | API 5 | for-author | — | 🟡 Fixed | The line always ends with REASON |
| A15 | No permitted command prints a floor verdict for a review brief, so "would have shown this" overclaims | API | Inconsistent | API 6 | for-author | — | 🟡 Fixed | Claim withdrawn; the roadmap Idea is named as the fix |
| A16 | Doc:301 calls Q-487 a third case for the roadmap Idea, whose check would not catch it | Accuracy | Incorrect (medium, doc only) | Fact-check 27 (r3) | for-author | — | 🟡 Fixed | Corrected; says a per-path result is needed |
| A17 | The ban on naming a floor rule collides with step 7's path note (doc:235-238) | Consistency | Mostly accurate | Fact-check 23 (3/3) | for-author | — | 🟡 Fixed | Ban limited to the line; the note gets its own clause |
| A18 | Loose figures and facts: 13 combinations, 78 files, the Q-491 commit, review-file names, command D | Accuracy | Mostly accurate | Fact-check 3, 7, 13, 21, 25 | for-author | — | 🟡 Fixed | Each reworded |
| A19 | The merges command misses a conflict settled by keeping the branch's own side | Security | Medium | Security 1 | for-author | — | 🟡 Fixed | `--sparse` added, checked on d6395450; side branches named in the draft |
| A20 | "Not checked" can vanish from the final message | Security + API | Medium | Security 2, API 2 | for-author | — | 🟡 Fixed | The clause names both |
| A21 | A limit the marker does not mention reads as none (Q-490) | Security | Medium | Security 3, Fact-check 10 | for-author | — | 🟡 Fixed | Rubric rows and entry text are read too; an empty marker is said |
| A22 | REASON says "without giving a reason" when the cycle record or the `merge-gate-` heading has one | API | Inconsistent | API 1 | for-author | — | 🟡 Fixed | Two cases added; Q-462 example redone |
| A23 | A bare [3] is ambiguous with two points and does nothing at the dispatch cap | API | Inconsistent | API 3 | for-author | — | 🟡 Fixed | Two sentences added |
| A24 | Doc:100 names two of the rows Q-486's rubric defers; there are six besides the settled one, and one describes merged behaviour (also the "limit" wording in the test and draft) | Accuracy | Incorrect (doc only) | Fact-check 6 (3/3) | for-author | — | 🟡 Fixed | Rows listed with the reason each does not count; the rule now takes red and amber rows only |
| A25 | The draft counts a merged side branch, the limits list calls it unseen, and no command shows one (doc:93, :112, :217) | Accuracy + security | Stale | Fact-check 20, Security (A19) | for-author | — | 🟡 Fixed | Commands added and run in a scratch repo; none of the 26 branches has such a parent |
| A26 | The "limit" point skips `Acknowledged` rows, where standing defects are recorded; Q-485's two amber rows on approval-reading code go unnamed | Security + API | Medium / Inconsistent | Security 1, API 1 | for-author | — | 🟡 Fixed | Every status that closes a row without a fix counts; five table rows gain "limit" |
| A27 | For a docs-only `none` two instructions give two texts, and the final message drops it | Consistency + security | Mostly accurate / Low | Fact-check 22, Security 2 | for-author | — | 🟡 Fixed | It is now an open point |
| A28 | "No answer of yours asks for that" ignores Q-353 [1], which foresaw the removal (doc:278, :226) | Accuracy | Mostly accurate | Fact-check 26 (r2) | for-author | — | 🟡 Fixed | Example names Q-353; an approval that only foresaw a removal settles nothing |
| A29 | Doc:71: Q-442 was held by the review-file rule too | Accuracy | Mostly accurate | Fact-check 11 (r3) | for-author | — | 🟡 Fixed | Said so |
| A30 | Doc:185: Q-486 would read "none open; settled by you", not plain "none" | Accuracy | Mostly accurate | Fact-check 8 (r2) | for-author | — | 🟡 Fixed | Said so; combinations recounted, 14 |
| A31 | A bare [3] is not passed on by step 10, so the [3] row promises what the loop never hears | API | Inconsistent | API 2 | for-author | — | 🟡 Fixed | A fourth clause for step 10, and its test pin named |
| A32 | `--name-only` hides a kept binary file and a kept file the default branch deleted | Security | Mostly accurate | Submitted claim 1 | for-author | — | 🟡 Fixed | The draft reads the patch form; run on both cases, on d6395450 and on the 26 branches |
| A33 | "[3] is only recorded" at the dispatch cap, though step 10 also files an entry; "those three kinds only" leaves out records the floor refuses | Accuracy | Mostly accurate | Fact-check 22, 27 | for-author | — | 🟡 Fixed | Both reworded |
| A34 | The fixes for A24 to A33, C11 and C12 came after the third and last pass, so no review pass has read them | Process | Unreviewed | Orchestrator | for-author | — | 🟡 Acknowledged | Prose only, and nothing reads the draft until the follow-up unit copies it. Revisit trigger: that unit's review reads the copied text in full |

---

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | STAMP used without a hex and ancestor check | Security 6 | Low | for-author | — | 🟢 Fixed |
| C2 | Quoted owner answers in running text | Security 7 | Informational | for-author | — | 🟢 Fixed |
| C3 | `unread` has two meanings | API 7 | Minor | for-author | — | 🟢 Fixed |
| C4 | The same commit named under two points | API 8 | Minor | for-author | — | 🟢 Fixed |
| C5 | Change list misses the owner profile's Register text; nothing schedules the falsifier | API 10 | Minor | for-orchestrator-synthesis | — | 🟢 Fixed |
| C6 | `show` lacks the signature pin | API 11 | Informational | for-author | — | 🟢 Fixed |
| C7 | With no rubric, "unreviewed" always reads "not checked" | API 4 | Minor | for-author | — | 🟢 Fixed |
| C8 | A settled point is both left out and cited | Security 4, API 5 | Low / Minor | for-author | — | 🟢 Fixed |
| C9 | Scripts under `docs/working/` stay outside the unreviewed check | Security 5 | Informational | for-author | — | 🟢 Fixed |
| C10 | The examples show no "not checked", settled or [4] form | API 6 | Informational | for-author | — | 🟢 Fixed |
| C11 | REASON may quote the floor claim that the next sentence bans | API 3 | Minor | for-author | — | 🟢 Fixed |
| C12 | "The newest rubric the gate read" is unclear for an `unread` line | Fact-check, pass 3 caveat | Informational | for-author | — | 🟢 Fixed |

---

## ↩️ Considered Overrides

No prior overrides matched this diff.

---

## ✅ Confirmed Good

| Item | Verdict | Evidence | Source | Legibility-target |
|---|---|---|---|---|
| 26 merge entries since 2026-12-09, 11 of them with no real alternative on the text | ✅ Confirmed | `docs/working/research-2026-12-22-single-live-option-entries.md:10`: "26 merge entries were opened since 2026-12-09" | Fact-check 1 to 3 (3/3) | for-orchestrator-synthesis |
| The gate's own `floor` does not refuse the files Q-490 and Q-491 name | ✅ Confirmed | `docs/working/research-2026-12-22-single-live-option-entries.md:80`: "It returns "not refused" for both files" | Fact-check 15 (3/3) | for-orchestrator-synthesis |
| The gate never reads the options table, and an entry with the new line passes both checks | ✅ Confirmed | `docs/working/research-2026-12-22-single-live-option-entries.md:18`: "It never reads the options table" | Fact-check 13, 14 (3/3) | for-orchestrator-synthesis |
| The unreviewed counts in the Q-488 and Q-462 examples | ✅ Confirmed | `docs/working/research-2026-12-22-single-live-option-entries.md:281`: "42 changed lines that no review pass has read" | Fact-check 24, 25 (3/3), submitted claim 2 | for-orchestrator-synthesis |

---

## ⚠️ Unverified Findings

All findings' evidence resolved.

---

## ⏭️ Skipped Core Critics

| Critic | Reason | Signal |
|---|---|---|
| performance-reviewer | Prose only: one research document, no logic, query or dependency change | `git diff --stat` shows only `docs/working/research-2026-12-22-single-live-option-entries.md` |

---

## 🧩 Composition check

| Cluster | File / lines | Fragments | Disposition |
|---|---|---|---|
| 1 | `docs/working/research-2026-12-22-single-live-option-entries.md:95-100, 222-225` | Fact-check 6, Security 1, API 1 | same point: the "limit" rule read the wrong set of rubric rows; fixed as one rule (A24, A26) |

---

To pass review: all 🔴 items must be resolved. All 🟡 items must be either fixed or
carry a qualifying author note (a discoverable TODO or a concrete revisit trigger; see
"Qualifying author note" in `skills/code-review/references/rubric.md`). 🟢 items are optional.
