Commit: d9d796c5
# Code Fact-Check Report

**Repository:** claude-workflows (worktree `/workspace/.worktrees/wt-2026-12-01-review-fix-discipline`)
**Scope:** full branch `git diff main...HEAD` (merge base 1ef81488, HEAD d9d796c5), the messages of all four commits in `main..HEAD`, the rubric file's rows, status cells and header lines, and the branch's one override-log row; final confirming pass, replicate r2 (delivery mode: self-read)
**Checked:** 2026-12-01
**Total claims checked:** 37
**Summary:** 28 verified, 5 mostly accurate, 3 stale, 1 incorrect, 0 unverifiable

Hallucination-pattern log read (`docs/reviews/hallucination-patterns.md`). The nearest logged pattern is the count-in-a-commit-message class (e.g. "All 85 tests ... pass" in 59ca38f); no claim here repeats it, and no Incorrect below is a fabrication, so no log entry is added.

Execution logs (scratchpad, not committed; this pass may edit only this report):
- bats run: `/tmp/claude-1000/-workspace/61c151e4-d329-4ced-a198-d83ad2a94bfb/scratchpad/bats-final-r2.txt`
- base-file pin probe: `/tmp/claude-1000/-workspace/61c151e4-d329-4ced-a198-d83ad2a94bfb/scratchpad/probe.Sd1w/out.txt`
- confinement probe: `/tmp/claude-1000/-workspace/61c151e4-d329-4ced-a198-d83ad2a94bfb/scratchpad/confine-probe-final-r2.txt`
- hermeticity lint: `/tmp/claude-1000/-workspace/61c151e4-d329-4ced-a198-d83ad2a94bfb/scratchpad/hermeticity-final-r2.txt`
- size per commit: `/tmp/claude-1000/-workspace/61c151e4-d329-4ced-a198-d83ad2a94bfb/scratchpad/size-per-commit-final-r2.txt`; numstat at HEAD: `/tmp/claude-1000/-workspace/61c151e4-d329-4ced-a198-d83ad2a94bfb/scratchpad/numstat-final-r2.txt`

---

## Claim 1: "Commit: eff35199" (the rubric's stamp)

**Location:** `docs/reviews/code-review-rubric-2026-12-01-feat-review-fix-discipline.md:1`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the stamp names the HEAD pass 2 reviewed and has the grammar rubric.md sets; does not establish anything about this final pass, which rewrites it.
**Legibility-target:** for-orchestrator-synthesis

The rubric's scope line says pass 2 reviewed "`684c34b7..eff35199`" (`docs/reviews/code-review-rubric-2026-12-01-feat-review-fix-discipline.md:5`), and rubric.md requires "The file's first line is `Commit: <reviewed HEAD short SHA>` ... each pass rewrites it to the HEAD that pass reviewed" (`skills/code-review/references/rubric.md:20-21`). The stamp sits on line 1.

**Evidence:** `docs/reviews/code-review-rubric-2026-12-01-feat-review-fix-discipline.md:1-5`, `skills/code-review/references/rubric.md:20-21`

---

## Claim 2: "Fact-check runs: 1, 1"

**Location:** `docs/reviews/code-review-rubric-2026-12-01-feat-review-fix-discipline.md:2`
**Type:** Configuration
**Verification mode:** static
**Verdict:** Verified
**Confidence:** High
**Scope:** Covers grammar, position and the count for the two `--loop-pass` passes; does not establish that each pass really launched one fact-check agent (rubric.md says nothing checks the count).
**Legibility-target:** for-orchestrator-synthesis

The grammar regex is `qr/^Fact-check runs: ((?:0|[1-9][0-9]?)(?:, (?:0|[1-9][0-9]?))*)[ \t]*\z/` (`scripts/lib/rubric-check.sh:112`); `Fact-check runs: 1, 1` matches it. rubric.md places it "Below the `Commit:` line and any marker line, above the `# Code Review Rubric` heading" and sets "1 on a `--loop-pass`" (`skills/code-review/references/rubric.md:30-33`); line 2 is below the stamp and above line 3's heading. Both passes are recorded as "fact-check k=1" (rubric file line 7).

**Evidence:** `scripts/lib/rubric-check.sh:112`, `skills/code-review/references/rubric.md:30-44`, `docs/reviews/code-review-rubric-2026-12-01-feat-review-fix-discipline.md:2-7`

---

## Claim 3: "**Status: 🟡 CONDITIONAL PASS** — 6 amber item(s) awaiting resolution or justification (raised by pass 2)"

**Location:** `docs/reviews/code-review-rubric-2026-12-01-feat-review-fix-discipline.md:5`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the header status against the same file's Status cells at d9d796c5; does not establish whether the final pass's rubric will rewrite the line (it should).
**Legibility-target:** for-author

The six pass-2 ambers are A8-A13, and every one of their Status cells reads fixed, e.g. "`| A8 | ... | Fixed in the pass-2 fix commit | — |`" (`:28`) through "`| A13 | ... | Fixed in the pass-2 fix commit | — |`" (`:33`). The only amber row not `Fixed` is A7, "`Accepted-immutable`" (`:27`), a pass-1 row. The header was written in the same commit (d9d796c5) that set those cells, so the line and the cells disagree inside one file. Under the branch's own record tier this is a status line a reader acts on, so it keeps its mapped tier (rubric.md:436-438, "a wrong tier, Status cell, count ... keeps its mapped tier").

**Evidence:** `docs/reviews/code-review-rubric-2026-12-01-feat-review-fix-discipline.md:5`, `:21-33`

---

## Claim 4: "Delivery mode was self-read although the diff alone (about 28 KB) was inside the 25k-token budget"

**Location:** `docs/reviews/code-review-rubric-2026-12-01-feat-review-fix-discipline.md:7`
**Type:** Configuration
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the byte size of each pass's diff; does not establish the token count, or the budget's value.
**Legibility-target:** for-author

The sentence was written for pass 1 (it appears word for word in the pass-1 rubric at b3f0b794) and is now placed after the pass-2 sentence, so it reads as covering both. Measured: `git diff main...684c34b7 | wc -c` = 27160 (pass 1, about 28 KB, true); `git diff 684c34b7..eff35199 | wc -c` = 104711 (pass 2, about 105 KB, review artifacts included). Precise version: "Pass 1's diff alone (about 28 KB) ...". Command run in the worktree at 2026-12-02T02:19Z, exit 0; output is the two numbers quoted here (paraphrased — no quote available because the output is two bare integers, reproduced in full above).

