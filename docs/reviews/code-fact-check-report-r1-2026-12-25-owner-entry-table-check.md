Commit: 2f6eb18c

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-25-owner-entry-table-check (branch feat/owner-entry-table-check)
**Scope:** `git diff main...HEAD`, without the loop's own records under docs/reviews/
**Checked:** 2026-12-25
**Total claims checked:** 24
**Summary:** 21 verified, 3 mostly accurate, 0 stale, 0 incorrect, 0 unverifiable

Runs behind the `executed` claims. Each script changes into its own directory under `S` = `/tmp/claude-1000/s/537453374749/scratchpad/2026-12-25-owner-entry-table-check/fc5r1.hPOgbU`, the raw output is in the `.log` beside the script, and every script itself exited 0. Awk here is mawk; gawk is not installed.

| Run | Command | Working directory | Started (-08:00) | Output |
|---|---|---|---|---|
| R1 | `bash ./measure.sh` | S, then S/m | 2026-12-25T18:32:07 | S/measure.log |
| R2 | `bash ./probe.sh` | S, then S/p | 2026-12-25T18:32:15 | S/probe.log |
| R3 | `bash ./docs.sh` | S, then S/d | 2026-12-25T18:32:18 | S/docs.log |
| R4 | `bash ./tests.sh` | S | 2026-12-25T18:32:18 | S/tests.log |
| R5 | `bash ./more.sh` | S, then S/p | 2026-12-25T18:32:58 | S/more.log |
| R6 | `bash ./clean.sh` | S, then S/p | 2026-12-25T18:34:14 | S/clean.log |

R5's two runs of test/questions-doc.bats are void: my script had exported QUESTIONS_WATCHING into them. R6 repeats them with a clean environment, and only R6 is used.

No claim matches a pattern in docs/reviews/hallucination-patterns.md. The nearest class, a wrong count in a commit message or record, was checked for every number and found nowhere.

---

## Claim 1: "Tests in a sibling file ... (~140 lines), since `test/questions-doc.bats` is past 1,000 lines" and "(~40 lines). The file was already past 500 lines"

**Location:** `docs/working/plan-2026-12-25-owner-entry-table-check.md:13-14`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the four sizes and the "not triggered" reason about enforcement files at `:30`; does not establish the token estimates at `:17`, which no file records.
**Legibility-target:** for-orchestrator-synthesis

`git diff --numstat` in R3 prints `141	0	test/scripts/questions-table.bats` and `44	9	scripts/questions.sh`; on main the script has 1053 lines and test/questions-doc.bats 1064. The gate's pattern names no file of this branch: `enforcement='^devcontainer-config/(Dockerfile|...)|^scripts/cc-mod-check\.sh$'` (`hooks/live-verify-gate.sh:119`, shortened here), and `host_tools` at `:127` lists only devcontainer-config files.

**Evidence:** S/docs.log (R3, `bash ./docs.sh`, exit 0), `hooks/live-verify-gate.sh:119-127`

---

## Claim 2: "Each is a bats case that also asserts the exit status and that fails on the old script."

**Location:** `docs/working/plan-2026-12-25-owner-entry-table-check.md:19`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all 11 cases of the HEAD test file against main's scripts/ and guides/; does not establish that every assertion inside a case would fail there, since bats stops at the first.
**Legibility-target:** for-orchestrator-synthesis

R4 ran the HEAD test file beside main's scripts: 11 of 11 `not ok`, bats exit 1. On the HEAD script: 11 of 11 `ok`, exit 0. Exit statuses are asserted in the helpers, `warned() { check; [ "$status" -eq 0 ] && ...` (`test/scripts/questions-table.bats:31`) and `quiet() { check; [ "$status" -eq 0 ] && ...` (`:32`), or in the case itself.

**Evidence:** S/tests.log (R4, `bash ./tests.sh`, exit 0), `test/scripts/questions-table.bats:28-141`

---

## Claim 3: The four guards in the plan's failure-mode table

