# Research: the spend figures mean one thing

- **Goal**: What the owner reads about a build's tokens covers the whole build, and a build that could not be counted is named.
- **Problem framing**: The line step 7 writes is per run, the line step 8 reads is per build, and nothing joins them. Considered and discarded: "the script counts wrong" (the review's second count matched it on every build it gives a figure for).
- **Project state**: the dev-cycle skill's spend rules and `scripts/loop-spend.py` · unit 2 of the review of four merges · not blocked (cite: docs/working/research-2026-12-29-post-hoc-review-four-merges.md)
- **Task status**: in-progress (built, in review)

The brief is the plan: it lists the files, the tests and the criteria, so there is no separate plan or checkpoint document.

## What exists

- `scripts/loop-spend.py` finds the one session folder that holds an agent, walks its nested agents and adds up each request once by message ID. Two folders gave `?` [observed].
- `skills/dev-cycle/SKILL.md`: step 7's **Spend** writes the lines, step 8's **The owner's go** reads them for the `**Size:**` line, and step 9 lists which steps may read old records.
- `test/scripts/loop-spend.bats` and `test/scripts/build-loop-orchestrator.bats` pin both.

## Invariants

- The script marks a figure that may be low with a `+`, and prints `?` for a shape it does not know [observed: its docstring and tests]. Its docstring and the comment on compactions name what the reviews found can still pass unseen; none of it occurs in the logs here.
- A cycle record's earlier blocks are never edited [observed: step 9].
- The go, hold and "no" sentences stay as they are: the held brief `2026-12-29-later-no-stops-build` changes them.

## Prior art

Message IDs already made a copied line count once within one folder. The same idea now covers folders, and the row IDs (`uuid`) do it for compactions.

## What the logs on this machine show [observed]

2,171 agents, 16 of them in two session folders, in three pairs of folders:

| Pair | Agents | What it is |
|---|---|---|
| 1 | 3 | A copy: same rows, the compaction marks included with the same row IDs. Only one side is marked finished |
| 2 | 9 | One side holds the agents' `.meta.json` files and no logs |
| 3 | 4 | A continuation: no request in common. The side marked finished has the newest row |

All 117 compaction marks have a row ID and none repeats within a log. The last row of every log has a time, all in one UTC format.

## Before and after, agents logged once

The script at 01a51b2e against the changed one, over every agent logged here, comparing both output lines in full. A build is an agent whose first two log rows hold the words "You are the build loop for docs/working/briefs/":

| | Logged once | Same | Different | Logged twice, now a figure |
|---|---|---|---|---|
| Finished builds | 143 | 143 | 0 | 3 (one plain, two "at least") |
| Other builds | 6 | 6 | 0 | 3 (all "at least") |
| Other agents | 2,006 | 2,006 | 0 | 10 |

For the three finished builds logged twice, a separate count (a short Python loop over the same logs, sharing no code) gave the same raw totals to the token.

## Decisions

No choice had three or more viable options that differ on a tradeoff, so divergent design was not run.

- **Which log is newest**: the one with the latest row time. It matters only when the folders disagree on "finished". When a log then has no times at all, the script prints `?`.
- **Folders found through nested agents**: a nested agent can be logged in a folder that does not hold the build itself. The script follows those too, one that no other folder records included, when its `.meta.json` can be read; otherwise a total could be low with no mark. Not seen in real logs.
- **A folder with only the agent's log, or only an unfinished record of an agent finished elsewhere**, prints `?`: nothing shows what it adds.
- **Two folders that name different starters for one agent** print `?`.
- **An unreadable record in a folder not tied to the build** is skipped, not refused: any session may be writing one at that moment, and a `?` for each would cost real figures. The docstring says that such a folder passes unseen.
- **What keeps old builds out**: the search step 7 gives starts at the record of 2026-12-29, the first with a `spent:` line. Every build that had ended when this was written has its line, so the first iteration has only newer ones to log.

### Departures from the report's wording

- **F8 (which runs to log)**: the report limits the search to "the last two days' records, written since this rule landed". A gap of three days with no session would then lose a build, and a reader cannot see when a rule landed. A fixed first date and the last 80 lines found do both jobs.
- **F8 (what "ended" means)**: the report says "whose run has ended" without saying how to tell. Now: its notification was read, or, when this session does not run it, a later run started, the brief closed, or a marker (the empty commit a build ends with) came after its lock time.
- **F8 (earlier day)**: such a line ends with `, ended DATE`, so that a later iteration that adds up the day again can see which lines to leave out.
- **F4 (the search)**: one search serves steps 7 and 8 and also lists the runs, because "a run that has no line" can be seen only next to the runs. A test runs it.
- **F9 (sizes)**: "small: one area and at most two review passes" instead of "the fewest passes its review rules allow": it needs no lookup, and holds for code (two at least) and for text-only work (one to three).
- **F7 (docstring, cancelling gaps, wrong row)**: all three taken, nearly word for word.

### Left as it is

A build of another session that is dropped, or whose lock is taken over, while it still runs is logged at that point. Its figure then reads "at least", as the script marks an agent that is not finished.

If a dispatch that was never started uses up a run number, step 8 leaves that build out. It is rare, and leaving out is the safe side.

A closed session's run that left no marker, on a brief that stays open and never runs again, gets no line until the brief closes.

The search prints its last 80 lines, about 40 runs: over a week at the pace of the last records, under two days at the busiest one. A longer list would cost every cycle more context, and a build that has scrolled off is left out, never counted low.

If a session ends before it lands its `10.` line, the next run gets the same number (a known risk the dev-cycle skill accepts, under step 10). That lost run then has no trace in the records and cannot be named.

The dev cycle runs the script from the installed image, so an agent in two folders prints `?` until the next image release. The skill's text works with either version.

## Gotchas

- Failure-pattern grep: no matches found
- Failure-pattern skip: a review found these in text and in a documented limit of the script, before any wrong figure was used; there was no bug to diagnose

## For the dev cycle

`docs/dev-cycle.md` says nothing about spend figures, so it needs no change.

## Tests

- `scripts/confine-tests.sh --probe` exits 3: "confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run." So this relies on `scripts/run-tests.sh` and the hermeticity lint, which passes.
- The new tests fail on the old script and the old text: two of the three new cases in `loop-spend.bats` stop at `2 logs for agent root`, and the third prints a plain low total. Each new sentence pinned in `build-loop-orchestrator.bats` was looked up in the old text one by one: none is there.
- The final runs are in the last section of the review rubric, `docs/reviews/code-review-rubric-2026-12-29-spend-figures-one-meaning.md`.

## Files read

Last verified: 2026-12-29

- scripts/loop-spend.py
- skills/dev-cycle/SKILL.md
- test/scripts/loop-spend.bats
- test/scripts/build-loop-orchestrator.bats
- docs/working/research-2026-12-29-post-hoc-review-four-merges.md
- docs/working/cycles/cycle-2026-12-25.md
- docs/working/cycles/cycle-2026-12-29.md
- docs/dev-cycle.md
- docs/failure-patterns.md
- docs/constraints.md
