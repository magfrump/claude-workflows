Commit: 5fcfed94

# Code Fact-Check Report

**Repository:** claude-workflows (`/workspace/.worktrees/wt-2026-12-25-subagent-briefs-push-back`)
**Commit:** 5fcfed94
**Replication:** k=1 (loop pass, decision 031)
**Scope:** `git diff main...HEAD` on `docs/sub-agent-push-back`: research doc, `guides/README.md`, `guides/sub-agent-briefing.md`, commit message
**Checked:** 2026-12-25
**Total claims checked:** 21
**Summary:** 15 verified, 3 mostly accurate, 0 stale, 3 incorrect, 0 unverifiable

`docs/reviews/hallucination-patterns.md` was read. No claim names a symbol or file that does not exist, so nothing qualifies for that log. Claims 9a and 15b resemble its "wrong tally in a commit message" entries, but this is an undercount from a manual search, not a fabrication.

`RD` below means `docs/working/research-2026-12-25-subagent-briefs-push-back.md`. Execution logs are in my scratch directory because the checkout is read-only: `/tmp/claude-1000/s/314483783957/scratchpad/2026-12-25-subagent-briefs-push-back/fc1/`.

---

## Claim 1: The guide has a numbered element list, one worked example with "Why this works", five anti-patterns, a checklist whose closing sentence counts the elements, and a when-to-dispatch section; `guides/README.md` has one index line naming the elements

**Location:** `docs/working/research-2026-12-25-subagent-briefs-push-back.md:10-11`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the guide's structure on main and at HEAD; does not establish anything about how the guide is used.
**Legibility-target:** for-orchestrator-synthesis

On main the headings include `## The five elements of a well-formed prompt` (`:7`), `### 1. Omitted paths` through `### 5. Missing goal preamble` (`:44-80`) and `## When to dispatch sub-agents at all` (`:102`). The closing sentence was `If any of the first five are missing, expect proportionally worse output.` (`:100`). The index entry is the single line `guides/README.md:59`.

**Evidence:** `guides/sub-agent-briefing.md:7-119`, `guides/README.md:59`

---

## Claim 2: The draft is `aac00752:…/brief-pushback.md` (first half) and items 5 and 7 of the `README.md` beside it

**Location:** `docs/working/research-2026-12-25-subagent-briefs-push-back.md:12`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the files and items exist and concern this work; the wording quoted from the draft is Claim 8.
**Legibility-target:** for-orchestrator-synthesis

At that commit the draft opens `## For guides/sub-agent-briefing.md` and its second half is `## For the build-loop prompt`. The README has `## 5. Room to push back in briefs` and `## 7. The why in each brief` (quoted from `git show`, so there are no worktree line numbers).

**Evidence:** `aac00752:docs/working/drafts-2026-12-25-harness-comfort/brief-pushback.md`, `aac00752:docs/working/drafts-2026-12-25-harness-comfort/README.md`

---

## Claim 3: The Goal-Alignment Note's `Answered: no`, `Escalate:` and `Questions I would have asked` bullets let an agent report a gap or ambiguity after doing the task; none says the task itself may be wrong

**Location:** `docs/working/research-2026-12-25-subagent-briefs-push-back.md:13`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the note's six bullets and their rules (`:79-131`); does not establish that agents never use `Answered: no` or `Escalate` to report a bad brief in practice.
**Legibility-target:** for-orchestrator-synthesis

The note goes "at the end of its required output" (`patterns/orchestrated-review.md:81`). The bullets read `Answered: [yes / partial / no — one phrase on what was / wasn't addressed]` (`:88`), `Escalate: [what the orchestrator should action separately, or "nothing"]` (`:90`) and `Questions I would have asked: [1-3 short questions, only if scope was unclear…]` (`:91`). The two bullets RD does not name, `Out of scope` and `Decisions I made`, do not mention a wrong task either.

**Evidence:** `patterns/orchestrated-review.md:79-131`

---

## Claim 4: "All 118 build briefs closed in December (`docs/working/briefs/closed/2026-12-*.md`) have a Goal or Motive heading"

