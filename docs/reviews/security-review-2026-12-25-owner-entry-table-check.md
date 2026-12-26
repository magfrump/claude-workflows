# Security Review — feat/owner-entry-table-check

**Scope:** whole branch, `git diff main...HEAD`
**Date:** 2026-12-25
**Based on:** docs/reviews/code-fact-check-report-r{1,2,3}-2026-12-25-owner-entry-table-check.md (as summarized in the review brief)
Commit: a9a4feaf

### Trust Boundary Map

```
B1: [questions files of any cloned repo]  → [entry_sections / parse_entries (awk)]  → [bash array keys, check's stderr]
B2: [the script's own location]           → [guide(): dirname, realpath -m]          → [path an agent is told to read]
B3: [check / next-id exit status, output] → [board.sh, health-check.sh, agents]      → [gate verdict, next ID]
```

```
S1: text of questions.md, archive, watching.md — runtime-mutable — UNTRUSTED for exec, subscript evaluation and
                                                  exit-status decisions (the script runs in arbitrary cloned repos)
S2: BASH_SOURCE[0]                             — deploy-time     — trusted for path display: it names the script
                                                  already running
S3: OPTION_ROW, FENCE_AWK                      — code-constant   — trusted (all sinks)
```

No boundary is added, moved or removed. One more value derived from S1 (an entry's ID, marked "no table seen") enters bash as an associative-array key and is printed in a warning. The guide path comes from S2, not from the repository being checked.

### Findings

#### 1. `next-id` now exits 1 when its stderr cannot be written, after printing a valid ID

**Severity:** Informational
**Location:** `scripts/questions.sh:657`
**Boundary:** B3
**Move:** Check the error path (#3)
**Confidence:** High (executed)
**Legibility-target:** for-author

**Evidence:**
```
    printf 'Q-%03d\n' $(( 10#${max:-0} + 1 ))
    echo "  → the rules for entries: $(guide)" >&2
```

The pointer line is the function's last command, so its write status becomes the command's status. With stderr closed (`2>&-`), this branch printed `Q-002` and exited 1, where main's script exited 0; with stderr on `/dev/full` this branch also exited 1. No attacker gains anything: the ID is right and the failure is in the refusing direction. The effect is limited to a caller that closes stderr and trusts the status. The research doc's search found no script that calls `next-id`. The normal `2>/dev/null` is not affected.

**Recommendation:** Optional. Append `|| true` to the pointer line if advisory output should never decide the status.

### Guardrail bypasses (move #11)

The one matcher added is the advisory table check. Every candidate was run on copies.

| Candidate input | Result | Disposition |
|---|---|---|
| Lone row `\| [1] footnote \|`, no real table | no warning, exit 0 | known miss, accepted in the override log |
| Table indented two spaces | warned, exit 0 | errs toward warning |
| Row `\| 1 \| keep \|`, no brackets | warned, exit 0 | as the format asks |
| Unclosed HTML comment above the table | reported "unchecked", naming the line | loud, as H2 asks |
| Two entries with one ID, only the first without a table | warning printed for both; duplicate refused | exit 1 |
| Fenced copy without a table beside a real entry with one | no false warning; duplicate refused | exit 1 |
| Tabs in the heading, to forge an `n` row | heading refused as malformed | exit 1 |

### Endorsement Claims

- **Claim:** Shell syntax in an entry ID (`$(...)`, backticks, `x[$(...)]`) is printed as text and not run when the ID is a `tableless` key or part of the warning.
  **Location:** `scripts/questions.sh:425`, `496-502`
  **Evidence:** executed
  **Verified:** `check` on such IDs in the live file, the watching file and the archive; the headings were refused and no marker file was created.
  **Not verified:** bash versions other than the container's.
  **Legibility-target:** for-orchestrator-synthesis
  **route: code-fact-check**
- **Claim:** A repository being checked does not choose the guide path that is printed.
  **Location:** `scripts/questions.sh:100`, `501`, `657`
  **Evidence:** executed
  **Verified:** `check` and `next-id`, run inside a scratch repository holding its own `guides/owner-questions.md`, both named the guide beside the script.
  **Not verified:** that the named file exists; a copy of `scripts/` without `guides/` prints a path to nothing.
  **Legibility-target:** for-orchestrator-synthesis
  **route: code-fact-check**
- **Claim:** The new warning does not change `check`'s exit status.
  **Location:** `scripts/questions.sh:493-503`
  **Evidence:** executed
  **Verified:** main's script and this branch's gave the same status on the ten inputs where both were run (exit 0 or 1), and `test/scripts/questions-table.bats` passed, 11 of 11.
  **Not verified:** `board.sh` and `health-check.sh` end to end. Their callers were read: both branch on the exit status, and `first_refusal` looks for `✗`, not `⚠`.
  **Legibility-target:** for-orchestrator-synthesis
  **route: code-fact-check**
- **Claim:** With `realpath` missing, `check` and `next-id` still finish with their usual status; the shell names the missing tool and the path is left blank.
  **Location:** `scripts/questions.sh:100`
  **Evidence:** executed
  **Verified:** `next-id`, `check` and `open` under a PATH without `realpath`: all exited 0, and `open` printed no error.
  **Not verified:** a `realpath` that exists but lacks `-m`.
  **Legibility-target:** for-orchestrator-synthesis
- **Claim:** `migrate`, the other reader of `entry_sections`, writes the same files as before when an entry has no table.
  **Location:** `scripts/questions.sh:808-811`
  **Evidence:** executed
  **Verified:** main's script and this branch's gave identical output files from one input holding a table-less judgment entry and an agent entry.
  **Not verified:** `migrate` on a file the fence reader refuses.
  **Legibility-target:** for-orchestrator-synthesis

### Primitive sweep

Primitive sweep: no dangerous primitives in scope. The diff adds no `eval`, fetch, deserialization or file write. The new external calls, `dirname` and `realpath`, take S2 as an argument after `--`; the pattern given to awk with `-v` is the constant S3.

### Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| 1 | `next-id` exits 1 when stderr cannot be written | Informational | B3 | `scripts/questions.sh:657` | High |

### Overall Assessment

Safe to merge on security grounds, within the scope each endorsement claim states. The change adds advisory output: no new refusal, no new write, and no change to what `check` concludes in the inputs run. Its logic and the guide path come from the script's own copy, not from the checked repository (H1); input the fence reader refuses is reported as unchecked, not as clean (H2); and it adds no restriction (S1). The single finding is an optional one-line fix, not an architectural problem.

## Goal-Alignment Note
- Success criterion (restated verbatim): a report saved to /workspace/.worktrees/wt-2026-12-25-owner-entry-table-check/docs/reviews/security-review-2026-12-25-owner-entry-table-check.md, structured per the security-reviewer skill.
- Answered: yes, one Informational finding
- Out of scope: question quality, the settled items in the override log, hostile same-uid loops (constraints S1)
- Escalate: nothing
