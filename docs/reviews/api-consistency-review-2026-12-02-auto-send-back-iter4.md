Commit: 81056794

# API Consistency Review — fix/auto-send-back-skips-cap-gate (iteration 4 of 4, final confirming pass)

**Scope:** full branch, `git diff main...HEAD` (main=747d6ddb, HEAD=81056794), `docs/reviews/` left out
**Date:** 2026-12-02
**Based on:** `docs/reviews/code-fact-check-report.md` (merged, k=3; iter4 r1-r3); prior rows in `docs/reviews/code-review-rubric-2026-12-01-fix-auto-send-back-skips-cap-gate.md` read as context (A11 not re-filed)

## Baseline Conventions

The "public surface" is rule text that loops and the dev cycle read, one runnable block, and one record line. Siblings read for the baseline:

- **Rule ownership** (`workflows/review-fix-loop.md` opening paragraph): this file owns the loop's control rules; pr-prep Step 3 "owns the step sequence of each iteration ... and when override-log rows are written". Each rule is stated once and linked from elsewhere.
- **Cap vocabulary** (`workflows/review-fix-loop.md` § Hard cap, § Iteration 4): "cap" means the 3-iteration review cap (or a granted bound). The cap gate is absolute: "**No further fix work, re-review, or test run may proceed** until a written decision is recorded". In `skills/dev-cycle/SKILL.md` § 7. Collect, "the cap" means the dispatch cap ("under the cap of 4", "up to the cap").
- **Gate names** (`skills/dev-cycle/SKILL.md` § 7. Collect): a ready branch is gated by `--merge BRIEF` when its POLICY is `self-merge` and by `--check BRIEF --expect TIP` for review. The auto send-back paragraph says a branch "refused below" goes back, which covers both. `scripts/build-loop.sh` prints the `failure-pattern gaps` refusal from the shared `check_line` path, which both modes reach (fact-check claim 4).
- **Record lines**: `Key: value` in a commit body, with a capitalised, hyphenated key and the value only (`Size: <count> code lines against <BASE>`, `Confidence:`, `Notes:`, `Failure-pattern grep:`, `Failure-pattern skip:`, `Live-verified:`).
- **Empty record commits**: precedent exists (`handoff:` marker commits; `workflows/pr-prep.md` "add the missing record as an empty commit on `main` (`git commit --allow-empty -F <m...`"; `workflows/branch-strategy.md` "still watching" commits).
- **Exit wording**: exit conditions say "Proceed to Phase 2 of pr-prep". Phase 2 step 5 (`workflows/pr-prep.md`) runs checks, and a failure "Caused by this branch" has the action "Fix before merging".
- **Shell blocks in workflows**: uppercase variables for operator inputs (`BASE` in pr-prep step 1a), with pathspecs `':(top)' ':(top,exclude)docs/'` for "code".

