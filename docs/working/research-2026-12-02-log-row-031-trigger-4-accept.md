# Research: decision-log row 92, decision 031's fourth trigger answered "accept the full-pass cost"

- **Goal**: record the owner's Q-407 [1] as row 92 of `docs/decisions/log.md`, in the log's own column form, with the approved text unchanged.
- **Project state**: read at 3cd8c99c, the default branch's commit at dispatch.
- **Brief**: `docs/working/briefs/2026-12-02-log-row-031-trigger-4-accept.md`. Branch `docs/log-row-031-trigger-4-accept`. Policy: review.

## What exists

- `docs/decisions/log.md`: a five-column table (`#`, Date, Decision, Context / Why, Full Record). Rows 63 and 91 put a bold headline sentence first in the Decision column, then the supporting sentences; the Context / Why column names the owner's answer (row 91's also names the options not chosen); the Full Record column links the record and cites other rows as "log N". Row 91 is the last row; the file ends with a newline.
- Decision 031 (`docs/decisions/031-review-loop-tier-and-factcheck-policy.md`): its "Revisit triggers" list names no log row. Row 91 is named only in the "Amended in part (noted 2026-12-01)" line at the top, which is not the trigger list.
- Q-407 is answered `[1]` in `docs/working/questions-archive.md`; its options were [1] add the row, [2] widen the check anyway (after a replay), [3] leave it unrecorded.
- The source research, `docs/working/research-2026-12-02-031-fix-drift-widen-or-accept.md` (merged 8335858c), whose "For the dev cycle" section holds the approved text.

## Choices (none has 3 or more viable options, so no divergent design)

- Where the approved text goes: all of it in the Decision column, first sentence bold, including its "Source:" sentence, so the text stays byte-identical to the approved text apart from the bold markers (checked by script). Moving "Source:" to the Context column would be a wording change the brief does not need.
- Context / Why column: cites Q-407 [1] and the research doc, names the options not chosen (as row 91 does), says this picks the remedy row 91 left open and that the other remedy was taken in row 77, and states the research's main limit (no model was run; the revisit condition is the replay that would test it).
- Full Record column: decision 031, log 77, log 91, Q-407 in the archive.
- Decision 031 is left alone: acceptance criterion 3 asks for row 92 beside row 91 only in a trigger list that names log rows, and 031's does not. Adding an amendment line at the top would be an edit the brief does not ask for.

## Gotchas

- Failure-pattern grep: FP-089, FP-153 (counts drifting across citing documents, and counts written from recollection). Applied: the row's numbers are copied from the approved text, which was checked against the research doc's Counts table, its "What the counts say" and its falsifier (52 rows; 25 diff-enough; 23 in-class, reported none; 2 behaviour-only rows the diff was enough for; replay threshold 5 of 25), and the review's fact-check checks each one again.
- The approved text's numbers all match the research doc: Counts table (52 / 25 / 18 / 9), "What the counts say" items 1 and 2 (23 in class, 2 behaviour-only), and the falsifier (at least 5 of the 25).

## Tests

- `scripts/hermeticity-lint --root .` and `scripts/health-check.sh` on the branch (results in the review section below).

## Review

Each pass is a `/code-review` run. Its reports stay in the session's scratch dir, because this branch writes only the log row, this doc and the brief's Status line. For each pass, the security, performance and API-consistency critics were skipped under the skill's Stage 1.5: the diff is two markdown files with no code, no string literal in a shell, SQL or regex context and no public surface, and no fact-check claim fell in their domains. No contextual critic's trigger matched. No override-log row matched (the closest, "log rows record the state when taken", agrees with leaving row 91 as written).

- Pass 1, `--loop-pass`, one fact-check run at ff90be82, full branch: 22 claims, 19 Verified, 3 Mostly accurate, 0 Incorrect. The three were row 92's Context column dating the widening to the day the trigger fired (it was 2026-10-25, row 77), this doc saying rows 63 and 91 both name the options not chosen, and this doc attributing every number to the Counts table. All were fixed in b9e81b71. The fix-drift check over ff90be82..b9e81b71 raised one unverified claim (the 2026-10-25 date), which row 77's date confirms.
- Pass 2, the final confirming pass, three fact-check runs at b9e81b71, full branch: each run found the Decision column byte-identical to the approved text, apart from `**`, in all three copies (brief, source research, Q-407), and recounted every number from the source tables. Merged result: one Incorrect, this doc's pointer to a review section it did not yet have (all three runs), and one Unverifiable, pass 1's tally, which was then in no file (two runs). This section fixes both.
- Tests: `scripts/hermeticity-lint --root .` passed (160 test files, no unstubbed network spawns). `scripts/health-check.sh` passed ("All checks passed.", no failing bats case) on this branch with this section in place; the only edit since is the wording of this line.

## For the dev cycle

Row 92 is added to `docs/decisions/log.md` with the approved Q-407 text unchanged apart from its bold headline. Decision 031 is unchanged, because its trigger list names no log rows. No owner question.
