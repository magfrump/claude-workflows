Commit: 74eac093

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-23-dd-trim-display-template (feat/dd-trim-display-template)
**Scope:** `git diff main...HEAD` at 74eac093: workflow step 4, pattern doc, research doc, self-eval, eval-criteria.md, commit messages, the six runs
**Checked:** 2026-12-24
**Total claims checked:** 28
**Summary:** 22 verified, 5 mostly accurate, 1 stale, 0 incorrect, 0 unverifiable

All six non-Verified claims are wording-level. None changes the measurement's outcome or the rule applied. Nothing matches a logged hallucination pattern, and none of the findings is a fabrication, so nothing needs adding to that log.

Shorthand:
- `RD` = `docs/working/research-2026-12-23-dd-trim-display-template.md`
- `WF` = `workflows/divergent-design.md`
- `SCR` = `/tmp/claude-1000/s/408617057420/scratchpad/2026-12-23-dd-trim-display-template`

---

## Claim 1: "the owner answered Q-525 with [1], measure first; the new text did no worse, so the wording stays; the confirming review is next"

**Location:** `docs/working/research-2026-12-23-dd-trim-display-template.md:6`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the "confirming review is next" clause of the Task status line; does not dispute `in-review` or the Q-525 part.
**Legibility-target:** for-author

The confirming review has already run, at 768c3193, and this same doc says so:
- `RD:181`: "The confirming review then changed five phrases of step 4"
- `RD:177`: "The word is back since the confirming review"
- `docs/reviews/code-review-rubric-2026-12-23-dd-trim-display-template.md`: "Iteration 2 of 3 (full branch, at 768c3193) ... so iteration 3 follows"

"the wording stays" is also loose now, because five phrases changed afterwards (`RD:181`).

**Smallest correction:** replace "the confirming review is next" with "the confirming review is done and its findings fixed; the last review pass is next".

**Evidence:** `docs/working/research-2026-12-23-dd-trim-display-template.md:6`, `:177`, `:181`

---

## Claim 2: Old reports show the grid, one card and the recommendation line, and "the falsifiable hypotheses of the other survivors appear nowhere in the three reports"

**Location:** `docs/working/research-2026-12-23-dd-trim-display-template.md:13`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the dd1-dd3 reports at 716971cc, searched for hypothesis, counter-evidence and "if chosen"; does not cover old-text run 1 of the six, which does print them.
**Legibility-target:** for-orchestrator-synthesis

Each report has exactly one hypothesis, in the recommended card (paraphrased — no quote available because the claim is about absence of matches).

**Evidence:** `SCR/p3-fc1/old/tc-dd{1,2,3}-*.report.md`

---

## Claim 3: "step 4 spends about 80 lines on how a decision must look"

**Location:** `docs/working/research-2026-12-23-dd-trim-display-template.md:4`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the old presentation section only; does not count look-related text in Paths A-C.
**Legibility-target:** for-orchestrator-synthesis

At 716971cc the section runs from `#### Decision presentation` (:241) to `#### Decision` (:317), about 76 lines.

**Evidence:** `workflows/divergent-design.md:241-317` (at 716971cc)

---

## Claim 4: "Close" is "defined once, under step 4's Decision", as clearly better on at most one axis, always on Paths B and C; nothing links to the old anchor

**Location:** `docs/working/research-2026-12-23-dd-trim-display-template.md:85`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement of `RD:85` with `WF:305` and the uses at `WF:215`, `:250`, `:377`; does not establish that "clearly better" is applied consistently by a model.
**Legibility-target:** for-orchestrator-synthesis

`WF:305` is the only definition and the other uses point to it. `git grep 'per-criterion-scorecard'` returns nothing.

**Evidence:** `workflows/divergent-design.md:215`, `:250`, `:305`, `:377`

---

## Claim 5: Search for text that names the removed parts (command and per-directory results)

**Location:** `docs/working/research-2026-12-23-dd-trim-display-template.md:89-95`
**Type:** Reference / Staleness
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the listed terms plus "glyph" in live directories; does not cover paraphrased references that use none of those words.
**Legibility-target:** for-orchestrator-synthesis

