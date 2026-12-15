# Research: dead-text sweep (triage A7)

Goal · Remove or correct the dead and drifted text the three Duet audits of 2026-12-14 found (triage A7)
Project state · main at ec055635; brief `docs/working/briefs/2026-12-14-dead-text-sweep.md`
Task status · done; review loop closed at 89f26a42

Last verified: 2026-12-14
Relevant paths: workflows/pr-prep.md, workflows/divergent-design.md, workflows/branch-strategy.md, guides/bare-host-hook-wiring.md, docs/decisions/012-hypothesis-grammar-for-user-surfaced-evaluation.md

## Sources read

- `docs/working/triage-2026-12-14-duet-audits.md` (item A7, and its "checked against current main" list)
- `docs/working/feedback/claude-workflows audit scaffolding for weaker models.md` (rows W6, W7; hygiene note on `branch-strategy.md:150`)
- `docs/working/feedback/claude-workflows upstream-drift audit.md` (rows 7 and 11)
- `docs/decisions/log.md` row 93 (the self-improvement loop retired, 2026-12-06)
- Git history of the pr-prep note: commit 5c01fc4d7 (2026-05-15), merged as `feat/r2-pr-prep-pre-mortem-fallback`, a round-2 branch of the self-improvement loop

## What was removed or changed, and why

1. **`workflows/pr-prep.md`, step 1c (audit lines 109-129).** Removed the HTML comment "pr-prep-pre-mortem-fallback-r2 (separability note for future self-eval)". It explained why round R2 of the self-improvement loop's idea was distinct from the rejected round R1 (commit 6ee0ae8, no longer reachable), so a later self-eval could check it was not a repeat of the rejected R1. Its branch name (`feat/r2-...`) and the R1/R2 framing are the loop's rounds. Row 93 retired that loop; nothing reads the note now. The step's own prose (skip by default, artifact suppresses it) already says what the note guarded.
   - Review pass 1 found a sibling: step 6b's "This re-attempts a Round 1 rejection (commit `3dbcd78`)" (commit 64625ca77, about 2.5 minutes before 5c01fc4d7; 3dbcd78 is unreachable). It landed through PR #36 rather than an r2 branch, so its tie to the loop rests on its "Round 1 rejection" wording and timing. The round and commit pointer were removed and its rationale kept ("An earlier, rejected attempt tried to auto-detect citations ...").
2. **`workflows/divergent-design.md`, round claim (audit lines 344-346, 445, 459).** Removed the Path C "machine copy: the round claim" bullet, the step-5 "Round claim" record subsection, its Done-when checklist item, and the Path C checklist clause that required it. All of them apply only "when DD is invoked within a multi-round generation/picker context"; the only such context was the self-improvement loop (a repo-wide `rg` for `round claim`, `multi-round` finds no other caller: every hit is a record (decision records, archived docs and tests, run data, eval transcripts, review reports and working docs), and none reads the section. Two archived standalone DDs did emit a round claim under the old Path C rule, but neither was multi-round). No evaluator ever read the section (decision 012 pillar 1b is producer-only). The Path C lead-in now says the choice reaches the user through one artifact, the questions entry. Decision 012 itself stays, as history (row 93 keeps the records); review pass 1 found its 2026-09-21 note still describing the round claim as DD's live machine copy, so a dated 2026-12-14 note was appended after it, as 012 was amended before (the old note is left unedited).
   - Left in place: line ~607's note that the Diamond 1 worked example was a per-round output of the retired loop. It explains why no example ships; it does not point a reader at the loop as live. Out of the brief's named lines.