**Location:** `docs/working/research-2026-12-25-subagent-briefs-push-back.md:14`
**Type:** Configuration
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the count, the grep's result and what the glob selects; does not establish that the content under each heading is a useful reason, nor the inference that any gap is in one-off prompts.
**Legibility-target:** for-author

The named grep lists no file, and the glob matches 118. All 118 have both headings.

The glob selects by the date in the file name, which is when the brief was written, not when it closed. Git history on main shows four briefs dated 2026-11-26 moved into `closed/` in December. They also have the headings, so the conclusion holds. Precise wording: "All 118 closed build briefs dated December".

Command: `grep -LE '^## (Goal|Motive)' docs/working/briefs/closed/2026-12-*.md`; cwd: the worktree; exit 1 with no output (nothing listed); 2026-12-25T21:58:30Z.

**Evidence:** `fc1/greps.txt`, `fc1/nov.txt`

---

## Claim 5: `subagent-context-delivery.bats` reads the guide (no "sub-agents cannot read the orchestrator's files" wording, no "cacheable"); `guide-index-sync.bats` needs the guide's link in `guides/README.md`

**Location:** `docs/working/research-2026-12-25-subagent-briefs-push-back.md:18-19`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers what the two suites assert about these two files, and that they pass at 5fcfed94; does not establish any other suite's result, or that either suite checks the new wording (neither does).
**Legibility-target:** for-orchestrator-synthesis

The guide is in the suite's list, `guides/sub-agent-briefing.md` (`test/skills/subagent-context-delivery.bats:22`). The greps are `sub-?agents? cannot read|cannot read (your|the orchestrator.s) (files|filesystem)|…` and `cacheable`. The index suite tests `grep -q "($basename)" "$INDEX"`.

Command: `timeout 100 bats test/skills/subagent-context-delivery.bats test/guide-index-sync.bats`; cwd: the worktree; exit 0, `1..10`, all ok; 2026-12-25T21:57:11Z.

**Evidence:** `test/skills/subagent-context-delivery.bats:17-51`, `test/guide-index-sync.bats:14-45`, `fc1/bats.txt`

---

## Claim 6: `loop_prompt` in `scripts/build-loop.sh` "already lists named reasons to stop"

**Location:** `docs/working/research-2026-12-25-subagent-briefs-push-back.md:24`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the list of stop conditions only; does not establish that the loop prompt asks for evidence with a stop. It asks for a `REASON`, so "ask for evidence" is true of the guide's line and not of this prior art.
**Legibility-target:** for-author

`scripts/build-loop.sh:2494` reads: `on a stop condition: adding a dependency, a symlink on a self-merge brief, an edit these rules forbid, or a --check refusal you cannot fix within Paths:.` It requires "REASON (1 to 120 printable ASCII characters…)". No evidence requirement appears in the function (paraphrased — no quote available because this is an absence, checked by reading `:2473-2499` in full).

**Evidence:** `scripts/build-loop.sh:2473-2499`

---

## Claim 7a: FP-085 is "a clause about uniform prompts that was read as licence for thin ones"; the grep's other hits are FP-016, 031, 076, 091, 212, 213, 219, 226

**Location:** `docs/working/research-2026-12-25-subagent-briefs-push-back.md:28-30`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the exact hit list and FP-085's meaning; does not establish that these search terms were the best ones.
**Legibility-target:** for-orchestrator-synthesis

FP-085 is `symptom:k3-uniformity-clause-read-as-license-for-lean-briefs … ref:8f49ed6` (`docs/failure-patterns.md:228`). That commit's message says "the k=3 uniformity clause was read as license for lean generic replicate briefs". The grep returns exactly the nine entries RD names.

Command: `grep -inE 'sub-?agent|brief|premise|prompt|guides?/' docs/failure-patterns.md`; cwd: the worktree; exit 0; 2026-12-25T21:58:30Z. The log pipes it through a second grep that trims each line.

**Evidence:** `docs/failure-patterns.md:228`, `fc1/greps.txt`

---

## Claim 7b: Those other hits "match on a word only and concern test network calls, download checks, permissions, pricing notes and brief bookkeeping"

**Location:** `docs/working/research-2026-12-25-subagent-briefs-push-back.md:30`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the one-line entries; the research docs behind them were not read.
**Legibility-target:** for-author

