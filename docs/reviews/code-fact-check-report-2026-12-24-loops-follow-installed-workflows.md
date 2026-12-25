# Code Fact-Check Report

**Repository:** claude-workflows
**Scope:** `git diff main...HEAD` (full branch, confirming pass)
**Checked:** 2026-12-24
**Total claims checked:** 11
**Summary:** 5 verified, 4 mostly accurate, 1 stale, 1 incorrect, 0 unverifiable
**Commit:** 9bc367ce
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
**Replicate verdicts:** r1=Incorrect · r2=Mostly accurate · r3=Incorrect
**Replicate annotations:** r1: "a candidate for an `Accepted-immutable` row"

The command gives 73. Commit 9bc367ce's message already says so, and the branch only adds commits.

**Evidence:** `workflows/pr-prep.md:91`

## Claim 2: Nine router skills "each say to read" the old wording

**Location:** `docs/working/research-2026-12-24-loops-follow-installed-workflows.md:11`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the quoted wording at HEAD; the count of nine and "`review-fix-loop` has no router" are right.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Stale
**Replicate annotations:** none

True on main; the branch changes the sentence. "Said" fixes it.

**Evidence:** `skills/divergent-design/SKILL.md:42-43`

## Claim 3: a `Workflow file:` line "explains a fallback", and "it worked" if every other loop read only installed files

**Location:** `docs/working/research-2026-12-24-loops-follow-installed-workflows.md:131-132`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers which reads the check script can see; does not question the criterion itself.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** r2: "`cd ~/.claude && cat workflows/pr-prep.md` ... `kind()` labels "checkout"" · r3: "`rg -n . workflows/NAME.md` in a worktree was not counted either"

The script counts the Read tool and `cat`, `sed -n`, `head`, `tail` and `awk`. It never lists the `git show` fallback the prompt orders, so the line has nothing to explain, and a clean result is not proof.

**Evidence:** `docs/working/research-2026-12-24-loops-follow-installed-workflows.md:82-132`, `scripts/build-loop.sh:2480`

## Claim 4: the fallback copy is "at the commit it was dispatched from"

**Location:** `docs/working/research-2026-12-24-loops-follow-installed-workflows.md:50 and commit 9bc367ce`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers which commit is named; the prompt itself prints the right hash in both modes.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Verified · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** r1: "holds only as "the default branch's commit at dispatch""

On a re-dispatch the prompt calls the branch tip "the commit you were dispatched at". The fallback is the default branch's commit at that time.

**Evidence:** `scripts/build-loop.sh:2259-2260`, `scripts/build-loop.sh:2490`

## Claim 5: `test/skills/workflow-routers.bats` "holds the nine equal"

**Location:** `docs/reviews/override-log.md:1259`
**Type:** Invariant
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers what the router test asserts; does not establish that a drift in the unpinned words would matter.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Verified · r2=Mostly accurate · r3=Verified
**Replicate annotations:** r1+r3: "divergent-design's lead-in differs"

It holds the key phrases equal in all nine; the lead-in of the divergent-design router differs.

**Evidence:** `test/skills/workflow-routers.bats:104-130`

## Claim 6: FP-226's date, 2026-12-23

**Location:** `docs/failure-patterns.md:369`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the date against the file's schema; the number, form and text are right.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Mostly accurate
**Replicate annotations:** r1+r2: "its date, 2026-12-23, is the draft's"

The schema asks for the recording date; this is the draft's. The brief orders the entry as drafted, and the override log says so.

**Evidence:** `docs/failure-patterns.md:369`

## Claim 7: The new prompt line, its fallback command and the ready line

**Location:** `scripts/build-loop.sh:2480, :2492`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the hash, the command and agreement with nearby lines in both modes; does not establish that a loop obeys it.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2+r3: "for a missing code-review skill, `:2482` still sends the loop to the "No installed copy" rule, which can end at the checkout" · r1+r2+r3: "[the stop bullet's] list of stop conditions does not name this case"

`git show <sha>:workflows/NAME.md` works in the loop's worktree, the hash is main's full one on `--start` and `--prompt`, and all relative links resolve at that commit.

**Evidence:** `scripts/build-loop.sh:2254-2297`, `scripts/build-loop.sh:2480`

## Claim 8: The pinned tests fail on main's text and pass on the branch's

**Location:** `test/scripts/build-loop-dispatch.bats:123-156, test/skills/workflow-routers.bats:118-123, test/skills/review-fix-discipline.bats:164-167`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the four changed or new cases; they pin text, not loop behaviour.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

All three replicates ran them on both texts.

**Evidence:** `test/scripts/build-loop-dispatch.bats:134-156`

## Claim 9: The path test "catches a bare, ./ or worktree path; not ..."

**Location:** `test/scripts/build-loop-dispatch.bats:150-151`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every case the comment names; does not establish that its list of blind spots is complete.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r3: "One more passes that the comment does not name: `workflows//x.md`"

Probed on 10 to 14 sample paths each.

**Evidence:** `test/scripts/build-loop-dispatch.bats:150-155`

## Claim 10: The nine routers' sentence and rubric.md's new sentence agree with the prompt

**Location:** `skills/pr-prep/SKILL.md:19-21 (and eight more), skills/code-review/references/rubric.md:67`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers presence and agreement; does not establish an order between the `Workflow file:` and `Fix-commit drift check:` lines, which neither text gives.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

A `Workflow file:` line changes nothing `rubric_parse` prints.

**Evidence:** `skills/code-review/references/rubric.md:61-67`

## Claim 11: The count table, and that no guide is made wrong

**Location:** `docs/working/research-2026-12-24-loops-follow-installed-workflows.md:17-26, :62`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the script's output on 2026-12-25 over a rolling window; does not establish which copy a loop followed.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

All eight numbers reproduce. The script also prints `parallel-worktrees.md` 2 and `branch-strategy.md` 1, which the table leaves out.

**Evidence:** `docs/working/research-2026-12-24-loops-follow-installed-workflows.md:19-26`

## Escalations

- `scripts/build-loop.sh:2480` and `:2482` (r2, r3; to the critics): two missing-file rules can apply to a skill file. Read by api-consistency-reviewer (its finding 1) and security-reviewer.
- `docs/working/research-2026-12-24-loops-follow-installed-workflows.md:60` (r3; to the orchestrator): whether the architecture-review trigger of research-plan-implement, two or more modules, is met is not defined for this repo. No code module changes here.
- `docs/reviews/override-log.md:1255-1259` (r1; to the orchestrator): check the rows' finding and rubric IDs. Checked against the pass-1 rubric: C8 and C10 to C13 match.

## Verdict stability

- Clusters: 11. All replicates agreed on 6; they differed on 5 (claims 1, 2, 4, 5 and 6). Agreement: 6 of 11.
- The differences are about how strictly to read wording, not about facts.

## Goal-Alignment Note
- Success criterion: every claim with a verdict, confidence, evidence with path:line, and a Legibility-target.
- Answered: yes.
- Out of scope: the generated eval prose, and whether loops obey the text.
- Escalate: see Escalations.
