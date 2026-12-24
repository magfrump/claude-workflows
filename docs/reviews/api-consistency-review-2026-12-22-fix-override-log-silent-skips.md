Commit: d1551d1f

# API Consistency Review — fix/override-log-silent-skips (pass 3)

**Scope:** `git diff main...HEAD` at d1551d1f: the CLI contract of `scripts/override-log-prefilter.py` against `skills/code-review/SKILL.md` Step 3.5, and three record formats
**Date:** 2026-12-22
**Based on:** the merged fact-check summary in the pass's shared block (three replicates at d1551d1f)

### Baseline Conventions

- **Caller contract (Step 3.5).** Run the installed script with `--range` and `--branch`. Exit 0 with a first line starting `# override-log-prefilter:` means use the rows. Any non-zero exit, or another first line, means read the log in full and quote the stderr line in the rubric's `Scan:` line.
- **Errors.** `<script name>: <reason>` on stderr, exit 2, nothing on stdout. `scripts/harness-feedback.py:681-685` and `scripts/canon-instance.py:239-262` use the same prefix and code for usage or input errors.
- **Names.** Module-level patterns are `<NOUN>_RE` (`scripts/harness-feedback.py:48-56`, `scripts/lite-review.py:149,212`).
- **Records.** Decision log rows have 5 cells, override log rows have 6, and failure patterns are one line `FP-NNN date symptom: cause: fix: ref:` with no spaces inside a value and categories from the file's vocabulary.

### Name-Pattern Audit

No new flag, exit code, output field or public function. The new names are module-level constants, record IDs and stderr wordings.

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `DATED_RE`, `HEADER_RE`, `RULE_RE` | constant | `ROW_RE`, `PATH_RE`, `HEADING_RE` | `scripts/override-log-prefilter.py:45-62`, `scripts/harness-feedback.py:48-56` | Consistent |
| `… is not the \|---\| line under the table header` | stderr reason | `… is not a dated table row; read the log in full` | `scripts/override-log-prefilter.py` (`read_rows`) | Consistent: `path:line` then the reason |
| `… may hold a row above the table header`, `… may hold two rows; read the log in full` | stderr reason | the same | the same | Consistent |
| log row `95` | record ID | `93`, `94` | `docs/decisions/log.md` | Consistent, next number |
| `FP-214`, `FP-215` | record ID | `FP-212`, `FP-213` | `docs/failure-patterns.md` | Consistent, next numbers; `fail-open`, `delimiter-handling` and `fail-closed` are in the vocabulary |

### Findings

#### 1. The header promises exit 2 for any line that is not one dated row, but one such line still exits 0

**Severity:** Minor
**Location:** `scripts/override-log-prefilter.py:28-30`
**Move:** 3, trace the consumer contract (documentation drift)
**Confidence:** High (executed)
**Legibility-target:** for-author

Evidence:

```
the header, any later non-blank line that is not one dated row): a stderr line
names the gap; the caller reads the log in full, as on exit 1 (a crash). An
unread table row below `## Entries` is never "no rows" (FP-070, FP-120). Only LF
```

This is the fact-check's "Mostly accurate" claim, seen from the caller's side. `DATED_RE` recognises a second row only by a `YYYY-MM-DD` cell. In a probe, a dated row that matches no rule was joined, by a missing newline, to a row dated `2026-1-5` whose PR ref is this branch. The script exited 0 and printed neither. Step 3.5 falls back only on a non-zero exit or a wrong first line, so the caller cannot learn of the gap. It takes two slips on one line, today's log has none, and main's script gives the same result, so this is not a regression: only the documented contract is wider than the behaviour.

**Recommendation:** Narrow the wording, as already planned: say that a second row on a line is recognised by its `YYYY-MM-DD` date cell, and qualify the "never" sentence to match. No code change is needed.

### What Looks Good

- **Exit codes and streams.** Run against copies of the real log: no rule line, no header, a file ending at the header, an undated line and a missing file each exit 2 with 0 bytes on stdout and one prefixed stderr line that fits the `Scan: full read (<its stderr line>)` form. No arguments and an empty range exit 2; `--help` exits 0.
- **Stdout shape is unchanged.** Summary line, header, separator, then `L<n> <rules> <row>`. The real log exits 0 (360 of 1104 rows for this range) and a CR LF copy exits 0.
- **Compatible for the only caller.** The new refusals use the existing exit 2, which Step 3.5 already handles. No flag or default changed.
- **SKILL.md agrees with itself.** The overview clause (lines 73-74) names the same two fallbacks as Step 3.5 (line 175), and line 1383 points to that step.
- **Records parse.** All 208 failure-pattern entries match the schema; log row 95 has 5 cells; the five new override rows have 6 cells, and their verdict wordings have precedent on main.
- **Tests track the contract.** The changed message is updated in the suite; 14 of 14 cases pass.

### Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---|---|---|---|
| 1 | Header promises exit 2 for any line that is not one dated row; a second row with an odd date passes | Minor | `scripts/override-log-prefilter.py:28-30` | High |

### Overall Assessment

The change is consistent with the script's existing contract and with its caller. It adds refusals through an exit path the caller already handles, keeps the stdout shape, and its records follow their files' formats. The one finding is a header sentence that claims slightly more than the code does, fixable in place by wording. Nothing breaks a consumer.

## Goal-Alignment Note

- Success criterion: a report saved to docs/reviews/api-consistency-review-2026-12-22-fix-override-log-silent-skips.md in the worktree, structured per the skill.
- Answered: yes
- Out of scope: which rows match a diff and how much is printed (the brief); the settled rows C2-C6, not raised again.
- Escalate: nothing
