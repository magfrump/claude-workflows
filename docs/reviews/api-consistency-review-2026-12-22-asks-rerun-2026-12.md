# API Consistency Review: asks-rerun-2026-12, drafted watches and roadmap notes

**Commit:** 4547453a

**Scope:** `docs/working/research-2026-12-22-asks-rerun-2026-12.md` (branch diff, one file; "the doc" below)
**Date:** 2026-12-22
**Based on:** the fact-check summary in the brief. Its four known items are not repeated.

The public surface is the two watch texts, the two roadmap notes and the Done-line text, all in the doc's last section. Their consumers are dev-cycle steps 2, 3, 6 and 8.

### Baseline Conventions

- **Grammar:** `### Q-NNN · slug`, then `**Needs:** trigger · **Opened:** · **Status:**`, one summary line, then labelled bullets. Each reading adds one dated line.
- **Q-381, the watch being replaced:** it states what happens in every window shape, including "A longer window is counted whole, against the same bars."
- **Q-446:** it scales any window that is not 7 days to a week. It closes with "record the counts and file nothing", or fires a `you: judgment` entry.
- **Q-413 and Q-482:** each names its window and what closes it unmet.
- **Skill step 3:** a met watch closes whole, and what it releases becomes agent work or a `you:` entry.

### Name-Pattern Audit

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `asks-load-after-second-rerun` | watch slug | `asks-load-after-rerun`, `decision-040-asks-per-day` | `docs/working/watching.md:346`, `:433` | Consistent |
| `merge-entries-nothing-forced` | watch slug | `by-choice-briefs-after-the-bound`, `self-merge-briefs-after-review-answer` | `docs/working/watching.md:288`, `:421` | Consistent. The `merge-` prefix does not reach the ask counter, because `ask_class` returns early for a non-owner route |
| `Closes unmet:` | bullet label | `Closes unmet:` (Q-413) | `docs/working/watching.md:241` | Consistent |
| `forced`, `by choice`, `nothing forced`, `cannot tell` | outcome words | `cannot tell` (Q-381), `would-carry` (Q-413) | `docs/working/watching.md:355`, `:240` | Consistent |

### Findings

#### 1. Condition 5 (the count taken over from Q-446) contradicts Q-446 and cannot be carried out as written

**Severity:** Inconsistent
**Location:** `docs/working/research-2026-12-22-asks-rerun-2026-12.md:414` (also `:309`, `:404`, `:407`, `:413`)
**Move:** 3 (consumer contract), 7 (asymmetry)
**Confidence:** High

**Evidence:**
```
doc:414       If Q-446 closes without firing, its count moves here as condition 5, on the next four digests and with its bar: M times 7, divided by the days from D1 to D2 (both counted), is over 11 in three of the four.
doc:404       ... if one of the four conditions below is met.
doc:413       reruns the doc's sections 3, 4 and 6 on that digest's window
watching:283  When it fires: file one `you: judgment` entry that reopens Q-444's question with the four counts
watching:284  Closes: also when 2 of those 4 digests are at or under 11 ...; record the counts and file nothing.
```

This is a fifth condition placed inside an Interim bullet, and four things are left open:
- **Instruction clash.** Q-446 tells the agent closing it to file nothing, and the drafts leave Q-446's text alone. An agent following Q-446 will not make the move.
- **Different response.** The same bar asks the owner under Q-446, but reruns this research under the new watch.
- **No usable window.** "That digest's window" is undefined for a condition that spans four digests. The dated-line field list at `:407` has no slot for the weekly rate.
- **No end.** Nothing says what happens after four digests that do not meet it. The watch has no end date, so one agent drops the condition and another starts a new set of four.

**Recommendation:** The simplest fix is to delete the last two sentences of the Interim bullet and change `:309` to say the count ends with Q-446. The alternative is a full condition bullet that:
- says it starts at the first digest after Q-446's close;
- adds the rate to the dated line;
- names the window to rerun;
- says it lapses, or repeats, after four digests.

