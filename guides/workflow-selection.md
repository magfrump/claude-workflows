# Workflow Selection Guide

A prescriptive decision tree for choosing the right workflow given a task type. Start at the top and follow the first matching condition.

> **Canonical source:** The workflow decision tree in `CLAUDE.md` is authoritative. This guide expands on it with disambiguation tips and worked examples. If this guide and CLAUDE.md conflict, CLAUDE.md wins.

## Quick-Start Decision Tree

Evaluate triggers top-to-bottom. Take the **first match**; if none match and the task is non-trivial, default to RPI.

```
Is this a brand-new or unfamiliar codebase?
  YES → codebase-onboarding
  NO  ↓

Does the message bundle 2+ independent tasks (bug list, feedback batch, "a few things:")?
  YES → parallel-worktrees (split, then route each item back through this tree)
  NO  ↓

Does the task involve a design choice with 3+ viable approaches?
  YES → divergent-design
  NO  ↓

Is the goal to explain or generate hypotheses ("why does", "what's causing")?
  YES → divergent-design, epistemic variant (for a bug: reproduce first, per the debugging defaults)
  NO  ↓

Is the task building a new skill, workflow, plugin, or slash command?
  YES → tooling discovery pass first, then skill-creator if nothing fits
  NO  ↓

Is this a non-trivial feature or bug fix (touches >1 file, root cause unclear)?
  YES → research-plan-implement
  NO  ↓

Does the task touch multiple subsystems that can be investigated independently?
  YES → task-decomposition
  NO  ↓

Is the question "can this work?" or a feasibility/proof-of-concept question?
  YES → spike
  NO  ↓

Is the work ready to land, or to open as a PR?
  YES → pr-prep (includes review-fix-loop)
  NO  ↓

Planning, running, or analyzing a usability test?
  YES → user-testing-workflow
  NO  ↓

High-throughput multi-branch development with async review?
  YES → branch-strategy
  NO  ↓

Did the user ask for a maintenance or planning pass over the repo?
  YES → the dev-cycle skill
  NO  → research-plan-implement (the default for a non-trivial task)
```

### Debugging defaults (not a separate workflow)

Debugging is not a standalone workflow — CLAUDE.md's "Debugging defaults" section defines the core loop and its extensions, and applies to **all** bug-fixing work (whether inside RPI or standalone). Key points:

1. Reproduce first
2. Read the error
3. Hypothesize specifically
4. Test, don't guess
5. Escape hatch at 3 failed hypotheses → pivot to RPI research
6. Fix root cause, not symptom

## Disambiguation: Similar Workflows

### Spike vs Divergent-design (for exploration)

| Factor | [spike](../workflows/spike.md) | [divergent-design](../workflows/divergent-design.md) |
|---|---|---|
| Core question | "Can this work?" / "How does X behave?" | "Which option should we pick?" |
| Output | Proof-of-concept + findings | Ranked candidates with tradeoff analysis |
| Scope | Single approach, timeboxed (30 min default) | 8–15 candidates, structured pruning |
| Branch | Throwaway | Working branch |

**Rule of thumb:** If you're testing feasibility of one idea, use spike. If you're choosing between multiple viable approaches, use divergent-design.

### Task-decomposition vs Research-plan-implement (for large tasks)

| Factor | [task-decomposition](../workflows/task-decomposition.md) | [research-plan-implement](../workflows/research-plan-implement.md) |
|---|---|---|
| Subsystems involved | 3+ independent areas | Any (often 1–2 areas) |
| Parallelizable | Yes — sub-agents investigate independently | Sequential phases |
| Best when | Sub-investigations don't depend on each other | Research must inform a single coherent plan |

**Rule of thumb:** If the task naturally splits into independent questions that different agents could answer in parallel, use task-decomposition. If the research needs to build a single coherent picture before planning, use research-plan-implement.

### Parallel-worktrees vs Task-decomposition (for fanning out)

