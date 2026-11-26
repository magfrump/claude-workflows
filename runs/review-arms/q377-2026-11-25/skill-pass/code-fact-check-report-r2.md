# Code Fact-Check Report

Commit: e69bb568

**Repository:** /tmp/claude-1000/-workspace/99be37fe-f3b3-40e0-9c02-7906117fda32/scratchpad/q377/target-skill (branch `work` at e69bb568, base `main` ad2dcd30)
**Scope:** `git diff main...HEAD` (scripts/board.sh, scripts/lib/board-answer-file.sh, scripts/lib/board-answer.sh, test/scripts/board.bats, guides/cross-project-board.md, docs/working/research-2026-11-24-board-answer-file.md) plus the two commit messages `git log main..HEAD` (54b7b020, e69bb568)
**Checked:** 2026-11-25 (execution timestamps below are UTC, 2026-11-26T07:33Z to 07:36Z)
**Total claims checked:** 55
**Summary:** 36 verified, 8 mostly accurate, 2 stale, 8 incorrect, 1 unverifiable

Hallucination-pattern log (`docs/reviews/hallucination-patterns.md`, 5 entries, all of the "specific measured value quoted from an artifact set that does not contain it" class) was read first. The line counts in the research record (Claim 3) were checked against that pattern and match. No claim below matches a logged pattern.

## Execution log (provenance for every `executed` verdict)

All captured output sits under `/tmp/claude-1000/-workspace/99be37fe-f3b3-40e0-9c02-7906117fda32/scratchpad/q377/skill-scratch/fact-check-r2/` (called `$FC` below).

- **E1**: `timeout 600 bats -f answer-file test/scripts/board.bats`. cwd: the clone. Exit 0 (6/6 ok). Ran 2026-11-26T07:33:03Z. Output: `$FC/bats-answer-file.log`.
- **E2**: `timeout 30 bash probe.sh <clone>`, which sources `scripts/lib/board-answer.sh`, stubs `answer` to `exit N` (with or without `$TMP/moved`), and calls `set +e; run_answer; rc=$?; set -e` in a loop under `set -euo pipefail`. cwd: `$FC/p1`. First run (codes 0 1 3 5 3m 5m): exit 1 at 07:33:20Z, output in `$FC/p1/out.txt`. Second run, one code per process (5, 3m, 5m): output in `$FC/p1/out2.txt`.
- **E3**: `timeout 600 bats --show-output-of-passing-tests test/scripts/probe.bats`. cwd: `$FC/bats`. That directory holds a copy of board.bats's own `setup`/`mkrepo`/`offmain`/`onmain`/`af` helpers, and `scripts` is a symlink to the clone's `scripts`. Probes: P1 (a git shim makes `hash-object` exit 128 in alpha), P1c (an in-place 3 on alpha, then the same failure on beta), P2 (`DRY=1 WANT_SLUG=bogus` inherited into a single answer), P3 (`run-the-paste[2]`), P4 (a relative path, and a directory as FILE), P5 (a dry run in place). Exit 0. Ran 07:34:33Z. Output: `$FC/bats/probe.log`.
- **E4**: `timeout 10 bash p.sh`. It checks that a subshell's own `set -e` holds when the subshell is called plainly and is switched off when it is called under `||`. cwd: `$FC/p3`. Exit 0. Ran between 07:34:33Z and 07:36:13Z (not stamped separately). Output: `$FC/p3/out.txt`.
- **E5**: `timeout 600 bats -f 'library missing|usage|refuses the run' test/scripts/board.bats`. cwd: the clone. Exit 0 (3/3 ok). Ran 07:36:13Z. Output: `$FC/bats-refusals.log`.

No probe process was left running: `ps` after E5 showed no bats or probe processes.

---

## Claim 1: "**Branch:** feat/board-answer-file"

**Location:** `docs/working/research-2026-11-24-board-answer-file.md:3`
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers whether this clone holds a branch by that name. Does not establish what the branch was called in the authoring repo.
**Legibility-target:** for-orchestrator-synthesis

`git branch -a` in the clone lists only `main` and `* work`. The review clone may have renamed the branch, so this cannot be settled here. The claimed base, `ad2dcd30`, does match `git rev-parse main`.

**Evidence:** `docs/working/research-2026-11-24-board-answer-file.md:3`

---

## Claim 2: "FP-118 and FP-159 (errexit surprises around status and read) are the relevant family"

**Location:** `docs/working/research-2026-11-24-board-answer-file.md:6`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that both IDs exist and are errexit patterns about a status and a read. Does not establish that the design fully avoids them (see Claim 41b).
**Legibility-target:** for-orchestrator-synthesis

`docs/failure-patterns.md:260`: "`**FP-118** ... symptom:exit-5-dead-code-pipeline-status-kills-shell-under-errexit`"; `docs/failure-patterns.md:301`: "`**FP-159** ... symptom:read-at-eof-under-errexit-kills-script-before-abort-message`".

**Evidence:** `docs/failure-patterns.md:260`, `docs/failure-patterns.md:301`

---

## Claim 3: "`scripts/board.sh` (161 lines at base)", "`scripts/lib/board-answer.sh` (239)", "`scripts/lib/board-collect.sh` (198)"

**Location:** `docs/working/research-2026-11-24-board-answer-file.md:10-12`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three line counts at `main` (ad2dcd30). Does not establish the per-file descriptions on those lines beyond the function names they cite.
**Legibility-target:** for-orchestrator-synthesis

Command: `git show main:scripts/board.sh | wc -l` → `161`; `git show main:scripts/lib/board-answer.sh | wc -l` → `239`; `git show main:scripts/lib/board-collect.sh | wc -l` → `198`. cwd: the clone. Exit 0. Run at the start of the session, before E1. The output was read inline and was not captured to a file; it can be reproduced with that one command. `read_main`, `open_rows` and `trim` exist at `scripts/lib/board-collect.sh:40`, `:62` and `:176`.

**Evidence:** `scripts/lib/board-collect.sh:40`, `scripts/lib/board-collect.sh:62`, `scripts/lib/board-collect.sh:176`

---

## Claim 4: "`board-answer.sh` would reach ~370 of ~400 lines"

**Location:** `docs/working/research-2026-11-24-board-answer-file.md:20`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the arithmetic: the branch's board-answer.sh plus the new lib. Does not establish S8's cap itself.
**Legibility-target:** for-orchestrator-synthesis

`wc -l` gives 275 for `scripts/lib/board-answer.sh` and 94 for `scripts/lib/board-answer-file.sh`, and 275 + 94 = 369.

**Evidence:** `scripts/lib/board-answer.sh:1-275`, `scripts/lib/board-answer-file.sh:1-94`

---

## Claim 5: "It runs after the route checks, so an absent or watch entry keeps its own, clearer refusal."

**Location:** `docs/working/research-2026-11-24-board-answer-file.md:22`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the order of the watch, answered-state, absent and route refusals relative to the slug guard inside `answer`. Does not establish the earlier refusals (text, identity, registry), which also come before it.
**Legibility-target:** for-orchestrator-synthesis

