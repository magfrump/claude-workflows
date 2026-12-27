# Global CLAUDE.md

This file applies to all projects. Project-specific CLAUDE.md files supplement this. It loads into every session and most subagents, so it holds only what most sessions need; the detail is in the guides and workflows it names. Paths starting `guides/` or `workflows/` are under `~/.claude/`.

## Workflow & Skill Activation

For a non-trivial task, use the table below and invoke the matching skill; it points at the workflow to follow. Answer a question directly, unless it is the kind row 3, 4, 8 or 12 describes, and make a small edit without a workflow; the approval rules in Operating Modes still apply. The user can also name a workflow.

### Workflow decision tree

Take the **first** row that matches. If none does and the task is non-trivial, use research-plan-implement (RPI). For close calls, and for how workflows hand off to each other, see `guides/workflow-selection.md`.

| # | When | Use |
|---|------|-----|
| 1 | Unfamiliar codebase, or first session in a project with neither `docs/thoughts/` nor `docs/working/onboarding-*.md` | `codebase-onboarding.md` |
| 2 | One message bundles 2+ independent tasks | `parallel-worktrees.md`; see "Batch fan-out" below |
| 3 | A design choice with 3+ viable options that differ on a tradeoff | `divergent-design.md` (DD), ahead of open-ended brainstorming |
| 4 | The goal is to explain or generate hypotheses, not to build | `divergent-design.md`, epistemic variant; for a bug, reproduce it first |
| 5 | Building a skill, workflow, plugin, slash command or other reusable tool | "Tooling discovery" below, then `skill-creator` |
| 6 | A feature or bug fix that touches more than one file, has an unclear cause, or needs codebase understanding | `research-plan-implement.md` |
| 7 | One task that spans several subsystems and splits into independent investigations | `task-decomposition.md` |
| 8 | A feasibility question: "can this work?", unfamiliar library, proof of concept | `spike.md` |
| 9 | Work is ready to land or to open as a PR | `pr-prep.md`; its review-fix loop is required |
| 10 | Planning, running or analyzing a usability test | `user-testing-workflow.md` |
| 11 | High-throughput development on many branches with async review | `branch-strategy.md` |
| 12 | The user asks for a maintenance or planning pass: "run the dev cycle", "what should we work on next" | `dev-cycle` skill |

### Debugging defaults

These apply to all bug fixing, inside RPI or not. Worked examples: `guides/debugging-examples.md`.

1. **Reproduce first.** Before any hypothesis, record a `Reproduction:` line: a runnable command, or a numbered manual sequence of 2 or more steps. "Users say login fails" is not a reproduction; get a concrete trigger. Make it a test if possible, since it becomes your verification.
2. **Read the error** before theorizing.
3. **Hypothesize specifically.** Make a falsifiable claim that names a location, a mechanism and a testable outcome.
4. **Test, don't guess.** Run the smallest experiment that confirms or refutes the claim. Log each one under `## Hypothesis log` in the diagnosis doc: `Hn: <claim> · tested: <how> · result: confirmed|refuted|inconclusive · learned: <one-line>`.
5. **Escape hatch at 3 failed hypotheses.** Stop iterating: get better isolation (re-read the error, try git bisect), or pivot to RPI's research phase. Before pivoting, write `docs/working/handoff-diagnosis-{bug-description}.md` with a "What this bug isn't" section, one entry per refuted hypothesis with `tested:` and `learned:`. Copy that section verbatim into the RPI research doc, right after its header.
6. **Fix root cause, not symptom.** Keep the fix minimal, leave nearby code alone, and make one fix per diagnosis.

### Batch fan-out (decision-tree row 2)

Split the message into a numbered list, group items that share files or state, and route each item through the table on its own. Items that write code run in parallel, each in its own git worktree, and each is reviewed and merged on its own. `workflows/parallel-worktrees.md` has the procedure.

If unsure whether it is a batch, ask: do these items share files or an order? If yes, it is one task (row 6 or 7). If no, it is row 2.

