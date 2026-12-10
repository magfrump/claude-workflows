Commit: fc38bad5

# Code Fact-Check Report

**Repository:** claude-workflows
**Scope:** `git diff 08a8cd08..fc38bad5 -- . ':!docs/reviews'` (feat/answers-file-close-line, pass 3, confirming)
**Checked:** 2026-12-09
**Total claims checked:** r1 31, r2 30, r3 31; 6 clusters below differ from Verified
**Summary:** 1 incorrect, 5 mostly accurate after merging most-severe-wins
**Commit:** fc38bad5
**Replication:** k=3

Replicate reports: `code-fact-check-report-2026-12-09-answers-file-close-line-confirm-r1.md`, `-r2.md`, `-r3.md`.

## Claim 1: research doc "See ... the final gate output in the commit log"

**Location:** `docs/working/research-2026-12-09-answers-file-close-line.md:92`
**Type:** Reference
**Verdict:** Incorrect
**Confidence:** High
**Evidence:** no commit body on the branch holds gate or test output.
**Replicate verdicts:** r1=Incorrect · r2=— · r3=Incorrect
**Replicate annotations:** none
**Scope:** the Tests section's pointer.
**Status after fix:** fixed: the section names the rubric and quotes the runs.

## Claim 2: the `held` refusal says `--check-answer` would read the base's answer line

**Location:** `scripts/build-loop.sh:3116`, `flip()` at `:2696`
**Type:** Behavioral
**Verdict:** Mostly Accurate
**Confidence:** High
**Evidence:** probes: an open entry holding another ID's line (`Q-007: see that one`) reads `keep Q-001 from ...` in `check_answer`, yet the close was refused as held.
**Replicate verdicts:** r1=Incorrect (message reason) · r2=Mostly Accurate · r3=Mostly Accurate
**Replicate annotations:** r1+r2+r3: "fails closed; a legitimate close is refused with a false reason"
**Scope:** `fa`'s line test.
**Status after fix:** fixed in code: `fa` counts only the ID's own `ID:` line or an answer label; message names them; test added (the `Q-007:` note beside Q-001's close lands).

## Claim 3: research doc family 8, "any answer-labelled line"

**Location:** `docs/working/research-2026-12-09-answers-file-close-line.md:77-78`
**Type:** Behavioral
**Verdict:** Mostly Accurate
**Confidence:** High
**Evidence:** same cause as Claim 2.
**Replicate verdicts:** r1=Mostly Accurate · r2=— · r3=—
**Replicate annotations:** none
**Scope:** family 8's wording.
**Status after fix:** fixed with Claim 2.

## Claim 4: SKILL step 9 item 3, `refuse HEAD: --file-answered` "like `refuse HEAD: --migrated` is fixed in the call"

**Location:** `skills/dev-cycle/SKILL.md:1320-1322`, `:1353-1357`; commit fbc0b3a1 ("routed like --migrated")
**Type:** Reference
**Verdict:** Mostly Accurate
**Confidence:** High
**Evidence:** the remedy sentence makes a `--migrated` refusal a stop and did not exempt `--file-answered` from "merge main in".
**Replicate verdicts:** r1=— · r2=Mostly Accurate · r3=Mostly Accurate
**Replicate annotations:** r3: "the ambiguity most likely to misroute a session"
**Scope:** step 9's routing text.
**Status after fix:** fixed: item 3 says to run 3 again with the ID in `--file-answered` only, and the remedy sentence names it. The commit body is history.

## Claim 5: SKILL step 7 closes any open file-answered entry

**Location:** `skills/dev-cycle/SKILL.md:1005-1010`
**Type:** Behavioral
**Verdict:** Mostly Accurate
**Confidence:** High
**Evidence:** the gate refuses the close of an entry that already holds its own answer line (`held`).
**Replicate verdicts:** r1=— · r2=— · r3=Mostly Accurate · single-replicate detection
**Replicate annotations:** none
**Scope:** step 7's stay-open list.
**Status after fix:** fixed: such an entry stays open.

## Escalations

None.

## Verdict stability

6 non-Verified clusters; Claim 2 was surfaced by all three (one Incorrect, two Mostly Accurate); Claims 1 and 4 by two each, agreeing; Claims 3 and 5 by one each. Every other surfaced claim was Verified by each replicate.
