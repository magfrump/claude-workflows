# Security Review — feat/owner-entry-table-check

**Scope:** whole branch, `git diff main...HEAD`
**Date:** 2026-12-25
**Based on:** docs/reviews/code-fact-check-report-2026-12-25-owner-entry-table-check.md
Commit: f33239db

### Trust Boundary Map

```
B1: [questions file in any cloned repo] → [entry_sections / parse_entries (awk), read into bash arrays] → [check's exit status and stderr]
B2: [the script's own location, BASH_SOURCE] → [realpath -m] → [guide path an agent is told to read]
B3: [check's exit status and output] → [board.sh, health-check.sh] → [readable/unreadable verdict, gate result]
```

```
S1: text of questions.md, archive, watching.md — runtime-mutable — UNTRUSTED for exec, subscript evaluation and
                                                  exit-status decisions (the script runs in arbitrary cloned repos)
S2: BASH_SOURCE[0]                             — deploy-time     — trusted as a displayed path: it is the script that is
                                                  already running
S3: OPTION_ROW, FENCE_AWK                      — code-constant   — trusted (all sinks)
```

The diff moves no boundary. It carries one more value from the questions file (S1), an entry's ID keyed to a "no table" mark, into bash, and prints it in a warning. It also prints a path built from the script's own location (S2), not from the project being checked. The warning changes no exit status, so B3 carries the same verdicts as before.

### Findings

#### 1. Every subcommand now needs `realpath`, including the read-only ones

**Severity:** Informational
**Location:** `scripts/questions.sh:100`
**Boundary:** B2
**Move:** Check the error path (#3)
**Confidence:** High (executed)
**Legibility-target:** for-author

**Evidence:**
```
GUIDE="$(realpath -m -- "$(dirname -- "${BASH_SOURCE[0]}")/../guides/owner-questions.md")"
```

The path is computed at load time, under `set -e`, for a line that only `check` and `next-id` print. With `realpath` absent from PATH, `open` printed its entry and exited 0 on main's script; on this branch it stops with `realpath: command not found`, exit 127. A `realpath` without `-m` should fail the same way (not run). This is not an exploitable flaw: it fails closed and names the missing tool, as H2 asks, and writes to the default paths already needed `realpath -m`. The cost is availability on a host without GNU coreutils, for output that is advisory.

**Recommendation:** Optional. Nothing is needed for the container. If other hosts matter, compute the path only where it is printed.

### Guardrail bypasses (move #11)

The diff's one matcher is the advisory table check. All candidates below were run against copies; none is left untested.

| Candidate input | Result | Disposition |
|---|---|---|
| A lone pipe row, `\| [1] footnote \|`, with no options table | no warning, exit 0 | a miss; harmless, since the check is advisory and question quality is out of scope |
| A table indented two spaces | warned | errs toward warning |
| A table row inside a one-line HTML comment | warned | as intended |
| An unclosed HTML comment, or a NUL byte, above the table | reported "unchecked", with the line | fails loudly |
| Two entries with one ID, only the first without a table | the warning prints for both, and the duplicate is refused | exit 1, as the duplicate rule requires |
| A fenced copy of an entry whose real twin has a table | no false warning; duplicate refused | exit 1 |
| A heading with tabs, to forge the reader's `n` row | heading refused as malformed | exit 1 |

### Endorsement Claims

- **Claim:** An entry ID holding `$(...)`, backticks or `x[$(...)]` runs no command when used as the `tableless` subscript or in the warning.
  **Location:** `scripts/questions.sh:425`, `496-503`
  **Evidence:** executed
  **Verified:** `check` on three such payloads in two headings; each was printed as text, the headings were refused, and none of the marker files was created.
  **Not verified:** the same payloads in `watching.md` or the archive, whose `n` rows line 425 drops.
  **Legibility-target:** for-orchestrator-synthesis
  **route: code-fact-check**
- **Claim:** The guide path comes from the script's location, so a repository being checked does not choose the file an agent is sent to.
  **Location:** `scripts/questions.sh:98-100`, `501`, `657`
  **Evidence:** executed
  **Verified:** `next-id` and `check`, run in a scratch repository with its own planted `guides/owner-questions.md`, both named the guide beside the script.
  **Not verified:** that the file exists. A copy of `scripts/` without `guides/` prints a path to nothing.
  **Legibility-target:** for-orchestrator-synthesis
  **route: code-fact-check**
- **Claim:** The new warning leaves `check`'s exit status alone: 0 when it is the only message, 1 when a refusal stands beside it.
  **Location:** `scripts/questions.sh:493-503`
  **Evidence:** executed
  **Verified:** the probes above, and `test/scripts/questions-table.bats` (11 of 11 passed).
  **Not verified:** `board.sh` end to end. `read_main` and `first_refusal` in `scripts/lib/board-collect.sh` were read: they branch on the exit status, then look for the first `✗` line.
  **Legibility-target:** for-orchestrator-synthesis
  **route: code-fact-check**
- **Claim:** `migrate`, the other reader of `entry_sections`, skips the new `n` rows.
  **Location:** `scripts/questions.sh:808-811`
  **Evidence:** executed
  **Verified:** main's script and this branch's wrote identical files from one input with a table-less judgment entry and an agent entry; the loop acts on kind `h` alone.
  **Not verified:** `migrate` on a file the fence reader refuses.
  **Legibility-target:** for-orchestrator-synthesis

### Primitive sweep

Primitive sweep: no dangerous primitives in scope. The diff adds no `eval`, fetch, deserialization or file write. Its two new external calls are `realpath` and `dirname`, each given S2 as its own argument after `--`; the awk pattern passed with `-v` is the constant S3.

### Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| 1 | Every subcommand now needs `realpath` | Informational | B2 | `scripts/questions.sh:100` | High |

### Overall Assessment

The change is safe to merge on security grounds, within the scope each endorsement claim states. It adds advisory output only: no new refusal, no new write, no change to what a gate concludes, and no logic taken from the checked repository, so S1, H1 and H2 are respected. Text from a questions file reaches only an associative-array key and a quoted `echo`. The one finding is an optional portability point and needs no architectural change.

## Goal-Alignment Note
- Success criterion (restated verbatim): a report saved to /workspace/.worktrees/wt-2026-12-25-owner-entry-table-check/docs/reviews/security-review-2026-12-25-owner-entry-table-check.md, structured per the security-reviewer skill.
- Answered: yes, one Informational finding
- Out of scope: question quality, the settled items in the override log, hostile same-uid loops (constraints S1)
- Escalate: nothing
