# Code Fact-Check Report

Commit: 2f6eb18c

**Repository:** claude-workflows (branch `feat/owner-entry-table-check`)
**Scope:** three claims submitted by security-reviewer; no claims harvested from the diff
**Checked:** 2026-12-26 (UTC)
**Total claims checked:** 3
**Summary:** 3 verified, 0 mostly accurate, 0 stale, 0 incorrect, 0 unverifiable

S is `/tmp/claude-1000/s/537453374749/scratchpad/2026-12-25-owner-entry-table-check/sub`. Every command below ran with S as the working directory; each script makes its own temp directory under S and works there. "Main" is main's script at 35ccbc5e.

---

## Submitted Claims

## Claim 27: "Shell syntax in an entry ID (`$(...)`, backticks, `x[$(...)]`) is printed as text and not run when the ID becomes a `tableless` key and part of the warning."

**Submitted by:** security-reviewer
**Location:** `scripts/questions.sh:425`, `scripts/questions.sh:495-501`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `check`, both forms of the new warning, on bash 5.2.15; does not establish other bash versions, or that an ID is safe in other subcommands: `next-id`, in code this branch does not change, does run such an ID (below).
**Legibility-target:** for-orchestrator-synthesis

The ID is used as an associative-array subscript and inside a double-quoted `echo`. Neither expands the value a second time:

```bash
# scripts/questions.sh:425
                    [[ "$file" != "$LIVE" ]] || tableless[$id]="$kind$text"
# scripts/questions.sh:495-496
            if [[ "$status" == OPEN && "$route" == "${ROUTES[0]}" && -n "${tableless[$id]-}" ]]; then
                text="${tableless[$id]#n}"
```
(excerpts end inside `cmd_check()`, which continues to :555 — read)

The array is associative: `local -A sect=() tableless=()` (`scripts/questions.sh:405`).

Twelve IDs were tried, each with a table-less body and with a body the fence reader stops in, so both warnings were reached: 24 runs. They held `$(touch M)`, backticks, `x[$(touch M)]`, `+ x[$(touch M)]`, a closing `]`, both quote characters, `${x:=$(touch M)}`, `\$(touch M) %s \n`, `<(touch M)`, `@` and `*`. In all 24 the warning held the ID literally and no file `M` appeared. `check` exited 1 each time. As a control, the first ID passed to `eval` did create `M`.

**Outside the claim, and older than this branch:** `next-id` evaluates the ID as arithmetic: `printf 'Q-%03d\n' $(( 10#${max:-0} + 1 ))` (`scripts/questions.sh:655`). With the heading `### Q-001 + LIVE[$(touch M)] · a-slug`, `next-id` created `M` and exited 1, on main and on this branch alike. An unset name (`x[...]`) or a bare `$(...)` stops with an error before anything runs. `check` refuses that heading as malformed and does not run it, but nothing makes `check` run before `next-id`.

**Evidence:**
- `bash ./c27.sh`, exit 0, 2026-12-26T02:50:42Z, output `S/c27.log`. First and fifth lines, cut: `[1] rc=1 literal no-marker files=a.md q.md |   ⚠ Q-001 $(touch M) has no options table: ...`; `[5] rc=1 literal no-marker files=a.md q.md |   ⚠ Q-001 x[$(touch M)] has no options table: ...`. Control: `M`.
- `bash ./c27b.sh`, exit 0, 2026-12-26T02:54:05Z, output `S/c27b.log`: `next-id | rc=1 MARKER` and `check | rc=1 no-marker`, the same for both scripts.
- `scripts/questions.sh:347-371`, `scripts/questions.sh:402-555`, `scripts/questions.sh:647-658`

---

## Claim 28: "The repository being checked does not choose the guide path that is printed."

**Submitted by:** security-reviewer
**Location:** `scripts/questions.sh:100`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `check` and `next-id` run from a script outside the checked repository; does not establish that the printed file exists (it does not when `scripts/` stands without `guides/`), and when the script run is the checked repository's own copy, the path is in that repository.
**Legibility-target:** for-orchestrator-synthesis

The path is built from the script's own location, with no use of `$PWD`'s repository or its files:

```bash
# scripts/questions.sh:100
guide() { realpath -m -- "$(dirname -- "${BASH_SOURCE[0]}")/../guides/owner-questions.md"; }
```

The probe checked a repository holding a decoy `guides/owner-questions.md`. `check` and `next-id` agreed in every row, and all exited 0:

| How the script was reached | Path printed (under the temp directory) | File there |
|---|---|---|
| `scripts/` and `guides/` copied together | `full/guides/owner-questions.md` | yes |
| The same, by a relative path from the checked repository | `full/guides/owner-questions.md` | yes |
| Both directories linked into another | `full/guides/owner-questions.md` | yes |
| `scripts/` copied without `guides/` | `only/guides/owner-questions.md` | no |
| A link to `questions.sh` alone, in `bin/` | `guides/owner-questions.md` | no |
| The checked repository's own copy | `repo/guides/owner-questions.md` | yes (the decoy) |

