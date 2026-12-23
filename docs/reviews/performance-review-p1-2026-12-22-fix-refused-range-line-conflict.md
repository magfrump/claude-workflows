Commit: a6df247a

# Performance Review — fix/refused-range-line-conflict

**Scope:** `git diff main...HEAD` at a6df247a. The only runtime change is in `scripts/lib/dev-cycle-read.sh`; the rest is docs, usage text and tests.
**Date:** 2026-12-22
**Based on:** fact-check report `fc1.md` (k=1), plus my own process-count and unit-cost probes (below).

**Result:** one Informational finding, nothing to fix before landing. The brief's requirement of no measurable extra time for a listing of all open entries holds: git process counts for open entries are identical on old and new code.

### Data Flow and Hot Paths

- **Index step:** `answers_index` reads each owner answers file once per `MAIN_SHA`. The diff adds one `option(r)` call per range line inside the awk that already runs, and starts no new process.
- **Per-entry step:** `check_answer` walks the index rows for each entry. The new branch (row 26) runs only when all of these hold:
  - the entry is answered `keep`, `drop` or `done`;
  - a refused range line spans it;
  - that line starts with a different option.

  It then runs at most one `git blame` (`line_commit`) and one `entry_at` (one or two `git cat-file | awk` reads).
- **Path temperature:** cold. Callers are the `--check-answer` CLI, the merge gate, the rubric gate, the board listing and `approval-reask-scan.sh`. None is a request handler.
- **Data sizes on this branch:** 29 answers files (1,455 lines) holding one range line, `Q-463..469: [1]`, which the reader accepts. `questions.md` is 39,334 bytes and `questions-archive.md` is 1,836,420 bytes. No refused range line exists today, so the new branch does not run on current data.

**Process counts, old (main) against new (a6df247a).** The fixture had 10 open and 20 answered entries, each group passed to one `--check-answer` call through a counting `git` shim. I counted processes because machine load was about 35 to 50, which makes small timing differences unreliable.

| Case | Old | New |
|---|---|---|
| No range line, 10 open | 11 cat-file, 2 log, 22 ls-tree | identical |
| One refused range, 10 open | 11 cat-file, 2 log, 22 ls-tree | identical |
| Five refused ranges that do not reach, 10 open | 11 cat-file, 2 log, 22 ls-tree | identical |
| No range line, 20 answered | 21 cat-file, 2 log, 42 ls-tree | identical |
| One refused range, same option, 20 answered | 21 cat-file, 2 log, 42 ls-tree | identical |
| One refused range, conflicting, 20 answered | 21 cat-file, 0 blame | 41 cat-file, 20 blame |
| Five refused ranges, other option, not reaching, 20 answered | 21 cat-file, 0 blame | 221 cat-file, 100 blame |

This is process-count evidence. It does not reproduce the author's wall-clock figures, which the fact-check left Unverifiable. An open listing can also contain entries already answered but not yet archived, and only those could take the new branch.

### Findings

#### 1. Row 26 dates the same refused line again for every entry it contradicts

**Severity:** Informational
**Location:** `scripts/lib/dev-cycle-read.sh:1641-1649`
**Move:** Count the hidden multiplications
**Classification:** Micro (fixed cost per entry-and-line pair) / Cold path (CLI and gate calls; the branch needs an answered entry and a contradicting refused range line)
**Confidence:** High on the mechanism (process counts above); High that impact is negligible at today's sizes
**Baseline:** `line_commit` median 11 ms wall, measured 2026-12-22 on this repo (three runs of `line_commit docs/human-author/answers-12-14-26.txt 9`, load average about 50)
**Legibility-target:** for-orchestrator-synthesis

**Evidence:**
```
          if [[ "$res" == undated ]]; then k=""
          elif ! k="$(line_commit "$p" "$l")"; then k=""; why+=", and has no commit git blame can name as its last change"; fi
          if [[ -z "$k" ]] || entry_at "$k" "$a"; then
```

The blame result depends only on the path and line, but it is recomputed for each entry. A plain range line is dated once, in `answers_index`. The added cost is (contradicted answered entries) × (refused lines walked). A line that reaches the entry ends the walk, so only lines that do not reach it accumulate: the fixture's 5 lines × 20 entries gave exactly 100 blames.

`entry_at` adds a median of about 47 ms for an archived entry and 52 ms for one in neither file. One pair therefore costs roughly 60 ms. An "over 20 entries" range is refused but still spans what it names, so the 20-entry limit does not bound this. If one such line contradicted all 458 entries, a full scan would gain about 29 s (458 × 63 ms, an extrapolation). I found no caller that routinely checks every entry.

**Recommendation:** No change needed to land. Do not move the dating into `answers_index`: that would charge every open listing for a blame per refused line, which the design avoids. If refused ranges ever become common, memoize `line_commit` by path and line. The cache must live in the calling shell, because `board-collect.sh`, `rubric-check.sh` and `approval-reask-scan.sh` call `check_answer` inside `$(...)`, where a cache would be lost.

### Endorsements (evidence-gated)

- The new blame sits behind the test that the recorded option and the line's option are both real and different, and the open-entry case returns in the `elif` before it. `[read: scripts/lib/dev-cycle-read.sh:1635-1652, with line_commit at 1326-1332 and entry_at at 1553-1560]`
- For a line already marked `undated`, the branch sets `k=""` rather than running the failed blame again. `[read: scripts/lib/dev-cycle-read.sh:1644-1646]`
- The range line's own option is computed in the existing awk pass and carried in the existing HINT field, with no second read of the file. `[read: scripts/lib/dev-cycle-read.sh, ANSWERS_FILE_AWK range branch and END block]`

### Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | Row 26 dates the same refused line again for every entry it contradicts | Informational | `scripts/lib/dev-cycle-read.sh:1641-1649` | High |

### Overall Assessment

The performance posture is sound. The extra work is deferred to the one case that needs it, and open entries pay nothing in git processes. The remaining cost is a small per-pair constant on a cold path that no current data reaches. There is no structural problem, and no further benchmarking is needed to land. The wall-clock figures in the research doc remain unreproduced, but the process counts support the same conclusion without them.

**Probe notes:** My first process-count run was void (zsh passed all IDs as one argument), so I discarded it and reran it under bash; the table is from the rerun. All probes ran in my scratch directory and have exited. The checkout was only read.

## Goal-Alignment Note

- **Success criterion:** "a critique structured per the performance-reviewer skill, returned whole in your final message, with a line `Commit: a6df247a` at the top."
- **Answered:** Yes. The performance review is complete, with one Informational finding, and the brief's no-extra-time requirement for open entries is supported by identical process counts.
- **Out of scope:** correctness, security and API consistency of row 26; the fact-check items already being fixed; bats suite run time, which I did not measure.
- **Escalate:** Nothing.
