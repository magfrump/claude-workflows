# Code Fact-Check Report

**Commit:** 64a7c304
**Repository:** /workspace/.worktrees/wt-2026-12-23-review-loop-exit-texts (claude-workflows)
**Scope:** `git diff main...HEAD`, branch fix/review-loop-exit-texts, plus both commit messages; `docs/reviews/` used only as evidence
**Checked:** 2026-12-23 (executions 2026-12-24T05:57–06:00Z)
**Total claims checked:** 18
**Summary:** 14 verified, 3 mostly accurate, 0 stale, 0 incorrect, 1 unverifiable

I read the hallucination log, `docs/reviews/hallucination-patterns.md`, with long lines cut at 220 characters. No claim matched a pattern in the part I read. I opened the pass 1 rubric only after I had my own verdicts, to check the commit message that cites its IDs. I did not open the other pass 1 reports.

**Execution provenance (Claims 1, 10, 11).** Everything ran in a `git archive` copy of 64a7c304, never in the worktree.
- `SD` = `/tmp/claude-1000/s/197459234517/scratchpad/2026-12-23-review-loop-exit-texts/p2/fc3`; cwd `SD/new`.
- **PINS** = `timeout 500 bats -f 'chat synthesis and the batch|allows the ready marker' test/skills/review-fix-discipline.bats test/scripts/build-loop-dispatch.bats`. Log: `SD/pins.log`, 05:57:42Z to 05:58:34Z.
- **Mutants**: `bash mut.sh` (05:59:34Z to 05:59:42Z, log `SD/mut.log`) and `bash mut2.sh` (05:59:55Z to 05:59:57Z, log `SD/mut2.log`), both started in `SD`.

---

## Claim 1: "What exists", "Invariants" and "Plan": what each text said and says now; "The five next-action values, the rules that pick them and the worked examples do not change"; "the diff is one line inside the prompt's heredoc"; "The exit conditions are stated only in `workflows/review-fix-loop.md`"

**Location:** `docs/working/research-2026-12-23-review-loop-exit-texts.md:8-42`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three table rows, the diff's extent, which rules the assurance suite holds, where the sentence sits, and the absence of a second statement of the current rule in `skills/`, `workflows/`, `guides/` and `scripts/`; does not establish that no file elsewhere states a different exit (`global-instructions/CLAUDE.md` does, Claim 4).
**Legibility-target:** for-orchestrator-synthesis

- In `chat-synthesis.md` the diff only adds the new paragraph. In `scripts/build-loop.sh` it is one `-`/`+` pair, the "handoff: ready" line (`:2488`).
- The assurance suite's ladder tests cover only rules 4 and 5 (`"rules 4 and 5 both count ambers open…"`) and rule 1's skip note (`"an architecture-review skip note satisfies rule 1(a)"`), as the doc says.
- The full suites `review-fix-discipline`, `code-review-assurance-contract` and `build-loop-dispatch` ran 48 of 48 ok, exit 0.

**Evidence:** `skills/code-review/references/chat-synthesis.md:159-167`, `scripts/build-loop.sh:2470-2488`, `test/skills/code-review-assurance-contract.bats`, `SD/pins.log` ("== FULL")

---

## Claim 2: "Rule 2 of the same ladder already hands later loop passes to the loop's size re-check, by name. cde93201 replaced restated exits with links to the exit conditions. The three edits here do the same." and the FP-085/FP-093 gotchas

**Location:** `docs/working/research-2026-12-23-review-loop-exit-texts.md:22-31`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers rule 2's text, cde93201's first-parent diff of `workflows/` and `guides/`, and the two failure-pattern entries; does not establish that no other returned entry bears on the work.
**Legibility-target:** for-orchestrator-synthesis

- Rule 2 says "growth during review falls under the loop's size re-check (`workflows/review-fix-loop.md` § Size re-check)".
- cde93201 replaced, for example, "No **Must Fix** items remain" in `guides/pr-prep-quick-ref.md` with "One of the [exit conditions](…) holds".
- FP-085 reads "k3-uniformity-clause-read-as-license-for-lean-briefs" and FP-093 "three-instruction-surfaces-contradict-the-conditional-rule". Both have `cause:instruction-drift`.

**Evidence:** `skills/code-review/references/chat-synthesis.md:142-153`, `guides/pr-prep-quick-ref.md:51-53`, `docs/failure-patterns.md:228`, `docs/failure-patterns.md:236`

---

## Claim 3a: "The search" as a result: no text left in the four directories tells a loop to stop on the old rule

