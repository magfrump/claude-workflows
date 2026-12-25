Commit: 6a59b57e

# Code Fact-Check Report

**Commit:** 6a59b57e
**Replication:** k=3
**Repository:** claude-workflows
**Scope:** `git diff main...HEAD` on `docs/sub-agent-push-back` (the guide, its index line, the research doc, the pass 1 rubric, both commit messages)
**Checked:** 2026-12-25
**Total claims checked:** 24
**Summary:** 20 verified, 2 mostly accurate, 0 stale, 1 incorrect, 1 unverifiable

Merged from the three replicate reports beside this file, most severe verdict first. Each section is carried from one replicate; the other replicates' scope lines are in its annotations. Claim numbers inside a carried section or an annotation are that replicate's own, not this report's. Replicate 1's header counts 18 claims (15 verified); its body has 19 entries, 16 of them verified.

---

## Claim 1: Rubric rows A1, A2, C1 to C4: each finding, and its status "Fixed"

**Location:** `docs/reviews/code-review-rubric-2026-12-25-subagent-briefs-push-back.md` (Must Address and Consider tables)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that each described defect was in 5fcfed94 and is changed in 6a59b57e; does not establish that the severities or tiers are right.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Covers each row against the tree at 5fcfed94 and at 6a59b57e, both evidence quotes and the override scan count; does not check the "Fact-check N" row numbers or the api-consistency source, which sit in reports I was told not to read." · r2: "Covers what each row says of 5fcfed94 and that 6a59b57e fixes it; does not establish that the "Fact-check 9a"-style source labels match the earlier report, which I was told not to read."

I diffed the research doc between the two commits.
- **A1:** "**15 files** hold" became "**16 files** hold", and a `guides/parallel-sessions.md` row was added.
- **A2:** "most of the others cite" became "six of the others cite (code-review, ...)".
- **C1:** "closed in December" became "closed build briefs dated December".
- **C2:** "and which copy of a skill file a reviewer's brief names" was added.
- **C3:** the draft's quotation regained "with your evidence".
- **C4:** the "Goal-Alignment Note is still owed" sentence was added.

**Evidence:** `docs/working/research-2026-12-25-subagent-briefs-push-back.md:14`, `:30`, `:36`, `:42`, `:46`, `:60`, `:105`

---

## Claim 2: Rubric: "Scan: pre-filter, 207 of 1189 rows"; the two Confirmed Good rows and their quotes; the skipped-critic signal

**Location:** `docs/reviews/code-review-rubric-2026-12-25-subagent-briefs-push-back.md` (Considered Overrides, Confirmed Good, Skipped Core Critics)
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the scan counts for pass 1's range, both quotes and the list of files outside `docs/`; does not establish "No prior overrides matched", because the 207 rows were not re-judged.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Covers each row against the tree at 5fcfed94 and at 6a59b57e, both evidence quotes and the override scan count; does not check the "Fact-check N" row numbers or the api-consistency source, which sit in reports I was told not to read." · r2: "Covers both quotes at their cited lines and the list of non-`docs/` files; "say the same five things" holds for the kinds of instruction, but does not establish that the example repeats every trigger (it omits "criteria conflict")."

- The scan re-run prints `207 of 1189 rows (...); range main...5fcfed94`. Over `main...HEAD` it is 208 rows, which matters only to a later pass. I ran the worktree's script, which does not differ from main's; the installed copy was not run.
- Both quotes are at the cited lines: `guides/sub-agent-briefing.md:109` "If any of the first six are missing" and `:18` "do the sound part and name the rest".
- Outside `docs/`, the diff holds only `guides/README.md` and `guides/sub-agent-briefing.md`.

**Evidence:** `guides/sub-agent-briefing.md:18`, `guides/sub-agent-briefing.md:109`, E2 `greps.txt`

---

## Claim 3: "Scan: pre-filter, 207 of 1189 rows" and "No prior overrides matched this diff"

