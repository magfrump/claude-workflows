Commit: a905603c

# API Consistency Review: branch docs/dead-text-sweep-duet (iteration 1)

**Scope:** `git diff ec0556357c5f899e3a90b0b3120805c1e119889f...HEAD` (HEAD a905603c): `workflows/divergent-design.md`, `workflows/pr-prep.md`, `workflows/branch-strategy.md`, `guides/bare-host-hook-wiring.md`, `docs/working/research-2026-12-14-dead-text-sweep.md`
**Date:** 2026-12-14
**Based on:** `docs/reviews/code-fact-check-report-2026-12-14-dead-text-sweep-i1.md` (k=1)

The "public surface" here is workflow contracts: sections, checklist items and output formats that other workflows, skills, tests, loops and decision records consume or describe.

## Baseline Conventions

- **Cross-workflow step references** use the link text `pr-prep step <N><letter>` pointing at the enclosing `####` heading anchor, because sub-steps (`**a. Size gate ...**`) are bold paragraphs with no anchor of their own. Precedent: `workflows/review-fix-loop.md:78,80` (`[pr-prep step 1a](pr-prep.md#1-gate-checks)`), `workflows/review-fix-loop.md:8,118` (`[pr-prep step 3b](pr-prep.md#3-review-fix-loop)`), and unlinked prose in `guides/pr-prep-quick-ref.md:11` and `guides/completion-signals.md:82`.
- **Decision records** are final, but later behaviour changes that make a record's text wrong get a dated `> **Note (YYYY-MM-DD, ...):**` block appended rather than an edit to the body. Precedent: `docs/decisions/012-hypothesis-grammar-for-user-surfaced-evaluation.md:108`.
- **DD decision-history searches** are greps with placeholder keywords (`keyword1|keyword2`) that come from the working problem statement. Precedent: `workflows/divergent-design.md:56-58` (step 1.0).
- **Unverified host-side facts in guides** are marked inline as "not verified". Precedent: `guides/bare-host-hook-wiring.md:185` ("... is not verified").
- **Frozen artifacts**, meaning eval outputs under `test/skills/*/output/` and run snapshots under `runs/`, record past behaviour and are not kept in sync with workflow text.

## Name-Pattern Audit

The diff removes surface and adds no new public names: no new section headings, checklist items, output fields or anchors. The one new reference it adds is audited here.

| New name / reference | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `[pr-prep step 1a](pr-prep.md#1-gate-checks)` | cross-workflow link | same link twice in review-fix-loop; `[pr-prep step 3b](pr-prep.md#3-review-fix-loop)` | `workflows/review-fix-loop.md:78,80,118` | Consistent. It uses the same text and anchor shape, and the anchor resolves to `#### 1. Gate checks` (`workflows/pr-prep.md:82`), as the fact-check also verified |
| `rg -n -i "keyword1\|keyword2" docs/decisions/` (step 1.1 search) | in-workflow command | step 1.0's `grep -B 1 -A 20 "Pruned candidates" docs/decisions/*.md \| rg -i "keyword1\|keyword2"` | `workflows/divergent-design.md:58` | Consistent in placeholders and case-insensitivity. The tool and path forms differ slightly (Finding 3) |

## Findings

#### 1. Decision 012's Q-038 note still says DD Path C keeps the round claim as the "machine copy"

**Severity:** Inconsistent
**Location:** `docs/decisions/012-hypothesis-grammar-for-user-surfaced-evaluation.md:108` (not in the diff); this disagrees with `workflows/divergent-design.md:341-345` (in the diff)
**Move:** 3 (trace the consumer contract: documentation drift)
**Confidence:** High
**Legibility-target:** a future reader following decision 012 to the DD workflow (agent or owner)

Evidence (decision 012, line 108, quoted in full):
> Path C now files a `you: judgment` entry in `docs/working/questions.md` as the user-facing copy and keeps the round claim as the machine copy (`workflows/divergent-design.md` step 4, Path C).

