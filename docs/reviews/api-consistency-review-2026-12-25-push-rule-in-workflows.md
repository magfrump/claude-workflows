Commit: 06464e1f

# API Consistency Review: docs/push-rule-in-workflows (confirming pass)

**Scope:** `git diff main...HEAD`, full branch. `workflows/branch-strategy.md` was read from line 60 to the end. The push/PR passages of `workflows/pr-prep.md` and all of `guides/pr-prep-quick-ref.md` were also read.
**Date:** 2026-12-25
**Based on:** `fc-findings.md` (three merged fact-check replicates)

### Baseline Conventions

- The rule lives in one place, "Operating Modes" in `global-instructions/CLAUDE.md`. Workflows restate it briefly and name it in brackets.
- A step's facts are repeated in its "Done when" items and quick-reference rows, so all of these must change together.
- Quick-reference rows are shorter than the step, but may not say something different.
- Gated operations say "in either mode" or an equivalent.

### Name-Pattern Audit

The diff adds no command, flag, file or heading names. Two literals come closest:

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `^dev-refresh-[0-9]` | filter pattern | `dev-refresh-<YYYY-MM-DD>`, `dev-refresh-<date>` | `workflows/branch-strategy.md:251`, `:338`, `:457` | Consistent: matches the name step 2 creates |
| `NOT in guide: <name>` | check output | `MISSING from guide:` (replaced), `REFERENCED but not in skills/:` | `guides/skill-trigger-guide.md` "Health-Check Validation" | Consistent: a search of `scripts`, `test`, `hooks`, `skills`, `workflows` and `guides` found no reader of the old string |

### Findings

#### 1. The "Done when" item has no branch for a draft PR that could not be created

**Severity:** Minor
**Location:** `workflows/branch-strategy.md:418`, against `:344-346`
**Move:** 7 (asymmetry between a step and its completion check)
**Confidence:** Medium
**Legibility-target:** for-author

Evidence, step 7 (`:344-346`):
> If the
> draft PR can't be created, the branch is on the remote without one, so tell the user, and ask before
> pushing to it again.

Evidence, "Done when" (`:418`):
> - [ ] The fresh branch was pushed as its own ref and opened as a draft PR, or the user approved the push without one; the shared `dev` was **not** force-pushed without explicit human approval

The step allows a third outcome. In /away mode, the push went out for a draft PR, `gh pr create` failed, and the user was told. The first push needed no approval, and the step asks only before the *next* push. Neither half of the item is then true. A session working from the checklist would either leave it unticked or ask for approval of a push already made. The owner's rule does not require that approval, and brief criterion 5 forbids adding one. The impact is small, because the user has been told either way.

**Recommendation:** replace the first clause with: "The fresh branch was pushed as its own ref and opened as a draft PR, or the user approved the push without one, or the draft PR could not be created and the user was told;". This adds no step or stop.

### What Looks Good

All items here are for-orchestrator-synthesis.

- **Strength of the rule.** These places agree with one another and with the rule:
  - `workflows/branch-strategy.md:94-97`: "only a draft PR, and ordinary pushes to it while it stays one, go without asking"
  - `workflows/pr-prep.md:28`: "only a draft PR, and ordinary pushes to it while it stays one, go without asking"
  - `workflows/branch-strategy.md:451`: a shorter form that does not loosen it
  - `guides/pr-prep-quick-ref.md:16`: "(/active: ask first)", which is enough because the line is only about a draft PR
- **Force-push.** `branch-strategy.md:96-97`, `pr-prep.md:314` and `pr-prep-quick-ref.md:65` all require approval in either mode.
- **Enumeration.** Step 1, step 3, the "Done when" items (`:412`, `:414`), the rows at `:457` and `:458`, and `pr-prep.md:105` agree on the reduced set. I ran the filter on sample JSON. It dropped `dev-refresh-2026-12-18` and kept `feat/dev-refresh-x` and `dev-refresh-docs`.
- **Sample prompt.** Its "nothing more is pushed" matches the paragraph that quotes it (`:383`). No stale "nothing is pushed" remains in this workflow. The lead-in covers a refresh with no draft PR.
- **Links.** The stale-branch "Action" outcome links to `#opening-a-pr`, which now covers the force-push that its rebase can cause.
- **Skill guide.** The first check lists 12 names, as the research doc says. The guide's new comment and closing sentence both describe that output as expected.

Seen and not filed:
- The "all open PRs" purpose statements (`branch-strategy.md:197`, `:202`, `:221`; `guides/workflow-selection.md:133`) describe the aim, and step 1 governs what a session does.
- `guides/parallel-sessions.md:85` does not mention modes, but it does not contradict the rule.
- The stale "Same meaning, shorter" row in the research doc is already in the fact-check results.

### Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---|---|---|---|
| 1 | "Done when" has no branch for a draft PR that could not be created | Minor | `workflows/branch-strategy.md:418` | Medium |

### Overall Assessment

The changed text is consistent with the owner's rule, and the steps, summaries and quick references agree with one another. The first pass's consistency fixes (A1, A2, C1 to C4) are present in the text. The one new finding is a missing case in a checklist item, fixable in one clause. It does not lead a session to push anything it should not. Nothing here breaks an existing reader of these workflows.

## Goal-Alignment Note
- Success criterion (restated verbatim): every claim or finding is checked against the actual text or by execution, with verbatim evidence and `path:line`, in the format your skill file sets.
- Answered: yes, one Minor finding with evidence and replacement words
- Out of scope: the rule itself, rubric row A6, the override-log rows, and record-only wording already in the fact-check results
- Escalate: nothing
