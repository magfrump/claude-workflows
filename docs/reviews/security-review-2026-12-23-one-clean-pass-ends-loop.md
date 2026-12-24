Commit: dd2a8ba3

# Security Review — docs/one-clean-pass-ends-loop (pass 3, the last, confirming)

**Scope:** `git diff main...HEAD` (full branch, four commits)
**Date:** 2026-12-23
**Based on:** the three fact-check runs of this pass, as summarised in the review brief; threat model H1 and S1 of `docs/constraints.md` on main

The "attacker" is an honest loop that takes the shortest reading of the text (S1). The asset is the claim "this change was reviewed, and nothing known-bad ships without the owner".

## Trust Boundary Map

```
B1: [loop's own fixes and self-graded Status cells] → [exit conditions 1-3, cap gate]    → [Phase 2: ready to merge]
B2: [loop's outcome line, known-issues text]        → [merge message / PR description]   → [owner or dev cycle deciding the merge]
B3 (removed): [root probe scripts]                  → [someone runs them by hand]        → [cc-isolated.sh --bless on a temp copy]
```

```
S1: findings raised by a review pass   — runtime-mutable — trusted to block; their absence is one sample, not proof
S2: Status word set by the loop itself — runtime-mutable — UNTRUSTED for the merge decision until a pass reads the change,
                                                           or the outcome line says none did
S3: the pass's flags and scope         — runtime-mutable — UNTRUSTED as proof that the full panel ran
S4: outcome line in the merge message  — runtime-mutable — trusted for disclosure only
```

No outside input enters through this diff. It moves the point at which the loop's own word (S2) ends review. A fix is taken unread after the last allowed pass, with a disclosure; before that, another pass follows.

**Old wording against new.** On main, exit 1 and pr-prep's checklist disagreed, so both are shown.

| Case | main | This branch |
|---|---|---|
| Red or amber fixed after pass 1 or 2 | exit 1 let it stop; the checklist did not | another pass follows |
| Red or amber fixed after the last pass | exit 1 let it stop, silently; the checklist did not | exit 3 (exit 2 if one ships unfixed); the outcome line says the fixes went unread |
| Red left open | refused | refused by exits 1 to 3; the cap gate's `escalate` needs the owner's answer, now in both checklists |
| Red waived by the owner | let through | let through, `Q-NNN` still required; not always listed at merge, as on main (finding 2) |
| Red or amber split off after the ending pass | exit 1 let it stop; the checklist did not | exit 2; the finding is listed, but not that the remainder went unread (finding 1) |
| Amber left open with a weak note | exit 2 let it ship; the checklist did not | exit 2 lets it ship, listed for the person who merges |
| Last pass run with `--loop-pass` | exit 1 let it stop | no exit holds, so the cap gate |

## Findings

#### 1. A split after the pass that ends the loop changes the code, and nothing says the remainder went unread

**Severity:** Low
**Location:** `workflows/review-fix-loop.md:63`, `:68`; `workflows/pr-prep.md:262`
**Boundary:** B1, B2
**Move:** 11 (enumerate bypasses)
**Confidence:** Medium
**Legibility-target:** for-author

**Evidence:**
- `workflows/review-fix-loop.md:63`: "A pass after which a Must Fix or Must Address finding was fixed is followed by another pass, unless it was the last. No pass reads fixes made after the pass that ends the loop, so [...] the loop's outcome line says those fixes went unread."
- `workflows/review-fix-loop.md:68`: "a finding ships unfixed: this pass raised it and its row was closed without a fix"
- `workflows/review-fix-loop.md:77`: "It moves to its own branch and loop with a fresh counter, and the rest continues toward exit on this branch's counter."
- `workflows/pr-prep.md:262`: "`No pass read the fixes to M Must Fix, K Must Address and C Consider findings.`"
- main, `workflows/pr-prep.md`, removed: "- [ ] Final review loop introduced no new Must Fix or Must Address findings"

A confirming pass raises a red in one part. The loop moves that part to another branch and marks the row `Split`. The row is closed without a fix, so exit 2 holds at once, on any pass. Cutting code out can break what stays, for example a guard that left with the split-off part, and no pass reads the result. The unread-fixes sentence speaks of fixes, so it does not cover the cut. Main's exit 1 had the same gap; its checklist refused it.

