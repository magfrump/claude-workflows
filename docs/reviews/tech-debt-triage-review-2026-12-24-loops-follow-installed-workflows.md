Commit: 5f6bf457

# Tech Debt Triage: fix/loops-follow-installed-workflows (pass 1)

Condensed by the build loop from the critic's returned report. Advisory; nothing to fix before the merge.

| # | Debt item | Carrying cost | Fix cost | Recommendation |
|---|---|---|---|---|
| TD1 | The loop prompt grows with each fix: `loop_prompt` is 7,960 characters, 7,081 on main, 3,115 on 2026-10-12. Every dispatch reads all of it | Medium | Hours to a day | Defer; revisit when a brief next adds a prompt line, or a loop is seen missing a rule the prompt states |
| TD2 | The missing-copy rule is stated in the code-review skill and on two prompt lines | Medium | Hours | Fix with the next change to either rule |
| TD3 | Tests pin whole prompt sentences, and five repeat the same setup | Low | Hours | Carry; the brief asks for pins |
| TD4 | One hand-off sentence in nine routers | Low | Hours | Carry; `workflow-routers.bats` holds the copies equal |

## Goal-Alignment Note
- Answered: the nine copies, the prompt's growth and the prose pins, plus TD2.
- Out of scope: correctness, security, and whether loops obey the prompt.
- Escalate: what a loop does when no copy of a workflow exists.
