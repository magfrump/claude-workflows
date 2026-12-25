Commit: 6a59b57e

# Code Fact-Check Report

**Commit:** 6a59b57e
**Repository:** claude-workflows (`/workspace/.worktrees/wt-2026-12-25-subagent-briefs-push-back`)
**Scope:** `git diff main...HEAD` on `docs/sub-agent-push-back`: the guide, its index line, the research doc, the pass-1 rubric and both commit messages. The two other `docs/reviews/` files with this stem were not read, as instructed.
**Checked:** 2026-12-25
**Total claims checked:** 18
**Summary:** 15 verified, 2 mostly accurate, 0 stale, 1 incorrect, 0 unverifiable

The one Incorrect is the count of 15 in the first commit's message, which the second commit already corrects. The guide has no mismatch. `docs/reviews/hallucination-patterns.md` was read only in part (its first 40 lines, each cut at 300 characters); no claim here matched what was read.

In the Location and Evidence lines, "research doc" is `docs/working/research-2026-12-25-subagent-briefs-push-back.md` and "rubric" is `docs/reviews/code-review-rubric-2026-12-25-subagent-briefs-push-back.md`. Captured output is in `/tmp/claude-1000/s/314483783957/scratchpad/2026-12-25-subagent-briefs-push-back/fcr1/`. Every executed command ran in the worktree above.

---

## Claim 1: "Six elements of a well-formed sub-agent prompt (goal preamble, exact paths, specific questions, output shape, output destination, room to push back)"

**Location:** `guides/README.md:59`; `guides/sub-agent-briefing.md:7-16`, `:101-109`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the count, names and order in the index line, heading, numbered list, checklist and closing sentence; does not establish that prompts written elsewhere follow the six elements.
**Legibility-target:** for-orchestrator-synthesis

The heading reads "The six elements of a well-formed prompt" (`:7`). The closing sentence reads "If any of the first six are missing" (`:109`), and the optional do-not list is the seventh checkbox. No other text outside `docs/`, `runs/` and `archive/` still counts five elements of this guide (paraphrased — no quote available because the claim covers absence of grep matches).

**Evidence:** `guides/README.md:59`, `guides/sub-agent-briefing.md:7-16`, `guides/sub-agent-briefing.md:101-109`

---

## Claim 2: The paste line, the reader's paragraph, the worked example and the checklist agree

**Location:** `guides/sub-agent-briefing.md:16-20`, `:38`, `:46`, `:106`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers consistency of the four passages and fit with the example's own goal; does not establish that agents act on the line.
**Legibility-target:** for-orchestrator-synthesis

- **Shared points:** the paste line and the example both give a trigger, ask for evidence, call the result complete, keep the sound part and exclude hard or tedious work. For example, "do the sound part and name the rest" (`:18`) matches "answer the others and name it" (`:38`).
- **Fit with the example:** its goal assumes "how the existing auth pipeline works" (`:24`), and the push-back case is "there is no shared pipeline to follow" (`:38`).
- **Difference:** the example does not mention criteria that conflict. It is introduced with "for example", so this is not a contradiction.

**Evidence:** `guides/sub-agent-briefing.md:16-46`, `guides/sub-agent-briefing.md:106`

---

## Claim 3: "This branch delivers the guide half ... sibling of `...loop-wrong-brief-stop.md`, which does the build-loop half"; the draft is at `aac00752:...`, first half, plus items 5 and 7

**Location:** research doc:3, :12
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers existence and content of the sibling brief and the draft; does not establish the sibling's progress.
**Legibility-target:** for-orchestrator-synthesis

The draft's first section is headed "For `guides/sub-agent-briefing.md`". README items 5 and 7 are "Room to push back in briefs" and "The why in each brief". The sibling brief puts `guides/sub-agent-briefing.md` out of scope.

**Evidence:** `aac00752:docs/working/drafts-2026-12-25-harness-comfort/brief-pushback.md`, `docs/working/briefs/2026-12-25-loop-wrong-brief-stop.md`

---

## Claim 4: What the guide and its index contain

**Location:** research doc:10-11
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the structure listed; does not assess the content of the unchanged sections.
**Legibility-target:** for-orchestrator-synthesis

The guide has one worked example with "Why this works", anti-patterns numbered `### 1.` to `### 5.` (`:52-88`), the checklist and its counting sentence, and "When to dispatch sub-agents at all". The index has one line for it.

**Evidence:** `guides/sub-agent-briefing.md:7-119`, `guides/README.md:59`

---

## Claim 5: The Goal-Alignment Note's bullets "let an agent report a gap or an ambiguity after doing the task. None of them says that the task itself may be wrong."

**Location:** research doc:13
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the six bullets and their rules in the pattern file; does not establish how agents use them in practice.
**Legibility-target:** for-orchestrator-synthesis

