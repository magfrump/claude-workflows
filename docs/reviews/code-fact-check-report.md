# Code Fact-Check Report

**Repository:** claude-workflows (`/workspace/.worktrees/wt-2026-12-01-auto-send-back-skips-cap-gate`)
**Scope:** full branch `git diff main...HEAD`, final confirming pass of `fix/auto-send-back-skips-cap-gate`: `workflows/review-fix-loop.md`, `test/skills/review-fix-discipline.bats`, the research doc, the loop rubric (as a record) and the branch's commit messages. Merged by the orchestrator, most-severe-wins, from `docs/reviews/code-fact-check-report-auto-send-back-final-r1.md`, `-r2.md` and `-r3.md` (all `Commit: 20624360`).
**Commit:** 20624360
**Replication:** k=3
**Checked:** 2026-12-01
**Total claims checked:** 13
**Summary:** 4 verified, 7 mostly accurate, 0 stale, 2 incorrect, 0 unverifiable (merged clusters; the replicates checked 32, 34 and 33 claims)

---

## Claim 1: The rubric's 🟡 table holds rows A1–A9 under one header

**Location:** `docs/reviews/code-review-rubric-2026-12-01-fix-auto-send-back-skips-cap-gate.md:26`
**Type:** Configuration
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the table's parse by `rubric_parse`; does not establish anything about row contents.
**Replicate verdicts:** r1=— · r2=— · r3=Incorrect · single-replicate detection
**Replicate annotations:** r3: "`rubric_parse` reads A1–A5 only and reports `bad 27 a amber table has no Status column`"

A blank line after row A5 splits the table, so A6–A9 sit in a second table with no header row.

**Evidence:** `docs/reviews/code-review-rubric-2026-12-01-fix-auto-send-back-skips-cap-gate.md:26` (blank line between A5 and A6)

---

## Claim 2: Commit 2e41610f's body says "Size: 89 code lines against main"

**Location:** commit `2e41610f` message body
**Type:** Reference
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers pr-prep step 1a's count at that commit; the message cannot be edited (the branch only adds commits).
**Replicate verdicts:** r1=Incorrect · r2=Incorrect · r3=Incorrect
**Replicate annotations:** r1+r2+r3: "the count is 81; 20624360's body corrects it (rubric C11)"

**Evidence:** `workflows/pr-prep.md:91` (the step 1a command) run at 2e41610f: 81

---

## Claim 3: Confirmed Good row 1: "each guard line's removal fails it"

**Location:** `docs/reviews/code-review-rubric-2026-12-01-fix-auto-send-back-skips-cap-gate.md:71`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the ten block lines' mutants; the research doc's own mutant list (six guards plus the merge base) is accurate.
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** r1+r2+r3: "deleting the `: \"${RUBRIC:?…}\"` line survives: the test empties RUBRIC and the hex-sha `case` still refuses it"

**Evidence:** `workflows/review-fix-loop.md:35`; `test/skills/review-fix-discipline.bats:156`

---

## Claim 4: The run case's last step checks "the block ran with RUBRIC unset"

**Location:** `test/skills/review-fix-discipline.bats:156`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers what the step sets and what it can detect.
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** r1+r2+r3: "`RUBRIC= bash` empties the variable rather than unsetting it, and the step passes with or without the `${RUBRIC:?}` line"

**Evidence:** `test/skills/review-fix-discipline.bats:156`

---

## Claim 5: "It exits 0 when, outside `docs/`, the committed tip is the reviewed tip plus what the default branch brought in and every conflict lay under `docs/`"

**Location:** `workflows/review-fix-loop.md:47`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Holds as a condition for exit 0; all over-refusals fail closed.
**Replicate verdicts:** r1=Verified · r2=Mostly accurate · r3=Verified
**Replicate annotations:** r2: "also refuses an untracked file outside `docs/`, a rubric with two `Loop closed at` lines, and differing `Commit:`/`Loop closed at` shas; 4 of 53 closed rubrics in `docs/reviews/` have differing shas and 1 has the line twice" · r1: "an untracked file outside `docs/` gives exit 1; no `refs/heads/main` gives 128 (C4)"

**Evidence:** `workflows/review-fix-loop.md:36-39`; `docs/reviews/code-review-rubric-2026-10-13-feat-build-loop-u4b1.md:1-2`

---

## Claim 6: Rubric status: "all amber rows fixed by the iteration-2 fix commit"

**Location:** `docs/reviews/code-review-rubric-2026-12-01-fix-auto-send-back-skips-cap-gate.md:5`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the status line's attribution.
**Replicate verdicts:** r1=— · r2=— · r3=Mostly accurate · single-replicate detection
**Replicate annotations:** r3: "A1–A5 were fixed by the iteration-1 commit"

