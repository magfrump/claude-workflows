# Code Fact-Check Report

**Commit:** d19fe28c
**Repository:** /workspace/.worktrees/wt-2026-12-29-questions-script-two-fixes
**Scope:** `git diff main...HEAD` at d19fe28c, less docs/reviews/
**Checked:** 2026-12-29 (execution stamps are UTC, 2026-12-30T01:33 to 01:42)
**Total claims checked:** 32 (30 numbers; 4 and 13 are split)
**Summary:** 24 verified, 5 mostly accurate, 0 stale, 0 incorrect, 3 unverifiable

**Independence note.** A repo-wide `rg "real choice"` printed about a dozen lines of the earlier fact-check report for this branch, before I had formed verdicts. I did not open that file. Every verdict below rests on my own reading and runs.

**Execution provenance.** `S` = `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-questions-script-two-fixes/fc1`. Each script makes its own temp directory under S. "Old" is 01a51b2e, which is the merge base; `scripts/questions.sh` and `scripts/lib` are identical on main.

| Log | Command (cwd) | Start | Exit |
|---|---|---|---|
| S/setup.out | `bash setup.sh` (S): new tests on old and new script | 01:33:35Z | 0 |
| S/ids.out | `bash ids.sh` (S): one heading or file state at a time, both scripts; subscripts | 01:33:46Z | 0 |
| S/hist.out | `bash hist.sh` (S): past commits; `counts` in a clone with 01a51b2e's files | 01:33:53Z | 0 |
| S/misc.out | `bash misc.sh` (S): archive, migrate, check, sizes, greps | 01:36:20Z | 1 (its last command is an `rg` with no match) |
| S/probe.out | `python3 probe.py` (S): payload probe | 01:36:24Z | 0 |
| S/suite.out | confine probe, hermeticity lint, `run-tests.sh` on the 3 files (worktree) | 01:39:31Z | 3 / 0 / 0 |
| S/more.out | `bash more.sh` (S): each heading in each file; 7c65e7f9; diffs | 01:41:55Z | not recorded; output complete |

`RD` = `docs/working/research-2026-12-29-questions-script-two-fixes.md`.

---

## Claim 1: "**FP-227** 2026-12-29 symptom:next-id-ran-a-command-hidden-in-a-malformed-heading-… cause:untrusted-interpolation fix:structural-parse ref:…"

**Location:** `docs/failure-patterns.md:370`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Legibility-target:** for-orchestrator-synthesis
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers form, numbering, both categories, the ref and the described fault; does not establish that the symptom words are the best grep terms.

The line fits the file's schema, follows FP-226, and its ref exists. Both categories are in the vocabulary: "`untrusted-interpolation` | untrusted text reached a shell or command string" and "`structural-parse`" (`docs/failure-patterns.md:60-110`). FP-032 uses the same pair (`:175`). The fault reproduces.

**Evidence:** `docs/failure-patterns.md:20-34`, `docs/failure-patterns.md:175`, S/ids.out

---

## Claim 2: "Four of the five new tests fail there: three for `next-id`, one for `counts`. The fifth … pins what already worked. All five pass now."

**Location:** `RD:10`
**Type:** Behavioral
**Verdict:** Verified
**Legibility-target:** for-orchestrator-synthesis
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the two quoted commands on both scripts; does not establish assertions after each test's first failing line (see Claims 26 and 27).

Old script: `not ok` for the three `next-id` tests and the `counts` test, `ok` for "gives Q-001". New script: all `ok`. The `-f next-id` filter also selects three older tests, which pass on both.

**Evidence:** S/setup.out

---

## Claim 3: the malformed-heading table (old result, new result)

**Location:** `RD:12-20`
**Type:** Behavioral
**Verdict:** Verified
**Legibility-target:** for-orchestrator-synthesis
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every row, each heading alone beside Q-003; does not establish headings the table omits (Claim 8).

All seven headings gave the stated old and new results, including the command run, `follow: unbound variable`, Q-083, Q-004 and the 2^64 wrap to Q-001.

**Evidence:** S/ids.out

---

## Claim 4a: "An ordinary file gives the same answer … both give Q-561 at 01a51b2e"

**Location:** `RD:22`
**Type:** Behavioral
**Verdict:** Verified
**Legibility-target:** for-orchestrator-synthesis
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers 69 past versions of the three files, plus fixtures; does not establish every past version.

