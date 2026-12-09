Commit: 4cdad66f

# Performance Review: fix/counts-refusal-tests-and-comment (final)

**Scope:** `git diff main...HEAD -- scripts test docs/failure-patterns.md docs/working/research-2026-12-09-counts-refusal-tests-and-comment.md`. The runtime change is in `cmd_counts` (scripts/questions.sh:932 onward): a `\037` guard (:970-973), the tab-to-`\037` substitution (:974) and the `read` with `IFS=$'\037'` (:975). The rest is comments (:876-895, :961-969), three bats cases (test/scripts/questions-counts.bats:176-215), one FP-209 line and the research doc.
**Date:** 2026-12-09
**Based on:** the k=3 merged code-fact-check (relayed in the brief: comment and doc wording issues only; execution showed the substitution at 3-5 ms under LC_ALL=C and 1.1-1.4 s under C.UTF-8; all tests pass), plus the earlier passes: docs/reviews/performance-review-2026-12-09-counts-refusal-p1.md and -p2.md.

## Data Flow and Hot Paths

`questions.sh counts` runs once per weekly digest. It is a **cold** operator CLI path. For each of two files (live 43 KB, archive 1.49 MB on disk), `cmd_counts` captures `parse_entries` rows into `entries`. Pass 2 measured the archive's rows at about 62 KB. The changes run once per file, outside the per-row `while read` loop:

1. The guard `[[ "$entries" == *$'\037'* ]]` is a linear scan. Pass 2 measured it at 0.2 ms for today's size.
2. On the **refusal path only**, the ID is found with `r="${entries%%$'\037'*}"; r="${r##*$'\n'}"`. This changed after pass 2, which reviewed a one-line `die` that named only the file.
3. The substitution `entries="${entries//$'\t'/$'\037'}"` runs on the normal path. It is superlinear, and the comment at :968-969 records its dependence on `LC_ALL=C`, which is exported at :84. Pass 1 priced this, and the fact-check verified the cost by running it.

I read all of `cmd_counts`. The refusal path runs at most once per invocation, and then the script dies.

I measured the new ID lookup on this host on 2026-12-09 (bash 5.2.15, `$EPOCHREALTIME`). The probe is `/tmp/claude-1000/s/725168986789/scratchpad/2026-12-09-counts-refusal-tests-and-comment/perf-final/probe2.txt`. Its input is synthetic tab-separated rows built from the archive's 401 headings (43,404 bytes), repeated 1x, 4x and 16x. One `\037` row was put first or last:

| Locale | Bytes | `\037` at | glob guard | `%%$'\037'*` | `##*$'\n'` |
|---|---|---|---|---|---|
| C | 43,456 | last | 0 ms | 6 ms | 1 ms |
| C | 173,668 | last | 1 ms | 135 ms | 4 ms |
| C | 694,516 | last | 5 ms | 2,338 ms | 17 ms |
| C | 694,517 | first | 2 ms | 1 ms | 0 ms |
| C.UTF-8 | 43,456 | last | 0 ms | 35 ms | 1 ms |
| C.UTF-8 | 694,516 | last | 7 ms | 14,909 ms | 23 ms |

## Findings

#### Refusal-path ID lookup is quadratic in the offset of the first `\037`, even under LC_ALL=C

**Severity:** Informational
**Location:** `scripts/questions.sh:971`
**Move:** Asymptotic behavior (9)
**Classification:** Macro (quadratic longest-suffix removal) / Cold path (runs at most once, on the refusal path of a weekly CLI command, right before `die`)
**Confidence:** High (measured above)
**Legibility-target:** the maintainer of `cmd_counts`, and the comment at :968-969
**Baseline:** 6 ms at today's archive row size with `\037` in the last row, under LC_ALL=C. Measured on this host on 2026-12-09 (probe2.txt above).
**Evidence:** `r="${entries%%$'\037'*}"; r="${r##*$'\n'}"`

