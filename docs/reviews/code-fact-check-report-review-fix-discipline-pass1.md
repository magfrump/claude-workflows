Commit: 684c34b7

# Code Fact-Check Report

**Repository:** claude-workflows (worktree `/workspace/.worktrees/wt-2026-12-01-review-fix-discipline`, branch `feat/review-fix-discipline`)
**Scope:** full branch, `git diff main...HEAD` (main 1ef81488 .. HEAD 684c34b7): `docs/working/research-2026-12-01-review-fix-discipline.md`, `skills/code-review/SKILL.md`, `skills/code-review/references/rubric.md`, `test/skills/code-review-factcheck-replication.bats`, `test/skills/review-fix-discipline.bats`, `workflows/pr-prep.md`, `workflows/review-fix-loop.md`, and the commit message of 684c34b7
**Checked:** 2026-12-01 (executions stamped UTC 2026-12-02T01:47Z)
**Replication:** k=1 (loop pass, decision 031)
**Total claims checked:** 28
**Summary:** 21 verified, 6 mostly accurate, 0 stale, 1 incorrect, 0 unverifiable

Execution logs are kept outside the repo (the brief allows editing only this report), in
`/tmp/claude-1000/-workspace/61c151e4-d329-4ced-a198-d83ad2a94bfb/scratchpad/fc-rfd-pass1/`
(called `$LOGS` below). The hallucination-pattern log (`docs/reviews/hallucination-patterns.md`)
was read first. No claim matches a logged pattern, and no finding here is a fabricated symbol, so the log
gets no new entry.

---

## Claim 1: "`skills/code-review/SKILL.md` said the loop 'requires **2 consecutive clean passes**' (Stage 1), 'the first of 2-clean's two clean passes' (Step 1) and 'paired with the 2-consecutive-clean rule' (Important Reminders)."

**Location:** `docs/working/research-2026-12-01-review-fix-discipline.md:16`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the three removed SKILL.md phrases and their sections at 1ef81488. Does not establish that SKILL.md held no other clean-pass statement at 1ef81488 (Claim 12 covers what remains now).
**Legibility-target:** for-orchestrator-synthesis

The diff removes all three: `-including the first of 2-clean's two clean passes, takes the delta range.` (Step 1), `-(which requires **2 consecutive clean passes** before merge) runs **k=1**.` (Stage 1), and `-  user only asks for critic perspectives. k=1 per --loop-pass inside the review-fix loop (paired` / `-  with the 2-consecutive-clean rule)` (Important Reminders), from `git diff main...HEAD -- skills/code-review/SKILL.md`.

**Evidence:** `skills/code-review/SKILL.md:128-129`, `skills/code-review/SKILL.md:449-450`, `skills/code-review/SKILL.md:1299-1300`

---

## Claim 2: "The workflow's exit conditions never had that rule: condition 1 needs no red open and every amber fixed or acknowledged. Decision 031 C2 chose 2-clean; the workflow never adopted it."

**Location:** `docs/working/research-2026-12-01-review-fix-discipline.md:16`
**Type:** Reference / Staleness
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers exit condition 1's text, decision 031's choice of C2, and the absence of any 2-clean wording in the history of `workflows/review-fix-loop.md` and `workflows/pr-prep.md`. Does not establish whether other repos' installed copies ever carried it.

Condition 1 reads: `1. **Clean convergence.** No Must Fix items remain and every Must Address item is resolved or acknowledged with a discoverable TODO or a concrete revisit trigger` (`workflows/review-fix-loop.md:48`). Decision 031: `| **C2** | **on** | **1** | **2-clean** | **fix-drift** | k=1 savings fund a second attestation draw; **chosen** |` (`docs/decisions/031-review-loop-tier-and-factcheck-policy.md:99`). `git log -S'consecutive clean'` and `git log -G'2-clean|two clean'` over both workflow files return nothing (paraphrased — no quote available because the claim is about the absence of matches in history).

**Evidence:** `workflows/review-fix-loop.md:44-51`, `docs/decisions/031-review-loop-tier-and-factcheck-policy.md:99`, `docs/decisions/031-review-loop-tier-and-factcheck-policy.md:105-106`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 3: "`test/skills/code-review-factcheck-replication.bats` pinned the 2-clean wording in Stage 1, so it had to change with the skill."

**Location:** `docs/working/research-2026-12-01-review-fix-discipline.md:17`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the removed assertion. Does not establish that no other suite pinned the wording (a grep of `test/` for the removed phrases at HEAD finds none).
**Legibility-target:** for-orchestrator-synthesis

