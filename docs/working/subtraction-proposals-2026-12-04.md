# Subtraction Proposals: by-hand pass, 2026-12-04

Date: 2026-12-04. The owner asked for this pass by hand. It covers one of the two jobs that Q-423 (whether to retire the self-improvement loop) found have no other home. The procedure is `guides/subtraction-checklist.md`. No file was deleted. Every item below is a proposal for the owner.

## Evidence gathered

1. **Hypothesis log.** `scripts/flag-removal-candidates.sh --with-usage --markdown` was run from `/workspace`. It must run there because `docs/working/hypothesis-log.md` is gitignored and does not exist in a fresh worktree; in a worktree the script exits 1. It flagged 11 entries: 8 REFUTED and 3 INCONCLUSIVE-EXPIRED.
2. **Complexity.** `scripts/health-check.sh` no longer has the workflow complexity check that the guide cites. It also ran past a 300 s timeout. The workflows were measured directly instead: line count and number of `###` sections.
3. **Usage.** `scripts/skill-usage-report.sh` read `~/.claude/logs/usage.jsonl`, which covers 2026-07-30 to 2026-12-04. Each low count was then read event by event. Caveat: many `file_read` events come from maintenance sweeps of this repo, for example a cluster at 2026-09-18 22:42–22:50 that read nearly every workflow within eight minutes. Those events are not real use, so a count of 1–2 that consists only of such reads is treated as close to zero. The log under-counts (Q-017), so no item below rests on usage alone.

The incident journal does not exist (`docs/working/incident-journal.md` is absent), and `guides/skill-recovery.md` names none of the candidates.

## Candidates

### workflows/user-testing-workflow.md + skills/user-testing-workflow/
- **Source:** complexity + usage
- **Evidence:** 490 lines and 22 `###` sections, over both of the guide's budgets (200 lines, 15 sections). The router skill has never been invoked. The workflow has one read, in the 2026-09-18 sweep. No project outside this repo has logged it.
- **Recommendation:** **remove**. Archive it under `archive/` so it can come back.
- **Notes:** This is the strongest case, with two corroborating signals. The repo makes no usability-testing claims. Dependencies to update: row 10 of the decision tree in `global-instructions/CLAUDE.md`, `README.md`, `AGENTS.md`/`GEMINI.md`, `guides/workflow-selection.md`, `guides/skill-trigger-guide.md`, and `test/workflow-required-sections.bats` / `test/pivot-consistency.bats` if they list it.

### workflows/branch-strategy.md + skills/branch-strategy/
- **Source:** usage + hypothesis (adjacent)
- **Evidence:** 443 lines. The router skill has never been invoked. The workflow has one read, in the 2026-09-18 sweep. Several open hypotheses on related work (integration-build-routing-trigger, integration-conflict-memory-log, pr-prep-integration-handoff) say the integration procedure "has never once been exercised". The dev cycle and build loop now do the multi-branch landing (a temp worktree and a gate per unit) that this workflow describes for a `dev` integration branch.
- **Recommendation:** **remove**, archived.
- **Notes:** The owner works solo and merges locally (memory: no GitHub routing). The multi-author research (Q-421) parked multi-author work until another author joins; if this comes back then, it should be written for that setup. Dependencies: row 11 of the decision tree, `workflows/pr-prep.md`, `workflows/parallel-worktrees.md`, the README, AGENTS/GEMINI, and the selection and trigger guides.

### skills/business-plan-critique-{moat,unit-economics,market-sizing}/
- **Source:** usage
- **Evidence:** About 880 lines of skill across the three. None has ever been invoked through the Skill tool. Their only events are reads in this repo on 2026-09-18 and 2026-09-26, and no other project has logged them. They do have fixture suites under `test/skills/`.
- **Recommendation:** **owner's call**: remove, or keep as off-domain. This is not a defect. The question is whether the owner writes business plans or pitches. If not, the three descriptions cost listing space in every session, and the fixture suites cost upkeep.
- **Notes:** `skills/draft-review/SKILL.md` picks them as critics automatically, so removing them means editing that skill's critic table and its tests.

### workflows/task-decomposition.md + skills/task-decomposition/
- **Source:** usage
- **Evidence:** 211 lines. The router skill has never been invoked, and the workflow has one read, in the sweep.
- **Recommendation:** **trim or merge into RPI**, not remove. Its job, fanning out research for one task, is a paragraph's worth of guidance inside RPI research. Weak evidence alone: the decision tree places it after RPI, so it seldom gets picked.
- **Notes:** This is row 7 of the decision tree, which the Batch fan-out section contrasts with row 2. Merging it means rewording that contrast.

### workflows/codebase-onboarding.md
- **Source:** complexity
- **Evidence:** 542 lines and 17 `###` sections, over both budgets. It has two reads, both on its own feature branch or in the sweep.
- **Recommendation:** **trim**. Keep it: it is low-frequency by design, since it runs once per new project. Cut sections down to the orientation doc's template and the steps that produce it.

## Hypothesis-log entries (no file action)

All 11 flagged entries map to the self-improvement loop's own machinery: its gates, its hypothesis grammar, the modularization of `scripts/self-improvement.sh`, task summaries and the hypothesis backlog. One exception is **cross-session-handoff** (the RPI handoff template). RPI's checkpoint and handoff docs exist and 5 of them are tracked, so it does not qualify. **negative-test-fixtures** led to `test/skills/*-edge-cases.bats`, which are now real suites. If Q-423 is answered [1] or [2], the removal unit deletes the rest. If [3], they stay as dormant history. Either way, nothing to propose here.

## No action needed

- **spike**: low use (one Skill invocation, 2026-10-07), but small and scoped. Feasibility questions do come up.
- **parallel-worktrees**: the router has never been invoked, but the workflow was read 3 times outside the sweep, and the batch-routing hook triggers it.
- **divergent-design, pr-prep, research-plan-implement, review-fix-loop**: over 200 lines but in heavy use. The guide says "trim, don't remove", and none shows a trim signal today.
- **cowen-critique, yglesias-critique, design-space-situating, matrix-analysis, dependency-upgrade, arithmetic-eval, audience-profiles, reader-testing, constraints-builder**: low but real use, some of it in other projects, or added within the last month (the grace rule).

## Notes on the procedure itself

- `guides/subtraction-checklist.md` cites a health-check complexity check that no longer exists, and it starts "after each self-improvement round". `scripts/flag-removal-candidates.sh` needs the gitignored hypothesis log and sources `scripts/lib/si-morning-summary.sh`. All three are in the Q-423 removal unit. If the pass is ported (Q-423 [2]), it needs its own complexity measure (the one used above fits in a few lines). Most of its evidence would then come from usage and the outcome check (new roadmap Idea, 2026-12-04), not the loop's hypothesis log.
- The 200-line budget no longer tells workflows apart: 9 of 10 workflows exceed it. The section count does: only user-testing (22) and onboarding (17) are over 15.
