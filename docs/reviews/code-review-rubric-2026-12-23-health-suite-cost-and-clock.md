Commit: dee2225a
Fact-check runs: 1

# Code Review Rubric

**Scope:** main...HEAD (full branch) | **Reviewed:** 2026-12-23 | **Status: ✅ PASSES REVIEW** — no red, no open amber

Iteration 1 of 3, `--loop-pass`, delivery by self-read from one shared block. Critics: security, performance (parallel).

---

## 🔴 Must Fix

None.

---

## 🟡 Must Address

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | The research doc said most tests in `test/scripts/health-check.bats` read the cached run; 11 of 40 do | Docs | Incorrect (doc only) | Fact-check 24b | for-author | — | ✅ Fixed | In the commit that adds this rubric |
| A2 | The gate 12 row left out that ordinary midnight breaks that test too, and its line number | Docs | Mostly accurate | Fact-check 14b | for-author | — | ✅ Fixed | In the commit that adds this rubric |
| A3 | The "safe" list left out zsh's `SECONDS` in `test/guides-paste-check.bats` and git's order by commit time | Docs | Mostly accurate | Fact-check 20 | for-author | — | ✅ Fixed | In the commit that adds this rubric |

---

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | The doc did not say that a whole health run may end little sooner | performance 1 | Informational | for-author | — | ✅ Fixed |
| C2 | With ENDTIME 30 s ago, the `--ended` test no longer notices a future check that wrongly refuses an ENDTIME of exactly now (`-le` turned into `-lt`) | security 1 | Informational | for-author | — | Won't-Fix: it can only refuse too much, never take a live loop's lock; the old test caught it only when both readings fell in one second; the doc says so. Revisit if the future check in `scripts/build-loop.sh` changes |
| C3 | The 146.4 s and 137.0 s totals are in no kept log | Fact-check 4b | Unverifiable | for-orchestrator-synthesis | — | ✅ Fixed: the doc says so |
| C4 | T93's failure was put down to a missing "Aborted" text that no log shows | Fact-check 23 | Unverifiable | for-orchestrator-synthesis | — | ✅ Fixed |

Declined rows stay here: a self-merge branch cannot edit `docs/reviews/override-log.md`.

---

## ↩️ Considered Overrides

Scan: pre-filter, 240 of 1099 rows

No prior overrides matched this diff. (The installed pre-filter is missing here, so main's copy at 2c02747b was run. The nearest row, 2026-11-20 on this suite's old "42–60s", is about an archived answer.)

---

## ✅ Confirmed Good

| Item | Verdict | Evidence | Source | Legibility-target |
|---|---|---|---|---|
| Both check-1 tests fail when check 1 is removed, and when the lint call changes | ✅ Confirmed | `test/scripts/health-check.bats` — "`[ $# -eq 8 ] && ...`"; FC claims 6 and 7 (executed) | Fact-check | for-orchestrator-synthesis |
| The old `--ended` test fails and the new one passes with the script's clock 2 s behind | ✅ Confirmed | `test/scripts/build-loop-dispatch.bats` — "`e="$(u '-30 seconds')"`"; FC claim 10 (executed) | Fact-check | for-orchestrator-synthesis |

---

## ⚠️ Unverified Findings

All findings' evidence resolved.

---

## ⏭️ Skipped Core Critics

| Critic | Reason | Signal |
|---|---|---|
| api-consistency-reviewer | No public surface touched | Two test files and one doc; no exported function, flag, schema or config key |

---

## 🧩 Composition check

No multi-source co-located clusters qualified.

---

To pass review: all 🔴 items must be resolved. All 🟡 items must be either fixed or
carry a qualifying author note (a discoverable TODO or a concrete revisit trigger; see
"Qualifying author note" in `skills/code-review/references/rubric.md`). 🟢 items are optional.