| Factor | [parallel-worktrees](../workflows/parallel-worktrees.md) | [task-decomposition](../workflows/task-decomposition.md) |
|---|---|---|
| Input | *N* independent tasks in one message | *One* task spanning several subsystems |
| What fans out | Implementation — one subagent per item, each in its own git worktree | Research — sub-agents investigate; implementation stays sequential |
| Routing | Pre-pass: each item goes back through the tree on its own | Layered on top of RPI |

**Rule of thumb:** Ask "do these share files or an order?" Yes → task-decomposition or RPI. No → parallel-worktrees.

## How workflows compose

Workflows hand off to each other. The most common paths:

- **Batch fan-out → per-item workflows** ([parallel-worktrees](../workflows/parallel-worktrees.md)): a batch of independent tasks is split first, then each item routes through the tree on its own. One item may become an RPI feature, another a standalone bug fix, another a DD decision. Implementing items run in parallel git worktrees, and each goes through its own `pr-prep` pass and merges once its review loop has ended.
- **Codebase onboarding → RPI**: Onboarding's architecture map and conventions replace the broad exploration part of RPI research, letting you scope research to the specific task.
- **RPI ↔ Divergent Design**: When RPI research surfaces 3+ viable approaches, invoke DD as a sub-procedure. DD's decision feeds back into the RPI plan. Carry RPI's constraints into DD's diagnosis step. This is the most common composition.
- **Inside Divergent Design**: `matrix-analysis` scores candidates and `what-if-analysis` stress-tests the top picks. If the framing feels off, use DD's Double Diamond variant first, and `design-space-situating` only if that fails to produce a coherent framing.
- **RPI ↔ Spike**: When RPI hits a feasibility question that can't be answered by reading code, pause and spike it. The spike's RPI seed section is the handoff back — load it as input to RPI research.
- **DD → Spike**: DD candidates that involve unfamiliar libraries or techniques can be validated with a spike before committing to a decision.
- **RPI → PR-prep**: Once RPI implementation is complete, PR-prep packages the work for review. PR-prep embeds the review-fix loop (see [review-fix-loop](../workflows/review-fix-loop.md)).
- **RPI → its own verify step**: If RPI research reveals the root cause of a bug, skip to RPI step 7, Verify and loop.
- **Systematic debugging → RPI**: After 3 failed hypotheses, pivot to RPI's research phase, carrying the "What this bug isn't" section as the global instructions' Debugging defaults describe.

Most workflows have a "When to pivot" section that documents these handoffs in detail. When loading a downstream workflow, carry forward the upstream artifacts (research docs, decision records, spike seeds) rather than starting from scratch, and note the composition in commit messages or working docs (e.g., "DD output loaded into RPI plan") to maintain traceability.

## Workflow Reference

| Workflow | One-line summary |
|---|---|
| [research-plan-implement](../workflows/research-plan-implement.md) | Default loop: research → plan → review → implement |
| [divergent-design](../workflows/divergent-design.md) | Structured brainstorming for decisions with multiple options |
| [parallel-worktrees](../workflows/parallel-worktrees.md) | Split a batch of independent tasks and implement them in parallel git worktrees |
| [task-decomposition](../workflows/task-decomposition.md) | Split large tasks into parallel sub-investigations |
| [spike](../workflows/spike.md) | Timeboxed feasibility exploration on a throwaway branch |
| [codebase-onboarding](../workflows/codebase-onboarding.md) | Structured orientation for unfamiliar codebases |
| [pr-prep](../workflows/pr-prep.md) | Package work for async review (includes review-fix-loop) |
| [branch-strategy](../workflows/branch-strategy.md) | High-throughput feature branches with async review |
| [integration-branch-refresh](../workflows/branch-strategy.md#integration-branch-refresh) | Standard process to consolidate all open PRs into one reviewable, conflict-resolved integration branch |
| [user-testing-workflow](../workflows/user-testing-workflow.md) | Plan, run, and interpret usability tests |
