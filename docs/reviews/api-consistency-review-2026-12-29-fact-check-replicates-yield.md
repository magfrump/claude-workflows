# API Consistency Review — research/fact-check-replicates-yield (pass 3)

Commit: 752f7855

**Scope:** `git diff main...HEAD -- docs/working/`: one new file, `docs/working/research-2026-12-29-fact-check-replicates-yield.md` ("the doc")
**Date:** 2026-12-29
**Based on:** the fact-check results in the brief (19 claims), which are not repeated here. I also extracted the printed script and ran it at 5f88b7d8. Its output matches the printed output exactly, apart from the 29 red rows the doc says it omits. It took about 8 seconds.

### Baseline Conventions

- **Owner questions** (`/home/node/.claude/guides/owner-questions.md`): a four-column options table, one judgment per entry, and `Read`, `Interim` and `If the answer differs` lines. Closest siblings are Q-568 and Q-570 in `docs/working/questions.md`, and Q-087 in `docs/working/questions-archive.md:2052-2069`.
- **References in owner text** (global instructions, "Gloss every reference"): a numbered label is explained and also names the doc that defines it. A Q-ID needs only the explanation.
- **Agreement rate** (`skills/code-review/SKILL.md:723-728`): clusters where all reporting runs agreed, over total clusters.
- **Research docs**: a line starting `Failure-pattern grep:` with a value, read by `scripts/build-loop.sh:1847`.

### Name-Pattern Audit

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| "run" (one fact-check agent) | term | "replicate", "fact-check run" | `skills/code-review/SKILL.md`; log rows 63, 100 | Consistent; defined at doc:3 |
| "last pass", "middle pass" | term | "final confirming pass", "confirming pass" | log row 63; `workflows/review-fix-loop.md:63,81` | Consistent; the question says it covers both |
| Rates a, b, c, d | metric | "agreement rate" | `skills/code-review/SKILL.md:723-728` | Consistent; d is the skill's own rate and is labelled so |
| "untouched", "touched", "unknown" | category | "untouched code", "code no fix touched" | log row 63 | Consistent; defined at doc:57 |
| "full", "part" report | category | none | none — searched `skills/code-review/`, `workflows/` | New; defined at doc:26-32 |
| `Failure-pattern grep: FP-083, FP-088` | parsed line | same line in siblings | `docs/working/research-2026-12-2*.md` | Consistent. Most siblings start it with `- `; `test/scripts/build-loop-check.bats:1224` shows the bare form passes |
| `[1] three`, `[2] two`, `[3] one` | options | `[1] go`, `[2] drop` | `docs/working/questions.md` | Consistent |

### Acceptance criteria

| # | Met? | Note |
|---|---|---|
| 1–5 | Yes | Doc:17-34, 36-53, 55-65, 67-114, 116-120 |
| 6 | In substance | The script uses more git commands than the wording allows: Finding 3 |
| 7 | Yes | The verdict is the paragraph at doc:124. The token estimates and the S7 answer follow it |
| 8 | Yes | The recommendation is a draft question in the closing section |
| 9 | Not judged | It concerns the review loop, not the doc |
| 10 | Yes | One paragraph of source and definition comes before "Short answer" |

The brief's status line is still `open`. The rubric already records that as C7, for the closing commit.

### Findings

#### 1. "Row 63" is used throughout, but the doc never names the file that holds it

**Severity:** Minor
**Location:** `docs/working/research-2026-12-29-fact-check-replicates-yield.md:12` (also :55, :65, :480, :500)
**Move:** 3, consumer contract
**Confidence:** High on the omission; Medium on its effect
**Legibility-target:** for-author

**Evidence:**
- doc:12: "**The reopening condition of decision-log row 63 is not met.** It asks for 90% agreement between the runs on code that no fix touched."
- doc:500: "**If the answer differs:** the code-review skill and decision-log row 63 (three runs on the last pass) change."
- Global instructions: "A numbered label also links the doc that defines it, wherever the label appears"

The path `docs/decisions/log.md` appears nowhere in the doc. What row 63 decided, three runs on the last pass, is first stated at line 500, although the short answer relies on it at line 12. The same question handles S7 correctly at :497, with "(S7 in `docs/constraints.md`)". An owner who reads only the question gets the meaning of row 63 but not where to find it.

