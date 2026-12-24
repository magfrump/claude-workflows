# Research: dispatch before the health check ends

- **Goal**: The dev cycle lands and dispatches its build loops while the health check runs, then waits for the check and lands its result, with no check dropped.
- **Problem framing**: every dispatch waits for a check that no rule makes it depend on. Considered and discarded: "the check is too slow" (its speed is separate work; see the source below).
- **Project state**: this branch delivers the skill change, its tests and one registry line · first unit of `docs/working/research-2026-12-22-health-run-cost.md` · not blocked (cite: docs/working/briefs/2026-12-23-dispatch-before-health-ends.md)
- **Task status**: complete

"Source" below is `docs/working/research-2026-12-22-health-run-cost.md`; its section 5 is the design, taken whole. A "block" is one iteration's part of the day's cycle record, and its "`1.` line" and "`10.` line" are the lines for step 1 (health) and step 10 (dispatch).

## What changed

| Where in `skills/dev-cycle/SKILL.md` | Change |
|---|---|
| Rules, step 0.3, flow diagram | step 10 has more than one land; steps 2 to 4b do not wait for the check's end; WT goes after the last land |
| Step 0.1 | a release entry says so when no recorded pass covers its commit: the last pass, any later result, and that a check is running |
| Step 1 | starts the check and goes on; the skip rule; a stop ends the whole process group |
| Step 9 | readers of old blocks also read the `10.` line and, after a refused land, the `0.` line; the record template |
| Step 10 | fix brief first; "The check's result": wait, triage, remove the health checkout, write the result, land; what to do when that land is refused |
| Final wait rule | the next iteration starts at once for a build loop that finished during the wait, or for a fix brief with a free slot |

Size of the skill: 124,407 bytes before, 128,927 after.

Outside the skill:

- `scripts/lib/migrations.sh`: one `none:` line. Its test refuses a changed record template without one, so this could not be left out, although section 5 names only two files. No existing record needs changing: step 1 still reads the older `passed at P`. (Two blocks of 2026-12-10, in `cycle-2026-12-09.md`, say `unchanged since P` of a commit that had failed; the rule reads only the newest block, so they have no effect.)
- `docs/working/plan-build-loop-handoff.md`: an amendment under D14 (loops and the orchestrator share the machine), because D12 there says an iteration ends after the dispatch.
- Searched and left alone: nothing in `docs/dev-cycle.md`, `README.md`, `AGENTS.md`, `GEMINI.md`, `guides/`, `workflows/` or `global-instructions/` says when the cycle waits for the check. `docs/working/research-2026-11-19-loops-wait-foreground.md` quotes the old order; it is a dated record.

## The gate, checked against today's code

- `record_kept` in `scripts/build-loop.sh` compares the last landed block line for line, leaving out lines that start `9. land:` or `10. dispatch:`, and allows added lines only under `### Paths landed`. So a changed `1.` line refuses, a result on a line of its own refuses, and a changed `10.` line passes. [observed: the code, and the new test]
- `--land-cycle` lands the same branch three times, and `--main-log` reads all three as `chore`, so the extra land does not itself cause a check. [observed: the same test]
- It judges the last block on main. If another session's block lands in between, our edit is to an earlier block and is refused. The result is then not recorded. Merged as it is into the next iteration, that commit would make the next land refuse too, so step 10 now puts main's copy of the record back first. [observed: a second new test]

## A session that dies, case by case (H2: a gate fails closed)

H2 is the hard line in `docs/constraints.md` that a gate fails closed. The next iteration skips only on a recorded pass at the same commit with nothing but `chore` commits since.

| The session dies | What main holds | Next iteration |
|---|---|---|
| After the check starts, before the first land, nothing merged | The older block only | Runs: it reads the same block and the same commits this iteration read when it decided to run the check, and no pass has been recorded since |
| After a step 7 merge, before the first land | The older block, and a `gate` commit | Runs: not only `chore` |
| After the first land, before or during dispatch | `running at SHA`, no result | Runs |
| After the dispatch land, during the wait or the triage | `running at SHA`, a `10.` line that opens with a dispatch | Runs |
| After the result is written or committed, before its land | The same; the result is only on the iteration's branch | Runs: the block is read from the default branch, not from WT, even when step 0.3 merges that commit into WT |
| The result's land is refused | The same, or another session's block last | Runs, unless that other block shows a pass of its own. That pass is a full green run of the same code, or of newer code, so the skip rests on a real pass, as it does when a flaky red is followed by a green run |
| After the result's land | The result | A pass skips if only `chore` followed; `failed at` or `not run` runs |

## Pre-mortem: how a red result could be lost or read as green