**Location:** `docs/reviews/code-review-rubric-2026-12-25-subagent-briefs-push-back.md:42-44`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the count at 5fcfed94 and the rows naming a changed guide or this branch; does not establish that all 207 candidate rows were judged irrelevant, since I did not read the rest.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Covers each row against the tree at 5fcfed94 and at 6a59b57e, both evidence quotes and the override scan count; does not check the "Fact-check N" row numbers or the api-consistency source, which sit in reports I was told not to read." · r3: "Covers the scan counts for pass 1's range, both quotes and the list of files outside `docs/`; does not establish "No prior overrides matched", because the 207 rows were not re-judged."

Output: "207 of 1189 rows ... range main...5fcfed94, 3 changed paths, 1 commits". The only row naming a changed guide (log line 92) concerns another branch's commit-message labels.

Command: `python3 scripts/override-log-prefilter.py --range main...5fcfed94`; exit 0; 2026-12-25T22:05:32Z.

**Evidence:** `SCRATCH/prefilter.txt`

---

## Claim 4: "Every agent followed its installed skill file. The shared review text went to each agent as one file to read"

**Location:** `docs/reviews/code-review-rubric-2026-12-25-subagent-briefs-push-back.md:8`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** High
**Verification mode:** static
**Scope:** Covers only that the repo holds no record of this; does not suggest the statement is false.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=— · r2=Unverifiable · r3=Unverifiable
**Replicate annotations:** r3: "Covers only that these cannot be checked from what this run may read; does not suggest that they are wrong."

This describes how the earlier pass was run. Checking it needs that session's dispatch transcripts (paraphrased — no quote available because the claim is about events outside the repo).

**Evidence:** `docs/reviews/code-review-rubric-2026-12-25-subagent-briefs-push-back.md:8`

---

## Claim 5: Research doc, "What exists": the guide's structure, the index line, where the draft is

**Location:** `docs/working/research-2026-12-25-subagent-briefs-push-back.md:10-12`
**Type:** Architectural / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the structure and that the draft exists; does not judge the draft.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Covers the structure listed; does not assess the content of the unchanged sections." · r2: "Covers the guide's structure, the single index line and the draft at aac00752; does not assess the draft's own claims."

- The guide has one worked example with "Why this works:" (`:22`, `:40`), five anti-patterns (`:52` "### 1. Omitted paths" to `:88` "### 5. Missing goal preamble"), a checklist whose closing sentence counts (`:109`), and "## When to dispatch sub-agents at all" (`:111`).
- `guides/README.md:59` is the only index line for it.
- `git show aac00752:...` returns both files. The guide text is the first half of `brief-pushback.md`, and README items 5 and 7 are "Room to push back in briefs" and "The why in each brief".

**Evidence:** `guides/sub-agent-briefing.md:7-119`, `guides/README.md:59`

---

## Claim 6: "This branch delivers the guide half ... sibling of `...loop-wrong-brief-stop.md`, which does the build-loop half"; the draft is at `aac00752:...`, first half, plus items 5 and 7

**Location:** research doc:3, :12
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers existence and content of the sibling brief and the draft; does not establish the sibling's progress.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers the guide's structure, the single index line and the draft at aac00752; does not assess the draft's own claims." · r3: "Covers the structure and that the draft exists; does not judge the draft."

The draft's first section is headed "For `guides/sub-agent-briefing.md`". README items 5 and 7 are "Room to push back in briefs" and "The why in each brief". The sibling brief puts `guides/sub-agent-briefing.md` out of scope.

**Evidence:** `aac00752:docs/working/drafts-2026-12-25-harness-comfort/brief-pushback.md`, `docs/working/briefs/2026-12-25-loop-wrong-brief-stop.md`

---

## Claim 7: The Goal-Alignment Note's bullets "let an agent report a gap or an ambiguity after doing the task. None of them says that the task itself may be wrong."

