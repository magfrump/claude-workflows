# Research: one full code-review skill pass against one hand-briefed reviewer

- **Goal**: Run the measurement the owner asked for in the answer Q-377 [4] ("measure now"; Q-377 is the archived entry on build loops reviewing below the recorded policy): one full pass of the code-review skill and one hand-briefed reviewer over the same change, with the tokens each spent, the findings each made, and which findings would have changed what merged.
- **Problem framing**: Nine of the last ten code merges were reviewed by one hand-briefed reviewer per pass, not by the code-review skill (`docs/working/research-2026-11-25-fact-check-policy-practice.md`, section 2). The owner will choose between restoring the policy and making the lighter review the rule, and the last per-pass cost figure for this repo's own changes is from August. Considered and discarded: reusing the 2026-11-19 A8 pass on the csp benchmark cell as the skill side (it is a Next.js change in another repo, not a build-loop unit of this one, so it says little about "what merged" here).
- **Project state**: measurement, run by hand in one session on the owner's request · roadmap item "Agent: measure a full code-review pass against one reviewer" under Now · not blocked
- **Task status**: in progress (plan and estimate written; nothing dispatched yet)

Words used here. A **pass** is one review round over a branch. The **skill pass** is `/code-review` as `skills/code-review/SKILL.md` states it: fact-check runs first (agents that check the claims in comments, docs and commit messages against the code), then a panel of critics (security, performance and others, chosen by what the diff touches), then a check of the critics' own claims, then a rubric. The **one reviewer** is a single general-purpose agent given a short brief written by hand, which is how build loops have reviewed since about 2026-11-20. A **build loop** is an agent that builds one brief on its own branch.

## Plan and estimate (written before anything ran)

### The change both sides read

The `board.sh answer-file` unit, branch `feat/board-answer-file`, at the commit its first reviewer read: `ad2dcd30..e69bb568` (two commits; six files, 361 lines added and 27 removed; the diff is 40,874 bytes). It merged at 33abb585 on 2026-11-24, on the owner's answer to its merge entry.

Why this one, by rule and not by what it might show: it is the newest row of the ten in the earlier research's table that both changed program code and was reviewed by one reviewer (row 1 changed five test stamp files and did run the skill's fact-check stage). It is also one of the three board units the Q-377 entry named as merged on one reader's pass.

What makes it a good subject:

- The first reviewer's brief survives word for word in the loop's transcript (1,994 characters), with its report and its token count (113,709, on Opus 5.5). So the one-reviewer side can be run again from the same words.
- What merged is known: the loop's fixes after that review are commits 693117be and a9fd9c7e, and the merged tip is 2798b011.
- The same files were changed again a day later by `fix/board-answer-paste-on-early-stop` (merged dcb63ad5), whose review found more. That is a second source for "was this defect real".

### The two sides

| Side | What runs | Model | Reads |
|---|---|---|---|
| Skill pass | `/code-review` with no `--loop-pass`, as the skill is written: three fact-check runs, the critics its gate selects, the check of submitted claims, the rubric. The session is the orchestrator, as a build loop would be | Opus 5.5 for every review agent (the skill pins it) | its own clone |
| One reviewer | One general-purpose agent, given the original loop's brief with only the paths changed | Fable 5.2, inherited from the session, as a loop's reviewer inherits today | its own clone |
| On record, not re-run | The original reviewer of 2026-11-24 | Opus 5.5 | the loop's worktree at the time |

The session model changed from Opus 5.5 to Fable 5.2 between the original review and today, so the fresh reviewer and the original differ in model as well as in draw. The skill's agents stay on Opus 5.5 either way. Both are reported.

The skill pass runs without `--loop-pass` because that is the larger of the two shapes the policy names (three fact-check runs, not one). Each fact-check run is a ledger row of its own, so the cost and the catch of the one-run shape can be read from the same pass with no second run.

### Keeping the sides apart

- Each side reviews its own clone, made with `git fetch` of e69bb568 alone, so the clone holds no later commit: not the loop's fixes, not its review record, not the follow-up branch. Each brief tells its agent to stay inside its clone.
- The reviewer's brief is the original text. The skill's prompts are assembled as the skill says. Neither is given anything from the original review's findings or from the other side.
- The one reviewer is dispatched before the skill's first stage returns.

### How findings are judged

For each finding from either side: is it true of the code at e69bb568 (read, and run where that is cheap); was it fixed in what merged (2798b011); is it fixed on main today. A finding "would have changed what merged" when it is true, was not fixed in what merged, and sits at red or amber by the skill's own tier rule (the tiers a loop must fix or must answer). Findings the original loop fixed before merge are counted apart: they changed what merged, as happened.

One change and one draw per side: this shows what each side costs on a unit of this size and what each caught this time. It is not a recall rate.

### Token estimate

The instrument is the one the A8 measurement used (`runs/review-arms/a8-2026-11-20/token-ledger.md`): `subagent_tokens` from each agent's task notification, one ledger row per agent as it arrives. It counts the agent's final context, not every token processed, and it does not count the orchestrating session.

| Part | Estimate | Basis |
|---|---|---|
| Skill pass | 0.9M to 1.3M, 8 to 10 agents | A8 on 2026-11-19/20: 852k to 899k on a small cell with 9 agents, 1.27M on a 53.7k-byte diff with 10 |
| One reviewer | 0.11M to 0.15M | the original reviewer's 113,709 |
| Fact-check of this write-up, one run | 0.15M to 0.2M | the earlier research doc's runs, 135k to 199k each |
| **All** | **1.2M to 1.65M** | |

Stop line: if the skill pass's running total passes 1.6M, stop it, record what ran and say so.

### Where the records go

`runs/review-arms/q377-2026-11-25/`: `token-ledger.md`, `manifest.json`, each agent's report, the rubric, the reviewer's brief and report, and `results.md`. Nothing is written under `docs/reviews/` for the reviewed change.

### Not in scope

Changing any fact-check count, the code-review skill or a workflow; the lite-review question deferred on 2026-10-20; a second change or a second draw of the skill pass.
