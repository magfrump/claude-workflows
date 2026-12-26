Commit: 06464e1f

# Code Fact-Check Report

**Commit:** 06464e1f
**Replication:** k=3
**Repository:** claude-workflows, branch `docs/push-rule-in-workflows`
**Scope:** full branch, `git diff main...HEAD`
**Checked:** 2026-12-25
**Total claims checked:** 5
**Summary:** 1 verified (the shared verdict on all workflow and guide text), 2 mostly accurate, 1 stale, 1 incorrect

This is the merge of the three replicate reports beside it, most severe verdict first. The claims every replicate verified are one entry here; each is spelled out in the replicates.

## Claim 1: "Size: about 60 changed lines outside docs/ against main"

**Location:** commit 06464e1f (message body)
**Type:** Configuration
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the figure against pr-prep step 1a's count; does not affect the size gate, which passes either way.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Incorrect · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** r1+r2+r3: "the message can't be edited; put 85 in the next record"

Step 1a's command prints 85: 51 added, 34 removed.

**Evidence:** `workflows/pr-prep.md:91`

## Claim 2: F5 row, "Same meaning, shorter"

**Location:** `docs/working/research-2026-12-25-push-rule-in-workflows.md:20`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the comparison with the review's draft words; does not question the text itself, which states the rule correctly.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Stale · r2=Stale · r3=Stale
**Replicate annotations:** none

True at 8f652e9f (32 words against the draft's 34). 06464e1f added a sentence, so the passage has 52.

**Evidence:** `workflows/branch-strategy.md:94-97`

## Claim 3: "(The step 2 line … and the 'List open PRs' row … also changed, as part of F6 and F2.)"

**Location:** `docs/working/research-2026-12-25-push-rule-in-workflows.md:25`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers whether the list is complete; does not question the changes.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Verified (compound) · r2=Mostly accurate · r3=Verified (compound)
**Replicate annotations:** none

It leaves out `workflows/pr-prep.md:105` and `workflows/branch-strategy.md:412`.

**Evidence:** `workflows/pr-prep.md:105`, `workflows/branch-strategy.md:412`

## Claim 4: "the filter needs a digit after dev-refresh-, so it drops only dated refresh branches"

**Location:** commit 06464e1f (message body)
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the word "only"; the workflow's own prose does not make this claim.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** r1+r2+r3: "any head starting `dev-refresh-` and a digit goes, such as `dev-refresh-2fa`"

**Evidence:** `workflows/branch-strategy.md:238`

## Claim 5: The changed workflow and guide text states the owner's rule, its commands run as described, and its summaries agree

**Location:** `workflows/branch-strategy.md`, `workflows/pr-prep.md`, `guides/`, `global-instructions/CLAUDE.md:7`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the changed passages in both modes, the `gh pr create` command up to gh's network call, and the filter on sample JSON; does not establish a pull request created on GitHub, or gh's built-in jq.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1+r2+r3: "'the push is a force-push' assumes the rebase rewrote commits" · r1+r2+r3: "purpose statements still say 'all open PRs'; step 1 governs"

**Evidence:** `workflows/branch-strategy.md:94-97`, `:232-242`, `:332-350`, `workflows/pr-prep.md:28`, `:314`

## Escalations

None.

## Verdict stability

5 clusters. All replicates agreed on 3 (claims 2, 4, 5). They disagreed on 2: claim 1 (Incorrect, Mostly accurate, Mostly accurate) and claim 3 (Verified, Mostly accurate, Verified). Counting the claims behind entry 5 one by one (about 20), agreement is about 92%.

## Claims Requiring Attention

- **Incorrect:** claim 1.
- **Stale:** claim 2.
- **Mostly Accurate:** claims 3 and 4.
