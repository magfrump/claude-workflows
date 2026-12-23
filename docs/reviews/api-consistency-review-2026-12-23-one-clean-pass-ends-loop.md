Commit: fbbb2a3d

# API Consistency Review: docs/one-clean-pass-ends-loop

**Scope:** `git diff main...HEAD` at fbbb2a3d. The public surface is the exit conditions in `workflows/review-fix-loop.md`, their heading anchor and their terms.
**Date:** 2026-12-23
**Based on:** `docs/reviews/code-fact-check-report-2026-12-23-one-clean-pass-ends-loop.md` (cited below as "fact-check claim N")

**Result:** no Breaking finding, 4 Inconsistent, 5 Minor, 1 Informational. The anchor and the exit numbers still resolve for every consumer. The three exits do not divide the end states: some states meet two exits, one meets none, and exits 2 and 3 do not require the confirming pass that exit 1 now requires.

### Baseline Conventions

- **One owner per rule.** `review-fix-loop.md:8`: "Each rule is stated in one place; the others link to it."
- **Two kinds of pass.** A *loop pass* carries `--loop-pass`, runs one fact-check and may skip the critics. The *confirming pass* (also "final" or "terminal") runs without the flag, over the whole branch, with the full panel and three fact-checks (`skills/code-review/SKILL.md:128-133`, `:246-251`, `:732-736`; `workflows/pr-prep.md:243-247`; the loop prompt in `scripts/build-loop.sh`).
- **Iteration** is one numbered round of the loop, at most three; its pass is the review inside it.
- **Acknowledged** means a Must Address that stands with a qualifying author note. It counts as resolved (`references/chat-synthesis.md:164-169`), so a rubric with only such rows reads `✅ PASSES REVIEW` (`references/rubric.md:647`).
- **Open** means neither fixed nor closed by such a note (`references/rubric.md:228`, `:214`).

### Coverage of end states

"RA" is a Must Fix or Must Address finding. The state is read after the iteration's triage and fixes.

| # | State at the end of the iteration | Pass 1 or 2 | Pass 3 |
|---|---|---|---|
| 1 | Confirming pass, no RA raised, none open, no Consider left | exit 1 | exit 1 |
| 2 | As 1, with a Consider item left | **exits 1 and 2** | **exits 1 and 2** |
| 3 | Loop pass, no RA raised, none open, no Consider left | none: another pass (right) | **none: cap gate** |
| 4 | As 3, with a Consider item left | **exit 2, with no confirming pass** | **exit 2, with no confirming pass** |
| 5 | RA raised, all fixed | another pass (right) | exit 3, **also exit 2 if a Consider item is left** |
| 6 | As 5, but the pass was a loop pass, possibly short-circuited | another pass (right) | **exit 3, with critics possibly never run** |
| 7 | Must Address raised, all acknowledged, none fixed | **unclear: not exit 1; exit 2 only if "persist" includes acknowledged** | exit 3 (and exit 2 on the same reading) |
| 8 | Must Address raised, some fixed, one left open with a note | another pass (right) | exit 2, with unread fixes and no line saying so |
| 9 | A Must Fix is left open | another pass (right) | cap gate (right) |

Rows 1, 5 (without a Consider item) and 9 are covered exactly once.

### Name-Pattern Audit

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| "Third pass's findings fixed" (exit 3) | exit title | "Clean convergence", "Ship with documented known issues" | `workflows/review-fix-loop.md:65-66` | Consistent |
| "confirming pass" in exit 1 | term | "final confirming pass", "terminal pass" | `skills/code-review/SKILL.md:128,458,732` | Consistent; exits 2 and 3 leave it out (F1) |
| "new Must Fix or Must Address finding" | term | "What counts as 'new' vs. 'regression'" | `workflows/review-fix-loop.md:114` | Inconsistent (F5) |
| "granted bound's last" | term | "a granted bound's" | `workflows/review-fix-loop.md:30` | Consistent wording, used in one exit of three (F6) |
| "Any other end" (outcome label) | label | "Converged cleanly", "Cap reached" | `workflows/pr-prep.md:259-260` | Consistent; no fixed line for exit 3 (F10) |

