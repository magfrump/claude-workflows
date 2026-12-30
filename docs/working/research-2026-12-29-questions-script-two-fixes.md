# Research: two faults in the questions script

- **Goal**: `scripts/questions.sh next-id` never runs or miscounts anything from an entry's heading, and `counts` shows the owner's go questions on a row of their own.
- **Problem framing**: text from a questions file reaches bash arithmetic, and one class of the weekly counter holds two kinds of question. Considered and discarded: "`check` should run before `next-id`", which would leave the unsafe read in place and make every caller remember an order.
- **Project state**: this branch delivers both fixes with tests · standalone · not blocked (cite: docs/working/briefs/2026-12-29-questions-script-two-fixes.md)
- **Task status**: complete

## Reproduction, before and after

Reproduction: `timeout 300 bats test/questions-doc.bats -f next-id; timeout 300 bats test/scripts/questions-counts.bats -f "go on a brief"`, the new tests on the script of 01a51b2e. Four of the five new tests fail there: three for `next-id`, one for `counts`. The fifth ("next-id gives Q-001 when no file has an entry") pins what already worked. All five pass now. [observed]

Each malformed heading alone, in a file whose only other entry is Q-003 [observed]:

| Heading | Script at 01a51b2e | Now |
|---|---|---|
| `### Q-041 + LIVE[$(touch M)] · a-slug` | **ran `touch M`**, then an arithmetic error, exit 1 | Q-042 |
| `### Q-041 follow-up · a-slug` | `follow: unbound variable`, exit 1 | Q-042 |
| `### Q-041 * 2 · a-slug` | Q-083 | Q-042 |
| `### Q-041· a-slug`, `### Q-041`, `#### Q-041 · a-slug` | Q-004: the heading was not seen | Q-042 |
| `### Q-18446744073709551616 · a-slug` (2^64) | Q-001: the number wrapped to 0 | refused, naming the ID |

An ordinary file gives the same answer: old and new agree on the questions files of 60 past commits (every twelfth in the `git log` of the live file and the archive, the newest 60 of them), and both give Q-561 at 01a51b2e. [observed]

`counts --since 2026-12-01 --until 2026-12-31` at 01a51b2e printed `real choice | 29 | 26 | 17 | 0 | 10`; it now prints `build go | 8 | 5 | 4 | 0 | 0` and `real choice | 21 | 21 | 13 | 0 | 10`. The opened, answered and first-option cells add up to the old row, and no other line of the output differs. For 2026-09-01 to 2026-12-28 the only difference is the new row, all zeros. [observed]

## What exists

- `parse_entries` takes an entry's ID to be everything from `Q-` to the first ` · `. `cmd_next_id` cut the `Q-` off and put the rest into `$(( 10#… + 1 ))`, where bash expands a subscript, command substitution included. [observed]
- `parse_entries` sees only a `### Q-` heading with a blank after the digits, so a slip such as `### Q-041· a-slug` was invisible to `next-id`, which could then hand out 041 again.
- `ask_class` maps an owner entry to a counter row; `cmd_counts` prints the rows in a fixed order. Whether the answer was the first option comes from the dev cycle's own answer reader (`ANSWER_AWK` in `scripts/lib/dev-cycle-read.sh`), where `[1]` reads as `keep`.
- The go entries: slug `approve-STEM`, or `reapprove-N-STEM` after a surprise (`skills/dev-cycle/SKILL.md`, step 8).

## Invariants

- `next-id` prints only the ID on stdout, and the rules' path on stderr (`test/scripts/questions-table.bats`).
- Zero-padded IDs are read as decimal (FP-171, below).
- `counts`' columns, and every line but the rows, stay as they were: watches in `docs/working/watching.md` read the columns by name.

## Decisions

No choice had three viable options, so divergent design did not run.

- **A malformed ID: its leading digits, not a refusal.** With the digits, the number counts as used, so it is never handed out again, and nothing stops. A refusal would stop every new question in a repository because of one old heading, `next-id` gates nothing, and `check` names a malformed heading that starts `### Q-` and fails the health check. The digits are read from every `#` heading that starts with an ID, at any level and up to three spaces in, not only from the headings `parse_entries` accepts; one at another level, indented or with two blanks is counted here and `check` does not see it (item 3 under "For the dev cycle").
- **When it does refuse:** a file it cannot read, a watching file that is not a plain file (as `open` refuses it), and a highest ID of more than 18 digits. In each a printed ID could be one in use, so it prints none (constraint H2 in `docs/constraints.md`: fail closed, and name the gap). The old code printed an ID from the other files when the live file or the archive could not be read.
- **The row's name is `build go`**, not `go`: the owner reads the table pasted in the weekly digest, where a bare "go" says little.
- **The slug test is `approve-*` or `reapprove-*` at the start of a judgment entry's slug**, like the `merge-*` test beside it. The archive's older `auto-approve-…` slugs do not match, and no judgment entry with an `approve-` slug is older than the rule. [observed]
- **The first-option column** is printed for the first rows of the class list, up to a count taken before the other routes are added, so the judgment classes are listed once.

