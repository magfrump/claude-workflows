# Code Fact-Check Report

Commit: 2f6eb18c

**Repository:** claude-workflows, worktree `/workspace/.worktrees/wt-2026-12-25-owner-entry-table-check`, branch `feat/owner-entry-table-check`
**Scope:** `git diff main...HEAD` without `docs/reviews/`, plus the commit messages of `main..HEAD`
**Checked:** 2026-12-25 (probes 2026-12-26T02:31Z to 02:35Z)
**Total claims checked:** 27
**Summary:** 25 verified, 2 mostly accurate, 0 stale, 0 incorrect, 0 unverifiable

`docs/reviews/hallucination-patterns.md` was read; no claim here matches a logged pattern, and none is added.

**Execution provenance.** Each executed claim names a run below. `S` is `/tmp/claude-1000/s/537453374749/scratchpad/2026-12-25-owner-entry-table-check`. The logs are in that scratch directory because this pass may write only this report.

| Run | Command | Working directory | Exit | Time (UTC) | Output |
|---|---|---|---|---|---|
| R1 | `bash S/fc2-run.sh` (parts P1 to P4) | a new `S/fc2run.*` directory | 0; each probe's own exit is in the log | 02:33:41 to 02:34:23 | `S/fc2-run.log` |
| R2 | `bash S/fc2-edge.sh` (parts E1 to E5) | a new `S/fc2edge.*` directory | 0; each probe's own exit is in the log | 02:34:55 to 02:35:00 | `S/fc2-edge.log` |
| R3 | `timeout 170 bats test/scripts/questions-table.bats` at HEAD | `S/fc2b.Y7w7Du` | 0 | from 02:32:03 | `S/fc2-tests-head.log` |
| R4 | the same command on 700b2d57's test file beside `main`'s `scripts/` and `guides/` | `S/fc2b.Y7w7Du` | 1 | from 02:32:03 | `S/fc2-tests-mainscript.log` |

---

## Claim 1: "Tests in a sibling file … (~140 lines), since `test/questions-doc.bats` is past 1,000 lines. … (~40 lines). The file was already past 500 lines"

**Location:** `docs/working/plan-2026-12-25-owner-entry-table-check.md:13-14`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the four sizes; does not establish the plan's token figures, which are not about code.
**Legibility-target:** for-orchestrator-synthesis

`git diff --numstat main...HEAD` gives 141 added lines for the new test file and 44 added, 9 removed for `scripts/questions.sh`. `wc -l` on `main` gives 1053 lines for the script and 1064 for `test/questions-doc.bats` (paraphrased — no quote available because these are line counts, not source text).

**Evidence:** `scripts/questions.sh:1-1088`, `test/questions-doc.bats:1-1068`, `test/scripts/questions-table.bats:1-141`

---

## Claim 2: "Each is a bats case that also asserts the exit status and that fails on the old script" and the plan's failure-mode guards

**Location:** `docs/working/plan-2026-12-25-owner-entry-table-check.md:19-28`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all 11 cases on both scripts and the four guards in the table; does not establish that each assertion inside a case would fail on its own.
**Legibility-target:** for-orchestrator-synthesis

All 11 cases pass at HEAD (R3) and all 11 are `not ok` on `main`'s script (R4). The shared helper asserts the status in every "warned" case (`test/scripts/questions-table.bats:31`):

```bash
warned() { check; [ "$status" -eq 0 ] && [[ "$stderr" == *"⚠ Q-001 $MISSING"* ...
```

(excerpt shortened within the line; the rest of the line was read). The `next-id` case compares stdout exactly, `[ "$output" = Q-002 ]` (`test/scripts/questions-table.bats:124`), and the installed-copy case opens the path, `[ -f "$p" ]` (`test/scripts/questions-table.bats:139`).

**Evidence:** `S/fc2-tests-head.log`, `S/fc2-tests-mainscript.log`, `test/scripts/questions-table.bats:28-141`

---

## Claim 3: "`/pre-mortem`: not triggered (no enforcement file by `hooks/live-verify-gate.sh`'s lists, under 500 lines, advisory output)"; "Agents that run `next-id 2>&1` see two lines. The second starts with blanks and no `Q-`"

