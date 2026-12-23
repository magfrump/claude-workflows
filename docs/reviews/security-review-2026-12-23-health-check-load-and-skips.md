Commit: fd37b562

# Security Review — fix/health-check-load-and-skips (final confirming pass)

**Scope:** `git diff main...HEAD` (base 525aa083)
**Date:** 2026-12-23
**Based on:** the Stage 1 fact-check summary at fd37b562 (three replicates, no Incorrect); threat model S1, H1, H2 of `docs/constraints.md` on main

Probes ran in `/tmp/claude-1000/s/660792527168/scratchpad/2026-12-23-health-check-load-and-skips/sec2/`, each under `timeout`; a process listing afterwards showed none left.

## Trust Boundary Map

```
B1: [runner exit status]                → [_run_suites: rc, kill, wait]              → [gate verdict FAIL]
B2: [run log, /proc, /sys/fs/cgroup]    → [_note_load / _load_reading] (new)         → [text for a person's triage]
B3: [doc fields: path words, date]      → [_listed_paths, date round trip] (moved)   → [git argv, soft warnings]
B4: [@category tag of a .bats file]     → [collect_tests: exact fast|slow] (moved)   → [which suites the gate runs]
B5: [signal state inherited from caller] → [watcher subshell, stopped by KILL] (new) → [whether the gate ends]
```

```
S1: runner exit status            — run-time        — trusted for the verdict (as before; H1's known exception, Q-149)
S2: run log file and its name     — runtime-mutable — trusted for display; UNTRUSTED for exec (none reached)
S3: /proc, cgroup files           — runtime-mutable — trusted for display; may be absent or vanish mid-read
S4: doc fields                    — repo text       — UNTRUSTED for exec/argv; trusted for a soft warning
S5: @category tag, file name      — repo text       — trusted to pick a suite set (S1 of the constraints)
S6: inherited signal dispositions — environment     — UNTRUSTED for "SIGTERM ends my child"
S7: LOAD_PROC, LOAD_CGROUP, LOAD_POLL — code constants, assigned on load — trusted
```

The load text reaches only output; the verdict still comes from the runner's status. Doc text reaches `git` and `date` as separate arguments and decides only soft warnings.

## The first pass's fixes

| First-pass finding | Fix at fd37b562 | Result |
|---|---|---|
| 1. Hang on an inherited ignored SIGTERM | `kill -KILL "$watcher"` (`:508`) | Right: KILL cannot be ignored, and the shell has nothing to clean up. Its running child can outlive it briefly; Finding 1 is the one effect seen. |
| 2. "The run log shows no failed test" with no log | "No failed test was seen in a run log." (`:520`) | Right: true in both cases. Run with no log directory. |
| 3. A kill during the write of `seen` | Write `seen.new`, then `mv` (`:493`) | Right: a kill leaves the old file or the new one. |
| (other) `git log` only when `ls-files` is empty | `:1010-1011` | Right in the cases run: a file added and deleted on a merged side branch, and a staged file, are not named; an untracked file is; a failing lookup is named and not called fresh. |

## Findings

#### 1. A killed watcher's `mv` can take the main script's `seen.new`

**Severity:** Informational
**Location:** `scripts/health-check.sh:493`, with `:508`
**Boundary:** B2, B5
**Move:** 4 (check to use)
**Confidence:** High for the mechanism (executed with a slowed `mv`); Low that it happens in practice
**Legibility-target:** for-author

**Evidence:**

```bash
    echo "$n $log" >"$1/seen.new" && mv "$1/seen.new" "$1/seen"   # whole, or not at all
```

```bash
    kill -KILL "$watcher" 2>/dev/null || true   # TERM may be ignored, by inheritance
```

KILL ends the watcher's shell, not the `mv` it may have started. That `mv` can then rename the `seen.new` the main script has just written, and the main script's own `mv` fails. With an `mv` slowed by 0.15 s, six green runs each printed one stray `mv: cannot stat '.../seen.new'` and still ended with `FAIL=0`; twelve runs with the real `mv` and a look every 0.01 s printed nothing on stderr. `_run_suites` is called as an `if` condition, so the failed `mv` does not end the run.

By reading, not run: the same late `mv` could land inside `rm -rf "$nr_dir"` (`:559`, `:573`) and make it fail, which would end the run red under `set -e`. That is a false red, never a false green. Also by reading, a kill between the write of `load` and the `mv` makes the last look record the same failure a second time.