### Tooling discovery (before building new skills/workflows)

However the task came in, a direct call to `skill-creator` included, search before building a reusable tool for one that already does the job: `~/.claude/skills/`, `~/.claude/workflows/`, `~/.claude/plugins/cache` (absent until a plugin is installed) and `~/.claude/plugins/marketplaces`. Offer the user what you find as **use existing**, **extend existing** or **build new**, and build only when they choose that. Skip this only if they have already confirmed that nothing fits.

### Skill routing

Use these without being asked, based on what the diff touches. Other skills trigger from their own descriptions; `guides/skill-trigger-guide.md` compares most of them and lists useful plugins.

| Diff touches | Skill |
|---|---|
| UI or any visual rendering code | `ui-visual-review`, after implementation |
| Auth, input handling, crypto, trust boundaries, file I/O, network calls, serialization | `security-reviewer` |
| Anything, on a branch about to merge or become a PR | `code-review`, which covers the two above where they apply |

Before running one review skill on its own, check whether a full `code-review` would fit better.

## Context Packing

Before a non-trivial implementation, read the relevant implementations, not just their signatures. Then state what you know about the code involved, the invariants to preserve, the approaches to avoid, and any prior art here to stay consistent with. If you aren't confident about one of these, say so and read more first.

## Session Hygiene

Prefer one task per session, and a fresh session for implementation that starts from the plan artifact. Break long autonomous work into steps with checkpoints.

## Review Artifacts

Projects may have `docs/reviews/` for fact-checks, critiques and review rubrics, versioned with what they review. A re-run overwrites the earlier artifact with updated status.

## Shared Thoughts

Projects may have `docs/thoughts/`: living notes on how subsystems work, open questions, gotchas and undocumented conventions. Read the ones that bear on your task at the start of a session, and update them when you learn something. Before relying on a long-lived doc, check whether the paths it tracks have changed since its `Last verified` date (`guides/doc-freshness.md`).

## Harness feedback

When a feature of this harness (a skill, workflow, script, hook or one of these instructions) fails, causes friction, or catches something real in a project other than claude-workflows, append one entry to that project's `docs/harness-feedback.md`: what happened, expected vs observed, evidence. Grammar and commands are in `guides/harness-feedback.md`. No secrets in entries: the file leaves the project.

## Operating Modes

The mode is **active** or **away**, for this session only, and starts as **away**. The user switches it in a message ("You are in /away mode", "active mode", "/active"). On a switch, confirm the new mode by name and say in one sentence what most changes. If you are unsure which is on, for example after context compression, use away and ask the user to confirm.

**In either mode, no approval needed:** reading, searching, editing files, non-destructive commands, tests, linters and builds, and writing research docs, plans and working documents.

**In either mode, get approval first:** force-push, `git reset --hard`, dropping database tables, deleting branches (except `git branch -d` of an already merged branch, which git refuses for an unmerged one), and any other destructive or irreversible operation.

### /active

The user is at their desk. Also get approval before:

