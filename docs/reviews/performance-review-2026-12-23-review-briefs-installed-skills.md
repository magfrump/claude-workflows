Commit: 325e6608

# Performance Review — fix/review-briefs-installed-skills

**Scope:** full branch diff vs main (2 skill files, 1 bats file, 1 research doc)
**Date:** 2026-12-23
**Based on:** Stage 1 fact-check results in the shared context (k=1; `docs/reviews/code-fact-check-report-2026-12-23-review-briefs-installed-skills.md`)

**Verdict:** nothing blocks the merge on performance. There are three Informational findings; the only one worth acting on is a one-line change to the recipe (finding 1).

### Data Flow and Hot Paths

- **Skill text.** `code-review/SKILL.md` and `draft-review/SKILL.md` enter the orchestrator's context once per load and stay there for the session. Reviewers read their own skill file, not these two. Path temperature: warm, meaning once per review session and not once per agent.
- **Bats cases.** Four new cases run once per suite run, over two files. Cold.
- **Count recipe.** Meant to be run by hand about a month after the release. It scans every transcript modified in the last 30 days. Cold, but over a large input: `~/.claude/projects` is 3.1 GB on disk, with 2,254 `.jsonl` files.

The change adds no agent dispatch, and I found no loop, cache or lock added to a review run.

### Findings

#### 1. The recipe collects the transcript paths but prints only their count, so following up needs a second full scan

**Severity:** Informational
**Location:** `docs/working/research-2026-12-23-review-briefs-installed-skills.md:120-142`
**Evidence:**
> `                    where.add(f)`

> `print(dict(count), "transcripts naming a worktree's copy:", len(where))`

**Move:** Find the work that moved to the wrong place / size of N
**Classification:** Macro (cost is linear in transcript bytes) / Cold path (a manual run, about once)
**Confidence:** High on the mechanism and timing; Low on future growth
**Baseline:** 24.2 s wall for one full pass, measured 2026-12-23 in this container by running the extracted recipe unchanged (an earlier pass took 30.9 s)
**Legibility-target:** for-author

The reading steps say to open each transcript that names a worktree's copy, but the script discards the paths it holds in `where`. Anyone who gets a non-zero worktree count must edit the script and scan again, or search the 3.1 GB another way. This is the cost side of fact-check claim 20b. The scan itself is adequate: it streams line by line, filters on a substring before parsing JSON, and peaked at 15 MB resident memory. Its run time grows with 30-day transcript volume.

**Recommendation:** Print `sorted(where)` after the counts. The doc's "it prints counts only" would then need to say "counts and transcript paths". The scan needs no optimisation.

#### 2. Each skill load carries about 1 KB more text

**Severity:** Informational
**Location:** `skills/code-review/SKILL.md:39-52`, `skills/draft-review/SKILL.md:32-44`
**Evidence:**
> `### Which copy an agent follows`

> `Every agent follows the **installed** skill file, `$HOME/.claude/skills/<name>/SKILL.md` with`

**Move:** Price the deployment environment (context cost)
**Classification:** Micro (fixed cost per load) / Warm path (once per review session)
**Confidence:** High on bytes; Medium on tokens, which I estimated at 4 bytes each and did not count with a tokenizer
**Baseline:** 112,146 bytes for `code-review/SKILL.md` on main, measured with `wc -c` on the merge base

| File | Main | Branch | Added | Net lines | Estimated tokens |
|---|---|---|---|---|---|
| `code-review/SKILL.md` | 112,146 B | 113,220 B | 1,074 B (1.0%) | +16 | about 270 |
| `draft-review/SKILL.md` | 41,878 B | 42,881 B | 1,003 B (2.4%) | +16 | about 250 |

