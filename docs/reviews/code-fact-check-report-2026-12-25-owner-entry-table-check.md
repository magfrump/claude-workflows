# Code Fact-Check Report

**Repository:** claude-workflows (branch `feat/owner-entry-table-check`)
**Scope:** `git diff main...HEAD` except `docs/reviews/`, plus the branch's commit messages
**Checked:** 2026-12-26 (UTC)
**Total claims checked:** 29
**Summary:** 25 verified, 4 mostly accurate, 0 stale, 0 incorrect, 0 unverifiable
**Commit:** 2f6eb18c
**Replication:** k=3

Claims 27 to 29 were submitted by the security critic and checked once. The rest is merged from the three replicate reports beside this one; the most severe verdict wins, and each section is the winning replicate's text. The run tables and log paths are in the replicate reports.

---

## Claim 1: "The ID is out: a stderr that cannot be written does not fail the command."

**Location:** `scripts/questions.sh:656`
**Type:** Error-handling
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a closed stderr and a full device, where it holds; does not hold for a pipe whose reader has gone.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** r2: "does not cover a stdout that cannot be written." · r3: "does not cover a failing stdout."

`|| true` handles a write that returns an error: `2>&-` and `2>/dev/full` both printed the ID and exited 0 (R2). When stderr is a pipe with no reader, the write raises SIGPIPE, which ends the shell before `|| true` runs: R5 printed `Q-003` and `exit 141`. The first half holds in every case, since the ID is printed first. A precise version: "a closed or full stderr does not fail the command". The case is rare, and no caller in the repo sets it up.

**Evidence:** S/probe.log (R2, `bash ./probe.sh`, exit 0), S/more.log (R5, `bash ./more.sh`, exit 0; the inner `next-id` exited 141), `scripts/questions.sh:647-658`

---

## Claim 2: "It also warns, without failing, about an open `you: judgment` entry in the questions doc that has no options table, or whose table it could not look for."

**Location:** `guides/owner-questions.md:54`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers an entry with no table and an entry the fence reader stops in, for both of which the sentence holds; does not hold for an entry that starts at or after the line where the reader stops.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate · r2=Verified · r3=Mostly accurate
**Replicate annotations:** r2: "Covers both warnings and exit 0 when nothing else is wrong; an entry the reader could not place at all gets the older "not placed" message instead, which can be a refusal." · r3: "does not cover the accepted silencing rows (override log, C7)."

An entry that starts after the stop also has a table nobody could look for, but it gets no table warning: it is reported as not placed, and since it is refused, `check` exits 1. In R2, with an indented fence inside Q-001 and a good table in Q-002:

```
  ⚠ Q-001: whether it has an options table is unchecked: line 21 is a fence-like line ...
  ✗ Q-002 in questions.md: not placed in a section, so where it sits is unchecked: line 21 is a fence-like line ...
exit 1
```

The reason is that `entry_sections` starts tracking a table only for a placed entry: `if (!f) { ends(); cur = p[1]; tabled = 0; ... }` (`scripts/questions.sh:359`; excerpt ends inside entry_sections(), which continues to :371 — read). A precise version: "or whose table it could not look for because the fence reader stopped inside it". The effect is small: the entry is still named, with the line to fix.

**Evidence:** S/probe.log (R2, `bash ./probe.sh`, exit 0; the inner `check` exited 1), `scripts/questions.sh:347-371`, `scripts/questions.sh:495-511`

---

## Claim 3: "warns, and never fails, on an open `you: judgment` entry in questions.md with no options table, or none that could be looked for"

**Location:** `scripts/questions.sh:32-34`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the usage text for `check`; that the table warning itself never changes the exit status is confirmed; does not re-verdict the older placement wording above it.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate · r2=Verified · r3=Mostly accurate
**Replicate annotations:** r1: "Covers the same cases as Claim 13; the usage text just above it does say that an entry that could not be placed is named "with why", which narrows the gap here." · r2: "Covers the two changed usage entries; the rest of the usage block was not re-checked."

