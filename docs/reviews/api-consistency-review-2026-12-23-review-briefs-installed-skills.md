Commit: 325e6608

# API Consistency Review — fix/review-briefs-installed-skills

**Scope:** full branch diff `main...HEAD` (4 files). The "API" is the instruction contract of `skills/code-review/SKILL.md` and `skills/draft-review/SKILL.md`.
**Date:** 2026-12-23
**Based on:** the Stage 1 fact-check summary in `shared2.md` (k=1; no Incorrect or Stale claims). I did not re-verify its claims.

This was a reading review. I ran no tests.

### Baseline Conventions

- **Agents get a skill file by absolute path.** Each reads the whole file itself, and pasting is the exception. Both skills state this in the dispatch steps and in a closing reminder.
- **Machine-independent copies are named "the installed copy".** They are never the reviewed branch's own. Precedents are `code-review` Step 3.5 (`never the reviewed branch's own scripts/ copy`) and `constraints-builder` step 3 (`Never run a copy from the target repo's tree`, with a disclosed exception).
- **A rule is stated once and linked by anchor.** Examples are "Why three" and "Per-review names".
- **The rubric format belongs to the template.** `references/rubric.md` says "Edit here, not in the skill" and "Use this exact format". `draft-review` embeds its own template under "Use this exact format". Required one-line records have a literal form: `Commit:`, `Fact-check runs:`, `Scan:`.
- **Each skill has a "tell the user" step** that lists what the plan summary holds: `code-review` Step 7 and `draft-review` Step 4.

### Name-Pattern Audit

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `### Which copy an agent follows` (same text and anchor in both skills) | section heading / link target | `Dispatch goal preamble`, `Between-stage status banner`, `Per-review names` | `skills/draft-review/SKILL.md`, `skills/code-review/SKILL.md` | Consistent. Sentence case, unique per file, same name in both siblings. |
| "installed skill file" / "installed copy" | term | "the installed copy" | `skills/code-review/SKILL.md:190`, `skills/constraints-builder/SKILL.md` step 3, `skills/pr-prep/SKILL.md:19-22` | Consistent. |
| "neither copy" | term | "installed copy", "the checkout's" | `skills/code-review/SKILL.md:204`, `skills/draft-review/SKILL.md:91` | Inconsistent with the rule it depends on, which has three locations (Finding 3). |
| Fallback line in the rubric (no name or literal form given) | rubric field | `Scan:`, `Fact-check runs:`, `Commit:` | `skills/code-review/references/rubric.md:122,133` and its header rules | Inconsistent. Its siblings have an exact form (Finding 1). |

### Findings

#### 1. The required fallback line in the rubric has no literal form, and neither rubric template mentions it

**Severity:** Inconsistent
**Location:** `skills/code-review/SKILL.md:50-52`, `skills/draft-review/SKILL.md:42-44`; templates at `skills/code-review/references/rubric.md:61-69` and `skills/draft-review/SKILL.md:463-468`
**Move:** #2 (naming), #3 (consumer contract)
**Confidence:** High on the gap, Medium on its practical effect
**Legibility-target:** for-author

Precedent: one-line rubric records with an exact literal form (`Scan: pre-filter, <N> of <M> rows`, `Fact-check runs: N, N, ...`) used in `skills/code-review/references/rubric.md`

**Evidence:**
```
Say in the plan summary, the rubric (one line under its `**Scope:**` line) and the chat synthesis
which file each such agent followed and, if it is in the repo under review, that the branch could
have edited it.
```
(`skills/code-review/SKILL.md:50-52`)
```
Extracted from the skill body 2026-09-11 (prompt audit F8). Edit here, not in the skill.
```
(`rubric.md:5`)
```
**Use this exact format.** A worked example of the format below, kept in sync with it, is
```
(`rubric.md:61`; truncated, the sentence goes on to name the fixture)
```
The `Scan:` line stays either way and has exactly two forms: `Scan: pre-filter, <N> of <M> rows`
```
(`rubric.md:133`; truncated, the second form follows)

The new line is a conditional part of the rubric format, but only the skill body defines it. An orchestrator opens `rubric.md` at Stage 3 and is told to use that exact format, which has no such line. The line is therefore easiest to lose in the one case it exists for. `draft-review` has the same gap inside a single file.

