Commit: 9d0ab767
Fact-check runs: 1

# Code Review Rubric

**Scope:** main...HEAD (full branch) | **Reviewed:** 2026-12-23 | **Status: 🟡 CONDITIONAL PASS** — every row fixed; the confirming pass is next

Iteration 1 of 3 (`--loop-pass`): one fact-check run at 9eb17b46, then the security and performance critics, in parallel, at 9d0ab767, which already held the fact-check's fixes. All read one shared block.

---

## 🔴 Must Fix

None.

---

## 🟡 Must Address

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | An installer that refuses only when it can read no other process passed T91 and T92; the research doc called that loss a fact about the kernel | Tests | Incorrect (doc) | Pass 1 fact-check 12b | for-author | — | ✅ Fixed | 9d0ab767: T92 has a second process the installer can read |
| A2 | The research doc said T94 printed nothing in one log; it printed its second install | Docs | Incorrect (doc) | Pass 1 fact-check 8b | for-author | — | ✅ Fixed | 9d0ab767 |
| A3 | The 58 s run was said to be alone; another run of the file overlapped it | Docs | Incorrect (doc) | Pass 1 fact-check 15b | for-author | — | ✅ Fixed | 9d0ab767 |
| A4 | `in_landlock`'s comment said only alpha has other syscall numbers; MIPS has too | Docs | Incorrect (comment) | Pass 1 fact-check 28 | for-author | — | ✅ Fixed | The sentence is gone |
| A5 | `in_landlock`'s comment left out that the domain refuses renames and links between directories | Docs | Mostly accurate | Pass 1 fact-check 25 | for-author | — | ✅ Fixed | 9d0ab767 |
| A6 | Seven loose statements in the research doc | Docs | Mostly accurate | Pass 1 fact-check 2, 4, 6, 15c, 18, 19, 20 | for-author | — | ✅ Fixed | 9d0ab767 |

---

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | Any failure to create the Landlock ruleset became a skip, a broken helper included | security 1 | Low | for-author | L844 | ✅ Fixed: only three errors skip |
| C2 | Another session's command line holding `BLESS-STUB` could fail T91 and T92 | security 2, performance 1 | Low | for-author | — | ✅ Fixed: both check that nothing was staged |
| C3 | T92 did not catch an installer that asks who owns a file in the `/proc` directory instead of the directory | security 3 | Low | for-author | — | ✅ Fixed: T92 checks that the line is there |
| C4 | The wait for the started process fell from 60 s to 10 s | performance 2 | Low | for-author | L844 | ✅ Fixed: 60 s, and it ends at once if the process dies |
| C5 | A failing T91 or T92 prints other processes' command lines | security 4 | Informational | for-author | — | Won't-Fix: the critic asks for no change, and T91 did so before |
| C6 | T92's time grows with the number of processes | performance 3 | Informational | for-author | L199 | ✅ Fixed: the research doc says so |

Declined rows stay here: a self-merge branch cannot edit `docs/reviews/override-log.md`.

---

## ↩️ Considered Overrides

Scan: pre-filter, 78 of 1114 rows

| Override (PR ref / Date) | Prior finding | Original → Override | Reason | This run's treatment |
|---|---|---|---|---|
| `review/q086` / 2026-09-28 (L111) | `bats --jobs N` also runs one file's tests side by side, so this file may flake | 🟢 Consider → Defer | revisit when the gate runs in parallel | This change removes the flake it foresaw |
| `feat/run-tests-jobs` / 2026-09-30 (L199) | The `/proc` scan slows as the process count grows; if the file flakes under `--jobs`, stub the scan | 🟡 → Acknowledged | measured | Departed from: the brief wants the real scan kept in every other test |
| `feat/q102-parallel-gates` / 2026-10-14 (L844) | T92 skipped under load, and a skip passes the gate | 🟡 → Fixed | wait up to 60 s, then fail | Kept: C1 and C4 |

---

## ⏭️ Skipped Core Critics

| Critic | Reason | Signal |
|---|---|---|
| api-consistency-reviewer | No public surface | The diff is one bats file and docs |

---

## ✅ Confirmed Good

Written by the confirming pass.
