# Research: the write guard passes this session's scratch files

- **Goal**: After a web fetch, the write guard no longer asks about a file that Write or Edit puts in the session's scratch folder or its own job's `tmp` folder, and asks everywhere else as before.
- **Problem framing**: The guard judges a file by its name, and a scratch file with a policy-like name or place is not a policy file. Considered and discarded: "the guard's name rules are too broad" (they are right for a repository; what is wrong is applying them in a folder nothing trusts).
- **Project state**: this branch delivers the guard change, its tests and its guide text · carries out Q-515 [1] (the owner's answer: pass scratch files) · not blocked (cite: docs/working/briefs/2026-12-24-guard-pass-scratch-files.md)
- **Task status**: complete

## Summary

1. **Both folders can be worked out from what Claude Code gives the hook**, so the case the brief allowed for, passing any job's `tmp` folder, was not needed. Only this session's scratchpad and this session's own job pass.
2. **All 37 recorded file stops now pass, and nothing outside the two folders changed.** Of 4,859 recorded file writes, 120 go from "ask" to no opinion, all in the two folders. No shell command's answer changed.
3. **If a Claude Code release moves the folders, the asks come back.** Nothing opens up.
4. **Found on the way, not changed here:** on Claude Code 2.1.358 the guard's ask does not stop a Write below a `.claude/` folder in `bypassPermissions` mode. See "For the dev cycle".

## What exists

- `hooks/guard-trusted-writes.py`: `classify_path` sorts a path into hard, soft or none; `main` sends a soft one to `soft_gate`, which asks when the session's web marker exists or cannot be read. [observed]
- The soft rule matches names (`CLAUDE.md`, `*.mdc`, a `skills/` folder) and any folder called `.claude`, so everything under `~/.claude/jobs/` is soft. [observed]
- `_is_soft_path` already exempts files in worktrees under `.claude/`, checked as written and resolved. This change follows that pattern. [observed]

### What the hook is given

Measured with the real Claude Code 2.1.358, a fake API on 127.0.0.1, a fresh home and a fake key, with a hook that saved its input and environment. [observed]

| Fact | Evidence |
|---|---|
| A subagent's hook call carries the parent's `session_id` | One foreground subagent |
| The scratchpad is `/tmp/claude-<uid>/s/<N>/scratchpad`; N is the first 8 bytes of sha256 of the session id, modulo 10^12, 12 digits | Worked out from 3 live sessions, then checked against every scratchpad path Claude Code recorded in this project's transcripts since 2.1.336: about 1,650 records match; those of 1 session do not (a resumed background session, whose folder carries another session's number; if its hooks got its own id, it would keep its ask) |
| Up to 2.1.335 it was `/tmp/claude-<uid>/<project>/<session id>/scratchpad` | About 1,250 records. The 2.1.358 program still names both forms |
| `CLAUDE_CODE_TMPDIR` replaces `/tmp`, and reaches the hook | One background session. Its other temp folder moved; that the scratchpad moves with it is inferred |
| A background session's hooks get `CLAUDE_JOB_DIR`, its own job folder | A real `claude --bg` session with nothing set by hand |
| The hook is not told the scratchpad path directly | No such field or variable in the saved input |

An agent's tool call can set none of these: they come from the Claude Code process, not from the call.

## Invariants

- Hard paths are decided before the new check, which runs only on a soft one. [observed: the call is in the `tier == "soft"` branch]
- A path outside the two folders gets the same answer as before. [observed: replay and tests]
- Bash does not reach the new code. [observed: `main` returns from its Bash branch first]
- Anything unreadable keeps the ask (constraint H2: a gate fails closed). [observed: tests]

## Design choices

### How the guard knows the two folders (divergent design)

