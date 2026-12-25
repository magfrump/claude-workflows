Commit: 6a59b57e

# Code Fact-Check Report

**Commit:** 6a59b57e
**Repository:** claude-workflows, worktree `/workspace/.worktrees/wt-2026-12-25-subagent-briefs-push-back`
**Scope:** `git diff main...HEAD` (guide, index line, research doc, pass-1 rubric, both commit messages). The other two `docs/reviews/` files with this stem were not read as subjects, as instructed. Some of their lines appeared in one repo-wide grep and were not used.
**Checked:** 2026-12-25
**Total claims checked:** 20 (related claims grouped; 18 is split)
**Summary:** 17 verified, 1 mostly accurate, 0 stale, 1 incorrect, 1 unverifiable

The one Incorrect verdict is the first commit's count of 15 files. The second commit's message and the research doc already correct it. The guide text has no accuracy problem. No claim matches a pattern in `docs/reviews/hallucination-patterns.md`.

**Execution provenance** (cwd for all: the worktree; output in the scratch directory `/tmp/claude-1000/s/314483783957/scratchpad/2026-12-25-subagent-briefs-push-back/fcr3/`):
- **E1**, `bats.txt`: `timeout 100 bats test/skills/subagent-context-delivery.bats test/guide-index-sync.bats`, 2026-12-25T22:04:15Z, exit 0, `1..10`, all ok.
- **E2**, `greps.txt`, 2026-12-25T22:05:23Z:
  - `ls docs/working/briefs/closed/2026-12-*.md | wc -l`
  - `grep -LE '^## (Goal|Motive)' docs/working/briefs/closed/2026-12-*.md`, exit 1 (nothing listed)
  - `grep -inE 'sub-?agent|brief|premise|prompt|guides?/' docs/failure-patterns.md`, piped to extract the IDs
  - `git diff --numstat main...HEAD -- guides`
  - `python3 scripts/override-log-prefilter.py --range main...5fcfed94 --branch docs/sub-agent-push-back`, first line only
  - Exit codes of the piped commands were not recorded separately; their output is complete in the file.

---

## Claim 1: Rubric rows A1, A2, C1 to C4: each finding, and its status "Fixed"

**Location:** `docs/reviews/code-review-rubric-2026-12-25-subagent-briefs-push-back.md` (Must Address and Consider tables)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that each described defect was in 5fcfed94 and is changed in 6a59b57e; does not establish that the severities or tiers are right.
**Legibility-target:** for-orchestrator-synthesis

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

- The scan re-run prints `207 of 1189 rows (...); range main...5fcfed94`. Over `main...HEAD` it is 208 rows, which matters only to a later pass. I ran the worktree's script, which does not differ from main's; the installed copy was not run.
- Both quotes are at the cited lines: `guides/sub-agent-briefing.md:109` "If any of the first six are missing" and `:18` "do the sound part and name the rest".
- Outside `docs/`, the diff holds only `guides/README.md` and `guides/sub-agent-briefing.md`.

**Evidence:** `guides/sub-agent-briefing.md:18`, `guides/sub-agent-briefing.md:109`, E2 `greps.txt`

---

## Claim 3: Rubric: "Every agent followed its installed skill file. The shared review text went to each agent as one file to read"; the "Fact-check N" source numbers

**Location:** `docs/reviews/code-review-rubric-2026-12-25-subagent-briefs-push-back.md` (header paragraph, Source columns)
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** High
**Verification mode:** static
**Scope:** Covers only that these cannot be checked from what this run may read; does not suggest that they are wrong.
**Legibility-target:** for-orchestrator-synthesis

The first statement describes an earlier session's dispatches (paraphrased — no quote available because no file I may read records them). The source numbers point into the pass-1 fact-check report, which my brief excludes. Checking them would need the pass-1 transcripts and that report.

**Evidence:** `docs/reviews/code-review-rubric-2026-12-25-subagent-briefs-push-back.md`

---

## Claim 4: Research doc, "What exists": the guide's structure, the index line, where the draft is

**Location:** `docs/working/research-2026-12-25-subagent-briefs-push-back.md:10-12`
**Type:** Architectural / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the structure and that the draft exists; does not judge the draft.
**Legibility-target:** for-orchestrator-synthesis