Removed lines: `-  stage1_flat | grep -qiE '2 consecutive clean passes|2-consecutive-clean' \` / `-    || fail "k=1 is not tied to the 2-consecutive-clean pairing"` (diff of `test/skills/code-review-factcheck-replication.bats`).

**Evidence:** `test/skills/code-review-factcheck-replication.bats:150-151`

---

## Claim 4: "The cap section said the counter is per loop and resets on a different branch, and said nothing of a re-dispatch on the same branch, which is how the every-pass unit restarted at 'Iteration 1 of 3'."

**Location:** `docs/working/research-2026-12-01-review-fix-discipline.md:18`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the pre-branch cap text and the cap research doc's account of the restart. Does not independently re-read the every-pass branch's records. The research agent's report is the only source.
**Legibility-target:** for-orchestrator-synthesis

Pre-existing text: `The cap is **per-loop, not per-session**. ... starting a fresh loop on a different PR or branch within the same session resets the count to zero.` (`workflows/review-fix-loop.md:28`). The cap research doc says: `After a merge of main, the second dispatch counted its new pass as "Iteration 1 of 3" of a new run.` (`docs/working/research-2026-12-01-review-loop-cap-research.md:151`).

**Evidence:** `workflows/review-fix-loop.md:28`, `docs/working/research-2026-12-01-review-loop-cap-research.md:149-153`

---

## Claim 5: "Failure-pattern grep: FP-197, FP-198, FP-199, FP-200, FP-201 (grep of `docs/failure-patterns.md` for `restat|narrow|first-fix|line number`; all five are a first fix that narrowed instead of removing the cause, the pattern this unit's fix discipline aims at)"

**Location:** `docs/working/research-2026-12-01-review-fix-discipline.md:22`
**Type:** Reference
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers what the stated grep returns and what the five entries' symptom fields say. Does not judge whether FP-197 to FP-201 relate to the unit (they do cite the board loop).
**Legibility-target:** for-author

Run from the worktree (UTC 2026-12-02T01:47Z): `grep -Ei 'restat|narrow|first-fix|line number' docs/failure-patterns.md`. It exits 0 with 18 matching lines. The FP IDs on them are `FP-030 FP-038 FP-051 FP-052 FP-055 FP-127 FP-130 FP-139 FP-140 FP-142 FP-149 FP-162 FP-174 FP-178 FP-185 FP-197 FP-198`. FP-199, FP-200 and FP-201 do not match at all, and 15 unrelated `fix:narrow-the-guard` entries do. Per entry: `FP-197: first-fix narrow`, `FP-198: first-fix`, `FP-199:` (none), `FP-200:` (none), `FP-201:` (none).

The "all five are a first fix that narrowed" description fits only FP-197 (`a-first-fix-that-only-narrowed-the-shape`) and arguably FP-198 (`the-first-fix-covered-only-lines-starting-with-the-header-marker`) (`docs/failure-patterns.md:339-340`). FP-199 is `a-path-a-repo-sets-held-a-line-break-and-printed-as-a-second-listing-line ... cause:delimiter-handling`, which describes no first fix. FP-200 is `the-first-guard-for-it-opened-a-fifo-and-hung`, a guard that hung, not a narrowing. FP-201 is `cause:exit-code-overloaded` (`docs/failure-patterns.md:341-343`). The cap research doc lists the same five IDs but cites a different grep, `review-fix-loop|review-cap|first-fix|the-fix-itself|fix-introduced|final-pass` (`docs/working/research-2026-12-01-review-loop-cap-research.md:181`). Precise version: cite the cap doc's grep, or say the IDs were carried from the cap research doc, and describe FP-199 to FP-201 as defects a re-review loop found rather than narrowed first fixes.

**Evidence:** `docs/failure-patterns.md:339-343`, `docs/working/research-2026-12-01-review-loop-cap-research.md:181-189`, `$LOGS` (command output reproduced inline above; re-runnable as stated)

---

## Claim 6: "A `Loop closed at` line starts a new loop for Step 1's review range and the short-circuit marker. The counter rule says that line does not reset the iteration counter, so the two do not read as contradicting."

**Location:** `docs/working/research-2026-12-01-review-fix-discipline.md:24`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers SKILL.md Step 1, short-circuit mechanic 6 and the new counter parenthetical. Does not establish that the per-loop paragraph above it is reconciled (see Claim 26).
**Legibility-target:** for-orchestrator-synthesis

Step 1: `If that file carries a Loop closed at <sha> line under its Commit: line, the previous loop has ended and this pass starts a new one: use full-branch scope, treat the file as having no short-circuit marker` (`skills/code-review/SKILL.md:119-122`). Mechanic 6: `unless that file is closed (Loop closed at), which starts a new loop per Step 1.` (`skills/code-review/SKILL.md:757`). Workflow: `(a Loop closed at line resets the review range, not this counter)` (`workflows/review-fix-loop.md:30`).

**Evidence:** `skills/code-review/SKILL.md:114-125`, `skills/code-review/SKILL.md:748-757`, `workflows/review-fix-loop.md:30`

---

## Claim 7: "Record-finding tier: placed in the rubric's Unified Severity Mapping next to decision 031's subject-scoped fact-check red, the analogous demotion."

**Location:** `docs/working/research-2026-12-01-review-fix-discipline.md:31`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the paragraph's placement. Does not establish that the two rules are consistent (Claims 19 and 21).
**Legibility-target:** for-orchestrator-synthesis

The new paragraph `**Findings about the loop's own records are 🟢.**` (`skills/code-review/references/rubric.md:434`) comes right after the `**Fact-check red is scoped by subject (decision 031).**` paragraph, which ends at `rubric.md:432`. Both sit under `### Unified Severity Mapping` (`rubric.md:375`) and before `### Mechanism visibility floor` (`rubric.md:456`).