**Location:** `docs/working/plan-2026-12-25-owner-entry-table-check.md:23-28`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that each named case exists, asserts what the table says and passes; does not establish that the installed-copy case matches the image's copy step, only a link per directory.
**Legibility-target:** for-orchestrator-synthesis

The cases are at `test/scripts/questions-table.bats:102` ("called unchecked, not table-less"), `:121` (`[ "$output" = Q-002 ]`) and `:129` (`[ -f "$p" ] && [ "$p" -ef "$REPO_ROOT/guides/owner-questions.md" ]`). All pass in R4.

**Evidence:** S/tests.log (R4, `bash ./tests.sh`, exit 0), `test/scripts/questions-table.bats:102-141`

---

## Claim 4: "Agents that run `next-id 2>&1` see two lines. The second starts with blanks and no `Q-`" and "no file format, stored data or exit status changes"

**Location:** `docs/working/plan-2026-12-25-owner-entry-table-check.md:32-36`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `next-id`, `check`, `init` and `migrate` in ordinary use; does not establish `next-id`'s status when its stderr is a pipe nobody reads (Claim 21).
**Legibility-target:** for-orchestrator-synthesis

R2 printed `Q-003` and then `  → the rules for entries: .../guides/owner-questions.md`. The files `init` writes hash the same from main's script and from HEAD's (`32ffe6bf...`). The new warning lines in `cmd_check` set no `rc` (`scripts/questions.sh:495-502`, read with the whole function).

**Evidence:** S/probe.log (R2, `bash ./probe.sh`, exit 0), `scripts/questions.sh:402-555`, `scripts/questions.sh:647-658`

---

## Claim 5: The research doc's "What exists" and "Invariants": both kinds of line go to stderr; the "Entry grammar" block and `init`'s files are hashed and do not change; `board.sh` takes the first `✗` line of a failed `check` and ignores a pass's output; `health-check.sh` prints the output either way

**Location:** `docs/working/research-2026-12-25-owner-entry-table-check.md:10-19`
**Type:** Architectural / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the header block and `init` files by hash and the two consumers by reading; does not establish a board run over a real registry, which was not executed.
**Legibility-target:** for-orchestrator-synthesis

The hashed text is what `awk '/^# Entry grammar/ { on = 1 } on && /^# Usage:/ { e = 1; exit } on { print } ...'` prints, plus the files of an `init` (`scripts/lib/migrations.sh:86-93`); R2 finds both identical on main and HEAD. The board reads `if ! out="$(qs check 2>&1)"; then` and uses `out` only there (`scripts/lib/board-collect.sh:86-88`); `first_refusal` takes `grep -a -m1 '✗'` first (`:64`), so a `⚠` line above it is passed over. The health check has `echo "$out"` in both branches (`scripts/health-check.sh:1267-1271`).

**Evidence:** S/probe.log (R2, `bash ./probe.sh`, exit 0), `scripts/lib/migrations.sh:76-93`, `scripts/lib/board-collect.sh:61-93`, `scripts/health-check.sh:1258-1272`

---

## Claim 6: "no script calls it. The callers are agents following ... and none of those texts merges the two streams. ... The tests that read the ID ... use `run --separate-stderr`."

**Location:** `docs/working/research-2026-12-25-owner-entry-table-check.md:23`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers this repo at HEAD, hidden files included, without docs/, runs/ and transcripts; does not establish what agents in other repos type.
**Legibility-target:** for-orchestrator-synthesis

The search finds the four named texts, the two scripts that define a `next-id`, and tests; global-instructions/ does not name it. A search for `next-id` on one line with `2>&1` finds nothing (`rg exit 1`). The ID-reading tests are `test/questions-doc.bats:219`, `:228`, `:389`, `:632` and `test/scripts/build-loop-orchestrator.bats:182`, each `run --separate-stderr bash "$QS" next-id`. d6 ends in `exec env ... bash "$D6_OPT/scripts/$s" "$@" </dev/null` (`scripts/d6.sh`, last line), which redirects stdin only.

