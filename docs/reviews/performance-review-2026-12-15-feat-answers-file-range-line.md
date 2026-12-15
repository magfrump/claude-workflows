Commit: 1aa2088d

# Performance Review: feat/answers-file-range-line (pass 3 of 3, the final confirming pass)

**Scope:** the full branch, `git diff main...HEAD` at 1aa2088d (main at afaef4f2). Also diffed c2a2d07c..1aa2088d to isolate what changed since pass 2.
**Date:** 2026-12-15
**Based on:** the pass-3 Stage 1 fact-check summary (k=3: no behavioural Incorrect, FC-1 to FC-7 none about cost) and rubric rows C11 and C12.

## Data Flow and Hot Paths

- `check_answer ID` (`scripts/lib/dev-cycle-read.sh:1506-1605`) reads `questions.md` and the archive at MAIN_SHA (predates the branch), calls `answers_index` (cached per MAIN_SHA, `:1317`), and walks every `ANS_ROWS` row (170 today, from 28 answers files with 1,398 lines on main), each costing a here-string `read` plus `ans_names`.
- `entry_at` runs only for an open entry a plain range row reaches: it reads `questions.md` at K (36 KB) and, only if the entry is not there, the archive at K (1,752,941 bytes on main today).

| Caller | How it calls `check_answer` | Index reused? |
|---|---|---|
| `scripts/dev-cycle.sh:243` | in-process loop over argv | yes |
| `scripts/build-loop.sh:1994` (`approval`) and `:3055` (`file_cleared`) | in-process, output to a file | yes |
| `scripts/lib/board-answer.sh:233` | in-process | yes |
| `scripts/lib/board-answer.sh:281` | moves MAIN_SHA on purpose | rebuilt for the new MAIN_SHA, as intended |
| `scripts/lib/board-collect.sh:211-212` | in `$(...)` | yes: warms `answers_index` in the parent first |
| `scripts/lib/rubric-check.sh:332-333` | in `$(...)` | yes: warms in the parent first |
| `scripts/approval-reask-scan.sh:280,297` | in `$(...)` | yes: warms in the parent first |

One 18-ID `--check-answer` call runs `git log` twice, so the index is built once (M1); pass 2's "a call with N IDs can build the index up to N times" was wrong. Cold path: CLI checks run a few times per dev-cycle iteration, board render or merge gate. Changes since pass 2 bearing on cost: the looks-like regex gained `(Q-?)?`, and one glob test sets `cw` per refused range row against an answered entry; neither adds a subprocess, a read or a loop.

## Measurements

Probes ran in /tmp/claude-1000/s/019119643728/scratchpad/2026-12-15-answers-file-range-line/perf, in a clone of main (cd05da1f), scripts from `git archive` of 1aa2088d (vhead/) and afaef4f2 (vmain/). Load average 14 to 31 on 16 cores: every wall-clock figure is an upper bound with wide noise.