**Evidence:** `skills/code-review/references/rubric.md:375`, `skills/code-review/references/rubric.md:415-440`, `skills/code-review/references/rubric.md:456`

---

## Claim 8: "Size: 30 added and 12 removed lines outside tests (rubric 8, workflow 12, skill 8, pr-prep 2 added)."

**Location:** `docs/working/research-2026-12-01-review-fix-discipline.md:35`
**Type:** Configuration
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the numstat arithmetic for the four non-test, non-`docs/` files. Does not establish the pr-prep 1a gate count, which counts tests too.
**Legibility-target:** for-author

`git diff --numstat main...HEAD` (worktree, exit 0) prints `8 9 skills/code-review/SKILL.md`, `8 0 skills/code-review/references/rubric.md`, `2 2 workflows/pr-prep.md`, `12 1 workflows/review-fix-loop.md`. That is 30 added and 12 removed, matching the breakdown. It also prints `50 0 docs/working/research-2026-12-01-review-fix-discipline.md`, so the figure leaves out `docs/` as well as tests. Precise version: "outside tests and `docs/`". The pr-prep step 1a count (`':(top,exclude)docs/'`, which counts tests) would be 138.

**Evidence:** `workflows/pr-prep.md:86-91`, numstat output reproduced inline above

---

## Claim 9: "`test/skills/review-fix-discipline.bats` (new, 5 cases) pins the fix-discipline section, the pr-prep link, the record-finding tier sentence, the counter carry and past-cap rule, and the skill's exit-rule link with no clean-pass count. Run against the four files at 1ef81488, all five cases fail; with a clean-pass count appended to the new skill, case 5 fails."

**Location:** `docs/working/research-2026-12-01-review-fix-discipline.md:39`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the five cases at HEAD, at 1ef81488's four files, and with one appended clean-pass sentence. Does not establish that every rewording of the pinned rules fails a case (phrase-level `grep -F` pins).
**Legibility-target:** for-orchestrator-synthesis

The probe ran in the temp tree `$LOGS/mut.ZDQj` (UTC 2026-12-02T01:47:24Z). It took the four files from `git show 1ef81488:<path>` plus the branch's bats file and ran `timeout 120 bats test/skills/review-fix-discipline.bats`: exit 1, with `not ok 1` to `not ok 5`. The four files were then replaced with 684c34b7's, with `The loop requires 2 consecutive clean passes.` appended to SKILL.md: exit 1, `ok 1` to `ok 4`, `not ok 5`. At HEAD, in the worktree, `timeout 300 bats test/skills/review-fix-discipline.bats` exits 0 with `ok 1` to `ok 5`.

**Evidence:** `test/skills/review-fix-discipline.bats:33-82`, `$LOGS/mut-base.txt`, `$LOGS/mut-cleancount.txt`, `$LOGS/bats-review-fix-discipline.txt`

---

## Claim 10: "`scripts/confine-tests.sh --probe` exit 3, first line: `confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run.` So the touched suites ran with `scripts/run-tests.sh` plus `scripts/hermeticity-lint --root .` (pass)."

**Location:** `docs/working/research-2026-12-01-review-fix-discipline.md:40`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the probe's exit and first line and the lint result in this sandbox at the time of the run. Does not establish the author's `run-tests.sh` run, which was not re-run. Both touched suites were run directly with bats (Claim 22).
**Legibility-target:** for-orchestrator-synthesis

The worktree ran `timeout 60 scripts/confine-tests.sh --probe` (UTC 2026-12-02T01:47:57Z): exit 3, first line `confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run.` Then `timeout 120 scripts/hermeticity-lint --root .`: exit 0, `hermeticity-lint: 159 test file(s) checked, no unstubbed network spawns.`

**Evidence:** `$LOGS/confine-probe.txt`, `$LOGS/hermeticity.txt`

---

## Claim 11: "Decision 031's fourth revisit trigger fired again (the fix-drift check misses what the next pass finds: ten of ten runs, per the cap research doc's finding 5)."

**Location:** `docs/working/research-2026-12-01-review-fix-discipline.md:48`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the attribution to the cap doc's finding 5. Does not re-verify the ten runs against the five loops' records.
**Legibility-target:** for-orchestrator-synthesis