**Evidence:** `docs/reviews/code-review-rubric-2026-12-01-fix-auto-send-back-skips-cap-gate.md:5`, `:21-25`

---

## Claim 7: Test comment: "An inherited GIT_DIR or global config would send the fixture's commits elsewhere"

**Location:** `test/skills/review-fix-discipline.bats:100`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the comment's wording against `test/hooks/hermetic-git.bash`.
**Replicate verdicts:** r1=— · r2=— · r3=Mostly accurate · single-replicate detection
**Replicate annotations:** r3: "global config shapes the fixture's commits (hooks, signing) rather than sending them elsewhere"

**Evidence:** `test/hooks/hermetic-git.bash:12-16`

---

## Claim 8: The paragraph's order: run the block after committing the merge or the fix

**Location:** `workflows/review-fix-loop.md:47`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers what the text says of a send-back whose block fails.
**Replicate verdicts:** r1=— · r2=— · r3=Mostly accurate · single-replicate detection
**Replicate annotations:** r3: "the exemption is known only after the merge or fix is committed, so a failing send-back has done that work before its cap decision; the text does not say whether that commit stands"

**Evidence:** `workflows/review-fix-loop.md:47`

---

## Claim 9: Older commit messages (91cea010 "against the last reviewed tip"; 2e41610f "failed a gap fix that did not merge main")

**Location:** commit `91cea010` message; commit `2e41610f` message
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Record findings already open as rubric C8 and C12.
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** none

**Evidence:** `git log main..HEAD`; `workflows/review-fix-loop.md:35-44`

---

## Claim 10: The block's exit codes across scenarios

**Location:** `workflows/review-fix-loop.md:35-44`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** 21, 25 and about 30 scratch-repo scenarios per replicate, the block extracted with the suite's own awk; does not establish behaviour under git older than 2.38.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "`merge -s ours` and a code file moved under `docs/` both refuse" · r1: "runs from a linked worktree"

**Evidence:** `workflows/review-fix-loop.md:35-44`; replicate probe logs under the scratch directories `fc3r1`, `fc3r2`, `fc3r3`

---

## Claim 11: The paragraph's references (`#7-collect`, code-review Step 1, `scripts/build-loop.sh --check`, Phase 2 of pr-prep, the counter-carry clause)

**Location:** `workflows/review-fix-loop.md:32`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers each target's existence and meaning.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

**Evidence:** `scripts/build-loop.sh:1689`, `:1715`; `skills/code-review/SKILL.md:95`; `skills/dev-cycle/SKILL.md:790`

---

## Claim 12: The research doc's factual lines and the suite results (7/7, lint, confine probe exit 3, mutants)

**Location:** `docs/working/research-2026-12-01-auto-send-back-skips-cap-gate.md:1`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers every factual line the replicates listed.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

**Evidence:** `test/skills/review-fix-discipline.bats`; `scripts/confine-tests.sh`

---

## Claim 13: The run case cannot reach an inherited `GIT_DIR`

**Location:** `test/skills/review-fix-discipline.bats:101`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers `GIT_DIR`; global config pinning is read-static.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

**Evidence:** `test/hooks/hermetic-git.bash:35-42`

---

## Claims Requiring Attention

### Incorrect
- **Claim 1** (rubric :26): a blank line splits the amber table; the rubric parser sees A1–A5 only.
- **Claim 2** (commit 2e41610f): `Size: 89` should be 81 (rubric C11; immutable).

### Mostly Accurate
- **Claim 3** (rubric :71): not every guard line's removal fails the run case (the `${RUBRIC:?}` line).
- **Claim 4** (bats :156): the step empties `RUBRIC` and cannot detect the guard's removal.
- **Claim 5** (workflow :47): the block also refuses untracked files, doubled lines and mismatched stamps (fail closed).
- **Claim 6** (rubric :5): A1–A5 were fixed by the iteration-1 commit.
- **Claim 7** (bats :100): global config shapes commits rather than redirecting them.
- **Claim 8** (workflow :47): the text does not say whether a failing send-back's commit stands.
- **Claim 9** (commits): rubric C8, C12.

### Unverifiable
- None.

## Escalations

- orchestrator: Claim 1, the rubric parse (r3).
- orchestrator: Claim 8, whether a failing send-back's merge commit stands (r3).

## Verdict stability

13 clusters; 9 with all reporting replicates agreeing; 4 single-replicate detections (Claims 1, 6, 7, 8, all r3); 1 disagreement (Claim 5: r1=Verified, r2=Mostly accurate, r3=Verified). Agreement among clusters two or more replicates reported: 8/9.

## Goal-Alignment Note
- Success criterion (restated verbatim): a merged report saved to docs/reviews/code-fact-check-report.md, most-severe-wins over the three replicates at 20624360.
- Answered: yes.
- Out of scope: none.
- Escalate: Claims 1 and 8 (above).
