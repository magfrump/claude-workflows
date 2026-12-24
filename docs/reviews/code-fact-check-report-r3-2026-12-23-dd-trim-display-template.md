Commit: 74eac093

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-23-dd-trim-display-template (claude-workflows, branch feat/dd-trim-display-template)
**Scope:** `git diff main...HEAD` at 74eac093, plus the commit messages in `git log main..HEAD`
**Checked:** 2026-12-24
**Total claims checked:** 27
**Summary:** 19 verified, 7 mostly accurate, 1 stale, 0 incorrect, 0 unverifiable

No claim matches an entry in `docs/reviews/hallucination-patterns.md`, and no new fabrication was found.

In the claims below:
- `RD` is `docs/working/research-2026-12-23-dd-trim-display-template.md`.
- `WF` is `workflows/divergent-design.md`.
- `SCR` is `/tmp/claude-1000/s/408617057420/scratchpad/2026-12-23-dd-trim-display-template`. My logs are in `SCR/p3-fc3/`.

---

## Claim 1: Deferral row: "About eleven places in step 4 that were already unclear on main ... named in `docs/working/research-...md`, 'For the dev cycle'"

**Location:** `docs/reviews/override-log.md:1246` (same wording in rubric row C5, `docs/reviews/code-review-rubric-2026-12-23-dd-trim-display-template.md:55`)
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers whether the named section holds the eleven places; does not judge whether each place is really unclear.

The section names four places, not eleven. Its last paragraph says: "step 4 does not say which path applies when the session is interactive but the user is away, what to do with one survivor under 80% confidence or with more than five survivors, or how to handle an 'Other' answer" (`RD:192`, quoted from "step 4" to the end of the sentence).

The row also cites "self-eval 8-18". The committed self-eval is condensed and has no numbered list. It says only that the unclear places "are handled in `code-review-rubric-...md`", and the rubric points back to the research doc. The other seven or so places are therefore not recorded in any of the files the row cites (paraphrased — no quote available because this is an absence of text).

**Smallest correction:** change "named in" to "four of them named in" in both rows. If the other seven matter, list them in the research doc.

**Evidence:** `docs/reviews/override-log.md:1246`, `RD:192`, `docs/reviews/self-eval-divergent-design.md:6`

---

## Claim 2: "all five pass; dd1 has failed one of four runs on the trimmed text and one of three on the old under the same CLI version"

**Location:** `docs/reviews/self-eval-divergent-design.md:17`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the committed reports and the six runs; does not establish a failure rate, or behaviour on the text as edited in 9aa228a7.

- **Committed reports:** `timeout 100 bats test/skills/divergent-design-eval.bats` in the worktree, exit 0, 2026-12-24T13:32:04-08:00: 5 of 5 ok.
- **Six runs:** `timeout 60 bats --filter tc-dd1 test/skills/divergent-design-eval.bats` in my copy of each `m1-*` directory, 13:33:25 to 13:33:39. Only old-3 failed (exit 1, "does not match pattern ... step 1 +diverge"); the other five exited 0.
- **Dispatch 1:** its dd1 report at 80358531 has neither the step trail nor a `recommend [N]` line, so it is the one failure in four.

**Evidence:** `SCR/p3-fc3/eval.log`, `SCR/p3-fc3/six-eval.log`

---

## Claim 3: "no separate `docs/reviews/matrix-analysis-{topic}.md` report exists. `dd-015-...md` (section 4.1) and two archived divergent-design docs show it used"; "10 `dd-*.md` docs and 13 decision records"

**Location:** `docs/reviews/self-eval-divergent-design.md:63` and `:17`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers existence and counts; does not establish how often calibration is used.

- No file matches `docs/reviews/matrix-analysis*`, and the counts are 10 and 13.
- dd-015 has "### 4.1 Calibrated scorecard (`matrix-analysis`)" with "three parallel sub-agents".
- The two archived docs are `archive/docs/2026-08-06-dd-code-intent-claims.md:322` and `archive/docs/2026-09-18-dd-self-improvement-loop-future.md:297-300`.

