Commit: dc0a1cb9

# Performance Review — fix/refused-range-line-conflict

**Scope:** `git diff main...HEAD` at dc0a1cb9 (full branch; the runtime change is all in `scripts/lib/dev-cycle-read.sh`)
**Date:** 2026-12-22
**Based on:** Stage 1 fact-check summary in shared4.md, plus my own process-count probes (old code at 0826f604 against new code)

## Data Flow and Hot Paths

`check_answer ID` runs once per entry. For each entry it walks every row of the answers files (`ANS_ROWS`).

**What the branch adds**
- `option(r)` runs once per range line inside an awk pass that already existed.
- For an answered entry that a refused range line contradicts, it adds one `line_commit` (git blame) and one `entry_at` (up to two `git cat-file | awk` over the questions files).
- `entry_at` adds one `git ls-tree` for each questions file it fails to read or finds missing.

**Sizes today**

| Item | Value |
|---|---|
| Live entries | 7 |
| Archived entries | 451 |
| Questions archive | 1.84 MB |
| Answers files | 29 |
| Range lines in them | 1, and the reader takes it |

**How often each caller runs it**
- The board checks only the live `you:*` entries.
- `approval-reask-scan.sh` checks earlier merge entries. There are 155 merge entries, which is an upper bound on its checks.
- The merge gate checks one ID.
- `--check-answer` checks the IDs it is given.

**Path temperature:** warm-to-cold operator scripts. The per-entry loop is the only multiplier, and there is no request path.

**Process counts, new against old**

| Case (`--check-answer`) | Old | New |
|---|---|---|
| This repo's data, 25 archived IDs | 1 blame, 79 cat-file, 80 ls-tree | identical |
| Same, plus one `Q-1..500: [2] or so` | 1 blame, 80 cat-file | 14 blame, 106 cat-file |
| Fixture: 10 answered entries, 1 refused line that does not reach them | 0 blame, 11 cat-file, 22 ls-tree | 10 blame, 31 cat-file, 32 ls-tree |
| Same, 5 such lines | 0 / 11 / 22 | 50 / 111 / 72 |
| Same, 10 such lines | 0 / 11 / 22 | 100 / 211 / 122 |

All fixture rows have no `questions-archive.md`. That is why ls-tree rises there.

## Findings

#### 1. A stale refused range line costs a blame and a questions-file scan per line, per entry, on every listing

**Severity:** Low
**Location:** `scripts/lib/dev-cycle-read.sh:1657-1658` (inside the `ANS_ROWS` walk)
**Move:** Count the hidden multiplications
**Classification:** Macro (lines × entries) / Cold (operator listing, small N today)
**Confidence:** High on the scaling (executed); Medium on whether it will ever matter
**Baseline:** 0 git blames on the old code for 10 answered entries beside 10 refused non-reaching range lines (my git-wrapper process count, 2026-12-22); the new code runs 100
**Legibility-target:** maintainer of `check_answer`

When a contradicting line reaches the entry, the walk returns at once, so the cost is one blame per entry. When it does not reach (`entry_at` returns 1), the walk goes on to the next line. M such lines over N entries then cost M×N blames and up to 2×M×N cat-file/awk scans. Nothing is remembered between entries, although a line's commit is the same for all of them.

These lines are also permanent. An old `Q-A..B: [2] …` whose span covers later-filed entries keeps costing until someone edits it. A line over 20 entries wide counts too.

On this repo a blame took 6 to 43 ms and an `entry_at` that reads both files took 47 to 96 ms, at load 38. One such line spanning all 155 merge entries would add at most roughly 8 to 22 s to an approval scan. That figure is derived, not run, and the real number is lower because only entries holding a different option pay. Today the cost is zero, because no refused range line exists here.