**Location:** `docs/working/research-2026-12-23-review-loop-exit-texts.md:44-54`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers tracked `skills/`, `workflows/`, `guides/` and `scripts/` text matched by my own patterns, with line breaks collapsed; does not cover JSON, eval output, wording no pattern matches, or files outside those directories.
**Legibility-target:** for-orchestrator-synthesis

I searched for "is clean/green/done", "until/once/when … clean/green/converge/approved/passes", red/amber/Must Fix near "fixed/resolved", "re-review until", "exit the loop", and "next action: merge". No remaining hit gives a loop a competing stop rule (paraphrased — no quote available because the claim covers absence of matches).

Two hits are not on the doc's "left as they are" list: `skills/code-review/SKILL.md:247` "except the terminal clean check" and `:732` "the final, otherwise-clean pass". Both describe which pass runs without the flag, not when to stop, like the listed "declare the branch clean".

**Evidence:** `skills/code-review/SKILL.md:246-247`, `skills/code-review/SKILL.md:732-736`, `workflows/pr-prep.md:154`

---

## Claim 3b: the "Read and left as they are" list: "green names the test gate"; step 3d is "what the pass is for"; "The file's status-line rules already name exit 2"; "summaries, not exit rules"; guides link to the exit conditions

**Location:** `docs/working/research-2026-12-23-review-loop-exit-texts.md:48-54`
**Type:** Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the existence, place and sense of each quoted phrase; does not establish that pr-prep step 1a itself defines "green", which it does not.
**Legibility-target:** for-orchestrator-synthesis

- Every quoted phrase is where the doc says. The rubric reads "shipping on it is review-fix-loop's exit 2" (`rubric.md:646`).
- "Green" as the test gate is an inference for step 1a, whose text is only "runs its own review-fix loop and merges once green". Other uses support it: "checks now green" (`pr-prep.md:336`) and "final test gate" (`parallel-worktrees.md:60`).
- The guides that state a loop's end link to the conditions: `completion-signals.md:76`, `pr-prep-quick-ref.md:51`, `pr-review-doc-inclusion.md:35`.

**Evidence:** `workflows/pr-prep.md:96`, `workflows/pr-prep.md:336`, `workflows/parallel-worktrees.md:59-60`, `skills/code-review/references/rubric.md:194`, `skills/code-review/references/rubric.md:646`

---

## Claim 3c: "Searched … once line by line and once with line breaks collapsed. The patterns were: …"

**Location:** `docs/working/research-2026-12-23-review-loop-exit-texts.md:46`
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** High
**Verification mode:** static
**Scope:** Covers only whether the author's search ran as described; does not weaken Claim 3a, which rests on my own search.
**Legibility-target:** for-orchestrator-synthesis

The diff holds no command or log of the search (paraphrased — no quote available because the claim is about a past action that left no record). The author's search log would settle it.

**Evidence:** `docs/working/research-2026-12-23-review-loop-exit-texts.md:46`

---

## Claim 4: "`global-instructions/CLAUDE.md` still gives the old rule in three places."

**Location:** `docs/working/research-2026-12-23-review-loop-exit-texts.md:58`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the three quotes, their places and that the file is outside the brief's four directories; does not judge the suggested wording. A loop still reads the old rule there, so the doc's title is a goal, not yet a fact.
**Legibility-target:** for-orchestrator-synthesis

- Row 9: "re-review until clean".
- Batch fan-out step 4: "merges as soon as it is clean".
- "How workflows compose", first bullet: "merges when clean".

No other line in the file states a loop's end.

**Evidence:** `global-instructions/CLAUDE.md:29`, `global-instructions/CLAUDE.md:58`, `global-instructions/CLAUDE.md:119`

---

## Claim 5a: "`Loop closed at` is tied to a clean confirming pass, and 'clean' is not defined for exits 2 and 3 … nothing tells it to write the line", and the two consequences

**Location:** `docs/working/research-2026-12-23-review-loop-exit-texts.md:59`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every mention of the line in `skills/`, `workflows/`, `guides/` and `scripts/`, and both consequences when the line is absent; does not establish how loops read "clean" in practice (Claim 5b). `chat-synthesis.md:113-114` does tie "the run is clean" to a `merge` result, but only for the single-sample label.
**Legibility-target:** for-orchestrator-synthesis

- SKILL.md: "when it is clean, it adds `Loop closed at <reviewed HEAD sha>`". The rubric reference says the same.
- Without the line, Step 1 gives a later loop pass the scope `<sha>..HEAD`.
- The send-back block exits 1 on an empty value: `case $REVIEWED in ''|*[!0-9a-f]*) exit 1 ;; esac`. Its prose confirms "a missing `Loop closed at` line's included".

