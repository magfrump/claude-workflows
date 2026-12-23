Commit: fd37b562
Fact-check runs: 1, 3

# Code Review Rubric

**Scope:** main...HEAD (full branch, first loop pass) | **Reviewed:** 2026-12-23 | **Status: ✅ PASSES REVIEW** — no red; every amber fixed, or acknowledged with a revisit trigger

Iteration 2 of 3, run as the confirming pass (full branch, three fact-check replicates, security and performance). It was not clean: a full health check beside it found R1. So a third pass follows. "Doc" is `docs/working/research-2026-12-23-health-check-load-and-skips.md`.

---

## 🔴 Must Fix

| # | Finding | Domain | Severity | Source | Location | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|---|---|
| R1 | `health-check.sh` sourced `scripts/lib/run-log.sh`, which the throwaway repo of `test/scripts/health-check-lock.bats` lacks, so its three tests failed | Correctness | Test failure | The loop's full health check | `scripts/health-check.sh`, top | for-author | — | ✅ Fixed: nothing new is sourced; the three tests pass |

---

## 🟡 Must Address

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | The run hangs, green too, when started with TERM ignored: `kill` then cannot stop the background loop that `wait` waits for (`scripts/health-check.sh`, `_run_suites`) | Security | Medium | security 1 | for-author | — | ✅ Fixed | Stopped with KILL; every load case runs with TERM ignored |
| A2 | Check 11's word rule left out that a word needs a letter, digit or `_`, and a closing `?` of a glob was cut off (`_listed_paths`, `guides/doc-freshness.md`) | Correctness | Mostly accurate | fact-check 15 | for-author | — | ✅ Fixed | The `?` is kept, with a case; both texts say the rest |
| A3 | Comments said more than holds: a reading "at each failure", no caller output open, "never" tracked, "none" in parentheses named (`_run_suites`, `check_doc_freshness`) | Docs | Mostly accurate | fact-check 22a, 23b, 24, 25 | for-author | — | ✅ Fixed | Reworded |
| A4 | Doc: the quoted `grep` does not find FP-129 | Docs | Mostly accurate | fact-check 7 | for-author | — | ✅ Fixed | Entry removed |
| A6 | The warning, header, guide and Doc said "never tracked"; the lookup reads the index and this branch's history only | Docs | Mostly accurate | fact-check r1 3, r2 16 | for-author | — | ✅ Fixed | All four say where it looks |
| A7 | `_note_load`'s comment left out that a new log restarts the count; Doc: the last look follows only a red set, how a `[ab]` glob is read, the task status | Docs | Mostly accurate; Stale | fact-check r1 20b, 24; r2 3; r3 5, 16, 19 | for-author | — | ✅ Fixed | Reworded |
| A5 | The header of `scripts/lib/run-log.sh` names two scripts that source it; this branch adds a third | Docs | Stale | fact-check 26 | for-author | — | ✅ Fixed | By R1: it is no longer sourced |

---

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | "The run log shows no failed test" was also printed when no log was written | security 2 | Low | for-author | — | Fixed |
| C2 | A loop killed while it rewrites its state file could lose the last reading | security 3 | Informational | for-author | — | Fixed |
| C3 | Check 11 walked history for paths `ls-files` had already found: 1.7 s against 0.5 s | performance 1 | Low | for-author | — | Fixed: 0.6 s |
| C5 | The killed loop's `mv` could take the main script's new state file, or make the final `rm -rf` fail | security 1, pass 2 | Informational | for-author | — | Fixed: one temporary name per process; a failed `rm` warns |
| C4 | The loop still looks after the third reading | performance 2 | Informational | for-author | — | Won't-Fix: under 1% of one core, and only in a red set. Revisit if a look gets slow |

Declined rows stay here: a self-merge branch cannot edit `docs/reviews/override-log.md`.

---

## ↩️ Considered Overrides

Scan: pre-filter, 229 of 1124 rows

The installed copy of the pre-filter was missing, so main's copy was run.

| Override (PR ref / Date) | Prior finding | Original → Override | Reason | This run's treatment |
|---|---|---|---|---|
| `feat/u1-run-tests` / 2026-09-28 | Run logs under `.bats/.bats/run-logs/` are never pruned | 🟢 Consider → Won't-Fix | "Logs are a few lines per test" | The new loop lists that directory; measured at 18 ms with 1,000 logs, so not re-flagged |

---

## ✅ Confirmed Good

Written by the final pass.

---

## ⚠️ Unverified Findings

All findings' evidence resolved.

---

## ⏭️ Skipped Core Critics

| Critic | Reason | Signal |
|---|---|---|
| api-consistency-reviewer | No public surface touched | No flag, export, schema or environment variable added or changed |

---

## 🧩 Composition check

| Cluster | File / lines | Fragments | Disposition |
|---|---|---|---|
| 1 | `scripts/health-check.sh`, `_run_suites` | security 1, fact-check 22a, 23b | distinct defects: a hang, and two loose comments |
| 2 | `scripts/health-check.sh`, unknown-path loop | performance 1, fact-check 24, 25 | distinct defects: an unneeded call, and wording |

---

To pass review: all 🔴 items must be resolved. All 🟡 items must be either fixed or
carry a qualifying author note (a discoverable TODO or a concrete revisit trigger; see
"Qualifying author note" in `skills/code-review/references/rubric.md`). 🟢 items are optional.