Bash's longest-suffix removal `%%pat*` tries the pattern at each start offset. Each failed try still scans to the end of the string, so the cost grows with the square of the distance to the first `\037`. Time went from 6 ms to 135 ms to 2,338 ms as the input grew 1x, 4x and 16x. That is about 17x per 4x, which is quadratic. Unlike the substitution, `LC_ALL=C` does not keep this cheap: it only lowers the constant (14.9 s under C.UTF-8 at 16x). The comment at :968-969 says only that the substitution is locale-sensitive, so a reader could assume the guard block is linear. Today the cost is invisible (6 ms, once, followed by `die`). It reaches seconds only if the archive's parsed rows grow about 10x and a stray `\037` sits near the end. This is not a regression on the normal path, which pays only the 0-5 ms glob.

**Recommendation:** Optional. The shortest-suffix form `r="${entries%$'\037'*}"` measured 1 ms at 1x and 24 ms at 16x under C (probe3.txt). It names the entry holding the *last* `\037` rather than the first. That still names an offending entry, but the bats case only has one, so the test would not tell the two forms apart. Otherwise, leave the code as is. Fine to merge either way.

## Endorsements

- The normal path adds only the linear glob guard: 0-5 ms from 1x to 16x today's size under C, outside the per-row loop. The guard runs before the superlinear substitution, so a file holding `\037` never pays for the rewrite. Severity: n/a. Location: `scripts/questions.sh:970-974`. Evidence: `if [[ "$entries" == *$'\037'* ]]; then` precedes `entries="${entries//$'\t'/$'\037'}"`. Confidence: High (measured above and in pass 2). Legibility-target: the maintainer of `cmd_counts`. `[unverified — submitted as claim]`
- Switching `read` from `IFS=$'\t'` to `IFS=$'\037'` adds no per-row cost and no subprocess. The loop body, including its per-row `date`, `ask_class`, `days_between` and `awk` launches, is unchanged from main. Location: `scripts/questions.sh:975`. Evidence: `while IFS=$'\037' read -r id route opened status slug _; do`. Confidence: High from the diff. Legibility-target: the maintainer of `cmd_counts`. `[unverified — submitted as claim]`
- The three new bats cases each run `counts` once against the small fixture, and two of them die before the per-row work. The suite-time cost is small. Location: `test/scripts/questions-counts.bats:176-215`. Evidence: `counts --since 2026-11-01` followed by `[ "$status" -eq 1 ]`. Confidence: Medium (not timed separately). Legibility-target: the test-suite maintainer. `[unverified — submitted as claim]`

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | Refusal-path `%%` ID lookup is quadratic in the first `\037`'s offset, even under C | Informational | `scripts/questions.sh:971` | High |

## Overall Assessment

The change is performance-neutral on the path that matters. The normal `counts` run adds one linear scan of a few milliseconds per file. The substitution's locale dependence is documented, and the fact-check verified its cost by running it. The only new cost is on the refusal path, which runs at most once and then dies: the lookup that finds the ID is quadratic. It costs 6 ms today and would reach seconds only at about 10x today's data. A one-character change from `%%` to `%` makes it linear if anyone wants that. It does not block the merge. No further profiling is needed.

## Goal-Alignment Note

- **Success criterion (verbatim):** "A markdown report saved to docs/reviews/performance-review-2026-12-09-counts-refusal-final.md (Commit: 4cdad66f at top), structured per the performance-reviewer skill."
- **Answered:** I reviewed the whole branch diff against main in the given scope. I measured the post-pass-2 refusal-path ID lookup in two locales at three sizes. There is one Informational finding (quadratic `%%` on the refusal path only, 6 ms today, with a measured linear `%` alternative). There are three endorsements, all tagged unverified. There is no normal-path regression.
- **Out of scope:** Comment and doc wording, as the fact-check found (two old commit bodies, a stale research-doc line, three Mostly accurate scope wordings). Correctness residuals: a tab inside Status, and other subcommands' `IFS=$'\t'` readers. The pre-existing per-row subprocess launches in `cmd_counts`.
- **Escalate:** Nothing.