### Findings

#### F1. Exits 2 and 3 can end a loop on a pass that was not the confirming one

**Severity:** Inconsistent
**Location:** `workflows/review-fix-loop.md:65-70`
**Move:** 3 (consumer contract), 7 (asymmetry)
**Confidence:** High
**Legibility-target:** for-author

**Evidence:**
- Exit 1: "The iteration's pass, run as the confirming pass ([pr-prep step 3d](pr-prep.md#3-review-fix-loop)), raised no new Must Fix or Must Address finding"
- Exit 2: "Before the third pass, this exit is only for a pass after which no Must Fix or Must Address finding was fixed"
- Exit 3: "The third pass (or a granted bound's last) raised Must Fix or Must Address findings, and each is now fixed"
- `skills/code-review/SKILL.md:733-736`: "so the full panel runs to completion and the amber inventory is / complete for the merge decision. This is what preserves recall (decision 032 H1): a / behavioral red is never merged — it is caught by construction on the terminal full-panel / pass"

Only exit 1 names the confirming pass, so the other two admit a loop pass (table rows 3, 4 and 6):
- **A better result gets the stricter route.** A first loop pass with nothing but one Consider item meets exit 2 and may ship. The same pass with no Consider item must run a confirming pass.
- **On pass 3 it inverts further.** A loop pass that found a red, skipped the critics and had the red fixed meets exit 3. A clean one meets no exit and goes to the cap gate (fact-check claim 5).

The code-review skill relies on the last pass being the full one. The old exit 1 had the same hole, so this is not a new break, but this branch is where the rule is being made exact.

**Recommendation:** say it once above the list, and drop the clause from exit 1: "Only a pass run as the confirming pass (pr-prep step 3d) can end the loop, and the third pass is always run as one." That settles rows 3, 4 and 6.

#### F2. Exits overlap whenever a Consider item is left, and the "no pass read those fixes" line can be skipped

**Severity:** Inconsistent
**Location:** `workflows/review-fix-loop.md:66-68`
**Move:** 3 (consumer contract)
**Confidence:** High
**Legibility-target:** for-author

**Evidence:**
- Exit 2: "No Must Fix items remain, but Must Address or Consider items persist."
- Exit 2: "This exit, a `🟡 CONDITIONAL PASS`, needs a filled `Author note` in every open 🟡 row"
- Exit 3: "The loop's outcome line says that no pass read those fixes."
- `skills/code-review/references/rubric.md:646`: "Zero red but amber open: `**Status: 🟡 CONDITIONAL PASS**"

Consider items often remain, so exit 2 holds beside exit 1 (row 2) and beside exit 3 (row 5). `workflows/pr-prep.md:259-260` and "Tracking convergence" (`review-fix-loop.md:116`) both need one answer to which exit ended the loop. A loop that picks exit 2 on pass 3 never has to say that its fixes went unread, and row 8 always lands there (fact-check claim 16). Exit 2 also calls itself a conditional pass, which the rubric reserves for an open amber; with only Consider items the rubric reads `✅ PASSES REVIEW`.

**Recommendation:** make exit 2 require an open Must Address (drop "or Consider"), and list leftover Consider items under any exit. Move the unread-fixes line out of exit 3 to a sentence that covers every exit: "If anything was fixed after the last pass, the outcome line says that no pass read those fixes."

#### F3. A confirming pass 1 or 2 whose Must Address findings are all acknowledged has no clear exit

**Severity:** Inconsistent
**Location:** `workflows/review-fix-loop.md:65-68`
**Move:** 3 (consumer contract), 8 (undefined case)
**Confidence:** Medium
**Legibility-target:** for-author

**Evidence:**
- Exit 1: "raised no new Must Fix or Must Address finding, and none is open: each earlier one is fixed, or is a Must Address acknowledged with a discoverable TODO or a concrete revisit trigger"
- Exit 2: "Must Address or Consider items persist"
- `skills/code-review/references/chat-synthesis.md:164`: "**Qualifying author note.** An amber counts as resolved for rules 4 and 5 only when"
- Exit 3: "each is now fixed or, for a Must Address, acknowledged as in exit 1"