**Location:** `docs/working/plan-2026-12-25-owner-entry-table-check.md:30-32`
**Type:** Configuration / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the hook's two path lists, the diff size and the merged-stream output; does not establish whether some other rule would call for a pre-mortem.
**Legibility-target:** for-orchestrator-synthesis

Neither pattern matches a path in this diff (`hooks/live-verify-gate.sh:119`):

```bash
enforcement='^devcontainer-config/(Dockerfile|devcontainer\.json|init-firewall\.sh|cc-sni-proxy\.py|link-claude-home\.sh|cc-isolated\.sh|install\.sh$|egress/)|^scripts/cc-mod-check\.sh$'
```

The second list, `host_tools`, holds only names under `devcontainer-config/` (paraphrased — no quote available because the point is the absence of a match). R1 P3 with `2>&1` printed `Q-548`, then `  → the rules for entries: …/guides/owner-questions.md`.

**Evidence:** `hooks/live-verify-gate.sh:119-128`, `S/fc2-run.log`

---

## Claim 4: "The 'Entry grammar' block of the script's header (up to `# Usage:`) and what `init` writes are hashed as a convention other repos follow (`conv_source` …). Neither changes here."

**Location:** `docs/working/research-2026-12-25-owner-entry-table-check.md:18`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers what is hashed and that all five fingerprints equal `main`'s; does not establish that other repos read them correctly.
**Legibility-target:** for-orchestrator-synthesis

`scripts/lib/migrations.sh:86` reads the block, and lines 91-93 add what `init` writes:

```bash
out="$(awk '/^# Entry grammar/ { on = 1 } on && /^# Usage:/ { e = 1; exit } on { print } END { exit !e }' "$r/scripts/questions.sh")" || return 1
```

(excerpt ends :86; enclosing `conv_source()` continues — read.) R2 E4: `questions 47e9bd8f3916be62` at HEAD and at `main`, "same as main" for all five.

**Evidence:** `scripts/lib/migrations.sh:77-115`, `S/fc2-edge.log`

---

## Claim 5: "`board.sh` takes the first `✗` line of a failed `check` and ignores the output of one that passes … `health-check.sh` prints the output either way."

**Location:** `docs/working/research-2026-12-25-owner-entry-table-check.md:19`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the two scripts that call `check`; does not establish what an agent does with the printed warning.
**Legibility-target:** for-orchestrator-synthesis

```bash
# scripts/lib/board-collect.sh:86-88
if ! out="$(qs check 2>&1)"; then
  WHY="UNREADABLE (questions.sh check: $(first_refusal "$out" "$d"))"; return 3
fi
```

(excerpt ends :88; enclosing `read_main()` continues to :92 — read.) `first_refusal` takes `grep -a -m1 '✗'` (`scripts/lib/board-collect.sh:64`), and `out` is not used after a pass. In `scripts/health-check.sh:1264-1271` both branches run `echo "$out"`. A search for other callers found none that run `check` (paraphrased — no quote available because the claim covers absence of code).

**Evidence:** `scripts/lib/board-collect.sh:61-92`, `scripts/health-check.sh:1258-1272`

---

## Claim 6: "no script calls it. The callers are agents following … none of those texts merges the two streams. `scripts/d6.sh` runs `questions.sh` with both streams left apart. The tests that read the ID … use `run --separate-stderr`."

**Location:** `docs/working/research-2026-12-25-owner-entry-table-check.md:23`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every tracked file outside `docs/`, `runs/` and saved transcripts; does not establish how agents in other repos call it.
**Legibility-target:** for-orchestrator-synthesis

`git grep next-id` finds the four texts named, `scripts/questions.sh` itself, `scripts/harness-feedback.py` with its guide (a different command), and tests (paraphrased — no quote available because the claim covers absence of other matches). `scripts/d6.sh` ends in a plain `exec`, with only stdin redirected:

```bash
exec env -u BASH_ENV -u ENV … bash "$D6_OPT/scripts/$s" "$@" </dev/null
```

(excerpt shortened within the line; the rest was read). An example of the test form is `run --separate-stderr bash "$QS" next-id; [ "$output" = Q-121 ]` (`test/scripts/build-loop-orchestrator.bats:182`).