The same gap as Claim 16. The warning branch sets no `rc` (`scripts/questions.sh:495-502`, whose two `echo` lines end in `>&2` with nothing after), so it never fails the run. But an unplaced entry has "none that could be looked for" and gets the `✗ ... not placed in a section` line and exit 1, with no table warning. The comment at the code states the exclusion: "An entry that could not be placed is named below" (`scripts/questions.sh:493-494`). The usage text's preceding clause covers the placement refusal, which softens the mismatch.

**Evidence:** `scripts/questions.sh:29-34`, `scripts/questions.sh:493-510`, `SCRATCH/r3-probe-b.log`

---

## Claim 4: "`check` is a gate only in claude-workflows itself (`scripts/health-check.sh`); elsewhere nothing runs it for you."

**Location:** `guides/owner-questions.md:54`
**Type:** Architectural
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers who runs `check` outside this repo; the sentence is older than this branch, which only added text after it on the same line.
**Legibility-target:** for-author
**Replicate verdicts:** r1=— · r2=Mostly accurate · r3=— · single-replicate detection
**Replicate annotations:** none

It holds for the reader it addresses, an agent about to commit. Read literally, "nothing runs it" misses the owner's board, which runs `check` on every registered project's default branch (`scripts/lib/board-collect.sh:86`):

```bash
if ! out="$(qs check 2>&1)"; then
```

(excerpt ends :86; enclosing `read_main()` continues to :92 — read.) This branch's research doc says so at line 67. A precise version: "elsewhere nothing runs it for you before a commit (the owner's board runs it later and shows only a refusal)".

**Evidence:** `scripts/lib/board-collect.sh:74-92`, `docs/working/research-2026-12-25-owner-entry-table-check.md:67`

---

## Claim 5: "Tests in a sibling file ... (~140 lines), since `test/questions-doc.bats` is past 1,000 lines" and "(~40 lines). The file was already past 500 lines"

**Location:** `docs/working/plan-2026-12-25-owner-entry-table-check.md:13-14`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the four sizes and the "not triggered" reason about enforcement files at `:30`; does not establish the token estimates at `:17`, which no file records.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=—
**Replicate annotations:** r2: "does not establish the plan's token figures, which are not about code."

`git diff --numstat` in R3 prints `141	0	test/scripts/questions-table.bats` and `44	9	scripts/questions.sh`; on main the script has 1053 lines and test/questions-doc.bats 1064. The gate's pattern names no file of this branch: `enforcement='^devcontainer-config/(Dockerfile|...)|^scripts/cc-mod-check\.sh$'` (`hooks/live-verify-gate.sh:119`, shortened here), and `host_tools` at `:127` lists only devcontainer-config files.

**Evidence:** S/docs.log (R3, `bash ./docs.sh`, exit 0), `hooks/live-verify-gate.sh:119-127`

---

## Claim 6: "Each is a bats case that also asserts the exit status and that fails on the old script."

**Location:** `docs/working/plan-2026-12-25-owner-entry-table-check.md:19`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the 11 cases at HEAD run against main's `scripts/` and against HEAD's; does not establish that each case fails for the reason its name gives, since a case stops at its first failing assertion.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "does not establish that every assertion inside a case would fail there, since bats stops at the first." · r2: "does not establish that each assertion inside a case would fail on its own."

Run A: HEAD's test file on main's script gave `ok 0 not ok 11`, and on HEAD's script `ok 11 not ok 0`. The exit status is asserted directly or through the helpers, as in `quiet() { check; [ "$status" -eq 0 ] && ...` (`test/scripts/questions-table.bats:32`).

**Evidence:** `test/scripts/questions-table.bats:28-141`, `SCRATCH/r3-probe-a.log`, `SCRATCH/r3.VWx2kj/bats-oldHEAD.log`, `SCRATCH/r3.VWx2kj/bats-new.log`

