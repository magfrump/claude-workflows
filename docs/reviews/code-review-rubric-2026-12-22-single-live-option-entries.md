Commit: b16bad91
Fact-check runs: 1, 3

# Code Review Rubric

**Scope:** `48f27327...HEAD` (research/single-live-option-entries) | **Reviewed:** 2026-12-22 | **Status: 🟡 CONDITIONAL PASS** — pass 2 of at most 3; all rows fixed, pass 2's fixes not yet reviewed

Pass 1 (a4b6d300, a loop pass) ran one fact-check, the security critic and the API-consistency critic. Pass 2 (b16bad91, full branch) ran three fact-checks and the same two critics; it found A6, A9 and A10 only partly fixed, and A19 to A21 finish them. "Doc" is `docs/working/research-2026-12-22-single-live-option-entries.md`; line numbers for A1 to A15 are those at a4b6d300, for later rows those at b16bad91.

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

---

## ↩️ Considered Overrides

No prior overrides matched this diff.

---

## ✅ Confirmed Good

Left to the final pass.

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

No multi-source co-located clusters qualified.

---

To pass review: all 🔴 items must be resolved. All 🟡 items must be either fixed or
carry a qualifying author note (a discoverable TODO or a concrete revisit trigger; see
"Qualifying author note" in `skills/code-review/references/rubric.md`). 🟢 items are optional.
