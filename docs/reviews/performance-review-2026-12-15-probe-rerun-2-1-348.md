Commit: f076bc36

# Performance Review: research/probe-rerun-2-1-348 (loop pass 1)

**Scope:** branch diff `git diff refs/heads/main...HEAD` (main = ded8a10e), with most attention on `runs/probe-rerun-2-1-348-2026-12-15/tools/*.txt`, `harness/*.txt` and the sizes of the committed `results/`
**Date:** 2026-12-15
**Based on:** `docs/reviews/code-fact-check-report-2026-12-15-research-probe-rerun-2-1-348.md` (k=1, 33 claims), plus two process-lifecycle probes run for this review (described under Finding 2)

## Data Flow and Hot Paths

The branch adds research only. Six wrapper scripts (`tools/rerun-retest.sh`, `rerun-editdeny.sh`, `modgap-load.sh`, `modgap-deny-fake.sh`, `cr-fake.sh`, `cr-registry.sh`) each create a temp workdir and run Claude Code 2.1.348 under `timeout`. They use either a logged-out temp config or a local fake Messages API (`harness/fakeapi-log.py`, a `ThreadingHTTPServer` on 127.0.0.1, started in the background and stopped by an `EXIT` trap). Helpers (`assemble.sh`, `compare-editdeny.sh`, `extract.py`, `normalize.py`, `modgap-guard.py`) post-process small text files. Every file is stored with a `.txt` suffix and nothing in the repo runs them.

**Path temperature: cold everywhere.** These are one-off manual probes. The largest is the re-test: 32 `run-all.sh` probes plus 22 corpus groups, for 54 sessions (`results/retest/envelopes.txt`, 54 lines). Each fake-API session issues at most a handful of scripted tool calls. Nothing here is a request path or runs on a schedule. By the skill's calibration matrix, every finding below starts at Low or Informational. The real costs are permanent repo bytes and the wall-clock and process lifecycle of a later manual re-run.

Measured inputs (this review, `wc -c` and `cmp` at f076bc36): the branch's `results/` total 213,972 bytes, and the whole diff is 290,637 bytes. The repo's `runs/` is already 31 MB (`du -sh`).

## Findings

#### 1. Edit-deny results duplicate the 2.1.347 copies already on main (about 120 KB, 56% of the branch's results)

**Severity:** Low
**Location:** `runs/probe-rerun-2-1-348-2026-12-15/results/edit-deny/run-all.txt:1-914`, `results/edit-deny/hook-logs.txt:1-159`, `results/edit-deny/check.txt:1-72`
**Move:** Trace the memory lifecycle (permanent storage) / Price the deployment environment (repo size)
**Classification:** Macro (whole-file duplication, permanent in git history) / Cold path (one-off research output)
**Confidence:** High
**Baseline:** 119,950 bytes of the branch's 213,972 bytes of results (56%), measured with `wc -c` at f076bc36. `hook-logs.txt` is byte-identical to `runs/edit-deny-probe-2026-12-15/results/hook-logs.txt` (`cmp` exit 0).
**Legibility-target:** owner deciding whether to slim the branch before self-merge

Evidence (verbatim, `results/edit-deny/compare-vs-2.1.347.txt:1-3`):

> `run-all: lines 2.1.347=914 2.1.348=914; differ at 70 columns: 0; differ at full width: 0 (plus 54 that differ only by where the 220-character cut fell)`
> `check: lines 2.1.347=72 2.1.348=72; differ at 70 columns: 0; differ at full width: 0 ...`
> `hook-logs: lines 2.1.347=159 2.1.348=159; differ at 70 columns: 0; differ at full width: 0 ...`

The branch's own comparison tool finds no substantive difference between these three files and the 2.1.347 copies already on main. Committing them adds about 120 KB to git history permanently, because git stores the 110,687-byte `run-all.txt` as a new blob and delta compression only shrinks the packed size. The cost is one-time and small next to the 31 MB `runs/`, which is why this is Low and does not block. It is still most of what this branch adds. The research doc cites `results/edit-deny/run-all.txt` lines 1 and 914 for the version (doc line 24), so dropping the file would require changing that citation.

**Recommendation:** Optional. Keep `compare-vs-2.1.347.txt`, and keep the first and last lines of `run-all.txt` (or a `version-lines.txt`) as evidence of the version. Drop the byte-identical `hook-logs.txt`, and either drop the two near-identical files or note that `tools/rerun-editdeny.sh` regenerates them. If the owner wants the full record kept, that is defensible for research provenance: just record the choice.

#### 2. An outer `timeout 600` that fires leaves the in-flight probe orphaned, the truncation is not recorded, and 32 probes share the 600 s

**Severity:** Low
**Location:** `runs/probe-rerun-2-1-348-2026-12-15/tools/rerun-retest.sh.txt:17-18`, `harness/run-all.sh.txt:6-8,46-47`; the same pattern at `tools/rerun-editdeny.sh.txt:21-22` (900 s)
**Move:** Trace the resource lifecycle (process lifecycle) / Count the hidden multiplications (time budget)
**Classification:** Macro (the budget does not grow with the probe count; orphaned process trees) / Cold path (manual re-run)
**Confidence:** Medium. The orphan mechanism was confirmed by a probe. Whether 600 s is ever reached is not known.
**Baseline:** no baseline available — flagged as speculative (the committed outputs have no per-probe or total wall-clock times)
**Legibility-target:** whoever re-runs the probes against the next Claude Code release

