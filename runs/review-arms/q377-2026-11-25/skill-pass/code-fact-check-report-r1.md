# Code Fact-Check Report

Commit: e69bb568

**Repository:** /tmp/claude-1000/-workspace/99be37fe-f3b3-40e0-9c02-7906117fda32/scratchpad/q377/target-skill (branch `work`)
**Scope:** branch diff `git diff main...HEAD` (main ad2dcd30 .. e69bb568): `docs/working/research-2026-11-24-board-answer-file.md`, `guides/cross-project-board.md`, `scripts/board.sh`, `scripts/lib/board-answer-file.sh`, `scripts/lib/board-answer.sh`, `test/scripts/board.bats`, and the commit messages of 54b7b020 and e69bb568
**Checked:** 2026-11-25
**Total claims checked:** 56
**Summary:** 38 verified, 11 mostly accurate, 2 stale, 5 incorrect, 0 unverifiable

Hallucination-pattern log (`docs/reviews/hallucination-patterns.md`) read first. Its five entries are all miscounted numbers or consumers in other subsystems, and no claim here matches them. No Incorrect verdict below is a fabricated symbol, so the log needs no new entry.

**Execution provenance.** All paths below are relative to the scratch directory `SC=/tmp/claude-1000/-workspace/99be37fe-f3b3-40e0-9c02-7906117fda32/scratchpad/q377/skill-scratch/fact-check`. CL is the clone above.

| ID | Command | cwd | Exit | UTC time | Output |
|---|---|---|---|---|---|
| E1 | `timeout 600 bats -f answer-file test/scripts/board.bats` | CL | 0 (6/6 ok) | 2026-11-26T07:30:35Z | `SC/bats-answer-file.log` |
| E2 | `timeout 600 bats -f 'library missing\|usage\|bad arguments\|not a question' test/scripts/board.bats` | CL | 0 (2/2 ok) | 2026-11-26T07:33:48Z | `SC/bats-missing-lib.log` |
| E3 | `timeout 600 bats test/scripts/board.bats` | CL | 0 (51/51 ok) | 2026-11-26T07:33:57Z | `SC/bats-board-full.log` |
| E4 | `timeout 30 bash probe.sh CL/scripts/lib/board-answer.sh`. It calls the real `run_answer` twice in a loop, under `set +e` as the callers do, with `answer` stubbed to stop with status 2. | `SC/probe1` | 1 | 2026-11-26T07:32:58Z | `SC/probe1/out.txt`, `SC/probe1/probe.sh` |
| E5 | `timeout 30 bash probe.sh CL`. It runs the real `answer_file` on a two-answer file with `answer` stubbed: Q-001 stops with status 2, Q-002 is written. | `SC/probe2` | 1 | 2026-11-26T07:33:12Z | `SC/probe2/out.txt`, `SC/probe2/home/.local/state/claude-board/runs.log` |
| E6 | `timeout 30 bash probe.sh CL`. It feeds edge lines to the real `board_line` and `entry_line`. | `SC/probe3` | 0 | 2026-11-26T07:33:38Z | `SC/probe3/out.txt` |
| E7 | `timeout 30 bash probe.sh`. It tests errexit under a plain call, under `\|\|`, and how `local -` restores options. Bash 5.2.15. | `SC/probe4` | 0 | 2026-11-26T07:35:12Z | `SC/probe4/out.txt` |
| E8 | `OUTDIR=SC/probe5 timeout 300 bats probe.bats`. Case 1: `DRY=1 WANT_SLUG=wrong` exported into a single `answer`. Case 2: an unedited listing whose slugs hold `:` or a blank. | `SC/probe5` | 0 | 2026-11-26T07:36:51Z | `SC/probe5/bats.out`, `SC/probe5/probe-dry-env.out`, `SC/probe5/probe-check.out`, `SC/probe5/probe-slug.out` |
| E9 | `wc -l` at base and HEAD, and `git log main..HEAD` | CL | 0 | 2026-11-26T07:37:03Z | `SC/wc-and-log.txt` |

No probe process is still running: every command above ran in the foreground under `timeout`.

---

## Claim 1: "`scripts/board.sh` (161 lines at base) … `scripts/lib/board-answer.sh` (239) … `scripts/lib/board-collect.sh` (198)"; "`board-answer.sh` would reach ~370 of ~400 lines"; "files under ~400 lines (S8)"

**Location:** `docs/working/research-2026-11-24-board-answer-file.md:10-12`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the base line counts, the projected ~370 and the HEAD sizes; does not establish anything about S8 beyond the line counts.
**Legibility-target:** for-orchestrator-synthesis

E9 printed `main:scripts/board.sh 161`, `main:scripts/lib/board-answer.sh 239` and `main:scripts/lib/board-collect.sh 198`. At HEAD the files are 174, 275, 198 and 94 lines (`scripts/lib/board-answer-file.sh`), all under 400. 275 + 94 = 369, which matches "~370".

**Evidence:** `SC/wc-and-log.txt`, `docs/working/research-2026-11-24-board-answer-file.md:16`, `:20`

---

## Claim 2: "FP-118 and FP-159 (errexit surprises around status and read) are the relevant family"

**Location:** `docs/working/research-2026-11-24-board-answer-file.md:6`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that both IDs exist and are errexit patterns; does not establish that the code fully avoids that family (see Claim 4b).
**Legibility-target:** for-orchestrator-synthesis

`docs/failure-patterns.md:260` reads `**FP-118** … symptom:exit-5-dead-code-pipeline-status-kills-shell-under-errexit` and `:301` reads `**FP-159** … symptom:read-at-eof-under-errexit-kills-script-before-abort-message`.

**Evidence:** `docs/failure-patterns.md:260`, `docs/failure-patterns.md:301`

---

## Claim 3: "Path A, inside `answer`: one read, no window between check and write … It runs after the route checks, so an absent or watch entry keeps its own, clearer refusal."

**Location:** `docs/working/research-2026-11-24-board-answer-file.md:22`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the order of the checks inside `answer` and that the slug comes from the same `read_main` the rewrite uses; does not establish anything about concurrency with other writers, which the later update-ref compare-and-swap covers.
**Legibility-target:** for-orchestrator-synthesis

`scripts/lib/board-answer.sh:203-206` runs `mkdir "$d"; read_main "$d"`, then the `open_rows` loop, then `oslug="$slug"`, then the watch refusal `deferred|trigger) nope "$QID is a watch …"`. The absent check is `:215`, the `you:` check is `:216`, and the guard is at `:218-219`: `[[ -z "${WANT_SLUG:-}" || "$WANT_SLUG" == "$oslug" ]] || nope "slug differs: …"`. The rewrite at `:233` reads `"$d/questions.md"`, the same file `read_main` wrote.

**Evidence:** `scripts/lib/board-answer.sh:186-239`

---

## Claim 4a: "`local -` restores the caller's options, so the file's loop can call it under `set +e` and read a 1" (for a 1 that `answer` itself returns)

