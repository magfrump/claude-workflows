Commit: bf58c7e4
Loop-pass short-circuit: used at 79585a77

# Code Review Rubric

**Scope:** fix/check-answer-callers; pass 1 6064a14b...6df98930 (loop pass, full branch: no earlier rubric); pass 2 6df98930..79585a77 (loop pass, delta); pass 3 79585a77..3141f434 (loop pass, delta); pass 4 6064a14b...00dc3320 (final confirming pass, full branch, not clean); pass 5 6064a14b...3ac3b17b (final confirming pass, full branch, not clean); pass 6 6064a14b...bf58c7e4 (final confirming pass, full branch, not clean; cap decision: escalate) | **Reviewed:** 2026-12-02 | **Status: 🟡 PASSES WITH ITEMS** — 1 red and 19 amber, all fixed (pass 3 confirmed the red's fix; A9-A15 fixed in 3ac3b17b, A16-A17 in 86323359, A18-A19 from pass 6 in the commit after bf58c7e4, not re-reviewed). Loop not closed: escalate (below)

Fact-check runs: 1, 1, 1, 3, 3, 3

Pass 1 ran fact-check k=1 (opus) and the security, performance and api-consistency critics (opus). No contextual critic was selected: the tests change with the code, 8 files and under 500 lines, and no module, public API or data model is restructured. Review reports were returned to the orchestrator, not written to the repo (the build loop's rule); their summaries are in the research doc's review record.

Pass 2 (loop pass, delta 6df98930..79585a77) ran fact-check k=1 (opus): 17 claims, 2 Incorrect (one behavioural: R1), 3 Mostly accurate, 1 Unverifiable. The behavioural red short-circuited the pass (first-red rule, once per loop): the critics were skipped and run on pass 3.

Pass 3 (loop pass, delta 79585a77..3141f434) ran fact-check k=1 (12 claims: 0 Incorrect, 1 Mostly accurate, 1 Unverifiable; it executed the loop on runs up to 1000 `=` and the board.bats case with one substitution pass, red) and the security, performance and api-consistency critics (they also read a58de9ce, which pass 2's critics skipped). No red; one amber (A8).

Pass 4 (meant as the final confirming pass: full branch 6064a14b...00dc3320, no `--loop-pass`) ran fact-check k=3 opus, merged most-severe-wins (45, 40 and 52 claims; 0 Incorrect in every replicate; 1 Stale, the rest Mostly accurate wording, each replicate re-running both suites and the new cases on the base code) and the security, performance and api-consistency critics (opus). No red; seven amber (A9-A15), so the pass is not clean and a new final pass follows the fixes.

Pass 5 (final confirming pass: full branch 6064a14b...3ac3b17b, no `--loop-pass`) ran fact-check k=3 opus, merged (34, 38 and 33 claims; 0 Incorrect, 0 Stale; each replicate re-ran both suites and the new cases on base code; one also ran build-loop-check.bats, 93/93) and the security, performance and api-consistency critics. No red; two amber (A16-A17), so not clean.

Pass 6 (final confirming pass: full branch 6064a14b...bf58c7e4, no `--loop-pass`) ran fact-check k=3 opus, merged (30, 42 and 40 claims; 0 Incorrect; 1 Stale, about 6 Mostly accurate, all wording; each replicate re-ran both suites and the new cases on base code, two also build-loop-check.bats 93/93). No red; two amber (A18-A19). The core critics were not run (see the cap decision).

**Cap decision: escalate.** The review-fix loop's hard cap is 3 iterations (`workflows/review-fix-loop.md`). Passes 4, 5 and 6 ran past it without the written escalate/split/abandon decision the cap requires; each was meant as the final confirming pass and each found only wording ambers in text the previous fix had added, never code. Convergence diagnosis: k=3 full-branch fact-checking keeps sampling new wording nits in the guide, rubric and record, so no pass comes back with zero ambers. The branch has no separable part to split, so the default is escalate: the pass-6 wording is fixed in the commit after bf58c7e4 without another review, and the build loop ends `handoff: blocked` with the merge question for the owner.

---

## 🔴 Must Fix

| # | Finding | Domain | Severity | Source | Location | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|---|---|
| R1 | `${r//==/= =}` leaves `= ==` from `===`, so a refused answers-file name with three or more `=` still ended answer-file's reading of the project below its reason line (executed: `0 written`) | Behaviour | Incorrect (high) | Fact-check pass 2 | `scripts/lib/board-collect.sh:217` | for-author | — | ✅ Fixed in ca5ae56b (repeat until no `==`; case uses `===`, red with one pass) |

---

## 🟡 Must Address

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | The footer's and runs.log's open count now includes entries whose answer cannot be read (ANSWERED ones too); the guide's footer line did not say so (`guides/cross-project-board.md:57`) | API | Minor | api-consistency-reviewer | for-author | — | ✅ Fixed | a58de9ce adds the clause to the footer sentence |
| A2 | The guide's catalogue of UNREADABLE lines dropped `UNREADABLE Q-NNN (check_answer: …)` (`guides/cross-project-board.md:38`) | API | Minor | api-consistency-reviewer | for-author | — | ✅ Fixed | a58de9ce restores it, pointing to the entry paragraph |
| A3 | FP-208's "a file whose name held from" is too broad: the old glob fired only on the entry's own ID then " from " (`docs/failure-patterns.md:350`) | Docs | Mostly accurate | Fact-check | for-author | — | ✅ Fixed | a58de9ce rewords the symptom |
| A4 | The guide's list of skip causes reads as complete; any check_answer skip lists this way (`guides/cross-project-board.md:36`) | Docs | Mostly accurate | Fact-check | for-author | — | ✅ Fixed | a58de9ce makes them examples |
| A5 | The test comment said only Q-001 reads the unreadable file; Q-003 does too, and the listing glob spanned its lines (`test/scripts/board.bats:367`) | Tests | Incorrect (comment) | Fact-check pass 2 | for-author | — | ✅ Fixed | ca5ae56b names Q-003 and anchors the Q-003 reason line directly above Q-002 |
| A6 | "the same reason": the listing's reason now has `=` runs broken up while `board.sh answer` prints the original (`guides/cross-project-board.md:36`) | Docs | Mostly accurate | Fact-check pass 2 | for-author | — | ✅ Fixed | ca5ae56b says so |
| A8 | The guide said answer-file "would read [the reason] as a header"; the guide and code elsewhere say "possible header" (it ends the project above and ignores the answers below) (`guides/cross-project-board.md:36`) | Docs/API | Minor / Mostly accurate | api-consistency-reviewer + Fact-check pass 3 | for-author | — | ✅ Fixed | the commit after 3141f434 rewords it, names the dropped `skip ` prefix, says "the board" (the page shows it too) and points to Answering from a file (a section name A10 later corrected) |
| A9 | Confirmed Good said board.bats 73/73; it is 74/74 at HEAD (the `===` case came later) | Docs | Stale | Fact-check pass 4 (2 of 3) | for-orchestrator-synthesis | — | ✅ Fixed | the row now says 74/74 |
| A10 | Guide :36 pointed to "Answering from a file", a section that does not exist | Docs/API | Minor / Mostly accurate | api-consistency-reviewer + Fact-check pass 4 (2 of 3) | for-author | — | ✅ Fixed | now `see "Answering several at once"` |
| A11 | Guide :36 sends the user to `answer`'s refusal, but its "prints instead when" list named neither an answers-file answer nor an unreadable answer | API | Minor | api-consistency-reviewer | for-author | — | ✅ Fixed | one bullet added to the list |
| A12 | `board-collect.sh` comment "refuses it with the same reason": answer's text drops `skip ` and keeps `==` | Docs | Mostly accurate | Fact-check pass 4 (3 of 3) | for-author | — | ✅ Fixed | reworded; commit 4211e68c's message keeps the old wording (immutable history, only commits are added) |
| A13 | Warm-up comments "prints its own skip" hold only if the retry fails too; "about 5x" replicated at 3.9-4.8x (`board-collect.sh`, `rubric-check.sh`) | Docs | Mostly accurate | Fact-check pass 4 (2 of 3) | for-author | — | ✅ Fixed | "if that fails too" and "about 4-5x"; commits bdb010ee and a58de9ce keep "about 5x" (immutable history) |
| A14 | Research doc: "the listing stopped at that entry" (no entry listed at all on base); "skips any line starting UNREADABLE" twice without the `==` exception | Docs | Mostly accurate | Fact-check pass 4 (3 of 3) | for-author | — | ✅ Fixed | reworded; commit 4211e68c's "ended … at the first entry" kept (immutable history) |
| A15 | Research doc timings: 5.4x and 45-56 ms are load-dependent scratch runs (replicates 3.9-4.8x, 32-40 ms); the warm call also reads questions.md | Docs | Mostly accurate | Fact-check pass 4 (2 of 3) | for-author | — | ✅ Fixed | the replicated range and the full read list added |
| A16 | Guide :103's new refusal bullet said answer refuses an entry "already answered in an owner's answers file"; a line the cycle reads as prose does not refuse (the board records the option), and answer's text keeps any `==` | Docs/API | Mostly accurate | Fact-check pass 5 (3 of 3) | for-author | — | ✅ Fixed | "with an option", the prose case and its bare-line exception (the G4 case), and "with any `==` as the file has it" |
| A17 | Rubric and record wording: A8's status named the superseded pointer, A10 cited a precedent at guide :90 that is not there, C12's 255-byte cap holds for checkouts not git trees, the record's immutable-commit list left out a58de9ce | Docs | Mostly accurate | Fact-check pass 5 (1-2 of 3) | for-orchestrator-synthesis | — | ✅ Fixed | each reworded |
| A18 | Rubric bookkeeping: C8 still said the comments say "about 5x" (now about 4-5x, A13); C12's 1.1 s at 65,536 is load-dependent (replicates 1.6-5.3 s); of override rows 92-97 only three cite board-answer.sh | Docs | Stale / Mostly accurate | Fact-check pass 6 (1-2 of 3) | for-orchestrator-synthesis | — | ✅ Fixed, not re-reviewed (cap decision: escalate) | reworded |
| A19 | Wording: research doc's warm-call cost ceiling (30-56 ms; replicates 55-65 ms under load); guide :67 said the page footer repeats the Columns rule, but `board-html.py`'s RULE lacks the new clause; guide :103 "with any `==` as the file has it" (it is the file's name); board-collect.sh's header list of lib functions left out answers_index | Docs | Mostly accurate | Fact-check pass 6 (1-3 of 3) | for-author | — | ✅ Fixed, not re-reviewed (cap decision: escalate) | "30-65 ms, rising with load"; "without the unreadable-entry clause"; "in a file name as check_answer prints it"; answers_index added |
| A7 | Research doc bypass family 4: "any line holding ==" too broad (a `Q-` line only prints IGNORED), and the fix claim failed for `===` | Docs | Incorrect / Mostly accurate | Fact-check pass 2 | for-author | — | ✅ Fixed | ca5ae56b rewords it with the loop fix |

---

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | A skip reason holding `==` (a refused answers-file name such as `answers-a==b.txt`) now sits between entries, and answer-file's reader takes a line holding `==` for a possible header, ignoring the answers below it (fails closed; `board-collect.sh` reason line, `board-answer-file.sh:107`) | security-reviewer (executed probe) | Informational | for-author | — | ✅ Fixed in a58de9ce for `==`, completed for longer runs in ca5ae56b (R1) |
| C2 | The collector's warm-up ran for every project, also one with no owner entry (35-250 ms wasted) (`board-collect.sh:195-199`) | performance-reviewer | Low | for-author | — | ✅ Fixed in a58de9ce (lazy, at the first owner entry) |
| C3 | A warm check_answer still re-lists and re-parses both questions files (archive 1.38 MB, about 45-56 ms per call) | performance-reviewer | Low | for-author | — | Deferred: out of this brief (check_answer is unit A's / unchanged here); recorded in the research doc's "For the dev cycle" with its baseline |
| C4 | The digest's per-landing `$(rubric_lines)` builds the index once per landing that cites a Q-ID (still better than per Q-ID) | performance-reviewer | Informational | for-orchestrator-synthesis | — | Deferred: revisit if digest landings citing Q-IDs grow; noted in "For the dev cycle" |
| C5 | The page's answers template lists a skipped entry with no reason line beside it (`board-html.py` `template()`; answer-file still refuses it) | api-consistency-reviewer | Informational | for-author | — | Deferred: `board-html.py` is outside this brief; noted in "For the dev cycle" |
| C6 | The records header tied the reason's meaning to its position | api-consistency-reviewer | Informational | for-author | — | ✅ Fixed in a58de9ce (tied to its text) |
| C7 | Raw answers-file names (C0 bytes) print in terminal skip text, now once per entry (pre-existing; a hostile name is out of scope, constraint S1) | security-reviewer | Informational | for-author | — | Deferred: pre-existing in `entry_why`; noted in "For the dev cycle" |
| C8 | Two speed-up figures (about 4x in comments, 5x in the commit and doc) | fact-check, performance-reviewer | Informational | for-author | — | ✅ Fixed in a58de9ce (comments then said about 5x; about 4-5x since 3ac3b17b, A13) |
| C9 | Whole-board timings in the research doc are the author's scratch runs | Fact-check (Unverifiable) | Informational | for-author | — | 🟢 Open (labelled as scratch runs) |
| C11 | The feedback and weekly lines carry the checkout's and harness repo's paths; a path holding `==` makes answer-file end that project's answers before its entries (executed; fails closed with IGNORED lines and exit 1; already on main, not from this branch) | security-reviewer pass 3 | Low | for-author | — | Deferred: outside this brief's change; filed in the research doc's "For the dev cycle" (apply the same no-`==` rewrite to those lines) |
| C12 | The warm-up builds the index (about 124 ms) even when every cited Q-ID would skip before needing it; per-entry retries when the build itself fails; the `==` loop is quadratic in bash for very long `=` runs (measured: about 1-5 s at 65,536, load-dependent) | performance-reviewer pass 4 | Informational | for-author | — | Open: cold or error paths; a name committed from a filesystem checkout is at most 255 bytes (a git tree can hold longer), and a hostile name is out of scope (S1) |
| C13 | `answers_index` does not test every step (its here-string reads) and runs with errexit off, so an untested failure could cache a partial index (pre-existing; the warm-ups do not widen it) | security-reviewer pass 4 | Informational | for-author | — | Deferred: `answers_index` is outside this brief; noted in "For the dev cycle" |
| C14 | answer()'s comment called answer_word "the lib's one reader" of the suffix while the message still takes the path with `${r#* from }` | api-consistency-reviewer pass 4 | Informational | for-author | — | ✅ Fixed (answer_word "decides" it) |
| C15 | A project whose only unreadable entries are `you: walkthrough` or `you: fyi` now lands by its routes (Playable, Active or Parked), not in Waiting on you as a stopped read did | api-consistency-reviewer pass 5 | Informational | for-author | — | ✅ Fixed (the guide's Columns rule says an unreadable entry counts by its route) |
| C16 | Guide :36 "and the reason on the line under it" read as two lines; the reason is inside the one `UNREADABLE` line | api-consistency-reviewer pass 5 | Informational | for-author | — | ✅ Fixed (`UNREADABLE Q-NNN (check_answer: REASON)`) |
| C10 | The review record's pass-1 counts cannot be checked from the repo (reports were returned to the loop, not committed) | Fact-check pass 2 (Unverifiable) | Informational | for-author | — | 🟢 Open (the build loop's rule keeps reports out of the repo) |

---

## ⏭️ Skipped Core Critics

Pass 6: security-reviewer, performance-reviewer, api-consistency-reviewer: not run, the cap-exceeded gate (cap decision: escalate). Pass 5's critics reviewed 3ac3b17b; since then only wording changed (86323359, bf58c7e4 and the commit after it touch docs, the guide and one header comment).

Pass 2: security-reviewer, performance-reviewer, api-consistency-reviewer: loop-pass short-circuit (behavioral red confirmed at fact-check, R1). They ran on pass 3.

---

## ↩️ Considered Overrides

Rows 92-97 of `docs/reviews/override-log.md` (branch `fix/board-answer-paste-on-early-stop`, 2026-11-25; three of them cite `scripts/lib/board-answer.sh`, the others a guide index, `dev-cycle-read.sh:145` and an old rubric) cite lines outside this diff's hunks (the post-write marker path, `project_line`, a commit-message label); none was re-flagged and none bears on the answer_word change. No other prior overrides matched this diff.

---

## ✅ Confirmed Good

| Item | Verdict | Evidence | Source | Legibility-target |
|---|---|---|---|---|
| The new cases tell base from HEAD | ✅ Confirmed | executed: on 6064a14b's code the conflicted-entry, unclosed-fence and answer_word cases fail and the landings case counts 2 builds, not 1; on HEAD all pass (board.bats 74/74, dev-cycle-landings.bats 13/13, re-run by each pass-4 replicate) | Fact-check (executed) | for-orchestrator-synthesis |
| A failed warm-up leaves no partial index | ✅ Confirmed | `scripts/lib/dev-cycle-read.sh:1310` — "ANS_FOR=\"$MAIN_SHA\"" is the function's last line; landings case counts 3 builds with rows open under `set -euo pipefail` | Fact-check (executed) | for-orchestrator-synthesis |
