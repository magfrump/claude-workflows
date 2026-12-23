Commit: 26824820
Loop closed at 26824820
Fact-check runs: 1, 3

# Code Review Rubric

**Scope:** main...HEAD (full branch) | **Reviewed:** 2026-12-23 | **Status: ✅ PASSES REVIEW** — no red, no open amber

Iteration 2 of 3, the final confirming pass: full branch, three fact-check replicates, delivery by self-read from one shared block. Critics: security, performance (parallel). Pass 1 (`--loop-pass`) read dee2225a. After this pass only wording in `docs/` changed (A4, A5, C5); no test did.

---

## 🔴 Must Fix

None.

---

## 🟡 Must Address

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | The research doc said most tests in `test/scripts/health-check.bats` read the cached run; 11 of 40 do | Docs | Incorrect (doc only) | Fact-check 24b | for-author | — | ✅ Fixed | In 26824820 |
| A2 | The gate 12 row left out that ordinary midnight breaks that test too, and its line number | Docs | Mostly accurate | Fact-check 14b | for-author | — | ✅ Fixed | In 26824820 |
| A3 | The "safe" list left out zsh's `SECONDS` in `test/guides-paste-check.bats` and git's order by commit time | Docs | Mostly accurate | Fact-check 20 | for-author | — | ✅ Fixed | In 26824820 |
| A4 | The research doc said all 2925 tests passed under the stepping clock; 2915 passed and 10 were skipped | Docs | Mostly accurate | Fact-check 22 (r1, r2, r3) | for-author | — | ✅ Fixed | In the commit that adds this row |
| A5 | The doc said `check_shellcheck` lints every shell file; it leaves out five directories | Docs | Mostly accurate | Fact-check 26 (r2) | for-author | — | ✅ Fixed | In the commit that adds this row |

---

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | The doc did not say that a whole health run may end little sooner | performance 1 | Informational | for-author | — | ✅ Fixed |
| C2 | With ENDTIME 30 s ago, the `--ended` test no longer notices a future check that wrongly refuses an ENDTIME of exactly now (`-le` turned into `-lt`) | security 1 | Informational | for-author | — | Won't-Fix: it can only refuse too much, never take a live loop's lock; the old test caught it only when both readings fell in one second; the doc says so. Revisit if the future check in `scripts/build-loop.sh` changes |
| C3 | The 146.4 s and 137.0 s totals are in no kept log | Fact-check 4b | Unverifiable | for-orchestrator-synthesis | — | ✅ Fixed: the doc says so |
| C4 | T93's failure was put down to a missing "Aborted" text that no log shows | Fact-check 23 | Unverifiable | for-orchestrator-synthesis | — | ✅ Fixed |
| C5 | T38's "3 of 8", the T38 and T94 spacings, and T93's "24 of 24" are in no kept log | Fact-check 13, 17, 25 | Unverifiable | for-orchestrator-synthesis | — | ✅ Fixed for T38 and T94: the doc says so. T93's count stays the author's report |
| C6 | The stub accepts a file that exists but cannot be read, where the real shellcheck exits 2 | security 1 (final pass) | Informational | for-author | — | Won't-Fix: the suite's cached run lints the same tree with the real tool. Revisit if the stub's test line is edited |

Declined rows stay here: a self-merge branch cannot edit `docs/reviews/override-log.md`.

---

## ↩️ Considered Overrides

Scan: pre-filter, 240 of 1099 rows

No prior overrides matched this diff. (The installed pre-filter is missing here, so main's copy at 2c02747b was run. The nearest row, 2026-11-20 on this suite's old "42–60s", is about an archived answer.)

---

## ✅ Confirmed Good

| Item | Verdict | Evidence | Source | Legibility-target |
|---|---|---|---|---|
| Both check-1 tests fail when check 1 is removed, and when the lint call changes | ✅ Confirmed | `test/scripts/health-check.bats` — "`[ $# -eq 8 ] && ...`"; FC claims 5 and 6 (executed) | Fact-check | for-orchestrator-synthesis |
| The old `--ended` test fails and the new one passes with the script's clock 2 s behind | ✅ Confirmed | `test/scripts/build-loop-dispatch.bats` — "`e="$(u '-30 seconds')"`"; FC claim 10 (executed) | Fact-check | for-orchestrator-synthesis |
| Seven changed copies of the script, each weakening one takeover refusal, all fail the new `--ended` test | ✅ Confirmed | `test/scripts/build-loop-dispatch.bats:216-268`; submitted claim 1 (executed) | security, fact-check | for-orchestrator-synthesis |
| The stub accepts only the seven options split as the script splits them; replicate 3's remark to the contrary is wrong | ✅ Confirmed | `test/scripts/health-check.bats:166` — "`[ $# -eq 8 ] && ...`"; submitted claim 2 (executed) | security, fact-check | for-orchestrator-synthesis |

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
