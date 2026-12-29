Commit: ea65edaf

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-text-only-review (claude-workflows)
**Scope:** `git diff main...HEAD` on feat/text-only-review, full branch; `docs/reviews/` read as context only
**Checked:** 2026-12-28 (runs stamped 2026-12-29 05:05 to 05:08 UTC)
**Total claims checked:** 23
**Summary:** 15 verified, 7 mostly accurate, 0 stale, 0 incorrect, 1 unverifiable
**Replication:** one run

Captured output is in `/tmp/claude-1000/s/972619912921/scratchpad/fc2r1/`, written `S/` below. It is not in `docs/reviews/execution-logs/`, because the brief allowed scratch files only there. No claim matches an entry in `docs/reviews/hallucination-patterns.md`.

---

## Claim 1: Row 100: "at most two passes, or three when the second finds a red, leaves one open, or finds three or more red and amber faults in the delivered text"; "One clean pass ends the loop"; "Narrows row 90 … and row 63"

**Location:** `docs/decisions/log.md:123`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with the workflow, SKILL.md and rows 63 and 90; does not cover the replay's description as "text-only branches" (Claim 4).
**Legibility-target:** for-orchestrator-synthesis

The workflow has the same trigger: "It is the third only when the second raised a Must Fix finding, left one open, or raised three or more Must Fix and Must Address findings in the text the branch delivers" (`workflows/review-fix-loop.md:82`). It also says "So one clean pass ends the loop" (`:86`). Row 90 carries "(Narrowed by row 100 for text-only changes.)".

**Evidence:** `docs/decisions/log.md:86`, `docs/decisions/log.md:113`, `workflows/review-fix-loop.md:82-86`

---

## Claim 2: Roadmap item 3 build note: "(a) and (b) come out the same … miss both reds, and (c) found none"; "about 33 of 36 … 49%"

**Location:** `docs/roadmap.md:80`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with the research doc and workflow; (c)'s result is Claim 8, and which branches qualify is Claim 4.
**Legibility-target:** for-orchestrator-synthesis

No pass 1 row in the five rubrics is red (paraphrased — no quote available because it is an absence across five files). Both R1 rows name pass 2: "fact-check 14b (pass 2)" and "Fact-check pass 2, r1 18b and r3 24a, both executed".

**Evidence:** `docs/roadmap.md:77-80`, the five rubrics at their merges

---

## Claim 3: "Findings by pass": 20, 10 and 6, total 36, with the row IDs listed

**Location:** `docs/working/research-2026-12-28-text-only-review.md:29-41`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers row IDs, tiers, passes and sums; whether a row "changed the merged text" is a reading of each rubric, as the doc says.
**Legibility-target:** for-orchestrator-synthesis

- **Sums:** pass 1 is 7+2+3+1+7 = 20, pass 2 is 4+1+2+0+3 = 10, and pass 3 is 4+0+0+0+2 = 6.
- **Left-out rows:** they fit the stated rule. For example, `docs/push-rule-in-workflows` A6 is Deferred, and `feat/dev-cycle-skill-read-back` A9 is a test comment (paraphrased — no quote available because the check spans about 60 rows in five rubrics).

**Evidence:** `docs/reviews/code-review-rubric-*.md` at c4baf0bd, 07d589a6, 20fe7a97, 6b161953 and a541fadf

---

## Claim 4: "Replayed on … five text-only branches" (row 100); "in a replay of five such branches" (workflow); "Five merged branches whose changes outside `docs/` … are Markdown and tests that pin it" (research)

**Location:** `docs/decisions/log.md:123`, `workflows/review-fix-loop.md:88`, `docs/working/research-2026-12-28-text-only-review.md:12-15`
**Type:** Reference / Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers whether the five branches meet the shipped definition; does not establish condition 2 for every branch, only for the clearest failure.
**Legibility-target:** for-author

All five print `text-only` from the path command. At least one, `feat/loop-spend-approval`, fails condition 2, which sends these to the full review:

> "a `.md` file that a script reads for settings or rules (in claude-workflows, `docs/dev-cycle.md` and `docs/constraints.md`)" (`skills/code-review/SKILL.md:179-180`)