**Recommendation:** None needed before the merge. If the file is edited again, a separate temp name for each caller (for example `"$1/seen.$BASHPID"`) removes the stray message.

## Untested bypass candidates

- B4, a second `# @category` line in a file: only the first is read (`grep -m1`), as before this branch. Not run.
- B4, an indented tag line, or two blanks after `#`: by reading it counts as no tag, which fails the run. Not run.
- B4, a tag with a carriage return at its end: by reading it is now refused, where before `--fast` and `--slow` both skipped it. Not run.
- B3, a real date far in the future: reads as fresh. Known, listed in the branch's research doc.
- B2, a clock that steps back, so this run's log does not sort newest: by reading no failure is seen and the reading after the run is printed. Not run.

## Endorsement Claims

- **Claim:** `_run_suites` returns the runner's status, and the load code leaves the `FAIL` value to it, for runners that exit 0, 1 and 3.
  **Location:** `scripts/health-check.sh:498-512`
  **Evidence:** executed
  **Verified:** 12 runs with a look every 0.01 s: 9 green gave `FAIL=0`, 3 red gave `FAIL=1`; a runner exiting 3 with no log directory gave `FAIL=1`. All reached the line after `check_bats` under `set -euo pipefail`.
  **Not verified:** the real runner over the full suite.
  **route: code-fact-check**
- **Claim:** When the script itself is killed with SIGKILL, the watcher ends by itself.
  **Location:** `scripts/health-check.sh:505`
  **Evidence:** executed
  **Verified:** with `LOAD_POLL=1`, the watcher listed before the kill was absent from the process list afterwards.
  **Not verified:** the exact delay, and a look that is stuck on a file system that does not answer.
  **route: code-fact-check**
- **Claim:** A listed path that `ls-files` does not match is still found when a merged side branch added and deleted it, and a lookup that fails is not reported as fresh.
  **Location:** `scripts/health-check.sh:1008-1022`
  **Evidence:** executed
  **Verified:** the side-branch file read as fresh with no warning; `../x.sh` and `/etc/passwd` gave "git log failed for its tracked paths".
  **Not verified:** the inner "git could not look up" warning (`:1012`); the earlier `git log` failed first in both cases.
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
| `scripts/health-check.sh:505` watcher loop | S7, S6 | `kill -0 "$$"` ends it when the script is gone | cleared — executed |
| `scripts/health-check.sh:507` `"$@"` runner | S1 | argv, not re-parsed | cleared — same command as before |
| `scripts/health-check.sh:508-509` `kill -KILL`, `wait` | S6 | KILL cannot be ignored | Finding 1 (its child only) |

Primitive: repo text or file names in a command's arguments

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `scripts/health-check.sh:487` `grep "$logs/$log"` | S2 | quoted, path starts with the repo root | cleared |
| `scripts/health-check.sh:988` `date -d "$last_verified"` | S4 | quoted; output must equal the input | cleared |
| `scripts/health-check.sh:999` `git log --since -- paths` | S4 | `--`, array, word filter | cleared |
| `scripts/health-check.sh:1010-1011` `git ls-files`, `git log` | S4 | `--`, quoted, word filter | cleared |
| `scripts/health-check.sh:490` arithmetic on `seen` | S2 (count from `grep -c`) | file in a private `mktemp -d` | cleared |

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| 1 | A killed watcher's `mv` can take the main script's `seen.new` | Informational | B2, B5 | `scripts/health-check.sh:493` | High mechanism, Low reach |

## Overall Assessment

The first pass's three findings are fixed, and the fixes are right. I found no way for the new code to turn a red gate green, no hang and no injection path. The one new item is informational: at worst a stray message or, by reading, a false red in a window of a few milliseconds. Nothing needs to change before the merge. No other findings within the code paths read; endorsement claims pending execution verification.

## Goal-Alignment Note

- **Success criterion restated:** a markdown security review of the full branch diff, structured per the security-reviewer skill, saved at this path, so the branch can be reviewed before it merges.
- **Answered:** red to green: no path found. Hidden failure: none found. Ending under `set -e`/`pipefail`: not in the cases run; one tiny false-red window by reading (Finding 1). Hang: the first pass's hang is fixed; none found. Process left behind: none lasting; a killed watcher's last child can outlive it by up to one poll (2 s). The three fixes: right.
- **Out of scope:** the full suite and the whole health check, as instructed; a deliberately hostile branch or loop (constraints S1); the health check running the change's own scripts (H1's known exception); performance and API naming.
- **Escalate:** nothing.
