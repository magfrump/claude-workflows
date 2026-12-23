Commit: d1551d1f

# Performance Review — fix/override-log-silent-skips (pass 3)

**Scope:** `git diff main...HEAD` at d1551d1f; the only runtime code changed is `read_rows` and three regexes in `scripts/override-log-prefilter.py`
**Date:** 2026-12-22
**Based on:** the merged fact-check summary in this pass's shared review block (three replicates at d1551d1f)

### Data Flow and Hot Paths

The script runs once per code-review pass (Step 3.5 of `skills/code-review/SKILL.md`), as a CLI: a cold path. It reads the
whole override log, 494,880 bytes and 1,104 rows in this worktree (longest row 1,383 characters), and the log grows by
appended rows. The diff adds one `replace`, one `split("\n")` in place of `splitlines()`, and one `DATED_RE.findall` per row.

Measured here, main's script against the branch's, on this worktree's log:

| Measurement | main | branch |
|---|---|---|
| `read_rows`, minimum of 20 runs | 2.94 ms | 4.91 ms |
| `read_rows` on the rows repeated ten times, minimum of 5 runs | 37.85 ms | 60.29 ms |
| Whole script on `6977b1a4^1...6977b1a4^2`, median of 7 runs | 788.9 ms | 757.0 ms |

The parse costs about 2 ms more, below the run-to-run noise of the whole script. The end-to-end figures do not show the
branch to be faster. Both versions returned the same rows and printed 273,511 bytes at exit 0 on that range.

`DATED_RE` starts with `\|\s*`, so it was timed on single lines of 10,000, 20,000 and 40,000 repeats: a pipe then
spaces took 0.21, 0.42 and 0.80 ms; all pipes 0.35, 0.78 and 1.44 ms; alternating pipe and space 0.55, 1.14 and 2.46 ms.
Time grew roughly in proportion to length, with no backtracking blow-up on these shapes.

The other cost to price is a refusal, which sends the reviewer to the full log. The new refusals make that possible for
more malformed logs, by design (H2). The fact-check summary records the five merged ranges as byte-identical, and the
range run here exited 0, so today's log does not trigger one.

### Findings

No findings.

### Endorsements (evidence-gated)

- `read_rows` makes one pass over the lines, with a fixed number of regex checks per line. `[read: scripts/override-log-prefilter.py:130-160]`

### Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| - | none | - | - | - |

### Overall Assessment

The change adds about 2 ms to a script that takes about 0.8 s and runs once per review pass, and the parse stays
near-linear at ten times today's rows. Nothing needs fixing for performance, and no further profiling is needed.

## Goal-Alignment Note

- Success criterion: a report saved to docs/reviews/performance-review-2026-12-22-fix-override-log-silent-skips.md in the worktree, structured per the skill.
- Answered: yes
- Out of scope: which rows match a diff and how much is printed (excluded by the brief)
- Escalate: nothing
