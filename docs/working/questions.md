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
| [Q-548](#q-548--image-lag) | you: terminal | Install the release that carries the shorter global instructions and the wrong-brief stop, both approved by... | 2026-12-25 |
<!-- index:end -->

## Open

### Q-548 · image-lag
**Needs:** you: terminal · **Opened:** 2026-12-25 · **Status:** OPEN

Install the release that carries the shorter global instructions and the wrong-brief stop, both approved by you today?

**If you say no:** sessions keep loading the 39 KB instructions, and a build with a wrong brief still ends as a question to you. Nothing breaks.

**No hurry.** Nothing has to be fixed before you install. Three reasons to wait a little: a new sandbox launch ends the two builds still running; one of them makes the question script warn about a question with no options table, which helps most when it arrives with the shorter instructions; and if you answer Q-550 (below: the workflows' push steps) first, one install carries that too. The cycle rewrites this entry as builds land.

- C (the image): `8e4c1ed17828d8b22f7f635bd4cf418d0217d3ea`; M (main): `4104e550569d2e4c6079f54b1cda8034a7bfea87`
- **Fully checked:** the full check (every test and lint in the repo) passed on `35ccbc5e`: 3,034 tests, no failure. Only the cycle's own records have merged since. It cannot build the image, so the install is the first test of that.
- **Merged without your review:**
  - `befa95ff Merge branch 'docs/sub-agent-push-back' (build-loop self-merge)`: the briefing guide now says that "this brief looks wrong" is an acceptable answer from an agent. Two guides, 17 lines.
  - `4d2836c5 Merge branch 'review/post-hoc-slim-global' (build-loop self-merge)`: the review of those last edits, documents only. It found no lost approval, stop or secrets rule, and eight wording problems, whose fixes wait for your answer to Q-550.
- **What changes for you:**
  - `c9669a5f` (Q-543 [1], Q-544 [1], Q-545 [1]): every session loads about 13 KB of instructions, not 39 KB; the detail is in guides it opens when needed. While you are away, a session pushes without asking only for a draft pull request. A build needs your review to change the guide that holds the rules for questions to you.
  - `0cba36d7` (Q-547 [1]): a build can stop because its brief rests on something false. The cycle checks the claim and fixes, drops or sends back the brief itself, and asks you only when one of your own decisions is in doubt.
- Routine: 20 other landings: cycle records and your answers.
- Full list: `git -c log.showSignature=false log --first-parent --format='%h %s' 8e4c1ed17828..4104e550569d2e4c6079f54b1cda8034a7bfea87`
- Paths changed outside `docs/`: `AGENTS.md`, `GEMINI.md`, `global-instructions/CLAUDE.md`, `guides/README.md`, `guides/cross-project-setup.md`, `guides/owner-questions.md`, `guides/skill-creation.md`, `guides/skill-trigger-guide.md`, `guides/sub-agent-briefing.md`, `guides/workflow-selection.md`, `scripts/build-loop.sh`, `scripts/health-check.sh`, `skills/code-review/references/chat-synthesis.md`, `skills/dev-cycle/SKILL.md`, `workflows/branch-strategy.md`, `workflows/codebase-onboarding.md`, `workflows/divergent-design.md`; under `profiles/`: 1 path; under `test/`: 5 paths; under `docs/`: 52 paths.

**Also at this release:** these are the watches' own asks, not checked as the paste is.
- Ask: nothing this time. The three lines about a fresh bless (the review record of the sandbox's settings) are wanted only when a release changes `devcontainer-config/` or `hooks/`, and this one changes neither (for watch Q-167, which waits to read the hints a fresh bless prints)
- Ask: after the install, start `cc-isolated` on this repository, exit the session without doing anything, and say whether the exit printed a line starting `WARNING:` (none is expected) (for watch Q-496, the host check of the script that scans a checkout when a session ends)

```
sh -c 'n=0; if cd "/home/magfrump/claude-workflows"; then n=1; fi; if h="$(git rev-parse HEAD)" && test "$h" = "$(git rev-parse refs/heads/main)"; then n=$((n+1)); else echo "release refused: this checkout is not at the tip of main"; fi; for p in scripts/build-loop.sh scripts/cc-mod-check.sh scripts/d6.sh scripts/dev-cycle.sh scripts/questions.sh scripts/lib/ skills/dev-cycle/ devcontainer-config/cc-exit-scan.sh devcontainer-config/cc-gitdir.sh devcontainer-config/install.sh; do if g="$(git rev-parse "HEAD:$p")" && test "$g" = "$(git rev-parse "4104e550569d2e4c6079f54b1cda8034a7bfea87:$p")"; then n=$((n+1)); else echo "release refused: $p changed after 4104e550569d2e4c6079f54b1cda8034a7bfea87: run the dev cycle for a new paste"; fi; done; case "$n" in 12) ./devcontainer-config/install.sh;; *) echo "release refused: $n of 12 checks passed"; false;; esac'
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