My own sample was every twelfth of the 840 commits touching any of the three files, less one that lacks the files. It showed 0 differences. Both scripts print Q-561 at 01a51b2e.

**Evidence:** S/hist.out

---

## Claim 4b: "60 past commits (every twelfth commit that touched them)"

**Location:** `RD:22`
**Type:** Reference
**Verdict:** Mostly accurate
**Legibility-target:** for-author
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers only the sample's description; does not question the result (4a).

The description does not yield 60. Commits touching the three files number 840, so every twelfth is 70. For the live file and archive alone it is 819, so 68. Only the first-parent history of `questions.md` by itself gives 60 (728/12). The precise version should name the log command used.

**Evidence:** S/misc.out ("sample sizes")

---

## Claim 5: the `counts` figures before and after, "no other line of the output differs", and the 2026-09-01 to 2026-12-28 window

**Location:** `RD:24`
**Type:** Behavioral
**Verdict:** Verified
**Legibility-target:** for-orchestrator-synthesis
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both windows on the files as of 01a51b2e; does not establish later answers, which change the row.

- December, old: `real choice | 29 | 26 | 17 | 0 | 10`.
- December, new: `build go | 8 | 5 | 4 | 0 | 0` and `real choice | 21 | 21 | 13 | 0 | 10`. The sums hold: 8+21, 5+21, 4+13.
- Second window: only `build go | 0 | 0 | 0 | - | - |` is added.
- Stderr is the same in both windows.

**Evidence:** S/hist.out

---

## Claim 6: "What exists" (`parse_entries`' ID, the old arithmetic, `ask_class`, `[1]` reads as `keep`, the go slugs)

**Location:** `RD:28-31`
**Type:** Behavioral / Architectural
**Verdict:** Verified
**Legibility-target:** for-orchestrator-synthesis
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the four bullets; does not establish answer forms other than `[1]`.

- `/^### Q-[0-9]+ /` then `split(line, parts, " · ")`; `id = parts[1]` (`scripts/questions.sh:248-253`; excerpt ends inside `parse_entries()`, rest read).
- `if (substr(s, 1, 3) == "[1]") return "keep"` (`scripts/lib/dev-cycle-read.sh:1172`; excerpt ends inside `option()`, rest read).
- The slugs are in `skills/dev-cycle/SKILL.md:1293` and `:1314`, both in step 8.

**Evidence:** `scripts/questions.sh:234-290`, `scripts/lib/dev-cycle-read.sh:1169-1229`, S/ids.out

---

## Claim 7: Invariants (only the ID on stdout, zero-padded IDs decimal, columns and other lines unchanged)

**Location:** `RD:35-37`
**Type:** Invariant
**Verdict:** Verified
**Legibility-target:** for-orchestrator-synthesis
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the named tests and the diffs of Claim 5; does not establish output for windows not run.

`test/scripts/questions-table.bats:129` tests the stdout/stderr split. All 93 tests in the three files pass.

**Evidence:** S/suite.out, S/hist.out

---

## Claim 8: "The digits are read from every Markdown heading that starts with an ID, at any level"

**Location:** `RD:43`; the same claim at `scripts/questions.sh:37-39` ("one past the highest in any heading that starts with an ID") and in commit 7c65e7f9 ("the digits of every heading that starts with an ID")
**Type:** Behavioral
**Verdict:** Mostly accurate
**Legibility-target:** for-author
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers which heading shapes are read; does not suggest that any real file holds an unread one (none does).

The pattern is `'^ {0,3}#+[[:blank:]]+Q-[0-9]+'` (`scripts/questions.sh:661`; excerpt ends inside `cmd_next_id()`, rest read). It reads `#` headings that begin the line after at most three spaces.

- **Markdown headings it does not count.** With `### Q-041` in one of these, `next-id` printed Q-004:
  - `> ### Q-041 · a` (block quote)
  - `- ### Q-041 · a` (list item)
  - an underlined heading (`Q-041 · a` over `---`)
  - one after a byte-order mark
- **Correctly skipped as not headings:** `###Q-041`, and four spaces or a tab of indent.
- **Counted though not a Markdown heading:** seven `#` signs, and lines in a fence. The latter is stated.

