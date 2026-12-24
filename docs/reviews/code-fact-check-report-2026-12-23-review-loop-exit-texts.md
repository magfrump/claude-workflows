# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-23-review-loop-exit-texts (branch `fix/review-loop-exit-texts`, HEAD bab4242c)
**Scope:** `git diff main...HEAD` (full branch, merge base 3af3f025) plus the commit message
**Checked:** 2026-12-23
**Commit:** bab4242c
**Replication:** k=1 (loop pass, decision 031)
**Total claims checked:** 21 (16 numbered; 4, 7, 9 and 16 are split)
**Summary:** 15 verified, 6 mostly accurate, 0 stale, 0 incorrect, 0 unverifiable

Hallucination log read; no claim matches a logged pattern, and nothing here qualifies for a new entry. The research doc is `docs/working/research-2026-12-23-review-loop-exit-texts.md`, "RD" below.

**Execution provenance.** All executed claims ran in a `git archive HEAD` copy, except the send-back block, which ran read-only in the worktree. SCRATCH is `/tmp/claude-1000/s/197459234517/scratchpad/2026-12-23-review-loop-exit-texts/fc`. Runs took place 2026-12-24T05:47:21Z to 05:49:59Z. No process was left running and the worktree is unchanged.

---

## Claim 1: "[What it said / Now]" table and "The exit rule changed at cde93201"

**Location:** `docs/working/research-2026-12-23-review-loop-exit-texts.md:4-14`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the old and new wording in the three rows and cde93201 as the merge that changed the exit rule; does not establish that the new wording points to the exit conditions in every row (Claim 4b).
**Legibility-target:** for-orchestrator-synthesis

The old texts on main match the diff: `once the review-fix loop is clean` and `An item that converges merges to the target`. cde93201 replaced pr-prep 3e's "Exit when no Must Fix items remain and…" with "Exit when one of the [exit conditions]… holds".

**Evidence:** `git diff main...HEAD`, `git show cde93201 -m --first-parent`, `workflows/pr-prep.md:255`

---

## Claim 2: "The "Next-action derivation" tests in `test/skills/code-review-assurance-contract.bats` cover the rules [observed]."

**Location:** `docs/working/research-2026-12-23-review-loop-exit-texts.md:18`
**Type:** Architectural
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers which rules and examples the skill tests detect a change to; does not dispute the first half of the bullet, that this branch leaves the values, rules and examples unchanged (the diff confirms that).
**Legibility-target:** for-author

The tests pin rules 4 and 5 and rule 1(a)'s skip note only. The helper also stops before the examples: `sed -n '/^#### Next-action derivation/,/^\*\*Worked examples/p'` (`test/skills/code-review-assurance-contract.bats`, `derivation_flat`).

I changed four lines in the copy:
- rule 2's size and first-review condition
- both of rule 3's thresholds
- one worked example, to `rule 4 → split PR`

All 132 tests in the nine code-review and review-fix suites still passed.

Precise version: "cover rules 4 and 5 and rule 1's skip-note case; the diff shows the rest unchanged".

Command: `bats <the 8 test/skills/code-review-*.bats files> test/skills/review-fix-discipline.bats`, cwd SCRATCH/copy, exit 0, finished 05:49:59Z.

**Evidence:** `test/skills/code-review-assurance-contract.bats:195-227`, SCRATCH/mut.log

---

## Claim 3: "No code path in `scripts/build-loop.sh` changes: the diff is one line inside the prompt's heredoc"; "The exit conditions are stated only in `workflows/review-fix-loop.md` (S3…)"

**Location:** `docs/working/research-2026-12-23-review-loop-exit-texts.md:19-20`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the script's diff hunk and the places in the four searched directories that name the exits; does not establish anything about `global-instructions/` (Claim 8).
**Legibility-target:** for-orchestrator-synthesis

The hunk is one replaced line inside `cat <<PROMPT` in `loop_prompt`. S3 reads "one source of truth per rule or grammar, never restated" (`docs/constraints.md:17`).

**Evidence:** `scripts/build-loop.sh:2488`, `docs/constraints.md:17`

---

## Claim 4a: "Rule 2 of the same ladder already hands later loop passes to the loop's size re-check, by name. cde93201 replaced restated exits with links to the exit conditions."

**Location:** `docs/working/research-2026-12-23-review-loop-exit-texts.md:24`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers rule 2's wording and cde93201's edits to pr-prep and the guides; does not cover "Both edits here do the same" (Claim 4b).
**Legibility-target:** for-orchestrator-synthesis

