Commit: 63555aa3

# Security Review — fix/health-check-load-and-skips

**Scope:** `git diff main...HEAD` (base 525aa083), final confirming pass
**Date:** 2026-12-23
**Based on:** the three code-fact-check replicates of this branch (`code-fact-check-report-r{1,2,3}-2026-12-23-health-check-load-and-skips.md`): nothing Incorrect or Stale. Threat model: S1, H1, H2 as on `main`.

## Trust Boundary Map

```
B1: [suite runner exit status]          → [_run_suites]                       → [FAIL, the gate's verdict]
B2: [run-log names and lines] (new)     → [_note_load: ls -1r, grep -c]       → [triage text on a red set]
B3: [/proc, /sys/fs/cgroup] (new)       → [_cpu_pressure, _load_reading]      → [triage text on a red set]
B4: [doc fields: date, listed paths]    → [_listed_paths, date round trip]    → [git argv, date argv, warnings]
B5: [# @category tag in a .bats file]   → [collect_tests]                     → [which suites run]
```

```
S1: runner exit status       — run time        — trusted for the verdict (H1's known exception, Q-149 [2])
S2: run-log names and lines  — runtime-mutable — trusted for triage text; UNTRUSTED for the verdict, and not used for it
S3: kernel load files        — runtime-mutable — trusted for triage text; may be missing or unreadable
S4: doc fields               — change-time     — UNTRUSTED for exec sinks; passed as argv elements
S5: category tag, file path  — change-time     — UNTRUSTED for selection; compared with two literals
```

The verdict still comes from S1 alone. The two new inputs (B2, B3) reach printed text and temporary files, never `FAIL`. Doc text reaches `git` after `--` and `date` as the operand of `-d`; no text is re-parsed by a shell. The diff does not touch `docs/constraints.md`.

## Findings

#### 1. A run log whose name sorts after the current one hides this run's failures from the load reading

**Severity:** Informational
**Location:** `scripts/health-check.sh:484` (message at `:518`)
**Boundary:** B2
**Move:** 3 (error path)
**Confidence:** High on the mechanism, Low on how often it happens
**Legibility-target:** the person who triages a red run

Evidence:

```
log="$(ls -1r "$logs" 2>/dev/null | sed -n 1p)" || log=""   # as bats picks it
...
echo "    No failed test was seen in a run log. How loaded the machine was after the run (for triage only):"
```

"Newest" is by name. If the clock stepped back, or a later-dated log was left behind, the current run's log is never looked at. Executed: with `2027-01-01 00:00:00 UTC.log` present and a runner that wrote a `failed` line to `2026-12-23 10:00:00 UTC.log`, the red set printed "No failed test was seen in a run log" and an after-the-run reading. The gate stayed red (`FAIL=1`), and the text says the reading is from after the run, so no wrong time is claimed. bats picks its newest log in the same way.

**Recommendation:** none needed before the merge.

#### 2. The last `sleep` of the stopped loop outlives it by up to one interval

**Severity:** Informational
**Location:** `scripts/health-check.sh:503-507`
**Boundary:** Internal — no boundary. No input crosses here; it is listed because the brief asks about processes left behind.
**Move:** 8 (resource lifecycle)
**Confidence:** High
**Legibility-target:** a maintainer who looks for leftover processes

Evidence:

```
while sleep "$LOAD_POLL" && kill -0 "$$"; do _note_load "$dir"; done >/dev/null 2>&1 3>&- &
watcher=$!
...
kill -KILL "$watcher" 2>/dev/null || true   # TERM may be ignored, by inheritance
```

KILL reaches the loop's shell, not its `sleep`, which runs on for at most `LOAD_POLL` (2 s). Executed with a longer interval: one `sleep` per set was left and each ended by itself. Its output and fd 3 are closed, so it held up no reader (each run returned in under 0.3 s), and the parent script does not wait for it.

**Recommendation:** none needed; the leftover is bounded and holds nothing open.

## Untested bypass candidates

For check 11 (a soft warning, B4), not run here:

- a listed path outside the repository (`../x`): by reading, `git log` fails and the doc gets the "git log failed" warning;
- a `Last verified` date in the future: a real day, so it reads as fresh (the research doc records this);
- a path on the second line of a wrapped list: not read (also recorded there).

For the category check, `Fast`, `fast,slow`, `fast` with a carriage return and `fsat` were run with `--fast`, `--slow` and `--all`: all twelve runs exited 1 and named the tag and the file.

## Endorsement Claims

