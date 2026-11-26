# Research: a full review-fix loop for the questions script, the feedback script and the write guard

- **Goal**: Give three units that merged on 2026-11-20 after one hand-briefed reviewer per pass (40e34124, 7e0e6ce3, 9080c90e) the full review-fix loop they skipped, with every pass a `/code-review` run and every open red and amber row fixed or routed.
- **Problem framing**: The code of three merges is on main with only one reviewer's read behind it, and the one measured case of that practice let three defects through. Considered and discarded: "re-review only the lines a later merge has not replaced" (nothing was replaced: every code line of the three units is still on main, see "What is still on main").
- **Project state**: loop 3 of five in the roadmap item "Agent: full review-fix loops for the changes that merged on one-reviewer passes" · the board's loop (loop 1) runs beside it on other files · not blocked (cite: docs/working/briefs/2026-11-26-questions-feedback-guard-review-fix-loop.md)
- **Task status**: in-progress (research done, estimate stated, pass 1 next)

Brief: `docs/working/briefs/2026-11-26-questions-feedback-guard-review-fix-loop.md`, read at 649e7a0b. Branch `fix/questions-feedback-guard-review-fix-loop`. Merge policy: review.

## Token estimate (stated before the first pass, brief criterion 7)

Counted as each agent's `subagent_tokens`, as the measurement in `runs/review-arms/q377-2026-11-25/results.md` counts them; the session's own reading and writing is not in these figures.

| Pass | What runs | Estimate |
|---|---|---|
| 1 (loop pass) | three runs, one per code area: one fact-check agent and three critics each, twelve agents | 1.65M to 2.1M |
| 2 (loop pass) | one run on the fix commits: one fact-check agent and the critics the fixes call for | 0.45M to 0.7M |
| 3 (final confirming pass) | one run on the whole scope: three fact-check agents, the critics, one run on the critics' own claims | 1.2M to 1.5M |
| **Loop** | | **3.3M to 4.3M** |

The cycle's estimate was "about 2.2M for one unit's loop, more here since three units need a first pass"; by its arithmetic two more first passes at about 0.7M each give about 3.6M. If pass 1 alone passes 2.6M, the overrun is recorded here before pass 2 starts.

### Actual

Filled in as each pass ends (see "Passes").

## What exists

### The three units and what is still on main (brief criterion 2)

Each unit's code diff was read as `git diff SHA^1 SHA -- . ':!docs'`. [observed] `git diff --stat SHA HEAD -- FILES` for each unit's files:

