Commit: 8f66744b

# Code Fact-Check Report

**Repository:** claude-workflows (worktree `/workspace/.worktrees/wt-2026-12-15-fact-check-report-names`)
**Scope:** final confirming pass, full branch `git diff main...HEAD` on `fix/fact-check-report-names` plus the messages of cdecb6a6, 2e0e581a, 8f66744b
**Checked:** 2026-12-14
**Total claims checked:** 20
**Summary:** 13 verified, 4 mostly accurate, 0 stale, 3 incorrect, 0 unverifiable
**Commit:** 8f66744b
**Replication:** k=3

Merged most-severe-wins from the replicates `code-fact-check-report-2026-12-14-fix-fact-check-report-names-r1.md` (29 claims), `-r2.md` (23 claims) and `-r3.md` (36 claims), all `Commit: 8f66744b`. Executed-check provenance is in each replicate's header (archive copies under the session scratchpad). This file replaces the loop's pass-1 k=1 report of the same name (in-place update within one review-fix loop).

---

## Claim 1: Commit cdecb6a6: "narrowed to this review's own replicates, so no review deletes or reads another's"

**Location:** commit cdecb6a6 message body
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the guard and rule 4 as they stood at cdecb6a6; does not bear on HEAD, where 2e0e581a names the three replicate files exactly.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Incorrect · r2=Incorrect · r3=Incorrect
**Replicate annotations:** r1+r2+r3: "unlike the message's other two wrong claims, this one has no Accepted-immutable row in docs/reviews/override-log.md" · r2: "the research doc's correction list leaves it out too"

At cdecb6a6 both the guard and rubric.md rule 4 used the open `<date>-<branch-slug>-r*.md` glob, which matches `fix-foo-retry` files when reviewing `fix-foo` (pass-1 rubric A1; r3 `mid.log`, `globdemo.log`).

**Evidence:** `skills/code-review/SKILL.md:501` at cdecb6a6 (`git show cdecb6a6:skills/code-review/SKILL.md`)

---

## Claim 2: Commit 2e0e581a Notes: "C2-C4 deferred to the dev cycle (research doc, For the dev cycle)"

**Location:** commit 2e0e581a message body
**Type:** Reference
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Scope:** Covers which pass-1 rows appear in the research doc's "For the dev cycle" section at 8f66744b.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Incorrect · r2=Verified (compound, whole message) · r3=Verified (compound, whole message)
**Replicate annotations:** r1: "C2 and C4 are there; C3 (branch slugs are not unique) is not"

**Evidence:** `docs/working/research-2026-12-15-fact-check-report-names.md` ("For the dev cycle" section)

---

## Claim 3: Commit cdecb6a6: "stales all 25 recorded code-fact-check eval reports" and "(Output Locations states the names once)"

**Location:** commit cdecb6a6 message body
**Type:** Reference
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the two message claims; both already carry Accepted-immutable rows (override-log rows 2026-12-14, `fix/fact-check-report-names`), which r1 and r3 verified as accurate.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Verified (the override-log rows) · r2=Incorrect · r3=Verified (the override-log rows)
**Replicate annotations:** r1+r2+r3: "already recorded as Accepted-immutable; the research doc carries 20"

**Evidence:** `ls test/skills/code-fact-check/output/*.report.md | wc -l` → 20 (executed); `docs/reviews/override-log.md` (last two rows)

---

## Claim 4: SKILL.md Output Locations: "a review never renames, moves or deletes another review's reports"

**Location:** `skills/code-review/SKILL.md:1292`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Holds for distinct slugs; does not hold when one branch slug is another's plus `-r1`, `-r2` or `-r3` on the same date.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** r1+r2+r3: "`fix/foo-r1`'s merged report and `fix/foo`'s r1 replicate are both `code-fact-check-report-<date>-fix-foo-r1.md`; fix/foo's guard deletes it when the Commit: lines differ" · r1+r2: "same family as pass-1 C3 (slug non-uniqueness)" · r2: "ownfile's 'replicates never are' also fails if a brief stem ends in -rN"

**Evidence:** `skills/code-review/SKILL.md:501`; r3 `globdemo.log`

---

## Claim 5: Research doc: prior art used `code-fact-check-report-<date>-<unit>[-final][-rN].md`, the replicate suffix last