**Location:** research doc:13
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the six bullets and their rules in the pattern file; does not establish how agents use them in practice.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers the canonical note and its two optional-bullet sections; does not establish that an agent could not use `Escalate:` that way on its own initiative." · r3: "Covers the wording of all six bullets and their rules; does not establish that no agent ever reported a wrong brief through `Escalate:`, whose open wording would not forbid it."

The bullets include "Answered: [yes / partial / no — one phrase on what was / wasn't addressed]" and "Questions I would have asked: [1-3 short questions, only if scope was unclear...]" (`:88`, `:91`). The rules at `:99-129` concern under-specified prompts and choices between interpretations. None mentions a false premise or a wrong assignment.

**Evidence:** `patterns/orchestrated-review.md:79-129`

---

## Claim 8: "All 118 closed build briefs dated December ... have a Goal or Motive heading"

**Location:** research doc:14
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the count and the presence of a heading; does not establish that each heading's text gives a real reason.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers the count and the presence of a heading; does not establish that each section states a useful reason, or that one-off prompts lack one." · r3: "Covers the count and that a heading is there; does not establish that each section states a real reason, nor the inference that any gap is in one-off prompts."

Command: `ls docs/working/briefs/closed/2026-12-*.md | wc -l; grep -LE '^## (Goal|Motive)' docs/working/briefs/closed/2026-12-*.md`, at 2026-12-25T22:04:33Z. It printed `118` and listed no file. The `grep` exit code was 1, with no file listed.

**Evidence:** `fcr1/grep.txt`

---

## Claim 9: What the two named suites check

**Location:** research doc:18-19
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the assertions that read the guide and its index, and that both suites pass at this commit; does not cover the full test suite.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers the checks that read these guides and their passing at 6a59b57e; does not cover the full suite or the merge gate." · r3: "Covers what the suites assert about these two files, that both pass, and the size; does not establish that the merge gate accepts the branch (`--check` was not run)."

- `subagent-context-delivery.bats` lists the guide in `FILES`. It refuses `sub-?agents? cannot read|cannot read (your|the orchestrator.s) (files|filesystem)|...` and `cacheable`.
- `guide-index-sync.bats` requires `grep -q "($basename)" "$INDEX"` for each guide.

Command: `timeout 100 bats test/skills/subagent-context-delivery.bats test/guide-index-sync.bats`, exit 0, 2026-12-25T22:04:32Z, 10 of 10 ok.

**Evidence:** `test/skills/subagent-context-delivery.bats:17-51`, `test/guide-index-sync.bats:14-46`, `fcr1/bats.txt`

---

## Claim 10: The change stays within `Paths:`; the guide grows by at most about 25 lines; "Size: under 20 lines"

**Location:** research doc:20, :73
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers changed paths and line counts at 6a59b57e; does not run the merge gate.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers the checks that read these guides and their passing at 6a59b57e; does not cover the full suite or the merge gate." · r3: "Covers what the suites assert about these two files, that both pass, and the size; does not establish that the merge gate accepts the branch (`--check` was not run)."

`git diff --numstat main...HEAD` gives 12 added and 3 removed for the guide, and 1 and 1 for the index. The guide's net growth is 9 lines. The three `docs/reviews/` files are not on the `Paths:` line. The dev-cycle skill says that is intended: "never one under `docs/reviews/`: the brief's own reviews land unlisted" (`skills/dev-cycle/SKILL.md`, step 8). The brief's status line is still `open`, which its criterion 10 leaves to the merging change.

**Evidence:** `docs/working/briefs/2026-12-25-subagent-briefs-push-back.md`, `skills/dev-cycle/SKILL.md:1155-1185`

---

## Claim 11: "The build-loop prompt (`loop_prompt` in `scripts/build-loop.sh`) already lists named reasons to stop."

