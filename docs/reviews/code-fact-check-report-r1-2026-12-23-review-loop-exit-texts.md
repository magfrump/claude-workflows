# Code Fact-Check Report

**Commit:** 64a7c304
**Repository:** /workspace/.worktrees/wt-2026-12-23-review-loop-exit-texts (claude-workflows)
**Scope:** `git diff main...HEAD`, branch fix/review-loop-exit-texts (full branch; docs/reviews/ as evidence only)
**Checked:** 2026-12-23
**Total claims checked:** 21 (claims 14 and 18 split into a and b, so 23 verdicts)
**Summary:** 21 verified, 2 mostly accurate, 0 stale, 0 incorrect, 0 unverifiable

Hallucination log read; no claim matches a logged pattern. No new entry is warranted.
The pass 1 rubric was opened only after the other verdicts were formed, to check the commit message that cites its row IDs. The other pass 1 reports were not opened.

**Execution provenance.** `$D` = /tmp/claude-1000/s/197459234517/scratchpad/2026-12-23-review-loop-exit-texts/p2/fc1. The tests ran in `$D/copy`, a `git archive` of 64a7c304. No process is left running.
- E1, 2026-12-24T05:57:19Z: `bats -f 'exit condition|review-fix loop has ended' test/skills/review-fix-discipline.bats test/scripts/build-loop-dispatch.bats` → exit 0, 3 of 3 ok. Output: `$D/new.log`.
- E2, 05:57:22Z to 05:57:26Z: `bats -f 'leave a loop|review-fix loop has ended'` on the same two files, with `main`'s version of one source file put back at a time → exit 1 each time. Output: `$D/old.log`.
- E3, just before 05:58:42Z: four further mutations with the same command. Then `bats test/skills/review-fix-discipline.bats test/skills/code-review-assurance-contract.bats` on the restored files → exit 0, 32 ok. Output: `$D/suite.log`. The mutation results went to the terminal only; no log file holds them.
- E4, 05:58:42Z, cwd `$D/r` (throwaway repo): the send-back block run with `RUBRIC=docs/r.md bash ../block.sh`, without and with a `Loop closed at` line → exits 1 and 0. Output: `$D/block.log`.

---

## Claim 1: "The exit rule changed at cde93201 and texts that say "merge" or "clean" were left behind."

**Location:** `docs/working/research-2026-12-23-review-loop-exit-texts.md:4`
**Type:** Reference / Staleness
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers cde93201 changing the exit rule and the three texts still holding old wording on `main`; does not establish that no fourth text exists (claim 11).
**Legibility-target:** for-orchestrator-synthesis

The merge's diff removes "No Must Fix items remain and every Must Address item is resolved or acknowledged…" from exit 1 and adds "The pass raised no new Must Fix or Must Address finding" (`workflows/review-fix-loop.md:67`). cde93201 is an ancestor of HEAD (paraphrased — no quote available because this is a `git merge-base --is-ancestor` result).

**Evidence:** `workflows/review-fix-loop.md:61-73`, `git diff e90b8a29 c8d93765`

---

## Claim 2: "What exists" table, three rows (what each text said, and says now)

**Location:** `docs/working/research-2026-12-23-review-loop-exit-texts.md:12-14`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the old and new wording of the three texts; does not establish the consequences of the new wording (claims 15, 16, 21).
**Legibility-target:** for-orchestrator-synthesis

The branch diff shows the old "once the review-fix loop is clean" and "An item that converges merges to the target". The new text is "once the review-fix loop has ended on one of the exit conditions in workflows/review-fix-loop.md" (`scripts/build-loop.sh:2488`) and "An item whose loop has ended ([exit conditions](…)) merges" (`workflows/parallel-worktrees.md:59`).

**Evidence:** `scripts/build-loop.sh:2488`, `workflows/parallel-worktrees.md:59`, `skills/code-review/references/chat-synthesis.md:164-167`

---

## Claim 3: "The five next-action values, the rules that pick them and the worked examples do not change… the tests in `test/skills/code-review-assurance-contract.bats` hold only rules 4 and 5 and rule 1's skip-note case."

**Location:** `docs/working/research-2026-12-23-review-loop-exit-texts.md:18`
**Type:** Invariant / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the diff of chat-synthesis.md and that test file's ladder tests; does not establish that anything pins rules 2 and 3 or the worked examples.
**Legibility-target:** for-orchestrator-synthesis