**Location:** `docs/working/research-2026-11-24-board-answer-file.md:24`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the paths where `run_answer` reaches a `return` statement (`answer` exited 0, 1 or 3); does not cover the "board stopped" branch, which never reaches its `return` (Claim 4b).
**Legibility-target:** for-orchestrator-synthesis

In E7, `g() { local -; set -e; return 1; }` called under `set +e` printed `g returned 1, still running`. In E1, the stale-slug test (`… 0 written, 1 not written …; exit 1`) and the exit-3 test (beta refused, then alpha written) both continue past a 1.

**Evidence:** `scripts/lib/board-answer.sh:173-184`, `SC/probe4/out.txt`, `SC/bats-answer-file.log`

---

## Claim 4b: the same sentence, for the "board stopped (exit N) before moving" path

**Location:** `docs/working/research-2026-11-24-board-answer-file.md:24`
**Type:** Behavioral / Error-handling
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the branch `run_answer` takes when `answer` exits with a status other than 0, 1 or 3 before the ref moved; does not establish how often an unmodelled failure occurs in practice (any `git` failure under `set -e`, such as exit 128, reaches it).
**Legibility-target:** for-author

```bash
# scripts/lib/board-answer.sh:176-183
  set +e; ( set -e; answer ); rc=$?; set -e
  if [[ -e "$TMP/moved" && $rc -ne 0 && $rc -ne 3 ]]; then
    echo "board: $PROJ's main has the answer, but the board stopped after writing it (exit $rc)" >&2; return 0
  fi
  if [[ $rc -gt 1 && ! ( $rc -eq 3 && -e "$TMP/moved" ) ]]; then
    ( nope "the board stopped (exit $rc) before moving $PROJ's main" ); return 1
  fi
```
(excerpt ends :183; enclosing run_answer() continues to :184 — read)

`:176` turns errexit back on inside `run_answer`. `nope` always `exit 1`s (`:26`), so the subshell `( nope … )` fails and errexit ends the whole shell with status 1. The `return 1` never runs, and the caller's loop never reads a 1. In E4 the loop printed the NOT WRITTEN block once and then stopped (exit 1). It never printed `loop 1: run_answer returned …` or `reached the end`.

**Evidence:** `scripts/lib/board-answer.sh:23-27`, `:173-184`, `SC/probe1/out.txt`

---

## Claim 5a: "`--dry-run`: a `DRY` input that stops `answer` … before `git hash-object -w`, so a dry run … writes no object …; `log_run` writes nothing on a dry run."

**Location:** `docs/working/research-2026-11-24-board-answer-file.md:27`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the position of the stop, the absence of objects, commits and run-log lines, and that nothing before the stop writes to the repo (only `$TMP` is written); does not establish which checks a dry run skips (Claim 5b).
**Legibility-target:** for-orchestrator-synthesis

`scripts/lib/board-answer.sh:237-241` shows `if [[ -n "${DRY:-}" ]]; then … exit 0` immediately before `blob="$(git hash-object -w …)"`, and `:14` shows `[[ -z "${DRY:-}" ]] || return 0` in `log_run`. In E1 the dry-run test asserts `still alpha && still beta`, an unchanged `count-objects -v`, and `[ ! -e …/runs.log ]`, and it passed. Nothing before `:237` writes to the repo or its checkout (paraphrased — no quote available because the commands before the stop span `:188-236` and the helpers `read_main`, `wt_scan`, `gitdir_link` and `w_check`: their writes are `mkdir "$d"`, `$d/*`, `$TMP/wts` and `$TMP/r`, all under `$TMP`; the git calls are `rev-parse`, `ls-tree`, `worktree list`, `config --get`, `ls-files` and `symbolic-ref`).

**Evidence:** `scripts/lib/board-answer.sh:11-16`, `:186-241`, `scripts/lib/board-collect.sh:40-59`, `SC/bats-answer-file.log`

---

## Claim 5b: "stops `answer` after its last check … so a dry run reports the real verdicts"

**Location:** `docs/working/research-2026-11-24-board-answer-file.md:27`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers which refusals a dry run can and cannot report; does not establish how likely the skipped post-conditions are to fail.
**Legibility-target:** for-author

The stop is after the last *pre-write* check. `answer` has three more refusals after `git hash-object -w`, and a dry run never reaches them: `:248-249` (`nope "the new commit changes more than $f"`), `:250-252` (`nope "the cycle's reader does not read the new commit as this answer"`) and `:253-254` (the compare-and-swap, `nope "$MAIN moved while the board wrote"`). A more precise wording: "after its last check before the first write". The same overstatement appears in Claims 19b, 41b, 43 and 46.

**Evidence:** `scripts/lib/board-answer.sh:237-254`

---

## Claim 6: "`DRY` and `WANT_SLUG` are set by `board.sh` before use, never inherited from the environment, so a single answer is never a dry run."

**Location:** `docs/working/research-2026-11-24-board-answer-file.md:28`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the environment variables `DRY` and `WANT_SLUG` reaching a single `answer`; does not establish anything about other inherited variables.
**Legibility-target:** for-orchestrator-synthesis

`scripts/board.sh:73` runs `DRY="" WANT_SLUG="" AFILE=""` after `scrub_reexec` (`:69`). The re-executed child runs `:73` too, and nothing before `:73` reads either variable. In E8 case 1, `DRY=1 WANT_SLUG=wrong board "$BOARD" answer alpha Q-001 '[1]'` printed `WRITTEN to …/alpha: Q-001 · pick-a-name on main at e5100444a360` with no `WOULD`, and main moved by one commit.

**Evidence:** `scripts/board.sh:69-78`, `scripts/lib/dev-cycle-read.sh:142-147`, `SC/probe5/probe-dry-env.out`

---

## Claim 7: "Duplicate key: the project's registry line when exactly one matches …, else the header text; the ID." / "A duplicate prints `NOT WRITTEN … answered more than once` without a paste line" / "An `IGNORED LINE`, or a file with no answered line, makes the exit 1"

**Location:** `docs/working/research-2026-11-24-board-answer-file.md:29-31`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the key, the duplicate message and the exit-1 rule; does not establish the exit when a later answer aborts the run (Claim 21).
**Legibility-target:** for-orchestrator-synthesis

`scripts/lib/board-answer-file.sh:61` reads `k="$([[ $M -eq 1 ]] && printf '%s' "$P" || printf '?%s' "$proj") $E_ID"`. `:70` prints `NOT WRITTEN to %s: %s is answered more than once in this file (lines %s), so none of them is written` with no paste line, and `:84` reads `[[ $st -eq 3 ]] || [[ $nw -eq 0 && $ig -eq 0 && ${#lns[@]} -gt 0 ]] || st=1`. In E1 the duplicate test ("lines 2 and 4") and the IGNORED / no-answer test (exit 1) passed.

**Evidence:** `scripts/lib/board-answer-file.sh:47-94`, `SC/bats-answer-file.log`

---

## Claim 8: "Parsing splits on the listing's two-blank columns; a slug with a blank, single blanks, or a missing colon after a slug followed by text is IGNORED, never a silent skip. A slug holding `:` would mis-split, and then the stale guard refuses it (fail closed)."

