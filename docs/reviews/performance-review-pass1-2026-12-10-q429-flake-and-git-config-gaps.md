Commit: d60148b1

# Performance Review — test/q429-flake-git-config-gaps (pass 1)

**Scope:** `git diff f54fe7db..d60148b1 -- test/` (test/cc-isolated-functions.bats, test/hooks/hermetic-git.bats, test/scripts/board.bats)
**Date:** 2026-12-10
**Based on:** docs/reviews/code-fact-check-report-pass1-2026-12-10-q429-flake-and-git-config-gaps.md (21 claims, none about performance)

## Data Flow and Hot Paths

The diff is test-only, so every path is cold: it runs once per suite run, never in production.

- **board.bats (3 hunks).** Six `ls -lR` calls, in three pairs, gain `--time-style=+%s.%N`. Each pair lists `$BATS_TEST_TMPDIR/out` once before and once after an `ans` call, inside loops of 4, 2 and 6 iterations. `out` holds one moved-out file or small directory: a reflog, `refs/heads`, an `objects/ab` fan-out directory, `packed-refs`, `docs/` or a single git file. So N is a handful of entries. The style changes only how each mtime is formatted. It adds no stat calls and no extra listings.
- **cc-isolated-functions.bats (2 new cases plus helpers `net_shims` and `no_net`).** `net_shims` writes 4 shim files per case. Case 1 runs one snapshot and one `git_exit_scan`. Case 2 runs two of each (pinned, then unpinned), plus two `git config` reads.
- **hermetic-git.bats (1 new case).** It writes 4 shims, runs two `git init` plus an empty commit (control, then pinned), and makes one `rev-list --count` call.

Measured on this shared, loaded host (2026-12-10, `timeout 300 bats -f`, wall clock including bats startup):
- the two new cc-isolated C4 cases took 3.87 s together;
- the new hermetic-git C4 case took 0.37 s;
- the six board.bats cases matching "symlink", including the three changed ones, took 26.61 s.

All passed.

## Findings

No findings.

None of the moves surfaced a traceable cost. There is no loop over growing data, no unbounded collection and no new resource held across I/O. The one repeated cost is case 2's second snapshot and scan pass, and the case needs it: it compares the pinned run against the unpinned one. The shim setup in `net_shims` and the inline copy in hermetic-git.bats costs 4 small file writes per case. Shared code there would be a structural question, not a performance one.

## Endorsements

- The `--time-style=+%s.%N` change keeps each listing's cost the same: `ls -l` already stats every entry, and the option changes only how mtime is printed. It also makes the cmp gate sharper, because a write within the same minute now changes the listing. `[read: test/scripts/board.bats:447-451,595-598,620-622]`
- The added test time is small next to the suite: 3.87 s and 0.37 s measured for the new cases on a loaded host. `[unverified — submitted as claim]` (a single run on a shared machine, no repeated runs)

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| — | No findings | — | — | — |

## Overall Assessment

From a performance view this change is neutral. It touches only cold test paths, over fixtures of a few entries, and adds about 4 s of wall clock in total for three new cases, measured once on a loaded host. The board.bats fix changes how timestamps are formatted, not how much work runs. Nothing needs profiling. Legibility-target: none (no findings to make legible).

**Goal-Alignment Note:** The diff serves its stated goal: it fixes the board.bats listing flake and pins C4 git-config isolation. Its performance cost is limited to the new cases' small, measured run time. No performance work is needed before self-merge.