---

## Claim 7: The four guards in the plan's failure-mode table

**Location:** `docs/working/plan-2026-12-25-owner-entry-table-check.md:23-28`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that each named case exists, asserts what the table says and passes; does not establish that the installed-copy case matches the image's copy step, only a link per directory.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "does not establish that each assertion inside a case would fail on its own." · r3: "does not establish the exit status of a merged pipeline whose reader leaves early (Claim 24)."

The cases are at `test/scripts/questions-table.bats:102` ("called unchecked, not table-less"), `:121` (`[ "$output" = Q-002 ]`) and `:129` (`[ -f "$p" ] && [ "$p" -ef "$REPO_ROOT/guides/owner-questions.md" ]`). All pass in R4.

**Evidence:** S/tests.log (R4, `bash ./tests.sh`, exit 0), `test/scripts/questions-table.bats:102-141`

---

## Claim 8: The failure-mode guards, and "Agents that run `next-id 2>&1` see two lines. The second starts with blanks and no `Q-`."

**Location:** `docs/working/plan-2026-12-25-owner-entry-table-check.md:21-32`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the four named guard cases and the text of the two lines; does not establish the exit status of a merged pipeline whose reader leaves early (Claim 24).
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "does not establish `next-id`'s status when its stderr is a pipe nobody reads (Claim 21)." · r2: "does not establish whether some other rule would call for a pre-mortem." · r3: "does not judge whether a pre-mortem would have been useful."

The four guard cases exist and pass (run A). `warned()` asserts `[ "$status" -eq 0 ]` (`test/scripts/questions-table.bats:31`), and the `next-id` case compares stdout with `[ "$output" = Q-002 ]` (`:124`). Run B's stderr line is `  → the rules for entries: /workspace/...`, which starts with blanks and holds no `Q-`.

**Evidence:** `test/scripts/questions-table.bats:31`, `test/scripts/questions-table.bats:102-141`, `SCRATCH/r3-probe-b.log`

---

## Claim 9: `parse_entries` reads every line as text, `entry_sections` uses the shared fence reader, warnings and refusals both go to stderr, and `cmd_next_id` prints one line on stdout

**Location:** `docs/working/research-2026-12-25-owner-entry-table-check.md:10-13`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers `cmd_check`, `section_problem`, `parse_entries`, `entry_sections` and `cmd_next_id`, each read whole; does not cover the message streams of other subcommands (`migrate` prints its `!` notes on stdout).
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "does not establish a board run over a real registry, which was not executed." · r2: "does not establish that other repos read them correctly." · r3: "does not cover the other conventions."

`entry_sections` runs `awk -v row="$OPTION_ROW" "$FENCE_AWK"'` (`scripts/questions.sh:348`; excerpt ends :348; enclosing `entry_sections()` continues to :371 — read). `parse_entries` has no fence state (paraphrased — no quote available because the claim is an absence). Every `⚠` and `✗` line in `cmd_check` ends in `>&2`, for example `echo "  ✗ duplicate id: $id" >&2; rc=1` (`scripts/questions.sh:460`). The ID line is `printf 'Q-%03d\n' $(( 10#${max:-0} + 1 ))` (`:655`).

**Evidence:** `scripts/questions.sh:347-371`, `scripts/questions.sh:402-555`, `scripts/questions.sh:647-658`

---

## Claim 10: "`board.sh` takes the first `✗` line of a failed `check` and ignores the output of one that passes ... `health-check.sh` prints the output either way."

**Location:** `docs/working/research-2026-12-25-owner-entry-table-check.md:19`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the board's `read_main` and `first_refusal` and the health check's `check_questions_doc`; does not cover a `check` that fails with no `✗` line, where `first_refusal` falls back to the first output line.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "does not establish a board run over a real registry, which was not executed." · r2: "does not establish what an agent does with the printed warning."