3. **`workflows/branch-strategy.md` (audit line 150).** "3-4 larger PRs" replaced by "fewer, larger PRs ... each still within the size cap of pr-prep step 1a", linking `pr-prep.md#1-gate-checks` (the anchor review-fix-loop.md already uses) rather than restating 400 lines. "3-4 well-described PRs" became "a few".
4. **`workflows/divergent-design.md` step 1.1 (audit line 77).** The full scan of `docs/decisions/log.md` became a targeted `rg -n -i` on the step-1.0 keywords over `docs/decisions/`, then reading only matching rows and records. The step says why: the log is about 157 KB (156,570 bytes measured at ec055635; the audit's ~39k tokens).
5. **`guides/bare-host-hook-wiring.md` §3 sandbox bullet.** One note: sandboxed commands no longer read SSH or cloud logins by default from Claude Code 2.1.341, so expect `git` over SSH to fail in the bare-host sandbox. The sandbox has no egress, so the changelog could not be read here: the note is written as the drift audit's claim (item 7) with its source path, per acceptance criterion 4. It names no setting, since the audit names none. After review pass 1 (security, Low) it also states the residual risk of re-allowing SSH reads and prefers running that `git` outside the sandbox (constraint S1 counts a relaxation as valid design when it states its residual risk). The final confirming pass found that the first wording ("undo the credential `denyRead` above") was wrong, since that deny list has no `~/.ssh` entry; the note now says so.

## Design choices

No choice here had 3+ viable options, so no divergent design ran.

- Branch-strategy wording: the brief fixes the approach (point at step 1a, do not restate a number); the only call was the anchor, and the existing `pr-prep.md#1-gate-checks` link is reused.
- Round-claim scope: the brief names DD lines 344 and 445; the dependent checklist item (459) and Path C clause (419) were removed too, because leaving a checklist that requires a section the workflow no longer describes would be new dead text.
- SSH note: claim-with-source rather than confirmed fact, because the changelog cannot be fetched from the sandbox.

## Gotchas

- Failure-pattern grep: FP-029, FP-093
  - FP-029 (a markdown link to a file that does not exist on the target branch; the same risk applies to an anchor): the new branch-strategy link reuses an anchor already linked from `workflows/review-fix-loop.md`, and the heading `#### 1. Gate checks` was checked to exist.
  - FP-093 (instruction surfaces that contradict each other): this is the branch-strategy fix itself; pointing at step 1a keeps one source of truth for the cap.
- Failure-pattern skip: the one fix(...) commit corrects review findings in docs (a missed residue line and a stale decision note, both FP-093's instruction-drift class; and a missing risk sentence, an omission in a new note): none is a new, reusable failure pattern.
- Line numbers in the brief are the audit's (at 97d22f96); all text was found by content.

## For the dev cycle

The brief keeps the repo `CLAUDE.md` out of scope (an instruction file), so the triage's [D11] change is proposed here for the owner, not made.

Current line (repo `CLAUDE.md`, "Code" section, the headless rule), the clause concerned:

> `--permission-mode acceptEdits` only when it writes, and then an `--add-dir` per outside root, treated as writable.

Proposed wording (drift audit item 11: "2.1.340 (Dec 8): acceptEdits asks before every mv; headless needs `Bash(mv *)`"; not verified from the sandbox):

> `--permission-mode acceptEdits` only when it writes, and then an `--add-dir` per outside root, treated as writable; since Claude Code 2.1.340 acceptEdits asks before every `mv`, so a headless call that moves files also needs `--allowedTools 'Bash(mv *)'`.

Neither live headless call (`scripts/lite-review.py`, `test/skills/generate-reports.bash`) passes `acceptEdits` or runs `mv` today (`rg` at ec055635), so the change is guidance for future calls, not a fix to a current one.

Found in review, already on main, out of this sweep's scope (security review pass 1, Informational): pr-prep step 1c's pre-mortem fallback is skipped whenever any `docs/working/pre-mortem-*.md` exists, not only one for the branch, and the tracked `docs/working/pre-mortem-dev-cycle-owner-facing-fixes.md` always matches, so the fallback never fires in this repo. A follow-up could limit the check to artifacts the branch adds.

Also found in the final pass, outside this brief's scope:

- `docs/roadmap.md:528` still lists "the divergent-design round-claim section" as a decision for the two ported Ideas (outcome check, subtraction pass). This branch settles it: DD no longer has the section. The dev cycle owns the roadmap.
- The SSH note's last clause holds for sandboxed Bash, but no `Read(~/.ssh/**)` deny exists in `hooks/wiring.json` for the file Read tool either (final security review, Informational, pre-existing). A dev-cycle item could weigh adding it to the credential deny list.
- pr-prep 6a's skeleton script filters `r<N>` tokens out of branch names (`workflows/pr-prep.md:362`), a leftover from the loop's `feat/rN-...` branch naming. It names no loop and is harmless, so it was left.

## Verification

- Review: three `/code-review` passes (`docs/reviews/code-review-rubric-2026-12-14-docs-dead-text-sweep-duet.md`, `Fact-check runs: 1, 3, 3`); 5 amber findings, all fixed; final pass clean of red and open amber.
- Tests: `scripts/run-tests.sh` at a905603c: 1171 ok, 0 not ok, exit 0. Covering suites (pr-prep size gate, pivot consistency, DD eval and router, workflow required sections, agents sync, subagent context delivery, review-fix discipline) at 89f26a42: 38 ok, exit 0. `scripts/hermeticity-lint --root .`: exit 0.
- `scripts/confine-tests.sh --probe`: exit 3, first line "confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run." (expected inside the container), so the tests were not run confined.
