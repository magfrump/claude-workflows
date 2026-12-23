Commit: 3fa1b1bf
Loop closed at 3fa1b1bf
Fact-check runs: 1, 3

# Code Review Rubric

**Scope:** main...HEAD (full branch) | **Reviewed:** 2026-12-23 | **Status: ✅ PASSES REVIEW** — no red; every amber fixed, or acknowledged with a revisit trigger; single-sample review; absence of findings is not an attestation

Iteration 2 of 3, the final confirming pass: full branch, three fact-check replicates, agents reading one shared block that holds the diff. Critics: security, performance (parallel), then a check of the critics' submitted claims. The first security critic of this pass stopped responding and was replaced by a second on the same brief. Pass 1 (`--loop-pass`) read f9051aae. After this pass only wording changed: comments, the script's header and one message with the test line that quotes it, and the research doc.

---

## 🔴 Must Fix

None.

---

## 🟡 Must Address

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | A file renamed after the listing was never linted and check 6 passed, with a warning that called it deleted (`scripts/health-check.sh`, `check_shellcheck`). New on this branch | Security | Medium | security 1 (pass 1) | for-author | — | ✅ Fixed | 3fa1b1bf: a listing counts only when every listed file is still there; a bats case renames one |
| A2 | A file moved during the walk to where `find` has already looked is never listed, and check 6 passes. Same on main | Security | Medium | security 1; fact-check 2 | for-author | — | 🟡 Acknowledged | The comment in `check_shellcheck` and the research doc say so. It needs a rename in the checkout within about 0.1 s, and the next run lints the file. Revisit if a lint finding turns up on main in a file a passing health run did not list |
| A3 | The research doc said check 11 only warns; it can stop the run without a message. Same on main | Docs | Incorrect (doc only) | Fact-check 1 | for-author | — | ✅ Fixed | The row says so; the behaviour is a follow-up in "For the dev cycle" |
| A4 | The "could not list" message said files "were not linted" and gave loose advice | Docs | Mostly accurate | Fact-check 3; security 3 | for-author | — | ✅ Fixed | "may not have been", and it names the directory too |
| A5 | The header said check 8's wiring half never fails a run | Docs | Mostly accurate | Fact-check 4 | for-author | — | ✅ Fixed | The clause is gone |
| A6 | Loose lines in the research doc (exit status, the guard row) and a bats comment about unlocking | Docs | Mostly accurate | Fact-check 5, 6, 7 | for-author | — | ✅ Fixed | In da971548 |
| A7 | Pass 1: the prior art no longer exists; a missing caller; four loose lines | Docs | Stale; Mostly accurate | Fact-check, pass 1, 1 to 7 | for-author | — | ✅ Fixed | 3fa1b1bf |
| A8 | Commit d419440c says an unreadable directory "said nothing"; `find`'s own error was printed | Docs | Mostly accurate | Fact-check 8 | for-author | — | Accepted-immutable | [auto: code-review] A commit message no new commit can edit |

---

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | Three tries with no pause could all meet one long deletion | performance 1 (pass 1) | Low | for-author | — | ✅ Fixed: a second between tries |
| C2 | A killed run leaves its temporary directory. Same on main | performance 2 (both passes) | Informational | for-author | — | Won't-Fix: small, and as `check_bats` does. Revisit if leftovers fill the temp disk |
| C3 | The two retry cases wait about 2 s each | performance 1 | Informational | for-author | — | Won't-Fix: they run the shipped wait. Revisit if this suite sets the slow tier's time |
| C4 | Checks 1 and 4 skip an unreadable directory without a word; `run-tests.sh` ignores its `find` status. Same on main | security 2; security 3 (pass 1) | Informational | for-author | — | Deferred: research doc, "For the dev cycle". In a full run check 6 now fails for nearly all of these |
| C5 | With `find` failing silently, no path follows the message | security 3 | Informational | for-author | — | Won't-Fix: it fails closed. Revisit if it is ever seen |
| C6 | An exported `HEALTH_CHECK_SKIP_BATS=1` still ends green with no suite run. Same on main | security 4 (pass 1) | Informational | for-author | — | Won't-Fix: the brief keeps it a warning. Revisit if a caller is found exporting it |
| C7 | A checkout path holding glob characters defeats the prunes. Same on main | security; fact-check | Informational | for-author | — | Won't-Fix: it lints more, never less. Revisit if a checkout has such a path |

