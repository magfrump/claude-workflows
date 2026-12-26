# API Consistency Review — feat/owner-entry-table-check

Commit: f33239db

**Scope:** `git diff main...HEAD`; the surface is the `scripts/questions.sh` command line (messages, streams, exit statuses, usage text) and `guides/owner-questions.md`
**Date:** 2026-12-25
**Based on:** docs/reviews/code-fact-check-report-2026-12-25-owner-entry-table-check.md

### Baseline Conventions

Read: `scripts/questions.sh` (`cmd_check`, `entry_sections`, `section_problem`, `cmd_archive`, `cmd_next_id`, `cmd_migrate`, `cmd_open`, the dispatcher, the usage block), and as siblings `scripts/harness-feedback.py` (`next-id`), `scripts/cc-mod-check.sh`, `scripts/d6.sh`, `scripts/board.sh`.

- **Streams.** Results go to stdout; problems go to stderr. In `check`, `✗` lines set `rc=1` and `⚠` lines do not.
- **Markers.** Every message `questions.sh` printed before this branch starts with two blanks and a marker: `✗` refusal, `⚠` warning, `✓` done, `→` one action, `!` follow-up work.
- **Message shape.** Entry first (`$id is …` or `$id: …`), then the problem, then a remedy, usually `— run: $QS_CMD SUB`.
- **Exit statuses.** 0 or 1. An unknown subcommand prints the usage block and exits 1.
- **Remedy spelling.** `QS_CMD` is a fixed display string, `~/.claude/scripts/questions.sh`.

### Name-Pattern Audit

No new subcommand, flag, environment variable or exit status. The new names are script-internal, and the two that shape output are listed.

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `GUIDE` | script constant | `QS_CMD`, `GUIDE` in cc-mod-check | `scripts/questions.sh:96`, `scripts/cc-mod-check.sh:35` | Consistent name; its value is a resolved path where both neighbors are display strings (finding 3) |
| `OPTION_ROW` | script constant | `FENCE_AWK`, `ANSWER_AWK`, `VALID_ROUTES` | `scripts/questions.sh`, `scripts/lib/dev-cycle-read.sh` | Consistent: upper case, noun last |
| `n` | row kind of `entry_sections` | `h`, `u`, `f` | `scripts/questions.sh:333-370` | Consistent: one letter, documented in the same header comment |

### Findings

#### 1. "has no options table" is also said of an entry that has one, with unmarked rows

