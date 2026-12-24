Commit: 325e6608

# Security Review — fix/review-briefs-installed-skills

**Scope:** `git diff main...HEAD` (4 files; two skill texts, one bats file, one research doc)
**Date:** 2026-12-23
**Based on:** `docs/reviews/code-fact-check-report-2026-12-23-review-briefs-installed-skills.md` (k=1), as summarized in the shared context

Commit: 325e6608

## Trust Boundary Map

```
B1 (moved): [skill file in the branch/checkout]        → [dispatch step names the installed path] → [reviewer agent's instructions]
B2 (moved): [files a skill points to: links, bare paths] → [resolved against skill file or cwd]      → [reviewer agent's instructions]
B3 (new):   [checkout's skills/<name>/SKILL.md]        → [no-installed-copy fallback + disclosure] → [reviewer agent's instructions]
B4:         [skill text edited later]                  → [bats pins]                               → [rule still in force]
```

```
S1: branch/checkout skill files     — runtime-mutable — UNTRUSTED as agent instructions; trusted as review material
S2: $HOME/.claude/skills            — deploy-time     — trusted as instructions (resolves to root-owned /opt/claude-workflows/skills; not writable by uid node, checked)
S3: ~/.claude/skills symlink itself — runtime-mutable — node-owned, so repointable; trusted only under S1 (no hostile loop)
S4: another repo's checkout         — request-time    — UNTRUSTED as agent instructions (outside party's text)
S5: bare repo-relative paths inside skill text — resolved at the agent's cwd, usually the worktree — UNTRUSTED as instructions
```

A sub-agent's instruction file works like an exec sink: whatever it contains steers a general-purpose agent with shell and write tools. The diff moves that load from "either copy" to the root-owned copy, as H1 asks. It also adds a disclosed fallback path. The remaining exposure is in the fallback's scope and in files a skill names without linking.

## Findings

#### 1. The fallback now follows any repo's own `skills/<name>/SKILL.md`, where the old text skipped the critic

**Severity:** Medium
**Location:** `skills/code-review/SKILL.md:48-52`, `skills/code-review/SKILL.md:204`; same in `skills/draft-review/SKILL.md:40-44`, `:91`
**Boundary:** B3
**Move:** 5 (invert the access control model)
**Evidence:**
> **No installed copy** (skills not installed on this host, or a skill the branch adds): use the file
> beside the copy of this skill that this session loaded, or else the checkout's, and never quietly.

