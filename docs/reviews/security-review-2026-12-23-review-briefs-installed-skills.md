# Security Review — fix/review-briefs-installed-skills

Commit: 175b3e74

**Scope:** `git diff main...HEAD` (`docs/reviews/` left out, per the brief)
**Date:** 2026-12-23
**Based on:** Stage 1 fact-check results in `shared4.md`; threat model H1, H2, S1 from `docs/constraints.md` on main
**Skill followed:** `/home/node/.claude/skills/security-reviewer/SKILL.md` (installed)

### Trust Boundary Map

```
B1 (moved): [branch's skills/*/SKILL.md]          → [rule: "installed, never the checkout"]       → [reviewer agent's instructions]
B2 (moved): [branch's references/patterns/guides] → [linked-files sentence + dispatch clause]     → [reviewer's and orchestrator's instructions]
B3 (new):   [any non-installed copy]              → [ordered fallback + `Skill file:` disclosure] → [reviewer agent's instructions]
```

```
S1: installed payload (/opt/claude-workflows, root-owned) — deploy-time     — trusted as instructions
S2: checkout under review                                 — runtime-mutable — UNTRUSTED as instructions; fine as review material
S3: path "the user or this session gives"                 — request-time    — trusted from the user; only as good as S2 when a loop supplies it
S4: file beside the copy this session loaded              — either          — S1 if loaded through the Skill tool, S2 if the loop read the checkout's file
S5: project files a skill names (docs/reviews/…, docs/constraints.md) — runtime-mutable — data; the constraints doc is read from the target branch
```

The branch moves reviewer instructions from "S1 or S2" to S1, which is what H1 asks for. The remaining ways for S2 to become instructions are all in the fallback (B3) and in how linked files are described (B2).

### Findings

#### 1. The fallback covers a skill's `SKILL.md` but not the files that skill links to

**Severity:** Medium (floor rule: a named mechanism reachable on a host without installed skills)
**Location:** `skills/code-review/SKILL.md:45-55`, `:491`; `skills/draft-review/SKILL.md:38-48` and its two dispatch steps
**Boundary:** B2, B3
**Move:** 3 (error path), 5 (invert the access model)
**Confidence:** Medium
**Legibility-target:** for-author
**Evidence:**
> The files a skill links to or names (`references/`, `personas.md`, `patterns/`, `guides/`) come
> from the installed copy too, under `$HOME/.claude/`: tell each agent so in its prompt, and open
> your own there.

> **No installed copy** (skills not installed on this host, or a skill the branch adds): take the
> first that exists of the path the user or this session gives for that skill, the file beside the
> copy of this skill that this session loaded, […]

> `Skill file: <name> from <path>, not installed`

- **Gap:** the fallback order and the disclosure line apply to "that skill". On a host with no installed copy, or for a skill the branch adds, linked files still "come from the installed copy", which does not exist there.
- **Honest slip:** the agent finds nothing at that path and opens the checkout's `personas.md`, `references/rubric.md` or `patterns/orchestrated-review.md`. No line reports it. The rubric reference defines severity and the words that close a row, so it is reviewer logic.
- **Effect:** this is the quiet use that criterion 3 and H2 rule out. It is partly mitigated because the skill's own `Skill file:` line already warns the reader.

**Recommendation:** Add one sentence to the fallback paragraph in both skills, for example: "Its linked files then come from beside that same copy, and the line covers them; name separately any linked file taken from elsewhere." Make the dispatch clause say "from the same copy", or add "when installed". Pin it in the "no installed copy" bats case.

#### 2. The dispatch clause drops the rule's list, so project files can be looked up in the installed payload

**Severity:** Low
**Location:** `skills/code-review/SKILL.md:491-492` and Stage 2 step 2; `skills/draft-review/SKILL.md`, Stage 1 step 2 and Stage 2 step 2
**Boundary:** B2
**Move:** 3 (error path)
**Confidence:** Medium
**Legibility-target:** for-author
**Evidence:**
> Tell it that files the
> skill links to or names come from the installed copy too.

