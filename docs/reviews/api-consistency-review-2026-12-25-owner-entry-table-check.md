# API Consistency Review — feat/owner-entry-table-check

Commit: 2f6eb18c

**Scope:** `git diff main...HEAD`; the surface is the `scripts/questions.sh` command line (messages, streams, exit statuses, usage text) and `guides/owner-questions.md`
**Date:** 2026-12-25
**Based on:** docs/reviews/code-fact-check-report-r{1,2,3}-2026-12-25-owner-entry-table-check.md

### Baseline Conventions

Read from every message in `scripts/questions.sh`, from its readers `scripts/health-check.sh` (`check_questions_doc`) and `scripts/lib/board-collect.sh` (`read_main`, `first_refusal`), and from the sibling command `scripts/harness-feedback.py next-id`.

- **Marks.** `✗` is a refusal, `⚠` a warning, `✓` success, `→` an informational line, each indented two spaces.
- **Streams.** `✗` and `⚠` go to stderr. `✓` and result data go to stdout, and so did every `→` line before this branch.
- **Exit status.** 1 for any refusal, 0 when there are only warnings.
- **Entry messages.** `$id: <problem>` or `$id is <state>`, then a remedy where there is one, usually after a dash.
- **Unread input.** It is called "unchecked", with the reason from `unplaced_why`.
- **Usage text.** The script's header is what an unknown command prints, so a behaviour change belongs there.

Probe: main's script and the branch's were run on one live file with four open judgment entries: no table, a table, an unclosed fence, and one after that fence. `check` exits 1 with both, for the same refusal (the fourth entry). The only difference is two added `⚠` lines on stderr. `next-id` prints `Q-005` alone on stdout and exits 0 with both; `open` is identical.

### Name-Pattern Audit

There is no new command, flag, environment variable or file format. The messages are the public part; the other names are internal to the script and are listed for completeness.

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `⚠ $id has no options table: …` | warning | `⚠ $id is ANSWERED but still in questions.md`, `✗ $id: missing slug` | `scripts/questions.sh:474,480` | Consistent |
| `⚠ $id: whether it has an options table is unchecked: <why>` | warning | `✗ $id in watching.md: … whether it sits under ## Closed is unchecked: <why>` | `scripts/questions.sh:508` | Consistent |
| `→ the rules for entries: <path>` | pointer line | `→ archived $id`, `→ moved $id` | `scripts/questions.sh:640,790` | Mark consistent; stderr is new for it (finding 1) |
| `guide` | function | `route_home`, `unplaced_why`, `entry_text` | `scripts/questions.sh` | Consistent: a noun that prints its value |
| `OPTION_ROW` | constant | `INDEX_START`, `WATCH_HOME`, `LEGACY_BEFORE` | `scripts/questions.sh` | Consistent |
| `n` | internal row kind | `h`, `u`, `f` | `scripts/questions.sh`, `entry_sections` | Consistent, and documented with them |

### Findings

#### 1. `next-id` is the first command to print a `→` line on stderr

**Severity:** Informational
**Location:** `scripts/questions.sh:657`
**Move:** 4, verify error consistency (streams)
**Confidence:** High
**Legibility-target:** for-orchestrator-synthesis

Evidence, `scripts/questions.sh:657` and `:640`:

```
    echo "  → the rules for entries: $(guide)" >&2 || true
```
```
        echo "  → archived $id"
```

The other `→` lines go to stdout and report something done. This one has to stay off stdout, because stdout is the ID. The usage text names the stream, and no caller in the repo merges the two. The choice is right; it is recorded because it extends the convention.

**Recommendation:** None needed.

#### 2. `next-id`'s exit status can still depend on the pointer line when the streams are merged into a pipe that closes early

**Severity:** Informational
**Location:** `scripts/questions.sh:656-657`
**Move:** 3, trace the consumer contract
**Confidence:** High (the fact-check's result; not re-run here)
**Legibility-target:** for-author

Evidence:

```
    # The ID is out: a stderr that cannot be written does not fail the command.
    echo "  → the rules for entries: $(guide)" >&2 || true
```

The comment holds for a closed or full stderr. With `next-id 2>&1 | head -n1` the script can end with status 141 after the ID is out, which matters only to a caller using `pipefail`. The repo has no such caller, and the documented use leaves the streams apart.

**Recommendation:** None needed for the merge. If the line is edited anyway, "a closed or full stderr" would be exact.

#### 3. "Or none that could be looked for" is hard to read in the usage text

**Severity:** Informational
**Location:** `scripts/questions.sh:32-34`
**Move:** 3, trace the consumer contract (documentation)
**Confidence:** Medium
**Legibility-target:** for-author

Evidence, the usage text and then `guides/owner-questions.md:54`:

```
#                                             before 2026-10-30, LEGACY_BEFORE below); warns, and never
#                                             fails, on an open `you: judgment` entry in questions.md
#                                             with no options table, or none that could be looked for
```
```
an open `you: judgment` entry in the questions doc that has no options table, or whose table it could not look for.
```

Both texts describe the second, "unchecked" warning, and the guide's wording is the clearer one. Neither says that an entry after the line where the reader stopped gets the older "not placed in a section" report and no table warning. That report already names the cause, so a reader is not misled about what to fix.

**Recommendation:** Optional: use the guide's phrase in the usage text.

### What Looks Good

- No contract breaks. Exit statuses, `next-id`'s stdout and the set of refusals are unchanged.
- Existing readers are safe. `board-collect.sh` reads `check`'s output only on failure and takes the first `✗` line, so an earlier `⚠` line is skipped. `health-check.sh` prints the output and judges by exit status.
- `⚠` on stderr with exit 0 matches the existing warnings.
- The missing-table warning states what was looked for, limits it to rows outside a code fence, and gives the remedy the guide gives: an entry with no options goes to `you: terminal`.
- Both warnings and `next-id` name the guide by the same resolved path.
- "Unchecked", with its reason from `unplaced_why`, reuses the script's wording for unread input.
- The usage text and the guide both cover the new behaviour, and the guide's header allows for later edits.

### Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---|---|---|---|
| 1 | First `→` line on stderr | Informational | `scripts/questions.sh:657` | High |
| 2 | Exit status 141 when merged streams go to a pipe that closes early | Informational | `scripts/questions.sh:656-657` | High |
| 3 | Usage text's "none that could be looked for" is hard to read | Informational | `scripts/questions.sh:32-34` | Medium |

### Overall Assessment

The change follows the command line's conventions for marks, streams, exit statuses and wording, and breaks no consumer. There are no Breaking, Inconsistent or Minor findings. The three Informational ones need no change before the merge.

## Goal-Alignment Note
- Success criterion (restated verbatim): a report saved to /workspace/.worktrees/wt-2026-12-25-owner-entry-table-check/docs/reviews/api-consistency-review-2026-12-25-owner-entry-table-check.md, structured per the api-consistency-reviewer skill.
- Answered: yes, the whole command-line surface and the guide were reviewed
- Out of scope: the settled decisions in the shared material; `hooks/log-usage.sh`; the test suites, which were not run
- Escalate: nothing
