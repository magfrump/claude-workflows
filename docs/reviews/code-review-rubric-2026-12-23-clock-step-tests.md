Commit: 8f3bd826
Loop closed at 8f3bd826
Fact-check runs: 1, 3

# Code Review Rubric

**Scope:** main...HEAD (full branch) | **Reviewed:** 2026-12-23 | **Status: ✅ PASSES REVIEW** — no red, no open amber

Iteration 2 of 3, the confirming pass (no `--loop-pass`): full branch, three fact-check runs, self-read delivery from one shared block. The fact-check ran at 8f6ee5f5 and the critics (security, performance, parallel) at 078a0b9a. The commit after them, 8f3bd826, changes four lines of `test/cc-first-open.bats` in answer to C6 and C7. It had one more fact-check run, with the critics' submitted claims, and the `fix-drift` check of `scripts/lite-review.py` (no findings), but no second look by the critics. What follows it is wording: two test comments and the research doc.

---

## 🔴 Must Fix

None.

---

## 🟡 Must Address

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | The research doc said the release-paste test's edits change size; its `docs/d.md` edit (`test/scripts/build-loop-orchestrator.bats:717`) does not, and relies on `commit_all` | Docs | Mostly accurate | Pass 1 fact-check 3 | for-author | — | ✅ Fixed | In b1ded518 |
| A2 | The times table was said to be by `CLOCK_MONOTONIC_RAW`; two of its rows are bats' wall-clock figures | Docs | Mostly accurate | Pass 1 fact-check 12 | for-author | — | ✅ Fixed | In b1ded518 |
| A3 | The first deadline test's clock check read only the integer attribute, so a clock stopped with `local -i SECONDS=0` passed; both old tests caught it (`test/cc-first-open.bats:218`) | Tests | Mostly accurate | Fact-check 1, 12, 20, 28 (all three runs) | for-author | — | ✅ Fixed | In 078a0b9a: the test waits until a read sees `SECONDS` move |
| A4 | The research doc said the old second test fails "in most runs" on a clock reset to 0; it failed 16 of 63 | Docs | Incorrect (doc only) | Submitted claim 38b | for-author | — | ✅ Fixed | After 8f3bd826, in the commit that adds this row |
| A5 | `hold_clock`'s comment covered resets the two tests never run, such as one in `fo_tree` (`test/cc-first-open.bats:54`) | Docs | Mostly accurate | Submitted claim 36b | for-author | — | ✅ Fixed | Same commit as A4 |

---

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | The new deadline tests pass when the script's own `SECONDS` stands still, which the old ones caught | pass 1 security 1 | Low | for-author | — | ✅ Fixed in b1ded518, completed in 078a0b9a (A3) |
| C2 | `commit_all` now stages `--assume-unchanged` edits and runs clean filters on unchanged files | pass 1 security 2 | Informational | for-author | — | ✅ Fixed in b1ded518: the comment says so |
| C3 | `commit_all` starts one more git process, about 1 ms a call and an estimated 1.0 to 1.3 s over eight suites | pass 1 performance 1 | Informational | for-orchestrator-synthesis | — | Won't-Fix: the critic asks for no change. Revisit if a test calls it in a repo of hundreds of files |
| C4 | T93's load of 5 to 15 is in no kept log | Fact-check 14b | Unverifiable | for-author | — | ✅ Fixed in b1ded518: the doc says so |
| C5 | Three unmerged commit messages are loose: df81cc6a's subject says a 2 s step can fail all four tests (one needs 3 s, as its note says); ceb1a6df says the paste test's edits change size (two of three do); b1ded518 says two doc statements changed (four did) | Fact-check 26, 27, 28 | Mostly accurate | for-author | — | Won't-Fix: the branch may only add commits; the research doc states the facts exactly |
| C6 | Both deadline tests pass a clock unset or reset to 0 inside `fo_jq` or `fo_cmd`, which the old second test caught (`test/cc-first-open.bats:54`) | security 1 | Low | for-author | — | ✅ Fixed in 8f3bd826: the held clock starts at 100; both mutants now fail |
| C7 | The wait for the clock to move runs twice where once is enough | performance 1 | Informational | for-author | — | ✅ Fixed in 8f3bd826 |
| C8 | A read function that unsets `SECONDS` and writes the same value back stops the clock; the old second test caught it and the new ones do not | Submitted claim 36b | Informational | for-author | — | Won't-Fix: contrived, and a test that supplies the clock cannot see it; the research doc records it. Revisit if `cc-first-open.sh` starts writing `SECONDS` |

Declined rows stay here: a self-merge branch cannot edit `docs/reviews/override-log.md`.

---

## ↩️ Considered Overrides

Scan: pre-filter, 261 of 1099 rows

No prior overrides matched this diff. (The installed pre-filter is missing here, so main's copy was run.)

---

## ✅ Confirmed Good

| Item | Verdict | Evidence | Source | Legibility-target |
|---|---|---|---|---|
| Old `commit_all` misses a same-size edit made in the second the index recorded, and the new one commits it | ✅ Confirmed | `test/lib/build-loop-fixtures.bash:34` — "git add --renormalize :/"; claims 7, 24 (executed) | Fact-check | for-orchestrator-synthesis |
| The new `commit_all` does not hide the loss of the merge gate's whole filter-driver pin | ✅ Confirmed | claim 33 (executed); dropping one pinned key alone was not tried | Security, submitted | for-orchestrator-synthesis |
| One step back of 1 to 3 s does not fail the first deadline test | ✅ Confirmed | claim 32 (executed, 108 runs) | Security and performance, submitted | for-orchestrator-synthesis |
| T8 detects a write under `$HOME` outside the destination; T38 is stricter about the stamp than before | ✅ Confirmed | claims 34, 35 (executed) | Security, submitted | for-orchestrator-synthesis |

---

## ⚠️ Unverified Findings

All findings' evidence resolved.

---

## ⏭️ Skipped Core Critics

| Critic | Reason | Signal |
|---|---|---|
| api-consistency-reviewer | No public surface touched | the diff is five files under `test/` and docs |

---

## 🧩 Composition check

| Cluster | File / lines | Fragments | Disposition |
|---|---|---|---|
| 1 | `test/lib/build-loop-fixtures.bash:27-34` | C2, C3, claims 24 and 25 | distinct defects: one is reach, one is cost, and each states its own fix |
| 2 | `test/cc-first-open.bats:52-56, 218-226` | A3, C6, C7, C8 | one cause, a test that supplies its own clock; A3 and C6 are fixed, C8 is what remains |

---

To pass review: all 🔴 items must be resolved. All 🟡 items must be either fixed or
carry a qualifying author note (a discoverable TODO or a concrete revisit trigger; see
"Qualifying author note" in `skills/code-review/references/rubric.md`). 🟢 items are optional.
