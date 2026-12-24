Commit: bab4242c

# Security Review — fix/review-loop-exit-texts

**Scope:** `git diff main...HEAD` (one commit, bab4242c; full branch)
**Date:** 2026-12-23
**Based on:** the fact-check summary (k=1) in `shared1b.md`; threat model S1 and H1 from `git show main:docs/constraints.md`

**Verdict:** nothing at Medium or above, and no HALT pattern. There are two Informational wording notes. Neither blocks landing.

Answers to the three questions:
1. **Less review, or a stall?** I found no new route to less review in the texts read. One narrow over-strict reading exists (finding 1), and it fails closed.
2. **Heredoc?** The changed line holds no `$`, backtick or backslash. I ran the old and new functions, and their output differs in that line only.
3. **Rules 1-3 weakened?** No. The sentence names only rules 4 and 5, and rules 1-3 are evaluated first and are untouched.

## Trust Boundary Map

```
B1: [review-loop agent's reading of the three texts] → [exit conditions in review-fix-loop.md] → ["handoff: ready" marker / item merge]
B2: [loop_prompt template and shell variables]       → [unquoted <<PROMPT expansion]           → [build loop's instructions]
B3: ["handoff: ready" marker]                        → [orchestrator's --check from main]      → [main]
```

```
S1: prompt template text (line 2488) — code-constant — trusted as shell text once checked for expansion characters
S2: loop agent's judgement that "the loop has ended" — runtime — trusted to be honest (S1 constraint), fallible;
                                        not mechanically verified: the gate's rubric check is advisory
S3: exit-conditions text, read from the loop's own checkout — agent-writable — advisory to the loop; not gate logic (H1)
```

The diff adds, moves or removes no boundary. It changes what an honest agent is told at B1. `--check` stays the mechanical gate at B3. Its rubric lines were advisory before this branch and still are, so the prose at B1 carries the "enough review" rule.

## Findings

#### 1. The ready line omits the cap gate's written decision

**Severity:** Informational
**Location:** `scripts/build-loop.sh:2488`
**Boundary:** B1
**Move:** 5 (invert the access control model)
**Evidence:** `once the review-fix loop has ended on one of the exit conditions in workflows/review-fix-loop.md`. Compare the completion criterion at `workflows/pr-prep.md:268`: `The loop ended on one of the [exit conditions](...), or on the cap gate's written decision (`escalate`: only once the owner has answered)`
**Confidence:** Medium
**Legibility-target:** for-author

Read literally, a loop re-dispatched after the owner answered an `escalate` may not write `handoff: ready`, though pr-prep says it is finished. The slip goes toward another blocked marker, not toward less review. In most such cases exit 2 also holds, because a waived red citing its `Q-NNN` counts as closed. The old wording ("is clean") was stricter still, so the branch narrows this gap. Fact-check claim 11 records the same omission.

**Recommendation:** Optional. Pointing at pr-prep's completion criterion would cover both endings without restating either. Adding only "or the cap gate" would be worse, because it drops the owner-answer condition on `escalate`.

#### 2. "Whose loop has ended" is literally wider than "converges"

**Severity:** Informational
**Location:** `workflows/parallel-worktrees.md:59`
**Boundary:** B1
**Move:** 5 (invert the access control model)
**Evidence:** `An item whose loop has ended merges to the target without waiting for the others.`
**Confidence:** High on the wording; Low that an honest loop would misread it
**Legibility-target:** for-author

At the cap, a loop can also stop through `split` ("Close this loop") or `abandon`, and neither means "merge this branch". I do not rate this as a mechanism for less review, for these reasons:
- `escalate` is excluded in terms: "Recording `escalate` does not close the loop", and the branch merges only after the answer.
- An abandoned change is reverted or shelved, so nothing is left to merge.
- The step requires each item to run its own `pr-prep`, whose completion criteria still apply.
- The section's lead-in, unchanged and already on `main`, says the same: `merges as soon as its loop has ended`. The edit makes item 2 agree with it.

**Recommendation:** None needed. If the line is touched again, linking "ended" to the exit conditions, as the other two texts do, removes the ambiguity.

