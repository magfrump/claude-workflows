Commit: 01a51fe6

# Performance Review — feat/git-exec-state-accept-rule (final confirming pass)

**Scope:** `git diff refs/heads/main...HEAD -- . ':!docs/reviews'` at HEAD 01a51fe6 (commits c0072034, 3797b4fa, e898d91d). This pass focuses on what e898d91d changed in `scripts/lib/git-exec-state.sh` (ges_filed's `-S` to `-G`, GES_OK_AWK's close-line strip, ges_ids' folding, GES_ENTRY_AWK's "quoted" refusal, ges_files' "none" contract) and re-checks pass 1's two findings.
**Date:** 2026-12-10
**Based on:** the k=3 code-fact-check at 01a51fe6 (shared context of this pass), and pass 1's report `docs/reviews/performance-review-2026-12-10-git-exec-state-accept-rule-p1.md`

## Data Flow and Hot Paths

`scripts/dev-cycle.sh --git-exec-baseline Q-NNN` runs `ges_run ges_baseline` once, when the owner accepts a changed git exec state. That is rare: about once per accepted change, never per digest and never in a loop. Path temperature: **cold** throughout, because it is a one-shot CLI mode. The digest's section 7c (`ges_section`) still calls none of the accept-rule code.

The call order is unchanged since pass 1: check_answer, ges_entry over both questions files, ges_filed (history walk plus 2-3 `ges_at` reads), GES_ADDED_AWK, ges_files (answers_index plus 27 answers-file reads), and the snapshot and hash only after that.

Measurements were taken on this host (16 cores, WSL2) on 2026-12-10, against refs/heads/main 4d7dacc0. That is the same main commit as pass 1, so the numbers compare directly. Load average was 0.77. End-to-end runs used the worktree's `scripts/dev-cycle.sh` inside a `--shared` scratch clone under the perf scratch dir, so no baseline could reach /workspace's git dir. None was written, in the clone or in /workspace.

| Step (main 4d7dacc0, 656 touching commits) | Pass 1 (`-S`) | This pass (`-G`) |
|---|---|---|
| History walk alone, Q-451 / Q-001 (3 runs each) | 0.26-0.28 s | 0.50-0.52 s |
| Same walk at d4dc1d44 (2026-11-06, about half the history) | 0.067 s | 0.126 s |
| `--pickaxe-regex -S` with the same anchored pattern (for comparison) | — | 0.35 s |
| End-to-end, declined at GES_ADDED_AWK (Q-451, Q-200) | 0.60 s | 0.82-0.86 s |
| End-to-end, through ges_files to the missing-hash refusal (Q-448; 5 runs) | 0.97 s | 1.18-1.24 s |

Both walks return the same candidates today: 2 for Q-451, Q-200 and Q-448, and 3 for Q-001. The `-G` and `--pickaxe-regex -S` lists were identical for Q-451 and Q-001.

## Findings

#### ges_filed's history walk now uses `git log -G`: about 1.9x the cost of pass 1's `-S`, with the same quadratic growth

**Severity:** Low
**Location:** `scripts/lib/git-exec-state.sh:175`
**Evidence:**
> `  mapfile -t cs < <(git log --no-textconv --no-ext-diff --format=%H -G"^### $GES_ID([[:blank:]]|\$)" "$MAIN_SHA" -- docs/working/questions.md docs/working/questions-archive.md && echo ok)`
**Move:** Ask "what's the size of N?" / asymptotic behavior / work moved to the wrong place
**Classification:** Macro (the cost is a text diff of both questions files for every touching commit, so it grows with commits × archive size) / Cold path (one-shot `--git-exec-baseline`)
**Confidence:** High
**Baseline:** 0.50-0.52 s wall for this `git log -G` over 656 touching commits at main 4d7dacc0, measured 2026-12-10 in this review. Pass 1's `-S` took 0.27 s on the same commit.
**Legibility-target:** for-author

`-S` only counts occurrences in each pre-image and post-image blob. `-G` runs a full xdiff of the 1.5 MB archive blob for every one of the 656 commits and matches the regex against each changed line, which costs more. That accounts for the whole end-to-end change: +0.25 s on both a decline (0.60 to 0.85 s) and a ges_files run (0.97 to 1.22 s). The growth shape is unchanged. At half the history (d4dc1d44) the walk took 0.126 s, so doubling the history cost about 4x, the same as `-S` (0.067 to 0.27 s). At pass 1's growth rate the walk crosses about 2 s in roughly a month and several seconds in a quarter. That is still harmless for a one-shot owner-run CLI call, but it is now the largest single cost in the mode. The switch was made for correctness: it lists only commits that add or remove an anchored `### ID` heading line, and it ends the Q-100/Q-1000 substring match. This review does not second-guess that. `--pickaxe-regex -S` with the same anchored pattern took 0.35 s and listed the same commits today. Its semantics differ, though: it fires on a change in the match count, not on any added or removed line, so it would miss a heading that moves within one file. It is a fallback to weigh, not a drop-in.

**Recommendation:** No change before merge. Keep this item with the existing override-log forward note on check_brief's `git log -G` (same unbounded-history pattern). When it starts to matter, bound the walk by the entry's `**Opened:**` date (`--since` a day earlier, for the TZ rider), or by an archive split. Re-time it against 0.51 s at the next dev-cycle performance check.

#### The answers files are still read three times per call: check_answer's answers_index cache dies in its subshell (carried from pass 1)

**Severity:** Informational
**Location:** `scripts/lib/git-exec-state.sh:207`, `scripts/lib/git-exec-state.sh:187-192`
**Evidence:**
> `  out="$(check_answer "$1")"` (git-exec-state.sh:207)
>
> `  local ents=() e p; answers_index || { echo "$ANS_WHY"; return 2; }` (git-exec-state.sh:187)
>
> `    main_file "$p" "$(printf 'BEGIN { id = "%s" }' "$1")$GES_OK_AWK$GES_FILE_AWK" || { echo "$FILE_WHY"; return 2; }` (git-exec-state.sh:192)
**Move:** Count the hidden multiplications
**Classification:** Micro (a constant re-read of 27 files, growing only with the number of answers files) / Cold path (one-shot CLI mode)
**Confidence:** High
**Baseline:** answers_index cold 0.187 s, measured 2026-12-10 in pass 1 on main 4d7dacc0. This pass's Q-448 vs Q-451 end-to-end gap is 0.37 s (1.22 s vs 0.85 s), consistent with ges_files' 0.35-0.38 s from pass 1.
**Legibility-target:** for-author

e898d91d changed only ges_files' return contract (it now prints "none" and exits 0), not its reads. check_answer still runs in `$(...)`, so its answers_index cache is lost. ges_files then rebuilds the cache, and reads every answers file again with GES_FILE_AWK. About 0.19 s of this is avoidable. In a one-shot call it does not matter.

**Recommendation:** Optional, as in pass 1. Call `answers_index` once in ges_baseline's shell before `check_answer` so that both later calls hit the cache. Not worth a fix round on its own.

## Endorsements

- e898d91d's other changes add only per-line constant work inside the existing awk passes: one strip `sub` in ges_ok, a single `gsub` over runs of `-` and bytes \200-\377 in ges_ids, and one fenced-heading comparison in GES_ENTRY_AWK. No pass, process or git call was added. [read: scripts/lib/git-exec-state.sh:115-135]
- The cheapest-decline-first ordering still holds. A decline at GES_ADDED_AWK (Q-451, Q-200) finished in 0.82-0.86 s and never reached ges_files or the working-tree snapshot. A run that reached ges_files (Q-448) took 1.18-1.24 s, measured end-to-end in this pass. [read: scripts/lib/git-exec-state.sh:205-235]
- The candidate count after the walk did not grow with the switch. `-G` lists 2-3 commits per ID today, the same as `-S`, and each is followed by at most one `ges_at` per parent. [read: scripts/lib/git-exec-state.sh:174-183]

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | ges_filed's `git log -G` walk costs 0.51 s (1.9x pass 1's `-S`) and still grows quadratically with history | Low | `scripts/lib/git-exec-state.sh:175` | High |
| 2 | Answers files read three times per call; answers_index cache lost in check_answer's subshell (carried) | Informational | `scripts/lib/git-exec-state.sh:187-207` | High |