- **Claim:** `_run_suites` passes a non-zero runner status on, so a red set sets `FAIL=1`, also when the temporary directory is gone, the run-log directory is missing, or `rm -rf` fails.
  **Location:** `scripts/health-check.sh:496-511`, `:554-571`
  **Evidence:** executed
  **Verified:** `check_bats` under the script's own `set -euo pipefail`, with stub runners: fast exit 137, slow exit 3, fast exit 1 with a failing `rm -rf`, with the directory moved away, and with no log directory. Each gave `FAIL=1` and reached the line after `check_bats`.
  **Not verified:** the real `run-tests.sh` as the runner, through `main`.
  **route: code-fact-check**
- **Claim:** stopping the loop does not hang the run where TERM is ignored, and the loop ends by itself after the script is killed.
  **Location:** `scripts/health-check.sh:503-507`
  **Evidence:** executed
  **Verified:** all eight cases ran with `trap "" TERM` and an interval of 7.77 s, and returned in under 0.3 s. After a SIGKILL of the script (interval 1.13 s), neither script nor `sleep` was there 6 s later.
  **Not verified:** a loop stuck in a kernel read of `/proc` or the cgroup file.
  **route: code-fact-check**
- **Claim:** a category other than `fast` or `slow` ends `run-tests.sh` with status 1 before a test starts.
  **Location:** `scripts/run-tests.sh:398-420`
  **Evidence:** executed
  **Verified:** the twelve runs listed above, in a throwaway copy.
  **Not verified:** a file with a second, different `# @category` line; the first one is used.
  **route: code-fact-check**
- **Claim:** `$BASHPID` gives the loop and the main shell different temporary names, and the main shell's last look runs after `wait`.
  **Location:** `scripts/health-check.sh:491`, `:506-508`
  **Evidence:** read-static
  **Verified:** the loop is a background subshell; each writer renames its own file.
  **Not verified:** an `mv` already started by the loop when KILL arrives. By reading, it could put an older count back, which affects the load text, or race `rm -rf`, which then warns.
- **Claim:** `rm -rf "$nr_dir" || warn` turns a failed cleanup from an early end of the run into a warning, after the verdict of the set is recorded.
  **Location:** `scripts/health-check.sh:557`, `:571`
  **Evidence:** executed
  **Verified:** the failing `rm -rf` on the fast-red path: warning printed, `FAIL=1` kept.
  **Not verified:** the same failure on the green path at `:571`.

## Primitive sweep

Primitive: process exec with outside text in argv, and recursive removal

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `health-check.sh` `_run_suites`, `"$@"` | S1 runner path (existing test seam) | quoted argv | cleared: same runner and arguments as before |
| `health-check.sh:484-485`, `ls`, `grep` | S2 log name | quoted, below a fixed directory | Finding 1 (text only) |
| `health-check.sh` `_cpu_pressure`, `_load_reading`, `cat`, `awk` | S3 | fixed paths; failure gives "not read" | cleared |
| `health-check.sh` check 11, `date -u -d` | S4 date text | operand of `-d`; output must equal input | cleared |
| `health-check.sh` check 11, `git log` (two), `git ls-files` | S4 paths | `--`; the character set has no `:`, `(` or `)`, so no pathspec magic | cleared |
| `health-check.sh:557`, `:571`, `rm -rf "$nr_dir"` | `mktemp -d` output | quoted; a failed `mktemp` ends the run | cleared |
| `run-tests.sh` `collect_tests`, `printf %q` | S5 | tag printed escaped | cleared |

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| 1 | A later-named run log hides this run's failures from the load reading | Informational | B2 | `scripts/health-check.sh:484` | High (mechanism) |
| 2 | The last `sleep` outlives the loop by up to 2 s | Informational | Internal | `scripts/health-check.sh:503` | High |

## Overall Assessment

No finding above Informational within the code paths read; the routed endorsement claims are pending execution verification. I found no path by which the new code turns a red gate green, hides a failure, ends the run early or hangs it. The load reading sits beside the verdict and does not feed it, and the category check closes a silent skip in the direction H2 asks for. Nothing here needs a change before the merge.

## Goal-Alignment Note

- **Success criterion:** a markdown report structured per the security-reviewer skill, saved to the given path.
- **Answered:** the security design of the full branch diff, including the log picked with `ls -1r`, the `$BASHPID` name and `rm -rf ... || warn`; red-to-green, hidden failure, early end, hang and leftover process.
- **Out of scope:** a deliberately hostile branch or loop (S1); the health check running the change's own scripts (H1's known exception); which docs check 11 reads. The full suite and the whole health check were not run, as briefed.
- **Escalate:** nothing.