`diff` of the file against `main` shows only the added paragraph plus a blank line (paraphrased — no quote available because the claim is about absence of other changes). The two ladder tests are "rules 4 and 5 both count ambers open without a qualifying note" (`:203`) and "an architecture-review skip note satisfies rule 1(a)" (`:221`). A label test in the same file also greps for "merge" (`:142`), but it pins the single-sample label, not a rule.

**Evidence:** `test/skills/code-review-assurance-contract.bats:138-146`, `:199-224`

---

## Claim 4: "No code path in `scripts/build-loop.sh` changes: the diff is one line inside the prompt's heredoc."

**Location:** `docs/working/research-2026-12-23-review-loop-exit-texts.md:19`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the script's diff against `main` and the prompt being printed by `--start` and `--prompt`; does not establish anything about the rest of the script.
**Legibility-target:** for-orchestrator-synthesis

The diffstat is "1 insertion(+), 1 deletion(-)". The line sits in the second `cat <<PROMPT` block of `loop_prompt`. The new line adds no `$`, backtick or backslash, so the unquoted heredoc prints it literally; E1 confirms this on both options.

**Evidence:** `scripts/build-loop.sh:2470-2496`, `$D/new.log`

---

## Claim 5: "The exit conditions are stated only in `workflows/review-fix-loop.md` (S3 in `docs/constraints.md`: one source of truth per rule)."

**Location:** `docs/working/research-2026-12-23-review-loop-exit-texts.md:20`
**Type:** Architectural / Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers `skills/`, `workflows/`, `guides/` and `scripts/`, where other files link or name an exit without stating the set; does not cover the superseded shorthand in `global-instructions/CLAUDE.md`, which the doc discloses at :58.
**Legibility-target:** for-orchestrator-synthesis

S3 reads "one source of truth per rule or grammar, never restated" (`docs/constraints.md:17`). Other files mention single facts about the rule, such as "provided more than one clean pass is required, which the exit rule does not" (`skills/code-review/SKILL.md:457`), but none gives the conditions.

**Evidence:** `docs/constraints.md:17`, `workflows/review-fix-loop.md:61-73`, `skills/code-review/SKILL.md:457`

---

## Claim 6: "Rule 2 of the same ladder already hands later loop passes to the loop's size re-check, by name. cde93201 replaced restated exits with links to the exit conditions."

**Location:** `docs/working/research-2026-12-23-review-loop-exit-texts.md:24`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers rule 2's text and cde93201's edits to pr-prep and three guides; does not establish that every text was converted then.
**Legibility-target:** for-orchestrator-synthesis

Rule 2 says "growth during review falls under the loop's size re-check (`workflows/review-fix-loop.md` § Size re-check)". pr-prep step 3e went from "Exit when no Must Fix items remain…" to "Exit when one of the [exit conditions](…) holds" (`workflows/pr-prep.md:255`).

**Evidence:** `skills/code-review/references/chat-synthesis.md:142-152`, `workflows/pr-prep.md:255`

---

## Claim 7: Failure-pattern lines (FP-085, FP-093, their glosses, and the skip reason)

**Location:** `docs/working/research-2026-12-23-review-loop-exit-texts.md:28-31`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the grep returning both entries and the glosses matching them; does not judge whether the skip is the right call.
**Legibility-target:** for-orchestrator-synthesis

The quoted pattern returns both, among others. FP-093 is "three-instruction-surfaces-contradict-the-conditional-rule" and FP-085 is "k3-uniformity-clause-read-as-license-for-lean-briefs", both `cause:instruction-drift`.

**Evidence:** `docs/failure-patterns.md:228`, `docs/failure-patterns.md:236`

---

## Claim 8: "Pin each in the test file that covers its neighbours, and check that each pin fails on the old wording."

**Location:** `docs/working/research-2026-12-23-review-loop-exit-texts.md:36`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all three pins failing on `main`'s wording; does not establish that the author's own check was run as described.
**Legibility-target:** for-orchestrator-synthesis

E2: restoring any one old file fails exactly the test that pins it, with the matching message.

**Evidence:** `$D/old.log`, `test/skills/review-fix-discipline.bats:132-141`, `test/scripts/build-loop-dispatch.bats:104-113`

