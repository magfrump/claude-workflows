Commit: aeeb02ee

# Security Review — research/single-live-option-entries (drafted `Open points` line, last confirming pass)

**Scope:** `git diff 48f27327...aeeb02ee`: `docs/working/research-2026-12-22-single-live-option-entries.md`, read whole. Focus is the draft block (lines 204-247), its three clauses (251-253) and the test it encodes (90-102).
**Date:** 2026-12-21
**Commit:** aeeb02ee
**Based on:** `fcsum3.md` (three fact-check replicates), the b16bad91 rubric and the pass-2 security report

No executable, gate or skill file changes. Severities rate what the draft would do once copied into `skills/dev-cycle/SKILL.md`. There is one Medium finding and one Low. Both would change what a cycle writes, and both are short wording fixes.

## Trust Boundary Map

```
B1 (new): [loop-written stamp, commits, marker, rubric rows] → [cycle applies the seven-point test] → [`Open points` line]
B2 (new): [gate deny lines, policy, brief, cycle record]     → [cycle picks REASON]                 → [claim about why the owner is asked]
B3 (new): [`Open points` line]                               → [copied into the final message]      → [owner answers, possibly a batch `[1]`]
B4:       [owner's `[1]`]                                    → [`--check-answer` / `approval`]      → [merge to main]
```

```
S1: rubric `Commit:` stamp — runtime-mutable (loop-written) — UNTRUSTED for "nothing unreviewed"; hex- and ancestor-checked
S2: marker body            — runtime-mutable (loop-written) — UNTRUSTED for "no limit"; usable when attributed
S3: rubric row statuses    — runtime-mutable (loop-written) — trusted as a list of admitted defects; UNTRUSTED as proof there are none
S4: branch commit graph    — runtime-mutable (loop-written) — content trusted; the git filter decides what is seen
S5: gate lines             — computed by the image's gate   — trusted for what they print; `clean` means "rows closed", not "nothing wrong"
S6: owner answers on main  — runtime-mutable, owner-written — trusted when read from the default branch
S7: the cycle's judgment   — model output                   — advisory only (H4)
```

Loop-written records feed a summary placed above the options table. B4 is unchanged, so nothing merges without an answer. The remaining risk is informed approval: "none", or silence, where the record holds something.

## Status of the earlier security rows

| Row | Verdict | Basis |
|---|---|---|
| A19, own-side conflicts | **Fixed** | I ran the drafted commands in a scratch repo. With `--sparse`, the merges command listed the file for an own-side conflict, for an extra edit inside a clean merge, and for an `-s ours` merge that dropped main's file. |
| A19, side branches | **Partly fixed** | The draft names them (217-218), but no drafted command shows one. A clean side-branch merge printed nothing in either log. This is fact-check G2, so I do not raise it again. An octopus merge of two side branches also printed nothing and exited 0. Suggested check: for each `--first-parent --merges` commit, run `merge-base --is-ancestor` on every parent after the first, against the default branch. |
| A20, "not checked" in the final message | **Fixed** | Line 253: "with their open points and anything not checked, if any". A docs-only `none` still drops out (Finding 2). |
| A21, limits the marker omits | **Partly fixed** | Deferred and Won't-Fix rows are now read, and an empty marker is stated. `Acknowledged` rows are still not read (Finding 1). |
| C8, settled points | **Fixed** | Lines 231-235 give the settled form with ID, option and PATH:LINE, and keep "none that the record shows" for entries with nothing settled. |
| C9, scripts under `docs/working/` | **Fixed** | Line 218 now says "a file", not "a document". |

## Findings

#### 1. The "limit" point skips `Acknowledged` rows, where standing security defects are recorded

**Severity:** Medium
**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:222-225` (draft), `:97` (test table)
**Boundary:** B1 (S3, S5)
**Move:** #11 enumerate bypasses; #5 invert the model
**Confidence:** High on the mechanism, with a real case; Medium on how often it ends in a wrong "none"
**Legibility-target:** for-author

Evidence, the draft:
> marker ("the loop says ..."), a Deferred or Won't-Fix row of the rubric or the entry's own text

Evidence, `skills/code-review/references/rubric.md:224`:
> | `Acknowledged` | 🟡, 🟢 | stands with a [qualifying author note](#qualifying-author-note) | the note |

`Acknowledged` is the rubric's word for an amber or green finding that still stands. The gate counts an amber with that status and a qualifying note as closed, so it prints `clean ... none open`. The draft lists only two of the statuses that leave a defect in place. `Split` ("moved to another unit") is also missing.

**Real case: Q-485**, the answers-file range reader, which is approval-reading gate code. Its rubric at e6db26903d13 has no Deferred or Won't-Fix row. It has two `Acknowledged` rows rated Security, Medium:
- A3: "A wrong digit in a well-formed range (`Q-453..469` for `Q-463..469`) answers every older open entry it then spans, of any route, up to the 20-entry width".
- A10: "An exception or correction that names an entry but is not next to its range is not seen, and the range's option stands for that entry".

Neither the marker body nor the Q-485 entry mentions either limit (I read the marker and searched the entry). The entry's review line says "1 red and 26 amber rows, none open". The doc's own table lists Q-485 as "unreviewed" only, with no "limit".

Under the draft, Q-485 is flagged only because its last fix came after the last pass. Had that fix been reviewed, the line could read "none that the record shows". The owner would then approve a reader that can record approvals they never gave, with nothing on the entry saying so. The falsifier would miss it too, because it reruns only the unreviewed-code commands.

This needs only an honest loop following the rubric's own vocabulary, so S1 does not put it out of scope. Q-487 has further rows of this kind, such as A10 (hooks that are not recorded) and A32.

**Recommendation:** Change the source from two named statuses to a rule by effect: "a rubric row that leaves the defect in place (`Acknowledged`, `Deferred`, `Won't-Fix`, `Split`, `Waived`, or an open 🟢 row)". The existing filter ("not a flaw only in a commit message, a review record or a comment") keeps most noise out. Change line 97 to match, add "limit" to Q-485's table row, and recheck the counts that depend on it (the label combinations). Have the planned bats case pin `Acknowledged`.

