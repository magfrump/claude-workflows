Commit: c819b753

# Performance Review — feat/cc-mod-check

**Scope:** `git diff main...HEAD` at c819b753, worktree `/workspace/.worktrees/wt-2026-12-22-cc-mod-check-build`
**Date:** 2026-12-22
**Based on:** the fact-check results in `shared2.md` of this pass

**Result:** nothing blocks the merge. One Medium and one Low finding, both about layer order in the Dockerfile, and one Informational note.

### Data Flow and Hot Paths

Every changed path is cold.

- **Image build:** two `RUN` steps at the end each run `cc-mod-check.sh`, which makes two `claude` calls (`--version`, then one logged-out `-p`). They sit below `ARG CC_EGRESS_PROFILE`, `ARG CC_CONFIG_HASH` and the payload `COPY`. So they re-run for each project after each bless, but not on ordinary launches.
- **Install layer:** it now has its own refresh key.
- **N is fixed:** four mods. The debug log is grepped once per mod.
- **Tests:** 21 stubbed cases.

Measurements (my runs on Claude Code 2.1.356, in this container, with load average about 32 at the start):

| What | Result |
|---|---|
| `cc-mod-check.sh --control`, 5 runs | 0.66 to 0.78 s wall |
| Plain check with the long-id stand-in, under the `etcredir` tracer, 3 runs | 1.8, 2.2 and 4.7 s wall (includes tracer overhead) |
| `bats --timing test/scripts/cc-mod-check.bats` | 21 of 21 pass, 10.9 s wall, 8.2 s CPU |
| Slowest test (the stall test) | 2.2 s, by design: two 1 s limits |

I could not run an image build here (no Docker). Build-time statements below come from the layer order and Docker's documented rule that a `RUN` after an `ARG` depends on its value.

### Findings

#### 1. The documented version hold rebuilds every heavy layer, at a time when no container starts

**Severity:** Medium
**Location:** `devcontainer-config/Dockerfile:19` (existing line), reached through the new steps at `guides/devcontainer-setup.md:408-412`
**Evidence:**
```
ARG CLAUDE_CODE_VERSION=latest
```
```
3. **If the newest version is the bad one, hold the image at one that works.** In
   `devcontainer-config/devcontainer.json` set the build arg `CLAUDE_CODE_VERSION` to a
```
Against `devcontainer-config/Dockerfile:415-416`:
```
# (and the small elan layer below). It sits here and not at the top of the file, where
# a new value would also rebuild the Android, Rust and .NET layers.
```
**Move:** Work in the wrong place; question the cache
**Classification:** Macro (cache key placed above all heavy layers) / Cold path, raised from Low because it blocks session starts
**Confidence:** High on the mechanism (the fact-check caveat says the same); Medium on the impact
**Baseline:** no baseline available — flagged as speculative
**Legibility-target:** for-author

The diff puts `CLAUDE_CODE_REFRESH` low in the file to protect the Android, Rust and .NET layers. The recovery step it documents changes the other argument, which is declared at line 19, above all of them. Changing `latest` to `2.1.356` therefore re-runs apt and every toolchain download. This happens when the build is already failing, and each of those downloads can also fail. Undoing the hold rebuilds them again unless the old layers are still in the build cache. The guide does not mention this cost.

**Recommendation:** Move `ARG CLAUDE_CODE_VERSION=latest` down beside `CLAUDE_CODE_REFRESH`; line 418 is its only use in the Dockerfile.
- The move itself probably costs one full rebuild at the next release, because it changes the cache key of the layers above. It is best paid in a planned release.
- If that is unwanted now, add one sentence to guide step 3: "This rebuilds the whole image, including the Android, Rust and .NET layers."
- If the ARG moves, the new test at `test/scripts/cc-mod-check.bats` ("declared right above it") needs `CLAUDE_CODE_REFRESH` to stay directly above the `RUN`. Put the version ARG above the refresh ARG.

#### 2. Each refresh re-runs the elan layer, which is small only while `LEAN_TOOLCHAINS` is empty

**Severity:** Low
**Location:** `devcontainer-config/Dockerfile:414-418`, `:484`; `guides/devcontainer-setup.md:430-431`
**Evidence:**
```
# CLAUDE_CODE_REFRESH: the command below uses it, so a new value re-runs the install
# (and the small elan layer below). It sits here and not at the top of the file, where
```
```
    for tc in ${LEAN_TOOLCHAINS}; do elan toolchain install "$tc"; done && \
```
**Move:** Work in the wrong place
**Classification:** Macro (cost grows with the toolchains baked) / Cold path (image build)
**Confidence:** High on the ordering; Medium on whether it will matter
**Baseline:** 13 MB, `du -sh ~/.elan` in this container
**Legibility-target:** for-author

