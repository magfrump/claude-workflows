Commit: 687f1d8a

# Performance Review: fix/counts-refusal-tests-and-comment (pass 2)

**Scope:** `git diff 4341c2c9..687f1d8a`. The runtime change is one guard line in `cmd_counts` (scripts/questions.sh:967). The rest is comments (questions.sh:876-895, :961-966), one bats case (test/scripts/questions-counts.bats:193-202), the research doc and the pass-1 review files.
**Date:** 2026-12-09
**Based on:** code-fact-check k=1 pass 2 (as relayed in the brief: LC_ALL=C is exported globally before cmd_counts, and bats passes, both verified; one doc claim about `check` and Status is Incorrect; one claim Mostly accurate), and pass 1's performance review (docs/reviews/performance-review-2026-12-09-counts-refusal-p1.md).

## Data Flow and Hot Paths

`questions.sh counts` runs once per weekly digest. It is a **cold** operator CLI path, and pass 1 measured the whole command at about 4 s. For each of the two files (live, then archive), `cmd_counts` captures `parse_entries` output in `entries`. Today the archive's output is about 62 KB, from 401 entries. It then rewrites tabs to `\037` and walks the rows. This range adds one operation per file, before the substitution:

```
[[ "$entries" != *$'\037'* ]] || die "$file holds a \\037 byte, counts' field separator; nothing counted"
```

This is a single glob match over the whole string. It runs twice per `counts` invocation, outside the per-row `while read` loop (I read the whole of `cmd_counts`, :932-1032). It adds no subprocess.

Measured on this host on 2026-12-09, with bash timing via `$EPOCHREALTIME`. The probe is `perf-p2/probe.txt` in the scratchpad. The input is synthetic tab-separated rows built from the archive's heading and Needs lines (49,650 bytes), repeated 1x, 4x and 16x:

| Locale | Size | Guard (new) | Substitution (existing) |
|---|---|---|---|
| C | 49,650 B | 0.2 ms | 1.7 ms |
| C | 198,603 B | 0.9 ms | 26 ms |
| C | 794,415 B | 4.0 ms | 422 ms |
| C.UTF-8 | 49,650 B | 0.4 ms | 35 ms |
| C.UTF-8 | 198,603 B | 1.5 ms | 504 ms |
| C.UTF-8 | 794,415 B | 6.5 ms | 8,030 ms |

When nothing matches, the guard's cost grows linearly with input size in both locales. Nothing matching is the normal case, and it is the worst case because the whole string is scanned. At 16x today's data the guard costs about 4 ms. It is 10x to 1,000x cheaper than the substitution it protects.

## Findings

No findings.

Pass 1's Low finding was that the substitution is superlinear and that nothing near it recorded its reliance on line 84's `LC_ALL=C`. Pass 1 recommended adding that comment clause as one of two options. This range adds the clause: "The substitution is cheap only under the LC_ALL=C set above." (questions.sh:966). The table above supports the clause: at 16x, the C locale takes 0.42 s and C.UTF-8 takes 8.0 s. The fact-check verified that `LC_ALL=C` is exported globally (questions.sh:84) before `cmd_counts` runs. The superlinear substitution itself is unchanged. It sits outside this range and was already priced in pass 1, so it is not re-raised.

## Endorsements

- The new guard is a single linear scan per file, run twice per `counts` invocation outside the per-row loop. It costs at most 6.5 ms at 16x the current archive in either locale. The measurement is from this host, not the fact-check. Severity: n/a. Location: `scripts/questions.sh:967`. Evidence: `[[ "$entries" != *$'\037'* ]] || die ...`. Confidence: High for the measured sizes. Legibility-target: the maintainer of `cmd_counts`. `[unverified — submitted as claim]`
- Putting the guard before the substitution means a file holding `\037` dies before paying the superlinear rewrite. Location: `scripts/questions.sh:967-968`. Evidence: the guard's line precedes `entries="${entries//$'\t'/$'\037'}"`. Confidence: High. Legibility-target: the maintainer of `cmd_counts`. `[unverified — submitted as claim]`
- The new bats case runs `counts` once against a small fixture and dies early, so it adds negligible suite time. Location: `test/scripts/questions-counts.bats:193-202`. Evidence: `counts --since 2026-11-01` followed by `[ "$status" -eq 1 ]`. Confidence: Medium (not timed separately). Legibility-target: the test-suite maintainer. `[unverified — submitted as claim]`

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| - | No findings | - | - | - |

## Overall Assessment

Performance-neutral. The one runtime addition is a linear guard costing well under 1 ms at today's size. It is cold-path, and it never runs per row. The comment added in this range closes pass 1's Low item by recording the locale dependency where the substitution lives. No profiling is needed. The fact-check's Incorrect verdict (`check` does not refuse a tab inside the Status field) and its "Mostly accurate" verdict (Opened antecedent ambiguity) are both about documentation and correctness. Neither changes cost.

## Goal-Alignment Note

- **Success criterion (verbatim):** "A markdown report saved to docs/reviews/performance-review-2026-12-09-counts-refusal-p2.md (Commit: 687f1d8a at top), structured per the performance-reviewer skill."
- **Answered:** The range 4341c2c9..687f1d8a was reviewed. The new guard was measured against the existing substitution at 1x, 4x and 16x in both locales. There are no findings. Pass 1's Low item is addressed by the new comment. There are three endorsements, all tagged unverified.
- **Out of scope:** Correctness and doc accuracy: the comment's claim that `check` refuses a tab in a field is Incorrect for Status, the guard also refuses a `\037` that appears only in a summary, and the Opened antecedent is ambiguous. Also the pre-existing per-row process launches in `cmd_counts`.
- **Escalate:** Nothing.
