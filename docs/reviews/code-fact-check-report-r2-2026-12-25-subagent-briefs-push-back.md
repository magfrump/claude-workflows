Commit: 6a59b57e

# Code Fact-Check Report

**Commit:** 6a59b57e
**Repository:** claude-workflows (`/workspace/.worktrees/wt-2026-12-25-subagent-briefs-push-back`)
**Scope:** `git diff main...HEAD` on `docs/sub-agent-push-back`: two guide files, the research doc, the rubric and both commit messages. The earlier pass's fact-check and API-consistency reports were not read, as briefed.
**Checked:** 2026-12-25
**Total claims checked:** 21 (closely related claims grouped; 12 and 17 are split)
**Summary:** 18 verified, 1 mostly accurate, 1 stale, 0 incorrect, 1 unverifiable

No claim matches an entry in `docs/reviews/hallucination-patterns.md`, and there is nothing to add to it.
Paths are relative to the worktree. `SCRATCH` = `/tmp/claude-1000/s/314483783957/scratchpad/2026-12-25-subagent-briefs-push-back/fcr2`. Every executed command ran with the worktree as its working directory.

---

## Claim 1: Rubric rows A1, A2 and C1 to C4, each "Fixed"

**Location:** `docs/reviews/code-review-rubric-2026-12-25-subagent-briefs-push-back.md:18-36`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers what each row says of 5fcfed94 and that 6a59b57e fixes it; does not establish that the "Fact-check 9a"-style source labels match the earlier report, which I was told not to read.
**Legibility-target:** for-orchestrator-synthesis

`git diff 5fcfed94 6a59b57e` changes each passage named:
- **A1:** "**15 files**" became "**16 files**", with a `guides/parallel-sessions.md` row added.
- **A2:** "most of the others cite" became "six of the others cite", and the six are named.
- **C1:** "closed in December" became "closed build briefs dated December". The correction matters: four November-dated briefs also closed in December (paraphrased — no quote available because it is a count from `git log`).
- **C2:** the topic list gained "which copy of a skill file a reviewer's brief names".
- **C3:** the draft quotation gained "with your evidence".
- **C4:** the dev-cycle section gained "the Goal-Alignment Note is still owed".

**Evidence:** `docs/working/research-2026-12-25-subagent-briefs-push-back.md:14`, `:30`, `:36`, `:42-61`, `:105`

---

## Claim 2: Rubric "Confirmed Good" rows, evidence quotes and skipped-critic signal

**Location:** `docs/reviews/code-review-rubric-2026-12-25-subagent-briefs-push-back.md:48-70`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers both quotes at their cited lines and the list of non-`docs/` files; "say the same five things" holds for the kinds of instruction, but does not establish that the example repeats every trigger (it omits "criteria conflict").
**Legibility-target:** for-orchestrator-synthesis

- `guides/sub-agent-briefing.md:109`: "If any of the first six are missing, expect proportionally worse output."
- `guides/sub-agent-briefing.md:18`: "do the sound part and name the rest".
- Outside `docs/`, the diff touches only `guides/README.md` and `guides/sub-agent-briefing.md` (paraphrased — no quote available because it is a file list).

**Evidence:** `guides/sub-agent-briefing.md:18`, `:38`, `:109`

---

## Claim 3: "Scan: pre-filter, 207 of 1189 rows" and "No prior overrides matched this diff"

**Location:** `docs/reviews/code-review-rubric-2026-12-25-subagent-briefs-push-back.md:42-44`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the count at 5fcfed94 and the rows naming a changed guide or this branch; does not establish that all 207 candidate rows were judged irrelevant, since I did not read the rest.
**Legibility-target:** for-orchestrator-synthesis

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

This describes how the earlier pass was run. Checking it needs that session's dispatch transcripts (paraphrased — no quote available because the claim is about events outside the repo).

**Evidence:** `docs/reviews/code-review-rubric-2026-12-25-subagent-briefs-push-back.md:8`