Rule 2: "growth during review falls under the loop's size re-check (`workflows/review-fix-loop.md` § Size re-check)".

**Evidence:** `skills/code-review/references/chat-synthesis.md:144-147`, `git show cde93201 -m --first-parent`

---

## Claim 4b: "Both edits here do the same." / "so each text points to the one that owns the rule"

**Location:** `docs/working/research-2026-12-23-review-loop-exit-texts.md:24`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers which edits name or link the owning file; does not say the third edit's wording is wrong (Claim 15 verifies it).
**Legibility-target:** for-author

The branch makes three edits, as the doc's own table lists. Two point to the owner: rule 5 by link, the prompt by file name. The third, "An item whose loop has ended merges to the target" (`workflows/parallel-worktrees.md:59`), names neither the exit conditions nor `review-fix-loop.md`, and step 4 has no link to them. It only stops giving its own condition.

The same overstatement is in RD's FP-093 bullet ("each text points to the one that owns the rule") and in the commit message (Claim 16a).

**Evidence:** `workflows/parallel-worktrees.md:50-64`, `docs/working/research-2026-12-23-review-loop-exit-texts.md:24,29`

---

## Claim 5: "Failure-pattern grep: FP-085, FP-093 (the two that bear on this work, of those that `…` returns)" and their glosses

**Location:** `docs/working/research-2026-12-23-review-loop-exit-texts.md:28-31`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that both entries exist, are returned by the pattern and match their glosses; does not judge whether others also bear on the work.
**Legibility-target:** for-orchestrator-synthesis

FP-085 is `k3-uniformity-clause-read-as-license-for-lean-briefs`. FP-093 is `three-instruction-surfaces-contradict-the-conditional-rule`. Both have `cause:instruction-drift`.

**Evidence:** `docs/failure-patterns.md:228`, `docs/failure-patterns.md:236`

---

## Claim 6: "on a loop's last pass "re-review" is as wrong as "merge" is earlier" / "The prompt names the workflow file by its repo path, as its review line names the rubric file."

**Location:** `docs/working/research-2026-12-23-review-loop-exit-texts.md:41-42`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the exit-3 case and the path precedent in the prompt; does not establish that the path resolves when a build loop runs in a repo without `workflows/` (the rubric path has the same limit).
**Legibility-target:** for-orchestrator-synthesis

Exit 3: "The loop ends without a further pass or a cap decision". The prompt's review line already cites `(skills/code-review/references/rubric.md)`.

**Evidence:** `workflows/review-fix-loop.md:61-73`, `scripts/build-loop.sh:2478,2488`

---

## Claim 7a: "The search": what was searched, and that no old-rule text remains in the four directories

**Location:** `docs/working/research-2026-12-23-review-loop-exit-texts.md:46-48`
**Type:** Staleness
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the outcome of my own search with line breaks collapsed over tracked non-JSON, non-output files, plus line greps; does not reproduce the author's exact runs, and the "left as they are" list is not a full list of matches.
**Legibility-target:** for-orchestrator-synthesis

87 hits. None still tells a loop to stop on "clean", "merge" or "fixed".

These descriptive hits are not named in RD's list. All describe the confirming pass or summarise a file, so none gives an exit rule:
- `skills/code-review/SKILL.md:128`, "the one run to declare the branch clean"
- `skills/code-review/SKILL.md:248`, "the terminal clean check"
- `skills/code-review/SKILL.md:732`, "otherwise-clean pass"
- `workflows/parallel-worktrees.md:2` (front matter), "merging each item on its own as soon as it passes". This one is closest to the old wording.

Command: `python3 -I SCRATCH/search.py`, cwd the worktree, exit 0, about 05:47Z.

**Evidence:** SCRATCH/hits.txt, `workflows/parallel-worktrees.md:2`

---

## Claim 7b: "`skills/code-review/references/rubric.md`, "To pass review": the rubric's status, not a loop's end. It already names exit 2."

**Location:** `docs/working/research-2026-12-23-review-loop-exit-texts.md:52`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers where the rubric reference names exit 2; does not dispute leaving the passage alone.
**Legibility-target:** for-author

The "To pass review" passage does not name exit 2. It reads "all 🔴 items must be resolved. All 🟡 items must be either fixed or carry a qualifying author note…" (`rubric.md:194-197`). The mention is about 450 lines later, in the status-line rules: "shipping on it is review-fix-loop's exit 2" (`rubric.md:646`).

Precise version: "the file's status-line rules already name exit 2".

