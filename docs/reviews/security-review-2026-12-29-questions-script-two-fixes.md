# Security Review: fix/questions-script-two-fixes

**Scope:** `git diff main...HEAD` at 95cd814a, less docs/reviews/. I read `scripts/questions.sh` from line 60 to its end, plus `FENCE_AWK`, `OPTION_AWK`, `ANSWER_AWK`, `oddwhy` and `HARDEN` in `scripts/lib/dev-cycle-read.sh`.
**Date:** 2026-12-29
**Based on:** stage3.md (merged fact-check, k=3) and shared3.md (threat model S1, H1, H2)
**Commit:** 95cd814a

**Result:** I found no remaining place where questions-file text runs something. Two ways remain for `next-id` to print an ID in use, both older than this branch:
- One Low: the settled C9, raised again because there is new evidence.
- One Informational: the fact-check's `###Q-041` escalation.

The other escalation (C10) is confirmed and stays settled.

## Trust Boundary Map

```
B1 (moved): [heading text in the 3 files] → [grep -o '…Q-[0-9]+', sed, length <= 18] → [$(( 10#… + 1 )), printed ID]
B2:         [entry fields in live/archive] → [cmd_counts' ID/route/status/date regexes] → [ask_class → array keys, $(( )), awk -v, printf]
B3:         [archive git history]          → [archive_dates' awk line patterns]         → [dated/sha/days keys, date -d]
B4:         [file state: absent, unreadable, wrong type] → [require_files, -f/-e/-L, grep status] → [an ID, or a refusal]
```

```
S1: heading text                       — runtime-mutable — UNTRUSTED for arithmetic/exec; a careless entry is in scope
S2: Needs line, slug, body             — runtime-mutable — UNTRUSTED for arithmetic/exec/array subscripts
S3: git log dates, hashes, headings    — runtime-mutable — UNTRUSTED for arithmetic; pattern-matched before use
S4: QUESTIONS_* paths                  — operator-set    — trusted as a choice of file; its state is checked
S5: ROUTES, class names, awk/sed text  — code-constant   — trusted (all sinks)
```

The branch moves B1's validation ahead of the arithmetic: only a digit string of at most 18 characters now reaches `$(( ))`. For B2 it adds one fixed class name and no new sink.

## Findings

#### 1. After `migrate`, `next-id` prints the ID of the entry just moved, and `check` sends today's misfiled entry down that path (C9, new evidence)

**Severity:** Low
**Location:** `scripts/questions.sh:198-203` (the files read), `:496` (the advice to migrate), `:799` (the move); wrong statement at `docs/working/research-2026-12-29-questions-script-two-fixes.md:119`
**Boundary:** B4
**Move:** #11 (bypass enumeration), #3 (error path)
**Confidence:** High (executed)
**Legibility-target:** for-orchestrator-synthesis

`cmd_next_id` reads `files=("$LIVE" "$ARCHIVE")` plus `$WATCHING`. `migrate` moves an `agent` entry, heading and ID included, to `roadmap-from-questions.md` (`$LISTING`), which `next-id` does not read.

The new evidence is fact-check claim 21b, which I reproduced. The research doc says this "needs an old project". It does not:
1. I filed an `agent` entry Q-041, opened 2026-12-29, beside Q-003. `next-id` gave Q-042.
2. `check` refused the entry and said: `it belongs in docs/roadmap.md — run: ~/.claude/scripts/questions.sh migrate`.
3. After `migrate`, `next-id` gave **Q-004**, while `### Q-041 · agent-thing` sat in the listing.

A freshly misfiled entry normally holds the highest ID, so this is the likely case for that slip. With consecutive IDs, the very next question would get the moved entry's number. The listing's own text says the roadmap keeps that Q-ID as a reference, so one ID would then name two things.

I kept it at Low. It runs nothing, exposes nothing, and collides a reference label rather than two entries in the three files. The brief's contract ("any heading in the three files") is not breached, and main behaves the same. This repository has no such listing file.

**Recommendation:** The deferral can stand. Correct line 119 before the dev cycle ranks the item: say that any agent entry misfiled today reaches this, because `check` prescribes `migrate`. If it is fixed, add `$LISTING` to `files` while it exists, with the same non-regular-file refusal as `$WATCHING`. That covers only the time before the listing is folded into the roadmap and deleted.

#### 2. `###Q-041 · slug` (no blank after the `#`s) is not counted, and no command mentions it

**Severity:** Informational
**Location:** `scripts/questions.sh:661`
**Boundary:** B1
**Move:** #11
**Confidence:** High (executed)
**Legibility-target:** for-author

