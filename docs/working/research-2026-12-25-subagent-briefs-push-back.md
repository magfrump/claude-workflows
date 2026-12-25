- **Goal**: The sub-agent briefing guide says that "this brief looks wrong, because..." is an acceptable result, gives a line to paste that says so, says what the reader of such a report does with it, and says that the reason for the work belongs in short prompts too.
- **Problem framing**: A brief written with less knowledge than its reader will have gives that reader no permitted way to say the brief is wrong, so it tends to force an answer that fits. Considered and discarded: "sub-agents follow bad briefs because the briefs are not specific enough" (the guide's first five elements already cover specificity, and a very specific brief on a false premise is the worse case).
- **Project state**: This branch delivers the guide half of the owner's push-back idea · sibling of `docs/working/briefs/2026-12-25-loop-wrong-brief-stop.md`, which does the build-loop half · not blocked (cite: docs/working/briefs/2026-12-25-subagent-briefs-push-back.md)
- **Task status**: complete (review clean on pass 2)

# Research: room to push back in sub-agent briefs

## What exists

- `guides/sub-agent-briefing.md` has a numbered list of elements, one worked example with a "Why this works" list, five anti-patterns, a checklist whose closing sentence counts the elements, and a section on when to dispatch at all. [observed]
- `guides/README.md` has one index line that names the elements. [observed]
- The draft is `aac00752:docs/working/drafts-2026-12-25-harness-comfort/brief-pushback.md` (first half) and items 5 and 7 of the `README.md` beside it. [observed]
- The closest thing elsewhere is the Goal-Alignment Note in `patterns/orchestrated-review.md`. Its `Answered: no`, `Escalate:` and `Questions I would have asked` bullets let an agent report a gap or an ambiguity after doing the task. None of them says that the task itself may be wrong. [observed]
- All 118 closed build briefs dated December (`docs/working/briefs/closed/2026-12-*.md`) have a Goal or Motive heading, so the reason is missing, if anywhere, in one-off prompts. [observed: `grep -LE '^## (Goal|Motive)'` lists none]

## Invariants

- `test/skills/subagent-context-delivery.bats` reads the guide: no wording that sub-agents cannot read the orchestrator's files, and no "cacheable". [observed]
- `test/guide-index-sync.bats` needs the guide's link in `guides/README.md`. [observed]
- The change stays within the brief's `Paths:` line, and the guide grows by at most about 25 lines. [observed: brief, criterion 7]

## Prior art

- The build-loop prompt (`loop_prompt` in `scripts/build-loop.sh`) already lists named reasons to stop. The guide's line follows the same idea: name what counts, ask for evidence.

## Gotchas

- Failure-pattern grep: FP-085
- FP-085 is a clause about uniform prompts that was read as licence for thin ones. The same can happen here: a line that permits "the brief is wrong" can be read as licence to skip hard work. So the pasted line itself says that hard or tedious work does not make a brief wrong, and asks for evidence.
- The grep was `grep -inE 'sub-?agent|brief|premise|prompt|guides?/'`. Its other hits (FP-016, FP-031, FP-076, FP-091, FP-212, FP-213, FP-219, FP-226) match on a word only and concern test network calls, download checks, permissions, pricing notes, brief bookkeeping and which copy of a skill file a reviewer's brief names.

## Design choices

No choice had three or more viable options, so divergent design was not run.

- **Say it in place of the answer, or stop?** The draft said "say so with your evidence and stop there". The guide says "in place of the answer", which also tells the agent where the report goes. When only part is wrong, the sound part is still done.
- **General line or tailored one in the worked example?** Tailored, with the premise of that example, because the general line is already above it and the tailored form shows how to use it.
- **What the reader does.** The brief asks for "check the evidence" and "not firmer wording". The text adds the two outcomes in one sentence (fix or drop the brief, or send it back with what the check found), since "check it" alone does not say what follows. It is advice in a guide, not a new rule or check.

## Which prompt templates would need the line

The guide changes nothing by itself: an agent sees the line only if whoever writes its prompt pastes it. I searched `skills/`, `workflows/`, `patterns/`, `guides/`, `scripts/`, `hooks/` and `global-instructions/` for dispatch wording and for prompt text, then read the hits. **16 files** hold a prompt template, or a list of what a prompt for another agent or session must contain. None has such a line. None was changed.

| File | What it holds |
|---|---|
| `patterns/orchestrated-review.md` | The goal preamble and Goal-Alignment Note. Six of the others cite this file (code-review, draft-review, matrix-analysis, onboarding, task decomposition, spike; onboarding cites only the note), so one line here has the widest reach |
| `skills/code-review/SKILL.md` | Fact-check and critic dispatch steps |
| `skills/draft-review/SKILL.md` | Fact-check and critic dispatch steps |
| `skills/matrix-analysis/SKILL.md` | One prompt per criterion |
| `skills/constraints-builder/references/reader-brief.md` | Reader brief, sent verbatim |
| `skills/reader-testing/references/reader-brief.md` | Simulated reader's brief, sent verbatim |
| `skills/reader-testing/references/grader-brief.md` | Grader's brief |
| `skills/reader-testing/references/verifier-brief.md` | Verifier's brief |
| `skills/dev-cycle/SKILL.md` | What each subagent brief and build brief must say |
| `workflows/codebase-onboarding.md` | Sub-agent briefing template |
| `workflows/task-decomposition.md` | Preamble with example dispatches |
| `workflows/spike.md` | What each dispatch must carry |
| `workflows/parallel-worktrees.md` | What each item's brief holds; the only one of these files that points to the guide |
| `guides/task-decomposition-examples.md` | Example dispatches |
| `guides/parallel-sessions.md` | What a prompt for a parallel session should include, with an example; a person starts these sessions |
| `scripts/build-loop.sh` | The build loop's prompt; `docs/working/briefs/2026-12-25-loop-wrong-brief-stop.md` covers it |

Not every one of these would gain from it. A simulated reader's brief sets a role rather than asks a question, and a critic with a fixed diff has little premise to be wrong about. The likeliest gains are where the caller guesses at what is there: task decomposition, onboarding, spikes and parallel worktrees. [inferred]

Left out of the count: `scripts/lite-review.py` and `scripts/cross-model-review.py`, whose prompts go to a model with no tools and a fixed answer format; the test runners under `test/skills/`; `workflows/divergent-design.md`, whose matrix step only feeds the prompts of `skills/matrix-analysis/SKILL.md`, which is counted; and `skills/ai-personas-critique/SKILL.md`, whose preamble the same session fills in for itself.

## Plan

1. Edit the guide: first element, sixth element with the line to paste, the paragraph for the reader of the report, the worked example, the checklist and the sentence that counts.
2. Edit the index line in `guides/README.md`.
3. Run the suites that read the two files, then the review-fix loop.

Implementation order: `[1, 2] → 3`. Size: under 20 lines. No plan file, because the brief's `Paths:` line has no room for one.

- **Tests**: no new test. The change is guidance text, and pinning its wording would test the wording only. The existing suites cover the link and the delivery wording.
- **Failure modes**: the line is read as leave to skip hard work (the line itself says otherwise); the count, checklist and index disagree (a search for "five" and "six" in both files).
- `/pre-mortem`: not triggered (no enforcement file, small, reversible). `/architecture-review`: not triggered (one directory).
- **Rollback**: `git revert -m 1` of this branch's merge commit; the installed copy of the guide follows at the next install. Nothing else holds state.

## Files read

Last verified: 2026-12-25
guides/sub-agent-briefing.md
guides/README.md
guides/task-decomposition-examples.md
patterns/orchestrated-review.md
guides/parallel-sessions.md
workflows/codebase-onboarding.md
workflows/parallel-worktrees.md
workflows/spike.md
workflows/task-decomposition.md
skills/
scripts/build-loop.sh
scripts/lite-review.py
scripts/cross-model-review.py
test/skills/subagent-context-delivery.bats
test/guide-index-sync.bats
docs/failure-patterns.md
docs/working/briefs/2026-12-25-loop-wrong-brief-stop.md

## For the dev cycle

**What would show the line is ignored:**

- A month after the release that carries it, no agent prompt outside this repo's own reviews contains it or a tailored form of it. Search session transcripts for "brief itself looks wrong" and "this brief looks wrong". With 15 of the 16 template files not pointing to the guide, this is the likeliest result, and it would mean the line belongs in the templates themselves, starting with `patterns/orchestrated-review.md`, or nowhere. There it would need to say that the Goal-Alignment Note is still owed, because "in place of the answer" could be read as replacing the whole report.
- A report turns out to rest on a false premise that its agent had seen and did not mention, although its prompt had the line.

**What would show it is misused:**

- A report says the brief is wrong with no evidence, or its reason comes down to the work being long or hard.
- An agent drops the whole task over one bad question when the rest was sound.
- The caller sends the same brief again with firmer wording after a push-back.

One clear misuse is reason to look at the wording. If reports push back and the check mostly finds the brief was right, remove the line.
