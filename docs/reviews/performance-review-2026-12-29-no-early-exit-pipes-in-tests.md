Commit: 7ff7a8da

# Performance Review

**Scope:** `git diff main...HEAD` on `test/no-early-exit-pipes` (one bats file, one research doc)
**Date:** 2026-12-29
**Based on:** the fact-check summary in the shared review block (0 Incorrect, 0 Stale, 20 Verified, 4 Mostly accurate, 1 Unverifiable)

### Data Flow and Hot Paths

The branch changes 12 searches in `test/cc-isolated-functions.bats` from `writer | grep -q X` to `grep -q X <<< "$text"`. The path is cold: this is test code, run once per suite run.

- **Frequency:** nine searches run once each. The other three sit in loops in the PAYLOAD test, over fixed lists kept in the repo: 5 host tools, about a dozen PAYLOAD items and at most 5 Dockerfile `COPY` lines. That makes a few dozen searches per suite run at most.
- **Text size:** I ran `enforcement_files` and `host_tool_files` outside the test fixture, and they gave 96 bytes (6 lines) and 69 bytes (5 lines). The fixture's `egress/` and `claude-home/` entries add to the first figure.

**Cost, measured here:** bash 5.2.15, 1,000 searches of the 96-byte list per run, three runs of each form.

| Form | Run 1 | Run 2 | Run 3 |
|---|---|---|---|
| `echo … \| grep -q` | 2.012 s | 2.056 s | 2.022 s |
| `grep -q … <<<` | 1.956 s | 1.904 s | 2.302 s |

Both forms cost about 2 ms per search. The spread between runs is larger than any difference between the forms, so this shows neither a speed-up nor a slowdown.

### Findings

No findings.

### Endorsements (evidence-gated)

- The loops in the PAYLOAD test keep the same bounds and the same number of searches; only the way text reaches `grep` changed. `[read: test/cc-isolated-functions.bats, the PAYLOAD test, whole, with its callees enforcement_files and host_tool_files in devcontainer-config/cc-isolated.sh]`

### Summary Table

| # | Finding | Severity | Location | Confidence | Legibility-target |
|---|---------|----------|----------|------------|---|
| – | None | – | – | – | – |

### Overall Assessment

Nothing here needs a performance change before landing. The edit is a constant-factor swap on a cold test path, with small inputs and fixed loop bounds, and the two forms cost the same within noise. No further profiling is needed. I did not time the full suite or rerun it.

## Goal-Alignment Note
- Success criterion (restated verbatim): a performance review returned as your final message, structured per the performance-reviewer skill.
- Answered: yes. No performance findings on the full branch diff; the cost of both search forms was measured, not assumed.
- Out of scope: correctness of the `pipefail` fix, completeness of the audit in the research doc, and the scripts under test.
- Escalate: nothing new from this review. The `memory_review` fault is already escalated by the fact-check.