**Evidence:** S/docs.log (R3, `bash ./docs.sh`, exit 0), S/clean.log (R6, `bash ./clean.sh`, exit 0), `test/questions-doc.bats:219`, `test/scripts/build-loop-orchestrator.bats:182`

---

## Claim 7: "405 judgment entries, 13 flagged", "Last 100 judgment entries (in file order, Q-404 to Q-547): 0 flagged", "All 176 `merge-` entries have a table", and numbers only "gives 14 too: it adds Q-170"

**Location:** `docs/working/research-2026-12-25-owner-entry-table-check.md:29-38`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the archive at d1f35fb1 (unchanged at HEAD) read by the shipped script; does not establish that no entry has a stray `| [1]` row and no real table.
**Legibility-target:** for-orchestrator-synthesis

R1 repeats the stated method: `table warnings: 13`; `judgment entries: 405; merge-: 176`; the last 100 run from Q-404 to Q-547; `flagged in last 100: 0`; `flagged merge-: 0`; `numbers only: 14; added: Q-170`. Q-170's rows start `| **[A] Keep Docker; ...` to `| **[D] Sidecar egress proxy**`. The brief does say "14 of 401".

**Evidence:** S/measure.log (R1, `bash ./measure.sh`, exit 0), S/more.log (R5, `bash ./more.sh`, exit 0), `docs/working/briefs/2026-12-25-owner-entry-table-check.md:12`

---

## Claim 8: The reasons given for the 13 flagged entries

**Location:** `docs/working/research-2026-12-25-owner-entry-table-check.md:33-36`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the list of IDs, their dates, the absence of any table in the first ten and the quoted tables in the last three; does not establish that a prose question such as Q-003 spelled its options out as a list.
**Legibility-target:** for-orchestrator-synthesis

The nine old entries were opened on 2026-09-12 or 2026-09-17 and hold no `|` line. Q-121 asks "Does any Claude Code session ... run with a working directory outside `/workspace`", under "only you know where you start sessions". Q-254, Q-294 and Q-295 have rows only as `> | [1] ...`. The dev-cycle skill now says "A blocked entry's options are the loop's: its table gives them in the loop's numbers" (`skills/dev-cycle/SKILL.md:1108`).

**Evidence:** S/measure.log (R1, `bash ./measure.sh`, exit 0), S/more.log (R5, `bash ./more.sh`, exit 0), `skills/dev-cycle/SKILL.md:1100-1109`

---

## Claim 9: "one test there asserts that a clean file draws no `⚠`" and "`scripts/confine-tests.sh --probe` exits 3 here"

**Location:** `docs/working/research-2026-12-25-owner-entry-table-check.md:54-55`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the fixture's need for a table and the probe's quoted first line; does not establish the suite result, which the doc leaves to the marker commit.
**Legibility-target:** for-orchestrator-synthesis

The assertion is `[[ "$output" != *"⚠"* ]]` (`test/questions-doc.bats:678`). With main's fixture and HEAD's script that case fails (`not ok 41 migrate moves every non-owner entry out ...`); with HEAD's fixture all 60 pass. In the first of those runs case 60 failed too, only because my copy left out files it reads. The probe prints the quoted line (R2). Its status is not in that log, because a pipe cut it off; a second run, `bash scripts/confine-tests.sh --probe` from the worktree at about 18:40 with its output discarded, exited 3.

**Evidence:** S/clean.log (R6, `bash ./clean.sh`, exit 0), S/probe.log (R2, `bash ./probe.sh`, exit 0), `test/questions-doc.bats:678`

---

## Claim 10: "Three in this script or its readers and one, FP-194, in a dev-cycle rule whose damage showed in `questions.sh index`", with the four one-line glosses

**Location:** `docs/working/research-2026-12-25-owner-entry-table-check.md:59`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the four entries' text against the glosses; does not establish that no other logged pattern applies.
**Legibility-target:** for-orchestrator-synthesis

