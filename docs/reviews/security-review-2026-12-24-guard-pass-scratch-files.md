Commit: 0c8fab13

# Security Review — feat/guard-pass-scratch-files

**Scope:** `git diff main...HEAD` in /workspace/.worktrees/wt-2026-12-24-guard-pass-scratch-files. `hooks/guard-trusted-writes.py` was read whole.
**Date:** 2026-12-24
**Based on:** the stage 1 fact-check findings in shared2.md

**Result: I found no path outside the two scratch folders, and none in a git worktree checked out in them, that gets a weaker answer than on main.** There are three Informational notes. None needs a code change before merge.

### Trust Boundary Map

```
B1 (moved): [file_path in the tool call]             → [classify_path, then _in_own_scratch] → [ask, or no opinion]
B2 (new):   [session_id, transcript_path, env]       → [_scratch_roots]                      → [which folders pass]
B3 (new):   [links, link counts and .git on disk]    → [realpath, lstat, _under_worktree]    → [is this a plain scratch file]
```

| Source | Mutability | Trust per use |
|---|---|---|
| S1: `tool_input.file_path` | request-time | UNTRUSTED for choosing a folder. It is only compared with the roots and never used to build them. |
| S2: `session_id`, `transcript_path` | set by Claude Code | Trusted for naming the root under S1 (constraint). The id must match a strict pattern. Only the parent folder's name is taken from the transcript path. |
| S3: `CLAUDE_CODE_TMPDIR`, `CLAUDE_JOB_DIR`, `CLAUDE_CONFIG_DIR` | process start; a settings `env` block can set them | Bounded. The scratchpad still needs this session's number, and a job must sit directly under the config dir's `jobs/`. |
| S4: files, links and `.git` in scratch | runtime-mutable | UNTRUSTED. A link only narrows the pass. The `.git` file's contents are never read. |

A model or web text controls S1, and through earlier writes S4. The change assumes nothing trusts files in this session's scratch folders. The owner accepted that in Q-515 [1].

### Findings

#### 1. A scratch folder placed inside a worktree passes, because the `.git` search stops at the scratch folder

**Severity:** Informational
**Location:** `hooks/guard-trusted-writes.py:651-659`
**Boundary:** B2, B3
**Move:** #11, enumerate bypasses
**Confidence:** High on the behaviour (executed); Low that anyone sets it up this way
**Legibility-target:** for-author

Evidence:
```
        if d == root:
            return False
```
With `CLAUDE_CODE_TMPDIR=<linked worktree>/tmp`, a `CLAUDE.md` in the scratchpad there went from ask to no opinion. A `CLAUDE.md` elsewhere in the same worktree still asked. This is not the case in the success criterion, since the worktree holds the scratch folder and not the reverse. The file is still in this session's own numbered folder. The research doc states this choice; the guard's header and the pre-mortem's family table do not.

**Recommendation:** Add one clause to the header, or a row to the pre-mortem. No code change.

#### 2. "This session's own job" means whatever `CLAUDE_JOB_DIR` names

**Severity:** Informational
**Location:** `hooks/guard-trusted-writes.py:642-644`
**Boundary:** B2
**Move:** #2, implicit assumption
**Confidence:** High on the hook's behaviour (executed); Low that Claude Code ever passes on another job's value (not measured)
**Legibility-target:** for-author

Evidence:
```
    job = Path(os.path.normpath(os.environ.get("CLAUDE_JOB_DIR") or "."))
    if job.parent in [d / "jobs" for d in GLOBAL_DIRS]:
```
Nothing ties the variable to the session id. With it set to another job's folder, that job's `tmp/a.sh` went from ask to no opinion. The realistic route is a `claude -p` started from a background session's shell that inherits the variable. The most it opens is the parent job's `tmp`. The brief had already allowed any job's `tmp` as a fallback.

**Recommendation:** Leave the code. If the wording is touched, say "the job folder `CLAUDE_JOB_DIR` names".

#### 3. A skill installed as a link into scratch can be edited through its scratch path with no ask

