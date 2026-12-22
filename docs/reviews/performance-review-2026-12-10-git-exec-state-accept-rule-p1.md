Commit: 3797b4fa

# Performance Review — feat/git-exec-state-accept-rule (pass 1)

**Scope:** `git diff refs/heads/main...HEAD -- . ':!docs/reviews'`; focus on 3797b4fa's accept rule (`scripts/lib/git-exec-state.sh` lines 109-235: ges_entry, ges_at, ges_filed, ges_files, ges_baseline)
**Date:** 2026-12-10
**Based on:** docs/reviews/code-fact-check-report.md at 3797b4fa (k=1), as summarized in the pass's shared context

## Data Flow and Hot Paths

`scripts/dev-cycle.sh --git-exec-baseline Q-NNN` runs `ges_run ges_baseline` once. It runs when the owner accepts a changed git exec state, so it is rare: about once per accepted change, never per digest and never in a loop. Path temperature: **cold** throughout (a one-shot CLI mode). The digest's section 7c (`ges_section`) does not call any of the new accept-rule code.

Per call, the new reads are:
- **check_answer** (existing). It runs in a command substitution (`out="$(check_answer "$1")"`, :202), so its `answers_index` cache does not survive.
- **ges_entry** over both questions files at MAIN_SHA. The archive is 14,275 lines (1,576,476 bytes).
- **ges_filed**. One `git log -S"### ID"` over the default branch's history of the two questions files: 656 commits touch them, out of 5,947 on main. Then one `ges_at` per candidate commit and per parent: a `git cat-file` and an awk pass over the archive blob, about 14 ms each. There are 2-3 candidates per ID today (Q-001: 3, Q-200: 2, Q-451: 2).
- **ges_files**. One `answers_index` call, then one `main_file` (`ls-tree` + `cat-file` + awk) for each of the 27 answers files.
- The snapshot and hash (unchanged from c0072034).

Measured on this host (16 cores, WSL2) on 2026-12-10, against refs/heads/main 4d7dacc0. Library calls were sourced directly. End-to-end runs used a `--shared` scratch clone, so no baseline could be written to /workspace's common git dir (none was).

| Step | Wall time |
|---|---|
| `git log -S` alone | 0.27 s |
| ges_filed | 0.30-0.33 s |
| check_answer | 0.22-0.24 s |
| answers_index, cold | 0.19 s |
| ges_files' per-file loop with a warm cache | 0.19 s |
| ges_files as called (cold cache) | 0.35-0.38 s |
| End-to-end, declined at GES_ADDED_AWK (Q-451, Q-200) | 0.60 s |
| End-to-end, through ges_files to the missing-hash refusal (Q-448) | 0.97 s |

## Findings

#### ges_filed's pickaxe walk grows quadratically with the questions archive's history

**Severity:** Low
**Location:** `scripts/lib/git-exec-state.sh:170`
**Evidence:**
> `  mapfile -t cs < <(git log --no-textconv --no-ext-diff --format=%H -S"### $GES_ID" "$MAIN_SHA" -- docs/working/questions.md docs/working/questions-archive.md && echo ok)`
**Move:** Ask "what's the size of N?" / asymptotic behavior
**Classification:** Macro (cost is Σ of blob sizes over every touching commit, about O(commits × archive size)) / Cold path (one-shot `--git-exec-baseline`, once per accepted change)
**Confidence:** High
**Baseline:** 0.27 s wall for this `git log -S` over 656 touching commits at main 4d7dacc0, measured 2026-12-10 (this review). The same command at d4dc1d44 (2026-11-06, the 328th-newest touching commit, archive 5,933 lines) took 0.065 s.
**Legibility-target:** for-author

`-S` counts occurrences in the pre- and post-image blob of every commit that touches either path. It walks the whole history no matter which ID is asked, because the filing commit is usually the oldest candidate. The archive blobs alone sum to 122,057,206 bytes across their touching commits today. Twice the history cost four times the time: 0.065 s to 0.27 s over five weeks. That is the quadratic shape the structure predicts, because the archive grows with each commit. At this growth rate the walk reaches about 1 s in roughly a month and a few seconds in a quarter. That is still harmless for a one-shot CLI call, but it is the same unbounded-history pattern the 2026-10-05 override-log row notes for check_brief's `git log -G` (forward note, Consider). The candidate loop after it is negligible: about 14 ms per `ges_at`, with 2-3 candidates per ID. The substring match (fact-check (c)) adds candidates only once IDs reach Q-1000, where `### Q-100` also matches `### Q-1000`-`### Q-1009`. That costs one or two extra ges_at reads, not a scaling concern.

**Recommendation:** No change needed before merge. If the archive keeps growing, bound the walk by the entry's own `**Opened:**` date (for example `--since` one day before it, given the TZ rider fact-check (j) notes), or by the archive split if one is planned. Re-time it against the 0.27 s baseline at the next dev-cycle performance check.

#### The answers files are read three times per baseline call: check_answer's answers_index cache dies in its subshell