**Location:** `docs/working/research-2026-12-25-subagent-briefs-push-back.md:24`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the list of stop reasons; does not say that the loop prompt asks for evidence (it asks for a short REASON), since that half of the sentence describes the guide's line.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Covers the presence of a named list; does not establish that the list is exhaustive, since other passages of the prompt add stops (a missing workflow file, an unresolvable conflict, a wait over 30 minutes)." · r2: "Covers the named stop reasons; does not establish that the loop prompt asks for evidence (it asks for a short REASON), so "ask for evidence" describes the guide's line only."

`scripts/build-loop.sh:2494`: "on a stop condition: adding a dependency, a symlink on a self-merge brief, an edit these rules forbid, or a --check refusal you cannot fix within Paths:". Other lines add an unreadable workflow (`:2480`), an unresolvable conflict (`:2495`) and a wait past 30 minutes (`:2496`). None is a false premise.

**Evidence:** `scripts/build-loop.sh:2473-2499`

---

## Claim 12: The failure-pattern grep, its hits and their topics; what FP-085 says

**Location:** `docs/working/research-2026-12-25-subagent-briefs-push-back.md:28-30`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the hit list and each hit's topic; does not establish that no entry outside this grep is relevant.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Covers the hit list and the one-line topics against each entry's symptom text; does not cover the commits or docs the entries reference." · r2: "Covers the hit list and the one-line topic given for each; does not establish that no other library entry is relevant."

The grep returns FP-016, 031, 076, 085, 091, 212, 213, 219 and 226: FP-085 plus exactly the eight listed.

FP-085 (`docs/failure-patterns.md:228`) reads "k3-uniformity-clause-read-as-license-for-lean-briefs". Its commit 8f49ed6 says the "uniformity clause was read as license for lean generic replicate briefs".

| Topic in the doc | Entry and its symptom text |
|---|---|
| Test network calls | FP-016 "test-makes-live-llm-call" |
| Download checks | FP-031 "sdk-download-unverified" |
| Permissions | FP-076 "headless-read-confined-to-cwd", FP-219 "hang ... on a hook-ask nobody sees" |
| Pricing notes | FP-091 "stale-pricing-note" |
| Brief bookkeeping | FP-212 (which briefs are marked review), FP-213 ("git-mv-of-a-brief") |
| Skill-file copy | FP-226 "briefed-their-reviewers-with-the-reviewed-worktrees-own-skill-files" |

**Evidence:** `docs/failure-patterns.md:159`, `:174`, `:219`, `:228`, `:234`, `:355-356`, `:362`, `:369`, E2 `greps.txt`

---

## Claim 13: Design choices: the draft's wording, the guide's wording and what the brief asks

**Location:** `docs/working/research-2026-12-25-subagent-briefs-push-back.md:36-38`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the quoted draft and guide text and the substance of criterion 3; the two phrases attributed to the brief are condensed, not verbatim.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Covers the quotation and the brief's request; does not judge the design choice." · r3: "Covers the checkable facts only; does not judge the rationale, the predictions or the rollback, which concerns a merge that does not exist yet."

- Draft: "say so with your evidence and stop there".
- Guide `:18`: "say so in place of the answer, with your evidence".
- Brief, criterion 3: "check its evidence before sending the brief again, and not to send the same brief with firmer wording".
- Guide `:20` has both outcomes in one sentence: "If the evidence holds, fix or drop the brief; if it doesn't, send it back with what you found."

**Evidence:** `guides/sub-agent-briefing.md:18-20`, `docs/working/briefs/2026-12-25-subagent-briefs-push-back.md`

---

## Claim 14: The "What it holds" column, for each of the 16 rows

**Location:** `docs/working/research-2026-12-25-subagent-briefs-push-back.md:46-61`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that each file holds what its row says; the "six of the others cite" clause in the first row is Claim 12.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Covers all 16 rows, each opened at its dispatch passage and holding what its row says, and a separate keyword search of the seven directories; does not establish that no file with unusual wording was missed." · r2: "Covers all 16 rows against the relevant part of each file; does not establish that the list is complete (12b)."

