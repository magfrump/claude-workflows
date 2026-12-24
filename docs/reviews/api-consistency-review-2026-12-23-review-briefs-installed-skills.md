Commit: 175b3e74

# API Consistency Review — fix/review-briefs-installed-skills

**Scope:** full branch diff vs main. The "API" is the instruction contract of `skills/code-review` and `skills/draft-review`.
**Date:** 2026-12-23
**Based on:** the Stage 1 code-fact-check results in shared4.md (k=3, 24 claims), not re-verified. I ran `test/skills/subagent-context-delivery.bats`: 9 of 9 pass.

### Baseline Conventions

- **One owner per rule.** A rule is stated once and other places link to it (for example "Both rules are owned by SKILL.md", `references/rubric.md`).
- **Format owners.** `references/rubric.md` and `references/chat-synthesis.md` own the two deliverable formats of code-review ("Edit here, not in the skill"). draft-review keeps both formats inline.
- **Machine-visible rubric lines** have the form `Label: value`: `Commit:`, `Fact-check runs:`, `Scan:`.
- **Skill files name two kinds of path.** Instruction files belong to the skill (`references/`, `personas.md`, `../../patterns/`). Project data belongs to the reviewed repo (`docs/reviews/…`, `docs/constraints.md`, `docs/UI_LAYOUT_GUIDELINES.md`).
- **Trusted copies.** Step 3.5 already runs the installed override-log script, never the branch's. The security-reviewer reads `docs/constraints.md` from the target branch, never from the reviewed one.

### Name-Pattern Audit

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `### Which copy an agent follows` (anchor `#which-copy-an-agent-follows`) | section / link target | `Output Locations`, `Inline shared-context prefix`, `Dispatch goal preamble` | `skills/{code-review,draft-review}/SKILL.md` | Consistent: descriptive heading, same name in both skills, linked by anchor |
| `Skill file: <name> from <path>, not installed` | rubric, plan and chat line | `Fact-check runs:`, `Scan:`, `Commit:` | `skills/code-review/references/rubric.md` | Consistent: `Label: value`, no collision with an existing label |
| `; the branch could have edited it` | line suffix | `Scan: full read (<reason>)` | `skills/code-review/references/rubric.md` | Acceptable: fixed wording, same in both skills |

### Findings

#### 1. The dispatch clause is wider than the rule it passes on, and conflicts with paths the critics must read from the project

**Severity:** Inconsistent
**Location:** `skills/code-review/SKILL.md:491-492`, also `:916-917`; `skills/draft-review/SKILL.md:194-195`, `:259-260`
**Move:** #3 consumer contract, #7 asymmetry
**Evidence:**
> Tell it that files the
> skill links to or names come from the installed copy too.

The rule itself (`skills/code-review/SKILL.md:45`) has a list:
> The files a skill links to or names (`references/`, `personas.md`, `patterns/`, `guides/`) come

Consumers that name project files:
> Before checking any claims, read `docs/reviews/hallucination-patterns.md` if it exists. (`skills/code-fact-check/SKILL.md:57`)

> for a project-local UI guidelines document (e.g., `docs/UI_LAYOUT_GUIDELINES.md`) (`skills/ui-visual-review/SKILL.md:56`)

> ls docs/reviews/security-review-*.md 2>/dev/null (`skills/architecture-review/SKILL.md:209`)

**Confidence:** High that the texts conflict; Medium that an agent would follow the wide reading.
**Legibility-target:** for-author

The dispatched agent sees only the clause, not the rule's list. Taken literally, the clause sends project files to `$HOME/.claude/`, where there is no `docs/` link. Two of the three reads above are guarded by "if it exists" or `2>/dev/null`, and the third is an "if one exists" check. The failure would therefore be silent: no known-hallucination list, no project UI authority, no security cross-reference. The security-reviewer's `docs/constraints.md` rule gives a third source (the target branch), which the clause also contradicts. This supports fact-check claim 18.

**Recommendation:** Use one bounded clause in all four steps, such as "the skill's own instruction files (`references/`, `personas.md`, `patterns/`, `guides/`, `workflows/`) come from the installed copy; `docs/` paths are the project's". Update the pinned phrase in the bats case with it.

#### 2. The fallback covers the skill file but not the files it links to

**Severity:** Inconsistent
**Location:** `skills/code-review/SKILL.md:45-52`; `skills/draft-review/SKILL.md:38-45`
**Move:** #7 asymmetry, #8 absent-value contract
**Evidence:**
> from the installed copy too, under `$HOME/.claude/`: tell each agent so in its prompt, and open
> your own there.

> first that exists of the path the user or this session gives for that skill, the file beside the
> copy of this skill that this session loaded, and, in claude-workflows only, the checkout's.

**Confidence:** High on the gap; Medium on impact.
**Legibility-target:** for-author

On a host with no installed skills, the fallback finds a `SKILL.md`. The linked-files sentence and the four dispatch clauses still point to `$HOME/.claude/`, which does not hold them. `ai-personas-critique` needs its catalog ("Read `personas.md` in this skill's own directory", `:58`). The orchestrator is told to open its own `references/rubric.md` there too. Before this change, relative links resolved beside whichever copy was in use, so this is a small regression for such hosts, including those set up by `guides/cross-project-setup.md` option B.

**Recommendation:** Add one sentence to the "No installed copy" paragraph: a fallback skill's linked files come from beside that same file, and the dispatch prompt says so instead of "installed".

#### 3. The rule's list of instruction folders omits `workflows/`

