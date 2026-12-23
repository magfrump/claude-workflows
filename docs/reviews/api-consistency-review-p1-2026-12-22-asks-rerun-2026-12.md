# API Consistency Review: research/asks-rerun-2026-12 (drafted watch texts and roadmap notes)

**Commit:** 9be64be4

**Scope:** `git diff main...HEAD -- docs/working/`, one file: `docs/working/research-2026-12-22-asks-rerun-2026-12.md` ("the doc")
**Date:** 2026-12-22
**Based on:** the fact-check summary, pass 1, in the task brief. Its findings are not repeated here.

All paths are relative to `/workspace/.worktrees/wt-2026-12-22-asks-rerun-2026-12`. "Consumer" means a later cycle agent that pastes or follows the drafted text.

### Baseline Conventions

- **Watch grammar:** heading `### Q-NNN · slug`, one `**Needs:** … · **Opened:** … · **Status:** …` line, a one-line question, then labelled bullets. `scripts/questions.sh check` enforces the structure and the index.
- **Closing:** Q-446, Q-413 and Q-482 each say how they end unmet ("Closes", "Closes unmet", "Closes itself after the tenth record"). Q-381 did not. A met watch is closed by the generic rule in step 3 of `skills/dev-cycle/SKILL.md`.
- **Readings:** Q-381 lists the exact fields a dated line holds, and gives the source of each value.
- **Briefs:** a self-merge brief has a `Paths:` line. A review brief has none (`SKILL.md:1102-1103`). For a review brief, the riders rule falls back to "the paths its acceptance criteria name" (`SKILL.md:1140-1141`).
- **Roadmap notes:** dated, `YYYY-MM-DD (iteration … UTC): …`, and they give full doc paths.
- **Riders:** an Idea rides only if it passes tests (a) to (d) at `SKILL.md:1136-1143`.

**Paste test.** I put the new watch (as Q-499) and the two Q-482 lines into a copy of the questions tree. Before `index`, `check` reported only the stale index. After it, `check` printed `✓ questions: structure valid, indexes current`, rc 0. So the drafts are valid grammar, and the findings below are about meaning. I also re-ran the doc's appendix C. It gives the back-test row as printed: 0 entries at four or more days at every digest, with a maximum of 3 (Q-422, Q-424).

### Name-Pattern Audit

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `asks-load-after-second-rerun` | watch slug | `asks-load-after-rerun`, `merge-approval-revisit-3` | `docs/working/watching.md:346,275` | Consistent |
| `When it is read` | watch label | Q-413 `When it is read`; Q-381 `When condition 1 is read` | `docs/working/watching.md:239,353` | Consistent |
| `D1, D2, C and T` | watch label | Q-381 `C, T, D1 and D2` | `docs/working/watching.md:355` | Consistent |
| `Condition 1` to `Condition 4` | watch labels | Q-381, same labels | `docs/working/watching.md:356-359` | Consistent. Conditions 3 and 4 swap topics with Q-381's; harmless, since that watch is closed |
| `N`, `M`, `L`, `P` | count letters | Q-381 `M`, `L`, `R`, `B` | `docs/working/watching.md:357-359` | Consistent; `M` and `L` keep their meaning |
| `When it fires`, `Interim`, `Read` | watch labels | Q-381, Q-446 | `docs/working/watching.md:283,285,360` | Consistent |
| `Also counted (added DATE, from DOC)`, `Before the window` | watch labels | Q-482 `Window`, `Fires on`, `Second look` | `docs/working/watching.md:294-296` | New labels, clear in context |

### Findings

#### 1. The added Q-482 test needs a path list that review briefs do not have

**Severity:** Inconsistent
**Location:** `docs/working/research-2026-12-22-asks-rerun-2026-12.md:408`
**Move:** 3 (consumer contract), 8 (nullability)
**Confidence:** High

**Evidence:**
> For each review brief on a record's `8.` line, check its paths with `floor` from `scripts/lib/dev-cycle-read.sh` (that doc's appendix, command B).

`skills/dev-cycle/SKILL.md:1103`:
> else `Policy: review` and no `Paths:` line.

"Its paths" has no defined source. This is separate from the known fix ("the paths the work changes"), which still leaves the source open.
- Command B starts from the TIP in a merge entry's slug and a merge base. A brief just written has no branch, so B cannot run when step 3 reads the record.
- One agent will use the acceptance criteria, another the `(review: …)` text, and a third will wait for the branch. They can reach different verdicts on the same brief.
- `floor` also needs STEM and STATUS, and the line does not say what to pass for a planned file.
- The `8.` line does not always say which briefs are review. In `docs/working/cycles/cycle-2026-12-22.md:118` three briefs are listed and only the last has a policy note.

