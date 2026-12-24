Commit: ce1b38ca
Loop closed at ce1b38ca
Fact-check runs: 1, 3, 3

# Code Review Rubric

**Scope:** main...HEAD (full branch) | **Reviewed:** 2026-12-23 | **Status: ✅ PASSES REVIEW** — no red; every amber fixed, or acknowledged with a revisit trigger; single-sample review; absence of findings is not an attestation

Iteration 3 of 3, the final confirming pass: full branch, three fact-check replicates, then security and performance in parallel on one shared block that holds the diff. Pass 1 (`--loop-pass`) read c1e83b4e. Pass 2 read 85bb5589: its three fact-check replicates found faults in the first fixes, so its critics were not started, and the fixes went to pass 3.

**After this pass the code changed once more, in 393b4a95, the fix for A1.** No critic read that commit. The check of submitted claims (stage 2.5) ran on it and tested the fix. It found no input that gets a failed tool past the five changed places. The loop then ran the three parts that check had only read: a killed `grep`, a killed `sort` and an unreadable verdicts file each fail check 4 by name. After 393b4a95 only documents changed.

"Doc" is `docs/working/research-2026-12-23-health-check-silent-gaps.md`.

---

## 🔴 Must Fix

None.

---

## 🟡 Must Address

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | The `\|\| true` this branch added also let through a `grep` or `sort` that failed partway, so checks 1 and 4 could pass on part of their input (`scripts/health-check.sh`, checks 1, 3, 4, 11). New on this branch | Security | Medium | security 1 | for-author | — | ✅ Fixed | 393b4a95: only `grep`'s status 1 is let through; a bats case fails on both older versions |
| A2 | Doc: `run-tests.sh` does see a symlinked `.bats` file | Docs | Incorrect (doc only) | Fact-check 1 | for-author | — | ✅ Fixed | 393b4a95 |
| A3 | Doc: a third case stays silent, a SIGKILL that also reaches the waiting process; the header said more than holds after a SIGKILL | Docs | Incorrect (doc only) | Fact-check 2, 4 | for-author | — | ✅ Fixed | 393b4a95, both places |
| A4 | Check 11 drops a path such as `workflows/`, so beside another path a changed doc reads "fresh"; the comment said otherwise (`scripts/health-check.sh`, `check_doc_freshness`). Same on main | Correctness | Incorrect (comment) | Fact-check 3, 11 | for-author | — | 🟡 Acknowledged | The comment is right now; the behaviour is in Doc, "For the dev cycle", with the other paths it misses. Revisit when a doc check 11 reads lists a `dir/` or a glob; none does today |
| A5 | The message for a killed run was too sure that not every check ran; check 8's gave the wrong reason for a file with no command | Docs | Mostly accurate | Fact-check 5, 6 | for-author | — | ✅ Fixed | 393b4a95 |
| A6 | Check 11's summary has no count for docs it could not read or compare | Correctness | Mostly accurate | Fact-check 7 | for-author | — | 🟡 Acknowledged | Each has its own warning line. Revisit if anything reads the summary line instead of the warnings |
| A7 | Check 4 takes a fixture named only in a comment as covered, and misses orphan entries in other spellings. Same on main | Correctness | Mostly accurate | Fact-check 8 | for-author | — | 🟡 Acknowledged | Doc, "For the dev cycle". Revisit when a verdicts file uses either; none does today |
| A8 | A suite with a mistyped category is run by neither `--fast` nor `--slow` (`scripts/run-tests.sh`). Same on main | Correctness | Mostly accurate | Fact-check 9 | for-author | — | 🟡 Acknowledged | Doc, "For the dev cycle". Revisit if a suite is found with another tag than `fast` or `slow`; all 143 are right today |
| A9 | Doc: loose lines on what still ends the run, what reads as fresh, the old code's behaviour and the 12 KB size | Docs | Mostly accurate; Unverifiable | Fact-check 10 to 13 | for-author | — | ✅ Fixed | 393b4a95 |
| A10 | Pass 2: a warning named a skill directory `*`; check 11 passed with `docs/` unreadable; check 8 passed on a wiring file read partway; loose lines | Correctness | Incorrect; Mostly accurate | Fact-check, pass 2 | for-author | — | ✅ Fixed | ce1b38ca, each behaviour with a case |
| A11 | Pass 1: orphan verdicts, a directory with no `SKILL.md`, an unread doc, a failed `sort` and a killed run went unnamed; the audit in Doc had gaps | Correctness | Incorrect (doc only); Medium | Fact-check, security 1 to 6, pass 1 | for-author | — | ✅ Fixed | 85bb5589, each behaviour with a case |

