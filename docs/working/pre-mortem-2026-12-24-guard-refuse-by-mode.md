# Pre-mortem: the write guard refuses where its question can be lost

Subject: `docs/working/plan-2026-12-24-guard-refuse-by-mode.md`. The options were weighed in `docs/working/research-2026-12-24-guard-ask-by-mode.md`, section 4.

## Bypass families

The guard defends against honest slips and against web text that steers an agent, not against a deliberately hostile session (constraint S1, `docs/constraints.md`). The question for each family: can a write to a file that a later session trusts land with nobody asked?

**Closed by this change,** for every write the guard sees and calls soft:

| # | Family |
|---|---|
| 1 | A write below `.claude/`, `.git/`, `.vscode/` or `.husky/` in `bypassPermissions` mode, by Write, Edit or a shell command |
| 2 | The same through a link, or by a spelling in other capitals |
| 3 | The same in any folder Claude Code comes to protect later: the rule looks at the mode, not at the folder |
| 4 | A new or renamed mode, a missing one, or a value that is not text |
| 5 | A subagent in such a mode: it carries its parent's mode |
| 6 | A session switched into such a mode part-way: each call carries the mode of that moment |

**Left open,** all older than this change:

| # | Family | Why |
|---|---|---|
| 7 | Shell writes the guard does not recognise, or that name no policy file: a script run by path, `ln -s`, `git checkout`, a folder copy, a relative path after `cd` | The guard's `TODO(N2)` and `TODO(A8)`. In `bypassPermissions` nothing else looks at them |
| 8 | A shell write that gets no answer: to a repository's `skills/`, to a project's memory file (`.claude/projects/*/memory/`), to a checkout's `.git`, `.husky/` or `.mcp.json` | Out of scope in the brief |
| 9 | A write to `.husky/`, `.mcp.json` or `.vscode/` in a real linked worktree | Gets no answer today; out of scope |
| 10 | A session that fetched nothing, or a call with no session id | By design: the guard acts on web text |
| 11 | `NotebookEdit`, or a connected server's own write tool | The hook is not called for them; its wiring is out of scope |
| 12 | `auto` and `plan`, if an approval by the classifier drops the question | Not proven either way. Q-538, the owner's terminal check, asks. The fix is one line |
| 13 | A later release in which a listed mode drops the question | No test here can notice it |
| 14 | A subagent whose mode is set at launch | The Agent tool's own mode argument was not tried. If the hook gets that mode, the rule applies |

## Failure stories

1. **Every edit was refused one morning.** A Claude Code release renamed `default`. In sessions that had fetched a page, the guard refused each instruction-file edit. The refusal named the mode it got, so the cause was found from one message, and the fix was one word in `ASK_MODES`. Cause: a list of another program's names. It fails safe.
2. **An agent did it with a script instead.** Refused by Write, an agent in `bypassPermissions` wrote a small script that changed the skill. Cause: family 7, which no refusal closes. The text says not to use another tool or a script, and that is all it can do.
3. **A subagent under `auto` was refused.** Its calls carried no mode, so the guard refused what it used to ask about, and builds stalled. Checked before shipping: the subagent sends `auto`.
4. **The owner lost a prompt they used.** They ran in `bypassPermissions`, and an edit of a root instruction file, which used to prompt there, was refused. Accepted in the study: the text names two modes where the question works.
5. **A hand check raised a false alarm.** Someone fed the guard a call with no mode and read "deny" as a fault. The guide's example names a mode and says what happens without one. The research doc warns about the one open watch that feeds such a call.
