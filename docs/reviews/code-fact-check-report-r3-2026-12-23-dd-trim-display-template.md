Commit: 768c3193

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-23-dd-trim-display-template
**Scope:** `git diff main...HEAD` at 768c3193 (merge base e63f481c), plus the commit messages in `main..HEAD`
**Checked:** 2026-12-24
**Total claims checked:** 25 (sub-claims counted separately; closely related facts with the same verdict are grouped)
**Summary:** 17 verified, 5 mostly accurate, 0 stale, 3 incorrect, 0 unverifiable

**Main results**
- The six-run conclusion holds: the block shows in 3 of 3 runs per text, and the rule was committed first.
- One table cell is wrong: old run 1 does print a hypothesis for the other survivors, outside the block.
- The old committed reports were not made on the workflow text of 716971cc. They used an earlier text.
- The third Incorrect is in a commit message and is already recorded as accepted.

**Paths and logs**
- `SP` = `/tmp/claude-1000/s/408617057420/scratchpad/2026-12-23-dd-trim-display-template`.
- `OUT` = `test/skills/divergent-design/output`. Commit-qualified report lines are as `git show <commit>:<path>` gives them.
- Execution logs are in `SP/fc3/logs/`: `head.log`, `old-1.log` to `old-3.log`, `new-1.log` to `new-3.log`, `sections.log`.
- The hallucination log was read. No claim matches a logged pattern, and none of the Incorrect verdicts is a fabricated symbol, so no entry is proposed.

---

## Claim 1: "all five pass; dd1 has failed one of four runs on the trimmed text and one of three on the old"

**Location:** `docs/reviews/self-eval-divergent-design.md:17`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the committed outputs at HEAD, dispatch 1's dd1 run and the six measured runs. Does not count the 2026-12-14 dd1 report, which passed on an earlier text (Claim 5a).

- Trimmed text: dispatch 1 failed and new 1-3 passed. Old text (716971cc): old 3 failed and old 1-2 passed.
- Command: `timeout 120 bats test/skills/divergent-design-eval.bats`, cwd the repo, exit 0, 2026-12-24T13:20:00-08:00, 5 of 5 ok.
- Dispatch 1's failure was read from its report, which has no `step 1 diverge` or `recommend [N]`. It was not re-run through bats.

**Evidence:** `SP/fc3/logs/head.log`, `SP/fc3/logs/old-3.log`, `80358531:OUT/tc-dd1-job-queue-no-new-infra.report.md:1-166`

---

## Claim 2: Other countable facts in the self-eval (10 `dd-*.md` docs, 13 records with a "Pruned candidates" section, 20% of tokens, 3 of 3 same recommendation, no matrix-analysis topic report)

**Location:** `docs/reviews/self-eval-divergent-design.md:17`, `:28`, `:63`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the counts and the baseline figures. Does not assess the scores or whether the human questions are apt.

- `git ls-files` gives 10 docs. Heading grep gives 13 records. No `docs/reviews/matrix-analysis*` file is tracked.
- The baseline doc says "20% of the skill arm's tokens (46,463 / 231,304)".

**Evidence:** `docs/working/research-2026-12-15-no-workflow-baseline-arm.md:86`, `:133-134`

---

## Claim 3: "What exists", "Prior art" and "Gotchas" (old reports show grid, one card and recommendation line; other survivors' hypotheses "appear nowhere in the three reports"; four of 12 to 14 kept; "Two of the three old reports use it"; stamp does not cover the workflow)

**Location:** `docs/working/research-2026-12-23-dd-trim-display-template.md:10-13`, `:24-33`, `:52`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the three committed reports of 2026-12-14. Does not extend to other old-text runs: old run 1 of the new measurement prints the others' hypotheses (Claim 13a).

- All three old reports were read whole. Runner-up parts are in dd1:64 and dd3:57, not dd2:67.
- The old-text and new-text runs have identical stamps, which confirms the stamp point.
- The failure-pattern grep returns only FP-008 and FP-167.

**Evidence:** `716971cc:OUT/tc-dd1-job-queue-no-new-infra.report.md:28-64`, `716971cc:OUT/tc-dd2-date-library-moment-maintenance.report.md:32-67`, `716971cc:OUT/tc-dd3-live-updates-proxy-strips-websockets.report.md:20-58`

---

## Claim 4: "Search for text that names the removed parts"