**Evidence:** the three docs above

---

## Claim 4: "the confirming review is next"

**Location:** `RD:6` (Task status line)
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the review stage the line names; the rest of the line (Q-525 [1], wording stays by the rule) is accurate for the measurement outcome, but does not mention the later wording edits.

The line was written at 768c3193 and is unchanged since. The same doc now treats that review as done: "The confirming review then changed five phrases of step 4" (`RD:181`) and "The word is back since the confirming review" (`RD:177`). Commit 9aa228a7 is titled "settle the confirming review's findings".

**Smallest correction:** "the confirming review is done and its findings are fixed; the last full pass is next". Also say that five phrases changed afterwards, since "the wording stays" now reads as if step 4 were untouched.

**Evidence:** `RD:6`, `RD:177`, `RD:181`, commit 9aa228a7

---

## Claim 5: "close" is "the recommended option being clearly better on at most one of effort, risk and coverage, and always on Paths B and C"; "nothing links to the old anchor"

**Location:** `RD:85`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers agreement with `WF:305`, where the word is defined; does not judge the definition itself.

The wording matches `WF:305`. I found no link to the old "scorecard-calibration" heading anchor in the searches I ran over the live directories.

**Evidence:** `WF:305`, `WF:250`, `WF:377`

---

## Claim 6: The search command and its listed results

**Location:** `RD:87-96`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the quoted command plus my wider search for glyph, legend, card and scorecard; does not judge records left as history.

I re-ran the `git grep` in the worktree at about 13:32 (exit 0).
- `skills/`, `guides/`, `hooks/`, `scripts/` and `global-instructions/` have no hits.
- The `test/`, `patterns/`, `docs/human-author/` and record 036 hits are as described.
- The wider search found no dangling reference to a removed part. "The scorecard row" at `patterns/requesting-user-input.md:84` is generic, as the doc says.

This run's output was not saved to a file. The command is quoted in the doc and is quick to repeat.

**Evidence:** `RD:89`, `patterns/requesting-user-input.md:84`

---

## Claim 7: Dispatch 1's inputs: text of 7f94ffec, old text of f9aeebed and how it differs from 716971cc, CLI versions, "$1.58 in total ($1.47 before)"

**Location:** `RD:125`
**Type:** Configuration / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers cost, model, CLI and the text difference; does not establish that the difference had no effect on output.

- Transcript costs sum to 1.5808 and 1.4698. The CLI is 2.1.358 against 2.1.347, all on claude-opus-5-5, none with an error.
- `git diff f9aeebed 716971cc` on the workflow changes only the search instruction in step 1 and the retired round-claim text.
- The old dd1 transcript holds the "machine copy: the round claim" text that only the earlier version has.

**Evidence:** transcripts at 716971cc and 80358531

---

## Claim 8: The dispatch 1 comparison table and its "gains", "loses" and "neither shows" bullets

**Location:** `RD:129-141`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers each cell for dd1 to dd3 at 80358531 and 716971cc; "same pick" for dd3 is at the level of SSE plus a polling fallback (the old fallback was long polling, the new one is a 3-second poll).

- Survivor counts, confidences, paths and runner-up lines all match.
- dd2's [7] and [6] name a move without what it changed, and [4] and [6] have no time window.
- dd1's effort for all four survivors is only in the printed questions entry, and the answer body gives it for two.

**Evidence:** `tc-dd1`, `tc-dd2` and `tc-dd3` reports at both commits

---

## Claim 9: "the instructions for it did not change (only wording around them did)"

**Location:** `RD:143`, repeated at `RD:174`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the step-trail instructions in the output-discipline section and steps 1 to 3; does not establish that the surrounding wording has no effect.

The diff touches the section intro, "the set step 4 compares" and the sentence on step 4's own block. The "emit exactly one compact line per step" instruction and the three format blocks are unchanged.

**Evidence:** `WF:34-50`, `WF:181-187`

