Commit: 89f26a42

# API Consistency Review — docs/dead-text-sweep-duet (final confirming pass)

**Scope:** `git diff ec0556357c5f899e3a90b0b3120805c1e119889f...HEAD -- . ':!docs/reviews'` (HEAD 89f26a42): `workflows/pr-prep.md`, `workflows/divergent-design.md`, `workflows/branch-strategy.md`, `docs/decisions/012-hypothesis-grammar-for-user-surfaced-evaluation.md`, `guides/bare-host-hook-wiring.md`, `docs/working/research-2026-12-14-dead-text-sweep.md`
**Date:** 2026-12-14
**Based on:** the k=3 code-fact-check at af41a535 (one Incorrect, fixed in 89f26a42; the rest Verified) and the pass-1 api-consistency review, both under `docs/reviews/`

## Baseline Conventions

The public surface here is workflow contracts: named sections and headings other files grep for, Done-when checklist items, the Path A/B/C decision contract in DD step 4, step anchors linked from other workflows, and decision-record notes.

- Superseded decision text is kept and annotated with a dated `> **Note (YYYY-MM-DD, <source>):**` block rather than edited (decision 012 already carries the 2026-09-21 Q-038 note in this form).
- Cross-workflow links point at step anchors (`pr-prep.md#1-gate-checks` is already used by `workflows/review-fix-loop.md:78` with the same "pr-prep step 1a" link text).
- DD's Path C prose and its step-4 Done-when item describe the same artifacts; the step-5 record body list and the step-5 Done-when list mirror each other.
- Guides mark unverified external claims inline (`Note (not verified ...)`).

## Name-Pattern Audit

The diff introduces no new public names: no new headings, sections, anchors, checklist IDs, fields or file paths. It removes one contracted section name (`## Hypothesis: this round's claim` as a DD output) and one HTML marker (`pr-prep-pre-mortem-fallback-r2`), and reuses one existing anchor.

| New / changed name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `pr-prep.md#1-gate-checks` (link from branch-strategy) | anchor | the same anchor, link text "pr-prep step 1a" | `workflows/review-fix-loop.md:78`; heading `workflows/pr-prep.md:82` | Consistent: same anchor and same link text |
| `> **Note (2026-12-14, triage A7):**` | decision-note block | `> **Note (2026-09-21, Q-038):**` | `docs/decisions/012-hypothesis-grammar-for-user-surfaced-evaluation.md:108` | Consistent: same dated-note form |
| `## Hypothesis: this round's claim` (removed as a DD output) | section heading | decision 012 pillar 1b grammar | `docs/decisions/012-...md:80-106` | Removal; no live consumer (see Consumer trace) |
| `pr-prep-pre-mortem-fallback-r2` (removed HTML marker) | comment marker | none | none: searched `scripts/`, `skills/`, `test/` (excl. `output/`), `hooks/`, `workflows/`, `global-instructions/`, `AGENTS.md` | Removal; no reader |

## Consumer trace (move 3)

Searched for every removed or reworded contract string (`round claim`, `this round's claim`, `multi-round`, `machine copy`, `two artifacts`, `pre-mortem-fallback-r2`, `3dbcd78`, `6ee0ae8`, `3-4 larger`, `candidate 0`, `Round 1 rejection`) across the repo, excluding `docs/reviews/`, `docs/working/` and `archive/`:

- **Live surface (scripts, hooks, skills incl. `skills/divergent-design/SKILL.md`, router skills, `test/` outside `output/`, `global-instructions/`, `AGENTS.md`, other workflows, guides):** no hits. `skills/divergent-design/SKILL.md` only routes to the workflow; `test/skills/divergent-design/eval-criteria.md:36` and `runner.bash:11` cite Path C as "tentative pick, no AskUserQuestion", which the new text still says.
- **Records:** `docs/decisions/012-...md` (now carries the 2026-12-14 note), `docs/decisions/010-si-rewrite-three-phase.md:24` (history of the retired loop), `runs/dd-cross-model-2026-07-30/prompt.md` and its outputs, and `test/skills/divergent-design/output/*` (eval transcripts quoting old DD text). These are records of past runs; pass 1 already ruled them no-action.
- **Known leftover:** `docs/roadmap.md:55` describes this brief; the `docs/roadmap.md:528` open choice was already routed to the dev cycle.
- DD 1.1 now says "Use the step-1.0 keywords". Step 1.0 (`workflows/divergent-design.md:56`) defines "2-4 keywords from the diagnosis", so the reference resolves. `docs/decisions/log.md` is 156,570 bytes, which matches "about 157 KB".
- `guides/bare-host-hook-wiring.md` note: the cited audit file exists, and its row 7 says what the note says. `hooks/wiring.json:136-140`, the credential deny list that `denyRead` mirrors, has no `~/.ssh` entry, so "does not list `~/.ssh`" is accurate.
- Decision log row 93 (`docs/decisions/log.md:116`) retires the self-improvement loop, as decision 012's new note says.