The precise version: "every line that starts, after at most three spaces, with `#` signs, a blank and an ID".

**Evidence:** `scripts/questions.sh:655-672`, S/ids.out, S/misc.out ("headings next-id does not read": empty)

---

## Claim 9: "**When it does refuse:** a file it cannot read, a watching file that is not a plain file (as `open` refuses it), and a highest ID of more than 18 digits … The old code printed an ID from the other files when the live file or the archive could not be read."

**Location:** `RD:44`
**Type:** Error-handling
**Verdict:** Verified
**Legibility-target:** for-orchestrator-synthesis
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers unreadable live, archive and watching files, and watching.md as a directory, dangling link or fifo; does not cover a `QUESTIONS_WATCHING` override inside an unsearchable directory, which reads as absent (Q-004 printed, exit 0), nor show that every over-long ID would have wrapped.

- Every listed state gives exit 1, empty stdout and a named reason.
- `cmd_open` has the same test: `die "not a regular file: $WATCHING"` (`scripts/questions.sh:835-837`; excerpt ends inside `cmd_open()`, rest read).
- The old script printed an ID with exit 0 for an unreadable live file or archive. It failed only on an unreadable watching file (exit 2).
- The 18-digit limit counts digits as written. `Q-00000000000000000000041` is refused, although the old script answered it correctly with Q-042.

**Evidence:** `scripts/questions.sh:655-672`, S/ids.out

---

## Claim 10: "The archive's older `auto-approve-…` slugs do not match, and no judgment entry with an `approve-` slug is older than the rule."

**Location:** `RD:46`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Legibility-target:** for-orchestrator-synthesis
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the questions files at 01a51b2e; does not establish that a future `approve-…` slug is always a go question.

The match is `[[ "$2" == approve-* || "$2" == reapprove-* ]]` (`scripts/questions.sh:965`; excerpt ends inside `ask_class()`, rest read). The eight matching entries, Q-553 to Q-560, all opened 2026-12-29. The rule is dated 2026-12-28 (log row 99). Q-070, Q-082 and Q-475 start `auto-approve-`.

**Evidence:** S/hist.out, `docs/decisions/log.md:122`

---

## Claim 11: the reasons in the table "Every place where text from a questions file could be evaluated", and "There is no `eval` and no `sh -c`"

**Location:** `RD:51-68`
**Type:** Invariant
**Verdict:** Verified
**Legibility-target:** for-orchestrator-synthesis
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each listed row's reason, on bash 5.2.15; does not cover completeness (Claim 12) or other bash versions.

- **Subscripts, executed.** Seven hostile keys were stored and read back in an associative array: `$(touch M2)`, a backquoted command, `]`, both quotes, `[@]` and a backslash. All seven came back intact and nothing ran. The same text in `$(( x ))` did run its command.
- **`rc`.** `section_problem` prints `echo "$1"` or `echo 1`, and its text goes to `>&2` (`scripts/questions.sh:396-404`).
- **`counts` IDs.** They must match `^Q-[0-9]+$` before use (`:1027`). The date regex runs before `date -d` (`:1028`). `class` comes only from `ask_class`.
- **`awk -v`.** It does turn `\t` into a tab (Claim 20).

**Evidence:** `scripts/questions.sh:396-404`, `scripts/questions.sh:959-969`, `scripts/questions.sh:1009-1066`, S/ids.out ("assoc subscripts")

---

## Claim 12: "**Every place** where text from a questions file could be evaluated … Read from every `$(( ))`, `(( ))`, `-eq`-style test, subscript, command string and `awk -v` in the script."

**Location:** `RD:49-68`
**Type:** Invariant
**Verdict:** Mostly accurate
**Legibility-target:** for-author
**Confidence:** High
**Verification mode:** static
**Scope:** Covers completeness of the list against a full grep; does not find any unlisted place that is unsafe.

No unsafe place is missing. Two safe ones are not listed:

- **`printf` in `cmd_counts`.** The row names only `render_index` and `cmd_open`, but entry IDs also reach `printf 'Undated …:%s\n' "${undated:- none}"` and its three neighbours (`scripts/questions.sh:1086-1089`; within `cmd_counts()`, whole function read). The formats are fixed and the IDs are already checked.
- **The script's one command string.** `trap 'rm -f -- "$MIGRATE_TMP"' EXIT` (`scripts/questions.sh:781`; excerpt ends inside `cmd_migrate()`, rest read). It is static, and its value is a `mktemp` path.