Seven of the eight fit a named category: 016 test network, 031 download, 076 and 219 permissions, 091 pricing, 212 and 213 brief handling.

FP-226 fits none. It is about what sub-agent briefs contained: `build-loops-briefed-their-reviewers-with-the-reviewed-worktrees-own-skill-files` (`docs/failure-patterns.md:369`). It is not about pushing back, so leaving it aside is still consistent. Precise version: add "and which copy of a skill file a reviewer's brief names (FP-226)".

**Evidence:** `docs/failure-patterns.md:159`, `:174`, `:219`, `:234`, `:355-356`, `:362`, `:369`

---

## Claim 8: The draft said "say so and stop there"

**Location:** `docs/working/research-2026-12-25-subagent-briefs-push-back.md:36`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the quotation; does not judge the choice between the two wordings.
**Legibility-target:** for-author

The draft reads "say so with your evidence and stop there". RD's quotation marks drop "with your evidence" with no ellipsis, which could suggest the draft did not ask for evidence. The commit message's shorter quote, "stop there", is exact.

**Evidence:** `aac00752:docs/working/drafts-2026-12-25-harness-comfort/brief-pushback.md`

---

## Claim 9a: "**15 files** hold a prompt template, or a list of what each dispatched prompt must contain" (searched `skills/`, `workflows/`, `patterns/`, `guides/`, `scripts/`, `hooks/`, `global-instructions/`)

**Location:** `docs/working/research-2026-12-25-subagent-briefs-push-back.md:42`
**Type:** Architectural
**Verdict:** Incorrect
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers completeness of the list under RD's own definition and search directories; does not establish that 16 is the final number, since borderline files depend on how the definition is read.
**Legibility-target:** for-author

`guides/parallel-sessions.md` meets both halves of the definition, sits in a searched directory, and is in neither the table nor the "Left out of the count" paragraph. Its section `## Writing good task prompts` (`:23`) says:

> Each session gets a self-contained prompt. […] Include:
> - What to implement (specific and concrete)
> - Which workflow to follow […]
> - What "done" looks like (acceptance criteria)
> - Any constraints […]

A complete example prompt in a fenced block follows. The section then says "the same prompt can be a build brief" (`:49`), a kind of prompt RD counts for `skills/dev-cycle/SKILL.md`. (The list is abridged; the section continues to the "How many sessions" heading — read.)

Confidence is Medium because a reader could limit "dispatched" to agent-launched sub-agents. RD does not state that limit.

Fix: add the row and make the count 16 (then "15 of the 16" at RD:103), or name the file as left out and say why.

Borderline files I would not count, listed so the author can decide:
- `workflows/divergent-design.md:213-215` says what to pass in `matrix-analysis` prompts, but that skill holds the template.
- `global-instructions/CLAUDE.md:57` says only "a focused brief" and points to `workflows/parallel-worktrees.md`.
- `skills/constraints-builder/SKILL.md` and `skills/reader-testing/SKILL.md` point to brief files already listed.
- `scripts/dd-cross-model-sweep.py` takes a prompt file as an argument and holds none.

**Evidence:** `guides/parallel-sessions.md:23-49`, `workflows/divergent-design.md:207-218`, `global-instructions/CLAUDE.md:49-60`, `scripts/dd-cross-model-sweep.py:27-39`

---

## Claim 9b: Each of the 15 listed files holds what its row says

**Location:** `docs/working/research-2026-12-25-subagent-briefs-push-back.md:44-60`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the "What it holds" descriptions, except "most of the others cite" in the first row (Claim 9c) and the link statement in the `parallel-worktrees` row (Claim 9e); the two review skills and dev-cycle were read at their dispatch or brief-writing sections, not end to end.
**Legibility-target:** for-orchestrator-synthesis

