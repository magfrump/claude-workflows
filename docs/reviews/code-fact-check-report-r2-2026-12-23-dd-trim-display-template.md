Commit: 768c3193

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-23-dd-trim-display-template (feat/dd-trim-display-template)
**Scope:** `git diff main...HEAD` at 768c3193 (merge base e63f481c), including commit messages and the six dd1 run directories
**Checked:** 2026-12-24
**Total claims checked:** 27 (claim 17 is split into a and b)
**Summary:** 17 verified, 6 mostly accurate, 0 stale, 4 incorrect, 0 unverifiable

Short names used below:
- `RD` is `docs/working/research-2026-12-23-dd-trim-display-template.md`.
- `SE` is `docs/reviews/self-eval-divergent-design.md`.
- `WF` is `workflows/divergent-design.md`.
- `S` is `/tmp/claude-1000/s/408617057420/scratchpad/2026-12-23-dd-trim-display-template`.
- `m1-X report` is `S/m1-X/test/skills/divergent-design/output/tc-dd1-job-queue-no-new-infra.report.md`.

I read `docs/reviews/hallucination-patterns.md`. No claim matches a logged pattern.

**Execution provenance (used by claims 2, 10, 17a and 25).** Logs are in my scratch directory because the brief allows no repo writes.

| Run | Command | cwd | Result | Log |
|---|---|---|---|---|
| E1 | `timeout 300 bats test/skills/divergent-design-eval.bats` | the worktree | exit 0, 5 of 5 ok, 2026-12-24T13:19:22-08:00 | `S/fc2/bats-head.log` |
| E2 | `timeout 100 bats --filter tc-dd1 test/skills/divergent-design-eval.bats` | each `S/m1-{old,new}-{1,2,3}` | old3 `not ok`, the other five `ok`; finished 13:20:32-08:00. Output was piped, so I have TAP results but no per-run exit codes | `S/fc2/six-bats.log` |
| E3 | `timeout 200 bats test/skills/divergent-design-eval.bats` | `S/fc2/disp1` (a `git archive` of 80358531) | exit 1, dd1 `not ok`, dd2 to dd5 `ok`, 13:21:40-08:00 | `S/fc2/bats-80358531.log` |

---

## Claim 1: "dd1 has failed one of four runs on the trimmed text and one of three on the old"

**Location:** `docs/reviews/self-eval-divergent-design.md:17`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the two failure counts; does not establish any failure rate.

- The trimmed-text count includes dispatch 1's run: 1 failure in 1 + 3 runs.
- The old-text count leaves out its counterpart, the old committed run, which was also made on the 716971cc workflow text. RD:125 says so: "The old reports are of 2026-12-14, workflow text of 716971cc".
- That old report has both checked tokens: `◇ step 1 diverge    12 candidates` (line 19) and `▶ recommend [5] PG job library · confidence 85%` (line 64).
- Counted the same way, the old text is one of four. RD:185 has the qualifier that SE lacks: "none of three on the old text under the same CLI".

**Smallest correction:** "one of three on the old under the same CLI version", or "one of four on each text".

**Evidence:** `docs/reviews/self-eval-divergent-design.md:17`, `docs/working/research-2026-12-23-dd-trim-display-template.md:125`, `:185`, `716971cc:test/skills/divergent-design/output/tc-dd1-job-queue-no-new-infra.report.md:19`, `:64`

---

## Claim 2: "Five fixtures with committed reports (…all five pass…) plus router, section and pivot suites … 10 `docs/working/dd-*.md` docs and 13 decision records with a 'Pruned candidates' section"

**Location:** `docs/reviews/self-eval-divergent-design.md:17`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the pass result at HEAD, the counts and that the suites exist; does not establish that the router, section and pivot suites pass (not run).

E1 passes 5 of 5. `ls` and `grep -lE` return 10 and 13 (paraphrased — no quote available because these are file counts).

**Evidence:** `S/fc2/bats-head.log`, `test/skills/divergent-design-router.bats`, `test/workflow-required-sections.bats`, `test/pivot-consistency.bats`

---

## Claim 3: "Per-criterion calibration: no `docs/reviews/matrix-analysis-{topic}.md` report was found, so nothing committed shows it has been used."

**Location:** `docs/reviews/self-eval-divergent-design.md:63` (and the question at `:66`)
**Type:** Reference
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers whether committed evidence of use exists; does not establish how often the section is used or whether it helped.