## Name-Pattern Audit

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `Cap-exempt: <REVIEWED sha>` | record line (commit body) | `Size: <count> code lines against <BASE>`, `Failure-pattern skip:`, `Live-verified:` | `workflows/review-fix-loop.md` § Size re-check; `skills/dev-cycle/SKILL.md` § 7; `CLAUDE.md` | Consistent: hyphenated key, value only (C18's suffix was removed) |
| empty `Cap-exempt` commit | record carrier | `handoff:` marker commits; pr-prep's `git commit --allow-empty -F` record on `main` | `workflows/pr-prep.md` (missing-record step); branch history (`4a15098f`) | Consistent |
| `RUBRIC` | block input (env var) | `BASE` (pr-prep 1a), `MAIN_WT`/`WT` (dev-cycle) | `workflows/pr-prep.md` § 1; `skills/dev-cycle/SKILL.md` | Consistent: uppercase operator input, now guarded by `${RUBRIC:?}` |
| `REVIEWED`, `STAMP` | block locals | `BASE`, `TIP` | `workflows/pr-prep.md` § 1; `skills/dev-cycle/SKILL.md` § 7 | Consistent |
| "A send-back with an unchanged code diff needs no cap decision." | bold-lead rule paragraph | "The counter carries across dispatches on one branch.", "A superseding loop closes the old one." | `workflows/review-fix-loop.md` § Hard cap | Consistent: same bold-lead sentence shape |
| "a ready branch at its cap" | term use | "has used its three iterations (or a granted bound's)" (same file); "the cap of 4" (dev-cycle, dispatches) | `workflows/review-fix-loop.md` § Hard cap; `skills/dev-cycle/SKILL.md` § 7 | Ambiguous at the link target (F4) |
| "a failure-pattern gap that `scripts/build-loop.sh --check` named" | gate reference | dev-cycle's `--merge BRIEF` / `--check BRIEF` | `skills/dev-cycle/SKILL.md` § 7 | Inconsistent (F1) |
| `sendback_block` | bats helper | `flat`, `section` | `test/skills/review-fix-discipline.bats` | Consistent: lower-case noun helper, stops at the next heading |
| test names "an auto send-back with an unchanged code diff skips the cap decision", "the send-back block exits 0 only for an unchanged code diff" | bats test names | "the cap's counter carries across dispatches and past-cap loops decide first" | `test/skills/review-fix-discipline.bats` | Consistent: plain-sentence behaviour names |

## Findings

#### F1. The exemption names only `--check`, but dev-cycle's self-merge send-backs are refused by `--merge`

**Severity:** Inconsistent
**Location:** `workflows/review-fix-loop.md`, § Hard cap, send-back paragraph (first sentence)
**Move:** 2 (naming against the grain), 3 (consumer contract)
**Confidence:** High
**Legibility-target:** for-author

Precedent: dev-cycle step 7 routes a ready branch through `--merge BRIEF` (POLICY `self-merge`) or `--check BRIEF --expect TIP` (review), and its auto send-back covers a branch "refused below" by either, used in `skills/dev-cycle/SKILL.md` § 7. Collect

Evidence (workflow): "for a conflict with the default branch or a failure-pattern gap that `scripts/build-loop.sh --check` named". Evidence (dev-cycle): "- **ready**, POLICY `self-merge`: `--merge BRIEF" and "- **ready**, review: `--check BRIEF --expect TIP`". The fact-check (claim 4) confirms `--merge` prints the same `failure-pattern gaps` refusal (`scripts/build-loop.sh`, `check_line`: `fv="refuse $a: ${#FP_GAPS[@]} failure-pattern gaps on $br (gap lines follow)"`). The owner's repos all run self-merge, so the common send-back comes from `--merge`. A loop that reads the sentence literally finds that its refusal came from `--merge`, not `--check`, and either takes the cap decision it did not need or decides for itself that the rule covers this case. The C13 fix (iteration 2) brought in the narrower name when it replaced "the merge gate".

**Recommendation:** Name the script, not one mode: "that `scripts/build-loop.sh` named (`--merge` or `--check`)". Pin the new words in the sentence case.

#### F2. A refused send-back has already merged and run tests, which the cap gate and the counter-carry paragraph forbid before the cap decision

**Severity:** Inconsistent
**Location:** `workflows/review-fix-loop.md`, § Hard cap (counter-carry paragraph and send-back paragraph) against § Iteration 4: cap-exceeded decision gate
**Move:** 3 (consumer contract), 7 (asymmetry)
**Confidence:** High

**Legibility-target:** for-author

Evidence: the send-back paragraph says "The loop commits the merge or the fix and runs its tests, then runs the block; ... On any other exit ... the merge or fix commit stays on the branch and the cap decision comes before the next pass." The cap gate says "**No further fix work, re-review, or test run may proceed** until a written decision is recorded". The counter-carry paragraph says the loop "writes the [cap decision] before any further pass, unless the send-back exemption below applies". Whether the exemption "applies" is known only after the pass has already run. On a refusal, the loop has done fix work and a test run past its cap with no decision recorded. Two sibling rules in the same section then disagree. The text also does not say whether that refused pass counts toward the counter, and the counter is "reconciled against the branch's review artifacts". This follows from iteration 4's reordering (A13's fix). Fact-check claim 3 confirms it.

**Recommendation:** Add one clause where the cap gate is stated, for example "(a send-back's merge or fix and its test run, § Hard cap, excepted)". Make the counter-carry paragraph say the exemption is decided by the block run after that pass. State whether a refused send-back pass counts.

#### F3. The exempt path no longer says the tests must pass, and Phase 2's failure triage then invites an unchecked code fix

**Severity:** Inconsistent
**Location:** `workflows/review-fix-loop.md`, § Hard cap, the paragraph after the block
**Move:** 3 (consumer contract: changed semantics)
**Confidence:** Medium
**Legibility-target:** for-author

Evidence (before 75662ca2): "then runs its tests (a code fix after a failed test means the cap decision), writes `Cap-exempt: <REVIEWED sha>`". After: "commits the merge or the fix and runs its tests, then runs the block; on exit 0 it records `Cap-exempt: <REVIEWED sha>` ... and proceeds to Phase 2 of pr-prep." The block reads only git state, so a failed test that the loop does not fix still exits 0. `workflows/pr-prep.md` step 5 then classes a branch-caused failure as "Fix before merging". That fix is a code edit made after the `Cap-exempt:` record, and nothing re-runs the block on it, which is the gap A10 closed for the step before. Every normal exit reaches Phase 2 with tests already green (pr-prep 3c). The exempt path is now the only exit where the text leaves the test outcome open. Fact-check claim 2 (r3) confirms the wording was dropped.

**Recommendation:** Restore the condition in a few words: "runs its tests, and once they pass, runs the block". A failure the loop cannot fix without a code edit then reaches the block as a code change and goes to the cap decision.

#### F4. "at its cap" links into a paragraph where "the cap" means the dispatch cap

