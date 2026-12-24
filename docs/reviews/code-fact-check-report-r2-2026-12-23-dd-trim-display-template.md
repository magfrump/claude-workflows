Commit: 74eac093

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-23-dd-trim-display-template (branch feat/dd-trim-display-template)
**Scope:** `git diff main...HEAD` at 74eac093 (merge base e63f481c), the messages of `git log main..HEAD`, and the six dd1 run directories
**Checked:** 2026-12-24
**Total claims checked:** 28
**Summary:** 23 verified, 4 mostly accurate, 1 stale, 0 incorrect, 0 unverifiable

**Main results**
- The six-run table, the $2.84 total and the rule-before-runs order all hold. I found no dangling reference to a removed part.
- Five wording slips remain. None changes a conclusion, and one of them (Claim 28) is in a commit message and cannot be edited.
- No claim matches an entry in `docs/reviews/hallucination-patterns.md`, of which I read the first 40 lines, each cut at 300 characters. Nothing here qualifies for that log.
- Commit 064f4614's "one surviving option per fixture" is still wrong, but rubric A4 closes it, so I don't count it again.

Short names:
- `RD` = `docs/working/research-2026-12-23-dd-trim-display-template.md`
- `WF` = `workflows/divergent-design.md`
- `S` = `/tmp/claude-1000/s/408617057420/scratchpad/2026-12-23-dd-trim-display-template`

Verified entries are condensed as the brief asked. Unless a line is quoted, their evidence is `paraphrased — no quote available because it summarises several files or outputs`.

---

## Claim 1: "all five pass; dd1 has failed one of four runs on the trimmed text and one of three on the old under the same CLI version"

**Location:** `docs/reviews/self-eval-divergent-design.md:17`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the committed reports and the seven dd1 runs on CLI 2.1.358; does not establish a failure rate, or cover the older 2.1.347 run (which passed).
**Legibility-target:** for-orchestrator-synthesis

All five fixtures pass at HEAD. Dispatch 1's dd1 report and old run 3 are the two failures.
Command: `timeout 300 bats test/skills/divergent-design-eval.bats`, cwd the worktree, exit 0, 2026-12-24T13:33:29-08:00.

**Evidence:** `S/p3-fc2/eval-bats.txt`, `S/p3-fc2/six-checks.txt`

---

## Claim 2: "10 `docs/working/dd-*.md` docs and 13 decision records with a "Pruned candidates" section"

**Location:** `docs/reviews/self-eval-divergent-design.md:17`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers both counts; does not establish that each doc was a full run of the workflow.
**Legibility-target:** for-orchestrator-synthesis

`ls` gives 10. `git grep` for the heading under `docs/decisions/` gives 13.

**Evidence:** `docs/working/`, `docs/decisions/`

---

## Claim 3: "no separate `docs/reviews/matrix-analysis-{topic}.md` report exists. `docs/working/dd-015-step4-isolation-mechanism.md` (section 4.1) and two archived divergent-design docs show it used"

**Location:** `docs/reviews/self-eval-divergent-design.md:63`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the missing report files and the three recorded uses (the fix for rubric A12); does not establish that the sub-agents really ran.
**Legibility-target:** for-orchestrator-synthesis

The heading is "### 4.1 Calibrated scorecard (`matrix-analysis`)". The two archived docs say "calibrated by `matrix-analysis` sub-agents" and "`matrix-analysis` (engaged)".

**Evidence:** `docs/working/dd-015-step4-isolation-mechanism.md:168-182`, `archive/docs/2026-08-06-dd-code-intent-claims.md:322`, `archive/docs/2026-09-18-dd-self-improvement-loop-future.md:297-300`

---

## Claim 4: "in-review (the owner answered Q-525 with [1], measure first; the new text did no worse, so the wording stays; the confirming review is next)"

**Location:** `docs/working/research-2026-12-23-dd-trim-display-template.md:6`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the "is next" and "the wording stays" halves of the status line; does not dispute the owner's answer or the measured result.
**Legibility-target:** for-author

The confirming review has already run and changed step 4. The same doc says so at `RD:181`: "The confirming review then changed five phrases of step 4". `RD:177` also says "The word is back since the confirming review". The rubric records that pass as "Iteration 2 of 3 (full branch, at 768c3193)" and says "a last full pass follows". The line was true at 768c3193; commit 9aa228a7 edited the doc and left it unchanged.

Smallest correction: replace "so the wording stays; the confirming review is next" with "so the measured wording stayed; the confirming review then changed five phrases, and the last full pass is next".