```bash
# scripts/lib/board-answer.sh:206-219
  case "$route" in deferred|trigger) nope "$QID is a watch in watching.md, not an owner question" ;; esac
  ...
  [[ -n "$route" ]] || nope "$QID is not an open entry of $f (questions-archive.md holds it)"
  [[ "$route" == you:* ]] || nope "$QID's route is $route, not an owner (you:) route"
  # answer-file's stale-file guard: the line's slug is the entry's on main.
  [[ -z "${WANT_SLUG:-}" || "$WANT_SLUG" == "$oslug" ]] \
    || nope "slug differs: ..."
```
(excerpt ends :219; enclosing answer() continues to :275 — read)

**Evidence:** `scripts/lib/board-answer.sh:204-219`

---

## Claim 6: "`local -` restores the caller's options, so the file's loop can call it under `set +e` and read a 1."

**Location:** `docs/working/research-2026-11-24-board-answer-file.md:24`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers run_answer's `return "$rc"` paths, which hold when answer itself exits 0, 1 or 3. Does not hold for run_answer's "stopped before moving" path, where the caller never reads a 1 (Claim 41b).
**Legibility-target:** for-author

E2 shows `answer exit 1 -> run_answer rc=1; errexit now: off`, so `local -` does give back `set +e`. For an `answer` exit above 1 with no `$TMP/moved`, the loop never reads a 1: the process exits 1 inside run_answer (E2: no line printed after the `NOT WRITTEN … the board stopped (exit 3)` block, and the probe exits 1). The precise version: "the loop reads 0, 1 or 3 when answer exits with one of them. On any other exit before main moved, the whole run ends with exit 1."

**Evidence:** `scripts/lib/board-answer.sh:173-184`, `$FC/p1/out.txt`, `$FC/p1/out2.txt`

---

## Claim 7: "`--dry-run`: a `DRY` input that stops `answer` after its last check and before `git hash-object -w`, so a dry run reports the real verdicts and writes no object ... `log_run` writes nothing on a dry run."

**Location:** `docs/working/research-2026-11-24-board-answer-file.md:27`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the stop before `hash-object`, no object, no commit, no run log, and an untouched checkout in place. "Its last check" is imprecise: it is the last check that can run before a write.
**Legibility-target:** for-author

The stop sits right before the first write:
```bash
# scripts/lib/board-answer.sh:237-241
  if [[ -n "${DRY:-}" ]]; then  # every check passed; the first write is next
    printf 'WOULD WRITE to %s: ...' ...; exit 0
  fi
  # Plumbing only: no checkout, status or filter; a temporary index outside the repo.
  blob="$(git hash-object -w --no-filters --stdin < "$d/new")"
```
(excerpt ends :241; enclosing answer() continues to :275 — read)

`answer` refuses at four later points:
- `:248-249` "the new commit changes more than $f"
- `:250-252` "the cycle's reader does not read the new commit as this answer"
- `:253-254`, the compare-and-swap
- `:265-267`, the in-place re-checks at write time

A dry run never reaches them, so it can print `WOULD WRITE` for a line that the real run refuses. `log_run` returns 0 without writing when `DRY` is set (`scripts/lib/board-answer.sh:14`: `[[ -z "${DRY:-}" ]] || return 0`). E1 test 5 asserts no new commit, the same `count-objects -v` and no runs.log. E3 P5 shows W's file, index and object count unchanged on a dry run in place.

**Evidence:** `scripts/lib/board-answer.sh:11-16`, `scripts/lib/board-answer.sh:237-275`, `$FC/bats-answer-file.log`, `$FC/bats/probe.log`

---

## Claim 8: "`DRY` and `WANT_SLUG` are set by `board.sh` before use, never inherited from the environment, so a single answer is never a dry run."

**Location:** `docs/working/research-2026-11-24-board-answer-file.md:28`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the environment and the `scrub_reexec` re-exec for both modes. Does not establish anything about other globals the libs read (TMP, REG, IDENT).
**Legibility-target:** for-orchestrator-synthesis

`scripts/board.sh:73` reads `DRY="" WANT_SLUG="" AFILE=""`. It runs after `scrub_reexec` (`:69`), which re-execs `bash "$self" "$@"` with the environment intact (`scripts/lib/dev-cycle-read.sh:142-147`). Nothing reads either variable between process start and `:73`. E3 P2 ran `DRY=1 WANT_SLUG=bogus` with `answer alpha Q-001 '[1]'`, and the result was `status=0` with a new commit `docs(questions): answer Q-001 from the board`.

**Evidence:** `scripts/board.sh:69-78`, `scripts/lib/dev-cycle-read.sh:142-147`, `$FC/bats/probe.log`

---

## Claim 9: "A duplicate prints `NOT WRITTEN … answered more than once` without a paste line"

**Location:** `docs/working/research-2026-11-24-board-answer-file.md:30`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the duplicate branch of answer_file. Does not establish anything about the other NOT WRITTEN sources (those go through `nope` and do print a paste line).
**Legibility-target:** for-orchestrator-synthesis

```bash
# scripts/lib/board-answer-file.sh:69-72
    if [[ "$lines" == *" and "* ]]; then
      printf 'NOT WRITTEN to %s: %s is answered more than once in this file (lines %s), so none of them is written\n' "$PROJ" "$QID" "$lines"
      nw=$((nw + 1)); continue
    fi
```
(excerpt ends :72; enclosing answer_file() continues to :94 — read)

**Evidence:** `scripts/lib/board-answer-file.sh:47-94`

---

## Claim 10: "An `IGNORED LINE`, or a file with no answered line, makes the exit 1"

**Location:** `docs/working/research-2026-11-24-board-answer-file.md:31`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers runs where every line returns from run_answer and none was written behind. Does not establish what happens when a 3 also holds, which outranks this as designed.
**Legibility-target:** for-orchestrator-synthesis

`scripts/lib/board-answer-file.sh:84` reads `[[ $st -eq 3 ]] || [[ $nw -eq 0 && $ig -eq 0 && ${#lns[@]} -gt 0 ]] || st=1`. E1 test 2 asserts `1 written, 0 not written, 4 ignored lines; exit 1`, and for a file with no answered line, `holds no answered line` with `exit 1`.

**Evidence:** `scripts/lib/board-answer-file.sh:83-94`, `$FC/bats-answer-file.log`

---

## Claim 11a: "a slug with a blank, single blanks, or a missing colon after a slug followed by text is IGNORED, never a silent skip"

**Location:** `docs/working/research-2026-11-24-board-answer-file.md:32`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the missing-colon case where the text has no blank between it and the slug. Single blanks between columns and a blank between slug and text are IGNORED as claimed.
**Legibility-target:** for-author

When the last column holds no colon, entry_line returns 1 (skipped) for any token with no blank in it:
```bash
# scripts/lib/board-answer-file.sh:40-42
  if [[ "$rest" != *:* ]]; then
    [[ "$rest" =~ ^[^[:space:]]+$ ]] && return 1 || return 2
  fi
```
(excerpt ends :42; enclosing entry_line() continues to :45 — read)

So `run-the-paste[2]` (a missing colon, with text after the slug) is skipped silently. In E3 P3, a file holding `pick-a-name: [1]` and `run-the-paste[2]` printed only the Q-001 WRITTEN block and `1 written, 0 not written, 0 ignored lines; exit 0`. The Q-002 answer was dropped with no IGNORED line and with exit 0.

**Evidence:** `scripts/lib/board-answer-file.sh:33-45`, `scripts/lib/board-answer-file.sh:55-56`, `$FC/bats/probe.log`

---

