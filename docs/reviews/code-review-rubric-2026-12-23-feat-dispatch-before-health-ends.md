Commit: 69c600ea
Loop closed at 69c600ea
Fact-check runs: 1, 3

# Code Review Rubric

**Scope:** main...HEAD (full branch) | **Reviewed:** 2026-12-23 | **Status: ✅ PASSES REVIEW**

- **Pass 1** (`--loop-pass`, at 88904037): one fact-check run, then security, performance and API consistency in parallel. Rows A1 to A9 and C1 to C9.
- **Pass 2** (final, full branch): three fact-check runs at 3b78ec0e. Their findings (A10, A11, C10) were fixed in bbd41a48, and the three critics read that commit: nothing red or amber (C11 to C15). Their two text findings were fixed in 69c600ea. A fourth fact-check run then checked both fix commits and the claims the critics endorsed.
- **After the last review:** 2572ad86 changes three phrases that run asked for. Only the pinned tests cover it.

Architecture review was not run: the record's shape changes by a few line forms, which the API-consistency critic covered. Each pass gave every agent the same shared file to read.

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
| A10 | After a refused result land, step 10 did not find the fix brief to dispatch first, and step 0.3 did not name the case | Consistency | Mostly accurate | fact-check 21, 28 | for-author | — | ✅ Fixed | bbd41a48 |
| A11 | Step 9's list of readers left out step 0.1, the template said MAIN where step 1 says W, and the research doc miscounted its tests and suites | Docs | Stale | fact-check 9, 10, 16, 19, 20 | for-author | — | ✅ Fixed | bbd41a48 |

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
| C10 | 51662a3f's message says the slow set takes the lock "for at most an hour"; the hour bounds the wait | fact-check 27 | Informational | for-author | — | Accepted-immutable: a commit message; the documents are right |
| C11 | A release entry was silent about unchecked code when no check had started | security final 1 | Low | for-author | — | ✅ Fixed 69c600ea, 2572ad86 |
| C12 | After a red fast set, the slow set can wait up to an hour for the lock before the fix brief goes out | performance final 1 | Low | for-orchestrator-synthesis | — | Won't-Fix: bounded, and it ends loudly. Shorten the wait if the watch shows it happening |
| C13 | The slow-set line fixes `--jobs 8`, where the check lowers it to the core count | performance final 2 | Informational | for-author | — | Won't-Fix: this machine has 16 cores. Revisit on one with fewer than 8 |
| C14 | Step 9's list of lines read from old blocks left out the `0.` line | api-consistency final 1 | Minor | for-author | — | ✅ Fixed 69c600ea |
| C15 | The watch on briefs marked for review by choice (Q-482) counts `8.` lines only | api-consistency final 2 | Minor | for-orchestrator-synthesis | — | Deferred: the watch file is the cycle's to edit; the new pattern is in the research doc |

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
| No recorded state lets a red, missing or refused result skip the next check | ✅ Confirmed as text | `skills/dev-cycle/SKILL.md:498` to `:507`, fourteen cases tried | Security final; fact-check (submitted) 20 | for-orchestrator-synthesis |
| A refused result's commit merges into the next iteration and lands | ✅ Confirmed | `test/scripts/build-loop-orchestrator.bats:1135` | Fact-check (submitted) 18 (executed) | for-orchestrator-synthesis |
| Three lands of one branch read as `chore` | ✅ Confirmed | the new case in `test/scripts/build-loop-orchestrator.bats` — "-eq 3" | Fact-check 8 (executed) | for-orchestrator-synthesis |

---

## ⚠️ Unverified Findings

All findings' evidence resolved. The critics' endorsed claims were checked: seven Verified, one Mostly accurate in its submitted wording only (`code-fact-check-report-2026-12-23-feat-dispatch-before-health-ends-submitted.md`, claims 17 to 24).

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
