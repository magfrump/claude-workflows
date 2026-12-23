Commit: 9e19b98e
Loop closed at 9e19b98e
Fact-check runs: 7

# Code Review Rubric

**Scope:** fix/refused-range-line-conflict. Pass 3, the confirming pass (iteration 3 of 3): `git diff main...HEAD` at 9e19b98e (full branch, k=3; one shared context file) | **Reviewed:** 2026-12-22 | **Status: 🟡 CONDITIONAL PASS** — 0 red; every amber is Fixed or Acknowledged with a revisit trigger; the confirming pass found text to correct and no code to change

Pass 1 (a6df247a, `--loop-pass`, k=1): 27 claims: 16 Verified, 9 Mostly accurate, 1 Stale, 0 Incorrect, 1 Unverifiable; security, performance, API-consistency and tech-debt, all in parallel. Its reports are the `-p1-` files.

Pass 2 (dc0a1cb9, meant as the confirming pass): three fact-checks (35 merged claims: 21 Verified, 10 Mostly accurate, 1 Stale, 1 Incorrect, 2 Unverifiable; the Incorrect is a sentence in this loop's research doc, so amber), then the same four critics. It found a regression from pass 1's fix (A9), so it does not close the loop. Its reports are the `-p2-` files. The two claims its security critic routed were checked in pass 3 as submitted claims (both Verified).

Pass 3 (9e19b98e): three fact-checks (27 merged claims: 23 Verified, 2 Mostly accurate, 1 Stale, 0 Incorrect, 1 Unverifiable), then the same four critics: no Must Fix, no new amber from a critic. The commit after it changes comments, usage text, the skill, a guide and docs only (A16 to A18, C10, C17 to C19). Stage 2.5 ran no further agent: each claim the security critic routed already has an executed verdict in this pass (merged claims 5, 19, 20, 27, or its own run of tests t20, t23 and t24). Architecture review was not selected in any pass: the change is inside one function and its helpers.

---

## 🔴 Must Fix

None.

---

## 🟡 Must Address

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | Row 26 read a questions file it could not read at the line's commit (a fence left open and repaired since, a heading there twice) as "the entry was not there", so the owner's `[2]` was dropped and `keep` printed (`entry_at`, `scripts/lib/dev-cycle-read.sh`) | Security | Medium | security 1 (executed); tech-debt 1 (executed) | for-author | — | ✅ Fixed f9f80d5f | `entry_at` returns 2 for "cannot be told"; row 26 refuses on it and says so. A plain range against an answered entry gets the same (row 19). Four bats cases |
| A2 | A line that only looks like a range (`Q-1...2: [2]`, en dash, hyphen, a blank before the colon) leaves a recorded `[1]` standing in silence; row 25 names it for open entries alone. Same on main | Security | Medium | security 2 (executed) | for-author | — | 🟡 Acknowledged | The brief puts new range shapes out of scope. The contract's known limits now say it, and the research doc hands the dev cycle a roadmap candidate. Revisit trigger: an answers file on main holds such a line whose numbers span an answered entry |
| A3 | `docs/working/research-2026-12-15-git-exec-state-answer-filter.md:117` still gives the old reading | Docs | Stale | fact-check 6 | for-author | — | ✅ Fixed f9f80d5f | A dated note in the bullet |
| A4 | The skill's sentence said a refused range with the same option or none "leaves the recorded answer standing": false for an entry closed from that line (row 20) or beside another file line (row 17) | Docs | Mostly accurate | fact-check 18; tech-debt 2 | for-author | — | ✅ Fixed f9f80d5f | Shortened: it counts as prose; row 26 has the cases |
| A5 | The usage text's "outside them" included the on-main limit, where the answer stands (`scripts/dev-cycle.sh`) | Docs | Mostly accurate | fact-check 11; tech-debt 2 | for-author | — | ✅ Fixed f9f80d5f | Names the four causes and points to row 26 |
| A6 | The contract's Terms gave K as `answers_index`'s COMMIT only | Docs | Mostly accurate | fact-check 13 | for-author | — | ✅ Fixed f9f80d5f | — |
| A7 | The note in `docs/working/research-2026-12-15-answers-file-range-line.md` left out the reach condition | Docs | Mostly accurate | fact-check 5 | for-author | — | ✅ Fixed f9f80d5f | — |
| A8 | The new case's title said the same option "changes nothing", against its own last assertion | Tests | Mostly accurate | fact-check 19 | for-author | — | ✅ Fixed f9f80d5f | "counts as prose" |
| A9 | Pass 1's fix let a plain range line back a recorded answer when a questions file at the line's commit cannot be read: a cited close whose line the owner deleted went from main's `skip` to `keep` (`scripts/lib/dev-cycle-read.sh:1649`) | Security | Medium | security pass 2 #1 (executed); fact-check 9, 35; tech-debt pass 2 #1; api-consistency pass 2 F2 | for-author | — | ✅ Fixed 94db2729 | Such a line can now only refuse. Bats case for the cited close and for an answer in prose. f9f80d5f's message says both kinds of line refuse; that holds for another option only |
| A10 | `entry_at` answered "known not to be there" for a questions file, or a directory above it, that was a symlink at the line's commit, so a `[2]` was dropped in silence (as on main) | Security | Medium | security pass 2 #2 (executed); fact-check 29; tech-debt pass 2 #4 | for-author | — | ✅ Fixed 94db2729 | Reuses `main_entry`. Both shapes are in the bats loop |
| A11 | The research doc said an open rubric row refuses a self-merge; the check is advisory | Docs | Incorrect (doc-only) | fact-check 11 (three replicates); security pass 2 #3 | for-author | — | ✅ Fixed 94db2729 | — |
| A12 | One cause, an unreadable questions file at the line's commit, was reported three ways, and row 24's reason was false | API | Inconsistent | api-consistency pass 2 F1; fact-check 24; security pass 2 #4; tech-debt pass 2 #3 | for-author | — | ✅ Fixed 94db2729 | Row 26's words for an answered entry, and row 24 names the unreadable file |
| A13 | The range-line design doc's Presence row left out the plain-line case | Docs | Stale | fact-check 6 (one replicate); api-consistency pass 2 F4 | for-author | — | ✅ Fixed 94db2729 | In the dated note |
| A14 | Imprecise contract text: Terms on row 26's condition, and what clears its skip | Docs | Mostly accurate | fact-check 21, 28; tech-debt pass 2 #2 | for-author | — | ✅ Fixed 94db2729 | Terms now points to the row instead of restating it |
| A15 | The research doc: which skips are reworded, the digest's section 6b, which callers have a test; and the override log's pointer for C6 | Docs | Mostly accurate | fact-check 4, 8, 12, 13 | for-author | — | ✅ Fixed 94db2729 | — |
| A16 | The override-log row on `git ls-tree` cost gave dc0a1cb9's count; 94db2729 made it up to two per entry a range line misses, in any repo | Docs | Stale | fact-check pass 3 #3 (three replicates); performance pass 3 #1 | for-author | — | ✅ Fixed (the commit that writes pass 3 here) | — |
| A17 | Known limits of row 26: "unless it is the recorded option alone" is false for row 17 beside another file line | Docs | Mostly accurate | fact-check pass 3 #18 | for-author | — | ✅ Fixed (the commit that writes pass 3 here) | — |
| A18 | The skill's "the owner clears it by correcting or removing that line" sends the owner to edits that can leave a skip | Docs | Mostly accurate | fact-check pass 3 #22 | for-author | — | ✅ Fixed (the commit that writes pass 3 here) | The sentence now says what ends the skip |

---

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | Four imprecise lines in this loop's research doc: where an undated line's option was lost, "only turns keep into skip" (it also rewords a skip), the list of changed docs, the line count | fact-check 7a, 7b, 7g, 7k | Mostly accurate (the loop's own record) | for-author | — | ✅ Fixed f9f80d5f |
| C2 | The timing figures were not re-run (machine load) | fact-check 7i | Unverifiable | for-orchestrator-synthesis | — | ✅ Fixed f9f80d5f: the performance critic counted git processes instead, identical on old and new code for open entries |
| C3 | Terms defined HINT for a bare line only | api-consistency 1 | Minor | for-author | — | ✅ Fixed f9f80d5f |
| C4 | The known limits did not say which edit clears row 26, nor that a line of the entry's own does not | api-consistency 2 | Minor | for-author | — | ✅ Fixed f9f80d5f, in the comment; the printed line names no remedy, as rows 17 to 19 |
| C5 | Row 26 dates the same refused line again for each entry it contradicts, about 60 ms a pair | performance 1 | Informational | for-orchestrator-synthesis | — | Won't-Fix (override log) |
| C6 | A range line's `[1], except Q-1: [2]` and its `[4]` leave a recorded `[1]` standing | security 3 | Informational | for-orchestrator-synthesis | 2026-10-13 `option()` row | Won't-Fix (override log); the known limits now name both |
| C7 | An entry filed and answered in an unlanded worktree while the owner writes a range over its number on main keeps its answer | security 4 | Informational | for-orchestrator-synthesis | — | Won't-Fix (override log) |
| C8 | `check_answer` grows by one special case per line shape (116 lines; its contract comment 187) | tech-debt 3 | advisory | for-orchestrator-synthesis | — | Deferred (override log) |
| C9 | HINT has two meanings; nothing at the clearing line said why it is cleared | tech-debt 4 | advisory | for-author | — | ✅ Fixed f9f80d5f: a comment there |
| C10 | Up to two more `git ls-tree` per entry a range line does not reach | performance pass 2 #2 | Informational | for-orchestrator-synthesis | — | Won't-Fix (override log) |
| C11 | Old research docs restate the rules and are patched by notes | tech-debt pass 2 #5 | advisory | for-orchestrator-synthesis | — | Won't-Fix (override log) |
| C12 | `Q-1..2: drop it`, `2 please` or an indented range line leaves a recorded `[1]` standing, as on main | security pass 2 #5 (executed) | Informational | for-orchestrator-synthesis | — | Won't-Fix (override log); in the research doc's roadmap candidate |
| C13 | The skill's "such a refused range line" also covered a line that is no line for the entry | api-consistency pass 2 F3 | Minor | for-author | — | ✅ Fixed 94db2729 |
| C14 | The skip names no remedy, and the one row 24 teaches does not clear it | api-consistency pass 2 F5 | Informational | for-author | — | ✅ Fixed 94db2729: the skill sentence says how the owner clears it |
| C15 | Several stale refused lines multiply with the entries they span | performance pass 2 #1 | Low | for-orchestrator-synthesis | — | Won't-Fix (override log, with C5); the research doc's timing section says it |
| C16 | The timing figures: one replicate saw 0.05 s more user time, two saw none | fact-check 15, 16 | Unverifiable | for-orchestrator-synthesis | — | Won't-Fix: git process counts are identical on this repo's data (performance pass 2) |
| C17 | The usage text and the skill left out the plain range line row 26 refuses | api-consistency pass 3 F1 | Minor | for-author | — | ✅ Fixed (the commit that writes pass 3 here) |
| C18 | The board guide and the Callers table missed one way the board's check after writing refuses | api-consistency pass 3 F2 | Informational | for-author | — | ✅ Fixed (the commit that writes pass 3 here) |
| C19 | A questions file missing from main at the line's commit counts as "not there", so a range `[2]` written then stays silent, as on main | security pass 3 #1 (executed) | Informational | for-orchestrator-synthesis | — | ✅ Fixed (the commit that writes pass 3 here): named in the known limits; the rule itself stays |
| C20 | `entry_at` points `main_entry` at another commit by setting `MAIN_SHA` in a subshell | tech-debt pass 3 #1 | advisory | for-author | — | Won't-Fix (override log) |
| C21 | One bats case holds every row 26 scenario | tech-debt pass 3 #2 | advisory | for-author | — | Deferred (override log) |

---

## ↩️ Considered Overrides

| Override (PR ref / Date) | Prior finding | Original → Override | Reason | This run's treatment |
|---|---|---|---|---|
| `feat/git-exec-state-answer-filter` / 2026-12-15 (rubric A32) | A refused range line `[2]` does not refuse beside a recorded `[1]` | 🟡 → Acknowledged | "the fix is then in the reader" | This branch is that fix |
| `feat/git-exec-state-answer-filter` / 2026-12-15 (rubric A14) | A prose retraction after a recorded `[1]` still writes the 7c baseline | 🟡 → Acknowledged | The reader's rule for every entry | Inherited: prose is out of this brief's scope |
| `feat/build-loop-u4b2` / 2026-10-13 | "[1] merge, once X is fixed" reads keep | 🟢 → Defer | Pre-existing grammar | Inherited; C6 is its range form |
| `fix/board-review-fix-loop` / 2026-11-26 (C29) | `opened_of` re-parses the questions file per entry | 🟢 → Defer | The cheap fix is in `check_answer` | Inherited; trigger not met |

---

## ✅ Confirmed Good

- No reading that the base refuses becomes an answer: over 2,000 random old-against-new readings in three separate harnesses (fact-check pass 3 #20).
- A refused range line that starts with another option refuses in every shape tried: text after or under it (CRLF too), swapped ends, over 20 entries, bold, a list prefix, no blame date (fact-check pass 3 #26; security pass 3).
- `--merge --approved` refuses on it and quotes the reason, and main does not move (fact-check pass 3 #27).
- `entry_at` says "cannot be told" for a symlinked file or directory, a gitlink, an open fence, a heading there twice and failing git reads (fact-check pass 3 #19; security pass 3).
- All 458 IDs of this repo read byte for byte as before (fact-check pass 3 #9).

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
| 1 | `scripts/lib/dev-cycle-read.sh:1553-1561`, `:1641-1652` | A1 (security, tech-debt), C5, C9 | distinct defects: each states its own mechanism and fix |
| 3 | `scripts/lib/dev-cycle-read.sh:1561-1571`, `:1649` at dc0a1cb9 | A9, A10, A12, C10, C15 | one root in part: a third result wired to two uses; each keeps its own fix |
| 2 | `scripts/lib/dev-cycle-read.sh:1390-1403` | A6, C3 | distinct defects: two terms in one paragraph |

---

To pass review: all 🔴 items must be resolved. All 🟡 items must be either fixed or
carry a qualifying author note (a discoverable TODO or a concrete revisit trigger; see
"Qualifying author note" in `skills/code-review/references/rubric.md`). 🟢 items are optional.

---

## Send-back merge (dispatch 2, 2026-12-23)

The gate refused the ready tip d3c2fda6: main had taken FP-214, so the merge held that number twice. Merge 4e188c2f brings main (3355c928) in. Both conflicts were rows added at the end of a file, both sides kept: this branch's entry in `docs/failure-patterns.md` is now FP-216, and `docs/reviews/override-log.md` has both sets of rows. This loop's reports still say FP-214.

No review pass ran after the merge, and the loop stays at 3 of 3 iterations. The send-back check in `workflows/review-fix-loop.md` ("A send-back with an unchanged code diff needs no cap decision") exits 1 on the merged tip, so no `Cap-exempt:` line is claimed. The cause is not the merge: outside `docs/`, the merged tip is d3c2fda6 plus what main brought in. It is the edits made after the loop closed at 9e19b98e and before this dispatch, which no review pass has read:

- a84eb998 (rows A17, A18, C17 to C19): comment text in `scripts/lib/dev-cycle-read.sh`, usage text in `scripts/dev-cycle.sh`, two sentences in `skills/dev-cycle/SKILL.md`, one clause in `guides/cross-project-board.md`. No executable line.
- 67f0c6cd: two arguments quoted in `test/scripts/dev-cycle.bats`.

A further pass would be iteration 4, which needs the owner's word. None was started: the last pass left nothing open, and the owner reviews this branch before it merges.
