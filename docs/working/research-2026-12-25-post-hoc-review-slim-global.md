**Nothing has to be fixed before the next image install. One command in `workflows/branch-strategy.md` fails as written, so fix it before a session next builds an integration branch in a repo that uses GitHub pull requests.**

# Post-hoc review of the shorter global instructions (merge c9669a5f)

- **Goal**: Review the part of merge c9669a5f that no review pass has read, and check that the files pointing at the old global instructions still work.
- **Problem framing**: Two commits and one merge combination reached main unread, in a file that every session loads at the next install. Considered and discarded: "the 26 KB cut itself needs another review" (three passes read it, and the owner approved it in Q-543).
- **Project state**: a report only · follows the merge the owner approved in Q-543 · not blocked (cite: c9669a5f)
- **Task status**: complete

## What was reviewed

| Part | What it changed |
|---|---|
| 16608b6f | Four sentences of `global-instructions/CLAUDE.md`; wording in three guides, a test comment, the owner profile and decision-log row 98. It also changed the roadmap, the owner's reading aid and that branch's review records, which were not reviewed here |
| a4c01bdb | The never line of `docs/dev-cycle.md` (the paths a build loop may not merge by itself), its test, and step 7 of `workflows/branch-strategy.md` |
| ed887f00, c9669a5f | The merges. `guides/README.md` combined cleanly with befa95ff (the push-back line in the briefing guide), and `guides/sub-agent-briefing.md` came from befa95ff unchanged |

How: one `/code-review` pass with one fact-check run (k=1), a security critic and an API-consistency critic. The performance critic was skipped, since the change is prose. The records are in `docs/reviews/`, under names ending in this brief's name, except that pass's fact-check report: it is at a8557a03, because later checks of this report replaced it. Of the files that 16608b6f and a4c01bdb changed, only `docs/roadmap.md` has changed on main since the merge [observed].

ed887f00 also hand-edited `docs/decisions/log.md` and `docs/roadmap.md`, to record the owner's answers. Row 98 states Q-543, Q-544 and Q-545 correctly [observed]. c9669a5f added nothing of its own.

## Findings

Severity is for a reader of this report; the rubric has the review's own tiers. "Older" means the text was there before this merge.

### F1. Medium: the new pull request command fails, after the push has gone out

`workflows/branch-strategy.md:333-334` (step 7 of "Integration branch refresh").

- **What happens:** `gh pr create --draft --base main --head dev-refresh-<YYYY-MM-DD>` has no title or body. With no terminal, as in an agent's shell, it exits 1 and creates nothing: "must provide `--title` and `--body` (or `--fill`) when not running interactively" [observed, gh 2.23.0, in a throwaway repo]. The `git push` on the line above has already run, so the branch is on the remote without a draft pull request.
- **Why it matters:** that is the push the step itself, and Q-544 [1] (while the owner is away, push only for a draft pull request), say to ask about first. The failure is loud and an agent will usually retry with the flags, so the harm is small.
- **Change line 334 to:** `gh pr create --draft --base main --head dev-refresh-<YYYY-MM-DD> --title "Integration refresh <YYYY-MM-DD>: do not merge" --body "Merges #<a>, #<b> for inspection only."`
- **Add after the block:** "Give PR numbers, not titles: the shell would run a backtick or `$(…)` in a title. If the draft PR can't be created, push nothing more to the branch and tell the user it is on the remote without one."

### F2. Medium: the next refresh picks up the last refresh's pull request

`workflows/branch-strategy.md:229-237` (step 1) and `:327-335` (step 7).

