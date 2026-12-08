# Code Fact-Check Report

**Commit:** fea67298
**Replication:** k=3
**Repository:** /workspace/.worktrees/wt-test-run-resume (branch feat/test-run-resume)
**Scope:** final confirming pass, `git diff main...HEAD` (docs/reviews excluded) plus the commits on main..HEAD; merged from `code-fact-check-report-r1.md`, `-r2.md`, `-r3.md` (most-severe-wins, annotations by union). Pass 1's merged report (5f42828d) is in git at 56e3f75a.
**Checked:** 2026-12-08
**Total claims checked:** 9 (clusters needing attention plus the headline verified clusters; per-replicate detail in r1 41, r2 40, r3 33 claims)
**Summary:** 3 verified, 4 mostly accurate, 0 stale, 2 incorrect, 0 unverifiable (plus 1 unverifiable cluster, Claim 9)

---

## Claim 1: run_log_results' line count "is the number of tests the run recorded" / a resumed log works for --failed "as from an uninterrupted run"

**Location:** `scripts/lib/run-log.sh:41` (run_log_folded), `:56-60`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers an empty prev-log. A missing prev-log takes the `cat` branch and is unaffected.
**Replicate verdicts:** r1=— · r2=— · r3=Incorrect · single-replicate detection
**Replicate annotations:** r3: "bats opens the log for appending even with nothing to carry over (bats-exec-suite:271-273), so a --failed run killed before its first test ends leaves a 0-byte log" · r3: "end to end: --resume completes, then the report prints 'Recorded 0 of 2' and --failed refuses 'recorded 0 of 2'" · r3: "fix: treat an empty prev like a missing one (-s), or use a first-file test not based on NR == FNR"

`awk 'NR == FNR {…; next}' "$prev" "$log"`: with an empty `$prev`, NR == FNR holds for every line of `$log`, so every line is consumed as if it came from prev and nothing is printed.

**Evidence:** `scripts/lib/run-log.sh:41-44` `NR == FNR {` … `next`; `/home/node/.claude/jobs/34c110b8/tmp/code-fact-check-report-r3/`
**Legibility-target:** for-author

---

## Claim 2: "kill that test's own process (the leaf under bats-exec-test …): bats records it failed and goes on"

**Location:** `docs/working/questions.md:166`, `scripts/run-tests.sh:51-54`, `scripts/test-run-report.sh:149`, commit f4f3fe78
**Type:** Behavioral (operator guidance)
**Verdict:** Incorrect
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers unconfined runs.
**Replicate verdicts:** r1=Incorrect · r2=Mostly accurate · r3=Verified
**Replicate annotations:** r1+r2: "bats goes on, but records what the test then returns: a foreground `sleep` → failed; `cmd & wait` (the branch's own hang_fixture shape), `run cmd; [ $status -ne 0 ]` or `|| true` → passed, so --failed would never re-run it" · r1: "suggested: 'bats ends that test and goes on; it is recorded as the test then returns (usually failed)'"

**Evidence:** `/home/node/.claude/jobs/34c110b8/tmp/code-fact-check-report-r1/` (leaf-kill probes)
**Legibility-target:** for-author

---

## Claim 3: f4f3fe78 "the fast suite (2481 ok, --jobs 8)"

**Location:** commit f4f3fe78 body
**Type:** Reference
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a `--fast --jobs 8` run at f4f3fe78 in a clone.
**Replicate verdicts:** r1=Incorrect · r2=Incorrect · r3=Unverifiable
**Replicate annotations:** r1+r2: "the fast suite holds 2435 (1..2435); the new tests are in run-tests.bats, tagged slow" · r1+r2: "same class as the logged hallucination pattern 'a test count in a commit message the suites do not contain'"

**Evidence:** `git log -1 --format=%B f4f3fe78`
**Legibility-target:** for-author

---

## Claim 4: run_log_count / run_log_names find tests "as bats' preprocessor does"; RUN_LOG_TEST_ERE has "the same match"

**Location:** `scripts/lib/run-log.sh:67-75`, `:108-113`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all 138 repo .bats files (0 differences, C.UTF-8 and C) and synthetic files.
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** r1+r2+r3: "misses bats' second form, `fn() { # @test` (BATS_TEST_PATTERN_COMMENT); no repo file uses it" · r2: "the ERE drops the `(.*)$` tail, so under UTF-8 a line with an invalid byte after `{` is counted (2 vs bats' 1)"

