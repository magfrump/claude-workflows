Commit: 16b9326b

# Performance Review: feat/answers-file-close-line

**Scope:** `git diff 08a8cd088a87ca52b1fcd43552789f27f51bea31..HEAD` (7 files: `scripts/build-loop.sh`, `scripts/lib/dev-cycle-read.sh`, `skills/dev-cycle/SKILL.md`, two bats files, two docs)
**Date:** 2026-12-09
**Based on:** code-fact-check pass 1 (k=1): no performance-relevant findings; one doc Incorrect, three Mostly accurate (message wording, REC definition)

## Data Flow and Hot Paths

- **`check_answer` (`scripts/lib/dev-cycle-read.sh:1411-1485`)** is the only shared function on a path that repeats. Its callers loop over Q-IDs: `rubric-check.sh` once per Q-ID, `approval-reask-scan.sh:297` once per pair, and `board-collect.sh:212` once per listed entry. Each of these runs it inside `$(...)` after building `answers_index` in the parent shell, so the cache holds. The branch changes three things in it:
  1. `ANSWER_AWK` stores `rec = line` and prints it as a fourth line, but only when `-v wantrec=1` is passed (line 1424). The other users of `ANSWER_AWK` do not pass it, so their output is unchanged: `questions.sh:1007` (counts) and `board-collect.sh`'s `opened_of`.
  2. The three-line split by parameter expansion becomes four `read`s from one here-string (line 1435). This runs at most once per questions file, so twice per call at most.
  3. Inside the existing `ANS_ROWS` loop, a `case` and a prefix compare run (line 1466-1467). They run only after the existing `[[ "$id" == "$a" ]] || continue` filter, so only for answers-file lines that name this ID, usually 0-2 of them. One string test after the loop follows (line 1478).

  Neither change adds a git call, an awk run, a fork or a file read. The per-call cost is still dominated by work that was already there: `git cat-file` plus awk over `questions.md` (173 lines) and `questions-archive.md` (13,943 lines), and the first-call `answers_index` build.
- **The gate's `QDIFF_AWK`** (`scripts/build-loop.sh:2675-2735`) runs once per `--cycle-diff` / `--land-cycle`. This is a cold path, at most a few runs per dev-cycle iteration. `flip()` is factored out of `cleared()` and does the same per-entry work as before. `fileclosed()` runs only for IDs in `--file-answered`. Both are linear in the entry's line count.
- **`file_cleared`** (`scripts/build-loop.sh:3031-3040`) calls `check_answer` once per `--file-answered` ID. It runs in the gate's own shell with output sent to a file, so the `answers_index` cache (keyed by `MAIN_SHA`) is built once per gate run. The IDs are those step 7 closed in one iteration, so a handful at most.
- **`cycle_rules`' overlap check** (`scripts/build-loop.sh:2909-2914`) is an |FILE_ANSWERED| × |ANSWERED| nested loop over command-line IDs. That is a few items on each side, on a cold path.

**Measured context:** I timed `bash scripts/dev-cycle.sh --check-answer` from this worktree (main at 530b3b34), using copies of `scripts/` from the base (08a8cd08) and from HEAD. Each run is 6 cold calls (Q-422, Q-431, Q-001, twice each), and each call is a fresh process that rebuilds `answers_index`:

| Run | Base 08a8cd08 | HEAD 16b9326b |
|---|---|---|
| 1 | 1578 ms | 1609 ms |
| 2 | 1707 ms | 1646 ms |

That is about 270-290 ms per cold call. The gap between base and HEAD (±2-8%) is smaller than the gap between two runs of the same version, so it is noise.

## Findings

No findings.

## Endorsements

- Row 20's per-row compare (`dev-cycle-read.sh:1466-1467`) runs after the existing `[[ "$id" == "$a" ]] || continue` filter of the `ANS_ROWS` loop. It does only string work in the shell: a `case`, a glob prefix match and a regex test. So it adds no per-row subprocess, and it does no work for rows that name other IDs. [read: scripts/lib/dev-cycle-read.sh:1455-1475]
- The fourth `ANSWER_AWK` output line is opt-in (`-v wantrec=1`, line 1424; `if (wantrec) print rec`). The other `ANSWER_AWK` callers therefore produce the same output and pay no new parsing cost. [read: scripts/lib/dev-cycle-read.sh:1205-1228,1424]
- `file_cleared` calls `check_answer` in the gate's shell, not in `$(...)`, with output sent to a file. So `answers_index`'s per-`MAIN_SHA` cache (the early return at `dev-cycle-read.sh:1284`) carries across every `--file-answered` ID in one gate run, and the questions-rules `while` loop reads from a process substitution, so its body also runs in that shell. [read: scripts/build-loop.sh:3031-3040,3093-3101; scripts/lib/dev-cycle-read.sh:1280-1285]
- With the branch's changes, `check_answer`'s cold-call time stays within run-to-run noise of the base (6 calls: 1578/1707 ms on base, 1609/1646 ms on HEAD). These are two runs on one machine, so the claim covers the three IDs timed and does not cover every input. [unverified — submitted as claim]

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| (none) | | | | |

## Overall Assessment

The branch's performance posture is neutral. The only change on a path that repeats is in `check_answer`, which `rubric-check.sh`, `approval-reask-scan.sh` and the board call in loops. That change is a few in-shell string tests, limited to answers-file rows for the ID being checked, plus a four-`read` here-string in place of parameter expansion. It adds no git, awk or file I/O, and a cold-call A/B could not tell it apart from noise (about 270-290 ms per call either way). The gate-side additions (`flip`/`fileclosed` in `QDIFF_AWK`, `file_cleared`, the overlap loop) run once per cycle land over a handful of IDs and reuse the `answers_index` cache. The real per-call cost of `check_answer` is unchanged and comes from before this branch: an awk pass over the 13,943-line archive for each ID. It is out of scope here. If it is ever worth addressing, it is a separate change with its own baseline. No profiling is needed to merge this branch.

## Goal-Alignment Note

The goal is for the gate to accept a dev-cycle closing line read from an owner's answers file, and to make `check_answer` treat a later edit of that file line as a skip. This branch meets that goal without adding measurable cost to `check_answer`'s hot callers, and the gate-side work stays on its cold path, once per land. This review found nothing that conflicts with the goal or would block the merge.