---

## Claim 9: The two placement notes (the sentence's position and coverage of rule 4; the repo path in the prompt)

**Location:** `docs/working/research-2026-12-23-review-loop-exit-texts.md:41-42`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the position and the "re-review is wrong on the last pass" reasoning; does not cover a last pass that leaves a finding open, where the cap gate applies.
**Legibility-target:** for-orchestrator-synthesis

The next paragraph is "**Qualifying author note.** An amber counts as resolved for rules 4 and 5". Exit 3 supports the reasoning: "The loop ends without a further pass or a cap decision" (`workflows/review-fix-loop.md:69`). The prompt's review line names "skills/code-review/references/rubric.md" in the same style.

**Evidence:** `skills/code-review/references/chat-synthesis.md:158-177`, `workflows/review-fix-loop.md:69`, `scripts/build-loop.sh:2478`

---

## Claim 10: "The search" — scope, patterns, and that nothing else needed a change

**Location:** `docs/working/research-2026-12-23-review-loop-exit-texts.md:46-48`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the outcome, by an independent search of the same four directories; does not establish that the author ran exactly the listed patterns.
**Legibility-target:** for-orchestrator-synthesis

My search collapsed line breaks and used ten pattern families (clean, green, converge, red/amber resolved, loop ends, and similar), plus line greps for review-fix, re-review and "until clean". It found no further text in the four directories telling a review-fix loop to stop on "clean", "merge" or "fixed" (paraphrased — no quote available because the claim covers absence of matches). The one item the list omits is related and appears at :59: `Loop closed at` being written "when it is clean" (`skills/code-review/SKILL.md:129`).

**Evidence:** `$D/hits`, `$D/s.py`

---

## Claim 11: "Read and left as they are" — five entries

**Location:** `docs/working/research-2026-12-23-review-loop-exit-texts.md:50-54`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the quotes, places and characterisations; does not establish that a reader could never take "merges once green" as a loop exit.
**Legibility-target:** for-orchestrator-synthesis

All quotes are present:
- "merges once green" (`workflows/pr-prep.md:96`)
- "you run to *confirm* the branch is clean" (`:245`)
- "as soon as it passes" (`workflows/parallel-worktrees.md:2`)
- "declare the branch clean" (`skills/code-review/SKILL.md:128`)
- the status line "shipping on it is review-fix-loop's exit 2" (`skills/code-review/references/rubric.md:646`)

The three guides that name the loop's end all link the exit conditions: `guides/pr-prep-quick-ref.md:51`, `guides/completion-signals.md:76`, `guides/pr-review-doc-inclusion.md:35`. `guides/README.md:15` lists "exit" only as a step.

**Evidence:** the locations quoted above, `skills/code-review/references/rubric.md:194-196`

---

## Claim 12: "`global-instructions/CLAUDE.md` still gives the old rule in three places" (dev cycle item 1)

**Location:** `docs/working/research-2026-12-23-review-loop-exit-texts.md:58`
**Type:** Reference / Staleness
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the three quotes, their places and the count; does not evaluate the suggested wording.
**Legibility-target:** for-orchestrator-synthesis

Row 9 has "re-review until clean" (`:29`). Batch fan-out step 4 has "merges as soon as it is clean" (`:58`). The first bullet of "How workflows compose" has "merges when clean" (`:119`). A grep found no fourth place.

**Evidence:** `global-instructions/CLAUDE.md:29`, `:58`, `:119`

---

## Claim 13: "`Loop closed at` is tied to a clean confirming pass, and "clean" is not defined for exits 2 and 3… nothing tells it to write the line."

**Location:** `docs/working/research-2026-12-23-review-loop-exit-texts.md:59`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the two owning texts and review-fix-loop.md; does not establish what loops do in practice (claim 14b).
**Legibility-target:** for-orchestrator-synthesis

SKILL.md step 1: "when it is clean, it adds `Loop closed at <reviewed HEAD sha>`" (`:129-130`). rubric.md: "When the final confirming pass is clean it adds `Loop closed at <sha>`" (`:26-27`). Neither defines "clean" or names an exit.

**Evidence:** `skills/code-review/SKILL.md:112-135`, `skills/code-review/references/rubric.md:22-31`, `workflows/review-fix-loop.md:61-73`

---