## Overall Assessment

The accept rule remains a rare, cold, one-shot path. End to end it now measures 0.82-1.24 s, up from 0.60-0.97 s in pass 1. The whole +0.25 s comes from the `-S` to `-G` switch, which was made for correctness. Nothing here blocks the merge. The one structural item is still the history walk. Its cost grows quadratically with the questions files' history, and it now starts from a constant about twice as high. It belongs with the check_brief `git log -G` forward note, and it can be fixed in place with an Opened:-date bound when it starts to matter. The duplicated answers-file reads are a constant cost and need no fix. No further profiling is needed beyond re-timing the 0.51 s walk at the next performance check.

## Goal-Alignment Note
- Success criterion (restated verbatim): A markdown report saved to docs/reviews/performance-review-2026-12-10-git-exec-state-accept-rule-final.md in that worktree (first line "Commit: 01a51fe6"), structured per the performance-reviewer skill, every finding with Severity, Location, verbatim Evidence, Confidence and Legibility-target, ending with the Goal-Alignment Note.
- Answered: yes. The `-G` change was measured directly: the walk alone, the walk at half history, and end-to-end on the same main commit as pass 1.
- Out of scope: the snapshot and scan cost (c0072034, reviewed in earlier dispatches); the fact-check's behavioural Incorrect (ges_baseline writes the baseline through row 17 while the entry is OPEN), which is a correctness item; whether `-G` or `--pickaxe-regex -S` gives the right candidate semantics.
- Escalate: nothing.
- Decisions I made: compared against pass 1's numbers because refs/heads/main is still 4d7dacc0. I ran `--git-exec-baseline` only in a `--shared` scratch clone and confirmed that no `cw-git-exec-state` file was written there or in /workspace. I kept "quadratic" as the label on the strength of two time points plus the structure, as pass 1 did.