**Evidence:** `/usr/libexec/bats-core/bats-preprocess:34` `BATS_TEST_PATTERN_COMMENT=…`
**Legibility-target:** for-author

---

## Claim 5: "run_log_results … the one reader of a run's results" (f4f3fe78) / "which the runner's --failed and --resume checks and the report both use"

**Location:** commit f4f3fe78; `scripts/run-tests.sh:496`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the runner's --failed file selection.
**Replicate verdicts:** r1=— · r2=— · r3=Mostly accurate
**Replicate annotations:** r3: "the --failed file pick still reads `failed` lines straight from the log"

**Evidence:** `scripts/run-tests.sh` `failed_files="$(sed -n 's/^failed //p' "$RUN_LOG_DIR/$last_log" | cut -f1 | sort -u)"`
**Legibility-target:** for-author

---

## Claim 6: "decoding a log name is not [exact], as "-2014" cannot be told from "-20" followed by "14""

**Location:** `scripts/lib/run-log.sh:85-87`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the encoder.
**Replicate verdicts:** r1=Mostly accurate · r2=— · r3=—
**Replicate annotations:** r1: "-20 cannot occur (a space encodes as _); the ambiguity point stands with a valid example"

**Evidence:** `scripts/lib/run-log.sh:86` "from "-20" followed by "14"."
**Legibility-target:** for-author

---

## Claim 7: commit counts: "all 2847 tests" (f4f3fe78); 5f42828d's "a non-ASCII character shows encoded"

**Location:** commits f4f3fe78, 5f42828d
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Loop's own records.
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Incorrect (5f42828d note; historical)
**Replicate annotations:** r1+r2+r3: "2850 at f4f3fe78 (it adds 3); 0 differences holds" · r3: "5f42828d's note was already corrected by f4f3fe78's R2"

**Evidence:** `git log main..HEAD`
**Legibility-target:** for-author

---

## Claim 8: stop advice: TERM to the process group ends the run, frees the lock, keeps the log; TERM to bats alone leaves suite and lock; Ctrl-C deletes the log; encoder exact; guards' mutations; fold temp/mode; report exit codes; 702/491 lines

**Location:** `scripts/run-tests.sh`, `scripts/test-run-report.sh`, `scripts/lib/run-log.sh`, `test/scripts/run-tests.bats`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Unconfined runs; under --jobs 2 too (r3).
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "after a TERM to bats alone, bats' exit trap deletes its run temp dir, so survivors print errors" · r1: "the running test gets no line after a group TERM, so --resume runs it again"

**Evidence:** probe logs under `/home/node/.claude/jobs/34c110b8/tmp/code-fact-check-report-r{1,2,3}/`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 9: the group-TERM stop under `scripts/confine-tests.sh` (bwrap --unshare-pid init); Q-429 host figures; "11-17 s"

**Location:** `docs/working/questions.md:166`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Low
**Verification mode:** static
**Scope:** Needs a host with bwrap or `unshare -rn`.
**Replicate verdicts:** r1=Unverifiable · r2=Unverifiable · r3=Unverifiable
**Replicate annotations:** r2: "whether a host TERM to the group ends bwrap's in-namespace init and frees the lock needs the host"

**Evidence:** none reachable from the sandbox
**Legibility-target:** for-orchestrator-synthesis

---

## Claims Requiring Attention

- **Incorrect:** Claim 1 (empty prev-log fold, behavioral), Claim 2 (leaf-kill advice), Claim 3 ("2481 ok")
- **Mostly accurate:** Claims 4, 5, 6, 7

## Escalations

- `scripts/lib/run-log.sh:41`: empty prev-log miscount. Raised by r3; addressee: orchestrator (author fix).
- Leaf-kill advice in three places. Raised by r1; addressee: orchestrator.
- Group-TERM under confinement: unverifiable here. Raised by r2; addressee: owner (host check during Q-429).

## Verdict stability

9 clusters. All replicates agreed on 3 of them (4, 8, 9). They disagreed on 6: Claim 1 (—/—/I), Claim 2 (I/MA/V), Claim 3 (I/I/U), Claim 5 (—/—/MA), Claim 6 (MA/—/—) and Claim 7 (MA/MA/I). Agreement rate: 3/9 = 33%. Three of the disagreements are single-replicate detections.