**Evidence:** `scripts/d6.sh:50-90`, `test/questions-doc.bats:218-230`, `test/questions-doc.bats:389`, `test/questions-doc.bats:632`, `skills/constraints-builder/SKILL.md:105`, `skills/constraints-builder/SKILL.md:345`, `skills/dev-cycle/SKILL.md:165`, `workflows/divergent-design.md:301`, `guides/owner-questions.md:9`

---

## Claim 7: "405 judgment entries, 13 flagged"; the last 100 (Q-404 to Q-547) 0 flagged; numbers only gives 14 and adds Q-170; "All 176 `merge-` entries have a table"

**Location:** `docs/working/research-2026-12-25-owner-entry-table-check.md:31-38`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the stated method on `questions-archive.md` at d1f35fb1; does not re-derive the brief's own "14 of 401", which is only confirmed to be what the brief says.
**Legibility-target:** for-orchestrator-synthesis

R1 P2 repeated the method. It printed 13 "has no options table" lines with exactly the IDs listed, `unchecked: 0`, and `judgment=405 last100=Q-404..Q-547 merge=176`. With the pattern cut to `[0-9]+` it printed `numbers only: 14` and named Q-170, whose archived rows start `| **[A] Keep Docker; …`. No `merge-` entry is among the 13.

**Evidence:** `S/fc2-run.log`, `docs/working/questions-archive.md`

---

## Claim 8: Why each of the 13 is flagged: nine with "options in prose, from before the table became the format (2026-09-17, Q-020)"; Q-121 asks for a fact; Q-254, Q-294 and Q-295 hold their only table in quoted text

**Location:** `docs/working/research-2026-12-25-owner-entry-table-check.md:33-36`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the absence of a table in the nine, their dates, Q-121's question and the quoted tables; "options in prose" holds in the loose sense only, since several of the nine are yes/no questions that never list options.
**Legibility-target:** for-orchestrator-synthesis

The nine were opened on 2026-09-12 or 2026-09-17 and hold no table row (R1 P2 prints them). Q-020's answer is the one that made the table "the format rather than a suggestion". Q-018 reads "backfill from the 104 eligible `fix(...)` commits, or delete the file?"; Q-001 asks only whether a missing source should be fatal. Q-121 says "only you know where you start sessions". The tables in the last three start `> | Option | What it means |`. The dev-cycle skill's rule that such an entry has its own table is at `skills/dev-cycle/SKILL.md:1107`: "then the options table, then `--marker`'s lines verbatim".

**Evidence:** `S/fc2-run.log`, `docs/working/questions-archive.md`, `skills/dev-cycle/SKILL.md:1107-1108`

---

## Claim 9: "The shared fixture … had a judgment entry with no table, and one test there asserts that a clean file draws no `⚠`"; "`scripts/confine-tests.sh --probe` exits 3 here"

**Location:** `docs/working/research-2026-12-25-owner-entry-table-check.md:54-55`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the fixture's effect and the probe's exit and first line; does not establish the result of the full gate, which the doc leaves to the marker commit.
**Legibility-target:** for-orchestrator-synthesis

With `main`'s copy of `test/questions-doc.bats` beside the new script, case 41 (`migrate moves every non-owner entry out …`) fails (R1 P4). It is the case that holds `[[ "$output" != *"⚠"* ]]` (`test/questions-doc.bats:678`). Case 60 also failed there, only because the probe's copy left out files that case reads. At HEAD all 60 pass. R2 E5 printed the quoted line with `exit=3`.

**Evidence:** `S/fc2-run.log`, `S/fc2-edge.log`, `test/questions-doc.bats:665-680`

---

## Claim 10: "Three in this script or its readers and one, FP-194, in a dev-cycle rule whose damage showed in `questions.sh index`" and the four one-phrase descriptions

**Location:** `docs/working/research-2026-12-25-owner-entry-table-check.md:59`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the four entries' text; does not establish that no other logged pattern applies.
**Legibility-target:** for-orchestrator-synthesis

`docs/failure-patterns.md:337` says of FP-194: "an-index-start-marker-in-it-made-questions-index-drop-the-rest-of-the-watch-file". Line 345 (FP-202): "fence-aware-writer-added-beside-readers-that-read-every-line-as-text". Line 348 (FP-205): "a-reader-that-stops-at-the-first-line-it-refuses-so-nothing-after-that-line-was-checked". Line 349 (FP-206): "its-own-fence-and-comment-state-machine-beside-the-shared-fence-reader".

