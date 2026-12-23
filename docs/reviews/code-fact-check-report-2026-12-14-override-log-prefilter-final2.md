**Commit:** 1ed1641f
**Replication:** k=3

# Code Fact-Check Report

**Repository:** claude-workflows
**Scope:** `git diff ec055635...1ed1641f` on `feat/override-log-prefilter` and its commit messages; second final confirming pass
**Checked:** 2026-12-14
**Total claims checked:** 56 (r1), 68 (r2), 64 (r3); merged below as the 15 clusters any replicate marked other than Verified, plus a Verified tally
**Summary:** 3 Incorrect (2 already Accepted-immutable), 2 Stale, 7 Mostly accurate, 3 Unverifiable after the most-severe-wins merge; every other claim Verified by all reporting replicates

Merged by the orchestrator from `code-fact-check-report-2026-12-14-override-log-prefilter-final2-r1.md`, `-r2.md` and `-r3.md` (each `Commit: 1ed1641f`). Verdicts only are merged; evidence and Scope lines are in the replicate reports, cited by claim number. Mechanical collation: no claim or evidence here is the orchestrator's own.

## Claim 1: The script header's "Unread input is never 'no rows'" (splitlines on the diff)

**Location:** `scripts/override-log-prefilter.py:28, :80`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** As in the winning replicate's report; see the replicate claim numbers.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Verified · r2=Incorrect (claim 43b) · r3=Verified
**Replicate annotations:** r2: "str.splitlines() also breaks at \f and other separators, and text mode turns a stray \r into a newline; the rest of the line has no +/- prefix and is skipped: 0 of 3 rows, exit 0" · r3: "dated rows above the `## Entries` heading are never read (the real log has a format table there)"

---

## Claim 2: Research doc option A: "16 of the 30 citations"

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:43`
**Type:** Reference
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** As in the winning replicate's report; see the replicate claim numbers.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Stale (claim 13) · r2=Stale (claim 21) · r3=Stale (claim 23)
**Replicate annotations:** r1+r2+r3: "the recall section now counts 31"

---

## Claim 3: Research doc open question: "29 of 30 cited rows printed, none of the 29 by nopath"

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:103`
**Type:** Reference
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** As in the winning replicate's report; see the replicate claim numbers.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Stale (claim 21b) · r2=Stale (claim 31b) · r3=Stale (claim 30b)
**Replicate annotations:** r1+r2+r3: "should be 30 of 31" · r3: "option [2] gives back about half the saving, not most"

---

## Claim 4: Rubric A15 "Fixed" for the 30-of-31 correction

**Location:** `docs/reviews/code-review-rubric-2026-12-14-feat-override-log-prefilter.md:44`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** As in the winning replicate's report; see the replicate claim numbers.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate (claim 5) · r2=— · r3=Mostly accurate (claim 13)
**Replicate annotations:** r1+r3: "missed research doc lines 43 and 103"

---

## Claim 5: Rubric: "526 lines by git diff --stat"

**Location:** `docs/reviews/code-review-rubric-2026-12-14-feat-override-log-prefilter.md:88`
**Type:** Quantitative
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** As in the winning replicate's report; see the replicate claim numbers.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate (claim 7) · r2=Mostly accurate (claim 15) · r3=Mostly accurate (claim 17)
**Replicate annotations:** r1+r2+r3: "529 insertions plus 3 deletions, 532; still over 500"

---