| Failure | What stops it |
|---|---|
| The result's land is skipped, as step 10's land may be | "Land as step 9 does, always"; pinned by test. If missed, no result means a run |
| The next iteration takes `running at` for a pass | The skip rule needs the `10.` line's pass too; pinned |
| `passed at` is found later in the line, such as in the text of a failure | "opens, right after the label"; near miss pinned |
| A pass for one commit is read as a pass for another | "the same P"; pinned |
| Code merged by step 7 during the check counts as tested | A merge is a `gate` commit, so not only `chore`; pinned |
| A flaky failure that passes alone is written as a pass | "Exit 0 alone is a pass"; pinned |
| The check gave up on the lock, or was killed, and reads as green | `not run`; pinned |
| A result on the refused `1.` line is dropped to get the land through | The text says where it goes; the gate test shows both refusals |
| The result is read from a stopped iteration's commit that never landed | "read from the default branch and never from WT"; pinned |
| The red result lands but nobody acts, since the slots are full | The fix brief is written then, ahead of all others, and starts an iteration at once if a slot is free; pinned |
| The slow suites hide a second failure behind a red fast set | The slow set runs apart before the checkout goes; pinned |
| Another session's pass hides this session's red | Both ran the code; the red is in this session's final message, and its fix brief is carried to the next iteration. Its record line is not on main: accepted, since two orchestrators at once is rare |
| A known red vanishes when the next iteration rewrites the release entry | Unless a recorded pass covers the entry's commit, the entry names the last pass and any later result; pinned |
| The owner releases a main that turns out red | The entry says the check had not ended and where the result will be; it is corrected unless the check passed. An owner who installs before the check ends still can: accepted by section 5 |

The tests pin the skill's words, two run the real gate, and one runs the slow-set command. No test can show that a session follows the words.

## Small choices (one line each; none had three viable options)

- **A stop also ends what is left in the check's session.** `timeout`, which the suites use, puts its child in a process group of its own, so killing one group leaves it. A background Bash call leads its own session here, so `ps -s` finds the rest, except what a suite started with `setsid` (three suites do; `test/guides-paste-check.py` does the same from Python). [observed]
- **The failed check's `10.` line names the fix brief**, so a later iteration knows which brief goes first without a new brief field.
- **The first land always says `running at`**, even when the check has already ended by then: one form to read.
- **The slow set run apart takes the check's lock, waiting at most an hour for it.** Without it, `test/scripts/health-check.bats` inside that set waits for the lock with no limit, and the loops just dispatched are likely to hold it. The review found this.
- **A fix brief's path goes on the `10.` line**, because the `8.` line has landed and the gate refuses a change to it.
- **Left as it was:** the check has no time limit of its own beyond the hour's wait for the lock. A hung check held the iteration before and still does, though now after the dispatch.

## Gotchas

- Failure-pattern grep: FP-070, FP-111 (`grep -niE 'health-check|skipped|record|running' docs/failure-patterns.md`, the two that bear on this)
- FP-070 (a missing marker was recorded as a skip) is the shape the skip rule avoids: a missing result runs the check.
- FP-111 (a write after a loop was skipped by an early exit) is why the result's land is stated as "always".
- The branches `feat/merge-entry-open-points` and `fix/refused-range-line-conflict` also edit the skill. A trial `git merge-tree` of this work with each had no conflict.

- Failure-pattern skip: the fixes are to text this branch itself wrote, found in review before it ran.

## Invariants and prior art

- Kept: the check runs from its own checkout; one full run at a time per repository; a red fast set stops the slow one; an iteration changes only the `9.` and `10.` lines of its landed block and adds lines under its `### Paths landed`.
- Prior art: step 9's reader test already waits inside an iteration for a notification, and notes a build loop's notification for the next iteration. Step 10 does the same.

## Files read

Last verified: 2026-12-23

- skills/dev-cycle/SKILL.md
- scripts/build-loop.sh
- scripts/health-check.sh
- scripts/run-tests.sh
- scripts/lib/migrations.sh
- test/scripts/build-loop-orchestrator.bats
- test/scripts/convention-migrations.bats
- docs/working/research-2026-12-22-health-run-cost.md
- docs/working/plan-build-loop-handoff.md
- docs/dev-cycle.md
- docs/constraints.md
- docs/failure-patterns.md

## For the dev cycle

To file as a watch in `docs/working/watching.md` (the ID is the cycle's to take):

> **Needs:** trigger
>
> Does the cycle now dispatch before its health check ends?
>
> - **Counts from:** the first release whose image carries this change. The cycle runs the image's skill, so earlier iterations do not count.
> - **Sample:** the first ten iterations after that release that ran the check and dispatched a brief the check did not cause.
> - **The number:** in at least eight of the ten, the first dispatch's `lock UTC` time comes before the check's `ended UTC` time (both on the `10.` line), by a median of 5 minutes or more. Compared with none of five on 2026-12-22. Fewer or less: it did not work.
> - **The guard:** over the same ten, the median time from the iteration's start to its first dispatch is clearly below 20.5 minutes, the median of the last six iterations counted in `docs/working/research-2026-12-22-health-run-cost.md` (section 2), on days as busy. Record each check's length beside it: a check that this change itself makes longer would raise the first number too.
> - **Also look at:** red runs with no change to blame. Two in the ten (3 in 48 before) is a reason to see what else was running, not a verdict.
> - **What a pass means:** the order works. It does not show that 200 minutes were saved.

Three things found on the way, not done here:

- `scripts/health-check.sh` warns and can still exit 0 when `bats` or `shellcheck` is missing, so such a run would be recorded as a pass. The image has both. (Out of scope: the script.)
- Neither the check nor step 10's wait has a time limit once the lock is taken. Worth one if a check ever hangs.
- The watch on briefs marked for review by choice (Q-482 in `docs/working/watching.md`) counts `8.` lines only. A fix brief written in step 10 gives its reason on the `10.` line, so the count should be `rg -n '^(8\. briefs|10\. dispatch): .*review by choice' docs/working/cycles/`.