**Evidence:** `docs/failure-patterns.md:337`, `docs/failure-patterns.md:345`, `docs/failure-patterns.md:348-349`

---

## Claim 11: "In other repos no script runs `check` and shows a session its output (the board runs it on the host, and drops the output of a pass) … (the global instructions, the guide, and the dev-cycle and constraints-builder skills do)"

**Location:** `docs/working/research-2026-12-25-owner-entry-table-check.md:67`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers scripts and hooks in this repo and the four named texts, plus the suggested `grep 'options table'` matching both new messages; does not establish the doc's forecasts about whether the warning will help.
**Legibility-target:** for-orchestrator-synthesis

`scripts/dev-cycle.sh:485` runs only `bash "$QS" open`, and no hook names the script (paraphrased — no quote available because the claim covers absence of code). The four texts do say it: "Run `~/.claude/scripts/questions.sh check` before committing an entry" (`global-instructions/CLAUDE.md:117`), "`check` before committing them" (`guides/owner-questions.md:54`), "after `questions.sh index` and `check` in WT" (`skills/dev-cycle/SKILL.md:1472`), "Run its `index` and `check`" (`skills/constraints-builder/SKILL.md:356`). Both messages hold the words "options table" (`scripts/questions.sh:498`, `:500`).

**Evidence:** `scripts/dev-cycle.sh:449-500`, `guides/cross-project-board.md:5`, `scripts/lib/board-collect.sh:74-92`, `global-instructions/CLAUDE.md:117`, `skills/dev-cycle/SKILL.md:1472`, `skills/constraints-builder/SKILL.md:356`

---

## Claim 12: "Everything below the line was moved from there on 2026-12-25. Later edits aside, it is unchanged except that a phrase about where the text sits is gone, another is reworded, and the code fence has a language tag."

**Location:** `guides/owner-questions.md:3`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the guide against the section of the global instructions as it stood before 24b8a144; does not cover other text that commit cut from the global instructions.
**Legibility-target:** for-orchestrator-synthesis

R1 P1 compared the two. The differences are the ones named: "which is also why the whole pattern is here rather than in a workflow doc" is gone, "bar above" became "bar in the global instructions' "/away" section", and the fence is now `text`. The "Gloss every reference" bullet is also absent, which the sentence before says. The one later edit is this branch's sentence in the maintenance bullet.

**Evidence:** `S/fc2-run.log`, `guides/owner-questions.md:1-57`

---

## Claim 13: "`check` is a gate only in claude-workflows itself (`scripts/health-check.sh`); elsewhere nothing runs it for you."

**Location:** `guides/owner-questions.md:54`
**Type:** Architectural
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers who runs `check` outside this repo; the sentence is older than this branch, which only added text after it on the same line.
**Legibility-target:** for-author

It holds for the reader it addresses, an agent about to commit. Read literally, "nothing runs it" misses the owner's board, which runs `check` on every registered project's default branch (`scripts/lib/board-collect.sh:86`):

```bash
if ! out="$(qs check 2>&1)"; then
```

(excerpt ends :86; enclosing `read_main()` continues to :92 — read.) This branch's research doc says so at line 67. A precise version: "elsewhere nothing runs it for you before a commit (the owner's board runs it later and shows only a refusal)".

**Evidence:** `scripts/lib/board-collect.sh:74-92`, `docs/working/research-2026-12-25-owner-entry-table-check.md:67`

---

## Claim 14: "It also warns, without failing, about an open `you: judgment` entry in the questions doc that has no options table, or whose table it could not look for."

**Location:** `guides/owner-questions.md:54`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both warnings and exit 0 when nothing else is wrong; an entry the reader could not place at all gets the older "not placed" message instead, which can be a refusal.
**Legibility-target:** for-orchestrator-synthesis