**Evidence:** `skills/code-review/references/rubric.md:194-197`, `skills/code-review/references/rubric.md:646`

---

## Claim 7c: the other "left as they are" entries (pr-prep 1a, "Merge when green", pr-prep 3d, `guides/`)

**Location:** `docs/working/research-2026-12-23-review-loop-exit-texts.md:50-53`
**Type:** Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the quotes, their places and the guides' links; "green names the test gate" is a reasonable reading, since neither workflow defines "green".
**Legibility-target:** for-orchestrator-synthesis

The guides that name a loop's end all link to the exit conditions: `completion-signals.md:76`, `pr-prep-quick-ref.md:51`, `pr-review-doc-inclusion.md:35`. Item 3 of the batch workflow's step 4 ("Gate on what will land") supports the test-gate reading.

**Evidence:** `workflows/pr-prep.md:96`, `workflows/pr-prep.md` step 3d, `workflows/parallel-worktrees.md:59-60`

---

## Claim 8: "`global-instructions/CLAUDE.md` still gives the old rule in three places."

**Location:** `docs/working/research-2026-12-23-review-loop-exit-texts.md:57`
**Type:** Staleness
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the three quotes, their places, that a search finds no fourth, and that the installed copy is identical; does not assess the suggested wording.
**Legibility-target:** for-orchestrator-synthesis

Line 29: "re-review until clean". Line 58: "merges as soon as it is clean". Line 119: "merges when clean". The brief's search scope is `skills/`, `workflows/`, `guides/` and `scripts/`.

**Evidence:** `global-instructions/CLAUDE.md:29,58,119`

---

## Claim 9a: "`Loop closed at` is written only by a clean confirming pass… A loop that ends on exit 2… or exit 3… is over too, but its rubric gets no such line."

**Location:** `docs/working/research-2026-12-23-review-loop-exit-texts.md:58`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the written instruction and one counter-example in the committed rubrics; does not establish how often loops write the line after a non-clean end.
**Legibility-target:** for-author

The instruction is as quoted: "when it is clean, it adds `Loop closed at <reviewed HEAD sha>`" (`skills/code-review/SKILL.md:129-130`, `rubric.md:26-27`).

"Gets no such line" is firmer than the texts and the record support:
- Neither file defines "clean" for this step. A loop whose ambers are all acknowledged can read `✅ PASSES REVIEW`, which `chat-synthesis.md` treats as a clean run.
- `docs/reviews/code-review-rubric-2026-12-22-fix-refused-range-line-conflict.md` carries `Loop closed at 9e19b98e` with status `🟡 CONDITIONAL PASS`. Its A2 is `Acknowledged`, and A16-A18 were fixed in "the commit that writes pass 3 here". That loop predates the new exit rule.

Precise version: "the instructions give it no such line, as 'clean' is undefined for exits 2 and 3". This matters because the item is handed on as input to a brief.

**Evidence:** `skills/code-review/SKILL.md:128-131`, `skills/code-review/references/rubric.md:26-28`, `docs/reviews/code-review-rubric-2026-12-22-fix-refused-range-line-conflict.md:1-2`

---

## Claim 9b: "Two things follow": a later loop pass reviews only what changed since the stamp; the send-back block refuses without the line

**Location:** `docs/working/research-2026-12-23-review-loop-exit-texts.md:58`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a `--loop-pass` run with no range flag and an ancestor stamp other than HEAD, and the block's missing-line branch; does not establish that these are the only consequences.
**Legibility-target:** for-orchestrator-synthesis

SKILL Step 1: "the scope is `<sha>..HEAD`", with full-branch scope if the closed line is present. I ran the block with a rubric stamped at HEAD: exit 1 without the line, exit 0 with it.

Command: `RUBRIC=SCRATCH/nolclose.md bash SCRATCH/block.sh` (exit 1), then with `close.md` (exit 0), cwd the worktree, 05:48:22Z. The block prints nothing, so there is no output log; the script and both inputs are saved in SCRATCH.

**Evidence:** `skills/code-review/SKILL.md:112-127`, `workflows/review-fix-loop.md` (send-back block), SCRATCH/block.sh, SCRATCH/nolclose.md, SCRATCH/close.md

---

## Claim 10: "`skills/dev-cycle/SKILL.md` needs no change for this rule. Its uses of "clean" are about worktrees and the rubric reader's `clean` line."

**Location:** `docs/working/research-2026-12-23-review-loop-exit-texts.md:59`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every whole-word "clean" in the file and a grep for "converge", "exit cond" and "cap decision"; does not cover the pending branches that edit the file.
**Legibility-target:** for-orchestrator-synthesis

