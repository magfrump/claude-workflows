# Code Fact-Check Report

**Commit:** 290fac81
**Replication:** k=3
**Repository:** claude-workflows (branch docs/one-clean-pass-ends-loop)
**Scope:** `git diff main...HEAD` at 290fac81 (merge base 39a21299), the three commit messages, and the texts that state or use the exit rule
**Checked:** 2026-12-23
**Total claims checked:** 30
**Summary:** 18 verified, 11 mostly accurate, 0 stale, 0 incorrect, 1 unverifiable

Three runs of one brief, merged claim by claim: the most severe verdict wins. Runs grouped the claims differently, so a dash in a "Replicate verdicts" line can mean that a run checked the point inside another claim. Run 1's claims 7 and 8 (two of step 3d's phrases) sit under the claim on step 3d. Paths under `S/` or a scratch directory are the runs' own logs, which are not kept in the repo.

---

## Claim 1: "pr-prep-quick-ref: ... fix, re-review, exit when clean"

**Location:** `guides/README.md:15`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the one-line index entry; does not establish that any reader follows it in place of the checklist.
**Legibility-target:** for-author

The index line says `re-review, exit when clean` (`guides/README.md:15`). The checklist it describes now says `One of the [exit conditions](...) holds` (`guides/pr-prep-quick-ref.md:51`), and exits 2 and 3 end a loop that is not clean. The line is older than the branch and unchanged by it. Precise version: "exit on an exit condition". It is loose shorthand, not a restatement of the old rule.

**Evidence:** `guides/README.md:15`, `guides/pr-prep-quick-ref.md:51`
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** r2: "Covers the index line's one-phrase summary of the exit; does not establish that any reader follows this line instead of the linked checklist." · r3: "Covers the remaining short statements of the exit outside `docs/`; does not establish that a loop reads this index line, which is older than the branch."

---

## Claim 2: "The changed links resolve (completion-signals, pr-prep-quick-ref, pr-review-doc-inclusion, pr-prep, review-fix-loop)"

**Location:** `guides/completion-signals.md:76`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every relative link and anchor in the five changed workflow and guide files under a GitHub-style slug rule; does not establish rendering on GitHub or links in the research doc.
**Legibility-target:** for-orchestrator-synthesis

All 54 relative links (21, 28, 3, 1 and 1 a file) resolve to an existing file and heading (paraphrased — no quote available because the result is an absence of failures). For example `### Exit conditions (iterations 1–3)` (`workflows/review-fix-loop.md:61`) gives `exit-conditions-iterations-13`. Command: `python3 -I links.py /workspace/.worktrees/wt-2026-12-23-one-clean-pass-ends-loop`, cwd /tmp/claude-1000/s/660792527168/scratchpad/2026-12-23-one-clean-pass-ends-loop/r1, exit 0, 2026-12-23T22:05Z.

**Evidence:** `workflows/review-fix-loop.md:61`, `/tmp/claude-1000/s/660792527168/scratchpad/2026-12-23-one-clean-pass-ends-loop/r1/links.py`
**Replicate verdicts:** r1=Verified · r2=Verified · r3=—
**Replicate annotations:** r2: "Covers the guides' changed lines, their link targets and their agreement with the exit conditions and cap gate; does not establish anything about unchanged guide lines (see Claim 1)."

---

## Claim 3: "If none holds after 3 loops, stop and record the cap decision"

**Location:** `guides/pr-prep-quick-ref.md:53`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with the cap gate for the default bound of three; does not establish the case of a bound the owner granted, which the line leaves out.
**Legibility-target:** for-orchestrator-synthesis

The gate says `When iteration 3 ends without an exit condition met, the loop is paused at the cap.` (`workflows/review-fix-loop.md:93`).

**Evidence:** `guides/pr-prep-quick-ref.md:53`, `workflows/review-fix-loop.md:93`
**Replicate verdicts:** r1=Verified · r2=— · r3=Verified
**Replicate annotations:** r3: "Covers the two lines and their anchors; does not establish the granted-bound case, which this quick reference leaves out."

---

## Claim 4: "Did the loop end on one of its exit conditions, or on the cap gate's written decision?"

**Location:** `guides/completion-signals.md:76`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the link and both ways a loop can end; does not establish the send-back exemption, which applies after a loop has ended.

It matches "exit the loop at the end of any iteration where" (`workflows/review-fix-loop.md:65`) and "until a written decision is recorded" (`:93`). The anchor resolves to "### Exit conditions (iterations 1–3)" (`:61`).

**Evidence:** `workflows/review-fix-loop.md:61-65`, `workflows/review-fix-loop.md:93`
**Replicate verdicts:** r1=— · r2=— · r3=Verified · single-replicate detection
**Replicate annotations:** none

---

## Claim 5: "Commit review docs **after the review-fix loop ends** (its exit conditions)"

**Location:** `guides/pr-review-doc-inclusion.md:35`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers whether the parenthesis names every way a loop ends; does not establish that anyone would leave review docs uncommitted because of it.