**Evidence:** `skills/code-review/SKILL.md:112-131`, `skills/code-review/references/rubric.md:26-30`, `workflows/review-fix-loop.md:34-47`

---

## Claim 5b: "(One rubric from before the rule change has the line on a conditional pass: `docs/reviews/code-review-rubric-2026-12-22-fix-refused-range-line-conflict.md`.)"

**Location:** `docs/working/research-2026-12-23-review-loop-exit-texts.md:59`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers rubrics tracked at 64a7c304 with a line starting `Loop closed at` and a 🟡 status line; does not establish why each loop wrote the line.
**Legibility-target:** for-author

The named rubric is as described: "Loop closed at 9e19b98e" and "Status: 🟡 CONDITIONAL PASS". It is not the only one. Six rubrics have the line with `🟡 CONDITIONAL PASS`, and two more have it with `🟡 PASSES WITH CONCERNS`.

The other five conditional ones (all names start `code-review-rubric-`):
- `2026-12-02-feat-reader-test-high-stakes-entries`
- `2026-12-02-live-verify-hook-wording-fixes`
- `2026-12-06-chore-retire-self-improvement`
- `2026-12-06-removal-stale-comments`
- `2026-12-15-critic-report-names`

The last is what is now exit 3: "that fix commit follows the third and last review pass and was not re-reviewed". This matters to the brief that item 2 asks for, because loops have often written the line on a pass that was not clean. Precise version: "Several rubrics from before the rule change have the line on a conditional pass, for example …".

**Evidence:** `docs/reviews/code-review-rubric-2026-12-22-fix-refused-range-line-conflict.md:1-7`, `docs/reviews/code-review-rubric-2026-12-15-critic-report-names.md:1-3`, `docs/reviews/code-review-rubric-2026-12-06-removal-stale-comments.md:1-3`

---

## Claim 6: Item 3: the ready line names the exit conditions, not the cap gate; pr-prep's checklist also accepts the gate's decision; "A `Split` or owner-waived row is closed, so exit 2 then normally holds"; `abandon` must not give ready

**Location:** `docs/working/research-2026-12-23-review-loop-exit-texts.md:60`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the checklist, the status words, exit 2's wording and what `abandon` means; does not cover Cap-exempt send-backs, which the item does not mention (Claim 8).
**Legibility-target:** for-orchestrator-synthesis

- Checklist: "or on the cap gate's written decision (`escalate`: only once the owner has answered)".
- The status table gives `Split` as "moved to another unit" and `Waived` as "ships unfixed", each with a reference that closes the row.
- Exit 2 accepts a finding when "this pass raised it and its row was closed without a fix". If the split row came from an earlier pass, exit 1 or 3 can hold instead, so "normally" is fair.
- `abandon` is "Revert or shelve the change".

**Evidence:** `workflows/pr-prep.md:268`, `skills/code-review/references/rubric.md` § Status words, `workflows/review-fix-loop.md:67-69`, `workflows/review-fix-loop.md:91-111`

---

## Claim 7: "`skills/dev-cycle/SKILL.md` needs no change for this rule. Its uses of 'clean' are about worktrees and the rubric reader's `clean` line."

**Location:** `docs/working/research-2026-12-23-review-loop-exit-texts.md:61`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every whole-word "clean" in the file and its lines on review loops and send-backs; does not cover "cleanup", which names the cycle's own step.
**Legibility-target:** for-orchestrator-synthesis

The eight lines are worktree or tracked-file state ("the land left it clean", "clean tracked file", "leaves WT clean") or the reader's word ("`clean`, `fact-check-runs`"). None tells a review loop when to stop.

**Evidence:** `skills/dev-cycle/SKILL.md:428`, `:687`, `:910`, `:923`, `:963`, `:1307-1308`, `:1421`

---

## Claim 8: "\"handoff: ready\", once the review-fix loop has ended on one of the exit conditions in workflows/review-fix-loop.md and your final change sets your brief's Status line from open to done"

**Location:** `scripts/build-loop.sh:2488`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers exits 1 to 3, the three cap-gate options, Cap-exempt send-backs and the rest of `loop_prompt`; does not establish how a dispatched loop acts on the wording.
**Legibility-target:** for-author

True for exits 1 to 3, each of which says "proceed to Phase 2". It does not conflict with the rest of the prompt: the review line's "final confirming" pass, the blocked and stopped markers, and the merge-then-re-review rule all still fit.