The cap doc's finding 5 reads `**5. The fix-drift check did not catch what the next pass found.** ... Ten runs were followed by a review pass. Each time, that pass found F rows` and goes on: `That trigger has fired again on these loops.` (`docs/working/research-2026-12-01-review-loop-cap-research.md:135-143`).

**Evidence:** `docs/working/research-2026-12-01-review-loop-cap-research.md:135-143`

---

## Claim 12: "Decision 031 C2 paired k=1 with 2-clean ('2-clean is what makes k=1 safe'). The workflow never adopted 2-clean, and after this unit no instruction states it. Decision-log row 63's k=3 final pass is what now supplies a second, replicated draw."

**Location:** `docs/working/research-2026-12-01-review-fix-discipline.md:49`
**Type:** Reference / Staleness
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the 031 quote and the absence of any clean-pass-count statement in `workflows/`, `skills/`, `guides/`, `global-instructions/`, `AGENTS.md` and `CLAUDE.md`. Does not establish that the instructions now state one exit rule. SKILL.md still names a "0R+0A merge decision" for the terminal pass (`skills/code-review/SKILL.md:726-729`), and the rubric speaks of "the 0R+0A merge standard" (`rubric.md:420`), which is stricter than the workflow's exit condition 2 (ship with open ambers that carry author notes).
**Legibility-target:** for-orchestrator-synthesis

031: `**2-clean is what makes k=1 safe**` (`docs/decisions/031-review-loop-tier-and-factcheck-policy.md:143`). `rg -n -i '(2|two)[- ](consecutive[- ])?clean|clean[- ]pass(es)? (count|rule)|consecutive clean|clean counter|second clean' workflows skills guides global-instructions AGENTS.md CLAUDE.md` exits 1 with no matches (worktree, UTC 2026-12-02T01:47Z). Row 63: `k=3 on the final pass restores within-pass redundancy there` (`docs/decisions/log.md:86`).

**Evidence:** `docs/decisions/031-review-loop-tier-and-factcheck-policy.md:138-147`, `docs/decisions/log.md:86`, `skills/code-review/SKILL.md:726-729`, `skills/code-review/references/rubric.md:420`

---

## Claim 13: "Falsifier for the unit (from the cap research doc): the share of re-review red and amber rows in loop-written lines and records over the next five loops, against 78%; at or above 70% means the discipline did not take."

**Location:** `docs/working/research-2026-12-01-review-fix-discipline.md:50`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the attribution and the numbers. Does not assess the falsifier's design.
**Legibility-target:** for-orchestrator-synthesis

Cap doc: `counter-evidence = that share at or above 70% over those loops` (`research-2026-12-01-review-loop-cap-research.md:282-283`) and `If the F plus L share of re-review rows stays at or above 70% over the next five loops, the discipline did not take.` (`:308`). The 78% figure is at `:198` (`about 78% ... (F plus L, 76 of 97)`).

**Evidence:** `docs/working/research-2026-12-01-review-loop-cap-research.md:198`, `docs/working/research-2026-12-01-review-loop-cap-research.md:281-283`, `docs/working/research-2026-12-01-review-loop-cap-research.md:308`

---

## Claim 14: Stage 1's link `../../workflows/review-fix-loop.md#exit-conditions-iterations-13` resolves to "### Exit conditions (iterations 1–3)"

**Location:** `skills/code-review/SKILL.md:450`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the target heading's existence and its GitHub-style slug: lowercase, punctuation such as the en dash and parentheses dropped, spaces turned into hyphens. Does not establish rendering on hosts with a different slugger.
**Legibility-target:** for-orchestrator-synthesis

Target: `### Exit conditions (iterations 1–3)` (`workflows/review-fix-loop.md:44`). It is the only heading with that text, and case 5 of the new suite asserts it with `grep -qxF` (`test/skills/review-fix-discipline.bats:77-78`).

**Evidence:** `workflows/review-fix-loop.md:44`, `skills/code-review/SKILL.md:450`

---

## Claim 15: "Decision 031 argued that resampling across a loop's passes supplies the redundancy k=3 supplies within a pass (1−(1−p)ᴺ ≥ 1−(1−p)³ for N≥3 draws)."

**Location:** `skills/code-review/SKILL.md:454-456`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the attribution and the inequality. Does not establish that the argument still holds under the current exit rule.
**Legibility-target:** for-author

031 does argue this: `across N k=1 passes at 1−(1−p)ᴺ. **These are equal at N=3 and the loop favors k=1 for N≥3**`. But it is conditional: `— *provided the defect survives to be re-drawn*, i.e. provided we require more than one clean pass.` (`docs/decisions/031-review-loop-tier-and-factcheck-policy.md:129-132`). It also says `**2-clean is what makes k=1 safe**` (`:143`). The skill now cites the argument as the k=1 rationale and, in the same edit, removes the 2-clean condition it rested on. The attribution is accurate, but the sentence drops the qualifier that decides whether the argument applies. Precise version: add "provided more than one clean pass is required, which the workflow's exit rule does not require; the final pass's k=3 (log row 63) is the current mitigation". The branch's research doc flags this mismatch for the owner (`research-2026-12-01-review-fix-discipline.md:49`).