FP-194: "...made-questions-index-drop-the-rest-of-the-watch-file" (`docs/failure-patterns.md:337`); FP-202: "fence-aware-writer-added-beside-readers-that-read-every-line-as-text" (`:345`); FP-205: "asked-a-reader-that-stops-at-the-first-line-it-refuses" (`:348`); FP-206: "its-own-fence-and-comment-state-machine-beside-the-shared-fence-reader" (`:349`).

**Evidence:** `docs/failure-patterns.md:337-349`

---

## Claim 11: "The check for one file is `questions.sh check 2>&1 | grep 'options table'`" and "In other repos no script runs `check` and shows a session its output ... (the global instructions, the guide, and the dev-cycle and constraints-builder skills do)"

**Location:** `docs/working/research-2026-12-25-owner-entry-table-check.md:63-67`
**Type:** Architectural / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers this repo's scripts, hooks and the four named texts, and that the grep matches both warnings; does not establish the forecasts about usefulness, nor that the grep shows an entry the fence reader never reached (Claim 13).
**Legibility-target:** for-orchestrator-synthesis

Only two scripts run it: `qs check 2>&1` in the board (`scripts/lib/board-collect.sh:86`) and the health check, which reads this repo's files (`scripts/health-check.sh:1264-1266`); no hook names it (paraphrased — no quote available because the claim covers absence of code). The four texts: "Run `~/.claude/scripts/questions.sh check` before committing an entry" (`global-instructions/CLAUDE.md:117`), "`check` before committing them" (`guides/owner-questions.md:54`), "after `questions.sh index` and `check` in WT" (`skills/dev-cycle/SKILL.md:1472`), "Run its `index` and `check`" (`skills/constraints-builder/SKILL.md`, "Questions entry"). Both warnings in R2 hold the words "options table".

**Evidence:** S/probe.log (R2, `bash ./probe.sh`, exit 0), `scripts/lib/board-collect.sh:86`, `scripts/health-check.sh:1264-1266`, `global-instructions/CLAUDE.md:117`, `skills/dev-cycle/SKILL.md:1472`

---

## Claim 12: "Everything below the line was moved from there on 2026-12-25. Later edits aside, it is unchanged except that a phrase about where the text sits is gone, another is reworded, and the code fence has a language tag."

**Location:** `guides/owner-questions.md:3`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a word diff of the old section (the parent of 24b8a144) against main's guide and of main's against HEAD's; does not list the later edits, which the sentence only allows for.
**Legibility-target:** for-orchestrator-synthesis

The word diff has exactly these changes: ```` [-```-]{+```text+} ````; the dropped "which is also why the whole pattern is here rather than in a workflow doc"; `[-above-]{+in the global instructions' "/away" section+}`; and the "Gloss every reference" bullet, which the paragraph says stays behind. From main to HEAD only the sentence of Claim 13 is added.

**Evidence:** S/more.log (R5, `bash ./more.sh`, exit 0), S/docs.log (R3, `bash ./docs.sh`, exit 0)

---

## Claim 13: "It also warns, without failing, about an open `you: judgment` entry in the questions doc that has no options table, or whose table it could not look for."

**Location:** `guides/owner-questions.md:54`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers an entry with no table and an entry the fence reader stops in, for both of which the sentence holds; does not hold for an entry that starts at or after the line where the reader stops.
**Legibility-target:** for-author

An entry that starts after the stop also has a table nobody could look for, but it gets no table warning: it is reported as not placed, and since it is refused, `check` exits 1. In R2, with an indented fence inside Q-001 and a good table in Q-002:

```
  ⚠ Q-001: whether it has an options table is unchecked: line 21 is a fence-like line ...
  ✗ Q-002 in questions.md: not placed in a section, so where it sits is unchecked: line 21 is a fence-like line ...
exit 1
```

