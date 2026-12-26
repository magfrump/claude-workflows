# Performance Review — feat/owner-entry-table-check

Commit: a9a4feaf

**Scope:** `git diff main...HEAD` (whole branch; the only runtime code is `scripts/questions.sh`)
**Date:** 2026-12-25
**Based on:** docs/reviews/code-fact-check-report-r{1,2,3}-2026-12-25-owner-entry-table-check.md, as summarized in the shared review material

## Data Flow and Hot Paths

`questions.sh` is a short-lived command run by agents, the health check and the board. Its paths are cold: there is no request handler and no high-frequency caller.

The branch adds this work:

- `entry_sections` (`scripts/questions.sh:347-371`): one regex test per unfenced line, and at most one extra output line per entry. `check` calls it once per file, so up to three times. `migrate` calls it once on the live file (`:811`) and skips the new `n` rows with its `kind == h` test (`:809`).
- `cmd_check`: one read-loop iteration per extra row (97 for today's archive, all discarded), and one associative-array lookup per open judgment entry. A flagged entry also starts a subshell, which runs `guide` or `unplaced_why`.
- `guide` (`:100`): `dirname` and `realpath`, run once per table-less warning and once per `next-id`. Other subcommands do not run it.

Sizes at this commit: the archive is 19,636 lines, 2.1 MB and 493 entries, and grows with each answered question. The live file is 62 lines and the watching file 802.

### Measurements

Old is `main`'s script, new is a9a4feaf's, both beside this branch's `scripts/lib`. Runs were interleaved on copies of the files. The machine was loaded (load average 17 to 24), so small differences in the `check` rows are noise.

| Case | Old | New |
|---|---|---|
| `check`, this repo's files, 9 runs: median / minimum | 1060 / 878 ms | 1090 / 897 ms |
| `check`, a copy of the archive with every status set to OPEN as the live file (13 warnings), 9 runs: median / minimum | 3067 / 1859 ms | 3048 / 1729 ms |
| `next-id`, this repo's files, 9 runs: median / minimum | 16 / 15 ms | 18 / 17 ms |
| `entry_sections` alone on the archive, 10 passes, user CPU, three rounds | 0.095, 0.122, 0.107 s | 0.110, 0.211, 0.105 s |

In two of the three rounds the new scan was within about 2 ms per pass of the old one; the third was about 9 ms slower per pass and was not repeated. `next-id` gains about 2 ms. The 13-warning case shows no measurable slowdown.

`check`'s existing cost and its older quadratic part are an accepted decision, until it passes two seconds on a real repo. The branch's effect on that figure is within the noise here.

## Findings

No findings.

## Endorsements (evidence-gated)

- The table test sits inside the existing awk pass and adds only two scalars of state (`cur`, `tabled`), so the added scan work is linear in the file's lines. **Legibility-target:** for-orchestrator-synthesis `[read: scripts/questions.sh:347-371, scripts/lib/dev-cycle-read.sh:288-324]`
- `check` stores table-less rows for the live file only, so the new array is sized by the live file and not by the growing archive. **Legibility-target:** for-orchestrator-synthesis `[read: scripts/questions.sh:420-429]`

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| — | none | — | — | — |

## Overall Assessment

The change adds a small cost to a cold command. The scan grows linearly with files the command already reads, and the processes started grow only with the number of flagged live entries. Nothing needs fixing or further profiling before merge. As the archive grows, `check`'s main cost remains older code outside this diff.

## Goal-Alignment Note

- Success criterion (restated verbatim): a report saved to /workspace/.worktrees/wt-2026-12-25-owner-entry-table-check/docs/reviews/performance-review-2026-12-25-owner-entry-table-check.md, structured per the performance-reviewer skill.
- Answered: yes, no performance findings
- Out of scope: `check`'s existing quadratic part (accepted earlier); correctness of the warning
- Escalate: nothing