**Severity:** Minor
**Location:** `workflows/review-fix-loop.md`, § Hard cap, send-back paragraph ("sends a ready branch at its cap back to its loop ([auto send-back](../skills/dev-cycle/SKILL.md#7-collect))")
**Move:** 2 (naming against the grain)
**Confidence:** Medium
**Legibility-target:** for-author

Precedent: "cap" is the dispatch cap in `skills/dev-cycle/SKILL.md` § 7. Collect ("re-dispatched, up to the cap", "under the cap of 4"), and the iteration cap in `workflows/review-fix-loop.md` § Hard cap ("has used its three iterations (or a granted bound's)")

The auto send-back fires "only while `--status` reads its DISPATCHED under 3", and that paragraph's "cap" counts dispatches. A reader who follows the link from "at its cap" lands on that dispatch cap. The exemption is about the review-iteration cap, so the bare word can be read the wrong way at the exact place the link sends the reader.

**Recommendation:** Use the sibling paragraph's wording: "a ready branch that has used its three iterations (or a granted bound's)", or "at its review cap".

#### F5. The paragraph prescribes a step sequence, which the file's header gives to pr-prep Step 3

**Severity:** Informational
**Location:** `workflows/review-fix-loop.md`, opening paragraph against § Hard cap's send-back paragraph
**Move:** 1 (baseline: rule ownership)
**Confidence:** Medium
**Legibility-target:** for-orchestrator-synthesis

Evidence: the header says "[pr-prep Step 3] owns the step sequence of each iteration (generate → triage and fix → test → re-review → exit)". The send-back paragraph now sets its own sequence (commit, test, block, empty record commit, Phase 2). The send-back pass is "not a counted iteration", so this does not break the letter of the header. It is still a second place that defines a loop step order. pr-prep 3e links to § Hard cap, so a reader can find it. No fix is needed this pass. If pr-prep Step 3 ever gains a send-back step, this is where the two would drift apart.

**Recommendation:** None required. Optionally add "(outside the iteration sequence pr-prep Step 3 owns)" to the paragraph.

## What Looks Good

- `Cap-exempt: <REVIEWED sha>` matches the repo's `Key: value` record-line shape, and its empty-commit carrier has precedent in pr-prep's missing-record step and the handoff markers.
- The block uses pr-prep step 1a's pathspec (`':(top)' ':(top,exclude)docs/'`), so "code" means what the size gate means.
- The bold-lead rule sentence and the "a split's included" construction match the paragraphs around it. The counter-carry paragraph now points at the exemption (C16).
- The bats pins follow the new wording exactly. `sendback_block` stops at the next heading, and the run case uses a local `rub`, not the suite's `RUBRIC`.
- Both links resolve: `#7-collect` targets "### 7. Collect" and `#step-1-determine-scope` targets "### Step 1: Determine scope".

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| F1 | The exemption names `--check` only; self-merge send-backs are refused by `--merge` | Inconsistent | `workflows/review-fix-loop.md` § Hard cap, send-back paragraph | High |
| F2 | A refused send-back merges and runs tests before the cap decision, against the cap gate and the counter-carry wording | Inconsistent | `workflows/review-fix-loop.md` § Hard cap vs § Iteration 4 | High |
| F3 | The exempt path dropped "tests pass"; Phase 2 step 5 then invites an unchecked code fix | Inconsistent | `workflows/review-fix-loop.md` § Hard cap, paragraph after the block | Medium |
| F4 | "at its cap" links into dev-cycle's dispatch-cap paragraph | Minor | `workflows/review-fix-loop.md` § Hard cap, send-back paragraph | Medium |
| F5 | A step sequence defined outside pr-prep Step 3 | Informational | `workflows/review-fix-loop.md` header vs § Hard cap | Medium |

## Overall Assessment

The surface this branch adds, the record line, the block's input variable, the empty record commit and the test helpers, follows the repo's conventions. No row in the audit introduces a new naming pattern. What is left is contract wording around the iteration-4 reordering, plus one term the iteration-2 fix narrowed. F1 is a one-word fix: name the script, not the `--check` mode. F2 and F3 each need one clause, so the cap gate allows a send-back's pre-decision pass and the exempt path requires passing tests before the block runs. If these stay open, a loop gets one of two results. In the common self-merge case it either over-applies the cap decision (F1) or decides on its own reading. Or it reaches Phase 2 with a failing test and fixes code after the exemption (F3). All three can be fixed in place, but this pass is the granted bound's last iteration, so a fix starts a fifth iteration past the cap. Under exit condition 2 they can ship open with author notes.

## Goal-Alignment Note

Goal: let a dev-cycle send-back of a capped, ready branch skip the cap decision when the branch's code outside `docs/` is unchanged. The block and its run case deliver that goal, and nothing in this review weakens the block's own guarantee. The findings are about the prose around the block. F1 narrows which send-backs the prose says qualify, against the dev cycle's real routing, so it works against the goal in the common self-merge case. F2 and F3 are about what happens on and after the check. They leave the goal intact but leave room for a loop to act outside the cap rules. None is a red blocker for the stated goal. F1 does the most to keep the change from working where it is meant to.