| File | Text found |
|---|---|
| `patterns/orchestrated-review.md` | "#### Goal preamble" (`:33`), "Goal-Alignment Note" (`:81-93`) |
| `skills/code-review/SKILL.md` | fact-check dispatch steps; "For each critic agent, you MUST:" |
| `skills/draft-review/SKILL.md` | "For each fact-check agent, you MUST:"; "For each critic agent instance, you MUST:" |
| `skills/matrix-analysis/SKILL.md` | numbered prompt parts, "Score all items on the "<criterion>" criterion" (`:170-240`) |
| `skills/constraints-builder/references/reader-brief.md` | "## The brief (send verbatim)" (`:62`) |
| `skills/reader-testing/references/reader-brief.md` | "Send this to each reader subagent **verbatim**" (`:3`) |
| `skills/reader-testing/references/grader-brief.md` | "Send this to one fresh subagent per round" (`:3`) |
| `skills/reader-testing/references/verifier-brief.md` | "Send this to one fresh subagent per batch" (`:3`) |
| `skills/dev-cycle/SKILL.md` | "Every subagent brief this cycle writes ... and every build brief (step 8) says so" (`:38-40`), and step 8's list of brief lines |
| `workflows/codebase-onboarding.md` | "**Sub-agent briefing template.**" (`:82`) |
| `workflows/task-decomposition.md` | "The canonical 3-line shape", then two examples |
| `workflows/spike.md` | "prepend the [3-line preamble] ... to each dispatch" (`:142`) |
| `workflows/parallel-worktrees.md` | "**Focused brief**: the item, its workflow, acceptance criteria, and any constraints" (`:34`) |
| `guides/task-decomposition-examples.md` | three sub-agent briefings (`:31-38`) |
| `guides/parallel-sessions.md` | "Each session gets a self-contained prompt ... Include:" plus an example (`:23-47`); "a guide for the human developer" (`:3`) |
| `scripts/build-loop.sh` | `loop_prompt()` (`:2473`); the sibling brief's criterion 1 is "The prompt's stop conditions gain one" |

**Evidence:** the files and lines in the table, `docs/working/briefs/2026-12-25-loop-wrong-brief-stop.md`

---

## Claim 15: "**16 files** hold a prompt template, or a list of what a prompt for another agent or session must contain"

**Location:** `docs/working/research-2026-12-25-subagent-briefs-push-back.md:42`
**Type:** Architectural
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers my own search of the seven named directories against the doc's stated definition; does not claim the unlisted file needs the line.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Verified
**Replicate annotations:** r1: "Covers all 16 rows, each opened at its dispatch passage and holding what its row says, and a separate keyword search of the seven directories; does not establish that no file with unusual wording was missed." · r3: "Covers the table's 16 rows and my own search of the seven named directories under the doc's definition; does not establish the count under a wider one (any file that mentions a dispatch), nor that the author "read the hits"."

One file meets the definition's second half and is neither listed nor in the "Left out of the count" paragraph: `workflows/divergent-design.md`. Its matrix-calibration step says what the scoring sub-agents' prompts must hold (`:213`):

> "Pass each candidate's short name, its step-3 compatibility-matrix row, and its one-line description as the item context in the prompt ... so everything they score on must be in the prompt."

(excerpt is from one bullet; the section continues to `:218` — read)

It is a borderline case. The step supplies inputs to `matrix-analysis`, whose own prompt list is counted, so a push-back line there would add nothing. The count is right if such inputs are excluded.

**Precise version:** keep 16 and add `workflows/divergent-design.md` to the "Left out" paragraph, "whose matrix step feeds `matrix-analysis`'s prompts". I found no other omission.

**Evidence:** `workflows/divergent-design.md:207-218`, `docs/working/research-2026-12-25-subagent-briefs-push-back.md:42`, `:65`

