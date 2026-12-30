# Performance Review — fix/questions-script-two-fixes

Commit: 7c65e7f9

**Scope:** `git diff main...7c65e7f9`; only `scripts/questions.sh` has runtime effect
**Date:** 2026-12-29
**Based on:** the fact-check results in `shared1b.md` (Incorrect and Mostly Accurate items only; none is a performance claim)

### Data Flow and Hot Paths
Both commands are cold paths: `next-id` runs by hand or when an entry is filed, `counts` once a week. Their inputs are `questions.md` (10 KB), `questions-archive.md` (2.16 MB, 501 entries, growing) and `watching.md` (149 KB).

I timed main's script against 7c65e7f9's on these files. The machine was busy (load about 24 on 16 cores), so treat small gaps as noise.

| Command | main | 7c65e7f9 |
|---|---|---|
| `next-id`, 3 runs each | 27–29 ms | 22–25 ms |
| `counts --since 2026-12-01 --until 2026-12-31`, 2 runs each | 5.8 s, 7.2 s | 6.0 s, 5.7 s |

`next-id` gave Q-561 on both. The `counts` stdout differed only in the `real choice` row and the new `build go` row.

### Findings

#### `counts` rereads the whole archive once per answered judgment entry (already on main; not caused by this diff)

**Severity:** Informational
**Location:** `scripts/questions.sh:1055`
**Move:** Count the hidden multiplications
**Classification:** Macro (entries × archive size) / Cold path (weekly counter, run by hand or by the digest)
**Confidence:** High on the mechanism; Medium on its share of the run time, which I did not profile
**Baseline:** 5.7 s wall time for `counts --since 2026-12-01 --until 2026-12-31` at 7c65e7f9, measured in this review (second run)
**Legibility-target:** for-orchestrator-synthesis

**Evidence:**
```
            r="$(awk -v id="$id" "$FENCE_AWK$ANSWER_AWK" "$ARCHIVE")" || r=""
```
[excerpt from inside `cmd_counts`, lines 980–1088; the function continues]

The loop starts one `awk` over the 2.16 MB archive for each judgment entry answered in the window. The cost grows with entries in the window times archive size. The diff leaves this line and its call count alone: go entries went through it before as `real choice`. A few seconds once a week does not matter.

**Recommendation:** No change on this branch. If the weekly run ever becomes annoying, read all the answers in one pass.

### Endorsements
- `next-id` now reads its files with one `grep` instead of three `parse_entries` passes, and is no slower than main on the current files. `[unverified — submitted as claim]`
- The `build go` row adds one fixed row to the output loop, and no extra read of the archive or of git history. `[unverified — submitted as claim]`

### Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | `counts` rereads the archive per answered judgment entry (already on main) | Informational | `scripts/questions.sh:1055` | High (mechanism) |

### Overall Assessment
Nothing here blocks landing on performance grounds. `next-id` measured slightly faster than main, and `counts` showed no difference beyond noise. The only scaling concern was there before this branch, on a weekly cold path. No further profiling is needed for this change.

## Goal-Alignment Note
- **Success criterion:** "a performance critique structured per the performance-reviewer skill, returned as your final message (not written to a file)."
- **Answered:** I read `cmd_next_id`, `ask_class`, `archive_dates`, `median_max` and `cmd_counts` whole at 7c65e7f9, and timed both commands against main on the real questions files.
- **Out of scope:** correctness, security, the fact-check's wording corrections, and test run time. The worktree has uncommitted edits to `scripts/questions.sh`, `test/questions-doc.bats` and the research doc; I did not review them. The questions files I timed against had no uncommitted changes. I edited no tracked file, and no probe is still running.
- **Escalate:** nothing.
