# Performance Review — branch `work` (`board.sh answer-file`)

Commit: e69bb568
**Scope:** `git diff main...HEAD` (ad2dcd30..e69bb568), 6 files; the code is `scripts/board.sh`, `scripts/lib/board-answer-file.sh` (new), `scripts/lib/board-answer.sh`
**Date:** 2026-11-25
**Based on:** the merged code-fact-check report (`skill-out/code-fact-check-report.md`, as summarised in `shared-block-stage2.md`), plus timing probes run in the clone (scratch: `skill-scratch/performance/probe.bats`, `probe2.bats`, `qd/`)

## Data Flow and Hot Paths

`answer-file` is an owner-run host CLI command. It reads one text file (a saved board listing, typically tens to about a hundred lines), parses it in one pass (`answer_file`'s `while read` loop), then calls `run_answer` once for each answered line. Each call runs the full single-answer path in a subshell: `project_line` (reads the registry), `cd` into the repo, `resolve_main`, `read_main` (three `git cat-file` copies of the questions, archive and watching docs into a per-line temp dir, then `questions.sh check` and `questions.sh open`), `check_answer` before the write and again after it, `wt_scan`, and the plumbing write (`hash-object`, `read-tree`, `commit-tree`, `update-ref`).

**Path temperature: cold.** It runs once per owner session, interactively, and nothing waits on it except the owner at the terminal. No server, loop or batch job calls it. N is the number of answered lines (K) and the size of each project's questions docs. Both are bounded by what one person answers in one sitting. The largest real doc set I can see is this repo's own: `questions-archive.md` at 1,110,121 bytes.

Measured in the clone (WSL2 host, the bats fixture repos, 2026-11-25):

| Run | Wall time |
|---|---|
| K=1, 40-entry doc | 214 ms |
| K=5, 40-entry doc | 1,083 ms |
| K=20, 40-entry doc | 4,912 ms |
| K=40, 40-entry doc | 11,087 ms (about 277 ms per answer) |
| K=10, 40-entry doc | 2,266 ms |
| K=10, 200-entry doc | 3,569 ms |
| `questions.sh check` over this repo's real three docs (1.16 MB) | 339 ms |
| `questions.sh open` over the same docs | 10 ms |
| 80 `project_line` calls over a 20-line registry | 791 ms |

## Findings

#### Each answered line re-reads and re-validates its project's whole questions doc set

**Severity:** Informational
**Location:** `scripts/lib/board-answer.sh:203`, `scripts/lib/board-collect.sh:53`, `scripts/lib/board-answer-file.sh:75`
**Evidence:**
> `  mkdir "$d"; read_main "$d" || nope "$WHY"` (board-answer.sh:203)
> `  if ! out="$(qs check 2>&1)"; then` (board-collect.sh:53)
> `    set +e; run_answer; rc=$?; set -e` (board-answer-file.sh:75)
**Move:** Count the hidden multiplications
**Classification:** Macro (cost = K × doc-set size) / Cold path (owner-run CLI, once per session)
**Confidence:** High
**Baseline:** about 227 ms per answer on a 40-entry fixture doc and about 357 ms per answer on a 200-entry doc (K=10 runs, 2,266 ms and 3,569 ms; probe `skill-scratch/performance/probe2.bats`, 2026-11-25). `questions.sh check` alone takes 339 ms over this repo's real 1.16 MB doc set.
**Legibility-target:** for-orchestrator-synthesis

The loop runs the full single-answer path once per answered line, so its cost is K × (two `questions.sh` runs + two `check_answer` passes + about 20 git calls), and it grows with each project's doc size. K answers to one project re-read the same archive K times. For this repo, I estimate 0.6–0.8 s per answer: 339 ms measured for `check`, plus two `check_answer` passes and the git plumbing. So 20 answers take roughly 12–16 s. This re-read is required for correctness, not waste. Each written answer moves that project's `main`, and the single write path (S3) checks against the commit it writes on. Hoisting the read would bring back the window between check and write that the design rules out. Output prints as each line finishes, so a long run still shows progress.

**Recommendation:** No change. If owners routinely answer 20+ lines in one repo with a large archive, measure once on the host before optimizing. Sharing one read across answers would need a redesign of the write path, not a tweak.

#### Per-line temp dirs keep full copies of every doc until exit

**Severity:** Low
**Location:** `scripts/lib/board-answer-file.sh:73`, `scripts/lib/board-answer.sh:187`
**Evidence:**
> `    TMP="$base/f${lns[i]}"; mkdir -- "$TMP"` (board-answer-file.sh:73)
> `  local p="" m=0 x route="" r slug oslug blob tree new f=docs/working/questions.md d="$TMP/a"` (board-answer.sh:187)
**Move:** Trace the memory lifecycle
**Classification:** Macro (disk use = K × doc-set size, never released inside the loop) / Cold path
**Confidence:** High
**Baseline:** no baseline available — flagged as speculative. The input size is measured: this repo's three docs total 1,157,039 bytes per copy. The peak usage is derived, not observed.
**Legibility-target:** for-author

Each answered line gets its own `$TMP/fN`. `read_main` writes the three docs there, plus `new`, `index` and the other scratch files. Nothing removes a per-line dir until `board.sh`'s `trap 'rm -rf -- "$TMP"' EXIT` (board.sh:105). Peak temp use therefore grows to about K × 1.2 MB for this repo: about 24 MB at K=20 and about 47 MB at K=40, often in a tmpfs `TMPDIR`. This is bounded and freed at exit, so it is harmless at realistic K. It is the one resource on the branch that grows linearly with input and is held longer than needed.

**Recommendation:** After `TMP="$base"` (board-answer-file.sh:76), remove the line's dir (`rm -rf -- "$base/f${lns[i]}"`), but only once nothing reads it again. `run_answer` checks `$TMP/moved` before returning, so the remove belongs after the `case`. Optional.

#### The registry is scanned twice per answered line, with a fork per registry line

**Severity:** Informational
**Location:** `scripts/lib/board-answer-file.sh:60`, `scripts/lib/board-answer.sh:161`, `scripts/lib/board-answer.sh:196`
**Evidence:**
> `    PROJ="$proj"; project_line` (board-answer-file.sh:60)
> `    l="$(trim "$l")"; [[ -z "$l" || "$l" == \#* ]] && continue` (board-answer.sh:161)
> `  project_line; p="$P"; m="$M"` (board-answer.sh:196)
**Move:** Count the hidden multiplications
**Classification:** Micro (one `$(trim …)` subshell per registry line per call) / Cold path
**Confidence:** High
**Baseline:** about 9.9 ms per `project_line` call over a 20-line registry (80 calls in 791 ms, probe in `skill-scratch/performance`, 2026-11-25)
**Legibility-target:** for-author

The parse loop calls `project_line` once per answered line to build the duplicate key, and `answer` calls it again for the same line. That makes 2K registry scans of R lines each, and each scanned line forks once for `trim`. At K=40 and R=20 this is about 0.8 s, under a tenth of the 11 s run, so it does not matter. The parse-loop `trim` on every file line (board-answer-file.sh:52) forks the same way, about 1 ms per listing line.

**Recommendation:** None needed. If it ever matters, a fork-free trim (assign to a variable instead of `$(…)`) would remove these costs for the listing too. It is not worth doing for this branch alone.

## Endorsements (evidence-gated)

- The duplicate check is one associative-array lookup per answered line, built during the single parse pass. That makes it O(K), not a pairwise O(K²) comparison. [read: scripts/lib/board-answer-file.sh:50-68]
- Parsing finishes over the whole file before the first `run_answer`. So a duplicate on a late line is caught before any earlier copy of that ID is written, and no write is wasted then reverted. [read: scripts/lib/board-answer-file.sh:51-75]
- `--dry-run` stops `answer` before `git hash-object -w`, so a dry run creates no git objects. Its cost is the read and check cost alone. [fact-check: claim 8 — Mostly accurate; the bats dry-run test compares `count-objects -v` before and after]
- Per-answer wall time grows roughly linearly with K: 214, 217, 246 and 277 ms per answer at K = 1, 5, 20 and 40. The slight rise matches the doc gaining one answered entry per write, not a quadratic term in the loop. [unverified — submitted as claim: `scripts/lib/board-answer-file.sh:65-82` has no per-iteration cost that grows with i other than the target doc's size; measured in `skill-scratch/performance/probe.bats`]

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | Per-line temp dirs keep full doc copies until exit (K × about 1.2 MB here) | Low | `scripts/lib/board-answer-file.sh:73` | High |
| 2 | Each answered line re-reads and re-validates its project's whole doc set (0.2–0.8 s per answer); required by the single write path | Informational | `scripts/lib/board-answer.sh:203` | High |
| 3 | Registry scanned twice per answered line, one fork per registry line (about 10 ms per scan at R=20) | Informational | `scripts/lib/board-answer-file.sh:60` | High |

## Overall Assessment

From a performance view, this change is sound for what it is: a cold-path, owner-run CLI that adds a parse pass and then repeats an existing, deliberately strict write path K times. Measured cost is about 0.2–0.4 s per answer on fixtures. I estimate 0.6–0.8 s per answer on this repo's 1.1 MB archive, from the measured 339 ms `questions.sh check` plus the other per-answer work. Cost is linear in the number of answered lines, with no quadratic term and nothing unbounded. The dominant cost, re-reading each project's docs per answer, comes from the "one read, no check-to-write window" design. Removing it would weaken a correctness property, so I do not recommend it. The only item worth an optional one-line fix is the per-line temp dirs that pile up until exit. Nothing here needs profiling before merge. The real risk on this branch is E1, the `run_answer` errexit abort that ends the whole loop early. It is a correctness defect, not a performance one, and the correctness critics own it.

## Goal-Alignment Note
- Success criterion (restated verbatim): A markdown report saved to /tmp/claude-1000/-workspace/99be37fe-f3b3-40e0-9c02-7906117fda32/scratchpad/q377/skill-out/performance-review-2026-11-25.md, structured per the performance-reviewer skill.
- Answered: yes — the full branch diff reviewed for performance, with measured per-answer timings
- Out of scope: E1 (`run_answer`'s errexit abort ends the loop early) and E2 (the silent skip of a colon-less typo) are correctness and fail-loud issues for the sibling critics; `install.sh` packaging is not in the diff
- Escalate: nothing new from performance; E1 stays with the correctness and security critics
- Decisions I made: timed on bats fixture repos and this clone's real docs, not on the owner's host repos, so the host per-answer figure is an estimate; graded the per-answer re-read Informational because the write path's correctness design requires it
