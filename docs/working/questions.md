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
| [Q-570](#q-570--approve-2026-12-29-priority-levels) | you: judgment | Start a build that replaces the "start this build?" questions with a list you sort into priority levels? | 2026-12-29 |
| [Q-571](#q-571--merge-gate-2026-12-29-later-no-stops-build-7e5e4475a226) | you: judgment | Merge the build that makes a later "no" from you stop a build and its merge? | 2026-12-29 |
| [Q-566](#q-566--image-lag) | you: terminal | Install the release that carries the launcher's fixed memory review and the three builds you approved today? | 2026-12-29 |
<!-- index:end -->

## Open

### Q-571 · merge-gate-2026-12-29-later-no-stops-build-7e5e4475a226
**Needs:** you: judgment · **Opened:** 2026-12-29 · **Status:** OPEN

Merge the build that makes a later "no" from you stop a build and its merge?

**If you say no:** nothing merges. The cycle's instructions still miss some later answers of yours, and only my own check by hand covers that.

**Open points:** no script enforces the new rule ([3]): the merge and start commands still accept a build whose go you took back, so it rests on the cycle following its instructions; a script check is on the roadmap as its own piece of work. No reviewer read the last fixes ([3]): e07051ef, 39 lines added and 34 removed in the instructions and their test, much of it the same text with new line breaks; the tests and an automated check passed on them. One choice the reviewers disagreed on ([3]): if you say "don't merge" and later put the build on hold, the finished work stays unmerged until you say [1]. You are asked because the change edits gate code (`skills/dev-cycle/SKILL.md`).

You approved this build in Q-554. What it changes:

- **Every start and every merge looks at your answers first.** Today a finished build that merges by itself does so before your answers are read, and a second run starts without a look.
- **A no counts wherever you put it:** in the questions file, in an answers file on main, or said in session, in words too ("stop that one"). It is written down, so the next session sees it.
- **To stop a build that is already running, say it in session.** A new answer in a file alone stops the next run and the merge, not the run under way, and the cycle tells you so.
- **A file the script can't read holds back starts, but not merges,** so one typo can't stop everything.

It takes effect at your next image install. The priority levels (Q-570) build on this rule, so they wait for this merge. After it, two sentences in `docs/dev-cycle.md` need changing, which no build may do; you get them as one paste.

**How it was reviewed:** the rubric `docs/reviews/code-review-rubric-2026-12-29-later-no-stops-build.md` has 1 red and 18 amber rows, none open; fact-check runs per pass in it: 1, 1, 1 (the loop's own count, not checked), a text-only review.

**What an attacker would want here:** little. The rule reads your own answers on main and what you say in session; no text from a stranger decides it. At worst, text posing as your "no" holds a build back.

**Paths that a build may not merge by itself:** `skills/dev-cycle/SKILL.md` is gate code and an instruction file that later sessions follow, and `docs/failure-patterns.md` (one new entry, FP-228, for this fault) is a record later builds read as true.

- **Read:** the change to the cycle's instructions, `git diff main...fix/later-no-stops-build -- skills`; the paragraph "The go check" is the rule. The cases one by one: `git show fix/later-no-stops-build:docs/working/research-2026-12-29-later-no-stops-build.md`

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] merge** (recommended) | The cycle merges it in its next iteration | This answer, and an image install when you next do one | A build is held that you wanted; you say [1] again, or the merge is reverted in one step |
| **[2] drop** | The branch is not merged and the brief closes | None | A no given late can be missed, and the build's 6.09M weighted tokens are lost |
| **[3] changes needed** | The build runs again. A bare [3] asks for a script that enforces the rule, a review of the last fixes, and a hold that releases a "don't merge"; or say what you want instead | The tokens of another run, and a second merge question | Tokens go on a slip that has not happened yet |

- **Blocks:** the roadmap's In flight item "a later "no" stops a build and its merge", and the start of the priority levels.
- **Interim:** nothing is merged. I check your answers by hand before each start and each merge.
- **If the answer differs:** nothing has to be redone.

The exact commit you would approve: 7e5e4475a226f12afc6cfdf62018e423df4cebb5

What the merge gate printed (each `path` line is a file the branch adds, `A`, or changes, `M`):

> ok docs/working/briefs/2026-12-29-later-no-stops-build.md 7e5e4475a226f12afc6cfdf62018e423df4cebb5 61ecc63712c2645feef3780399f8f90340e5a651
> path docs/working/briefs/2026-12-29-later-no-stops-build.md M docs/failure-patterns.md
> path docs/working/briefs/2026-12-29-later-no-stops-build.md A docs/reviews/api-consistency-review-2026-12-29-later-no-stops-build.md
> path docs/working/briefs/2026-12-29-later-no-stops-build.md A docs/reviews/code-fact-check-report-2026-12-29-later-no-stops-build.md
> path docs/working/briefs/2026-12-29-later-no-stops-build.md A docs/reviews/code-review-rubric-2026-12-29-later-no-stops-build.md
> path docs/working/briefs/2026-12-29-later-no-stops-build.md M docs/reviews/override-log.md
> path docs/working/briefs/2026-12-29-later-no-stops-build.md A docs/reviews/security-review-2026-12-29-later-no-stops-build.md
> path docs/working/briefs/2026-12-29-later-no-stops-build.md M docs/working/briefs/2026-12-29-later-no-stops-build.md
> path docs/working/briefs/2026-12-29-later-no-stops-build.md A docs/working/research-2026-12-29-later-no-stops-build.md
> path docs/working/briefs/2026-12-29-later-no-stops-build.md M skills/dev-cycle/SKILL.md
> path docs/working/briefs/2026-12-29-later-no-stops-build.md M test/scripts/build-loop-orchestrator.bats
> rubric docs/working/briefs/2026-12-29-later-no-stops-build.md: clean docs/reviews/code-review-rubric-2026-12-29-later-no-stops-build.md: 1 red and 18 amber rows, none open
> rubric docs/working/briefs/2026-12-29-later-no-stops-build.md: fact-check-runs docs/reviews/code-review-rubric-2026-12-29-later-no-stops-build.md: 1, 1, 1 (the loop's own count, not checked)

What the build said when it finished, in its own words. "Acceptance criterion 8" is the brief's demand that each new test fail on the old text; the "sandboxed test runner" would run the tests with the network cut off; `docs/dev-cycle.md` is this repo's settings file for the cycle:

> When the owner changes a go to a no, the cycle now starts no later run of that build
> and does not merge its finished branch. The rule is one paragraph, "The go check", in
> step 7 (Collect) of skills/dev-cycle/SKILL.md; the merge and dispatch steps point to it.
>
> Review: three passes, the most a text-only branch gets. One red finding, fixed after the
> first pass. The last pass found no red; its fixes (commit e07051ef) were tested, but no
> review pass read them. Two known issues ship:
> - No script enforces the check. The merge and dispatch commands of scripts/build-loop.sh
>   still accept an open brief whose go was taken back, so the rule rests on the cycle
>   following the text. The gate scripts were out of this brief's scope.
> - The message of commit 93f6ef30 miscounts its findings. The review rubric has it right.
>
> One judgment call: if the owner says "don't merge" and later answers [3] (hold) on the
> go question, the finished branch stays held until a [1]. The two reviewers disagreed.
>
> For the cycle to do, both written out under "For the dev cycle" in
> docs/working/research-2026-12-29-later-no-stops-build.md:
> - make the two wording edits to docs/dev-cycle.md;
> - file the follow-up: have the merge and dispatch commands refuse a brief whose go
>   question was answered no.
>
> Acceptance criterion 8 (each new test sentence fails on the old skill text) has one
> exception: "no later run starts and its branch does not merge" already stood in the old
> text, untested. It is pinned now, and removing it fails the test.
>
> Tests: the sandboxed test runner has no way to confine tests here ("confine-tests: NO
> CONFINEMENT PRIMITIVE AVAILABLE"), so the plain runner and the network lint were used.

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

**Size:** large: it changes the merge check and the dev cycle's instructions. Finished large builds used 6.09M, 6.44M and 9.83M weighted tokens, and all finished builds 1.82M to 12.32M (figures for comparing builds, not your plan's usage).

- **Read:** the brief, `docs/working/briefs/2026-12-29-priority-levels.md`, "Starting shape".

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] go** (recommended) | The build starts once the later-"no" build has merged, since it uses that build's rule. It comes to you for approval before it merges, and works from the next image install | The tokens of one large build, and one approval | You keep the questions until it merges, and one revert brings them back |
| **[2] drop** | One question per brief, as now | A read for each build | You go on answering questions that so far all ended in go |
| **[3] hold** | Worth doing, but not now. A later [1] in session starts it | None now | As [2], until you say go |

- **Blocks:** the roadmap's In flight item "sort ideas into priority levels".
- **Interim:** each brief still gets its own question.
- **If the answer differs:** nothing has to be redone.

### Q-566 · image-lag
**Needs:** you: terminal · **Opened:** 2026-12-29 · **Status:** OPEN

Install the release that carries the launcher's fixed memory review and the three builds you approved today?

**If you say no:** nothing breaks. The image keeps the old launcher and the old copies of the three changes, so a large change to saved memory can still pass the launcher's review without you seeing all of it.

**A good moment to install.** Almost: no build is running, and the second fix to the launcher's memory review has merged. The full check has not run on it yet; the next cycle runs it and writes the result here, so wait for that. The build that makes a later "no" stop a build waits for your answer in Q-571: if you approve it first, one install carries that too.

- C (the image): `e14b31f89d6d2b4da56ea9ae1efcf8e0cf2a06b2`; M (main): `74f722d0fbf3ff5442d497e9d7b5bc3c9194bc7d`
- **Not fully checked yet:** the full check (every test and lint in the repo) last passed on `27ca0bf5`: 3,099 tests, no failure. The first two merges below came after it. It is running now on `74f722d0`, the state this entry installs, and today's cycle record will give the result. It cannot build the image, so the install is the first test of that.
- **Merged without your review:**
  - `133abcee Merge branch 'fix/memory-review-hidden-text' (build-loop self-merge)`: the launcher's memory review shows text that a session tried to hide, keeps exactly what it showed, and moves notes over 500,000 bytes, or over 5,000 files and folders, aside unread. It changes the same program on your host as `9eefdc89` below. It has not been run live. What it does not stop: a program left running in the sandbox could swap a folder for a link while the notes are read, so that a file of yours from the host shows up in the review. If a review ever shows text you know from your own files, answer `d`.
  - `1e21e012 Merge branch 'research/fact-check-replicates-yield' (build-loop self-merge)`: a count of what repeated fact-checks find. Documents only.
  - `9eefdc89 Merge branch 'fix/memory-review-large-diff' (build-loop self-merge)`: when a session ends, the launcher shows what changed in its saved memory and asks whether to keep it. A large change is now shown whole, and a discard empties the folder in place, so a container that is still running loses the text too. With `133abcee`, the only change here to a program that runs on your host.
  - `92a5c462 Merge branch 'test/no-early-exit-pipes' (build-loop self-merge)`: a test that failed at random no longer does. Tests and records only.
  - `1bbcbbea Merge branch 'test/restamp-reports-no-workflow-arm' (build-loop self-merge)`: new stamps on saved test reports, and one test. Nothing that a session loads.
  - `629e70c1 Merge branch 'review/post-hoc-2026-12-28-merges' (build-loop self-merge)`: the review of your four merges of 2026-12-28 and 29. Documents only.
- **What changes for you:**
  - `133abcee`: `guides/cc-isolated-usage.md` has a section, "The memory review", on what each answer does and what to do when a review is cut or refused.
  - `bd4242ec` (Q-565 [1]): asking for the next question number can no longer run a command hidden in a heading, and the weekly count shows your "start this build?" questions in a row of their own.
  - `faf93c5c` (Q-562 [1]): the token figures in those questions cover every run of a build, and builds that end after their session closed are counted.
  - `0dcb7a3d` (Q-561 [1]): a review log saved as a `.md` file no longer turns the smaller review for text-only changes into a full one.
- Routine: 54 other landings: cycle records, your answers, and your own edits (four build slots at `9085fabc`, the direction notes at `113b0d3c`).
- Full list: `git -c log.showSignature=false log --first-parent --format='%h %s' e14b31f89d6d..74f722d0fbf3ff5442d497e9d7b5bc3c9194bc7d`
- Paths changed outside `docs/`: `devcontainer-config/cc-isolated.sh`, `guides/cc-isolated-usage.md`, `scripts/loop-spend.py`, `scripts/questions.sh`, `skills/code-review/SKILL.md`, `skills/dev-cycle/SKILL.md`, `workflows/review-fix-loop.md`; under `test/`: 181 paths; under `docs/`: 100 paths.

**Also at this release:** these are the watches' own asks, not checked as the paste is.
- Ask: this release changes `devcontainer-config/`, so it does re-bless (the installer records the sandbox's settings as reviewed). Right after the install and before anything else, send back three lines: the bless output's `Verified live:` and `Next:` lines, and the `Blessed config` line of `cc-isolated --list`. To catch the first two, add ` 2>&1 | tee "$TMPDIR/install.log"` after the paste's closing quote, then run `grep -E 'Verified live:|^Next:' "$TMPDIR/install.log"` and `cc-isolated --list 2>&1 | grep -i 'blessed config'` (for watch Q-167, which waits to read the hints a fresh bless prints)
- Ask: after the install, in a repository whose saved memory you do not mind testing on: start `cc-isolated`, type `! echo test > /claude-memory/zz-test.md` in the session, exit, and answer `d` (discard) when the launcher shows the change. Start `cc-isolated` again and type `! ls /claude-memory; echo test > /claude-memory/zz-two.md`, then exit. Say whether `zz-test.md` was gone from the list with your other memory files still there, and whether the launcher then showed `zz-two.md` as a change (answer `d` again). (for watch Q-564, which waits to see that a discard in the launcher's memory review also clears what a running container sees)

```
sh -c 'n=0; if cd "/home/magfrump/claude-workflows"; then n=1; fi; if h="$(git rev-parse HEAD)" && test "$h" = "$(git rev-parse refs/heads/main)"; then n=$((n+1)); else echo "release refused: this checkout is not at the tip of main"; fi; for p in scripts/build-loop.sh scripts/cc-mod-check.sh scripts/d6.sh scripts/dev-cycle.sh scripts/questions.sh scripts/lib/ skills/dev-cycle/ devcontainer-config/cc-exit-scan.sh devcontainer-config/cc-gitdir.sh devcontainer-config/install.sh; do if g="$(git rev-parse "HEAD:$p")" && test "$g" = "$(git rev-parse "74f722d0fbf3ff5442d497e9d7b5bc3c9194bc7d:$p")"; then n=$((n+1)); else echo "release refused: $p changed after 74f722d0fbf3ff5442d497e9d7b5bc3c9194bc7d: run the dev cycle for a new paste"; fi; done; case "$n" in 12) ./devcontainer-config/install.sh;; *) echo "release refused: $n of 12 checks passed"; false;; esac'
```

Run it on the host, then start a new sandbox. Interim: the image's gate runs.