## Untested bypass candidates

These are honest misreadings of the wording. I traced them through the texts and did not run them against a live loop.

| Candidate misreading | Trace | Result |
|---|---|---|
| An intermediate `--loop-pass` with no findings counts as "ended" | The linked section opens "Only a confirming pass ... can end the loop". The prompt also requires the final confirming pass, with three fact-check runs. | Blocked by text |
| Fix the last ambers, then stop without another pass | "A pass after which a Must Fix or Must Address finding was fixed is followed by another pass, unless it was the last" | Blocked by text. Old rule 5 alone ("merge") allowed this, so the change tightens it. |
| More than two open ambers no longer force a re-review, because rule 4 is set aside | Exit 2 allows this with a filled `Author note` per row. pr-prep's checklist still asks for the TODO, revisit trigger or reference. | Already the policy on `main`; not introduced here |
| Skip rules 1-3 inside a loop | The sentence says "neither this rule nor rule 4". First match wins, so a rule 1-3 match never reaches it. | Not weakened |

Not tested: how a live model weighs the mandatory final line `Recommended next action: merge.`, which is still printed inside a loop, against the new sentence.

## Endorsement Claims

- **Claim:** The changed prompt line introduces no shell expansion in its unquoted heredoc.
  **Location:** `scripts/build-loop.sh:2488`
  **Evidence:** executed
  **Verified:** The old/new script diff has no `$`, backtick or backslash. I extracted `loop_prompt` from `main` and from HEAD and ran both with stub values. Both exited 0 with empty stderr and 19 lines, and the outputs differ in the ready line only.
  **Not verified:** The output with real dispatch values, beyond the branch's own `--start`/`--prompt` test.
  **route: code-fact-check**
- **Claim:** The branch's two new tests pass on HEAD.
  **Location:** `test/scripts/build-loop-dispatch.bats`, `test/skills/review-fix-discipline.bats`
  **Evidence:** executed
  **Verified:** I ran each by name with `bats -f`; both passed.
  **Not verified:** That each fails on the old wording, and the rest of the suite.
  **route: code-fact-check**
- **Claim:** The diff leaves gate logic unedited (H1).
  **Location:** `scripts/build-loop.sh`
  **Evidence:** read-static
  **Verified:** The script's one changed line is prompt text inside `loop_prompt`. The prompt itself calls the loop's own `--check` advisory and says the orchestrator's run from the default branch's commit decides.
  **Not verified:** The orchestrator's invocation path in `scripts/d6.sh`.

## Primitive sweep

Primitive: unquoted heredoc expansion in `loop_prompt`

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| first `<<PROMPT` (line 2472) | variables, template text | expanded values are not re-parsed by the shell | cleared: unchanged by the diff |
| second `<<PROMPT` (line 2483) | S1 | no expansion characters in the changed line | cleared: executed |

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---|---|---|---|---|
| 1 | Ready line omits the cap gate's written decision | Informational | B1 | `scripts/build-loop.sh:2488` | Medium |
| 2 | "Whose loop has ended" is literally wider than "converges" | Informational | B1 | `workflows/parallel-worktrees.md:59` | High (wording) / Low (misreading) |

## Overall Assessment

No findings at Medium or above within the code paths read; endorsement claims are pending execution verification where routed. The change tightens the riskiest old reading: a loop taking rule 5's "merge" as its stop signal now gets sent to conditions that require a confirming pass. The one residual slip toward over-strictness ends in a blocked marker, not an under-reviewed merge. Nothing here points to an architectural problem.

## Goal-Alignment Note

- **Success criterion restated:** a security critique of the branch diff, structured per the security-reviewer skill, returned as the final message.
- **Answered:** all three weighing questions, plus H1 (no gate logic changed) and S1 (honest-slip model applied).
- **Out of scope:** hostile authors or loops (constraint S1); the exit conditions themselves; the gate's rubric check being advisory, which predates the branch.
- **Escalate:** nothing.
- **Process note:** a hook refused one of my read-only commands because it named a protected policy file. I dropped that part, so I did not check the global instructions file or `install.sh`. I changed nothing in the worktree, and no process is left running.