#### 2. A docs-only branch with no review record loses its mark in the final message

**Severity:** Low
**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:219-220`, against `:253`
**Boundary:** B3
**Move:** #3 check the error path
**Confidence:** High on the text gap; Low on frequency (I found no docs-only `none` case among the 26 entries)
**Legibility-target:** for-author

Evidence:
> STAMP: skip this point, and for the docs-only `none` write "docs only, with no review record";

> "(merge entries marked, with their open points and anything not checked, if any; …"

This came in with the last edit. At b16bad91 a missing STAMP read as "not checked". It is now a skipped point with its own phrase, which is neither an open point nor "not checked", so the final-message clause does not carry it. "Docs only" includes `docs/constraints.md` and `docs/decisions/`, which the review brief and later gates rely on. Such a change, with no review at all, would appear unmarked beside the offer to answer several entries with one `[1]`. The entry itself still says it. Fact-check G3 covers the two competing WHAT texts for this case, but not the final message.

I rate this Low, below the Medium floor, because the entry and its `How it was reviewed` line both state the fact. Nothing is hidden from an owner who opens the entry.

**Recommendation:** Make it a point: for the docs-only `none`, WHAT is "no review record, docs only ([3])". That settles G3 and brings it under the final-message clause with no further text.

## Untested bypass candidates

- **A valid STAMP that covers less than a full pass** (skipped critics, fact-check only). The doc discloses this at line 111.
- **"Removes or loosens" missed by the cycle.** It is a judgment point with no source that could read "not checked". Fact-check G5 (Q-353 read as settling it) is a related route.
- **Several rubrics on one branch.** "The newest rubric the gate read" may cover a narrower scope than the branch. Q-487's branch carries several rubric files. I did not test which one a cycle would pick.
- **`<!--` inside the line.** The Rules' "a cell or line holding `<!--` is replaced" appears to cover it. Not run.

## Endorsement Claims

- **Claim:** With `--sparse`, the drafted merges command lists a file whose conflict was settled by keeping the branch's own side.
  **Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:215-217`
  **Evidence:** executed
  **Verified:** scratch repo, git 2.39.5, with the draft's PATHS and signature pin.
  **Not verified:** the same run on d6395450 in this pass.
  **route: code-fact-check**
- **Claim:** The drafted no-merges command lists the late commits the doc names for Q-450, Q-453, Q-462, Q-485, Q-488 and Q-490.
  **Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:213-214`
  **Evidence:** executed
  **Verified:** ran it from each branch's rubric STAMP to its tip (adc3f68e, 0e48fbcd, 43d30b21, aa7838c0, 6cfd5a3d, 333e29d8).
  **Not verified:** the document-rule runs for Q-442, Q-466, Q-467 and Q-470.
  **route: code-fact-check**
- **Claim:** The draft requires a gate line for this TIP before the line may say a gate rule holds a path.
  **Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:244-245`
  **Evidence:** read-static
  **Verified:** the wording, and that `deny` lines come first in REASON.
  **Not verified:** that a cycle follows it; the planned bats case would pin the text only.

**Primitive sweep:** no dangerous primitives in scope. The draft's git calls take a STAMP that must be hex and an ancestor of TIP, and fixed pathspecs. A custom merge driver running under `--remerge-diff` is the owner's setup by the skill's Rules, and a planted one is out of scope (constraints S1).

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| 1 | `Acknowledged` rows skipped by the "limit" point | Medium | B1 | research doc `:222-225`, `:97` | High |
| 2 | Docs-only branch with no review record unmarked in the final message | Low | B3 | research doc `:219-220`, `:253` | High (text), Low (frequency) |

## Overall Assessment

The design is sound: the line is advisory, removes no option, and leaves the gate alone. The last edit closed A19's own-side case, A20, C8 and C9. A21 is only partly closed, and that is the most important thing to fix: the draft trusts two status words while the rubric records standing defects under others, and Q-485 shows the result on approval-reading code. Both fixes are a phrase each in the draft, with no structural change. Merging this research doc changes no behaviour. The wording should be corrected before the follow-up unit copies it. Beyond these two there are no findings within the paths read; endorsement claims marked for routing are pending execution verification.

## Goal-Alignment Note

- **Success criterion:** "a security review structured per the skill, each finding with severity, location, verbatim evidence, confidence and a specific recommendation."
- **Answered:** A20, C8 and C9 are fixed. A19 is fixed except for side branches (already G2). A21 is partly fixed. There are two new findings.
- **Out of scope:** fact-check rows G1 to G6, except where a security consequence was not stated there; hostile loops (S1).
- **Escalate:** nothing needs the owner. Finding 1 should be fixed in the draft text before the build unit uses it.
- **Decisions I made:** rated Finding 1 Medium although nothing merges today, because it names a concrete mechanism with a real entry behind it.
