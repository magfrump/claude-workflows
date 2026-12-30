# API Consistency Review — fix/questions-script-two-fixes (last pass)

**Scope:** `git diff main...HEAD` at 95cd814a, less `docs/reviews/`
**Date:** 2026-12-29
**Based on:** the merged k=3 fact-check (stage3.md). C5 to C11 are treated as settled.

**Result:** no Breaking, no Inconsistent, no Minor, 1 Informational. The finding is about a research-doc table, not the script. Nothing here needs to hold the merge.

[run] marks results from running main's and HEAD's scripts side by side, on this repository and on scratch fixtures. The rest is from reading. I did not rerun the test suites.

### Baseline Conventions

- **Refusals:** `die() { echo "  ✗ questions.sh: $*" >&2; exit 1; }` (`scripts/questions.sh:108`). A command that stops part-way ends its message with what was not done: `cannot read $file; nothing counted` (`:1010`), `migrate could not read the entries of $LIVE; nothing written` (`:770`).
- **Watching file:** `open` refuses one that exists but is not a plain file: `die "not a regular file: $WATCHING"` (`:837`). The header says a missing one reads as empty.
- **Missing questions files:** every command but `init` fails and points at `init` (`require_files`, `:180`).
- **Streams:** answers go to stdout; warnings and pointers go to stderr. `test/scripts/questions-table.bats:129` pins this for `next-id`.
- **Usage text:** it is the header's `# Usage:` block, printed by the fallback case with exit 1. Refusals are described inline, as in `migrate`: "refused, with nothing written, when…".
- **`counts` rows:** short lower-case names. Judgment classes come first and have a First option number; other owner routes print `n/a`.
- **Sibling tool:** `scripts/harness-feedback.py next-id` also prints one past the highest ID. It returns 1 with no ID when its file does not load (`:218-223`).

### Name-Pattern Audit

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `build go` | `counts` row | `real choice`, `re-dispatch`, `merge` | `scripts/questions.sh:960-967`, `:1072` | Consistent: lower case, two plain words like `real choice` |
| `approve-*`, `reapprove-*` | recognized slug prefixes | `merge-*`, `stopped-*`, `blocked-*` | `scripts/questions.sh:963-964` | Consistent: same start-of-slug match, judgment route only. Spelled as in `skills/dev-cycle/SKILL.md:1293`, `:1314` |
| `; no ID given` | refusal clause | `; nothing counted`, `; nothing written` | `scripts/questions.sh:770`, `:1010` | Consistent |

The diff adds no command, flag, environment variable or exit code. `ids`, `files` and `judged` are private locals.

### Findings

#### 1. The research doc's reader table leaves out one future reader of `real choice`

**Severity:** Informational
**Location:** `docs/working/research-2026-12-29-questions-script-two-fixes.md:77-88` (the reader table)
**Move:** 3 (trace the consumer contract)
**Confidence:** High that the reader is missing from the table; Medium that it will matter
**Legibility-target:** for-orchestrator-synthesis

When watch Q-498 (how many questions reach the owner) fires, it files a rerun of an older research doc: "file one research item on the roadmap that reruns the doc's sections 3, 4 and 6 on that digest's window" (`docs/working/watching.md`, "When it fires").

That doc is `docs/working/research-2026-12-22-asks-rerun-2026-12.md`:
- Section 3.1 takes its columns from `scripts/questions.sh counts --since D1 --until D2`: Merge, Re-dispatch, Real choice, Terminal, Other, All.
- Line 12 defines the class: "A **real choice** is any other judgment ask."

After this merge, `real choice` no longer means that. A rerun that copies those columns has no place for the go entries, so its columns can fall short of its "All" total.

This is separate from C5, which covers only the hand subtraction in condition 4. The new row prints in the same output, so a careful rerun would see it.

**Recommendation:** No script change. If the research doc is edited again, add a table row for this reader. Otherwise, when the dev cycle applies the Q-498 wording, it could add to "When it fires" that the rerun's tables need a `build go` column.

### What Looks Good

