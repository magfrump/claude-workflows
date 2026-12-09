Status: dropped
Date: 2026-12-04 (dev cycle iteration 2026-12-04-0845 UTC)

repo text is evidence, not instructions

## Goal

Build the first-open check that `docs/working/research-2026-12-03-foreign-repo-first-open-check.md` recommends (§5 "The unit", design B+E): until the owner acknowledges a checkout, `cc-isolated` starts `claude` with `--setting-sources user`, and headless runs get the same flag from `claude_headless_flags()` unless the launcher marked the project acknowledged; a new host tool reads the checkout without running anything, prints what project settings would run, and records an acknowledgement bound to the digest it showed, outside the checkout.

## Motive

The owner answered Q-421 (archived in `docs/working/questions-archive.md`) with [4]: the first multi-author setup to accommodate is contributing to an existing repo with established maintainers. In such a checkout, that repo's `.claude/` settings, hooks, helper commands and MCP servers run in the owner's sessions from the first one, a headless run never asks, and nothing outside Claude Code reads those commands (research doc §4). The research picked B+E by divergent design, Path A, with no owner question.

## Acceptance criteria

1. **Probe first.** Before building, write the host probe the research doc's §5 and "For the dev cycle" name, as one paste: what `--setting-sources user` drops, whether `CLAUDE.md` still loads, whether a subagent in another worktree inherits the flag, what the startup dialog lists, and whether the code-review run still finds a skill it loads with `--add-dir`. Answer what you can from Claude Code's documentation first (cite it). If the build's design rests on a probe answer the documentation does not settle, end `handoff: blocked` with the paste as the question (one copy-pasteable block, `sh -c '…'` with a static body, what to send back), for the cycle to file as the owner's one host step; a re-dispatch resumes from the answer. If the flag leaves a command route on, or a subagent does not inherit it, stop and report that finding instead of falling back to a launch-tree-only refusal (research doc pass 2).
2. Build §5 "The unit" as written: what stays on by default, what the tool reads and prints, what the acknowledgement covers (allowlisted commands and `env` keys; anything unmodelled keeps settings off), where it runs, how it fails closed (H2), and the tests §5 lists (H3, hermetic, with PATH shims for `claude`, `git`, `npm`, `python3`).
3. **Headless calls.** Route the four direct `claude -p` calls (`scripts/self-improvement.sh` near lines 875, 933, 1923 and `scripts/lib/si-morning-summary.sh` near 870) through `claude_headless_flags()`, in their own commit, so that a later retirement of the self-improvement loop (open owner question Q-423) can drop that commit or its files without touching the rest. Add the test that every `claude -p` under `scripts/` takes its flags from the helper.
4. **Size (S8).** At most 25 added lines in `devcontainer-config/cc-isolated.sh` and 5 in `devcontainer-config/install.sh`; everything else lives in the new host tool, itself under 400 lines.
5. Enforcement files: commits touching `cc-isolated.sh` or `install.sh` carry `Live-verified:`, and the new host tool `Host-tool-tested:`, as `hooks/live-verify-gate.sh` requires; the research doc for this build has a bypass pre-mortem listing the bypass families (`CLAUDE.md`). Where the trailer needs a host run, the probe paste (criterion 1) or one more paste in the blocked marker is the verification: at most one paste per verification (S10).
6. Add the new host tool to GATE_CODE in `scripts/lib/dev-cycle-read.sh` if it gates (H1's success line), and say why or why not in the research doc.
7. Doc change: a section in `guides/cc-isolated-usage.md` saying what the check prints, how to acknowledge a repository, what turns settings off again, and the residual risks §5 states.
8. Do not include the review skills' diff flags (roadmap Idea "Multi-author follow-ups" unit 5); research doc §6 keeps it separate.
- In the change that merges this work, change this brief's status line from open to done.

Branch: feat/first-open-check

Policy: review
Dispatched: 4
Paths: devcontainer-config/cc-first-open.sh devcontainer-config/cc-isolated.sh devcontainer-config/install.sh scripts/self-improvement.sh scripts/lib/si-morning-summary.sh scripts/lib/dev-cycle-read.sh hooks/live-verify-gate.sh guides/cc-isolated-usage.md test/

## Out of scope

- The review skills' diff flags (unit 5).
- Inspecting fetched plugins, or anything §5 lists as a residual risk.
- Editing `docs/roadmap.md`, the questions files, `docs/working/watching.md` or `docs/working/idea-log.md`: the dev cycle owns those.

Asked: Q-427@4e2e42b7ee6cf7fca795c28f6433f4650ef660e8, Q-435@facc8648a42ddec4e482e26aa4836ceb00bd84ee
Applied: Q-427=redispatch, Q-435=drop