The reason is that `entry_sections` starts tracking a table only for a placed entry: `if (!f) { ends(); cur = p[1]; tabled = 0; ... }` (`scripts/questions.sh:359`; excerpt ends inside entry_sections(), which continues to :371 — read). A precise version: "or whose table it could not look for because the fence reader stopped inside it". The effect is small: the entry is still named, with the line to fix.

**Evidence:** S/probe.log (R2, `bash ./probe.sh`, exit 0; the inner `check` exited 1), `scripts/questions.sh:347-371`, `scripts/questions.sh:495-511`

---

## Claim 14: "warns, and never fails, on an open `you: judgment` entry in questions.md with no options table, or none that could be looked for"

**Location:** `scripts/questions.sh:32-34`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the same cases as Claim 13; the usage text just above it does say that an entry that could not be placed is named "with why", which narrows the gap here.
**Legibility-target:** for-author

Same gap as Claim 13: an open judgment entry after the reader's stop has no table "that could be looked for", and `check` fails on it (for its placement) and prints no table warning. For an entry with no table, and for one the reader stops in, R2 shows the warning and exit 0. A precise version ends "or one the fence reader stopped in".

**Evidence:** S/probe.log (R2, `bash ./probe.sh`, exit 0; the inner `check` exited 1), `scripts/questions.sh:29-34`, `scripts/questions.sh:402-555`

---

## Claim 15: "print the next free Q-NNN (and, on stderr, the path of the rules for entries)"

**Location:** `scripts/questions.sh:37-38`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers what goes to each stream; does not establish that the ID is free on other branches.
**Legibility-target:** for-orchestrator-synthesis

The code is `printf 'Q-%03d\n' ...` and then `echo "  → the rules for entries: $(guide)" >&2 || true` (`scripts/questions.sh:655-657`). R2 captured the streams apart: `Q-003` on stdout, the arrow line on stderr.

**Evidence:** S/probe.log (R2, `bash ./probe.sh`, exit 0), `scripts/questions.sh:647-658`

---

## Claim 16: "guides/ sits beside scripts/ in a checkout and in an installed ~/.claude alike, so it is found from this file."

**Location:** `scripts/questions.sh:98-100`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a checkout, a home with one link per directory, and by reading the image payload both are linked from; does not establish that an install older than the guide holds the file, which this container's does not yet.
**Legibility-target:** for-orchestrator-synthesis

`CLAUDE_HOME_SRC=(... skills workflows guides patterns hooks scripts)` (`devcontainer-config/install.sh:146`) and `ENTRIES=(skills workflows guides patterns hooks scripts CLAUDE.md)` (`devcontainer-config/link-claude-home.sh:50`) carry both directories. R2 ran the script through a linked home and got the path of an existing guide. `realpath -m` prints where the links lead, so in an install the path shown is under /opt/claude-workflows (settled in the override log).

**Evidence:** S/probe.log (R2, `bash ./probe.sh`, exit 0), `devcontainer-config/install.sh:146`, `devcontainer-config/link-claude-home.sh:50`

---

## Claim 17: "An options table is known by one row, at column 0 (so not in a table quoted with "> "), whose first cell starts with what the owner answers: the [1] of the guide's format, bold or not, or a letter, as an older entry has (Q-170)."

**Location:** `scripts/questions.sh:328-331`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the regex as mawk receives it through `-v`; does not establish gawk's or busybox awk's reading of it, nor cells such as `**Option [1]**`, which do not match.
**Legibility-target:** for-orchestrator-synthesis

`OPTION_ROW='^\\|[ \\t]*[*]*\\[([0-9]+|[A-Za-z])\\]'` loses one level of backslashes in `awk -v`. In R2 these match: `| **[1] keep**`, `|[A] x`, `| *[b]* x`, a tab before `**[12] x**`. These do not: `| [ab] x`, `| x | [1] |`, a row indented by one space. A row quoted with `> ` does not match (test case 4 in R4).

