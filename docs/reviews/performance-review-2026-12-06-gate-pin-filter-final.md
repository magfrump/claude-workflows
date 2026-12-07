Commit: ce44ea99

# Performance Review — fix/gate-pin-filter-drivers (pass 4, final confirming pass)

**Scope:** full branch diff `refs/heads/main...HEAD` (ce44ea99): `scripts/build-loop.sh`'s `fgit`, `stray_vars` and the four call sites, with the tests, research doc and commit messages read for context; focus on dad5f52e (not reviewed before) and anything earlier passes missed
**Date:** 2026-12-06
**Based on:** the pass 4 Stage 1 merged fact-check summary in the review4 shared block (k=3, `docs/reviews/code-fact-check-report-2026-12-06-gate-pin-filter-final-r{1,2,3}.md`), which refutes no performance mechanism, and the prior reports `docs/reviews/performance-review-2026-12-03-gate-pin-filter-{pass1,final,pass3}.md`.

## Data Flow and Hot Paths

`fgit DIR GITARG...` (`scripts/build-loop.sh:1057-1087`) wraps the four git calls that only read a work tree. Per directory (DIR plus each populated submodule) it reads the filter names (`git config`), lists the index (`ls-files -z --stage`) and greps out the gitlinks, all to files under `$GATE_TMP`. It then runs the call under `env` with four `GIT_CONFIG_KEY_n` pairs per distinct driver name.

| Site | Mode | Frequency |
|---|---|---|
| `checkout_gate` (`:1719`) | `--check`, self-merge | once per check |
| `land` W status (`:2115`) | `--merge` / `--land-cycle` into W | once per merge |
| `wt_base` (`:2300`) | `--start`, `--prompt`, `--worktree-base` | once per call |
| `free_one` (`:2342`) | `--free-worktrees` | once per freeable worktree, under the dispatch flock |

All four are cold CLI paths that an operator or the dev cycle invokes. The scaling inputs have not changed: index size, the number of populated submodules S, and the number of worktrees freed in one run.

**What changed since pass 3 (dad5f52e).** dad5f52e makes one code change with a performance effect: the `wt_base` call site. The rest of the commit changes wording (FGIT_WHY text, the usage header and comments). I read the whole of `wt_base` (`:2281-2308`):

```
    fgit "$MAINWT" -C "$MAINWT" status --porcelain --untracked-files=normal -- "$WT_BASE_NAME" > "$GATE_TMP/wb" 2>/dev/null || rc=128
    out="$(cat "$GATE_TMP/wb")"
```

(`:2300-2301`; the function continues with the check-ignore read and the WT_BASE_WHY branches through `:2308`.)

- **Before:** fgit ran inside a `$(...)` subshell, which cost one fork.
- **Now:** fgit runs in the gate's own shell, which saves that fork, and `$(cat ...)` costs a fork plus an exec of `cat`.
- **Size of `wb`:** it is bounded by the status limited to `.worktrees` under `--untracked-files=normal`, which collapses an untracked directory to one line. It is empty on the pass path.
- **`$GATE_TMP` is set for every caller.** Both `--worktree-base` (`:3154`) and the dispatch modes (`gate_start` at `:3143`) run `state_start` (`:1741`), which creates `$GATE_TMP` before `wt_base`. fgit already needed `$GATE_TMP` before this change.
- **No file clash.** The name `wb` is used only here (`grep` finds two hits, both at `:2300-2301`), so it cannot clash with fgit's own `fk`/`fs`/`fg`.

## Prior findings, rechecked

- **Pass 1 F1** (bash loop over every index entry): still fixed. The grep prefilter at `:1071-1077` is unchanged.
- **Pass 1 F2** (scan repeated for each freed worktree): still resolved by F1.
- **Final/pass 3 finding 1** (`wt_base` scans the whole index for a status limited to `.worktrees`): unchanged. Still Informational, carried over as finding 2 below.
- **Final/pass 3 finding 2** (3(S+1)+1 spawns per call, O(S²) queue copy): unchanged. Still Informational, carried over as finding 3 below.

## Findings

#### 1. `wt_base` reads fgit's output back through an external `cat`

**Severity:** Informational
**Location:** `scripts/build-loop.sh:2300-2301`
**Move:** Find the work that moved to the wrong place
**Classification:** Micro (one fork+exec per call) / Cold path (once per `--start`, `--prompt` or `--worktree-base`)
**Confidence:** High
**Legibility-target:** for-author
**Baseline:** 3.8 ms per `x="$(cat wb)"` read against 2.7 ms per `x="$(f)"` subshell and 0.05 ms per `x="$(<wb)"` (200-iteration loops, bash 5.2.15, this host, probe in the pass 4 perf scratch dir, 2026-12-06)

**Evidence:**
```
    out="$(cat "$GATE_TMP/wb")"
```
The change moves fgit out of its subshell, which fixes a real correctness problem: FGIT_WHY and FGIT_NOTE now reach the refusal. The read-back then spends an external `cat`, which costs about 1 ms more than the old subshell did. bash's `$(<file)` reads the file without exec'ing a process, and was about 50× cheaper in the probe. Even so, about 1 ms on a dispatch that runs `git worktree add` is noise.