---

## Claim 5: Research doc, "What exists": the guide, its index line and the draft

**Location:** `docs/working/research-2026-12-25-subagent-briefs-push-back.md:10-12`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the guide's structure, the single index line and the draft at aac00752; does not assess the draft's own claims.
**Legibility-target:** for-orchestrator-synthesis

The guide has one worked example with "Why this works:", anti-patterns 1 to 5, the counting sentence at `:109` and "## When to dispatch sub-agents at all". `guides/README.md:59` is its only index line. The draft's first half is "## For `guides/sub-agent-briefing.md`", and README items 5 and 7 are "Room to push back in briefs" and "The why in each brief".

**Evidence:** `guides/sub-agent-briefing.md:22-119`, `guides/README.md:59`

---

## Claim 6: What the Goal-Alignment Note's bullets allow, and "None of them says that the task itself may be wrong"

**Location:** `docs/working/research-2026-12-25-subagent-briefs-push-back.md:13`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the canonical note and its two optional-bullet sections; does not establish that an agent could not use `Escalate:` that way on its own initiative.
**Legibility-target:** for-orchestrator-synthesis

- `patterns/orchestrated-review.md:88`: "Answered: [yes / partial / no — one phrase on what was / wasn't addressed]"
- `:90`: "Escalate: [what the orchestrator should action separately, or "nothing"]"
- `:91`: the questions bullet applies "only if scope was unclear".

Neither these nor the optional-bullet rules mention a false premise or a wrong task (paraphrased — no quote available because the claim is an absence).

**Evidence:** `patterns/orchestrated-review.md:79-140`

---

## Claim 7: "All 118 closed build briefs dated December ... have a Goal or Motive heading"

**Location:** `docs/working/research-2026-12-25-subagent-briefs-push-back.md:14`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the count and the presence of a heading; does not establish that each section states a useful reason, or that one-off prompts lack one.
**Legibility-target:** for-orchestrator-synthesis

There are 118 matching files, and `grep -LE` lists none.

Command: `ls docs/working/briefs/closed/2026-12-*.md | wc -l; grep -LE '^## (Goal|Motive)' docs/working/briefs/closed/2026-12-*.md`; `grep -L` exit 1 with no file listed; 2026-12-25T22:05:32Z.

**Evidence:** `SCRATCH/briefs.txt`

---

## Claim 8: Invariants: what the two test suites check, and the `Paths:` and size limits

**Location:** `docs/working/research-2026-12-25-subagent-briefs-push-back.md:18-20`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the checks that read these guides and their passing at 6a59b57e; does not cover the full suite or the merge gate.
**Legibility-target:** for-orchestrator-synthesis

- `test/skills/subagent-context-delivery.bats` greps the guide for `sub-?agents? cannot read|...` and for `cacheable`.
- `test/guide-index-sync.bats` requires `grep -q "($basename)" "$INDEX"`.
- The guide changes by +12/−3, under the brief's "about 25 lines".
- Outside `docs/reviews/`, every changed file is on the `Paths:` line. `skills/dev-cycle/SKILL.md` (step 8) says "the brief's own reviews land unlisted".

Command: `bats test/skills/subagent-context-delivery.bats test/guide-index-sync.bats`; exit 0, 10 of 10 ok; 2026-12-25T22:04:23Z.

**Evidence:** `SCRATCH/bats.txt`, `test/guide-index-sync.bats:28`

---

## Claim 9: "`loop_prompt` ... already lists named reasons to stop"

**Location:** `docs/working/research-2026-12-25-subagent-briefs-push-back.md:24`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the named stop reasons; does not establish that the loop prompt asks for evidence (it asks for a short REASON), so "ask for evidence" describes the guide's line only.
**Legibility-target:** for-orchestrator-synthesis

`scripts/build-loop.sh`, inside `loop_prompt`: "on a stop condition: adding a dependency, a symlink on a self-merge brief, an edit these rules forbid, or a --check refusal you cannot fix within Paths:." (excerpt ends inside `loop_prompt()`, which continues to its closing brace — read)