The condition is `[[ "$status" == OPEN && "$route" == "${ROUTES[0]}" && -n "${tableless[$id]-}" ]]` (`scripts/questions.sh:495`), `ROUTES[0]` is `'you: judgment'` (`scripts/questions.sh:187`), and only the live file fills the array: `[[ "$file" != "$LIVE" ]] || tableless[$id]="$kind$text"` (`scripts/questions.sh:425`). Neither branch sets `rc`. R2 E2 shows each warning with `exit=0`.

**Evidence:** `scripts/questions.sh:402-560`, `S/fc2-edge.log`

---

## Claim 15: Usage text: "warns, and never fails, on an open `you: judgment` entry in questions.md with no options table, or none that could be looked for"; "print the next free Q-NNN (and, on stderr, the path of the rules for entries)"

**Location:** `scripts/questions.sh:32-38`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the two changed usage entries; the rest of the usage block was not re-checked.
**Legibility-target:** for-orchestrator-synthesis

The `check` half rests on the same lines as Claim 14. For `next-id`, the two writes are `printf 'Q-%03d\n' …` and `echo "  → the rules for entries: $(guide)" >&2 || true` (`scripts/questions.sh:655-657`). R3 case 10 compares stdout with `Q-002` exactly and finds the path on stderr.

**Evidence:** `scripts/questions.sh:642-658`, `S/fc2-tests-head.log`, `S/fc2-edge.log`

---

## Claim 16: "guides/ sits beside scripts/ in a checkout and in an installed ~/.claude alike, so it is found from this file."

**Location:** `scripts/questions.sh:98-99`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a checkout and the link layout the installer makes; does not cover a lone copy or link of `questions.sh` placed elsewhere.
**Legibility-target:** for-orchestrator-synthesis

The installer links both directories: `ENTRIES=(skills workflows guides patterns hooks scripts CLAUDE.md)` (`devcontainer-config/link-claude-home.sh:50`), and the payload list holds both (`devcontainer-config/install.sh:146`). In this container `~/.claude/guides` and `~/.claude/scripts` are links into one directory. R3 case 11 runs the script through such links and opens the printed path.

**Evidence:** `scripts/questions.sh:98-100`, `devcontainer-config/link-claude-home.sh:50`, `devcontainer-config/install.sh:146`, `S/fc2-tests-head.log`

---

## Claim 17: "An options table is known by one row, at column 0 (so not in a table quoted with "> "), whose first cell starts with … the [1] of the guide's format, bold or not, or a letter, as an older entry has (Q-170)."

**Location:** `scripts/questions.sh:328-331`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the pattern as mawk receives it through `-v`; does not establish that a matching row belongs to a real options table (an accepted limit) or the behavior of another awk.
**Legibility-target:** for-orchestrator-synthesis

The source is `OPTION_ROW='^\\|[ \\t]*[*]*\\[([0-9]+|[A-Za-z])\\]'` (`scripts/questions.sh:331`), and `-v` turns each `\\` into `\`. R2 E1: `| **[1] a** |`, `|[1] a|`, a tab before `[12]` and `| **[A] a** |` are taken. `[ab]`, a code-quoted `[1]`, an indented row, a `> ` row and a `[1]` in the second cell are not.

**Evidence:** `scripts/questions.sh:328-371`, `S/fc2-edge.log`

---

## Claim 18: "An entry with a section and no OPTION_ROW outside a fence also gets "ID<TAB>n<TAB>why": why is empty, or one of those two reasons when the reader stopped before or at the line that ends the entry"

**Location:** `scripts/questions.sh:340-343`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers when the line is printed and each value of `why`; "a section" includes the empty one above the first `## ` heading, and duplicate IDs were not probed.
**Legibility-target:** for-orchestrator-synthesis

```awk
# scripts/questions.sh:349-352
function ends() {   # the entry being read ends here
    if (cur != "" && !tabled) print cur "\tn\t" (odd ? "odd " odd " " oddwhy : infence ? "open " fline : "")
    cur = ""
}
```

(excerpt ends :352; enclosing `entry_sections()` continues to :371 — read.) R2 E2 gave an empty `why` for an entry that ends before the refused line, `odd 27 comment` for a refused line inside the entry, `odd 20 comment` when the refused line is the `## ` heading that ends it, `open 18` for a fence that never closes, and no `n` line when the row came first.

