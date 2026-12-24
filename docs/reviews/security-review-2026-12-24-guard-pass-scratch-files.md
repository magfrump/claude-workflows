Commit: 3dd981f9

# Security Review: feat/guard-pass-scratch-files

**Scope:** `git diff main...HEAD` (hooks/guard-trusted-writes.py read whole, plus texts and tests)
**Date:** 2026-12-24
**Based on:** the three fact-check runs in shared4.md

**Answer to the success criterion:**
- **Git worktrees:** none that git itself created in either scratch folder got a weaker answer.
- **Files outside the two folders:** no direct Write got a weaker answer.
- **Indirect case (F1):** a policy file outside scratch can now be written with no ask at any step, by writing it in scratch and then copying the folder. Pre-mortem row 11 calls this "Unchanged".
- **Two edge layouts (F2, F3):** these fall outside the wording of the stated limits.

## Trust Boundary Map

```
B1: [tool call file_path, steered by web text] → [classify_path, then _in_own_scratch] → [no opinion / ask / deny]
B2: [Claude Code's env + session_id + transcript_path] → [_scratch_roots] → [the folders that pass]
B3 (moved): [plain-looking scratch file] → [Bash copy, judged by command text] → [policy file outside scratch]
```

| Source | Mutability | Trust |
|---|---|---|
| S1: `file_path` | request-time | UNTRUSTED (all sinks) |
| S2: `session_id`, `transcript_path` | set by Claude Code, per call | trusted for deriving the folder; not reachable from a tool call |
| S3: `CLAUDE_CODE_TMPDIR`, `CLAUDE_JOB_DIR`, `CLAUDE_CONFIG_DIR` | process start; a project's settings file can set them | trusted for the folder, bounded by the `jobs/` parent check and the session number |
| S4: links and `.git` entries on disk | runtime-mutable | UNTRUSTED for the pass decision; checked with lstat and realpath |
| S5: Bash command text | request-time | UNTRUSTED |

The change trusts S2 and S3 to name the folders and judges S1 and S4 afresh on each call. B3 moved: the ask on creating a policy-named file in scratch used to stand in front of a later folder copy, and it is now gone.

## Findings

#### F1. Writing in scratch and then copying the folder now places a policy file with no ask at either step

**Severity:** Medium (floor rule: a named mechanism, reachable by injected text)
**Location:** `docs/working/pre-mortem-2026-12-24-guard-pass-scratch-files.md:21`; `hooks/guard-trusted-writes.py:881`
**Boundary:** B3
**Move:** 11 (bypasses), 5 (invert the model)
**Confidence:** High on the guard's answers; Medium that it matters in practice
**Legibility-target:** for-author

Evidence: `| 11 | A planted file in scratch that the same session then copies over a real policy file with a shell command | Unchanged: the copy is a shell command, judged as before |`

Answers in a marked session, main → branch:

| Step | main | branch |
|---|---|---|
| Write `<scratch>/out/CLAUDE.md` | ask | none |
| Write `<scratch>/out/skills/s/SKILL.md` (subagent) | ask | none |
| Bash `cp -r <scratch>/out/. <repo>/` (main thread or subagent) | none | none |
| Bash `cp -r <scratch>/out/. ~/.claude/` | none | none |
| Bash `cp <scratch>/out/CLAUDE.md <repo>/CLAUDE.md` | ask | ask |

The copy's own answer is unchanged, as row 11 says. The sequence as a whole went from one ask to none, and with `~/.claude/` as the target it can replace global files.

This does not argue for undoing the change:
- **An equal route was already open.** Writing a plain `p.diff` and running `git apply` gets no opinion from either guard.
- **The copy gap is already recorded.** It is in the guard's `TODO(N2)`, "whole-tree copies into the config dir".
- **S1 applies.** It advises against a restriction whose bypass is already allowed, and accepts a relaxation that states its residual risk. This one is not stated.

**Recommendation:** Correct row 11 and add a clause to the header's Scratch paragraph. For example: "a policy-named file written there can then be copied out by a command that does not name it (TODO(N2)), with no ask at either step". No code change is needed; closing the copy itself is N2's job.

#### F2. A config dir that is itself inside a worktree is not covered by the stated limit

**Severity:** Informational
**Location:** `hooks/guard-trusted-writes.py:103-104`, `:647`
**Boundary:** B2
**Move:** 11
**Confidence:** High on behaviour; Low that anyone has this layout
**Legibility-target:** for-author

Evidence: `in scratch (its .git is a directory) is NOT caught, and neither is a scratch` / `folder that CLAUDE_CODE_TMPDIR puts inside a worktree.` (backticks around `.git` dropped)

With the config dir made a linked worktree (for example, a dotfiles repo), `<config>/jobs/j1/tmp/CLAUDE.md` went ask → none. The search for `.git` stops at `tmp`. The worktree holds the scratch folder rather than being checked out in it, so this is within the owner's decision. Only the header's wording is narrower than the behaviour.

**Recommendation:** Optional. Say "a scratch folder that itself lies inside a worktree (through CLAUDE_CODE_TMPDIR or the config dir)".

#### F3. A checkout made with `--work-tree` has no `.git` to find

**Severity:** Informational
**Location:** `hooks/guard-trusted-writes.py:656-664`
**Boundary:** B1
**Move:** 11
**Confidence:** High
**Legibility-target:** for-author

Evidence: `if not stat.S_ISDIR(os.lstat(d / ".git").st_mode):`

