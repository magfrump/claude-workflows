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
| [Q-572](#q-572--settings-file-later-no-wording) | you: judgment | May I add two sentences to your dev-cycle settings file, so that it says how to take back a go? | 2026-12-29 |
| [Q-573](#q-573--merge-gate-2026-12-29-priority-levels-0cb474f9a08a) | you: judgment | Merge the build that lets you sort ideas into priority levels, where the top level is your go to build? | 2026-12-29 |
| [Q-566](#q-566--image-lag) | you: terminal | Install the release that carries the launcher's fixed memory review and the four builds you approved today? | 2026-12-29 |
<!-- index:end -->

## Open

### Q-573 · merge-gate-2026-12-29-priority-levels-0cb474f9a08a
**Needs:** you: judgment · **Opened:** 2026-12-29 · **Status:** OPEN

Merge the build that lets you sort ideas into priority levels, where the top level is your go to build?

**If you say no:** nothing merges. You keep getting one "start this build?" question for each piece of work.

**Open points:** no reviewer read the last fixes ([3]): 273b82f3 (42 lines added, 30 removed, in the scripts, the instructions and the tests), 836215b6 (1 line changed) and 6f4b65d5 (4 lines changed); the full test suite passed on all of them. Taking a go back stops a new start by script, but stops the merge of finished work only through the cycle's written instructions ([3]). If a piece of work has both an old go question on hold and a line in level 1, only the instructions hold it back, not the start script ([3]). The brief asked the final message to show every unsorted item; past 20 it shows those suggested for level 1, up to 20 new ones, a count and the file's path, because all 109 would fill several screens each time ([3]). The script that reads the list was tested with one of the two common versions of the tool it uses, awk ([3]). The build is 406 changed lines of code, a little over the 400 at which its brief asked for a split ([3]). Settled by you: one go for a whole level replaces the question per brief (Q-570 [1], docs/working/questions-archive.md:20646). You are asked because the change edits gate code (`scripts/build-loop.sh`, `scripts/dev-cycle.sh`, `scripts/lib/dev-cycle-read.sh`, `skills/dev-cycle/SKILL.md`).

How it works for you:

- **One file, five headings.** `docs/working/priorities.md` holds one line per idea: what it changes for you, its size, and the level the cycle suggests. The headings are "1, build", "2, next", "3, later", "Dropped" and "New, not sorted".
- **You sort, many at a time.** Move lines in an editor and commit, or say it in session: "move A and B to 1".
- **Level 1 is your go.** The cycle works down it in order and asks nothing more before building. Merges ask you as they do now.
- **Only you can put something in level 1.** The scripts refuse a cycle's change that does it without your words, and any build that touches the file.
- **To take a go back,** move the line out of level 1. To stop a build that is already running, say so in session.
- **If a piece of work grows** clearly beyond what its line said, it goes back to "New, not sorted" and waits for you.
- **A typo is safe.** If the file cannot be read, nothing starts, and you are told which line to fix.

What happens after a [1]: I merge it, it takes effect at your next image install, and the first pass after that creates the file with about 109 ideas from the roadmap, all under "New, not sorted". Nothing from the list is built until you move something to level 1. You can read the ideas now, in the build's research doc below.

**How it was reviewed:** the rubric `docs/reviews/code-review-rubric-2026-12-29-priority-levels.md` has 3 red and 20 amber rows, none open; fact-check runs per pass in it: 1, 1, 3 (the loop's own count, not checked).

**What an attacker would want here:** a stranger's text, copied into an idea's line, that you then move to level 1 without noticing. Nothing under any other heading is built, and each line put in level 1 in session is quoted back to you whole.

**Paths that a build may not merge by itself:** the three scripts are the code that decides what may start and merge, and `skills/dev-cycle/SKILL.md` is that too, as well as instructions that later sessions follow.

- **Read:** the list of ideas and the comparison of designs, `git show feat/priority-levels:docs/working/research-2026-12-29-priority-levels.md` (the sections "The first list" and "Design"). The change to the instructions: `git diff main...feat/priority-levels -- skills`

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] merge** (recommended) | The cycle merges it in its next iteration | This answer, an image install when you next do one, and later a sort of the list, a few lines or all of it | One revert brings the questions back; the list file stays until it is deleted |
| **[2] drop** | The branch is not merged and the brief closes | None | You go on answering one question per build, and the build's 13.13M weighted tokens are lost |
| **[3] changes needed** | The build runs again. A bare [3] asks for a review of the last fixes, scripts that also stop the merge and read an older hold, every unsorted item in the final message, a test with the other awk, and a split in two; or say what you want instead | The tokens of another run, and a second merge question | Tokens go on gaps that have not caused a problem yet |

- **Blocks:** the roadmap's In flight item "Priority levels", and two pieces of work that change the same files: "a script refuses to start or merge a build whose go was taken back" and unit 2 of the split of the dev-cycle skill.
- **Interim:** nothing is merged, and each new piece of work still gets its own go question.
- **If the answer differs:** nothing has to be redone.

The exact commit you would approve: 0cb474f9a08a70e369dafe10f139c3017e301d48

What the merge gate printed (each `path` line is a file the branch adds, `A`, or changes, `M`):

> ok docs/working/briefs/2026-12-29-priority-levels.md 0cb474f9a08a70e369dafe10f139c3017e301d48 944dc4095ca7ef9a85bd9652d5f94946fec75e9b
> path docs/working/briefs/2026-12-29-priority-levels.md A docs/reviews/api-consistency-review-2026-12-29-priority-levels.md
> path docs/working/briefs/2026-12-29-priority-levels.md A docs/reviews/architecture-review-2026-12-29-priority-levels.md
> path docs/working/briefs/2026-12-29-priority-levels.md A docs/reviews/code-fact-check-report-2026-12-29-priority-levels.md
> path docs/working/briefs/2026-12-29-priority-levels.md A docs/reviews/code-fact-check-report-r1-2026-12-29-priority-levels.md
> path docs/working/briefs/2026-12-29-priority-levels.md A docs/reviews/code-fact-check-report-r2-2026-12-29-priority-levels.md
> path docs/working/briefs/2026-12-29-priority-levels.md A docs/reviews/code-fact-check-report-r3-2026-12-29-priority-levels.md
> path docs/working/briefs/2026-12-29-priority-levels.md A docs/reviews/code-fact-check-submitted-claims-2026-12-29-priority-levels.md
> path docs/working/briefs/2026-12-29-priority-levels.md A docs/reviews/code-review-rubric-2026-12-29-priority-levels.md
> path docs/working/briefs/2026-12-29-priority-levels.md M docs/reviews/override-log.md
> path docs/working/briefs/2026-12-29-priority-levels.md A docs/reviews/performance-review-2026-12-29-priority-levels.md
> path docs/working/briefs/2026-12-29-priority-levels.md A docs/reviews/security-review-2026-12-29-priority-levels.md
> path docs/working/briefs/2026-12-29-priority-levels.md A docs/reviews/tech-debt-triage-2026-12-29-priority-levels.md
> path docs/working/briefs/2026-12-29-priority-levels.md M docs/working/briefs/2026-12-29-priority-levels.md
> path docs/working/briefs/2026-12-29-priority-levels.md A docs/working/plan-2026-12-29-priority-levels.md
> path docs/working/briefs/2026-12-29-priority-levels.md A docs/working/research-2026-12-29-priority-levels.md
> path docs/working/briefs/2026-12-29-priority-levels.md M guides/owner-questions.md
> path docs/working/briefs/2026-12-29-priority-levels.md M guides/parallel-sessions.md
> path docs/working/briefs/2026-12-29-priority-levels.md M scripts/build-loop.sh
> path docs/working/briefs/2026-12-29-priority-levels.md M scripts/dev-cycle.sh
> path docs/working/briefs/2026-12-29-priority-levels.md M scripts/lib/dev-cycle-read.sh
> path docs/working/briefs/2026-12-29-priority-levels.md M skills/dev-cycle/SKILL.md
> path docs/working/briefs/2026-12-29-priority-levels.md A test/scripts/priority-levels.bats
> rubric docs/working/briefs/2026-12-29-priority-levels.md: clean docs/reviews/code-review-rubric-2026-12-29-priority-levels.md: 3 red and 20 amber rows, none open
> rubric docs/working/briefs/2026-12-29-priority-levels.md: fact-check-runs docs/reviews/code-review-rubric-2026-12-29-priority-levels.md: 1, 1, 3 (the loop's own count, not checked)

What the build itself wrote when it finished. "The cycle" in it is me; "the later-no" is Q-571, the rule that a later "no" of yours stops a build; its row numbers are lines of the rubric above.

> What it does. The owner sorts ideas and briefs in one file, docs/working/priorities.md, under five headings. A line under "1, build" is their go to build it, so no question per brief is filed any
> more. The scripts read the file (dev-cycle.sh --check-level), refuse a cycle commit that sorts it on the owner's behalf unless they said so in session (build-loop.sh --cycle-diff and --land-cycle,
> with --sorted LEVEL:TITLE), refuse a build branch that changes it, and do not start a brief that is outside level 1. A malformed list starts nothing and names the line. A repo without the file works
> as before.
>
> How it was reviewed. Review ended on its last allowed pass, iteration 3, with one, one and three fact-check runs. 3 Must Fix and 20 Must Address findings are fixed. No pass read the fixes to 0 Must
> Fix, 5 Must Address and 6 Consider findings of the last pass (rows A16 to A20 and C16 to C21 of docs/reviews/code-review-rubric-2026-12-29-priority-levels.md). Three of those change behaviour and have
> tests: a brief can no longer be taken off its line, even under New; a brief that is not listed does not start while the list names a brief that is not there; an example inside a code fence is no
> longer read as a go. After them came one array rename for shellcheck.
>
> Tests. The full suite passed on the commit before the last one, which changed only wording in the rubric: 3120 passed, 0 failed.
>
> Size. 406 changed code lines. It started under the brief's line of about 400 and passed it through review fixes, so it was not split.
>
> Known limits.
> - The scripts stop a start when a go is taken back, but not a merge. The merge half stands only in the skill's text and stays on the roadmap ("a script refuses to start or merge a build whose go was
>   taken back").
> - --start does not read an older go question itself. A level 1 brief whose own question is on hold is stopped by the skill's check, not by the script.
> - With more than 20 unsorted lines, the final message shows those suggested for level 1 and up to 20 new ones, then a count and the file's path. The brief asked for the unsorted items; all 109 would
>   be over 20 KB each time.
> - Self-eval of the changed skill was not run. Only mawk is installed, so the reader is untested on gawk.
>
> No question for the owner came out of the design: one plain file won clearly over the other three ways compared.
>
> For the cycle, all in docs/working/research-2026-12-29-priority-levels.md.
> - Create docs/working/priorities.md from "The first list" (109 items, all under New) in the first iteration that runs a gate holding this change. Update it from the roadmap first.
> - File the watch for the measure: owner messages per build, and goes taken back, over the ten builds after the list exists.
> - "For the owner" holds the sentence for docs/dev-cycle.md, a file only the owner changes. It touches the same bullet as Q-572, the open question on two sentences for that file.
>
> Confidence: high
> Notes: a brief that already has a go question keeps that question as its go, even if the owner also lists it under level 1.
>
> Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>
> Claude-Session: https://claude.ai/code/session_01LnnDaHz1eGvE5rabdvjbce

### Q-572 · settings-file-later-no-wording
**Needs:** you: judgment · **Opened:** 2026-12-29 · **Status:** OPEN

May I add two sentences to your dev-cycle settings file, so that it says how to take back a go?

**If you say no:** nothing breaks. `docs/dev-cycle.md` keeps saying less than the dev cycle now does: it does not say that a "no" written only in a file leaves a running build going.

You are asked because `docs/dev-cycle.md` is yours, and no build or cycle may change it. The rule itself is the one you approved in Q-571 (a later "no" stops a build and its merge).

- **First change,** in the **Slots** paragraph. Now: "and `[3] hold` sets it aside for the next work until you answer `[1]`." Then: "and `[3] hold` sets it aside for the next work until you answer `[1]` in session. To change an answer you already gave, say the new one in session, and change any answers-file line that still says the old one: a new number in a file alone does not stop a loop that is running."
- **Second change,** right after it: "If a loop turns up a substantial surprise, you are asked again (`reapprove-N-STEM`), or get a merge entry when the work is finished." A substantial surprise is a build that would give you something else than you approved, or much more work.

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] add both** (recommended) | Answer in session, and I commit exactly these sentences for you | This answer | One revert takes them out |
| **[2] leave the file** | The rule stands in the dev cycle's instructions only | None | You look up how to stop a build in your settings file and do not find it |

If you merge the priority levels (Q-573), they replace most go questions, and I then bring you new wording for this same paragraph. These sentences stay true until then, and for any build that already has a go question.

- **Read:** `docs/dev-cycle.md`, the paragraph "Slots".
- **Blocks:** nothing.
- **Interim:** the file stays as it is.
- **If the answer differs:** nothing has to be redone.

### Q-566 · image-lag
**Needs:** you: terminal · **Opened:** 2026-12-29 · **Status:** OPEN

Install the release that carries the launcher's fixed memory review and the four builds you approved today?

**If you say no:** nothing breaks. The image keeps the old launcher and the old copies of the four changes, so a large change to saved memory can still pass the launcher's review without you seeing all of it.

**A good moment to install.** After your answer to Q-573 (merge the priority levels?). If you merge that, wait for the pass that merges it: this entry is then written again, and one install covers both. If you do not, install any time: no build is running. Nothing here is urgent.

- C (the image): `e14b31f89d6d2b4da56ea9ae1efcf8e0cf2a06b2`; M (main): `75a0337c94e75bbe2c6321a2488ebcf50f53d64b`
- **Fully checked:** the full check (every test and lint in the repo) passed on `c6dbf7bd`: 3,113 tests, no failure. Only cycle records have landed since, up to the state this entry installs. It cannot build the image, so the install is the first test of that.
- **Merged without your review:**
  - `133abcee Merge branch 'fix/memory-review-hidden-text' (build-loop self-merge)`: the launcher's memory review shows text that a session tried to hide, keeps exactly what it showed, and moves notes over 500,000 bytes, or over 5,000 files and folders, aside unread. It changes the same program on your host as `9eefdc89` below. It has not been run live. What it does not stop: a program left running in the sandbox could swap a folder for a link while the notes are read, so that a file of yours from the host shows up in the review. If a review ever shows text you know from your own files, answer `d`.
  - `1e21e012 Merge branch 'research/fact-check-replicates-yield' (build-loop self-merge)`: a count of what repeated fact-checks find. Documents only.
  - `9eefdc89 Merge branch 'fix/memory-review-large-diff' (build-loop self-merge)`: when a session ends, the launcher shows what changed in its saved memory and asks whether to keep it. A large change is now shown whole, and a discard empties the folder in place, so a container that is still running loses the text too. With `133abcee`, the only change here to a program that runs on your host.
  - `92a5c462 Merge branch 'test/no-early-exit-pipes' (build-loop self-merge)`: a test that failed at random no longer does. Tests and records only.
  - `1bbcbbea Merge branch 'test/restamp-reports-no-workflow-arm' (build-loop self-merge)`: new stamps on saved test reports, and one test. Nothing that a session loads.
  - `629e70c1 Merge branch 'review/post-hoc-2026-12-28-merges' (build-loop self-merge)`: the review of your four merges of 2026-12-28 and 29. Documents only.
- **What changes for you:**
  - `d5579a6d` (Q-571 [1]): your answers are read before every build start and every merge, so a later "no" stops both, wherever you give it. To stop a build that is already running, say it in session.
  - `133abcee`: `guides/cc-isolated-usage.md` has a section, "The memory review", on what each answer does and what to do when a review is cut or refused.
  - `bd4242ec` (Q-565 [1]): asking for the next question number can no longer run a command hidden in a heading, and the weekly count shows your "start this build?" questions in a row of their own.
  - `faf93c5c` (Q-562 [1]): the token figures in those questions cover every run of a build, and builds that end after their session closed are counted.
  - `0dcb7a3d` (Q-561 [1]): a review log saved as a `.md` file no longer turns the smaller review for text-only changes into a full one.
- Routine: 62 other landings: cycle records, your answers, and your own edits (four build slots at `9085fabc`, the direction notes at `113b0d3c`).
- Full list: `git -c log.showSignature=false log --first-parent --format='%h %s' e14b31f89d6d..75a0337c94e75bbe2c6321a2488ebcf50f53d64b`
- Paths changed outside `docs/`: `devcontainer-config/cc-isolated.sh`, `guides/cc-isolated-usage.md`, `scripts/loop-spend.py`, `scripts/questions.sh`, `skills/code-review/SKILL.md`, `skills/dev-cycle/SKILL.md`, `workflows/review-fix-loop.md`; under `test/`: 181 paths; under `docs/`: 105 paths.

**Also at this release:** these are the watches' own asks, not checked as the paste is.
- Ask: this release changes `devcontainer-config/`, so it does re-bless (the installer records the sandbox's settings as reviewed). Right after the install and before anything else, send back three lines: the bless output's `Verified live:` and `Next:` lines, and the `Blessed config` line of `cc-isolated --list`. To catch the first two, add ` 2>&1 | tee "$TMPDIR/install.log"` after the paste's closing quote, then run `grep -E 'Verified live:|^Next:' "$TMPDIR/install.log"` and `cc-isolated --list 2>&1 | grep -i 'blessed config'` (for watch Q-167, which waits to read the hints a fresh bless prints)
- Ask: after the install, in a repository whose saved memory you do not mind testing on: start `cc-isolated`, type `! echo test > /claude-memory/zz-test.md` in the session, exit, and answer `d` (discard) when the launcher shows the change. Start `cc-isolated` again and type `! ls /claude-memory; echo test > /claude-memory/zz-two.md`, then exit. Say whether `zz-test.md` was gone from the list with your other memory files still there, and whether the launcher then showed `zz-two.md` as a change (answer `d` again). (for watch Q-564, which waits to see that a discard in the launcher's memory review also clears what a running container sees)

```
sh -c 'n=0; if cd "/home/magfrump/claude-workflows"; then n=1; fi; if h="$(git rev-parse HEAD)" && test "$h" = "$(git rev-parse refs/heads/main)"; then n=$((n+1)); else echo "release refused: this checkout is not at the tip of main"; fi; for p in scripts/build-loop.sh scripts/cc-mod-check.sh scripts/d6.sh scripts/dev-cycle.sh scripts/questions.sh scripts/lib/ skills/dev-cycle/ devcontainer-config/cc-exit-scan.sh devcontainer-config/cc-gitdir.sh devcontainer-config/install.sh; do if g="$(git rev-parse "HEAD:$p")" && test "$g" = "$(git rev-parse "75a0337c94e75bbe2c6321a2488ebcf50f53d64b:$p")"; then n=$((n+1)); else echo "release refused: $p changed after 75a0337c94e75bbe2c6321a2488ebcf50f53d64b: run the dev cycle for a new paste"; fi; done; case "$n" in 12) ./devcontainer-config/install.sh;; *) echo "release refused: $n of 12 checks passed"; false;; esac'
```

Run it on the host, then start a new sandbox. Interim: the image's gate runs.