**Evidence:** `scripts/questions.sh:333-371`, `scripts/lib/dev-cycle-read.sh:288-319`, `S/fc2-edge.log`

---

## Claim 19: The other consumer of `entry_sections`, `cmd_migrate`, is unaffected by the `n` lines

**Location:** `scripts/questions.sh:808-811`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both call sites of `entry_sections` in the repo; does not re-check the rest of `migrate`.
**Legibility-target:** for-orchestrator-synthesis

The loop skips every kind but `h`: `[[ "$kind" == h && ! "$h" =~ ^\#\#\ Open[[:space:]]*$ ]] || continue` (`scripts/questions.sh:809`). A search finds only this call and the one in `cmd_check` (paraphrased — no quote available because the claim covers absence of other callers). R2 E3 ran `migrate` from HEAD and from `main` on the same input, with tableless entries: "identical output and file".

**Evidence:** `scripts/questions.sh:421`, `scripts/questions.sh:745-812`, `S/fc2-edge.log`

---

## Claim 20: "Only a warning: no session should stop on this. An entry that could not be placed is named below, and one inside a fence is an example."

**Location:** `scripts/questions.sh:493-494`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the warning's effect on `rc`, the unplaced entry and an entry in a closed fence; does not establish that the other checks treat a fenced entry as an example (they still read it).
**Legibility-target:** for-orchestrator-synthesis

An unplaced entry gets a `u` line and no `n` line, and is reported by the branch `elif [[ "$place" == u* ]]; then` (`scripts/questions.sh:509`). R2 E2: Q-003 drew only "not placed in a section", and Q-009 in a closed fence drew no table warning.

**Evidence:** `scripts/questions.sh:493-522`, `S/fc2-edge.log`

---

## Claim 21: The two messages: "whether it has an options table is unchecked: …; the format: …" and "has no options table: no row outside a code fence starts like '| **[1] name**'. A question with no options to weigh goes to 'you: terminal' instead. The format: …"

**Location:** `scripts/questions.sh:498-500`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the messages against the code and the guide; the example row does not mention that a letter or plain `[1]` also counts, and "like" does not deny it.
**Legibility-target:** for-orchestrator-synthesis

The guide says the same about the route: "Omit it only when the question has no option space (a fact only they can supply), and then the entry is a `you: terminal` paste instead" (`guides/owner-questions.md:34-35`). Its format row is `| **[1] <name>** | …` (`guides/owner-questions.md:22`). R2 E2 shows both messages with the reason in words and the guide's path. An entry whose only table is indented or quoted is flagged, and the message is true of it, since no row starts that way.

**Evidence:** `guides/owner-questions.md:12-35`, `scripts/questions.sh:373-386`, `S/fc2-edge.log`

---

## Claim 22: "The ID is out: a stderr that cannot be written does not fail the command."

**Location:** `scripts/questions.sh:656`
**Type:** Error-handling
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a closed stderr, a full device and a pipe whose reader has gone; does not cover a stdout that cannot be written.
**Legibility-target:** for-author

The guard is `echo "  → the rules for entries: $(guide)" >&2 || true` (`scripts/questions.sh:657`). In R1 P3 `2>&-` and `2>/dev/full` both print the ID and exit 0, as the comment says. When stderr is a pipe with no reader, bash dies of SIGPIPE before `|| true` can act: the probe printed return code `-13` (141 in a shell), with the ID already on stdout. "The ID is out" holds in all three. A precise version: "a stderr that is closed or full does not fail the command". No caller in the repo pipes stderr (Claim 6).

**Evidence:** `scripts/questions.sh:642-658`, `S/fc2-run.log`

---

## Claim 23: "Every test that expects no warning first changes one thing and expects one, so a check that never warns fails here too."

**Location:** `test/scripts/questions-table.bats:3-6`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the order of `warned` and `quiet` in each case; in the fence-reader case the warning expected first is the "unchecked" one.
**Legibility-target:** for-orchestrator-synthesis

Each case with a `quiet` has an earlier `warned`, or in case 8 two earlier "unchecked" assertions (paraphrased — no quote available because the pattern spans eight cases). `main`'s script never gives this warning, and every case fails on it (R4).

**Evidence:** `test/scripts/questions-table.bats:34-112`, `S/fc2-tests-mainscript.log`