## Claim 11b: "A slug holding `:` would mis-split, and then the stale guard refuses it (fail closed)."

**Location:** `docs/working/research-2026-11-24-board-answer-file.md:32`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the hypothetical mis-split. It is also unreachable from a real listing. Does not establish anything about slugs in a hand-written file.
**Legibility-target:** for-orchestrator-synthesis

`E_SLUG="${rest%%:*}"` (`scripts/lib/board-answer-file.sh:43`) would cut at the first colon, and `answer` then compares `WANT_SLUG` with main's slug (`scripts/lib/board-answer.sh:218`), which refuses. That slug cannot occur, though. `questions.sh check`, which `read_main` runs before any listing or answer, rejects any heading that does not match `^\#\#\#\ Q-[0-9]{3}\ ·\ [a-z0-9-]+$` (`scripts/questions.sh:396`). So slugs never hold `:` or a blank.

**Evidence:** `scripts/lib/board-answer-file.sh:43`, `scripts/lib/board-answer.sh:218-219`, `scripts/questions.sh:396-397`, `scripts/lib/board-collect.sh:53-55`

---

## Claim 12: "The answers file is read by its real path, resolved before `cd /`; an unreadable path is exit 2."

**Location:** `docs/working/research-2026-11-24-board-answer-file.md:33`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a missing path, a directory, and a relative path. A mode-000 file was not run (static only: `-r` fails, which leads to `die`).
**Legibility-target:** for-orchestrator-synthesis

`scripts/board.sh:75` reads `AFILE="$(realpath -e -- "$2" 2>/dev/null)" && [[ -f "$AFILE" && -r "$AFILE" ]] || die "refusing to run: $2 is not a readable file"`. It runs before `cd /` at `:84`, and `die` exits 2 (`:52`). The results:
- E3 P4: a relative `rel.txt` ran (`status=0`, `WOULD WRITE`), and a directory gave `status=2 board: refusing to run: … is not a readable file`.
- E1 test 6: a missing file gives exit 2.

**Evidence:** `scripts/board.sh:52`, `scripts/board.sh:74-84`, `$FC/bats/probe.log`, `$FC/bats-answer-file.log`

---

## Claim 13: "See the commit log on this branch for the test runs (touched suite, hermeticity lint, health check, confinement probe)."

**Location:** `docs/working/research-2026-11-24-board-answer-file.md:45`
**Type:** Reference
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the full bodies of both branch commits. Does not establish whether those runs took place.
**Legibility-target:** for-author

`git log main..HEAD --format=%B` shows two bodies, made up only of the subject, a summary paragraph (54b7b020), `Confidence:`, `Notes:` and trailers. Neither names a test run, the hermeticity lint, the health check or `confine-tests.sh --probe` (paraphrased — no quote available because the claim is about the absence of text across two commit bodies; the bodies are quoted in full under Claims 46-49). The brief requires these runs (`docs/working/briefs/2026-11-24-board-answer-file.md:20`). The pointer leads nowhere.

**Evidence:** commit 54b7b020, commit e69bb568, `docs/working/briefs/2026-11-24-board-answer-file.md:20`

---

## Claim 14: "together with ... `lib/board-answer-file.sh` (reading an answers file) it needs beside it; with any of them missing it refuses to run (exit 2)"

**Location:** `guides/cross-project-board.md:5`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the missing-file refusal for the new lib in all three modes. Does not establish install.sh's payload (not read).
**Legibility-target:** for-orchestrator-synthesis

`scripts/board.sh:53-55` loops over `"$QS" "$LIB" "$HF" "$COLLECT" "$ANSWER" "$AFILE_LIB"` and calls `die` on the first one missing. E5 test "a board library missing beside the script…" passed: it removes `lib/board-answer-file.sh` and asserts exit 2 and `refusing to run: … is missing` for list, answer and answer-file, with main unchanged.

**Evidence:** `scripts/board.sh:51-55`, `test/scripts/board.bats:162-182`, `$FC/bats-refusals.log`

---

## Claim 15: "`2`: ... arguments other than the `answer` and `answer-file` forms below (or an answers file that is not a readable file)"

**Location:** `guides/cross-project-board.md:62`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the argument forms and the file refusal. Does not re-test the other exit-2 causes on this bullet, which the branch did not change.
**Legibility-target:** for-orchestrator-synthesis

`scripts/board.sh:56-58` accepts only `$# -eq 0`, `answer` with 4 arguments, and `answer-file` with 2 arguments or with 3 where `$3 == --dry-run`. The ID check now fires only for `$# -eq 4`. E1 test 6 checks the usage message and exit 2 for `answer-file` alone, for `--wet` and for `--dry-run x`. E5's usage test covers the `answer` forms. Claim 12 covers the unreadable file.

**Evidence:** `scripts/board.sh:56-58`, `test/scripts/board.bats:885-901`, `$FC/bats-answer-file.log`, `$FC/bats-refusals.log`

---

## Claim 16: "`3` (`answer` and `answer-file` only): the answer is on main, but the checkout that has `main` out could not be brought level with it; the repair is printed"

**Location:** `guides/cross-project-board.md:63`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that exit 3 means written-behind, with the repair printed. Does not establish that answer-file always exits 3 when this holds (Claim 25).
**Legibility-target:** for-orchestrator-synthesis

`behind()` prints the repair and calls `exit 3` (`scripts/lib/board-answer.sh:124-133`). answer_file maps that 3 to `st=3` (`scripts/lib/board-answer-file.sh:79`). E1 test 6 shows `WRITTEN to …alpha on main, but its checkout … is behind` and `exit 3`.

**Evidence:** `scripts/lib/board-answer.sh:124-133`, `scripts/lib/board-answer-file.sh:77-81`, `$FC/bats-answer-file.log`

---

## Claim 17: "A `== PATH` header sets the project ... matched against the registry as `answer`'s `PROJECT` is"; "An entry line is `Q-NNN`, two or more blanks, the route, two or more blanks, the slug, then `: TEXT`."

**Location:** `guides/cross-project-board.md:111-112`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers header matching and the column split for the listing's own routes. Does not establish anything about routes that are absent from the listing.
**Legibility-target:** for-orchestrator-synthesis

The header regex is `^==\ +(.+)$`, and its value goes into `PROJ`, which run_answer and `answer`'s `project_line` resolve (`scripts/lib/board-answer-file.sh:53`, `:67`; `scripts/lib/board-answer.sh:196`). The entry pattern is `^(Q-[0123456789]+)\ \ +([^ ].*)$`, after which entry_line drops everything up to the next double blank (`scripts/lib/board-answer-file.sh:35-39`). E1 tests 1 and 4 write through both `== alpha` and `== <path>`, and the routes are padded with `%-16s` (`scripts/board.sh:121`).

**Evidence:** `scripts/lib/board-answer-file.sh:33-63`, `scripts/board.sh:120-121`, `$FC/bats-answer-file.log`

---

## Claim 18: "Skipped, with nothing printed: blank lines, an entry with no `: TEXT`, and every other line the board prints (the `main` line, `feedback`, `weekly`, `nothing open for you`, `UNREADABLE …`, `REGISTRY LINE …` and the footer)."

**Location:** `guides/cross-project-board.md:113`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every stdout line the listing prints: render_text, board-collect's WHY texts, harness-feedback.py's `feedback…` lines, and the footer. Does not establish anything about stderr lines, which `>` does not save.
**Legibility-target:** for-orchestrator-synthesis

