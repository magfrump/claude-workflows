# API Consistency Review — feat/review-fix-discipline (loop pass 1)

**Scope:** `git diff main...HEAD` (base 1ef81488, reviewed HEAD 684c34b7): workflows/review-fix-loop.md, workflows/pr-prep.md, skills/code-review/SKILL.md, skills/code-review/references/rubric.md, test/skills/review-fix-discipline.bats, test/skills/code-review-factcheck-replication.bats, docs/working/research-2026-12-01-review-fix-discipline.md
**Date:** 2026-12-01
**Based on:** docs/reviews/code-fact-check-report-review-fix-discipline-pass1.md (Stage 1, k=1); brief `1ef81488:docs/working/briefs/2026-12-01-review-fix-discipline.md`

The "public surface" is the contract the workflow and skill text give agents that run the review-fix loop and the code-review skill: rule names, anchors, tier vocabulary, exit rules, and which document owns which rule.

## Baseline Conventions

- **Ownership statement.** `review-fix-loop.md`'s intro names what it owns (cap and exit conditions, split trigger, size re-check, fix-drift check, re-fire filters) and says "Each rule is stated in one place; the others link to it." pr-prep and the skill link to the owner (e.g. pr-prep 3d "code-review's SKILL.md owns both"; pr-prep 3e "owned by review-fix-loop.md § Hard cap"; rubric.md "Both rules are owned by SKILL.md").
- **Rule leads.** Rules in these files open with a bolded declarative sentence (`**A superseding loop closes the old one.**`, `**Fact-check red is scoped by subject (decision 031).**`), followed by the rule and a `Why:`/evidence citation.
- **Section headings.** Noun phrases, sometimes with a parenthetical qualifier (`## Fix-commit drift check (lite)`, `## Divergence detection (stuck-loop signal)`); links use GitHub slugs.
- **Tier vocabulary.** 🔴 Must Fix / 🟡 Must Address / 🟢 Consider (pr-prep 3b table, rubric.md).
- **"Loop" as a unit.** In rubric.md and SKILL.md Step 1, a loop is ended by `Loop closed at <sha>`; the next pass "starts a new loop" with full scope, a fresh `Fact-check runs:` line and no short-circuit marker. In review-fix-loop.md (pre-branch), "The counter belongs to the loop instance".
- **Pins.** Contract wording is pinned with fixed-string greps in `test/skills/*.bats` (e.g. `code-review-factcheck-replication.bats`).

## Name-Pattern Audit

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `## Fix discipline` (`#fix-discipline`) | section/anchor | `## Fix-commit drift check (lite)`, `## Divergence detection (stuck-loop signal)`, `## Re-flagged settled decisions (override-log filter)` | `workflows/review-fix-loop.md` | Consistent: noun-phrase heading, added to the intro's owned-rules list |
| `**The counter carries across dispatches on one branch.**` | rule lead | `**A superseding loop closes the old one.**` | `workflows/review-fix-loop.md` § Hard cap | Consistent in form; its content conflicts with the paragraph above it (finding A1) |
| `cap decision` (link text to `#iteration-4-cap-exceeded-decision-gate`) | term | "the gate's written decision" (pr-prep 3e), "a written decision" (gate section) | `workflows/review-fix-loop.md`, `workflows/pr-prep.md` | Consistent: anchor exists; the term is new but links its definition |
| `**Findings about the loop's own records are 🟢.**` | rubric rule lead | `**Fact-check red is scoped by subject (decision 031).**`, `**Record the critic's own severity, don't discard it.**` | `skills/code-review/references/rubric.md` § Unified Severity Mapping | Consistent; "records" is defined differently from the workflow (finding A4) |
| "the loop's own records" | term | fix-discipline list "(rubric, research doc, override-log row, commit message)" | `workflows/review-fix-loop.md` § Fix discipline | Inconsistent: rubric's list omits commit messages (A4) |
| `review-fix-loop.md#exit-conditions-iterations-13` | link target | `review-fix-loop.md#hard-cap-3-iterations` (pr-prep 3e, rubric.md) | `workflows/pr-prep.md`, `skills/code-review/references/rubric.md` | Consistent: slug resolves to `### Exit conditions (iterations 1–3)`; the bats pins the heading |
| `SKILL.md#step-1-determine-scope` (pr-prep 3a rider) | link target | `SKILL.md#step-1-determine-scope` in SKILL.md's own mechanic 6 | `skills/code-review/SKILL.md` | Consistent |
| `references/rubric.md#deliverable-2-code-review-rubric` (SKILL rider) | link target | same anchor in pr-prep 3a and SKILL Step 1 | `workflows/pr-prep.md`, `skills/code-review/SKILL.md` | Consistent |
| `test/skills/review-fix-discipline.bats` | test file | `code-review-factcheck-replication.bats`, `code-review-format-contract.bats`, `divergent-design-router.bats` | `test/skills/*.bats` | Consistent enough: `<topic>.bats` under `test/skills/`; it pins workflow files too, which the brief allowed |

