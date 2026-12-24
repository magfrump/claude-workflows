Commit: c8e396a6

# Security Review: fix/review-loop-exit-texts (confirming pass, iteration 3)

**Scope:** `git diff main...HEAD`, full branch at c8e396a6 (docs/reviews/ used as evidence only)
**Date:** 2026-12-23
**Based on:** the merged k=3 fact-check summary and override rows in `shared2.md`; constraints S1 and H1 read from `main:docs/constraints.md`
Commit: c8e396a65a3b4dc1f71d7a0d8bc5707a74c095f5

**Verdict:** there is nothing to find. No new findings at any severity, and no HALT pattern.

1. **Can an honest loop end or land with less review, or stall?**
   - Less review: I found no such route in the texts read. "Clean" was undefined; the new wording points to a rule that requires a confirming pass.
   - Stall: the only stall reading I found is that the ready line and the batch merge line leave out the cap gate's decision. It is settled (A1, C7) and fails closed. I have no new evidence, so I do not re-raise it.
2. **Is the changed line safe in its unquoted heredoc?** Yes. It has no `$`, backtick or backslash. I rendered `loop_prompt` from `main` and from HEAD with the same stub values. Both exited 0 with empty stderr and 19 lines, and only the ready line differs.
3. **Does the chat-synthesis paragraph weaken a ladder rule inside a loop?** No. It applies only "where rule 4 or 5 gives it". Rules 1 to 3 match first and keep their effect. For rules 4 and 5 it hands over to exit conditions that never let a red ship open on an agent's own call.

## Trust Boundary Map

```
B1: [loop agent's reading of the three texts] → [exit conditions in review-fix-loop.md] → [ready marker / item merge]
B2: [loop_prompt text and shell variables]    → [unquoted <<PROMPT expansion]           → [build loop's instructions]
B3: [ready marker]                            → [orchestrator's gate run, from main]    → [main]
```

```
S1: prompt text, scripts/build-loop.sh:2488    — code-constant   — trusted for shell expansion (no metacharacters, executed)
S2: agent's judgement that the loop has ended  — runtime         — honest but fallible (constraint S1); not proof of review
S3: exit-conditions text in the loop's tree    — runtime-mutable — guidance to the loop; not gate logic (constraint H1)
```

The diff adds, moves or removes no boundary. It changes what an honest agent is told at B1. No gate code at B3 changes.

## Findings

No findings.

## Untested bypass candidates

These are honest misreadings of the exit wording. I traced each through the texts; none was run against a live loop.

| Candidate | Text that answers it | Result |
|---|---|---|
| An intermediate `--loop-pass` with no findings is taken as the end | "Only a confirming pass ... can end the loop" | Blocked by text |
| Printed "merge" is followed right after a non-final pass whose findings were fixed | "is followed by another pass, unless it was the last" | Blocked by text; this is the old gap the branch closes |
| Printed "merge" is followed with one or two ambers open | Exit 2 "needs a filled `Author note` in every open 🟡 row" | Blocked until the notes are filled |
| Rule 4's "re-review" is dropped while a red is open | Exits 1 and 2 need no open Must Fix. Exit 3 needs every last-pass finding fixed and none open from earlier passes. | Blocked by text |
| Rules 1 to 3 are read as handed over too | The paragraph names rules 4 and 5 only | Not weakened |
| A `split` or `abandon` stop is read as "loop has ended", so the item merges | The merge line links the exit conditions, and neither is one | Blocked by text |

**Why not tested:** showing how a live model weighs the still-printed `Recommended next action: merge.` against the new paragraph needs a live loop run.

## Endorsement Claims

- **Claim:** The changed prompt line renders literally and is the one line of `loop_prompt` output that differs from `main`.
  **Location:** `scripts/build-loop.sh:2488`
  **Evidence:** executed
  **Verified:** both versions of the function run with stub values and their output diffed; metacharacter count 0.
  **Not verified:** my render used stub values. The branch's own `--start`/`--prompt` test covers the line through the real command, so this is not routed.
- **Claim:** The branch's two new tests pass at c8e396a6.
  **Location:** `test/scripts/build-loop-dispatch.bats`, `test/skills/review-fix-discipline.bats`
  **Evidence:** executed
  **Verified:** `bats -f 'exit condition'` over both files: 3 of 3 ok (the two new tests and one neighbour).
  **Not verified:** the rest of both suites in this pass. Not routed: covered by the branch's tests.
- **Claim:** The diff changes no gate logic in the script (constraint H1).
  **Location:** `scripts/build-loop.sh`
  **Evidence:** read-static
  **Verified:** the script's single changed line is prompt text inside `loop_prompt`.
  **Not verified:** how the orchestrator invokes the gate from the default branch. Not routed: the diff shows the claim.

## Primitive sweep

Primitive: unquoted heredoc expansion in `loop_prompt`

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| first `<<PROMPT` in `loop_prompt` | template text and shell variables | expanded values are not re-parsed | cleared: unchanged by the diff |
| second `<<PROMPT` in `loop_prompt` | S1 | no metacharacters in the changed line | cleared: executed |

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---|---|---|---|---|
| — | None | — | — | — | — |

## Overall Assessment

No findings within the code paths read. The branch replaces two loose stop signals ("clean", "converges") with a link to the one rule that owns them, and it stops a loop from taking the ladder's "merge" as leave to stop. Since the last security pass (64a7c304), the branch's own edits outside `docs/reviews/` are only to its research doc. The reviewed script, skill, workflow and test texts are unchanged. The remaining over-strict reading is settled and delays work rather than landing it early. I see no security reason to hold the branch.

## Goal-Alignment Note

- **Success criterion restated:** a security critique of the full branch diff at c8e396a6, structured per the security-reviewer skill, returned as the final message.
- **Answered:** all three weighing questions, plus constraint H1.
- **Out of scope:** hostile authors or loops (constraint S1); the exit conditions' own policy, which is already on `main`; the settled rows A1, C4 and C7.
- **Escalate:** nothing.
- **Process note:** the worktree has uncommitted changes to four `docs/reviews/code-fact-check-report*` files, which I did not make. I took them to be this pass's records and did not review them. My probes ran to completion, and I edited nothing in the worktree.
