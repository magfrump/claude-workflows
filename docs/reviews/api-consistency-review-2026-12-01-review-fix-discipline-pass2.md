# API Consistency Review — feat/review-fix-discipline (loop pass 2)

**Scope:** `git diff 684c34b7..eff35199` (loop-pass range, self-read): b3f0b794 (pass-1 review artifacts, context) and eff35199 (pass-1 fixes in `workflows/review-fix-loop.md`, `skills/code-review/SKILL.md`, `skills/code-review/references/rubric.md`, `test/skills/review-fix-discipline.bats`, the research doc, the rubric, one override-log row)
**Date:** 2026-12-01
**Based on:** docs/reviews/code-fact-check-report-review-fix-discipline-pass2.md (Stage 1, pass 2, k=1); pass-1 report docs/reviews/api-consistency-review-2026-12-01-review-fix-discipline.md; rubric docs/reviews/code-review-rubric-2026-12-01-feat-review-fix-discipline.md

The public surface is the contract the workflow and skill text give agents running the review-fix loop and the code-review skill: rule names, anchors, tier and status vocabulary, exit rules, and which document owns which rule.

## Baseline Conventions

Unchanged from pass 1, plus two record schemas this pass's fixes write into:

- **One owner per rule.** `review-fix-loop.md`'s intro: "Each rule is stated in one place; the others link to it." The cap, its counter and the exit conditions are owned there; tiers, status words and the override-log format by the code-review skill's references.
- **Override-log capture format** (`skills/code-review/references/override-log.md` § Capture format): `Original verdict` is one of `🔴 Must-Fix`, `🟡 Must-Address`, `🟢 Consider`, `Nit`, or, for an `Accepted-immutable` row only, `Fact-check Incorrect`; a machine-written row's `Reason` "starts with `[auto: code-review]`".
- **Immutable-history exception** (`rubric.md` § Unified Severity Mapping): where the log can be edited, the orchestrator writes the log row and "does not raise it as 🔴/🟡"; only where the log cannot be edited is the rubric row the record instead, with an Author note starting `[auto: code-review]`.
- **Pins.** Contract wording is pinned with fixed-string or ERE greps in `test/skills/*.bats`.

## Status of pass-1 findings

| Pass-1 | Status at eff35199 | Residual |
|---|---|---|
| A1 counter unit (loop vs branch) | Closed: "The cap is **per-branch, not per-session**: the counter belongs to the branch … and another branch, a split's included, starts at zero." | Two later sections still say "this loop's counter" (B3) |
| A2 second exit statement (0R+0A) | Closed in SKILL.md (mechanic 4 links the exit conditions; mechanic 5 says "the merge decision"; the pin bans `0R+0A`) | rubric.md's "so it is still fixed" still states the stricter rule (B2); pin misses the spaced form (B7) |
| A3 k=1 rationale without its proviso | Closed: Stage 1 now names the proviso and the final pass's k=3 | The new clause repeats the paragraph's last sentence (B5); the research doc's account of critic draws disagrees with Step 1 (B6) |
| A4 record list differs | Closed: rubric.md "(its rubric file, research doc, override-log rows or commit messages)" matches the workflow's "(rubric, research doc, override-log row, commit message)" | — |
| A5 (C2) carried counter has no source | Partly closed: "reconciled against the branch's review artifacts (closed rubrics included)" | The sentence attributes that to the per-iteration header, which does not say it (B4) |
| A6 (C3) "so the marker carries forward" | Closed: "so both carry forward" | — |

## Name-Pattern Audit

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `**per-branch, not per-session**` | rule phrase | `**per-loop, not per-session**` (replaced), `**The counter carries across dispatches on one branch.**` | `workflows/review-fix-loop.md` § Hard cap | Consistent: same bolded `per-X, not per-session` shape; agrees with the carry rule |
| `#per-iteration-header` (new link from § Hard cap) | anchor | `#iteration-4-cap-exceeded-decision-gate`, `#exit-conditions-iterations-13` | `workflows/review-fix-loop.md` | Consistent: resolves to `### Per-iteration header`; what the link cites is B4 |
| `../../workflows/review-fix-loop.md#exit-conditions-iterations-13` (mechanic 4) | link target | same target in SKILL.md Stage 1 | `skills/code-review/SKILL.md` | Consistent; pinned by the bats |
| "rubric file … or commit messages" | term members | fix-discipline list "(rubric, research doc, override-log row, commit message)" | `workflows/review-fix-loop.md` § Fix discipline | Consistent |
| "line a pass reads (the `Commit:` stamp, a marker line, `Fact-check runs:`)" | term | `Commit:` stamp and marker line in rubric.md § Deliverable 2, mechanic 6 | `skills/code-review/references/rubric.md`, `skills/code-review/SKILL.md` | Consistent: the three names match the record lines' existing names |
| `Accepted-immutable` (rubric A7 Status, override-log row) | status / verdict value | rubric.md § Status words; override-log.md § Capture format | `skills/code-review/references/` | Value consistent; the row's other fields are off-schema (B1) |
| bats test name "…restates no clean-pass count or 0R+0A" | test name | sibling test names in the same file | `test/skills/review-fix-discipline.bats` | Consistent |