The listing's stdout lines, and the `board_line` pattern that skips each one:

| Listing line | Printed at | Skipped by |
|---|---|---|
| `main %s · %d open watch%s` | `scripts/board.sh:119` (the day is `--date=short`, `board-collect.sh:162`) | `board-answer-file.sh:23` |
| `unreadable`, `feedback` and `weekly` values (`board.sh:117`): `UNREADABLE…`, `no questions doc on main: …` (`board-collect.sh:47`), `feedback …` (`board-collect.sh:94-107`, `harness-feedback.py:584-621`), `weekly …` (`board-collect.sh:117-129`) | | `board-answer-file.sh:24-25` |
| `nothing open for you` | `board.sh:122` | `board-answer-file.sh:22` |
| `REGISTRY LINE` | `board.sh:148` | `board-answer-file.sh:25` |
| `board: the registry … lists no project` | `board.sh:164` | `board-answer-file.sh:27` |
| `feedback not compared: …` | `board.sh:165` | `board-answer-file.sh:24` |
| the counts footer | `board.sh:171-172` | `board-answer-file.sh:26` |
| `To answer:` | `board.sh:173` | `board-answer-file.sh:27` |

E1 test 1 feeds a real listing plus five extra listing lines, and asserts no `IGNORED`.

**Evidence:** `scripts/lib/board-answer-file.sh:20-28`, `scripts/board.sh:110-127`, `scripts/board.sh:162-173`, `scripts/lib/board-collect.sh:40-130`, `$FC/bats-answer-file.log`

---

## Claim 19: "Anything else prints `IGNORED LINE N: …`, so a typo (a missing colon, single blanks between the columns, an answer above any header) is never dropped silently."

**Location:** `guides/cross-project-board.md:114`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a missing colon where the text has no blank between it and the slug. Single blanks, an answer above any header, and a missing colon followed by a blank are IGNORED as stated.
**Legibility-target:** for-author

This is the same mechanism as Claim 11a (`scripts/lib/board-answer-file.sh:40-42`: a colon-free last column with no blank returns 1, which is skipped). E3 P3: `   Q-002  you: terminal     run-the-paste[2]` was dropped with no IGNORED line, and the run printed `1 written, 0 not written, 0 ignored lines; exit 0`. An owner who trusts "never dropped silently", or the exit 0, would believe Q-002 was answered.

**Evidence:** `scripts/lib/board-answer-file.sh:40-42`, `scripts/lib/board-answer-file.sh:56`, `$FC/bats/probe.log`

---

## Claim 20: "Each answer goes through `answer` itself, with every check above, and prints its `WRITTEN` or `NOT WRITTEN` lines (a `NOT WRITTEN` with the line to paste)."

**Location:** `guides/cross-project-board.md:115`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers non-duplicate answered lines. Does not hold for duplicates.
**Legibility-target:** for-author

A non-duplicate line goes through `run_answer` and then `answer`, and `nope` prints the paste line (`scripts/lib/board-answer.sh:23-27`). Duplicate lines never reach `answer`. They print a NOT WRITTEN line with no paste line (`scripts/lib/board-answer-file.sh:69-72`, quoted under Claim 9). On a dry run, success prints `WOULD WRITE`, not `WRITTEN`. The precise version would say that a duplicate's NOT WRITTEN has no paste line.

**Evidence:** `scripts/lib/board-answer-file.sh:65-82`, `scripts/lib/board-answer.sh:23-27`

---

## Claim 21: "**Stale file:** the slug on the line must be the entry's slug on main, or the line is refused (`NOT WRITTEN … slug differs`)."

**Location:** `guides/cross-project-board.md:116`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a line whose ID is open with a different slug. Does not establish anything about a line whose ID is gone or answered, which gets its own earlier refusal (Claim 5).
**Legibility-target:** for-orchestrator-synthesis

`oslug` is the slug from the same `open_rows` read (`scripts/lib/board-answer.sh:204-205`), compared at `:218-219`. E1 test 3 asserts `NOT WRITTEN to alpha: slug differs: the line says old-name, Q-001 on main is pick-a-name`, then the paste line, with main unmoved.

**Evidence:** `scripts/lib/board-answer.sh:203-219`, `$FC/bats-answer-file.log`

---

## Claim 22: "**Twice:** the same project (by its registry line) and ID answered on two lines refuses both; the other lines still run."

**Location:** `guides/cross-project-board.md:117`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers name-vs-path duplicates, where one registry line matches. Does not establish anything about ambiguous names (M≠1), which are keyed by header text and then refused by `answer`'s registry check.
**Legibility-target:** for-orchestrator-synthesis

E1 test 4 shows `(lines 2 and 4), so none of them is written` for both spellings, Q-002 WRITTEN, `1 written, 2 not written`, and Q-001 still `open` on main.

**Evidence:** `scripts/lib/board-answer-file.sh:59-63`, `scripts/lib/board-answer-file.sh:68-72`, `$FC/bats-answer-file.log`

---

## Claim 23: "`--dry-run` runs every check and prints `WOULD WRITE to …` for each line that would be written: no commit, no git object and no run-log line."

**Location:** `guides/cross-project-board.md:118`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers no commit, no object, no run log, the checkout untouched in place, and every check before the write. It does not run the post-condition, compare-and-swap and write-time checks.
**Legibility-target:** for-author

See Claim 7. "No commit, no git object and no run-log line" holds (E1 test 5; E3 P5). "Runs every check" leaves out the four refusal points after `:241` in `scripts/lib/board-answer.sh`. The precise version: "runs every check that comes before the first write".

**Evidence:** `scripts/lib/board-answer.sh:237-267`, `$FC/bats-answer-file.log`, `$FC/bats/probe.log`

---

## Claim 24: "A footer counts the lines: `W written, N not written, I ignored lines; exit X` (`--dry-run, nothing written: …` on a dry run). The run log gets one `answer-file` line beside each answer's own."

**Location:** `guides/cross-project-board.md:120`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every run in which each line returns from run_answer. Does not hold for the run-ending path in Claim 41b, which prints no footer and no `answer-file` log line.
**Legibility-target:** for-orchestrator-synthesis

`scripts/lib/board-answer-file.sh:86-92` prints the two footer forms and calls `log_run "answer-file written=$w …"` only when the run is not a dry run. E1 test 1's runs.log ends with `answer Q-001 written … answer Q-002 written … answer-file written=2 not=0 ignored=0 exit=0`.

**Evidence:** `scripts/lib/board-answer-file.sh:83-94`, `$FC/bats-answer-file.log`

---

## Claim 25: "**Exit code**, the most severe that holds: `3` > `1` > `0`." / "`3`: at least one answer is on main while its checkout could not be brought level ..., whatever else happened."

**Location:** `guides/cross-project-board.md:122-124`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers runs that contain a line where answer stopped (exit above 1, not 3) before main moved. Runs without such a line follow the order (Claim 36a).
**Legibility-target:** for-author

In E3 P1c, line 2 wrote alpha with its checkout behind (`WRITTEN to …alpha on main, but its checkout … is behind`). Line 4 (beta) then hit `the board stopped (exit 128) before moving beta's main`. The run ended `status=1`. It printed no footer and never attempted line 6 (alpha Q-002). "Whatever else happened" is false here: the most severe condition holds, and the exit is 1. The cause is Claim 41b.

