Commit: 768c3193

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-23-dd-trim-display-template (branch feat/dd-trim-display-template)
**Scope:** `git diff main...HEAD` at 768c3193, plus the messages of `git log main..HEAD`. The six run directories `m1-*` were read as evidence.
**Checked:** 2026-12-24
**Total claims checked:** 27
**Summary:** 20 verified, 4 mostly accurate, 0 stale, 3 incorrect, 0 unverifiable

No claim matches an entry I read in `docs/reviews/hallucination-patterns.md` (I read each entry's first 300 characters). None of the Incorrect verdicts is a fabricated symbol, so nothing qualifies for that log.

**New Incorrect findings, both doc-only:**
- Claim 4: the self-eval says nothing committed shows the calibration section in use. A committed doc does.
- Claim 18: the table cell for old run 1 says hypotheses were shown for the recommended option only. The report prints all four.

The third Incorrect (Claim 26) is commit 064f4614's note, already recorded as rubric A4 and not editable. The measurement's rule and outcome hold.

**Shared paths.** S = `/tmp/claude-1000/s/408617057420/scratchpad/2026-12-23-dd-trim-display-template`. OUT = `test/skills/divergent-design/output`.

**Execution provenance (used by the `executed` claims):**

| Ref | Command | cwd | Exit | Time (-08:00) | Output |
|---|---|---|---|---|---|
| E1 | `timeout 100 bats test/skills/divergent-design-eval.bats` | the branch worktree | 0 | 2026-12-24T13:20:49 | `S/fc1/head.log` |
| E2 | same | `S/fc1/d1copy` (copy of m1-new-1 with the outputs of 80358531) | 1 (dd1 fails) | 2026-12-24T13:20:44 | `S/fc1/d1.log` |
| E3 | `timeout 100 bats --filter tc-dd1 test/skills/divergent-design-eval.bats` | each `S/m1-{old,new}-{1,2,3}` | 0, except old-3: 1 | 2026-12-24T13:21:09 to 13:21:25 | `S/fc1/six.log` |

---

## Claim 1: "all five pass"

**Location:** `docs/reviews/self-eval-divergent-design.md:17`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the five committed reports against the current eval; does not establish that a fresh run would pass.
**Legibility-target:** for-orchestrator-synthesis

E1 reports `ok 1` to `ok 5`, exit 0.

**Evidence:** E1, `S/fc1/head.log`

---

## Claim 2: "dd1 has failed one of four runs on the trimmed text and one of three on the old"

**Location:** `docs/reviews/self-eval-divergent-design.md:17`
**Type:** Reference / Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the counts of dd1 runs named in this branch's docs; does not count dd1 reports committed before 2026-12-14.
**Legibility-target:** for-author

The two counts use different bases.
- The new-text count includes the earlier single run: dispatch 1 plus three measured runs is four, with one failure (E2 and E3).
- The old-text count leaves out the equivalent earlier run. The research doc says: "The old reports are of 2026-12-14, workflow text of 716971cc" (`docs/working/research-2026-12-23-dd-trim-display-template.md:125`).
- That report has the trail and the recommendation line: `◇ step 1 diverge    12 candidates` and `▶ recommend [5] PG job library · confidence 85%` (`OUT/tc-dd1-job-queue-no-new-infra.report.md:19,64` at 716971cc).
- On the same basis the old text is one of four.

The research doc carries the qualifier that makes three correct: "none of three on the old text **under the same CLI**" (`:185`, emphasis mine).

**Smallest correction:** "one of three on the old under the same CLI", or "one of four on each text".

**Evidence:** `docs/reviews/self-eval-divergent-design.md:17`, `docs/working/research-2026-12-23-dd-trim-display-template.md:125`, `docs/working/research-2026-12-23-dd-trim-display-template.md:185`, `S/fc1/six.log`, `S/fc1/d1.log`

---

## Claim 3: "10 `docs/working/dd-*.md` docs and 13 decision records with a "Pruned candidates" section"

**Location:** `docs/reviews/self-eval-divergent-design.md:17`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the two file counts; does not establish that each came from a full workflow run.
**Legibility-target:** for-orchestrator-synthesis

`ls docs/working/dd-*.md` gives 10. `grep -lE '^#+ .*Pruned candidates' docs/decisions/*.md` gives 13.

**Evidence:** `docs/working/`, `docs/decisions/`

---

## Claim 4: "no `docs/reviews/matrix-analysis-{topic}.md` report was found, so nothing committed shows it has been used"

**Location:** `docs/reviews/self-eval-divergent-design.md:63` (repeated at `docs/working/research-2026-12-23-dd-trim-display-template.md:190`)
**Type:** Reference
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Scope:** Covers whether committed evidence of the calibration sub-step exists; does not establish how often it is used or whether it helped.
**Legibility-target:** for-author

The first half is true: no file matches `docs/reviews/matrix-analysis*`. The conclusion is false. A tracked working doc records a full use of the section, and says why there is no separate report:

> `### 4.1 Calibrated scorecard (matrix-analysis)`
> "The effort, risk and coverage cells come from `matrix-analysis` run as a sub-procedure. It used three parallel sub-agents, one per axis, each framed higher-is-better … The per-criterion detail is folded in here instead of a separate `docs/reviews/matrix-analysis-*.md`, so this unit stays one file."
> (`docs/working/dd-015-step4-isolation-mechanism.md:175-177`)

Two other docs record a deliberate skip, for example "**`matrix-analysis` calibration:** skipped; [0] dominates" (`docs/working/research-2026-11-06-merge-friction-design.md:243`).

This matters because the self-eval then asks the owner "Should the calibration section stay if it is not being used?" (`:66`). That question rests on the false premise.

**Smallest correction:**
- Self-eval `:63`: "no separate report was found; one committed use is in `docs/working/dd-015-step4-isolation-mechanism.md` section 4.1".
- Self-eval `:66`: "if it is rarely used".
- Research doc `:190`: drop or correct the last sentence.

**Evidence:** `docs/working/dd-015-step4-isolation-mechanism.md:175-177`, `docs/working/research-2026-11-06-merge-friction-design.md:243`, `docs/working/research-2026-11-19-area-a-merge-friction.md:257`

---

## Claim 5: "With no workflow the model reached the same recommendation on 3 of 3 decisions with 20% of the tokens"

**Location:** `docs/reviews/self-eval-divergent-design.md:28`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with the baseline doc; does not re-derive its token counts.
**Legibility-target:** for-orchestrator-synthesis

The baseline doc says "reached the skill arm's recommendation on 3/3 decisions … at 20% of the tokens" (`:133`). Line 134 supports the do-nothing and confidence statements.

**Evidence:** `docs/working/research-2026-12-15-no-workflow-baseline-arm.md:86`, `docs/working/research-2026-12-15-no-workflow-baseline-arm.md:133-134`

---

## Claim 6: What the old step 4 and the 2026-12-14 reports held ("about 80 lines", three regions, one card, other survivors' hypotheses "appear nowhere in the three reports")

**Location:** `docs/working/research-2026-12-23-dd-trim-display-template.md:4`, `:10-13`, `:25`
**Type:** Staleness / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers main's step 4 and the three routed reports of 2026-12-14; does not extend to other old-text runs (see Claim 18).
**Legibility-target:** for-orchestrator-synthesis

Main's section runs from line 241 to 316. Each of the three reports has one hypothesis, inside the recommended card. Survivors were 4 of 12, 4 of 13 and 4 of 14.

**Evidence:** `workflows/divergent-design.md:241-316` at main, `S/fc1/716971cc/`

---

## Claim 7: The prior-art and failure-pattern searches (only record 036; FP-008 and FP-167)

**Location:** `docs/working/research-2026-12-23-dd-trim-display-template.md:24`, `:29-31`, `:83`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the output of the stated searches; does not cover synonyms.
**Legibility-target:** for-orchestrator-synthesis

Re-run: only `docs/decisions/036-cc-isolated-repo-split.md:90` matches ("survived to the scorecard at 5/5 hard"). The failure-pattern command returns lines 151 and 310 only.

**Evidence:** `docs/decisions/036-cc-isolated-repo-split.md:90`, `docs/failure-patterns.md:151`, `docs/failure-patterns.md:310`

---

## Claim 8: "Feature flags is in none of the five" and "A report stamp does not cover the workflow that `fixture_base` copies"

**Location:** `docs/working/research-2026-12-23-dd-trim-display-template.md:32-33`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the fixture text and the stamp contents; does not trace the harness's staleness check.
**Legibility-target:** for-orchestrator-synthesis

No fixture matches `feature.?flag`. The old-text and new-text runs have different workflow hashes but the same `skill`, `runner`, `fixture` and `harness` stamp lines.

**Evidence:** `test/skills/divergent-design/runner.bash:18-21`, `S/m1-old-1/`, `S/m1-new-1/`

---

## Claim 9: "Search for text that names the removed parts" and "nothing links to the old anchor"

**Location:** `docs/working/research-2026-12-23-dd-trim-display-template.md:85-95`
**Type:** Staleness
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the stated command plus my wider search for glyph, legend, banner and calibration wording; does not judge records left as history.
**Legibility-target:** for-orchestrator-synthesis

- Re-run: no hits in `skills/`, `guides/`, `hooks/`, `scripts/` or `global-instructions/`.
- The `test/` hits are as described. "Recommendation banner" there means the line that stays.
- I found no live reference left dangling. The old heading survives only in `runs/dd-cross-model-2026-07-30/prompt.md:607,819`, a past run's record.

**Evidence:** `test/skills/divergent-design-eval.bats:6`, `test/skills/divergent-design/expected-verdicts.bash:8`, `patterns/requesting-user-input.md:84`

---

## Claim 10: Dispatch 1's run facts ($1.58 against $1.47, CLI 2.1.358 against 2.1.347, text of 7f94ffec, "dd1 fails; dd2 to dd5 pass")

**Location:** `docs/working/research-2026-12-23-dd-trim-display-template.md:125-127`
**Type:** Configuration / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers cost, model, CLI, error flags, stamps and the eval result; does not establish why dd1 failed.
**Legibility-target:** for-orchestrator-synthesis

- The transcripts sum to 1.580767 and 1.469809 USD. All ten calls have `is_error` false.
- Of the shared stamp fields, only `harness` differs between the two sets.
- E2: dd1 `not ok`, the rest `ok`.

**Evidence:** E2, `S/fc1/d1.log`, `S/fc1/80358531/`, `S/fc1/716971cc/`

---

## Claim 11: The dispatch 1 comparison table, every cell

**Location:** `docs/working/research-2026-12-23-dd-trim-display-template.md:129-137`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers each cell against the reports at 80358531 and 716971cc; does not judge the picks' quality.
**Legibility-target:** for-orchestrator-synthesis

Read in full. For example, dd2 goes from 85% Path A to 80% Path C, and dd3 from 65% to 75%, both Path C. "SSE with a polling fallback" covers a change from long polling to 3-second polling as the fallback.

**Evidence:** `S/fc1/80358531/`, `S/fc1/716971cc/`

---

## Claim 12: "Every survivor now shows its hypothesis and what the stress test changed … dd2's hypotheses for [4] and [6] give no time window"; the soft count and cost breakdown are gone

**Location:** `docs/working/research-2026-12-23-dd-trim-display-template.md:139`, `:141`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers dd2 and dd3 of dispatch 1 against the 2026-12-14 reports; does not cover dd1.
**Legibility-target:** for-orchestrator-synthesis

The dd2 block (report lines 41-58) and the dd3 block (lines 47-68) show this for all five and all four survivors.

**Evidence:** `S/fc1/80358531/tc-dd2-date-library-moment-maintenance.report.md:41-58`, `S/fc1/80358531/tc-dd3-live-updates-proxy-strips-websockets.report.md:47-68`

---

## Claim 13: "Effort and downside per survivor appear only inside the printed questions entry"

**Location:** `docs/working/research-2026-12-23-dd-trim-display-template.md:140`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers where dispatch 1's dd1 report states effort and downside; the rest of the bullet (no comparison, no per-survivor hypothesis, no recommend line) holds.
**Legibility-target:** for-author

All four survivors are covered only in the questions entry (report `:158-163`). Two of them also have effort in the main answer:
- [5]: "a maintained Postgres-backed job library … Roughly 1–3 days of work." (`:28`)
- [3]: "write it yourself. It's one table and under 300 lines of code, roughly 3–5 days." (`:29`)

**Smallest correction:** "Effort and downside for all four survivors appear only inside the printed questions entry; the answer itself gives effort for two."

**Evidence:** `S/fc1/80358531/tc-dd1-job-queue-no-new-infra.report.md:28-29`, `S/fc1/80358531/tc-dd1-job-queue-no-new-infra.report.md:158-163`

---

## Claim 14: "whose lines asking for it are the same" / "the lines that ask for it did not change"

**Location:** `docs/working/research-2026-12-23-dd-trim-display-template.md:174`, `:143`
**Type:** Staleness
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the step-trail instructions in steps 1-3 on both texts; does not establish that the reworded context had no effect.
**Legibility-target:** for-author

The instructions themselves are the same. The main one, "**Console** — emit exactly one compact line per step as it completes", and the three format examples are unchanged. But two lines that ask for the trail were reworded around the instruction:
- **Intro (`:36`).** The bolded request is kept, and the sentences leading into it, about the structure gate and progressive disclosure, were cut to "scrutiny. So".
- **Step 3's console note (`:183`).** "the set that becomes the step-4 scorecard" became "the set step 4 compares".

The research doc says so itself at `:11`, where it lists "the output-discipline intro and step 3's console note" as places that named removed parts.

**Smallest correction:** "whose instructions for it are the same (only wording around them changed)", in both places.

**Evidence:** `workflows/divergent-design.md:36`, `workflows/divergent-design.md:39`, `workflows/divergent-design.md:183`, `docs/working/research-2026-12-23-dd-trim-display-template.md:11`

---

## Claim 15: "Written and committed before any of these runs"

**Location:** `docs/working/research-2026-12-23-dd-trim-display-template.md:153`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers recorded commit time against the first event of each transcript; does not rule out an unrecorded earlier run.
**Legibility-target:** for-orchestrator-synthesis

Commit 67c6e696 is at 13:10:47 -08:00 (21:10:47Z). The earliest transcript event is 21:10:52Z (new run 2).

**Evidence:** commit 67c6e696, `S/m1-new-2/`, `S/m1-old-1/`

---

## Claim 16: "from two scratch copies that differ only in `workflows/divergent-design.md`"

**Location:** `docs/working/research-2026-12-23-dd-trim-display-template.md:155`
**Type:** Configuration
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the number and contents of the run directories as they stand now; the "differ only in" part holds.
**Legibility-target:** for-author

There were six copies, one per run (`m1-old-1` to `m1-new-3`), holding two versions of the workflow. `diff -rq` against `m1-old-1` shows only the workflow file, plus each run's own log, report and transcript. The workflow hashes match 716971cc for the old copies and HEAD for the new ones.

**Smallest correction:** "from six scratch copies, one per run, that differ only in …".

**Evidence:** `S/m1-old-1/`, `S/m1-old-2/`, `S/m1-old-3/`, `S/m1-new-1/`, `S/m1-new-2/`, `S/m1-new-3/`

---

## Claim 17: "All six ran on 2026-12-24 with CLI 2.1.358 and claude-opus-5-5, ended without an error, and cost $2.84 in total"

**Location:** `docs/working/research-2026-12-23-dd-trim-display-template.md:162`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the six transcripts' init and result records; "None was replaced" is checked only as far as one log with `rc 0` in the run logs I read.
**Legibility-target:** for-orchestrator-synthesis

The sum is 2.8418826 USD. All six show 2.1.358, `claude-opus-5-5`, `is_error` false and subtype `success`.

**Evidence:** `S/m1-old-1/`, `S/m1-new-1/` and the other four run directories

---

## Claim 18: "old 1 | … | no, recommended only" (column "Hypothesis for every survivor")

**Location:** `docs/working/research-2026-12-23-dd-trim-display-template.md:166`
**Type:** Reference
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the old run 1 cell only; the same cell for old 2 and old 3 is right.
**Legibility-target:** for-author

The rule committed before the runs scopes the check to the final message: "Does the final message hold the decision block … Also recorded: the step trail, a hypothesis for every survivor" (`:156`). Old run 1's final message prints one for each of its four survivors. [3] is in the card (`:42-45`). The other three are in the printed working doc:

> "**Step 4 – hypotheses for the other survivors.**
> - [5]: "If chosen, live in ≤3 days with the same outcomes as [3]. Counter-evidence = …"
> - [4]: "If chosen, p95 under 5 s. Counter-evidence = …"
> - [11]: "If chosen, same outcomes as [3]. Counter-evidence = …""
> (old run 1 report `:115-118`)

What is true is narrower: its **block** shows only the recommended option's hypothesis. These three are also short forms, and [4] and [11] have no time window, the same weak spot `:177` reports for new runs 2 and 3.

The rule's outcome does not depend on this column, so "not worse" stands. The contrast in this column is weaker than shown.

**Smallest correction:** change the cell to "in the block, recommended only; the other three in the printed working doc, in short forms". Or rename the column "Hypothesis for every survivor, in the block", which makes all six cells right.

**Evidence:** `S/m1-old-1/test/skills/divergent-design/output/tc-dd1-job-queue-no-new-infra.report.md:42-45`, `S/m1-old-1/test/skills/divergent-design/output/tc-dd1-job-queue-no-new-infra.report.md:115-118`, `docs/working/research-2026-12-23-dd-trim-display-template.md:156`

---

## Claim 19: Every other cell of the six-run table

**Location:** `docs/working/research-2026-12-23-dd-trim-display-template.md:164-171`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers block, trail, fixture check, pick and confidence for all six, and hypotheses for the other five; does not judge block quality.
**Legibility-target:** for-orchestrator-synthesis

All six reports read in full. E3: only old 3 fails, on the missing `step 1 +diverge`. Picks and confidences match each `▶ recommend` line (90, 75, 85, 85, 75, 85).

**Evidence:** E3, `S/fc1/six.log`

---

## Claim 20: The bullets under the table: "three of three", "three of four", "In the three new-text runs it follows the opening answer", "two of the three old-text runs", the quoted short hypothesis

**Location:** `docs/working/research-2026-12-23-dd-trim-display-template.md:173`, `:175-177`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers counts, positions and the quote; the "lines asking for it" part of `:174` is Claim 14.
**Legibility-target:** for-orchestrator-synthesis

- Old runs 2 and 3 print the block after the working doc; old run 1 prints it before.
- The quoted form is new run 2's [12] and [11] (`:43`, `:45`). New run 3 shortens differently: "[2] p95 ≤ 45 s; counter-evidence would be …" (`:36`).
- The hypothesis form at the top of step 4 (`workflows/divergent-design.md:203`) is unchanged.

**Evidence:** `S/m1-new-2/test/skills/divergent-design/output/tc-dd1-job-queue-no-new-infra.report.md:40-46`, `S/m1-new-3/test/skills/divergent-design/output/tc-dd1-job-queue-no-new-infra.report.md:29-37`

---

## Claim 21: "The committed dd1 report is new run 1 … The dd2 to dd5 reports are dispatch 1's: the workflow text has not changed since"

**Location:** `docs/working/research-2026-12-23-dd-trim-display-template.md:179`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers file identity and the workflow hash; does not cover other harness changes.
**Legibility-target:** for-orchestrator-synthesis

`cmp` finds the committed dd1 report and transcript identical to `m1-new-1`'s. The workflow has the same hash at 7f94ffec, 80358531 and HEAD.

**Evidence:** `OUT/tc-dd1-job-queue-no-new-infra.report.md`, `S/m1-new-1/`

---

## Claim 22: "missing in one of four dd1 runs on the new text and none of three on the old text under the same CLI"

**Location:** `docs/working/research-2026-12-23-dd-trim-display-template.md:185`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the block, not the fixture check; does not establish a cause.
**Legibility-target:** for-orchestrator-synthesis

Dispatch 1's report has no block. The other six have one. "Q-525's option 2" also matches the archived question on main.

**Evidence:** `S/fc1/80358531/tc-dd1-job-queue-no-new-infra.report.md`, `docs/working/questions-archive.md:17839-17857` at main

---

## Claim 23: The changed lines of the pattern doc ("matrix row"; "the static decision block carries the comparison data on every path … `preview` repeats one option's part of it")

**Location:** `patterns/requesting-user-input.md:88`, `:93`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with step 4's Paths A, B and C; does not check the `AskUserQuestion` tool's behaviour.
**Legibility-target:** for-orchestrator-synthesis

This matches "The `preview` repeats the block and never holds anything the block lacks" (`workflows/divergent-design.md:294`). Paths A and C both show the block and never prompt.

**Evidence:** `workflows/divergent-design.md:278-303`

---

## Claim 24: Step 4's internal references resolve, and every field a later step reads is on the list

**Location:** `workflows/divergent-design.md:36-50`, `:183`, `:205-220`, `:245-305`, `:370-380`, `:398`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers references among step 4, its closing checklist, step 5 and the variants; does not establish that a model follows them.
**Legibility-target:** for-orchestrator-synthesis

- "defined under `#### Decision` below": defined at `:305`.
- "the option's step-1 ID": step 1 numbers the candidates (`:75`).
- "the same order as the block": recommended first, then preference (`:248`), which the four-option cap needs (`:297`).
- "Path B's question reuses both, and step 5's record reuses the moves": `:292-293` and `:398`.
- Path B's and Path C's fields (decision line, effort, risk, coverage, downside, hypothesis, stress test) are all on the list.
- The self-eval still records the division of labour that `:207` cites (self-eval `:16`).
- `matrix-analysis`'s scale, `?` rating, Stage 1 Step 4 and default path all exist.

**Evidence:** `workflows/divergent-design.md:245-305`, `docs/reviews/self-eval-divergent-design.md:16`, `skills/matrix-analysis/SKILL.md:102`, `skills/matrix-analysis/SKILL.md:121`, `skills/matrix-analysis/SKILL.md:301`, `skills/matrix-analysis/SKILL.md:330`

---

## Claim 25: The step 4 example follows the rules around it

**Location:** `workflows/divergent-design.md:254-274`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers hypothesis form, coverage format, closeness and the recommendation line; the example names one move for [2] and [7], so it does not itself show the 2-4 moves per option that `:239` asks to be applied.
**Legibility-target:** for-orchestrator-synthesis

- All three hypotheses use "If we choose this, we expect … within …; counter-evidence would be …".
- The choice is not close by `:305`: [7] differs from [2] on effort and risk, and [4] differs on risk and coverage at least. So leaving out the runner-up is right.
- 85% fits Path A.

**Evidence:** `workflows/divergent-design.md:203`, `workflows/divergent-design.md:247-250`, `workflows/divergent-design.md:305`

---

## Claim 26: "the evidence for the trim has one surviving option per fixture"

**Location:** commit 064f4614, message Notes
**Type:** Reference
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the wording read as the workflow's own survivor count; it does match the looser use in the brief and the baseline doc.
**Legibility-target:** for-author

The research doc now says: "It is not the workflow's own survivor count: the old skill-arm reports each kept four of 12 to 14 candidates after step 3" (`:25`). The previous pass recorded this as A4, accepted because the message cannot be edited.

**Smallest correction:** none needed; the research doc holds the exact account.

**Evidence:** `docs/working/research-2026-12-23-dd-trim-display-template.md:25`, `docs/reviews/code-review-rubric-2026-12-23-dd-trim-display-template.md` (row A4)

---

## Claim 27: The other factual statements in the commit messages, including both size counts

**Location:** commits 064f4614 (rest), 7f94ffec, 80358531, 89259c63, 67c6e696, 768c3193
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers sizes, run results, rubric row references and before/after statements; does not cover cost forecasts or confidence levels.
**Legibility-target:** for-orchestrator-synthesis

- Size: numstat is 54+97=151 in `workflows/` and 2+2=4 in `patterns/`, so 155 is right.
- 768c3193: all six show the block, and the one failure is on the old text with no trail (E3).
- 80358531 and 89259c63: dd1 has neither trail nor block, and four of five pass (E2).
- 7f94ffec: the restored fields and the rubric rows it names match.

**Evidence:** E2, E3, `S/fc1/d1.log`, `S/fc1/six.log`, `docs/reviews/code-review-rubric-2026-12-23-dd-trim-display-template.md`

---

## Claims Requiring Attention

### Incorrect
- **Claim 4** (`docs/reviews/self-eval-divergent-design.md:63`, repeated at research doc `:190`): a committed use of the calibration section exists in `docs/working/dd-015-step4-isolation-mechanism.md:175-177`. Cite it, and reword the question at self-eval `:66`.
- **Claim 18** (`docs/working/research-2026-12-23-dd-trim-display-template.md:166`): old run 1 prints a hypothesis for all four survivors, three of them in the working doc. Fix the cell, or add "in the block" to the column name.
- **Claim 26** (commit 064f4614): already accepted as A4; no action.

### Stale
None.

### Mostly Accurate
- **Claim 2** (`docs/reviews/self-eval-divergent-design.md:17`): add "under the same CLI" to "one of three on the old", or say one of four on each text.
- **Claim 13** (`docs/working/research-2026-12-23-dd-trim-display-template.md:140`): the answer itself also gives effort for two survivors.
- **Claim 14** (`docs/working/research-2026-12-23-dd-trim-display-template.md:174`, `:143`): the instructions are the same, but wording around two of them changed.
- **Claim 16** (`docs/working/research-2026-12-23-dd-trim-display-template.md:155`): six scratch copies, not two.

### Unverifiable
None.

## Goal-Alignment Note

- **Success criterion:** "a complete report in the code-fact-check format, returned in your final message."
- **Answered:** All nine items under "Claims that particularly need checking". No reference is left dangling, and step 4, its example and the pattern doc agree with each other. The measurement was committed before the runs, and its rule gives the stated result.
- **Out of scope:** Why dispatch 1's dd1 run had no block; whether the trim is a good idea; the previous pass's review records; places in step 4 that were already unclear on main. I changed nothing in the repo. My working files are in `S/fc1`.
- **Escalate:** Claim 4 first, because the self-eval puts a question to the owner on a false premise. Claim 18 second, because it overstates the old/new contrast in the table that supports the merge. Both are doc-only edits and neither changes the measurement's outcome.
