Commit: 78a24e95

# Security Review — fix/override-log-silent-skips

**Scope:** branch diff, `git diff main...HEAD` at 78a24e95
**Date:** 2026-12-22
**Based on:** the merged fact-check summary of three replicates at 78a24e95

## Trust Boundary Map

```
B1: [override-log.md: rows appended by agents and people] → [read_rows() line, header and row checks] → [rows tagged, "N of M rows", exit 0]
B2: [reviewed branch: changed paths and diff text]        → [git argv lists, diff_facts()]            → [match facts used to keep or drop rows]
B3: [pre-filter exit status and stdout]                   → [SKILL.md Step 3.5 fallback rule]         → [overrides the review considers]
```

| Source | Mutability | Trust, per sink class |
|---|---|---|
| S1: `docs/reviews/override-log.md` | runtime-mutable (any session appends) | UNTRUSTED for the completeness claim (a malformed line must refuse, H2); reaches no exec, path or fetch sink |
| S2: diff text and file names of the range | runtime-mutable (the reviewed branch) | UNTRUSTED for matching; reaches no exec or path sink (string comparison only) |
| S3: `--range`, `--log`, `--branch` | invocation-time, set by the reviewing agent | trusted as a file path to read; UNTRUSTED as a git argument (a leading `-` is refused) |
| S4: `HEADER_RE`, `RULE_RE`, `ROW_RE` | code constants | trusted (all sinks) |

The branch changes B1 only, plus one sentence of B3's prose. It adds no input, process, file write or privilege. The
security-relevant property is H2: exit 0 must not hide a log entry. A hidden entry makes a review miss an earlier human
decision; it grants no access and passes no gate by itself.

## Findings

#### 1. A log line holding two entries is judged as one, so the second can be dropped with exit 0

**Severity:** Low
**Location:** `scripts/override-log-prefilter.py:150-154`
**Boundary:** B1
**Move:** 11 (enumerate bypasses for every guardrail)
**Confidence:** High on the mechanism (executed); Low that it occurs (0 rows of today's log)
**Legibility-target:** for-author

Evidence:

```
        elif line.strip() and i != rule:
            if not ROW_RE.match(line):  # a row it cannot date, it might drop wrongly
                raise PrefilterError(
                    f"{log_path}:{i + 1} is not a dated table row; read the log in full")
            rows.append((i + 1, line))
```

`ROW_RE` checks only the start of the line. If two rows stand on one line, the `branch` rule reads the first row's PR ref,
and the `nopath` rule is off as soon as the first row names a path. A second entry that only those rules would reach is then
not printed. Executed with a first row naming `far/away.md` and a second row for the branch under review: the output is
`0 of 1 rows` and `# no row reaches this diff by any rule`, at exit 0.

The honest slip that produces it is an append to a log whose last line has no newline, giving a line that holds
`... || 2026-...`. The script at cd7435d0 has that same gap. For a form feed, a lone `\r` or U+2028 between the two rows the
gap is new here: the old script split there and printed the second row (executed on both). The `path`, `subsystem`,
`mention`, `ident` and `commit` rules still see the whole line, so most joined rows still print.

Rated Low, not Medium: no access or gate decision depends on the row, no outside party gains from it, and the log holds no
such line. It is still an H2 gap in the class this branch sets out to close.

**Recommendation:** Refuse a row line that holds a second dated cell, for example when
`len(re.findall(r"\|\s*\d{4}-\d\d-\d\d\s*\|", line)) != 1`. On today's log this refuses nothing: every row has exactly one
(executed). Add a case for a missing newline and one for a form feed.

#### 2. Entries above the `## Entries` heading, and prose without `|` above the table, are ignored without notice

**Severity:** Informational
**Location:** `scripts/override-log-prefilter.py:136-148`
**Boundary:** B1
**Move:** 11 (enumerate bypasses for every guardrail)
**Confidence:** High (executed)
**Legibility-target:** for-author

Evidence:

```
    if "## Entries" not in lines:
        raise PrefilterError(f"no '## Entries' heading in {log_path}")
    rows, header, rule = [], None, None
    for i in range(lines.index("## Entries") + 1, len(lines)):
```

A dated row placed above the heading is not read, and the script exits 0. The old script did the same. The text above the
heading is the file's documentation, which may hold example rows, so skipping it is by design; today its
only table lines are the eight of the documentation's own table, none of them a dated row. Prose without `|` between the heading and the table is not an entry in the log's format.

**Recommendation:** No change needed. If finding 1 is fixed, the same check could refuse a line above the heading that
matches `ROW_RE`; that is optional.

## Endorsement Claims

- **Claim:** Text behind an in-line form feed, lone `\r` or U+2028 on the header line, on the `|---` line or above the table makes the script exit 2.
  **Location:** `scripts/override-log-prefilter.py:139-149`
  **Evidence:** executed
  **Verified:** bats cases 11 and 12 (13 of 13 pass), covering all three separators above the table and on the header line, and the form feed on the `|---` line.
  **Not verified:** a `\r` or U+2028 on the `|---` line followed by a row; only the form feed was run there.
  **route: code-fact-check**
- **Claim:** An indented row, a row behind a leading form feed, a zero-width-space line, a conflict marker and a later heading each make the script refuse.
  **Location:** `scripts/override-log-prefilter.py:150-153`
  **Evidence:** executed
  **Verified:** `read_rows()` called on one scratch log per input; each raised `PrefilterError` naming the line.
  **Not verified:** the exit status for these five through `main()`; its handler for `PrefilterError` was read, not run on them.
- **Claim:** The refusal path returns 2 before anything is written to stdout.
  **Location:** `scripts/override-log-prefilter.py:195-219`
  **Evidence:** read-static
  **Verified:** `main()` read whole; its first `print` to stdout stands after the `try` block that calls `read_rows()`.
  **Not verified:** how a reviewing agent follows Step 3.5's fallback when it sees exit 2.

The guard against joined and misplaced rows is not endorsed: see findings 1 and 2.

## Primitive sweep

Primitive: process exec and file open in `scripts/override-log-prefilter.py`

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `git()`, `subprocess.run(["git", *args], ...)` | S3 | argv list, no shell; a range starting `-` is refused; `--` follows the range | cleared, unchanged by this diff |
| `read_rows()`, `open(log_path, ...)` | S3 (path), S1 (content) | read-only, strict UTF-8 | cleared; content handling is finding 1 |

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---|---|---|---|---|
| 1 | Two entries on one log line are judged as one | Low | B1 | `scripts/override-log-prefilter.py:150-154` | High (mechanism), Low (occurrence) |
| 2 | Rows above `## Entries` are ignored without notice | Informational | B1 | `scripts/override-log-prefilter.py:136-148` | High |

## Overall Assessment

The change narrows what the script accepts and adds no attack surface. No Critical, High or Medium finding, and no
escalation pattern matched. The most useful fix is finding 1: one check closes the remaining way an appended entry goes
unread at exit 0, at no cost on today's log. It can be fixed in place. Apart from the two findings above, there are no findings within
the code paths read; endorsement claims are pending execution verification.

## Goal-Alignment Note

- Success criterion: a report saved to docs/reviews/security-review-2026-12-22-fix-override-log-silent-skips.md in the worktree, structured per the skill.
- Answered: yes
- Out of scope: which rows match a diff and how much is printed (excluded by the brief); a deliberately planted log line (constraints S1).
- Escalate: nothing
