# Code Fact-Check Report

**Commit:** 33521bc3
**Replication:** k=3
**Repository:** claude-workflows (branch docs/live-verify-hook-wording-fixes)
**Scope:** `git diff 97935398..33521bc3`: every changed sentence in `hooks/live-verify-gate.sh`, both guides, both research docs, the rubric's Fixed statements and the three commit messages
**Checked:** 2026-12-02
**Total claims checked:** 36 clusters (finest granularity any replicate used: r2's 36 atoms; r1 30, r3 32 cluster into them)
**Summary:** 31 verified, 5 mostly accurate, 0 stale, 0 incorrect, 0 unverifiable

Merged most-severe-wins from `code-fact-check-report-live-verify-wording-final-r1.md`, `-r2.md`, `-r3.md` (each `Commit: 33521bc3`). Only the clusters that are not Verified in every reporting replicate are written out below; every other cluster is Verified in all replicates that surfaced it, and the replicate reports carry their evidence. Probes in all three replicates agree: refused (exit 2) `-a`, `-am`, `--all`, `-ma`, tab-separated, at start or end, `ls -la && git commit`, `git -p commit`; let through (exit 0) `-am"msg"`, `"-a"`, `'-a'`, `-a;`, `-a&&`, `--all&&`, `-a)`, `git -c K=V commit`. Both bats suites 66/66; digest `77c07e9e…` at base and every commit; no non-comment hook line changed.

## Claim 1: "a blank, or the start or end" of the command text on each side of `-a`

**Location:** `hooks/live-verify-gate.sh:54-56`; `guides/cc-isolated-usage.md:976-977`; `guides/devcontainer-setup.md:267-268`; research doc :18
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every single-line spelling; does not cover multi-line commands: grep matches per line, so the start or end of any line also counts (`git commit -m "subject\n-a body"` exits 2).
**Legibility-target:** for-author
**Replicate verdicts:** r1=Verified · r2=Mostly accurate · r3=Verified
**Replicate annotations:** r1+r3: "a newline before `-a` also turns on the check; over-match, the safe direction, noted in Scope" · r2: "exact wording would be 'the start or end of a line'"

Over-match only: the hook gates more commits than the text says, never fewer.

**Evidence:** `hooks/live-verify-gate.sh:106-111`; r2 probe `fcf2/probe-out.txt`

## Claim 2: research doc "a second clean repository (lines 588, 604, 649)"

**Location:** `docs/working/research-2026-12-02-live-verify-hook-wording-fixes.md:10`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** The test at :649 stages a gated file in the second repository before running the hook, so it is not clean; 588 and 604 fit.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Mostly accurate
**Replicate annotations:** none beyond the Scope

**Evidence:** `test/hooks/live-verify-gate.bats:649-660`

## Claim 3: research doc follow-up "needs the option to be followed by a blank or the end of the command"

**Location:** `docs/working/research-2026-12-02-live-verify-hook-wording-fixes.md:44`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the trailing side; omits the leading side (`git commit "-a"` and `'-a'` fail there), which a plan starting from this bullet could miss.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate · r2=Verified · r3=Verified
**Replicate annotations:** r1: "precise version: 'needs a blank, or the start or end of a line, on each side of the option'"

**Evidence:** `hooks/live-verify-gate.sh:108`; r1 probe P1

## Claim 4: rubric A4 source "fact-check pass 2 claims 6b, 6c, 8b"

**Location:** `docs/reviews/code-review-rubric-2026-12-02-live-verify-hook-wording-fixes.md` row A4
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Pass 2 has no claim 6c; its three Mostly accurate claims are 6b, 7b, 8b.
**Legibility-target:** for-author
**Replicate verdicts:** r1=— (noted, out of scope) · r2=Mostly accurate · r3=Verified (noted in Scope)
**Replicate annotations:** r1+r3: "should read 7b"

**Evidence:** `docs/reviews/code-fact-check-report-live-verify-wording-pass2.md`

## Claim 5: commit e0b1a01a "the pattern needs the option as its own word"

**Location:** commit e0b1a01a message
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Same ambiguity 33521bc3 fixed in the files; the commit is written and the files carry the fixed wording.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate · r2=Verified · r3=Verified
**Replicate annotations:** r1: "needs no action"

**Evidence:** `git log -1 e0b1a01a`

## Escalations

None. No replicate escalated anything.

## Verdict stability

36 clusters; 31 agreed (Verified in every reporting replicate); 5 disagreed, each a single replicate's Mostly accurate against Verified elsewhere (Claims 1-5 above, per-replicate verdicts listed there). Agreement rate 31/36 = 86%.