## Findings

#### A1. The counter's unit is two things in adjacent paragraphs: "the loop instance" and "the branch"

**Severity:** Inconsistent
**Location:** `workflows/review-fix-loop.md` § Hard cap (3 iterations), paragraphs "The cap is per-loop…" and "The counter carries across dispatches…"; also the "superseding loop" paragraph after them
**Move:** 3 (consumer contract), 7 (asymmetry)
**Confidence:** High
**Legibility-target:** an agent resuming a loop on a branch, deciding what to write in `Iteration N of 3`

Evidence (whole § Hard cap read, through `### Iteration 4`'s end):
> The cap is **per-loop, not per-session**. Each review-fix loop carries its own counter; starting a fresh loop on a different PR or branch within the same session resets the count to zero. The counter belongs to the loop instance, not to the conversation.

> **The counter carries across dispatches on one branch.** A re-dispatched loop, a new session or a pass after merging the default branch continues the branch's count and never starts again at 1 (a `Loop closed at` line resets the review range, not this counter). Only a split's new branch starts a fresh counter.

> **A superseding loop closes the old one.** When a new loop, or a new dated rubric file, starts on a branch whose previous rubric file still has open 🔴 or 🟡 rows, …

The unchanged paragraph says the counter is per loop and belongs to the loop instance; the new one says it is per branch and survives a new loop (after `Loop closed at`, rubric.md and SKILL.md Step 1 say the next pass "starts a new loop"). The next paragraph still describes new loops starting on the same branch. "Only a split's new branch starts a fresh counter" also reads as excluding the "different PR or branch" reset one line above. An agent reading top-down gets "new loop → reset" and then "new loop → no reset". The research doc's Gotchas line ("the two do not read as contradicting") covers `Loop closed at` against the range rule, but not this paragraph. The fact-check flagged the same pair as Mostly accurate.

**Recommendation:** Make one sentence the owner. Fewest lines: in the unchanged paragraph, change "per-loop, not per-session … The counter belongs to the loop instance" to "per-branch, not per-session" (the counter belongs to the branch, not to the conversation), and drop "Only a split's new branch starts a fresh counter" in favour of "a split's new branch, or an unrelated branch, starts at zero".

#### A2. A second exit statement remains: "0R+0A merge standard" in the skill and rubric, stricter than the workflow's exit condition 2

**Severity:** Inconsistent
**Location:** `skills/code-review/SKILL.md` First-red short-circuit, mechanics 4 and 5; `skills/code-review/references/rubric.md` "Fact-check red is scoped by subject" paragraph; `workflows/pr-prep.md` step 3e (pre-existing, related)
**Move:** 3 (consumer contract)
**Confidence:** High that the texts disagree; Medium that this branch must fix it (see Escalation answer below)
**Legibility-target:** an agent deciding whether a pass that ends with author-noted 🟡 rows may exit

Evidence (whole mechanics list read, 1–7, plus the bound paragraph):
> 4. **Amber is NOT collected on a short-circuited pass,** … Ambers gate merge only on the final
>    pass (0R+0A, decision 031); gathering them over a surface about to be re-fixed is wasted.

> 5. **The terminal pass never short-circuits.** … the amber inventory is
>    complete for the 0R+0A merge decision.

rubric.md:
> map it to 🟡, not 🔴 — under the 0R+0A merge standard a comment fix costs the
> same as an ack, so it is still fixed, …

review-fix-loop.md, Exit conditions:
> 2. **Ship with documented known issues.** No Must Fix items remain, but Must Address or Consider items persist. … This exit, a `🟡 CONDITIONAL PASS`, needs a filled `Author note` in every open 🟡 row

pr-prep 3e (pre-existing):
> **e. Exit or repeat (hard cap: 3 iterations).** Exit when no Must Fix items remain and every Must Address item is resolved or acknowledged with a discoverable TODO or a concrete revisit trigger. … The exit conditions … are owned by [review-fix-loop.md § Hard cap]…

"0R+0A" (decision 031's term: zero red and zero amber) read literally forbids exit 2's ship with open ambers. These lines predate the branch, but the branch's stated goal is that "the skill and the workflow state one exit rule". The new bats only bans a clean-pass count, so it would not catch this second statement. pr-prep 3e also restates exit condition 1 inline (and leaves out condition 2) before saying the workflow owns the exit conditions.

**Escalation answer.** Brief criterion 4 names only "2 consecutive clean passes", so the letter of the brief is met. The goal sentence ("state one exit rule") is not met while mechanic 5 names "the 0R+0A merge decision". The smallest in-scope fix is two phrase swaps in SKILL.md: "(0R+0A, decision 031)" becomes "(the [exit conditions](../../workflows/review-fix-loop.md#exit-conditions-iterations-13))", and "the 0R+0A merge decision" becomes "the merge decision". The rubric.md line is a rationale that cites decision 031's standard. It could read "under decision 031's 0R+0A standard" or be left alone. pr-prep 3e's restatement is older and is better filed as a follow-up than widened into this unit.

**Recommendation:** Swap the two SKILL.md phrases as above, or record in the research doc's "For the dev cycle" that the 0R+0A wording is a remaining second exit statement for a follow-up.

#### A3. The k=1 justification is kept, but the 2-clean precondition it depended on is now stated nowhere a loop agent reads

**Severity:** Inconsistent
**Location:** `skills/code-review/SKILL.md` Stage 1 "Replication is loop-aware" paragraph and Step 1 "Loop-pass default range" (the "Cost to recall" sentence)
**Move:** 3 (consumer contract: changed semantics)
**Confidence:** Medium
**Legibility-target:** an agent or owner judging whether a single-draw k=1 loop pass is safe to exit on

Evidence (whole Stage 1 paragraph read, through "amending decision 031's k=1 for that pass)"):
> Every `--loop-pass` of a review-fix loop
> (whose exit rule is [review-fix-loop.md's](../../workflows/review-fix-loop.md#exit-conditions-iterations-13)) runs **k=1**. … Decision 031 argued that
> resampling across a loop's passes supplies the redundancy k=3 supplies within a pass (1−(1−p)ᴺ ≥
> 1−(1−p)³ for N≥3 draws).

Step 1:
> weakens decision 031's N≥3 resampling argument for k=1 on that code; the mitigation is that the
> final confirming pass reviews the full branch at k=3

Decision 031: "**2-clean is what makes k=1 safe**". Research doc, For the dev cycle: "after this unit no instruction states it. Decision-log row 63's k=3 final pass is what now supplies a second, replicated draw."

Before the branch, an agent read "requires 2 consecutive clean passes" next to k=1. Now the linked exit conditions allow an exit after one clean iteration. The skill still gives decision 031's N≥3 argument as the reason for k=1, but no longer says what guarantees N≥3. The research doc names the replacement (row 63's k=3 final pass), but the skill text doesn't. So the skill's rationale and the research doc's account differ, and the fact-check's "Mostly accurate" on the dropped proviso stays open. This is a real change to the contract (fewer passes are required), presented as removing a restatement.

**Recommendation:** Add one clause to the Stage 1 sentence so the skill matches the research doc: "…for N≥3 draws); the loop's second, replicated draw is now the final pass's k=3 (decision log 63)". Keep the owner reconciliation of decision 031 in the merge entry, as the research doc already says.

#### A4. "The loop's own records" is defined two ways: the rubric's list omits commit messages

**Severity:** Minor
**Location:** `skills/code-review/references/rubric.md` "Findings about the loop's own records are 🟢" paragraph; `workflows/review-fix-loop.md` § Fix discipline, third bullet
**Move:** 2 (naming/term consistency)
**Confidence:** Medium
**Legibility-target:** a critic tiering a finding about a fix commit's message

Precedent: the record list "(rubric, research doc, override-log row, commit message)" used in `workflows/review-fix-loop.md` § Fix discipline

Evidence:
> review-fix loop's own records (its rubric, research doc or override-log rows) is tiered
> 🟢 Consider, whatever its mapped tier, …

> - cites code in a record (rubric, research doc, override-log row, commit message) by path and name, not line number;

Both texts arrive in this branch and define the same term with different members. A finding about a loose line in an unmerged fix commit's message is a "record" by the workflow's list, and by the rubric's list it isn't, so it keeps its mapped tier. (Merged commit messages are already handled by the rubric's immutable-history exception.) The tier rule is the rubric's, so the rubric's list is the one that decides.

**Recommendation:** Make the lists match: add "commit messages" to the rubric's list, or drop it from the workflow's bullet if commit messages are meant to keep their tier.

#### A5. The carried counter has no named place to read it from

**Severity:** Minor
**Location:** `workflows/review-fix-loop.md` § Hard cap ("The counter carries across dispatches…") and § Per-iteration header
**Move:** 3 (consumer contract)
**Confidence:** Low
**Legibility-target:** a re-dispatched agent with no transcript of earlier dispatches

Evidence:
> A re-dispatched loop, a new session or a pass after merging the default branch continues the branch's count … (a `Loop closed at` line resets the review range, not this counter).

> if you cannot produce the header (e.g., because you are uncertain which iteration you are in), stop and reconcile against the prior review artifacts before continuing.

rubric.md: "a pass that starts a new loop, as SKILL.md's Step 1 decides it, writes the line afresh with its own number."

The failure the research doc names is a re-dispatched agent restarting at "Iteration 1 of 3", which happened because the count lived only in transcripts. The new rule says the count carries, but not where the count is read from. The one per-pass record in the rubric (`Fact-check runs:`) is written afresh after `Loop closed at`, which this rule says doesn't reset the counter. And passes don't map one-to-one onto iterations (the confirming pass). "Reconcile against the prior review artifacts" leaves the agent to work it out across dated and closed rubric files.

**Recommendation:** Optional. Name the source in one clause, e.g. "count the iterations recorded in the branch's rubric files, closed ones included". Or leave it and watch whether the falsifier loops restart the count again.

#### A6. The rider repeats part of the rubric's copy rule, and its "so…" clause names only the marker

**Severity:** Informational
**Location:** `skills/code-review/SKILL.md` First-red short-circuit, mechanic 6
**Move:** 3
**Confidence:** Medium
**Legibility-target:** an agent creating a new day's rubric file

Evidence (whole mechanic 6 read):
> When the loop's rubric is a new day's file, the pass that
> creates it copies any marker line, and the [`Fact-check runs:` line](references/rubric.md#deliverable-2-code-review-rubric), from the previous dated file, so the marker carries forward,
> unless that file is closed (`Loop closed at`), which starts a new loop per Step 1.

rubric.md already owns this ("a new dated file within the loop copies the line with the `Commit:` stamp … a pass that starts a new loop … writes the line afresh"). The rider agrees with it and links it, as the brief asked. Only the consequence clause ("so the marker carries forward") leaves out the runs line. No consumer would act differently.

**Recommendation:** None required. If touched again, "so both carry forward".

## What Looks Good

- The new section, its anchor, the rule lead and the link targets follow the existing shapes. Every new link resolves: `#fix-discipline`, `#exit-conditions-iterations-13`, `#iteration-4-cap-exceeded-decision-gate`, `#divergence-detection-stuck-loop-signal`, `SKILL.md#step-1-determine-scope`, `rubric.md#deliverable-2-code-review-rubric`.
- The intro's ownership list now includes "the fix discipline", so the new rule is registered with its owner in the same sentence that sets the one-source convention.
- pr-prep 3b links to the fix discipline in one clause rather than restating it, and the 3a rider turns a prose pointer into a link. Both are the established pattern.
- The rubric's record-finding tier sits next to decision 031's subject-scoped fact-check red, the analogous demotion. It uses the existing tier name ("🟢 Consider") and gives a tell ("what a reader would do differently").
- All three "2-clean" statements are removed from SKILL.md, and the replication bats now asserts the link rather than the old wording. The new bats pins the linked heading, so the anchor can't drift silently. Both suites pass at 684c34b7 (`bats test/skills/review-fix-discipline.bats test/skills/code-review-factcheck-replication.bats`).
- The research doc tells the owner about decision 031's now-unstated 2-clean pairing instead of editing `docs/decisions/`, which respects the ownership boundary.

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| A1 | Counter unit is "loop instance" and "branch" in adjacent paragraphs | Inconsistent | `workflows/review-fix-loop.md` § Hard cap | High |
| A2 | "0R+0A merge standard" is a second, stricter exit statement | Inconsistent | `skills/code-review/SKILL.md` mechanics 4–5; `rubric.md` subject-scoped red; `pr-prep.md` 3e | High (conflict) / Medium (in scope) |
| A3 | k=1 rationale kept without the 2-clean precondition or its replacement | Inconsistent | `skills/code-review/SKILL.md` Stage 1, Step 1 | Medium |
| A4 | "Loop's own records" list differs (commit messages) | Minor | `rubric.md` record-tier paragraph; `review-fix-loop.md` § Fix discipline | Medium |
| A5 | Carried counter has no named place to read it from | Minor | `workflows/review-fix-loop.md` § Hard cap | Low |
| A6 | Rider's consequence clause names only the marker | Informational | `skills/code-review/SKILL.md` mechanic 6 | Medium |

## Overall Assessment

The branch mostly follows the repo's conventions. The new names, headings, link targets and the one-source pointer pattern match their neighbours, and nothing breaks an existing consumer's anchors. The contract problems are about which rule is the one rule. The new counter rule contradicts the paragraph above it on what owns the counter (A1). The "one exit rule" goal leaves the skill's older "0R+0A" merge standard in place beside the workflow's exit condition 2 (A2). Removing "2 consecutive clean passes" is a real change to the exit contract, and the skill still justifies k=1 by an argument that depended on it, without naming the replacement the research doc gives (A3). A1 and A3 are small in-place fixes (one or two sentences each). A2 is two phrase swaps if taken in this unit, or a filed follow-up. A4–A6 are wording.

## Goal-Alignment Note

- **Success criterion (verbatim):** "A markdown report saved to docs/reviews/api-consistency-review-2026-12-01-review-fix-discipline.md in the worktree, structured per the api-consistency-reviewer skill."
- **Answered:** Yes. This report is saved at that path with the skill's sections: header, Baseline Conventions, Name-Pattern Audit, Findings, What Looks Good, Summary Table, Overall Assessment. Every finding carries Severity, Location, verbatim Evidence, Confidence and Legibility-target. The fact-check escalation (0R+0A) is answered in A2: the brief's letter is met, its goal is not, and the smallest fix is given.
- **Out of scope:** the research doc's incorrect FP-197..201 grep line and its size-line wording, and the commit message's "pins all of the above" overstatement. These are fact-accuracy items owned by the fact-check report, not contract consistency. Also out of scope: decision 031's own text (owner file) and the cap number (brief out of scope).
- **Escalate:** Decision 031 still says "2-clean is what makes k=1 safe", and after this branch no operative instruction requires two clean passes (A3). Reconciling that is the owner's call in `docs/decisions/`. The research doc already flags it, and the merge entry should name it.
- **Questions/Decisions:** Whether A2's 0R+0A wording is fixed in this unit or filed as a follow-up is the loop author's triage call. Both are consistent with the brief.
