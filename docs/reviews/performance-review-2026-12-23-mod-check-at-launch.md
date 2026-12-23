Commit: a364e5dd

# Performance Review — feat/mod-check-at-launch

**Scope:** `git diff main...HEAD` (whole branch)
**Date:** 2026-12-23
**Based on:** Stage 1 fact-check results in `shared1.md`

Nothing blocks landing on performance grounds. There is one Low and one Informational finding.

### Data Flow and Hot Paths
Both paths are cold. A person starts `cc-isolated` or `--probe-only`, and each run makes one new `devcontainer exec` of `cc-mod-check.sh`, serially, just before the session. It blocks an interactive start, so its latency is visible.

- **Work per run:** two `claude` process starts, a small fixed set of planted files (four mods), and a grep of one debug log. No input grows with users, repo size or number of projects.
- **Normal cost:** I ran the plain check five times in this sandbox: 0.36, 0.32, 0.27, 0.28 and 0.28 s wall.
  - These runs exited 3, not 0. This container has no `/etc/claude-code/managed-settings.json`, so the mods loaded, as the script header expects without that file. They time the same two `claude` calls, not the passing verdict.
  - The design doc separately records 0.5 to 0.9 s, with one run of 2.0 s.
- **Worst case:** about 65 s for the `claude` calls (60 s shared limit, plus 5 s before a kill).
- **Not measured:** overhead through `devcontainer exec`, and a cold disk cache. The design's "under 5 seconds added" is plausible but unconfirmed on a host.

### Findings

#### 1. A timed-out check is told to recreate the container, when the cheap fix is to launch again

**Severity:** Low
**Location:** `devcontainer-config/cc-isolated.sh:750-756`
**Move:** Work moved to the wrong place (cheap retry replaced by expensive recreation)
**Classification:** Macro (whole-container recreation) / Cold path (interactive launch, refusal only)
**Confidence:** High on the message, Medium on the cost
**Baseline:** no baseline available — flagged as speculative
**Legibility-target:** for-author

**Evidence** (excerpt; I read `probe_mods` whole):
```
  case "$rc" in
    3) why="a mod loaded" ;;
    126|127) why="the check script is missing or cannot run: run devcontainer-config/install.sh first" ;;
  esac
  printf 'PROBE FAIL (mods): %s (exit %s)\n%s\n' "$why" "$rc" "$out" | scan_vis >&2
  echo "  Recreate the container, which goes back to the image's own Claude Code:" >&2
```
Exit 4 covers running out of time. For that case `guides/devcontainer-setup.md`, "When the mod check fails", step 1 says "On exit 4, launch again", because "A slow machine can run out of the 60 seconds".

The launcher's own first instruction, for every exit code, is to recreate. The script's "run it once more" line is passed through above it, so the user sees two different first steps, and the launcher's comes with a paste-ready command. Following it on a slow machine costs a container recreation, a firewall start and two full probe passes. It also restarts from a colder state, which may make another timeout more likely (my inference, not measured).

**Recommendation:** Keep the rebuild command, since the brief requires it on every refusal. For exit 4, print one line before it:
```
[ "$rc" -ne 4 ] || echo "  If it ran out of time, launch again first; recreate only if that fails too." >&2
```
Wording it around time avoids suggesting a retry for `admitted, did not run`, which the guide treats as a loaded mod.

#### 2. The announced wait is wrong once the limit is raised as the guide advises

**Severity:** Informational
**Location:** `devcontainer-config/cc-isolated.sh:747`
**Move:** Price the deployment environment
**Classification:** Micro / Cold path
**Confidence:** Medium (that `containerEnv` reaches the script is unverified in Stage 1)
**Baseline:** no baseline available — flagged as speculative
**Legibility-target:** for-author

**Evidence:**
```
  echo "Checking that Claude Code refuses mods (this can take about 65 seconds) …"
```
The branch's guide change tells slow-machine users to set `CC_MOD_CHECK_TIMEOUT` in `containerEnv`. The script accepts up to 9999 seconds, but the line still says 65. A user on a slow machine could take a longer wait for a hang and interrupt it.

**Recommendation:** Change the text to "about 65 seconds unless CC_MOD_CHECK_TIMEOUT is raised". Fine to skip.

### Endorsements
- The check sits outside `probe_boundary`, and its launch call comes after the firewall-retry branch. A boundary failure that recovers therefore does not repeat the check. `[read: devcontainer-config/cc-isolated.sh:1026-1045, 614-790]`
- All `claude` calls in one check share a single deadline, so the limit does not multiply by the number of calls. `[read: scripts/cc-mod-check.sh:run()]`
- The check adds under 5 seconds to a normal launch through `devcontainer exec`. `[unverified — submitted as claim]`

### Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | Timed-out check points to recreation before a retry | Low | `devcontainer-config/cc-isolated.sh:750-756` | High / Medium |
| 2 | Announced 65 s is wrong when the limit is raised | Informational | `devcontainer-config/cc-isolated.sh:747` | Medium |

### Overall Assessment
The change adds a small, bounded cost to a cold path, and neither finding is structural. Finding 1 is the one worth fixing, with one line in place. No benchmark is needed before landing: the success line prints the script's own seconds, so the first host launches will test most of the 5-second estimate. That figure excludes the `devcontainer exec` overhead, which needs a wall-clock reading.

### Goal-Alignment Note
- **Answered:** the cost of the check per launch, its worst case, how often it runs, and the cost of the refusal path. The nine `mod check` bats cases pass here; their pass and refusal helpers assert exactly one check call per run, against a stub.
- **Out of scope:** the internals of `cc-mod-check.sh`, and the `--list` receipt question already escalated in Stage 1.
- **Escalate:** nothing blocking. On the first host launch, compare total added wall time with the 5-second estimate.

I left the worktree unedited and left no processes running.