The first half is true: no such file is tracked. The conclusion is false, because two committed docs record a use:

- `docs/working/dd-015-step4-isolation-mechanism.md:177`: "The effort, risk and coverage cells come from `matrix-analysis` run as a sub-procedure. It used three parallel sub-agents, one per axis…". The same line explains the missing file: "The per-criterion detail is folded in here instead of a separate `docs/reviews/matrix-analysis-*.md`".
- `archive/docs/2026-09-18-dd-self-improvement-loop-future.md:297-300`: "### 4.0 Per-criterion calibration via `matrix-analysis` (engaged)", with a table of returned ratings.
- `archive/docs/2026-08-06-dd-code-intent-claims.md:322` says the same in one line: "Per-criterion scoring was calibrated by `matrix-analysis` sub-agents — one per axis".

This matters because SE:66 asks the owner "Should the calibration section stay if it is not being used?", which rests on the false premise.

**Smallest correction:** at :63, "no separate `docs/reviews/matrix-analysis-{topic}.md` report exists; `docs/working/dd-015-step4-isolation-mechanism.md` and two archived DD docs show it used, with the detail folded in". Reword or drop the question at :66.

**Evidence:** `docs/working/dd-015-step4-isolation-mechanism.md:175-177`, `archive/docs/2026-09-18-dd-self-improvement-loop-future.md:297-303`, `archive/docs/2026-08-06-dd-code-intent-claims.md:322`

---

## Claim 4: "With no workflow the model reached the same recommendation on 3 of 3 decisions with 20% of the tokens…"

**Location:** `docs/reviews/self-eval-divergent-design.md:28`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers agreement with the baseline doc; does not re-derive its token counts. The 20% is over all five fixtures, not the three decisions alone.

Baseline doc `:133`: "reached the skill arm's recommendation on 3/3 decisions … at 20% of the tokens". Line `:134` covers the options, do-nothing and confidence points.

**Evidence:** `docs/working/research-2026-12-15-no-workflow-baseline-arm.md:86`, `:102`, `:133-134`

---

## Claim 5: What step 4 held before, what the checks read, and "the falsifiable hypotheses of the other survivors appear nowhere in the three reports"

**Location:** `docs/working/research-2026-12-23-dd-trim-display-template.md:10-13`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the old text and the three reports committed at 716971cc; does not extend to the later old-text runs (see claim 17b).

The old section ran from line 241 to 316 ("about 80 lines"). Searching the three old reports for hypothesis wording finds only the recommended option's card (dd1:49, dd2:53, dd3:42).

**Evidence:** `716971cc:workflows/divergent-design.md:241-316`, `test/skills/divergent-design/expected-verdicts.bash:35-45`

---

## Claim 6: Prior art: "only record 036" matches; the old reports "each kept four of 12 to 14 candidates"

**Location:** `docs/working/research-2026-12-23-dd-trim-display-template.md:24-25`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the search of `docs/decisions/` and the survivor counts; does not establish that no decision discusses display in other words.

The search returns only `036-cc-isolated-repo-split.md:90`. The reports say 4 of 12, 4 of 13 and 4 of 14.

**Evidence:** `docs/decisions/036-cc-isolated-repo-split.md:90`

---

## Claim 7: Gotchas: the failure-pattern search returns FP-008 and FP-167; "A report stamp does not cover the workflow that `fixture_base` copies"

**Location:** `docs/working/research-2026-12-23-dd-trim-display-template.md:29-33`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the search output and what the stamp hashes; does not assess whether the stamp should cover the workflow.

The search returns exactly those two rows. All six m1 stamps are identical although the old and new workflow files differ (sha1 77a2f456 and 54ec944a).

**Evidence:** `docs/failure-patterns.md:151`, `:310`, `test/skills/generate-reports.bash:228-238`

---

## Claim 8: The "What goes and what stays" table, the kept parts and the one-line choices

**Location:** `docs/working/research-2026-12-23-dd-trim-display-template.md:35-85`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the factual statements (what each part said, who reads it, two of three old reports using the runner-up form, no link to the old anchor); does not endorse the design choices.

Old dd1:64 and dd3:57 carry `runner-up [..]`; dd2:67 does not. No tracked file outside generated outputs links to the old heading's anchor (paraphrased — no quote available because the claim covers absence of matches).

**Evidence:** `test/skills/divergent-design/expected-verdicts.bash:39`, `docs/constraints.md:17-22`, `workflows/divergent-design.md:297`, `:305`

