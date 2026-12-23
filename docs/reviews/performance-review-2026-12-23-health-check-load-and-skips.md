Commit: fd37b562

# Performance Review — fix/health-check-load-and-skips (final confirming pass)

**Scope:** `git diff main...HEAD` (base 525aa083), chiefly `scripts/health-check.sh` checks 5 and 11, `scripts/run-tests.sh`, and the new test cases
**Date:** 2026-12-23
**Based on:** the Stage 1 fact-check summary at fd37b562 (three replicates, no Incorrect verdict)

## Data Flow and Hot Paths

Every path is cold: this is a gate a developer or build loop runs, and nothing serves requests. Two parts repeat work.

- **Check 5** runs a background loop during each of the two test sets. Every 2 s it lists the run-log directory, counts `failed ` lines in the newest log and replaces a small state file. It takes at most three load readings per set.
- **Check 11** reads 7 docs here. Per doc it runs one `git log`, then one `git ls-files` per listed path outside parentheses (25 paths), and a second history walk only for a path `ls-files` does not find. History is 6,769 commits.

Timings were taken on a heavily loaded machine (1-minute load average 54), so CPU time is the figure to use.

## Findings

No findings.

## First-pass findings, checked again

**Finding 1 (history walked for every listed path): fixed.** At `scripts/health-check.sh:1010-1011`:

```bash
            if ! found="$(git -C "$REPO_ROOT" ls-files -- "$path" 2>/dev/null)" || { [[ -z "$found" ]] \
                    && ! found="$(git -C "$REPO_ROOT" log -1 --full-history --format=%h -- "$path" 2>/dev/null)"; }; then
```

The second command now runs only when `ls-files` printed nothing. Git calls were counted with a logging wrapper; times are two runs of `check_doc_freshness` for each script, on this worktree.

| | main | First pass (d4e152b5) | Now (fd37b562) |
|---|---|---|---|
| git calls in check 11 | 7 (first pass's count) | 57 | 32: 7 `log --since`, 25 `ls-files`, 0 `--full-history` |
| CPU time | 0.51 s, 0.44 s | not measured | 0.72 s, 0.76 s |
| Wall time | 1.07 s, 0.85 s | 1.74 s, 1.97 s (lower load) | 1.16 s, 1.53 s |

About 0.26 s of CPU remains as the cost of the new check. A path git does not know costs one full history walk: 0.07 s CPU for a plain path and 0.15 s for a glob. It is paid only for paths that are deleted or mistyped.

**Finding 2 (the watcher keeps looking after its third reading): declined in the first pass, not raised again.** The fixes since then added an `mv` to each look. The cost is still about 18 ms CPU per look (0.71 s over 40 calls against the main checkout's logs).

## Endorsements

- For a listed path that git tracks, check 11 starts no `git log --full-history`. [unverified — submitted as claim]
- A green set takes no load reading. [unverified — submitted as claim]
- The category check in `collect_tests` starts no extra process per test file. [unverified — submitted as claim]

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| — | No findings | — | — | — |

## Overall Assessment

Nothing found here should hold the merge. The first pass's one finding worth fixing is fixed, and the later fixes did not measurably change the cost of a look. The branch now adds about 0.26 s of CPU to check 11 and under 1% of one core while tests run. No further profiling is needed.

## Goal-Alignment Note

- **Success criterion restated:** a performance review of the full branch diff, structured per the performance-reviewer skill and saved at this path, so the branch can be reviewed before it merges.
- **Answered:** whether the first pass's finding is fixed, what check 11 costs now, and whether the later fixes made the watcher dearer. All were measured.
- **Out of scope:** correctness, security and interface questions; the declined watcher point. The new test cases were not timed again (1.7 to 1.8 s in total in the first pass), and no full suite was run, as instructed.
- **Escalate:** nothing.
