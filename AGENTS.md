# Agent Workflows

This file provides workflow instructions for AI coding agents. It is tool-agnostic and works with any agent that reads AGENTS.md (GitHub Copilot, Cursor, Cline, and others).

## Cross-project Workflows

When facing non-trivial tasks, check `workflows/` for applicable process docs before jumping to implementation:

- **research-plan-implement.md** — The default development loop. Research the codebase, write a plan, get human review, implement. Use for any non-trivial feature or bug fix.
- **divergent-design.md** — Structured brainstorming for architectural, library, or design decisions. Use when the first idea is probably not the best idea.
- **parallel-worktrees.md** — Batch fan-out: when one message bundles 2+ independent tasks, split them, route each item on its own, and implement independent items in parallel git worktrees, then review and merge each item on its own. Use when a request decomposes into tasks that share no files or state.
- **task-decomposition.md** — Breaking large tasks into independent sub-investigations. Use when a task touches multiple subsystems.
- **pr-prep.md** — Packaging work for async review across timezones. Use before merging a branch or opening a PR.
- **spike.md** — Quick timeboxed exploration of a library, approach, or proof-of-concept. Use when the question is "can this work?" not "build this."
- **branch-strategy.md** — Branch management and dev integration branch workflow for high-throughput feature development with async review.
- **user-testing-workflow.md** — Planning, running, and interpreting usability tests. Use when you need to design a user test, write moderator scripts, or analyze usability findings.
- **Systematic debugging** — Hypothesis-test debugging loop (reproduce → read the error → hypothesize → test), defined in global-instructions/CLAUDE.md's Debugging defaults section along with the 3-failed-hypothesis escape hatch and RPI handoff.
- **codebase-onboarding.md** — Structured orientation for unfamiliar codebases. Use when starting a new project or returning after a long absence — before any task-specific work.

When a workflow applies, follow it rather than jumping straight to implementation. Default: research-plan-implement for features, divergent-design for decisions, spike for unknowns, codebase-onboarding for new projects.

## Skills

Skills are focused, single-purpose process docs in `skills/`. Unlike workflows (which structure a whole task), skills activate based on what's being modified or what stage you're in. Apply them proactively when triggers match — read the skill file before starting the work it covers.

| Trigger | Skill | When |
|---------|-------|------|
| Diff touches **TSX, JSX, CSS, SCSS, Tailwind classes, Unity C# UI components**, or any visual rendering code | `ui-visual-review` | After implementation, before PR. Covers cross-resolution, overflow, sizing issues. |
| Diff touches **auth, input handling, crypto, trust boundaries, file I/O, network calls, serialization** | `security-reviewer` | During implementation or review. Design-level flaws, not linter findings. |
| **A branch about to merge or become a PR** (any codebase) | `code-review` | Orchestrates code-fact-check + security/performance/API-consistency critics in parallel. Integral to PR-prep's review-fix loop. |
| Reviewing a draft document, blog post, or written argument | `draft-review` | Coordinates fact-check + persona critiques (`cowen-critique`, `yglesias-critique`, `ai-personas-critique`). |
| Verifying factual claims in code, comments, docs, or written content | `fact-check` / `code-fact-check` | When claims need source-backed verification. |
| Evaluating tradeoffs across many options | `matrix-analysis` / `what-if-analysis` | Sub-procedures for divergent-design when the option space is wide. |
| **Framing a decision** before choosing — explicit request, or DD's Double Diamond variant failed to produce a coherent framing (contradictory DD constraints go to the Double Diamond first) | `design-space-situating` | Places the decision on eight design-space dimensions and surfaces misframing. Output feeds DD's diagnosis or RPI's plan. |
| Triaging tech debt, planning a dependency upgrade, or scoping test strategy | `tech-debt-triage`, `dependency-upgrade`, `test-strategy` | Use when the corresponding planning question comes up. |
| **Maintenance or planning pass over the repo** — "run the dev cycle", "maintenance pass", "what should we work on next", "update the roadmap" | `dev-cycle` | User-started outer loop over research-plan-implement and pr-prep: health and cleanup, every revisit trigger, watched questions, claim spot-check, conditional deep-audit check and brainstorm, roadmap (`docs/roadmap.md`), then build briefs for its top items; as orchestrator it also collects, lands and dispatches build loops. Questions for the user go to `docs/working/questions.md`. |

