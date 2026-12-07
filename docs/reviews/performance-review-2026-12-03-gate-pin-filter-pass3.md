Commit: bb7bf9da

# Performance Review — fix/gate-pin-filter-drivers (pass 3, final confirming pass)

**Scope:** full branch diff d76eb925..bb7bf9da (`scripts/build-loop.sh`'s `fgit`, `stray_vars` and the four call sites; tests, research doc and commit messages read for context)
**Date:** 2026-12-03
**Based on:** the pass 3 Stage 1 fact-check summary in the review3 shared block (k=3, `docs/reviews/code-fact-check-report-2026-12-03-gate-pin-filter-pass3-r{1,2,3}.md`), which execution-verified fgit's cost at 0.024 s per 100k entries; and the prior reports `docs/reviews/performance-review-2026-12-03-gate-pin-filter-pass1.md` and `-final.md`. No Stage 1 claim refutes a performance mechanism.

## Data Flow and Hot Paths

`fgit DIR GITARG...` (`scripts/build-loop.sh:1057-1086`) wraps the four git calls that only read a work tree. At bb7bf9da it first runs `stray_vars` once (`:1062`), which is a `$(...)` subshell testing five variables. If any is set, it refuses with return 125 and does nothing else. Otherwise it reads the filter names, lists the index, greps for gitlinks per directory (DIR plus each populated submodule), and then runs the call under `env` with four `GIT_CONFIG_KEY_n` pairs per driver name.

| Site | Mode | Frequency |
|---|---|---|
| `checkout_gate` (`:1718`) | `--check`, self-merge | once per check |
| `land` W status (`:2114`) | `--merge` / `--land-cycle` into W | once per merge |
| `wt_base` (`:2298`) | `--start`, `--prompt`, `--worktree-base` | once per call |
| `free_one` (`:2338`) | `--free-worktrees` | once per freeable worktree, under the dispatch flock |

All four are cold CLI paths that an operator or the dev cycle invokes. The scaling inputs are unchanged from the final pass: index size, the number of populated submodules, and the number of worktrees freed in one run.

The only performance-relevant change since the final pass (d59141d3) is the `stray_vars` check that bb7bf9da added to fgit:
```
  k="$(stray_vars)"; [[ -z "$k" ]] || { FGIT_WHY="${k%%$'\n'*} is set in the caller's environment, so the filter drivers in $d could not be read"; return 125; }
```
(`:1062`. The rest of fgit, through `:1086`, is unchanged since the final pass, and I re-read all of it.) That costs one fork per fgit call, with no I/O, and it runs before any git spawn. On the refusal path it saves work, because no config read, `ls-files` or grep runs. The `free_one` multiplication cannot reach the refusal: Stage 1 found that `caller_gate` (`:1131`) refuses at startup for `--free-worktrees`. Stage 1 executed fgit at HEAD and measured **0.024 s per 100k entries**, consistent with the 0.029 s measured in the final pass.

## Prior findings, rechecked

- Pass 1 F1 (bash loop over every index entry): stays fixed. The grep prefilter is unchanged at `:1071-1077`.
- Pass 1 F2 (scan repeated per freed worktree): stays resolved by F1.
- Final-pass finding 1 (`wt_base` scans the whole index for a `.worktrees`-only status): unchanged and still Informational. Restated below. Stage 1 also found that `--worktree-base` reaches `wt_base`, which adds one more cold caller.
- Final-pass finding 2 (3(S+1) spawns per call, O(S²) queue copy): unchanged and still Informational. The stray_vars fork adds one process per call, which makes it 3(S+1)+1.

## Findings

#### 1. `wt_base` still scans the whole index and every populated submodule for a `.worktrees`-only status

**Severity:** Informational
**Location:** `scripts/build-loop.sh:2298` (with `fgit` at `:1057-1086`)
**Move:** Find the work that moved to the wrong place
**Classification:** Macro in shape (it scales with the whole index, not the pathspec) / Cold path (once per `--start`, `--prompt` or `--worktree-base`)
**Confidence:** High
**Legibility-target:** for-author
**Baseline:** 0.024 s per 100k index entries for fgit's own work (Stage 1 pass 3 fact-check, executed at bb7bf9da)

**Evidence:**
```
    out="$(fgit "$MAINWT" -C "$MAINWT" status --porcelain --untracked-files=normal -- "$WT_BASE_NAME" 2>/dev/null)" || rc=128
```
`fgit` never sees the pathspec, so it still lists the whole index and descends into every populated submodule. The cost is about 25 ms per 100k entries, plus 3 spawns per populated submodule. An operator would not notice that on a dispatch. The research doc's residual records it ("Cost", research `:55`), as does rubric C3. This is carried over and not new.

**Recommendation:** No change before landing. If a repository with many populated submodules dispatches often, pass the pathspec to `ls-files` for this call.

#### 2. 3(S+1)+1 process spawns per fgit call, and an O(S²) queue copy

**Severity:** Informational
**Location:** `scripts/build-loop.sh:1062-1078`
**Move:** Count the hidden multiplications
**Classification:** Micro (per-submodule spawns, one stray_vars fork) / Cold path
**Confidence:** Medium (I did not measure spawn cost with many submodules)
**Legibility-target:** for-orchestrator-synthesis
**Baseline:** no baseline available — flagged as speculative

**Evidence:**
```
  k="$(stray_vars)"; [[ -z "$k" ]] || { FGIT_WHY=...; return 125; }
  while [[ ${#todo[@]} -gt 0 ]]; do
    d="${todo[0]}"; todo=("${todo[@]:1}")
    rc=0; env -u GIT_CONFIG git -C "$d" config -z --name-only --get-regexp '^filter\.' > "$GATE_TMP/fk" 2>/dev/null || rc=$?
```
(Excerpt from `:1062-1065`, with the FGIT_WHY text elided. The loop also runs `ls-files` and `grep` per directory, closes at `:1078`, and is followed by the pin build and the exec through `:1086`.) With S populated submodules, fgit runs one subshell for stray_vars and then 3(S+1) processes before the real call. The real `status --ignore-submodules=none` visits the same submodules, so the overhead is proportional to the work it guards. The queue copy on each pop is negligible for realistic S.

**Recommendation:** None at realistic sizes. This is carried over so synthesis does not count it as new. If anyone cares about the extra fork, a non-subshell check is possible, but it is not worth changing.

## Endorsements

- bb7bf9da's stray_vars refusal runs before any git spawn in fgit, so the refusal path does less work than the normal path. [read: scripts/build-loop.sh:1024, 1057-1066]
- fgit's own cost at HEAD is about 0.024 s per 100k index entries, against 0.69 s for pass 1's bash loop alone. [fact-check: Stage 1 pass 3 "cost 0.024 s per 100k entries" — verified (executed)]
- The pin set is bounded by distinct driver names, which `seen` deduplicates, with four env pairs each. It is not bounded by file count. [read: scripts/build-loop.sh:1067-1069, 1079-1083]
- Index and gitlink listings stream through `$GATE_TMP` files rather than being captured with `$(...)`. [read: scripts/build-loop.sh:1065-1077]
- Pinning the clean filter off in the four read-only calls skips a git-lfs clean process for each stat-dirty file during the gate's reads. No real lfs repository was measured. [unverified — submitted as claim]

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | `wt_base`'s `.worktrees`-only status pays for a whole-index and submodule scan, about 0.024 s per 100k entries | Informational | `scripts/build-loop.sh:2298` | High |
| 2 | 3(S+1)+1 process spawns per fgit call; O(S²) queue copy | Informational | `scripts/build-loop.sh:1062-1078` | Medium |

## Overall Assessment

From a performance view, bb7bf9da changes only one thing: a single fork at the top of fgit, which also makes the refusal path cheaper. Every finding from the earlier passes is fixed or carried over at Informational, and the measured overhead (about 24 ms per 100k entries per call) is noise on all four cold CLI paths. Both findings are Informational. Nothing needs fixing before landing, and no further profiling is needed.

## Goal-Alignment Note

- **Success criterion (verbatim):** a performance review saved at /workspace/.worktrees/wt-2026-12-03-gate-pin-filter-drivers/docs/reviews/performance-review-2026-12-03-gate-pin-filter-pass3.md, structured per the performance-reviewer skill, first line `Commit: bb7bf9da`.
- **Answered:** the report is saved at that path and starts with that line. It covers the full-branch diff, the one new performance-relevant change in bb7bf9da (the stray_vars fork), and the status of every earlier finding. There are two Informational findings, both carried over, and no new one.
- **Out of scope:** the Stage 1 correctness and wording items: the `--free-worktrees` usage line that can never print, the research doc's "6 of 7" reproduction count, the `--merge` header placement, the stray_vars comment that does not name fgit, and the overbroad "did not refuse these before". Also out of scope: the security of the pins and of the three unpinned write calls.
- **Escalate:** none.