This disposes of the fact-check's first escalation. The pattern is `'^ {0,3}#+[[:blank:]]+Q-[0-9]+'`, so the blank is required. With Q-003 and `###Q-041 · a` in the live file, `next-id` prints Q-004.

With that as the only entry, `next-id` prints Q-001, `check` exits 0 with "structure valid, indexes current", and `open` lists nothing. So the slip also hides the question from the owner. The script on main gives the same results.

It is Informational because Markdown does not treat the line as a heading, so the documented contract holds. It is the same kind of slip as the settled C8. No heading-like line of this shape exists in this repository's three files.

**Recommendation:** Optional and not a merge condition. Changing `[[:blank:]]+` to `[[:blank:]]*` closes the `next-id` half; the only cost is that a line starting `#Q-900` in prose would raise the count. The silent `check` is the larger half and belongs with item 3 of the research doc's "For the dev cycle" list.

### Escalation 2: `QUESTIONS_WATCHING` in a directory that cannot be searched (C10)

Confirmed by running it: Q-050 in such a file is ignored and `next-id` prints Q-004. I have no new evidence against the Won't-Fix. It needs an explicit override path pointing into a closed directory. The default watching path shares the live file's directory, where `require_files` already stops. A default-path symlink into a closed directory is refused ("not a regular file … no ID given").

### Bypass candidates for the `next-id` guard (all tested; base entry Q-003)

| Input | Result | Disposition |
|---|---|---|
| `Q-041 + LIVE[$(touch HIT)]`, `Q-041[$(touch HIT)]`, `Q-LIVE[$(touch HIT)]` | Q-042, Q-042, Q-004; nothing ran | closed |
| Tab after `###`; seven `#`s; CR, NUL, NBSP or `\xff` after the digits | Q-042 | closed |
| `Q-008`; 41 padded to 18 digits | Q-009; Q-042 | closed (decimal) |
| `Q-041 Q-900` | Q-042 | closed; the ID is the first number |
| `Q-999999999999999999` | Q-1000000000000000000 | closed; no wrap |
| 10^18; 2^63-1; 41 padded to 19 digits | refused, no ID | closed; the last is settled C7 |
| `Q-0x29`, `Q-+41`, `Q--41` | Q-004 | cleared; no digits form an ID |
| `Q-16#29` | Q-017 | cleared; read as ID 16, not as base 16 |
| `###Q-041` | Q-004 | Finding 2 |
| `### q-041`; NBSP or `\xff` between `###` and `Q-` | Q-004 | same class as settled C8 |
| Four spaces or a tab before `###` | Q-004 | cleared; Markdown code block, not a heading |
| Live, archive or watching file unreadable; watching file a FIFO; archive missing | refused, no ID | closed (H2) |
| `grep`, `sed`, `sort` or `tail` failing (stubbed, exit 2) | non-zero exit, empty stdout | closed (H2) |

## Untested bypass candidates

- A file whose only line separators are bare CRs. Reason: no editor in use here writes one.
- `QUESTIONS_LIVE=-`, which `grep` would read as stdin. Reason: it is an operator path choice, not questions-file text.

## Endorsement Claims

- **Claim:** `next-id` ran no command and raised no arithmetic error on any tested heading, where main's script ran the hidden command on the brief's reproduction.
  **Location:** `scripts/questions.sh:196-672`
  **Evidence:** executed
  **Verified:** the table above. As a positive control, main's script created the marker file on `### Q-041 + LIVE[$(touch HIT)] · a`; the branch's printed Q-042 and created none.
  **Not verified:** a `grep` other than the one installed here.
  **route: code-fact-check**
- **Claim:** `check`, `index`, `next-id`, `open`, `counts`, `archive` and `migrate` ran no payload placed in an ID, slug, route, date, status or body.
  **Location:** `scripts/questions.sh:414-1090`
  **Evidence:** executed
  **Verified:** 630 runs (5 payloads × 6 fields × 3 files × 7 commands): 0 markers created, 0 arithmetic, unbound-variable or subscript errors.
  **Not verified:** two payloads in different fields of one entry.
  **route: code-fact-check**
- **Claim:** `next-id` leaves stdout empty and exits non-zero when one of its files is unreadable or a pipeline tool fails.
  **Location:** `scripts/questions.sh:199-665`
  **Evidence:** executed
  **Verified:** the last two rows of the bypass table.
  **Not verified:** a read error partway through a file.
  **route: code-fact-check**
