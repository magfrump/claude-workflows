Commit: 14a8b906

# Performance Review — feat/mod-check-at-launch (final confirming pass)

**Scope:** `git diff main...HEAD -- . ':!docs/reviews'`, HEAD 14a8b906
**Date:** 2026-12-23
**Based on:** Stage 1 fact-check results in `shared2.md` (three runs, 0 incorrect)

Nothing blocks landing on performance grounds. There are no new findings, and both performance findings from pass 1 are fixed in the current code.

### Data Flow and Hot Paths
All changed code is on a cold path: one person starting `cc-isolated` or `--probe-only`. It blocks an interactive start, so its latency is visible, but it is not multiplied by load.

- **Work added per run:** one serial `devcontainer exec` of `cc-mod-check.sh`, after `probe_boundary` has passed. Inside it are two `claude` calls (`--version`, then one logged-out `-p` session), four planted mods, and four greps of one debug log. None of this grows with repo size, project count or history.
- **Typical cost:** the design doc records 0.5 to 0.9 s for one check in the sandbox, with one reviewer run of 2.0 s (`docs/working/research-2026-12-22-mod-gap-design.md:89`). I did not re-time the script.
- **Worst case for the script's `claude` calls:** about 65 s by default, which is the shared 60 s limit plus 5 s before a kill. `CC_MOD_CHECK_TIMEOUT` raises it.
- **Refusal path:** the printed recovery command, `--probe-only && cc-isolated`, runs the check twice, once per command. That is small next to the container recreation it already pays for.
- **Not measured:** the overhead of `devcontainer exec`, and a cold disk cache. The design's "under 5 seconds added" is still a hypothesis until a host launch.

### Findings
No findings.

Pass-1 items, checked against the current code:
- **C1 (a timed-out check was told to recreate first): fixed.** `devcontainer-config/cc-isolated.sh:756` now says "First do what a 'way forward' line above says", so the script's cheap retry comes before the recreation. The separate wording problem for exit 4 "admitted, did not run" is already on your fix list. When you fix it, keep the retry first for the out-of-time case.
- **C2 (the announced wait was wrong once the limit is raised): fixed.** Line 748 now names `CC_MOD_CHECK_TIMEOUT`. The extra 5 s is already listed in Stage 1.

### Endorsements
- The check sits outside `probe_boundary`, and `main` calls it after the firewall-retry branch, so a boundary failure that recovers does not repeat it within that launch. `[read: devcontainer-config/cc-isolated.sh:615-777 and main()]`
- Both `claude` calls share one deadline (`left=$((LIMIT - SECONDS))`), so the limit is not multiplied by the number of calls. `[read: scripts/cc-mod-check.sh, run()]`
- The receipt now writes the hash already held in `CC_CONFIG_HASH`, with no second manifest read. `[read: devcontainer-config/cc-isolated.sh:131-133]`
- The check adds under 5 seconds to a normal host launch, `devcontainer exec` overhead included. `[unverified — submitted as claim]`

### Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| – | None | – | – | – |

### Overall Assessment
The change adds a small, bounded, serial cost to a cold interactive path. It has no structural performance problem and needs no benchmark before landing. The success line prints the script's own seconds, but that figure leaves out the `devcontainer exec` overhead. The first host run should therefore also take a wall-clock reading.

### Goal-Alignment Note
- **Answered:** the cost per launch, the worst case, how often the check runs, the cost of the refusal path, and whether the pass-1 performance fixes hold. `bats -f 'mod check'` passes 11 of 11 here in 5.6 s wall. Its shared pass and refusal helpers assert exactly one check call per launcher run, against a stub.
- **Out of scope:** the internals of `cc-mod-check.sh`, and the Stage 1 wording points.
- **Escalate:** nothing blocking. The timing on a real host is still owed, together with the Docker-only checks already listed (rubric row C8).

I edited nothing in the worktree.
