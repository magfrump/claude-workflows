Commit: 28899245
Fact-check runs: 1, 1

# Code Review Rubric

**Scope:** `feat/land-carries-safe-edits`; pass 2, a loop pass, read `789e3c90..28899245` (pass 1's fixes: 6 files, 103 insertions, 27 deletions); pass 1, a loop pass, read the whole branch `e01e519c..789e3c90` (5 files, 176 insertions, 17 deletions) | **Reviewed:** 2026-12-01 | **Status: 🟡 CHANGES REQUESTED** (pass 2: 2 ambers, A8 an accepted residual and A9 fixed; pass 1: 7 ambers, 6 fixed, 1 deferred by the brief)

**Pass 2** (`/code-review --loop-pass` at `28899245`; the range from this file's stamp): one fact-check run (Opus), 30 claims: 26 Verified, 3 Mostly accurate, 1 Unverifiable (pass 1's token and claim counts, from uncommitted reports), 0 Incorrect or Stale; mutations confirmed the new bats cases kill the fixes' removal. Then security, performance-free (see Skipped Core Critics) and api-consistency (Opus). Security: pass 1's finding 2 closed for honest slips; finding 1 narrowed to a window of a few git calls (A8); two Informational. API: two Minor on d6's new variable check, two wording notes. Departure: the critics were dispatched alongside the fact-check, not after it, so they read pass 1's rubric instead of pass 2's fact-check. Tokens, pass 2: fact-check 132,958; security 121,756; api-consistency 115,006; 369,720 in all.

**Pass 1** (`/code-review --loop-pass` at `789e3c90`; full-branch scope because the loop had no earlier rubric): one fact-check run (Opus), 28 claims: 18 Verified, 5 Mostly accurate, 1 Stale, 4 Incorrect (all comment or doc text; no behavioural red, so no short-circuit). Then security, performance and API-consistency (all Opus), in parallel. No contextual critic's trigger matched (tests change with the source; 5 files, under 500 lines; implementation inside existing modules). No Stage 2.5 on a loop pass: routed endorsement claims are pending execution verification. Tokens, pass 1: fact-check 161,891; security 113,678; performance 93,420; api-consistency 102,306; 471,295 in all.

**Departures.** Delivery: every agent read one shared context file and the diff from the session's scratchpad (self-read of a prepared diff; the enclosing `scripts/build-loop.sh` is far over the inline budget). Reports came back as the agents' final messages and are not committed. The override-log scan was this session's own.

**Considered overrides.** Override-log rows of 2026-10-10 for `feat/build-loop-u3a2` (W's own sparse, ignoreCase or symlinks config not checked; a planted `core.bare`; separate-git-dir layouts refuse) touch `land`; the security critic's untested candidates name the first again and it stays as that row decided. No row was re-filed.

## 🔴 Must Fix

None.

## 🟡 Must Address

| ID | Finding | Category | Severity | Source | Location | Legibility | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|---|
| A8 | A save between the second hash and `checkout-index` is still overwritten; git has no compare-and-swap for work-tree files. | Security (TOCTOU, residual) | Medium | security 1 (pass 2) | `scripts/build-loop.sh`, the restore loops in `land` | for-author | — | Accepted residual | Stated in the research doc's Residuals; the window is now a few git calls, and a save before it refuses. |
| A9 | The Failure-pattern skip line said "commits" for one commit; the H2 note's "as before" was loose. | Docs | Mostly accurate | fact-check 9, 15b (pass 2) | research doc | for-author | — | ✅ Fixed | The second fix commit makes "commits" true; the H2 note says what the old message's case asserted. |
| A1 | `recoverable` hashes W's file once; the merge commit, the state gate and (on the questions path) a whole `questions.sh archive` run come before `checkout-index -f`, which then overwrites without comparing again. An owner's save in that window is lost, and its bytes are in no object. | Security (TOCTOU) | Medium | security 1; performance 1 | `scripts/build-loop.sh` `recoverable` and the restore loop in `land` | for-author | — | ✅ Fixed (narrowed: A8) | The restore hashes each file again with `-w` (an unreachable blob until gc) and refuses on a mismatch with the first hash, all before any `checkout-index` (pass 2, security 3); bats case with a shim writing the file before the merge commit. |
| A2 | A stray `GIT_WORK_TREE` or `GIT_DIR` in the caller's shell gets past d6's main-worktree refusal: the git dir differs from the common dir while questions.sh writes the main checkout's toplevel. | Security (bypass of an honest-slip guard) | Medium | security 2 | `scripts/d6.sh`, the new check | for-author | — | ✅ Fixed | d6.sh refuses questions.sh and dev-cycle.sh when any of GIT_DIR, GIT_WORK_TREE, GIT_COMMON_DIR or GIT_INDEX_FILE is set; bats loops over the four. |
| A3 | The `recoverable` comment and the research doc said the archive rule's bytes are "bytes git holds"; they were only hashed, without `-w`. | Docs (comment) | Incorrect (high) | fact-check 5b, 16b; security 3 | `scripts/build-loop.sh` `recoverable` comment; research doc, Invariants | for-author | — | ✅ Fixed | True now through A1's `-w`; both texts say so. |
| A4 | The research doc said every new failure path has a bats case; the unmerged-path refusal and the restore refusal had none. | Docs | Incorrect (high) | fact-check 11b | research doc, Constraint check | for-author | — | ✅ Fixed | Cases added for both; the doc names the one reworded message without a case. |
| A5 | The research doc's line counts (+77/-11, 66 net) were wrong. | Docs | Incorrect (high) | fact-check 11c | research doc, Constraint check and the last line | for-author | — | ✅ Fixed | Counts taken from `git diff --numstat` after the fixes. |
| A6 | `land_cycle`'s comment said it prints "landed ..." or refuse lines; it now prints restored lines too. | Docs (comment) | Stale | fact-check 17 | `scripts/build-loop.sh` comment above `land_cycle` | for-author | — | ✅ Fixed | |
| A7 | The dev-cycle skill has no instruction to quote the new `restored` lines, and step 9 still says the land refuses while MAIN_WT has tracked edits. | API (consumer contract) | Inconsistent | api-consistency F1 | `skills/dev-cycle/SKILL.md` step 9 | for-author | — | Deferred | The brief (criterion 6) leaves the skill out on purpose; the research doc's "For the dev cycle" gives the sentence and the step 9 correction for the cycle to add before the image release. |

## 🟢 Consider

| ID | Finding | Source | Severity | Legibility | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | CHANGED's values are A/M/D/T, not A/M/D; "staged" refuses only at a changed path; a rename whose source the merge changes is named by its destination; refusals after a restore can also come from a later path or the check after the fast-forward. | fact-check 2, 6, 8, 14 | Mostly accurate | for-author | — | Fixed in the research doc |
| C2 | The `--land-cycle` header said "each file --merge restored"; the `--merge` header's refuse branch did not mention restored lines. | fact-check 12; api-consistency F2, F3 | Minor | for-author | — | Fixed |
| C3 | The d6 refusal stated the rule, not the fault. | api-consistency F4 | Minor | for-author | — | Fixed: "the current directory is in the main worktree (...); questions.sh runs only from a linked worktree" |
| C4 | questions.sh inherited `edits`'s loop stdin (the status file). | security 4 | Informational | for-author | — | Fixed: `< /dev/null` |
| C5 | When the archive rule restores questions.md and the merge leaves questions-archive.md alone, the moved entries sit in both files. | security 3 | Informational | for-author | — | Residual stated in the research doc; nothing is lost |
| C6 | The tracked-edit refusal lists several paths on one line; whether it joins the skill's `main-checkout-files` route is open. | api-consistency F5 | Informational | for-author | — | For the cycle, named in the research doc |
| C7 | Two or three forks per changed-path edit; `TREE:path` re-resolved where the raw listing has the blob id. | performance 2 | Informational | for-author | — | Won't-Fix: cold path, 0 to 3 paths |
| C8 | d6.sh makes two `rev-parse` calls where one would do. | performance 3 | Informational | for-author | — | Won't-Fix: a few ms per call |
| C10 | d6's variable check used four variables and a non-empty test, unlike `stray_vars`, and named none; its tail suggested changing directory. | api-consistency F1, F2; security 4 (pass 2) | Minor | for-author | — | Fixed: the five `stray_vars` names, `${!v+set}`, one refusal naming the variable and "unset it"; bats covers each, set and empty |
| C11 | `-w` blobs are unreachable and prunable; texts said "in the object store". | security 2 (pass 2) | Informational | for-author | — | Fixed in the comment and research doc |
| C12 | A refusal on a later path's changed bytes came after earlier paths were restored. | security 3 (pass 2) | Informational | for-author | — | Fixed: every path is hashed again before any restore |
| C13 | `--merge` header's refusal list changed subject; "as --merge's does"; the land_cycle comment overstated which refusals restored lines follow. | api-consistency F3, F4 (pass 2) | Minor | for-author | — | Fixed |
| C9 | An intent-to-add file at an added path is refused with the "untracked or ignored" message. | fact-check 14 | Mostly accurate | for-author | — | Won't-Fix: refused before any write; message predates the branch |

## ✅ Confirmed Good

None asserted on a loop pass: the critics' routed endorsement claims (paths reach git as argv after `--`; the archive run writes only under GATE_TMP) are pending execution verification.

## ⏭️ Skipped Core Critics

- performance-reviewer, pass 2: no evidence in its domain in the delta beyond pass 1's measured costs (one more `hash-object` per restored path, about 3 ms; pass 1, performance 2).

## 🧩 Composition check

- `scripts/build-loop.sh` `recoverable` and the restore loop (fact-check 5b/16b, security 1, performance 1): composed → A1. One root: the restore trusted an earlier hash and stored nothing it overwrote; hashing again with `-w` just before `checkout-index` fixes both. A3 follows from it.
- `scripts/d6.sh` new check (security 2, api-consistency F4): distinct defects (a bypass, a message wording).