| Unit | Files (outside `docs/`) | Lines | Still on main at 649e7a0b |
|---|---|---|---|
| 40e34124 `fix/questions-check-section` | `scripts/questions.sh`, `test/questions-doc.bats` | 285 added, 21 removed | every line: neither file has changed since this merge |
| 7e0e6ce3 `fix/ingest-project-rename` | `scripts/harness-feedback.py`, `test/scripts/harness-feedback.bats`, `guides/harness-feedback.md`, one line each of `guides/cross-project-board.md` and `test/scripts/board.bats` | 408 added, 35 removed | the script and its suite are unchanged since this merge. The guide's lines from this unit are intact; 41b33eba (`docs/guides-pasted-examples`) later changed only the "How to file" code block above them. The two board lines belong to the board's loop and are read, not edited |
| 9080c90e `fix/six-still-true-rows` | `hooks/guard-trusted-writes.py`, `scripts/lite-review.py`, `scripts/questions.sh`, and their three suites | 141 added, 23 removed | the hook and `lite-review.py` are unchanged since this merge. Its `questions.sh` hunks (the header comment on write targets and `assert_write_target`'s `.git/` refusal) are intact under 40e34124, which merged later and changed other hunks. `test/hooks/guard-trusted-writes.bats` gained five lines from 11202839 (`test/hook-tests-that-cannot-fail`), outside this unit's cases |

Merge order on main: 9080c90e, then 7e0e6ce3 and 40e34124. The brief's note that `scripts/questions.sh` "gained `counts`" later does not hold: `counts` predates all three units, and 40e34124 only moved its lib lookup into `need_lib`.

### What each unit does

- **40e34124**: `questions.sh check` now reads each entry's section through the dev cycle's fence reader (`FENCE_AWK` in `scripts/lib/dev-cycle-read.sh`, loaded by the new `need_lib`). An owner entry in `questions.md` outside `## Open` is refused, or only warned when it was opened before `LEGACY_BEFORE` (`section_problem`). An entry the reader cannot place (odd fence line, unclosed fence) is named (`unplaced_why`). `migrate` drops each `##` heading other than Index and Open that holds only blank lines (`live_without_empty_headings`).
- **7e0e6ce3**: `harness-feedback.py ingest` refuses a renamed project instead of storing or seeding it twice (`ingest_refusal`, `stored_match`, `read_stored`, `seed_re`), and a new `rename STORED NAME` command moves the stored copy, sets its `Project:` line and rekeys its idea-log seeds (`cmd_rename`, `replace_file`). `pending` uses the same `stored_match`.
- **9080c90e**: the write guard denies a `..` spelling whose folded form is a HARD path, where it used to defer (`classify_path`, a second deny text in `main`); `lite-review.py`'s docstring says only `fix-drift` has a wired caller, with a bats case pinning the callers; `questions.sh` refuses a default path that resolves inside `.git/`.

### Earlier review records

- `docs/reviews/code-review-rubric-2026-11-20-ingest-project-rename.md`: two one-reviewer passes; five ambers (four fixed, A1 Won't-Fix with a revisit trigger: `pending` reads no idea log), four green rows.
- `docs/reviews/code-review-rubric-2026-11-20-six-still-true-rows.md`: two one-reviewer passes; three ambers fixed; C5 (`docs -> .GIT` on a case-insensitive filesystem) and C6 (only `init` exercises the `.git/` refusal) Won't-Fix.
- 40e34124 has no rubric file; its one review round is in its research doc (`docs/working/research-2026-11-20-questions-check-section.md`) and commit e7f48ca1.
- `docs/reviews/override-log.md` (387 KB) was searched by the five code paths, not read in full. Rows that can match this scope: 2026-09-21 N2, A8 and A7 (Defer: Bash write shapes the guard does not see; `scripts/` linked whole), 2026-10-12 two `questions.sh` index rows (marker lines in prose; the summary line), and the six 2026-11-20 `fix/six-still-true-rows` rows. They are handed to every reviewer as considered overrides.

## Invariants

- `questions.sh` output that other repos' files or scripts depend on does not change, or the change is named here and `bash scripts/lib/migrations.sh check` is run (brief criterion 6). [observed] the script is the gate's own code (`GATE_CODE` in `scripts/lib/dev-cycle-read.sh`) and `scripts/dev-cycle.sh` parses `questions.sh open`.
- `harness-feedback.py pending`'s lines are parsed by the board (`scripts/lib/board-*`, `test/scripts/board.bats`), which this loop does not edit: a fix here keeps every `pending` line byte for byte, or is routed to the board's loop.
- The guard never returns `ask` on a HARD path (an ask overrides `permissions.deny`, the hook's own header), and fails closed (constraint H2).
- Existing bats cases pass unchanged, or each change to one is named and justified (brief criterion 5).
- None of the files in scope matches `hooks/live-verify-gate.sh`'s `enforcement` or `host_tools` patterns (both are `devcontainer-config/` paths) [observed at `hooks/live-verify-gate.sh:83,91`], so no fix here needs a `Live-verified:` trailer or the enforcement-file pre-mortem. The guard hook is still a hook that judges writes, so the security critic reads it on every pass that covers it (brief criterion 3).

## Prior art

- The loop record this one follows: `docs/reviews/code-review-rubric-2026-11-25-dev-cycle-owner-facing-fixes.md` (reviewers return reports as messages, the rubric is the record of each pass, the diff is read from one saved copy).
- "Review of code already on main" (`skills/code-review/references/rubric.md`): the commit that adds the rubric lands only after every open red and amber row is fixed or routed.

## Gotchas

- Failure-pattern grep: FP-113, FP-184, FP-189 (see Prior failures)
- All four code files are already over the ~400-line cap before this loop (constraint S8): `scripts/questions.sh` 942 lines, `scripts/harness-feedback.py` 655, `hooks/guard-trusted-writes.py` 584; the suites are 869, 637 and 1,271. A fix adds as little as it can and the count is given per file in "Passes".
- Subagents' report files are refused by this harness, so each reviewer returns its report as its final message and keeps working files in its own scratch directory.

### Prior failures

Grep: `grep -inE 'questions\.sh|harness-feedback|guard-trusted-writes|lite-review|fence|section|rename|symlink|normpath|seed' docs/failure-patterns.md`, read for the entries about this code.

- FP-113 (every existing clone fails a new pre-run gate): the reason 40e34124 only warns for entries opened before `LEGACY_BEFORE`. A fix that tightens `check` must not start refusing files that pass today in other repos.
- FP-184 (a missing questions file read as "nothing open"): a reader of these files fails closed.
- FP-189 (ingest overwrote an empty stored copy because an empty list is a prefix of any list): 7e0e6ce3's own entry; comparisons on entry lists check the name first.

## Design choices

### How the passes are cut (divergent design, Path A)

The choice: three merges, two of them touching `scripts/questions.sh`, 913 changed code lines in all, one branch and one rubric.

Prior pruning grep: no matches found for [review pass, per unit, loop-pass, split] in `docs/decisions/*.md` "Pruned candidates" sections that bear on cutting one loop over several merged units. Decision log rows 59 (batches reviewed per item), 62 (the ~400-line unit cap) and 63 (the final pass at three fact-check runs) are the adjacent decisions and are applied below.

Candidates:

1. One run per pass over all three merge diffs.
2. Three runs per pass, one per merge.
3. Pass 1 as three runs, one per code area as it stands on main (questions; feedback; guard and lite review); later loop passes one run on the fix commits; the final pass one run over the whole scope with three fact-check agents.
4. As 3, with the final pass also cut by area (nine fact-check agents).
5. Three loops on three branches.
6. As 3, with the final pass reading only this branch's fix commits.
7. Leave the units as reviewed (one reviewer per pass).
8. Fact-check agents only, no critics.
9. Two runs: the guard hook alone, everything else together.
10. One run per file.
11. Free-of-cost ideal: every pass per area at three fact-check agents, each critic on two models.

Constraints. Hard: the brief's criterion 3 (every pass a `/code-review` run, loop-pass on all but the final one, which makes three fact-check runs; security on every pass that reads the hook), criterion 2 (scope is the three merge diffs), criterion 4 (one rubric, one fact-check count per pass), its one branch, and the loop's cap of three iterations. Soft: S7 (a cost cut in review is recall-neutral or measured), S3 (use the skill as written), S8 and decision log row 62 (review units of about 400 lines), the roadmap item's grouping "by code area as it stands on main", and the cycle's estimate.

| # | Verdict | Why |
|---|---|---|
| 7 | pruned, hard | the owner's answer Q-384 (the archived entry that restored the review policy) and criterion 3 |
| 8 | pruned, hard | criterion 3: a pass is the whole skill run |
| 5 | pruned, hard | one branch and one rubric in the brief; a split is for a part that will not converge |
| 6 | pruned, hard | criterion 2: code no fix touches would get one fact-check draw, and the final pass exists to redraw it |
| 1 | pruned, soft | 913 changed lines in one pass is over twice the unit cap, and a first-red stop in one area would skip the critics on the other two (S7) |
| 9 | pruned, soft | still an 800-line first pass |
| 10, 11 | pruned, soft | about three times candidate 3's cost with no measurement behind the gain |
| 2 | survives | fits every hard line; splits `questions.sh` between two runs |
| 3 | survives | fits every hard line |
| 4 | survives on recall, fails criterion 3's "three fact-check runs" and criterion 4's one number per pass; about 2.3M more |

Decision: **candidate 3**. It costs the same as 2 and puts both units' `questions.sh` hunks before one reviewer, which is how the roadmap item cuts the five loops. Against 4, the brief's own wording and estimate describe one final run. What 3 gives up: the final pass's agents read about 950 changed lines across three areas at once, at the edge of the skill's ~1,000-line triage rule. Mitigation: the final pass hands every agent the three per-area diffs as separate files and one claims list per area; pass 1 has already read each area on its own.

Areas for pass 1:

| Area | Diff | Changed lines |
|---|---|---|
| Q | 40e34124 whole, and 9080c90e's `scripts/questions.sh` and `test/questions-doc.bats` hunks | about 358 |
| F | 7e0e6ce3 whole (the two board lines read only) | 443 |
| G | 9080c90e's hook, `lite-review.py` and their two suites | about 112 |

### One-line choices

- Fact-check scope is the code diffs (comments, docstrings, usage text, the guide, test names and comments). Commit messages and `docs/` are context: the brief cuts the diffs with `':!docs'`, and a merged commit message cannot be edited.
- Diff delivery: each area's diff is saved once in the scratch directory and every agent of a run reads that copy, then the enclosing files (the skill's "inline-diff-only" rung by size, delivered as a file so it is not pasted into each prompt; the A8 and Q-377 measurements and the last loop did the same).
- Reports come back as messages, with every claim that is not Verified in full and Verified claims one line each; the rubric is the record.
- Models: `opus` for every fact-check agent (the skill pins it) and every critic (the skill's default).
- A plan doc is written once pass 1 says what there is to fix; no checkpoint doc, since the fixes are made in this session.

## Passes

Filled in as the loop runs.

## For the dev cycle

Filled in at the end: anything routed and not fixed.

## Files read

Last verified: 2026-11-26
docs/working/briefs/2026-11-26-questions-feedback-guard-review-fix-loop.md
docs/constraints.md
docs/failure-patterns.md
docs/reviews/code-review-rubric-2026-11-20-ingest-project-rename.md
docs/reviews/code-review-rubric-2026-11-20-six-still-true-rows.md
docs/reviews/code-review-rubric-2026-11-25-dev-cycle-owner-facing-fixes.md
docs/reviews/override-log.md
docs/roadmap.md
docs/working/research-2026-11-20-questions-check-section.md
docs/working/research-2026-11-20-ingest-project-rename.md
docs/working/research-2026-11-20-six-still-true-rows.md
guides/harness-feedback.md
guides/cross-project-board.md
hooks/guard-trusted-writes.py
hooks/live-verify-gate.sh
runs/review-arms/q377-2026-11-25/results.md
scripts/harness-feedback.py
scripts/lib/migrations.sh
scripts/lite-review.py
scripts/questions.sh
skills/code-review/SKILL.md
skills/code-review/references/rubric.md
test/hooks/guard-trusted-writes.bats
test/lite-review-fix-drift-prompt.bats
test/questions-doc.bats
test/scripts/harness-feedback.bats
workflows/divergent-design.md
workflows/pr-prep.md
workflows/research-plan-implement.md
workflows/review-fix-loop.md
