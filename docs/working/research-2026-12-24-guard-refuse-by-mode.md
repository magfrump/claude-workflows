# Research: the write guard refuses where its question can be lost

- **Goal**: The write guard refuses, in place of asking, in any permission mode where its question is not expected to stop the write, and the texts that say a hook's "ask" overrides a deny rule are corrected.
- **Problem framing**: A hook's "ask" is a request that some modes drop, so the guard must know the mode before it relies on one. Considered and discarded: "the guard misses files below `.claude/`" (it answered "ask" for every write in question that landed).
- **Project state**: this branch delivers the guard change, its tests and its guide text · builds option 3 of the study merged at f41a7d8f · not blocked (cite: docs/working/research-2026-12-24-guard-ask-by-mode.md)
- **Task status**: complete

## Summary

1. The guard asks in `default`, `acceptEdits`, `dontAsk`, `plan` and `auto`, one constant (`ASK_MODES`). In any other mode, or when the call names none, the same write is refused.
2. **In the five modes nothing changed.** 76,189 recorded calls went through the old and the new guard in each of the five: 380,945 answers, all the same to the byte, reasons included.
3. **In real Claude Code 2.1.358 the lost writes are gone.** In `bypassPermissions` the old guard's ask let a project skill and an installed skill be written, by Write, Edit and Bash. With the new guard none landed, and the ordinary file still did.
4. **New fact, which the study could not reach:** a subagent under an `auto` or `plan` parent does send that mode to the hook, so the rule "a missing mode is refused" does not refuse subagents there.
5. Whether the question reaches the owner in `auto` is still open (Q-538, the owner's terminal check). This change does not depend on it.

## What exists

- `hooks/guard-trusted-writes.py`: `main` sorts a call into hard, soft or none, and sends a soft one to `soft_gate`, the only place that asks. [observed]
- `permission_mode` is in the hook's input in all six modes, for the main conversation and for subagents. [observed]
- `--permission-mode manual`, the command line's name for the normal mode, reaches the hook as `default`. [observed]

## What was decided

No choice here had three or more open options: the study chose between five (its section 4). One line each for the rest:

- **Where the refusal sits:** in `soft_gate`, after the own-scratch pass, so what counts as soft and the hard rules stay as they are.
- **One Bash text, with slots.** A subagent's refusal and the new one share the advice on splitting reads from writes. Only the cause, the last sentences and one verb differ, so a second copy would drift.
- **The refusal of a Bash write to a hard file** told everyone to use Edit or Write for a project's own files. The study's criterion 5 says that advice goes in a mode off the list. It is kept there with a condition ("only if this session fetched no web content", and what to do if the tool refuses), because in a session that fetched nothing it is still the right way, and the guard does not read the web mark before a hard decision.
- **The refusal lists no fetched addresses**, as the subagent's refusal does not: its reader is a model.
- **The tests' payloads now name a mode** (`default`), since a call without one is refused.

## Checks

The output of both is in `runs/guard-refuse-by-mode-2026-12-24/`, made with the guard as merged. The replay compares the guards' whole output, so a changed reason would count as a difference.

**Replay.** Every Bash, Write, Edit and MultiEdit call in this project's transcripts, with its session marked as having fetched a page, its subagent flag as recorded, and the working folder `/` for both guards.

| | Old answer | In the five modes | In `bypassPermissions`, or with no mode |
|---|---|---|---|
| Shell commands (71,053) | 24 ask, 820 deny, 70,209 none | the same | the 24 are refused; the rest decide the same, and the 820 refusals gain one clause |
| File writes (5,136) | 162 ask, 4,974 none | the same | the 162 are refused, the rest the same |

**Live check.** The study's probe method: the real program, a fake API on this machine, a temp home and project for each session, and the file compared before and after.

| Session | Result |
|---|---|
| Old guard, `bypassPermissions` | project and installed skill: asked, **written**, by all three tools |
| New guard, `bypassPermissions` | root files, skills, agent, settings, repository skill: refused, not written. An ordinary file: written. Bash on the repository skill by a relative path: no answer, written (a gap the study lists) |
| New guard, `default`, `acceptEdits` | asked, and a prompt came |
| New guard, `dontAsk` | root file: a prompt. Skill: refused by the mode |
| New guard, `plan`, `auto` | root file: a prompt. Skill: stopped, because no classifier can be reached here |
| Subagent's Write under `auto`, `plan`, `acceptEdits` | the hook got the parent's mode and asked; not written |
| Subagent's Write under `bypassPermissions` | refused, not written |
| Two sessions, one switched from `bypassPermissions` to `acceptEdits` before its first call, one the other way | the guard asked in the first and refused in the second |
| Parent started in `default` and switched to `auto` or `plan` once its subagent had started | the subagent's calls carried the new mode |

In `auto` and `plan` the launch of a subagent also needs the classifier. A second hook that allows the launch got past that; the writes were then judged as usual.

**Tests.** `test/hooks/guard-ask-modes.bats` is new. Eight of its eleven cases fail on the old guard. The three that pass there cover what must not change: the five modes, calls that get no answer, and the hard rules.

## Invariants

- Hard files are decided before any soft answer, and their decisions do not read the mode or the web mark. The mode adds one clause to the text of the hard Bash refusal. [observed: `main`]
- A call the guard has no opinion on ends with no output. [observed]
- Any value of the mode that is not one of the five names, of any type, is refused and never raises. [observed: test]

## Prior art

- The refusal of a subagent's shell command (`docs/working/research-2026-12-23-loops-stuck-on-approval.md`): same place in the code, same need for a way forward in the text.

## Gotchas

- Failure-pattern grep: FP-185, FP-203, FP-214, FP-219 (see Prior failures)
- A hand-made hook payload without `permission_mode` is now refused where it was asked about. The check in `guides/bare-host-hook-wiring.md` names a mode for that reason. So must anyone who repeats watch Q-535's check (below).

### Prior failures

- FP-214 and FP-203: the guard failed and the write went ahead. The same shape: a gate that is present and stops nothing.
- FP-219: a question nobody could see. Why a refusal needs a way forward in its text.
- FP-185: a rule on a folder's name caught whole worktrees. Why this change keys on the mode alone.

## For the dev cycle

**After the release,** in the sandbox, with a session's web mark set in a temp `CC_WEB_TAINT_DIR`, feed the image's guard a Write of a project's `AGENTS.md`: with `"permission_mode":"bypassPermissions"` it answers "deny", with `"auto"` "ask", and without the field "deny".

**Watch Q-535** (does the scratch-file pass work after the release?) feeds the guard a similar call and expects "ask" for a file outside scratch. That holds only if the call names a listed mode; without one the new guard says "deny", which is not a fault.

**It was a mistake if:**
- a refusal that says "a question to the owner is not known to work" shows up in a session that runs in one of the five modes (a Claude Code release renamed a mode, and `ASK_MODES` needs the new name; or it stopped sending the mode, and the guard needs another way to learn it; until then every such write is refused);
- it refuses an ordinary file, or a file in the session's own scratch folder;
- the owner works in `bypassPermissions` and wants the prompts for root instruction files back. They did work there, and this change ends them.

**If Q-538 shows the question is lost in `auto`:** take `auto` and `plan` out of `ASK_MODES`. No other code changes, and the four older test files still pass. These follow by hand: the header's "Modes" part; the lists `ASKING` and `REFUSING` in `guard-ask-modes.bats`; `guides/bare-host-hook-wiring.md`, which lists the modes; and `README.md`, `guides/cc-isolated-usage.md` and `guides/sandbox-tool-map.md`, which name `bypassPermissions` as the mode where the guard refuses.

**Work this leaves:** four guard test files now carry their own copy of the same helpers, and one new input field cost edits in the three older ones and in `web-taint-mark.bats`. The review suggests a shared helper as its own small unit, before a fifth file (tech-debt review, TD5).

**Text left alone:** the comment in `hooks/wiring.json` on issue #39344 is right and names versions up to 2.1.354. The study says to extend it when that file is next edited. The dated records in `docs/decisions/` are as they were.

## Files read

Last verified: 2026-12-24
hooks/guard-trusted-writes.py
hooks/wiring.json
hooks/live-verify-gate.sh
test/hooks/guard-trusted-writes.bats
test/hooks/guard-subagent-deny.bats
test/hooks/guard-scratch-pass.bats
test/hooks/web-taint-mark.bats
test/link-claude-home-wiring.bats
guides/bare-host-hook-wiring.md
guides/sandbox-tool-map.md
guides/cc-isolated-usage.md
README.md
docs/constraints.md
docs/failure-patterns.md
docs/working/watching.md
docs/working/research-2026-12-24-guard-ask-by-mode.md
docs/working/research-2026-12-24-guard-pass-scratch-files.md