- The guide has one worked example with "Why this works:" (`:22`, `:40`), five anti-patterns (`:52` "### 1. Omitted paths" to `:88` "### 5. Missing goal preamble"), a checklist whose closing sentence counts (`:109`), and "## When to dispatch sub-agents at all" (`:111`).
- `guides/README.md:59` is the only index line for it.
- `git show aac00752:...` returns both files. The guide text is the first half of `brief-pushback.md`, and README items 5 and 7 are "Room to push back in briefs" and "The why in each brief".

**Evidence:** `guides/sub-agent-briefing.md:7-119`, `guides/README.md:59`

---

## Claim 5: "Its `Answered: no`, `Escalate:` and `Questions I would have asked` bullets let an agent report a gap or an ambiguity after doing the task. None of them says that the task itself may be wrong."

**Location:** `docs/working/research-2026-12-25-subagent-briefs-push-back.md:13`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the wording of all six bullets and their rules; does not establish that no agent ever reported a wrong brief through `Escalate:`, whose open wording would not forbid it.
**Legibility-target:** for-orchestrator-synthesis

- `patterns/orchestrated-review.md:88`: "Answered: [yes / partial / no — one phrase on what was / wasn't addressed]".
- `:90`: "Escalate: [what the orchestrator should action separately, or "nothing"]".
- `:91`: "only if scope was unclear".
- The note goes "at the end of its required output" (`:81`). The rules at `:99-129` speak of under-specified scope and silent choices, never of a false premise.

**Evidence:** `patterns/orchestrated-review.md:79-129`

---

## Claim 6: "All 118 closed build briefs dated December ... have a Goal or Motive heading"; "`grep -LE '^## (Goal|Motive)'` lists none"

**Location:** `docs/working/research-2026-12-25-subagent-briefs-push-back.md:14`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the count and that a heading is there; does not establish that each section states a real reason, nor the inference that any gap is in one-off prompts.
**Legibility-target:** for-orchestrator-synthesis

The glob matches 118 files, and the grep lists none of them.

**Evidence:** E2 `greps.txt`, `docs/working/briefs/closed/`

---

## Claim 7: "Invariants": what the two suites check; the change stays within `Paths:`; the guide grows by at most about 25 lines

**Location:** `docs/working/research-2026-12-25-subagent-briefs-push-back.md:18-20`
**Type:** Behavioral / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers what the suites assert about these two files, that both pass, and the size; does not establish that the merge gate accepts the branch (`--check` was not run).
**Legibility-target:** for-orchestrator-synthesis

- `test/skills/subagent-context-delivery.bats` lists `guides/sub-agent-briefing.md` in `FILES`. It greps for "sub-?agents? cannot read|cannot read (your|the orchestrator.s) (files|filesystem)|Paste skill file contents|..." and for `cacheable`. The doc's summary leaves out the "Paste ... contents" phrases, which does not matter here.
- `test/guide-index-sync.bats` requires `($basename)` in the index.
- All 10 tests pass.
- The guide's numstat is +12/-3, a net 9 lines.
- The branch also adds three `docs/reviews/` files that `Paths:` does not list. That is the expected form: `skills/dev-cycle/SKILL.md` step 8 says "never one under `docs/reviews/`: the brief's own reviews land unlisted".

**Evidence:** `test/skills/subagent-context-delivery.bats:17-55`, `test/guide-index-sync.bats:14-45`, E1 `bats.txt`, E2 `greps.txt`

---

## Claim 8: "The build-loop prompt (`loop_prompt` in `scripts/build-loop.sh`) already lists named reasons to stop."

**Location:** `docs/working/research-2026-12-25-subagent-briefs-push-back.md:24`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the list of stop reasons; does not say that the loop prompt asks for evidence (it asks for a short REASON), since that half of the sentence describes the guide's line.
**Legibility-target:** for-orchestrator-synthesis

`scripts/build-loop.sh:2494`: "on a stop condition: adding a dependency, a symlink on a self-merge brief, an edit these rules forbid, or a --check refusal you cannot fix within Paths:". Other lines add an unreadable workflow (`:2480`), an unresolvable conflict (`:2495`) and a wait past 30 minutes (`:2496`). None is a false premise.

