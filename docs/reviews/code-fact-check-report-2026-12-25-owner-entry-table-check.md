# Code Fact-Check Report

**Commit:** f33239db
**Replication:** k=1 (loop pass, decision 031)
**Repository:** claude-workflows (worktree wt-2026-12-25-owner-entry-table-check)
**Scope:** branch diff, `git diff main...HEAD` on feat/owner-entry-table-check, with its two commit messages
**Checked:** 2026-12-25
**Total claims checked:** 22
**Summary:** 17 verified, 4 mostly accurate, 0 stale, 0 incorrect, 1 unverifiable

No claim matched an entry in `docs/reviews/hallucination-patterns.md`.

Captured output, named by the short label in the claims below. All are under `/tmp/claude-1000/s/537453374749/scratchpad/2026-12-25-owner-entry-table-check/fc1/` (this pass may write only this report into the repo, so the logs are not committed and will not outlive the scratch directory).

| Label | Command | Working directory | Exit | Time (UTC) | Output |
|---|---|---|---|---|---|
| RUN-M | `bash measure.sh` (archive measurement, regex, reader edges, migrate, conventions) | `fc1/m.jm6W60` | 0 | 2026-12-26T02:03:40Z | `fc1/measure.log` |
| RUN-T | `bash tests.sh` (new bats file on the branch, then on main's script) | `fc1/t.wwaZH6` | 0 (bats: 0, then 1) | 2026-12-26T02:03:45Z | `fc1/tests.log` |
| RUN-Q | `timeout 170 bats test/questions-doc.bats` | the worktree | 0 | 2026-12-26T02:04:53Z (end) | `fc1/qdoc.log` |
| RUN-P | `timeout 60 scripts/confine-tests.sh --probe` | the worktree | 3 | 2026-12-26T02:05:06Z | `fc1/probe.log` |
| RUN-N | `questions.sh next-id 2>&1` on a two-file fixture | `fc1/nid` | 0 | 2026-12-26T02:05:06Z | `fc1/nextid.log` |

---

## Claim 1: "Over the archive's 405 judgment entries the pattern flags 13, all rightly, and none of the last 100 ... all 176 in the archive have a table"

**Location:** commit `f33239db` (message body)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the counts, and the message's statement that stdout of `next-id` is the ID alone; does not establish that the pattern is right on other repos' entries.
**Legibility-target:** for-orchestrator-synthesis

RUN-M (command, cwd, exit and time in the table above) gave the shipped `check` a copy of the archive at d1f35fb1 with every status OPEN. Its log reads `405`, `13`, `merge- 176`, `merge flagged: 0`, and `0` flagged among the last 100. The 13 are judged in Claim 8a, the bounds of "last 100" in Claim 8b.

**Evidence:** `fc1/measure.log`, `fc1/nextid.log`, `scripts/questions.sh:331`

---

## Claim 2: "All 11 fail on the script as it stands."

**Location:** commit `700b2d57` (message body)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all 11 tests of `test/scripts/questions-table.bats` against `git show main:scripts/questions.sh` with `scripts/lib` and `guides/` beside it; does not establish that every later assertion in each test would fail alone, since bats stops at the first.
**Legibility-target:** for-orchestrator-synthesis

RUN-T (table above): on the branch `ok 1` to `ok 11`, rc 0; on main's script `not ok 1` to `not ok 11`, rc 1. Each fails for the missing behavior (no warning, or no guide path on stderr), not for a setup error. The first failing check in tests 1 to 7 is `warned`; tests 8 to 11 fail on their own first assertion about the new text.

**Evidence:** `fc1/tests.log`, `test/scripts/questions-table.bats:34-138`

---

## Claim 3: "The brief's criterion 6 lists the cases ... Each is a bats case that also asserts the exit status and that fails on the old script. Added to the brief's list: ..."

**Location:** `docs/working/plan-2026-12-25-owner-entry-table-check.md:19`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the brief's criterion 6 cases (table present, missing, fenced, quoted, answered, each other route); does not extend to the added installed-layout case, which asserts no exit status.
**Legibility-target:** for-orchestrator-synthesis

The helpers carry the status check: `warned() { check; [ "$status" -eq 0 ] && ...` and `quiet() { check; [ "$status" -eq 0 ] && ...` (`test/scripts/questions-table.bats:31-32`), and the refused routes check `[ "$status" -eq 1 ]` (`test/scripts/questions-table.bats:87`). All fail on main's script (RUN-T, table above). The added installed-layout test runs `run --separate-stderr bash ... "$sub"` and then only reads the path (`test/scripts/questions-table.bats:134-136`), so it is outside this sentence's "each" only because it is in the "Added" list.

**Evidence:** `fc1/tests.log`, `test/scripts/questions-table.bats:28-138`

---

## Claim 4: the plan's sizes, failure-mode guards and trigger decisions ("already past 500 lines", "past 1,000 lines", "no enforcement file", "under 500 lines", "no file format, stored data or exit status changes")

**Location:** `docs/working/plan-2026-12-25-owner-entry-table-check.md:13-36`
**Type:** Configuration / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers line counts, the named guards, the gate's path lists and the exit-status statement; does not establish the context-cost figures, which nothing in the repo records.
**Legibility-target:** for-orchestrator-synthesis

Counts (paraphrased — no quote available because they are `wc -l` and `git diff --numstat` results): main's `scripts/questions.sh` is 1,053 lines, `test/questions-doc.bats` 1,064 on main and 1,068 here, the new test file 138, and the script change 44 added and 9 removed. The gate's list is `enforcement='^devcontainer-config/(...)|^scripts/cc-mod-check\.sh$'` (`hooks/live-verify-gate.sh:119`; middle elided), which holds no changed file. The new branch in `cmd_check` only echoes and never sets `rc` (`scripts/questions.sh:496-503`). RUN-T and RUN-Q (table above) passed: 11 of 11 and 60 of 60.

**Evidence:** `fc1/tests.log`, `fc1/qdoc.log`, `hooks/live-verify-gate.sh:119`, `scripts/questions.sh:496-503`

---

## Claim 5: "Agents that run `next-id 2>&1` see two lines. The second starts with blanks and no `Q-`."

**Location:** `docs/working/plan-2026-12-25-owner-entry-table-check.md:32`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the output of a successful run; does not establish that an installed path can never contain `Q-`.
**Legibility-target:** for-orchestrator-synthesis

RUN-N (table above) printed `Q-042$`, then `  the rules for entries are in /workspace/.worktrees/.../guides/owner-questions.md$`. The source is `echo "  the rules for entries are in $GUIDE" >&2` (`scripts/questions.sh:657`).

**Evidence:** `fc1/nextid.log`, `scripts/questions.sh:648-658`

---

## Claim 6: "The "Entry grammar" block ... and what `init` writes are hashed ... Neither changes here"; "`board.sh` ... ignores the output of one that passes ... `health-check.sh` prints the output either way."

**Location:** `docs/working/research-2026-12-25-owner-entry-table-check.md:18-19`
**Type:** Behavioral / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the two conventions inputs, `board.sh`'s one `check` call and `health-check.sh`'s one call; does not establish behavior of an older installed `board.sh`.
**Legibility-target:** for-orchestrator-synthesis

`conv_source` hashes the header from `/^# Entry grammar/` up to `/^# Usage:/` plus the files `init` writes (`scripts/lib/migrations.sh:86-93`). RUN-M (table above): the questions fingerprint is `47e9bd8f3916be62`, equal to the newest registry line for it (`scripts/lib/migrations.sh:155`), `migrations.sh check` exits 0, and the grammar block is identical to main's.

The board reads `check` output only on failure (`scripts/lib/board-collect.sh:86-88`):

```bash
if ! out="$(qs check 2>&1)"; then
  WHY="UNREADABLE (questions.sh check: $(first_refusal "$out" "$d"))"; return 3
fi
```

(excerpt ends inside `read_main()`, which continues for four more lines — read; `out` is not used again). `first_refusal` takes `grep -a -m1 '✗'`, and falls back to the first line when there is none (`scripts/lib/board-collect.sh`, its `l=` line). `check_questions_doc` has `echo "$out"` in both branches (`scripts/health-check.sh:1267`, `scripts/health-check.sh:1269`).

**Evidence:** `fc1/measure.log`, `scripts/lib/migrations.sh:77-94`, `scripts/lib/migrations.sh:155`, `scripts/lib/board-collect.sh:60-92`, `scripts/health-check.sh:1258-1272`

---

## Claim 7a: "no script calls it ... none of those texts merges the two streams. `scripts/d6.sh` runs `questions.sh` with both streams left apart. The tests that read the ID ... use `run --separate-stderr`."

**Location:** `docs/working/research-2026-12-25-owner-entry-table-check.md:23`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every `next-id` mention outside `docs/`, `runs/` and saved transcripts; does not establish how an agent will actually word its shell command.
**Legibility-target:** for-orchestrator-synthesis

Absence of a script caller, and of `2>&1` in the texts: paraphrased — no quote available because the claim covers the absence of matches in a repo-wide `rg`. `dev-cycle.sh` calls `questions.sh` only as `bash "$QS" open` (`scripts/dev-cycle.sh:485`). `d6.sh` ends in `exec env ... bash "$D6_OPT/scripts/$s" "$@" </dev/null` (last line; middle elided), which redirects stdin only. The ID-reading tests are `run --separate-stderr bash "$QS" next-id` (`test/questions-doc.bats:219`, `:228`, `:389`, `:632`; `test/scripts/build-loop-orchestrator.bats:182`).

**Evidence:** `scripts/dev-cycle.sh:485`, `scripts/d6.sh:44-51`, `test/questions-doc.bats:219`, `test/scripts/build-loop-orchestrator.bats:182`

---

## Claim 7b: "The callers are agents following `global-instructions/`, `guides/owner-questions.md`, `workflows/divergent-design.md`, `skills/constraints-builder/SKILL.md` and `skills/dev-cycle/SKILL.md`"

**Location:** `docs/working/research-2026-12-25-owner-entry-table-check.md:23`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers which of the five named texts mention `next-id`; does not change the conclusion that none merges the streams.
**Legibility-target:** for-author

Four of the five name `next-id`. `global-instructions/` does not: `rg next-id` finds nothing there (paraphrased — no quote available because the claim covers absence of matches). It leads to the command only through the guide: "Before you write, answer or close an entry, read `guides/owner-questions.md`" (`global-instructions/CLAUDE.md:117`). The precise version: "agents following the guide (which `global-instructions/` sends them to), ...".

**Evidence:** `global-instructions/CLAUDE.md:117`, `guides/owner-questions.md:9`, `workflows/divergent-design.md:301`, `skills/constraints-builder/SKILL.md:345`, `skills/dev-cycle/SKILL.md:165`

---

## Claim 8a: "405 judgment entries, 13 flagged"; the 13 and their reasons; "A pattern of numbers only gives 14 too: it adds Q-170"; "All 176 `merge-` entries have a table"

**Location:** `docs/working/research-2026-12-25-owner-entry-table-check.md:31-38`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the counts, the 13 IDs, each entry's text and Q-170; does not establish that every "options in prose" entry lists its options explicitly, since several (Q-001 to Q-004, Q-007) are yes/no questions whose alternative sits in the "If the answer differs" bullet.
**Legibility-target:** for-orchestrator-synthesis

RUN-M (table above) flagged exactly `Q-001 Q-002 Q-003 Q-004 Q-007 Q-017 Q-018 Q-020 Q-021 Q-121 Q-254 Q-294 Q-295`. With `[0-9]+` as the only alternative it flagged 14, and the difference is `> Q-170`.

- The first nine were opened 2026-09-12 or 2026-09-17 and hold no table row at all.
- Q-121 has no table and its reason line reads "only you know where you start sessions". The guide sends such an ask to `you: terminal`: "Omit it only when the question has no option space ... and then the entry is a `you: terminal` paste instead" (`guides/owner-questions.md`, "The options table is the format").
- In Q-254, Q-294 and Q-295 every table row starts with `> `. The skill's current rule for such an entry is "then the options table, then `--marker`'s lines verbatim" (`skills/dev-cycle/SKILL.md:1107`).
- Q-170's rows start `| **[A] Keep Docker`, through `[D]`.

**Evidence:** `fc1/measure.log`, `docs/working/questions-archive.md`, `skills/dev-cycle/SKILL.md:1100-1110`

---

## Claim 8b: "Last 100 judgment entries (Q-404 to Q-547): 0 flagged"

**Location:** `docs/working/research-2026-12-25-owner-entry-table-check.md:32`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the count of flags and the range's bounds; does not affect the result, which is 0 flagged under either reading.
**Legibility-target:** for-author

RUN-M (table above) and a follow-up count over its extracted ID list: the last 100 in file order do have Q-404 as their lowest ID and Q-547 as their highest. But the archive is in the order entries were answered, not in ID order, so that is not the whole range: 104 judgment entries have an ID of Q-404 or higher, and the last 100 by ID start at Q-408. The follow-up count is paraphrased — no quote available because it is an `awk` tally over `fc1/m.jm6W60/j`. Precise version: "the last 100 in file order (IDs between Q-404 and Q-547)". None of the 13 flagged IDs is above Q-295, so 0 holds either way.

**Evidence:** `fc1/measure.log`, `docs/working/questions-archive.md`

---

## Claim 9: "one test there asserts that a clean file draws no `⚠`. The fixture entry now has a table"; "`scripts/confine-tests.sh --probe` exits 3 here"; the FP-194, FP-202, FP-205 and FP-206 glosses

**Location:** `docs/working/research-2026-12-25-owner-entry-table-check.md:52-58`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the fixture, the probe and the four library entries; does not establish that the full suite was run through `scripts/run-tests.sh`, which leaves no record on the branch.
**Legibility-target:** for-orchestrator-synthesis

The test is `[[ "$output" != *"⚠"* ]]` (`test/questions-doc.bats:678`), after a plain `run`, so stderr is included. RUN-P (table above) printed `confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run.` and exited 3. The four entries exist with matching symptoms (for example FP-205: "asked-a-reader-that-stops-at-the-first-line-it-refuses-so-nothing-after-that-line-was-checked", `docs/failure-patterns.md:348`).

**Evidence:** `fc1/probe.log`, `fc1/qdoc.log`, `test/questions-doc.bats:35-37`, `test/questions-doc.bats:678`, `docs/failure-patterns.md:337-349`

---

## Claim 10: "In other repos nothing runs `check` by itself, so there only `next-id`'s line reaches a session that does not follow the guide."

**Location:** `docs/working/research-2026-12-25-owner-entry-table-check.md:66`
**Type:** Architectural
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers which instructions and scripts lead to `check` outside this repo; does not establish how often sessions obey them.
**Legibility-target:** for-author

No hook or gate runs `check` in another repo and shows its output (paraphrased — no quote available because the claim covers absence of callers in a repo-wide `rg`). `board.sh` does run it on each registered repo, but drops a passing run's output (Claim 6). The second half is too strong, because two texts other than the guide tell a session to run it:

- The always-loaded file, in the same paragraph as the guide pointer: "Run `~/.claude/scripts/questions.sh check` before committing an entry" (`global-instructions/CLAUDE.md:117`).
- The dev cycle, which runs in any repo: "after `questions.sh index` and `check` in WT when this iteration filed or edited entries" (`skills/dev-cycle/SKILL.md:1472-1473`).

Precise version: "nothing runs `check` automatically and shows the output, so the warning reaches a session there only if it follows the global instructions' line, the guide or the dev cycle".

**Evidence:** `global-instructions/CLAUDE.md:117`, `skills/dev-cycle/SKILL.md:1472-1473`, `scripts/lib/board-collect.sh:86-88`

---

## Claim 11: "complete (implemented; review record in docs/reviews/code-review-rubric-2026-12-25-owner-entry-table-check.md)"

**Location:** `docs/working/research-2026-12-25-owner-entry-table-check.md:6`
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the existence of the named file at f33239db; does not suggest the pointer will be wrong once this review finishes.
**Legibility-target:** for-orchestrator-synthesis

The file does not exist at this commit (paraphrased — no quote available because the claim is about a file's absence). This review is what would write it. To verify: check that the rubric is committed under exactly that name before the merge. The plan's "review is in the rubric" (`docs/working/plan-2026-12-25-owner-entry-table-check.md:17`) depends on the same file.

**Evidence:** `docs/working/research-2026-12-25-owner-entry-table-check.md:6`, `docs/working/plan-2026-12-25-owner-entry-table-check.md:17`

---

## Claim 12: "It also warns, without failing, about an open `you: judgment` entry in the questions doc that has no options table."

**Location:** `guides/owner-questions.md:54`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the live file, OPEN status, that one route and an unchanged exit status; does not mention the second wording, "whether it has an options table is unchecked", for an entry the fence reader stops in.
**Legibility-target:** for-orchestrator-synthesis

The condition is `[[ "$status" == OPEN && "$route" == "${ROUTES[0]}" && -n "${tableless[$id]-}" ]]` (`scripts/questions.sh:496`), `ROUTES[0]` is `'you: judgment'` (`scripts/questions.sh:187`), and `tableless` is filled only when the file is `$LIVE` (`scripts/questions.sh:425`). RUN-T (table above) passes tests 1, 5, 6 and 9, which cover each limb.

**Evidence:** `fc1/tests.log`, `scripts/questions.sh:187`, `scripts/questions.sh:402-556`

---

## Claim 13: "warns, and never fails, on an open `you: judgment` entry in questions.md with no options table"

**Location:** `scripts/questions.sh:32-34`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the warning's effect on the exit status; does not mean `check` passes on such an entry that also breaks another rule.
**Legibility-target:** for-orchestrator-synthesis

Neither `echo` in the block touches `rc` (`scripts/questions.sh:496-503`, whole block read). RUN-T (table above): test 1 expects exit 0 with the warning, and test 9 expects exit 1 from a bad date with the warning still printed. Both pass.

**Evidence:** `fc1/tests.log`, `scripts/questions.sh:493-503`

---

## Claim 14: "print the next free Q-NNN; where the rules for entries are goes to stderr"

**Location:** `scripts/questions.sh:37-38`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a successful run; does not cover a run with no questions files, where `require_files` stops it before either line.
**Legibility-target:** for-orchestrator-synthesis

`printf 'Q-%03d\n' ...` goes to stdout and `echo "  the rules for entries are in $GUIDE" >&2` to stderr (`scripts/questions.sh:656-657`). RUN-T test 10 (table above) compares stdout exactly, `[ "$output" = Q-002 ]`, and passes.

**Evidence:** `fc1/tests.log`, `scripts/questions.sh:648-658`

---

## Claim 15: "guides/ sits beside scripts/ in a checkout and in an installed ~/.claude alike, so the path is found from this file."

**Location:** `scripts/questions.sh:98-99`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a checkout and the linked install; does not establish that the guide file is in the image installed today, which predates it.
**Legibility-target:** for-orchestrator-synthesis

The install links both directories: `ENTRIES=(skills workflows guides patterns hooks scripts CLAUDE.md)` (`devcontainer-config/link-claude-home.sh:50`), and the payload holds both (`devcontainer-config/install.sh:146`). In this container `~/.claude/scripts` and `~/.claude/guides` link to `/opt/claude-workflows/scripts` and `/opt/claude-workflows/guides` (paraphrased — no quote available because this is directory layout). `realpath` follows the `scripts` link before `..`, so an installed copy prints the `/opt/claude-workflows/guides/` path, not a `~/.claude` one; that file is the same one. `d6.sh` runs the same `/opt` copy. RUN-T test 11 (table above) opens the printed path in a linked layout and passes. The guide is not in the current image, but neither is this version of the script, and one release installs both.

**Evidence:** `fc1/tests.log`, `scripts/questions.sh:100`, `devcontainer-config/link-claude-home.sh:50`, `devcontainer-config/install.sh:146`

---

## Claim 16: "its first cell starts with the option the owner answers with, [1] or [A], bold or not, at column 0 (so not a table quoted with "> ")"

**Location:** `scripts/questions.sh:328-331`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the regex as mawk receives it through `-v`; does not establish that only option rows match, since a first cell that is a link with one-letter or numeric text, such as `| [a](x.md) |`, matches too, as do lower-case letters.
**Legibility-target:** for-orchestrator-synthesis

RUN-M (table above) printed the value awk holds after `-v` processes the escapes: `^\|[ \t]*[*]*\[([0-9]+|[A-Za-z])\]`. Matched: `| **[1] x** |`, `|[A] x|`, a tab before `[2]`, `| [12] |`, `| [a](x.md) |`. Not matched: `> | [1] |`, ` | [1] |` (indented), `| x | [1] |`, `| [docs](x) |`, `| [ab] |`. Awk here is mawk. The archive measurement shows no wrong pass or flag from the one-letter link case (Claim 8a covers flags only).

**Evidence:** `fc1/measure.log`, `scripts/questions.sh:331`, `scripts/questions.sh:348-356`

---

## Claim 17: "An entry with a section and no OPTION_ROW outside a fence also gets "ID<TAB>n<TAB>why": why is empty, or one of those two reasons when the reader stopped inside the entry, so a table may be there unread."

**Location:** `scripts/questions.sh:340-343`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers when an `n` line is printed, its three `why` forms, and their order before the `*` line; does not establish what other awk implementations print.
**Legibility-target:** for-author

Right in the main cases. `ends()` prints when `cur != "" && !tabled`, and `cur` is set only on a placed heading (`scripts/questions.sh:349-352`, `scripts/questions.sh:359`). RUN-M (table above) shows an empty `why`, `open 5`, `odd 5 fence`, and `n` lines always before the `*` line. A row seen before the stop suppresses the line (RUN-T test 8).

One case differs. When the refused line is itself the next entry's or section's heading, the reader stopped just after the entry, not inside it, and nothing of the entry is unread. RUN-M, with `### Q-002 · b <!-- x` after a table-less Q-001:

```text
Q-001^Ih^I## Open$
Q-002^Iu^Iodd 6 comment$
Q-001^In^Iodd 6 comment$
```

The same happens for `## Notes <!-- x`. So `check` calls Q-001 "unchecked" where "has no options table" would be true. It is a warning either way, and the file already draws its own warning. The precise version: "when the reader stopped inside the entry or at the heading that ends it". The cause is that a refused heading makes `fence()` return 1, so `ends()` runs only at `END`, when `odd` is set.

**Evidence:** `fc1/measure.log`, `fc1/tests.log`, `scripts/questions.sh:347-371`, `scripts/lib/dev-cycle-read.sh` (`fence()`)

---

## Claim 18: "An entry that could not be placed is named below, and one inside a fence is an example."

**Location:** `scripts/questions.sh:493-495`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the live file's unplaced entries and entries in a fence that closes; does not cover an entry inside a fence that never closes as an "example", since that one counts as unplaced.
**Legibility-target:** for-orchestrator-synthesis

RUN-M (table above) used a live file with Q-001 in a closed fence and Q-002 in a fence that never closes, both OPEN judgment entries with no table. Q-001 drew nothing. Q-002 drew `✗ Q-002 in live.md: not placed in a section, so where it sits is unchecked: the code fence opened at line 21 is never closed`, and neither drew the table warning. The naming code is the `[[ "$place" == u* ]]` branch just below (`scripts/questions.sh:510-511`). An unplaced entry gets a `u` line and never becomes `cur`, so it has no `n` line.

**Evidence:** `fc1/measure.log`, `scripts/questions.sh:347-371`, `scripts/questions.sh:496-520`

---

## Claim 19: every other consumer of `entry_sections` is unaffected by the new line kind

**Location:** `scripts/questions.sh:804-811` (`cmd_migrate`'s last loop; asserted by the task, not written in the diff)
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `cmd_migrate`, the only consumer besides `cmd_check`; does not cover other fence readers, which do not call this function.
**Legibility-target:** for-orchestrator-synthesis

`rg entry_sections` finds two callers, both in this script (paraphrased — no quote available because the claim covers absence of other matches). `cmd_migrate`'s loop starts `[[ "$kind" == h && ! "$h" =~ ^\#\#\ Open[[:space:]]*$ ]] || continue`, so an `n` line is skipped. RUN-M (table above) ran `migrate` with main's script and the branch's over the same file, holding a table-less owner entry under a wrong heading: same exit status, same messages, and the same hash over every file written.

**Evidence:** `fc1/measure.log`, `scripts/questions.sh:421`, `scripts/questions.sh:804-811`

---

## Claim 20: "Every test that expects no warning first changes one thing and expects one, so a check that never warns fails here too"; the 11 test names

**Location:** `test/scripts/questions-table.bats:3-6`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all 11 tests' bodies against their names and the header; does not establish that each `quiet` case would catch a check that warns too often in shapes not listed.
**Legibility-target:** for-orchestrator-synthesis

Tests 1 to 6 call `warned` before their first `quiet` (for example `live 'Prose.'`, `warned`, then `live 'Prose.' 'you: judgment' ANSWERED`, `quiet`; `test/scripts/questions-table.bats:67-70`). Test 8's final `quiet` follows two assertions that expect the "unchecked" warning. RUN-T (table above) confirms the second half: main's script never warns, and all 11 fail on it. Each name matches its body.

**Evidence:** `fc1/tests.log`, `test/scripts/questions-table.bats:1-138`

---

## Claims Requiring Attention

### Incorrect
None.

### Stale
None.

### Mostly Accurate
- **Claim 7b** (`docs/working/research-2026-12-25-owner-entry-table-check.md:23`): `global-instructions/` never names `next-id`; it only points at the guide that does.
- **Claim 8b** (`docs/working/research-2026-12-25-owner-entry-table-check.md:32`): "last 100 (Q-404 to Q-547)" is file order; that ID range holds 104 entries, and the last 100 by ID start at Q-408. Still 0 flagged.
- **Claim 10** (`docs/working/research-2026-12-25-owner-entry-table-check.md:66`): `global-instructions/CLAUDE.md:117` and the dev cycle also tell a session to run `check`, so `next-id`'s line is not the only one that reaches a session that skips the guide.
- **Claim 17** (`scripts/questions.sh:340-343`): the reason is also given when the refused line is the heading that ends the entry, not a line inside it, so `check` says "unchecked" where "no options table" is true.

### Unverifiable
- **Claim 11** (`docs/working/research-2026-12-25-owner-entry-table-check.md:6`): the named rubric does not exist yet; check it is committed under that name before the merge.

## Goal-Alignment Note
- Success criterion (restated verbatim): a report saved to /workspace/.worktrees/wt-2026-12-25-owner-entry-table-check/docs/reviews/code-fact-check-report-2026-12-25-owner-entry-table-check.md, structured per the code-fact-check skill.
- Answered: yes, all eight listed areas checked, by running the code where it runs
- Out of scope: code quality, the pattern's design, and the deferred items in the override log
- Escalate: nothing
