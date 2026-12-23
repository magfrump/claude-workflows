Commit: ce1b38ca

# Performance Review — fix/health-check-silent-gaps

**Scope:** full branch diff, main...HEAD (`scripts/health-check.sh`, `scripts/run-tests.sh`, their two bats files, one guide, one research doc)
**Date:** 2026-12-23
**Based on:** `fc3.md` (stage 1 fact-check summary, k=3) and my own timings on this machine, which was busy (load average 15 to 37). Read the numbers as "no large change", not as precise deltas.

### Data Flow and Hot Paths

Both scripts are developer and gate tools. A health check runs once per gate, under a lock shared by the repository's sessions, so its wall time also delays any waiting session. No path is hot in the request-handler sense.

Sizes on this checkout:

| Input | Count |
|---|---|
| `.bats` files under `test/` | 143 |
| Entries under `test/` that `find` walks | 900 |
| Tracked shell files (`.sh`, `.bash`, `.bats`) | 419 |
| Skill directories | 37 |
| `test/skills` directories | 24 |
| Docs in check 11 | 7 |

Per-run work the branch adds:
- **Checks 1, 4, 11:** a few `[[ ]]` tests per directory. No process is started unless something is reported.
- **Check 6:** one more subshell per linted file.
- **Check 8:** none. The same `jq` and `sed` run once, in a command substitution instead of a process substitution.
- **`run-tests.sh` listing:** one temp file and one existence test per listed file.
- **On a failed listing only:** up to two 1 s sleeps and two more walks.

Old script (b63f3ec1) against new, each check called alone on this repo, three runs each, in ms:

| Check | Old | New |
|---|---|---|
| 1 | 2100, 2677, 3573 | 2963, 3352, 3014 |
| 3 | 92, 127, 113 | 82, 78, 97 |
| 4 | 2351, 2047, 2165 | 2388, 2374, 2486 |
| 8 (wiring) | 635, 676, 630 | 675, 806, 664 |
| 11 | 587, 525, 542 | 590, 665, 765 |

The old runs always came first and the load was changing, so small differences cannot be attributed to the code. The printed output of each of the five checks was identical between old and new (`cmp`).

### Findings

#### A `sort` failure is retried with the same waits as a deletion race, and three new test cases spend about 6 s in fixed sleeps

**Severity:** Informational
**Location:** `scripts/run-tests.sh:266-270`; cases at `test/scripts/run-tests.bats:226`, `:242`, `:266`
**Move:** Work in the wrong place (waiting where waiting cannot help)
**Classification:** Micro (fixed cost, at most two sleeps) / Cold path (failure path, plus once per slow-suite run)
**Confidence:** High on the mechanism, Medium on it having no effect on gate wall time
**Baseline:** 7.9 s for the three new `run-tests.bats` cases together (2631 + 3105 + 2192 ms), from `bats --timing -f`, 2026-12-23, this machine
**Legibility-target:** the author of `scripts/run-tests.sh`. The loop comment gives the reason for retrying (another session deletes things). It does not say that a persistent error, such as an unreadable directory or a failing `sort`, also waits 2 s before it is reported.

The retry exists for a listing that changed underneath it. An unreadable directory or a full temp filesystem normally fails all three tries the same way, so the error arrives about 2 s later than it could. The cost is fixed and does not grow with the number of files. In the tests, each of the three cases waits through two sleeps, about 6 s of the 7.9 s. The suite runs whole files side by side (`scripts/run-tests.sh:542`), so this should affect the gate only if `run-tests.bats` is its slowest file. I did not measure that.

**Recommendation:** No change needed before merge. Treating an unreadable directory as final on the first try would mean parsing `find`'s messages, which is worse than a 2 s wait on a failing run.

### Endorsements

- The per-file subshell in check 6 adds no large cost: 419 sequential iterations with `/bin/true` in place of `shellcheck` took 2180 to 2453 ms in the old form and 2201 to 2545 ms in the new. `[unverified — submitted as claim]`
- The new listing in `run-tests.sh` stays in the tens of milliseconds for 143 files: 32 to 47 ms, against 22 to 63 ms for the old form, five alternating runs. `[unverified — submitted as claim]`
- `_readable_dir` starts no process when the directory is readable; it is one `[[ ]]` test. `[read: scripts/health-check.sh:257-263]`
- The retry loop is bounded at three tries and two 1 s sleeps, and leaves at the first good listing. `[read: scripts/run-tests.sh:266-278]`
- The twelve new health-check cases (tests 40, 41, 46 and 54 to 62) add about 4.5 s to `test/scripts/health-check.bats` in total. `[unverified — submitted as claim]`

### Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | Persistent listing errors wait 2 s; about 6 s of sleeps in new tests | Informational | `scripts/run-tests.sh:266-270` | High / Medium |

### Overall Assessment

Nothing here should hold the merge on performance grounds. The added work grows linearly with small counts, and the lint and the bats suites still dominate a health run. No new loop is nested over data that grows. The lock's scope is unchanged, apart from up to 2 s more when the listing fails. I did not time a full health run, so its overall change is unmeasured. No further profiling is needed for this change.

## Submitted claims

Timings are mine, from 2026-12-23. None has been checked by the fact-check stage.

1. **`scripts/health-check.sh:602-606`**: the subshell and `cd` per linted file add no large cost over 419 files. *Does not cover:* real `shellcheck` time, eight at a time, or whether following more sourced files from the repo root makes a lint slower.
2. **`scripts/run-tests.sh:265-280`**: a successful listing takes tens of milliseconds for 143 files. *Does not cover:* a cold disk cache, a much larger `test/`, or a slow `TMPDIR`. I timed a copy of the commands, not the script itself.
3. **`scripts/run-tests.sh:266-278`**: a failed listing adds at most two 1 s sleeps and two more walks. *Does not cover:* a `find` or `sort` that hangs. There is no time limit, which the brief puts out of scope.
4. **`scripts/health-check.sh:257-263`**: `_readable_dir` starts no process for a readable directory. *Does not cover:* the unreadable branch, which calls `fail`, or the `basename` in the check 1 and check 4 messages.
5. **`scripts/health-check.sh:726-749`**: check 8 runs its first `jq` and `sed` once, as before. *Does not cover:* the later `jq` per wired command, which is older than the branch and unchanged.
6. **`test/scripts/health-check.bats`**: all 62 cases passed (exit 0), and the twelve new ones took about 4.5 s together. *Does not cover:* the other cases of `run-tests.bats` (I ran only the three new ones, which passed), or time under `--jobs 8`.

## Goal-Alignment Note

- **Answers the stated goal?** Yes for this lens. The branch makes stops and skips visible without a performance cost worth acting on, and the retry for files another session deletes is bounded.
- **Left out:** a full health-run comparison and the whole test suite (shared machine), and correctness points the fact-check summary already lists.
- **State of the worktree:** I changed nothing in it, and HEAD is still ce1b38ca. It holds four untracked files, `docs/reviews/code-fact-check-report*-2026-12-23-health-check-silent-gaps.md`, which I did not create. They appeared after my first `git status`, which was clean. My probe files are only in my scratch directory `perf3`, and none of my processes is still running.
- **Needs a decision:** nothing.
