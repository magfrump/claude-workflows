# The push rule in the workflows and guides

- **Goal**: Make the workflows and guides that tell a session to push or open a pull request say what the owner's rule says, with commands that work in an agent's shell.
- **Problem framing**: Text around the rule is wrong or silent in five places (F1, F2, F3, F5 and F6 of the post-hoc review), so a session that follows the step can break the rule or leave a branch pushed with no pull request. The review's other three findings (F4, F7, F8) are small wording fixes that ride along. Considered and discarded: "the rule itself needs clearer words" (the owner chose it in Q-544 [1], and the global instructions state it in full).
- **Project state**: text fixes to seven files · follows the post-hoc review of the shorter global instructions · not blocked (cite: docs/working/research-2026-12-25-post-hoc-review-slim-global.md)
- **Task status**: complete

## What exists

The rule is in "Operating Modes" in `global-instructions/CLAUDE.md`. In /away mode a session may, without asking, open a draft pull request, push the branch it made for one, and push ordinary updates to it while it stays a draft. Any other push needs asking first. A force-push needs approval in either mode. In /active mode every push and pull request needs asking first.

The post-hoc review lists F1 to F8 with draft replacement words. This is what each became.

| Finding | Result | Where it differs from the review's draft words, and why |
|---|---|---|
| F1, `gh pr create` without title or body | Fixed | The command is the same. The sentence after it says to ask before pushing again, which is what the rule already requires, in place of "push nothing more" |
| F2, a refresh picks up the last refresh's pull request | Fixed | The exclusion is a filter in step 1's `--jq`, on a head named `dev-refresh-` and a year, so nobody has to remember it. "Ask the user whether to close it" became "tell the user it can be closed": asking would be an approval the rule does not have (criterion 5) |
| F3, summaries that describe a push alone | Fixed | As drafted, plus two cases: a draft pull request that could not be created, and a prompt without one |
| F4, row 12 missing from the direct-answer sentence | Fixed | As drafted; the file is under its 15,000-byte limit |
| F5, "Opening a PR" silent on the limit | Fixed | Same meaning, plus a sentence on the force-push after a rebase |
| F6, a push after a rebase | Fixed | The /active half moved to one sentence in pr-prep's "GitHub PR" path, which covers steps 2, 5a and 6 too. The local-merge path already had such a sentence |
| F7, wrong script path in the setup guide | Fixed | As drafted |
| F8, two loose descriptions in the skill guide | Fixed | The guide's own check now lists the skills left out, for a person to read, since 12 are |

Some lines that the review did not name also changed, to keep summaries in step with F2 and F6. Three places outside the findings were changed too: two turned up in the search below, and the code review found the third.

- `workflows/branch-strategy.md`, stale-branch triage: "open the PR now" now links to "Opening a PR", which has the limit.
- `guides/parallel-sessions.md`, handoff across time zones: "push all branches, open draft PRs" now says to push each finished branch and open a draft PR for it. The old words also covered branches with no pull request.
- `workflows/branch-strategy.md`, the "Promote now" option of the sample prompt: its command pushed the session's local `dev`, not the refresh branch the user was approving. Run in a throwaway repository, it changed nothing, or published an unreviewed local commit. It now names the refresh branch.

## The search (criterion 3)

Run over `skills/ workflows/ guides/ patterns/`:

```sh
rg -n -i 'git push|gh pr|push(ed|es|ing)?\b|open (a|the) (draft )?(pr|pull)|draft pr|pull request' skills workflows guides patterns
rg -n 'gh (pr|api|issue)|force-with-lease|--force' skills workflows guides patterns
rg -n -i 'push|pull request|\bPRs?\b' workflows/parallel-worktrees.md workflows/spike.md workflows/task-decomposition.md workflows/codebase-onboarding.md guides/parallel-sessions.md guides/pr-review-doc-inclusion.md guides/workflow-selection.md guides/sandbox-tool-map.md skills/branch-strategy/SKILL.md skills/pr-prep/SKILL.md skills/dev-cycle/SKILL.md skills/self-eval/SKILL.md
```

Every hit line was read, and these passages in context: `workflows/branch-strategy.md` and `workflows/pr-prep.md` whole, `guides/pr-prep-quick-ref.md` whole, the merging and handoff sections of `guides/parallel-sessions.md`. After the change none contradicts the rule. Left as they are:

