Commit: 956dae67
Loop-pass short-circuit: used at e7c918b7
Fact-check runs: 1, 3, 3

# Code Review Rubric

**Scope:** `main...fix/spend-figures-one-meaning`, full branch (pass 3, the last and a confirming one; passes 1 and 2 were at e7c918b7 and a6310a79) | **Reviewed:** 2026-12-29 | **Status: ✅ PASSES REVIEW** — sampled review; absence of findings is not an attestation

Iteration 3 of 3. The loop ended on exit 3 of the review-fix loop: the last pass's findings are fixed in 5cbfb689, and no pass read those fixes (about 10 changed code lines and one sentence of step 7). The lite drift check read them and found nothing. Pass 2's reports are in the history at aa748b56 under the same names.

---

## 🔴 Must Fix

| # | Finding | Domain | Severity | Source | Location | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|---|---|
| R1 | Three made-up folder layouts give a plain total that is low: a second folder with only the agent's log, one with only an agent it started, and one with an unfinished record and no log beside a finished one | Correctness | Incorrect (high confidence) | Pass 1, fact-check claim 1 | `scripts/loop-spend.py`, `find_tree` and `read_agent` | for-author | — | ✅ Fixed in a6310a79 |
| R2 | Two folders both mark an agent finished and one of its logs is empty: a plain total, where the old script printed `?` | Correctness | Incorrect (high confidence) | Pass 2, fact-check r3 claim 1 | `scripts/loop-spend.py`, `read_agent` | for-author | — | ✅ Fixed in aa748b56 |

---

## 🟡 Must Address

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | The research doc's Tests section is empty | Docs | Incorrect | Pass 1, fact-check claim 2 | for-author | — | ✅ Fixed in a6310a79 | — |
| A2 | The docstring's checks and its "all their folders" hold only in folders the script opens; its list of what passes unseen is short | Docs | Mostly accurate | Pass 1, fact-check claims 3 to 6; pass 2, all three runs | for-author | — | ✅ Fixed in aa748b56, partly in a6310a79 | — |
| A3 | The research doc's agent count does not match its own table, and it does not say what counts as a build | Docs | Mostly accurate, Unverifiable | Pass 1, fact-check claims 7 and 9 | for-author | — | ✅ Fixed in a6310a79 | — |
| A4 | A closed session's run with no marker waits for a later run; the search does not print the lock time the rule needs | Skill text | Mostly accurate | Pass 1, fact-check claim 8 | for-author | — | ✅ Fixed in a6310a79 | — |
| A5 | A comment says an unreadable record of ours is refused; one alone in another folder is skipped | Docs | Incorrect | Pass 2, fact-check r1 1, r2 1, r3 2 | for-author | — | ✅ Fixed in aa748b56: the comment and docstring say so | — |
| A6 | The comment on the ID and the glob is out of date | Docs | Stale | Pass 2, fact-check r1 claim 3 | for-author | — | ✅ Fixed in aa748b56 | — |
| A7 | Step 8 drops a build whose tool count or minutes read `?` though its tokens are known | Skill text | Inconsistent | Pass 2, API consistency 1 | for-author | — | ✅ Fixed in aa748b56 | — |
| A8 | A second run logged in the old form, before the image release, reads as run 1's and is logged again | Skill text | Inconsistent | Pass 2, API consistency 2 | for-author | — | ✅ Fixed in aa748b56 | — |
| A9 | The research doc: final runs not there yet, "every build that ended that day", and what passes unseen | Docs | Incorrect, Mostly accurate | Pass 2, fact-check r1 2, r3 1 and 6 | for-author | — | ✅ Fixed in aa748b56 | — |
| A10 | The message of a6310a79 says every folder with a file of a started agent is opened; one with an unreadable record is not | Docs | Mostly accurate | Pass 2, fact-check r2 4, r3 5 | for-author | — | Accepted-immutable (commit message) | — |
| A11 | "A finished build loop": step 7 runs the script for every ended run | Docs | Mostly accurate | Pass 3, fact-check claim 1 | for-author | — | ✅ Fixed in 5cbfb689 | — |
| A12 | "Every build that had ended has its line" is true of the 2026-12-29 record only | Docs | Mostly accurate | Pass 3, fact-check claim 2 | for-author | — | ✅ Fixed in 5cbfb689 | — |
| A13 | The comment on cancelling compaction gaps names one of two ways | Docs | Mostly accurate | Pass 3, fact-check claim 3 | for-author | — | ✅ Fixed in 5cbfb689: the comment names both; the gap itself is old and not in real logs | — |