**Location:** `docs/working/research-2026-11-24-board-answer-file.md:32`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `entry_line` on these shapes, and that a listing never actually holds such slugs; does not cover owner-typed lines that `board_line` skips (Claim 15).
**Legibility-target:** for-orchestrator-synthesis

In E6, `Q-001  you: judgment     pick a name` gave `rc=2` (IGNORED), and `Q-001  you: judgment     a:b` gave `rc=0 slug=[a] text=[b]`. With slug `a`, the guard at `board-answer.sh:218` refuses against the real slug. E8 case 2 showed that `questions.sh check` refuses both shapes (`✗ questions.md: malformed entry heading: ### Q-001 · pick:a-name`). That repo lists as `UNREADABLE`, so an unedited listing never carries such a slug.

**Evidence:** `scripts/lib/board-answer-file.sh:33-45`, `SC/probe3/out.txt`, `SC/probe5/probe-check.out`, `SC/probe5/probe-slug.out`

---

## Claim 9: "The answers file is read by its real path, resolved before `cd /`; an unreadable path is exit 2."

**Location:** `docs/working/research-2026-11-24-board-answer-file.md:33`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a missing path and the order of resolution; does not separately test a directory or an unreadable-permission file (static: `-f` and `-r` refuse both).
**Legibility-target:** for-orchestrator-synthesis

`scripts/board.sh:75`: `AFILE="$(realpath -e -- "$2" 2>/dev/null)" && [[ -f "$AFILE" && -r "$AFILE" ]] || die "refusing to run: $2 is not a readable file"`. This runs before `cd /` at `:84`, and `die` exits 2 (`:52`). In E1 the test with `none.txt` asserts status 2 and that message, and it passed.

**Evidence:** `scripts/board.sh:52`, `:74-84`, `SC/bats-answer-file.log`

---

## Claim 10: "See the commit log on this branch for the test runs (touched suite, hermeticity lint, health check, confinement probe)."

**Location:** `docs/working/research-2026-11-24-board-answer-file.md:45`
**Type:** Reference
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the two commits on `main..HEAD`; does not establish whether the runs happened, only that the commit log does not record them.
**Legibility-target:** for-author

The branch has two commits, 54b7b020 and e69bb568 (E9). Neither body mentions a test run, the hermeticity lint, the health check or a confinement probe. Their bodies hold only the summary paragraph and `Confidence: high` / `Notes: …` lines (paraphrased — no quote available because the claim is about the absence of text; `SC/wc-and-log.txt` holds both bodies in full). The section points the reader at a record that does not exist.

**Evidence:** `SC/wc-and-log.txt`

---

## Claim 11: "together with … `lib/board-answer.sh` (writing an answer) and `lib/board-answer-file.sh` (reading an answers file) it needs beside it; with any of them missing it refuses to run (exit 2)"

**Location:** `guides/cross-project-board.md:5`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the refusal for each lib in all three modes; does not establish anything about `install.sh`'s payload, which the diff does not touch.
**Legibility-target:** for-orchestrator-synthesis

`scripts/board.sh:53-55` loops over `"$QS" "$LIB" "$HF" "$COLLECT" "$ANSWER" "$AFILE_LIB"`, and each missing file reaches `die "refusing to run: $f is missing …"`. In E2 the missing-library test (all three libs × `list`, `answer`, `file`) passed.

**Evidence:** `scripts/board.sh:51-55`, `SC/bats-missing-lib.log`

---

## Claim 12: "`2`: … arguments other than the `answer` and `answer-file` forms below (or an answers file that is not a readable file)" / "`3` (`answer` and `answer-file` only)"

**Location:** `guides/cross-project-board.md:62-63`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the refused argument shapes tested (none, `--wet`, an extra word, a missing file) and an exit 3 from `answer-file`; does not establish exit 3 surviving an aborted run (Claim 21).
**Legibility-target:** for-orchestrator-synthesis

`scripts/board.sh:56-57` refuses anything outside `$# -eq 0`, `answer` with 4 arguments, or `answer-file` with 2 arguments (or 3 ending in `--dry-run`). E1's last test asserts exit 2 for `""`, `"$f --wet"` and `"$f --dry-run x"`, and exit 3 under the `mv` shim. Both passed.

**Evidence:** `scripts/board.sh:56-58`, `SC/bats-answer-file.log`

---

## Claim 13: "A `== PATH` header sets the project …, matched against the registry as `answer`'s `PROJECT` is" / "An entry line is `Q-NNN`, two or more blanks, the route, two or more blanks, the slug, then `: TEXT`."

**Location:** `guides/cross-project-board.md:111-112`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers header matching and column splitting; does not establish the trailing-colon-with-no-text case (it parses as an answer and `answer` then refuses it as empty, Claim 30).
**Legibility-target:** for-orchestrator-synthesis

`scripts/lib/board-answer-file.sh:53` reads `if [[ "$l" =~ ^==\ +(.+)$ ]]; then proj="${BASH_REMATCH[1]}"`, and `:67` passes `PROJ="${projs[i]}"` to `run_answer`, which runs `answer`'s `project_line`. The route column holds one blank (`you: judgment`), and `:38-39` (`[[ "$rest" == *"  "* ]]`, `rest="${rest#*  }"`) splits on the first double blank. E6 parsed `Q-001  you: walkthrough  s: t` (a 16-character route followed by exactly two blanks) as `slug=[s] text=[t]`.

**Evidence:** `scripts/lib/board-answer-file.sh:33-63`, `SC/probe3/out.txt`

---

## Claim 14: "Skipped, with nothing printed: blank lines, an entry with no `: TEXT`, and every other line the board prints (the `main` line, `feedback`, `weekly`, `nothing open for you`, `UNREADABLE …`, `REGISTRY LINE …` and the footer)."

**Location:** `guides/cross-project-board.md:113`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every line `render_text`, the listing's footer and `board-collect.sh`'s records can print to stdout (stderr lines never reach a saved file); does not cover owner-typed lines (Claim 15).
**Legibility-target:** for-orchestrator-synthesis

Checked against each printer (paraphrased — no quote available because the printers span `scripts/board.sh:110-127`, `:148`, `:164-173`, `scripts/lib/board-collect.sh:40-59`, `:92-130`, `:134-173` and `scripts/harness-feedback.py:584-621`):
- The `head`, `main`, `entry` and `end` records print `== PATH`, `main DAY · N open watch(es)`, the entry columns and `nothing open for you`.
- Every `unreadable` value starts with `UNREADABLE` or `no questions doc on main: `.
- Every feedback and weekly line starts `feedback ` / `feedback:` / `weekly ` / `weekly:`.
- The footer prints the counts line, `To answer: board.sh answer …`, `board: the registry … lists no project` and `feedback not compared: …`.

`board_line` (`scripts/lib/board-answer-file.sh:20-28`) matches each of these. E1's first test feeds a real listing plus five such lines and asserts no IGNORED, and E6 confirmed the `main … ·` line matches under `LC_ALL=C`.

