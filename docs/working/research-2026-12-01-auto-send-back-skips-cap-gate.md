# Research: an auto send-back at the cap goes back without the cap gate

Brief: `docs/working/briefs/2026-12-01-auto-send-back-skips-cap-gate.md` (at 47cabb98).
Date: 2026-12-01

Failure-pattern grep: `rg -n "counter|cap gate|cap-gate|send-back|carr" docs/failure-patterns.md` — no entry about a review-loop counter or a send-back; the hits (`guard-misses-subject`, `delimiter-handling`, FP-139) are unrelated.
Failure-pattern skip: the fix(...) commits correct this branch's own unmerged rule inside its review loop; no defect reached the default branch, so none earns an FP entry.

## What I read

- `workflows/review-fix-loop.md` § Hard cap: the counter rule says "a pass after merging the default branch continues the branch's count", and a branch past its three iterations "writes the cap decision before any further pass". This is the step that catches an auto send-back.
- `workflows/pr-prep.md` step 3e links to § Hard cap and does not restate the counter rule, so it needs no link (criterion 4).
- `skills/dev-cycle/SKILL.md` step 7 "Auto send-back": a ready branch refused for a conflict with the default branch, or for failure-pattern gaps the loop can fix, goes back to its loop. The gap remedies edit `docs/` (research doc lines, `docs/failure-patterns.md`; a renumbered FP number also cited in `scripts/` would edit code, and then the check fails). A conflict's remedy changes no reviewed code only when the conflict lies under `docs/`; a conflict in code needs a resolution no reviewer read, so it keeps the cap decision (review pass 1, fact-check claim 10a).
- `docs/working/research-2026-12-01-review-fix-discipline.md` "For the dev cycle", last bullet: the counter carry reaches auto send-backs and can make an away-mode loop file an owner question.
- `skills/code-review/SKILL.md` Step 1 and `references/rubric.md`: a clean final pass adds `Loop closed at <reviewed HEAD sha>`, which is the last reviewed tip the check needs.
- `docs/constraints.md`: H2 (fail closed), S3 (one source per rule), S4 (mechanical steps in tested scripts), S8 (small).

## Design choice: how the loop shows the code diff is unchanged (divergent design)

Candidates:

1. **Merge-tree compare.** Build the tree of the reviewed tip merged with the current default branch (`git merge-tree --write-tree refs/heads/main REVIEWED`) and `git diff --quiet` it against HEAD outside `docs/`. One command, exact ("byte-identical apart from what the merge brought in"), and a conflict makes merge-tree print more than a tree id, so the quoted `$(...)` is not a revision and `git diff` exits 128: fails closed (H2). Needs git 2.38+; the sandbox has 2.39.5.
2. **Patch compare.** Diff the two base-relative patches (`git diff merge-base..REVIEWED` vs `git diff main..HEAD`, both outside `docs/`). Two commands plus a base computation, and patch context lines shift when main touched nearby lines, giving false "changed" results (safe but noisy).
3. **`git range-diff`.** Compares commit series, not trees; a merge commit is shown awkwardly and the output needs reading, not an exit code (S4 prefers an exit code).
4. **Prose judgment** ("if you changed no code"). No check at all; an honest slip passes (H2, S4).

Path A: 1 dominates on exactness, one exit code and failing closed. Probed in a scratch repo (git 2.39.5): clean merge plus a `docs/` edit exits 0; a code edit exits 1; a reviewed tip that conflicts with main exits 128.

## Review iteration 1 (pass 1, `docs/reviews/code-review-rubric-2026-12-01-fix-auto-send-back-skips-cap-gate.md`)