The fourth and fifth rows settle the part the critic left open: `realpath -m` accepts a missing file, so the command prints a path to nothing and says nothing about it. The repo's installers do not produce that layout, since both lists name the two directories: `CLAUDE_HOME_SRC=(global-instructions/CLAUDE.md skills workflows guides patterns hooks scripts)` (`devcontainer-config/install.sh:146`) and `ENTRIES=(skills workflows guides patterns hooks scripts CLAUDE.md)` (`devcontainer-config/link-claude-home.sh:50`). The installers were read, not run.

**Evidence:**
- `bash ./c28.sh`, exit 0, 2026-12-26T02:50:48Z, output `S/c28.log`. Among its lines: `scripts+guides | check | rc=0 | full/guides/owner-questions.md | exists | outside-checked-repo`; `scripts without guides | check | rc=0 | only/guides/owner-questions.md | MISSING | outside-checked-repo`; `the checked repo's own copy | check | rc=0 | repo/guides/owner-questions.md | exists | IN-CHECKED-REPO`.
- `scripts/questions.sh:100`, `devcontainer-config/install.sh:146`, `devcontainer-config/link-claude-home.sh:50`

---

## Claim 29: "With a writable stderr, the new warning leaves `check`'s exit status as main's script gives it."

**Submitted by:** security-reviewer
**Location:** `scripts/questions.sh:493-502`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers 482 inputs, `board.sh`'s listing end to end, and `health-check.sh`'s `main()` with its other checks stubbed; does not establish the status when stderr cannot be written (the critic's own finding: it differs), `board.sh`'s `answer` and `html` commands, or a full health check.
**Legibility-target:** for-orchestrator-synthesis

The new block only assigns `text` and echoes; unlike the refusals around it, it has no `rc=1`:

```bash
# scripts/questions.sh:495-502
            if [[ "$status" == OPEN && "$route" == "${ROUTES[0]}" && -n "${tableless[$id]-}" ]]; then
                text="${tableless[$id]#n}"
                if [[ -n "$text" ]]; then
                    echo "  ⚠ $id: whether it has an options table is unchecked: $(unplaced_why "$text"); the format: $(guide)" >&2
                else
                    echo "  ⚠ $id has no options table: no row outside a code fence starts like '| **[1] name**'. A question with no options to weigh goes to 'you: terminal' instead. The format: $(guide)" >&2
                fi
            fi
```
(excerpt ends :502; enclosing `cmd_check()` continues to :555 — read; it ends with `return $rc` at :554)

- **Grid.** 450 one-entry files: five routes, three statuses, three dates, two section headings and five bodies. No status differed. This branch warned on 24, of which 12 exit 0 and 12 exit 1 on both scripts.
- **History.** 32 committed versions of this repo's own questions files, sampled from main's log. No status differed (all 0), and two drew the warning.
- **`board.sh`.** Main's tree and this branch's gave the same output and status for a repository with a table-less entry (0), one with a table (0), and one with a table-less entry and a bad date (1). In the last, the board named the refusal, not the warning.
- **`health-check.sh`.** `main()` was run with `take_lock` and every check but `check_questions_doc` replaced by an empty function. Statuses matched in the same three cases (0, 0, 1), and this branch's output held the warning in the first and third.

**Evidence:**
- `bash ./c29.sh`, exit 0, 2026-12-26T02:50:50Z, output `S/c29.log`. Its totals: `grid: inputs=450 differ=0 warned=24`; `history: inputs=32 differ=0 warned=2`; `board output identical: tableless` (and the same for `with-table` and `tableless-and-refused`); `health-check main() | tableless | head | exit 0 | warned: 1 | All checks passed.`; `health-check main() | tableless-and-refused | head | exit 1 | warned: 1 | Some checks failed.`
- `scripts/questions.sh:402-555`, `scripts/lib/board-collect.sh:72-92`, `scripts/health-check.sh:1258-1272`

---

## Claims Requiring Attention

### Incorrect
None.

### Stale
None.

### Mostly Accurate
None.

### Unverifiable
None.

## Goal-Alignment Note
- Success criterion (restated verbatim): a report saved to /workspace/.worktrees/wt-2026-12-25-owner-entry-table-check/docs/reviews/code-fact-check-submitted-claims-2026-12-25-owner-entry-table-check.md, whose verdicts stand under one `## Submitted Claims` heading, numbered from 27, with a `Commit: 2f6eb18c` line at the top.
- Answered: yes, three verdicts, all Verified within their scopes
- Out of scope: a full health check run
- Escalate: `next-id` runs a command placed in an entry ID (`scripts/questions.sh:655`); it does so on main too, so this branch did not cause it
