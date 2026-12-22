Commit: a4b6d300

# Security Review — research/single-live-option-entries (drafted `Your call` line)

**Scope:** `git diff 48f27327...a4b6d300`: `docs/working/research-2026-12-22-single-live-option-entries.md` (323 lines), read whole. Main target: the step 7 draft (lines 195-229) and the test it encodes (lines 84-109).
**Date:** 2026-12-21
**Commit:** a4b6d300
**Based on:** `fcsum1.md` (fact-check pass 1). Its rows are not re-reported.

This branch changes no executable, gate or skill file. Severities rate what the drafted text would do once copied into `skills/dev-cycle/SKILL.md`. The text can be fixed here, before the follow-up unit copies it.

## Trust Boundary Map

```
B1 (new): [loop-written rubric `Commit:` line, commits, marker body] → [cycle applies the six-point test] → [`Your call` line near the top of a merge entry]
B2 (new): [gate path/deny lines, brief policy, floor rules]           → [cycle picks REASON]              → [claim about which gate rule holds the branch]
B3 (new): [`Your call` line]                                          → [copied into the final message]   → [owner answers, possibly a batch `[1]`]
B4:       [owner's `[1]`]                                             → [`--check-answer` / `approval`]   → [merge to main]
```

```
S1: rubric `Commit:` stamp         — request-time (loop-written)   — UNTRUSTED for the "nothing unreviewed" claim and for shell arguments; fine as a pointer
S2: marker body                    — request-time (loop-written)   — UNTRUSTED for "no pick, no defect"; usable when attributed to the loop
S3: branch commit graph            — request-time (loop-written)   — trusted as to content; the chosen git filter decides what is seen
S4: `--check` rubric/path/deny lines — computed by the image's gate — trusted for what they print; for a review brief they carry no floor verdict
S5: owner answers on main          — runtime-mutable, owner-written — trusted when read from the default branch
S6: the cycle's own judgment       — model output                  — advisory only (H4)
```

Loop-written text now feeds a summary that sits above the table. The gate (B4) is unchanged, so nothing can merge without an answer. The risk is an informed-approval failure: "none that the record shows" printed when the record does show something.

## Findings

#### 1. "Code changed after the last review pass" is blind to hand-resolved merge conflicts and to merged side branches

**Severity:** Medium
**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:204-207` (draft); `:91` (test); `:278` (gotcha)
**Boundary:** B1 (S3)
**Move:** #11 enumerate bypasses; #3 error path
**Confidence:** High on the mechanism (executed). Medium on frequency: none of the entries I checked had it.
**Legibility-target:** for-author

Evidence:
> `log --first-parent --no-merges --format=%h STAMP..TIP -- ':(top)' ':(top,exclude)docs/'` lists a commit

The doc knows part of this (line 278: "That leaves out conflict resolutions made inside a merge commit."). The gap reaches neither the draft nor the "Where it would be wrong" list.

In a scratch repo I resolved a conflict in `gate.sh` with content from neither side, after STAMP. The drafted command printed nothing and exited 0. A `fix:` commit on a side branch merged with `--no-ff` also printed nothing.

This happens on an honest path. The auto send-back makes a loop merge main in after its final review. `workflows/review-fix-loop.md:47` covers conflicts outside `docs/` only by saying the merge "stand[s] as an uncounted pass". Q-487's branch had such a conflict in `scripts/lib/dev-cycle-read.sh` (fe2dd03c). That one was reviewed only because another pass followed.

Real entries: for every after-STAMP merge I found (Q-453, 470, 477, 480, 485), `--remerge-diff` showed no hand resolution outside `docs/`. So no past verdict changes.

**Recommendation:** Add a second command to the bullet: `log --first-parent --merges --remerge-diff --format=%h STAMP..TIP` over the same paths. Any diff output is a point ([3]). Any merged parent that is not on main counts as unreviewed code. If the author prefers not to add it, the line must say "merges after the last pass not checked" whenever one exists.

#### 2. Excluding all of `docs/` lets unreviewed changes to a unit's whole deliverable, or to a hard constraint, read "none"

**Severity:** Medium
**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:202-207`, `:91`, `:99`
**Boundary:** B1 (S3, S4)
**Move:** #5 invert the model; #11
**Confidence:** High (executed on real branches)
**Legibility-target:** for-author