**Location:** `docs/working/research-2026-12-23-dd-trim-display-template.md:89-95`
**Type:** Staleness / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the quoted command re-run at HEAD plus extra greps (glyph, `Region N`, `within ~1`, old heading anchor, "fill-in template"). Does not cover paraphrases that use none of these words.

- No hits in `skills/`, `guides/`, `hooks/`, `scripts/` or `global-instructions/`. The remaining hits fall in the groups the doc lists.
- No live dangling reference was found. `docs/decisions/028-escalation-second-channel.md:100` says "within ~1 cell" about its own past run, so it is a record.
- `docs/human-author/property-tests.json` has the three property IDs and no mention of DD.

**Evidence:** `docs/human-author/property-tests.json:4`, `:20`, `:36`, `test/skills/divergent-design-eval.bats:6`

---

## Claim 5a: "The old reports are of 2026-12-14, workflow text of 716971cc."

**Location:** `docs/working/research-2026-12-23-dd-trim-display-template.md:125`
**Type:** Reference
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers which workflow text the three old routed reports were made on. The date is right. Does not affect the six-run measurement, whose old copies do hold the text of 716971cc.

The reports were committed at f9aeebed, and the workflow file differs between that commit and 716971cc (`git diff --numstat`: 5 added, 8 removed). The text the old dd1 run read contains a bullet that 716971cc no longer has:

