# API Consistency Review — feat/owner-entry-table-check

Commit: a9a4feaf

**Scope:** `git diff main...HEAD`; the surface is the `scripts/questions.sh` command line (messages, streams, exit statuses, usage text) and `guides/owner-questions.md`
**Date:** 2026-12-25
**Based on:** docs/reviews/code-fact-check-report-r{1,2,3}-2026-12-25-owner-entry-table-check.md

### Baseline Conventions

Read from `scripts/questions.sh` (every message it prints) and its consumers `scripts/health-check.sh` and `scripts/lib/board-collect.sh`.

- **Marks.** `✗` is a refusal, `⚠` a warning, `✓` success, `→` an informational line. All are indented two spaces.
- **Streams.** `✗` and `⚠` go to stderr; `✓` and result data go to stdout. Before this branch every `→` line was on stdout.
- **Exit status.** 1 for any refusal, 0 when there are only warnings.
- **Entry messages.** `$id: <problem>` or `$id is <state>`, then the remedy after a dash (`— run: $QS_CMD archive`, `— move it there`).
- **Unread input.** What a reader could not reach is called "unchecked", with the reason from `unplaced_why`.
- **Usage text.** The script's header is what an unknown command prints, so a behaviour change belongs there.

Probe: a live file with one entry without a table, one with a table and one with an unclosed fence. `check` exits 0 on this branch and with main's script. The only difference is the two new `⚠` lines on stderr. `next-id` prints `Q-004` alone on stdout in both.

### Name-Pattern Audit

No new command, flag, environment variable or file format. The new names are internal to the script; the messages are the public part.

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `⚠ $id has no options table (…)` | warning | `⚠ $id is ANSWERED but still in questions.md`, `✗ $id is OPEN but lives in the archive` | `scripts/questions.sh:480,483` | Consistent |
| `⚠ $id: whether it has an options table is unchecked: <why>` | warning | `✗ $id in watching.md: not placed in a section, so whether it sits under ## Closed is unchecked: <why>` | `scripts/questions.sh:509` | Consistent |
| `→ the rules for entries: <path>` | pointer line | `→ archived $id`, `→ moved $id` | `scripts/questions.sh:641,790` | Mark consistent; the stream is new for it (finding 4) |
| `guide` | function | `route_home`, `unplaced_why`, `entry_text` | `scripts/questions.sh` | Consistent: a noun that prints its value |
| `OPTION_ROW` | constant | `INDEX_START`, `WATCH_HOME`, `LEGACY_BEFORE` | `scripts/questions.sh` | Consistent |
| `n` row kind | internal field | `h`, `u`, `f` | `scripts/questions.sh:234-248` | Consistent, and documented with them |

### Findings

#### 1. The missing-table warning says the guide tells when an entry needs no table; the guide sends such an entry to another route

**Severity:** Minor
**Location:** `scripts/questions.sh:501` (also the comment at `:493`)
**Move:** 3, trace the consumer contract (documentation drift)
**Confidence:** Medium
**Legibility-target:** for-author

Evidence, `scripts/questions.sh:501` and `guides/owner-questions.md`:

```
echo "  ⚠ $id has no options table (no row starts like '| **[1] name**'); the format, and when an entry needs none: $(guide)" >&2
```
```
readily as four. Omit it only when the question has no option space (a fact
only they can supply), and then the entry is a `you: terminal` paste instead.
```

The warning is printed only for `you: judgment` entries. By the guide, a judgment entry always has a table, and a question with no option space changes route. The message reads as if this entry might be fine as it is. A session that stops at the message can leave the route wrong, and the warning then repeats at every `check`. Sibling messages end in the remedy; this one leaves it to the guide.

**Recommendation:** Name both remedies, for example `add one, or route it 'you: terminal' if it has no options; the format: <path>`.

#### 2. The "unchecked" warning does not name the guide, and no user-facing text mentions it

**Severity:** Minor
**Location:** `scripts/questions.sh:499`; usage text `scripts/questions.sh:32-34`; `guides/owner-questions.md:54`
**Move:** 7, look for the asymmetry
**Confidence:** Medium
**Legibility-target:** for-author

Evidence:

```
echo "  ⚠ $id: whether it has an options table is unchecked: $(unplaced_why "$text")" >&2
```
```
#                                             before 2026-10-30, LEGACY_BEFORE below); warns, and never
#                                             fails, on an open `you: judgment` entry in questions.md
#                                             with no options table
```

