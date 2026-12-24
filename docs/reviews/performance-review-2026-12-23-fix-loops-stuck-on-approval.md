# Performance Review: fix/loops-stuck-on-approval (confirming pass)

**Commit:** e5a0d1c2

**Scope:** branch diff `refs/heads/main...HEAD` at e5a0d1c2a
**Date:** 2026-12-23
**Based on:** the merged fact-check summary in critic-brief2.txt, shared-p2.txt, and the whole of `hooks/guard-trusted-writes.py`

### Data Flow and Hot Paths

**Hot path: the guard.** It runs as a new python3 process on every Bash, Edit, Write and MultiEdit call.
- The branch adds no import, file read, regex or loop. It adds one string constant at module level, one `data.get("agent_id")` on the soft Bash branch, and one `.format` when it refuses.
- The subagent refusal exits before `fetch_summary`, so it skips the read of up to 64 KiB from the marker that the main-thread ask does.

I timed the merge-base guard (ecc696df) against HEAD. Each figure is the median of 60 interleaved runs per case, with HOME and the taint directory in scratch and a 1,000-line marker.

| Case | Base, median (min) ms | HEAD, median (min) ms |
|---|---|---|
| Ordinary command, no opinion | 85.1 (58.2) | 82.4 (56.1) |
| Soft command, main thread | 93.0 (55.4) | 95.8 (55.4) |
| Soft command, subagent | 93.8 (51.7), asks | 82.1 (55.2), denies |

The machine was busy (load average 44 on 16 CPUs), so treat these as "no difference visible above the noise", not as exact costs. Bare `python3 -c pass` took a median of 32.5 ms in the same run, so interpreter start is a large share of each call.

**Refusal size.** The text is 1,072 characters (1,190 bytes of JSON), against 565 characters for the ask in the same setup. It is sent only on a refusal. The stored replay shows 23 soft Bash asks among the 3,465 calls first measured. The larger cost is the extra model turn per refusal, which the research doc already states. It replaces waits of 10 to 87 minutes for 12 of those commands.

**Cold path: the test file.** Its 8 cases passed in 12.5 s wall time under that load (9.5 s user). The slowest case took 4.8 s: 14 real-write shapes, each run for both callers. Its cost is one guard process plus `jq` calls per assertion, and it grows linearly with the number of shapes.

**Cold path: `replay.py.txt`.** It is run by hand and starts one process per call, six at a time.
- 4,191 calls at about 82 ms each come to roughly one minute. That is derived from my timing; I did not run the script.
- It does not hold whole transcripts in memory. It reads them line by line (`for line in path.open(...)`, line 45) and keeps only the Bash, Edit, Write and MultiEdit request blocks. Memory therefore grows with the size of those inputs, not with transcript size.

### Findings

No findings.

Coverage notes (Legibility-target: for-orchestrator-synthesis):
- `WRITE_PRIMITIVE` has open-ended `[^\n]*` parts that could backtrack on very long single lines. The branch does not touch it, and I did not time such input.
- `replay.py.txt` sets no timeout on its guard subprocess. For a hand-run script I do not count this as a finding.

### Endorsements

- The subagent refusal does not read the fetch log: `emit("deny", ...)` comes before the only `fetch_summary` call in `soft_gate`, and `emit` exits. `[read: hooks/guard-trusted-writes.py:195-200,294-314]`
- The branch adds no measurable time per guard call on the three Bash cases above. Route: code-fact-check. `[unverified — submitted as claim]`

### Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| – | none | – | – | – |

### Overall Assessment

I found no performance reason to hold this branch. The hot path gains only constant-time work, and the side-by-side timing shows no slowdown above the noise on a loaded machine. Refusals are rare, and the longer text is small next to the extra turn each one costs. The test file and the replay script both scale linearly and are not on the hot path. No further profiling is needed for this change.

I changed nothing in the checkout. `git status` there showed one modified and three untracked fact-check reports under `docs/reviews/`, none of them mine. The timing script is `/tmp/claude-1000/s/756918319133/scratchpad/2026-12-23-loops-stuck-on-approval/perf2/bench.py`.

## Goal-Alignment Note

- **Success criterion:** "a performance review in the skill's format, returned as your final message."
- **Answered:** the guard's cost per call (measured against the merge base), the refusal's size, the test file's run time, and the replay script's process count and memory use (by reading).
- **Out of scope:** the wording and accuracy findings already in the fact-check and pass 1; the guard's older regexes; timing of the Edit, Write and MultiEdit path, whose classification code the branch does not change.
- **Escalate:** nothing.