Evidence (verbatim):

> `rerun-retest.sh.txt:17` `timeout 600 ./run-all.sh > "$RES/run-all.txt" 2>&1`
> `rerun-retest.sh.txt:18` `echo "run-all exit: $?"`
> `run-all.sh.txt:8` `  timeout 250 ./run-probe.sh "$@" >/dev/null || { echo "ABORT: probe $1 failed" >&2; exit 1; }`
> `run-all.sh.txt:46` `for n in p8-nohook p8-ask p8-ask-nodeny p8-allow p8-realhook; do QPP_TIER=user QPP_FIXTURES=1 r "$n" "$n.json" p8-cmds.json; done`

Three problems combine:

- **Budget.** `run-all.sh` runs 32 probes (32 `== ` headers in `results/retest/run-all.txt`), each allowed 250 s, under one 600 s cap. The cap allows an average of 18.75 s per probe. This branch's P8 block adds five probes to the same cap. The fact-check report (Claim 5) adds that the two bare `claude --version` calls at `run-all.sh:6` and `:47` are bounded only by this cap.
- **Orphans.** GNU `timeout` puts its child in a new process group and signals that group. A nested `timeout 250` makes its own group, so the outer kill does not reach it. I confirmed this with a probe: `timeout 1 ./outer.sh` (whose body is `timeout 20 sleep 18`) returned rc=124 and left `sleep 18` running (`pgrep` showed PID 1851310; I then stopped it by PID). In the real harness, the in-flight `run-probe.sh`, its fake API and its Claude Code session would outlive `run-all.sh` for up to 250 s. The 2.1.347 doc already concedes this for the original harness (`research-2026-12-15-permission-premises-retest.md:39`: "A run killed by the outer `timeout` is the exception: it can leave the temp dir and an orphaned session"). Meanwhile `rerun-retest.sh` moves on to `bats` and the corpus groups, so the orphan overlaps them.
- **No record.** On truncation, `run-all.txt` just stops, and the `run-all exit: 124` line goes only to the wrapper's stdout. The fact-check report (Claim 3b) found that stdout is not committed, so a truncated pass would not be visible in `results/`.

The 2.1.348 pass evidently completed: `results/retest/run-all.txt:178` ends with the closing `2.1.348 (Claude Code)` line. So this is a risk for the next re-run, not a defect in this one.

A second, smaller lifecycle probe showed that a single-level `timeout` does run the script's `EXIT` trap and also kills a background server in the same group: rc=124, `trapran` logged, server PID gone. So `cr-fake.sh`, `cr-registry.sh` and `modgap-deny-fake.sh`, which have no outer `timeout`, are not affected (see Endorsements).

**Recommendation:** In `rerun-retest.sh`, size the outer cap to the probe count (for example `timeout $((32*60))`), or drop it and rely on the per-probe 250 s. Write the exit status into `$RES`, for example `echo "run-all exit: $?" >> "$RES/run-all.txt"`, so a truncated pass is visible. Wrapping `claude --version` at `run-all.sh:6,47` in `timeout 30` matches the other scripts. Recording the wall-clock time per pass (`date +%s` before and after) would give the next re-run the baseline this finding lacks.

#### 3. Worst-case wall time of `rerun-retest.sh` is about 1.9 h, with no overall cap on the corpus loop

**Severity:** Informational
**Location:** `runs/probe-rerun-2-1-348-2026-12-15/tools/rerun-retest.sh.txt:23,27-31`
**Move:** Ask "what's the size of N?"
**Classification:** Micro (a per-group bound exists) / Cold path (manual run)
**Confidence:** High for the arithmetic, Low for the practical impact
**Baseline:** no baseline available — flagged as speculative
**Legibility-target:** whoever re-runs the probes

