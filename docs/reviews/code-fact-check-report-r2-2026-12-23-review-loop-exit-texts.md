# Code Fact-Check Report

**Commit:** 64a7c304
**Repository:** /workspace/.worktrees/wt-2026-12-23-review-loop-exit-texts (branch fix/review-loop-exit-texts)
**Scope:** `git diff main...HEAD` (merge base 3af3f025). docs/reviews/ was used only as evidence; I opened the pass 1 rubric after reaching my own verdicts, to check commit 64a7c304's row IDs.
**Checked:** 2026-12-23
**Total claims checked:** 18
**Summary:** 16 verified, 2 mostly accurate, 0 stale, 0 incorrect, 0 unverifiable

The hallucination pattern log was read; no claim matches an entry. "SCRATCH" below is `/tmp/claude-1000/s/197459234517/scratchpad/2026-12-23-review-loop-exit-texts/p2/fc2`. Executed checks ran in `SCRATCH/copy`, a clone at 64a7c304.

---

## Claim 1: "cde93201 replaced restated exits with links to the exit conditions. The three edits here do the same." / "Rule 2 … already hands later loop passes to the loop's size re-check, by name."

**Location:** `docs/working/research-2026-12-23-review-loop-exit-texts.md:24`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers cde93201's workflow and guide changes, rule 2's sentence and the three edits at HEAD; does not establish that the prompt's reference is a clickable link (it is a path in plain text).

- cde93201 changed `- [ ] No **Must Fix** items remain` to `One of the [exit conditions](…) holds` in `guides/pr-prep-quick-ref.md:51`, and did the same in pr-prep step 3e and two other guides.
- Rule 2 reads "growth during review falls under the loop's size re-check (`workflows/review-fix-loop.md` § Size re-check)" (`chat-synthesis.md:144-146`; excerpt ends mid-rule, the rest read).

**Evidence:** `skills/code-review/references/chat-synthesis.md:138-149`, `guides/pr-prep-quick-ref.md:51`, `git diff e90b8a29 cde93201 -- workflows guides`

---

## Claim 2: "What exists" table, three rows (what each text said, and says now)

**Location:** `docs/working/research-2026-12-23-review-loop-exit-texts.md:10-14`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers old and new wording of all three places; the row 1 shorthand "at most two open ambers" leaves out rule 5's "without a qualifying author note".

- The old lines were "once the review-fix loop is clean" and "An item that converges merges".
- The new lines are at `scripts/build-loop.sh:2488` and `workflows/parallel-worktrees.md:59`, the latter with a link. The new paragraph sits under rule 5.

**Evidence:** `scripts/build-loop.sh:2488`, `workflows/parallel-worktrees.md:59`, `skills/code-review/references/chat-synthesis.md:158-167`

---

## Claim 3: Invariants: verdicts, rules and worked examples unchanged; the assurance tests "hold only rules 4 and 5 and rule 1's skip-note case"; build-loop.sh's diff "is one line inside the prompt's heredoc"; the exit conditions are stated only in review-fix-loop.md (S3)

