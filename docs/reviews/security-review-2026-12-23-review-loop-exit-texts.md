Commit: 64a7c304

# Security Review: fix/review-loop-exit-texts (confirming pass)

**Scope:** `git diff main...HEAD`, full branch at 64a7c304 (docs/reviews/ used as evidence only)
**Date:** 2026-12-23
**Based on:** the merged k=3 fact-check summary and override rows in `shared2.md`; constraints S1 and H1 as quoted in the brief
Commit: 64a7c304

**Verdict:** there is nothing to find. No new findings at any severity, and no HALT pattern.

Answers to the three questions:
1. **Less review, or a stall?** I found no route to less review in the texts read. The one known stall reading is the ready line leaving out the cap gate's decision. It is settled (rubric A1, override log) and fails closed. I have no new evidence, so I do not re-raise it.
2. **Heredoc?** The changed line holds no `$`, backtick or backslash. I ran `loop_prompt` from `main` and from 64a7c304 with the same stub values. Both exited 0 with empty stderr and 19 lines, and only the ready line differs.
3. **Ladder rules inside a loop?** Not weakened. The new paragraph hands over only "where rule 4 or 5 gives it". Rules 1 to 3 match first and keep their text. The exit conditions are stricter than a bare "merge", because they require a confirming pass.

## Trust Boundary Map

```
B1: [loop agent's reading of the three texts]   → [exit conditions in review-fix-loop.md] → [ready marker / item merge]
B2: [loop_prompt template and shell variables]  → [unquoted <<PROMPT expansion]           → [build loop's instructions]
B3: [ready marker]                              → [orchestrator's --check from main]      → [main]
```

```
S1: prompt template text (line 2488)          — code-constant   — trusted for shell expansion: checked, no metacharacters
S2: agent's judgement that the loop has ended — runtime         — honest but fallible (constraint S1); not trusted as proof of review
S3: exit-conditions text in the loop's tree   — runtime-mutable — guidance to the loop; not gate logic (H1)
```

The diff adds, moves or removes no boundary. It changes what an honest agent is told at B1. B3's mechanical check is unedited, so the prose at B1 still carries the "enough review" rule, as it did before.

## Findings

No findings.

Pass 1's two Informational notes:
- **Ready line omits the cap gate's decision:** deferred as A1. Still true, and still toward a blocked marker.
- **"Whose loop has ended" wider than "converges":** resolved. `workflows/parallel-worktrees.md:59` now reads `An item whose loop has ended ([exit conditions](review-fix-loop.md#exit-conditions-iterations-13)) merges to the target`. A `split` or `abandon` stop is not an exit condition, so it no longer reads as leave to merge.

## Untested bypass candidates

These are honest misreadings. I traced each through the texts; none was run against a live loop.

| Candidate | Trace | Result |
|---|---|---|
| A clean intermediate `--loop-pass` is taken as the end | "Only a confirming pass ... can end the loop" | Blocked by text |
| The printed "merge" is followed with one or two ambers open | The paragraph sends the loop to the exit conditions. Exit 2 needs a filled `Author note` in every open 🟡 row. | Tighter than before |
| A finding is fixed on a non-final pass, then the loop stops | "is followed by another pass, unless it was the last" | Blocked by text |
| Rule 4 is set aside while a red is open | Exits 1 and 2 need no open Must Fix. Exit 3 needs each of the last pass's findings fixed and none from an earlier pass open. | Blocked by text |
| Rule 4 is set aside with more than two ambers whose notes do not qualify | Exit 2 asks only why each ships open, but pr-prep's checklist still asks for the TODO, revisit trigger or reference. | Policy already on `main`, not introduced here |
| Rules 1 to 3 are skipped inside a loop | The paragraph names rules 4 and 5 only, and the first match wins | Not weakened |

**Not tested:** how a live model weighs the still-printed final line `Recommended next action: merge.` against the new paragraph.

## Endorsement Claims

- **Claim:** The changed prompt line renders literally in its unquoted heredoc, and is the one line of `loop_prompt` output that differs from `main`.
  **Location:** `scripts/build-loop.sh:2488`
  **Evidence:** executed
  **Verified:** the metacharacter count is 0; both versions of the function were run and their output diffed.
  **Not verified:** the rendered prompt with real dispatch values, beyond the branch's own `--start`/`--prompt` test.
  Not routed: that test covers the rendered line.
- **Claim:** The branch's two new tests pass at 64a7c304.
  **Location:** `test/scripts/build-loop-dispatch.bats`, `test/skills/review-fix-discipline.bats`
  **Evidence:** executed
  **Verified:** `bats -f 'exit condition'` over both files: 3 of 3 ok (the two new tests and one neighbour).
  **Not verified:** the rest of both suites. I did not re-run the pins against the old wording; the pass 1 rubric records that as executed.
- **Claim:** The diff leaves gate logic unedited (H1).
  **Location:** `scripts/build-loop.sh`
  **Evidence:** read-static
  **Verified:** the script's single changed line is prompt text inside `loop_prompt`. The prompt itself says the orchestrator's run from the default branch's commit decides.
  **Not verified:** the orchestrator's own invocation path.
  Not routed: the diff shows it.

## Primitive sweep

Primitive: unquoted heredoc expansion in `loop_prompt`

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| first `<<PROMPT` (line 2472) | template text and shell variables | expanded values are not re-parsed | cleared: unchanged by the diff |
| second `<<PROMPT` (line 2483) | S1 | no metacharacters in the changed line | cleared: executed |

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---|---|---|---|---|
| — | None | — | — | — | — |

## Overall Assessment

No findings within the code paths read. The branch closes the riskiest old reading, in which a loop took rule 5's "merge" as its stop signal, and pass 1's fixes removed the ambiguity in the batch workflow. The one residual over-strict reading is settled and ends in a blocked marker, not in under-reviewed work. I see no security reason to hold the branch.

## Goal-Alignment Note

- **Success criterion restated:** a security critique of the full branch diff at 64a7c304, structured per the security-reviewer skill, returned as the final message.
- **Answered:** all three weighing questions, plus H1 and the state of pass 1's two security notes.
- **Out of scope:** hostile authors or loops (constraint S1); the exit conditions' own policy; the cap gate's `abandon` having no named marker, which predates the branch and is already escalated by the fact-check.
- **Escalate:** nothing.
- **Process note:** a hook refused one command of mine because it listed installed files under the home `.claude` directory. I dropped that listing, so I did not check the installed copies. I changed nothing in the worktree, and my probes have all exited. Its uncommitted `docs/reviews/` fact-check files (one modified, three untracked) were there before I ran anything.
