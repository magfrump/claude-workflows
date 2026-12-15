Commit: c2a2d07c

# Performance Review: feat/answers-file-range-line (confirming pass)

**Scope:** the whole branch, `git diff main...HEAD` at c2a2d07c. I compared it with pass 1's commit 553328f2 to isolate the fix commit 7339d4d4.
**Date:** 2026-12-15
**Based on:** the Stage 1 fact-check summary (k=3) in shared-p2-s2.md and the pass-1 rubric rows C11 and C12.

## Data Flow and Hot Paths

- **Callers.** `check_answer` runs once per queried ID, from `dev-cycle.sh --check-answer`, the board, `approval()` and `--cycle-diff`. These are cold CLI paths, run a few times per dev-cycle iteration, with no request load.
- **Index build.** `answers_index` runs one `ANSWERS_FILE_AWK` pass per answers file. Today that is 28 files, 1,414 lines and 170 rows. Pass 1 says the callers run `check_answer` in a subshell, so a call with N IDs can build the index up to N times.
- **Per-row work.** Each ID walks all 170 `ANS_ROWS` rows in bash.
- **What changed since pass 1.**
  - In the awk: `note()` runs on each non-blank line that is not an answer line, and on each fence line. It does a `sub()` on one row string only when `rp` is set.
  - In `check_answer`: `rw=""` on each row, `fw="$rw"` once, and the `own=1` assignment.
  - `entry_at`, `ans_names` and the `answers_index` git calls are unchanged since pass 1.

All of this code reads its whole enclosing unit: `ANSWERS_FILE_AWK` at scripts/lib/dev-cycle-read.sh:1258-1286, `answers_index` at :1313-1352, `ans_names` at :1479-1485, `entry_at` at :1489-1496 and `check_answer` at :1499-1594.

## Measurements

All probes ran in /tmp/claude-1000/s/622962105688/scratchpad/2026-12-15-answers-file-range-line/p2-perf. The machine was shared, with load average about 3.

**M1. The awk over the real answers files, one process per file (the real call pattern).**
- Method: `source lib-$c.sh`, then `awk "$FENCE_AWK$OPTION_AWK$ANSWERS_FILE_AWK" "$f"` over the 28 `docs/human-author/answers-*` files on main, 10 passes, 3 interleaved rounds.
- Mean per pass of 28 processes:

| Version | Round 1 | Round 2 | Round 3 |
|---|---|---|---|
| 553328f2 | 28.4 ms | 25.8 ms | 25.8 ms |
| c2a2d07c | 28.2 ms | 29.5 ms | 28.6 ms |

- Both versions emit the same 170 rows.
- Conclusion: process startup dominates, and the two versions cannot be told apart.

**M2. The awk alone on a 50x scaled corpus.**
- Method: `awk -f prog-$c.awk big2.txt`, where big2.txt is the 28 files normalised with `awk 1` and concatenated 50 times (70,700 lines, 8,500 rows from both versions). 10 runs, 3 rounds.

| Version | Round 1 | Round 2 | Round 3 | Mean |
|---|---|---|---|---|
| 553328f2 | 42.2 ms | 45.6 ms | 46.7 ms | 44.9 ms |
| c2a2d07c | 51.6 ms | 53.5 ms | 48.6 ms | 51.2 ms |

- The difference is +6.35 ms over 70,700 lines, about 90 ns per line. That is about 14% on the awk alone.
- At today's 1,414 lines this is about 0.13 ms per index build. Even at 18 builds in one 18-ID call, it is about 2.3 ms.
- Growth is linear in the number of lines.

**M3. End to end.**
- Method: `bash v-$c/scripts/dev-cycle.sh --check-answer` over 18 IDs, run against the real main. The IDs were 6 live open entries, Q-463 to Q-470 (the motivating range), and Q-300, Q-200, Q-100 and Q-050. 5 calls per round, 6 rounds, order alternated.
- The outputs of the two versions are byte-identical (`diff` is empty).
- Mean ms per call:

| Version | R1 | R2 | R3 | R4 | R5 | R6 | Median |
|---|---|---|---|---|---|---|---|
| 553328f2 | 1067 | 1076 | 1175 | 1067 | 1024 | 1018 | 1067 |
| c2a2d07c | 1086 | 1383 | 1217 | 1004 | 1179 | 1022 | 1132 |

- The medians differ by 65 ms. That is smaller than HEAD's own spread across rounds (1004 to 1383 ms), and 30 times what M2 and M4 can account for. I read it as load noise, not a cost of the change.

**M4. The two new per-row string variables.**
- Method: a bash loop of 30,600 iterations.

| Loop body | Cost per row |
|---|---|
| `rw=""; fw="$rw"` | 1,221 ns |
| empty loop | 971 ns |
| the existing here-string `IFS=$'\t' read -r id p l res d c k t <<<"$row"` | 14,392 ns |

- So the two variables add about 0.25 µs per row. At 170 rows × 18 IDs that is about 0.8 ms per call.

No probe processes are left running. `ps -eo pid,etimes,cmd | grep -F p2-perf` finds none.

