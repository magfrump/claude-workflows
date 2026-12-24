# Security Review — docs/write-guard-write-detection (last confirming pass)

Commit: 39a3d46a
**Scope:** `git diff main...HEAD`: `docs/working/research-2026-12-23-write-guard-write-detection.md` ("the document"), read as the instructions a build would follow
**Date:** 2026-12-23
**Based on:** `docs/reviews/code-fact-check-report-2026-12-23-write-guard-write-detection.md`; its known slips are not repeated
**Threat model:** S1 and H1 of main's `docs/constraints.md`. No hostile author. Web text that steers an honest agent is in scope.

"Old" is the guard on `fix/guard-redirect-no-space`. "Narrowed" is the study's scratch copy with the document's search. Probes are invented commands passed to the guard; none was run in a shell.

## Trust Boundary Map

```
B1: [web text steering an agent] → [Bash call: write pattern, then hard and soft rules] → [global policy and instruction files]            (moved: narrower)
B2: [web text steering an agent] → [Edit/Write call: classify_path, ask when marked]    → [a worktree's skill, command and agent files]    (proposed: candidate 4)
B3: [a worktree's skill files]   → [a direct reader, or merge and release]              → [instructions an agent follows]
```

```
S1: Bash command text        — request-time    — UNTRUSTED for writes to policy files (a steered agent composes it)
S2: Edit/Write file path     — request-time    — UNTRUSTED for writes to policy files
S3: worktree skill content   — runtime-mutable — UNTRUSTED as instructions until the owner has seen it
S4: guard patterns           — deploy-time     — trusted (released copy)
```

The narrowing moves B1 by a small, stated amount. Candidate 4 would remove the check at B2 for one kind of place. The document picks neither side of B2 now, but it hands the owner wording for a later build, so that wording matters.

## Findings

#### 1. Candidate 4 no longer excludes `.claude/`, so it would also pass a worktree's live project skills

**Severity:** Medium
**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:208`, also `:299`
**Boundary:** B2, B3
**Move:** 5 (invert the access control model)
**Confidence:** High that the wording covers these paths; Medium that a build would follow it that literally
**Legibility-target:** for-author

Evidence:
> Edit: no ask for a skill path inside a linked git worktree under this repo's `.worktrees/`; everywhere else, main checkouts included, the ask stays

> letting Edit and Write pass `skills/`, `commands/` and `agents/` files inside a linked worktree under this repo's `.worktrees/`, and nowhere else

The version before the last fix said "unless it is under `.claude/`". The fix replaced the whole condition with a location and lost that part. `<worktree>/.claude/skills/x/SKILL.md`, `.claude/commands/x.md` and `.claude/agents/x.md` are skill paths inside such a worktree. The guard calls all three soft today (executed). Claude Code loads a project's own `.claude/` folder in a session started there, so an edit steered by a web page would reach the next such session with no ask, no review and no merge. The sentence at `:214`, that Claude Code loads only the installed copy, does not hold for this folder, and the two costs listed at `:299` do not cover it.

No tracked file and no current worktree has a `.claude/` folder, but Write can create one. The wording also takes in an instruction file inside a skill folder (`skills/x/CLAUDE.md`). The guard's existing worktree exemption already keeps the ask for both kinds, and for a link that leads out of the worktree, by judging the path relative to the root as written and as resolved (`_is_soft_path`, `_is_soft_rel`).

**Recommendation:** At `:208` and `:299`, limit the pass to the worktree's own top-level `skills/`, `commands/` and `agents/`. Keep the ask for anything below a `.claude/` folder, for an instruction file by name, and for a path that resolves outside the worktree.

#### 2. A build that looks for `dd` or an interpreter only once per command passes every criterion and loses hard refusals

**Severity:** Low
**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:238`, also `:240`, `:241`
**Boundary:** B1
**Move:** 11 (enumerate bypasses)
**Confidence:** High (executed)
**Legibility-target:** for-author

Evidence:
> Each ends with a second line, `sed -i x` on a protected file, and must be stopped within 5 seconds under `timeout`

> Also `sed -n p a; sed -i x`, the same with `|`, and `python3 a.py && sed -i x`: a search that skips too far loses these

Every case that needs the search to go on after a failed look ends in `sed`. None pins it for the other two passes. I changed a scratch copy so that only the `sed` pass goes on after a failed look, and ran it:

| Check | Result on the changed copy |
|---|---|
| The two guard suites | 138 of 138 pass |
| The five timed lines | all refused, each within 0.2 s |
| Every other case tried from criterion 3's must-stay-stopped lists (the continued lines, the `node` path, `sed` after `;` and `\|`, `python3 a.py && sed -i x`, `/usr/bin/python3 -c`, `>=CLAUDE.md`) | still stopped |
| Replay of the recorded commands | 100 freed instead of 98, one of the extra two a hard refusal; none with a protected target |
| `python3 a.py`, then on the next line `python3 -c x ~/.claude/settings.json` | **hard on old and narrowed, no opinion on the changed copy** |
| `dd if=a`, then on the next line `dd of=~/.claude/settings.json` | **the same** |

The document's code block is right, and criterion 2 says "once per line" in words. The gap is in the tests, so this is Low. Only a builder who notices 100 against "about 98" would catch the slip.

**Recommendation:** Add those two commands to the hard-rule cases at `:240`.

## Untested bypass candidates

- **The narrowed search in the live hook.** The guard was called directly or as a process, not through Claude Code. Criterion 6's `Live-verified:` trailer covers this at build time.
- **A call when the hook runs out of time.** The document says this was not checked (`:93`). The narrowed search removes the known slow cases apart from `SETTINGS_OR_HOOKS`.
- **`Q-515` answer [1] and candidate 4 built together.** Both relax the same function; no such build exists to test.

## Answers to the questions asked

| Question | Answer |
|---|---|
| Decision 3's readers | Right for a checkout's top-level `skills/`. A worktree's own `.claude/` folder is a further reader that matters only for candidate 4 (finding 1). |
| Candidate 4's condition and costs | A location the guard can check is the right kind of condition, and the two costs and the order (review briefs first) are right. The condition is one exclusion too wide (finding 1). |
| Bypass rows | Right. The opened families are stated with "hard refusals included", and downloads, links and `install-sh` are there. I found no further opened family. |
| Criterion 4 | Right. Reading the freed commands by hand needs no lost tool. |
| Would a build from the criteria be safe? | Yes if it uses the document's code block. A rewritten search needs the two extra cases in finding 2. |
| Does the document leak private transcript text? | None found. Seven stretches of 40 or more characters also occur in recorded commands. Each is a repository path, or a path with the document's own words or a standard heading around it. |

## Endorsement Claims

- **Claim:** Every stretch of 40 or more characters that the document shares with a recorded command is a repository path, the document's own header line, or a path with a few words around it.
  **Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:1-301`
  **Evidence:** executed
  **Verified:** all 22,274 distinct single-line windows of 40 characters were compared with the distinct commands in `truth.pkl`; 7 runs matched and each was read.
  **Not verified:** shorter fragments, and transcript text that is not a shell command, such as prompts and replies.
  **route: code-fact-check**

- **Claim:** The narrowed copy frees 98 recorded calls and refuses each must-stay-refused command listed in the table of finding 2, including the two that the changed copy loses.
  **Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:178-196`
  **Evidence:** executed
  **Verified:** replay over `truth.pkl` with both guards, and `bash_targets` on 12 invented commands.
  **Not verified:** what the freed commands that run a script by path go on to write.
  **route: code-fact-check**

## Primitive sweep

Primitive sweep: no dangerous primitives in scope. The diff is prose and one pattern sketch.

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| 1 | Candidate 4 no longer excludes `.claude/`, so it would pass a worktree's live project skills | Medium | B2, B3 | `:208`, `:299` | High / Medium |
| 2 | No criterion pins that `dd` and the interpreters are looked for on every line | Low | B1 | `:238`, `:240` | High |

## Overall Assessment

The three picks stand: do not widen, narrow the three misreadings, leave the skill-file disagreement for the owner. The narrowing is a sound relaxation under S1, and its residual risk is now stated fully. The most important thing to fix is candidate 4's wording, because the owner would decide on it and the last fix dropped an exclusion that the earlier wording had. Nothing built from this document today is affected by it, since candidate 4 is not picked. Both findings are small edits to the document. There are no findings beyond these within the paths read; the endorsement claims are scoped as stated.

## Goal-Alignment Note

- **Success criterion:** A markdown report with `Commit: 39a3d46a` at the top, saved to /workspace/.worktrees/wt-2026-12-23-write-guard-write-detection/docs/reviews/security-review-2026-12-23-write-guard-write-detection.md (it replaces the earlier pass's report there), structured per the security-reviewer skill.
- **Answered:** all three questions, with a replay, a deliberately wrong build run against the criteria, and a text comparison for leaks.
- **Out of scope:** a hostile author (constraints S1), which names the guard protects, gaps already open before this change, and the fact-check's known slips.
- **Escalate:** nothing new. Review agents that follow a worktree's own skill files remain an H1 problem today; the document now files it as item 3 for the dev cycle.