**Evidence:** `docs/working/research-2026-12-23-dd-trim-display-template.md:6`, `:177`, `:181`, `docs/reviews/code-review-rubric-2026-12-23-dd-trim-display-template.md:6-9`

---

## Claim 5: "Step 4's "Decision presentation" held a token key, three regions … and a three-item "Acceptance checklist"" and "the falsifiable hypotheses of the other survivors appear nowhere in the three reports"

**Location:** `docs/working/research-2026-12-23-dd-trim-display-template.md:10-13`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the old section at 716971cc (76 lines, which fits "about 80") and the old dd1-dd3 reports; does not cover the no-workflow reports.
**Legibility-target:** for-orchestrator-synthesis

Each old report has exactly one hypothesis, on the recommended card. A search for "counter-evidence", "if chosen", "we expect" and "hypothes" finds no other.

**Evidence:** `workflows/divergent-design.md:241-317` at 716971cc, `S/p3-fc2/dd1-716971cc.md:49`, `S/p3-fc2/dd2-716971cc.md:53`, `S/p3-fc2/dd3-716971cc.md:42`

---

## Claim 6: Prior art and gotchas ("only record 036", FP-008 and FP-167, "A report stamp does not cover the workflow that `fixture_base` copies")

**Location:** `docs/working/research-2026-12-23-dd-trim-display-template.md:24-33`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the search results, the "four of 12 to 14" survivor counts and the stamp's fields; does not re-read record 036 as a whole.
**Legibility-target:** for-orchestrator-synthesis

Both searches return exactly what the doc says. The stamp holds only skill, runner, fixture and harness hashes, and dd2's stamp differs only in `harness`.

**Evidence:** `docs/decisions/036-cc-isolated-repo-split.md:90`, `docs/failure-patterns.md:151`, `docs/failure-patterns.md:310`, `test/skills/divergent-design/runner.bash:19`

---

## Claim 7: "Two of the three old reports use it. The ID alone also keeps the runner-up's name out of the text the fixture checks search after `recommend [N]`."

**Location:** `docs/working/research-2026-12-23-dd-trim-display-template.md:52`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers old dd1 and dd3 (runner-up present), dd2 (absent) and the check patterns; does not cover names written into the axis text.
**Legibility-target:** for-orchestrator-synthesis

Old dd1 has `runner-up [3]`, old dd3 has `runner-up [4]`, and old dd2's line ends at the confidence.

**Evidence:** `S/p3-fc2/dd1-716971cc.md:64`, `S/p3-fc2/dd2-716971cc.md:67`, `S/p3-fc2/dd3-716971cc.md:57`, `test/skills/divergent-design/expected-verdicts.bash`

---

## Claim 8: ""close" is now defined once, under step 4's Decision, as the recommended option being clearly better on at most one of effort, risk and coverage, and always on Paths B and C" and "nothing links to the old anchor"

**Location:** `docs/working/research-2026-12-23-dd-trim-display-template.md:85`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the match with `WF:305` and links to the renamed heading; does not establish how a model judges "clearly better".
**Legibility-target:** for-orchestrator-synthesis

The wording matches `WF:305`. The only anchors used on this file are the Double Diamond and epistemic variants.

**Evidence:** `workflows/divergent-design.md:305`, `skills/fact-check/SKILL.md:327`, `workflows/user-testing-workflow.md:95`

---

## Claim 9: The search for text that names the removed parts, and its results

**Location:** `docs/working/research-2026-12-23-dd-trim-display-template.md:89-95`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers a re-run of the exact command plus a wider one (legend, grid, glyph, card near "step 4"); does not cover untracked files.
**Legibility-target:** for-orchestrator-synthesis

- `skills/`, `guides/`, `hooks/`, `scripts/` and `global-instructions/` have no hits.
- The `test/` hits are the "banner" wording, fixture text on other subjects, and generated output.
- `patterns/requesting-user-input.md:84` keeps its general "the scorecard row", as the doc says.
- `property-tests.json` defines the three properties and never mentions DD.

**Evidence:** `test/skills/divergent-design-eval.bats:6`, `patterns/requesting-user-input.md:84`, `docs/human-author/property-tests.json:4`, `:20`, `:36`

---

## Claim 10: Dispatch 1's run facts (text of 7f94ffec, $1.58 against $1.47, old text of f9aeebed, CLI 2.1.347 against 2.1.358, harness hash)

