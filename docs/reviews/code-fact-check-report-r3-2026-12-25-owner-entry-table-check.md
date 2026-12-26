# Code Fact-Check Report

Commit: 2f6eb18c

**Repository:** /workspace/.worktrees/wt-2026-12-25-owner-entry-table-check (branch feat/owner-entry-table-check)
**Scope:** whole branch, `git diff main...HEAD`, without docs/reviews/
**Checked:** 2026-12-25
**Total claims checked:** 27
**Summary:** 24 verified, 3 mostly accurate, 0 stale, 0 incorrect, 0 unverifiable

The hallucination pattern log was read; no claim matches a logged pattern, and none is added.

**Executed runs.** The review rules allow only this report file in the repo, so raw output is in the scratch directory `/tmp/claude-1000/s/537453374749/scratchpad/2026-12-25-owner-entry-table-check/`, called SCRATCH below. All ran with cwd at the worktree root. awk here is mawk.

| Run | Command | Exit | Time (-08:00) | Output |
|---|---|---|---|---|
| A | `timeout 580 bash SCRATCH/r3-probe-a.sh` | 0 | 2026-12-25 18:38:21 to 18:39:35 | `SCRATCH/r3-probe-a.log`; bats logs in `SCRATCH/r3.VWx2kj/` |
| B | `timeout 170 bash SCRATCH/r3-probe-b.sh` | 0 | 2026-12-25 18:39:35 to 18:39:44 | `SCRATCH/r3-probe-b.log` |
| C | `python3 SCRATCH/r3-probe-c.py` | 0 | 2026-12-25, after 18:40:45 | `SCRATCH/r3-probe-c.log` |
| D | `timeout 175 bats test/questions-doc.bats` | 0 | 2026-12-25, ended 18:40:45 | `SCRATCH/r3-qdoc.log` (60 ok, 0 not ok) |

---

## Claim 1: "Each is a bats case that also asserts the exit status and that fails on the old script."

**Location:** `docs/working/plan-2026-12-25-owner-entry-table-check.md:19`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the 11 cases at HEAD run against main's `scripts/` and against HEAD's; does not establish that each case fails for the reason its name gives, since a case stops at its first failing assertion.
**Legibility-target:** for-orchestrator-synthesis

Run A: HEAD's test file on main's script gave `ok 0 not ok 11`, and on HEAD's script `ok 11 not ok 0`. The exit status is asserted directly or through the helpers, as in `quiet() { check; [ "$status" -eq 0 ] && ...` (`test/scripts/questions-table.bats:32`).

**Evidence:** `test/scripts/questions-table.bats:28-141`, `SCRATCH/r3-probe-a.log`, `SCRATCH/r3.VWx2kj/bats-oldHEAD.log`, `SCRATCH/r3.VWx2kj/bats-new.log`

---

## Claim 2: The failure-mode guards, and "Agents that run `next-id 2>&1` see two lines. The second starts with blanks and no `Q-`."

**Location:** `docs/working/plan-2026-12-25-owner-entry-table-check.md:21-32`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the four named guard cases and the text of the two lines; does not establish the exit status of a merged pipeline whose reader leaves early (Claim 24).
**Legibility-target:** for-orchestrator-synthesis

The four guard cases exist and pass (run A). `warned()` asserts `[ "$status" -eq 0 ]` (`test/scripts/questions-table.bats:31`), and the `next-id` case compares stdout with `[ "$output" = Q-002 ]` (`:124`). Run B's stderr line is `  → the rules for entries: /workspace/...`, which starts with blanks and holds no `Q-`.

**Evidence:** `test/scripts/questions-table.bats:31`, `test/scripts/questions-table.bats:102-141`, `SCRATCH/r3-probe-b.log`

---

## Claim 3: "no enforcement file by `hooks/live-verify-gate.sh`'s lists, under 500 lines, advisory output"

**Location:** `docs/working/plan-2026-12-25-owner-entry-table-check.md:30`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the gate's two path lists and the size of the code, guide and test diff; does not judge whether a pre-mortem would have been useful.
**Legibility-target:** for-orchestrator-synthesis

