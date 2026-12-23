Commit: 628d7ae5
Fact-check runs: 1, 3

# Code Review Rubric

**Scope:** main...HEAD (full branch) | **Reviewed:** 2026-12-23 | **Status: 🟡 CONDITIONAL PASS** — every row fixed; a last pass over the fixes is next

Iteration 1 of 3 (`--loop-pass`): one fact-check run at 9eb17b46, then the security and performance critics, in parallel, at 9d0ab767, which already held the fact-check's fixes. All read one shared block.

Iteration 2 of 3 (full branch): three fact-check runs at 628d7ae5, saved as `-r1`, `-r2` and `-r3`. One found A7, so this could not be the closing pass. The security and performance critics read the commit that fixes it.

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
| A7 | After TERM to bats alone, T88 could keep its `sleep 300`, and wait on it, for up to 300 s: bats had deleted the file with its PID. The doc said nothing was left | Tests | Incorrect (doc and test helper) | Pass 2 fact-check, run 1, 14b; runs 2 and 3 verified it, so contested | for-author | — | ✅ Fixed | The PID is in a shell variable; 52 runs left nothing |
| A8 | The research doc's plan said "one commit" | Docs | Stale | Pass 2 fact-check, run 2, 26 | for-author | — | ✅ Fixed | The count is gone |
| A9 | T92 also skips without python3's `ctypes`; the doc and db6ed989's message did not say so | Docs | Mostly accurate | Pass 2 fact-check, all runs | for-author | — | ✅ Fixed in the doc | The commit message stands |
| A10 | The doc's 1.7 s was measured before T92 had its second process | Docs | Mostly accurate | Pass 2 fact-check, run 3, 24 | for-author | — | ✅ Fixed | |
| A11 | The scan leaves out the installer's own ancestors and descendants; the doc said every process | Docs | Mostly accurate | Pass 2 fact-check, run 1, 17 | for-author | — | ✅ Fixed | |
| A12 | 62197a5a's message says the skip prints the errno; it prints the error's text | Commit message | Mostly accurate | Pass 2 fact-check, run 3, 30b | for-author | — | Accepted | Commit messages are not rewritten here |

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