**Recommendation:** Name the source and the arguments. For example: "Open each brief the `8.` line names. For one with `Policy: review`, take the paths its acceptance criteria say the work changes, not those it only reads or puts out of scope. Run `floor PATH STEM M` on each (`A` for a new file), STEM being the brief's file name without `.md`, and match the `Self-merge never:` globs by eye. If the criteria name no path, write `cannot tell`." Cite command B only for how to source the library.

**Legibility-target:** the cycle agent at step 3 reading Q-482.

#### 2. Candidate [16] has two contradictory go conditions, and the Q-482 edit blocks one of them

**Severity:** Inconsistent
**Location:** `docs/working/research-2026-12-22-asks-rerun-2026-12.md:414` (also 286, 288, 408)
**Move:** 3 (consumer contract)
**Confidence:** High

**Evidence:**
> It moves to Now when Q-482 fires on such a brief. It may also ride with the `Open points` unit, which changes the same skill file.

`skills/dev-cycle/SKILL.md:1139-1143`:
> (b) calls its change one sentence, clause, line, field or table row, or a few lines, […] and is named by no open entry or watch.

- The decision is "no rule or code change", with [16] waiting for a slip. The note then lets it be built with no slip.
- "May ride with" is the wording that passes rider test (a), so the agent writing the `Open points` brief will consider it.
- It then fails test (d), because the drafted Q-482 line names this Idea in an open watch. It also fails (b): the Idea describes a check, not a few lines.
- One agent will build it as permitted. Another will refuse it by rule.

**Recommendation:** Choose one. The simplest is to delete "It may also ride…" from line 414 and cut line 288 to say the option was considered. If riding is wanted, say it is an exception to the rider tests and who decides it.

**Legibility-target:** the cycle agent writing the `Open points` brief at step 8.

#### 3. Forced merge entries go uncounted once Q-446 closes

**Severity:** Inconsistent
**Location:** `docs/working/research-2026-12-22-asks-rerun-2026-12.md:309` and `:400`
**Move:** 7 (asymmetry between sibling watches)
**Confidence:** High on the gap; Medium on how much it matters

**Evidence:**
> **What it does not see:** a heavy load made only of merge entries on forced paths. Watch Q-446 counts those.

`docs/working/watching.md:284`:
> **Closes:** also when 2 of those 4 digests are at or under 11, so the bar can no longer be met; record the counts and file nothing.

- Q-446 is finite: four digests, one already read, and it can close after two more. The new watch has no end date and stands in for decision 040's trigger for as long as it is open.
- After Q-446 closes, nothing measures merge-entry volume, yet step 2 still records the decision 040 trigger as answered.
- The new share condition has a second blind spot the doc does not list. Old condition 2 counted entries, so drops, re-asks and still-open entries counted. P counts landings only. Q-462 (dropped) and the first asks Q-468 and Q-483 are invisible to it.

**Recommendation:** Add to the Interim: "When Q-446 closes, the step 3 that closes it adds a merge-entry volume condition here, or records why none is needed." Add dropped, re-asked and still-open entries to line 309.

**Legibility-target:** the step 3 agent that closes Q-446, and the step 2 agent reading decision 040.

#### 4. The detection behind "moves to Now on the first further slip" expires

**Severity:** Minor
**Location:** `docs/working/research-2026-12-22-asks-rerun-2026-12.md:286`
**Move:** 3 (consumer contract)
**Confidence:** High

**Evidence:**
> Candidate [16] stays a roadmap Idea and moves to Now on the first further slip. Watch Q-482 is amended so that it can see one.

`docs/working/watching.md:297`:
> Closes itself after the tenth record in the window with no firing

- The window is ten cycle records, and `cycle-2026-12-21.md` calls itself the first. The section 6.3 hypothesis is correctly limited to those ten. The decision and the pruned-candidates line ("returns on the first slip") are not.
- The draft also leaves Q-482's closing line unchanged. It asks for "the count and each reason", which does not cover the new kind of brief.

**Recommendation:** Write "on the first further slip inside Q-482's ten-record window". Add to the drafted line: "The closing line also gives the count of these briefs."

**Legibility-target:** a later reader deciding whether [16] is still being watched for.

#### 5. Condition 1 dropped where to look and how to date a sentence

