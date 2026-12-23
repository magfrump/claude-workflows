Commit: 9a63d685
Loop closed at 9a63d685
Fact-check runs: 1, 3

# Code Review Rubric

**Scope:** main...HEAD (full branch) | **Reviewed:** 2026-12-23 | **Status: ✅ PASSES REVIEW** — no red; every amber fixed, or acknowledged with where it is tracked

Iteration 2 of 3, the final confirming pass: full branch, three fact-check replicates, delivery by self-read from one shared block. Critics: security, performance (parallel), then a check of the critics' submitted claims. Pass 1 (`--loop-pass`) read 041c6424. After this pass only wording in the research doc and one comment in `scripts/health-check.sh` changed (A2, A3, A9 to A11, C7, C8); no code or test did.

---

## 🔴 Must Fix

None.

---

## 🟡 Must Address

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | The research doc said Ctrl-C leaves lints running; they stop, and the temporary directory stays | Docs | Incorrect (doc only) | Fact-check 16b | for-author | — | ✅ Fixed | In the commit that adds this row |
| A2 | The doc said the prior-pruning grep found nothing; `lint` matches record 017 (not relevant) | Docs | Incorrect (doc only) | Fact-check 9; final pass 8 | for-author | — | ✅ Fixed | Pass 1's correction still missed record 015 (`jobs`), found by all three replicates; both are named now |
| A3 | The comment and doc said `wait -n` can miss an ended lint without saying when (seen under `bash -c` and for killed lints) | Docs | Mostly accurate | Fact-check 6, 21b; final pass 6, 20 | for-author | — | ✅ Fixed | Pass 1's wording "for killed lints" was wrong for a killed `shellcheck`: only a killed recording job is missed. One replicate said Incorrect, two Mostly accurate; reworded in both places |
| A4 | The doc said output is unchanged; on a terminal `shellcheck`'s colours are gone | Docs | Mostly accurate | Fact-check 3 | for-author | — | ✅ Fixed | In the commit that adds this row: the doc says so |
| A5 | The copy without the final `wait` fails one or two cases by timing, not always two | Docs | Mostly accurate | Fact-check 15 | for-author | — | ✅ Fixed | In the commit that adds this row |
| A6 | Option 3's "about half the time" does not match the medians | Docs | Mostly accurate | Fact-check 10 | for-author | — | ✅ Fixed | In the commit that adds this row |
| A7 | Files in a directory `find` cannot read are skipped and check 6 passes (`scripts/health-check.sh`, the two `find` calls in `check_shellcheck`). Same on main | Security | Medium | security 1 | for-author | — | 🟡 Acknowledged | Older than this branch, and the brief leaves out which files are linted. Tracked in the research doc's "For the dev cycle" section for its own brief. Revisit if a health run prints a `find` error |
| A8 | Commit 041c6424's note says the first pool lost slots to `wait -n`; shown under `bash -c` only | Docs | Mostly accurate | Fact-check 29 | for-author | — | Accepted-immutable | [auto: code-review] A commit message no new commit can edit; the research doc has the exact account |
| A9 | With no `shellcheck` installed, check 6 warns, lints nothing and passes (`scripts/health-check.sh:476-479`). Same on main | Security | Medium | security 1 (final pass) | for-author | — | 🟡 Acknowledged | Lines this branch does not touch; the image installs `shellcheck`. Tracked with A7 in the research doc's "For the dev cycle" section. Revisit if a health run prints "shellcheck not installed" |
| A10 | The doc understated memory (2.9 to 3.7 GB measured) and gave loose ranges for the time saved and the size-order idea | Docs | Mostly accurate | Fact-check, final pass 13, 16, 28 | for-author | — | ✅ Fixed | In the commit that adds this row |
| A11 | The doc said a "could not start or did not finish" line means a memory kill, and named one of two dated docs that say "one at a time" | Docs | Mostly accurate | Fact-check, final pass 15, 17 | for-author | — | ✅ Fixed | In the commit that adds this row |
| A12 | Commit messages say about 130 and 145 code lines; numstat gives 138 and 139 | Docs | Mostly accurate | Fact-check, final pass 26, 27 | for-author | — | Accepted-immutable | [auto: code-review] No new commit can edit them |
| A13 | The script's header says check 6 covers .sh and .bash files; it also lints .bats. Same on main | Docs | Mostly accurate | Fact-check, final pass 29 | for-author | — | 🟡 Acknowledged | Older than this branch and unrelated to the change. Revisit when the header list is next edited |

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
| C7 | SIGTERM leaves up to 8 lints running to their own end, seconds each | performance 1 (final pass) | Informational | for-author | — | ✅ Fixed: the doc says so |
| C8 | A lint whose output file cannot be opened prints the bare `✗ path`, not "could not start"; it still fails the check | security 2 (final pass) | Low | for-author | — | Won't-Fix: it fails closed and bash prints its own error; the doc's watch line names the case. Revisit if a bare `✗` appears for a clean file |

Declined rows stay here: a self-merge branch cannot edit `docs/reviews/override-log.md`.

---

## ↩️ Considered Overrides

Scan: pre-filter, 212 of 1099 rows

No prior overrides matched this diff.

---

## ✅ Confirmed Good

Each was run, not only read. The claims are in `docs/reviews/submitted-claims-fact-check-2026-12-23-parallel-shellcheck.md` (SC) and `docs/reviews/code-fact-check-report-2026-12-23-parallel-shellcheck.md` (FC).

| Item | Verdict | Source |
|---|---|---|
| A file prints `✓` only when its status file reads 0; killed, unstartable, missing and empty all fail | ✅ Confirmed | FC 23, SC 1 |
| Captured output, order and exit status match main's version | ✅ Confirmed | FC 3 |
| No temporary directory fails the check by name and lints nothing | ✅ Confirmed | SC 2 |
| Names with spaces, leading dashes, a newline or `*` are linted and listed | ✅ Confirmed | SC 3 |
| A failed cleanup warns and the later checks still run | ✅ Confirmed | SC 4 |
| The pacing loop blocks and does not spin; a completed run removes its directory | ✅ Confirmed | SC 6, 7 |
| The new tests add about 1 s and passed 20 of 20 runs under load | ✅ Confirmed | SC 8 |

Not claimed: a floor on how full the pool is. It was about 7.75 to 7.98 of 8 for lints of 50 ms or more, with one run at 7.58, and lower for shorter lints (SC 5).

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
| 1 | `scripts/health-check.sh`, the pacing loop | fact-check 21b (pass 1), 6 and 20 (final), performance 3 | distinct defects: one is wording, one is cost |
| 2 | `scripts/health-check.sh`, ways check 6 passes without linting | A7, A9 | one theme, two causes; one follow-up brief takes both |

---

To pass review: all 🔴 items must be resolved. All 🟡 items must be either fixed or
carry a qualifying author note (a discoverable TODO or a concrete revisit trigger; see
"Qualifying author note" in `skills/code-review/references/rubric.md`). 🟢 items are optional.
