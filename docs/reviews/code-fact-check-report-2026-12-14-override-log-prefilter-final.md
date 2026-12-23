**Commit:** 3a725bde
**Replication:** k=3

# Code Fact-Check Report

**Repository:** claude-workflows
**Scope:** `git diff ec055635...3a725bde` on `feat/override-log-prefilter` and its commit messages; final confirming pass
**Checked:** 2026-12-14
**Total claims checked:** 53 (r1), 53 (r2), 47 (r3); merged below as the 17 clusters any replicate marked other than Verified, plus a Verified tally
**Summary:** 5 Incorrect, 3 Stale, 6 Mostly accurate, 3 Unverifiable after the most-severe-wins merge; every other claim Verified by all reporting replicates

Merged by the orchestrator from `code-fact-check-report-2026-12-14-override-log-prefilter-final-r1.md`, `-r2.md` and `-r3.md` (each `Commit: 3a725bde`). Verdicts only are merged; evidence and Scope lines are in the replicate reports, cited by claim number. Mechanical collation: no claim or evidence here is the orchestrator's own.

## Claim 1: The script header's "Unread input is never 'no rows'"

**Location:** `scripts/override-log-prefilter.py:28`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** As in the winning replicate's report; see the replicate claim numbers.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Verified (claim 30) · r2=Incorrect (claim 30) · r3=Verified
**Replicate annotations:** r2: "a `binary`/`-diff` attribute or diff.<driver>.binary config makes the content diff print 'Binary files differ': 0 of 4 rows, exit 0" · r2+r3: "a diff driver's xfuncname silently narrows the hunk-header ident rows" · r1: "does not cover a changed line starting `-- `/`++ ` read as a file header (claim 31)"

---

## Claim 2: A changed line starting `-- ` or `++ ` is read as a `---`/`+++` file header

**Location:** `scripts/override-log-prefilter.py:15, :77-79`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** As in the winning replicate's report; see the replicate claim numbers.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate (claim 31) · r2=— · r3=— · single-replicate detection
**Replicate annotations:** r1: "repro fcf1/dashprobe.sh prints '0 of 2 rows', exit 0; same family as pass-2 R3"

---

## Claim 3: Research doc: the C15 citation has no row in the log

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:86`
**Type:** Reference
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** As in the winning replicate's report; see the replicate claim numbers.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Incorrect (claim 21) · r2=Unverifiable (claim 13) · r3=Incorrect (claim 20)
**Replicate annotations:** r1+r3: "override-log.md:1122 'rubric C15'; printed on 29eb7c4b; tally is 31 counted, 30 printed"

---

## Claim 4: Research doc: "88 a commit message" among PR-ref-only rows

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:103`
**Type:** Quantitative
**Verdict:** Incorrect
**Confidence:** Medium
**Verification mode:** executed
**Scope:** As in the winning replicate's report; see the replicate claim numbers.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate (claim 26) · r2=Unverifiable (claim 21b) · r3=Incorrect (claim 25)
**Replicate annotations:** r1+r3: "48 rows say 'commit message'; about 145 say fact-check"

---

## Claim 5: Commit b94b69ca's message describes `an edited function` and `or no file` rules

**Location:** commit b94b69ca
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Scope:** As in the winning replicate's report; see the replicate claim numbers.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Incorrect (claim 49) · r2=Incorrect (claim 43) · r3=Incorrect (claim 41)
**Replicate annotations:** r1+r2+r3: "already Accepted-immutable as rubric A5"

---

## Claim 6: Commit 437f11fe's message: 408 rows, reached by branch, commit or ident

**Location:** commit 437f11fe
**Type:** Quantitative
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** As in the winning replicate's report; see the replicate claim numbers.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Incorrect (claim 51) · r2=Incorrect (claim 45a) · r3=Incorrect (claim 43)
**Replicate annotations:** r1+r2+r3: "405 rows, and mention also reaches them; docs already corrected (A12)"

---

## Claim 7: Rubric C3 "Fixed (documented)"

**Location:** `docs/reviews/code-review-rubric-2026-12-14-feat-override-log-prefilter.md:47`
**Type:** Reference
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** As in the winning replicate's report; see the replicate claim numbers.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Stale (claim 8) · r2=Stale (claim 5) · r3=Stale (claim 8)
**Replicate annotations:** r1+r2+r3: "5789b3ff removed the --help/exit-1 sentence"

---

## Claim 8: Rubric A1 status quotes 437f11fe's ident wording

**Location:** `docs/reviews/code-review-rubric-2026-12-14-feat-override-log-prefilter.md:26`
**Type:** Reference
**Verdict:** Stale
**Confidence:** Medium
**Verification mode:** static
**Scope:** As in the winning replicate's report; see the replicate claim numbers.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Stale (claim 3) · r2=— · r3=— · single-replicate detection
**Replicate annotations:** none

---

## Claim 9: Rubric `Scan: pre-filter, 326 of 1052` and "installed skill still says full read"

