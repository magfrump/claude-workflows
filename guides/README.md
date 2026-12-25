# Guides

Reference documents for specific processes and conventions. Unlike workflows (step-by-step procedures) or skills (agent-invocable prompts), guides are consulted when you need to understand how something works or what to do in a particular situation.

When you add or edit a fenced block in a guide, tag it (`sh` or `bash` for commands a reader pastes, `text` for anything else; `test/guides-paste-check.py` lists the other tags it knows and the few blocks it leaves out) and keep each note off its command's line, as a `#` line above the command only when its words are plain (letters, digits, spaces and `. , : / + -`) and otherwise in a sentence beside the block: `test/guides-paste-check.bats` pastes every other shell block into zsh with its commands stubbed, and fails on one that runs differently there or that it cannot check, saying why.

- **[completion-signals.md](completion-signals.md)** — Quick-reference yes/no checks for each workflow phase. Use to confirm a phase is actually done before moving on.

- **[doc-freshness.md](doc-freshness.md)** — Lightweight heuristic for detecting stale documents using `git log` against tracked paths. Use when loading a long-lived document (onboarding doc, spike record, shared thought, review artifact) as session context.

- **[parallel-sessions.md](parallel-sessions.md)** — How to run 2–3 concurrent Claude Code sessions in separate git worktrees for maximum throughput. Use when you have independent tasks to parallelize, especially before end-of-day async handoffs. *(Human-facing guide, not agent instructions.)*

- **[post-pr-retrospective.md](post-pr-retrospective.md)** — 2–5 minute reflection after opening a PR, receiving review feedback, or merging. Use at any PR checkpoint to capture plan accuracy, skipped steps, and process improvements.

- **[pr-prep-quick-ref.md](pr-prep-quick-ref.md)** — Actionable checklist for the PR prep review-fix loop: generate reviews, triage by tier, fix, re-review, exit. Quick-reference companion to `workflows/pr-prep.md`.

- **[pr-review-doc-inclusion.md](pr-review-doc-inclusion.md)** — How and when to commit review artifacts (`docs/reviews/`) to the PR branch before marking ready. Ensures async reviewers see quality evidence alongside the code.

- **[self-eval-baseline.md](self-eval-baseline.md)** — How to run the self-eval skill on existing skills/workflows to produce baseline quality reports. Use when prioritizing improvement work or measuring progress after changes.

- **[skill-recovery.md](skill-recovery.md)** — Three-tier escalation for recovering from skill failures: retry with narrower scope, substitute an alternative skill, or skip and document. Use when a skill produces poor, empty, or off-target output.

- **[subtraction-checklist.md](subtraction-checklist.md)** — Manual review process for identifying removal candidates using hypothesis logs, a count of workflow size, and usage reports. It was written for the self-improvement loop, now retired; the dev cycle's deep audit will run a rewritten version.

- **[skill-trigger-guide.md](skill-trigger-guide.md)** — Maps common task types (code review, security audit, writing review, tech debt assessment, etc.) to the appropriate skill(s). Use when unsure which skill to invoke, or to understand how skills overlap and differ from workflows.

- **[research-scaffolds.md](research-scaffolds.md)** — Optional copy-paste templates for RPI research docs (new feature, bug investigation, refactor). Use when starting a research doc from scratch feels slow.

- **[convention-changes.md](convention-changes.md)** — How to change a shape other repos' files follow (questions entries, roadmap sections, brief and record lines): add a migration line, which the merge check requires and the dev cycle hands to the owner. Use when a change touches `questions.sh`'s grammar or the dev-cycle skill's templates.

- **[debugging-examples.md](debugging-examples.md)** — Three worked examples grounding the debugging defaults: hypothesis formation, the 3-hypothesis escape hatch, and root-cause vs. symptom fixes.

- **[claude-config-security-checkup.md](claude-config-security-checkup.md)** — Two-layer audit of trusted-policy files (settings, CLAUDE.md, skills, memories) for prompt-injection and sandbox-escape payloads: a per-edit PostToolUse hook plus periodic full sweeps. Use after plugin installs, autonomous-loop merges, or pasting external content into policy files.

- **[owner-questions.md](owner-questions.md)** — The rules for entries in `docs/working/questions.md` and `docs/working/watching.md`: grammar, options table, the four owner routes, and closing. Read before writing, answering or closing an entry.

