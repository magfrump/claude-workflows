Commit: 69b09af0

# Performance Review: feat/priority-levels

**Scope:** `git diff main...HEAD` at 69b09af0
**Date:** 2026-12-29
**Based on:** `docs/reviews/code-fact-check-report-2026-12-29-priority-levels.md` (no performance claim in it needs attention)

### Data Flow and Hot Paths

`check_level` reads `docs/working/priorities.md` from the default branch's commit and parses it with one awk pass. It runs once per brief for `--check-level` and once per `--start` or `--prompt`. `levels_kept` parses two copies and compares them, once per `--cycle-diff` or `--land-cycle`, and only when the file changed. All of this is cold: a few calls an hour, on about 100 to 300 lines. The skill also has the model print part of the list in each iteration's final message, which costs tokens, not CPU.

Measured in a throwaway repo (medians of 5 runs, mawk 1.3.4, 16 cores, load average about 18, so differences under some 20 ms are noise). "First list" is the 109-item text in the research doc; the other sizes are synthetic lines of about 220 bytes, the first 20 with a brief.

| Case | First list (109) | 100 items | 300 items | 3000 items |
|---|---|---|---|---|
| `--check-level`, 1 brief | 79 ms | 101 ms | 89 ms | 220 ms |
| `--check-level`, 5 briefs | not run | 201 ms | 195 ms | 906 ms |
| `--check-level`, 20 briefs | not run | 656 ms | 708 ms | 2973 ms |
| `--check-level all` | 93 ms | 86 ms | 94 ms | 293 ms |
| `--cycle-diff`, list changed | not run | 182 ms | 180 ms | 300 ms |
| `--cycle-diff`, another doc changed | not run | 168 ms | 140 ms | 169 ms |

With no list, one brief takes 72 ms; `--check-write`, which reads no list, takes 77 ms. `--start` and `--prompt` were not timed; each makes one `check_level` call.

### Findings

#### 1. The final message reprints every unsorted item in full, every iteration

**Severity:** Medium
**Location:** `skills/dev-cycle/SKILL.md:1773`
**Move:** Count the hidden multiplications; what is the size of N
**Classification:** Macro (output grows with the unsorted list, times iterations) / Hot path for this workflow (each iteration, light passes included)
**Confidence:** High on the size; Medium on the impact, which ends when the owner sorts the list
**Legibility-target:** for-orchestrator-synthesis
**Baseline:** 22,950 bytes, the `## New, not sorted` section of the first list, measured with `wc -c` on the text in `docs/working/research-2026-12-29-priority-levels.md`

**Evidence:**

```
then the lines under New, not sorted, in full, and only a count of the rest
```

The first list starts with all 109 items under New. Until the owner sorts them, each iteration writes about 23 KB, roughly 5,700 output tokens at 4 bytes a token (an estimate), a few times an hour. The same unchanged text also buries the parts of the message that need the owner. New has no size limit, and new roadmap items keep arriving there. The brief's criterion 7 asks for "only the items the owner has not sorted"; "in full" is the skill's wording.

**Recommendation:** Print in full only the lines added or sent back to New since the last final message, and give a count and the file's path for the rest. If criterion 7 is read as every unsorted item, print titles only for the older ones. The text pin in `test/scripts/priority-levels.bats` ("then the lines under New, not sorted, in full, ...") changes with it.

#### 2. `--check-level` reads and parses the whole list again for each brief

**Severity:** Informational
**Location:** `scripts/lib/dev-cycle-read.sh:1185`, called from the loop at `scripts/dev-cycle.sh:266`
**Move:** Count the hidden multiplications
**Classification:** Macro (briefs times list lines) / Cold path; lowered from Low because both numbers are small
**Confidence:** High
**Legibility-target:** for-author
**Baseline:** 656 ms for 20 briefs against 101 ms for 1, on 100 items (median of 5, this review's probe)

**Evidence:**

```
  if ! main_file "$LEVELS" "$LEVELS_AWK"; then
```

```
      --check-level) check_level "$a" ;;
```

Each extra brief costs about 29 ms: a tree lookup, a blob read, an awk run and a bash loop over the rows. At one to a few briefs per call that is about 0.1 s or less. It would be noticeable only with dozens of briefs in one call. `--check-level all` gives every place in one pass, in about 90 ms.

**Recommendation:** No change needed. If callers ever pass long lists of briefs, have them use `all`, or read the file once before the loop.

### Endorsements (evidence-gated)

- The comparison looks titles up in awk arrays and makes one pass over each side, so it has no nested scan of the list. `[read: scripts/build-loop.sh:3057-3069]`
- `levels_kept` is called from the case arm for the list's own path, so a cycle that leaves the list alone does not parse it. `[read: scripts/build-loop.sh:2988-2993]`

### Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | Final message reprints every unsorted item in full, every iteration | Medium | `skills/dev-cycle/SKILL.md:1773` | High (size), Medium (impact) |
| 2 | `--check-level` parses the list again for each brief | Informational | `scripts/lib/dev-cycle-read.sh:1185` | High |

### Overall Assessment

The scripts are cheap at the stated scale: reading a list of 100 to 300 lines adds little that can be told from noise, and a list ten times longer still answers for one brief in about 0.2 s. The cost worth fixing is in the skill's text: an unsorted list of 109 items repeated in every final message. That is a wording change, not a structural problem. The skill file itself grows by 3,431 bytes (2.2%), which each load pays; that is proportionate to the feature. No further profiling is needed.

## Goal-Alignment Note

- **Success criterion (verbatim):** "a critique saved to /workspace/.worktrees/wt-2026-12-29-priority-levels/docs/reviews/performance-review-2026-12-29-priority-levels.md, structured per the performance-reviewer skill."
- **Answered:** run time of `--check-level` and `--cycle-diff` at 100, 300 and 3000 items, the cost per extra brief, and the size of what the skill has the model print.
- **Out of scope:** correctness, security and naming; `--start`, `--prompt` and `--land-cycle` were read, not timed; the token figure is an estimate from bytes.
- **Escalate:** finding 1 turns on how the brief's criterion 7 is read, so the orchestrator should settle whether older unsorted items may be shortened to titles or a count.