The gate's lists are `enforcement='^devcontainer-config/(...)|^scripts/cc-mod-check\.sh$'` (`hooks/live-verify-gate.sh:119`, alternatives elided here) and `host_tools`, which starts `'^devcontainer-config/(cc-exit-scan\.sh|` (same file, further down). No file of the branch is under `devcontainer-config/`, and none is `scripts/cc-mod-check.sh`. `git diff --numstat` gives 191 added and 11 deleted lines over scripts, guides and tests (paraphrased — no quote available because the figure is a sum of command output).

**Evidence:** `hooks/live-verify-gate.sh:113-128`

---

## Claim 4: `parse_entries` reads every line as text, `entry_sections` uses the shared fence reader, warnings and refusals both go to stderr, and `cmd_next_id` prints one line on stdout

**Location:** `docs/working/research-2026-12-25-owner-entry-table-check.md:10-13`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers `cmd_check`, `section_problem`, `parse_entries`, `entry_sections` and `cmd_next_id`, each read whole; does not cover the message streams of other subcommands (`migrate` prints its `!` notes on stdout).
**Legibility-target:** for-orchestrator-synthesis

`entry_sections` runs `awk -v row="$OPTION_ROW" "$FENCE_AWK"'` (`scripts/questions.sh:348`; excerpt ends :348; enclosing `entry_sections()` continues to :371 — read). `parse_entries` has no fence state (paraphrased — no quote available because the claim is an absence). Every `⚠` and `✗` line in `cmd_check` ends in `>&2`, for example `echo "  ✗ duplicate id: $id" >&2; rc=1` (`scripts/questions.sh:460`). The ID line is `printf 'Q-%03d\n' $(( 10#${max:-0} + 1 ))` (`:655`).

**Evidence:** `scripts/questions.sh:347-371`, `scripts/questions.sh:402-555`, `scripts/questions.sh:647-658`

---

## Claim 5: "The \"Entry grammar\" block of the script's header (up to `# Usage:`) and what `init` writes are hashed ... Neither changes here."

**Location:** `docs/working/research-2026-12-25-owner-entry-table-check.md:18`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the `questions` convention's fingerprint at main and at HEAD; does not cover the other conventions.
**Legibility-target:** for-orchestrator-synthesis

`conv_source` reads `awk '/^# Entry grammar/ { on = 1 } on && /^# Usage:/ { e = 1; exit } on { print } ...'` (`scripts/lib/migrations.sh:86`) and then the files `init` creates (`:91-93`). Run A printed `questions 47e9bd8f3916be62` for both main's scripts and HEAD's. That is also the newest registry line's value (`scripts/lib/migrations.sh:155`).

**Evidence:** `scripts/lib/migrations.sh:77-115`, `scripts/lib/migrations.sh:155`, `SCRATCH/r3-probe-a.log`

---

## Claim 6: "`board.sh` takes the first `✗` line of a failed `check` and ignores the output of one that passes ... `health-check.sh` prints the output either way."

**Location:** `docs/working/research-2026-12-25-owner-entry-table-check.md:19`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the board's `read_main` and `first_refusal` and the health check's `check_questions_doc`; does not cover a `check` that fails with no `✗` line, where `first_refusal` falls back to the first output line.
**Legibility-target:** for-orchestrator-synthesis

The board runs `if ! out="$(qs check 2>&1)"; then` and uses `$out` only in that branch (`scripts/lib/board-collect.sh:86-88`), through `grep -a -m1 '✗' <<< "$1" || head -n1 <<< "$1"` (`:64`). In the health check both branches run `echo "$out"` (`scripts/health-check.sh:1267-1269`).

**Evidence:** `scripts/lib/board-collect.sh:61-92`, `scripts/health-check.sh:1258-1272`

---

## Claim 7: Callers of `next-id`: "no script calls it", four texts name it, none merges the streams, `d6.sh` leaves both apart, and the tests that read the ID use `run --separate-stderr`

**Location:** `docs/working/research-2026-12-25-owner-entry-table-check.md:23`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers a search of the repo, hidden files included, outside docs/, runs/ and transcripts; does not establish what an agent types, which may merge the streams.
**Legibility-target:** for-orchestrator-synthesis

The hits are the guide, `workflows/divergent-design.md:301`, `skills/constraints-builder/SKILL.md:105` and `:345`, `skills/dev-cycle/SKILL.md:165`, the script itself, tests, and the unrelated `harness-feedback.py` (paraphrased — no quote available because the claim covers the absence of other grep results). d6 ends in `exec env -u BASH_ENV ... bash "$D6_OPT/scripts/$s" "$@" </dev/null` (`scripts/d6.sh`, last line), with no output redirection. `test/questions-doc.bats` also runs `next-id` in a loop over subcommands that must fail; it reads no ID, and uses `run --separate-stderr` too.

**Evidence:** `scripts/d6.sh:76`, `test/questions-doc.bats:219-228`, `test/questions-doc.bats:389`, `test/questions-doc.bats:424-425`, `test/questions-doc.bats:632`, `test/scripts/build-loop-orchestrator.bats:182`

---

## Claim 8: "405 judgment entries, 13 flagged"; the last 100 in file order are Q-404 to Q-547 with 0 flagged; all 176 `merge-` entries have a table

**Location:** `docs/working/research-2026-12-25-owner-entry-table-check.md:31-38`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the archive at d1f35fb1 with every status set to OPEN, read by HEAD's `check`; does not show that each unflagged entry's table has the guide's four columns.
**Legibility-target:** for-orchestrator-synthesis

Run A repeated the documented method and printed `entries 493 judgment 405 last100 Q-404 Q-547` and `merge- all 176 judgment merge- 176`. It gave 13 "has no options table" lines and 0 "unchecked" ones. The IDs are Q-001, 002, 003, 004, 007, 017, 018, 020, 021, 121, 254, 294 and 295, the doc's list exactly. None has a slug starting `merge-`.

**Evidence:** `docs/working/questions-archive.md:1`, `SCRATCH/r3-probe-a.log`

---

## Claim 9: "A pattern of numbers only gives 14 too: it adds Q-170, whose options are lettered `[A]` to `[D]`."

**Location:** `docs/working/research-2026-12-25-owner-entry-table-check.md:37`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the shipped script with only the letter alternative removed; does not reproduce how the brief's own 14 of 401 was counted.
**Legibility-target:** for-orchestrator-synthesis

Run A's altered copy flagged 14: the 13 of Claim 8 and Q-170. That entry's rows start `| **[A] Keep Docker; amend 015; verify-before-merge** (recommended) |` and go on to `| **[D] Sidecar egress proxy** |` (quoted in run A's log from the archive at d1f35fb1). The brief does say "14 of 401".

**Evidence:** `docs/working/briefs/2026-12-25-owner-entry-table-check.md:12`, `SCRATCH/r3-probe-a.log`

---

## Claim 10: The reasons given for the 13 flags

**Location:** `docs/working/research-2026-12-25-owner-entry-table-check.md:33-36`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the text of the 13 entries at d1f35fb1; "options in prose" is read loosely, since several of the nine early ones ask a yes/no question and do not list options.
**Legibility-target:** for-orchestrator-synthesis

The nine early entries were opened on 2026-09-12 or 2026-09-17 and hold no table row (paraphrased — no quote available because the claim is an absence over nine entries). Q-121 asks "Answer yes (name the paths) or no", with "only you know where you start sessions". In Q-254, Q-294 and Q-295 the only table lines start `> | Option |`. The skill now says of a blocked or stopped entry "then the options table, then `--marker`'s lines verbatim" (`skills/dev-cycle/SKILL.md:1107`).

**Evidence:** `skills/dev-cycle/SKILL.md:1102-1110`, `guides/owner-questions.md:29-35`, `SCRATCH/r3-probe-a.log`

---

## Claim 11: "`scripts/confine-tests.sh --probe` exits 3 here: `confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run.`"

**Location:** `docs/working/research-2026-12-25-owner-entry-table-check.md:55`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the probe in this container; does not establish the full suite's result, which the doc leaves to a later marker commit.
**Legibility-target:** for-orchestrator-synthesis

Run B printed that exact first line, then `probe exit 3`.

**Evidence:** `SCRATCH/r3-probe-b.log`

---

## Claim 12: The shared fixture "had a judgment entry with no table, and one test there asserts that a clean file draws no `⚠`. The fixture entry now has a table."

**Location:** `docs/working/research-2026-12-25-owner-entry-table-check.md:54`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers main's `test/questions-doc.bats` on HEAD's script, and HEAD's file on HEAD's script; does not cover other suites that build questions files of their own.
**Legibility-target:** for-orchestrator-synthesis

With main's fixture, the case "migrate moves every non-owner entry out without losing text, and is idempotent" fails at `[[ "$output" != *"⚠"* ]]` (`test/questions-doc.bats:678`), showing the new warning about Q-001. A second case failed only because the probe's partial copy lacked `global-instructions/`. HEAD's file passes 60 of 60 (run D).

**Evidence:** `test/questions-doc.bats:32-40`, `test/questions-doc.bats:657-678`, `SCRATCH/r3.VWx2kj/bats-qdmain.log`, `SCRATCH/r3-qdoc.log`

---

## Claim 13: The descriptions of FP-194, FP-202, FP-205 and FP-206, and the skip line for this branch's fix commits

**Location:** `docs/working/research-2026-12-25-owner-entry-table-check.md:52-59`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the four library lines and the branch's two fix commits; does not judge whether a fix deserved an entry.
**Legibility-target:** for-orchestrator-synthesis

FP-205's line reads "new-refusal-asked-a-reader-that-stops-at-the-first-line-it-refuses-so-nothing-after-that-line-was-checked" (`docs/failure-patterns.md:348`), and FP-206's "its-own-fence-and-comment-state-machine-beside-the-shared-fence-reader-read-four-shapes-differently" (`:349`). FP-202 is the "fence-aware-writer-added-beside-readers-that-read-every-line-as-text" (`:345`), and FP-194 the withheld rule whose gap "made-questions-index-drop-the-rest-of-the-watch-file" (`:337`).

**Evidence:** `docs/failure-patterns.md:337`, `docs/failure-patterns.md:345-349`

---

## Claim 14: "For the dev cycle": the one-file `grep`, and the Limit that in other repos no script runs `check` and shows a session its output

**Location:** `docs/working/research-2026-12-25-owner-entry-table-check.md:61-67`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the callers of `check` in scripts, hooks, devcontainer-config, skills, workflows and the global instructions; does not test the prediction about later entries.
**Legibility-target:** for-orchestrator-synthesis

Both warnings hold the words `options table` (`scripts/questions.sh:498`, `:500`), so the `grep` finds either. The only scripts that run `check` are the board (Claim 6; "**Host only.**", `guides/cross-project-board.md:5`) and this repo's health check. The texts named do tell a session to run it: "Run `~/.claude/scripts/questions.sh check` before committing an entry" (`global-instructions/CLAUDE.md:117`), "Run its `index` and `check`" (`skills/constraints-builder/SKILL.md:356`), and `skills/dev-cycle/SKILL.md:1472`.

**Evidence:** `scripts/questions.sh:495-502`, `scripts/lib/board-collect.sh:86`, `scripts/health-check.sh:1264-1266`, `skills/dev-cycle/SKILL.md:1472-1474`

---

## Claim 15: "Later edits aside, it is unchanged except that a phrase about where the text sits is gone, another is reworded, and the code fence has a language tag."

**Location:** `guides/owner-questions.md:3`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a diff of the guide's body against the section as it stood before commit 24b8a144; does not cover the instructions' other moved sections.
**Legibility-target:** for-orchestrator-synthesis

Run C's diff for main has four hunks: the fence tag; the phrase "which is also why the whole pattern is here rather than in a workflow doc" gone; "above" reworded to "in the global instructions' \"/away\" section"; and the "Gloss every reference" bullet absent, which the header says stays behind. At HEAD the only further hunk is this branch's sentence.

**Evidence:** `guides/owner-questions.md:3-57`, `SCRATCH/r3-probe-c.log`

---

## Claim 16: "It also warns, without failing, about an open `you: judgment` entry in the questions doc that has no options table, or whose table it could not look for."

**Location:** `guides/owner-questions.md:54`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers placed and unplaced open judgment entries of the live file; does not cover the accepted silencing rows (override log, C7).
**Legibility-target:** for-author

True for every entry that starts above the line the fence reader stops at. An entry that starts after that line is also one "whose table it could not look for", but it gets no table warning. If it was opened on or after 2026-10-30, `check` fails and names only its placement. Run B, first case, with Q-001 holding the refused line and a table-less Q-002 after it:

```text
⚠ Q-001: whether it has an options table is unchecked: line 19 is a fence-like line ...
✗ Q-002 in live.md: not placed in a section, so where it sits is unchecked: line 19 ...
exit 1
```

The cause is that the `n` line is printed only for an entry that got a section: `if (!f) { ends(); cur = p[1]; tabled = 0; print p[1] "\th\t" head }` (`scripts/questions.sh:359`; excerpt ends :359; enclosing `entry_sections()` continues to :371 — read). Fixing the refused line brings the table check back, so the practical effect is small. Precise version: "..., or whose table it could not look for because the fence reader stopped inside the entry".

**Evidence:** `scripts/questions.sh:347-371`, `scripts/questions.sh:493-510`, `SCRATCH/r3-probe-b.log`

---

## Claim 17: "warns, and never fails, on an open `you: judgment` entry in questions.md with no options table, or none that could be looked for"

**Location:** `scripts/questions.sh:32-34`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the usage text for `check`; that the table warning itself never changes the exit status is confirmed; does not re-verdict the older placement wording above it.
**Legibility-target:** for-author

The same gap as Claim 16. The warning branch sets no `rc` (`scripts/questions.sh:495-502`, whose two `echo` lines end in `>&2` with nothing after), so it never fails the run. But an unplaced entry has "none that could be looked for" and gets the `✗ ... not placed in a section` line and exit 1, with no table warning. The comment at the code states the exclusion: "An entry that could not be placed is named below" (`scripts/questions.sh:493-494`). The usage text's preceding clause covers the placement refusal, which softens the mismatch.

**Evidence:** `scripts/questions.sh:29-34`, `scripts/questions.sh:493-510`, `SCRATCH/r3-probe-b.log`

---

## Claim 18: "print the next free Q-NNN (and, on stderr, the path of the rules for entries)"

**Location:** `scripts/questions.sh:37-38`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both streams of a successful `next-id`; does not establish that the printed file exists in an install older than the guide.
**Legibility-target:** for-orchestrator-synthesis

Run B: stdout `Q-002`, stderr `  → the rules for entries: /workspace/.worktrees/.../guides/owner-questions.md`, exit 0.

**Evidence:** `scripts/questions.sh:647-658`, `SCRATCH/r3-probe-b.log`

---

## Claim 19: "guides/ sits beside scripts/ in a checkout and in an installed ~/.claude alike, so it is found from this file."

**Location:** `scripts/questions.sh:98-99`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a checkout, a linked layout (test) and this container's installed links; does not cover a lone symlink to `questions.sh` in a directory with no `guides/` beside it.
**Legibility-target:** for-orchestrator-synthesis

The function is `realpath -m -- "$(dirname -- "${BASH_SOURCE[0]}")/../guides/owner-questions.md"` (`scripts/questions.sh:100`). Here the installed `guides` and `scripts` are links to `/opt/claude-workflows/guides` and `/opt/claude-workflows/scripts` (run B). The installed-layout test opens the printed path and passes. The current install has neither this script version nor the guide yet, so the two arrive together at the next release.

**Evidence:** `scripts/questions.sh:98-100`, `test/scripts/questions-table.bats:129-141`, `SCRATCH/r3-probe-b.log`

---

## Claim 20: "An options table is known by one row, at column 0 ..., whose first cell starts with what the owner answers: the [1] of the guide's format, bold or not, or a letter"

**Location:** `scripts/questions.sh:328-330`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the regex as mawk receives it through `-v`; does not establish gawk's or BSD awk's reading, or that a matching row is a real table (accepted, C7).
**Legibility-target:** for-orchestrator-synthesis

After `-v` escape processing awk holds `^\|[ \t]*[*]*\[([0-9]+|[A-Za-z])\]` (run B). It matched `| **[1] a** |`, `| [12] a |`, `|[A] a |`, a tab-padded `[b]` cell and `| *[1]* |`. It did not match an indented row, a `> ` row, `| [ab] x |`, `| 1 [1] |` or `| (1) |`. Q-170 is lettered (Claim 9).

**Evidence:** `scripts/questions.sh:328-331`, `SCRATCH/r3-probe-b.log`

---

## Claim 21: "An entry with a section and no OPTION_ROW outside a fence also gets \"ID<TAB>n<TAB>why\": why is empty, or one of those two reasons when the reader stopped before or at the line that ends the entry"

**Location:** `scripts/questions.sh:340-343`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a stop inside the entry, at its ending heading, after a later heading, and an unclosed fence; does not cover files with duplicate IDs, which `check` refuses.
**Legibility-target:** for-orchestrator-synthesis

The line is printed by `if (cur != "" && !tabled) print cur "\tn\t" (odd ? "odd " odd " " oddwhy : infence ? "open " fline : "")` (`scripts/questions.sh:350`; excerpt ends :350; enclosing `entry_sections()` continues to :371 — read). Run B: a refused line inside the entry, a refused ending heading (`## Notes <!-- x`) and a fence never closed each gave "unchecked" with the right line number. A refused line after a later heading gave the plain "has no options table". A table above the refused line gave no warning.

**Evidence:** `scripts/questions.sh:333-371`, `scripts/lib/dev-cycle-read.sh:288-319`, `SCRATCH/r3-probe-b.log`

---

## Claim 22: "Only a warning: no session should stop on this. An entry that could not be placed is named below, and one inside a fence is an example."

**Location:** `scripts/questions.sh:493-494`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the exit status of the warning, an unplaced entry and an entry in a closed fence; does not cover an entry in a fence that never closes, which is unplaced and not an example.
**Legibility-target:** for-orchestrator-synthesis

The branch leaves `rc` alone (Claim 17). Unplaced entries reach `elif [[ "$place" == u* ]]; then` and `section_problem` (`scripts/questions.sh:509-510`; excerpt ends :510; enclosing `cmd_check()` continues to :555 — read). In run B a table-less entry in a closed fence drew no table warning and exit 0.

**Evidence:** `scripts/questions.sh:402-555`, `SCRATCH/r3-probe-b.log`

---

## Claim 23: The wording of the two warnings: "no row outside a code fence starts like '| **[1] name**'. A question with no options to weigh goes to 'you: terminal' instead", and "whether it has an options table is unchecked: WHY; the format: PATH"

**Location:** `scripts/questions.sh:498-500`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the messages against the reader and the guide; "starts like" is read as an example of the form, since `| [1]` and `| [A]` also count.
**Legibility-target:** for-orchestrator-synthesis

The first message is printed only when `why` is empty, that is, when the whole entry was read with no matching row outside a fence (Claim 21). A quoted row starts with `>`, so the sentence holds for it too. The route advice matches the guide: "Omit it only when the question has no option space (a fact only they can supply), and then the entry is a `you: terminal` paste instead" (`guides/owner-questions.md:34-35`). Both messages end in the guide's path, and that file holds the format.

**Evidence:** `scripts/questions.sh:495-502`, `guides/owner-questions.md:11-35`, `SCRATCH/r3-probe-b.log`

---

## Claim 24: "The ID is out: a stderr that cannot be written does not fail the command."

**Location:** `scripts/questions.sh:656`
**Type:** Error-handling
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a closed stderr, a full device and a pipe whose reader has gone; does not cover a failing stdout.
**Legibility-target:** for-author

The code is `echo "  → the rules for entries: $(guide)" >&2 || true` (`scripts/questions.sh:657`). `|| true` catches a write error, and run B gave exit 0 with `Q-002` for `2>&-` and for `2>/dev/full`. It cannot catch SIGPIPE. With stderr on a pipe whose reader has left, the shell is killed after printing the ID: return code -13, stdout still `Q-002`. The everyday form is `questions.sh next-id 2>&1 | head -n1`, where the status of `next-id` was 141 in 5 of 5 runs. Main's script gave 0 in 3 of 3. It shows only under `pipefail` or `PIPESTATUS`, and the ID is right each time. No caller in the repo merges the streams (Claim 7).

Precise version: "a closed or full stderr does not fail the command; a pipe whose reader has left still ends it with SIGPIPE, after the ID".

**Evidence:** `scripts/questions.sh:647-658`, `SCRATCH/r3-probe-b.log`

---

## Claim 25: The other consumer of `entry_sections`, `cmd_migrate`, is unaffected by the new line kind (from the fact-check brief)

**Location:** `scripts/questions.sh:808-811`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `migrate` on a file with misplaced, table-less and watch entries; does not cover installed copies of older scripts.
**Legibility-target:** for-orchestrator-synthesis

`entry_sections` is called only in `cmd_check` (`:421`) and `cmd_migrate` (`:811`). The latter keeps only `h` lines: `[[ "$kind" == h && ! "$h" =~ ^\#\#\ Open[[:space:]]*$ ]] || continue` (`:809`). In run B main's script and HEAD's printed the same lines, exited 0 and left files with the same checksum.

**Evidence:** `scripts/questions.sh:743-812`, `SCRATCH/r3-probe-b.log`

---

## Claim 26: Test names and comments, including "Every test that expects no warning first changes one thing and expects one, so a check that never warns fails here too."

**Location:** `test/scripts/questions-table.bats:4-7`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all 11 cases, read whole and run; "draws no warning" in two names means the options-table warning, since an ANSWERED entry in the live file still draws the older archive reminder.
**Legibility-target:** for-orchestrator-synthesis

Every case that calls `quiet` first calls `warned`, or in the fence-reader case asserts the "unchecked" warning (paraphrased — no quote available because the claim spans seven cases). `quiet` tests `[[ "$stderr" != *"options table"* ]]` (`test/scripts/questions-table.bats:32`), so it covers both wordings. All 11 pass at HEAD and all 11 fail on main's script (run A).

**Evidence:** `test/scripts/questions-table.bats:1-141`, `SCRATCH/r3-probe-a.log`

---

## Claim 27: The five commit messages, including "All 11 fail on the script as it stands."

**Location:** commits 700b2d57, f33239db, 35204076, a9a4feaf, 2f6eb18c
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the statements about code, counts and files; does not verify how the review passes were run.
**Legibility-target:** for-orchestrator-synthesis

- 700b2d57: its own test file on main's script and lib gave `ok 0 not ok 11` (run A). `test/questions-doc.bats` is past 1,000 lines (1,068 at HEAD, 4 of them this branch's).
- f33239db: 405, 13, none of the last 100 and 176 are confirmed (Claim 8), and the fixture reason by Claim 12.
- 35204076: the override log has the two rows it names (`docs/reviews/override-log.md:80-81`).
- a9a4feaf: changes the research doc only, 2 lines added and 1 removed.
- 2f6eb18c: both warnings name the guide, and the first names the route (Claim 23). `next-id` succeeds with a closed stderr (Claim 24; the message says "closed", which is exact).

**Evidence:** `docs/reviews/override-log.md:80-81`, `scripts/questions.sh:495-502`, `SCRATCH/r3-probe-a.log`, `SCRATCH/r3.VWx2kj/bats-old700.log`

---

## Claims Requiring Attention

### Incorrect
None.

### Stale
None.

### Mostly Accurate
- **Claim 16** (`guides/owner-questions.md:54`): an entry that starts after the line the fence reader stops at gets no table warning, and may be refused for its placement; say the reader stopped inside the entry.
- **Claim 17** (`scripts/questions.sh:32-34`): the same gap in the usage text's "or none that could be looked for".
- **Claim 24** (`scripts/questions.sh:656`): true for a closed or full stderr, not for a pipe whose reader has left (SIGPIPE, status 141, as in `next-id 2>&1 | head -n1` under pipefail; main's script gives 0).

### Unverifiable
None.

## Goal-Alignment Note
- Success criterion (restated verbatim): a report saved to the path given last, structured per the code-fact-check skill.
- Answered: yes, all ten items of the fact-check brief are covered
- Out of scope: the full test suite, how the earlier review passes were run, and the predictions in "For the dev cycle"
- Escalate: nothing
