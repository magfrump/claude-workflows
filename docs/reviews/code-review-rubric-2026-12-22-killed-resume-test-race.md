Commit: 27a59ed6
Loop closed at 27a59ed6
Fact-check runs: 1, 3

# Code Review Rubric

**Scope:** fix/killed-resume-test-race, `main...HEAD`: pass 1 at 2e082865 (`--loop-pass`, k=1), pass 2, the final confirming one, at 27a59ed6 (k=3), each over the full branch | **Reviewed:** 2026-12-22 | **Status: ✅ PASSES REVIEW** — single-sample review; absence of findings is not an attestation

The final pass found no red. Its ambers (A5 to A9) are comment and doc wording, fixed after the pass and checked by hand and by the drift check, not by a third pass. No code line has changed since pass 1.

---

## 🔴 Must Fix

No red findings.

---

## 🟡 Must Address

A1 to A4 and A7 to A9 are in `docs/working/research-2026-12-22-killed-resume-test-race.md`.

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | The forced-order counts "with the new fixture" came from an earlier fixture body, which wrote the pid before the exec, not from the committed `PARK` line | Docs | Mostly accurate | Fact-check claim 6, pass 1 | for-author | — | ✅ Fixed | Re-run with the `PARK` line read from the test file: the same counts (15, 5, 5, 5, none recorded) |
| A2 | "SIGPIPE deciding a result under load" is recorded for FP-175 only, not FP-009 | Docs | Mostly accurate | Fact-check claim 9b, pass 1 | for-author | — | ✅ Fixed | — |
| A3 | "Four lines, one place" does not match the diff | Docs | Mostly accurate | Fact-check claim 10a, pass 1 | for-author | — | ✅ Fixed | Now "one definition, used by both fixtures" |
| A4 | The list of files quoting the old test name left out the hook-text research doc and the brief | Docs | Mostly accurate | Fact-check claim 11, pass 1 | for-author | — | ✅ Fixed | Matches `git grep -l` |
| A5 | "Unless the process reading bats' output died first" holds for a serial run only; under `--jobs` a test writes to GNU parallel's temporary file (`scripts/test-run-report.sh:17`, `test/scripts/run-tests.bats:102`, and the research doc) | Docs | Mostly accurate | Fact-check claims 1, 14 and 18, pass 2 (r1, r2; r3 Verified) | for-author | — | ✅ Fixed | The header drops the condition; the comment and the doc limit it to a serial run |
| A6 | Commit e8f54cb9's message says 24 changed code lines; it is 21 added and 13 removed | Docs | Incorrect (commit message) | Fact-check claim 24, pass 2 (all three) | for-author | — | ✅ Fixed: corrected in 27a59ed6's message | History is not rewritten |
| A7 | The EXIT trap during a test body is `bats_teardown_trap`, which calls `bats_exit_trap` | Docs | Mostly accurate | Fact-check claim 2, pass 2 (r3 only) | for-author | — | ✅ Fixed | — |
| A8 | "`slowfile.sh` below" pointed to nothing kept | Docs | Mostly accurate | Fact-check claim 3, pass 2 (r1 only) | for-author | — | ✅ Fixed | The doc describes the script instead |
| A9 | The old-name list left out this branch's own report | Docs | Mostly accurate | Fact-check claim 13, pass 2 (r2; r1, r3 Verified) | for-author | — | ✅ Fixed | — |

---

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | The repeat counts have no saved log | Fact-check claim 5b, pass 1 | Unverifiable | for-author | — | ✅ Fixed: the research doc says so |
| C2 | `wait_for`'s 10 s limit could still fail a test on a very slow start (`test/scripts/run-tests.bats:94`) | Fact-check escalation, pass 2 (r1, r3) | Unverifiable | for-author | — | Won't-Fix: the failures it rests on were the race. All four re-run ones were at the test's second wait, where the resume had skipped `h2` because the race recorded it. Revisit if a run fails at a first wait |
| C3 | Commit fd988c1c's subject, "a test killed with its run never records a result", is true of the fixtures only | Fact-check claim 21, pass 2 (r1; r3 Verified) | Mostly accurate | for-author | — | Won't-Fix: the body says which tests, and history is not rewritten |

Drift checks (`lite-review.py --mode fix-drift`), one Low "unverified claim" each. 2e082865..e8f54cb9: "this brief" named no file, fixed in 27a59ed6. 27a59ed6..7be2a6c4: the count behind C2 had no source in the diff; the research doc now gives the run it came from.

---

## ↩️ Considered Overrides

Scan: full read (python3: can't open file '/home/node/.claude/scripts/override-log-prefilter.py': [Errno 2] No such file or directory)

No prior overrides matched this diff.

The pre-filter script is not installed here, so the whole log was searched for the changed files' names and the hits read. They concern the same scripts, not these lines.

---

## ✅ Confirmed Good

| Item | Verdict | Evidence | Source | Legibility-target |
|---|---|---|---|---|
| Once the pid file exists, a TERM to the run leaves the parked test without a result | ✅ Confirmed | `test/scripts/run-tests.bats:107`, `exec bash -c`: forced orders and slowed real tests, serial and `--jobs 2`, in all three replicates (claims 17 and 19) | Fact-check | for-orchestrator-synthesis |
| After a stop and a completed `--resume`, `--failed` re-runs a test the stop recorded as failed | ✅ Confirmed | `scripts/test-run-report.sh:142`, the added sentence (claim 15, executed, all three replicates) | Fact-check | for-orchestrator-synthesis |
| A parked test whose sleep expires fails its run, so it is never a silent pass | ✅ Confirmed | `test/scripts/run-tests.bats:107`: exit 1 through bats, the runner and `--jobs 2`, with passing controls (claim 27, executed) | Security, submitted claim | for-orchestrator-synthesis |

---

## ⚠️ Unverified Findings

All findings' evidence resolved.

---

## ⏭️ Skipped Core Critics

| Critic | Reason | Signal |
|---|---|---|
| api-consistency-reviewer | No consumer-facing surface changed | No flag, exit status, schema or function signature in the diff; one sentence of report text |

No contextual critic matched. Agents read the diff from one shared file instead of having it pasted into each prompt.

---

## 🧩 Composition check

No multi-source co-located clusters qualified.

---

To pass review: all 🔴 items must be resolved. All 🟡 items must be either fixed or
carry a qualifying author note (a discoverable TODO or a concrete revisit trigger; see
"Qualifying author note" in `skills/code-review/references/rubric.md`). 🟢 items are optional.
