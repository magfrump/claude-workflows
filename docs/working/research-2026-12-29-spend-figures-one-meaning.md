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

- The script never prints a figure that may be low without a `+`, and prints `?` for a shape it does not know [observed: its docstring and tests].
- A cycle record's earlier blocks are never edited [observed: step 9].
- The go, hold and "no" sentences stay as they are: the held brief `2026-12-29-later-no-stops-build` changes them.

## Prior art

Message IDs already made a copied line count once within one folder. The same idea now covers folders, and the row IDs (`uuid`) do it for compactions.

## What the logs on this machine show [observed]

2,169 agents, 16 of them in two session folders, in three pairs of folders:

| Pair | Agents | What it is |
|---|---|---|
| 1 | 3 | A copy: same rows, the compaction marks included with the same row IDs. Only one side is marked finished |
| 2 | 9 | One side holds the agents' `.meta.json` files and no logs |
| 3 | 4 | A continuation: no request in common. The side marked finished has the newest row |

All 117 compaction marks have a row ID and none repeats within a log. The last row of every log has a time, all in one UTC format.

## Before and after, agents logged once

The script at 01a51b2e against the changed one, over every agent logged here, comparing both output lines in full:

| | Logged once | Same | Different | Logged twice, now a figure |
|---|---|---|---|---|
| Finished builds | 143 | 143 | 0 | 3 (one plain, two "at least") |
| Other builds | 6 | 6 | 0 | 3 (all "at least") |
| Other agents | 2,006 | 2,006 | 0 | 10 |

For the three finished builds logged twice, a separate count (a short Python loop over the same logs, sharing no code) gave the same raw totals to the token.

## Decisions

No choice had three or more viable options that differ on a tradeoff, so divergent design was not run.

- **Which log is newest**: the one with the latest row time. It matters only when the folders disagree on "finished". When a log then has no times at all, the script prints `?`.
- **Folders found through nested agents**: a nested agent can be logged in a folder that does not hold the build itself. The script follows those too; otherwise a total could be low with no mark. Not seen in real logs.
- **Two folders that name different starters for one agent** print `?`.
- **What keeps old builds out**: the search step 7 gives starts at the record of 2026-12-29, the first with a `spent:` line. Every build that ended that day has its line, so the first iteration has nothing old to log.

### Departures from the report's wording

- **F8 (which runs to log)**: the report limits the search to "the last two days' records, written since this rule landed". A gap of three days with no session would then lose a build, and a reader cannot see when a rule landed. A fixed first date and the last 80 lines found do both jobs.
- **F8 (what "ended" means)**: the report says "whose run has ended" without saying how to tell. Now: its notification was read, or, when this session does not run it, a later run started, the brief closed, or a marker (the empty commit a build ends with) came after its lock time.
- **F8 (earlier day)**: such a line ends with `, ended DATE`, so that a later iteration that adds up the day again can see which lines to leave out.
- **F4 (the search)**: one search serves steps 7 and 8 and also lists the runs, because "a run that has no line" can be seen only next to the runs. A test runs it.
- **F9 (sizes)**: "small: one area and at most two review passes" instead of "the fewest passes its review rules allow": it needs no lookup, and holds for code (two at least) and for text-only work (one to three).
- **F7 (docstring, cancelling gaps, wrong row)**: all three taken, nearly word for word.

### Left as it is

If a session ends before it lands its `10.` line, the next run gets the same number (a known risk the dev-cycle skill accepts, under step 10). That lost run then has no trace in the records and cannot be named.

The dev cycle runs the script from the installed image, so an agent in two folders prints `?` until the next image release. The skill's text works with either version.

## Gotchas

- Failure-pattern grep: no matches found
- Failure-pattern skip: a review found these in text and in a documented limit of the script, before any wrong figure was used; there was no bug to diagnose

## For the dev cycle

`docs/dev-cycle.md` says nothing about spend figures, so it needs no change.

## Tests

Filled in below as they ran.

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