**Location:** `docs/working/research-2026-12-15-fact-check-report-names.md:28`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the file names under `docs/reviews/`.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate · r2=— · r3=Mostly accurate
**Replicate annotations:** r1: "not all carry a date (`...-review-fix-discipline-final-r2.md`)" · r3: "suffix last is the majority form (271 files); 24 files put `final-rN` before the date"

**Evidence:** `ls docs/reviews | rg '^code-fact-check-report-'`

---

## Claim 6: Research doc: "The branches behind Q-464, Q-466 and Q-468 still write the old fixed paths"

**Location:** `docs/working/research-2026-12-15-fact-check-report-names.md:150`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the three branches' review files.
**Legibility-target:** for-author
**Replicate verdicts:** r1=— · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** r2+r3: "Q-468's branch writes the fixed merged and submitted-claims names, but its replicates already use their own names"

**Evidence:** the three branches' `docs/reviews/` trees

---

## Claim 7: rubric.md rule 4 rationale: "the directory is git-tracked, so unfiltered globs read earlier runs' replicates"

**Location:** `skills/code-review/references/rubric.md:322`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** File selection (three exact names, Commit-filtered) is right; only the stated reason is dated.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate · r2=Verified · r3=Verified
**Replicate annotations:** r1: "the rule no longer uses a glob; the Commit: filter is still needed because an earlier pass of the same review leaves replicates under the same names"

**Evidence:** `skills/code-review/references/rubric.md` rule 4

---

## Claim 8: Stale-replicate guard names `-r1.md`, `-r2.md`, `-r3.md` exactly; the `fix-foo-retry` example; "Replicate files under any other name are not this pass's"

**Location:** `skills/code-review/SKILL.md:501`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the names, the example glob over-match and consistency with rubric.md's continuation rule and rule 4; does not establish freedom from the exact-name collision in Claim 4.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2+r3: "collision of Claim 4 recorded as a scope gap"

**Evidence:** `skills/code-review/references/rubric.md:16`, `skills/code-review/references/rubric.md:320`; r3 `globdemo.log`

---

## Claim 9: "the stage steps that write and read these files use the same names"

**Location:** `skills/code-review/SKILL.md:1289`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Every literal name in skills/code-review/ (k=1 paragraph, step 4, guard, merge, Stage 2.5 steps 3-4, tree, rubric.md rule 4).
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

**Evidence:** `skills/code-review/SKILL.md:451`, `skills/code-review/SKILL.md:495`, `skills/code-review/references/rubric.md:320` (`rg -n 'code-fact-check-' skills/code-review`, executed)

---

## Claim 10: Slug gloss, anchors, in-place rewrite within a loop and new files for a new date or branch

**Location:** `skills/code-review/SKILL.md:1285`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Agreement with rubric.md's naming and continuation rules; anchors resolve.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

**Evidence:** `skills/code-review/references/rubric.md` (Deliverable 2)

---

## Claim 11: The new bats test catches the old forms, passes at HEAD and fails on 7e6cf372's skill files

**Location:** `test/skills/code-review-factcheck-replication.bats:63`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** 19/19 at HEAD; tests 3 and 4 fail on 7e6cf372's skill files; also fails on cdecb6a6's open glob and on injected fixed names in workflows/. Does not catch other spellings.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "misses other fixed forms such as `code-fact-check-report-final.md`" · r3: "misses glob spellings `-r[0-9].md`, `-r?.md`"

**Evidence:** `test/skills/code-review-factcheck-replication.bats:63`; replicate logs

---

## Claim 12: Gate code reads none of these names (research doc, commit cdecb6a6)

**Location:** `docs/working/research-2026-12-15-fact-check-report-names.md:31`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** `scripts/build-loop.sh`, `scripts/lib/`, `scripts/d6.sh`, `scripts/dev-cycle.sh`; the descriptions of rubric-check.sh's regex, UNION_LOGS and ownfile.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "ownfile's 'replicates never are' fails if a brief stem ends in -rN" · r3: "medium confidence on where the floor is skipped for review-policy briefs"

**Evidence:** `scripts/lib/rubric-check.sh:289`, `scripts/build-loop.sh:1473`; `rg -n 'code-fact-check|fact-check-report|submitted-claims' scripts/build-loop.sh scripts/lib/ scripts/d6.sh scripts/dev-cycle.sh` → exit 1 (executed)

---

## Claim 13: 20 eval reports; the stamp hashes the whole skills/code-fact-check/ directory; one edit turns 69 cases red

