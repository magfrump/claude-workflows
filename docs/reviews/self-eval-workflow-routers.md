# Self-Evaluation: workflow routers (nine, scored as one pattern)

**Target:** `skills/{pr-prep,parallel-worktrees,codebase-onboarding,user-testing-workflow,research-plan-implement,divergent-design,task-decomposition,branch-strategy,spike}/SKILL.md` | **Type:** Skill (router) | **Evaluated:** 2026-12-24
**Evaluator:** Automated (self-eval skill) — human review required for flagged dimensions

Read at 5f6bf457. Condensed by the build loop from the evaluator's returned report.

---

## Automated Assessments

| Dimension | Score | Justification |
|---|---|---|
| Testability investment | Strong | The contract is text that can be checked: name, installed path, exception wording, stub size. Whether an agent then opens the right file needs transcripts; the research doc has a script for that. |
| Trigger clarity | Adequate | Every description has trigger phrases, and eight of nine name the neighbour to use instead (divergent-design names brainstorming). "fix this bug" and "implement X" are broad, and "architecture" also suggests `architecture-review`. The branch leaves frontmatter unchanged. |
| Overlap and redundancy | Strong | Routers hold no procedure, and each maps to one workflow. The hand-off block is copied nine times, but a test pins all nine. |
| Test coverage | Adequate | `workflow-routers.bats` and `divergent-design-router.bats` pass (15 of 15). The new assertion needs the exact exception sentence in every router. No test shows an agent choosing the right copy. |
| Pipeline readiness | Strong | Each works alone, and all nine target workflows exist. The build loop's prompt sends loops to three of them. |

### How the changed sentence reads

| Reader | Reading | Wrong action? |
|---|---|---|
| A build loop | Clear: its prompt uses the same term and orders the installed copy | No |
| A subagent of a loop | Ambiguous: it never sees the loop's prompt | Possible, limited. Fixed after this read: the prompt has the loop tell each subagent |
| A person's session in this repo | Clear, and the choice is unchanged | No |
| A session in another project | Clear: "when working inside claude-workflows" rules the second copy out | No |

---

## Flagged for Human Review

### Counterfactual Gap

The global instructions' table already routes. The routers add selection by description and an explicit path, and this change adds one exception. With the rule in the prompt, the exception's value is that the skill no longer contradicts the prompt.

### User-Specific Fit

The routers fire for every feature, fix, decision or landing; the exception matters for every build loop in this repo. In 30 days, 98 loops read a checkout's `pr-prep.md` and 11 the installed one.

### Failure Mode Gracefulness

A missing router, wrong path or dropped exception fails a test. An agent that reads the wrong copy produces normal-looking work; only its transcript shows it, and the research doc's script counts only a loop's own transcript, not its subagents'.

### Condition for Value

Installed workflows exist (met), loops know they are loops (met by the prompt), and the routers are released (not yet).

---

## Key Questions

1. Do you still try unreleased workflows in your own sessions here? If rarely, "always the installed copy" would be simpler.
2. The risk is a branch supplying the steps it is reviewed by, which also applies to an unattended session that is not a build loop. Is build loops where you want the line to stay?
3. Wording is tested and behaviour is not. Is a transcript check a month after release enough?