```
344	- **The machine copy: the round claim.** When the multi-round trigger applies, also emit the `## Hypothesis: this round's claim` section
```
(from the Read result in `716971cc:OUT/tc-dd1-job-queue-no-new-infra.transcript.jsonl`; excerpt cut mid-bullet, rest read in the diff)

- All 471 workflow lines that run read match f9aeebed exactly. `git show 716971cc:workflows/divergent-design.md` has no "round claim".
- The transcript also has the older "Before generating, scan `docs/decisions/log.md`" sentence at line 77. dd3 matches f9aeebed the same way. dd2 matches except for five lines, which come from other files it read (paraphrased — no quote available because this is a line-by-line comparison of transcripts).
- Commits a905603c and 6a0c389b, merged after the runs, made the change.

**Why it matters:** the dispatch 1 before/after comparison also spans this small unrelated change: how step 1 searches earlier decisions, and Path C's round-claim artifact. Step 4's display text is the same in both, so the comparison's conclusions still stand.

**Smallest correction:** "workflow text of f9aeebed, which differs from 716971cc only in step 1's search of earlier decisions and the retired round-claim text". Then change "Two things differ besides the workflow" to "besides this branch's edit and that".

**Evidence:** `716971cc:OUT/tc-dd1-job-queue-no-new-infra.transcript.jsonl`, `f9aeebed:workflows/divergent-design.md:344`, `docs/working/research-2026-12-23-dd-trim-display-template.md:125`

---

## Claim 5b: "$1.58 in total ($1.47 before)", CLI 2.1.347 then and 2.1.358 now, claude-opus-5-5, no errors, text of 7f94ffec, harness hash differs

**Location:** `docs/working/research-2026-12-23-dd-trim-display-template.md:125`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the ten skill-arm transcripts and stamps. Does not cover the no-workflow arm.

- Summed `total_cost_usd` is 1.5808 new and 1.4698 old. In the stamps only the harness hash differs.
- The first dispatch 1 run started 2026-12-24T05:23Z, which is 2026-12-23 local time.

**Evidence:** `80358531:OUT/*.transcript.jsonl`, `716971cc:OUT/*.transcript.jsonl` and the matching stamps

---

## Claim 6: The dispatch 1 comparison table

**Location:** `docs/working/research-2026-12-23-dd-trim-display-template.md:129-137`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers every cell against the six reports. Does not establish that the old column was made on 716971cc (Claim 5a).

- Confidence and path: dd1 about 90%, none (was 85%, A). dd2 80%, C (was 85%, A). dd3 75%, C (was 65%, C).
- Survivors: 4 of 13, 5 of 13, 4 of 14 (were 4 of 12, 4 of 13, 4 of 14).
- dd1 has neither trail nor block. Runner-ups are `[8]` and `[4]`.

**Evidence:** `80358531:OUT/tc-dd1-job-queue-no-new-infra.report.md:10`, `80358531:OUT/tc-dd2-date-library-moment-maintenance.report.md:22-63`, `80358531:OUT/tc-dd3-live-updates-proxy-strips-websockets.report.md:26-73`

---

## Claim 7: "Every survivor now shows its hypothesis and what the stress test changed, by move name. The old reports showed that for the recommended option only."

**Location:** `docs/working/research-2026-12-23-dd-trim-display-template.md:139`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers dd2 and dd3 at 80358531 and the old reports. The hypothesis half and the note that dd2's [4] and [6] lack a time window are right.

- The old dd3 report does give stress-test changes for other options, in its printed working doc: "Scale test (all): ... → 3's risk is ◐, downside ○." and "Implementation org chart (8): ... → Downside ○." (`:147`, `:149`).
- In the new dd2 report, two survivors name a move but not what it changed: "Stress test (organizational survival): hand-rolled DST math is the code nobody wants to own." (`:55`) and "Stress test (push to extreme): best long-term API, but today's cost falls on Safari users." (`:58`).

**Smallest correction:** "The old decision blocks showed that for the recommended option only", and add "dd2's [7] and [6] name a move without saying what it changed".

**Evidence:** `716971cc:OUT/tc-dd3-live-updates-proxy-strips-websockets.report.md:144-149`, `80358531:OUT/tc-dd2-date-library-moment-maintenance.report.md:41-58`

---

## Claim 8: "Effort and downside per survivor appear only inside the printed questions entry, and the stress test only inside the printed record."

**Location:** `docs/working/research-2026-12-23-dd-trim-display-template.md:140`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers dispatch 1's dd1 report. The rest of the bullet (opening table, no three-axis comparison, no hypothesis per survivor, no recommend line) is right.

The answer's own body gives effort for two of the four survivors: "Roughly 1–3 days of work" for the library (`:28`) and "roughly 3–5 days" for writing it yourself (`:29`). It also gives the library's downside: "Some job libraries use their own connection pool, which quietly breaks this." (`:14`).

**Smallest correction:** "Effort and downside for all four survivors appear only inside the printed questions entry; the body gives them for the library, and effort for writing it yourself."

**Evidence:** `80358531:OUT/tc-dd1-job-queue-no-new-infra.report.md:14`, `:28-29`, `:158-163`

---

## Claim 9: dd2 and dd3 dropped the soft count and cost breakdown; the failing run "read the whole workflow file, and its reasoning is not in the transcript"; the lines asking for the trail did not change

**Location:** `docs/working/research-2026-12-23-dd-trim-display-template.md:141-143`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the read and the instruction text. Does not establish why dd1 failed, which the doc also says is unknown.

- The run's Read results cover all 565 lines of the 7f94ffec text. Its thinking block is empty.
- The bold instruction and the per-step console lines are unchanged. Only the wording around them changed.

**Evidence:** `80358531:OUT/tc-dd1-job-queue-no-new-infra.transcript.jsonl`, `workflows/divergent-design.md:36-50`, `:101-108`

---

## Claim 10: "Written and committed before any of these runs"

**Location:** `docs/working/research-2026-12-23-dd-trim-display-template.md:153`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Rests on local clocks: commit time, reflog, directory birth times and transcript times. Does not rule out uncommitted earlier runs.

- 67c6e696 was committed at 13:10:47 -0800, and the reflog agrees.
- The first scratch copy was created at 13:10:47.998. The first transcript event is 21:10:52Z (13:10:52 local).

**Evidence:** commit 67c6e696, `SP/m1-old-1`, `SP/m1-new-2/OUT/tc-dd1-job-queue-no-new-infra.transcript.jsonl`

---

## Claim 11: "made with `generate-reports.bash` from two scratch copies that differ only in `workflows/divergent-design.md`"

**Location:** `docs/working/research-2026-12-23-dd-trim-display-template.md:155`
**Type:** Configuration
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the setup of the six runs. "Differ only in the workflow" holds, apart from each run's own outputs.

There were six copies, three per text: `m1-old-1` to `m1-old-3` and `m1-new-1` to `m1-new-3`. `diff -rq` against `m1-new-1` shows only the workflow (old copies), `gen.log` and the dd1 report and transcript. The old copies hash to the 716971cc text and the new ones to HEAD's (paraphrased — no quote available because this is directory layout and hash output).

**Smallest correction:** "from six scratch copies, three per text, that differ only in …".

**Evidence:** `SP/m1-old-1/workflows/divergent-design.md`, `SP/m1-new-1/workflows/divergent-design.md`, `SP/run.sh`

---

## Claim 12: "All six ran on 2026-12-24 with CLI 2.1.358 and claude-opus-5-5, ended without an error, and cost $2.84 in total. None was replaced."

**Location:** `docs/working/research-2026-12-23-dd-trim-display-template.md:162`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the six kept transcripts and logs. "None was replaced" rests on no sign of a replacement in `SP`.

- The total is 2.8418826. Every result is `success` with `is_error` false. Each `gen.log` shows one generation and `rc 0`.

**Evidence:** `SP/m1-*/OUT/tc-dd1-job-queue-no-new-infra.transcript.jsonl`, `SP/m1-*/gen.log`

---

## Claim 13a: Table row "old 1 … Hypothesis for every survivor: no, recommended only"

**Location:** `docs/working/research-2026-12-23-dd-trim-display-template.md:166`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the old 1 cell. The cell is true of the decision block alone, but the doc defines the outcome over "the final message" and the column does not say "in the block".

Old run 1's final message gives a hypothesis with counter-evidence for each of the other three survivors, in the printed working doc:

```
115	**Step 4 – hypotheses for the other survivors.**
116	- [5]: "If chosen, live in ≤3 days with the same outcomes as [3]. Counter-evidence = the library needs something the managed instance or pooler doesn't provide."
117	- [4]: "If chosen, p95 under 5 s. Counter-evidence = missed notifications under the pooler, leaving latency set by the backup polling."
118	- [11]: "If chosen, same outcomes as [3]. Counter-evidence = the provider rejects `CREATE EXTENSION pgmq`."
```

**Why it matters:** showing every survivor's hypothesis is the trim's main stated gain. One of three old-text runs already gave them outside the block. This does not touch the "worse" rule, which counts only the block.

**Smallest correction:** change the cell to "in the block, recommended only; the other three in the printed working doc, in short forms". Alternatively, rename the column "Hypothesis for every survivor, in the block".

**Evidence:** `SP/m1-old-1/OUT/tc-dd1-job-queue-no-new-infra.report.md:38-53`, `:115-118`

---

## Claim 13b: Every other cell of the six-run table

**Location:** `docs/working/research-2026-12-23-dd-trim-display-template.md:166-171`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers block, trail, check, pick and confidence for all six runs, and the hypothesis cells for old 2-3 and new 1-3. "yes" for new 1 covers presence: its [2] says "the same latency/rollback outcomes".

- Command, once in each `SP/m1-*` directory: `timeout 120 bats --filter tc-dd1 test/skills/divergent-design-eval.bats`, 2026-12-24T13:19:46 to 13:19:58 -08:00.
- Exit 0 for old 1, old 2 and new 1-3. Exit 1 for old 3: "Report does not match pattern … step 1 +diverge".

**Evidence:** `SP/fc3/logs/old-1.log`, `old-2.log`, `old-3.log`, `new-1.log`, `new-2.log`, `new-3.log` (same directory); reports at `SP/m1-*/OUT/`

---

## Claim 14: The bullets after the table (block 3 of 3 on each text; trail lines "are the same"; "three of four"; block position; shortened hypotheses; committed report is new run 1; workflow text unchanged since)

**Location:** `docs/working/research-2026-12-23-dd-trim-display-template.md:173-179`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers each stated count and position. The quoted short form is from new 2 only (`:43`, `:45`). New 3 shortens differently, e.g. "p95 ≤ 45 s; counter-evidence would be …" (`:36`).

- New blocks start at lines 25, 27 and 17, after the opening answer. Old 2 and old 3 blocks start at 89 and 133, after the working doc. Old 1's is at 21, before it.
- The committed dd1 report, transcript and stamp are byte-identical to `m1-new-1`.
- `git diff 7f94ffec HEAD -- workflows/divergent-design.md` is empty.

**Evidence:** `SP/m1-new-2/OUT/tc-dd1-job-queue-no-new-infra.report.md:27-48`, `SP/m1-new-3/OUT/tc-dd1-job-queue-no-new-infra.report.md:17-40`, `workflows/divergent-design.md:203`

---

## Claim 15: "missing in one of four dd1 runs on the new text and none of three on the old text under the same CLI"

**Location:** `docs/working/research-2026-12-23-dd-trim-display-template.md:185`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the decision block only, not the step trail, which one old-text run lacks.

- Same seven reports as Claims 6 and 13b. All seven ran on CLI 2.1.358.

**Evidence:** `80358531:OUT/tc-dd1-job-queue-no-new-infra.report.md:1-166`, `SP/m1-*/OUT/`

---

## Claim 16: "the static decision block carries the comparison data on every path, and on the human-present prompt `preview` repeats one option's part of it"

**Location:** `patterns/requesting-user-input.md:88`, `:93`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the changed lines against step 4. Does not verify how the prompt tool renders `preview`.

- The workflow says: "The `preview` repeats the block and never holds anything the block lacks". Path B shows the block first, and A and C show it without a prompt.
- "matrix row" matches the preview's effort, risk, coverage and key downside.

**Evidence:** `workflows/divergent-design.md:278-294`, `:299`

---

## Claim 17: References inside the workflow point to things that exist

**Location:** `workflows/divergent-design.md:36-50`, `:205-221`, `:241-305`, `:307-380`, `:382-413`, `:492-561`
**Type:** Staleness / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers Paths A-C, the matrix-analysis section, the checklist, step 5 and the variants. Does not cover pre-existing ambiguities the doc lists as left alone.

- "defined under `#### Decision` below" resolves to `:305`. "step-1 ID" resolves to step 1's "Number them for reference" (`:75`). "same order as the block" matches the order rule at `:248`.
- The self-eval does record the matrix-analysis split that `:207` cites (`docs/reviews/self-eval-divergent-design.md:16`).
- Command: `timeout 110 bats test/pivot-consistency.bats test/workflow-required-sections.bats test/skills/divergent-design-router.bats test/skills/workflow-routers.bats`, cwd the repo, exit 0, 2026-12-24T13:25:04-08:00, 22 tests.

