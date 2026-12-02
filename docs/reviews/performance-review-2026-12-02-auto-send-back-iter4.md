Commit: 81056794

# Performance Review — fix/auto-send-back-skips-cap-gate (iteration 4 of 4, final confirming pass)

**Scope:** full branch, `git diff main...HEAD` (main=747d6ddb, HEAD=81056794), `docs/reviews/` records left out
**Date:** 2026-12-02
**Based on:** the merged code-fact-check (k=3): 0 Incorrect. Mostly accurate on five points, among them "a refused send-back runs tests before the cap decision".

## Data Flow and Hot Paths

The branch changes four files: prose plus a 10-line bash block in `workflows/review-fix-loop.md` § Hard cap, two bats cases in `test/skills/review-fix-discipline.bats`, a new research doc, and a brief's status line. The block runs by hand inside a review loop, once for each auto send-back of a branch at its cap. That happens a few times per brief at most, so it is a **cold path**. The block makes about 10 git calls on one branch, and the only one whose cost grows with the repo is the `git merge-tree --write-tree` call (one tree build over the changed paths). The run case runs on every `--fast` suite pass. That is warm for CI, but each run is bounded: one scratch repo with four files.

Since the last performance pass (`performance-review-2026-12-01-auto-send-back-final.md`), the code-relevant change is commit 75662ca2. It reorders the loop's prose (commit, then tests, then the block, then an empty `Cap-exempt:` commit) and changes 2 lines of test strings. The block itself is unchanged. Commit 7dc186a5 is a clean merge of main, and 81056794 only adds records.

Measured on this tip: `bats -f 'send-back block' test/skills/review-fix-discipline.bats` passed in 0.80 s wall (0.44 s user, 0.38 s system) in the sandbox on 2026-12-02. That is in line with the final pass's 0.5–0.6 s for the case alone plus bats startup.

## Findings

#### A refused send-back now pays one test-suite run before its cap decision

**Severity:** Informational
**Location:** `workflows/review-fix-loop.md`, § Hard cap, the paragraph after the send-back block
**Move:** Find the work that moved to the wrong place
**Classification:** Micro (one extra suite run per refused send-back, not growing with data) / Cold path (manual loop step, a few times per brief)
**Confidence:** High (on the ordering; the cost size is unmeasured)
**Legibility-target:** the loop author or owner who weighs the A10 fix
**Baseline:** no baseline available — flagged as speculative

Evidence (75662ca2, word diff): `The loop [-runs it after committing-]{+commits+} the merge or the [-fix, then-]{+fix and+} runs its [-tests ... -]{+tests, then runs+} the [-...-]{+block; on exit 0 it records+} ...`

Before this commit, the block ran right after the commit and before the tests. A send-back that the block refuses, such as a code conflict or a code gap fix, went to the cap decision without running the tests. Now the tests run first on every send-back, so every refused one pays one full test run before the refusal. The fact-check confirmed this ordering ("a refused send-back runs tests before the cap decision"). That run is not fully wasted. The merge or fix commit stays on the branch, and its result is real evidence for the cap decision. But if the decision is `escalate` and a fix follows, the next iteration runs the tests again. This is the price of A10: running the block after the tests is what makes it see a code fix made after a failed test, and it is a correctness fix. It costs at most one suite run per refused send-back, on a cold path.

**Recommendation:** None needed. Keep the order. If refused send-backs turn out to be common, a cheap pre-check could run the block once before the tests to skip a run that is bound to be refused, with the authoritative run still after the tests. The research doc set aside a second block run for the record commit, but this would be a different reason for a second run, so measure the refusal rate before adding it.

## Endorsements (evidence-gated)

- The block is unchanged by 75662ca2, so the final pass's cost profile still holds: about 10 git calls, with one `merge-tree --write-tree` as the only step whose cost grows with the repo. [read: workflows/review-fix-loop.md § Hard cap bash block; `git diff 75662ca2~1 75662ca2 --stat`: 2 files, 3+/3-, prose and test strings only]
- The `Cap-exempt:` record is one `git commit --allow-empty` with nothing staged. It writes one commit object that reuses HEAD's tree and builds no new tree from the working copy. [unverified — submitted as claim]
- The run case stays inside the `fast` category's "<1s each" limit (`scripts/run-tests.sh`, `--fast` usage line): 0.80 s wall including bats startup, measured on 81056794. [read: scripts/run-tests.sh usage comment; measured run above]

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | A refused send-back pays one test run before its cap decision (A10 reorder) | Informational | `workflows/review-fix-loop.md` § Hard cap, paragraph after the block | High |

Carried, not re-filed: rubric C9, the loose objects left by `git merge-tree --write-tree`. Nothing in this iteration changes it, and `git gc` cleans them up.

## Overall Assessment

The tip's performance posture has not changed from the final pass. The block is the same, it runs on a cold path, and both it and its run case cost very little: the run case measured 0.80 s, still under the fast limit with little room to spare. The one cost change on this branch is deliberate. The A10 reorder makes a refused send-back pay one test run before the cap decision, and that buys correctness. Nothing blocks the merge, and nothing needs profiling. If the run case gains more outcomes later, the fast-limit headroom noted in the last pass is the thing to watch.

## Goal-Alignment Note

- Success criterion (restated): a markdown report saved to docs/reviews/performance-review-2026-12-02-auto-send-back-iter4.md, structured per the performance-reviewer skill. Met.
- Scope covered: the whole branch, focusing on what changed since the final pass (75662ca2, 7dc186a5, 81056794) and re-measuring the run case.
- Out of scope: whether the reorder or the empty commit is correct, such as `--allow-empty` committing staged files (fact-check "Mostly accurate"). That is correctness, not cost. The research-doc record issues (the lost `## Tests` heading and the stale iteration-3 paragraph) are records, not performance. Anything that assumes a hostile author is out of scope under S1.
- Escalate: nothing.
- Decisions I made: I filed the test-before-block cost as Informational rather than leaving it out, so that the cost of A10 is on record. I did not re-file C9.