---

## Claim 10: "Written and committed before any of these runs, so the rule cannot follow the result."

**Location:** `RD:153`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers commit order and later edits to the section; does not establish what the author knew informally.

The order is right. The rule commit 67c6e696 is stamped 13:10:47, and the first transcript entry (new-2) is 13:10:52 (21:10:52.231Z).

The section is no longer exactly as committed, though. At 67c6e696 the Runs bullet read "from two scratch copies that differ only in `workflows/divergent-design.md`". Commit 9aa228a7, after the runs, changed it to "from six scratch copies, three per text, that differ only in" (`RD:155`). The new figure is correct, and the Main outcome, Rule and Which-report bullets are unchanged. But a reader is told the whole section predates the runs.

**Smallest correction:** add "(the number of scratch copies was corrected after the runs; the outcome and rule are as committed at 67c6e696)".

**Evidence:** `RD:153-158`, `git show 67c6e696:docs/working/research-2026-12-23-dd-trim-display-template.md`, `SCR/m1-*/`

---

## Claim 11: Six scratch copies "that differ only in `workflows/divergent-design.md`"

**Location:** `RD:155`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the six copies as they are now; differences made by the runs themselves (logs, reports, transcripts) are left out.

`diff -rq` shows only generated output and `gen.log` besides the workflow. The three old copies match the text of 716971cc by hash, and the three new copies match 7f94ffec.

**Evidence:** `SCR/m1-old-{1,2,3}`, `SCR/m1-new-{1,2,3}`

---

## Claim 12: "All six ran on 2026-12-24 with CLI 2.1.358 and claude-opus-5-5, ended without an error, and cost $2.84 in total"; every cell of the six-run table

**Location:** `RD:162-171`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers all six rows, with the check column from my own run (Claim 2); does not grade how good the hypotheses are.

- Costs sum to 2.8419, and all six ended `success` with `is_error` false.
- Block, trail, pick and confidence match in every row. Old 1's other three hypotheses are in its printed working doc (lines 116-118). Old 2 and old 3 give none for the others.

**Evidence:** `SCR/p3-fc3/six-eval.log`, `SCR/m1-*/test/skills/divergent-design/output/tc-dd1-*.{report.md,transcript.jsonl}`

---

## Claim 13: "The missing step trail is not the trim's doing."

**Location:** `RD:174`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers what the runs can support; does not claim the trim did cause a missing trail.

The two facts under it hold: old 3 lacks the trail, and the instructions are the same. They show that the trail can go missing without the trim. They do not show that the trim had no part in dispatch 1's run, where the trail was also missing on the new text ("**neither** (both before)", `RD:136`). That makes one in four on the new text against one in three on the old. The next bullet applies the more careful standard to the block: "Four runs cannot rule out a small effect" (`RD:175`).

**Smallest correction:** "The step trail can go missing without the trim."

**Evidence:** `RD:136`, `RD:174-175`, `SCR/m1-old-3/.../tc-dd1-*.report.md`

---

## Claim 14: "the new text shows the block in three of four"; "In the three new-text runs it follows the opening answer. In two of the three old-text runs it comes after the printed working doc."

**Location:** `RD:173`, `RD:175-176`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers position and presence in the seven dd1 reports; does not establish a cause.

New 1, 2 and 3 print the block before any file content. Old 1 prints it at line 21, before its working doc (line 66). Old 2 prints it at line 86 and old 3 at line 130, both after theirs. Dispatch 1's report has no block.

**Evidence:** the six reports and `80358531:.../tc-dd1-*.report.md`

---

## Claim 15: "New runs 2 and 3 shorten some hypotheses ... so a few have no time window"; the old template asked for it "verbatim" and the first drafts of the list did not

**Location:** `RD:177`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the quoted text and the history of "verbatim"; does not establish that dropping the word caused the shortening.

- The quote is new 2's [12] and [11]. New 2's [11] and new 3's [2] have no window.
- Main's token key said "falsifiable hypothesis verbatim". The word is absent at 768c3193 and back at `WF:249`.