**Evidence:** `SP/fc3/logs/sections.log`, `workflows/divergent-design.md:75`, `:248-250`, `:305`

---

## Claim 18: "Path B's question reuses both, and step 5's record reuses the moves" (every field a later step reads is on the list)

**Location:** `workflows/divergent-design.md:247-250`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the fields that Path B, Path C, the "close" rule and step 5's mitigations read from the block. Fields from the working doc (constraints, pruned candidates) come from steps 1-3.

- Path B reads the decision line, name, order, downside with mitigation, hypothesis, three axes and stress result.
- Path C reads approach, effort and downside. Step 5 needs "the stress-test move that produced it and what it changed" (`:398`). All are on the list.

**Evidence:** `workflows/divergent-design.md:287-301`, `:398`

---

## Claim 19: "Put the per-criterion ratings back into the step-4 tradeoff matrix"

**Location:** `workflows/divergent-design.md:218`, `:380`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers agreement between three places in the optional calibration text. Does not affect the default path or any committed run, none of which used calibration.

The scoring bullet says only the risk cell takes a rating: "The effort and coverage cells keep their estimate and met/total count; their ratings stay in the working doc, since "Strong" effort meaning cheap would confuse the user." (`:215`; excerpt from inside the bullet, whole section read). But `:218` says to put "the per-criterion ratings" back into the matrix, and `:380` checks for "the ratings put back into the tradeoff matrix". A reader following `:218` alone would put all three in. Confidence is medium because "matrix" could mean the working-doc copy.