- **Claim:** a judgment entry with slug `approve-$(touch HIT)` is counted once, in the `build go` row, and runs nothing.
  **Location:** `scripts/questions.sh:960-967, 1034-1060, 1072-1083`
  **Evidence:** executed
  **Verified:** `| build go | 1 | 1 | 1 | 19 | 19 |` with `real choice` all zeros; main's script puts the same numbers in `real choice`.
  **Not verified:** a slug holding a tab (field separation is out of the brief's scope).
  **route: code-fact-check**
- **Claim:** both changed test files pass at this commit.
  **Location:** `test/questions-doc.bats`, `test/scripts/questions-counts.bats`
  **Evidence:** executed
  **Verified:** 81 ok, 0 not ok, exit 0; `next-id` on this repository's own files gives Q-561.
  **Not verified:** `test/scripts/questions-table.bats`, which I did not run.

### Primitive sweep

Primitive: bash arithmetic (`$(( ))`, `(( ))`, `-eq`)

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `:669` `$(( 10#${max:-0} + 1 ))` | S1 | digits only, at most 18 | cleared, executed |
| `:665` `${#max}`; `:661` `$? == 1` | S1 length; exit status | always numbers | cleared |
| `:969` `days_between` | S2, S3 | operands are `date +%s` output; Opened matched as a date and accepted by `date`, the git date matched by awk | cleared |
| `:1036`, `:1043`, `:1060` `${opn/ans/first[$class]:-0}` | S5 key, own counters | route matched against `VALID_ROUTES`; `ask_class` returns fixed names | cleared, executed |
| `:1049` `wait >= 0` | output of `days_between` | number | cleared |
| `:180`, `:210-211`, `:559`, `:645`, `:650`, `:803`, `:816`, `:984`, `:1075`, `:1081` | S5, own counters, `$#` | none needed | cleared |

Primitive: array subscript holding entry text

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `sect`, `tableless` (`:431`, `:433`, `:501-509`) | S1 | `local -A`; `$id` is expanded once, as a string | cleared, executed |
| `cut` (`:771-774`) | S1 | `local -A` | cleared, executed |
| `dated`, `sha`, `seen`, `sittings`, `days`, `opn`, `ans`, `first`, `waits` in `cmd_counts` | S2, S3, S5 | `local -A`; IDs, dates and hashes pattern-matched | cleared, executed |

Primitive: text handed to another interpreter

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `awk -v want=` (`:306`, `:619`) | S1 | data, not program text | cleared for execution; the backslash misreading is the research doc's item 2 |
| `awk -v id=` (`:1057`) | S2 | `^Q-[0-9]+$` first | cleared |
| `awk -v entry=`, `-v tbl=` (`:687`, `:594`) used with `getline` | `mktemp` paths | not entry text | cleared |
| Other awk/sed programs, `python3 -c` (`:449`) | S5 | program text fixed; the file is an argument | cleared |
| `printf` formats | S5 | formats fixed; entry text is an argument | cleared |
| `trap` string in `cmd_migrate` | S5 | fixed text | cleared |

There is no `eval`, `sh -c`, `printf -v` or `[[ -v … ]]` in the script. I found no `system()` call or command pipe in the three awk programs it takes from the lib.

### Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| 1 | `next-id` reuses the ID of an entry `migrate` just moved; reachable today, not only in old projects | Low | B4 | `scripts/questions.sh:198-203`; research doc `:119` | High |
| 2 | `###Q-041` is counted by neither `next-id` nor `check` | Informational | B1 | `scripts/questions.sh:661` | High |

### Overall Assessment

The command-execution fault is fixed at its cause: heading text is reduced to digits before any arithmetic, and the failure paths I ran give no ID. The `counts` change adds no sink. Neither finding was introduced by this branch or breaches the brief's contract, so neither needs to block the merge. The most important remaining step is a wording fix: research doc line 119 understates Finding 1 and should be corrected before the dev cycle ranks it. No blocking findings within the code paths read; endorsement claims marked for routing are pending the fact-check's own verdict.

No tracked file was edited, and no probe is still running. The probe scripts and their output are in /tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-questions-script-two-fixes/sec3.

## Goal-Alignment Note
- Success criterion (restated verbatim): a complete security review in the skill's format, returned as your final message (not written to a file), that finds every remaining place where questions-file text can run something or make next-id print an ID in use.
- Answered: No remaining place was found where questions-file text runs something, by reading every arithmetic, subscript and interpreter site and by 630 payload runs. The remaining ways to get an ID in use are Finding 1 (C9), Finding 2 and the settled C8 and C10. Both escalations addressed to me are disposed of.
- Out of scope: a malicious branch or loop author (S1); how `parse_entries` separates fields; two sessions calling `next-id` at once, or IDs on unmerged branches, which I did not examine; docs/reviews/.
- Escalate: to the orchestrator, correct `docs/working/research-2026-12-29-questions-script-two-fixes.md:119` (Finding 1), and decide whether to take the optional one-character change in Finding 2 or add it to item 3 of that doc's list.