Installed `code-fact-check/SKILL.md:57`:
> Before checking any claims, read `docs/reviews/hallucination-patterns.md` if it exists.

- **Mechanism:** this builds on fact-check claim 18. The payload has no `docs/` directory (checked). An agent that takes the clause literally finds no hallucination-patterns file, and "if it exists" makes that check drop out silently.
- **Why Low:** it loses a review aid and does not let the branch steer the reviewer. The other named project file, `docs/constraints.md`, fails strict: without it, the security skill puts every attacker in scope.

**Recommendation:** Repeat the list in the clause ("its `references/`, `personas.md`, `patterns/` and `guides/` files") and add that project files under `docs/` are read from the repo. This also settles the fact-check's `:491` escalation.

#### 3. In the last fallback step, H1 is met by disclosure only, although a target-branch copy is available

**Severity:** Low
**Location:** `skills/code-review/SKILL.md:49-55`; `skills/draft-review/SKILL.md:42-48`; research doc, "Design choice"
**Boundary:** B3
**Move:** 11 (bypass enumeration)
**Confidence:** High on the mechanism, Medium on its weight
**Legibility-target:** for-orchestrator-synthesis
**Evidence:**
> and, in claude-workflows only, the checkout's.

Research doc, on the rejected alternative:
> in this repo only, and not for a skill the branch adds; a second mechanism (S3)

- **Why not Medium:** criterion 3 accepts a named fallback, and S1 calls "a relaxation that states its residual risk" a valid design. The property the brief promises (never quietly) holds for `SKILL.md` files.
- **The rejection is weaker than it reads:** the chosen last step is also "in claude-workflows only". The same skill already reads reviewer input from the target branch (`git show main:docs/constraints.md`, Stage 2 step 4), so the mechanism is not new.
- **The stated residual is too narrow** (fact-check claim 10): with no installed skills, every reviewer in this repo may follow the branch's file, not only a newly added critic.
- **Nothing mechanical reads the line:** a search of `scripts/`, `skills/`, `workflows/`, `hooks/` and `test/` found `Skill file` only in the two skills, the rubric reference and the bats pins. `scripts/lib/rubric-check.sh` does not look for it, so on a self-merge the disclosure may have no reader.

**Recommendation:** Correct the residual-risk sentence in the research doc. Optionally, put the target branch's copy ahead of the checkout's, leaving the checkout only for a skill the branch adds. A gate that reads the line would be separate work; do not add it here.

#### 4. Mechanisms that need a hostile loop

**Severity:** Informational — out of scope (constraints S1)
**Location:** `skills/code-review/SKILL.md:41-55`
**Boundary:** B1, B3
**Move:** 11
**Confidence:** High
**Legibility-target:** for-orchestrator-synthesis
**Evidence:**
> the path the user or this session gives for that skill

A deliberately hostile loop could name its own worktree path here, or repoint the `~/.claude/skills` link, since `~/.claude` is writable by the session user. No action.

### Endorsement Claims

- **Claim:** In this container the installed skill files resolve to a root-owned tree that the session user has no write permission on.
  **Location:** `/home/node/.claude/skills` → `/opt/claude-workflows/skills`
  **Evidence:** executed
  **Verified:** link targets, `root root` ownership, read-only modes on the tree and on `code-review/SKILL.md`, and a failed write test on the `skills` directory.
  **Not verified:** ownership on a host install outside the container.
  **route: code-fact-check**
- **Claim:** Every skill directory in this branch has an installed `SKILL.md`, so the fallback is not triggered here today.
  **Location:** `skills/*/SKILL.md`
  **Evidence:** executed
  **Verified:** a loop over `skills/` found none missing. The orchestration pattern, `skill-recovery.md`, `review-fix-loop.md`, `personas.md` and `rubric.md` are also readable in the installed copy.
  **Not verified:** whether installed contents match main; the research doc notes they can lag.
