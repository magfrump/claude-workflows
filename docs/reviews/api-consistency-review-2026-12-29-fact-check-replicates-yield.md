# API Consistency Review — research/fact-check-replicates-yield (pass 2)

Commit: 27b8024c

**Scope:** `git diff main...HEAD -- docs/working/`: one new file, `docs/working/research-2026-12-29-fact-check-replicates-yield.md` ("the doc")
**Date:** 2026-12-29
**Based on:** the fact-check results in the brief (26 claims). Its findings are not repeated. I read the script but did not rerun it.

### Baseline Conventions

- **Owner questions** (`guides/owner-questions.md`): a four-column options table, one judgment per entry, a `Read:` link, an `Interim:` line, internal references explained. Closest siblings: the two drafts in `docs/working/research-2026-12-23-auto-approve-widening.md` (table at :271 and :296).
- **Agreement rate** (`skills/code-review/SKILL.md:723-726`): clusters where all *reporting* runs agreed, over total clusters.
- **Research docs** (`workflows/research-plan-implement.md:136-152`): a literal `Failure-pattern grep:` line, and a `## Files read` section opened by `Last verified:`. Of the eight docs dated 2026-12-28 or 12-29, four have no `Files read` section, this one included.
- **Token figures:** "weighted" means the scale of `scripts/loop-spend.py`, which prints weighted and raw figures separately.

### Name-Pattern Audit

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| "run" (one fact-check agent) | term | "replicate", "fact-check run" | `skills/code-review/SKILL.md`; `docs/decisions/log.md` rows 90, 91, 100 | Consistent; defined at doc:3 |
| "confirming pass" | term | "final confirming pass", "confirming pass" | log row 63; `workflows/review-fix-loop.md:63,81` | Consistent; the workflow also uses it for passes other than the last |
| rates "a", "b", "c" | metric | "agreement rate" | `skills/code-review/SKILL.md:723-726` | None of the three is the skill's rate: Finding 2 |
| "full" / "part" report | category | none | none; searched `skills/code-review/`, `workflows/` | New; defined at doc:26-32 |
| "untouched" / "touched" / "unknown" | category | "code no fix touched", "untouched code" | log row 63 | Consistent; defined at doc:56 |
| `Failure-pattern grep: FP-083, FP-088` | parsed line | the same line in siblings | `docs/working/research-2026-11-*.md`; read by `scripts/build-loop.sh:1815,1847` | Consistent; it satisfies the parser |
| `[1] three`, `[2] two`, `[3] one` | options | `[1] remove it` and similar | `docs/working/research-2026-12-23-auto-approve-widening.md:273-275` | Consistent |

### Findings

#### 1. The owner question joins two decisions that the doc itself separates

**Severity:** Inconsistent
**Location:** `docs/working/research-2026-12-29-fact-check-replicates-yield.md:484` (with :496)
**Move:** 3, consumer contract
**Confidence:** Medium
**Legibility-target:** for-author

**Evidence:**
- doc:484: "How many runs should such a pass make? The answer covers every pass that makes three runs today, the middle passes of a loop included."
- doc:496: "One run there and three in the last pass would have saved about 3M tokens."
- `guides/owner-questions.md:49`: "**One judgment per entry.** If an entry's options split along two independent axes, it is two entries"

The number of runs in the last pass and in a middle pass can be chosen separately. Item 3 prices that mixed choice, but it sits outside the quoted question. An owner deciding from the question alone cannot pick it or learn that it exists. A plain `[1]` would also settle the middle passes, which the September decision did not cover: Q-087 and row 63 set three runs for the *final* pass only.

**Recommendation:** Limit the question to the last pass, or keep its scope and add one sentence: "One run in middle passes and three in the last would save about 3M; what it would miss was not measured, so it is not offered here."

#### 2. None of the three agreement rates is the one the project defines for this trigger

**Severity:** Minor
**Location:** `docs/working/research-2026-12-29-fact-check-replicates-yield.md:46-52` (also :64, :146)
**Move:** 2 and 3
**Confidence:** High on the definition; Medium that it matters, because the conclusion holds

