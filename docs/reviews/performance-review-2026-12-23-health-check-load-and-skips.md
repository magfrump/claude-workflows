Commit: 63555aa3

# Performance Review — fix/health-check-load-and-skips (final confirming pass)

**Scope:** `git diff main...HEAD` (base 525aa083), chiefly checks 5 and 11 of `scripts/health-check.sh`, `scripts/run-tests.sh`, and the new test cases
**Date:** 2026-12-23
**Based on:** the Stage 1 fact-check summary at 63555aa3 (three replicates, nothing Incorrect or Stale, nothing escalated)

## Data Flow and Hot Paths

Every path is cold: a developer or build loop runs this gate, and nothing serves requests. Two parts repeat work.

- **Check 5** runs a background loop during each of the two test sets. Every 2 s it lists the run-log directory, counts `failed ` lines in the newest log and replaces a small state file. It takes at most three load readings per set.
- **Check 11** reads 7 docs here. Per doc it runs one `git log --since`, then one `git ls-files` per listed path outside parentheses (25 in all). It walks the full history only for a path `ls-files` does not find.

Since the earlier pass at fd37b562, a look finds the newest log with `ls -1r | sed` in place of `run_log_newest`, and names its temporary file by process id. Check 11 changed only its wording.

## Findings

No findings.

## Measurements

Taken on this worktree at a 1-minute load average of about 46, so CPU time (user + sys) is the figure to use.

| | main | 63555aa3 |
|---|---|---|
| Check 11, CPU, two runs | 0.58 s, 0.55 s | 0.77 s, 0.84 s |
| Check 11, wall, two runs | 0.90 s, 0.92 s | 1.32 s, 1.49 s |
| Check 11, git calls | not counted | 32: 7 `log --since`, 25 `ls-files`, 0 `--full-history` |
| One look at the run log (40 calls, main checkout's 48 log entries) | none | 17 ms CPU |
| One load reading (5 calls) | none | 29 ms CPU |

Check 11 printed the same output from both scripts. The one-look figure is in line with the 18 ms already known and declined.

## Endorsements

- For a listed path that `git ls-files` finds, check 11 starts no `git log --full-history`. [unverified — submitted as claim]
- When both test sets are green and no failed test appears in the run log, check 5 takes no load reading. [unverified — submitted as claim]

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| — | No findings | — | — | — |

## Overall Assessment

I found no performance reason to hold the merge. The branch adds about 0.24 s of CPU to check 11 and just under 1% of one core while tests run. The changes since fd37b562 did not measurably change either cost. No further profiling is needed.

## Goal-Alignment Note

- **Success criterion restated:** a performance review of the full branch diff, structured per the performance-reviewer skill and saved at this path, so the branch can be reviewed before it merges.
- **Answered:** what check 11, one look and one load reading cost at 63555aa3, and whether the latest changes made them dearer.
- **Out of scope:** correctness, security and interface questions; the declined watcher point. The new test cases were not timed, and no full suite was run, as instructed.
- **Escalate:** nothing.
