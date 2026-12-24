# Research: add the `Open points` line to merge entries

- **Goal**: Put the `**Open points:**` line, drafted in `docs/working/research-2026-12-22-single-live-option-entries.md` ("the design doc"), into the dev-cycle skill, pin it with a test, and correct one stale row of the build-loop plan.
- **Problem framing**: A merge entry does not say what in it is still open or which option acts on it. Considered and discarded: "too many merge entries are filed" (watch Q-499 follows that; this unit removes no ask).
- **Project state**: this branch delivers the skill text, its test, the owner profile and the plan row · follow-up of the design pass merged at ab6ef295 · not blocked (cite: ab6ef295)
- **Task status**: complete

## What exists

- Step 7 of `skills/dev-cycle/SKILL.md` writes merge entries. It fixes the heading, the options and the `How it was reviewed` line. Step 10 holds the final message and the send-back line. [observed]
- Nothing that runs reads the new line: `--approved` reads the heading and the answer, `--check-answer` the answer. The new test case runs `--check-answer` on entries that hold the line. [observed]
- `test/scripts/build-loop-orchestrator.bats` pins skill phrases; two of them change here. [observed]
- Since the draft was written, the Q-487 merge (6977b1a4) changed the skill. It touched none of the sentences this unit edits, and the draft's anchors are all still there. [observed]

## Invariants