**Location:** `docs/reviews/code-review-rubric-2026-12-14-feat-override-log-prefilter.md:61`
**Type:** Reference
**Verdict:** Stale
**Confidence:** Medium
**Verification mode:** executed
**Scope:** As in the winning replicate's report; see the replicate claim numbers.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Stale (claim 10) · r2=— · r3=— · single-replicate detection
**Replicate annotations:** r1: "pass 2's ranges give 344 (critics) or 250 (fact-check)"

---

## Claim 10: Script header's ident rule description

**Location:** `scripts/override-log-prefilter.py:16-19`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** As in the winning replicate's report; see the replicate claim numbers.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate (claim 32) · r2=Mostly accurate (claim 25) · r3=Mostly accurate (claim 28)
**Replicate annotations:** r1+r2+r3: "git's funcname line may start with a letter, `_` or `$`" · r1+r2: "omits the distinctive filter, SCREAMING_CASE, code files only" · r1+r3: "a diff driver replaces the rule"

---

## Claim 11: Script header's exit-0 output layout

**Location:** `scripts/override-log-prefilter.py:25`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** As in the winning replicate's report; see the replicate claim numbers.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate (claim 34) · r2=Mostly accurate (claim 28) · r3=—
**Replicate annotations:** r1+r2: "an extra `# no row reaches` line when nothing matches; --help also exits 0"

---

## Claim 12: SKILL.md Step 3.5's rule summary

**Location:** `skills/code-review/SKILL.md:173`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** As in the winning replicate's report; see the replicate claim numbers.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate (claim 44) · r2=Mostly accurate (claim 37b) · r3=—
**Replicate annotations:** r1+r2: "omits the extra `#` line and some rule limits; the first-line check is unaffected"

---

## Claim 13: Rubric: "under 10 files and 500 lines"

**Location:** `docs/reviews/code-review-rubric-2026-12-14-feat-override-log-prefilter.md:72`
**Type:** Quantitative
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** executed
**Scope:** As in the winning replicate's report; see the replicate claim numbers.
**Legibility-target:** for-author
**Replicate verdicts:** r1=— · r2=Mostly accurate (claim 8) · r3=— · single-replicate detection
**Replicate annotations:** r2: "holds under step 1a's count; git diff --stat gives 526 lines without review reports"

---

## Claim 14: Commit 5789b3ff: "hunk-header rule as git applies it"

**Location:** commit 5789b3ff
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** As in the winning replicate's report; see the replicate claim numbers.
**Legibility-target:** for-author
**Replicate verdicts:** r1=— · r2=Mostly accurate (claim 46b) · r3=— · single-replicate detection
**Replicate annotations:** r2: "corrected in the research doc, not the script header"

---

## Claim 15: Research doc recall-check tallies, median and mean over 14 reviews

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:43-47, :78, :82-84`
**Type:** Quantitative
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** executed
**Scope:** As in the winning replicate's report; see the replicate claim numbers.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Unverifiable (claim 16) · r2=Unverifiable (claim 13) · r3=Unverifiable (claims 18a, 19a)
**Replicate annotations:** r1+r2+r3: "the cases list was never committed; spot checks hold apart from C15"

---

## Claim 16: Rubric A10 timings (520 idents 45 s; 8,000 timed out)

**Location:** `docs/reviews/code-review-rubric-2026-12-14-feat-override-log-prefilter.md (A10)`
**Type:** Quantitative
**Verdict:** Unverifiable
**Confidence:** Low
**Verification mode:** executed
**Scope:** As in the winning replicate's report; see the replicate claim numbers.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=— · r2=Unverifiable (claim 4b) · r3=— · single-replicate detection
**Replicate annotations:** r2: "864 idents took 43.3 s on the old code"

---

## Claim 17: Research doc: excluding mention sources gives "about 7%"

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:94`
**Type:** Quantitative
**Verdict:** Unverifiable
**Confidence:** Low
**Verification mode:** static
**Scope:** As in the winning replicate's report; see the replicate claim numbers.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=— · r2=Unverifiable (claim 18b) · r3=— · single-replicate detection
**Replicate annotations:** r2: "needs the performance review's uncommitted counterfactual filter"

---

## Escalations

- `scripts/override-log-prefilter.py:28` (r1, r3 Goal-Alignment) → orchestrator: whether a driver's xfuncname narrowing the ident rule with exit 0 breaks H2 or is S1-out-of-scope (the input is read; a rule narrows).

## Verdict stability

Clusters: 17 non-Verified listed above; all three replicates also agreed on the Verified claims they shared (about 39-41 each).
Agreed among reporting replicates: claims 5, 6, 7, 10, 11, 12, 15 (7 of 17). Disagreed: claim 1 (Verified/Incorrect/Verified), 3 (Incorrect/Unverifiable/Incorrect), 4 (Mostly accurate/Unverifiable/Incorrect); single-replicate detections: claims 2, 8, 9, 13, 14, 16, 17.
Agreement among clusters two or more replicates reported: 7 of 10.

## Goal-Alignment Note
- Success criterion (restated verbatim): A merged code-fact-check report for the final confirming pass, most-severe-wins over three replicates.
- Answered: yes — three substantive replicates merged.
- Out of scope: per-claim evidence is cited by replicate claim number, not copied.
- Escalate: the entry under Escalations.
