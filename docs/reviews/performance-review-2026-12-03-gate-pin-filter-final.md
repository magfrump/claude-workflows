Commit: d59141d3

# Performance Review — fix/gate-pin-filter-drivers (final confirming pass)

**Scope:** full branch diff d76eb925..d59141d3 (`scripts/build-loop.sh`'s `fgit` and its four call sites; tests, research doc and commit messages read for context)
**Date:** 2026-12-03
**Based on:** the Stage 1 fact-check summary in the review2 shared block (merged k=3, reports `docs/reviews/code-fact-check-report-r{1,2,3}.md`), and pass 1's `docs/reviews/performance-review-2026-12-03-gate-pin-filter-pass1.md`. No fact-check claim concerns performance. The executed "grep -z exit codes" verdict is the basis for the refusal-path endorsement below.

## Data Flow and Hot Paths

`fgit DIR GITARG...` (`scripts/build-loop.sh:1046-1074`) runs before four git calls that only read a work tree. For DIR and each populated submodule below it, it runs `env -u GIT_CONFIG git config -z --name-only --get-regexp '^filter\.'`, then `git ls-files -z --stage` to a file, then `LC_ALL=C grep -z '^160000 '` to a second file, and walks only the grep output in bash. It then runs the real call under `env` with four `GIT_CONFIG_KEY_n` pairs per driver name.

| Site | Mode | Frequency |
|---|---|---|
| `checkout_gate` (1706) | `--check`, self-merge | once per check |
| `land` W status (2102) | `--merge` into W | once per merge |
| `wt_base` (2286) | `--start`, `--prompt` | once per dispatch |
| `free_one` (2326) | `--free-worktrees` | once per freeable worktree, under the dispatch flock |

All four are cold, operator- or dev-cycle-invoked CLI paths. The scaling inputs are index size, populated-submodule count and, for `--free-worktrees`, the number of worktrees freed in one run.

**Measurement (this pass, scratch bench, 2026-12-03).** A synthetic 100,001-entry index (one gitlink without a `.git`, plus a regular entry whose path holds a newline followed by `160000 `). I extracted `fgit` verbatim from the worktree at d59141d3 and ran `fgit . version`, so the timing covers only fgit's own work: the config read, `ls-files`, grep, the gitlink loop and the `env` exec. **0.029 s** wall. Pass 1 measured the old bash loop alone at 0.69 s on a comparable 100k index, so the scan cost is now about 1/24 of what it was. grep selected only the real gitlink record. Script: `/tmp/claude-1000/s/002656775965/scratchpad/2026-12-03-gate-pin-filter-drivers/review2/perf/bench.*/run.sh`.

## Pass 1 findings, rechecked

- **F1 (bash loop over every index entry): fixed.** The loop now reads `$GATE_TMP/fg`, which holds the grep output, not `$GATE_TMP/fs`:
  ```
      git -C "$d" ls-files -z --stage > "$GATE_TMP/fs" 2>/dev/null || { FGIT_WHY="the submodules in $d could not be listed"; return 125; }
      rc=0; LC_ALL=C grep -z '^160000 ' "$GATE_TMP/fs" > "$GATE_TMP/fg" || rc=$?
      [[ "$rc" -le 1 ]] || { FGIT_WHY="the submodules in $d could not be listed"; return 125; }
      while IFS= read -r -d '' k; do
  ```
  (Excerpt from `scripts/build-loop.sh:1058-1061`. The rest of the loop and the pin/exec tail run to line 1074, and I read them all.) Exit 1 (no gitlinks) passes and exit ≥2 refuses. That is the H2 shape pass 1 asked for. `LC_ALL=C` keeps grep from rejecting non-UTF-8 path bytes. The loop's own `[[ "$k" != 160000\ * ...` test stays, so it still guards against a mis-selected record. Pass 1's side suggestion was to move the `p=` expansion after the mode test. That is moot now, because only gitlink records reach the loop.
- **F2 (scan repeated per freed worktree under the flock): resolved by F1.** It adds about 0.03 s per 100k-entry worktree, which is noise next to the `worktree remove` status itself.
- **F3 (`wt_base`'s pathspec-limited status pays for a whole-index scan): still present, but now negligible.** See finding 1 below.
- **F4 (git spawns per submodule, O(S²) queue copy): unchanged and still Informational.** The grep adds a third process per scanned directory, so each directory now runs 3 processes. See finding 2.

## Findings

#### 1. `wt_base` still scans the whole index and every populated submodule for a `.worktrees`-only status

**Severity:** Informational
**Location:** `scripts/build-loop.sh:2286` (with `fgit` at `:1046-1074`)
**Move:** Find the work that moved to the wrong place
**Classification:** Macro in shape (it scales with the whole index, not the pathspec) / Cold path (once per `--start` or `--prompt`)
**Confidence:** High
**Legibility-target:** for-author
**Baseline:** 0.029 s per 100,001-entry index for fgit's own work (scratch bench above, 2026-12-03, this machine)

**Evidence:**
```
    out="$(fgit "$MAINWT" -C "$MAINWT" status --porcelain --untracked-files=normal -- "$WT_BASE_NAME" 2>/dev/null)" || rc=128
```
`fgit` never sees the pathspec, so it still lists the main worktree's whole index and descends into every populated submodule. Since the grep prefilter, this costs about 30 ms per 100k entries plus 3 process spawns per populated submodule. That is below what an operator would notice on a dispatch. It drops from pass 1's Low because the measured cost fell by about 24x. The rubric records this residual (C3). Stage 1 found that commit 270999db's Notes wrongly say the research doc names it. That is a wording issue for the fact-check and documentation critics, not a cost issue.

**Recommendation:** No change needed before landing. Revisit only if a repository with hundreds of populated submodules uses `--start` often. Then pass the pathspec to `ls-files` for this one call.

#### 2. Three process spawns per scanned directory, and an O(S²) queue copy

**Severity:** Informational
**Location:** `scripts/build-loop.sh:1051-1064`
**Move:** Count the hidden multiplications
**Classification:** Micro (per-submodule spawns) / Cold path
**Confidence:** Medium (I did not measure spawn cost with many submodules)
**Legibility-target:** for-orchestrator-synthesis
**Baseline:** no baseline available — flagged as speculative

**Evidence:**
```
    d="${todo[0]}"; todo=("${todo[@]:1}")
    rc=0; env -u GIT_CONFIG git -C "$d" config -z --name-only --get-regexp '^filter\.' > "$GATE_TMP/fk" 2>/dev/null || rc=$?
```
(Excerpt from inside fgit's while loop. The loop also runs `ls-files` and `grep` per directory and closes at line 1064.)

`env -u` execs git, so it adds no extra fork. With S populated submodules, fgit runs 3(S+1) processes before the real call. `--free-worktrees` repeats that once per worktree. The real `status --ignore-submodules=none` visits the same submodules, so this is proportional to the guarded work. `todo=("${todo[@]:1}")` copies the queue on every pop. That is negligible for realistic S.

**Recommendation:** None at realistic sizes. This is carried over from pass 1 so synthesis does not count it as new.

## Endorsements

- The grep prefilter removes the per-index-entry bash cost. The loop now iterates only over gitlink records (`$GATE_TMP/fg`), and fgit's total own cost measured 0.029 s on a 100,001-entry index, against pass 1's 0.69 s for the old loop alone. [read: scripts/build-loop.sh:1057-1064]
- grep's exit status maps correctly onto H2: exit 1 (no gitlinks, the common case) passes, and exit ≥2 refuses with FGIT_WHY rather than running the call unpinned. [fact-check: "grep -z exit codes" — verified (executed), Stage 1 summary]
- The pin set is bounded by distinct driver names (deduplicated in `seen`, four env pairs each), not by file count. [read: scripts/build-loop.sh:1055-1057, 1065-1069]
- Listings are streamed through `$GATE_TMP` files, not captured with `$(...)`, so a multi-MB index listing is never held in a shell variable. [read: scripts/build-loop.sh:1051-1063]
- Pinning off the clean filter in the four read-only calls skips the git-lfs clean process on stat-dirty files during the gate's own reads. No real lfs repository was measured. [unverified — submitted as claim]

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | `wt_base`'s `.worktrees`-only status still pays for a whole-index and submodule scan, now about 0.03 s per 100k entries | Informational | `scripts/build-loop.sh:2286` | High |
| 2 | 3(S+1) process spawns per fgit call; O(S²) queue copy | Informational | `scripts/build-loop.sh:1051-1064` | Medium |

## Overall Assessment

The pass 1 fix is correct and complete for performance. The grep -z prefilter replaces the per-entry bash loop, keeps the H2 refusal path (exit ≥2 refuses, exit 1 passes), and keeps the in-loop mode test as a safety net. Measured on a 100k-entry index, fgit's overhead is now about 30 ms per call. That makes pass 1's F2 (per-worktree multiplication under the flock) noise and reduces F3 to Informational. Every site is a cold CLI path, and no finding is above Informational. Nothing needs fixing before landing, and no further profiling is needed.

## Goal-Alignment Note

- **Success criterion (verbatim):** a performance review saved at /workspace/.worktrees/wt-2026-12-03-gate-pin-filter-drivers/docs/reviews/performance-review-2026-12-03-gate-pin-filter-final.md, structured per the performance-reviewer skill, first line `Commit: d59141d3`.
- **Answered:** the report is saved at that path. I checked the grep -z pre-filter fix by reading the code and by measuring it (0.029 s per 100k entries, against 0.69 s at pass 1). Every pass 1 finding has a status, and there are 2 Informational findings, both carried over from pass 1.
- **Out of scope:** the correctness and wording findings from Stage 1: the wrong "named in the research doc" note in 270999db, the repo-local qualifier, the site-table modes, the usage headers, and the lost wt_base way-forward note. Also out of scope: security of the pin and the three unpinned write calls.
- **Escalate:** none.
