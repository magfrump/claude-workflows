Commit: cb15b987

# Performance Review — test/no-early-exit-pipes (confirming pass)

**Scope:** `git diff main...HEAD`; the only executable change is `test/cc-isolated-functions.bats` (26 changed lines). Files under `docs/` have no runtime cost.
**Date:** 2026-12-29
**Based on:** the fact-check summary in the shared review block (three runs; 0 Incorrect, 0 Stale). I read that summary, not the full reports or the earlier pass's reviews.

### Data Flow and Hot Paths

Twelve searches in one bats file change from `echo|printf … | grep -q` to `grep -q … <<< …`. This is a cold path: it runs only when the test suite runs, never in the launcher.

- **Call count:** about 30 searches per run of the file. The PAYLOAD test does 5 (host tools) + 11 (PAYLOAD items, less the two skipped) + 5 (Dockerfile COPY lines) = 21. The other nine searches run once each.
- **Text size:** about 100 to 300 bytes, per the fact-check summary. The loops are bounded by hand-maintained lists.

**Measured cost:** I ran a scratch micro-benchmark on this machine (bash 5.2.15, a 13-line text, `grep -qx` matching the last line, 1,000 searches per sample, three samples each). Other agents may have been running at the same time.

| Form | Seconds per 1,000 searches |
|---|---|
| pipe | 0.967, 0.962, 0.991 |
| here-string | 0.776, 0.915, 1.064 |

Both forms cost about 1 ms per search and the ranges overlap, so I claim no speedup and no slowdown. At about 30 searches, the whole affected cost is roughly 30 ms per run of the file in either form.

### Findings

No findings.

The known caveat, that a large here-string whose temp file cannot be written reads as "no match", is a correctness matter already recorded by the fact-check. At these text sizes it has no performance side.

### Endorsements (evidence-gated)

- The searches in the PAYLOAD test reuse `enf` and `host`, which are captured once before the loops, so the change does not move list generation into a loop. `[read: test/cc-isolated-functions.bats, the PAYLOAD test whole; devcontainer-config/cc-isolated.sh:146-169, 217-223]`

### Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| — | No findings | — | — | — |

### Overall Assessment

The change is performance-neutral at its real scale: a few dozen searches over a few hundred bytes, in a cold test path. The benchmark shows no meaningful difference between the two forms. Nothing needs fixing, and no further profiling is warranted. This review covers cost only, not whether the searches are correct.

**Legibility-target:** for-orchestrator-synthesis (applies to the whole report, as there are no individual findings)

## Goal-Alignment Note
- Success criterion (restated verbatim): "a performance review returned as your final message, structured per the performance-reviewer skill."
- Answered: yes. The full branch diff was reviewed at cb15b987, with zero findings. Nothing was written in the repository; the benchmark script is in the assigned scratch directory.
- Out of scope: correctness of the searches and of the research doc's audit; the `memory_review` fault in `devcontainer-config/cc-isolated.sh`; the full bats suite, which I did not run.
- Escalate: nothing new. The `memory_review` fault is already escalated in the shared block.