**Evidence:** `docs/reviews/code-review-rubric-2026-12-01-feat-review-fix-discipline.md:7`; `git show b3f0b794:docs/reviews/code-review-rubric-2026-12-01-feat-review-fix-discipline.md` line 7

---

## Claim 5: Pass counts: pass 1 "0 red, 7 amber, 3 green"; pass 2 "0 red, 6 amber, 5 green"

**Location:** `docs/reviews/code-review-rubric-2026-12-01-feat-review-fix-discipline.md:11-48`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the row counts per pass as they appear in the rubric and in commit messages b3f0b794 and d9d796c5 and the research doc's Review section; does not establish that the critics' reports hold no further rows synthesis dropped.
**Legibility-target:** for-orchestrator-synthesis

"`No red findings.`" (`:13`); amber rows A1-A7 (pass 1) and A8-A13 (pass 2) at `:21-33`; green C1-C3 (pass 1, all "Fixed in eff35199") and C4-C8 (pass 2) at `:41-48`. b3f0b794's body says "0 red, 7 amber, 3 green"; d9d796c5's says "0 red, 6 amber, 5 green"; research doc `:46-47` repeats both.

**Evidence:** `docs/reviews/code-review-rubric-2026-12-01-feat-review-fix-discipline.md:13`, `:21-48`; `docs/working/research-2026-12-01-review-fix-discipline.md:46-47`

---

## Claim 6: Status cells "Fixed in eff35199" for A1-A6 and C1-C3

**Location:** `docs/reviews/code-review-rubric-2026-12-01-feat-review-fix-discipline.md:21-26`, `:41-43`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that eff35199 makes the edit each row's finding asks for; does not establish that later commits kept each fix (d9d796c5 rewrote A3's sentence and C1's list; both still hold at HEAD, see Claims 18 and 22).
**Legibility-target:** for-orchestrator-synthesis

`git diff 684c34b7 eff35199` shows: A1 the per-loop paragraph replaced by "The cap is **per-branch, not per-session**" (`workflows/review-fix-loop.md:28`); A2 mechanics 4/5 link the exit conditions (`skills/code-review/SKILL.md:725-729`); A3 the proviso sentence added; A4 "or commit messages" added to the record list (`skills/code-review/references/rubric.md:434`); A5 the grep line narrowed to FP-197, FP-198; A6 "outside tests and `docs/`"; C1 parsed/read lines keep their tier; C2 "reconciled against the branch's review artifacts (closed rubrics included)"; C3 "so both carry forward" (`skills/code-review/SKILL.md:756`).

**Evidence:** `workflows/review-fix-loop.md:28-30`, `skills/code-review/SKILL.md:725-729`, `:756`, `skills/code-review/references/rubric.md:433-440`, `docs/working/research-2026-12-01-review-fix-discipline.md:22`, `:35`

---

## Claim 7: Status cells "Fixed in the pass-2 fix commit" for A8-A13, C4, C6-C8

**Location:** `docs/reviews/code-review-rubric-2026-12-01-feat-review-fix-discipline.md:28-33`, `:44-48`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that d9d796c5 makes each named edit; does not establish that A8's edit leaves the override-log row correct (it does not: Claim 8), and the cells name no SHA, which pr-prep 3d.2 asks for ("`Fixed` with the fixing commit"), only "the pass-2 fix commit" (unambiguous here: d9d796c5 is the only commit after eff35199).
**Legibility-target:** for-orchestrator-synthesis

`git diff eff35199 d9d796c5` shows: A8 the row's Reason now starts "`[auto: code-review] commit 684c34b7's message`"; A9 "are never replicated within a pass" (research doc `:52`); A10 "so it is still fixed" removed (`skills/code-review/references/rubric.md:420`); A11 "on this branch's counter" (`workflows/review-fix-loop.md:55`) and "keeps this branch's iteration counter" (`:63`); A12 "as the [per-iteration header] says" removed (`:30`); A13 "three" → "four"; C4 "line a script or a later pass parses"; C6 the duplicate k=3 clause removed; C7 regex `0R ?\+ ?0A` (`test/skills/review-fix-discipline.bats:79`); C8 two `Size:` lines in d9d796c5's body.

**Evidence:** `docs/reviews/override-log.md:1035`, `docs/working/research-2026-12-01-review-fix-discipline.md:46`, `:52`, `skills/code-review/references/rubric.md:420`, `:437-438`, `skills/code-review/SKILL.md:454-456`, `workflows/review-fix-loop.md:30`, `:55`, `:63`, `test/skills/review-fix-discipline.bats:79-80`

---

## Claim 8: Override-log row: "`| Fact-check Incorrect | Accepted-immutable | [auto: code-review] commit 684c34b7's message, which no new commit can edit (the verdict was Mostly accurate); ...`"

**Location:** `docs/reviews/override-log.md:1035`
**Type:** Reference / Configuration
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the row's `Original verdict` cell against the finding's real verdict and the format reference; does not establish whether the row should exist at all (see the note on the immutable-history exception), and the other cells (date, branch PR ref, `[auto: code-review]` prefix naming the artifact) do match the reference.
**Legibility-target:** for-author

The row's `Original verdict` cell says `Fact-check Incorrect`, and its own Reason says "(the verdict was Mostly accurate)"; the rubric row it records says "`| A7 | ... | Fact-check | Mostly accurate | fact-check claim 27 |`" (`docs/reviews/code-review-rubric-2026-12-01-feat-review-fix-discipline.md:27`). The reference allows `Fact-check Incorrect` "for an `Accepted-immutable` row only" (`skills/code-review/references/override-log.md:20`), and the Accepted-immutable mechanism itself is defined for "A fact-check Incorrect about a claim in an already-merged commit message, or any artifact no new commit can edit" (`skills/code-review/references/override-log.md:24-26`; same wording at `skills/code-review/references/rubric.md:421-423`). So the A8 fix replaced an off-schema value with a schema value that misstates the verdict: a Mostly-accurate finding is outside the mechanism it is filed under. The same rubric files the same class of finding the other way: C5, a Mostly-accurate claim in eff35199's message, is "`🟢 Open`" under the record tier (`:45`). The branch's own rule keeps a record finding at its mapped tier when it "misstates a verdict" (`skills/code-review/references/rubric.md:435`), so this does not demote to 🟢. Minor: the reference says "Rows are kept in reverse-chronological order (most recent at the top of the table)" (`skills/code-review/references/override-log.md:38`); the row is appended at the bottom, which matches the file's actual practice (the 2026-11-26 and earlier 2026-12-01 rows above it are also bottom-appended), so that is pre-existing drift, not this row's.