- That branch changed `docs/dev-cycle.md` in its first commit, 391df3ad ("docs/dev-cycle.md | 6 ++-"), so it was already in what pass 1 reviewed. Its changed test also runs `bl --start` and `bl --merge`.
- The research's "outside `docs/`" wording hides this. Condition 2 looks to have been added after the replay, in answer to pass 1's row C2.
- It matters because this branch holds 15 of the 36 faults and one of the two reds. It is also the only evidence for the count-of-three trigger.
- Without it, by the doc's own method, four branches hold 21 faults and one red. The rule keeps about 19 of the 21, plus the red, for 46% of the tokens (8.89 of 19.36M). The conclusion holds, but on a smaller base.
- `docs/push-rule-in-workflows` is arguable too: it changed untested `gh` and `git push` command blocks in `workflows/branch-strategy.md`.

Precise version: say that one of the five would now get the full review because it changes `docs/dev-cycle.md`, and give the four-branch figures or a caveat.

**Evidence:** `git show --stat 391df3ad`; path command per branch: `sed "s/main\.\.\.HEAD/M^1...M^2/" S/blk.sh | bash`, cwd the worktree, exit 0, 2026-12-29 about 05:06 UTC, printed `text-only` five times (output in this run's transcript only); `S/blk.sh`

---

## Claim 5: "With one fact-check run, pass 2 keeps about 9 of its 10 … Pass 3 keeps about 4 of its 6", and the replicate counts behind them

**Location:** `docs/working/research-2026-12-28-text-only-review.md:43-47`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the replicate reports at 2f16eca3, c4baf0bd, 97b402c0 and a541fadf; does not test the share method itself.
**Legibility-target:** for-orchestrator-synthesis

- **`feat/loop-spend-approval` R1:** r1 19b Mostly accurate, r2 13b Mostly accurate, r3 14b Incorrect.
- **`feat/merge-entry-open-points` R1:** r1 18b and r3 24a, both Incorrect.
- **Its A13:** only r1 18c raises the NUL byte. **Its A14:** only r3 25.
- **A18, A19 and that branch's A16:** each was raised by r2 alone.
- **Arithmetic:** pass 2 is 8 + 0.5 + 0.5 = 9, and pass 3 is 3 + 3×⅓ = 4.

**Evidence:** `docs/reviews/code-fact-check-report-r{1,2,3}-*.md` at those commits; reader script `S/v.py`

---

## Claim 6: "about 31 of 36 faults at 46%"

**Location:** `docs/working/research-2026-12-28-text-only-review.md:66-67`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Arithmetic from the doc's own table; does not re-derive token costs.
**Legibility-target:** for-orchestrator-synthesis

33 − ⅔×2.67 = 31.2. (12.87 − ⅔×1.34)/26.01 = 46.0%.

**Evidence:** `docs/working/research-2026-12-28-text-only-review.md:79-85`

---

## Claim 7: Count trigger: "that pass raised four faults in the text whichever run is used (R1 and A14 were raised by all three, A12 and A13 by critics), and the three branches that needed no third pass raised one, two and none"

**Location:** `docs/working/research-2026-12-28-text-only-review.md:67-70`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the counts four, one, two and none; that the four come from a branch now outside the rule is Claim 4.
**Legibility-target:** for-orchestrator-synthesis

- **A14:** r1 17, r2 12 and 22, r3 15b and 26b, all Mostly accurate.
- **A12 and A13:** sourced "api 1, security 2 (pass 2)" and "security 1 (pass 2)".
- **One:** `docs/push-rule-in-workflows` A10. **Two:** `fix/review-briefs-installed-skills` A9 and A10. **None:** `feat/dev-cycle-skill-read-back`, whose A6 to A10 are in its research doc or a test comment.

**Evidence:** as Claim 5, and the rubrics at 07d589a6, 20fe7a97 and 6b161953

---

## Claim 8: "(c) was run … 3, 1, 1, 2 and 0 findings, none of them one of the 36"

**Location:** `docs/working/research-2026-12-28-text-only-review.md:61-62`
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** High
**Verification mode:** static
**Scope:** Covers only that I found no saved output to check in the diff; does not suggest the figures are wrong.
**Legibility-target:** for-orchestrator-synthesis

The diff saves no output of those five calls (paraphrased — no quote available because the claim is about absent files). I did not repeat them: each is a paid model call, and another draw would not confirm this one.

**Evidence:** `docs/working/research-2026-12-28-text-only-review.md:61-62`

---

## Claim 9: Candidate and cost tables: 26.0, 5.3 (20%), 12.9 (49%)

**Location:** `docs/working/research-2026-12-28-text-only-review.md:51-57`, `:79-85`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Arithmetic only, as briefed; the inputs were checked in pass 1.
**Legibility-target:** for-orchestrator-synthesis

The totals are 26.01, 5.27 (20.3%) and 12.87 (49.5%). The last sits at the rounding edge, and 49% is right.

**Evidence:** `docs/working/research-2026-12-28-text-only-review.md:79-85`

---

## Claim 10: "it alone raised 78 of 391 findings in document loops … dropping it [performance] would lose 1"

**Location:** `docs/working/research-2026-12-28-text-only-review.md:104-106`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the quotation of the source; does not recount it.
**Legibility-target:** for-orchestrator-synthesis

The source says "Dropping only performance would lose 1 row", and roadmap line 143 repeats it.

**Evidence:** `docs/working/research-2026-12-22-fix-discipline-passes.md:223`, `docs/working/research-2026-12-22-fix-discipline-passes.md:635`, `docs/roadmap.md:143`

---

## Claim 11: The loop prompt: "follow 'Text-only branches' … instead: no --loop-pass, one fact-check run a pass, fewer passes"

**Location:** `scripts/build-loop.sh:2485`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers agreement with the workflow and the printed prompt; does not establish that a loop obeys it.
**Legibility-target:** for-orchestrator-synthesis

The workflow says "run it without `--loop-pass`. It makes one fact-check run" (`workflows/review-fix-loop.md:81`). The dispatch tests pass, and rewording the sentence turns its test red.

**Evidence:** `bats -f review test/scripts/build-loop-dispatch.bats`, cwd the worktree, exit 0, 2026-12-29 05:05 UTC, `S/bats2.out`; mutant exit 1, `S/pm.out`

---

## Claim 12: "Every changed file is a plain `.md` file outside a test or fixture folder, or a test file that still exists, with at least one of the former. This prints `text-only`"

**Location:** `skills/code-review/SKILL.md:166-175`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers about 45 scratch cases on this machine's git and awk; does not cover other awks, or condition 2.
**Legibility-target:** for-author

**What holds.**
- These print `full`: a script renamed to `.md` or `.bats`; `.md` renamed to `.sh`; a deleted or renamed test; an executable or symlinked `.md`; a chmod; a type change; names with a tab, newline, quote or backslash; `.MD`; a submodule, also under `diff.ignoreSubmodules=all`; a run from a subdirectory with `diff.relative`; an empty diff.
- Names with a space or an accent print `text-only`, as they should. Colour, rename, `noprefix`, `external` and `quotePath` settings change nothing.
- A failing git prints nothing on stdout and exits non-zero.

**What does not.**
- **The test branch has no mode check.** `$1 !~ /D$/ && $2 ~ /(\.bats|…)$/ { next }` accepts a symlink named `test/l.bats` pointing at a script, and a submodule entry named `sub.bats`. Both printed `text-only`.
- **"Test or fixture folder" is narrower in the command.** It is exactly `test`, `tests`, `__tests__`, `testdata` or `fixtures`; `spec/a.md` and `fixture/a.md` printed `text-only`.

Condition 2's reading of the changed tests should catch the first two, so the effect is small. Precise version: name the folders, and say "a regular test file" with a mode check, or that test files' modes are not checked.

**Evidence:** `bash S/scope.sh`, cwd a fresh repo under `S/`, exit 0, 2026-12-29 05:05:44 UTC, `S/scope.out`

---

## Claim 13: "a `.md` file that a script reads for settings or rules (in claude-workflows, `docs/dev-cycle.md` and `docs/constraints.md`)"

**Location:** `skills/code-review/SKILL.md:179-180`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers scripts that read tracked `.md` files here; does not enumerate every reader.
**Legibility-target:** for-author

Both named files are read that way (`scripts/build-loop.sh:1204`, `:1265`). The parenthesis reads as a full list, and it is not one. A brief's `Policy:` line is read as a setting too: `"${BRIEF[policy]-}" == "Policy: self-merge"` (`scripts/build-loop.sh:1338`). Every build loop edits its own brief's Status line, so read literally the general rule would exclude them all. Precise version: "here, only `docs/dev-cycle.md` and `docs/constraints.md`", or "such as", with the brief's Status line excepted.

**Evidence:** `scripts/build-loop.sh:1204`, `scripts/build-loop.sh:1265`, `scripts/build-loop.sh:1338`, `scripts/lib/dev-cycle-read.sh:430`

---

## Claim 14: "Stage 1 runs one fact-check agent, as its loop-pass paragraph describes"; "Stage 2 runs the security and API-consistency critics, both always"; performance listed as skipped; "`--include` still adds one"

**Location:** `skills/code-review/SKILL.md:188-193`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement across SKILL.md and the rubric format; does not establish what an agent does with it.
**Legibility-target:** for-orchestrator-synthesis

Stage 1 has the exception: "but one on a [text-only scope](#text-only-scope), which is k=1 too" (`:524`). Lines 20, 27, 265, 326 and 1423 agree. The rubric's skip section allows it: "or left out on a text-only scope" (`skills/code-review/references/rubric.md:176`).

**Evidence:** `skills/code-review/SKILL.md:20`, `skills/code-review/SKILL.md:265`, `skills/code-review/SKILL.md:517-531`, `skills/code-review/references/rubric.md:173-183`

---

## Claim 15: "An Incorrect about what an instruction has an agent do, or about a command it quotes, is about behavior: 🔴, not the 🟡 of a doc-only Incorrect"

**Location:** `skills/code-review/SKILL.md:194-195`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers agreement with the Unified Severity Mapping; does not judge the tier choice.
**Legibility-target:** for-author

The mapping's red cell is "Incorrect (high confidence), **behavioral**", and "Incorrect (medium confidence)" is 🟡 (`skills/code-review/references/rubric.md:396-397`). The sentence drops the confidence condition, so read alone it makes a medium-confidence Incorrect red. `rubric.md`, which the loop prompt names as the source for severity, does not mention this reading either. Precise version: "A high-confidence Incorrect about …".

**Evidence:** `skills/code-review/references/rubric.md:396-397`, `skills/code-review/references/rubric.md:428-435`, `scripts/build-loop.sh:2485`

---

## Claim 16: "`--loop-pass` skips the Fact-Check Gate's pause and does nothing else: the pass reviews the full branch, never short-circuits, and runs Stage 2.5. With or without the flag, a pass that finds a `Loop closed at` line starts a new loop, as Step 1 says"

**Location:** `skills/code-review/SKILL.md:196-199`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with Step 1, Step 6, Stage 2.5 and the rubric format; Step 1 and the short-circuit section do not themselves name the exception.
**Legibility-target:** for-orchestrator-synthesis

Step 6 says "On a text-only scope it only skips that pause" (`:317`). Stage 2.5 says "On a `--loop-pass` (but not on a text-only scope), skip it too" (`:1119`). Step 1 states the closed-loop rule inside its loop-pass paragraph, and this line extends it to runs without the flag.

**Evidence:** `skills/code-review/SKILL.md:132-151`, `skills/code-review/SKILL.md:311-317`, `skills/code-review/SKILL.md:751-847`, `skills/code-review/SKILL.md:1119`

---

## Claim 17: "`--all-critics` turns this section off: the review is the full one, as if the scope were not text-only"

**Location:** `skills/code-review/SKILL.md:200`, `:302-304`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the two statements of the flag; does not cover how many passes a loop makes with it.
**Legibility-target:** for-orchestrator-synthesis

Step 6 says "It also turns off the smaller review of a text-only scope".

**Evidence:** `skills/code-review/SKILL.md:200`, `skills/code-review/SKILL.md:302-304`

---

## Claim 18: Rubric: "(1 on a `--loop-pass` or a text-only scope, 3 on any other run)"; "two passes read `Fact-check runs: 1, 1`, and the `**Scope:**` line says `text-only at <sha>`"

**Location:** `skills/code-review/references/rubric.md:35-37`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with SKILL.md and the line's grammar; the merge entry not showing "text-only" is known row A9.
**Legibility-target:** for-orchestrator-synthesis

SKILL.md says the same: "with the commit judged: `text-only at <sha>`" (`:203`). `1, 1` fits the grammar stated at `rubric.md:38-41`.

**Evidence:** `skills/code-review/references/rubric.md:32-46`, `skills/code-review/SKILL.md:202-203`

---

## Claim 19: pr-prep steps 3a and 3d and the quick reference: "fewer passes, none with `--loop-pass`, one fact-check run each"; "item 1 and the short-circuit paragraph below the list do not apply"

**Location:** `workflows/pr-prep.md:159`, `workflows/pr-prep.md:235`, `guides/pr-prep-quick-ref.md:23`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with the workflow and that items 2 and 3 still apply.
**Legibility-target:** for-orchestrator-synthesis

Item 1 is "Diff only the fixes" with `--loop-pass --range`. The short-circuit paragraph is the only other text in step 3d that asks for the flag. Both are excepted.

**Evidence:** `workflows/pr-prep.md:235-247`

---

## Claim 20: The last-pass rules: "The last pass is the second. It is the third only when the second raised a Must Fix finding, left one open, or raised three or more …"; "A first or second pass is also the last when its fixes touch only the branch's own records … and it raised no Must Fix finding"

**Location:** `workflows/review-fix-loop.md:82-83`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers a walk of clean, amber, red and carried-over cases through exits 1 to 3; the overlap below needs an unusual pass.
**Legibility-target:** for-author

**Cases that work.**
- A clean pass 1 ends by exit 1.
- Pass 2 with one or two ambers fixed ends by exit 3.
- Pass 2 with a red gets a third pass, then exit 3 or the cap.

**Where the two bullets disagree about a second pass.**
- It raised no red, but an earlier Must Fix is still open, and its fixes touch only records. Line 82 says a third pass; line 83 says this was the last. No exit condition then holds, so the loop reaches the cap decision instead of a third pass.
- It raised three or more ambers in the delivered text, all closed by author note or Won't-Fix, and its fixes touch only records. Again line 82 says a third pass and line 83 says last.

Precise version: line 83 should add "left none open", and say which bullet wins over the count of three.

**Evidence:** `workflows/review-fix-loop.md:63-75`, `workflows/review-fix-loop.md:82-83`

---

## Claim 21: "Before the loop ends, run the scope command again on the tip. If the branch is no longer text-only … the pass just made was not the last: the next pass and the rest of the loop run under the full rules, with the same counter"; "The last pass is this loop's cap"

**Location:** `workflows/review-fix-loop.md:84-86`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the flip after passes 1, 2 and 3, the cap decision and the send-back block; does not run a loop.
**Legibility-target:** for-author

**What holds.**
- After pass 1 or 2 the sentence works: under the full rules, passes remain.
- The cap decision and the send-back text both read correctly with the lower count. The send-back block needs a `Loop closed at` line (`REVIEWED=$(grep '^Loop closed at ' …)`, `:38`), so a loop that ended by exit 3 goes to the cap decision, as an ordinary loop at its cap does.

**What does not.**
- **After a third pass** there is no "next pass" with the same counter. Iteration 4 "cannot begin until an explicit `escalate | split | abandon` decision has been recorded" (`:26`). The text also calls that pass "not the last", though the full rules make the third pass the last. A reader could take exit 3 with an unread script, or start a fourth pass. Precise version: "after a third pass, the cap decision comes first".
- **Only the path command is re-run.** A fix that breaks condition 2 (a loosened test, a changed `setup`, `docs/dev-cycle.md`) still prints `text-only`, so nothing here prompts re-reading it.

**Evidence:** `workflows/review-fix-loop.md:26-47`, `workflows/review-fix-loop.md:61-75`, `workflows/review-fix-loop.md:84-86`, `workflows/review-fix-loop.md:106-126`

---

## Claim 22: Test title: the command "prints text-only for .md files and tests alone, full for anything else, and nothing when git fails"

**Location:** `test/skills/code-review-factcheck-replication.bats:239`, `:292`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers what the test would catch, by mutating a copy; the command itself does print nothing on stdout when git fails.
**Legibility-target:** for-author

The test goes red when any of these is taken out: `--no-relative`, the mode check, the deleted-test guard, the test-folder exclusion, the `.md` dot, or the need for one `.md` file.

- **"Nothing when git fails" is not pinned.** With `&&` changed to `;`, a failing git prints `full`, and the test still passes. `run` merges stderr, so `$output` is "fatal: …" followed by `full`, and `"$output" != full` holds. The failure is in the safe direction.
- **Three flags have no case:** removing `--no-renames`, `--ignore-submodules=none` or `core.quotePath=false` leaves the test green. For `--no-renames` the untested direction is `.md` renamed to `.sh`; the test renames `.sh` to `.md`, which prints `full` either way.

Precise fix: use `run --separate-stderr` and assert empty output, and add a `.md` to `.sh` rename case.

**Evidence:** `bats test/skills/code-review-factcheck-replication.bats`, cwd the worktree, exit 0, 21 of 21, 2026-12-29 05:05 UTC, `S/bats1.out`; the `;` mutant run in an exported copy, exit 0, about 05:07 UTC (`bats` output in this run's transcript only); its cause in `S/failprobe.sh` and `S/blk2.sh`

---

## Claim 23: Second new test's title: "one fact-check run, security and API consistency always, no performance critic, and the loop's pass count in the workflow"

**Location:** `test/skills/code-review-factcheck-replication.bats` (the test after `:293`)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the clauses the title names, as phrase pins; does not cover the clauses listed below, which have no pin.
**Legibility-target:** for-orchestrator-synthesis

Red under mutation: the k=1 header, "both always", the count of three, and "The last pass is this loop's cap". The performance pin starts at "with the reason", so rewording "is listed under" to "runs, not listed under" stays green.

Also green when removed or reworded: the settings-file and command-block clauses of condition 2, `--include`, pr-prep step 3a's exception, all of `rubric.md`'s text-only wording, Step 6's "only skips that pause", Stage 2.5's exception, and the pointer at `workflows/review-fix-loop.md:73`.

**Evidence:** `bats -f 'text-only scope' …` on mutated copies, exit codes as stated, 2026-12-29 05:06 to 05:07 UTC; the per-mutant list is in this run's transcript, and `S/m.out` holds only the last one

---

## Claims Requiring Attention

### Incorrect
None.

### Stale
None.

### Mostly Accurate
- **Claim 4** (`docs/decisions/log.md:123`, `workflows/review-fix-loop.md:88`, research doc `:12`): one of the "five text-only branches" changed `docs/dev-cycle.md`, which condition 2 sends to the full review. It holds 15 of the 36 faults, one of the two reds, and all the evidence for the count trigger. Say so; on the other four, about 19 of 21 faults are kept for 46%.
- **Claim 12** (`skills/code-review/SKILL.md:166`): a symlink or submodule named like a test passes as `text-only`, and "test or fixture folder" is five exact names.
- **Claim 13** (`skills/code-review/SKILL.md:179`): the two named files are not the only `.md` files scripts read for settings; briefs are too.
- **Claim 15** (`skills/code-review/SKILL.md:194`): add "high-confidence"; the mapping makes a medium-confidence Incorrect 🟡.
- **Claim 20** (`workflows/review-fix-loop.md:82-83`): the two last-pass bullets conflict when an earlier red is still open, or when three ambers are closed without a text fix.
- **Claim 21** (`workflows/review-fix-loop.md:84`): after a third pass there is no "next pass" without the cap decision, and condition 2 is not re-checked.
- **Claim 22** (`test/skills/code-review-factcheck-replication.bats:292`): the "nothing when git fails" check also passes when the command prints `full`; `--no-renames` has no case that needs it.

### Unverifiable
- **Claim 8** (research doc `:61`): needs the saved output of the five `lite-review.py` calls.

## Goal-Alignment Note
- Success criterion (restated verbatim): a report structured per the code-fact-check skill, returned in full in your final message.
- Answered: yes — all six briefed areas checked; the command, both changed test files and the mutations were executed.
- Out of scope: `docs/reviews/` content, token costs beyond arithmetic (checked in pass 1), and known deferred row A9.
- Escalate: Claim 4 first, because the owner-facing record rests on it; then Claims 20 and 21, because an agent following those lines can reach two different outcomes.
- Decisions I made: rated Claims 20 and 21 Mostly accurate, not Incorrect, because the common cases work and the failing ones mostly end at the cap decision; left captured output in the scratch directory, and some short outputs only in the transcript.
