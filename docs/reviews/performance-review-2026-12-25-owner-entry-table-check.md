# Performance Review — feat/owner-entry-table-check

Commit: 2f6eb18c

**Scope:** `git diff main...HEAD` (whole branch; the only runtime code is `scripts/questions.sh`)
**Date:** 2026-12-25
**Based on:** docs/reviews/code-fact-check-report-r{1,2,3}-2026-12-25-owner-entry-table-check.md, as summarized in the shared review material

## Data Flow and Hot Paths

`questions.sh` is a short-lived command run by agents, the health check and the board. All its paths are cold: nothing here serves requests or fires at high frequency.

The branch adds this work:

- **`entry_sections`** (`scripts/questions.sh:347-371`): one regex test per unfenced line that is not a `## ` heading, and at most one extra output line per entry. `check` calls it once per file, so up to three times. `migrate` calls it once, on the live file, and skips the new `n` rows with its `kind == h` test.
- **`cmd_check`**: one read-loop iteration per extra row (97 for today's archive, all discarded), and one associative-array lookup per open judgment entry.
- **`guide`** (`scripts/questions.sh:100`): starts `dirname` and `realpath`, once per table warning and once per `next-id`. It is recomputed for each warning, at about 2.6 ms a call.

Sizes at this commit: the archive has 19,636 lines, 2.1 MB and 493 placed entries, and grows with each answered question. The watching file has 802 lines. The live file has 62 lines and one entry, which is not a judgment entry, so `check` prints no table warning here today.

### Measurements

Old is `main`'s script and new is 2f6eb18c's, each beside this branch's `scripts/lib`. Runs were interleaved, on copies of the files. The machine was heavily loaded (load average 28 to 52), so wall times are inflated and small differences are noise. Each cell is median / minimum.

| Case | Runs each | Old wall | New wall | Old CPU | New CPU |
|---|---|---|---|---|---|
| `check`, this repo's files, load falling to 32 | 7 | 909 / 786 ms | 896 / 872 ms | 848 / 726 ms | 840 / 810 ms |
| `check`, this repo's files, load rising to 52 | 11 | 2635 / 2012 ms | 2813 / 2201 ms | 1574 / 1469 ms | 1699 / 1523 ms |
| `check`, stress case (below), 13 warnings | 5 | 6219 / 4885 ms | 6803 / 6264 ms | 4339 / 3940 ms | 4499 / 4242 ms |
| `next-id`, this repo's files | 11 | 54 / 38 ms | 54 / 43 ms | 42 / 36 ms | 47 / 36 ms |

The stress case is a copy of the archive with statuses set to OPEN, used as the live file. Both versions exit 1 on it, so the exit status does not come from the new warning.

Two parts were also timed alone:

- **`entry_sections` on the archive**, user CPU for 10 passes, five rounds: old 0.273, 0.196, 0.195, 0.184, 0.226 s; new 0.284, 0.215, 0.232, 0.205, 0.209 s. The new scan was 1 to 4 ms slower per pass in four rounds and about 2 ms faster in one.
- **`guide`**, 100 calls, three rounds: 0.236, 0.263, 0.266 s.

The stress case was slower with the new script by 160 ms of median CPU and 584 ms of median wall time. `guide` accounts for about 34 ms of that (13 calls). The rest was not attributed: it may be load, the other added work, or both. That input is about 490 times the size of the real live file by entry count.

`check` passed two seconds of wall time in the round where load rose to 52, with the old script as well as the new. The accepted decision on its older quadratic part holds until it passes two seconds on a real repo. The same files took about 0.9 s once load fell, so this reading reflects the machine and is not new evidence against that decision.

## Findings

No findings.

## Endorsements (evidence-gated)

- The table test sits inside the existing awk pass and adds two scalars of state (`cur`, `tabled`), so the added scan work is linear in the file's lines. **Legibility-target:** for-orchestrator-synthesis `[read: scripts/questions.sh:347-371, scripts/lib/dev-cycle-read.sh:288-324]`
- `check` stores table-less rows for the live file only, so the new array is sized by the live file, not by the growing archive. **Legibility-target:** for-orchestrator-synthesis `[read: scripts/questions.sh:420-429]`

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| — | none | — | — | — |

## Overall Assessment

The change adds a small cost to a cold command. The added scan is linear in files the command already reads, and the extra processes grow only with the number of flagged live entries, which is zero in this repo today. On the real files the difference between old and new was within the noise. Nothing needs fixing or more profiling before merge. `check`'s main cost is older code outside this diff.

## Goal-Alignment Note

- Success criterion (restated verbatim): a report saved to /workspace/.worktrees/wt-2026-12-25-owner-entry-table-check/docs/reviews/performance-review-2026-12-25-owner-entry-table-check.md, structured per the performance-reviewer skill.
- Answered: yes, no performance findings
- Out of scope: `check`'s existing quadratic part (accepted earlier); correctness of the warning
- Escalate: nothing