**Evidence:** `docs/decisions/031-review-loop-tier-and-factcheck-policy.md:127-147`, `skills/code-review/SKILL.md:448-461`

---

## Claim 16: "(decision log 63, Q-087 [2], amending decision 031's k=1 for that pass)"

**Location:** `skills/code-review/SKILL.md:461`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers row 63's text. Does not check Q-087 in the questions archive.
**Legibility-target:** for-orchestrator-synthesis

Row 63: `**A review-fix loop's final confirming pass runs the fact-check at k=3 (merged most-severe-wins), not decision 031's k=1.** ... Amends 031 C2, which priced both clean passes at k=1. | User answer to Q-087 ([2])` (`docs/decisions/log.md:86`).

**Evidence:** `docs/decisions/log.md:86`

---

## Claim 17: Mechanic 6, "the pass that creates it copies any marker line, and the [`Fact-check runs:` line](references/rubric.md#deliverable-2-code-review-rubric), from the previous dated file, so the marker carries forward, unless that file is closed"

**Location:** `skills/code-review/SKILL.md:755-757`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with the rubric's Fact-check runs paragraph and the anchor. Does not establish that `scripts/build-loop.sh` checks the copy (the rubric says nothing checks the count).
**Legibility-target:** for-orchestrator-synthesis

Rubric: `a new dated file within the loop copies the line with the Commit: stamp, whether or not it opens with the Carried forward table. The line counts one loop, as the marker lines mark one: a pass that starts a new loop, as SKILL.md's Step 1 decides it, writes the line afresh` (`skills/code-review/references/rubric.md:39-43`). This paragraph sits under `## Deliverable 2: Code Review Rubric` (`rubric.md:7`), so the anchor resolves. The closed-file exception agrees with "writes the line afresh".

**Evidence:** `skills/code-review/references/rubric.md:7`, `skills/code-review/references/rubric.md:30-53`, `skills/code-review/SKILL.md:748-757`

---

## Claim 18: Rubric record-finding tier ("A finding whose only subject is the review-fix loop's own records ... is tiered 🟢 Consider, whatever its mapped tier, unless it misstates a verdict or a fact a reader acts on") is consistent with the rest of the rubric

**Location:** `skills/code-review/references/rubric.md:434-440`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers no contradiction with the Unified Severity Mapping, decision 031's subject-scoped red, the immutable-history exception, the Mechanism visibility floor and the Escalation Rule. Does not establish how it composes with escalation: whether a demoted record finding with convergence plus a fact-check Incorrect is lifted back from 🟢 to 🟡 is left unstated. Also does not establish which comes first, the demotion or an Accepted-immutable classification of an already-merged commit message.
**Legibility-target:** for-orchestrator-synthesis

The mapping sends a comment/doc-only high Incorrect to 🟡 (`rubric.md:381`). 031's paragraph says a claim whose only consequence is that a reader is misinformed maps to 🟡 (`rubric.md:415-421`). The new rule demotes further only when no reader action changes, and keeps `a wrong tier, Status cell, count or claim about what the code or a fix does` at its mapped tier (`rubric.md:437-438`), which matches 031's keep-red carve-out for claims a change would bind to. The immutable exception covers `an *already-merged commit message* (or any artifact no new commit can edit)` (`rubric.md:422-424`), and the new rule's record set does not name commit messages, so the two do not overlap. The visibility floor's minimum is `a 🟢 Consider row carrying the mechanism intact` (`rubric.md:461-462`), so demoting to 🟢 drops nothing below visibility. The Escalation Rule (`rubric.md:475-512`) does not mention demotions (paraphrased — no quote available because the claim is about the absence of text across that section).

**Evidence:** `skills/code-review/references/rubric.md:375-440`, `skills/code-review/references/rubric.md:456-512`

---

## Claim 19: The tier's cited evidence, `docs/working/research-2026-12-01-review-loop-cap-research.md`, exists and supports it

**Location:** `skills/code-review/references/rubric.md:439-440`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the path's existence on the branch and the support for demoting record rows. Does not establish that the cap doc supports the exact carve-out wording (see Claim 20).
**Legibility-target:** for-orchestrator-synthesis

The file exists. Finding 4 says the record rows `were real errors. None of them says the code does something it does not.` (`research-2026-12-01-review-loop-cap-research.md:132`). Candidate 2 is `a finding about the loop's own rubric, research doc, override rows or a commit message is green unless it misstates a finding's status or what a fix did` (`:225`), kept "narrowed" (`:240`).

