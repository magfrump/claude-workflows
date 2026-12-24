Commit: 2ba463f6

# Performance Review — fix/review-briefs-installed-skills

**Scope:** full branch diff vs main (two orchestrator skills, one rubric reference, five bats cases, one count recipe)
**Date:** 2026-12-24
**Based on:** the Stage 1 fact-check results in shared6.md (27 claims; none of the four open ones concerns performance)

### Data Flow and Hot Paths

- **Skill text:** an orchestrator loads `skills/code-review/SKILL.md` or `skills/draft-review/SKILL.md` once per review session, and the text stays in its context. Sub-agents do not read these files. They get only the one-sentence "own files" instruction in their prompt.
- **Bats cases:** they run once per test-suite run.
- **Count recipe:** it is run by hand, about once, a month after the release.

Nothing here is a per-request path. The costs that matter are orchestrator context and a small addition to each dispatch prompt.

Measured at this commit. Token figures assume 4 bytes per token; I ran no tokenizer.

| File | Base bytes | Head bytes | Growth |
|---|---|---|---|
| `skills/code-review/SKILL.md` | 112,146 | 114,149 | +2,003 (1.8%, ~500 tokens) |
| `skills/draft-review/SKILL.md` | 41,878 | 44,131 | +2,253 (5.4%, ~560 tokens) |
| `skills/code-review/references/rubric.md` | 44,486 | 44,801 | +315 (0.7%, ~80 tokens) |

### Findings

#### 1. The "own files" rule is written out three times in each orchestrator skill

**Severity:** Informational
**Location:** `skills/code-review/SKILL.md:39-57`, `:493-495`, `:920-923`; `skills/draft-review/SKILL.md:32-50`, `:195-198`, `:262-265`
**Evidence:** The rule section already says:
```
A skill's own files (`references/`, `personas.md`, `patterns/`, `guides/`, `workflows/`), linked or
only named, come from the same copy as its skill file: the installed ones, under `$HOME/.claude/`.
The `docs/` files a skill names are the project's, not the skill's. Tell each agent both in its
prompt, and open your own files there.
```
Code-review's critic dispatch step repeats it:
```
   its own files (`references/`,
   `personas.md`, `patterns/`, `guides/`, `workflows/`) come from that same copy and `docs/` files
   are the project's; paste
```
**Move:** Count the hidden multiplications
**Classification:** Micro / Cold path (loaded once per review session)
**Confidence:** High on the duplication, Medium on the token estimate
**Baseline:** 2,003 bytes added to `skills/code-review/SKILL.md`, measured with `wc -c` against the merge base
**Legibility-target:** for-orchestrator-synthesis

Each repeat is roughly 150 bytes, so the two repeats cost under 100 tokens per skill load. The sentence also goes into every dispatched prompt, which adds a few hundred tokens across a review of about nine agents. That is negligible beside a 25,000-token shared block. The repetition puts the rule at the point of use, and the "every dispatch step" bats case pins it.

**Recommendation:** No change needed for this merge. If the skills are trimmed later, shorten the dispatch steps to the link plus "pass on its own-files rule", and update the bats pin in the same change.

### Checked, no finding

- **Count recipe:** I ran it from a scratch copy. It took 21.8 s and peaked at 94 MB resident, over 2,269 transcripts (3.2 GB total under `~/.claude/projects`; largest file about 24 MB). It reads whole files again only for matching transcripts, 13 today. That is fine for a manual, roughly one-off run. It printed 1,602 installed, 126 worktree and 6 other; the doc says 1,586, 126 and 6.
- **Bats file:** all 9 cases pass in 2.4 s wall time.

### Endorsements (evidence-gated)

- The recipe's main scan reads each transcript line by line and drops lines without `"tool_use"` before parsing any JSON. [read: docs/working/research-2026-12-23-review-briefs-installed-skills.md:122-131]

### Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | "Own files" rule written out three times per orchestrator skill | Informational | `skills/code-review/SKILL.md:39-57`, `:493-495`, `:920-923`; `skills/draft-review/SKILL.md:32-50`, `:195-198`, `:262-265` | High / Medium |

### Overall Assessment

I found no performance reason to hold this branch. It adds about 500 to 560 tokens to an orchestrator's context per review and one sentence per dispatched agent. The test and recipe costs are small and measured. The one finding is optional trimming, not a structural problem, and no further profiling is needed.

## Goal-Alignment Note

- **Success criterion:** "a markdown performance review, structured per the performance-reviewer skill, returned as your final message."
- **Answered:** yes. I covered the prompt text, bats cases and count recipe, and measured sizes, test time and recipe cost.
- **Out of scope:** whether the wording is correct or enforceable, and the four open fact-check claims (5, 8, 13, 18).
- **Escalate:** none.
