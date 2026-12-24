Commit: dd2a8ba3

# API Consistency Review: docs/one-clean-pass-ends-loop (pass 3, confirming, the last)

**Scope:** `git diff main...HEAD` at dd2a8ba3. The public surface is the exit conditions in `workflows/review-fix-loop.md` (anchor, numbers, terms) and the outcome lines in `workflows/pr-prep.md`.
**Date:** 2026-12-23
**Based on:** the three fact-check runs of this pass, as summarised in the shared review block

**Result:** no Breaking finding, 1 Inconsistent, 2 Minor, 1 Informational. For Must Fix and Must Address findings, every end state of passes 1, 2 and 3 has one outcome and one outcome line. The one overlap comes from Consider items (F1).

### Baseline Conventions

- **One owner per rule.** `review-fix-loop.md:8`: "Each rule is stated in one place; the others link to it."
- **Closure is by status word.** `skills/code-review/references/rubric.md`, "Status words", says what closes a row at each tier.
- **Tiers are named where a rule depends on them.** Exits 1 and 3 and pr-prep's outcome lines all say "Must Fix" or "Must Address".
- **Two kinds of pass.** Loop passes carry `--loop-pass`; the confirming pass runs without it over the full branch.

### Coverage of end states

The state is read after triage and fixes. "RA" is a Must Fix or Must Address finding. A pass run with `--loop-pass` never ends the loop, so the "Pass 1 or 2" column assumes a confirming pass. Pass 3 is always one.

| # | State | Pass 1 or 2 | Pass 3 | Outcome line |
|---|---|---|---|---|
| 1 | No new RA, none open, however earlier ones were closed | exit 1 | exit 1 | Converged cleanly |
| 2 | New RA, all `Fixed`, none older open | another pass | exit 3 | Last pass's findings fixed, and the unread-fixes line |
| 3 | New RA, some `Fixed`, the rest closed another way or an amber left open | another pass | exit 2 | Known issues, and the unread-fixes line |
| 4 | New RA, none fixed, each closed another way or an amber left open | exit 2 | exit 2 | Known issues |
| 5 | No new RA, an earlier amber still open | exit 2 | exit 2 | Known issues |
| 6 | No new RA, an earlier open one fixed after this pass | another pass | exit 1 | Converged cleanly, and the unread-fixes line |
| 7 | A red still open | another pass | cap gate | The cap gate's summary |
| 8 | A finding that came back | as new: rows 2 to 4 | as new: rows 2 to 4 | as those rows |
| 9 | A re-raised finding the override log settled as `Won't-Fix` or `Accepted-immutable` | filtered before triage, so row 1 | same | Converged cleanly |
| 10 | Row 1 or 2, plus a Consider item this pass raised and closed unfixed | **exits 1 and 2 (F1)** | **exits 1 and 2, or 3 and 2 (F1)** | **two (F1)** |

`Carried` belongs to a superseded rubric; the new file's row decides, so it adds no state.

### Name-Pattern Audit

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| "Last pass's findings fixed" | exit title and outcome label | "Clean convergence", "Ship with documented known issues" | `workflows/review-fix-loop.md:67-68` | Consistent; the same words in both files |
| "the last pass" / "last allowed pass" | term | "final confirming pass", "terminal pass" | `skills/code-review/SKILL.md:128,732` | Consistent; defined where used, as the third or the last of a granted bound |
| "ships unfixed" (exit 2) | term | `Waived`: "ships unfixed" | `skills/code-review/references/rubric.md:232` | Consistent as a term; its tier is missing (F1) |
| "Known issues or the cap gate" | outcome label | "Cap reached" | `workflows/pr-prep.md` on main | Consistent |
| "No pass read the fixes to ..." | outcome line | "M Must Fix resolved, K Must Address acknowledged" | `workflows/pr-prep.md:259` | Consistent; same letters and order |

### Findings

#### F1. Exit 2 names no tier, so a Consider item can select it beside exit 1 or 3

**Severity:** Inconsistent
**Location:** `workflows/review-fix-loop.md:68`
**Move:** 3 (consumer contract)
**Confidence:** High
**Legibility-target:** for-author

**Evidence:**
- Exit 2: "No Must Fix finding is open, but a finding ships unfixed: this pass raised it and its row was closed without a fix, or it is a Must Address still open."
- Exit 1: "The pass raised no new Must Fix or Must Address finding [...] and none is open"
- Line 71: "Consider items never hold the loop; document any that remain as exit 2 documents its findings."

A clean pass that raises one Consider item and closes it as `Won't-Fix` meets exits 1 and 2, which have different outcome lines. Either way the loop ends, so the harm is a wrong label in the record "Tracking convergence" asks for. All three fact-check runs found the same.

**Recommendation:** name the tier in exit 2: "but a Must Fix or Must Address finding ships unfixed:". It is the shortest fix and needs no definition; the pin on that sentence in `test/skills/review-fix-discipline.bats` changes with it. The planned sentence defining "finding" also works if it covers only the numbered exits: the paragraph above them also uses the word for the drift check's findings.

#### F2. The checklist lists only Must Address findings as shipping unfixed

**Severity:** Minor
**Location:** `workflows/pr-prep.md:267`
**Move:** 7 (asymmetry)
**Confidence:** High
**Legibility-target:** for-author

**Evidence:**
- Checklist: "Every Must Address finding that ships unfixed is listed in the PR description, with the TODO, revisit trigger or reference its rubric status word calls for"
- `rubric.md:232`: "`Waived` | 🔴 | ships unfixed | the owner's `Q-NNN`"
- Exit 2: "Document each one in the PR description's "Areas of uncertainty" section"

