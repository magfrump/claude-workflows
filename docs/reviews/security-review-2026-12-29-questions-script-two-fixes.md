# Security Review — fix/questions-script-two-fixes (confirming pass)

**Scope:** `git diff main...HEAD` at d19fe28c, less docs/reviews/. Read in context: `scripts/questions.sh` from line 60 to the end, and `ANSWER_AWK` in `scripts/lib/dev-cycle-read.sh`.
**Date:** 2026-12-29
**Based on:** the merged Stage 1 fact-check (stage2.md)
Commit: d19fe28c

**Result:** I found no path where questions-file text runs anything. Two narrow ways remain for `next-id` to print an ID in use. Both are the same on main or outside the brief's "three files" promise, and neither blocks the merge.

### Trust Boundary Map

```
B1: [heading text in the three questions files] → [grep -o '^ {0,3}#+[[:blank:]]+Q-[0-9]+', then sed, then the 18-digit limit] → [bash arithmetic, printed ID]   (moved: main passed the raw text)
B2: [entry fields: ID, route, slug, dates, status] → [cmd_counts' format checks, ask_class' glob tests] → [associative subscripts, arithmetic, date, table rows]
B3: [the set of files that hold entries] → [next-id's file list: LIVE, ARCHIVE, WATCHING] → [the claim "next free ID"]
B4: [git log of the archive] → [archive_dates' line patterns] → [dated[], sha[], days_between]
```

```
S1: entry text in the questions files   — runtime-mutable — UNTRUSTED for exec/arithmetic (careless text in scope); trusted for availability
S2: QUESTIONS_* paths                   — environment     — trusted (operator's choice); can be wrong or unreadable
S3: git log output (hash, date, diff)   — runtime-mutable — UNTRUSTED for arithmetic
S4: class names, awk text, array sizes  — code-constant   — trusted (all sinks)
```

Entry text is the only input that is not the script's own or the operator's. The branch narrows B1 so that arithmetic receives digits only. B3 is unchanged by design, and both findings sit on it.

### Findings

#### 1. After `migrate`, `next-id` can print the ID of an entry it moved to `roadmap-from-questions.md`

**Severity:** Low. It breaks ID uniqueness, not a security property, so the skill's Medium floor does not apply.
**Location:** `scripts/questions.sh:656-659` (file list); the destination is set at `:121` and written at `:800`
**Boundary:** B3
**Move:** 11 (bypasses for the guardrail)
**Confidence:** High (executed)
**Legibility-target:** for-orchestrator-synthesis

`cmd_next_id` reads `files=("$LIVE" "$ARCHIVE")` plus `$WATCHING`. `cmd_migrate` moves an `agent` entry, heading and all, to a fourth file: `replace_with "$LISTING" listing_with_entry "$entry"`. If that entry held the highest ID, the number becomes free again.

Observed, with Q-003 and an agent entry Q-041:
- `next-id` gave Q-042 before `migrate` and **Q-004** after it.
- `### Q-041 · agent-task` was still in `docs/working/roadmap-from-questions.md`.
- Main's script gives the same two answers.

The script's own text says the roadmap "keeps its Q-ID as a reference" (`:797`), so the number is still in use after the listing file is deleted.

What limits it:
- `check` has refused agent entries in `questions.md` opened since 2026-10-30.
- The moved entry must hold the highest ID.
- This repo has no such file now.
- The brief promises only "any heading in the three files", and the header comment says the same. The branch meets its brief.

**Recommendation:** Do not hold the merge. Record it as a follow-up for the dev cycle. Adding `$LISTING` to the list when it exists covers the time until the file is deleted. It does not cover the time after the entry is folded into the roadmap.

#### 2. A watching file inside a directory that cannot be searched reads as absent, so its IDs are not counted

**Severity:** Informational. Uniqueness only, and it needs an operator-set path plus a permission fault.
**Location:** `scripts/questions.sh:658-659`
**Boundary:** B3
**Move:** 3 (error path)
**Confidence:** High (executed)
**Legibility-target:** for-author

```bash
if [[ -f "$WATCHING" ]]; then files+=("$WATCHING")
elif [[ -e "$WATCHING" || -L "$WATCHING" ]]; then die "not a regular file: $WATCHING; no ID given"; fi
```

