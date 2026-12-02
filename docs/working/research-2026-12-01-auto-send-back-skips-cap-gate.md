# Research: an auto send-back at the cap goes back without the cap gate

Brief: `docs/working/briefs/2026-12-01-auto-send-back-skips-cap-gate.md` (at 47cabb98).
Date: 2026-12-01

Failure-pattern grep: `rg -n "counter|cap gate|cap-gate|send-back|carr" docs/failure-patterns.md` — no entry about a review-loop counter or a send-back; the hits (`guard-misses-subject`, `delimiter-handling`, FP-139) are unrelated.
Failure-pattern skip: a doc rule and its text pin, with no defect that recurred in code; no fix(...) commit here earns an FP entry.

## What I read

- `workflows/review-fix-loop.md` § Hard cap: the counter rule says "a pass after merging the default branch continues the branch's count", and a branch past its three iterations "writes the cap decision before any further pass". This is the step that catches an auto send-back.
- `workflows/pr-prep.md` step 3e links to § Hard cap and does not restate the counter rule, so it needs no link (criterion 4).
- `skills/dev-cycle/SKILL.md` step 7 "Auto send-back": a ready branch refused for a conflict with the default branch, or for failure-pattern gaps the loop can fix, goes back to its loop. Both remedies change no reviewed code: one merges main in, the other edits `docs/` (research doc lines, `docs/failure-patterns.md`).
- `docs/working/research-2026-12-01-review-fix-discipline.md` "For the dev cycle", last bullet: the counter carry reaches auto send-backs and can make an away-mode loop file an owner question.
- `skills/code-review/SKILL.md` Step 1 and `references/rubric.md`: a clean final pass adds `Loop closed at <reviewed HEAD sha>`, which is the last reviewed tip the check needs.
- `docs/constraints.md`: H2 (fail closed), S3 (one source per rule), S4 (mechanical steps as a command), S8 (small).

## Design choice: how the loop shows the code diff is unchanged (divergent design)

Candidates:

1. **Merge-tree compare.** Build the tree of the reviewed tip merged with the current default branch (`git merge-tree --write-tree refs/heads/main REVIEWED`) and `git diff --quiet` it against HEAD outside `docs/`. One command, exact ("byte-identical apart from what the merge brought in"), and a conflict makes merge-tree print more than a tree id, so the quoted `$(...)` is not a revision and `git diff` exits 128: fails closed (H2). Needs git 2.38+; the sandbox has 2.39.5.
2. **Patch compare.** Diff the two base-relative patches (`git diff merge-base..REVIEWED` vs `git diff main..HEAD`, both outside `docs/`). Two commands plus a base computation, and patch context lines shift when main touched nearby lines, giving false "changed" results (safe but noisy).
3. **`git range-diff`.** Compares commit series, not trees; a merge commit is shown awkwardly and the output needs reading, not an exit code (S4 prefers an exit code).
4. **Prose judgment** ("if you changed no code"). No check at all; an honest slip passes (H2, S4).

Path A: 1 dominates on exactness, one exit code and failing closed. Probed in a scratch repo (git 2.39.5): clean merge plus a `docs/` edit exits 0; a code edit exits 1; a reviewed tip that conflicts with main exits 128.

Other choices (one line each):
- Where: one paragraph after the counter rule in § Hard cap, the rule it qualifies (S3).
- REVIEWED is the newest rubric's `Loop closed at` sha; with no such line the cap decision comes first (fail closed).
- The pathspec copies pr-prep step 1a's `':(top)' ':(top,exclude)docs/'`, so "code" means the same thing as the size gate.
- The exempt pass is "not a counted iteration": tests still run, and the command and its exit go in the commit body as the audit trail.
- Pin: a new case in `test/skills/review-fix-discipline.bats`, which already pins the counter rule.

## Residual risk

A clean textual merge can still break semantically against main's changes. The exempt pass runs the tests, and the gate's own checks still run on the new tip; a review pass would add a critic read, which the brief's motive judges not worth an owner question.

## Tests

- `bats test/skills/review-fix-discipline.bats`: 6/6 pass.
- `scripts/confine-tests.sh --probe`: exit 3, first line "confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run." So the suite ran via bats plus the hermeticity lint.

## For the dev cycle

- The dev-cycle skill's step 7 "Auto send-back" could gain one sentence: "A loop sent back at its cap skips the cap decision when its new tip passes the merge-tree check in `workflows/review-fix-loop.md` § Hard cap (a send-back with an unchanged code diff)." Not edited here (the one-decision-entries branch owns the skill).
