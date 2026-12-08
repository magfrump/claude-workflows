# Code Fact-Check Report

**Commit:** 824f2d66
**Replication:** k=3
**Repository:** /workspace/.worktrees/wt-test-run-resume (branch feat/test-run-resume)
**Scope:** final confirming pass, `git diff main...HEAD` (docs/reviews excluded) plus main..HEAD commits; merged from `code-fact-check-report-r1.md`, `-r2.md`, `-r3.md` (most-severe-wins). The 4ad9bf7c pass's merged report is in git at 8d2abc86.
**Checked:** 2026-12-08
**Total claims checked:** 5 clusters (per replicate: r1 33, r2 40, r3 50)
**Summary:** 3 verified, 2 mostly accurate, 0 stale, 0 incorrect; host-only items unverifiable as before

---

## Claim 1: "Resumed logs": "A line it cannot resolve may hide a failure, so --failed and --resume refuse that log"
**Location:** `scripts/run-tests.sh:87-88` · **Verdict:** Mostly accurate · **Confidence:** High · **Verification mode:** executed
**Replicate verdicts:** r1=MA · r2=MA · r3=MA
**Replicate annotations:** "only an unresolved status-filtered missed line is refused; an unresolved status-filtered failed line was a pass and is accepted (correctly); the condensing dropped 'missed'"
**Legibility-target:** for-author

## Claim 2: the --resume help's exit-1 list; "--failed exits 1" for an unwritable .bats/; the plain-run warning; the verdict's partial causes; the report label for an invalid count; a TERM to bats alone
**Location:** `scripts/run-tests.sh:39-46`, `:93-95`, `:283`; `scripts/lib/run-log.sh:70-71`; `scripts/test-run-report.sh`; Next line · **Verdict:** Mostly accurate · **Verification mode:** executed
**Replicate verdicts:** r1=MA · r2=MA · r3=MA
**Replicate annotations:** "unwritable .bats/ or missing flock also exits 1 for --resume" · "partial also covers a missing/invalid count or a suite edited after the run" · r3: "after a TERM to bats alone, bats itself exits; the lock and the rest stay, and nothing more is recorded"
**Legibility-target:** for-author

## Claim 3: seven log states (partial, unresolved, short+unresolved, complete with failures, all passed, setup_file failure, expected=08): report, --failed and --resume agree; RUN_LOG_COUNT_RE; report counts
**Verdict:** Verified · **Verification mode:** executed
**Replicate verdicts:** r1=V · r2=V · r3=V
**Legibility-target:** for-orchestrator-synthesis

## Claim 4: 8d2abc86 body: 1..41, 1..7, 1..40, 1..2435; 2852 tests; 731 lines; mutation (old order fails the new test)
**Verdict:** Verified · **Verification mode:** executed
**Replicate verdicts:** r1=V · r2=V · r3=V
**Legibility-target:** for-orchestrator-synthesis

## Claim 5: new and renamed tests match their titles; guide paragraph (bar "takes hours")
**Verdict:** Verified · **Verification mode:** executed
**Replicate verdicts:** r1=V · r2=V · r3=V
**Legibility-target:** for-orchestrator-synthesis

## Verdict stability
5 clusters; all replicates agreed on 5 (100%).
