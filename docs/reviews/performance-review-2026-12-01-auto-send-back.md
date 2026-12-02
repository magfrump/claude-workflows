# Performance Review — fix/auto-send-back-skips-cap-gate

**Scope:** branch diff `git diff main...HEAD` at 91cea010 (3 files: `workflows/review-fix-loop.md`, `test/skills/review-fix-discipline.bats`, `docs/working/research-2026-12-01-auto-send-back-skips-cap-gate.md`)
**Date:** 2026-12-01
**Based on:** `docs/reviews/code-fact-check-report.md` (Stage 1, k=1), as summarised in the shared review block

## Data Flow and Hot Paths

The diff adds one paragraph to the review-fix loop's § Hard cap. When the dev cycle sends a ready branch back to its loop (skills/dev-cycle/SKILL.md step 7 "Auto send-back": a conflict with main, or failure-pattern gaps the loop can fix), and the branch has already used its three iterations, the loop runs one git command. If the command exits 0, the loop runs its tests and finishes. It skips the cap-exceeded decision gate (`escalate | split | abandon`), and with it the full `/code-review` pass, which fans out to a fact-check plus about four critic agents, and any `you: judgment` owner question an `escalate` files.

The quantities this changes:
- **Frequency:** cold path. The rule fires at most once per send-back tip, and step 7 limits send-backs to `DISPATCHED` under 3 per brief, so at most a couple of times per brief, and only on branches that already used their three iterations.
- **Cost saved when it fires:** one review pass (roughly 5–6 agent dispatches) and possibly one owner question, which is the binding budget.
- **Cost added:** one `git merge-tree --write-tree` plus one `git diff --quiet` restricted to paths outside `docs/`. Both are local, in-memory merge/diff work proportional to the changed paths, not to repo history.

No measured baseline exists for how often send-backs happen at the cap, how much a review pass costs in tokens, or how long the command takes. Every finding below is speculative.

## Findings

#### The attention saving does not reach most of the send-backs it targets

**Severity:** Low
**Location:** `workflows/review-fix-loop.md:32`; `docs/working/research-2026-12-01-auto-send-back-skips-cap-gate.md:13`
**Move:** Count the hidden multiplications (expected saving per send-back) / Find the work that moved to the wrong place
**Classification:** Macro (decides whether a whole review pass and an owner question run) / Cold path (once per send-back tip, at most a few per brief)
**Confidence:** High (rests on fact-check Claims 10a and 3b, which bind this review)
**Baseline:** no baseline available — flagged as speculative
**Legibility-target:** the loop author reading § Hard cap, and the dev-cycle orchestrator predicting whether a send-back will come back with an owner question

Evidence: "A pass after merging the default branch in, or after fixing a failure-pattern gap the gate named, is not a counted iteration when the new tip matches, outside `docs/`, the last reviewed tip (`REVIEWED`, the newest rubric's `Loop closed at` sha) merged with the default branch ... Any other exit, a merge-tree conflict's included, ... means the cap decision comes first."

The point of the rule is to stop at-cap send-backs from costing a review pass and an owner question. The fact-check found two places where it misses:
- **Claim 10a, conflict send-backs.** The gate refuses on merge-tree(main, tip), and REVIEWED is that tip or its code-identical ancestor, so the exemption's own merge-tree almost always conflicts again (exit 128). The loop then pays the full cost: the command, the cap decision and, in away mode, an `escalate` owner question.
- **Claim 3b, gap-fix send-backs.** If the loop does not also merge main in, the command exits 1 whenever main has moved code since REVIEWED. That happens often on a busy main, so the loop again pays the full cost.

The per-run cost of either miss is small, and failing closed is the correct direction under H2, so this is Low. But the brief's motive (no owner question for a send-back that changed no code) is met only for clean-merge and merge-plus-gap passes. Owner attention is the budget this change exists to save, which is why the gap is worth naming.

**Recommendation:** This adds nothing to the fix the fact-check already asks for. Narrow the stated goal to non-conflicting send-backs (and say a gap-fix pass merges main in first), or choose a check over the resolved tree. Either way, the orchestrator can then predict which send-backs still cost an owner question.

#### `git merge-tree --write-tree` leaves unreferenced objects in the shared object store

**Severity:** Informational
**Location:** `workflows/review-fix-loop.md:32`
**Move:** Trace the memory lifecycle (on-disk objects)
**Classification:** Micro (a few tree/blob objects per run) / Cold path (once per send-back)
**Confidence:** Medium (not probed here, submitted as claim)
**Baseline:** no baseline available — flagged as speculative
**Legibility-target:** maintainers of the shared `/workspace` checkout

Evidence: "`git diff --quiet "$(git merge-tree --write-tree refs/heads/main REVIEWED)" HEAD -- ':(top)' ':(top,exclude)docs/'`"

`--write-tree` writes the merged tree, and any newly merged blobs, into the repository's object database as loose objects that no ref points to. `git gc` prunes them after its grace period. At one run per send-back this is negligible next to what a review pass writes to `docs/reviews/`. It is noted only because the command runs in a checkout that several sessions share.

**Recommendation:** None needed.

## Endorsements (evidence-gated)

- The exemption cannot create an unbounded loop of uncounted passes. Each send-back still uses one of the dev cycle's dispatches ("once per tip and only while `--status` reads its DISPATCHED under 3"), so exempt passes per brief are bounded by that dispatch cap, not by the review counter. [read: skills/dev-cycle/SKILL.md:807-811]
- The check costs one command with one exit code, against the two diffs plus a merge-base computation of the rejected "patch compare" candidate. The rejected candidate also gave false "changed" results that would trigger needless cap decisions. [read: docs/working/research-2026-12-01-auto-send-back-skips-cap-gate.md:22-27]
- The exempt pass still runs the tests ("the loop runs its tests ... and finishes"), so the saving comes from dropping the critic fan-out and the owner question, not from dropping verification. [read: workflows/review-fix-loop.md:32]

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | The attention saving does not reach most of the send-backs it targets (conflict send-backs, and gap fixes without merging main) | Low | `workflows/review-fix-loop.md:32` | High |
| 2 | `merge-tree --write-tree` leaves unreferenced loose objects (gc reclaims them) | Informational | `workflows/review-fix-loop.md:32` | Medium |

## Overall Assessment

The change makes the loop cheaper overall. When the rule fires it trades a full critic fan-out and a possible owner question for one local git command. It runs on a cold path and stays bounded by the dev cycle's dispatch cap. The only finding of substance is about reach, not cost: as fact-check Claims 10a and 3b show, conflict send-backs and gap fixes made without merging main will still hit the cap decision. So the attention saving is smaller than the brief's motive implies, though never negative. Fixing it in place is the design decision the fact-check already escalated. Nothing here needs profiling.

## Goal-Alignment Note

- **Success criterion (verbatim):** "a markdown report saved to docs/reviews/performance-review-2026-12-01-auto-send-back.md in the worktree, structured per the performance-reviewer skill."
- **Answered:** yes. This report covers the cost of the loop passes and owner attention that the rule changes, and the cost of the git command it names, with Severity, Location, Evidence, Confidence and Legibility-target on each finding.
- **Out of scope:** the correctness of the conflict-case design (the fact-check's Claim 10a escalation owns it; finding 1 only prices it); the hard-coded `refs/heads/main` against "default branch" wording (API consistency); findings that assume a hostile author (S1).
- **Escalate:** none new. Finding 1 adds the attention-cost angle to the existing Claim 10a/3a escalation.
- **Questions/Decisions:** none.
