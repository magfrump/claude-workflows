# Code Fact-Check Report

Commit: a9a4feaf

**Repository:** claude-workflows (worktree `wt-2026-12-25-owner-entry-table-check`, branch `feat/owner-entry-table-check`)
**Scope:** `git diff main...HEAD` except `docs/reviews/`, plus the branch's four commit messages and the code that consumes the changed functions
**Checked:** 2026-12-26 (UTC)
**Total claims checked:** 21
**Summary:** 17 verified, 3 mostly accurate, 1 stale, 0 incorrect, 0 unverifiable

No claim matches a pattern in `docs/reviews/hallucination-patterns.md`.

Provenance for the executed claims. The working directory is the worktree unless said otherwise. `$S` is `/tmp/claude-1000/s/537453374749/scratchpad/2026-12-25-owner-entry-table-check`. The logs stay there because this pass may write only this file. Every script run on a fixture used `QUESTIONS_LIVE`/`QUESTIONS_ARCHIVE` copies.

| Run | Command | Exit | Time (UTC) | Captured output |
|---|---|---|---|---|
| R1 | `scripts/questions.sh check`; live file = the archive at d1f35fb1 with every status OPEN, an empty archive (cwd `$S/fcr1.PGHX`) | 1 (each entry sits under `## Answered`) | about 2026-12-26T02:13:55Z | `$S/fcr1.PGHX/out`, `$S/fcr1.PGHX/err`, flagged IDs in `$S/fcr1.PGHX/flagged` |
| R2 | as R1, on a script copy whose `OPTION_ROW` accepts numbers only | not recorded (piped) | about 2026-12-26T02:13:55Z | `$S/fcr1.PGHX/f2` |
| R3 | `timeout 170 bats test/scripts/questions-table.bats` | 0, 11 of 11 ok | 2026-12-26T02:13:55Z | `$S/fcr1b.9Bxl/new.log` |
| R4 | the same command on main's script with this branch's test file, and on 700b2d57 with its own (cwd `$S/fcr1b.9Bxl/main` and `$S/fcr1b.9Bxl/700b2d57`) | 1 and 1, 11 of 11 not ok in each | after 2026-12-26T02:13:55Z | `$S/fcr1b.9Bxl/main.log`, `$S/fcr1b.9Bxl/700b2d57.log` |
| R5 | `bash probe.sh WORKTREE`: `OPTION_ROW` and `entry_sections` on 15 rows and 16 files (cwd `$S/fcr1c.JOTF`) | not recorded (piped) | 2026-12-26T02:14:57Z | `$S/fcr1c.JOTF/probe.log` |
| R6 | `questions.sh migrate`, main's script and this one, on the same fixture (cwd `$S/fcr1c.JOTF`) | 0 and 0 | 2026-12-26T02:14:57Z | `$S/fcr1c.JOTF/mig.old`, `$S/fcr1c.JOTF/mig.new`, `files.old`, `files.new` beside them |
| R7 | `questions.sh check`, then `next-id`, on this repo's own files | 0 (`check`) | 2026-12-26T02:14:57Z | `$S/fcr1c.JOTF/live.out`, `$S/fcr1c.JOTF/live.err`, `$S/fcr1c.JOTF/e` |
| R8 | `timeout 170 bats test/questions-doc.bats` | 0, 60 of 60 ok | after 2026-12-26T02:15:49Z | `$S/fcr1d.EE1d/qd.log` |

---

## Claim 1: "Step 2 ... `guide`, `OPTION_ROW`, the new row kind in `entry_sections`, the warning, `next-id`'s stderr line, the usage text (~40 lines). The file was already past 500 lines" (and the plan's other checkable statements)

**Location:** `docs/working/plan-2026-12-25-owner-entry-table-check.md:13-32`
**Type:** Configuration / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the line counts, the listed parts, the failure-mode guards, the pre-mortem trigger facts and the `2>&1` risk; does not establish the context-cost figures or that `test-strategy` was not run.
**Legibility-target:** for-orchestrator-synthesis

