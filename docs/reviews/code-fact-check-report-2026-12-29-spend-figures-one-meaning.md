# Code Fact-Check Report

**Commit:** 956dae67
**Replication:** k=3
**Repository:** claude-workflows (worktree wt-2026-12-29-spend-figures-one-meaning, branch fix/spend-figures-one-meaning)
**Scope:** `git diff main...HEAD`, the loop's own review records excluded
**Checked:** 2026-12-29
**Total claims checked:** 5 needing attention, listed here; the verified ones are in the replicate reports
**Summary:** 0 stale, 0 incorrect, 4 mostly accurate, 1 unverifiable by the replicates (settled below)

Merged most-severe-wins from the three replicate reports beside this file (`code-fact-check-report-r1-`, `-r2-`, `-r3-`), which hold the commands, the outputs and the 24 to 26 verified claims of each. This is the third and last pass; the second pass's replicate reports are in the history at aa748b56.

## Claim 1: "Step 7 of skills/dev-cycle/SKILL.md runs this for a finished build loop."

**Location:** `scripts/loop-spend.py:4`
**Type:** Architectural
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** covers which runs step 7 passes to the script, not the figure.
**Legibility-target:** for-author

Step 7 runs it for every ended run, a dropped one included.

**Evidence:** `skills/dev-cycle/SKILL.md:893-895`; r1 claim 1

## Claim 2: "Every build that had ended when this was written has its line"

**Location:** `docs/working/research-2026-12-29-spend-figures-one-meaning.md:59`
**Type:** Invariant
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** covers the records at 956dae67. True of the 2026-12-29 record; older builds stay out through the search's start date.
**Legibility-target:** for-author

**Evidence:** r1 claim 2; r3 claim 24 read the sentence in its context and verified it

## Claim 3: "one of each in the same agent cancels out and is not seen"

**Location:** `scripts/loop-spend.py:292-294`
**Type:** Invariant
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** covers which compaction gaps print a plain total; no real log has this shape.
**Legibility-target:** for-author

A request answered twice beside one never answered cancels out too. The old script does the same.

**Evidence:** r3 claim 1; r1 claim 12 and r2 claim 10 verified only the case the comment names

## Claim 4: "The script now opens every folder with a file of an agent in the tree or of an agent one of them started"

**Location:** message of commit a6310a79
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** covers that message only; the docstring states the limit.
**Legibility-target:** for-author

Accepted as immutable in the override log.

**Evidence:** r2 claim 1

## Claim 5: "Fact-check runs: 1, 3" counts runs per pass

**Location:** message of commit 956dae67
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** the replicates were told not to open the rubric.
**Legibility-target:** for-author

The orchestrator can settle it: the rubric at that commit has the line, and passes 1 and 2 made one and three runs.

**Evidence:** r2 claim 2, r3 claim 2

## Escalations

None. r1, r2 and r3 each report that nothing needs escalating.

## Verdict stability

| Claim | r1 | r2 | r3 | Merged |
|---|---|---|---|---|
| 1 | Mostly accurate | not raised | not raised | Mostly accurate |
| 2 | Mostly accurate | not raised | Verified | Mostly accurate |
| 3 | Verified | Verified | Mostly accurate | Mostly accurate |
| 4 | excluded as accepted | Mostly accurate | excluded as accepted | Mostly accurate |
| 5 | not opened | Unverifiable | Unverifiable | Unverifiable |

Claims with differing verdicts: 2 of 5 (claims 2 and 3), each one step apart.
