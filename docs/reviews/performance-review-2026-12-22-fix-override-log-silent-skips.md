Commit: 78a24e95

# Performance Review — branch fix/override-log-silent-skips

**Scope:** `git diff main...HEAD` at 78a24e95
**Date:** 2026-12-22
**Based on:** the merged fact-check summary of this pass (three replicates at 78a24e95)

## Data Flow and Hot Paths

`scripts/override-log-prefilter.py` runs once per code-review pass (Step 3.5 of `skills/code-review/SKILL.md`), as a short-lived process: a cold path. It calls git four or five times, reads the log once, and tests each row against the diff's facts. The diff changes only `read_rows`, plus two regexes; the other changed files are prose and tests. The log today is 493,075 bytes and 1,100 rows, and grows by appended rows.

The script exists to save the reviewing agent's context, so the cost that matters is how often it exits 2 and the agent reads the whole log, not its own run time.

Measured here, `read_rows` from cd7435d0 against 78a24e95 (median of 30 runs):

| Input | Old | New |
|---|---|---|
| Real log, 1,100 rows | 2.7 ms | 2.7 ms |
| Real log with its rows repeated to 11,000 | 51 ms | 47 ms |

The whole script on range `6977b1a4^1...6977b1a4^2`, 15 alternating runs each: median 617 ms old, 623 ms new, inside the run-to-run spread (516 to 998 ms).

## Findings

#### One malformed log line makes every later review pass read the whole log

**Severity:** Informational
**Location:** `scripts/override-log-prefilter.py:150-153` (same effect at `:145-149`)
**Move:** Price the deployment environment; find the work that moved to the wrong place
**Classification:** Micro (fixed cost per pass) / Cold path (once per review pass)
**Confidence:** High on the mechanism, Low on how often it will happen
**Baseline:** 493,075 bytes, the size of `docs/reviews/override-log.md` at 78a24e95, measured in this review
**Legibility-target:** for-orchestrator-synthesis

Evidence:

```
        elif line.strip() and i != rule:
            if not ROW_RE.match(line):  # a row it cannot date, it might drop wrongly
                raise PrefilterError(
                    f"{log_path}:{i + 1} is not a dated table row; read the log in full")
```

A refusal depends on the log, not on the diff under review. Once a bad line is in the log, every later pass exits 2 and reads all of it (roughly 123,000 tokens at an assumed 4 bytes a token) until someone repairs the line, and the log is treated as append-only. The old script already did this for undated lines; the branch adds stray `|---` lines, a header with no clean rule line under it, and any `|` between the heading and the header. This is the direction H2 asks for, and it is not silent: stderr names the line, and Step 3.5 makes the rubric open its overrides section with `Scan: full read (<the stderr line>)`. Today's log triggers none of the refusals.

**Recommendation:** No change needed on this branch. If a `Scan: full read` line naming a log line ever appears in a rubric, repair that line then rather than letting later passes pay for it.

## Endorsements

- `read_rows` stays one pass over the lines, with constant work per line apart from the regex and substring scans of that line. `[read: scripts/override-log-prefilter.py:129-157]`
- The printed rows are unchanged on the five merged ranges, so the output the reviewing agent reads costs the same there. `[fact-check: old and new output byte-identical on five merged ranges — Verified, executed]`
- `HEADER_RE` and `RULE_RE` each have one unnested repeat, so a near-miss line should cost linear time; in a probe here a failing match took about 0.8 ms on roughly 100,000 characters and 9 ms on roughly 1,000,000. `[unverified — submitted as claim]`

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | One malformed log line makes every later review pass read the whole log | Informational | `scripts/override-log-prefilter.py:150-153` | High (mechanism), Low (frequency) |

## Overall Assessment

The change is neutral on run time: no measurable difference in the parser or the whole script, and the parser scales linearly to ten times today's rows. The one cost it can add is more full reads when the log is malformed, which is the intended trade under H2 and is reported each time. Nothing needs fixing before merge, and no further profiling is needed.

## Goal-Alignment Note

- Success criterion: a report saved to docs/reviews/performance-review-2026-12-22-fix-override-log-silent-skips.md in the worktree, structured per the skill.
- Answered: yes
- Out of scope: which rows match a diff or how much is printed (by the brief); the fact-check's correctness items (two entries joined on one line, text above the heading), which have no performance side
- Escalate: nothing