- **M1.** 18-ID `--check-answer` on real main: both versions 2 `git log`, 64 `cat-file`, 65 `ls-tree` calls; outputs byte-identical; no `entry_at` ran.
- **M2.** `answers_index` alone, 10 runs × 3 rounds: vmain 560, 654, 510 ms; vhead 578, 547, 543 ms. `%H` adds about 1.2 KB of `git log` output and no measurable time.
- **M3.** `entry_at`: entry in `questions.md` 2.1 to 3.4 ms (8.3 ms at load 30); archive read too (row 24's path) 12.0 to 14.8 ms (36.8 ms at load 30).
- **M4.** Range path end to end (`Q-472..482: [1]`, Q-482 filed after it): 6 keep lines and Q-482's row-24 skip as specified; 51 `cat-file` against 31 for a 1-ID baseline; wall-clock ranges of vmain (1,274 to 2,665 ms) and vhead (1,595 to 3,140 ms) overlap fully.
- **M5.** `ans_names`: 9 µs per non-range miss, 19 µs per range hit, against 2 µs for main's inline compare: about 1.2 ms per ID at 170 rows.
- **M6.** Leading zeros in the queried ID: 10 zeros 0.15 ms, 1,000 25 ms, 10,000 1.67 s, 30,000 16.2 s (quadratic).
- **M7.** t21 7.9 s, t22 8.4 s (t19 2.8 s) at load 30.

No probe processes remain.

## Findings

#### F1 (rubric C11, restated with a correction): `entry_at` reads questions files at K per range-reached open entry, and C11's stated reason for not caching is wrong

**Severity:** Low
**Location:** `scripts/lib/dev-cycle-read.sh:1496-1504`, called from `:1577`
**Move:** Hidden multiplication; question the cache
**Classification:** Macro / Cold path
**Confidence:** High
**Baseline:** 12.0 to 14.8 ms per `entry_at` on row 24's path, 2.1 to 3.4 ms on the common path (M3).
**Legibility-target:** for-orchestrator-synthesis

Evidence:
```
    r="$(git cat-file blob "$1:$f" 2>/dev/null | env LC_ALL=C awk -v id="$2" "$FENCE_AWK$ANSWER_AWK")" || continue
```
(`:1499`; `entry_at` continues to `:1504` — read)

The cost stands as C11 records it; the worst realistic case is 20 entries on row 24, about 0.3 s. C11's reason ("the callers run `check_answer` in a subshell") is wrong: four of the seven call sites call it in-process. The conclusion holds for another reason: a cache keyed on (K, ID) would not hit across distinct IDs, and a per-K heading set saves at most about 20 × 15 ms on a rare path.

**Recommendation:** No code change. Amend C11's reason; keep the revisit trigger (the archive passes about 10 MB).

#### F2 (rubric C12, restated): `ans_names` adds a function call to every row of every ID's walk

**Severity:** Informational
**Location:** `scripts/lib/dev-cycle-read.sh:1559` (call), `:1486-1492` (body)
**Move:** Hidden multiplication
**Classification:** Micro / Cold path
**Confidence:** High
**Baseline:** 9 µs per non-range row against 2 µs inline (M5).
**Legibility-target:** for-orchestrator-synthesis

Evidence:
```
    ans_names "$id" "$a" || continue
```
(`:1559`; the row loop continues to `:1592` — read)

About 21 ms on an 18-ID call, invisible against the call's noise. **Recommendation:** none now; if `ANS_ROWS` reaches thousands of rows, guard the call so only range rows pay for it.

## Coverage notes

- The `(Q-?)?` alternation is constant width; the looks-like pattern stays a plain regular expression. Output on real main is identical to afaef4f2's for 18 IDs.
- `answers_index`: still two walks per MAIN_SHA, built once per caller.
- Leading zeros in `ans_names` (`:1490`) are quadratic (M6), but only for a queried ID whose entry exists on main with that many zeros: the hostile-author class S1 puts out of scope; no finding. Linear form if wanted: `n="${n#"${n%%[!0]*}"}"`.
- t21 and t22 at about 8 s each are proportionate for a gate this central.

## Endorsements

- One multi-ID `dev-cycle.sh --check-answer` call builds `answers_index` once per MAIN_SHA (M1, `:1317`). [unverified — submitted as claim]
- `%H` in `answers_index`'s log format costs no measurable time (M2). [unverified — submitted as claim]

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| F1 | `entry_at` reads questions files at K per range-reached entry; C11's "subshell" reason is wrong, its conclusion stands | Low | `scripts/lib/dev-cycle-read.sh:1496-1504`, `:1577` | High |
| F2 | `ans_names` function call per row per ID | Informational | `scripts/lib/dev-cycle-read.sh:1559` | High |

## Overall Assessment

No new cost since pass 2; on real data output is identical and wall clock indistinguishable from main's; every caller builds the index once. The only real cost is row 24's archive read in `entry_at` (Low, cold, bounded). Nothing here blocks the merge.

## Goal-Alignment Note

- Success criterion (restated verbatim): "a performance review in the performance-reviewer skill's format, returned as your final message, each finding with Severity, Location, verbatim Evidence, Confidence and Legibility-target, ending with the Goal-Alignment Note."
- Answered: yes; all named units and seven call sites covered, with measurements.
- Out of scope: correctness, security and wording (FC-1 included); the quadratic leading-zero case (S1).
- Escalate: to the orchestrator, F1's correction of rubric C11's recorded reasoning; the disposition (no change) stands.