**Recommendation:** None needed before landing. If the line is touched again, `out="$(<"$GATE_TMP/wb")"` would drop the exec.

#### 2. `wt_base` still scans the whole index and every populated submodule for a status limited to `.worktrees`

**Severity:** Informational
**Location:** `scripts/build-loop.sh:2300` (with `fgit` at `:1057-1087`)
**Move:** Find the work that moved to the wrong place
**Classification:** Macro in shape (it scales with the whole index, not the pathspec) / Cold path
**Confidence:** High
**Legibility-target:** for-orchestrator-synthesis
**Baseline:** 0.047-0.052 s per 100k index entries for fgit's own work (Stage 1 pass 4 fact-check r3, measured on this host at ce44ea99)

**Evidence:**
```
    git -C "$d" ls-files -z --stage > "$GATE_TMP/fs" 2>/dev/null || { FGIT_WHY="the submodules in $d could not be listed"; return 125; }
```
(`:1071`, inside fgit's per-directory loop, `:1063-1078`.) fgit never sees the pathspec, so it lists the whole index for a status limited to one directory. This is carried over from earlier passes and recorded in the research doc's Cost residual. Stage 1 measured 0.047-0.052 s against the doc's "about 0.03 s". That is still negligible for a dispatch, but the doc's figure is slightly low; Stage 1 already flagged the wording.

**Recommendation:** No change before landing. If `--start` is ever measured slow in a large repo, pass the pathspec to `ls-files` for this call.

#### 3. 3(S+1)+1 process spawns per fgit call, and an O(S²) queue copy

**Severity:** Informational
**Location:** `scripts/build-loop.sh:1062-1078`
**Move:** Count the hidden multiplications
**Classification:** Micro / Cold path
**Confidence:** Medium (spawn cost was not measured with many submodules)
**Legibility-target:** for-orchestrator-synthesis
**Baseline:** no baseline available — flagged as speculative

**Evidence:**
```
    d="${todo[0]}"; todo=("${todo[@]:1}")
```
(`:1064`; each pop copies the rest of the queue. Each iteration of the loop runs `git config`, `ls-files` and `grep`.) With S populated submodules, fgit runs those three processes S+1 times, plus one subshell for stray_vars. The guarded `status --ignore-submodules=none` visits the same submodules, so the overhead is proportional to the work it guards. This is carried over, not new.

**Recommendation:** None at realistic S.

## Endorsements

- Under dad5f52e, fgit runs in the gate's shell, so no subshell wraps its own spawns on the `wt_base` path. The net change per call is one `cat` in place of one subshell, about +1 ms in the probe. [read: scripts/build-loop.sh:2281-2308, 1057-1087]
- `$GATE_TMP` exists on every path that reaches `wt_base` (`--worktree-base` via `state_start`, the dispatch modes via `gate_start`), so the new redirect adds no failing write or retry. [read: scripts/build-loop.sh:1739-1746, 3143-3157]
- The pin set is bounded by distinct driver names, which `seen` deduplicates, with four env pairs each. It is not bounded by file count. [read: scripts/build-loop.sh:1067-1069, 1079-1083]
- Stage 1 executed fgit at ce44ea99 and measured its cost at 0.047-0.052 s per 100k entries on this host. [fact-check: Stage 1 pass 4 r3 research doc :49 cost — Mostly accurate (executed)]

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | `wt_base` reads fgit's output back through an external `cat` (about +1 ms; `$(<file)` would avoid it) | Informational | `scripts/build-loop.sh:2300-2301` | High |
| 2 | `wt_base`'s status limited to `.worktrees` pays for a scan of the whole index and its submodules (about 0.05 s per 100k entries) | Informational | `scripts/build-loop.sh:2300` | High |
| 3 | 3(S+1)+1 spawns per fgit call; O(S²) queue copy | Informational | `scripts/build-loop.sh:1062-1078` | Medium |

## Overall Assessment

dad5f52e's one performance-relevant change, writing `wt_base`'s fgit output to a file, trades a subshell for an external `cat`. That costs about 1 ms per dispatch, a fair price for getting fgit's refusal reasons back. Every earlier finding stays fixed or is carried over at Informational. All four call sites are cold CLI paths, and fgit's overhead (about 50 ms per 100k index entries measured here) is noise next to the git work it guards. Nothing needs fixing before landing, and no further profiling is needed.

## Goal-Alignment Note

- **Success criterion (verbatim):** a markdown report saved to docs/reviews/performance-review-2026-12-06-gate-pin-filter-final.md in that worktree, first line `Commit: ce44ea99`, structured per the performance-reviewer skill, every finding with Severity, Location, verbatim Evidence, Confidence and Legibility-target, ending with a Goal-Alignment Note.
- **Answered:** saved at that path with that first line. It covers dad5f52e's `wt_base` change (which `$GATE_TMP` setup the change relies on, the cost of the read-back, and possible file name clashes) and rechecks every earlier finding. There is one new Informational finding and two carried over. Nothing blocks the merge on performance grounds.
- **Out of scope:** Stage 1's wording items (usage line `:746`, the "without running git" header, the research doc's racily-clean and cost wording, the bats test name, commit bodies), and the security of the pins and of the three unpinned write calls.
- **Escalate:** none. The one probe I ran (a bash timing loop under `timeout`) has exited, and no process is left running.
