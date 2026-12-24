Commit: 768c3193

## Tech Debt Triage: feat/dd-trim-display-template (HEAD 768c3193, full branch)

**Overall:** the branch removes more debt than it adds. `workflows/divergent-design.md` goes from 608 lines / 11,870 words to 565 / 10,442. The token key, the three regions and the structure gate are gone, and I found no dangling name in the workflow. Four small items remain. None blocks landing.

"Uncovered" means `facts.md` does not already report it.

## Triage Summary

| # | Debt item | Carrying cost | Cost of deferral | Fix cost | Urgency | Recommendation |
|---|---|:---:|:---:|:---:|:---:|---|
| D1 | The list no longer asks for the hypothesis "verbatim", but Path B's preview does | Medium | +0 (flat) | Minutes, plus the re-measure question | None | Fix opportunistically |
| D2 | Two of the three calibration ratings lost their only display use with the glyphs | Low | +0 (inert) | Under an hour | None | Fix opportunistically |
| D3 | Two fixture constraints on step 4's text are not stated where an editor would see them | Low | +1 chance of a misleading check per step-4 edit | Minutes | None | Fix opportunistically |
| D4 | Path B's option contents are written out twice | Low | +0 (inert) | Minutes | None | Carry intentionally |

Failure cost is blank for all four: this is prose, with no plausible incident.

---

### D1. The block's list dropped "verbatim" for the hypothesis; Path B still relies on it

**Location:** `workflows/divergent-design.md:249`, against `:292`, `:293` and `:294`
**Nature:** a rule that lived in the old template and was not fully carried over (uncovered)
**Evidence:**
- `:249` "**For each of them, its falsifiable hypothesis, and which stress-test move changed what**, or that none changed anything."
- `:293` "its falsifiable hypothesis verbatim, and what the stress test changed"
- `:294` "The `preview` repeats the block and never holds anything the block lacks"
- Old text (main), token key: "`<hypothesis>` — the candidate's falsifiable hypothesis verbatim"
- New run 2 of dd1, report line 45: "[11] Expect: same latency target. Would prove wrong: the provider refuses the extension."
- New run 3 of dd1, line 36: "[2] p95 ≤ 45 s; counter-evidence would be any duplicate send from overlapping runs, or p95 > 60 s."

**Confidence:** High that the word was dropped and that `:293` and `:294` conflict when the block holds a short form. Low that restoring it would stop the short forms: the old runs showed only the recommended option's hypothesis, so there is no comparison.
**Legibility-target:** for-author
**Cost to carry:** Medium, because it has already shown up. The research doc calls it "a weak spot" and says the form "is asked for at the top of step 4, which this branch does not change". That is true of the top of step 4, but the branch did remove the second request, in the presentation section. On Path B, a short form in the block gives a preview that holds more than the block.
**Cost of deferral:** +0, flat.
**Fix cost:** localized, minutes, not fully free. Any edit to step 4 makes two research-doc statements stale: "the workflow text has not changed since", and that the committed report is the first run on the final wording.
**Smallest fix:** in `:249`, "its falsifiable hypothesis" → "its falsifiable hypothesis, verbatim". If step 4 is not edited again before landing, add one line to the research doc's "A weak spot" bullet saying the branch dropped the word.
**Urgency triggers:** the next step-4 edit, or a real run whose hypotheses lack a window.
**Recommendation:** Fix opportunistically. A one-word gain does not justify another round of runs alone. If step 4 is edited for any other reason in this pass, include it.

---

### D2. Effort and coverage calibration has no stated use now that the glyphs are gone

**Location:** `workflows/divergent-design.md:209`, `:215`, `:218`, `:380`
**Nature:** mechanism partly orphaned by the trim. This is the likely cause of known finding F11 (`:218` and `:380` against `:215`), not a second report of it.
**Evidence:**
- `:215` "The effort and coverage cells keep their estimate and met/total count; their ratings stay in the working doc, since "Strong" effort meaning cheap would confuse the user."
- `:209` "The mechanism costs three parallel sub-agents; spend them only when independent calibration could actually change a rating."

On main all three ratings became glyphs in the grid. Now only risk reaches the matrix, so two of the three sub-agents produce ratings that no later step is told to read.
**Confidence:** High on the text. Medium that it matters, since the section is opt-in and rarely used (F1 names the recorded uses).
**Legibility-target:** for-author
**Cost to carry:** Low. When the section is engaged, it may spend two sub-agents on output nobody uses.
**Cost of deferral:** +0, inert.
**Fix cost:** localized to one section, under an hour, low risk.
**Smallest fix:** give the ratings a use in `:215`, in the same edit that settles F11. For example: "their ratings stay in the working doc and decide whether the choice is close (see `#### Decision`)". That also gives "differs clearly" at `:305` a scale when calibration was run. The alternative, scoring risk only, is a design change and does not belong in this branch.
**Urgency triggers:** the next run that engages calibration.
**Recommendation:** Fix opportunistically, together with F11 if F11 is fixed now. Fixing F11 alone would leave the unused ratings in place.

---

### D3. Step 4's text is tied to the fixtures in two ways that only the research doc records

