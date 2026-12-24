Commit: 27c2635a

# Performance Review — feat/cc-mod-check (final confirming pass)

**Scope:** `git diff main...HEAD` at 27c2635a, worktree `/workspace/.worktrees/wt-2026-12-22-cc-mod-check-build`
**Date:** 2026-12-22
**Based on:** the merged fact-check results in `shared4.md`

**Result:** nothing blocks the merge. There are two Low and two Informational findings, and none needs a code change now. Pass 1's Medium finding (the version hold rebuilds the heavy layers) is now stated in the guide, so I rate what is left as Low.

### Data Flow and Hot Paths

Every changed path is cold.

- **Image build:** two `RUN` steps at the end each run `cc-mod-check.sh`. Each run makes two `claude` calls: `--version`, then one logged-out `-p`. The steps sit below `ARG CC_EGRESS_PROFILE`, `ARG CC_CONFIG_HASH` and the payload `COPY`, so they re-run per project after each bless.
- **Install layer:** it has its own refresh key, below the Android, Rust and .NET layers.
- **N is fixed:** four mods, with one `grep` of the debug log per mod.
- **Tests:** 21 cases with a stub `claude`.

My measurements, on Claude Code 2.1.356, 16 cores, with a load average of about 54 to 63 (other work was running):

| What | Result |
|---|---|
| `cc-mod-check.sh --control`, 5 timed runs | 0.88, 1.06, 1.09, 1.14 and 3.76 s wall; all exit 0 |
| Plain check with the long-id stand-in, under `etcredir`, 3 runs | 1.81, 1.81 and 1.97 s wall (tracer included); all exit 0 |
| `bats test/scripts/cc-mod-check.bats`, 2 runs | 14.9 and 18.9 s wall; 9.2 s CPU in the first; 21 of 21 passed in the 18.9 s run (I discarded the other run's output) |
| Installed `claude` binary | 312 MB |

There is no Docker here, so I could not time an image build. Build statements come from the order of the layers and Docker's documented cache rule for `ARG`.

### Findings

#### 1. A version hold still rebuilds every heavy layer; the guide now says so

**Severity:** Low
**Location:** `devcontainer-config/Dockerfile:19`; `guides/devcontainer-setup.md:414-415`
**Evidence:**
```
ARG CLAUDE_CODE_VERSION=latest
```
```
   the bad version again. This build is slow: the version is an input to every layer, so
   the Android, Rust and .NET ones are built again too.
```
**Move:** Work in the wrong place; question the cache
**Classification:** Macro (cache key above all heavy layers) / Cold path (rare recovery build)
**Confidence:** High on the layer order; Medium on the cost
**Baseline:** no baseline available — flagged as speculative
**Legibility-target:** for-orchestrator-synthesis

Changing `CLAUDE_CODE_VERSION` re-runs apt and every toolchain download, at a time when no session can start. Undoing the hold does the same unless the old layers are still in the build cache. The guide now warns about this. The research doc ("For the dev cycle") records the fix and when to do it.

**Recommendation:** No change in this branch. File the recorded follow-up: move the ARG beside `CLAUDE_CODE_REFRESH` with the next change that rebuilds the upper layers anyway. Keep `CLAUDE_CODE_REFRESH` directly above the `RUN`, because a test requires it.

#### 2. Each refresh re-runs the elan layer and any baked Lean toolchains

**Severity:** Low
**Location:** `devcontainer-config/Dockerfile:418-419`, `:485`
**Evidence:**
```
ARG CLAUDE_CODE_REFRESH=2026-12-22
RUN : "$CLAUDE_CODE_REFRESH" && npm install -g @anthropic-ai/claude-code@${CLAUDE_CODE_VERSION}
```
```
    for tc in ${LEAN_TOOLCHAINS}; do elan toolchain install "$tc"; done && \
```
**Move:** Work in the wrong place
**Classification:** Macro (cost grows with the toolchains baked) / Cold path (image build)
**Confidence:** High on the order; Medium on whether it will matter
**Baseline:** 13 MB, `du -sh ~/.elan` in this container
**Legibility-target:** for-author

The elan layer does not depend on Claude Code, but it sits below the install. It is cheap today because `LEAN_TOOLCHAINS` is empty, and the comment and guide now say that. If the owner fills it, every refresh downloads each toolchain again.

**Recommendation:** Optional. Move the install block below the elan block, either now or together with finding 1's change. The first build after this merge re-runs both layers anyway.

#### 3. The stall test cannot meet the "fast" category's limit of under 1 s

**Severity:** Informational
**Location:** `test/scripts/cc-mod-check.bats:2`, `:316-325` (the stall test); the convention is at `scripts/run-tests.sh:26`
**Evidence:**
```
# @category fast
```
```
  export CC_MOD_CHECK_TIMEOUT=1
  local how
  for how in refuse-hangs version-hangs; do
```
```
#   --fast    Run only fast tests (pure function tests, <1s each)
```
**Move:** Hidden multiplication
**Classification:** Micro / Cold path (test run)
**Confidence:** High
**Baseline:** 2.58 s for the stall test, `bats -T` run at a load average of about 60
**Legibility-target:** for-author

The stall test waits out two 1 s limits, so it takes at least 2 s on any machine. Three others also passed 1 s in that run: 3.9, 1.5 and 1.0 s. Those loop over four mods or several modes, and the load inflated them. The file runs its tests one after another even under `--jobs`. It adds about 15 to 19 s on a machine this loaded, and less on an idle one.

**Recommendation:** Leave it. The waits are what the test checks. The wall-clock limits (10 s in the stall and Ctrl-C tests) held at this load.

#### 4. The check repeats per project per bless; the cost is small and bounded

**Severity:** Informational
**Location:** `devcontainer-config/Dockerfile:563`, `:570`; `scripts/cc-mod-check.sh:91`
**Evidence:**
```
RUN /opt/claude-workflows/scripts/cc-mod-check.sh --control
```
```
RUN /opt/claude-workflows/scripts/cc-mod-check.sh
```
```
  local left=$((LIMIT - SECONDS)) rc
```
**Move:** Hidden multiplication; price the deployment environment
**Classification:** Micro / Cold path
**Confidence:** High on the count; Medium on the time in a real build
**Baseline:** 3.76 s, the slowest of five timed `--control` runs here
**Legibility-target:** for-orchestrator-synthesis

Each project pays for two script runs per bless, probably a few seconds in all. The slowest run used about 6% of the 60 s limit at a load average above 50, so a false timeout looks unlikely. One case is unmeasured: the first start right after the install, when the 312 MB binary may not be in the page cache. A stalled control step stops the build after about 65 s, so the second step's limit is not added to it.

**Recommendation:** No change. On the first host build, read the seconds that both success lines print. That gives the real baseline, which unit 2 (the launch check) also needs.

### Endorsements

- One deadline covers both `claude` calls in a script run, because the second call gets only the seconds left. `[read: scripts/cc-mod-check.sh:90-101]`
- The refresh argument is declared below the Android, Rust and .NET layers and directly above the install. `[read: devcontainer-config/Dockerfile:354-419]`
- A failed check step is not kept as a cached layer, so "launch again" on exit 4 re-runs the check without repeating the install. `[unverified — submitted as claim]`

### Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---|---|---|---|
| 1 | Version hold rebuilds every heavy layer (now documented) | Low | `devcontainer-config/Dockerfile:19` | High (order) |
| 2 | Refresh re-runs elan and any baked Lean toolchains | Low | `devcontainer-config/Dockerfile:418-419`, `:485` | High (order) |
| 3 | Stall test exceeds the "fast" limit | Informational | `test/scripts/cc-mod-check.bats:2`, `:316-325` | High |
| 4 | Check repeats per project per bless | Informational | `devcontainer-config/Dockerfile:563`, `:570` | High (count) |

### Overall Assessment

The normal path is cheap: 1 to 4 s per check on a heavily loaded machine, against a 60 s limit. The refresh argument is placed so that it leaves the heavy layers cached. The one costly path is the version hold. It is rare, now documented, and has a recorded one-line fix. Only a real host build can put times on findings 1 and 4.

## Goal-Alignment Note

- **Success criterion:** "a report structured per the performance-reviewer skill, returned as your final message."
- **Answered:** image build time and layer caching (findings 1, 2 and 4, from layer order only), check run time and limits (measured), and test run time (measured, finding 3).
- **Out of scope:** the launch-time check (unit 2), security, the correctness of the verdict logic, and the prose fixes the orchestrator already plans.
- **Escalate:** nothing. I wrote nothing in the worktree, and no process of mine is still running.
- **Decisions:** I lowered finding 1 from pass 1's Medium to Low, the cold-path default, because the guide now states the cost and the fix is recorded. I read pass 1's performance report before finishing, so this pass is not fully independent of it.