**Evidence:** `scripts/lib/board-answer-file.sh:20-28`, `scripts/board.sh:110-127`, `:162-173`, `scripts/lib/board-collect.sh:40-173`, `SC/bats-answer-file.log`, `SC/probe3/out.txt`

---

## Claim 15: "Anything else prints `IGNORED LINE N: …`, so a typo … is never dropped silently."

**Location:** `guides/cross-project-board.md:114`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers lines that are neither listing lines nor entries; does not establish whether an owner would ever type such a line.
**Legibility-target:** for-author

`board_line` skips by prefix, not by exact listing shape: `[[ "$l" =~ ^(feedback|weekly)[\ :] ]]` and `[[ "$l" == UNREADABLE* || … "REGISTRY LINE "* ]]` (`scripts/lib/board-answer-file.sh:25-26`), and `"To answer: board.sh answer "*` (`:28`). E6 skipped `weekly notes: Q-001 is [1]`, `feedback: please do Q-002` and `UNREADABLE? no, answer Q-3` silently. The precise rule: anything that is not a header, an entry, or a line starting with one of the listing's prefixes prints IGNORED. The named typo classes (missing colon, single blanks, answer above a header) are all caught.

**Evidence:** `scripts/lib/board-answer-file.sh:20-28`, `SC/probe3/out.txt`

---

## Claim 16: "Each answer goes through `answer` itself, with every check above, and prints its `WRITTEN` or `NOT WRITTEN` lines (a `NOT WRITTEN` with the line to paste)."

**Location:** `guides/cross-project-board.md:115`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers which answered lines reach `answer` and what they print; does not establish the abort path's effect on later lines (Claim 21).
**Legibility-target:** for-author

A duplicated ID never reaches `answer`. `scripts/lib/board-answer-file.sh:69-72` prints `NOT WRITTEN to %s: %s is answered more than once …` and `continue`s, with no paste line. The guide's "Twice" bullet and research `:30` say so, but this bullet's blanket "a `NOT WRITTEN` with the line to paste" does not hold for that case. A precise version: "each answer not refused as a duplicate goes through `answer` …".

**Evidence:** `scripts/lib/board-answer-file.sh:65-82`

---

## Claim 17: "**Stale file:** the slug on the line must be the entry's slug on main, or the line is refused (`NOT WRITTEN … slug differs`)."

**Location:** `guides/cross-project-board.md:116`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the guard on an open `you:` entry; does not cover absent or watch entries, which are refused earlier with their own reasons (Claim 3).
**Legibility-target:** for-orchestrator-synthesis

`scripts/lib/board-answer.sh:218-219`: `|| nope "slug differs: the line says $WANT_SLUG, $QID on $MAIN is $oslug (a listing older than main?)"`. In E1, the stale-slug test asserts this message, the paste line, and `still alpha`. It passed.

**Evidence:** `scripts/lib/board-answer.sh:217-219`, `SC/bats-answer-file.log`

---

## Claim 18: "**Twice:** the same project (by its registry line) and ID answered on two lines refuses both; the other lines still run."

**Location:** `guides/cross-project-board.md:117`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the duplicate refusal and the rest of the loop continuing after it; does not cover a header text that matches no registry line or several (then the key is the header text, `:61`).
**Legibility-target:** for-orchestrator-synthesis

E1's duplicate test (`== alpha` and `== $BATS_TEST_TMPDIR/alpha`) asserts both NOT WRITTEN lines, Q-002 written, `1 written, 2 not written`, and Q-001 still `open`. It passed.

**Evidence:** `scripts/lib/board-answer-file.sh:59-72`, `SC/bats-answer-file.log`

---

## Claim 19a: "`--dry-run` … prints `WOULD WRITE to …` for each line that would be written: no commit, no git object and no run-log line."

**Location:** `guides/cross-project-board.md:118`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the output and the absence of writes; does not cover which checks run (Claim 19b).
**Legibility-target:** for-orchestrator-synthesis

`scripts/lib/board-answer.sh:238`: `printf 'WOULD WRITE to %s: %s on %s%s\n%s\n' …; exit 0`. `answer_file` skips `log_run` when `DRY` is set (`board-answer-file.sh:86-92`). E1's dry-run test passed (see Claim 5a).

**Evidence:** `scripts/lib/board-answer.sh:237-239`, `scripts/lib/board-answer-file.sh:86-92`, `SC/bats-answer-file.log`

---

## Claim 19b: "`--dry-run` runs every check"

**Location:** `guides/cross-project-board.md:118`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Same finding as Claim 5b; does not establish how often the skipped post-conditions fail.
**Legibility-target:** for-author

The post-write checks at `scripts/lib/board-answer.sh:248-254` (`nope "the new commit changes more than $f"`, the cycle-reader re-read, and the compare-and-swap) do not run on a dry run. A precise version: "runs every check made before the first write".

**Evidence:** `scripts/lib/board-answer.sh:237-254`

---

## Claim 20: "A footer counts the lines: `W written, N not written, I ignored lines; exit X` (`--dry-run, nothing written: …` on a dry run). The run log gets one `answer-file` line beside each answer's own."

**Location:** `guides/cross-project-board.md:120`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers runs that reach the end of `answer_file`; an aborted run (Claim 21) prints no footer and no `answer-file` log line.
**Legibility-target:** for-orchestrator-synthesis

`scripts/lib/board-answer-file.sh:90-91` reads `log_run "answer-file written=$w not=$nw ignored=$ig exit=$st"` and `printf '\n%d written, %d not written, %d ignored line%s; exit %d\n'`. E1's first test asserts `… answer Q-001 written … answer Q-002 written … answer-file written=2 not=0 ignored=0 exit=0`, and it passed.

**Evidence:** `scripts/lib/board-answer-file.sh:83-93`, `SC/bats-answer-file.log`

---

## Claim 21: "`3`: at least one answer is on main while its checkout could not be brought level …, whatever else happened."

**Location:** `guides/cross-project-board.md:124`
**Type:** Behavioral / Error-handling
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a run in which some answer's `answer` subshell exits with a status other than 0, 1 or 3 before its ref moved; does not establish the 3 > 1 > 0 computation itself, which is correct when the loop completes (Claim 33).
**Legibility-target:** for-author

