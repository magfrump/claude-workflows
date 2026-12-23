Commit: fbbb2a3d

# Security Review — docs/one-clean-pass-ends-loop

**Scope:** `git diff main...HEAD` (full branch, one commit)
**Date:** 2026-12-23
**Based on:** `docs/reviews/code-fact-check-report-2026-12-23-one-clean-pass-ends-loop.md`; threat model H1 and S1 of `docs/constraints.md` on main

The "attacker" here is an honest loop that takes the shortest reading of the text (S1). The asset is the claim "this change was reviewed".

## Trust Boundary Map

```
B1: [loop's own fixes and self-graded Status cells] → [exit conditions 1-3]               → [Phase 2: ready to merge]
B2: [loop's outcome line, "known issues" text]      → [merge message / PR description]    → [owner or dev cycle deciding the merge]
B3 (removed): [root probe scripts]                  → [someone runs them by hand]         → [cc-isolated.sh --bless on a temp copy]
```

```
S1: findings raised by a review pass    — runtime-mutable — trusted to block; their absence is one sample, not proof
S2: "Fixed" set by the loop itself      — runtime-mutable — UNTRUSTED for the merge decision until a pass reads the fix
S3: the pass's flags and scope          — runtime-mutable — UNTRUSTED as proof that the full panel ran (the loop picks them)
S4: outcome line in the merge message   — runtime-mutable — trusted for disclosure only; no script reads it
```

No outside input enters through this diff. It moves the point at which a loop's word that a finding is fixed (S2) is enough to end review. Before the third pass that point is stricter than under old exit 1. At the third pass it is as loose as old exit 1, and looser than the checklist line it replaces.

## Findings

#### 1. Exit 3 accepts a third pass that was not the confirming pass, so a change can land with no full panel having read it

**Severity:** Medium
**Location:** `workflows/review-fix-loop.md:68`
**Boundary:** B1
**Move:** 11 (enumerate bypasses), 5 (invert the access control model)
**Confidence:** Medium (the text permits it; no loop was found that did it)
**Legibility-target:** for-author

**Evidence:**
- Exit 1 names the pass type (`review-fix-loop.md:65`): "The iteration's pass, run as the confirming pass"
- Exit 3 does not (`:68`): "The third pass (or a granted bound's last) raised Must Fix or Must Address findings, and each is now fixed"
- `skills/code-review/SKILL.md:732`: "**The terminal pass never short-circuits.**"
- `workflows/pr-prep.md` step 3 checklist on main, removed here: "Final review loop introduced no new Must Fix or Must Address findings"

A reachable sequence: pass 1 runs with `--loop-pass` over the full diff, finds a behavioural red at fact-check and skips the critics. Pass 2 runs with `--loop-pass`, so its default range is only the fixes. Pass 3 does the same and raises a finding, which is then fixed. Exit 3 holds and the loop goes to Phase 2. The critics have then read only fix ranges, never the original diff. Security is forced on the short-circuited pass only for enforcement files. The skill's recall argument, that a behavioural red "is caught by construction on the terminal full-panel pass", does not hold on this path.

An honest loop can get here. Step 3d tells it to pass the flag on "any pass you expect to be followed by a fix", and a loop may expect fixes from pass 3. Old exit 1 allowed the same path, but the old checklist line refused it. This branch settles that conflict the loose way for the third pass.

**Recommendation:** Add to exit 3 that the third pass ran as the confirming pass, as exit 1 says. A third pass run with `--loop-pass` then meets neither exit 1 nor exit 3. Also say in step 3d that the last allowed pass always runs without the flag, so that no loop reaches the cap by accident.

#### 2. Exit 2 at the third pass lets unread fixes through without the disclosure exit 3 requires

**Severity:** Medium
**Location:** `workflows/review-fix-loop.md:66`
**Boundary:** B1, B2
**Move:** 11 (enumerate bypasses), 3 (error path)
**Confidence:** High
**Legibility-target:** for-author

**Evidence:**
- `:66`: "Before the third pass, this exit is only for a pass after which no Must Fix or Must Address finding was fixed; otherwise another pass follows (exit 1)."
- `:68`: "The loop's outcome line says that no pass read those fixes."
- `workflows/pr-prep.md:260`: "**Any other end:** the known issues, the third pass's fixes that no pass read, or the escalation summary, per review-fix-loop.md."

This builds on fact-check claim 16. Suppose the third pass raises one red and two ambers. The loop fixes the red and one amber and ships the other amber with an author note. Exit 2 holds, and it asks only for the remaining amber to be listed. Nothing asks the loop to say that a red's fix was read by nobody, and the "or" in pr-prep lets it record the known issue alone. A loop whose findings are all fixed with a Consider item left can pick exit 2 over exit 3 with the same result.

