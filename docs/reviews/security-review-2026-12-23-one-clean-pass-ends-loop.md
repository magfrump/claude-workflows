Commit: 290fac81

# Security Review — docs/one-clean-pass-ends-loop (final confirming pass)

**Scope:** `git diff main...HEAD` (full branch, three commits)
**Date:** 2026-12-23
**Based on:** the three fact-check runs of this pass (`docs/reviews/code-fact-check-report-2026-12-23-one-clean-pass-ends-loop-r1.md`, `-r2.md`, `-r3.md`), as summarised in the review brief; threat model H1 and S1 of `docs/constraints.md` on main

The "attacker" here is an honest loop that takes the shortest reading of the text (S1). The asset is the claim "this change was reviewed, and nothing known-bad ships without the owner".

## Trust Boundary Map

```
B1: [loop's own fixes and self-graded Status cells] → [exit conditions 1-3, cap gate]  → [Phase 2: ready to merge]
B2: [loop's outcome line, known-issues text]        → [merge message / PR description] → [owner or dev cycle deciding the merge]
B3 (removed): [root probe scripts]                  → [someone runs them by hand]      → [cc-isolated.sh --bless on a temp copy]
```

```
S1: findings raised by a review pass  — runtime-mutable — trusted to block; their absence is one sample, not proof
S2: "Fixed" set by the loop itself    — runtime-mutable — UNTRUSTED for the merge decision until a pass reads the fix
S3: the pass's flags and scope        — runtime-mutable — chosen by the loop; UNTRUSTED as proof that the full panel ran
S4: outcome line in the merge message — runtime-mutable — trusted for disclosure only
```

No outside input enters through this diff. It moves the point at which the loop's word that a finding is fixed (S2) is enough to end review: before the last allowed pass, never; at the last pass, yes, with a statement that nobody read the fixes.

**Old wording against new**

| Case | main | This branch |
|---|---|---|
| Findings fixed after pass 1 or 2 | exit 1 let it stop; pr-prep's checklist did not | another pass follows |
| Last pass run with `--loop-pass` | exit 1 let it stop | no exit holds, so the cap gate |
| Findings fixed after the last pass | exit 1 let it stop, silently; the checklist did not | exit 3, or exit 2 if an amber stays; the outcome line says the fixes went unread |
| Red left open | refused by exits and checklist | refused by exits 1 to 3; the checklist line is gone (finding 1) |
| Amber left open with a non-qualifying note | exit 2 let it ship; the checklist did not | exit 2 lets it ship (finding 2) |
| Red waived by the owner | exits 1 and 2 | often no exit, so the cap gate (finding 4) |

## Findings

#### 1. pr-prep's checklist no longer says that no red is open, and a bare cap decision ticks the line that replaced it

**Severity:** Low
**Location:** `workflows/pr-prep.md:267`; also `guides/completion-signals.md:76`
**Boundary:** B1
**Move:** 5 (invert the access control model)
**Confidence:** Medium
**Legibility-target:** for-author

**Evidence:**
- `workflows/pr-prep.md:267`: "- [ ] The loop ended on one of the [exit conditions](review-fix-loop.md#exit-conditions-iterations-13), or on the cap gate's written decision"
- `workflows/pr-prep.md:271`: "- [ ] If ceiling hit: remaining findings documented in PR description, or escalated to human review"
- main, `workflows/pr-prep.md:265`, removed: "- [ ] No Must Fix findings remain open"
- `workflows/review-fix-loop.md:107`: "Recording `escalate` does not close the loop. [...] the branch merges only after the answer."

Suppose a loop reaches the cap with a red it could not fix and writes `escalate`. Read alone, the checklist can now be ticked in full and names no open red; on main the removed line stopped it there. The rule still holds at its source: the gate's own text says `escalate` does not close the loop, and that the branch merges only after the owner's answer. A loop that follows the link is stopped. What is lost is a second barrier, at the place a loop checks last. The project has recorded this slip before: the same paragraph names a branch merged after an `escalate`. Rated Low, not Medium, because the governing text still refuses the path.

**Recommendation:** In both checklist lines, write "or on the cap gate's written decision (after `escalate`, only once the owner has answered)". This restates no exit rule and changes nothing at the cap.

#### 2. Exit 2 accepts an open amber whose note names no TODO or trigger, and the checklist line that refused it is gone

**Severity:** Low
**Location:** `workflows/review-fix-loop.md:68`, `workflows/pr-prep.md:266`
**Boundary:** B1, B2
**Move:** 11 (enumerate bypasses)
**Confidence:** Medium
**Legibility-target:** for-author