**Evidence:** S/probe.log (R2, `bash ./probe.sh`, exit 0), S/tests.log (R4, `bash ./tests.sh`, exit 0)

---

## Claim 18: "An entry with a section and no OPTION_ROW outside a fence also gets "ID<TAB>n<TAB>why": why is empty, or one of those two reasons when the reader stopped before or at the line that ends the entry"

**Location:** `scripts/questions.sh:340-343`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the no-table, refused-inside, refused-at-the-ending-line, refused-after and never-closed shapes; does not establish the CR, NUL and byte-order-mark reasons, which were read and not run.
**Legibility-target:** for-orchestrator-synthesis

Raw lines in R2: no table gives `Q-001<TAB>n<TAB>`; a refused line inside gives `odd 21 fence`; a `## Notes <!-- open` line that ends the entry gives `odd 19 comment`; an unclosed fence gives `open 21`; a refused line after the entry has ended gives an empty why. That follows from `function ends()` (`:349-352`), called at an unfenced `## ` or entry heading (`:355`, `:359`) or in `END` (`:364`), and from `if (odd) return 1` in `fence` (`scripts/lib/dev-cycle-read.sh`, FENCE_AWK). An entry with a table, and one inside a closed fence, get no `n` line.

**Evidence:** S/probe.log (R2, `bash ./probe.sh`, exit 0), `scripts/questions.sh:347-371`, `scripts/lib/dev-cycle-read.sh:288-319`

---

## Claim 19: "An entry that could not be placed is named below, and one inside a fence is an example."

**Location:** `scripts/questions.sh:493-494`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the live file; "inside a fence" means one that closes, since an entry in a fence that never closes is one that could not be placed.
**Legibility-target:** for-orchestrator-synthesis

An unplaced entry of the live file goes to `section_problem ... "not placed in a section, so where it sits is unchecked: ..."` (`scripts/questions.sh:509-510`); R2 shows it for a refused line and for an unclosed fence. An entry in a closed fence drew no table warning and exit 0.

**Evidence:** S/probe.log (R2, `bash ./probe.sh`, exit 0), `scripts/questions.sh:493-519`

---

## Claim 20: The two printed warnings: "no row outside a code fence starts like '| **[1] name**'. A question with no options to weigh goes to 'you: terminal' instead. The format: ..." and "whether it has an options table is unchecked: ...; the format: ..."

**Location:** `scripts/questions.sh:498-500`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both texts against the reader and the guide; does not establish the first for a row indented by a space or quoted with `> `, where a reader may see a row of that kind that the script does not count.
**Legibility-target:** for-orchestrator-synthesis

The route sentence matches the guide: "Omit it only when the question has no option space (a fact only they can supply), and then the entry is a `you: terminal` paste instead." The path is that of a file with the format (`| **[1] <name>** | ...`, `guides/owner-questions.md:22`). The first text is printed only when `why` is empty, so only for an entry read to its end.

**Evidence:** S/probe.log (R2, `bash ./probe.sh`, exit 0), `scripts/questions.sh:493-502`, `guides/owner-questions.md:22-35`

---

## Claim 21: "The ID is out: a stderr that cannot be written does not fail the command."

**Location:** `scripts/questions.sh:656`
**Type:** Error-handling
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a closed stderr and a full device, where it holds; does not hold for a pipe whose reader has gone.
**Legibility-target:** for-author

`|| true` handles a write that returns an error: `2>&-` and `2>/dev/full` both printed the ID and exited 0 (R2). When stderr is a pipe with no reader, the write raises SIGPIPE, which ends the shell before `|| true` runs: R5 printed `Q-003` and `exit 141`. The first half holds in every case, since the ID is printed first. A precise version: "a closed or full stderr does not fail the command". The case is rare, and no caller in the repo sets it up.

**Evidence:** S/probe.log (R2, `bash ./probe.sh`, exit 0), S/more.log (R5, `bash ./more.sh`, exit 0; the inner `next-id` exited 141), `scripts/questions.sh:647-658`