**Evidence:** `docs/reviews/override-log.md:1035`, `skills/code-review/references/override-log.md:20-38`, `skills/code-review/references/rubric.md:421-428`, `:433-440`, `docs/reviews/code-review-rubric-2026-12-01-feat-review-fix-discipline.md:27`, `:45`

---

## Claim 9: Sources line: "the evidence: 76 of 97 re-review red and amber rows in the loop's own fixes and records; a narrowing fix chain in all five loops; the skill and the workflow disagree on the exit rule; a re-dispatched loop restarted its counter"

**Location:** `docs/working/research-2026-12-01-review-fix-discipline.md:10`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the cap research doc states each of the four points; does not re-audit that doc's own per-pass table.
**Legibility-target:** for-orchestrator-synthesis

Cap research doc: "56 sat in lines a fix commit of the same loop wrote" and "20 sat in the loop's own records" (`docs/working/research-2026-12-01-review-loop-cap-research.md:14-15`; 56+20 = 76 of 97); "All five loops had a chain of fixes that narrowed instead of removing a cause" (`:344`); finding 6 "the rules disagree on what 'clean' needs" (`:145`); "the second dispatch counted its new pass as 'Iteration 1 of 3' of a new run" (`:151`).

**Evidence:** `docs/working/research-2026-12-01-review-loop-cap-research.md:13-25`, `:145-154`, `:342-344`

---

## Claim 10: Findings: SKILL.md said "requires **2 consecutive clean passes**", "the first of 2-clean's two clean passes", "paired with the 2-consecutive-clean rule"; "condition 1 needs no red open and every amber fixed or acknowledged"; the cap section "said the counter is per loop and resets on a different branch"

**Location:** `docs/working/research-2026-12-01-review-fix-discipline.md:16-18`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the quoted wording at 1ef81488 and the exit condition at HEAD; does not establish that no other file stated 2-clean at 1ef81488.
**Legibility-target:** for-orchestrator-synthesis

`git show 1ef81488:skills/code-review/SKILL.md` has "including the first of 2-clean's two clean passes" (:129), "(which requires **2 consecutive clean passes** before merge)" (:450) and "with the 2-consecutive-clean rule" (:1301). `git show 1ef81488:workflows/review-fix-loop.md:28`: "starting a fresh loop on a different PR or branch within the same session resets the count to zero". Exit condition 1: "No Must Fix items remain and every Must Address item is resolved or acknowledged" (`workflows/review-fix-loop.md:48`). The test pin of the 2-clean wording: base `test/skills/code-review-factcheck-replication.bats` grepped `'2 consecutive clean passes|2-consecutive-clean'` (removed in the diff).

**Evidence:** `workflows/review-fix-loop.md:48`; base files via `git show 1ef81488:...` at the lines named

---

## Claim 11: "Failure-pattern grep: FP-197, FP-198 (grep of `docs/failure-patterns.md` for `first-fix`; both are a first fix that narrowed ...)" and the skip line

**Location:** `docs/working/research-2026-12-01-review-fix-discipline.md:22-23`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the grep's result and the two entries' "first-fix ... only narrowed" wording; does not establish that the skip line's judgment (no new failure class) is right, which is an author call.
**Legibility-target:** for-orchestrator-synthesis

Ran `rg -n "first-fix" docs/failure-patterns.md` in the worktree (2026-12-02T02:22Z, exit 0): two hits, `:339` "**FP-197** ... a-first-fix-that-only-narrowe..." and `:340` "**FP-198** ... the-first-fix-covered-only-lines-starting-with-the-header-ma...". The cap doc's grep "also lists FP-199 to FP-201" (`docs/working/research-2026-12-01-review-loop-cap-research.md:175`). The line starts with the literal token `build-loop.sh --check` looks for (`scripts/build-loop.sh:1601`, `fp_has "Failure-pattern grep:"`). Output captured in this claim's text (two lines, quoted).

**Evidence:** `docs/failure-patterns.md:339-340`, `docs/working/research-2026-12-01-review-loop-cap-research.md:175-187`, `scripts/build-loop.sh:1601`

---

## Claim 12: "The tell is 'what would a reader do differently': a wrong tier, Status cell, count, or claim about the code or a fix keeps its tier."

**Location:** `docs/working/research-2026-12-01-review-fix-discipline.md:31`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the design note against the rubric text it describes; does not affect any instruction.
**Legibility-target:** for-author

The rubric now also keeps the tier of "line a script or a later pass parses (the `Commit:` stamp, a commit trailer, a `Failure-pattern` line)" (`skills/code-review/references/rubric.md:437-438`), added by eff35199 (C1) and reworded by d9d796c5 (C4). The design note still lists the 684c34b7 set. Low stakes: a stale description of a design, not a count or status; a 🟢 under the branch's record tier.

**Evidence:** `docs/working/research-2026-12-01-review-fix-discipline.md:31`, `skills/code-review/references/rubric.md:436-440`

---

## Claim 13: "Size: 30 added and 12 removed lines outside tests and `docs/` (rubric 8, workflow 12, skill 8, pr-prep 2 added)."

**Location:** `docs/working/research-2026-12-01-review-fix-discipline.md:35`
**Type:** Staleness / Configuration
**Verdict:** Stale
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the count at 684c34b7 and at HEAD with the stated exclusions; does not cover the step-1a count (which includes tests; see Claim 36).
**Legibility-target:** for-author

`git diff --numstat main...684c34b7 -- . ':(exclude)docs' ':(exclude)test'` gives SKILL 8/9, rubric 8/0, pr-prep 2/2, workflow 12/1 = 30 added, 12 removed: the line was true at 684c34b7. At HEAD the same command gives "`11	12	skills/code-review/SKILL.md`", "`10	2	skills/code-review/references/rubric.md`", "`2	2	workflows/pr-prep.md`", "`15	4	workflows/review-fix-loop.md`" = 38 added, 20 removed (rubric 10, workflow 15, skill 11, pr-prep 2 added). eff35199 ("A6: size line corrected") fixed only its label, and neither fix commit updated the numbers. This is a count, which the branch's record tier keeps at its mapped tier. Ran in the worktree 2026-12-02T02:20Z, exit 0; captured at the numstat log.

