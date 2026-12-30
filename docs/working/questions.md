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
| [Q-572](#q-572--settings-file-later-no-wording) | you: judgment | May I update one paragraph of your dev-cycle settings file, so that it describes the priority levels and ho... | 2026-12-29 |
| [Q-576](#q-576--merge-gate-2026-12-29-dev-cycle-skill-references-d309546991dd) | you: judgment | Merge the build that moves two rarely used parts of the dev cycle's instructions into files of their own, n... | 2026-12-30 |
| [Q-566](#q-566--image-lag) | you: terminal | Install the release that carries the launcher's fixed memory review and the five builds you approved on 202... | 2026-12-29 |
<!-- index:end -->

## Open

### Q-576 · merge-gate-2026-12-29-dev-cycle-skill-references-d309546991dd
**Needs:** you: judgment · **Opened:** 2026-12-30 · **Status:** OPEN

Merge the build that moves two rarely used parts of the dev cycle's instructions into files of their own, now that it saves much less than I told you?

**If you say no:** nothing merges, and the instructions stay in one file. What the build cost is spent either way.

**Open points:** the saving is far below what I gave you when you said go ([2]): about 0.7% of a pass, not 6%, because I took the design's share of the instruction text's cost for a share of the whole pass. At that rate the 13.42M weighted tokens the build used come back in about 200 days (about 150 once your priority list replaces the "start this build?" questions), not 40 to 50; these are model figures, not measurements. The build is 526 changed lines outside `docs/`, over the 400 at which a unit should be split, and only you can waive that ([1] does, a bare [3] asks for the split); 232 of them are the moved text. The larger moved file is still opened mostly to learn that it is not needed; fixing that would save more, but means rewording rules, which the brief ruled out ([3]). A new size warning in the health check will probably fire about three days after the merge, and the present plan has no approved way to clear it ([3]). You are asked because the change edits gate code (`skills/dev-cycle/`).

**What I checked myself:** both moved parts are in the old text word for word, and the only new text is the two pointers and two short rules (a file that cannot be read stops the pass; the files are read again after a summary).

**What speaks for it anyway:** the instructions get 7.7% shorter, and the tests can now follow text that moves, which the better cut would need. **What speaks against it:** each pointer is a new chance to skip a rule. If the git-state one is skipped, its line forbids the risky acts; if the reader-test one is skipped, a question may reach you less well tested.

**How it was reviewed:** the rubric `docs/reviews/code-review-rubric-2026-12-29-dev-cycle-skill-references.md` has 0 red and 21 amber rows, none open; fact-check runs per pass in it: 1, 3, 3 (the loop's own count, not checked).

**What an attacker would want here:** a stranger's text steering what the dev cycle reads as its rules. Both pointers name files in the root-owned image, never a copy in the repository.

**Paths that a build may not merge by itself:** `skills/dev-cycle/SKILL.md` and the two files in `skills/dev-cycle/references/` are the instructions that decide what may start and merge.

- **Read:** the figures, `git show refactor/dev-cycle-skill-references:docs/working/research-2026-12-29-dev-cycle-skill-references.md` (the section "Result").

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] merge** (recommended, narrowly) | The cycle merges it next, 526 lines and all, and it works from the install after that | This answer | One revert and one install put the text back in one file |
| **[2] drop** | One file, as now; the branch is not merged | None | A small saving is lost, and a later, better split starts over |
| **[3] changes needed** | The build runs again. A bare [3] asks for a split under 400 lines, for the "is this needed?" test to stay in the main file, and for a size warning that can be cleared; or say what you want instead | The tokens of another run, and a second merge question | Tokens go on a saving that stays small |

- **Blocks:** the roadmap's In flight item "The dev-cycle skill, unit 2 of its split".
- **Interim:** nothing is merged.
- **If the answer differs:** nothing has to be redone.

The exact commit you would approve: d309546991ddd9c08cf1c82fb7e781f97a6d2c66

What the merge gate printed (each `path` line is a file the branch adds, `A`, or changes, `M`):

> ok docs/working/briefs/2026-12-29-dev-cycle-skill-references.md d309546991ddd9c08cf1c82fb7e781f97a6d2c66 5a6610cf027f03cc77ed2a1fd981abbd3042fb0d
> path docs/working/briefs/2026-12-29-dev-cycle-skill-references.md A docs/reviews/api-consistency-review-2026-12-29-dev-cycle-skill-references.md
> path docs/working/briefs/2026-12-29-dev-cycle-skill-references.md A docs/reviews/code-fact-check-report-2026-12-29-dev-cycle-skill-references.md
> path docs/working/briefs/2026-12-29-dev-cycle-skill-references.md A docs/reviews/code-fact-check-report-r1-2026-12-29-dev-cycle-skill-references.md
> path docs/working/briefs/2026-12-29-dev-cycle-skill-references.md A docs/reviews/code-fact-check-report-r2-2026-12-29-dev-cycle-skill-references.md
> path docs/working/briefs/2026-12-29-dev-cycle-skill-references.md A docs/reviews/code-fact-check-report-r3-2026-12-29-dev-cycle-skill-references.md
> path docs/working/briefs/2026-12-29-dev-cycle-skill-references.md A docs/reviews/code-fact-check-submitted-claims-2026-12-29-dev-cycle-skill-references.md
> path docs/working/briefs/2026-12-29-dev-cycle-skill-references.md A docs/reviews/code-review-rubric-2026-12-29-dev-cycle-skill-references.md
> path docs/working/briefs/2026-12-29-dev-cycle-skill-references.md A docs/reviews/performance-review-2026-12-29-dev-cycle-skill-references.md
> path docs/working/briefs/2026-12-29-dev-cycle-skill-references.md A docs/reviews/security-review-2026-12-29-dev-cycle-skill-references.md
> path docs/working/briefs/2026-12-29-dev-cycle-skill-references.md A docs/reviews/tech-debt-triage-review-2026-12-29-dev-cycle-skill-references.md
> path docs/working/briefs/2026-12-29-dev-cycle-skill-references.md M docs/working/briefs/2026-12-29-dev-cycle-skill-references.md
> path docs/working/briefs/2026-12-29-dev-cycle-skill-references.md A docs/working/plan-2026-12-29-dev-cycle-skill-references.md
> path docs/working/briefs/2026-12-29-dev-cycle-skill-references.md A docs/working/research-2026-12-29-dev-cycle-skill-references.md
> path docs/working/briefs/2026-12-29-dev-cycle-skill-references.md M scripts/health-check.sh
> path docs/working/briefs/2026-12-29-dev-cycle-skill-references.md M skills/dev-cycle/SKILL.md
> path docs/working/briefs/2026-12-29-dev-cycle-skill-references.md A skills/dev-cycle/references/git-exec-state.md
> path docs/working/briefs/2026-12-29-dev-cycle-skill-references.md A skills/dev-cycle/references/reader-test.md
> path docs/working/briefs/2026-12-29-dev-cycle-skill-references.md A test/lib/dev-cycle-skill.bash
> path docs/working/briefs/2026-12-29-dev-cycle-skill-references.md M test/questions-doc.bats
> path docs/working/briefs/2026-12-29-dev-cycle-skill-references.md M test/scripts/build-loop-free.bats
> path docs/working/briefs/2026-12-29-dev-cycle-skill-references.md M test/scripts/build-loop-health-prep.bats
> path docs/working/briefs/2026-12-29-dev-cycle-skill-references.md M test/scripts/build-loop-orchestrator.bats
> path docs/working/briefs/2026-12-29-dev-cycle-skill-references.md A test/scripts/dev-cycle-references.bats
> path docs/working/briefs/2026-12-29-dev-cycle-skill-references.md M test/scripts/git-exec-state.bats
> path docs/working/briefs/2026-12-29-dev-cycle-skill-references.md M test/scripts/health-check.bats
> path docs/working/briefs/2026-12-29-dev-cycle-skill-references.md M test/scripts/priority-levels.bats
> path docs/working/briefs/2026-12-29-dev-cycle-skill-references.md M test/skills/code-review-factcheck-replication.bats
> rubric docs/working/briefs/2026-12-29-dev-cycle-skill-references.md: clean docs/reviews/code-review-rubric-2026-12-29-dev-cycle-skill-references.md: 0 red and 21 amber rows, none open
> rubric docs/working/briefs/2026-12-29-dev-cycle-skill-references.md: fact-check-runs docs/reviews/code-review-rubric-2026-12-29-dev-cycle-skill-references.md: 1, 3, 3 (the loop's own count, not checked)

What the build said when it finished, in its own words. "The design" is the plan of 2026-12-22 for splitting these instructions; "row A11" is the build's name for the finding that the larger file is opened mostly for nothing; its payback of 60 days assumes a build of 1.88M weighted tokens, and this one used 13.42M:

> Two parts of the dev-cycle skill that few iterations need are now files of
> their own, moved byte for byte: the reader test of step 9, and the part of
> step 0.4 on git state that can run code. One line in each place says when to
> Read the file, by its path in the image, and what not to do without it.
>
> What the owner decides with the merge:
> - Size. The change is 526 lines outside docs/, over the 400 a unit may start
>   its review with (step 1a of workflows/pr-prep.md). 232 are the moved text,
>   which a diff proves unchanged. One brief has one branch, so I did not split
>   it. Only the owner can waive the cap; please ask for it in the merge entry.
> - The saving is small. In the design's cost model it is 2.6 to 2.8% of what
>   the skill's text costs, over the last ten record days. The design said 6%.
>   That is about 0.7% of a whole iteration, since the brief and the roadmap
>   used the wrong base. On 2026-12-29 alone it was about zero.
>   The payback is about 60 days, not the 40 to 50 in the question that asked
>   whether to build this (Q-575). It is about 40 once go questions stop: the
>   entries that ask whether to build a brief.
>   These are model figures. The released change has not been measured.
>
> Tests: scripts/health-check.sh passes on the final tree, exit 0, with the
> whole fast suite. scripts/confine-tests.sh --probe exits 3 here:
> "confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE". So I relied on the test
> runner and the hermeticity lint, which are both clean.
>
> Review: three passes of the code-review skill, the cap, with 1, 3 and 3
> fact-check runs. No red finding in any. The last pass found nothing in the
> skill, the scripts or the tests. Its four findings, all in the research doc,
> are fixed, and no pass read those fixes.
>
> Known issue, accepted with a note (row A11 of the rubric,
> docs/reviews/code-review-rubric-2026-12-29-dev-cycle-skill-references.md):
> the reader-test file is mostly opened only to learn that an entry is not high
> stakes. Keeping that decision in the skill would save about 5 to 6%, but it
> rewords rules, which the brief rules out.
>
> For the dev cycle, in the section of that name in
> docs/working/research-2026-12-29-dev-cycle-skill-references.md:
> - a watch to file at the release: ten iterations that needed a moved file,
>   each having read it, with the commands that count them;
> - two roadmap items: the better cut above, and a check that new tests read
>   the skill through the helper;
> - the new size warning of the health check will fire about three days after
>   the merge, at last week's growth. The brief set its number.
>
> No enforcement file changed. The change is gate code (skills/dev-cycle/), so
> it takes a merge entry of the kind that names the gate.
> To undo it: revert the merge commit, then release the image again.
>
> Confidence: high
> Notes: the git-state line also forbids closing an entry, changing its heading
> and acting on it without the file. The design's sentence did not name these.
>
> Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>
> Claude-Session: https://claude.ai/code/session_01LnnDaHz1eGvE5rabdvjbce

### Q-572 · settings-file-later-no-wording
**Needs:** you: judgment · **Opened:** 2026-12-29 · **Status:** OPEN

May I update one paragraph of your dev-cycle settings file, so that it describes the priority levels and how to take back a go?

**If you say no:** nothing breaks. `docs/dev-cycle.md` goes on describing one "start this build?" question per piece of work, which stops being true once the priority list exists.

You are asked because `docs/dev-cycle.md` is yours, and no build or cycle may change it. The rules themselves are ones you approved: a later "no" stops a build and its merge (Q-571), and the priority levels (Q-573, merged today). This entry asked for two sentences about the first; it now covers both, so that you decide once.

- **Out,** in the **Slots** paragraph: from "No loop starts until you answer its brief's `approve-STEM` entry" to "until you answer `[1]`."
- **In,** in the same place: "No loop starts without your go, since loops spend your quota (Q-493 [1]). Once `docs/working/priorities.md` exists, that go is a line under its `## 1, build` heading: you sort the lines there, or say so in session, and the cycle works down level 1 in order. Only level 1 briefs, and those from before the list, fill the queue. A brief that had an `approve-STEM` question before then keeps it: `[1] go` starts it and `[3] hold` sets it aside. To take a go back, move the line out of level 1, or give the new answer in session. A change in a file alone does not stop a loop that is running: say that in session. If a loop turns up a substantial surprise, its line goes back to `## New, not sorted` until you move it up again, or you get a merge entry when the work is finished."

An `approve-STEM` question is the "start this build?" question. A substantial surprise is a build that would give you something else than you approved, or much more work.

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] change it** (recommended) | Answer in session, and I commit exactly this text for you | This answer | One revert takes it out |
| **[2] leave the file** | The rules stand in the dev cycle's instructions only | None | You look up how to start or stop a build in your settings file and find the old way |

- **Read:** `docs/dev-cycle.md`, the paragraph "Slots".
- **Blocks:** nothing.
- **Interim:** the file stays as it is. Its present text is true until the list exists, after the next install (Q-566).
- **If the answer differs:** nothing has to be redone.

### Q-566 · image-lag
**Needs:** you: terminal · **Opened:** 2026-12-29 · **Status:** OPEN

Install the release that carries the launcher's fixed memory review and the five builds you approved on 2026-12-29?

**If you say no:** nothing breaks. The image keeps the old launcher and the old copies of the five changes, so a large change to saved memory can still pass the launcher's review without you seeing all of it.

**A good moment to install.** Any time: everything here has passed the full check, and no build is running. If you mean to merge the split of the dev cycle's instructions (Q-576), answer that first and one install covers both. The list you sort starts only after this install, and one piece of work waits on it (the script that refuses to merge a build whose go you took back).

- C (the image): `e14b31f89d6d2b4da56ea9ae1efcf8e0cf2a06b2`; M (main): `ce3802b05e217bbb0e108573385911739c13a460`
- **Fully checked:** the full check (every test and lint in the repo) passed on `5754a007`: 3,120 tests, no failure. Only cycle records have landed since, up to the state this entry installs. It cannot build the image, so the install is the first test of that.
- **Merged without your review:**
  - `133abcee Merge branch 'fix/memory-review-hidden-text' (build-loop self-merge)`: the launcher's memory review shows text that a session tried to hide, keeps exactly what it showed, and moves notes over 500,000 bytes, or over 5,000 files and folders, aside unread. It changes the same program on your host as `9eefdc89` below. It has not been run live. What it does not stop: a program left running in the sandbox could swap a folder for a link while the notes are read, so that a file of yours from the host shows up in the review. If a review ever shows text you know from your own files, answer `d`.
  - `1e21e012 Merge branch 'research/fact-check-replicates-yield' (build-loop self-merge)`: a count of what repeated fact-checks find. Documents only.
  - `9eefdc89 Merge branch 'fix/memory-review-large-diff' (build-loop self-merge)`: when a session ends, the launcher shows what changed in its saved memory and asks whether to keep it. A large change is now shown whole, and a discard empties the folder in place, so a container that is still running loses the text too. With `133abcee`, the only change here to a program that runs on your host.
  - `92a5c462 Merge branch 'test/no-early-exit-pipes' (build-loop self-merge)`: a test that failed at random no longer does. Tests and records only.
  - `1bbcbbea Merge branch 'test/restamp-reports-no-workflow-arm' (build-loop self-merge)`: new stamps on saved test reports, and one test. Nothing that a session loads.
  - `629e70c1 Merge branch 'review/post-hoc-2026-12-28-merges' (build-loop self-merge)`: the review of your four merges of 2026-12-28 and 29. Documents only.
- **What changes for you:**
  - `899f77da` (Q-573 [1]): you sort ideas into priority levels in one file, `docs/working/priorities.md`, and the top level is your go to build. The first pass after this install creates the file with about 109 ideas, all unsorted; from then on you get no "start this build?" question for new work. Merges ask you as before.
  - `d5579a6d` (Q-571 [1]): your answers are read before every build start and every merge, so a later "no" stops both, wherever you give it. To stop a build that is already running, say it in session.
  - `133abcee`: `guides/cc-isolated-usage.md` has a section, "The memory review", on what each answer does and what to do when a review is cut or refused.
  - `bd4242ec` (Q-565 [1]): asking for the next question number can no longer run a command hidden in a heading, and the weekly count shows your "start this build?" questions in a row of their own.
  - `faf93c5c` (Q-562 [1]): the token figures in those questions cover every run of a build, and builds that end after their session closed are counted.
  - `0dcb7a3d` (Q-561 [1]): a review log saved as a `.md` file no longer turns the smaller review for text-only changes into a full one.
- Routine: 69 other landings: cycle records, your answers, and your own edits (four build slots at `9085fabc`, the direction notes at `113b0d3c`).
- Full list: `git -c log.showSignature=false log --first-parent --format='%h %s' e14b31f89d6d..ce3802b05e217bbb0e108573385911739c13a460`
- Paths changed outside `docs/`: `devcontainer-config/cc-isolated.sh`, `guides/cc-isolated-usage.md`, `guides/owner-questions.md`, `guides/parallel-sessions.md`, `scripts/build-loop.sh`, `scripts/dev-cycle.sh`, `scripts/lib/dev-cycle-read.sh`, `scripts/loop-spend.py`, `scripts/questions.sh`, `skills/code-review/SKILL.md`, `skills/dev-cycle/SKILL.md`, `workflows/review-fix-loop.md`; under `test/`: 182 paths; under `docs/`: 119 paths.

**Also at this release:** these are the watches' own asks, not checked as the paste is.
- Ask: this release changes `devcontainer-config/`, so it does re-bless (the installer records the sandbox's settings as reviewed). Right after the install and before anything else, send back three lines: the bless output's `Verified live:` and `Next:` lines, and the `Blessed config` line of `cc-isolated --list`. To catch the first two, add ` 2>&1 | tee "$TMPDIR/install.log"` after the paste's closing quote, then run `grep -E 'Verified live:|^Next:' "$TMPDIR/install.log"` and `cc-isolated --list 2>&1 | grep -i 'blessed config'` (for watch Q-167, which waits to read the hints a fresh bless prints)
- Ask: after the install, in a repository whose saved memory you do not mind testing on: start `cc-isolated`, type `! echo test > /claude-memory/zz-test.md` in the session, exit, and answer `d` (discard) when the launcher shows the change. Start `cc-isolated` again and type `! ls /claude-memory; echo test > /claude-memory/zz-two.md`, then exit. Say whether `zz-test.md` was gone from the list with your other memory files still there, and whether the launcher then showed `zz-two.md` as a change (answer `d` again). (for watch Q-564, which waits to see that a discard in the launcher's memory review also clears what a running container sees)

```
sh -c 'n=0; if cd "/home/magfrump/claude-workflows"; then n=1; fi; if h="$(git rev-parse HEAD)" && test "$h" = "$(git rev-parse refs/heads/main)"; then n=$((n+1)); else echo "release refused: this checkout is not at the tip of main"; fi; for p in scripts/build-loop.sh scripts/cc-mod-check.sh scripts/d6.sh scripts/dev-cycle.sh scripts/questions.sh scripts/lib/ skills/dev-cycle/ devcontainer-config/cc-exit-scan.sh devcontainer-config/cc-gitdir.sh devcontainer-config/install.sh; do if g="$(git rev-parse "HEAD:$p")" && test "$g" = "$(git rev-parse "ce3802b05e217bbb0e108573385911739c13a460:$p")"; then n=$((n+1)); else echo "release refused: $p changed after ce3802b05e217bbb0e108573385911739c13a460: run the dev cycle for a new paste"; fi; done; case "$n" in 12) ./devcontainer-config/install.sh;; *) echo "release refused: $n of 12 checks passed"; false;; esac'
```

Run it on the host, then start a new sandbox. Interim: the image's gate runs.