**Evidence:** `scripts/build-loop.sh:2473-2499`

---

## Claim 9: The failure-pattern grep, its hits and their topics; what FP-085 says

**Location:** `docs/working/research-2026-12-25-subagent-briefs-push-back.md:28-30`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the hit list and each hit's topic; does not establish that no entry outside this grep is relevant.
**Legibility-target:** for-orchestrator-synthesis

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

## Claim 10: "**16 files** hold a prompt template, or a list of what a prompt for another agent or session must contain."

**Location:** `docs/working/research-2026-12-25-subagent-briefs-push-back.md:42`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the table's 16 rows and my own search of the seven named directories under the doc's definition; does not establish the count under a wider one (any file that mentions a dispatch), nor that the author "read the hits".
**Legibility-target:** for-orchestrator-synthesis

The table has 16 rows and all the files exist. I searched the same directories for dispatch and prompt wording and found no clear omission (paraphrased — no quote available because the claim covers absence across about 90 files). Confidence is medium because these borderline files depend on the definition:
- `workflows/divergent-design.md:213` says what to pass "as the item context in the prompt". That is input to `matrix-analysis`, whose own prompt list is counted.
- `global-instructions/CLAUDE.md:57` says to give each subagent "a focused brief", but does not list what the brief contains.
- `skills/constraints-builder/SKILL.md` and `skills/reader-testing/SKILL.md` only send the reference briefs that are counted.
- `scripts/dd-cross-model-sweep.py` reads its prompt from a file argument and holds no template.
- `scripts/cc-mod-check.sh:110` sends the literal `-p hi`.

**Evidence:** `docs/working/research-2026-12-25-subagent-briefs-push-back.md:44-61`, `workflows/divergent-design.md:213`, `global-instructions/CLAUDE.md:57`, `scripts/dd-cross-model-sweep.py:29-33`, `scripts/cc-mod-check.sh:110`

---

## Claim 11: The "What it holds" column, for each of the 16 rows

**Location:** `docs/working/research-2026-12-25-subagent-briefs-push-back.md:46-61`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that each file holds what its row says; the "six of the others cite" clause in the first row is Claim 12.
**Legibility-target:** for-orchestrator-synthesis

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

## Claim 12: "The goal preamble and Goal-Alignment Note that six of the others cite (code-review, draft-review, matrix-analysis, onboarding, task decomposition, spike)"

**Location:** `docs/working/research-2026-12-25-subagent-briefs-push-back.md:46`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers which of the 15 other files reference the pattern and which of its two parts; does not establish that agents dispatched from them see a line added to the pattern file.
**Legibility-target:** for-author

The six are exactly right: `grep -c orchestrated-review` is non-zero for those six and zero for the other nine. Five of them cite both parts. `workflows/codebase-onboarding.md` cites the pattern in general (`:7`) and the Note (`:95`: "`Goal-Alignment Note`: per the [orchestrated review pattern](...#goal-alignment-self-report)"). It never mentions the goal preamble; its template opens with an "Onboarding intent" instead.

Precise version: "six of the others cite this pattern; onboarding cites only the Note". This matters only if the line is later added to the preamble section, where onboarding would not pick it up.

**Evidence:** `workflows/codebase-onboarding.md:7`, `workflows/codebase-onboarding.md:82-95`, `workflows/spike.md:140-143`, `workflows/task-decomposition.md:96-99`, `skills/matrix-analysis/SKILL.md:221-232`

---

## Claim 13: "None has such a line. None was changed."; `parallel-worktrees.md` is "the only one of these files that points to the guide"; "15 of the 16 template files not pointing to the guide"

**Location:** `docs/working/research-2026-12-25-subagent-briefs-push-back.md:42`, `:58`, `:105`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the 16 files at HEAD; does not count nearby permissions such as "Insufficient information" in matrix-analysis or a build loop's blocked marker, which are not about a wrong brief.
**Legibility-target:** for-orchestrator-synthesis

