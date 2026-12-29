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
| [Q-555](#q-555--approve-2026-12-29-restamp-reports-no-workflow-arm) | you: judgment | Start a build that clears the 643 identical warnings each health check prints? | 2026-12-29 |
<!-- index:end -->

## Open

### Q-555 · approve-2026-12-29-restamp-reports-no-workflow-arm
**Needs:** you: judgment · **Opened:** 2026-12-29 · **Status:** OPEN

Start a build that clears the 643 identical warnings each health check prints?

**If you say no:** nothing starts, and the warnings stay. A [2] or a [3] frees the one build slot for other work. With no answer this keeps the slot, so the cycle offers you no other build.

The health check is the test run the cycle makes after changes reach main. For each stored sample report of a skill, it warns when the script that produces those reports has changed since. The script changed on 2026-12-23, in a way that seems not to touch these reports, so 174 of them now warn on every run. The build checks that it really does not touch them, then updates the recorded version in each. No report is produced again, and no code changes.

- **What it changes for you:** nothing you see day to day. A warning that matters would no longer be lost among 643 that do not.
- **How it lands:** on its own, without a second question, because it changes only test data.
- **It has come back before:** this is the third such clean-up since 2026-11-20. The build also says whether something small would stop that, and builds none of it.

**Size:** small: one line in each of 174 data files, and one review pass. No finished build of this size is counted yet. The only build counted so far, today's medium review, used 7.36M weighted tokens (a figure for comparing builds, not your plan's usage).

- **Read:** the brief, `docs/working/briefs/2026-12-29-restamp-reports-no-workflow-arm.md`.

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] go** | The build starts in the next cycle, or at once if you answer in session, and merges by itself when it is done | The tokens of one small build | Tokens go on tidiness; the change can be reverted in one step |
| **[2] drop** | The warnings stay | None | A new warning goes unseen among the old ones |
| **[3] hold** | Worth doing, but not now. The next piece of work is offered instead, and a later [1] in session starts this one | None now | As [2], until you say go |

- **Blocks:** the roadmap's In flight item "643 'shared harness changed since generation' warnings in each health check".
- **Interim:** nothing is started; the health check passes with the warnings.
- **If the answer differs:** nothing has to be redone.