It leaves out two legitimate ways to reach ready:
- **Cap gate's `split`.** pr-prep's checklist accepts the gate's decision. An exit condition then normally holds as well (Claim 6). `escalate` maps to the blocked marker until the owner answers, and `abandon` correctly gives no ready.
- **Cap-exempt send-back.** The loop "records `Cap-exempt: <REVIEWED sha>` … and proceeds to Phase 2 of pr-prep" with no new pass. The line holds only because the earlier pass had already ended the loop.

A stricter reading costs a needless blocked marker, not less review. The first gap is already recorded as A1, deferred with a revisit trigger. The second is in neither the A1 row nor the research doc. Precise version: "…or on the cap gate's `split`, or on a `Cap-exempt:` send-back".

**Evidence:** `scripts/build-loop.sh:2470-2494`, `workflows/review-fix-loop.md:32-47`, `workflows/review-fix-loop.md:61-73`, `workflows/pr-prep.md:268`

---

## Claim 9: "**Inside a review-fix loop.** The line is still printed as derived, but where rule 4 or 5 gives it, the loop's own [exit conditions](…) decide what comes next."

**Location:** `skills/code-review/references/chat-synthesis.md:164-167`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers whether the loop goes on or ends after a rule 4 or 5 result; does not cover the early split trigger or the size re-check, which can also act after any iteration (rule 2 names the second), nor what a loop does with a rule 1 or 3 result.
**Legibility-target:** for-orchestrator-synthesis

- **Exit rule:** "A pass after which a Must Fix or Must Address finding was fixed is followed by another pass, unless it was the last". So "merge" can be too early and "re-review" can be wrong on the last pass. pr-prep step 3e says "Exit when one of the [exit conditions] holds".
- **Rule 2:** no conflict. Its sentence on later passes leaves the size limit in force "whatever next action this ladder derives".
- **Worked examples, "required final line" and SKILL.md's reminder** ("do not skip the line when the rubric is clean — rule 5 still applies"): each concerns only which line is printed, and the paragraph keeps that. Results outside a loop do not change.
- **Link:** the relative path resolves to the workflow, and `### Exit conditions (iterations 1–3)` gives the anchor `exit-conditions-iterations-13`.

**Evidence:** `skills/code-review/references/chat-synthesis.md:109-191`, `workflows/review-fix-loop.md:61-73`, `workflows/pr-prep.md` step 3e, `skills/code-review/SKILL.md:1406-1413`

---

## Claim 10: "the prompt allows the ready marker once the review-fix loop has ended on an exit condition, naming the workflow, on --start and on --prompt"

**Location:** `test/scripts/build-loop-dispatch.bats:104`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the ready line's opening text on both commands; does not pin the rest of that line (the tentative-pick clause) or that the named workflow file exists.
**Legibility-target:** for-orchestrator-synthesis

- As committed: PINS ok, exit 0.
- main's `build-loop.sh` put back: this test fails, exit 1, printing `got: - "handoff: ready", once the review-fix loop is clean…`.
- Old wording only when the tip is a handoff marker (the `--prompt` half): fails, exit 1, so the second half is pinned too.
- One earlier mutant in `mut.log`, "old wording on re-dispatch only", passed. It keyed on the dispatch number, which appears to stay 1 in this fixture, so it seems never to have applied. `mut2` replaces it, and the pass is not a gap in the test.

**Evidence:** `test/scripts/build-loop-dispatch.bats:104-113`, `SD/pins.log`, `SD/mut.log`, `SD/mut2.log`

---

## Claim 11: "the chat synthesis and the batch workflow leave a loop's end to its exit conditions", with the comment "The paragraph directly under next-action rule 5, the rule that prints \"merge\"" and both failure messages

**Location:** `test/skills/review-fix-discipline.bats:132-141`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the exact wording of both texts and the paragraph's place; does not check that the links resolve (I checked that by reading).
**Legibility-target:** for-orchestrator-synthesis

- As committed: ok, exit 0.
- main's `chat-synthesis.md` put back: fails, exit 1, with "the next-action ladder does not leave a loop's next step to its exit conditions".
- main's `parallel-worktrees.md` put back: fails, exit 1, with "parallel-worktrees.md step 4.2 does not merge an item once its loop has ended".
- A paragraph inserted between rule 5 and the note: fails, exit 1, so "directly under" is pinned.

**Evidence:** `test/skills/review-fix-discipline.bats:132-141`, `SD/pins.log`, `SD/mut.log`

---

## Claim 12: "An item whose loop has ended ([exit conditions](review-fix-loop.md#exit-conditions-iterations-13)) merges to the target without waiting for the others."

