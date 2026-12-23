Commit: 290fac81

# API Consistency Review: docs/one-clean-pass-ends-loop (final confirming pass)

**Scope:** `git diff main...HEAD` at 290fac81. The public surface is the exit conditions in `workflows/review-fix-loop.md`, their anchor, numbers and terms, and the outcome lines in `workflows/pr-prep.md`.
**Date:** 2026-12-23
**Based on:** the three fact-check runs of this pass, as summarised in the shared review block

**Result:** no Breaking finding, 1 Inconsistent, 4 Minor. Every link and exit number resolves. For rows that read `Fixed`, `Open` or `Acknowledged` the exits and the cap gate give one outcome each, apart from re-raised findings (F2). A Must Fix closed by `Split` or by the owner's waiver has no exit, and it had one before this branch (F1).

### Baseline Conventions

- **One owner per rule.** `review-fix-loop.md:8`: "Each rule is stated in one place; the others link to it."
- **Closure is by status word.** `skills/code-review/references/rubric.md`, "Status words", lists nine words. A red closes by `Fixed`, `Split` or `Carried`, or by another word with the owner's `Q-NNN`.
- **Two kinds of pass.** Loop passes carry `--loop-pass`. The confirming pass (also "final", "terminal") runs without it, over the full branch.
- **Rubric status.** `CONDITIONAL PASS` means an amber is open; an amber with a qualifying note is resolved, so the rubric reads `PASSES REVIEW`.

### Coverage of end states

The state is read after triage and fixes, on a confirming pass. "RA" is a Must Fix or Must Address finding. A loop pass (1 or 2) never ends the loop, whatever its state, and pass 3 is always a confirming one.

| # | State | Pass 1 or 2 | Pass 3 |
|---|---|---|---|
| 1 | No new RA, none open, earlier ones `Fixed` or `Acknowledged` | exit 1 | exit 1 |
| 2 | New RA, all `Fixed` | another pass | exit 3 |
| 3 | New RA, some `Fixed`, some amber `Acknowledged` or `Open` | another pass | exit 2, with the unread-fixes line |
| 4 | New ambers, none fixed, `Acknowledged` or `Open` | exit 2 | exit 2 |
| 5 | A red `Unresolved` | another pass | cap gate |
| 6 | No new RA, an earlier amber `Open` | exit 2 | exit 2 |
| 7 | New amber `Won't-Fix`, `Deferred`, `Split` or `Accepted-immutable`, none open | exit 2 only if "acknowledged" is read loosely | same |
| 8 | New red `Waived`, `Won't-Fix` or `Deferred` with a `Q-NNN`, or `Split`; no amber stands | **no exit (F1)** | **no exit, so the cap gate (F1)** |
| 9 | No new RA, but an earlier pass's red was closed as in row 8 | **no exit by the letter (F1)** | **no exit, so the cap gate (F1)** |
| 10 | An earlier fixed finding comes back and is fixed again | another pass | **exits 1 and 3 (F2)** |
| 11 | An earlier amber comes back and is `Acknowledged` | **exits 1 and 2 (F2)** | **exits 1 and 2 (F2)** |
| 12 | Only Consider items left | exit 1 | exit 1 |

`Carried` belongs to a superseded rubric; the new file's row decides, so it adds no state.

### Name-Pattern Audit

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| "Last pass's findings fixed" (exit 3) | exit title | "Clean convergence", "Ship with documented known issues" | `workflows/review-fix-loop.md:67-68` | Consistent |
| "the last pass" | term | "final confirming pass", "terminal pass" | `skills/code-review/SKILL.md:128,731-732` | Consistent; it is defined where used and means the last allowed pass |
| "stands" (exit 2) | term | "justification for why they stand", "stands with a qualifying author note" | `skills/code-review/references/rubric.md:86,230` | Consistent |
| "Fixes after the last pass" | outcome label | "Converged cleanly" | `workflows/pr-prep.md:259` | Consistent |
| "Known issues or the cap gate" | outcome label | "Cap reached" on main | `workflows/pr-prep.md` on main | Consistent |

### Findings

#### F1. A Must Fix closed by a split or by the owner's waiver meets no exit

**Severity:** Inconsistent
**Location:** `workflows/review-fix-loop.md:67-69`
**Move:** 3 (consumer contract)
**Confidence:** High
**Legibility-target:** for-author

