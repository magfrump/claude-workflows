# Performance Review — fix/questions-script-two-fixes

**Scope:** `git diff main...HEAD` at d19fe28c, less `docs/reviews/`
**Date:** 2026-12-29
**Based on:** the merged fact-check in stage2.md (k=3)

**Verdict: no findings.**
- **`next-id` did not get slower.** It uses about 8 ms less CPU per call.
- **`counts` does slightly more work, too little to see in its run time.** It prints one more table row, about 9 ms of CPU in a command that uses about 6.7 s (roughly 0.1%). The timings alone could not show this, because the machine was heavily loaded. It rests on a comparison of the commands each version runs.

### Data Flow and Hot Paths

Both commands are cold paths, run by hand or by an agent. `next-id` runs once per new question. `counts` runs once per weekly digest (`skills/dev-cycle/SKILL.md:1355`).

Both read this repository's own files:

| File | Lines | Size |
|---|---|---|
| `questions.md` | 125 | 10 KB |
| `questions-archive.md` | 20,002 | 2.16 MB |
| `watching.md` | 870 | 149 KB |

The archive is the one that grows.

- **`cmd_next_id`** (`scripts/questions.sh:655`): one `grep` over the three files, then `sed | sort -n | tail`, replaces three `parse_entries` awk passes and `cut | sed | sort | tail`. It is still linear in file size, plus a sort of the matched IDs.
- **`ask_class`** (`:960`): two more string comparisons, reached only by judgment entries that are not merge, stopped or blocked. No new process.
- **`cmd_counts`** (`:982`): one more fixed row in the output loop. The per-entry loop is unchanged.

### Measurements

The old script is byte-identical to the one at the merge base, and its `lib/` is identical to the branch's. Both scripts ran from the reviewed worktree on the same files, in alternating order, after a warm-up call. The machine has 16 cores, and its 1-minute load ranged from about 11 to 41 because of other work. That makes wall times noisy and CPU time the better guide.

**`next-id`** (both print Q-561)

| Run | Old wall median | New wall median | Old CPU median | New CPU median | New slower (wall) |
|---|---|---|---|---|---|
| 1, 40 pairs | 86.9 ms | 86.8 ms | 50.0 ms | 40.0 ms | 20 of 40 |
| 2, 60 pairs | 69.1 ms | 57.8 ms | 45.2 ms | 35.5 ms | 16 of 60 |

In run 2 the median paired CPU difference was -8.5 ms, and the new script used more CPU in 3 of 60 pairs. Run 1 counted CPU in 10 ms steps, so run 2 is the finer figure.

**`counts`**

| Window | Pairs | Old wall median | New wall median | Old CPU median | New CPU median | New slower (wall) |
|---|---|---|---|---|---|---|
| Week 12-23 to 12-29, run 1 | 12 | 7.83 s | 8.38 s | 7.11 s | 7.29 s | 8 of 12 |
| Week 12-23 to 12-29, run 2 | 16 | 9.17 s | 9.64 s | 6.73 s | 6.77 s | 11 of 16 |
| Month 12-01 to 12-31 | 8 | 7.30 s | 7.02 s | 7.55 s | 7.30 s | 2 of 8 |
| Empty window, 2027-06 | 10 | not kept | 9.60 s | not kept | 5.49 s | 3 of 10 |

- The new script was slower in 24 of 46 pairs overall. The weekly window leaned slower in both runs, and the other two leaned faster.
- Paired differences ranged from about -2.3 s to +5.1 s, so these timings cannot resolve a change of a few milliseconds.
- For the empty window the median paired difference was -549 ms wall and -45 ms CPU. I did not keep its old medians.

**Work done by `counts`, weekly window** (one `bash -x` trace of each version)

- **Unchanged:** `date` 606, `git` 3, `parse_entries` 2, `ask_class` 504, `route_home` 504, `days_between` 50.
- **Up by the one new row:** `median_max` 6 to 7, `awk` 58 to 60, `sort` 6 to 7, `tr` 6 to 7.
- **Also up:** 399 more `[[ ]]` tests, which are shell builtins and start no process.
- **Cost of a row:** 100 repeats of a row's `median_max` call and first-option cell took 0.93 s of CPU, so about 9 ms each.

The two outputs differ only in the new `build go` row and the `real choice` row it was split from.

### Findings

No findings.

No **Legibility-target** field is given, because there is no finding to attach one to. The archive read once per answered judgment entry (C6) is already settled, and the branch does not change it: the trace shows no extra per-entry process.

### Endorsements

- `next-id` passes all its files to one `grep` and sends only the matched heading prefixes on to `sed` and `sort`, not the file bodies. `[read: scripts/questions.sh:655-675]`
- The first-option column is chosen by comparing an index with a count taken once before the loop. `[read: scripts/questions.sh:1072-1084]`

### Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| — | None | — | — | — |

### Overall Assessment

Performance is no reason to hold this change. `next-id` is slightly cheaper, and `counts` gains a fixed cost of one row that does not grow with the files. `counts` was already slow, at 5 s or more per run here, and the branch neither causes nor worsens that in any way that matters for a weekly command. No more profiling is needed for this branch.

**Checked and found good:** complexity of both commands, processes started per entry, size and growth of the inputs, memory held (`next-id` keeps only matched prefixes), and how often each command is called. The diff touches no cache, lock or database.

**State left behind:** no process of mine is still running, and I changed no tracked file. My scripts and trace output are in `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-questions-script-two-fixes/perf2`.

## Goal-Alignment Note
- Success criterion (restated verbatim): "a complete performance review in the skill's format, returned as your final message (not written to a file), that says whether `next-id` or `counts` got slower, by measurement on this repository's own questions files."
- Answered: `next-id` did not get slower; it uses about 8 ms less CPU per call. `counts` does about 9 ms more CPU work in about 6.7 s, shown by trace and by timing one row, and not visible in end-to-end timings on this loaded machine. No findings.
- Out of scope: the existing cost of `counts` (C6, settled as Won't-Fix), and correctness, security and interface questions, which belong to the other reviewers.
- Escalate: nothing.