**Evidence:** `docs/working/research-2026-12-01-review-fix-discipline.md:35`; `/tmp/claude-1000/-workspace/61c151e4-d329-4ced-a198-d83ad2a94bfb/scratchpad/numstat-final-r2.txt`

---

## Claim 14: Verification: "(new, 5 cases) pins ... Run against the four files at 1ef81488, all five cases fail"; "`scripts/confine-tests.sh --probe` exit 3, first line: `confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run.` ... `scripts/hermeticity-lint --root .` (pass)"

**Location:** `docs/working/research-2026-12-01-review-fix-discipline.md:39-40`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the five-case count, all five failing on base files, the probe's exit and first line, and the lint's exit; does not re-run the "clean-pass count appended" mutation, nor `scripts/run-tests.sh`.
**Legibility-target:** for-orchestrator-synthesis

Probe: a temp dir under the scratchpad holding HEAD's `test/skills/review-fix-discipline.bats` and the four files from `git show 1ef81488:<path>`; `timeout 120 bats test/skills/review-fix-discipline.bats` (cwd the temp dir, 2026-12-02T02:19Z) printed `not ok 1` through `not ok 5`. `timeout 60 scripts/confine-tests.sh --probe` (worktree, 2026-12-02T02:21Z) exit 3, first line "`confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run.`". `timeout 120 scripts/hermeticity-lint --root .` exit 0.

**Evidence:** `test/skills/review-fix-discipline.bats:32-82`; `/tmp/claude-1000/-workspace/61c151e4-d329-4ced-a198-d83ad2a94bfb/scratchpad/probe.Sd1w/out.txt`, `/tmp/claude-1000/-workspace/61c151e4-d329-4ced-a198-d83ad2a94bfb/scratchpad/confine-probe-final-r2.txt`, `/tmp/claude-1000/-workspace/61c151e4-d329-4ced-a198-d83ad2a94bfb/scratchpad/hermeticity-final-r2.txt`

---

## Claim 15: Review section: iteration 1 "0 red, 7 amber, 3 green ... four research-doc lines"; iteration 2 "0 red, 6 amber, 5 green ... Two re-fired ... both got the deeper fix"

**Location:** `docs/working/research-2026-12-01-review-fix-discipline.md:46-47`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers counts and the re-fire pairs against the rubric, and the four lines eff35199 changed; does not judge whether the "deeper fix" was deep enough.
**Legibility-target:** for-orchestrator-synthesis

`git diff 684c34b7 eff35199 -- docs/working/research-...` changes four pre-existing lines (the grep line, the skip line, the size line, the "For the dev cycle" k=3 line). The rubric records "A9 re-fires A3's research-doc sentence and C4 re-fires C1" (`docs/reviews/code-review-rubric-2026-12-01-feat-review-fix-discipline.md:7`). Counts match Claim 5.

**Evidence:** `docs/reviews/code-review-rubric-2026-12-01-feat-review-fix-discipline.md:7`, `:21-48`

---

## Claim 16: For the dev cycle: "ten of ten runs, per the cap research doc's finding 5"; "('2-clean is what makes k=1 safe') ... after this unit no instruction states it ... the critics, security included, are never replicated within a pass"; "against 78%; at or above 70%"

**Location:** `docs/working/research-2026-12-01-review-fix-discipline.md:51-53`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each quoted figure and quotation against its source, plus an `rg` over instruction directories for 2-clean wording; does not cover repos outside this one.
**Legibility-target:** for-orchestrator-synthesis

Cap doc finding 5: "Ten runs were followed by a review pass. Each time, that pass found F rows" (`docs/working/research-2026-12-01-review-loop-cap-research.md:138`). Decision 031: "**2-clean is what makes k=1 safe**" (`docs/decisions/031-review-loop-tier-and-factcheck-policy.md:143`). `rg -n -i "2-clean|two consecutive clean|2 consecutive clean|2-consecutive" workflows skills guides global-instructions AGENTS.md CLAUDE.md hooks scripts` returned nothing (exit 1, no output). Replication is fact-check-only: "3 fact-check replicates, or 1 on a `--loop-pass`, + N critics" (`skills/code-review/SKILL.md:259`). Falsifier: "If the F plus L share ... stays at or above 70% ... the discipline did not take" (cap doc `:308`) and "against this doc's 78%" (`:355`).

**Evidence:** `docs/working/research-2026-12-01-review-loop-cap-research.md:136-143`, `:308`, `:355`; `docs/decisions/031-review-loop-tier-and-factcheck-policy.md:138-146`; `skills/code-review/SKILL.md:259`

---

## Claim 17: "Cost to recall: by default, code no fix touches is redrawn only on each loop's first and final passes, which weakens decision 031's N≥3 resampling argument for k=1 on that code"

**Location:** `skills/code-review/SKILL.md:131-133`
**Type:** Reference / Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the sentence against Stage 1's new proviso sentence and decision 031; does not establish a numeric recall cost.
**Legibility-target:** for-author

The mechanism still holds: loop passes take "the delta range" and the final pass "keeps the full-branch default" (`skills/code-review/SKILL.md:127-129`). But Stage 1 now says decision 031's argument held only "provided more than one clean pass is required, which the exit rule does not" (`skills/code-review/SKILL.md:456`), and decision 031 states the same proviso ("*provided the defect survives to be re-drawn*, i.e. provided we require more than one clean pass", `docs/decisions/031-review-loop-tier-and-factcheck-policy.md:131-132`). With that proviso unmet, the argument does not apply at all, for any code, so "weakens ... on that code" understates the case. Precise version: the across-pass argument's proviso is unmet; the delta range further limits draws on untouched code; the final pass's k=3 is the mitigation. Low stakes (rationale text; the rule it supports is unchanged).

**Evidence:** `skills/code-review/SKILL.md:121-136`, `:448-461`; `docs/decisions/031-review-loop-tier-and-factcheck-policy.md:128-146`

---