**Evidence:** `scripts/lib/board-answer.sh:173-184`, `scripts/lib/board-answer-file.sh:75-84`, `$FC/bats/probe.log`

---

## Claim 26: "`1`: otherwise, at least one line was not written or ignored, or the file holds no answered line." / "`0`: every answered line was written (on a dry run: would be)." / "`2`: the run refused before reading any repo, as for the listing."

**Location:** `guides/cross-project-board.md:125-127`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three bullets as stated. Does not establish the 3 ordering (Claim 25).
**Legibility-target:** for-orchestrator-synthesis

`scripts/lib/board-answer-file.sh:84` (quoted in Claim 10). E1 tests 2, 3 and 5 exit 1; tests 1 and 5 (the clean dry run) exit 0; test 6 exits 2 on its refusals.

**Evidence:** `scripts/lib/board-answer-file.sh:84`, `$FC/bats-answer-file.log`

---

## Claim 27: "board.sh answer-file FILE [--dry-run] (a saved listing's answered lines, lib/board-answer-file.sh; exit 3 > 1 > 0 as answer's)"

**Location:** `scripts/board.sh:18-19`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the accepted form, the dispatch to the lib and the code set. The ordering caveat is Claim 25.
**Legibility-target:** for-orchestrator-synthesis

The argument check is at `scripts/board.sh:56-58` (Claim 15), and `:135` dispatches with `if [[ -n "$AFILE" ]]; then answer_file; fi  # it exits`. answer_file ends with `exit "$st"` (`scripts/lib/board-answer-file.sh:93`). E1 covers exits 0, 1, 3 and 2.

**Evidence:** `scripts/board.sh:16-20`, `scripts/board.sh:56-58`, `scripts/board.sh:135`, `$FC/bats-answer-file.log`

---

## Claim 28: "3 (answer only) written to main, but the checkout with main checked out is behind it, and the repair is printed"

**Location:** `scripts/board.sh:27-28`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the header's exit paragraph. Does not establish anything about its other exit descriptions, which are unchanged and still hold for the listing and for `answer`.
**Legibility-target:** for-author

answer-file also exits 3 (`scripts/lib/board-answer-file.sh:79`, `:93`), and the usage lines of the same header (`scripts/board.sh:18-19`) say so. The guide was updated to "`answer` and `answer-file` only" (`guides/cross-project-board.md:63`). This paragraph should be updated to match.

**Evidence:** `scripts/board.sh:24-30`, `scripts/lib/board-answer-file.sh:77-93`

---

## Claim 29: "DRY and WANT_SLUG are set here, never inherited, so a single answer is never a dry run."

**Location:** `scripts/board.sh:70-71`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** The same evidence as Claim 8, for the comment at the assignment itself.
**Legibility-target:** for-orchestrator-synthesis

`scripts/board.sh:73`: `DRY="" WANT_SLUG="" AFILE=""`, which runs after the re-exec at `:69` and before any read. E3 P2 wrote the answer even with `DRY=1 WANT_SLUG=bogus` inherited.

**Evidence:** `scripts/board.sh:69-78`, `$FC/bats/probe.log`

---

## Claim 30a: "every answered line goes through lib/board-answer.sh's run_answer ... so the board keeps one write path (S3)"

**Location:** `scripts/lib/board-answer-file.sh:5-7`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that answer-file writes to repos only through run_answer and answer. Does not cover the duplicate refusals (Claim 30b).
**Legibility-target:** for-orchestrator-synthesis

answer_file's only repo-affecting call is `set +e; run_answer; rc=$?; set -e` (`scripts/lib/board-answer-file.sh:75`). Its other writes are `mkdir -- "$TMP"` under the board's temp dir (`:73`) and `log_run` (`:90`).

**Evidence:** `scripts/lib/board-answer-file.sh:47-94`

---

## Claim 30b: "This file only parses: every answered line goes through ... run_answer, with all of answer's checks"

**Location:** `scripts/lib/board-answer-file.sh:5-7`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers what the file does besides parsing.
**Legibility-target:** for-author

The file also does four things itself:
- It refuses duplicates without calling run_answer (`scripts/lib/board-answer-file.sh:69-72`), so those answered lines skip answer's checks.
- It counts the results and computes the exit (`:77-84`).
- It prints the footer (`:86-92`).
- It appends the `answer-file` run-log line (`:90`).

The precise version: "This file parses, refuses duplicates and sums the results. Every other answered line goes through run_answer."

**Evidence:** `scripts/lib/board-answer-file.sh:65-94`

---

## Claim 31: "Sourced, never run, by board.sh ... after lib/board-answer.sh (run_answer, project_line, log_run) and lib/board-collect.sh (trim). board.sh sets AFILE (the file's real path) and DRY (non-empty for --dry-run)."

**Location:** `scripts/lib/board-answer-file.sh:9-12`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the order of the `source` calls and the two inputs. Does not list the file's other implicit inputs (TMP, REG, IDENT).
**Legibility-target:** for-orchestrator-synthesis

`scripts/board.sh:64-68` sources `"$COLLECT"`, `"$ANSWER"`, then `"$AFILE_LIB"`. Line `:75` sets AFILE from `realpath -e`, and `:77` sets `[[ $# -eq 2 ]] || DRY=1`. The file has no executable bit (`new file mode 100644`).

**Evidence:** `scripts/board.sh:62-78`

---

## Claim 32a: "Skipped: blank lines, an entry line with no `: TEXT`, and every other line the listing prints."

**Location:** `scripts/lib/board-answer-file.sh:16-17`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every stdout listing line, as enumerated under Claim 18. Does not establish anything about lines that only resemble listing lines (a prefix match also skips a hand-written `feedback…` or `UNREADABLE…` line, which is harmless).
**Legibility-target:** for-orchestrator-synthesis

See Claim 18 (`scripts/lib/board-answer-file.sh:20-28` against `scripts/board.sh:110-173` and `scripts/lib/board-collect.sh`). E1 test 1 passed.

**Evidence:** `scripts/lib/board-answer-file.sh:20-28`, `$FC/bats-answer-file.log`

---

## Claim 32b: "Anything else prints `IGNORED LINE N: ...`."

**Location:** `scripts/lib/board-answer-file.sh:17`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers an entry line whose text abuts the slug with no colon. Other non-listing lines are IGNORED.
**Legibility-target:** for-author

This is the same defect as Claims 11a and 19. `run-the-paste[2]` returns 1 from entry_line (`scripts/lib/board-answer-file.sh:41`), and `[[ $rc -ne 1 ]] || continue` (`:56`) skips it. That gives E3 P3's exit 0 with nothing printed. One fix is to return 1 only when the last column equals a slug-shaped token with no trailing text. That is beyond this report's remit; the comment and the code disagree.

**Evidence:** `scripts/lib/board-answer-file.sh:40-42`, `scripts/lib/board-answer-file.sh:55-58`, `$FC/bats/probe.log`

---

## Claim 33: "sets E_ID, E_SLUG and E_TEXT and returns 0 for an answer; returns 1 for an entry with no `: TEXT` (skipped); returns 2 for a line that is neither."

**Location:** `scripts/lib/board-answer-file.sh:30-32`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all three return paths. Slugs holding `:` or blanks cannot come from a checked questions doc (Claim 11b).
**Legibility-target:** for-author