All three tests are false when the parent directory denies search, so the file is skipped without a word. With `QUESTIONS_WATCHING=d/w.md` holding Q-041 and `d` at mode 000, `next-id` printed Q-004 and exited 0. With `d` readable and `w.md` at mode 000, it refused as documented.

By default `watching.md` sits beside `questions.md`. The same fault would then make `require_files` stop the command, so only an explicit override reaches this. Stage 1 noted the behaviour. I list it because the success criterion asks for every remaining place, and because the header says "refused, with no ID, when a file cannot be read".

**Recommendation:** None needed before merge. If the line is touched again, refuse when `QUESTIONS_WATCHING` is set and the file is not there.

**Settled point C8, one more shape (not a new finding):** a lowercase heading, `### q-041 · s`, is also not counted (observed: Q-004). `check` greps for `^### Q-`, so it would not name it either. None of the three files here has one.

### Endorsement Claims

- **Claim:** A command hidden in a heading's ID or slug, or in the route or status, does not run under `next-id`, `open`, `check`, `index`, `archive` or `migrate`.
  **Location:** `scripts/questions.sh:408-846`
  **Evidence:** executed
  **Verified:** 180 runs: six payloads (subscript, backquote, `$()`, two quote breaks, subscript plus sum) in five positions, over the six commands. No marker file appeared and no arithmetic or unbound-variable error was printed. All 30 `next-id` runs gave Q-042. Positive control: main's `next-id` created the marker file on the brief's heading; the branch's did not.
  **Not verified:** payloads in an entry's body or a section heading. I read those paths but did not run them.
  **route: code-fact-check**
- **Claim:** `counts` does not run entry text, and the slug reaches only glob tests in `ask_class`.
  **Location:** `scripts/questions.sh:960-967`, `:1025-1064`
  **Evidence:** executed
  **Verified:** 42 runs in a real git repo with the entry committed to the archive: six payloads in ID, slug (with and without `approve-`), Opened, Status, route and answer line. None ran. For the subscript payload I also read the outcome: a bad ID, date, status or route stopped the count by name, and a slug payload was counted once in the expected row.
  **Not verified:** a malformed entry on a `terminal`, `walkthrough` or `fyi` route.
  **route: code-fact-check**
- **Claim:** The value given to `$(( 10#… + 1 ))` is digits only, at most 18, or the default 0.
  **Location:** `scripts/questions.sh:661-669`
  **Evidence:** executed
  **Verified:** The grep pattern ends in `Q-[0-9]+`, and `sed 's/.*Q-//'` leaves its digits. 999999999999999999 gave Q-1000000000000000000. 1000000000000000000 and 9223372036854775807 were refused with no ID.
  **Not verified:** a failure of `sort` for lack of temp space. By reading, `pipefail` and `set -e` stop the command there.
  **route: code-fact-check**
- **Claim:** `next-id` counted Q-041 in each of these heading forms: no slug, level 1, tab after the hashes, CR ending, `Q-0041`, `Q-41`, an invalid UTF-8 byte, a second ID later in the line, and three leading spaces.
  **Location:** `scripts/questions.sh:661`
  **Evidence:** executed
  **Verified:** each form in the live file printed Q-042.
  **Not verified:** the same nine forms in the archive and watching files. The branch's own test covers five other forms in all three.
- **Claim:** On this repo's current files, old and new `next-id` agree.
  **Location:** `scripts/questions.sh:655-672`
  **Evidence:** executed
  **Verified:** both print Q-561. `test/questions-doc.bats` and `test/scripts/questions-counts.bats` pass: 81 ok, 0 not ok.
  **Not verified:** other projects' questions files.

### Primitive sweep

Primitive: bash arithmetic and numeric tests (these evaluate their operand)

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `scripts/questions.sh:669` `10#${max:-0} + 1` | S1 | digits-only grep, 18-digit limit | cleared, executed |
| `:661` `$? == 1`, `:665` `${#max}` | S4 | grep's exit code; a length | cleared |
| `:180`, `:559`, `:650`, `:816` `-eq`; `:645`, `:803` `moved + 1` | S4 | own counters; `rc` is 0, 1 or `section_problem`'s output, which is its first argument or 1 | cleared |
| `:210`, `:211`, `:984`, `:1075`, `:1081` | S4 | array sizes, argument count, loop index | cleared |
| `:969` `days_between` | S1, S3 | dates matched by pattern (and Opened by `date`); operands are `date +%s` output | cleared, executed |
| `:1036`, `:1043`, `:1060` class counters | S4 | fixed class names, own counts | cleared, executed |
| `:1049` `wait >= 0` | S4 | `days_between`'s number | cleared |