- `workflows/branch-strategy.md`, resetting `dev` and deleting merged branches: both already say they need approval.
- `skills/pr-prep/SKILL.md` already points at the approval rules, and `skills/branch-strategy/SKILL.md` says replacing a shared branch always needs approval.
- `guides/cc-isolated-usage.md`, `guides/devcontainer-setup.md`: `cc-push` is the user's own command on the host.
- `skills/code-review/SKILL.md`: its `gh` calls only read.

## Invariants

- The rule's wording is untouched; one word group changed in `global-instructions/CLAUDE.md` (F4).
- No new approval or stop. Each "ask" added restates one in "Operating Modes" [observed].

## Prior art

The local-merge path in `workflows/pr-prep.md` points at the Operating Modes in one sentence. The new sentence in the GitHub path follows it.

## Gotchas

- Failure-pattern grep: FP-008, FP-147, FP-167 (see Prior failures section)
- An agent's shell has no terminal, so a command that would prompt fails there.
- `gh pr list` returns 30 pull requests unless told otherwise [inferred from its help text], so step 1's "all open PRs" is not true in a repo with more. Older, and outside this brief.

## Prior failures

Searched `docs/failure-patterns.md` for `branch-strategy|gh-pr|non-interactive|cross-reference|stale-pointer|dangling`:

- FP-008: a reference left behind after a change. It is why each changed step was followed to its summaries, "Done when" items and quick-reference rows.
- FP-147 (an exit status lost through a process substitution) and FP-167 (a dangling symlink): neither applies to prose.

## Choices made in this loop

- No plan document: the brief and the review's draft words are the plan. No choice had three or more viable options, so divergent design was not run.
- Filter in the command, or a sentence telling the reader to skip those pull requests: the filter, by S4 (mechanical steps go in code, `docs/constraints.md`).

## Checks

The three commands were cut out of the workflow file and run in a throwaway repository with standard input closed [observed]:

| Command | Before | After |
|---|---|---|
| `gh pr create`, real gh 2.23.0, fake token, unresolvable host | exit 1, "must provide `--title` and `--body`" | gets past that check, then "error connecting to github.invalid" |
| `gh pr create`, strict stub | exit 1 | exit 0, title and body arrive as one argument each |
| `gh pr list` filter, stub that feeds the filter to `jq` | lists the old `dev-refresh-…` pull request | leaves it out and keeps `feat/dev-refresh-x`; a title with backticks and `$(…)` is printed, not run |
| "Promote now" push, from the refresh branch to a local bare remote | "Everything up-to-date" and `dev` unchanged; with an unpushed commit on local `dev`, that commit is published | the remote `dev` is the refresh branch's tip in both cases |

Tests: twelve suites that read these files, `test/agents-gemini-sync.bats` and `test/skills/workflow-routers.bats` among them, pass through `scripts/run-tests.sh`, and `scripts/hermeticity-lint --root .` exits 0 [observed]. They ran unconfined: `scripts/confine-tests.sh --probe` exits 3 with "confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run."

## Files read

Last verified: 2026-12-25

- global-instructions/CLAUDE.md
- docs/constraints.md
- docs/working/research-2026-12-25-post-hoc-review-slim-global.md
- workflows/branch-strategy.md
- workflows/pr-prep.md
- workflows/review-fix-loop.md
- workflows/research-plan-implement.md
- guides/pr-prep-quick-ref.md
- guides/parallel-sessions.md
- guides/cross-project-setup.md
- guides/skill-trigger-guide.md
- skills/pr-prep/SKILL.md
- skills/branch-strategy/SKILL.md

## For the dev cycle

- All eight findings are fixed. Rows R1 and A1 to A5 of `docs/reviews/code-review-rubric-2026-12-25-post-hoc-review-slim-global.md`, split off to this unit, are covered.
- Merging needs the owner: the brief's policy is review, and the change touches the global instructions and two workflows.
- For a follow-up, older than this work: steps 3 and 5 of the integration refresh paste each pull request's branch name into `git fetch` and `git merge`. Git allows `;` and `$(…)` in a branch name, so a name from outside could run a command. `git fetch origin pull/<n>/head` and `git merge FETCH_HEAD` use the number instead, and also work for a pull request from a fork. The security reviewer rated it Medium; it is deferred in `docs/reviews/override-log.md`.
- One idea, not acted on: `gh pr list` stops at 30 pull requests by default, so step 1 of the integration refresh would miss some in a repo with more. Adding `--limit 1000` would fix it.
- Another, from the last security pass (Informational): the "Promote now" push is refused if the shared `dev` moved, but not after a fresh `git fetch`. `--force-with-lease=dev:<sha>`, with the tip the user was shown, would refuse it then too.