Return 0 sets all three variables, and E_TEXT has leading blanks and tabs dropped (`:43`). Return 2 covers single blanks (`:35`), no second double blank (`:38`), a blank in a colon-free column (`:41`) and a slug with a blank (`:44`). Return 1 is broader than "an entry with no `: TEXT`": it is any blank-free, colon-free last column, so `slug[2]` counts too (E3 P3). A text that holds tabs passes the parser and is refused by `answer`'s control-character check (`scripts/lib/board-answer.sh:191-194`). A line with `slug:` and no text gives E_TEXT "", which answer refuses as "the answer is empty" (`:189`).

**Evidence:** `scripts/lib/board-answer-file.sh:33-45`, `scripts/lib/board-answer.sh:188-194`, `$FC/bats/probe.log`

---

## Claim 34: "The same project (by its registry line, when exactly one matches) and ID."

**Location:** `scripts/lib/board-answer-file.sh:59`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the key built at `:60-62`. Does not cover registry lines that differ only by a trailing slash, which `project_line` treats as different PROJ spellings in the same way `answer` does.
**Legibility-target:** for-orchestrator-synthesis

```bash
# scripts/lib/board-answer-file.sh:60-62
    PROJ="$proj"; project_line
    k="$([[ $M -eq 1 ]] && printf '%s' "$P" || printf '?%s' "$proj") $E_ID"
    seen["$k"]="${seen["$k"]:+${seen["$k"]} and }$n"
```
(excerpt ends :62; enclosing answer_file() continues to :94 — read)

E1 test 4 (`== alpha` and `== <path>/alpha`) is refused as one key.

**Evidence:** `scripts/lib/board-answer-file.sh:47-94`, `scripts/lib/board-answer.sh:157-165`, `$FC/bats-answer-file.log`

---

## Claim 35: "Not under if or ||, which would switch errexit off inside answer."

**Location:** `scripts/lib/board-answer-file.sh:74`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers bash's errexit-suppression rule for a subshell under `||`. Does not establish anything about run_answer's own errexit handling (Claim 41b).
**Legibility-target:** for-orchestrator-synthesis

E4: a plain call of `f() { ( set -e; false; echo "continued past false" ); }` gives `rc=1` and does not continue. Under `||` it prints `continued past false`.

**Evidence:** `scripts/lib/board-answer-file.sh:74-75`, `$FC/p3/out.txt`

---

## Claim 36a: "The most severe code wins: 3 (written, a checkout behind) > 1 > 0." (runs where every line returns)

**Location:** `scripts/lib/board-answer-file.sh:83`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers runs where run_answer returns for every line. Does not hold for the run-ending path (Claim 36b).
**Legibility-target:** for-orchestrator-synthesis

`:79` sets `st=3` and never lowers it, and `:84` sets `st=1` only when `st` is not 3. E1 test 6 gives `1 written, 1 not written, 0 ignored lines; exit 3`.

**Evidence:** `scripts/lib/board-answer-file.sh:77-84`, `$FC/bats-answer-file.log`

---

## Claim 36b: "The most severe code wins: 3 ... > 1 > 0." (a run with an answer that stopped before moving main)

**Location:** `scripts/lib/board-answer-file.sh:83`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers runs with an answer exit above 1 (not a 3 after the move) and no `$TMP/moved`.
**Legibility-target:** for-author

The process exits 1 inside run_answer, so neither `:84` nor the footer runs (Claim 41b). E3 P1c shows an earlier 3 replaced by exit 1. E3 P1 shows a later line (Q-002) never attempted, no footer, and runs.log holding only `answer Q-001 printed`, with no `answer-file` line.

**Evidence:** `scripts/lib/board-answer-file.sh:75-94`, `scripts/lib/board-answer.sh:176-182`, `$FC/bats/probe.log`

---

## Claim 37: "the design and trust notes are board.sh's header, and board.sh runs answer in a subshell and maps its exit."

**Location:** `scripts/lib/board-answer.sh:4-6`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers who runs the subshell and maps the exit. Does not establish anything about the design pointer.
**Legibility-target:** for-author

This branch moved the subshell and the exit mapping into this file's `run_answer` (`scripts/lib/board-answer.sh:173-184`). board.sh now only calls it (`scripts/board.sh:132`: `set +e; run_answer; rc=$?; set -e; exit "$rc"`), and so does answer_file.

**Evidence:** `scripts/lib/board-answer.sh:1-9`, `scripts/lib/board-answer.sh:173-184`, `scripts/board.sh:129-133`

---

## Claim 38: "One run-log line, $1 after the time; none on a dry run (DRY, answer-file)."

**Location:** `scripts/lib/board-answer.sh:11`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every `log_run` caller (nope, behind, answer's success, answer_file). Does not cover board.sh's listing log, which writes directly and is never a dry run.
**Legibility-target:** for-orchestrator-synthesis

`scripts/lib/board-answer.sh:14`: `[[ -z "${DRY:-}" ]] || return 0`. E1 test 5 includes a nope-refused line on a dry run and asserts `[ ! -e "$HOME/.local/state/claude-board/runs.log" ]`.

**Evidence:** `scripts/lib/board-answer.sh:11-16`, `$FC/bats-answer-file.log`

---

## Claim 39: "The registry line PROJ names (the line itself, or its last part): sets P to it and M to the number of lines that match."

**Location:** `scripts/lib/board-answer.sh:155-156`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that project_line matches exactly as the base loop in `answer` did (P holds the last match when M>1, as `p` did). Does not establish anything about registry semantics outside this function.
**Legibility-target:** for-orchestrator-synthesis

The loop body is byte-identical to the removed one, with `P`/`M` in place of `p`/`m`:
```bash
# scripts/lib/board-answer.sh:160-163
  while IFS= read -r l || [[ -n "$l" ]]; do
    l="$(trim "$l")"; [[ -z "$l" || "$l" == \#* ]] && continue
    x="${l%/}"; [[ "$l" == "$PROJ" || "${x##*/}" == "$PROJ" ]] && { P="$l"; M=$((M + 1)); }
  done < "$REG"
```
(excerpt ends :163; enclosing project_line() continues to :165 — read)

`answer` consumes it as `project_line; p="$P"; m="$M"` (`:196`). The base version is in the diff's removed lines at old `answer`.

**Evidence:** `scripts/lib/board-answer.sh:157-165`, `scripts/lib/board-answer.sh:196-198`

---

## Claim 40: "return 0  # the loop's status is its last test's, which a caller under set -e must not see"

**Location:** `scripts/lib/board-answer.sh:164`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the need for the `return 0`: with a non-matching last registry line, the loop's status is the failed `[[ … ]] && {…}` list, and answer_file's caller (`:60`, under set -e) would otherwise exit. Not executed.
**Legibility-target:** for-orchestrator-synthesis

The while loop's status is the status of the last command run in its body: `[[ "$l" == "$PROJ" || … ]] && { … }` at `scripts/lib/board-answer.sh:162` (paraphrased — no quote available because this is bash's documented compound-command status rule, not code in the repo). Without the `return 0`, that 1 would become the function's status, and a plain call under `set -e` (`scripts/lib/board-answer-file.sh:60`) would exit.

**Evidence:** `scripts/lib/board-answer.sh:157-165`, `scripts/lib/board-answer-file.sh:60`

