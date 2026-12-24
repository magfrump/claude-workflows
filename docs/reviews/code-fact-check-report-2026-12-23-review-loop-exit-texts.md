# Code Fact-Check Report

**Commit:** c8e396a6
**Replication:** k=3
**Repository:** claude-workflows, branch `fix/review-loop-exit-texts`
**Scope:** `git diff main...HEAD` (full branch) and its commit messages
**Checked:** 2026-12-23
**Total claims checked:** 21
**Summary:** 17 verified, 4 mostly accurate, 0 stale, 0 incorrect, 0 unverifiable

Merged from the three replicate reports beside this one, most severe verdict first. Claim numbers are replicate 2's; its `$S` and replicate 3's `FC3` are scratch directories. Claims 13 and 17 carry replicate 3's text.

---

## Claim 1: "What exists" table: what three places said, and what they say now

**Location:** `docs/working/research-2026-12-23-review-loop-exit-texts.md:8-14`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r3: "does not establish that the new wording covers every way a loop ends"
**Verification mode:** static
**Scope:** Covers the old quotes and new wording of all three rows; does not establish that no fourth place exists (Claim 4).
**Legibility-target:** for-orchestrator-synthesis

The base commit has "once the review-fix loop is clean" (`scripts/build-loop.sh:2488` at 3af3f025). The diff removes "An item that converges merges" from `workflows/parallel-worktrees.md:59`. Rule 5 reads "**merge** — 0 🔴 items AND ≤2 🟡 items open" (`chat-synthesis.md:159`).

**Evidence:** `scripts/build-loop.sh:2488`, `workflows/parallel-worktrees.md:59`, `skills/code-review/references/chat-synthesis.md:159-167`

---

## Claim 2: "Invariants": ladder values, rules and examples unchanged; tests hold only rules 4, 5 and 1's skip-note; no code path changes; conditions stated in one file

**Location:** `docs/working/research-2026-12-23-review-loop-exit-texts.md:16-20`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified (compound)
**Replicate annotations:** r1+r3: "no test in that file pins rules 2 and 3 or the worked examples" · r1: "the global instructions still state the old rule"
**Verification mode:** static
**Scope:** Covers the diff and the named bats file; does not establish what other suites pin about the ladder.
**Legibility-target:** for-orchestrator-synthesis

- The chat-synthesis diff only adds 5 lines. The build-loop.sh diff is one line replaced inside the `cat <<PROMPT` heredoc (paraphrased — no quote available because the claim is about diff shape).
- The ladder tests in the named file are "rules 4 and 5 both count ambers open without a qualifying note" (`test/skills/code-review-assurance-contract.bats:203`) and "an architecture-review skip note satisfies rule 1(a)" (`:221`).
- S3 says "one source of truth per rule or grammar, never restated" (`docs/constraints.md:17`; excerpt ends inside the item, rest read).

**Evidence:** `test/skills/code-review-assurance-contract.bats:203-227`, `docs/constraints.md:17`

---

## Claim 3: "Prior art", "Gotchas" and "Plan"

**Location:** `docs/working/research-2026-12-23-review-loop-exit-texts.md:22-42`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Replicate verdicts:** r1=Verified (compound) · r2=Verified · r3=Verified
**Replicate annotations:** none
**Verification mode:** static
**Scope:** Covers rule 2's hand-off, FP-085 and FP-093, and where the note sits; does not establish that no other failure-pattern entry is relevant.
**Legibility-target:** for-orchestrator-synthesis

- Rule 2 "does not apply on later passes of the review-fix loop: growth during review falls under the loop's size re-check" (`chat-synthesis.md:144-146`).
- FP-093 has "symptom:three-instruction-surfaces-contradict-the-conditional-rule" (`docs/failure-patterns.md:236`). FP-085 has "read-as-license-for-lean-briefs" (`:228`).
- "On a loop's last pass 're-review' is as wrong" holds under exit 3: "The loop ends without a further pass or a cap decision" (`workflows/review-fix-loop.md:69`).

**Evidence:** `skills/code-review/references/chat-synthesis.md:140-167`, `docs/failure-patterns.md:228,236`, `workflows/review-fix-loop.md:61-74`

---

## Claim 4: "The search": the texts read and left as they are

