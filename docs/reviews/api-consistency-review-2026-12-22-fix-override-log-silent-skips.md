Commit: 78a24e95

# API Consistency Review — fix/override-log-silent-skips

**Scope:** `git diff main...HEAD` at 78a24e95: the CLI contract of `scripts/override-log-prefilter.py` against `skills/code-review/SKILL.md` Step 3.5, and three record formats
**Date:** 2026-12-22
**Based on:** the merged fact-check summary in the pass's shared block (`docs/reviews/code-fact-check-report-2026-12-22-fix-override-log-silent-skips.md`)

### Baseline Conventions

- **Exit codes and stderr.** Exit 0 prints a `# override-log-prefilter:` summary, the table header and `L<line> <rules> <row>`. Exit 2 prints nothing on stdout and one line starting `override-log-prefilter: `. `scripts/canon-instance.py:238` and `scripts/harness-feedback.py:681` use the same `<tool>: <reason>` on stderr and `return 2`.
- **Caller.** Step 3.5 (`skills/code-review/SKILL.md:175`) reads the log in full on any non-zero exit or a first line that is not the summary, and copies the stderr line into the rubric's `Scan: full read (...)` line. It parses no message text.
- **Override log.** `## Entries`, a comment, `| Date | PR ref | ... |`, `|---|...|`, then one dated row per line.
- **Decision log.** Five columns, numbered in sequence, source and row links in the last one.
- **Failure patterns.** `- **FP-NNN** date symptom: cause: fix: ref:` with no spaces inside a value; causes and fixes reuse the listed vocabulary.

### Name-Pattern Audit

No new flag, exit code, output field or exported function. The new names are module-level constants and record IDs.

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `HEADER_RE`, `RULE_RE` | constant | `ROW_RE`, `PATH_RE`, `HUNK_RE` | `scripts/override-log-prefilter.py:45-61` | Consistent |
| log row `95` | record ID | rows 92, 93, 94 | `docs/decisions/log.md` | Consistent: next number, five columns |
| `FP-214`, `FP-215` | record ID | `FP-211` to `FP-213` | `docs/failure-patterns.md` | Consistent: sequential, same field order |
| `cause:delimiter-handling`, `cause:fail-open`, `fix:fail-closed` | vocabulary | the same tokens | `docs/failure-patterns.md:60,76,88` | Consistent: all reused |

### Findings

#### The header promises more than exit 0 gives when one line holds two entries

**Severity:** Minor
**Location:** `scripts/override-log-prefilter.py:29-30`
**Move:** Trace the consumer contract (#3)
**Confidence:** High (executed)
**Legibility-target:** for-author

Evidence, the script header:

```
names the gap; the caller reads the log in full, as on exit 1 (a crash). Unread
entries are never "no rows" (FP-070, FP-120). Only LF or CR LF ends a line of
```

A log line that holds two dated entries joined by a form feed is now one row, judged with the first entry's PR ref. In a probe whose second entry names this branch and has no path, this script exits 0 with `0 of 1 rows` and `# no row reaches this diff by any rule`. The cd7435d0 script printed that entry as `L6 branch`. The caller would then record a clean scan for an entry the old script surfaced. The same promise does not cover rows above the first `## Entries` line or prose without a `|` between it and the table (fact-check). The format allows one entry per line and today's log holds none of these, so no current consumer is affected.

**Recommendation:** Either refuse a row in which a second dated cell follows a non-LF separator, or narrow the header sentence to say that each line is judged as one entry.

#### The design doc the script header cites still describes the gap as open

**Severity:** Minor
**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:65` (also `:97`)
**Move:** Trace the consumer contract (#3), documentation drift
**Confidence:** High
**Legibility-target:** for-author

Evidence, line 65 (excerpt, ends inside its line):

```
Known gap (final pass 2026-12-15, rubric A1): any line after the header that starts `|---` is skipped as a separator, and the log is split with `splitlines()`
```

The script's header sends readers to this doc for "Design, measurements, recall check". After this branch the doc states an exit-code contract the script no longer has: a stray `|---` line now exits 2. A reader who checks the contract there gets the old answer.

**Recommendation:** Add to both lines that the gap closed on 2026-12-22, with a link to `docs/working/research-2026-12-22-override-log-silent-skips.md`.

#### A reworded header or a spaced rule line is refused, with a reason that can mislead

**Severity:** Informational
**Location:** `scripts/override-log-prefilter.py:47-48`
**Move:** Verify error consistency (#4)
**Confidence:** High (executed)
**Legibility-target:** for-author

Evidence:

```
HEADER_RE = re.compile(r"\| Date \|[A-Za-z |]*")
RULE_RE = re.compile(r"\|---[-|: ]*")
```

A header column with any other character (`PR/ref`) is reported as `may hold a row above the table header`, though the line is the header itself. A rule line a Markdown formatter spaced out (`| --- | --- |`) is reported as `is not the |---| line under the table header`; the old script refused that one too. Step 3.5 copies the stderr line into the rubric, so its reader sees that reason. Both cases exit 2 and lead to the full read, which is the safe direction, and the current header and rule line pass.

**Recommendation:** None needed now. If the log's columns are ever renamed, change `HEADER_RE` in the same commit.

### What Looks Good

- Every new refusal keeps the exit 2, empty stdout and `override-log-prefilter: ` prefix contract, so Step 3.5 needs no change.
- On the real log the run exits 0 with the summary, header and rows in the documented shape. A log with a header, a rule line and no rows also exits 0 (executed), so a newly created log still works.
- The one reworded message (`may hold a row above the table header`) has no reader outside the test suite, which was updated with it.
- The `SKILL.md` overview clause agrees with Step 3.5. It leaves out the "first line is not the summary" trigger, but defers to that step, which holds the full rule.
- Row 95 and both FP entries follow their files' formats, and both `ref:` documents exist.

### Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---|---|---|---|
| 1 | Header promises more than exit 0 gives when one line holds two entries | Minor | `scripts/override-log-prefilter.py:29-30` | High |
| 2 | Cited design doc still describes the gap as open | Minor | `docs/working/research-2026-12-14-override-log-prefilter.md:65`, `:97` | High |
| 3 | Reworded header or spaced rule line refused with a misleading reason | Informational | `scripts/override-log-prefilter.py:47-48` | High |

### Overall Assessment

The change fits the established contract. It adds refusals without changing the exit codes, the output shape or the caller's fallback, and nothing breaks an existing consumer. The two Minor findings are text that disagrees with behaviour and can be fixed in place. The three records match their files' formats.

## Goal-Alignment Note

- Success criterion: "a report saved to docs/reviews/api-consistency-review-2026-12-22-fix-override-log-silent-skips.md in the worktree, structured per the skill."
- Answered: yes
- Out of scope: which rows match a diff and how much is printed, old log rows, the roadmap and questions files (all excluded by the brief)
- Escalate: nothing
