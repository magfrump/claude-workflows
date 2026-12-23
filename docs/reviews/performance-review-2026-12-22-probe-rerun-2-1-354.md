Commit: 9b05f309

# Performance Review — research/probe-rerun-2-1-354 @ 9b05f309 (final pass)

**Scope:** `git diff main...HEAD`. Focus: waits, timeouts, orphans and resource lifecycle in the new or changed scripts, plus stored-output size.
**Date:** 2026-12-22
**Based on:** `fc-summary.txt` (final fact-check: 0 Incorrect) and the pass 1 rubric. Rows C9 to C11 are treated as settled.

**Result: 0 Critical, 0 High, 0 Medium, 0 Low, 1 Informational. Nothing blocks landing.**

Paths are under `runs/probe-rerun-2-1-354-2026-12-22/` unless they start with `docs/`.

### Data Flow and Hot Paths
Every script is cold: run by hand, about once per Claude Code version.
- **`cli-checks.sh`:** 7 sequential logged-out `claude` calls, each capped at 60 s, so 7 minutes at worst.
- **`modgap-managed-flag.sh`:** now 20 phases, one `plugin disable` call and 2 version checks, each capped at 180 s. The first and last debug timestamps in the stored run are 18 s apart.
- **`run-all.sh`:** now 43 sessions. P10 adds 4 sessions of 35 commands each.
- **`diff-verdicts.sh`, `compare-editdeny.sh`:** local text comparison with no `claude`, server or network. I ran both on the stored files: 0.04 s and 0.26 s, both exit 0.

### Findings

#### 1. A `claude plugin disable` that hits its cap leaves no trace in the output

**Severity:** Informational
**Location:** `runs/probe-rerun-2-1-354-2026-12-22/tools/modgap-managed-flag.sh.txt:65`
**Move:** Trace the resource lifecycle (what happens when a wait expires)
**Classification:** Micro / Cold path (one call in a manual probe)
**Confidence:** High on the mechanism (reproduced with `sleep`); it did not happen in the stored run
**Baseline:** no baseline available — flagged as speculative
**Legibility-target:** for-author (whoever re-runs the probe on the next version)

Evidence: `echo "-- $L: claude plugin disable $k: $(cc "$T" plugin disable "$k" 2>&1 | head -3 | sed "s|$W|W|g")"`

The exit code is lost in the pipeline. In a stand-in with the same shape, an expired `timeout` printed an empty string and the exit code was 0. The main session does print its code (`:69-71`, "124 = timeout"). If the disable hung, the phase would go on with the plugin still enabled, and "the managed option held" would then be recorded without the disable having happened. The only clue would be blank text after the colon.

The stored result is not affected: `results/mod-gap/2e-managed-flag.txt:310` reads "✔ Successfully disabled plugin: cc-plugin-sec-default…".

**Recommendation:** None required before landing. In the next copy, capture the output and exit code first, then print both.

### Endorsements (evidence-gated)
- `cli-checks.sh` takes stdin from `/dev/null`, stops if its temp dir cannot be made or entered, and runs every `claude` call through one wrapper with a 60 s cap. `[read: tools/cli-checks.sh.txt:9-22,29,36-43]`
- `compare-editdeny.sh` and `diff-verdicts.sh` start only short local processes. `compare-editdeny.sh` overwrites the same six files in `tmp/` on each run, so they do not pile up. `[read: tools/compare-editdeny.sh.txt:12-35; tools/diff-verdicts.sh.txt:6-18; tools/verdicts.py.txt:9-27]`
- The P10 block uses the same `r()` wrapper as every other probe, so each session has the same 250 s outer cap and the run stops on failure. `[read: harness/run-all.sh.txt:7-10,59-61]`
- Claim to check: the 1500 s cap still fits with P10 added. The slower logged pass, including the corpus, took 194 s on a loaded machine (`results/retest/second-pass.txt`, 17:03:34 to 17:06:48), about 13% of the cap. `[unverified — submitted as claim]`

### Settled rows: is the fix adequate?
The re-run note at `docs/working/research-2026-12-22-probe-rerun-2-1-354.md:196` covers C9 and C10. It says to check `ps` for a leftover `claude` or `fakeapi.py`, that the outer `timeout` does not reach the nested one, and that no cap has `-k`. This matches the mechanism pass 1 reproduced. The new scripts follow the same pattern and the same note covers them.

### Stored-output size (measured; no finding)
- The run directory holds 62 files, 442,345 bytes, or 58,633 bytes with each file gzipped alone.
- That is about 1.5% of the 29.6 MB tracked under `runs/`.
- The largest file is `results/edit-deny/run-all.txt` at 110,687 bytes. `expected/retest-verdicts.tsv` is 33,004 bytes for 564 verdicts.
- Debug output in `2e-managed-flag.txt` is limited to 16 lines of 400 characters per phase (`tools/modgap-managed-flag.sh.txt:80`), so it grows only with the number of phases.
- The session scratch `tmp/` is 77 MB, outside the repo (settled as C11).

### Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | An expired `plugin disable` leaves no trace | Informational | `tools/modgap-managed-flag.sh.txt:65` | High (mechanism) |

### Overall Assessment
The resource posture suits one-off probes. Each new `claude` call has a cap, the comparison scripts are trivial, and the added storage is small. The one finding is a reporting gap on a path the stored run did not take. No profiling is needed. A `ps` check found no leftover `fakeapi`, `driver.py`, `run-probe` or managed-settings process.

## Goal-Alignment Note
- **Success criterion restated:** "a report in the performance-reviewer skill's format, returned as the final message."
- **Answered:** resource lifecycle, waits, timeouts and orphans in `cli-checks.sh`, `compare-editdeny.sh`, `diff-verdicts.sh`, `modgap-managed-flag.sh` and the P10 block, plus stored-output size. I read those scripts in full. I did not run `claude`. The worktree was not modified, and my scratch dirs are removed.
- **Out of scope:** whether the probe verdicts are correct, the wording items already queued in the fact-check summary, and rows C9 to C11.
- **Escalate:** nothing.