- I re-ran the command. `skills/`, `guides/`, `hooks/`, `scripts/` and `global-instructions/` have no hits.
- The remaining live hits are the general "scorecard row" at `patterns/requesting-user-input.md:84` and "recommendation banner" in the eval files, both as described. No dangling reference found.
- `property-tests.json` holds the three properties and does not mention divergent design.

**Evidence:** `patterns/requesting-user-input.md:84`, `test/skills/divergent-design/expected-verdicts.bash:12`, `docs/human-author/property-tests.json:4-37`

---

## Claim 6: Dispatch 1 setup: $1.58 against $1.47, model, CLI 2.1.347 and 2.1.358, old text f9aeebed, "Two things differ besides the workflow"

**Location:** `docs/working/research-2026-12-23-dd-trim-display-template.md:125`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers cost, model, version, error flags, the dd1 and dd2 stamps and the f9aeebed→716971cc text diff; does not cover unrecorded environment differences.
**Legibility-target:** for-orchestrator-synthesis

- Transcript totals are 1.4698 and 1.5808 USD, with `is_error` false in all ten.
- The dd1 and dd2 stamps differ only in the harness line.
- The f9aeebed→716971cc diff touches only the step-1 search and the round claim. The old transcripts contain the f9aeebed wording.

**Evidence:** `SCR/p3-fc1/old/`, `SCR/p3-fc1/d1/`

---

## Claim 7: Dispatch 1 comparison table and the "gains", "loses" and "neither shows" bullets

**Location:** `docs/working/research-2026-12-23-dd-trim-display-template.md:127-141`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every table cell and bullet against the reports at 80358531 and 716971cc; does not judge decision quality.
**Legibility-target:** for-orchestrator-synthesis

- Survivor counts, confidences, paths, pruning reasons and runner-up lines all match.
- dd2's [7] and [6] name a move without a change, and its [4] and [6] have no window, as stated.
- dd1's four-option effort and downside appear only in the questions entry.

**Evidence:** `SCR/p3-fc1/d1/tc-dd{1,2,3}-*.report.md`, `SCR/p3-fc1/old/tc-dd{1,2,3}-*.report.md`

---

## Claim 8: Step-trail instructions "did not change (only wording around them did)"

**Location:** `docs/working/research-2026-12-23-dd-trim-display-template.md:143`, `:174`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the console-line instructions in steps 1-3; does not establish that the changed surrounding wording has no effect.
**Legibility-target:** for-orchestrator-synthesis

The diff changes only the intro, the "set step 4 compares" phrase and the closing sentence. The trail templates and "emit only" instructions are untouched.

**Evidence:** `workflows/divergent-design.md:36-50`, `:101-108`, `:181-187`

---

## Claim 9: "Written and committed before any of these runs, so the rule cannot follow the result."

**Location:** `docs/working/research-2026-12-23-dd-trim-display-template.md:153`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers commit order and later edits to the section; the main outcome, rule and which-report bullets are unchanged since 67c6e696, so the conclusion holds.
**Legibility-target:** for-author

The order is right. Commit 67c6e696 is at 13:10:47 -0800 and the first transcript event is at 21:10:52Z, which is 13:10:52 -0800. But one clause under this sentence was edited after the runs, in 9aa228a7:
- Committed before the runs: "from two scratch copies that differ only in `workflows/divergent-design.md`"
- Now, at `RD:155`: "from six scratch copies, three per text, that differ only in `workflows/divergent-design.md`"

The new text is factually right. The section just does not say that it was edited.

**Smallest correction:** append "(The number of scratch copies was corrected afterwards; the rule was not touched.)"

**Evidence:** `docs/working/research-2026-12-23-dd-trim-display-template.md:153-158`, `git diff 67c6e696 HEAD -- docs/working/research-2026-12-23-dd-trim-display-template.md`

---

## Claim 10: Six runs: date, CLI, model, no error, "$2.84 in total", scratch copies differ only in the workflow

**Location:** `docs/working/research-2026-12-23-dd-trim-display-template.md:155`, `:162`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the six transcripts and a diff of the copies (old 1 against old 2 and new 1, new 1 against new 3); "None was replaced" is supported only by the surviving logs.
**Legibility-target:** for-orchestrator-synthesis