Precedent: agreement rate = clusters where all reporting runs agreed ÷ total clusters, used in `skills/code-review/SKILL.md:723-726`

**Evidence:**
- `SKILL.md:724-726`: "total clusters, clusters where all reporting replicates agreed, clusters where verdicts disagreed (list them with their per-replicate verdicts), and the resulting agreement rate."
- doc:50: "claims one run judged are left out"
- doc:51: "A skipped claim is a disagreement"
- doc:146: "Most of them count a claim that one run judged as agreed."

The skill states the 90% test directly after that definition, and row 63 applies the same test to the last pass. Under the skill's wording, a claim that one run judged counts as agreed. The doc notices this at :146 but gives no figure for it. Its printed numbers supply one:
- Last pass, untouched code: (132 + 18) of 172 = 87%.
- All claims: (1,898 + 157) of 2,418 = 85%.

Both are under 90%, so "not met" stands. But a reader who compares the doc with a report's `## Verdict stability` section will not find a matching rate, and "all three ways" at :64 leaves out the project's own way.

**Recommendation:** Add a fourth row, or one sentence under the table: "Counted as the reports count it, with a claim that one run judged taken as agreed: 85% and 87%."

#### 3. The accepted price and the measured price are in different units, with no warning

**Severity:** Minor
**Location:** `docs/working/research-2026-12-29-fact-check-replicates-yield.md:478` (with :125 and :480-488)
**Move:** 7, asymmetry
**Confidence:** Medium
**Legibility-target:** for-author

**Evidence:**
- doc:478: "they accepted about 300,000 more tokens a loop for three runs in Q-087"
- doc:125: "`scripts/loop-spend.py` puts those 24 agents at 11.52M weighted tokens, 0.39M to 0.67M each."
- `scripts/loop-spend.py:21`: "spent 7.70M weighted (24.00M raw), 17 agents"

Q-087's figure does not say which scale it uses. The doc's figures are weighted. By the doc's own 0.48M a run, the two extra runs cost about 0.96M weighted a pass, or about 1.1M a build over the seven builds. Read side by side, that looks like more than three times what the owner accepted, and nothing says whether the two can be compared. The quoted question omits the September price, so an owner reading only the question cannot see that the cost may have grown. That bears on a question about cost.

**Recommendation:** In the question, give the September estimate beside today's cost per pass, and say the scales may differ. If they cannot be compared, say so at :478.

#### 4. The draft question has no `Read:` line

**Severity:** Minor
**Location:** `docs/working/research-2026-12-29-fact-check-replicates-yield.md:480-494`
**Move:** 1, baseline
**Confidence:** High
**Legibility-target:** for-author

Precedent: `- **Read:** <links>` used in `guides/owner-questions.md:18` and `docs/working/research-2026-12-23-auto-approve-widening.md:277,305`

**Evidence:**
- doc:494, the only field line after the table: "> - **Interim:** three runs stay until you answer."
- sibling :277: "> - **Read:** `docs/working/research-2026-12-23-auto-approve-widening.md`, sections 2 and 3."

The brief leaves the ID, route and date to the cycle, but not this line. Once the question is pasted into `questions.md`, it names no source for its 29, 11 and 86% figures. The siblings also carry `If the answer differs:`. Here that would name what an answer of [2] or [3] changes: the code-review skill and row 63.

**Recommendation:** Add `- **Read:**` with this doc's path and "Findings" and "Verdict" as the sections, and one `If the answer differs` line.

#### 5. No `Files read` section, so the doc's freshness cannot be checked the usual way

**Severity:** Informational
**Location:** `docs/working/research-2026-12-29-fact-check-replicates-yield.md:158-168`
**Move:** 1, baseline
**Confidence:** High on the fact; Low that it needs a change
**Legibility-target:** for-author