The alternative also needs a drafted one-line pointer in Q-446.

**Legibility-target:** the cycle agent at step 3 that closes Q-446.

#### 2. The rule for windows longer than a week was dropped, and the neighbouring watch does the opposite

**Severity:** Inconsistent
**Location:** `docs/working/research-2026-12-22-asks-rerun-2026-12.md:408`, `:410`, `:412`
**Move:** 1 (baseline), 3 (consumer contract)
**Confidence:** High

**Evidence:**
```
watching:355 (Q-381)  A longer window is counted whole, against the same bars.
watching:282 (Q-446)  a window of more or fewer than 7 days is scaled to a week.
doc:408               ... or D2 is fewer than 6 days after D1, the dated line names the digest and says `cannot tell` ...
```

The draft covers only the short window. The last three digest windows were 11, 8 and 12 days, so a long one is likely. Conditions 2 and 4 have absolute floors (L 20 or more, N 12 or more). For a 12-day window with N of 13, one agent reads 13 and passes the floor. Another scales as Q-446 does, gets 7.6, and does not. Condition 5 scales inside the same entry, which makes the second reading more likely.

**Recommendation:** Put Q-381's sentence back in the "D1, D2, C and T" bullet: "A longer window is counted whole, against the same bars."

**Legibility-target:** the step 3 agent reading conditions 2 and 4.

#### 3. Criterion 1 is not fully met: section 3.5 does not set November's numbers beside its own

**Severity:** Inconsistent
**Location:** `docs/working/research-2026-12-22-asks-rerun-2026-12.md:138-165`; brief criterion 1
**Move:** 3 (contract with the brief)
**Confidence:** High

**Evidence:**
```
brief:16           Rerun sections 3, 4 and 6 ... and set the numbers beside that doc's own.
doc:148            | **No path rule** | ... | **9** |
November doc:177   The five "floor allows" entries reached the owner because the cycle wrote their briefs `Policy: review`.
```

Sections 3.1, 3.3 and 4 give November's figures. Section 3.5 gives none, and it carries the main conclusion. November's own 3.5 has a direct counterpart:
- 21 gate entries and 11 others, out of 32.
- Five of the 11 were paths the floor allows: Q-343, Q-352, Q-356, Q-369 and Q-370.

So the kind went from 5 of 32 (16%) to 9 of 26 (35%). Two of November's five had the same stated reason as Q-490 and Q-491, the kind of path: Q-352 "host code" and Q-370 "an enforcement file". Without this, a reader takes the kind as new to this window, and section 6's "Stronger than in November" has no number behind it.

**Recommendation:** Add one bullet under the 3.5 table with those figures, citing the November doc's section 3.5. Note that its sort was by reading the entries, not by appendix B.

**Legibility-target:** a reader checking the result against criterion 1, and whoever next weighs candidate [16].

#### 4. The second watch can close as clean while a slip from its own window is still on the way

**Severity:** Minor
**Location:** `docs/working/research-2026-12-22-asks-rerun-2026-12.md:429`, `:434`; the claim it tests is at `:274`
**Move:** 3 (consumer contract)
**Confidence:** Medium

**Evidence:**
```
doc:274  if kept, no brief is sent to review without a refused path or an accepted reason, over the ten cycle records that the new watch covers.
doc:434  Closes unmet: when ten cycle record files ... are dated after the Opened date and none has fired it.
```

The claim is about briefs written. The watch sees a merge entry, which comes only after the loop finishes. A needless review brief written in the ninth or tenth record gets its entry after the close, so nobody reads it. The text also does not say whether the closing step 3 reads unread entries first. Q-482 has no such lag, because it reads the records' `8.` lines.

**Recommendation:** Add to `Closes unmet`: "Read every unread entry first. A `Policy: review` brief written inside the window that is still open keeps the watch open until its entry is read or the brief is dropped."

**Legibility-target:** the step 3 agent that closes the watch.

#### 5. Condition 4 leaves out loop go-aheads, but its printed history does not say how they were treated