## Findings

#### B1. The A7 closure is recorded in both places the exception says to choose between, and the log row is off its schema

**Severity:** Minor
**Location:** `docs/reviews/override-log.md`, last row (2026-12-01, `feat/review-fix-discipline`); `docs/reviews/code-review-rubric-2026-12-01-feat-review-fix-discipline.md`, 🟡 row A7
**Move:** 3 (consumer contract), 4 (record-format consistency)
**Confidence:** High (schema mismatch); Medium (that the log is editable on this branch: earlier rows of `feat/code-review-every-pass`, also a loop branch, were written there)
**Legibility-target:** a later pass's Step 3.5 override-log match, and an owner auditing which rows were machine-written

Evidence (log row):
> | 2026-12-01 | `feat/review-fix-discipline` | Commit 684c34b7's message says … (code-fact-check, pass 1, claim 27) | Fact-check Mostly accurate | Accepted-immutable | The commit is below this loop's later commits and a build loop may not rewrite its branch, so no new commit can edit the message; … |

override-log.md § Capture format:
> `Original verdict` | yes | One of `🔴 Must-Fix`, `🟡 Must-Address`, `🟢 Consider`, `Nit`, or — for an `Accepted-immutable` row only — `Fact-check Incorrect`

> Such rows are distinguishable from human overrides: the `Reason` cell starts with `[auto: code-review]`

rubric.md, immutable-history exception:
> the orchestrator appends an `Accepted-immutable` row to `docs/reviews/override-log.md` … and does not raise it as 🔴/🟡 … where the log cannot be edited …, the rubric row is the record instead: a 🟡 Must Address row whose Status cell reads `Accepted-immutable` and whose Author note starts with the `[auto: code-review]` reason the log row would carry.

Rubric A7 Author note:
> Commit 684c34b7 sits below this loop's commits, and the loop may not rewrite its branch; override-log row of 2026-12-01 …

The log row's `Original verdict` is not one of the schema's values, and its `Reason` lacks the `[auto: code-review]` mark that tells a machine row from a human override, so a reader of the log takes it for an owner decision. The exception gives one record or the other; this closure keeps a 🟡 row with the Accepted-immutable status and also writes the log row. (The exception is written for a fact-check Incorrect; A7 was Mostly accurate, which is why no schema value fits.) "The loop may not rewrite its branch" is not a rule in those words (fact-check pass 2); the exception's own words are "no new commit can edit".

**Recommendation:** In the log row, set `Original verdict` to `🟡 Must-Address` (the tier the rubric gave it) and start the Reason with `[auto: code-review] ` followed by "no new commit can edit the message" in place of "a build loop may not rewrite its branch". In the rubric's Author note, keep only the pointer to the log row. No new text.

#### B2. rubric.md still states the stricter exit rule in the present tense

**Severity:** Minor
**Location:** `skills/code-review/references/rubric.md` § Unified Severity Mapping, "Fact-check red is scoped by subject (decision 031)" paragraph
**Move:** 3 (consumer contract)
**Confidence:** Medium
**Legibility-target:** an agent deciding whether a comment-only 🟡 may ship with an author note

Evidence (whole paragraph read through "…are in `docs/decisions/031-review-loop-tier-and-factcheck-policy.md`."):
> map it to 🟡, not 🔴 — under decision 031's 0R+0A merge standard a comment fix costs the
> same as an ack, so it is still fixed, but a stale *comment* no longer carries a code
> defect's merge-blocking authority.

review-fix-loop.md, exit condition 2:
> No Must Fix items remain, but Must Address or Consider items persist. … This exit, a `🟡 CONDITIONAL PASS`, needs a filled `Author note` in every open 🟡 row

The fix attributes the standard to decision 031, but "so it is still fixed" remains an operative present-tense statement that every such 🟡 is fixed. Exit condition 2 lets it ship open with a note. The eff35199 body's Notes calls the line "attributed history, not … an exit rule", but the consequence clause is not history. This is the half of pass-1 A2 left in place; the bats bans `0R+0A` only in SKILL.md, so nothing would catch a reader taking it as the rule.

