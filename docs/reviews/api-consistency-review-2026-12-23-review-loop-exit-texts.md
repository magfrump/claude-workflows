Commit: bab4242c

# API Consistency Review: fix/review-loop-exit-texts

**Scope:** `git diff main...HEAD` (one commit, bab4242c). The surface is the instruction texts that loops follow.
**Date:** 2026-12-23
**Based on:** the fact-check summary in shared1b.md (0 Incorrect, 0 Stale, 6 Mostly accurate)
**Method:** reading only. I ran no tests and checked no pin by mutation.

### Baseline Conventions

- **One owner.** `workflows/review-fix-loop.md` owns the exit conditions and the cap gate; other texts link to them.
- **How siblings state a loop's end.** Three texts name the exit conditions and the cap gate's decision together: the pr-prep step 3 checklist, `guides/completion-signals.md`, and `guides/pr-review-doc-inclusion.md`. `guides/pr-prep-quick-ref.md` covers both in two checklist items. pr-prep 3e names both in one paragraph.
- **Link form.** Relative markdown link to `#exit-conditions-iterations-13`. From `skills/code-review/references/` the prefix is `../../../workflows/`, as in `rubric.md:244`.
- **`loop_prompt`.** Names repo files by bare path, for example `skills/code-review/references/rubric.md`.
- **Next-action ladder.** Evaluated top to bottom; "the first matching rule wins". A loop caveat about one rule sits in that rule (rule 2). A note shared by rules 4 and 5 sits after the ladder ("Qualifying author note").

### Name-Pattern Audit

The diff adds no public names (no flags, markers, headings or next-action values). It adds these phrases and references:

| New wording | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| "ended on one of the exit conditions" | contract phrase | "The loop ended on one of the [exit conditions]" | `workflows/pr-prep.md` step 3 checklist, `guides/completion-signals.md` | Consistent wording; omits the cap-gate half (finding 1) |
| "whose loop has ended" | contract phrase | "merges as soon as its loop has ended" | `workflows/parallel-worktrees.md:56` | Consistent |
| `../../../workflows/review-fix-loop.md#exit-conditions-iterations-13` | link | `../../../workflows/review-fix-loop.md#hard-cap-3-iterations` | `skills/code-review/references/rubric.md:244` | Consistent; the anchor matches the heading |
| `workflows/review-fix-loop.md` in the prompt | path | `skills/code-review/references/rubric.md` | `scripts/build-loop.sh`, `loop_prompt` review line | Consistent |

### Findings

#### 1. The ready-marker line omits the cap gate, which its sibling texts name

**Severity:** Inconsistent
**Location:** `scripts/build-loop.sh:2488`
**Move:** #3 consumer contract, #7 asymmetry
**Confidence:** Medium. The mismatch is certain; how often a build loop meets it is not.
**Legibility-target:** for-author

**Evidence:**
- Prompt: `"handoff: ready", once the review-fix loop has ended on one of the exit conditions in workflows/review-fix-loop.md and your final change sets your brief's Status line from open to done`
- pr-prep checklist: `The loop ended on one of the [exit conditions](...), or on the cap gate's written decision (`escalate`: only once the owner has answered)`
- Cap gate, `split`: `In /away mode and autonomous loops, `split` is the default when the unit has separable parts` and `in a build loop a line in the marker body for the cycle to file`

The gate opens only when no exit condition holds. A build loop that takes the default `split` at the cap therefore meets pr-prep's checklist but not the prompt's condition for `ready`. Neither other marker clearly fits:
- `blocked` needs a question.
- `stopped` lists specific stop conditions, and a cap split is not among them.

`escalate` is covered, because the gate sends it to `handoff: blocked`. The gap predates this branch ("is clean" did not cover it either). It also follows the brief's criterion 2 literally, so it does not block landing.

**Recommendation:** Add the missing half without restating it, for example "has ended on one of the exit conditions, or on the cap gate's `split`, in workflows/review-fix-loop.md", and update the pin in `build-loop-dispatch.bats`. Do not write "the cap gate's decision" unqualified, since `abandon` must not produce `ready`. If this is judged beyond the brief, list it under "For the dev cycle" in the research doc.

#### 2. The loop caveat for rule 4 sits in rule 5, where a rule 4 reader need not look

**Severity:** Minor
**Location:** `skills/code-review/references/chat-synthesis.md:162-164`
**Move:** #1 baseline (placement)
**Confidence:** Medium
**Legibility-target:** for-author

**Evidence:**
- `Evaluate the rules top-to-bottom; the first matching rule wins.`
- In rule 5: `Inside a review-fix loop, neither this rule nor rule 4 decides what comes next`

A last pass that matches rule 4 stops there, with "fix red items then re-review". The text that overrides "re-review" is in a rule that did not match. For the "merge" case the placement is right. The file already has a place for notes shared by both rules: `**Qualifying author note.** An amber counts as resolved for rules 4 and 5 only when…`, directly after the ladder.

**Recommendation:** Move the sentence to its own short paragraph after rule 5, for example "**Inside a review-fix loop.** Neither rule 4 nor rule 5 decides…". The new test must move with it, because its `awk` reads only rule 5 up to the first blank line.