---

## Claim 22: Every other consumer of `entry_sections` (`cmd_migrate`) is unaffected by the new line kind

**Location:** `scripts/questions.sh:808-811`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the only two callers, `cmd_check` and `cmd_migrate`; does not establish `migrate` on files with refused lines, where only the reading applies.
**Legibility-target:** for-orchestrator-synthesis

This is the brief's claim 5, not a comment. `migrate` skips every other kind: `[[ "$kind" == h && ! "$h" =~ ^\#\#\ Open[[:space:]]*$ ]] || continue` (`scripts/questions.sh:809`). On a file with table-less entries under a stray heading and an agent entry, main's and HEAD's `migrate` print the same bytes and exit 0. In `cmd_check`, `n` is taken before the `!= f` branch (`:424-427`), so it cannot overwrite `sect`.

**Evidence:** S/probe.log (R2, `bash ./probe.sh`, exit 0), `scripts/questions.sh:421-435`, `scripts/questions.sh:743-812`

---

## Claim 23: The test file's names and comments, among them "Every test that expects no warning first changes one thing and expects one, so a check that never warns fails here too."

**Location:** `test/scripts/questions-table.bats:3-6`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all 11 names against their bodies and the comment's conclusion; does not establish "one thing" to the letter, since the quiet half of case 3 also has a different fence.
**Legibility-target:** for-orchestrator-synthesis

Each case that calls `quiet` first calls `warned`, or, in case 8, asserts the "unchecked" warning. The conclusion was run: main's script never warns, and all 11 cases fail on it (R4).

**Evidence:** S/tests.log (R4, `bash ./tests.sh`, exit 0), `test/scripts/questions-table.bats:1-141`

---

## Claim 24: The five commit messages, among them "All 11 fail on the script as it stands", "Over the archive's 405 judgment entries the pattern flags 13 ... and none of the last 100" and "`next-id` succeeds with a closed stderr"

**Location:** commits 700b2d57, f33239db, 35204076, a9a4feaf, 2f6eb18c
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each message against its own diff and the runs; does not establish the counts with f33239db's own script, only with HEAD's, whose pattern and method are the ones the research doc records.
**Legibility-target:** for-orchestrator-synthesis

700b2d57: its own test file beside main's scripts gives 11 of 11 `not ok` (R4, `old-700`). f33239db: the counts are Claim 7's, the fixture reason Claim 9's. 35204076: "computed only where it is printed" matches `guide()` being called only at `:498`, `:500` and `:657`; C6 and C7 have their two override-log rows. a9a4feaf: its diff adds the skip line and changes the Limit. 2f6eb18c: both warnings print `$(guide)`, the first names `you: terminal` and says "outside a code fence", and a closed stderr gives exit 0 (R2).

**Evidence:** S/tests.log (R4, `bash ./tests.sh`, exit 0), S/measure.log (R1, `bash ./measure.sh`, exit 0), S/probe.log (R2, `bash ./probe.sh`, exit 0), `docs/reviews/override-log.md:80-81`

---

## Claims Requiring Attention

### Incorrect
None.

### Stale
None.

### Mostly Accurate
- **Claim 13** (`guides/owner-questions.md:54`): an entry that starts after the fence reader's stop gets no table warning, and `check` refuses it for its placement; say "because the fence reader stopped inside it".
- **Claim 14** (`scripts/questions.sh:32-34`): the same gap in the usage text's "never fails ... or none that could be looked for".
- **Claim 21** (`scripts/questions.sh:656`): true for a closed or full stderr; a stderr pipe with no reader ends `next-id` with 141.

### Unverifiable
None.

## Goal-Alignment Note
- Success criterion (restated verbatim): a report saved to the path given last, structured per the code-fact-check skill.
- Answered: yes, all ten items of the brief were checked
- Out of scope: the loop's own records under docs/reviews/, the full test suite, a real board run
- Escalate: nothing