**Recommendation:** Delete the rationale clause: "map it to 🟡, not 🔴: a stale *comment* no longer carries a code defect's merge-blocking authority." The rationale stays in decision 031, which the paragraph already links. This removes text and the last `0R+0A` outside `docs/decisions/`.

#### B3. Two later sections still name the counter "this loop's" after A1 gave it to the branch

**Severity:** Minor
**Location:** `workflows/review-fix-loop.md` § Early split trigger (first paragraph) and § Size re-check (second paragraph)
**Move:** 2 (term consistency)
**Confidence:** High
**Legibility-target:** an agent splitting a unit, deciding which counter the remaining branch keeps

Precedent: "the counter belongs to the branch" used in `workflows/review-fix-loop.md` § Hard cap

Evidence:
> It moves to its own branch and loop with a fresh counter, and the rest continues toward exit on this loop's counter.

> (the unit that stays on this branch keeps this loop's iteration counter, so a split never resets the cap)

The owner sentence now says the counter belongs to the branch and survives a new loop. These two phrases still tie it to "this loop", which after a `Loop closed at` line or a re-dispatch is a different loop than the one that started the count. The behavior they describe is the same as § Hard cap's, so no consumer acts wrongly today, but the term the A1 fix settled is used two ways again in one file.

**Recommendation:** Two word swaps: "this loop's counter" → "this branch's counter"; "this loop's iteration counter" → "this branch's iteration counter".

#### B4. The carry rule attributes "closed rubrics included" to the per-iteration header, which does not say it

**Severity:** Minor
**Location:** `workflows/review-fix-loop.md` § Hard cap, "The counter carries across dispatches on one branch." paragraph; § Per-iteration header
**Move:** 3 (consumer contract), 7 (asymmetry between a rule and the section it cites)
**Confidence:** High
**Legibility-target:** a re-dispatched agent with no transcript, choosing which artifacts to count iterations from

Evidence:
> continues the branch's count, reconciled against the branch's review artifacts (closed rubrics included) as the [per-iteration header](#per-iteration-header) says,

§ Per-iteration header (whole section read):
> if you cannot produce the header (e.g., because you are uncertain which iteration you are in), stop and reconcile against the prior review artifacts before continuing.

The cited section reconciles only when the agent is unsure and says "prior review artifacts", not closed rubrics. An agent that follows the link to the owner finds a narrower rule than the one attributed to it, and an agent that is not unsure (the restart-at-1 failure the research doc names was not one of doubt) is not told to reconcile. The rule is now stated half in each place.

**Recommendation:** State it once in the header: change "reconcile against the prior review artifacts" to "reconcile against the branch's review artifacts, closed rubrics included", and in § Hard cap cut the parenthetical, leaving "…continues the branch's count (see the [per-iteration header](#per-iteration-header)) and never starts again at 1…". Or drop "as the per-iteration header says" and leave the header alone.

#### B5. The A3 fix states the final pass's k=3 twice in one paragraph

**Severity:** Informational
**Location:** `skills/code-review/SKILL.md` Stage 1, "Replication is loop-aware" paragraph
**Move:** 3
**Confidence:** Medium
**Legibility-target:** an agent reading why a loop pass runs k=1

Evidence (whole paragraph read through "amending decision 031's k=1 for that pass)."):
> (1−(1−p)ᴺ ≥ 1−(1−p)³ for N≥3 draws), provided more than one clean pass is required; the exit rule does not require that, so the
> final pass's k=3 below supplies the replicated fact-check draw.

> code no fix touched is drawn only on the loop's first and final passes (Step 1's full-scope fallbacks add draws); the final pass's k=3 restores the within-pass redundancy on that code (decision log 63, …).

The fix's closing clause and the paragraph's last sentence make the same claim with different words ("supplies the replicated fact-check draw" / "restores the within-pass redundancy"). By the branch's own fix discipline (fewest lines, no restatement), the earlier one is the copy.

**Recommendation:** End the fix's sentence at the proviso: "…for N≥3 draws), provided more than one clean pass is required, which the exit rule does not." The last sentence already names what replaces it.

#### B6. The research doc says critics get "one draw" over untouched code; SKILL.md Step 1 says two

**Severity:** Minor
**Location:** `docs/working/research-2026-12-01-review-fix-discipline.md` § For the dev cycle, second bullet; `skills/code-review/SKILL.md` Step 1 "Loop-pass default range" and Stage 1
**Move:** 3 (consumer contract: a record the owner acts on)
**Confidence:** High
**Legibility-target:** the owner reconciling decision 031's 2-clean pairing in the merge entry

Evidence:
> Decision-log row 63's k=3 final pass now supplies a replicated draw for the fact-check only; the critics, security included, get one draw over code no fix touched.

SKILL.md Stage 1:
> code no fix touched is drawn only on the loop's first and final passes

The final pass runs the full panel without `--loop-pass`, so critics draw twice on untouched code (first and final passes); what they lack is a replicated draw within a pass. The fact-check pass 2 flags this as Incorrect. Under the branch's own record tier this keeps its tier, since it misstates a fact the owner acts on when deciding how to amend decision 031.

**Recommendation:** Swap "get one draw over code no fix touched" for "get no replicated draw over code no fix touched". Same length.

#### B7. The new pin misses the spaced form `0R + 0A`

**Severity:** Informational
**Location:** `test/skills/review-fix-discipline.bats`, test "code-review SKILL.md points to the workflow's exit rule and restates no clean-pass count or 0R+0A"
**Move:** 3 (contract pin coverage)
**Confidence:** High
**Legibility-target:** a future editor of SKILL.md

Evidence:
> if echo "$s" | grep -qiE '(2|two)[- ](consecutive[- ])?clean|0R\+0A'; then

Decision 031 and its log row write the term both ways in prose elsewhere; a reintroduced "0R + 0A" passes the pin. Both suites pass at eff35199 (23/23, `bats test/skills/review-fix-discipline.bats test/skills/code-review-factcheck-replication.bats`).

**Recommendation:** `0R ?\+ ?0A` in both the test and its message pattern. Optional.

## What Looks Good

- A1's fix replaces the per-loop paragraph rather than adding a reconciling sentence: one line now owns the counter's unit, and the split exception folds into it ("another branch, a split's included, starts at zero").
- A2's fix in SKILL.md is the two phrase swaps recommended, with the exit link reused from Stage 1, and the pin now guards it.
- A4's fix aligns the two record lists, and C1's addition names the three record lines by the names the rubric format already uses.
- C3's fix is two words.
- The new `#per-iteration-header` link resolves; all links added in pass 1 still resolve.
- The rubric's A7 row uses an existing status word (`Accepted-immutable`) instead of inventing one.

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| B1 | A7 closure recorded in both rubric and log; log row off schema (`Original verdict`, no `[auto: code-review]`) | Minor | `docs/reviews/override-log.md` last row; rubric A7 | High |
| B2 | rubric.md "so it is still fixed" keeps the stricter exit rule | Minor | `rubric.md` subject-scoped red paragraph | Medium |
| B3 | "this loop's counter" in split trigger and size re-check | Minor | `review-fix-loop.md` § Early split trigger, § Size re-check | High |
| B4 | Carry rule cites the header for "closed rubrics included"; header doesn't say it | Minor | `review-fix-loop.md` § Hard cap, § Per-iteration header | High |
| B6 | Research doc "one draw" vs SKILL "first and final passes" | Minor | research doc § For the dev cycle | High |
| B5 | Final pass's k=3 stated twice in Stage 1 | Informational | `SKILL.md` Stage 1 | Medium |
| B7 | Pin misses `0R + 0A` | Informational | `review-fix-discipline.bats` | High |

## Overall Assessment

All six pass-1 findings are closed in their main location, mostly by replacing text rather than adding it. No new contract breaks: anchors resolve, the bats suites pass, and the counter and exit rules each have one owner. What remains are smaller ownership slips the fixes left or made: two leftover "this loop's counter" phrases (B3), a link that credits the header with a rule it doesn't hold (B4), the rubric's last present-tense 0R+0A consequence (B2), and the A7 record written both ways and off its schema (B1). Each recommended fix removes or swaps words; none adds a sentence. None is red; B1–B4 and B6 are Minor wording or record fixes, B5 and B7 optional.

## Goal-Alignment Note

- **Success criterion (verbatim):** "A markdown report saved to docs/reviews/api-consistency-review-2026-12-01-review-fix-discipline-pass2.md in the worktree, structured per the api-consistency-reviewer skill."
- **Answered:** Yes. Saved at that path with the skill's sections (header, Baseline Conventions, Name-Pattern Audit, Findings, What Looks Good, Summary Table, Overall Assessment), plus a status table for pass-1 A1–A6. Every finding carries Severity, Location, verbatim Evidence, Confidence and Legibility-target; B3 carries the precedent line.
- **Out of scope:** the research doc's "three research-doc lines" count (four changed), eff35199's missing `Size:` line, and the rubric's "Fixed in the pass-1 fix commit (the commit after b3f0b794)" wording: fact-accuracy and process items owned by the fact-check report. `workflows/pr-prep.md` 3e's older inline exit restatement (noted pass 1, outside this range). Decision 031's text (owner file).
- **Escalate:** None new. Pass 1's escalation stands: decision 031 still says "2-clean is what makes k=1 safe", and the owner reconciles it in `docs/decisions/`; B6 matters because the merge entry will quote that research-doc line to the owner.