The bullets include "Answered: [yes / partial / no — one phrase on what was / wasn't addressed]" and "Questions I would have asked: [1-3 short questions, only if scope was unclear...]" (`:88`, `:91`). The rules at `:99-129` concern under-specified prompts and choices between interpretations. None mentions a false premise or a wrong assignment.

**Evidence:** `patterns/orchestrated-review.md:79-129`

---

## Claim 6: "All 118 closed build briefs dated December ... have a Goal or Motive heading"

**Location:** research doc:14
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the count and the presence of a heading; does not establish that each heading's text gives a real reason.
**Legibility-target:** for-orchestrator-synthesis

Command: `ls docs/working/briefs/closed/2026-12-*.md | wc -l; grep -LE '^## (Goal|Motive)' docs/working/briefs/closed/2026-12-*.md`, at 2026-12-25T22:04:33Z. It printed `118` and listed no file. The `grep` exit code was 1, with no file listed.

**Evidence:** `fcr1/grep.txt`

---

## Claim 7: What the two named suites check

**Location:** research doc:18-19
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the assertions that read the guide and its index, and that both suites pass at this commit; does not cover the full test suite.
**Legibility-target:** for-orchestrator-synthesis

- `subagent-context-delivery.bats` lists the guide in `FILES`. It refuses `sub-?agents? cannot read|cannot read (your|the orchestrator.s) (files|filesystem)|...` and `cacheable`.
- `guide-index-sync.bats` requires `grep -q "($basename)" "$INDEX"` for each guide.

Command: `timeout 100 bats test/skills/subagent-context-delivery.bats test/guide-index-sync.bats`, exit 0, 2026-12-25T22:04:32Z, 10 of 10 ok.

**Evidence:** `test/skills/subagent-context-delivery.bats:17-51`, `test/guide-index-sync.bats:14-46`, `fcr1/bats.txt`

---

## Claim 8: The change stays within `Paths:`; the guide grows by at most about 25 lines; "Size: under 20 lines"

**Location:** research doc:20, :73
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers changed paths and line counts at 6a59b57e; does not run the merge gate.
**Legibility-target:** for-orchestrator-synthesis

`git diff --numstat main...HEAD` gives 12 added and 3 removed for the guide, and 1 and 1 for the index. The guide's net growth is 9 lines. The three `docs/reviews/` files are not on the `Paths:` line. The dev-cycle skill says that is intended: "never one under `docs/reviews/`: the brief's own reviews land unlisted" (`skills/dev-cycle/SKILL.md`, step 8). The brief's status line is still `open`, which its criterion 10 leaves to the merging change.

**Evidence:** `docs/working/briefs/2026-12-25-subagent-briefs-push-back.md`, `skills/dev-cycle/SKILL.md:1155-1185`

---

## Claim 9: `loop_prompt` "already lists named reasons to stop"

**Location:** research doc:24
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the presence of a named list; does not establish that the list is exhaustive, since other passages of the prompt add stops (a missing workflow file, an unresolvable conflict, a wait over 30 minutes).
**Legibility-target:** for-orchestrator-synthesis

The prompt says "on a stop condition: adding a dependency, a symlink on a self-merge brief, an edit these rules forbid, or a --check refusal you cannot fix within Paths:." (excerpt ends inside `loop_prompt`; the rest was read).

**Evidence:** `scripts/build-loop.sh:2473`

---

## Claim 10: The failure-pattern grep, its hits, their topics, and what FP-085 says

**Location:** research doc:28-30
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the hit list and the one-line topics against each entry's symptom text; does not cover the commits or docs the entries reference.
**Legibility-target:** for-orchestrator-synthesis

Command: `grep -cinE 'sub-?agent|brief|premise|prompt|guides?/' docs/failure-patterns.md`, 2026-12-25T22:04:33Z. It gives 9 hits: FP-085 and exactly the eight others named. FP-085 reads `k3-uniformity-clause-read-as-license-for-lean-briefs`.

The topics fit: FP-016 test network calls; FP-031 downloads; FP-076 and FP-219 permissions; FP-091 pricing; FP-212 and FP-213 brief bookkeeping; FP-226 `build-loops-briefed-their-reviewers-with-the-reviewed-worktrees-own-skill-files`.

**Evidence:** `docs/failure-patterns.md:159-369`, `fcr1/grep.txt`

---

## Claim 11: The draft said "say so with your evidence and stop there"; the brief asks for "check the evidence" and "not firmer wording"

**Location:** research doc:36-38
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the quotation and the brief's request; does not judge the design choice.
**Legibility-target:** for-orchestrator-synthesis

The draft reads "say so with your evidence and stop there. That is a complete and useful result." The brief's criterion 3 asks the reader "to check its evidence before sending the brief again, and not to send the same brief with firmer wording". The research doc's quotation marks around that second pair paraphrase the criterion.

