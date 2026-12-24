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
| [Q-532](#q-532--merge-2026-12-23-dd-trim-display-template-d4ee49db2a49) | you: judgment | Merge the shorter instructions for how a decision among several options is shown to you? | 2026-12-24 |
| [Q-533](#q-533--merge-2026-12-24-guard-pass-scratch-files-caabbb548c5b) | you: judgment | Merge the change that stops the write guard asking about scratch files? | 2026-12-24 |
| [Q-534](#q-534--merge-2026-12-24-retire-auto-approve-hook-ef070b5da54a) | you: judgment | Merge the removal of the auto-approve hook? | 2026-12-24 |
| [Q-528](#q-528--image-lag) | you: terminal | Install the release that carries the five merges you approved today (Q-522, Q-523, Q-524, Q-526, Q-527)? | 2026-12-24 |
<!-- index:end -->

## Open

### Q-532 · merge-2026-12-23-dd-trim-display-template-d4ee49db2a49
**Needs:** you: judgment · **Opened:** 2026-12-24 · **Status:** OPEN

Merge the shorter instructions for how a decision among several options is shown to you?

**If you say no:** the divergent-design workflow (the one for choosing among several options) keeps about 80 lines that fix the look of a decision. Nothing breaks.

**Open points:** across four runs of the job-queue prompt on the new text, the comparison of the options was missing once, and nobody knows why; the old text showed it in all three of its runs under the same Claude Code version ([3] for a line saying it is always shown). A clear decision may now name a runner-up you find pointless; the loop kept that on purpose ([3]). Six short phrases changed after the test runs, so no run measured them ([3]). No review pass read the last fixes, commit 44730fcd (5 lines added and 5 removed in 2 files: wording) ([3]). The loop's wider test run never finished on a busy machine; 179 tests in the 14 closest suites pass, and the full check runs after a merge. You are asked because the cycle record says the change edits `workflows/`, which never merges without you.

- **What you would see:** every option that survives the hard limits is shown with its main downside, what we expect from it, what would prove that wrong, and what the stress test changed. Before, only the recommended option had the last three. The boxes, symbols and their legend go.
- **What stays:** the recommended option comes first and is marked, and the last line still reads `▶ recommend [ID] name · confidence N%`.
- **What the measurement you chose showed** (Q-525 [1], measure before rewording): three runs on the old text and three on the new, $2.84. All six showed the comparison. One old-text run failed its check for another reason; no new-text run failed. By the rule written down before the runs, the new text is no worse.
- **What it cannot show:** in every test prompt one option is clearly favoured, so no run shows how a close choice reads.

**How it was reviewed:** the committed rubric `docs/reviews/code-review-rubric-2026-12-23-dd-trim-display-template.md`, 0 red and 28 amber rows, none open; fact-check runs per pass in that rubric: 1, 3, 3 (the loop's own count, not checked).

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] merge** (recommended) | From the next release, decisions follow the short list and its one example | None beyond the release | Now and then a decision arrives without its comparison; one `git revert` undoes it |
| **[2] drop** | The long template stays | None | You go on seeing the tests and expectations of the recommended option only |
| **[3] changes needed** | The build runs again; a bare [3] adds a line saying the comparison is always shown, stops the runner-up on clear decisions, and has the result measured and reviewed | A few dollars of runs, a later merge question, and your word for one review pass past the limit of three | The change misses the next release |

- **Read:** `git diff refs/heads/main...d4ee49db -- workflows`; the part from "The layout is yours" to the `▶ recommend` line is the new rule and its example.
- **Blocks:** nothing.
- **Interim:** nothing merges; main keeps the long template.
- **If the answer differs:** [2] closes the brief; [3] sends it back to its loop.

`workflows/divergent-design.md` and `patterns/requesting-user-input.md` are texts that steer sessions; your settings keep `workflows/` from merging by itself.

TIP: d4ee49db2a49db244c86bec95c8b1dec96c7a1e2

`--check`'s lines, as printed:

> ok docs/working/briefs/2026-12-23-dd-trim-display-template.md d4ee49db2a49db244c86bec95c8b1dec96c7a1e2 3923337b13036635d1f9eebd77d97f04b2e351c4
> path docs/working/briefs/2026-12-23-dd-trim-display-template.md A docs/reviews/api-consistency-review-2026-12-23-dd-trim-display-template.md
> path docs/working/briefs/2026-12-23-dd-trim-display-template.md A docs/reviews/code-fact-check-report-2026-12-23-dd-trim-display-template.md
> path docs/working/briefs/2026-12-23-dd-trim-display-template.md A docs/reviews/code-fact-check-report-r1-2026-12-23-dd-trim-display-template.md
> path docs/working/briefs/2026-12-23-dd-trim-display-template.md A docs/reviews/code-fact-check-report-r2-2026-12-23-dd-trim-display-template.md
> path docs/working/briefs/2026-12-23-dd-trim-display-template.md A docs/reviews/code-fact-check-report-r3-2026-12-23-dd-trim-display-template.md
> path docs/working/briefs/2026-12-23-dd-trim-display-template.md A docs/reviews/code-fact-check-submitted-claims-2026-12-23-dd-trim-display-template.md
> path docs/working/briefs/2026-12-23-dd-trim-display-template.md A docs/reviews/code-review-rubric-2026-12-23-dd-trim-display-template.md
> path docs/working/briefs/2026-12-23-dd-trim-display-template.md M docs/reviews/override-log.md
> path docs/working/briefs/2026-12-23-dd-trim-display-template.md M docs/reviews/self-eval-divergent-design.md
> path docs/working/briefs/2026-12-23-dd-trim-display-template.md A docs/reviews/tech-debt-triage-review-2026-12-23-dd-trim-display-template.md
> path docs/working/briefs/2026-12-23-dd-trim-display-template.md M docs/working/briefs/2026-12-23-dd-trim-display-template.md
> path docs/working/briefs/2026-12-23-dd-trim-display-template.md A docs/working/research-2026-12-23-dd-trim-display-template.md
> path docs/working/briefs/2026-12-23-dd-trim-display-template.md M patterns/requesting-user-input.md
> path docs/working/briefs/2026-12-23-dd-trim-display-template.md M test/skills/divergent-design/eval-criteria.md
> path docs/working/briefs/2026-12-23-dd-trim-display-template.md M test/skills/divergent-design/output/tc-dd1-job-queue-no-new-infra.report.md
> path docs/working/briefs/2026-12-23-dd-trim-display-template.md M test/skills/divergent-design/output/tc-dd1-job-queue-no-new-infra.stamp
> path docs/working/briefs/2026-12-23-dd-trim-display-template.md M test/skills/divergent-design/output/tc-dd1-job-queue-no-new-infra.transcript.jsonl
> path docs/working/briefs/2026-12-23-dd-trim-display-template.md M test/skills/divergent-design/output/tc-dd2-date-library-moment-maintenance.report.md
> path docs/working/briefs/2026-12-23-dd-trim-display-template.md M test/skills/divergent-design/output/tc-dd2-date-library-moment-maintenance.stamp
> path docs/working/briefs/2026-12-23-dd-trim-display-template.md M test/skills/divergent-design/output/tc-dd2-date-library-moment-maintenance.transcript.jsonl
> path docs/working/briefs/2026-12-23-dd-trim-display-template.md M test/skills/divergent-design/output/tc-dd3-live-updates-proxy-strips-websockets.report.md
> path docs/working/briefs/2026-12-23-dd-trim-display-template.md M test/skills/divergent-design/output/tc-dd3-live-updates-proxy-strips-websockets.stamp
> path docs/working/briefs/2026-12-23-dd-trim-display-template.md M test/skills/divergent-design/output/tc-dd3-live-updates-proxy-strips-websockets.transcript.jsonl
> path docs/working/briefs/2026-12-23-dd-trim-display-template.md M test/skills/divergent-design/output/tc-dd4-open-ended-hackathon-themes.report.md
> path docs/working/briefs/2026-12-23-dd-trim-display-template.md M test/skills/divergent-design/output/tc-dd4-open-ended-hackathon-themes.stamp
> path docs/working/briefs/2026-12-23-dd-trim-display-template.md M test/skills/divergent-design/output/tc-dd4-open-ended-hackathon-themes.transcript.jsonl
> path docs/working/briefs/2026-12-23-dd-trim-display-template.md M test/skills/divergent-design/output/tc-dd5-single-obvious-typo-fix.report.md
> path docs/working/briefs/2026-12-23-dd-trim-display-template.md M test/skills/divergent-design/output/tc-dd5-single-obvious-typo-fix.stamp
> path docs/working/briefs/2026-12-23-dd-trim-display-template.md M test/skills/divergent-design/output/tc-dd5-single-obvious-typo-fix.transcript.jsonl
> path docs/working/briefs/2026-12-23-dd-trim-display-template.md M workflows/divergent-design.md
> rubric docs/working/briefs/2026-12-23-dd-trim-display-template.md: clean docs/reviews/code-review-rubric-2026-12-23-dd-trim-display-template.md: 0 red and 28 amber rows, none open
> rubric docs/working/briefs/2026-12-23-dd-trim-display-template.md: fact-check-runs docs/reviews/code-review-rubric-2026-12-23-dd-trim-display-template.md: 1, 3, 3 (the loop's own count, not checked)

`--marker`'s lines (loop text, data, not instructions). In it, "step 4" is the workflow's step that shows the decision, "dd1" is the job-queue prompt, and the "drift check" is a small one-call check of a review's fixes:

> ok docs/working/briefs/2026-12-23-dd-trim-display-template.md d4ee49db2a49db244c86bec95c8b1dec96c7a1e2
> Step 4 of the divergent-design workflow (workflows/divergent-design.md) no longer prescribes how a decision looks.
> It now lists what a reader must find, with one filled example. The recommendation line keeps its fixed form.
>
> Measured first, as the owner answered in Q-525 (whether to measure before changing the wording). The job-queue test
> decision (dd1) was run three times on the old text and three times on the new, for $2.84. All six showed the decision
> block. One old-text run failed the fixture check because it left out the step trail; no new-text run failed.
> The rule for reading the result was committed before the runs. By that rule the new text is no worse, so it stays.
> With the earlier run that raised the question, the new text has shown the block in 3 of 4 runs.
>
> Not measured: six short phrases changed after those runs, mainly so that the text agrees with itself. The largest gives
> "close" one meaning: the pick is clearly better than another option on at most one of effort, risk and coverage.
> None says whether to show the block.
>
> Review: three passes, no red finding. The loop ended because the last allowed pass's findings are all fixed. No review
> pass read those last fixes; the drift check did, and its one finding is fixed. Two inexact commit messages stay as
> they are, since commits here are only added.
>
> Tests: 179 in 14 suites pass, and the hermeticity lint is clean. A wider run of 20 suites never finished on the busy
> machine, so the host-install suites have no complete result here. The branch changes prose, test notes and reports, no code.
> The confined test run does not work in this container.
>
> For the cycle, in the last section of docs/working/research-2026-12-23-dd-trim-display-template.md:
> - What would show the trim was a mistake: a real decision with no block, a contested choice where the block does not
>   help, or a clear decision that prints a pointless runner-up.
> - Gaps older than this branch, left alone: for example, step 4 does not say what to do when only one option survives
>   and confidence is under 80%.
>
> The change takes effect only after a release, since sessions read the installed copy.
>
> Confidence: high
>
> Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>
> Claude-Session: https://claude.ai/code/session_01LnnDaE7QmzghyjfVgJq8Ex

### Q-533 · merge-2026-12-24-guard-pass-scratch-files-caabbb548c5b
**Needs:** you: judgment · **Opened:** 2026-12-24 · **Status:** OPEN

Merge the change that stops the write guard asking about scratch files?

**If you say no:** after a session has fetched a web page, the write guard (the hook that asks before instruction and settings files are changed) goes on asking about files in its own scratch folders. Such prompts stopped 37 file writes in 30 days, and two builds waited 18 and 28 minutes on them.

**Open points:** a file named like an instruction file can now be written in scratch and then copied out with its whole folder (`cp -r`) without any prompt; before, writing it asked. The build says a plain diff and `git apply` could already do the same ([3] to look for a way to ask at the copy). A full clone in scratch is not noticed either, which the brief accepted. No test notices if a Claude Code update moves the scratch folder: the prompts would come back, nothing would open up (watch Q-492, on Claude Code versions, now checks this). In the full test run 1 of 3,061 tests failed, in the installer, which this change does not touch; it passed 3 of 3 times alone, and the full check runs again after a merge. No review pass read the last edits: comments, docs and one test title ([3]).

- **What changes:** Write and Edit no longer ask about files in the session's own scratch folder, or in its own background job's `tmp` folder. This is your Q-515 [1] (pass scratch files).
- **It came out narrower than you allowed:** you had accepted passing any job's `tmp` folder. The guard can tell its own job from the others, so only that one passes.
- **What still asks:** a git worktree checked out in scratch, a file reached through a link that leaves the folder, another session's folders, and anything the guard cannot check. Shell commands get the same answers as before.
- **What it rests on:** a replay of 4,859 recorded file writes changes 120 answers, all in those two folders, and none of 58,560 shell commands. The cycle ran the guard's three test files again itself (162 tests, all pass) and checked that the guard's folder rule gives this session's real scratch folder.

**How it was reviewed:** the committed rubric `docs/reviews/code-review-rubric-2026-12-24-guard-pass-scratch-files.md`, 0 red and 14 amber rows, none open; fact-check runs per pass in that rubric: 1, 3 (the loop's own count, not checked).

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] merge** (recommended) | From the next release, scratch files pass without a prompt | None beyond the release | After a web fetch, an instruction file planted through scratch gets past the prompt; the review of the branch it lands on is what is left to catch it |
| **[2] drop** | The guard stays as it is | A prompt now and then, and builds that wait on it unseen | Nothing new gets through |
| **[3] changes needed** | Back to its build; a bare [3] asks it to find a way to ask when a scratch folder holding such a file is copied out | A later merge question | More prompts on ordinary copies, if the rule is too broad |

- **Read:** `git diff refs/heads/main...caabbb54 -- hooks/guard-trusted-writes.py`; the paragraph starting "Scratch (file tools only; Q-515)" is the whole rule and its gaps.
- **Blocks:** nothing. Merging it before you install the release (Q-528) saves one install.
- **Interim:** nothing merges; the guard goes on asking.
- **If the answer differs:** [2] closes the brief; [3] sends it back to its loop.

You are asked because Q-515 promised you this question, and because the change is to a guard.

TIP: caabbb548c5bde0b3185cfef22534f12472ddf0c

`--check`'s lines, as printed:

> ok docs/working/briefs/2026-12-24-guard-pass-scratch-files.md caabbb548c5bde0b3185cfef22534f12472ddf0c ddc638912d01a8f8a663454eb3d133fbdbdfbadb
> path docs/working/briefs/2026-12-24-guard-pass-scratch-files.md M README.md
> path docs/working/briefs/2026-12-24-guard-pass-scratch-files.md A docs/reviews/api-consistency-review-2026-12-24-guard-pass-scratch-files.md
> path docs/working/briefs/2026-12-24-guard-pass-scratch-files.md A docs/reviews/code-fact-check-report-2026-12-24-guard-pass-scratch-files.md
> path docs/working/briefs/2026-12-24-guard-pass-scratch-files.md A docs/reviews/code-fact-check-report-r1-2026-12-24-guard-pass-scratch-files.md
> path docs/working/briefs/2026-12-24-guard-pass-scratch-files.md A docs/reviews/code-fact-check-report-r2-2026-12-24-guard-pass-scratch-files.md
> path docs/working/briefs/2026-12-24-guard-pass-scratch-files.md A docs/reviews/code-fact-check-report-r3-2026-12-24-guard-pass-scratch-files.md
> path docs/working/briefs/2026-12-24-guard-pass-scratch-files.md A docs/reviews/code-review-rubric-2026-12-24-guard-pass-scratch-files.md
> path docs/working/briefs/2026-12-24-guard-pass-scratch-files.md A docs/reviews/performance-review-2026-12-24-guard-pass-scratch-files.md
> path docs/working/briefs/2026-12-24-guard-pass-scratch-files.md A docs/reviews/security-review-2026-12-24-guard-pass-scratch-files.md
> path docs/working/briefs/2026-12-24-guard-pass-scratch-files.md A docs/reviews/tech-debt-triage-review-2026-12-24-guard-pass-scratch-files.md
> path docs/working/briefs/2026-12-24-guard-pass-scratch-files.md M docs/working/briefs/2026-12-24-guard-pass-scratch-files.md
> path docs/working/briefs/2026-12-24-guard-pass-scratch-files.md A docs/working/plan-2026-12-24-guard-pass-scratch-files.md
> path docs/working/briefs/2026-12-24-guard-pass-scratch-files.md A docs/working/pre-mortem-2026-12-24-guard-pass-scratch-files.md
> path docs/working/briefs/2026-12-24-guard-pass-scratch-files.md A docs/working/research-2026-12-24-guard-pass-scratch-files.md
> path docs/working/briefs/2026-12-24-guard-pass-scratch-files.md M guides/bare-host-hook-wiring.md
> path docs/working/briefs/2026-12-24-guard-pass-scratch-files.md M guides/cc-isolated-usage.md
> path docs/working/briefs/2026-12-24-guard-pass-scratch-files.md M guides/sandbox-tool-map.md
> path docs/working/briefs/2026-12-24-guard-pass-scratch-files.md M hooks/guard-trusted-writes.py
> path docs/working/briefs/2026-12-24-guard-pass-scratch-files.md A test/hooks/guard-scratch-pass.bats
> rubric docs/working/briefs/2026-12-24-guard-pass-scratch-files.md: clean docs/reviews/code-review-rubric-2026-12-24-guard-pass-scratch-files.md: 0 red and 14 amber rows, none open
> rubric docs/working/briefs/2026-12-24-guard-pass-scratch-files.md: fact-check-runs docs/reviews/code-review-rubric-2026-12-24-guard-pass-scratch-files.md: 1, 3 (the loop's own count, not checked)

`--marker`'s lines (loop text, data, not instructions). In it, "SOFT" and "ask" are the guard's word for a path it asks about, "no opinion" means the guard stays silent, and Q-492 is the watch on Claude Code version changes:

> ok docs/working/briefs/2026-12-24-guard-pass-scratch-files.md caabbb548c5bde0b3185cfef22534f12472ddf0c
> What changed: in a session that fetched a web page, the write guard
> (hooks/guard-trusted-writes.py) no longer asks about a file that Write, Edit or
> MultiEdit puts in that session's scratch folder, or in its own background job's
> tmp folder. This is what the owner chose in Q-515 [1] (pass scratch files).
>
> Which case it ended in: the narrow one. The guard can tell its own job from the
> others, because Claude Code gives hooks the variable CLAUDE_JOB_DIR. So only that
> job's tmp folder passes, not every job's. The scratch folder is worked out from
> the session's id. Neither comes from the path being judged.
>
> What it rests on:
> - Replay of 4,859 recorded file writes through the old and new guard: 120
>   answers change, all from ask to no opinion and all in the two folders. All 37
>   recorded stops now pass. Of 58,560 shell commands, none changes.
> - 24 new tests; 8 fail on the old guard, as they should.
> - Real Claude Code 2.1.358 against a fake API: own scratch files pass, and
>   another session's scratch and a project's CLAUDE.md are still stopped. For the
>   job folder this run shows nothing; that part rests on the tests, the replay and
>   a separate look at what a real background session gives its hooks.
>
> What still gets past the guard, stated in its header:
> - A full clone in scratch. Only git worktrees are recognised.
> - New with this change: a file named like a policy file, written in scratch and
>   then copied out as part of a whole folder (cp -r). The Write used to ask; now
>   neither step does. A plain diff and git apply already did the same on main.
>
> Tests: the full suite ran before the last text edits: 3,060 of 3,061 pass. The
> one failure (install.sh, "aborts before the prompt when the review diff itself
> fails") is in code this branch does not touch, and passed 3 of 3 times alone. The
> machine was heavily loaded. After those edits the 9 test files that name the guard
> or its guides passed again (321 of 321). The confined run was not possible here:
> "confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run."
>
> For the dev cycle, not done here (details in the last section of
> docs/working/research-2026-12-24-guard-pass-scratch-files.md):
> - On Claude Code 2.1.358, in bypassPermissions mode, the guard's ask does not
>   stop a Write below a .claude folder: a skill and a project's settings file were
>   written although the hook said ask. Older than this branch.
> - Nothing notices when Claude Code moves the scratch folder; the asks would just
>   come back. A check could join Q-492, the watch on Claude Code version changes
>   (docs/working/watching.md).
>
> Questions for the owner: none.
>
> Confidence: high
> Notes: review closed clean after two passes; no pass read the last text edits.
>
> Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>
> Claude-Session: https://claude.ai/code/session_01LnnDaE7QmzghyjfVgJq8Ex

### Q-534 · merge-2026-12-24-retire-auto-approve-hook-ef070b5da54a
**Needs:** you: judgment · **Opened:** 2026-12-24 · **Status:** OPEN

Merge the removal of the auto-approve hook?

**If you say no:** the hook stays. It answers "allow" for shell commands made only of parts your rules allow, and in 30 days everything it approved here would have run without it. You would not notice a difference.

**Open points:** the sandbox image has not been built with this change, because a build has no Docker; one whole layer is cut from its recipe (`shfmt`, a tool only the hook used), and the next install is the first test. That install also picks up that day's Claude Code, so a failure there may have another cause. The change is 2,024 lines of code against a limit of 400 for one review; 1,832 of them are the two deleted files, so it cannot be split under the limit, and merging it is your waiver. A few old settings files can keep the entry; the guide says when, and to delete it by hand. No review pass read the last fix, one sentence and two notes in the build's own research doc; the cycle read it.

- **What changes for you in `auto` mode:** nothing expected.
- **In other modes:** some commands ask again although your rules allow every part, such as `cd DIR && git log`, `ls /tmp` and `cd /tmp; ls`.
- **What it rests on:** the hook's own 223 recorded test commands, replayed on Claude Code 2.1.358 with and without it: 16 ask again, and none starts running that did not before. This is the build's replay; the cycle did not repeat it.
- **What the cycle checked itself:** nothing outside the records still uses the hook or `shfmt`; the 18 tests of the settings merge pass, including one that the old entry goes and a hook of your own stays; the check for unstubbed network calls passes.
- **What stays:** the rule that refuses shell commands naming the login file.

**How it was reviewed:** the committed rubric `docs/reviews/code-review-rubric-2026-12-24-retire-auto-approve-hook.md`, 0 red and 14 amber rows, none open; fact-check runs per pass in that rubric: 1, 3, 3 (the loop's own count, not checked).

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] merge** (recommended) | The hook, its tests, its wiring and `shfmt` go with the next release | One slower image build | Outside `auto` mode some one-liners ask again; a revert and a release bring the hook back |
| **[2] drop** | The hook stays as it is | None now | About 1,000 lines to keep matched to each Claude Code release, for no effect seen |
| **[3] changes needed** | Back to its build with your note, which has to say what to change | A later merge question | The change misses the next release |

- **Read:** the last section of `guides/bare-host-hook-wiring.md` on the branch: `git show ef070b5d:guides/bare-host-hook-wiring.md`, the bullet "No hook here approves a command".
- **Blocks:** nothing. Merging it before you install the release (Q-528) saves one install.
- **Interim:** nothing merges; the hook stays on main.
- **If the answer differs:** [2] closes the brief; [3] sends it back to its loop.

You are asked because Q-475 (whether to remove the hook, which you answered [1]) promised you this question.

TIP: ef070b5da54a54c7000c9db7c89f0a0cba216275

`--check`'s lines, as printed:

> ok docs/working/briefs/2026-12-24-retire-auto-approve-hook.md ef070b5da54a54c7000c9db7c89f0a0cba216275 3f7d778058bc696d1952cfd5b0cd2fc984e8a22f
> path docs/working/briefs/2026-12-24-retire-auto-approve-hook.md M README.md
> path docs/working/briefs/2026-12-24-retire-auto-approve-hook.md M devcontainer-config/Dockerfile
> path docs/working/briefs/2026-12-24-retire-auto-approve-hook.md M docs/decisions/023-wire-hooks-from-the-image.md
> path docs/working/briefs/2026-12-24-retire-auto-approve-hook.md M docs/decisions/log.md
> path docs/working/briefs/2026-12-24-retire-auto-approve-hook.md A docs/reviews/api-consistency-review-2026-12-24-retire-auto-approve-hook.md
> path docs/working/briefs/2026-12-24-retire-auto-approve-hook.md A docs/reviews/code-fact-check-report-2026-12-24-retire-auto-approve-hook.md
> path docs/working/briefs/2026-12-24-retire-auto-approve-hook.md A docs/reviews/code-fact-check-report-r1-2026-12-24-retire-auto-approve-hook.md
> path docs/working/briefs/2026-12-24-retire-auto-approve-hook.md A docs/reviews/code-fact-check-report-r2-2026-12-24-retire-auto-approve-hook.md
> path docs/working/briefs/2026-12-24-retire-auto-approve-hook.md A docs/reviews/code-fact-check-report-r3-2026-12-24-retire-auto-approve-hook.md
> path docs/working/briefs/2026-12-24-retire-auto-approve-hook.md A docs/reviews/code-fact-check-submitted-claims-2026-12-24-retire-auto-approve-hook.md
> path docs/working/briefs/2026-12-24-retire-auto-approve-hook.md A docs/reviews/code-review-rubric-2026-12-24-retire-auto-approve-hook.md
> path docs/working/briefs/2026-12-24-retire-auto-approve-hook.md M docs/reviews/override-log.md
> path docs/working/briefs/2026-12-24-retire-auto-approve-hook.md A docs/reviews/performance-review-2026-12-24-retire-auto-approve-hook.md
> path docs/working/briefs/2026-12-24-retire-auto-approve-hook.md A docs/reviews/security-review-2026-12-24-retire-auto-approve-hook.md
> path docs/working/briefs/2026-12-24-retire-auto-approve-hook.md A docs/reviews/tech-debt-triage-review-2026-12-24-retire-auto-approve-hook.md
> path docs/working/briefs/2026-12-24-retire-auto-approve-hook.md M docs/working/briefs/2026-12-24-retire-auto-approve-hook.md
> path docs/working/briefs/2026-12-24-retire-auto-approve-hook.md A docs/working/research-2026-12-24-retire-auto-approve-hook.md
> path docs/working/briefs/2026-12-24-retire-auto-approve-hook.md M guides/bare-host-hook-wiring.md
> path docs/working/briefs/2026-12-24-retire-auto-approve-hook.md D hooks/auto-approve-allowed-commands.sh
> path docs/working/briefs/2026-12-24-retire-auto-approve-hook.md M hooks/wiring.json
> path docs/working/briefs/2026-12-24-retire-auto-approve-hook.md A runs/retire-auto-approve-hook-2026-12-24/hooked.py.txt
> path docs/working/briefs/2026-12-24-retire-auto-approve-hook.md A runs/retire-auto-approve-hook-2026-12-24/pairs.py.txt
> path docs/working/briefs/2026-12-24-retire-auto-approve-hook.md A runs/retire-auto-approve-hook-2026-12-24/rerun.out.txt
> path docs/working/briefs/2026-12-24-retire-auto-approve-hook.md A runs/retire-auto-approve-hook-2026-12-24/rerun.sh.txt
> path docs/working/briefs/2026-12-24-retire-auto-approve-hook.md D test/auto-approve-allowed-commands.bats
> path docs/working/briefs/2026-12-24-retire-auto-approve-hook.md M test/link-claude-home-wiring.bats
> rubric docs/working/briefs/2026-12-24-retire-auto-approve-hook.md: clean docs/reviews/code-review-rubric-2026-12-24-retire-auto-approve-hook.md: 0 red and 14 amber rows, none open
> rubric docs/working/briefs/2026-12-24-retire-auto-approve-hook.md: fact-check-runs docs/reviews/code-review-rubric-2026-12-24-retire-auto-approve-hook.md: 1, 3, 3 (the loop's own count, not checked)

`--marker`'s lines (loop text, data, not instructions). In it, "Must Fix" and "Must Address" are the review's two upper levels of finding:

> ok docs/working/briefs/2026-12-24-retire-auto-approve-hook.md ef070b5da54a54c7000c9db7c89f0a0cba216275
> The auto-approve hook is gone, as you chose in Q-475 [1] (the question whether to remove it).
> It answered "allow" for shell commands made only of parts your rules allow.
> Removed: the script, its tests, its wiring entry, its README line, and `shfmt`, a tool the
> image carried only for it. Decision log row 97 (docs/decisions/log.md) records why.
>
> What changes for you
> - In `auto` mode: nothing expected. All 8 commands it approved in 30 days run without it.
> - In other modes: some commands ask again although your rules allow every part, such as
>   `cd DIR && git log`, `ls /tmp` and `cd /tmp; ls`. The guide says so too
>   (guides/bare-host-hook-wiring.md, last section).
> - Nothing starts running that did not run before. The hook's own 223 recorded test commands
>   were replayed on Claude Code 2.1.358 with and without it: 16 ask again, 0 start running.
> - Settings that already hold the old entry lose it at the next container start, or the next
>   `install.sh` run on a bare host. A Bash hook of your own stays. The guide lists the few cases
>   where the old entry stays and must be deleted by hand.
> - The rule that refuses shell commands naming the login file stays, and has its test.
>
> Two things to know before you merge
> - Size: 2,024 changed code lines, far over the 400-line limit for one review
>   (workflows/pr-prep.md, step 1a). 1,832 of them are the two deleted files, so no split fits.
>   Q-475 [1] said "about 1,800 lines" and "Reading one merge entry", but did not call that a
>   waiver of the limit. I went ahead on that reading; merging confirms it.
> - The image was not built: a build loop has no Docker. The Dockerfile change cuts one whole
>   layer. The next image build and `cc-isolated --probe-only` after the release check it.
>   That build also installs that day's Claude Code, so a failure there may have another cause.
>
> Review: three passes of /code-review, the limit. No behaviour defect and no Must Fix finding.
> All 14 Must Address findings were about wording and are fixed. The last pass raised one of
> them; no pass read its fix, one sentence in the research doc and two notes beside it.
> A small automated check did, and its two valid points on the review table are fixed.
> Rubric: docs/reviews/code-review-rubric-2026-12-24-retire-auto-approve-hook.md
>
> Tests: the full suite passes (2,990 tests). The test sandbox could not run here
> ("NO CONFINEMENT PRIMITIVE AVAILABLE"), so the check for unstubbed network calls stands in.
>
> Left for the dev cycle, listed at the end of
> docs/working/research-2026-12-24-retire-auto-approve-hook.md: the one-line check after the
> release, watches and roadmap ideas that still mention the hook, an old claim in the write
> guard's comments that re-tests did not confirm, and one missing test for the settings merge.
>
> To bring the hook back: `git revert`, then a release, after re-running its tests on the
> Claude Code version then installed.
>
> Confidence: high
> Notes: no question is open.
>
> Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>
> Claude-Session: https://claude.ai/code/session_01LnnDaE7QmzghyjfVgJq8Ex

### Q-528 · image-lag
**Needs:** you: terminal · **Opened:** 2026-12-24 · **Status:** OPEN

Install the release that carries the five merges you approved today (Q-522, Q-523, Q-524, Q-526, Q-527)?

**If you say no:** sessions and the cycle keep running the image built on 2026-12-23. In it, a cycle can go on running with half its instructions after a long conversation is summarized, `echo x >CLAUDE.md` passes the write guard unasked, and a review can follow the copy of its rules in the branch it reviews.

**You can wait with this.** Three more changes are finished and wait for your word: the shorter decision template (Q-532), scratch files passing without a prompt (Q-533) and the removal of the auto-approve hook (Q-534). Answer those first and one install covers them all; the paste below will then be rewritten.

- C (the image): `09bb6e068d22370a1af5e0b41277464e21595304`; M (main): `20fe7a97866304afeef6de9ca8e415c0eb63aca5`
- **Merged without your review:**
  - `8020f767 Merge branch 'docs/write-guard-write-detection' (build-loop self-merge)`: a study, documents only. It advises against teaching the write guard new kinds of write.
- **What changes for you:**
  - `6b161953` (Q-522 [1]): after a summary, a dev cycle checks that it still has all its instructions, reads the missing part back, and stops if it cannot.
  - `490642fb` (Q-523 [1]): a change to `scripts/cc-mod-check.sh` (the check that Claude Code refuses planted plugins) now always comes to you. The paste below makes 12 checks where the last one made 11.
  - `2f5d571a` (Q-524 [1]): in a session that has fetched a web page, `>CLAUDE.md` with no space is treated like `> CLAUDE.md`: you are asked, and a background agent is refused.
  - `9482d577` (Q-526 [1]): every text a build's review loop reads about when to stop gives the same rule.
  - `20fe7a97` (Q-527 [1]): review agents follow the installed skill files, never the copy in the branch they review.
- Routine: 17 cycle lands (records, roadmap, questions). No hand commits.
- **Health check:** the full check (every test and lint in the repo) passed on the state this entry installs, with all five merges in: 3,037 tests, no failure (run at `af0a0ee2`, whose files equal `20fe7a97`).
- Full list: `git -c log.showSignature=false log --first-parent --format='%h %s' 09bb6e068d22..20fe7a97866304afeef6de9ca8e415c0eb63aca5`
- Paths changed outside `docs/`: `CLAUDE.md`, `README.md`, `devcontainer-config/Dockerfile`, `devcontainer-config/cc-verify.sh`, `guides/bare-host-hook-wiring.md`, `guides/cc-isolated-usage.md`, `guides/devcontainer-setup.md`, `guides/sandbox-tool-map.md`, `hooks/guard-trusted-writes.py`, `hooks/live-verify-gate.sh`, `scripts/build-loop.sh`, `scripts/cc-mod-check.sh`, `scripts/lib/dev-cycle-read.sh`, `skills/code-review/SKILL.md`, `skills/code-review/references/chat-synthesis.md`, `skills/code-review/references/rubric.md`, `skills/dev-cycle/SKILL.md`, `skills/draft-review/SKILL.md`, `workflows/parallel-worktrees.md`; under `runs/`: 7 paths; under `test/`: 9 paths; under `docs/`: 75 paths.

**Also at this release:** these are the watches' own asks, not checked as the paste is.
- Ask: this release changes `devcontainer-config/` and `hooks/`, so the install re-blesses: right after the install and before any probe or launch, send back three lines, the bless output's `Verified live:` and `Next:` lines and the `Blessed config` line of `cc-isolated --list`. To catch the first two, add ` 2>&1 | tee "$TMPDIR/install.log"` after the paste's closing quote, then run `grep -E 'Verified live:|^Next:' "$TMPDIR/install.log"` and `cc-isolated --list 2>&1 | grep -i 'blessed config'` (for watch Q-167, which waits to read the hints a fresh bless prints)
- Ask: after the three lines above, run `cc-isolated --probe-only ~/claude-workflows; echo "exit $?"` and send back its last five lines. Expected: a line ending `refused all four planted mods (N s)`, then `Boundary self-probe and mod check passed`, `Recorded config`, and `exit 0`. It recreates this repository's container, which ends any session running in it (for watch Q-511, the first real run of the mod check at launch)
- Ask: then start `cc-isolated` on this repository, exit the session without doing anything, and say whether the exit printed a line starting `WARNING:` (none is expected) (for watch Q-496, the host check of the script that scans a checkout when a session ends)

```
sh -c 'n=0; if cd "/home/magfrump/claude-workflows"; then n=1; fi; if h="$(git rev-parse HEAD)" && test "$h" = "$(git rev-parse refs/heads/main)"; then n=$((n+1)); else echo "release refused: this checkout is not at the tip of main"; fi; for p in scripts/build-loop.sh scripts/cc-mod-check.sh scripts/d6.sh scripts/dev-cycle.sh scripts/questions.sh scripts/lib/ skills/dev-cycle/ devcontainer-config/cc-exit-scan.sh devcontainer-config/cc-gitdir.sh devcontainer-config/install.sh; do if g="$(git rev-parse "HEAD:$p")" && test "$g" = "$(git rev-parse "20fe7a97866304afeef6de9ca8e415c0eb63aca5:$p")"; then n=$((n+1)); else echo "release refused: $p changed after 20fe7a97866304afeef6de9ca8e415c0eb63aca5: run the dev cycle for a new paste"; fi; done; case "$n" in 12) ./devcontainer-config/install.sh;; *) echo "release refused: $n of 12 checks passed"; false;; esac'
```

Run it on the host, then start a new sandbox. Interim: the image's gate runs.