In this state (row 7) the pass raised something new, so exit 1 fails. Nothing was fixed, so another pass would review an unchanged diff. Exit 2 fits only if an acknowledged finding "persists", but exit 1 and the rubric both treat acknowledged as not open, and the rubric would read `✅ PASSES REVIEW` while exit 2 calls itself a conditional pass. On pass 3 the same state is plainly exit 3. The old exit 1 covered it.

**Recommendation:** have exit 2 say "Must Address items stand open or acknowledged". Do not widen exit 1: the owner's rule asks for a pass that raised none.

#### F4. The build loop's ready marker asks for a "clean" loop, which exits 2 and 3 are not

**Severity:** Inconsistent
**Location:** `scripts/build-loop.sh:2488`; `docs/working/research-2026-12-23-one-clean-pass-ends-loop.md`, "For the dev cycle"
**Move:** 3 (consumer contract)
**Confidence:** Medium
**Legibility-target:** for-orchestrator-synthesis

**Evidence:**
- `scripts/build-loop.sh:2488`: "\"handoff: ready\", once the review-fix loop is clean and your final change sets your brief's Status line from open to done"
- Exit 1's title: "**Clean convergence.**"
- The research doc on exit 3: "because \"converged cleanly\" would be untrue"

Under the old text a loop that fixed its third pass's findings was exit 1, "Clean convergence", so "clean" matched. It is now exit 3, which the branch says is not clean. The prompt's other markers are `blocked` and `stopped`, and neither fits. A literal reader could withhold a ready marker from a loop that may land. The branch corrected the same word in `guides/pr-review-doc-inclusion.md:35` ("exits clean" became "ends"). `workflows/pr-prep.md:154` ("iterate until clean") is a looser case.

**Recommendation:** leave the script alone here, since it is gate code outside the brief. Add a "For the dev cycle" line quoting it, with the replacement "once the review-fix loop has ended on an exit condition". Change `pr-prep.md:154` in this branch.

#### F5. "New" in exit 1 meets a definition of "new" that leaves out regressions

**Severity:** Minor
**Location:** `workflows/review-fix-loop.md:65`, `:114`
**Move:** 2 (naming)
**Confidence:** Medium
**Legibility-target:** for-author

Precedent: "new" as the opposite of "regression" used in `workflows/review-fix-loop.md:114`

**Evidence:**
- Line 65: "raised no new Must Fix or Must Address finding"
- Line 114: "A regression is a finding that was introduced by a fix from a prior iteration" and "A new issue is anything the reviewer surfaces that existed before the fix or that reflects a deeper problem."

Read with that definition, a confirming pass whose only findings came from the loop's own fixes raised nothing "new". Most findings on later passes are of that kind: "76 of 97 red and amber rows a re-review pass raised were in the loop's own fixes and records" (`review-fix-loop.md:120`). Exit 1's "followed by another pass" sentence catches those that get fixed; an acknowledged one would slip through as exit 1. "When in doubt, treat it as new" softens this.

**Recommendation:** in exit 1, write "no new Must Fix or Must Address finding (one a fix introduced counts as new)".

#### F6. Only exit 3 allows for a granted bound

**Severity:** Minor
**Location:** `workflows/review-fix-loop.md:65-70`
**Move:** 7 (asymmetry)
**Confidence:** High
**Legibility-target:** for-author

**Evidence:**
- Exit 1: "unless it was the third (exit 3)"
- Exit 2: "Before the third pass, this exit is only for"
- Exit 3: "The third pass (or a granted bound's last)"
- Line 70: "at the end of iteration 3, you have hit the cap"

With a bound of 5, pass 4 with its findings fixed must be followed by another pass under exit 1. Exit 2's limit has lapsed by then, though, so with a Consider item left the loop may stop on unread fixes. Pass 3 in that loop is "the third", so exit 3 also holds with two passes still granted.

**Recommendation:** define the term once above the list ("the last pass: the third, or the last of a bound the user granted") and use "last pass" in all three exits.