## Claim 18: Stage 1 "Replication is loop-aware": "(whose exit rule is [review-fix-loop.md's](../../workflows/review-fix-loop.md#exit-conditions-iterations-13))"; "Decision 031 argued that resampling ... (1−(1−p)ᴺ ≥ 1−(1−p)³ for N≥3 draws), provided more than one clean pass is required, which the exit rule does not."; "the final pass's k=3 restores the within-pass redundancy on that code (decision log 63, Q-087 [2], amending decision 031's k=1 for that pass)."

**Location:** `skills/code-review/SKILL.md:448-461`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the anchor resolving, the attribution and proviso against decision 031, the exit rule needing no clean-pass count, and the attribution against log row 63; does not establish that k=3 on the final pass is sufficient redundancy.
**Legibility-target:** for-orchestrator-synthesis

The heading "`### Exit conditions (iterations 1–3)`" (`workflows/review-fix-loop.md:44`) slugs to `exit-conditions-iterations-13` (en dash and parentheses dropped); the bats case greps it with `grep -qxF` (`test/skills/review-fix-discipline.bats:77`) and passes. Decision 031: "**These are equal at N=3 and the loop favors k=1 for N≥3** — *provided the defect survives to be re-drawn*, i.e. provided we require more than one clean pass" (`docs/decisions/031-review-loop-tier-and-factcheck-policy.md:130-132`). The exit conditions name no count of clean passes (`workflows/review-fix-loop.md:46-49`). Log row 63: "**A review-fix loop's final confirming pass runs the fact-check at k=3 ...** Amends 031 C2, which priced both clean passes at k=1" (`docs/decisions/log.md:86`).

**Evidence:** `skills/code-review/SKILL.md:448-461`, `workflows/review-fix-loop.md:44-51`, `docs/decisions/031-review-loop-tier-and-factcheck-policy.md:128-146`, `docs/decisions/log.md:86`

---

## Claim 19: Short-circuit mechanics 4-6: "Ambers gate merge only on the final pass (the [exit conditions](...))"; "the amber inventory is complete for the merge decision"; "copies any marker line, and the [`Fact-check runs:` line](...), from the previous dated file, so both carry forward, unless that file is closed"

**Location:** `skills/code-review/SKILL.md:723-757`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers consistency with the workflow's exit conditions and rubric.md's carry rules; does not establish that "gate" is precise for exit condition 2, under which open ambers merge with an author note rather than being fixed.
**Legibility-target:** for-orchestrator-synthesis

Exit condition 2 requires "a filled `Author note` in every open 🟡 row" for a CONDITIONAL PASS (`workflows/review-fix-loop.md:49`), so ambers do gate merge, on the final inventory. rubric.md: "a new dated file within the loop copies the line with the `Commit:` stamp" and "a pass that starts a new loop ... writes the line afresh" (`skills/code-review/references/rubric.md:40-43`), which matches mechanic 6's "both carry forward, unless that file is closed". The anchor `#deliverable-2-code-review-rubric` resolves to "`## Deliverable 2: Code Review Rubric`" (`rubric.md:7`). No "0R+0A" remains: `grep -n "0R+0A\|0R + 0A"` over SKILL.md, rubric.md and workflows returned nothing.

**Evidence:** `skills/code-review/SKILL.md:723-757`, `workflows/review-fix-loop.md:46-49`, `skills/code-review/references/rubric.md:7`, `:30-44`

---

## Claim 20: Important Reminders: "k=1 per `--loop-pass` inside the review-fix loop; k=3 for standalone single-pass reviews and the loop's final confirming pass (decision log 63)"

**Location:** `skills/code-review/SKILL.md:1299-1304`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with Stage 1 and log row 63; does not cover the rest of the reminders list.
**Legibility-target:** for-orchestrator-synthesis

Stage 1: "The **k=3 protocol below applies to every run without `--loop-pass`**: standalone single-pass reviews and a loop's final confirming pass" (`skills/code-review/SKILL.md:456-457`); row 63 as quoted in Claim 18. The bullet no longer names a pairing rule.

**Evidence:** `skills/code-review/SKILL.md:448-461`, `:1297-1304`, `docs/decisions/log.md:86`

---

## Claim 21: "map it to 🟡, not 🔴: a stale *comment* no longer carries a code defect's merge-blocking authority."

**Location:** `skills/code-review/references/rubric.md:413-431`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the paragraph reading coherently after the clause removal and stating no exit rule; does not cover the immutable-history exception's own correctness.
**Legibility-target:** for-orchestrator-synthesis

The removed text was "under decision 031's 0R+0A merge standard a comment fix costs the same as an ack, so it is still fixed, but" (diff eff35199..d9d796c5). The remaining sentence is a tier rule only; it agrees with the mapping table's "**Incorrect (high) on a comment/doc only**" in 🟡 (`rubric.md:382`).

**Evidence:** `skills/code-review/references/rubric.md:382`, `:413-431`

---

## Claim 22: "a wrong tier, Status cell, count, line a script or a later pass parses (the `Commit:` stamp, a commit trailer, a `Failure-pattern` line) ... keeps its mapped tier"

**Location:** `skills/code-review/references/rubric.md:433-440`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that each of the three examples is parsed by a script or a later pass, and the record list matching the workflow's; does not establish precedence between this paragraph and the immutable-history exception or the Escalation Rule (neither text states it; see the caveat at the end).
**Legibility-target:** for-orchestrator-synthesis

`Commit:` stamp: Step 1 computes the loop-pass range from it ("The rubric's stamp is its first line, `Commit: <sha>`. If that file exists, its stamp is an ancestor of HEAD ... the scope is `<sha>..HEAD`", `skills/code-review/SKILL.md:117-120`). Commit trailer: "message must carry a `Live-verified:` trailer" (`hooks/live-verify-gate.sh:16`). `Failure-pattern` line: `fp_has "Failure-pattern grep:"` in `--check` (`scripts/build-loop.sh:1601`; header comment `:392-398` covers the `Failure-pattern skip:` line). The record list "(its rubric file, research doc, override-log rows or commit messages)" matches the fix discipline's "(rubric, research doc, override-log row, commit message)" (`workflows/review-fix-loop.md:105`).

**Evidence:** `skills/code-review/SKILL.md:117-124`, `hooks/live-verify-gate.sh:16-25`, `scripts/build-loop.sh:392-398`, `:1601`, `workflows/review-fix-loop.md:105`

---

