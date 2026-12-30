# API Consistency Review: research/fact-check-replicates-yield, pass 1

Commit: bfcc9d97

**Scope:** `git diff main...HEAD`, one new file: `docs/working/research-2026-12-29-fact-check-replicates-yield.md` (485 lines, "the doc" below)
**Date:** 2026-12-29
**Based on:** the fact-check summary in the review brief (29 claims). I did not re-run the script; its findings are not repeated here.

**Result:** 0 Breaking, 2 Inconsistent, 4 Minor, 2 Informational. The two Inconsistent findings are both in the owner question (doc:477-483). No finding changes a count or the recommendation.

### Baseline Conventions

- **Owner questions** (`/home/node/.claude/guides/owner-questions.md:20-35`): a one-line question and a four-column options table (`Option | What it means | Cost to you | If it's wrong`). One judgment per entry, and "everything needed to act on it must already be in the entry". All three option tables now in `docs/working/questions.md` (lines 59, 89, 117) use the four columns.
- **How many fact-check runs a pass makes** (`skills/code-review/SKILL.md:524-536`, `workflows/review-fix-loop.md:81`, decision-log rows 63 and 100): three on a full-size confirming pass; one on a `--loop-pass` pass; one on every pass of a text-only change, where every pass is a confirming pass.
- **Research docs:** RPI step 2 asks for a four-line header and a `## Files read` section. Siblings vary. Of the nine docs dated 12-28 and 12-29, three lack the header (this one, `text-only-review`, `no-early-exit-pipes-in-tests`) and four lack `Files read`.
- **`Failure-pattern grep:` line:** `scripts/build-loop.sh:1815` (`fp_has`) accepts it at the start of a line, with or without a bullet, followed by a value.

### Name-Pattern Audit

The doc adds no API names. These are its new terms and labels.

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| "run" | term | "replicate", "fact-check run" | `skills/code-review/SKILL.md:20,538`; `docs/decisions/log.md` row 90 | Consistent, defined at doc:3 |
| "confirming review pass" | term | "final confirming pass", "confirming pass" | log row 63; `workflows/review-fix-loop.md:63,81` | Inconsistent: text-only passes make one run (finding 1) |
| "last pass" | term | "final pass" | log row 63 | Narrower than row 63's term, but defined at doc:56 |
| "untouched" | term | "untouched code" | log row 63 | Consistent, defined at doc:56 |
| "full report", "part report" | term | none | none: searched `skills/code-review/SKILL.md` and `docs/working/research-2026-12-2*` | New, defined at doc:26-27 and doc:32 |
| "other reviewer" / "critic" | term | "critic" | `skills/code-review/SKILL.md` | Two words for one thing (finding 5) |
| owner-question options table | format | four-column table | `guides/owner-questions.md:20-23` | Inconsistent (finding 2) |
| `Failure-pattern grep: FP-083, FP-088` | parsed line | the same line in siblings | `scripts/build-loop.sh:1815` | Consistent; both IDs exist (`docs/failure-patterns.md:226,231`) and match the glosses |

### Findings

#### 1. The owner question says every confirming pass makes three runs; text-only changes make one

**Severity:** Inconsistent
**Location:** `docs/working/research-2026-12-29-fact-check-replicates-yield.md:477` (also :3 and :485)
**Move:** 3, consumer contract
**Confidence:** High
**Legibility-target:** for-author

**Evidence:**
- doc:477: "A confirming review pass runs the fact-check three times on the same text and keeps the most severe verdict."
- `workflows/review-fix-loop.md:81`, on text-only branches: "Every pass is a confirming pass: run it without `--loop-pass`, and with `--no-gate`, so that it does not stop to ask. It makes one fact-check run."
- doc:485: "a loop's second pass now also makes three runs, though a third pass usually follows it. In the seven builds, three of the eight three-run passes were such middle passes."

Precedent: "Narrows … row 63 (three fact-check runs on the final pass)" used in `docs/decisions/log.md` row 100

The owner decided row 100 on 2026-12-28, so the question describes their own rule wrongly. The scope of an answer is also unclear. The 9% and 18% savings cover all eight three-run passes, three of them middle passes. The question does not say so, and doc:485 offers the middle passes as a separate change. An owner who answers "[2] two" cannot tell whether that covers middle passes, or only the final pass they approved in Q-087.

**Recommendation:** In doc:3 and doc:477, say "a confirming pass on a change that is not text-only". In the question, add that the options cover every such pass, middle ones included, and that the savings are counted that way.

#### 2. The options table has two of the four required columns

**Severity:** Inconsistent
**Location:** `docs/working/research-2026-12-29-fact-check-replicates-yield.md:479-483`
**Move:** 2, naming and format against the grain
**Confidence:** High
**Legibility-target:** for-author