---

## Claim 16: "None has such a line. None was changed."; `parallel-worktrees.md` is "the only one of these files that points to the guide"; "15 of the 16 template files not pointing to the guide"

**Location:** `docs/working/research-2026-12-25-subagent-briefs-push-back.md:42`, `:58`, `:105`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the 16 files at HEAD; does not count nearby permissions such as "Insufficient information" in matrix-analysis or a build loop's blocked marker, which are not about a wrong brief.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Covers wording that lets a dispatched agent say its brief is wrong, and references to `sub-agent-briefing`, in the 16 files; does not cover prompts composed at run time." · r2: "Covers all 16 files by search; does not establish that all six cite both parts of the pattern (onboarding cites the Goal-Alignment Note but not the goal preamble)."

- A search of the 16 files for premise, push back, "looks wrong" and "wrong brief" hits only `skills/draft-review/SKILL.md:333-347`, which is about the premises of critics' arguments (paraphrased — no quote available because the claim covers absence).
- `sub-agent-briefing` occurs in one of the 16: `workflows/parallel-worktrees.md:34`, "See `guides/sub-agent-briefing.md`". It is a code-span path, not a link, so "points to" is the right wording.
- None of the 16 is in the branch's diff.

**Evidence:** `workflows/parallel-worktrees.md:34`, `skills/draft-review/SKILL.md:333-347`

---

## Claim 17: "The goal preamble and Goal-Alignment Note that six of the others cite (code-review, draft-review, matrix-analysis, onboarding, task decomposition, spike)"

**Location:** research doc:46
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers which of the other 15 files cite the pattern file and which part; does not cover citing files outside the table.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate · r2=Verified · r3=Mostly accurate
**Replicate annotations:** r2: "Covers all 16 files by search; does not establish that all six cite both parts of the pattern (onboarding cites the Goal-Alignment Note but not the goal preamble)." · r3: "Covers which of the 15 other files reference the pattern and which of its two parts; does not establish that agents dispatched from them see a line added to the pattern file."

Exactly those six cite `patterns/orchestrated-review.md`, and the other nine do not. Five cite both the preamble and the note. `workflows/codebase-onboarding.md` cites the pattern in general and the note only: "`Goal-Alignment Note`: per the [orchestrated review pattern](...#goal-alignment-self-report)" (`:95`). Its template opens with an onboarding-intent paragraph instead of the goal preamble (`:84`). So a line added to the preamble section would not reach onboarding through its citation. The precise version is "six cite this file; all six the note, five the preamble too".

**Evidence:** `workflows/codebase-onboarding.md:7`, `workflows/codebase-onboarding.md:82-95`, `workflows/spike.md:140-143`, `workflows/task-decomposition.md:96-99`, `skills/code-review/SKILL.md:300`, `skills/code-review/SKILL.md:550`, `skills/draft-review/SKILL.md:189`, `skills/draft-review/SKILL.md:208`, `skills/matrix-analysis/SKILL.md:166`, `skills/matrix-analysis/SKILL.md:232`

---

## Claim 18: "Left out of the count": lite-review.py, cross-model-review.py, the test runners, ai-personas-critique

**Location:** `docs/working/research-2026-12-25-subagent-briefs-push-back.md:65`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers no tools, the fixed answer format and the inline preamble; does not judge whether leaving them out is the right choice.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Covers the no-tools prompts and the inline personas; does not establish what a parent orchestrator sends when it dispatches the personas skill itself." · r2: "Covers the two scripts and the personas skill; the `test/skills/` runners were not opened, and the paragraph's completeness is 12b."

- `scripts/lite-review.py:251` passes `"--tools", ""`, and its prompts say "Output format, exactly:" (`:116`, `:131`).
- `scripts/cross-model-review.py:12` says "the model gets NO tools", and `:94` has the same format wording.
- `skills/ai-personas-critique/SKILL.md`: "Personas run inline in a single pass", each opening "with the canonical goal preamble".
- `test/skills/generate-reports.bash` is a runner there.

