Commit: d4e152b5

# Security Review — fix/health-check-load-and-skips

**Scope:** `git diff main...HEAD` (base 525aa083)
**Date:** 2026-12-23
**Based on:** `docs/reviews/code-fact-check-report-2026-12-23-health-check-load-and-skips.md`; threat model S1, H1, H2 of `docs/constraints.md` on main

Probes ran in `/tmp/claude-1000/s/660792527168/scratchpad/2026-12-23-health-check-load-and-skips/sec/` (`$P` below), each under `timeout`; a process listing afterwards showed none left.

## Trust Boundary Map

```
B1: [runner exit status]                  → [_run_suites: rc, kill, wait]        → [gate verdict FAIL]
B2: [run log, /proc, /sys/fs/cgroup]      → [_note_load / _load_reading] (new)   → [text for a person's triage]
B3: [doc fields: path words, date]        → [_listed_paths, date round trip]     → [git argv, soft warnings]
B4: [@category tag of a .bats file]       → [collect_tests: exact fast|slow]     → [which suites the gate runs]
B5: [signal state inherited from caller]  → [watcher subshell] (new)             → [whether the gate ends]
```

```
S1: runner exit status           — run-time        — trusted for the verdict (as before; H1's known exception, Q-149)
S2: run log file and its name    — runtime-mutable — trusted for display; UNTRUSTED for exec (none reached)
S3: /proc, cgroup files          — runtime-mutable — trusted for display; may be absent or vanish mid-read
S4: doc fields                   — repo text       — UNTRUSTED for exec/argv; trusted for a soft warning
S5: @category tag, file name     — repo text       — UNTRUSTED for the terminal; trusted to pick a suite set (S1)
S6: inherited signal dispositions — environment    — UNTRUSTED for "SIGTERM ends my child"
S7: LOAD_PROC, LOAD_CGROUP, LOAD_POLL — code constants, assigned on load — trusted
```

The load text reaches only output; the verdict still comes from the runner's status. The one new assumption that breaks is at B5: the gate now waits for a child that it stops with a signal the child may be ignoring.

## Findings

#### 1. The gate hangs for good, on a green run too, when it inherits an ignored SIGTERM

**Severity:** Medium
**Location:** `scripts/health-check.sh:505-509`
**Boundary:** B5
**Move:** 3 (error path), 8 (resource without cleanup)
**Confidence:** High for the mechanism (executed); Low that a present caller does this
**Legibility-target:** for-author

**Evidence:**

```bash
    while sleep "$LOAD_POLL" && kill -0 "$$"; do _note_load "$dir"; done >/dev/null 2>&1 3>&- &
    watcher=$!
    HEALTH_CHECK_SKIP_BATS=1 "$@" || rc=$?
    kill "$watcher" 2>/dev/null || true
    wait "$watcher" 2>/dev/null || true
```

An ignored signal is inherited through `exec`, and bash cannot reset it. If any ancestor ran `trap '' TERM`, `kill` does nothing and `wait` waits for a loop that ends only when the script itself is gone. Probe (`$P/cb.sh`, output `$P/hang.txt`): with a runner that exits 0 at once, the script at main finished with `FAIL=0`; this branch printed only the section heading and was stopped by `timeout` after 12 s. No verdict is printed. The run also keeps `health-check.lock`, so other sessions' health checks in this repository wait behind it (`take_lock` has no default time limit). It fails closed: nothing turns green.

A search of `scripts/`, `hooks/`, `skills/`, `workflows/` and `devcontainer-config/` found one `trap '' INT TERM HUP`, in `install.sh:1168`, and I did not see it start a health check. The rating follows the skill's floor rule (a named mechanism; unlikelihood goes in Confidence).

**Recommendation:** `kill -KILL "$watcher"`. It cannot be ignored, and the loop has nothing to clean up. The same probe with that one change finished with `FAIL=0`.

#### 2. "The run log shows no failed test" is also printed when there is no run log

**Severity:** Low
**Location:** `scripts/health-check.sh:519-521`, with `:486-487`
**Boundary:** B2
**Move:** 3 (error path)
**Confidence:** High
**Legibility-target:** for-author

**Evidence:**

```bash
    else
        echo "    The run log shows no failed test. How loaded the machine was after the run (for triage only):"
        _load_reading
```

and in `_note_load`:

```bash
    log="$(run_log_newest "$logs")"
    n="$(grep -c '^failed ' "$logs/$log" 2>/dev/null)" || n="${n:-0}"
```

A missing or unreadable log counts as 0 failures. `run-tests.sh` runs without recording when `.bats/` is not writable or `flock` is missing (`run-tests.sh:311`). Probe (`$P/run2.sh`, no log directory, runner prints `not ok 1 t` and exits 1): the output has `not ok 1 t`, then "The run log shows no failed test". The verdict stays red and the reading is correctly called "after the run", so this can only mislead triage. No security property is broken; it is listed because the brief asks about hidden failures.

**Recommendation:** Word it for both cases, for example "No failed test was seen in a run log (none may have been written)."

#### 3. A watcher killed while it rewrites `seen` can lose the last reading

**Severity:** Informational
**Location:** `scripts/health-check.sh:488-493`, `:508-510`
**Boundary:** B2
**Move:** 4 (check to use)
**Confidence:** High for the effect of an empty file (executed); Low that the window is hit
**Legibility-target:** for-author

**Evidence:**