Evidence: the pathspec `':(top,exclude)docs/'`, and line 99, "The test finds nothing open on 7 entries (Q-442, Q-460, Q-465, Q-466, …)".

- **Q-466 is a real miss among those seven.**
  - Its last review was at 009ad132. Then 0851751c, "final review pass fixes; re-runnable harness made safe", changed 36 lines in and 24 out of `docs/working/research-2026-12-15-permission-premises-retest.md`, which is the unit's deliverable.
  - The added lines include harness shell such as `rm -rf -- "$OUT" && mkdir -p -- "$OUT" || exit 1`.
  - The marker says "5 amber, all fixed in 0851751c". The rule still yields "none".
- **Q-467 has the same shape.** ca8b060c changed 21 lines in and 14 out after the final pass. The doc's table lists only "not undone by a revert" for it.
- **`docs/` also holds files the floor treats as authority:** `docs/constraints.md` (quoted in every loop prompt), `docs/dev-cycle.md` (which holds the `Self-merge never:` line), `docs/decisions/` and `docs/failure-patterns.md`. A docs-only branch editing any of them gets the gate line "none: … changes only docs/, so no rubric is needed". That is not one of the draft's points. In my probe, changing `docs/constraints.md` from "closed" to "open" after STAMP listed nothing.

**Recommendation:** Exclude only the review bookkeeping (`docs/reviews/` and the unit's own brief), and keep every other `docs/` path in. For a docs-only branch with no rubric that touches a floor path, name the point "no review record for a change to PATH" ([3]). Then re-run criterion 2 and correct the "7 of 26" and "agrees on all 7" statements.

#### 3. REASON can tell the owner "no gate rule holds these paths" when the gate has just refused one

**Severity:** Medium
**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:216-222`
**Boundary:** B2 (S4, S6)
**Move:** #5 invert the model (uncovered cases default to the reassuring branch)
**Confidence:** High on the uncovered cases (read in code). Medium that a cycle would follow the text literally, since the deny lines sit lower in the entry.
**Legibility-target:** for-author

Evidence:
> When no rule holds a path and the brief gives no such sentence, REASON is "the brief chose review: WHY; no gate rule holds these paths".

The list before that sentence covers floor classes and never globs only. A merge entry is also filed when a **self-merge** brief's paths are refused (`skills/dev-cycle/SKILL.md`, step 7, "falls through to review"). `srules` in `scripts/build-loop.sh` refuses for more reasons:
> `DENY="neither listed in the brief's Paths: line nor one of its own files"`

It also refuses for a malformed `Paths:` line, and symlinks and gitlinks are the caller's mode rule. None of these is in REASON's list.

So a loop that strayed outside its brief's allowed paths falls to the last branch. The entry would then say the brief chose review (it chose self-merge) and that no gate rule holds the paths (one just did). No point flags it either, unless the marker volunteers "a departure from the brief".

The second half of the problem is that the claim has no source. For a review brief the gate never runs those rules (`scripts/build-loop.sh:1902`: `[[ "$pol" != self-merge || "$AUTH" == approved ]] || sm=1`). `--check` therefore prints no floor verdict, and REASON is the model's assertion about gate behaviour. That is how the false floor claims in Q-490 and Q-491 arose. The doc checked them with appendix command D, but the draft does not carry D.

**Recommendation:**
- When the gate printed `deny` lines, REASON quotes them. A path outside the brief's `Paths:` line, or a `(symlink)`/`(gitlink)` line, becomes a point of its own ([3]).
- Otherwise REASON says only what the brief says.
- Drop "no gate rule holds these paths" unless the `floor` check was run for this tip.

#### 4. The final-message clause builds the batch-approval block the doc rejects

**Severity:** Medium
**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:229` against `:189`
**Boundary:** B3
**Move:** #1 trace the boundary to its sink
**Confidence:** High on the contradiction; Medium on the behavioural effect
**Legibility-target:** for-author

Evidence, line 229:
> Step 10, final message, after "a plain line on what each asks": "(a merge entry's: its `**Your call:**` line)".

Line 189:
> The final message keeps its batch block unchanged, because a block of only "none" entries would invite approving them unread.

In `skills/dev-cycle/SKILL.md` that phrase sits in the same sentence that offers several entries "as one block, offered as `Q-235..237: [1]`". With the clause, each merge entry's plain line becomes its `Your call` line. For the "none" kind that is "none that the record shows; you are asked because …", printed next to a one-line batch approval.

It also replaces the statement of **what would merge**, since `Your call` never names the change. That is the cost line 109 names: "approves unread something they would have stopped".

**Recommendation:** Drop the clause. Or word it as an addition: the plain line on what merges stays, and the `Your call` line is appended only when it names a point.

#### 5. A silent or skipped marker reads as "none", and loop claims reach the line unattributed

**Severity:** Medium
**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:208-209`, `:214-216`
**Boundary:** B1 (S2)
**Move:** #2 implicit sanitization assumption; #3 error path
**Confidence:** Medium
**Legibility-target:** for-author

Evidence:
> the marker names a pick, a departure from the brief, or a defect or residual it leaves

> A point that could not be read (a rubric with no STAMP, a failed git call) is named as "not checked: WHY".

- Step 7 lets a merge go ahead when the marker cannot be used: "A skip is recorded, and the merge goes ahead." The draft's two examples of "could not be read" are both git-side, so a `--marker` skip can be taken as no pick. That is the FP-184 shape the doc warns about at line 275. An empty ready-marker body is also valid (`scripts/build-loop.sh` header, "ready marker's body may be empty").
- "None that the record shows" does not tell the owner that part of the record is the loop's own account. `How it was reviewed` handles the same issue explicitly: "the loop's own count, not checked".
- The "settled by an owner answer" exemption gives no source rule. The existing Rules require the answer to be on the default branch, "never a loop's branch or marker". The exemption removes a point, so it should repeat that limit.

**Recommendation:**
- Add "a `--marker` skip" to the "not checked" examples.
- Attribute marker-derived points ("the loop says …"). When the marker body is empty, say "the loop named no pick or defect".
- Write "an owner answer on the default branch, never one a marker or the loop's branch reports".

#### 6. STAMP is used without the validation its sibling consumer applies

**Severity:** Low
**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:204-206`, `:321`
**Boundary:** B1 (S1)
**Move:** #2; #12
**Confidence:** Medium
**Legibility-target:** for-author

The known caveat covers a wrong but valid stamp. This finding is about a malformed one. The draft puts loop-written text straight into `STAMP..TIP`. `workflows/review-fix-loop.md` guards the same field:
> `case $REVIEWED in ''|*[!0-9a-f]*) exit 1 ;; esac   # a sha, never a ref such as HEAD`

`skills/code-review/SKILL.md` also requires the stamp to be an ancestor. Without both checks, an honest `Commit: abc1234 (after fixes)` or a ref name gives a wrong range or stray shell words. Rated Low because most malformed values fail loudly or list too much. A deliberately crafted stamp is out of scope (constraints S1).

**Recommendation:** "STAMP must be hex only and an ancestor of TIP (`merge-base --is-ancestor`); otherwise the point reads 'not checked'."

#### 7. Quoted owner answers would sit in running text, against the Rules' placement rule

**Severity:** Informational
**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:214`
**Boundary:** B4 (S5)
**Move:** #7 serialization boundary
**Confidence:** High
**Legibility-target:** for-author

`skills/dev-cycle/SKILL.md` says: "Loop text and quoted owner words sit in table cells or on `> ` lines, never at column 0; a cell or line holding `<!--` is replaced". The draft puts "that answer quoted with its PATH:LINE" in the `Your call` paragraph, where wrapping can start a line with `Q-NNN: [2]`.

I tested an entry body holding wrapped lines `Q-484: [2] …` and `Q-500: [1]` (its own ID). `--check-answer` still printed `open Q-500`, so there is no false approval today.

**Recommendation:** Cite the answer's ID, option and PATH:LINE in words inside the line, and put any verbatim quote on a `> ` line.

## Untested bypass candidates

- **A STAMP from a pass that skipped its critics.** Per `skills/code-review/SKILL.md`, a `--loop-pass` that short-circuits still rewrites `Commit:` to HEAD. A branch that ends on one, with no `Loop closed at` line, could read as fully reviewed. I traced the text and looked for no real branch that ended so. A cheap addition: name a missing `Loop closed at` line.
- **Several live rubrics on one branch** (Q-487 has three). "The newest rubric the gate read" may be ambiguous when two share a date. Not exercised.
- **"Removes or loosens" missed by the cycle's reading of a diff.** This is a pure judgment point with no re-checkable input.

## Endorsement Claims

- **Claim:** For the two entry shapes tested, the drafted line does not turn an open merge entry into an answered one.
  **Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:261`
  **Evidence:** executed
  **Verified:** `scripts/dev-cycle.sh --check-answer Q-500 Q-484` in a scratch repo, with and without a wrapped `Q-500: [1]` body line, printed `open Q-500` both times.
  **Not verified:** the same shapes through `--approved` in `scripts/build-loop.sh`, and through a range line in an answers file.
  **route: code-fact-check**
- **Claim:** For after-STAMP merges on the branches of Q-453, 470, 477, 480 and 485, `git show --remerge-diff` lists no path outside `docs/`.
  **Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:278`
  **Evidence:** executed
  **Verified:** ran it on each first-parent merge in STAMP..TIP for those tips.
  **Not verified:** Q-468, whose stamp my script did not resolve.
  **route: code-fact-check**
- **Claim:** The draft contains an instruction against the wordings "nothing to decide" and "safe".
  **Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:222-223`
  **Evidence:** read-static
  **Verified:** read the sentence in the draft block.
  **Not verified:** the bats case that would pin it, which is not written yet.

## Primitive sweep

```
Primitive: git command built from loop-written text
| Call site | Source | Guard | Disposition |
|---|---|---|---|
| draft :204-205 `log … STAMP..TIP` | S1, S3 | none on STAMP | Findings 1, 2, 6 |
| draft :206-207 `show --shortstat` of listed commits | S3 (git's own output) | hashes printed by git | cleared: no loop text in the argument |
| appendix C :321 `git show TIP:RUBRIC` | S4 path, S3 | path printed by the gate | cleared: one-off research command |
| appendix D :323 `floor PATH STEM STATUS` | S3 | one-off, by hand | cleared: not in the draft (see Finding 3) |
```

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---|---|---|---|---|
| 1 | Unreviewed-code command misses conflict resolutions and side branches | Medium | B1 | research doc:204-207 | High |
| 2 | `docs/` exclusion hides unreviewed deliverables and constraint edits | Medium | B1 | research doc:202-207, 91, 99 | High |
| 3 | REASON can deny a gate refusal that just happened | Medium | B2 | research doc:216-222 | High |
| 4 | Final-message clause pairs "none" with batch approval | Medium | B3 | research doc:229 vs 189 | High |
| 5 | Marker skip or silence reads "none"; no attribution or source rule | Medium | B1 | research doc:208-209, 214-216 | Medium |
| 6 | STAMP not validated as hex and ancestor | Low | B1 | research doc:204-206 | Medium |
| 7 | Quoted answers in running text | Informational | B4 | research doc:214 | High |

## Overall Assessment

The design is sound for security. The line is advisory, no script reads it, the gate still needs an answered entry, and the wording avoids clearance language. The weakness is that several inputs fail towards "none", although the doc says the test leans towards flagging. All seven findings are wording or command fixes in the draft block, not an architectural problem.

The most important is Finding 2, because it already misjudges a real entry (Q-466) that the doc cites as agreement. Finding 3 is next, because it repeats the Q-490/Q-491 slip in the opposite direction. Merging this research doc changes no behaviour, but the draft should be corrected before the follow-up unit copies it. Endorsement claims marked `route: code-fact-check` are pending.

No HALT pattern matched. The repo was not modified. Both probes were short foreground runs that have exited; their files are in `/tmp/claude-1000/s/710998377279/scratchpad/2026-12-22-single-live-option-entries/sec1` (`r`, `q`).

## Goal-Alignment Note

- **Success criterion:** a security review structured per the skill, each finding with severity, location, verbatim evidence, confidence and a specific recommendation.
- **Answered:** where the draft could make an unsafe merge look settled (1, 2, 4), fail open (1, 3, 5, 6), or give loop- or marker-written text undue weight (5, 6).
- **Out of scope:** a deliberately hostile loop or a crafted stamp or marker (constraints S1); the fact-check rows already known.
- **Escalate:** nothing needs the owner. Finding 2 contradicts the doc's "agrees on all 7" claim, so the orchestrator should have that count re-derived.
- **Decisions I made:** rated effects as if the draft were in force; kept 1-5 at Medium under the skill's floor rule, with uncertainty in Confidence.