The costs sum to 2.8419 USD. All six used claude-opus-5-5 and CLI 2.1.358 with `is_error` false. Workflow hashes match 716971cc (old) and 7f94ffec (new). Otherwise only generated output and `gen.log` differ.

**Evidence:** `SCR/m1-*/test/skills/divergent-design/output/tc-dd1-job-queue-no-new-infra.transcript.jsonl`

---

## Claim 11: Six-run table: block, step trail, hypotheses, pick and confidence

**Location:** `docs/working/research-2026-12-23-dd-trim-display-template.md:164-171`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every cell except the fixture check (Claim 12); does not judge hypothesis quality.
**Legibility-target:** for-orchestrator-synthesis

All cells match the reports. Only old 1 prints the other three hypotheses in its working doc; old 2 and old 3 have none outside the card. Old 3 has no trail.

**Evidence:** `SCR/m1-old-1/test/skills/divergent-design/output/tc-dd1-job-queue-no-new-infra.report.md:116-118`, and the same file in the other five copies

---

## Claim 12: Six-run table: fixture check (only old 3 fails)

**Location:** `docs/working/research-2026-12-23-dd-trim-display-template.md:166-171`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the dd1 check on the six saved reports; does not re-run the model.
**Legibility-target:** for-orchestrator-synthesis

Command `timeout 60 bats --filter tc-dd1 test/skills/divergent-design-eval.bats`, run in each `SCR/m1-*` directory from 2026-12-24T13:33:10-08:00. Exit 0 for five and exit 1 for old 3 ("does not match pattern ... step 1 +diverge").

**Evidence:** `SCR/p3-fc1/bats-six.log`

---

## Claim 13: Result bullets: three of three on each text; three of four with dispatch 1; block "follows the opening answer"; after the working doc in "two of the three old-text runs"; the quoted short hypothesis

**Location:** `docs/working/research-2026-12-23-dd-trim-display-template.md:173-177`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the counts, positions, quote and the "verbatim" history; new 2 has a comparison section between the opening answer and the block.
**Legibility-target:** for-orchestrator-synthesis

- The quote is exact in new 2 (options [12] and [11]). New 3's [2] also has no window.
- Old 2 and old 3 put the block after the working doc.
- The lists at 064f4614 and 7f94ffec had no "verbatim".

**Evidence:** `SCR/m1-new-{1,2,3}/`, `SCR/m1-old-{2,3}/` dd1 reports; `workflows/divergent-design.md:203`, `:249`

---

## Claim 14: "The committed dd1 report is the run labelled new 1 ... by the clock new 2 started first"; dd2 to dd5 are "on the same text"

**Location:** `docs/working/research-2026-12-23-dd-trim-display-template.md:179`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers file identity, start times and workflow hashes; the labels' timing is inferred from the copies existing at 13:10:48-49.
**Legibility-target:** for-orchestrator-synthesis

SHA-256 of the report, transcript and stamp equals `m1-new-1`. New 2 starts 21:10:52Z and new 1 starts 21:12:50Z. The workflow is unchanged between 7f94ffec and 768c3193.

**Evidence:** `test/skills/divergent-design/output/tc-dd1-job-queue-no-new-infra.report.md`

---

## Claim 15: "changed five phrases of step 4 ... and three places in the optional calibration section agree on which rating goes where"

**Location:** `docs/working/research-2026-12-23-dd-trim-display-template.md:181`
**Type:** Reference / Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the count, locations and mutual agreement of the edits in `git diff 768c3193..HEAD -- workflows`; "None says whether to show the block" is correct.
**Legibility-target:** for-author

The count of five is right: `WF:215`, `:218`, `:249`, `:305`, `:380`. Two details are off.

1. **Location.** Only `:215` and `:218` are in the calibration section. `:380` is an item in step 4's closing "Done when" checklist.
2. **Agreement is not complete.** They agree that only the risk rating goes into the matrix. But `:380` still says all three cells come from the sub-agents, while `:215` keeps the effort and coverage cells as DD's own values:
   - `WF:380`: "the step-4 tradeoff cells (effort/risk/coverage) were produced by `matrix-analysis` sub-agents ... with the risk rating put into the tradeoff matrix"
   - `WF:215`: "The effort and coverage cells keep their estimate and met/total count; their ratings stay in the working doc"