**Evidence:**
- doc:479: "> | Option | What it means |"
- doc:481: "> | **[1] three** (recommended) | No change. |"
- `guides/owner-questions.md:30-33`: "**The options table is the format, not a suggestion** … the four columns force the two things an ask usually omits — *what it costs them* and *what they eat if they pick wrong*."

Precedent: `| Option | What it means | Cost to you | If it's wrong |` used in `docs/working/questions.md:59,89,117`

The consequence of [2] and [3] sits inside "What it means". Option [1] gives no cost, although staying at three is what costs the tokens. The cycle would have to write the missing cells itself. The quote also has no interim line saying that three runs continue until the owner answers.

**Recommendation:** Use the four columns. For [1], the cost is the 3.8M to 7.7M tokens a day like that one not saved. Add one interim line. The ID, route and date can stay with the cycle.

#### 3. Terms in the owner question are not explained inside it

**Severity:** Minor
**Location:** `docs/working/research-2026-12-29-fact-check-replicates-yield.md:477`
**Move:** 3, consumer contract
**Confidence:** Medium
**Legibility-target:** for-author

**Evidence:**
- doc:477: "That was 11.5M of the 43.8M weighted tokens of the seven builds of 2026-12-29. A count over the builds merged since 2026-12-02 found 29 red findings from such passes"
- Existing entry, `docs/working/questions.md:85`: "(figures for comparing builds, not your plan's usage)"

The doc explains "red" at line 9, but the quoted block will be copied without that line. "Weighted tokens" is explained nowhere in the doc, while recent entries explain it each time. The Q-087 background sits at doc:475, outside the quote, so the owner would not see that this reopens their own decision.

**Recommendation:** Inside the quote, add "red (must fix before merge)", the usual note on weighted tokens, and one clause saying they chose three runs in Q-087.

#### 4. "Of the 29" drops the limit on what was counted

**Severity:** Minor
**Location:** `docs/working/research-2026-12-29-fact-check-replicates-yield.md:477,482-483`
**Move:** 7, asymmetry
**Confidence:** Medium
**Legibility-target:** for-author

**Evidence:**
- doc:482: "About one red in eight would have been missed (2 to 4 of the 29)."
- doc:15: "This count cannot show a defect that all three runs missed."
- doc:79: "so "named it too" does not prove that they would have found it alone."

This adds to the fact-check's note on doc:477. The ranges "2 to 4" and "5 to 9" appear without the reason they are ranges, which is whether another reviewer would have caught the finding. The "one in eight" and "three in ten" beside them match only the top of each range. The limit at doc:15 is missing too. Brief criterion 7 asks for that limit in the verdict, where it is present (doc:137), but the owner will read only the question.

**Recommendation:** Add one sentence to the quote: the low figure assumes the other reviewers would have caught the ones they also named, and a fault all three runs missed is not counted.

#### 5. "Critic" and "other reviewer" name the same thing

**Severity:** Minor
**Location:** `docs/working/research-2026-12-29-fact-check-replicates-yield.md:34,138`, against :10, :73-79, :99
**Move:** 2, naming
**Confidence:** High
**Legibility-target:** for-author

**Evidence:**
- doc:34: "Claims that a critic submitted and one agent checked have no verdict line"
- doc:138: "whether a later pass, a critic or a test would have caught what one run missed;"
- doc:73: "| Red, no other reviewer named it | 15 |"
- doc:457 (printed output): "  no critic  15 rows: 1 run 7, 2 runs 2, 3 runs 6"

Precedent: "critic" used in `skills/code-review/SKILL.md`

"Critic" is never defined in the doc. A reader matching the table to the printed output must guess that "no critic" is the "no other reviewer" row.

**Recommendation:** Define it once, for example at doc:10: "other reviewers (the security, API-consistency and other critics; "critic" in the script's output)". Then use "other reviewer" at lines 34 and 138.

#### 6. The printed output says "rows" where the table says "claims"

**Severity:** Minor
**Location:** `docs/working/research-2026-12-29-fact-check-replicates-yield.md:377,448-452`, against :86-93
**Move:** 7, asymmetry
**Confidence:** High
**Legibility-target:** for-author

**Evidence:**
- doc:86: "By claim instead of by row, with no matching involved"
- doc:88: "| Merged verdict | Claims | One run | Two | Three |"
- doc:448: "CLAIM-LEVEL merged incorrect        157 rows: 1 run 37, 2 runs 39, 3 runs 81"

Precedent: "row" for a line of the rubric's findings table, used in the doc itself at :70, :81-86

The doc separates claims from rows on purpose. The shared `miss()` function prints "rows" for both, so the output contradicts that distinction. The numbers agree.