**Evidence:** `SCR/m1-new-2` and `SCR/m1-new-3` reports, `WF:249`

---

## Claim 16: "The committed dd1 report is the run labelled new 1. The labels were set before the runs; by the clock new 2 started first ... The dd2 to dd5 reports are dispatch 1's, on the same text."

**Location:** `RD:179`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers identity, order and text version; the rule's phrase "on the final wording" (`RD:158`) no longer describes this report, which `RD:181` discloses.

The committed report and transcript are byte-identical to new 1's. The labelled directories date from 13:10:48-49. New 2 started at 13:10:52 and new 1 at 13:12:50.

**Evidence:** `SCR/m1-new-1`, `SCR/m1-new-2`

---

## Claim 17: "The confirming review then changed five phrases of step 4, for consistency and not because of a run: ... and three places in the optional calibration section agree on which rating goes where."

**Location:** `RD:181`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High on the count and locations, Medium on the motive
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the count, location and stated reason of the edits in `git diff 768c3193..HEAD -- workflows/divergent-design.md`; the rest of the paragraph (text of 7f94ffec, none of the phrases about showing the block, no re-run) is accurate.

The count of five is right: `WF:215`, `:218`, `:249`, `:305` and `:380`. Two details are off:
- **Location.** Only `:215` and `:218` are in the calibration section. `:380` is an item in step 4's closing "Done when" checklist.
- **Reason.** "Not because of a run" is too strong. The review that asked for "verbatim" and the new "close" rule used run output as evidence for both. Its finding 2 says "It happens in practice. New runs 2 and 3 both shorten hypotheses". Its finding 1 says "The branch's own output shows it", about the committed dd2 report. The main argument in each was a conflict between two passages.

**Smallest correction:** "mainly for consistency, though the review also cited shortened hypotheses in new runs 2 and 3 and dd2's runner-up"; and "three places on the optional calibration (two in its section, one in the closing checklist)".

**Evidence:** `WF:205-220`, `WF:370-380`, `docs/reviews/api-consistency-review-2026-12-23-dd-trim-display-template.md` findings 1 and 2

---

## Claim 18: "So far it is missing in one of four dd1 runs on the new text and none of three on the old text under the same CLI"

**Location:** `RD:187`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers dd1 on the text of 7f94ffec; no run exists on the text as edited in 9aa228a7.

Same evidence as Claims 12 and 14. Q-525's option 2 is described as it was in commit 89259c63.

**Evidence:** `RD:166-171`, commit 89259c63

---

## Claim 19: "the static decision block carries the comparison data on every path, and on the human-present prompt `preview` repeats one option's part of it"; "a whole matrix row"

**Location:** `patterns/requesting-user-input.md:88`, `:93`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers agreement with Paths A, B and C; does not cover the RPI bullet, which is unchanged.

`WF:280`, `:284` and `:299` show the block on all three paths. `WF:293-294` says `preview` "repeats the block and never holds anything the block lacks".

**Evidence:** `WF:278-299`

---

## Claim 20: "with a name there, the dd1 check passes a wrong pick and the dd3 check fails a right one"

**Location:** `test/skills/divergent-design/eval-criteria.md:46-48`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the two recommendation-line patterns in `expected-verdicts.bash` on constructed lines; does not cover the other patterns, or a name inside the `axis =` text.

Both can happen, but the dd3 half depends on length. The dd3 pattern is `recommend +\[?[0-9]+\]?[^.]{0,40}websockets?`, so the runner-up's name must start within 40 characters of the ID. I ran `bash re.sh` in `SCR/p3-fc3` (exit 0, 2026-12-24T13:33:39-08:00):

```
match: ▶ recommend [5] Redis + Sidekiq · confidence 85% · runner-up [3] Postgres queue, axis = x
match: ▶ recommend [8] SSE · confidence 75% · runner-up [6] WebSockets, axis = x
none:  ▶ recommend [8] SSE + polling · confidence 75% · runner-up [6] WebSockets, axis = x
none:  ▶ recommend [8] SSE + 3s-poll fallback · confidence 75% · runner-up [6] WebSockets, axis = x
```