- The rule also asks the orchestrator to put one short sentence in each agent's brief (open linked files relative to the skill file). That is tens of tokens per agent, against skill files and review material of thousands.
- `docs/constraints.md` S2 limits additions to always-loaded context to about 30 lines. These skills load on demand, and each grows by 16 lines.
- **Already true on main:** at 4 bytes per token, `code-review/SKILL.md` is about 28k tokens, above the Read tool's 25k-token page. A loop that reads it as a file, instead of loading the skill, probably gets it in parts. This branch does not cause that. The new section starts about 2.5 KB into the file, so it falls on the first page.

**Recommendation:** None for this branch. The size of `code-review/SKILL.md` is a separate item for the dev cycle, if wanted.

#### 3. The four new bats cases add about 0.45 s to a fast suite

**Severity:** Informational
**Location:** `test/skills/subagent-context-delivery.bats:110-120`
**Evidence:**
> `    n="$(tr -s '[:space:]' ' ' < "$ROOT/$p" | grep -oE "absolute path of (the|its|that critic's) installed [^.]{0,40}skill file \(.{0,110}\[Which copy an agent follows\]\(#which-copy-an-agent-follows\)" | wc -l)"`

**Move:** Count the hidden multiplications
**Classification:** Micro / Cold path (test suite)
**Confidence:** High
**Baseline:** 272 ms for the "every dispatch step" case, the slowest of the eight, from one `bats --timing` run on 2026-12-23
**Legibility-target:** for-orchestrator-synthesis

The other three new cases took 63, 50 and 67 ms, and the whole file takes about 1.7 s wall. The slowest case flattens each skill file to one line and runs a bounded-repetition regex over it, so its cost grows with skill file size. N is fixed at two files of 113 KB and 43 KB.

**Recommendation:** None. The cost does not justify a rewrite.

(Finding 2's Legibility-target: for-orchestrator-synthesis.)

### Endorsements (evidence-gated)

- The rule's full text sits in one section per skill, and the numbered dispatch steps link to it instead of repeating it, which keeps the added text small. `[read: skills/code-review/SKILL.md:39-52, 481-483, 909-911; skills/draft-review/SKILL.md:32-44, 185-189, 250-253]`
- The recipe iterates each file line by line and tests for `"tool_use"` before calling `json.loads`. `[read: docs/working/research-2026-12-23-review-briefs-installed-skills.md:120-142]`
- Submitted claim: a review on a host with the skills installed makes the same number of agent dispatches before and after this change. `[unverified — submitted as claim]`

### Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | Recipe drops the paths its follow-up step needs, forcing a second scan of about 25 s | Informational | `docs/working/research-2026-12-23-review-briefs-installed-skills.md:120-142` | High |
| 2 | About 1 KB more per skill load | Informational | `skills/code-review/SKILL.md:39-52`, `skills/draft-review/SKILL.md:32-44` | High (bytes) / Medium (tokens) |
| 3 | About 0.45 s more test time | Informational | `test/skills/subagent-context-delivery.bats:110-120` | High |

### Overall Assessment

The performance cost of this change is negligible: 1.0% and 2.4% more text in two on-demand skill files, under half a second of tests, and a manual script that finishes in about half a minute. Nothing here is structural. The most useful fix is printing the transcript paths in the recipe, which also settles part of fact-check claim 20b. No further profiling is needed.

**What I ran:** the bats file four times (8 of 8 passed each time) and the recipe twice under `timeout`. The recipe gave 1,590 installed, 126 worktree and 6 other, in 13 transcripts. The doc says 1,586 installed; the other figures match. I changed nothing in the working copy, and no recipe process was left running. The extracted recipe and a timing wrapper remain in the perf scratch directory.

## Goal-Alignment Note
- Success criterion: a markdown performance review, structured per the performance-reviewer skill, returned as your final message.
- Answered: yes.
- Out of scope: whether future loops obey the rule, wording quality, test coverage gaps (fact-check claim 19), and the recipe's counting accuracy beyond confirming that it runs and roughly reproduces the doc's figures.
- Escalate: nothing that blocks. Optional for the dev cycle: `code-review/SKILL.md` was probably already over one Read page on main, which matters only to loops that read it as a file.