**Recommendation:** Pass the unit to `miss()`, or add a note above the output that "rows" on the `CLAIM-LEVEL` lines means claims.

#### 7. No four-line header and no `Files read` section

**Severity:** Informational
**Location:** `docs/working/research-2026-12-29-fact-check-replicates-yield.md:1-5`
**Move:** 1, baseline
**Confidence:** High
**Legibility-target:** for-orchestrator-synthesis

**Evidence:**
- doc:3: "Research doc for the brief `docs/working/briefs/2026-12-29-fact-check-replicates-yield.md`. Counted on 2026-12-29 at commit 5f88b7d8 (`main`)."
- `workflows/research-plan-implement.md`, step 2: "The doc must begin with the standard four-line header described below"

I would not ask for a change. The brief's criterion 10 sets its own opening and ending, two other recent docs omit the header, and no gate checks it. The pinned commit does the job of `Files read`.

**Recommendation:** None needed.

#### 8. The brief's status line is still open

**Severity:** Informational
**Location:** `docs/working/briefs/2026-12-29-fact-check-replicates-yield.md:1`
**Move:** 3, consumer contract
**Confidence:** High
**Legibility-target:** for-orchestrator-synthesis

**Evidence:**
- brief:1: "Status: open"
- brief:28: "In the change that merges this work, change this brief's status line from open to done."

This is not a fault yet. Sibling builds make this change in their closing commit (for example 27a8201f and af11a2e1).

**Recommendation:** Change it to done in the commit that closes this review.

### The brief's ten criteria

| # | Met as worded? |
|---|---|
| 1 | Yes. Reports, passes, claims and exclusions are given (doc:21-34). The 228 and 78 at doc:33 need the fact-check's correction. |
| 2 | Yes. Three ways of counting (doc:40-52). |
| 3 | Yes. Figure, spread and a one-sentence answer (doc:58-64). |
| 4 | Yes. Reds and ambers apart, and all 11 single-run reds listed with file and fault (doc:70-111). |
| 5 | Yes. It says the records do not show it (doc:117). |
| 6 | Yes for the script, the five hand-checked reports and what the check changed (doc:143-156). |
| 7 | Yes in content. The "one paragraph" is a paragraph, a table and a list (doc:121-139), which reads better. |
| 8 | Partly. The question text is there and nothing else was edited, but it does not fit the question format (findings 1 and 2). |
| 9 | In progress: this review. |
| 10 | Yes. It opens with "Short answer" and ends with "For the dev cycle". |

### What Looks Good

- "Run", "untouched", "code", "last pass", "full", "part" and "reported" are each defined where first needed.
- The table totals I added up agree: 150 reports, 2,418 claims, 71 reds, 1,991 ambers. So do the savings arithmetic and the tables against the printed output.
- Row 63's condition is quoted correctly (90%, at least 20 claims, untouched code) and answered directly.
- The `Failure-pattern grep:` line will pass the build-loop gate.
- S7, Q-087, row 63 and both FP numbers are explained in plain words where they appear.

### Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---|---|---|---|
| 1 | Question says every confirming pass makes three runs; scope of the options unclear | Inconsistent | doc:477 (also :3, :485) | High |
| 2 | Options table lacks "Cost to you" and "If it's wrong" | Inconsistent | doc:479-483 | High |
| 3 | Terms not explained inside the question | Minor | doc:477 | Medium |
| 4 | Ranges and limits not explained inside the question | Minor | doc:477, 482-483 | Medium |
| 5 | "Critic" and "other reviewer" both used | Minor | doc:34, 138 | High |
| 6 | Output prints "rows" for claims | Minor | doc:377, 448-452 | High |
| 7 | No four-line header or `Files read` | Informational | doc:1-5 | High |
| 8 | Brief status still open | Informational | brief:1 | High |

### Overall Assessment

The doc is consistent with itself and with row 63, and the dev cycle can record "checked, not fired" from it as it stands. The weak part is the owner question. It misstates the current rule for text-only changes, leaves the scope of each option open, and uses half of the required table. One edit to doc:477-483 fixes findings 1 to 4, apart from the matching wording at doc:3. The rest are small wording fixes in place.

## Goal-Alignment Note
- Success criterion (restated verbatim): A markdown consistency review, structured per the api-consistency-reviewer skill, that a reader can act on.
- Answered: the brief's ten criteria, the owner-question format, sibling research-doc conventions, term use against row 63 and the code-review skill, agreement of figures and labels, and whether internal references are explained.
- Out of scope: re-running the counting script, re-checking the fact-check's verdicts, and whether three runs is the right decision.
- Escalate: nothing needs the owner now. Fix findings 1 and 2 before the dev cycle files the question, because an answer to the current text would not say which passes it covers.