```bash
    [[ "$log" == "$seen_log" || -z "$seen" ]] || seen=0
    if (( n > ${seen:-$n} )) && [[ "$(grep -c 'system-wide' "$1/load" 2>/dev/null)" != 3 ]]; then
...
    echo "$n $log" >"$1/seen"
```

`>` empties the file before `echo` fills it. A kill between the two leaves it empty, and the last look then reads that as "first call" and notes nothing. Probe (`$P/seen.sh`): with `seen` emptied, one new failure gave "The run log shows no failed test"; the control gave "1 failed so far". The window is microseconds in every 2 s, and only the triage text is affected.

**Recommendation:** Optional. Write to a second file and `mv` it over `seen`, or accept it.

## Untested bypass candidates

- B4, a second `# @category` line in a file: only the first is read (`grep -m1`), as before this branch. Not run.
- B4, a tag line that is indented or has two blanks after `#`: by reading it counts as no tag, which fails the run. Not run.
- B3, a date accepted by `date` but far in the future: reads as fresh. Known, listed in the branch's research doc.
- B2, a clock that steps back, so that this run's log does not sort newest: by reading no failure is seen and Finding 2's sentence is printed. Not run.

## Endorsement Claims

- **Claim:** The load code does not change the status `_run_suites` returns, for a green and a red runner.
  **Location:** `scripts/health-check.sh:498-512`
  **Evidence:** executed
  **Verified:** a runner exiting 0 gave `FAIL=0` and one exiting 1 gave `FAIL=1`, with `check_bats` run to its end under `set -euo pipefail`.
  **Not verified:** the real runner over the full suite.
  **route: code-fact-check** (fact-check Claim 22b already covers more statuses)
- **Claim:** With no run log, a red set still reaches the end of `check_bats` under `set -euo pipefail`.
  **Location:** `scripts/health-check.sh:484-523`
  **Evidence:** executed
  **Verified:** `$P/run2.sh` printed `FAIL=1 reached-end`.
  **Not verified:** a full disk while `load` or `seen` is written.
  **route: code-fact-check**
- **Claim:** Path words from a doc reach git as separate arguments after `--`, and hold no `:`, `$`, quote or blank.
  **Location:** `scripts/health-check.sh:926-929`, `:998`, `:1009-1010`
  **Evidence:** executed (word filter), read-static (the git calls)
  **Verified:** the filter turned `:(top)a/b` into `a/b`, `$(id)/x` into `/x`, and dropped `--output=x`.
  **Not verified:** git's own handling of a path outside the repository on this branch; by reading it ends in the "git log failed" warning, as before.
  **route: code-fact-check**
- **Claim:** A mistyped tag is printed through `%q`, so control characters in it are escaped.
  **Location:** `scripts/run-tests.sh:413`
  **Evidence:** read-static
  **Verified:** the format string and its argument order (tag, then file).
  **Not verified:** the file name, which is printed with `%s`.

## Primitive sweep

Primitive: process start and signalling

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `scripts/health-check.sh:505` watcher loop | S7, S6 | `kill -0 "$$"` ends it when the script is gone | Finding 1 |
| `scripts/health-check.sh:507` `"$@"` runner | S1 | argv, not re-parsed | cleared — same command as before |
| `scripts/health-check.sh:508-509` `kill`, `wait` | S6 | none against an ignored SIGTERM | Finding 1 |

Primitive: repo text or file names in a command's arguments

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `scripts/health-check.sh:487` `grep "$logs/$log"` | S2 | quoted, absolute path | cleared |
| `scripts/health-check.sh:987` `date -d "$last_verified"` | S4 | quoted; output must equal the input | cleared |
| `scripts/health-check.sh:998` `git log --since -- paths` | S4 | `--`, array, word filter | cleared |
| `scripts/health-check.sh:1009-1010` `git ls-files`, `git log` | S4 | `--`, quoted, word filter | cleared |
| `scripts/health-check.sh:490` arithmetic on `seen` | S2 (count from `grep -c`) | file in a private `mktemp -d` | cleared |

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| 1 | Gate hangs when it inherits an ignored SIGTERM | Medium | B5 | `scripts/health-check.sh:505-509` | High mechanism, Low reach |
| 2 | "Run log shows no failed test" printed when there is no log | Low | B2 | `scripts/health-check.sh:519-521` | High |
| 3 | Kill during the write of `seen` loses the last reading | Informational | B2 | `scripts/health-check.sh:488-493` | High effect, Low reach |

## Overall Assessment

I found no way for the new code to turn a red gate green, and no injection path. The most important thing to fix is Finding 1: one word (`-KILL`) removes a hang that main does not have. Findings 2 and 3 affect only the text for triage. All are fixable in place. Beyond these, no findings within the code paths read; endorsement claims pending execution verification.

## Goal-Alignment Note

- **Success criterion restated:** a markdown security review of the branch diff, structured per the security-reviewer skill, saved at this path, so the branch can be reviewed before it merges.
- **Answered:** red to green: no path found. Hidden failure: the verdict no, the triage text yes (Findings 2, 3). Ending under `set -e`/`pipefail`: not in the cases run. Hang: yes (Finding 1). Process left behind: none in the probes; by reading, a killed watcher's last `sleep` can outlive it by up to 2 s.
- **Out of scope:** the full suite and the whole health check were not run, as instructed; a deliberately hostile branch or loop (constraints S1); the health check running the change's own scripts (H1's known exception); performance and API naming.
- **Escalate:** nothing to a human. Finding 1 should be fixed before the merge.
