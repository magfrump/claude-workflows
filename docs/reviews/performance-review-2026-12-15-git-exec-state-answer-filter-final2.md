Commit: fe2dd03c

# Performance Review — feat/git-exec-state-answer-filter (final confirming pass 2, after the merge of main)

**Scope:** `git diff refs/heads/main...HEAD -- . ':!docs/reviews'` (17 files, 1,186 added lines), with attention on what changed since the previous final pass at dffa3867 (7de62b97, 6c54e869, docs, and the merge fe2dd03c bringing main's range-line reader into `check_answer`)
**Date:** 2026-12-15
**Based on:** Stage 1 merged fact-check summary (k=3 at fe2dd03c, no Incorrect) in the shared review context; replicates `docs/reviews/code-fact-check-report-2026-12-15-feat-git-exec-state-answer-filter-r1.md`, `-r2.md`, `-r3.md`. Considered overrides: `docs/reviews/override-log.md` lines 1144-1158.

## Data Flow and Hot Paths

The unit has three paths that cost anything:

1. **Digest section 7c** (`scripts/dev-cycle.sh` section 7c → `ges_section` in `scripts/lib/git-exec-state.sh`): one `git_exec_snapshot` walk of the main checkout in tag mode, one perl filter, a sort, a hash, and an awk split and compare. It runs once per dev-cycle digest, so a few times a day. It does not call `check_answer`, so the merged range-line reader adds nothing here. I measured `ges_load && ges_snapshot` on this checkout (read-only, output in my scratch directory): **11.5 s, 585 records, under load average 19 to 35 on 16 cores** (other sessions). This fits the documented 7 to 9 s warm and 19.75 s cold, and the research doc's "For the dev cycle" already routes it to the roadmap as at its trigger (`docs/working/research-2026-12-15-git-exec-state-answer-filter.md:115`). I file nothing new on it.
2. **`--git-exec-baseline Q-NNN`** (`ges_baseline`): run by hand, once per 7c entry the owner answers. It is a cold path. It calls `check_answer` once, then on `keep` only, takes one snapshot and writes one file. Since dffa3867 the only code change is an ordering change. The heading regex now runs before the decline branch, which is a constant-time string test; the snapshot still runs only after a `keep`. Through `check_answer`, the merge brings in main's `answers_index` range-line work: one `git blame -L` (`line_commit`) per keep/drop/done range line in each answers file, plus an `entry_at` (two `git cat-file | awk`) per range row that reaches the ID. `answers_index` caches this per `MAIN_SHA` (`ANS_FOR`). Measured: `scripts/dev-cycle.sh --check-answer Q-481` on this repo takes **0.76 to 0.83 s** (3 runs, same load), with 29 answers files and 1 range line on main.
3. **The t20 differential test** (`test/scripts/git-exec-state.bats:147-218`): for each case it runs both `check_answer` and `ges_baseline`, plus a snapshot of a small fixture repo on each write. A static count gives 116 cases, under the test's own 150-case cap (`:217`). It is the file's dominant cost (override-log C9).

## Findings

#### The t20 corpus has about 34 cases of headroom under its own run-time cap, and the fact-check's advisory would spend it

**Severity:** Informational
**Location:** `test/scripts/git-exec-state.bats:216-217`
**Move:** Size of N
**Classification:** Micro (fixed cost per case) / Cold path (test suite, not runtime)
**Confidence:** Medium (the case count is static, from reading each `both` call; not instrumented)
**Legibility-target:** the next fix round, if it adds range-line cases to the corpus
**Baseline:** 75 s for this one test at fe2dd03c and 78 s at dffa3867, run back to back on `git archive` extracts under load average about 24 (my scratch run, 2026-12-15). Unloaded, C9 records 29 s.

Evidence:
```
    # The revisit trigger of this test's run time (docs/reviews/override-log.md, 2026-12-15): past 150 cases it moves to its own file.
    [ "$NT" -le 150 ] || { echo "the corpus has $NT cases: move this test to its own file"; return 1; }
}
```
(the final lines of the `@test` at :147. The unit closes at :218)

The merge did not slow the test: 78 s before and 75 s after, the same within noise. So the range-line reader costs the corpus nothing measurable. Stage 1's advisory (r1, r2) is that the corpus has no range-line case. Range-line histories need an answers file and, for keep/drop/done, a blame. They are among the dearer cases, and 6 to 10 of them (the number the replicates probed) use a quarter of the remaining headroom. This is not a problem now. The trigger is pinned by a test and fails loudly, so it cannot be crossed silently.

**Recommendation:** If range-line cases are added, add the few that cover distinct rows (23, 24, the row-20 backing) rather than a sweep, and leave C9's trigger as the gate. No change is needed otherwise.

## Considered overrides re-checked

- **C31** (tag mode walks an embedded repo's common dir again per worktree context, Defer; its trigger is the 2026-09-27 row's "about 10 s per snapshot"). My 11.5 s reading is over 10 s but was taken under load average 19 to 35. The research doc already records that row as at its trigger and routes the scan-cost cut to the roadmap. The merge did not touch `cc-exit-scan.sh` beyond the branch's own comment lines (`git diff dffa3867 HEAD -- devcontainer-config/` has no non-comment line). It is not re-filed. The premise is unchanged and the route already exists.
- **C9** (differential test run time, Defer). Neither part of its trigger has fired: 116 cases ≤ 150, and the test is not shown to set a `--jobs` floor. The merge did not change its cost (above). Not re-filed.
- **C10** (`ges_recorded` reads records oldest first) and **C11** (temp dir left on interrupt): no code change since. Not re-filed.

## Endorsements

- `ges_baseline` still takes a snapshot only after `check_answer` prints `keep ID` and the heading matches. The 7de62b97 reorder moved only the constant-time heading regex ahead of the decline, so a decline or refusal costs one `check_answer` and no scan walk. [read: scripts/lib/git-exec-state.sh:128-158]
- Section 7c's digest path does not call `check_answer`, so main's range-line reader (per-range-line `git blame`) adds no cost to the digest. [unverified — submitted as claim]
- `answers_index` computes its rows once per `MAIN_SHA` (`ANS_FOR`), so the one `check_answer` call in `ges_baseline` pays the per-range-line blame at most once. [read: scripts/lib/dev-cycle-read.sh:1329-1370]
- The merge of main did not change the t20 differential test's run time measurably: 78 s at dffa3867 and 75 s at fe2dd03c, back to back under the same load. [unverified — submitted as claim]

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | t20 corpus headroom (about 34 cases) under its 150-case cap; range-line cases would spend it | Informational | `test/scripts/git-exec-state.bats:216-217` | Medium |

## Overall Assessment

The performance posture is unchanged from the closed-out pass at dffa3867. The branch's only code change since then is a reorder in `ges_baseline` with no cost. The merged range-line reader touches only the owner-triggered baseline mode, a cold path at about 0.8 s, and the test corpus, where it showed no measurable change. The one real cost in the unit is the section 7c scan walk, about 7 to 12 s a digest depending on load. It is already acknowledged and routed to the roadmap with its trigger recorded. Nothing here blocks landing. Profiling would only matter for the scan-cost roadmap item, which is outside this unit.

## Goal-Alignment Note

**Success criterion (verbatim):** "a markdown report saved to docs/reviews/performance-review-2026-12-15-git-exec-state-answer-filter-final2.md, structured per the performance-reviewer skill."

**Answered:** The full branch was reviewed for performance against main, with attention on the merge. The merge brought in no performance regression: the t20 test took 78 s before and 75 s after under the same load, and `--check-answer` takes about 0.8 s. I found one Informational finding and no finding at Low or above.

**Out of scope:** The cost of main's range-line reader in itself: `line_commit`'s blame per range line grows with answers-file count and history depth. That is main's code, it affects every `check_answer` caller, and only 1 range line exists today. The correctness of claims 1 to 6 in the shared context belongs to the fact-check and API critics.

**Escalate:** None.

**Questions / Decisions:** None.
