# API Consistency Review: docs/push-rule-in-workflows

Commit: 8f652e9f

**Scope:** `git diff main...HEAD`, one commit, workflow and guide text
**Date:** 2026-12-25
**Based on:** `fc-findings.md` (24 claims, no escalations)

Result: 0 Breaking, 1 Inconsistent, 4 Minor, 1 Informational. All are wording fixes in lines this branch touches or their direct summaries. None adds a step or approval beyond the owner's rule.

### Baseline Conventions
- **The contract** is `global-instructions/CLAUDE.md:103`: "open draft PRs (this includes pushing the feature branch you made for one, and later ordinary pushes to it while the PR is a draft; a force-push still needs approval, even after a rebase; ask before any other push)". `/active` asks before every push and PR.
- **How workflows refer to it:** a short restatement plus "(Operating Modes)". Summaries use "/active: ask first".
- **Structure:** each procedure has steps, then a "Done when..." list, then quick-reference rows. Each layer should say the same thing as the step.

### Name-Pattern Audit
The diff introduces no new command, flag, file or heading name. Two new labels were checked:

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| "the recorded list" / "recorded PR head" | term | "Record the list" | `workflows/branch-strategy.md:239` | Consistent across `:255`, `:411`, `:454` |
| `NOT in guide:` | output label | `MISSING from guide:` (replaced) | `guides/skill-trigger-guide.md:193` | Consistent. Nothing outside `docs/` still uses the old label (searched). |

### Findings

#### 1. pr-prep's push sentence drops the "while it is a draft" limit

**Severity:** Inconsistent
**Location:** `workflows/pr-prep.md:28`
**Move:** 7 (asymmetry), 3 (consumer contract)
**Confidence:** High on the mismatch, Medium on impact
**Legibility-target:** for-author

Evidence:
- `workflows/pr-prep.md:28`: "in /away mode, only a draft PR and ordinary pushes to it go without asking."
- `workflows/branch-strategy.md:94-96`: "only a draft PR, and ordinary pushes to it while it stays one, go without asking"

The two new sentences state the same rule at different strengths. It matters more in pr-prep, because step 6c (`:440`) is where the draft stops being one: "marking the draft PR ready for review". A session that then pushes a fix for reviewer feedback has permission under line 28, but not under the rule.

**Recommendation:** replace the last clause with: "in /away mode, only a draft PR, and ordinary pushes to it while it stays one, go without asking."

#### 2. Summaries still say "all open PRs" after step 1 began excluding some

**Severity:** Minor
**Location:** `workflows/branch-strategy.md:231`, `:409`; `workflows/pr-prep.md:105`
**Move:** 3 (documentation drift)
**Confidence:** High
**Legibility-target:** for-author

Evidence:
- `:231`: "**1. Enumerate all open PRs.**"
- `:239`: "The filter leaves out the draft PRs that earlier refreshes opened"
- `:409`: "- [ ] All open PRs were enumerated from `gh pr list` (not from the local branch list)"
- `workflows/pr-prep.md:105`: "It enumerates every open PR (not your local branch list)"

The "Done when" item is the one that matters. A session checking itself against `:409` cannot honestly tick it when an old refresh PR is open, and might put that PR back. The other mentions (`:196`, `:201`, `guides/workflow-selection.md:133`) describe the purpose and can stay.

**Recommendation:**
- `:409`: "All open PRs, except earlier refreshes' own (`dev-refresh-*`), were enumerated from `gh pr list` (not from the local branch list)"
- `:231`: "**1. Enumerate all open PRs, except earlier refreshes' own.**"
- `workflows/pr-prep.md:105`: "It enumerates every open PR except earlier refreshes' own (not your local branch list)"

#### 3. Step 7 asks for a report about a PR that step 1 hides

**Severity:** Minor
**Location:** `workflows/branch-strategy.md:239-240`, `:346-348`
**Move:** 7 (asymmetry)
**Confidence:** Medium
**Legibility-target:** for-author

Evidence:
- `:346-347`: "Once the refresh is promoted to `dev`, or a later refresh replaces it, tell the user it can be closed."
- `:236`: `select(.headRefName | startswith("dev-refresh-") | not)`

In the "later refresh replaces it" case, the later session has to do the telling. Its only PR listing has filtered that PR out, and step 7 speaks of "This PR", meaning the new one. The old draft is likely to stay open unmentioned.

**Recommendation:** in step 7, replace "Once the refresh is promoted to `dev`, or a later refresh replaces it, tell the user it can be closed." with: "Once the refresh is promoted to `dev`, tell the user it can be closed. If an earlier refresh's draft PR is still open (`gh pr list --state open` shows its `dev-refresh-` head), tell the user that one can be closed too." This is a report, not an approval, so brief criterion 5 holds.

#### 4. The sample approval prompt assumes a draft PR that "Done when" makes optional

**Severity:** Minor
**Location:** `workflows/branch-strategy.md:369-372` against `:415`
**Move:** 7 (asymmetry)
**Confidence:** High on the mismatch, Low on frequency
**Legibility-target:** for-author

