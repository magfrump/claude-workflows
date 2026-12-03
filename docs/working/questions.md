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
| [Q-417](#q-417--merge-gate-2026-12-03-check-answer-contract-table-4a599d6e385d) | you: judgment | Merge the `check_answer` cleanup: its contract written as a table pinned to tests, one rule for which answe... | 2026-12-03 |
| [Q-418](#q-418--merge-gate-2026-12-03-reader-test-high-stakes-entries-3b4eede0e91c) | you: judgment | Merge the dev-cycle step that reader-tests a high-stakes owner entry before filing it (your Q-376 "yes"), t... | 2026-12-03 |
| [Q-350](#q-350--threat-model-walkthrough-2026-q4) | you: walkthrough | Walk through the risks you accepted in the build-loop design (about 20 minutes) and say for each: keep, tig... | 2026-11-20 |
<!-- index:end -->

## Open

### Q-418 · merge-gate-2026-12-03-reader-test-high-stakes-entries-3b4eede0e91c
**Needs:** you: judgment · **Opened:** 2026-12-03 · **Status:** OPEN

Merge the dev-cycle step that reader-tests a high-stakes owner entry before filing it (your Q-376 "yes"), though it came out much heavier than the brief asked for?

**If you say no:** high-stakes entries keep going to you untested, as now; nothing else changes.

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] merge** | The gate merges it; the cycle follows it once the release is installed (Q-392's paste) | reading the summary below | about 127 more lines of skill text the cycle must follow; one `git revert` undoes it |
| **[2] drop** | The brief closes; entries go untested | none | a misread like Q-278's can recur |
| **[3] changes needed: simplify** | Back to the loop (dispatch 2 of 4) with your note, e.g. "keep the test and its record line; drop the file-hash write check and run-folder machinery" | one line | another loop run and a new entry |

- **Why it's yours:** the change is the dev-cycle skill (gate code), which self-merge never lands.
- **What it changes, by the loop's account:** before filing an entry that reopens a hard constraint (an `H` line in `docs/constraints.md`) or follows a misread in the last 30 days, step 9 runs the reader-testing skill's light tier against `docs/audiences/owner.md`, revises the entry without changing its option rows, and writes one record line (ran, revised, open items, or why it did not run). The test never blocks filing.
- **Why it is heavy, in the cycle's reading:** to make sure the simulated readers wrote nothing, the step hashes every file listed in both checkouts before and after, hashes and cleans its run folder, and checks staged files before the land, with a 2700-second bound. That machinery is most of the 127 added skill lines; the brief asked for a light-tier run and a record line. The loop suggests moving it into a tested script later.
- **How it was reviewed:** the committed rubric `docs/reviews/code-review-rubric-2026-12-02-feat-reader-test-high-stakes-entries.md`; 12 passes (the last 8 full-branch with three fact-check runs and the security, performance and API critics), the last red fixed before pass 12, a conditional pass. The gate reads it as open: row A7's status ("Fixed at df7d5b0d …") is not in its status form, and one amber table has no Status column. One amber ships acknowledged (A35: a new staged file on an already-listed path goes unseen by the staged check). The suite pinning the step passes (63/63); the health check and hermeticity lint pass.
- **What an attacker would want here:** a simulated reader that writes into the repository during the test; the write check exists to catch that, and the readers run as read-only Explore agents.
- **Read:** `git diff main...3b4eede0e91cb5555e707b943f3fb58d206086a9 -- skills/ test/` · the loop's research doc `docs/working/research-2026-12-03-reader-test-high-stakes-entries.md` on that branch (pre-mortem, "For the dev cycle").

TIP: 3b4eede0e91cb5555e707b943f3fb58d206086a9

`--check`'s lines:

```
ok docs/working/briefs/2026-12-03-reader-test-high-stakes-entries.md 3b4eede0e91cb5555e707b943f3fb58d206086a9 978d873c7dd3b1900406e15aaa3c62b9586a36b2
path docs/working/briefs/2026-12-03-reader-test-high-stakes-entries.md A docs/reviews/code-review-rubric-2026-12-02-feat-reader-test-high-stakes-entries.md
path docs/working/briefs/2026-12-03-reader-test-high-stakes-entries.md M docs/working/briefs/2026-12-03-reader-test-high-stakes-entries.md
path docs/working/briefs/2026-12-03-reader-test-high-stakes-entries.md A docs/working/research-2026-12-03-reader-test-high-stakes-entries.md
path docs/working/briefs/2026-12-03-reader-test-high-stakes-entries.md M skills/dev-cycle/SKILL.md
path docs/working/briefs/2026-12-03-reader-test-high-stakes-entries.md M test/scripts/build-loop-orchestrator.bats
rubric docs/working/briefs/2026-12-03-reader-test-high-stakes-entries.md: open docs/reviews/code-review-rubric-2026-12-02-feat-reader-test-high-stakes-entries.md A7 amber: Fixed at df7d5b0d (30 minutes per subagent, then not run)
rubric docs/working/briefs/2026-12-03-reader-test-high-stakes-entries.md: unread docs/reviews/code-review-rubric-2026-12-02-feat-reader-test-high-stakes-entries.md line 54: a amber table has no Status column
```

### Q-417 · merge-gate-2026-12-03-check-answer-contract-table-4a599d6e385d
**Needs:** you: judgment · **Opened:** 2026-12-03 · **Status:** OPEN

Merge the `check_answer` cleanup: its contract written as a table pinned to tests, one rule for which answers files count, and the file named when the gate refuses an approval?

**If you say no:** `check_answer`, the gate's reader of your answers, keeps its prose contract and the mode rule written twice, and a refused `--approved` keeps not saying which answers file it read; nothing it decides changes either way.

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] merge** | The gate merges it; it runs from the next image release (Q-392's paste) | reading the summary below | one `git revert` undoes it |
| **[2] drop** | The brief closes; the cleanup is not made | none | the contract stays prose, hard to check against the code |
| **[3] changes needed** | Your note goes back to the loop (dispatch 2 of 4) | one line naming the change | another loop run and a new entry |

- **Why it's yours:** gate code (`scripts/build-loop.sh`, `scripts/lib/dev-cycle-read.sh`), which self-merge never lands.
- **What it changes, by the loop's account:** the contract comment becomes a 21-row table, each row naming the tests that pin it, and a new test fails when a named test is missing or ambiguous. `isanswers PATH [MODE]` holds the rule that an answers file must be a plain, non-executable file (mode 100644), used by both readers. A refused `--merge --approved` whose answer came from an answers file now ends " (from FILE:LINE)". No decision changes: `--check-answer` over all 384 IDs on main gives byte-identical output before and after (213 keep, 37 drop, 21 done, 99 unrecognized, 3 open, 11 skip), re-run by two fact-checkers. Two refusal messages read differently, for cases main does not have; both still refuse.
- **How it was reviewed:** the committed rubric `docs/reviews/code-review-rubric-2026-12-02-fix-check-answer-contract-table.md`: 0 red and 14 amber rows, none open; three `/code-review` passes with the security, performance and API critics (security and performance found nothing). The final pass's four wording fixes (comments, docs, one test title) were not re-reviewed, so the rubric reads as a conditional pass. Four touched suites pass (293 cases); shellcheck and the hermeticity lint pass; the health check passed at 006fc160, before comment, doc and test-only commits.
- **What an attacker would want here:** an answers file the gate reads as your approval that a plain file rule would refuse (an executable or a symlink); the rule now lives in one function both readers call, and a test pins each case.
- **Left out:** row 11 (the answers files cannot be listed) has no test; pinning it needs a git failure injected mid-listing.
- **Read:** `git diff main...4a599d6e385d648f682aee412040eb6399b8c700 -- scripts/ test/` · the loop's research doc `docs/working/research-2026-12-03-check-answer-contract-table.md` on that branch.

TIP: 4a599d6e385d648f682aee412040eb6399b8c700

`--check`'s lines:

```
ok docs/working/briefs/2026-12-03-check-answer-contract-table.md 4a599d6e385d648f682aee412040eb6399b8c700 7053acb9b11d8dca672ffaf674f9a1fed1450c2f
path docs/working/briefs/2026-12-03-check-answer-contract-table.md A docs/reviews/code-review-rubric-2026-12-02-fix-check-answer-contract-table.md
path docs/working/briefs/2026-12-03-check-answer-contract-table.md M docs/working/briefs/2026-12-03-check-answer-contract-table.md
path docs/working/briefs/2026-12-03-check-answer-contract-table.md A docs/working/research-2026-12-03-check-answer-contract-table.md
path docs/working/briefs/2026-12-03-check-answer-contract-table.md M scripts/build-loop.sh
path docs/working/briefs/2026-12-03-check-answer-contract-table.md M scripts/lib/dev-cycle-read.sh
path docs/working/briefs/2026-12-03-check-answer-contract-table.md M test/scripts/build-loop-merge.bats
path docs/working/briefs/2026-12-03-check-answer-contract-table.md M test/scripts/dev-cycle.bats
rubric docs/working/briefs/2026-12-03-check-answer-contract-table.md: clean docs/reviews/code-review-rubric-2026-12-02-fix-check-answer-contract-table.md: 0 red and 14 amber rows, none open
```

### Q-350 · threat-model-walkthrough-2026-q4
**Needs:** you: walkthrough · **Opened:** 2026-11-20 · **Status:** OPEN

Walk through the risks you accepted in the build-loop design (about 20 minutes) and say for each: keep, tighten or retire.

**If you say no:** every residual stays accepted as listed, and the next walkthrough comes back on or after 2027-02-20 (watch Q-351).

- **Why it's yours:** these are risks you accepted (mostly in Q-103, the build-loop policy entry, answered self-merge on 2026-10-17); only you can keep or retire them. You asked for this each quarter in Q-340 [1].
- **Read:** the table and checks in `docs/working/research-2026-11-20-threat-model-walkthrough-prep.md` §3-§5 (16 rows, R1 to R16; R13 to R16 are out of scope under constraint S1, a hostile author, and get one question together).
- **Time:** about 20 minutes; the checks are git and `rg` commands, one `scripts/questions.sh check`, and a look at GitHub's branch list and `/artifacts`; the host install check (C11) waits for the next release.
- **Three rows worth your look first** (the preparation found them; none is decided): R2's stated bound changed after you accepted it (the plan says the sandbox bounds a steered loop, but decision-log row 88 removed the sandbox on 2026-11-12, so the bound is the container plus `permissions.deny` and the approve hook); R6 is reachable today (`/workspace` holds main and other sessions switch its branch); R10 occurred once (Q-339's approving answer line was written by a cycle session from your in-session answer, and nothing in git records that you gave it).

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] keep all** | Every residual stays accepted as listed. | About 20 minutes. | A risk that has moved stays unaddressed until next quarter. |
| **[2] keep, with changes** | Answer per row, for example "R2 tighten, R8 retire". | About 20 minutes plus one line. | A tighten becomes a roadmap item the cycle builds. |

- **Blocks:** nothing.
- **Interim:** every residual stays accepted as it was; nothing changes until you answer.
- **If the answer differs:** each "tighten" becomes a roadmap item; each "retire" gets a decision-log row and leaves next quarter's table.

