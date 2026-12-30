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
| [Q-561](#q-561--merge-2026-12-29-text-only-review-edge-cases-90b75a209c7e) | you: judgment | Merge the build that closes three gaps in the smaller review for text-only changes? | 2026-12-29 |
| [Q-562](#q-562--merge-gate-2026-12-29-spend-figures-one-meaning-f6f8471d991c) | you: judgment | Merge the build that makes the token figures in these questions cover whole builds? | 2026-12-29 |
| [Q-563](#q-563--approve-2026-12-29-memory-review-hidden-text) | you: judgment | Start a build that stops saved-memory text from slipping past the launcher's review? | 2026-12-29 |
| [Q-565](#q-565--merge-gate-2026-12-29-questions-script-two-fixes-02d90600c8e2) | you: judgment | Merge the build that fixes two faults in the script that numbers and counts these questions? | 2026-12-29 |
<!-- index:end -->

## Open

### Q-565 · merge-gate-2026-12-29-questions-script-two-fixes-02d90600c8e2
**Needs:** you: judgment · **Opened:** 2026-12-29 · **Status:** OPEN

Merge the build that fixes two faults in the script that numbers and counts these questions?

**If you say no:** nothing merges, and both faults stay: a malformed heading can run a command, and the weekly count hides how long builds wait for your go.

**Open points:** two rare headings are still not seen, so their number could be given out again ([3]): one with no space after the `#` marks, and one with the number in bold; a number can also come back right after the script moves an entry to the roadmap, as today ([3]); one word in a test's failure message was changed after the last review pass ([3]): 4904aa7f, 1 line added and 1 removed; one review finding is left open ([3]): row A19, a commit message that says two comments were corrected when it was three. You are asked because the change edits gate code (`scripts/questions.sh`).

You approved this build in Q-558. What it changes:

- **The next question number is safe to ask for.** The script takes only the digits after `Q-` from a heading, and runs nothing it finds there. On 60 past versions of the questions files it gives the same number as before. When it cannot read a file, it gives no number instead of one that may be in use.
- **The weekly count shows your go questions apart.** A new row, `build go`, holds questions like "start this build?" with their waiting time. For December so far, 29 "real choices" become 21, plus 8 go questions. No other line changes.
- **What the cycle does with the merge:** it rewords watch Q-498 (it looks for signs that too many questions reach you), which leaves go questions out by hand and would otherwise leave them out twice.

It takes effect at your next image install. A merge makes a release entry due.

**How it was reviewed:** the rubric `docs/reviews/code-review-rubric-2026-12-29-questions-script-two-fixes.md` has one row open, A19, an amber one marked Won't-Fix; fact-check runs per pass in it: 1, 3, 3 (the loop's own count, not checked).

**What an attacker would want here:** the fault this closes. A stranger's text that a session copied into a question's heading could have run as a command when the next number was asked for. No heading here looks like that.

**Paths that a build may not merge by itself:** `scripts/questions.sh` is gate code. `docs/failure-patterns.md` is the list of past bugs that later sessions read; it gains one line.

- **Read:** the change, `git diff main...fix/questions-script-two-fixes -- scripts` (one file, 26 lines added) · the build's notes, `git show fix/questions-script-two-fixes:docs/working/research-2026-12-29-questions-script-two-fixes.md`

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] merge** | The cycle merges it in its next iteration | This answer, and an image install when you next do one | A wrong number or count until the merge is reverted, in one step |
| **[2] drop** | The branch is not merged and the brief closes | None | Both faults stay, and the build's 9.83M weighted tokens are lost |
| **[3] changes needed** | The build runs again. A bare [3] asks for the points named above; or say what you want instead | The tokens of another run, and a second merge question | Tokens go on headings nobody has written |

- **Blocks:** the roadmap's In flight item "two faults in the questions script".
- **Interim:** nothing is merged; the script in the image runs as today.
- **If the answer differs:** nothing has to be redone.

The exact commit you would approve: 02d90600c8e27c38b1d8ee73b8f608545fe4e4c5

What the merge gate printed (each `path` line is a file the branch adds, `A`, or changes, `M`):

> ok docs/working/briefs/2026-12-29-questions-script-two-fixes.md 02d90600c8e27c38b1d8ee73b8f608545fe4e4c5 512df90fb94e58169b86a0b3d18d79cbb280d365
> path docs/working/briefs/2026-12-29-questions-script-two-fixes.md M docs/failure-patterns.md
> path docs/working/briefs/2026-12-29-questions-script-two-fixes.md A docs/reviews/api-consistency-review-2026-12-29-questions-script-two-fixes.md
> path docs/working/briefs/2026-12-29-questions-script-two-fixes.md A docs/reviews/code-fact-check-report-2026-12-29-questions-script-two-fixes.md
> path docs/working/briefs/2026-12-29-questions-script-two-fixes.md A docs/reviews/code-fact-check-report-r1-2026-12-29-questions-script-two-fixes.md
> path docs/working/briefs/2026-12-29-questions-script-two-fixes.md A docs/reviews/code-fact-check-report-r2-2026-12-29-questions-script-two-fixes.md
> path docs/working/briefs/2026-12-29-questions-script-two-fixes.md A docs/reviews/code-fact-check-report-r3-2026-12-29-questions-script-two-fixes.md
> path docs/working/briefs/2026-12-29-questions-script-two-fixes.md A docs/reviews/code-fact-check-submitted-claims-2026-12-29-questions-script-two-fixes.md
> path docs/working/briefs/2026-12-29-questions-script-two-fixes.md A docs/reviews/code-review-rubric-2026-12-29-questions-script-two-fixes.md
> path docs/working/briefs/2026-12-29-questions-script-two-fixes.md M docs/reviews/override-log.md
> path docs/working/briefs/2026-12-29-questions-script-two-fixes.md A docs/reviews/performance-review-2026-12-29-questions-script-two-fixes.md
> path docs/working/briefs/2026-12-29-questions-script-two-fixes.md A docs/reviews/security-review-2026-12-29-questions-script-two-fixes.md
> path docs/working/briefs/2026-12-29-questions-script-two-fixes.md M docs/working/briefs/2026-12-29-questions-script-two-fixes.md
> path docs/working/briefs/2026-12-29-questions-script-two-fixes.md A docs/working/research-2026-12-29-questions-script-two-fixes.md
> path docs/working/briefs/2026-12-29-questions-script-two-fixes.md M scripts/questions.sh
> path docs/working/briefs/2026-12-29-questions-script-two-fixes.md M test/questions-doc.bats
> path docs/working/briefs/2026-12-29-questions-script-two-fixes.md M test/scripts/questions-counts.bats
> rubric docs/working/briefs/2026-12-29-questions-script-two-fixes.md: open docs/reviews/code-review-rubric-2026-12-29-questions-script-two-fixes.md A19 amber: Won't-Fix
> rubric docs/working/briefs/2026-12-29-questions-script-two-fixes.md: fact-check-runs docs/reviews/code-review-rubric-2026-12-29-questions-script-two-fixes.md: 1, 3, 3 (the loop's own count, not checked)

What the build said when it finished, in its own words. "Amber" is a finding that must be fixed or answered before a merge; "exit condition 2" is the review rule for shipping with a known issue that is written down; "confined" means run with the network cut off; `migrate`, `check` and `archive` are other commands of the same script:

> What changed. Two faults in scripts/questions.sh are fixed.
>
> 1. next-id, the command that prints the next free question number, ran a
> command hidden in a malformed heading and could print a number in use. It
> now takes only the digits that follow Q- in every # heading of the three
> questions files. On an ordinary file it answers as before (60 past commits,
> no difference; Q-561 on this branch's files, before and after).
>
> 2. counts, the ask counter pasted into the weekly digest, put the owner's
> go questions (slug approve-STEM or reapprove-N-STEM) in the "real choice"
> row. They now have a row of their own, "build go". For December, 29 opened
> becomes 8 build go and 21 real choice. No other line changes.
>
> Choice made: a malformed heading gives its leading digits, not a refusal.
> A refusal would stop every new question because of one old heading. It does
> refuse, printing no number, when a file cannot be read, when watching.md is
> not a plain file, or when the number has more than 18 digits.
>
> Tests: five new ones. Four failed on the old script, the fifth pins what
> already worked. The three test files the brief names: 93 ok, 0 not ok.
> scripts/confine-tests.sh --probe exits 3: "confine-tests: NO CONFINEMENT
> PRIMITIVE AVAILABLE — refusing to run." So the plain run and the
> hermeticity lint (exit 0, 151 test files) stand in.
> Health check: passed (exit 0) at 4904aa7f; the only later change is
> the brief's Status line. Its first run failed on one shellcheck warning in a
> new test, fixed there.
>
> Review: 3 of 3 passes, no red finding in any. 19 amber ones, all about
> wording in comments, the research doc or a commit message; 18 are fixed.
> The loop ended on exit condition 2 (ship with a documented known issue).
> Commit b7862656 says condition 3; condition 2 is right, since one amber row
> was closed without a fix. Two changes came after the last pass, so no
> reviewer read them: 3d2e9e7b changes only the research doc, and 4904aa7f
> changes one word in a test's failure message. In the last pass, two of the three
> fact-check agents saw the earlier rubric, so they were not fully blind.
>
> Known issue: the message of commit e13c114d says two comments were
> corrected; it was three.
>
> For the dev cycle. The first item belongs with the landing; the exact text
> is in docs/working/research-2026-12-29-questions-script-two-fixes.md, under
> "For the dev cycle".
> - Watch Q-498 (it reopens how many questions reach the owner, in
>   docs/working/watching.md) takes the go questions out of "real choice" by
>   hand. Once this lands they would be taken out twice. The doc gives new
>   wording for its condition 4, "When it is read" and "When it fires" lines.
> - After migrate moves an agent entry out of questions.md, next-id can give
>   that entry's number again. A misfiled agent entry is enough, because check
>   tells the reader to run migrate. The same on main.
> - check does not name a heading at another level, indented, with two blanks,
>   or with no blank after the marks; no command lists such an entry.
> - archive can say it moved an entry it left in place, when the heading's ID
>   part holds a backslash sequence. No text is lost.
> - migrate stops with exit 1 and no message when an entry's route is not a
>   known one. Not in the research doc; seen in the last pass, the same on
>   the old script.
>
> No question for the owner.
>
> Confidence: high
> Notes: the brief's Status is done. Nothing was pushed, and no questions
> file, watch or roadmap was changed.
>
> Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>
> Claude-Session: https://claude.ai/code/session_01LnnDaHz1eGvE5rabdvjbce

### Q-563 · approve-2026-12-29-memory-review-hidden-text
**Needs:** you: judgment · **Opened:** 2026-12-29 · **Status:** OPEN

Start a build that stops saved-memory text from slipping past the launcher's review?

**If you say no:** nothing starts, and the gaps below stay. A [2] or a [3] frees one of the four build slots for other work. With no answer this keeps its slot.

`cc-isolated`, the launcher you start sandbox sessions with, shows you what changed in Claude's saved memory and asks whether to keep it, so that no session loads text you have not seen. The build that merged today (Q-557, the review of long changes) found ways around that:

- **Text can be hidden.** If a memory folder holds a git settings file with one certain word in it, text between two marks is not shown. The cycle ran this: the first change showed the line without its hidden part, and a second change was let through with no question at all.
- **What you keep can differ from what you saw.** The launcher reads the files again after your answer, and the container is still running.
- **A huge file holds everything up.** The review reads it in full before the exit scan, the check for git settings a session may have planted.
- **How likely it is:** no such case is on record. It takes a session that was misled by something it read, or that means harm, and you would have kept the odd settings file once.
- **What it changes for you:** what you keep is what you were shown, and the usage guide explains the review, which it does not mention today.
- **How it lands:** on its own, without a second question. You get it with your next image install.

**Size:** medium: three small changes in one part of the launcher, their tests and a guide section. The one finished build of this size used 7.36M weighted tokens. The last build on this same function was called small and used 10.18M, so expect the upper end (figures for comparing builds, not your plan's usage).

- **Read:** the brief, `docs/working/briefs/2026-12-29-memory-review-hidden-text.md`.

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] go** | The build starts in the next cycle, or at once if you answer in session, and merges by itself when it is done | The tokens of one medium build | Tokens go on a case you may never hit; the change can be reverted in one step |
| **[2] drop** | The launcher stays as it is, and the guide still says nothing about the review | None | A misled session could leave text in memory that later sessions follow and you never saw |
| **[3] hold** | Worth doing, but not now. The next piece of work is offered instead, and a later [1] in session starts this one | None now | As [2], until you say go |

- **Blocks:** the roadmap's In flight item "saved memory can slip past the launcher's review".
- **Interim:** nothing is started. If a memory review ever shows a file named `.gitattributes`, answer discard.
- **If the answer differs:** nothing has to be redone.

### Q-562 · merge-gate-2026-12-29-spend-figures-one-meaning-f6f8471d991c
**Needs:** you: judgment · **Opened:** 2026-12-29 · **Status:** OPEN

Merge the build that makes the token figures in these questions cover whole builds?

**If you say no:** nothing merges, and the figures you approve builds on can still be too low without saying so.

**Open points:** the last commit's fixes were read by no reviewer, only by an automated check ([3]): 5cbfb689, 8 lines added and 6 removed across the script, its tests and the instructions; the brief asked that a figure that may be low always says so, and one case still does not ([3]): a build whose log sits partly in a folder that nothing readable ties to it, which no log on this machine shows; smaller limits ([3]): a run whose session closed without an end mark gets its line only when its brief runs again or closes, two sessions running a cycle at the same moment could both log one run (not tested), and only about the last 40 runs are looked at. You are asked because the change edits gate code (`skills/dev-cycle/SKILL.md`).

You approved this build in Q-559. What it changes:

- **Every run counts.** Each run of a build gets its own line in the cycle's record. The **Size:** line in a question like "start this build?" adds up all runs of a finished build, and leaves out a build with a run that is missing or unknown.
- **Builds that end after their session closes are logged.** The next cycle writes the line. A run from an earlier day carries its date and stays out of "Spent today".
- **A build logged in two session folders gets a figure.** The counting script printed `?` for these. On this machine three finished builds now have a figure, and by the build's own checks no build logged once changed.
- **The sizes can each happen.** "Small" now allows two review passes, since code always needs at least two.

It takes effect at your next image install: this edits the copy in the repo, and the cycle runs the copy in the image. A merge makes a release entry due.

**How it was reviewed:** the rubric `docs/reviews/code-review-rubric-2026-12-29-spend-figures-one-meaning.md` has 2 red and 13 amber rows, none open; fact-check runs per pass in it: 1, 3, 3 (the loop's own count, not checked).

**What an attacker would want here:** little. The script reads only Claude Code's own logs on this machine and prints counts, with a file name or an agent's ID when it cannot count. No text from a stranger reaches it, and it decides nothing about what merges.

**Paths that a build may not merge by itself:** `skills/dev-cycle/SKILL.md` is gate code and an instruction file that later sessions follow.

- **Read:** the change to the cycle's instructions, `git diff main...fix/spend-figures-one-meaning -- skills` (four passages) · the build's notes, `git show fix/spend-figures-one-meaning:docs/working/research-2026-12-29-spend-figures-one-meaning.md`

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] merge** | The cycle merges it in its next iteration | This answer, and an image install when you next do one | A figure misleads until the merge is reverted, in one step |
| **[2] drop** | The branch is not merged and the brief closes | None | Size lines stay too low for builds that ran more than once, and the build's 6.44M weighted tokens are lost |
| **[3] changes needed** | The build runs again. A bare [3] asks for a review of the last commit's fixes, and for a mark or a fix on each limit named above; or say what you want instead | The tokens of another run, and a second merge question | Tokens go on cases that have not come up |

- **Blocks:** the roadmap's In flight item on the spend figures.
- **Interim:** nothing is merged; figures are written as today. Each build finished today ran once, so today's figures are right.
- **If the answer differs:** nothing has to be redone.

The exact commit you would approve: f6f8471d991cfaaaa98b58d4a03f304566ec6dc6

What the merge gate printed (each `path` line is a file the branch adds, `A`, or changes, `M`):

> ok docs/working/briefs/2026-12-29-spend-figures-one-meaning.md f6f8471d991cfaaaa98b58d4a03f304566ec6dc6 56cbf18e000399749987d41c4c98538c37b27fe1
> path docs/working/briefs/2026-12-29-spend-figures-one-meaning.md A docs/reviews/api-consistency-review-2026-12-29-spend-figures-one-meaning.md
> path docs/working/briefs/2026-12-29-spend-figures-one-meaning.md A docs/reviews/code-fact-check-report-2026-12-29-spend-figures-one-meaning.md
> path docs/working/briefs/2026-12-29-spend-figures-one-meaning.md A docs/reviews/code-fact-check-report-r1-2026-12-29-spend-figures-one-meaning.md
> path docs/working/briefs/2026-12-29-spend-figures-one-meaning.md A docs/reviews/code-fact-check-report-r2-2026-12-29-spend-figures-one-meaning.md
> path docs/working/briefs/2026-12-29-spend-figures-one-meaning.md A docs/reviews/code-fact-check-report-r3-2026-12-29-spend-figures-one-meaning.md
> path docs/working/briefs/2026-12-29-spend-figures-one-meaning.md A docs/reviews/code-fact-check-submitted-claims-2026-12-29-spend-figures-one-meaning.md
> path docs/working/briefs/2026-12-29-spend-figures-one-meaning.md A docs/reviews/code-review-rubric-2026-12-29-spend-figures-one-meaning.md
> path docs/working/briefs/2026-12-29-spend-figures-one-meaning.md M docs/reviews/override-log.md
> path docs/working/briefs/2026-12-29-spend-figures-one-meaning.md A docs/reviews/performance-review-2026-12-29-spend-figures-one-meaning.md
> path docs/working/briefs/2026-12-29-spend-figures-one-meaning.md A docs/reviews/security-review-2026-12-29-spend-figures-one-meaning.md
> path docs/working/briefs/2026-12-29-spend-figures-one-meaning.md M docs/working/briefs/2026-12-29-spend-figures-one-meaning.md
> path docs/working/briefs/2026-12-29-spend-figures-one-meaning.md A docs/working/research-2026-12-29-spend-figures-one-meaning.md
> path docs/working/briefs/2026-12-29-spend-figures-one-meaning.md M scripts/loop-spend.py
> path docs/working/briefs/2026-12-29-spend-figures-one-meaning.md M skills/dev-cycle/SKILL.md
> path docs/working/briefs/2026-12-29-spend-figures-one-meaning.md M test/scripts/build-loop-orchestrator.bats
> path docs/working/briefs/2026-12-29-spend-figures-one-meaning.md M test/scripts/loop-spend.bats
> rubric docs/working/briefs/2026-12-29-spend-figures-one-meaning.md: clean docs/reviews/code-review-rubric-2026-12-29-spend-figures-one-meaning.md: 2 red and 13 amber rows, none open
> rubric docs/working/briefs/2026-12-29-spend-figures-one-meaning.md: fact-check-runs docs/reviews/code-review-rubric-2026-12-29-spend-figures-one-meaning.md: 1, 3, 3 (the loop's own count, not checked)

What the build said when it finished, in its own words. "Drift check" is an automated reading of the last fixes by a small model; the "confinement tool" would run the tests with the network cut off; `docs/dev-cycle.md` is this repo's settings file for the cycle:

> The token figures you see now cover whole builds, and a build that could not be
> counted is named instead of shown with a low number.
>
> What changed
> - The dev cycle writes one "spent" line for each run of a build, with the run's
>   number. If the session that ran it closed, the next cycle writes the line. A
>   run that ended on an earlier day carries that date and stays out of
>   "Spent today".
> - The size line in a go question adds up all runs of a finished build. A build
>   with a run that is missing or unknown is left out.
> - The sizes small, medium and large are reworded so that each one can happen
>   under the review rules.
> - The counting script, scripts/loop-spend.py, gives one total for a build that
>   Claude Code logged in two session folders (a copy, or one that went on in a
>   later session). It used to print "?" for these. Nothing is counted twice.
>
> Checked on this machine's real logs: no build logged once changed its figure
> (149 builds). Three finished builds logged in two folders now have one, and it
> matches a separate count exactly.
>
> Known limits
> - A folder that nothing readable ties to the build is not seen, so its tokens
>   would be missing without a mark. No real log here has that; the script's help
>   text says so.
> - The cycle calls the script installed in the image. Until the next image
>   release, a build logged in two folders still reads "?".
> - A closed session's run that left no end marker gets its line only when its
>   brief runs again or closes.
> - Two sessions running a cycle at the same moment could both log one run. This
>   was not tested.
> - The search for these lines shows the last 80, about 40 runs. An older build
>   drops out of the size figures; it is not counted low.
>
> Review: three passes, the most allowed. The last found no serious fault. No
> reviewer read its small fixes (about ten code lines and one sentence of the
> skill); an automated drift check read them and found nothing. The full health
> check passes. The sandboxed test run could not be made here, because this
> container has no confinement tool.
>
> docs/dev-cycle.md needs no change.

### Q-561 · merge-2026-12-29-text-only-review-edge-cases-90b75a209c7e
**Needs:** you: judgment · **Opened:** 2026-12-29 · **Status:** OPEN

Merge the build that closes three gaps in the smaller review for text-only changes?

**If you say no:** nothing merges, and some text-only changes still get the full review.

**Open points:** a limit in the result ([3]): a saved image or script still sends a text-only change to the full review, as today, which costs tokens but skips nothing; a gap in the tests ([3]): none of them holds the sentence that tells the lead reviewer to pass the new rule on to each helper, so a later edit could drop it unnoticed. You are asked because the cycle record says that the build changes a workflow file.

You approved this build in Q-560. What it changes, in two instruction files that grow by 5 lines together:

- **Saved logs no longer undo the smaller review.** On a text-only change, a reviewer saves raw output as a `.md` file, so the change still counts as text only. This is the part that saves tokens.
- **The record counts its fact-check runs right.** When a late fix makes one more review pass due, the count goes on and does not start again.
- **A rule moved to where it is read.** The one that keeps two reviewers, for security and for consistent interfaces, on a nearly text-only change now stands in the step that picks reviewers.

The test for what counts as text only is unchanged, so no other kind of change gets the smaller review because of this. It takes effect at your next image install.

**How it was reviewed:** the rubric `docs/reviews/code-review-rubric-2026-12-29-text-only-review-edge-cases.md` has 0 red and 2 amber rows, none open; fact-check runs per pass in it: 1 (the loop's own count, not checked), a text-only review.

**Paths that a build may not merge by itself:** `skills/code-review/SKILL.md` and `workflows/review-fix-loop.md` are instructions that later sessions follow.

- **Read:** the change, `git diff main...fix/text-only-review-edge-cases -- skills workflows` (three short passages) · the build's notes, `git show fix/text-only-review-edge-cases:docs/working/research-2026-12-29-text-only-review-edge-cases.md`

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] merge** | The cycle merges it in its next iteration | None beyond this answer | A review instruction misleads until it is reverted, in one step |
| **[2] drop** | The branch is not merged and the brief closes | None | Now and then a text-only change costs a full review, and the build's 1.82M weighted tokens are lost |
| **[3] changes needed** | The build runs again. A bare [3] asks for a test on the sentence named above, and for a rule on saved images and scripts; or say what you want instead | The tokens of another run, and a second merge question | Tokens go on two small points |

- **Blocks:** the roadmap's In flight item "three edge cases of the smaller review".
- **Interim:** nothing is merged; reviews go on as today.
- **If the answer differs:** nothing has to be redone.

The exact commit you would approve: 90b75a209c7e5a4d32c68cc57130f0f74f31821d

What the merge gate printed (each `path` line is a file the branch adds, `A`, or changes, `M`):

> ok docs/working/briefs/2026-12-29-text-only-review-edge-cases.md 90b75a209c7e5a4d32c68cc57130f0f74f31821d ff41bafe60c0ee48c86fcc956af2b117c3470798
> path docs/working/briefs/2026-12-29-text-only-review-edge-cases.md A docs/reviews/api-consistency-review-2026-12-29-text-only-review-edge-cases.md
> path docs/working/briefs/2026-12-29-text-only-review-edge-cases.md A docs/reviews/code-fact-check-report-2026-12-29-text-only-review-edge-cases.md
> path docs/working/briefs/2026-12-29-text-only-review-edge-cases.md A docs/reviews/code-review-rubric-2026-12-29-text-only-review-edge-cases.md
> path docs/working/briefs/2026-12-29-text-only-review-edge-cases.md M docs/reviews/override-log.md
> path docs/working/briefs/2026-12-29-text-only-review-edge-cases.md A docs/reviews/security-review-2026-12-29-text-only-review-edge-cases.md
> path docs/working/briefs/2026-12-29-text-only-review-edge-cases.md M docs/working/briefs/2026-12-29-text-only-review-edge-cases.md
> path docs/working/briefs/2026-12-29-text-only-review-edge-cases.md A docs/working/research-2026-12-29-text-only-review-edge-cases.md
> path docs/working/briefs/2026-12-29-text-only-review-edge-cases.md M skills/code-review/SKILL.md
> path docs/working/briefs/2026-12-29-text-only-review-edge-cases.md M test/skills/code-review-factcheck-replication.bats
> path docs/working/briefs/2026-12-29-text-only-review-edge-cases.md M workflows/review-fix-loop.md
> rubric docs/working/briefs/2026-12-29-text-only-review-edge-cases.md: clean docs/reviews/code-review-rubric-2026-12-29-text-only-review-edge-cases.md: 0 red and 2 amber rows, none open
> rubric docs/working/briefs/2026-12-29-text-only-review-edge-cases.md: fact-check-runs docs/reviews/code-review-rubric-2026-12-29-text-only-review-edge-cases.md: 1 (the loop's own count, not checked)

What the build said when it finished, in its own words. "Red" and "amber" are findings that must be fixed or answered before a merge; "pr-prep" is the workflow a build follows before it hands over; "confined" means run with the network cut off:

> The three edge cases of the smaller review for text-only changes are closed. There is no question for the owner.
>
> - Saved output: on a text-only branch, raw output that a reviewer saves goes in a .md file, so it no longer turns the branch into a full review. The rule is in skills/code-review/SKILL.md, not in the workflow as the report proposed, because the agent that briefs the reviewers reads it there.
> - Late fix: when a fix to an optional item makes another pass due after a clean one, the "Loop closed at" line is removed first, so the count of fact-check runs goes on. A branch sent back by the cycle still starts a new count. This is in workflows/review-fix-loop.md.
> - Two critics: the rule that keeps the security and API-consistency critics on a change that only the second text-only condition sends to the full review moved to Stage 1.5, the step that picks critics.
>
> The two files grow by 5 lines together. The command that tests for a text-only branch is unchanged.
>
> Not covered: a saved image or script still makes the review a full one, as before.
>
> Review: one pass, itself a text-only review (one fact-check run, two critics). No red. Two ambers, both about this branch's own records (a line count in a commit message, a gap in a list in the research doc), both fixed. No pass read those two fixes; the drift check on them found nothing.
> Three optional findings are declined, with a row each in docs/reviews/override-log.md. One is worth knowing: no test holds the words "Say so in each agent's brief", and adding one would have made a whole second pass due.
> The skill self-evaluation that pr-prep lists for changed skills was not run, since the change is three sentences.
>
> Tests: scripts/health-check.sh passes. Tests could not run confined here (scripts/confine-tests.sh --probe exits 3), so this relies on the normal run and the hermeticity lint, which passes.
>
> Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>
> Claude-Session: https://claude.ai/code/session_01LnnDaHz1eGvE5rabdvjbce

