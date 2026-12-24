Commit: bea6b97b

# Performance Review: 2026-12-23-guard-redirect-no-space (third and last pass)

**Scope:** `git diff main...HEAD` (6 commits). Runtime change: `SOFT_FRAG` and the longer `SUBAGENT_BASH` in `hooks/guard-trusted-writes.py`. Test change: three tests in `test/hooks/guard-subagent-deny.bats`.
**Date:** 2026-12-23
**Based on:** the fact-check result in `shared5.md` (k=3) and a fresh CPU-time probe of main's guard against the branch's guard

**Result** (for-orchestrator-synthesis): no findings, and nothing blocks the merge. The new pattern's cost grew linearly on every shape I timed. I could not measure a difference in the whole hook.

### Data Flow and Hot Paths

The guard starts one Python process per gated tool call. For Bash, `bash_targets` runs several regexes over the command text. `SOFT_FRAG` runs last, only when a write primitive matched and no hard rule did. The path is hot by frequency. N is the command length, which I assume is tens to hundreds of characters, or a few KiB for a heredoc.

**Why the new alternative is linear** (for-orchestrator-synthesis, Confidence: High)
- `>[|&!]*` starts only on a `>`, and its class excludes `>`, so runs from different starts cannot overlap.
- Backing off inside a run costs one constant-size check per step.

**Probe: `SOFT_FRAG.search` alone.** Best of 7, CPU time, load about 30, so read the ratios. Growth is for 10 times the input, so 10 is linear.

| Input | branch, 200,000 chars | growth 20,000 to 200,000 | branch/main at 200,000 |
|---|---|---|---|
| English prose | 10.5 ms | 9.2 | 1.06 |
| spaces | 16.8 ms | 10.8 | 1.03 |
| `>` repeated | 16.0 ms | 8.3 | 2.63 |
| `>&!\|` repeated | 17.3 ms | 10.0 | 2.42 |
| one `>`, then all `\|` | 15.3 ms | 9.5 | 2.27 |
| `>`, 100 `\|`, then a near-miss name, repeated | 15.7 ms | 9.8 | 2.56 |
| `}` repeated | 15.4 ms | 12.1 | 2.23 |
| `\|` repeated, no `>` | 6.9 ms | 12.0 | 1.01 |
| `>CLAUDE.m` repeated | 10.0 ms | 9.0 | 1.22 |

**Probe: normal use**

| Measure | main | branch |
|---|---|---|
| `bash_targets`, 200-character prose plus a redirect | 42 µs | 39 µs |
| `bash_targets`, 2,000 characters | 401 µs | 357 µs |
| `bash_targets`, 20,000 characters | 4.1 ms | 3.4 ms |
| compiling `SOFT_FRAG` | 273 µs | 235 µs |
| whole hook, CPU, median of 40: `ls -la` | 51.5 ms | 50.2 ms |
| whole hook: a write to `notes.txt` | 52.5 ms | 50.7 ms |
| whole hook: spaced write to CLAUDE.md, refused | 54.6 ms | 55.1 ms |
| whole hook: unspaced write to CLAUDE.md, now refused | 56.0 ms | 54.8 ms |

The branch has no reason to be faster, so the rows where it is lower are noise. Any real difference is smaller than that noise.

**Message** (for-orchestrator-synthesis): `SUBAGENT_BASH` went from 1186 to 1247 characters. It is sent only when a subagent's command is refused, so the cost is negligible.

### Findings

No findings.

Settled, not raised again (for-orchestrator-synthesis):
- The new tests start the hook 84 times.
- `WRITE_PRIMITIVE` is quadratic on some long lines.

The stored scripts under `runs/` are records run by hand, not on any hot path.

### Endorsements (evidence-gated)

- `bash_targets` searches `SOFT_FRAG` only after `WRITE_PRIMITIVE` matched and the hard rules returned nothing. (for-orchestrator-synthesis) `[read: hooks/guard-trusted-writes.py:670-685]`

### Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| none | No findings | n/a | n/a | n/a |

### Overall Assessment

The runtime change costs one regex up to about 2.6 times more at 200,000 characters (up to 3.1 in the smaller, noisier sizes). That happens only on text packed with the newly listed characters. On ordinary commands Python start-up dominates, at about 50 ms CPU against microseconds for the matching. No further profiling is needed.

## Goal-Alignment Note

- **Success criterion:** a performance report on the branch, structured per the performance-reviewer skill, returned as the final message and not saved to a file, within 20 minutes.
- **Answered:**
  - Growth of the new regex: linear, by argument and by probe.
  - Its cost on normal commands and on the whole hook.
  - The cost of the longer message.
- **Out of scope:** what the guard should stop, false-stop counts, and the accuracy of the docs. I did not re-run the bats tests or re-time them, because a full run is using the worktree.
- **Escalate:** nothing.

I changed nothing in the worktree, and the probe ran to completion under `timeout`. It is `/tmp/claude-1000/s/197459234517/scratchpad/2026-12-23-guard-redirect-no-space/perf3/bench.py`.