**Severity:** Minor
**Location:** `docs/working/research-2026-12-22-asks-rerun-2026-12.md:412`, `:304`, `:187`, `:310`
**Move:** 7 (asymmetry)
**Confidence:** Medium

**Evidence:**
```
doc:412  Leave out of N any entry that only asks for a go-ahead to start a loop. So far, N against M: 3/14, 5/15, 6/8, 15/20, ...
doc:187  | Other: go-aheads and facts | 6 | 2 | 0 | 2: Q-455, Q-456 |
```

The history is the raw counter total. The 15 for 2026-11-13 to 11-19 includes Q-304, Q-308 and Q-321. All three ask whether to run a piece of work now. If an agent counts them as go-aheads, that window is 12, exactly on the floor of 12. Section 4 also has a kind called "go-aheads", so an agent could reasonably leave out Q-456 as well. The exclusion was written for one case only: the owner choosing on 2026-12-27 to be asked before each loop (`:310`).

**Recommendation:** Narrow it to that case: "Leave out entries filed only because the owner chose, on watch Q-497's question, to be asked before each build loop starts. None exists so far, so the history below leaves nothing out."

**Legibility-target:** the step 3 agent computing N.

### What Looks Good

- **Grammar.** I pasted both drafts, with IDs and dates filled in, into a scratch copy of `watching.md`. `questions.sh index` and `check` both passed, with sensible index lines.
- **Commands.** `scripts/build-loop.sh --settings` does print `policy self-merge set`. Appendix B ran as printed on eight of the window's entries, and its verdicts agree with table 3.5.
- **Decision 040 handover.** The Interim, the Done-line clause and "if no such watch was ever filed, open or closed" give step 2 one reading at each stage. Criterion 6 is met.
- **Q-482 and the second watch.** The doc's reason for leaving Q-482 unchanged matches Q-482's `rg` pattern and the two `(review: an enforcement file)` record lines.
- **Roadmap notes.** The first note and the watch's `Fires on` agree on what moves the Idea to Now. Next holds two of its five allowed items, so the second note's move fits.
- **Sections after two rounds of edits.** Sections 1, 6, 7 and the final-message text agree on the pick, on the 9, 2 and 8 counts, and on "three of four".
- **Other criteria.** 2, 3, 4, 5, 7 and 8 have no gap that I found from this angle.

### Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---|---|---|---|
| 1 | Condition 5 contradicts Q-446 and is incomplete | Inconsistent | doc:414 | High |
| 2 | Long-window rule dropped; Q-446 scales instead | Inconsistent | doc:408 | High |
| 3 | Section 3.5 lacks November's figures (criterion 1) | Inconsistent | doc:138-165 | High |
| 4 | Second watch can close before a slip surfaces | Minor | doc:434 | Medium |
| 5 | Go-ahead exclusion is vague against its history | Minor | doc:412 | Medium |

### Overall Assessment

The drafts fit the file they join in grammar, naming and shape, and nothing breaks an existing consumer. Findings 1 and 2 are places where two agents would act differently. Both come from trimming or extending Q-381's text. All five can be fixed in place with a sentence or two, and deleting condition 5 is the cheapest fix for finding 1. None of them changes the pick.

### Goal-Alignment Note

- **Success criterion restated:** a critique in the skill's format, returned whole, that helps make the research doc trustworthy enough to land on main.
- **Answered:** conditions two agents would read differently (1, 2, 4, 5); contradictions with the entries the drafts join (1, 2); agreement between the doc's own sections (4 and 5, otherwise sound); unmet acceptance criteria (3, on criterion 1).
- **Out of scope:** the four known fact-check items, recounting the tables, wording taste, and this loop's own review records, which I did not read.
- **Escalate:** nothing needs the owner. If condition 5 is kept, Q-446 needs a pointer line, and the dev cycle has to add it because this branch may not edit `watching.md`.

I made no edits in the checkout. Scratch files are in `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-asks-rerun-2026-12/api3/`.