#### F7. Two other ends of the loop do not fit the pointers

**Severity:** Minor
**Location:** `workflows/review-fix-loop.md:210-213`, `guides/completion-signals.md:76`
**Move:** 3 (consumer contract)
**Confidence:** High
**Legibility-target:** for-author

**Evidence:**
- Line 210: "\"Accept and document\" — record the finding as a known limitation in the PR description and exit the loop."
- `completion-signals.md:76`: "Did the loop end on one of its [exit conditions]"
- `pr-prep.md:267`: "or on the cap gate's written decision"

Both come from fact-check claim 1. "Accept and document" ends the loop at once, even on pass 2 with other findings fixed, where exits 1 and 2 require another pass. The completion-signals line gives a loop that ended at the cap gate a "no", while pr-prep's checklist gives it a "yes".

**Recommendation:** end line 210 with "and let the exit conditions decide whether the loop ends". Copy pr-prep's second clause into `completion-signals.md:76`.

#### F8. After exit 3 no later pass marks the fixed rows

**Severity:** Minor
**Location:** `workflows/review-fix-loop.md:68`, `workflows/pr-prep.md:181`
**Move:** 3 (consumer contract)
**Confidence:** Medium
**Legibility-target:** for-author

**Evidence:**
- `pr-prep.md:181`: "a fix made without that edit, including one after the final pass, is marked by the next pass in step 3d.2, by ID."
- Exit 3: "The loop ends without a fourth pass or a cap decision"

Step 3b's fallback for an unmarked row is the next pass, and exit 3 has none. The same paragraph records the cost: 26 rows fixed but left open, "so a red read \"Unresolved\" on `main` for two months". The first rule there (the fixing commit sets the row) still applies, so this is only the loss of the fallback.

**Recommendation:** in exit 3, add to its precondition: "and its rubric row says so".

#### F9. The code-review skill's next-action ladder can still say "merge" where exit 1 asks for another pass

**Severity:** Minor
**Location:** `skills/code-review/references/chat-synthesis.md:159-162` (out of scope to edit); research doc, "For the dev cycle" item 1
**Move:** 3 (consumer contract)
**Confidence:** Medium
**Legibility-target:** for-orchestrator-synthesis

**Evidence:**
- `chat-synthesis.md:159`: "**merge** — 0 🔴 items AND ≤2 🟡 items open without a qualifying author note."
- Worked example: "0 🔴, 1 🟡 → rule 5 → `Recommended next action: merge.`"
- Research doc: "**`skills/code-review/` does not state the old rule**, so there is no line to quote."

A pass that raises one or two ambers prints "merge". If the loop then fixes them before pass 3, exit 1 requires another pass. The ladder also serves standalone reviews and does not claim to be the exit rule, so fact-check claim 2 stands. It is still the one line in the skill that gives a loop competing advice.

**Recommendation:** no edit here. Name it in "For the dev cycle", with a suggested clause: inside a review-fix loop, the exit conditions decide.

#### F10. Exit 3 has no fixed outcome line, and such loops never get a `Loop closed at` line

**Severity:** Informational
**Location:** `workflows/pr-prep.md:259-260`, `skills/code-review/SKILL.md:129-130`
**Move:** 7 (asymmetry)
**Confidence:** Medium
**Legibility-target:** for-orchestrator-synthesis

No existing precedent in `workflows/pr-prep.md` and `docs/working/merge-msg-*.md` for a line saying that fixes went unread.

**Evidence:**
- `pr-prep.md:259`: "`Review converged in N iterations; M Must Fix resolved, K Must Address acknowledged.`"
- `pr-prep.md:260`: "the third pass's fixes that no pass read"
- `SKILL.md:129-130`: "when it is clean, it adds / `Loop closed at <reviewed HEAD sha>`"

Exit 1 has a literal sentence, and past merge messages use it for loops that would now be exit 3. Without a sentence of its own, exit 3 will be recorded in many forms and be hard to count. Separately, a loop that ends on exit 3 has no `Loop closed at` line, so the uncounted send-back in `review-fix-loop.md:32-47` is not open to it and a merge conflict costs a cap decision. That was already so for loops with fixes after the last pass, and it is the safe direction.