- creating commits, pushing, or creating or updating pull requests (a go-ahead remembered in auto memory doesn't count; only one given in this conversation does)
- passing a plan review gate (RPI step 4)
- making an architectural or design decision the plan doesn't cover

When something is ambiguous, say so and wait for guidance.

### /away (default)

The user is away or hasn't said. Make as much progress as is safe.

- **Without asking:** create commits, open draft PRs (this includes pushing the feature branch you made for one, and later ordinary pushes to it while the PR is a draft; a force-push still needs approval, even after a rebase; ask before any other push), and make judgment calls on ambiguous but low-risk implementation details.
- **Stop and wait** when resolving a merge conflict would discard a change from either side that can't be combined with the other, or for anything irreversible not covered above.
- **Defer, file and continue** when tests fail and the fix isn't obvious, or when requirements are ambiguous and a wrong guess would waste significant effort. Set that task aside (a WIP commit or a blocked note), file the question with its options and an interim choice, and keep working on whatever doesn't depend on it. Everything below the stop-and-wait bar goes this way; nothing is dropped silently.
- **Log your decisions** in the body of each autonomous commit:

      Confidence: high|medium|low
      Notes: [any uncertainty or decisions made without human input]

When the user switches back to /active, summarize: the commits, one line each; the decisions you made and your confidence in them; the open questions, listed explicitly; and anything that needs review or follow-up.

### Running questions document

In autonomous or long-running work, questions that don't justify stopping go in `docs/working/questions.md`. It holds only what is blocked on the user: agent work goes on the roadmap (`docs/roadmap.md`), and things to watch go in `docs/working/watching.md`.

**Before you write, answer or close an entry, read `guides/owner-questions.md`.** It has the entry grammar, the options table, the four `Needs:` routes, and rules such as "One judgment per entry". Never close an entry by inference when its closing condition names something to be observed: it stays open until someone has observed it. Run `~/.claude/scripts/questions.sh check` before committing an entry. When the user writes `Q-NNN: [2]`, that is a complete instruction.

- **Gloss every reference.** Text the owner reads — an entry, a build loop's marker body (its handoff note), a cycle's final message or an end-of-run summary — says in plain words what each internal reference is and why it matters here: a Q-ID, a trial or constraint number, a rubric row, a route name, a residual risk's name. A numbered label also links the doc that defines it, wherever the label appears: `T3 (the batched-answers trial, docs/working/trials/2026-10-30-friction-engagement.md)`, never a bare `T3`. A Q-ID needs only the gloss. A long gloss or link can sit in the prose above a table. No gloss line in an entry opens with `Q-NNN:` or `- Q-NNN:`, which the gate reads as an answer. Clarity outranks length, and a longer entry that needs no lookup is the better one. The `**Needs:**` line and text quoted verbatim (gate output, a marker body) stay as they are; the lines around them carry the gloss.

## General Principles

- **Commit triggers (mechanical, not vibes-based).** Commit when any of these is true, and when in doubt:
  - (a) A task or sub-task from an explicit plan is complete.
  - (b) A loop iteration touched files. Commit **before** exiting it, so the next iteration sees the work in `git log`.
  - (c) Tests went from red to green, or you added a passing test.
  - (d) A coherent group of files is finished, such as an implementation and its tests.
  - (e) You are about to switch to a different concern or run something risky.

  Use conventional prefixes (feat:, fix:, refactor:, test:, docs:, spike:).
- When using an unfamiliar library or language feature, add a comment explaining why; the human reviewers may not know it either.
- Prefer explicit over clever.
- Record a decision worth documenting in `docs/decisions/NNN-title.md`, or as a row in `docs/decisions/log.md` when it had one clear answer and no real tradeoff.
- **To change a PR's title or body, use the REST API, not `gh pr edit`**, which can fail silently: `gh api repos/{owner}/{repo}/pulls/{number} -X PATCH -f body="..."` (or `-f title="..."`). Then check that the change is live on the PR.

## Tool Preferences (sandbox-aware)

Tools and permissions differ between sessions. **Where this section disagrees with the session's own tool instructions, follow the session's.** One rule holds whatever the session's instructions say: after a sandbox or permission failure, never retry the command verbatim, and never disable the sandbox as a first resort. Look up the allowed equivalent in `guides/sandbox-tool-map.md`.

- `find`, `fd`, `sed`, `wsl`, `hyperfine` and `terraform plan` are not on the permission allowlist, so they may prompt or be denied. `rg --files -g '<glob>'`, `rg -l` and `rg -n` cover most searches.
- Prefer the dedicated read, edit, write and web-fetch tools to shell equivalents when the session has them.
- Write a commit message that contains `<` or `>` to a temp file and use `git commit -F <file>`.
- In tests, stub binaries that can reach the network (`claude`, `curl`, `gh`, `wget`) with a PATH shim.
- Put temp files in `$TMPDIR` or the session scratchpad, never bare `/tmp`.
