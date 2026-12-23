Commit: cbfac005
Loop closed at cbfac005
Fact-check runs: 1, 3, 3

# Code Review Rubric

**Scope:** main...HEAD (full branch) | **Reviewed:** 2026-12-23 | **Status: ✅ PASSES REVIEW** — no red; every amber row is fixed

Iteration 1 of 3 (`--loop-pass`): one fact-check run at 9eb17b46, then the security and performance critics, in parallel, at 9d0ab767, which already held the fact-check's fixes. All read one shared block.

Iteration 2 of 3 (full branch): three fact-check runs at 628d7ae5, saved as `-r1`, `-r2` and `-r3`. One found A7, which was fixed before any critic ran. Those three reports are in git history at cbfac005; iteration 3's three are there at d0e40d88. Only the merged report is kept as a file.

Iteration 3 of 3 (full branch, closing): the security and performance critics, then three fact-check runs, all at cbfac005. The critics ran first here, so they had iteration 2's fact-check, and the claims they wanted relied on went to iteration 3's. After it only the research doc's wording changed (A13 to A15).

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
| A13 | The doc said TERM to bats alone left the process before the helper; it only could | Docs | Mostly accurate | Pass 3 fact-check, claim 22 | for-author | — | ✅ Fixed | |
| A14 | The doc said bats' orphaned test always runs to its end; it can stop at a step that needs the deleted directory | Docs | Mostly accurate | Pass 3 fact-check, claim 40 | for-author | — | ✅ Fixed | |
| A15 | The doc's counter-evidence test forgot that T91 and T92 list T92's process on purpose | Docs | Mostly accurate | Pass 3 fact-check, claim 39 | for-author | — | ✅ Fixed | |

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
| C7 | T92 only checks that the ownership line is in the installer; a second, wrong filter added below it would pass | security 1, pass 3 | Low | for-author | — | Won't-Fix: showing it needs the hidden process this change removes. The test and the research doc say so |
| C8 | T92 passes an installer that stops listing unreadable processes once its scan has read another | security 2, pass 3 | Informational | for-author | — | Won't-Fix: the critic asks for no change |
| C9 | KILL to the test's shell in the first milliseconds, before `setpriv` has run, leaves its `sleep` for up to 300 s | performance 2, pass 3; fact-check claim 35 | Informational | for-author | — | Won't-Fix: its working directory is readable, so no other test is refused over it |
| C10 | 62197a5a's message says T92's skip prints the errno; it prints the error's text | fact-check, passes 2 and 3 | Mostly accurate | for-author | — | Won't-Fix: loose wording in one of this loop's own commit messages, which are not rewritten |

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

Each was run at cbfac005 by three fact-check runs.

| Claim | Fact-check |
|---|---|
| T92's process makes no other test's installer refuse | Claim 36, Verified |
| T92 fails when the installer skips every unreadable process, and when it refuses only if it read no other | Claim 33, Verified |
| A broken Landlock helper fails T92 and does not skip it | Claim 34, Verified |
| `start_bg` returns at once when `setpriv` or the directory is missing | Claim 37, Verified |
| T92s running at the same time do not break each other | Claim 38, Verified |

---

## ⚠️ Unverified Findings

None. Four statements have no log left (fact-check claims 13, 18, 24 and 41): job counts, loads and timings, and one watcher log.