- **What happens:** step 1 takes every open pull request as the work to integrate, and `gh pr list --state open` includes drafts [inferred from its help text; not run, since this session has no GitHub login]. Step 7 now leaves one open, and nothing says to skip or close it. The next refresh would merge the old integration branch whole. In a local reproduction, a file from a closed pull request came back with no conflict [observed].
- **Why it matters:** step 4 says the old branch is "reference *only*". `workflows/pr-prep.md:105` and `:500` send sessions to the same step. Nothing tells a person who approves pull requests in batches not to merge this one into `main`.
- **Change line 237 to:** "Record the list, leaving out any `dev-refresh-*` PR: those are earlier refreshes, not work in flight. This is the set you are integrating."
- **Change the start of line 397 to:** "Each PR head on the recorded list was merged in". Line 252 is then too wide as well: start it with "**3. Merge the head branch of each PR on the recorded list.**", and in `:440` change "merge each PR head" to "merge each recorded PR head"
- **Add to step 7:** "This PR is for reading only. Never merge it into `main`. Once the refresh is promoted to `dev`, or a later refresh replaces it, ask the user whether to close it. Closing it does not include deleting its branch, which needs its own approval."

### F3. Low: other lines of the same workflow don't mention the draft pull request

`workflows/branch-strategy.md:401`, `:440` and `:356-358`: the "Done when" item, the quick-reference row and the sample approval prompt still describe a push alone.

- **`:401`:** "The fresh branch was pushed as its own ref and opened as a draft PR, or the user approved the push without one; the shared `dev` was **not** force-pushed without explicit human approval"
- **`:440`:** end with "push as new ref with a draft PR"
- **`:356-357`:** change only "stays up for review" to "and its draft PR stay up for review"
- **`:358`:** change "nothing is pushed" to "nothing more is pushed, and the draft PR stays open until you say", and the same words where `:366` quotes them to "nothing more is pushed"

### F4. Low: the direct-answer rule leaves out row 12

`global-instructions/CLAUDE.md:7`: "Answer a question directly, unless it is the kind row 3, 4 or 8 describes". Row 12 (the dev cycle) gives "what should we work on next" as an example, which is also a question. Read literally, a session answers it instead of starting the cycle. The dev-cycle skill's own description has the same phrase, so this will rarely matter. 16608b6f introduced it.

- **Change to:** "row 3, 4, 8 or 12"

### F5. Low: "Opening a PR" doesn't say that only a draft goes without asking (older)

`workflows/branch-strategy.md:94-99`: "push the feature branch and open a PR targeting main". The quick-reference row at `:434` says the same in fewer words. Step 7 of the same file now states the limit, so silence here can read as permission. The global file still forbids it.

- **Change `:434` to:** "Push feature branch, PR targets main (/away: only a draft without asking; /active: ask first)"
- **Add after the first sentence of `:94`:** "In /away mode, open it as a draft, and push ordinary updates to it while it stays one; any other PR or push needs asking first (Operating Modes). In /active mode, ask before either."

### F6. Low: pr-prep tells a session to push a rebased branch without saying it is a force-push (older)

`workflows/pr-prep.md:314` and `guides/pr-prep-quick-ref.md:65`. Step 4 rebases a branch that step 2 already pushed. If that rewrites commits, only a force-push works, and it needs approval in either mode. The new global sentence says "even after a rebase", so the rule is clear there.

- **Change `:314` to:** "If you opened a draft PR in step 2, push the rebased branch to trigger CI remotely. If the rebase rewrote commits, that is a force-push, which needs the user's approval in either mode; an ordinary push needs it in /active mode. Until you have it, rely on the local checks above."
- **Change the quick reference to:** "Push to trigger remote CI if draft PR exists (a force-push after a rebase: ask first)"

### F7. Low: the setup guide names the wrong script path

`guides/cross-project-setup.md:7`: "unless the project also has `scripts/questions.sh`". The copied text runs `~/.claude/scripts/questions.sh`, which the installer provides, and line 44 of the guide says not to copy `scripts/`. 16608b6f introduced it.

- **Change to:** "unless `~/.claude/scripts/questions.sh` is installed where the project's sessions run"

### F8. Low: two descriptions in the skill guide are loose (older)

