Commit: 538eb49f

# Code Fact-Check Report

**Repository:** claude-workflows (branch feat/dev-cycle-one-decision-entries)
**Scope:** `git diff refs/heads/main...HEAD -- skills test docs/working` (HEAD 538eb49f): the skill, the orchestrator suite and the research doc
**Checked:** 2026-12-02
**Total claims checked:** 8 merged clusters needing attention, of 21 (r1), 30 (r2) and 30 (r3) replicate claims; every other cluster Verified by each replicate that raised it
**Summary:** 0 incorrect, 4 stale, 4 mostly accurate, all in the research doc; the skill text and the suite's pins Verified by all three replicates
**Commit:** 538eb49f
**Replication:** k=3

Merged most-severe-wins from `docs/reviews/code-fact-check-report-one-decision-final-r1.md`, `-r2.md` and `-r3.md` (all `Commit: 538eb49f`). Verified clusters common to the replicates, not repeated here: step 7's [4] handling (option reader gives `unrecognized` for `[4]`, `4`, `**[4]**`, `merge`, `merge with ALT`; `approval()` merges only on `keep` under the exact heading; `--check-answer` prints `from PATH:LINE` for an answers-file answer to an open entry), step 9's session-answer rules, the criterion-5 conclusion, step 0.1's rider against `devcontainer-config/install.sh`, step 8's rider outside the `brief` fingerprint (`migrations.sh check` exit 0, and refusing when moved inside: r3), the line counts (1250 → 1282; Rules bullet 21 lines), the Q-386, Q-391 and `docs/dev-cycle.md` quotes, and the bats pins (exit 0).

## Claim 1: "`--marker` prefixes every line with `> ` ... (`scripts/build-loop.sh` lines 131, 1206, 1215)"

**Location:** `docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md:29`
**Type:** Reference
**Verdict:** Stale
**Confidence:** High
**Evidence:** lines 1206 and 1215 are `status_fields` code since the main merge c6c5f843; the prefixing is at 131, 1244 (comment) and 1282-1283 (code).
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Stale
**Replicate annotations:** r1+r2+r3: "the point they support is true; only the line numbers moved"
**Scope:** covers the cited line numbers; the prefixing behaviour itself is Verified.
**Legibility-target:** for-author

## Claim 2: "the first line ... that starts `Q-NNN:` (or `- Q-NNN:`) or `**Answer`"

**Location:** `docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md:25`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Evidence:** `ANSWER_AWK` (`scripts/lib/dev-cycle-read.sh`) accepts `**Answer:`, `**Answer (` or `**Answered`, any case, not any `**Answer` prefix.
**Replicate verdicts:** r1=Mostly accurate · r2=Verified · r3=Verified
**Replicate annotations:** r1: "the section's conclusion does not depend on this"
**Scope:** covers the answer-line prefixes only.
**Legibility-target:** for-author

## Claim 3: Riders: the step 0.1 count covers each directory "`/opt/claude-workflows` does not hold"

**Location:** `docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md:73`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Evidence:** the skill (`skills/dev-cycle/SKILL.md:308-311`) and the doc's own design note key the count on what the installer reads.
**Replicate verdicts:** r1=— · r2=Stale · r3=Stale
**Replicate annotations:** none
**Scope:** covers the Riders sentence.
**Legibility-target:** for-author

## Claim 4: "233 of 233 pass"

**Location:** `docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md:101`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Evidence:** since the main merge the six suites hold 247; r3 ran them: 247 of 247 pass.
**Replicate verdicts:** r1=— · r2=Stale · r3=Stale
**Replicate annotations:** none
**Scope:** covers the tally.
**Legibility-target:** for-author

## Claim 5: "Five passes ... Fact-check runs: 1, 1, 1, 1, 1"

**Location:** `docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md:109`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Evidence:** the rubric records passes 6 and 7 (`Fact-check runs: 1, 1, 1, 1, 1, 1, 1`).
**Replicate verdicts:** r1=— · r2=Stale · r3=Stale
**Replicate annotations:** none
**Scope:** covers the review-loop section.
**Legibility-target:** for-author

## Claim 6: Q-386's table "after about 80" quoted lines

**Location:** `docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md:23`
**Type:** Configuration
**Verdict:** Mostly accurate
**Confidence:** Medium
**Evidence:** about 71 (Q-385 about 44, Q-388 about 67 fit).
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Mostly accurate
**Replicate annotations:** none
**Scope:** covers the count.
**Legibility-target:** for-author

## Claim 7: "The owner answered 7 lines" of Q-376

**Location:** `docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md:24`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** Medium
**Evidence:** the answer names six Ideas (B1, B2, B5, B7, B10, B12) plus "park the rest".
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Mostly accurate
**Replicate annotations:** none
**Scope:** covers the count.
**Legibility-target:** for-author

## Claim 8: "Files read": Q-388 in `docs/working/questions.md`

**Location:** `docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md` (Files read)
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** Low
**Evidence:** at 47cabb98 Q-388 is in the archive.
**Replicate verdicts:** r1=Mostly accurate (noted in its summary) · r2=— · r3=— · single-replicate detection
**Replicate annotations:** none
**Scope:** covers the file location.
**Legibility-target:** for-author

## Escalations

- r2 → api-consistency-reviewer: `loop_prompt` (`scripts/build-loop.sh`) never says what a [4] answer means; a re-dispatched loop learns to apply ALT only by reading the merge entry step 10's "Answered for you" line points it to (skill step 7, merge-entry outcome; step 10).

## Verdict stability

8 clusters needing attention: 3 agreed among the replicates that raised them (claims 3, 4, 5), 4 disagreed (claim 1: Mostly/Mostly/Stale; claims 2, 6, 7: one replicate below Verified), 1 single-replicate (claim 8). All are doc-only (🟡 under tier policy T at most).
