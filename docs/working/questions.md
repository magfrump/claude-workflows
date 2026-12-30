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
| [Q-561](#q-561--merge-2026-12-29-text-only-review-edge-cases-90b75a209c7e) | you: judgment | Merge the build that closes three gaps in the smaller review for text-only changes? | 2026-12-29 |
<!-- index:end -->

## Open

### Q-561 · merge-2026-12-29-text-only-review-edge-cases-90b75a209c7e
**Needs:** you: judgment · **Opened:** 2026-12-29 · **Status:** OPEN

Merge the build that closes three gaps in the smaller review for text-only changes?

**If you say no:** nothing merges, and some text-only changes still get the full review.

**Open points:** a limit in the result ([3]): a saved image or script still sends a text-only change to the full review, as today, which costs tokens but skips nothing; a gap in the tests ([3]): none of them holds the sentence that tells the lead reviewer to pass the new rule on to each helper, so a later edit could drop it unnoticed. You are asked because the cycle record says that the build changes a workflow file.

You approved this build in Q-560. What it changes, in two instruction files that grow by 5 lines together:

- **Saved logs no longer undo the smaller review.** On a text-only change, a reviewer saves raw output as a `.md` file, so the change still counts as text only. This is the part that saves tokens.
- **The record counts its fact-check runs right.** When a late fix makes one more review pass due, the count goes on and does not start again.
- **A rule moved to where it is read.** The one that keeps two reviewers, for security and for consistent interfaces, on a nearly text-only change now stands in the step that picks reviewers.

The test for what counts as text only is unchanged, so no other kind of change gets the smaller review because of this. It takes effect at your next image install.

**How it was reviewed:** the rubric `docs/reviews/code-review-rubric-2026-12-29-text-only-review-edge-cases.md` has 0 red and 2 amber rows, none open; fact-check runs per pass in it: 1 (the loop's own count, not checked), a text-only review.

**Paths that a build may not merge by itself:** `skills/code-review/SKILL.md` and `workflows/review-fix-loop.md` are instructions that later sessions follow.

- **Read:** the change, `git diff main...fix/text-only-review-edge-cases -- skills workflows` (three short passages) · the build's notes, `git show fix/text-only-review-edge-cases:docs/working/research-2026-12-29-text-only-review-edge-cases.md`

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] merge** | The cycle merges it in its next iteration | None beyond this answer | A review instruction misleads until it is reverted, in one step |
| **[2] drop** | The branch is not merged and the brief closes | None | Now and then a text-only change costs a full review, and the build's 1.82M weighted tokens are lost |
| **[3] changes needed** | The build runs again. A bare [3] asks for a test on the sentence named above, and for a rule on saved images and scripts; or say what you want instead | The tokens of another run, and a second merge question | Tokens go on two small points |

- **Blocks:** the roadmap's In flight item "three edge cases of the smaller review".
- **Interim:** nothing is merged; reviews go on as today.
- **If the answer differs:** nothing has to be redone.

The exact commit you would approve: 90b75a209c7e5a4d32c68cc57130f0f74f31821d

What the merge gate printed (each `path` line is a file the branch adds, `A`, or changes, `M`):

> ok docs/working/briefs/2026-12-29-text-only-review-edge-cases.md 90b75a209c7e5a4d32c68cc57130f0f74f31821d ff41bafe60c0ee48c86fcc956af2b117c3470798
> path docs/working/briefs/2026-12-29-text-only-review-edge-cases.md A docs/reviews/api-consistency-review-2026-12-29-text-only-review-edge-cases.md
> path docs/working/briefs/2026-12-29-text-only-review-edge-cases.md A docs/reviews/code-fact-check-report-2026-12-29-text-only-review-edge-cases.md
> path docs/working/briefs/2026-12-29-text-only-review-edge-cases.md A docs/reviews/code-review-rubric-2026-12-29-text-only-review-edge-cases.md
> path docs/working/briefs/2026-12-29-text-only-review-edge-cases.md M docs/reviews/override-log.md
> path docs/working/briefs/2026-12-29-text-only-review-edge-cases.md A docs/reviews/security-review-2026-12-29-text-only-review-edge-cases.md
> path docs/working/briefs/2026-12-29-text-only-review-edge-cases.md M docs/working/briefs/2026-12-29-text-only-review-edge-cases.md
> path docs/working/briefs/2026-12-29-text-only-review-edge-cases.md A docs/working/research-2026-12-29-text-only-review-edge-cases.md
> path docs/working/briefs/2026-12-29-text-only-review-edge-cases.md M skills/code-review/SKILL.md
> path docs/working/briefs/2026-12-29-text-only-review-edge-cases.md M test/skills/code-review-factcheck-replication.bats
> path docs/working/briefs/2026-12-29-text-only-review-edge-cases.md M workflows/review-fix-loop.md
> rubric docs/working/briefs/2026-12-29-text-only-review-edge-cases.md: clean docs/reviews/code-review-rubric-2026-12-29-text-only-review-edge-cases.md: 0 red and 2 amber rows, none open
> rubric docs/working/briefs/2026-12-29-text-only-review-edge-cases.md: fact-check-runs docs/reviews/code-review-rubric-2026-12-29-text-only-review-edge-cases.md: 1 (the loop's own count, not checked)

What the build said when it finished, in its own words. "Red" and "amber" are findings that must be fixed or answered before a merge; "pr-prep" is the workflow a build follows before it hands over; "confined" means run with the network cut off:

> The three edge cases of the smaller review for text-only changes are closed. There is no question for the owner.
>
> - Saved output: on a text-only branch, raw output that a reviewer saves goes in a .md file, so it no longer turns the branch into a full review. The rule is in skills/code-review/SKILL.md, not in the workflow as the report proposed, because the agent that briefs the reviewers reads it there.
> - Late fix: when a fix to an optional item makes another pass due after a clean one, the "Loop closed at" line is removed first, so the count of fact-check runs goes on. A branch sent back by the cycle still starts a new count. This is in workflows/review-fix-loop.md.
> - Two critics: the rule that keeps the security and API-consistency critics on a change that only the second text-only condition sends to the full review moved to Stage 1.5, the step that picks critics.
>
> The two files grow by 5 lines together. The command that tests for a text-only branch is unchanged.
>
> Not covered: a saved image or script still makes the review a full one, as before.
>
> Review: one pass, itself a text-only review (one fact-check run, two critics). No red. Two ambers, both about this branch's own records (a line count in a commit message, a gap in a list in the research doc), both fixed. No pass read those two fixes; the drift check on them found nothing.
> Three optional findings are declined, with a row each in docs/reviews/override-log.md. One is worth knowing: no test holds the words "Say so in each agent's brief", and adding one would have made a whole second pass due.
> The skill self-evaluation that pr-prep lists for changed skills was not run, since the change is three sentences.
>
> Tests: scripts/health-check.sh passes. Tests could not run confined here (scripts/confine-tests.sh --probe exits 3), so this relies on the normal run and the hermeticity lint, which passes.
>
> Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>
> Claude-Session: https://claude.ai/code/session_01LnnDaHz1eGvE5rabdvjbce