`git diff --numstat` gives 44 added and 9 removed lines in `scripts/questions.sh`, 139 in the new test file and 4 in `test/questions-doc.bats`; on main the script has 1053 lines and `test/questions-doc.bats` 1064 (paraphrased — no quote available because these are counts from git and `wc`). The guard "every 'warned' case asserts exit 0" is the helper itself:

```bash
# test/scripts/questions-table.bats:31
warned() { check; [ "$status" -eq 0 ] && [[ "$stderr" == *"⚠ Q-001 $MISSING"* && "$output" == *"✓ questions"* ]] || { show; return 1; }; }
```

"No enforcement file" holds: the gate's two patterns start `enforcement='^devcontainer-config/(Dockerfile|` (`hooks/live-verify-gate.sh:119`) and `host_tools='^devcontainer-config/(cc-exit-scan\.sh|`, and the only path in either outside that folder is `scripts/cc-mod-check.sh`. In R7 `next-id` wrote `Q-550` to stdout and `  → the rules for entries: ...` to stderr, so a merged reading has a second line that starts with blanks and holds no `Q-`.

**Evidence:** `docs/working/plan-2026-12-25-owner-entry-table-check.md:13-32`, `test/scripts/questions-table.bats:31`, `hooks/live-verify-gate.sh:119`, `$S/fcr1b.9Bxl/new.log`, `$S/fcr1c.JOTF/e`

---

## Claim 2: "The 'Entry grammar' block ... hashed as a convention ... Neither changes here"; "`board.sh` takes the first `✗` line of a failed `check` and ignores the output of one that passes"; "`health-check.sh` prints the output either way" (with "What exists")

**Location:** `docs/working/research-2026-12-25-owner-entry-table-check.md:10-19`
**Type:** Architectural / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the hash source and its value, both consumers' handling of `check`'s output, and the stream split; does not establish what the host's installed `board.sh` does, since it may be an older release.
**Legibility-target:** for-orchestrator-synthesis

`conv_source` stops at the usage text, above which this diff changes nothing:

```bash
# scripts/lib/migrations.sh:86 (excerpt ends :86; enclosing conv_source() continues to :110 — read)
out="$(awk '/^# Entry grammar/ { on = 1 } on && /^# Usage:/ { e = 1; exit } on { print } END { exit !e }' "$r/scripts/questions.sh")" || return 1
```

`bash scripts/lib/migrations.sh fingerprint` printed `questions 47e9bd8f3916be62`, the value of the newest registry line for that convention (`scripts/lib/migrations.sh:155`), and `check` exited 0. The board reads the output only on failure:

```bash
# scripts/lib/board-collect.sh:86-88 (excerpt; enclosing read_main() continues to its `open` call — read)
if ! out="$(qs check 2>&1)"; then
  WHY="UNREADABLE (questions.sh check: $(first_refusal "$out" "$d"))"; return 3
fi
```

`first_refusal` uses ``grep -a -m1 '✗'`` and falls back to the first line only when there is no `✗`. The health check has `echo "$out"` in both branches of its `if` (`scripts/health-check.sh:1264-1271`).

**Evidence:** `scripts/lib/migrations.sh:77-94`, `scripts/lib/migrations.sh:155`, `scripts/lib/board-collect.sh:60-92`, `scripts/health-check.sh:1258-1272`

---

## Claim 3: "no script calls it. The callers are agents following [four texts], and none of those texts merges the two streams. `scripts/d6.sh` runs `questions.sh` with both streams left apart. The tests that read the ID ... use `run --separate-stderr`"

**Location:** `docs/working/research-2026-12-25-owner-entry-table-check.md:23`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every `next-id` hit outside `docs/`, `runs/` and saved transcripts, `archive/` included; does not establish how a live agent will redirect the command.
**Legibility-target:** for-orchestrator-synthesis

`rg next-id` hits the four named texts, `scripts/harness-feedback.py` with its guide and tests, `scripts/questions.sh` itself and the bats files; no script invokes it (paraphrased — no quote available because the claim covers absence of code). `scripts/d6.sh:76` hands over without redirecting output: it ends `bash "$D6_OPT/scripts/$s" "$@" </dev/null`. The ID-reading tests have the form `run --separate-stderr bash "$QS" next-id` (`test/questions-doc.bats:219`, `:228`, `:389`, `:632`; `test/scripts/build-loop-orchestrator.bats:182`). The loop at `test/questions-doc.bats:424` also names `next-id`, but tests its failure, not the ID.

**Evidence:** `guides/owner-questions.md:9`, `workflows/divergent-design.md:301`, `skills/constraints-builder/SKILL.md:105`, `skills/constraints-builder/SKILL.md:345`, `skills/dev-cycle/SKILL.md:165`, `test/questions-doc.bats:219`

---

## Claim 4: "405 judgment entries, 13 flagged"; "Last 100 ... (in file order, Q-404 to Q-547): 0 flagged"; "A pattern of numbers only gives 14 too: it adds Q-170"; "All 176 `merge-` entries have a table"

**Location:** `docs/working/research-2026-12-25-owner-entry-table-check.md:27-38`
**Type:** Configuration / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every count, the ID range and the pattern's description at d1f35fb1; does not establish that each unflagged entry's table is complete, only that it has an option row.
**Legibility-target:** for-orchestrator-synthesis

I repeated the stated method (R1). It gave 405 judgment entries and 13 `has no options table` lines, with the same 13 IDs as the doc. The last 100 judgment entries in file order run from Q-404 to Q-547 and none is flagged. All 176 `merge-` entries are `you: judgment` and none is flagged. No entry drew the "unchecked" wording. The numbers-only copy (R2) flagged 14, the extra one being Q-170, whose rows read `| **[A] Keep Docker; amend 015; verify-before-merge** (recommended) |`. The brief does say "14 of 401".

**Evidence:** `$S/fcr1.PGHX/err`, `$S/fcr1.PGHX/flagged`, `$S/fcr1.PGHX/f2`, `docs/working/briefs/2026-12-25-owner-entry-table-check.md:12`

---

## Claim 5: "The 13, all right by the guide's format" and the reasons given for each group

**Location:** `docs/working/research-2026-12-25-owner-entry-table-check.md:33-36`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers all 13 entries' text and the dev-cycle skill's present rule; for Q-017 and Q-018, "before the table became the format" is established only to the day.
**Legibility-target:** for-orchestrator-synthesis

I read the 13 entries. The first nine hold no table and were opened on 2026-09-12 or 2026-09-17. Q-020 and Q-021 first appear in a commit at 16:24 on 2026-09-17, and the format was promoted at 18:49 the same day (paraphrased — no quote available because this is git history). Q-121 asks whether any session runs outside `/workspace` and says ``only you know where you start sessions``. In Q-254, Q-294 and Q-295 every table row starts `> |`, for example `> | [3] drop | Abandon this branch |`. The skill now puts the reason first, ``then the options table, then `--marker`'s lines verbatim`` (`skills/dev-cycle/SKILL.md:1107`), and says of a blocked entry ``its table gives them in the loop's numbers``.

**Evidence:** `docs/working/questions-archive.md`, `skills/dev-cycle/SKILL.md:1100-1109`, `guides/owner-questions.md:30-41`

---

## Claim 6: "A fixed `~/.claude/...` spelling would be false in a checkout whose install is older"; the shared fixture "had a judgment entry with no table, and one test there asserts that a clean file draws no `⚠`"; "`scripts/confine-tests.sh --probe` exits 3 here"

**Location:** `docs/working/research-2026-12-25-owner-entry-table-check.md:44-55`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the path rationale, the fixture and the probe's exit and first line; does not establish that the author's own test runs went through `scripts/run-tests.sh`.
**Legibility-target:** for-orchestrator-synthesis

In this container `ls ~/.claude/guides/owner-questions.md` fails: the installed release has no such guide yet. The no-warning assertion is ``[[ "$output" != *"⚠"* ]]`` (`test/questions-doc.bats:678`). With main's copy of `test/questions-doc.bats` beside the new script, the test that holds that line ("migrate moves every non-owner entry out without losing text, and is idempotent") fails; with the branch's fixture all 60 pass (R8). `timeout 60 scripts/confine-tests.sh --probe` exited 3 with the quoted first line.

**Evidence:** `test/questions-doc.bats:33-37`, `test/questions-doc.bats:678`, `$S/fcr1d.EE1d/qd.log`

---

## Claim 7: "Failure-pattern skip: the fix commits reword messages, comments and records after review; none had a root cause worth an entry."

**Location:** `docs/working/research-2026-12-25-owner-entry-table-check.md:53`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers what the branch's fix commit changed; does not judge whether a failure-pattern entry was warranted.
**Legibility-target:** for-author

The branch has one `fix(` commit, 35204076, and it did more than reword. It turned the load-time variable `GUIDE="$(realpath -m -- ...)"` into a function called only where the path is printed (`guide() { realpath -m -- ...; }`, `scripts/questions.sh:100`), and added an assertion, `[ "$status" -eq 0 ] || { show; return 1; }`, to the installed-copy test. The precise version: "the fix commit rewords messages, comments and records, computes the guide's path only where it is printed, and adds one test assertion".

**Evidence:** `scripts/questions.sh:98-100`, `test/scripts/questions-table.bats:135`

---

## Claim 8: "All in this script or its readers: FP-194 (a guard that missed one source of text), FP-202 ..., FP-205 ... and FP-206 ..."

**Location:** `docs/working/research-2026-12-25-owner-entry-table-check.md:59`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the four entries' text and where each defect lay; does not re-verify the original fixes.
**Legibility-target:** for-author

The four one-phrase glosses match the library, and FP-202, FP-205 and FP-206 are about `migrate`'s fence reading in this script. FP-194 is not: its symptom is ``withheld-rule-covered-text-copied-from-a-watch-into-an-entry-but-not-the-owners-reply-copied-back`` (`docs/failure-patterns.md:337`), and its research doc places the missing guard in the dev-cycle skill ("Step 0.1 guarded an ask copied from a watch", `docs/working/research-2026-11-25-dev-cycle-owner-facing-fixes.md:629`). Only the damage showed up in `questions.sh index`. The precise version: "FP-194 in the dev-cycle skill's rule for text this script indexes; the other three in this script".

**Evidence:** `docs/failure-patterns.md:337`, `docs/failure-patterns.md:345-349`, `docs/working/research-2026-11-25-dev-cycle-owner-facing-fixes.md:629`

---

## Claim 9: "The check for one file is `questions.sh check 2>&1 | grep 'no options table'`" ... "the last 100 had none missing"

**Location:** `docs/working/research-2026-12-25-owner-entry-table-check.md:63-65`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that the grep finds each table-less entry in the live file; it does not match the "unchecked" wording, so an entry the fence reader stopped in does not show, and it does not see archived entries.
**Legibility-target:** for-orchestrator-synthesis

On a fixture with two table-less entries, one the reader stopped in, one unplaced and one fenced, the grep printed exactly the two table-less ones. The message it relies on is ``⚠ $id has no options table`` (`scripts/questions.sh:501`); the other branch prints ``whether it has an options table is unchecked`` (`scripts/questions.sh:499`). The zero among the last 100 is from Claim 4's run.

**Evidence:** `scripts/questions.sh:496-503`, `$S/fcr1.PGHX/err`

---

## Claim 10a: "In other repos no script runs `check` and shows a session its output (the board runs it on the host, and drops the output of a pass)"

**Location:** `docs/working/research-2026-12-25-owner-entry-table-check.md:67`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every reference to `questions.sh` under `scripts/`, `hooks/` and `devcontainer-config/`; does not cover scripts that live in the other repos.
**Legibility-target:** for-orchestrator-synthesis

The only script calls of `check` are the health check's, which serves this repo, and the board's `if ! out="$(qs check 2>&1)"; then` (`scripts/lib/board-collect.sh:86`). `scripts/dev-cycle.sh` calls `open` and names `check` only in printed hints, and `scripts/build-loop.sh` calls `archive` (paraphrased — no quote available because the claim covers absence of calls). `guides/cross-project-board.md:5` says "**Host only.**"

**Evidence:** `scripts/lib/board-collect.sh:86`, `scripts/health-check.sh:1264-1266`, `scripts/build-loop.sh:2080`, `guides/cross-project-board.md:5`

---

## Claim 10b: "a session runs it when the global instructions, the guide or the dev-cycle skill tell it to. One that skips that step sees only `next-id`'s line."

**Location:** `docs/working/research-2026-12-25-owner-entry-table-check.md:67`
**Type:** Architectural
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers which installed texts tell a session to run `check`; does not establish that sessions comply.
**Legibility-target:** for-author

The three named texts do say it, for example "Run `~/.claude/scripts/questions.sh check` before committing an entry" (`global-instructions/CLAUDE.md:117`). The list leaves one out: the constraints-builder skill, meant for other repos, says "Run its `index` and `check`, and leave `check` passing" (`skills/constraints-builder/SKILL.md:356`). Adding it makes the sentence exact.

**Evidence:** `global-instructions/CLAUDE.md:117`, `guides/owner-questions.md:54`, `skills/dev-cycle/SKILL.md:1472`, `skills/constraints-builder/SKILL.md:339-356`

---

## Claim 11: "Everything below the line was moved from there on 2026-12-25, unchanged except that a phrase about where the text sits is gone, another is reworded, and the code fence has a language tag."

**Location:** `guides/owner-questions.md:3`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers this branch's effect on the sentence; does not establish that it was exact before the branch, which I did not diff.
**Legibility-target:** for-author

This branch adds a sentence below that line which was never in the global instructions:

> It also warns, without failing, about an open `you: judgment` entry in the questions doc that has no options table. (`guides/owner-questions.md:54`)

So "everything below the line was moved ... unchanged except" three things no longer describes the text. Read strictly as an account of the move on that date it still holds, hence medium confidence. The doc line itself is not in the diff; the new sentence is what dates it. A fourth exception, or "later additions aside", would fix it.

**Evidence:** `guides/owner-questions.md:3`, `guides/owner-questions.md:54`

---

## Claim 12: "It also warns, without failing, about an open `you: judgment` entry in the questions doc that has no options table."

**Location:** `guides/owner-questions.md:54`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the exit status, status, route and file conditions; a "table" here means one row that starts with `[number]` or `[letter]`, so a table without such rows is also warned about, and the sentence does not say so.
**Legibility-target:** for-orchestrator-synthesis

The condition is `[[ "$status" == OPEN && "$route" == "${ROUTES[0]}" && -n "${tableless[$id]-}" ]]` (`scripts/questions.sh:496`), `ROUTES[0]` is `'you: judgment'` (`:187`), and only the live file fills the map: `[[ "$file" != "$LIVE" ]] || tableless[$id]="$kind$text"` (`:425`). Neither branch sets `rc`. R3's first, fifth and sixth tests exercise each condition and passed.

**Evidence:** `scripts/questions.sh:187`, `scripts/questions.sh:420-427`, `scripts/questions.sh:493-503`, `$S/fcr1b.9Bxl/new.log`

---

## Claim 13: usage text — "warns, and never fails, on an open `you: judgment` entry in questions.md with no options table"; "print the next free Q-NNN (and, on stderr, the path of the rules for entries)"

**Location:** `scripts/questions.sh:32-38`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both subcommands' new output and streams on success; when the questions files are missing, `next-id` stops before the pointer line.
**Legibility-target:** for-orchestrator-synthesis

`cmd_next_id` ends:

```bash
# scripts/questions.sh:656-658 (end of cmd_next_id, read whole)
printf 'Q-%03d\n' $(( 10#${max:-0} + 1 ))
echo "  → the rules for entries: $(guide)" >&2
}
```

R7 printed `Q-550` on stdout and the pointer on stderr. The `check` half is Claim 12's code.

**Evidence:** `scripts/questions.sh:648-658`, `scripts/questions.sh:493-503`, `$S/fcr1c.JOTF/e`

---

## Claim 14: "guides/ sits beside scripts/ in a checkout and in an installed ~/.claude alike, so it is found from this file."

**Location:** `scripts/questions.sh:98-99`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the layout and the resolved path in both places; does not establish that the guide exists in an install older than the guide (this container's lacks it), nor a copy of the script run on its own.
**Legibility-target:** for-orchestrator-synthesis

The linker's list is `ENTRIES=(skills workflows guides patterns hooks scripts CLAUDE.md)` (`devcontainer-config/link-claude-home.sh:50`), and here `~/.claude/scripts` and `~/.claude/guides` link to `/opt/claude-workflows/scripts` and `/opt/claude-workflows/guides`. `realpath -m` resolves `..` after following the link, and both targets are siblings too. R3's last test builds that linked layout and opens the printed path.

**Evidence:** `scripts/questions.sh:100`, `devcontainer-config/link-claude-home.sh:50`, `test/scripts/questions-table.bats:127-139`, `$S/fcr1b.9Bxl/new.log`

---

## Claim 15: "An options table is known by one row, at column 0 (so not in a table quoted with "> "), whose first cell starts with what the owner answers: the [1] of the guide's format, bold or not, or a letter, as an older entry has (Q-170)."

**Location:** `scripts/questions.sh:328-330`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the regex as mawk receives it through `-v`, on 15 sample rows; the row need not be in a real table (a lone row or a link named `1` matches, already accepted in the override log), and bold written with `__` does not match.
**Legibility-target:** for-orchestrator-synthesis

After `-v` processing awk holds `^\|[ \t]*[*]*\[([0-9]+|[A-Za-z])\]` (R5). It matched `| **[1] a** |`, `|[1] a|`, `| [12] a`, `| ***[A]***` and `| [b]`; it did not match `| [AB] a`, `> | [1] a |`, an indented row, `| **1** |` or `` | `[1]` | ``. Q-170's rows are lettered `[A]` to `[D]`.

**Evidence:** `scripts/questions.sh:331`, `$S/fcr1c.JOTF/probe.log`

---

## Claim 16: "An entry with a section and no OPTION_ROW outside a fence also gets "ID<TAB>n<TAB>why": why is empty, or one of those two reasons when the reader stopped before or at the line that ends the entry, so a table may be there unread."

**Location:** `scripts/questions.sh:340-343`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers when the line is printed and each value of `why`, on 16 fixture files; does not cover a duplicated ID in the live file, where `check`'s map is keyed by ID alone (such a file is refused anyway).
**Legibility-target:** for-orchestrator-synthesis

```awk
# scripts/questions.sh:349-352
function ends() {   # the entry being read ends here
    if (cur != "" && !tabled) print cur "\tn\t" (odd ? "odd " odd " " oddwhy : infence ? "open " fline : "")
    cur = ""
}
```

R5: a plain table-less entry gives an empty `why`; a refused line inside the entry gives `odd 3 fence`; a refused heading line that ends the entry gives `odd 5 cr` for the entry above it; a fence never closed gives `open 3`; both together give the `odd` reason. A refused line in the *next* entry leaves the first one's `why` empty. An unplaced entry gets `u` and no `n`. An entry with its table before the stop gets no `n` line.

**Evidence:** `scripts/questions.sh:347-371`, `scripts/lib/dev-cycle-read.sh:288-319`, `$S/fcr1c.JOTF/probe.log`

---

## Claim 17: the other consumer of `entry_sections` (`cmd_migrate`) is unaffected by the new line kind

**Location:** `scripts/questions.sh:806-811`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both consumers of the function; there is no third in the repo.
**Legibility-target:** for-orchestrator-synthesis

`migrate` keeps only one kind: `[[ "$kind" == h && ! "$h" =~ ^\#\#\ Open[[:space:]]*$ ]] || continue` (`scripts/questions.sh:809`). On a fixture with table-less entries inside and outside `## Open`, main's script and this one gave identical output and identical files (R6). In `cmd_check` the `n` kind is taken before the `f` and section branches, so it never reaches `sect`.

**Evidence:** `scripts/questions.sh:420-435`, `scripts/questions.sh:808-811`, `$S/fcr1c.JOTF/mig.old`, `$S/fcr1c.JOTF/mig.new`

---

## Claim 18: "Only a warning: an entry may have no option space, and no session should stop on this. An entry that could not be placed is named below, and one inside a fence is an example." (and the wording of the two messages)

**Location:** `scripts/questions.sh:493-502`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers which entries get which message, the exit status and what the guide holds; "no row starts like" means no row read as text, so it is also printed when such a row exists only inside a code fence.
**Legibility-target:** for-orchestrator-synthesis

On one fixture, table-less Q-001 and Q-002 drew "has no options table", Q-003 inside a closed fence drew nothing, Q-004, which holds the refused line, drew "is unchecked: line 39 is a fence-like line that is not a plain column-0 fence", and Q-005 after it drew only the existing "not placed in a section" line. The message's promise that the guide says "when an entry needs none" holds: "Omit it only when the question has no option space (a fact only they can supply), and then the entry is a `you: terminal` paste instead" (`guides/owner-questions.md:34-35`).

**Evidence:** `scripts/questions.sh:493-520`, `guides/owner-questions.md:30-36`, `$S/fcr1b.9Bxl/new.log`

---

## Claim 19: "Every test that expects no warning first changes one thing and expects one, so a check that never warns fails here too." (and the eleven test names)

**Location:** `test/scripts/questions-table.bats:3-7`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every test's name and body; the `quiet` helper is stricter than its comment, since it rejects any "options table" text and not only Q-001's.
**Legibility-target:** for-orchestrator-synthesis

Each test that calls `quiet` first calls `warned`, or in "an entry the fence reader stops in" first expects the "unchecked" warning. Main's script never warns, and all 11 fail against it (R4); all 11 pass on this branch (R3). The routes test covers the six routes other than `you: judgment`, which with it make up the seven in `ROUTES` (`scripts/questions.sh:187`).

**Evidence:** `test/scripts/questions-table.bats:21-139`, `$S/fcr1b.9Bxl/main.log`, `$S/fcr1b.9Bxl/new.log`

---

## Claim 20: commit messages — "All 11 fail on the script as it stands" (700b2d57); the counts and fixture reason (f33239db); the changes listed (35204076); "adds the failure-pattern skip line" (a9a4feaf)

**Location:** commits 700b2d57, f33239db, 35204076, a9a4feaf
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each message against its own diff and the runs above; does not establish that the review pass or drift check ran as described.
**Legibility-target:** for-orchestrator-synthesis

The script at 700b2d57 is byte for byte main's, and that commit's test file gives 11 `not ok` of 11 (R4). `OPTION_ROW` is the same text at f33239db and at HEAD, so Claim 4's counts hold for that message. 35204076's diff changes the message, adds the arrow, makes the path a function and corrects comments, usage and the research doc; the rubric marks A1, C1 to C5, C8 and C9 fixed and C6 and C7 declined, and the override log has both rows. a9a4feaf changes only the research doc: its Limit and the skip line (paraphrased — no quote available because these are whole-commit diffs).

**Evidence:** `$S/fcr1b.9Bxl/700b2d57.log`, `scripts/questions.sh:331`, `docs/reviews/code-review-rubric-2026-12-25-owner-entry-table-check.md:25-41`, `docs/reviews/override-log.md:80-81`

---

## Claims Requiring Attention

### Incorrect
None.

### Stale
- **Claim 11** (`guides/owner-questions.md:3`): "everything below the line was moved ... unchanged except" three things; this branch adds a sentence below the line that was not moved. Name it as an exception.

### Mostly Accurate
- **Claim 7** (`docs/working/research-2026-12-25-owner-entry-table-check.md:53`): the one fix commit also made the guide's path a function and added a test assertion, not only rewording.
- **Claim 8** (`docs/working/research-2026-12-25-owner-entry-table-check.md:59`): FP-194's defect was in the dev-cycle skill's rule, not in this script or its readers.
- **Claim 10b** (`docs/working/research-2026-12-25-owner-entry-table-check.md:67`): the constraints-builder skill also tells a session to run `check`.

### Unverifiable
None.

## Goal-Alignment Note

- Success criterion (restated verbatim): a report saved to the path given last, structured per the code-fact-check skill.
- Answered: yes, all eight items of the fact-check brief are covered
- Out of scope: the branch's own files under `docs/reviews/`, except the rubric and override rows that a commit message cites
- Escalate: nothing