The board runs `if ! out="$(qs check 2>&1)"; then` and uses `$out` only in that branch (`scripts/lib/board-collect.sh:86-88`), through `grep -a -m1 '✗' <<< "$1" || head -n1 <<< "$1"` (`:64`). In the health check both branches run `echo "$out"` (`scripts/health-check.sh:1267-1269`).

**Evidence:** `scripts/lib/board-collect.sh:61-92`, `scripts/health-check.sh:1258-1272`

---

## Claim 11: Callers of `next-id`: "no script calls it", four texts name it, none merges the streams, `d6.sh` leaves both apart, and the tests that read the ID use `run --separate-stderr`

**Location:** `docs/working/research-2026-12-25-owner-entry-table-check.md:23`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers a search of the repo, hidden files included, outside docs/, runs/ and transcripts; does not establish what an agent types, which may merge the streams.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "does not establish what agents in other repos type." · r2: "does not establish how agents in other repos call it."

The hits are the guide, `workflows/divergent-design.md:301`, `skills/constraints-builder/SKILL.md:105` and `:345`, `skills/dev-cycle/SKILL.md:165`, the script itself, tests, and the unrelated `harness-feedback.py` (paraphrased — no quote available because the claim covers the absence of other grep results). d6 ends in `exec env -u BASH_ENV ... bash "$D6_OPT/scripts/$s" "$@" </dev/null` (`scripts/d6.sh`, last line), with no output redirection. `test/questions-doc.bats` also runs `next-id` in a loop over subcommands that must fail; it reads no ID, and uses `run --separate-stderr` too.

**Evidence:** `scripts/d6.sh:76`, `test/questions-doc.bats:219-228`, `test/questions-doc.bats:389`, `test/questions-doc.bats:424-425`, `test/questions-doc.bats:632`, `test/scripts/build-loop-orchestrator.bats:182`

---

## Claim 12: "405 judgment entries, 13 flagged"; the last 100 (Q-404 to Q-547) 0 flagged; numbers only gives 14 and adds Q-170; "All 176 `merge-` entries have a table"

**Location:** `docs/working/research-2026-12-25-owner-entry-table-check.md:31-38`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the stated method on `questions-archive.md` at d1f35fb1; does not re-derive the brief's own "14 of 401", which is only confirmed to be what the brief says.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "does not establish that no entry has a stray `| [1]` row and no real table." · r3: "does not show that each unflagged entry's table has the guide's four columns." · r3: "does not reproduce how the brief's own 14 of 401 was counted."

R1 P2 repeated the method. It printed 13 "has no options table" lines with exactly the IDs listed, `unchecked: 0`, and `judgment=405 last100=Q-404..Q-547 merge=176`. With the pattern cut to `[0-9]+` it printed `numbers only: 14` and named Q-170, whose archived rows start `| **[A] Keep Docker; …`. No `merge-` entry is among the 13.

**Evidence:** `S/fc2-run.log`, `docs/working/questions-archive.md`

---

## Claim 13: The reasons given for the 13 flagged entries

**Location:** `docs/working/research-2026-12-25-owner-entry-table-check.md:33-36`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the list of IDs, their dates, the absence of any table in the first ten and the quoted tables in the last three; does not establish that a prose question such as Q-003 spelled its options out as a list.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers the absence of a table in the nine, their dates, Q-121's question and the quoted tables; "options in prose" holds in the loose sense only, since several of the nine are yes/no questions that never list options." · r3: "Covers the text of the 13 entries at d1f35fb1; "options in prose" is read loosely, since several of the nine early ones ask a yes/no question and do not list options."

The nine old entries were opened on 2026-09-12 or 2026-09-17 and hold no `|` line. Q-121 asks "Does any Claude Code session ... run with a working directory outside `/workspace`", under "only you know where you start sessions". Q-254, Q-294 and Q-295 have rows only as `> | [1] ...`. The dev-cycle skill now says "A blocked entry's options are the loop's: its table gives them in the loop's numbers" (`skills/dev-cycle/SKILL.md:1108`).