This is a leftover of rubric row A20, whose fix is otherwise correct.

**Smallest correction:**
- In the research doc: "two places in the optional calibration section and its checklist item".
- In `WF:380`: "the effort, risk and coverage ratings were produced by" in place of "the step-4 tradeoff cells (effort/risk/coverage) were produced by".

**Evidence:** `workflows/divergent-design.md:215`, `:218`, `:249`, `:305`, `:380`

---

## Claim 16: The decision block "is missing in one of four dd1 runs on the new text and none of three on the old text under the same CLI"

**Location:** `docs/working/research-2026-12-23-dd-trim-display-template.md:187`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers those seven runs, on the text of 7f94ffec; no run has used HEAD's text.
**Legibility-target:** for-orchestrator-synthesis

Dispatch 1's report has no block; the six later reports all have one.

**Evidence:** `SCR/p3-fc1/d1/tc-dd1-job-queue-no-new-infra.report.md`, `SCR/m1-*/`

---

## Claim 17: "dd1 has failed one of four runs on the trimmed text and one of three on the old under the same CLI version"; "all five pass"

**Location:** `docs/reviews/self-eval-divergent-design.md:17`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the failure counts, the five committed reports and the counts of 10 docs and 13 records; does not cover HEAD's edited wording, which is unmeasured.
**Legibility-target:** for-orchestrator-synthesis

Command `timeout 100 bats test/skills/divergent-design-eval.bats`, run in the worktree root at 2026-12-24T13:32:26-08:00, exit 0, 5 of 5 ok. The failures are dispatch 1 (new text) and old 3. File counts confirmed: 10 `dd-*.md` and 13 records.

**Evidence:** `SCR/p3-fc1/bats-head.log`, `SCR/p3-fc1/bats-six.log`

---

## Claim 18: No separate matrix-analysis report exists; dd-015 section 4.1 and two archived docs show the calibration used

**Location:** `docs/reviews/self-eval-divergent-design.md:63`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers existence and content of the three uses; does not establish that these are the only ones.
**Legibility-target:** for-orchestrator-synthesis

`docs/reviews/matrix-analysis*` has no match. dd-015:175-177 and the two archived docs record sub-agent scoring.

**Evidence:** `docs/working/dd-015-step4-isolation-mechanism.md:175-177`, `archive/docs/2026-08-06-dd-code-intent-claims.md:322`, `archive/docs/2026-09-18-dd-self-improvement-loop-future.md:297-300`

---

## Claim 19: "with a name there, the dd1 check passes a wrong pick and the dd3 check fails a right one"

**Location:** `test/skills/divergent-design/eval-criteria.md:46-48`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the two recommend patterns on synthetic recommendation lines; does not cover other text in a report that might match.
**Legibility-target:** for-author

Both effects are real, but they depend on the length of the picked option's name, because the patterns have a distance limit. From `test/skills/divergent-design/expected-verdicts.bash`:
- dd1: `recommend +\[?[0-9]+\]?[^.]{0,80}(postgres|...)`
- dd3: `recommend +\[?[0-9]+\]?[^.]{0,40}websockets?`

Results:

| Line | Result |
|---|---|
| dd1, `[6] Redis + Sidekiq · confidence 80% · runner-up [3] Postgres queue` | match, so a wrong pick passes |
| dd3, `[4] SSE · confidence 75% · runner-up [2] WebSockets` | match, so a right pick fails |
| dd3, `[5] SSE with polling fallback · confidence 75% · runner-up [2] WebSockets` | no match, so the right pick still passes |
| Both checks with an ID only | no match |

The third line resembles the dd3 picks seen so far, so the dd3 effect needs a shorter name.

Command `bash SCR/p3-fc1/chk.sh`, cwd `SCR/p3-fc1`, 2026-12-24T13:32:32-08:00, exit 0.

**Smallest correction:** "the dd1 check can pass a wrong pick and the dd3 check can fail a right one".

**Evidence:** `test/skills/divergent-design/eval-criteria.md:46-48`, `SCR/p3-fc1/chk.log`

---

## Claim 20: Paths A, B and C, the closing checklist, step 5 and the variants refer only to things that exist, and every field they read is on the list