The research doc's follow-up count also asks a reader to check "whether its rubric carries the fallback line". With no fixed prefix, that cannot be searched for.

There is also a small placement clash. `rubric.md:245` already puts the Carried forward section "directly under the status line", and the status line is the same line as `**Scope:**`.

The research doc explains why a normal run gets no "installed" line. It does not explain leaving the fallback line out of the templates.

**Recommendation:** Give the line one literal form in the rule, for example `Skill files: <name> from <path> (not installed; the branch could have edited it)`. Add one sentence about it beside each template, saying it appears only on fallback and sits above any Carried forward section. `rubric.md` is not on the brief's out-of-scope list. The worked-example fixture need not change if the line is described in prose outside the template block.

#### 2. The fallback does not say where to find a user-requested critic that lives outside the installed skills

**Severity:** Minor
**Location:** `skills/code-review/SKILL.md:41,48-49,204,909-911`; `skills/draft-review/SKILL.md:34,40-41,91,250-252`
**Move:** #3 (subtle narrowing of accepted input)
**Confidence:** Medium
**Legibility-target:** for-author

**Evidence:**
```
**No installed copy** (skills not installed on this host, or a skill the branch adds): use the file
beside the copy of this skill that this session loaded, or else the checkout's, and never quietly.
```
(`skills/code-review/SKILL.md:48-49`; truncated, the disclosure sentence follows)
```
If the user references a skill not listed here, they can include it via `--include`.)
```
(`skills/code-review/SKILL.md:204`, end of the line)

On main, the critic step said:
```
1. Give the critic the absolute path of its skill file as this session loaded it (e.g.,
```
(truncated, the example path follows)

Both skills accept critics outside their list. The old wording covered a critic loaded from a plugin cache or from a project's `.claude/skills/`, because it pointed at wherever the session loaded that critic. The new order tries `$HOME/.claude/skills/`, then the directory beside the orchestrator, then "the checkout's". A plugin critic is in none of these. A project critic under `.claude/skills/` matches only if "the checkout's" is read loosely. An orchestrator following the text literally would skip a critic the user asked for.

**Recommendation:** Add one clause for a critic the user names: use the path the session loaded it from, with the same disclosure when that path is inside the reviewed repo. Avoid the phrase "skill file this session loaded", because the new bats case rejects it.

#### 3. "Exists in neither copy" assumes two copies, but the rule names three locations

**Severity:** Minor
**Location:** `skills/code-review/SKILL.md:204`, `skills/draft-review/SKILL.md:91`
**Move:** #2 (naming)
**Confidence:** High
**Legibility-target:** for-author