---

## Claim 9: "Search for text that names the removed parts": the command and what it found

**Location:** `docs/working/research-2026-12-23-dd-trim-display-template.md:89-95`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the stated command re-run at HEAD plus my wider search (`glyph`, `1 cell`, `★`, `per-criterion scorecard`, old anchors); does not cover paraphrases that use none of these words.

No hits in `skills/`, `guides/`, `hooks/`, `scripts/` or `global-instructions/`. I found no live reference to a removed part. The remaining hits are the classes the doc lists. `docs/human-author/property-tests.json` does not mention divergent design.

**Evidence:** `patterns/requesting-user-input.md:84`, `test/skills/divergent-design-eval.bats:6`, `test/skills/divergent-design/expected-verdicts.bash:9`

---

## Claim 10: Dispatch 1's run facts ($1.58 and $1.47, CLI 2.1.347 and 2.1.358, model, dd1 fails and dd2 to dd5 pass, harness hash differs)

**Location:** `docs/working/research-2026-12-23-dd-trim-display-template.md:125-127`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers costs, versions, errors and the check result at 80358531; does not establish why dd1 failed.

The transcripts sum to $1.5808 and $1.4698, with `is_error` false on all ten. E3 reproduces the check result.

**Evidence:** `S/fc2/bats-80358531.log`, `80358531:test/skills/divergent-design/output/`, `716971cc:test/skills/divergent-design/output/`

---

## Claim 11: Dispatch 1's comparison table and the reader notes on dd2 and dd3

**Location:** `docs/working/research-2026-12-23-dd-trim-display-template.md:129-141`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers every table cell and lines 139 and 141; line 140's "only" statement is claim 12.

All cells match the reports at 80358531 and 716971cc. dd2's hypotheses for [4] and [6] have no time window, as stated.

**Evidence:** `80358531:test/skills/divergent-design/output/tc-dd2-date-library-moment-maintenance.report.md:32-60`, `80358531:test/skills/divergent-design/output/tc-dd3-live-updates-proxy-strips-websockets.report.md:35-70`

---

## Claim 12: "Effort and downside per survivor appear only inside the printed questions entry"

**Location:** `docs/working/research-2026-12-23-dd-trim-display-template.md:140`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers where dispatch 1's dd1 report gives effort and downside; the rest of the bullet (no survivor comparison, no `▶ recommend` line) holds.

The questions entry is the only place that covers all four survivors. But the readable answer gives effort for two of them, under "Library or write it yourself": the library is "Roughly 1–3 days of work", and writing it yourself is "under 300 lines of code, roughly 3–5 days".

**Smallest correction:** "Effort and downside for all four survivors appear only inside the printed questions entry; the answer itself gives effort for two."

**Evidence:** `80358531:test/skills/divergent-design/output/tc-dd1-job-queue-no-new-infra.report.md` (sections "Library or write it yourself" and "`docs/working/questions.md` entry")

---

## Claim 13: "the lines that ask for it did not change" / "the old text, whose lines asking for it are the same"

**Location:** `docs/working/research-2026-12-23-dd-trim-display-template.md:143`, `:174`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the workflow text that asks for the step trail; does not establish whether the surrounding edits affect behaviour.

The instructions are the same, but some of the lines are not. WF:39, :103 and :143 and the sample blocks are unchanged. The diff edits three other lines that ask for or describe the trail:

- WF:36 dropped the "structure gate" sentence. "Apply the same convention here: **write the full…**" became "So **write the full…**".
- WF:48 replaced "the set that becomes the step-4 scorecard" with "the set step 4 compares", and dropped "exactly as they would expand a step-4 candidate card".
- WF:183 has the same "scorecard" to "the set step 4 compares" change.

The conclusion at :174 still holds: old run 3 lacks the trail on the old text, so the trim did not cause that one.

**Smallest correction:** "whose instructions for it are the same (only wording around them changed)", in both places.

**Evidence:** `workflows/divergent-design.md:36`, `:39`, `:48`, `:183`, `716971cc:workflows/divergent-design.md:36`, `:48`, `:183`

---

## Claim 14: "Written and committed before any of these runs"

**Location:** `docs/working/research-2026-12-23-dd-trim-display-template.md:153`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers commit time against transcript time; does not establish that no uncommitted trial runs were made.