- A search of the 16 files for premise, push back, "looks wrong" and "wrong brief" hits only `skills/draft-review/SKILL.md:333-347`, which is about the premises of critics' arguments (paraphrased — no quote available because the claim covers absence).
- `sub-agent-briefing` occurs in one of the 16: `workflows/parallel-worktrees.md:34`, "See `guides/sub-agent-briefing.md`". It is a code-span path, not a link, so "points to" is the right wording.
- None of the 16 is in the branch's diff.

**Evidence:** `workflows/parallel-worktrees.md:34`, `skills/draft-review/SKILL.md:333-347`

---

## Claim 14: "Left out of the count": lite-review.py, cross-model-review.py, the test runners, ai-personas-critique

**Location:** `docs/working/research-2026-12-25-subagent-briefs-push-back.md:65`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers no tools, the fixed answer format and the inline preamble; does not judge whether leaving them out is the right choice.
**Legibility-target:** for-orchestrator-synthesis

- `scripts/lite-review.py:251` passes `"--tools", ""`, and its prompts say "Output format, exactly:" (`:116`, `:131`).
- `scripts/cross-model-review.py:12` says "the model gets NO tools", and `:94` has the same format wording.
- `skills/ai-personas-critique/SKILL.md`: "Personas run inline in a single pass", each opening "with the canonical goal preamble".
- `test/skills/generate-reports.bash` is a runner there.

**Evidence:** `scripts/lite-review.py:110-140`, `scripts/lite-review.py:242-255`, `scripts/cross-model-review.py:12`, `scripts/cross-model-review.py:94`, `skills/ai-personas-critique/SKILL.md:117-135`

---

## Claim 15: "Design choices", "Plan" and "For the dev cycle": the draft's wording, "Size: under 20 lines", no room for a plan file, the search strings

**Location:** `docs/working/research-2026-12-25-subagent-briefs-push-back.md:36-38`, `:73`, `:105`
**Type:** Reference / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the checkable facts only; does not judge the rationale, the predictions or the rollback, which concerns a merge that does not exist yet.
**Legibility-target:** for-orchestrator-synthesis

- The draft reads "say so with your evidence and stop there", as quoted.
- The brief's criterion 3 asks for checking the evidence and "not to send the same brief with firmer wording".
- The guides change by 13 added and 4 removed lines, 17 in all.
- The brief's `Paths:` line names four files, none of them a plan.
- "brief itself looks wrong" matches the paste line (`guides/sub-agent-briefing.md:18`), and "this brief looks wrong" matches the worked example (`:38`).

**Evidence:** `docs/working/briefs/2026-12-25-subagent-briefs-push-back.md`, `guides/sub-agent-briefing.md:18`, `guides/sub-agent-briefing.md:38`

---

## Claim 16: The guide and index agree on six elements

**Location:** `guides/README.md:59`, `guides/sub-agent-briefing.md:7-16`, `guides/sub-agent-briefing.md:101-109`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the heading, list, checklist, closing sentence and index line, plus a repo search for leftover "five"; does not cover the installed copy, which changes at the next install.
**Legibility-target:** for-orchestrator-synthesis

- "## The six elements" is followed by six items. The checklist has the same six in the same order, then "**Do-not list** (optional)", so "the first six" is right.
- The index names the same six in order.
- Outside `docs/`, no text still says this guide has five elements. In `docs/working/`, only the branch's own brief does, describing the state before the change.

**Evidence:** `guides/sub-agent-briefing.md:7-16`, `guides/sub-agent-briefing.md:97-109`, `guides/README.md:59`

---

## Claim 17: The paste line, the reader's paragraph, the worked example and the checklist say the same thing, and the new paragraph fits its example

**Location:** `guides/sub-agent-briefing.md:16-20`, `:38`, `:46`, `:106`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers consistency within the guide; does not establish the guide's behavioural predictions ("tends to force an answer that fits", a "more useful answer"), which are advice.
**Legibility-target:** for-orchestrator-synthesis

- The paste line and the example share all five points: what counts as wrong, evidence "in place of the answer(s)", a complete result, do the sound part and name the rest, and hard or tedious work doesn't count.
- The example gives one tailored trigger ("each route does its own auth and there is no shared pipeline") where the paste line lists three. "For example" signals that.
- The trigger fits the example's Goal line, "how the existing auth pipeline works" (`:24`), and the "Why this works" bullet describes it correctly.
- The checklist repeats element 6's phrase.
- The reader's paragraph covers what the caller does next and contradicts none of this.