The usage text and the guide describe one warning, and `check` has two. An entry that has a table below an unclosed fence draws the second, which neither text covers. A search for `no options table`, the check the research doc gives, misses it. Leaving out the guide is reasonable, since the remedy is to fix the fence, but the brief's criterion 1 asks that the warning name the guide.

**Recommendation:** Add "or whose table could not be looked for" to the usage text. The message can stay as it is if the author reads criterion 1 as covering only the missing-table case.

#### 3. The guide's header no longer describes the guide

**Severity:** Minor
**Location:** `guides/owner-questions.md:3`
**Move:** 3, trace the consumer contract (documentation drift)
**Confidence:** High
**Legibility-target:** for-author

Evidence:

```
Everything below the line was moved from there on 2026-12-25, unchanged except that a phrase about where the text sits is gone, another is reworded, and the code fence has a language tag.
```

This branch adds a sentence at line 54, which the list of exceptions does not name. The fact-check rated the header Stale (r1, r2). Both new messages send readers to this file. The effect is small: someone comparing the guide with the old text finds an unexplained difference.

**Recommendation:** Add the new sentence to the list, or drop the "unchanged except" clause.

#### 4. `next-id` is the first command to print a `→` line on stderr

**Severity:** Informational
**Location:** `scripts/questions.sh:657`
**Move:** 4, verify error consistency (streams)
**Confidence:** High
**Legibility-target:** for-orchestrator-synthesis

Evidence:

```
echo "  → the rules for entries: $(guide)" >&2
```
```
echo "  → archived $id"
```

The other `→` lines (`:641`, `:790`, `:798`) go to stdout and report something done. This one is a pointer and must stay off stdout, because stdout is the ID. The stream is right and the usage text states it. A caller that merges the streams gets a second line; the research doc found no such caller.

**Recommendation:** None needed.

#### 5. "No row starts like" is also printed when such a row is only inside a code fence

**Severity:** Informational
**Location:** `scripts/questions.sh:501`
**Move:** 4, verify error consistency (message accuracy)
**Confidence:** High
**Legibility-target:** for-author

Evidence:

```
echo "  ⚠ $id has no options table (no row starts like '| **[1] name**'); the format, and when an entry needs none: $(guide)" >&2
```

The fact-check rated this Mostly accurate (r2). An author who put the table in a fence sees the row in the file and is told there is none. The warning is right, but its reason does not say why.

**Recommendation:** If the line is edited for finding 1, write "no row outside a code fence starts like".

### What Looks Good

- No contract breaks: the exit statuses and `next-id`'s stdout are unchanged, and nothing new is refused.
- Consumers are safe. `board-collect.sh` reads `check`'s output only when it fails, and takes the first refusal. `health-check.sh` prints the output and judges by exit status.
- `⚠` on stderr with exit 0 matches every existing warning.
- "Unchecked" with a reason from `unplaced_why` reuses the script's wording for unread input.
- The usage text covers both changed commands, including the stream of the new line.

### Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---|---|---|---|
| 1 | Warning implies a judgment entry may need no table; the guide reroutes it | Minor | `scripts/questions.sh:501` | Medium |
| 2 | "Unchecked" warning names no guide and is undocumented | Minor | `scripts/questions.sh:499` | Medium |
| 3 | Guide header's "unchanged except" list is stale | Minor | `guides/owner-questions.md:3` | High |
| 4 | First `→` line on stderr | Informational | `scripts/questions.sh:657` | High |
| 5 | "No row starts like" is inexact for a fenced row | Informational | `scripts/questions.sh:501` | High |

### Overall Assessment

The change is consistent with the command line's conventions and breaks no consumer. There are no Breaking or Inconsistent findings. The three Minor ones are wording fixes in place; finding 1 matters most, because it affects what a session does after reading the warning.

## Goal-Alignment Note
- Success criterion (restated verbatim): a report saved to /workspace/.worktrees/wt-2026-12-25-owner-entry-table-check/docs/reviews/api-consistency-review-2026-12-25-owner-entry-table-check.md, structured per the api-consistency-reviewer skill.
- Answered: yes, the whole command-line surface and the guide were reviewed
- Out of scope: the settled decisions in the shared material; `hooks/log-usage.sh`; the test suites, which were not run
- Escalate: nothing