**Location:** `workflows/divergent-design.md:243-305`, `:370-380`, `:398`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers references and field availability in step 4, step 5 and the variants; does not cover the already-logged unclear cases (rubric C5) or the calibration wording at `:380` (Claim 15).
**Legibility-target:** for-orchestrator-synthesis

- The Path B question comes from "what is being decided". Its description and preview use the downside, hypothesis and stress-test result.
- Path C's table uses approach, effort and downside. Step 5 uses the move name and what it changed. All are on the list at `:247-250`.

**Evidence:** `workflows/divergent-design.md:247-250`, `:288-301`, `:398`

---

## Claim 21: "defined under `#### Decision` below", "the option's step-1 ID", "Path B's question reuses both, and step 5's record reuses the moves", "the same order as the block"

**Location:** `workflows/divergent-design.md:249-250`, `:290`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers these four cross-references; does not establish that models follow them.
**Legibility-target:** for-orchestrator-synthesis

The definition is at `:305`. IDs come from step 1's "Number them for reference" (`:75`). Path B reuses both at `:292-293` and step 5 the moves at `:398`. Block order and option order are both recommendation-first, then preference.

**Evidence:** `workflows/divergent-design.md:75`, `:248-250`, `:290-297`, `:305`, `:398`

---

## Claim 22: The filled example follows the rules around it

**Location:** `workflows/divergent-design.md:254-274`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers hypothesis form, coverage, order, mark, closeness and the recommendation line; it names one stress-test move each for [2] and [7], though step 4 asks for 2-4 per approach.
**Legibility-target:** for-orchestrator-synthesis

- All three hypotheses have an outcome, a window and counter-evidence in the required form.
- [2] is clearly better than [7] on effort and risk, and than [4] on risk and coverage. So the choice is not close by `:305`, and at 85% (Path A) leaving out the runner-up is correct.

**Evidence:** `workflows/divergent-design.md:203`, `:239`, `:248-250`, `:254-274`, `:305`

---

## Claim 23: `matrix-analysis` defaults to Strong/Adequate/Weak with an "Insufficient information" (`?`) rating

**Location:** `workflows/divergent-design.md:215`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the scale and the `?` rating; does not check the skill's stage-1 prompt behaviour.
**Legibility-target:** for-orchestrator-synthesis

The skill states the same default scale and maps "Insufficient information" to `?`.

**Evidence:** `skills/matrix-analysis/SKILL.md:185`, `:301`

---

## Claim 24: Pattern doc: "matrix row"; "the static decision block carries the comparison data on every path, and on the human-present prompt `preview` repeats one option's part of it"

**Location:** `patterns/requesting-user-input.md:88`, `:93`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the changed lines against Paths A-C; does not re-check the rest of the pattern doc.
**Legibility-target:** for-orchestrator-synthesis

This matches `WF:278` (A and C show the block), `:284` (B shows it first) and `:294` ("The `preview` repeats the block").

**Evidence:** `workflows/divergent-design.md:278-294`

---

## Claim 25: Commit 89259c63: in the two other test decisions the new block "now shows for every option what we expect from it and what the stress test changed"

**Location:** commit 89259c63 (message body)
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers dd2 and dd3 at 80358531; the "what we expect" half is right for all nine survivors, and dd3 is right throughout.
**Legibility-target:** for-author

dd2's [7] and [6] name a move but not what it changed:
- "[7] ... Stress test (organizational survival): hand-rolled DST math is the code nobody wants to own."
- "[6] ... Stress test (push to extreme): best long-term API, but today's cost falls on Safari users."

`RD:139` already gives the exact account (rubric A16).

**Smallest correction:** none is possible, because the loop only adds commits. Treat it as Accepted-immutable, like A4, pointing to `RD:139`.

**Evidence:** `SCR/p3-fc1/d1/tc-dd2-date-library-moment-maintenance.report.md`, `docs/working/research-2026-12-23-dd-trim-display-template.md:139`

---

## Claim 26: Commit 9aa228a7: "the calibration section agrees with itself on which rating goes into the matrix"

**Location:** commit 9aa228a7 (message body)
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers this one statement; the message's other statements are in Claim 27.
**Legibility-target:** for-author

