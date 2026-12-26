# Cross-Project Adoption Guide

How to adopt workflows, skills, and conventions from this repo in other projects.

## A) Full workflow section

Copy the **Workflow & Skill Activation** section from this repo's global instructions file into your target project's `CLAUDE.md`. (In a checkout it is `global-instructions/CLAUDE.md`; in the installed `~/.claude` payload it is `CLAUDE.md` at the root.) This includes the workflow decision tree, debugging defaults and skill routing table. The composition notes are in `guides/workflow-selection.md`. The section refers to the approval rules in **Operating Modes**, so copy that section too, or remove the reference. Leave out its "Running questions document" part unless `~/.claude/scripts/questions.sh` is installed where the project's sessions run.

**Dependencies:** Copy the `workflows/`, `skills/` and `guides/` directories in full, or selectively (see option B). Any workflow referenced in the decision tree that isn't present will silently fail to activate.

**Adapt:** Replace repo-specific paths (e.g., `docs/working/hypothesis-log.md`) with equivalents or remove references. Update the skill routing table if your project doesn't have the file types listed.

## B) Individual skills with dependencies

Each skill in `skills/` is a self-contained directory (`skills/<name>/SKILL.md` plus any supporting files such as `references/` or `personas.md`). To adopt one:

1. Copy (or symlink) the whole skill directory `skills/<name>/` into your target project's `skills/` directory — copying only `SKILL.md` drops its `references/` and other supporting files.
2. Check the skill for cross-references — some skills invoke others (e.g., `code-review` may call `code-fact-check`, `security-reviewer`, `ui-visual-review`). Copy those too.
3. If the skill must run on a kind of diff without being asked, add a routing entry to your `CLAUDE.md` skill table (see `guides/skill-creation.md`, section 3). Most skills trigger from their own descriptions and need none.
4. If the skill writes output to `docs/reviews/`, create that directory.

**Standalone skills** (no sub-skill dependencies): `fact-check`, `security-reviewer`, `ui-visual-review`, `cowen-critique`, `yglesias-critique`.

**Repo-only skills** (not usable in other projects): `self-eval` — it scores against `docs/evaluation-rubric.md`, which exists only in this repo, and stops with a message when the rubric is missing.

**Skills with dependencies**: `code-review` → `code-fact-check` + optionally `security-reviewer`, `ui-visual-review`. `draft-review` → `fact-check` + persona critics.

## C) Artifact directory convention

Create these directories in your project root:

- `docs/working/` — RPI research docs, plans, summaries, and checkpoint files. Ephemeral per-task artifacts live here.
- `docs/reviews/` — Outputs from review skills (fact-checks, critic critiques, verification rubrics). Versioned alongside the content they review.
- `docs/decisions/` — Architecture decision records (`NNN-title.md`) and a `log.md` for lightweight entries.

- `docs/harness-feedback.md` — Entries on how harness features work or fail in this project, which the owner copies back to claude-workflows. Create it with `~/.claude/scripts/harness-feedback.py init`; grammar and ingest in [`harness-feedback.md`](harness-feedback.md).

Add corresponding sections to your `CLAUDE.md` (see "Review Artifacts" and "Shared Thoughts" in this repo's global instructions file for the exact text).

## What to skip

These are specific to this repo's own development process and should **not** be copied:

- **`scripts/`** — Health checks (`health-check.sh`), which check this repo's own layout. (The self-improvement loop's scripts and its hypothesis tracking, listed here before, were retired on 2026-12-06.)
- **`docs/working/hypothesis-backlog.md`** — This repo's hypothesis backlog, kept as history since the loop that fed it was retired (its hypothesis log has been gitignored, local-only, since 2026-05).
- **`guides/subtraction-checklist.md`** — Written for this repo's retired self-improvement loop, not general-purpose.
- **`archive/docs/2026-04-08-ideas-backlog.md`** and round-tracking files — Internal roadmap artifacts.

## Verification

After setup, run these smoke tests to confirm workflows and skills activate correctly. If any fail, the most likely cause is a missing file reference in `CLAUDE.md` or a workflow/skill `.md` not copied to the target project.

1. **RPI activation.** Describe a multi-file bug to Claude (e.g., "Fix the login timeout bug"). Verify that Claude activates the research-plan-implement workflow — you should see it begin a research phase and reference `docs/working/` for artifacts.

2. **Code-review skill.** Ask Claude to review a diff or prepare a PR (e.g., "review this diff" or "open PR"). Verify the `code-review` skill triggers and produces output in `docs/reviews/`. If it invokes sub-critics (`security-reviewer`, `ui-visual-review`), those dependencies were copied correctly.

3. **Divergent-design activation.** Ask a design question with multiple viable approaches (e.g., "which approach should we use for caching — Redis, Memcached, or local LRU?"). Verify Claude activates the divergent-design workflow and evaluates candidates before committing to one.

4. **Artifact directories.** After completing any of the above, check that the expected directories exist and contain output:
   - `docs/working/` — research doc or plan from the RPI run
   - `docs/reviews/` — review output from the code-review run
   - `docs/decisions/` — decision record or `log.md` entry from the DD run

   If a directory is empty, the workflow ran but its output path may not match your `CLAUDE.md` configuration. Check the "Review Artifacts" and "Shared Thoughts" sections.

**Tracking adoption issues:** If a smoke test catches a setup problem, note it briefly (what failed, what was missing) so you can assess whether the checklist is catching real issues. This helps evaluate whether verification steps are worth maintaining.