- `guides/skill-trigger-guide.md:5` says it covers "all skills"; it names 25 of 37. The global file now says "most of them", which is right. **Change to:** "This guide also covers most of the other skills; the workflow routers are in `guides/workflow-selection.md`." The guide's own check (`:189` and `:207`) still expects every skill to be named, so reword it to match.
- `guides/skill-trigger-guide.md:126` says `code-simplifier` works for "reuse, quality and efficiency". Its own file says "clarity, consistency, and maintainability". The words are older, and 16608b6f reworked the line around them. **Change to** those three words.

### Noted, no change proposed

- `workflows/parallel-worktrees.md:62` asks for approval to delete merged branches, though the global file lets `git branch -d` of a merged branch go without asking. Older, and it errs on the safe side. (`workflows/branch-strategy.md:120` and `:436` ask too, rightly: they also delete the remote branch.)
- No text says whether a session may mark its own draft pull request ready while the owner is away. The old file didn't either.
- `docs/audiences/owner.md:17-18` names the old section "Returning to /active" in its list of evidence read. That is a record of what was read then, not a pointer.

## Do the files that point at the old text still work?

**What does not resolve: none.** The searches ran over `skills workflows guides patterns hooks scripts` at d1f35fb1:

```sh
rg -n -i 'global.?instructions|CLAUDE\.md|decision.tree|Operating Modes|Running questions|Gloss every|Debugging defaults|Batch fan-out|Tooling.discovery|Skill routing|Decision-helper|How workflows compose|Context Packing|Session Hygiene|Shared Thoughts|Commit triggers|Tool Preferences|Autonomous Commit|Route, don|global file|global rule|General Principles|Plugin-shipped|/away|/active|away mode|active mode|owner-questions|workflow-selection' skills workflows guides patterns hooks scripts
rg -n -i 'questions doc|autonomous commit|gh pr edit|REST API|harness.feedback|gated per|approval rules|sandbox-aware|commit and push|always.loaded|routing table' skills workflows guides patterns hooks scripts
rg -n -i '\brow (1|2|3|4|5|6|7|8|9|10|11|12)\b' skills workflows guides patterns hooks scripts
diff <(git show b0c72baf:global-instructions/CLAUDE.md | grep '^#') <(grep '^#' global-instructions/CLAUDE.md)
```

The API-consistency critic also searched for every bold phrase, heading and quoted phrase of the old file. Its report lists the commands. A file that restates a rule in quite different words, without naming the global file, would escape both.

The six files that the dev cycle's digest listed:

| File | What it points at | Resolves? |
|---|---|---|
| `scripts/health-check.sh` | The file's path; section names it expects only there ("Operating Modes", "Review Artifacts", "Session Hygiene", "Tool Preferences (sandbox-aware)", "Workflow & Skill Activation"); "shared thoughts" | Yes, all headings exist |
| `skills/code-review/references/chat-synthesis.md` | The route names in `guides/owner-questions.md` | Yes, under "Route, don't rank" |
| `skills/dev-cycle/SKILL.md` | "Operating Modes", "Gloss every reference", the `git branch -d` exemption, and "One judgment per entry" and terminal entries in `guides/owner-questions.md` | Yes |
| `workflows/branch-strategy.md` | "Operating Modes", in seven places | Yes; F1 to F3 are about its commands and summaries |
| `workflows/codebase-onboarding.md` | The "Codebase onboarding → RPI" note in `guides/workflow-selection.md` | Yes |
| `workflows/divergent-design.md` | "Debugging defaults"; the entry grammar in `guides/owner-questions.md` | Yes |

The other files that name a section or a rule:

| File | What it points at | Resolves? |
|---|---|---|
| `workflows/research-plan-implement.md` | "Debugging defaults" with its handoff document; plan gates listed under /active only; the `Fresh session for implementation` rule | Yes; the last is no longer a named rule, but "Session Hygiene" keeps it as a preference |
| `workflows/parallel-worktrees.md` | "Batch fan-out"; rows 2, 6, 7 and 11; the autonomous commit format | Yes; the format has no heading now, but is under "/away", "Log your decisions" |
| `workflows/pr-prep.md` | "Operating Modes"; the autonomous commit format's `Notes:` line | Yes, same place |
| `workflows/review-fix-loop.md` | The debugging defaults; the two modes | Yes |
| `skills/pr-prep/SKILL.md`, `skills/research-plan-implement/SKILL.md`, `skills/draft-review/SKILL.md`, `skills/code-review/SKILL.md` | The approval rules; the two modes | Yes |
| `skills/constraints-builder/` | The global file in general, as a place for working-style rules | Yes |
| `guides/workflow-selection.md`, `guides/skill-trigger-guide.md` | The decision tree, "Debugging defaults", "Skill routing", "Tooling discovery" | Yes |
| `guides/owner-questions.md` | "Gloss every reference"; the stop-and-wait bar under "/away" | Yes |
| `guides/skill-creation.md`, `guides/cross-project-setup.md`, `guides/debugging-examples.md` | The routing table, "Debugging defaults", "Workflow & Skill Activation", "Review Artifacts", "Shared Thoughts" | Yes; F7 is about a script path |
| `guides/README.md`, `guides/pr-prep-quick-ref.md`, `patterns/requesting-user-input.md` | The debugging defaults; /away mode | Yes |
| `hooks/batch-feedback-routing-reminder.sh`, `hooks/dd-routing-reminder.sh` | Row 2 and "Batch fan-out"; row 3 coming before brainstorming | Yes |
| `scripts/build-loop.sh`, `scripts/questions.sh` | "Gloss every reference"; the installed script path | Yes |

The remaining hits name the file as a path to guard, scan, copy or leave unloaded (`hooks/guard-trusted-writes.py`, `hooks/wiring.json`, `scripts/claude_config_audit.py`, `scripts/lite-review.py`, `scripts/lib/dev-cycle-read.sh`, the cc-isolated, bare-host and security guides), or only use a word such as "shared thoughts". None depends on a section. Every guide and workflow that the global file names exists [observed].

## "Operating Modes", rule by rule

**No approval, stop or secrets rule is lost, and none is looser.** One is stricter than the old text, as the owner chose in Q-544 [1].

| Rule | Old file (b0c72baf) | New file | Verdict |
|---|---|---|---|
| Starts in away; if unsure, use away and ask | yes | yes | Same |
| Confirm a mode switch, name the main change | yes; the sample said "commit and push autonomously" | yes, no sample | Same; the sample contradicted Q-544 [1] |
| No approval for reading, editing, tests, working docs | both modes | both modes | Same |
| Approval in either mode: force-push, `git reset --hard`, dropping tables, deleting branches (except `-d` of a merged one), anything irreversible | yes | yes | Same |
| Active: approval to commit, push, create or update a pull request, pass a plan gate, make an unplanned design decision | yes | yes | Same |
| Active: say what is ambiguous and wait | yes | yes | Same |
| Away: commits and low-risk judgment calls without asking | yes | yes | Same |
| Away: open a draft pull request | yes, push not mentioned | yes, with the push of the branch made for it | As Q-544 [1] |
| Away: later ordinary pushes to it | not stated | yes, while it is a draft | As Q-544 [1] |
| Away: any other push | not stated | ask first | Stricter, as Q-544 [1] chose |
| Away: force-push after a rebase | approval, by the general rule | approval, stated | Same |
| Stop and wait on a conflict that would discard a change, or anything irreversible | yes | yes | Same |
| Defer, file and continue | yes | yes | Same |
| `Confidence:` and `Notes:` in commits; a summary when the owner returns | yes | yes | Same |
| Never close a question by inference | global file | one sentence there, in full in the guide | Same |
| No secrets in harness-feedback entries | yes, in another section | same words | Same; neither file has a secrets rule in this section |

## The command added to the branch-strategy workflow

- **Order:** right. `--head` makes `gh` skip its own push, so the branch has to be on the remote first.
- **Branch name:** right. It is the `dev-refresh-<YYYY-MM-DD>` branch that step 2 creates, and step 2 cuts it from `main`, the pull request's base.
- **The sentence about modes:** right for both.
- **The command itself:** fails as written (F1), and what it creates disturbs the next run (F2).