## Claim 14a: "Without the line, two things follow: a later loop pass reviews only what changed since the last stamp…; and the block… refuses, because it needs the line."

**Location:** `docs/working/research-2026-12-23-review-loop-exit-texts.md:59`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both named consequences; does not establish that they are the only ones (a missing line also leaves a used short-circuit marker in force and continues the `Fact-check runs:` line).
**Legibility-target:** for-orchestrator-synthesis

Step 1: "the scope is `<sha>..HEAD`", with full-branch scope only when the file carries a `Loop closed at` line or the stamp is unusable. The block has `case $REVIEWED in ''|*[!0-9a-f]*) exit 1 ;; esac` (`workflows/review-fix-loop.md:39`). E4: exit 1 without the line, exit 0 with it, on otherwise equal states.

**Evidence:** `$D/block.log`, `skills/code-review/SKILL.md:120-126`, `:752-762`, `workflows/review-fix-loop.md:34-47`

---

## Claim 14b: "(One rubric from before the rule change has the line on a conditional pass: `docs/reviews/code-review-rubric-2026-12-22-fix-refused-range-line-conflict.md`.)"

**Location:** `docs/working/research-2026-12-23-review-loop-exit-texts.md:59`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers rubrics present at cde93201 whose status is literally `🟡 CONDITIONAL PASS`; does not count near-equivalents such as `🟡 PASSES WITH CONCERNS`.
**Legibility-target:** for-author