The merge gate does not fill the gap. Its rubric check calls a rubric stale only when fix commits follow the rubric's last change, and step 3b has the fix commit itself edit the rubric. It therefore prints "clean" or only the open amber. The outcome line is the one signal the owner gets.

The phrase "Before the third pass" also misses a granted bound. With five passes granted, exit 2 lets a loop stop after pass 3 or 4 on fixes the next pass would have read. Exit 1's "unless it was the third" has the same gap, though exit 3 does cover "a granted bound's last".

**Recommendation:** Move the disclosure out of exit 3 into one sentence that covers every exit: when a finding was fixed after the last pass, the outcome line says that no pass read those fixes. Change "or" to "and, where they apply" in pr-prep's Tracking line. Say "the last allowed pass (the third, or a granted bound's last)" in exits 1 and 2.

#### 3. "Accept and document … exit the loop" is an exit outside the three conditions

**Severity:** Low
**Location:** `workflows/review-fix-loop.md:210`, `:213`
**Boundary:** B1
**Move:** 5 (invert the access control model)
**Confidence:** Medium
**Legibility-target:** for-author

**Evidence:**
- `:210`: "\"Accept and document\" — record the finding as a known limitation in the PR description and exit the loop."
- `:213`: "In /away mode and autonomous loops, do not wait: take \"Apply the deeper fix\", or \"Accept and document\" when the structural fix is out of this unit's scope and the finding is below Must Fix."

This builds on fact-check claim 1. On pass 2 an autonomous loop can accept a re-fired amber, fix that pass's other findings and "exit the loop". Exits 1 and 2 now forbid that. Pr-prep's checklist still catches it, because the loop must have ended on an exit condition or the cap decision, so this is a contradiction and not an open gate. The sentence is older than this branch, but the branch's goal is one rule.

**Recommendation:** Replace "and exit the loop" with "and continue to the exit conditions".

#### 4. Exit 3 asks that tests and the drift check "have run", not that they passed

**Severity:** Low
**Location:** `workflows/review-fix-loop.md:68`
**Boundary:** B1
**Move:** 3 (check the error path)
**Confidence:** High on the wording, Low on impact
**Legibility-target:** for-author

**Evidence:** `:68`: "once pr-prep step 3c's tests and drift check have run on the fixes, proceed to Phase 2."

On this exit the tests and the drift check are the only checks that see the last fixes, so their result matters more than on any other exit. Read literally, a failing run satisfies the sentence. Step 3c says to fix test breakage, and step 5a runs the full gate later, so a red test should still be stopped. A drift finding has no later stop.

**Recommendation:** Write "once step 3c's tests pass and its drift check's findings are fixed".

#### 5. Before the third pass, fixing nothing ends the loop and fixing one amber does not

**Severity:** Informational
**Location:** `workflows/review-fix-loop.md:66`
**Boundary:** B1
**Move:** 11 (enumerate bypasses)
**Confidence:** Medium
**Legibility-target:** for-orchestrator-synthesis

**Evidence:** `:66`: "only for a pass after which no Must Fix or Must Address finding was fixed"

A loop short of budget now does better by acknowledging three ambers than by fixing one, since each fix costs another pass. Every open amber needs an author note and an override-log row, and reds are excluded, so the result is visible to the owner. This follows from the owner's choice (Q-504 `[2]`) and is a stated trade under S1. No change is asked for. It is worth watching whether amber acknowledgements rise after landing.

**Recommendation:** None for this branch.

## Untested bypass candidates

All candidates were traced through the text; none can be executed, because the exit rule is prose with no code behind it.

- **A Consider item fixed after a clean confirming pass.** Exit 1 holds, and the fix goes unread and unrecorded. The old text was the same. Not pursued: how large such fixes get in practice was not measured. The sentence proposed in finding 2 would cover it.
- **A red marked `Fixed` whose fix does not work, on exit 3.** Nothing but the tests and the drift check would catch it. This is the residual risk of the owner's "or the cap" choice, and exit 3 states it.

## Endorsement Claims

- **Claim:** Before the third pass, exits 1 and 2 as worded both refuse a loop that fixed a Must Fix or Must Address finding after its latest pass.
  **Location:** `workflows/review-fix-loop.md:65-66`
  **Evidence:** read-static
  **Verified:** read both exits in full against old exit 1, which accepted such a loop.
  **Not verified:** whether a loop follows the text; "Accept and document" (finding 3) contradicts it.
  **route: code-fact-check**