Commit 67c6e696 is at 21:10:47Z. The earliest transcript timestamp is 21:10:52Z (new 2; old 1 follows within the same second). The margin is five seconds.

**Evidence:** commit 67c6e696, `S/m1-new-2/test/skills/divergent-design/output/tc-dd1-job-queue-no-new-infra.transcript.jsonl`

---

## Claim 15: "from two scratch copies that differ only in `workflows/divergent-design.md`"

**Location:** `docs/working/research-2026-12-23-dd-trim-display-template.md:155`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers how many copies there were and how they differ; the model, CLI and same-day parts of the line hold.

There were six copies, three per text: `m1-old-1..3` and `m1-new-1..3`. "Differ only in" holds: `diff -rq` on each old/new pair lists only the workflow file, `gen.log` and the generated dd1 report and transcript.

**Smallest correction:** "from six scratch copies, three per text, that differ only in …".

**Evidence:** `S/m1-old-1` to `S/m1-new-3`, `S/run.sh`

---

## Claim 16: "All six ran on 2026-12-24 with CLI 2.1.358 and claude-opus-5-5, ended without an error, and cost $2.84 in total. None was replaced."

**Location:** `docs/working/research-2026-12-23-dd-trim-display-template.md:162`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the six surviving transcripts; "none was replaced" is supported by one `gen.log` with `rc 0` per directory, but a deleted run would leave no trace.

The costs sum to $2.8419. Every transcript has `is_error` false, version 2.1.358 and model claude-opus-5-5.

**Evidence:** `S/m1-*/gen.log` and the six transcripts

---

## Claim 17a: The six-run table, every cell except old 1's hypothesis cell

**Location:** `docs/working/research-2026-12-23-dd-trim-display-template.md:164-171`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers block, trail, check, pick and confidence for all six runs, and the hypothesis cell for five; does not judge hypothesis quality.

E2 gives five passes and one failure (old 3: "Report does not match pattern … step 1 +diverge"). Picks and confidence match each `▶ recommend` line.

**Evidence:** `S/fc2/six-bats.log`, the six m1 reports

---

## Claim 17b: Old 1, "Hypothesis for every survivor: no, recommended only"

**Location:** `docs/working/research-2026-12-23-dd-trim-display-template.md:166`
**Type:** Reference
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers old run 1's final message; the cell would be right if the column meant the decision block only, which neither the column nor the rule says.

The survivors are [3], [5], [4] and [11]. The card holds [3]'s hypothesis, and the printed working doc holds the other three (old 1 report, lines 115-118):

```
**Step 4 – hypotheses for the other survivors.**
- [5]: "If chosen, live in ≤3 days with the same outcomes as [3]. Counter-evidence = …"
- [4]: "If chosen, p95 under 5 s. Counter-evidence = …"
- [11]: "If chosen, same outcomes as [3]. Counter-evidence = …"
```

RD:156 defines the measure over the whole message: "Does the final message hold the decision block … Also recorded: the step trail, a hypothesis for every survivor". Old 2 and old 3 do show the recommended option's only. The rule's outcome (whether the block shows) is not affected, but the old/new contrast on this column is weaker than the table says.

**Smallest correction:** change the cell to "in the block, recommended only; the other three in the printed working doc". Or rename the column "Hypothesis for every survivor in the block".

**Evidence:** `m1-old-1 report:17`, `:37-54`, `:115-118`, `docs/working/research-2026-12-23-dd-trim-display-template.md:156`

---

## Claim 18: "three of four", "one of four", where the block sits, and the shortened hypotheses

**Location:** `docs/working/research-2026-12-23-dd-trim-display-template.md:173-177`, `:185`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the counts, block positions and quoted hypothesis; line 174's "are the same" is claim 13.

- The block starts at line 25 (new 1), 27 (new 2) and 17 (new 3), after the opening answer each time. In old 2 (line 89) and old 3 (line 133) it follows the printed working doc.
- The quoted hypothesis is at new 2 line 43, for option [12]. That wording is new 2's only; new 3 shortens differently ("p95 ≤ 45 s; counter-evidence would be…", line 36).
- New 2's [11] and new 3's [2] have no time window.

**Evidence:** `m1-new-2 report:43-46`, `m1-new-3 report:29-37`, `m1-old-2 report:88`, `m1-old-3 report:132`

---

## Claim 19: "The committed dd1 report is new run 1, as the rule said."

