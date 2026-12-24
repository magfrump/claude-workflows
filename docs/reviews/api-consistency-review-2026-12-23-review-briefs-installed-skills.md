Commit: 2ba463f6

# API Consistency Review — fix/review-briefs-installed-skills

**Scope:** `git diff main...HEAD`: the instruction contract of `skills/code-review/` and `skills/draft-review/`
**Date:** 2026-12-24
**Based on:** the k=3 fact-check summary in shared6.md. Its 4 attention items are all in the research doc; none touches the contract.

No Breaking or Inconsistent findings: 3 Minor, 1 Informational. All findings come from reading; I ran no agents or tests.

### Baseline Conventions

- An orchestrator hands each agent an absolute skill path to read whole. Paste is the exception.
- Shared rules are stated once under a heading and linked by anchor from the steps that use them.
- Rubric metadata is `Label: value` lines (`Commit:`, `Fact-check runs:`), with the position stated in prose beside the template.
- `scripts/lib/rubric-check.sh` reads the red and amber tables and the `Fact-check runs:` line. It does not read `**Scope:**` or `Skill file:`.
- A missing listed skill is skipped and the gap is named in the plan summary.
- Installed-copy rules already exist for scripts (code-review Step 3.5, constraints-builder).
- Sections that may be empty render a fixed single line.

### Name-Pattern Audit

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `Skill file: <name> from <path>, not installed` | rubric, plan and chat line | `Commit:`, `Fact-check runs:`, `Scan:` | `skills/code-review/references/rubric.md` | Consistent: sentence-case label, colon, value |
| `### Which copy an agent follows` | section and anchor | `### Inline shared-context prefix`, `### Between-stage status banner` | `skills/code-review/SKILL.md` | Acceptable: phrased as a question, but unique, and the same in both skills |
| "installed" skill file | contract term | "the installed copy at `~/.claude/workflows/…`" | `skills/*/SKILL.md` routers | Consistent |

### Findings

#### 1. draft-review's empty-scan line can drop the required `Skill file:` line

**Severity:** Minor
**Location:** `skills/draft-review/SKILL.md:382-389`
**Move:** #3 consumer contract, #7 asymmetry
**Confidence:** High on the text, Medium on the effect
**Legibility-target:** for-author

**Evidence:**
> Surface the items collected in the Goal-alignment scan above so the user sees coverage limits before reading findings:

> - For each skill file that is not the installed one: its `Skill file:` line (see [Which copy an agent follows](#which-copy-an-agent-follows)).

> If the scan surfaced nothing, render this section with a single line: "All sub-agents fully addressed their scope; no out-of-scope or escalate items."

The new bullet (added in 9b3ee059) is not a Goal-alignment scan item. On a fallback run where every agent answers `yes`, the scan surfaces nothing, so the text asks for the single line only. The rule at `:47` says the chat synthesis must carry the line. The plan summary and rubric still disclose it, so the disclosure is weakened, not lost.

**Recommendation:** Change the condition to "If the scan surfaced nothing and every skill file was the installed one", or say the `Skill file:` line is added either way. The `chat-synthesis.md` follow-up should avoid the same trap, since its line 39 has the same wording.

#### 2. A skill path the user gives counts only when no installed copy exists

**Severity:** Minor
**Location:** `skills/draft-review/SKILL.md:43-46` against `:101`; same rule at `skills/code-review/SKILL.md:50-53`
**Move:** #3 consumer contract (narrowed input)
**Confidence:** Medium
**Legibility-target:** for-author

**Evidence:**
> **No installed copy** (skills not installed on this host, or a skill the branch adds): take the first that exists of the path the user or this session gives for that skill

> **User instructions always take priority.** If the user specifies which critics to use […], follow their instructions exactly. [excerpt; the sentence's examples are cut]

The user's path is offered only inside the fallback, and the rule opens with "Every agent follows the **installed** skill file". So a user who explicitly names another copy of an installed skill is overridden, for example to try a changed critic. The same applies to a project that vendors a customised skill as `guides/cross-project-setup.md` section B describes, on a host that also has the installed set. On main the dispatch steps said "this session loaded", which left room for both. Ignoring a vendored copy fits the goal. Ignoring an explicit user path looks unintended, and the text does not say which holds.

**Recommendation:** Add one clause: either an explicit path from the user wins and gets the `Skill file:` line, or it does not and the run says so.

#### 3. "Skip that skill" now also covers the mandatory fact-checker in draft-review

**Severity:** Minor
**Location:** `skills/draft-review/SKILL.md:45-46` against `:16` and `:597`
**Move:** #4 error consistency
**Confidence:** Medium
**Legibility-target:** for-author

**Evidence:**
> If none does, skip that skill and name the gap.

> **Required (always run):**

> - **Always run fact-checking first.** Even if the user only asks for critic perspectives.

On main, draft-review's skip rule covered only "a listed critic skill file". The new section covers any skill, including `fact-check`, the source of the rubric's factual red rows. Without it, the text does not say whether the run stops or the rubric can still pass. code-review had this ambiguity already ("If a listed skill's `SKILL.md` doesn't exist"), so it is new only in draft-review. It arises only when no candidate path exists.

**Recommendation:** Say what a missing required skill does: stop, or record the gap in the rubric and do not report a pass.

#### 4. code-review's chat format has no slot for the line; draft-review's does

**Severity:** Informational
**Location:** `skills/code-review/references/chat-synthesis.md:28-39`; rule at `skills/code-review/SKILL.md:54-56`
**Move:** #7 asymmetry
**Confidence:** High
**Legibility-target:** for-orchestrator-synthesis

**Evidence:**
> the plan summary, the chat synthesis and the rubric (directly under its `**Scope:**` line) each carry one line per file

`chat-synthesis.md` is loaded at Stage 3 as the chat format and does not mention the line. The brief puts that file out of scope, and the research doc already lists the gap (search item 4). No action on this branch.

**Recommendation:** Keep it as a follow-up and fix it together with finding 1's wording.

### What Looks Good

- **Dispatch steps agree.** All four main steps (fact-check and critics, in both skills) say "installed", link the rule and pass on the same own-files clause. Stage 2.5 says "installed" and inherits the rest through "same mechanics as a Stage-1 replicate".
- **The own-files list fits what I checked.** `patterns/`, `personas.md` and `references/` are used by the dispatched skills, and `patterns/` and `guides/` resolve under `~/.claude/`. My search of the dispatched skills for backticked `scripts/`, `test/` or `hooks/` paths found none, so omitting `scripts/` leaves no gap there.
- **The `docs/` carve-out matches its consumers.** `code-fact-check` reads `docs/reviews/hallucination-patterns.md` from the project, and `security-reviewer` reads `docs/constraints.md` as of the target branch.
- **The rubric addition is backward compatible.** The line is optional and appears only on fallback. It sits below the lines whose position is fixed, and `rubric-check.sh` does not read it. The template and its worked example need no change.
- **Per-skill differences are deliberate.** `**Scope:**` against `**Draft:**` follows each rubric's own header, which `draft-review-format.bats` depends on.

### Summary Table

| # | Finding | Severity | Location | Confidence | Legibility-target |
|---|---|---|---|---|---|
| 1 | Empty-scan line can drop `Skill file:` | Minor | `skills/draft-review/SKILL.md:382-389` | High / Medium | for-author |
| 2 | User-given path counts only without an installed copy | Minor | `skills/draft-review/SKILL.md:43-46`, `skills/code-review/SKILL.md:50-53` | Medium | for-author |
| 3 | Skip rule covers the mandatory fact-checker | Minor | `skills/draft-review/SKILL.md:45-46` | Medium | for-author |
| 4 | code-review chat format has no slot for the line | Informational | `skills/code-review/references/chat-synthesis.md:28-39` | High | for-orchestrator-synthesis |

### Overall Assessment

The change is consistent with the two skills' conventions and breaks no consumer I found. The normal path, with installed skills present, is stated the same way at every dispatch point. Findings 1 to 3 are edge cases of the fallback or of an explicit user path, and each can be fixed with a clause in place. In 9b3ee059, the own-files and `docs/` wording holds up; its one contract defect is finding 1.

## Goal-Alignment Note
- Success criterion (restated verbatim): a markdown API consistency review, structured per the api-consistency-reviewer skill, returned as your final message.
- Answered: yes. Both orchestrator skills, the rubric format, the dispatch steps and their consumers were checked.
- Out of scope: the accuracy of the research doc's counts (fact-check owns it); exploitability of the fallback order (security-reviewer); edits to `chat-synthesis.md`, `scripts/build-loop.sh` and the other files the brief excludes.
- Escalate: nothing blocking. Finding 4 belongs with the follow-up already listed in the research doc.