**Evidence:** `scripts/build-loop.sh:2473`

---

## Claim 10: The failure-pattern grep, its hits and what they concern; FP-085

**Location:** `docs/working/research-2026-12-25-subagent-briefs-push-back.md:28-30`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the hit list and the one-line topic given for each; does not establish that no other library entry is relevant.
**Legibility-target:** for-orchestrator-synthesis

The grep returns exactly nine entries: FP-085 and the eight named. FP-085 is "k3-uniformity-clause-read-as-license-for-lean-briefs". The topics fit:

| Topic given | Entries |
|---|---|
| Test network calls | FP-016 |
| Download checks | FP-031 |
| Permissions | FP-076, FP-219 |
| Pricing notes | FP-091 |
| Brief bookkeeping | FP-212, FP-213 |
| Which skill-file copy | FP-226 |

Command: `grep -inE 'sub-?agent|brief|premise|prompt|guides?/' docs/failure-patterns.md`; exit 0; 2026-12-25T22:05:32Z.

**Evidence:** `SCRATCH/fpgrep.txt`, `docs/failure-patterns.md:228`

---

## Claim 11: Design choices: the draft's wording, the guide's wording and what the brief asks

**Location:** `docs/working/research-2026-12-25-subagent-briefs-push-back.md:36-38`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the quoted draft and guide text and the substance of criterion 3; the two phrases attributed to the brief are condensed, not verbatim.
**Legibility-target:** for-orchestrator-synthesis

- Draft: "say so with your evidence and stop there".
- Guide `:18`: "say so in place of the answer, with your evidence".
- Brief, criterion 3: "check its evidence before sending the brief again, and not to send the same brief with firmer wording".
- Guide `:20` has both outcomes in one sentence: "If the evidence holds, fix or drop the brief; if it doesn't, send it back with what you found."

**Evidence:** `guides/sub-agent-briefing.md:18-20`, `docs/working/briefs/2026-12-25-subagent-briefs-push-back.md`

---

## Claim 12a: Each of the 16 table rows says what its file holds

**Location:** `docs/working/research-2026-12-25-subagent-briefs-push-back.md:44-61`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers all 16 rows against the relevant part of each file; does not establish that the list is complete (12b).
**Legibility-target:** for-orchestrator-synthesis

I searched each listed file and read its prompt or dispatch text. Samples:
- `workflows/codebase-onboarding.md:82`: "**Sub-agent briefing template.**"
- `workflows/spike.md:140-143`: what to carry in "each dispatch".
- `guides/parallel-sessions.md:25`: "Each session gets a self-contained prompt. ... Include:", then a list and an example. The file calls itself "a guide for the human developer".
- `skills/constraints-builder/references/reader-brief.md`: "The brief below goes to each reader **verbatim**".
- `skills/dev-cycle/SKILL.md:38-40`: "Every subagent brief this cycle writes ... and every build brief (step 8) says so."

The other rows also match (paraphrased — no quote available because the behaviour spans many files).

**Evidence:** `workflows/codebase-onboarding.md:82-95`, `workflows/spike.md:138-145`, `guides/parallel-sessions.md:23-47`, `skills/dev-cycle/SKILL.md:38-40`

---

## Claim 12b: "**16 files** hold a prompt template, or a list of what a prompt for another agent or session must contain"

**Location:** `docs/working/research-2026-12-25-subagent-briefs-push-back.md:42`
**Type:** Architectural
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers my own search of the seven named directories against the doc's stated definition; does not claim the unlisted file needs the line.
**Legibility-target:** for-author

One file meets the definition's second half and is neither listed nor in the "Left out of the count" paragraph: `workflows/divergent-design.md`. Its matrix-calibration step says what the scoring sub-agents' prompts must hold (`:213`):

> "Pass each candidate's short name, its step-3 compatibility-matrix row, and its one-line description as the item context in the prompt ... so everything they score on must be in the prompt."