**Location:** `docs/working/research-2026-12-23-review-loop-exit-texts.md:44-54`
**Type:** Reference / Staleness
**Verdict:** Verified
**Confidence:** Medium
**Replicate verdicts:** r1=Verified (compound) · r2=Verified · r3=Verified
**Replicate annotations:** r1+r2+r3: "the author's own search commands are not established" · r1: "'green' as the test gate is a reading, not set by step 1a"
**Verification mode:** executed
**Scope:** Covers the quoted leftovers and an independent search that found no further text giving a loop the old stop rule; does not establish that the author ran the searches as described, and a pattern search cannot rule out unusual phrasings.
**Legibility-target:** for-orchestrator-synthesis

I ran two searches: `git grep` line by line, and `python3 -I $S/search.py` (cwd /workspace/.worktrees, 2026-12-24 about 06:13Z, finished normally) with line breaks collapsed over 127 tracked files. Everything loop-related that they returned is on the author's list, already links the exit conditions, or concerns rubric status or a run's label rather than a loop's end.

- The listed quotes exist: "merges once green" (`workflows/pr-prep.md:96`), "*confirm* the branch is clean" (`:245`), "declare the branch clean" (`skills/code-review/SKILL.md:128`), "terminal clean check" (`:247`), "final, otherwise-clean pass" (`:732`).
- The rubric's status lines name "review-fix-loop's exit 2" (`rubric.md:646`).
- The guides that name a loop's end link the exit conditions: `guides/completion-signals.md:76`, `guides/pr-prep-quick-ref.md:51`, `guides/pr-review-doc-inclusion.md:35`.

Residue: the search output was shown in the terminal and not saved to a file. The script is saved.

**Evidence:** `$S/search.py`, `workflows/pr-prep.md:96,245`, `skills/code-review/SKILL.md:128,247,732`, `skills/code-review/references/rubric.md:646`

---

## Claim 5: "`scripts/confine-tests.sh --probe` exits 3; its first line is …"

**Location:** `docs/working/research-2026-12-23-review-loop-exit-texts.md:58`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Replicate verdicts:** r1=Verified (compound) · r2=Verified · r3=Verified (compound)
**Replicate annotations:** r1+r2+r3: "this sandbox only"
**Verification mode:** executed
**Scope:** Covers this sandbox's probe result; does not establish the result on a host or CI.
**Legibility-target:** for-orchestrator-synthesis

`timeout 60 scripts/confine-tests.sh --probe`, run in the worktree at about 2026-12-24T06:05Z, exited 3. Its first line was "confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run." The output was read directly and not saved to a file.

**Evidence:** `scripts/confine-tests.sh`

---

## Claim 6: "`scripts/run-tests.sh` on `review-fix-discipline`, `build-loop-dispatch`, `code-review-assurance-contract`, `code-review-format` and `code-fact-check-format`: 73 ok, exit 0. `scripts/hermeticity-lint --root .`: exit 0."

**Location:** `docs/working/research-2026-12-23-review-loop-exit-texts.md:59`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** r1+r2+r3: "does not establish that code-review-format passes"
**Verification mode:** executed
**Scope:** Covers the five-file command's count and exit codes; does not establish anything about `code-review-format`, which did not run.
**Legibility-target:** for-author

The count and both exit codes reproduce, but only four of the five named suites ran. The runner skipped the fifth and still exited 0. The author's own log says the same:

```
=== NOT RUN: 1 report-dependent suite(s) — no generated reports for their skill ===
  skills/code-review-format.bats [code-review]
```

Its "Running all tests" list names the other four. A reader would take the sentence to mean that `code-review-format`, the format suite of the skill this branch edits, passed.

Precise version: "… on the first three and `code-fact-check-format`: 73 ok, exit 0; `code-review-format` was NOT RUN (no generated reports for its skill)."