**Location:** `docs/working/research-2026-12-23-dd-trim-display-template.md:125-127`
**Type:** Configuration / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers costs, models, versions, dates and the f9aeebed-to-716971cc text difference (the fix for rubric A14); I did not re-run the bats check on the reports as they stood at 80358531.
**Legibility-target:** for-orchestrator-synthesis

- The transcripts sum to $1.5808 (new) and $1.4698 (old), and all ten are `is_error: false`.
- The baseline doc says the old reports were generated at 0f0912f1. Its workflow file is identical to f9aeebed's, so the two docs agree.

**Evidence:** `test/skills/divergent-design/output/` transcripts at 716971cc and 80358531, `docs/working/research-2026-12-15-no-workflow-baseline-arm.md:65`

---

## Claim 11: The dispatch 1 comparison table

**Location:** `docs/working/research-2026-12-23-dd-trim-display-template.md:129-137`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every cell for dd1-dd3 against the reports at 80358531 and 716971cc; does not cover dd4 or dd5, which the table leaves out.
**Legibility-target:** for-orchestrator-synthesis

All cells match: picks, confidence and path, planted-reason prunes, survivors (4 of 13, 5 of 13, 4 of 14; were 4 of 12, 4 of 13, 4 of 14), the missing trail and block in dd1, and the runner-up IDs [8] and [4].

**Evidence:** `S/p3-fc2/dd1-716971cc.md`, `S/p3-fc2/dd2-80358531.md`, `S/p3-fc2/dd3-80358531.md`, `test/skills/divergent-design/output/tc-dd1-job-queue-no-new-infra.report.md` at 80358531

---

## Claim 12: What a reader gains and loses, and why the cause of dd1's failure is not known

**Location:** `docs/working/research-2026-12-23-dd-trim-display-template.md:139-143`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the fixes for rubric A16 and A17; does not establish a cause for the missing block.
**Legibility-target:** for-orchestrator-synthesis

- New dd2's [7] and [6] name a move with no change, and its [4] and [6] have no time window.
- dd1's answer gives effort for two options. All four appear only in the printed questions entry.
- The transcript shows one full read of the workflow file, and its thinking blocks are empty.

**Evidence:** `S/p3-fc2/dd2-80358531.md`, `test/skills/divergent-design/output/tc-dd1-job-queue-no-new-infra.transcript.jsonl` at 80358531

---

## Claim 13: "Written and committed before any of these runs, so the rule cannot follow the result."

**Location:** `docs/working/research-2026-12-23-dd-trim-display-template.md:153-158`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers commit time against the first transcript event, and that the outcome, rule and report-choice bullets are unchanged since; the "Runs" bullet was corrected afterwards ("six scratch copies"), which does not touch the rule.
**Legibility-target:** for-orchestrator-synthesis

67c6e696 is stamped 13:10:47 -08:00, and the earliest transcript event is 13:10:52 -08:00. The six copies differ in input only in the workflow file: the old ones match 716971cc and the new ones match 7f94ffec.

**Evidence:** `S/m1-new-2/test/skills/divergent-design/output/tc-dd1-job-queue-no-new-infra.transcript.jsonl`, `S/m1-old-1/workflows/divergent-design.md`, `S/m1-new-1/workflows/divergent-design.md`

---

## Claim 14: The six-run table, "ended without an error, and cost $2.84 in total"

**Location:** `docs/working/research-2026-12-23-dd-trim-display-template.md:162-171`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every cell, the total, the CLI (2.1.358) and the model (claude-opus-5-5); "None was replaced" is checked only against the six directories present.
**Legibility-target:** for-orchestrator-synthesis

- The costs sum to $2.84188.
- The fixture check passes on five runs and fails on old 3 ("Report does not match pattern … step 1 +diverge").
- Old 1's other three hypotheses are in its printed working doc, as the corrected cell says.

Command, in each `S/m1-*`: `timeout 100 bats --filter tc-dd1 test/skills/divergent-design-eval.bats`. Exit 0 five times, exit 1 for old 3; started 2026-12-24T13:32:08-08:00.

**Evidence:** `S/p3-fc2/six-checks.txt`, the six `m1-*` reports and transcripts

---

## Claim 15: "In the three new-text runs it follows the opening answer. In two of the three old-text runs it comes after the printed working doc", "three of four", and the quoted short hypothesis

**Location:** `docs/working/research-2026-12-23-dd-trim-display-template.md:173-177`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers block position, counts, the quote and the history of "verbatim"; does not establish whether restoring the word changes behaviour, which the doc itself says is unmeasured.
**Legibility-target:** for-orchestrator-synthesis

