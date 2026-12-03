Commit: 3141f434
Loop-pass short-circuit: used at 79585a77

# Code Review Rubric

**Scope:** fix/check-answer-callers; pass 1 6064a14b...6df98930 (loop pass, full branch: no earlier rubric); pass 2 6df98930..79585a77 (loop pass, delta); pass 3 79585a77..3141f434 (loop pass, delta) | **Reviewed:** 2026-12-02 | **Status: 🟡 PASSES WITH ITEMS** — 1 red and 8 amber, all fixed (pass 3 confirmed the red's fix; the last amber is fixed in the commit after 3141f434)

Fact-check runs: 1, 1, 1

Pass 1 ran fact-check k=1 (opus) and the security, performance and api-consistency critics (opus). No contextual critic was selected: the tests change with the code, 8 files and under 500 lines, and no module, public API or data model is restructured. Review reports were returned to the orchestrator, not written to the repo (the build loop's rule); their summaries are in the research doc's review record.

Pass 2 (loop pass, delta 6df98930..79585a77) ran fact-check k=1 (opus): 17 claims, 2 Incorrect (one behavioural: R1), 3 Mostly accurate, 1 Unverifiable. The behavioural red short-circuited the pass (first-red rule, once per loop): the critics were skipped and run on pass 3.

Pass 3 (loop pass, delta 79585a77..3141f434) ran fact-check k=1 (12 claims: 0 Incorrect, 1 Mostly accurate, 1 Unverifiable; it executed the loop on runs up to 1000 `=` and the board.bats case with one substitution pass, red) and the security, performance and api-consistency critics (they also read a58de9ce, which pass 2's critics skipped). No red; one amber (A8).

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
| A8 | The guide said answer-file "would read [the reason] as a header"; the guide and code elsewhere say "possible header" (it ends the project above and ignores the answers below) (`guides/cross-project-board.md:36`) | Docs/API | Minor / Mostly accurate | api-consistency-reviewer + Fact-check pass 3 | for-author | — | ✅ Fixed | the commit after 3141f434 rewords it, names the dropped `skip ` prefix, says "the board" (the page shows it too) and points to Answering from a file |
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
| C8 | Two speed-up figures (about 4x in comments, 5x in the commit and doc) | fact-check, performance-reviewer | Informational | for-author | — | ✅ Fixed in a58de9ce (comments say about 5x) |
| C9 | Whole-board timings in the research doc are the author's scratch runs | Fact-check (Unverifiable) | Informational | for-author | — | 🟢 Open (labelled as scratch runs) |
| C11 | The feedback and weekly lines carry the checkout's and harness repo's paths; a path holding `==` makes answer-file end that project's answers before its entries (executed; fails closed with IGNORED lines and exit 1; already on main, not from this branch) | security-reviewer pass 3 | Low | for-author | — | Deferred: outside this brief's change; filed in the research doc's "For the dev cycle" (apply the same no-`==` rewrite to those lines) |
| C10 | The review record's pass-1 counts cannot be checked from the repo (reports were returned to the loop, not committed) | Fact-check pass 2 (Unverifiable) | Informational | for-author | — | 🟢 Open (the build loop's rule keeps reports out of the repo) |

---

## ⏭️ Skipped Core Critics

Pass 2: security-reviewer, performance-reviewer, api-consistency-reviewer: loop-pass short-circuit (behavioral red confirmed at fact-check, R1). They ran on pass 3.

---

## ↩️ Considered Overrides

Rows 92-97 of `docs/reviews/override-log.md` (branch `fix/board-answer-paste-on-early-stop`, 2026-11-25) touch `scripts/lib/board-answer.sh` but cite lines outside this diff's hunks (the post-write marker path, `project_line`, a commit-message label); none was re-flagged and none bears on the answer_word change. No other prior overrides matched this diff.

---

## ✅ Confirmed Good

| Item | Verdict | Evidence | Source | Legibility-target |
|---|---|---|---|---|
| The new cases tell base from HEAD | ✅ Confirmed | executed: on 6064a14b's code the conflicted-entry, unclosed-fence and answer_word cases fail and the landings case counts 2 builds, not 1; on HEAD all pass (board.bats 73/73, dev-cycle-landings.bats 13/13) | Fact-check (executed) | for-orchestrator-synthesis |
| A failed warm-up leaves no partial index | ✅ Confirmed | `scripts/lib/dev-cycle-read.sh:1310` — "ANS_FOR=\"$MAIN_SHA\"" is the function's last line; landings case counts 3 builds with rows open under `set -euo pipefail` | Fact-check (executed) | for-orchestrator-synthesis |
