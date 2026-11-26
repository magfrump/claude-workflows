# One full code-review skill pass against one hand-briefed reviewer (2026-11-25)

This is the measurement the owner asked for in the answer Q-377 [4] (Q-377 is the archived entry on build loops reviewing below the recorded policy). Plan and estimate, committed before anything ran: `docs/working/research-2026-11-25-skill-pass-vs-one-reviewer.md`. Per-agent rows: `token-ledger.md`. Totals: `manifest.json`. Every report is in `one-reviewer/` and `skill-pass/`; my own checks of the findings are in `grading/`.

Words used here. The **skill pass** is `/code-review` as `skills/code-review/SKILL.md` states it: fact-check runs (agents that check what comments, docs and commit messages claim against the code), then a panel of critics, then a check of the critics' own claims, then a rubric with red rows (must fix), amber rows (fix or answer on the record) and green rows (advisory). The **one reviewer** is a single general-purpose agent given a short brief written by hand, which is how build loops review today. A **build loop** is an agent that builds one brief on its own branch.

## Short answer

- **Cost.** The skill pass spent 1,267,118 tokens over 8 agents. One reviewer spent 148,954 (today, on Fable 5.2) or 113,709 (the original, on Opus 5.5). That is 8.5 and 11.1 times as much.
- **The defect that was fixed before merge** (one failed answer ends the whole `answer-file` run) was found by every reviewer on both sides.
- **Three real defects are on main today that the original one-reviewer pass let through.** I re-ran each on main. Today's one reviewer found two of them. The skill pass found a different two. Neither side found all three.
- **What only the skill pass produced:** a path by which text from a registered repo becomes the owner's answer (found by its last stage), nine documentation-accuracy rows, and one design row. **What only the one reviewer produced:** an answer written to the wrong project under a mistyped header.
- This is one change and one draw of each side. It prices a pass on a unit of this size and shows what each caught this time. It is not a catch rate.

## 1. What ran

The change both sides read is the `board.sh answer-file` unit at the commit its first reviewer read on 2026-11-24: `ad2dcd30..e69bb568`, six files, 361 lines added and 27 removed. It merged at 33abb585 (branch tip 2798b011). Each side reviewed its own clone holding no later commit.

| Side | What ran | Model |
|---|---|---|
| One reviewer, original | The loop's first reviewer on 2026-11-24. Not re-run: its brief, report and token count are from the loop's transcript | Opus 5.5 |
| One reviewer, fresh | One agent given the original brief word for word, with only the paths changed | Fable 5.2, inherited from the session as a loop's reviewer inherits today |
| Skill pass | Three fact-check runs; security, performance, API-consistency and architecture critics; one run on 14 claims the critics submitted; merge and rubric by the session | Opus 5.5 for all 8 agents (the skill pins it) |

The session model changed between the two one-reviewer runs, so they differ in model as well as in draw, and this run cannot say which of the two explains the difference between them.

## 2. Tokens

The instrument is `subagent_tokens` from each agent's task notification, as in the A8 measurement (`runs/review-arms/a8-2026-11-20/results.md`). It counts each agent's final context and does not count the orchestrating session.

| Side | Agents | Tokens | Agent time |
|---|---|---|---|
| One reviewer, original (Opus 5.5) | 1 | 113,709 | 227 s |
| One reviewer, fresh (Fable 5.2) | 1 | 148,954 | 405 s |
| **Skill pass, all agents** | **8** | **1,267,118** | 1,631 s over three stages run one after another |
| — fact-check, three runs | 3 | 551,072 (182,616 / 193,839 / 174,617) | |
| — four critics | 4 | 532,769 (security 155,180, architecture 133,800, API-consistency 125,534, performance 118,255) | |
| — check of the critics' claims | 1 | 183,277 | |

