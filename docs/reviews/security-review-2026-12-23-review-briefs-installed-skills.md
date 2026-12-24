Commit: 2ba463f6

# Security Review — fix/review-briefs-installed-skills

**Scope:** full branch diff, `main...HEAD` (closest read: 9b3ee059, plus the reviewer skills, linker and README it relies on)
**Date:** 2026-12-24
**Based on:** shared context `shared6.md`; merged fact-check report `fc3.md` (27 claims, 23 verified)
**Skill file followed:** `/home/node/.claude/skills/security-reviewer/SKILL.md` (installed)

### Trust Boundary Map

```
B1 (moved): [branch's skills/, patterns/, guides/, workflows/] → [orchestrator picks a path per "Which copy an agent follows"] → [reviewer's instructions]
B2 (new):   [no installed copy: given path / beside loaded skill / checkout] → [fixed order + `Skill file:` line] → [reviewer's instructions, disclosed]
B3:         [project docs/ named by a skill] → [dispatch clause "docs/ files are the project's"] → [reviewer's inputs, some of them rules]
```

```
S1: installed payload (~/.claude/* → /opt/claude-workflows, root-owned) — deploy-time    — trusted as instructions
S2: checkout's skill files                                              — branch-mutable — UNTRUSTED as instructions; fine as review material
S3: project docs/ files                                                 — branch-mutable — UNTRUSTED as review rules; fine as evidence
S4: path given by the user, or directory of the loaded skill            — runtime        — trusted only if outside the reviewed repo; otherwise as S2
```

The diff moves reviewer instructions from "S1 or S2, the orchestrator's choice" to S1. S2 stays as a disclosed last resort. All enforcement is prose. The bats cases pin the words, not what an orchestrator does.

### Findings

#### 1. The `docs/` clause does not say which revision, and one `docs/` file is a reviewer's rule source

**Severity:** Low
**Location:** `skills/code-review/SKILL.md:47`, `:494-495`, `:922-923`; `skills/draft-review/SKILL.md:40`, `:197-198`, `:264-265`
**Boundary:** B3 (S3)
**Move:** #1, trace the trust boundaries; #11, enumerate bypasses
**Confidence:** High on the wording, Medium on the effect
**Legibility-target:** for-author
**Evidence:**
> The `docs/` files a skill names are the project's, not the skill's. Tell each agent both in its

`skills/ui-visual-review/SKILL.md` (Execution rules, item 1):
> 1. **Project-local guidelines are your primary authority.** Before anything else, check
>    for a project-local UI guidelines document (e.g., `docs/UI_LAYOUT_GUIDELINES.md`).

9b3ee059 rightly stopped sending `docs/` reads to an installed tree that has no `docs/`. An agent working in a worktree will read "the project's" as the checkout's copy. A branch that edits `docs/UI_LAYOUT_GUIDELINES.md` is therefore reviewed under its own version.

I rate this Low, not Medium, for three reasons:
- The one security-relevant file is covered by more specific text. The security skill and code-review Stage 2 step 4 both say to read `docs/constraints.md` from the target branch, "never the branch's own copy".
- The UI guideline affects layout findings, not a security property.
- The guideline read existed before this diff. The clause only restates it.

**Recommendation:** Optional. Add one clause to the rule section: "a `docs/` file that sets review rules is read as of the target branch". The four dispatch steps need no change.

#### 2. "Installed" is defined by path, so a `~/.claude/skills` link into the checkout counts as installed with no disclosure

**Severity:** Low
**Location:** `skills/code-review/SKILL.md:41-42`, `:50-57`; `skills/draft-review/SKILL.md`, same section
**Boundary:** B1, B2 (S1 turning into S2)
**Move:** #11, enumerate bypasses
**Confidence:** Low that any such host still exists; High on the mechanism
**Legibility-target:** for-author
**Evidence:**
> Every agent follows the **installed** skill file, `$HOME/.claude/skills/<name>/SKILL.md` with

`README.md:54`:
> **Migrating from the old symlink install.** Close your Claude Code sessions, then

On a bare host still on the old symlink install, that path would resolve to the claude-workflows checkout. The reviewer would follow the checked-out branch's file, and no `Skill file:` line would appear because the path looks installed.

I did not find a supported route to this state. `install.sh` replaces the old links with copies, and in the build container the link goes to `/opt/claude-workflows`. That is why I did not apply the Medium floor. It rises to Medium if an unmigrated host reviews this repo.

**Recommendation:** Optional. Add to the "No installed copy" paragraph that a path resolving (`readlink -f`) into the repo under review counts as not installed.

#### 3. The "no other copy is offered" pin catches only the old wording

**Severity:** Informational
**Location:** `test/skills/subagent-context-delivery.bats:126`
**Boundary:** B1 (S2)
**Move:** #11, enumerate bypasses
**Confidence:** High (executed)
**Legibility-target:** for-author
**Evidence:**
> run grep -oE -i "the repo's .?skills/.? inside claude-workflows|skill file (as )?this session loaded" <<< "$flat"