- `skills/matrix-analysis/SKILL.md`: "For each criterion sub-agent, include in the prompt:"
- `skills/code-review/SKILL.md:915`: "For each critic agent, you MUST:"
- `skills/draft-review/SKILL.md:188`, `:257`: the fact-check and critic equivalents
- `skills/constraints-builder/references/reader-brief.md`: "## The brief (send verbatim)"
- `skills/reader-testing/references/reader-brief.md:3`: "Send this to each reader subagent **verbatim**"
- `grader-brief.md` and `verifier-brief.md`: "Send this to one fresh subagent per round" and "…per batch"
- `skills/dev-cycle/SKILL.md:38-40`: "Every subagent brief this cycle writes […] and every build brief (step 8) says so"; step 8 (`:1141`) lists a build brief's parts
- `workflows/codebase-onboarding.md:82`: "**Sub-agent briefing template.**"
- `workflows/task-decomposition.md:94-117`: the preamble with example dispatches
- `workflows/spike.md:138-145`: preamble and note "to each dispatch"
- `workflows/parallel-worktrees.md:34`: "**Focused brief**: the item, its workflow, acceptance criteria, and any constraints"
- `guides/task-decomposition-examples.md:29-38`: three example prompts
- `scripts/build-loop.sh:2473`: `loop_prompt()`. The sibling brief's criterion 1 covers its stop conditions.

**Evidence:** the locations above, `docs/working/briefs/2026-12-25-loop-wrong-brief-stop.md:17-19`

---

## Claim 9c: `patterns/orchestrated-review.md` holds the preamble and note "that most of the others cite"

**Location:** `docs/working/research-2026-12-25-subagent-briefs-push-back.md:46`
**Type:** Architectural
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Scope:** Covers citations among the other 14 listed files; does not refute "one line here has the widest reach", which still holds within the list (six citing files, more than any other listed file has).
**Legibility-target:** for-author

Six of the other 14 cite it: `skills/code-review/SKILL.md`, `skills/draft-review/SKILL.md`, `skills/matrix-analysis/SKILL.md`, `workflows/codebase-onboarding.md`, `workflows/task-decomposition.md` and `workflows/spike.md`.

The other eight have no occurrence of `orchestrated-review`, "goal preamble" or "Goal-Alignment": the constraints-builder reader brief, the three reader-testing briefs, `skills/dev-cycle/SKILL.md`, `workflows/parallel-worktrees.md`, `guides/task-decomposition-examples.md` and `scripts/build-loop.sh` (paraphrased — no quote available because these are per-file grep counts, zero for the eight).

This matters because RD:103 names this pattern file as the place the line would belong. A line there would not reach those eight. Fix: "that six of the others cite".

**Evidence:** `skills/code-review/SKILL.md`, `skills/draft-review/SKILL.md:189`, `skills/matrix-analysis/SKILL.md`, `workflows/codebase-onboarding.md:95`, `workflows/task-decomposition.md:96-99`, `workflows/spike.md:140-143`

---

## Claim 9d: "None has such a line. None was changed."

**Location:** `docs/working/research-2026-12-25-subagent-briefs-push-back.md:42`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the 15 listed files, by wording search plus reading their dispatch sections; an unusual phrasing in an unread part of the longest skills could be missed.
**Legibility-target:** for-orchestrator-synthesis

A search for "premise", "looks wrong", "is wrong", "push back", "doesn't fit", "wrong question" and similar found no permission for a dispatched agent to call its brief wrong (paraphrased — no quote available because this is an absence). The nearest hit is `workflows/spike.md:126`, "**Wrong question.** You discover the spike is answering a different question…". It addresses whoever runs the spike, not a dispatched sub-agent. The branch changes only RD, `guides/README.md` and `guides/sub-agent-briefing.md`.

**Evidence:** `workflows/spike.md:122-126`, `git diff --name-only main...HEAD`

---

## Claim 9e: `workflows/parallel-worktrees.md` is "the only one of these files that links the guide"; "14 of the 15 template files not linking the guide"

**Location:** `docs/working/research-2026-12-25-subagent-briefs-push-back.md:58` (also `:103`)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the 15 listed files; the "14 of the 15" figure changes if Claim 9a's fix adds a file (`guides/parallel-sessions.md` does not link the guide either).
**Legibility-target:** for-orchestrator-synthesis

`workflows/parallel-worktrees.md:34`: "See `guides/sub-agent-briefing.md`." It names the path in backticks, not as a Markdown link. Outside `docs/`, the only other files naming the guide are `guides/README.md` and `test/skills/subagent-context-delivery.bats`.

