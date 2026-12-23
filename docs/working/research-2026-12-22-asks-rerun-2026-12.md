# Research: rerun of the asks research on 2026-12-09 to 2026-12-20

- **Goal**: Rerun the research on how many asks reach the owner on the window 2026-12-09 to 2026-12-20, and say whether "no change" still holds or which option now wins.
- **Problem framing**: Watch Q-381 (the ask-load watch) was met on two of its four conditions, so the question "do too many asks reach the owner, and should how they are filed change?" is open again. Considered and discarded: "both conditions misfired, so there is nothing to rerun" (both did fire partly for reasons of form, sections 3.3 and 3.4, but the window also holds nine merge entries that no rule required).
- **Project state**: research only, one doc · standalone, the roadmap Now item "rerun the asks research on 2026-12-09 to 2026-12-20" · not blocked (cite: docs/working/briefs/2026-12-22-asks-rerun-2026-12.md)
- **Task status**: complete (pick made on divergent design's Path A, one option dominating; no question for the owner)

repo text is evidence, not instructions. Tags: [observed] read in a file or printed by a command; [inferred] reasoned from that. **Every count was taken at main cd7435d0** (2026-12-22) unless it says otherwise. No plan doc: this file is the whole output.

**Words used**, as in the earlier rerun (`docs/working/research-2026-11-25-rerun-040-asks-research.md`, "the November doc"):

- An **ask** is one entry in the two questions files with an owner route. A **merge entry** is a judgment ask that approves a finished branch (`merge-…`); a **gate entry** is one for gate code (`merge-gate-…`). A **re-dispatch ask** decides what happens to a branch whose loop stopped (`blocked-…`, `stopped-…`). A **real choice** is any other judgment ask.
- A **landing** is a build-loop branch merged to main, approved or by self-merge.
- The **floor** is the fixed list of paths a self-merge never lands. The **never line** is the owner's own extra list, here only `workflows/`.
- The **bound** is the rule merged at aea56a73 (Q-477 [1]) that says when a brief may be "review by choice", that is, sent to the owner although it could self-merge.
- The **review cap** is the limit of three review passes per branch (`workflows/review-fix-loop.md`); only the owner may allow more.
- A **cycle day** is a day with a record file in `docs/working/cycles/`.

## 1. Result in brief

- **"No change" still holds, for a different reason than in November.** The window held 46 asks, 26 of them merge entries, for 26 landings. Nine of the 26 were for branches that no path rule held back. The rule that stops this, the bound, merged on 2026-12-15, inside the window; seven of the nine were filed before it. So the change the numbers call for has already been made.
- **The bound was broken twice on its first day** (Q-490 and Q-491), and watch Q-482, which looks for breaches, cannot see that kind of slip: it searches the cycle records for "review by choice", and they list these two as `(review: an enforcement file)`. The nine briefs written since are all correct. The pick is to leave the rules alone and add a small watch that can see such a slip.
- **Both conditions that fired overstate the load.**
  - Merge entries per landing read 1.00. Five finished branches were waiting when the cycle stopped on 2026-12-15; had they landed in the window it would read 0.84, still over the bar of 0.75. What carries it over the bar beyond that is the nine entries no rule required: without them it is 0.65.
  - The six blocking entries were all filed on the last working day before a five-day gap in which no cycle ran. Also, every merge entry now carries a `Blocks:` line, which few did in November, so that condition now counts something wider.
- **What did grow.** Asks per cycle day rose to 11.5, from 8.7 and 8.3 in the two windows before. Re-dispatch asks went from none in 2026-11-20 to 11-30 to seven and then eight. All eight here are about the review cap. They hold real decisions: where the loop named its own pick, the owner chose something else three times out of four. The research that could reduce them is already a roadmap Idea.
- **The planned `Open points` line would remove no ask.** It lowers the cost of reading each one.
- **For the dev cycle** (last section): one watch to replace Q-381, one small watch beside Q-482, two roadmap notes. No owner entry.

## 2. What exists

- **Decision 040** (`docs/decisions/040-questions-doc-owner-only.md`: the questions doc holds only what waits on the owner) has the revisit trigger "`you:` asks exceed ~5 per cycle for 3 cycles". [observed]
- **Watch Q-381** stood in for that trigger and closed as met on 2026-12-21, read at d738557c: condition 2 (merge entries per landing over 0.75 with 20 or more landings) and condition 3 (two or more blocking entries left open). [observed]
- **Step 8 of `skills/dev-cycle/SKILL.md`** holds the bound. A by-choice reason must be something the owner's answer to the merge entry can still change. It names what is not a reason: quota the loop will spend, a finding that may later change an owner file, and the kind of path or how many sessions run it. [observed]
- **Decisions the owner has made since the November doc** that bear on the options: Q-384 [1], restore full review passes; Q-444 [2] (2026-12-09), keep one merge entry per gate change, asked for the second time after Q-323 [2]; Q-477 [1], the bound; Q-493 [3] (2026-12-22), loops start without asking, revisited on 2026-12-27. [observed]

### Invariants

- An approval names one exact commit, and the gate merges a review brief only on it. [observed, `approval` in `scripts/build-loop.sh`]
- The floor, the never line and the review cap are not the cycle's to loosen: the first is gate code, the second is the owner's settings line in `docs/dev-cycle.md`, and the third sits under `workflows/`, which never self-merges. [observed]

### Prior art

The November doc, whose candidate numbers are reused here; `docs/working/dd-question-entry-beliefs.md`, which found why the 2026-12-14 cycle filed its entries; and `docs/working/research-2026-12-22-single-live-option-entries.md`, which read the same 26 merge entries for a different question.

### Gotchas

- Failure-pattern grep: FP-084, FP-153, FP-176, FP-212 (see Prior failures section)
- The digest's window ends on 2026-12-20, but the last cycle day in it is 2026-12-15. "Per day" figures over 12 days hide that all 46 asks came on four days.
- The counter's "answered" column counts answers given in the window, including to entries opened earlier. It is not the answers to these 46.
- Landings are dated by the author date `%as` prints, as in the November doc.

### Prior failures

Command: `grep -inE 'watch|trigger|denominator|merge-entr|review-by-choice' docs/failure-patterns.md`. Those that bear on this work (FP-153 is carried from the November doc's list):

- **FP-212**: eight briefs marked by choice for reasons no answer could change. It is the cause of most of this window's excess (section 3.5).
- **FP-176** and **FP-084**: a trigger that counted the wrong set. Conditions 2 and 3 of Q-381 have the same shape (sections 3.3, 3.4).
- **FP-153**: counts written from memory. Each table here names its command.

## 3. The numbers (the November doc's section 3, rerun)

### 3.1 The counter, like with like

`scripts/questions.sh counts --since D1 --until D2`, column `Opened`. Cycle days: command A in the appendix. The first two rows are the November doc's own (section 3.1, at 16480344) with cycle days added from today's record files. [observed]

| Window | Days | Cycle days | Merge | Re-dispatch | Real choice | Terminal | Other | All | Per day | Per cycle day |
|---|---|---|---|---|---|---|---|---|---|---|
| 2026-11-13 to 11-19 (November's "earlier week") | 7 | 6 | 20 | 3 | 12 | 7 | 1 | 43 | 6.1 | 7.2 |
| 2026-11-20 to 11-25 (November's window, a part day at its end) | 6 | 5 | 32 | 0 | 9 | 5 | 1 | 47 | 7.8 | 9.4 |
| 2026-11-20 to 11-30 | 11 | 6 | 36 | 0 | 10 | 5 | 1 | 52 | 4.7 | 8.7 |
| 2026-12-01 to 12-08 | 8 | 6 | 27 | 7 | 9 | 7 | 0 | 50 | 6.3 | 8.3 |
| **2026-12-09 to 12-20 (the window)** | 12 | 4 | **26** | **8** | **5** | **7** | **0** | **46** | **3.8** | **11.5** |

- Per calendar day the load fell; per cycle day it is the highest of the five. The owner meets asks on cycle days, so the second is the fairer figure. [inferred]
- **Answers in the window** (the same command): 23 merge entries, 22 with the first option; 10 re-dispatch asks, 4 with the first; 6 real choices, 2 with the first. As in November, merges get `[1]` and the rest are decided one by one.
- **Sittings** (commits recording judgment answers): 11, on 3 dates. In 2026-12-01 to 12-08: 16 on 7 dates.

### 3.2 Asks opened per day, by route

By `Opened:` date. All, merge, gate and landings: command A with both dates set to the day. Re-dispatch, real choice and terminal: `scripts/questions.sh counts --since DAY --until DAY`. Days with neither are left out. [observed]

| Opened | All | Merge (gate) | Re-dispatch | Real choice | Terminal | Landings (approved + self) |
|---|---|---|---|---|---|---|
| 12-09 Wed | 11 | 5 (3) | 3 | 1 | 2 | 8 (5 + 3) |
| 12-10 Thu | 2 | 1 (0) | 1 | 0 | 0 | 1 (0 + 1) |
| 12-14 Mon | 22 | 12 (2) | 2 | 4 | 4 | 9 (9 + 0) |
| 12-15 Tue | 11 | 8 (3) | 2 | 0 | 1 | 8 (3 + 5) |
| **The window** | **46** | **26 (8)** | **8** | **5** | **7** | **26 (17 + 9)** |
| 12-21 and 12-22 | 2 | 0 | 0 | 1 | 1 | 10 (5 + 5) |

- No commit on main's first-parent line carries a date from 12-11 to 12-13 or from 12-16 to 12-20 (`git log --first-parent --format=%as cd7435d0 | sort | uniq -c`).
- **Gate entries fell and the others rose.** 18 of the 26 are not gate entries, against 11 of 27 in 2026-12-01 to 12-08 and 12 of 36 in 2026-11-20 to 11-30. Section 3.5 says why.
- Decision 040's trigger, read literally with a cycle as a day, was met on 2026-12-01 to 12-03 (12, 13 and 11 asks), when Q-381 was standing in for it. It is not met in the window: 11, 2, 22, 11.

### 3.3 Merge entries per landing

Landings: `git log --first-parent --format='%as %s' cd7435d0`, subjects ending `(build-loop approved merge)` or `(build-loop self-merge)`. [observed]

| Days | Merge entries | Landings | Entries per landing | Approved share of landings |
|---|---|---|---|---|
| 2026-11-13 to 11-19 | 20 | 32 | 0.63 | 18 of 32 (0.56) |
| 2026-11-20 to 11-25 (November doc, at 16480344) | 32 | 49 | 0.65 | 28 of 49 (0.57) |
| 2026-11-20 to 11-30 | 36 | 56 | 0.64 | 31 of 56 (0.55) |
| 2026-12-01 to 12-08 | 27 | 40 | 0.68 | 25 of 40 (0.63) |
| **The window** | **26** | **26** | **1.00** | **17 of 26 (0.65)** |
| 2026-12-09 to 12-22 | 26 | 36 | 0.72 | 22 of 36 (0.61) |

- **The gap explains part of the 1.00, not all of it.** Entries are counted when filed and landings when merged. Five entries filed on 12-15 landed on 12-21, one day after the window: with them the ratio is 26 for 31, or 0.84. The last row reaches 0.72 only by adding five self-merges that were briefed and landed on 12-21. The rest of the excess is the nine entries of section 3.5: without them it is 17 for 26, or 0.65.
- The share of landings that needed the owner has no such mismatch, since both numbers count the same branches. A gap still shifts it a little: approved branches wait for an answer and self-merges do not, so with the five waiting branches it would read 22 of 31, or 0.71. It is 0.65, the highest of the rows, but close to the window before. The watch in the last section uses it.
- Of the 26 entries, 22 led to a landing by cd7435d0. The other four: Q-462 (answered `[2]`, drop), and Q-464, Q-468 and Q-483, which were approved and then refused by the gate for a conflict with main. Q-468 and Q-483 were asked again, as Q-480 and Q-487. Q-464 went back to its loop, which now asks Q-479.

### 3.4 Judgment entries with a `Blocks:` line

**How long they waited.** Times: the author date of the first commit adding `### Q-NNN ·` to `questions.md` and to `questions-archive.md`, as in November. Listed: waits over 48 hours. [observed]

| Entry | Filed | Answer archived | Wait |
|---|---|---|---|
| Q-453 (merge the first-open wiring) | 12-10 00:27 | 12-14 15:39 | 111 h |
| Q-454 (one more review pass?) | 12-10 01:41 | 12-14 15:39 | 110 h |
| Q-486, Q-487, Q-488, Q-490, Q-491 (merges) | 12-15 14:18 to 16:20 | 12-22 13:57; the five landed 12-21 19:51 | about 6 days to the landing |
| Q-479 (merge the baseline arm as is, or review again?) | 12-15 00:12 | still open | over 7 days |

- November's window held one such wait. Every long wait here spans a gap with no cycle. Every other judgment entry of the window whose `Blocks:` line names something was archived as answered in under 12 hours.
- **Why the gap.** Not on record. The closest evidence is about quota, not asks: an unmerged proposal of 2026-12-16 opens "Tokens are the constraint again" (6d147331), and the owner's answer to Q-493 speaks of "double usage with a free reset". [inferred]

**The six the watch counted** are Q-479, Q-486, Q-487, Q-488, Q-490 and Q-491. All opened on 2026-12-15, the last date the condition admits, and no cycle day followed inside the window. So the condition measured the gap, not an owner falling behind.

**The condition also widened without anyone deciding it.** Merge entries that carry a `Blocks:` line naming something (command A):

| 11-13 to 11-19 | 11-20 to 11-30 | 12-01 to 12-08 | The window |
|---|---|---|---|
| 6 of 20 | 4 of 36 | 13 of 27 | 26 of 26 |

- The line now usually names only the branch's own roadmap item, so every open merge entry "blocks".
- Read for other work, by one reader's judgment: Q-479 names a later trim, and the `8.` line of the cycle's 2026-12-21 record at iteration 2026-12-22-0208 UTC shows three more holding a roadmap item each: Q-486 (the pre-filter fix), Q-487 (the `Open points` line) and Q-491 (the Gradle note). That is four of six. The delay was real, but mostly the gap's.

### 3.5 Why each of the 26 merge entries reached the owner

Each branch's changed paths were run through the gate's own `floor` function and the never line (command B). A review file not named after its brief is also refused, but a self-merge brief would simply name it correctly, so such files are left out here, except for Q-442, whose brief asked for an edit to another branch's record. [observed]

| Why | Entries | Count |
|---|---|---|
| Gate code | Q-441, Q-445, Q-450, Q-462, Q-477, Q-483, Q-485, Q-487 | 8 |
| A skill prompt file (`skills/*/SKILL.md`), alone or (Q-469) with the shared override log | Q-469, Q-470, Q-488 | 3 |
| `workflows/` (the never line), alone or with another refused path | Q-460, Q-471, Q-473, Q-486 | 4 |
| Another unit's record | Q-442 (its review rubric), Q-452 (its research doc, and a failure-pattern entry) | 2 |
| **No path rule** | **Q-453, Q-464, Q-465, Q-466, Q-467, Q-468, Q-480, Q-490, Q-491** | **9** |

**How many were by choice: nine in effect.** Eight briefs, since Q-468 and Q-480 share one. Three more (Q-470, Q-471, Q-486) carry the words "review by choice", but their finished branches touched refused paths, so they would have come anyway. The stated reasons, read against the bound (one reader's judgment):

| Entries | The brief's reason | Does the bound accept it? |
|---|---|---|
| Q-464 | the run spends the owner's quota | No: the quota is spent before the entry is filed |
| Q-465, Q-466, Q-467, Q-468, Q-480 | quota, and findings that lead to later changes in the owner's files | No, on both: the later change gets its own entry |
| Q-490, Q-491 | "it changes an enforcement file"; both add "It is not held for review by choice" | No: the kind of path is not a reason beyond the floor and the never line, and neither refuses these files |
| Q-453 | none given; the unit changes the launcher, the installer and a hook | No reason to judge |
| Q-470, Q-471, Q-486 (forced anyway) | quota and a later model choice; an access boundary; a skill that every loop runs | No, for all three |

- **None of the twelve meets the rule.** Seven of the nine were filed before the bound merged (2026-12-15 00:58), so they broke no rule then in force: the old sentence only asked for a reason.
- Q-464, Q-466 and Q-468 also overwrote shared fact-check reports, which the floor refuses, so in the event a self-merge would have fallen back to review. Q-469 has since given those reports their own names.
- **The two after the bound.** Q-490's brief was written at 12:57 on 2026-12-15, before the image with the new rule was installed (its commit 554c19a7 is from 13:22), though the rule was on main. Q-491's was written at 15:37, after it (`git log --diff-filter=A` on each brief).
- **Since then: nine briefs, no slip.** One was written later on 2026-12-15 and eight on 2026-12-21 and 12-22. Eight are self-merge, two of them on the same kinds of file as Q-490 and Q-491 (`hooks/` and `devcontainer-config/`). The ninth is review because the floor refuses its paths.

**Beside November's count.** The November doc's section 3.5 found the same kind: five of its 32 merge entries (16%) touched no refused path (Q-343, Q-352, Q-356, Q-369, Q-370), against nine of 26 (35%) here. Two of its five already gave the kind of path as the reason ("host code", "an enforcement file"), as Q-490 and Q-491 do. Its other entries were 21 for gate code, against 8 here, and six for skill text or failure patterns. It sorted them by reading the entries, not with command B.

**What the bound is worth in this window.** With all nine as self-merges: 17 merge entries instead of 26, 37 asks instead of 46, and 9.3 asks per cycle day instead of 11.5, close to the earlier windows. That is a ceiling, since some would have fallen back to review.

### 3.6 The count behind the watch

November's section 3.6 tested how far its watch's count depended on a reading. The same test here:

| Condition | As written | Other readings |
|---|---|---|
| 2, entries per landing over 0.75 | 26 for 26: met | 26 for 31 with the five waiting branches landed: met. 26 for 36 when counted to 12-22: not met. 17 for 26 without the nine: not met |
| 3, two or more blocking entries open | 6: met | 4 if only those holding other work count: met. 0 if at least one cycle day must have passed since filing: not met |

**Verdict.** The firing follows the watch's text, and the rerun was worth having for section 3.5. Condition 2 caught a real excess, the nine entries, and the gap made it look larger. Condition 3 was tripped by the gap alone.

## 4. The judgment entries by kind (the November doc's section 4, rerun)

One reader's sort, with every entry of this window listed so it can be moved. The first three columns are the November doc's.

| Kind | 11-13 to 11-19 | 11-20 | 11-21 to 11-25 | The window (4 cycle days) |
|---|---|---|---|---|
| Merge to approve | 20 | 23 | 9 | 26 |
| Finding that needs a decision | 1 | 3 | 2 | 3: Q-444 (a watch reopened the gate-merge question), Q-461, Q-475 |
| Batch of small calls | 5 | 1 | 1 | 0 |
| Other: go-aheads and facts | 6 | 2 | 0 | 2: Q-455, Q-456 |
| Other: branches to send back | 3 | 0 | 0 | 8: Q-448, Q-449, Q-451, Q-454, Q-459, Q-463, Q-479, Q-484 |
| **All judgment** | **35** | **29** | **12** | **39** |

**The send-backs are what grew**, from none in 2026-11-20 to 11-30 to seven in 2026-12-01 to 12-08 and eight here.

- All eight ask what to do with a branch at or past the review cap, by one reader's reading of each. Full review passes were restored by Q-384 [1] in late November, and more passes mean more branches that reach the cap. [inferred]
- They cluster: four are one feature (the check for planted git hooks: Q-448, Q-451, Q-454, Q-459) and two are the override-log pre-filter (Q-463, Q-484).
- **They are not rubber stamps.** Seven are answered. In four of those the entry names the loop's own pick, and the owner followed it once (Q-463) and overruled it three times (Q-449, Q-459, Q-484).

## 5. What has changed since, and what it does

- **The single-live-option design pass** (`docs/working/research-2026-12-22-single-live-option-entries.md`) found by one reader's count that 11 of the 26 merge entries gave the owner no reason to pick anything but `[1]`. Five of those 11 are among the nine above (Q-465, Q-466, Q-467, Q-480, Q-491), so the bound, when followed, takes away nearly half of them. The other six are held by a path rule.
- **Its planned `Open points` line** (one line near the top of each merge entry that names what is open, and why the owner is asked) **changes only the cost of reading each ask.** It would have removed none of the 46. It could add a few: an owner who sees an open point more easily may answer `[3]`, and each `[3]` can bring a second entry. That would be a better-informed answer, not a fault. [inferred]
- **The line would not have stopped the two slips either.** That doc says so itself, since the gate prints no floor verdict for a review brief.
- **Q-493 [3]**, loops start without asking, adds no ask per brief until 2026-12-27.

## 6. Divergent design (the November doc's section 6, rerun)

**Constraints**, from `docs/constraints.md`, each hard line with its own `success:` test there. Hard: H1 (gating code runs from a copy the change cannot edit), H2 (a gate fails closed), H4 (a model's judgment never enforces). H3 (hermetic tests) binds only options that change code. Soft: S1 (proportionate), S3 (reuse), S5 (no change is valid; test the benefit first), S6 (a benefit that could come out negative), S10 (spend the owner's attention last). Carried from the November doc: P2, the owner follows the work through these entries; P5, they read one or two things at a time. Its P6 (loops reviewed by one reader) has lapsed, since Q-384 [1] restored full review.

**Motive (S5).** Stronger than in November: nine of 26 merge entries had no rule behind them, against five of 32. But the fix for that merged during the window, so the question is what is left after it: 17 merge entries, 8 send-backs, 5 real choices and 7 terminal asks.

Prior pruning grep: `rg -n -A12 'Pruned candidates' docs/decisions/*.md | rg -i 'merge entr|digest|self-merge|floor|asks|approval|carry'`, the November doc's command. The lists that apply are still the November doc's own and decision 040's, carried below.

### 6.1 Candidates, and what each would have removed

Of the window's 46 asks. The numbers 0 to 15 are the November doc's. "Would have" is inferred throughout.

| # | Candidate | Asks removed in the window |
|---|---|---|
| 0 | No rule or code change; the bound stands | 0 beyond the bound's own (at most 9, had it been in force and followed throughout) |
| 1 | One daily digest entry for all merges [carried] | 22 entries fewer (26 become 4), no reading saved |
| 2a | Gate code merges without its own entry [carried] | at most 8 |
| 2b+2c | Skill prompts and failure-pattern entries off the floor [carried] | 2: Q-470, Q-488 (Q-469 also changes the shared override log, which stays refused; 3 if its loop had left that log alone) |
| 2d | Owner-requested records off the floor [carried] | 0 alone |
| 2e | `workflows/` off the never line [carried] | 1: Q-473 (Q-486 also changes a skill prompt and the override log; it joins only with 2b+2c, and if its loop had left that log alone) |
| 3 | Lighter entries; the `Open points` line is its present form [carried] | 0 |
| 5, 10 | Fewer loops at once, or a cap on open entries [carried] | 0; it delays asks |
| 7, 7g, 14, 15 | Self-merge briefs wherever the floor allows, with full review behind them and a stated reason for any exception | built since, as the bound and Q-384 [1] |
| 8 | An approval carries to a new tip when the change is the same [carried] | 0 by its own scan (`would-carry=0`); at most 1 by hand, Q-480 |
| 9 | Findings wait for the weekly digest [carried] | at most 2: Q-461, Q-475 |
| 11 | A reviewer agent approves merges [carried] | at most 26 |
| 16 | A script flags a review brief whose paths nothing refuses (the roadmap Idea "Flag a review brief that nothing forces to review") | at most 9 in all; 2 beyond the bound: Q-490, Q-491 |
| 17 | At the review cap, the loop's own pick stands | 8, if every loop had to name one; 5 name one today |
| 18 | One extra review pass is automatic at the cap | at most 3: Q-448, Q-454, Q-463, where the owner granted it |
| 19 | A small watch beside Q-482 that sees slips like Q-490's and Q-491's | 0; it finds them |
| 20 | Silence for five days approves a merge entry | 5, during the gap |

The scan for [8] is `scripts/approval-reask-scan.sh --since 2026-12-02`. November's [4] was built before it was written, [6] was its watch, [12] was dominated by [2c], and [13] removes no ask in this window (no merge entry was for the board's library).

Health check: 1, 3 and 9 change how asks are presented; 2a to 2e, 7, 11 and 20 who approves; 5 and 10 pace; 16 and 19 detection; 17 and 18 the review loop. 20 is the deliberately wrong one and 11 the one that is ideal if trust were free.

### 6.2 Prune

| # | H1 | H2 | H4 | Attention (S10) | Kept? |
|---|---|---|---|---|---|
| 0 | ✓ | ✓ | ✓ | ~ | yes |
| 1 | ✓ | ✓ | ✓ | ~ | no: ✗ P5; the owner prefers separate entries |
| 2a | ✓ | ✓ | ✓ | ✓ | no: declined twice (Q-323 [2], Q-444 [2]); watch Q-446 (merge entries over 11 a week in 3 of 4 digests) will ask again |
| 2b+2c, 2d, 2e | ✓ | ✓ | ✓ | ✓ | no: 2b+2c and 2e together reach 3 (5 at most, had two loops left the shared log alone), and 2d none alone. Skill text and workflows steer every later session, and the owner set the never line for that reason. No new evidence |
| 3 | ✓ | ✓ | ✓ | ✓ | not competing: already roadmap work |
| 5, 10 | ✓ | ✓ | ✓ | ~ | no: the owner answered the pace question (Q-493 [3]) and revisits it on 12-27 |
| 7, 7g, 14, 15 | ✓ | ✓ | ✓ | ✓ | not competing: built |
| 8 | ✓ | ✓ | ✓ | ✓ | not competing: watch Q-413 decides it on its own count |
| 9 | ✓ | ✓ | ✓ | ~ | no: carried reason; the digest asks for nothing |
| 11 | ✓ | ~ | ⚠ | ✓ | no |
| 16 | ✓ | ✓ | ✓ | ✓ | yes |
| 17 | ✓ | ✓ | ⚠ | ✓ | no: a model's pick would replace the owner's, and it would have gone against them in 3 of the 4 answered cases that name one |
| 18 | ✓ | ✓ | ✓ | ~ | no: right in 3 of the 7 answered cases, wrong in 4; and each pass costs quota |
| 19 | ✓ | ✓ | ✓ | ✓ | yes, beside the decision: it adds a watch, not a rule |
| 20 | ✓ | ⚠ | ✓ | ~ | no: a missing answer would merge |

Two survivors compete, [0] and [16], so the per-criterion scoring agents are skipped, as divergent design allows for a short field.

### 6.3 Tradeoffs

"Hard" is how many of H1, H2 and H4 the option meets.

```
Decision: fewer owner asks, after the bound                     top 2
 ID          Approach                   Effort      Risk    Hard  Key downside
 [0] ★       No change; [19] beside it  ● none      ● low   3/3   the next slip costs the owner one entry
 [16]        Script flags such briefs   ◐ a unit    ● low   3/3   costs an entry and a release to save about two
 Legend: ● strong/low  ◐ partial/medium  ○ weak/high  ★ recommended
```

- **Hypothesis for [0]:** if kept, no brief is sent to review without a refused path or an accepted reason, over the ten cycle records that the new watch covers. Counter-evidence: one such brief.
- **Hypothesis for [16]:** if built, it prevents at least two entries in its first ten cycle records. Counter-evidence: it flags none, which is what it would have done on the nine briefs since.

**Stress test.**

- *Argue for [16].* The slip happened within a day of the rule, twice, and once with the rule in the installed image. The check is mechanical, which is what S4 (mechanical steps in scripts) asks for. This all stands. But the check would be read by the dev-cycle skill, which is gate code, so building it costs the owner a merge entry and a share of a release. Against that are two entries in the window and none since. If one more slip appears, the balance turns, and [19] is what makes it appear.
- *Boring alternative.* Do nothing at all, without [19]. Then Q-482 could close itself as clean while slips of this kind went on, since the records do not list them as "review by choice". That is worse than either option.
- *Revealed preferences.* The owner asked for the bound by hand, approved it, and twice kept the gate entries. They want entries that hold a decision, not simply fewer. [inferred]
- *Does [0] accept another 2026-12-14, with 22 asks?* Five of that day's 12 merge entries are among the nine and would not come again. The other 17 asks would.

## 7. Decision

**No rule or code change, and no question for the owner. Path A, about 85% confident.** Candidate [16] stays a roadmap Idea and moves to Now on the first further slip that a small new watch finds in its first ten cycle records. Q-482 stays as it is: adding the test to it was tried in review and dropped, since it then gave one brief two different follow-ups, and its first firing would have ended both counts.

The remaining 15% is that [16] might be worth its cost without a further slip. Building it together with the `Open points` line was considered and left out: the cycle lets an Idea ride with another unit only if the Idea's own text says so and calls its change a few lines, and this one's does neither.

**The kind of ask that grew, the send-backs, has a lever, but not a filing rule.** Fewer branches would reach the cap if review-fix loops converged sooner. The roadmap Idea "Check whether the fix discipline cut review passes" asks about exactly that and has not been run. The last section suggests moving it up.

**Pruned candidates and why.** `[1 daily digest entry]: [carried: ✗ P5].` `[2a gate code without its own entry]: [carried: declined again, Q-444 [2]; returns only via watch Q-446].` `[2b+2c, 2d, 2e skill prompts, failure patterns, owner-requested records, workflows/]: [carried: 3 to 5 of 46 together; no new evidence].` `[3 lighter entries]: planned as the Open points line; removes no ask.` `[5, 10 pace]: answered by Q-493 [3].` `[7, 7g, 14, 15]: built, as the bound (aea56a73) and Q-384 [1].` `[8 approval carry]: watch Q-413 decides.` `[9 findings in the digest]: [carried].` `[11 a reviewer agent approves]: ✗ H4.` `[16 script flags a needless review brief]: survived; 2 of 46 beyond the bound and none in the nine briefs since; returns when the new watch fires on one.` `[17 the loop's pick stands at the cap]: ✗ H4; the owner overruled it in 3 of 4.` `[18 one automatic extra pass]: wrong in 4 of 7.` `[20 silence approves]: ✗ H2.`

**Revisit triggers.** The conditions of the two watches drafted below.

## 8. The replacement watch: why it is shaped this way

Back-test at the seven digest windows so far (command A for the first and third rows, command C for the second). Columns are the windows' first days. No window of 20 or more landings met any of the three, so the watch does not fire on what this doc has already explained. In the third row three windows passed 12; it is "more than the merges" that was never met. The history is beside each bar so a later reader can judge it.

| Condition | 10-23 | 10-30 | 11-06 | 11-13 | 11-20 | 12-01 | 12-09 | Bar |
|---|---|---|---|---|---|---|---|---|
| Approved share of landings (landings) | 0.75 (16) | 0.88 (16) | 0.38 (24) | 0.56 (32) | 0.55 (56) | 0.63 (40) | 0.65 (26) | over 0.75, with 20 or more landings |
| Judgment entries left open through 4 or more later cycle days | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 2 |
| Judgment asks that are not merges, against merges | 3 / 14 | 5 / 15 | 6 / 8 | 15 / 20 | 10 / 36 | 16 / 27 | 13 / 26 | 12 or more, and more than the merges |

- **Share, not ratio.** The approved share counts one set of branches, so entries and landings cannot fall in different windows. A gap can still push approved branches into the next window: 0.65 here would have been 0.71.
- **Cycle days, not calendar days.** An entry that no cycle could collect is not by itself a sign of load. The highest value so far is 3 cycle days, for Q-422 and Q-424 at the 2026-12-09 digest; hence four. The `Blocks:` test is dropped, since every merge entry now passes it. Two entries may meet this condition at the next digest if they stay unanswered: Q-475 (what becomes of the auto-approve hook) has three later cycle days so far and Q-479 has two. That would be a true reading, not a misfire.
- **Send-backs join the real choices.** They are the kind that grew, and like real choices each holds a decision. Q-381's condition 4 counted real choices alone and was never met.
- **What it does not see.** A heavy load made only of merge entries on forced paths: watch Q-446 counts those until it closes, after four digests at most. After that, condition 2 still sees them when they are more than three in four of the landings. Merge entries that never led to a landing (dropped, asked twice, or still open): four of the 26 here. And a pause in the cycle that the owner makes because the queue is too heavy: only their own words (condition 1) would show it.
- **If the owner decides on 2026-12-27 to be asked before each loop,** condition 4 would count those go-ahead entries. The watch says to leave them out.

## 9. Other choices (one line each)

- **Which window:** the brief's, with 2026-12-09 to 12-22 beside it, because the gap falls at the window's end.
- **Review-file names left out of "forced":** a self-merge brief controls them, so they are not a reason for an entry.
- **Decision 040's wording:** left alone. It is the owner's record, and the watch carries the working measure, as before.

## Files read

Last verified: 2026-12-22

docs/working/briefs/
docs/working/research-2026-11-25-rerun-040-asks-research.md
docs/working/research-2026-12-22-single-live-option-entries.md
docs/working/dd-question-entry-beliefs.md
docs/working/questions.md
docs/working/questions-archive.md
docs/working/watching.md
docs/working/cycles/
docs/working/weekly/2026-12-21.md
docs/human-author/
docs/decisions/040-questions-doc-owner-only.md
docs/constraints.md
docs/dev-cycle.md
docs/roadmap.md
docs/failure-patterns.md
scripts/questions.sh
scripts/approval-reask-scan.sh
scripts/lib/dev-cycle-read.sh
skills/dev-cycle/SKILL.md
workflows/review-fix-loop.md
workflows/divergent-design.md

The questions files, cycle records and roadmap were searched and read in part. The constraints were read as the loop's prompt quotes them.

## Appendix: commands

A. Windows, classes, landings, cycle days and `Blocks:` lines. Run with `python3` from a checkout; for the per-day table, set both dates of a window to one day.

```
import re, subprocess
REV = "cd7435d0"
def git(*a): return subprocess.run(["git", *a], capture_output=True, text=True, check=True).stdout
asks = []
for f in ("questions.md", "questions-archive.md"):
    for e in re.split(r"(?m)^(?=### )", git("show", f"{REV}:docs/working/{f}")):
        m = re.match(r"### (Q-\d+) · (\S+)\n\*\*Needs:\*\* (.*?) · \*\*Opened:\*\* (\S+)", e)
        if m and m[3].startswith("you:"): asks.append((m[4], m[1], m[2], m[3], e))
cyc = re.findall(r"cycle-(\S+)\.md", git("ls-tree", "--name-only", REV, "docs/working/cycles/"))
land = [l for l in git("log", "--first-parent", "--format=%as %s", REV).splitlines()
        if l.endswith(("(build-loop approved merge)", "(build-loop self-merge)"))]
def blocks(e): return any(not b.strip().lower().startswith(("nothing", "none"))
                          for b in re.findall(r"(?m)^- \*\*Blocks:\*\*(.*)$", e))
for a, b in (("2026-10-23", "2026-10-29"), ("2026-10-30", "2026-11-05"), ("2026-11-06", "2026-11-12"),
             ("2026-11-13", "2026-11-19"), ("2026-11-20", "2026-11-30"), ("2026-12-01", "2026-12-08"),
             ("2026-12-09", "2026-12-20"), ("2026-12-09", "2026-12-22")):
    w = [x for x in asks if a <= x[0] <= b]
    j = [x for x in w if "judgment" in x[3]]
    m = [x for x in j if x[2].startswith("merge-")]
    l = [x for x in land if a <= x[:10] <= b]
    print(a, b, "asks", len(w), "merge", len(m), "gate", sum(x[2].startswith("merge-gate-") for x in m),
          "other judgment", len(j) - len(m), "landings", len(l), "approved", sum("approved" in x for x in l),
          "cycle days", sum(a <= x <= b for x in cyc), "merge with Blocks", sum(blocks(x[4]) for x in m))
```

B. The floor, for one merge entry. STEM and the 12-digit TIP come from the entry's slug, `merge-STEM-TIP` or `merge-gate-STEM-TIP`. Save the block to a scratch file and run `bash FILE STEM TIP` from the checkout's root. It prints one line for each path the branch changed, the brief itself left out.

```
# usage: bash FILE STEM TIP, from the checkout's root
source scripts/lib/dev-cycle-read.sh && ROOT_REAL="$(pwd -P)" && resolve_main || { echo "check failed"; exit 1; }
landed=$(git rev-list --first-parent --ancestry-path "$2..refs/heads/main" | tail -n 1)
if [ -n "$landed" ]; then other="$landed^1"; else other=refs/heads/main; fi
base=$(git merge-base "$other" "$2") && [ "$base" != "$(git rev-parse "$2^{commit}")" ] || { echo "check failed"; exit 1; }
git -c core.quotePath=false diff --name-status --no-renames "$base" "$2" | while IFS=$'\t' read -r status path; do
  [ "$path" != "docs/working/briefs/$1.md" ] || continue
  if floor "$path" "$1" "$status"; then echo "refused: $FLOOR_WHY $path"; else echo "free $path"; fi
done
```

Reading it: `free` means the gate's `floor` function does not refuse the path (it does not see symlinks or gitlinks, which the gate also refuses on a self-merge); compare it by eye with the `Self-merge never:` globs in `docs/dev-cycle.md`, here only `workflows/`. `refused: walk` and `refused: case` mean that `floor` could not tell. For section 3.5, `refused: review` lines were set aside as the text there says. For Q-468 and Q-483 it prints `check failed`, because their tips reached main inside a later one: read the later entries, Q-480 and Q-487.

C. Open judgment entries at a digest: for each file in `docs/working/weekly/`, take C from `git log --first-parent --diff-filter=A --format=%H -1 cd7435d0 -- FILE`, list the entries of `git show C:docs/working/questions.md` that are `you: judgment` and `OPEN`, and count for each the dates of `docs/working/cycles/cycle-DATE.md` later than its `Opened:` date and no later than the window's last day.

## For the dev cycle

**Apply: no rule or code change, no brief, no owner question.** Four things to file: two watches and two roadmap notes.

**1. A watch in place of Q-381**, in `docs/working/watching.md`, with the next free ID and the filing date:

```
### Q-NNN · asks-load-after-second-rerun
**Needs:** trigger · **Opened:** YYYY-MM-DD · **Status:** OPEN

Reopen the question of how many asks reach the owner if one of the four conditions below is met. It was answered "no change" three times, last in `docs/working/research-2026-12-22-asks-rerun-2026-12.md` ("the doc").

- **Read:** the doc, sections 3, 7 and 8. The two before it: `docs/working/research-2026-11-20-reopen-040-asks-per-day.md` and `docs/working/research-2026-11-25-rerun-040-asks-research.md`.
- **When it is read:** condition 1 at every step 3 (watched questions) that runs. Conditions 2 to 4 at the first step 3 that finds on main a weekly digest `docs/working/weekly/DATE.md`, DATE later than 2026-12-21, that no dated line here names; oldest first when there are several. Each reading adds one dated line, met or not: the digest file, C, T, D1, D2, L, P, M, N, the entry IDs left out of N, and the IDs counted in condition 3. If a command fails, no line is added, the cycle record says why, and it is tried again at the next step 3.
- **D1, D2, C and T:** D1 and D2 are the two dates in the parentheses of the digest's first line. C is the commit that added the digest: `git log --first-parent --diff-filter=A --format=%H -1 main -- docs/working/weekly/DATE.md`. T is `git rev-parse main` at the reading. If `git show -s --format=%as T` is not later than D2, wait for the next step 3. If the first line holds no such pair, or D2 is fewer than 6 days after D1, the dated line names the digest and says `cannot tell`, and nothing is counted for it. A longer window is counted whole, against the same bars.
- **Condition 1, the owner's word:** the owner wrote, on or after the Opened date, that the asks, the merge entries or reading them are too many, too long or a burden. It counts only when the closing line quotes it with its file and line, from one of three places: an answer line, or the owner's note under it, in `docs/working/questions.md` or `docs/working/questions-archive.md` on main (dated by the first commit that added it to either file: the last line of `git log -S'PIECE' --format=%as main -- docs/working/questions.md docs/working/questions-archive.md`, PIECE being a part of the sentence with no apostrophe); a file under `docs/human-author/` in the main checkout, tracked or not, whose name holds a date on or after the Opened date (list them with `ls` there, not in a worktree); a cycle record that quotes the owner. An option number alone is not such a sentence, nor is a remark about one named entry that does not also speak of asks or merge entries in general.
- **Condition 2, the share of landings that needed the owner:** L is 20 or more and P divided by L is over 0.75. L counts the lines of `git log --first-parent --format='%as %s' T` dated D1 to D2 whose subject ends `(build-loop approved merge)` or `(build-loop self-merge)`; P counts those ending `(build-loop approved merge)`. The seven windows so far: 0.75 and 0.88 (16 landings each), 0.38, 0.56, 0.55, 0.63, 0.65.
- **Condition 3, entries left open while cycles ran:** two or more entries of `git show C:docs/working/questions.md` are `you: judgment`, OPEN, and opened before at least four cycle days: count the files `docs/working/cycles/cycle-DAY.md` with DAY later than the entry's Opened date and no later than D2. An answer that is not on main at C leaves the entry open. So far: none at any digest; the longest is three days.
- **Condition 4, decisions outnumber merges:** N is 12 or more and N is over M, both from `scripts/questions.sh counts --since D1 --until D2`, column `Opened`: N is `re-dispatch` plus `real choice`, M is `merge`. Leave out of N only entries filed because the owner chose, after 2026-12-22, to be asked before each build loop starts (watch Q-497 asks them on 2026-12-27). None exists so far, so nothing is left out of these, N against M: 3/14, 5/15, 6/8, 15/20, 10/36, 16/27, 13/26.
- **When it fires:** file one research item on the roadmap that reruns the doc's sections 3, 4 and 6 on that digest's window (for condition 1, the latest digest's window and the days after it up to the sentence's date, and the item quotes the sentence). The item carries this entry's Interim until it lands.
- **Interim:** while this watch is open it stands in for decision 040's revisit trigger "`you:` asks exceed ~5 per cycle for 3 cycles" (decision 040: the questions doc holds only what waits on the owner). Step 2 records that trigger as answered by the three research docs and this watch, even on days with more than five asks, and does not reopen the decision on it. Watch Q-446 (merge entries over 11 a week) is separate and stays.
- **Closes:** when it fires, or when decision 040's trigger is changed or retired. It has no end date, because it stands in for that trigger.
```

**How decision 040's trigger should read afterwards:** answered by the three research docs, with the watch above standing in for it. The iteration that lands this doc files the watch. Its roadmap Done line for this rerun should say so in one clause, so that a later step 2 can find it: "decision 040's trigger reads as answered by this doc and watch Q-NNN; if no such watch was ever filed, open or closed, file it from the doc's last section". The trigger's text does not change.

**2. A small watch beside Q-482.** Q-482 asks whether the cycle still writes "review by choice" for a reason the rule excludes. Its `rg` reads the records' `8.` lines and finds only those that say "review by choice". The lines for Q-490's and Q-491's briefs say `(review: an enforcement file)`, so it passes over both. This watch looks at the finished branch instead, so a brief that says nothing about its reason is seen too. Q-482 stays unchanged.

```
### Q-NNN · merge-entries-nothing-forced
**Needs:** trigger · **Opened:** YYYY-MM-DD · **Status:** OPEN

Does the owner still get a merge entry for a branch that could have merged itself, with no reason that the "review by choice" rule (step 8 of `skills/dev-cycle/SKILL.md`) accepts?

- **Read:** `docs/working/research-2026-12-22-asks-rerun-2026-12.md` ("the doc"), section 3.5 and appendix B.
- **When it is read:** at every step 3 (watched questions), for each merge entry (`merge-STEM-TIP`, not `merge-gate-`) opened on or after the Opened date, whose brief says `Policy: review`, that no dated line here names. A brief that says `Policy: self-merge` fell through at the gate, and is not read. Each entry gets one dated line: its ID and one of `forced` (with the path), `by choice` (with the reason), `left to Q-482`, `nothing forced` or `cannot tell`. A `cannot tell` is tried once more at the next step 3.
- **The check:** run the doc's appendix B on STEM and TIP. The entry is `forced` if a line says `refused:`, with a word other than `walk` or `case`, for a path that counts, or if a path matches a `Self-merge never:` glob of `docs/dev-cycle.md`. Two kinds of refused path count only when the brief's goal or criteria ask for that change: anything under `docs/reviews/`, and `docs/failure-patterns.md`. A self-merge loop avoids both: it names its records after the brief, leaves the shared override log alone, and writes a `Failure-pattern skip:` line instead of an entry (none of the 89 self-merges on main to 2026-12-22 changed either shared file). The entry is also `forced` if `scripts/build-loop.sh --settings` prints `policy review set`. It is `cannot tell` if that command fails or prints `policy review unset`, or if nothing forces the entry and the output of appendix B is empty or holds `check failed`, `refused: walk` or `refused: case`.
- **By choice:** if nothing forces it and the brief says `review by choice:`, the entry is `by choice` when the owner's answer to it can still change what the reason names. When the reason is one the rule excludes, it is `left to Q-482` while watch Q-482 is open, and `nothing forced` once Q-482 has closed.
- **Fires on:** the first `nothing forced`. Then move the roadmap Idea "Flag a review brief that nothing forces to review" to Now.
- **Before this watch:** nine such entries from 2026-12-09 to 12-15, two of them after the rule merged (Q-490, Q-491).
- **Closes unmet:** when ten cycle record files (`docs/working/cycles/cycle-*.md`) are dated after the Opened date, every entry opened so far is read, and none has fired it. A `Policy: review` brief written before the tenth record whose loop has not ended keeps it open until its entry is read or it is dropped. The closing line gives the count of each kind. If no entry was read as `forced`, `by choice` or `nothing forced`, it says `not shown`, which is no evidence that the rule works.
- **Interim:** the rule stands as merged; no script checks it.
```

**3. Two roadmap notes.** On the Idea "Flag a review brief that nothing forces to review", which stays an Idea:

```
YYYY-MM-DD (iteration … UTC): weighed as candidate [16] in `docs/working/research-2026-12-22-asks-rerun-2026-12.md` and left here. It would have removed two of the window's 46 asks beyond the "review by choice" rule, and none since. Moves to Now when watch Q-NNN (merge-entries-nothing-forced) fires.
```

On the Idea "Check whether the fix discipline cut review passes", with a move to Next:

```
YYYY-MM-DD (iteration … UTC): moved up on `docs/working/research-2026-12-22-asks-rerun-2026-12.md` section 4. Asks about branches their loops sent back went from none (2026-11-20 to 11-30) to seven and then eight a window, and all of the last eight are about the review cap. The owner overruled the loop's own pick on three of the four they answered where it named one, so the aim is fewer such asks, not a rule that answers them.
```

**For the final message, in place of a question:** the rerun found "no change" again. On the four days the cycle ran between 2026-12-09 and 12-15 you got 46 asks. Nine were merge approvals that no rule required; the limit you approved on 2026-12-15 (Q-477) is meant to stop those. Two slipped through on its first day, the nine briefs written since have kept to it, and a new watch looks for the next one. What grew is questions about branches that used up their three review passes: eight, and you overruled the loop on three of the four you answered where it named a pick.