The fourth line uses the approach name from the committed dd3 report, and the check does not fail it.

**Smallest correction:** "the dd1 check can pass a wrong pick and the dd3 check can fail a right one (when the pick's name is short)".

**Evidence:** `SCR/p3-fc3/re.log`, `test/skills/divergent-design/expected-verdicts.bash` (dd1 and dd3 `KEY_CHECK` lines)

---

## Claim 21: "their ratings stay in the working doc ... and help decide whether the choice is close"; "Put the risk rating into the step-4 tradeoff matrix, as **scoring** above says"

**Location:** `WF:215`, `WF:218`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers agreement inside the calibration section and with `WF:305`; the checklist item outside the section is Claim 27.

Both lines send only the risk rating to the matrix. The definition of "close" compares the same three axes the ratings cover.

**Evidence:** `WF:205-220`, `WF:305`

---

## Claim 22: The "reader can find" list: "Path B's question reuses both, and step 5's record reuses the moves", "defined under `#### Decision` below", "the option's step-1 ID"

**Location:** `WF:245-250`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers that every field Path B, Path C, the checklist and step 5 read is on the list, and that each pointer resolves; does not establish that a model follows the list.

- **Path B:** `:288` uses the goal line, and `:292-293` use the downside, hypothesis, matrix cells and stress-test result. The order at `:290` is the list's order.
- **Path C:** `:301` uses approach, effort and downside.
- **Step 5:** its mitigations need the move's name and what it changed.
- **Pointers:** "close" is defined at `:305`, under `#### Decision`. The IDs come from step 1's "Number them for reference". The variants refer to nothing that was removed.

**Evidence:** `WF:241-305`, `WF:370-380`, `WF:398`

---

## Claim 23: The filled example follows the rules around it

**Location:** `WF:254-274`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers hypothesis form, coverage format, "close" and the recommendation line; the example names one move each for [2] and [7] where `WF:239` asks for 2-4 applied, already noted in the previous pass.

- All three hypotheses have the "If we choose this, we expect ... within ...; counter-evidence would be ..." form.
- [2] is clearly better than [7] on effort and risk, and better than [4] on risk and coverage. That is two axes each, so the choice is not close. At 85% it is Path A, so leaving out the runner-up is right.

**Evidence:** `WF:203`, `WF:248-250`, `WF:280`, `WF:305`

---

## Claim 24: "close" at every place that uses it, including Path B, Path C and the checklist

**Location:** `WF:305` (used at `:250`, `:299`, `:377`)
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers consistency between uses; `WF:177` ("if two remain close") uses the word before it is defined, with no conflict.

Path C always needs "the axis of disagreement (below)", and `:305` now always supplies it on Paths B and C. The checklist item "If the choice was close" follows from the same rule.

**Evidence:** `WF:250`, `WF:299`, `WF:305`, `WF:377`

---

## Claim 25: Commit 9aa228a7: "lose three wrong statements and gain the limits of five others (rubric A12-A21, C6-C8)"; "Two Consider items are deferred in the override log (C5, C9)"; and commit 74eac093's corrected count of seven

**Location:** commits 9aa228a7 and 74eac093
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the counts; "agrees with itself" holds for the calibration section only (see Claim 27).

The three wrong statements are A12-A14 and the five limits are A15-A19. The override log has the two rows. The merged report lists F1, F3, F5, F6, F8, F10 and F11 as disagreements, which is seven, and the other four findings make eleven.

**Evidence:** rubric rows A12-A21, `docs/reviews/override-log.md:1245-1246`, `docs/reviews/code-fact-check-report-2026-12-23-dd-trim-display-template.md:31`

---

## Claim 26a: The other commit messages: "Size: 155 code lines against main" (768c3193), "151 changed lines in workflows/ and 4 in patterns/" (80358531), "One failed ... on the old text (no step trail)" (768c3193), "written down before any run is made" (67c6e696)