**Location:** `docs/working/research-2026-12-23-review-loop-exit-texts.md:18-20`
**Type:** Invariant / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the diff, the ladder tests in that one `.bats` file, and restatements in the four searched directories; does not clear `global-instructions/CLAUDE.md`, which still gives a shorter, older rule (the doc's own item 1).

- The chat-synthesis diff only adds five lines; no rule or example line changes.
- The ladder tests are `@test "rules 4 and 5 both count ambers…"` (`:203`) and `@test "an architecture-review skip note satisfies rule 1(a)"` (`:221`). A separate test ties the single-sample label to "merge" (`:138`), but it does not test a ladder rule.
- The build-loop.sh change replaces one line between `cat <<PROMPT` and `PROMPT`.
- S3 reads "one source of truth per rule or grammar, never restated" (`docs/constraints.md:17`).

**Evidence:** `test/skills/code-review-assurance-contract.bats:138-227`, `scripts/build-loop.sh:2456-2494`, `docs/constraints.md:17`

---

## Claim 4: Gotchas: FP-085 and FP-093 are returned by the named grep, and FP-093 is the same cause and fix

**Location:** `docs/working/research-2026-12-23-review-loop-exit-texts.md:28-31`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the two entries and the pattern's hits (17 lines); does not judge whether skipping a new entry is the right call.

- FP-093: `symptom:three-instruction-surfaces-contradict-the-conditional-rule cause:instruction-drift fix:align-the-contract` (`docs/failure-patterns.md:236`).
- FP-085: `symptom:k3-uniformity-clause-read-as-license-for-lean-briefs` (`:228`).

**Evidence:** `docs/failure-patterns.md:228`, `docs/failure-patterns.md:236`

---

## Claim 5: Plan: one sentence directly under rule 5, "where the note both rules share already is"; covers rule 4; the prompt names the workflow by repo path "as its review line names the rubric file"

**Location:** `docs/working/research-2026-12-23-review-loop-exit-texts.md:35-42`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers placement and naming; does not establish design merit. The plan's "each pin fails on the old wording" is claims 14 and 15.

- The shared note is `**Qualifying author note.** An amber counts as resolved for rules 4 and 5…` (`chat-synthesis.md:169`), directly after the new paragraph.
- The review line in the prompt names `skills/code-review/references/rubric.md`.

**Evidence:** `skills/code-review/references/chat-synthesis.md:158-176`, `scripts/build-loop.sh:2470`

---

## Claim 6: "The search": what was searched, and the texts left as they are

**Location:** `docs/working/research-2026-12-23-review-loop-exit-texts.md:44-54`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** Medium. The search is a pattern search, and two of the "why left" reasons are interpretation.
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers my own two searches of 127 tracked files in the four directories (line by line, and with line breaks collapsed) and each listed place; does not establish that the list names every hit read, or that the author ran the searches described.

- I found no other text in those directories that tells a loop to stop on "clean", "merge" or "fixed" (paraphrased — no quote available because the claim is an absence of matches).
- Guides that name a loop's end link to the exit conditions: `completion-signals.md`, `pr-prep-quick-ref.md:51` and `pr-review-doc-inclusion.md`. `guides/README.md:15` says only "re-review, exit".
- `rubric.md:646` does name exit 2: "shipping on it is review-fix-loop's exit 2".
- The list is not a full hit list. Two more lines of the same harmless summary kind match its topic: "every pass except the terminal clean check" (`skills/code-review/SKILL.md:247`) and "`pr-prep` runs the final, otherwise-clean pass" (`:732`).
- pr-prep step 1a says "each lower unit runs its own review-fix loop and merges once green". Reading "green" as the test gate fits `parallel-worktrees.md` step 4 item 3, but step 1a does not say so itself.

**Evidence:** `SCRATCH/search.txt`, `workflows/pr-prep.md:96`, `workflows/pr-prep.md:244-246`, `skills/code-review/references/rubric.md:194`, `:646`, `skills/code-review/SKILL.md:128`, `workflows/parallel-worktrees.md:2`, `:59-60`

---

## Claim 7: Dev cycle item 1: "`global-instructions/CLAUDE.md` still gives the old rule in three places"

**Location:** `docs/working/research-2026-12-23-review-loop-exit-texts.md:58`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the three quotes, their places and that no fourth was found in that file; does not judge the suggested wording.

- Row 9: "re-review until clean" (`:29`).
- Batch fan-out step 4: "merges as soon as it is clean" (`:58`).
- "How workflows compose", first bullet: "merges when clean" (`:119`).
- The same search of README.md, AGENTS.md, patterns/ and hooks/ found no others.

**Evidence:** `global-instructions/CLAUDE.md:29`, `:58`, `:119`

---

## Claim 8a: Item 2, mechanism: the line is tied to a clean confirming pass; "clean" is undefined for exits 2 and 3; without the line, a later pass reviews only the delta and the send-back block refuses

**Location:** `docs/working/research-2026-12-23-review-loop-exit-texts.md:59`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the instruction text and the block's exit code with and without the line on an otherwise identical rubric; does not establish what a live loop does when it reads "clean".

- SKILL.md: "when it is clean, it adds `Loop closed at <reviewed HEAD sha>`" (`:129-130`). rubric.md:26-27 says the same. Neither defines "clean".
- Range: "the scope is `<sha>..HEAD`" unless the file carries the line (`SKILL.md:119-125`).
- The block, run on a rubric with only the `Commit:` line, exits 1. With `Loop closed at` added it exits 0.
- Provenance: `bash SCRATCH/sb.sh SCRATCH`, cwd `SCRATCH/copy`, block exits 1 and 0, 2026-12-23T21:59:51-08:00.

**Evidence:** `SCRATCH/sb.txt`, `skills/code-review/SKILL.md:112-131`, `skills/code-review/references/rubric.md:22-30`, `workflows/review-fix-loop.md:35-50`

---

## Claim 8b: "(One rubric from before the rule change has the line on a conditional pass: …fix-refused-range-line-conflict.md.)"

**Location:** `docs/working/research-2026-12-23-review-loop-exit-texts.md:59`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers rubrics with a line-start `Loop closed at` and a `🟡 CONDITIONAL PASS` status; does not cover the two marked "PASSES WITH CONCERNS", which also have the line.

The named rubric fits: `Loop closed at 9e19b98e`, `Status: 🟡 CONDITIONAL PASS`. It is one of at least six, all from before cde93201. The other five, under `docs/reviews/code-review-rubric-`:
- `2026-12-02-live-verify-hook-wording-fixes.md`
- `2026-12-02-feat-reader-test-high-stakes-entries.md`
- `2026-12-06-chore-retire-self-improvement.md`
- `2026-12-06-removal-stale-comments.md`
- `2026-12-15-critic-report-names.md`

Two of these closed on what is now an exit-3 shape. The removal-stale-comments status reads "A9-A14, fixed at 0e7ffd5c after the pass, doc-only and not re-reviewed" (`:7`), and critic-report-names has the final pass's ambers "fixed in 6cfd5a3d or acknowledged". So loops have commonly written the line on such endings; "one rubric" reads as a lone exception.

Precise version: "At least six rubrics from before the rule change have the line on a conditional pass, for example …".

**Evidence:** `docs/reviews/code-review-rubric-2026-12-22-fix-refused-range-line-conflict.md:1-7`, `docs/reviews/code-review-rubric-2026-12-06-removal-stale-comments.md:1-7`, `docs/reviews/code-review-rubric-2026-12-15-critic-report-names.md:1-6`, `docs/reviews/code-review-rubric-2026-12-06-chore-retire-self-improvement.md:1-7`, `docs/reviews/code-review-rubric-2026-12-02-live-verify-hook-wording-fixes.md:1-6`

---

## Claim 9: Item 3: the ready line names the exit conditions, not the cap gate; pr-prep's checklist allows both; exit 2 "normally" holds after a split or waiver

**Location:** `docs/working/research-2026-12-23-review-loop-exit-texts.md:60`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium. "Normally holds" is a reading of two texts, not a stated rule.
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the checklist quote, the gate's position and the status words; does not establish how a loop will read the line after a cap `split`.

- Checklist: "or on the cap gate's written decision (`escalate`: only once the owner has answered)" (`workflows/pr-prep.md`, step 3 completion criteria).
- `Split` and `Waived` close a row (rubric.md "Status words").
- Exit 2 covers a finding where "this pass raised it and its row was closed without a fix". If every split row came from an earlier pass and the last pass raised nothing, exit 1 holds instead, so an exit still holds.

**Evidence:** `workflows/pr-prep.md:255-275`, `workflows/review-fix-loop.md:61-76`, `:98-118`, `skills/code-review/references/rubric.md:215-240`

---

## Claim 10: Item 4: "`skills/dev-cycle/SKILL.md` needs no change for this rule. Its uses of "clean" are about worktrees and the rubric reader's `clean` line."

**Location:** `docs/working/research-2026-12-23-review-loop-exit-texts.md:61`
**Type:** Staleness
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers every "clean" in the file apart from "cleanup", plus its review-fix and auto send-back text; does not cover the two unmerged branches that edit the file.

- Worktrees and tracked files: `:428`, `:910`, `:1307-1308`, `:1421`.
- The rubric reader's line: `:687`, `:923`, `:963`.
- None states when a review loop may stop.

**Evidence:** `skills/dev-cycle/SKILL.md:428`, `:687`, `:871-889`, `:910`, `:923`, `:963`, `:1307-1308`, `:1421`

---

## Claim 11: The ready-marker text: `"handoff: ready", once the review-fix loop has ended on one of the exit conditions in workflows/review-fix-loop.md and your final change sets your brief's Status line…`

**Location:** `scripts/build-loop.sh:2488`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers exits 1-3, agreement with the rest of the prompt, and that the line prints on `--start` and `--prompt`; does not cover the cap gate's `split` as a way to ready, which the line does not name.

- **Exits 1-3:** each ends the loop and says "proceed to Phase 2", so ready is right for all three.
- **`escalate`:** the workflow sends a build loop to a `handoff: blocked` marker; no conflict.
- **`split`:** the literal line omits it, though pr-prep accepts it. The strict reading blocks and never skips review. The research doc discloses this (claim 9).
- **`abandon`:** ready is not allowed, correctly. The prompt names no marker for it, which predates this branch.
- **`Cap-exempt` send-back:** the pass is uncounted, and the block needs a `Loop closed at` line, so the loop had already ended.
- **Rest of the prompt:** the review line and "re-run pr-prep's review-fix loop" after a merge are compatible.
- Provenance: `scripts/run-tests.sh test/scripts/build-loop-dispatch.bats`, cwd `SCRATCH/copy`, exit 0 (16 of 16 ok); the start time is the first line of the log.

**Evidence:** `SCRATCH/disp.txt`, `scripts/build-loop.sh:2456-2494`, `workflows/review-fix-loop.md:29-118`

---

## Claim 12: "**Inside a review-fix loop.** The line is still printed as derived, but where rule 4 or 5 gives it, the loop's own [exit conditions] decide what comes next."

**Location:** `skills/code-review/references/chat-synthesis.md:164-167`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers agreement with the ladder, the required final line, the worked examples, SKILL.md, the workflow and pr-prep step 3, and the link; does not establish what a loop does on rules 1 to 3 (the paragraph is silent), and leaves out that the early split trigger and size re-check can also decide the next step.

- **Workflow:** "exit the loop at the end of any iteration where one of these holds"; if none holds at iteration 3, the same section sends the loop to the cap gate. pr-prep 3e: "Exit when one of the [exit conditions] holds. Otherwise repeat".
- **Final line:** "The line is required even when the rubric is clean" matches "still printed as derived". SKILL.md:1410-1413 agrees.
- **Rule 2:** its size re-check "stops the loop past its limit whatever next action this ladder derives". That is a separate stop and does not contradict the paragraph.
- **Worked examples:** all 12 give only the derived line, which does not change.
- **Link:** the target file exists at `../../../workflows/review-fix-loop.md`, and the heading "Exit conditions (iterations 1–3)" gives the anchor `exit-conditions-iterations-13`.

**Evidence:** `skills/code-review/references/chat-synthesis.md:107-191`, `workflows/review-fix-loop.md:61-76`, `workflows/pr-prep.md:152-275`, `skills/code-review/SKILL.md:1406-1413`

---

## Claim 13: "An item whose loop has ended ([exit conditions](review-fix-loop.md#exit-conditions-iterations-13)) merges to the target without waiting for the others."

**Location:** `workflows/parallel-worktrees.md:59`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers agreement with step 4 and link resolution; does not say what an item does after the cap gate.

- The section's lead says each item "merges as soon as its loop has ended" (`:56`).
- Item 3 still gates the merge on the test gate, which fits the heading "Merge when green".
- The link target is in the same directory, and the anchor resolves.

**Evidence:** `workflows/parallel-worktrees.md:50-66`, `workflows/review-fix-loop.md:61`

---

## Claim 14: bats test "the prompt allows the ready marker once the review-fix loop has ended on an exit condition, naming the workflow, on --start and on --prompt"

**Location:** `test/scripts/build-loop-dispatch.bats:138-147`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers pass on HEAD and failure with the merge-base `build-loop.sh`; the failing run stops at `--start`, so the `--prompt` half was not seen failing separately.

- On HEAD: ok. With the old script: `not ok`, printing `got: - "handoff: ready", once the review-fix loop is clean…`.
- Provenance: `timeout 300 bats -f 'exit condition' test/scripts/build-loop-dispatch.bats`, cwd `SCRATCH/copy`; exit 0 in the run logged from 2026-12-23T21:57:42-08:00, exit 1 on the old text (run logged 21:58:30 to 21:58:35-08:00).

**Evidence:** `SCRATCH/new.txt`, `SCRATCH/mut.txt` (M5)

---

## Claim 15: bats test "the chat synthesis and the batch workflow leave a loop's end to its exit conditions", its comment "The paragraph directly under next-action rule 5" and its two messages

**Location:** `test/skills/review-fix-discipline.bats:131-141`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers exact wording, the paragraph's position and each half failing alone; does not check that the link targets exist.

Each change was made alone, and each run exited 1 with the matching message:
- **M1**, old chat-synthesis: "the next-action ladder does not leave a loop's next step…"
- **M2**, old parallel-worktrees: "parallel-worktrees.md step 4.2 does not merge an item once its loop has ended"
- **M3**, chat-synthesis as at bab4242c: fails.
- **M4**, paragraph moved below the author-note paragraph: fails, so position is pinned.

Provenance: `bash SCRATCH/mut.sh SCRATCH` (runs `bats -f 'chat synthesis and the batch' test/skills/review-fix-discipline.bats`), cwd `SCRATCH/copy`, 2026-12-23T21:58:30-08:00. On HEAD this suite plus the assurance contract suite pass 32 of 32, exit 0.

**Evidence:** `SCRATCH/mut.txt`, `SCRATCH/new.txt`

---

## Claim 16: Commit bab4242c: "Each now points to the exit conditions."

**Location:** commit bab4242c, message body
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the whole message at that commit; the rest of it is accurate (the old words "merge", "clean" and "converges"; the global-instructions note; the size, which was 30 lines).

At bab4242c the batch workflow's line read "An item whose loop has ended merges to the target…", with no link or mention of the exit conditions. Only two of the three texts pointed to them. 64a7c304 adds the link, so the statement is true at HEAD. The branch may only add commits, so there is nothing further to fix.

**Evidence:** `git show bab4242c -- workflows/parallel-worktrees.md`, `workflows/parallel-worktrees.md:59`

---

## Claim 17: Commit 64a7c304: own paragraph; fixes A2, A3, C1, C2, C3, C5, C6; A1 and C4 deferred with override-log rows; "under 60 code lines"

**Location:** commit 64a7c304, message
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the message against the diff, the pass 1 rubric rows and the override log; does not clear A3's replacement text, whose "one rubric" count is claim 8b.

- Each listed row has a matching change in the commit.
- The override log gains two rows, for A1 and C4.
- Step 1a's count gives 31 lines.
- The brief's criterion 2 does ask only for "one of its exit conditions".

**Evidence:** `docs/reviews/code-review-rubric-2026-12-23-review-loop-exit-texts.md` (tables), `docs/reviews/override-log.md` (last two rows), `docs/working/briefs/2026-12-23-review-loop-exit-texts.md`

---

## Claims Requiring Attention

### Incorrect
None.

### Stale
None.

### Mostly Accurate
- **Claim 8b** (`docs/working/research-2026-12-23-review-loop-exit-texts.md:59`): "One rubric" with `Loop closed at` on a conditional pass is at least six. Say so, with the named one as an example. It subject is the loop's own research doc, so check whether rubric.md's own-records rule puts it at 🟢.
- **Claim 16** (commit bab4242c): "Each now points" was true of two of three texts then; true at HEAD. No fix possible or needed.

### Unverifiable
None.

## Goal-Alignment Note

- **Success criterion restated:** a code-fact-check report on the full branch diff at 64a7c304, as one of three independent replicates, with the `**Commit:** 64a7c304` header.
- **Answered:** yes. All six items in the brief were checked, with the tests run against the old wording in a scratch copy. No file in the worktree was changed, and no process was left running.
- **Out of scope:** whether the wording is the best choice; how a live loop reads it; the two unmerged branches that edit `skills/dev-cycle/SKILL.md`; the full test suite (I ran three suites: review-fix-discipline, code-review-assurance-contract and build-loop-dispatch).
- **Escalate:**
  - For dev cycle item 2's future brief: at least six past loops wrote `Loop closed at` on a conditional pass, so practice already differs from the strict reading of "clean".
  - The loop prompt names no marker for the cap gate's `abandon`. This predates the branch.