Evidence (verbatim, `rerun-retest.sh.txt:29`): `  QPP_TIER=user timeout 250 ../harness/run-probe.sh "c-$g" "groups/$g.settings.json" "groups/$g.cmds.json" > /dev/null \`

Each of the 22 corpus groups (`results/retest/corpus-plan.txt`: "groups: 22") is capped at 250 s, but the loop as a whole has no cap. The worst case is 30 + 600 + 600 (`bats`) + 22 × 250 + 30 = 6,760 s, about 1.9 h, if every group hangs to its timeout. A failed group is recorded in `corpus-groups-failed.txt` and the loop continues, so a run with every group failing would still be visible afterwards. This is a property of a bounded manual job, not a hang.

**Recommendation:** None required. If re-runs become routine, stop the loop after the first group timeout (rc 124), since one hang usually means the rest will hang too.

#### 4. `fakeapi-log.py` re-logs every earlier user message on each request (quadratic log growth per session)

**Severity:** Informational
**Location:** `runs/probe-rerun-2-1-348-2026-12-15/harness/fakeapi-log.py.txt:96-121`
**Move:** Count the hidden multiplications
**Classification:** Micro (records of at most about 420 bytes) / Cold path (a few requests per session)
**Confidence:** High
**Baseline:** no baseline available — flagged as speculative
**Legibility-target:** whoever reuses `fakeapi-log.py` for a longer scripted session

Evidence (verbatim, `:98` and `:112`): `        for k, m in enumerate(msgs):` / `            log({"kind": "user-msg", "index": k, "chars": len(t),`

Every POST re-scans the whole conversation and appends one `user-msg` record for each user turn, so a session of n requests writes O(n²) records. The `report()` reader in `cr-fake.sh:47-50` copes by keeping the last record per index ("the last request holds every message"). With the scripted lists used here (at most one Skill call), n is 2 or 3, and each record's `head` and `tail` fields are capped at 160 and 240 characters. The cost is negligible at this scale and only matters if the fake is reused for long sessions.

**Recommendation:** None for this branch. If it is reused, log only `msgs[-1]`, or log once per index.

## Endorsements

- The port wait in each fake-API wrapper is bounded at 50 × 0.1 s. If no port appears, `PORT=$(cat ...) || exit 1` exits, and the `EXIT` trap then stops the server. `[read: runs/probe-rerun-2-1-348-2026-12-15/tools/cr-fake.sh.txt:16,27-34; cr-registry.sh.txt:16,20-23; modgap-deny-fake.sh.txt:17,58-61]`
- `cr-fake.sh`'s `start_api` stops the previous mode's server before it starts the next, so the script runs at most one server at a time and the trap's single `$SRV` covers the last one. `[read: runs/probe-rerun-2-1-348-2026-12-15/tools/cr-fake.sh.txt:16,27-34,76-86]`
- The claim that a single-level `timeout` or signal on these wrappers runs their `EXIT` trap and stops the background fake API, leaving no server behind, was tested here with a stand-in script (`sleep` as the server), not with the real fake API. `[unverified — submitted as claim]`
- Every `claude -p` session in the `tools/` wrappers has its own `timeout`: 120 s (`cr-fake`, `cr-registry`, `modgap-deny-fake`) or 180 s (`modgap-load`'s `cc()`). The only `claude` calls that rely on an outer cap alone are the two in `run-all.sh` noted in Finding 2. `[fact-check: claim 5 — mostly accurate]`

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | Edit-deny results duplicate the copies on main (~120 KB, 56% of results) | Low | `results/edit-deny/run-all.txt:1-914`, `hook-logs.txt`, `check.txt` | High |
| 2 | An outer `timeout 600` that fires orphans the in-flight probe; truncation not recorded; 32 probes share 600 s | Low | `tools/rerun-retest.sh.txt:17-18`, `harness/run-all.sh.txt:6-8,46-47` (also `rerun-editdeny.sh.txt:21-22`) | Medium |
| 3 | Corpus loop has no overall cap (worst case ~1.9 h) | Informational | `tools/rerun-retest.sh.txt:23,27-31` | High |
| 4 | Fake API re-logs every earlier user message on each request (O(n²) records) | Informational | `harness/fakeapi-log.py.txt:96-121` | High |

Out of scope for this critic, noted so they are not lost: `modgap-load.sh.txt:39` inherits `CLAUDE_CONFIG_DIR` (isolation, fact-check Claim 5). `cr-fake.sh` and `cr-registry.sh` do not `mkdir -p "$BASE"`, so after the doc's "edit the `BASE=` line" step their `mktemp` fails at once unless the directory exists. That fails fast rather than hanging, so it is not a performance issue.

## Overall Assessment

For one-off research probes, the performance posture is sound. Every Claude Code session and fake-API server is bounded and cleaned up by a trap, and nothing here runs on a hot path. Both Low findings can be fixed in place and neither blocks self-merge. The more consequential one is Finding 2. It does not affect this pass, which completed, but it would affect the next re-run: if `run-all.sh` ever reaches its 600 s cap, the in-flight probe is orphaned for up to 250 s and `results/` would not show the cut. Recording the exit status and the wall-clock time would fix both and give future reviews a baseline. Finding 1 is the owner's call on repo size against provenance: about 120 KB of the branch's results duplicate files already on main. No profiling is needed. Timing one re-run is the only measurement that would turn Finding 2 from speculative into measured.

## Goal-Alignment Note

Success criterion, restated verbatim: "a markdown report saved to /workspace/.worktrees/wt-2026-12-15-probe-rerun-2-1-348/docs/reviews/performance-review-2026-12-15-probe-rerun-2-1-348.md, structured per the performance-reviewer skill, with `Commit: f076bc36` at the top."

This report is saved at that path, starts with `Commit: f076bc36`, and follows the skill's structure: header, data flow and hot paths, findings with baselines, evidence-tagged endorsements, summary table and overall assessment. It reviews the branch's probe scripts and committed outputs for the user's goal of reviewing `research/probe-rerun-2-1-348` before self-merge.