**Evidence:**
- Exit 1: "none is open: each earlier one is fixed, or is a Must Address acknowledged with a discoverable TODO or a concrete revisit trigger"
- Exit 2: "No Must Fix items remain, but a Must Address finding stands: this pass raised it and it was acknowledged, or it is still open."
- Exit 3: "each of them is now fixed"
- Exit 2, further on: "one closed by waiver or deferral cites the owner's answer (`Q-NNN`) in its Status cell"
- `rubric.md:237`: "A 🔴 closed by anything but `Fixed`, `Split` or `Carried` needs the owner's `Q-NNN`"
- Main's exit 1: "No Must Fix items remain and every Must Address item is resolved or acknowledged"

Two sanctioned routes reach this state:
- **Early split on pass 1.** The red's row reads `Split`, and the loop "continues toward exit". No later clean pass meets exit 1, because that red is neither fixed nor an acknowledged Must Address. The loop runs to the cap gate.
- **Owner waiver.** The red cites its `Q-NNN`. At pass 3 the cap gate then asks for a decision on a finding the owner has already ruled on.

Main's exit 1 took both in, so this branch sends loops to the cap gate that did not go there before. The brief says what happens at the cap must not change. A reader may rescue exit 1 through "none is open", but the text after the colon says otherwise.

**Recommendation:** key the exits on the rubric's own closure. Two edits, with exit 3 left as it is:
- Exit 1: replace everything from ": each earlier one is fixed" to the end of that sentence with " (the [status words](../skills/code-review/references/rubric.md#status-words) say what closes a row)".
- Exit 2: replace its first sentence with "No Must Fix finding is open, but a finding ships unfixed: this pass raised it and it was closed without a fix, or it is a Must Address still open."

Rows 7, 8 and 9 then have one outcome each. The qualifying-note rule is kept by the `Acknowledged` row of that table.

#### F2. A finding that comes back meets two exits

**Severity:** Minor
**Location:** `workflows/review-fix-loop.md:67-69`
**Move:** 3 (consumer contract)
**Confidence:** Medium
**Legibility-target:** for-author

**Evidence:**
- Exit 1: "raised no new Must Fix or Must Address finding (one that a fix introduced counts as new)"
- Exit 2: "this pass raised it and it was acknowledged"
- Exit 3: "The last pass raised Must Fix or Must Address findings, each of them is now fixed"

Exit 1 counts only new findings; exits 2 and 3 count any the pass raised. A re-fire of a fixed finding is not plainly new, so rows 10 and 11 meet two exits. "Tracking convergence" asks "which exit condition ended the loop", and pr-prep has a different outcome line for each. The unread-fixes line is owed either way, so no information is lost, only the label.

**Recommendation:** widen exit 1's gloss to "(one that a fix introduced, or that came back, counts as new)".

#### F3. Exit 2 calls itself a conditional pass, which is true only while an amber is open

**Severity:** Minor
**Location:** `workflows/review-fix-loop.md:68`
**Move:** 2 (naming)
**Confidence:** High
**Legibility-target:** for-author

Precedent: `CONDITIONAL PASS` for "Zero red but amber open" used in `skills/code-review/references/rubric.md:646`

**Evidence:**
- Exit 2: "This exit, a `🟡 CONDITIONAL PASS`, needs a filled `Author note` in every open 🟡 row"
- `rubric.md:647`: "All red and amber resolved: `**Status: ✅ PASSES REVIEW**"

Exit 2 now covers ambers this pass raised and acknowledged. A rubric holding only those reads `✅ PASSES REVIEW`, so the exit's name for itself is wrong in its commonest case. The rubric's own pointer (shipping on a conditional pass is exit 2) stays true.

**Recommendation:** delete ", a `🟡 CONDITIONAL PASS`,". No test pins it.

#### F4. Step 3b relies on a next pass that the last pass does not have

**Severity:** Minor
**Location:** `workflows/pr-prep.md:181`
**Move:** 3 (consumer contract)
**Confidence:** High
**Legibility-target:** for-author

**Evidence:**
- Step 3b: "a fix made without that edit, including one after the final pass, is marked by the next pass in step 3d.2, by ID."
- `review-fix-loop.md:63`: "No pass reads the last pass's fixes, so before the loop ends on them, [...] each fixed row says so in the rubric"

The two texts give different owners for marking the same row. An author who follows step 3b leaves it for a pass that never runs, which is how 26 fixed rows once stayed open.

**Recommendation:** delete ", including one after the final pass,".

#### F5. Two guide lines still describe the ending in the old or a partial form

