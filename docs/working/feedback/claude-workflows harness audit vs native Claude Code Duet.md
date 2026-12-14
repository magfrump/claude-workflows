# claude-workflows harness audit vs native Claude Code / Duet

Dec 14, 2026 · @Mitchell Owen

## Summary

Most of the repo by weight stays: the cc-isolated boundary, the exit scan and cc-push, and the build-loop gate exist because the native features say outright that they are not security boundaries. The real wins are one new security gap, two security simplifications, and a routing layer that native features now cover. Audited at repo HEAD 97d22f96 (2026-12-10) against Claude Code v2.1.346 (2026-12-11).

1. **Close the mod gap (security, add something).** Since v2.1.287 (2026-10-01) mods are on by default. Without managed settings or a Team/Enterprise login, a user-installed mod can approve calls that your `permissions.deny` rules and PreToolUse hooks refuse, and it runs unsandboxed ([permissions: precedence](https://code.claude.com/docs/en/permissions.md#precedence-among-rules-hooks-and-mods)). cc-isolated has no `/etc/claude-code/` (research 2026-11-12, F-009 section), and `guard-trusted-writes.py` does not gate `~/.claude/plugins/`. Bake a root-owned managed settings file with `allowManagedModsOnly`; its presence also loads the built-in `cc-plugin-sec-default` guard. The Q-125 managed-settings plumbing does this without the sandbox. Confidence the gap applies to you: 75%. Confidence a prompt-injected session can actually plant a mod without a prompt: 50%, so probe it once.
2. **Retire `auto-approve-allowed-commands.sh` (917 lines).** Its header gives the reason it exists: "Claude Code's prefix matching doesn't handle pipes". Native matching now splits `&&`, `||`, `;`, `|`, newlines and checks deny/ask rules inside `$( )`, subshells and loops ([permissions: compound commands](https://code.claude.com/docs/en/permissions.md#compound-commands)). Run its bats corpus against native matching first; keep it only for any shape native approves that you refuse. 75%.
3. **Simplify `guard-trusted-writes.py` (614 lines).** Its central rule, never return `ask` on a HARD path because a hook `ask` overrides deny (issue #39344), is obsolete: the docs now say deny and ask rules hold whatever a hook returns. `permissions.blockWritesOutsideWorkingDirectories` (v2.1.314) natively refuses file-tool writes to `~/.claude/**` and to settings files anywhere. That leaves the guard's Bash tier and its taint-gated SOFT tier. 70%.
4. **Keep no sandbox in cc-isolated.** Log row 88's revisit trigger has not fired. v2.1.323 (2026-11-12) made `git worktree add` and commits in foreign worktrees fail read-only inside the sandbox. v2.1.346's `sandbox.allowNewRepositories` is macOS-only. Watch for a Linux equivalent. 85%.
5. **Benchmark native `/code-review` against your pipeline before replacing anything.** Native now has effort levels, `--fix`, `--comment` and `REVIEW.md`. You already own the comparison infrastructure (the review-canon / CRB arms). `lite-review.py` is the likeliest to fall to `claude -p "/code-review low"`. 60%.
6. **Collapse the routing layer.** Eight 22-line router skills, the 12-row decision tree in the global CLAUDE.md and two `UserPromptSubmit` routing-reminder hooks exist because earlier models skipped documented routing. Native skill auto-trigger, `/batch`, plan mode and dynamic workflows now cover most of that. Fold each `workflows/*.md` into its skill directory and drop the routers and reminders. 70%.
7. **Narrow usage logging.** `/usage` (per-skill breakdown), `/skill-doctor`, the `/plugin` Stats tab and the OTel `claude_code.skill_activated` event cover skill counts and never-used skills. The hooks only still earn their keep for workflow-file reads, which disappear if item 6 happens. 65%.
8. **Duet can take the owner-facing half of the questions doc.** Duet tasks with one-tap options are the same shape as a `Q-NNN` entry with an options table. A Duet routine could read `docs/working/questions.md` from main and post cards; answers stay host-side commits. 45%, and it trades in some injection exposure (below).

Pushback on the framing: "native covers it" is the wrong test for about two thirds of the code here. Native sandboxing, permission rules and the reference devcontainer each disclaim being a boundary, and your threat model needs one. Also, the brief and your memory notes still list a self-improvement loop with PreToolUse telemetry: it was removed on 2026-12-06 (log row 93), so there is nothing to audit there.

## Security-relevant components

Each of these touches the injection boundary. For each one: what a native replacement would give up, and what to do.

- **cc-isolated container** (`init-firewall.sh`, `cc-sni-proxy.py`, dnsmasq, egress profiles, root-owned `/opt` payload, per-project `~/.claude` volume). Nearest native piece: the Bash sandbox plus the reference devcontainer. Replacing it loses port-scoped egress, SNI-level host allowlisting that covers every process (native sandbox network rules cover Bash only, and Read/Write/WebFetch run outside the sandbox), and a root-owned config the agent cannot rewrite. The [sandboxing docs](https://code.claude.com/docs/en/sandboxing.md) say the sandbox "isn't a security boundary". **Keep.** 95%.
- **Host-side tools** (`cc-push`, `cc-exit-scan`, `cc-gitdir`, `cc-verify`). No native equivalent: nothing native treats the container's `.git` as hostile when the host reads it back. Replacing them would let a poisoned hook, `core.fsmonitor`, filter driver or rewritten ref run on the host the first time you run git there. **Keep.** 95%.
- **`cc-first-open.sh`** (not wired yet). It drops untrusted project config with `--setting-sources user`. Native has the workspace trust prompt, which a project's own `.claude/settings.json` and hooks can get past once you accept it. **Keep, and wire it.** 80%.
- **`guard-trusted-writes.py`.** Split it by tier. The file-tool HARD tier can move to `permissions.blockWritesOutsideWorkingDirectories` plus your existing `Edit(...)` deny rules ([settings reference](https://code.claude.com/docs/en/settings.md)). Doing that loses nothing in file-tool coverage, but note that the setting also removes `EnterWorktree`, which is already broken in cc-isolated anyway. The Bash HARD tier and the SOFT tier (skills, agents, commands, memory, project `.claude` when the session is web-tainted) have no native equivalent: native rules cannot condition on taint, and `Bash` writes are not covered by the block-writes setting. **Merge.** 70%. Separately, add `~/.claude/plugins/**` to the HARD tier, or deny it, whatever you decide on mods.
- **`web-taint-mark.py`.** Auto mode's server-side probe ([auto mode docs](https://code.claude.com/docs/en/permission-modes.md)) classifies actions, but it does not record that a session read the web and tighten later writes. Taint is the input to the SOFT tier. **Keep.** 85%.
- **`claude-config-audit.sh` / `claude_config_audit.py`.** No native injection scan of CLAUDE.md, skills, agents or memory edits. Turn on `--include-plugins` in the hook; it is off by default, and plugin and mod directories are now an instruction surface too. **Keep, extend.** 80%.
- **deny rules in `hooks/wiring.json`.** These are native already, and the obsolete part is the comments: they say a hook `ask` overrides `permissions.deny` (issue #39344). The current [permissions doc](https://code.claude.com/docs/en/permissions.md) says deny and ask rules hold whatever a hook returns. **Keep the rules, fix the comments and the guard's no-ask invariant.** 80%.
- **Managed settings (missing).** Without them, the built-in `cc-plugin-sec-default` guard does not load and mods outrank your deny rules and hooks ([mods overview](https://code.claude.com/docs/en/mods.md)). Adding a root-owned `/etc/claude-code/managed-settings.json` with `allowManagedModsOnly: true` costs nothing you rely on, unless you use mods inside the container. If the container signs in through a Team or Enterprise login, the guard already loads and the gap is smaller, so check how it authenticates first. **Add.** 75%.
- **`live-verify-gate.sh` and the `Live-verified:` trailer.** No native equivalent; `/code-review` and CI do not prove an enforcement change was exercised for real. **Keep.** 85%.
- **`build-loop.sh` gate for self-merge.** Native PR auto-fix and `/goal` will push, but none of them gates merge on your rubric. Replacing it loses the only check between an autonomous loop and main. **Keep.** 90%.
- **`confine-tests.sh` and the hermeticity lint.** These keep tests from reaching the network. The native sandbox could do part of this, but you run without it (row 88). **Keep.** 85%.
- **`cross-model-review.py`, `dd-cross-model-sweep.py`.** These send repo content to OpenRouter, so they widen exposure rather than narrow it, and they need `OPENROUTER_API_KEY` in the container. No native equivalent for cross-vendor review. **Keep**, but confirm the key stays opt-in per project. 70%.
- **`auto-approve-allowed-commands.sh`.** Security-adjacent only: it can only allow, never deny (Q-092). Retiring it after the differential test loses nothing on the deny side. If native approves a shape that the hook refuses, add a deny or ask rule for that shape rather than keeping 917 lines. 75%.
- **A Duet routine reading `questions.md`.** If you take summary item 8, the routine reads repo text written by sessions that may have read the web. Duet treats fetched text as data, but this still moves untrusted text onto your phone and into tasks. Keep answers host-side so nothing flows back unreviewed. 60%.

## Component table

One row per component or tight group. Verdict chips are editable if you disagree. Confidence is how sure I am the verdict is right for your setup (cc-isolated, no sandbox), not how sure the native feature exists. Links are to current docs; changelog versions are from the [Claude Code changelog](https://github.com/anthropics/claude-code/blob/main/CHANGELOG.md).

### Container and host boundary

| Component | Verdict | Native equivalent | Conf. | Source |
| --- | --- | --- | --- | --- |
| cc-isolated: `init-firewall.sh`, SNI proxy, dnsmasq, egress profiles | Keep | Bash sandbox network rules and the reference devcontainer; both cover less and disclaim being a boundary | 95% | [sandboxing](https://code.claude.com/docs/en/sandboxing.md), [devcontainer](https://code.claude.com/docs/en/devcontainer.md) |
| `cc-push`, `cc-exit-scan`, `cc-gitdir`, `cc-verify` | Keep | None | 95% | none |
| `cc-first-open.sh` (unwired) | Keep | Workspace trust prompt; weaker once accepted | 80% | [settings](https://code.claude.com/docs/en/settings.md) |
| `install.sh` copy-install with review diff, `hooks/wiring.json` merge | Keep | Plugin install with scopes; no review diff, and plugins are now a code path you want to restrict | 65% | [install plugins](https://code.claude.com/docs/en/plugins/install.md) |
| `link-claude-home.sh` | Merge | Ship skills, agents and hooks as one local plugin; needs the plugin dir added to the guard and the config audit | 50% | [create plugins](https://code.claude.com/docs/en/plugins/create.md) |

### Hooks

| Component | Verdict | Native equivalent | Conf. | Source |
| --- | --- | --- | --- | --- |
| `guard-trusted-writes.py` | Merge | Partial: `blockWritesOutsideWorkingDirectories` (v2.1.314) and `Edit()` deny rules for the file-tool HARD tier; no native Bash or taint tier; the Bash and taint tiers stay | 70% | [settings](https://code.claude.com/docs/en/settings.md), [permissions](https://code.claude.com/docs/en/permissions.md) |
| `web-taint-mark.py` | Keep | None; auto mode classifies actions but keeps no taint state | 85% | [permission modes](https://code.claude.com/docs/en/permission-modes.md) |
| `auto-approve-allowed-commands.sh` | Replace | Native compound-command splitting with rules applied per subcommand | 75% | [permissions: compound commands](https://code.claude.com/docs/en/permissions.md) |
| `claude-config-audit.sh` + `claude_config_audit.py` | Keep | None; turn on `--include-plugins` | 80% | none |
| `batch-feedback-routing-reminder.sh`, `dd-routing-reminder.sh` | Replace | Skill auto-trigger from descriptions, `/batch` | 70% | [skills](https://code.claude.com/docs/en/skills.md) |
| `log-usage.sh`, `log-usage-post.sh`, `skill-usage-report.sh` | Merge | `/usage`, `/skill-doctor` (v2.1.252), OTel `claude_code.skill_activated` | 65% | [commands](https://code.claude.com/docs/en/commands.md), [monitoring](https://code.claude.com/docs/en/monitoring-usage.md) |
| `live-verify-gate.sh` | Keep | None | 85% | none |
| `permissions.deny` rules in `wiring.json` | Keep | Already native; fix the #39344 comments, which no longer hold | 80% | [permissions](https://code.claude.com/docs/en/permissions.md) |

### Skills, workflows and global instructions

| Component | Verdict | Native equivalent | Conf. | Source |
| --- | --- | --- | --- | --- |
| 8 router skills (`branch-strategy`, `codebase-onboarding`, `parallel-worktrees`, `pr-prep`, `research-plan-implement`, `spike`, `task-decomposition`, `user-testing-workflow`) | Replace | Fold each `workflows/*.md` into its skill directory; native skills load supporting files on demand | 70% | [skills](https://code.claude.com/docs/en/skills.md) |
| Global CLAUDE.md decision tree and routing tables | Replace | Skill descriptions, plan mode, dynamic workflows | 65% | [agents](https://code.claude.com/docs/en/agents.md), [common workflows](https://code.claude.com/docs/en/common-workflows.md) |
| `research-plan-implement` | Merge | Plan mode for the plan step; keep your research doc format | 60% | [common workflows](https://code.claude.com/docs/en/common-workflows.md) |
| `task-decomposition` | Merge | `/batch` planning and dynamic workflows | 55% | [commands](https://code.claude.com/docs/en/commands.md), [agents](https://code.claude.com/docs/en/agents.md) |
| `parallel-worktrees` and the `.worktrees/` fallback | Merge | `/batch` and subagent `isolation: worktree`; still refused in cc-isolated with the F-009 `.git` entry error, so the fallback stays until that is fixed | 70% | [worktrees](https://code.claude.com/docs/en/worktrees.md) |
| `dev-cycle` skill and `dev-cycle.sh` | Keep | `/goal`, `/loop`, PR auto-fix cover pieces, not the gated outer loop | 65% | [goal](https://code.claude.com/docs/en/goal.md), [scheduled tasks](https://code.claude.com/docs/en/scheduled-tasks.md) |
| `build-loop.sh` (handoff and self-merge gate) | Keep | None for a merge gate | 90% | none |
| `code-review` skill (fact-check k=3, critics, rubric) | Merge | `/code-review` with effort levels, `--fix`, `--comment`, `REVIEW.md`; benchmark as a CRB arm before cutting | 55% | [code review](https://code.claude.com/docs/en/code-review.md) |
| `security-reviewer` | Merge | `/security-review`, Claude Security plugin; benchmark first | 55% | [commands](https://code.claude.com/docs/en/commands.md), [Claude Security](https://code.claude.com/docs/en/claude-security.md) |
| `lite-review.py` (headless `claude -p` review) | Replace | `claude -p "/code-review low"` | 60% | [code review](https://code.claude.com/docs/en/code-review.md) |
| Perf, API and architecture reviewers | Keep | `/code-review` checks correctness only; `/simplify` covers quality cleanups | 70% | [commands](https://code.claude.com/docs/en/commands.md) |
| Writing and business critics; matrix, what-if, pre-mortem, design-space skills; `spike` | Keep | None | 85% | none |
| `/active` and `/away` operating modes | Merge | Permission modes and auto mode cover the permission half; the questions-doc behavior stays | 50% | [permission modes](https://code.claude.com/docs/en/permission-modes.md) |

### Scripts and owner-facing surfaces

| Component | Verdict | Native equivalent | Conf. | Source |
| --- | --- | --- | --- | --- |
| `questions.sh` and the questions doc (read side) | Merge | Duet tasks with option cards, fed by a routine that reads `questions.md`; answers stay host commits | 45% | Duet tasks and routines |
| `board.sh` (cross-project board) | Keep | Duet Tasks lists across channels could show it, but it reads host state Duet cannot reach. Keep | 40% | Duet tasks |
| `cross-model-review.py`, `dd-cross-model-sweep.py` | Keep | None for cross-vendor review | 80% | none |
| `confine-tests.sh`, hermeticity lint | Keep | Sandbox network rules, which you do not run | 85% | [sandboxing](https://code.claude.com/docs/en/sandboxing.md) |
| bats suite, `run-tests.sh`, `test-run-report.sh`, `health-check.sh` | Keep | None | 90% | none |
| `harness-feedback.py` | Keep | `/feedback` goes to Anthropic, not to your repo | 60% | none |
| `paper-queue.sh`, `approval-reask-scan.sh`, `canon-instance.py`, `live-verify-trailer-scan.sh`, `d6.sh` | Keep | None | 70% | none |

## Scaffolding for older models (listed, not audited)

These look like workarounds for weaker models rather than for missing features. Each is a candidate to delete and watch for regressions, not a finding.

- **Session hygiene** in the global CLAUDE.md: "one task per session", "degrades after \~1-2 hours". Current context handling and auto-compaction make the time rule stale; keep "one task per session" only if you still see drift.
- **Context packing** guidance.
- **Mechanical commit triggers** (commit after N edits or on named events).
- **The 12-row workflow decision tree and skill routing tables** (see the table above).
- **Tooling-discovery gate** (search for an existing tool before writing one).
- **Arithmetic-eval** instructions.
- **The plugin-shipped skills list**: stale already, since `code-simplifier` is now the built-in `/simplify`.
- **The `gh pr edit` workaround** (use a REST PATCH) and the commit-message `<` workaround. Re-test both against current `gh` and Claude Code before deleting.
- **Debugging defaults** and **sandbox-aware tool preferences** in the global CLAUDE.md. The sandbox half is moot in cc-isolated, which runs no sandbox.

## Method, sources and caveats

- **As of:** repo `magfrump/claude-workflows` at `97d22f96` (2026-12-10, public, read-only shallow clone; nothing changed, no PRs or issues). Claude Code v2.1.346 (2026-12-11). Audit written 2026-12-14.
- **Read in full or in the relevant parts:** README, both CLAUDE.md files, `hooks/wiring.json` and every hook, the devcontainer directory, the script headers, `dev-cycle` and `code-review` SKILL.md, `workflows/parallel-worktrees.md`, `docs/decisions/log.md` (rows 53, 88, 93), the 2026-11-12 sandbox-return research doc, and the questions archive (Q-081, Q-088, Q-092, Q-125, Q-126, Q-130).
- **Native side:** the current docs pages linked in the table, fetched directly: [permissions](https://code.claude.com/docs/en/permissions.md), [settings](https://code.claude.com/docs/en/settings.md), [mods overview](https://code.claude.com/docs/en/plugins/mods/overview.md), [sandboxing](https://code.claude.com/docs/en/sandboxing.md), [commands](https://code.claude.com/docs/en/commands.md), and the [changelog](https://github.com/anthropics/claude-code/blob/main/CHANGELOG.md), with release dates from npm.
- **Not checked:** I could not run anything inside cc-isolated, so every claim about how the container behaves comes from your own research docs and decisions log, not a live test. That matters most for the mod gap (does the container sign in through a Team or Enterprise login, which would load the built-in guard) and for F-009 (I found no changelog entry fixing it, which is weaker than confirming it still fails).
- **Not benchmarked:** the code-review and security-review rows are judgments from docs and your skill text, not measured. Your CRB arms are the right instrument.
- **Duet rows** rest on how Duet tasks and routines work today, not on any doc page I can link; treat them as proposals.
- **Out of scope:** the self-improvement loop named in older notes was removed on 2026-12-06 (log row 93), so it is not in the table.