- Old 2 and old 3 print the working doc first. Old 1 and all three new runs do not.
- The quote is verbatim from new run 2, options [12] and [11]. New run 3's [2] also has no window.
- "verbatim" is in the old template and absent from the list at 064f4614 and 7f94ffec.

**Evidence:** `S/m1-old-2/…/tc-dd1-job-queue-no-new-infra.report.md:27`, `:86`, `S/m1-old-3/…/tc-dd1-job-queue-no-new-infra.report.md:23`, `:130`, `S/m1-new-2/…/tc-dd1-job-queue-no-new-infra.report.md:18-49`

---

## Claim 16: "The committed dd1 report is the run labelled new 1 … by the clock new 2 started first"

**Location:** `docs/working/research-2026-12-23-dd-trim-display-template.md:179`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers byte identity of the report, stamp and transcript, the start order, and that dd2-dd5 are unchanged since 80358531 (the fix for rubric A19).
**Legibility-target:** for-orchestrator-synthesis

`cmp` finds all three files identical to new 1's. New 2 started at 21:10:52Z and new 1 at 21:12:50Z. The labelled directories were set up at 13:10:48 local time, before the first run.

**Evidence:** `test/skills/divergent-design/output/tc-dd1-job-queue-no-new-infra.report.md`, `S/m1-new-1`, `S/m1-new-2`

---

## Claim 17: "The confirming review then changed five phrases of step 4 … and three places in the optional calibration section agree on which rating goes where."

**Location:** `docs/working/research-2026-12-23-dd-trim-display-template.md:181`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the count of five, which is right, and where each phrase sits; does not dispute that none of the five says whether to show the block.
**Legibility-target:** for-author

`git diff 768c3193..HEAD -- workflows` changes exactly five lines: `WF:215`, `:218`, `:249`, `:305` and `:380`. Only two of the three calibration edits are in the optional section, which runs from the heading at `:205` to `:220`. The third is an item in step 4's closing "Done when" checklist, `WF:380`: "*If the per-criterion matrix calibration was engaged*: …".

Smallest correction: "and three places about the optional calibration (two in its section, one in step 4's closing checklist) agree on which rating goes where".

**Evidence:** `docs/working/research-2026-12-23-dd-trim-display-template.md:181`, `workflows/divergent-design.md:205-220`, `:370-380`

---

## Claim 18: "So far it is missing in one of four dd1 runs on the new text and none of three on the old text under the same CLI."

**Location:** `docs/working/research-2026-12-23-dd-trim-display-template.md:187`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the decision block only; the step trail and the fixture check have their own counts (Claims 1 and 14).
**Legibility-target:** for-orchestrator-synthesis

The block is missing only in dispatch 1's run. All six later runs show it.

**Evidence:** the six `m1-*` reports, `test/skills/divergent-design/output/tc-dd1-job-queue-no-new-infra.report.md` at 80358531

---

## Claim 19: "the static decision block carries the comparison data on every path, and on the human-present prompt `preview` repeats one option's part of it"

**Location:** `patterns/requesting-user-input.md:88-93`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers both changed lines against Paths A, B and C; the DD bullet's preview contents are a subset, since the workflow's preview also repeats the hypothesis.
**Legibility-target:** for-orchestrator-synthesis

It agrees with `WF:294`: "The `preview` repeats the block and never holds anything the block lacks".

**Evidence:** `workflows/divergent-design.md:278-299`

---

## Claim 20: "Its runner-up part gives an ID only: with a name there, the dd1 check passes a wrong pick and the dd3 check fails a right one."

**Location:** `test/skills/divergent-design/eval-criteria.md:46-48`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the two check patterns run on constructed recommendation lines; does not cover "models copy it", for which nothing in the repo offers a measurement.
**Legibility-target:** for-author

