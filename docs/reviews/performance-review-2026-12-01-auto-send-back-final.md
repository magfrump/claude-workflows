# Performance Review — fix/auto-send-back-skips-cap-gate, final confirming pass

**Scope:** `git diff main...HEAD` at 20624360 (`workflows/review-fix-loop.md` § Hard cap, `test/skills/review-fix-discipline.bats`, `docs/working/research-2026-12-01-auto-send-back-skips-cap-gate.md`; the `docs/reviews/` files are this loop's own review records)
**Date:** 2026-12-01
**Based on:** the Stage-1 merged fact-check summary in the shared review block (`docs/reviews/code-fact-check-report.md`), timings measured for this pass (below), and the pass-1 and pass-2 performance reports as advisory context

## Data Flow and Hot Paths

The branch adds one prose rule and two things that cost something to run.

1. **The 10-line bash block in § Hard cap** (`workflows/review-fix-loop.md:34-45`). The loop runs it once per send-back pass, and only on a branch that has already used its three iterations. This path is **cold**: send-backs are capped per brief by the dev cycle's dispatch count (`skills/dev-cycle/SKILL.md:811`, "`--status` reads its DISPATCHED under 3"). Since pass 2, the block gained four guards ahead of the merge: a `MERGE_HEAD` check, a `git status --porcelain` limited to paths outside `docs/`, `grep`/`cut` reads of the rubric in place of `sed`, a `case` sha check, and a pair of `rev-parse` calls. Of these, only `git status` scales with the size of the working tree. It stats the tracked files outside `docs/`.
   - **Measured.** I extracted the block with the bats case's own `awk` and ran it in a `--shared` scratch clone of this branch (5,198 commits, 5,440 tracked files, git 2.39.5). The rubric's `Commit:` and `Loop closed at` lines both named HEAD. Load average was 7.8–9.4 on 16 cores.
     - REVIEWED = HEAD, exit 0: 419 ms on the first run, then 47 ms and 47 ms. The first run follows a fresh checkout and pays a one-time index refresh.
     - After merging the current `/workspace` main into the branch, exit 0: 52, 56 and 58 ms.
     - The new `git status` line alone: 48 ms for 3 runs, about 16 ms each.
   - Next to the test suite that the exempt pass still runs, the block costs nothing worth counting.
2. **The run case "the send-back block exits 0 only for an unchanged code diff"** (`test/skills/review-fix-discipline.bats:95-157`). It runs on every `scripts/run-tests.sh --fast` run and on every full run. It builds one scratch repo in `$BATS_TEST_TMPDIR`, makes about 20 commits, 5 merges and 4 hard resets, and runs the extracted block 12 times (11 through `check`, 1 with `RUBRIC` empty). That comes to roughly 100–150 short git processes. It makes no network calls and stores nothing outside the bats temp dir.
   - **Measured.** I ran each 3 times under `timeout`, at the same load, and all runs passed:
     - The run case alone (`bats -f "only for an unchanged"`): 788, 669 and 718 ms wall, including bats startup.
     - The neighbouring string-pin case alone (`bats -f "skips the cap decision"`): 204, 182 and 176 ms wall, which is about the cost of bats startup.
     - The whole file, 7/7 ok: 1113, 895 and 877 ms wall.
   - So the run case itself takes about 0.5–0.6 s. Pass 2 measured the 7-outcome version at 0.45–0.47 s with startup, at load 7.7. A rough comparison puts the growth near +0.25 s, from the five added outcomes.
   - The `fast` limit is "pure function tests, <1s each" (`scripts/run-tests.sh:26`). The runner does not enforce it. The case is under that limit, and the file is near 1 s only in total, across 7 tests.
3. **Loop cost, which is the point of the rule.** At-cap send-backs fall into three kinds:
   - A send-back that passes the block, whether a docs-only gap fix, a clean merge of main, or a conflict that lay only under `docs/`, avoids a counted review pass. That means a `/code-review` fan-out (a fact-check, then the critics) and, in away mode, an `escalate` owner question.
   - A send-back with a code conflict, or with a code fix after a failed test, still pays both. This is by design, because its resolution is code no reviewer has read.
   - Pass 1's Low finding was that conflict send-backs and gap fixes made without merging main never qualified. A1 and A2 closed that gap, and outcomes 1 and 2 of the run case expect exit 0 on exactly those two paths.

## Findings

No findings.

## Endorsements (evidence-gated)

- On a reject, the block stops before it spends anything on the merge. Every guard ahead of `git merge-tree` (`MERGE_HEAD`, `status`, the rubric reads, the sha `case`, the `rev-parse` pair, `--is-ancestor`) ends in `exit 1`. So a refused send-back never pays for `merge-tree --write-tree` or the diff. [read: workflows/review-fix-loop.md:35-41]
- The conflict-path filter and the final diff both reuse the single `merge-tree` output held in `$out`. The docs-only conflict path therefore adds no second merge or diff process. [read: workflows/review-fix-loop.md:42-44]
- Claim: an exempt send-back saves one full `/code-review` dispatch set (fact-check plus 3–4 critics, the pattern this loop's own passes used) and, in away mode, one `you: judgment` owner question per qualifying send-back. It still runs the tests. [unverified — submitted as claim]
- Claim: the run case's cost stays bounded and local, because every git object it writes lives under `$BATS_TEST_TMPDIR`, which bats removes, and because `pin_hermetic_git` keeps an inherited `GIT_DIR` from sending its writes elsewhere. [unverified — submitted as claim]

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| — | No findings | — | — | — |

## Overall Assessment

The final tip costs very little to run. The send-back block takes about 50 ms on a 5.4k-file checkout once the index is warm, and about 0.4 s on the first run after a checkout. It runs on a cold path, a few times per brief at most. The new `git status` guard adds about 16 ms. The run case now takes about 0.5–0.6 s, up about 0.25 s from pass 2 because it checks five more outcomes. That is still inside the `fast` category's "<1s each" limit, though with less room than before. If later passes add more outcomes, splitting the case or retagging the file would be the lever, and nothing needs doing now. The rule's loop-cost aim holds for clean merges, docs-only conflicts and docs-only gap fixes. Code conflicts and code fixes after a failed test still pay for a review pass and an owner question, by design. Pass 1's Informational note that `merge-tree --write-tree` leaves loose objects still applies unchanged and is not re-filed. Nothing needs profiling.

## Goal-Alignment Note
- Success criterion (restated verbatim): a markdown report saved to docs/reviews/performance-review-2026-12-01-auto-send-back-final.md in the worktree, structured per the performance-reviewer skill.
- Answered: yes. I timed the block on the final tip in a full-size clone, timed the run case and the whole file against the `fast` limit, and set out the loop-cost effect: which send-backs save a dispatch set and an owner question, and which still pay.
- Out of scope: fact-check Claims 1 and 8 (the rubric's split amber table, and whether a failing send-back's merge commit stands) are correctness and process questions, not cost questions, and are escalated to the orchestrator. Also out of scope are Claims 3 and 4 (whether the run case detects removal of the `${RUBRIC:?}` guard), which belong to test strategy, and any finding that assumes a hostile author (S1).
- Escalate: nothing.
- Decisions I made: I read "<1s each" (`scripts/run-tests.sh:26`) as a per-test limit, not a per-file one. I submitted the saved-dispatch count and the hermetic-cost claim as unverified, not as Confirmed Good. I did not file the case's shrinking headroom as a finding, because it is under the limit and the limit is not enforced.
