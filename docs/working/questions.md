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
| [Q-568](#q-568--stopped-2026-12-29-skill-read-back-hook-1) | you: judgment | Q-568: [2] | 2026-12-29 |
| [Q-569](#q-569--approve-2026-12-29-fact-check-replicates-yield) | you: judgment | Q-569: [1] | 2026-12-29 |
| [Q-570](#q-570--approve-2026-12-29-priority-levels) | you: judgment | Start a build that replaces the "start this build?" questions with a list you sort into priority levels? | 2026-12-29 |
| [Q-566](#q-566--image-lag) | you: terminal | Install the release that carries the launcher's fixed memory review and the three builds you approved today? | 2026-12-29 |
<!-- index:end -->

## Open

### Q-570 · approve-2026-12-29-priority-levels
**Needs:** you: judgment · **Opened:** 2026-12-29 · **Status:** OPEN

Start a build that replaces the "start this build?" questions with a list you sort into priority levels?

**If you say no:** nothing starts, and each brief goes on getting its own question. A [2] or a [3] frees one of the four build slots for other work. With no answer this keeps its slot.

You asked for this on 2026-12-29. This is the shape I propose, and the build compares it with others before it writes code:

- **One text file, one line per idea or brief,** under five headings: **1, build** · **2, next** · **3, later** · **Dropped** · **New, not sorted**. You move lines in an editor and commit, or tell me in session ("move A and B to 1").
- **Level 1 is your go for everything in it,** in the order you put it, even for an idea with no brief yet. I write the brief and start.
- **Level 2 gets its brief written ahead,** so you can read it before you move it up. Nothing is built. Level 3 stays an idea and costs nothing.
- **I can only suggest a level.** The merge check refuses it if I put something in level 1 without your word.
- **Taking an item out of level 1 stops it,** its merge included.
- **I still come back to you** when an item turns out clearly bigger than its line said, and for the finished builds that need your approval today.

**What the first version leaves out:** dragging. The board's web page has no code in it that runs in the browser, by design, so dragging there would be a second build that changes the same list. If you want it in the first version, answer `[1], with dragging`.

**Size:** large: it changes the merge check and the dev cycle's instructions. Finished large builds used 6.44M and 9.83M weighted tokens, and all finished builds 1.82M to 10.18M (figures for comparing builds, not your plan's usage).

- **Read:** the brief, `docs/working/briefs/2026-12-29-priority-levels.md`, "Starting shape".

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] go** (recommended) | The build starts once the later-"no" build has merged, since it uses that build's rule. It comes to you for approval before it merges, and works from the next image install | The tokens of one large build, and one approval | You keep the questions until it merges, and one revert brings them back |
| **[2] drop** | One question per brief, as now | A read for each build | You go on answering questions that so far all ended in go |
| **[3] hold** | Worth doing, but not now. A later [1] in session starts it | None now | As [2], until you say go |

- **Blocks:** the roadmap's In flight item "sort ideas into priority levels".
- **Interim:** each brief still gets its own question.
- **If the answer differs:** nothing has to be redone.

### Q-569 · approve-2026-12-29-fact-check-replicates-yield
**Needs:** you: judgment · **Opened:** 2026-12-29 · **Status:** ANSWERED
Q-569: [1]

Start a small research build that counts what the second and third fact-checks in a review really find?

**If you say no:** nothing starts, and each review goes on as now. A [2] or a [3] frees one of the four build slots for other work. With no answer this keeps its slot.

When a build finishes, its last review runs the fact-check three times over the same text and keeps the harshest verdict. You chose that in September, at about 300,000 more tokens a build (Q-087 [2], decision-log row 63, `docs/decisions/log.md`). In October you put off looking at it again, so I ask before I start.

- **Why now:** fact-checks were the largest part of reviewing in today's seven finished builds: 16.62M of 43.78M weighted tokens (38%). The security, API and performance reviewers together used 7.83M (18%). The 16.62M covers every fact-check, single runs too, so the part that could be saved is smaller.
- **What it would do:** reports already kept in the repo say what each of the three runs found for each claim. The build counts how often the second and third found a serious problem that the first missed. It runs no new reviews to get data.
- **What you get:** one document, with an answer to the test your September decision set for reopening it: 90% agreement or more, over at least 20 claims. Nobody has counted that yet.
- **What it does not do:** it changes no review. If the count favours fewer runs, that comes to you as its own question.
- **How it lands:** on its own, since it only adds a document.

**Size:** small: one document and one counting script printed in it, with the smaller review for text-only changes. Finished small builds used 1.82M, 3.36M, 4.79M and 10.18M weighted tokens; the 1.82M one had that smaller review too (figures for comparing builds, not your plan's usage).

- **Read:** the brief, `docs/working/briefs/2026-12-29-fact-check-replicates-yield.md`.

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] go** (recommended) | The build starts in the next cycle, or at once if you answer in session, and merges by itself when it is done | The tokens of one small build | The count favours three runs, and you have spent those tokens to know it |
| **[2] drop** | Three runs stay, uncounted | None now | If the extra runs find little, every build goes on paying for them |
| **[3] hold** | Worth doing, but not now. The next piece of work is offered instead, and a later [1] in session starts this one | None now | As [2], until you say go |

- **Blocks:** the roadmap's In flight item "count what the second and third fact-checks find".
- **Interim:** nothing is started, and reviews run as now.
- **If the answer differs:** nothing has to be redone.

### Q-568 · stopped-2026-12-29-skill-read-back-hook-1
**Needs:** you: judgment · **Opened:** 2026-12-29 · **Status:** ANSWERED
Q-568: [2]

Brief 2026-12-29-skill-read-back-hook's build loop stopped: the failure you approved it for did not happen. Drop the build, or have it built anyway?

**If you say no:** nothing is built and nothing breaks. The brief stays open until you answer, but it takes no build slot.

> Reason: brief looks wrong: the read-back rule did not fail; that summary took effect at 03:27:10, read 6 s later

This build was to add a small script that tells the dev cycle to reread its instructions after its conversation is summarized. You said go in Q-567 ("Start a build that adds a hook to remind the dev cycle to reread its instructions", `docs/working/questions-archive.md`). My question there said that the written rule "failed once": that I had worked for eight minutes after a summary, your three merges included, before I read my instructions back. **That was wrong, and the mistake was mine.**

- **What happened:** Claude Code wrote that summary at 03:20 UTC but put it in place only at 03:27:10. The landed passes, the build start and your merges all came before that, with my full instructions still in view. I read the missing part back six seconds after it took effect.
- **Why I got it wrong:** the summary kept the last eight minutes of messages and placed them below its own text, so it looked as if that work had come after it.
- **What I checked:** the session's own log, not only the build's word. The conversation held between 320,000 and 358,000 tokens through that work and dropped to 127,000 only after 03:27:10.
- **Where the rule stands:** all four summaries so far were read back whole within seconds. The test asks for six in a row, so it is open again (watch Q-530). If it fails, the hook comes back to you as a new question.
- **Spent on this build:** 0.41M weighted tokens (a figure for comparing builds, not your plan's usage). It wrote no code.

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] build it anyway** | The build runs again and adds the hook as a second safeguard for a rule that has not failed so far | The tokens of one medium build | A script to maintain that repeats what the cycle already does |
| **[2] drop** (recommended) | The brief closes. The written rule goes on, and the watch goes on counting | None | If the rule fails later, some work is done without the instructions in view before the watch shows it |

- **Read:** `docs/working/research-2026-12-29-skill-read-back-hook.md` on branch `feat/skill-read-back-hook`, "What is true".
- **Blocks:** the roadmap's In flight item "a hook puts the dev cycle's instructions back in view after a summary".
- **Interim:** nothing is started; the cycle rereads its instructions by the written rule.
- **If the answer differs:** nothing has to be redone.

What the build wrote in its marker (its handoff note):

> The brief builds a hook because the dev-cycle skill's own rule (read the skill back after a summary) is said to have failed once.
> It did not. Claude Code wrote that summary early, at 03:20:20 UTC on 2026-12-30, and applied it at 03:27:10.
> Until then the whole conversation was in view: its size rose from 322,581 to 357,903 tokens with no drop.
> The two landed passes, the build start and the three merges all came before 03:27:10.
> At 03:27:16 the session read lines 687 to 1725 of the skill, the whole missing part.
> The summary kept the last eight minutes of messages after its own text, which makes that work look as if it followed the summary.
>
> Evidence, with log line numbers: docs/working/research-2026-12-29-skill-read-back-hook.md, "What is true".
>
> By the time each summary took effect, four of four were read back whole at once.
> So the watch on the rule (Q-530, whose bar is six in a row) looks open again, not failed.
> The owner's go for this build (Q-567) was given on the statement that the rule had failed once.
>
> No code was written, and the brief's Status line is still open.
>
> Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>
> Claude-Session: https://claude.ai/code/session_01LnnDaHz1eGvE5rabdvjbce

### Q-566 · image-lag
**Needs:** you: terminal · **Opened:** 2026-12-29 · **Status:** OPEN

Install the release that carries the launcher's fixed memory review and the three builds you approved today?

**If you say no:** nothing breaks. The image keeps the old launcher and the old copies of the three changes, so a large change to saved memory can still pass the launcher's review without you seeing all of it.

**A good moment to install.** Not yet: two builds are running in this sandbox or about to. `2026-12-29-memory-review-hidden-text` is the next fix to that same review, and worth waiting for. `2026-12-29-later-no-stops-build` makes a later "no" from you stop a build and its merge; it comes to you for approval first. Whether an install or a new sandbox would disturb a running build has not been checked, so a moment with none running is best. The cycle rewrites this entry as they end.

- C (the image): `e14b31f89d6d2b4da56ea9ae1efcf8e0cf2a06b2`; M (main): `efddb465160024f69dfb4829d41875f0b325d63a`
- **Fully checked:** the full check (every test and lint in the repo) passed on `27ca0bf5`: 3,099 tests, no failure. Only cycle records have landed since, up to the state this entry installs. It cannot build the image, so the install is the first test of that.
- **Merged without your review:**
  - `9eefdc89 Merge branch 'fix/memory-review-large-diff' (build-loop self-merge)`: when a session ends, the launcher shows what changed in its saved memory and asks whether to keep it. A large change is now shown whole, and a discard empties the folder in place, so a container that is still running loses the text too. The only change here to a program that runs on your host.
  - `92a5c462 Merge branch 'test/no-early-exit-pipes' (build-loop self-merge)`: a test that failed at random no longer does. Tests and records only.
  - `1bbcbbea Merge branch 'test/restamp-reports-no-workflow-arm' (build-loop self-merge)`: new stamps on saved test reports, and one test. Nothing that a session loads.
  - `629e70c1 Merge branch 'review/post-hoc-2026-12-28-merges' (build-loop self-merge)`: the review of your four merges of 2026-12-28 and 29. Documents only.
- **What changes for you:**
  - `bd4242ec` (Q-565 [1]): asking for the next question number can no longer run a command hidden in a heading, and the weekly count shows your "start this build?" questions in a row of their own.
  - `faf93c5c` (Q-562 [1]): the token figures in those questions cover every run of a build, and builds that end after their session closed are counted.
  - `0dcb7a3d` (Q-561 [1]): a review log saved as a `.md` file no longer turns the smaller review for text-only changes into a full one.
- Routine: 49 other landings: cycle records, your answers, and your own edits (four build slots at `9085fabc`, the direction notes at `113b0d3c`).
- Full list: `git -c log.showSignature=false log --first-parent --format='%h %s' e14b31f89d6d..efddb465160024f69dfb4829d41875f0b325d63a`
- Paths changed outside `docs/`: `devcontainer-config/cc-isolated.sh`, `scripts/loop-spend.py`, `scripts/questions.sh`, `skills/code-review/SKILL.md`, `skills/dev-cycle/SKILL.md`, `workflows/review-fix-loop.md`; under `test/`: 181 paths; under `docs/`: 83 paths.

**Also at this release:** these are the watches' own asks, not checked as the paste is.
- Ask: this release changes `devcontainer-config/`, so it does re-bless (the installer records the sandbox's settings as reviewed). Right after the install and before anything else, send back three lines: the bless output's `Verified live:` and `Next:` lines, and the `Blessed config` line of `cc-isolated --list`. To catch the first two, add ` 2>&1 | tee "$TMPDIR/install.log"` after the paste's closing quote, then run `grep -E 'Verified live:|^Next:' "$TMPDIR/install.log"` and `cc-isolated --list 2>&1 | grep -i 'blessed config'` (for watch Q-167, which waits to read the hints a fresh bless prints)
- Ask: after the install, in a repository whose saved memory you do not mind testing on: start `cc-isolated`, type `! echo test > /claude-memory/zz-test.md` in the session, exit, and answer `d` (discard) when the launcher shows the change. Start `cc-isolated` again and type `! ls /claude-memory; echo test > /claude-memory/zz-two.md`, then exit. Say whether `zz-test.md` was gone from the list with your other memory files still there, and whether the launcher then showed `zz-two.md` as a change (answer `d` again). (for watch Q-564, which waits to see that a discard in the launcher's memory review also clears what a running container sees)

```
sh -c 'n=0; if cd "/home/magfrump/claude-workflows"; then n=1; fi; if h="$(git rev-parse HEAD)" && test "$h" = "$(git rev-parse refs/heads/main)"; then n=$((n+1)); else echo "release refused: this checkout is not at the tip of main"; fi; for p in scripts/build-loop.sh scripts/cc-mod-check.sh scripts/d6.sh scripts/dev-cycle.sh scripts/questions.sh scripts/lib/ skills/dev-cycle/ devcontainer-config/cc-exit-scan.sh devcontainer-config/cc-gitdir.sh devcontainer-config/install.sh; do if g="$(git rev-parse "HEAD:$p")" && test "$g" = "$(git rev-parse "efddb465160024f69dfb4829d41875f0b325d63a:$p")"; then n=$((n+1)); else echo "release refused: $p changed after efddb465160024f69dfb4829d41875f0b325d63a: run the dev cycle for a new paste"; fi; done; case "$n" in 12) ./devcontainer-config/install.sh;; *) echo "release refused: $n of 12 checks passed"; false;; esac'
```

Run it on the host, then start a new sandbox. Interim: the image's gate runs.

