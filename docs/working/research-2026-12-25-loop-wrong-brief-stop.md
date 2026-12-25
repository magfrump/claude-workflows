# Research: a build loop can say that its brief is wrong

- **Goal**: A build loop that finds its brief rests on something false can stop and say so, and the dev cycle checks the claim and fixes or drops the brief itself, asking the owner only when the brief carries out a decision of theirs that the evidence puts in doubt.
- **Problem framing**: A loop has no sanctioned way to report a wrong brief, and every stop it can make goes to the owner. Considered and discarded: "briefs are written badly" (step 8 of the dev-cycle skill would then be the thing to change; but the writer often cannot know what only the build finds out, so a way back is needed however good step 8 is).
- **Project state**: Adds one stop condition to the loop prompt and its handling to the dev-cycle skill · standalone; a sibling brief does the same for subagent briefs · not blocked (cite: docs/working/briefs/2026-12-25-loop-wrong-brief-stop.md)
- **Task status**: complete (built and reviewed; the marker at the branch tip says how it ended)

Tags: [observed] was read or run here; [inferred] follows from it.

## What exists

- `loop_prompt` in `scripts/build-loop.sh` prints the loop's prompt. Its `handoff: stopped: REASON` line lists four stop conditions: a dependency, a symlink on a self-merge brief, a forbidden edit, a `--check` refusal the loop cannot fix. Three other lines add a missing workflow file, an unresolvable merge conflict and a subagent that never finishes. None is a wrong brief. [observed]
- `marker_kind` accepts any REASON of 1 to 120 printable ASCII characters, and `--status` prints it last on the brief's line. A fixed opening needs no change to the reader. [observed]
- Step 7 of `skills/dev-cycle/SKILL.md` files every `stopped` marker as a `you: judgment` entry with [1] re-dispatch and [2] drop. [observed]
- Step 7 already has a way to send a branch back without an owner entry, the auto send-back: the item `auto@TIP12=redispatch` on the brief's `Applied:` line. Any brief with that item for its tip goes to step 10; its tip is judged once, then re-dispatched up to the cap. Today only a merge conflict or a failure-pattern gap earns one. [observed]
- Step 7 reads any body on a `ready` marker as a tentative pick's question. A criterion named there as wrong would be misread as a pick. [observed]
- Step 10 adds one last line to a send-back's prompt, saying why it came back. [observed]
- The other places that describe the stop conditions: D3 and D4 of `docs/working/plan-build-loop-handoff.md`, the design the skill cites. Its list of the prompt's contents names one more, the merge conflict, which this change leaves true. The header of `scripts/build-loop.sh` lists none, but its `--marker` text says a ready marker's body is a tentative pick's question. `guides/`, `workflows/` and `docs/dev-cycle.md` list none (searched for "stop condition", "handoff: stopped" and "stopped"). [observed]

## Invariants

- A stop never merges. Step 7 of the skill holds this: only its `ready` bullets, and an approved merge entry they filed, call `--merge`. The gate itself does not: `--check` and `--merge` accept any tip ahead of main, and never read which marker it is. [observed: the uses of `STATUS[loop]`] What the gate checks is out of this brief's scope, so the skill's new text says it for this stop.
- The brief a loop follows is the default branch's copy, so a loop cannot change its own brief: the N rules deny any change to it but Status open to done. [observed]
- `Dispatched:` caps a brief at 4 (`DISPATCH_CAP`). [observed]
- Branch `feat/slim-global-instructions` edits lines of the skill's Rules ("Attention is the budget", "One decision per entry") and of step 1b. Not touched here. [observed]
- An owner-facing ask has the "One decision per entry" form. Kept: the one remaining ask uses the existing `stopped` entry.

## Prior art

The auto send-back (brief 2026-11-19-auto-send-back) is the same shape: a loop result the cycle settles without the owner. This change reuses its item, its once-per-tip rule and its step 10 line.

## Gotchas

- Failure-pattern grep: FP-212, FP-213
- Failure-pattern skip: the fix commits correct this branch's own unreleased text after review; no released behaviour failed
  - FP-212: the cycle marked briefs "review by choice" for reasons the owner could not act on. Same family: do not send the owner what they cannot decide.
  - FP-213: a `git mv` of a brief staged before main was merged into the cycle's worktree made that merge refuse. A drop here uses step 6's close, which already carries the re-stage rule.
- A bare [1] on a `stopped` entry reaches the loop as nothing today: step 10 names only answers with a note, or merge entries' [3] and [4]. A loop sent back by the owner's [1] would find the same false fact and stop again. So step 10 must name that ID.
- `Applied:` is on the brief, and the brief lands in step 9, before step 10 dispatches. So the rewrite and the send-back land together, and the loop reads the rewritten brief. [observed in the probe]