**Evidence:** `workflows/parallel-worktrees.md:34`, `guides/README.md:59`, `test/skills/subagent-context-delivery.bats:22`

---

## Claim 10: Left out: `lite-review.py` and `cross-model-review.py` ("a model with no tools and a fixed answer format"), the test runners under `test/skills/`, and `ai-personas-critique` ("whose preamble the same session fills in for itself")

**Location:** `docs/working/research-2026-12-25-subagent-briefs-push-back.md:64`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the reasons given for the named exclusions; does not establish that the exclusion list is complete (Claim 9a).
**Legibility-target:** for-orchestrator-synthesis

- `scripts/lite-review.py:251` passes `"--tools", ""`, and its prompts say "Output format, exactly:".
- `scripts/cross-model-review.py:12` says "the model gets NO tools". Its templates say "You cannot run commands or read files" (`:94`), and its judge prompt says "Answer with exactly YES or NO" (`:130`).
- `skills/ai-personas-critique/SKILL.md`, Step 5: "Personas run inline in a single pass".

**Evidence:** `scripts/lite-review.py:107-150`, `:242-260`, `scripts/cross-model-review.py:12`, `:94-130`, `skills/ai-personas-critique/SKILL.md:115-165`

---

## Claim 11: The guide grows by at most about 25 lines and the change stays within `Paths:`; "Size: under 20 lines"

**Location:** `docs/working/research-2026-12-25-subagent-briefs-push-back.md:20`, `:72`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the diff at 5fcfed94, with "size" read as the guide and index edits, not the 112-line research doc.
**Legibility-target:** for-orchestrator-synthesis

`git diff --numstat` gives `12 3 guides/sub-agent-briefing.md` (net +9) and `1 1 guides/README.md`. That is 13 added and 4 removed lines, 17 in all. All three changed files are on the brief's `Paths:` line.

**Evidence:** `docs/working/briefs/2026-12-25-subagent-briefs-push-back.md:34`, `git diff --numstat main...HEAD`

---

## Claim 12: "Six elements of a well-formed sub-agent prompt (goal preamble, exact paths, specific questions, output shape, output destination, room to push back), one worked example, and an anti-pattern catalog"

**Location:** `guides/README.md:59`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers names, order and count against the guide.
**Legibility-target:** for-orchestrator-synthesis

The guide's items 1 to 6 are bolded **Goal preamble**, **Exact paths**, **Specific questions**, **Output shape**, **Output destination** and **Room to push back** (`guides/sub-agent-briefing.md:11-16`), in that order.

**Evidence:** `guides/README.md:59`, `guides/sub-agent-briefing.md:7-16`

---

## Claim 13: Heading, list, checklist and closing sentence all say six

**Location:** `guides/sub-agent-briefing.md:7`, `:101-109`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the guide, its index line and a repo-wide search for "five/six elements" and "first five/six"; the only leftover "five" about this guide is the brief describing the pre-change state.
**Legibility-target:** for-orchestrator-synthesis

The heading is `## The six elements of a well-formed prompt` (`:7`). The checklist's first six boxes are the six elements in order, and the optional do-not list is seventh (`:101-107`). Then: `If any of the first six are missing, expect proportionally worse output.` (`:109`). No other file outside `docs/`, `runs/` and `archive/` states a count for this guide (paraphrased — no quote available because this is an absence of grep hits).

**Evidence:** `guides/sub-agent-briefing.md:7-16`, `:97-109`

---

## Claim 14: The paste line, the reader's paragraph, the worked example and the checklist agree, and the example's new paragraph is "tied to this brief's own premise"

**Location:** `guides/sub-agent-briefing.md:16-20`, `:38`, `:46`, `:106`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers consistency of the text; does not establish the behavioural statements ("it tends to force an answer that fits the question", "gets a more useful answer than the question alone"), which are advice that nothing in the repo measures.
**Legibility-target:** for-orchestrator-synthesis

| Point | Paste line `:18` | Worked example `:38` |
|---|---|---|
| Where it goes | "in place of the answer" | "in place of the answers" |
| Evidence | "with your evidence" | "with file:line evidence" |
| Acceptable | "a complete and useful result" | "that is a complete result" |
| Part wrong | "do the sound part and name the rest" | "answer the others and name it" |
| Hard work | "doesn't make a brief wrong" | "doesn't make the brief wrong" |