**Evidence:** S/measure.log (R1, `bash ./measure.sh`, exit 0), S/more.log (R5, `bash ./more.sh`, exit 0), `skills/dev-cycle/SKILL.md:1100-1109`

---

## Claim 14: "The shared fixture … had a judgment entry with no table, and one test there asserts that a clean file draws no `⚠`"; "`scripts/confine-tests.sh --probe` exits 3 here"

**Location:** `docs/working/research-2026-12-25-owner-entry-table-check.md:54-55`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the fixture's effect and the probe's exit and first line; does not establish the result of the full gate, which the doc leaves to the marker commit.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "does not establish the suite result, which the doc leaves to the marker commit." · r3: "does not establish the full suite's result, which the doc leaves to a later marker commit." · r3: "does not cover other suites that build questions files of their own."

With `main`'s copy of `test/questions-doc.bats` beside the new script, case 41 (`migrate moves every non-owner entry out …`) fails (R1 P4). It is the case that holds `[[ "$output" != *"⚠"* ]]` (`test/questions-doc.bats:678`). Case 60 also failed there, only because the probe's copy left out files that case reads. At HEAD all 60 pass. R2 E5 printed the quoted line with `exit=3`.

**Evidence:** `S/fc2-run.log`, `S/fc2-edge.log`, `test/questions-doc.bats:665-680`

---

## Claim 15: "Three in this script or its readers and one, FP-194, in a dev-cycle rule whose damage showed in `questions.sh index`", with the four one-line glosses

**Location:** `docs/working/research-2026-12-25-owner-entry-table-check.md:59`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the four entries' text against the glosses; does not establish that no other logged pattern applies.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "does not establish that no other logged pattern applies." · r3: "does not judge whether a fix deserved an entry."

FP-194: "...made-questions-index-drop-the-rest-of-the-watch-file" (`docs/failure-patterns.md:337`); FP-202: "fence-aware-writer-added-beside-readers-that-read-every-line-as-text" (`:345`); FP-205: "asked-a-reader-that-stops-at-the-first-line-it-refuses" (`:348`); FP-206: "its-own-fence-and-comment-state-machine-beside-the-shared-fence-reader" (`:349`).

**Evidence:** `docs/failure-patterns.md:337-349`

---

## Claim 16: "The check for one file is `questions.sh check 2>&1 | grep 'options table'`" and "In other repos no script runs `check` and shows a session its output ... (the global instructions, the guide, and the dev-cycle and constraints-builder skills do)"

**Location:** `docs/working/research-2026-12-25-owner-entry-table-check.md:63-67`
**Type:** Architectural / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers this repo's scripts, hooks and the four named texts, and that the grep matches both warnings; does not establish the forecasts about usefulness, nor that the grep shows an entry the fence reader never reached (Claim 13).
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "does not establish the doc's forecasts about whether the warning will help." · r3: "does not test the prediction about later entries."

Only two scripts run it: `qs check 2>&1` in the board (`scripts/lib/board-collect.sh:86`) and the health check, which reads this repo's files (`scripts/health-check.sh:1264-1266`); no hook names it (paraphrased — no quote available because the claim covers absence of code). The four texts: "Run `~/.claude/scripts/questions.sh check` before committing an entry" (`global-instructions/CLAUDE.md:117`), "`check` before committing them" (`guides/owner-questions.md:54`), "after `questions.sh index` and `check` in WT" (`skills/dev-cycle/SKILL.md:1472`), "Run its `index` and `check`" (`skills/constraints-builder/SKILL.md`, "Questions entry"). Both warnings in R2 hold the words "options table".

**Evidence:** S/probe.log (R2, `bash ./probe.sh`, exit 0), `scripts/lib/board-collect.sh:86`, `scripts/health-check.sh:1264-1266`, `global-instructions/CLAUDE.md:117`, `skills/dev-cycle/SKILL.md:1472`