- The estimate was 0.9M to 1.3M for the skill pass and 0.11M to 0.15M for the reviewer. Both came in at the top of their ranges. The 1.6M stop line was not reached.
- **The one-run shape** (one fact-check run and the critics, which is what the skill runs on a loop pass, where the check of the critics' claims is also skipped): 707,386 to 726,608 tokens, read off the same pass. That is 4.7 to 4.9 times today's reviewer.
- **A loop pass would have stopped early on this change.** Under `--loop-pass` the skill stops a pass once the fact-check confirms a defect in behaviour, and all three fact-check runs found one here. That pass would have cost one fact-check run, 174,617 to 193,839 tokens, and the critics would have run on a later pass. I read this off the skill's rule; no loop pass was run.
- For scale: the original loop's whole review of this unit was three one-reviewer passes, 310,144 tokens in all (113,709, 97,523 and 98,912, from the transcripts).
- Not in these figures: the session's own work. For the skill pass that was reading about 143 KB of skill text and references, reading eight reports, merging three fact-check reports of 50 to 60 KB each, and writing the rubric. For the reviewer it was a 2 KB brief and an 8.6 KB report.

## 3. What each side found

"Checked" is my own check, not a reviewer's: the commands and output are in `grading/`. The merged tip is 2798b011; main is 13c1c792.

### Defects in behaviour

| # | Defect | Original reviewer | Fresh reviewer | Skill pass | In what merged | On main today |
|---|---|---|---|---|---|---|
| D1 | One answer that fails in an unexpected way ends the whole `answer-file` run: later lines never run, no footer, and an earlier exit 3 becomes 1 (`run_answer`, `scripts/lib/board-answer.sh:176-181`) | **found**, major, reproduced | **found**, major, reproduced | **found**, red: all three fact-check runs and three of four critics | fixed (693117be) | fixed |
| D2 | A typo'd answer with no colon (`run-the-paste[2]`) is skipped with nothing printed; beside one good line the run exits 0. The guide says a typo "is never dropped silently" | missed; its report says such lines "all produce IGNORED" | **found**, minor | **found**, red: one fact-check run of three (r2). The other two read the same sentences and rated them Mostly accurate for another reason | not fixed | **present**; checked |
| D3 | An answer under a mistyped header (`==/path/beta`, no blank) goes to the project above it: the header prints `IGNORED LINE`, then the answer is written to the previous project | missed | **found**, minor, reproduced | missed by all 8 agents | not fixed | **present**; checked |
| D4 | Text from a registered repo can become the owner's answer. A git setting in that repo (`core.worktree` with a line break in it) puts a forged entry line into the board's listing, and `answer-file` on the saved listing writes it to that repo's main | missed | missed | **found**, red: the last stage, on a candidate the security critic had only partly traced (see section 6) | not fixed | **present**; checked |
| D5 | Any exit while an answer runs leaves the run's temp directory behind, with copies of earlier repos' question files (`TMP` is reassigned under the cleanup trap) | missed | **found**, minor, reproduced | **found**, amber: architecture critic, security critic, two fact-check runs | not fixed | partly fixed (dcb63ad5 covers a failed `mkdir`; D1's fix removed the main way to reach it) |

D4 needs someone to write that git setting on purpose. Constraint S1 in `docs/constraints.md` says gates defend against honest slips, not a deliberately hostile loop; the board's own header treats registered repos as untrusted. Whether D4 is in scope is the owner's call. The fix is small either way.

### Documentation and design rows

| Finding | Original reviewer | Fresh reviewer | Skill pass | In what merged |
|---|---|---|---|---|
| A duplicate's refusal has no paste line, though the guide says every refusal has one | found | — | found (amber) | fixed |
| `board.sh`'s header still says exit 3 is "answer only" | found | found | found (amber) | fixed |
| `board-answer.sh`'s header still says board.sh maps the exit | — | found | found (amber) | not fixed; still on main |
| "`--dry-run` runs every check": it runs the checks before the first write, so a `WOULD WRITE` can still be refused on the real run | — | found | found (amber) | not fixed; still in the guide on main |
| The guide's footer wording does not match the one-line case | — | found | found (amber, one fact-check run) | not fixed |
| An empty answer (`slug:`) is refused, not skipped as the guide said | found | — | found (amber) | fixed in the guide |
| A failed run-log write leaves the exit code alone and the guide did not say so | found | — | — (the API critic called it consistent; later confirmed by running it) | fixed in the guide |
| The skip patterns are wider than what the board prints | found, left | — | found (amber) | left on purpose |
| The research record points to test runs the commit log does not hold | outside its brief (the brief covered `scripts/`, `test/` and `guides/`) | outside its brief | found (amber, all three runs) | fixed (the loop rewrote the section) |
| The listing's format is printed in one file and parsed by hand in another (constraint S3: one source per grammar) | — | — | found (amber, architecture critic) | not changed |
| A refused stale line still prints "Paste this …", inviting the mistake the guard blocks | — | found, as a design call | — (the API critic called it consistent) | not changed |

The skill pass also produced ten advisory rows (flag position, a term used for two things, temp-dir size, timings and others), five "confirmed good" rows backed by commands it ran, and one correction of its own performance critic: per-answer cost grows by up to about 260 ms as the target repo gathers loose git objects. Full list: `skill-pass/code-review-rubric-2026-11-25-feat-board-answer-file.md` (3 red, 12 amber, 10 green).

## 4. Which findings would have changed what merged

The test, set in the plan: the finding is true of the reviewed code, was not fixed in what merged, and sits at red or amber by the skill's own tier rule. The one reviewer's reports use blocker, major, minor and nit, so for them I count findings that are true and unfixed, and name their level.

| Side | Changed what merged, as happened | Would have changed it further |
|---|---|---|
| One reviewer, original | D1 and four smaller fixes (a paste line on the duplicate refusal, and three corrections to the header and the guide) | nothing: every finding it made that the loop did not fix was left on purpose |
| One reviewer, fresh | D1 | D2, D3, D5 (it rated each minor), and three documentation nits |
| Skill pass | D1, and four smaller rows the loop fixed anyway | D2 and D4 (red), D5 and the design row (amber), and six documentation ambers still true, in whole or in part, at the merged tip |

Read by defect: of the three defects on main today (D2, D3, D4), the review that ran before merge caught none, today's one reviewer caught two for 148,954 tokens, and the skill pass caught two for 1,267,118.

## 5. What this run can and cannot tell

- **It can price a pass.** A standalone skill pass on a unit of about 390 changed lines costs about 1.27M tokens on today's skill and models: 1.08M for the fact-check runs and critics, at the top of decision 031's August range of 0.8M to 1.1M for a full pass, and 0.18M more for the check of the critics' claims. A one-reviewer pass costs 0.11M to 0.15M.
- **It shows the cheap side varies.** Two runs of the same brief differed by two real defects. The runs also differ in model, so the newer model may explain it, or the draw may. If it is the model, today's practice is already better than the record of 2026-11-24 suggests.
- **It shows the expensive side varies too.** D2 came from one of three fact-check runs. Run once, as the skill does on a loop pass, the pass would have found it one time in three, on this evidence.
- **It shows the two sides miss different things.** The reviewer's brief aimed it at parsing and it found the header defect no skill agent looked for. The skill's security critic traced where repo text can reach an owner's write, which the brief did not ask for, and the last stage ran the trace to its end.
- **It cannot give a rate.** One change, one draw. Nothing here says how often either side misses a defect of a given kind.
- **It did not run the recorded policy.** The policy is a loop: a pass after each fix, and a final pass at three fact-check runs. Read off this pass, such a loop on this unit would have cost about 0.18M (the early stop), then up to about 0.7M for a later loop pass (less on a small fix, since a loop pass reads only what changed since the last one), then about 1.27M for the final one: near 2M, against the 0.31M the loop spent. That is arithmetic from one pass, not a measurement.

## 6. Where the run departed from the plan or the skill

- **D4 reached a verdict by my choice.** The security critic listed the forged-line path as a candidate it had "only partly traced" and did not route it for checking. The skill says to submit only claims a critic routes. I submitted it as a fourteenth claim, and the fact-check run reproduced it. A run that followed the skill to the letter would have reported the candidate as untested, not as a finding.
- **The skill pass's three red rows are my tiering.** The rule is that a fact-check "Incorrect" is red when the code is what is wrong. I read D2 (the code breaks the fail-loud contract its own docs state) and D4 that way. The skill's ladder then gives "escalate to /pre-mortem" for three reds.
- **Delivery.** Each agent read the shared context from a file as its first step; the skill says to put it in the prompt. The A8 runs did the same.
- **The override log was searched, not read in full** (369 KB): by the changed paths and by `errexit`. Nothing matched.
- **The fact-check merge was done by a script** (`skill-pass/tools/fc_merge.py`) from a clustering I supplied: 65 clusters, the three runs agreeing on 38 of the 59 that more than one run raised (64%).
- **One sentence was added to the reviewer's brief**, telling it to read no repository outside its clone. The skill agents' shared context says the same.
- **The review record is in this directory**, not under `docs/reviews/`, and nothing was appended to the override log.
- **Probe logs.** The small ones are in `skill-pass/probe-logs/`; the larger files the reports cite under the session scratchpad are not kept. Every probe `.bats` file in this directory carries a `.txt` suffix, so no test runner picks it up (`grading/grade.bats.txt` fails on purpose, to print its output).
- No agent process was left running when the passes ended (`ps` checked after the reviewer and after the last stage).

## 7. What follows

- D2, D3 and D4 are defects on main today. They are filed on the roadmap as agent work, with D4's scope question noted there.
- The owner's choice (restore the policy, make the lighter review the rule, or hold) is a new entry in `docs/working/questions.md`, as the roadmap item says.