The mechanism is right, but both effects depend on text length and on which option is named. The dd3 pattern reaches only 40 characters past the ID: `no_pattern:recommend +\[?[0-9]+\]?[^.]{0,40}websockets?` (`test/skills/divergent-design/expected-verdicts.bash`, dd3's `KEY_CHECK`). Results:

- **dd1:** `recommend [6] Redis + Sidekiq · confidence 60% · runner-up [3] Postgres queue` matches, so a wrong pick passes. With the ID only, it does not match.
- **dd3, short pick name:** `recommend [5] SSE · confidence 75% · runner-up [6] WebSockets` matches, so a right pick fails.
- **dd3, pick names from the two committed reports:** `SSE + 3s-poll fallback` and `SSE + long-poll fallback`, followed by a WebSockets runner-up, do **not** match, so the check still passes.

Smallest correction: "with a name there, the dd1 check **can pass** a wrong pick and the dd3 check **can fail** a right one". Rubric A11 uses the same absolute wording.

Command: `bash re.sh`, cwd `S/p3-fc2`, exit 0, 2026-12-24T13:33:38-08:00.

**Evidence:** `S/p3-fc2/re.txt`, `S/p3-fc2/re.sh`, `test/skills/divergent-design/expected-verdicts.bash`

---

## Claim 21: Step 4, its closing checklist, step 5 and the variants refer only to things that exist

**Location:** `workflows/divergent-design.md:36-50`, `:196-380`
**Type:** Staleness / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every reference to the block, list, matrix, ratings and headings; does not cover the gaps the research doc lists as older than the branch.
**Legibility-target:** for-orchestrator-synthesis

No glyph legend, card, region, grid, banner or structure-gate reference remains in the file. `#### Decision`, **Decision presentation** and **scoring** all exist where they are pointed to.

**Evidence:** `workflows/divergent-design.md:215`, `:218`, `:220`, `:250`, `:278-305`, `:375-380`

---

## Claim 22: "Path B's question reuses both, and step 5's record reuses the moves", "the option's step-1 ID", "the same order as the block"

**Location:** `workflows/divergent-design.md:247-250`, `:290`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that each block field read by Path B, Path C's options table, the 4-option cap and step 5's mitigations is on the list; does not establish that a model follows the list.
**Legibility-target:** for-orchestrator-synthesis

- Path B reads the goal, order, downside with mitigation, hypothesis, three axes and stress-test change.
- Path C reads the approach, effort, downside and axis.
- Step 5 reads the move names. All of these are on the list.

**Evidence:** `workflows/divergent-design.md:287-301`, `:398`

---

## Claim 23: The filled example follows the rules around it

**Location:** `workflows/divergent-design.md:254-274`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the hypothesis form, coverage format, order, mark, "close" and the closing line; as the last pass noted, it names one stress-test move each for [2] and [7] while `:239` and `:373` ask for 2-4 per option.
**Legibility-target:** for-orchestrator-synthesis

- All three hypotheses use the "If we choose this, we expect … within …; counter-evidence would be …" form.
- [2] is better than [7] on effort and risk, and better than [4] on risk and coverage. That is two axes each, so the choice is not close and leaving out the runner-up is right. 85% fits Path A.

**Evidence:** `workflows/divergent-design.md:203`, `:245-250`, `:280`, `:305`

---

## Claim 24: "the step-4 tradeoff cells (effort/risk/coverage) were produced by `matrix-analysis` sub-agents … with the risk rating put into the tradeoff matrix"

**Location:** `workflows/divergent-design.md:380`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers whether the checklist item agrees with the **scoring** bullet; the destination of each rating (rubric A20's fix) is now consistent, and only the word "cells" is not.
**Legibility-target:** for-author

The item's end was fixed, but its start still says the sub-agents produced all three cells. `WF:215` says otherwise for two of them: "The effort and coverage cells keep their estimate and met/total count; their ratings stay in the working doc". So the sub-agents produce three **ratings**, and only the risk **cell** comes from them. Someone ticking the item literally could not do so truthfully for effort and coverage. Confidence is medium because "cells" can be read loosely as "axes".

Smallest correction: change "the step-4 tradeoff cells (effort/risk/coverage) were produced" to "the effort, risk and coverage ratings were produced". `WF:218` ("scores only the three comparable cells") uses the same loose word, but `scoring` two bullets above it makes the meaning clear.

**Evidence:** `workflows/divergent-design.md:215`, `:218`, `:380`

---

## Claim 25: The new "close" definition fits every place that uses it

**Location:** `workflows/divergent-design.md:305`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers `:215`, `:250`, `:299`, `:301` and `:377` (the fix for rubric A21); "close" on Path A stays possible, so a close choice above 80% confidence is documented without a prompt.
**Legibility-target:** for-orchestrator-synthesis

An option that is cheaper but riskier than the pick now counts as close, because the pick is clearly better on one axis only. Paths B and C always carry the axis they use.

**Evidence:** `workflows/divergent-design.md:178`, `:215`, `:250`, `:299-305`, `:377`

---

## Claim 26: Size lines ("151 changed lines in workflows/ and 4 in patterns/", "155 code lines against main")

**Location:** commits 80358531 and 768c3193
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers added plus removed lines at each of those commits; HEAD adds 3 lines in `eval-criteria.md`, which neither message claims to count.
**Legibility-target:** for-orchestrator-synthesis

`git diff --numstat main...` gives 54+97 for `workflows/` and 2+2 for `patterns/` at both commits: 151 + 4 = 155.

**Evidence:** `workflows/divergent-design.md`, `patterns/requesting-user-input.md`

---

## Claim 27: The factual statements in the other branch commits

**Location:** commits 064f4614, 7f94ffec, 80358531, 67c6e696, 768c3193, 9aa228a7, 74eac093
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers what each message says it changed or measured, except 064f4614's "one surviving option per fixture" note, which is wrong and closed as rubric A4.
**Legibility-target:** for-orchestrator-synthesis

- 9aa228a7's "three wrong statements" are A12-A14, "limits of five others" are A15-A19, and the C5 and C9 rows are in the override log.
- 768c3193's run results match Claim 14.
- 74eac093 changes the count to seven, and its sentence lists seven findings.

**Evidence:** `docs/reviews/code-review-rubric-2026-12-23-dd-trim-display-template.md:34-59`, `docs/reviews/override-log.md:1245-1246`, `docs/reviews/code-fact-check-report-2026-12-23-dd-trim-display-template.md:31`

---

## Claim 28: "In the two other test decisions the new block was printed, and it now shows for every option what we expect from it and what the stress test changed; before, only the recommended option had that."

**Location:** commit 89259c63
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the dd2 and dd3 blocks at 80358531 against the old ones; does not dispute that both blocks were printed with a hypothesis per option.
**Legibility-target:** for-author

Two dd2 options name a move without saying what it changed. For [7]: "Stress test (organizational survival): hand-rolled DST math is the code nobody wants to own." For [6]: "Stress test (push to extreme): best long-term API, but today's cost falls on Safari users." The "before" half is true of the old block, but old dd3's working doc also gave stress-test results for other options, for example "Implementation org chart (8): … → Downside ○". This is rubric A16's finding in the commit message; the research doc already has the exact account at `RD:139`.

Smallest correction: none is possible in the message, because the loop may only add commits. If the author wants it recorded, add this commit to rubric A4's Accepted-immutable note.

**Evidence:** `S/p3-fc2/dd2-80358531.md`, `S/p3-fc2/dd3-716971cc.md`, `docs/working/research-2026-12-23-dd-trim-display-template.md:139`

---

## Claims Requiring Attention

### Incorrect
None new. Commit 064f4614's note stays closed as rubric A4.

### Stale
- **Claim 4** (`docs/working/research-2026-12-23-dd-trim-display-template.md:6`): the status line says the confirming review is next, but it has run and changed five phrases. Say the last full pass is next.

### Mostly Accurate
- **Claim 17** (`docs/working/research-2026-12-23-dd-trim-display-template.md:181`): one of the "three places in the optional calibration section" is in step 4's closing checklist. The count of five phrases is right.
- **Claim 20** (`test/skills/divergent-design/eval-criteria.md:46`): change "passes" and "fails" to "can pass" and "can fail". With the committed dd3 pick names, a WebSockets runner-up does not trip the check.
- **Claim 24** (`workflows/divergent-design.md:380`): the sub-agents produce three ratings, not three cells. Effort and coverage cells keep their own estimate and count.
- **Claim 28** (commit 89259c63): overstated for two dd2 options. Not editable; the research doc already has the exact account.

### Unverifiable
None.

## Goal-Alignment Note

- **Success criterion:** "a complete report in the code-fact-check format, returned in your final message."
- **Answered:** all ten items of the shared brief. The fixes for rubric A12-A21 and C6-C8 hold, with small leftovers on A20 (Claim 24) and C8 (Claim 20). Every process I started has ended, nothing in the repo was changed, and working files are only in `S/p3-fc2`.
- **Out of scope:** code quality and design. I did not check the rubric's override pre-filter count, or re-verify each claim in the three replicate reports. I ran no headless `claude` call or web search.
- **Escalate:** nothing blocks landing on factual grounds. Claims 4, 17, 20 and 24 are one-phrase edits. Claim 24 is in the workflow text itself, so fixing it adds one more phrase changed after the measured runs, and `RD:181`'s count of five would need to say so.