**Recommendation:** give a sentence such as `Review ended at the cap in N iterations; the fixes to M Must Fix and K Must Address findings from the last pass were not re-read.` Nothing to do about the marker.

### What Looks Good

- **The heading is unchanged**, so the anchor `#exit-conditions-iterations-13` still resolves from both skill links, `pr-prep.md`, the three guides and the tests.
- **Exit 2 keeps its number**, which `references/rubric.md:646` depends on; the new case was added as exit 3.
- **The skill agrees with "One such pass is enough."** `SKILL.md:457`: "provided more than one clean pass is required, which the exit rule does not."
- **The rider in step 3d matches the skill's Fact-Check Gate**, which says to take **Continue** in a run with no user (`SKILL.md:691`).
- **The quick reference now agrees with the cap.** "3–4 loops" became 3, with a link to the gate.
- **`skills/dev-cycle/` states no exit rule** and needs no change.

### Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---|---|---|---|
| F1 | Exits 2 and 3 admit a pass that was not the confirming one | Inconsistent | `workflows/review-fix-loop.md:65-70` | High |
| F2 | Exits overlap when a Consider item is left; the unread-fixes line can be skipped | Inconsistent | `workflows/review-fix-loop.md:66-68` | High |
| F3 | All-acknowledged pass 1 or 2 has no clear exit | Inconsistent | `workflows/review-fix-loop.md:65-68` | Medium |
| F4 | Ready marker asks for a "clean" loop | Inconsistent | `scripts/build-loop.sh:2488` | Medium |
| F5 | "New" excludes regressions by the file's own definition | Minor | `workflows/review-fix-loop.md:65` | Medium |
| F6 | Only exit 3 allows for a granted bound | Minor | `workflows/review-fix-loop.md:65-70` | High |
| F7 | "Accept and document" and completion-signals do not fit the exits | Minor | `workflows/review-fix-loop.md:210`, `guides/completion-signals.md:76` | High |
| F8 | After exit 3 no pass marks fixed rows | Minor | `workflows/review-fix-loop.md:68` | Medium |
| F9 | Next-action ladder can say "merge" too early | Minor | `skills/code-review/references/chat-synthesis.md:159` | Medium |
| F10 | No fixed outcome line for exit 3 | Informational | `workflows/pr-prep.md:260` | Medium |

### Overall Assessment

The change delivers the owner's rule, and no link or numbered reference breaks. The weak point is the partition: exit 1 was made exact while exits 2 and 3 kept looser entry terms. F1, F2, F3 and F6 share that cause. One sentence above the list (only a confirming pass can end the loop; the last pass is always one; what "last" means) and a narrower exit 2 would fix all four in about the same number of lines. F4 and F9 belong to files outside this brief and need only a line each in the research doc.

## Goal-Alignment Note

- **Success criterion:** a report saved to docs/reviews/api-consistency-review-2026-12-23-one-clean-pass-ends-loop.md in the worktree, structured per the api-consistency-reviewer skill.
- **Answered:** whether each consumer fits exits 1 to 3 (all links resolve; F4, F7, F8 and F9 are the misfits); whether the exits and the cap gate cover each end state exactly once (they do not; see the coverage table, F1, F2, F3, F6); whether the terms match their use elsewhere ("confirming pass", "acknowledged", "clean" and "new" have the gaps in F1, F3, F4 and F5; "pass", "iteration", "fixed" and "open" match).
- **Out of scope:** whether the owner's choice was right; the cap, split and drift rules; test quality; the deleted probe scripts; edits to `skills/`.
- **Escalate:** nothing needs the owner. F4 and F9 need a "For the dev cycle" line, because the texts are outside this brief.
- **Questions I would have asked:** may a loop pass ever end a loop? I read `SKILL.md:732-736` and `pr-prep.md:243-247` as saying no.
- **Decisions I made:** I rated F1 Inconsistent and not Breaking, because the old exit 1 also let a loop pass end the loop. I judged by reading only; no loop was run against the new text.