Precedent: three-step lookup (installed, beside the loaded skill, the checkout's) used in `skills/code-review/SKILL.md:41-49` and `skills/draft-review/SKILL.md:34-41`

**Evidence:**
```
(If a listed skill's `SKILL.md` exists in neither copy, skip it and note the gap in your plan summary.
```
(`skills/code-review/SKILL.md:204`; truncated, the `--include` sentence follows)
```
If a listed critic skill file exists in neither copy, skip it and note the gap in your plan summary.
```
(`skills/draft-review/SKILL.md:91`; truncated, one more sentence follows)

Neither sentence defines or links "copy", and both sit well away from the rule. The preceding text in each names only `skills/<name>/SKILL.md`. A reader could check two places and skip a critic that the third would supply. The fact-check also notes that no test pins this phrase.

**Recommendation:** Write "if [Which copy an agent follows](#which-copy-an-agent-follows) finds no file for a listed skill, skip it…" in both places.

#### 4. The steps that define the plan summary do not mention the disclosure

**Severity:** Minor
**Location:** `skills/code-review/SKILL.md:268-275`, `skills/draft-review/SKILL.md:119-124`
**Move:** #3 (documentation drift inside the contract)
**Confidence:** Medium
**Legibility-target:** for-author

**Evidence:**
```
### Step 7: Communicate the plan
```
(`skills/code-review/SKILL.md:268`; its list covers scope, core critics, contextual critics and agent count)
```
### Step 4: Tell the user
```
(`skills/draft-review/SKILL.md:119`; its list covers critics, agent count and ensemble mode)

The rule requires the fallback to appear in the plan summary, but the lists an orchestrator works from do not include it. There is a mitigating precedent: `code-review` already asks for plan-summary items from elsewhere (`delivery mode:` at line 369, the triage note at line 164). This is therefore a weak spot rather than a break with convention. The chat-synthesis format has the same gap, but the brief bars editing `chat-synthesis.md` here.

**Recommendation:** Add one conditional bullet to each list: "any agent without an installed skill file (see Which copy an agent follows)". List the `chat-synthesis.md` half in the research doc for the dev cycle.

#### 5. The router skills still state the opposite preference inside claude-workflows

**Severity:** Informational
**Location:** `skills/pr-prep/SKILL.md:19-22` and the other router skills (not in this diff)
**Move:** #7 (asymmetry)
**Confidence:** High
**Legibility-target:** for-orchestrator-synthesis

**Evidence:**
```
Read and follow **`workflows/pr-prep.md`** end to end: the installed copy at
`~/.claude/workflows/pr-prep.md`, or this repo's own file when working inside
claude-workflows. Never follow a same-named file that belongs to another project.
```

After this merge, the review skills say "installed, even in claude-workflows" while the routers still offer the repo's own file there. `pr-prep` is the workflow that starts the review, so a loop meets both rules in one run. The research doc already lists this as a wider change, and I agree it does not belong in this branch.

**Recommendation:** No change here. Make sure the item is filed for the dev cycle.

### What Looks Good

- **Both skills carry the rule under the same heading and anchor.** The wording is nearly identical, and the differences fit each skill: `**Scope:**` against `**Draft:**`, and `references/` against `personas.md`. *Verified by reading both sections. Not verified: how an orchestrator behaves when it follows them.*
- **The shared parts of the contract are unchanged.** Agents still get an absolute path, read with the Read tool, and receive pasted text only as an exception. *Verified in the diff hunks and the surrounding steps of both skills.*
- **Linked files resolve from the installed path on this host.** `~/.claude/skills`, `patterns`, `workflows` and `guides` all link into `/opt/claude-workflows`, so `../../patterns/` works from an installed skill file. *Verified for this container only.*
- **The existing `## Dependencies` anchor is kept.** `draft-review` Step 1 still links to it. *Verified by reading.*

### Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | Fallback rubric line has no literal form and is missing from both templates | Inconsistent | `skills/code-review/SKILL.md:50-52`, `skills/draft-review/SKILL.md:42-44` | High / Medium on effect |
| 2 | No lookup route for a user-named critic outside the installed skills | Minor | `skills/code-review/SKILL.md:48-49`, `skills/draft-review/SKILL.md:40-41` | Medium |
| 3 | "Neither copy" against three locations | Minor | `skills/code-review/SKILL.md:204`, `skills/draft-review/SKILL.md:91` | High |
| 4 | Plan-summary steps omit the disclosure | Minor | `skills/code-review/SKILL.md:268-275`, `skills/draft-review/SKILL.md:119-124` | Medium |
| 5 | Router skills state the opposite preference | Informational | `skills/pr-prep/SKILL.md:19-22` | High |

### Overall Assessment

The change is consistent with the repo's contracts, and I found nothing breaking. The main path (installed file, by absolute path, with linked files from the same place) is clear and matches how the repo already treats installed scripts. The weaker part is the fallback path. Its rubric line has no fixed form or place in the templates, its lookup order leaves out critics from other locations, and two sentences describe it with a different number of copies. Findings 1 to 4 can all be fixed in place with a few sentences. Finding 1 is the one worth fixing before merge, because that line is the durable record that a review was not independent of its branch.

## Goal-Alignment Note

- **Success criterion:** a markdown API consistency review, structured per the api-consistency-reviewer skill, returned as your final message.
- **Answered:** yes. The review covers the dispatch contract, the rubric format, the fallback rule and the other skills and workflows that touch the same contract.
- **Out of scope:** security strength of the rule, performance, and test quality beyond noting which wording is unpinned. I did not run the test suite or re-verify the fact-check's claims. Pagination, HTTP errors and idempotency do not apply to this diff.
- **Escalate:** two items need edits outside this branch. The fallback disclosure has no place in `skills/code-review/references/chat-synthesis.md`, which the brief bars from editing (Finding 4). The router skills' "this repo's own file" wording conflicts with the new rule (Finding 5).
