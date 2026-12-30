# API Consistency Review — fix/questions-script-two-fixes

**Scope:** `git diff main...HEAD` at d19fe28c, less `docs/reviews/`
**Date:** 2026-12-29
**Based on:** the merged k=3 fact-check (stage2.md). C5 to C8 are treated as settled and not raised again.

**Result:** no Breaking, no Inconsistent, 1 Minor (usage wording) and 1 Informational (message wording). Neither affects what `next-id` or `counts` computes.

I ran main's and HEAD's scripts side by side on fixtures and on this repository. Results marked [run] come from that; the rest is from reading. I did not rerun the test suites.

### Baseline Conventions

- **Refusals.** `die() { echo "  ✗ questions.sh: $*" >&2; exit 1; }` prints one stderr line and exits 1. Where a command stops part-way, the message ends with a clause saying what was not done:
  - `cannot read $file; nothing counted` (`counts`)
  - `...; nothing written` (`migrate`)
  - `stopped before reading either file` (`need_lib` calls)
- **Non-plain watching file.** `open` refuses with `die "not a regular file: $WATCHING"` (`scripts/questions.sh:837`). A missing one reads as empty (header).
- **Streams.** The answer goes to stdout, and pointers and warnings go to stderr. `test/scripts/questions-table.bats:129` pins this for `next-id`.
- **Usage text.** It is the header's `# Usage:` block, printed by the fallback case. Each command has a first line, then indented continuation lines, with refusals described inline (`migrate`: "refused, with nothing written, when…").
- **`counts` rows.** Class names are short, lower-case English: `merge`, `re-dispatch`, `real choice`, `walkthrough`, `terminal`, `fyi`. Judgment classes come first and are the only ones with a First option number; the others print `n/a`.
- **Sibling tool.** `scripts/harness-feedback.py next-id` prints one past the highest ID, and exits 1 with no ID for a file that fails its check (`cmd_next_id`, lines 218-223).

### Name-Pattern Audit

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `build go` | `counts` row / class | `real choice`, `re-dispatch`, `merge` | `scripts/questions.sh:959-967`, `:1072` | Consistent: lower-case, two plain words like `real choice`. Matches the skill's term "The owner's go" |
| `approve-*`, `reapprove-*` | recognized slug prefixes | `merge-*`, `stopped-*`, `blocked-*` | `scripts/questions.sh:963-964` | Consistent: same start-of-slug glob, judgment route only. Spellings match `skills/dev-cycle/SKILL.md:1293`, `:1314` |
| `; no ID given` | refusal clause | `; nothing counted`, `; nothing written` | `scripts/questions.sh`, `cmd_counts`, `cmd_migrate` | Consistent |

The diff adds no command, flag, environment variable or exit code. `judged`, `ids` and `files` are private locals.

### Findings

#### 1. The usage text for `build go` does not fit `reapprove-N-STEM`

**Severity:** Minor
**Location:** `scripts/questions.sh:54-56`
**Move:** 3 (consumer contract, documentation drift); builds on fact-check claim 23
**Confidence:** High
**Legibility-target:** for-author

The usage text says: "The `build go` row is the owner's go on a brief before its build starts (a judgment entry, slug approve-STEM or reapprove-N-STEM)". The second slug is for a brief that has already run: "Then a brief that would run again gets a new entry, slug `reapprove-N-STEM` … no further run starts before its own go" (`skills/dev-cycle/SKILL.md:1313-1315`). The brief asks the header to say what the row holds. Someone reading the row's waits for decision-log row 99 could take them as first starts only. The count is right and the slugs are listed correctly, so only the description is narrow.

**Recommendation:** Write "the owner's go on a brief before its build starts, or runs again after a surprise". This is a comment-only change and need not hold the merge.

#### 2. Two `next-id` refusals list every file where sibling messages name one

**Severity:** Informational
**Location:** `scripts/questions.sh:662`, `scripts/questions.sh:665`
**Move:** 4 (error consistency)
**Confidence:** High
**Legibility-target:** for-author

`next-id` says `cannot read one of ${files[*]}; no ID given`, and for a long ID, `correct that heading, in one of ${files[*]}`. `counts` names the one file for the same condition: `cannot read $file; nothing counted`. The impact is small:
- **Unreadable file:** grep's own line comes just before and names it: `grep: …/q/l: Permission denied`. [run]
- **Long ID:** the message quotes the full ID, so a search finds it.

**Recommendation:** None needed. If these lines are touched again, naming the single file would match `counts`.

### What Looks Good