**Evidence:** `guides/sub-agent-briefing.md:16-46`, `guides/sub-agent-briefing.md:106`

---

## Claim 18a: "The research doc lists the 15 files whose prompt templates would need the line"

**Location:** commit `5fcfed94`, message body
**Type:** Reference
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the number as a statement of how many files qualify; the doc in that commit did list 15, so only the total is wrong.
**Legibility-target:** for-author

Under the doc's own definition the number is 16. `guides/parallel-sessions.md:25` holds such a list ("Each session gets a self-contained prompt ... Include:") and was missing. **Already handled:** commit 6a59b57e says "it is 16 files, not the 15 that the first commit's message says", and rubric row A1 records it. Nothing more is needed unless the history is rewritten, which the loop's rules forbid.

**Evidence:** `guides/parallel-sessions.md:23-47`, `docs/working/research-2026-12-25-subagent-briefs-push-back.md:42`

---

## Claim 18b: The rest of 5fcfed94's message

**Location:** commit `5fcfed94`, message body
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the sixth element, reader's paragraph, example, checklist, index line, "none is changed" and the two Notes; does not cover the count (18a).
**Legibility-target:** for-orchestrator-synthesis

Each named edit is in the diff. The paste line says "in place of the answer" where the draft said "stop there", and the example uses its own premise (`guides/sub-agent-briefing.md:18`, `:38`).

**Evidence:** `guides/sub-agent-briefing.md:11-46`, `guides/sub-agent-briefing.md:106-109`, `guides/README.md:59`

---

## Claim 19: 6a59b57e's message: no findings on the guide; 16 not 15; "Six of them, not most, cite the orchestrated-review pattern"; "rubric rows A1, A2 and C1 to C4"; "17 code lines"; critics skipped

**Location:** commit `6a59b57e`, message body
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the message against the rubric and the diff; does not establish that pass 1 should have found nothing in the guide.
**Legibility-target:** for-orchestrator-synthesis

- Every rubric row is about the research doc. C4 concerns a possible later edit to the pattern file.
- Six files cite the pattern. This wording is accurate without Claim 12's qualifier.
- The guides' numstat is `1 1` and `12 3`, 17 lines in all.
- The rubric's skipped table names the security and performance reviewers with "Prose guidance only".

**Evidence:** `docs/reviews/code-review-rubric-2026-12-25-subagent-briefs-push-back.md`, E2 `greps.txt`

---

## Claims Requiring Attention

### Incorrect
- **Claim 18a** (commit `5fcfed94`): says 15 files where there are 16. Already corrected in 6a59b57e's message, the research doc and rubric row A1; no further action.

### Stale
None.

### Mostly Accurate
- **Claim 12** (`docs/working/research-2026-12-25-subagent-briefs-push-back.md:46`): of the six files, onboarding cites only the Goal-Alignment Note, not the goal preamble. Optional: "six of the others cite this pattern (onboarding only the Note)".

### Unverifiable
- **Claim 3** (`docs/reviews/code-review-rubric-2026-12-25-subagent-briefs-push-back.md`): how pass 1's agents were briefed, and the "Fact-check N" numbers. Needs the pass-1 transcripts and the report I was told not to read.

No entry is due in the hallucination pattern log: 18a is a miscount, not an invented symbol.

## Goal-Alignment Note
- Success criterion (restated verbatim): A code fact-check report in the format of the code-fact-check skill, returned as text in your final message.
- Answered: yes — all 11 items of the brief are covered; Claim 3 could not be checked.
- Out of scope: the other two `docs/reviews/` files with this stem; the design rationale; whether the merge gate accepts the branch.
- Escalate: nothing
- Decisions I made: marked 18a Incorrect although a later commit corrects it, because the message itself still says 15 (alternative: leave it out as settled). Counted 16 files as Verified under the doc's own definition (alternative: also count `workflows/divergent-design.md:213`, which says what goes in matrix-analysis prompts).
