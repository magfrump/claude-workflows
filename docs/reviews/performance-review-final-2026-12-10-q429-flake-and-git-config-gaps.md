Commit: 38555170

# Performance Review — test/q429-flake-git-config-gaps (final pass)

**Scope:** `git diff f54fe7db..38555170 -- test/ docs/working/` (test/scripts/board.bats, test/hooks/hermetic-git.bats, test/cc-isolated-functions.bats, docs/working/research-2026-12-10-q429-flake-and-git-config-gaps.md)
**Date:** 2026-12-10
**Based on:** docs/reviews/code-fact-check-report-final-2026-12-10-q429-flake-and-git-config-gaps.md (k=3 merged; no performance claims, 0 Stale, 1 Incorrect doc-only and fixed)

## Data Flow and Hot Paths

Test-only change; no production code path changes. All changed code is **cold path** (a test suite run by `scripts/run-tests.sh` and the health check, not a request path).

- `test/scripts/board.bats`: three `ls -lR` listing pairs gain `--time-style=+%s.%N`. Each listing walks `$BATS_TEST_TMPDIR/out`, a handful of entries (one moved ref dir, `docs/`, or a few git files), inside per-case loops of 2–5 iterations. The flag changes only the time formatting of the same stat data; no extra syscalls per entry are added beyond the `stat` ls already does for `-l`.
- `test/hooks/hermetic-git.bats`: one new case — writes four network shims and one hook, runs two `git init` + one empty commit each, and one `rev-list --count`. Constant work, no loop over data.
- `test/cc-isolated-functions.bats`: a `net_shims` helper (4 small files, called once per case) and two new cases. Together they add 3 `git_exec_snapshot` and 3 `git_exit_scan` calls on a one-commit fixture repo made by `scan_repo`; the suite already holds 94 `git_exec_snapshot` references across 210 cases, so this is the same per-call cost the suite already pays, about 3% more of it.
- Data sizes: all fixtures are fixed-size throwaway repos under the per-test temp dir; no N grows with input.

Measured on this machine (2026-12-10, `bats -f` under `timeout 300`, load average 14–20 on a shared host; wall time from `date +%s.%N` around the run):
- the two new `exit scan C4` cases: 5.08 s together
- the new hermetic-git.bats C4 case: 0.85 s
- the changed board.bats symlink case (all its k-iterations): 7.53 s

## Findings

No findings.

## Endorsements

- The board.bats listing change keeps the same per-entry work: `--time-style=+%s.%N` alters only how ls formats the mtime it already stats for `-l`, and adds no process or pass over the tree. [read: test/scripts/board.bats:447-454,596-599,621-623]
- The new cc-isolated-functions C4 cases reuse the existing fixed-size `scan_repo` fixture (one `make_repo`, one commit) and the existing snapshot/scan pair, so their cost is bounded by the same per-call cost as the suite's other exit-scan cases rather than introducing a new scan shape. [read: test/cc-isolated-functions.bats:1632-1643,2163-2220]
- `net_shims` writes four files once per case that calls it (two cases), with no growth across the suite; it is not wired into `setup()`, so the suite's other 208 cases pay nothing for it. [read: test/cc-isolated-functions.bats:2167-2176]
- The added suite wall time is small relative to the full run: the three new cases measured about 5.9 s combined on a loaded shared host. [unverified — submitted as claim: "the three new C4 cases add under 10 s of wall time to a serial run of their suites", measured once at load average ~15; no prior baseline for the full-suite run was consulted]

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| — | No findings | — | — | — |

## Overall Assessment

The branch is test-only and every changed path is cold: fixed-size fixtures, constant per-case work, no loops over growing data, no caches, no shared contention beyond what the suites already create in their own temp dirs. The `ls` time-style change is a formatting change at equal cost, and the two new exit-scan cases add three snapshot/scan pairs to a suite that already runs dozens. Nothing needs profiling. This matches pass 1's result; the one `git config --show-scope` assertion added in 1375ffa9 is a single git invocation per case and does not change the posture.

Legibility-target: not applicable (no findings to target).

## Goal-Alignment Note

The PR's goal (fix the board.bats clock-step flake by comparing epoch-time listings, and pin git-config isolation and the exit scan's reading of global and system config with three new cases) is served without performance cost: the changes add about 6 s of measured test wall time across three new cases and none to the changed listings' complexity. No performance concern blocks self-merge.
