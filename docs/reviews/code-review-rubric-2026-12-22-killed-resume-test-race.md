Commit: 2e082865
Fact-check runs: 1

# Code Review Rubric

**Scope:** fix/killed-resume-test-race, `main...HEAD`: pass 1 at 2e082865 (`--loop-pass`, k=1) | **Reviewed:** 2026-12-22 | **Status: 🟡 CONDITIONAL PASS** — the confirming pass is still to run

---

## 🔴 Must Fix

No red findings.

---

## 🟡 Must Address

All in `docs/working/research-2026-12-22-killed-resume-test-race.md`.

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | The forced-order counts "with the new fixture" came from an earlier fixture body, which wrote the pid before the exec, not from the committed `PARK` line | Docs | Mostly accurate | Fact-check claim 6, pass 1 | for-author | — | ✅ Fixed | Re-run with the `PARK` line read from the test file: the same counts (15, 5, 5, 5, none recorded) |
| A2 | "SIGPIPE deciding a result under load" is recorded for FP-175 only, not FP-009 | Docs | Mostly accurate | Fact-check claim 9b, pass 1 | for-author | — | ✅ Fixed | — |
| A3 | "Four lines, one place" does not match the diff | Docs | Mostly accurate | Fact-check claim 10a, pass 1 | for-author | — | ✅ Fixed | Now "one definition, used by both fixtures" |
| A4 | The list of files quoting the old test name left out the hook-text research doc and the brief | Docs | Mostly accurate | Fact-check claim 11, pass 1 | for-author | — | ✅ Fixed | Matches `git grep -l` |

---

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | The repeat counts have no saved log | Fact-check claim 5b, pass 1 | Unverifiable | for-author | — | ✅ Fixed: the research doc says so |

---

## ↩️ Considered Overrides

Scan: full read (python3: can't open file '/home/node/.claude/scripts/override-log-prefilter.py': [Errno 2] No such file or directory)

No prior overrides matched this diff.

The pre-filter script is not installed here, so the whole log was searched for the changed files' names and the hits read. They concern the same scripts, not these lines.

---

## ✅ Confirmed Good

| Item | Verdict | Evidence | Source | Legibility-target |
|---|---|---|---|---|
| Once the pid file exists, a TERM to the run leaves the parked test without a result | ✅ Confirmed | `test/scripts/run-tests.bats:107`, `exec bash -c`: forced orders 9 of 9, real tests 0 of 18 failed (claim 15, executed) | Fact-check | for-orchestrator-synthesis |
| After a stop and a completed `--resume`, `--failed` re-runs a test the stop recorded as failed | ✅ Confirmed | `scripts/test-run-report.sh:142`, the added sentence (claim 13, executed) | Fact-check | for-orchestrator-synthesis |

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