**Severity:** Minor
**Location:** `scripts/questions.sh:501`
**Move:** Verify error consistency (#4)
**Confidence:** High
**Legibility-target:** for-author

Evidence:

```
echo "  ⚠ $id has no options table; the format, and when an entry needs none, is in $GUIDE" >&2
```

Probed: an entry with the guide's four columns and rows `| **keep** | a | b | c |` gets this line. So do rows marked `(1)`, a correct table indented two blanks under a bullet, and a table with a separate number column. The flag is right by the guide's format, but the stated fact is false to a reader looking at a table. Other `check` messages name the exact defect (`invalid Opened date '…'`, `malformed entry heading: …`). The guide shows the `[1]` form in its template but does not say that `check` looks for it, so the reader has to infer the cause.

**Recommendation:** Name what is looked for, for example `has no options table (no row starting "| **[1] …")`. No change to the pattern is needed.

#### 2. `next-id`'s stderr line is the only `questions.sh` message with no marker

**Severity:** Minor
**Location:** `scripts/questions.sh:657`
**Move:** Verify error consistency (#4)
**Confidence:** High
**Legibility-target:** for-author

Evidence:

```
echo "  the rules for entries are in $GUIDE" >&2
```

Everything else the script says about its own work carries `✗`, `⚠`, `✓`, `→` or `!`. The nearest analog is `migrate`'s follow-up line, `  ! agent work waits in $LISTING: …`. A caller that merges the streams gets this line directly under the ID, where a marker would help show that it is not output. The effect is small: the research doc found no script that calls `next-id` or text that merges the streams, and stdout is exactly the ID (probed).

**Recommendation:** Start it with an existing marker, such as `→`. Not `⚠`, since nothing is wrong.

#### 3. The guide's path and the command's path are spelled two ways

**Severity:** Informational
**Location:** `scripts/questions.sh:96-100`
**Move:** Check naming against the grain (#2)
**Confidence:** High
**Legibility-target:** for-orchestrator-synthesis

Precedent: fixed display spelling of an installed path used in `scripts/questions.sh:96` (`QS_CMD`); also `scripts/harness-feedback.py:321` (`~/.claude/guides/harness-feedback.md`)

Evidence:

```
QS_CMD='~/.claude/scripts/questions.sh'
GUIDE="$(realpath -m -- "$(dirname -- "${BASH_SOURCE[0]}")/../guides/owner-questions.md")"
```

One `check` run can say `run: ~/.claude/scripts/questions.sh index` and also name `/opt/claude-workflows/guides/owner-questions.md`. The research doc records why: a fixed spelling would be false in a checkout whose install is older, which is brief criterion 4. In this container that is the case today: the installed `guides/` has no `owner-questions.md` yet. The deviation is deliberate and gives a path that opens.

**Recommendation:** Keep it. The comment above `GUIDE` could say in half a line why it does not follow `QS_CMD`.

#### 4. The pattern accepts lettered options, which the guide's format does not show

**Severity:** Informational
**Location:** `scripts/questions.sh:328-331`
**Move:** Trace the consumer contract (#3)
**Confidence:** High
**Legibility-target:** for-author

Evidence:

```
# An options table is known by one row: its first cell starts with the option
# the owner answers with, [1] or [A], bold or not, at column 0 (so not a table
# quoted with "> "). The format is guides/owner-questions.md's.
OPTION_ROW='^\\|[ \\t]*[*]*\\[([0-9]+|[A-Za-z])\\]'
```

The guide's template has only `**[1] <name>**` rows, so the last sentence of the comment is slightly too strong. Accepting letters is the lenient direction and was measured: Q-170 uses `[A]` to `[D]`. The cost is the fact-check's caveat that a one-letter link, `| [a](x.md) |`, also passes (reproduced).

**Recommendation:** Have the comment say that letters are accepted beyond the guide's template. No behavior change.

#### 5. The `next-id` usage text is hard to parse

**Severity:** Informational
**Location:** `scripts/questions.sh:37-38`
**Move:** Trace the consumer contract (#3), documentation
**Confidence:** Medium
**Legibility-target:** for-author

Evidence:

```
#   ~/.claude/scripts/questions.sh next-id    print the next free Q-NNN; where the rules for
#                                             entries are goes to stderr
```

"where the rules for entries are goes to stderr" needs a second reading. Sibling lines are verb-first. The content is correct.

**Recommendation:** For example, "print the next free Q-NNN (stdout), and name the guide with the rules for entries (stderr)".

### What Looks Good

- **Backward compatible.** `next-id` prints only the ID on stdout, with exit 0. When it fails, it exits 1 with the old messages and no pointer line. `check` keeps its exit statuses.
- **Consumers hold.** `board-collect.sh` captures `check 2>&1` but uses the text only on failure, through `first_refusal`. `health-check.sh` prints the output and judges by status. `d6.sh` passes both streams through.
- **The warning follows the file's shape:** two blanks, `⚠`, entry first, then where to go, on stderr, with `rc` untouched.
- **The "unchecked" message** reuses `unplaced_why` and the existing "is unchecked: WHY" wording.
- **Docs move with the behavior.** The usage block and the guide's maintenance bullet both say "warns, without failing", or the same in other words, and limit it to open `you: judgment` entries in the questions doc.
- **The hashed "Entry grammar" block and `init`'s output are untouched**, so other repos see no convention change.

### Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | "has no options table" also said of a table with unmarked rows | Minor | `scripts/questions.sh:501` | High |
| 2 | `next-id`'s stderr line has no marker | Minor | `scripts/questions.sh:657` | High |
| 3 | Guide path resolved, command path a fixed string (deliberate) | Informational | `scripts/questions.sh:96-100` | High |
| 4 | Letters accepted, guide shows numbers only | Informational | `scripts/questions.sh:328-331` | High |
| 5 | `next-id` usage text hard to parse | Informational | `scripts/questions.sh:37-38` | Medium |

### Overall Assessment

The change is consistent with the script's command-line conventions and breaks no consumer: no exit status, stdout content, subcommand or file format changes. The two Minor findings are wording fixes on single lines, and the rest are notes. No versioning step is needed. Nothing here blocks the merge.

## Goal-Alignment Note
- Success criterion (restated verbatim): a report saved to /workspace/.worktrees/wt-2026-12-25-owner-entry-table-check/docs/reviews/api-consistency-review-2026-12-25-owner-entry-table-check.md, structured per the api-consistency-reviewer skill.
- Answered: yes, saved with every section the skill requires
- Out of scope: test quality, performance and the deferred items in the override log
- Escalate: nothing