**Location:** `docs/working/research-2026-12-15-fact-check-report-names.md:58`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Archive copies, 69/69 pass at HEAD and 69/69 fail after a one-line SKILL.md edit.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

**Evidence:** `test/skills/runner-contract.bash:223`; replicate logs

---

## Claim 14: Options table, Q-328 [3] gloss, H3, code-fact-check's "When run via an orchestrator" clause

**Location:** `docs/working/research-2026-12-15-fact-check-report-names.md:58`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** The cited sources say what the doc says.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

**Evidence:** `docs/working/questions-archive.md` (Q-328), `skills/code-fact-check/SKILL.md` (Output location)

---

## Claim 15: FP-064 and FP-083 descriptions

**Location:** `docs/working/research-2026-12-15-fact-check-report-names.md:107`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Matches `docs/failure-patterns.md` entries and FP-064's ref commit.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

**Evidence:** `docs/failure-patterns.md` (FP-064, FP-083)

---

## Claim 16: The research doc's map of old names and other files naming them

**Location:** `docs/working/research-2026-12-15-fact-check-report-names.md:28`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** The five fixed-path sites at 7e6cf372; format.bats :18, C6.2, cc-push and cc-isolated-functions comments; decision 001 line 51.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

**Evidence:** test run on 7e6cf372's skill files listing all 12 old-name lines (executed)

---

## Claim 17: Override-log Accepted-immutable rows for cdecb6a6

**Location:** `docs/reviews/override-log.md:1132`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** The rows' descriptions and cross-references; the diff only appends.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

**Evidence:** `git diff main...HEAD -- docs/reviews/override-log.md`

---

## Claim 18: Commit 2e0e581a's descriptions of A1-A5, C1, C5 and the test scope

**Location:** commit 2e0e581a message body
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** All but its Notes line (Claim 2).
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

**Evidence:** `git show 2e0e581a`

---

## Claim 19: Commit cdecb6a6's "69 failing cases", "fails on 7e6cf372", "gate code does not read these names"

**Location:** commit cdecb6a6 message body
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** These three claims only.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

**Evidence:** `test/skills/code-review-factcheck-replication.bats:63`; replicate logs

---

## Claim 20: Commit 8f66744b and the brief's status change; format.bats usage comment

**Location:** commit 8f66744b message; `test/skills/code-fact-check-format.bats:7`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** The status line changes open to done; REPORT_PATH pointed at the pass-1 merged report gives 25/25 ok (r2).
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

**Evidence:** `git show 8f66744b`

---

## Claims Requiring Attention

### Incorrect
- **Claim 1** (commit cdecb6a6): "no review deletes or reads another's" was false at that commit; needs an Accepted-immutable row.
- **Claim 2** (commit 2e0e581a Notes): C3 is not in the research doc's dev-cycle list.
- **Claim 3** (commit cdecb6a6): "25" and "states the names once"; already Accepted-immutable.

### Mostly Accurate
- **Claim 4** (`skills/code-review/SKILL.md` Output Locations): exact-name collision for a slug ending `-r1`..`-r3`.
- **Claim 5** (research doc): prior-art form not always dated; majority, not only, form.
- **Claim 6** (research doc): Q-468's branch already names its replicates.
- **Claim 7** (`references/rubric.md` rule 4): rationale still speaks of unfiltered globs.

## Escalations

- Claims 1 and 2: immutable commit messages; addressee orchestrator (override-log rows). Raised by r1, r2, r3.
- Claim 4: exact-name collision; addressee orchestrator / security-reviewer. Raised by r1, r2, r3.

## Verdict stability

20 clusters. All reporting replicates agreed on 17. Disagreed on 3: Claim 2 (r1=Incorrect · r2=Verified (compound) · r3=Verified (compound)), Claim 3 (r1=Verified (rows) · r2=Incorrect · r3=Verified (rows); the replicates checked different objects, the rows versus the message), Claim 7 (r1=Mostly accurate · r2=Verified · r3=Verified). Agreement rate 17/20 = 85%.

## Goal-Alignment Note
- Success criterion (restated verbatim): A merged code-fact-check report for the final confirming pass, saved to docs/reviews/code-fact-check-report-2026-12-14-fix-fact-check-report-names.md, structured per the code-fact-check skill.
- Answered: yes; three substantive replicates merged.
- Out of scope: skills/code-fact-check/SKILL.md (unchanged on purpose).
- Escalate: Claims 1, 2 and 4 to the orchestrator.