- **Claim:** The new wording adds no way to close a red without a fix or the owner's answer.
  **Location:** `workflows/review-fix-loop.md:65-68`
  **Evidence:** read-static
  **Verified:** exits 1 and 3 allow acknowledgement for a Must Address and not for a Must Fix; exit 2 keeps "A 🔴 never ships open" and the `Q-NNN` rule; pr-prep keeps "No Must Fix findings remain open".
  **Not verified:** how `scripts/lib/rubric-check.sh` parses a red's Status cell.
  **route: code-fact-check**
- **Claim:** A loop that ends on exit 3 does not qualify for the uncounted send-back pass.
  **Location:** `workflows/review-fix-loop.md:35-39`, `skills/code-review/SKILL.md` Step 1
  **Evidence:** read-static
  **Verified:** the skill adds `Loop closed at` when the confirming pass is clean, and the block exits 1 when that line is absent, which leads to the cap decision.
  **Not verified:** a loop that writes the line by hand after exit 3.
- **Claim:** No tracked file outside `docs/` on main names either deleted probe script.
  **Location:** `.apir5-probe.sh`, `.apir5-probe2.sh`
  **Evidence:** executed
  **Verified:** `git grep -n apir5` in the worktree and `git grep -ln apir5 main -- . ':!docs'`, which lists only the two scripts themselves. Both were read whole: they bless a temp copy of the launcher config and print results, and hold no assertion that a test relies on.
  **Not verified:** untracked or host-side callers.
- **Claim:** The pinned wording is present at this commit.
  **Location:** `test/skills/review-fix-discipline.bats`
  **Evidence:** executed
  **Verified:** `scripts/run-tests.sh test/skills/review-fix-discipline.bats`: 10 of 10 pass, unconfined.
  **Not verified:** the pins do not cover findings 1 and 2; a test for the pass type in exit 3 does not exist.

H1 is not engaged: the diff changes no gate or reviewer code, and nothing sources logic from the new text.

### Primitive sweep

Primitive sweep: no dangerous primitives in scope. The added bats code runs `awk`, `tr` and `grep` on repo files with fixed patterns. The deleted scripts held the diff's only `source` and `rm -rf` of a temp path, and both are gone.

### Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| 1 | Exit 3 accepts a third pass that was not the confirming pass | Medium | B1 | `workflows/review-fix-loop.md:68` | Medium |
| 2 | Exit 2 at the third pass hides unread fixes; granted bounds missed | Medium | B1, B2 | `workflows/review-fix-loop.md:66` | High |
| 3 | "Accept and document" exits outside the three conditions | Low | B1 | `workflows/review-fix-loop.md:210` | Medium |
| 4 | Tests and drift check need only "have run" | Low | B1 | `workflows/review-fix-loop.md:68` | High |
| 5 | Fixing nothing ends the loop sooner than fixing one amber | Informational | B1 | `workflows/review-fix-loop.md:66` | Medium |

### Overall Assessment

The change tightens the gate for the first two passes, which is its purpose, and opens no way to close a red without a fix or the owner's answer. The weak point is the third pass, where the old checklist line was the stricter text and is now gone. There, exit 3 does not require the full panel (finding 1), and exit 2 does not require saying that fixes went unread (finding 2). Both can be fixed in place with a sentence each, and neither asks for a fourth pass or changes the cap. Finding 1 is the most important, because it lets original code land that no critic read. Deleting the probe scripts removes nothing in use. No findings of High or above within the text read; endorsement claims routed to code-fact-check are pending verification.

## Goal-Alignment Note

- **Success criterion:** a report saved to docs/reviews/security-review-2026-12-23-one-clean-pass-ends-loop.md in the worktree, structured per the security-reviewer skill.
- **Answered:** whether the new wording lets through work the old wording stopped (yes, at the third pass: finding 1 against the old checklist line; finding 2 is an undisclosed path that old exit 2 also had); whether there are loopholes between exits (findings 2 and 3); whether a red can close without review (its fix can go unread at the third pass, by the owner's choice; it cannot close without a fix or the owner's answer); whether the deleted scripts were used (no tracked use).
- **Out of scope:** the cap, the split rules, the drift check itself, `skills/`, and hostile loops (S1).
- **Escalate:** nothing needs the owner before the fixes. If the author holds that exit 3 should accept a `--loop-pass` third pass, that is the owner's call, since it lowers what "reviewed" means.
- **Decisions I made:** rated findings 1 and 2 Medium under the skill's floor rule, though both need a loop to take the loosest reading.
