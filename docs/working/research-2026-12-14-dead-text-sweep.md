# Research: dead-text sweep (triage A7)

Goal · Remove or correct the dead and drifted text the three Duet audits of 2026-12-14 found (triage A7)
Project state · main at ec055635; brief `docs/working/briefs/2026-12-14-dead-text-sweep.md`
Task status · implemented, in review

Last verified: 2026-12-14
Relevant paths: workflows/pr-prep.md, workflows/divergent-design.md, workflows/branch-strategy.md, guides/bare-host-hook-wiring.md

## Sources read

- `docs/working/triage-2026-12-14-duet-audits.md` (item A7, and its "checked against current main" list)
- `docs/working/feedback/claude-workflows audit scaffolding for weaker models.md` (rows W6, W7; hygiene note on `branch-strategy.md:150`)
- `docs/working/feedback/claude-workflows upstream-drift audit.md` (rows 7 and 11)
- `docs/decisions/log.md` row 93 (the self-improvement loop retired, 2026-12-06)
- Git history of the pr-prep note: commit 5c01fc4d7 (2026-05-15), merged as `feat/r2-pr-prep-pre-mortem-fallback`, a round-2 branch of the self-improvement loop

## What was removed or changed, and why

1. **`workflows/pr-prep.md`, step 1c (audit lines 109-129).** Removed the HTML comment "pr-prep-pre-mortem-fallback-r2 (separability note for future self-eval)". It explained why round R2 of the self-improvement loop's idea was distinct from the rejected round R1 (commit 6ee0ae8, no longer reachable), so the loop's validation would not reject it as a repeat. Its branch name (`feat/r2-...`) and the R1/R2 framing are the loop's rounds. Row 93 retired that loop; nothing reads the note now. The step's own prose (skip by default, artifact suppresses it) already says what the note guarded. Nothing else in pr-prep pointed at the loop.
2. **`workflows/divergent-design.md`, round claim (audit lines 344-346, 445, 459).** Removed the Path C "machine copy: the round claim" bullet, the step-5 "Round claim" record subsection, its Done-when checklist item, and the Path C checklist clause that required it. All of them apply only "when DD is invoked within a multi-round generation/picker context"; the only such context was the self-improvement loop (a repo-wide `rg` for `round claim`, `multi-round` finds no other caller outside the decision records, run data and eval transcripts). No evaluator ever read the section (decision 012 pillar 1b is producer-only). The Path C lead-in now says the choice reaches the user through one artifact, the questions entry. Decision 012 itself stays, as history (row 93 keeps the records).
   - Left in place: line ~607's note that the Diamond 1 worked example was a per-round output of the retired loop. It explains why no example ships; it does not point a reader at the loop as live. Out of the brief's named lines.
3. **`workflows/branch-strategy.md` (audit line 150).** "3-4 larger PRs" replaced by "fewer, larger PRs ... each still within the size cap of pr-prep step 1a", linking `pr-prep.md#1-gate-checks` (the anchor review-fix-loop.md already uses) rather than restating 400 lines. "3-4 well-described PRs" became "a few".
4. **`workflows/divergent-design.md` step 1.1 (audit line 77).** The full scan of `docs/decisions/log.md` became a targeted `rg -n -i` on the step-1.0 keywords over `docs/decisions/`, then reading only matching rows and records. The step says why: the log is about 157 KB (156,570 bytes measured at ec055635; the audit's ~39k tokens).
5. **`guides/bare-host-hook-wiring.md` §3 sandbox bullet.** One note: sandboxed commands no longer read SSH or cloud logins by default from Claude Code 2.1.341, so expect `git` over SSH to fail in the bare-host sandbox until allowed. The sandbox has no egress, so the changelog could not be read here: the note is written as the drift audit's claim (item 7) with its source path, per acceptance criterion 4. It names no setting, since the audit names none.

## Design choices

No choice here had 3+ viable options, so no divergent design ran.

- Branch-strategy wording: the brief fixes the approach (point at step 1a, do not restate a number); the only call was the anchor, and the existing `pr-prep.md#1-gate-checks` link is reused.
- Round-claim scope: the brief names DD lines 344 and 445; the dependent checklist item (459) and Path C clause (418) were removed too, because leaving a checklist that requires a section the workflow no longer describes would be new dead text.
- SSH note: claim-with-source rather than confirmed fact, because the changelog cannot be fetched from the sandbox.

## Gotchas

- Failure-pattern grep: FP-029, FP-093
  - FP-029 (a markdown link to a file or anchor that does not resolve): the new branch-strategy link reuses an anchor already linked from `workflows/review-fix-loop.md`, and the heading `#### 1. Gate checks` was checked to exist.
  - FP-093 (instruction surfaces that contradict each other): this is the branch-strategy fix itself; pointing at step 1a keeps one source of truth for the cap.
- Line numbers in the brief are the audit's (at 97d22f96); all text was found by content.

## For the dev cycle

The brief keeps the repo `CLAUDE.md` out of scope (an instruction file), so the triage's [D11] change is proposed here for the owner, not made.

Current line (repo `CLAUDE.md`, "Code" section, the headless rule), the clause concerned:

> `--permission-mode acceptEdits` only when it writes, and then an `--add-dir` per outside root, treated as writable.

Proposed wording (drift audit item 11: "2.1.340 (Dec 8): acceptEdits asks before every mv; headless needs `Bash(mv *)`"; not verified from the sandbox):

> `--permission-mode acceptEdits` only when it writes, and then an `--add-dir` per outside root, treated as writable; since Claude Code 2.1.340 acceptEdits asks before every `mv`, so a headless call that moves files also needs `--allowedTools 'Bash(mv *)'`.

Neither live headless call (`scripts/lite-review.py`, `test/skills/generate-reports.bash`) passes `acceptEdits` or runs `mv` today (`rg` at ec055635), so the change is guidance for future calls, not a fix to a current one.

## Verification

See the review rubric and test runs recorded in the branch's commits.