Lines 428, 910, 1307-1308 and 1421 concern worktrees, checkouts or tracked files. Lines 687, 923 and 963 concern the rubric reader's line.

**Evidence:** `skills/dev-cycle/SKILL.md:428,687,910,923,963,1307,1421`

---

## Claim 11: ""handoff: ready", once the review-fix loop has ended on one of the exit conditions in workflows/review-fix-loop.md"

**Location:** `scripts/build-loop.sh:2488`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers exits 1-3, the cap gate, Cap-exempt send-backs and the other lines of the prompt; does not establish how a loop would act in the gap below.
**Legibility-target:** for-author

What holds:
- **Exits 1, 2 and 3:** all three proceed to Phase 2, so ready is right for each.
- **Cap-exempt send-back:** the block needs `Loop closed at`, so the loop had already ended; "has ended" holds.
- **`escalate`:** unanswered, it ends "with a `handoff: blocked` marker", which matches the prompt's blocked line.
- **`split`:** mostly covered. `Split` closes a row, so the remainder can meet exit 2.
- **The rest of the prompt:** no line contradicts this one, including the "re-run pr-prep's review-fix loop" line after a merge.

What is missing: the cap gate's decision as a way to finish. pr-prep's checklist reads "The loop ended on one of the exit conditions, **or on the cap gate's written decision** (`escalate`: only once the owner has answered)" (`workflows/pr-prep.md:268`). `guides/completion-signals.md:76` and `guides/pr-review-doc-inclusion.md:35` also name the gate.

Read literally, a loop re-dispatched after the owner answers an `escalate` with "ship it" may meet no numbered exit and so has no ready condition. The prompt also names no marker for `abandon`. Both gaps existed under the old "is clean" wording, and the new text does what the brief's criterion 2 asks. Adding "or on its cap gate's decision" would match pr-prep.

**Evidence:** `scripts/build-loop.sh:2470-2495`, `workflows/review-fix-loop.md` (Hard cap to Iteration 4 gate), `workflows/pr-prep.md:268`, `skills/code-review/references/rubric.md:219-240`

---

## Claim 12: "Inside a review-fix loop, neither this rule nor rule 4 decides what comes next: the loop's own [exit conditions](…) do."

**Location:** `skills/code-review/references/chat-synthesis.md:162-164`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with the loop doc, pr-prep 3e, rules 1-4, all 12 worked examples and SKILL.md, plus the link and anchor; does not say what rules 1 and 3 mean inside a loop, which the sentence leaves alone.
**Legibility-target:** for-orchestrator-synthesis

- **Loop doc:** the section decides both ways. It ends the loop, sends a pass with fixes to "another pass, unless it was the last", or hands over to the cap gate. pr-prep 3e says the same by link.
- **Rule 2:** its later-pass sentence is about the size re-check, a separate matter.
- **Worked examples:** they give only the printed line, which does not change. SKILL.md:1410 still requires that line, and the sentence does not remove it.
- **Link:** the relative path resolves, and the heading "Exit conditions (iterations 1–3)" slugs to `exit-conditions-iterations-13`.

**Evidence:** `skills/code-review/references/chat-synthesis.md:126-188`, `workflows/review-fix-loop.md:61-77`, `workflows/pr-prep.md:255`, `skills/code-review/SKILL.md:1410`

---

## Claim 13: "the prompt allows the ready marker once the review-fix loop has ended on an exit condition, naming the workflow, on --start and on --prompt"

**Location:** `test/scripts/build-loop-dispatch.bats:104`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a pass on the new wording and a failure on main's `build-loop.sh`; the old-wording run failed on `--start`, so the `--prompt` half was seen only passing.
**Legibility-target:** for-orchestrator-synthesis

With main's script the test failed at line 111 and printed `got: - "handoff: ready", once the review-fix loop is clean…`.

Command: `bats -f 'ready marker once' test/scripts/build-loop-dispatch.bats`, cwd SCRATCH/copy, exit 0 (new) and 1 (old), from 05:47:21Z.

**Evidence:** SCRATCH/new2.log, SCRATCH/old3.log

---

## Claim 14: "the chat synthesis and the batch workflow leave a loop's end to its exit conditions" (test name and three failure messages)

**Location:** `test/skills/review-fix-discipline.bats:132`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each assertion failing on its own old text, with its own message; the test pins exact sentences and would not notice a contradicting sentence added elsewhere.
**Legibility-target:** for-orchestrator-synthesis