---

## Claim 17: "Everything below the line was moved from there on 2026-12-25. Later edits aside, it is unchanged except that a phrase about where the text sits is gone, another is reworded, and the code fence has a language tag."

**Location:** `guides/owner-questions.md:3`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the guide against the section of the global instructions as it stood before 24b8a144; does not cover other text that commit cut from the global instructions.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "does not list the later edits, which the sentence only allows for." · r3: "does not cover the instructions' other moved sections."

R1 P1 compared the two. The differences are the ones named: "which is also why the whole pattern is here rather than in a workflow doc" is gone, "bar above" became "bar in the global instructions' "/away" section", and the fence is now `text`. The "Gloss every reference" bullet is also absent, which the sentence before says. The one later edit is this branch's sentence in the maintenance bullet.

**Evidence:** `S/fc2-run.log`, `guides/owner-questions.md:1-57`

---

## Claim 18: "print the next free Q-NNN (and, on stderr, the path of the rules for entries)"

**Location:** `scripts/questions.sh:37-38`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both streams of a successful `next-id`; does not establish that the printed file exists in an install older than the guide.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "does not establish that the ID is free on other branches." · r2: "Covers the two changed usage entries; the rest of the usage block was not re-checked."

Run B: stdout `Q-002`, stderr `  → the rules for entries: /workspace/.worktrees/.../guides/owner-questions.md`, exit 0.

**Evidence:** `scripts/questions.sh:647-658`, `SCRATCH/r3-probe-b.log`

---

## Claim 19: "guides/ sits beside scripts/ in a checkout and in an installed ~/.claude alike, so it is found from this file."

**Location:** `scripts/questions.sh:98-100`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a checkout, a home with one link per directory, and by reading the image payload both are linked from; does not establish that an install older than the guide holds the file, which this container's does not yet.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "does not cover a lone copy or link of `questions.sh` placed elsewhere." · r3: "does not cover a lone symlink to `questions.sh` in a directory with no `guides/` beside it."

`CLAUDE_HOME_SRC=(... skills workflows guides patterns hooks scripts)` (`devcontainer-config/install.sh:146`) and `ENTRIES=(skills workflows guides patterns hooks scripts CLAUDE.md)` (`devcontainer-config/link-claude-home.sh:50`) carry both directories. R2 ran the script through a linked home and got the path of an existing guide. `realpath -m` prints where the links lead, so in an install the path shown is under /opt/claude-workflows (settled in the override log).

**Evidence:** S/probe.log (R2, `bash ./probe.sh`, exit 0), `devcontainer-config/install.sh:146`, `devcontainer-config/link-claude-home.sh:50`

---

## Claim 20: "An options table is known by one row, at column 0 (so not in a table quoted with "> "), whose first cell starts with … the [1] of the guide's format, bold or not, or a letter, as an older entry has (Q-170)."

**Location:** `scripts/questions.sh:328-331`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the pattern as mawk receives it through `-v`; does not establish that a matching row belongs to a real options table (an accepted limit) or the behavior of another awk.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "does not establish gawk's or busybox awk's reading of it, nor cells such as `**Option [1]**`, which do not match." · r3: "does not establish gawk's or BSD awk's reading, or that a matching row is a real table (accepted, C7)."

The source is `OPTION_ROW='^\\|[ \\t]*[*]*\\[([0-9]+|[A-Za-z])\\]'` (`scripts/questions.sh:331`), and `-v` turns each `\\` into `\`. R2 E1: `| **[1] a** |`, `|[1] a|`, a tab before `[12]` and `| **[A] a** |` are taken. `[ab]`, a code-quoted `[1]`, an indented row, a `> ` row and a `[1]` in the second cell are not.

**Evidence:** `scripts/questions.sh:328-371`, `S/fc2-edge.log`

---

## Claim 21: "An entry with a section and no OPTION_ROW outside a fence also gets "ID<TAB>n<TAB>why": why is empty, or one of those two reasons when the reader stopped before or at the line that ends the entry"

**Location:** `scripts/questions.sh:340-343`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the no-table, refused-inside, refused-at-the-ending-line, refused-after and never-closed shapes; does not establish the CR, NUL and byte-order-mark reasons, which were read and not run.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers when the line is printed and each value of `why`; "a section" includes the empty one above the first `## ` heading, and duplicate IDs were not probed." · r3: "does not cover files with duplicate IDs, which `check` refuses."