> (If a listed skill's `SKILL.md` exists in neither copy, skip it and note the gap in your plan summary.

On main, line 189 reads "(If a listed skill's `SKILL.md` doesn't exist, skip it and note the gap in your plan summary." The old introducing line offered the repo's copy only "inside claude-workflows".
**Confidence:** Medium. The text is unambiguous. Reaching it needs an installed set that lacks the named skill (a partial or older install, or a critic named with `--include`) and a reviewed repo with a file at that path.
**Legibility-target:** for-author

The new last resort is not limited to claude-workflows. When someone reviews an outside party's repo and the named skill is missing locally, the orchestrator is told to hand that repo's `skills/<name>/SKILL.md` to a tool-enabled agent as its instructions. Before this change it skipped the critic. S1 keeps outside parties' text in scope, and H2 says degradation "only ever narrows access"; this widens it. Naming the file in the plan summary does not stop the dispatch, and nobody may be reading in /away mode.

**Recommendation:** Limit "or else the checkout's" to claude-workflows itself; in any other repo, skip the critic and name the gap. Criterion 3 still holds, because "beside the copy of this skill that this session loaded" already serves a host with no `~/.claude/skills`.

#### 2. The linked-files rule misses files the skills name by bare path, and no dispatch step carries it

**Severity:** Medium
**Location:** `skills/code-review/SKILL.md:45-46`, `:54`, `:909-913`; `skills/draft-review/SKILL.md:37-38`, `:46`
**Boundary:** B2
**Move:** 2 (implicit sanitization assumption)
**Evidence:**
> follows. The files a skill links to (`references/`, `../../patterns/`) come from the installed copy too:
> tell each agent to open them relative to its skill file, and open your own the same way.

> \> On bad output, see guides/skill-recovery.md

**Confidence:** Low. The mechanism is concrete, but the guide is read only "on bad output", and I found no recorded case.
**Legibility-target:** for-author

There are two gaps:
- **Bare paths.** All 19 review-family skills I searched carry `guides/skill-recovery.md` as plain text, not a link. An agent whose commands start in the worktree resolves it to the branch's copy. Opened "relative to its skill file" it does not exist either (`skills/<name>/guides/…`). That guide tells the reader to narrow scope, strip fact-check input or substitute another critic, so it does shape a review.
- **Dispatch steps.** The instruction to tell each agent about linked files sits only in the rule section. The numbered "you MUST" lists that orchestrators copy into briefs do not repeat it. The research doc records 11 of 1,565 agents opening the checkout's `patterns/orchestrated-review.md`.

An honest branch that edits a guide or pattern is enough to trigger this; it needs no hostile loop. Reading `floor()` and `truthrule()`, I saw no rule that names `guides/`, `patterns/` or `references/`, so the self-merge floor does not obviously cover them as it does `SKILL.md`.

**Recommendation:** Change "links to" to "links to or names (`guides/`, `patterns/`, `workflows/`, `references/`)" and say those resolve under `$HOME/.claude/`. Add a short clause to each path-giving dispatch step: "and to open the files it names from the installed copy".

#### 3. The pins do not detect the rule being weakened

**Severity:** Low
**Location:** `test/skills/subagent-context-delivery.bats:80-122`
**Boundary:** B4
**Move:** 11 (enumerate bypasses)
**Evidence:**
> run grep -oE -i "the repo's .?skills/.? inside claude-workflows|skill file (as )?this session loaded" <<< "$flat"

**Confidence:** High (executed in a scratch copy; the unmodified text passed first)
**Legibility-target:** for-author

Three separate edits each left all 8 cases green:
- **A:** adding "When working inside claude-workflows, the checkout copy is fine too." to the code-review rule.
- **B:** deleting "tell each agent to open them relative to its skill file, and open your own the same way." from both skills.
- **C:** swapping the fallback order so the checkout comes first, in both skills.

B and C confirm by execution two of the four parts in fact-check Claim 19. This is a regression risk, not a present hole, so it is rated Low. A cannot be fully closed by a phrase test.

**Recommendation:** Pin B's sentence and the fallback order with two more `want` strings. Do not chase paraphrases.

#### 4. H1 is missing from the constraints the fallback design was judged against

**Severity:** Informational
**Location:** `docs/working/research-2026-12-23-review-briefs-installed-skills.md:51-61`
**Boundary:** B3
**Move:** 5
**Evidence:**
> Hard constraints: H2 (a gap is named, never silent) and the brief's criterion 3 (a host without the installed skills still works).

**Confidence:** High on the omission; Medium that it would change the choice
**Legibility-target:** for-orchestrator-synthesis

The options table has no H1 column. It rejects "copy the file from the target branch" partly on S3, a soft line, although that is the only non-refusing option that keeps the branch from supplying its reviewer's rules inside claude-workflows. The brief's criterion 3 accepts using the branch's file when that is disclosed, so this is a gap in the record and not a violation. The disclosure is also prose only: `references/rubric.md`, the template read when the rubric is written, has no slot for the fallback line, so it is easy to omit.

**Recommendation:** Add H1 to that paragraph and say criterion 3 is why the residual is accepted. Optionally, inside claude-workflows, prefer `git show main:skills/<name>/SKILL.md` over the checkout; the security critic's dispatch step already reads `docs/constraints.md` that way.

#### 5. The build loop's prompt still points at a rubric file in the reviewed worktree (existing, not in this diff)

**Severity:** Informational for this diff
**Location:** `scripts/build-loop.sh:2478` (line per fact-check Claim 7b; I read the enclosing `loop_prompt`)
**Boundary:** B2
**Move:** 1 (trace the trust boundaries)
**Evidence:**
> Each pass adds its count to your rubric's "Fact-check runs:" line (skills/code-review/references/rubric.md)

**Confidence:** High that the text is there; Medium on its effect
**Legibility-target:** for-orchestrator-synthesis

The prompt also tells the loop to start every command in its worktree, so this path resolves to the branch's copy. That conflicts with the new "open your own the same way". That file also defines severity mapping and which status words close a row. The brief bars editing `build-loop.sh` here.

Relatedly, the new rule cannot reach a loop that reads the checkout's `code-review/SKILL.md` instead of loading the skill. The research doc already lists that.

**Recommendation:** File a follow-up to name the installed path in the prompt. Add line 2478 to the research doc's search list, as Claim 7b asks.

#### 6. The `~/.claude/skills` link is writable by the session user

**Severity:** Informational — out of scope (constraints S1)
**Location:** `skills/code-review/SKILL.md:41`
**Boundary:** B1
**Move:** 4 (time of check to time of use)
**Evidence:**
> Every agent follows the **installed** skill file, `$HOME/.claude/skills/<name>/SKILL.md` with

**Confidence:** High
**Legibility-target:** for-orchestrator-synthesis

The link's target is root-owned, but the link sits in a directory that uid `node` can write. Repointing it takes a deliberately hostile loop. No action needed.

## Untested bypass candidates

- **Paste path:** an orchestrator that pastes a skill because the agent "cannot reach the path" could paste the checkout's text. The rule covers it by implication ("Every agent follows the installed skill file"), but the paste steps do not say which copy. Not tested: it needs a live agent run.
- **Project-scoped skill:** on a host with no `~/.claude/skills`, "the copy of this skill that this session loaded" could itself be the reviewed repo's `.claude/skills/code-review`. The disclosure clause covers it ("if it is in the repo under review"). Not tested: no such host here.
- **Compliance:** whether orchestrators follow the new wording at all. The research doc's recount is the planned measure.

## Endorsement Claims

- **Claim:** In this container, `$HOME/.claude/skills`, and the linked `patterns/` file and `references/rubric.md` reached through it, resolve into `/opt/claude-workflows`, whose `skills/` directory uid `node` cannot write.
  **Location:** `skills/code-review/SKILL.md:41-46`
  **Evidence:** executed
  **Verified:** `readlink -f` on the three paths; `test -w` on `/opt/claude-workflows/skills`; `ls -ld` shows root ownership, mode 0555.
  **Not verified:** a bare-host install, where `install.sh` writes copies owned by the user.
  **route: code-fact-check**
- **Claim:** The five places that hand over a skill file in `code-review` and `draft-review` (Stage 1 and Stage 2 in each, plus code-review's Stage 2.5) say "installed".
  **Location:** `skills/code-review/SKILL.md:481`, `:909`, `:1066`; `skills/draft-review/SKILL.md:185`, `:250`
  **Evidence:** executed
  **Verified:** the branch's bats file passes 8 of 8, and I read each step.
  **Not verified:** whether a dispatched agent's brief carries the installed path.
  **route: code-fact-check**

The rule itself is not endorsed as a guardrail, because it has untested bypass candidates.

## Primitive sweep

Primitive: loading a file as agent instructions

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `skills/code-review/SKILL.md:481` (fact-check) | S2 | installed path | cleared |
| `skills/code-review/SKILL.md:909` (critics) | S2 | installed path | cleared |
| `skills/code-review/SKILL.md:1066` (Stage 2.5) | S2 | "installed", no link to the rule | cleared; the test pins the wording |
| `skills/draft-review/SKILL.md:185` (fact-check) | S2 | installed path | cleared |
| `skills/draft-review/SKILL.md:250` (critics) | S2 | installed path | cleared |
| `skills/code-review/SKILL.md:48`, `skills/draft-review/SKILL.md:40` (fallback) | S1, S4 | disclosure only | Findings 1 and 4 |
| Linked files (`references/`, `../../patterns/`, `personas.md`) | S2 | rule section only | Finding 2 (missing from dispatch steps) |
| Bare `guides/skill-recovery.md` | S5 | none | Finding 2 |
| `scripts/build-loop.sh:2478` | S5 | none | Finding 5 (outside the diff) |

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| 1 | Fallback follows any repo's skill file; used to skip | Medium | B3 | `skills/code-review/SKILL.md:48-52` | Medium |
| 2 | Bare-path files not covered; rule not in dispatch steps | Medium | B2 | `skills/code-review/SKILL.md:45-46`, `:54` | Low |
| 3 | Pins miss three weakenings | Low | B4 | `test/skills/subagent-context-delivery.bats:80-122` | High |
| 4 | H1 absent from the fallback's constraints | Informational | B3 | research doc `:51-61` | High |
| 5 | Loop prompt names a worktree rubric path (existing) | Informational | B2 | `scripts/build-loop.sh:2478` | High |
| 6 | Skills link is session-writable (out of scope, S1) | Informational | B1 | `skills/code-review/SKILL.md:41` | High |

## Overall Assessment

The change improves the review's trust boundary: every dispatch step now names a root-owned copy, which is what H1 asks for. No escalation pattern matched, and nothing here needs a redesign. The most important fix is Finding 1, where the new last resort turns "skip a missing critic" into "follow the reviewed repo's file" in any repo. Findings 1 to 3 can be fixed with a few words in each skill and two test strings. I found no other issues within the code paths read; the endorsement claims are pending execution verification by the fact-check stage.

## Goal-Alignment Note
- Success criterion (restated verbatim): a markdown security review, structured per the security-reviewer skill, returned as your final message.
- Answered: yes. The full branch diff was reviewed against H1, H2 and S1.
- Out of scope: deliberately hostile loops (S1, noted once as Finding 6); wording accuracy already covered by the fact-check; whether live orchestrators obey the text.
- Escalate: `scripts/build-loop.sh:2478` needs a follow-up brief, since this branch may not edit it. Whether self-merge should cover `guides/`, `patterns/` and skill `references/` is also worth a look; I read the floor code but did not run it.
