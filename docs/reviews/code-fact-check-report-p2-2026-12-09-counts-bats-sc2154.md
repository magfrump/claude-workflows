Commit: 9e99c6db

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-09-counts-bats-sc2154 (branch fix/counts-bats-sc2154)
**Scope:** `59b67711..HEAD`: the two changed lines of docs/working/research-2026-12-09-counts-bats-sc2154.md and the 9e99c6db commit message (docs/reviews/ files in range are review artifacts)
**Checked:** 2026-12-09
**Commit:** 9e99c6db
**Replication:** k=1 (loop pass, decision 031)
**Total claims checked:** 6
**Summary:** 5 verified, 1 mostly accurate, 0 stale, 0 incorrect, 0 unverifiable

Saved by the orchestrator from the fact-check agent's returned report.

## Claim 1: gate 6 lints every .bats file outside the pruned roots (.git/, .claude/, .worktrees/, external/, archive/)

**Location:** `docs/working/research-2026-12-09-counts-bats-sc2154.md:9`
**Type:** Configuration / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** The five prunes in both discovery `find`s, the gate label and `-S warning`; not the shellcheck-missing skip path.
**Legibility-target:** for-orchestrator-synthesis

`scripts/health-check.sh:504-506` and `:511-513` carry the same five `-not -path` prunes; `:529` lints each file.

**Evidence:** `scripts/health-check.sh:67`, `:472-536`

## Claim 2: "which includes this one; one warning fails the gate"

**Location:** `docs/working/research-2026-12-09-counts-bats-sc2154.md:9`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** The file's location, the per-file fail path, and a clean gate command at HEAD (exit 0).
**Legibility-target:** for-orchestrator-synthesis

`scripts/health-check.sh:529-534`: non-zero shellcheck exit calls `fail`.

**Evidence:** `scripts/health-check.sh:529-534`, `test/scripts/questions-counts.bats:121`

## Claim 3: S3 gloss "reuse the existing reviewed mechanism before adding a second, one source of truth per rule"

**Location:** `docs/working/research-2026-12-09-counts-bats-sc2154.md:16`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Wording and meaning against S3; an accurate unquoted abridgement.
**Legibility-target:** for-orchestrator-synthesis

Both phrases come word for word from `docs/constraints.md:17`. Resolves pass-1 A2.

**Evidence:** `docs/constraints.md:17`

## Claim 4: "A1: gate 6 lints every .bats file outside its pruned roots, not every one."

**Location:** commit 9e99c6db message
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** The .bats prune list.
**Legibility-target:** for-orchestrator-synthesis

Same evidence as Claim 1.

**Evidence:** `scripts/health-check.sh:511-513`

## Claim 5: "A2: quote S3 by its own wording (reuse the reviewed mechanism, one source of truth per rule). Adds the pass-1 rubric and fact-check report."

**Location:** commit 9e99c6db message
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** The description of the S3 edit and the two added files.
**Legibility-target:** for-author

"Quote" overstates (the doc abridges S3 unquoted), and the parenthetical drops "existing". The added-files sentence is accurate.

**Evidence:** `docs/constraints.md:17`

## Claim 6: "rubric named by the brief stem so the build-loop own-file rule admits it."

**Location:** commit 9e99c6db message
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** `ownfile()` applied to the two added paths; not the gate run itself.
**Legibility-target:** for-orchestrator-synthesis

`scripts/lib/dev-cycle-read.sh:1053` admits an added `docs/reviews/*-STEM.md`; both files match.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1049-1054`

## Claims Requiring Attention

### Mostly Accurate
- Claim 5: commit 9e99c6db's "quote S3" overstates; cosmetic.

## Goal-Alignment Note
- Success criterion (restated verbatim): A code-fact-check report, in the skill's format, returned in your final message.
- Answered: yes.
- Out of scope: unchanged research-doc lines; review artifact content; full health-check run.
- Escalate: nothing.