After `git --git-dir=<repo>/.git --work-tree=<scratch>/dt checkout -f HEAD -- .`, `<scratch>/dt/CLAUDE.md` went ask → none. This is not a linked worktree. Edits there reach the repo only through a command that names both folders again, so it is the same class as the accepted full clone.

**Recommendation:** None required. If the header is edited for F1, "a full clone, or a checkout with no `.git`" covers it.

## Untested bypass candidates

- A bind mount of a skills folder inside scratch: realpath cannot see it. Creating one needs mount privileges.
- A link swapped in between the check and the write: a stated limit, common to every path this guard judges.
- macOS and case-insensitive file systems: not available here.
- What Claude Code 2.1.358 itself does with odd path spellings: I ran the hook alone, not the program.

## Endorsement Claims

The guard has untested candidates, so I do not endorse it as a whole. This is what I ran: both versions of the hook, in a throwaway home with the web marker set, using Write calls except where Bash is named.

**Kept their ask (ask → ask)**
- **Worktrees:** plain (main thread and subagent); in the old layout; in the job's `tmp`; nested in a full clone; made from a bare repo; a full clone nested in a worktree; a submodule; `--separate-git-dir`; a folder link to a not-yet-existing worktree subfolder; a file link to a worktree file.
- **Config dir** given as a link, with `/.`, or with `..`: installed skills and another job's `tmp` ask in all three.
- **`CLAUDE_JOB_DIR`** set to `jobs/..`, `jobs/.`, or a `..` route to `skills`: nothing passes. `j1/../j2` passes only j2's `tmp`, the job it names.
- **`CLAUDE_CODE_TMPDIR`** set to `/`, a relative path, the config dir, its `skills`, or the scratch folder's parent: skills and the original scratch path all ask.
- **Old layout** with an empty, `/`, `..`, mismatched or `subagents/` transcript path: asks.
- **Path spellings:** leading `//`, a case variant, an overlong name and a trailing space on the folder name all ask. A middle `//`, `/./` and a trailing `/` pass as the same file in scratch.
- **Session id with a trailing newline:** asks.

**Kept their deny (deny → deny)**
- A global hook file, a hook folder entry, `settings.json` and the global `CLAUDE.md`, each a link whose target lies in scratch, including a target that does not exist yet.

**Changed ask → none, inside the two folders**
- A full clone, and an installed skill that links into scratch, edited by its scratch path. Both are accepted; by its installed path that skill still asks.
- A scratch folder that `CLAUDE_CODE_TMPDIR` puts inside a worktree: stated in the header.
- A link that passes through a worktree but ends at a plain scratch file: correct, since the file written is not in the worktree.
- A config dir placed inside the session's own scratchpad: its skills no longer ask. The path is still inside the folder, and I know of no ordinary way for a session to get there.

- **Claim:** The refusal text (lines 310-326) sends a subagent to the scratchpad for prose and read-only scripts, and to Edit or Write for real policy changes.
  **Location:** `hooks/guard-trusted-writes.py:310-326`
  **Evidence:** read-static
  **Verified:** the whole text. It still says Bash must not change such a file "directly or through a script", which also speaks against the F1 route.
  **Not verified:** how a model acts on it. A subagent whose folder copy gets no opinion never sees this text.

## Primitive sweep

Primitive: path resolution that decides a pass

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `:638-644` scratch roots | S2, S3 | session id pattern, `..` project refused | cleared, executed |
| `:645-647` job root | S3 | normpath, parent must be `<config>/jobs` | cleared, executed; F2 is wording only |
| `:656-664` `.git` search | S4 | errors other than "not there" keep the ask | F3 |
| `:670-679` written, resolved, lstat | S1, S4 | absolute, no `..`, regular file, one name | cleared, executed except the hard-link, fifo and loop cases (read; covered by the branch's tests) |
| `:680-689` containment | S1-S4 | must be inside by both spellings | cleared, executed |

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---|---|---|---|---|
| F1 | Scratch write plus folder copy places a policy file with no ask; the pre-mortem says "Unchanged" | Medium | B3 | pre-mortem:21, guard:881 | High / Medium |
| F2 | Config dir inside a worktree is not in the stated limits | Informational | B2 | guard:103-104 | High / Low |
| F3 | `--work-tree` checkout has no `.git` | Informational | B1 | guard:656-664 | High |

## Overall Assessment

The code matches the owner's decision and kept the old answer in every direct case I ran outside the two folders and in git-created worktrees. F1 is the one thing to address. It is fixable in place with a sentence in the pre-mortem and one in the header, because an equal route already existed on main. I found no reason in the code paths run to change the guard's logic. The untested candidates above remain open.

Probe script, rerunnable: `/tmp/claude-1000/s/408617057420/scratchpad/2026-12-24-guard-pass-scratch-files/sec2/go.sh`. Its first run stopped at a mistake in my own git setup (a duplicate branch name); the corrected run finished with exit 0. No process is left running, and I changed nothing in the repository.

## Goal-Alignment Note
- Success criterion (restated verbatim): a report in the security-reviewer format, returned as the final message, naming any way a file outside the two scratch folders, or in a git worktree checked out in them, now gets a weaker answer than before.
- Answered: yes. No direct write does; one two-step route does (F1).
- Out of scope: hostile branch or loop (S1); the `bypassPermissions` behaviour below `.claude/`, which predates the branch
- Escalate: nothing