**Evidence:** `aac00752:docs/working/drafts-2026-12-25-harness-comfort/brief-pushback.md`, `docs/working/briefs/2026-12-25-subagent-briefs-push-back.md`

---

## Claim 12a: "16 files hold a prompt template, or a list of what a prompt for another agent or session must contain"

**Location:** research doc:42-61
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers all 16 rows, each opened at its dispatch passage and holding what its row says, and a separate keyword search of the seven directories; does not establish that no file with unusual wording was missed.
**Legibility-target:** for-author

All 16 rows are right. One file outside the list arguably meets the doc's own definition: `workflows/divergent-design.md`. Its "The mapping" list says what goes into the criterion sub-agents' prompts:

> Pass each candidate's short name, its step-3 compatibility-matrix row, and its one-line description as the item context in the prompt ... so everything they score on must be in the prompt.

(`workflows/divergent-design.md:213`; excerpt ends inside the list, which continues through criteria, scoring and decision-intent — read.)

It supplies inputs to `matrix-analysis`, which is listed and builds the actual prompt, so leaving it out is defensible. The doc does not mention it among its exclusions. The precise version would add it to "Left out of the count" with that reason, or count 17.

**Evidence:** `workflows/divergent-design.md:207-222`, `skills/matrix-analysis/SKILL.md:162-250`

---

## Claim 12b: "None has such a line. None was changed." and `parallel-worktrees.md` is "the only one of these files that points to the guide"

**Location:** research doc:42, :58; also :103 ("15 of the 16 template files not pointing to the guide")
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers wording that lets a dispatched agent say its brief is wrong, and references to `sub-agent-briefing`, in the 16 files; does not cover prompts composed at run time.
**Legibility-target:** for-orchestrator-synthesis

Searches for push-back, wrong-brief and false-premise wording found nothing of the kind in the 16 files, and none of them is in the diff (paraphrased — no quote available because the claim covers absence of matches). The only pointer is "See `guides/sub-agent-briefing.md`." at `workflows/parallel-worktrees.md:34`, so 15 of 16 is right.

**Evidence:** `workflows/parallel-worktrees.md:34`

---

## Claim 13: "The goal preamble and Goal-Alignment Note that six of the others cite (code-review, draft-review, matrix-analysis, onboarding, task decomposition, spike)"

**Location:** research doc:46
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers which of the other 15 files cite the pattern file and which part; does not cover citing files outside the table.
**Legibility-target:** for-author

Exactly those six cite `patterns/orchestrated-review.md`, and the other nine do not. Five cite both the preamble and the note. `workflows/codebase-onboarding.md` cites the pattern in general and the note only: "`Goal-Alignment Note`: per the [orchestrated review pattern](...#goal-alignment-self-report)" (`:95`). Its template opens with an onboarding-intent paragraph instead of the goal preamble (`:84`). So a line added to the preamble section would not reach onboarding through its citation. The precise version is "six cite this file; all six the note, five the preamble too".

**Evidence:** `workflows/codebase-onboarding.md:7`, `workflows/codebase-onboarding.md:82-95`, `workflows/spike.md:140-143`, `workflows/task-decomposition.md:96-99`, `skills/code-review/SKILL.md:300`, `skills/code-review/SKILL.md:550`, `skills/draft-review/SKILL.md:189`, `skills/draft-review/SKILL.md:208`, `skills/matrix-analysis/SKILL.md:166`, `skills/matrix-analysis/SKILL.md:232`

---

## Claim 14: The exclusions (lite-review.py, cross-model-review.py, test runners, ai-personas-critique)

**Location:** research doc:65
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the no-tools prompts and the inline personas; does not establish what a parent orchestrator sends when it dispatches the personas skill itself.
**Legibility-target:** for-orchestrator-synthesis

- `scripts/lite-review.py:251` passes `"--tools", ""`, and its system prompt says "You cannot run commands or read files".
- `scripts/cross-model-review.py:12` says "the model gets NO tools", and its template says the same.
- `skills/ai-personas-critique/SKILL.md` says "Personas run inline in a single pass" (Step 5) and has each section open with the preamble.

**Evidence:** `scripts/lite-review.py:110-126`, `scripts/lite-review.py:242-262`, `scripts/cross-model-review.py:12`, `scripts/cross-model-review.py:94-130`, `skills/ai-personas-critique/SKILL.md:115-165`

---

## Claim 15: Plan and dev-cycle details (no room in `Paths:` for a plan file; the guide's installed copy follows at the next install; the two transcript search strings)

**Location:** research doc:73-78, :103
**Type:** Configuration / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the `Paths:` line, the install source list and the match between search strings and guide text; does not run an install or a revert.
**Legibility-target:** for-orchestrator-synthesis

