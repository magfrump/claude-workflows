# Research: an auto send-back at the cap goes back without the cap gate

Brief: `docs/working/briefs/2026-12-01-auto-send-back-skips-cap-gate.md` (at 47cabb98).
Date: 2026-12-01

Failure-pattern grep: `rg -n "counter|cap gate|cap-gate|send-back|carr" docs/failure-patterns.md` — no entry about a review-loop counter or a send-back; the hits (`guard-misses-subject`, `delimiter-handling`, FP-139) are unrelated.
Failure-pattern skip: a doc rule and its text pin, with no defect that recurred in code; no fix(...) commit here earns an FP entry.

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
- A3: a hand-typed `REVIEWED` (HEAD, or a post-fix sha) passed after an unreviewed code edit. The block reads it from the rubric's `Loop closed at` line and requires it to be an ancestor of HEAD. A wrong sha written into the rubric itself is not caught; that slip already narrows the next review's range, so it predates this change.
- A4, A5: the pass writes `Cap-exempt: <REVIEWED sha>, exit 0` in its commit body; "the gate" became "the merge gate".
- Moving the block into the gate (`scripts/build-loop.sh`, security finding 1's first remedy) is out of this brief's scope ("no gate change is needed"). Instead the bats case runs the workflow's own block in a scratch repo (S4, H3), so the prose is tested where it stands.

Other choices (one line each):
- Where: one paragraph after the counter rule in § Hard cap, the rule it qualifies (S3).
- `REVIEWED` is the `Loop closed at` sha in the loop's rubric (code-review Step 1); with no such line the block exits 1.
- The pathspec copies pr-prep step 1a's `':(top)' ':(top,exclude)docs/'`, so "code" means the same thing as the size gate.
- The exempt pass is "not a counted iteration": tests still run, and the `Cap-exempt:` line is the audit trail.
- Pins: two cases in `test/skills/review-fix-discipline.bats`, which already pins the counter rule: one for the sentences, one that runs the block (seven outcomes). Mutants checked: without the path filter, with `refs/heads/main` for the merge base, and without the ancestor check, the run case fails.

## Residual risk

- A clean textual merge can still break semantically against main's changes. The exempt pass runs the tests, and the merge gate's own checks still run on the new tip; a review pass would add a critic read, which the brief's motive judges not worth an owner question.
- Post-cap `docs/` content (a docs-side resolution, new files) gets no critic read; the merge gate's self-merge path floor still bounds it (security finding 2).
- The block runs plain `git` in the loop's checkout, so checkout config could shape it; that needs a hostile author, out of scope under S1.

## Tests

- `bats test/skills/review-fix-discipline.bats`: 7/7 pass.
- `scripts/confine-tests.sh --probe`: exit 3, first line "confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run." So the suite ran via bats plus the hermeticity lint.

## For the dev cycle

- The dev-cycle skill's step 7 "Auto send-back" could gain one sentence: "A loop sent back at its cap skips the cap decision when its new tip passes the check block in `workflows/review-fix-loop.md` § Hard cap (a send-back with an unchanged code diff)." Not edited here (the one-decision-entries branch owns the skill).