## What the gate allows today (probe)

A throwaway repository, `scripts/build-loop.sh` from this branch's base, a brief dispatched once, a branch with one commit and a `brief looks wrong:` marker. [observed, each line]

| Edit on the chore branch | `--cycle-diff` | Afterwards |
|---|---|---|
| Goal and motive rewritten in place, `Applied: auto@TIP12=redispatch` added | ok | `--prompt --steal` takes the ended loop's lock at once and prints `dispatched 2`; the loop reads the new goal; `--check` of its finished tip: ok, the brief's Status line merging with the rewrite |
| The same, on a branch whose brief already read `Status: done` | ok | `--check`: ok |
| `Status: dropped`, moved to `closed/` | ok | `--status`: dropped; its worktree is on hold, as for any dropped brief today |
| The drop and a new brief with a new branch | ok | the new brief reads `absent`, count 0 |
| A new brief naming the old branch, once the old brief is closed | (not run) | `--status` reads the old tip and marker under the new brief, with a count of 0 |

Of a brief's text, `cycle_rules` judges only the `Asked:` line; `Status:`, `Applied:`, `Dispatched:` and the text are free. **No new gate mode is needed.**

## Design decision: how the cycle rewrites or drops a wrong brief

Prior pruning grep: no matches found for "send-back", "re-dispatch", "dispatch cap", "brief". Adjacent decision: log row 72 (the build-loop handoff), whose cap and markers are kept.

### Diverge

0. Status quo: file a `stopped` entry for the owner.
1. Rewrite in place, same branch, `auto@TIP12=redispatch`; the count runs on.
2. Always drop the brief and write a new one: new name, new branch, count 0.
3. Drop, and write a new brief that names the old branch.
4. Rewrite in place and reset the branch to main.
5. Rewrite in place and set `Dispatched:` back to 0.
6. Leave the brief; append a `Correction:` paragraph and send it back.
7. Send the correction in step 10's last prompt line only; the brief stays wrong.
8. Always drop; the work returns to the roadmap's Ideas.
9. The loop writes the corrected brief on its branch; the gate gets a mode that lands it.
10. A new gate mode, `--rewrite BRIEF`, that checks the shape of the edit.
11. A second agent judges the claim before the cycle acts.
12. Rewrite in place while the motive still asks for work and a dispatch is left; else drop, other work becoming its own roadmap item (1 and 8 joined).

Health check: 1, 4, 5, 6 and 12 cluster on "edit in place"; 2, 3, 8 (new or no brief), 9, 10 (gate) and 11 (who judges) cover the other dimensions.

### Diagnose

| ID | Constraint | Kind | success |
|---|---|---|---|
| C1 | Repo H1 and the gate's rules: a loop never writes its own brief's text | hard | `--check` still denies a branch that changes its brief beyond the Status line |
| C2 | Every edit passes `--cycle-diff` as it is today | hard | the probe prints `ok` for the edit |
| C3 | No history rewrite, no branch deletion without the owner | hard | no `reset`, `update-ref` or `branch -D` in the step |
| C4 | The number of loop runs on one piece of work stays bounded | hard | the brief's `Dispatched:` line never goes down |
| C5 | Repo H3: testable in the sandbox | hard | a bats case runs the edit through `--cycle-diff` |
| C6 | The brief on main is true once the cycle is done | hard | the rewritten or closed brief no longer states the false fact as its reason |
| C7 | Repo S10 and the brief: no new owner stop | soft | |
| C8 | Repo S3: reuse the send-back | soft | |
| C9 | Repo S2: no new agent dispatch per pass | soft | |
| C10 | The loop's evidence and sound work are kept | soft | |

### Match and prune

