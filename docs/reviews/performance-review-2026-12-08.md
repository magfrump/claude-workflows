Commit: 5f42828d

# Performance Review: feat/test-run-resume

**Scope:** `git diff main...HEAD` (scripts/test-run-report.sh, scripts/lib/run-log.sh, scripts/run-tests.sh --resume and fold, new tests in test/scripts/run-tests.bats)
**Date:** 2026-12-08
**Based on:** docs/reviews/code-fact-check-report.md (merged k=3, commit 5f42828d), plus probes run for this review in `/tmp/perfrev.AMtyxZ` (synthetic suite) and the worktree (the new tests)

## Data Flow and Hot Paths

- **test-run-report.sh** is a manual, read-only command. The owner runs it after a run stops, or a few times from a second terminal while a multi-hour host run is going. It reads `.bats/last-run`, which lists about 136 files, and the newest run log: about 2,800 lines, 200-350 KB.
  - It folds the log against the previous log in one awk pass, keeps one line per test, and sorts the result.
  - It then loops over the files. Each pass runs one awk over the whole results string and one `bats --count` process.
  - Path temperature: **cold** (a human runs it by hand; nothing runs it in a loop).
- **run_log_folded** runs at most once per `--failed` or `--resume` start, inside the lock and before bats starts. Path temperature: **cold**.
- **--resume** hands bats every file of the last run with `--filter-status missed`. bats still parses (gathers) every file and writes a `status-filtered` line for each test that already has a result. For a file with nothing left to run, it starts `bats-exec-file`, which exits before `setup_file`. Before that, the runner runs its own `bats --count` over all files to record `expected`. All of this is a fixed cost before a run that takes hours.
- **Scale:** about 2,800 tests in about 136 files. One log per run, never pruned (override row C7). Each `--resume` adds one more full-size log.

Measurements taken for this review. Load average was 4.4-6.0 on 16 cores. The synthetic suite is 136 files of 20 trivial tests each, with a 1,400-line log (149 KB):

| What | Wall time |
|---|---|
| Whole `test-run-report.sh` | 6.0 s and 9.0 s (two runs) |
| Its `bats --count` loop alone (one call per file) | 7.7 s |
| One `bats --count` call over all 136 files | 3.6-3.9 s |
| Its per-file awk loop alone | 0.25 s |
| `bats --filter-status missed` with 135 files done and 1 pending | 5.9 s |
| The pending file run on its own | 0.45 s |
| The 5 new tests in run-tests.bats | 2.8 s in all |

## Findings

#### F1: The report runs `bats --count` once per file, which costs 11-17 s on the real suite, not the "about 5 s" its header says

**Severity:** Low
**Location:** `scripts/test-run-report.sh:99-114` (the loop), `:21-22` (the header claim)
**Move:** Hidden multiplication / Work in the wrong place
**Classification:** Macro (one process per file, O(F) bats startups, each re-parsing its file) / Cold path (a manual command, though the owner may re-run it while a run is in progress)
**Confidence:** High
**Baseline:** 11.4-17 s for the per-file counts on the real suite (fact-check Claim 8: r1 15.4 s, r2 11.4 s, r3 13-17 s, measured at load 6-17 on 16 cores). On the synthetic 136-file suite (this review, `/tmp/perfrev.AMtyxZ`), the whole report took 6.0-9.0 s, against 3.6-3.9 s for one `bats --count` call over all the files.
**Legibility-target:** for-author

Evidence:
```bash
for f in "${files[@]}"; do
  [[ -z "$f" ]] && continue
  have=0
  [[ -n "$results" ]] && have="$(awk -F'\t' -v f="$f" '$2 == f' <<< "$results" | wc -l)"
  total="$(bats --count "$f" 2>/dev/null)" || total="?"
  rel="${f#"$REPO_ROOT"/}"
  # … remainder of loop body (lines 107-113: the untouched/complete/partial classification) not shown
done
```

The report has to know each file's test count to sort files into complete, partway and not started. It gets the counts by starting bats once per file, about 136 starts, and each start parses the file again. The runner already paid for parsing every file when it recorded `expected` at run start (`scripts/run-tests.sh:517`), but it kept only the total, so every report pays for the parse again. The cost grows with the number of files and does not depend on how far the run has got.

On the real suite the whole parse dominates. Fact-check r1 and r2 measured per-file calls at about the same cost as one call over all files. So the real waste is repeating the parse on every report, more than the extra process starts. For a single report this is tolerable. It is noticeable when the owner checks a live run several times: each check costs 11-17 s of one core, on the host the confined suite is running on. The header's "about 5 s" is low by 2-3× (fact-check Claim 8, Mostly accurate).

**Recommendation:** At run start, have the runner write each file's test count into `.bats/last-run` (for example `<count>\t<file>` lines, or a sibling `.bats/last-run-counts`). It can take them from the per-file calls it would then make in place of the single call; fact-check r1 and r2 suggest that costs about the same. The report then reads the counts with no bats process, and falls back to `bats --count` only for a `last-run` written before the change. If the counts are not stored, fix the header to say 10-20 s.

#### F2: The per-file awk re-scans the whole results string for every file

