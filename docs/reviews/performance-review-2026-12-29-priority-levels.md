Commit: b83da449

# Performance Review: feat/priority-levels, pass 2 (fix range)

**Scope:** `git diff 69b09af0..b83da449`
**Date:** 2026-12-29
**Based on:** `docs/reviews/code-fact-check-report-2026-12-29-priority-levels.md` (its one performance claim, 3b, is Mostly Accurate: about 12 ms per further brief there, 29 ms in pass 1)

### Data Flow and Hot Paths

The range adds a few patterns to the list reader (`LEVELS_AWK`), an array of briefs and a level key to the comparison (`LEVELS_DIFF_AWK`), and one read of the brief when `--start` or `--prompt` finds it unlisted. All of it is cold: a few calls an hour, one to a few briefs each, on a list of 100 to 300 lines. The skill also changes how much of the list the final message prints; that costs tokens, not CPU.

Old (69b09af0) and new (b83da449) scripts were timed on the same throwaway repo: medians of 7 runs, mawk 1.3.4, load average 7 to 16. Lines are synthetic, about 200 bytes, the first 20 with a brief.

| Case (ms, old / new) | 100 items | 300 items | 3000 items |
|---|---|---|---|
| `--check-level`, 1 brief | 40 / 53 | 47 / 74 | 152 / 181 |
| `--check-level`, 5 briefs | 95 / 94 | 140 / 254 | 699 / 692 |
| `--check-level`, 20 briefs | 286 / 251 | 599 / 864 | 2926 / 2689 |
| `--check-level all` | 37 / 39 | 81 / 100 | 249 / 227 |
| `--cycle-diff`, list changed | 73 / 81 | 130 / 170 | 184 / 241 |
| `--cycle-diff`, 80 `--sorted` options | not run / 91 | not run / 139 | not run / 242 |
| `--start`, refused for level 2 | not run | 753 / 693 | not run |
| `--start`, refused as unlisted (the new read) | not run | n/a / 566 | not run |

The machine was busy, so the old/new gaps are mostly noise: the largest, at 300 items, does not appear at 3000, where added parsing would show most. The real first list (109 items) still parses under the stricter reader, in 67 ms.

**Pass 1's findings.** Finding 1 (the final message reprinting every unsorted item) is fixed for every iteration after the one that adds the items; what is left is below. Finding 2 (the list parsed once per brief) stays as the author's Won't-Fix, which these timings support.

### Findings

#### 1. The iteration that creates the list still prints all of it once

**Severity:** Informational
**Location:** `skills/dev-cycle/SKILL.md:1775`
**Move:** What is the size of N
**Classification:** Macro (output grows with the items added) / Cold path (once per list; later iterations add few items)
**Confidence:** Medium: it depends on reading "new this iteration" as covering the first batch
**Legibility-target:** for-author
**Baseline:** 22,949 bytes, the `## New, not sorted` section of the first list, measured with `wc -c` on the text in `docs/working/research-2026-12-29-priority-levels.md`

**Evidence:**

```
then the lines under New, not sorted, in full (past 20, those new this iteration and those suggested 1, then a count and the file's path)
```

All 109 items are new in the iteration that creates the file, so the limit does not apply and that message carries about 23 KB, roughly 5,700 tokens at 4 bytes a token (an estimate). Later messages repeat only the five items suggested 1, about 1.3 KB (measured). A single full print costs little, and the owner may want it; the file's path would serve as well.

**Recommendation:** Optional. To hold the limit in the first message too, print those suggested 1, then up to 20 of the other new ones, then the count and path.

### Endorsements (evidence-gated)

- The new "takes the brief of" rule looks the brief up in an array filled while the base copy is read, so it adds no scan of the list per line. `[read: scripts/build-loop.sh:3064-3077]`
- The new read of an unlisted brief comes after the cheaper state and level checks in the `elif` chain, and is one `git cat-file` into one awk pass. `[read: scripts/build-loop.sh:2275-2285]`

### Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | The iteration that creates the list still prints all of it once | Informational | `skills/dev-cycle/SKILL.md:1775` | Medium |

### Overall Assessment

The fixes add no cost that can be told from noise at 100 to 300 lines, and none that grows faster than the list. Pass 1's one Medium finding is fixed for repeated iterations, leaving a single large message when the list is created. The skill file grows by 836 bytes (0.5%) in this range. Nothing here needs a change before landing, and no further profiling is needed.

## Goal-Alignment Note

- **Success criterion (verbatim):** "a critique saved to /workspace/.worktrees/wt-2026-12-29-priority-levels/docs/reviews/performance-review-2026-12-29-priority-levels.md (overwriting pass 1's), structured per the performance-reviewer skill."
- **Answered:** whether pass 1's two findings hold up, and old against new run time for `--check-level` and `--cycle-diff` at 100, 300 and 3000 items and for a refused `--start` at 300.
- **Out of scope:** correctness, security and naming; a `--start` that succeeds, `--prompt` and `--land-cycle` were read, not timed; the token figure is an estimate from bytes.
- **Escalate:** nothing.