**Severity:** Informational
**Location:** `hooks/guard-trusted-writes.py:661-687`
**Boundary:** B3
**Move:** #11, enumerate bypasses
**Confidence:** High (executed)
**Legibility-target:** for-author

Evidence:
```
            if not stat.S_ISREG(st.st_mode) or st.st_nlink != 1:
```
The check sees links that leave scratch and second hard links. It cannot see a symlink from outside that points in. With `~/.claude/skills/z` linked to `<scratch>/skills/z`, writing `<scratch>/skills/z/SKILL.md` went from ask to no opinion. The installed path still asks. On main only the policy-like name in the scratch path caused the ask; by the name rules, the same link to `<scratch>/z` would not have asked. Someone must first install a skill as a link into a temporary folder. This belongs to the accepted risk of a planted scratch file that is loaded later. A global hook linked this way should stay denied, because link targets of hook entries are HARD; that is from reading, not run.

**Recommendation:** Optional: add this shape to pre-mortem family 1 or 10.

Fact-check claim 5 (interior doubled slashes pass) is confirmed: it is the same file and not a bypass.

### What I ran

I ran `new_guard.py` (HEAD) and `old_guard.py` (main) side by side. Each run had a temp HOME, config dir and taint dir, a marked session, and real `git worktree add` checkouts. The tool was Write from the main thread. Answers are old → new.

| Group | Inputs | Answer |
|---|---|---|
| Spelling, passes | interior `//`, `/./`, trailing slash, newline in a folder name, fullwidth dots, `~/…/jobs/<own>/tmp/x` | ask → none; every one is really in scratch |
| Spelling, unchanged | leading `//`, `..`, `~` with `..`, upper-case folder, trailing space on the folder, lone surrogate, over-long name | ask → ask |
| Spelling, unchanged | NUL byte, integer or list value | none → none |
| Worktrees | in scratch, in job `tmp`, deep new folders, `.claude/wt-x`, `.claude/worktrees/y`, worktree of a bare repo, worktree inside a clone, clone inside a worktree, `--separate-git-dir` clone | ask → ask |
| Full clone | plain `git clone` in scratch | ask → none (accepted) |
| Links | file, dangling and folder links to skills, memories, a repo or another session's scratch; scratch to job `tmp` and back; hard link; `/proc/self/cwd`; `/proc/self/root` | ask → ask |
| Links to hard paths | global hooks folder, settings file | deny → deny |
| Session id | trailing newline or space, list value | ask → ask |
| Session id | empty, null, integer, `a/b`, `é` | none → none, because no marker matches (as on main) |
| Transcript path | null, empty, `..`, `/`, integer, NUL, another project, project named `s` | ask → ask for the old-layout folder, an outside file and another session's number |
| Environment | 14 `CLAUDE_CODE_TMPDIR`, 12 `CLAUDE_JOB_DIR` and 5 `CLAUDE_CONFIG_DIR` values, each against 5 outside files | ask → ask, except the row below |
| Environment, `CLAUDE_CODE_TMPDIR` empty | same 5 files | 4 passed. This is my fixture: the test id's real scratchpad under `/tmp` is where the probe itself ran, so passing is right. The fifth, a file below `~/.claude/skills`, asked: it was the hard-linked one. |
| Errors | mode 000 folder, worktree with no search permission | ask → ask |
| Unreadable taint marker | scratch / outside | ask → none / ask → ask. The scratch check runs before the marker is read; this matches the intent. |

**Random comparison:** 1,981 generated paths mixed worktrees, clones, chained links, `..`, `//` and policy names.

| Old → new | Paths |
|---|---|
| ask → ask | 1,160 |
| none → none | 476 |
| deny → deny | 11 |
| ask → none | 334 |

I checked each of the 334 separately with `realpath` and `git rev-parse`. All were in the session's own folders and none was in a linked worktree: 0 violations. To show the check can fail, I removed the worktree test from a copy of the guard. The same check then reported 23 violations in 458 paths.

## Untested bypass candidates