Primitive: array subscripts

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `:431`, `:433`, `:501-502`, `:509` `tableless[$id]`, `sect[$id]` | S1 | `local -A`; not in an arithmetic context | cleared, executed |
| `:771-774` `cut[$id]` | S1 | `local -A` | cleared, executed |
| `:1004`, `:1032-1033`, `:1039`, `:1056` `dated`, `sha`, `seen`, `sittings`, `days` | S1, S3 | `local -A`; IDs and dates matched by pattern | cleared, executed |
| `:1036-1060`, `:1079-1081` `opn`, `ans`, `first`, `waits` | S4 | `local -A`; fixed class names | cleared |
| `ROUTES[i]`, `ROUTE_HOME[i]`, `ROUTE_MEANING[i]`, `classes[i]` | S4 | own loop index | cleared |

Primitive: code given to another interpreter or a later shell pass

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| awk and sed programs, `python3 -c` at `:449` | S4 | text is the script's own; entry text arrives as input, and the file path as an argument | cleared |
| `awk -v want=` at `:306`, `:619` | S1 | none; awk decodes backslash sequences, so it can misread but runs nothing | cleared for exec; already item 2 in the research doc's "For the dev cycle" |
| `awk -v id=` at `:1057` | S1 | `^Q-[0-9]+$` checked first | cleared |
| `awk -v entry=`, `-v tbl=` with `getline` at `:687`, `:594` | S4 | `mktemp` paths, opened as files, not commands | cleared |
| `trap '…'` at `:781` | S4 | single-quoted; the variable is a `mktemp` path | cleared |
| `source "$lib"` at `:331` | S4 | path from the script's own location | cleared |
| `eval`, `sh -c`, awk `system()` | — | none in the script | cleared |

## Untested bypass candidates

- An entry body or section heading carrying a payload: read, not run. Both reach only awk input, string tests and `echo`/`printf` arguments.
- Two sessions calling `next-id` at once get the same ID. The command reserves nothing, on main as here, and the change does not alter this. Not run.

### Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| 1 | An ID moved to `roadmap-from-questions.md` can be handed out again | Low | B3 | `scripts/questions.sh:656-659` | High |
| 2 | A watching file in an unsearchable directory reads as absent | Informational | B3 | `scripts/questions.sh:658-659` | High |

### Overall Assessment

The change closes the hole it targets at the right place: arithmetic now gets extracted digits instead of heading text. I found no other evaluation of entry text in the commands I read and ran. The new `build go` class adds only glob tests and a fixed name. Both findings are fixable in place and neither needs to hold the merge. Finding 1 matters more, as a follow-up, because it hands out a used ID in ordinary (if rare) use. No findings of Medium or above within the code paths read and run; the endorsement claims marked for routing await the fact-checker's verdict.

## Goal-Alignment Note
- Success criterion (restated verbatim): a complete security review in the skill's format, returned as your final message (not written to a file), that finds every remaining place where questions-file text can run something or make next-id print an ID in use.
- Answered: Running something: no place found, by a sweep of every arithmetic, subscript and interpreter site plus 222 payload runs (180 on six commands, 42 on `counts`). Printing an ID in use: findings 1 and 2, the settled C8 heading shapes (now also lowercase `q-`), and concurrent callers.
- Out of scope: a malicious branch or loop author; `parse_entries`' tab separation; the settled points C5 to C8; other scripts, except `ANSWER_AWK`, which `counts` runs.
- Escalate: nothing needs a halt. For the orchestrator: decide whether finding 1 goes on the roadmap as a follow-up.

Probe scripts and test output are in /tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-questions-script-two-fixes/sec2 (`probe.sh`, `probe2.sh`, `bats.txt`). No probe is still running, and I changed no tracked file. The worktree shows a modified merged fact-check report and three untracked replicate reports under docs/reviews/. They were there when I first checked its status, and I left them alone.