With only `chat-synthesis.md` reverted it failed at line 138 (the rule 5 message). With only `parallel-worktrees.md` reverted it failed at line 140 (the step 4.2 message). On the branch all 11 tests in the file pass, as does the assurance-contract suite.

Command: `bats -f 'chat synthesis and the batch' test/skills/review-fix-discipline.bats`, cwd SCRATCH/copy, exit 1 for each old file; the whole file exits 0 on the branch, from 05:47:21Z.

**Evidence:** SCRATCH/old1.log, SCRATCH/old2.log, SCRATCH/new1.log, SCRATCH/new3.log

---

## Claim 15: "An item whose loop has ended merges to the target without waiting for the others."

**Location:** `workflows/parallel-worktrees.md:59`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with the rest of step 4; does not cover the cases where an ended loop does not merge (`abandon`) or has not ended (`escalate`, which "does not close the loop"), which it leaves to pr-prep.
**Legibility-target:** for-orchestrator-synthesis

It matches the step's lead-in, "merges as soon as its loop has ended" (line 56). Item 3's gate on the merged tree still applies before landing, and the "When green" heading does not conflict.

**Evidence:** `workflows/parallel-worktrees.md:50-64`, `workflows/review-fix-loop.md` (Iteration 4 gate)

---

## Claim 16a: "Each now points to the exit conditions."

**Location:** commit bab4242c, message body
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the three edited texts; the subject line, "leave a loop's end to its exit conditions in three texts", is accurate.
**Legibility-target:** for-author

True of rule 5 and the prompt. The batch workflow's line says only "whose loop has ended" and names no exit conditions (see Claim 4b).

Precise version: "The first two now point to the exit conditions; the third says only that the loop has ended."

**Evidence:** `workflows/parallel-worktrees.md:59`, `git log -1`

---

## Claim 16b: the rest of the commit message

**Location:** commit bab4242c, message body
**Type:** Reference / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the old wordings, the global-instructions note and the size; does not establish that the batch line "was found by the brief's search", which is process history.
**Legibility-target:** for-orchestrator-synthesis

The size command from pr-prep step 1a gives 30 code lines, under 400. RD does list the global-instructions places.

Command: `git diff --numstat main...HEAD -- <step 1a pathspec> | awk …`, cwd the worktree, exit 0, about 05:47Z. The output was the single number 30, not saved to a file.

**Evidence:** `git log -1`, `git diff --numstat main...HEAD`, `docs/working/research-2026-12-23-review-loop-exit-texts.md:57`

---

## Claims Requiring Attention

### Incorrect
None.

### Stale
None.

### Mostly Accurate
- **Claim 2** (`docs/working/research-2026-12-23-review-loop-exit-texts.md:18`): the named tests cover rules 4, 5 and 1(a) only; changes to rules 2 and 3 and a worked example passed all 132 tests.
- **Claim 4b** (`docs/working/research-2026-12-23-review-loop-exit-texts.md:24`, also `:29`): there are three edits, not two, and the batch-workflow one points to nothing.
- **Claim 7b** (`docs/working/research-2026-12-23-review-loop-exit-texts.md:52`): exit 2 is named in the rubric file's status-line rules (`:646`), not in the "To pass review" passage.
- **Claim 9a** (`docs/working/research-2026-12-23-review-loop-exit-texts.md:58`): "gets no such line" is too firm; "clean" is undefined for exits 2 and 3, and one committed rubric has the line after a non-clean end.
- **Claim 11** (`scripts/build-loop.sh:2488`): omits the cap gate's decision, which pr-prep's checklist and two guides name as a way a loop ends; the gap predates this branch.
- **Claim 16a** (commit bab4242c): "Each now points" is true of two of the three texts.

### Unverifiable
None.

## Goal-Alignment Note

- **Success criterion restated:** a k=1 fact-check of the branch diff, in the code-fact-check format, returned as the final message.
- **Answered:** all six requested checks. Rule 5's sentence and its link hold (12). The prompt is true for exits 1-3 but leaves out the cap gate (11). The batch line agrees with its section (15). Both new tests fail on the old wording (13, 14). The research doc (1-10) and commit message (16) are checked, with a search of my own.
- **Out of scope:** the exit conditions themselves, the suggested rewording for the global instructions, the full test gate, and code quality.
- **Escalate:** nothing blocks landing; no finding is behavioural. One judgment for the orchestrator is whether Claim 11 gets a few added words now or goes to the dev cycle: the brief's criterion 2 is already met as written, and changing the line also changes its test pin.