**Location:** `workflows/divergent-design.md:250` and `:254-274`; `test/skills/divergent-design/expected-verdicts.bash:34,42`; `test/skills/divergent-design/eval-criteria.md` (Notes)
**Nature:** hidden coupling (uncovered)
**Evidence:**
- `:250` "add ` · runner-up [ID], axis = what separates them`". It does not say the name must stay out.
- Research doc: "The ID alone also keeps the runner-up's name out of the text the fixture checks search after `recommend [N]`."
- Research doc: "An example is copied. Its decision must not resemble a fixture's, or the runs would measure the example."
- `runner-up` does not appear in `eval-criteria.md`, `expected-verdicts.bash` or `test/skills/*.bats`.

I ran the patterns on made-up lines:

| Check | Line | Result |
|---|---|---|
| dd1 | wrong pick, "recommend [6] Redis with Sidekiq … runner-up [3] Postgres queue" | matches, so a wrong pick passes |
| dd1 | same line, ID only | does not match |
| dd3 (forbidden pattern) | right pick, "recommend [8] SSE … runner-up [4] WebSockets" | matches, so a right pick fails |
| dd3 (forbidden pattern) | same line, ID only | does not match |

**Confidence:** High
**Legibility-target:** for-author
**Cost to carry:** Low. An editor who adds the runner-up's name for readability, or swaps in a job-queue example, gets a check that misjudges and no hint why. This branch's first review pass already met the first case (rubric A11).
**Cost of deferral:** +1 chance of a misleading check per step-4 edit.
**Fix cost:** minutes, no risk. No check changes and the workflow text stays as measured.
**Smallest fix:** one bullet in the Notes of `eval-criteria.md`: "Step 4's runner-up part gives an ID only: a name there makes the dd1 check pass a wrong pick and the dd3 check fail a right one. Step 4's example must not resemble a fixture's decision."
**Urgency triggers:** the next edit of the example or the closing line.
**Recommendation:** Fix opportunistically. It is the cheapest item here and can go in with the pending doc-only fixes.

---

### D4. Path B's option contents are written out in full twice

**Location:** `workflows/divergent-design.md:290-297` and `:376`
**Nature:** duplication, mostly inherited from main; the branch shortened both copies
**Evidence:**
- `:292` "the candidate's **key downside** (with its mitigation, if any) followed by its **falsifiable hypothesis** verbatim"
- `:376` "description = key downside + verbatim falsifiable hypothesis; `preview` = what the block says about that candidate, ~12 lines at most; ≤4 options, 5th survivor reachable via the block + "Other""

The copies already differ slightly: `:376` leaves out the mitigation. The branch fixed the same problem one line up, where `:375` now points to the list ("everything the **Decision presentation** list names").
**Confidence:** High
**Legibility-target:** for-orchestrator-synthesis
**Cost to carry:** Low. A Path B change has to be made in two places.
**Cost of deferral:** +0, inert.
**Fix cost:** minutes, but it edits step 4 text (see D1).
**Smallest fix:** in `:376`, replace the parenthesis after "decision block" with "built as Path B says".
**Urgency triggers:** a change to `AskUserQuestion`'s limits or to the preview contents.
**Recommendation:** Carry intentionally. Revisit at the next Path B edit.

---

### Checked, no debt found

- **"Close" and the axis (`:250`, `:305`, `:377`):** defined once at `:305`; the other two refer to it. An improvement on main, which stated "within ~1 cell" in several places.
- **Old-template leftovers:** the ~12-line preview limit and "the block stays complete" both still have a reason that does not depend on the template (the prompt tool cuts long previews; the pane may be missing).
- **Example against the list:** every list item appears in the example. It does not show the runner-up form, which is right, because its choice is not close: [7] differs on effort and risk, [4] on all three axes.
- **`patterns/requesting-user-input.md`:** its two changed lines follow the workflow and add no second rule.

### Recommended Order

1. D3 now, if doc-only fixes are being committed anyway. It does not touch the measured text.
2. If F11 is fixed in this branch, step 4 is being edited regardless: put D1 and D2 in the same edit, and update the research doc's statement that the text has not changed since the runs. D4 can join at no extra cost.
3. If F11 is deferred, defer D1, D2 and D4 with it as one step-4 follow-up.

## Goal-Alignment Note

- **Success criterion:** "a short tech-debt triage structured per the skill, returned in full in your final message."
- **Answered:** debt the branch adds or leaves in step 4: rules stated twice (D4), text only the old template needed (D2), and coupling between the example, the list and the fixture checks (D1, D3). Each has a cost to carry and a smallest fix.
- **Out of scope:** steps 1-3, step 5 and the variants beyond references; the existing step-4 gaps the research doc defers; the findings in `facts.md`, cited only where a fix should be combined. I ran no fixture or test suite, only the two check patterns on made-up lines.
- **Escalate:** one call for the orchestrator. Any step-4 wording edit (F11, D1, D2, D4) lands after the six measured runs, so decide whether such an edit needs a re-run or only a note in the research doc. My recommendation is a note: none of these edits changes whether the block is shown, which is what the runs measured.