**Recommendation:** No change needed to land. If refused range lines start to accumulate, date a refused line that holds an option once in `answers_index`, beside the existing call at line 1370. That makes it M blames instead of M×N, but every listing then pays for M blames even with no conflict. A lazy memo inside `check_answer` would not help the board, the rubric check or the approval scan: they call it in `$(...)`, where the memo is lost. The `entry_at` scans would remain either way.

#### 2. `entry_at` starts an extra `git ls-tree` per check when a questions file is absent at that commit

**Severity:** Informational
**Location:** `scripts/lib/dev-cycle-read.sh:1564-1567`
**Move:** Count the hidden multiplications
**Classification:** Micro (one short process) / Cold
**Confidence:** High
**Baseline:** 22 ls-tree calls on the old code for 10 entries beside one plain non-reaching range line, in a repo with no `questions-archive.md` (my process count, 2026-12-22); the new code makes 32
**Legibility-target:** maintainer of `check_answer`

This also affects plain, accepted range lines, not just refused ones. In a repo that has never archived a question, each entry × non-reaching range line pays one more process (72 against 22 with 5 lines, 122 against 22 with 10). It buys the difference between "missing" and "unreadable", which the fix needs. An entry found in `questions.md` returns before this code. This repo has both files, so it pays nothing.

**Recommendation:** Leave it. If it ever matters, look up both paths with one `ls-tree` before the loop.

## Endorsements

- On this repository's current data the change adds no git processes: identical blame, cat-file, ls-tree, log and rev-parse counts over a 25-ID sample of archived entries. [unverified — submitted as claim] (I executed this; the fact-check has no numbered claim for it.)
- Dating the line only when the options differ keeps the blame off entries with no conflict: in the fixture with one recorded option and one contradicting line, blames equalled the number of contradicted entries. [unverified — submitted as claim] (Also executed by me.)
- The new HINT value adds no pass over the answers files: it is one more `option(r)` call per range line in the existing awk program. [read: scripts/lib/dev-cycle-read.sh:1274-1300] (`option` itself is in `OPTION_AWK`, which I did not open, so its cost is assumed small.)

## Endorsement claims

Conclusions above that rest on something I did not execute:
- The board checks only live `you:*` entries, and the approval scan checks at most one earlier entry per merge entry. I read this in `board-collect.sh` and `approval-reask-scan.sh`; I did not run either script.
- A lazy memo would be lost in the `$(...)` callers. This is from reading the three call sites.
- The 8 to 22 s bound is 155 × (measured blame + measured `entry_at`), not a timed scan.
- `option()` is cheap (not opened).

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | Refused, non-reaching range lines cost a blame and a scan per line per entry | Low | `scripts/lib/dev-cycle-read.sh:1657-1658` | High / Medium |
| 2 | Extra `ls-tree` per check when a questions file is absent | Informational | `scripts/lib/dev-cycle-read.sh:1564-1567` | High |

## Overall Assessment

Nothing here should hold the landing. The branch costs nothing on today's data. When a refused range line contradicts an entry, the added work is one blame and one or two file scans for that entry. The only scaling risk is finding 1's lines × entries product, which needs several stale refused range lines to be noticeable. The research doc's sentence "A git blame is added only for an answered entry that such a line contradicts" matches my counts, but it leaves out that the cost repeats per line when the line does not reach the entry. I took no old-against-new wall-clock comparison, so I cannot settle the 0.05 s user-time difference one fact-check replicate saw. The equal process counts mean it does not come from extra git calls.

**Probe state:** all probes ran under `timeout` in `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-refused-range-line-conflict/c2/6NhEHM`; none was running when I checked after the last fixture run. I wrote nothing in the checkout.

## Goal-Alignment Note

- **Success criterion restated:** a performance review in the skill's format, returned whole, with `Commit: dc0a1cb9` first and every finding carrying severity, file:line, evidence and a fix.
- **Answered:** yes. Two findings, Low and Informational, both with executed process counts.
- **Out of scope:** correctness of row 26, the symlink case, the skip-to-keep change, and doc accuracy beyond the timing section.
- **Escalate:** nothing.
