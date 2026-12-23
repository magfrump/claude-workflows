# Code Fact-Check Report

**Commit:** 4547453a
**Replication:** k=3

**Repository:** claude-workflows
**Scope:** `git diff main...HEAD -- docs/working/`, one file, docs/working/research-2026-12-22-asks-rerun-2026-12.md
**Checked:** 2026-12-22
**Total claims checked:** 8
**Summary:** 4 verified, 2 mostly accurate, 0 stale, 2 incorrect, 0 unverifiable

Merged most-severe-wins from the three replicate reports beside this file (`code-fact-check-report-r1-`, `-r2-`, `-r3-`), which hold the commands and outputs.

---

## Claim 1: other `refused: review` lines do not count, because a self-merge loop would have named those files correctly

**Location:** `docs/working/research-2026-12-22-asks-rerun-2026-12.md:430`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the shared override log and self-merge briefs that fell through; none of the 26 entries is misread.
**Replicate verdicts:** r1=Incorrect · r2=Incorrect · r3=Mostly accurate
**Replicate annotations:** r2: "0 of the 89 self-merge landings on main touched that file" · r3: "none came from a brief first committed as `Policy: self-merge`"

No loop can rename the override log, so the reason given is false for it.

**Evidence:** `ownfile` and `floor` in `scripts/lib/dev-cycle-read.sh`

---

## Claim 2: the second watch applies to every merge entry

**Location:** `docs/working/research-2026-12-22-asks-rerun-2026-12.md:426-432`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers which briefs the check reads.
**Replicate verdicts:** r1=Incorrect (within its Claim 1) · r2=— · r3=Mostly accurate
**Replicate annotations:** none

A self-merge brief that fell through at the gate would read as `nothing forced`.

**Evidence:** `skills/dev-cycle/SKILL.md:899-910`

---

## Claim 3: the second watch's labels cover every outcome

**Location:** `docs/working/research-2026-12-22-asks-rerun-2026-12.md:429-433`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the watch followed over the 26 entries.
**Replicate verdicts:** r1=Mostly accurate · r2=— · r3=Verified (note)
**Replicate annotations:** r1+r3: "left to Q-482" has no label

An excluded by-choice reason had no label.

**Evidence:** `docs/working/watching.md` (Q-482)

---

## Claim 4: table 3.2 comes from command A

**Location:** `docs/working/research-2026-12-22-asks-rerun-2026-12.md:81`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers which command yields the columns; every number is right.
**Replicate verdicts:** r1=Verified · r2=Mostly accurate · r3=Verified
**Replicate annotations:** none

A does not print three of the columns; `questions.sh counts` does.

**Evidence:** the doc's appendix A

---

## Claim 5: the tables of sections 3, 4 and 8, with 0.84, 0.72, 0.65 and 0.71

**Location:** `docs/working/research-2026-12-22-asks-rerun-2026-12.md:63-197, 296-310`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers every cell at cd7435d0; not why the load moved.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1+r2+r3: "today's counter gives 33 merges for 11-20 to 11-25"

All reproduce.

**Evidence:** appendices A and C; `scripts/questions.sh counts`

---

## Claim 6: appendix B runs, fails visibly, and gives section 3.5's classes on the 26 entries

**Location:** `docs/working/research-2026-12-22-asks-rerun-2026-12.md:376-392`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers landed, unlanded and unknown tips; not a failed import walk.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2+r3: git's own errors also print

Also answers the security critic's one submitted claim.

**Evidence:** 26 runs in each replicate

---

## Claim 7: sections 5 and 6: overlap, removal counts, owner answers, rider rule

**Location:** `docs/working/research-2026-12-22-asks-rerun-2026-12.md:197-292`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Counterfactuals stay inferred.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

All three agree.

**Evidence:** `floor` output; the reask scan; the archive

---

## Claim 8: the first watch's commands, and what Q-381, Q-446 and Q-482 say

**Location:** `docs/working/research-2026-12-22-asks-rerun-2026-12.md:386-420`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers past digests, not a future one.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

All three agree.

**Evidence:** runs at seven digests; `docs/working/watching.md`

---

## Claims Requiring Attention

- **Claim 1**: other `refused: review` lines do not count, because a self-merge loop would have named those files correctly
- **Claim 2**: the second watch applies to every merge entry
- **Claim 3**: the second watch's labels cover every outcome
- **Claim 4**: table 3.2 comes from command A

## Escalations

None. Every replicate's Escalate line says nothing for the owner.

## Verdict stability

8 clusters. The replicates agreed on 4; they disagreed on 4 (claims 1 to 4: how severe, or whether to raise it). Agreement 50%, all of the disagreement about the drafted second watch and one command citation.