#### 3. The caveat leaves rule 3 in force inside a loop, and does not say whether the line is still printed

**Severity:** Minor
**Location:** `skills/code-review/references/chat-synthesis.md:149-164`
**Move:** #7 asymmetry
**Confidence:** Low to Medium
**Legibility-target:** for-author

**Evidence:**
- Rule 3: `OR ≥3 🔴 items total. … invoke the `pre-mortem` skill before attempting line-level fixes`
- Exit 3: `The last pass raised Must Fix or Must Address findings, each of them is now fixed… The loop ends without a further pass or a cap decision`
- Same file: `The line is required even when the rubric is clean`

There are two gaps:
- **Rule 3.** Naming only rules 4 and 5 implies that rules 1 and 3 still decide in a loop. For rule 3 on a last pass, that sits awkwardly with exit 3. It may be intended, since a pre-mortem comes before the fixes and does not itself extend the loop, but the text does not say.
- **The printed line.** The caveat does not say that the mandatory line is still printed unchanged. A loop could read it as permission to omit or alter the line.

**Recommendation:** Add a clause such as "the line is still printed as derived". Either state that rules 1 and 3 still apply, or word the caveat as "whether the loop ends is decided by its exit conditions, whichever rule matched".

#### 4. The batch workflow names a loop's end but never links the rule

**Severity:** Informational
**Location:** `workflows/parallel-worktrees.md:56,59`
**Move:** #1 baseline (link form)
**Confidence:** High
**Legibility-target:** for-author

**Evidence:** `An item whose loop has ended merges to the target without waiting for the others.`

The wording matches line 56 and is better than "converges". Unlike the other texts that name a loop's end, step 4 has no link to the exit conditions, so commit bab4242c's "Each now points" is not true of this file (fact-check claim 16a). Read literally, it also covers an item that ended on `abandon`, though context makes that unlikely to mislead.

**Recommendation:** Optional: link "its loop has ended" on line 56 to the exit conditions.

#### 5. The always-loaded global instructions still give the old rule

**Severity:** Informational
**Location:** `global-instructions/CLAUDE.md:29,58,119`
**Move:** #3 documentation drift
**Confidence:** High
**Legibility-target:** for-orchestrator-synthesis

**Evidence:** `re-review until clean`; `merges as soon as it is clean`

These conflict with the corrected texts, and every session loads them. The file is outside the four directories the brief names. The research doc already reports all three places with suggested wording, so nothing is needed on this branch beyond making sure the dev cycle picks the item up.

### Test pins

There is no finding against the tests.
- **Right level.** The prompt pin reads the emitted prompt on both `--start` and `--prompt`, as its neighbours do. It anchors the start of the marker line, so the old wording would fail it.
- **Right file.** The rule 5 and batch pins sit beside the existing exit-condition pins. They pin the pointer and do not copy the conditions.
- **Limit.** The tests pin wording only. Nothing checks that the texts agree on the cap gate, which is why finding 1 passes them.

### What Looks Good

- All three edits leave the exit conditions stated only in their owner file.
- The five next-action values, the rule predicates and the worked examples are unchanged, so verdicts outside a loop are unchanged.
- The `build-loop.sh` change is one line of heredoc text. The marker subject `handoff: ready` is unchanged and still matches the script's marker parser.
- pr-prep 3e, its checklist, the guides and the code-review SKILL.md links agree with the new texts, apart from finding 1.

### Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---|---|---|---|
| 1 | Ready-marker line omits the cap gate's `split` | Inconsistent | `scripts/build-loop.sh:2488` | Medium |
| 2 | Rule 4's loop caveat sits in rule 5 | Minor | `chat-synthesis.md:162-164` | Medium |
| 3 | Rule 3 and the printed line are unaddressed inside a loop | Minor | `chat-synthesis.md:149-164` | Low to Medium |
| 4 | Batch workflow has no link to the exit conditions | Informational | `parallel-worktrees.md:56,59` | High |
| 5 | Global instructions keep the old rule (already reported) | Informational | `global-instructions/CLAUDE.md:29,58,119` | High |

### Overall Assessment

The branch is consistent with the repo's conventions and removes real contradictions. Nothing is Breaking. Finding 1 is the most useful to fix, because the prompt is what a build loop acts on, and it is a few words plus the pin. Findings 2 and 3 can be settled together by moving and slightly rewording one sentence.

## Goal-Alignment Note

- **Success criterion:** a critique structured per the api-consistency-reviewer skill, returned as the final message.
- **Answered:** agreement with the exit conditions, cap gate, pr-prep 3e and checklist, guides, code-review skill and references, the rest of `loop_prompt` and the marker rules; naming; link form; rule 5 placement; test level.
- **Out of scope:** the merits of the exit conditions; the `Loop closed at` gap for exits 2 and 3 (already in the research doc); running the test suite.
- **Escalate:** nothing needs the owner. The orchestrator should decide whether finding 1 is fixed here or listed for the dev cycle, since the brief's criterion 2 asks only for the exit conditions.