## Findings

Nothing new since pass 1. Two pass-1 findings still apply at HEAD unchanged, restated below for completeness. Both are already acknowledged in the rubric, and I do not ask for a change.

#### F1 (pass-1 F1, rubric C11): `entry_at` re-reads the questions archive at K per entry on row 24's path

**Severity:** Low
**Location:** `scripts/lib/dev-cycle-read.sh:1489-1496`, called from :1570
**Move:** Hidden multiplication
**Classification:** Macro (one archive blob read per range-reached open entry) / Cold path (a CLI check run per dev-cycle iteration)
**Confidence:** High
**Baseline:** about 30 ms per entry on row 24's path, measured in pass 1 on this repository's 1.7 MB archive (performance report at 553328f2). The archive is still 1,732,185 bytes at HEAD (`wc -c`).

Evidence:
```
    r="$(git cat-file blob "$1:$f" 2>/dev/null | env LC_ALL=C awk -v id="$2" "$FENCE_AWK$ANSWER_AWK")" || continue
```

- `entry_at` is called once per open entry that a range line reaches, and only after the window check and the row 23 check pass.
- It reads `questions.md`, and then the whole archive when the entry is not in `questions.md`.
- 7339d4d4 did not touch it or its call site. The worst realistic case is 20 entries, about 0.6 s, on a path that runs at most once per entry per iteration.
- In M3 the path did not run: no queried open entry was reached by a range. So I did not re-measure it.

**Recommendation:** none now. Keep the recorded revisit trigger (the archive passes about 10 MB).
**Legibility-target:** for-orchestrator-synthesis

#### F2 (pass-1 F2, rubric C12): the here-string `read` dominates the per-row walk

**Severity:** Informational
**Location:** `scripts/lib/dev-cycle-read.sh:1546`
**Move:** Hidden multiplication
**Classification:** Micro / Cold path
**Confidence:** High
**Baseline:** 14,392 ns per row, measured in M4 above.

Evidence:
```
    IFS=$'\t' read -r id p l res d c k t <<<"$row"; rw=""
```

- The walk costs about 14 µs per row × 170 rows per ID.
- The branch's own additions are about 5 µs per row (`ans_names`, from pass 1) and about 0.25 µs per row (`rw`/`fw`, M4).

**Recommendation:** none now. If `ANS_ROWS` reaches thousands of rows, a prefix test on the raw row before the `read` is the lever.
**Legibility-target:** for-orchestrator-synthesis

## Coverage notes (brief "Performance critic" items)

- **`note()` in `ANSWERS_FILE_AWK`.** It adds about 90 ns per input line at scale (M2) and nothing measurable on the real files (M1). The `sub()` runs at most once per range row, because `rp` is reset after each call, and it runs on a short row string. It never loops, and it keeps no state beyond `rp`.
- **`rw` and `fw` in `check_answer`.** About 0.25 µs per row (M4), under 1 ms per 18-ID call.
- **The pass-1 conclusion "no distinguishable per-call or index cost" still holds at HEAD.** The end-to-end runs (M3) show no difference outside load noise, and the outputs are identical.
- **The `own`/row-25 widening (A2's fix).** It changes when a skip is printed, not how much work is done. It adds no read or subprocess.
- **The merge c2a2d07c.** It touched no file of this change. The v-c2a2d07c copy carries main's other script changes, and the identical output (M3) agrees.
- **The regexes.** The range and looks-like patterns are unchanged since pass 1, so pass 1's "linear under mawk" (its F3) still applies. I did not re-measure.

## Endorsements

- The awk's added cost is linear in the answers-file line count, about 90 ns per line, measured on a 70,700-line corpus (M2, `scripts/lib/dev-cycle-read.sh:1258-1286`). I verified one input size only, not linearity across sizes. [unverified — submitted as claim]

## Overall Assessment

The fixes since pass 1 do not change pass 1's conclusion:
- **The awk change.** `note()` costs about 0.13 ms per index build on real data.
- **The bash change.** `rw`/`fw` costs under 1 ms per 18-ID call.
- **End to end.** Calls are indistinguishable from 553328f2 at about 1.07 to 1.13 s median, and the output is identical.
- **What remains.** The only cost worth noting is still pass 1's `entry_at` archive re-read (F1, Low, cold path, acknowledged with a revisit trigger).

No further profiling is needed.

## Goal-Alignment Note

- **Success criterion:** "a performance review, structured per the performance-reviewer skill, returned in full as your final message, that covers every item of the brief's "Performance critic" section with a finding or a one-line coverage note, each measurement with its command and result."
- **Answered:**
  - `note()` and the two new string variables add nothing measurable at today's data size. The awk alone is about 14% slower at 50x scale, about 90 ns per line.
  - The pass-1 conclusion holds.
  - Pass-1 F1 (Low) and F2 (Informational) are restated as still applying. No new finding.
- **Out of scope:**
  - Correctness and security of the new rules.
  - Re-timing `entry_at` (its path did not run on the real data, and its code is unchanged since pass 1).
- **Escalate:** none.