Constraints used. Hard: H1 (a gate's logic does not come from what a session can write), H2 (fail closed), H3 (testable in the sandbox). The brief's own: the folders must not come from the tool call. Soft: S1 (proportionate), S3 (one mechanism), S8 (small).

| # | Option | Passes the hard lines? | For and against |
|---|---|---|---|
| **1** | **Work the scratchpad out from the session id, and take the job from `CLAUDE_JOB_DIR`** | Yes | Narrowest. Copies Claude Code's folder rule, so a release can break it; it then asks |
| 2 | Match the folder's shape: any session's scratchpad, any job's `tmp` | Yes | Simple, and lasts across releases. Lets one session write another's scripts. The brief's fallback |
| 3 | Read the scratchpad path from the session's transcript | No (H1) | Exact, but a shell command can write the transcript, and it can be many MB per call |
| 4 | Read `jobs/<id>/state.json` for the session id | No (H1) | A shell command can write that file, and 6 of the 10 job folders here have none |
| 5 | A session-start hook that records the folder | No (H1) | The record would be a file the session can write, and that hook is not told the path either |
| 6 | Wait for Claude Code to hand the path to hooks | Yes | Nothing to maintain, and no fix now |

**Path A, option 1 dominates.** Option 2 is wider for no recorded stop: every one of the 37 was in the session's own folder. It would win if the folder rule changed often. It has changed once in the records here, at 2.1.336.

### One-line choices

- Both layouts are accepted: five of the versions in these records use the old one, and it costs one line. `<project>` is read from the transcript's folder name, not from the path being judged.
- A path with `..`, or a relative one, keeps its ask; Claude Code folds `..` before the hook sees it, so this costs nothing.
- An existing file with a second hard link keeps its ask, since the other name may be a skill.
- `.git` that is anything but a real folder keeps the ask, a link included. The brief names only the regular file; a link cannot be judged.
- The search for `.git` stops at the scratch folder. A scratch folder placed inside a repository with `CLAUDE_CODE_TMPDIR` is not treated as part of it.
- The check sits in the guard's main path, not in `classify_path`, because it needs the session.

## Checks

- **Tests:** `test/hooks/guard-scratch-pass.bats`, 24 cases. On the old guard the 7 "passes" cases and the pass half of the worktree case fail; the 16 others pin what must not change. The names in both folders, another session's folder and the job's `state.json` are tried with Write, Edit and MultiEdit, from the main conversation and from a subagent; the other paths with a Write from the main conversation.
- **Replay** of every recorded call in this project's transcripts through the old and new guard, each session marked as having fetched a page. The job folder was supplied for the two sessions whose transcripts name it. [observed]

| Recorded calls | Same answer | Changed |
|---|---|---|
| 4,859 file writes | 4,739 (4,631 no opinion, 108 ask) | 120, ask to no opinion: 54 in the job's `tmp`, 66 in the session's scratchpad |
| of these, the 37 real stops | 0 | 37 (31 and 6) |
| 58,560 distinct shell commands | all, by the guard's own classifier | 0 |
| of these, the 268 it asks about | all, run through the whole hook as main conversation and as subagent | 0 |

  What the replay misses: many old scratch folders are gone, so a link or worktree that once stood there is not seen.
- **Real Claude Code 2.1.358** (fake API, `acceptEdits` mode, marked session). With the old guard, writes to the session's own scratchpad were refused by the hook. With the new one the hook no longer refuses them (in this mode Claude Code itself then did, as outside the working folder), and another session's scratchpad and a project's `CLAUDE.md` still are. In `bypassPermissions` mode the scratchpad writes are stopped with the old guard and land with the new. For the job folder neither mode shows anything: in `acceptEdits` Claude Code's own check on `.claude` paths refuses it first, and in `bypassPermissions` it is written with either guard. The job folder rests on the tests, the replay and the background-session measurement.

## Prior art

- The worktree exemption in the same file (`_verified_worktree`, `_is_soft_path`).
- `docs/working/research-2026-12-23-auto-approve-widening.md`, section 3, option G2: the design this carries out.

## Gotchas

- Failure-pattern grep: FP-034, FP-185, FP-193, FP-214 (see Prior failures)
- The guard refuses a shell command that writes and names a `.claude` settings path, so probes here were written with the Write tool.

### Prior failures

- FP-185 (the ask fired on whole worktrees because of a path segment): the same cause as here, a broad name rule in a place it does not fit.
- FP-193 and FP-034 (a check followed a link, or a link was swapped in): why the path is judged both as written and resolved. A link swapped in between the check and the write is not caught, as everywhere in this guard.
- FP-214 (an uncaught error let a write through): every error in the new check means "ask".

## For the dev cycle

**After the release, check that it works.** In a session that has fetched a page, have an agent Write a file named `AGENTS.md` in its scratchpad: no prompt from the guard. Then have it Write `AGENTS.md` in a throwaway folder outside scratch: the guard still asks. Over a week, count the guard's asks by path, as in "Repeating the count" of `docs/working/research-2026-12-23-auto-approve-widening.md`. Expected: none in the session's own scratchpad or job folder, unless the file is in a worktree there.

**What would show it was a mistake:**
- A policy file that reached a repository or the config folder by a folder copy out of scratch. Before this change the Write into scratch asked; now no step does (pre-mortem, family 11).
- A session that loaded instructions or settings an agent had planted in a scratch folder.
- A change that reached main from a full clone in scratch and was not noticed in review. The guard does not catch a full clone.
- Asks on plain scratch paths again after a Claude Code update: the folder rule moved, and `_scratch_roots` needs the new one.

**Possible new item: on Claude Code 2.1.358 the guard's ask does not always hold below a `.claude/` folder.** In a headless `bypassPermissions` run with the old guard, the hook answered "ask", yet Writes to an installed skill, a project's `.claude/settings.json` and a job's `tmp` folder went through. The same ask on a `CLAUDE.md` in the project did stop the write. In `acceptEdits`, `default` and `dontAsk` all of them were stopped. In `auto` mode the refusals below `.claude/` were recorded as the classifier's, not the hook's; the classifier was not reachable from the probe, so whether the ask still prompts there is not known. The earlier finding that a hook's ask prompts in every mode (2.1.357; `docs/working/research-2026-12-23-auto-approve-widening.md`, the table of modes) was measured on shell commands only. This is older than this branch and outside its brief.

**Possible new item: watch the folder rule.** The container installs new Claude Code versions often, and no test notices when the rule moves. The list of checks to repeat after a version change (`docs/working/watching.md`, its Claude Code version watch) could gain one: work out this session's folder as `_scratch_roots` does and see that it exists. This branch may not edit that file.

**No question for the owner.** Q-515 [1] covers the change, and the wider case it warned about (any job's folder) was not needed.

## Files read

Last verified: 2026-12-24
hooks/guard-trusted-writes.py
hooks/web-taint-mark.py
hooks/wiring.json
hooks/live-verify-gate.sh
test/hooks/guard-trusted-writes.bats
test/hooks/guard-subagent-deny.bats
guides/bare-host-hook-wiring.md
guides/sandbox-tool-map.md
guides/cc-isolated-usage.md
README.md
docs/constraints.md
docs/failure-patterns.md
docs/working/research-2026-12-23-auto-approve-widening.md
docs/working/research-2026-12-23-loops-stuck-on-approval.md
docs/working/research-2026-12-15-permission-premises-retest.md