**Severity:** Informational
**Location:** `scripts/test-run-report.sh:104`
**Move:** Asymptotic behaviour (O(F×N))
**Classification:** Micro at today's scale (one awk start and one scan per file) / Cold path
**Confidence:** High
**Baseline:** 0.25 s for 136 files × 1,400 result lines (this review, `/tmp/perfrev.AMtyxZ`)
**Legibility-target:** for-author

Evidence:
```bash
  [[ -n "$results" ]] && have="$(awk -F'\t' -v f="$f" '$2 == f' <<< "$results" | wc -l)"
```

The loop is 136 files × about 2,800 lines, roughly 380,000 comparisons plus 136 awk processes. Measured, it is a small fraction of F1's cost and not worth fixing on its own. It is worth folding in if F1's loop is reworked: one `awk -F'\t' '{n[$2]++} END {for (f in n) print f "\t" n[f]}'` pass, read into an associative array, gives every file's `have` in O(N).

**Recommendation:** Only as part of an F1 rework: replace the per-file awk with one counting pass before the loop.

## Endorsements

- `run_log_folded` is one linear pass over each input. It builds a hash of the previous log's result lines, then does one streaming pass over the current log. Its time and memory are O(lines in the previous log + lines in the current log), and the runner calls it at most once per `--failed`/`--resume` start, inside the lock, and only when the log holds a `status-filtered` line. [read: scripts/lib/run-log.sh:28-45, scripts/run-tests.sh:301-309]
- The report builds its results with one fold, one `sed`, one awk keyed by file and test name, and one `sort`. That is O(N log N) over the log, with no loop per test. [read: scripts/test-run-report.sh:71-76, scripts/lib/run-log.sh:28-45]
- Handing `--resume`'s finished files to bats does not run their `setup_file` or tests. `bats-exec-file` reads the test list, finds nothing selected for that file, and exits before `bats_run_setup_file`. [read: /usr/libexec/bats-core/bats-exec-file:261-283,338-352]
- Handing finished files to bats is also needed for correctness, not only cheap. bats writes the `status-filtered` lines that let the fold turn a resumed log into a complete record only for tests it was handed. If the finished files were dropped from the bats call, the resumed log would lack their results, and the runner's `recorded == expected` check would refuse it. The measured cost is a fixed overhead of about 5.4 s on the synthetic suite (5.9 s total against 0.45 s for the pending file alone), plus the runner's own `bats --count` before a multi-hour run. [unverified — submitted as claim]
- The new tests add about 2.8 s to `run-tests.bats`. The hang fixture's `sleep 20` is ended through `timeout`'s process group, not waited out. [unverified — submitted as claim]

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | The report runs `bats --count` per file (11-17 s on the real suite; the header says 5 s) | Low | `scripts/test-run-report.sh:99-114`, `:21-22` | High |
| 2 | The per-file awk re-scans all results for every file (0.25 s) | Informational | `scripts/test-run-report.sh:104` | High |

## Overall Assessment

The branch is fine on performance. Nothing it adds runs on a hot path, and the log work is linear.

- **The fold:** one hash pass, once per resume or `--failed` start.
- **The report's results pipeline:** O(N log N).
- **`--resume`:** costs a fixed few seconds of parsing over files that are already done, before a run of hours. That cost is also what keeps the resumed log complete.

The one real cost is F1. Every report re-parses the whole suite to get per-file counts the runner could have stored at run start: 11-17 s each time, on the same host as the run it is watching, and its header understates this by 2-3×. That is fixable in place: store the counts, or at least correct the header. Nothing here needs profiling before merge.

On whether the report works during a live run: it does. It takes no lock and only reads, and a resumed run's up-front `status-filtered` lines fold into true progress. The obstacle to using it mid-run is a correctness issue, not a performance one. After the `kill -TERM` the docs advise, a stuck run keeps the lock, and the report keeps saying "in progress". The fact-check has already escalated that (Claim 1).

## Goal-Alignment Note

- **Success criterion:** A markdown report saved to /workspace/.worktrees/wt-test-run-resume/docs/reviews/performance-review-2026-12-08.md (first line `Commit: 5f42828d`), structured per the performance-reviewer skill.
- **Answered:** The four areas I was asked to look at are covered:
  - **The per-file loop:** F1 for `bats --count`, F2 for the awk.
  - **The fold's awk:** an endorsement; it is linear.
  - **`--resume` handing finished files to bats:** two endorsements. It is measured as a fixed few seconds, and it is needed for a complete log.
  - **Whether the report works during a host run:** it does; see the Overall Assessment.

  Real-suite numbers come from fact-check Claim 8. Synthetic-suite numbers come from this review's probes in `/tmp/perfrev.AMtyxZ`.
- **Out of scope:**
  - **Log growth:** each `--resume` writes another full-size log, about 200-350 KB. This is the same kind of growth as `--failed`, and override row C7 already covers it ("revisit if log count breaks or slows `--failed`"). The fold and `run_log_newest` stay linear, or a directory listing, in the number of logs, so this branch does not make that row worse in kind.
  - **Correctness issues** belong to other passes: the TERM advice leaving the lock held (Claim 1), garbled names from the decoder (Claims 2-3), and a possible half-written last log line during a live read.
- **Escalate:** none beyond the fact-check's existing Claim 1 escalation, which also limits whether the report works during a stuck run.
- **Questions/Decisions:** F1 has two possible fixes: store per-file counts in `.bats/last-run`, or only correct the header. The author can pick either; neither needs the owner.
