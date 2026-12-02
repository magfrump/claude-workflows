# Research: a full review-fix loop for the questions script, the feedback script and the write guard

- **Goal**: Give three units that merged on 2026-11-20 after one hand-briefed reviewer per pass (40e34124, 7e0e6ce3, 9080c90e) the full review-fix loop they skipped, with every pass a `/code-review` run and every open red and amber row fixed or routed.
- **Problem framing**: The code of three merges is on main with only one reviewer's read behind it, and the one measured case of that practice let three defects through. Considered and discarded: "re-review only the lines a later merge has not replaced" (nothing was replaced: every code line of the three units is still on main, see "What is still on main").
- **Project state**: loop 3 of five in the roadmap item "Agent: full review-fix loops for the changes that merged on one-reviewer passes" · the board's loop (loop 1) runs beside it on other files · not blocked (cite: docs/working/briefs/2026-11-26-questions-feedback-guard-review-fix-loop.md)
- **Task status**: complete (three passes run, the loop's cap; the final pass was not clean and its findings are fixed but read by no further pass)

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

| Pass | Agents | Tokens |
|---|---|---|
| 1 | 12 | 1,617,963 (Q 600,344; F 541,032; G 476,587) |
| 2 | 2 | 442,674 (fact-check 259,564; security 183,110) |
| 3 | 8 | 1,721,367 (three fact-check runs 993,500; four critics 594,824; submitted claims 133,043) |
| **Loop** | **22** | **3,782,004** |

Pass 1 came in just under its estimate's low end (1.65M). Pass 2 came in just under its low end too (0.45M), with two agents where five were planned: it stopped after the fact-check found two defects in behaviour, as the skill's first-red rule has a loop pass do, and only the security critic ran. Pass 3 came in about 0.22M over its estimate's high end (1.5M): each fact-check run read the whole scope with the records and cost about 330k, where the estimate took 200k to 250k from the measured pass. The loop as a whole is inside its estimate (3.3M to 4.3M).

## What exists

### The three units and what is still on main (brief criterion 2)

Each unit's code diff was read as `git diff SHA^1 SHA -- . ':!docs'`. [observed] `git diff --stat SHA HEAD -- FILES` for each unit's files:

| Unit | Files (outside `docs/`) | Lines | Still on main at 649e7a0b |
|---|---|---|---|
| 40e34124 `fix/questions-check-section` | `scripts/questions.sh`, `test/questions-doc.bats` | 285 added, 21 removed | every line: neither file has changed since this merge |
| 7e0e6ce3 `fix/ingest-project-rename` | `scripts/harness-feedback.py`, `test/scripts/harness-feedback.bats`, `guides/harness-feedback.md`, one line each of `guides/cross-project-board.md` and `test/scripts/board.bats` | 408 added, 35 removed | the script and its suite are unchanged since this merge. The guide's lines from this unit are intact; 41b33eba (`docs/guides-pasted-examples`) later changed only the "How to file" code block above them. The two board lines belong to the board's loop and are read, not edited |
| 9080c90e `fix/six-still-true-rows` | `hooks/guard-trusted-writes.py`, `scripts/lite-review.py`, `scripts/questions.sh`, and their three suites | 141 added, 23 removed | the hook and `lite-review.py` are unchanged since this merge. Its `questions.sh` hunks (the header comment on write targets and `assert_write_target`'s `.git/` refusal) are intact under 40e34124, which merged later and changed other hunks. `test/hooks/guard-trusted-writes.bats` gained five lines from 11202839 (`test/hook-tests-that-cannot-fail`), outside this unit's cases |

Merge order on main: 9080c90e, then 40e34124, then 7e0e6ce3. The brief's note that `scripts/questions.sh` "gained `counts`" later does not hold: `counts` predates all three units, and 40e34124 only moved its lib lookup into `need_lib`.

### What each unit does

- **40e34124**: `questions.sh check` now reads each entry's section through the dev cycle's fence reader (`FENCE_AWK` in `scripts/lib/dev-cycle-read.sh`, loaded by the new `need_lib`). An owner entry in `questions.md` outside `## Open` is refused, or only warned when it was opened before `LEGACY_BEFORE` (`section_problem`). An entry the reader cannot place (odd fence line, unclosed fence) is named (`unplaced_why`). `migrate` drops each `##` heading other than Index and Open that holds only blank lines (`live_without_empty_headings`).
- **7e0e6ce3**: `harness-feedback.py ingest` refuses a renamed project instead of storing or seeding it twice (`ingest_refusal`, `stored_match`, `read_stored`, `seed_re`), and a new `rename STORED NAME` command moves the stored copy, sets its `Project:` line and rekeys its idea-log seeds (`cmd_rename`, `replace_file`). `pending` uses the same `stored_match`.
- **9080c90e**: the write guard denies a `..` spelling whose folded form is a HARD path, where it used to defer (`classify_path`, a second deny text in `main`); `lite-review.py`'s docstring says only `fix-drift` has a wired caller, with a bats case pinning the callers; `questions.sh` refuses a default path that resolves inside `.git/`.

### Earlier review records

- `docs/reviews/code-review-rubric-2026-11-20-ingest-project-rename.md`: two one-reviewer passes; five ambers (four fixed, A1 Won't-Fix with a revisit trigger: `pending` reads no idea log), four green rows.
- `docs/reviews/code-review-rubric-2026-11-20-six-still-true-rows.md`: two one-reviewer passes; three ambers fixed; C5 (`docs -> .GIT` on a case-insensitive filesystem) and C6 (only `init` exercises the `.git/` refusal) Won't-Fix.
- 40e34124 has no rubric file; its one review round is in its research doc (`docs/working/research-2026-11-20-questions-check-section.md`) and commit e7f48ca1.
- `docs/reviews/override-log.md` (387 KB) was searched by the five code paths, not read in full. Rows that can match this scope: 2026-09-21 N2, A8 and A7 (Defer: Bash write shapes the guard does not see; `scripts/` linked whole), 2026-10-12 two `questions.sh` index rows (marker lines in prose; the summary line), and the five 2026-11-20 `fix/six-still-true-rows` rows (with one 2026-11-25 row of another branch that the selected line range took in). The eleven are handed to every reviewer as considered overrides.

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
- No separate plan or checkpoint doc: what there was to fix is the rubric's rows (`docs/reviews/code-review-rubric-2026-11-26-questions-feedback-guard-review-fix-loop.md`), each fixed in the same session in the order tests, code, docs, and the rollback is one `git revert` of this branch's merge commit (nothing is installed or migrated by it; the changed scripts reach other machines only at the next release's install).

### What `check` does with a file the answer reader refuses whole (divergent design, Path C: a tentative pick)

The finding (rubric row A8, from the security critic of pass 1): `questions.sh check` printed ✓ and nothing else for a `questions.md` that holds a code fence left open, a line the fence reader refuses (a fence inside a list item, say), or a question heading inside a fence. The dev cycle's answer reader (`check_answer` in `scripts/lib/dev-cycle-read.sh`, behind `scripts/dev-cycle.sh --check-answer`) reads no entry of such a file. It says so when it runs; `check` said nothing.

Motive, tested first (constraint S5): is the benefit real? Partly. The answer reader refuses loudly at the point of use, so nothing is silently wrong; what is missing is that the command people run to validate the file gives no hint. For entries it cannot place, `check` already names each one.

Prior pruning grep: no matches found for [fence, questions check, whole file] in `docs/decisions/*.md` "Pruned candidates" sections. Adjacent: decision log rows 69 and 81 (what the fence reader models) and FP-113 (a new gate that failed every existing clone).

Candidates:

1. `check` refuses the file (exit 1) in all three cases, as the answer reader does.
2. `check` prints a ⚠ line naming the line and the consequence; exit code unchanged.
3. `check` refuses a question heading inside a fence and an unclosed fence, and warns on a refused line.
4. Leave `check` as it is and correct the comments.
5. Make every reader of the file model fences (the entry readers too), so a fenced example is text everywhere.
6. `check` runs the answer reader itself and prints its verdict.
7. Take the fence reader back out of `check`.
8. Refuse only when the file was changed after a cutoff date.

| # | Verdict | Why |
|---|---|---|
| 4 | pruned, hard (H2) | a gate that knows its reader stopped and says nothing is not loud |
| 7 | pruned | undoes 40e34124, which the owner's merge entry approved |
| 5 | pruned, scope | rewrites `parse_entries`, `extract_entry` and `archive`'s split: a redesign, not a review fix (the brief rules out new features); the lib's own "quoted" message names this limit |
| 6 | pruned | `check_answer` takes a question ID and reads the default branch's blob, not the working file |
| 8 | pruned | a file has no opened date; git's would make `check` depend on history |
| 1 | survives | strict on H2; fails `check` in every clone whose `questions.md` holds a list-item fence after its last entry, and the board then lists none of that repo's asks (rubric A17); it also contradicts the existing case that a fenced example passes |
| 3 | survives | as 1 for two of the three shapes, with the same existing case to change |
| 2 | survives | loud, names what the reader could not follow, changes no exit code and no existing case |

No clear winner: 1 is the stricter reading of H2, 2 is the reading that does not repeat FP-113. The axis is "refuse what cannot be read whole" against "do not turn green clones red at the next install". The project states both (H2; FP-113 and constraint S10), so there is no stated preference between them here. **Tentative pick: 2**, by the tiebreaker that it can be tightened to 1 by one line later, while 1 cannot be loosened after other repos' gates have gone red. Implemented in 90f9cca8; the question is in this branch's marker for the cycle to file:

Should `questions.sh check` refuse (exit 1) a `questions.md` that the dev cycle's answer reader reads no entry of, or keep the warning line it prints as of this branch?

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] Keep the warning** (the pick) | `check` passes and prints one ⚠ line naming the line and the consequence | none | a file stays in a state where answers are not read until someone acts on the warning |
| **[2] Refuse** | `check` exits 1 in the three cases, as the answer reader does | every repo whose file holds such a line fails its health check, and the board shows it unreadable, until the line is fixed by hand | green clones go red at the next install (failure pattern FP-113) |
| **[3] Refuse two, warn one** | refuse an unclosed fence and a fenced question heading; warn on a fence line the reader refuses | as [2] for fewer files; one existing test case changes | as [2], on a smaller population |

## Passes

The rubric is the record of each pass (what ran, counts, tokens, every row). This section lists every finding with what was done, by rubric row.

### Pass 1 (iteration 1 of 3, loop pass at f79dcd92)

Three runs, twelve agents, 114 claims checked, 4 Incorrect (all prose), 20 Mostly accurate; critics: 7 Medium, 7 Inconsistent, and Low, Minor and Informational findings. Three rows red by the escalation rule. Nothing stopped early.

| Row | Area | What it was | What was done |
|---|---|---|---|
| R1 | G | the `..` deny's respelling reason also printed for a symlink-only `..` path | fixed, 84688ecd |
| R2 | Q | `migrate` split an entry at a fenced heading line and deleted part of it | fixed, 90f9cca8 |
| R3 | F | the printed `rename` command failed from a subdirectory | fixed, 847b9f6f |
| A1 to A7 | G | a non-string path crashed the hook; the Bash clause; the `(..)` name; two docstrings; the lite review's header and test comment | fixed, 84688ecd |
| A8 | Q | `check` passed in silence a file the answer reader refuses | fixed as a warning, 90f9cca8 (tentative pick above) |
| A9, A11, A13, A15, A16 | Q | five comments or usage lines that said more than the code does | fixed, 90f9cca8 |
| A10 | Q | `migrate` reported success on a file `check` refuses | fixed (a `!` line per entry), 90f9cca8 |
| A12, A14 | Q | a citation with no file behind it; four branches no case could fail | fixed, ce09a4ea |
| A17, A18, A19 | Q | the board's reading of exit 1; no migration line and a borrowed date; no lock | routed (below) |
| A20, A21, A23 | F | a half copy after a failed write; a fork taken for a rename; refusals with no next step | fixed, 847b9f6f |
| A22 | F | the idea log replaced from a stale read | routed (below) |
| A24 to A29 | F | four docstrings, one comment, one guide sentence | fixed, 847b9f6f |
| A30 to A32 | F | three cases that could not fail for what their titles say | fixed, 58ad8be9 |
| C1, C5, C13, C18, C20, C21 | G, F | advisory rows that were cheap | fixed (f9a2e9eb, 847b9f6f) |
| C4, C14 | G, F | advisory | the guides fixed; the rest declined or routed |
| C2, C7, C8, C9, C11, C12, C15, C16, C19, C22, C24 | all | advisory | declined, each with an override-log row |
| C3, C6, C10, C17, C23, C25 | all | advisory, outside this brief's files | routed (below) |

Output changes in `scripts/questions.sh`, named for brief criterion 6: `migrate` gains one refusal (stderr, exit 1, nothing written) and one `!` line per entry left outside `## Open` (stdout); `check` gains one ⚠ line (stderr, exit unchanged). No existing line changed. `bash scripts/lib/migrations.sh check` exits 0: the header's "Entry grammar" block, the registry's fingerprint source, is untouched (which is also why its line 26 was not corrected, row C10).

Existing bats cases changed, each named in its commit: "closeout A10" in `test/lite-review-fix-drift-prompt.bats` (reads one more directory, accepts `--mode=`), and two expected lines of "rename: an old name's copy is refused by ingest and pending, renamed, then ingested ..." in `test/scripts/harness-feedback.bats` (the refusal's new last clause; the last line of `rename` names the removed copy).

File sizes, all over the ~400-line cap before this loop (constraint S8): `scripts/questions.sh` 942 to 1,005; `scripts/harness-feedback.py` 655 to 683; `hooks/guard-trusted-writes.py` 584 to 592. Size count after pass 1: 538 changed code lines against main.

Failure patterns: FP-202 (R2), FP-203 (A1), FP-204 (R3); they were FP-197 to FP-199 until this branch merged main, which had taken those numbers, and the commits before that merge name them by the old numbers.

### Pass 2 (iteration 2 of 3, loop pass at f8b25b80)

One run on `f79dcd92..f8b25b80` (pass 1's fix commits), two agents. 79 claims: 4 Incorrect, 4 Mostly accurate, 1 Unverifiable. Two of the Incorrect verdicts were defects in pass 1's own fixes, so the pass stopped early (once per loop) and the performance and api-consistency critics and the tech-debt triage did not run; the security critic confirmed both.

| Row | What it was | What was done |
|---|---|---|
| R4 | `migrate`'s new refusal counted nothing after a line the fence reader refuses, so the half-move of R2 still went through there | fixed, 81147a4d (the refusal follows fences and open comments itself; an entry holding a fence line it cannot follow is refused too) |
| R5 | under a symlinked config dir, a `..` path spelled by the dir's real path got the live-file reason, false when its target is ordinary | fixed, 81147a4d |
| A33 | the warning of A8 said "until that is fixed" where the answer reader reads the default branch, and skipped the archive | fixed, 81147a4d |
| A34, A35 | two comments pass 1 had corrected only in part | fixed, 81147a4d |
| C26, C30 | the fix-drift result had no output behind it; a read inside a loop's process substitution | the output is quoted in the rubric; the new loop fixed, the older one declined |
| C27, C28, C29 | advisory, from the security critic | declined, each with an override-log row |
| three commit-message claims | 84688ecd, 847b9f6f, f8b25b80 | cannot be edited; an `Accepted-immutable` override-log row each |

R4 and R5 are re-fires of R2 and R1 (the review-fix loop's divergence rule). In both, the first fix leaned on something that stops short of the input: the lib's `fence()` reads nothing after the first line it refuses, and the first class test looked at the config dir as written only. The second fixes go to the cause and have cases that fail under the first fix.

Output changes in `scripts/questions.sh` in pass 2 (brief criterion 6): the refusal's text gains "or an open comment" and a second form for a fence line that cannot be followed; `check`'s warning is reworded and can name `questions-archive.md`. Both lines are this branch's own; `bash scripts/lib/migrations.sh check` exits 0 and this repo's files pass `check` with no warning.

File sizes at 81147a4d, pass 2's fix commit: `scripts/questions.sh` 1,024; `hooks/guard-trusted-writes.py` 601; `scripts/harness-feedback.py` 683; size count 660 changed code lines against main. The comment reworded in the commit after it (90f42cfc) made the hook 602 lines and the count 661. Failure pattern: FP-205 (R4), FP-200 before the merge of main.

### Pass 3 (iteration 3 of 3, the final confirming pass at bf2856a3)

One run on the whole scope after a merge of main (49973d5d, which the gate's check asked for): three fact-check runs on one brief, four critics, one run on the critics' five submitted claims; eight agents. Not clean: one red and sixteen ambers, all fixed after the pass and read by no further pass, since three iterations is the loop's cap.

| Row | What it was | What was done |
|---|---|---|
| R6 | `migrate`'s refusal followed fences and comments with a reader of its own (pass 2's fix) and four more shapes got through: the third firing of R2 | fixed, 95ec963b: the refusal asks the lib's fence reader alone and refuses an entry to move at or after the first line that reader refuses |
| A36 | `check`'s warning named an option that does not exist | fixed, 95ec963b |
| A37, A38 | a comment and a refusal text in `questions.sh` | fixed, 95ec963b |
| A39, A40 | `pending` exited 2 where its usage says 3; `rename`'s last line named an unwritten idea log | fixed, 95ec963b |
| A41 | a case title's untested half | fixed, d8af3662 |
| A42 to A47 | six sentences or names in the guard's reasons, docstring and comments | fixed, 95ec963b |
| A48 to A51 | four statements in this doc, the rubric and the override rows | fixed with the record of the pass |
| C32, C33, C42, C43 | advisory, cheap | fixed (95ec963b, d8af3662) |
| C34, C44, C45, C46 | advisory | declined, each with an override-log row |
| C31, C35 to C41 | advisory, design or another loop's code | routed (below) |
| three commit-message claims | 81147a4d, f8b25b80, 90f42cfc | cannot be edited; an `Accepted-immutable` override-log row each |

What R6's fix gives up, for the owner to see: before this loop `migrate` moved entries whatever the file held. It now refuses an entry to move when the questions file has, in or above that entry, a line the dev cycle's fence reader refuses (a code fence inside a list item or indented, an HTML comment left open at the end of its line, a carriage return inside a line). The refusal names the entry, the line and the reason, and writes nothing. A repository with such a line above its last `agent`, `deferred` or `trigger` entry cannot run the decision-040 migration until that line is fixed, so the dev cycle's migration step will hand it to the owner once. The alternative, a reader of our own that follows such lines, was tried in pass 2 and let four shapes through.

Output changes in pass 3 (brief criterion 6): in `scripts/questions.sh`, `migrate`'s refusal has two texts ("migrate would split ID", "migrate will not move ID"), `check`'s warning names `scripts/dev-cycle.sh --check-answer`, and the `!` line ends "check names it until then"; all three lines are this branch's own, and `bash scripts/lib/migrations.sh check` exits 0. In `scripts/harness-feedback.py`, `pending` exits 3 with its NOT COMPARED or UNREADABLE line for a file it may not open (it exited 2), and `rename`'s last line leaves out the idea log when no seed was rekeyed; no line the board's suite pins changes.

Existing bats cases changed in pass 3: none of main's; this branch's own "migrate's refusal still sees ..." case from pass 2 is rewritten (its last part, that an entry below a refused line migrates, was the fourth shape), and its "check warns ..." and "migrate names each owner entry ..." cases follow the two reworded lines.

File sizes now: `scripts/questions.sh` 1,020; `scripts/harness-feedback.py` 689; `hooks/guard-trusted-writes.py` 614. Size count at the end: 788 changed code lines against main, under the ~800 the review-fix loop allows after entry. Failure pattern: FP-206 (R6).

How the loop ended: at its cap. The review-fix loop's rule is two clean passes or three iterations; pass 1 and pass 2 each found reds, and the final pass found one more, so no pass was clean. The final pass's findings are fixed and checked by the suites, by a mutant per new case and by the fix-drift check. A fourth pass is the owner's to ask for.

Verification (brief criterion 8): `scripts/confine-tests.sh --probe` exits 3; its first line is "confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run.", so the touched suites ran through `scripts/run-tests.sh` with the hermeticity lint. `scripts/health-check.sh` exits 0 on the branch at 181a9872 ("All checks passed"); its first run failed on one shellcheck warning in a case this loop added, fixed in that commit. `scripts/build-loop.sh --check` on this brief prints `ok` and reads the rubric as clean.

### After dispatch 2's merge of main (89a23152)

The cycle sent the branch back at d396a36f because it conflicted with main. The one conflict was `docs/reviews/override-log.md`, where both sides had added rows at the end of the table. Both sides' rows were kept, and no line of either side was dropped. Main's 77 commits since the last merge touched none of this unit's files. The branch's code diff against main (`git diff refs/heads/main HEAD -- . ':!docs'`) has the same sha256 as the diff the final pass reviewed (`git diff 7efe7238 d396a36f -- . ':!docs'`). So no fourth review pass was run: it would review exactly the same input, and the loop is already at its three-pass cap. Checks re-run on 89a23152: `scripts/build-loop.sh --check` prints `ok` and its new fact-check-runs reader reads `3, 1, 3`. The four suites pass, 257 cases. `scripts/hermeticity-lint --root .` exits 0. `scripts/confine-tests.sh --probe` exits 3, so nothing ran confined. `scripts/health-check.sh` result: exits 1, on one case out of 2,613: `test/scripts/board.bats` case 250 ("in place, a symlink at W's .git, git dir, index or HEAD reflog refuses"), whose `ls -lR` comparison said a write landed outside. That suite is the board's, and this branch has no diff against main in the board's files. The case passed 3 of 3 runs on its own on the same tip. The run went while the machine's load average was about 23, and the first attempt hit a 590-second timeout. Every other check passed, the questions check included.

## For the dev cycle

Routed and not fixed; each has an override-log row dated 2026-11-26 under this branch's name.

1. **The board reads a misplaced entry as an unreadable repo** (rubric A17). `check` now exits 1 for an owner entry outside `## Open`, and `scripts/lib/board-collect.sh` (line 54 at f79dcd92, line 83 since this branch merged main) turns any exit 1 into UNREADABLE and lists none of that repo's asks. For the board's loop: tell a placement refusal from a file that cannot be read, or say in the board's guide that it hides the repo.
2. **The placement rule has no migration line, and its date is decision 040's** (rubric A18). Entries misfiled between 2026-10-30 and 2026-11-20 are refused at the next install, not warned. Needs `scripts/lib/migrations.sh` (out of this brief) and a decision on the rule's own date.
3. **No writer of the questions files or the idea log takes a lock** (rubric A19, A22). `migrate`, `index`, `archive` and `harness-feedback.py rename` read a file, then rename a rewrite over it; an append by another session in between is lost. One item: a lock every writer takes, or a re-read before the rename.
4. **`migrate` could move owner entries left under a stale heading into `## Open`** (rubric A10's wider half). Today it names them and `check` refuses them, so the dev cycle's migration step hands the migration to the owner. A new feature, so not built here.
5. **Whether `check` should refuse a file the answer reader refuses** (rubric A8): the question above, also in this branch's marker.
6. **The guard has no opinion on NotebookEdit, and any uncaught exception in it exits 1** (rubric C3, C6). Both older than 9080c90e; the first needs `hooks/wiring.json`'s matcher, the second is a design call (a deny on every hook bug).
7. **Text that could not be corrected here** (rubric C4, C10): `hooks/wiring.json:38-40` still says the file tools' HARD tier defers with no word on the `..` deny; `scripts/questions.sh:26` says `migrate` "moves them out losslessly" and sits inside the block the migration registry fingerprints; the global instructions' "Append, don't block" does not say entries go under `## Open`.
8. **For the board's loop** (rubric C17, C25, and the two board lines 7e0e6ce3 changed): `guides/cross-project-board.md:47` gives no next step for two of its four withheld states, and says only the two renamed states get a rename command, though a stored `NAME.md` of another Project whose entries lead the file's gets one too; `pending`'s withheld-command lines use two tenses. `test/scripts/board.bats`'s changed line matches the script.
9. **`rename` edits the middle of the idea log** (rubric C23): `scripts/build-loop.sh:2609` takes only appends to that file at landing, so a `rename` commit made through a build loop would be refused (read, not run).
10. **`rename`'s two writes** (rubric C31, C39): it writes the new copy, then the idea log; a run killed between the two leaves a state the next `ingest` seeds twice. Writing the log first, or a lock (item 3), is a change to its whole undo path.
11. **Debt the final pass's triage named** (rubric C35 to C38, C40): the entry-heading grammar written out five times in `questions.sh`; two kinds of reader over one file format (the root of R2, R4 and R6; the fix here refuses where they could disagree, it does not unify them); the three code files' size against constraint S8, which is the owner's call (`questions.sh` 1,020 lines, `harness-feedback.py` 689, the guard 614); `ingest` and `pending` deciding the same refusals in two places; the guard's reasons written by hand per class.
12. **For the board's loop** (rubric C41): the board reads only `check`'s exit code and first refusal line, so the warning of rubric A8 never reaches it.
13. **A 040 migration can now be refused** (rubric R6): see "What R6's fix gives up" under pass 3. If the dev cycle's migration step hands a repository to the owner with a "migrate will not move" line, the remedy is in the line (fix the named line, or move the entry by hand).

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