- One heading per merge entry, [1] meaning merge at the named tip; the line changes no verdict (constraint H4: a model's judgment detects, never enforces).
- Every rule of the draft holds, or its loss is named below.
- No change to `scripts/build-loop.sh`, `scripts/questions.sh`, `scripts/lib/` or the global instructions.

## Prior art

The `How it was reviewed` paragraph and its test case: one required line per entry, a paragraph in step 7, phrases pinned in the bats file. The `watching.md` grep in the same case is the model for running a command taken from the skill's own text.

## Plan

1. Skill text: the paragraph and the draft's four clauses. 2. The test case, and the two pins. 3. `docs/audiences/owner.md`. 4. The plan's F21 row and the pointer. 5. Checks, then the review-fix loop. Order: `1 → 2 → 5`, with 3 and 4 at any time. About 55 skill lines and 65 test lines. The plan is here and not in its own file because the brief already lists the steps.

What could go wrong: the line reads as clearance (the "none" form says "that the record shows", and a failed read says "not checked"); the command misses commits (run on real tips below, and in the test); the text drifts from its test (the test takes the command from the skill).

## Design choices

Seeded with `docs/constraints.md` and the brief. H1 to H4 rule out nothing below: no kept option adds a gate or a script.

**1. How the cycle finds commits no review pass read.** The draft used four commands and an ancestor check for each side branch.

| Option | Finds what the draft's finds | Cost in the skill | Kept? |
|---|---|---|---|
| a. The draft's commands | yes | about 9 lines | no |
| b. One `log --full-history --sparse --remerge-diff -p --shortstat ... --not refs/heads/main` | yes, a side branch's commits included when they change a path the command reads | about 5 lines | **yes** |
| c. `git diff STAMP TIP` | no: it also counts what a merge of main brought in (78 files outside `docs/` on Q-480) | 1 line | no |
| d. A script or a gate line that prints them | yes | none | no: the brief rules out script changes |

Path A: b is shorter and never worse on the evidence below.

**2. How to keep the text short** (S2 limits always-loaded context; a skill read every cycle is close to that).

| Option | Every rule holds | Size | Kept? |
|---|---|---|---|
| a. The draft word for word | yes | 46 lines, 3,925 bytes | no |
| b. The draft's rules, reworded, with choice 1's command | yes | 42 lines, 3,565 bytes before review, 47 and 4,173 after | **yes** |
| c. b without the points few entries had | no | about 3 lines less | no |
| d. A reference file read only when an entry is filed | yes | one pointer line | no: the brief puts the paragraph in step 7 |

Path A: b. For c, I looked for a point no entry needs. Each of the seven has a case among the design doc's 26 entries: the rarest are "removes" (Q-462), "not undone by a revert" (Q-467) and "other" (Q-452). Settled points have Q-486. So no point was dropped. d would load less, and is the one to try if the skill has to shrink.

One-line choices: the specimens of the three forms live in the test, not the skill, to keep the skill short. `--full-history` stays although removing it changed no output on git 2.39.5: the git manual says the default mode may prune side branches, and I found no documented promise that it does not here.

## Departures from the draft

- **The commands.** One command replaces four and the `merge-base --is-ancestor` check on side branches. `--not refs/heads/main` leaves out what main brought in, so a side branch's own commits are listed by hash instead of being found through a parent. A side branch that changed only `docs/reviews/` or `docs/working/` no longer counts, as the branch's own commits there never did. The draft's `--sparse` stays. An earlier version of this unit cut it as redundant; review pass 2 showed that without it git skips a merge that kept the branch's own side, once main has moved past the merged commit.
- **`git -C WT` and the signature pin** are written in the command, not described after it.
- **The document rule** says to run the command with that path alone. The draft said "run them for that file too".
- **"A `none` rubric line leaves no STAMP: ... the other is the point above"** is cut. The first point already names the `none` that counts paths outside `docs/`.
- **A branch named `master`** is allowed for in a parenthesis; the draft wrote DEFAULT-BRANCH.
- **Changed after review pass 1**, each to keep the "none" form honest or to agree with a rule already in the skill:
  - The loop's research doc is a source beside the marker. Loops write their departures there, and the loop prompt asks for a marker body only for a question. The draft's words for an empty marker ("the loop named no departure or limit") are cut for the same reason: they would often be false.
  - A rubric row counts unless its Status is a plain `Fixed` or `Resolved`. The draft listed five words, but the gate also closes a row whose Status says `Open` or `Stands` when its author note qualifies.
  - The command's output goes to a file and only hashes, file headers and counts are read: patches ran to 98,678 bytes on one tip, and a shortened read would lose commits without an error.
  - The settled form takes any owner answer the Rules name, a decision record included, and covers a removal the owner asked for. The draft's "never one the marker or the branch reports as settled" is left to that Rule.
  - A commit is named once with every point it meets, so "not reviewed" is not lost under another point.
  - Step 10 gives the loop the entry's ID for every [3], as step 7 already says, and the [3] row asks for a note when no point names [3].
  - The line is in the cycle's own words, since the Rules ban quoted text at column 0.
- **After the merge of main at ecc696df**: a fix brief for a failed health check is now written in step 10, and its review reason goes on the record's `10.` line, not the `8.` line. The reasons name both.
- **Changed after review pass 3**, no review pass having read these edits:
  - The two sources go to a file and are read to their end, and a file not read to its end is "not checked". 25 of 98 recent research docs are over 30,000 bytes, which the Bash tool cuts to a short preview with exit 0.
  - `--submodule=short`, since a user's `diff.submodule=log` prints a submodule change without its `diff --git` line.
  - The filter lets git's `diff: warning` through and the line then says "not checked": git compares no merge of three or more parents, and says so on stdout.
  - A failed check's fix brief has its reason on the next record's `0.` line when the land of its `10.` line was refused.
- **Known limits.** A commit after the stamp that edits only `docs/working/` or `docs/reviews/`, another brief included, is not listed (the loop prompt forbids editing another brief). A `Commit:` stamp that is valid but wrong goes unseen. A green rubric row that names a limit is not a point, as in the design, which left green rows out to keep the line short. A `fact-check-runs` line with no count is not a point either; `How it was reviewed` shows it.
- **Smaller changes**: a git call that warned is "not checked" too; at the last dispatch [4] is named beside [3]; the cycle record is the one that wrote the brief; the docs-only words add that no review was required.
- **Wording only**: "a commit named under one point is not named again" is now "a commit is named once"; "In this line, never state ..." is now "This line never says ...".
- The clause on enforcement files now says that being one "alone does not put a path there", since "is not one" was unclear. The step 10 clause changed as said above. The other two are as drafted.

## Checks

**The command on real tips.** STAMP is the rubric's `Commit:` line. For a tip already merged, `MERGE^1` stands in for `refs/heads/main`, which holds the tip by then.

| Tip | STAMP | Printed |
|---|---|---|
| 8386920a (Q-488) | 258c310c | 6cfd5a3d, 27 insertions and 15 deletions: the design doc's 42 lines |
| b6bbb898 (Q-487) | fe2dd03c | 8e60e6c2, 9 and 2 |
| 6f47bd1b (Q-501, not merged when first run) | 27c2635a | 4365118b, 19 and 14 |
| f1ff9b7e (Q-500, not merged when first run) | d1551d1f | b74eb930, 7 and 5 |
| e3316992 (Q-491) | 0fc972f7 | nothing: only records follow the stamp |
| ab6ef295^2 (the design doc's branch) | aeeb02ee | nothing; for its research doc alone, 64d62b3d, 49 and 39 |
| d6395450 (kept its own side of a conflict) | its first parent, with `dfc78e9ab^1` as main | itself, one file (nothing without `--sparse`) |

All seven rows were run again with the command and filter the skill now has, with the same result.

**Against the draft's commands.** Of the 80 newest build-loop merges, 68 have a rubric with a usable stamp. On all 68 (main at 782b3b75), the draft's commit and merge commands and the new one named the same commits; 30 had at least one. So none of them holds an unread side branch, and that case rests on a scratch repo and the new test.

**The test fails on the old text.** With the skill of 782b3b75, the new case fails at "no single Open points paragraph", and the two updated cases fail at their changed phrase. With `--sparse`, `--remerge-diff`, `--submodule=short` or `--not refs/heads/main` taken out of the command, the new case fails on the hashes; with `diff: warning` taken out of the filter, it fails on the warning.

**Size.** Against main at ecc696df, `skills/dev-cycle/SKILL.md` gains 49 lines and 4,395 bytes (54 lines added, 5 removed; 129,448 to 133,843 bytes). The paragraph is 47 lines and 4,173 bytes of that, against the draft's 46 and 3,925: the rewording saved about 360 bytes, and the three passes' fixes added about 610.

## Where the review stands

Pass 1 of at most 3 finished, and its fixes are in. Pass 2 (full branch at 7c56d451) did not finish: two of its three fact-check runs reported, the third hung and was stopped at the 30-minute limit, and no critic ran. Its red finding, the missing `--sparse`, is fixed and tested. It counts as a pass. The second dispatch merged main in and ran pass 3, the confirming one, in full at 57528709: no red finding, one amber on the skill text (a long source file cut short when read), and small faults in this doc. All are fixed, and no review pass has read those last fixes, since three passes is the cap; the new test case covers the git parts. The rubric (`docs/reviews/code-review-rubric-2026-12-22-merge-entry-open-points.md`) has each row. No self-eval was run: one paragraph changes none of its five scores.

## Gotchas

- Failure-pattern grep: FP-184, FP-212, FP-213
  - Command: `grep -inE 'merge-entr|read-as-nothing|review-by-choice' docs/failure-patterns.md`.
  - FP-184: a missing file was read as "nothing open". So a failed read here says "not checked".
  - FP-212: the by-choice entries behind the motive. FP-213 is about moving briefs and does not bear on this.
- `--not refs/heads/main` prints nothing for a tip that main already holds. The cycle runs it before the merge; a later re-check needs `MERGE^1` in its place.
- zsh does not split an unquoted `$x`, so a probe loop over "TIP STAMP BASE" strings printed wrong answers until it ran under bash.

## For the dev cycle

1. **File this watch in `docs/working/watching.md` when this unit merges** (it carries the design doc's falsifier; without it nothing reads the falsifier). Q-NNN is the next free ID.

```
### Q-NNN · open-points-line-falsifier
**Needs:** trigger · **Opened:** YYYY-MM-DD · **Status:** OPEN

Does the `**Open points:**` line on merge entries tell the owner the truth, and is it of any use?

- **Read:** `docs/working/research-2026-12-22-single-live-option-entries.md`, "Falsifier"; the paragraph "Open points" in step 7 of `skills/dev-cycle/SKILL.md`.
- **Condition:** the first weekly digest (`docs/working/weekly/`) by which 10 or more merge entries carrying the line have been answered. The line appears only after the image release that holds this unit.
- **Wrong:** an entry whose line said "none that the record shows" was answered with something other than [1]; or, for such an entry, the paragraph's git command (with `MERGE^1` in place of `refs/heads/main`, MERGE being its merge commit) lists a commit with a `diff --git` line; or its rubric holds a red or amber row closed without a fix that changes how the merged result behaves. One case: the test for open points needs a new point. Two: remove the "none" form and keep only named points.
- **Ignored or useless:** the owner says again that they cannot see what an entry asks, or 8 of the first 10 lines say the same thing. Then remove the line, by one revert.
- **Not evidence:** an all-[1] record. 149 of 153 answers were [1] at 782b3b75, before the line existed.
- **Interim:** the line stands as merged; no script reads it.
```

2. The line takes effect at the next image release, since the cycle runs the image's copy of the skill.
3. The plan's F21 row and the pointer in the November walkthrough doc are done, so that roadmap item can drop both.
4. A roadmap Idea, from the tech-debt critic of pass 3: have the gate print the commits made after a rubric's `Commit:` line, as one more advisory `rubric` line (`rubric_lines` in `scripts/lib/rubric-check.sh`). The long git command could then leave the skill. Take it when that file is next opened, or when the command shows another defect.

## Files read

Last verified: 2026-12-22
skills/dev-cycle/SKILL.md
docs/working/research-2026-12-22-single-live-option-entries.md
docs/reviews/code-review-rubric-2026-12-22-single-live-option-entries.md
docs/working/research-2026-12-22-threat-model-checks-refresh.md
docs/working/research-2026-11-20-threat-model-walkthrough-prep.md
docs/working/plan-build-loop-handoff.md
docs/working/watching.md
docs/audiences/owner.md
docs/constraints.md
docs/failure-patterns.md
scripts/lib/rubric-check.sh
test/scripts/build-loop-orchestrator.bats
test/lib/build-loop-fixtures.bash