**Evidence:** `scripts/lite-review.py:110-140`, `scripts/lite-review.py:242-255`, `scripts/cross-model-review.py:12`, `scripts/cross-model-review.py:94`, `skills/ai-personas-critique/SKILL.md:117-135`

---

## Claim 19: Plan and dev-cycle details (no room in `Paths:` for a plan file; the guide's installed copy follows at the next install; the two transcript search strings)

**Location:** research doc:73-78, :103
**Type:** Configuration / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the `Paths:` line, the install source list and the match between search strings and guide text; does not run an install or a revert.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers the diff's size and paths and that the installer's source list includes `guides`; does not establish that an install or the revert command was run." · r3: "Covers the checkable facts only; does not judge the rationale, the predictions or the rollback, which concerns a merge that does not exist yet."

- `Paths:` names the brief, the research doc, `guides/README.md` and the guide, and no plan file.
- `CLAUDE_HOME_SRC=(global-instructions/CLAUDE.md skills workflows guides patterns hooks scripts)` (`devcontainer-config/install.sh:146`) includes `guides`.
- "brief itself looks wrong" occurs in the paste line (`:18`), and "this brief looks wrong" in the worked example (`:38`).

**Evidence:** `devcontainer-config/install.sh:146`, `guides/sub-agent-briefing.md:18`, `guides/sub-agent-briefing.md:38`

---

## Claim 20: The guide and index agree on six elements

**Location:** `guides/README.md:59`, `guides/sub-agent-briefing.md:7-16`, `guides/sub-agent-briefing.md:101-109`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the heading, list, checklist, closing sentence and index line, plus a repo search for leftover "five"; does not cover the installed copy, which changes at the next install.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Covers the count, names and order in the index line, heading, numbered list, checklist and closing sentence; does not establish that prompts written elsewhere follow the six elements." · r2: "Covers the heading, list, checklist, closing sentence and index line, and the rest of the repo outside `docs/`, `runs/` and `archive/`; does not cover historical text in those three."

- "## The six elements" is followed by six items. The checklist has the same six in the same order, then "**Do-not list** (optional)", so "the first six" is right.
- The index names the same six in order.
- Outside `docs/`, no text still says this guide has five elements. In `docs/working/`, only the branch's own brief does, describing the state before the change.

**Evidence:** `guides/sub-agent-briefing.md:7-16`, `guides/sub-agent-briefing.md:97-109`, `guides/README.md:59`

---

## Claim 21: The paste line, the reader's paragraph, the worked example and the checklist say the same thing, and the new paragraph fits its example

**Location:** `guides/sub-agent-briefing.md:16-20`, `:38`, `:46`, `:106`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers consistency within the guide; does not establish the guide's behavioural predictions ("tends to force an answer that fits", a "more useful answer"), which are advice.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Covers consistency of the four passages and fit with the example's own goal; does not establish that agents act on the line." · r2: "Covers consistency between the passages; does not establish the predicted effect on agents (such as "tends to force an answer"), which is guidance rather than a repo fact, and the example omits the "criteria conflict" trigger."

- The paste line and the example share all five points: what counts as wrong, evidence "in place of the answer(s)", a complete result, do the sound part and name the rest, and hard or tedious work doesn't count.
- The example gives one tailored trigger ("each route does its own auth and there is no shared pipeline") where the paste line lists three. "For example" signals that.
- The trigger fits the example's Goal line, "how the existing auth pipeline works" (`:24`), and the "Why this works" bullet describes it correctly.
- The checklist repeats element 6's phrase.
- The reader's paragraph covers what the caller does next and contradicts none of this.

**Evidence:** `guides/sub-agent-briefing.md:16-46`, `guides/sub-agent-briefing.md:106`