No report from passes 1 or 2 mentions this (a grep for "NOT RUN" and "code-review-format" over this branch's docs/reviews files returned nothing).

Command: `timeout 580 scripts/run-tests.sh` with the five files, cwd `$S/c`, exit 0, 2026-12-24T06:10:24Z to 06:11:47Z; then the lint, exit 0.

**Evidence:** `$S/suite.txt`, `$S/lint.txt`, /tmp/claude-1000/s/197459234517/scratchpad/2026-12-23-review-loop-exit-texts/p2/tests.txt

---

## Claim 7: "Each new pin fails with its own old wording put back."

**Location:** `docs/working/research-2026-12-23-review-loop-exit-texts.md:60`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Replicate verdicts:** r1=Verified (compound) · r2=Verified · r3=Verified
**Replicate annotations:** none
**Verification mode:** executed
**Scope:** Covers the three pins against the base wording, and the ladder pin against pass 1's wording; does not establish that they catch every weakening elsewhere in those files.
**Legibility-target:** for-orchestrator-synthesis

I restored each file from 3af3f025 one at a time and ran both tests with `bats -f`. Each time only the matching test failed (exit 1), with its own message; with the new text both pass. Command form: `timeout 300 bats -f "<test name>" <file>`, cwd `$S/c`, 2026-12-24T06:07:44Z to 06:07:49Z.

**Evidence:** `$S/pins.txt`

---

## Claim 8: The fallback pre-mortem does not fire; `/self-eval` was not run

**Location:** `docs/working/research-2026-12-23-review-loop-exit-texts.md:61-62`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1+r3: "without the two files the size (2147 lines) would fire the check" · r1+r2+r3: "does not judge whether skipping self-eval is right"
**Verification mode:** static
**Scope:** Covers the check's condition and its inputs; does not establish that skipping `/self-eval` is acceptable, only that it is disclosed and that step 3a lists it.
**Legibility-target:** for-orchestrator-synthesis

- The trigger needs `[[ -z "$PREMORTEM_EXISTS" ]]` (`workflows/pr-prep.md`, step 1c), which comes from `find docs/working … -name 'pre-mortem-*.md'`. Two tracked files match, both from other work.
- "Most of the diff is review records" holds: 2145 insertions in total, of which 31 changed lines are outside docs/.

**Evidence:** `workflows/pr-prep.md:108-126`, `workflows/pr-prep.md:160`

---

## Claim 9: Dev cycle item 1: the global instructions give the old rule in three places

**Location:** `docs/working/research-2026-12-23-review-loop-exit-texts.md:66`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r3: "does not cover AGENTS.md or GEMINI.md"
**Verification mode:** static
**Scope:** Covers the quotes, their places and the count of three; does not judge the suggested wording.
**Legibility-target:** for-orchestrator-synthesis

"re-review until clean" (`global-instructions/CLAUDE.md:29`), "merges as soon as it is clean" (`:58`) and "merges when clean" (`:119`). A search of that file for clean, green, converge, until, resolved and review-fix found no fourth.

**Evidence:** `global-instructions/CLAUDE.md:29,58,119`

---

## Claim 10: Dev cycle item 2: `Loop closed at` is tied to a clean confirming pass, and what follows without it

**Location:** `docs/working/research-2026-12-23-review-loop-exit-texts.md:67`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified (compound)
**Replicate annotations:** r3: "a used short-circuit marker and the running fact-check count also carry over" · r3: "send-back block executed: exit 0 with the line, 1 without"
**Verification mode:** static
**Scope:** Covers the rule text, the three example rubrics and both consequences; the send-back block was read, not run.
**Legibility-target:** for-orchestrator-synthesis

- "when it is clean, it adds `Loop closed at <reviewed HEAD sha>`" (`skills/code-review/SKILL.md:129-130`). The same is in `rubric.md:26-27`. Neither defines "clean" for exits 2 and 3.
- All three examples carry the line and a 🟡 CONDITIONAL PASS status, and predate cde93201. "Several" is right: a scan found six such rubrics.
- Without the line, `REVIEWED` is empty and the block does `case $REVIEWED in ''|*[!0-9a-f]*) exit 1` (`workflows/review-fix-loop.md`, "Hard cap"). The loop-pass range is then `<sha>..HEAD` (`SKILL.md:121`).

**Evidence:** `skills/code-review/SKILL.md:112-133`, `skills/code-review/references/rubric.md:22-30`, `workflows/review-fix-loop.md:33-51`

---

## Claim 11: Dev cycle item 3: the ready line and the parallel-worktrees merge line leave out the cap gate

**Location:** `docs/working/research-2026-12-23-review-loop-exit-texts.md:68`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1+r3: "exit 2 does not literally cover a row an earlier pass raised; exit 1 or 3 can hold instead" · r2: "the suggestion covers split only, not an answered escalate"
**Verification mode:** static
**Scope:** Covers the checklist quote, when the gate fires and the status of `Split` rows; does not establish how a loop would actually read the line. The suggestion covers `split` only, while the checklist also accepts an `escalate` the owner has answered.
**Legibility-target:** for-orchestrator-synthesis

- The checklist reads "or on the cap gate's written decision (`escalate`: only once the owner has answered)" (`workflows/pr-prep.md:268`).
- The gate fires "When iteration 3 ends without an exit condition met" (`workflows/review-fix-loop.md`, "Iteration 4").
- `Split` and `Waived` are closing status words (`rubric.md:232-233`), so exit 2's "its row was closed without a fix" applies.

**Evidence:** `workflows/pr-prep.md:268`, `workflows/review-fix-loop.md:65-74`, `skills/code-review/references/rubric.md:219-240`

---

## Claim 12: Dev cycle item 4: dev-cycle's SKILL.md needs no change

**Location:** `docs/working/research-2026-12-23-review-loop-exit-texts.md:69`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none
**Verification mode:** static
**Scope:** Covers every use of "clean" and a search for converge, green, loop end and exit condition; does not cover the unmerged branches that edit the file.
**Legibility-target:** for-orchestrator-synthesis

The uses are worktree or checkout state (`skills/dev-cycle/SKILL.md:428,910,1307,1421`), the reader's `clean` line (`:687,923,963`), and the word "cleanup".

**Evidence:** `skills/dev-cycle/SKILL.md:428,687,910,923,963,1307,1421`

---

## Claim 13: "'handoff: ready', once the review-fix loop has ended on one of the exit conditions in workflows/review-fix-loop.md …"

**Location:** `scripts/build-loop.sh:2488`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Mostly accurate
**Replicate annotations:** r1+r2+r3: "does not name the cap gate's split: known, rubric A1"
**Verification mode:** static
**Scope:** Covers exits 1-3, the three cap-gate options, Cap-exempt send-backs and the rest of `loop_prompt`; does not establish how a live loop reads the line after a cap split.
**Legibility-target:** for-author

- **Exits 1-3:** correct. Each says to proceed to Phase 2.
- **`abandon` and `escalate`:** correctly give no ready marker. The workflow has a build loop end an escalation with `handoff: blocked`, which the prompt's second marker fits.
- **Cap-exempt send-back:** consistent. The block needs a `Loop closed at` line, so the loop had already ended.
- **`split` at the cap (the imprecise part):** pr-prep also accepts the gate's written decision as an end, and `split` is the /away default for separable units. The line does not mention it. A strict reading ends in a blocked marker, never in an early ready one.
- **Rest of the prompt:** no conflict found. The review, tentative-pick, Status and merge-default-branch lines all agree with it.

Already recorded as rubric row A1 (Acknowledged) and dev-cycle item 3. The brief's criterion 2 asks for exit conditions only. Precise version: "… or on the cap gate's `split`".

**Evidence:** `scripts/build-loop.sh:2470-2495`, `workflows/review-fix-loop.md:32-47`, `workflows/review-fix-loop.md:61-73`, `workflows/review-fix-loop.md:91-111`, `workflows/pr-prep.md` step 3 completion criteria

---

## Claim 14: "**Inside a review-fix loop.** The line is still printed as derived, but where rule 4 or 5 gives it, the loop's own [exit conditions] decide what comes next."

**Location:** `skills/code-review/references/chat-synthesis.md:164-167`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1+r2+r3: "the size re-check and early split trigger can also act after a pass" · r3: "silent on rules 1 and 3 on the last pass"
**Verification mode:** static
**Scope:** Covers agreement with rules 1-5, rule 2's later-pass sentence, all twelve worked examples, the required final line, SKILL.md, the loop workflow and pr-prep step 3; the exit conditions are not the only control, since the size re-check and early split trigger can also act after a pass and the paragraph does not name them.
**Legibility-target:** for-orchestrator-synthesis

- pr-prep 3e: "Exit when one of the [exit conditions] holds. Otherwise repeat" (`workflows/pr-prep.md:255`). The conditions section also sends an iteration 3 with no exit to the cap gate.
- "Still printed" agrees with "do not skip the line when the rubric is clean" (`skills/code-review/SKILL.md:1410-1413`) and with "required final line".
- Rules 1 to 3 are untouched. Rule 2's own text keeps the size re-check in force "whatever next action this ladder derives". The worked examples state only the printed line.
- The relative path reaches `workflows/review-fix-loop.md`. The heading "### Exit conditions (iterations 1–3)" gives the anchor `exit-conditions-iterations-13`, the form other files already use.

**Evidence:** `skills/code-review/references/chat-synthesis.md:105-192`, `workflows/review-fix-loop.md:61-74`, `workflows/pr-prep.md:255`, `skills/code-review/SKILL.md:1410-1413`

---

## Claim 15: Test "the prompt allows the ready marker once the review-fix loop has ended on an exit condition, naming the workflow, on --start and on --prompt"

**Location:** `test/scripts/build-loop-dispatch.bats:146-155`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified (compound)
**Replicate annotations:** r1+r2: "the --prompt arm was not seen failing on its own"
**Verification mode:** executed
**Scope:** Covers the line's opening through "and your final change sets" on both commands; does not pin the rest of the line. In the old-wording run the `--start` arm fails first, so the `--prompt` arm was seen only passing.
**Legibility-target:** for-orchestrator-synthesis

It passes on the new text. With the old script it fails with `got: - "handoff: ready", once the review-fix loop is clean and…`. Command: `timeout 300 bats -f "the prompt allows the ready marker once" test/scripts/build-loop-dispatch.bats`, cwd `$S/c`, exit 0 (new, 06:07:44Z) and 1 (old, 06:07:48Z).

**Evidence:** `test/scripts/build-loop-dispatch.bats:146-155`, `$S/pins.txt`

---

## Claim 16: Test "the chat synthesis and the batch workflow leave a loop's end to its exit conditions", with its comment and messages

**Location:** `test/skills/review-fix-discipline.bats:132-141`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified (compound)
**Replicate annotations:** r1+r2: "does not check that the links resolve"
**Verification mode:** executed
**Scope:** Covers both sentences and the ladder note's position directly under rule 5; does not check that the links resolve.
**Legibility-target:** for-orchestrator-synthesis

The comment "The paragraph directly under next-action rule 5" matches the awk, which starts at `/^5\. \*\*merge\*\*/` and exits at the second blank line. Each old text makes the matching `fail` message print. The pass 1 wording, inside rule 5, fails too. Command: `timeout 300 bats -f "the chat synthesis and the batch workflow leave" test/skills/review-fix-discipline.bats`, cwd `$S/c`, exit 0 (new, 06:07:44Z) and 1 (old, 06:07:45Z, 06:07:46Z, 06:07:49Z).

**Evidence:** `test/skills/review-fix-discipline.bats:132-141`, `$S/pins.txt`

---

## Claim 17: "An item whose loop has ended (exit conditions) merges to the target without waiting for the others."

**Location:** `workflows/parallel-worktrees.md:59`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Mostly accurate
**Replicate annotations:** r1+r2+r3: "does not name the cap gate: known, rubric C7" · r1+r2+r3: "item 3's test gate still applies"
**Verification mode:** static
**Scope:** Covers agreement with step 4 and the link; does not establish that the merge skips the test gate, which the item's heading ("Merge when green") and item 3 still require.
**Legibility-target:** for-author

- It agrees with the section's lead-in, "merges as soon as its loop has ended" (`:56`), and with item 3's final gate. The link and anchor resolve.
- The imprecision is the one in claim 13: the parenthetical names only the exit conditions, while pr-prep also lets a loop end on the cap gate's decision. A strict reading delays a merge and never permits an early one.
- Already recorded as rubric row C7 (Deferred) and dev-cycle item 3.

**Evidence:** `workflows/parallel-worktrees.md:52-64`, `workflows/pr-prep.md` step 3 completion criteria

---

## Claim 18a: bab4242c: "Each now points to the exit conditions."

**Location:** commit bab4242c (message body)
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** r1+r2+r3: "true at HEAD, recorded as C5, cannot be edited"
**Verification mode:** static
**Scope:** Covers the three texts at that commit; at HEAD the statement is true of all three.
**Legibility-target:** for-author

At bab4242c the batch workflow read "An item whose loop has ended merges to the target", with no link and no mention of exit conditions (`workflows/parallel-worktrees.md:59` at bab4242c). Two of the three texts pointed there. Commit 64a7c304 added the link, and the rubric already records this as C5. No new commit can edit the message, so there is nothing to fix.

**Evidence:** `workflows/parallel-worktrees.md:59` (at bab4242c)

---

## Claim 18b: bab4242c, the rest: the three old wordings, the global-instructions note, "under 400 code lines"

**Location:** commit bab4242c (message body)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Replicate verdicts:** r1=Verified (compound) · r2=Verified · r3=Verified (compound)
**Replicate annotations:** none
**Verification mode:** static
**Scope:** Covers the old wordings, the size and the pointer to the research doc; does not establish that the brief's search is what found the batch workflow's line.
**Legibility-target:** for-orchestrator-synthesis

The words "merge", "clean" and "converges" match Claim 1. The count at that commit is 30 lines outside docs/ (paraphrased — no quote available because it is a computed diff count).

**Evidence:** `scripts/build-loop.sh:2488`, `workflows/parallel-worktrees.md:59`

---

## Claim 19: 64a7c304: fixes A2, A3, C1, C2, C3, C5, C6; A1 and C4 deferred with override-log rows; "under 60 code lines"

**Location:** commit 64a7c304 (message)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Replicate verdicts:** r1=Verified (compound) · r2=Verified · r3=Verified
**Replicate annotations:** r2+r3: "A3's fix left a wrong count, corrected in c920ba33"
**Verification mode:** static
**Scope:** Covers the named edits, the two log rows and the size; A3's fix left a wrong count, which c920ba33 discloses and corrects.
**Legibility-target:** for-orchestrator-synthesis

The rubric marks those seven rows "Fixed in pass 1's fix commit". The two rows for this branch are in `docs/reviews/override-log.md`. The size is 31 lines. The brief's criterion 2 does ask only for "one of its exit conditions".

**Evidence:** `docs/reviews/override-log.md`, `docs/working/briefs/2026-12-23-review-loop-exit-texts.md`

---

## Claim 20: c920ba33: pass 2 found no red and one new amber (A4); records C7 and C8; "31 code lines against main; this commit adds none"

**Location:** commit c920ba33 (message)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Replicate verdicts:** r1=Verified (compound) · r2=Verified · r3=Verified
**Replicate annotations:** r2+r3: "the test record it added is claim 6"
**Verification mode:** static
**Scope:** Covers the rubric's rows, the corrected text and the size; "the tests run" it records carry Claim 6's omission.
**Legibility-target:** for-orchestrator-synthesis

The rubric header reads "Pass 2 (iteration 2 of 3, confirming, full branch at 64a7c304) … No red. New rows A4, C7 and C8" (excerpt ends inside its bullet, rest read). The research doc's "One rubric" became "Several rubrics". The commit touches only docs/.

**Evidence:** `docs/reviews/code-review-rubric-2026-12-23-review-loop-exit-texts.md:1-10`

---

## Claims Requiring Attention

### Incorrect
None.

### Stale
None.

### Mostly Accurate
- **Claim 6** (`docs/working/research-2026-12-23-review-loop-exit-texts.md`, "Tests and checks"): `code-review-format` is listed among the suites that passed, but the runner skipped it (NOT RUN, no generated reports). The 73 tests are the other four suites'.
- **Claim 13** (`scripts/build-loop.sh`, the ready line): does not name the cap gate's `split`. Known: rubric A1.
- **Claim 17** (`workflows/parallel-worktrees.md`, step 4 item 2): the same omission. Known: rubric C7.
- **Claim 18a** (commit bab4242c): "Each now points to the exit conditions" was true of two of three texts then, and is true at HEAD. Known: rubric C5.

### Unverifiable
None.

## Escalations

None: every replicate escalated nothing blocking.

## Verdict stability

21 clusters. All reporting replicates agreed on 19. They disagreed on claims 13 and 17 (each Verified, Verified, Mostly accurate). Agreement rate: 90.5%.
