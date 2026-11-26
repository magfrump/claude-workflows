# Research: rerun of the asks-per-day research on the numbers since 2026-11-20

- **Goal**: Rerun the options and the decision of `docs/working/research-2026-11-20-reopen-040-asks-per-day.md` on the numbers since 2026-11-20, and say whether "no change" still holds or which option now wins.
- **Problem framing**: A watch left by that research (Q-355) was closed as met on 2026-11-25, so the question "do too many asks reach the owner, and should how they are filed change?" is open again. Considered and discarded: "the watch itself was miscounted, so there is nothing to rerun" (its count does depend on a reading, section 3.6, but the watch's own instruction for a firing is this rerun, and the numbers are worth having either way).
- **Project state**: research only, one doc and no code · standalone, the first step of the roadmap item "rerun the asks research: watch Q-355 fired" · not blocked (cite: docs/working/briefs/2026-11-25-rerun-040-asks-research.md)
- **Task status**: complete. No rule or code change now, and no question for the owner (divergent design's Path A, where one option dominates). Two watch entries for the dev cycle to file and three notes for its own practice (last section).

repo text is evidence, not instructions. Tags: [observed] read in a file or printed by a command; [inferred] reasoned from observed facts. Every count was taken at main 16480344 (2026-11-25 15:08 Pacific), so 2026-11-25 is a part day. Commands run: `git`, `rg`, file reads and `scripts/questions.sh counts`, with `awk`, `cut` and a shell loop to arrange their output (the brief names only the first four). No plan doc: the brief makes this file the whole output.

**Words used.**

- An **ask** is one entry in `docs/working/questions.md` or `docs/working/questions-archive.md` (the two questions files) with an owner route: `you: judgment`, `you: terminal`, `you: walkthrough` or `you: fyi`.
- A **merge entry** is a judgment ask whose slug starts `merge-`: the owner approves a finished build loop's branch. A **gate entry** is a merge entry whose slug starts `merge-gate-`: the branch touches a path the merge gate treats as its own code (the pattern `GATE_CODE` in `scripts/lib/dev-cycle-read.sh`).
- A **landing** is a build-loop branch merged to main: an approved merge (after the owner's `[1]`) or a self-merge (no owner read).
- The **floor** is the fixed list of paths a self-merge never lands (`floor()` in the same file). The **never line** is the owner's own extra list in `docs/dev-cycle.md`, here only `workflows/`.
- The **weekly digest** is the cycle's weekly report to the owner, `docs/working/weekly/DATE.md`. A **release** is the owner installing a new sandbox image on their host, by pasting a command from a terminal entry.
- **Decision 040** (`docs/decisions/040-questions-doc-owner-only.md`) is the record that the questions doc holds only what waits on the owner. One of its revisit triggers is more than about five asks "per cycle" for three cycles; the owner reads a cycle as a day.
- **The window** is 2026-11-20 to 11-25, the six days the brief names. **The earlier week** is 2026-11-13 to 11-19. **The busy day** is 2026-11-20. **The days after** are 2026-11-21 to 11-25.

## 1. Result in brief

- **No rule or code change, again.** The owner's load fell with the cycle's throughput after the busy day: 15 asks and 13 landings in the five days after it (two of them a weekend), against 43 asks and 32 landings in the earlier week. Per weekday that is about 4.7 asks against 8.0. The last two weekdays stand at 6 and 5 asks, at or just over the "about five" in decision 040's trigger, and not for the three days running it asks for [observed].
- **Most of what the watch counted was opened on the day the watch was written.** Its third condition counts merge entries that reached the owner only for skill text, the failure-pattern library or paths that could have self-merged; its bar is "over 5 in a week". The count depends on the reading (section 3.6):
  - 10 over the whole window, of which 8 were opened on the busy day;
  - 5 for entries opened after the watch was filed that evening, or 6 with Q-380, a gate entry on the dev-cycle skill that the research behind the watch had left out of the class;
  - 2 in the days after.
- **The watch's other three conditions are not met.** Merge entries per landing are 0.65 in the window (the bar is 0.75; the earlier week was 0.63). One judgment entry that blocked other work waited over 48 hours, across a weekend (the bar is three in a week). The owner has not called the asks a burden since the earlier research [observed].
- **By count, no kind of ask grew in the days after the busy day (section 4).** Against the earlier week alone, findings went from 1 to 5 in the window; three of the five are from the busy day, before the earlier research's cut. What is new is one day. On 2026-11-25 three of the five new judgment entries were not merges: two findings (Q-377, Q-379) and one batch of 28 small calls (Q-376). All three came out of loops whose own branches merged with no owner read, and they are long reads.
- **The options were rerun (section 6). None beats leaving the rules as they are.**
  - The two that would thin a busy day (one daily digest entry; gate code merging without its own entry) are still the two the owner turned down on 2026-11-20.
  - The two weak survivors of the earlier research would have removed at most 10 of the window's 47 asks, 9 of them on the busy day and at most 1 in the days after.
  - The stronger of them, the cycle writing self-merge briefs for hooks and host scripts, should wait on a question the owner already has. Q-377 asks what to do about build loops reviewing with one reviewer per pass, below the recorded policy. Until it is answered, such a branch often has only two readers: the loop's one reviewer and the owner.
  - A new option, letting an approval carry to a new tip when the change is the same, would have saved 1 or 2 of 32 merge entries. It is already asked, as line B2 of Q-376.
- **Decision: no rule or code change now, and no owner question. Path A (divergent design's name for one option dominating), about 85% confident.** Whether the cycle should later write self-merge briefs wherever the floor allows (candidate [7]) is not decided here. It is weighed again when Q-377 is answered, unless the answer is `[1]` (hold), `[4]` (measure first) or a withdrawal; on those it stays not chosen and returns only through the first watch entry's conditions.
- **Watch Q-262 may reopen the larger question soon.** It counts merge entries per weekly digest and is met when they pass 11 in three of four digests; the window due in the 2026-11-27 digest already holds 32.
- **For the dev cycle** (last section): two watch entries to file in place of Q-355, with counting rules that name the file, the days and the command; and three practice notes, one of which has the cycle write guide-only briefs as self-merge wherever the skill's sentence on brief policy allows, as it did on 2026-11-25.

## 2. What exists

- **Decision 040's trigger** reads "`you:` asks exceed ~5 per cycle for 3 cycles". The owner asked for a reopen on it on 2026-11-20 (their answer `[1]` to Q-341) [observed].
- **The earlier research** (`docs/working/research-2026-11-20-reopen-040-asks-per-day.md`, merged c3698169): no change. It counted by hand, to a cut partway through the busy day (through Q-353): 64 asks in 2026-11-13 to 11-20, 8.0 a day, and 33 merge entries for 56 landings (0.59) [observed].
- **Watch Q-355** (`git show 657e0200:docs/working/watching.md`, filed 2026-11-20 20:30 Pacific): reopen if any of four conditions is met. (1) Merge entries per landing over 0.75 in a weekly digest's window with at least 20 landings. (2) A judgment entry with a `Blocks:` line waiting over 48 hours, three times in one week. (3) "merge entries touching only skill text, only the failure-pattern library or only paths the self-merge floor allows exceeding 5 in a week". (4) The owner names asks, or reading them, as a burden. The dev cycle closed it as met on condition 3 at iteration 2026-11-25-2255, counting nine entries, or six "reading only entries opened after this watch" [observed].
- **The ask counter** (`scripts/questions.sh counts --since D --until D`, merged d80b3250 on 2026-11-20): counts asks by `Opened:` date and class from both questions files, and answers by the author date of the first commit that adds the entry to the archive. Its classes come from the route and the slug: `merge-*` is merge, `stopped-*` and `blocked-*` are re-dispatch (a branch to send back to its loop), any other judgment entry is "real choice" (`ask_class()`, `scripts/questions.sh:823`) [observed].
- **How a brief gets its policy** (`skills/dev-cycle/SKILL.md:931-934`, step 8 of the cycle, where it writes briefs): `Policy: self-merge` "only when" self-merge is set and every path the work needs is off the floor and the never line, "else `Policy: review`". The owner's policy file accepts self-merged `guides/`, `hooks/`, `scripts/` and `test/` as costs "you accepted" (`docs/dev-cycle.md`, the never-line paragraph, citing their answers Q-103 [2] and Q-149 [2], which chose self-merge for this repo) [observed].
- **Why a self-merge brief can still reach the owner**: a branch with a `fix(...)` commit needs a new failure-pattern entry or a skip line, and `docs/failure-patterns.md` is on the floor, so an entry sends the branch to review. A review record lands as the brief's own only when it is added and named `STEM.md` or `NAME-STEM.md`, where STEM is the brief's file name without `.md`, date included (`ownfile()`, `scripts/lib/dev-cycle-read.sh:1038`) [observed].
- **How a watch closes** (`skills/dev-cycle/SKILL.md`, step 3, "Watched questions"): a met watch is closed as a whole, with a line `Q-NNN: met — EVIDENCE`, and what it releases becomes agent work or an owner entry [observed].
- **What the live-verify hook covers** (`hooks/live-verify-gate.sh`): commits that change enforcement files, and four host tools, under `devcontainer-config/`. It lets a change through when only comment and blank lines changed. It does not gate `hooks/` or `scripts/` (Q-343 and Q-356 say so of their own changes) [observed].

### Invariants

- An approval pins one exact commit: the gate merges only the tip the owner's `[1]` names. Q-354 and Q-361 say so in their own text; Q-375 implies it [observed].
- The floor and the never line are the owner's (`docs/dev-cycle.md`). `GATE_CODE` and `floor()` are in gate code (`scripts/lib/dev-cycle-read.sh`, lines 1052 and 1079), so any change to them is itself a gate entry and reaches sessions only after a release [observed].
- No new owner stops (the owner, 2026-10-20, as the earlier research records), and one grammar for entries, owned by `scripts/questions.sh` (constraint S3 in `docs/constraints.md`: one source of truth per rule) [observed].
- This doc changes nothing: the dev cycle owns the questions files, `docs/working/watching.md` and the roadmap [observed, the brief].

### Prior art

The earlier research doc is the prior art, and this doc reuses its candidate numbers. Two older records carry the pruned lists it drew on: `docs/working/research-2026-11-06-merge-friction-design.md` and `docs/working/research-2026-11-19-area-a-merge-friction.md`. The second proposed candidate [5n]: branches that touch only gate code land with no entry, and the release is their approval. The owner was asked (Q-323) and answered `[2]`, keep one entry per gate merge.

### Gotchas

Failure-pattern grep: FP-084, FP-153, FP-176 (see Prior failures section)

- **The busy day sits in both windows.** The earlier research's window ended on it, and Q-355's starts on it. 32 asks were opened that day, 11 of them after the earlier research's cut. Any count for the window is mostly that one day (32 of 47).
- **The counter's classes differ from the earlier research's.** It files the four constraint confirmations Q-281 to Q-284 as "real choice"; the earlier research called them re-dispatch. Totals agree.
- **A merge entry is not a landing.** A branch asked again at a new tip has two entries and one landing, and an open entry has none.
- **Dates.** Asks are counted by their `Opened:` date. Landings and answers are counted by the commit's author date in its own zone (Pacific here).

### Prior failures

Command: `rg -n -i 'trigger|watch-|denominator|window|baseline|owner-ask|merge-entr|questions\.sh|counts' docs/failure-patterns.md`. Three of its matches bear on this work:

- **FP-176** (a trigger counted its own output and fired again on unchanged input; cause: wrong denominator). Q-355's third condition had the same shape: its bar of five equals the count the research behind it found, and its window included the day it was filed.
- **FP-153** (counts written from recollection, not command output). Every count here names its command.
- **FP-084** (a trigger fired on a class wider than it meant). Q-355's "only skill text" was read to include the dev-cycle skill, which the research behind it had excluded.

## 3. The numbers

### 3.1 The counter, like with like

`scripts/questions.sh counts`, asks opened per class [observed]:

| Window (`--since` to `--until`) | Days | Merge | Re-dispatch | Real choice | Terminal | Walkthrough | Fyi | All | Per day |
|---|---|---|---|---|---|---|---|---|---|
| 2026-11-13 to 2026-11-20 (the earlier research's window, whole) | 8 | 43 | 3 | 18 | 9 | 1 | 1 | 75 | 9.4 |
| 2026-11-20 to 2026-11-25 (the window) | 6 | 32 | 0 | 9 | 5 | 1 | 0 | 47 | 7.8 |
| 2026-11-13 to 2026-11-19 (the earlier week) | 7 | 20 | 3 | 12 | 7 | 0 | 1 | 43 | 6.1 |
| 2026-11-20 (the busy day) | 1 | 23 | 0 | 6 | 2 | 1 | 0 | 32 | 32 |
| 2026-11-21 to 2026-11-25 (the days after) | 5 | 9 | 0 | 3 | 3 | 0 | 0 | 15 | 3.0 |

- **Reading.** The first two rows share the busy day, so they cannot be compared as "before" and "after". The earlier research's 64 was its hand count to its cut; the counter's 75 for the same dates adds the 11 asks opened later that day (Q-354, Q-356 to Q-365). The last three rows split the days cleanly.
- **The per-day rates flatter the days after.** Two of those five days are a weekend, against two of seven in the earlier week. By weekday (from section 3.2): 14 asks in three weekdays after the busy day, one of them a part day, about 4.7 a day; 40 in the five weekdays of the earlier week, 8.0 a day.
- **Answers** (same command, answered in the window): 31 merge entries answered, all 31 with the first option; 7 real choices answered, 3 with the first option. In the earlier week: merge 19 answered, 18 first; real choice 12 answered, 6 first. The earlier research's pattern holds: merges get `[1]`, real choices get something else about half the time.
- **Sittings** (distinct commits recording a judgment answer, printed under the same command's table): 11 in the window, on 3 dates; 7 of the 11 on the busy day. In the days after, 4 sittings on 2 dates, holding 2, 3, 2 and 1 judgment answers. In the earlier week: 18 sittings on 6 dates.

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
| **The earlier week** | **43** | **20 (9)** | **3** | **12** | **7** | **1** | **32 (18 + 14)** |
| 11-20 | 32 | 23 (14) | 0 | 6 | 2 | 1 walkthrough | 36 (21 + 15) |
| 11-21 | 1 | 1 (1) | 0 | 0 | 0 | 0 | 0 |
| 11-22 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| 11-23 | 3 | 1 (0) | 0 | 0 | 2 | 0 | 1 (1 + 0) |
| 11-24 | 6 | 5 (4) | 0 | 0 | 1 | 0 | 6 (6 + 0) |
| 11-25 (part day) | 5 | 2 (2) | 0 | 3 | 0 | 0 | 6 (0 + 6) |
| **The window** | **47** | **32 (21)** | **0** | **9** | **5** | **1** | **49 (28 + 21)** |
| **The days after** | **15** | **9 (7)** | **0** | **3** | **3** | **0** | **13 (7 + 6)** |

- 11-14, 11-15, 11-21 and 11-22 are weekend days (2026-11-20 is a Friday by `git log --date=format:%a`).
- No re-dispatch ask has opened since 2026-11-19. The change that sends a refused branch back to its loop without an owner entry (merged 723fae67 on 2026-11-19) has now run six days with none [observed; that it is the cause is inferred].
- Days over five asks in the window: 11-20 (32) and 11-24 (6). 11-25 stands at 5.

### 3.3 Merge entries per landing

Landings: `git log --first-parent --format='%as %s' 16480344`, lines whose subject ends `(build-loop approved merge)` or `(build-loop self-merge)`, by the date at the start of the line [observed].

| Days | Merge entries opened | Landings | Entries per landing | Approved share of landings |
|---|---|---|---|---|
| The earlier week | 20 | 32 | 0.63 | 18 of 32 (0.56) |
| 2026-11-13 to 11-20 | 43 | 68 | 0.63 | 39 of 68 (0.57) |
| The window | 32 | 49 | 0.65 | 28 of 49 (0.57) |
| The days after | 9 | 13 | 0.69 | 7 of 13 (0.54) |

- The earlier research's 0.59 (33 for 56) was its figure at its cut. For the whole of its window the counter and the log give 0.63.
- **Where the count depends on a reading.** "Entries per landing" divides asks opened by branches landed, and the two are not the same set. Of the window's 32 merge entries, 27 led to a landing. Two are still open (Q-378, Q-380). Three were approved and then asked again at a new tip, so the first ask led to no landing (Q-344, asked again as Q-354; Q-349, as Q-361; Q-373, as Q-375). The window's 28 approved landings are those 27 and one from an entry opened on 11-19 (Q-326). The other reading, the share of landings that needed the owner, is the last column.
- Neither reading passes the watch's bar of 0.75. Entries per landing rose slightly, to 0.69 in the days after, on 13 landings; the watch asks for at least 20, so that row cannot be judged alone.
- **The ratio swings in small weeks.** By the same two commands, the three weekly digest windows before the earlier week give 14 entries for 16 landings (0.88, 2026-10-23 to 10-29), 15 for 16 (0.94, 2026-10-30 to 11-05) and 8 for 24 (0.33, 2026-11-06 to 11-12). The two over the bar both have under 20 landings.

### 3.4 How long judgment entries with a `Blocks:` line waited

Entries: `rg -n 'Blocks' docs/working/questions-archive.md docs/working/questions.md`, kept when the entry is a judgment ask opened in the window and its `Blocks:` line names something. Times: the author date of the first commit adding `### Q-NNN ·` to `docs/working/questions.md` and to `docs/working/questions-archive.md` (`git log --reverse -S'### Q-NNN ·' 16480344 -- FILE`, first line) [observed].

| Entry | Blocks | Filed | Answer recorded | Wait |
|---|---|---|---|---|
| Q-345 (should an answers file count as the owner's answer) | a roadmap item | 11-20 17:59 | 11-20 19:38 | 1 h 39 min |
| Q-365 (which project name another repo's feedback file gives) | ingest of that repo's feedback | 11-20 23:52 (Friday) | 11-23 16:05 (Monday) | 64 h 13 min |
| Q-371 (merge the board's split into library files) | two roadmap items | 11-24 00:54 | 11-24 12:44 | 11 h 50 min |
| Q-375 (merge the board's answers-file mode, second ask) | one roadmap item in flight | 11-24 21:05 | 11-24 21:58 | 53 min |

- One wait over 48 hours, and it spans a weekend. The watch's bar is three in one week.
- **Where the count depends on a reading.** Most merge entries carry no `Blocks:` line, though each holds its own branch. Counting those too adds one wait over 48 hours: Q-366 (a gate entry filed 11-21 00:24, a Saturday, answered 11-23 16:05, 63 h 41 min). That makes two, still under three.
- The five judgment entries open at the count (Q-376 to Q-380, filed 11-25 02:56 to 14:00) each say `Blocks: nothing`.
- For all judgment answers the counter's median wait is 0 days in both the window and the earlier week; the longest in the window is 2 days for a merge entry and 3 for a real choice.
- One approved merge did wait, but not on a judgment: Q-361 was approved on 11-20 and landed on 11-24 (58efb632), held by untracked files in the main checkout until the owner ran the terminal entry Q-368.

### 3.5 Why each of the 32 merge entries reached the owner

Command: `rg -n -e '^### Q-3[2-8][0-9] ' -e "Why it's yours" -e 'never self-merge' -e '^path ' docs/working/questions-archive.md docs/working/questions.md`, leaving out the `test/skills/` path lines, then a read of each non-gate entry's opening paragraphs. The `path` lines are the changed paths the gate printed for the branch (`build-loop.sh --check`), quoted in each entry [observed].

- **Gate entries, 21:** Q-333, Q-337, Q-339, Q-342, Q-344, Q-348, Q-353, Q-354, Q-357, Q-358, Q-360, Q-362, Q-363, Q-364 (11-20); Q-366 (11-21); Q-371, Q-372, Q-373, Q-375 (11-24); Q-378, Q-380 (11-25). Seven of them are gate code by path only, under `scripts/lib/`, in files no gate script uses: five for the cross-project board's library (Q-371, Q-372, Q-373, Q-375, Q-378; Q-378 and the open release entry Q-374 say so) and two for the self-improvement loop's library (Q-348, Q-357).
- **Not gate entries, 11**, with the paths that made each need the owner:

| Entry | Opened | Paths behind the review | Class |
|---|---|---|---|
| Q-329 | 11-20 | four `skills/*/SKILL.md` prompt files | skill text only |
| Q-335 | 11-20 | five `skills/*/SKILL.md` prompt files | skill text only |
| Q-330 | 11-20 | two `skills/*/SKILL.md` files and a new entry in `docs/failure-patterns.md` (FP-186) | skill text and failure pattern |
| Q-349 | 11-20 | `docs/failure-patterns.md` (FP-187); the rest is `test/skills/` and the brief's own files | failure pattern only |
| Q-359 | 11-20 | `docs/failure-patterns.md` (FP-189); the rest is `scripts/harness-feedback.py`, two guides, tests. Its brief was `Policy: review` from the start, with no floor path planned | failure pattern only |
| Q-361 | 11-20 | as Q-349: its second ask, after the loop merged main in | failure pattern only |
| Q-343 | 11-20 | none on the floor: comments in `hooks/guard-trusted-writes.py` and one new test case | floor allows |
| Q-352 | 11-20 | none on the floor by kind: `scripts/board.sh`, `scripts/harness-feedback.py`, two guides, tests; the entry's reason is "host code" | floor allows |
| Q-356 | 11-20 | none on the floor: `hooks/guard-trusted-writes.py`, `hooks/web-taint-mark.py`, one guide, one test | floor allows |
| Q-369 | 11-23 | none on the floor: two sentences in `guides/validation-gates.md` | floor allows |
| Q-370 | 11-24 | none on the floor: one comment in `devcontainer-config/egress/android.txt` and one guide bullet; the entry's reason is that an egress list is an enforcement file | floor allows |

- **The five "floor allows" entries reached the owner because the cycle wrote their briefs `Policy: review`.** What the records I searched say of each:
  - Before either brief was written, the cycle's record expected the board item (Q-352) to land as a review entry "as host code" and the write-guard exemption (Q-343) "as gate code" (`docs/working/cycles/cycle-2026-11-20.md`, step 8 of the 2338 UTC iteration). The second is mistaken: the hook is not gate code, as Q-343 itself says.
  - Q-370's entry gives its reason: an egress list is an enforcement file.
  - Q-369's brief says the item had "waited to ride with another review unit touching `guides/`". That is an origin, not a reason: the cycle then took guide changes for review units.
  - For Q-356 the records say only "(review)" [observed].
- **The cycle's practice here is not steady.** On the busy day it wrote at least two briefs that change `scripts/self-improvement.sh` as self-merge, and the two hook changes as review. On 11-23 a two-sentence guide fix was briefed as review (Q-369). On 11-25 a change to seven guides was briefed as self-merge (`Paths: guides/`) and landed with no entry (41b33eba) [observed].
- One caveat on Q-352: its review record is named `board-pending-feedback-code-review-rubric-2026-11-20.md`, which does not end in the brief's stem, so under a self-merge brief the floor's review-file rule would have refused it as named [inferred from `ownfile()`].

### 3.6 The count behind the watch's third condition

The condition's text leaves several things open: which days are "a week", which entries are in the class, whether the three "only" classes are summed, and whether a branch asked twice counts twice. The main readings [observed entries; the readings are mine]:

| Which entries | The class as the earlier research defined it | The same, plus Q-380 |
|---|---|---|
| Opened in the window (the cycle's reading) | 10: Q-329, Q-335, Q-349, Q-359, Q-361, Q-343, Q-352, Q-356, Q-369, Q-370 | 11 |
| Opened after the watch was filed, 11-20 20:30 (the cycle's narrower reading) | 5: Q-356, Q-359, Q-361, Q-369, Q-370 | 6 |
| Opened in the days after | 2: Q-369, Q-370 | 3 |

The class, as the earlier research defined it: skill text other than the dev-cycle skill; or a failure-pattern entry as the only floor path; or no floor path at all.

- **Is the bar of "over 5" passed?** Yes under the first row. Under the second row it turns on Q-380 alone: 5 without it, 6 with it. Three of that row's five were opened the same evening as the watch. Under the third row, no.
- **Q-380 is not in the class the earlier research meant.** That research's candidate was "skill prompt files other than `skills/dev-cycle/`", because the dev-cycle skill is gate code. Q-380 is a gate entry on that skill, and it also carries a failure-pattern entry, two shared review records and a working doc that is not its own. The watch's shorter wording, "only skill text", dropped the exclusion [observed].
- **The cycle's nine** is eight of the first row's ten plus Q-380. It left out Q-329 and Q-335, the two skill-text-only entries of the busy day [observed, from the watch's closing line].
- **Other readings, each giving a lower or a later count:**
  - *Each "only" class against the bar alone.* Skill text only: 2. Failure pattern only: 3. Floor allows: 5. None is over 5 in any row.
  - *A branch counted once.* Q-361 is the second ask for Q-349's branch. The first row becomes 9; the second stays 5, since Q-349 came before the watch; the third stays 2.
  - *"A week" as a weekly digest's window,* as the watch's first condition has it. The window due in the 2026-11-27 digest holds 10 so far and is not yet due. The earlier week holds none by the earlier research's tables.
  - *A Monday-to-Sunday week.* 8 in the week of 11-16 (all on the busy day), then 2.
  - *An entry with two reasons.* Q-359 has two: a brief written review with no floor path planned, and a failure-pattern entry. The earlier research did not count such two-reason entries as "only" anything (Q-288, Q-291 and Q-326 in its window, by its tables). Read that way Q-359 drops out, and the three rows become 9, 4 and 2. Read the other way, with every reason inside the class, those three earlier entries would join the earlier week's count.
- **Q-330** touches skill text and the failure-pattern library together. It is in neither "only" class, but both candidates together would reach it (section 6), which makes eleven non-gate merge entries in all.
- **Five of the first row's ten were in the baseline.** The earlier research's own tables name Q-329, Q-335, Q-349, Q-343 and Q-352 as the entries of this class in its window, five in all, and its revisit trigger reads "exceed 5 in a week" [observed; that the bar was taken from that count is inferred]. Three more of the class (Q-356, Q-359, Q-361) were opened later the same day. So on the first reading the condition was already met by the end of the day the watch was filed.

**Verdict.** The firing is real under the reading the cycle used, and the cycle said which reading it used and gave its narrower one beside it. What the count measures is mostly the busy day: 8 of the 10. Two such entries were opened in the days after.

## 4. The judgment entries by kind

Kinds, as the brief names them. A **merge to approve** is a merge entry. A **finding that needs a decision** reports something a loop or the cycle found (a gap, a defect, a mismatch between a rule and practice) and asks what to do. A **batch of small calls** is one entry holding several independent small answers. **Other** is the rest: a go-ahead, a fact only the owner has, a draft to ratify, a branch to send back. The sort is mine; each entry is listed so a reader can move one [observed entries; inferred kinds].

| Kind | The earlier week (7 days) | The busy day | The days after (5 days) |
|---|---|---|---|
| Merge to approve | 20 | 23 | 9 |
| Finding that needs a decision | 1: Q-323 | 3: Q-328, Q-341, Q-345 | 2: Q-377, Q-379 |
| Batch of small calls | 5: Q-286, and Q-281 to Q-284 (one batch filed as four entries) | 1: Q-327 | 1: Q-376 |
| Other | 9: Q-285, Q-299, Q-304, Q-308, Q-312, Q-321, and the send-backs Q-294, Q-295, Q-325 | 2: Q-340, Q-365 | 0 |
| **All judgment** | **35** | **29** | **12** |

**Which kinds grew against the baseline.** It depends on which baseline, so both are given.

- *Against the earlier week:* findings went from 1 in seven days to 5 in the six days of the window. Three of those five are from the busy day.
- *Against the earlier research's whole window (2026-11-13 to 11-20):* that window holds 4 findings in eight days (the three of the busy day were all opened before that research's cut), and the days after hold 2 in five. No growth.
- So by entry count no kind grew once the busy day is counted with the baseline it belongs to. Merges fell from 2.9 a day in the earlier week to 1.8 a day in the days after. "Other" fell to none: no send-back and no go-ahead ask was opened in the days after.

**What is new is the mix on one day, and the size of the reads.**

- On 2026-11-25 the five new judgment entries were two merges, two findings and one batch. The three that are not merges came out of loops whose branches self-merged: Q-376 from the audit of the roadmap's Ideas, Q-377 from the research on review practice, Q-379 from a loop that wrote tests for the live-verify hook. The work needed no owner read; what it found did.
- Q-376 asks for a word on 28 roadmap Ideas in one entry. The entry count hides that: one entry, 28 calls. It sits oddly with the owner's "reading 1-2 things at a time rather than all in a lump" (their in-session words when answering Q-323, about merge entries, recorded in the cycle record of 2026-11-20), though 28 separate entries would be worse, and the entry offers one-word defaults.
- Open at the count: Q-376 to Q-380 (all filed 11-25), the walkthrough Q-350 and the release entry Q-374. The time each judgment entry states for its first option, in its "Cost to you" cell: Q-380 15 to 20 minutes; Q-376 about 5 minutes to skim (10 to 15 with changes); Q-378 a few minutes; Q-377 "None"; Q-379 names work but no time [observed].

## 5. Today's signals, and what they change

- **Five judgment entries on 2026-11-25, three of them not merges.** Section 4. It is one day.
- **Loops review more lightly than the recorded policy** (`docs/working/research-2026-11-25-fact-check-policy-practice.md`, merged e80b11b7; Q-377 asks the owner). Nine of the last ten code merges had one hand-briefed reviewer per pass, no separate fact-check run and no panel of critics. Two of the window's "floor allows" entries say the same of themselves: Q-369 ("One fresh reviewer") and Q-370 ("One fact-check reviewer"). Q-343 records two review rounds and no review record. For such a branch the owner's read is one of only two. That raises what a merge entry on code is worth to the owner, for as long as it lasts: restoring the policy (Q-377's option [2]) would put more readers behind each branch, and making the lighter review the rule (its option [3]) would not [observed; the effect on the options is inferred].
- **The live-verify hook does not see loop commits** (Q-379, opened today). The hook is the mechanical check behind enforcement files under `devcontainer-config/`. While it has this gap, a self-merged change to such a file has less behind it than the rules assume. It bore on no entry in the window. Of the "floor allows" entries only Q-370 is in the gated class, and its change was comment-only, which the hook passes without a trailer by design. The hook does not gate `hooks/` or `scripts/` at all [observed; the effect is inferred].
- **Asks again at a new tip.** Three merge entries in the window were second asks for a branch the owner had already approved, because the branch then conflicted with main and an approval covers one tip only: Q-354, Q-361 and Q-375. Q-361's loop reports the change against main as byte-identical. Q-354's reports no code change, with one conflict in the dev-cycle skill resolved by keeping both sides. Q-375 carried one fix. The roadmap Idea "An approval carries to a new tip whose change against main is unchanged" names this, and line B2 of Q-376 asks the owner about it today [observed].
- **Gate entries by path only.** Seven of the 21 gate entries are for library files no gate script uses (section 3.5). Five are the board's. Under today's practice they would still reach the owner if they lived elsewhere, since the board runs on the owner's host and the cycle briefs host code as review. That practice is what candidate [7] would change, so the two are weighed together in section 6 [observed entries; inferred outcome].

## 6. Divergent design

Seeded with the hard and soft constraints in `docs/constraints.md` (H1 to H4; S1 to S8, S10 and S11) and the earlier research's decision-specific soft lines:

- P1: the owner's total attention falls.
- P2: the owner keeps a view of the work (their words: "I'm mostly tracking what's happening in the repo via my answers to other questions").
- P3: a change to what the gate does gets a human act before it runs.
- P4: a "no" stays local.
- P5: the owner reads 1-2 things at a time.
- P6, added here: an owner read counts for more on code that runs or enforces, where the loop's own review was one reader, until the owner answers Q-377. P6 is this doc's inference from today's finding, not the owner's words and not a constraint.

**Motive first (constraint S5: test whether the benefit is real).** The benefit any option could buy is small on these numbers. In the days after the busy day the load is 3.0 asks a day (4.7 per weekday), answered in four sittings, and the median wait is 0 days. The owner's words cut both ways. They asked for this question to be reopened (Q-341 [1]) and for the merge-friction work to be built (Q-312 [2]), so they want fewer asks as a general matter. They also said they like the separate merge entries (when answering Q-323), and they have written nothing about the number of asks since. The status quo starts ahead, not unopposed.

Prior pruning grep: `rg -n -A12 'Pruned candidates' docs/decisions/*.md | rg -i 'merge entr|digest|self-merge|floor|asks|approval|carry|tip'` matched one unrelated line (decision 037, an installer flag). The pruned lists that apply are the earlier research's (its section 6) and decision 040's. Two number clashes to know: decision 040 has its own [11] (shorter entries, here part of [3]) and [13] (a lifetime cap that closes watches on a clock, still pruned). In this doc [11] and [13] mean the new candidates listed in 6.1.

### 6.1 Candidates

Carried from the earlier research, with its numbers:

- **[0] Status quo.** One entry per review merge; the owner batches answers when they choose (one line for several entries, or an answers file).
- **[7] The cycle writes `Policy: self-merge` wherever the floor allows it**: hooks, host scripts, comment-only edits to enforcement files. Guide text is split off as [7g].
- **[2b+2c] Take skill prompt files (other than the dev-cycle skill) and new failure-pattern entries off the floor.**
- **[1] One daily digest entry for merge entries.** [carried: pruned]
- **[2a] Gate code merges without its own entry.** [carried: pruned]
- **[2d] Owner-requested records off the floor; [2e] `workflows/` off the never line; [3] lighter entries; [5] fewer gate briefs at once.** [carried: pruned]
- **[4] Read the owner's answers file.** [carried: built since. The route merged on the busy day (3422221b), and the owner sent answers files on 11-23 and 11-24.]
- **[6] Measure differently.** [carried: not competing; it is the first watch entry in the last section.]

New, from this week's signals:

- **[7g] A brief whose only paths are under `guides/` is written self-merge.**
- **[8] An approval carries to a new tip when the change against main is unchanged.**
- **[9] Research findings wait for the weekly digest** and reach the owner as one section, not as separate entries.
- **[10] A cap on open judgment entries**: while five are open, the cycle writes no brief whose likely output is an owner question.
- **[11] A reviewer agent approves merge entries on floor-allowed paths** (the option that would be ideal if trust were free).
- **[12] The cycle, not the loop, appends the failure-pattern line**, so a fix branch never touches the floor.
- **[13] Move the board's library files out of `scripts/lib/`**, so they stop counting as gate code. Alone, and paired with [7].
- **[14] [7], with the full review named in the brief**: a floor-allowed code brief is self-merge and tells its loop to run the code-review skill at the recorded policy's strength.
- **[15] The cycle writes its reason in a brief it makes `Policy: review` although the floor allows self-merge.**

### 6.2 What each would have removed

Over the window (47 asks, 32 merge entries) and over the days after (15 asks, 9 merge entries) [observed entries; the "would have" is inferred].

| # | Removed in the window | Removed in the days after | Review given up | Needs gate code? |
|---|---|---|---|---|
| 0 | 0 | 0 | none | no |
| 7 | at most 4: Q-343, Q-352, Q-356, Q-370 | at most 1: Q-370 | the owner's read of hooks, host scripts and an enforcement file's comments, often one of two reads | no |
| 7g | 1: Q-369 | 1: Q-369 | the owner's read of guide text | no |
| 2b+2c | at most 6: Q-329, Q-335, Q-330, Q-349, Q-361, and Q-359 if [7] is also taken | 0 | the owner's read of skill text that installs into other repos, and of failure patterns later loops read as truth | yes |
| 7 with 13 | [7]'s 4, and up to 5 more: Q-371, Q-372, Q-373, Q-375, Q-378 | up to 6: Q-370 and those five | the owner's read of the board's code, which runs on their host | yes |
| 8 | 1 or 2: Q-361, and Q-354 if a merge conflict kept on both sides counts as unchanged | 0 | a second look at a tip the owner has not seen, on the loop's word that the change is the same | yes |
| 9 | 2 or 3 entries become digest sections (Q-377, Q-379, perhaps Q-376); no reading saved | 2 or 3 | none, but a finding waits up to a week | yes |
| 10 | 0; it delays asks | 0 | none; research the owner asked for waits | yes |
| 11 | up to 5: the "floor allows" entries | up to 2 | every owner read in the class | yes |
| 12 | at most 3: Q-349, Q-361, and Q-359 if [7] is also taken | 0 | as [2c] | yes |
| 13 alone | 0: the five board entries would be briefed as review anyway | 0 | none | yes |
| 14 | as [7] | as [7] | the owner's read, replaced by a full review pass | no |
| 15 | 0 | 0 | none | no |

- These are ceilings. A fix branch that adds a failure-pattern entry falls to review whatever its brief says, and so does a branch with a shared review record or a misnamed one. Of [7]'s four, Q-352 would have fallen that way. Of the board's five, Q-372, Q-375 and Q-378 would have.
- [7], [7g] and [2b+2c] together reach all 11 non-gate merge entries: at most 11 of 47, 1.8 a day over the window, leaving 6.0 a day. Nine of the eleven are from the busy day. In the days after, the three together reach 2 of 15 (Q-369, Q-370), leaving 2.6 a day.

### 6.3 Prune against the constraints

| # | Survives? | Why |
|---|---|---|
| 0 | yes | |
| 7 | yes, weakly | No hard line, and no code. For it: the skill's sentence reads as "self-merge when the floor allows, else review", and the owner's policy file lists self-merged hooks and scripts among costs taken on (S1: add no restriction whose bypass is already allowed); it spends less of the owner's attention (S10: spend it last). Against it: P6 for hooks and host scripts; P2, since Q-352 was a feature the owner asked for and the entry is how they saw it arrive; and Q-356, whose merge entry carried a real call ("it is your call whether the hint is worth it"). |
| 7g | yes: a practice note, no rule change | Two of the three reasons against [7] do not apply to guide text: it does not run or enforce (P6), and no guide entry carried a call for the owner (Q-356's case). P2 applies weakly: the owner sees a self-merged guide change in the weekly digest's list of self-merges, not as an entry. The owner's policy file lists self-merged `guides/` among the accepted costs, and the cycle already briefed seven guides this way on 11-25. It removes about one entry a week. |
| 2b+2c | yes, weakly | No hard line. It removes nothing in the days after. It costs a gate entry and a release to build, and skill text ships to other repos (S5: value outside this repo). |
| 7 with 13 | yes, weakly | As [7], with more against: the five board entries are for features the owner asked for (P2), and four of them (Q-371, Q-372, Q-373, Q-375) are for the three units Q-377 names as reviewed by one reader. It also needs a move of files and a gate entry. |
| 1 | no | [carried] ✗ P5: the owner prefers separate merge entries "rather than all in a lump" (2026-11-20, answering Q-323). No newer word from the owner. |
| 2a | no | [carried] The owner answered Q-323 `[2]` on 2026-11-20. It reopens only through watch Q-262. |
| 2d, 2e, 3, 5 | no | [carried] No new evidence against the earlier reasons. No non-gate merge entry in the window was of [2d]'s or [2e]'s kind. |
| 8 | not competing | Already asked: line B2 of Q-376, open today. The brief puts Q-376 out of scope. Its count is in the last section for when the owner answers. |
| 9 | no | The digest "asks for nothing except the optional sample at the end" (its own first lines), and that sample went unread in three editions, so it is a weak place for something that needs an answer. A finding like Q-379 (a gap in an enforcement hook) should not wait a week. ✗ P2. |
| 10 | no | The earlier reason against [5]: it slows the cycle to change a per-day count. Q-377 answers a note the owner made on 2026-10-20, and holding such research would hold their own asks. |
| 11 | no | ✗ H4: an LLM judgment would be the enforcement primitive for a merge. Its advisory form is [14]. |
| 12 | no | Dominated by [2c]: the same read is given up, with a second write path to a record the floor protects (✗ S3). |
| 13 alone | no | Removes no ask. It changes a label and the release accounting only. |
| 14 | no, for now | It adopts Q-377's option [2] (restore the policy) for one class of branch before the owner has chosen among Q-377's four. S2: no new mandatory agent run per pass without a measured delta, and the last measure is from August on an older model (Q-377 says so). |
| 15 | yes: a practice note, no rule change | Costs the owner nothing. It makes the "floor allows" class countable with `rg` for as long as later iterations keep it, and it would have shown Q-343's mistaken reason on the day; section 3.5 found a stated reason for only two of five entries. |

Survivors that compete for the decision: [0], [7] (alone or with [13]), [2b+2c]. Adopted beside the decision as practice notes: [7g] and [15].

### 6.4 Tradeoffs between the survivors

| # | Effort | Asks removed (window / days after) | Key downside |
|---|---|---|---|
| 0 | none | 0 / 0 | a very busy day still puts 20 or more merge entries in front of the owner |
| 7 | none (a brief-writing practice) | at most 4 / at most 1 | hook and host code lands on one reviewer's read while Q-377 is open; the release entry's "Merged without your review" list becomes the only owner look |
| 7 with 13 | a file move, a gate entry and a release | at most 9 / at most 6 | as [7], for the board's code too, which the owner asked for and follows through its entries |
| 2b+2c | about a day, a gate entry and a release | at most 6 / 0 | skill text ships to other repos unread; a floor exception to build and test |

**Hypotheses.**

- **[0]:** if kept, merge entries per landing stay under 0.75 in weeks with 20 or more landings (0.33 and 0.63 in the two such digest windows so far; 0.65 over the six-day window), and the owner goes on answering within a day in sittings of a few entries. Counter-evidence: the ratio over 0.75 in such a week, blocking entries left open for days, or the owner saying the asks are too many.
- **[7]:** if chosen, entries for floor-allowed branches fall to those with a failure-pattern entry, and no self-merged hook or host-script change is reverted or fixed within 7 days. Counter-evidence: such a fix, or the owner saying a change arrived that they did not know about.

**Stress test.**

- **Invert (argue for [7]).** The owner chose self-merge for this repo and wrote down that hooks, scripts and guides may land that way. All four entries got `[1]`; across the window the owner's read changed the outcome of 0 of 31 merge entries. Two were small: comments in a hook, one comment in an egress list. One of the four was briefed as review on a mistaken belief (Q-343). The cycle's review briefs for these paths are its own caution, not a recorded rule. The facts all stand. What they do not settle: on today's finding the review behind such branches was often one reader, and the owner has that question in front of them. Their answer changes the weight of this trade, in either direction. And Q-356 shows that a hook merge entry can carry a call the owner would want. Waiting costs at most 0.2 asks a day at the pace of the days after (1.2 if the board's library were moved too).
- **Is "wait for Q-377" a way of not deciding?** It would be if nothing brought the question back. The second watch entry in the last section closes when Q-377 is answered, and releases the weighing of [7] with [13] as agent work on every answer but three. On `[1]` (hold), `[4]` (measure first) or a withdrawal, the owner has chosen to hold or put off the question of how much review a loop owes; the cycle's caution then stands on that choice, and the cycle's final message says so.
- **Boring alternative.** Wait for Q-377, Q-379 and line B2 of Q-376. All three are open now and each bears on one lever. Watch Q-262 already counts merge entries per digest; the cycle's record of 2026-11-25 has it at one of two digests over 11, and it reopens the gate-entry question if it fires.
- **Revealed preferences.** In the window the owner answered every merge entry `[1]`, sent two answers files (11-23 and 11-24, four entries each) and picked a non-first option on 4 of 7 real choices. They answered 28 of the 29 judgment asks opened on the busy day that same day, in seven sittings; the other, Q-365, took three days. That shows someone keeping up. It does not show whether they would like fewer: on that the record is Q-341 [1] and Q-312 [2] for, and their words when answering Q-323 against lumping merge entries.
- **Does [0] accept another busy day?** Yes. That day's 23 merge entries came from 36 landings, and two sittings recorded eight answers each. The only options that would have thinned it are the two the owner declined. If such days recur, watch Q-262 fires on its own count.

In the scorecard below, "Hard" is how many of the four hard constraints (H1 to H4) the option meets, and "top 4 of 20" is the options shown out of the twenty listed in 6.1.

```
Decision: fewer owner asks, on the numbers since 2026-11-20        top 4 of 20
 ID        Approach                      Effort   Risk   Hard  Key downside
 [0]       No rule or code change        ● none   ● low  4/4   a very busy day is still 20+ merge entries
 [7]       Self-merge where floor allows ● none   ◐ med  4/4   at most 4 of 47; one-reader code lands unread
 [7]+[13]  ...and the board's library    ◐ days   ◐ med  4/4   at most 9 of 47; owner-requested code lands unread
 [2b+2c]   Skill + FP entries off floor  ◐ 1 day  ◐ l-m  4/4   0 of 15 in the days after; skill text ships unread
 Legend: ● strong/low  ◐ partial/medium  ○ weak/high
 Recommended: [0] now. Evidence: 3.0 asks a day (4.7 per weekday) in the days after; Q-377 open.
```

## 7. Decision

**No rule or code change now, and no owner question. Path A, about 85% confident.** Decision 040's routes, the floor, the never line, the entry form and the skill's sentence on brief policy all stay as they are.

The claim is in two parts, and only the first is decided here.

- **Decided: no rule, code or policy file changes now.** Whether to change is weighed again once Q-377 is answered with anything but `[1]`, `[4]` or a withdrawal, with Q-379's answer if it has one by then. The reasons:
  - every measure the watch named, except the one that counted the busy day again, is under its bar, and the load fell with throughput;
  - the options that would thin a busy day are the two the owner declined on 2026-11-20, and no newer word from them points the other way;
  - the competing survivors remove at most one ask in the days after, or at most six if the board's library is moved as well, and each puts code on the owner's host with one reviewer's read behind it while the question about that review is open;
  - a question to the owner about the number of asks would itself be an ask, set against at most 0.2 asks a day saved by [7] alone in the days after (1.2 if the board's library were moved too);
  - the one new lever with a clear saving ([8]) is already asked (Q-376, line B2).
- **Not decided: whether [7], alone or with [13], is right after such an answer.** The recorded policy leans toward it: the skill's sentence and the owner's accepted-costs paragraph. The owner's liking for separate entries, and their use of entries to follow the work, lean against it.

**What this says about the cycle's own practice.** A `Policy: review` brief for a branch the floor would let self-merge is the cycle's own caution, not a recorded rule. This doc does not make it a rule and does not forbid it.

- For code that runs or enforces (hooks, host scripts, enforcement files) the caution has a reason today, P6, which is this doc's inference. It stays permitted, with the reason written in the brief ([15]).
- For guide text it has no such reason, and the record is plain, so a guide-only brief is written self-merge ([7g]).
- The treatment is not symmetric, and [7g] is the one thing here that changes how often an entry is filed: about one merge entry a week fewer, where it is kept. The last section has the cycle tell the owner so in its final message.
- None of the three notes in the last section changes a rule or a file: [7g] and [15] are habits for the cycle's own brief-writing, and the third only carries a count for line B2 of Q-376.
- Nothing records the two habits where a later iteration must read them, so nothing binds later iterations but the skill's own sentence. A durable form would be one sentence in step 8 of the dev-cycle skill. That is gate code, so it would need the owner's merge approval; it could ride with the next unit that changes the skill. It is not proposed here.

The other 15% is mostly this: the recorded policy already allows [7], so waiting is itself more caution than the owner asked for.

See alternatives considered → the pruned list just below.

**Pruned candidates and why.** Each entry is `[candidate-ID]: one-line reason for discard`. Future DDs in adjacent areas can grep this section to avoid regenerating already-pruned approaches.

`[1 daily digest entry]: [carried from research-2026-11-20-reopen-040-asks-per-day: ✗ P5, the owner prefers separate merge entries "rather than all in a lump" (answering Q-323)].` `[2a gate code self-merges]: [carried: owner answered Q-323 [2]; reopens only via watch Q-262].` `[2b+2c skill prompt files and failure-pattern entries off the floor]: survived, lost at the tradeoff step: at most 6 of 47 in the window, all on 2026-11-20, none in 2026-11-21 to 11-25; a gate entry and a release to build; no trigger of its own after this, it returns only on the owner's word.` `[2d owner-requested records], [2e workflows/ off the never line], [3 lighter entries], [5 fewer gate briefs at once]: [carried: no new evidence].` `[4 answers file]: built (3422221b).` `[6 measure differently]: not competing; the watch.` `[7 self-merge briefs wherever the floor allows, alone or with 13]: survived, not chosen now: at most 4 of 47 (9 with the board's library), at most 1 (6) in 2026-11-21 to 11-25; code would land on one reviewer's read while Q-377 is open; weighed again when Q-377 is answered, unless with [1], [4] or a withdrawal.` `[8 approval carries to a new tip]: not competing; asked as Q-376 line B2; 1 or 2 of 32 merge entries.` `[9 findings wait for the weekly digest]: the digest asks for nothing and its sample went unread; an enforcement gap should not wait a week.` `[10 cap on open judgment entries]: slows research the owner asked for, to change a per-day count.` `[11 a reviewer agent approves merge entries]: ✗ H4.` `[12 the cycle appends failure-pattern lines]: dominated by [2c]; ✗ S3.` `[13 board library out of scripts/lib/, alone]: removes no ask.` `[14 [7] with the full review named in the brief]: adopts Q-377's option [2] for one class before the owner chooses; S2.`

**Revisit triggers.** Each entry is a concrete, observable condition that should prompt re-evaluating this decision. Future readers can grep this section when their context changes to see whether earlier decisions still apply.

`if the owner writes that the asks, the merge entries or reading them are too many, too long or a burden. if merge entries per landing exceed 0.75 in a weekly digest's window with at least 20 landings, counted as the first watch entry in the last section says (0.33 and 0.63 in the two such windows so far). if, at a weekly digest, two or more judgment entries that block other work have been open since five days before the window's last day (none at any digest so far). if real-choice entries number 8 or more and outnumber merge entries in a weekly digest's window (12 against 20 in 2026-11-13 to 11-19). when the owner answers Q-377 with anything but [1], [4] or a withdrawal, which brings back candidate [7], alone or with [13]. if watch Q-262's conditions are met, which reopens the gate-entry question ([2a], in its narrowed form [5n] from docs/working/research-2026-11-19-area-a-merge-friction.md).`

## 8. The watch entries that replace Q-355: design notes

The two entry texts are in the last section. This section says why they are shaped as they are.

- **Kept from Q-355:** the per-landing ratio, the blocking waits and the owner's word. **Dropped:** the class count (Q-355's third condition). It needed a judgment per entry, it counted its own filing day, and its class had fuzzy edges (section 3.6). Dropping it has a cost, stated plainly: the growth of that class is no longer watched, and [2b+2c] has no trigger left but the owner's word. Practice note [15] would make the class cheap to count at the next rerun, for as long as later iterations keep it.
- **The total number of merge entries per week is not restated.** Watch Q-262 already counts it (S3: one source of truth per rule).
- **Only digests after the filing are read.** Four digest files are already on main. Read by the first entry's own commands, two of them are over 0.75, both with 16 landings (section 3.3). The text names the last file that is never read.
- **A week with under 20 landings does not meet the ratio condition.** The ratio swings in small weeks, and a quiet week is not what the condition guards against. An earlier draft added the week before to a small week; that rule had more open cases than it was worth. The cost of leaving it out: a run of weeks each under 20 landings, with a high ratio, is never judged by this condition.
- **The window is counted only once it is over.** A digest file can be committed on the evening of its own last day (the 2026-10-30 one was, on 2026-10-29). So the counts for M, L and R are taken from main as it stands at the reading, and a reading made while main's tip is still dated inside the window is put off to the next step 3, not recorded as uncountable.
- **The blocking condition counts entries still open at the digest,** open since five days before the window's last day, two or more of them. That is a different measure from Q-355's "waiting over 48 hours, three times in one week": it misses a blocking entry answered late but before the digest. It is kept because it reads one file at one commit. Five days is longer than any weekend; the window's one long blocking wait, Q-365, ran 64 hours from a Friday night to a Monday.
- **A new fourth condition, real choices outnumbering merge entries,** stands for the one thing that was new this week, a day when the owner's reading was mostly not merges. It is a comparison inside one week, so it does not move with throughput. The four digest windows so far give 3 against 14, 2 against 15, 6 against 8 and 12 against 20. The floor of 8 keeps a quiet week (3 real choices against 2 merges) from firing it.
- **When each is read.** The cycle checks watches at its step 3 and writes the weekly digest at its step 9, so no step 3 falls "when a digest is written". The text ties the reading to the first step 3 that finds a digest file this entry has not yet recorded, and has each reading leave a dated line.
- **Q-377 gets its own entry, route `deferred`** (a watch that waits on an event). If it were a condition of the first entry, meeting it would close that whole entry and the counts would stop being watched. It closes on any answer. It files nothing on three: `[1]` (hold), `[4]` (measure first) and `withdrawn`. The cycle's caution then rests on the owner's own choice to leave review as it is, and candidate [7] returns only through the first entry's conditions, the owner's word among them. On every other answer it releases the research, an answer in words included, since the owner has answered in words before (Q-286, Q-332) and such an answer may well restore the policy in part. One case it does not catch: the owner answering Q-377 `[1]` and settling review strength through line B4 of Q-376 instead.
- **The owner's word must be about asks in general.** A remark that one entry was too long is not the sentence condition 1 waits for; a firing on it would repeat Q-355's misfire, a rerun on almost the same numbers.
- **Neither Interim prescribes a brief policy.** An earlier draft's Interim told the cycle to keep writing review for "hooks, host scripts or enforcement files". That would have turned a caution into a standing rule with an undefined class, which the brief puts out of scope.

## 9. Other choices (one line each)

- **Review record:** kept in this doc, not in a `docs/reviews/` file, because the brief makes this doc the whole output.
- **No plan, checkpoint or test-strategy doc:** research only, with nothing to implement or test.
- **Which windows to show:** all five in section 3.1, since the brief's window and the earlier one share a day and neither alone answers "did the load grow".
- **Kinds (section 4):** sorted by hand with every entry listed, since no command can sort them.
- **No owner question:** see section 7. A line for the cycle's final message carries the facts the owner may want to speak to.
- **Decision 040's trigger wording ("per cycle"):** left alone, as in the earlier research; the watch carries the working measure.

## Files read

Last verified: 2026-11-25

docs/working/briefs/2026-11-25-rerun-040-asks-research.md
docs/working/research-2026-11-20-reopen-040-asks-per-day.md
docs/decisions/040-questions-doc-owner-only.md
docs/working/watching.md
docs/working/questions.md
docs/working/questions-archive.md
docs/working/cycles/cycle-2026-11-20.md
docs/working/cycles/cycle-2026-11-21.md
docs/working/cycles/cycle-2026-11-23.md
docs/working/cycles/cycle-2026-11-24.md
docs/working/cycles/cycle-2026-11-25.md
docs/working/weekly/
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
hooks/live-verify-gate.sh
scripts/questions.sh
scripts/lib/dev-cycle-read.sh
skills/dev-cycle/SKILL.md
workflows/research-plan-implement.md
workflows/divergent-design.md
workflows/pr-prep.md
workflows/review-fix-loop.md

Of the cycle records, 11-20 and 11-25 were searched (for the watch, the brief-writing lines and decision 040) and not read whole; they are 2,085 and 895 lines. Also read, untracked in the main checkout and so not in this branch: the owner's `docs/human-author/answers-11-24-26.txt` (four bare answer lines) and `answers-11-20-26-2.txt`.

## Review

The review-fix loop, kept here because this doc is the whole output. How it was reviewed, plainly: not by the code-review skill. Each pass was fresh reviewer agents briefed by hand, which is the lighter practice Q-377 describes.

**Pass 1 (iteration 1 of 3), on the first draft (9d2413e5).** Two reviewers in parallel: one fact-check of every number, ID and quote against the repo, and one critic of the reasoning, the acceptance criteria and the watch text.

- *The fact-check* reproduced every count, ratio, time and ID in sections 3 and 4 and the watch's example numbers. It found one contradiction and several unsupported statements, all fixed:
  - Q-376 was called a finding in the summary and a batch in section 4, and Q-379 came from a test-writing loop, not a research loop;
  - Q-375 does not itself state that an approval pins one tip;
  - Q-359's brief was review from the start, so taking the failure-pattern library off the floor would not alone have removed it;
  - Q-343 adds a test case, so it is not text-only, and Q-370 is;
  - Q-343 gives no reviewer count;
  - seven gate entries, not five, are gate code by path only;
  - Q-354's change since approval included a resolved conflict;
  - the owner answered 28 of the busy day's 29 judgment asks that day, not all 32 asks.
- *The critic* agreed with "no rule or code change, no owner question" (85 to 90%) and found three things that had to change before the cycle acts, all fixed:
  - the draft judged self-merge for guides and self-merge for hooks by opposite readings of the same policy sentence. Section 7 now says what is and is not decided, and what it says of the cycle's practice;
  - the draft's watch made Q-377's answer one condition of the main watch. Meeting it would have closed the other conditions. It is now its own entry;
  - "read when a weekly digest is written" named no step at which a watch is read. The text now ties the reading to a file and a commit.
- Also fixed from the critic: the headline rate (weekend mix and throughput); the "findings grew" claim (two baselines); the summary's account of the firing (the cycle's narrower reading); more readings in section 3.6; candidate [13] weighed with [7]; the owner's Q-341 and Q-312 answers in the motive; one meaning for each date range; plain-words glosses.
- *Answered, not adopted:* the critic proposed a watch condition on the count of real-choice entries with the bar at the earlier week's own count (over 12). A bar set at its own baseline is what misfired in Q-355, so the condition added instead compares real choices with merge entries inside one week.

**Pass 2 (iteration 2 of 3), on the second draft (b70b836d).** Two fresh reviewers again: a fact-check of every new or changed claim, and a critic who tried to build cases where two careful agents would read the watch texts differently.

- *The fact-check* confirmed the new figures and found two errors and three misleading statements, all fixed:
  - the cycle's record does give a reason for Q-343's review brief, and the reason is mistaken (the hook is not gate code), so two entries, not three, have no recorded reason;
  - four of the five board entries, not three, are for the units Q-377 names;
  - the live-verify hook gates only `devcontainer-config/`, so Q-379's gap bears on Q-370 alone, not on the hook and host-script entries;
  - read as written, the first watch would have counted the four digests already on main and fired on old data;
  - candidate [11]'s count used the wrong class.
- *The critic* found the watch texts could not be filed as written. Fixed by making them simpler, not longer:
  - the first reading is now defined (only digests dated after 2026-11-20, oldest first, a failed command retried);
  - the rule that added the previous week to a week with under 20 landings is gone, and so is the second half of the blocking condition, which read two files' histories; section 8 says what each removal costs;
  - the second entry no longer files a new watch when the answer puts the choice off; it closes on any answer and releases research only on `[2]` or `[3]`;
  - neither Interim prescribes a brief policy any more;
  - the summary sections now say the same as the body on Q-377 and Q-379, on the two baselines for kinds, on how much the survivors would remove, and on the one note that changes how often an entry is filed.

**Pass 3 (iteration 3 of 3, the loop's cap), on the third draft (c5f40272).** Two fresh reviewers once more: a fact-check of what pass 2 changed, and a reader who attacked the watch texts and checked that the sections agree.

- *The fact-check* reproduced every new number and ID, and ran the first watch text on the four digests on main. One misquote and three misleading statements, all fixed:
  - Q-355's blocking condition was misquoted in section 8;
  - four passages said candidate [7] is weighed again "when Q-377 is answered", while the watch text released that weighing on two answers only;
  - Q-379's gap was said to bear on Q-370, but Q-370's change was comment-only, which the hook passes by design, so the gap bore on no entry in the window;
  - one of the first watch's three "cannot tell" tests would have dropped a week for good whenever a digest is committed on the evening of its window's last day, which happened once in four. That test is now a retry, and the landings are counted from main at the reading.
- *The reader* found no fault in the decision and four gaps, all fixed:
  - the second watch treated an answer in words as "hold". It now files nothing only on `[1]`, `[4]` or a withdrawal, and every summary says the same;
  - "from now on always written self-merge" promised the owner a practice nothing records. The notes and the final-message line now say what binds and what does not;
  - the owner's-word condition was open on a remark about one entry, on how an answer line is dated, and on which window a rerun then uses.
- *Answered, not adopted* (the shared override log, `docs/reviews/override-log.md`, is not this branch's to write, so they are recorded here):
  - a line in the second watch for the case where the owner answers Q-377 `[1]` and settles review strength through line B4 of Q-376. It depends on the order of two answers and on reading a free-form line; section 8 names the gap instead;
  - carrying the two practice habits in the first watch's text. A watch that prescribes brief policy is what pass 2 removed;
  - rewording the `Failure-pattern grep:` line, which the merge gate reads in that exact form.
- **What no reviewer has read:** the pass 3 fixes themselves. This was the third and last pass the loop allows. The fixes are wording, one changed rule (the retry in place of the third "cannot tell" test, with landings counted at the reading's tip) and one inverted rule (which answers to Q-377 file nothing). I checked each new factual claim against the repo with `git` and `rg`: the hook's comment-only rule and Q-370's diff; the 2026-10-30 digest's commit date; the cycle record's lines on Q-343 and Q-352; Q-369's brief. The loop's light check of a fix commit's prose (`scripts/lite-review.py`) was not run, since the brief allows no command beyond `git`, `rg`, reads and the counter.

## For the dev cycle

**Apply: no rule or code change, no brief, no owner question.** In short: after the one busy day (2026-11-20, 32 asks) the owner's load fell with throughput, to 15 asks and 13 landings in five days. Watch Q-355 fired on a count that is mostly that busy day. The options that would thin a busy day are the two the owner declined on 2026-11-20. The two that survive from the earlier research would remove at most one ask in the days after (six if the board's library were moved too), and the stronger of them is weighed again when the owner answers Q-377, unless that answer holds the question (`[1]`) or puts it off (`[4]`).

One thing the brief did not allow, for the cycle's record: besides `git`, `rg`, reads and the counter, this loop used `awk`, `cut` and a shell loop to arrange output. No file but this doc and the brief's status line changed.

**File two entries in `docs/working/watching.md` in place of Q-355,** each with the next free ID and the filing date. Section 8 gives the reasons for their shape.

The first:

```
### Q-NNN · asks-load-after-rerun
**Needs:** trigger · **Opened:** YYYY-MM-DD · **Status:** OPEN

Reopen the question of how many asks reach the owner if one of the four conditions below is met. It was answered "no change" twice: `docs/working/research-2026-11-20-reopen-040-asks-per-day.md`, then `docs/working/research-2026-11-25-rerun-040-asks-research.md` (below, "the second doc").

- **Read:** the second doc, section 3 (each number and its command) and section 7 (the decision).
- **When condition 1 is read:** at every step 3 (watched questions) that runs.
- **When conditions 2 to 4 are read:** at the first step 3 that runs and finds, on main, a weekly digest file `docs/working/weekly/DATE.md` with DATE later than 2026-11-20 that no dated line in this entry names. The files dated 2026-11-20 and earlier are never read. With more than one such file, each is read in that step, oldest DATE first. Each reading adds one dated line to this entry, met or not: the file, C, T, D1, D2, M, L, R, B and the entry IDs counted in B. If a command below fails, no line is added, the cycle record says why, and the reading is tried again at the next step 3 that runs.
- **C, T, D1 and D2:** C is the commit that added the digest file: `git log --first-parent --diff-filter=A --format=%H -1 main -- docs/working/weekly/DATE.md`. T is `git rev-parse main` at the reading. D1 and D2 are the two dates in the parentheses `(D1 to D2)` of the digest file's first line. In two cases the dated line says `cannot tell` and nothing is counted for that digest, then or later: that line holds no such pair; D2 is fewer than 6 days after D1. The cycle record says so in one clause, so a dropped week is visible. A longer window is counted whole, against the same bars. If T's author date (`git show -s --format=%as T`) is not later than D2, the window is not over: no line is added, and the reading is tried again at the next step 3 that runs.
- **Condition 1, the owner's word:** a sentence the owner wrote on or after this entry's Opened date says the asks, the merge entries or reading them are too many, too long or a burden. It counts only when quoted in the closing line with its file and line, from one of: an answer line, or the owner's note under it, in `docs/working/questions.md` or `docs/working/questions-archive.md` on main; a file under `docs/human-author/` in the main checkout, tracked or not, whose name holds a date on or after the Opened date (names there carry month, day and year, as in `answers-11-24-26.txt`); a cycle record under `docs/working/cycles/` that quotes the owner. A sentence in a questions file is dated by the author date of the commit that added its line to main. An option number alone is not such a sentence. Nor is a remark about one named entry (its length, its wording) that does not also speak of asks or merge entries in general.
- **Condition 2, merge entries per landing:** L is 20 or more and M divided by L is over 0.75. M is the number in the `merge` row, `Opened` column, of `scripts/questions.sh counts --since D1 --until D2`, run in the reading's checkout. L is the number of lines of `git log --first-parent --format='%as %s' T` whose first field is a date from D1 to D2, both included, as git prints it, and whose subject ends with `(build-loop approved merge)` or `(build-loop self-merge)`. A branch asked twice counts twice in M, and an entry still open counts in M. A merge made by hand under another subject is not in L. With L under 20 the condition is not met. By these commands the four digest windows from 2026-10-23 to 2026-11-19 give 14 for 16, 15 for 16, 8 for 24 and 20 for 32.
- **Condition 3, blocking entries left open:** B is 2 or more. B counts the entries of `docs/working/questions.md` at C (`git show C:docs/working/questions.md`; an entry runs from its `### Q-NNN ·` heading to the next `### ` heading) that have both of these. First, a `**Needs:**` line that holds `you: judgment`, `**Status:** OPEN` and an `**Opened:**` date on or before the date five days before D2. Second, at least one line starting `- **Blocks:**` whose text after that label, lower-cased, starts with neither `nothing` nor `none`. An answer the owner gave that is not on main at C leaves the entry open, and it counts. So far: B is 0 at each of the four digests.
- **Condition 4, choices outnumber merges:** R is 8 or more and R is over M. R is the number in the `real choice` row, `Opened` column, of the same `counts` run that gave M. So far: 3 against 14, 2 against 15, 6 against 8, 12 against 20.
- **When it fires:** file one agent work item on the roadmap: rerun the second doc's sections 3, 4 and 6, with the same commands, on the window of the digest whose reading met the condition. For condition 1 the window is that of the latest weekly digest on main together with the days after it up to the sentence's date, and the item quotes the owner's sentence. The item carries this entry's Interim until the rerun lands.
- **Interim:** while this watch is open, its four conditions stand in for decision 040's revisit trigger "`you:` asks exceed ~5 per cycle for 3 cycles" (decision 040: the questions doc holds only what waits on the owner). The cycle's pass over revisit triggers (its step 2) records that trigger as answered by the two research docs and this watch, even on days with more than five asks, and does not reopen the decision on it. Watch Q-262 (merge entries per weekly digest) is separate and stays as it is.
```

The second:

```
### Q-NNN · self-merge-briefs-after-review-answer
**Needs:** deferred · **Opened:** YYYY-MM-DD · **Status:** OPEN

Weigh again whether the cycle writes self-merge briefs for hooks, host scripts and enforcement files, unless the owner's answer to Q-377 (the entry on build loops reviewing below the recorded policy) holds that question or puts it off. That is candidate [7] of `docs/working/research-2026-11-25-rerun-040-asks-research.md`, alone and with its candidate [13] (moving the cross-project board's library out of `scripts/lib/`).

- **Read:** that doc, sections 5 to 7.
- **When it is read:** at every step 3 (watched questions) that runs.
- **Met when:** `docs/working/questions-archive.md` on main holds a line starting `### Q-377 ·`. The closing line quotes, whole, the first line under that heading that starts `Q-377:`.
- **When met:** if the quoted line goes on, after `Q-377:` and one space, with `[1]`, `[4]` or `withdrawn`, file nothing: the owner has then chosen to hold or put off the question of how much review a loop owes, so candidate [7] stays not chosen, and the iteration's final message says so in one line. On any other quoted line (`[2]`, `[3]`, or words with no option number at that place) file one agent work item on the roadmap, research only: weigh candidate [7], alone and with [13], in the light of the quoted answer, and of Q-379 (the entry on the live-verify hook not seeing loop commits) if that is answered too, on the latest weekly digest's window.
- **Interim:** no rule changes. Where the cycle writes `Policy: review` for a brief the self-merge floor would let self-merge, that is its own caution, not a rule, and it writes its reason in the brief.
```

**Three notes for the cycle's own practice.** None changes a rule or a policy file, and nothing here binds a later iteration: a note lasts only as long as iterations keep it (section 7 names the durable form, which is not proposed). The first, where kept, is about one merge entry a week fewer.

- **Guide-only briefs are self-merge, wherever step 8's sentence on brief policy allows.** A two-sentence guide fix was briefed as review on 2026-11-23 (Q-369); a seven-guide change was briefed as self-merge on 2026-11-25. The second matches the record: the owner's policy file lists self-merged `guides/` among the costs accepted, and nothing in a guide runs or enforces.
- **Say why, when a floor-allowed brief is made review.** One sentence in the brief's Motive section that holds the words `review by choice:` and the reason, for example "review by choice: host code". Then `rg -l 'review by choice:' docs/working/briefs` counts the class at the next rerun. Of this window's five such entries, two had a stated reason (Q-352, Q-370), one rested on a mistaken belief (Q-343, expected "as gate code"), one on a habit of treating guide changes as review units (Q-369), and one had none on record (Q-356).
- **When the owner answers Q-376, line B2** (may an approval carry to a new tip): the window's count for it is 1 or 2 of 32 merge entries. Q-361's change was byte-identical. Q-354's had one merge conflict resolved by keeping both sides. Q-375 carried a fix and would still be asked.

**For the final message, in place of a question:** the rerun that the closed watch Q-355 asked for found no change again. Four merge entries in the six days were for paths the owner's policy lets self-merge: two hook changes, a change to two host scripts and a comment in an egress list (Q-343, Q-356, Q-352, Q-370). The cycle had briefed them as review: one as host code, one as an enforcement file, one on a mistaken belief that the hook was gate code, one with no recorded reason. Q-352 would have come anyway, over a misnamed review record. The cycle may go on choosing review for such paths, writing its reason in the brief, and that choice is weighed again when Q-377 is answered, unless the answer is `[1]` (hold) or `[4]` (measure first), in which case it stays as it is. A change to guides alone may now land as a self-merge, as one did on 2026-11-25, and then shows in the weekly digest's list of self-merges and not as a merge entry; the owner's policy file allows it, and nothing but the skill's own sentence binds later iterations to it. What was new this week is not the number of asks but one day's mix: on 2026-11-25 three of five new judgment entries were not merges, and they are long reads.