**Location:** commits 768c3193, 80358531, 67c6e696
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers these statements; commit 064f4614's "one surviving option per fixture" is already closed as rubric row A4.

`--numstat` gives 54+97 for the workflow and 2+2 for the pattern doc, so 151 and 4, 155 together. Generated reports and `docs/` are left out, as pr-prep's size rule does.

**Evidence:** `git diff --numstat main...768c3193`, `workflows/pr-prep.md:86`

---

## Claim 26b: "In the two other test decisions the new block was printed, and it now shows for every option what we expect from it and what the stress test changed"

**Location:** commit 89259c63 (handoff message)
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the stress-test half for dd2 and dd3; the hypothesis half is right for every option.

dd2's [7] and [6] name a move but not what it changed. For example, [7] has "Stress test (organizational survival): hand-rolled DST math is the code nobody wants to own." The research doc already says this correctly at `RD:139`.

**Smallest correction:** none possible, because the loop only adds commits. Treat it like rubric row A4.

**Evidence:** `test/skills/divergent-design/output/tc-dd2-date-library-moment-maintenance.report.md`, `RD:139`

---

## Claim 27: "the step-4 tradeoff cells (effort/risk/coverage) were produced by `matrix-analysis` sub-agents ... with the risk rating put into the tradeoff matrix"

**Location:** `WF:380`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers this checklist item against `WF:215`; the fix for rubric row A20 is right on the risk rating and incomplete on the other two cells.

The end of the item now agrees with `:215`, but its start does not. It says the effort, risk and coverage cells were all produced by the sub-agents. `:215` says "The effort and coverage cells keep their estimate and met/total count; their ratings stay in the working doc". So only the risk cell comes from a sub-agent. For the other two, the sub-agents produce ratings that never enter the matrix.

**Smallest correction:** at `:380`, change "the step-4 tradeoff cells (effort/risk/coverage) were produced by" to "effort, risk and coverage were rated by". The rest of the item can stay.

**Evidence:** `WF:215`, `WF:218`, `WF:380`

---

## Claims Requiring Attention

### Incorrect
None.

### Stale
- **Claim 4** (`RD:6`): the status line says the confirming review is next; it is done, and step 4 was edited after it.

### Mostly Accurate
- **Claim 1** (`docs/reviews/override-log.md:1246`, and rubric row C5): the research doc names four of the "about eleven" deferred places.
- **Claim 10** (`RD:153`): the Runs bullet was corrected after the runs; say so.
- **Claim 13** (`RD:174`): the runs show the trail can go missing without the trim, not that the trim had no part.
- **Claim 17** (`RD:181`): one of the "three places" is in the closing checklist, and the review did cite run output.
- **Claim 20** (`test/skills/divergent-design/eval-criteria.md:46-48`): "can fail", and only when the pick's name is short.
- **Claim 26b** (commit 89259c63): overstated for dd2's [7] and [6]; not editable.
- **Claim 27** (`WF:380`): still says all three cells come from the sub-agents, against `WF:215`.

### Unverifiable
None.

## Goal-Alignment Note

- **Success criterion:** "a complete report in the code-fact-check format, returned in your final message."
- **Answered:** yes. All ten items under "Claims that particularly need checking" are covered. The previous pass's fixes hold, except that the one for rubric row A20 is incomplete (Claim 27).
- **Out of scope:** whether the trim is a good idea; the quality of the runs' recommendations; the three endorsement claims api-consistency marked for fact-check, which were not submitted to me; steps 1-3, step 5 and the variants beyond dangling references. I did not re-verify every line of the self-eval's reviewer questions or of the r1-r3 replicate reports.
- **Escalate:** nothing blocks landing on factual grounds. Only Claim 27 touches workflow text. Fixing it changes `WF` again after the measured runs, so `RD:181`'s count of five phrases would need to become six, or say that the `:380` phrase was adjusted twice.
