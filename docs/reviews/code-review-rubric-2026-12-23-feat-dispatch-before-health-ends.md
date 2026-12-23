Commit: 88904037
Fact-check runs: 1

# Code Review Rubric

**Scope:** main...HEAD (full branch) | **Reviewed:** 2026-12-23 | **Status: 🟡 CONDITIONAL PASS** — no red; the ambers are fixed and wait for the confirming pass

Pass 1 (`--loop-pass`): one fact-check run, then security, performance and API-consistency in parallel. Delivery: one shared block read from a file. Architecture review was not run: the record's shape changes by two line forms, which the API-consistency critic covered.

---

## 🔴 Must Fix

None.

---

## 🟡 Must Address

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | A known red was replaced in the release entry by "the check had not ended" at the next iteration; `not run` and code merged after W were not covered | Security | Medium | security 1 | for-author | — | ✅ Fixed | 51662a3f |
| A2 | A refused result land did not always cause a run, as the text said: another session's pass can be the last block | Security | Medium | security 2 | for-author | — | ✅ Fixed | 51662a3f: the text and the research doc now say what decides, and why that pass is a real one |
| A3 | The refused commit, merged by step 0.3, made the next iteration's land refuse too | Consistency | Inconsistent | api-consistency 2, security 2 | for-author | — | ✅ Fixed | 51662a3f, with a test |
| A4 | The slow set run apart waited for the health lock with no limit, and ran outside it | Performance | Medium | performance 1, fact-check 13 | for-author | — | ✅ Fixed | 51662a3f, with a test that runs the line |
| A5 | The Wait rule could end the `/loop` over a build loop that finished during the check's wait | Consistency | Inconsistent | api-consistency 1 | for-author | — | ✅ Fixed | 51662a3f |
| A6 | A fix brief written in step 10 could not meet step 8's rule for the landed `8.` line | Consistency | Inconsistent | api-consistency 3 | for-author | — | ✅ Fixed | 51662a3f |
| A7 | Which block names the fix brief was not said, and step 9's list of readers left step 10 out | Consistency | Inconsistent | api-consistency 4 | for-author | — | ✅ Fixed | 51662a3f |
| A8 | The release entry's condition read the `1.` line before step 1 wrote it | Docs | Mostly accurate | fact-check 20, api-consistency 6 | for-author | — | ✅ Fixed | 51662a3f |
| A9 | Research doc: `ps -s` misses `setsid` children; `README.md` does not mention the check; the kept invariant left out `### Paths landed`; two old records say `unchanged since` a failed commit | Docs | Mostly accurate | fact-check 5, 6, 12b, 15 | for-author | — | ✅ Fixed | 51662a3f |

---

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | The wait has no time limit | performance 2 | Low | for-author | — | Deferred: as before this branch; listed for the cycle in the research doc. Revisit if a check hangs |
| C2 | An iteration started for a fix brief runs the full check again on a red tree | performance 3 | Low | for-orchestrator-synthesis | — | Won't-Fix: H2 asks for the run, and the critic advises keeping it. Revisit if it shows in the watch's first ten iterations |
| C3 | The check overlaps the iteration's own work | performance 4 | Informational | for-orchestrator-synthesis | — | Won't-Fix: the design's stated cost; the watch counts it |
| C4 | A suite's `setsid` child can outlive a stop | performance 5 | Informational | for-author | — | Won't-Fix: `flock -o` keeps the lock's descriptor from it; the research doc names the case |
| C5 | The skill grows by about 4.3 KB, read every iteration | performance 6 | Informational | for-author | 2026-11-25 row on the skill's size | Won't-Fix: splitting the skill is its own work |
| C6 | "Starts at once" had no test that the fix brief can be dispatched | api-consistency 5 | Minor | for-author | — | ✅ Fixed 51662a3f |
| C7 | Two places still said one step 10 land | api-consistency 7 | Minor | for-author | — | ✅ Fixed 51662a3f |
| C8 | The stop's kill did not say the group and session must be the check's own | security 3 | Informational | for-author | — | ✅ Fixed 51662a3f |
| C9 | Exit 0 also covers a run with `bats` missing | security 4 | Informational | for-orchestrator-synthesis | — | Deferred: `scripts/health-check.sh` is out of scope; listed for the cycle in the research doc |

---

## ↩️ Considered Overrides

| Override (PR ref / Date) | Prior finding | Original → Override | Reason | This run's treatment |
|---|---|---|---|---|
| `feat/build-loop-u4b2` / 2026-10-13 | The dispatch count is written in a second land and lost if the session ends first | 🟡 → Defer | A documented residual | Inherited: step 10's first land stays directly after the dispatch |
| `feat/dev-cycle-owner-facing-fixes` / 2026-11-25 | The skill grew past 100 KB | 🟢 → Defer | Splitting it is days of work | Inherited as C5 |

---

## ✅ Confirmed Good

| Item | Verdict | Evidence | Source | Legibility-target |
|---|---|---|---|---|
| The gate takes a result on the last block's landed `10.` line and refuses a changed `1.` line | ✅ Confirmed | `scripts/build-loop.sh:2792` — "function kept(l) { return l !~ /^(9\. land\|10\. dispatch):/ }" | Fact-check 7, 22 (executed) | for-orchestrator-synthesis |
| Three lands of one branch read as `chore` | ✅ Confirmed | the new case in `test/scripts/build-loop-orchestrator.bats` — "-eq 3" | Fact-check 8 (executed) | for-orchestrator-synthesis |

---

## ⚠️ Unverified Findings

All findings' evidence resolved.

---

## ⏭️ Skipped Core Critics

All core critics ran; no skips applied.

---

## 🧩 Composition check

| Cluster | File / lines | Fragments | Disposition |
|---|---|---|---|
| 1 | `skills/dev-cycle/SKILL.md:1477-1498` | A2, A3, A4, A5 | distinct defects: each states its own mechanism and fix |
| 2 | `skills/dev-cycle/SKILL.md:325` | A1, A8 | distinct defects: when the line is added, and what it must say |

---

To pass review: all 🔴 items must be resolved. All 🟡 items must be either fixed or
carry a qualifying author note (a discoverable TODO or a concrete revisit trigger; see
"Qualifying author note" in `skills/code-review/references/rubric.md`). 🟢 items are optional.
