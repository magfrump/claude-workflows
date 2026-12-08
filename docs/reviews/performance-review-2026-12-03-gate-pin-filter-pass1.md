Commit: 80cadb08

# Performance Review — fix/gate-pin-filter-drivers (pass 1)

**Scope:** diff d76eb925..80cadb08 (`scripts/build-loop.sh`'s new `fgit` and its four call sites; tests and research doc read for context)
**Date:** 2026-12-03
**Based on:** code-fact-check summary for this pass (`fc-summary.md`, review1 scratch); no claim in it concerns performance. Claims 9b, 10, 11, 16 and 18 are about correctness or wording and are left to the other critics.

## Data Flow and Hot Paths

`fgit DIR GITARG...` (`scripts/build-loop.sh:1032-1057`) runs before four git calls that read a work tree. At DIR, and then at each populated submodule below it, it:

1. runs `git config -z --name-only --get-regexp '^filter\.'` and reads the result into an associative array, deduplicated by driver name;
2. runs `git ls-files -z --stage` into `$GATE_TMP/fs`, then walks **every index entry** in a bash `while read -d ''` loop to find the gitlinks (mode 160000) that have a `.git`, and queues those as more directories to scan;
3. runs the real git call under `env` with four `GIT_CONFIG_KEY_n` pairs per driver.

Call sites and how often each runs:

| Site | Mode | Frequency | Status scope |
|---|---|---|---|
| `checkout_gate` (1688) | `--check`, self-merge brief | once per check | whole repository, submodules included |
| `land` W status (2084) | `--merge` into W | once per merge | whole repository |
| `wt_base` (2268) | `--start` (and line 3120) | once per dispatch | **pathspec `.worktrees` only** |
| `free_one` (2308) | `--free-worktrees` | **once per freeable worktree**, inside the loop in `free_worktrees` (2390), while the dispatch flock is held | whole worktree |

All four run when an operator or the dev cycle invokes the script. None is a request path, so by the skill's hot-path gate they are **cold**. The scaling inputs that matter are index size (one record per tracked file), the number of populated submodules, and, for `--free-worktrees`, how many worktrees are freed in one run.

**Measurement (this review, scratch bench, 2026-12-03).** I built a synthetic 100,000-entry index (`git update-index --index-info`, average path length about 35 bytes) and ran fgit's loop body verbatim over it:

- `git ls-files -z --stage`: 0.020 s, writing 7.65 MB to the scratch file.
- The fgit bash loop over those records: **0.69 s** (user time 0.675 s).
- The same gitlink scan with `grep -z '^160000 '` in front of the loop: 0.004 s.
- `git status --porcelain=v1 -z --untracked-files=no` on the same index: 0.14 s. The work tree was empty, so this only shows the scale. A real status that stats 100k files costs more.

The script is `bench.sh` in `/tmp/claude-1000/s/002656775965/scratchpad/2026-12-03-gate-pin-filter-drivers/review1/perf/`. These numbers are the measured baselines cited below.

## Findings

#### 1. fgit walks every index entry in bash to find gitlinks, which costs about 5x the git call it guards

**Severity:** Low
**Location:** `scripts/build-loop.sh:1044-1051`
**Move:** Asymptotic behavior / constant factor (interpreter loop over data a C tool could filter)
**Classification:** Micro (fixed bash cost per index entry) / Cold path (a CLI operation, but it runs over large data: the whole index, at all four sites)
**Confidence:** High
**Legibility target:** implementer (change local to `fgit`)
**Baseline:** 0.69 s per 100,000 index entries for the loop, against 0.020 s for the `ls-files` that feeds it (scratch bench above, 2026-12-03, this machine)

**Evidence:**
```
    git -C "$d" ls-files -z --stage > "$GATE_TMP/fs" 2>/dev/null || { FGIT_WHY="the submodules in $d could not be listed"; return 125; }
    while IFS= read -r -d '' k; do
      p="${k#*$'\t'}"
      [[ "$k" != 160000\ * || ! ( -e "$d/$p/.git" || -L "$d/$p/.git" ) ]] || todo+=("$d/$p")
    done < "$GATE_TMP/fs"
```
(Excerpt ends inside `fgit`, which closes at line 1057. I read the whole unit from 1032 to 1057.)

The loop needs only the gitlink records, but it reads every record and runs the `p=` expansion on each before the mode test short-circuits. Its cost grows linearly with index size. At 100k files it adds about 0.7 s of pure bash time to each fgit call. That is roughly 35x the `ls-files` that produces the data and several times the status call being guarded. Each populated submodule's index adds the same per-entry cost. The output is correct, and every call site is cold, so this is a latency cost on gate runs, not a scaling failure. Finding 2 is where it multiplies.

**Recommendation:** Filter in C before the loop: `grep -z '^160000 ' "$GATE_TMP/fs" > "$GATE_TMP/fg"` (treat grep exit 1, meaning no gitlinks, as success and exit ≥2 as the existing FGIT_WHY refusal). Then loop over `fg` only. On the bench this cut the scan from 0.69 s to 0.004 s, and the H2 refusal path stays the same. Also move the `p=` expansion after the mode test.

#### 2. In `--free-worktrees` the full-index scan runs once per freed worktree, while the dispatch lock is held

**Severity:** Low
**Location:** `scripts/build-loop.sh:2308` (called per record from `free_worktrees`, `scripts/build-loop.sh:2390`; lock at 3049 and 3114-3115)
**Move:** Count the hidden multiplications; find the contention point
**Classification:** Micro per entry, multiplied by worktree count / Cold path (one operator or dev-cycle step) that holds a lock other modes refuse on
**Confidence:** Medium (the per-call cost is measured; how many worktrees one run frees is an assumption, so verify data size)
**Legibility target:** implementer; owner, if `--start` refusals during a free are already seen
**Baseline:** 0.69 s per 100,000-entry index per fgit call (scratch bench above, 2026-12-03); the worktree count is not measured

**Evidence:**
```
  if fgit "$p" -c status.showUntrackedFiles=normal worktree remove -- "$p" 2>"$GATE_TMP/err"; then echo "freed $b $p"; return 0; fi
```
```
      "") free_one "$p" "$b" "$lk" ;;
```
```
  flock -n 9 || { echo "refuse $1: another --start, --prompt or --free-worktrees is running in this repository; retry once it ends"; exit 2; }
```

Every worktree that clears `free_one`'s earlier checks (merged, marker tip, lock behind) gets its own fgit call. Each call lists that worktree's full index, which has one entry per tracked file in the repository, and recurses into the worktree's populated submodules. With W freeable worktrees and a 100k-file repository, the added time is about 0.69 s × W from finding 1's loop alone, plus 2 git spawns per directory scanned. W = 20 adds about 14 s. `free_worktrees` runs under the dispatch flock, and `flock -n` makes a concurrent `--start` or `--prompt` refuse with "retry" instead of waiting. So the longer hold widens the window in which a dispatch is turned away. The removal's own status was already O(index) per worktree before this branch, so the branch did not change the complexity class. It added a constant factor that is currently larger than the work it guards.

**Recommendation:** The fix in finding 1 brings this down to noise (about 0.004 s per worktree on the bench). No structural change is needed. If a repository has many populated submodules per worktree, the per-directory git spawns are the next cost (finding 4).

#### 3. `wt_base`'s pathspec-limited status now pays for a whole-repository index and submodule scan

**Severity:** Low
**Location:** `scripts/build-loop.sh:2268`
**Move:** Find the work that moved to the wrong place
**Classification:** Macro relative to the old call (its cost grew from the `.worktrees` subtree to the whole index plus every populated submodule) / Cold path (once per `--start`)
**Confidence:** High for the shape (from reading `fgit`, which ignores the pathspec); the size of the change is not separately measured
**Legibility target:** implementer
**Baseline:** 0.69 s per 100,000 index entries for fgit's scan (scratch bench above, 2026-12-03); the old pathspec-limited status was not measured

**Evidence:**
```
    out="$(fgit "$MAINWT" -C "$MAINWT" status --porcelain --untracked-files=normal -- "$WT_BASE_NAME" 2>/dev/null)" || rc=128
```

The status here is limited to `.worktrees`, so git only refreshes and stats entries under that pathspec. That is usually none or a few. `fgit` does not see the pathspec. It lists the main worktree's whole index and descends into every populated submodule in the repository, even though the status will not touch them. A `--start` in a 100k-file repository with many submodules now pays the full scan plus 2 git spawns per submodule, where it used to pay close to nothing. The cost is bounded and cold, but none of it is needed for this call.

**Recommendation:** Finding 1's prefilter removes most of the cost. To remove all of it, scope the gitlink listing to the call's pathspec, for example by letting `fgit` take an optional pathspec passed to `ls-files -- "$WT_BASE_NAME"`. Only submodules under `.worktrees` can affect this status. Keep the repository-level `git config` read either way. Weigh this against S8's "one function" simplicity. The prefilter alone may be enough.

#### 4. Submodule recursion spawns two git processes per populated submodule, and the queue pop copies the queue each time

**Severity:** Informational
**Location:** `scripts/build-loop.sh:1037-1052`
**Move:** Count the hidden multiplications; check the asymptotic behavior
**Classification:** Micro (per-submodule process spawn; O(S²) array copying with S small in practice) / Cold path
**Confidence:** Medium (spawn cost is not measured here; it depends on the platform)
**Legibility target:** implementer
**Baseline:** no baseline available — flagged as speculative

**Evidence:**
```
  while [[ ${#todo[@]} -gt 0 ]]; do
    d="${todo[0]}"; todo=("${todo[@]:1}")
    rc=0; git -C "$d" config -z --name-only --get-regexp '^filter\.' > "$GATE_TMP/fk" 2>/dev/null || rc=$?
```
(Excerpt ends inside `fgit`'s loop. The loop closes at line 1052 and the function at line 1057. I read the whole unit.)

With S populated submodules at any depth, each fgit call runs 2(S+1) git processes before the real call, and `free_worktrees` repeats that per worktree. `git status --ignore-submodules=none` also visits every submodule, so this is proportional to the work being guarded, not a new complexity class. `todo=("${todo[@]:1}")` copies the remaining queue on every pop, which is O(S²) in total. That is negligible for realistic S (tens to low hundreds) and only listed so nobody is surprised by it.

**Recommendation:** No change needed at realistic sizes. If repositories with hundreds of submodules are expected, use an index cursor (`for ((i=0; i<${#todo[@]}; i++))`, which bash allows to grow while iterating) in place of the slice copy, and measure spawn cost on the target host before going further.

## Endorsements

- The pin set is bounded by the number of configured driver names, not by file count: names are deduplicated in `seen` and expand to exactly four env pairs each, so `env`'s argv stays small no matter how many files the filters apply to. [read: scripts/build-loop.sh:1040-1056]
- Large listings go to `$GATE_TMP` files rather than `$(...)` capture, so a 7.65 MB index listing (100k entries) is streamed by `read`, not held in one shell variable. [read: scripts/build-loop.sh:1039-1051]
- Pinning off the clean filter in the four read-only status calls skips the clean filter (for git-lfs, a hash of each stat-dirty file's content plus a process spawn) on the gate's own reads. Whether this saves measurable time in a real lfs repository has not been measured. [unverified — submitted as claim]

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | Bash loop over every index entry to find gitlinks (0.69 s per 100k) | Low | `scripts/build-loop.sh:1044-1051` | High |
| 2 | That scan repeated per freed worktree under the dispatch flock | Low | `scripts/build-loop.sh:2308`, `:2390`, `:3049` | Medium |
| 3 | `wt_base`'s `.worktrees`-limited status now pays for a full index and submodule scan | Low | `scripts/build-loop.sh:2268` | High |
| 4 | Two git spawns per submodule; O(S²) queue copy | Informational | `scripts/build-loop.sh:1037-1052` | Medium |

## Overall Assessment

From a performance standpoint the change is sound. Every site is a cold, operator-invoked CLI path, and no finding reaches Medium. The one real cost is structural but small and easy to fix. `fgit` finds gitlinks by walking the whole `ls-files --stage` output in bash. That costs about 0.69 s per 100k index entries (measured here), several times the status it guards. It multiplies per freed worktree in `--free-worktrees` while that mode holds the dispatch lock, during which a concurrent `--start` refuses rather than waits. A `grep -z '^160000 '` prefilter (0.004 s on the same input) fixes findings 1 and 2 in place and most of finding 3, with no change to the H2 refusal behavior as long as grep's exit 1 (no gitlinks) counts as success. No benchmark on a real large repository is needed to justify that fix. A timing of `--free-worktrees` over several worktrees in the owner's largest repository would set a baseline for finding 2's worktree-count assumption.

## Goal-Alignment Note
- Success criterion (restated verbatim): a performance review saved at /workspace/.worktrees/wt-2026-12-03-gate-pin-filter-drivers/docs/reviews/performance-review-2026-12-03-gate-pin-filter-pass1.md, structured per the performance-reviewer skill, first line `Commit: 80cadb08`.
- Answered: the review of d76eb925..80cadb08 is saved at that path with `Commit: 80cadb08` as its first line. It covers the large-index (100k entries, measured with a scratch bench), many-submodule and many-worktree (`--free-worktrees`) cases. It has 4 findings (3 Low, 1 Informational), each with Evidence, Severity, Confidence, Legibility target and a baseline, plus tagged endorsements.
- Out of scope: correctness and wording claims from the fact-check (9b global-config lfs pointers, 10, 11, 16, 18, and the 5-vs-6 reproduction count), security of the pin mechanism, and the three unpinned write calls (not changed by this diff).
- Escalate: none. All findings are Low or Informational on cold paths. The fix in finding 1 is optional before landing.