A red the owner waived on the last pass is documented through exit 2. One waived on an earlier pass ends on exit 1, where nothing asks for it to be listed, so the person merging sees "converged" and no mention of it. Main's checklist had the same gap, but this branch rewrote the line around "ships unfixed", the rubric's own words for a waived red.

**Recommendation:** "Every Must Fix or Must Address finding that ships unfixed". The rest of the line already covers the `Q-NNN`, as the reference the status word calls for.

#### F3. The known-issues outcome line omits the iteration count

**Severity:** Minor
**Location:** `workflows/pr-prep.md:261`
**Move:** 7 (asymmetry)
**Confidence:** High
**Legibility-target:** for-author

**Evidence:**
- `pr-prep.md:259`: "`Review converged in N iterations; [...]`"
- `pr-prep.md:260`: "`Review ended on its last allowed pass, iteration N.`"
- `pr-prep.md:261`: "the known issues or the escalation summary, per review-fix-loop.md."
- `review-fix-loop.md:119`: "Note in the PR description or commit message which exit condition ended the loop (and in how many iterations)"

Exit 2 is the only exit whose outcome line does not give what "Tracking convergence" asks for. The escalation template has its own count ("Iterations (N completed)").

**Recommendation:** "the known issues and the iteration count, or the escalation summary, per review-fix-loop.md."

#### F4. The parallel-worktrees workflow still says an item merges "as soon as it is clean"

**Severity:** Informational
**Location:** `workflows/parallel-worktrees.md:56`
**Move:** 3 (documentation drift)
**Confidence:** Medium
**Legibility-target:** for-orchestrator-synthesis

**Evidence:** "Each one runs its own `pr-prep` — review-fix loop, iteration cap and all — and merges as soon as it is clean:"

An item that ends on exit 2 or 3 may merge too. The sentence sends the reader to pr-prep, which decides, so nobody is led to a wrong merge. The branch does not touch this file, and the global instructions, which are out of scope, use the same words.

**Recommendation:** no change here. Add it to the research doc's "For the dev cycle" item 2, which already covers the same word in the loop prompt.

### Consumers checked

| Consumer | Fits? |
|---|---|
| `skills/code-review/SKILL.md`: both links to the exit conditions; "more than one clean pass is required, which the exit rule does not"; "The terminal pass never short-circuits" | Yes |
| `SKILL.md:129`, `Loop closed at` "when it is clean" | Yes, unchanged. A loop that ends on exit 3 has no such line, so a later send-back takes the cap decision, the safe direction |
| `rubric.md:646`, "review-fix-loop's exit 2, which says what each open row needs" | Yes; the number and the content are kept |
| `rubric.md`, "Status words" | Yes; exits 1 and 2 now rely on it, and each word gives one outcome |
| `chat-synthesis.md`, next-action rule 5 | Competing advice, already deferred (rubric row C6) |
| `skills/dev-cycle/SKILL.md` | Yes; it neither states an exit rule nor reads an outcome line |
| `scripts/build-loop.sh`, `loop_prompt`: `--loop-pass` "on every pass but the final confirming one" | Yes |
| `scripts/build-loop.sh`, `loop_prompt`: ready "once the review-fix loop is clean" | Already acknowledged (rubric row A4) |
| `guides/README.md`, `guides/pr-prep-quick-ref.md`, `guides/completion-signals.md`, `guides/pr-review-doc-inclusion.md` | Yes |
| `test/skills/*.bats` that pin the heading and anchor | Yes; read, not run |

### What Looks Good

- The exits rely on the rubric's status words instead of a second list, so waived and split findings have an outcome.
- "Came back, counts as new" agrees with the override-log filter: settled findings are removed before triage and do not reach the exits.
- The unread-fixes line sits beside any outcome, so it covers rows 2, 3 and 6 without extra outcomes.
- The heading, its anchor and exit numbers 1 and 2 are unchanged.

### Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---|---|---|---|
| F1 | Exit 2 names no tier | Inconsistent | `workflows/review-fix-loop.md:68` | High |
| F2 | Checklist omits a waived Must Fix | Minor | `workflows/pr-prep.md:267` | High |
| F3 | Known-issues line has no iteration count | Minor | `workflows/pr-prep.md:261` | High |
| F4 | "Merges as soon as it is clean" | Informational | `workflows/parallel-worktrees.md:56` | Medium |

### Overall Assessment

The contract is consistent with its consumers and states the owner's rule once. F1 to F3 are edits of a few words in place, and none changes when a loop ends. F1 should be fixed before landing, because one outcome per end state is what this branch sets out to give.

## Goal-Alignment Note

- **Success criterion:** a report saved to docs/reviews/api-consistency-review-2026-12-23-one-clean-pass-ends-loop.md in the worktree (replace the pass 2 report there), structured per the api-consistency-reviewer skill.
- **Answered:** whether every consumer still fits (yes, apart from F4 and the recorded A4 and C6); whether each end state has one outcome and one outcome line (yes for Must Fix and Must Address findings, no when a Consider item is closed unfixed: F1); whether terms match their use elsewhere (yes).
- **Out of scope:** the owner's choice; the cap, split and drift rules; test coverage; the loop's own records; edits to `skills/`, `scripts/` and the global instructions.
- **Escalate:** nothing needs the owner.
- **Decisions I made:** I rated F1 Inconsistent because it breaks the property the branch promises, though its effect is a wrong label. I judged by reading only; no test or loop was run.