**Evidence:**
- `workflows/review-fix-loop.md:68`: "a Must Address finding stands: this pass raised it and it was acknowledged, or it is still open" and "needs a filled `Author note` in every open 🟡 row (why it ships open; a `—` cell does not pass)"
- `workflows/pr-prep.md:266`: "- [ ] Every Must Address finding that ships unfixed is listed in the PR description"
- main, `workflows/pr-prep.md:266`, replaced: "- [ ] All Must Address findings are resolved or acknowledged with a discoverable TODO or a concrete revisit trigger, and listed in the PR description"

An amber with the note "known, acceptable for now" can ship through exit 2. Exit 2 said the same on main, but the old checklist line refused it. Two things still limit it: step 3b's tier table asks for a qualifying note, and the finding must be listed where the merge decision is made. So the finding is disclosed but may have no place where it is found again.

**Recommendation:** Optional. Append "with its TODO or revisit trigger" to the new checklist line. If shipping a plainly open amber is intended, no change is needed.

#### 3. A Consider item fixed after a clean pass 1 or 2 goes unread, and nothing says so

**Severity:** Low
**Location:** `workflows/review-fix-loop.md:63`, `:71`
**Boundary:** B1, B2
**Move:** 11 (enumerate bypasses)
**Confidence:** Medium
**Legibility-target:** for-author

**Evidence:**
- `:63`: "A pass after which a Must Fix or Must Address finding was fixed is followed by another pass, unless it was the last. No pass reads the last pass's fixes, so before the loop ends on them, [...] the loop's outcome line says they went unread."
- `:71`: "Consider items never hold the loop; document any that remain as exit 2 documents its findings."

Pass 2 is a clean confirming pass with three Consider items. The loop fixes them, exit 1 holds, and the outcome line reads "Review converged in 2 iterations". `:63` defines "the last pass" as the third or a granted bound's last, so its disclosure does not reach this case. Main had the same gap, so nothing that the old text stopped gets through. Step 3c's tests and drift check still run on such fixes.

**Recommendation:** Optional, and it can wait. Let the disclosure cover any fix made after the pass that ended the loop.

#### 4. A red the owner waived can meet no exit, so the loop runs to the cap and asks again

**Severity:** Informational
**Location:** `workflows/review-fix-loop.md:67-69`
**Boundary:** B1
**Move:** 5 (invert the access control model)
**Confidence:** High
**Legibility-target:** for-orchestrator-synthesis

**Evidence:** `:67`: "none is open: each earlier one is fixed, or is a Must Address acknowledged with a discoverable TODO or a concrete revisit trigger"

This builds on the first fact-check item. A red closed as `Waived`, or a row closed as `Split`, is neither fixed nor an acknowledged amber. Exit 2 takes it in only when an amber also stands. The gap fails closed, so it lets nothing through. Its cost is friction: extra passes, and a cap decision on a question the owner has already answered.

**Recommendation:** If the text is edited again, let exit 1 count a row closed by one of the rubric's status words as not open. That keeps the `Q-NNN` rule for reds, because the status words already require it.

## Untested bypass candidates

Exit rules are prose, so no candidate can be executed. These were traced through the text and stay open as residual risk:

- **A last-pass red marked `Fixed` whose fix does not work.** Only step 3c's tests, its drift check and the full gate in step 5a can catch it. This is the stated residual of the owner's "or the cap", and the outcome line discloses it (a valid design under S1).
- **A run with a user who picks "Fix first" or "Skip critics" at the Fact-Check Gate on the last pass.** The critics then do not run, and whether the pass still counts as confirming is not said. The user made the choice; a run with no user always takes "Continue".
- **Acknowledging an amber instead of fixing it, to save a pass.** Exit 2 permits it at any confirming pass. It follows from the owner's choice, and the research doc records it as something to watch.

Traced and refused by the current text: a last pass run with `--loop-pass`; a mixed last pass (red fixed, amber left) without the unread-fixes line; stopping at pass 3 of a granted five after fixes; "Accept and document" as an exit of its own; failing step 3c tests before the loop ends on last-pass fixes.

## Endorsement Claims

- **Claim:** As worded, no exit from 1 to 3 accepts a loop that fixed a Must Fix or Must Address finding after a pass that was not its last allowed one.
  **Location:** `workflows/review-fix-loop.md:63-69`
  **Evidence:** read-static
  **Verified:** the limits paragraph stands above all three exits, which open with "Within those limits"; old exit 1 had no such limit.
  **Not verified:** whether a loop follows the text; no script checks it.
  **route: code-fact-check**
