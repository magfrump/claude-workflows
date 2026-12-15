Commit: 2ffecdd9

# Performance Review — fix/bound-review-by-choice (final confirming pass)

**Scope:** `git diff refs/heads/main...HEAD` (13 commits, 2e2c3ff5..2ffecdd9); `docs/reviews/` read only for the override-log rows
**Date:** 2026-12-14
**Based on:** Stage 1 merged fact-check summary `fc-summary-final3.md` (k=3: 0 Incorrect, 0 Stale, 4 Mostly accurate, all in the research doc)

## Data Flow and Hot Paths

No executable code changes. What runs, and how often:

- **`skills/dev-cycle/SKILL.md`** (three passages, +2,372 bytes: main 116,734 B, HEAD 119,106 B, measured with `wc -c`). Read in full by every dev-cycle iteration, light passes included, once the release carries it. This is the one "hot" path in the diff: per-iteration context, Micro (fixed cost per read).
- **Its behavioural effect**: step 8 now sends a self-mergeable brief to `Policy: self-merge` unless a named owner choice exists. Each avoided by-choice brief removes one merge entry (one owner read, and finished work held until the answer). Baseline from the research doc: 8 by-choice briefs and 6 merge entries on 2026-12-14, 5 holding no decision, 2 (Q-465, Q-467) reaching the owner for no cause but the label.
- **Step 6 rider**: a brief merged in step 7 is moved by the next iteration's `--check-brief` check rather than the same iteration's. Cold, once per merged brief.
- **`test/scripts/build-loop-orchestrator.bats`**: one text-pin case (string matches over `sect` output, three `grep`s, one `awk`). Runs in the test gate only.
- **`docs/failure-patterns.md`**, research doc, review records: read on demand, not on any loop path.

## Findings

No findings.

What was checked and cleared, each with its scope:

1. **Test run time (cleared).** Measured at HEAD: the new case alone, `timeout 120 bats -f 'bounds review by choice' test/scripts/build-loop-orchestrator.bats`, 1.20 s wall including bats startup; the whole file, 69 of 69 ok in 59.7 s wall. The case forks a fixed number of processes (two `sect` awk pipelines, three `grep`, one `awk`) over one 1,477-line file, with no loop over data that grows. Micro × Cold: under the Informational line, nothing to report.
2. **Skill-text size per iteration (settled, premise re-checked, not re-raised).** The override-log row (performance pass 1 F1 / pass 2 F2, Won't-Fix) rests on "2,372 bytes after the pass 2 fixes" and on one avoided merge entry repaying it. Both still hold at HEAD: `wc -c` gives 119,106 − 116,734 = 2,372 bytes, and bc05643f..2ffecdd9 touched only `docs/`, not the skill. The revisit trigger (the watch closes with no by-choice brief avoided) cannot have fired: the text is not released yet.
3. **The rider's cost (cleared).** It defers one `git mv` per merged brief by one iteration. The brief stays In flight for that iteration and gets one extra `--check-brief` call, which step 6 already makes for every In flight item each iteration. A light pass still runs this check (`skills/dev-cycle/SKILL.md:485-486`: "Step 6's check of roadmap items that no open entry or watch names runs in a light pass too"), so the move is not held across light passes. In exchange it removes the failure FP-213 records, a refused merge of main into WT. Stage 1 confirmed by execution that a staged `git mv` makes the merge exit 2. Net saving. Cold.
4. **Owner time and quota the new text causes or saves (cleared as a net saving).** The bound sends fewer briefs to review, so it removes merge entries and does not add any. Loop quota does not change: the policy line decides only how the work merges, and every loop runs its review-fix loop under either policy. The text does not move quota spend earlier. It says a spend that needs the owner "is asked before the brief is written", which is the Rules' existing test, not a new entry. The research doc names the displaced-symptom risk: a cycle might file a pre-brief `you: judgment` entry for an ordinary loop run, which would cost the owner a read the bound meant to save. Its watch notes that risk but counts it only by hand (`docs/working/research-2026-12-15-bound-review-by-choice.md:295`). The cost of that risk cannot be priced before the release. It is already named and watched, so it is recorded here and not raised again.
5. **Record-form clause (cleared).** "in a parenthesis of its own … so the reasons can be counted from the records alone" makes the watch a single `rg` over at most ten cycle files. That count is bounded and runs by hand.

## Endorsements

- The rider removes a refused merge of main into WT (FP-213), at the cost of one deferred `git mv` per merged brief. [fact-check: rider clause — Verified (execution: staged `git mv` + `git merge` exits 2; committed first, merge succeeds)]
- The new bats case adds about 1.2 s wall to a 59.7 s file and has no data-dependent loop. [read: test/scripts/build-loop-orchestrator.bats:542-566, plus `sect` at :24]
- The step 6 check that performs the deferred move also runs in light passes, so a merged brief is moved within one iteration. [read: skills/dev-cycle/SKILL.md:466-486]
- Under the new text, fewer self-mergeable briefs reach the owner as merge entries than under main's text, given the 2026-12-14 baseline (2 of 6 entries had no cause but the label). [unverified — submitted as claim] route: code-fact-check (only the post-release watch can check this; no execution can)

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| — | No findings | — | — | — |

## Overall Assessment

The branch adds no executable path. Its only recurring cost is about 2.4 KB of skill text that every iteration reads. That cost was settled in the override log, and its premise still holds at HEAD byte for byte. The test cost was measured at about 1.2 s of a 59.7 s suite. The rider and the bound both lower cost: the rider removes a refused merge, and the bound removes owner reads and the time finished work waits for an answer. The bound's saving can be measured only by the research doc's post-release watch, which is the right instrument. No profiling is needed.

Legibility-target: `for-orchestrator-synthesis` (a no-findings pass, with cleared scopes for the rubric's Confirmed Good rows).

## Goal-Alignment Note

- **Success criterion (verbatim):** "Every cost the diff adds (test run time, and the owner's or a cycle's time and quota that the new skill text causes or saves) is either reported as a finding with verbatim evidence and a severity, or explicitly cleared with the scope that was checked."
- **Answered:** Test run time was measured and cleared (item 1). The per-iteration read cost is settled, and its premise was re-checked at HEAD (item 2). The rider's cycle cost was cleared (item 3). Owner time and quota were cleared as a net saving, and the displaced-symptom risk was noted as already watched (item 4). The record-form counting cost was cleared (item 5).
- **Out of scope:** The review loop's own token spend (about 545k tokens in pass 1 and about 1,037k in pass 2, per the research doc:241) is a cost of the process, not of the diff. Correctness of the prose is the fact-check's and the other critics' job.
- **Escalate:** nothing.
- **Decisions I made:** I timed the case and the suite at HEAD in the shared worktree, without modifying it. I counted the deferred `--check-brief` call as no new cost, because step 6 already checks every In flight item each iteration.
