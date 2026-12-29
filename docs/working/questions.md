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
| [Q-553](#q-553--approve-2026-12-29-post-hoc-review-four-merges) | you: judgment | Start a build that reviews the parts of your last four hand-made merges that no reviewer has read, and writ... | 2026-12-29 |
<!-- index:end -->

## Open

### Q-553 · approve-2026-12-29-post-hoc-review-four-merges
**Needs:** you: judgment · **Opened:** 2026-12-29 · **Status:** OPEN

Start a build that reviews the parts of your last four hand-made merges that no reviewer has read, and writes a report?

**If you say no:** nothing starts. A [2] or a [3] frees the one build slot for other work. With no answer this keeps the slot, so the cycle offers you no other build.

The four merges are the ones you approved in session on 2026-12-28 and 29: your go before each build, the size line in that question, the count of what a build really used, and the smaller review for text-only changes. All four are live in the image you installed. Each branch but the size line had a review, but the fixes made after its last review pass were not reviewed, and the size line has no review record at all.

- **What it changes for you:** no script, skill or workflow. You get a report that says whether anything needs fixing. Each fix would come to you as its own question.
- **Why now:** you are measuring the new setup, and the measure is the token count from `scripts/loop-spend.py`. That script's last fix is among the unread parts. The review also works out one build's total a second way, to see whether the script is right.

**Size:** medium: one review pass, but over parts of a skill, a script and the review rules, plus the second count. No finished build has been counted with the new script yet, so there is no past figure to show. This would be the first.

- **Read:** the brief, `docs/working/briefs/2026-12-29-post-hoc-review-four-merges.md`.

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] go** | The build starts in the next cycle, or at once if you answer in session. The report lands without another question, since it changes only documents | The tokens of one medium build | The quota goes on a report that finds little |
| **[2] drop** | The review is not done, and its four roadmap items close | None | A mistake in the unread fixes shows up in use, for example as a wrong token count while you are measuring |
| **[3] hold** | Worth doing, but not now. The next piece of work is offered instead, and a later [1] starts this one | None now | As [2], until you say go |

- **Blocks:** the roadmap's In flight item "post-hoc review of four merges".
- **Interim:** nothing is started. The four changes stay in use as they are.
- **If the answer differs:** nothing has to be redone.