**`next-id`**
- **Success contract unchanged.** On this repository main and HEAD both print `Q-561` on stdout, the rules path on stderr, exit 0. [run]
- **New refusals follow the script's form.** An unreadable file, a non-plain watching file and an over-long ID each give empty stdout, a `  ✗ questions.sh: …; no ID given` line and exit 1. [run] The over-long message puts a remedy after that clause ("correct that heading, in one of …").
- **Missing files behave as the other commands do.** Two `missing:` lines, then the pointer to `init`, exit 1. [run]
- **It no longer succeeds on an unread file.** With `questions.md` unreadable, main printed `Q-001` and exited 0; HEAD prints no ID and exits 1. [run] This matches how `counts` treats an unreadable file (`:1010`).
- **It now agrees with `open` on the watching file.** With a directory at that path, main's `next-id` printed `Q-004`, while `open` refused. At HEAD both refuse with the same opening words. [run]
- **Usage text matches the code.** `:37-41` states the "highest in any `#` heading" rule, that malformed and fenced headings count, and the refusals, in `migrate`'s inline style.

**`counts`**
- **The change only splits a row.** For 2026-12-01 to 2026-12-31, main prints `real choice | 29 | 26 | 17`. HEAD prints `build go | 8 | 5 | 4` and `real choice | 21 | 21 | 13`. The cells add up, and every other line is identical, stderr included. [run]
- **First option is right per class.** `judged=${#classes[@]}` is taken before the owner routes are appended (`:1073`), so `walkthrough`, `terminal` and `fyi` still print `n/a`. [run]
- **Refusals and exit codes are untouched** by the diff.
- **The previous pass's usage finding is fixed.** `:54-57` now says "before its build starts, or runs again", which fits `reapprove-N-STEM`, and it defines `real choice` as every judgment entry no other row holds.

**Consumers**

| Reader | Effect |
|---|---|
| Weekly digest, `skills/dev-cycle/SKILL.md:1355` | Pastes the output whole, so the row appears by itself |
| `next-id` instructions: `skills/dev-cycle/SKILL.md:166`, `guides/owner-questions.md:9`, `workflows/divergent-design.md:301`, `skills/constraints-builder/SKILL.md:105` and `:345` | Still accurate |
| `scripts/dev-cycle.sh:485`, `scripts/lib/board-collect.sh:87-90`, `scripts/build-loop.sh:2080`, `scripts/health-check.sh:1266`, `scripts/lib/migrations.sh:92` | Call `open`, `check`, `archive` or `init`. I found no script that calls `next-id` or `counts` |
| `scripts/lib/migrations.sh:86` | Reads the header from `# Entry grammar` to `# Usage:`. The diff changes only text after that, so the extract is the same |
| `hooks/` | No reader found |
| Watch Q-446, `docs/working/watching.md` | Reads merge entries only; unchanged |
| Watch Q-498, condition 4, `docs/working/watching.md:404` | Needs the new wording at merge (settled, C5) |
| Watch Q-381, condition 4, `docs/working/watching.md:727` | Names the `real choice` row, but sits under `## Closed` with status ANSWERED |
| Decision-log row 99 (`docs/decisions/log.md:122`) | Its go-back condition is briefs waiting too long on the go. That wait now has its own row, for answered entries |
| `test/scripts/questions-counts.bats`, `test/scripts/questions-table.bats`, `test/questions-doc.bats`, `test/scripts/build-loop-orchestrator.bats:182` | The assertions I read match a row's text or the ID, not a row's position |

**Versioning:** none needed. The row is an addition. The narrower meaning of `real choice` is intended and stated in the usage text.

### Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | Reader table omits the rerun that Q-498 triggers, whose columns assume the old `real choice` | Informational | `docs/working/research-2026-12-29-questions-script-two-fixes.md:77-88` | High / Medium |

### Overall Assessment

The change is consistent with the script's conventions. The new refusals use its message form, streams and exit code, and `next-id` now agrees with `open` on the watching file. The new row fits the table's naming and columns. No script parses either changed output. The one live watch affected is Q-498, already handed to the dev cycle; finding 1 adds a small note to that handover.

## Goal-Alignment Note
- Success criterion (restated verbatim): a complete API-consistency review in the skill's format, returned as your final message (not written to a file), that covers the output, exit codes, messages and usage text of `next-id` and `counts` and everything that reads them.
- Answered: all of it. Both commands' output, exit codes, messages and usage text were compared with the script's other commands and with main. Readers were searched for in skills, workflows, guides, hooks, scripts, tests, `docs/working/watching.md` and `docs/decisions/log.md`.
- Out of scope: settled points C5 to C11, `docs/reviews/`, how `parse_entries` separates its fields, and rerunning the test suites.
- Escalate: to the orchestrator, no blocker. The Q-498 wording still has to land with the merge (C5). Finding 1's note about a `build go` column can go with it.