Rated Low because the harm also needs the cut to break something that step 3c's tests and step 5a's full gate miss, the split finding itself is listed, and `scripts/lib/rubric-check.sh` says it reads a `Split` red as open until a Q-ID it cites is answered, which shows it at merge.

**Recommendation:** Widen the disclosure and leave the split rules alone: "No pass reads fixes, or a split's cut, made after the pass that ends the loop", with the outcome line naming the cut too. Requiring another pass would be stricter, but it adds a pass the owner did not ask for.

#### 2. A red the owner waived on an earlier pass can ship without being named where the merge is decided

**Severity:** Low
**Location:** `workflows/pr-prep.md:267`, `:259`; `workflows/review-fix-loop.md:67`
**Boundary:** B2
**Move:** 5 (invert the access control model)
**Confidence:** High
**Legibility-target:** for-author

**Evidence:**
- `workflows/pr-prep.md:267`: "- [ ] Every Must Address finding that ships unfixed is listed in the PR description, with the TODO, revisit trigger or reference its rubric status word calls for"
- `workflows/review-fix-loop.md:67`: "none is open (the [status words](../skills/code-review/references/rubric.md#status-words) say what closes a row)"
- `workflows/pr-prep.md:259`: "`Review converged in N iterations; M Must Fix resolved, K Must Address acknowledged.`"
- `skills/code-review/references/rubric.md:232`: "| `Waived` | 🔴 | ships unfixed | the owner's `Q-NNN` |"

The owner waives a red on pass 1, and pass 2 is clean. Exit 1 holds, and exit 2's duty to list the finding does not apply, because pass 2 did not raise it. The checklist names Must Address alone, so the outcome line can count the red as resolved. An amber in the same position must be listed. The owner did decide, and the `Q-NNN` stands in the rubric and the override log, so nothing ships without an answer. What is missing is the reminder at the merge. Main had the same gap.

**Recommendation:** Start the line "Every Must Fix or Must Address finding that ships unfixed". The status words already supply the `Q-NNN`.

## Untested bypass candidates

Exit rules are prose, so no candidate can be executed. These stay open as residual risk:

- **A last-pass red marked `Fixed` whose fix does not work.** Step 3c's tests, its drift check and the full gate in step 5a are what can catch it. This is the stated residual of the owner's "or the cap", and the outcome line discloses it (a valid design under S1).
- **A run with a user who picks "Fix first" or "Skip critics" at the Fact-Check Gate on the last pass.** The new sentence in step 3d covers a run with no user. With one, the text does not say whether a pass without critics still counts as confirming. The user made that choice.
- **Acknowledging an amber instead of fixing it, to save a pass.** Exit 2 permits it at any confirming pass. It follows from the owner's choice and is logged as something to watch.

Traced and refused by the current text: a last pass run with `--loop-pass` (it meets no exit and falls to the cap gate; no text says so outright, but the result is the strict one); a mixed last pass (red fixed, amber left) without the unread-fixes line; a finding that comes back on a clean-looking pass; stopping at pass 3 of a granted five after fixes; "Accept and document" as an exit of its own; a bare `escalate` ticking the checklist; Consider fixes after a clean pass going unsaid.

The fact-check's overlap (exit 2's "a finding" names no tier) lets nothing through: a Consider item can make two exits hold, but exit 2 still asks that no red be open, and the limits above the list still apply. The planned sentence, that "finding" there means a Must Fix or Must Address finding, narrows exit 2 and opens no path that I can see.

## Endorsement Claims

- **Claim:** As worded, none of exits 1 to 3 accepts a loop that fixed a Must Fix or Must Address finding after a pass that was not its last allowed one.
  **Location:** `workflows/review-fix-loop.md:63-69`
  **Evidence:** read-static
  **Verified:** the limits paragraph stands above all three exits, which open with "Within those limits"; main's exit 1 had no such limit.
  **Not verified:** whether a loop follows the text; I found no script that checks it.
  **route: code-fact-check**
