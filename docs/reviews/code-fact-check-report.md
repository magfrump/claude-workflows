# Code Fact-Check Report

**Commit:** d6fb1187
**Replication:** k=3
**Repository:** /workspace/.worktrees/wt-test-run-resume (branch feat/test-run-resume)
**Scope:** confirming pass, `git diff main...HEAD` (docs/reviews excluded) plus main..HEAD commits; merged from `code-fact-check-report-r1.md`, `-r2.md`, `-r3.md` (most-severe-wins, annotations by union). The fea67298 pass's merged report is in git at d4f0ae69.
**Checked:** 2026-12-08
**Total claims checked:** 8 clusters (per-replicate detail: r1 34, r2 34, r3 30)
**Summary:** 1 verified, 3 mostly accurate, 2 stale, 2 incorrect, 0 unverifiable (host-only items as in the fea67298 pass)

---

## Claim 1: the report's Next line follows the runner ("Every test passed." / "--failed re-runs …") for a complete log

**Location:** `scripts/test-run-report.sh:150-156`; also `scripts/run-tests.sh:348-350` (critic API F2)
**Type:** Behavioral · **Verdict:** Incorrect · **Confidence:** High · **Verification mode:** executed
**Scope:** a log whose count is complete but which holds unresolved `status-filtered missed` lines (an earlier log of the chain removed).
**Replicate verdicts:** r1=— · r2=Incorrect · r3=— · single-replicate detection
**Replicate annotations:** r2: "the final else checks only $failed, never $unresolved; --failed refuses the same log; no test covers it"
**Evidence:** `/home/node/.claude/jobs/34c110b8/tmp/cfc3-r2/`
**Legibility-target:** for-author

## Claim 2: encoder ambiguity example `"-e91"` = U+0E91 or "é"+"1"; d4f0ae69 "C14 … is now a real case"

**Location:** `scripts/lib/run-log.sh:84-85`, commit d4f0ae69
**Type:** Reference · **Verdict:** Incorrect · **Confidence:** High · **Verification mode:** executed
**Replicate verdicts:** r1=Incorrect · r2=Mostly accurate · r3=Incorrect
**Replicate annotations:** r1+r2+r3: "both are alnum in C.UTF-8 and kept as is" · real cases: "!90"/"←" → -2190 (r3), ",2"/U+02C2 → -2c2 (r2), "§1" → -a71 (r1)
**Legibility-target:** for-author

## Claim 3: `guides/test-hermeticity.md:144` "`scripts/run-tests.sh --help` says how" to stop a run; "prints little until it ends"

**Type:** Reference · **Verdict:** Stale · **Confidence:** High · **Verification mode:** static
**Replicate verdicts:** r1=Stale · r2=Stale (+Incorrect on "prints little") · r3=Stale
**Replicate annotations:** r2: "a serial run prints a line per test; it was the pipe into tail that showed nothing"
**Legibility-target:** for-author

## Claim 4: `scripts/run-tests.sh:485` `# Log lines are "failed <absolute file>\t<test id>"`

**Type:** Reference · **Verdict:** Stale · **Confidence:** High · **Verification mode:** static
**Replicate verdicts:** r1=Stale · r2=Stale · r3=Stale
**Replicate annotations:** "the line below now reads run_log_results output, failed\t<file>\t<id>"
**Legibility-target:** for-author

## Claim 5: "bats can leave an empty log (a --failed run killed before its first test ends)" (run-log.sh:39-41, test name/comment, d4f0ae69)

**Type:** Behavioral · **Verdict:** Mostly accurate · **Confidence:** High · **Verification mode:** executed
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** "only when it skipped no test; otherwise bats writes status-filtered lines first"
**Legibility-target:** for-author

## Claim 6: report header "Exit status: 0 when a report was printed"

**Type:** Reference · **Verdict:** Mostly accurate · **Confidence:** High · **Verification mode:** executed
**Replicate verdicts:** r1=Mostly accurate · r2=— · r3=—
**Replicate annotations:** r1: "0 also covers the one-line no-test-yet / no-log-of-its-own messages"
**Legibility-target:** for-author

## Claim 7: commit records: d4f0ae69 "run-tests.bats re-run after it, 1..47"; f4f3fe78 "recorded failed", "2847 tests"

**Type:** Reference · **Verdict:** Mostly accurate · **Confidence:** High · **Verification mode:** executed
**Replicate verdicts:** r1=MA/Incorrect (f4f3fe78, already corrected in the tree) · r2=MA · r3=MA
**Replicate annotations:** r2: "1..47 is run-tests.bats + eval-helpers-gating together; run-tests.bats alone was 1..40" · all: "f4f3fe78's live-text errors are fixed by d4f0ae69; records only"
**Legibility-target:** for-author

## Claim 8: R3 fold fix, A11 wording, A13 exact names and counts (2851, C.UTF-8 and C), A14 file pick, d4f0ae69 gate figures, 720 lines, mutations, stop advice (unconfined)

**Type:** Behavioral · **Verdict:** Verified · **Confidence:** High · **Verification mode:** executed
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Legibility-target:** for-orchestrator-synthesis

---

## Claims Requiring Attention

- **Incorrect:** Claim 1 (behavioral, report/runner advice), Claim 2
- **Stale:** Claims 3, 4
- **Mostly accurate:** Claims 5, 6, 7

## Verdict stability

8 clusters. All three replicates agreed on 4 of them (3, 4, 5, 8) and disagreed on 4 (1, 2, 6, 7). Agreement: 4/8 = 50%. Claims 1 and 6 were each found by a single replicate.
