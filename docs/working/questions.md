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
| [Q-550](#q-550--merge-2026-12-25-push-rule-in-workflows-c5e7da3f891d) | you: judgment | Merge the fixes that make the workflows' push and pull request steps match the rule you chose (while you ar... | 2026-12-25 |
| [Q-551](#q-551--merge-gate-2026-12-25-owner-entry-table-check-66faf2477d13) | you: judgment | Merge the warning that tells a session when a question it wrote for you has no options table? | 2026-12-25 |
| [Q-548](#q-548--image-lag) | you: terminal | Install the release that carries the shorter global instructions and the wrong-brief stop, both approved by... | 2026-12-25 |
<!-- index:end -->

## Open

### Q-548 · image-lag
**Needs:** you: terminal · **Opened:** 2026-12-25 · **Status:** OPEN

Install the release that carries the shorter global instructions and the wrong-brief stop, both approved by you today?

**If you say no:** sessions keep loading the 39 KB instructions, and a build with a wrong brief still ends as a question to you. Nothing breaks.

**A good moment, once two answers are in.** No build is running, so a new sandbox launch ends nothing. If you answer Q-550 (the workflows' push steps) and Q-551 (a warning when a question has no options table) first, one install carries all of it, and Q-551 helps most when it arrives with the shorter instructions. After those answers, run the dev cycle once before you install: it merges them and writes this paste again.

- C (the image): `8e4c1ed17828d8b22f7f635bd4cf418d0217d3ea`; M (main): `924118ce4e7037b885f9de20c5166434a8fffab2`
- **Not fully checked yet:** the full check (every test and lint in the repo) last passed on `35ccbc5e`: 3,034 tests, no failure. What merged after it, the Claude Code version check (`924118ce`), is not covered by that. A check of `924118ce`, the state this entry installs, is running as this is written; its result goes in the day's record, `docs/working/cycles/cycle-2026-12-25.md`.
- **Merged without your review:**
  - `befa95ff Merge branch 'docs/sub-agent-push-back' (build-loop self-merge)`: the briefing guide now says that "this brief looks wrong" is an acceptable answer from an agent. Two guides, 17 lines.
  - `4d2836c5 Merge branch 'review/post-hoc-slim-global' (build-loop self-merge)`: the review of those last edits, documents only. It found no lost approval, stop or secrets rule, and eight wording problems, whose fixes wait for your answer to Q-550.
  - `924118ce Merge branch 'feat/claude-version-reprobe' (build-loop self-merge)`: a new script, `scripts/claude-version-reprobe.sh`, that tells in about 30 seconds whether the installed Claude Code still treats the permission rules and the write guard as last measured. Nothing runs it by itself; the dev cycle does when the version changes.
- **What changes for you:**
  - `c9669a5f` (Q-543 [1], Q-544 [1], Q-545 [1]): every session loads about 13 KB of instructions, not 39 KB; the detail is in guides it opens when needed. While you are away, a session pushes without asking only for a draft pull request. A build needs your review to change the guide that holds the rules for questions to you.
  - `0cba36d7` (Q-547 [1]): a build can stop because its brief rests on something false. The cycle checks the claim and fixes, drops or sends back the brief itself, and asks you only when one of your own decisions is in doubt.
- Routine: 22 other landings: cycle records and your answers.
- Full list: `git -c log.showSignature=false log --first-parent --format='%h %s' 8e4c1ed17828..924118ce4e7037b885f9de20c5166434a8fffab2`
- Paths changed outside `docs/`: `AGENTS.md`, `GEMINI.md`, `global-instructions/CLAUDE.md`, `guides/README.md`, `guides/cross-project-setup.md`, `guides/owner-questions.md`, `guides/skill-creation.md`, `guides/skill-trigger-guide.md`, `guides/sub-agent-briefing.md`, `guides/workflow-selection.md`, `scripts/build-loop.sh`, `scripts/claude-version-reprobe.sh`, `scripts/health-check.sh`, `skills/code-review/references/chat-synthesis.md`, `skills/dev-cycle/SKILL.md`, `workflows/branch-strategy.md`, `workflows/codebase-onboarding.md`, `workflows/divergent-design.md`; under `profiles/`: 1 path; under `runs/`: 5 paths; under `test/`: 6 paths; under `docs/`: 64 paths.

**Also at this release:** these are the watches' own asks, not checked as the paste is.
- Ask: nothing this time. The three lines about a fresh bless (the review record of the sandbox's settings) are wanted only when a release changes `devcontainer-config/` or `hooks/`, and this one changes neither (for watch Q-167, which waits to read the hints a fresh bless prints)
- Ask: after the install, start `cc-isolated` on this repository, exit the session without doing anything, and say whether the exit printed a line starting `WARNING:` (none is expected) (for watch Q-496, the host check of the script that scans a checkout when a session ends)

```
sh -c 'n=0; if cd "/home/magfrump/claude-workflows"; then n=1; fi; if h="$(git rev-parse HEAD)" && test "$h" = "$(git rev-parse refs/heads/main)"; then n=$((n+1)); else echo "release refused: this checkout is not at the tip of main"; fi; for p in scripts/build-loop.sh scripts/cc-mod-check.sh scripts/d6.sh scripts/dev-cycle.sh scripts/questions.sh scripts/lib/ skills/dev-cycle/ devcontainer-config/cc-exit-scan.sh devcontainer-config/cc-gitdir.sh devcontainer-config/install.sh; do if g="$(git rev-parse "HEAD:$p")" && test "$g" = "$(git rev-parse "924118ce4e7037b885f9de20c5166434a8fffab2:$p")"; then n=$((n+1)); else echo "release refused: $p changed after 924118ce4e7037b885f9de20c5166434a8fffab2: run the dev cycle for a new paste"; fi; done; case "$n" in 12) ./devcontainer-config/install.sh;; *) echo "release refused: $n of 12 checks passed"; false;; esac'
```

Run it on the host, then start a new sandbox. Interim: the image's gate runs.

### Q-550 · merge-2026-12-25-push-rule-in-workflows-c5e7da3f891d
**Needs:** you: judgment · **Opened:** 2026-12-25 · **Status:** OPEN

Merge the fixes that make the workflows' push and pull request steps match the rule you chose (while you are away, a session pushes without asking only for a draft pull request)?

**If you say no:** the rule still holds, because the global instructions state it, but some workflow steps stay silent about it, and the step that opens the integration refresh's draft pull request still fails after the branch has been pushed.

**Open points:** one fix came after the last review pass, commit 6aacf73f, 2 changed lines (one row of a quick-reference table) ([3]); the build changed one thing its brief did not ask for: the sample prompt for replacing the shared `dev` branch now pushes the branch you were asked to approve, where the old command pushed the session's own copy of `dev` ([3] if you want it apart); an older weakness stays: the refresh pastes pull request branch names into git commands, and a name can hold shell code, which its security review rated Medium and which matters once strangers can open pull requests ([3], or later: it is on the roadmap); two smaller older limits stay too, the build says: the refresh lists at most 30 pull requests, and replacing `dev` is not tied to the exact commit you were shown ([3]). You are asked because the cycle record says `workflows/` is on your never-self-merge line and the global instructions are a file the gate never merges alone.

The "integration refresh" is the procedure that rebuilds a shared test branch from all open pull requests. The fixes come from the review of the last edits to the shorter global instructions, which found eight wording problems. Outside `docs/` the change is 90 lines of text in seven files:

- `global-instructions/CLAUDE.md` (loaded by every session): one word group. "Row 12", the dev cycle, joins the kinds of question that start a workflow instead of getting a direct answer.
- `workflows/branch-strategy.md` and `workflows/pr-prep.md` (followed by sessions): the rule is stated where a step pushes, the pull request command has a title and body, and a refresh leaves out the pull requests that earlier refreshes opened.
- Four guides: the same limits in the quick reference, and small corrections.

**How it was reviewed:** the committed rubric `docs/reviews/code-review-rubric-2026-12-25-push-rule-in-workflows.md` has 0 red and 13 amber rows, none open; fact-check runs per pass in it: 1, 3, 3 (the loop's own count, not checked).

- **Read:** `git diff main...docs/push-rule-in-workflows -- workflows global-instructions` shows the text itself. On that branch, `docs/working/research-2026-12-25-push-rule-in-workflows.md` says what became of each of the eight findings.

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] merge** | It lands in the next cycle and takes effect at your next image install; the install in Q-548 (the next release) can carry it | None beyond that install | A workflow step reads wrong until someone notices; one revert and an install undo it |
| **[2] drop** | The branch is not merged; the eight problems stay | None now | A session following the refresh leaves a pushed branch with no pull request, or merges an old refresh back in |
| **[3] changes needed** | With no note, it asks for a review pass over the last fix, the extra change split off, and the three older limits fixed now; or say what you want instead | A sentence, and a second look | One more build run for little gain |

- **Blocks:** the roadmap's In flight item "the workflows' push steps match the owner's push rule".
- **Interim:** nothing is merged; sessions follow the global instructions, which already state the rule.
- **If the answer differs:** [3] sends it back to its build, which has three runs left.

Tip: `c5e7da3f891d9af84c6b6a8158bdc890490afbe1`. What the gate printed (it would have refused `global-instructions/CLAUDE.md` and the two workflows for a self-merge):

> ok docs/working/briefs/2026-12-25-push-rule-in-workflows.md c5e7da3f891d9af84c6b6a8158bdc890490afbe1 6ab47e9384f4b9b28957bcae79bf427a948fa192
> path docs/working/briefs/2026-12-25-push-rule-in-workflows.md A docs/reviews/api-consistency-review-2026-12-25-push-rule-in-workflows.md
> path docs/working/briefs/2026-12-25-push-rule-in-workflows.md A docs/reviews/code-fact-check-report-2026-12-25-push-rule-in-workflows.md
> path docs/working/briefs/2026-12-25-push-rule-in-workflows.md A docs/reviews/code-fact-check-report-r1-2026-12-25-push-rule-in-workflows.md
> path docs/working/briefs/2026-12-25-push-rule-in-workflows.md A docs/reviews/code-fact-check-report-r2-2026-12-25-push-rule-in-workflows.md
> path docs/working/briefs/2026-12-25-push-rule-in-workflows.md A docs/reviews/code-fact-check-report-r3-2026-12-25-push-rule-in-workflows.md
> path docs/working/briefs/2026-12-25-push-rule-in-workflows.md A docs/reviews/code-review-rubric-2026-12-25-push-rule-in-workflows.md
> path docs/working/briefs/2026-12-25-push-rule-in-workflows.md M docs/reviews/override-log.md
> path docs/working/briefs/2026-12-25-push-rule-in-workflows.md A docs/reviews/security-review-2026-12-25-push-rule-in-workflows.md
> path docs/working/briefs/2026-12-25-push-rule-in-workflows.md M docs/working/briefs/2026-12-25-push-rule-in-workflows.md
> path docs/working/briefs/2026-12-25-push-rule-in-workflows.md A docs/working/research-2026-12-25-push-rule-in-workflows.md
> path docs/working/briefs/2026-12-25-push-rule-in-workflows.md M global-instructions/CLAUDE.md
> path docs/working/briefs/2026-12-25-push-rule-in-workflows.md M guides/cross-project-setup.md
> path docs/working/briefs/2026-12-25-push-rule-in-workflows.md M guides/parallel-sessions.md
> path docs/working/briefs/2026-12-25-push-rule-in-workflows.md M guides/pr-prep-quick-ref.md
> path docs/working/briefs/2026-12-25-push-rule-in-workflows.md M guides/skill-trigger-guide.md
> path docs/working/briefs/2026-12-25-push-rule-in-workflows.md M workflows/branch-strategy.md
> path docs/working/briefs/2026-12-25-push-rule-in-workflows.md M workflows/pr-prep.md
> rubric docs/working/briefs/2026-12-25-push-rule-in-workflows.md: clean docs/reviews/code-review-rubric-2026-12-25-push-rule-in-workflows.md: 0 red and 13 amber rows, none open
> rubric docs/working/briefs/2026-12-25-push-rule-in-workflows.md: fact-check-runs docs/reviews/code-review-rubric-2026-12-25-push-rule-in-workflows.md: 1, 3, 3 (the loop's own count, not checked)

What the build wrote when it finished, in its own words. In it, "F1 to F8" are the eight wording problems, "row 12" is the dev cycle's row in the table of workflows, and "confinement" is running tests cut off from the network and the rest of the machine:

> The workflows and guides now say what the owner's push rule says: while
> the owner is away, a session pushes without asking only for a draft pull
> request. All eight findings of the earlier review (F1 to F8, listed in
> docs/working/research-2026-12-25-post-hoc-review-slim-global.md) are fixed.
>
> What changed for a session that follows the text:
> - The integration refresh (rebuilding the shared test branch from open
>   pull requests, workflows/branch-strategy.md) opens its draft pull
>   request with a title and body, so the command works without a terminal.
> - A refresh no longer picks up the pull request an earlier refresh opened.
> - The prompt that asks to replace the shared dev branch named a command
>   that pushed the session's own dev, not the branch being approved. It now
>   names the right one. This was an older fault, found by the code review.
> - The global instructions changed by one word group: row 12 (the dev
>   cycle) joins the rows a question can trigger.
>
> Review: three passes of the code review, the most the loop allows. The
> last found no blocking problem. Its three small wording fixes came after
> it, so no pass has read them: one quick-reference row in
> workflows/branch-strategy.md and two phrases in the research doc.
> Tests: twelve suites pass (83 tests). They ran without confinement,
> because this container has no tool for it.
>
> Left for later, both older than this work and described in
> docs/working/research-2026-12-25-push-rule-in-workflows.md under "For the
> dev cycle":
> - The refresh pastes pull request branch names into git commands. Such a
>   name can hold shell code. Rated Medium and deferred.
> - Two small ideas: list more than 30 pull requests, and tie the dev
>   replacement to the exact commit the user was shown.
>
> Merging needs the owner: the brief's policy is review.
>
> Confidence: high
> Notes: older text was changed in one place outside F1 to F8, the prompt's
> push command above.
>
> Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>
> Claude-Session: https://claude.ai/code/session_01LnnDaF3Ysp6CBDgt8j727P

### Q-551 · merge-gate-2026-12-25-owner-entry-table-check-66faf2477d13
**Needs:** you: judgment · **Opened:** 2026-12-25 · **Status:** OPEN

Merge the warning that tells a session when a question it wrote for you has no options table?

**If you say no:** nothing points a session at the rules for questions while it writes one. After the install in Q-548 (the next release) those rules are in a guide, no longer in the instructions every session loads, so a question may reach you without its options.

**Open points:** the last fixes came after the last review pass: commit 5c0c28af (17 changed lines), 94f92978 (4) and d0769fe6 (1), in the script, the guide and a test ([3]); the warning reaches only a session that runs `questions.sh check`, which nothing runs by itself in your other repos ([3]); a single table row that starts with `[1]`, such as a footnote, counts as an options table, so that entry gets no warning ([3]); a command that merges `next-id`'s two output streams and keeps only the first line can now end with an error status after the ID is printed, and the build found no such command in this repo ([3]); an older bug in the same script stays: `next-id` runs a command hidden in a malformed entry heading, which I reproduced on main in a scratch repo ([3], or later: it is on the roadmap). You are asked because the change edits gate code (`scripts/questions.sh`).

This is the guard for the risk named when you approved the shorter global instructions: that a session "writes you a question with no options table". The warning names the entry and the guide with the format, and blocks nothing. `next-id`, the command a session runs to get a new question's number, now also prints where the rules are. Tried on the 405 archived questions that needed your judgment, it flags 13, all rightly, the build says, and none of the last 100.

**How it was reviewed:** the committed rubric `docs/reviews/code-review-rubric-2026-12-25-owner-entry-table-check.md` has 0 red and 6 amber rows, none open; fact-check runs per pass in it: 1, 3, 3 (the loop's own count, not checked).

**What an attacker would want here:** text from a stranger, quoted in a question, that gets the script to run a command or print a false path. The new lines print an entry's ID and do not run it: the build's review tried 12 IDs holding shell code through both warnings, and none ran. The older bug above is the exception, in `next-id`.

- **Read:** on branch `feat/owner-entry-table-check`, `docs/working/research-2026-12-25-owner-entry-table-check.md`, section "For the dev cycle" (how to tell whether the warning helps or is noise).

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] merge** | It lands in the next cycle and takes effect at your next image install; one install can carry this, Q-550 (the workflows' push steps) and the release in Q-548 | None beyond that install | A session sees a needless warning, or a question still arrives with no table; one revert and an install undo it |
| **[2] drop** | The branch is not merged | None now | Questions without options reach you unnoticed, and nothing counts them |
| **[3] changes needed** | With no note, it asks for one more review pass over the last fixes, for the limits named above to be narrowed where that is cheap, and for the older bug to be fixed here; or say what you want instead | A sentence, and a second look | One more build run for little gain |

- **Blocks:** the roadmap's In flight item about a warning for questions with no options table, and the fix for the older `next-id` bug, which changes the same lines.
- **Interim:** nothing is merged; `check` still catches grammar mistakes, not a missing table.
- **If the answer differs:** [3] sends it back to its build, which has three runs left.

Tip: `66faf2477d13768bccb456987fb160c5d412a48b`. What the gate printed (`scripts/questions.sh` is gate code, and `guides/owner-questions.md` is on your never-self-merge line; self-merge would have refused both):

> ok docs/working/briefs/2026-12-25-owner-entry-table-check.md 66faf2477d13768bccb456987fb160c5d412a48b 70fcb8f2856cddeac2ddbccf04b6adc8be8b4a9a
> path docs/working/briefs/2026-12-25-owner-entry-table-check.md A docs/reviews/api-consistency-review-2026-12-25-owner-entry-table-check.md
> path docs/working/briefs/2026-12-25-owner-entry-table-check.md A docs/reviews/code-fact-check-report-2026-12-25-owner-entry-table-check.md
> path docs/working/briefs/2026-12-25-owner-entry-table-check.md A docs/reviews/code-fact-check-report-r1-2026-12-25-owner-entry-table-check.md
> path docs/working/briefs/2026-12-25-owner-entry-table-check.md A docs/reviews/code-fact-check-report-r2-2026-12-25-owner-entry-table-check.md
> path docs/working/briefs/2026-12-25-owner-entry-table-check.md A docs/reviews/code-fact-check-report-r3-2026-12-25-owner-entry-table-check.md
> path docs/working/briefs/2026-12-25-owner-entry-table-check.md A docs/reviews/code-fact-check-submitted-claims-2026-12-25-owner-entry-table-check.md
> path docs/working/briefs/2026-12-25-owner-entry-table-check.md A docs/reviews/code-review-rubric-2026-12-25-owner-entry-table-check.md
> path docs/working/briefs/2026-12-25-owner-entry-table-check.md M docs/reviews/override-log.md
> path docs/working/briefs/2026-12-25-owner-entry-table-check.md A docs/reviews/performance-review-2026-12-25-owner-entry-table-check.md
> path docs/working/briefs/2026-12-25-owner-entry-table-check.md A docs/reviews/security-review-2026-12-25-owner-entry-table-check.md
> path docs/working/briefs/2026-12-25-owner-entry-table-check.md M docs/working/briefs/2026-12-25-owner-entry-table-check.md
> path docs/working/briefs/2026-12-25-owner-entry-table-check.md A docs/working/plan-2026-12-25-owner-entry-table-check.md
> path docs/working/briefs/2026-12-25-owner-entry-table-check.md A docs/working/research-2026-12-25-owner-entry-table-check.md
> path docs/working/briefs/2026-12-25-owner-entry-table-check.md M guides/owner-questions.md
> path docs/working/briefs/2026-12-25-owner-entry-table-check.md M scripts/questions.sh
> path docs/working/briefs/2026-12-25-owner-entry-table-check.md M test/questions-doc.bats
> path docs/working/briefs/2026-12-25-owner-entry-table-check.md A test/scripts/questions-table.bats
> rubric docs/working/briefs/2026-12-25-owner-entry-table-check.md: clean docs/reviews/code-review-rubric-2026-12-25-owner-entry-table-check.md: 0 red and 6 amber rows, none open
> rubric docs/working/briefs/2026-12-25-owner-entry-table-check.md: fact-check-runs docs/reviews/code-review-rubric-2026-12-25-owner-entry-table-check.md: 1, 3, 3 (the loop's own count, not checked)

What the build wrote when it finished, in its own words. In it, "rubric A4", "C15" and the like are rows of its review checklist, "confinement" is running tests cut off from the network and the rest of the machine, and "status 141" is what a command returns when the reader of its output has gone:

> `scripts/questions.sh check` now warns, without failing, about each open
> `you: judgment` entry in the questions file that has no options table, and
> names the guide with the format. `next-id` prints the guide's path on stderr;
> its stdout is still only the ID.
>
> Tests: `scripts/confine-tests.sh --probe` exits 3 ("NO CONFINEMENT PRIMITIVE
> AVAILABLE"), so they ran unconfined through `scripts/run-tests.sh`. All 3046
> passed: a full run stopped at 990 for time and was resumed, four tests in
> health-check.bats failed on one lint warning in the new test file, and those
> four passed after the fix. The hermeticity lint is clean.
>
> Review: three passes of the code-review skill, the most the loop allows. The
> last raised three wording findings (rubric A4 to A6 in
> docs/reviews/code-review-rubric-2026-12-25-owner-entry-table-check.md). They
> are fixed. No review pass has read those fixes, nor two small ones made with
> them (C15 and C16: usage text, and `check` with a closed or full stderr).
>
> Known limits, none blocking:
> - A lone row such as `| [1] footnote |` counts as a table (rubric C7).
> - `next-id 2>&1 | head -n1` can now end with status 141, after the ID is
>   printed. No caller in the repo merges the two streams.
> - Merge entries are judged like other `you: judgment` entries. All 176 in the
>   archive have a table, so none would be flagged.
>
> Found on the way and not fixed (rubric C18): `next-id` runs a command placed
> in a malformed entry ID, because it puts the ID into bash arithmetic. It is
> older than this branch. The research doc's "For the dev cycle" section has
> the example and a one-line fix.
>
> Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>
> Claude-Session: https://claude.ai/code/session_01LnnDaF3Ysp6CBDgt8j727P
