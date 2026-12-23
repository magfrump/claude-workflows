Commit: d1551d1f

# Security Review — fix/override-log-silent-skips (pass 3)

**Scope:** `git diff main...HEAD` at d1551d1f, less the loop's own records under `docs/reviews/`
**Date:** 2026-12-22
**Based on:** the merged fact-check summary (three replicates at d1551d1f) in the shared brief

## Trust Boundary Map

```
B1: [override log, hand- and agent-written] → [read_rows: split on LF, refuse unreadable lines] → [rows matched against the diff]
B2: [--range / --branch / --log, diff text]  → [argparse, range check, git argv lists]          → [git, diff_facts]
B3: [printed rows, exit code, stderr]        → [Step 3.5: printed rows, or a full read]        → [reviewer's context]
```

```
S1: override log text     — runtime-mutable — UNTRUSTED for "every row was considered"; reaches no exec, fetch or path sink
S2: --range, --branch     — request-time    — UNTRUSTED for exec: argv elements only, "-" prefix refused, "--" follows the range
S3: --log                 — request-time    — trusted for a read: the caller already has the same file access
S4: git diff and names    — request-time    — UNTRUSTED; used for matching only
```

The diff changes B1 only. The property at stake is constraint H2: log text the script did not read must not be reported as "no rows". A failure costs a reviewer sight of an earlier decision; it grants no access. B2 and B3 are unchanged in code; `skills/code-review/SKILL.md` now names B3's fallback in its overview too.

## Findings

#### A second row whose date is oddly written, joined to a dated row, is still hidden

**Severity:** Informational
**Location:** `scripts/override-log-prefilter.py:46` and `:155-156`; claim at `:26-30`
**Boundary:** B1
**Move:** 11 (enumerate bypasses for every guardrail)
**Confidence:** High (executed)
**Legibility-target:** for-author

Evidence:

```python
DATED_RE = re.compile(r"\|\s*\d{4}-\d\d-\d\d\s*(?=\|)")  # a date cell anywhere on a line
```
```python
            if len(DATED_RE.findall(line)) > 1:  # judged as one row, it would hide the second
                raise PrefilterError(f"{log_path}:{i + 1} may hold two rows; read the log in full")
```

The two-row check recognises a second row only by a `YYYY-MM-DD` cell. A log line holding a row for PR ref `other`, then `| 2026-1-2 | <the branch under review> | ...` with no newline between them, gave `0 of 1 rows`, `# no row reaches this diff by any rule` and exit 0; the same second row, dated properly and on its own line, was printed by the `branch` rule. So the header's "any later non-blank line that is not one dated row" and "An unread table row below `## Entries` is never 'no rows'" are slightly too strong. It takes two honest slips on one line (a missing newline and a malformed date), the fact-check reports no such line in today's log, and the effect is a missed earlier decision, not a security breach, hence Informational. This is the fact-check's "Mostly accurate" item, confirmed end to end, not a second defect.

**Recommendation:** Narrow the header's wording, as planned: a second row on a line is recognised by its `YYYY-MM-DD` cell. No code change is needed for security.

## Endorsement Claims

- **Claim:** `read_rows` refused each of these logs: a row behind a vertical tab above the header, behind U+0085 on the header line, or behind `\x1c` on the rule line; two dated rows on one line, including one dated with a no-break space and a tab; an indented row; a row after a BOM; a zero-width-space line; a stray `|---|`; a second table; trailing prose; a lone-CR log; a log that is not UTF-8.
  **Location:** `scripts/override-log-prefilter.py:130-160`
  **Evidence:** executed
  **Verified:** 15 refusals (these 13 kinds, a table with no rule line, and a row under the first of two headings) from a probe calling `read_rows` on 23 built logs.
  **Not verified:** Step 3.5's agent actually taking the full read after a refusal.
  **route: code-fact-check**
- **Claim:** The branch's suite passes, and the script exits 0 with empty stderr on the real log for `main...HEAD`.
  **Location:** `test/scripts/override-log-prefilter.bats`; `scripts/override-log-prefilter.py:185-234`
  **Evidence:** executed
  **Verified:** 14 of 14 cases; `360 of 1104 rows`.
  **Not verified:** the suite under OS confinement; it ran through `scripts/run-tests.sh`.
  **route: code-fact-check**
- **Claim:** `--range '--output=x..y'` and `--range 'main..$(touch pwned)'` exit 2, and the second creates no file.
  **Location:** `scripts/override-log-prefilter.py:69-78`, `:198-213`
  **Evidence:** executed
  **Verified:** both runs. The first is stopped by argparse, before the script's own `-` check.
  **Not verified:** how the calling agent quotes a branch name in its own shell.
- **Claim:** Decision log row 95 matches the code it describes on two points: `cc-isolated.sh` lists both files as host tools, and `GATE_CODE` matches both.
  **Location:** `docs/decisions/log.md:118`
  **Evidence:** read-static
  **Verified:** `devcontainer-config/cc-isolated.sh:217-218` and the `GATE_CODE` line of `scripts/lib/dev-cycle-read.sh`.
  **Not verified:** the live-verify hook's behaviour for these files.

The two-row check itself is not endorsed as complete: see the finding.

## Primitive sweep

```
Primitive: process exec and file open in scripts/override-log-prefilter.py
```

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `:72` `subprocess.run(["git", *args])` | S2 | list argv, no shell; `-` prefix refused; `--` after the range | cleared — unchanged by this diff |
| `:133` `open(log_path)` | S3 | read-only; `OSError` and `UnicodeDecodeError` refuse | cleared — the diff changes only `newline=""` |

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| 1 | A second, oddly dated row joined to a dated row is still hidden | Informational | B1 | `scripts/override-log-prefilter.py:155-156` | High |

## Overall Assessment

The change narrows a fail-open reader and adds no new input, sink or privilege. No finding is above Informational; the one listed is already known from the fact-check and is closed by the planned wording change. A dated row above `## Entries` is also skipped with exit 0 (probed again here); it is settled as C5 in the override log and is not raised. There are no other findings within the code paths read; endorsement claims are pending execution verification.

## Goal-Alignment Note

- **Success criterion:** "a report saved to docs/reviews/security-review-2026-12-22-fix-override-log-silent-skips.md in the worktree, structured per the skill."
- **Answered:** yes
- **Out of scope:** which rows match a diff and how much is printed (the brief); settled rows C2-C6
- **Escalate:** nothing
