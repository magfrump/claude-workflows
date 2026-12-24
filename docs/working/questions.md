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
| [Q-475](#q-475--auto-approve-hook-keep-retire-or-narrow) | you: judgment | Remove the auto-approve hook, now that everything it approved here in 30 days runs without it? | 2026-12-14 |
| [Q-479](#q-479--blocked-2026-12-15-no-workflow-baseline-arm-1) | you: judgment | Brief 2026-12-15-no-workflow-baseline-arm's build loop asks: should the no-workflow baseline arm go ahead a... | 2026-12-15 |
| [Q-515](#q-515--write-guard-ask-on-scratch-files) | you: judgment | Let the write guard pass scratch files without asking you? | 2026-12-23 |
| [Q-521](#q-521--git-exec-state-c51499c51ba08f0e) | you: judgment | Accept today's git hooks and program-running git settings, in this checkout and the repositories inside it,... | 2026-12-23 |
| [Q-522](#q-522--merge-gate-2026-12-23-dev-cycle-skill-read-back-af58aa1d7379) | you: judgment | Merge the rule that makes a dev cycle notice when its own instructions were cut short, and read the rest back? | 2026-12-23 |
| [Q-523](#q-523--merge-gate-2026-12-23-mod-check-gate-code-98e25b295a82) | you: judgment | Merge the change that sends every future edit of the planted-plugin check to you for review? | 2026-12-23 |
| [Q-524](#q-524--merge-2026-12-23-guard-redirect-no-space-add1b4ac6f4b) | you: judgment | Merge the fix that makes the write guard notice `echo x >CLAUDE.md`, with no space after the `>`? | 2026-12-23 |
| [Q-525](#q-525--blocked-2026-12-23-dd-trim-display-template-1) | you: judgment | Brief 2026-12-23-dd-trim-display-template's build loop asks: one of five test prompts came out worse on the... | 2026-12-23 |
| [Q-526](#q-526--merge-gate-2026-12-23-review-loop-exit-texts-6065a5369de4) | you: judgment | Merge three small wording fixes, so that every text a review loop reads about when to stop gives the same r... | 2026-12-23 |
| [Q-527](#q-527--merge-2026-12-23-review-briefs-installed-skills-94e21ad152d2) | you: judgment | Merge the rule that review agents follow the installed skill files, never the copy in the branch they review? | 2026-12-24 |
| [Q-458](#q-458--first-open-wiring-host-check) | you: terminal | Run the first-open check's one host check, now that its wiring has merged (Q-453 [1], merge 29eb7c4b)? | 2026-12-14 |
| [Q-472](#q-472--lite-review-strict-mcp-host-check) | you: terminal | Run one command to confirm that `--strict-mcp-config` keeps your account's MCP connectors out of a headless... | 2026-12-14 |
| [Q-517](#q-517--sni-proxy-host-check) | you: terminal | Run one check of the new network proxy through the real firewall, after the next release (Q-495, the releas... | 2026-12-23 |
<!-- index:end -->

## Open

### Q-527 · merge-2026-12-23-review-briefs-installed-skills-94e21ad152d2
**Needs:** you: judgment · **Opened:** 2026-12-24 · **Status:** OPEN

Merge the rule that review agents follow the installed skill files, never the copy in the branch they review?

**If you say no:** a branch that edits a review skill can go on changing the rules of its own review. No branch is known to have done so.

**Open points:** when a skill has no installed copy, a reviewer may still follow the branch's file; the review then says so in one line, but no script checks that line ([3] if you want such a review refused). The build loop's own prompt still points loops at their branch's copy of the severity rules; the loop left that out on purpose, and it is on the roadmap ([3] if you want it in this change). No review pass read the last fix, commit 6b18ca92 (2 lines added and 1 removed: one clause in the draft-review skill and its test) ([3]). You are asked because the cycle record says the change edits skill files.

- **What was happening:** the loop counted 2,174 review agents started in 30 days. 126 of them were pointed at a branch's own skill files, by 13 builds. The likeliest cause is the old wording, which offered both copies.
- **What changes:** the code-review and draft-review skills each get one section that says which copy to follow. A project's own `docs/` files are still read from the project.
- **A side effect:** reviewers follow the rules of the last release, not of main, until you install the next one.

**How it was reviewed:** the committed rubric `docs/reviews/code-review-rubric-2026-12-23-review-briefs-installed-skills.md`, 0 red and 18 amber rows, none open; fact-check runs per pass in that rubric: 1, 3, 3 (the loop's own count, not checked).

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] merge** (recommended) | From the next release, a branch cannot change its own reviewers' rules | None beyond the release | Reviewers may miss a rule that is on main but not installed yet; one `git revert` undoes it |
| **[2] drop** | Reviewers keep picking either copy | None | A branch that loosens a review rule could be reviewed by the loosened rule |
| **[3] changes needed** | The build runs again; a bare [3] asks for all three open points | A later merge question, and your word for one review pass past the limit of three | The fix misses the next release |

- **Read:** `git diff refs/heads/main...94e21ad1 -- skills`; the section "Which copy an agent follows" is the rule.
- **Blocks:** the roadmap item on the loop prompt and three smaller texts with the same fault.
- **Interim:** nothing merges, and a review may still use either copy.
- **If the answer differs:** [2] closes the brief; [3] sends it back to its loop.

`skills/code-review/SKILL.md` and `skills/draft-review/SKILL.md` are texts that steer sessions, which a build may not merge by itself.

TIP: 94e21ad152d2bb64b2b154a238b8479e6fab95bb

`--check`'s lines, as printed:

> ok docs/working/briefs/2026-12-23-review-briefs-installed-skills.md 94e21ad152d2bb64b2b154a238b8479e6fab95bb 4d4947a8cebfc4e273e6c77ea5f88f1400c81757
> path docs/working/briefs/2026-12-23-review-briefs-installed-skills.md A docs/reviews/api-consistency-review-2026-12-23-review-briefs-installed-skills.md
> path docs/working/briefs/2026-12-23-review-briefs-installed-skills.md A docs/reviews/code-fact-check-report-2026-12-23-review-briefs-installed-skills.md
> path docs/working/briefs/2026-12-23-review-briefs-installed-skills.md A docs/reviews/code-fact-check-report-r1-2026-12-23-review-briefs-installed-skills.md
> path docs/working/briefs/2026-12-23-review-briefs-installed-skills.md A docs/reviews/code-fact-check-report-r2-2026-12-23-review-briefs-installed-skills.md
> path docs/working/briefs/2026-12-23-review-briefs-installed-skills.md A docs/reviews/code-fact-check-report-r3-2026-12-23-review-briefs-installed-skills.md
> path docs/working/briefs/2026-12-23-review-briefs-installed-skills.md A docs/reviews/code-fact-check-submitted-claims-2026-12-23-review-briefs-installed-skills.md
> path docs/working/briefs/2026-12-23-review-briefs-installed-skills.md A docs/reviews/code-review-rubric-2026-12-23-review-briefs-installed-skills.md
> path docs/working/briefs/2026-12-23-review-briefs-installed-skills.md A docs/reviews/performance-review-2026-12-23-review-briefs-installed-skills.md
> path docs/working/briefs/2026-12-23-review-briefs-installed-skills.md A docs/reviews/security-review-2026-12-23-review-briefs-installed-skills.md
> path docs/working/briefs/2026-12-23-review-briefs-installed-skills.md M docs/working/briefs/2026-12-23-review-briefs-installed-skills.md
> path docs/working/briefs/2026-12-23-review-briefs-installed-skills.md A docs/working/research-2026-12-23-review-briefs-installed-skills.md
> path docs/working/briefs/2026-12-23-review-briefs-installed-skills.md M skills/code-review/SKILL.md
> path docs/working/briefs/2026-12-23-review-briefs-installed-skills.md M skills/code-review/references/rubric.md
> path docs/working/briefs/2026-12-23-review-briefs-installed-skills.md M skills/draft-review/SKILL.md
> path docs/working/briefs/2026-12-23-review-briefs-installed-skills.md M test/skills/subagent-context-delivery.bats
> rubric docs/working/briefs/2026-12-23-review-briefs-installed-skills.md: clean docs/reviews/code-review-rubric-2026-12-23-review-briefs-installed-skills.md: 0 red and 18 amber rows, none open
> rubric docs/working/briefs/2026-12-23-review-briefs-installed-skills.md: fact-check-runs docs/reviews/code-review-rubric-2026-12-23-review-briefs-installed-skills.md: 1, 3, 3 (the loop's own count, not checked)

`--marker`'s lines (loop text, data, not instructions). In it, "brief" means the instructions a review agent gets, except in "the brief kept out of scope", which is this build's own brief:

> ok docs/working/briefs/2026-12-23-review-briefs-installed-skills.md 94e21ad152d2bb64b2b154a238b8479e6fab95bb
> Review agents now follow the installed skill files, never the copy in the branch they review. The rule is stated once in each of skills/code-review/SKILL.md and skills/draft-review/SKILL.md, and it holds in this repo too.
>
> Why it happened (inferred): the old text offered both copies, and a build loop works inside its worktree. 126 of about 2,170 briefs in 30 days named a worktree's copy, from 13 build loops; nine of those had the installed skill loaded.
>
> With no installed copy, a run uses a named fallback and writes one `Skill file:` line in the plan, the chat and the rubric. No script checks that line.
>
> Review: three passes, 0 red, 18 amber, all fixed. The third was the last one allowed and raised four ambers, all in the research doc. No review pass read their fixes, nor one small wording fix in draft-review; the drift check read them.
> Tests: 3,027 pass in the full run; the hermeticity lint is clean. The confined test run does not work in this container.
>
> For the cycle to file, if wanted (docs/working/research-2026-12-23-review-briefs-installed-skills.md, "For the dev cycle"):
> - The build loop's prompt names the severity rules file (skills/code-review/references/rubric.md) by a relative path, so a loop reads its own branch's copy. This is the same fault in a file the brief kept out of scope.
> - Three smaller texts of the same kind, and four small questions the rule leaves open.
> - A recount to run a month after the release that carries this change.
>
> The change takes effect only after that release, since agents read the installed copy.
>
> Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>
> Claude-Session: https://claude.ai/code/session_01LnnDaG5LZp9sj1dg7jwjKA

### Q-526 · merge-gate-2026-12-23-review-loop-exit-texts-6065a5369de4
**Needs:** you: judgment · **Opened:** 2026-12-23 · **Status:** OPEN

Merge three small wording fixes, so that every text a review loop reads about when to stop gives the same rule?

**If you say no:** three texts keep the old advice. A build's review loop may stop one pass early, or not know that it is allowed to finish.

**Open points:** one known gap ships: the prompt that build loops get does not mention the written decision a loop makes when its third and last review pass still leaves something open. A loop that reads the prompt strictly would stop and ask you, never skip a review ([3]). The full test suite did not run on this branch; four suites did, 73 tests, all passing ([3]). You are asked because the change edits gate code (`scripts/build-loop.sh`, the script that starts and merges builds).

- **What changes:** the review skill's advice on its "next action" line, one sentence of the prompt every build loop gets, and one sentence of the workflow for parallel tasks. Each now points to the stopping rules in `workflows/review-fix-loop.md` and does not repeat them.
- **What does not:** the stopping rules themselves, and every line of the script that runs. The script's one changed line is prompt text.

**What an attacker would want here:** nothing new that I can see: no text from outside reaches a session through these sentences.

**How it was reviewed:** the committed rubric `docs/reviews/code-review-rubric-2026-12-23-review-loop-exit-texts.md`, 0 red and 5 amber rows, none open; fact-check runs per pass in that rubric: 1, 3, 3 (the loop's own count, not checked).

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] merge** (recommended) | Build loops read one stopping rule from the next release on | None beyond the release | A loop may stop and ask you where it could have gone on; one `git revert` undoes it |
| **[2] drop** | The old wording stays | None | Loops go on reading two rules that disagree |
| **[3] changes needed** | The build runs again; a bare [3] asks for the missing decision to be named in the prompt, and for a full test run | A later merge question | The fix misses the next release |

- **Read:** `git diff refs/heads/main...6065a536 -- scripts skills workflows`, three short hunks.
- **Blocks:** nothing.
- **Interim:** nothing merges, and loops read the old wording.
- **If the answer differs:** [2] closes the brief; [3] sends it back to its loop.

This branch, Q-523 (the planted-plugin check as gate code) and Q-524 (the write guard's missing space) all add rows to `docs/reviews/override-log.md`. The merge gate joins that file's rows by itself, so any order should work.

Three of the paths need a note. `scripts/build-loop.sh` is gate code, which a build may never merge by itself. `skills/code-review/references/chat-synthesis.md` and `workflows/parallel-worktrees.md` are texts that steer sessions.

TIP: 6065a5369de47f809f4836ffa2cc8e3684735ac0

`--check`'s lines, as printed:

> ok docs/working/briefs/2026-12-23-review-loop-exit-texts.md 6065a5369de47f809f4836ffa2cc8e3684735ac0 b7ac93fb3ec5c0ef98fbc0ec91185602aef32765
> path docs/working/briefs/2026-12-23-review-loop-exit-texts.md A docs/reviews/api-consistency-review-2026-12-23-review-loop-exit-texts.md
> path docs/working/briefs/2026-12-23-review-loop-exit-texts.md A docs/reviews/code-fact-check-report-2026-12-23-review-loop-exit-texts.md
> path docs/working/briefs/2026-12-23-review-loop-exit-texts.md A docs/reviews/code-fact-check-report-r1-2026-12-23-review-loop-exit-texts.md
> path docs/working/briefs/2026-12-23-review-loop-exit-texts.md A docs/reviews/code-fact-check-report-r2-2026-12-23-review-loop-exit-texts.md
> path docs/working/briefs/2026-12-23-review-loop-exit-texts.md A docs/reviews/code-fact-check-report-r3-2026-12-23-review-loop-exit-texts.md
> path docs/working/briefs/2026-12-23-review-loop-exit-texts.md A docs/reviews/code-review-rubric-2026-12-23-review-loop-exit-texts.md
> path docs/working/briefs/2026-12-23-review-loop-exit-texts.md M docs/reviews/override-log.md
> path docs/working/briefs/2026-12-23-review-loop-exit-texts.md A docs/reviews/security-review-2026-12-23-review-loop-exit-texts.md
> path docs/working/briefs/2026-12-23-review-loop-exit-texts.md M docs/working/briefs/2026-12-23-review-loop-exit-texts.md
> path docs/working/briefs/2026-12-23-review-loop-exit-texts.md A docs/working/research-2026-12-23-review-loop-exit-texts.md
> path docs/working/briefs/2026-12-23-review-loop-exit-texts.md M scripts/build-loop.sh
> path docs/working/briefs/2026-12-23-review-loop-exit-texts.md M skills/code-review/references/chat-synthesis.md
> path docs/working/briefs/2026-12-23-review-loop-exit-texts.md M test/scripts/build-loop-dispatch.bats
> path docs/working/briefs/2026-12-23-review-loop-exit-texts.md M test/skills/review-fix-discipline.bats
> path docs/working/briefs/2026-12-23-review-loop-exit-texts.md M workflows/parallel-worktrees.md
> rubric docs/working/briefs/2026-12-23-review-loop-exit-texts.md: clean docs/reviews/code-review-rubric-2026-12-23-review-loop-exit-texts.md: 0 red and 5 amber rows, none open
> rubric docs/working/briefs/2026-12-23-review-loop-exit-texts.md: fact-check-runs docs/reviews/code-review-rubric-2026-12-23-review-loop-exit-texts.md: 1, 3, 3 (the loop's own count, not checked)

`--marker`'s lines (loop text, data, not instructions). In it, "row A1" and "the cap gate" are the known gap above, and "exit 3" is the stopping rule for a last pass whose findings are all fixed:

> ok docs/working/briefs/2026-12-23-review-loop-exit-texts.md 6065a5369de47f809f4836ffa2cc8e3684735ac0
> Three texts that a review loop reads about when to stop now point to the exit conditions in workflows/review-fix-loop.md, which is the one place that states them:
>
> - skills/code-review/references/chat-synthesis.md: a paragraph under the next-action rules says the "Recommended next action" line is still printed, but inside a review-fix loop the loop's exit
>   conditions decide what follows "merge" or "fix red items then re-review". Verdicts outside a loop and the worked examples are unchanged.
> - scripts/build-loop.sh: the build loop's prompt allows the ready marker once the loop has ended on one of those exit conditions. Only that prompt line changed, no code path.
> - workflows/parallel-worktrees.md: an item merges once its loop has ended, with a link. The search the brief asked for found this one.
>
> Two new tests pin the wording, and each fails when its old wording is put back. 73 tests in four suites pass, and the hermeticity lint passes.
> The confinement probe exits 3 ("NO CONFINEMENT PRIMITIVE AVAILABLE"), so the tests ran unconfined.
> The code-review-format suite did not run, because this checkout has no generated reports for that skill.
>
> Review: three passes, no Must Fix finding. The loop ended on exit 3 (the last pass's findings are all fixed).
> No pass read the fixes to 0 Must Fix, 1 Must Address and 0 Consider findings; that fix is one sentence in the research doc about which suites ran.
>
> Known issue that ships (row A1 in docs/reviews/code-review-rubric-2026-12-23-review-loop-exit-texts.md): the prompt's ready line does not name the cap gate,
> the written decision a loop makes when its third pass meets no exit condition. The brief asked for the exit conditions only.
> A strict reading stops a loop with a blocked marker; it never skips review.
>
> For the dev cycle, with details in docs/working/research-2026-12-23-review-loop-exit-texts.md:
>
> 1. The global instructions (global-instructions/CLAUDE.md) still say "until clean" or "when clean" in three places. They are the owner's file and outside the brief, so I left them.
> 2. The rubric line "Loop closed at" is written only after a clean pass, and "clean" is not defined for the other two ways a loop can end.
>    That includes this loop, so its rubric has no such line. This needs its own brief.
> 3. Wording to use if the known issue above ever stops a loop.
>
> Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>
> Claude-Session: https://claude.ai/code/session_01LnnDaG5LZp9sj1dg7jwjKA

### Q-525 · blocked-2026-12-23-dd-trim-display-template-1
**Needs:** you: judgment · **Opened:** 2026-12-23 · **Status:** OPEN

Brief 2026-12-23-dd-trim-display-template's build loop asks: one of five test prompts came out worse on the shortened decision format; measure why, reword at once, or drop the change?

**If you say no:** the build stays parked and the divergent-design workflow (the one for choosing among several options) keeps its long display format. Nothing breaks.

- **What the build did:** it replaced about 80 lines that fix the look of a decision with a short list of what you must be able to find, and one example.
- **What went wrong:** on the job-queue prompt the answer was right and came first, but the comparison of the surviving options was missing. On the old text it was there. The other four prompts passed.
- **Why it cannot tell:** it had one run per prompt, and Claude Code was also newer than in the old runs. My brief allowed a second run only if the edit was not the cause, which nobody could show.

The options are the build loop's own, in its numbers and shortened by me:

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] measure first** (recommended by the loop, and by me) | That prompt runs three times on the old text and three on the new, on the same version. The wording changes only if the new text does worse | This reply; about $3 of runs; a merge question later | Six runs may not separate a small effect from chance |
| **[2] reword first** | A line is added saying that the comparison is always shown, then the three decision prompts run once | This reply; about $1.50; a merge question later | A rule may be added that was not needed, and the cause stays unknown |
| **[3] drop the trim** | The old format stays and the build is closed | This reply | You keep a long template that two of the three decision prompts did well without |

- **Read:** `docs/working/research-2026-12-23-dd-trim-display-template.md` on branch `feat/dd-trim-display-template`, sections "Fixture runs on the new text" and "Open question".
- **Blocks:** the roadmap item "trim the display template".
- **Interim:** main keeps the old text.
- **If the answer differs:** only the wording of that one step and the test reports are redone.

In the loop's text below, tc-dd1 is the job-queue prompt, "step 4" is the workflow's step that shows the decision, and a red or amber finding is a serious or medium one from review:

> ok docs/working/briefs/2026-12-23-dd-trim-display-template.md 89259c63c07482e0dc9e4ece03f7f6a7fcce315c
> How should we settle the one test decision that no longer shows its decision block?
>
> This branch replaces the fixed look of a decision in workflows/divergent-design.md
> (the workflow for choosing among several options) with a short list of what you must
> be able to find, and one plain example. We re-ran its five test prompts once each on
> the new text. All five answers are right, and four pass their checks. The fifth, a
> choice of job queue (test name tc-dd1), opens with a readable recommendation but
> leaves out the block that compares the surviving options, and the short progress lines
> above it. On the old text it printed both.
>
> We do not know why. It may be the new wording, chance, or the newer Claude Code version
> the new runs used. The brief allows a second run only when the cause is not this edit,
> and nothing shows that, so we did not re-run it. In the two other test decisions the new
> block was printed, and it now shows for every option what we expect from it and what the
> stress test changed; before, only the recommended option had that.
>
> Comparison and reports: docs/working/research-2026-12-23-dd-trim-display-template.md,
> sections "Fixture runs on the new text" and "Open question".
>
> | Option | What it means | Cost to you | If it's wrong |
> |---|---|---|---|
> | **[1] Measure first (recommended)** | Run that prompt 3 times on the old text and 3 on the new; reword only if the new text is worse | One reply; about $3 of runs | Six runs may still not separate a small effect from chance |
> | **[2] Reword first** | Add a line saying the block is always shown, then run the 3 decision prompts once | One reply; about $1.50 | We add a rule that may not have been needed, and never learn the cause |
> | **[3] Drop the trim** | The old fixed look stays; the branch is closed | One reply | You keep a long template that two of three runs did not need |
>
> - Blocks: merging this branch. Its last full review and the brief's status line also wait,
>   because the answer may change the text.
> - Interim: main keeps the old text, so nothing is at risk while this waits.
> - If the answer differs: only the wording of step 4 and the test reports are redone.
>
> Confidence: high on what the runs show, low on the cause
> Notes: review pass 1 is done, with no red finding and every amber one fixed or, for one
> commit message, not editable. The failing report is committed as it is.
>
> Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>
> Claude-Session: https://claude.ai/code/session_01LnnDaG5LZp9sj1dg7jwjKA

### Q-524 · merge-2026-12-23-guard-redirect-no-space-add1b4ac6f4b
**Needs:** you: judgment · **Opened:** 2026-12-23 · **Status:** OPEN

Merge the fix that makes the write guard notice `echo x >CLAUDE.md`, with no space after the `>`?

**If you say no:** once a session has fetched a web page, a shell command can still change a `CLAUDE.md` or `AGENTS.md` without asking you, just by leaving out that space.

**Open points:** no reviewer read the last fixes, commit 46bac061 (23 lines added and 19 removed in 6 files: comments, a test's name, a guide row and stored results; the guard's patterns did not change) ([3]). The full test suite last ran before those fixes; after them the build ran the 19 closest test files, 491 tests, all passing ([3]). The guard still misses some ordinary edits, such as a Python script fed on standard input, `perl -i` or `patch`, as main does today; a separate study of that starts now ([3] only if you want it in this change). You are asked because the cycle record says the change edits your record of past failures (`docs/failure-patterns.md`).

- **What you would see:** in a session that has fetched a page, such a command asks you in the main conversation. A background agent is refused at once and told how to go on. Without a fetch, nothing changes.
- **What it costs:** of 59,207 recorded commands, 6 would be newly stopped, and all 6 were about this gap itself. No command got a weaker answer than before.
- **Tried for real:** in Claude Code 2.1.358 with a stand-in for the API, the old guard let the command through and the new one stopped it, for both callers.
- **Also in it:** six entries in the list of past failures, five of them owed by earlier builds, and small corrections to two guides.
- **If you pick [2] on Q-515** (stop the guard's asking altogether), the guard part of this has no effect any more. It is still right to merge for the other answers.

**How it was reviewed:** the committed rubric `docs/reviews/code-review-rubric-2026-12-23-guard-redirect-no-space.md`, 0 red and 10 amber rows, none open; fact-check runs per pass in that rubric: 1, 3, 3 (the loop's own count, not checked).

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] merge** (recommended) | The gap closes in your sessions at the next release | None beyond the release | An agent is stopped now and then over a command that only mentions such a file; one `git revert` undoes it |
| **[2] drop** | The gap stays, and the six records are lost | None | A hostile page could get an instruction file changed unseen by this one spelling |
| **[3] changes needed** | The build runs again; a bare [3] asks for a reviewed pass over the last fixes and a full test run | A later merge question, and your word for one review pass past the limit of three | The fix misses the next release |

- **Read:** `git diff refs/heads/main...add1b4ac -- hooks`; the line that starts `r"|(^|` is the whole change in behaviour.
- **Blocks:** any build that follows from the study of what the guard takes for a write.
- **Interim:** nothing merges; the guard misses this spelling, as it always has.
- **If the answer differs:** [2] closes the brief; [3] sends it back to its loop.

If you also merge Q-523 (the planted-plugin check as gate code), both add rows to `docs/reviews/override-log.md`. The merge gate joins that file's rows by itself, so either order should work.

Self-merge would have refused `docs/failure-patterns.md`.

TIP: add1b4ac6f4b44aa934303b4a040930840b2575b

`--check`'s lines, as printed:

> ok docs/working/briefs/2026-12-23-guard-redirect-no-space.md add1b4ac6f4b44aa934303b4a040930840b2575b 8fe869d8816d2636177dc18984e0d584890b4f8a
> path docs/working/briefs/2026-12-23-guard-redirect-no-space.md M docs/failure-patterns.md
> path docs/working/briefs/2026-12-23-guard-redirect-no-space.md A docs/reviews/api-consistency-review-2026-12-23-guard-redirect-no-space.md
> path docs/working/briefs/2026-12-23-guard-redirect-no-space.md A docs/reviews/code-fact-check-report-2026-12-23-guard-redirect-no-space.md
> path docs/working/briefs/2026-12-23-guard-redirect-no-space.md A docs/reviews/code-fact-check-report-r1-2026-12-23-guard-redirect-no-space.md
> path docs/working/briefs/2026-12-23-guard-redirect-no-space.md A docs/reviews/code-fact-check-report-r2-2026-12-23-guard-redirect-no-space.md
> path docs/working/briefs/2026-12-23-guard-redirect-no-space.md A docs/reviews/code-fact-check-report-r3-2026-12-23-guard-redirect-no-space.md
> path docs/working/briefs/2026-12-23-guard-redirect-no-space.md A docs/reviews/code-fact-check-submitted-claims-2026-12-23-guard-redirect-no-space.md
> path docs/working/briefs/2026-12-23-guard-redirect-no-space.md A docs/reviews/code-review-rubric-2026-12-23-guard-redirect-no-space.md
> path docs/working/briefs/2026-12-23-guard-redirect-no-space.md M docs/reviews/override-log.md
> path docs/working/briefs/2026-12-23-guard-redirect-no-space.md A docs/reviews/performance-review-2026-12-23-guard-redirect-no-space.md
> path docs/working/briefs/2026-12-23-guard-redirect-no-space.md A docs/reviews/security-review-2026-12-23-guard-redirect-no-space.md
> path docs/working/briefs/2026-12-23-guard-redirect-no-space.md M docs/working/briefs/2026-12-23-guard-redirect-no-space.md
> path docs/working/briefs/2026-12-23-guard-redirect-no-space.md A docs/working/research-2026-12-23-guard-redirect-no-space.md
> path docs/working/briefs/2026-12-23-guard-redirect-no-space.md M guides/bare-host-hook-wiring.md
> path docs/working/briefs/2026-12-23-guard-redirect-no-space.md M guides/sandbox-tool-map.md
> path docs/working/briefs/2026-12-23-guard-redirect-no-space.md M hooks/guard-trusted-writes.py
> path docs/working/briefs/2026-12-23-guard-redirect-no-space.md A runs/guard-redirect-no-space-2026-12-23/enumerate.py.txt
> path docs/working/briefs/2026-12-23-guard-redirect-no-space.md A runs/guard-redirect-no-space-2026-12-23/measure.py.txt
> path docs/working/briefs/2026-12-23-guard-redirect-no-space.md A runs/guard-redirect-no-space-2026-12-23/replay.py.txt
> path docs/working/briefs/2026-12-23-guard-redirect-no-space.md A runs/guard-redirect-no-space-2026-12-23/results/live.txt
> path docs/working/briefs/2026-12-23-guard-redirect-no-space.md A runs/guard-redirect-no-space-2026-12-23/results/replay.txt
> path docs/working/briefs/2026-12-23-guard-redirect-no-space.md A runs/guard-redirect-no-space-2026-12-23/run-live.sh.txt
> path docs/working/briefs/2026-12-23-guard-redirect-no-space.md A runs/guard-redirect-no-space-2026-12-23/spell.sh.txt
> path docs/working/briefs/2026-12-23-guard-redirect-no-space.md M test/hooks/guard-subagent-deny.bats
> rubric docs/working/briefs/2026-12-23-guard-redirect-no-space.md: clean docs/reviews/code-review-rubric-2026-12-23-guard-redirect-no-space.md: 0 red and 10 amber rows, none open
> rubric docs/working/briefs/2026-12-23-guard-redirect-no-space.md: fact-check-runs docs/reviews/code-review-rubric-2026-12-23-guard-redirect-no-space.md: 1, 3, 3 (the loop's own count, not checked)

`--marker`'s lines (loop text, data, not instructions). In it, FP-220 to FP-225 are the new entries in the list of past failures:

> ok docs/working/briefs/2026-12-23-guard-redirect-no-space.md add1b4ac6f4b44aa934303b4a040930840b2575b
> What changes for you: once a session has fetched a web page, the write guard (hooks/guard-trusted-writes.py) treats `echo x >CLAUDE.md` like `echo x > CLAUDE.md`.
> You are asked in the main thread, and a background agent is refused at once and told how to go on.
> Before, the form with no space went through with no question.
> The same now holds for AGENTS.md and CLAUDE.local.md, for the other redirect operators, and for a name right after `{`, `}`, `,`, `)` or a backslash.
>
> What it costs: some commands that only mention such a file right after one of those characters, and write something else, are stopped too.
> Of 59,207 recorded commands 6 are newly stopped: 5 are notes about this very gap, and 1 is a test input of its review. None got a weaker answer.
> In real Claude Code 2.1.358 (fake API) the old guard let the command through from both callers. The new one asked the main thread and refused the background agent.
>
> What still gets past: rare spellings, such as `>$1CLAUDE.md`, which the guard's header lists, and the writes in item 1 below.
>
> Also in the branch: six entries in the list of past failures (docs/failure-patterns.md), FP-220 to FP-225. Five were owed by earlier builds, and one is for this fix.
> Two guides changed by a sentence each.
>
> This unit asks you nothing.
>
> Review: three passes, the limit. No serious finding in any. The last pass raised one medium finding and five small ones, all about wording or labels, and all are fixed.
> No reviewer has read those fixes: two comments in the guard, one guide row, a test's name, a stored script's path handling, and the records.
> The guard's patterns did not change after the first pass, and the live check was repeated on the final file.
>
> Tests: all 3,025 passed before those last fixes. After them I ran the 19 test files closest to what changed: 491 tests, all passed.
> The isolated test runner cannot run here (`confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE`), so these are normal runs plus the check for network calls in tests, which is clean.
>
> For the dev cycle to file, since this loop may not edit the roadmap:
> 1. An older gap, which main has too: the guard does not see some ordinary edits as writes, above all a Python script fed on standard input. Such an edit can change a CLAUDE.md with no question.
> It is one medium finding of the first pass, put off because the same pattern also feeds the rules that always refuse, which the brief leaves out.
> 2. After the next release, check that the guard in the image asks about `echo x >CLAUDE.md`.
> Both are under "For the dev cycle" in docs/working/research-2026-12-23-guard-redirect-no-space.md, with what to measure first.
>
> The change reaches your sessions with the next release, not at the merge.
>
> Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>
> Claude-Session: https://claude.ai/code/session_01LnnDaG5LZp9sj1dg7jwjKA

### Q-523 · merge-gate-2026-12-23-mod-check-gate-code-98e25b295a82
**Needs:** you: judgment · **Opened:** 2026-12-23 · **Status:** OPEN

Merge the change that sends every future edit of the planted-plugin check to you for review?

**If you say no:** a build can keep changing `scripts/cc-mod-check.sh` and land it without you. That script decides whether the sandbox image builds and whether a session starts, by checking that Claude Code refuses planted plugins ("mods").

**Open points:** nothing here has run under Docker, so the live check is still owed; your next `cc-isolated --probe-only` after the release settles it ([3] if you want it before the merge). An older gap stays: the lines in `devcontainer-config/Dockerfile` and `devcontainer-config/cc-isolated.sh` that call the check are not protected in the same way ([3]). Three sentences in the build's own working notes changed after the last review pass, and no reviewer read them ([3]). You are asked because the change edits gate code (`scripts/lib/dev-cycle-read.sh`, `scripts/build-loop.sh`, `skills/dev-cycle/SKILL.md`), which never merges without you.

- **What changes for you:** each later change to that script becomes a merge question. The paste you run to install a release makes 12 checks before it installs, where it made 11; the new one refuses if the script is not the version the release notes describe.
- **For builds:** a commit that changes more than the script's comments must say whether it was tested live (a `Live-verified:` line).
- **About the older gap:** the tests already fail if either call goes missing. Protecting the two files as well would cost you a merge question for every change to them, so nobody proposes it.
- **Also in it:** one phrase in the code-review skill, one in the repo's own `CLAUDE.md`, the README, two guides and decision-log row 96 now name the script.
- **Tests:** the build reports the full test suite passing on this branch (3,025 tests).

**How it was reviewed:** the committed rubric `docs/reviews/code-review-rubric-2026-12-23-mod-check-gate-code.md`, 0 red and 8 amber rows, none open; fact-check runs per pass in that rubric: 1, 3, 3 (the loop's own count, not checked).

**What an attacker would want here:** nothing new that I can see. It adds a review and removes none.

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] merge** (recommended) | The script counts as gate code once the next release is installed | One merge question for each later change to the script, which is rare | An extra question now and then; one `git revert` undoes it |
| **[2] drop** | Nothing changes | None | A build could weaken the check and land it unseen; you would notice only in a release's list of changed paths |
| **[3] changes needed** | The build runs again; a bare [3] asks for a reviewed pass over the last wording changes and a proposal for the two calling files. A live check can only come from you | A later merge question | The change misses the next release |

- **Read:** `git diff refs/heads/main...98e25b29 -- scripts hooks skills`; the pattern lines in `scripts/lib/dev-cycle-read.sh` and `hooks/live-verify-gate.sh` are the change.
- **Blocks:** nothing.
- **Interim:** nothing merges. The check itself runs as before.
- **If the answer differs:** [2] closes the brief; [3] sends it back to its loop.

It merges cleanly beside Q-522 (the rule that makes a cycle read back a cut skill), in either order; I tried the two together.

Self-merge would have refused `scripts/build-loop.sh`, `scripts/lib/dev-cycle-read.sh` and `skills/dev-cycle/SKILL.md` (gate code), `CLAUDE.md` and `skills/code-review/SKILL.md` (instruction and prompt files), and `docs/decisions/log.md` (your records).

TIP: 98e25b295a8223e280939ded58ba04da2929db2b

`--check`'s lines, as printed:

> ok docs/working/briefs/2026-12-23-mod-check-gate-code.md 98e25b295a8223e280939ded58ba04da2929db2b 065759f3f41b92afaab50ea354d43ab804d5683b
> path docs/working/briefs/2026-12-23-mod-check-gate-code.md M CLAUDE.md
> path docs/working/briefs/2026-12-23-mod-check-gate-code.md M README.md
> path docs/working/briefs/2026-12-23-mod-check-gate-code.md M devcontainer-config/Dockerfile
> path docs/working/briefs/2026-12-23-mod-check-gate-code.md M devcontainer-config/cc-verify.sh
> path docs/working/briefs/2026-12-23-mod-check-gate-code.md M docs/decisions/log.md
> path docs/working/briefs/2026-12-23-mod-check-gate-code.md A docs/reviews/api-consistency-review-2026-12-23-mod-check-gate-code.md
> path docs/working/briefs/2026-12-23-mod-check-gate-code.md A docs/reviews/code-fact-check-report-2026-12-23-mod-check-gate-code.md
> path docs/working/briefs/2026-12-23-mod-check-gate-code.md A docs/reviews/code-fact-check-report-r1-2026-12-23-mod-check-gate-code.md
> path docs/working/briefs/2026-12-23-mod-check-gate-code.md A docs/reviews/code-fact-check-report-r2-2026-12-23-mod-check-gate-code.md
> path docs/working/briefs/2026-12-23-mod-check-gate-code.md A docs/reviews/code-fact-check-report-r3-2026-12-23-mod-check-gate-code.md
> path docs/working/briefs/2026-12-23-mod-check-gate-code.md A docs/reviews/code-review-rubric-2026-12-23-mod-check-gate-code.md
> path docs/working/briefs/2026-12-23-mod-check-gate-code.md M docs/reviews/override-log.md
> path docs/working/briefs/2026-12-23-mod-check-gate-code.md A docs/reviews/performance-review-2026-12-23-mod-check-gate-code.md
> path docs/working/briefs/2026-12-23-mod-check-gate-code.md A docs/reviews/security-review-2026-12-23-mod-check-gate-code.md
> path docs/working/briefs/2026-12-23-mod-check-gate-code.md A docs/reviews/tech-debt-triage-review-2026-12-23-mod-check-gate-code.md
> path docs/working/briefs/2026-12-23-mod-check-gate-code.md M docs/working/briefs/2026-12-23-mod-check-gate-code.md
> path docs/working/briefs/2026-12-23-mod-check-gate-code.md A docs/working/plan-2026-12-23-mod-check-gate-code.md
> path docs/working/briefs/2026-12-23-mod-check-gate-code.md A docs/working/pre-mortem-2026-12-23-mod-check-gate-code.md
> path docs/working/briefs/2026-12-23-mod-check-gate-code.md A docs/working/research-2026-12-23-mod-check-gate-code.md
> path docs/working/briefs/2026-12-23-mod-check-gate-code.md M guides/cc-isolated-usage.md
> path docs/working/briefs/2026-12-23-mod-check-gate-code.md M guides/devcontainer-setup.md
> path docs/working/briefs/2026-12-23-mod-check-gate-code.md M hooks/live-verify-gate.sh
> path docs/working/briefs/2026-12-23-mod-check-gate-code.md M scripts/build-loop.sh
> path docs/working/briefs/2026-12-23-mod-check-gate-code.md M scripts/cc-mod-check.sh
> path docs/working/briefs/2026-12-23-mod-check-gate-code.md M scripts/lib/dev-cycle-read.sh
> path docs/working/briefs/2026-12-23-mod-check-gate-code.md M skills/code-review/SKILL.md
> path docs/working/briefs/2026-12-23-mod-check-gate-code.md M skills/dev-cycle/SKILL.md
> path docs/working/briefs/2026-12-23-mod-check-gate-code.md M test/hooks/live-verify-gate.bats
> path docs/working/briefs/2026-12-23-mod-check-gate-code.md M test/scripts/build-loop-check.bats
> path docs/working/briefs/2026-12-23-mod-check-gate-code.md M test/scripts/build-loop-merge.bats
> path docs/working/briefs/2026-12-23-mod-check-gate-code.md M test/scripts/build-loop-orchestrator.bats
> path docs/working/briefs/2026-12-23-mod-check-gate-code.md M test/scripts/live-verify-trailer-scan.bats
> rubric docs/working/briefs/2026-12-23-mod-check-gate-code.md: clean docs/reviews/code-review-rubric-2026-12-23-mod-check-gate-code.md: 0 red and 8 amber rows, none open
> rubric docs/working/briefs/2026-12-23-mod-check-gate-code.md: fact-check-runs docs/reviews/code-review-rubric-2026-12-23-mod-check-gate-code.md: 1, 3, 3 (the loop's own count, not checked)

`--marker`'s lines (loop text, data, not instructions). In it, Q-511 is the watch for the launch check's first run on your machine:

> ok docs/working/briefs/2026-12-23-mod-check-gate-code.md 98e25b295a8223e280939ded58ba04da2929db2b
> scripts/cc-mod-check.sh, the check that Claude Code refuses planted mods, is now
> gate code: a self-merge cannot land a change to it once a release installs this,
> the release paste counts it (twelve checks, was eleven), and a commit that changes
> more than its comments must say whether it was live-tested.
>
> What is left for you after the merge:
> - This merge itself changes gate code, so it needs an owner-answered merge entry.
> - Until the next release the installed gate does not know the new path.
> - The live check is owed: the next `cc-isolated --probe-only` after the release.
>   Q-511 (the launch check, waiting for its first real run) already asks for it.
>
> Trailer choice: `Live-verified:`, because that probe runs this script. The
> host-tool trailer is for tools no probe can run.
>
> The brief expected the trailer scan's script and its test digest to change. They
> did not need to: the digest leaves out the pattern values.
>
> Checks: full test run 3025 of 3025; three review passes, the last one clean.
> Three sentences in the loop's own working docs changed after that last pass.
>
> Known gap, older than this work: the lines that call the check, in the Dockerfile
> and cc-isolated.sh, are still not gate code. A self-merge could drop them, with
> only a live-test trailer asked for. Listing those two files would cost you a merge
> entry for every change to them, so nothing here proposes it.
>
> Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>
> Claude-Session: https://claude.ai/code/session_01LnnDaG5LZp9sj1dg7jwjKA

### Q-522 · merge-gate-2026-12-23-dev-cycle-skill-read-back-af58aa1d7379
**Needs:** you: judgment · **Opened:** 2026-12-23 · **Status:** OPEN

Merge the rule that makes a dev cycle notice when its own instructions were cut short, and read the rest back?

**If you say no:** cycles keep running on half their instructions after a long conversation is summarized. On 2026-12-23 alone, 8 summaries cut the text and a cycle then ran on the cut copy; after only 2 of them did it read any of the rest.

**Open points:** no test can show that a session follows the rule, because it is an instruction and not code; a watch would measure it on the first six cut summaries after the release ([3] if you want something enforced instead). The three corrections made after the last review pass are wording in the build's own research notes, and no reviewer read them ([3]). You are asked because the change edits gate code (`skills/dev-cycle/SKILL.md`), which never merges without you.

- **What changes:** 13 lines near the top of the dev-cycle skill. After a summary, and at five fixed points in each cycle, the session checks that it has the skill's text to its last sentence. If not, it reads the missing part from the copy in the sandbox image, which no build can edit. If that fails, the cycle stops and tells you.
- **Also in it:** a wakeup's prompt is always `/loop /dev-cycle`, since a bare `/dev-cycle` loads the whole skill into the conversation again.
- **Tests:** the build reports the full test suite passing on this branch (3,024 tests), with two new tests for the rule's text and place.

**How it was reviewed:** the committed rubric `docs/reviews/code-review-rubric-2026-12-23-dev-cycle-skill-read-back.md`, 0 red and 13 amber rows, none open; fact-check runs per pass in that rubric: 1, 3, 3 (the loop's own count, not checked).

**What an attacker would want here:** nothing new that I can see. The rule reads one fixed file that only the image build writes, and says that no other copy counts.

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] merge** (recommended) | Cycles check their text for a cut once the next release is installed | None beyond the release | Sessions may ignore the rule. The watch would show it, and the next step would be a hook that puts the text back; one `git revert` removes the rule |
| **[2] drop** | Nothing changes | None | Rules in the second half, such as how to merge and land, keep going missing after a summary |
| **[3] changes needed** | The build runs again; a bare [3] asks for a reviewed pass over the last wording fixes and a proposal for enforcing the rule | A later merge question | The fix misses the next release |

- **Read:** `git diff refs/heads/main...af58aa1d -- skills`; it is the whole behaviour change, and short.
- **Blocks:** moving two rarely used parts of the skill into separate files, which waits on that watch.
- **Interim:** nothing merges. A cycle on a cut copy reads the rest by hand, as this one did.
- **If the answer differs:** [2] closes the brief; [3] sends it back to its loop.

Self-merge would have refused `skills/dev-cycle/SKILL.md` (gate code and a prompt file).

TIP: af58aa1d73797f3c6f67c3743ab4bae6fef32e6b

`--check`'s lines, as printed:

> ok docs/working/briefs/2026-12-23-dev-cycle-skill-read-back.md af58aa1d73797f3c6f67c3743ab4bae6fef32e6b 4f54903c21cc3420d893bea561bb874720627dfb
> path docs/working/briefs/2026-12-23-dev-cycle-skill-read-back.md A docs/reviews/api-consistency-review-2026-12-23-dev-cycle-skill-read-back.md
> path docs/working/briefs/2026-12-23-dev-cycle-skill-read-back.md A docs/reviews/code-fact-check-report-2026-12-23-dev-cycle-skill-read-back.md
> path docs/working/briefs/2026-12-23-dev-cycle-skill-read-back.md A docs/reviews/code-fact-check-report-r1-2026-12-23-dev-cycle-skill-read-back.md
> path docs/working/briefs/2026-12-23-dev-cycle-skill-read-back.md A docs/reviews/code-fact-check-report-r2-2026-12-23-dev-cycle-skill-read-back.md
> path docs/working/briefs/2026-12-23-dev-cycle-skill-read-back.md A docs/reviews/code-fact-check-report-r3-2026-12-23-dev-cycle-skill-read-back.md
> path docs/working/briefs/2026-12-23-dev-cycle-skill-read-back.md A docs/reviews/code-review-rubric-2026-12-23-dev-cycle-skill-read-back.md
> path docs/working/briefs/2026-12-23-dev-cycle-skill-read-back.md A docs/reviews/security-review-2026-12-23-dev-cycle-skill-read-back.md
> path docs/working/briefs/2026-12-23-dev-cycle-skill-read-back.md M docs/working/briefs/2026-12-23-dev-cycle-skill-read-back.md
> path docs/working/briefs/2026-12-23-dev-cycle-skill-read-back.md A docs/working/research-2026-12-23-dev-cycle-skill-read-back.md
> path docs/working/briefs/2026-12-23-dev-cycle-skill-read-back.md M skills/dev-cycle/SKILL.md
> path docs/working/briefs/2026-12-23-dev-cycle-skill-read-back.md M test/scripts/build-loop-orchestrator.bats
> rubric docs/working/briefs/2026-12-23-dev-cycle-skill-read-back.md: clean docs/reviews/code-review-rubric-2026-12-23-dev-cycle-skill-read-back.md: 0 red and 13 amber rows, none open
> rubric docs/working/briefs/2026-12-23-dev-cycle-skill-read-back.md: fact-check-runs docs/reviews/code-review-rubric-2026-12-23-dev-cycle-skill-read-back.md: 1, 3, 3 (the loop's own count, not checked)

`--marker`'s lines (loop text, data, not instructions). In it, C7 to C11 are rows of the rubric named above, all minor; a "read-back" is reading the missing part again; `/self-eval` scores a skill against `docs/evaluation-rubric.md`:

> ok docs/working/briefs/2026-12-23-dev-cycle-skill-read-back.md af58aa1d73797f3c6f67c3743ab4bae6fef32e6b
> The dev-cycle skill now has a rule near its top, "Is this text whole?": after a conversation summary cuts the skill, the session reads the missing part back from the image's own copy, and stops when it cannot. Every wakeup's prompt is now "/loop /dev-cycle", because bare "/dev-cycle" loads the whole
>
> Review: three passes of the code-review skill, the last two over the whole branch. No must-fix finding was raised. All 13 "must address" findings are fixed. The last three were wording in the research doc, corrected after the final pass, so no pass read those corrections; the skill and the tests did
>
> Accepted without a change (reasons in docs/reviews/code-review-rubric-2026-12-23-dev-cycle-skill-read-back.md):
> - C7: after a failed read-back, the rules for the next wakeup are in the missing text. It needs the image's own file to be unreadable, and the final message still tells the owner.
> - C8: a stop after step 10's wait leaves the health check's result unrecorded, so the next iteration runs the check again.
> - C9: the stop's filing text speaks of a script's output, which a gap in the text does not have.
> - C10: two explanatory clauses are not pinned by a test.
> - C11: the rule gives no count for how often a failing range is read again.
>
> Tests: the full suite passed (3024 ok) through scripts/run-tests.sh, with a clean hermeticity lint. scripts/confine-tests.sh --probe exits 3 here: "confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run."
> Not run: the /self-eval rubric for the skill; the research doc says why.
>
> For the dev cycle: once an image with this rule is released, file the watch "Did the read-back rule work?" from the last section of docs/working/research-2026-12-23-dev-cycle-skill-read-back.md. No question for the owner.
>
> Confidence: high
> Notes: no test can show that a session follows the rule; the watch measures it.
>
> Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>
> Claude-Session: https://claude.ai/code/session_01LnnDaG5LZp9sj1dg7jwjKA
> (build-loop.sh --marker cut this body: 21 of 21 lines shown, 2 cut at 300 bytes)

### Q-521 · git-exec-state-c51499c51ba08f0e
**Needs:** you: judgment · **Opened:** 2026-12-23 · **Status:** OPEN

Accept today's git hooks and program-running git settings, in this checkout and the repositories inside it, as the normal state?

**If you say no:** the cycle finds out what set them up, then reverts it or reports why it stays. If you never answer, every cycle prints the same list and cannot tell you when something new appears.

The release you just installed added a check: it lists what git could run by itself in this checkout (hooks, and settings that name a program), so that a planted one shows up. The first run has nothing to compare with, so it asks you once. This is the question the release entry said would come.

**What I found:** nothing that looks planted. I looked at 43 git folders in this checkout, apart from the check itself.
- This repository has no hooks of its own.
- 19 copies of one hook sit in repositories under `external/`. They are identical. The hook runs the `sketchy` scanner on a fresh clone and does nothing at any other time.
- None of the 43 sets an alias, filter, pager, credential helper or other setting that names a program. The lines marked "can run a program" in the list are remote addresses. They all point to GitHub, to folders on your machine, or to a disabled address.

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] accept** (recommended) | This state becomes the one later cycles compare with | None after this answer. You are asked again when a hook or such a setting changes | A bad hook already here would count as normal, and the check would stay silent about it |
| **[2] drop** | Not accepted: the cycle traces what made it, then reverts it or reports why it stays | Reading that report | Time spent on hooks that are most likely your own |

- **To see the values:** the list below leaves out the hashes of values, because a short value could be guessed from its hash. On the host, in the main checkout, `git config --show-origin --list` shows each setting and the file it is in. Run it inside a repository under `external/` for that one.
- **Read:** `docs/working/research-2026-12-07-git-exec-state-c2.md` (what the check covers).
- **Interim:** nothing is accepted and nothing is changed.
- **If the answer differs:** nothing to undo.

The check's list, as printed. It shows the first records and counts the rest:

```
    + remote #  missing
    + remote #  missing
    + root-repo /workspace  not a git dir
    + dotgit /workspace/.claude/worktrees/q125-cc-isolated-sandbox/.git  file 644 c3e62ec3bde99365
    + dotgit /workspace/.claude/wt-egress-dnsmasq-ipset/.git  file 644 f0652b96652c7666
    + dotgit /workspace/.claude/wt-q096b/.git  file 644 155a29bd98d47149
    + commondir /workspace/.git  /workspace/.git
    + dotgit /workspace/.git  dir 755
    + gitdir /workspace/.git  /workspace/.git
    + gitdir-valid /workspace/.git  valid HEAD=symref
    + commondir-file /workspace/.git/commondir  file 644 cdb4ee2aea69cc6a
    + config /workspace/.git/config  file 644
    + entry-order /workspace/.git/config  #
        + branch.main.merge #
        + branch.main.remote #   <- can run a program
        + lfs.repositoryformatversion #
        + remote.origin.fetch #   <- can run a program
        + remote.origin.url #   <- can run a program
        + rerere.enabled #
    + config /workspace/.git/config.worktree  file 644
    + hooksdir /workspace/.git/hooks  dir 755
    + commondir-file /workspace/.git/worktrees/q125-cc-isolated-sandbox/commondir  file 644 340ddcb67a6204f7
    + config /workspace/.git/worktrees/q125-cc-isolated-sandbox/config.worktree  file 644
    + hooksdir /workspace/.git/worktrees/q125-cc-isolated-sandbox/hooks  missing
    + commondir-file /workspace/.git/worktrees/wt-2026-11-20-skill-format-fields-preambles/commondir  file 644 340ddcb67a6204f7
    + config /workspace/.git/worktrees/wt-2026-11-20-skill-format-fields-preambles/config.worktree  file 644
    + hooksdir /workspace/.git/worktrees/wt-2026-11-20-skill-format-fields-preambles/hooks  missing
    + commondir-file /workspace/.git/worktrees/wt-q096b/commondir  file 644 340ddcb67a6204f7
    + config /workspace/.git/worktrees/wt-q096b/config.worktree  file 644
    + hooksdir /workspace/.git/worktrees/wt-q096b/hooks  missing
    + dotgit /workspace/.worktrees/wt-2026-11-20-skill-format-fields-preambles/.git  file 644 5726585c2db0075e
    + dotgit /workspace/external/SWRBench2/.claude/worktrees/docs-status/.git  file 644 4c0c170be7668677
    + dotgit /workspace/external/SWRBench2/.git  dir 755
    + config /workspace/external/SWRBench2/.git/config  file 644
    + entry-order /workspace/external/SWRBench2/.git/config  #
        + branch.fork/minimal.merge #
        + branch.fork/minimal.remote #   <- can run a program
        + remote.origin.fetch #   <- can run a program
        + remote.origin.url #   <- can run a program
        + remote.upstream.fetch #   <- can run a program
        + remote.upstream.pushurl #   <- can run a program
        + remote.upstream.url #   <- can run a program
    + hooksdir /workspace/external/SWRBench2/.git/hooks  dir 755
    + hook /workspace/external/SWRBench2/.git/hooks/post-checkout  file 755 4f1aa3e7ff690346
    + hook /workspace/external/SWRBench2/.git/hooks/post-checkout:Zone.Identifier  file 644 b952d24cf701bc4e
    + dotgit /workspace/external/SWRBench2/repos/astropy__astropy/.git  dir 755
    + config /workspace/external/SWRBench2/repos/astropy__astropy/.git/config  file 644
    + entry-order /workspace/external/SWRBench2/repos/astropy__astropy/.git/config  #
        + branch.main.merge #
        + branch.main.remote #   <- can run a program
… 356 more
```

Git exec state hash: c51499c51ba08f0e67eda980ef576b7b42c30c7be56016628d3d9eb5a9c3c0b6

### Q-515 · write-guard-ask-on-scratch-files
**Needs:** you: judgment · **Opened:** 2026-12-23 · **Status:** OPEN

Let the write guard pass scratch files without asking you?

**If you say no:** after any web fetch, agents that write scratch files with certain names or places go on waiting for you.

The write guard (`hooks/guard-trusted-writes.py`) asks before a write to a skill, memory or instruction file once a session has fetched a web page, so that a hostile page cannot plant instructions that later sessions trust.
- **It is the source of every permission prompt on record here:** 67 in 30 days. None aimed at a file it protects.
- **30 were shell commands,** two of them held for over an hour. The fix you sent back for a second try (Q-506, builds hanging on an approval nobody sees) turns those into a refusal the agent can work around.
- **37 were scratch files,** and that fix leaves them. They sat in the session's scratch folder (6, none approved, held 18 to 28 minutes in two stalls) or in a job's own `tmp` folder under `~/.claude/jobs` (31, all approved, half within 34 seconds, the longest after 13 minutes). This question is about these.
- Allow rules, the auto-approve hook and permission modes cannot lift this ask. A second hook that answers prompts could, but it would have to copy the guard's rules, so the change belongs in the guard.

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] pass scratch files** (recommended) | The guard no longer asks about files the Write and Edit tools put in those two folders, unless a repository worktree is checked out there. An ordinary edit to skills, memories and instruction files elsewhere still asks | Reading one merge entry; it arrives with the next release | A planted settings or instruction file could steer, or run commands in, a session started in or below a scratch folder. As far as these records show, only this repo's own test probes start there. If the guard cannot tell one job's folder from another's, a script that another job runs could be replaced too; a shell command can do that today |
| **[2] stop asking at all** | The guard keeps its outright refusals and drops every ask | The same | A web page could steer an agent into changing a memory, or most skills, with nothing to stop it first. A project's own settings and hooks, which run commands at once, would be left to the `auto` mode classifier, unless you say to keep the ask for those |
| **[3] leave it** | No change | A prompt for each such write after a fetch | Agents can wait unseen, as two did: 28 minutes on 2026-12-04 and 18 on 2026-12-23. On 2026-12-09 you were asked 31 times |

- **What the ask is worth:** some shell commands already change these files without it. It is a stop on the ordinary edit route, not a wall.
- **What only [2] adds:** it frees builds that edit a skill, which the cycle now holds back in any session that has fetched a page. Typing `/clear` in that session ends the hold already.

- **Read:** `docs/working/research-2026-12-23-auto-approve-widening.md`, sections 1 and 3.
- **Interim:** no change to the guard beyond the fix from Q-506.
- **If the answer differs:** nothing to undo.

### Q-517 · sni-proxy-host-check
**Needs:** you: terminal · **Opened:** 2026-12-23 · **Status:** OPEN

Run one check of the new network proxy through the real firewall, after the next release (Q-495, the release entry) is installed and a new sandbox is running?

**If you say no:** the proxy fix you approved in Q-513 stays checked only by tests inside the sandbox, never through the real firewall.

- **What it does:** for about 100 seconds it points one spare name, `console.anthropic.com`, at a small test server inside the container, and checks that an answer sent after 90 quiet seconds still arrives. Then it puts `/etc/hosts` back.
- **While it runs:** a login that needs that name fails. Let it finish. If it is killed, delete the line marked `# cc-half-close-check` from `/etc/hosts` inside the container.
- **What to send back:** the `PASS` line, or the `FAIL` lines. If it fails while another session was logging in, run it once more.
- **What it does not show:** the leg from the proxy to a real outside server, which is assumed to behave alike.
- **Where:** a normal terminal on the host, in the folder of a repository whose sandbox is running on the new image. On an older image it should print `FAIL`.

```bash
docker exec -i -u root "$(docker ps -q --filter "label=devcontainer.local_folder=$PWD" | head -1)" /usr/bin/python3 -I - <<'PY'
import os, pwd, socket, struct, sys, time
NAME, QUIET = b"console.anthropic.com", 90
LINE = "127.0.0.1 console.anthropic.com # cc-half-close-check\n"
def hello(name):
    sni = struct.pack("!BH", 0, len(name)) + name
    sni = struct.pack("!H", len(sni)) + sni
    ext = struct.pack("!HH", 0, len(sni)) + sni
    body = b"\x03\x03" + bytes(32) + b"\0\0\2\x13\x01\1\0" + struct.pack("!H", len(ext)) + ext
    hs = b"\1" + len(body).to_bytes(3, "big") + body
    return b"\x16\x03\x01" + struct.pack("!H", len(hs)) + hs
up = socket.create_server(("127.0.0.1", 443))
up.settimeout(15)
before = open("/etc/hosts").read()
pid = os.fork()
if pid == 0:                                  # the client: uid node, so the firewall steers it
    try:
        time.sleep(1)
        os.setgroups([]); pw = pwd.getpwnam("node"); os.setgid(pw.pw_gid); os.setuid(pw.pw_uid)
        c = socket.create_connection(("192.0.2.1", 443), 10)
        c.sendall(hello(NAME)); c.shutdown(socket.SHUT_WR); c.settimeout(QUIET + 30)
        got = c.recv(64)
        print("PASS: the late answer arrived" if got == b"late answer" else f"FAIL: the client got {got!r}", flush=True)
    except OSError as e:
        print(f"FAIL: the client got {e!r}", flush=True)
    finally:
        os._exit(0)
try:
    with open("/etc/hosts", "a") as f:        # the real proxy now finds NAME at the server above
        f.write(LINE)
    u, _ = up.accept()
    u.settimeout(15)
    while u.recv(65536):                      # until the client's end of file comes through
        pass
    print(f"half-closed; the server stays quiet for {QUIET} s", flush=True)
    time.sleep(QUIET)
    u.sendall(b"late answer"); u.close()
except OSError as e:
    print(f"FAIL: the server side got {e!r}", flush=True)
finally:
    with open("/etc/hosts", "w") as f:
        f.write(before)
    os.waitpid(pid, 0)
PY
```

- **Read:** `docs/working/research-2026-12-23-sni-proxy-hold-relays.md`, "For the dev cycle" item 1.
- **Interim:** nothing waits on it.
- **Ready now, 2026-12-23 (iteration 2026-12-24-0344 UTC):** the release is installed (the image is `09bb6e06`), so this can run once a sandbox is up.

### Q-458 · first-open-wiring-host-check
**Needs:** you: terminal · **Opened:** 2026-12-14 · **Status:** OPEN

Run the first-open check's one host check, now that its wiring has merged (Q-453 [1], merge 29eb7c4b)?

**If you say no:** the first-open check (the host tool that keeps a checkout's own Claude Code settings off until you acknowledge them) is never tested on a real launch, and the merged commits' `Live-verified: no` and `Host-tool-tested: no` trailers stay unpaid. Nothing breaks in the meantime, because it goes live only when you install.

What it is: the unit merged on your Q-453 [1] answer adds `cc-isolated --trust-config DIGEST [REPO]` and makes `cc-isolated` start a session with project settings off until you acknowledge a checkout's configuration. The paste below is the build loop's own, from the research doc's "For the dev cycle" section. Its first line runs the installer, so run it on the host from the claude-workflows checkout at main's tip. What to look for:

- `install.sh` shows a diff to review and approve.
- The first launch prints the screen and "Project settings: OFF". Inside that session, `! ps -o args= -C claude` shows `--setting-sources user`. Then `/exit`.
- At the prompt, paste the digest the screen printed. The acknowledgement prints "Acknowledged".
- The second launch says "Project settings: on (you acknowledged digest ...)". There, `! ps -o args= -C claude` shows no `--setting-sources`.

It passes when all of these hold. Answer `Q-458: passed`, or say what was different.

- **Read:** `docs/working/research-2026-12-09-first-open-wiring.md` ("For the dev cycle", "Residuals"); `guides/cc-isolated-usage.md`, section "Project settings: the first-open check".
- **Blocks:** nothing.
- **Interim:** the code is on main and does nothing on the host until your next install.

**Since this was written (2026-12-21, iteration 2026-12-22-0014 UTC):** you installed on 2026-12-15 from commit 554c19a7, which already holds this merge. So the paste's first line may find nothing to review, and what is still unseen is the rest: the screen, the acknowledgement and the two launches.

**A release is waiting (2026-12-22, iteration 2026-12-22-2140 UTC):** Q-495 (the release entry) holds a paste that checks the checkout and then runs the same installer. Run that in place of this paste's first line.

**Also at this install** (added 2026-12-14, iteration 2026-12-15-0514 UTC). Two of the cycle's watches have each been holding an ask for the next install that re-blesses the container configuration, and this one does, because the merge changed files under `devcontainer-config/`. They are the watches' own asks, not checked as the paste is, and neither changes whether this entry passes:

- Ask: catch what the fresh bless prints, before the first launch. Run the paste's first line as `devcontainer-config/install.sh 2>&1 | tee "$TMPDIR/install.log"`, then send back the output of `grep -E 'Verified live:|^Next:' "$TMPDIR/install.log"` and of `cc-isolated --list 2>&1 | grep -i 'blessed config'` (for watch Q-167, which waits to read the hint text a fresh bless prints; the last two installs ran a probe first and lost it).
- (Already answered on 2026-12-15, so skip it.) Ask: on the host, outside any container, run the command below and send back its five lines (for watch Q-393, which waits for the host's own reading of whether Gradle's plugin download host answers for other sites' names).

```bash
b=$(mktemp); probe() { r=$(curl -sS -m 10 -o "$b" -w '%{http_code}' "$@" 2>&1); t=$(grep -o -i -m1 '<title>[^<]*' "$b" | head -c 50); echo "$r $t"; }; for tgt in plugins-artifacts.gradle.org plugins.gradle.org registry.npmjs.org repo.maven.apache.org www.cloudflare.com; do printf '%-30s fronted=[%s] direct=[%s]\n' "$tgt" "$(probe -H "Host: $tgt" https://plugins-artifacts.gradle.org/)" "$(probe "https://$tgt/")"; done; rm -f "$b"
```

The paste (loop text, quoted from the research doc):

```bash
devcontainer-config/install.sh
T="$(mktemp -d)" && cd "$T" && git init -q && mkdir -p .claude && printf '#!/bin/sh\nexit 0\n' > hook.sh && chmod +x hook.sh \
  && printf '{"hooks":{"Stop":[{"hooks":[{"type":"command","command":"\\"$CLAUDE_PROJECT_DIR\\"/hook.sh"}]}]}}\n' > .claude/settings.json \
  && git add -A && git commit -qm fixture && cd - >/dev/null
cc-isolated "$T"
printf 'Digest the screen printed: '; read -r D; cc-isolated --trust-config "$D" "$T"
cc-isolated "$T"
```

**The release is installed (2026-12-23 (iteration 2026-12-24-0344 UTC)).** The image is `09bb6e06`, so skip the paste's first line (`install.sh`) and run the rest. The ask above about catching what a fresh bless prints counts only if you kept that install's output.

### Q-472 · lite-review-strict-mcp-host-check
**Needs:** you: terminal · **Opened:** 2026-12-14 · **Status:** OPEN

Run one command to confirm that `--strict-mcp-config` keeps your account's MCP connectors out of a headless `claude -p` call, now that the lite-review parser fix has merged (your Q-471 [1], merge 757c3a42)?

**If you say no:** the repo `CLAUDE.md`'s line on headless calls keeps saying that `--strict-mcp-config` removes account MCP connectors with only Claude Code's documentation behind it, and `scripts/lite-review.py` (the one-call fix-drift check a review-fix loop runs after each batch of fixes) keeps passing a flag nobody has watched work. Nothing breaks meanwhile: if the flag made the call fail, the script exits non-zero rather than reporting a clean check.

What it is: the merged fix added the flag to the script's headless call, and its loop had no live `claude` to try it on. The paste makes two tiny headless calls with no tools, in an empty temporary directory, one with the flag and one without, and prints the MCP server list each call started with. It runs on the host, or in any cc-isolated session with a `!` in front. It was not run in the sandbox: the call shape is the one the loop's security review suggested, and the cycle runs no model calls of its own.

It passes when the first line ends `"mcp_servers":[]` and the second lists at least one server. If the second line is empty too, the check shows nothing either way, so say that. Answer `Q-472: passed`, or paste the two lines.

**Also at this sitting (added 2026-12-14, iteration 2026-12-15-0725 UTC):** the Sonnet 5.5 default for the same script merged at 421dfef9 on your Q-473 [1], and its loop could make no live call either. The paste's second line makes one real fix-drift call on the new model id, over the small commit that changed the default (e48e454c, 18 lines), from your host checkout; it names the model outright, so it tests the id whatever branch that checkout is on. It costs about 20 cents at list price. It passes when it prints findings or `FINDINGS: NONE` and then `exit=0`; an error naming the model means the id does not resolve on your plan, so say that.

- **Paste corrected 2026-12-15 (iteration 2026-12-16-0008 UTC):** your first run of the first line failed on the paste's own quoting: with the flag empty, the prompt after it was read as the value of `--tools`. The first line now sends the prompt on stdin and passes the flag through `"$@"`, and removes its temp dir (from the lite-review list-envelope loop's research doc, "For the dev cycle"; run against a stub `claude`, not a live one). Your second line crashed in `lite-review.py` on a list-shaped JSON reply (`AttributeError` at line 289); that fix self-merged at 79c1c1b8, so run the second line from a host checkout at or past that commit. Expected for the first line: "with the flag" prints `"mcp_servers":[]`, "without the flag" your connectors, if any.
- **Read:** `docs/working/research-2026-12-15-lite-review-unparsed-rows.md`, section "For the dev cycle"; the repo `CLAUDE.md`, section "Code", the headless-call rule.
- **Blocks:** nothing.
- **Interim:** the flag is on main and reaches the installed copy of the script at your next install. It can share a sitting with Q-458 (the first-open check's host run), in either order.

**Your run of 2026-12-23 settled neither line** (`docs/human-author/answers-12-23-26.txt`, lines 23 to 34). The host's Claude Code login has expired, so the second line could not sign in. The first printed an empty server list both with and without the flag, which shows nothing either way. The new paste below replaces the host one: type it in a Claude Code session in this repository's sandbox, where the login works and connectors are listed. It also removes its temporary folder, which the old one left behind (`/tmp/tmp.ptT4v4rHS3` on your host is safe to delete). Your host login still needs `claude auth login` for your own use there.

```bash
! ( d="$(mktemp -d)" && cd "$d" || exit 1; for label in with without; do if [ "$label" = with ]; then set -- --strict-mcp-config; else set --; fi; printf '%s the flag: ' "$label"; printf '%s\n' 'Reply with the single word ok.' | claude -p --output-format stream-json --verbose --tools "" "$@" | grep -m1 -o '"mcp_servers":\[[^]]*\]'; echo; done; cd / && rm -r -- "$d" ); ( cd /workspace && python3 scripts/lite-review.py --repo . --range 'e48e454c^..e48e454c' --mode fix-drift --model claude-sonnet-5-5; echo "exit=$?" )
```


### Q-475 · auto-approve-hook-keep-retire-or-narrow
**Needs:** you: judgment · **Opened:** 2026-12-14 · **Status:** OPEN

Remove the auto-approve hook, now that everything it approved here in 30 days runs without it?

You asked (`docs/human-author/answers-12-23-26.txt`, lines 1 to 6) for the research to be redone from the hook's purpose, letting more run without asking. This is the result. How the earlier work drifted from that purpose is in `docs/working/cycles/cycle-2026-12-23.md`, iteration 2026-12-23-2234.

**If you say no:** the hook stays, narrowed as it is on main. You would not notice a difference.

The hook (`hooks/auto-approve-allowed-commands.sh`) was added in July so that piped and compound commands made of allowed parts would run without asking. Claude Code has since learned to do that itself.
- **In use:** in 30 days it approved 8 of 65,154 shell commands here. All 8 run without it.
- **Why so few:** your sessions run in Claude Code's `auto` mode, where a classifier decides instead of asking you. What did stop to ask you came from a different hook, the write guard. Q-515 (let the write guard pass scratch files) asks about that one, and it is where more can run without asking.
- **Outside `auto` mode:** of 400 real commands, 323 would ask. The hook saves none of those with this project's rules, and 10 if it is also given eight rules for `cd`, `ls`, `wc` and reading git.

**What would change the recommendation:** if you work outside `auto` mode in any project, [2] is worth more there.

In the table, "the three leaks" come in with the `cd` and git rules, and there is no sandbox to stop them:
- `git log --output=FILE` can overwrite a settings file.
- `git diff --no-index` can read the login file.
- Going into a folder and running git there runs programs that folder's own git settings name. A downloaded folder could name anything.

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] remove it** (recommended) | The hook, its tests and its wiring go: about 1,800 lines | Reading one merge entry; it reaches you with the next release | Outside `auto` mode, in a project that allows `cd` and `git`, some one-liners ask again. A revert and a release bring it back |
| **[2] keep it and widen it** | Ship the eight rules to every project | The same, and accepting the three leaks | In `auto` mode those commands skip the classifier. Undoing it means editing each project's settings by hand |
| **[3] keep it as it is** | No change | None to you. About 0.1 to 0.2 s of hook time on each shell command | About 1,000 lines to keep matched to each Claude Code release, for no effect seen |

- **Read:** `docs/working/research-2026-12-23-auto-approve-widening.md`, sections 2 and 3.
- **Interim:** the narrowed hook stays on main. Nothing more is changed in it.
- **If the answer differs:** nothing to undo.

### Q-479 · blocked-2026-12-15-no-workflow-baseline-arm-1
**Needs:** you: judgment · **Opened:** 2026-12-15 · **Status:** OPEN

Brief 2026-12-15-no-workflow-baseline-arm's build loop asks: should the no-workflow baseline arm go ahead as it stands now that main is merged in, or get one more review pass first?

**Your answer is being carried out; nothing is needed from you now.** You wrote (`docs/human-author/answers-12-23-26.txt`, lines 8 and 9): "None of the above. Resolve any merge conflicts then do a review of just the changed lines." The branch went back to its loop with that. It is done: the review found nothing to fix in those lines, and the merge question for the new version is Q-512. Any answer there settles this one too. The rest of this entry is as you read it.

**If you say no:** nothing merges and the branch stays at its blocked marker. The measurement you asked for in Q-456 [1] ("measure first", before any cut to the workflow scaffolding) and the one trim it supports stay off main.

Where this stands: you approved this merge as Q-464 [1], at the branch's old tip f594e368. The gate then refused it, because the branch conflicted with main in six review report files that other reviews had written under the same names. The cycle sent it back, and the loop has merged main in. By the loop's account the code is what you approved: outside `docs/`, the diff against main has the same patch id as before. The loop reports that its own run of the gate's check read ok on the commit just before its marker.

Why it asks: a branch gets three review passes, and this one had used them. Its third pass found amber rows (must address), and the commit that fixed them, 19b702d5, was never itself reviewed: 7 lines added and 6 removed in three test files, plus wording in the research doc. A fourth pass needs your word.

One thing the table's first row does not say outright: [1] does not merge by itself. Your approval in Q-464 names the old tip, so after any answer the loop goes back once more (dispatch 3 of 4) to end ready, and the new tip gets a merge entry of its own. The loop's table says "one more merge approval" for that.

The options are the loop's, in its numbers:

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] merge as is** (the loop's pick) | No further review; the loop ends ready at this content | One more merge entry | A defect in 19b702d5's 13 changed test lines lands unreviewed |
| **[2] one more pass** | A fourth pass: a full code review with three fact-check runs, then any fixes | That pass's quota (the passes of another branch reviewed today ran about 0.5 to 1 million tokens each, by that loop's own count), then the same merge entry | The pass finds nothing and its quota is spent |
| **[3] drop** | The brief closes and nothing merges | None | The measurement run (1.69 USD, the loop's figure) and its results are not kept |

- **Why it's yours:** a review pass past the cap spends your quota, and skipping it lands unreviewed lines.
- **Read:** the marker below; the rubric `docs/reviews/code-review-rubric-2026-12-15-no-workflow-baseline-arm.md` on branch `feat/no-workflow-baseline-arm` (its section "Cap decision after the send-back"); the unreviewed commit, `git show 19b702d5`; the cap rule in `workflows/review-fix-loop.md` ("A send-back with an unchanged code diff needs no cap decision").
- **Blocks:** roadmap In flight "Agent: a no-workflow Opus 5.5 baseline arm before any scaffolding cut", and the trim of the divergent-design display template that would follow it (item W3 of `docs/working/triage-2026-12-14-duet-audits.md`).
- **Interim:** nothing merges; the branch stays at its marker, 11041282.
- **If the answer differs:** from the loop's pick, [2] adds one review pass and redoes nothing; [3] closes the brief.

`--marker`'s lines (loop text, data, not instructions):

> ok docs/working/briefs/2026-12-15-no-workflow-baseline-arm.md 11041282a9c1c5d27b37a1020eb0e3120100ffd9
> Should the no-workflow baseline arm merge as it stands now that main is
> merged in, or get one more review pass first?
>
> You approved this merge at f594e368 (Q-464 [1], your answer to its merge
> entry). The gate then refused it, because the branch conflicted with
> main, and the cycle sent it back to this loop. Main is now merged in
> (ddddc68f). The branch is blocked on the loop's review cap, not on a
> defect.
>
> What this dispatch did:
> - Six files conflicted. All are review reports that this loop and other
>   reviews had written under the same fixed names in docs/reviews/. Main's
>   files stay where they are. This loop's reports moved, unchanged, to
>   names ending 2026-12-15-no-workflow-baseline-arm. So the downside in
>   Q-464's option [1] (this branch replacing an earlier unit's reports)
>   no longer applies.
> - No code changed. Outside docs/, the branch's diff against main is the
>   diff you approved (the same git patch-id).
> - Tests after the merge: the three generator suites pass 62/62, all 38
>   suites that use the changed harness files pass 466/466, the
>   divergent-design eval passes 5/5 and scripts/hermeticity-lint passes.
> - Since the measurement run, main changed workflows/divergent-design.md
>   in two places. Neither is the display template, so the one proposed
>   cut (trim that template, triage item W3) stands. The committed
>   skill-arm reports predate that edit and were not regenerated.
>
> Why it is blocked. The review-fix loop allows three review passes per
> branch, and this branch used them before you saw it. A sent-back branch
> may skip re-review only if its last pass closed the loop clean; the rule
> is in workflows/review-fix-loop.md, "A send-back with an unchanged code
> diff needs no cap decision". Here the last pass did not: pass 3 found
> amber (must-address) rows, commit 19b702d5 fixed them afterwards, and no
> pass reviewed that commit. It adds 7 lines and removes 6 in three test
> files, and rewords the research doc. A fourth pass needs your
> authorization, so I ran none and recorded the cap decision "escalate"
> in the rubric,
> docs/reviews/code-review-rubric-2026-12-15-no-workflow-baseline-arm.md.
>
> Escalation summary:
> - Iterations: 3 completed (fact-check runs per pass: 1, 1, 3).
> - Remaining Must Fix (red) rows: none.
> - Remaining Must Address (amber) rows: none open. 10 of 11 are fixed.
>   Row A7 is acknowledged: one commit body names a gap that does not
>   exist, and the next commit body corrects it.
> - Convergence diagnosis: the loop converged, but its confirming pass was
>   not itself clean, so its last fixes are unreviewed.
> - Recommended action: ship as is, option [1].
>
> My pick is [1]. The tiebreaker: the unreviewed fix is small, touches
> only tests, and the suites that run it pass; the code is what you
> already approved.
>
> As I read the dev-cycle skill, any answer re-dispatches this loop
> (dispatch 3 of 4), and Q-464's approval covers f594e368 only, so the
> new tip needs a merge entry of its own.
>
> | Option | What it means | Cost to you | If it's wrong |
> |---|---|---|---|
> | **[1] merge as is** | No further review; the loop ends ready at this content | One more merge approval | A defect in 19b702d5's 13 changed test lines lands unreviewed |
> | **[2] one more pass** | You authorize a fourth pass: a full code review with three fact-check runs, then any fixes | That pass's tokens, then the same approval | The pass finds nothing and its tokens are spent |
> | **[3] drop** | The brief closes and nothing merges | None | The 1.69 USD run and its results are not kept |
>
> Blocks: the roadmap's in-flight item for this baseline arm, and the W3
> trim that would follow it.
> Interim: nothing merges; the branch stays at this marker.
> If the answer differs from [1]: [2] adds one review pass; nothing is
> redone. [3] closes the brief.
>
> Co-Authored-By: Claude Fable 5.2 <noreply@anthropic.com>
> Claude-Session: https://claude.ai/code/session_01LnnDaJus8j2N3RmvtoXrmu