It is true of which rating goes into the matrix (`WF:215`, `:218`, `:380` all say risk). It is imprecise as a statement that the text is now consistent, because `:380` still says the effort and coverage cells "were produced by" sub-agents. That is the same defect as Claim 15.

**Smallest correction:** fix `WF:380` as in Claim 15. The message then holds and needs no note.

**Evidence:** `workflows/divergent-design.md:215`, `:218`, `:380`

---

## Claim 27: Other commit-message facts, including "Size: 155 code lines against main" and "151 changed lines in workflows/ and 4 in patterns/"

**Location:** commits 064f4614, 7f94ffec, 80358531, 67c6e696, 768c3193, 9aa228a7, 74eac093 (message bodies)
**Type:** Configuration / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers sizes, run results, rubric row references and commit order; excludes 064f4614's "one surviving option per fixture", already rubric A4.
**Legibility-target:** for-orchestrator-synthesis

- At 768c3193: workflows 54+97=151 and patterns 2+2=4, so 155. The count at HEAD is 158, because eval-criteria.md gained 3 lines.
- "three wrong statements" and "five others" match A12-A14 and A15-A19. C5 and C9 are in the override log.

**Evidence:** `git diff --shortstat main...768c3193`, `docs/reviews/override-log.md:1245-1246`

---

## Claim 28: Merged fact-check report: "Replicates disagreed on seven findings"

**Location:** `docs/reviews/code-fact-check-report-2026-12-23-dd-trim-display-template.md:31`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the count against the findings the sentence lists; does not re-derive each replicate's verdict.
**Legibility-target:** for-orchestrator-synthesis

F1, F3, F5, F6, F8, F10 and F11 are seven; the other four of F1-F11 are listed as unanimous.

**Evidence:** `docs/reviews/code-fact-check-report-2026-12-23-dd-trim-display-template.md:31`

---

## Claims Requiring Attention

### Incorrect
None.

### Stale
- **Claim 1** (`docs/working/research-2026-12-23-dd-trim-display-template.md:6`): the Task status says the confirming review is next; it has run and its findings are fixed. Say the last review pass is next.

### Mostly Accurate
- **Claim 9** (`docs/working/research-2026-12-23-dd-trim-display-template.md:153`): the scratch-copy count was edited after the runs; add a short note. The rule itself is untouched.
- **Claim 15** (`docs/working/research-2026-12-23-dd-trim-display-template.md:181`, `workflows/divergent-design.md:380`): one of the "three places" is a checklist item, and it still says the effort and coverage cells were produced by sub-agents, against `:215`. Change "cells" to "ratings" there.
- **Claim 19** (`test/skills/divergent-design/eval-criteria.md:46`): both effects depend on name length; write "can pass" and "can fail".
- **Claim 25** (commit 89259c63): two dd2 options name a move but not what it changed. Immutable; the research doc is exact.
- **Claim 26** (commit 9aa228a7): same cause as Claim 15; fixing `:380` settles it.

### Unverifiable
None.

## Goal-Alignment Note

- **Success criterion:** "a complete report in the code-fact-check format, returned in your final message."
- **Answered:** all ten items under "Claims that particularly need checking".
  - Item 1: Claims 8 and 10-13. Item 2: Claims 9 and 14. Item 3: Claims 6-7. Item 4: Claim 5. Item 5: Claims 20-21 and 23.
  - Item 6: Claim 22. Item 7: Claim 24. Item 8: Claims 1, 4, 13, 15, 18 and 19. Item 9: Claim 17. Item 10: Claims 25-27.
  - Of the closed rubric rows, A20 leaves the small residue in Claim 15. I found no wrong fix in the other rows my claims touch, but I did not re-check every row one by one.
- **Out of scope:** decision quality in the reports, the unclear places in step 4 that predate the branch (rubric C5), and the earlier replicates' own reports beyond the count in Claim 28. I changed nothing in the repo; logs are in `/tmp/claude-1000/s/408617057420/scratchpad/2026-12-23-dd-trim-display-template/p3-fc1`.
- **Escalate:** nothing blocking. The only correction to workflow text is the one word at `workflows/divergent-design.md:380`; it applies only when the optional calibration is used, so it does not touch what the six runs measured.
