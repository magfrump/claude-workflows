Commit: d73da547
Fact-check runs: 1

# Code Review Rubric

**Scope:** main...HEAD (full branch) | **Reviewed:** 2026-12-23 | **Status: ✅ PASSES REVIEW** — no red, no open amber; a confirming pass follows

Iteration 1 of 3, a `--loop-pass`: full branch, one fact-check run, delivery by self-read from one shared block. Critics: security, performance (parallel).

---

## 🔴 Must Fix

None.

---

## 🟡 Must Address

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | The research doc said the release-paste test's edits change size; its `docs/d.md` edit (`test/scripts/build-loop-orchestrator.bats:717`) does not, and relies on `commit_all` | Docs | Mostly accurate | Fact-check 3 | for-author | — | ✅ Fixed | In b1ded518 |
| A2 | The times table was said to be by `CLOCK_MONOTONIC_RAW`; two of its rows are bats' wall-clock figures | Docs | Mostly accurate | Fact-check 12 | for-author | — | ✅ Fixed | In b1ded518 |

---

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | The new deadline tests pass when the script's own `SECONDS` stands still, which the old ones caught (`test/cc-first-open.bats:54`) | security 1 | Low | for-author | — | ✅ Fixed in b1ded518: the first test checks the script reads bash's running `SECONDS`; both frozen-clock mutants now fail |
| C2 | `commit_all` now stages `--assume-unchanged` edits and runs clean filters on unchanged files (`test/lib/build-loop-fixtures.bash:32`) | security 2 | Informational | for-author | — | ✅ Fixed in b1ded518: the comment says so |
| C3 | `commit_all` starts one more git process, about 1 ms a call and 1.0 to 1.3 s over eight suites (`test/lib/build-loop-fixtures.bash:32`) | performance 1 | Informational | for-orchestrator-synthesis | — | Won't-Fix: the critic asks for no change. Revisit if a test calls it in a repo of hundreds of files |
| C4 | T93's load of 5 to 15 is in no kept log | Fact-check 22b | Unverifiable | for-author | — | ✅ Fixed in b1ded518: the doc says so |
| C5 | Two unmerged commit messages are loose: df81cc6a's subject says a 2 s step can fail all four tests (one needs 3 s, as its note says); ceb1a6df says the paste test's edits change size (two of three do) | Fact-check 23, 24 | Mostly accurate | for-author | — | Won't-Fix: the branch may only add commits; the research doc states both exactly |

Declined rows stay here: a self-merge branch cannot edit `docs/reviews/override-log.md`.

---

## ↩️ Considered Overrides

Scan: pre-filter, 260 of 1099 rows

No prior overrides matched this diff. (The installed pre-filter is missing here, so main's copy was run.)

---

## ✅ Confirmed Good

| Item | Verdict | Evidence | Source | Legibility-target |
|---|---|---|---|---|
| Old `commit_all` misses a same-size edit made in the second the index recorded, and the new one commits it | ✅ Confirmed | `test/lib/build-loop-fixtures.bash` — "git add --renormalize :/"; FC claim 7 (executed) | Fact-check | for-orchestrator-synthesis |
| The `date` stub answers the installer's two calls and refuses others, in T38 | ✅ Confirmed | `test/install-host.bats` — "date stub: unexpected call"; FC claim 18 (executed) | Fact-check | for-orchestrator-synthesis |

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
| 1 | `test/lib/build-loop-fixtures.bash:27-32` | C2, C3, FC 20 | distinct defects: one is reach, one is cost, and each states its own fix |

---

To pass review: all 🔴 items must be resolved. All 🟡 items must be either fixed or
carry a qualifying author note (a discoverable TODO or a concrete revisit trigger; see
"Qualifying author note" in `skills/code-review/references/rubric.md`). 🟢 items are optional.
