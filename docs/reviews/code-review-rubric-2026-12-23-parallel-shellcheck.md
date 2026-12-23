Commit: 041c6424
Fact-check runs: 1

# Code Review Rubric

**Scope:** main...HEAD (full branch) | **Reviewed:** 2026-12-23 | **Status: 🟡 CONDITIONAL PASS** — no red, one amber acknowledged

Iteration 1 of 3 (`--loop-pass`). Critics: security, performance (parallel).

---

## 🔴 Must Fix

None.

---

## 🟡 Must Address

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | The research doc said Ctrl-C leaves lints running; they stop, and the temporary directory stays | Docs | Incorrect (doc only) | Fact-check 16b | for-author | — | ✅ Fixed | In the commit that adds this row |
| A2 | The doc said the prior-pruning grep found nothing; `lint` matches record 017 (not relevant) | Docs | Incorrect (doc only) | Fact-check 9 | for-author | — | ✅ Fixed | In the commit that adds this row |
| A3 | The comment and doc said `wait -n` can miss an ended lint without saying when (seen under `bash -c` and for killed lints) | Docs | Mostly accurate | Fact-check 6, 21b | for-author | — | ✅ Fixed | In the commit that adds this row |
| A4 | The doc said output is unchanged; on a terminal `shellcheck`'s colours are gone | Docs | Mostly accurate | Fact-check 3 | for-author | — | ✅ Fixed | In the commit that adds this row: the doc says so |
| A5 | The copy without the final `wait` fails one or two cases by timing, not always two | Docs | Mostly accurate | Fact-check 15 | for-author | — | ✅ Fixed | In the commit that adds this row |
| A6 | Option 3's "about half the time" does not match the medians | Docs | Mostly accurate | Fact-check 10 | for-author | — | ✅ Fixed | In the commit that adds this row |
| A7 | Files in a directory `find` cannot read are skipped and check 6 passes (`scripts/health-check.sh`, the two `find` calls in `check_shellcheck`). Same on main | Security | Medium | security 1 | for-author | — | 🟡 Acknowledged | Older than this branch, and the brief leaves out which files are linted. Tracked in the research doc's "For the dev cycle" section for its own brief. Revisit if a health run prints a `find` error |
| A8 | Commit 041c6424's note says the first pool lost slots to `wait -n`; shown under `bash -c` only | Docs | Mostly accurate | Fact-check 29 | for-author | — | Accepted-immutable | [auto: code-review] A commit message no new commit can edit; the research doc has the exact account |

---

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | A failed `rm -rf "$out"` ended the whole script before checks 7 to 14 | security 2 | Low | for-author | — | ✅ Fixed: a warning now |
| C2 | 8 lints at once can need about 3 GB, where one needed about 1 GB, whatever the core count | performance 1 | Low | for-author | — | Won't-Fix: the brief prefers the simplest constant; the machine has 20 GB, and a lint killed for memory fails the check. Revisit if a health run prints "could not start or did not finish" |
| C3 | The biggest files start last; starting them first would save about 2.6 s | performance 2 | Informational | for-author | — | Deferred: an idea in the research doc's "For the dev cycle" section |
| C4 | About 1.8 s of extra forks for 400 files | performance 3 | Informational | for-author | — | Won't-Fix: the recount keeps the pool full. Revisit if the file count grows tenfold |
| C5 | An interrupted run leaves its temporary directory | performance 4, fact-check 16b | Informational | for-author | — | Won't-Fix: `check_bats` does the same; the doc says so. Revisit if leftovers fill the temp disk |
| C6 | "Works, same speed" for `xargs` with `sh -c` was not timed | Fact-check 11 | Unverifiable | for-author | — | ✅ Fixed: "expected" |

Declined rows stay here: a self-merge branch cannot edit `docs/reviews/override-log.md`.

---

## ↩️ Considered Overrides

Scan: pre-filter, 212 of 1099 rows

No prior overrides matched this diff.

---

## ✅ Confirmed Good

Filled by the final pass.

---

## ⚠️ Unverified Findings

All findings' evidence resolved.

---

## ⏭️ Skipped Core Critics

| Critic | Reason | Signal |
|---|---|---|
| api-consistency-reviewer | No public surface touched | One function's body, its tests and docs; no flag, export, schema or config key |

---

## 🧩 Composition check

| Cluster | File / lines | Fragments | Disposition |
|---|---|---|---|
| 1 | `scripts/health-check.sh`, the pacing loop | fact-check 21b, performance 3 | distinct defects: one is wording, one is cost |

---

To pass review: all 🔴 items must be resolved. All 🟡 items must be either fixed or
carry a qualifying author note (a discoverable TODO or a concrete revisit trigger; see
"Qualifying author note" in `skills/code-review/references/rubric.md`). 🟢 items are optional.
