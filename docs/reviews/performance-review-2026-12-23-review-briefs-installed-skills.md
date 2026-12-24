Commit: 175b3e74

# Performance Review: fix/review-briefs-installed-skills

**Scope:** full branch vs main (two skill files, `rubric.md`, one bats file, the count recipe in the research doc)
**Date:** 2026-12-23
**Based on:** `shared4.md` and its Stage 1 fact-check summary (k=3, 24 claims). I followed the installed `/home/node/.claude/skills/performance-reviewer/SKILL.md`.

### Data Flow and Hot Paths

Nothing here is a request path. The costs are:

- **Orchestrator context (warm).** Each skill file is read once per review and stays in context for later turns.
- **Dispatch prompts (warm).** One extra sentence per agent.
- **Bats file (cold).** All 9 cases passed in 1.4 s wall.
- **Count recipe (cold).** Meant to be run once, a month after release. I ran it over this container's 2,260 recent transcripts (3.2 GB, largest 24 MB). It took 17.2 s with a 94 MB peak RSS and exited 0. It returned 1,596 installed, 126 worktree, 6 other and 13 transcripts. The doc says 1,586 installed; I did not trace the extra 10, but later dispatches would raise that count.

File growth, measured with `wc` against the merge base:

| File | Base bytes | Head bytes | Growth |
|---|---|---|---|
| `skills/code-review/SKILL.md` | 112,146 | 113,786 | +1,640 (1.5%) |
| `skills/draft-review/SKILL.md` | 41,878 | 43,628 | +1,750 (4.2%) |
| `skills/code-review/references/rubric.md` | 44,486 | 44,801 | +315 (0.7%) |

At a rough 4 bytes per token (an assumption, not a tokenizer count), that is about 410, 440 and 80 tokens.

### Findings

#### 1. The linked-files clause, read literally, sends agents to paths that do not exist

**Severity:** Low
**Location:** `skills/code-review/SKILL.md:491-492`, `:916-917`; `skills/draft-review/SKILL.md:194-195`, `:259-260`
**Move:** Count the hidden multiplications
**Classification:** Micro (a wasted lookup) / warm path (once per dispatched agent)
**Confidence:** Medium. The wording gap is fact-checked; how often agents take it literally is not measured.
**Baseline:** no baseline available — flagged as speculative
**Legibility-target:** for-orchestrator-synthesis

**Evidence:**
```
Tell it that files the
   skill links to or names come from the installed copy too.
```

Fact-check claim 18 found that this clause drops the rule section's list (`references/`, `personas.md`, `patterns/`, `guides/`). It therefore also covers project files such as `docs/reviews/hallucination-patterns.md`, which have no installed copy. An agent that obeys literally spends a failed read, and perhaps a search, on each such file. This multiplies by agent count: three fact-check replicates plus each critic. The token cost per miss is small. The larger risk is that an agent skips the project file, which is a correctness matter for the orchestrator.

**Recommendation:** Name the folders in the clause, for example "files under `references/`, `patterns/` and `guides/` that the skill links to". Any rewording must also update the bats case that pins the phrase (`test/skills/subagent-context-delivery.bats`, "every dispatch step that hands over a skill file says installed").

#### 2. The rule adds a small standing context cost to every review

**Severity:** Informational
**Location:** `skills/code-review/SKILL.md:39-56`; `skills/draft-review/SKILL.md:32-49`
**Move:** Find the work that moved to the wrong place
**Classification:** Micro (fixed size) / warm path (once per review, then resident)
**Confidence:** High on size; Low on effect
**Baseline:** 112,146 bytes for `skills/code-review/SKILL.md` at the merge base, measured with `wc -c`
**Legibility-target:** for-orchestrator-synthesis

**Evidence:**
```
**No installed copy** (skills not installed on this host, or a skill the branch adds): take the
first that exists of the path the user or this session gives for that skill, the file beside the
```

The fallback paragraph is loaded on every review, though it applies only when an installed file is missing. The whole change adds 1.5% to `code-review` and 4.2% to `draft-review`, and it does not grow with diff size. Moving the paragraph to a reference file would save little and would add a read exactly when the installed files are missing.

**Recommendation:** No change needed.

### Endorsements (evidence-gated)

- The recipe iterates each transcript line by line and skips lines without `"tool_use"` before parsing JSON. `[read: docs/working/research-2026-12-23-review-briefs-installed-skills.md:122-132]`
- The recipe's whole-file read is inside the loop over `where`, the transcripts that named a worktree's copy. `[read: docs/working/research-2026-12-23-review-briefs-installed-skills.md:145-149]`
- The dispatch steps still hand skill files over by path, with pasting as the exception, so skill contents are not routinely duplicated in the orchestrator's prompts. `[read: skills/code-review/SKILL.md:485-492]`

### Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | Linked-files clause can cause wasted lookups | Low | `skills/code-review/SKILL.md:491` and three more steps | Medium |
| 2 | Small standing context cost per review | Informational | `skills/code-review/SKILL.md:39`, `skills/draft-review/SKILL.md:32` | High (size) |

### Overall Assessment

I found no performance reason to hold the merge. The added text is a fixed cost of 1.5% and 4.2% per skill file, and the bats file and recipe are cheap at today's data size. Finding 1 is the one worth acting on. It can be fixed in place, and its main weight is correctness rather than tokens. No further profiling is needed.

## Goal-Alignment Note

- **Success criterion:** "a markdown performance review, structured per the performance-reviewer skill, returned as your final message."
- **Answered:** token and context growth, dispatch fan-out cost, bats runtime, and the count recipe's time and memory on real data.
- **Out of scope:** the correctness of the fallback order, the security of the rule, and the accuracy of the research doc's counts and wording (fact-check claims 4, 9, 10 and 11).
- **Escalate:** the wording of the linked-files clause (finding 1, fact-check claim 18) should be decided before merge, as the fact-check already asks.
