Commit: 20624360
# API Consistency Review — fix/auto-send-back-skips-cap-gate (final confirming pass)

**Scope:** full branch, `git diff main...HEAD` at 20624360 (`workflows/review-fix-loop.md` § Hard cap, `test/skills/review-fix-discipline.bats`, the research doc, the loop's rubric as a record)
**Date:** 2026-12-01
**Based on:** the merged Stage-1 fact-check summary (`docs/reviews/code-fact-check-report.md`, replicates `-auto-send-back-final-r1..r3.md`); earlier api-consistency reports (`-auto-send-back.md`, `-pass2.md`) as advisory context

## Baseline Conventions

- **Producer of the block's inputs.** The code-review skill writes the rubric's first line `Commit: <reviewed HEAD short SHA>` on every pass, and `Loop closed at <reviewed HEAD sha>` only "when the final confirming pass is clean" (`skills/code-review/SKILL.md:126-129`, `skills/code-review/references/rubric.md:20-26`). A loop that ends at its cap with a not-clean final pass writes no such line; repo rubrics say so in so many words (`docs/reviews/code-review-rubric-2026-11-26-questions-feedback-guard-review-fix-loop.md:34`: "So this file carries no \"Loop closed\" line"; same in `...-report-fixtures-review-fix-loop.md:10`, `...-feat-code-review-every-pass.md:11,27`). In the 52 dated rubrics of 2026-11/12, 11 carry `Loop closed at`.
- **Record lines a reader greps.** Capitalised, optionally hyphenated key, colon, value: `Size: <count> code lines against <BASE>` (`workflows/review-fix-loop.md:78`), `Confidence:` / `Notes:` (global commit format), `Live-verified:`, `Failure-pattern skip:` (dev-cycle step 7).
- **Runnable blocks in workflows.** A fenced `bash` block parameterised by an upper-case variable the prose names (`BASE` in pr-prep step 1a, `workflows/pr-prep.md:91`), pathspec `':(top)' ':(top,exclude)docs/'` for "code".
- **Exit wording.** "Proceed to Phase 2 of pr-prep" (§ Exit conditions); cap decisions name `escalate | split | abandon`.
- **Bats suite style.** `setup()` binds file paths; cases are lowercase sentences failing via `|| fail "..."`; git-building suites `load hermetic-git` above `setup()` and call `pin_hermetic_git` inside `setup()` (`test/hooks/log-usage.bats:19-24`, `live-verify-gate.bats:31-52`, `guard-trusted-writes.bats:24-42`); the helper's header says "Load it from a suite in test/hooks/ ... and call `pin_hermetic_git` in setup()" (`test/hooks/hermetic-git.bash:3-7`).

## Name-Pattern Audit

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `Cap-exempt: <REVIEWED sha>` | record line (commit body) | `Size: <count> ...`, `Live-verified:`, `Failure-pattern skip:` | `workflows/review-fix-loop.md:78`; `skills/dev-cycle/SKILL.md:815` | Consistent — key-colon-value, value only (pass-2 C18 fixed) |
| `RUBRIC` | block input variable | `BASE` | `workflows/pr-prep.md:91`; `workflows/review-fix-loop.md:78` | Consistent; guarded by `${RUBRIC:?}` |
| `REVIEWED`, `STAMP`, `out` | block locals | `BASE` | `workflows/pr-prep.md:91` | Consistent (upper-case for prose-referenced values; `out` is block-private) |
| "send-back exemption" / "A send-back with an unchanged code diff needs no cap decision." | rule name (bold lead) | "The counter carries across dispatches on one branch.", "A superseding loop closes the old one." | `workflows/review-fix-loop.md:28-49` | Consistent — bold declarative lead, same section |
| `scripts/build-loop.sh --check` (as the gate's name) | reference | dev-cycle step 7 "refused below", rubric.md:44 `scripts/build-loop.sh --check` | `skills/code-review/references/rubric.md:44` | Consistent (pass-2 C13 fixed) |
| `sendback_block` | bats helper | `flat`, `section`, `fail` | `test/skills/review-fix-discipline.bats:19-40` | Consistent — lowercase snake helper |
| case names "an auto send-back with an unchanged code diff skips the cap decision", "the send-back block exits 0 only for an unchanged code diff" | bats test names | "the cap's counter carries across dispatches and past-cap loops decide first" | same file :60 | Consistent |

## Findings

#### F1. The block's required input is written only by a clean final pass, so the exemption cannot fire for the case the brief names as its motive

**Severity:** Inconsistent
**Location:** `workflows/review-fix-loop.md:38,47`; producer `skills/code-review/SKILL.md:126-128`, `skills/code-review/references/rubric.md:25`
**Move:** 3 (consumer contract) / 7 (asymmetry between producer and consumer)
**Confidence:** High (on the mechanism); Medium (on how often it bites)
**Legibility-target:** for-author

Evidence: block — "REVIEWED=$(grep '^Loop closed at ' \"$RUBRIC\" | cut -d' ' -f4)" and "case $REVIEWED in ''|*[!0-9a-f]*) exit 1 ;; esac"; prose — "Any other exit, a missing `Loop closed at` line's included, means the cap decision comes first." Producer — "when it is clean, it adds `Loop closed at <reviewed HEAD sha>`". The brief's motive — "a send-back whose code diff is unchanged needs no new review, as Q-394's loop showed" — names a loop whose rubric (`docs/reviews/code-review-rubric-2026-11-26-questions-feedback-guard-review-fix-loop.md`, on main) begins `Commit: bf2856a3` / `Loop-pass short-circuit: used at f8b25b80`, with no `Loop closed at` line, and says why at :34: "the final pass was not clean and the loop is at its cap of three iterations, so it is not closed". Its approved tip also held post-pass fixes no review read, so even `Commit:` as `REVIEWED` would exit 1.

The block fails closed, so nothing breaks; but the contract it consumes is produced only by loops whose third pass was a clean confirming pass. Loops that reach the cap via exit condition 2 (ship with known issues), the shape of the motivating Q-394 loop and of 41 of 52 recent rubrics, always meet the cap decision on a send-back, which is the owner question the brief set out to remove. Neither the research doc's Residual risk nor its "For the dev cycle" section says so, and the sentence it proposes for step 7 ("skips the cap decision when its new tip passes the check block") would read as covering every at-cap send-back. That is defensible (an unclosed loop has unreviewed fixes; A3/A7 made the rubric line the only trusted anchor), but it is a scope narrowing against brief criterion 2 that a later reader of the dev cycle will not infer.

**Recommendation:** Add one Residual-risk line to the research doc: the exemption covers only loops closed by a clean final pass; an at-cap loop that shipped with open findings or unreviewed post-pass fixes (Q-394's) still gets the cap decision. Qualify the proposed step-7 sentence the same way ("...a loop whose rubric carries `Loop closed at`..."). Do not widen the block to `Commit:`: that would re-open A3/A7.

#### F2. The rubric's 🟡 table is split by a blank line, so the record's parser sees A1–A5 only

**Severity:** Minor
**Location:** `docs/reviews/code-review-rubric-2026-12-01-fix-auto-send-back-skips-cap-gate.md:26`
**Move:** 3 (record consumed by `scripts/build-loop.sh --check`'s rubric line)
**Confidence:** High (fact-check Claim 1, executed)
**Legibility-target:** for-author

Evidence: line 25 `| A5 | ... |`, line 26 empty, line 27 `| A6 | The block reads only HEAD ...`. The gate prints "N red and M amber rows, none open" from this table (see the Q-394 `--check` output, `docs/working/questions-archive.md`: "6 red and 51 amber rows, none open"). A6–A9 are all fixed, so no open row is hidden; the printed count would be 5, not 9. Already escalated to the orchestrator by the fact-check; listed here only because the rubric is in scope as a record a script reads.

**Recommendation:** Delete the blank line when this pass rewrites the rubric.

#### F3. Whether the merge or fix commit stands when the block exits non-zero is unstated, and "its next commit" has no named carrier

**Severity:** Minor
**Location:** `workflows/review-fix-loop.md:30,47`
**Move:** 3 (sequencing contract with the cap gate)
**Confidence:** Medium
**Legibility-target:** for-author

Evidence: counter rule — "writes the [cap decision] before any further pass, unless the send-back exemption below applies"; exemption — "The loop runs it after committing the merge or the fix, then runs its tests ..., writes `Cap-exempt: <REVIEWED sha>` in the body of its next commit, and proceeds to Phase 2 of pr-prep." Whether the exemption applies is known only after a commit is made, so a failing run leaves a merge commit made before the cap decision (fact-check Claim 8, escalated). On the passing path the merge or fix is already committed, so the `Cap-exempt:` line needs a further commit; on a build loop that has nothing else to commit, the reader cannot tell whether a docs-only commit (allowed: the block ignores pending `docs/` edits) is the intended carrier. A consumer reconciling the counter "against the branch's review artifacts" may find no record.

**Recommendation:** One clause: "a non-zero exit leaves the commit in place and the cap decision is written next" (or whichever the orchestrator settles for Claim 8), and "writes `Cap-exempt:` in the body of a following commit (a docs-only one if nothing else is pending)".

#### F4. Cross-directory use of the hooks-suite helper, called outside `setup()`, against the helper's stated contract

**Severity:** Minor
**Location:** `test/skills/review-fix-discipline.bats:17,101`; `test/hooks/hermetic-git.bash:3-7,30-32`
**Move:** 1/2 (suite conventions)
**Confidence:** High
**Legibility-target:** for-author

Precedent: `load hermetic-git` above `setup()` and `pin_hermetic_git` inside `setup()` used in `test/hooks/{log-usage,live-verify-gate,guard-trusted-writes}.bats`; shared cross-directory helpers live in `test/lib/` (`load ../lib/hermetic-env`, `test/lib/build-loop-fixtures.bash`).

Evidence: `load ../hooks/hermetic-git` sits after `setup()` and is the only `load ../hooks/...` in `test/`; the call is in the case body ("pin_hermetic_git" after `sendback_block`). The helper says "Load it from a suite in test/hooks/ ... and call `pin_hermetic_git` in setup()" and "This file is here, not in test/lib/, because the brief that added it was held to test/hooks/." Functionally sound: the case's first git command follows the call, and the other six cases run no git. The cost is that the helper's header now misdescribes its consumers, so a later move of the helper to `test/lib/` (which its own comment anticipates) breaks this suite silently at load time. Not a regression in behaviour.

**Recommendation:** Leave the call in the case (pinning in `setup()` would change six text-only cases for nothing), and either add a one-line comment at the `load` naming why it reaches into `test/hooks/`, or file the helper's move to `test/lib/` as a follow-up. Editing the helper header is outside this brief.

#### F5. Size against the brief: 18 lines outside tests and a 10-line block where the brief asked for "one or two sentences" and "a few lines"

**Severity:** Informational
**Location:** `workflows/review-fix-loop.md:30-47`; brief criteria 2 and 6
**Move:** 3 (contract with the brief that commissioned the change)
**Confidence:** High
**Legibility-target:** for-orchestrator-synthesis

Evidence: `git diff --numstat main...HEAD -- ':(top)' ':(top,exclude)docs/'` → `18 1 workflows/review-fix-loop.md`, `89 0 test/skills/review-fix-discipline.bats` (108, matching 20624360's `Size: 108 code lines against main`). The brief: "One or two sentences ... Say how the loop shows that (one command ...)", "Size: a few lines outside tests." The growth is traced in the research doc: the one-line merge-tree command failed every docs-only conflict (A1), every gap fix after main moved (A2), trusted a hand-typed sha (A3), read only HEAD (A6), and accepted a ref or mismatched `Loop closed at` (A7). Each added line is a guard the run case proves load-bearing (mutants in the research doc's iteration-1 notes). Weighed against H2 (fail closed) and S4 (mechanical steps tested), the growth is justified; the prose around the block is three sentences, close to the brief's intent, and the block is the brief's "one command" made correct. What is missing is a single place that says the brief's criterion 6 was exceeded and why: the research doc explains each line, but neither it nor a commit body states "criterion 6 exceeded: 18 lines; reason: A1-A7".

**Recommendation:** State the deviation once in the merge message (criterion 6, 18 code lines outside tests, the A-row reasons). No change to the block.

## What Looks Good

- The block's inputs match their producer's grammar exactly: `^Commit: ` field 2 and `^Loop closed at ` field 4 are the forms `rubric.md:20,25` define, and duplicated or malformed lines fall to the hex `case` (a newline is not in `[0-9a-f]`) and exit 1.
- "Code" means the same as pr-prep step 1a's size gate: the identical pathspec `':(top)' ':(top,exclude)docs/'` (`workflows/pr-prep.md:91`).
- Links resolve to real headings: `#7-collect` (`### 7. Collect`, `skills/dev-cycle/SKILL.md:790`), `#step-1-determine-scope` (`### Step 1: Determine scope`, `skills/code-review/SKILL.md:95`).
- The counter-carry paragraph points forward to the exemption ("unless the send-back exemption below applies"), so the only override of the cap rule lives in one section (S3), and the bats text case pins both sentences.
- The exempt pass uses the file's own exit wording ("proceeds to Phase 2 of pr-prep") and names the gate by its command (`scripts/build-loop.sh --check`).
- The run case extracts the block from the workflow and executes it, so the prose cannot drift from what is tested; `bats test/skills/review-fix-discipline.bats` passes 7/7 at 20624360 (run from the scratch dir, under `timeout`).
- Pass-2 consistency fixes (C15–C20) all hold at HEAD.

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| F1 | Exemption needs `Loop closed at`, which only a clean final pass writes; the brief's Q-394 motive case never qualifies; not named in research doc or step-7 sentence | Inconsistent | `workflows/review-fix-loop.md:38,47` | High / Medium |
| F2 | Blank line splits the rubric's 🟡 table (parser sees A1–A5) | Minor | rubric `:26` | High |
| F3 | Failing-exit commit status and the `Cap-exempt:` carrier commit unstated | Minor | `workflows/review-fix-loop.md:30,47` | Medium |
| F4 | `hermetic-git` loaded from `test/hooks/` and called outside `setup()`, against the helper's header | Minor | `test/skills/review-fix-discipline.bats:17,101` | High |
| F5 | Size exceeds brief criteria 2/6; justified by A1–A7 but not stated as a deviation | Informational | `workflows/review-fix-loop.md:30-47` | High |

## Overall Assessment

The change is consistent with the workflow's conventions: names, the record line, the pathspec, link targets and exit wording all follow their neighbours, and the earlier passes' consistency findings are closed. No finding is breaking, and the block fails closed in every case checked. The one substantive point is F1, a reach gap rather than a defect: by requiring the `Loop closed at` line (correctly, after A3/A7), the exemption applies only to loops that closed clean, and the motivating Q-394 loop would still have met the cap decision. Saying so in the research doc and in the proposed step-7 sentence keeps the dev cycle from expecting more than the rule gives. F2–F4 are fixable in place in a line each; F5 needs only a sentence in the merge message.

## Goal-Alignment Note
- Success criterion (restated verbatim): a markdown report saved to docs/reviews/api-consistency-review-2026-12-01-auto-send-back-final.md in the worktree, structured per the api-consistency-reviewer skill.
- Answered: yes — saved at that path with the skill's sections; every finding carries Severity, Location, verbatim Evidence, Confidence and Legibility-target; F4 (naming/convention-shaped) carries a `Precedent:` line; the brief's size intent is weighed in F5.
- Out of scope: hostile-author paths (S1: a later sha written into both rubric lines, checkout config shaping merge-tree); the earlier agent reports as review targets; the gate-side recheck the brief excluded.
- Escalate: F1 to the orchestrator (decide whether the narrowed reach is accepted and recorded, or becomes a follow-up brief); F2 and F3 overlap fact-check Claims 1 and 8, already escalated.
- Decisions I made: treated a fail-closed reach gap against the brief's motive as Inconsistent rather than Breaking, since no existing consumer breaks; counted the rubric's blank line as an API-consistency record finding because a script parses it.