(excerpt is from one bullet; the section continues to `:218` — read)

It is a borderline case. The step supplies inputs to `matrix-analysis`, whose own prompt list is counted, so a push-back line there would add nothing. The count is right if such inputs are excluded.

**Precise version:** keep 16 and add `workflows/divergent-design.md` to the "Left out" paragraph, "whose matrix step feeds `matrix-analysis`'s prompts". I found no other omission.

**Evidence:** `workflows/divergent-design.md:207-218`, `docs/working/research-2026-12-25-subagent-briefs-push-back.md:42`, `:65`

---

## Claim 12c: No listed file has such a line or was changed; one points to the guide ("15 of the 16" do not); six cite the pattern

**Location:** `docs/working/research-2026-12-25-subagent-briefs-push-back.md:42`, `:46`, `:58`, `:105`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers all 16 files by search; does not establish that all six cite both parts of the pattern (onboarding cites the Goal-Alignment Note but not the goal preamble).
**Legibility-target:** for-orchestrator-synthesis

- **No such line:** searches for push-back and wrong-brief wording hit only the guide and its index line (paraphrased — no quote available because the claim is an absence).
- **None changed:** none of the 16 is in the branch diff.
- **Guide pointer:** only `workflows/parallel-worktrees.md:34` has one: "See `guides/sub-agent-briefing.md`."
- **Pattern citations:** besides the pattern file itself, exactly code-review, draft-review, matrix-analysis, codebase-onboarding, task-decomposition and spike name `orchestrated-review`.

**Evidence:** `workflows/parallel-worktrees.md:34`, `workflows/codebase-onboarding.md:95`

---

## Claim 13: "Left out of the count" reasons

**Location:** `docs/working/research-2026-12-25-subagent-briefs-push-back.md:65`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the two scripts and the personas skill; the `test/skills/` runners were not opened, and the paragraph's completeness is 12b.
**Legibility-target:** for-orchestrator-synthesis

- `scripts/lite-review.py:251` passes `"--tools", ""`.
- `scripts/cross-model-review.py:12`: "the model gets NO tools".
- `skills/ai-personas-critique/SKILL.md:117`: "Personas run inline in a single pass".

**Evidence:** `scripts/lite-review.py:110-126`, `:251`, `scripts/cross-model-review.py:12`, `:94`, `skills/ai-personas-critique/SKILL.md:117-131`

---

## Claim 14: Plan notes: size, one directory, no enforcement file, installed copy follows at the next install

**Location:** `docs/working/research-2026-12-25-subagent-briefs-push-back.md:73-78`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the diff's size and paths and that the installer's source list includes `guides`; does not establish that an install or the revert command was run.
**Legibility-target:** for-orchestrator-synthesis

Outside `docs/` the diff is 13 added and 4 removed lines, all under `guides/`. `devcontainer-config/install.sh:146`: "CLAUDE_HOME_SRC=(global-instructions/CLAUDE.md skills workflows guides patterns hooks scripts)".

**Evidence:** `devcontainer-config/install.sh:146`

---

## Claim 15: Six elements, agreed everywhere

**Location:** `guides/README.md:59`, `guides/sub-agent-briefing.md:7-16`, `:98-109`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the heading, list, checklist, closing sentence and index line, and the rest of the repo outside `docs/`, `runs/` and `archive/`; does not cover historical text in those three.
**Legibility-target:** for-orchestrator-synthesis

The heading says "The six elements". The list has items 1 to 6, the checklist has the same six before the optional do-not item, and `:109` says "the first six". The index line says "Six elements" and names the same six in order. No remaining text outside the excluded directories says five about this guide (paraphrased — no quote available because the claim is an absence).

**Evidence:** `guides/README.md:59`, `guides/sub-agent-briefing.md:7-16`, `:98-109`

---

## Claim 16: The paste line, reader's paragraph, worked example and checklist agree, and the example's paragraph fits its brief

