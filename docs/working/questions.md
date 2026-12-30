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
| [Q-558](#q-558--approve-2026-12-29-questions-script-two-fixes) | you: judgment | Start a build that fixes two faults in the script that numbers and counts these questions? | 2026-12-29 |
| [Q-559](#q-559--approve-2026-12-29-spend-figures-one-meaning) | you: judgment | Start a build that makes the token figures in these questions cover whole builds? | 2026-12-29 |
| [Q-560](#q-560--approve-2026-12-29-text-only-review-edge-cases) | you: judgment | Start a build that closes three gaps in the smaller review for text-only changes? | 2026-12-29 |
<!-- index:end -->

## Open

### Q-558 · approve-2026-12-29-questions-script-two-fixes
**Needs:** you: judgment · **Opened:** 2026-12-29 · **Status:** OPEN

Start a build that fixes two faults in the script that numbers and counts these questions?

**If you say no:** nothing starts, and both faults below stay. A [2] or a [3] frees one of the four build slots for other work. With no answer this keeps its slot.

`scripts/questions.sh` keeps the file you are reading: it hands out question numbers, checks the entries and counts them for the weekly digest.

- **It can run text as a command.** If a question's heading is malformed in a certain way, asking for the next number runs a command written inside that heading. The cycle did this on today's code in a scratch folder. No heading in the questions files looks like that today, and the script's own check would call it malformed, but nothing makes that check run first.
- **It hides how long builds wait for your go.** The weekly count puts questions like this one in the same row as real design choices. All five "real choices" opened today before this one were such questions. When you chose to approve each build (decision-log row 99, `docs/decisions/log.md`), the reason to go back on it was briefs waiting too long, and that wait can't be read now.
- **What it changes for you:** the weekly digest gets a row of its own for these questions, with their waiting time.
- **How it lands:** you approve the merge, because it changes a script that the merge gate trusts. It takes effect at your next image install.

**Size:** large by the cycle's own rule, because the script is part of the merge gate, though the change itself is a few lines and tests. No finished build of this size is counted yet. Today's three finished builds, two small and one medium, used 3.36M, 4.79M and 7.36M weighted tokens (a figure for comparing builds, not your plan's usage).

- **Read:** the brief, `docs/working/briefs/2026-12-29-questions-script-two-fixes.md`.

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] go** | The build starts in the next cycle, or at once if you answer in session, and comes back to you as a merge question when it is done | The tokens of one build, and one merge question to read | Tokens go on work you then do not merge; a merge can be reverted in one step |
| **[2] drop** | It stays as it is | None | A bad heading could one day run a command in the sandbox, and the wait for your go stays unmeasured |
| **[3] hold** | Worth doing, but not now. Other work is offered instead, and a later [1] in session starts this one | None now | As [2], until you say go |

- **Blocks:** the roadmap's In flight item "two faults in the questions script".
- **Interim:** nothing is started. The cycle runs the script's check on the file before each landing, so a malformed heading is caught there, though later than it should be.
- **If the answer differs:** nothing has to be redone.

### Q-559 · approve-2026-12-29-spend-figures-one-meaning
**Needs:** you: judgment · **Opened:** 2026-12-29 · **Status:** OPEN

Start a build that makes the token figures in these questions cover whole builds?

**If you say no:** nothing starts, and the figures can be too low without saying so. A [2] or a [3] frees one of the four build slots for other work. With no answer this keeps its slot.

Each of these questions has a **Size:** line that shows what earlier builds used, and each cycle ends with a "Spent today" total. Both can be low without a mark:

- **Runs are not added up.** A build that is sent back runs again, up to four times. Each run gets its own figure, and the size line reads one run as if it were the whole build.
- **Some builds are left out.** A build that ends after its session has closed is not in the day's total, and nothing says so. With four builds at once this is likelier than it was with one.
- **Some can't be counted.** When a build's log is spread over two sessions, the counting script prints `?`. That happened to 3 finished builds here.
- **So far:** today's figures are right, because each of those builds ran once and ended in its own session.
- **What it changes for you:** you approve builds on figures that mean one thing, and a build that could not be counted is named.
- **How it lands:** you approve the merge, because it changes the instructions of the dev cycle, which are part of the merge gate. It takes effect at your next image install.

**Size:** large: it changes the dev cycle's instructions, which count as part of the merge gate, one script, and the tests of both. No finished build of this size is counted yet. Today's three finished builds, two small and one medium, used 3.36M, 4.79M and 7.36M weighted tokens (a figure for comparing builds, not your plan's usage).

- **Read:** the brief, `docs/working/briefs/2026-12-29-spend-figures-one-meaning.md`.

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] go** | The build starts in the next cycle, or at once if you answer in session, and comes back to you as a merge question when it is done | The tokens of one build, and one merge question to read | Tokens go on work you then do not merge; a merge can be reverted in one step |
| **[2] drop** | It stays as it is | None | Your go may rest on a figure that is too low, more often now that four builds can run at once |
| **[3] hold** | Worth doing, but not now. Other work is offered instead, and a later [1] in session starts this one | None now | As [2], until you say go |

- **Blocks:** the roadmap's In flight item "the spend figures mean one thing".
- **Interim:** nothing is started. The cycle adds up the runs by hand if a build is sent back, and says so.
- **If the answer differs:** nothing has to be redone.

### Q-560 · approve-2026-12-29-text-only-review-edge-cases
**Needs:** you: judgment · **Opened:** 2026-12-29 · **Status:** OPEN

Start a build that closes three gaps in the smaller review for text-only changes?

**If you say no:** nothing starts, and some text-only changes still get the full review. A [2] or a [3] frees one of the four build slots for other work. With no answer this keeps its slot.

You asked for a smaller review of changes that touch only text, to save tokens, and approved it on 2026-12-29. A later check found three places where it falls short:

- **A saved log undoes it.** Reviewers are told to save their raw output. If a branch commits that as a `.log` or `.txt` file, it no longer counts as text only and gets the full review. This is the one that costs tokens.
- **A record can show too few checks.** When a late fix makes one more review pass due, the record starts its count of fact-check runs again, so it shows one where two were made.
- **One rule is where its reader no longer looks.** It says which reviewers a nearly text-only change keeps, and it is missing from the step that picks them.
- **What it changes for you:** nothing you see day to day. All three err on the safe side today, so nothing has gone through unreviewed because of them.
- **How it lands:** you approve the merge, because it changes a file under `workflows/`, which you keep for your own approval, and a skill file. It takes effect at your next image install.

**Size:** small: a sentence or two for each gap and the tests that quote them, and probably the smaller review itself. The two finished builds of this size, both today's, used 3.36M and 4.79M weighted tokens (a figure for comparing builds, not your plan's usage).

- **Read:** the brief, `docs/working/briefs/2026-12-29-text-only-review-edge-cases.md`.

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] go** | The build starts in the next cycle, or at once if you answer in session, and comes back to you as a merge question when it is done | The tokens of one build, and one merge question to read | Tokens go on work you then do not merge; a merge can be reverted in one step |
| **[2] drop** | It stays as it is | None | Now and then a text-only change costs a full review |
| **[3] hold** | Worth doing, but not now. Other work is offered instead, and a later [1] in session starts this one | None now | As [2], until you say go |

- **Blocks:** the roadmap's In flight item "three edge cases of the smaller review".
- **Interim:** nothing is started. A build that saves review output is told nothing new, so it may pay for the full review.
- **If the answer differs:** nothing has to be redone.

