Commit: f9051aae

# Performance Review — fix/health-check-missing-tools

**Scope:** main...HEAD (f9051aae): listing and retry, temp-directory lifecycle, time and flakiness of the six new tests
**Date:** 2026-12-23
**Based on:** the Stage 1 fact-check summary in shared.md

**Result:** nothing Critical, High or Medium. One Low finding and one Informational.

**Ground-rule breach to know about:** `setup_file` in `test/scripts/health-check.bats` runs the whole `scripts/health-check.sh`, even under `bats -f`. I didn't notice before running the filtered suite 13 times, so 13 full health checks started, against the "never run the full script" rule. My 60 s timeout killed one round. This may have held the health-check lock and slowed other reviewers between about 10:33 and 10:40. No probe process is left, and the worktree is unchanged by me. The later load test used a scratch copy with that setup removed.

## Data Flow and Hot Paths

Check 6 runs once per health check, after the BATS suites (cold path). It lists shell files with two `find` walks, up to three times, then lints them 8 at a time. N is 402 files in the worktree and 438 in /workspace. The walk now covers 1,308 directories in /workspace, out of 60,745 in the whole tree.

Listing time, both finds, three runs each, host load about 11 on 16 cores:

| Tree | main's filter | branch's prune |
|---|---|---|
| Worktree | 0.021–0.024 s | 0.046–0.050 s |
| /workspace | 1.60–1.87 s | 0.057–0.099 s |

- Output was byte-identical in both trees (`cmp`).
- The worktree listing costs about 25 ms more, which is negligible.
- With an unreadable directory, all three tries cost about 0.15–0.3 s in total.

## Findings

#### 1. The three tries run back to back, so one long deletion could fail all of them

**Severity:** Low
**Location:** `scripts/health-check.sh:532-536`
**Move:** Contention point (shared filesystem)
**Classification:** Macro / Cold path (once per run)
**Confidence:** Medium on the mechanism, Low on how often it happens. Not reproduced: my churn probe was denied by the permission check because it ran `rm -rf` inside a script, and I did not work around it.
**Baseline:** 0.057 s for one clean listing of /workspace (my measurement, median of three)
**Evidence:**
```
    for try in 1 2 3; do
        if _list_shell_files "${prune[@]}" >"$out/files" 2>"$out/errors"; then listed=$try; break; fi
    done
```
**Legibility-target:** the person or loop reading the failure, who is told to make a path readable when it was only being deleted
**Same problem on main:** No. main ignored `find`'s status, so this race could not fail it. The branch trades that for failing closed.

There is no pause between tries, so all three fit in roughly 0.2 s. One `rm -rf` of a large tree outside the five pruned directories can last longer than that, and could give each try a vanished directory. The comment "Only the first kind fails every try" is therefore too strong, which agrees with the fact-check. The result is a false failure on the safe side. The cost is a full rerun, which takes minutes because check 5 runs first. Pruning `.git`, `.worktrees` and `.claude` removes the likeliest sources.

**Recommendation:** Optional, not a merge blocker. Add a short `sleep` (for example 1 s) before tries 2 and 3; a clean run pays nothing. Otherwise soften the comment.

#### 2. The temporary directory is left behind when the run is killed

**Severity:** Informational
**Location:** `scripts/health-check.sh:524`, `:545`, `:586`
**Move:** Resource lifecycle
**Classification:** Micro / Cold path
**Confidence:** High
**Baseline:** 92 KB for one leaked directory (20-file fixture), measured with `du` after my timeout killed a test run
**Evidence:**
```
    if ! out="$(mktemp -d)"; then
```
```
        rm -rf "$out"
        return
```
```
    rm -rf "$out" || warn "could not remove $out"  # cleanup decides nothing
```
**Legibility-target:** a maintainer who finds stray `tmp.*` directories
**Same problem on main:** Yes. The script has no `trap` on either side. /tmp already holds one leaked lint directory in the old layout. The branch only widens the window by the listing time.

All normal return paths after creation do remove the directory. One small inconsistency: line 545 lacks the `|| warn` that line 586 has. If that `rm` failed under `set -e`, the run would stop before the later checks and the summary, still non-zero.

**Recommendation:** Leave it for this branch. If touched later, one `EXIT` trap could cover both this and check 5's `nr_dir`.

## New tests: time and flakiness

No failures in any test that ran to its end:

| Run | Tests passed | Failed |
|---|---|---|
| Original file, 1 unloaded round | 6 | 0 |
| Original file, 12 rounds, busy loops only for the first 80 s | 68 | 0 |
| Scratch copy, 17 rounds under 48 busy loops on 16 cores, load average up to 37 | 102 | 0 |

The second row is 68, not 72, because my timeout killed round 1 after two tests. Its setup alone took about 58 s under load.

| New test | Unloaded, original file | Under 48 loops, min–max |
|---|---|---|
| gate 5, missing bats | 36 ms | 89–323 ms |
| gate 6, missing shellcheck | 23 ms | 69–171 ms |
| gate 6, unreadable directory | 251 ms | 984–1367 ms |
| gate 6, deleted during the check | 173 ms | 533–804 ms |
| gate 6, exists but unreadable | 165 ms | 394–767 ms |
| gates 2, 4, 8, nothing to check | 55 ms | 137–254 ms |

The six add about 0.7 s in total unloaded. None contains a sleep or a timing threshold. The deletion test forces its race inside a `find` wrapper instead of racing a second process. The file's real cost is the full health check in `setup_file`, which main has too.

## Endorsements

All were measured or read by me, not confirmed by the fact-check stage.

- Pruning cuts the listing in /workspace from about 1.6–1.9 s to under 0.1 s, with identical files and order. **route: code-fact-check** `[unverified — submitted as claim]`
- The deletion test's race is deterministic: the wrapper removes `doomed/` before `find` enters it, and the test asserts that the first `find` exited 1. **route: code-fact-check** `[unverified — submitted as claim]`
- The new `stat` process starts only for a file whose lint exited 2, so a clean run starts none. **route: code-fact-check** `[unverified — submitted as claim]`
- The six new tests pass repeatedly under CPU load of about twice the core count. **route: code-fact-check** `[unverified — submitted as claim]`

## Summary Table

| # | Finding | Severity | Location | Confidence | On main |
|---|---|---|---|---|---|
| 1 | Retries have no pause, so one long deletion could fail all three | Low | `scripts/health-check.sh:532-536` | Medium | No |
| 2 | Temp directory leaks when the run is killed | Informational | `scripts/health-check.sh:524,545,586` | High | Yes |

## Overall Assessment

The performance posture is good. The listing gets much cheaper where it was slow and costs about 25 ms more where it was fast. The new tests are quick and held up under load. Finding 1 is the only behaviour the branch introduces; it fails closed and has a one-line fix. Nothing here needs to hold the merge, and no further profiling is needed.

## Goal-Alignment Note

- **Success criterion:** a critique in the performance-reviewer skill's structure, returned in the final message.
- **Answered:** listing and retry cost, temp-directory lifecycle, and new-test time and flakiness under CPU load.
- **Out of scope:** security, the correctness of the deleted-versus-unreadable distinction, and the wording of the research doc. Not tested: a real concurrent deletion against the retry, disk-I/O load, and the new tests under `--jobs` parallelism.
- **Escalate:** nothing for the owner. For the orchestrator: allow for the 13 unintended full health-check runs if another reviewer reports lock waits or odd timings. Any agent that runs `health-check.bats` with `-f` will trigger the same thing.