- `Paths:` names the brief, the research doc, `guides/README.md` and the guide, and no plan file.
- `CLAUDE_HOME_SRC=(global-instructions/CLAUDE.md skills workflows guides patterns hooks scripts)` (`devcontainer-config/install.sh:146`) includes `guides`.
- "brief itself looks wrong" occurs in the paste line (`:18`), and "this brief looks wrong" in the worked example (`:38`).

**Evidence:** `devcontainer-config/install.sh:146`, `guides/sub-agent-briefing.md:18`, `guides/sub-agent-briefing.md:38`

---

## Claim 16: The rubric's rows, statuses and evidence quotes

**Location:** rubric (whole file)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each row against the tree at 5fcfed94 and at 6a59b57e, both evidence quotes and the override scan count; does not check the "Fact-check N" row numbers or the api-consistency source, which sit in reports I was told not to read.
**Legibility-target:** for-orchestrator-synthesis

- **A1:** at 5fcfed94 the table had 15 rows and no `guides/parallel-sessions.md`; it now has the row and says 16.
- **A2:** the old text was "that most of the others cite"; it now names six.
- **C1 to C3:** the old wording was "closed in December", a topic list that did not cover FP-226, and "say so and stop there". All three are changed.
- **C4:** the note is in "For the dev cycle", in the first bullet.
- **Evidence quotes:** both match, at `guides/sub-agent-briefing.md:109` and `:18`.
- **Skipped-critic signal:** the diff outside `docs/` is the two guide files, as stated.
- **Override scan:** `timeout 60 python3 scripts/override-log-prefilter.py --range main...5fcfed94 --branch docs/sub-agent-push-back`, exit 0, 2026-12-25T22:05:10Z, prints "207 of 1189 rows".

**Evidence:** `5fcfed94:docs/working/research-2026-12-25-subagent-briefs-push-back.md`, `fcr1/prefilter.txt`

---

## Claim 17a: Commit 5fcfed94: "The research doc lists the 15 files whose prompt templates would need the line"

**Location:** commit 5fcfed94, message body
**Type:** Reference
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the number as a count of the repo's template files; does not affect the current research doc, which says 16.
**Legibility-target:** for-orchestrator-synthesis

The doc at that commit did list 15, but `guides/parallel-sessions.md` also qualifies: "Each session gets a self-contained prompt. ... Include:" followed by a list and an example prompt. This is rubric row A1. Commit 6a59b57e corrects it: "it is 16 files, not the 15 that the first commit's message says". Nothing is left to fix short of rewriting history.

**Evidence:** `guides/parallel-sessions.md:27-50`, commit 6a59b57e

---

## Claim 17b: The rest of both commit messages

**Location:** commits 5fcfed94 and 6a59b57e
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the described edits, "none is changed", the draft wording, the correction to 16, "Six of them", the row list and "17 code lines"; "The guide itself had no findings" is checked against the rubric only, not the pass-1 reports.
**Legibility-target:** for-orchestrator-synthesis

12 + 3 + 1 + 1 = 17 changed lines outside `docs/`. The rubric holds A1, A2 and C1 to C4, none of them against the guide's text. The draft's "stop there" and the guide's "in place of the answer" are both exact. "It is 16 files" carries the borderline case in Claim 12a.

**Evidence:** commits 5fcfed94 and 6a59b57e, `guides/sub-agent-briefing.md:18`, rubric

---

## Claims Requiring Attention

### Incorrect
- **Claim 17a** (commit 5fcfed94): says 15 template files; it is at least 16. Already corrected in 6a59b57e and rubric row A1, so no action.

### Stale
None.

### Mostly Accurate
- **Claim 12a** (research doc:42): `workflows/divergent-design.md:207-222` also lists what sub-agent prompts must contain, by way of `matrix-analysis`. Name it under "Left out of the count" with that reason, or count it.
- **Claim 13** (research doc:46): six files cite the pattern, but `workflows/codebase-onboarding.md` cites only the note, not the goal preamble.

### Unverifiable
None.

Both open items concern only the research doc and do not change what the guide tells a reader.

## Goal-Alignment Note
- Success criterion (restated verbatim): A code fact-check report in the format of the code-fact-check skill, returned as text in your final message.
- Answered: yes — all 11 points of the brief were checked
- Out of scope: the two pass-1 reports in `docs/reviews/`, so the rubric's "Fact-check N" source numbers are unchecked; the full test suite and the merge gate were not run
- Escalate: nothing
- Decisions I made: rated the 16-file count Mostly accurate over the borderline `divergent-design.md`, where Verified was defensible; rated the first commit's "15" Incorrect although a later commit corrects it; grouped agreeing claims, so the total counts groups and split parts
