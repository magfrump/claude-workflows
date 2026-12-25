# Running questions

Questions raised during autonomous work that did not justify stopping.

**To answer:** write `Q-0NN: <your answer>` anywhere — a reply, a file, a commit.
The ID is the whole handle; you never have to restate the question. Answers move
the entry to `questions-archive.md`, so this file only ever holds what is still open.

**Needs** is the route — who or what actually discharges the item, from
`docs/working/triage-2026-09-17-backlog.md` §3.1:

| Route | Meaning |
|---|---|
| `you: judgment` | Needs your taste or authority. The only real attention spend. |
| `you: terminal` | Needs your machine, not your mind. Collected into one paste below. |
| `you: walkthrough` | A hands-on walkthrough or playtest only you can do. |
| `you: fyi` | A quick read to acknowledge, answered `seen`. |

Agent work is on the roadmap (`docs/roadmap.md`), and conditions the cycle is watching are in `docs/working/watching.md`.

Maintained by `scripts/questions.sh` (`check` · `index` · `archive` · `next-id` · `open`).
The index below is generated — edit entries, not the table.

## Index

<!-- index:start -->
| ID | Needs | Question | Opened |
|---|---|---|---|
| [Q-543](#q-543--land-shorter-global-instructions) | you: judgment | Merge the shorter global instructions, the draft you asked for in session on 2026-12-25? | 2026-12-25 |
| [Q-544](#q-544--push-in-away-mode) | you: judgment | What may a session push to a remote without asking, while you are away? | 2026-12-25 |
| [Q-545](#q-545--review-for-question-rules-guide) | you: judgment | If the shorter global instructions merge (Q-543), should a build loop need your review to change the guide ... | 2026-12-25 |
| [Q-547](#q-547--merge-gate-2026-12-25-loop-wrong-brief-stop-7167c9474d0e) | you: judgment | Merge the change that lets a build stop because its brief is wrong, with the dev cycle settling most such s... | 2026-12-25 |
<!-- index:end -->

## Open

### Q-543 · land-shorter-global-instructions
**Needs:** you: judgment · **Opened:** 2026-12-25 · **Status:** OPEN

Merge the shorter global instructions, the draft you asked for in session on 2026-12-25?

**If you say no:** nothing changes. Every session and most subagents go on loading the 39 KB file, and the branch stays where it is.

**Open points:** no review pass read the last edits (commit 16608b6f: four sentences of the global file, and wording in the guides), and the full check last passed on the commit before them, so it is run again before the merge ([3] if you want another review pass first); the wording that pushes sessions toward a workflow is gone, so one may be missed more often ([2] or [3]). You are asked because this file steers every session you run, and you said it merges only on your approval.

The new file is about 13 KB. Detail moved to guides that a session opens when it needs them. Three review passes found no lost approval, stop or secrets rule.

- **Read:** `docs/working/rule-map-2026-12-25-slim-global-instructions.md` on branch `feat/slim-global-instructions`. Its section "Read these closely" lists the nine changes most likely to alter how sessions behave. To open it: `git show feat/slim-global-instructions:docs/working/rule-map-2026-12-25-slim-global-instructions.md`

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] merge** | A session runs the full check on the branch with main merged in, then merges it by hand. It takes effect at your next image install | Reading the list of nine changes, about ten minutes, and one install | Sessions miss a workflow, or write you a question with no options table, until one revert and another install |
| **[2] drop** | The branch is not merged; the long file stays | None | Every session keeps paying for about 26 KB of text it mostly does not use |
| **[3] changes needed** | You name what to put back or reword; a session does it and asks again | A sentence or two, and a second look | A few more days on the long file |

- **Blocks:** the roadmap's Now item "shorter global instructions".
- **Interim:** nothing is merged. The draft holds a stand-in for each of the two smaller choices, Q-544 (what a session may push while you are away) and Q-545 (who may change the rules for these questions), so you can answer this one first.
- **If the answer differs:** the branch is kept until you say drop.

### Q-544 · push-in-away-mode
**Needs:** you: judgment · **Opened:** 2026-12-25 · **Status:** OPEN

What may a session push to a remote without asking, while you are away?

**If you say no:** with no answer, the shorter global instructions (Q-543, the entry above) keep [1] if they merge. If they don't, today's unclear text stays: it allows opening a draft pull request, which needs a push, and does not say whether anything else may be pushed.

Away is the default mode, so this also covers subagents that were not told you are at your desk. In every option a force-push still needs your approval. A secret that is pushed counts as leaked, even if the branch is deleted later. This repo merges locally, so nothing here is pushed either way; it matters in your other repos.

- **Read:** "Two choices for you", item 1, in the reading aid named in Q-543.

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] only for a draft pull request** (recommended) | It may push the feature branch it made for a draft pull request, and ordinary updates while that stays a draft | You are asked before any other push | Work that has no pull request is on one machine until you are back |
| **[2] any feature branch it made** | It may push its own branches, with or without a pull request | None | More unreviewed work leaves your machine, including anything that should not have been committed |
| **[3] never without asking** | A draft pull request waits for you too | An approval for each one | Work that is ready for review waits for you |

- **Interim:** [1], in the unmerged draft only.
- **If the answer differs:** one sentence of the global instructions, and step 7 of the branch-strategy workflow, which today pushes an integration branch without asking.

### Q-545 · review-for-question-rules-guide
**Needs:** you: judgment · **Opened:** 2026-12-25 · **Status:** OPEN

If the shorter global instructions merge (Q-543), should a build loop need your review to change the guide that holds the rules for questions like this one?

**If you say no:** a build loop may merge a change to that guide by itself when its brief lists the file. Such merges are named in the release notes you get before each install.

The guide, `guides/owner-questions.md`, says what counts as your answer and when an entry may be closed. Those rules sit in the global file today, which a build loop can never change without you. Moving them to `guides/` drops that protection unless your settings file names the guide.

- **Read:** "Two choices for you", item 2, in the reading aid named in Q-543; row A2 of the branch's review rubric is the same point.

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] yes, ask me** (recommended) | The line in `docs/dev-cycle.md` becomes `Self-merge never: workflows/ guides/owner-questions.md` | One approval each time a build changes that guide, which should be rare | A few approvals you did not need |
| **[2] no, leave it open** | Your settings file stays as it is | None | A build loosens what counts as your answer, and you learn of it from the release notes |

- **Interim:** the settings file is yours and is unchanged. It matters only once Q-543 is answered [1]: the guide does not exist on main before that.
- **If the answer differs:** one line of `docs/dev-cycle.md`, which a session writes only on your word.

### Q-547 · merge-gate-2026-12-25-loop-wrong-brief-stop-7167c9474d0e
**Needs:** you: judgment · **Opened:** 2026-12-25 · **Status:** OPEN

Merge the change that lets a build stop because its brief is wrong, with the dev cycle settling most such stops without asking you?

**If you say no:** a build with a wrong brief goes on building it, or stops for another reason, and every stop still comes to you as a question.

**Open points:** a stop of this kind no longer comes to you by default: the cycle checks the claim itself, then rewrites the brief, drops it or sends it back, and asks you only when the claim puts one of your own decisions in doubt ([2] if you want every stop to reach you); the cycle can make the same mistake as the build, and you would then see it only in its final message and record, the loop says ([3]); no full review pass read the last fixes, commit e6e7c5fe, 16 changed lines in the dev-cycle skill and a test ([3]); work dropped after a brief's fourth and last run can be briefed again with its count of runs back at 0, the loop says, so that limit holds for one brief and not for the work ([3]). You are asked because the change edits gate code (`scripts/build-loop.sh` and `skills/dev-cycle/SKILL.md`).

This is the second half of your suggestion of 2026-12-25 that a worker may say "this brief seems wrong". The first half, a line in the briefing guide, merged the same day. In `scripts/build-loop.sh` only the prompt's text and comments change, not what the gate checks. If one criterion is wrong and the goal stands, the build meets the others and names that one.

**How it was reviewed:** the committed rubric `docs/reviews/code-review-rubric-2026-12-25-loop-wrong-brief-stop.md` has 0 red and 18 amber rows, none open; fact-check runs per pass in it: 1, 2, 3 (the loop's own count, not checked).

**What an attacker would want here:** a stranger's text that a build reads, such as a web page or a quoted issue, talking it into calling its brief false, so that the cycle drops or loosens the work. The cycle checks each fact against main itself, and may never turn a brief that needs your review into one that does not.

- **Read:** on branch `feat/loop-wrong-brief-stop`, `docs/working/research-2026-12-25-loop-wrong-brief-stop.md`, sections "How the check keeps a loop from having its brief loosened unread" and "For the dev cycle" (what would show that this was a mistake).

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] merge** | It lands in the next cycle and takes effect at your next image install; one install can carry this and Q-543 (the shorter global instructions) | One install | A sound brief is rewritten or dropped on a bad claim, and you learn of it from the cycle's final message; one revert and an install undo the change |
| **[2] drop** | The branch is not merged; every stopped build still comes to you | None now | Builds go on building briefs that rest on something false |
| **[3] changes needed** | With no note, it asks for one more full review pass over the last fixes, and for the two limits named above to be narrowed; or say what you want instead | A sentence, and a second look | One more build run for little gain |

- **Blocks:** the roadmap's In flight item "a build loop may stop on a wrong brief".
- **Interim:** nothing is merged; stopped builds come to you as before.
- **If the answer differs:** [3] sends it back to its build, which has three runs left.

Tip: `7167c9474d0e6f1c3114af54d21a6fc3271d05c5`. What the gate printed (`docs/reviews/override-log.md` and `docs/reviews/self-eval-dev-cycle.md` are shared records, `scripts/build-loop.sh` and `skills/dev-cycle/SKILL.md` are gate code; self-merge would have refused each):

> ok docs/working/briefs/2026-12-25-loop-wrong-brief-stop.md 7167c9474d0e6f1c3114af54d21a6fc3271d05c5 5608621f94f28c39288394df83d7684db7d2bdca
> path docs/working/briefs/2026-12-25-loop-wrong-brief-stop.md A docs/reviews/api-consistency-review-2026-12-25-loop-wrong-brief-stop.md
> path docs/working/briefs/2026-12-25-loop-wrong-brief-stop.md A docs/reviews/code-fact-check-report-2026-12-25-loop-wrong-brief-stop.md
> path docs/working/briefs/2026-12-25-loop-wrong-brief-stop.md A docs/reviews/code-fact-check-report-r1-2026-12-25-loop-wrong-brief-stop.md
> path docs/working/briefs/2026-12-25-loop-wrong-brief-stop.md A docs/reviews/code-fact-check-report-r2-2026-12-25-loop-wrong-brief-stop.md
> path docs/working/briefs/2026-12-25-loop-wrong-brief-stop.md A docs/reviews/code-fact-check-report-r3-2026-12-25-loop-wrong-brief-stop.md
> path docs/working/briefs/2026-12-25-loop-wrong-brief-stop.md A docs/reviews/code-fact-check-submitted-claims-2026-12-25-loop-wrong-brief-stop.md
> path docs/working/briefs/2026-12-25-loop-wrong-brief-stop.md A docs/reviews/code-review-rubric-2026-12-25-loop-wrong-brief-stop.md
> path docs/working/briefs/2026-12-25-loop-wrong-brief-stop.md M docs/reviews/override-log.md
> path docs/working/briefs/2026-12-25-loop-wrong-brief-stop.md A docs/reviews/security-review-2026-12-25-loop-wrong-brief-stop.md
> path docs/working/briefs/2026-12-25-loop-wrong-brief-stop.md M docs/reviews/self-eval-dev-cycle.md
> path docs/working/briefs/2026-12-25-loop-wrong-brief-stop.md M docs/working/briefs/2026-12-25-loop-wrong-brief-stop.md
> path docs/working/briefs/2026-12-25-loop-wrong-brief-stop.md M docs/working/plan-build-loop-handoff.md
> path docs/working/briefs/2026-12-25-loop-wrong-brief-stop.md A docs/working/research-2026-12-25-loop-wrong-brief-stop.md
> path docs/working/briefs/2026-12-25-loop-wrong-brief-stop.md M scripts/build-loop.sh
> path docs/working/briefs/2026-12-25-loop-wrong-brief-stop.md M skills/dev-cycle/SKILL.md
> path docs/working/briefs/2026-12-25-loop-wrong-brief-stop.md M test/scripts/build-loop-dispatch.bats
> path docs/working/briefs/2026-12-25-loop-wrong-brief-stop.md M test/scripts/build-loop-orchestrator.bats
> rubric docs/working/briefs/2026-12-25-loop-wrong-brief-stop.md: clean docs/reviews/code-review-rubric-2026-12-25-loop-wrong-brief-stop.md: 0 red and 18 amber rows, none open
> rubric docs/working/briefs/2026-12-25-loop-wrong-brief-stop.md: fact-check-runs docs/reviews/code-review-rubric-2026-12-25-loop-wrong-brief-stop.md: 1, 2, 3 (the loop's own count, not checked)