---

## Claim 41a: "One answer ... in a subshell, its exit mapped: 0 written (or, on a dry run, would be), 1 not written, 3 written with the checkout behind ... the caller runs it under set +e (local - gives the options back on return, so a 1 never trips its errexit)."

**Location:** `scripts/lib/board-answer.sh:167-172`
**Type:** Behavioral / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers answer exiting 0, 1 or 3 (with moved), plus the moved-then-stopped path (returns 0). Does not cover the not-moved, exit-above-1 path (Claim 41b).
**Legibility-target:** for-orchestrator-synthesis

E2 results, each with `errexit now: off` afterwards:
- `answer exit 0 -> run_answer rc=0`
- `answer exit 1 -> run_answer rc=1`
- `answer exit 3m -> run_answer rc=3`
- `answer exit 5m -> rc=0`, with `board: alpha's main has the answer, but the board stopped after writing it (exit 5)`

Both callers really are under `set +e` at the call (`scripts/board.sh:132`, `scripts/lib/board-answer-file.sh:75`).

**Evidence:** `scripts/lib/board-answer.sh:173-184`, `$FC/p1/out.txt`, `$FC/p1/out2.txt`

---

## Claim 41b: "1 not written ... Never under if or ||, ...; the caller runs it under set +e (local - gives the options back on return, so a 1 never trips its errexit)." (the "board stopped before moving" path)

**Location:** `scripts/lib/board-answer.sh:167-172`
**Type:** Behavioral / Error-handling
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers answer exiting with any status above 1 except a 3 after the move (errexit inside answer on a failing git command, for example) and no `$TMP/moved`. Other paths are Claim 41a.
**Legibility-target:** for-author

```bash
# scripts/lib/board-answer.sh:174-183
  local - rc
  LINE="$QID: $TEXT (owner, board $(date +%Y-%m-%d))"; export LINE
  set +e; ( set -e; answer ); rc=$?; set -e
  ...
  if [[ $rc -gt 1 && ! ( $rc -eq 3 && -e "$TMP/moved" ) ]]; then
    ( nope "the board stopped (exit $rc) before moving $PROJ's main" ); return 1
  fi
```
(excerpt ends :183; enclosing run_answer() continues to :184 — read)

At `:176`, run_answer turns errexit back on inside itself. `( nope … )` always exits 1, which trips that errexit before `return 1` runs. The whole board process then exits 1, and the caller never "reads a 1".

E2, `answer exit 3` and `answer exit 5` with no moved: the probe printed the NOT WRITTEN block and then exited 1, with no `run_answer rc=` line and no `loop finished`.

E3 P1, end to end: a git shim made `hash-object` exit 128. The board printed `NOT WRITTEN to alpha: the board stopped (exit 128) before moving alpha's main` and then exited 1. It did not attempt Q-002, printed no footer, and wrote no `answer-file` log line. In P1c, an earlier exit 3 became exit 1.

For the single `answer` the exit code (1) matches the old behaviour. For answer-file it breaks "the other lines still run", the footer, the 3 > 1 > 0 order and the run-log line.

**Evidence:** `scripts/lib/board-answer.sh:173-184`, `scripts/lib/board-answer-file.sh:75`, `$FC/p1/out.txt`, `$FC/p1/out2.txt`, `$FC/bats/probe.log`

---

## Claim 42: "answer-file's stale-file guard: the line's slug is the entry's on main."

**Location:** `scripts/lib/board-answer.sh:217`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that `oslug` is open_rows' slug for QID from this answer's own read_main of MAIN_SHA, and that the guard is off when WANT_SLUG is empty (the single answer). Does not establish anything about the ANSWER_HEADING slug printed on success, which is a different source and equals it in the tested fixtures.
**Legibility-target:** for-orchestrator-synthesis

`scripts/lib/board-answer.sh:204-205` reads the rows and sets `oslug="$slug"` before `:207` overwrites `slug` with `ANSWER_HEADING`. The guard at `:218-219` compares against `oslug`. E1 test 3 passed.

**Evidence:** `scripts/lib/board-answer.sh:203-219`, `$FC/bats-answer-file.log`

---

## Claim 43a: "the first write is next" (above the `DRY` stop)

**Location:** `scripts/lib/board-answer.sh:237`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the claim that nothing before `:241` writes to the repo, its objects, the checkout or the run log. Before the stop, only files under `$TMP` are created.
**Legibility-target:** for-orchestrator-synthesis

Everything before `:241` reads git (`rev-parse`, `cat-file`, `ls-tree`, `worktree list`, `config --get`, `ls-files`) or writes under `$TMP` (`$d`, `$TMP/r`, `$TMP/wts`) (paraphrased — no quote available because the claim covers every command across `scripts/lib/board-answer.sh:186-236` and the read_main and wt_scan helpers). E1 test 5 shows `count-objects -v` unchanged. E3 P5 (in place) shows W's file hash, index hash and object count unchanged.

**Evidence:** `scripts/lib/board-answer.sh:186-241`, `scripts/lib/board-collect.sh:40-59`, `$FC/bats-answer-file.log`, `$FC/bats/probe.log`

---

## Claim 43b: "every check passed" (above the `DRY` stop)

**Location:** `scripts/lib/board-answer.sh:237`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers which checks remain after the stop.
**Legibility-target:** for-author

The post-conditions on NEW (`:248-252`), the compare-and-swap (`:253-254`) and the in-place write-time checks (`:262-267`) all come after this line. The precise version: "every check that can run before a write has passed". This is the same gap as Claims 7 and 23.

**Evidence:** `scripts/lib/board-answer.sh:237-267`

---

## Claim 44: test name "a board library missing beside the script refuses the listing and the answer (exit 2), and writes nothing"

**Location:** `test/scripts/board.bats:162`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the name against the assertions.
**Legibility-target:** for-author

The body now also asserts the answer-file refusal for each missing lib (`test/scripts/board.bats:171-178`, `file) board "$c/board.sh" answer-file …`), but the name still lists only "the listing and the answer". All of its assertions hold (E5).

**Evidence:** `test/scripts/board.bats:162-182`, `$FC/bats-refusals.log`

---

## Claim 45: the six `answer-file` test names (saved listing written across projects, every other line skipped; IGNORED LINE exit 1; stale slug refused with the paste line; twice refuses both; `--dry-run` writes nothing; exit 3 outranks 1, bad arguments exit 2)

**Location:** `test/scripts/board.bats:808-901`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each name against its assertions, which all pass. Test 5's "runs every check" carries the residue in Claim 43b, and no test covers the run-ending path (Claim 41b) or the abutting-text typo (Claim 32b).
**Legibility-target:** for-orchestrator-synthesis

Each name matches what its test asserts:
- Test 1 asserts no IGNORED, both WRITTEN blocks, `numstat 2 1` and the run-log order (`:808-827`).
- Test 3 asserts the paste line and `still alpha` (`:845-853`).
- Test 4 asserts Q-001 still `open` (`:855-867`).
- Test 5 asserts no commit, the same objects and no runs.log (`:869-883`).
- Test 6 asserts exit 3 with a NOT WRITTEN line first, then the exit-2 refusals (`:885-901`).

All six pass in E1.

**Evidence:** `test/scripts/board.bats:808-901`, `$FC/bats-answer-file.log`

---