A loop can also end on the cap gate's written decision, as the sister guide says: "or on the cap gate's written decision" (`guides/completion-signals.md:76`). Rubric row A5 fixed the same omission there. Precise version: "(its exit conditions, or the cap gate's decision)".

**Evidence:** `guides/completion-signals.md:76`, `workflows/review-fix-loop.md:93`
**Replicate verdicts:** r1=— · r2=— · r3=Mostly accurate · single-replicate detection
**Replicate annotations:** none

---

## Claim 6: "a loop ends after one clean confirming pass...; pr-prep step 3d keeps a confirming pass confirming... (the new tests' names, and that each assertion can fail)"

**Location:** `test/skills/review-fix-discipline.bats:93-109,126-132`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the assertions of the first and third new cases, each broken by one text mutation; does not establish that the pins catch a rewording that keeps the pinned phrase and contradicts it elsewhere.
**Legibility-target:** for-orchestrator-synthesis

Each mutation of a pinned phrase failed the matching case with its own message (paraphrased — no quote available because it is 13 runs; the output lists them). Example of a pin: `One such pass is enough.` (`test/skills/review-fix-discipline.bats:99`; excerpt ends :99; the case continues to :109 — read). Command: `python3 -I mut.py mut` over a `git archive HEAD` copy, cwd /tmp/claude-1000/s/660792527168/scratchpad/2026-12-23-one-clean-pass-ends-loop/r1, exit 0, 2026-12-23T22:05Z.

**Evidence:** `test/skills/review-fix-discipline.bats:93-132`, `/tmp/claude-1000/s/660792527168/scratchpad/2026-12-23-one-clean-pass-ends-loop/r1/mut.txt`
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers that each assertion of the three new tests can fail with its own message (one of the four "restates" patterns was tried); does not establish that a contradictory sentence added elsewhere would be caught." · r3: "Covers that each assertion fails when its text changes and that the names fit; does not establish that exit 2's wording is pinned (no assertion reads it)."

---

## Claim 7: "pr-prep and its quick reference point to the exit conditions and do not restate them"

**Location:** `test/skills/review-fix-discipline.bats:111`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers what the case asserts of each file; does not establish that either file restates the rule today (neither does).
**Legibility-target:** for-author

The links are checked in both files, but the "do not restate" half is checked in pr-prep only: `if flat "$PRPREP" | grep -qE 'Exit when no Must Fix|...` (`test/skills/review-fix-discipline.bats:121`; excerpt ends mid-line; the case continues to :124 — read). Putting main's two lines `No **Must Fix** items remain` and `All **Must Address** items resolved or explicitly acknowledged` back into `guides/pr-prep-quick-ref.md` left the suite green (`restate quickref rc 0`), while the same kind of line in pr-prep failed it. Precise version: name the case for what it checks, or grep the guide too. Command: `python3 -I mut.py mut`, cwd /tmp/claude-1000/s/660792527168/scratchpad/2026-12-23-one-clean-pass-ends-loop/r1, exit 0, 2026-12-23T22:05Z.

**Evidence:** `test/skills/review-fix-discipline.bats:111-124`, `/tmp/claude-1000/s/660792527168/scratchpad/2026-12-23-one-clean-pass-ends-loop/r1/mut.txt`
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** r2: "Covers what test 7 can fail on; does not establish that the quick reference restates anything today (it does not)." · r3: "Covers what the test checks in each of the two files; does not establish that the quick reference restates the rule today (it does not)."

---

## Claim 8: "On the first iteration, run full review skills against the complete diff vs main (a loop that a later session continues takes the range the skill's Step 1 gives)"

**Location:** `workflows/pr-prep.md:235`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with the skill's Step 1; does not establish that a loop computes the range correctly.
**Legibility-target:** for-orchestrator-synthesis

Step 1 gives: `the scope is <sha>..HEAD` when the loop's rubric has an ancestor stamp, else full-branch scope (paraphrased in part — no single quote available because the rule spans a paragraph of `skills/code-review/SKILL.md`, "Loop-pass default range").

**Evidence:** `workflows/pr-prep.md:235`, `skills/code-review/SKILL.md:112-133`
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers the three phrases against the skill's Step 1, Fact-Check Gate and short-circuit; does not establish what an attended run does (there the gate asks the user, as "In a run with no user" implies)." · r3: "Covers agreement with the skill's Step 1, Fact-Check Gate and first-red short-circuit; does not establish that a session follows them."

---

## Claim 9: "a fix made without that edit, including one after the final pass, is marked by the next pass in step 3d.2"

**Location:** `workflows/pr-prep.md:181`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the clause about fixes after the final pass against the new exit text; does not establish that the clause was right on main, where the final pass had no successor either.
**Legibility-target:** for-author

The branch did not change this sentence, but its new text says plainly that the case has no next pass: "No pass reads the last pass's fixes, so before the loop ends on them, … each fixed row says so in the rubric" (`workflows/review-fix-loop.md:63`). A reader who relies on step 3b for a fix made after the final pass waits for a pass that does not come unless the branch is reopened. The rest of the sentence holds. Precise version: "one after the last pass is marked before the loop ends".

**Evidence:** `workflows/pr-prep.md:181`, `workflows/pr-prep.md:238`, `workflows/review-fix-loop.md:63`
**Replicate verdicts:** r1=— · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** r3: "Covers this unchanged sentence against the new paragraph above the exits; does not establish that a loop has left a row unmarked because of it."

---

## Claim 10: "Exit when one of the exit conditions holds ... Tracking ... Completion criteria (step 3e agrees with the owner doc)"

**Location:** `workflows/pr-prep.md:255-269`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers step 3e, the three Tracking forms and the checklist against the exit section for loops whose rows are open, fixed or acknowledged; does not cover rows closed another way or a finding that re-fires (Claims 10 and 11).
**Legibility-target:** for-orchestrator-synthesis

Exit 1 maps to `Converged cleanly`, exit 3 to `Fixes after the last pass`, exit 2 and the gate to `Known issues or the cap gate`, with `beside the line above when both apply` for a last pass that ends on exit 2 with some fixes (`workflows/pr-prep.md:259-261`). Pass 1 is a loop pass (`The first pass carries --loop-pass`, step 3a), so it never ends the loop; pass 2 ends it on exit 1 or 2 only when nothing was fixed after it; pass 3 on 1, 2 or 3, else the gate.

**Evidence:** `workflows/pr-prep.md:255-269`, `workflows/review-fix-loop.md:61-73,93,119`
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers step 3e, the three outcome forms and the checklist against the exits and the cap gate; does not establish an outcome form for the closure states in Claim 17." · r3: "Covers one outcome line per exit, the combined case, and the links; does not establish the uncovered states of Claim 12."

---

## Claim 11: "Within those limits, exit the loop at the end of any iteration where: [exits 1 to 3] ... If none of these conditions holds at the end of iteration 3, you have hit the cap"

**Location:** `workflows/review-fix-loop.md:65-73`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers whether the three exits take in every way a row can be closed; does not establish how often such a loop occurs.
**Legibility-target:** for-author

A Must Fix waived by the owner, or a red or amber row closed as `Split` or `Accepted-immutable`, is closed but is neither fixed nor acknowledged, and no exit names it. Exit 1 defines none open as `each earlier one is fixed, or is a Must Address acknowledged with a discoverable TODO or a concrete revisit trigger` (`workflows/review-fix-loop.md:67`), exit 2 needs that `a Must Address finding stands` (`:68`), exit 3 that `each of them is now fixed` (`:69`). So by the letter, a loop whose only other row is a red the owner waived meets no exit, runs to pass 3 and then asks for a cap decision. Yet exit 2 itself allows `one closed by waiver or deferral` (`:68`), the early split trigger says the rest `continues toward exit on this branch's counter` (`:77`), and the rubric lists `Waived`, `Split` and `Accepted-immutable` as closures (`skills/code-review/references/rubric.md`, "Status words"). On main, exit 1 asked only that `No Must Fix items remain` and so took in a waived or split-off red. Loops do close confirming-pass ambers this way: in 9e746c8f, A6 and A7 read `Accepted-immutable`. Precise version: exit 1's "none is open" should count any closing status word, and exits 2 and 3 should say where a row the confirming pass raised and closed that way goes. Medium confidence because "none is open" read alone would cover an earlier such row.

**Evidence:** `workflows/review-fix-loop.md:65-77`, `skills/code-review/references/rubric.md` ("Status words")
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** r2: "Covers whether every rubric closure state reaches an exit when the text is read literally, and so commit 05659553's subject, "cover each end state once"; does not establish that a loop would in practice read these states as unmet." · r3: "Covers the end states of passes 1, 2 and 3 built from the rubric's status words; does not establish how a loop would in practice read the uncovered ones."

---

## Claim 12: "The pass raised no new Must Fix or Must Address finding (one that a fix introduced counts as new) ... / The last pass raised Must Fix or Must Address findings, each of them is now fixed"

**Location:** `workflows/review-fix-loop.md:67-69`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers a last pass whose only finding is an earlier one that its fix did not remove; does not cover ordinary new findings, where exits 1 and 3 are exclusive.
**Legibility-target:** for-author

If pass 3 finds that an earlier finding marked fixed is still there, and the loop fixes it again, exits 1 and 3 both hold. It is not new (the document calls it a `re-fire` when it matches `a prior "fixed" finding`, `workflows/review-fix-loop.md`, "Divergence detection", Signal), and the parenthesis adds only findings a fix introduced; it was raised by the last pass and is now fixed, so exit 3 holds too. The two have different outcome lines, and `Converged cleanly` would then stand for a loop with an unread fix; the paragraph above the list still requires the unread line (`the loop's outcome line says they went unread`, `:63`). Precise version: exit 1 should also exclude a finding that re-fired, for example "raised no Must Fix or Must Address finding, new or re-fired".

**Evidence:** `workflows/review-fix-loop.md:63-69`, `workflows/review-fix-loop.md:182-190`
**Replicate verdicts:** r1=Mostly accurate · r2=— · r3=— · single-replicate detection
**Replicate annotations:** none

---

## Claim 13: "This exit, a `🟡 CONDITIONAL PASS`, needs a filled `Author note` in every open 🟡 row"

**Location:** `workflows/review-fix-loop.md:68`
**Type:** Configuration
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the status name for the case this branch added to exit 2; does not dispute the author-note rule.
**Legibility-target:** for-author

Exit 2 now also covers a finding `this pass raised` that `was acknowledged` (`workflows/review-fix-loop.md:68`), which main left to exit 1. The rubric format gives such a loop another status: `Zero red but amber open` is CONDITIONAL PASS, `All red and amber resolved` is `✅ PASSES REVIEW` (`skills/code-review/references/rubric.md:645-647`), and an amber with a qualifying note counts as resolved (`skills/code-review/references/chat-synthesis.md`, "Qualifying author note"). This loop's own rubric reads `✅ PASSES REVIEW` with A4 `Acknowledged`. Precise version: "when a 🟡 row is still open, this exit is a CONDITIONAL PASS and each such row needs ...".

**Evidence:** `workflows/review-fix-loop.md:68`, `skills/code-review/references/rubric.md:645-647`
**Replicate verdicts:** r1=Mostly accurate · r2=— · r3=— · single-replicate detection
**Replicate annotations:** none

---

## Claim 14: "Only a confirming pass can end the loop ... A pass after which a Must Fix or Must Address finding was fixed is followed by another pass, unless it was the last ... step 3c's tests pass, its drift check's findings are fixed"

**Location:** `workflows/review-fix-loop.md:63`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with pr-prep steps 3a to 3e, the counter paragraphs, the send-back exemption, the cap gate, Tracking convergence and Accept and document; does not establish that loops follow it.
**Legibility-target:** for-orchestrator-synthesis

The exempt send-back is `not a counted iteration` and goes on to Phase 2 by its own rule (`workflows/review-fix-loop.md:32,47`), so it does not end a loop by another route. "Accept and document" now ends with `the [exit conditions](#exit-conditions-iterations-13) then decide whether the loop ends` (`:213`). `Tracking convergence` asks for `which exit condition ended the loop` or the gate (`:119`). The local meaning of "new" differs from the later definition (`A regression is a finding that was introduced by a fix`, `:117`), but the exit says so in its parenthesis. What the gate asks for is unchanged.

**Evidence:** `workflows/review-fix-loop.md:30-47,63,93,117,119,213,222`, `workflows/pr-prep.md:212-255`
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers the limits and exits 1 to 3 against each other and the counter, send-back, cap gate, divergence and tracking paragraphs, for findings that are fixed, acknowledged or open; does not establish the other closure states (Claim 17)." · r3: "Covers whether any two of these sentences contradict each other; does not establish that every end state has an exit (Claim 12)."

---

## Claim 15: "The exit was stated in seven places before this change"

**Location:** `docs/working/research-2026-12-23-one-clean-pass-ends-loop.md:10-19`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the count and what the table says of each row on main; each of the seven rows is right.
**Legibility-target:** for-author

The seven rows match main, but main stated the exit in more places. The branch itself changed one the table leaves out: `Run review skills and iterate until clean.` (`git show main:workflows/pr-prep.md`, line 154). Exit 2 and pr-prep's two other checklist lines (`No Must Fix findings remain open`, main line 265, and `All Must Address findings are resolved or acknowledged ...`, line 266) stated it too, and `guides/README.md:15` and `scripts/build-loop.sh:2488` say "clean". Precise version: "at least seven places", or add these.

Record-only: this is about the loop's own records.

**Evidence:** `docs/working/research-2026-12-23-one-clean-pass-ends-loop.md:10-19`, `workflows/pr-prep.md:154`, `scripts/build-loop.sh:2488`
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** r2: "Covers the table's rows against main's text and a grep for further statements outside docs/; does not establish that paraphrases using none of the searched words are absent." · r3: "Covers the table against the texts at 39a21299; does not establish that any place left out misleads a loop. A finding about the loop's own records."

---

## Claim 16: "skills/code-review/ links to the exit conditions and does not state the old rule; exit 2 keeps its number; the skill and two tests link to the anchor; Prior art"

**Location:** `docs/working/research-2026-12-23-one-clean-pass-ends-loop.md:21-31`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers `skills/code-review/` and `test/skills/*.bats`; does not cover the competing next-action advice, which the doc reports itself.
**Legibility-target:** for-orchestrator-synthesis

The skill says `provided more than one clean pass is required, which the exit rule does not` (`skills/code-review/SKILL.md:457`) and links the anchor at :451 and :731. `rubric.md:646` says `shipping on it is review-fix-loop's exit 2`. The tests are `test/skills/code-review-factcheck-replication.bats:160` and `test/skills/review-fix-discipline.bats:211`.

**Evidence:** `skills/code-review/SKILL.md:451-457,731`, `skills/code-review/references/rubric.md:646`
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers the skill's two links, the rubric's exit 2 reference, the two tests, the unchanged cap, split and drift sections, and Q-397; does not establish that the skill's next-action ladder agrees with the rule (the doc says it does not, Claim 11)." · r3: "Covers the links, the kept exit number, heading and gate text, and Q-397; does not establish that every end state reaches the cap gate as before (Claim 12)."

---

## Claim 17: The code-review skill's own statements about the exit rule

**Location:** `skills/code-review/SKILL.md:451-457`, `skills/code-review/SKILL.md:730-731`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers these unchanged lines against the new rule; does not establish the next-action ladder, which is filed (Claim 11).

"provided more than one clean pass is required, which the exit rule does not" (`:457`) agrees with "One such pass is enough." (`workflows/review-fix-loop.md:67`). "Ambers gate merge only on the final pass" (`:730`) agrees with "Only a confirming pass … can end the loop" (`workflows/review-fix-loop.md:63`).

**Evidence:** `skills/code-review/SKILL.md:457`, `skills/code-review/SKILL.md:730`, `workflows/review-fix-loop.md:63-67`
**Replicate verdicts:** r1=— · r2=— · r3=Verified · single-replicate detection
**Replicate annotations:** none

---

## Claim 18: "FP-085, FP-093 (the two that bear on this work, of 16 entries that `instruction-drift|review-fix-loop|exit.rule|contradict` returns; most of the rest only cite a file with `review-fix-loop` in its name)"

**Location:** `docs/working/research-2026-12-23-one-clean-pass-ends-loop.md:35-37`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the count and the nature of the other 14; does not establish that none of them bears on the work.
**Legibility-target:** for-orchestrator-synthesis

The grep gives 17 lines: the vocabulary row at `docs/failure-patterns.md:75` and 16 `FP-` entries. Ten of the other 14 (FP-197 to FP-206) match on a `ref:` path such as `research-2026-11-26-board-review-fix-loop.md`. Command: `grep -ciE '<pattern>' docs/failure-patterns.md`, cwd /workspace/.worktrees/wt-2026-12-23-one-clean-pass-ends-loop, exit 0, 2026-12-23T22:01Z.

**Evidence:** `docs/failure-patterns.md:75,227,235,339-348`
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers the count, the two entries' content and why the rest match; does not establish that no other entry is relevant." · r3: "Covers the entry count, the ten citing entries, and the two summaries; does not establish that no other entry in the library bears on the work."

---

## Claim 19: "Exit 1 is a pass that raised no such finding, with none open. Exit 2 is one with a Must Address finding that ships unfixed. ... The three do not overlap."

**Location:** `docs/working/research-2026-12-23-one-clean-pass-ends-loop.md:42`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the summary against the exit text; does not add a defect beyond Claims 10 and 11.
**Legibility-target:** for-author

Two exceptions. A re-fired finding fixed after the last pass meets exits 1 and 3 (Claim 11). And an amber acknowledged on an earlier pass ships unfixed under exit 1, which allows `a Must Address acknowledged` (`workflows/review-fix-loop.md:67`), though the summary gives every shipped-unfixed amber to exit 2.

Record-only: this is about the loop's own records.

**Evidence:** `docs/working/research-2026-12-23-one-clean-pass-ends-loop.md:42`, `workflows/review-fix-loop.md:67-69`
**Replicate verdicts:** r1=Mostly accurate · r2=— · r3=Mostly accurate
**Replicate annotations:** r3: "Covers this summary and the same sentence in commit 05659553's body; does not establish anything about exit 3. A finding about the loop's own records."

---

## Claim 20: "What changed, items 1 and 3 to 6, and the three choices (limits first; exit 3 names what happened; riders; probes of the launcher's manifest; `git grep apir5-probe` finds them only under docs/; the last pass of all 50 loops made three fact-check runs)"

**Location:** `docs/working/research-2026-12-23-one-clean-pass-ends-loop.md:41-52`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each statement against main, the deleted scripts and the counting script; does not establish that all 50 last passes ran critics (in 6dbe468b the last one ran none, per the 2026-12-22 doc).
**Legibility-target:** for-orchestrator-synthesis

Both scripts run `cc-isolated.sh --bless`, and only the second runs `./init-firewall.sh --print-entries` (`git show main:.apir5-probe.sh`, `main:.apir5-probe2.sh`). `git grep -l apir5-probe` lists only `docs/` paths. Every run pattern the script prints ends in 3 and the counts sum to 50: `{'1, 3, 3': 22, '1, 3': 13, '1, 1, 3': 11, ...` (four more, one loop each). The deferral is `docs/reviews/override-log.md:1064`: `Revisit trigger: the next edit of step 3d.` Command: `python3 -I count.py` (the script from the 2026-12-22 doc's appendix), cwd /workspace/.worktrees/wt-2026-12-23-one-clean-pass-ends-loop, exit 0, 2026-12-23T22:03Z.

**Evidence:** `docs/working/research-2026-12-23-one-clean-pass-ends-loop.md:41-52`, `docs/reviews/override-log.md:1064`, `/tmp/claude-1000/s/660792527168/scratchpad/2026-12-23-one-clean-pass-ends-loop/r1/count.txt`
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers each item against the current workflow text and the 2026-11-26 override row; does not establish an outcome line for a Consider-only fix made after a clean second pass (the limits speak of the last allowed pass, and pr-prep's line counts only Must Fix and Must Address), nor the closure states in Claim 17." · r3: "Covers what these items say the diff does and what the old exit 1 allowed; does not establish item 2 (Claim 5), item 6 (Claim 7) or the counts (Claim 8)."

---

## Claim 21: "Both are one-off review probes of the launcher's manifest (`cc-isolated.sh --bless`); the second also reads the firewall's listing. `git grep apir5-probe` finds them named only under `docs/`."

**Location:** `docs/working/research-2026-12-23-one-clean-pass-ends-loop.md:46`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both scripts' full text on main and all tracked references; does not establish that no untracked or out-of-repo file calls them.
**Legibility-target:** for-orchestrator-synthesis

The first says "Temporary review harness (api-consistency r5). Not committed." and runs `bash "$T/cfg/cc-isolated.sh" --bless` (`main:.apir5-probe.sh`). The second also runs `--bless`, and ends with `bash ./init-firewall.sh --print-entries` (`main:.apir5-probe2.sh`). No `git grep` hit lies outside `docs/`. Both files came in at 98734bae, as the brief says.

Execution: `git grep -n apir5-probe`, cwd `W`, exit 0, 2026-12-23, after 22:05Z.

**Evidence:** `main:.apir5-probe.sh:1-86`, `main:.apir5-probe2.sh:1-69`, `S/apir5.txt`
**Replicate verdicts:** r1=— · r2=Verified · r3=Verified
**Replicate annotations:** r3: "Covers both scripts, read whole at 39a21299, and tracked references to them; does not establish use by anything untracked."

---

## Claim 22: "The last pass of all 50 loops counted on 2026-12-22 made three fact-check runs, as a confirming pass does."

**Location:** `docs/working/research-2026-12-23-one-clean-pass-ends-loop.md:51`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the fact-check run counts; does not establish that critics ran on every one of those last passes (in 6dbe468b, pass 3 ran none).
**Legibility-target:** for-orchestrator-synthesis

The appendix script of the 2026-12-22 doc, run again here, prints `run patterns: {'1, 3, 3': 22, '1, 3': 13, '1, 1, 3': 11, '1, 3, 3, 3': 1, '1, 3, 1, 3, 3, 3, 3, 3': 1, '1, 1, 3, 3, 3': 1, '1, 1, 3, 3': 1}`. That is 50 loops, and every pattern ends in 3.

Execution: `python3 -I S/count.py`, cwd `W`, exit 0, 2026-12-23T22:05Z.

**Evidence:** `docs/working/research-2026-12-22-fix-discipline-passes.md:316`, `S/count.txt`
**Replicate verdicts:** r1=— · r2=Verified · r3=Verified
**Replicate annotations:** r3: "Covers the three counts; does not establish that critics ran on each last pass (the 12-22 doc says one did not) or the forecast that more loops will reach the cap."

---

## Claim 23: "The three new cases fail on the texts at 39a21299 and pass on the new ones; hermeticity-lint passes; confine-tests --probe exits 3"

**Location:** `docs/working/research-2026-12-23-one-clean-pass-ends-loop.md:56-58`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers this machine at 290fac81; does not establish a confined run, which is not possible here.
**Legibility-target:** for-orchestrator-synthesis

On the branch: 10 of 10 pass, exit 0. With the new test file over a `git archive 39a21299` copy: cases 6, 7 and 8 fail and the other seven pass, exit 1. The lint exits 0. The probe exits 3 and prints first `confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run.` `scripts/run-tests.sh` on this file and `code-review-factcheck-replication.bats` exits 0. Commands: `bats test/skills/review-fix-discipline.bats` (cwd /workspace/.worktrees/wt-2026-12-23-one-clean-pass-ends-loop, then /tmp/claude-1000/s/660792527168/scratchpad/2026-12-23-one-clean-pass-ends-loop/r1/old), `scripts/hermeticity-lint --root .`, `scripts/confine-tests.sh --probe`, 2026-12-23T22:02Z.

**Evidence:** `/tmp/claude-1000/s/660792527168/scratchpad/2026-12-23-one-clean-pass-ends-loop/r1/new.txt`, `/tmp/claude-1000/s/660792527168/scratchpad/2026-12-23-one-clean-pass-ends-loop/r1/oldtext.txt`, `/tmp/claude-1000/s/660792527168/scratchpad/2026-12-23-one-clean-pass-ends-loop/r1/lint.txt`, `/tmp/claude-1000/s/660792527168/scratchpad/2026-12-23-one-clean-pass-ends-loop/r1/probe.txt`, `/tmp/claude-1000/s/660792527168/scratchpad/2026-12-23-one-clean-pass-ends-loop/r1/rt.txt`
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers the named suite on both texts, the lint and the probe; does not establish the full test gate." · r3: "Covers this one test file, the lint and the probe; does not establish the full suite's result."

---

## Claim 24: "So the tests ran through `scripts/run-tests.sh`, unconfined."

**Location:** `docs/working/research-2026-12-23-one-clean-pass-ends-loop.md:58`
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers whether the branch holds a record of that run; does not establish that the run did not happen. A finding about the loop's own records.

No run log is on the branch (paraphrased — no quote available because the claim is about a past run and `git diff --stat main...HEAD` lists no log). The loop's own run log would settle it.

**Evidence:** `docs/working/research-2026-12-23-one-clean-pass-ends-loop.md:58`
**Replicate verdicts:** r1=— · r2=— · r3=Unverifiable · single-replicate detection
**Replicate annotations:** none

---

## Claim 25: "For the dev cycle, items 1 to 4: the two quotations; 11 stopped after a second pass with findings, ten of them fixed at least one; acknowledging an amber does not cost a pass"

**Location:** `docs/working/research-2026-12-23-one-clean-pass-ends-loop.md:62-65`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the quotations and the counts; does not establish that those ten loops would have been unable to acknowledge instead.
**Legibility-target:** for-orchestrator-synthesis

The quotations match `skills/code-review/references/chat-synthesis.md:159` and `scripts/build-loop.sh:2488` (`"handoff: ready", once the review-fix loop is clean`). The script prints `two-pass loops whose second pass had a red or amber row: 11`. In their rubrics at the merge, ten have at least one pass-2 row marked `Fixed`; in 9e746c8f, A6 and A7 are `Accepted-immutable` and A8 `Acknowledged`. Command: `python3 -I p2.py /workspace/.worktrees/wt-2026-12-23-one-clean-pass-ends-loop /tmp/claude-1000/s/660792527168/scratchpad/2026-12-23-one-clean-pass-ends-loop/r1/count.py`, cwd /tmp/claude-1000/s/660792527168/scratchpad/2026-12-23-one-clean-pass-ends-loop/r1, exit 0, 2026-12-23T22:04Z.

**Evidence:** `docs/working/research-2026-12-23-one-clean-pass-ends-loop.md:62-65`, `/tmp/claude-1000/s/660792527168/scratchpad/2026-12-23-one-clean-pass-ends-loop/r1/p2.txt`
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers the two quotations and the consequences drawn from them; does not establish that the suggested replacement wordings are right." · r3: "Covers the two quotes and the consequence drawn from each; does not establish that these are the only texts to follow up (Claim 13)."

---

## Claim 26: "11 stopped after a second pass with findings. Ten of them fixed at least one and would now run a third pass"

**Location:** `docs/working/research-2026-12-23-one-clean-pass-ends-loop.md:64`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the counts, by the script and by reading the 11 rubrics; does not establish the forecast that more loops will reach the cap.
**Legibility-target:** for-orchestrator-synthesis

The script prints "two-pass loops whose second pass had a red or amber row: 11". Ten of those rubrics mark at least one second-pass amber Fixed (paraphrased — no quote available because it spans ten files, extracted to `S/eleven.txt`). The eleventh is 9e746c8f, whose second-pass rows A6 and A7 are `Accepted-immutable` and A8 is `Acknowledged`.

Execution: `python3 -I S/count.py`, cwd `W`, exit 0, 2026-12-23T22:05Z; the rubrics came from `git show <merge>:<rubric>`, cwd `W`, exit 0, 22:03Z.

**Evidence:** `S/count.txt`, `S/eleven.txt`, `docs/working/research-2026-12-22-fix-discipline-passes.md:208`
**Replicate verdicts:** r1=— · r2=Verified · r3=— · single-replicate detection
**Replicate annotations:** none

---

## Claim 27: "05659553: make the exit conditions cover each end state once / every loop counted on 2026-12-22 already did it"

**Location:** `commit 05659553`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers these two statements of the message; the rest of it matches the diff.
**Legibility-target:** for-author

The subject holds for open, fixed and acknowledged rows, with the exceptions in Claims 10 and 11. The note says every counted loop already ran its last pass as a confirming one; the count shows three fact-check runs only, and in 6dbe468b `pass 3 ran none either` (critics; `docs/working/research-2026-12-22-fix-discipline-passes.md`, "What the passes hold"). 290fac81 already corrected that sentence in the research doc. No commit can edit the message.

Record-only: this is about the loop's own records.

**Evidence:** commit 05659553, commit 290fac81
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=—
**Replicate annotations:** r2: "Covers the commit message only; does not establish a fault in the current doc, which 290fac81 corrected."

---

## Claim 28: "exit 2 no longer covers a pass whose findings were fixed"

**Location:** commit fbbb2a3d, body
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the commit message only; this is already rubric row A8, whose Status cell says the message cannot be edited.
**Legibility-target:** for-author

It holds before the last pass. A last pass with some findings fixed and one acknowledged still ends on exit 2, as the research doc now says: "a last pass can also end on exit 2 with some findings fixed" (`docs/working/research-2026-12-23-one-clean-pass-ends-loop.md:50`).

Note: this is about the loop's own records.

**Evidence:** `workflows/review-fix-loop.md:63-68`, `docs/working/research-2026-12-23-one-clean-pass-ends-loop.md:50`
**Replicate verdicts:** r1=Verified · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** r1: "Covers the messages' other statements and the size; the exit 2 clause is true only before the last pass, which the pass 1 rubric records as A8." · r3: "Covers the message against the text at fbbb2a3d; does not establish anything about the current text. A finding about the loop's own records, already known as rubric row A8."

---

## Claim 29: The other commit message claims (size 251, rows fixed, two checklist lines dropped, three guides, two probes removed)

**Location:** commits fbbb2a3d, 05659553, 290fac81
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the messages' counts and lists; does not establish the loop's own account of how review pass 1 was run.
**Legibility-target:** for-orchestrator-synthesis

Outside `docs/` the branch has "73 insertions(+), 178 deletions(-)", which is 251. "Rows A1 to A3, A5 to A10 and C1 to C5" matches the rubric's Fixed cells. The two old-rule checklist lines (`main:workflows/pr-prep.md:265-266`) are gone.

Execution: `git diff --shortstat main...HEAD -- workflows guides test .apir5-probe.sh .apir5-probe2.sh`, cwd `W`, exit 0, 2026-12-23, after 22:05Z.

**Evidence:** `S/size.txt`, `main:workflows/pr-prep.md:263-270`, `workflows/pr-prep.md:263-273`
**Replicate verdicts:** r1=— · r2=Verified · r3=Verified
**Replicate annotations:** r3: "Covers the size, the two dropped checklist lines, the deferred rows and the deleted files; does not establish what the drift check printed, and leaves out the statements in Claims 5, 12 and 25."

---

## Claim 30: "Rubric rows A1 to A3, A5 to A10 and C1 to C5: Fixed"

**Location:** `docs/reviews/code-review-rubric-2026-12-23-one-clean-pass-ends-loop.md:24-47`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers each row's finding as worded; does not clear the exit text of the new findings in Claims 10 to 12.
**Legibility-target:** for-orchestrator-synthesis

Each named fault is gone: A1 by `Only a confirming pass`, A2 by the unread-fixes sentence and the Consider line (`workflows/review-fix-loop.md:63,71`), A3 by `this pass raised it and it was acknowledged` (`:68`), A5 at `:213` and `guides/completion-signals.md:76`, A6 to A8 and A10 at `docs/working/research-2026-12-23-one-clean-pass-ends-loop.md:46,35,42,64`, A9 by the two dropped checklist lines, C1 by `(one that a fix introduced counts as new)`, C2 by `or the last of a granted bound`, C3 and C4 by `tests pass, its drift check's findings are fixed and each fixed row says so`, C5 by the new Tracking line (`workflows/pr-prep.md:260`). A4 and C6 are deferred with an override-log row each.

Record-only: this is about the loop's own records.

**Evidence:** `workflows/review-fix-loop.md:63-71,213`, `workflows/pr-prep.md:259-267`, `docs/reviews/override-log.md:1204-1206`
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers whether the current text fixes the defect each row names; does not establish that the fixes introduced nothing new (Claim 17 is partly in the new wording)." · r3: "Covers whether the defect each `Fixed` row names is gone from the text at 290fac81, and the file references of the three new override-log rows; does not establish that the fixes introduced nothing new (Claims 5, 12 and 17 concern text these fixes wrote)."

---

## Claims Requiring Attention

### Incorrect
None.

### Stale
None.

### Mostly Accurate
- **Claim 1**: "pr-prep-quick-ref: ... fix, re-review, exit when clean"
- **Claim 5**: "Commit review docs **after the review-fix loop ends** (its exit conditions)"
- **Claim 7**: "pr-prep and its quick reference point to the exit conditions and do not restate them"
- **Claim 9**: "a fix made without that edit, including one after the final pass, is marked by the next pass in step 3d.2"
- **Claim 11**: "Within those limits, exit the loop at the end of any iteration where: [exits 1 to 3] ... If none of these conditions holds at the end of iteration 3, you have hit the cap"
- **Claim 12**: "The pass raised no new Must Fix or Must Address finding (one that a fix introduced counts as new) ... / The last pass raised Must Fix or Must Address findings, each of them is now fixed"
- **Claim 13**: "This exit, a `🟡 CONDITIONAL PASS`, needs a filled `Author note` in every open 🟡 row"
- **Claim 15**: "The exit was stated in seven places before this change"
- **Claim 19**: "Exit 1 is a pass that raised no such finding, with none open. Exit 2 is one with a Must Address finding that ships unfixed. ... The three do not overlap."
- **Claim 27**: "05659553: make the exit conditions cover each end state once / every loop counted on 2026-12-22 already did it"
- **Claim 28**: "exit 2 no longer covers a pass whose findings were fixed"

### Unverifiable
- **Claim 24**: "So the tests ran through `scripts/run-tests.sh`, unconfined."

## Escalations

- `workflows/review-fix-loop.md:67-73` (r2, r3; addressee: orchestrator): a row closed as waived or split meets no exit, so such a loop reaches the cap gate, and the brief says what happens at the cap must not change. Routed to both critics; rubric row A11.

## Verdict stability

- Clusters: 30. Clusters where the runs that raised the claim disagreed: 1.
- Claim 28: r1=Verified · r2=Mostly accurate · r3=Mostly accurate
- Agreement rate: 29/30. The runs drew claim borders differently, so this counts agreement on what each run raised, not on coverage.