The precise version adds `cmd_counts` to the `printf` row and a line for the trap.

**Evidence:** S/misc.out (grep of `$((`, `((`, `-eq`, `eval`, `sh -c`, `trap`, `awk -v`, `printf`, `=~`), `scripts/questions.sh:781`, `scripts/questions.sh:1086-1089`

---

## Claim 13a: the probe's findings: the old script runs the command only in `next-id` with the payload in the ID; the new script never, with no arithmetic error; the other payloads run nothing on either

**Location:** `RD:70`
**Type:** Behavioral
**Verdict:** Verified
**Legibility-target:** for-orchestrator-synthesis
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers an independent probe of 7 commands, 7 fields, 3 routes, 2 statuses and 6 payloads, with the payload in the live file and then in the archive; does not cover payloads in watching.md or in two fields at once.

- Old, `LIVE[…]` payloads: hits only for `next-id` with the payload in the ID.
- New: 0 hits and 0 arithmetic errors in 3,528 runs.
- Other payloads: 0 hits on either script.

**Evidence:** S/probe.out

---

## Claim 13b: "in 6 of the 588 runs that carried a `LIVE[…]` payload"

**Location:** `RD:70`
**Type:** Reference
**Verdict:** Unverifiable
**Legibility-target:** for-orchestrator-synthesis
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers only the count 6; the denominator 588 and the pattern of hits are confirmed.

588 matches two `LIVE[…]` payloads (7×7×3×2×2). My two, `LIVE[$(touch HIT)]` and its backquoted form joined to the ID with ` + `, gave 12 hits: 6 each. A count of 6 fits if the author's second payload was not runnable as arithmetic, but the doc does not list the payloads. The author's probe script or payload list would settle it.

**Evidence:** S/probe.out

---

## Claim 14: the table "Who reads the counter's output or its class names", and "No script reads the output"

**Location:** `RD:74-85`
**Type:** Architectural
**Verdict:** Verified
**Legibility-target:** for-orchestrator-synthesis
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers live readers found by grep across the repo; does not list closed watch Q-262 (it read `merge` only) or roadmap, brief and trial text that mentions the counter without taking a reading.

- **Digest:** "paste the output of `~/.claude/scripts/questions.sh counts …`" (`skills/dev-cycle/SKILL.md:1355`).
- **Q-446:** counts "merge entries opened" (`docs/working/watching.md:348`).
- **Q-381 and Q-355:** closed.
- **Row 99:** has the go-back condition as described. Waits are added only after `[[ "$status" == ANSWERED ]] || continue` (`scripts/questions.sh:1038`; excerpt ends inside `cmd_counts()`, rest read).
- **Digests:** the newest covers up to 2026-12-28, and the first go entry opened 2026-12-29.
- **"Real choice":** plain prose at `SKILL.md:124`, `SKILL.md:1273` and `test/scripts/build-loop-orchestrator.bats:548`.
- **Scripts:** no script or hook calls `counts`.

**Evidence:** S/misc.out, S/hist.out, `docs/working/watching.md:341-404`, `docs/decisions/log.md:122`

---

## Claim 15: Gotchas: the failure-pattern grep list, FP-171, FP-032, and "`$(...)` clears `set -e` inside itself, so the old three-reader pipeline hid an unreadable live file or archive"

**Location:** `RD:89-91`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Legibility-target:** for-orchestrator-synthesis
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the quoted grep over the whole file and the three unreadable-file cases; does not assess the relevance of the seven other patterns.

The grep returns exactly the nine listed IDs, plus FP-227, which this branch adds. The old script hid an unreadable live file or archive but not an unreadable watching file, as worded.

**Evidence:** S/misc.out, S/ids.out

---

## Claim 16: "Pre-mortem: not triggered (no enforcement file by `hooks/live-verify-gate.sh`, about 120 lines)"

**Location:** `RD:97`
**Type:** Configuration
**Verdict:** Mostly accurate
**Legibility-target:** for-author
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the enforcement patterns and the size; does not rule on whether the trigger decision is right.

