# Performance Review — fix/questions-script-two-fixes (pass 3)

**Scope:** `git diff main...HEAD` at 95cd814a, less `docs/reviews/`
**Date:** 2026-12-29
**Based on:** the merged fact-check in stage3.md (k=3), and the last pass's performance review (at d19fe28c), re-checked against the code

**Verdict: no findings.**
- **`next-id` did not get slower.** It used less CPU than the old script in all 10 pairs, by a median of about 7 ms.
- **`counts` shows no measurable slowdown.** The new script was slower in 1 of 3 pairs. By reading the code, it does slightly more work: one extra table row. The last pass timed a row at about 9 ms of CPU, against about 6 s for the whole command here.

### Data Flow and Hot Paths

Both commands are cold paths, run by hand or by an agent. `next-id` runs when a new question is filed. `counts` runs for the weekly digest (`skills/dev-cycle/SKILL.md:1355`).

| File | Lines | Size | ID headings `next-id` matches |
|---|---|---|---|
| `questions.md` | 125 | 10 KB | 3 |
| `questions-archive.md` | 20,002 | 2.16 MB | 501 |
| `watching.md` | 870 | 149 KB | 47 |

**Change since the last pass:** `git diff d19fe28c 95cd814a -- scripts/questions.sh` shows only header comment lines, so that pass's measurements still apply to this code.

**The last review's reasoning, checked against the code:** it holds.
- **`cmd_next_id`** (`scripts/questions.sh:655`): one `grep` over the three files, then `sed | sort -n | tail` on the 551 matched prefixes. This replaces three `parse_entries` awk passes and a four-process pipeline. It is still linear in file size, plus a sort of the matched IDs.
- **`ask_class`** (`:960`): at most two more string comparisons, for judgment entries that are not merge, stopped or blocked. They run in the shell and start no process.
- **`cmd_counts`** (`:982`): the per-entry loop is unchanged. The output loop has one more fixed row, so one more `median_max` call and one more first-option cell. That cost does not grow with the number of entries; `median_max` only sorts that row's waits.

### Measurements

The old script is byte-identical to main's, and its `lib/` is identical to the branch's. Both scripts ran from the reviewed worktree on the same files, in alternating order. `next-id` had one warm-up call per script; `counts` had none. The 1-minute load was about 19 to 24 from other work, so CPU time is the better guide.

| Command | Pairs | Old wall median | New wall median | Old CPU median | New CPU median | Median paired CPU difference (range) | New used more CPU |
|---|---|---|---|---|---|---|---|
| `next-id` | 10 | 36.8 ms | 31.5 ms | 41.6 ms | 35.4 ms | -6.9 ms (-15.8 to -3.3) | 0 of 10 |
| `counts`, 12-23 to 12-29 | 3 | 5.57 s | 5.76 s | 5.92 s | 6.13 s | -26 ms (-82 to +210) | 1 of 3 |

- For `counts`, the new medians are higher, but the median paired difference is negative (wall: -62 ms, range -84 to +197). Three pairs cannot resolve a change of a few milliseconds, so the "about 9 ms" figure rests on the last pass's trace and row timing, which I did not repeat.
- Both scripts print Q-561.
- The `counts` outputs differ only in the split row. The old `real choice` row (13 opened, 12 answered, 10 first option) becomes `build go` (8, 5, 4) plus `real choice` (5, 7, 6).

### Findings

No findings.

No **Legibility-target** field is given, because there is no finding to attach one to. C6 (`counts` reads the whole archive once per answered judgment entry) is settled, and this branch does not change that code.

### Endorsements

- `next-id` hands all its files to one `grep` and passes only the matched heading prefixes to `sed` and `sort`, not the file bodies. `[read: scripts/questions.sh:655-675]`
- The first-option column is chosen by comparing an index with a count taken before the loop. `[read: scripts/questions.sh:1072-1084]`

### Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| — | None | — | — | — |

### Overall Assessment

Performance is no reason to hold this change. `next-id` is slightly cheaper, and `counts` gains the small fixed cost of one row. `counts` takes several seconds on both versions; that cost is older than this branch. No more profiling is needed.

**Checked and found good:** complexity of both commands, processes started per entry, input sizes and growth (the archive is the file that grows), memory held (`next-id` keeps only matched prefixes), and call frequency. The diff touches no cache, lock or database.

**State left behind:** my timing runs have finished, and I changed no tracked file. The worktree had four modified fact-check reports under `docs/reviews/` before I started, and they are still uncommitted. My timing script is `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-questions-script-two-fixes/perf3/time.py`.

## Goal-Alignment Note
- Success criterion (restated verbatim): "a complete performance review in the skill's format, returned as your final message (not written to a file), that says whether `next-id` or `counts` got slower on this repository's own questions files."
- Answered: `next-id` did not get slower; it used about 7 ms less CPU per call. `counts` shows no measurable slowdown; its one extra row costs about 9 ms of CPU by the last pass's measurement, in a command that uses about 6 s. No findings.
- Out of scope: the existing cost of `counts` (C6, settled as Won't-Fix), and correctness, security and interface questions, which belong to the other reviewers.
- Escalate: nothing.
