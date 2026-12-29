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
| [Q-554](#q-554--approve-2026-12-29-later-no-stops-build) | you: judgment | Start a build that makes your later "no" stop a build you had said yes to, and stop its merge? | 2026-12-29 |
<!-- index:end -->

## Open

### Q-554 · approve-2026-12-29-later-no-stops-build
**Needs:** you: judgment · **Opened:** 2026-12-29 · **Status:** ANSWERED
Q-554: [3]

Start a build that makes your later "no" stop a build you had said yes to, and stop its merge?

**If you say no:** nothing starts. A [2] or a [3] frees the one build slot for other work. With no answer this keeps the slot, so the cycle offers you no other build.

The review of your four hand-made merges, which you approved today, found this gap. After your go, the cycle's written steps do not look at your answer again before a second run, or before they merge a finished branch that needs no approval. So a [2] you give late can be missed, most of all one written only in an answers file.

- **What it changes for you:** you can take a go back at any time, and the cycle tells you when an answer in a file did not take effect.
- **How likely it is:** no such case is on record. It takes a changed answer, and a wrong merge can be reverted.
- **Meanwhile:** the cycle makes the check by hand before each run and each such merge. To take a go back now, say so in session.

**Size:** large: it changes the dev-cycle skill, which counts as gate code, though only its text and tests. No finished build of this size is counted yet. The one counted so far, today's medium review, used 7.36M weighted tokens (a figure for comparing builds, not your plan's usage).

- **Read:** the brief, `docs/working/briefs/2026-12-29-later-no-stops-build.md`; the finding behind it, sections F1 and F2 of `docs/working/research-2026-12-29-post-hoc-review-four-merges.md`.

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] go** | The build starts in the next cycle, or at once if you answer in session. The finished change comes back to you to approve, and works from your next image install | The tokens of one large build, one approval, one install | Tokens go on a gap you may never hit |
| **[2] drop** | The written steps stay as they are | None | A late "no" is missed: a run you did not want spends quota, or a branch merges and has to be reverted |
| **[3] hold** | Worth doing, but not now. The next piece of work is offered instead, and a later [1] in session starts this one | None now | As [2], until you say go |

- **Blocks:** the roadmap's In flight item "a later "no" stops a build and its merge", and the spend-figures item that follows it.
- **Interim:** nothing is started; the check is made by hand as above.
- **If the answer differs:** nothing has to be redone.