Because of Claim 4b, the `( nope … )` at `scripts/lib/board-answer.sh:181` ends the whole `board.sh` process with status 1. Earlier answers have been written, and possibly one returned 3, but the run exits 1. Later lines never run, and `answer_file` never reaches its footer or its `answer-file` run-log line (`board-answer-file.sh:83-93`). In E5, Q-001 stopped with status 2: the output was its NOT WRITTEN block only, the exit was 1, Q-002 was never attempted, and the run log held only `answer Q-001 printed`. The "the other lines still run" property (Claim 18) also fails on this path. One more consequence of the same mechanism: at that moment `TMP` is `$base/fN` (`:73`), so the EXIT trap (`board.sh:105`) removes only that subdirectory and leaves `$base` behind (paraphrased — no quote available because this is inferred from the trap's late `$TMP` expansion together with `:73`; the probe stubbed `answer` and did not exercise the trap).

**Evidence:** `scripts/lib/board-answer.sh:173-184`, `scripts/lib/board-answer-file.sh:65-93`, `scripts/board.sh:105`, `SC/probe2/out.txt`, `SC/probe2/home/.local/state/claude-board/runs.log`

---

## Claim 22: "`1`: otherwise, at least one line was not written or ignored, or the file holds no answered line." / "`0`: every answered line was written (on a dry run: would be)." / "`2`: the run refused before reading any repo, as for the listing."

**Location:** `guides/cross-project-board.md:125-127`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers completed runs and the pre-read refusals; an aborted run also exits 1 but without a footer (Claim 21).
**Legibility-target:** for-orchestrator-synthesis

The `scripts/lib/board-answer-file.sh:84` expression quoted in Claim 7 gives these results. E1's tests cover all three: exit 1 (IGNORED, stale, duplicate, dry run with a refusal), exit 0 (the clean run and the clean dry run) and exit 2.

**Evidence:** `scripts/lib/board-answer-file.sh:83-93`, `SC/bats-answer-file.log`

---

## Claim 23: usage "`board.sh answer-file FILE [--dry-run]` (a saved listing's answered lines, lib/board-answer-file.sh; exit 3 > 1 > 0 as answer's)", and the argument checks

**Location:** `scripts/board.sh:16-19`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three accepted forms and the refusals for every other form (usage message, exit 2), and that `Q-NNN` is checked only for the 4-argument form; does not cover the abort-path exit (Claim 21).
**Legibility-target:** for-orchestrator-synthesis

`scripts/board.sh:56-58` is quoted in Claim 12. `:58` reads `[[ $# -ne 4 || "$3" =~ ^Q-[0123456789]+$ ]]`, so `answer-file`'s `$3` (`--dry-run`) is never ID-checked. In E3 the usage tests (old and new forms) passed.

**Evidence:** `scripts/board.sh:56-58`, `SC/bats-board-full.log`

---

## Claim 24: "Exit: … 3 (answer only) written to main, but the checkout with main checked out is behind it, and the repair is printed; 2 the run refused before reading any repo (a missing file beside this script, no perl or python3, no registry, bad arguments, a today that is not a real date)."

**Location:** `scripts/board.sh:24-30`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the header's exit list; does not establish anything about the guide, which was updated (Claim 12).
**Legibility-target:** for-author

`answer-file` also exits 3 (`scripts/lib/board-answer-file.sh:80`, `3) w=$((w + 1)); st=3 ;;`), and E1's exit-3 test passed. The header still says `3 (answer only)`. Its exit-2 list also does not name the new refusal at `:75` (`… is not a readable file`). Line 19's usage note says `exit 3 > 1 > 0 as answer's`, so the header contradicts its own usage block.

**Evidence:** `scripts/board.sh:19`, `:24-30`, `:75`, `SC/bats-answer-file.log`

---

## Claim 25: "The answers file by its real path, before the cd below. DRY and WANT_SLUG are set here, never inherited, so a single answer is never a dry run."

**Location:** `scripts/board.sh:70-71`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Same evidence as Claims 6 and 9; does not establish anything about other inherited variables.
**Legibility-target:** for-orchestrator-synthesis

`:73` (`DRY="" WANT_SLUG="" AFILE=""`) runs after `scrub_reexec` and before `cd /` (`:84`). E8 case 1 (exported `DRY=1 WANT_SLUG=wrong`) still wrote.

**Evidence:** `scripts/board.sh:69-84`, `SC/probe5/probe-dry-env.out`

---

## Claim 26: "`if [[ -n "$AFILE" ]]; then answer_file; fi  # it exits`"

**Location:** `scripts/board.sh:135`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every path out of `answer_file` (the final `exit "$st"`, and the errexit abort of Claim 21); does not establish that the exit code is the documented one on the abort path.
**Legibility-target:** for-orchestrator-synthesis

`scripts/lib/board-answer-file.sh:93` reads `exit "$st"`, and the abort path also ends the process. The call sits in an `if` body, not its condition, so errexit stays in force inside it.

**Evidence:** `scripts/board.sh:135`, `scripts/lib/board-answer-file.sh:47-94`

---

## Claim 27: "This file only parses: every answered line goes through lib/board-answer.sh's run_answer, with all of answer's checks, so the board keeps one write path (S3)."

**Location:** `scripts/lib/board-answer-file.sh:5-7`
**Type:** Architectural
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers what this file writes and which lines reach `run_answer`; does not establish S3 for the listing path.
**Legibility-target:** for-author

The one-write-path conclusion holds. The file runs no git command, and its only writes are `mkdir -- "$TMP"` under the board's temp dir (`:73`) and `log_run` (`:90`). But not every answered line goes through `run_answer`: a duplicated ID is refused here (`:69-72`, `continue`), and so is an answer above any header (`:57`). The file also runs the loop, the exit mapping, the footer and the run-log line, which is more than parsing. Precise version: "this file parses and dispatches; every line it writes goes through run_answer".

**Evidence:** `scripts/lib/board-answer-file.sh:47-94`

---

## Claim 28: "Sourced, never run, by board.sh from its own directory, after lib/board-answer.sh (run_answer, project_line, log_run) and lib/board-collect.sh (trim). board.sh sets AFILE (the file's real path) and DRY (non-empty for --dry-run)."

**Location:** `scripts/lib/board-answer-file.sh:9-12`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the source order and the inputs; does not cover install packaging.
**Legibility-target:** for-orchestrator-synthesis

`scripts/board.sh:64-68` sources `"$COLLECT"`, then `"$ANSWER"`, then `"$AFILE_LIB"`, and `:75-77` sets `AFILE` and `[[ $# -eq 2 ]] || DRY=1`. The functions named are defined at `board-answer.sh:12`, `:157` and `:173`, and at `board-collect.sh:176`.

**Evidence:** `scripts/board.sh:61-78`, `scripts/lib/board-answer.sh:12`, `:157`, `:173`, `scripts/lib/board-collect.sh:176`

---

## Claim 29a: "Skipped: blank lines, an entry line with no `: TEXT`, and every other line the listing prints."

**Location:** `scripts/lib/board-answer-file.sh:16-17`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Same evidence as Claim 14; does not cover owner-typed lines.
**Legibility-target:** for-orchestrator-synthesis

`board_line` (`:20-28`) and `entry_line`'s `return 1` (`:41`) skip these lines, and `answer_file` drops a return of 1 at `:56` (`[[ $rc -ne 1 ]] || continue`). See Claim 14 for the printer-by-printer check.

**Evidence:** `scripts/lib/board-answer-file.sh:20-28`, `:40-42`, `:54-56`, `SC/bats-answer-file.log`, `SC/probe3/out.txt`

---

## Claim 29b: "Anything else prints `IGNORED LINE N: ...`."

**Location:** `scripts/lib/board-answer-file.sh:17`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Same finding as Claim 15; does not establish whether an owner would type such a line.
**Legibility-target:** for-author

The prefix tests at `:25-28` skip owner-typed lines that start with `feedback`/`weekly` followed by a blank or colon, `UNREADABLE`, `REGISTRY LINE `, `no questions doc on main: ` or `To answer: board.sh answer `. E6 confirmed three such lines were skipped silently.

**Evidence:** `scripts/lib/board-answer-file.sh:20-28`, `SC/probe3/out.txt`

---

## Claim 30: "sets E_ID, E_SLUG and E_TEXT and returns 0 for an answer; returns 1 for an entry with no `: TEXT` (skipped); returns 2 for a line that is neither."

**Location:** `scripts/lib/board-answer-file.sh:30-32`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each return path on the shapes probed; "an answer" includes `slug:` with empty text (return 0, `E_TEXT=''`), which `answer` then refuses with `nope "the answer is empty"` (`board-answer.sh:189`), loudly, never silently.
**Legibility-target:** for-orchestrator-synthesis

E6 results:
- `pick-a-name:` returned 0 with empty text.
- `pick-a-name:  x: y` returned 0 with text `x: y` (later colons are kept; leading blanks and tabs are stripped, `:43`).
- A tab before the text returned 0 with text `x`.
- `Q-001  agent             s` returned 1.
- `pick a name` returned 2, and single-blank columns returned 2 (E1 test 2).

**Evidence:** `scripts/lib/board-answer-file.sh:33-45`, `SC/probe3/out.txt`, `SC/bats-answer-file.log`

---

## Claim 31: "The same project (by its registry line, when exactly one matches) and ID."

**Location:** `scripts/lib/board-answer-file.sh:59`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Same evidence as Claim 7; does not cover a header text that matches no registry line or several (then the header text is the key).
**Legibility-target:** for-orchestrator-synthesis

`:60-61` reads `PROJ="$proj"; project_line` and `k="$([[ $M -eq 1 ]] && printf '%s' "$P" || printf '?%s' "$proj") $E_ID"`. E1's by-name/by-path duplicate test passed.

**Evidence:** `scripts/lib/board-answer-file.sh:59-63`, `SC/bats-answer-file.log`

---

## Claim 32: "Not under if or ||, which would switch errexit off inside answer."

**Location:** `scripts/lib/board-answer-file.sh:74`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the bash rule and that `:75` is a plain call; does not establish that the plain call returns, which it does not on the abort path (Claim 4b).
**Legibility-target:** for-orchestrator-synthesis

`:75` reads `set +e; run_answer; rc=$?; set -e`. In E7, the same `( set -e; false; … )` printed `continued past false inside the subshell` when its function was called under `||`, and stopped when called plainly.

**Evidence:** `scripts/lib/board-answer-file.sh:73-76`, `SC/probe4/out.txt`

---

## Claim 33: "The most severe code wins: 3 (written, a checkout behind) > 1 > 0."

**Location:** `scripts/lib/board-answer-file.sh:83`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the computation at `:84` once the loop completes; does not establish that the loop always completes (Claim 21 is the residue).
**Legibility-target:** for-orchestrator-synthesis

`:80` sets `st=3`, and `:84` (quoted in Claim 7) keeps the 3, keeps 0 only when nothing was refused or ignored and at least one line was answered, and otherwise sets 1. E1's exit-3 test (a refused line, then a 3) passed.

**Evidence:** `scripts/lib/board-answer-file.sh:77-84`, `SC/bats-answer-file.log`

---

## Claim 34: "the design and trust notes are board.sh's header, and board.sh runs answer in a subshell and maps its exit."

**Location:** `scripts/lib/board-answer.sh:2-6`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the file header; does not cover the `:199` comment, which still holds because `run_answer`'s subshell runs `answer` under `set -e`.
**Legibility-target:** for-author

The subshell-and-map block moved into this file's `run_answer` (`:173-184`: `( set -e; answer ); rc=$?` and the mapping). `board.sh:132` now only calls `run_answer`. The header also names only `board.sh answer PROJECT Q-NNN TEXT`, though `answer` now also serves `answer-file` (the `WANT_SLUG` and `DRY` inputs at `:218` and `:237`).

**Evidence:** `scripts/lib/board-answer.sh:1-9`, `:173-184`, `scripts/board.sh:129-133`

---

## Claim 35: "One run-log line, $1 after the time; none on a dry run (DRY, answer-file)."

**Location:** `scripts/lib/board-answer.sh:11`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every `log_run` caller (`nope`, `behind`, `answer`, `answer_file`); does not cover the listing's own log write (`board.sh:166-170`), which never runs with `DRY` set.
**Legibility-target:** for-orchestrator-synthesis

`:14` reads `[[ -z "${DRY:-}" ]] || return 0`. In E1 the dry run, which includes a NOT WRITTEN `nope`, left no `runs.log`.

**Evidence:** `scripts/lib/board-answer.sh:12-16`, `SC/bats-answer-file.log`

---

## Claim 36: "The registry line PROJ names (the line itself, or its last part): sets P to it and M to the number of lines that match."

**Location:** `scripts/lib/board-answer.sh:155-156`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the match rule, and that it is the loop removed from `answer`; does not cover P when M > 1 (P is the last match, which neither caller uses unless M is 1).
**Legibility-target:** for-orchestrator-synthesis

```bash
# scripts/lib/board-answer.sh:160-163
  while IFS= read -r l || [[ -n "$l" ]]; do
    l="$(trim "$l")"; [[ -z "$l" || "$l" == \#* ]] && continue
    x="${l%/}"; [[ "$l" == "$PROJ" || "${x##*/}" == "$PROJ" ]] && { P="$l"; M=$((M + 1)); }
  done < "$REG"
```
(excerpt ends :163; enclosing project_line() continues to :165 — read)

The diff's removed lines in `answer` are the same loop with `p`/`m` in place of `P`/`M`, and `:196` maps them back (`project_line; p="$P"; m="$M"`). In E3 all 51 board tests passed, including the registry-match refusals.

**Evidence:** `scripts/lib/board-answer.sh:157-165`, `:196-197`, `SC/bats-board-full.log`

---

## Claim 37: "`return 0  # the loop's status is its last test's, which a caller under set -e must not see`"

**Location:** `scripts/lib/board-answer.sh:164`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the `while` loop's status rule and the plain-call site in `answer_file` (`:60`); does not cover anything else.
**Legibility-target:** for-orchestrator-synthesis

A `while` loop's status is that of the last body command it ran. Here that command is `[[ … ]] && { … }` (`:162`), which is 1 when the last registry line does not match. `answer_file` calls `project_line` as a plain command under `set -e` (`board-answer-file.sh:60`), so without `:164` a non-matching last line would end the run.

**Evidence:** `scripts/lib/board-answer.sh:157-165`, `scripts/lib/board-answer-file.sh:60`

---

## Claim 38a: "its exit mapped: 0 written (or, on a dry run, would be), 1 not written, 3 written with the checkout behind" (for `answer` exits 0, 1 and 3, and for a failure after the ref moved)

**Location:** `scripts/lib/board-answer.sh:167-169`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the paths that reach `return`; the unmodelled-failure-before-move path is Claim 38b.
**Legibility-target:** for-orchestrator-synthesis

`:177-178` maps a failure after `$TMP/moved` to `return 0` with the "main has the answer" message, which matches the removed block in `board.sh` (`exit 0`), and `:183` returns 0, 1 or 3 unchanged. The E1 and E3 suites passed.

**Evidence:** `scripts/lib/board-answer.sh:173-184`, `SC/bats-board-full.log`

---

## Claim 38b: the same mapping's "1 not written" for an `answer` that stops (exit other than 0, 1, 3) before moving main

**Location:** `scripts/lib/board-answer.sh:167-169`
**Type:** Behavioral / Error-handling
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `:180-181`; for the single-answer caller (`board.sh:132`) the visible result is the same (exit 1), so the defect matters only to `answer_file`'s loop (Claim 21).
**Legibility-target:** for-author

`run_answer` does not return 1 here. `( nope … )` fails under the `set -e` re-enabled at `:176`, and the process exits 1 before `return 1` (E4: no `returned` line, no second loop pass). The fix is to make that branch not trip errexit, for example by ending the subshell with `|| true` before `return 1`, or by moving the `set -e` after the mapping. The fix belongs to the author; this report states only the mismatch.

**Evidence:** `scripts/lib/board-answer.sh:176-182`, `SC/probe1/out.txt`, `SC/probe2/out.txt`

---

## Claim 39: "Never under if or ||, which would switch errexit off inside answer's subshell; the caller runs it under set +e (local - gives the options back on return, so a 1 never trips its errexit)."

**Location:** `scripts/lib/board-answer.sh:169-172`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both callers' option state (`board.sh:132` and `board-answer-file.sh:75`, both plain calls under `set +e`), the bash rule, and the restore on `return`; does not establish that every branch reaches `return` (`:181` exits first, Claim 38b).
**Legibility-target:** for-orchestrator-synthesis

`:174` reads `local - rc`. In E7, both the `||` rule and the `local -` restore behaved as stated. The callers are `board.sh:132` (`set +e; run_answer; rc=$?; set -e; exit "$rc"`) and `board-answer-file.sh:75` (the same pattern).

**Evidence:** `scripts/lib/board-answer.sh:173-184`, `scripts/board.sh:132`, `scripts/lib/board-answer-file.sh:75`, `SC/probe4/out.txt`

---

## Claim 40: "answer-file's stale-file guard: the line's slug is the entry's on main."

**Location:** `scripts/lib/board-answer.sh:217`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the comparison with `open_rows`' slug from this run's `read_main`; does not cover the confirmation line, which prints `ANSWER_HEADING` (`Q-001 · slug`) instead.
**Legibility-target:** for-orchestrator-synthesis

`:204-205` reads `while IFS=$'\t' read -r x route slug; … done < <(open_rows)` and `oslug="$slug"`, and `:218` compares `"$WANT_SLUG" == "$oslug"`. E1's stale-slug test passed.

**Evidence:** `scripts/lib/board-answer.sh:203-219`, `SC/bats-answer-file.log`

---

## Claim 41a: "the first write is next" (above the `DRY` stop)

**Location:** `scripts/lib/board-answer.sh:237`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Same evidence as Claim 5a; covers writes to the repo, its checkout, its object store and the run log.
**Legibility-target:** for-orchestrator-synthesis

`:241`, `blob="$(git hash-object -w …)"`, is the first repo write after the stop. Everything before it writes only under `$TMP` (see Claim 5a).

**Evidence:** `scripts/lib/board-answer.sh:186-241`, `SC/bats-answer-file.log`

---

## Claim 41b: "every check passed" (above the `DRY` stop)

**Location:** `scripts/lib/board-answer.sh:237`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Same finding as Claim 5b.
**Legibility-target:** for-author

Every check *before the first write* has passed. Three refusals follow at `:248-254` and never run on a dry run.

**Evidence:** `scripts/lib/board-answer.sh:237-254`

---

## Claim 42: names and comments of the new `answer-file` tests 1-4 and 6 (e.g. "a typo or an answer before any header is an IGNORED LINE (exit 1); the good line is still written"; "exit 3 … outranks 1 …; bad arguments or no file refuse (exit 2)")

**Location:** `test/scripts/board.bats:808-901`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that each name states what the assertions check; does not establish coverage of the abort path, which no test exercises (Claim 21), or of a 3 followed by a 1 (test 6 orders the 1 first).
**Legibility-target:** for-orchestrator-synthesis

Each named behaviour is asserted (paraphrased — no quote available because it spans five test bodies; each assertion was read against its name):
- Test 1: both WRITTEN lines, no IGNORED, the footer, numstat `2 1`, the run log.
- Test 2: three IGNORED forms, the good line written, and the no-answer case.
- Test 3: the slug-differs message with the paste line, `still alpha`.
- Test 4: both duplicate lines refused, Q-002 written, Q-001 still open.
- Test 6: status 3 with a NOT WRITTEN line, then exit 2 cases.

The comment "Other lines the listing can print, each skipped" matches real printers (`harness-feedback.py:617` prints `feedback: … all copied`, and `board-collect.sh:127` prints `weekly: none yet`). All six passed in E1.

**Evidence:** `test/scripts/board.bats:797-901`, `SC/bats-answer-file.log`

---

## Claim 43: "answer-file --dry-run runs every check and writes nothing: no commit, no object, no run-log line"

**Location:** `test/scripts/board.bats:869`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the test's assertions; does not cover the post-write checks, which the dry run skips (Claim 5b).
**Legibility-target:** for-author

The "writes nothing" half is asserted and passed (`still alpha && still beta`, an unchanged `count-objects -v` for alpha, no `runs.log`). The object count is checked only for alpha, and beta's line is refused before any write anyway. "Runs every check" has the overstatement of Claim 5b.

**Evidence:** `test/scripts/board.bats:869-883`, `SC/bats-answer-file.log`

---

## Claim 44: "The complete copy runs, so the refusal below is the missing file's." (missing-library test, now including `lib/board-answer-file.sh` and an `answer-file` mode)

**Location:** `test/scripts/board.bats:168`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three libs × three modes; the test name ("refuses the listing and the answer") understates the new `answer-file` mode, but nothing in it is false.
**Legibility-target:** for-orchestrator-synthesis

The loop copies all four libs and asserts that the complete copy lists `Q-001`. It then removes each lib and asserts `refusing to run: $c/$gone is missing` with exit 2 for `list`, `answer` and `file`. It passed in E2.

**Evidence:** `test/scripts/board.bats:162-183`, `SC/bats-missing-lib.log`

---

## Claim 45: "sends each answered line through run_answer, the one write path, now shared with board.sh answer … WANT_SLUG (the stale-file guard, compared with the entry's slug on main in the same read as the write)"

**Location:** commit 54b7b020 message
**Type:** Behavioral / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the shared write path and the same-read guard; "each answered line" excludes duplicates and answers above any header, which are refused before `run_answer` (Claim 27).
**Legibility-target:** for-orchestrator-synthesis

`scripts/board.sh:132` and `scripts/lib/board-answer-file.sh:75` both call `run_answer`. The guard compares `oslug` from the same `read_main` the rewrite uses (`board-answer.sh:203-219`, `:233`).

**Evidence:** `scripts/board.sh:132`, `scripts/lib/board-answer-file.sh:75`, `scripts/lib/board-answer.sh:203-233`

---

## Claim 46: "DRY (stop after every check, before the first object is written)"

**Location:** commit 54b7b020 message
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Same as Claims 5a and 5b.
**Legibility-target:** for-author

"Before the first object is written" is right: `board-answer.sh:237-241`, and E1's object count is unchanged. "After every check" omits the three post-write refusals at `:248-254`.

**Evidence:** `scripts/lib/board-answer.sh:237-254`, `SC/bats-answer-file.log`

---

## Claim 47a: "Duplicates are refused by project (its registry line) and ID; any other line prints IGNORED LINE N."

**Location:** commit 54b7b020 message
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the duplicate key and which lines print IGNORED.
**Legibility-target:** for-author

The duplicate half is verified (Claim 31). "Any other line prints IGNORED" is loose: listing lines, blank lines and unanswered entries are skipped silently (`board-answer-file.sh:54-56`), and only lines that are neither print IGNORED (`:57-58`). See also Claim 15.

**Evidence:** `scripts/lib/board-answer-file.sh:51-63`, `SC/bats-answer-file.log`

---

## Claim 47b: "Exit 3 > 1 > 0."

**Location:** commit 54b7b020 message
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Same defect as Claim 21; correct whenever the loop completes (Claim 33).
**Legibility-target:** for-author

A run that has already returned a 3 exits 1 when a later answer stops with an unmodelled status before moving main (E5, `board-answer.sh:181`).

**Evidence:** `scripts/lib/board-answer.sh:176-182`, `SC/probe2/out.txt`

---

## Claim 48: "Notes: an IGNORED line, or a file with no answered line, counts as not written (exit 1), so a typo never passes as a clean run."

**Location:** commit 54b7b020 message
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the exit code and the footer counts.
**Legibility-target:** for-author

The exit is 1 (`board-answer-file.sh:84`; E1 test 2 asserts `1 written, 0 not written, 4 ignored lines; exit 1`). But IGNORED lines are counted in `ig`, not in "not written" (`nw`): the footer shows them as "ignored lines". Precise version: "makes the exit 1, as a not-written line does".

**Evidence:** `scripts/lib/board-answer-file.sh:57-58`, `:84`, `:91`, `SC/bats-answer-file.log`

---

## Claim 49: "Notes: exit order 3 > 1 > 0 written down as the spec asks."

**Location:** commit e69bb568 message
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the guide records the order and that the brief names it as the spec; does not establish that the code holds it in every case (Claim 21).
**Legibility-target:** for-orchestrator-synthesis

`guides/cross-project-board.md:122` reads `**Exit code**, the most severe that holds: \`3\` > \`1\` > \`0\`.` and the brief (`docs/working/briefs/2026-11-24-board-answer-file.md:17`) lists "the exit-code order 3 > 1 > 0" among the spec's items.

**Evidence:** `guides/cross-project-board.md:122`, `docs/working/briefs/2026-11-24-board-answer-file.md:17`

---

## Claims Requiring Attention

### Incorrect
- **Claim 38b** (`scripts/lib/board-answer.sh:167-169`, code at `:180-181`): `run_answer` never returns 1 on its "the board stopped (exit N) before moving" branch. `( nope … )` trips the `set -e` that `:176` re-enabled, so the whole process exits 1. Make that branch errexit-safe.
- **Claim 4b** (`docs/working/research-2026-11-24-board-answer-file.md:24`): "the file's loop can … read a 1" is false on that same branch.
- **Claim 21** (`guides/cross-project-board.md:124`): exit 3 "whatever else happened" fails when a later answer aborts. The run exits 1, skips the later lines, the footer and the `answer-file` run-log line, and leaves `$base` behind.
- **Claim 47b** (commit 54b7b020): "Exit 3 > 1 > 0" has the same exception.
- **Claim 10** (`docs/working/research-2026-11-24-board-answer-file.md:45`): the Verification section points to test runs in the commit log, and neither commit records any.

### Stale
- **Claim 24** (`scripts/board.sh:24-30`): the header still says "3 (answer only)" and omits the unreadable-answers-file refusal from exit 2.
- **Claim 34** (`scripts/lib/board-answer.sh:2-6`): the header says board.sh runs `answer` in a subshell and maps its exit; `run_answer` in this file does that now, and `answer` also serves `answer-file`.

### Mostly Accurate
- **Claims 5b, 19b, 41b, 43, 46**: "runs every check" / "after its last check" for `--dry-run`. The three post-write refusals (`board-answer.sh:248-254`) never run on a dry run; say "every check before the first write".
- **Claims 15, 29b** (`guides/cross-project-board.md:114`, `board-answer-file.sh:17`): "Anything else prints IGNORED". Prefix skips (`feedback`/`weekly`/`UNREADABLE`/`REGISTRY LINE`/`To answer:`) also swallow owner-typed lines.
- **Claim 16** (`guides/cross-project-board.md:115`): a duplicate's NOT WRITTEN has no paste line and never reaches `answer`.
- **Claim 27** (`board-answer-file.sh:5-7`): "only parses / every answered line goes through run_answer". Duplicates and pre-header answers are refused in this file.
- **Claim 47a** (commit 54b7b020): "any other line prints IGNORED". Skipped lines do not.
- **Claim 48** (commit 54b7b020 Notes): IGNORED lines are counted as "ignored", not "not written"; only the exit is shared.

### Unverifiable
- none

## Goal-Alignment Note
- Success criterion (restated verbatim): A markdown report saved to /tmp/claude-1000/-workspace/99be37fe-f3b3-40e0-9c02-7906117fda32/scratchpad/q377/skill-out/code-fact-check-report-r1.md, structured per the code-fact-check skill.
- Answered: yes. All 12 brief items plus the other checkable claims in the diff and both commits: 56 claims, 41 by execution.
- Out of scope: code-quality and refactor judgements (sibling critics); `install.sh` packaging (not in the diff); the research doc's `Branch: feat/board-answer-file` (the clone's branch is `work`; the brief names `feat/board-answer-file`, so it was not verdicted).
- Escalate: the `run_answer` errexit abort (Claims 38b/21) is a real behaviour defect in `answer-file`. One unmodelled failure ends the whole run with exit 1, which can hide an earlier exit 3, and skips the rest of the file, the footer and the run-log line. Route it to the fix round.
- Decisions I made: I split compound claims where the parts diverged (4, 5, 19, 29, 38, 41, 47), so one defect appears under several locations. I judged colon or blank slugs a non-issue for the "skipped" claims because `questions.sh check` refuses them (E8).