---

## Claim 24: The eleven test names and the comments on `live`, `warned` / `quiet`, "refused in this file, for their route alone", and "The table comes before the line the reader stops at: seen, so no warning"

**Location:** `test/scripts/questions-table.bats:21-141`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each name against its case's body; `quiet` is stricter than its comment, since it refuses any "options table" text and not only the warning about Q-001.
**Legibility-target:** for-orchestrator-synthesis

All 11 pass (R3), and each body asserts what its name says. For the routes, the case checks `[[ "$stderr" == *"route '$r' is refused"* && "$stderr" != *"options table"* ]]` with status 1 (`test/scripts/questions-table.bats:87`). For the answered entry, it runs `archive` and confirms the move with `grep -q '^### Q-001 ' "$QUESTIONS_ARCHIVE"` (`test/scripts/questions-table.bats:72`).

**Evidence:** `test/scripts/questions-table.bats:21-141`, `S/fc2-tests-head.log`

---

## Claim 25: "All 11 fail on the script as it stands."

**Location:** commit 700b2d57 (message)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that commit's test file against `main`'s `scripts/` and `guides/`; does not say which assertion fails in each case.
**Legibility-target:** for-orchestrator-synthesis

R4 printed `1..11` and eleven `not ok` lines, exit 1. HEAD's version of the file gives the same result on `main`'s script.

**Evidence:** `S/fc2-tests-mainscript.log`

---

## Claim 26: "Over the archive's 405 judgment entries the pattern flags 13, all rightly, and none of the last 100. … all 176 in the archive have a table."

**Location:** commit f33239db (message)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the figures at HEAD's pattern, which is the same as that commit's; "rightly" is judged against the guide's format, as in Claim 8.
**Legibility-target:** for-orchestrator-synthesis

The figures are those of Claim 7. The `OPTION_ROW` line is unchanged context in 35204076's diff and absent from 2f6eb18c's (paraphrased — no quote available because the claim covers absence of a change).

**Evidence:** `S/fc2-run.log`, `scripts/questions.sh:331`

---

## Claim 27: The three later messages: 35204076 ("the guide's path is computed only where it is printed … C6 and C7 declined, with override-log rows"), a9a4feaf ("adds the failure-pattern skip line"), 2f6eb18c ("Both warnings name the guide, the first also the route … `next-id` succeeds with a closed stderr … A2 and A3 make a third pass due")

**Location:** commits 35204076, a9a4feaf, 2f6eb18c (messages)
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each statement against its diff, the rubric's rows and the override log; "the first" is the no-table warning, which is the second of the two in the source.
**Legibility-target:** for-orchestrator-synthesis

35204076 replaces the variable set at load, `GUIDE="$(realpath …)"`, with `guide() { realpath …; }` (`scripts/questions.sh:100`). `docs/reviews/override-log.md` has two new rows, for C6 and C7, and the rubric marks the other named rows fixed. a9a4feaf changes only the research doc, two lines added and one removed. For 2f6eb18c, R1 P3 shows `next-id` with `2>&-` exiting 0, and both messages hold `$(guide)` (`scripts/questions.sh:498`, `:500`).

**Evidence:** `scripts/questions.sh:98-100`, `scripts/questions.sh:493-502`, `docs/reviews/override-log.md:80-81`, `docs/reviews/code-review-rubric-2026-12-25-owner-entry-table-check.md`, `S/fc2-run.log`

---

## Claims Requiring Attention

### Incorrect

None.

### Stale

None.

### Mostly Accurate

- **Claim 13** (`guides/owner-questions.md:54`): "elsewhere nothing runs it for you" leaves out the owner's board, which runs `check` on each project. The sentence is older than this branch.
- **Claim 22** (`scripts/questions.sh:656`): true for a closed or full stderr; a stderr pipe with no reader still ends the command by SIGPIPE (141), after the ID is printed. Narrow the comment to "closed or full".

### Unverifiable

None.

## Goal-Alignment Note

- Success criterion (restated verbatim): a report saved to the path given last, structured per the code-fact-check skill.
- Answered: yes, all ten points of the brief are covered
- Out of scope: the plan's token figures, the research doc's forecasts, and code quality
- Escalate: nothing