**Location:** `workflows/parallel-worktrees.md:59`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with step 4 and the link; does not say what happens to an item whose loop ends at the cap gate.
**Legibility-target:** for-orchestrator-synthesis

It matches the section's lead, "merges as soon as its loop has ended". The next item adds the test gate before landing: "Before an item's final test gate, merge the current target into its branch". The target file is in the same directory and the anchor resolves.

**Evidence:** `workflows/parallel-worktrees.md:50-64`, `workflows/review-fix-loop.md:61`

---

## Claim 13a: "The exit rule changed at cde93201. Next-action rule 5 …, the build loop's prompt and the batch workflow still told a loop to stop on \"merge\", \"clean\" or \"converges\"." and "Size: under 400 code lines against main"

**Location:** commit bab4242c, message body
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the old wording of the three texts, the commit cited, the note on the global instructions and the size; does not establish that the batch line was found by the search, as the message says.
**Legibility-target:** for-orchestrator-synthesis

main's texts read "**merge** — 0 🔴 items AND ≤2 🟡", "once the review-fix loop is clean" and "An item that converges merges". pr-prep step 1a's count at that commit is 30. The research doc lists the global instructions for the dev cycle.

**Evidence:** `git show bab4242c`, `git show -m --first-parent cde93201`

---

## Claim 13b: "Each now points to the exit conditions."

**Location:** commit bab4242c, message body
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the three texts as they stood at bab4242c; at 64a7c304 the sentence is true of all three.
**Legibility-target:** for-author

At that commit the batch workflow said only "An item whose loop has ended merges to the target", with no link or mention of the exit conditions. 64a7c304 added the link, and the pass 1 rubric records the point as C5. The branch may only add commits, so nothing is left to do.

**Evidence:** `git show bab4242c -- workflows/parallel-worktrees.md`, `workflows/parallel-worktrees.md:59`

---

## Claim 14: "Fixes A2, A3, C1, C2, C3, C5 and C6 of the pass 1 rubric … A1 and C4 are deferred to the dev cycle, with rows in the override log." and "Size: under 60 code lines against main."

**Location:** commit 64a7c304, message body
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers each ID against the commit's diff, the two override rows and the size; does not judge whether deferring A1 was right.
**Legibility-target:** for-orchestrator-synthesis

- Each listed fix is in the diff: the note's own paragraph and "still printed" (C1, C2), the link (C3, C5), and the research-doc corrections (A2, A3, C6).
- `docs/reviews/override-log.md` gains two `Defer` rows, for A1 and C4.
- The brief's criterion 2 does ask only for the exit conditions.
- Step 1a's count is 31.
- A3's fix added the "One rubric" sentence that Claim 5b finds too narrow.

**Evidence:** `git show 64a7c304`, `docs/reviews/code-review-rubric-2026-12-23-review-loop-exit-texts.md`, `docs/working/briefs/2026-12-23-review-loop-exit-texts.md`

---

## Claims Requiring Attention

### Incorrect
None.

### Stale
None.

### Mostly Accurate
- **Claim 5b** (`docs/working/research-2026-12-23-review-loop-exit-texts.md:59`): "One rubric" should be "several, for example": six rubrics have `Loop closed at` on a conditional pass, and two more on "passes with concerns".
- **Claim 8** (`scripts/build-loop.sh:2488`): leaves out the cap gate's `split` (already recorded as A1 and deferred) and the Cap-exempt send-back (recorded nowhere). A strict reading only causes a needless blocked marker.
- **Claim 13b** (commit bab4242c): "Each now points" was true of two of the three texts at that commit; fixed by 64a7c304 and recorded as C5. No action possible.

### Unverifiable
- **Claim 3c** (`docs/working/research-2026-12-23-review-loop-exit-texts.md:46`): how the author's search was run left no log; my own search supports its result.

## Goal-Alignment Note

- **Success criterion restated:** a report in the code-fact-check format, returned as the final message, with a `**Commit:** 64a7c304` header line.
- **Answered:** yes. All six items in the brief were checked. The new tests were run as committed, with each old wording put back, and with a mutant for the paragraph's place and one for the `--prompt` half.
- **Out of scope:** whether A1 should be fixed on this branch; the exit conditions themselves; `docs/reviews/` except as evidence.
- **Escalate:** when the brief for "For the dev cycle" item 2 is written, start from the eight rubrics that already have `Loop closed at` on a 🟡 pass. Practice has been looser than the skill's text.

No file in the worktree or in /workspace was changed, and no process I started is still running.