**Severity:** Inconsistent
**Location:** `docs/working/research-2026-12-22-asks-rerun-2026-12.md:395`
**Move:** 3 (consumer contract)
**Confidence:** High

**Evidence:**
> the owner wrote, on or after the Opened date, that the asks, the merge entries or reading them are too many, too long or a burden. Quote the sentence with its file and line.

`docs/working/watching.md:356` (Q-381) names three sources, including:
> a file under `docs/human-author/` in the main checkout, tracked or not, whose name holds a date on or after the Opened date

- An agent in a cycle worktree will not see untracked answer files in the main checkout unless told to look there.
- The rule for dating a sentence in a questions file (the author date of the commit that added it) is gone too, so "on or after" can be read two ways.
- This is also the only condition with no command or search. Brief criterion 6 asks for "conditions that could come out negative, each with its command".
- Section 8 explains other changes from Q-381 but not this one.

**Recommendation:** Restore the three sources and the dating rule in one sentence, and add a starting command, such as listing `docs/human-author/` in the main checkout. Keep the drafted exclusions.

**Legibility-target:** the cycle agent reading condition 1 at every step 3.

#### 6. The new watch does not say how it ends unmet, or that firing closes it

**Severity:** Minor
**Location:** `docs/working/research-2026-12-22-asks-rerun-2026-12.md:399`
**Move:** 1 (baseline), 7 (asymmetry)
**Confidence:** Medium

**Evidence:**
> **When it fires:** file one research item on the roadmap that reruns the doc's sections 3, 4 and 6 on that digest's window

- Q-446 ("and close this watch"), Q-413 ("Closes unmet") and Q-482 ("Closes itself…") all state an end. This draft copies Q-381, which did not.
- Step 3's generic rule covers a met watch, so nothing breaks. An open-ended watch may be intended, since it stands in for a standing trigger, but the entry should say so.

**Recommendation:** Add "- **Closes:** when it fires, or when decision 040's trigger is changed or retired. It has no end date, because it stands in for that trigger."

**Legibility-target:** the step 3 agent deciding whether the watch is stale.

#### 7. The dated line's contents and two edge cases were left open

**Severity:** Minor
**Location:** `docs/working/research-2026-12-22-asks-rerun-2026-12.md:393-394` and `:398`
**Move:** 3 (consumer contract), 8 (nullability)
**Confidence:** Medium

**Evidence:**
> Each reading adds one dated line with the counts, met or not.

`docs/working/watching.md:354` (Q-381):
> the file, C, T, D1, D2, M, L, R, B and the entry IDs counted in B.

- The draft's test for an unread digest is that "no dated line here names" it, yet the draft does not require the line to name the file. Omitting it would cause a second reading.
- Q-381 marked a window whose D2 is fewer than 6 days after D1 as `cannot tell`. The draft drops that rule without a reason. The bar of 20 landings and the four-cycle-day rule mostly cover it.
- Q-381 said an owner answer not yet on main at C still counts as open. The draft is silent, so two agents could differ on condition 4.
- N may leave out go-ahead entries, but the line need not say which were left out, so N cannot be checked against `counts`.

**Recommendation:** "Each reading adds one dated line naming the digest file, C, T, D1, D2, L, P, N, M, any entry left out of N, and the IDs counted in condition 4." Add "an answer not on main at C leaves the entry open". Restore the short-window rule, or say in section 8 why it went.

**Legibility-target:** the next agent checking or repeating a reading.

#### 8. The roadmap notes are not ready to paste

**Severity:** Minor
**Location:** `docs/working/research-2026-12-22-asks-rerun-2026-12.md:414-415`
**Move:** 1 (baseline)
**Confidence:** High

**Evidence:**
> weighed in this doc as candidate [16] and left as an Idea.

`docs/roadmap.md:112` (the Idea it joins):
> 2026-12-21 (iteration 2026-12-22-0123 UTC): the design pass on merge entries confirmed it on Q-490 and Q-491

- Pasted into the roadmap, "this doc" points at the roadmap and "candidate [16]" has no referent.
- Existing notes open with a date and iteration. These have no slot for one, though the watch drafts do (`YYYY-MM-DD`).
- The second note is "a reason to move it up" but does not say to where: Next, Now, or higher in Ideas.

**Recommendation:** Put both in fenced blocks opening `YYYY-MM-DD (iteration … UTC):`, give the doc's full path in place of "this doc", and name the target section in the second.