- **Claim:** None of exits 1 to 3 closes a red without a fix, a split-off tracked item or the owner's `Q-NNN`.
  **Location:** `workflows/review-fix-loop.md:67-69`; `skills/code-review/references/rubric.md`, "Status words"
  **Evidence:** read-static
  **Verified:** exits 1 and 3 ask for reds to be fixed; exit 2 keeps "A 🔴 never ships open" and the `Q-NNN` rule word for word from main; the status-word table is unchanged on this branch.
  **Not verified:** how `scripts/lib/rubric-check.sh` reads a red's Status cell; the cap gate's path is finding 1.
  **route: code-fact-check**
- **Claim:** A last pass run with `--loop-pass` satisfies none of the three exits.
  **Location:** `workflows/review-fix-loop.md:63`; `workflows/pr-prep.md` step 3d
  **Evidence:** read-static
  **Verified:** `:63` says "Only a confirming pass" can end the loop; step 3d defines that pass as one without the flag and without `--range`.
  **Not verified:** whether anything records which flags a pass ran with.
  **route: code-fact-check**
- **Claim:** No tracked file outside `docs/` names either deleted probe script.
  **Location:** `.apir5-probe.sh`, `.apir5-probe2.sh`
  **Evidence:** executed
  **Verified:** `git grep -ln apir5 HEAD -- . ':!docs'` prints nothing; on `main` it prints only the two scripts. Both were read whole: they bless a temp copy of the launcher config, list firewall entries and print results; no test calls them.
  **Not verified:** untracked or host-side callers.
  **route: code-fact-check**
- **Claim:** The pinned wording is present at this commit.
  **Location:** `test/skills/review-fix-discipline.bats`
  **Evidence:** executed
  **Verified:** `scripts/run-tests.sh test/skills/review-fix-discipline.bats`: 10 of 10 pass, unconfined.
  **Not verified:** findings 1 to 4 have no pin.

H1 is not engaged: the diff changes no gate or reviewer code, and no check sources its logic from the new text.

### Primitive sweep

Primitive sweep: no dangerous primitives in scope. The added bats code runs `awk`, `tr` and `grep` on repo files with fixed patterns. The deleted scripts held the diff's only `source` and `rm -rf` of a temp path.

### Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| 1 | Checklist no longer names open reds; a bare `escalate` ticks it | Low | B1 | `workflows/pr-prep.md:267` | Medium |
| 2 | Exit 2 ships an amber with a non-qualifying note; the checklist no longer refuses it | Low | B1, B2 | `workflows/review-fix-loop.md:68` | Medium |
| 3 | Consider fixes after a clean early pass go unread and unsaid | Low | B1, B2 | `workflows/review-fix-loop.md:63` | Medium |
| 4 | An owner-waived red can meet no exit (fails closed) | Informational | B1 | `workflows/review-fix-loop.md:67` | High |

### Overall Assessment

The branch is tighter than main's exit rule at every pass. It is looser than main's old checklist in three places: fixes after the last pass, which the owner chose and the text now discloses; an open amber with a weak note (finding 2); and an open red after a bare `escalate`, which the cap gate's own text still refuses (finding 1). No path in the governing text closes a red without a fix, a tracked split or the owner's answer. Deleting the probe scripts removes nothing in use. Finding 1 is the most useful to fix, in one clause, and none of the four needs to block landing. No findings of Medium or above within the text read; endorsement claims marked for code-fact-check are pending verification.

## Goal-Alignment Note

- **Success criterion:** a report saved to docs/reviews/security-review-2026-12-23-one-clean-pass-ends-loop.md in the worktree (replace the pass 1 report there), structured per the security-reviewer skill.
- **Answered:** whether the wording lets through work that main stopped (only against main's old checklist: last-pass fixes, by the owner's choice; findings 1 and 2); whether any path closes a red without a fix or the owner's answer (none in the governing text; a tracked split moves one out, as on main); whether the deleted scripts were used (no tracked use outside `docs/`).
- **Out of scope:** the cap itself, the split rules, the drift check, files under `skills/`, and hostile loops (S1).
- **Escalate:** nothing needs the owner before landing.
- **Decisions I made:** put `Commit:` on the first line, as the brief asks, above the title. Rated findings 1 to 3 Low because other current text refuses, discloses or tests each path, or main had the same gap.
