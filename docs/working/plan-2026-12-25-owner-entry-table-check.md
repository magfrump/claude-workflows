# Plan: a warning for owner questions with no options table

- **Goal**: `questions.sh` tells a session where the rules for owner questions are, and when an open question has no options table.
- **Project state**: one warning in `check`, one pointer line in `next-id` · standalone · not blocked (cite: docs/working/briefs/2026-12-25-owner-entry-table-check.md)
- **Task status**: complete

Research: docs/working/research-2026-12-25-owner-entry-table-check.md

**Approach.** `entry_sections` already knows fences and where an entry ends, so it also reports each entry with no option row. `check` turns that into a warning for open judgment entries of the live file.

**Steps.** Order: 1 → 2 → 3.

1. Tests in a sibling file, `test/scripts/questions-table.bats` (~140 lines), since `test/questions-doc.bats` is past 1,000 lines.
2. `scripts/questions.sh`: `GUIDE`, `OPTION_ROW`, the new row kind in `entry_sections`, the warning, `next-id`'s stderr line, the usage text (~40 lines). The file was already past 500 lines; splitting it is not this unit's work.
3. One sentence in `guides/owner-questions.md`.

**Estimated context cost**: research ~60k, implementation ~20k, review ~150k. **Actual (post-implementation)**: research and workflow reading ~150k, implementation ~20k; review is in the rubric.

**Test specification.** The brief's criterion 6 lists the cases, so `test-strategy` was not run on the plan. Each is a bats case that also asserts the exit status and that fails on the old script. Added to the brief's list: each entry judged on its own table; an entry the fence reader stops in; a refusal beside the warning; the path through an installed layout.

**Failure modes considered.**

| Failure | Guard |
|---|---|
| The warning turns `check` red and stops a session | every "warned" case asserts exit 0 |
| A table below a line the fence reader refuses is called missing | the "unchecked, not table-less" case |
| `next-id`'s stdout gains text | the `next-id` case compares stdout exactly |
| The printed path does not exist in an installed home | the installed-copy case opens it |

`/pre-mortem`: not triggered (no enforcement file by `hooks/live-verify-gate.sh`'s lists, under 500 lines, advisory output). `/architecture-review`: not triggered (one script; the other files are its tests and guide). Checkpoint: not written, since the same session implements.

**Risks.** Agents that run `next-id 2>&1` see two lines. The second starts with blanks and no `Q-`.

## Rollback

Revert this branch's merge commit, then install the next release so that `~/.claude/scripts` and `~/.claude/guides` lose it too. Nothing else needs undoing: no file format, stored data or exit status changes.