`scripts/questions.sh` matches neither the `enforcement` nor the `host_tools` pattern (`hooks/live-verify-gate.sh:119`, `:127`). The size was 123 code lines at 7c65e7f9 and is 138 now, as commit d19fe28c says. The precise version is "138 lines", still far under the 500-line trigger.

**Evidence:** `hooks/live-verify-gate.sh:113-127`, `workflows/research-plan-implement.md:233`, S/misc.out ("sizes")

---

## Claim 17: Verification: "93 ok, 0 not ok", the confine probe's exit 3 and first line, the lint's "exit 0, 151 test files, no unstubbed network spawns"

**Location:** `RD:103-104`
**Type:** Behavioral
**Verdict:** Verified
**Legibility-target:** for-orchestrator-synthesis
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three commands in this container; does not establish a confined run, which cannot happen here.

All figures and the quoted line reproduce exactly.

**Evidence:** S/suite.out

---

## Claim 18: "The health check's result is in the marker commit."

**Location:** `RD:105`
**Type:** Reference
**Verdict:** Unverifiable
**Legibility-target:** for-orchestrator-synthesis
**Confidence:** High
**Verification mode:** static
**Scope:** Covers whether that commit exists at d19fe28c; does not say whether the health check passes, which I did not run.

The branch has three commits and none is a marker commit (paraphrased — no quote available because the claim covers the absence of a commit). It becomes checkable once the marker is written.

**Evidence:** `git log main..d19fe28c`

---

## Claim 19: replacement wording for watch Q-498, condition 4, and its "When it is read" line

**Location:** `RD:109-113`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Legibility-target:** for-orchestrator-synthesis
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the anchors, the joined text and the count a reader would get; does not cover a future non-go entry whose slug starts `approve-`, which old and new wording both leave out.

- Each anchor occurs once in `docs/working/watching.md`. The kept text runs on correctly: "…N against M so far: 3/14, 5/15…".
- With a `build go` row, `re-dispatch` plus `real choice` already excludes exactly the entries starting `approve-` or `reapprove-`. December gives N = 20 + 21 = 41. Leaving the go entries out by hand on the old script gives 20 + 29 − 8 = 41.
- The fallback for an older script is also right.

**Evidence:** `docs/working/watching.md:393-408`, `scripts/questions.sh:959-967`, S/hist.out

---

## Claim 20: item 2: "`archive` can say it moved an entry it left in place … the archive gets only a blank line … `migrate` uses the same two readers"

**Location:** `RD:114`
**Type:** Behavioral
**Verdict:** Verified
**Legibility-target:** for-orchestrator-synthesis
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the doc's own example heading; does not cover other escape sequences.

`archive` printed "archived 1 entry", the entry stayed in `questions.md`, and the archive gained one blank line besides its regenerated index table header. `check` calls the heading malformed. `migrate` likewise reports a move while the entry stays. Both use `extract_entry` and `live_without_entry`, each with `awk -v want=` (`scripts/questions.sh:306`, `:619`).

**Evidence:** `scripts/questions.sh:304-316`, `scripts/questions.sh:618-651`, S/misc.out

---

## Claim 21: item 3: "`check` does not name a heading at another level, indented, or with two blanks … no command lists such an entry … It reads only lines that start `### Q-`"

**Location:** `RD:115`; also `RD:43`
**Type:** Behavioral
**Verdict:** Verified
**Legibility-target:** for-orchestrator-synthesis
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three shapes with `check` and `open`; does not establish what widening `check` would do to other projects.

`check` prints "structure valid" for all three shapes, and `open` omits them. It does name `### Q-041·` and `### Q-041`. The reader is `grep -a '^### Q-' "$file"` (`scripts/questions.sh:461`; excerpt ends inside `cmd_check()`, rest read). The health check fails on `check` (`scripts/health-check.sh:1266`).

**Evidence:** `scripts/questions.sh:455-461`, S/misc.out

---

## Claim 22: usage text of `next-id`: "malformed or fenced ones included … refused, with no ID, when a file cannot be read or that number has more than 18 digits"

**Location:** `scripts/questions.sh:37-41`
**Type:** Behavioral / Error-handling
**Verdict:** Verified
**Legibility-target:** for-orchestrator-synthesis
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers malformed and fenced headings and the refusals; "any heading" is Claim 8, and the unsearchable-override case is in Claim 9's scope.