The one-line command had three gaps the pass found, so candidate 1 became a four-line block in the workflow:
- A1: any conflict, docs-only ones included, conflicted again in merge-tree and exited 128, so no conflict send-back could qualify. The block now takes merge-tree's conflicted paths (`--name-only --no-messages`) and exits 1 only when one lies outside `docs/`; a code conflict still gets the cap decision, since its resolution is code no reviewer read. Probed: a modify/delete conflict the loop kept would pass a check that read only the tree (exit 0), so the path filter, not the conflict markers, is the guard.
- A2: merging `REVIEWED` with the current main failed a gap fix that did not merge main once main moved code. The block merges `REVIEWED` with `git merge-base HEAD refs/heads/main`, the main commit HEAD actually holds.
- A3: a hand-typed `REVIEWED` (HEAD, or a post-fix sha) passed after an unreviewed code edit. The block reads it from the rubric's `Loop closed at` line and requires it to be an ancestor of HEAD. (Pass 2 found the rubric line itself could still be wrong; see A7 below.)
- A4, A5: the pass writes a `Cap-exempt:` line in its commit body; "the gate" became a named gate.
- Moving the block into the gate (`scripts/build-loop.sh`, security finding 1's first remedy) is out of this brief's scope ("no gate change is needed"). Instead the bats case runs the workflow's own block in a scratch repo (S4, H3), so the prose is tested where it stands.

Other choices (one line each):
- Where: one paragraph after the counter rule in § Hard cap, the rule it qualifies (S3).
- `REVIEWED` is the `Loop closed at` sha in the loop's rubric (code-review Step 1); with no such line the block exits 1.
- The pathspec copies pr-prep step 1a's `':(top)' ':(top,exclude)docs/'`, so "code" means the same thing as the size gate.
- The exempt pass is "not a counted iteration": tests still run, and the `Cap-exempt:` line is the audit trail.
- Pins: two cases in `test/skills/review-fix-discipline.bats`, which already pins the counter rule: one for the sentences, one that runs the block (twelve outcomes, under the repo's `pin_hermetic_git` helper). Mutants checked after iteration 2: deleting any one guard line of the block (merge in progress, pending edits, a non-sha, the `Commit:` match, the ancestor check, the path filter), or using `refs/heads/main` for the merge base, fails the run case.
- The block reads the rubric with `grep` and `cut`, not `sed -n`, which the sandbox allowlist no longer carries (`guides/sandbox-tool-map.md`).

## Review iteration 2 (pass 2, same rubric)

- A6: run before its commit, the block read only HEAD, so a staged code resolution or an uncommitted code edit passed. It now exits 1 while `MERGE_HEAD` exists or `git status` shows a change outside `docs/`, and the paragraph says to run it after committing and to treat a code fix after a failed test as needing the cap decision.
- A7: a `Loop closed at` line naming `HEAD`, `@`, a branch or a later sha passed. Iteration 1's note that this slip "predates this change" was wrong: the line forces full-branch scope whatever its sha, and nothing read the sha before this block, so the exposure is new. The block now requires a hex sha that resolves to the same commit as the rubric's `Commit:` line; the final clean pass writes both from the HEAD it reviewed (code-review Step 1). Left: a later sha written into both lines, which needs two matching slips.
- A8: the run case now calls `pin_hermetic_git` (`test/hooks/hermetic-git.bash`), so an inherited `GIT_DIR` or global config cannot reach the fixture. Checked: run with `GIT_DIR` at a scratch repo, that repo kept its one commit and its HEAD.
- A9: the rubric's Confirmed Good rows now describe the block and the run case.
- Also: `RUBRIC` unset stops the block (`${RUBRIC:?}`); the counter-carry paragraph points at the exemption; the record line is `Cap-exempt: <REVIEWED sha>`; the gate is named `scripts/build-loop.sh --check`.

## Residual risk

- A clean textual merge can still break semantically against main's changes. The exempt pass runs the tests, and the merge gate's own checks still run on the new tip; a review pass would add a critic read, which the brief's motive judges not worth an owner question.
- Post-cap `docs/` content (a docs-side resolution, new files) gets no critic read; the merge gate's self-merge path floor still bounds it (security finding 2).
- The block runs plain `git` in the loop's checkout, so checkout config could shape it; that needs a hostile author, out of scope under S1.
- The loop runs the block itself and writes `Cap-exempt:` itself; nothing recomputes it (security pass 2, finding 4). The run case keeps the block's own logic tested; a gate-side recheck is the remedy the brief put out of scope.
- A later sha written into both the `Commit:` and `Loop closed at` lines passes (A7's remainder).
- The block errs strict: an untracked file outside `docs/`, a doubled `Loop closed at` line, or `Commit:` and `Loop closed at` naming different commits each send the pass to the cap decision. In `docs/reviews/`, 4 of 53 closed rubrics have differing shas and 1 has the line twice (final fact-check claim 5).
- Reach: the block needs a `Loop closed at` line, which only a clean final pass writes. A loop that shipped under exit condition 2, with open 🟡 rows (Q-394's, and this one), never qualifies and still meets the cap decision on a send-back (final api-consistency F1; rubric A11).
- The iteration-4 fixes (the 2026-12-02 rubric's A2 to A5, C1) were made after the final pass, and no review pass read them; the granted bound was spent.

## Review iteration 3 (the final confirming pass, same rubric)

Not clean: no red, four new amber rows. A12 (a blank line splitting the rubric's amber table) is a record and is fixed. A10, A11 and A13 ship open with author notes under exit condition 2, since a fix would start a fourth iteration past the cap; iteration 4 below fixed A10 and A13, and A11 is carried as the 2026-12-02 rubric's A1. Size: the unit is 108 code lines (pr-prep step 1a), with a 10-line block, against the brief's "one or two sentences" and "a few lines outside tests"; each block line is a guard one of A1 to A7 needed, and removing any of them fails the run case.

After the final pass, the health check's shellcheck refused the run case's `RUBRIC= bash` step (SC1007). The test-only fix runs it with `RUBRIC` unset and checks the guard's message, which also pins the `${RUBRIC:?}` line (rubric C24); no workflow text changed.

Open question (A11, for the owner): may the rubric's `Commit:` stamp stand in for `Loop closed at` when the final pass shipped with open 🟡 rows? Tentative pick: [1], keep the requirement; tiebreaker: it fails closed (H2) and A7's sha check rests on the line a clean pass writes.

| Option | What it means | Cost | If it is wrong |
|---|---|---|---|
| [1] Keep `Loop closed at` (pick) | Only loops that closed clean skip the cap decision | Send-backs of loops shipped with open 🟡 still file a cap question | The owner keeps answering those questions |
| [2] Accept `Commit:` too | Any ready branch's last reviewed HEAD counts | A one-line block change and a run-case outcome | A `Commit:` stamp from a non-final pass could exempt unreviewed fixes |

## Review iteration 4 (owner-granted, Q-400 [3])

The owner answered the merge entry with [3], "run another review/fix round", which is this loop's cap decision: `escalate`, with one more iteration granted (recorded in the fix commit's body as `Iteration 4 of 4`).
- A10: the loop now runs the block after its tests, so a code fix after a failed test, committed or not, makes it exit non-zero; the `Cap-exempt:` record goes in an empty commit made with nothing staged. Option not taken: re-running the block on the record commit, a second run of the same check for the same gap.
- A13: a merge or fix commit the block refuses stays on the branch, and the cap decision comes before the next pass.
- A11 stays open: the owner's answer did not pick between the entry's [1] and [4]; the loop's pick is unchanged.
- The branch merged the default branch (747d6ddb) before the pass; the merge was clean.

The pass (`docs/reviews/code-review-rubric-2026-12-02-fix-auto-send-back-skips-cap-gate.md`) found no red and four new ambers, all fixed after it in one commit:
- A2: the block reads no test result, so a pass whose tests failed could record `Cap-exempt:` and leave the fix to Phase 2. The block now runs once the tests pass; a fix that needs code makes it exit non-zero.
- A3: a refused send-back has already merged and run tests; the text now says that commit and its test run stand as an uncounted pass, and the cap decision comes before any further fix, review or test run.
- A4: `scripts/build-loop.sh --merge` prints the same failure-pattern refusal as `--check`; the rule names both.
- A5 (A10's remainder): `git commit --allow-empty` commits what is staged. The record now uses `--allow-empty --only`, which commits HEAD's tree whatever the index holds (probed: a staged change stayed staged and out of the commit).
- C1: "at its cap" became "at its review cap", since dev-cycle step 7's "cap" counts dispatches.
- The fix-drift check over the fix commit (`scripts/lite-review.py --mode fix-drift`) flagged "once they pass, it runs the block" as a test check the block does not make; dismissed (rubric C10): the sentence orders the loop's steps.

## Tests

- `bats test/skills/review-fix-discipline.bats`: 7/7 pass (after the iteration-4 fixes).
- `scripts/confine-tests.sh --probe`: exit 3, first line "confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run." So the suite ran via bats plus the hermeticity lint.

## For the dev cycle

- The dev-cycle skill's step 7 "Auto send-back" could gain one sentence: "A loop sent back at its cap skips the cap decision when its new tip passes the check block in `workflows/review-fix-loop.md` § Hard cap (a send-back with an unchanged code diff, from a loop whose final pass closed clean)." Not edited here (the one-decision-entries branch owns the skill).
- Owner question A11 (above): whether `Commit:` may stand in for `Loop closed at`.