- Case-insensitive file systems (macOS): not available here. From reading, a differently cased root fails the comparison and asks.
- A bind mount of a policy folder inside scratch: needs privileges. `realpath` does not reveal one.
- A link swapped in between the check and the write: listed in the pre-mortem (12), and the same for every path this guard judges.
- Whether a nested Claude Code process inherits `CLAUDE_JOB_DIR` (Finding 2): not run.

### Endorsement Claims

The path guardrail as a whole has the untested candidates above, so I do not endorse it as a whole. These narrower claims were executed.

- **Claim:** Among the worktree layouts in the table, no soft file in a linked worktree inside a scratch folder lost its ask.
  **Location:** `hooks/guard-trusted-writes.py:647-659`
  **Evidence:** executed
  **Verified:** 9 git layouts plus the random comparison, on git 2.39.5, with the removed-check control.
  **Not verified:** worktrees made with `worktree.useRelativePaths`. The check looks only at the kind of `.git`, not its contents.
  **route: code-fact-check**
- **Claim:** The new check does not turn a deny into a weaker answer.
  **Location:** `hooks/guard-trusted-writes.py:839-879`
  **Evidence:** executed
  **Verified:** links from scratch to the global hooks folder and settings file, and 11 random deny cases, all unchanged.
  **Not verified:** hooks linked one file at a time from a checkout inside scratch.
  **route: code-fact-check**
- **Claim:** An exception raised inside `_in_own_scratch` returns False, so the ask stays.
  **Location:** `hooks/guard-trusted-writes.py:664-687`
  **Evidence:** executed
  **Verified:** permission error, over-long name, surrogate, and NUL in the transcript path.
  **Not verified:** a failing `import hashlib`. It sits inside the same `try`.
  **route: code-fact-check**

### Primitive sweep

Primitive: path resolution and file-status calls in the added code

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `hooks/guard-trusted-writes.py:642` `normpath` | S3 | parent must equal the config dir's `jobs` | cleared; Finding 2 on meaning |
| `hooks/guard-trusted-writes.py:653` `lstat(.git)` | S4 | missing is allowed, other errors ask | cleared; Finding 1 on where it stops |
| `hooks/guard-trusted-writes.py:665` `expanduser` | S1 | absolute, no `..` | cleared, same expansion as `classify_path` |
| `hooks/guard-trusted-writes.py:668` `realpath(written)` | S1, S4 | must be under the resolved root | cleared |
| `hooks/guard-trusted-writes.py:670` `lstat(real)` | S4 | regular file with one name | cleared; Finding 3 on inbound links |
| `hooks/guard-trusted-writes.py:678` `realpath(base)` | S3 | must be absolute | cleared |

The added code opens, writes and executes nothing.

### Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---|---|---|---|---|
| 1 | Scratch folder inside a worktree passes | Informational | B2, B3 | `hooks/guard-trusted-writes.py:651` | High |
| 2 | Own job is whatever `CLAUDE_JOB_DIR` names | Informational | B2 | `hooks/guard-trusted-writes.py:642` | High (behaviour) |
| 3 | Skill linked into scratch, edited by its scratch path | Informational | B3 | `hooks/guard-trusted-writes.py:661` | High |

### Overall Assessment

No findings block the merge within the paths read and run; the endorsement claims were executed, and their unverified hops are named. The relaxation is narrow: hard paths are decided first, the folders are not taken from the path being judged, and the tested errors kept the ask. The full-clone gap is real and stated in the header, as the brief required. The most useful follow-up is one line of text for Finding 1.

My probe and its output are in `/tmp/claude-1000/s/408617057420/scratchpad/2026-12-24-guard-pass-scratch-files/sec1/` (`probe.py`, `out.txt`, `mut/out.txt`). No probe is still running, its temp folders are removed, and I changed nothing in the repository.

## Goal-Alignment Note
- Success criterion (restated verbatim): a report in the security-reviewer format, returned as the final message, naming any way a file outside the two scratch folders, or in a git worktree checked out in them, now gets a weaker answer than before.
- Answered: yes, none found
- Out of scope: Bash rules (unchanged by the diff), real Claude Code runs, a deliberately hostile session (constraint S1)
- Escalate: nothing