## Every place where text from a questions file could be evaluated

Read from every `$(( ))`, `(( ))`, `-eq`-style test, subscript, command string, `printf` and `awk -v` in the script. There is no `eval` and no `sh -c`. Tests on `$?` and `$#` are left out: those are always numbers.

| Place | Safe | Why |
|---|---|---|
| `cmd_next_id`, `$(( 10#… ))` | was not, now is | gets only digits, at most 18 |
| `cmd_next_id`, `(( ${#max} <= 18 ))` | yes | a length is always a number |
| `cmd_check`, `sect[$id]`, `tableless[$id]` | yes | associative arrays: bash expands `$id` once, as a string, outside arithmetic |
| `cmd_check`, `[[ $rc -eq 0 ]]` | yes | `rc` is 0, 1 or what `section_problem` prints, which is its first argument (the old `rc`) or 1; entry text goes to stderr |
| `cmd_migrate`, `cut[$id]` | yes | associative; its value is a line number and a code from awk, only compared and printed |
| `cmd_counts`, `dated[$id]`, `sha[$id]`, `seen[$id]` | yes | associative; the first two are filled from headings matched as `Q-` and digits, and an entry's ID must match `^Q-[0-9]+$` first |
| `cmd_counts`, `$(( ${opn[$class]:-0} + 1 ))`, the same for `ans` and `first` | yes | `class` is one of `ask_class`'s fixed names; the values are the script's own counts |
| `cmd_counts`, `sittings[${sha[$id]}]`, `days[$date]` | yes | associative; a commit hash and a date from `git log`, matched by pattern |
| `cmd_counts`, `waits[$class]` | yes | associative; `class` as above, the value is a list of `days_between`'s numbers |
| `days_between`, `$(( $(date …) … ))` | yes | the operands are what `date +%s` prints; the entry's date matched `YYYY-MM-DD` and `date` accepted it |
| `(( wait >= 0 ))` | yes | `days_between`'s number |
| `$missing`, `$moved`, `${#ROUTES[@]}`, `i`, `judged` | yes | the script's own counters |
| the regex tests on `$VALID_ROUTES` | yes | the pattern is the script's constant; entry text is only the subject |
| `printf` in `render_index`, `cmd_open`, `ask_class`, `cmd_next_id` and `cmd_counts` | yes | the format is fixed; entry text is an argument |
| `trap 'rm -f -- "$MIGRATE_TMP"' EXIT`, the one shell command string | yes | its text is fixed, and the value is a path `mktemp` printed |
| `python3 -c` in `cmd_check` | yes | its text is fixed; it gets the file's path as an argument |
| awk and sed programs | yes | their text is the script's own or its lib's (`scripts/lib/dev-cycle-read.sh`); entry text comes as input or through `awk -v` |
| `awk -v want="$id"` in `extract_entry` and `live_without_entry` | runs nothing, but can misread | awk turns a backslash sequence in the value into another character: see "For the dev cycle" |

A probe backs the table: every command but `init`, which reads no entry, on fixtures with one of six payloads (`LIVE[$(touch HIT)]`, the same with a second `]`, the bare `$(touch HIT)`, the same in backquotes, and `;touch HIT;` between double or single quotes) in one of seven fields (ID, slug, route, date, status, body, section heading), over three routes and both statuses. The script of 01a51b2e ran the hidden command in 6 of the 588 runs that carried a `LIVE[…]` payload, all of them `next-id` with the first payload in the ID (the second is a syntax error to bash, which stops there). The new script ran it in none, and printed no arithmetic error. The runs with the other payloads ran nothing on either script. [observed]

## Who reads the counter's output or its class names

