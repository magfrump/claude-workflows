# Performance Review: fix/loops-stuck-on-approval (pass 3, full branch)

**Commit:** c6514336

**Commit:** c6514336
**Scope:** `git diff refs/heads/main...HEAD` (merge base ecc696df)
**Date:** 2026-12-23
**Based on:** the fact-check summary in critic-brief3.txt, the branch diff of hooks, guides, tests and run scripts, the whole of `hooks/guard-trusted-writes.py`, and the research doc

### Data Flow and Hot Paths

**Hot path: the guard.** It runs as a new python3 process on every Bash, Edit, Write and MultiEdit call. The branch adds one string constant, one `data.get("agent_id")` on the soft Bash branch, and one `.format` when it refuses. It adds no import, file read, regex or loop. The refusal exits before `fetch_summary`, so it skips the marker-tail read (up to 64 KiB) that the main-thread ask makes.

I timed the merge-base guard against HEAD. Each case had 40 interleaved runs, with HOME and the taint directory in scratch and a 1,000-line marker.

| Case | Base, median (min) ms | HEAD, median (min) ms |
|---|---|---|
| Ordinary command, no opinion | 70.1 (49.0) | 67.0 (51.8) |
| Soft command, main thread (asks in both) | 69.7 (55.5) | 72.3 (51.8) |
| Soft command, subagent | 76.4 (57.2), asks | 73.5 (55.2), denies |

Load average was 16 to 31 on 16 CPUs. Read these as "no difference visible above the noise", not as exact costs.

**Refusal size.** The refusal is now 1,213 characters, up from 1,072 in pass 2. The ask is 565 in the same setup. The text is sent only on a refusal, and the stored replay has 23 soft Bash asks in 3,465 calls. The larger cost is the extra turn per refusal, which the research doc already states.

**Cold paths.** I read these and did not time them.
- `test/hooks/guard-subagent-deny.bats` starts one guard process per assertion, so it grows linearly with the number of shapes.
- `replay.py.txt` is run by hand. It starts one process per call, six at a time, reads transcripts line by line, and keeps only the inputs of the four tools.

### Findings

No findings.

**Coverage note: the guard's older write regex is quadratic on long single lines, and the branch does not change that**
- **Severity:** Informational. It is not a row against this branch.
- **Classification:** Macro (quadratic) / hot path. Informational because it predates the branch and I know of no real command of this shape.
- **Location:** `hooks/guard-trusted-writes.py:620`
- **Evidence** (one alternative of `WRITE_PRIMITIVE`, excerpt truncated): `r"|\b(python[0-9.]*|node|perl|ruby)\b[^\n]*\s-[ce]\b"  # inline interpreters`
- **Move:** asymptotic behavior
- **Confidence:** High on the growth, Low that it occurs in practice
- **Legibility-target:** for-orchestrator-synthesis
- **Baseline:** 12,125 ms median of 3 for one guard call at HEAD, on a single 128 KiB line of repeated `python ` with no write in it (bench3.py, this review)

For each interpreter name, the pattern scans the rest of the line for ` -c` or ` -e`. Pass 2 noted the shape but had not timed it. My figures are:

| Line length | Base ms | HEAD ms |
|---|---|---|
| 8 KiB | 131 | 138 |
| 32 KiB | 1,233 | 1,107 |
| 128 KiB | 13,602 | 12,125 |

The input is synthetic. It needs thousands of interpreter names on one line, and a newline ends the scan, so ordinary multi-line heredocs do not reach it.

**Recommendation:** change nothing in this branch. If the unit the research doc already suggests for the `node -c` misread is built, bound this scan in the same change, since the same pattern feeds the hard rules.

### Endorsements

- The subagent refusal does not read the fetch log: `emit("deny", ...)` comes before the only `fetch_summary` call in `soft_gate`, and `emit` exits. `[read: hooks/guard-trusted-writes.py:197-202,258-276,298-318]`
- The branch adds no measurable time per guard call on the three Bash cases above. Route: code-fact-check. `[unverified — submitted as claim]`

### Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| – | none against the branch (one coverage note on older code) | – | – | – |

### Overall Assessment

I found no performance reason to hold this branch. The hot path gains only constant-time work, and a fresh side-by-side timing at c6514336 shows no slowdown above the noise. Pass 2's fixes lengthened the refusal by 141 characters, which is negligible at the measured refusal rate. The one scaling weakness I measured is in an older regex and behaves the same on main. No further profiling is needed for this change.

I changed nothing in the checkout. `git status` there shows four modified fact-check reports under `docs/reviews/`, none of them mine. The timing script is `/tmp/claude-1000/s/756918319133/scratchpad/2026-12-23-loops-stuck-on-approval/perf3/bench3.py`.

## Goal-Alignment Note

- **Success criterion:** "a performance review in the skill's format, returned as your final message."
- **Answered:** the guard's cost per call against the merge base (measured), the refusal's size (measured), the older regex's growth (measured on synthetic input), and the test file's and replay script's scaling (by reading).
- **Out of scope:** the wording findings already in the fact-check and earlier passes, the no-space redirect gap (security), and timing of the Edit, Write and MultiEdit path, whose classification code the branch does not change.
- **Escalate:** nothing.