---

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | A run that exits 75 is taken for a held lock and started again. Same on main | security 2 | Informational | for-author | `feat/build-loop-u4b1`, Won't-Fix | Won't-Fix: no command in the script exits 75; it fails closed. Listed in Doc |
| C2 | The trap would leave a check's own `exit 0` as 0 | security 3 | Informational | for-author | — | Won't-Fix: no check calls `exit`. Revisit if one does |
| C3 | A listing that cannot succeed waits 2 s before it says so; the three new cases spend about 6 s waiting | performance 1 (both passes) | Informational | for-author | — | Won't-Fix: they run the shipped wait. Revisit if this suite sets the slow tier's time |
| C4 | A killed `run-tests.sh` leaves its temporary file | performance 2 (pass 1) | Informational | for-author | — | Won't-Fix: only after a SIGKILL. Revisit if leftovers fill the temp disk |
| C5 | Dangling and symlinked files are skipped without a word. Same on main | fact-check, all passes | Informational | for-author | — | Deferred: Doc, "For the dev cycle". The repo has no symlink |
| C7 | About 1000 dates on one `Last verified` line end the run in check 11, named by the trap. New in 393b4a95 | SC 34b, then run by the loop | Informational | for-author | — | Won't-Fix: it fails closed, and 350 dates are fine. Revisit if a doc comes near that |
| C8 | `extract_workflows` (checks 2 and 3) still takes a failed `grep` for no match. Same on main | SC 45b | Informational | for-author | — | Deferred: Doc, "For the dev cycle" |
| C6 | `guides/README.md` line 23 still says "complexity warnings" | fact-check, pass 1 | Stale | for-author | — | Deferred: outside the brief's paths; Doc, "For the dev cycle" |

Declined rows stay here: a self-merge branch cannot edit `docs/reviews/override-log.md`.

---

## ↩️ Considered Overrides

Scan: pre-filter, 274 of 1114 rows

The installed copy of the pre-filter was missing, so main's copy was run.

| Override (PR ref / Date) | Prior finding | Original → Override | Reason | This run's treatment |
|---|---|---|---|---|
| `feat/build-loop-u4b1` / 2026-10-13 | A command exiting 75 in the run reads as a held lock | 🟢 Consider → Won't-Fix | "No check in the payload exits 75" | Same finding, C1; kept |
| `feat/build-loop-u3c` / 2026-10-12 | The lock wait is unbounded; `flock` missing exits 127 | 🟢 Consider → Defer | See the log | Inherited, not re-flagged |
| `feat/u1-run-tests` / 2026-09-28 | GNU `find` and bash 4.4 features in `run-tests.sh` | 🟢 Consider → Won't-Fix | "macOS/BSD hosts are not supported" | Holds for the new `sort -z`; not re-flagged |

---

## ✅ Confirmed Good

SC is `docs/reviews/code-fact-check-submitted-claims-2026-12-23-health-check-silent-gaps.md`; FC is `docs/reviews/code-fact-check-report-2026-12-23-health-check-silent-gaps.md`.

| Item | Verdict | Evidence | Source | Legibility-target |
|---|---|---|---|---|
| A `grep` or `sort` that fails partway cannot lead to a pass in checks 1, 4 and 11 | ✅ Confirmed | SC 34a (executed; check 3 by reading) | submitted-claims check | for-orchestrator-synthesis |
| The case for A1 passes at 393b4a95 and fails with the scripts of b63f3ec1 and ce1b38ca | ✅ Confirmed | SC 35 (executed) | submitted-claims check | for-orchestrator-synthesis |
| Checks 1, 3, 4 and 11 print the same on this repo before and after the fix | ✅ Confirmed | SC 35 (executed): four `cmp` | submitted-claims check | for-orchestrator-synthesis |
| All sixteen new cases fail on the old scripts and pass on the new | ✅ Confirmed | SC 45a (executed): 13 and 3 | submitted-claims check | for-orchestrator-synthesis |
| A run ended by an error or by TERM, HUP or INT names its check and exits non-zero | ✅ Confirmed | FC, claims 14 to 33 (executed by three replicates) | fact-check | for-orchestrator-synthesis |
| Check 6 gives the same result from any starting directory | ✅ Confirmed | FC, claims 14 to 33 (executed): `cmp` | fact-check | for-orchestrator-synthesis |
| `run-tests.sh` leaves no temporary file after success, failure or SIGTERM | ✅ Confirmed | FC, claims 14 to 33 (executed by three replicates) | fact-check | for-orchestrator-synthesis |
| A failed listing costs at most two 1 s waits | ✅ Confirmed | SC 41 (executed) | submitted-claims check | for-orchestrator-synthesis |

---

## ⚠️ Unverified Findings

Every finding's evidence resolved. Two endorsements rest on one critic only: a listing takes tens of milliseconds (SC 40), and a temporary file deleted during the listing stops the runner (SC 37).

---

## ⏭️ Skipped Core Critics

| Critic | Reason | Signal |
|---|---|---|
| api-consistency-reviewer | No public surface touched | No flag, export, schema or environment variable added or changed; all passes |

---

## 🧩 Composition check

| Cluster | File / lines | Fragments | Disposition |
|---|---|---|---|
| 1 | `scripts/health-check.sh`, `take_lock` | security 2, fact-check 2, 4, 5 | distinct defects: a status misread, and wording about signals |
| 2 | `scripts/health-check.sh`, `check_doc_freshness` | security 1, fact-check 3, 7, 11 | distinct defects: a failed tool, dropped paths, a missing count |

---

To pass review: all 🔴 items must be resolved. All 🟡 items must be either fixed or
carry a qualifying author note (a discoverable TODO or a concrete revisit trigger; see
"Qualifying author note" in `skills/code-review/references/rubric.md`). 🟢 items are optional.