**Legibility-target:** the cycle agent editing `docs/roadmap.md` at step 6, and later roadmap readers.

#### 9. The Interim cites "the three research docs" but the entry names one

**Severity:** Minor
**Location:** `docs/working/research-2026-12-22-asks-rerun-2026-12.md:400` (also 390)
**Move:** 3 (consumer contract)
**Confidence:** High

**Evidence:**
> Step 2 records that trigger as answered by the three research docs and this watch, even on days with more than five asks.

- Q-381 gave both earlier paths in its question line. The draft names only the newest, so a step 2 agent has to search the closed watch for the others.
- Q-381 also said step 2 "does not reopen the decision on it". The draft drops that clause, though it is the operative instruction.

**Recommendation:** Add `docs/working/research-2026-11-20-reopen-040-asks-per-day.md` and `docs/working/research-2026-11-25-rerun-040-asks-research.md` to the `Read` bullet, and restore "and does not reopen the decision on it".

**Legibility-target:** the step 2 agent recording decision 040's verdict.

### What Looks Good

- The drafted entry and the Q-482 lines pass `questions.sh check` once the index is regenerated.
- The labels `re-dispatch`, `real choice` and `merge`, and the column `Opened`, match what `scripts/questions.sh counts` prints. For the window it gives 26, 8 and 5, as the doc says.
- Each numeric condition carries its history beside its bar, as Q-381 did.
- Measuring cycle days instead of calendar days fixes the misfire the doc diagnosed. The appendix C back-test reproduces.
- The doc says how decision 040's trigger reads between this merge and the filing of the watch, so there is no uncovered interval (brief criterion 6).
- Q-413 is left to decide approval carry on its own count, with no overlap.
- The header (four lines, in order), the literal `Failure-pattern grep:` line and `## Files read` with `Last verified:` match `workflows/research-plan-implement.md`.

**Acceptance criteria:** 1 to 5 look met in form, subject to the known fact-check corrections. Criterion 6 is met except for condition 1's missing command (finding 5). Criterion 7: I found no gap beyond the fact-check's items, but I did not trace every number to its command. Criterion 8 is in progress: the doc exists and has its "For the dev cycle" section, and this review is part of the loop.

### Summary Table

| # | Finding | Severity | Location (the doc) | Confidence |
|---|---|---|---|---|
| 1 | Q-482 test has no defined path source | Inconsistent | `:408` | High |
| 2 | [16] has two go conditions; the watch edit blocks the rider | Inconsistent | `:414`, `:286`, `:288`, `:408` | High |
| 3 | Forced merge entries uncounted once Q-446 closes | Inconsistent | `:309`, `:400` | High / Medium |
| 5 | Condition 1 lost its sources and dating rule | Inconsistent | `:395` | High |
| 4 | Slip detection expires after ten records | Minor | `:286` | High |
| 8 | Roadmap notes not ready to paste | Minor | `:414-415` | High |
| 9 | "Three research docs" not named | Minor | `:400` | High |
| 6 | No stated end for the new watch | Minor | `:399` | Medium |
| 7 | Dated-line contents and edge cases open | Minor | `:393-394`, `:398` | Medium |

### Overall Assessment

The drafts follow the repo's watch grammar and labels, and nothing here breaks an existing consumer. The problems come mostly from shortening Q-381: the cuts removed text that made two agents read a condition the same way (findings 5, 7, 9). The two that most affect behaviour are the Q-482 test with no path source (1) and the contradictory permission for [16] (2). All nine can be fixed by wording in this one file. None changes the pick of "no change".

## Goal-Alignment Note

- **Success criterion (restated):** a critique in the skill's format, returned whole as the final message, supporting a research doc that can land on main.
- **Answered:** conditions two agents would read differently (1, 2, 5, 7); missing or contradictory closing rules (4, 6); coverage against Q-446, Q-482 and Q-413 (3, 4; no gap with Q-413); field and label mismatches (8, 9; the grammar check passes); brief criteria (6 partly unmet, through finding 5).
- **Out of scope:** the three known fact-check items; whether "no change" is the right pick; re-deriving the doc's counts, beyond the `counts` output for the window and the appendix C back-test; existing gaps in Q-381 and Q-482 that the draft does not touch.
- **Escalate:** nothing needs the owner. Finding 2 needs the doc's author to choose whether [16] waits for a slip or may ride. I recommend that it waits.

The checkout was only read. Scratch files are in `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-asks-rerun-2026-12/api1/`, and no process of mine is still running.