---

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | A momentary read failure becomes a build's permanent `?` | Security 1 | Low | for-author | — | ✅ Fixed in aa748b56: step 7 runs the script once more on a `?` (worded in 956dae67) |
| C2 | A deeply nested unrelated record stops every count | Security 2 | Informational | for-author | — | ✅ Fixed in aa748b56 |
| C3 | A folder that cannot be listed is passed over unmarked | Security 3 | Informational | for-author | — | ✅ Fixed in aa748b56: the docstring says so |
| C4 | Size is unclear when a brief was asked about twice | API consistency 3 | Minor | for-author | — | ✅ Fixed in aa748b56 |
| C5 | No value for the last context without a notification | API consistency 4 | Informational | for-author | — | ✅ Fixed in aa748b56 |
| C6 | The 80-line cap is under two days at the busiest pace seen | Performance 3 | Low | for-author | — | Won't-Fix |
| C7 | Every run reads the records of every session (0.06 s), and the search adds up to about 14 KB to a cycle's context | Performance 1 and 2 | Informational | for-author | — | Won't-Fix |
| C8 | An unnumbered line written by the older skill text for run 2 can be read as run 1's | Pass 3, API consistency 1 | Minor | for-author | — | ✅ Fixed in 5cbfb689: it is for the newest run printed above it |
| C9 | A record that appears while the script runs ends in a traceback | Pass 3, security 1 | Informational | for-author | — | ✅ Fixed in 5cbfb689 |
| C10 | A log row with a list where text belongs ends in a traceback | Pass 3, check of submitted claims, S2b | Informational | for-author | — | ✅ Fixed in 5cbfb689, with a test |
| C11 | Folders are read again for each newly found folder; the largest real case is two | Pass 3, performance 1 | Informational | for-author | — | Won't-Fix |

---

## ↩️ Considered Overrides

Scan: pre-filter, 305 of 1205 rows

No prior overrides matched this diff.

---

## ✅ Confirmed Good

| Item | Verdict | Evidence | Source | Legibility-target |
|---|---|---|---|---|
| Agents logged once keep their figures | ✅ Confirmed | old and new script over every real agent: 143 finished builds, 6 other builds and about 2,030 other agents the same, 0 different | Fact-check r1 22, r2 17, r3 22 | for-orchestrator-synthesis |
| Three finished builds logged in two folders match a separate count | ✅ Confirmed | raw totals 111,389,122, 123,954,709 and 37,777,398, to the token | Fact-check r1 23, r2 21, r3 22 | for-orchestrator-synthesis |
| No made-up layout counts anything twice, or gives a plain low total beyond what the docstring and one comment admit | ✅ Confirmed | about 70 layouts run against `scripts/loop-spend.py` | Fact-check r1 4, r2 3, r3 4 | for-orchestrator-synthesis |
| Arguments, line shape and exit codes are those of main, so either skill text can call either script | ✅ Confirmed | `scripts/loop-spend.py` `main`: the same argument test and exit codes; 61 of 61 sampled agents print the same bytes | Submitted claim S3 | for-orchestrator-synthesis |
| No message text or project folder name is printed for a malformed log | ✅ Confirmed | about 50 malformed files with marker strings; one exception, a record file with a non-UTF-8 name | Submitted claim S2a | for-orchestrator-synthesis |

---

## ⚠️ Unverified Findings

All findings' evidence resolved.

---

## ⏭️ Skipped Core Critics

All core critics ran; no skips applied. In pass 3 they started on a summary of the first two fact-check runs, before the third ended; the third added A13 only.

---

## 🧩 Composition check

| Cluster | File / lines | Fragments | Disposition |
|---|---|---|---|
| 1 | `scripts/loop-spend.py` `find_tree` | C9, C11 | no compound: C9 is a missing key, C11 is time |

---

To pass review: all 🔴 items must be resolved. All 🟡 items must be either fixed or carry a qualifying author note. 🟢 items are optional.

---

## Final runs

At 5cbfb689, the last commit that changes code, tests or the skill:

- `scripts/health-check.sh`: exit 0, "All checks passed.", 3,082 tests ok and none failing.
- `scripts/run-tests.sh` on `loop-spend.bats` and `build-loop-orchestrator.bats`: exit 0, 91 ok. An earlier run was cut off by a 175-second limit on a busy machine, with 88 ok and none failing.
- `scripts/hermeticity-lint --root .`: passes, as part of the health check and on its own. `scripts/confine-tests.sh --probe`: exit 3, "confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run."
- Old against new script over the real logs: no difference for any agent logged once.
- Size: 372 changed lines outside `docs/`.