## Claim 23: "(evidence: `docs/working/research-2026-12-01-review-loop-cap-research.md`)" for the record tier

**Location:** `skills/code-review/references/rubric.md:439-440`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the cited doc recommends this tiering; does not establish the doc's measurement.
**Legibility-target:** for-orchestrator-synthesis

Cap doc: "**Tiering of record findings.** A finding about the loop's own records or a commit message is tiered Consider, unless it misstates a finding's status or what a fix did." (`docs/working/research-2026-12-01-review-loop-cap-research.md:32`).

**Evidence:** `docs/working/research-2026-12-01-review-loop-cap-research.md:30-32`, `:100-117`

---

## Claim 24: code-review-factcheck-replication.bats comment: "The loop's exit rule is the workflow's, linked, not restated (test/skills/review-fix-discipline.bats pins that)."

**Location:** `test/skills/code-review-factcheck-replication.bats:142-163`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the comment against this case's assertions and the sibling suite's case 5, and the case passing at HEAD; does not cover the suite's pre-existing `skip "self-improvement.sh not found"` (`:120`), which is outside the branch diff.
**Legibility-target:** for-orchestrator-synthesis

The case asserts `grep -qF 'workflows/review-fix-loop.md#exit-conditions-iterations-13'` (`:151`); the restatement ban is in `test/skills/review-fix-discipline.bats:79` (`grep -qiE '(2|two)[- ](consecutive[- ])?clean|0R ?\+ ?0A'`). `timeout 300 bats test/skills/review-fix-discipline.bats test/skills/code-review-factcheck-replication.bats` (worktree, 2026-12-02T02:17:44Z) exit 0, "1..23", all `ok`, including "`ok 18 replication is loop-aware ...`".

**Evidence:** `test/skills/code-review-factcheck-replication.bats:142-163`; `/tmp/claude-1000/-workspace/61c151e4-d329-4ced-a198-d83ad2a94bfb/scratchpad/bats-final-r2.txt`

---

## Claim 25: review-fix-discipline.bats: header "Pins the review-fix loop's fix discipline, the rubric's record-finding tier and the single exit rule"; each case name and `fail` message

**Location:** `test/skills/review-fix-discipline.bats:1-82`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each comment and fail message against its assertion, and the suite passing at HEAD and failing on base files; does not cover the riders (pr-prep 3a's link, mechanic 6's `Fact-check runs:` clause), which no case pins.
**Legibility-target:** for-orchestrator-synthesis

Header comment `:3-5`. Case 1 greps the four rule phrases inside `section "$LOOP" "## Fix discipline"` (`:32-44`); case 2 `'(review-fix-loop.md#fix-discipline)'` (`:46-49`); case 3 the tier sentence and carve-out (`:51-58`); case 4 the carry, "never starts again at 1" and the past-cap phrase (`:60-69`); case 5 the link (`:74`), the target heading via `grep -qxF '### Exit conditions (iterations 1–3)'` (`:77`) and the ban (`:79-81`). Run results as in Claims 14 and 24.

**Evidence:** `test/skills/review-fix-discipline.bats:1-82`; bats and probe logs named in Claims 14 and 24

---

## Claim 26: pr-prep 3a: "[the skill's Step 1](../skills/code-review/SKILL.md#step-1-determine-scope) gives a loop pass"