Evidence (the branch's DD, line 341, excerpt):
> The unresolved choice then reaches the user *asynchronously* through one artifact:

Evidence (the branch's DD, line 345):
> The live prompt is reserved for Path B. What selects Path C over Path B is that no human is present to answer (a build loop, any non-interactive run).

The branch removes the "machine copy" bullet from Path C, the step-5 `Round claim` subsection and the step-5 Done-when item. Decision 012's note names `workflows/divergent-design.md` step 4, Path C as the place that keeps the round claim, so it now points at a contract that no longer exists. Pillar 1b of 012 (lines 78-106) still defines the `## Hypothesis: this round's claim` grammar for the retired SI planner. That part is historical and fine as is. Only the line-108 note makes a present-tense claim about DD. The fact-check's "no dangling round-claim references remain in DD" holds inside DD, but it did not cover this reference back into DD from outside it. No script or test consumes the note, so nothing breaks at runtime. The risk is a reader of 012 looking for a DD section that is gone, or putting it back.

**Recommendation:** Following the 012 precedent of dated notes, append one, e.g. `> **Note (2026-12-14, triage A7):** DD no longer emits the round claim; Path C files only the questions.md entry. Log row 93 retired the self-improvement loop, the only producer context.` Do not edit the original sentence. Alternatively, record the change as a row in `docs/decisions/log.md`.

#### 2. pr-prep still frames a step around a self-improvement "Round 1 rejection" (left over from the same sweep)

**Severity:** Minor
**Location:** `workflows/pr-prep.md:376` (not in the diff; same file and same retired-loop residue class as the removed `pr-prep-pre-mortem-fallback-r2` comment)
**Move:** 3 (documentation drift)
**Confidence:** High (the fact-check verified that commit `3dbcd78` is unreachable and that the line comes from the round-2 loop commit 64625ca77)
**Legibility-target:** pr-prep readers; the research doc's completeness claim

Evidence (line 376, excerpt and truncated):
> The template requires a `Decisions referenced:` line — a manual, conscious check the author fills in. This re-attempts a Round 1 rejection (commit `3dbcd78`) that tried to auto-detect citations by scanning `Relevant paths` fields in `docs/decisions/*.md`. ...

The branch removed pr-prep's other loop-round residue (the R1/R2 separability comment that cited unreachable `6ee0ae8`) and kept this one, which has the same shape. The research doc's statement "Nothing else in pr-prep pointed at the loop" is therefore wrong (fact-check, Incorrect/medium). The rationale (manual check rather than regex auto-detection) is still useful. Only the "Round 1 rejection (commit `3dbcd78`)" framing is dead.

**Recommendation:** Rephrase without the round or commit reference, e.g. "Auto-detecting citations by scanning `Relevant paths` was tried and rejected; ...". Alternatively, correct the research doc's sentence and explain why this line stays.

#### 3. Step 1.1's new search uses `rg` on the directory while step 1.0 uses `grep` on `*.md`

**Severity:** Informational
**Location:** `workflows/divergent-design.md:77` (new) compared with `workflows/divergent-design.md:56-58` (existing)
**Move:** 2 (naming and form against the grain of the nearest neighbour)
**Confidence:** High

Precedent: `grep ... docs/decisions/*.md | rg -i "keyword1|keyword2"` used in `workflows/divergent-design.md:58`

Evidence (step 1.0, line 58):
> `grep -B 1 -A 20 "Pruned candidates" docs/decisions/*.md | rg -i "keyword1|keyword2"`

Evidence (step 1.1, line 77, excerpt):
> Use the step-1.0 keywords, e.g. `rg -n -i "keyword1|keyword2" docs/decisions/`, then read only the matching log rows and the `NNN-*.md` records the matches point to.

The two searches agree on placeholders, case-insensitivity and keyword source: "the step-1.0 keywords" resolves to step 1.0's "2-4 keywords from the diagnosis". The differences are cosmetic. Step 1.0 uses `grep` and step 1.1 uses `rg`. Step 1.0 matches `*.md` at the top level and step 1.1 searches the directory recursively. `docs/decisions/` is currently flat and all `.md`, so both cover the same files. They do different jobs (one filters Pruned sections, the other finds any adjacent decision), so a single command is not expected. Step 1.0 already pipes into `rg`, so the mix of tools exists within a single line and is not new. The fact-check checked the 157 KB figure (`wc -c` = 156570). Nothing depends on the command's exact form: no checklist item, eval criterion or test asserts it. The step-1 Done-when list (lines 110-118) checks only step 1.0's grep and has no candidate-0 item, before or after the branch.

**Recommendation:** None required. If you want the two to match, write `docs/decisions/*.md` in step 1.1 too, so the scope matches step 1.0 and cannot pick up a non-.md file added later.

#### 4. Frozen eval outputs and a run snapshot still contain the old DD text

**Severity:** Informational
**Location:** `test/skills/divergent-design/output/tc-dd{1,2,3}-*.transcript.jsonl`; `runs/dd-cross-model-2026-07-30/prompt.md:489` (and its round-claim lines)
**Move:** 3 (test drift)
**Confidence:** High
**Legibility-target:** anyone rerunning or diffing DD evals

Evidence (`runs/dd-cross-model-2026-07-30/prompt.md:489`, excerpt):
> Before generating, scan `docs/decisions/log.md` and any `NNN-*.md` files in `docs/decisions/` for adjacent prior decisions on similar problems.

These are recorded inputs and outputs of past runs, not fixtures that assert workflow text. `test/skills/divergent-design/eval-criteria.md`, `expected-verdicts.bash`, `fixtures/` and `skills/divergent-design/SKILL.md` contain no round-claim, "machine copy", "multi-round" or log-scan wording (searched). They stay consistent until the next eval rerun regenerates them, which is the expected behaviour.

**Recommendation:** None. Mentioned only so a later grep hit is not read as drift.

## Cross-surface search results (focus questions)

- **Removed DD round-claim contract**, searched with `rg "this round's claim|round claim|round-claim|machine copy|multi-round"` over the repo, excluding `docs/working/`, `docs/reviews/` and `archive/`. Live hits are only decision 012 (Finding 1; the pillar-1b body is historical and correct) and `docs/decisions/010-si-rewrite-three-phase.md` (history of the SI loop, no DD contract). `docs/roadmap.md:528` mentions the retired loop's removal unit and is historical. There are no hits in `skills/` (including `skills/divergent-design/SKILL.md`), the other router skills, `global-instructions/`, `AGENTS.md`, `guides/`, `hooks/`, `scripts/` or `test/` fixtures and criteria. The only test hits are frozen transcripts (Finding 4).
- **"3-4 PRs" wording**: `rg "3-4 (larger )?PRs|3-4 well"` finds it only in `docs/working/` triage, brief and feedback docs and the fact-check report, which describe the old text. No other workflow, skill or guide restates the number, so the new pointer to step 1a's cap leaves no disagreement.
- **Removed pr-prep separability comment**: `rg "pre-mortem-fallback-r2|separability|6ee0ae8"` finds it only in `docs/working/feedback/` and `docs/reviews/`. No self-eval rubric or test greps for it, which matches the fact-check.

## What Looks Good

- The branch-strategy link uses exactly the established `[pr-prep step 1a](pr-prep.md#1-gate-checks)` form from review-fix-loop. It points at the cap and does not restate a number, so the two workflows cannot drift on the size limit again.
- Path C's wording stays coherent after the removal. "through one artifact:" agrees with the single bullet left, and the Path C clause in the step-4 checklist (line 418) was cut at the same point, so the path description and its gate agree.
- The `## Hypothesis: this round's claim` producer contract was removed in all three places it lived (step 4 Path C, the step-5 record subsection, the step-5 Done-when item). No partial contract remains inside DD.
- The bare-host guide note follows the guide's own "not verified" marking convention (line 185), and its cited audit file exists at `docs/working/feedback/claude-workflows upstream-drift audit.md`.

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | Decision 012 Q-038 note still says DD Path C keeps the round claim as the machine copy | Inconsistent | `docs/decisions/012-hypothesis-grammar-for-user-surfaced-evaluation.md:108` | High |
| 2 | pr-prep still frames `Decisions referenced:` around an SI "Round 1 rejection (commit `3dbcd78`)" | Minor | `workflows/pr-prep.md:376` | High |
| 3 | Step 1.1 search (`rg` on dir) differs in form from step 1.0 (`grep` on `*.md`) | Informational | `workflows/divergent-design.md:77` vs `:58` | High |
| 4 | Frozen eval transcripts and run snapshot carry the old DD text | Informational | `test/skills/divergent-design/output/*.jsonl`, `runs/dd-cross-model-2026-07-30/prompt.md` | High |

Formatting note, carried from the fact-check and confirmed with `cat -A`: removing DD's last step-5 Done-when item left no blank line between the final checklist item and `## Variant: Epistemic Reasoning` (around `workflows/divergent-design.md:455-456`). It is cosmetic, and CommonMark still starts the heading.

## Overall Assessment

The removals are clean inside the workflows they touch. Nothing that runs (scripts, tests, skills, router stubs, global instructions) consumed the DD round-claim contract, the separability comment or the "3-4 PRs" number, so no consumer breaks. One cross-surface description now disagrees with the workflow: decision 012's Q-038 note still promises DD a "machine copy" that this branch deleted. The fix is a one-paragraph dated note, in keeping with how 012 was amended before. pr-prep line 376 is leftover residue of the same class that the sweep (and its research doc's completeness claim) missed. Both can be fixed in place within this unit.

## Goal-Alignment Note

- **Success criterion (verbatim):** A markdown report saved to /workspace/.worktrees/wt-2026-12-14-dead-text-sweep/docs/reviews/api-consistency-review-2026-12-14-dead-text-sweep-i1.md (first line `Commit: a905603c`), structured per the api-consistency-reviewer skill.
- **Answered:** whether skills/divergent-design, the router skills, decision 012, test/skills fixtures, AGENTS.md and global-instructions still reference the removed DD round-claim contract or the "3-4 PRs" wording (only decision 012:108 does, as Finding 1; the frozen outputs are Finding 4); whether step 1.1's search is consistent with step 1.0's grep (yes, apart from a cosmetic tool and path-form difference, Finding 3).
- **Out of scope:** whether the bare-host 2.1.341 changelog reading is correct (the note itself says it is unverified, and this sandbox has no egress); security or performance of the docs; the research doc's internal accuracy beyond the pr-prep completeness claim already in the fact-check.
- **Escalate:** none. Both actionable findings are mechanical, in-unit doc edits that need no owner judgment.
