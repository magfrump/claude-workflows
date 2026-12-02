Commit: 5babd00c
Fact-check runs: 1, 1, 3

# Code Review Rubric

**Scope:** `feat/land-carries-safe-edits`; pass 3, the final confirming pass (no `--loop-pass`), read the whole branch `e01e519c..5babd00c`; pass 2, a loop pass, read `789e3c90..28899245` (pass 1's fixes: 6 files, 103 insertions, 27 deletions); pass 1, a loop pass, read the whole branch `e01e519c..789e3c90` (5 files, 176 insertions, 17 deletions) | **Reviewed:** 2026-12-01 | **Status: 🟡 CHANGES REQUESTED** (pass 3: 2 ambers, A10 fixed and A11 fixed, so another confirming pass follows; pass 2: 2 ambers, A8 an accepted residual and A9 fixed; pass 1: 7 ambers, 6 fixed, 1 deferred by the brief)

**Pass 3** (`/code-review` at `5babd00c`, full branch, the final confirming pass): three fact-check replicates (Opus), merged most-severe-wins: 38, 41 and 41 claims; 0 Incorrect in all three; 1 Stale (A11, 3/3); Mostly accurate: the "unreachable blob" wording (3/3, C14), C9's message (3/3, now precise), the rename-or-copy refusal missing from the header and the `edits` comment (2/3, C15), research doc "first" (2/3) and the skill sentence's unmerged case (1/3), all fixed; Unverifiable: pass 1 and 2 counts and the mutation result (uncommitted reports), "about 3 ms", the bare-repository refusal. Then security, performance and api-consistency (Opus), after the fact-check this time. Security: one Medium (A10), one Informational (C16). Performance: one Informational (C17); measured the archive run at about 55 ms and d6's two calls at about 6.5 ms. API: one Minor (C18), three Informational (C19). No contextual critic's trigger matched. No Stage 2.5: the routed endorsements (paths reach git as argv after `--`; the archive run writes only under GATE_TMP) were verified by fact-check replicate 2's claim 41, and the perf critic's 3 ms one stays unverified. Tokens, pass 3: fact-check 150,945, 157,064, 137,885; security 124,315; performance 97,347; api-consistency 106,045; 773,601 in all.

**Pass 2** (`/code-review --loop-pass` at `28899245`; the range from this file's stamp): one fact-check run (Opus), 30 claims: 26 Verified, 3 Mostly accurate, 1 Unverifiable (pass 1's token and claim counts, from uncommitted reports), 0 Incorrect or Stale; mutations confirmed the new bats cases kill the fixes' removal. Then security, performance-free (see Skipped Core Critics) and api-consistency (Opus). Security: pass 1's finding 2 closed for honest slips; finding 1 narrowed to a window of a few git calls (A8); two Informational. API: two Minor on d6's new variable check, two wording notes. Departure: the critics were dispatched alongside the fact-check, not after it, so they read pass 1's rubric instead of pass 2's fact-check. Tokens, pass 2: fact-check 132,958; security 121,756; api-consistency 115,006; 369,720 in all.

**Pass 1** (`/code-review --loop-pass` at `789e3c90`; full-branch scope because the loop had no earlier rubric): one fact-check run (Opus), 28 claims: 18 Verified, 5 Mostly accurate, 1 Stale, 4 Incorrect (all comment or doc text; no behavioural red, so no short-circuit). Then security, performance and API-consistency (all Opus), in parallel. No contextual critic's trigger matched (tests change with the source; 5 files, under 500 lines; implementation inside existing modules). No Stage 2.5 on a loop pass: routed endorsement claims are pending execution verification. Tokens, pass 1: fact-check 161,891; security 113,678; performance 93,420; api-consistency 102,306; 471,295 in all.

**Departures.** Delivery: every agent read one shared context file and the diff from the session's scratchpad (self-read of a prepared diff; the enclosing `scripts/build-loop.sh` is far over the inline budget). Reports came back as the agents' final messages and are not committed. The override-log scan was this session's own.

**Considered overrides.** Override-log rows of 2026-10-10 for `feat/build-loop-u3a2` (W's own sparse, ignoreCase or symlinks config not checked; a planted `core.bare`; separate-git-dir layouts refuse) touch `land`; the security critic's untested candidates name the first again and it stays as that row decided. No row was re-filed.

## 🔴 Must Fix

None.

## 🟡 Must Address

| ID | Finding | Category | Severity | Source | Location | Legibility | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|---|
| A10 | The archive rule judged each questions file on its own: a merge that changes only `questions-archive.md`, while the owner had run `questions.sh archive`, restored that file and carried the edited `questions.md`, so the moved entries were in neither file. | Security (data loss) | Medium | security 1 (pass 3; executed) | `scripts/build-loop.sh` `edits`, `recoverable` | for-author | — | ✅ Fixed | `edits` refuses, naming them, when `questions-archive.md` is restored by the archive rule and an edited `questions.md` or `watching.md` is not restored; bats case (fails without the fix). Divergent design of three options in the research doc. |
| A11 | A2's author note still said four variables and four bats loops. | Docs (rubric record) | Stale | fact-check r1 4, r2 4, r3 4 (pass 3) | this rubric, A2 | for-author | — | ✅ Fixed | A2 now points at C10. |
| A8 | A save between the second hash and `checkout-index` is still overwritten; git has no compare-and-swap for work-tree files. | Security (TOCTOU, residual) | Medium | security 1 (pass 2) | `scripts/build-loop.sh`, the restore loops in `land` | for-author | — | Accepted residual | Stated in the research doc's Residuals; the window is now a few git calls, and a save before it refuses. |
| A9 | The Failure-pattern skip line said "commits" for one commit; the H2 note's "as before" was loose. | Docs | Mostly accurate | fact-check 9, 15b (pass 2) | research doc | for-author | — | ✅ Fixed | The second fix commit makes "commits" true; the H2 note says what the old message's case asserted. |
| A1 | `recoverable` hashes W's file once; the merge commit, the state gate and (on the questions path) a whole `questions.sh archive` run come before `checkout-index -f`, which then overwrites without comparing again. An owner's save in that window is lost, and its bytes are in no object. | Security (TOCTOU) | Medium | security 1; performance 1 | `scripts/build-loop.sh` `recoverable` and the restore loop in `land` | for-author | — | ✅ Fixed (narrowed: A8) | The restore hashes each file again with `-w` (archive-rule bytes become a blob no ref reaches, until gc) and refuses on a mismatch with the first hash, all before any `checkout-index` (pass 2, security 3); bats case with a shim writing the file before the merge commit. |
| A2 | A stray `GIT_WORK_TREE` or `GIT_DIR` in the caller's shell gets past d6's main-worktree refusal: the git dir differs from the common dir while questions.sh writes the main checkout's toplevel. | Security (bypass of an honest-slip guard) | Medium | security 2 | `scripts/d6.sh`, the new check | for-author | — | ✅ Fixed | d6.sh refuses questions.sh and dev-cycle.sh when a stray GIT_* variable is set; pass 2 widened it to the five `stray_vars` names, set or empty (C10). |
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
| C9 | An intent-to-add file at an added path is refused before any write: with the "untracked or ignored" message when its bytes are the landed blob, else with the tracked-edits message. | fact-check 14; pass 3 r1 8, r2 10, r3 8 | Mostly accurate | for-author | — | Won't-Fix: refused before any write |
| C14 | "Unreachable blob" held only on the archive rule; on the landed-blob rule the `-w` write is the merge tree's own blob. | fact-check r1 14, 28; r2 3, 11, 17b, 31b; r3 15, 30 (pass 3) | Mostly accurate | for-author | — | Fixed in the comment, the research doc and A1 |
| C15 | The `--merge` carry sentence, its refusal list and the `edits` comment left out that a rename or copy whose source the merge changes refuses, named by its destination; the research doc said "first" and its skill sentence left out the unmerged case. | fact-check r1 26, 27; r3 25b, 19; r2 21, 24 (pass 3) | Mostly accurate | for-author | — | Fixed |
| C16 | An index change by the owner between the status read and `checkout-index` writes the staged bytes, not HEAD's; the fast-forward then refuses; nothing is lost. | security 2 (pass 3) | Informational | for-author | — | Residual stated in the research doc |
| C17 | Each archive-rule restore keeps a loose blob, about 440 KB for today's archive file, until gc. | performance 1 (pass 3) | Informational | for-author | — | Won't-Fix: the copy A1 keeps on purpose |
| C18 | d6's stray-variable refusal said "another checkout", not build-loop.sh's "another repository, work tree, index or object store". | api-consistency F1 (pass 3) | Minor | for-author | — | Fixed: the same clause, then "; unset it" |
| C19 | d6's list is a copy of `stray_vars` with nothing to catch drift; the ok branch did not say restored lines come before the path lines; no test covers restored lines after a refusal; "if any was" was ambiguous. | api-consistency F2, F3, F4 (pass 3) | Informational | for-author | — | Wording fixed (F3, F4); the drift check and the refusal-after-restore case Won't-Fix (no consumer parses either; the code was read in three fact-check replicates) |

## ✅ Confirmed Good

None asserted on a loop pass: the critics' routed endorsement claims (paths reach git as argv after `--`; the archive run writes only under GATE_TMP) are pending execution verification.

## ⏭️ Skipped Core Critics

- Departure, pass 3: the critics read a merged summary of the three fact-check replicates the session wrote (review3/factcheck-merged.md in the scratchpad), not the three reports.
- performance-reviewer, pass 2: no evidence in its domain in the delta beyond pass 1's measured costs (one more `hash-object` per restored path, about 3 ms; pass 1, performance 2).

## 🧩 Composition check

- `scripts/build-loop.sh` `recoverable` and the restore loop (fact-check 5b/16b, security 1, performance 1): composed → A1. One root: the restore trusted an earlier hash and stored nothing it overwrote; hashing again with `-w` just before `checkout-index` fixes both. A3 follows from it.
- `scripts/d6.sh` new check (security 2, api-consistency F4): distinct defects (a bypass, a message wording).