**Severity:** Minor
**Location:** `guides/README.md:15`, `guides/pr-review-doc-inclusion.md:35`
**Move:** 3 (documentation drift)
**Confidence:** High
**Legibility-target:** for-author

**Evidence:**
- `guides/README.md:15`: "triage by tier, fix, re-review, exit when clean."
- `guides/pr-review-doc-inclusion.md:35`: "after the review-fix loop ends** (its [exit conditions](../workflows/review-fix-loop.md#exit-conditions-iterations-13))"
- `guides/completion-signals.md:76`: "or on the cap gate's written decision?"

The README describes the quick reference this branch changed, whose exit is no longer only "when clean". The inclusion guide names the exit conditions as the only ending, while completion-signals and pr-prep's checklist also allow the cap gate.

**Recommendation:** in the README, cut "when clean". In the inclusion guide, add "or the cap gate's decision" inside the parentheses.

### Consumers checked

| Consumer | Fits? |
|---|---|
| `skills/code-review/SKILL.md`, four texts: the two links to the exit conditions, "more than one clean pass is required, which the exit rule does not", and "The terminal pass never short-circuits" | Yes. A last pass that is always a confirming one is what the last of these relies on |
| `SKILL.md`, `Loop closed at` "when it is clean" | Yes, unchanged. A loop that ends on exit 3 has no such line, so a send-back takes the cap decision, the safe direction |
| `rubric.md:646`, "review-fix-loop's exit 2" | Yes; the number is kept |
| `chat-synthesis.md`, next-action rule 5 | Competing advice, already deferred as rubric row C6 |
| `skills/dev-cycle/SKILL.md` | Yes; it states no exit rule |
| `scripts/build-loop.sh`, `loop_prompt`: `--loop-pass` "on every pass but the final confirming one" | Yes |
| `scripts/build-loop.sh`, `loop_prompt`: ready marker "once the review-fix loop is clean" | Already acknowledged as rubric row A4 |
| `guides/pr-prep-quick-ref.md`, `guides/completion-signals.md` | Yes |
| `test/skills/*.bats` that pin the heading and anchor | Yes; the heading is unchanged |

### What Looks Good

- The pass 1 findings on this text are gone: limits stand once above the list, a granted bound is covered, and Consider items no longer select an exit.
- pr-prep's outcome lines cover each ending, and say to use two lines when a last pass has both unread fixes and known issues.
- The step 3d rider agrees with the skill's Fact-Check Gate, which takes **Continue** in a run with no user.

### Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---|---|---|---|
| F1 | A split or waived Must Fix meets no exit | Inconsistent | `workflows/review-fix-loop.md:67-69` | High |
| F2 | A finding that comes back meets two exits | Minor | `workflows/review-fix-loop.md:67-69` | Medium |
| F3 | Exit 2 calls itself a conditional pass | Minor | `workflows/review-fix-loop.md:68` | High |
| F4 | Step 3b relies on a next pass after the last | Minor | `workflows/pr-prep.md:181` | High |
| F5 | Two guide lines give the old or a partial ending | Minor | `guides/README.md:15`, `guides/pr-review-doc-inclusion.md:35` | High |

### Overall Assessment

The contract is consistent with its consumers and delivers the owner's rule. F1 is the one to fix before landing: the exits list two ways to close a finding where the rubric has more, and the gap changes when a loop reaches the cap gate. All five fixes are small edits or deletions and need no new rule.

## Goal-Alignment Note

- **Success criterion:** a report saved to docs/reviews/api-consistency-review-2026-12-23-one-clean-pass-ends-loop.md in the worktree (replace the pass 1 report there), structured per the api-consistency-reviewer skill.
- **Answered:** whether every consumer still fits (yes, except F4 and F5 and the already recorded A4 and C6); whether each end state of passes 1, 2 and 3 has exactly one outcome for every status word (no: F1 and F2); whether terms match their use elsewhere (yes, except F3).
- **Out of scope:** the owner's choice itself; the cap, split and drift rules; test quality, including the test name the fact-check flagged; the loop's own records; edits to `skills/` and `scripts/`.
- **Escalate:** nothing needs the owner if F1 is fixed as recommended, since that restores what main did at the cap. Landing without it would change cap behaviour, which the brief forbids.
- **Decisions I made:** I rated F1 Inconsistent and not Breaking, because "none is open" lets a careful reader reach the right exit in the split case, and the wrong outcome is an extra gate, not an unsafe merge. I judged by reading only; no loop was run and no test was run.