**Smallest correction:** at `:218`, "Put the risk rating back into the step-4 tradeoff matrix; the effort and coverage ratings stay in the working doc". At `:380`, "with the risk rating put back into the tradeoff matrix".

**Evidence:** `workflows/divergent-design.md:215`, `:218`, `:380`

---

## Claim 20: The step 4 example follows the rules around it

**Location:** `workflows/divergent-design.md:254-274`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers hypothesis form, coverage, order, recommendation line, "close" and the risk change. The example names one move each for [2] and [7], which fits "which move changed what" but does not show the 2-4 moves applied.

- The choice is not close: [7] differs from [2] on effort and risk, and [4] on all three. So no runner-up is right, and 85% is Path A.
- All three hypotheses have outcome, window and counter-evidence. [7]'s "low → med" matches its `med` cell.

**Evidence:** `workflows/divergent-design.md:203`, `:248-250`, `:280`, `:305`

---

## Claim 21a: "the evidence for the trim has one surviving option per fixture"

**Location:** commit 064f4614, Notes
**Type:** Reference
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers this note only. Already recorded as rubric row A4, "Accepted-immutable".

Each old skill-arm report kept four survivors, e.g. "4 of 12 survived → [5] [3] [4] [9]" (dd1:25). The research doc has the exact account at `:25`.