- **Claim:** Under exits 1 to 3 and the rubric's status words, a red is closed by a fix, a tracked split, a carry to a newer rubric where it stays open, or the owner's `Q-NNN`.
  **Location:** `workflows/review-fix-loop.md:67-69`; `skills/code-review/references/rubric.md:226-240`
  **Evidence:** read-static
  **Verified:** exit 1 asks that none be open and defers to the status words; exit 2 keeps "A 🔴 never ships open" and the `Q-NNN` sentence from main; exit 3 asks that each be fixed and none from an earlier pass be open; the diff leaves `skills/` unchanged.
  **Not verified:** the body of `scripts/lib/rubric-check.sh`, which reads these cells at merge; the comment on how it reads each status word was read, the parser code was not.
  **route: code-fact-check**
- **Claim:** After a loop ends on exit 3, a later `--loop-pass` run on the same rubric takes a range that includes the unread fixes.
  **Location:** `skills/code-review/SKILL.md:112-133`
  **Evidence:** read-static
  **Verified:** `Loop closed at` is added when the confirming pass is clean, which an exit 3 pass is not; the `Commit:` stamp is the HEAD that pass reviewed, so `<stamp>..HEAD` starts before the fixes.
  **Not verified:** whether a loop ending on exit 3 writes the `Loop closed at` line anyway; in that case the text gives full-branch scope.
  **route: code-fact-check**
- **Claim:** The diff changes nothing under `skills/`, `hooks/` or `scripts/`, nor `docs/constraints.md`, so H1 is not engaged.
  **Location:** branch diff
  **Evidence:** executed
  **Verified:** `git diff --quiet main...HEAD -- skills hooks scripts docs/constraints.md` exits 0.
  **Not verified:** nothing nearer than the installed copies, which this diff does not touch.
  **route: code-fact-check**
- **Claim:** No tracked file outside `docs/` names either deleted probe script.
  **Location:** `.apir5-probe.sh`, `.apir5-probe2.sh`
  **Evidence:** executed
  **Verified:** `git grep -ln apir5 HEAD -- . ':!docs'` prints nothing.
  **Not verified:** untracked or host-side callers.
  **route: code-fact-check**
- **Claim:** The pinned wording is present at this commit.
  **Location:** `test/skills/review-fix-discipline.bats`
  **Evidence:** executed
  **Verified:** `scripts/run-tests.sh test/skills/review-fix-discipline.bats`: 10 of 10 pass, unconfined.
  **Not verified:** exit 3's own condition ("each of them is now fixed, and none from an earlier pass is open") has no pin, so a later edit could drop it with the tests still green.

### Primitive sweep

Primitive sweep: no dangerous primitives in scope. The added bats code runs `awk`, `tr` and `grep` on repo files with fixed patterns.

### Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| 1 | A split's cut after the ending pass goes unread and unsaid | Low | B1, B2 | `workflows/review-fix-loop.md:63` | Medium |
| 2 | An owner-waived red need not be named at the merge | Low | B2 | `workflows/pr-prep.md:267` | High |

### Overall Assessment

The branch is tighter than main's exit 1 for fixes made before the last pass. Against main's old checklist it is looser in three places: fixes after the last pass, which the owner chose and the text discloses; an open amber with a weak note, which is listed at the merge; and a split's cut, which is not disclosed (finding 1). I found no path that closes a red without a fix, a tracked split or the owner's answer. Both findings are fixable in place with a few words, and neither needs to block landing. Finding 1 is the more useful one. No findings of Medium or above within the text read; endorsement claims are pending execution verification.

## Goal-Alignment Note

- **Success criterion:** a report saved to docs/reviews/security-review-2026-12-23-one-clean-pass-ends-loop.md in the worktree (replace the pass 2 report there), structured per the security-reviewer skill.
- **Answered:** whether the wording lets through work that main stopped (against main's checklist, the three cases above; against main's exit 1, none found); whether any path closes a red without a fix or the owner's answer (none found; a tracked split moves one out, as on main).
- **Out of scope:** the cap itself, the split rules, files under `skills/`, and hostile loops (S1).
- **Escalate:** nothing needs the owner before landing.
- **Decisions I made:** put `Commit:` on the first line, as the brief asks, above the title. Rated finding 1 Low, not Medium: the harm needs a break that two test runs miss, and the split itself is disclosed. Judged the planned one-sentence fix from its description, since it is not in the tree.
