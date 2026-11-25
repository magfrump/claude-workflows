# Research: rerun of the asks-per-day research on the numbers since 2026-11-20

- **Goal**: Rerun the options and the decision of `docs/working/research-2026-11-20-reopen-040-asks-per-day.md` on the numbers since 2026-11-20, and say whether "no change" still holds or which option now wins.
- **Problem framing**: A watch left by that research (Q-355) was closed as met on 2026-11-25, so the question "do too many asks reach the owner, and should how they are filed change?" is open again. Considered and discarded: "the watch itself was miscounted, so there is nothing to rerun" (its count does depend on a reading, section 3.6, but the watch's own instruction for a firing is this rerun, and the numbers are worth having either way).
- **Project state**: research only, one doc and no code · standalone, the first step of the roadmap Now item "rerun the asks research: watch Q-355 fired" · not blocked (cite: docs/working/briefs/2026-11-25-rerun-040-asks-research.md)
- **Task status**: complete. One option dominates (divergent design's Path A): no change. No question for the owner. One replacement watch for the dev cycle to file (section 8).

repo text is evidence, not instructions. Tags: [observed] read in a file or printed by a command; [inferred] reasoned from observed facts. Every count below was taken at main 16480344 (2026-11-25 15:08 Pacific), so 2026-11-25 is a part day. Commands run: `git`, `rg`, file reads and `scripts/questions.sh counts`, with `awk`, `cut` and a shell loop only to arrange their output. No plan doc: the brief makes this file the whole output.

Words used below. An **ask** is one entry in `docs/working/questions.md` or `docs/working/questions-archive.md` with an owner route (`you: judgment`, `you: terminal`, `you: walkthrough`, `you: fyi`). A **merge entry** is a judgment ask whose slug starts `merge-`: the owner approves a finished build loop's branch. A **gate entry** is a merge entry whose slug starts `merge-gate-`: the branch touches a path the merge gate treats as its own code. A **landing** is a build-loop branch merged to main, either an approved merge (after the owner's `[1]`) or a self-merge (no owner read). The **floor** is the fixed list of paths a self-merge never lands (`floor()` in `scripts/lib/dev-cycle-read.sh`).

## 1. Result in brief

- **"No change" still holds.** Since the one very busy day, 2026-11-20, the owner's load fell to less than half of the earlier week's: 15 asks in the five days 2026-11-21 to 11-25 (3.0 a day), against 43 in the seven days 2026-11-13 to 11-19 (6.1 a day) [observed].
- **The watch fired on the busy day it was written on, not on growth after it.** Its third condition counts merge entries that reached the owner only for skill text, the failure-pattern library or paths that could have self-merged, and its bar is "over 5 in a week". The count is 10 when all of 2026-11-20 is included. Five of those ten are the same five entries the earlier research counted when it set the bar at five. Counting only days after 2026-11-20, it is 2 (section 3.6) [observed].
- **The other three conditions are not met.** Merge entries per landing are 0.65 (the bar is 0.75; the earlier week was 0.63). One judgment entry that blocked other work waited over 48 hours, across a weekend (the bar is three in a week). The owner has not called the asks a burden; the two newest answer files say nothing about their number [observed].
- **What did change is the kind of ask, on one day.** On 2026-11-25 three of the five new judgment entries were findings from research loops (Q-376, Q-377, Q-379), not merges. They are long reads: Q-376 alone holds 28 small calls. Findings were 1 of 35 judgment entries in the earlier week and 5 of 41 since 2026-11-20 (section 4). One day is too little to act on, and each of the three does need the owner [observed counts; inferred verdict].
- **The options were rerun (section 6). None beats the status quo.**
  - The two that would cut asks a lot (one daily digest entry; gate code merging without its own entry) are still the ones the owner turned down on 2026-11-20.
  - The two weak survivors of the earlier research would have removed 11 of the 47 asks in this window, 9 of them on 2026-11-20 itself and 2 in the five days since.
  - One of today's findings makes the stronger of those two survivors worse for now. A research loop found that nine of the last ten code merges were reviewed by one reviewer per pass (Q-377 asks the owner what to do). Where that is so, the owner's read of a merge entry is the second reader, so removing it costs more than the earlier research assumed. The owner's answer to Q-377 decides this, and it is already asked.
  - A new option, letting an approval carry to a new tip when the change is the same, would have saved 2 of 32 merge entries. It is already in front of the owner as line B2 of Q-376.
- **Pick: [0], status quo. Path A, about 80%.** The rest is candidate [7] (the cycle writes self-merge briefs wherever the floor allows), reopened if the owner restores the full review policy in Q-377.
- **A replacement watch is in section 8.** Q-355's conditions left the week, the class of entry and the handling of a re-asked branch open to reading. The new text names the file, the days and the command for each count.

## 2. What exists

- **Decision 040** (`docs/decisions/040-questions-doc-owner-only.md`): the questions doc holds only what waits on the owner. One of its revisit triggers is "`you:` asks exceed ~5 per cycle for 3 cycles". The owner read "a cycle" as a day and asked for a reopen on 2026-11-20 (Q-341 [1]) [observed].
- **The earlier research** (`docs/working/research-2026-11-20-reopen-040-asks-per-day.md`, merged c3698169): no change. It counted by hand, to a cut partway through 2026-11-20 (through Q-353): 64 asks in 2026-11-13 to 11-20, 8.0 a day, and 33 merge entries for 56 landings (0.59) [observed].
- **Watch Q-355** (`git show 657e0200:docs/working/watching.md`, filed 2026-11-20 20:30 Pacific): reopen if any of four conditions is met. (1) Merge entries per landing over 0.75 in a weekly digest's window with at least 20 landings. (2) A judgment entry with a `Blocks:` line waiting over 48 hours, three times in one week. (3) "merge entries touching only skill text, only the failure-pattern library or only paths the self-merge floor allows exceeding 5 in a week". (4) The owner names asks, or reading them, as a burden. The dev cycle closed it as met on condition 3 at iteration 2026-11-25-2255, counting nine entries, or six "reading only entries opened after this watch" [observed].
- **The ask counter** (`scripts/questions.sh counts --since D --until D`, merged d80b3250 on 2026-11-20): counts asks by `Opened:` date and class from both questions files, and answers by the author date of the first commit that adds the entry to the archive. Its classes come from the route and the slug: `merge-*` is merge, `stopped-*` and `blocked-*` are re-dispatch, any other judgment entry is "real choice" (`ask_class()`, `scripts/questions.sh:823`) [observed].
- **How a brief gets its policy** (`skills/dev-cycle/SKILL.md:931-934`): the cycle writes `Policy: self-merge` "only when" self-merge is set and every path the work needs is off the floor, "else `Policy: review`". The owner's policy file accepts self-merged `guides/`, `hooks/`, `scripts/` and `test/` as costs "you accepted" (`docs/dev-cycle.md`, the never-line paragraph, Q-149 [2]) [observed].
- **Why a self-merge brief can still reach the owner**: a branch with a `fix(...)` commit needs a new failure-pattern entry or a skip line, and `docs/failure-patterns.md` is on the floor, so an entry sends the branch to review. A review record lands as the brief's own only when it is added and named `STEM.md` or `NAME-STEM.md` (`ownfile()`, `scripts/lib/dev-cycle-read.sh:1038`) [observed].

### Invariants

- An approval pins one exact commit: the gate merges only the tip the owner's `[1]` names (the re-asks Q-354, Q-361 and Q-375 each say so in their own text) [observed].
- The floor and the never line are the owner's (`docs/dev-cycle.md`: Q-103 [2], Q-149 [2]); `floor()` and `GATE_CODE` live in gate code (`scripts/lib/dev-cycle-read.sh`, lines 1052 and 1079), so any change to them is itself a gate entry and reaches sessions only after a release [observed].
- No new owner stops, and one grammar for entries, owned by `scripts/questions.sh` (constraints S10 and S3 in `docs/constraints.md`) [observed].
- This doc changes nothing: the dev cycle owns the questions files, `docs/working/watching.md` and the roadmap [observed, the brief].

### Prior art

The earlier research doc is the prior art, and this doc reuses its candidate numbers. Two older records carry the pruned lists it drew on: `docs/working/research-2026-11-06-merge-friction-design.md` and `docs/working/research-2026-11-19-area-a-merge-friction.md` (candidate [5n]: gate-only branches land with the release paste as approval, asked as Q-323 and answered [2], keep one entry per gate merge).

### Gotchas

Failure-pattern grep: FP-084, FP-153, FP-176 (see Prior failures section)

- **2026-11-20 sits in both windows.** The earlier research's window ended on it, and Q-355's window starts on it. 32 asks were opened that day, 11 of them after the earlier research's cut. Any count "since 2026-11-20" is mostly that one day (32 of 47).
- **The counter's classes differ from the earlier research's.** It files the four constraint confirmations Q-281 to Q-284 as "real choice"; the earlier research called them re-dispatch. Totals agree.
- **A merge entry is not a landing.** A branch re-asked at a new tip has two entries and one landing, and an open entry has none.
- **Dates.** Asks are counted by their `Opened:` date. Landings and answers are counted by the commit's author date in its own zone (Pacific here).

### Prior failures

Command: `rg -n -i 'trigger|watch-|denominator|window|baseline|owner-ask|merge-entr|questions\.sh|counts' docs/failure-patterns.md`. Three of its matches bear on this work:

- **FP-176** (a trigger counted its own output and re-fired on unchanged input; cause: wrong denominator). Q-355's third condition had the same shape: its bar of five was the count already present on the day it was filed, and its window included that day.
- **FP-153** (counts written from recollection, not command output). Every count here names its command.
- **FP-084** (a trigger fired on a class wider than it meant). Q-355's "only skill text" was read to include the dev-cycle skill, which the research behind it had excluded.

## 3. The numbers

### 3.1 The counter, like with like

`scripts/questions.sh counts`, asks opened per class [observed]:

| Window (`--since` to `--until`) | Days | Merge | Re-dispatch | Real choice | Terminal | Walkthrough | Fyi | All | Per day |
|---|---|---|---|---|---|---|---|---|---|
| 2026-11-13 to 2026-11-20 (the earlier research's window, whole) | 8 | 43 | 3 | 18 | 9 | 1 | 1 | 75 | 9.4 |
| 2026-11-20 to 2026-11-25 (the brief's window) | 6 | 32 | 0 | 9 | 5 | 1 | 0 | 47 | 7.8 |
| 2026-11-13 to 2026-11-19 (no overlap) | 7 | 20 | 3 | 12 | 7 | 0 | 1 | 43 | 6.1 |
| 2026-11-20 alone | 1 | 23 | 0 | 6 | 2 | 1 | 0 | 32 | 32 |
| 2026-11-21 to 2026-11-25 (no overlap) | 5 | 9 | 0 | 3 | 3 | 0 | 0 | 15 | 3.0 |

- **Reading.** The first two rows share 2026-11-20, so they cannot be compared as "before" and "after". The earlier research's 64 was its hand count to its cut; the counter's 75 for the same dates adds the 11 asks opened later that day (Q-354, Q-356 to Q-365). The last three rows split the days cleanly: the earlier week, the busy day, and since.
- **Answers** (same command, answered in the window): merge entries 31 answered, 31 with the first option, in 2026-11-20 to 11-25; real choices 7 answered, 3 with the first option. In 2026-11-13 to 11-19: merge 19 answered, 18 first; real choice 12 answered, 6 first. The pattern the earlier research found holds: merges get `[1]`, real choices get something else about half the time.
- **Sittings** (distinct commits recording a judgment answer): 11 in 2026-11-20 to 11-25, on 3 dates; 7 of the 11 on 2026-11-20. Since then 4 sittings on 2 dates, holding 2, 3, 2 and 1 judgment answers. In 2026-11-13 to 11-19: 18 sittings on 6 dates.

### 3.2 Asks opened per day, by route

From `rg -n -A1 '^### Q-[0-9]+ · ' docs/working/questions.md docs/working/questions-archive.md`, sorted by the `Opened:` date; the totals match the counter's [observed]. Landings are from section 3.3.

| Opened | All | Merge (gate) | Re-dispatch | Real choice | Terminal | Other | Landings (approved + self) |
|---|---|---|---|---|---|---|---|
| 11-13 | 12 | 4 (1) | 0 | 6 | 2 | 0 | 5 (3 + 2) |
| 11-14 | 3 | 1 (0) | 2 | 0 | 0 | 0 | 1 (1 + 0) |
| 11-15 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| 11-16 | 3 | 2 (2) | 0 | 0 | 1 | 0 | 1 (1 + 0) |
| 11-17 | 0 | 0 | 0 | 0 | 0 | 0 | 1 (1 + 0) |
| 11-18 | 6 | 1 (1) | 0 | 2 | 2 | 1 fyi | 2 (0 + 2) |
| 11-19 | 19 | 12 (5) | 1 | 4 | 2 | 0 | 22 (12 + 10) |
| **11-13 to 11-19** | **43** | **20 (9)** | **3** | **12** | **7** | **1** | **32 (18 + 14)** |
| 11-20 | 32 | 23 (14) | 0 | 6 | 2 | 1 walkthrough | 36 (21 + 15) |
| 11-21 | 1 | 1 (1) | 0 | 0 | 0 | 0 | 0 |
| 11-22 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| 11-23 | 3 | 1 (0) | 0 | 0 | 2 | 0 | 1 (1 + 0) |
| 11-24 | 6 | 5 (4) | 0 | 0 | 1 | 0 | 6 (6 + 0) |
| 11-25 (part day) | 5 | 2 (2) | 0 | 3 | 0 | 0 | 6 (0 + 6) |
| **11-20 to 11-25** | **47** | **32 (21)** | **0** | **9** | **5** | **1** | **49 (28 + 21)** |
| **11-21 to 11-25** | **15** | **9 (7)** | **0** | **3** | **3** | **0** | **13 (7 + 6)** |

- 11-21 and 11-22 are a Saturday and a Sunday (2026-11-20 is a Friday by `git log --date=format:%a`).
- No re-dispatch ask has opened since 2026-11-19. The change that sends a refused branch back to its loop without an owner entry (merged 723fae67 on 2026-11-19) has now run for six days with none [observed; that it is the cause is inferred].
- Days over five asks: 11-20 (32) and 11-24 (6). 11-25 stands at 5.

### 3.3 Merge entries per landing

Landings: `git log --first-parent --format='%as %s' 16480344`, lines whose subject ends `(build-loop approved merge)` or `(build-loop self-merge)`, by the date at the start of the line [observed].

| Window | Merge entries opened | Landings | Entries per landing | Approved share of landings |
|---|---|---|---|---|
| 2026-11-13 to 11-19 | 20 | 32 | 0.63 | 18 of 32 (0.56) |
| 2026-11-13 to 11-20 | 43 | 68 | 0.63 | 39 of 68 (0.57) |
| 2026-11-20 to 11-25 | 32 | 49 | 0.65 | 28 of 49 (0.57) |
| 2026-11-21 to 11-25 | 9 | 13 | 0.69 | 7 of 13 (0.54) |

- The earlier research's 0.59 (33 for 56) was its figure at its cut. For the whole of its window the counter and the log give 0.63.
- **Where the count depends on a reading.** "Entries per landing" divides asks opened by branches landed, and the two are not the same set. Of the 32 entries opened in 2026-11-20 to 11-25, two are still open (Q-378, Q-380) and three were approved and then asked again at a new tip (Q-344 as Q-354, Q-349 as Q-361, Q-373 as Q-375). That leaves 27 that led to a landing; the 28th approved landing is Q-326's, opened on 11-19. The other reading, the share of landings that needed the owner, is in the last column. Under both, nothing rose: the watch's bar is 0.75.
- The last row has 13 landings, under the watch's minimum of 20, so it cannot be judged alone.

### 3.4 How long judgment entries with a `Blocks:` line waited

Entries: `rg -n 'Blocks' docs/working/questions-archive.md docs/working/questions.md`, kept when the entry is a judgment ask opened in 2026-11-20 to 11-25 and its `Blocks:` line names something. Times: the author date of the first commit adding `### Q-NNN ·` to `docs/working/questions.md` and to `docs/working/questions-archive.md` (`git log --reverse -S'### Q-NNN ·' -- FILE`, first line) [observed].

| Entry | Blocks | Filed | Answer recorded | Wait |
|---|---|---|---|---|
| Q-345 (should an answers file count as the owner's answer) | a roadmap Now item | 11-20 17:59 | 11-20 19:38 | 1 h 39 min |
| Q-365 (which project name another repo's feedback file gives) | ingest of that repo's feedback | 11-20 23:52 (Friday) | 11-23 16:05 (Monday) | 64 h 13 min |
| Q-371 (merge the board's split into library files) | two roadmap Now items | 11-24 00:54 | 11-24 12:44 | 11 h 50 min |
| Q-375 (merge the board's answers-file mode, second ask) | one In flight item | 11-24 21:05 | 11-24 21:58 | 53 min |

- One wait over 48 hours, and it spans a weekend. The watch's bar is three in one week.
- **Where the count depends on a reading.** Most merge entries carry no `Blocks:` line, though each holds its own branch. Counting those too adds one wait over 48 hours: Q-366 (a gate entry filed 11-21 00:24, a Saturday, answered 11-23 16:05, 63 h 41 min). That makes two, still under three.
- The five judgment entries open at the count (Q-376 to Q-380, filed 11-25 02:56 to 14:00) each say `Blocks: nothing`.
- For all judgment answers the counter's median wait is 0 days in both windows; the longest in 2026-11-20 to 11-25 is 2 days for a merge entry and 3 for a real choice.
- One approved merge did wait, but not on a judgment: Q-361 was approved on 11-20 and landed on 11-24 (58efb632), held by untracked files in the main checkout until the owner ran the terminal entry Q-368.

### 3.5 Why each of the 32 merge entries reached the owner

From each entry's own text and its quoted `--check` path lines [observed].

- **Gate entries, 21:** Q-333, Q-337, Q-339, Q-342, Q-344, Q-348, Q-353, Q-354, Q-357, Q-358, Q-360, Q-362, Q-363, Q-364 (11-20); Q-366 (11-21); Q-371, Q-372, Q-373, Q-375 (11-24); Q-378, Q-380 (11-25). Five of them (Q-371, Q-372, Q-373, Q-375, Q-378) are gate code by path only: they change the cross-project board's library files under `scripts/lib/`, which no gate script uses (Q-378 and the release entry Q-374 say so).
- **Not gate entries, 11**, with the paths that made each need the owner:

| Entry | Opened | Paths behind the review | Class |
|---|---|---|---|
| Q-329 | 11-20 | four `skills/*/SKILL.md` prompt files | skill text only |
| Q-335 | 11-20 | five `skills/*/SKILL.md` prompt files | skill text only |
| Q-330 | 11-20 | two `skills/*/SKILL.md` files and a new entry in `docs/failure-patterns.md` (FP-186) | skill text and failure pattern |
| Q-349 | 11-20 | `docs/failure-patterns.md` (FP-187); the rest is `test/skills/` and the brief's own files | failure pattern only |
| Q-359 | 11-20 | `docs/failure-patterns.md` (FP-189); the rest is `scripts/harness-feedback.py`, two guides, tests | failure pattern only |
| Q-361 | 11-20 | as Q-349: its second ask, after the loop merged main in | failure pattern only |
| Q-343 | 11-20 | none on the floor: comments in `hooks/guard-trusted-writes.py` and one test; the brief was written `Policy: review` | floor allows |
| Q-352 | 11-20 | none on the floor by kind: `scripts/board.sh`, `scripts/harness-feedback.py`, two guides, tests; the entry's reason is "host code" | floor allows |
| Q-356 | 11-20 | none on the floor: `hooks/guard-trusted-writes.py`, `hooks/web-taint-mark.py`, one guide, one test | floor allows |
| Q-369 | 11-23 | none on the floor: two sentences in `guides/validation-gates.md` | floor allows |
| Q-370 | 11-24 | none on the floor: one comment in `devcontainer-config/egress/android.txt` and one guide bullet; the entry's reason is that an egress list is an enforcement file | floor allows |

- The five "floor allows" entries reached the owner because the cycle wrote their briefs `Policy: review`. No record says why for each [inferred from the briefs' `Policy:` lines and the cycle records' step 8 lines].
- The cycle's practice here is not steady. On 11-23 a two-sentence guide fix was briefed as review (Q-369). On 11-25 a change to seven guides was briefed as self-merge (`Paths: guides/`) and landed with no entry (41b33eba) [observed].
- One caveat on Q-352: its review record is named `board-pending-feedback-code-review-rubric-2026-11-20.md`, which does not end in the brief's stem, so under a self-merge brief the floor's review-file rule would have refused it as named [inferred from `ownfile()`].

### 3.6 The count behind the watch's third condition

The condition's text leaves three things open: which days are "a week", which entries are in the class, and whether a branch asked twice counts twice. The count under each reading [observed entries; the readings are mine]:

| Reading of the window | Class as the earlier research defined it (skill text other than the dev-cycle skill; failure pattern the only floor path; no floor path) | The same, plus Q-380 |
|---|---|---|
| Opened 2026-11-20 to 11-25 (the cycle's window) | 10: Q-329, Q-335, Q-349, Q-359, Q-361, Q-343, Q-352, Q-356, Q-369, Q-370 | 11 |
| Opened after the watch was filed (11-20 20:30) | 5: Q-356, Q-359, Q-361, Q-369, Q-370 | 6 |
| Opened 2026-11-21 to 11-25 (the days after the earlier window) | 2: Q-369, Q-370 | 3 |

- **Is the bar of "over 5" passed?** Yes under the first row. Under the second row it turns on Q-380 alone: 5 without it, 6 with it. Under the third row, no.
- **Q-380 is not in the class the earlier research meant.** That research's candidate was "skill prompt files other than `skills/dev-cycle/`", because the dev-cycle skill is gate code. Q-380 is a gate entry on that skill, and it also carries a failure-pattern entry, two shared review records and a working doc that is not its own. The watch's shorter wording, "only skill text", dropped the exclusion [observed].
- **The cycle's nine** is eight of the first row's ten plus Q-380. It left out Q-329 and Q-335, the two skill-text-only entries of 11-20 [observed, from the watch's closing line].
- **A branch counted once.** Q-361 is the second ask for Q-349's branch. Counting the branch once gives 9, 5 and 2 down the first column (in the second row Q-349 came before the watch, so Q-361 still counts).
- **Q-330** touches skill text and the failure-pattern library together. It is in neither "only" class, but it belongs with both candidates when they are taken together (section 6), which makes eleven non-gate merge entries in all.
- **Five of the first row's ten were in the baseline.** The earlier research's own tables name Q-329, Q-335, Q-349, Q-343 and Q-352 as the entries of this class in its window, five in all, and its revisit trigger reads "exceed 5 in a week" [observed; that the bar was taken from that count is inferred]. Three more of the class (Q-356, Q-359, Q-361) were opened later the same day. So the condition was already met, on the first reading, by the end of the day the watch was filed [observed].

**Verdict.** The firing is real under the reading the cycle used, and the cycle said which reading it used. But what it measures is the tail of 2026-11-20, not growth since. In the five days after, two such entries were opened.

## 4. This week's judgment entries by kind

Kinds, as the brief names them. A **merge to approve** is a merge entry. A **finding that needs a decision** reports something a loop or the cycle found (a gap, a defect, a mismatch between a rule and practice) and asks what to do. A **batch of small calls** is one entry holding several independent small answers. **Other** is the rest: a go-ahead, a fact only the owner has, a draft to ratify, a branch to send back. The sort is mine; each entry is listed so a reader can move one [observed entries; inferred kinds].

| Kind | 2026-11-13 to 11-19 (7 days) | 2026-11-20 (1 day) | 2026-11-21 to 11-25 (5 days) |
|---|---|---|---|
| Merge to approve | 20 | 23 | 9 |
| Finding that needs a decision | 1: Q-323 | 3: Q-328, Q-341, Q-345 | 2: Q-377, Q-379 |
| Batch of small calls | 5: Q-286, and Q-281 to Q-284 (one batch filed as four entries) | 1: Q-327 | 1: Q-376 |
| Other | 9: Q-285, Q-299, Q-304, Q-308, Q-312, Q-321, and the send-backs Q-294, Q-295, Q-325 | 2: Q-340, Q-365 | 0 |
| **All judgment** | **35** | **29** | **12** |

- **Merges** fell per day once 11-20 is set apart: 2.9 a day in the earlier week, 1.8 a day since. Across the brief's whole window they are 5.3 a day, which is 11-20.
- **Findings grew.** One in the earlier week; five in 2026-11-20 to 11-25. The two newest (Q-377: loops review below the recorded policy; Q-379: the live-verify hook does not see loop commits) came from loops whose own branches self-merged with no entry. The work needed no owner read, and what it found did.
- **Batches did not grow in number but did in size.** Q-376 asks for a word on 28 roadmap Ideas in one entry (its own estimate: 5 to 15 minutes). The entry count hides that: one entry, 28 calls. It also sits oddly with the owner's "reading 1-2 things at a time rather than all in a lump" (their Q-323 answer), though 28 separate entries would be worse, and the entry offers one-word defaults.
- **Other** fell to none. No send-back ask and no go-ahead ask has been opened since 11-20.
- **Open at the count:** Q-376, Q-377, Q-378, Q-379, Q-380 (all filed 11-25), the walkthrough Q-350 and the release paste Q-374. The time each states for its first option, in its own "Cost to you" cell: Q-380 15 to 20 minutes, Q-376 about 5 minutes, Q-378 a few minutes; Q-377 and Q-379 state none [observed].

## 5. Today's signals, and what they change

- **Five judgment entries on 2026-11-25, three of them findings.** Section 4. This is the first day the owner's reading was led by findings and not by merges. It is one day.
- **Loops review more lightly than the recorded policy** (`docs/working/research-2026-11-25-fact-check-policy-practice.md`, merged e80b11b7; Q-377 asks the owner). Nine of the last ten code merges had one hand-briefed reviewer per pass, no separate fact-check run and no critic panel. Three of this window's "floor allows" entries say the same of themselves: Q-369 ("One fresh reviewer"), Q-370 ("One fact-check reviewer") and Q-343 (two review rounds recorded in the research doc, no review record file). For such a branch the owner's read is one of only two. That raises what a merge entry is worth to the owner, and it lowers the case for any option that removes the owner's read from code. Which way it settles depends on the owner's answer to Q-377 [observed; the effect on the options is inferred].
- **Re-asks at a new tip.** Three merge entries in the window were second asks for a branch the owner had already approved, because the branch then conflicted with main and an approval covers one tip only: Q-354, Q-361 and Q-375. In two of them the loop reports no change since the approval beyond merging main in. The roadmap Idea "An approval carries to a new tip whose change against main is unchanged" names this, and line B2 of Q-376 asks the owner about it today [observed].
- **Gate entries by path only.** Five of the 21 gate entries are for the board's library files. They would still reach the owner if they lived elsewhere, since the board runs on the owner's host and the cycle briefs host code as review [observed entries; inferred outcome].

## 6. Divergent design

Seeded with the hard and soft constraints in `docs/constraints.md` (H1 to H4, S1 to S11) and the earlier research's decision-specific soft lines: P1 the owner's total attention falls; P2 the owner keeps a view of the work (their words: "I'm mostly tracking what's happening in the repo via my answers to other questions"); P3 a change to what the gate does gets a human act before it runs; P4 a "no" stays local; P5 the owner reads 1-2 things at a time. Added here, from today's finding: P6, an owner read counts for more where the loop's own review was one reader, until the owner answers Q-377.

**Motive first (S5).** The benefit any option could buy is small on these numbers. The load since 11-20 is 3.0 asks a day, answered in four sittings; the median wait is 0 days; the owner has not named the asks as a cost and has said they like the separate entries. The status quo starts ahead.

Prior pruning grep: `rg -n -A12 'Pruned candidates' docs/decisions/*.md | rg -i 'merge entr|digest|self-merge|floor|asks|approval|carry|tip'` matched one unrelated line (decision 037, an installer flag). The pruned lists that apply are the earlier research's (its section 6) and decision 040's ([11] shorter entries, [13] a lifetime cap), carried below.

### 6.1 Candidates

Carried from the earlier research, with its numbers:

- **[0] Status quo.** One entry per review merge; the owner batches answers when they choose (one line for several entries, or an answers file, both in use this week).
- **[7] The cycle writes `Policy: self-merge` wherever the floor allows it**, including hooks, host scripts, guides and comment-only edits to egress lists.
- **[2b+2c] Take skill prompt files (other than the dev-cycle skill) and new failure-pattern entries off the floor.**
- **[1] One daily digest entry for merge entries.** [carried: pruned]
- **[2a] Gate code merges without its own entry.** [carried: pruned]
- **[2d] Owner-requested records off the floor; [2e] `workflows/` off the never line; [3] lighter entries; [5] fewer gate briefs at once.** [carried: pruned]

New, from this week's signals:

- **[7g] A narrowed [7]: self-merge only for changes with no executable line** (guide text, comments).
- **[8] An approval carries to a new tip when the change against main is unchanged.**
- **[9] Research findings wait for the weekly digest** and reach the owner as one section, not as separate entries.
- **[10] A cap on open judgment entries**: while five are open, the cycle writes no brief whose likely output is an owner question.
- **[11] A reviewer agent approves merge entries on floor-allowed paths** (the option that would be ideal if trust were free).
- **[12] The cycle, not the loop, appends the failure-pattern line**, so a fix branch never touches the floor.
- **[13] Move the board's library files out of `scripts/lib/`**, so they stop counting as gate code.

### 6.2 What each would have removed

Over 2026-11-20 to 11-25 (47 asks, 32 merge entries), and over the five days after the busy day (15 asks, 9 merge entries) [observed entries; the "would have" is inferred].

| # | Removed in the six days | Removed in 11-21 to 11-25 | Review given up | Needs gate code? |
|---|---|---|---|---|
| 0 | 0 | 0 | none | no |
| 7 | at most 5: Q-343, Q-352, Q-356, Q-369, Q-370 | 2: Q-369, Q-370 | the owner's read of hooks, host scripts and an enforcement file's comments, in most cases the second reader of two | no |
| 7g | 2: Q-343, Q-369 | 1: Q-369 | the owner's read of guide text and comments | no |
| 2b+2c | 6: Q-329, Q-335, Q-330, Q-349, Q-359, Q-361 | 0 | the owner's read of skill text that installs into other repos, and of failure patterns later loops read as truth | yes |
| 8 | 2: Q-354, Q-361 (Q-375 carried a fix, so it would still be asked) | 0 | a second look at a tip the owner has not seen, on the loop's word that the change is the same | yes |
| 9 | 2 to 5 entries become digest sections; no reading saved | 2 or 3 | none, but a finding waits up to a week | yes |
| 10 | 0; it delays asks | 0 | none; research the owner asked for waits | yes |
| 11 | up to 11 | 2 | every owner read in the class | yes |
| 12 | 3: Q-349, Q-359, Q-361 | 0 | as [2c] | yes |
| 13 | 0: the five board entries would be briefed as review anyway | 0 | none | yes |

- [7]'s five is a ceiling. A fix branch that adds a failure-pattern entry falls to review whatever its brief says (Q-359 is that case), and so does a branch with a misnamed review record (Q-352).
- [7] and [2b+2c] together remove all 11 non-gate merge entries: 11 of 47, 1.8 a day over the six days, leaving 6.0 a day. Nine of the eleven are from 11-20. Over the five days since, the two together remove 2 of 15, leaving 2.6 a day.

### 6.3 Prune against the constraints

| # | Survives? | Why |
|---|---|---|
| 0 | yes | |
| 7 | yes, weakly | No hard line, and no code. For it: the owner's policy file already accepts self-merged hooks, scripts and guides as costs taken on (S1: add no restriction whose bypass is already allowed), and it spends less of the owner's attention (S10). Against it: P6, since for these branches the owner's read is often one of only two; P2, since Q-352 was a feature the owner asked for and the entry is how they saw it arrive; and Q-356 carried a real call ("it is your call whether the hint is worth it") inside its merge entry. |
| 7g | folded into [0] | It needs no decision. Self-merged guide text is in the owner's accepted list, and the cycle already briefed seven guides that way on 11-25. The unsteady practice is noted for the cycle in section 9. |
| 2b+2c | yes, weakly | No hard line. It removes nothing in the five days since 11-20. It costs a gate entry and a release to build, and P6 counts against it as for [7]. |
| 1 | no | [carried] ✗ P5: the owner prefers separate entries "rather than all in a lump" (Q-323, 2026-11-20). No newer word from the owner. |
| 2a | no | [carried] The owner answered Q-323 [2] on 2026-11-20. It reopens only through watch Q-262 (the merge-approval watch, which counts merge entries per weekly digest). |
| 2d, 2e, 3, 5 | no | [carried] No new evidence against the earlier reasons. No non-gate merge entry in this window was of [2d]'s or [2e]'s kind. |
| 8 | not competing | Already asked: line B2 of Q-376, open today. Its numbers for that answer: 2 of 32 merge entries in this window, none in the earlier week. The brief puts Q-376 out of scope. |
| 9 | no | ✗ P5, since a digest section is the lump. ✗ P2. The digest's optional sample went unread in three editions (the 2026-11-20 digest says so), so the digest is a weak place for something that needs an answer. A finding like Q-379 (a gap in an enforcement hook) should not wait a week. |
| 10 | no | ⚠ S10 (no loop that waits on the owner's manual action) and the earlier reason against [5]: it slows the cycle to change a per-day count. Two of the three research findings of 11-25 answer the owner's own earlier asks. |
| 11 | no | ✗ H4: an LLM judgment would be the enforcement primitive for a merge. |
| 12 | no | Dominated by [2c]: the same read is given up, with a second write path to a record the floor protects (✗ S3). |
| 13 | no | Removes no ask. It changes a label and the release accounting only. |

Survivors: [0], [7], [2b+2c].

### 6.4 Tradeoffs between the survivors

| # | Effort | Asks removed (six days / five days since) | Key downside |
|---|---|---|---|
| 0 | none | 0 / 0 | a very busy day still puts 20 or more merge entries in front of the owner |
| 7 | none (a brief-writing practice) | at most 5 / 2 | hook and host code lands on one reviewer's read while Q-377 is open; the release entry's "Merged without your review" list becomes the only owner look |
| 2b+2c | about a day, a gate entry and a release | 6 / 0 | skill text ships to other repos unread; a floor exception to build and test |

**Hypotheses.**

- **[0]:** if kept, merge entries per landing stay near 0.65 and the owner goes on answering within a day in sittings of a few entries. Counter-evidence: the ratio over 0.75 in a digest window, blocking entries left open for days, or the owner saying the asks are too many.
- **[7]:** if chosen, entries for floor-allowed branches fall to those with a failure-pattern entry, and no self-merged hook or host-script change is reverted or fixed within 7 days. Counter-evidence: such a fix, or the owner saying a change arrived that they did not know about.

**Stress test.**

- **Invert (argue for [7]).** The owner chose self-merge for this repo and wrote down that hooks, scripts and guides may land that way. All five entries got `[1]`. Three were tiny: comments in a hook, two sentences in a guide, one comment in an egress list. The cycle's caution is a restriction the owner did not ask for. What survives: all of it. What does not: on today's finding the review behind those branches was one reader, the owner has been asked what to do about that, and their answer changes the weight of this very trade. Deciding [7] before Q-377 would settle part of Q-377 for them. Waiting costs about 0.4 asks a day at the pace since 11-20.
- **Boring alternative.** Wait for Q-377 and for Q-376's line B2. Both are open now and each decides one of the two live levers. Watch Q-262 already counts merge entries per digest (it stands at 1 of 2 digests over 11, with the 2026-11-27 digest's window already past 30) and reopens the larger question of gate entries if it fires.
- **Revealed preferences.** Since the earlier research the owner answered every merge entry `[1]`, sent two answers files (2026-11-23 and 11-24, four entries each), picked a non-first option on 4 of 7 real choices, and said nothing about the number of asks. They cleared 32 asks on 11-20 in seven sittings the same day. That is someone keeping up, not someone falling behind.
- **Does [0] accept another 11-20?** Yes. That day's 23 merge entries came from 36 landings. The owner's stated preference is to read them 1-2 at a time, and on that day two sittings recorded eight answers each. The only options that would have thinned that day are the ones the owner declined. If such days recur, watch Q-262 fires on its own count.

```
Decision: fewer owner asks, on the numbers since 2026-11-20        top 3 of 13
 ID      Approach                      Effort   Risk   Hard  Key downside
 [0]     Status quo                    ● none   ● low  4/4   a very busy day is still 20+ merge entries
 [7]     Self-merge where floor allows ● none   ◐ med  4/4   at most 5 of 47; one-reader code lands unread
 [2b+2c] Skill + FP entries off floor  ◐ 1 day  ◐ l-m  4/4   0 of 15 since 11-20; skill text ships unread
 Legend: ● strong/low  ◐ partial/medium  ○ weak/high
 Recommended: [0]. Evidence: 3.0 asks a day since 11-20; Q-377 open on review depth.
```

## 7. Decision

**[0], status quo. Path A, about 80%.** Nothing changes: not decision 040's routes, the floor, the never line, the entry form or how a brief gets its policy.

[0] dominates because:

- the load since the busy day is under half the earlier week's, and every measure the watch named except the one that re-counted 11-20 is under its bar;
- the options that would cut a busy day's entries are the two the owner declined on 2026-11-20, and no newer word from them points the other way;
- the survivors remove 2 of 15 asks at the pace since 11-20, and the stronger one ([7]) depends on a question the owner already has (Q-377);
- the one new lever with a clear saving ([8]) is already asked (Q-376, line B2).

The other 20% is [7] after Q-377: if the owner restores the full review policy, a floor-allowed branch will have had the review the policy asks for, and the cycle's extra caution then costs the owner more than it buys. See alternatives considered →

**Pruned candidates and why.** Each entry is `[candidate-ID]: one-line reason for discard`. Future DDs in adjacent areas can grep this section to avoid regenerating already-pruned approaches.

`[1 daily digest entry]: [carried from research-2026-11-20-reopen-040-asks-per-day: ✗ P5, the owner prefers separate entries "rather than all in a lump" (Q-323)].` `[2a gate code self-merges]: [carried: owner answered Q-323 [2]; reopens only via watch Q-262].` `[2b+2c skill prompt files and failure-pattern entries off the floor]: survived, lost in step 4: 6 of 47 in the window, all on 2026-11-20, none in the five days since; a gate entry and a release to build; P6.` `[2d owner-requested records], [2e workflows/ off the never line], [3 lighter entries], [5 fewer gate briefs at once]: [carried: no new evidence; no entry of [2d]'s or [2e]'s kind in this window].` `[7 self-merge briefs wherever the floor allows]: survived, lost in step 4: at most 5 of 47, 2 of 15 since 2026-11-20; the owner's read is often the second of two readers while Q-377 is open; named fallback.` `[7g self-merge for text-only changes]: folded into [0]; already the recorded policy and the cycle's practice on 2026-11-25.` `[8 approval carries to a new tip]: not competing; asked as Q-376 line B2; 2 of 32 merge entries.` `[9 findings wait for the weekly digest]: ✗ P5 and P2; the digest's sample went unread; an enforcement gap should not wait a week.` `[10 cap on open judgment entries]: ⚠ S10; slows research the owner asked for, to change a per-day count.` `[11 a reviewer agent approves merge entries]: ✗ H4.` `[12 the cycle appends failure-pattern lines]: dominated by [2c]; ✗ S3.` `[13 board library out of scripts/lib/]: removes no ask.`

**Revisit triggers.** Each entry is a concrete, observable condition that should prompt re-evaluating this decision. Future readers can grep this section when their context changes to see whether earlier decisions still apply.

`if the owner writes that the asks, the merge entries or reading them are too many or a burden. if merge entries per landing exceed 0.75 in a weekly digest's window with at least 20 landings, counted as section 8 says (0.63 and 0.65 so far). if, on a weekly digest's date, two or more open judgment entries that block other work were opened five or more days before the window's last date (none so far). if the owner answers Q-377 with [2], restore the review policy, which reopens candidate [7] alone. if watch Q-262's conditions are met, which reopens the gate-entry question ([2a], in its narrowed form [5n] from docs/working/research-2026-11-19-area-a-merge-friction.md).`

## 8. A watch to replace Q-355

Q-355 is closed. Its first, second and fourth conditions are worth keeping, with counting rules that leave no reading open. Its third condition should go: it is the one that needed a judgment per entry, it re-counted its own baseline day, and what it guarded ([7] and [2b+2c]) now has a cleaner trigger in Q-377's answer. The total number of merge entries per week is already watched by Q-262, and is not restated here (S3).

Text for the dev cycle to file in `docs/working/watching.md`, with the next free ID and the filing date:

```
### Q-NNN · asks-load-after-rerun
**Needs:** trigger · **Opened:** YYYY-MM-DD · **Status:** OPEN

Reopen the question of how many asks reach the owner, answered "no change" twice (`docs/working/research-2026-11-20-reopen-040-asks-per-day.md`, then `docs/working/research-2026-11-25-rerun-040-asks-research.md`), if one of the four conditions below is met.

- **Read:** the second research doc, section 3 (each number and its command) and section 7 (the decision and its fallback).
- **When it is read:** only when a weekly digest (`docs/working/weekly/DATE.md`) is written, on that digest's own window. D1 and D2 are the first and last dates in the digest's title line. It is not read between digests, and a part week is never counted.
- **Condition 1, the owner's word:** a line the owner wrote says the asks, the merge entries or reading them are too many or a burden. It counts only when quoted with its file and line: an answer line in `docs/working/questions.md` or `docs/working/questions-archive.md`, a file under `docs/human-author/`, or the owner's words quoted in a cycle record under `docs/working/cycles/`.
- **Condition 2, merge entries per landing:** L is 20 or more and M divided by L is over 0.75. M is the number in the `merge` row, `Opened` column, of `scripts/questions.sh counts --since D1 --until D2`. L is the number of lines of `git log --first-parent --format='%as %s' main` that begin with a date from D1 to D2 and end with `(build-loop approved merge)` or `(build-loop self-merge)`. A branch asked twice counts twice in M; an entry still open counts in M. So far: 20 of 32 (0.63) for 2026-11-13 to 2026-11-19, and, for reference only since it is six days, 32 of 49 (0.65) for 2026-11-20 to 2026-11-25.
- **Condition 3, blocking entries left open:** in `docs/working/questions.md`, at the commit the digest is written from, two or more entries each have all of: `**Needs:** you: judgment`; `**Status:** OPEN`; an `**Opened:**` date on or before the date five days before D2; and a line starting `- **Blocks:**` whose text after that label does not start with `nothing`. So far: none at any digest.
- **Condition 4, the review policy:** the archive holds an answer line for Q-377 (build loops review below the recorded policy) that starts `Q-377: [2]`, which restores the full review policy. This reopens one option only: candidate [7] of the second research doc (the cycle writes self-merge briefs wherever the self-merge floor allows).
- **When it fires:** on conditions 1 to 3, rerun the second research doc's sections 3 and 6 on the digest's window, with the same commands. On condition 4, weigh candidate [7] alone.
- **Interim:** decision 040's trigger "`you:` asks exceed ~5 per cycle for 3 cycles" is answered by the two research docs. The trigger pass cites them and this watch, and does not reopen on a busy day. Watch Q-262 (merge entries per weekly digest) is separate and stays as it is.
```

Why these numbers. The 0.75 and the 20 are Q-355's, kept so the two observed weeks (0.63, 0.65) stay comparable. Five days in condition 3 is longer than any weekend: the one long blocking wait in this window, Q-365, ran 64 hours from a Friday night to a Monday. Two entries, not one, so a single hard question does not fire it.

## 9. Other choices (one line each)

- **Review record:** kept in this doc, not in a `docs/reviews/` file, because the brief makes this doc the whole output.
- **No plan, checkpoint or test-strategy doc:** research only, with nothing to implement or test.
- **Which windows to show:** all five in section 3.1, since the brief's window and the earlier one share a day and neither alone answers "did the load grow".
- **Kinds (section 4):** sorted by hand with every entry listed, since no command can sort them.
- **No owner question:** one option dominates, and the two live levers are already in open entries (Q-377; Q-376 line B2). A third entry about asks would itself be an ask.
- **The unsteady brief policy for guides (section 3.5):** noted for the cycle, not ruled on. The owner's policy file already covers it.
- **Decision 040's trigger wording ("per cycle"):** left alone, as in the earlier research; the watch carries the working measure.

## Files read

Last verified: 2026-11-25

docs/working/briefs/2026-11-25-rerun-040-asks-research.md
docs/working/research-2026-11-20-reopen-040-asks-per-day.md
docs/decisions/040-questions-doc-owner-only.md
docs/working/watching.md
docs/working/questions.md
docs/working/questions-archive.md
docs/working/cycles/cycle-2026-11-21.md
docs/working/cycles/cycle-2026-11-23.md
docs/working/cycles/cycle-2026-11-24.md
docs/working/cycles/cycle-2026-11-25.md
docs/working/weekly/2026-11-20.md
docs/constraints.md
docs/dev-cycle.md
docs/roadmap.md
docs/failure-patterns.md
docs/working/research-2026-11-25-fact-check-policy-practice.md
docs/working/research-2026-11-25-roadmap-ideas-audit.md
docs/working/research-2026-11-19-area-a-merge-friction.md
docs/working/briefs/closed/
docs/human-author/answers-11-20-26.txt
docs/human-author/answers-11-23-26.txt
scripts/questions.sh
scripts/lib/dev-cycle-read.sh
skills/dev-cycle/SKILL.md
workflows/research-plan-implement.md
workflows/divergent-design.md
workflows/pr-prep.md
workflows/review-fix-loop.md

Also read, untracked in the main checkout and so not in this branch: the owner's `docs/human-author/answers-11-24-26.txt` (four bare answer lines) and `answers-11-20-26-2.txt`.

## For the dev cycle

**Apply: no change.** In short: since the one busy day (2026-11-20, 32 asks) the owner's load is 3.0 asks a day, against 6.1 a day in the week before it. Watch Q-355 fired on a count that includes that busy day, five of whose entries the earlier research had already counted when it set the bar. The options that would cut a busy day are the two the owner declined on 2026-11-20. The remaining ones would remove 2 of the 15 asks since, and the stronger of them waits on the owner's answer to Q-377.

**No brief, and no owner question.**

**File the watch in section 8** in place of Q-355, with the next free ID.

**Two notes for the cycle's own practice** (no rule changes):

- A text-only guide change was briefed as review on 2026-11-23 (Q-369) and a seven-guide change as self-merge on 2026-11-25. The owner's policy file (`docs/dev-cycle.md`, the never-line paragraph) lists self-merged `guides/` among the costs accepted, so the 2026-11-25 practice is the recorded one.
- When the owner answers Q-376, line B2 (may an approval carry to a new tip): this window's count for it is 2 of 32 merge entries (Q-354 and Q-361; Q-375 carried a fix and would still be asked).

**For the final message:** the rerun the closed watch Q-355 asked for found no change again. What is new this week is not the number of asks but their kind: on 2026-11-25 three of five new judgment entries were findings from research loops, and they are long reads.
