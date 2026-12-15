Commit: e55f1399

# Performance Review: research/probe-rerun-2-1-348 (final confirming pass)

**Scope:** full branch diff `git diff refs/heads/main...HEAD` at e55f1399, with the delta since pass 1 (f076bc36..e55f1399) checked line by line
**Date:** 2026-12-15
**Based on:** the final code-fact-check (k=3, merged; attention items supplied by the orchestrator) and the pass-1 rubric `docs/reviews/code-review-rubric-2026-12-15-research-probe-rerun-2-1-348.md` (C4-C6)

## Data Flow and Hot Paths

The branch adds research only. It has six probe wrappers under `runs/probe-rerun-2-1-348-2026-12-15/tools/` and five post-processing helpers. Seven harness files sit under `harness/`. There are the committed `results/`, one new review probe (`review/hook-home-probe.sh.txt` plus its output), the research doc and review artifacts. Every script is stored as `.txt`, and nothing in the repo executes it.

**What changed since pass 1:** `git diff --quiet f076bc36 HEAD -- runs/probe-rerun-2-1-348-2026-12-15/{tools,harness,results}` exits 0, so no probe script, harness file or result changed. The delta has four parts: research-doc text (472e287d), the review artifacts, the brief's status line, and `review/hook-home-probe.sh.txt`. That probe feeds five commands to `hooks/auto-approve-allowed-commands.sh`, each under `timeout 30`, with no session and no model. Its worst case is 150 s, and it is not a performance concern.

**Path temperature: cold everywhere.** These are one-off manual probes. The largest is the re-test: 32 `run-all.sh` probes plus 22 corpus groups, or 54 sessions (`results/retest/envelopes.txt`). No code here is on a request path or runs on a schedule. By the calibration matrix, every finding starts at Low or Informational.

Measured inputs (this pass, at e55f1399): the branch's `results/` hold 213,972 bytes (`cat | wc -c`, the same as pass 1). The full branch diff is 405,127 bytes, up from 290,637 at pass 1, mostly because the review artifacts were added.

## Findings

#### 1. Edit-deny results duplicate the 2.1.347 copies already on main (~120 KB, 56% of the branch's results)

**Severity:** Low
**Location:** `runs/probe-rerun-2-1-348-2026-12-15/results/edit-deny/run-all.txt:1-914`, `results/edit-deny/hook-logs.txt:1-159`, `results/edit-deny/check.txt:1-72`
**Move:** Trace the memory lifecycle (permanent storage) / Price the deployment environment (repo size)
**Classification:** Macro (whole-file duplication, permanent in git history) / Cold path (one-off research output)
**Confidence:** High
**Baseline:** 119,950 bytes of the branch's 213,972 bytes of results (56%), measured with `du -cb` at e55f1399
**Legibility-target:** owner deciding whether to slim the branch before self-merge

Evidence (verbatim, `results/edit-deny/compare-vs-2.1.347.txt:1`):

> `run-all: lines 2.1.347=914 2.1.348=914; differ at 70 columns: 0; differ at full width: 0 (plus 54 that differ only by where the 220-character cut fell)`

These files are unchanged since pass 1. Rubric row C4 records this as Won't-Fix: the brief asks for raw outputs, and the doc cites `run-all.txt` lines for the version. That is a defensible provenance choice. The cost is a one-time ~120 KB against a `runs/` tree that is already about 31 MB (pass-1 measurement). This finding is carried forward for the record and does not block merge.

**Recommendation:** None beyond the recorded Won't-Fix.

#### 2. Nested-timeout orphan and unrecorded truncation remain in the wrappers; now documented

**Severity:** Informational (Low at pass 1; downgraded because it is now documented, and the scripts are one-off and unexecuted)
**Location:** `runs/probe-rerun-2-1-348-2026-12-15/tools/rerun-retest.sh.txt:17-18`, `tools/rerun-editdeny.sh.txt:21-22`; note at `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:129`
**Move:** Trace the resource lifecycle (process lifecycle) / Count the hidden multiplications (time budget)
**Classification:** Macro (the shared cap does not scale with the probe count) / Cold path (manual re-run)
**Confidence:** High for the mechanism, which the final fact-check executed and verified: the inner `timeout` survives and is re-parented to PID 1. Low for whether a cap is ever reached.
**Baseline:** no baseline available — flagged as speculative
**Legibility-target:** whoever re-runs the probes against the next Claude Code release

Evidence (verbatim):

> `rerun-retest.sh.txt:17` `timeout 600 ./run-all.sh > "$RES/run-all.txt" 2>&1`
> `rerun-editdeny.sh.txt:21` `timeout 900 ./run-all.sh > "$RES/run-all.txt" 2>&1`
> doc:129 "Each wrapper's outer `timeout` does not stop a nested `timeout` child, and its exit status goes only to the wrapper's stdout, so a cut run would leave an orphan and no trace in `results/`: check `ps` afterwards and keep the wrapper's output."

The scripts are unchanged. On the re-test side, 32 probes, each capped at 250 s, share one 600 s cap. On the Edit-deny side, 30 probes, each capped at 250 s, share one 900 s cap (`runs/edit-deny-probe-2026-12-15/harness/run-all.sh.txt:18`). A cap that fires leaves the in-flight probe's process tree running for up to 250 s, and `results/` does not show that the run was cut. The 472e287d note covers both wrappers and tells the next person what to check. For probes that nothing runs, that is a proportionate fix (rubric C5: Fixed). The 2.1.348 passes completed (`results/retest/run-all.txt:178` ends with the closing version line), so this pass is not affected.