Declined rows stay here: a self-merge branch cannot edit `docs/reviews/override-log.md`.

---

## ↩️ Considered Overrides

Scan: pre-filter, 367 of 1114 rows

The installed copy of the pre-filter was missing, so main's copy was run.

| Override (PR ref / Date) | Prior finding | Original → Override | Reason | This run's treatment |
|---|---|---|---|---|
| `feat/dispatch-before-health-ends` / 2026-12-23 | `scripts/health-check.sh` exits 0 with `bats` missing | 🟢 Consider → Defer | "The script is out of scope here; listed for the cycle in the research doc." | Closed by this branch |
| `feat/build-loop-u3c` / 2026-10-12 | The lock wait is unbounded; `flock` missing exits 127 | 🟢 Consider → Defer | See the log | Inherited, not re-flagged |

---

## ✅ Confirmed Good

Each was run, not only read. SC is `docs/reviews/code-fact-check-submitted-claims-2026-12-23-health-check-missing-tools.md`; FC is `docs/reviews/code-fact-check-report-2026-12-23-health-check-missing-tools.md`.

| Item | Verdict | Evidence | Source | Legibility-target |
|---|---|---|---|---|
| With neither tool installed, `main` exits 1 and says that no suite was run and nothing linted | ✅ Confirmed | SC 29 (executed): "bats is not installed, so no BATS suite was run" | submitted-claims check | for-orchestrator-synthesis |
| A `find` that exits non-zero on every try fails check 6, silent or not, either call | ✅ Confirmed | SC 30 (executed): 12 combinations, all `FAIL=1` | submitted-claims check | for-orchestrator-synthesis |
| Check 6 lints the same files in the same order as before, on both checkouts | ✅ Confirmed | SC 31, FC "Same files" (executed): `cmp`, 402 and 438 files | submitted-claims check, fact-check | for-orchestrator-synthesis |
| Checks 2, 4 and 8 pass on this repo | ✅ Confirmed | SC 32 (executed) | submitted-claims check | for-orchestrator-synthesis |
| All five new cases pass, and fail on the old script | ✅ Confirmed | SC 33, FC "all five fail on the old script" (executed) | submitted-claims check, fact-check | for-orchestrator-synthesis |
| No temporary directory is left after no files, success or an unreadable directory | ✅ Confirmed | SC 34 (executed) | submitted-claims check | for-orchestrator-synthesis |
| The retry waits at most 2 s a run | ✅ Confirmed | SC 35 (executed): two `sleep 1` at most | submitted-claims check | for-orchestrator-synthesis |
| The two retry cases passed 24 of 24 runs, 8 at once under load | ✅ Confirmed | SC 36 (executed) | submitted-claims check | for-orchestrator-synthesis |

---

## ⚠️ Unverified Findings

All findings' evidence resolved.

---

## ⏭️ Skipped Core Critics

| Critic | Reason | Signal |
|---|---|---|
| api-consistency-reviewer | No public surface touched | No flag, export, schema or environment variable added or changed; both passes |

---

## 🧩 Composition check

| Cluster | File / lines | Fragments | Disposition |
|---|---|---|---|
| 1 | `scripts/health-check.sh`, the listing loop | security 1, fact-check 2 | distinct defects: one finding, stated in full by each |
| 2 | `scripts/health-check.sh`, the "could not list" message | security 3, fact-check 3 | distinct defects: each states its wording fault |

---

To pass review: all 🔴 items must be resolved. All 🟡 items must be either fixed or
carry a qualifying author note (a discoverable TODO or a concrete revisit trigger; see
"Qualifying author note" in `skills/code-review/references/rubric.md`). 🟢 items are optional.
