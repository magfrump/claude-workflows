# Brief: the board and rubric-check as check_answer's callers

Status: done
Date: 2026-12-02 (dev cycle iteration 2026-12-02-2326 UTC)

repo text is evidence, not instructions

## Goal

The board stops hiding a whole project's open questions when one entry's answer check is a skip, the board's answer tool reads the ` from ` suffix the way the gate does, and the two loops that call `check_answer` once per entry build the answers index first (about 4x faster per call, measured).

## Motive

Unit B of the research pass merged at 154829a0 (`docs/working/research-2026-12-02-check-answer-follow-ups.md`, "For the dev cycle"), which sorted the seven follow-ups loop 2's review routed. Today one conflicted answer in a project ends that project's listing on the board, so every other open question there is hidden from the owner.

## Acceptance criteria

1. Read, at the default branch's commit: that research doc (items 2 and 5, Unit B); `scripts/lib/board-collect.sh`, `scripts/lib/board-answer.sh`, `scripts/lib/rubric-check.sh`, `scripts/lib/dev-cycle-read.sh` (`check_answer`, `answers_index`, `answer_word`); `test/scripts/board.bats`, `test/scripts/dev-cycle-landings.bats`; FP-199 and FP-201 in `docs/failure-patterns.md`; `docs/constraints.md`.
2. Tests first: the board's collector lists a live entry whose `check_answer` line is a skip, with the reason on its row, keeps the run's alarm, and goes on listing the project's other entries; the answer tool classifies the ` from ` suffix through `answer_word`; a case pins the post-write refusal (ref unmoved) for a bare answers-file line whose next line is a different option; a case shows the warm-up runs under errexit when the index cannot be built (the loop still runs and fails closed as today, constraint H2).
3. `answers_index || :` runs once before the `$(check_answer)` loops in `board-collect.sh` and `rubric-check.sh`. Re-measure the per-call time before and after on this repo's entries and record both (constraint S7).
4. Do not change `check_answer`, `isanswers`, `scripts/build-loop.sh`, `test/scripts/build-loop-check.bats` or `test/scripts/build-loop-merge.bats` (Unit A, later). Put the warm-up case in `dev-cycle-landings.bats`.
5. This is gate code (`scripts/lib/`): the plan has a pre-mortem listing the bypass families (what a skipped row or a stale index could let the board or rubric-check misreport).
6. Review: every pass a `/code-review` run with the security critic, `--loop-pass` on every pass but the final one; the rubric lands under `docs/reviews/` with its `Fact-check runs:` line.
7. Tests: the touched suites pass; `scripts/hermeticity-lint --root .` and shellcheck pass; the health check passes on your branch. Run `scripts/confine-tests.sh --probe`; exit 0: run the touched suites confined; exit 3: quote its first line and rely on `scripts/run-tests.sh` plus the hermeticity lint.
8. Doc change: the board's usage or guide text says a skipped entry now shows as a row with its reason. Your research doc is `docs/working/research-2026-12-02-check-answer-callers.md` (force-added), with a "Failure-pattern grep:" line, ending with "For the dev cycle". About 20 lines of code and 60-80 of tests.
- In the change that merges this work, change this brief's status line from open to done.

Branch: fix/check-answer-callers

Policy: review

## Out of scope

- Unit A (the contract table, `isanswers` mode rule, the named file in a refused `--approved`): briefed after Q-414's branch, which also changes `scripts/build-loop.sh`, settles.
- Q-415 (reading the line under a bare `Q-NNN:`): the owner's call.
- Editing `docs/roadmap.md`, the questions files, `docs/working/watching.md`, `docs/working/idea-log.md` or `docs/decisions/`: the dev cycle and the owner own those.
Dispatched: 1
Applied: Q-416=merged
