# Plan: the write guard passes this session's scratch files

- **Goal**: After a web fetch, the write guard no longer asks about a file that Write or Edit puts in the session's scratch folder or its own job's `tmp` folder, and asks everywhere else as before.
- **Project state**: this branch delivers the guard change, its tests and its guide text · carries out Q-515 [1] (the owner's answer: pass scratch files) · not blocked (cite: docs/working/briefs/2026-12-24-guard-pass-scratch-files.md)
- **Task status**: complete (steps 1 to 4; step 5 is the review record and the brief's status line)

Research: docs/working/research-2026-12-24-guard-pass-scratch-files.md

## Approach

Before `soft_gate` asks about a file-tool path, check whether the path is a plain file in this session's own scratch folders. The folders are worked out from the hook's input and environment (research, "What the hook is given"). Any doubt means the ask stays.

## Steps

1. New test file `test/hooks/guard-scratch-pass.bats` (~250 lines); see the pass cases fail on the old guard.
2. `_scratch_roots`, `_under_worktree`, `_in_own_scratch` and one condition in `main` (~85 lines with comments; the file is already past 500 lines).
3. Guard header, the subagent refusal's advice on where to put a file, and the guides that describe the ask (~15 lines).
4. Replay recorded calls through both guards; run real Claude Code with each.
5. Review through pr-prep; close the brief.

Implementation order: `1 → 2 → [3, 4] → 5`

No separate checkpoint file: the same session implements the plan.

**Estimated context cost**: Research ~100k, Implementation ~30k, Review ~60k
**Actual context cost (post-implementation)**: Research ~150k, Implementation ~40k, Review: see the rubric

## Test specification

`test-strategy` was not run separately: the brief's criteria name the cases. Each failing case prints the wanted and the actual answer, and the path or the caller.

| Test case | Expected | Level |
|---|---|---|
| Policy-like names in the scratchpad (both layouts) and the job's `tmp` | no opinion | integration (the whole hook) |
| Another session's scratchpad, another job, the rest of `jobs/`, look-alike folders | ask | integration |
| Links: file, folder, hard link, link into scratch, scratch itself a link | ask | integration |
| `..`, relative path, odd session id, wrong `CLAUDE_JOB_DIR` | ask | integration |
| Worktree at any depth, by a link into or out of it, `.git` a link | ask | integration |
| Unsearchable folder, loop, pipe | ask | integration |
| Link to a global hook or `CLAUDE.md` | deny, as before | integration |
| Bash naming a scratch policy file | ask, or deny for a subagent, as before | integration |

## Failure modes considered

`/pre-mortem`: triggered (enforcement file); output at `docs/working/pre-mortem-2026-12-24-guard-pass-scratch-files.md`, with the bypass families. `/architecture-review`: not triggered (one module, `hooks/`, plus its tests and text).

| Failure | Guard |
|---|---|
| A skill linked into scratch loses its ask | Link cases; the path must qualify as written and resolved |
| A worktree in scratch loses its ask | Worktree cases with real `git worktree add` |
| A hard path is asked about or passed | The check runs only on a soft path; the deny case |
| An error passes the write | Every error returns "not scratch"; the unsearchable-folder case |

## Risks

- The folder rule is Claude Code's own and undocumented. When it changes, the asks return; nothing opens.
- A full clone in scratch is not caught (stated in the guard's header, accepted in the brief).

## Rollback

Revert this branch's merge commit on main (`git revert -m 1 <merge>`) and ship a release, since sessions run the installed copy of the hook. Nothing else needs undoing: the change writes no file, setting or marker.