| Reader | What the new row does to it |
|---|---|
| The weekly digest (`skills/dev-cycle/SKILL.md`, the "ask counter" bullet of the weekly digest) | It pastes the output whole, so the row appears by itself. Nothing parses it. |
| Watch Q-498 (`docs/working/watching.md`: reopen how many questions reach the owner), condition 4 | It adds `re-dispatch` and `real choice` and leaves the go entries out by hand. `real choice` now leaves them out already, so doing it by hand too would subtract them twice. New wording below. |
| Watch Q-446 (merge entries over 11 a week) | Reads only the `merge` row: no change. |
| Closed watches Q-262, Q-355 and Q-381 | Closed, so no reading is left to take. |
| Decision-log row 99 (no build starts before the owner's go) | Its go-back condition, briefs waiting on the go longer than the saved quota is worth, can now be read from the `build go` row's two wait columns for the answered ones. One still waiting is in the Opened column only, with no wait; so is one answered but not archived yet, which the output's "Undated" line names. |
| Older weekly digests in `docs/working/weekly/` | Pasted text, unchanged. None covers a day with a go entry (the first opened on 2026-12-29), so their `real choice` numbers compare directly with the new ones. |
| `test/scripts/questions-counts.bats` | Its older cases match single rows and pass unchanged. |
| "real choice" in the skill's prose and in `test/scripts/build-loop-orchestrator.bats` | Plain English, not the class name. |

No script reads the output.

## Gotchas

- Failure-pattern grep: FP-032, FP-171, FP-184, FP-194, FP-202, FP-203, FP-204, FP-205, FP-206
  (grep: `arithmetic|octal|command-injection|shell-eval|re-?parse|used-id|injection|questions`.) Two bear on this work. FP-171 is this same line: zero-padded IDs read as octal handed out a used ID. The `10#` that fixed it stays. FP-032 (a quote in interpolated text reached a shell) has the same cause in another script. This branch adds FP-227.
- `$(...)` clears `set -e` inside itself, so the old three-reader pipeline hid an unreadable live file or archive.

## Plan (as carried out)

1. Tests first in `test/questions-doc.bats` and `test/scripts/questions-counts.bats`, seen to fail. 2. `cmd_next_id`. 3. `ask_class`, the class list, the header. 4. FP-227. 5. Review loop.

Pre-mortem: not triggered (no enforcement file by `hooks/live-verify-gate.sh`, about 140 code lines). Architecture review: not triggered (one script). Failure modes and their guards: a used ID handed out (the heading, wrap and unreadable-file tests); an ordinary file answered differently (the older tests, and the 60 commits above); an entry lost or counted twice (the test that adds the rows up).

**Rollback:** `git revert -m 1` of this branch's merge commit, then the next release's install. It touches no data.

## Verification

- `scripts/run-tests.sh` on `test/questions-doc.bats`, `test/scripts/questions-counts.bats` and `test/scripts/questions-table.bats`: 93 ok, 0 not ok.
- `scripts/confine-tests.sh --probe` exits 3; its first line: "confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run." So the run above and `scripts/hermeticity-lint --root .` (exit 0, 151 test files, no unstubbed network spawns) stand in.
- The health check's result is in the marker commit.

## For the dev cycle

1. **Watch Q-498, condition 4.** Replace its text from "N is `re-dispatch` plus `real choice`" up to "None exists so far, so nothing is left out of these, N against M:" with:

   > N is `re-dispatch` plus `real choice`, M is `merge`. Entries filed because the owner chose to be asked before each build loop starts (2026-12-28, Q-493 [1]) are not in N: `counts` puts them in its `build go` row, so take nothing out of `real choice` by hand. If the output has no `build go` row, the script is older than that change: then leave out of N each judgment entry whose slug starts `approve-` or `reapprove-`, and name it. N against M so far:

   In the same watch's "When it is read" line, "the entry IDs left out of N" becomes "the entry IDs left out of N (none when the output has a `build go` row)". In its "When it fires" line, add at the end: "The doc's tables take their columns from `counts` as it was before the `build go` row: give that row a column of its own, or the columns fall short of the total."
2. **`archive` can say it moved an entry it left in place.** With a backslash sequence in the heading before the ` · ` (`### Q-001 a\tb · x`, ANSWERED), it prints "archived 1 entry" while the entry stays in `questions.md` and the archive gets only a blank line. No text is lost, and `check` calls the heading malformed. Cause: `awk -v` turns `\t` into a tab, so the ID never matches. `migrate` uses the same two readers. Not fixed here: nothing is evaluated, and it is in the entry readers, not in the two commands this brief changes.
3. **`check` does not name a heading at another level, indented, or with two blanks** (`#### Q-041 · a-slug`), though no command lists such an entry and `next-id` now counts its number. It reads only lines that start `### Q-`. A line with no blank after the marks (`###Q-041 · a-slug`) is not a Markdown heading, and neither `check`, `open` nor `next-id` sees it. Older than this change; widening it could turn an older project's check red.
4. **`next-id` does not read the file `migrate` fills.** `migrate` moves agent entries, headings and all, to `docs/working/roadmap-from-questions.md`. If one of them held the highest ID, `next-id` gives that ID again: with Q-003 and an agent entry Q-041, it gave Q-042 before `migrate` and Q-004 after it, on the old script and the new one. [observed by the security review] An agent entry misfiled in `questions.md` today is enough: `check` refuses it and says to run `migrate`, and the newest entry holds the highest ID. An old project migrated with an agent entry as its newest gets there too. This repository has no such file now. Reading the file while it exists is one line. It is not done here, since the brief names three files and the fix does not last once the file is folded into the roadmap and deleted.