## Claim 46: commit 54b7b020: "WANT_SLUG (the stale-file guard, compared with the entry's slug on main in the same read as the write) and DRY (stop after every check, before the first object is written). Duplicates are refused by project (its registry line) and ID"

**Location:** commit 54b7b020 message, body paragraph 1
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the same read, the stop before the first object, and the duplicate key. "After every check" carries Claim 43b's residue.
**Legibility-target:** for-orchestrator-synthesis

Claims 42, 43a and 34 cover these parts. The guard reads `oslug` from the same `read_main "$d"` and `open_rows` pass (`scripts/lib/board-answer.sh:203-205`) that builds `$d/new` and the commit.

**Evidence:** `scripts/lib/board-answer.sh:203-241`, `scripts/lib/board-answer-file.sh:59-63`, `$FC/bats-answer-file.log`

---

## Claim 47: commit 54b7b020: "any other line prints IGNORED LINE N. Exit 3 > 1 > 0."

**Location:** commit 54b7b020 message, body paragraph 1
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Both parts fail on the cases in Claims 32b and 36b. They hold otherwise.
**Legibility-target:** for-author

"Any other line": `run-the-paste[2]` is skipped silently with exit 0 (E3 P3). "3 > 1 > 0": a stopped-before-moving line ends the run with 1 after an earlier 3 (E3 P1c). Both parts earn the same verdict, so the claim is not split.

**Evidence:** `scripts/lib/board-answer-file.sh:40-42`, `scripts/lib/board-answer.sh:180-182`, `$FC/bats/probe.log`

---

## Claim 48: commit 54b7b020 Notes: "an IGNORED line, or a file with no answered line, counts as not written (exit 1), so a typo never passes as a clean run."

**Location:** commit 54b7b020 message, Notes line
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the exit-1 mapping for IGNORED and empty files. "So a typo never passes as a clean run" holds only for typos that produce an IGNORED line, and Claim 32b shows one that does not.
**Legibility-target:** for-orchestrator-synthesis

`scripts/lib/board-answer-file.sh:84` (quoted in Claim 10), and E1 test 2. The footer counts IGNORED lines in their own field (`I ignored lines`), not under "not written". The exit is what the note means by "counts as".

**Evidence:** `scripts/lib/board-answer-file.sh:84-91`, `$FC/bats-answer-file.log`

---

## Claim 49: commit e69bb568 Notes: "exit order 3 > 1 > 0 written down as the spec asks."

**Location:** commit e69bb568 message, Notes line
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the spec asks for it and that the guide writes it down. Whether the code always follows the order is a separate question (Claim 25).
**Legibility-target:** for-orchestrator-synthesis

The spec (`docs/working/design-2026-11-23-board-html-and-answers-file.md:28`) says: "When several conditions hold, the most severe code wins (3 > 1 > 0); write that order down in the guide." The guide (`guides/cross-project-board.md:122`) says: "**Exit code**, the most severe that holds: `3` > `1` > `0`."

**Evidence:** `docs/working/design-2026-11-23-board-html-and-answers-file.md:28`, `guides/cross-project-board.md:122`

---

## Claims Requiring Attention

### Incorrect
- **Claim 41b** (`scripts/lib/board-answer.sh:167-183`): on the "board stopped before moving" path, `( nope … )` runs after run_answer's own `set -e` and ends the whole board with exit 1. In answer-file, the remaining lines are never attempted, no footer prints, no `answer-file` log line is written, and an earlier 3 becomes 1 (E3 P1/P1c). This is the root of Claims 25, 36b and 47 (second half).
- **Claim 36b** (`scripts/lib/board-answer-file.sh:83`): "most severe wins" fails on that path.
- **Claim 25** (`guides/cross-project-board.md:122-124`): "3 … whatever else happened" fails on that path.
- **Claim 32b** (`scripts/lib/board-answer-file.sh:17`): a line whose text abuts the slug with no colon (`run-the-paste[2]`) is skipped silently, not IGNORED, and the run can exit 0.
- **Claim 19** (`guides/cross-project-board.md:114`): "a missing colon … is never dropped silently". Same case.
- **Claim 11a** (`docs/working/research-2026-11-24-board-answer-file.md:32`): "never a silent skip". Same case.
- **Claim 47** (commit 54b7b020): "any other line prints IGNORED LINE N. Exit 3 > 1 > 0." Both cases above.
- **Claim 13** (`docs/working/research-2026-11-24-board-answer-file.md:45`): the Verification line points to test runs in the commit log, and neither commit body records any.

### Stale
- **Claim 28** (`scripts/board.sh:27-28`): the header still says exit 3 is "(answer only)". answer-file also exits 3.
- **Claim 37** (`scripts/lib/board-answer.sh:4-6`): "board.sh runs answer in a subshell and maps its exit". run_answer in this file does that now.

### Mostly Accurate
- **Claim 6** (`docs/working/research-2026-11-24-board-answer-file.md:24`): the loop "can read a 1" only when answer exits 0, 1 or 3 (see 41b).
- **Claim 7** (`docs/working/research-2026-11-24-board-answer-file.md:27`): "after its last check" means the last check before the first write. Four later refusals do not run on a dry run.
- **Claim 20** (`guides/cross-project-board.md:115`): duplicates do not go through `answer`, and their NOT WRITTEN has no paste line.
- **Claim 23** (`guides/cross-project-board.md:118`): "runs every check" should read "every check before the first write".
- **Claim 30b** (`scripts/lib/board-answer-file.sh:5-7`): "only parses". It also refuses duplicates itself, counts, sets the exit and logs.
- **Claim 33** (`scripts/lib/board-answer-file.sh:30-32`): return 1 also covers a colon-free column with text abutting the slug.
- **Claim 43b** (`scripts/lib/board-answer.sh:237`): "every check passed" should read "every pre-write check passed".
- **Claim 44** (`test/scripts/board.bats:162`): the test name omits the answer-file mode it now asserts.

### Unverifiable
- **Claim 1** (`docs/working/research-2026-11-24-board-answer-file.md:3`): branch `feat/board-answer-file` is absent from the review clone (only `main` and `work`). The authoring repo's branch list would settle it.

No Incorrect verdict is a fabricated symbol, API or flag, so nothing here qualifies for `docs/reviews/hallucination-patterns.md`. The repo was not written to, per the shared context.

## Goal-Alignment Note
- Success criterion (restated verbatim): A markdown report saved to /tmp/claude-1000/-workspace/99be37fe-f3b3-40e0-9c02-7906117fda32/scratchpad/q377/skill-out/code-fact-check-report-r2.md, structured per the code-fact-check skill.
- Answered: yes. All 12 brief items checked (55 atomic claims), with runtime claims executed.
- Out of scope: code-quality and fix design (only noted where a claim needed it); install.sh's payload; a mode-000 answers file (root-independent behaviour checked statically only).
- Escalate: Claim 41b (the run_answer `( nope … )` under its own `set -e` ends answer-file runs early: lines skipped, exit 3 lost, no footer) to the security/correctness critics as a defect. Claim 32b (silent skip of `slug[text]`) as an H2 fail-loud gap.
- Decisions I made: I split compound comments where verdicts diverged (11, 30, 32, 36, 41, 43). I counted the same defect once per file that asserts it (header, guide, research, commit), since each is a separate place a reader acts on. I rated Claim 48 Verified on its exit mapping, with the typo residue in its Scope.