**Recommendation:** At :12 write "decision-log row 63 (three runs on a loop's last pass, `docs/decisions/log.md`)". Add the path at :500 too.

#### 2. The "If the answer differs" line is enough by convention (the escalated point)

**Severity:** Informational
**Location:** `docs/working/research-2026-12-29-fact-check-replicates-yield.md:500`
**Move:** 3, consumer contract
**Confidence:** High
**Legibility-target:** for-orchestrator-synthesis

**Evidence:**
- Guide, :27: "**If the answer differs:** <what gets redone>"
- Q-087, `docs/working/questions-archive.md:2069`: "one-line change in `skills/code-review/SKILL.md` Stage 1 replication paragraph plus a decision-log row."

Q-087 is the entry this question would reopen. Its line also named only the skill and a log row, not the test and not decision 031 as something to edit. The grammar asks for what gets redone, not a full file list, and the owner's choice does not depend on the test. The agent who carries out a cut would also need these:
- `test/skills/code-review-factcheck-replication.bats`, which pins three runs.
- `workflows/pr-prep.md` step 3a, which quotes row 63. The same test checks the quote against the log, so rewording those words in the row breaks it.

Decision 031 is already amended through row 63 and needs no separate mention.

**Recommendation:** None required. If the line is edited for Finding 1, adding "and the test that pins the number" costs little.

#### 3. The script reads more of git than criterion 6 literally allows

**Severity:** Informational
**Location:** `docs/working/research-2026-12-29-fact-check-replicates-yield.md:173` (with :217, :259-261, :270)
**Move:** 3, consumer contract
**Confidence:** High
**Legibility-target:** for-author

**Evidence:**
- Brief, criterion 6: "python3 standard library, reading committed files and `git show` output only"
- doc:173: "It reads git only."
- doc:270, excerpt from inside `state()`: `git('blame', '--no-textconv', '-s', '-l', r['first'] + '..' + k, '--', q, ok=True)`

The script also calls `git log`, `rev-list`, `ls-tree` and `blame`. Criteria 1 and 3 need these: every version from history, and whether a fix touched a line. All of them read committed data only, so the intent holds. The doc does not say that it departs from the wording.

**Recommendation:** Optional. Extend :173: "It reads git only (`log`, `show`, `blame`, `rev-list`, `ls-tree`; criterion 3 needs more than `git show`)."

### What Looks Good

- Figures agree across the short answer, tables, verdict, owner question and printed output. The left-out counts add up: 71 − 42 = 29 reds and 1,991 − 1,266 = 725 ambers. The token figures follow from 11.52M over 24 runs.
- "Not met" is tested under all four ways of counting, including the skill's own. That agrees with row 63's "≥90% over ≥20 claims".
- The text-only exception at doc:3 and :483 agrees with row 100.
- The question has the four-column table and the `Read`, `Interim` and `If the answer differs` lines. It names the mixed choice and says why it is not offered. `Read` after the table matches Q-568.

### Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | Row 63 is never linked to its file and is explained late | Minor | doc:12, :500 | High / Medium |
| 2 | "If the answer differs" is enough by convention | Informational | doc:500 | High |
| 3 | The script uses more git commands than criterion 6 names | Informational | doc:173 | High |

### Overall Assessment

The doc is consistent with the project's conventions, and nothing here blocks the merge. No finding is Breaking or Inconsistent. Finding 1 is a one-line fix. The parsed line passes its gate, and the terms and rates match row 63, row 100 and the code-review skill. The owner question has the parts the guide asks for once the cycle adds the ID, route and date.

## Goal-Alignment Note
- Success criterion (restated verbatim): A markdown consistency review, structured per the api-consistency-reviewer skill, that a reader can act on.
- Answered: whether the ten criteria are met as worded (9 not judged); owner-question conventions, the escalated line included; consistency of terms with rows 63 and 100 and the skill; agreement of figures between prose, tables, script and output; whether internal references are explained.
- Out of scope: the accuracy of single claims (the fact-check's job), criterion 9, whether three runs is the right choice, and this review's own records.
- Escalate: nothing.