**Location:** `docs/working/research-2026-12-23-dd-trim-display-template.md:179` (rule at `:158`)
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** Medium. The facts are clear; the verdict depends on what "first" means in the rule.
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers which run was committed and the order the runs were made; does not suggest the choice was made after seeing results.

The committed report, transcript and stamp are byte-identical to `m1-new-1` (`cmp`). The rule says "The first new-text run on the final wording". By time, the first new-text run was new 2:

| Run | First timestamp | Last timestamp |
|---|---|---|
| new 2 | 21:10:52Z | 21:12:36Z |
| new 1 | 21:12:50Z | 21:14:26Z |
| new 3 | 21:15:01Z | 21:16:41Z |

"First" holds only as the label. The labels were fixed beforehand: all six directories were created at 13:10:47 to 13:10:49 local time, before any run started. The doc does not mention the order. It is worth a line because new 1 is also the only new-text run with every hypothesis in full form (RD:169-171).

**Smallest correction:** "The committed dd1 report is the run labelled new 1. The labels were set before the runs; new 2 happened to start first."

**Evidence:** `docs/working/research-2026-12-23-dd-trim-display-template.md:158`, `:179`, the transcripts in `S/m1-new-1`, `S/m1-new-2` and `S/m1-new-3`

---

## Claim 20: "The self-eval also notes that no committed report shows the `matrix-analysis` calibration section being used."

**Location:** `docs/working/research-2026-12-23-dd-trim-display-template.md:190`
**Type:** Reference
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the relayed fact; the attribution to the self-eval is right.

This repeats claim 3's error in the section the dev cycle will act on. `docs/working/dd-015-step4-isolation-mechanism.md:177` shows the section in use: "The effort, risk and coverage cells come from `matrix-analysis` run as a sub-procedure."

**Smallest correction:** delete the sentence, or match claim 3's corrected wording.

**Evidence:** `docs/working/dd-015-step4-isolation-mechanism.md:177`, `docs/reviews/self-eval-divergent-design.md:63`

---

## Claim 21: The changed lines on DD's Path B and where the comparison data lives

**Location:** `patterns/requesting-user-input.md:88`, `:93`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers agreement with WF Paths A, B and C; the workflow's `preview` also carries the hypothesis, which line 88 does not mention and does not contradict.

WF:294: "The `preview` repeats the block and never holds anything the block lacks". WF:278 has Paths A and C show the block without prompting.

**Evidence:** `workflows/divergent-design.md:278-299`

---

## Claim 22: Step 4's cross-references, and that later steps' fields are on the reader's list

**Location:** `workflows/divergent-design.md:241-305`, `:370-380`, `:398`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers Paths A, B and C, the checklist, step 5, the trigger-bound variant, the epistemic and Double Diamond variants, and the named phrases; the calibration section's rating instructions are claim 24.

- "defined under `#### Decision` below": the definition is at :305.
- "the option's step-1 ID": step 1 numbers its candidates (:75).
- "Path B's question reuses both, and step 5's record reuses the moves": :292-293 use the hypothesis and stress-test result; :398 needs the move name and what it changed.
- "the same order as the block": both are recommended first, then by preference (:248, :297).
- Path C's entry reads effort, key downside and the axis, all supplied by :248 and :305.
- No variant names a removed part.

**Evidence:** `workflows/divergent-design.md:75`, `:248-250`, `:290-305`, `:375-377`, `:398`

---

## Claim 23: The filled example follows the rules around it

**Location:** `workflows/divergent-design.md:254-274`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers hypothesis form, coverage format, "close", move names, order and the recommendation line; does not establish that models copy it faithfully.

- All three hypotheses use the :203 form with a window and counter-evidence.
- [7] differs clearly from [2] on effort (6 days against 2) and risk (med against low). [4] differs on risk (high) and coverage (4 of 5, 1 partial). Neither is close by :305, so leaving out the runner-up is right.
- 85% fits Path A.

**Evidence:** `workflows/divergent-design.md:203`, `:248-250`, `:254-274`, `:305`

---

## Claim 24: "Put the per-criterion ratings back into the step-4 tradeoff matrix" / "with the ratings put back into the tradeoff matrix"

**Location:** `workflows/divergent-design.md:218`, `:380`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium. It depends on reading "ratings" as all three axes.
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers agreement between the calibration section's own statements; does not affect runs that skip the optional calibration.