**Severity:** Minor
**Location:** `skills/code-review/SKILL.md:45`; `skills/draft-review/SKILL.md:38`
**Move:** #3 consumer contract
**Evidence:**
> The files a skill links to or names (`references/`, `personas.md`, `patterns/`, `guides/`) come

Linked instruction files outside the list:
> (whose exit rule is [review-fix-loop.md's](../../workflows/review-fix-loop.md#exit-conditions-iterations-13)) runs **k=1**. (`skills/code-review/SKILL.md:470`)

**Confidence:** High
**Legibility-target:** for-author

code-review also links `workflows/pr-prep.md` (`:152`), and `fact-check` links `workflows/divergent-design.md` (`:327`). "Links to or names" covers them if the list is only examples, but the text does not say which it is. The loop's exit rule is a rule of the review, so it is what the change means to protect. `~/.claude/workflows` is installed beside the listed folders. If finding 1 is fixed by relying on the list, this omission starts to matter.

**Recommendation:** Add `workflows/` to the list in both skills, in the same edit as finding 1.

#### 4. The chat synthesis is required to carry the line, but neither synthesis format has a place for it

**Severity:** Minor
**Location:** `skills/code-review/SKILL.md:52-54`; `skills/draft-review/SKILL.md:45-47`
**Move:** #7 asymmetry (rubric vs chat)
**Evidence:**
> none does, skip that skill and name the gap. Never use such a file quietly: the plan summary, the chat
> synthesis and the rubric (directly under its `**Scope:**` line) each carry one line per file,

**Confidence:** High
**Legibility-target:** for-orchestrator-synthesis

Both rubric formats and both plan steps now mention the line. The chat formats do not: code-review's `references/chat-synthesis.md`, and draft-review's inline "Structure the chat synthesis as" section (`:375` on). An orchestrator writing from the format at Stage 3 can miss it. `chat-synthesis.md` is out of scope by the brief, and the research doc lists it as item 4. draft-review's synthesis section is in a file this branch edits and is not listed there.

**Recommendation:** In draft-review, name the line under `### Coverage and Escalations`. For code-review, keep the follow-up for `chat-synthesis.md`.

#### 5. The Stage 2.5 dispatch neither links the rule nor passes on the linked-files clause

**Severity:** Informational
**Location:** `skills/code-review/SKILL.md:1069-1070`
**Move:** #7 asymmetry between dispatch steps
**Evidence:**
> 3. **Dispatch one fact-check agent** — same mechanics as a Stage-1 replicate: give it
>    the installed `code-fact-check` skill file by path, deliver the review material per Step 1's conditional

**Confidence:** High
**Legibility-target:** for-orchestrator-synthesis

The other dispatch steps link the rule. This one relies on "same mechanics as a Stage-1 replicate", which does bring in Stage 1 steps 1 and 2. That fits the repo's one-owner convention, so no change is needed. The research doc's "every dispatch step links it" is what is inaccurate (fact-check claim 11).

**Recommendation:** Correct the research doc sentence, or add the link here. Either is enough.

### What Looks Good

- The two skills use the same heading, anchor, fallback order and line wording. They differ only where the formats differ (`**Scope:**` vs `**Draft:**`), which respects the header split that `test/skills/draft-review-format.bats` checks.
- The rubric addition is backward compatible. The line appears only on a fallback, sits below the parsed first lines, and is neither a table row nor an attempt at `Fact-check runs:` as the header of `scripts/lib/rubric-check.sh` defines one.
- The "installed, never the branch's" shape matches Step 3.5's existing rule for the override-log script.
- Paste stays the exception, so agents that cannot reach the path keep their contract.

### Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---|---|---|---|
| 1 | Dispatch clause wider than the rule; conflicts with project-file reads | Inconsistent | `skills/code-review/SKILL.md:491` + 3 steps | High / Medium on effect |
| 2 | Fallback does not cover linked files | Inconsistent | `skills/code-review/SKILL.md:45-52`, `skills/draft-review/SKILL.md:38-45` | High / Medium on impact |
| 3 | Folder list omits `workflows/` | Minor | `skills/code-review/SKILL.md:45`, `skills/draft-review/SKILL.md:38` | High |
| 4 | Chat formats have no place for the required line | Minor | `skills/code-review/SKILL.md:52-54`, `skills/draft-review/SKILL.md:45-47` | High |
| 5 | Stage 2.5 relies on Stage 1 for the rule | Informational | `skills/code-review/SKILL.md:1069-1070` | High |

### Overall Assessment

The change fits the repo's conventions, and nothing in it breaks an existing consumer on a host with the skills installed, apart from the ambiguity in finding 1. The main path (installed file, by path, rule linked) is clear and the same in both skills. The weak spot is the one sentence about linked files: too wide where agents receive it, and silent on the fallback case. Findings 1 to 3 can be fixed together with a small wording change to that sentence, its four copies and the matching test phrase. I would make that edit before merge.

## Goal-Alignment Note

- **Success criterion:** a markdown API consistency review, structured per the api-consistency-reviewer skill, returned as your final message.
- **Answered:** yes. I followed the installed skill file.
- **Out of scope:** the content of `chat-synthesis.md`, `scripts/build-loop.sh`, `workflows/parallel-worktrees.md`, `skills/dev-cycle/SKILL.md` and `docs/failure-patterns.md` (excluded by the brief); the router skills that offer this repo's own workflow files (research doc, search item 1). I did not test how an agent actually reads the finding 1 clause; that effect is inferred from the text.
- **Escalate:** decide on the finding 1 wording before merge, and fix findings 2 and 3 in the same edit. Keep a follow-up for `chat-synthesis.md` (finding 4).