Other skills in `skills/` cover architecture review, performance review, API consistency, arithmetic eval, and self-eval. Browse the directory when a task wants a focused checklist rather than a full workflow.

**Composition note:** `code-review` may invoke `ui-visual-review` and `security-reviewer` as sub-critics when the diff matches their triggers. When running a standalone skill, check whether a full `code-review` pass would be more appropriate.

## Context Packing

Before starting any non-trivial implementation, explicitly establish context:

1. **State what you know** about the relevant parts of the codebase — which files matter, how they connect, what patterns they follow.
2. **Identify invariants** that must be preserved — existing APIs, data contracts, auth flows, caching layers, conventions.
3. **Note what to avoid** — approaches that won't work, known pitfalls, things that look right but aren't.
4. **Check for prior art** — does the codebase already solve a similar problem? If so, the new implementation should be consistent with it.

If you aren't confident about any of these, say so and read the relevant code before proceeding. Surface-level reading (signatures only) is not acceptable — read implementations.

## Shared Thoughts

Projects may optionally have a `docs/thoughts/` directory for working notes that persist across sessions:

- Current understanding of how subsystems work
- Open questions and known unknowns
- Gotchas and non-obvious behaviors discovered during implementation
- Patterns or conventions that aren't documented elsewhere

These are living documents. Update them when you learn something new about the codebase. Read them at the start of a session if they exist.

Long-lived documents (onboarding docs, spike records, shared thoughts) support **freshness tracking** via `Last verified` and `Relevant paths` fields. Before relying on these documents, check whether tracked paths have changed using `git log --since`. See `guides/doc-freshness.md` for the full heuristic.

## Harness feedback

When a feature of these workflows (a skill, workflow, guide or one of these instructions) fails, causes friction, or catches something real in a project other than claude-workflows, append one entry to that project's `docs/harness-feedback.md`: what happened here, expected vs observed, evidence. The owner copies the file to claude-workflows, where it becomes dev-cycle ideas. The entry grammar is in `guides/harness-feedback.md`; run `harness-feedback.py check` before committing, from `~/.claude/scripts/` where it is installed or from `scripts/` in your claude-workflows clone (its `init` creates `docs/harness-feedback.md`). No secrets in entries: the file leaves the project.

## General Principles

- **Commit triggers (mechanical, not vibes-based).** "Logical unit of work" defers indefinitely. Instead, commit whenever any of these is true:
  - (a) You completed a task or sub-task from an explicit plan (RPI plan checklist, decision record, todo list).
  - (b) You finished a Ralph-loop iteration that touched files — commit **before** exiting the iteration so the next iteration sees committed state in `git log` rather than a dirty working tree.
  - (c) Tests went from red to green (or you added a passing test).
  - (d) You finished a coherent file group (implementation + its tests, or a function + its callers updated).
  - (e) You're about to context-switch to a different concern, or are about to run a destructive/risky operation.
  - When in doubt, commit. Small commits are cheap; large unstaged changes are expensive to review and recover. Use conventional prefixes (feat:, fix:, refactor:, test:, docs:, spike:).
- When using an unfamiliar library or language feature, add a comment explaining "why"
- Prefer explicit over clever. Code is read more than written, and the readers may not share your context.
- When you encounter a decision worth documenting, create or update `docs/decisions/NNN-title.md` in the project. For smaller decisions that don't warrant a full record (single clear answer, no meaningful tradeoffs), add a row to `docs/decisions/log.md` instead.