Evidence:
- `:369-372`: "`dev-refresh-<YYYY-MM-DD>` and its draft PR stay up for review" and "the draft PR stays open until you say."
- `:415`: "opened as a draft PR, or the user approved the push without one"

On the approved no-PR path, or when `gh pr create` failed (`:342-344`), a session copying the prompt tells the user about a PR that doesn't exist. The rest of the prompt and the paragraph quoting it (`:380`, "nothing more is pushed") agree.

**Recommendation:** after "A conforming prompt" at `:360`, add "(if there is no draft PR, leave out the words about it)" before the colon.

#### 5. branch-strategy's rebase paths don't mention the force-push limit

**Severity:** Minor
**Location:** `workflows/branch-strategy.md:432` (changed line), leading to `:94-100`
**Move:** 7 (asymmetry)
**Confidence:** Medium
**Legibility-target:** for-author

Evidence:
- `:432`: "Rebase onto main and either merge into dev or open the PR now (as in [Opening a PR](#opening-a-pr))."
- "Opening a PR" gives only `git push -u origin feat/my-feature`.
- Its siblings now state the limit: `workflows/pr-prep.md:314` ("that is a force-push, which needs the user's approval in either mode") and `guides/pr-prep-quick-ref.md:65`.

A branch over 7 days old may already be pushed. After the rebase, the plain push is rejected and the obvious next move is a force-push. The word "ordinary" at `:95` is the only hint, and the global rule still covers the case, hence Minor.

**Recommendation:** in "Opening a PR", change "(Operating Modes). In /active mode, ask before either." to "(Operating Modes). A force-push, for example after rebasing a branch you already pushed, needs approval in either mode. In /active mode, ask before any of these."

#### 6. The filter is wider than the sentence describing it

**Severity:** Informational
**Location:** `workflows/branch-strategy.md:236`, `:239`
**Move:** 3 (consumer contract)
**Confidence:** High (run with `jq`)
**Legibility-target:** for-author

On sample input with heads `dev-refresh-2026-12-01`, `dev-refresh-docs` and `feat/a`, the current filter printed only `feat/a`. An ordinary PR from `dev-refresh-docs` would be dropped silently. Step 2 fixes the name as `dev-refresh-<YYYY-MM-DD>`, so the filter can require a digit.

**Recommendation:** optional. Use `select(.headRefName | test("^dev-refresh-[0-9]") | not)`. On the same input it kept `dev-refresh-docs` and `feat/a` and dropped the dated one.

### Considered and not filed
- **`guides/parallel-sessions.md:85` has no /active note.** The section addresses the human ("when you wake up"), so the rule for sessions doesn't apply to it.
- **`workflows/pr-prep.md` steps 2 and 5a don't repeat "/active: ask first".** Line 28 covers the whole GitHub path.
- **The refresh row at `workflows/branch-strategy.md:454` has no approval note, unlike the "Open PR" row at `:448`.** It summarises a gated multi-step procedure that step 7 covers.

### What Looks Good
- "Recorded list" is used the same way in step 3, "Done when" and the quick-reference row.
- `workflows/branch-strategy.md:448`, `guides/pr-prep-quick-ref.md:16` and `:65` use the same "/active: ask first" form and match their steps.
- The `:380` paragraph was updated with the prompt text it quotes.
- The `guides/skill-trigger-guide.md` code comment, output label and closing sentence agree. They also match `global-instructions/CLAUDE.md:51`, "compares most of them".
- Row 455 names the exclusion and points to the step that holds the filter.

### Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---|---|---|---|
| 1 | "While it is a draft" missing in pr-prep | Inconsistent | `workflows/pr-prep.md:28` | High / Medium impact |
| 2 | "All open PRs" summaries lag the filter | Minor | `workflows/branch-strategy.md:231`, `:409`; `workflows/pr-prep.md:105` | High |
| 3 | Step 7 reports on a PR step 1 hides | Minor | `workflows/branch-strategy.md:239`, `:346` | Medium |
| 4 | Sample prompt assumes a draft PR | Minor | `workflows/branch-strategy.md:369-372` | High / Low frequency |
| 5 | Rebase path silent on force-push | Minor | `workflows/branch-strategy.md:432`, `:94` | Medium |
| 6 | Filter wider than its description | Informational | `workflows/branch-strategy.md:236` | High |

### Overall Assessment
The change is consistent with the owner's rule and with the repo's step, "Done when" and quick-reference structure. Finding 1 is the one to fix before landing, because it is the only place where the new text permits a push the rule doesn't. Findings 2 to 5 are leftovers from the new filter and the optional draft PR, each fixable in place with a sentence or less.

## Goal-Alignment Note
- Success criterion (restated verbatim): every claim or finding is checked against the actual text or by execution, with verbatim evidence and `path:line`, in the format your skill file sets.
- Answered: yes. The filter was run with `jq`; the other findings were checked by reading the enclosing sections.
- Out of scope: the rule's own wording, and the `gh pr list` default of 30 that the research doc already records
- Escalate: nothing
