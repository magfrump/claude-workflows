Commit: 35f2a398

# Code Fact-Check Report

**Commit:** 35f2a398
**Replication:** k=3
**Scope:** feat/git-exec-state-accept-rule, `git diff refs/heads/main...HEAD -- . ':!docs/reviews'` (second final confirming pass, iteration 3)
**Checked:** 2026-12-10
**Total claims checked:** r1 36, r2 32, r3 33, merged from `code-fact-check-report-2026-12-10-git-exec-state-accept-rule-final2-r1.md`, `-r2.md` and `-r3.md`; the most severe verdict wins.
**Summary:** 1 Incorrect on behaviour (R1's fix partial, all three replicates, executed), 1 Incorrect doc pointer, 4 Mostly accurate; the rest Verified.

## Claim 1: "write the baseline only when entry ID is ANSWERED on main's commit" / b1ac2e78 "no longer lets an OPEN entry through"

**Location:** `scripts/lib/git-exec-state.sh:199`, `:224-225`; `docs/working/research-2026-12-07-git-exec-state-c2.md:175` (rule 1); `scripts/lib/dev-cycle-read.sh:1164-1165` ("narrower, so they refuse or decline more"); commit b1ac2e78
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Evidence:** the Status check greps every L record of the entry, fenced lines included, for a `**Needs:**` line ending ANSWERED; ANSWER_AWK reads only the first unfenced Needs line (`dev-cycle-read.sh:1196-1208`). Entry header OPEN, a fenced Needs line ending ANSWERED in the body, `Q-001: seen` added, two answers files disagreeing (row 17) -> `baseline written:` (r1 probe 1, r2 E2, r3 P1). GES_ADDED_AWK's ANSWERED->OPEN rewrite has the same breadth.
**Replicate verdicts:** r1=Incorrect · r2=Incorrect · r3=Incorrect
**Replicate annotations:** r3: "contrived shape, close to the out-of-scope hostile-author case (S1)"; all: "the tested single-Needs-line shape refuses"
**Verification mode:** executed
**Scope:** establishes an OPEN entry passing when a second Needs-shaped line exists and row 17 fires; every line read still had to read seen, [1] or keep.
**Legibility-target:** for-author

## Claim 2: research-2026-12-07 :215 "Review pass 1's fixes: see the review record in research-2026-12-09-..."

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:215`
**Type:** Documentation
**Verdict:** Incorrect
**Confidence:** High
**Evidence:** the 12-09 doc's `## Review` section is still the placeholder.
**Replicate verdicts:** r1=— · r2=Incorrect · r3=—
**Verification mode:** static
**Legibility-target:** for-author

## Claim 3: the "quoted" refusal is "ANSWER_AWK's rule"

**Location:** `scripts/lib/git-exec-state.sh:124-125`, `dev-cycle-read.sh:1163-1164`, commit b1ac2e78 (A12)
**Type:** Documentation
**Verdict:** Mostly Accurate
**Evidence:** it is ANSWER_AWK's rule plus ID's bare heading in a fence (refuses more; check_answer reads `unrecognized` there).
**Replicate verdicts:** r1=Mostly Accurate · r2=Mostly Accurate · r3=Mostly Accurate
**Verification mode:** executed
**Legibility-target:** for-author

## Claim 4: "check_answer's conflict rows skip before its open test"

**Location:** `scripts/lib/git-exec-state.sh:224`
**Type:** Documentation
**Verdict:** Mostly Accurate
**Evidence:** only row 17 can; rows 18 and 19 require the entry answered (`dev-cycle-read.sh:1480`, `:1485`).
**Replicate verdicts:** r1=Mostly Accurate · r2=Mostly Accurate (wording) · r3=—
**Verification mode:** static
**Legibility-target:** for-author

## Verified (summary)

reads_ok and its close-line ending; folding; GES_ENTRY_AWK's records ("the heading and fenced ones too"); GES_ADDED_AWK's multiset; GES_FILE_AWK; ges_files faults; ges_filed's merge wording (merge-only filing refuses, side-branch filing found: executed); rows 17 to 19 wording; SKILL.md:447 including the file-answer route (a file `Q-NNN: 1` reads keep, is closed, then declined: consistent with the preceding sentence) and the step-9 rider; research section 8 rules 2-4, table, choices, residuals; sizes 697, 699, 723, 733; grep 33; commit e898d91d.

## Verdict stability

Claim 1 agreed by all three replicates; Claims 3 by all three; Claims 2 and 4 by one or two. No verdict disagreement on a shared cluster.