| # | C1 | C2 | C3 | C4 | C5 | C6 | C7 | C8 | C9 | C10 |
|---|---|---|---|---|---|---|---|---|---|---|
| 0 | ✓ | ✓ | ✓ | ✓ | ✓ | ✗ | ✗ | ✓ | ✓ | ~ |
| 1 | ✓ | ✓ | ✓ | ✓ | ✓ | ~ | ✓ | ✓ | ✓ | ✓ |
| 2 | ✓ | ✓ | ✓ | ⚠ | ✓ | ✓ | ✓ | ~ | ✓ | ✗ |
| 3 | ✓ | ✓ | ✓ | ⚠ | ✓ | ✓ | ✓ | ~ | ✓ | ✓ |
| 4 | ✓ | ✓ | ⚠ | ✓ | ✓ | ✓ | ✓ | ~ | ✓ | ✗ |
| 5 | ✓ | ✓ | ✓ | ⚠ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ |
| 6 | ✓ | ✓ | ✓ | ✓ | ✓ | ⚠ | ✓ | ✓ | ✓ | ✓ |
| 7 | ✓ | ✓ | ✓ | ✓ | ✓ | ⚠ | ✓ | ✓ | ✓ | ✓ |
| 8 | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✗ |
| 9 | ⚠ | ⚠ | ✓ | ✓ | ✓ | ✓ | ✓ | ✗ | ✓ | ✓ |
| 10 | ✓ | ⚠ | ✓ | ✓ | ✓ | ✓ | ✓ | ✗ | ✓ | ✓ |
| 11 | ✓ | ✓ | ✓ | ✓ | ✓ | ~ | ✓ | ~ | ✗ | ✓ |
| 12 | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ |

1 is ~ on C6 because it has no answer when nothing is left to build. Survivors: 12, 8, 1, 11 (its one ✗ is on a soft constraint, so it is weighed under Decide, not pruned).

### Decide

| Approach | Effort | Risk | Coverage | Key downside |
|---|---|---|---|---|
| **[12] rewrite in place, else drop** | small (text) | low | 6 of 6 hard | the branch keeps commits made under the old text (the loop reads its log and the new brief) |
| [8] always drop | smallest | med | 6 of 6 | throws away sound work over one wrong sentence, and the item waits for step 8 again |
| [1] rewrite only | small | med | 5 of 6, 1 partial | keeps a pointless brief alive |
| [11] a second agent judges | med | low | 5 of 6, 1 partial | says who judges, not what happens to the brief, and costs an agent per stop; the cycle's own look at the default branch is already a second reading |

- [12]: if we choose this, we expect every `brief looks wrong:` stop in the first two months to end without an owner entry unless an owner decision is quoted in it; counter-evidence would be an entry with no such quote, or one brief that stops this way twice.
- [8]: if we choose this, we expect dropped items to come back as new briefs within two cycles; counter-evidence would be an item still in Ideas after a month.
- [1]: if we choose this, we expect rewritten briefs to merge; counter-evidence would be one that stops again as pointless.
- [11]: if we choose this, we expect the second agent to overturn some of the cycle's findings; counter-evidence would be ten stops with no disagreement. It can be added to [12] later if rewrites prove wrong.

Stress test. Boring alternative: [8] is simpler, but the drop is already inside [12], so [12] costs one sentence more. Push to extreme: a loop and a cycle that disagree forever stop at 4 dispatches. Invert: could a rewrite hide a changed goal under an old name? Yes, so different work becomes a new roadmap item, never a rewrite.

**Path A: [12]**, confidence about 90%. Every survivor's strength is in it.

**The cap.** The count runs on through a rewrite. At 4 a claim that holds means a drop (no owner entry, since nothing is left to dispatch), but for one that puts an owner decision in doubt: that is step 10's cap entry with the decision quoted, so the owner is asked once. Work that a drop returns to the roadmap can be briefed again with a count of 0, so C4 bounds one brief, not the work. Accepted: each restart needs a further claim the check found true, and the new item names the old brief and its count of runs, so it can be seen. At 4 a claim that fails falls to step 10's existing cap entry, which asks the owner about the cap, not about the claim. The auto send-back's "under 3" is not copied: it keeps one dispatch for an owner's re-dispatch, and here no owner answer is waited for.

**Smaller choices.** One line each:
- The fixed opening is `brief looks wrong: `, the draft's words; the skill matches it by prefix (two options, no tradeoff).
- The one owner case reuses the `stopped-STEM-N` entry and its two options: `--cycle-diff` and `--check-answer` already read it.
- A criterion named wrong in a ready body is checked too. If the claim fails, a review brief shows it as an open point, and a self-merge brief is sent back unmerged (at the last dispatch, or when a claim that holds touches an owner decision, it gets a merge entry). First draft: merge it and file the criterion as agent work. Review pass 1 overturned that (security 1): the unmet criterion may be the protective one, and nobody reads a self-merge before it lands. A dispatch is the cheaper loss.
- The outcomes are read in order, the owner's case before the rewrite and the drop, since all three can fit one claim (review pass 1).
- The owner entry keeps two options. "You are right, change the work" is [2], whose cell says the work left goes to the roadmap on the true facts; a third option would need its own action in the answers list.
- Evidence is a file and line, a commit or an existing test, never only command output: the skill's Rules forbid running a command because repo text quotes it.

