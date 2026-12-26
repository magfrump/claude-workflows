# Security Review — feat/owner-entry-table-check

**Scope:** whole branch, `git diff main...HEAD`
**Date:** 2026-12-25
**Based on:** docs/reviews/code-fact-check-report-r{1,2,3}-2026-12-25-owner-entry-table-check.md (as summarized in the review brief)
Commit: 2f6eb18c

### Trust Boundary Map

```
B1: [questions files of the repo being checked] → [entry_sections / parse_entries (awk)] → [bash array keys, warning text on stderr]
B2: [the script's own location]                 → [guide(): dirname, realpath -m]        → [path a session is told to read]
B3: [check / next-id status and output]         → [board-collect.sh, health-check.sh]    → [gate verdict, next ID]
```

```
S1: text of questions.md, archive, watching.md — runtime-mutable — UNTRUSTED for exec, for evaluation as a
                                                  subscript and for exit-status decisions; the script runs in
                                                  any project
S2: BASH_SOURCE[0]                             — deploy-time     — trusted for path display: it names the script
                                                  already running
S3: OPTION_ROW, FENCE_AWK                      — code-constant   — trusted (all sinks)
S4: state of the caller's stderr               — request-time    — untrusted for exit-status decisions
```

No boundary is added, moved or removed. The diff carries one more value derived from S1 (an entry's ID, marked "no table seen") into an associative-array key and a warning. The printed guide path comes from S2, not from the repository being checked.

### Findings

#### 1. The new warning makes `check` exit 1 when stderr cannot be written

**Severity:** Informational
**Location:** `scripts/questions.sh:498`, `scripts/questions.sh:500`
**Boundary:** B3
**Move:** Check the error path (#3)
**Confidence:** High (executed)
**Legibility-target:** for-author

**Evidence:**
```
                    echo "  ⚠ $id: whether it has an options table is unchecked: $(unplaced_why "$text"); the format: $(guide)" >&2
```
```
                    echo "  ⚠ $id has no options table: no row outside a code fence starts like '| **[1] name**'. A question with no options to weigh goes to 'you: terminal' instead. The format: $(guide)" >&2
```

The script runs under `set -e`, so a warning that cannot be written ends `check` there. On one valid file whose only entry has no table, with stderr closed (`2>&-`) or on `/dev/full`, main's script printed its `✓` line and exited 0; this branch printed nothing and exited 1. The usage text says the warning "never fails", and `next-id`'s new line already has `|| true` for this case. It is not exploitable: the failure is in the refusing direction, main's older `⚠` lines do the same (an old `agent` entry with stderr closed exits 1 on main), and both scripted callers capture stderr with `2>&1`. `2>/dev/null` is not affected.

**Recommendation:** Optional. Append `|| true` to these two lines, as at line 657, or leave them consistent with the older warnings.

### Guardrail bypasses (move #11)

The one matcher added is the advisory table check. Every candidate was run on scratch copies, on main's script and on this branch's.

| Candidate input | Result on this branch | Exit, main / branch |
|---|---|---|
| Option row indented two spaces | warned: errs toward warning | 0 / 0 |
| Row `\| 1 \| a \|`, no brackets | warned, as the format asks | 0 / 0 |
| Option row inside a one-line HTML comment | warned: not taken for a table | 0 / 0 |
| HTML comment left open above the table | "unchecked", naming the line | 0 / 0 |
| NUL byte above the table | "unchecked", naming the line | 0 / 0 |
| Option row ending in CRLF | accepted as a table | 0 / 0 |
| Table under a `####` heading in the entry | accepted as a table | 0 / 0 |
| Fence never closed in a later entry | earlier entry warned, that entry "unchecked" | 1 / 1 |
| One ID used twice, one copy with a table | warning printed for both copies; duplicate refused | 1 / 1 |
| Tabs in a heading, to forge an `n` record | refused, no table warning | 1 / 1 |
| Invalid UTF-8 in the entry | warned; the file is refused | 1 / 1 |

A lone `| [1] footnote |` row silences the warning: accepted in the override log, not re-raised.

### Endorsement Claims

- **Claim:** Shell syntax in an entry ID (`$(...)`, backticks, `x[$(...)]`) is printed as text and not run when the ID becomes a `tableless` key and part of the warning.
  **Location:** `scripts/questions.sh:425`, `scripts/questions.sh:495-501`
  **Evidence:** executed
  **Verified:** `check` on a live file with such an ID printed the ID literally in the new warning, refused the heading, and created no marker file.
  **Not verified:** bash versions other than the container's.
  **Legibility-target:** for-orchestrator-synthesis
  **route: code-fact-check**
- **Claim:** The repository being checked does not choose the guide path that is printed.
  **Location:** `scripts/questions.sh:100`
  **Evidence:** executed
  **Verified:** `check` and `next-id`, run in a scratch repository with its own `guides/owner-questions.md`, both named the guide beside the script.
  **Not verified:** that the named file exists when `scripts/` is copied without `guides/`.
  **Legibility-target:** for-orchestrator-synthesis
  **route: code-fact-check**
- **Claim:** With a writable stderr, the new warning leaves `check`'s exit status as main's script gives it.
  **Location:** `scripts/questions.sh:493-502`
  **Evidence:** executed
  **Verified:** equal statuses on the 16 inputs compared (11 exit 0 or 1 cases in the table above, plus table-less, plain table, two shell-syntax IDs and the duplicate in reverse order); `test/scripts/questions-table.bats` passed, 11 of 11.
  **Not verified:** `board.sh` and `health-check.sh` end to end; their calls were read, and both branch on the exit status.
  **Legibility-target:** for-orchestrator-synthesis
  **route: code-fact-check**
- **Claim:** `next-id` prints the ID and exits 0 with stderr closed, full or sent to `/dev/null`.
  **Location:** `scripts/questions.sh:655-657`
  **Evidence:** executed
  **Verified:** all three, each printing `Q-002`.
  **Not verified:** a pipe whose reader has left; the fact-check reports exit 141 there, after the ID is out.
  **Legibility-target:** for-orchestrator-synthesis
- **Claim:** `migrate`, the other reader of `entry_sections`, is unaffected by the new record kind on an input with a table-less entry.
  **Location:** `scripts/questions.sh:808-811`
  **Evidence:** executed
  **Verified:** main's script and this branch's gave the same status, output and four result files from one table-less judgment entry plus one agent entry.
  **Not verified:** `migrate` on a file the fence reader refuses.
  **Legibility-target:** for-orchestrator-synthesis
- **Claim:** Without `realpath` on the PATH, `check` and `next-id` still exit 0 on a valid file; the shell names the missing tool and the path is blank.
  **Location:** `scripts/questions.sh:100`
  **Evidence:** executed
  **Verified:** both commands under a PATH holding the script's other tools.
  **Not verified:** a `realpath` that lacks `-m`.
  **Legibility-target:** for-orchestrator-synthesis

### Primitive sweep

Primitive sweep: no dangerous primitives in scope. The diff adds no `eval`, fetch, deserialization or file write. `dirname` and `realpath` take S2 as an argument after `--`, and the pattern given to awk with `-v` is the constant S3.

### Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| 1 | `check` exits 1 when the new warning cannot be written to stderr | Informational | B3 | `scripts/questions.sh:498`, `:500` | High |

### Overall Assessment

Safe to merge on security grounds, within the scope each endorsement claim states. The change adds advisory output and no write or new refusal. Its logic and the guide path come from the script's own copy, not from the checked repository (H1); a table the fence reader could not look for is reported as unchecked, not as present (H2); and it adds no restriction (S1). The one finding is an optional fix in place, not an architectural problem.

## Goal-Alignment Note
- Success criterion (restated verbatim): a report saved to /workspace/.worktrees/wt-2026-12-25-owner-entry-table-check/docs/reviews/security-review-2026-12-25-owner-entry-table-check.md, structured per the security-reviewer skill.
- Answered: yes, one Informational finding
- Out of scope: question quality, the settled items in the override log, a deliberately hostile same-uid loop (constraints S1)
- Escalate: nothing
