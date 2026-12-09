Commit: 4341c2c9

# Performance Review: fix/counts-refusal-tests-and-comment (pass 1)

**Scope:** `git diff main...HEAD` (scripts/questions.sh `cmd_counts` read loop and `archive_dates` comment; two bats cases in test/scripts/questions-counts.bats; FP-209 line; research doc)
**Date:** 2026-12-09
**Based on:** code-fact-check pass 1, k=1 (claims 7, 8 and 11b flagged; bats 15/15 and real-repo `counts` output identical to main's, both executed)

## Data Flow and Hot Paths

`questions.sh counts --since D [--until D]` is the weekly digest's ask counter (skills/dev-cycle/SKILL.md:1122). It runs once per digest, by hand or from the dev cycle. That makes it a **cold** path: an operator-facing CLI with no request load. For each of the two files (live, then archive) it runs `parse_entries` (one awk pass), keeps the output in `entries`, and walks it row by row. The only runtime change on the branch is one line per file, `entries="${entries//$'\t'/$'\037'}"` (scripts/questions.sh:962), plus the read separator on line 963. The other changes are comments, tests and docs, which have no runtime cost.

Data size today: the archive has 401 entries in 13,494 lines, and `parse_entries` turns them into 62,141 characters of rows. Live has 10 entries. The archive only grows: every answered question is appended to it.

Measured on this host (bash 5.2.15, load average about 7, so wall times are noisy; probes are under the scratchpad's perf-p1/ directory):
- Whole command, `counts --since 2026-11-01` against the real repo, 3 runs each: main 3.80 / 4.14 / 3.97 s, HEAD 4.22 / 4.57 / 4.41 s. The outputs match byte for byte. The gap between main and HEAD is the same size as the run-to-run spread, and the substitution alone costs 3 ms (below), so the gap is noise.
- The substitution alone, under `LC_ALL=C` (the script sets this at scripts/questions.sh:84 before any command runs): 3 ms at 62 KB, 32 ms at 4x, 476 ms at 16x (about 1 MB).
- The same substitution under the session's inherited `C.UTF-8` locale: 1.11 s at 62 KB, 4.47 s at 2x, 18.36 s at 4x. `tr '\t' '\037'` on the same data takes 3 to 5 ms at every size.

## Findings

#### Tab-to-\037 pattern substitution is superlinear in input size, and the line-84 `LC_ALL=C` is what keeps it cheap

**Severity:** Low
**Location:** `scripts/questions.sh:962` (relies on `scripts/questions.sh:84`)
**Move:** Check the asymptotic behavior (9); what's the size of N (2)
**Classification:** Macro (superlinear in the size of the archive's parsed rows) / Cold path (one run per weekly digest)
**Confidence:** High (timing measured on this host; the growth rate is from three sizes, not a profile)
**Baseline:** 3 ms for the substitution on the current archive (62,141 characters of parse_entries rows), measured on this host 2026-12-09 under the script's own `LC_ALL=C`
**Legibility-target:** the maintainer of `cmd_counts`

Evidence (verbatim):
```
entries="${entries//$'\t'/$'\037'}"
```
```
x1 bytes=62211 subst=0.003
x4 bytes=248844 subst=0.032
x16 bytes=995376 subst=0.476
```
(under `export LC_ALL=C`, as the script runs). With the inherited `C.UTF-8` locale instead:
```
x1 bytes=62141 subst=1.111
x2 bytes=124282 subst=4.472
x4 bytes=248564 subst=18.364
```

Bash's `${var//pat/rep}` gets slower faster than its input grows. In the C locale, 4x the input took about 10x the time and 16x took about 150x. In the UTF-8 locale it is clearly quadratic: each doubling of the input takes about four times as long. Today it costs 3 ms per `counts` run against about 4 s for the whole command, so there is no current impact. Two things could change that. (a) The archive grows. It would need about 16x the current size (around 6,400 entries) to reach half a second, which at the current pace is years away. (b) Someone removes or moves the global `export LC_ALL=C` on line 84. The cost would then jump to about 1 s today and grow quadratically. Nothing near line 962 records that it depends on line 84. The line-84 comment justifies the setting with grep, so someone reading only that comment could remove it.

**Recommendation:** None is needed before merge. If this line is touched again, consider moving the translation into the producer. `parse_entries` could print `\037`, or its output could be piped through `tr '\t' '\037'`. Either is linear and does not depend on the locale. Otherwise, add one comment clause noting that the substitution depends on line 84's `LC_ALL=C` to stay cheap.

## Endorsements

- The substitution runs once per file, outside the per-row `while read` loop, so it adds a fixed cost to each `counts` run rather than a cost per entry `[unverified — submitted as claim]`.
- The branch adds no subprocess (fork) to the per-row loop. The per-row `date`, `ask_class`, `days_between` and per-judgment-answer `awk` calls are the same on main and HEAD `[unverified — submitted as claim]`.
- The two new bats cases each run `counts` once or twice against small fixture files, so they add a negligible cost to the suite (the fact-check's executed suite is 15/15) `[unverified — submitted as claim]`.

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | Tab-to-\037 pattern substitution is superlinear, and the line-84 `LC_ALL=C` is what keeps it cheap | Low | `scripts/questions.sh:962` (and `:84`) | High |

## Overall Assessment

From a performance standpoint the branch is neutral. The one runtime line costs 3 ms on a cold CLI path whose whole run takes about 4 s, and the real-repo output is unchanged. The only performance point worth recording is that this cheapness depends on line 84's `LC_ALL=C`, which nothing near line 962 mentions. That is a Low, fix-in-place item, not a merge blocker. No profiling is needed.

Out of scope for this diff, but seen while reading the enclosing unit: the time `counts` already takes (about 4 s) comes from per-row process launches that predate this branch. For each archive entry the loop runs `date` and `ask_class`. For each judgment answer in the window it also runs `days_between` and an `awk` over the whole 13.5k-line archive. That `awk` cost is O(answers x archive size). This is not a finding of this review because main and HEAD are identical there. A later perf pass could look at it if the digest's run time starts to matter.

The fact-check's flagged claims 7, 8 and 11b concern documentation and correctness, not performance. They do not change this review.

## Goal-Alignment Note

- **Success criterion (verbatim):** "A markdown report saved to docs/reviews/performance-review-2026-12-09-counts-refusal-p1.md (Commit: 4341c2c9 at top), structured per the performance-reviewer skill."
- **Answered:** The full branch diff was reviewed for performance. The single runtime change was measured in isolation and as part of the whole command, on main and on HEAD. One Low finding: the substitution is superlinear and relies on the global `LC_ALL=C` to stay cheap. There are three endorsements, all tagged unverified.
- **Out of scope:** Correctness of the `\037` approach (fact-check claim 8: a literal `\037` in a field is accepted silently), accuracy of the `archive_dates` comment (claim 11b), and completeness of the research doc's hit list (claim 7). Also the pre-existing per-row process launches in `cmd_counts`, which are unchanged by this branch.
- **Escalate:** Nothing. The finding is Low and does not block merge.
