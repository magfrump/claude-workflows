# Research: a warning for owner questions with no options table

- **Goal**: `questions.sh` tells a session where the rules for owner questions are, and when an open question has no options table.
- **Problem framing**: the rules moved out of the always-loaded instructions, so a session can write a question without having read them. Considered and discarded: "put the format back into the always-loaded file" (the owner cut that file on purpose, decision-log row 98).
- **Project state**: this branch adds one warning to `check` and one pointer line to `next-id` · standalone, best landed before the release that installs the shorter instructions · not blocked (cite: docs/working/briefs/2026-12-25-owner-entry-table-check.md)
- **Task status**: complete (implemented; review record in docs/reviews/code-review-rubric-2026-12-25-owner-entry-table-check.md)

## What exists

- `scripts/questions.sh` `cmd_check` walks the live, archive and watching files. `parse_entries` gives ID, route, date and status, reading every line as text. `entry_sections` says which `## ` heading each entry sits under, using the shared fence reader (`FENCE_AWK` in `scripts/lib/dev-cycle-read.sh`). [observed]
- Warnings (`⚠`) and refusals (`✗`) both go to stderr; only `rc` separates them. [observed]
- `cmd_next_id` prints one line on stdout. [observed]
- `guides/owner-questions.md` shows the options table: rows whose first cell is `**[1] <name>**`. [observed]

## Invariants

- `check` refuses nothing new, and `next-id`'s stdout is the ID alone. [observed: brief criteria 1, 3, 5]
- The "Entry grammar" block of the script's header (up to `# Usage:`) and what `init` writes are hashed as a convention other repos follow (`conv_source` in `scripts/lib/migrations.sh`). Neither changes here. [observed]
- `board.sh` takes the first `✗` line of a failed `check` and ignores the output of one that passes, so a `⚠` line changes nothing there. `health-check.sh` prints the output either way. [observed]

## Callers of `next-id`

`rg next-id` over the repo, `docs/`, `runs/` and saved transcripts aside: no script calls it. The callers are agents following `guides/owner-questions.md`, `workflows/divergent-design.md`, `skills/constraints-builder/SKILL.md` and `skills/dev-cycle/SKILL.md`, and none of those texts merges the two streams. `scripts/d6.sh` runs `questions.sh` with both streams left apart. The tests that read the ID (`test/questions-doc.bats`, `test/scripts/build-loop-orchestrator.bats`) use `run --separate-stderr`. `scripts/harness-feedback.py next-id` is a different command. [observed]

## The pattern, measured

One pattern, `OPTION_ROW`: a table row at column 0, outside code fences, whose first cell starts with `[number]` or `[letter]`, bold or not.

Method: a copy of `docs/working/questions-archive.md` at d1f35fb1 with every status set to OPEN, given to the new `check` as the live file, so the shipped code does the reading. [observed]

- 405 judgment entries, 13 flagged.
- **Last 100 judgment entries (in file order, Q-404 to Q-547): 0 flagged, so no wrong flag.**
- The 13, all right by the guide's format:
  - Q-001, Q-002, Q-003, Q-004, Q-007, Q-017, Q-018, Q-020, Q-021: options in prose, from before the table became the format (2026-09-17, Q-020).
  - Q-121: asks for a fact only the owner has, so it has no option space. The guide sends such an ask to another route.
  - Q-254, Q-294, Q-295: the only table is inside a build loop's quoted (`> `) text. The dev-cycle skill now has such an entry carry its own table.
- The brief's count was 14 of 401. A pattern of numbers only gives 14 too: it adds Q-170, whose options are lettered `[A]` to `[D]`. That is a wrong flag, so letters count.
- All 176 `merge-` entries have a table.

## Choices

Each has fewer than three viable options, so a note and no divergent design.

- **What marks the table.** The numbered row. "Any table" passes an entry whose only table lists repositories; "a header saying Option" passes rows the owner cannot answer with `[2]`. Neither meets the guide's format.
- **Where it is read.** In `entry_sections`, the reader that already has the fences and the entry bounds. `parse_entries` does not know fences, and a new reader is ruled out by the brief.
- **An entry the fence reader stops in.** `check` says the table is unchecked and why, not that it is missing: the table may be below the line the reader stopped at.
- **The path.** Computed from the script's own place: `guides/` sits beside `scripts/` in a checkout and in an installed `~/.claude`. A fixed `~/.claude/...` spelling would be false in a checkout whose install is older.
- **Merge entries.** Their route is `you: judgment`, so criterion 1 covers them, while the brief puts "any check of merge entries" out of scope. Read as: no rule of their own, and no exception either. None of the 176 would be flagged.

## Gotchas

- Failure-pattern grep: FP-194, FP-202, FP-205, FP-206 (see Prior failures)
- Failure-pattern skip: the fix commits follow review findings on wording, on where the guide's path is computed and on `next-id` with a closed stderr; none had a root cause worth an entry.
- The shared fixture of `test/questions-doc.bats` had a judgment entry with no table, and one test there asserts that a clean file draws no `⚠`. The fixture entry now has a table.
- `scripts/confine-tests.sh --probe` exits 3 here: `confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run.` So the tests are to be run through `scripts/run-tests.sh`, unconfined, with the hermeticity lint; the marker commit gives the result.

## Prior failures

Three in this script or its readers and one, FP-194, in a dev-cycle rule whose damage showed in `questions.sh index`: FP-194 (a guard that missed one source of text), FP-202 (a fence-aware writer beside readers that ignore fences), FP-205 (a reader that stops at a line, so nothing after it was checked, behind a pass) and FP-206 (a second fence model that disagreed with the shared one). FP-205 is why the "unchecked" wording exists; FP-206 is why no second reader was added.

## For the dev cycle

**Does it help?** After the release that installs both this and the shorter instructions, for each new `you: judgment` entry, in this repo and in the others on the board: did it land on the default branch with an options table? The check for one file is `questions.sh check 2>&1 | grep 'options table'`. It helps if a session's transcript or commit shows the warning, then a table added before the entry landed. It has done nothing if entries keep arriving with tables and nobody ever saw the warning; the last 100 had none missing, so that is the likely result here, and the test is in the other repos. It has failed if entries land without a table although `check` ran.

**What would show it is noise?** An entry with a usable table that is flagged, or one flagged entry that stays open across cycles because it has no option space, so the line prints at every `check`. Two of either: narrow `OPTION_ROW`, or drop the warning. `next-id`'s line is noise if a session writes it into an entry or takes it for part of the ID.

**Limit.** In other repos no script runs `check` and shows a session its output (the board runs it on the host, and drops the output of a pass): a session runs it when an instruction tells it to (the global instructions, the guide, and the dev-cycle and constraints-builder skills do). One that skips that step sees only `next-id`'s line.

**Found on the way, not fixed here.** `next-id` puts the highest ID's text into bash arithmetic, so a malformed heading such as `### Q-001 + LIVE[$(touch M)] · a-slug` runs the command in it. `check` refuses that heading, but nothing makes `check` run first. It is older than this unit. A one-line fix would keep only the digits before the sum.

## Files read

Last verified: 2026-12-25

scripts/questions.sh
scripts/lib/dev-cycle-read.sh
scripts/lib/migrations.sh
scripts/lib/board-collect.sh
scripts/health-check.sh
scripts/d6.sh
guides/owner-questions.md
hooks/live-verify-gate.sh
skills/dev-cycle/SKILL.md
skills/constraints-builder/SKILL.md
workflows/divergent-design.md
test/questions-doc.bats
test/scripts/questions-counts.bats
docs/working/questions-archive.md
docs/failure-patterns.md
docs/decisions/log.md
