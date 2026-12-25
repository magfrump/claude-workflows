Commit: 5f6bf457

# Security Review: fix/loops-follow-installed-workflows (pass 1)

Condensed by the build loop from the critic's returned report. Threat model: H1, H2 and S1 of `docs/constraints.md` on main. No HALT pattern matched.

The change moves a loop's review steps from files its branch can edit to the root-owned payload (`/opt/claude-workflows`), the direction H1 asks for. It is an instruction to a model, not enforcement, which fits S1.

| # | Severity | Location | Finding | Confidence | Legibility-target |
|---|---|---|---|---|---|
| 1 | Medium | `scripts/build-loop.sh:2480` | The fallback cites a rule that ends at "the checkout's" copy (`skills/code-review/SKILL.md:51-53`), for a loop its own worktree; nothing in the gate reads the line it leaves. Use the default branch's commit, as the prompt does for the brief | High on the text, Low that it happens in this container | for-author |
| 2 | Low | `scripts/build-loop.sh:2480` | "No copy found" has no stated outcome; H2 wants an absent dependency to refuse | Medium | for-author |
| 3 | Low | `scripts/build-loop.sh:2480` and the nine routers | A loop's subagents are not told they are in a build loop, so a router still offers them the repo's file | Medium | for-author |
| 4 | Informational | `test/scripts/build-loop-dispatch.bats:149-152` | The path test misses joined, `..` and subfolder forms; reword the comment, do not grow the pattern | High | for-author |

Endorsement claims (routed to the fact-check, whose claims 1, 2 and 25 cover them): only prompt text and a comment change in `build-loop.sh`; both `--start` and `--prompt` print the line; all nine routers carry the wording.

Primitive sweep: none in scope. The added text sits in the existing unquoted heredoc and held nothing it expands at 5f6bf457.

## Goal-Alignment Note
- Answered: yes; no Critical or High.
- Out of scope: hostile loops or branches (S1), what the workflows say, `skills/dev-cycle/`, the merge gate's checks.
- Escalate: the same fallback wording for skill files, already on main, is a candidate follow-up.
