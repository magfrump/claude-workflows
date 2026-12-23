# Code Fact-Check Report

**Commit:** bbf646dc
**Replication:** k=3

**Repository:** claude-workflows
**Scope:** `git diff main...HEAD -- docs/working/`, one file, docs/working/research-2026-12-22-asks-rerun-2026-12.md
**Checked:** 2026-12-22
**Total claims checked:** 8
**Summary:** 4 verified, 3 mostly accurate, 0 stale, 1 incorrect, 0 unverifiable

Merged most-severe-wins from the three replicate reports beside this file (`code-fact-check-report-r1-`, `-r2-`, `-r3-`), which hold the commands and outputs.

---

## Claim 1: both fired conditions were tripped by the five-day gap

**Location:** `docs/working/research-2026-12-22-asks-rerun-2026-12.md:176`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers condition 2's cause; the printed ratios and condition 3's cause hold.
**Replicate verdicts:** r1=— · r2=Incorrect · r3=— · single-replicate detection
**Replicate annotations:** none

With the five waiting branches landed the ratio is 26 for 31 (0.84), still over 0.75. The nine unforced entries are the other cause.

**Evidence:** 26 merge entries; 26 landings, 31 with the five waiting branches

---

## Claim 2: a gap cannot move the approved share

**Location:** `docs/working/research-2026-12-22-asks-rerun-2026-12.md:306`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers whether a gap moves the share; the seven shares are right.
**Replicate verdicts:** r1=— · r2=Mostly accurate · r3=— · single-replicate detection
**Replicate annotations:** none

It would have read 0.71, not 0.65.

**Evidence:** 17 of 26 against 22 of 31

---

## Claim 3: the drafted Q-482 test matches the two slips

**Location:** `docs/working/research-2026-12-22-asks-rerun-2026-12.md:409-411`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the test followed strictly; not how an agent will read "own working docs".
**Replicate verdicts:** r1=Mostly accurate · r2=Verified · r3=Mostly accurate
**Replicate annotations:** r2: "Does not test a brief whose criteria name no path"

The text does not say to leave out the brief file, which `floor` always refuses.

**Evidence:** `floor` answers `cycle` for the brief file

---

## Claim 4: why candidate [16] cannot ride

**Location:** `docs/working/research-2026-12-22-asks-rerun-2026-12.md:288`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the rider tests; the conclusion holds.
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** none

No open watch names the Idea today; it fails the first two tests instead.

**Evidence:** `skills/dev-cycle/SKILL.md:1136-1150`

---

## Claim 5: the tables of sections 3, 4 and 8

**Location:** `docs/working/research-2026-12-22-asks-rerun-2026-12.md:63-196, 296-310`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers every cell at cd7435d0; not whether a cycle day is the right denominator.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2+r3: "the counter now gives 33 merges for 11-20 to 11-25"

All reproduce.

**Evidence:** appendix A; `scripts/questions.sh counts`; appendix C

---

## Claim 6: nine entries held by no path rule; none of the twelve reasons meets the bound

**Location:** `docs/working/research-2026-12-22-asks-rerun-2026-12.md:138-163`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers `floor` as it is today and the briefs' first versions; meeting the bound is a reading.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1+r2: "Q-452's branch also changes the override log"

All three agree.

**Evidence:** appendix B over 26 entries

---

## Claim 7: sections 5 and 6: overlap, removal counts, owner answers

**Location:** `docs/working/research-2026-12-22-asks-rerun-2026-12.md:197-292`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Counterfactuals stay inferred.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1+r3: "a second reader got 10" of the 11 entries

All three agree.

**Evidence:** `floor` output; `scripts/approval-reask-scan.sh`; the archive

---

## Claim 8: the drafted watch's commands

**Location:** `docs/working/research-2026-12-22-asks-rerun-2026-12.md:386-404`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers conditions 2 to 4 and the dating command on one sentence.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1+r2+r3: "-S gives the archiving date for an archived entry" · r2+r3: "an apostrophe breaks the quotes"

All run.

**Evidence:** runs at seven digests

---

## Claims Requiring Attention

- **Claim 1**: both fired conditions were tripped by the five-day gap
- **Claim 2**: a gap cannot move the approved share
- **Claim 3**: the drafted Q-482 test matches the two slips
- **Claim 4**: why candidate [16] cannot ride

## Escalations

- r2, to the orchestrator: Q-475 and Q-479 may meet the drafted open-entries condition at the next digest. Routed: section 8 now says so.

## Verdict stability

8 clusters. The replicates that reported a cluster agreed on 7; they disagreed on 1 (the drafted Q-482 test: Mostly accurate, Verified, Mostly accurate). Agreement 88%. Two clusters were raised by one replicate only.