The elan layer does not depend on Claude Code, but it sits below the install, so each new refresh date fetches elan from GitHub again. That is cheap today. `devcontainer.json` invites the owner to fill `LEAN_TOOLCHAINS`, and then every refresh downloads each listed Lean toolchain again. A GitHub outage would also stop a Claude Code refresh.

**Recommendation:** Optional. Move the Claude install block below the elan block, just above the "Everything below is per-project" line. The first build after this merge re-runs both layers anyway, so moving now adds almost nothing. The Dockerfile comment and the guide's two "Lean layer below" passages (lines 430-431 and 481-482) would need rewording. Otherwise, change "small" to "small while `LEAN_TOOLCHAINS` is empty".

#### 3. The check repeats for each project after each bless; the cost is small and bounded

**Severity:** Informational
**Location:** `devcontainer-config/Dockerfile:562-569`; `scripts/cc-mod-check.sh:87-90`
**Evidence:**
```
RUN /opt/claude-workflows/scripts/cc-mod-check.sh --control
```
```
  local left=$((LIMIT - SECONDS)) rc
```
**Move:** Hidden multiplication; price the deployment environment
**Classification:** Micro / Cold path
**Confidence:** High on the count; Medium on the time inside a real build
**Baseline:** 0.78 s, the slowest of five `--control` runs here
**Legibility-target:** for-orchestrator-synthesis

The added cost is two script runs per project per bless, likely a few seconds in all. The limit applies to each script run, so two stalled steps could take about 130 s together. In practice a stalled control step fails the build first, at about 65 s. The slowest run seen (4.7 s, traced, on a loaded machine) used about 8% of the 60 s limit, so false timeouts look unlikely.

**Recommendation:** No code change. Moving the steps higher to share them between projects would need the script copied separately, which is not worth a few seconds. When the stale guide sentence at `guides/devcontainer-setup.md:484-485` (fact-check claim 21) is corrected, say that the check steps follow the per-project layer and re-run with it.

### Endorsements

- One deadline covers both `claude` calls in a script run, because the second gets only the seconds left. `[read: scripts/cc-mod-check.sh:85-104]`
- The refresh argument is declared directly above the install and below the Android, Rust and .NET layers, so its position does not add it to their cache keys. `[read: devcontainer-config/Dockerfile:410-418]`
- A failed check step is not stored as a cached layer, so "launch again" on exit 4 re-runs the check without repeating the install. `[unverified — submitted as claim]`

### Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---|---|---|---|
| 1 | The version hold rebuilds every heavy layer | Medium | `devcontainer-config/Dockerfile:19`, `guides/devcontainer-setup.md:408-412` | High (mechanism) |
| 2 | Refresh re-runs elan and any baked Lean toolchains | Low | `devcontainer-config/Dockerfile:414-418`, `:484` | High (ordering) |
| 3 | Check repeats per project per bless | Informational | `devcontainer-config/Dockerfile:562-569` | High (count) |

### Overall Assessment

The normal path is cheap: under a second per check here, with a wide margin below the limit, and a test file that takes about 11 s on a heavily loaded machine. The weak spot is the recovery path, where the documented version hold loses the cache that the refresh argument was placed to protect. It can be fixed in place by moving one line, or covered by one sentence in the guide. A real image build on the host is needed to put times on findings 1 and 3.

## Goal-Alignment Note

- **Success criterion:** "a report structured per the performance-reviewer skill, returned as your final message."
- **Answered:** image build time and layer caching (findings 1 to 3), check run time and limits (measured), and test run time (measured, no finding).
- **Out of scope:** the launch-time check (unit 2), security and correctness of the verdict logic, and the fact-check items already listed, except where they bear on caching.
- **Escalate:** nothing. No worktree files were written, and no check process of mine is still running.
- **Decisions:** finding 1 is Medium rather than the cold-path default of Low, because it applies while no container starts. Lower it to Low if a full rebuild during recovery is acceptable.
- **Questions:** should the one-time full rebuild from moving `CLAUDE_CODE_VERSION` be paid in this release, or should the guide state the cost for now?