**Evidence:** `docs/working/research-2026-12-01-review-loop-cap-research.md:130-133`, `docs/working/research-2026-12-01-review-loop-cap-research.md:225`, `docs/working/research-2026-12-01-review-loop-cap-research.md:335`

---

## Claim 20: The rubric's "loop's own records (its rubric, research doc or override-log rows)" names the same records the evidence and the workflow's fix discipline mean

**Location:** `skills/code-review/references/rubric.md:434-436`
**Type:** Architectural
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the record set as defined in three places. Does not establish whether leaving out commit messages was intended. The branch's research doc does not say.
**Legibility-target:** for-author

Rubric: `review-fix loop's own records (its rubric, research doc or override-log rows)`. The workflow's new section defines a record more widely: `cites code in a record (rubric, research doc, override-log row, commit message)` (`workflows/review-fix-loop.md:105`). The evidence's L class is `the loop's own records (rubric, research doc, override-log rows) or commit messages` (`research-2026-12-01-review-loop-cap-research.md:62`), and its recommendation includes `or a commit message` (`:335`). Several of the cited L examples are commit-message rows (`counts in a fix commit's message (board A35, A45; egress A13)`, `:131`). So a finding about an unmerged fix commit's message keeps its mapped tier under the rubric, while the workflow calls that message a record. Precise version: add commit messages to the rubric's list, or say they are deliberately left out (merged ones already go to Accepted-immutable).

**Evidence:** `skills/code-review/references/rubric.md:434-436`, `workflows/review-fix-loop.md:105`, `docs/working/research-2026-12-01-review-loop-cap-research.md:62`, `docs/working/research-2026-12-01-review-loop-cap-research.md:131`, `docs/working/research-2026-12-01-review-loop-cap-research.md:335`

---

## Claim 21: Comment, "Decision 031 (config C2) overrules the blanket k=3 mandate: k=1 per pass inside the review-fix loop. Decision log 63 narrows that k=1 to --loop-pass passes (asserted below). The loop's exit rule is the workflow's, linked, not restated (test/skills/review-fix-discipline.bats pins that)."

**Location:** `test/skills/code-review-factcheck-replication.bats:143-146`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the comment against the assertions in the same @test and the cross-reference to the new suite's case 5. Does not establish that "not restated" is pinned here (it is pinned in the other suite, as the comment says).
**Legibility-target:** for-orchestrator-synthesis

The assertions below the comment check `'k=3 protocol below applies to every run without .--loop-pass.'` and `'standalone single-pass reviews and a loop.s final confirming pass'` (row 63 narrowing, `:156-159`), and the link `grep -qF 'workflows/review-fix-loop.md#exit-conditions-iterations-13'` (`:151`). The no-restatement check is in `review-fix-discipline.bats:79-81`. `timeout 300 bats test/skills/code-review-factcheck-replication.bats` (worktree, UTC 2026-12-02T01:47Z): exit 0, 18 of 18 `ok`.

**Evidence:** `test/skills/code-review-factcheck-replication.bats:142-163`, `test/skills/review-fix-discipline.bats:72-82`, `$LOGS/bats-factcheck-replication.txt`

---

## Claim 22: Header and helper comments ("Pins the review-fix loop's fix discipline, the rubric's record-finding tier and the single exit rule"; "File content with hard wraps collapsed; a missing file fails the read."; "One '## ' section of a file, from its heading to the next '## ' heading."; "The heading the link targets must still exist.")

**Location:** `test/skills/review-fix-discipline.bats:3-5`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each comment against the code under it. Does not establish that "single exit rule" is fully pinned: the suite checks the link and the absence of a clean-pass count, not the absence of other exit wording such as "0R+0A".
**Legibility-target:** for-orchestrator-synthesis

`flat()`: `[ -f "$1" ] || { echo "missing: $1" >&2; return 1; }` then `tr '\n' ' ' | tr -s ' '` (`:20-23`). `section()`: `awk -v h="$2" '$0 == h { on = 1; print; next } on && /^## / { exit } on'` (`:27-30`). A `### ` line does not match `/^## /`, so subsections stay inside the extracted section. Heading check: `grep -qxF '### Exit conditions (iterations 1–3)' "$LOOP"` (`:77-78`). The suite passes at HEAD (Claim 9).

**Evidence:** `test/skills/review-fix-discipline.bats:1-31`, `test/skills/review-fix-discipline.bats:72-82`, `$LOGS/bats-review-fix-discipline.txt`

---

## Claim 23: pr-prep links `../skills/code-review/SKILL.md#step-1-determine-scope` (3a) and `review-fix-loop.md#fix-discipline` (3b) resolve

**Location:** `workflows/pr-prep.md:181`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the heading slugs. Does not establish rendering on non-GitHub hosts.
**Legibility-target:** for-orchestrator-synthesis