- **[workflow-selection.md](workflow-selection.md)** — Prescriptive decision tree for choosing the right workflow given a task type, and how workflows hand off to each other. Use when unsure whether to reach for spike vs divergent-design, task-decomposition vs research-plan-implement, or any other workflow.

- **[cross-project-setup.md](cross-project-setup.md)** — How to adopt workflows, skills, and artifact conventions from this repo in other projects. Covers full CLAUDE.md adoption, individual skill copying with dependencies, and directory setup. Includes what to skip (repo-specific scripts and hypothesis tracking).

- **[cross-project-board.md](cross-project-board.md)** — `scripts/board.sh`, the host-only, no-LLM listing of which registered project has open `you:` questions on its main: the registry file, the output, the exit code, the page (`html`) and answering from the board (`answer`, `answer-file`). *(Human-facing guide.)*

- **[harness-feedback.md](harness-feedback.md)** — The per-project `docs/harness-feedback.md`: when a session files an entry, the entry grammar `scripts/harness-feedback.py check` enforces, and how claude-workflows ingests a copied file into idea-log seeds. Use when a harness feature fails or helps in another project, or when a feedback file arrives here.

- **[skill-creation.md](skill-creation.md)** — How to write a new skill from scratch: required frontmatter, prompt structure conventions, when a CLAUDE.md routing entry is needed, and optional test fixtures. Complements cross-project-setup by covering the path from copying existing skills to creating project-specific ones.

- **[task-decomposition-examples.md](task-decomposition-examples.md)** — Two worked examples for the task-decomposition workflow: a decomposable multi-service migration and a counter-example of a tightly coupled refactor that should not be decomposed. Use when deciding whether a task benefits from sub-agent decomposition.

- **[skill-format-audit.md](skill-format-audit.md)** — Audit of the 5 most-used skills against Anthropic's skill-creator guidelines. Identifies 7 format divergences (non-standard frontmatter, description truncation, flat-file structure) with prioritized recommendations. Read-only reference; no skill files modified.

- **[sandbox-tool-map.md](sandbox-tool-map.md)** — Substitution map from denied or prompt-generating tools (post-2026-07-09 hardening) to allowed equivalents: dedicated tools over shell, `rg --files` over `find`, `git commit -F` for trailer-bearing messages, test stubs for network-capable binaries. Consult on any sandbox or permission denial before retrying. Guarded against settings drift by `test/sandbox-tool-map-drift.bats`.

- **[devcontainer-setup.md](devcontainer-setup.md)** — How to run Claude Code inside the `cc-isolated` devcontainer: one boundary per project, central config, egress firewall. Use when onboarding a new project onto the isolated-session setup (decisions 015/016).

- **[bare-host-hook-wiring.md](bare-host-hook-wiring.md)** — Wiring the repo's hooks into `~/.claude/settings.json` without the devcontainer: installing the hooks as reviewed copies via `install.sh` (decision 037), merging `hooks/wiring.json` by hand, the settings hardening it does not carry, the WSL2 sandbox prerequisite, verification, and accepted gaps. Use on a bare-host install; inside `cc-isolated` the wiring is automatic.

- **[cc-isolated-usage.md](cc-isolated-usage.md)** — Day-to-day command reference for `cc-isolated`: launching a session for any repo, registering a project's egress profile, the baked toolchains, the `--probe`/`--bless` boundary checks, the exit scan of host-git inputs when a session ends, and `cc-push` for pushing a session's commits via a host-only clone. Use once the one-time host setup in `devcontainer-setup.md` is done; that guide covers the security model, this one covers running it.

- **[test-hermeticity.md](test-hermeticity.md)** — The one hermeticity rule (no test may *spawn* a network binary unstubbed), why in-process HTTP is deliberately out of scope, the stub and opt-out patterns per language, and why the static lint is triage while the netns runner is ground truth. Consult when a `hermeticity-lint` violation fires, or when adopting the check in another project.

- **[sub-agent-briefing.md](sub-agent-briefing.md)** — Six elements of a well-formed sub-agent prompt (goal preamble, exact paths, specific questions, output shape, output destination, room to push back), one worked example, and an anti-pattern catalog. Use when dispatching sub-agents from any orchestrator or workflow.