An unknown command prints this text and exits 1. A fenced `### Q-041` gives Q-042. A missing live file is refused too, with the `init` hint.

**Evidence:** `scripts/questions.sh:37-41`, `scripts/questions.sh:655-672`, S/ids.out

---

## Claim 23: usage text of `counts`: "The `build go` row is the owner's go on a brief before its build starts (a judgment entry, slug approve-STEM or reapprove-N-STEM); `real choice` is every judgment entry no other row holds"

**Location:** `scripts/questions.sh:54-57`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Legibility-target:** for-author
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers which entries each row holds; does not dispute the slugs or the `real choice` definition, which are exact.

The code matches both slug forms on judgment entries only, and `real choice` is the final `else` (`scripts/questions.sh:959-967`). "Before its build starts" fits `approve-STEM` only. A `reapprove-N-STEM` entry is for "a brief that would run again", and "no further run starts before its own go" (`skills/dev-cycle/SKILL.md:1313-1315`), so that build has already run at least once. The precise version: "before its build starts, or runs again after a surprise".

**Evidence:** `scripts/questions.sh:959-967`, `skills/dev-cycle/SKILL.md:1310-1316`, S/setup.out

---

## Claim 24: the comments in and above `cmd_next_id` (hidden command, grep's exit codes, 18 digits, `10#`)

**Location:** `scripts/questions.sh:653-668`
**Type:** Behavioral / Error-handling
**Verdict:** Verified
**Legibility-target:** for-orchestrator-synthesis
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all four comments; "runs a command hidden in what it is given" holds for a command inside a subscript, while a bare `$(touch M)` gives a syntax error and runs nothing.

- **grep.** With one unreadable file while another matches, grep exits 2, `(( $? == 1 ))` is false and the `die` runs. With no heading it exits 1, `ids` is empty and the result is Q-001.
- **`set -e` and pipefail.** `ids` and `max` are declared on an earlier line, so `local` does not mask a failure. A failing `sed` or `sort` stops the script through pipefail (read, not run).
- **18 digits.** 999999999999999999 gives a correct Q-1000000000000000000. 2^64 wraps. "Can wrap" is right, since 10^18 itself does not.

**Evidence:** `scripts/questions.sh:653-672`, S/ids.out

---

## Claim 25: `next-id` never prints an ID a heading in the three files already uses, and answers an ordinary file as main's script does

