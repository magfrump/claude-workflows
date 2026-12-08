# Code Fact-Check Report

**Commit:** 4ad9bf7c
**Replication:** k=3
**Repository:** /workspace/.worktrees/wt-test-run-resume (branch feat/test-run-resume)
**Scope:** confirming pass, `git diff main...HEAD` (docs/reviews excluded) plus main..HEAD commits; merged from `code-fact-check-report-r1.md`, `-r2.md`, `-r3.md` (most-severe-wins). The d6fb1187 pass's merged report is in git at fe6e2ec7.
**Checked:** 2026-12-08
**Total claims checked:** 7 clusters (per replicate: r1 40, r2 32, r3 23)
**Summary:** 2 verified, 4 mostly accurate, 0 stale, 1 incorrect, 0 unverifiable (host-only items unchanged)

---

## Claim 1: guides/test-hermeticity.md:144 "a pipe into `tail` or `grep` shows nothing until it ends" (and fe6e2ec7's body)
**Type:** Behavioral · **Verdict:** Incorrect · **Confidence:** High · **Verification mode:** executed
**Replicate verdicts:** r1=Incorrect · r2=Incorrect · r3=Incorrect
**Replicate annotations:** "grep to a terminal printed each result as its test ended; true for tail only"
**Legibility-target:** for-author

## Claim 2: run_log_verdict's "partial: … --resume finishes it"
**Location:** `scripts/lib/run-log.sh:68`, report label/Next, --resume help · **Type:** Behavioral · **Verdict:** Mostly accurate · **Confidence:** High · **Verification mode:** executed
**Replicate verdicts:** r1=Mostly accurate (setup_file) · r2=Mostly accurate ("not equal", not "fewer") · r3=Mostly accurate (+ short-and-unresolved ordering, Claim 14)
**Replicate annotations:** r1: "after a setup_file failure --resume adds nothing; the report keeps advising --resume" · r3: "a log both short and unresolved gets partial: --resume runs before everything refuses"
**Legibility-target:** for-author

## Claim 3: --resume help "Exit 1 … a log --failed refuses"
**Location:** `scripts/run-tests.sh:43-45` · **Verdict:** Mostly accurate · **Verification mode:** static
**Replicate verdicts:** r1=MA · r2=MA · r3=MA
**Replicate annotations:** "--failed also refuses partial logs, which --resume runs; omits 'none of the files exists'"
**Legibility-target:** for-author

## Claim 4: empty-log wording; encoder example; report header/messages; test title
**Location:** `scripts/lib/run-log.sh:30-32`, `:90-91`; `scripts/test-run-report.sh:12`, `:59`; `test/scripts/run-tests.bats:717`, `:741` · **Verdict:** Mostly accurate · **Verification mode:** executed
**Replicate verdicts:** r1=MA · r2=MA · r3=MA
**Replicate annotations:** "only a --failed/--resume run that skipped nothing leaves an empty log" · "-2190 for both only in a UTF-8 locale" · "the report also reads the previous log" · "no-log message omits the same-second cause" · "the report does not 'refuse'"
**Legibility-target:** for-author

## Claim 5: commit records (fe6e2ec7 "checked" items; d4f0ae69 correction)
**Verdict:** Mostly accurate · **Verification mode:** executed
**Replicate verdicts:** r1=MA · r2=Verified · r3=Verified
**Legibility-target:** for-author

## Claim 6: run_log_verdict as the one rule; four log states agree across report, --failed, --resume; run_log_field/run_log_files the only production readers of last-run
**Verdict:** Verified · **Verification mode:** executed
**Replicate verdicts:** r1=V · r2=V · r3=V
**Legibility-target:** for-orchestrator-synthesis

## Claim 7: fe6e2ec7 gate figures (1..40, 1..7, 1..40, 1..2435), 2851 tests, 719 lines, the mutation
**Verdict:** Verified · **Verification mode:** executed
**Replicate verdicts:** r1=V · r2=V · r3=V
**Legibility-target:** for-orchestrator-synthesis

## Verdict stability
7 clusters; all replicates agreed on 5 (71%). Claim 2's three causes are each one replicate's detection, merged by union.