Targets: `### Step 1: Determine scope` (`skills/code-review/SKILL.md:95`, slug `step-1-determine-scope`) and `## Fix discipline` (`workflows/review-fix-loop.md:99`, slug `fix-discipline`). The 3b link is at `workflows/pr-prep.md:203`.

**Evidence:** `skills/code-review/SKILL.md:95`, `workflows/review-fix-loop.md:99`, `workflows/pr-prep.md:181`, `workflows/pr-prep.md:203`

---

## Claim 24: "(a `Loop closed at` line resets the review range, not this counter)", and "A re-dispatched loop, a new session or a pass after merging the default branch continues the branch's count and never starts again at 1"

**Location:** `workflows/review-fix-loop.md:30`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with SKILL.md Step 1 and mechanic 6 (which govern range and marker only, never the iteration counter) and with the escalate path's `Iteration 4 of N`. Does not establish the consequence for a branch closed at iteration 3 that later gets new commits: under this rule it is past the cap and must write the cap decision first. That is stated nowhere else, and the skill calls the next pass "a new loop".
**Legibility-target:** for-orchestrator-synthesis

SKILL.md Step 1 uses `Loop closed at` only to pick full-branch scope and drop marker lines (`skills/code-review/SKILL.md:119-123`). Mechanic 6 uses it for the marker (`:752`, `:757`). Neither mentions iterations (paraphrased — no quote available because the claim is about the absence of counter text in those passages). The escalate path keeps counting: `a new Iteration 4 of N header must reflect the revised bound` (`workflows/review-fix-loop.md:83`).

**Evidence:** `skills/code-review/SKILL.md:114-125`, `skills/code-review/SKILL.md:748-757`, `workflows/review-fix-loop.md:30`, `workflows/review-fix-loop.md:83`

---

## Claim 25: "Only a split's new branch starts a fresh counter."

**Location:** `workflows/review-fix-loop.md:30`
**Type:** Invariant
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with the three split rules and with the per-loop paragraph directly above. Does not establish behaviour for branches unrelated to this one.
**Legibility-target:** for-author

It agrees with every split rule. Early split trigger: `It moves to its own branch and loop with a fresh counter, and the rest continues toward exit on this loop's counter` (`:55`). Size re-check: `the unit that stays on this branch keeps this loop's iteration counter, so a split never resets the cap` (`:63`). Cap gate `split`: `open per-piece branches, and start a new loop (with a fresh counter) on each piece` (`:86`).

The paragraph directly above is not reconciled with it: `Each review-fix loop carries its own counter; starting a fresh loop on a different PR or branch within the same session resets the count to zero. The counter belongs to the loop instance, not to the conversation.` (`:28`). Read literally, "Only a split's new branch" contradicts the reset for an unrelated different branch. And "belongs to the loop instance" contradicts the new per-branch count whenever a new loop starts on the same branch, which the superseding-loop paragraph (`:32`) and SKILL.md Step 1 (`a new one`) both say happens. Precise version: line 28 should say the counter belongs to the branch, or the new sentence should read "On this branch, only a split's new branch starts a fresh counter."

**Evidence:** `workflows/review-fix-loop.md:28-32`, `workflows/review-fix-loop.md:55`, `workflows/review-fix-loop.md:63`, `workflows/review-fix-loop.md:86`

---

## Claim 26: "In five loops, 76 of 97 red and amber rows a re-review pass raised were in the loop's own fixes and records, and each loop had a fix chain that narrowed a finding instead of removing its cause"

**Location:** `workflows/review-fix-loop.md:101`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with the cap research doc (56 F + 20 L = 76 of 97; a chain in all five loops). Does not re-derive the counts from the five rubrics. The cap doc's own fact-check verified them (`:313`). One loop's chain ended in a cause-removing fix (questions R6), and the "narrowed" wording follows the cap doc's own summary.
**Legibility-target:** for-orchestrator-synthesis

Cap doc: `56 (58%) are F ... 20 (21%) are L` (`research-2026-12-01-review-loop-cap-research.md:105-106`); `P1: about 78% ... (F plus L, 76 of 97)` (`:198`); `In all five loops one finding came back after two or more fixes` and `Each of these fixes had restated or narrowed something without removing the cause.` (`:19-25`). The L class includes commit messages (`:62`), and the new section's own record list does too (`review-fix-loop.md:105`).

**Evidence:** `docs/working/research-2026-12-01-review-loop-cap-research.md:13-25`, `docs/working/research-2026-12-01-review-loop-cap-research.md:103-128`, `docs/working/research-2026-12-01-review-loop-cap-research.md:198`

---

## Claim 27: Commit message body: "test/skills/review-fix-discipline.bats pins all of the above."