**Location:** `scripts/questions.sh:655-672` (brief criterion 2; caller's point 3)
**Type:** Invariant
**Verdict:** Verified
**Legibility-target:** for-orchestrator-synthesis
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers headings of the shape in Claim 8 and the file states below; does not hold for a quoted, list-item, underlined or BOM-prefixed heading, none of which the real files contain, nor for a second ID later in one heading (`### Q-007 supersedes ### Q-041` gives Q-008).

Old and new agree on zero-padded IDs, no entries, no watching.md, CRLF lines, a NUL byte and invalid UTF-8 (in the slug and in the body), no final newline, and a watching.md that links to a plain file.

**Evidence:** S/ids.out, S/hist.out, S/more.out

---

## Claim 26: names and comments of the four new `next-id` tests

**Location:** `test/questions-doc.bats:245-311`
**Type:** Behavioral
**Verdict:** Verified
**Legibility-target:** for-orchestrator-synthesis
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each heading and file state on the old script, run one at a time, because each test stops at its first failure there; does not establish coverage of shapes the tests omit.

- **Test 1.** The first heading runs the command, the second gives an arithmetic error, the third a wrong ID (Q-083), and `### Q-041 · ` was already right (Q-042).
- **Test 2.** All five headings give Q-004 on the old script in each of the three files.
- **Test 3.** The old script gives Q-001 for 2^64, and an ID with exit 0 for an unreadable archive, a dangling link and a directory.
- **Test 4.** It passes on both, as Claim 2 says.

**Evidence:** S/setup.out, S/ids.out, S/more.out

---

## Claim 27: name and comments of the new `counts` test (waits 1, 1 and 4; 8 opened, 8 answered; start of slug only; judgment only; numbers move to `real choice`)

**Location:** `test/scripts/questions-counts.bats:248-281`
**Type:** Behavioral
**Verdict:** Verified
**Legibility-target:** for-orchestrator-synthesis
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the fixture's arithmetic and the failure on the old script, which stops at the first `build go` assertion; does not establish the later assertions failing there.

The old script prints `real choice | 6 | 5 | 3 | 1 | 4` and no `build go` row, so it fails for the stated reason. The eight answered are Q-030 to Q-036 plus setup's Q-013, first committed by this test's first commit.

**Evidence:** `test/scripts/questions-counts.bats:12-54`, S/setup.out

---

## Claim 28: commit 7c65e7f9's message

**Location:** commit 7c65e7f9
**Type:** Behavioral
**Verdict:** Verified
**Legibility-target:** for-orchestrator-synthesis
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the fault, the fix, the row change and "123 code lines"; "every heading that starts with an ID" is Claim 8, and at this commit a non-plain watching file was still passed over (Claim 29).

The numstat gives 22+7+59+35 = 123.

**Evidence:** S/misc.out ("sizes"), S/setup.out

---

## Claim 29: commit e13c114d's message: a dangling link or directory "was passed over"; "two comments and six research-doc sentences said more than the code does"

**Location:** commit e13c114d
**Type:** Behavioral
**Verdict:** Verified
**Legibility-target:** for-orchestrator-synthesis
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the described behaviour and the counts of corrected text; does not cover the rubric row numbers (Claim 30).

At 7c65e7f9 both states print Q-004 with no warning. The diff narrows six overstated research-doc sentences and two code comments. Confidence is medium because where one sentence ends is a judgment.

**Evidence:** S/more.out

---

## Claim 30: commit d19fe28c: "no red, nine ambers fixed"; e13c114d: "rubric rows A1-A9 and C1-C4"

**Location:** commits d19fe28c, e13c114d
**Type:** Reference
**Verdict:** Unverifiable
**Legibility-target:** for-orchestrator-synthesis
**Confidence:** High
**Verification mode:** static
**Scope:** Covers only the review tallies and row numbers; the rest of d19fe28c's message checks out.

I was told not to read this branch's reports, so the rubric was not opened; comparing with it would settle this. Confirmed in the same message: "138 code lines" (26+9+68+35); the archive's blank line (Claim 20); one sentence reworded, on row 99.

**Evidence:** S/misc.out ("sizes"), S/more.out

---

## Claims Requiring Attention

### Incorrect
None.

### Stale
None.

### Mostly Accurate
All for-author. None is a wrong instruction or a behaviour fault.
- **Claim 4b** (`RD:22`): "every twelfth commit that touched them" gives 68 or 70, not 60; name the log command used.
- **Claim 8** (`RD:43`, `scripts/questions.sh:37-39`): "every Markdown heading" excludes headings in a block quote or list item, underlined ones, and one after a byte-order mark. No real file has one.
- **Claim 12** (`RD:49-68`): "every place" omits `cmd_counts`' `printf` of entry IDs and the one `trap` string. Both are safe.
- **Claim 16** (`RD:97`): "about 120 lines" is now 138.
- **Claim 23** (`scripts/questions.sh:54-57`): "before its build starts" does not fit `reapprove-N-STEM`, which comes before a further run.

### Unverifiable
- **Claim 13b** (`RD:70`): the count 6 of 588 needs the author's payload list; my two payloads gave 12. The pattern of hits is confirmed.
- **Claim 18** (`RD:105`): needs the marker commit, not yet written at d19fe28c.
- **Claim 30** (commits d19fe28c, e13c114d): needs the rubric, which I was told not to read.

No Incorrect verdict, so nothing qualifies for `docs/reviews/hallucination-patterns.md`. No claim matched a pattern there.

## Goal-Alignment Note
- Success criterion (restated verbatim): a complete code-fact-check report, in the skill's format, returned as your final message (not written to a file).
- Answered: all eight points. Point 1: Claims 8, 22, 23. Point 2: 9, 24. Point 3: 8, 25. Point 4: 11, 12, 13a, 13b. Point 5: 3, 5, 13a, 13b, 14, 19. Point 6: 19 to 21. Point 7: 2, 26, 27. Point 8: 1, 28 to 30.
- Out of scope: docs/reviews/, whether the design choices are right, and the health check, which I did not run.
- Escalate: nothing blocks the landing. The five Mostly accurate items are small wording fixes. All my processes have ended and the worktree is clean.
