Commit: 421bc4b7

# Performance Review: fix/scrub-test-load-flake (final confirming pass)

**Scope:** `main...HEAD`: one test in `test/scripts/dev-cycle.bats` and the research doc
**Date:** 2026-12-22
**Based on:** `docs/reviews/code-fact-check-report-2026-12-22-scrub-test-load-flake.md` (k=3), plus two short probes of my own (listed at the end)

### Data Flow and Hot Paths

The changed code is a test helper, `bounded`, called twice in one test. Each call runs the digest once: `dev-cycle.sh` starts itself as a child and passes stdout and stderr through one perl `scrub` each. The input is fixed: one 80 KB line, then 1200 lines of 1300 nested layers. No shipped code changes. The path is **cold** (once per run of the fast suites), but it can stop the health check: a red fast set skips the slow suites.

What the limit has to separate, in CPU seconds of the one scrub process:

| | Quiet machine | Busy machine |
|---|---|---|
| Present scrub | 1.24 to 1.38 | up to 4.72 |
| **Limit** | **12** | **12** |
| Old algorithm | 50.3 (about 35 on the authoring host) | 109 (reading not saved; a scaled run gives 101 to 112) |

**Is the detector sound?** Yes, for its target. The regression burns CPU inside one process, which is what `ulimit -t` counts. Soft and hard limits are both 12, so the kernel sends SIGKILL, and `pipefail` carries 137 to the test.

**Is 12 s well placed?** Yes. It is 2.5 times above the worst good reading and 4.2 times below the best bad one here, 2.9 times below the authoring host's. The geometric middle of 4.72 and 35 is 12.8; of 4.72 and 50.3, 15.4.

### Findings

#### 1. Load outside the WSL2 guest is charged to the scrub as CPU time, and was not measured

**Severity:** Low
**Location:** `test/scripts/dev-cycle.bats:169-171`
**Move:** Price the deployment environment
**Classification:** Micro (constant factor on measured CPU) / Cold path (one test), raised to Low because a false red skips the slow suites
**Confidence:** Medium
**Legibility-target:** for-author
**Baseline:** 4.72 s of CPU for the scrub at its worst, with 32 busy loops inside the guest (fact-check claim 10a)

**Evidence:**
```
    # "Fast" is CPU time, not wall time: time spent waiting for a busy CPU does not
    # count, so load alone does not fail it (it failed a 10 s wall limit). The kernel
    # kills any one process, such as the scrub, at 12 s of CPU; work split over many
```
This host's kernel: `# CONFIG_PARAVIRT_TIME_ACCOUNTING is not set`, and the steal column of `/proc/stat` is 0 after 6 hours.

Waiting is left out only when the guest's own scheduler does the waiting. If Windows takes a core away from the virtual machine while the scrub runs, the guest kernel sees no steal time and counts the gap as the scrub's CPU time. All the busy loops ran inside the guest, so the 4.72 s ceiling does not cover this case. A false failure needs the scrub's CPU reading to grow another 2.5 times beyond the worst seen. That is reasoning from the kernel configuration; I did not reproduce it.

**Recommendation:** No code change. If the test ever fails with 137 on unchanged code, look at load on the Windows side first. The research doc's falsifier already sends that case to candidate 5 (comparing two inputs), which cancels it. One clause in the doc's "CPU time is not fully independent of load" note would record it.

#### 2. A helper killed at the CPU limit where the script tolerates failure leaves status 0

**Severity:** Informational
**Location:** `test/scripts/dev-cycle.bats:170-174`
**Move:** Asymptotic behavior (what the bound does not see)
**Classification:** Micro / Cold path
**Confidence:** High for the mechanism, Low that it ever matters
**Legibility-target:** for-orchestrator-synthesis
**Baseline:** no baseline available — flagged as speculative

**Evidence:**
```
    # count, so load alone does not fail it (it failed a 10 s wall limit). The kernel
    # kills any one process, such as the scrub, at 12 s of CPU; work split over many
```
and, in the digest body, `scripts/dev-cycle.sh:390`:
```
    text="$(env LC_ALL=C grep -oE 'Revisit[^|]*' <<< "$row" | head -1 || true)"
```

The limit covers every process of the run, not only the scrub. In a probe with the same shape (`x="$(perl … || true)"` under `ulimit -t 1`), the killed helper left exit status 0. So a digest helper that became very slow inside such a construct would be cut off unseen, where the old wall limit would have given 124. The scrub is not affected: its kill always surfaces (fact-check claim 7). The test is about the scrub, so this is a limit of scope, not a defect.

**Recommendation:** None now. Do not cite this test as a guard on the digest body's speed.

### Declined items: no new evidence

- **300 s against 120 s.** My probe shows a blocking hang ends at the outer limit and leaves no process, so the cost is one of the health check's 8 job slots for 300 s, once: the test returns at its first failed run. One full run is recorded at 140 s, and a separate gate run on a loaded host at 171 s for its fast part and 154 s for its slow part (wording corrected after the drift check), so a hang would roughly double or triple the fast part. It happens only on a real defect.
- **The 80 KB run's limit, slowdowns under about 9 times on a quiet machine (12 / 1.24 = 9.7), and the earlier runs without a limit:** nothing new.

### Endorsements

- The limit reaches the scrub, counts per process, and ends an over-limit scrub with a visible 137. `[fact-check: claim 25 — Verified]`
- A scrub killed after the digest body has ended still fails the test. `[fact-check: claim 7 — Verified]`
- With the old algorithm put back, the test fails at the 1200-line run on a busy machine. `[fact-check: claim 13a — Verified]`
- The new test passed 16 of 16 under load that failed the old one 14 of 14. `[fact-check: claim 12a — Verified]`
- With the old algorithm on a quiet machine, the whole test would also fail with 137: the scrub alone used 50.3 s there, but the whole test was not run. `[unverified — submitted as claim]`

### Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | Load outside the guest counts as the scrub's CPU time; not measured | Low | `test/scripts/dev-cycle.bats:169-171` | Medium |
| 2 | A tolerated helper killed at the limit leaves status 0 | Informational | `test/scripts/dev-cycle.bats:170-174` | High (mechanism) |

### Overall Assessment

The change is sound and can merge from a performance view. It measures the quantity the regression actually spends, and 12 s sits near the geometric middle of the gap. The upper margin (2.5 times) is the thinner one, and host-side load is the one known way to eat into it that nobody measured. A slow scrub now costs 12 s of CPU, 21 to 85 s of whole-test time under load, instead of about 110 s of CPU if left to finish. A blocking hang costs up to 300 s instead of 10 or 20. No profiling is needed before the merge.

**Probes** (scratch directory `f-perf`, load average about 31, none left running): a stub body that blocks, through the real `scrub_reexec`, under an outer limit of 4 s: status 124 after 4.01 s in 3 of 3, no process left. A helper spinning under `ulimit -t 1` inside `|| true`: status 0. The 300 s limit itself was not run to its end.

## Goal-Alignment Note

- **Success criterion:** a markdown report saved to docs/reviews/performance-review-2026-12-22-scrub-test-load-flake.md in the worktree (it replaces pass 1's report of that name), structured per the performance-reviewer skill.
- **Answered:** the CPU limit is a sound detector of the slow scrub; 12 s is well placed; what it misses (findings 1 and 2, and the gaps the comment already states); what a hang costs (300 s of one job slot, once).
- **Out of scope:** the survey rows the fact-check found wrong (claims 21b, 22a), which are not performance matters of this change.
- **Escalate:** nothing.