Precedent: `## Files read` opened by `Last verified:` used in `docs/working/research-2026-12-29-spend-figures-one-meaning.md` and required by `workflows/research-plan-implement.md:152`

**Evidence:** doc:3: "Counted on 2026-12-29 at commit 5f88b7d8 (`main`)." No `Files read` or `Last verified` line appears in the doc.

The brief does not ask for the section, three other docs from the same two days lack it, and the pinned commit does most of its job. No gate I read requires it.

**Recommendation:** Optional. If added, list `docs/reviews/`, `docs/decisions/log.md`, `docs/constraints.md` and `skills/code-review/SKILL.md`.

### The brief's ten criteria

| # | Met as worded? |
|---|---|
| 1 | Yes in form; the fact-check corrects the counts |
| 2 | Yes; Finding 2 adds the project's own way of counting |
| 3 | Yes: figure, claim count, spread, and one sentence at :64 |
| 4 | Yes: reds and ambers apart, averaged over every choice of runs, with all 11 single-run reds listed by file |
| 5 | Yes: "The records do not say", with a proxy labelled as one |
| 6 | Yes: script printed, five reports named, changes listed. The 24 sampled rows are not named (already in the fact-check) |
| 7 | Yes in content: verdict, savings marked as estimates, the S7 statement and its limits. It runs to several paragraphs and a table where the brief says one paragraph; the bold lead gives the answer alone, so I raise no finding |
| 8 | Yes for the diff: it changes nothing outside this doc and the review records, and the recommendation is a question |
| 9 | In progress: this pass is part of it |
| 10 | Yes: opens with "Short answer", ends with "For the dev cycle" |

The brief's closing instruction, to change its status line from open to done, is not in the branch yet. It is due in the merging change.

### What Looks Good

- "Run", "full", "part", "untouched", "last pass", "reported" and "missed" are each defined where first needed. "Critic", the script's word, is tied to "other reviewers" at :10.
- The left-out counts add up: 29 + 27 + 10 + 3 + 1 + 1 = 71 reds, and 721 + 568 + 481 + 221 = 1,991 ambers.
- The prose and tables agree with the printed output wherever I compared them. The rounded ranges in the question (2 to 4, 5 to 9) match the Verdict table (2.3 to 3.7, 5.3 to 8.7).
- The question explains red findings, weighted tokens and S7 in place, and its table has the four standard columns.
- Text-only changes are excluded at :3 and again in the question, in line with row 100.

### Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---|---|---|---|
| 1 | The owner question joins last-pass and middle-pass decisions | Inconsistent | doc:484, 496 | Medium |
| 2 | The project's own agreement rate is not among the three given | Minor | doc:46-52, 64 | High / Medium |
| 3 | Accepted and measured prices are on unreconciled scales | Minor | doc:478, 125 | Medium |
| 4 | The draft question has no `Read:` line | Minor | doc:480-494 | High |
| 5 | No `Files read` section | Informational | doc:158-168 | High / Low |

### Overall Assessment

The doc follows the repo's conventions closely, and nothing here breaks a consumer: the parsed line is well formed and the cycle's section is where it should be. Three of the four findings above Informational concern the owner question, the one part that will be read without the rest of the doc. All can be fixed in place with a few sentences, and none changes the recommendation to keep three runs or the "not met" answer on row 63.

## Goal-Alignment Note
- Success criterion (restated verbatim): A markdown consistency review, structured per the api-consistency-reviewer skill, that a reader can act on.
- Answered: the ten criteria, the owner-question conventions, sibling-doc conventions, use of terms, agreement with log rows 63 and 100 and the code-review skill, and figures across prose, tables and printed output. Five findings: one Inconsistent, three Minor, one Informational.
- Out of scope: rerunning the script, re-verifying the fact-check's findings, and the review records under `docs/reviews/`. No repo file was changed and no scratch file was made.
- Escalate: Finding 1 needs a choice by the author or the cycle: limit the question to the last pass, or keep its scope and name the mixed option. The brief's status line still has to change from open to done in the merging change.