**Location:** `guides/sub-agent-briefing.md:11`, `:16-20`, `:38`, `:46`, `:106`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers consistency between the passages; does not establish the predicted effect on agents (such as "tends to force an answer"), which is guidance rather than a repo fact, and the example omits the "criteria conflict" trigger.
**Legibility-target:** for-orchestrator-synthesis

The example's goal assumes "how the existing auth pipeline works". Its new paragraph denies exactly that: "if each route does its own auth and there is no shared pipeline to follow". Both forms ask for evidence, put the report in place of the answer, call it a complete result, keep the sound part and exclude hard or tedious work. The reader's paragraph and checklist contradict neither.

**Evidence:** `guides/sub-agent-briefing.md:16-46`, `:106`

---

## Claim 17a: Commit 5fcfed94: "The research doc lists the 15 files whose prompt templates would need the line"

**Location:** commit `5fcfed94`, message body
**Type:** Reference / Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the number in the message against the doc then and now; does not call for a history rewrite.
**Legibility-target:** for-author

The doc said "**15 files**" at that commit and says "**16 files**" now. The next commit's message corrects it: "it is 16 files, not the 15 that the first commit's message says". Rubric row A1 records it. **No further action needed.**

**Evidence:** `docs/working/research-2026-12-25-subagent-briefs-push-back.md:42`, commit `6a59b57e`

---

## Claim 17b: The rest of commit 5fcfed94's message

**Location:** commit `5fcfed94`, message body
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the listed guide changes, "none is changed" and the wording note; does not cover the file count (17a).
**Legibility-target:** for-orchestrator-synthesis

The sixth element, paste line, reader's paragraph, worked example, checklist and index line are all in that commit's diff. The draft said "stop there" and the guide says "in place of the answer".

**Evidence:** `guides/sub-agent-briefing.md:16-20`, `:38`, `:106`, `guides/README.md:59`

---

## Claim 18: Commit 6a59b57e's message

**Location:** commit `6a59b57e`, message
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the 15-to-16 correction, "Six of them, not most", the row list, the size and the skipped critics; "The guide itself had no findings" was checked against the rubric only.
**Legibility-target:** for-orchestrator-synthesis

- The size is right: 13 added plus 4 removed lines outside `docs/` make 17.
- The rubric's rows are A1, A2 and C1 to C4, and none asks for a change to the guide's text. C4 concerns a possible later use of the paste line in another file.
- The rubric lists security-reviewer and performance-reviewer as skipped: "Prose guidance only".

**Evidence:** `docs/reviews/code-review-rubric-2026-12-25-subagent-briefs-push-back.md:18-70`

---

## Claims Requiring Attention

### Incorrect
None.

### Stale
- **Claim 17a** (commit `5fcfed94`): the message says 15 files and the doc now says 16. Already corrected in 6a59b57e's message; nothing to do.

### Mostly Accurate
- **Claim 12b** (`docs/working/research-2026-12-25-subagent-briefs-push-back.md:42`): `workflows/divergent-design.md:213` also says what sub-agents' prompts must contain, and is neither counted nor listed as left out. Add it to the "Left out" paragraph. Research doc only; the guide is unaffected.

### Unverifiable
- **Claim 4** (`docs/reviews/code-review-rubric-2026-12-25-subagent-briefs-push-back.md:8`): how the earlier pass briefed its agents. Needs that session's transcripts.

## Goal-Alignment Note
- Success criterion (restated verbatim): A code fact-check report in the format of the code-fact-check skill, returned as text in your final message.
- Answered: yes. All 11 items in the brief were checked.
- Out of scope: the earlier pass's two reports, as briefed; the full test suite; whether the guidance changes agent behaviour.
- Escalate: nothing
- Decisions I made: rated 12b Mostly accurate rather than Verified, because the file meets the doc's literal definition; the defensible alternative is that `matrix-analysis` already covers it. Rated 17a Stale rather than Incorrect, because the message matched the doc at its own commit.