The cited file is a true example: "Loop closed at 9e19b98e" (`:2`) and "Status: 🟡 CONDITIONAL PASS" (`:7`). It is not the only one. At least four more rubrics at cde93201 carry both:
- `code-review-rubric-2026-12-02-live-verify-hook-wording-fixes.md`
- `code-review-rubric-2026-12-06-chore-retire-self-improvement.md`
- `code-review-rubric-2026-12-06-removal-stale-comments.md` ("A9-A14, fixed at 0e7ffd5c after the pass", the shape of today's exit 3)
- `code-review-rubric-2026-12-15-critic-report-names.md` (also fixes after the last pass)

Two more have the line with `🟡 PASSES WITH CONCERNS`: 2026-12-08-feat-test-run-resume and 2026-12-09-review-post-hoc-test-run-resume.

Precise version: "Several rubrics from before the rule change have the line on a conditional pass, for example …". This matters for the follow-up brief, because loops have repeatedly read "clean" as including these endings.

**Evidence:** `docs/reviews/code-review-rubric-2026-12-22-fix-refused-range-line-conflict.md:1-7`, and the headers of the files listed, read with `git show cde93201:<file>`

---

## Claim 15: Dev cycle item 3 (the ready line omits the cap gate; `Split` and waived rows are closed; never the bare "cap gate's decision")

**Location:** `docs/working/research-2026-12-23-review-loop-exit-texts.md:60`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers pr-prep's checklist, the status words and the exit text; does not establish how a loop will actually read the line. After a split, exit 1 or 3 can be the one that holds when the split row came from an earlier pass.
**Legibility-target:** for-orchestrator-synthesis

The checklist: "or on the cap gate's written decision (`escalate`: only once the owner has answered)" (`workflows/pr-prep.md:270`). Status words: `Split`, "moved to another unit"; `Waived`, "ships unfixed", with the owner's `Q-NNN`. Exit 2: "this pass raised it and its row was closed without a fix". `abandon` is "Revert or shelve the change", so ready would be wrong there. The brief's criterion 2 names only the exit conditions, as stated.

**Evidence:** `workflows/pr-prep.md:266-271`, `skills/code-review/references/rubric.md:226-240`, `workflows/review-fix-loop.md:67-69`, `:91-111`

---

## Claim 16: "`skills/dev-cycle/SKILL.md` needs no change for this rule. Its uses of "clean" are about worktrees and the rubric reader's `clean` line."

**Location:** `docs/working/research-2026-12-23-review-loop-exit-texts.md:61`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every "clean" in that file (leaving out "cleanup") and its one mention of the review-fix loop; does not cover the versions on the two branches waiting for the owner.
**Legibility-target:** for-orchestrator-synthesis

Worktree or checkout state: `:428`, `:910`, `:1307-1308`, `:1421`. Rubric reader: `:687`, `:923`, `:963`. The only loop mention, "`pr-prep`, with its review-fix" (`:11`), gives no exit rule.

**Evidence:** `skills/dev-cycle/SKILL.md:11`, `:428`, `:687`, `:910`, `:923`, `:963`, `:1307-1308`, `:1421`

---

## Claim 17: `loop_prompt`: ready "once the review-fix loop has ended on one of the exit conditions in workflows/review-fix-loop.md"

**Location:** `scripts/build-loop.sh:2488`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers agreement with exits 1 to 3, the cap gate, Cap-exempt send-backs and the rest of the prompt; does not cover the literal gap that pr-prep also names the cap gate's decision as an ending (claim 15, already recorded as a deferral).
**Legibility-target:** for-orchestrator-synthesis

- **Exits 1 to 3:** each says to proceed to Phase 2, so ready is right.
- **Escalate:** the workflow asks for "a `handoff: blocked` marker" (`workflows/review-fix-loop.md:107`), which matches the prompt's blocked line.
- **Split:** once the rows read `Split` they are closed, so an exit then holds.
- **Abandon:** no exit holds, so ready is rightly excluded.
- **Cap-exempt send-back:** the loop had already ended, and the workflow says it "proceeds to Phase 2 of pr-prep" (`:47`), so ready stays allowed.
- **Rest of the prompt:** no conflict. The review line's "every pass but the final confirming one" matches "Only a confirming pass… can end the loop" (`:63`).

E1 shows the line printed by both `--start` and `--prompt`.

**Evidence:** `scripts/build-loop.sh:2470-2496`, `workflows/review-fix-loop.md:32-47`, `:61-111`, `$D/new.log`

---

## Claim 18a: "Inside a review-fix loop. The line is still printed as derived, but where rule 4 or 5 gives it, the loop's own exit conditions decide what comes next." — truth and agreement

**Location:** `skills/code-review/references/chat-synthesis.md:164-167`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with review-fix-loop.md, pr-prep step 3, rules 1 to 5, the worked examples, the required final line and SKILL.md; does not establish what a loop does when rules 1 or 3 fire, which the paragraph leaves to those rules.
**Legibility-target:** for-orchestrator-synthesis

- **Loop rules:** pr-prep 3e says "Exit when one of the [exit conditions](…) holds. Otherwise repeat". The linked section also covers the other outcomes: "is followed by another pass, unless it was the last" (`:63`) and "proceed to the gate below" (`:73`). So "decide what comes next" holds when no exit is met.
- **Rule 2:** no overlap. Its later-pass sentence hands size growth to the size re-check, and the new paragraph names only rules 4 and 5.
- **Worked examples:** each still derives the same printed line, because the paragraph keeps "printed as derived".
- **Required final line:** "The line is required even when the rubric is clean" (`:124`) and SKILL.md's "The chat synthesis must end with a `Recommended next action:` line" (`:1410`) both agree with "still printed".

**Evidence:** `skills/code-review/references/chat-synthesis.md:109-193`, `workflows/pr-prep.md:152-271`, `workflows/review-fix-loop.md:61-73`, `skills/code-review/SKILL.md:1406-1413`

---

## Claim 18b: the paragraph's link `../../../workflows/review-fix-loop.md#exit-conditions-iterations-13`

**Location:** `skills/code-review/references/chat-synthesis.md:166`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the repo-relative path and a GitHub-style slug; does not establish how other renderers slug the en dash.
**Legibility-target:** for-orchestrator-synthesis

The target heading is "### Exit conditions (iterations 1–3)" (`workflows/review-fix-loop.md:61`). Its computed slug is `exit-conditions-iterations-13`, the same anchor the repo's other links use.

**Evidence:** `workflows/review-fix-loop.md:61`

---

## Claim 19: New test, "the prompt allows the ready marker once the review-fix loop has ended on an exit condition, naming the workflow, on --start and on --prompt"

**Location:** `test/scripts/build-loop-dispatch.bats:104`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the ready line's opening through "your final change sets" on both options; does not pin the rest of the line.
**Legibility-target:** for-orchestrator-synthesis

It passes at HEAD. On the old script it fails with `got: - "handoff: ready", once the review-fix loop is clean…`. It also fails when only the workflow's name is dropped (E3).

**Evidence:** `$D/new.log`, `$D/old.log`

---

## Claim 20: New test, "the chat synthesis and the batch workflow leave a loop's end to its exit conditions", with its comment and two messages

**Location:** `test/skills/review-fix-discipline.bats:132-141`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the exact wording of both texts and the paragraph's place directly under rule 5; does not check that the links resolve.
**Legibility-target:** for-orchestrator-synthesis

The comment "The paragraph directly under next-action rule 5, the rule that prints "merge"" is right: the awk keeps the text between the first and second blank line after `5. **merge**`. The test fails on each old text with that text's own message (E2). It also fails when "rule 4 or" is dropped, when "converges" is put back with the link kept, and when the paragraph is moved to the end of the file (E3).

**Evidence:** `$D/old.log`, `$D/suite.log`

---

## Claim 21: "An item whose loop has ended (exit conditions) merges to the target without waiting for the others."

**Location:** `workflows/parallel-worktrees.md:59`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with step 4 and the link; does not establish that merge approval is granted, which other rules own.
**Legibility-target:** for-orchestrator-synthesis

The section's lead already says "merges as soon as its loop has ended" (`:56`). Item 3 keeps the test gate ("Before an item's final test gate…"), consistent with the bold "Merge when green". The link is a same-directory path with the anchor checked in claim 18b.

**Evidence:** `workflows/parallel-worktrees.md:50-64`, `workflows/review-fix-loop.md:61`

---

## Claim 22: Commit bab4242c: "Each now points to the exit conditions."

**Location:** commit bab4242c, message body
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that sentence at that commit; the message's other claims (the rule changed at cde93201, the three old words, the batch line found by the search, the global instructions listed, "under 400 code lines") all hold, with a measured size of 30.
**Legibility-target:** for-author

At bab4242c the batch workflow read "An item whose loop has ended merges to the target without waiting for the others", with no link or mention of the exit conditions. Two of the three texts pointed there. At HEAD all three do. The pass 1 rubric already records this as C5. The branch may only add commits, so the message cannot be edited and no action is left.

**Evidence:** `git show bab4242c -- workflows/parallel-worktrees.md`, `docs/reviews/code-review-rubric-2026-12-23-review-loop-exit-texts.md` row C5

---

## Claim 23: Commit 64a7c304: "Fixes A2, A3, C1, C2, C3, C5 and C6… A1 and C4 are deferred to the dev cycle, with rows in the override log… Size: under 60 code lines"

**Location:** commit 64a7c304, message body
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers each listed row against HEAD, the two override rows and the size count; A3's fix is present, but its new sentence carries the imprecision in claim 14b, and C5's fix makes HEAD true rather than changing the old message.
**Legibility-target:** for-orchestrator-synthesis

- **Rows:** the own paragraph (C1), "still printed" (C2), the batch link (C3, C5), the test-coverage wording (A2) and "status-line rules already name exit 2" (C6) are all at HEAD.
- **Override log:** two rows for `fix/review-loop-exit-texts` were added, citing rubric A1 and C4.
- **Size:** step 1a's command prints 31.

**Evidence:** `git diff main...HEAD -- docs/reviews/override-log.md`, `docs/reviews/code-review-rubric-2026-12-23-review-loop-exit-texts.md`

---

## Claims Requiring Attention

### Incorrect
None.

### Stale
None.

### Mostly Accurate
- **Claim 14b** (`docs/working/research-2026-12-23-review-loop-exit-texts.md:59`): "One rubric" with `Loop closed at` on a conditional pass; at least five exist. Say "Several rubrics…, for example".
- **Claim 22** (commit bab4242c message): "Each now points to the exit conditions" was true of two of the three texts at that commit. It is true at HEAD, already recorded as C5, and cannot be edited.

### Unverifiable
None.

## Goal-Alignment Note

- **Success criterion:** a report in the code-fact-check format, returned as your final message, with a `**Commit:** 64a7c304` header line.
- **Answered:** yes. All six listed areas were checked, and the test pins were executed in a scratch copy.
- **Out of scope:** the content of docs/reviews/ beyond its use as evidence; whether the deferrals of A1 and C4 are the right calls; the full test gate and `scripts/confine-tests.sh --probe`, which were not run.
- **Escalate:** none. For whoever writes the `Loop closed at` brief (dev cycle item 2): claim 14b's list shows loops have repeatedly written that line on conditional endings.