## Claim 6: Research doc: "about 7%" attributed to excluding bare names and docs/ tokens

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:94`
**Type:** Quantitative
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** As in the winning replicate's report; see the replicate claim numbers.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate (claim 19) · r2=Mostly accurate (claim 28) · r3=Mostly accurate (claim 27)
**Replicate annotations:** r1+r2+r3: "the 6.7% drops only mention input from docs/working/ and docs/roadmap.md"

---

## Claim 7: Script header ident rule: "distinctive"

**Location:** `scripts/override-log-prefilter.py:15-18`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** As in the winning replicate's report; see the replicate claim numbers.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate (claim 27) · r2=Mostly accurate (claim 38) · r3=—
**Replicate annotations:** r1+r2: "omits the 4-character minimum and the COMMON_IDENTS exclusions"

---

## Claim 8: Rubric R1: "408 rows" and the open question as the doc's "last section"

**Location:** `docs/reviews/code-review-rubric-2026-12-14-feat-override-log-prefilter.md:18`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** As in the winning replicate's report; see the replicate claim numbers.
**Legibility-target:** for-author
**Replicate verdicts:** r1=— · r2=Mostly accurate (claim 1) · r3=Mostly accurate (claim 2)
**Replicate annotations:** r2: "405, as A12 records" · r3: "a Files read section follows it"

---

## Claim 9: Research doc: "every failure exits 2"

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:28`
**Type:** Error-handling
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** executed
**Scope:** As in the winning replicate's report; see the replicate claim numbers.
**Legibility-target:** for-author
**Replicate verdicts:** r1=— · r2=— · r3=Mostly accurate (claim 22b) · single-replicate detection
**Replicate annotations:** r3: "a crash exits 1; Step 3.5 falls back either way"

---

## Claim 10: SKILL.md Important Reminders bullet on the pre-filter

**Location:** `skills/code-review/SKILL.md (Important Reminders)`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** As in the winning replicate's report; see the replicate claim numbers.
**Legibility-target:** for-author
**Replicate verdicts:** r1=— · r2=— · r3=Mostly accurate (claim 47) · single-replicate detection
**Replicate annotations:** r3: "leaves out the full read when the scope is not a git range"

---

## Claim 11: Commit b94b69ca's message rule descriptions

**Location:** commit b94b69ca
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Scope:** As in the winning replicate's report; see the replicate claim numbers.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Incorrect (claim 48) · r2=— · r3=Incorrect (claim 54)
**Replicate annotations:** r1+r3: "already Accepted-immutable as rubric A5"

---

## Claim 12: Commit 437f11fe's message: 408 rows

**Location:** commit 437f11fe
**Type:** Quantitative
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** As in the winning replicate's report; see the replicate claim numbers.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Incorrect (claim 51) · r2=— · r3=Incorrect (claim 57a)
**Replicate annotations:** r1+r3: "already Accepted-immutable as rubric A16"

---

## Claim 13: Research doc recall and size aggregates over 14 reviews

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:44-46, :78-84`
**Type:** Quantitative
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** executed
**Scope:** As in the winning replicate's report; see the replicate claim numbers.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Unverifiable (claim 17) · r2=Unverifiable (claims 22, 26b) · r3=Unverifiable (claim 24b)
**Replicate annotations:** r1+r2+r3: "the cases list was never committed"

---

## Claim 14: Rubric A10 and commit 3a725bde timings

**Location:** `docs/reviews/code-review-rubric-2026-12-14-feat-override-log-prefilter.md (A10); commit 3a725bde`
**Type:** Quantitative
**Verdict:** Unverifiable
**Confidence:** Low
**Verification mode:** executed
**Scope:** As in the winning replicate's report; see the replicate claim numbers.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=— · r2=Unverifiable (claims 8b, 62b) · r3=—
**Replicate annotations:** r2: "520 idents took 12.4 s here; host-dependent"

---

## Claim 15: Commit 7f10210e: "step 1a count 399"

**Location:** commit 7f10210e
**Type:** Quantitative
**Verdict:** Unverifiable
**Confidence:** Low
**Verification mode:** static
**Scope:** As in the winning replicate's report; see the replicate claim numbers.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Unverifiable (claim 50b) · r2=— · r3=Verified (claim 56)
**Replicate annotations:** r3: "227+13+4+155 = 399"

---

## Escalations

- `scripts/override-log-prefilter.py` read_rows (r3 Goal-Alignment) → orchestrator: dated rows above `## Entries` are never read; refusing table lines there would break on the real log's format table.

## Verdict stability

Clusters two or more replicates reported: 11; all reporting replicates agreed on 10 (claim 1 disagreed: Verified/Incorrect/Verified; claim 15 Unverifiable/Verified). Single-replicate detections: claims 9, 10.

## Goal-Alignment Note
- Success criterion (restated verbatim): A merged code-fact-check report for the final confirming pass, most-severe-wins over three replicates.
- Answered: yes — three substantive replicates merged.
- Out of scope: per-claim evidence is cited by replicate claim number, not copied.
- Escalate: the entry under Escalations.