**Location:** `workflows/pr-prep.md:181`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the anchor resolving; does not establish that the link names the "Loop-pass default range" paragraph (it links the step, as the brief's rider asked).
**Legibility-target:** for-orchestrator-synthesis

"`### Step 1: Determine scope`" (`skills/code-review/SKILL.md:95`) slugs to `step-1-determine-scope`.

**Evidence:** `workflows/pr-prep.md:181`, `skills/code-review/SKILL.md:95`

---

## Claim 27: pr-prep 3b: "then fix it by the [fix discipline](review-fix-loop.md#fix-discipline)"

**Location:** `workflows/pr-prep.md:203`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the anchor and the step it sits in; does not establish that 3b states nothing else the section owns.
**Legibility-target:** for-orchestrator-synthesis

"`## Fix discipline`" is at `workflows/review-fix-loop.md:99`; the link sits in 3b's "For each finding" paragraph (`workflows/pr-prep.md:203`), and the section's intro points back to "[pr-prep step 3b](pr-prep.md#3-review-fix-loop)" (`review-fix-loop.md:101`), where `#### 3. Review-fix loop` is `pr-prep.md:174`.

**Evidence:** `workflows/pr-prep.md:174`, `:203`, `workflows/review-fix-loop.md:99-106`

---

## Claim 28: "This document owns the review-fix loop's control rules: ... the fix-drift check, the fix discipline, and the two re-fire filters"

**Location:** `workflows/review-fix-loop.md:8`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that each named rule has a section here; does not establish that no other file restates one.
**Legibility-target:** for-orchestrator-synthesis

Sections: `## Hard cap (3 iterations)` (`:24`), early split (`:53`), size re-check (`:59`), `## Fix discipline` (`:99`), `## Fix-commit drift check (lite)` (`:108`), `## Divergence detection` (`:145`), `## Re-flagged settled decisions` (`:191`).

**Evidence:** `workflows/review-fix-loop.md:8`, `:24-191`

---

## Claim 29: "The cap is **per-branch, not per-session**: ... another branch, a split's included, starts at zero." / "**The counter carries across dispatches on one branch.** ... never starts again at 1 (a `Loop closed at` line resets the review range, not this counter). A loop that finds its branch already past the cap writes the [cap decision] before any further pass."

**Location:** `workflows/review-fix-loop.md:28-30`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers consistency with the superseding-loop paragraph, the per-iteration header, the early split trigger, the size re-check, the cap gate, pr-prep 3e, SKILL.md Step 1 and mechanic 6, and rubric.md's `Fact-check runs:` paragraph; does not establish how a loop reads the branch's count (no file names a field for it; "reconciled against the branch's review artifacts" is the only instruction), and leaves "past the cap" vs "at the cap" to line 26 (see below).
**Legibility-target:** for-orchestrator-synthesis

Splits: "It moves to its own branch and loop with a fresh counter, and the rest continues toward exit on this branch's counter" (`:55`); "the unit that stays on this branch keeps this branch's iteration counter" (`:63`); `split`: "start a new loop (with a fresh counter) on each piece" (`:86`) — all agree with "a split's included, starts at zero". `Loop closed at`: Step 1 "this pass starts a new one: use full-branch scope" (`skills/code-review/SKILL.md:121-124`) and rubric.md "a pass that starts a new loop ... writes the line afresh" (`rubric.md:42-43`) reset the range and the run count; the parenthetical says the iteration counter is not reset, so the two layers differ by design and the text says so. Superseding loop (`:32`) concerns carrying rows, not counters, and does not conflict. Header "`Iteration N of 3`" with "N is 1, 2, or 3" (`:39-42`) and "stop and reconcile against the prior review artifacts" agree with carrying the count. The gate's trigger is "When iteration 3 ends without an exit condition met" (`:71`); a branch that exited at iteration 3 and is re-dispatched is not "past the cap" by that trigger, but `:26` ("iteration 4 cannot begin until an explicit `escalate | split | abandon` decision has been recorded") still blocks its next pass, and pr-prep 3e says "Do not begin a fourth iteration without that gate's written decision" (`workflows/pr-prep.md:277`). Escalation's "`Iteration 4 of N`" (`:83`) is consistent.

**Evidence:** `workflows/review-fix-loop.md:24-89`, `workflows/pr-prep.md:277`, `skills/code-review/SKILL.md:115-129`, `:750-757`, `skills/code-review/references/rubric.md:24-44`

---

## Claim 30: Early split trigger "continues toward exit on this branch's counter" and size re-check "keeps this branch's iteration counter, so a split never resets the cap"

**Location:** `workflows/review-fix-loop.md:55`, `:63`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with the per-branch counter; does not cover the split mechanics themselves.
**Legibility-target:** for-orchestrator-synthesis

Both now say "this branch's", matching `:28` "the counter belongs to the branch" (paraphrased — no further quote needed because Claim 29 quotes all three lines).

**Evidence:** `workflows/review-fix-loop.md:28`, `:55`, `:63`

---

## Claim 31: "In five loops, 76 of 97 red and amber rows a re-review pass raised were in the loop's own fixes and records, and each loop had a fix chain that narrowed a finding instead of removing its cause"

**Location:** `workflows/review-fix-loop.md:101`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with the cited doc's counts and its chain finding; does not re-audit that doc's classification (its own fact-check section reports the totals Verified).
**Legibility-target:** for-orchestrator-synthesis

"P1: about 78% of re-review findings are in the loop's own fixes and records (F plus L, 76 of 97)" (`docs/working/research-2026-12-01-review-loop-cap-research.md:198`); "All five loops had a chain of fixes that narrowed instead of removing a cause" (`:344`). The doc's short answer words it "restated or narrowed" (`:25`), which the section's "narrowed" compresses without changing the claim.

**Evidence:** `docs/working/research-2026-12-01-review-loop-cap-research.md:13-25`, `:119-128`, `:198`, `:344`

---

## Claim 32: Fix discipline's four rules and the "[divergence detection](#divergence-detection-stuck-loop-signal)" link

**Location:** `workflows/review-fix-loop.md:103-106`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the anchor resolves and the rules match the brief's three plus the re-fire rule; does not judge the rules.
**Legibility-target:** for-orchestrator-synthesis

"`## Divergence detection (stuck-loop signal)`" (`:145`) slugs to `divergence-detection-stuck-loop-signal`. The cap doc's recommendation names the first three ("fewest lines", "points to the rule's owner instead of restating", "cites code by path and name, not by line number", `research-...-cap-research.md:29`); the fourth rule matches the section's own Action step "Do not patch the re-fired finding again at the same surface" (`:164`).

**Evidence:** `workflows/review-fix-loop.md:99-106`, `:145-172`, `docs/working/research-2026-12-01-review-loop-cap-research.md:29`

---

## Claim 33: Commit 684c34b7 message ("pins all of the above"; "links the workflow's exit conditions and no longer states a clean-pass count"; Notes "2-clean pairing is no longer stated in any instruction")

**Location:** `git:684c34b7` (commit message body)
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers each bullet against the commit's diff; does not re-raise "pins all of the above" as a new finding (an override-log row already settles it, matched by the re-flagged-settled-decisions filter).
**Legibility-target:** for-author

All bullets match `git show 684c34b7`, except "`test/skills/review-fix-discipline.bats pins all of the above`": no case greps the pr-prep 3a Step 1 link or mechanic 6's `Fact-check runs:` clause (`test/skills/review-fix-discipline.bats:32-82`). Already recorded: rubric A7 and `docs/reviews/override-log.md:1035` (whose verdict cell is wrong, Claim 8). The Notes line holds at HEAD (Claim 16's `rg`).

**Evidence:** `test/skills/review-fix-discipline.bats:32-82`, `docs/reviews/override-log.md:1035`

---

## Claim 34: Commit b3f0b794: "Loop pass at 684c34b7: fact-check k=1, security, api-consistency; performance skipped (no evidence in domain). 0 red, 7 amber, 3 green."

**Location:** `git:b3f0b794` (commit message body)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the message against the pass-1 rubric it adds; does not verify the critics' own reports.
**Legibility-target:** for-orchestrator-synthesis

`git show b3f0b794:docs/reviews/code-review-rubric-...md` starts "Commit: 684c34b7 / Fact-check runs: 1" and lists the three reports; the Skipped Core Critics table names performance-reviewer, "No corroborating evidence in domain" (`docs/reviews/code-review-rubric-2026-12-01-feat-review-fix-discipline.md:78`).

**Evidence:** `docs/reviews/code-review-rubric-2026-12-01-feat-review-fix-discipline.md:76-78`

---

## Claim 35: Commit eff35199 message (A1-A7, C1-C3 bullets; Notes "rubric.md's rationale line keeps 'decision 031's 0R+0A merge standard' as attributed history, not as an exit rule")

**Location:** `git:eff35199` (commit message body)
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers each bullet against `git diff 684c34b7 eff35199`; does not re-raise the two loose phrases beyond the rubric's existing C5 row.
**Legibility-target:** for-author

The A1-A6 and C1-C3 bullets match the diff (Claim 6). Two phrases are loose, as rubric C5 already records ("`C5 | eff35199's message: "override-log row added" (not in the machine-row format) and "attributed history" (the clause after it was present tense)`", rubric file `:45`): at eff35199 the rubric.md clause read "a comment fix costs the same as an ack, so it is still fixed", a present-tense rule, not history. The message also has no `Size:` line (rubric C8, fixed by d9d796c5 carrying it).