**`next-id`**
- **Success contract unchanged.** An ordinary file gives `Q-004` on old and new, exit 0, with only the ID on stdout and the rules path on stderr. On this repository both give `Q-561`. [run]
- **Refusals follow the script's form.** All three new ones go through `die`: exit 1, empty stdout, stderr starting `  ✗ questions.sh:`. A missing archive gives the same `init` message as before. [run]
- **It no longer succeeds on an unread file.** With an unreadable live file, main printed `Q-001` and exited 0; HEAD prints no ID and exits 1. [run] This matches how `counts` treats an unreadable file (`test/scripts/questions-counts.bats:158`).
- **The watching-file rule now matches `open`.** Both refuse a path that exists but is not a plain file, with the same words. One input is newly refused: `QUESTIONS_WATCHING=/dev/null` gave an ID on main and exits 1 now. [run] `open` and `check` already failed on it, and no caller found in the repository passes it.
- **Usage text covers the new behavior:** malformed and fenced headings count, and both kinds of refusal are stated in the style `migrate` uses.

**`counts`**
- **Columns and other lines are unchanged.** For 2026-12-21 to 2026-12-31, main printed `real choice | 15 | 13 | 10`. HEAD prints `build go | 8 | 5 | 4` and `real choice | 7 | 8 | 6`. The three cells add up, and every other line is identical. [run]
- **First option stays right for each class.** `(( i < judged ))` replaces the list of names. `judged` is taken before owner routes are appended, so `terminal`, `walkthrough` and `fyi` still print `n/a`. [run]
- **Exit codes and refusal messages are untouched by the diff.**

**Consumers**

| Reader | Effect |
|---|---|
| `skills/dev-cycle/SKILL.md:1355` (weekly digest) | Pastes the output whole; the new row appears by itself |
| `skills/dev-cycle/SKILL.md:166`, `guides/owner-questions.md:9`, `workflows/divergent-design.md:301`, `skills/constraints-builder/SKILL.md:105` and `:345` | Tell an agent to run `next-id`; still accurate. The constraints-builder's extracted `docs/working` works as before |
| `scripts/dev-cycle.sh`, `scripts/lib/board-collect.sh`, `scripts/build-loop.sh`, `scripts/health-check.sh`, `scripts/lib/migrations.sh` | Call only `open`, `check`, `archive` or `init`. None calls `next-id` or `counts` |
| `scripts/lib/migrations.sh:86` | Reads the header from `# Entry grammar` to `# Usage:`. The diff changes only text after `# Usage:`, so that extract is the same |
| Hooks | No reader found |
| Watch Q-446 (`docs/working/watching.md:348`) | Reads the merge count only; unchanged |
| Watch Q-498, condition 4 (`docs/working/watching.md:404`) | Needs the new wording when this merges. Settled as C5; the text is in the research doc |
| Closed watch Q-381, condition 4 (`docs/working/watching.md:727`) | Reads `real choice`, but is closed, so no reading is left |
| Decision-log row 99 | Gains what its go-back condition needs: the go's wait on its own row |
| `test/scripts/questions-counts.bats`, `test/scripts/questions-table.bats`, `test/questions-doc.bats`, `test/scripts/build-loop-orchestrator.bats:182` | Match rows by content, or the ID alone; none depends on row position |

**Versioning:** none needed. The row is an addition. The narrower meaning of `real choice` is intended, stated in the usage text, and has one live reader by name (Q-498), already handled.

### Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | Usage text for `build go` does not fit `reapprove-N-STEM` | Minor | `scripts/questions.sh:54-56` | High |
| 2 | Two `next-id` refusals list every file where siblings name one | Informational | `scripts/questions.sh:662`, `:665` | High |

### Overall Assessment

The change is consistent with the script's conventions. The new refusals use its message form, exit code and streams, the watching-file rule now agrees with `open`, and the new row fits the table's naming and columns. I found no script that reads either changed output. The one live reader affected by the narrower `real choice` is Q-498, whose update is already deferred to the dev cycle. Finding 1 is a one-phrase fix in a comment, and finding 2 needs no action.

## Goal-Alignment Note
- Success criterion (restated verbatim): a complete API-consistency review in the skill's format, returned as your final message (not written to a file), that covers the output, exit codes, messages and usage text of `next-id` and `counts` and everything that reads them.
- Answered: all of it. Output, exit codes, messages and usage text of both commands were compared with the script's other commands and with main. Readers were searched for in skills, workflows, guides, hooks, scripts, tests, `docs/working/watching.md` and `docs/decisions/log.md`.
- Out of scope: settled points C5 to C8, `docs/reviews/`, how `parse_entries` separates its fields, and rerunning the test suites.
- Escalate: nothing new. The orchestrator still has to hand over Q-498's new wording at the merge (C5), and decide whether to take finding 1's phrase now or leave it.