Raw lines in R2: no table gives `Q-001<TAB>n<TAB>`; a refused line inside gives `odd 21 fence`; a `## Notes <!-- open` line that ends the entry gives `odd 19 comment`; an unclosed fence gives `open 21`; a refused line after the entry has ended gives an empty why. That follows from `function ends()` (`:349-352`), called at an unfenced `## ` or entry heading (`:355`, `:359`) or in `END` (`:364`), and from `if (odd) return 1` in `fence` (`scripts/lib/dev-cycle-read.sh`, FENCE_AWK). An entry with a table, and one inside a closed fence, get no `n` line.

**Evidence:** S/probe.log (R2, `bash ./probe.sh`, exit 0), `scripts/questions.sh:347-371`, `scripts/lib/dev-cycle-read.sh:288-319`

---

## Claim 22: "Only a warning: no session should stop on this. An entry that could not be placed is named below, and one inside a fence is an example."

**Location:** `scripts/questions.sh:493-494`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the warning's effect on `rc`, the unplaced entry and an entry in a closed fence; does not establish that the other checks treat a fenced entry as an example (they still read it).
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Covers the live file; "inside a fence" means one that closes, since an entry in a fence that never closes is one that could not be placed." · r3: "does not cover an entry in a fence that never closes, which is unplaced and not an example."

An unplaced entry gets a `u` line and no `n` line, and is reported by the branch `elif [[ "$place" == u* ]]; then` (`scripts/questions.sh:509`). R2 E2: Q-003 drew only "not placed in a section", and Q-009 in a closed fence drew no table warning.

**Evidence:** `scripts/questions.sh:493-522`, `S/fc2-edge.log`

---

## Claim 23: The two printed warnings: "no row outside a code fence starts like '| **[1] name**'. A question with no options to weigh goes to 'you: terminal' instead. The format: ..." and "whether it has an options table is unchecked: ...; the format: ..."

**Location:** `scripts/questions.sh:498-500`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both texts against the reader and the guide; does not establish the first for a row indented by a space or quoted with `> `, where a reader may see a row of that kind that the script does not count.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "does not mention that a letter or plain `[1]` also counts, and "like" does not deny it." · r3: "Covers the messages against the reader and the guide; "starts like" is read as an example of the form, since `| [1]` and `| [A]` also count."

The route sentence matches the guide: "Omit it only when the question has no option space (a fact only they can supply), and then the entry is a `you: terminal` paste instead." The path is that of a file with the format (`| **[1] <name>** | ...`, `guides/owner-questions.md:22`). The first text is printed only when `why` is empty, so only for an entry read to its end.

**Evidence:** S/probe.log (R2, `bash ./probe.sh`, exit 0), `scripts/questions.sh:493-502`, `guides/owner-questions.md:22-35`

---

## Claim 24: Every other consumer of `entry_sections` (`cmd_migrate`) is unaffected by the new line kind

**Location:** `scripts/questions.sh:808-811`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the only two callers, `cmd_check` and `cmd_migrate`; does not establish `migrate` on files with refused lines, where only the reading applies.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "does not re-check the rest of `migrate`." · r3: "does not cover installed copies of older scripts."