In a scratch copy I added "In a worktree of claude-workflows, prefer the worktree copy." to the rule section, and all nine cases still passed. A text pin cannot enumerate every paraphrase, and the brief asked only that restoring the old wording fail.

**Recommendation:** None needed. Do not cite this case as proof that no text offers the checkout's copy.

#### 4. Repointing `~/.claude/skills`, or naming a hostile path as the one "this session gives"

**Severity:** Informational, `out of scope (constraints S1)`
**Location:** `skills/code-review/SKILL.md:50-52`
**Boundary:** B1, B2 (S4)
**Move:** #11, enumerate bypasses
**Confidence:** High
**Legibility-target:** for-orchestrator-synthesis
**Evidence:**
> first that exists of the path the user or this session gives for that skill, the file beside the

The link is owned by `node`, but its target is root-owned. Using either route takes a deliberately hostile loop. This is already recorded as rubric rows C7 and C12.

**Prior rows checked, not raised again**
- **A10** (own files during a fallback) is fixed. The skill's own files follow the same copy, and its line covers them.
- **C11** (the last fallback meets H1 by disclosure only) still holds as acknowledged. Criterion 3 requires the run to continue and name the file, and the text does that.
- **Fact-check claim 13** narrows the stated residual risk: a critic the branch adds runs only when included with `--include`.

### Endorsement Claims

- **Claim:** In this container the installed skill, pattern, guide and workflow paths resolve to root-owned directories.
  **Location:** `/home/node/.claude/{skills,patterns,guides,workflows}`
  **Evidence:** executed
  **Verified:** `ls -ld` shows links into `/opt/claude-workflows`, whose directories are `dr-xr-xr-x root root`. `test -w` on the installed `code-review/SKILL.md` failed.
  **Not verified:** other hosts, and volumes with a real directory at one of those names, which the linker leaves alone with a warning.
  **route: code-fact-check** (Stage 1 already verdicted this; see rubric note on claims 7 and 16)
- **Claim:** The suite passes on this HEAD. It fails when the submitted-claims dispatch loses "installed", or when code-review's rule loses "the branch could have edited it".
  **Location:** `test/skills/subagent-context-delivery.bats:63-145`
  **Evidence:** executed
  **Verified:** 9 of 9 pass on the working copy and on an exported copy. The first mutation failed case 9; the second failed case 6.
  **Not verified:** the author's other mutations (27 claimed), and whether orchestrators obey the text.
  **route: code-fact-check**
- **Claim:** The branch's changed files do not include `docs/constraints.md`, so the threat-model lines are unchanged.
  **Location:** `git diff main...HEAD --name-only`
  **Evidence:** executed
  **Verified:** the file is absent from the changed-file list.
  **Not verified:** later changes to that file on main.

The copy rule itself is not endorsed here, because it has an untested bypass candidate below.

### Primitive sweep

Primitive sweep: no dangerous primitives in scope. The Python recipe in the research doc opens local transcripts read-only and parses them with `json.loads`. It has no exec, network or write call.

### Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---|---|---|---|---|
| 1 | `docs/` clause names no revision | Low | B3 | `skills/code-review/SKILL.md:47` | High / Medium |
| 2 | Link into the checkout counts as installed | Low | B1, B2 | `skills/code-review/SKILL.md:41` | Low (reachability) |
| 3 | Pin catches only the old wording | Informational | B1 | `test/skills/subagent-context-delivery.bats:126` | High |
| 4 | Hostile repointing, out of scope (S1) | Informational | B1, B2 | `skills/code-review/SKILL.md:50` | High |

### Overall Assessment

The change narrows a real H1 gap: the old text offered the checkout's copy, and the new text refuses it. 9b3ee059 closes A9 and A10 without opening a Medium or higher hole that I could find. Criterion 3 holds as written: a host with no installed skills can still review, and the file used is named in the plan summary, chat synthesis and rubric. Both Low items are one-clause clarifications that can be fixed in place, and neither blocks the merge. If only one is taken, take finding 1. No findings of Medium or above within the code paths read; endorsement claims rest on the executed checks above, each with its unverified hop named.

## Untested bypass candidates

- **Orchestrator ignores the rule** and pastes or names a worktree path anyway. Not tested: it needs live review runs. The research doc's recount a month after release is the planned check.
- **Link into the checkout (finding 2).** Reasoned from the text and README only; I did not build such a host.

## Goal-Alignment Note

- **Success criterion:** "a markdown security review, structured per the security-reviewer skill, returned as your final message."
- **Answered:** yes
- **Out of scope:** hostile-loop mechanisms (constraints S1); files the brief excludes, including `chat-synthesis.md` and `scripts/build-loop.sh`; accuracy of the research doc's counts (Stage 1 covers it).
- **Escalate:** one H1 gap that predates this branch and is not a finding against it. `workflows/review-fix-loop.md` ("Fix-commit drift check") says "in claude-workflows itself the script is `scripts/lite-review.py`", so a branch that edits that script is drift-checked by its own version. The research doc lists the same problem only for `workflows/pr-prep.md` (search item 2). Whoever files that item should cover both places.