WF:215 says only the risk rating goes into the matrix: "which gives the matrix's risk cell directly … The effort and coverage cells keep their estimate and met/total count; their ratings stay in the working doc". Lines 218 and 380 say, without a limit, that the ratings go into the matrix. A reader following the checklist could put "Strong" in the effort cell, which :215 says "would confuse the user".

**Smallest correction:** at :218, "Put the risk rating into the step-4 tradeoff matrix as the scoring line above says". At :380, "with the risk rating put into the tradeoff matrix".

**Evidence:** `workflows/divergent-design.md:215`, `:218`, `:380`

---

## Claim 25: Commit messages 768c3193, 67c6e696, 89259c63, 80358531 and 7f94ffec, and the rest of 064f4614

**Location:** `git log main..HEAD`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the factual statements, including sizes; "the committed dd1 report is new-text run 1" is true by label only (claim 19).

- "155 code lines": `git diff --numstat` gives 54+97 in `workflows/` and 2+2 in `patterns/`. That also matches 80358531's "151 … and 4".
- "One failed the fixture check, and it was on the old text (no step trail)": E2.
- "dd2 to dd5 pass. dd1 … prints neither": E3, where both the `step 1 diverge` and `recommend` patterns fail.

**Evidence:** `S/fc2/six-bats.log`, `S/fc2/bats-80358531.log`

---

## Claim 26: "the evidence for the trim has one surviving option per fixture"

**Location:** commit 064f4614, Notes line
**Type:** Reference
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers this commit note only; the research doc already has the exact account.

The old skill-arm reports each kept four survivors, for example "4 of 12 survived → [5] [3] [4] [9]" (dd1 at 716971cc, line 25). This was already found as rubric row A4 and marked Accepted-immutable, and RD:25 explains the phrase.

**Smallest correction:** none possible in place, since the loop may only add commits. No new action needed.

**Evidence:** `docs/reviews/code-review-rubric-2026-12-23-dd-trim-display-template.md` (row A4), `docs/working/research-2026-12-23-dd-trim-display-template.md:25`

---

## Claims Requiring Attention

### Incorrect
- **Claim 3** (`docs/reviews/self-eval-divergent-design.md:63`, `:66`): committed docs do show the calibration section in use; fix the finding and the question built on it.
- **Claim 17b** (`docs/working/research-2026-12-23-dd-trim-display-template.md:166`): old 1 prints a hypothesis for every survivor, three of them in the working doc; fix the cell or limit the column to the block.
- **Claim 20** (`docs/working/research-2026-12-23-dd-trim-display-template.md:190`): repeats claim 3's error; delete or correct.
- **Claim 26** (commit 064f4614): already accepted as immutable (rubric A4); no action.

### Stale
None.

### Mostly Accurate
- **Claim 1** (`docs/reviews/self-eval-divergent-design.md:17`): add "under the same CLI version", or count one of four on each text.
- **Claim 12** (`docs/working/research-2026-12-23-dd-trim-display-template.md:140`): "only" is true for all four survivors together; two have effort in the answer.
- **Claim 13** (`docs/working/research-2026-12-23-dd-trim-display-template.md:143`, `:174`): the instructions are the same; three of the lines were reworded.
- **Claim 15** (`docs/working/research-2026-12-23-dd-trim-display-template.md:155`): six scratch copies, not two.
- **Claim 19** (`docs/working/research-2026-12-23-dd-trim-display-template.md:179`): new 1 is first by label; new 2 ran first.
- **Claim 24** (`workflows/divergent-design.md:218`, `:380`): only the risk rating goes into the matrix, per :215.

### Unverifiable
None.

No Incorrect verdict is a fabricated symbol, API or behaviour, so nothing needs adding to `docs/reviews/hallucination-patterns.md`.

## Goal-Alignment Note

- **Success criterion:** "a complete report in the code-fact-check format, returned in your final message."
- **Answered:** all nine items in the brief's list. The branch's main result holds: the block shows in three of three runs on each text, the one failure among the six is on the old text, and the rule was committed before the runs. I found no dangling reference to a removed part.
- **Out of scope:** whether the trim is a good design, why dispatch 1's dd1 run had no block, and the previous pass's review records (read as context only). I did not run the router, section or pivot suites.
- **Escalate:**
  - Claims 3 and 20 should be fixed before landing, because they put a false premise in front of the owner and the dev cycle (whether to drop the calibration section).
  - Claim 24 is the only finding in the workflow text itself.
  - Claim 19 needs one sentence of disclosure, not a different report.