The example's premise is "how the existing auth pipeline works" (`:24`), and the new paragraph supposes "there is no shared pipeline to follow" (`:38`). The reader's paragraph starts from that evidence: "check its evidence before you send the brief again" (`:20`). The checklist line (`:106`) is shorter and does not mention evidence, but it does not conflict.

**Evidence:** `guides/sub-agent-briefing.md:9-46`, `:97-109`

---

## Claim 15a: The commit message, apart from its file count

**Location:** commit `5fcfed94`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the sixth element, line to paste, reader paragraph, worked example, checklist, index line, "none is changed" and both Notes; the count is Claim 15b.
**Legibility-target:** for-orchestrator-synthesis

Each named edit is in the diff (`guides/sub-agent-briefing.md:16`, `:18`, `:20`, `:38`, `:106`; `guides/README.md:59`). The subject's "short prompts carry the reason" is `:11`, "Short one-off prompts need it too". The Notes match: the guide says "in place of the answer" and the draft said "stop there".

**Evidence:** `guides/sub-agent-briefing.md:11-20`, `:38`, `:106`, `guides/README.md:59`

---

## Claim 15b: "The research doc lists the 15 files whose prompt templates would need the line"

**Location:** commit `5fcfed94`
**Type:** Reference
**Verdict:** Incorrect
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the count as a statement about the repo; that the doc lists 15 rows is true.
**Legibility-target:** for-author

"The 15 files" repeats Claim 9a's undercount, which omits `guides/parallel-sessions.md:23-49`. The phrase is also stronger than RD:62, which says "Not every one of these would gain from it."

The build loop may only add commits, so the message itself stays. Correcting the research doc, and giving the right count in the fix commit, is the available remedy.

**Evidence:** `guides/parallel-sessions.md:23-49`, `docs/working/research-2026-12-25-subagent-briefs-push-back.md:42-64`

---

## Claims Requiring Attention

### Incorrect
- **Claim 9a** (`docs/working/research-2026-12-25-subagent-briefs-push-back.md:42`): the list of 15 omits `guides/parallel-sessions.md`, which has both a list of what each prompt must include and an example prompt. Add it (16, and "15 of the 16" at `:103`) or name it as left out with the reason.
- **Claim 9c** (`docs/working/research-2026-12-25-subagent-briefs-push-back.md:46`): six of the other 14 files cite `patterns/orchestrated-review.md`, not "most". Say "six of the others".
- **Claim 15b** (commit `5fcfed94`): repeats the count of 15. Correct it in the doc and the fix commit.

### Stale
- None.

### Mostly Accurate
- **Claim 4** (`docs/working/research-2026-12-25-subagent-briefs-push-back.md:14`): the glob selects briefs dated December, not closed in December. Four November-dated briefs also closed then, and they have the headings too.
- **Claim 7b** (`docs/working/research-2026-12-25-subagent-briefs-push-back.md:30`): FP-226 fits none of the named categories; it is about which skill file a reviewer's brief names.
- **Claim 8** (`docs/working/research-2026-12-25-subagent-briefs-push-back.md:36`): the quotation drops "with your evidence" from the draft's sentence.

### Unverifiable
- None.

## Goal-Alignment Note
- Success criterion (restated verbatim): A code fact-check report in the format of the code-fact-check skill, returned as text in your final message.
- Answered: yes — all nine items in `fc-brief.md` were checked.
- Out of scope: guidance and predictions with nothing in the repo to check against (how agents behave without the line, which templates would gain most, what would show misuse). Suites other than the two named were not run. The rollback line's "follows at the next install" was not given a verdict.
- Escalate: nothing. The guide and its index line have no findings; all three Incorrect verdicts concern the research doc and the commit message.
- Decisions I made: counted `guides/parallel-sessions.md` as a miss because the doc's definition does not limit itself to agent-launched sub-agents; the alternative is to treat human-launched sessions as outside it, which the doc would then need to say.
- Note on inputs: `shared-p1.md` and `fc-brief.md` did not exist when I first tried to read them and appeared shortly after. I read both before finishing, and the diff in `shared-p1.md` matches the branch.