**Evidence:** `docs/reviews/code-review-rubric-2026-12-01-feat-review-fix-discipline.md:45`, `:48`

---

## Claim 36: Commit d9d796c5: "Size: 145 code lines against main (after iteration 1's fixes)" / "Size: 149 code lines against main (after iteration 2's fixes)"

**Location:** `git:d9d796c5` (commit message body)
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both counts with pr-prep step 1a's exact command at eff35199 and d9d796c5; does not establish where the size re-check says the line goes (it says "the body of the commit that follows it", which for the 145 count would have been eff35199's own successor, i.e. this commit — consistent).
**Legibility-target:** for-orchestrator-synthesis

Step 1a's command: `git diff --numstat "$BASE"...HEAD -- ':(top)' ':(top,exclude)docs/' | awk '{ n += $1 + $2 } END { print n+0 }'` (`workflows/pr-prep.md:91`), run with HEAD replaced by each commit (worktree, 2026-12-02T02:21Z, exit 0): `684c34b7 133`, `eff35199 145`, `d9d796c5 149`. 145 and 149 match.

**Evidence:** `workflows/pr-prep.md:86-92`, `workflows/review-fix-loop.md:61`; `/tmp/claude-1000/-workspace/61c151e4-d329-4ced-a198-d83ad2a94bfb/scratchpad/size-per-commit-final-r2.txt`

---

## Claim 37: Commit d9d796c5 fix list ("A8: the A7 override-log row gets the machine-row form"; A9-A13, C4, C6, C7; "C4 ... a class instead of a list")

**Location:** `git:d9d796c5` (commit message body)
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers each bullet against `git diff eff35199 d9d796c5`; does not cover the pass-2 review artifacts' contents.
**Legibility-target:** for-author

A9-A13, C6, C7 match the diff (Claim 7). A8: the row has the machine-row Reason form ("`[auto: code-review] commit 684c34b7's message`"), but its `Original verdict` became `Fact-check Incorrect` for a Mostly-accurate finding (Claim 8), so "machine-row form" holds while the row now misstates the verdict. C4 "a class instead of a list": the rubric states the class and keeps three examples in parentheses (`skills/code-review/references/rubric.md:437-438`), so "a class with examples" is the precise version.

**Evidence:** `docs/reviews/override-log.md:1035`, `skills/code-review/references/rubric.md:433-440`

---

## Claims Requiring Attention

### Incorrect
- **Claim 8** (`docs/reviews/override-log.md:1035`): the Accepted-immutable row's `Original verdict` says `Fact-check Incorrect` for a finding whose verdict was Mostly accurate (the row says so itself); the Accepted-immutable mechanism covers only fact-check Incorrects. Either drop the row and tier A7 like C5 (🟢 under the record tier), or keep the row and state the real verdict; the reference's schema has no Mostly-accurate value for this row kind.

### Stale
- **Claim 3** (`docs/reviews/code-review-rubric-2026-12-01-feat-review-fix-discipline.md:5`): header says 6 ambers await resolution; all six (A8-A13) are Fixed in their Status cells.
- **Claim 12** (`docs/working/research-2026-12-01-review-fix-discipline.md:31`): design note's tell list predates the parsed-lines class.
- **Claim 13** (`docs/working/research-2026-12-01-review-fix-discipline.md:35`): size line is 684c34b7's (30/12); HEAD is 38 added, 20 removed (rubric 10, workflow 15, skill 11, pr-prep 2).

### Mostly Accurate
- **Claim 4** (rubric file `:7`): "about 28 KB" is pass 1's diff; pass 2's range was about 105 KB.
- **Claim 17** (`skills/code-review/SKILL.md:131`): "weakens" understates; Stage 1 now says the argument's proviso is unmet.
- **Claim 33** (`git:684c34b7`): "pins all of the above"; already settled (A7 and an override-log row).
- **Claim 35** (`git:eff35199`): "attributed history" and "row added" loose; already rubric C5.
- **Claim 37** (`git:d9d796c5`): A8's fix gives the row the machine-row form but a wrong verdict cell; C4 is a class with examples, not a class instead of a list.

### Unverifiable
- None.

## Caveats and escalations

- **Unstated precedence in rubric.md (for synthesis, not a fact-check verdict).** The new record tier ("tiered 🟢 Consider, whatever its mapped tier", `skills/code-review/references/rubric.md:433-435`) and the immutable-history exception ("is not a tier at all", `:422-423`) both cover a finding about a commit message, and neither says which applies first. This rubric shows the result: A7 (Mostly accurate, 684c34b7's message) went to Accepted-immutable plus a 🟡 row, while C5 (Mostly accurate, eff35199's message) went to 🟢 Open. Likewise the Escalation Rule lets "a fact-check verdict of **Incorrect**" lift a tier (`:484-489`); whether that can lift a record finding back above 🟢 is not said. Whether this rises to a finding is a critic's or the orchestrator's call.
- The A7 rubric row sits in the 🟡 table although rubric.md says an Accepted-immutable item "does not raise it as 🔴/🟡" except where the log cannot be edited (`:424-428`); here the log was edited. Folded into Claim 8's remedy.
- Other sessions' bats processes (worktree `wt-2026-12-01-land-carries-safe-edits`) were running during this pass; none were started by this pass. Every process this pass started ran under `timeout` and had exited before this report was written.

## Goal-Alignment Note
- Success criterion (restated verbatim): A code-fact-check report saved at the output path below, structured per the code-fact-check skill.
- Answered: yes — all ten brief items checked; report saved at `docs/reviews/code-fact-check-report-review-fix-discipline-final-r2.md`.
- Out of scope: pre-existing text outside the branch diff (the replication suite's `skip` at :120, override-log.md's reverse-chronological rule vs practice, pr-prep 3e's single exit sentence); the review artifacts under docs/reviews/ added by the branch, used as inputs only.
- Escalate: Claim 8 (override-log row misstates A7's verdict; the record tier keeps a verdict misstatement at its mapped tier) and the record-tier vs immutable-history precedence gap.
- Decisions I made: treated "past the cap" (review-fix-loop.md:30) as covered by the hard-cap sentence at :26 rather than as a defect; verdicted rubric/research-doc record lines on their facts and noted the branch's own tier rule beside them instead of demoting them myself.
