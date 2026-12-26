Commit: 0c69bc8a

# Code Fact-Check Report

**Commit:** 0c69bc8a
**Replication:** k=3
**Repository:** claude-workflows, branch `docs/push-rule-in-workflows`
**Scope:** full branch, `git diff main...HEAD`
**Checked:** 2026-12-25
**Total claims checked:** 4
**Summary:** 1 verified (the shared verdict on all workflow and guide text), 1 mostly accurate, 2 stale, 0 incorrect

This is the merge of the three replicate reports beside it, most severe verdict first. The claims every replicate verified are one entry here; each is spelled out in the replicates. Annotations are shortened.

## Claim 1: F3 row, "As drafted"

**Location:** `docs/working/research-2026-12-25-push-rule-in-workflows.md:18`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the F3 row only; does not dispute that F3 is fixed.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Stale · r2=Stale · r3=Stale
**Replicate annotations:** none

Later fixes added "or was told the PR could not be created" to the "Done when" item and "(leave out the draft PR if there is none)" to the prompt's lead-in. Neither is in the review's draft.

**Evidence:** `workflows/branch-strategy.md:362-363`, `:419`

## Claim 2: "The two commands were cut out of the workflow file"

**Location:** `docs/working/research-2026-12-25-push-rule-in-workflows.md:77`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the count only; does not dispute the table's results.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Stale · r2=Stale · r3=Stale
**Replicate annotations:** none

The table covers three commands since 21db8349 added the "Promote now" row.

**Evidence:** `docs/working/research-2026-12-25-push-rule-in-workflows.md:77-84`

## Claim 3: "The other changes tighten wording and this unit's own records."

**Location:** commit 21db8349 (message body)
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the commit's other workflow edits; its subject line does list C5 to C7.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate · r2=Verified (compound) · r3=Verified (compound)
**Replicate annotations:** r1: the message is immutable and the effect is negligible

The filter was also narrowed to a year, and a "Done when" case was added.

**Evidence:** `workflows/branch-strategy.md:238`, `:419`

## Claim 4: The changed workflow and guide text states the owner's rule, its commands run as described, and its summaries agree

**Location:** `workflows/branch-strategy.md`, `workflows/pr-prep.md`, `guides/`, `global-instructions/CLAUDE.md:7`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the changed passages in both modes, `gh pr create` up to gh's network call, the filter on sample JSON, and the "Promote now" push against a local bare remote; does not establish a pull request created on GitHub, gh's built-in jq, or a protected `dev`.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1+r2+r3: the filter matches the name only, so a head like `dev-refresh-1234-ticket` is dropped · r1+r2: purpose statements still say "all open PRs"; step 1 governs · r1+r2+r3: `guides/parallel-sessions.md:85` does not restate the /active approval · r2+r3: the approval at `workflows/branch-strategy.md:188-191` names the force-push, not the local `git branch -D dev` above it

**Evidence:** `workflows/branch-strategy.md:94-97`, `:232-242`, `:332-388`, `workflows/pr-prep.md:28`, `:314`

## Escalations

None.

## Verdict stability

4 clusters. All replicates agreed on 3 and disagreed on 1, claim 3 (Mostly accurate, Verified, Verified). Counting the claims behind entry 4 one by one (about 20), agreement is about 96%.

## Claims Requiring Attention

- **Stale:** claims 1 and 2.
- **Mostly Accurate:** claim 3.
