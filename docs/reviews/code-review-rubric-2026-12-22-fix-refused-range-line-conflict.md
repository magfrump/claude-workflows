Commit: a6df247a
Fact-check runs: 1

# Code Review Rubric

**Scope:** fix/refused-range-line-conflict. Loop pass 1 (iteration 1 of 3): `git diff main...HEAD` at a6df247a (full branch, k=1; one shared context file holding the diff, enclosing files self-read) | **Reviewed:** 2026-12-22 | **Status: 🟡 CONDITIONAL PASS** — 0 red; every amber is Fixed or Acknowledged with a revisit trigger; not yet confirmed by a final pass

Pass 1 ran one fact-check (27 claims: 16 Verified, 9 Mostly accurate, 1 Stale, 0 Incorrect, 1 Unverifiable), then the security, performance and API-consistency critics and the tech-debt triage (11 files changed), all on opus, in parallel. Architecture review was not selected: the change is inside one function and its helpers. Stage 2.5 is skipped on a loop pass, so the security critic's three routed claims are pending execution verification.

---

## 🔴 Must Fix

None.

---

## 🟡 Must Address

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | Row 26 read a questions file it could not read at the line's commit (a fence left open and repaired since, a heading there twice) as "the entry was not there", so the owner's `[2]` was dropped and `keep` printed (`entry_at`, `scripts/lib/dev-cycle-read.sh`) | Security | Medium | security 1 (executed); tech-debt 1 (executed) | for-author | — | ✅ Fixed (the commit that adds this file) | `entry_at` returns 2 for "cannot be told"; row 26 refuses on it and says so. A plain range against an answered entry gets the same (row 19). Four bats cases |
| A2 | A line that only looks like a range (`Q-1...2: [2]`, en dash, hyphen, a blank before the colon) leaves a recorded `[1]` standing in silence; row 25 names it for open entries alone. Same on main | Security | Medium | security 2 (executed) | for-author | — | 🟡 Acknowledged | The brief puts new range shapes out of scope. The contract's known limits now say it, and the research doc hands the dev cycle a roadmap candidate. Revisit trigger: an answers file on main holds such a line whose numbers span an answered entry |
| A3 | `docs/working/research-2026-12-15-git-exec-state-answer-filter.md:117` still gives the old reading | Docs | Stale | fact-check 6 | for-author | — | ✅ Fixed (same commit) | A dated note in the bullet |
| A4 | The skill's sentence said a refused range with the same option or none "leaves the recorded answer standing": false for an entry closed from that line (row 20) or beside another file line (row 17) | Docs | Mostly accurate | fact-check 18; tech-debt 2 | for-author | — | ✅ Fixed (same commit) | Shortened: it counts as prose; row 26 has the cases |
| A5 | The usage text's "outside them" included the on-main limit, where the answer stands (`scripts/dev-cycle.sh`) | Docs | Mostly accurate | fact-check 11; tech-debt 2 | for-author | — | ✅ Fixed (same commit) | Names the four causes and points to row 26 |
| A6 | The contract's Terms gave K as `answers_index`'s COMMIT only | Docs | Mostly accurate | fact-check 13 | for-author | — | ✅ Fixed (same commit) | — |
| A7 | The note in `docs/working/research-2026-12-15-answers-file-range-line.md` left out the reach condition | Docs | Mostly accurate | fact-check 5 | for-author | — | ✅ Fixed (same commit) | — |
| A8 | The new case's title said the same option "changes nothing", against its own last assertion | Tests | Mostly accurate | fact-check 19 | for-author | — | ✅ Fixed (same commit) | "counts as prose" |

---

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | Four imprecise lines in this loop's research doc: where an undated line's option was lost, "only turns keep into skip" (it also rewords a skip), the list of changed docs, the line count | fact-check 7a, 7b, 7g, 7k | Mostly accurate (the loop's own record) | for-author | — | ✅ Fixed (same commit) |
| C2 | The timing figures were not re-run (machine load) | fact-check 7i | Unverifiable | for-orchestrator-synthesis | — | ✅ Fixed (same commit): the performance critic counted git processes instead, identical on old and new code for open entries |
| C3 | Terms defined HINT for a bare line only | api-consistency 1 | Minor | for-author | — | ✅ Fixed (same commit) |
| C4 | The known limits did not say which edit clears row 26, nor that a line of the entry's own does not | api-consistency 2 | Minor | for-author | — | ✅ Fixed (same commit), in the comment; the printed line names no remedy, as rows 17 to 19 |
| C5 | Row 26 dates the same refused line again for each entry it contradicts, about 60 ms a pair | performance 1 | Informational | for-orchestrator-synthesis | — | Won't-Fix (override log) |
| C6 | A range line's `[1], except Q-1: [2]` and its `[4]` leave a recorded `[1]` standing | security 3 | Informational | for-orchestrator-synthesis | 2026-10-13 `option()` row | Won't-Fix (override log); the known limits now name both |
| C7 | An entry filed and answered in an unlanded worktree while the owner writes a range over its number on main keeps its answer | security 4 | Informational | for-orchestrator-synthesis | — | Won't-Fix (override log) |
| C8 | `check_answer` grows by one special case per line shape (116 lines; its contract comment 187) | tech-debt 3 | advisory | for-orchestrator-synthesis | — | Deferred (override log) |
| C9 | HINT has two meanings; nothing at the clearing line said why it is cleared | tech-debt 4 | advisory | for-author | — | ✅ Fixed (same commit): a comment there |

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

Left for the final pass (terminal output).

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
| 2 | `scripts/lib/dev-cycle-read.sh:1390-1403` | A6, C3 | distinct defects: two terms in one paragraph |

---

To pass review: all 🔴 items must be resolved. All 🟡 items must be either fixed or
carry a qualifying author note (a discoverable TODO or a concrete revisit trigger; see
"Qualifying author note" in `skills/code-review/references/rubric.md`). 🟢 items are optional.