**Severity:** Informational
**Location:** `scripts/lib/git-exec-state.sh:202`, `scripts/lib/git-exec-state.sh:182-189`, `scripts/lib/dev-cycle-read.sh:1285`
**Evidence:**
> `  out="$(check_answer "$1")"` (git-exec-state.sh:202)
>
> `  local ents=() e p; answers_index || { echo "$ANS_WHY"; return 2; }` (git-exec-state.sh:182)
>
> `    main_file "$p" "$(printf 'BEGIN { id = "%s" }' "$1")$GES_OK_AWK$GES_FILE_AWK" || { echo "$FILE_WHY"; return 2; }` (git-exec-state.sh:187)
>
> `  [[ "$ANS_FOR" != "$MAIN_SHA" || -z "$MAIN_SHA" ]] || return 0` (dev-cycle-read.sh:1285)
**Move:** Count the hidden multiplications
**Classification:** Micro (a constant 27-file re-read, not growing with any loop) / Cold path (one-shot CLI mode)
**Confidence:** High
**Baseline:** answers_index cold 0.187 s, warm 0.000 s; ges_files' per-file loop 0.191 s with a warm cache. Measured 2026-12-10 in this review (sourced libraries, main 4d7dacc0). Empirically, `ANS_FOR` was empty after `out=$(check_answer Q-451)`.
**Legibility-target:** for-author

check_answer fills the `answers_index` cache (ANS_FOR, ANS_ROWS) inside `$(...)`, so the cache is gone when ges_files calls `answers_index` again. That second call repeats both `git log --name-only` walks and one `main_file` per answers file. ges_files then reads each of the 27 answers files a third time with GES_FILE_AWK. Each read is a `main_entry` `ls-tree`, a `cat-file` and an awk pass. Together the repeated reads are about 0.38 s of the 0.97 s end-to-end run that reaches ges_files. They grow only with the number of answers files, about 3 processes per file. In a one-shot call this does not matter.

**Recommendation:** Optional. Call `answers_index` once in ges_baseline's own shell before `check_answer`, so the copied variables let both later calls hit the cache. That saves about 0.19 s; the GES_FILE_AWK pass has to stay because it reads with a different program. Not worth a fix round on its own.

## Endorsements

- The candidate loop in ges_filed stops at the newest commit that holds the entry while no parent does. Each probe is one `ges_at` (about 14 ms over the 1.5 MB archive), and today's IDs give 2-3 candidates, so the per-candidate reads are small next to the pickaxe walk. [read: scripts/lib/git-exec-state.sh:156-178]
- GES_ADDED_AWK compares the filed and current entry in one hashed pass: linear in entry lines (71 for Q-451), with no per-line process. [read: scripts/lib/git-exec-state.sh:136-144, 219-221]
- ges_baseline checks are ordered cheapest-decline-first: check_answer, then entry, filed and added-lines, before ges_files and the working-tree snapshot. A decline at GES_ADDED_AWK finishes in 0.60 s, against 0.97 s for a call that reaches ges_files, and never scans the working tree. This was measured end-to-end for Q-451 and Q-200 (declined) and Q-448 (reached ges_files). [read: scripts/lib/git-exec-state.sh:200-232]

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | ges_filed's `git log -S` walk grows quadratically with history (0.27 s now, 4x in 5 weeks) | Low | `scripts/lib/git-exec-state.sh:170` | High |
| 2 | Answers files read three times per call; answers_index cache lost in check_answer's subshell | Informational | `scripts/lib/git-exec-state.sh:182-202` | High |

## Overall Assessment

The accept rule is a rare, cold, one-shot path, and its measured cost is under 1 s end-to-end (0.60-0.97 s), so nothing here blocks the merge. The one structural item is the history walk in ges_filed. Its cost is quadratic in the questions files' history and quadrupled in five weeks. It belongs with the existing check_brief `git log -G` forward note and is fixable in place by bounding the walk by the entry's Opened: date when it starts to matter. The duplicate answers-file reads are a constant cost and need no fix. No profiling is needed beyond re-timing the 0.27 s pickaxe baseline later.

## Goal-Alignment Note
- Success criterion (restated verbatim): A markdown report saved to docs/reviews/performance-review-2026-12-10-git-exec-state-accept-rule-p1.md in that worktree (first line "Commit: 3797b4fa"), structured per the performance-reviewer skill, every finding with Severity, Location, verbatim Evidence, Confidence and Legibility-target, ending with the Goal-Alignment Note.
- Answered: yes. The focus areas (ges_filed's pickaxe and candidate reads, ges_files' answers_index and per-file reads) were measured, not estimated.
- Out of scope: the snapshot and scan cost (c0072034, carried from 82c52102 and reviewed in earlier dispatches); the correctness of `-S` substring and merge-commit matching (fact-check (c)).
- Escalate: nothing.
- Decisions I made: measured with sourced libraries and a `--shared` scratch clone rather than running `--git-exec-baseline` in /workspace, so no real baseline could be written; called the finding-1 growth "quadratic" from two time points plus the structure, not from a fitted curve.
