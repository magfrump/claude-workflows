Commit: 95cd814a
Fact-check runs: 1, 3, 3

# Code Review Rubric

**Scope:** `main...HEAD` (fix/questions-script-two-fixes) | **Reviewed:** 2026-12-29 | **Status: 🟡 CONDITIONAL PASS** — 3 of 3 passes run, no red in any; the last pass's three fixes (A16 to A18, all in the research doc) are not reviewed

Pass 1 (7c65e7f9, a loop pass, full branch) ran one fact-check and the security, performance and API-consistency critics. Every agent read the same context file (delivery: the diff in a shared file, since the enclosing files are over the budget). No contextual critic was triggered. Pass 2 (d19fe28c, full branch, a confirming pass) ran three fact-checks and the same three critics; its three claims routed for a verdict were left for the last pass. Pass 3 (95cd814a, full branch, the last) ran three fact-checks, the same three critics, and one check of four submitted claims, all Verified. Two of its three fact-check agents saw this rubric while checking commit messages. The fixes after it, 3d2e9e7b, change only the research doc; the drift check asked about two sentences there, and fact-check claim 12b and security 2 bear them out. One more unread change: the health check's shellcheck gate flagged `$stderr` in a failure message of `test/questions-doc.bats`, now `${stderr:-}`. The loop ends on exit condition 2, since A19 was closed without a fix.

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
| A10 | The sample of 60 past commits is not described closely enough to repeat | Docs | Mostly accurate | Pass 2 fact-check 4b | for-author | — | ✅ Fixed 9c4c62fe | — |
| A11 | "Every Markdown heading" leaves out quoted, listed and underlined ones; the usage text said "any heading" | Docs | Mostly accurate | Pass 2 fact-check 8 | for-author | — | ✅ Fixed 9c4c62fe | both say `#` heading now |
| A12 | The table of "every place" had no row for six safe places | Docs | Mostly accurate | Pass 2 fact-check 12 | for-author | — | ✅ Fixed 9c4c62fe | no unsafe place was missing |
| A13 | The readers table leaves out closed watch Q-262, and an entry answered but not archived | Docs | Mostly accurate | Pass 2 fact-check 14 | for-author | — | ✅ Fixed 9c4c62fe | the drift check asked about both; `cmd_counts`' "Undated" line and the closed part of watching.md bear them out |
| A14 | "About 120 lines" is 138 | Docs | Stale | Pass 2 fact-check 16 | for-author | — | ✅ Fixed 9c4c62fe | — |
| A15 | The usage text calls the `build go` row a go "before its build starts"; `reapprove-N-STEM` comes before a further run | Docs | Mostly accurate | Pass 2 fact-check 23; API 1 | for-author | — | ✅ Fixed 9c4c62fe | — |
| A16 | The research doc says that the reuse of an ID after `migrate` needs an old project; an agent entry misfiled today gets there, because `check` says to run `migrate` | Docs | Incorrect (high), doc only | Pass 3 fact-check 21b; security 1 | for-author | — | ✅ Fixed 3d2e9e7b | the dev cycle ranks the item by this sentence |
| A17 | "The sum wrapped to 0": the number did | Docs | Mostly accurate | Pass 3 fact-check 3b | for-author | — | ✅ Fixed 3d2e9e7b | — |
| A18 | The table of places leaves out two `printf` calls and a fixed `python3 -c` text, and some awk text is the lib's | Docs | Mostly accurate | Pass 3 fact-check 12b | for-author | — | ✅ Fixed 3d2e9e7b | all safe |
| A19 | Commit e13c114d says that two comments were corrected; it was three | Docs | Mostly accurate | Pass 3 fact-check 34 | for-author | — | Won't-Fix | a commit message; 3d2e9e7b's message corrects it |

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
| C9 | After `migrate`, `next-id` can give the ID of an agent entry moved to `roadmap-from-questions.md` | Pass 2 security 1 | Low | for-orchestrator-synthesis | — | Deferred (item 4 for the dev cycle in the research doc; same on main, and the brief names three files) |
| C10 | A `QUESTIONS_WATCHING` file in a directory that cannot be searched reads as absent | Pass 2 security 2 | Informational | for-author | — | Won't-Fix |
| C11 | Two refusals list every file where `counts` names one | Pass 2 API 2 | Informational | for-author | — | Won't-Fix (grep's own line names the file) |
| C12 | `###Q-041 · slug`, with no blank, is seen by neither `next-id`, `check` nor `open` | Pass 3 security 2; fact-check escalation | Informational | for-author | — | Deferred (with item 3 for the dev cycle: `check` is the larger half) |
| C13 | The rerun that watch Q-498 asks for when it fires takes its columns from the old `counts` rows | Pass 3 API 1 | Informational | for-orchestrator-synthesis | — | Fixed 3d2e9e7b (a sentence in the handover) |
| C14 | `migrate` exits 1 with no message when an entry's route is not a known one | Pass 3 submitted-claims check | Informational | for-orchestrator-synthesis | — | Deferred (older than this branch; in the marker for the dev cycle) |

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

| Item | Verdict | Evidence | Source | Legibility-target |
|---|---|---|---|---|
| `next-id` runs no command and raises no arithmetic error on a malformed heading | ✅ Confirmed | `scripts/questions.sh:661`: "grep -ahoE '^ {0,3}#+[[:blank:]]+Q-[0-9]+'"; 17 heading shapes and 294 matrix runs, 0 hits, 24 hits on the old script (submitted claim 36, executed) | Security; fact-check | for-orchestrator-synthesis |
| No command of the script runs a payload in an entry's ID, slug, route, date, status or body | ✅ Confirmed | 2,058 runs over seven commands, 0 hits (claim 37, executed; many `counts` runs stop at the validation, and that part rests on reading) | Security; fact-check | for-orchestrator-synthesis |
| `next-id` gives no ID when a file cannot be read or grep, sed, sort or tail fails | ✅ Confirmed | `scripts/questions.sh:662`: "die "cannot read one of ${files[*]}; no ID given""; claim 38, executed; a grep that fails with status 1 reads as "no heading" | Security; fact-check | for-orchestrator-synthesis |
| An ordinary file gives the same ID as before | ✅ Confirmed | 60 past commits, 0 differences in each of three runs; 150 random well-formed file sets, 0 differences (fact-check 4, executed) | Fact-check | for-orchestrator-synthesis |
| The new row splits `real choice` and no other line changes | ✅ Confirmed | 29/26/17 becomes 8/5/4 and 21/21/13 for December (fact-check 5, executed) | Fact-check; API | for-orchestrator-synthesis |
| A reader of watch Q-498's new wording counts right | ✅ Confirmed | N is 41 for December by the new wording and by the old hand count (fact-check 18; replicate r3 ran it) | Fact-check | for-orchestrator-synthesis |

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
| 1 | `scripts/questions.sh` `cmd_next_id` and its comment | A1, A9, C1, C4, C7 to C12 | distinct defects: each states its own cause and fix |