---

## Claim 22: Commit 5fcfed94: "The research doc lists the 15 files whose prompt templates would need the line"

**Location:** commit 5fcfed94, message body
**Type:** Reference
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the number as a count of the repo's template files; does not affect the current research doc, which says 16.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Incorrect · r2=Stale · r3=Incorrect
**Replicate annotations:** r2: "Covers the number in the message against the doc then and now; does not call for a history rewrite." · r3: "Covers the number as a statement of how many files qualify; the doc in that commit did list 15, so only the total is wrong."

The doc at that commit did list 15, but `guides/parallel-sessions.md` also qualifies: "Each session gets a self-contained prompt. ... Include:" followed by a list and an example prompt. This is rubric row A1. Commit 6a59b57e corrects it: "it is 16 files, not the 15 that the first commit's message says". Nothing is left to fix short of rewriting history.

**Evidence:** `guides/parallel-sessions.md:27-50`, commit 6a59b57e

---

## Claim 23: The rest of commit 5fcfed94's message

**Location:** commit `5fcfed94`, message body
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the listed guide changes, "none is changed" and the wording note; does not cover the file count (17a).
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Covers the described edits, "none is changed", the draft wording, the correction to 16, "Six of them", the row list and "17 code lines"; "The guide itself had no findings" is checked against the rubric only, not the pass-1 reports." · r3: "Covers the sixth element, reader's paragraph, example, checklist, index line, "none is changed" and the two Notes; does not cover the count (18a)."

The sixth element, paste line, reader's paragraph, worked example, checklist and index line are all in that commit's diff. The draft said "stop there" and the guide says "in place of the answer".

**Evidence:** `guides/sub-agent-briefing.md:16-20`, `:38`, `:106`, `guides/README.md:59`

---

## Claim 24: 6a59b57e's message: no findings on the guide; 16 not 15; "Six of them, not most, cite the orchestrated-review pattern"; "rubric rows A1, A2 and C1 to C4"; "17 code lines"; critics skipped

**Location:** commit `6a59b57e`, message body
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the message against the rubric and the diff; does not establish that pass 1 should have found nothing in the guide.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Covers the described edits, "none is changed", the draft wording, the correction to 16, "Six of them", the row list and "17 code lines"; "The guide itself had no findings" is checked against the rubric only, not the pass-1 reports." · r2: "Covers the 15-to-16 correction, "Six of them, not most", the row list, the size and the skipped critics; "The guide itself had no findings" was checked against the rubric only."

- Every rubric row is about the research doc. C4 concerns a possible later edit to the pattern file.
- Six files cite the pattern. This wording is accurate without Claim 12's qualifier.
- The guides' numstat is `1 1` and `12 3`, 17 lines in all.
- The rubric's skipped table names the security and performance reviewers with "Prose guidance only".

**Evidence:** `docs/reviews/code-review-rubric-2026-12-25-subagent-briefs-push-back.md`, E2 `greps.txt`

---

## Claims Requiring Attention

### Incorrect
- **Claim 22** (commit 5fcfed94's message): 15 template files where there are 16. Commit 6a59b57e's message corrects it.

### Stale
None.

### Mostly Accurate
- **Claim 15** (research doc, "Which prompt templates would need the line"): `workflows/divergent-design.md` is neither counted nor named as left out.
- **Claim 17** (same table, first row): `workflows/codebase-onboarding.md` cites only the Goal-Alignment Note.

### Unverifiable
- **Claim 4** (rubric): how pass 1's agents were briefed.

## Escalations

None.

## Verdict stability

24 clusters; the reporting replicates agreed on 21 and differed on 3 (88% agreement):

- Claim 15: r1=Mostly accurate · r2=Mostly accurate · r3=Verified
- Claim 17: r1=Mostly accurate · r2=Verified · r3=Mostly accurate
- Claim 22: r1=Incorrect · r2=Stale · r3=Incorrect
