Commit: d4e152b5

# Performance Review — fix/health-check-load-and-skips

**Scope:** `git diff main...HEAD` (base 525aa083), chiefly `scripts/health-check.sh` checks 5 and 11, `scripts/run-tests.sh`, and the new test cases
**Date:** 2026-12-23
**Based on:** `docs/reviews/code-fact-check-report-2026-12-23-health-check-load-and-skips.md`

## Data Flow and Hot Paths

All of this is a developer-run gate, so every path is cold: nothing serves requests. Two parts repeat work.

- **Check 5** starts a background loop for each of the two test sets. Every 2 s it lists the run-log directory, counts `failed ` lines in the newest log, and rewrites a small state file. A load reading is taken only when the count rises, three times at most per set.
- **Check 11** reads 7 docs here. It ran one `git log` per doc; it now adds two git calls per listed path (25 paths outside parentheses, 6,767 commits in history).

All timings below were taken in this pass on a 16-core machine that other work kept busy (1-minute load average 44 to 50). Treat wall times as upper estimates. No full suite or whole health check was run, as instructed.

## Findings

#### 1. Check 11 walks history for every listed path, although `ls-files` has already answered

**Severity:** Low
**Location:** `scripts/health-check.sh:1009-1010`
**Move:** Count the hidden multiplications
**Classification:** Macro (subprocesses per listed path, each walking history) / Cold path (once per health check)
**Confidence:** High
**Legibility-target:** for-author
**Baseline:** 1.74 s wall for check 11 on the new code (first of two runs, this pass; `time check_doc_freshness` on this worktree)

**Evidence:**

```bash
            if ! found="$(git -C "$REPO_ROOT" ls-files -- "$path" 2>/dev/null \
                    && git -C "$REPO_ROOT" log -1 --full-history --format=%h -- "$path" 2>/dev/null)"; then
```

(excerpt; the enclosing loop is `:1007-1017`)

`ls-files` exits 0 whether or not it finds anything, so `&&` runs the `git log` for every path. For a tracked path its result cannot matter: `found` is already non-empty. All 25 paths here are tracked, so all 25 history walks were unneeded.

| | Old code | New code |
|---|---|---|
| git calls in check 11 | 7 | 57 (7 + 25 `ls-files` + 25 `git log`) |
| Wall time, two runs | 0.48 s, 0.47 s | 1.74 s, 1.97 s |

Timed one by one, the 25 `git log` calls took about 1.3 s and the 25 `ls-files` calls about 0.25 s, so the walks are most of the increase. The cost grows with listed paths times history length. It is small beside a 140 s test run (the figure recorded at `scripts/health-check.sh:439`), hence Low.

**Recommendation:** Run the `git log` only when `ls-files` succeeded and printed nothing, and keep the existing warning when either command fails. The result is the same for every path. Not needed before merging.

#### 2. The watcher repeats its full look after the third reading, when it can record nothing more

**Severity:** Informational
**Location:** `scripts/health-check.sh:486-493` and `:505`
**Move:** Find the work that moved to the wrong place
**Classification:** Micro (fixed cost per look) / Cold path (every 2 s during a test run)
**Confidence:** High
**Legibility-target:** for-author
**Baseline:** 17 ms CPU per look, with the main checkout's 48 logs (mean of three batches of 50 calls, this pass)

**Evidence:**

```bash
    log="$(run_log_newest "$logs")"
    n="$(grep -c '^failed ' "$logs/$log" 2>/dev/null)" || n="${n:-0}"
```

```bash
    while sleep "$LOAD_POLL" && kill -0 "$$"; do _note_load "$dir"; done >/dev/null 2>&1 3>&- &
```

The three-reading limit is tested at `:490`, after the directory listing and the count, so it stops the reading but not the look. The cost is about 0.85% of one core while tests run: about 1.2 CPU-seconds over a 140 s run. That does not matter on its own, and it only continues past the limit in a red set.

**The unpruned log directory is not a practical problem.** Measured per look, with a 460 KB newest log:

| Logs in the directory | Wall per look | CPU per look |
|---|---|---|
| 48 (main checkout, 5.6 MB) | 14 to 18 ms | 15 to 18 ms |
| 1,000 | 18 ms | 20 ms |
| 10,000 | 48 ms | 47 ms |

The main checkout gained 48 logs from 2026-09-28 to 2026-12-10, so 10,000 is decades away at that rate. Only the newest log is read, so its size matters and the total does not.

**Recommendation:** None required. If this function is edited again, the loop could end once three readings exist.

## Requested checks with no finding

- **End of a green run:** 20 calls of `_run_suites` with a runner that ends at once took 0.68 s, against 0.09 s for the bare runner. That is about 30 ms per set, or 60 ms per health check, and includes the look before the start. A 3 s runner took 3.03 s in all, so the end does not wait for the 2 s sleep. The fact-check's limit applies (Claim 23b): a caller's pipe on a descriptor above 3 does wait for that sleep, up to 2 s.
- **One load reading:** about 33 ms wall with 55 threads in the container. It reads one file per thread, at most three times per set, plus once after a red set whose log shows no failed test.
- **New test cases:** all four are in slow suites and passed twice.

| Case | Run 1 | Run 2 |
|---|---|---|
| gate 5: red set prints the load at the failure | 333 ms | 342 ms |
| gate 5: no failed test in the log; unreadable files; green set | 390 ms | 416 ms |
| gate 11: `dir/`, globs, unknown path, unreal date | 706 ms | 529 ms |
| run-tests: category neither fast nor slow | 399 ms | 379 ms |
| **Total** | **1.83 s** | **1.67 s** |

The first case has a wait of up to 20 s (`for i in {1..200}` with `sleep 0.1`), which is used up only when the reading never appears, that is, when the case is about to fail.

## Endorsements

- A green set takes no load reading; its added cost is the look before the start and the 2 s looks. [unverified — submitted as claim]
- The watcher starts before the runner takes its lock, so it does not hold `.bats/lock` open after the run. [unverified — submitted as claim]
- The category check in `collect_tests` compares a tag that was already read, so it starts no extra process per file. [unverified — submitted as claim]

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | Check 11 walks history for every listed path, although `ls-files` has already answered | Low | `scripts/health-check.sh:1009-1010` | High |
| 2 | The watcher repeats its full look after the third reading | Informational | `scripts/health-check.sh:486-493`, `:505` | High |

## Overall Assessment

Nothing here should hold the merge. The branch adds about 1.3 to 1.5 s to check 11, about 60 ms around the two test sets, under 1% of one core while they run, and under 2 s of slow test cases. Finding 1 is the one worth fixing, in place, and would remove most of the check 11 increase. No further profiling is needed.

## Goal-Alignment Note

- **Success criterion restated:** a performance review of the branch diff, structured per the performance-reviewer skill and saved at the given path, so the branch can be reviewed before it merges.
- **Answered:** the watcher's cost, including a large log directory; what a green run's end gains; git calls per listed path in check 11; the time of the new cases. Each was measured.
- **Out of scope:** correctness, security and interface questions; a full-suite timing, which the instructions rule out. The cost over a full run is therefore derived from the cost per look and the recorded 140 s.
- **Escalate:** nothing.
