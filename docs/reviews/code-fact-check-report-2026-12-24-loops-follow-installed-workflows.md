# Code Fact-Check Report

**Repository:** claude-workflows
**Scope:** `git diff main...HEAD` (full branch, confirming pass 3)
**Checked:** 2026-12-24
**Total claims checked:** 10
**Summary:** 7 verified, 1 mostly accurate, 0 stale, 1 incorrect, 1 unverifiable
**Commit:** 331b7dc9
**Replication:** k=3

Merged from the three replicate reports beside this file, most severe verdict first. Verified claims are grouped; each replicate lists them one by one.

## Claim 1: "Size: 71 code lines against main"

**Location:** `commit 5f6bf457 message`
**Type:** Configuration
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the count by pr-prep step 1a's command; both numbers are far below the 400-line gate.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Verified (compound) · r2=Incorrect · r3=Incorrect
**Replicate annotations:** r1: "the first commit's own "71" is wrong and the second commit's message corrects it"

The command gives 73. Commit 9bc367ce's message says so, and the branch only adds commits.

**Evidence:** `workflows/pr-prep.md:91`

## Claim 2: "at the commit it was dispatched from"

**Location:** `commit 9bc367ce message`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers which commit is named in each mode; the behaviour is right in both.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate · r2=Verified · r3=Verified
**Replicate annotations:** r3: "On `--prompt` it is main's commit at that re-dispatch"

Loose for a re-dispatch, where the prompt calls the branch tip "the commit you were dispatched at". The prompt and the research doc are precise.

**Evidence:** `scripts/build-loop.sh:2258-2260`

## Claim 3: What pass 2 raised, and one run for each eval report

**Location:** `commit 9bc367ce and 331b7dc9 messages`
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** High
**Verification mode:** static
**Scope:** Covers only that the report files exist; the replicates were told not to read them.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Unverifiable · r2=Unverifiable · r3=Unverifiable
**Replicate annotations:** none

The orchestrator checked it: the rubric's pass 2 rows match, and the generator's log shows one run for each of the five fixtures.

**Evidence:** `docs/reviews/code-review-rubric-2026-12-24-loops-follow-installed-workflows.md`

## Claim 4: The new prompt line, its fallback command and the ready line

**Location:** `scripts/build-loop.sh:2480, :2492`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the hash, the command and agreement with nearby lines on `--start` and `--prompt`; does not establish that a loop obeys it.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1+r2+r3: "[the stop bullet] does not list this one" · r1+r2+r3: "`:2482` sends a missing code-review skill to the rule that can end at the checkout"

`git show <sha>:workflows/NAME.md` works in the loop's worktree, and the hash is main's full one.

**Evidence:** `scripts/build-loop.sh:2254-2297`, `scripts/lib/dev-cycle-read.sh:575-598`

## Claim 5: The pinned tests fail on main's text and pass on the branch's

**Location:** `test/scripts/build-loop-dispatch.bats:123-156, test/skills/workflow-routers.bats:118-123, test/skills/review-fix-discipline.bats:164-167`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the four changed or new cases; they pin text, not loop behaviour.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "the test does not refuse a second, unqualified offer elsewhere in a router"

All three replicates ran them on both texts.

**Evidence:** `test/scripts/build-loop-dispatch.bats:134-156`

## Claim 6: The path test's comment

**Location:** `test/scripts/build-loop-dispatch.bats:150-151`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every case the comment names; does not establish that its list of blind spots is complete.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1+r2: "`workflows//a.md` also passes unseen"

r3 put each form into a copy of the prompt and ran the test.

**Evidence:** `test/scripts/build-loop-dispatch.bats:150-155`

## Claim 7: The nine routers' sentence and rubric.md's new sentence agree with the prompt

**Location:** `skills/pr-prep/SKILL.md:19-21 (and eight more), skills/code-review/references/rubric.md:67`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers presence and agreement; does not establish an order between the `Workflow file:` and `Fix-commit drift check:` lines.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1+r3: "does not establish that a loop's subagent ... knows it is in a build loop"

A `Workflow file:` line changes nothing `rubric_parse` prints.

**Evidence:** `skills/code-review/references/rubric.md:61-67`

## Claim 8: The research doc: counts, choices, invariants, failure modes, what the check script sees

**Location:** `docs/working/research-2026-12-24-loops-follow-installed-workflows.md`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the doc as a whole; the counts hold for the run's rolling window; does not establish a complete list of the script's misses.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1+r2+r3: "the script also prints `branch-strategy.md` 1 and `parallel-worktrees.md` 2" · r2: "`sed -n '1,5p;9p' workflows/x.md` ... is also missed" · r3: "`cd ~/.claude/workflows && cat pr-prep.md`" is seen by neither column

All eight counts reproduce, and no guide is made wrong.

**Evidence:** `docs/working/research-2026-12-24-loops-follow-installed-workflows.md:17-134`

## Claim 9: FP-226 and the six override-log rows

**Location:** `docs/failure-patterns.md:369, docs/reviews/override-log.md:1255-1260`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers form, number, draft text and what the rows say about code; the rows' rubric IDs were checked by the orchestrator.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1+r2+r3: "the entry carries the draft's 2026-12-23"

FP-226 is the next free number on main and on every local branch.

**Evidence:** `docs/failure-patterns.md:369`

## Claim 10: The rest of the three commit messages, sizes 73, 83 and 83 included

**Location:** `commits 5f6bf457, 9bc367ce, 331b7dc9`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers what each message says changed, and the refused drift check's size.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "the commit also adds the sixth row (C18)"

The five eval stamps are fresh.

**Evidence:** `scripts/lite-review.py:297-309`, `test/skills/runner-contract.bash:231-285`

## Escalations

- The two fallback rules for a missing code-review skill (r1, r2, r3; to the critics): read by security-reviewer and api-consistency-reviewer, and deferred (rubric C18).

## Verdict stability

- Clusters: 10. All replicates agreed on 8; they differed on claims 1 and 2, both about wording in commit messages. Agreement: 8 of 10.

## Goal-Alignment Note
- Success criterion: every claim with a verdict, confidence, evidence with path:line, and a Legibility-target.
- Answered: yes.
- Out of scope: the generated eval prose, and whether loops obey the text.
- Escalate: see Escalations.