This is the brief's claim 5, not a comment. `migrate` skips every other kind: `[[ "$kind" == h && ! "$h" =~ ^\#\#\ Open[[:space:]]*$ ]] || continue` (`scripts/questions.sh:809`). On a file with table-less entries under a stray heading and an agent entry, main's and HEAD's `migrate` print the same bytes and exit 0. In `cmd_check`, `n` is taken before the `!= f` branch (`:424-427`), so it cannot overwrite `sect`.

**Evidence:** S/probe.log (R2, `bash ./probe.sh`, exit 0), `scripts/questions.sh:421-435`, `scripts/questions.sh:743-812`

---

## Claim 25: The test file's names and comments, among them "Every test that expects no warning first changes one thing and expects one, so a check that never warns fails here too."

**Location:** `test/scripts/questions-table.bats:3-6`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all 11 names against their bodies and the comment's conclusion; does not establish "one thing" to the letter, since the quiet half of case 3 also has a different fence.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers the order of `warned` and `quiet` in each case; in the fence-reader case the warning expected first is the "unchecked" one." · r2: "Covers each name against its case's body; `quiet` is stricter than its comment, since it refuses any "options table" text and not only the warning about Q-001." · r3: "Covers all 11 cases, read whole and run; "draws no warning" in two names means the options-table warning, since an ANSWERED entry in the live file still draws the older archive reminder."

Each case that calls `quiet` first calls `warned`, or, in case 8, asserts the "unchecked" warning. The conclusion was run: main's script never warns, and all 11 cases fail on it (R4).

**Evidence:** S/tests.log (R4, `bash ./tests.sh`, exit 0), `test/scripts/questions-table.bats:1-141`

---

## Claim 26: The five commit messages, among them "All 11 fail on the script as it stands", "Over the archive's 405 judgment entries the pattern flags 13 ... and none of the last 100" and "`next-id` succeeds with a closed stderr"

**Location:** commits 700b2d57, f33239db, 35204076, a9a4feaf, 2f6eb18c
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each message against its own diff and the runs; does not establish the counts with f33239db's own script, only with HEAD's, whose pattern and method are the ones the research doc records.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "does not say which assertion fails in each case." · r2: "Covers the figures at HEAD's pattern, which is the same as that commit's; "rightly" is judged against the guide's format, as in Claim 8." · r2: "Covers each statement against its diff, the rubric's rows and the override log; "the first" is the no-table warning, which is the second of the two in the source." · r3: "does not verify how the review passes were run."

700b2d57: its own test file beside main's scripts gives 11 of 11 `not ok` (R4, `old-700`). f33239db: the counts are Claim 7's, the fixture reason Claim 9's. 35204076: "computed only where it is printed" matches `guide()` being called only at `:498`, `:500` and `:657`; C6 and C7 have their two override-log rows. a9a4feaf: its diff adds the skip line and changes the Limit. 2f6eb18c: both warnings print `$(guide)`, the first names `you: terminal` and says "outside a code fence", and a closed stderr gives exit 0 (R2).

**Evidence:** S/tests.log (R4, `bash ./tests.sh`, exit 0), S/measure.log (R1, `bash ./measure.sh`, exit 0), S/probe.log (R2, `bash ./probe.sh`, exit 0), `docs/reviews/override-log.md:80-81`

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

- Claim 1: Mostly accurate, `scripts/questions.sh:656`
- Claim 2: Mostly accurate, `guides/owner-questions.md:54`
- Claim 3: Mostly accurate, `scripts/questions.sh:32-34`
- Claim 4: Mostly accurate, `guides/owner-questions.md:54`

## Escalations

None from the replicates. From the submitted-claims run: `next-id` runs a command placed in a malformed entry ID, `scripts/questions.sh:655`, older than this branch; addressee: orchestrator (rubric C18).

## Verdict stability

- Clusters: 26
- Reporting replicates agreed: 24
- Disagreed: 2
  - Claim 2: r1=Mostly accurate · r2=Verified · r3=Mostly accurate
  - Claim 3: r1=Mostly accurate · r2=Verified · r3=Mostly accurate
- Agreement rate: 92%
