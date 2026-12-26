# Performance Review — feat/owner-entry-table-check

Commit: f33239db

**Scope:** `git diff main...HEAD` (whole branch; the only runtime code is `scripts/questions.sh`)
**Date:** 2026-12-25
**Based on:** docs/reviews/code-fact-check-report-2026-12-25-owner-entry-table-check.md

## Data Flow and Hot Paths

`questions.sh` is a short-lived command that agents, `scripts/health-check.sh` and `scripts/lib/board-collect.sh` run. Every path in it is cold: at most a few runs per session or cycle, with no request handler and no per-item caller.

The branch adds three pieces of work:

- `entry_sections` (`scripts/questions.sh:347-371`): one more regex test per unfenced line, and at most one more output line per entry. `check` runs it once per file, so up to three times. `migrate` also runs it once on the live file and skips the new `n` rows by its `kind == h` test.
- `cmd_check`'s loop: one associative-array lookup per open judgment entry. The two warning branches run only for a flagged entry; the "unchecked" branch forks a subshell for `unplaced_why`.
- `GUIDE` (`scripts/questions.sh:100`): two short processes (`dirname`, `realpath`) at the start of every subcommand, including those that never print it.

Sizes today: the archive is 19,636 lines, 2.1 MB and 493 entries, and grows with each answered question. The live file is 62 lines and the watching file 802.

### Measurements

Old is `main`, new is f33239db. Runs were interleaved, on a loaded machine (load average 9 to 21), so differences of a few percent are noise.

| Case | Old | New |
|---|---|---|
| `check`, this repo's files, 11 runs: median / minimum | 755 / 664 ms | 712 / 646 ms |
| `check`, a copy of the archive with every status OPEN as the live file (13 warnings), 11 runs: median / minimum | 4188 / 1976 ms | 4072 / 2044 ms |
| `next-id`, this repo's files, 11 runs: median / minimum | 34 / 28 ms | 33 / 27 ms |
| `entry_sections` alone on the 2.1 MB archive, user CPU for 10 runs, three rounds | 0.169 to 0.185 s | 0.187 to 0.195 s |

The new scan costs about 1 ms per pass over the archive. The `GUIDE` line's two processes cost about 4 to 5 ms per invocation (100 runs: 0.41 to 0.48 s in five of six rounds; 2.3 s in one, under load). Neither shows in the whole-command times.

`check`'s existing cost and its quadratic part are an accepted decision (accepted until `check` passes two seconds on a real repo). This branch does not bring that threshold measurably closer.

## Findings

No findings.

## Endorsements (evidence-gated)

- The table test is added to the existing awk pass, so `entry_sections` still makes one linear pass over the file, with constant extra state (`cur`, `tabled`). **Legibility-target:** for-orchestrator-synthesis `[read: scripts/questions.sh:347-371, scripts/lib/dev-cycle-read.sh:288-324]`
- `check` keeps table-less rows for the live file only, so the added array is sized by the live file and not by the growing archive. **Legibility-target:** for-orchestrator-synthesis `[read: scripts/questions.sh:420-429]`

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| — | none | — | — | — |

## Overall Assessment

The change adds a small constant cost to a cold command, and its added work grows linearly with the files it already reads. No fix or further profiling is needed before merge. The main cost of `check` as the archive grows remains the older code outside this diff.

## Goal-Alignment Note

- Success criterion (restated verbatim): a report saved to /workspace/.worktrees/wt-2026-12-25-owner-entry-table-check/docs/reviews/performance-review-2026-12-25-owner-entry-table-check.md, structured per the performance-reviewer skill.
- Answered: yes, no performance findings
- Out of scope: `check`'s existing quadratic part (accepted earlier); correctness of the warning
- Escalate: nothing