## Internal consistency of each changed paragraph

- **DD Path C:** the prose now names one artifact (`questions.md` entry) and the closing sentence drops the multi-round add-on. The step-4 Done-when item (C) lists the same artifact and no longer mentions the round claim. The step-5 body list and the step-5 Done-when list both lost the round-claim entry, so the two lists still mirror each other. A grep of the whole of `workflows/divergent-design.md` finds no remaining `round claim`, `multi-round` or `trigger applies` text.
- **pr-prep 1c / 6b:** the HTML note is gone; the step-1c prose, the bash block and the step-1 Done-when item (`workflows/pr-prep.md:136`) still agree (skip by default; fire only when no artifact exists and the diff is high-risk). The 6b sentence still explains the manual `Decisions referenced:` line without the round/commit pointer.
- **branch-strategy batching:** "fewer, larger PRs ... each still within the size cap of pr-prep step 1a" agrees with pr-prep 1a ("The cap applies to every unit", `workflows/pr-prep.md:96`).
- **Decision 012:** the earlier Q-038 note still says Path C "keeps the round claim as the machine copy". The new dated note directly below it supersedes that sentence, in the record's existing annotation style.

## Findings

#### DD 1.1 hard-codes a size figure that will drift

**Severity:** Informational
**Location:** `workflows/divergent-design.md:77`
**Move:** 3 (documentation drift)
**Confidence:** Medium

Evidence (verbatim): "`docs/decisions/log.md` alone is about 157 KB (some 39k tokens, December 2026), too much to load on every DD run."

The figure is accurate today (156,570 bytes) and is dated, so a reader can tell when it was measured. The log only grows, so the number will be stale within weeks, but the instruction ("search, don't read it whole") stays right however large the file gets. No consumer parses the number.

Legibility-target: a future DD runner reading step 1.1. They can follow the rule without the figure, so stale text costs them nothing.

**Recommendation:** No action needed. Optionally drop the figure and keep "too large to load on every DD run".

#### Branch-strategy batching advice sits beside parallel-worktrees' per-item review rule (pre-existing)

**Severity:** Informational
**Location:** `workflows/branch-strategy.md:150`; `workflows/parallel-worktrees.md:56-64`
**Move:** 1 (baseline conventions)
**Confidence:** Medium

Evidence (verbatim): branch-strategy: "consider grouping related features into fewer, larger PRs at end of day, each still within the size cap of [pr-prep step 1a](pr-prep.md#1-gate-checks)". parallel-worktrees: "The fixed cost of a review run is cut by re-reviewing only the delta (pr-prep 3d), not by bundling."

The diff did not create this tension; it narrowed it by tying batching to the cap. The two workflows serve different contexts (a single developer's feature stream against an async reviewer, versus a fan-out of independent asks), so they do not strictly contradict each other. A reader who knows both could still take them as conflicting advice on bundling.

Legibility-target: a reader moving between branch-strategy and parallel-worktrees.

**Recommendation:** Out of scope for this sweep. Route it to the dev cycle only if someone reports confusion.

## What Looks Good

- The removals are complete and symmetric. Each removed DD contract (Path C bullet, closing sentence, step-4 checklist clause, step-5 body item, step-5 Done-when item) went out together, so no checklist demands an artifact the prose no longer produces.
- The new branch-strategy link reuses the anchor and the link text that review-fix-loop already uses.
- Decision 012 was annotated, not rewritten, in its existing dated-note form.
- The new DD 1.1 search reuses step 1.0's keywords instead of introducing a second keyword set.
- The guide note flags itself as unverified and cites its source, following the guide's own convention.

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | DD 1.1 hard-codes a log size figure that will drift | Informational | `workflows/divergent-design.md:77` | Medium |
| 2 | Branch-strategy batching vs parallel-worktrees per-item review (pre-existing) | Informational | `workflows/branch-strategy.md:150` | Medium |

## Overall Assessment

The branch is consistent with the repo's workflow contracts. No live surface consumed the removed round-claim section, the pr-prep HTML marker or the reworded 6b pointer: skills, the DD router skill, the DD skill-eval criteria and runner, tests, hooks, scripts, global-instructions, AGENTS.md and the other workflows were all checked. Each changed paragraph now agrees with its paired checklist item, and the one new link resolves to the cap it names. The only remaining mentions of the old text are in run records, eval transcripts, decision history and the roadmap leftovers already routed to the dev cycle. The two findings are Informational and do not block the merge.

## Goal-Alignment Note

The goal is to review docs/dead-text-sweep-duet before it merges, as the final confirming API-consistency pass. This review checked every surface that could disagree with the changed workflow text and the internal consistency of each changed paragraph. It found nothing that blocks the merge. Both findings are Informational, and the second one predates this branch. I edited no files other than this report, made no commits and started no long-running probes.