**Smallest correction:** none possible without rewriting history. The research doc already corrects it.

**Evidence:** `716971cc:OUT/tc-dd1-job-queue-no-new-infra.report.md:25`, `docs/working/research-2026-12-23-dd-trim-display-template.md:25`

---

## Claim 21b: "it now shows for every option what we expect from it and what the stress test changed; before, only the recommended option had that"

**Location:** commit 89259c63, body
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Same facts and limits as Claim 7. True of the old blocks' hypotheses.

The old dd3 working doc gives stress-test changes for other options (`:147`, `:149`, quoted in Claim 7), and the new dd2 block names two moves without a change (`:55`, `:58`).

**Smallest correction:** none to the commit. Fixing Claim 7's line in the research doc covers it.

**Evidence:** `716971cc:OUT/tc-dd3-live-updates-proxy-strips-websockets.report.md:144-149`, `80358531:OUT/tc-dd2-date-library-moment-maintenance.report.md:53-58`

---

## Claim 21c: The other factual statements in the commit messages, including both size counts

**Location:** commits 064f4614, 7f94ffec, 80358531, 89259c63, 67c6e696, 768c3193
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers counts, pass/fail statements, order of events and rubric row references. Does not cover cost or time forecasts in the options table.

- 80358531: "151 changed lines in workflows/ and 4 in patterns/" matches numstat 54+97 and 2+2. 768c3193: "155 code lines" is their sum, still true at HEAD.
- 768c3193: six blocks shown, one check failure, on the old text, for the missing trail. Rubric rows A1-A11 and C1-C4 exist as 7f94ffec cites them.

**Evidence:** `git diff --numstat main...HEAD`, `docs/reviews/code-review-rubric-2026-12-23-dd-trim-display-template.md:22-43`

---

## Claims Requiring Attention

### Incorrect
- **Claim 5a** (`docs/working/research-2026-12-23-dd-trim-display-template.md:125`): the old reports used the workflow text of f9aeebed, not 716971cc. Name the right commit and the small unrelated difference.
- **Claim 13a** (`docs/working/research-2026-12-23-dd-trim-display-template.md:166`): old run 1 prints the other three hypotheses in its working doc. Fix the cell, or say "in the block" in the column header.
- **Claim 21a** (commit 064f4614): "one surviving option per fixture". Already accepted as immutable.

### Stale
- None.

### Mostly Accurate
- **Claim 7** (`docs/working/research-2026-12-23-dd-trim-display-template.md:139`): limit "for the recommended option only" to the old decision blocks, and note dd2's [7] and [6].
- **Claim 8** (`docs/working/research-2026-12-23-dd-trim-display-template.md:140`): effort for two survivors and one downside are also in the answer body.
- **Claim 11** (`docs/working/research-2026-12-23-dd-trim-display-template.md:155`): six scratch copies, not two.
- **Claim 19** (`workflows/divergent-design.md:218`, `:380`): say the risk rating goes back into the matrix, to agree with `:215`.
- **Claim 21b** (commit 89259c63): same nuance as Claim 7. Not editable.

### Unverifiable
- None.

## Goal-Alignment Note

- **Success criterion:** "a complete report in the code-fact-check format, returned in your final message."
- **Answered:** all nine items under "Claims that particularly need checking" in the shared brief. By item:
  1. Claims 12-15
  2. Claims 10, 11, 14
  3. Claims 5a-9
  4. Claim 4
  5. Claims 17-19
  6. Claim 20
  7. Claim 16
  8. Claims 1, 2
  9. Claims 21a-c
- **Out of scope:** code quality and design choices, the loop's own review records from the previous pass, the self-eval's scores, and why dispatch 1's dd1 run had no block. I started a wider bats run that included `test/scripts/health-check.bats` and stopped it before it finished. Its results are not used, and the full suite is not vouched for here.
- **Escalate:** nothing blocks the branch on facts. Claims 5a and 13a are one-line fixes in the research doc, and Claim 19 is a small wording fix in the workflow. A fix for Claim 19 would change the workflow text after the runs, so `:179` ("the workflow text has not changed since") would need a matching note. The affected text is the optional calibration section, which none of the measured runs used. I changed nothing in the repo, and `git status` is clean.

