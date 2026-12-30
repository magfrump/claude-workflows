Commit: 1587a2d6

# Performance Review: feat/priority-levels, pass 3 (full branch)

**Scope:** `git diff main...1587a2d6`
**Date:** 2026-12-29
**Based on:** the merged stage 1 fact-check of pass 3 (it lists no performance claim as needing attention)

### Data Flow and Hot Paths

`--check-level` reads the priority list from the default branch in one awk pass per brief named. `--cycle-diff` and `--land-cycle` parse the base and new copies when the list changed, compare them in a third awk pass, then look up a brief for some of the lines that pass prints. `--start` and `--prompt` read the list once, for one brief. All of it is cold: a list of 100 to 300 lines, one to a few briefs per call, a few calls an hour.

Pass 2's scripts (b83da449) and this commit's were timed on the same throwaway repos: medians of 7 runs, mawk, load average 7 to 13. The lists are synthetic, about 200 bytes a line, 60 lines with a brief. "Removed" counts lines taken out whose brief is done.

| Case (ms, b83da449 / 1587a2d6) | 100 items | 300 items | 3000 items |
|---|---|---|---|
| `--check-level`, 1 brief | 37 / 37 | 34 / 61 | 111 / 109 |
| `--check-level`, 5 briefs | 100 / 83 | 87 / 101 | 463 / 429 |
| `--check-level all` | 42 / 44 | 59 / 61 | 185 / 155 |
| `--cycle-diff`, 0 removed | 114 / 76 | 108 / 105 | 158 / 113 |
| `--cycle-diff`, 1 removed | 68 / 98 | 82 / 87 | 151 / 151 |
| `--cycle-diff`, 5 removed | 93 / 121 | 80 / 168 | 144 / 213 |
| `--cycle-diff`, 20 removed | 84 / 212 | 83 / 188 | 92 / 317 |
| `--cycle-diff`, 50 removed | 104 / 482 | 85 / 460 | 149 / 574 |

The machine was busy, so gaps of a few tens of ms are noise. The growth with removed lines is real.

**Earlier findings.** Pass 2's finding (the first message printing the whole list) is fixed: `skills/dev-cycle/SKILL.md:1778` now prints those suggested 1 and up to 20 other new ones. The list being parsed once per brief is declined (rubric C10), and these timings give no reason to reopen it.

### Findings

#### 1. Each line taken out starts its own git reads

**Severity:** Informational
**Location:** `scripts/build-loop.sh:3099-3103`
**Move:** Count the hidden multiplications
**Classification:** Macro (one lookup per item) / Cold path (a few calls an hour). The matrix default is Low; lowered because an iteration normally takes out only a few lines.
**Confidence:** High
**Legibility-target:** for-author
**Baseline:** 460 ms for `--cycle-diff` with 50 lines removed from a 300-item list, against 105 ms with none (this review's timing above)

**Evidence:**

```
  while IFS=$'\t' read -r w c b; do
    [[ "$c" != old ]] || gate_git cat-file -e "$3:docs/working/briefs/$b" 2>/dev/null || continue
    [[ "$c" != open ]] || ! side_blob "$3" "docs/working/briefs/$b" "$t.b" || LC_ALL=C grep -q '^Status: *open' "$t.b" || continue
```

A removed line outside New that names a brief costs an `ls-tree`, a `cat-file` and a `grep`, unless the brief is in the same diff, which saves the `ls-tree`. That is about 7 to 9 ms a line. The cost follows the lines removed, not the length of the list. A landing pays it twice, in `--cycle-diff` and in `--land-cycle`. At one to a few lines an iteration it is tens of ms.

**Recommendation:** None needed. If bulk clean-ups become usual, list `docs/working/briefs/` once and read the briefs through one `git cat-file --batch`.

#### 2. `--check-level all` prints the whole list, and closed ideas stay on it

**Severity:** Informational
**Location:** `skills/dev-cycle/SKILL.md:1365`, `skills/dev-cycle/SKILL.md:1370`, `scripts/lib/dev-cycle-read.sh:1200`
**Move:** Ask "what's the size of N?"
**Classification:** Macro (output grows with the list) / Cold path (about once an iteration, an assumption: the skill does not say how often)
**Confidence:** Medium
**Legibility-target:** for-author
**Baseline:** 59,561 bytes, `--check-level all` on the 300-item synthetic list, measured with `wc -c` (21,165 bytes at 100 items)

**Evidence:**

```
`--check-level all` prints it, and
```

```
  there, add ` Brief: PATH` at a line's end as it writes that brief, and take out a line whose brief is done or dropped. An open
```

```
    if [[ "$a" == all ]]; then [[ "$b" == - ]] || b="docs/working/briefs/$b"; echo "$l ${n[$l]} $b $x"
```

The cycle's agent needs level 1, New and two counts, but `all` also prints levels 2, 3 and Dropped in full. At 300 items that is roughly 15,000 tokens a call, at 4 bytes a token (an estimate). The cycle cannot delete a dropped idea that never had a brief, so that part only shrinks when the owner edits it. The script itself is not the limit: 3000 items take 155 ms.

**Recommendation:** Optional. Have the skill filter the output, for example with `grep -E '^(ok|none|skip|1|new) '`, and count the other levels.

### Endorsements (evidence-gated)

- The brief lookups in `levels_kept` run only for lines the comparison printed, so an unchanged or merely extended list should cost three awk passes and no lookup per item. `[unverified — submitted as claim]` (`scripts/build-loop.sh:3083-3105`)
- The comparison looks titles up in awk arrays, so it does not rescan the base list for each line. `[read: scripts/build-loop.sh:3069-3082]`
- In `dispatch`, the list is read after the cheaper state, cap and branch checks, and an unlisted brief adds one `git cat-file` into one awk pass. `[unverified — submitted as claim]` (`scripts/build-loop.sh:2279-2288`)

### Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | Each line taken out starts its own git reads | Informational | `scripts/build-loop.sh:3099-3103` | High |
| 2 | `--check-level all` prints the whole list, and closed ideas stay on it | Informational | `skills/dev-cycle/SKILL.md:1365` | Medium |

### Overall Assessment

Nothing here needs a change before landing. At 100 to 300 lines each measured call with one to a few briefs, or up to 20 removed lines, took about 0.2 seconds or less, and run time grows in step with the list, not faster. The only cost added since pass 2 that shows in the timings is finding 1, small at the stated scale. The larger running cost is text the agent reads: finding 2, and a skill file 4,766 bytes (3.1%) longer than main's. No further profiling is needed.

## Goal-Alignment Note

- **Success criterion (verbatim):** "a critique saved to /workspace/.worktrees/wt-2026-12-29-priority-levels/docs/reviews/performance-review-2026-12-29-priority-levels.md (overwriting the last pass's), structured per the performance-reviewer skill."
- **Answered:** whether the full branch has a performance problem at the stated scale (none that blocks), whether pass 2's finding is fixed (yes), and what the brief lookups added since cost.
- **Out of scope:** correctness, security and naming. `--start`, `--prompt` and `--land-cycle` were read, not timed in this pass; `--sorted` was not timed again. Token figures are estimates from bytes.
- **Escalate:** nothing.
