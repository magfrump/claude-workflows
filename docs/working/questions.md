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
| [Q-557](#q-557--approve-2026-12-29-memory-review-large-diff) | you: judgment | Start a build that keeps the sandbox launcher from stopping early when Claude's saved memory changed a lot? | 2026-12-29 |
<!-- index:end -->

## Open

### Q-557 · approve-2026-12-29-memory-review-large-diff
**Needs:** you: judgment · **Opened:** 2026-12-29 · **Status:** OPEN

Start a build that keeps the sandbox launcher from stopping early when Claude's saved memory changed a lot?

**If you say no:** nothing starts, and the launcher keeps the fault below. A [2] or a [3] frees the one build slot for other work. With no answer this keeps the slot, so the cycle offers you no other build.

`cc-isolated`, the launcher you start sandbox sessions with, shows you what changed in Claude's saved memory and asks whether to keep it. When the change is much larger than 200 KB, the launcher ends at that point, with no message and before it takes your answer.

- **After a session:** it ends before the exit scan, the check for git settings the session may have planted. So that check is skipped without a word.
- **Before a session:** the launch stops, and so does every later one for that project, until the memory is cleared by hand.
- **How likely it is:** no such case is on record, and saved memory is usually far smaller. The cycle ran the launcher's own function: a 159 KB change works, an 829 KB one fails.
- **What it changes for you:** the launcher always finishes the review, tells you when it showed only part of the change, and goes on to the exit scan.
- **How it lands:** on its own, without a second question. You get it with your next image install; it asks for no extra step.

**Size:** small: one function in the launcher and its tests, and one or two review passes. The two finished builds of this size, both today's, used 3.36M and 4.79M weighted tokens (a figure for comparing builds, not your plan's usage).

- **Read:** the brief, `docs/working/briefs/2026-12-29-memory-review-large-diff.md`.

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] go** | The build starts in the next cycle, or at once if you answer in session, and merges by itself when it is done | The tokens of one small build | Tokens go on a case you may never hit; the change can be reverted in one step |
| **[2] drop** | The launcher stays as it is | None | A very large memory change skips the exit scan, or blocks a project's sandbox until you clear the memory by hand |
| **[3] hold** | Worth doing, but not now. The next piece of work is offered instead, and a later [1] in session starts this one | None now | As [2], until you say go |

- **Blocks:** the roadmap's In flight item "a large memory change stops the launcher before its safety scan".
- **Interim:** nothing is started. If a launcher exit prints a long memory change and then no question, the exit scan did not run.
- **If the answer differs:** nothing has to be redone.