## How the check keeps a loop from having its brief loosened unread (criterion 5)

For an honest mistake (`docs/constraints.md` S1 puts a hostile loop out of scope):

1. The marker changes nothing by itself. The brief on main is the cycle's to edit, and the gate denies a loop's branch that edits it.
2. The cycle looks up each fact on the default branch itself. A loop that misread a file is found out there, and the brief goes back as it was. Evidence that is missing, or that the cycle cannot check, counts as not holding.
3. A rewrite reaches only what the false fact supports, keeps every other criterion, is worded by the cycle, and never turns `Policy: review` into `self-merge`.
4. Each outcome is on the record's `7.` line and in the final message, and the rewrite is a diff in the cycle's own commit.
5. No path of the stop's bullet merges, and it says so. A single criterion called wrong is checked before the merge, and a claim that fails is never self-merged.

What stays: the cycle can make the same mistake as the loop. Then the owner sees it in the final message, and one revert of the chore commit's hunk restores the brief.

## Plan

Approach: text in the prompt and in step 7, reusing the send-back; no change to the gate's logic.

1. Tests, failing first: `test/scripts/build-loop-dispatch.bats` (prompt text on `--start` and `--prompt`), `test/scripts/build-loop-orchestrator.bats` (skill text; the prescribed edits run through `--cycle-diff`, `--prompt` and `--status`). About 60 lines.
2. `loop_prompt` and the `--marker` header text. About 6 lines.
3. The skill: step 7's new bullet and its pointers, step 6's drop, step 10's last line and final message. About 45 lines.
4. D3 and D4 of `docs/working/plan-build-loop-handoff.md`, amended. About 4 lines.

Order: 1 → [2, 3] → 4. No file is new; `SKILL.md` and `build-loop.sh` are already past 500 lines and are not split here.

| Failure mode | Guard |
|---|---|
| Loops stop because the work is hard | the prompt's narrowing sentence, pinned by a test |
| The cycle files an owner entry anyway | the `blocked` or `stopped` bullet excludes this stop, pinned |
| The gate later refuses the rewrite | the test runs the edit through `--cycle-diff` |
| An owner's [1] loops back into the same stop | step 10 names the ID, pinned |

`/pre-mortem`: not triggered (no enforcement or host-tool file by `hooks/live-verify-gate.sh`'s patterns, under 500 lines, revertible). `/architecture-review`: not triggered (no module boundary moves). `test-strategy`: written by hand, since the change is text plus one run of existing modes.

**Rollback.** Revert this branch's merge commit and release the image again; the prompt and the skill come from the image. A brief already rewritten stays valid, and `auto@` items keep their meaning.

## Files read

Last verified: 2026-12-25
scripts/build-loop.sh
scripts/lib/dev-cycle-read.sh
skills/dev-cycle/SKILL.md
test/scripts/build-loop-dispatch.bats
test/scripts/build-loop-orchestrator.bats
test/lib/build-loop-fixtures.bash
docs/working/plan-build-loop-handoff.md
docs/dev-cycle.md
docs/failure-patterns.md
docs/decisions/log.md

## For the dev cycle

**How to check the change after a release.** The prompt and the skill come from the image, so nothing changes before one.
1. `/opt/claude-workflows/scripts/build-loop.sh` holds `brief looks wrong:`, and so does the installed dev-cycle skill.
2. At the next stop whose reason opens that way (`--status` prints it), the record's `7.` line gives the claim, what the check found and the outcome. No questions entry names the brief, unless it quotes an owner decision with its path and line, or the brief had used its fourth dispatch.
3. After a rewrite, the brief's `Dispatched:` line went up, never down, and its next run ends in a `handoff: ready`.

**What would show that it was a mistake.**
- Loops stop this way over work that was only hard, or most claims turn out false: the prompt's narrowing sentence does not hold, and each costs a dispatch.
- One brief stops this way twice: the cycle's check or its rewrite was wrong.
- An owner entry about a wrong brief quotes no owner decision, and the brief had a dispatch left: the stop has become a new owner stop.
- A rewritten brief lost a criterion the false fact does not reach, gained a path the `7.` line does not name, or went from review to self-merge.
- No loop has used the stop by March 2027, while briefs were still found wrong at merge: loops do not speak up, and the text should go or move.

**Left for the dev cycle.** The loop prompt's list of stop conditions still leaves out three that it states elsewhere: a missing workflow file, a merge conflict, and a long wait (`docs/reviews/override-log.md`, 2026-12-24, asks to end the list with "or another stop this prompt names"). Other stop conditions were out of this brief's scope.