**Location:** commit 684c34b7 message (bare locator, no in-file line)
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers which of the message's listed changes the new suite asserts. Does not establish whether other suites pin the riders (a `rg` of `test/` for `SKILL.md#step-1-determine-scope` and for the mechanic-6 `Fact-check runs:` link returns nothing).
**Legibility-target:** for-author

The suite's five cases cover the fix-discipline section, the 3b link, the tier sentence, the counter carry and past-cap rule, and the skill's link with no clean-pass count (`test/skills/review-fix-discipline.bats:33-82`). Two items in "the above" are not pinned: the pr-prep 3a link to the skill's Step 1 (rider C38) and the SKILL.md Fact-check runs clause (rider C1). The "Only a split's new branch" and `Loop closed at` clauses are not pinned either (paraphrased — no quote available because the claim is about the absence of assertions). The brief asked only for the core items to be pinned (brief item 5). Precise version: "pins all of the above except the two riders."

**Evidence:** `test/skills/review-fix-discipline.bats:33-82`, `git show 1ef81488:docs/working/briefs/2026-12-01-review-fix-discipline.md` (items 5-7)

---

## Claim 28: Commit message's other claims: the four per-file bullets (fix discipline content; counter carries and past-cap writes the decision first; 3b link; 3a link "(rider C38)"; rubric tier wording; SKILL links the exit conditions and "no longer states a clean-pass count"; Fact-check runs clause "(rider C1)"), and Notes: "decision 031 C2's 2-clean pairing is no longer stated in any instruction; flagged for the owner in the research doc's 'For the dev cycle' section (docs/decisions/ not edited)"

**Location:** commit 684c34b7 message (bare locator)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers each bullet against the diff, the rider labels against the brief, the grep result, and the numstat file list (no `docs/decisions/` path). Does not cover the "pins all of the above" sentence (Claim 27) or the exit-rule residue named in Claim 12.
**Legibility-target:** for-orchestrator-synthesis

Every bullet matches a hunk in `git diff main...HEAD` (Claims 1, 17, 23, 24 and 26 quote them). The brief labels the riders `Rider (signal: the code-review-every-pass loop's marker, rubric row C1)` (Fact-check runs line) and `rubric row C38` (pr-prep 3a link) (brief items 6-7). The numstat lists seven paths and none under `docs/decisions/`. The research doc's "For the dev cycle" section carries the flag (`research-2026-12-01-review-fix-discipline.md:49`). The clean-count grep is in Claim 12.

**Evidence:** `docs/working/research-2026-12-01-review-fix-discipline.md:46-50`, `git show 1ef81488:docs/working/briefs/2026-12-01-review-fix-discipline.md` (items 6-7), numstat output (Claim 8)

---

## Claims Requiring Attention

### Incorrect
- **Claim 5** (`docs/working/research-2026-12-01-review-fix-discipline.md:22`): the stated grep returns FP-030 to FP-198 (17 IDs, 15 of them unrelated `narrow-the-guard` entries) and misses FP-199, FP-200 and FP-201. Only FP-197 and FP-198 describe a first fix that narrowed. Fix: cite the cap doc's grep, or say the IDs were carried over, and describe the five correctly.

### Stale
- none

### Mostly Accurate
- **Claim 8** (`research-2026-12-01-review-fix-discipline.md:35`): "outside tests" also leaves out `docs/` (the doc's own 50 lines). Say "outside tests and docs/".
- **Claim 15** (`skills/code-review/SKILL.md:454-456`): 031's resampling argument was conditional on requiring more than one clean pass, the condition this branch removes. Add the proviso and the current mitigation (log row 63's k=3 final pass).
- **Claim 20** (`skills/code-review/references/rubric.md:434-436`): the rubric's record list leaves out commit messages, which the workflow's fix discipline and the evidence's L class include.
- **Claim 25** (`workflows/review-fix-loop.md:30`): "Only a split's new branch starts a fresh counter" agrees with the split rules, but the per-loop paragraph at line 28 ("belongs to the loop instance"; a different branch resets) is not reconciled with it.
- **Claim 27** (commit message): "pins all of the above" overstates. The two riders (C1, C38) are not pinned.

### Unverifiable
- none

## Goal-Alignment Note

**Goal-Alignment Note:** The branch largely meets its stated goal. The fix-discipline section, the record-finding tier and the counter-carry and past-cap rules are in place and pinned, and no instruction file now states a clean-pass count. Two gaps against "one exit rule": (a) SKILL.md short-circuit mechanic 5 still names a "0R+0A merge decision" for the terminal pass, and the rubric speaks of "the 0R+0A merge standard". Both are stricter than the workflow's exit condition 2, which ships with open ambers that carry author notes. This predates the branch but is still a second exit statement, and the new pin's regex does not see it. (b) `workflows/review-fix-loop.md:28` still says the counter belongs to the loop instance, while the new line 30 makes it per branch. Separately, the k=1 rationale now cites decision 031's resampling argument without the "more than one clean pass" condition the argument depended on.
