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
| [Q-556](#q-556--approve-2026-12-29-no-early-exit-pipes-in-tests) | you: judgment | Start a build that stops a test from failing at random when the machine is busy? | 2026-12-29 |
<!-- index:end -->

## Open

### Q-556 · approve-2026-12-29-no-early-exit-pipes-in-tests
**Needs:** you: judgment · **Opened:** 2026-12-29 · **Status:** OPEN

Start a build that stops a test from failing at random when the machine is busy?

**If you say no:** nothing starts, and the test can fail again now and then. A [2] or a [3] frees the one build slot for other work. With no answer this keeps the slot, so the cycle offers you no other build.

The health check is the test run the cycle makes after changes reach main. Today one of its tests failed although nothing was wrong, then passed five times out of five alone. The cause is known: the test searches a command's output in a way that can report a failure when the search succeeds quickly. The build fixes that test and any other that searches the same way under the same setting.

- **What it changes for you:** fewer false alarms. Each one stops the slower half of the tests from running and costs a rerun and a look.
- **How likely it is:** one false failure from this test is on record. The same fault was fixed in other places twice before, on 2026-10-29 and 2026-11-20.
- **How it lands:** on its own, without a second question, because it changes only test files.

**Size:** small: one test file for certain, a few more at most, and one or two review passes. The one finished build of this size, today's warnings clean-up, used 3.36M weighted tokens (a figure for comparing builds, not your plan's usage).

- **Read:** the brief, `docs/working/briefs/2026-12-29-no-early-exit-pipes-in-tests.md`.

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] go** | The build starts in the next cycle, or at once if you answer in session, and merges by itself when it is done | The tokens of one small build | Tokens go on a rare failure; the change can be reverted in one step |
| **[2] drop** | The tests stay as they are | None | A false failure now and then, each with a rerun |
| **[3] hold** | Worth doing, but not now. The next piece of work is offered instead, and a later [1] in session starts this one | None now | As [2], until you say go |

- **Blocks:** the roadmap's In flight item "a launcher test fails now and then because of how it searches output".
- **Interim:** nothing is started; a red run is checked by running the failed test alone.
- **If the answer differs:** nothing has to be redone.
