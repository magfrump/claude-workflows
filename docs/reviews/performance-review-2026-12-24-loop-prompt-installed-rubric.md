Commit: a6be1214

# Performance Review — fix/loop-prompt-installed-rubric (last confirming pass)

**Scope:** `git diff 4e7d61e5..HEAD`, whole branch at a6be1214. Costs reviewed: prompt and skill text read by loops, extra model calls or steps, test time.
**Date:** 2026-12-24
**Based on:** the fact-check results in shared3.md (three replicates at a6be1214: 0 Incorrect, 0 Stale)

### Data Flow and Hot Paths

- `loop_prompt` prints once per dispatch, at most 4 per brief, and its text stays in that loop's context.
- The two workflows and two skill references are read by a loop a few times per session at most.
- The drift check is one headless model call per fix batch.
- The tests run at the local gate.
- None of this is a request path or a per-item path. By the skill's hot-path gate it is all cold.

Text sizes (`git show <rev>:<file> | wc -c`, base 4e7d61e5 against a6be1214):

| Text | Base (bytes) | Head (bytes) | Added |
|---|---|---|---|
| Prompt's review line (`scripts/build-loop.sh`) | 556 | 914 | 358 |
| `workflows/pr-prep.md` | 50,777 | 50,880 | 103 |
| `workflows/review-fix-loop.md` | 32,827 | 33,474 | 647 |
| `skills/code-review/references/rubric.md` | 44,801 | 44,992 | 191 |
| `skills/code-review/references/chat-synthesis.md` | 15,536 | 15,812 | 276 |
| **Total** | | | **1,575** |

That is roughly 400 tokens at about 4 bytes per token (an estimate), if a loop reads each file once. Commit 3ff3624f, the change since pass 2, accounts for 221 of those bytes. I do not raise it as a finding.

### Findings

#### 1. An oversized fix range skips the whole drift check, where a narrower range would still run

**Severity:** Informational
**Location:** `workflows/review-fix-loop.md:180-183`; `scripts/lite-review.py:307-309`
**Move:** Find the work that moved to the wrong place (a cheap catch left to the expensive pass)
**Classification:** Micro / Cold path (at most once per fix batch, only when the range exceeds 192 KB)
**Confidence:** Medium. The size cap and this branch's sizes are certain. How often a loop runs the check after committing its records is unknown.
**Baseline:** 285,819 bytes for `git diff f70833eb..a6be1214`, from `wc -c` on this branch, 2026-12-24
**Legibility-target:** for-author

**Evidence:**

`workflows/review-fix-loop.md:180-183`
```
the script; it never replaces the installed run. When there is no installed script, or it
exits non-zero or reports an empty diff, say so in the rubric under its `**Scope:**` line,
one line for each range left unchecked (`Fix-commit drift check: not done for <range>, <reason>`),
and go on to the full pass. A reply it prints after `PARSE FAILURE` may still hold findings:
```
`scripts/lite-review.py:307-309`
```
    if len(diff) > args.max_diff_kb * 1024:
        sys.exit(f"lite-review: diff is {len(diff)//1024}KB > --max-diff-kb "
                 f"{args.max_diff_kb}; use the full review path")
```

One non-zero exit is caused by size alone, before any model call. A loop reaches it if it commits its review records before running the check. On this branch the fix commit's own range (`f70833eb..3ff3624f`) is 11,421 bytes. Adding the records commit takes it to 285,819 bytes, over the 196,608 cap. The text then sends the loop to the full pass, although re-running on the fix commits alone would cost one ordinary lite call. The refusal is older than this branch and the fall-through is the safe default under H2, so nothing is lost silently. "One line for each range" already allows splitting a range; it just does not suggest it.

**Recommendation:** Optional, and not a reason to hold the branch. If the paragraph is next edited, say that a range refused for size is first retried on the fix commits without the review records.

#### 2. Coverage note: testing a script change adds a second lite call, only on branches that edit the script

**Severity:** Informational
**Location:** `workflows/review-fix-loop.md:178-180`
**Move:** Count the hidden multiplications
**Classification:** Micro / Cold path
**Confidence:** High that the text asks for a second call; Medium on total cost
**Baseline:** $1.95 for ten Sonnet 5.5 calls at list price (about 20 cents a call), from `docs/working/research-2026-12-15-fix-drift-replay.md:18`; not re-measured
**Legibility-target:** for-orchestrator-synthesis

**Evidence:**

`workflows/review-fix-loop.md:178-180`
```
the check that reads its own fixes. To test a change to the script on purpose, also run the
checkout's `scripts/lite-review.py` with the same arguments and record that run as a test of
the script; it never replaces the installed run. When there is no installed script, or it
```

This is the only extra model call the diff asks for, and it is conditional. The research doc counts 5 of 125 build-loop merges in 30 days that changed `lite-review.py`. The spend is small and buys the H1 separation. Pass 2 raised the same note, and commit 3ff3624f does not change it.

**Recommendation:** None.

### Status of pass 2's findings

- **Parse failure dropping paid-for output (rubric C8):** closed. `workflows/review-fix-loop.md:183-184` now reads "A reply it prints after `PARSE FAILURE` may still hold findings: / read it as candidate findings first, as with rows not parsed."
- **New prompt test repeats its neighbour's fixture (rubric C12):** the acknowledgement's reasoning holds. The new test took 910 ms and its sibling 1,151 ms (`bats -T`, one run, load average about 46).

### Endorsements (evidence-gated)

- For a loop that is not testing the script, the "Which copy runs" text changes which path is run and what is recorded. It asks for no retry and no additional model call. `[read: workflows/review-fix-loop.md:177-184]`
- `workflows/pr-prep.md` points to the linked section for the test route, the missing script and the failed run instead of repeating them. `[read: workflows/pr-prep.md:233]`
- An empty diff returns before the model call, so the new "empty diff" line records a run that cost no tokens. `[read: scripts/lite-review.py:304-306]`

### Summary Table

| # | Finding | Severity | Location | Confidence | Legibility-target |
|---|---------|----------|----------|------------|---|
| 1 | Oversized fix range skips the whole drift check | Informational | `workflows/review-fix-loop.md:180-183` | Medium | for-author |
| 2 | Coverage note: second lite call when testing a script change | Informational | `workflows/review-fix-loop.md:178-180` | High / Medium | for-orchestrator-synthesis |

### Overall Assessment

Nothing here should hold the branch on performance grounds. The branch adds about 1.6 KB across five texts. Its one extra model call is conditional and rare. The two other tests I timed took 130 ms (`review-fix-discipline.bats`, the drift-check test) and 42 ms (`subagent-context-delivery.bats`, the fallback-line test). Finding 1 is an optional wording improvement about behaviour that predates the branch. No further benchmarking is needed.

## Goal-Alignment Note

- **Success criterion:** a critique in the performance-reviewer skill's format whose findings each quote verbatim evidence with path:line.
- **Answered:** yes. Text size, extra model calls and test time were each measured or traced. The four tests I ran passed: the new prompt test, its sibling, the drift-check test and the fallback-line test. I did not run the full bats files.
- **Out of scope:** rubric A4 (exit conditions read from the branch's workflows), which I did not re-derive; correctness, security and wording that has no cost effect; the size of the review records under `docs/reviews/`, except where they enter the drift check's range.
- **Escalate:** nothing.