## Invariants

- The owner's choices in Q-543 to Q-545 stand; no finding asks to change one.
- The never line covers what Q-545 [1] asked for: `scripts/build-loop.sh --settings` prints it as set, and the gate's own pattern matches `guides/owner-questions.md` and no other guide [observed]. A full refused merge was not run.

## Prior art

The branch's own three passes: `docs/reviews/code-review-rubric-2026-12-25-_feat..slim-global-instructions.md`. Its row A2 is Q-545, now applied.

## Prior failures

Searched `docs/failure-patterns.md` for `dangling|gh-pr|branch-strategy|cross-reference|stale-pointer`:

- FP-008: a reference left behind after a removal. It is why the pointer check above also searches for the dropped headings.
- FP-147 (an exit status lost through a process substitution) and FP-167 (a dangling symlink): neither applies to prose.

## Gotchas

- Failure-pattern grep: FP-008, FP-147, FP-167 (see Prior failures section)
- An agent's shell has no terminal, so a workflow command that would prompt a person fails there. A command added to a workflow needs a run with standard input closed.

## Choices made in this loop

- No plan document: the brief is the plan, and its scope allows only this report, the brief's status line and the review records. No choice had three or more viable options, so divergent design was not run.
- The critics ran although the fact-check had already found a blocking-tier item. The review skill allows skipping them then, because a later pass follows the fix. No fix follows here.
- Three review passes, the most the loop allows: one on the merge, two on this report. The last pass's corrections to this report were not read by a further pass.

## Tests

`scripts/confine-tests.sh --probe` exits 3: "confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run." So this relies on `scripts/run-tests.sh --all` with the three suites the brief names, run at d1f35fb1 (exit 0, 94 of 94 pass) and again at 5ebc4ec3 with this report in the tree and two review-format suites added (exit 0, 138 of 138 pass), and on `scripts/hermeticity-lint --root .` (pass).

## Files read

Last verified: 2026-12-25

- global-instructions/CLAUDE.md
- docs/dev-cycle.md
- docs/decisions/log.md
- docs/audiences/owner.md
- docs/working/questions-archive.md
- guides/
- workflows/branch-strategy.md
- workflows/pr-prep.md
- workflows/parallel-worktrees.md
- workflows/research-plan-implement.md
- skills/dev-cycle/SKILL.md
- skills/code-review/references/chat-synthesis.md
- hooks/batch-feedback-routing-reminder.sh
- hooks/dd-routing-reminder.sh
- scripts/health-check.sh
- scripts/build-loop.sh
- test/scripts/build-loop-read.bats

## For the dev cycle

Nothing here is fixed. The install does not need to wait, but it is what delivers the faulty step: the copy installed now has no `gh pr create` line. Two pieces of work to brief, both needing the owner's approval to merge:

1. **Make the branch-strategy and pr-prep push steps match the push rule: F1, F2, F3, F5 and F6.** Files: `workflows/branch-strategy.md`, `workflows/pr-prep.md`, `guides/pr-prep-quick-ref.md`. The first two are on the never line. F1 and F2 are the reason to do it; the rest are one-line edits in the same files. Test: run the new `gh pr create` line in a throwaway repo with standard input closed, and see it get past the title and body check. F7 and F8 (`guides/cross-project-setup.md`, `guides/skill-trigger-guide.md`) are small wording fixes, the guide's own check at `:189` and `:207` included, that can ride along, or go alone in a brief that merges itself.
2. **Add row 12 to the direct-answer sentence: F4.** One word in `global-instructions/CLAUDE.md`. It is not worth its own merge question; put it in the next change to that file.

One pattern to watch for: a4c01bdb changed one sentence to match an owner's answer and left the summaries further down the same file as they were. A brief that applies an answer could ask for a search of the whole file for the changed step.
