# Security Review — fix/questions-script-two-fixes

**Scope:** `git diff main...HEAD` (scripts/questions.sh, two bats files, two docs)
**Date:** 2026-12-29
**Based on:** the fact-check results in shared1b.md. Threat model: S1, H1 and H2 in docs/constraints.md.

Commit: 7c65e7f9

## Trust Boundary Map

```
B1: [heading text in questions.md / archive / watching.md] → [grep -o '…Q-[0-9]+', sed, 18-digit cap] → [bash $(( )) in cmd_next_id]   (moved: raw text used to reach the arithmetic)
B2: [file state: missing, unreadable, not a plain file]    → [require_files, -f test, grep exit status] → [an ID printed, or a refusal]
B3: [entry route and slug]                                 → [cmd_counts validation, ask_class]         → [array key, arithmetic, table row]
```

| Label | Source | Mutability | Trust per sink class |
|---|---|---|---|
| S1 | Heading text in the three files | runtime-mutable | UNTRUSTED for arithmetic and exec. The script's header calls these files attacker-authored input in cloned repos. Untrusted for ID uniqueness too. |
| S2 | Existence, type and mode of the three files | runtime-mutable | UNTRUSTED for "is this ID free"; irrelevant to exec |
| S3 | Slug and route of an entry | runtime-mutable | UNTRUSTED for arithmetic, subscript and exec; only selects a fixed class name |
| S4 | `QUESTIONS_*` environment paths | set by the operator per run | trusted (operator's choice); passed as argv after `--` in the new grep |
| S5 | `ROUTES`, `classes`, `judged` | code-constant | trusted (all sinks) |

The change closes a real command-execution path. Heading text in a cloned or edited repo used to reach `$(( ))`, which expands a command substitution inside a subscript. Now only a digit string of at most 18 characters crosses B1. The `counts` change adds a constant row name and no new sink.

## Findings

#### 1. `next-id` ignores a `watching.md` that exists but is not a plain file

**Severity:** Low
**Location:** `scripts/questions.sh:657`
**Boundary:** B2
**Move:** 3 (error path), 11 (bypasses)
**Confidence:** High on the behaviour, Low on real-world occurrence
**Legibility-target:** for-author

**Evidence:**
```
    [[ ! -f "$WATCHING" ]] || files+=("$WATCHING")
```
The branch now refuses when a file is unreadable, because a printed ID could then be one in use. A `watching.md` that is a dangling symlink or a directory skips that refusal. I ran both cases: each exited 0, printed `Q-004` and gave no warning. `cmd_check` handles the same state explicitly (`if [[ -e "$WATCHING" || -L "$WATCHING" ]]`) and reports it as missing.

The consequence is a possible reused ID after an honest slip such as a broken link. No code runs and no access is gained. `check` reports the file, and it reports duplicate IDs once the file is back. The old script ignored a non-plain watching file too, so this is a gap in the new refusal and not a regression. The Medium floor does not apply: no security property is violated, only ID bookkeeping that another check covers.

**Recommendation:** Use `check`'s condition: `[[ ! -e "$WATCHING" && ! -L "$WATCHING" ]] || files+=("$WATCHING")`. By reading, grep would exit 2 on the dangling link and the existing `die` would fire. A directory needs a test, because grep's handling of directory arguments differs. An explicit "exists but is not a plain file" refusal covers both. Not blocking.

#### 2. The comment hands off to `check`, which does not see every heading `next-id` now counts

**Severity:** Informational
**Location:** `scripts/questions.sh:650-653`
**Boundary:** B1
**Move:** 2 (assumed handling elsewhere)
**Confidence:** High
**Legibility-target:** for-orchestrator-synthesis

**Evidence:**
```
# The ID is read from every heading that starts with one, by its digits alone:
# `$(( ))` runs a command hidden in what it is given, and parse_entries' ID is
# everything up to the first " · ". So a malformed heading's number still counts
# as used, and naming the heading stays check's job.
```
This is the security side of fact-check claims 7b and 20, not a separate defect. `check` reads only lines matching `^### Q-`, so a `#### Q-041` or an indented heading is counted by `next-id` and reported by nothing. That errs in the safe direction: the number is treated as used. The one visible effect is with an over-long ID in such a heading. `next-id` then refuses and names the ID but not the file (grep runs with `-h`), while `check` passes. The refusal is still loud, so H2 holds.

**Recommendation:** Narrow the sentence to headings that start `### Q-`, as the fact-check asks. Widening `check` is separate work.

## Untested bypass candidates

None left untested for the arithmetic guard. The candidates I ran against `next-id` are below; no payload executed in any of them.

| Input | Result |
|---|---|
| `Q-041 + L[$(touch HIT)]`, `Q-041[$(touch HIT)]`, ``Q-041`touch HIT` ``, `Q-041 Q-L[$(touch HIT)]` | Q-042, nothing ran |
| `Q-$(touch HIT)`, `Q-0x41`, Arabic-Indic digits | not read as an ID; Q-004, nothing ran |
| NUL byte, invalid UTF-8, CRLF, tab after `###`, seven `#` | Q-042 |
| 18 digits (all 9s) | Q-1000000000000000000, no wrap |
| 19 digits, and 41 zero-padded to 19 digits | refused, no ID on stdout |
| 200,000 payload headings | Q-042, within the 20 s limit |
| live or watching file unreadable, archive missing, `sort` failing | exit 1, no ID on stdout |
| heading after a UTF-8 BOM, or after a bare CR | **not counted**, Q-004 |

The last row belongs with the fact-check's caveat about headings `next-id` does not see (bold, quoted, listed). The entry readers' `^### Q-` pattern misses them too. It affects ID uniqueness, not execution.

## Endorsement Claims

- **Claim:** Shell payloads placed in a heading's ID field are not executed by `next-id`; the arithmetic receives only the digits after `Q-`.
  **Location:** `scripts/questions.sh:654-670`
  **Evidence:** executed
  **Legibility-target:** for-automated-gate
  **Source:** `ids="$(grep -ahoE '^ {0,3}#+[[:blank:]]+Q-[0-9]+' -- "${files[@]}")" || (( $? == 1 )) \` and `printf 'Q-%03d\n' $(( 10#${max:-0} + 1 ))`
  **Verified:** whole function read; the five payload forms and other inputs above run in a private temp directory, with no marker file created; the seven `next-id` bats tests pass.
  **Not verified:** payloads in the archive or in `watching.md` (mine were all in the live file; the same grep call reads all three).
  **route: code-fact-check**

- **Claim:** `next-id` exits 1 with empty stdout when the live file or `watching.md` is unreadable, the archive is missing, or the highest ID has more than 18 digits.
  **Location:** `scripts/questions.sh:656-663`
  **Evidence:** executed
  **Legibility-target:** for-automated-gate
  **Source:** `|| die "next-id cannot read every questions file; no ID given"` and `(( ${#max} <= 18 )) || die "next-id cannot add to Q-$max, the highest ID in a heading; no ID given"`
  **Verified:** each state run once by probe; the branch's own test covers an unreadable archive and 2^64.
  **Not verified:** callers that ignore the exit status; a non-plain `watching.md` is Finding 1.
  **route: code-fact-check**

- **Claim:** The new `counts` branch maps a slug to the constant `build go`; slug text does not become an array key or an arithmetic operand through it.
  **Location:** `scripts/questions.sh:958-965`, `scripts/questions.sh:1070-1081`
  **Evidence:** read-static
  **Legibility-target:** for-orchestrator-synthesis
  **Source:** `elif [[ "$2" == approve-* || "$2" == reapprove-* ]]; then printf 'build go'`
  **Verified:** `ask_class` and `cmd_counts` read whole. `class` comes from `ask_class`, and the route is matched against `VALID_ROUTES` before that call. The new `counts` test passes.
  **Not verified:** hostile slugs were not executed by me; the research doc reports its own payload probe over `counts`.
  **route: code-fact-check**

### Primitive sweep

Primitive: bash arithmetic evaluation (`$(( ))`, `(( ))`) and its operands

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `scripts/questions.sh:667` | S1 | digits only, at most 18, `10#` | cleared — executed |
| `scripts/questions.sh:663` | S1 | string length only | cleared — text not evaluated |
| `scripts/questions.sh:659` | grep's exit status | none needed | cleared — integer |
| `scripts/questions.sh:207-208`, `:1073` | S5 | none needed | cleared — constants and counters |
| `scripts/questions.sh:642`, `:801` | own counter | none needed | cleared |
| `scripts/questions.sh:967` | S1 (Opened), git dates | date pattern, then `date` output | cleared — operands are epoch seconds |
| `scripts/questions.sh:982` | argument count | none needed | cleared |
| `scripts/questions.sh:1034`, `:1041`, `:1058` | S3 via `ask_class` | fixed class names, own counts, associative arrays | cleared |
| `scripts/questions.sh:1047` | output of `:967` | integer | cleared |
| `scripts/questions.sh:1079` | S5 | none needed | cleared |

Primitive: string evaluation (`eval`, `sh -c`, `source`)

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `scripts/questions.sh:328` (`source "$lib"`) | the script's own directory | `-f` test | cleared — unchanged, not from the reviewed repo's text |

No `eval` or `sh -c` occurs in the script.

### Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---|---|---|---|---|
| 1 | `next-id` ignores a non-plain `watching.md` | Low | B2 | `scripts/questions.sh:657` | High (behaviour) |
| 2 | Comment relies on `check` for headings it does not read | Informational | B1 | `scripts/questions.sh:650-653` | High |

### Overall Assessment

The change removes a real command-execution path, and it does so structurally: it extracts digits instead of filtering bad characters. No input I tried got past it. I found nothing at Medium or above and nothing that blocks landing; both findings can be fixed in place. Finding 1 matters most, because it is the one file state where the new "refuse when unsure" rule still prints an ID. No findings block within the code paths read; endorsement claims are pending execution verification.

## Goal-Alignment Note

- **Success criterion:** "a security critique structured per the security-reviewer skill, returned as your final message (not written to a file)."
- **Answered:** the full diff was reviewed, `cmd_next_id`, `ask_class` and `cmd_counts` were read whole, and the arithmetic guard was probed. The one probe script ran under a timeout and has finished. No tracked file was edited.
- **Out of scope:** how `parse_entries` separates its fields, the `awk -v` backslash misread in `archive`, and concurrent sessions drawing the same ID. All predate this branch.
- **Escalate:** nothing needs a human halt. The author decides whether to take Finding 1 now or file it. Finding 2 is settled by the fact-check's wording fix.