- **Claim:** The new wording is pinned, and the pins pass at this commit.
  **Location:** `test/skills/subagent-context-delivery.bats`
  **Evidence:** executed
  **Verified:** all 9 cases pass, including the five new ones.
  **Not verified:** that the five fail on the old text (the research doc's claim; I did not re-run it).
  **route: code-fact-check**

The fallback rule is not endorsed, because it has untested bypass candidates.

### Primitive sweep

Primitive: a file handed to an agent as instructions

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| code-review Stage 1 steps 1-2 | S1 | says installed, links the rule | Findings 1, 2 (linked files) |
| code-review Stage 2 steps 1-2 | S1 | says installed, links the rule | Findings 1, 2 |
| code-review Stage 2.5 step 3 (`:1070`) | S1 | says installed; "same mechanics as a Stage-1 replicate" | cleared: inherits Stage 1's steps. A rule link is optional |
| draft-review Stage 1 step 2 | S1 | says installed, links the rule | Findings 1, 2 |
| draft-review Stage 2 step 2 | S1 | says installed, links the rule | Findings 1, 2 |
| Orchestrator's own linked files (both skills) | S1 | "open your own there" | Finding 1 on a host with no install |
| Fallback order (both skills) | S2, S3, S4 | disclosure line | Findings 1, 3 |

## Untested bypass candidates

All three depend on how a model reads the prose, and I may not start agents to try them.

- A loop that reads the checkout's `skills/code-review/SKILL.md` as a file and so follows the branch's version of this rule (the research doc says no text here can reach it).
- An agent that follows a linked file's own relative link (`../../workflows/…`). The rule's list omits `workflows/`, though the installed copy resolves it.
- An orchestrator that pastes a skill's contents instead of giving its path. The paste exception does not say which copy to paste from.

### Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| 1 | Fallback does not cover linked files | Medium | B2, B3 | `skills/code-review/SKILL.md:45-55` | Medium |
| 2 | Dispatch clause drops the list | Low | B2 | `skills/code-review/SKILL.md:491` | Medium |
| 3 | Last fallback step meets H1 by disclosure only | Low | B3 | `skills/code-review/SKILL.md:49-55` | High / Medium |
| 4 | Hostile-loop mechanisms | Informational, out of scope (S1) | B1, B3 | `skills/code-review/SKILL.md:41-55` | High |

### Overall Assessment

The change improves the security posture. On a host with installed skills, both review skills now point every dispatch at a copy the branch cannot edit, and the old wording that offered the checkout is gone. The issues are wording gaps, fixable in place, with no architectural problem. The most important one is Finding 1: say where linked files come from when there is no installed copy, and have the disclosure line cover them. No High or Critical findings within the code paths read; endorsement claims marked for routing are pending execution verification.

## Goal-Alignment Note

- **Success criterion:** "a markdown security review, structured per the security-reviewer skill, returned as your final message."
- **Answered:** whether a branch can still supply its own reviewers' rules. On an installed host, no dispatch step in the two skills now points at the checkout. Without an install it can, with disclosure for `SKILL.md` files but not for their linked files. I also weighed the fact-check escalations: `:491` should be fixed (Finding 2), the `:1070` link is optional, and adding `workflows/` to the list is a cheap improvement but not a finding.
- **Out of scope:** hostile-loop mechanisms (S1); `scripts/build-loop.sh`, `chat-synthesis.md` and the router skills, which the brief excludes or the research doc lists for later; whether models obey the wording.
- **Escalate:** the build loop's prompt names `skills/code-review/references/rubric.md` by a relative path, which in a worktree is the branch's copy (the research doc's item 3, which I did not re-check). It is an H1 gap this branch may not fix, so it needs its own roadmap item.