A related doc-accuracy item, cross-referenced from the fact-check and not a new performance finding: doc:33 says the bare `claude --version` reads bounded only by an outer cap are "Three". The Edit-deny harness adds two more, at `runs/edit-deny-probe-2026-12-15/harness/run-all.sh.txt:15` and `:45` (`claude --version`), bounded only by `timeout 900`. That makes the performance exposure the same as at `run-all.sh:6,47`: a hang there is capped by the outer timeout, and its only cost is wall-clock time.

**Recommendation:** Optional, for the next re-run: append the exit status to `$RES/run-all.txt` and size or drop the outer cap. When doc:33 is corrected for the fact-check, add the edit-deny pair and its 900 s bound.

#### 3. Corpus loop has no overall cap (~1.9 h worst case)

**Severity:** Informational
**Location:** `runs/probe-rerun-2-1-348-2026-12-15/tools/rerun-retest.sh.txt:23,27-31`
**Move:** Ask "what's the size of N?"
**Classification:** Micro (each group has its own bound) / Cold path (manual run)
**Confidence:** High for the arithmetic, Low for the practical impact
**Baseline:** no baseline available — flagged as speculative
**Legibility-target:** whoever re-runs the probes

Evidence (verbatim, `:29`): `  QPP_TIER=user timeout 250 ../harness/run-probe.sh "c-$g" "groups/$g.settings.json" "groups/$g.cmds.json" > /dev/null \`

Worst case: 30 + 600 + 600 + 22 × 250 + 30 = 6,760 s (about 1.9 h). The job is bounded, and failed groups are logged to `corpus-groups-failed.txt`. This is unchanged from pass 1, and rubric C6 records it as Won't-Fix.

**Recommendation:** None.

#### 4. `fakeapi-log.py` re-logs every earlier user message on each request (O(n²) records, n ≤ 3)

**Severity:** Informational
**Location:** `runs/probe-rerun-2-1-348-2026-12-15/harness/fakeapi-log.py.txt:96-121`
**Move:** Count the hidden multiplications
**Classification:** Micro / Cold path
**Confidence:** High
**Baseline:** no baseline available — flagged as speculative
**Legibility-target:** whoever reuses the fake API for longer sessions

Evidence (verbatim, `:98`): `        for k, m in enumerate(msgs):`

Unchanged since pass 1, and rubric C6 records it as Won't-Fix. With 2-3 requests per session the cost is negligible.

**Recommendation:** None for this branch.

## Endorsements

- The fake-API port wait is bounded at 50 × 0.1 s. A missing port exits through `|| exit 1`, and the `EXIT` trap then stops the server. `[read: runs/probe-rerun-2-1-348-2026-12-15/tools/cr-fake.sh.txt:16,27-34; cr-registry.sh.txt:16,20-23; modgap-deny-fake.sh.txt:17,58-61]`
- `cr-fake.sh`'s `start_api` stops the previous server before it starts the next, so at most one server runs at a time. `[read: runs/probe-rerun-2-1-348-2026-12-15/tools/cr-fake.sh.txt:16,27-34,76-86]`
- The new review probe bounds each of its five hook invocations with `timeout 30` and starts no session or server. `[read: runs/probe-rerun-2-1-348-2026-12-15/review/hook-home-probe.sh.txt:11-14]`
- The nested-timeout orphan is real: the inner `timeout` survives the outer kill and is re-parented to PID 1. The doc's re-run note now states this. `[fact-check: final pass, nested-timeout orphan — executed and verified]`

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | Edit-deny results duplicate main's 2.1.347 copies (~120 KB); Won't-Fix recorded | Low | `results/edit-deny/run-all.txt:1-914` (+ `hook-logs.txt`, `check.txt`) | High |
| 2 | Nested-timeout orphan and unrecorded truncation remain, now documented at doc:129; doc:33 omits the edit-deny pair of bare `--version` reads | Informational | `tools/rerun-retest.sh.txt:17-18`, `tools/rerun-editdeny.sh.txt:21-22` | High (mechanism) |
| 3 | Corpus loop has no overall cap (~1.9 h worst case) | Informational | `tools/rerun-retest.sh.txt:23,27-31` | High |
| 4 | Fake API re-logs earlier user messages (O(n²), n ≤ 3) | Informational | `harness/fakeapi-log.py.txt:96-121` | High |

## Overall Assessment

The performance posture is unchanged and sound for one-off research probes. No probe script, harness file or result changed after pass 1. The fix round changed the doc, and its re-run note now covers the one lifecycle risk that mattered (C5, the nested-timeout orphan, which the fact-check executed and verified). With that documented, it drops to Informational. The only Low is the ~120 KB of duplicated edit-deny output, an owner provenance choice already recorded as Won't-Fix. No finding blocks self-merge. Nothing needs profiling. Timing one future re-run would supply the baseline that every speculative finding here lacks.

## Goal-Alignment Note

Success criterion, restated verbatim: "a markdown report saved to /workspace/.worktrees/wt-2026-12-15-probe-rerun-2-1-348/docs/reviews/performance-review-2026-12-15-probe-rerun-2-1-348.md (overwrite the pass-1 file in place), structured per the performance-reviewer skill, with `Commit: e55f1399` at the top."

This report overwrites the pass-1 file at that path and starts with `Commit: e55f1399`. It follows the skill's structure: header, data flow and hot paths, findings with baselines, evidence-tagged endorsements, summary table and overall assessment. It serves the user's goal of reviewing `research/probe-rerun-2-1-348` before self-merge.
