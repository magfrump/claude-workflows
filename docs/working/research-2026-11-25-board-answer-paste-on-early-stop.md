# Research: the board's `answer` prints the text to paste when it stops early

**Brief:** `docs/working/briefs/2026-11-25-board-answer-paste-on-early-stop.md` · **Branch:** fix/board-answer-paste-on-early-stop · **Base:** 914cec89

- **Goal**: When `board.sh answer` or one line of `board.sh answer-file` stops before the write on an error nothing in `answer` modelled, the run prints the same `NOT WRITTEN to PROJECT: REASON` line and paste text a modelled refusal prints.
- **Problem framing**: A bare command failing under `set -e` ends `answer`'s subshell with status 1, the status the refusal printer `nope` also exits with, so `run_answer` cannot tell "refused and printed" from "stopped and printed nothing". Considered and discarded: "two calls (`cd`, `mkdir`) lack an error handler", which would fix the two named lines and leave every other bare command (a redirect into the temp directory, the cycle's reader failing) with the same silent stop.
- **Project state**: this branch makes every not-written exit of `answer` carry the paste text · standalone follow-up to the answers-file unit · not blocked (cite: fcc19d63, the answers-file loop's handoff that left this as a follow-up)
- **Task status**: complete (implemented, reviewed; see Review rounds and Verification)

Reproduction: `bats -f '^answer: a ' test/scripts/board.bats` at the test commit, with the scripts as on 914cec89: the four new cases fail; each prints at most the failing command's own message (`cd: …: Permission denied`, `mkdir: cannot create directory`; the `check_answer` case prints nothing) and no `NOT WRITTEN` line.

## What exists

- `scripts/board.sh` (199 lines) validates arguments, sources the libs, makes `TMP` with `mktemp -d`, then for `answer` runs `run_answer` under `set +e` and exits with its status; for `answer-file` it calls `answer_file`, which exits itself. [observed]
- `scripts/lib/board-answer.sh` (278 lines at base). `nope` prints `NOT WRITTEN to PROJ: REASON`, the paste line and a run-log line, then exits 1. `answer` is one long function of checks, each `… || nope "reason"`, with a few bare commands between them; it exits 0 (written), 3 through `behind` (written, checkout behind), or through `nope`. `run_answer` runs `( set -e; answer )` and maps the status: with the marker `$TMP/moved` present and a status other than 0 or 3 it says "main has the answer, but the board stopped after writing it" and returns 0; for a status above 1 with no marker it prints `nope "the board stopped (exit N) before moving PROJ's main"` and returns 1; otherwise it returns the status. So a status of exactly 1 passes through with whatever was, or was not, printed. [observed]
- `scripts/lib/board-answer-file.sh` (97 lines): `answer_file` parses the file (calling `project_line` per answered line, under `set -e`, outside any subshell), then for each line makes `$base/fN` with a bare `mkdir`, calls `run_answer`, and counts 0 and 3 as written and anything else as not written. [observed]
- `test/scripts/board.bats`: 58 cases at base. Refusals use `ans` and `refused` (status 1, the `NOT WRITTEN to P: WHY` line, the paste heading, main unmoved); a failing external command is made with a PATH shim (`mv`, `git`); an unmodelled stop is made by appending a `check_answer` override to a copy of the lib (the existing exit-7 case). [observed]
- `guides/cross-project-board.md` documents exit 1 for `answer` as "not written … prints `NOT WRITTEN to PROJECT: REASON` and the line to paste", and for `answer-file` says a line on which the board stops unexpectedly before moving main is not written.

## Invariants

- Exit statuses as the guide has them: 0 written, 1 not written, 3 written with the checkout behind, 2 refused before reading any repo. `board.sh:148` at base (`:150` now) exits with `run_answer`'s return; `answer_file` counts on 0, 3 and "anything else". [observed]
- `answer` runs under errexit and is never called under `if` or `||` (that would switch errexit off inside it and let a failed check fall through, H2). So a bare call to a function such as `check_answer` cannot be given `|| nope`: errexit would be off inside the function. [observed, bash semantics; the comment above `run_answer` records it]
- After main moved, nothing may say "not written": `$TMP/moved` is written right after `git update-ref`, and `run_answer` reads it. [observed]
- The existing exit-7 case asserts the text `the board stopped (exit 7) before moving alpha's main`; the catch-all for status 1 uses the same sentence.
- One write path and one printer (S3): `answer-file` goes through `run_answer`, and every not-written message comes from `nope`.
- Files under the ~400-line cap (S8): after the change `board.sh` 202, `board-answer.sh` 303, `board-answer-file.sh` 102.

## Prior art

- `run_answer`'s own branch for a status above 1 (the answers-file loop, 693117be) is the catch-all this brief widens to status 1.
- The answers-file research doc (`docs/working/research-2026-11-24-board-answer-file.md`, review round 2) names the follow-up and suggests a marker left by `nope`; the design below weighs that against an exit status.
- PATH shims for a failing external command: the `mv` shim (in place, exit 3) and the `git` shim (the compare-and-swap race) in `test/scripts/board.bats`.

## Gotchas

Failure-pattern grep: FP-118, FP-159, FP-190 (grep -inE 'errexit|set -e|board|not written|marker|subshell|trap' docs/failure-patterns.md; the grep also returned FP-013, FP-134 and FP-135 on "trap", and FP-133 and FP-162 on the substrings in "bootstrap" and "marker-dir", which do not bear on this; FP-175 was found outside the grep, by its cause tag)

- FP-118 and FP-159 (a status that kills the shell under errexit before the message that should explain it): the same family as this bug. They shaped `project_line`'s `return 0`; the loop's redirection in it was still bare.
- FP-175 (`cause:exit-code-overloaded`) is this bug's cause: status 1 meant both "refused, printed" and "a command failed".
- FP-190 (errexit is not inherited by command substitutions): why the list below reads each `x="$(…)"` separately, and why an ERR trap with errtrace was pruned (it would fire inside those substitutions).
- FP-134 and FP-135 (EXIT-trap guards that misread the status or made a failure permanent) are the prior against the EXIT-trap candidates below.
- A failing command inside an EXIT trap under `set -e` replaces the exit status: `trap 'false' EXIT; exit 0` exits 1 [observed with a probe]. `board.sh`'s `trap 'rm -rf -- "$TMP"' EXIT` therefore turns an `rm` failure into exit 1. Pre-existing, not changed here (see Left).
- A `while … done < FILE` whose redirection fails returns 1 as a compound command, so under `set -e` the function ends before its `return 0` [observed with a probe].

## The list: commands in `answer`'s path, before the write, that can stop the run

Each is a command not under `||`, `&&`, `if` or `[[ ]]`, read at 914cec89. "Catch-all" means `run_answer` now prints `NOT WRITTEN to PROJ: the board stopped (exit N) before moving PROJ's main` and the paste line for any status that is not 0, not `nope`'s and not a marked 3.

| Where (base line) | Command | How it fails | Now |
|---|---|---|---|
| `board-answer.sh:199` (the call; the redirect is `:163`) | `project_line`'s `done < "$REG"` | the registry is a file the owner cannot read (`board.sh` checked only `-f`) | `board.sh` now refuses the run before reading any repo, exit 2 (`refusing to run: the registry REG cannot be read`), in every mode: design choice 3. Test 4 |
| `:203` | `cd -- "$p"` | the registry line is a directory that cannot be entered, or went away after the `-d` check | named: `the directory P cannot be entered`. Test 4 |
| `:206` | `mkdir "$d"` | `$TMP` not writable, full or gone | named: `the board cannot make its temp directory D`. Test 2 |
| `:207` | `done < <(open_rows)` | a process substitution's failure is not the loop's status | ruled out: `route` stays empty and the next check refuses (`not an open entry`) |
| `:210`, `:253` | `check_answer "$QID" > "$TMP/r"` | the redirect fails (status 1), or `check_answer` stops in a way it does not model (any status) | catch-all. Test 1 (status 1), the existing exit-7 case (above 1). Not given `|| nope`: that would switch errexit off inside `check_answer` |
| `:210`, `:253` | `r="$(cat -- "$TMP/r")"` | `cat` fails (1) | catch-all |
| `:230` | `x="$(git config … || true)"` | cannot fail | ruled out |
| `:234` | `x="$(gitdir_link)"` | `gitdir_link` returns 0 on every path (each early exit is `echo …; return`, and the fall-through ends on a passing test) | ruled out; the catch-all would take it |
| `:241` | `printf 'WOULD WRITE …'` (dry run) | stdout closed | ruled out: with no stdout nothing can be printed; the guide already says to trust the repo's log then |
| `:244` | `blob="$(git hash-object … < "$d/new")"` | git fails (128), or the redirect (1) | catch-all (above 1 was already covered) |
| `:245` | `tree="$(… read-tree && … update-index && … write-tree)"` | git fails (128, or 1) | catch-all |
| `:247` | `printf … > "$TMP/msg"` | the redirect fails (1) | catch-all |
| `:248` | `new="$(git commit-tree …)"` | git fails (128) | catch-all (already covered) |
| `:258` | `: > "$TMP/moved"`, after the write | the marker cannot be made | handled in place: the run says `main has the answer, but the board stopped after writing it` and exits 0, as `run_answer` does for any stop after the move (the message's `echo` is `|| :`, so a stderr that cannot be written does not turn the exit into 1). Without this the widened catch-all would have said NOT WRITTEN for an answer that is on main. Test 3 |
| `board-answer-file.sh:76` | `mkdir -- "$TMP"` (the line's own directory) | as `:206`; outside `run_answer`, so it ended the whole run, the later lines unread and no footer | named, through `nope`, and the loop goes on. Test 2 |
| `board-answer-file.sh:61` | `project_line` in the parse loop | as `:199`; it ended the run before any line was tried | covered by the same refusal in `board.sh` |
| `board.sh:117` | `TMP="$(mktemp -d …)"` | `TMPDIR` missing or not writable; exit 1, mktemp's message only | changed to exit 2, `refusing to run: no temp directory could be made under DIR` (design choice 2). Test 2 |
| `board.sh:120` | `: > "$TMP/notes"` | only if the directory `mktemp -d` just made is unusable | ruled out |
| `board.sh:114` | `git_harden` | would exit 1 on a `GIT_CONFIG_COUNT` that is not a plain decimal | ruled out: it cannot fire in `board.sh`, which unsets `GIT_CONFIG_COUNT` with git's other repo-local variables (`unset $(git rev-parse --local-env-vars)`, base `:99`) before `git_harden` reads it. The first version of this row said the exit could happen, and iteration 2 put that in the guide; iteration 3's fact-check ran it (`GIT_CONFIG_COUNT=abc`: no message, the run goes on) and the sentence is gone |
| every `… \|\| nope` line | | | already through `nope` |

Every check written `[[ … $(cmd) … ]] || nope` is already a refusal path, and most fail closed when `cmd` fails (an empty substitution does not match). Two base lines do not: `:231` (`[[ ! -e "$(git rev-parse …)/reftable" ]]`) and `:233` (`[[ -z "$(git config --get-regexp … || true)" ]]`) pass when their git command fails; neither stops the run silently, and `gitdir_link`'s own `rev-parse` refuses next. Unchanged here.

## Design choice 1: how `run_answer` tells a refusal from an unexpected stop (divergent design, Path A)

Prior pruning grep: no matches found for [errexit, exit code, marker, trap, board, not written] in `docs/decisions/*.md` Pruned candidates sections.

**Candidates** (step 1; no evaluation):

1. Do nothing; the guide says an exit 1 without `NOT WRITTEN` means the command's own TEXT is the line to paste.
2. Guard the two named bare calls only (`cd … || nope`, `mkdir … || nope`).
3. Guard every bare command in `answer` with `|| nope`, function calls included.
4. `nope` leaves a marker file in `$TMP`; `run_answer` prints the generic refusal when status 1 arrives with no marker.
5. `nope` exits a status of its own; `run_answer` maps it to 1 and treats every other non-zero status, 1 included, as an unexpected stop.
6. An EXIT trap inside `answer`'s subshell with in-memory flags (said, moved) prints the refusal when the subshell ends non-zero having said nothing; it would also replace the `$TMP/moved` file.
7. An ERR trap with errtrace in the subshell calls `nope` with the failing command's text.
8. Take errexit out of `answer` and guard every command by hand.
9. `run_answer` captures the subshell's stdout and looks for `NOT WRITTEN` in it.
10. A pre-flight in `run_answer`: test that the directory can be entered and the temp directory made before calling `answer`.
11. `nope` writes a byte to a file descriptor `run_answer` opened before the subshell.
12. Rewrite the write half in Python, one `try`/`except` around it (ideal if effort were free).
13. 2 and 5 together: plain-word reasons for the two named calls, the status catch-all for the rest.
14. 2 and 4 together.
15. 2 and 6 together.

Health check: candidates 4, 5, 6, 9 and 11 are all "a signal from `nope` to its caller"; 2, 3, 8 and 10 move on a different dimension (guard at the call), 1 is procedural, 12 changes the language. No further generation needed.

**Constraints** (step 2):

- C1 hard (brief, criterion 3; repo H2): every stop of `answer` before the write prints `NOT WRITTEN` and the paste line. success: new bats cases for a status-1 stop with no refusal, a failed `cd` and a failed `mkdir` assert the line and paste text, for `answer` and for one line of `answer-file`.
- C2 hard (repo H2, the guide): no run says `NOT WRITTEN`, or exits 1, for an answer that reached main. success: a bats case in which the marker cannot be made after `update-ref` asserts exit 0, no `NOT WRITTEN`, and main moved.
- C3 hard (brief, criterion 4): nothing else in `answer` changes. success: the 58 existing cases in `test/scripts/board.bats` pass with no edit.
- C4 hard (repo H2): a check inside `answer` still stops the run when a command in it fails, so errexit stays on inside every function `answer` calls. success: the existing exit-7 case (an unmodelled `check_answer` stop) still prints `the board stopped (exit 7)`.
- C5 hard (repo H3): hermetic tests. success: `scripts/hermeticity-lint --root .` passes and the new cases use only PATH shims, file modes and a lib copy.
- C6 soft (brief, criterion 3): the reason is in plain words.
- C7 soft (repo S3): reuse `nope` and `run_answer`'s existing mapping; one printer, one message per case.
- C8 soft (repo S8): small, one revert, `board-answer.sh` stays under ~400 lines.
- C9 soft: the signal works when `$TMP` itself is what failed (the `mkdir` case is exactly that).
- C10 soft: a refusal is printed once, never twice (iteration 2 found one corner where the chosen design broke this, `nope`'s own stderr message failing; fixed, see Review rounds).

**Match and prune** (step 3): ✓ addresses, ~ partial, ✗ does not, ⚠ makes worse.

| # | C1 | C2 | C3 | C4 | C5 | C6 | C7 | C8 | C9 | C10 | Verdict |
|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 | ✗ | ✓ | ✓ | ✓ | ✓ | ✗ | ✓ | ✓ | ✓ | ✓ | pruned: fails C1 |
| 2 | ✗ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | pruned alone: the redirects and `check_answer` stay silent (C1) |
| 3 | ~ | ✓ | ⚠ | ⚠ | ✓ | ✓ | ~ | ~ | ✓ | ✓ | pruned: `check_answer … \|\| nope` switches errexit off inside it (C4), and changes the exit-7 case's text (C3) |
| 4 | ✓ | ~ | ✓ | ✓ | ✓ | ~ | ✓ | ✓ | ✗ | ✗ | survives, weak: when `$TMP` is what failed, `nope` cannot leave its marker and the refusal prints twice |
| 5 | ✓ | ~ | ✓ | ✓ | ✓ | ~ | ✓ | ✓ | ✓ | ✓ | survives |
| 6 | ✓ | ✓ | ~ | ✓ | ✓ | ~ | ✗ | ~ | ✓ | ✓ | survives: replaces the reviewed mapping with a trap (FP-134, FP-135) |
| 7 | ~ | ✓ | ⚠ | ✓ | ✓ | ✗ | ✗ | ✓ | ✓ | ✗ | pruned: with errtrace the trap fires inside command substitutions, where errexit is off, and `nope`'s text lands in a variable (C3) |
| 8 | ✓ | ✓ | ⚠ | ⚠ | ✓ | ✓ | ✗ | ✗ | ✓ | ✓ | pruned: a rewrite, and one missed guard fails open (C4) |
| 9 | ✓ | ✓ | ~ | ✓ | ✓ | ~ | ✗ | ~ | ~ | ✓ | pruned: holds back the output, and keys on printed text |
| 10 | ✗ | ✓ | ✓ | ✓ | ✓ | ✓ | ✗ | ~ | ✓ | ✓ | pruned: a second copy of two checks, and nothing for the rest (C1) |
| 11 | ✓ | ~ | ✓ | ✓ | ✓ | ~ | ~ | ~ | ~ | ✓ | pruned: 5 with more parts (an fd that every child inherits) |
| 12 | ✓ | ✓ | ⚠ | ✓ | ✓ | ✓ | ✗ | ✗ | ✓ | ✓ | pruned: a second write path (S3), far past the unit's size (S8) |
| 13 | ✓ | ~ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | survives |
| 14 | ✓ | ~ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✗ | ✗ | survives, weak (as 4) |
| 15 | ✓ | ✓ | ~ | ✓ | ✓ | ✓ | ✗ | ✗ | ✓ | ✓ | survives |

The `~` on C2 for 4, 5, 13 and 14: once status 1 with no marker reads as "stopped before the move", the bare `: > "$TMP/moved"` failing right after `update-ref` would print a false `NOT WRITTEN`. Fix sketch: that one line gets its own handler, which says what `run_answer` says for any stop after the move and exits 0. With it C2 is ✓ for 13.

**Tradeoff** (step 4), survivors 13, 5, 15, 14:

```
┌─ DECISION: how run_answer tells a printed refusal from an unexpected stop ─┐
│ 4 candidates survived step-3 pruning · scored on the step-4 axes           │
└────────────────────────────────────────────────────────────────────────────┘

  legend   ● strong / low   ◐ partial / medium   ○ weak / high   ✗ fails hard constraint

   #    approach                        effort       risk     coverage      key downside
  ───  ──────────────────────────────  ───────────  ───────  ────────────  ─────────────────────────────
   13 ★ named guards + nope's status   ● ~15 lines  ● low    ● 5/5 hard    ◐ a command that exits 86 reads as a refusal
   5    nope's status alone            ● ~8 lines   ● low    ● 5/5 hard    ◐ cd and mkdir get the generic reason only
   15   named guards + EXIT trap       ○ ~40 lines  ○ high   ◐ 4/5 hard    ○ rewrites the reviewed mapping; trap prior FP-134/135
   14   named guards + marker file     ● ~15 lines  ◐ med    ● 5/5 hard    ○ prints twice when $TMP is what failed

╭─ [13] named guards + nope's status   ★ recommended ───────────────────────╮
│ effort    ~15 lines in board-answer.sh, 5 in board-answer-file.sh          │
│ risk      low                                                              │
│ coverage  5/5 hard (C2 with the marker line's handler) · 5/5 soft          │
│ hypothesis  If chosen, the four new bats cases pass and the 58 old ones    │
│             pass unedited at the fix commit; counter-evidence = any old    │
│             case needing an edit, or a refusal printed twice.              │
│ stress-tests applied                                                       │
│   · Boring alternative → 2 alone was the boring one; it fails C1           │
│   · Invert the thesis → argued for 15 (no file markers at all); it buys    │
│     robustness for the moved marker only, which one handler line gives     │
│   · Failure-driven → found the false NOT WRITTEN when the marker cannot be │
│     made; added the handler and a test (list above, :258)                  │
│ key downside  a command in answer's path exiting exactly 86 would be read  │
│               as a refusal and stay silent: today's bug for one status     │
│               instead of status 1; none of git, awk, perl, grep, cmp or    │
│               bash uses it                                                 │
╰────────────────────────────────────────────────────────────────────────────╯

▶ recommend [13] named guards + nope's status · confidence 85% · runner-up [5], axis = plain-word reasons vs fewer lines
```

**Decision (Path A).** 13. `nope` exits `NOPE` (86); `run_answer` returns 1 for it, and prints the existing "the board stopped (exit N) before moving" refusal for every other non-zero status with no marker, 1 included. `cd` and `mkdir` get `|| nope` with a plain reason (they are external or builtin commands, so the guard switches no function's errexit off). 13 over 5 because the brief asks for a reason in plain words where the cause is known; over 14 because a marker file fails in the very case `mkdir` is about; over 15 because the existing mapping is reviewed and tested, and a subshell EXIT trap is the shape FP-134 and FP-135 record going wrong.

Pruned candidates and why. Each entry is `[candidate]: one-line reason`. [1]: leaves the gap. [2]: two calls only. [3]: switches errexit off inside `check_answer`. [4], [14]: the marker cannot be left when `$TMP` failed, so the refusal prints twice. [5]: no plain reason for the two known causes. [6], [15]: replaces the reviewed status mapping with a trap. [7]: fires inside command substitutions. [8]: rewrite, fails open on a missed guard. [9]: keys on printed text. [10]: duplicates two checks. [11]: 5 with an inherited fd. [12]: a second write path.

No row in `docs/decisions/log.md`: the decision is this unit's own and is recorded here; `docs/decisions/` is the owner's and the cycle's.

## Design choice 2: a temp directory that cannot be made at all (`board.sh`'s `mktemp -d`) (divergent design, Path A)

The stop is in `board.sh`'s setup, before `answer` is entered and shared with the listing and the page: exit 1 with only mktemp's message. For `answer` that is "exit 1 with nothing to paste", against the guide.

Candidates: (a) leave it and note it; (b) `|| die`, exit 2, for every mode, and the guide's exit-2 list names it; (c) for `answer` only, set PROJ, QID and TEXT earlier and print `NOT WRITTEN` there, exit 1; (d) on failure point `TMP` at a path that does not exist, so each answer's own `mkdir` refuses it; (e) make the temp directory lazily inside `run_answer`; (f) a top-level EXIT trap that prints the refusal in the answer modes; (g) test `-w "${TMPDIR:-/tmp}"` first, then `mktemp`; (h) fall back to another directory (`$HOME/.cache`).

Constraints: C1 and C3 to C5 above; the guide's exit classes (soft, S3: one meaning per status); S8.

| | exit 1 always has the paste text | old cases unedited | size | note |
|---|---|---|---|---|
| a | ✗ | ✓ | 0 | the gap stays for one cause |
| b | ✓ (the stop is exit 2, "refused before reading any repo") | ✓ | 1 line | the listing's exit for this cause moves from 1 to 2; 1 was never documented for it |
| c | ✓ | ✓ | ~5 lines | `answer` only; `answer-file` and the listing keep the bare stop |
| d | ✓ | ✓ | 2 lines | relies on a path being absent; the listing then fails one line later |
| e | ✓ | ~ | ~10 lines | the listing needs `TMP` too, so two makers |
| f | ✓ | ~ | ~10 lines | the trap shape pruned in choice 1 |
| g | ~ | ✓ | 2 lines | a second copy of mktemp's own check, with a window |
| h | ✓ | ✓ | ~4 lines | writes somewhere the owner did not name |

**Decision (Path A): (b).** No temp directory is a setup failure like no registry or no `perl`, which the guide already classes as exit 2 ("the run refused before reading any repo"). One line, one test, and exit 1 from `answer` then always carries the paste text. The status changes from 1 to 2 for this one cause, in every mode; the guide's exit-2 list and `board.sh`'s header say so. Pruned: [a] leaves the gap; [c] covers one of three modes; [d] depends on an absent path; [e], [f] more machinery for a rare cause; [g] duplicates mktemp's check; [h] writes outside the directory the owner chose.

## Design choice 3: a registry that cannot be read (iteration 2; Path A)

The first version refused it inside `answer` (exit 1, `NOT WRITTEN … the registry REG cannot be read`, through a `-r` test in `project_line` that reported `M` = -1). The review's API critic pointed out that this is the same class as a missing registry, an unreadable answers file and a missing temp directory, all exit 2, so one class of cause had two statuses. Options: (a) keep exit 1 and document it; (b) test `-r` after `-f` in `board.sh` and refuse the run, exit 2, in every mode, and take the `M` = -1 path out; (c) both, with (b) for the run and `M` = -1 kept for the window between test and read. (b): it is design choice 2's reasoning applied to the same kind of failure, it removes the sentinel that departed from the lib's `WHY` and `return 1` convention (rubric C4), it gives the listing a plain refusal instead of bash's own message, and it is one line where (a) was four. (c) keeps code for a window nobody will hit. As for the temp directory, the status for this cause moves from 1 to 2 in every mode; on main, exit 1 was not documented for it. The message is its own line, `refusing to run: the registry REG cannot be read`, after the unchanged `no registry at REG: write one absolute repo path per line`, whose remedy fits only a missing file (iteration 3).

## Other choices (one line each)

- The catch-all's sentence for status 1 is the existing one for statuses above 1 (`the board stopped (exit N) before moving PROJ's main`), so the exit-7 case and the guide keep one wording; any message the failing command printed (bash's or the tool's) is written to stderr before it; the `NOT WRITTEN` lines are on stdout, and the two streams reach a terminal through separate scrub pipes, so the order seen is not guaranteed. A silent stop, such as a function returning 1, prints no message.
- `cd`'s and `mkdir`'s own stderr lines are left as they are: they say why (`Permission denied`, `No such file or directory`), and the `NOT WRITTEN` reason says what in plain words.
- The unreadable registry: first handled inside `project_line` (a `-r` test reporting through `M` = -1, which `answer` turned into a refusal); replaced in iteration 2 by design choice 3 above.
- `answer-file`'s per-line `mkdir` refuses through `nope` in a subshell, as `run_answer`'s catch-all does, so the paste text and the run-log line come from the one printer.
- `NOPE` is 86: no unguarded command in `answer`'s path is known to exit it (bash 1, 2, 126 to 128+n; git plumbing 1, 128, 129; awk 0 to 3; grep, cmp 0 to 2; the coreutils used, `cat`, `mkdir`, `date`, `wc`, 1; `env` 125 to 127). Guarded, so their statuses never reach `run_answer`: perl's `die`, whose status can be an errno (under `|| nope`), and `git config`'s 1 to 6 (under `|| true`).

## Plan

Approach: widen `run_answer`'s existing catch-all to status 1 by giving `nope` a status of its own; give the two named calls and the per-line directory a plain-word refusal; handle the marker line after the move; refuse the run (exit 2) with no temp directory or a registry that cannot be read.

1. Tests (red): four cases in `test/scripts/board.bats` (below). ~75 lines.
2. `scripts/lib/board-answer.sh`: `NOPE` and `nope`'s exit; `run_answer`'s mapping; in `answer` `cd … || nope`, `mkdir … || nope`, the marker handler; `|| :` after each stderr message whose failure would change a status. +25 lines.
3. `scripts/lib/board-answer-file.sh`: the per-line `mkdir` refusal. +5 lines.
4. `scripts/board.sh`: `mktemp -d … || die`; the registry's `-r` test; `die`'s `|| :`; the header's exit lines. +3 lines.
5. `guides/cross-project-board.md`: `NOT WRITTEN` on an unexpected stop; the new named reasons; exit 2 for no temp directory or an unreadable registry; a stop after the move; the `answer-file` exit-1 line. `guides/README.md`: the index line no longer says answering is not built.
6. `docs/failure-patterns.md`: FP-191. The brief's Status line, last.

Implementation order: `1 → [2, 3, 4] → 5 → 6`. Same session as research, so no checkpoint file and no freshness check; the plan lives here, as in the earlier board units' research docs.

Estimated context cost: Research ~60k, Implementation ~30k, Review ~40k. Actual context cost (post-implementation): Research ~110k (the two workflow docs alone are ~45k), Implementation ~25k, Review: see Review rounds.

### Test specification

`test-strategy` was not run as a separate pass: the brief's criterion 2 fixes the cases (one per bare call, for `answer` and for `answer-file`), and the list above is the gap list. Manual specification:

| Test case | Expected | Level | On failure shows |
|---|---|---|---|
| 1. `check_answer` returns 1 for one ID (lib copy) | `answer`: exit 1, `NOT WRITTEN … the board stopped (exit 1) before moving alpha's main`, the paste line, printed once; a real refusal still printed once; `answer-file`: that line not written, the next written, footer `1 written, 1 not written`; run-log lines | integration | the board's whole output |
| 2. `mkdir` shim failing for `$TMP/a`, for line 2's `a`, for line 2's own directory; `TMPDIR` missing | `NOT WRITTEN … the board cannot make its temp directory`, once; the next line written; `TMPDIR` missing: exit 2 for `answer` and the listing, main unmoved | integration | output |
| 3. `git` shim puts a dangling symlink at `$TMP/moved` after `update-ref`; then the same with stderr on `/dev/full` | exit 0, `main has the answer, but the board stopped after writing it`, no `NOT WRITTEN`, main moved; with stderr unwritable still exit 0 and no `NOT WRITTEN`; a stop after the move with stdout and stderr both unwritable: exit 0; a refusal whose run-log line and stderr message both fail: printed once, exit 1; a refusal before any repo is read (no registry) with stderr unwritable: still exit 2 (these four with `DEV_CYCLE_SCRUBBED` set, so they cover the board's own exit, not the scrub pipe in front of it) | integration | output |
| 4. the repo directory mode 000; the registry mode 000 (not as root) | `NOT WRITTEN … the directory P cannot be entered`, the next project's line written; the unreadable registry: exit 2, `refusing to run: the registry REG cannot be read`, no `NOT WRITTEN`, for the listing, `answer` and `answer-file` | integration | output |

How each bare call is made to fail: `cd` by `chmod 000` on the registered directory (it still passes `-d`; skipped for root, who can enter it; `cd` is a builtin, so no PATH shim reaches it); `mkdir` by a PATH shim that fails for the paths a case pattern names.

### Failure modes considered

| Failure | Guard |
|---|---|
| A refusal prints twice (the catch-all fires after `nope`) | cases 1, 2 and 4 count `NOT WRITTEN` lines for a named refusal and an old one (`Q-099`); case 3 counts one with the run log and stderr both unwritable |
| `NOT WRITTEN` for an answer that is on main | `run_answer` tests the marker before `NOPE`; the marker line's handler; case 3 |
| An unexpected stop on one file line drops the later lines or the footer | cases 1, 2 and 4 assert the next line's `WRITTEN` and the footer |
| An old refusal's text or status changes | the 58 old cases, unedited |
| A status-3 stop before the move read as "checkout behind" | unchanged mapping: 3 counts only with the marker |

`/pre-mortem`: not triggered (no irreversible step, under 500 lines, no auth boundary; the board scripts are not in `hooks/live-verify-gate.sh`'s enforcement or host-tool patterns). `/architecture-review`: not triggered (one module, the board's write half, with its test and guide).

Risks: the `chmod 000` case skips for root; the catch-all's reason is generic for causes not named.

## Rollback

`git revert` of this branch's merge commit on main undoes it: the change is three scripts, one test file, the guide, one failure-pattern line and this doc, with no state, schema or flag. The board reaches the host through `install.sh` at a release, so a host that already installed it re-runs `install.sh` after the revert.

## Review rounds

pr-prep step 0 (the failure-pattern advisory): one `fix(...)` commit at that point (777d4e0e), no entry yet, so FP-191 was added (017f6fda): the cause is the library's `exit-code-overloaded`, the fix `rekey-the-guard`. Size gate: 153 code lines outside `docs/` (cap ~400). Fallback pre-mortem: not fired (431 changed lines in all, no auth, crypto or migration path).

- Iteration 1 of 3 (code-review, a loop pass over the whole branch at 017f6fda): one fact-check agent, then the security and API-consistency critics in parallel; the performance critic was skipped (nothing in its domain). No red. Amber, all fixed in 62260f20: the marker handler's own message could fail under errexit when stderr cannot be written, turning a written answer into NOT WRITTEN (A1, security, Medium; now `|| :`, with a `/dev/full` sub-case that fails without it); two Incorrect, one Stale and five Mostly accurate statements in this doc, the guide, a test comment and two script comments (A2 to A9). Green: the guide now says a stop after the move exits 0 with no repair line and no run-log line (C1, C2); the exit-2 list's wording (C3); "cannot make" (C5); `TMP` reset first in answer-file's mkdir branch (C6); the `NOPE` comment (C7). Not changed: `project_line`'s `M=-1` (C4; override-log row, 2026-11-25). The fix-drift lite check over 017f6fda..62260f20 found nothing. Rubric: `docs/reviews/code-review-rubric-2026-11-25-fix-board-answer-paste-on-early-stop.md`.

- Iteration 2 of 3 (code-review's full pass over the whole branch at 19abbd5e): three fact-check replicates, then the security and API-consistency critics in parallel; the performance critic skipped again. No red. Fixed in 81db3cf4: a refusal could print twice when its run-log line and its stderr message both failed, because `nope`'s own message then ended the subshell with 1 instead of 86 (A13; `|| :` there, and at the four other stderr messages of the same shape, C9, C11); an unreadable registry now refuses the run with exit 2 (C12, design choice 3); wording points in this doc, the guide, the header and comments (A15 to A20, C13 to C17); the guides index line (C18). Fixed in the commit after it: this doc's missing Verification section and three statements in the rubric itself (A10 to A12, A14). Acknowledged, not fixed here (A21, security, Medium): in the owner's run the scrub pipe in front of `board.sh`'s stderr can still turn an unwritable stderr into exit 1; it predates this branch and lives in the dev cycle's shared reader (the "Left" list; a TODO at `scripts/lib/board-answer.sh:32`; an override-log row). Deferred or declined with override-log rows: a signal between `update-ref` and the marker (C10); the unsaved iteration-1 reports (C20). The fix-drift lite check over 19abbd5e..81db3cf4 gave one Low "unverified claim" (this doc's line counts), checked with `wc -l` and right.

- Iteration 3 of 3 (a re-review of the fix range 19abbd5e..4e0f7707): one fact-check agent, which also gave verdicts on seven endorsement claims the full pass's critics had routed, then the security and API-consistency critics on the range. No red, and no finding against the range's code changes: the `|| :` tokens absorb only a stderr write's own failure, and the registry refusal leaves no path to a write. What it did find, fixed in the next commit: the guide's new `GIT_CONFIG_COUNT` sentence described an exit that cannot happen (A22; `board.sh` unsets the variable first; the sentence is gone, and the pattern is logged in `docs/reviews/hallucination-patterns.md`); this section's health-check pointer led nowhere (A23); six more wording points in this doc and the guide's run-log sentence (A24 to A29); the unreadable-registry refusal now has its own message, since "write one absolute repo path per line" fits only a missing file (C21); `die`'s own message is `|| :` too, so a refusal keeps its exit 2 when stderr cannot be written (C22, with a sub-case that fails without it). Recorded, not changeable: commit 81db3cf4's message calls the guides index fix "C19", which is the rubric's C18 (an `Accepted-immutable` row in the override log); one of the security critic's endorsement claims was refuted (A30: after the move `answer` can also end on a failed command, which `run_answer` reports as written). The loop ends here at its cap of three iterations with nothing open; the fixes of this last round were checked by the suite, by removing each new token in a scratch copy, and by the fix-drift lite check, not by a fourth agent pass.

## Verification

- `bats test/scripts/board.bats` at the last fix commit: 62 of 62 (58 old cases, none edited: `git diff --numstat 914cec89 -- test/scripts/board.bats` shows no deleted line; 4 new). The four new cases fail on the scripts as at 914cec89; the sub-cases added in review each fail without their one-token fix (checked in a scratch copy).
- `scripts/hermeticity-lint --root .`: exit 0. `shellcheck -x -e SC1091 -s bash -S warning` (the health check's own call) on the three scripts and the suite: clean. `bats test/guide-index-sync.bats`: passes.
- `scripts/confine-tests.sh --probe` exited 3; its first line: "confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run." So the touched suite ran unconfined, beside the hermeticity lint.
- `scripts/health-check.sh` at 4e0f7707: exit 0, "All checks passed." (3,668 output lines kept in the session's scratch directory, not in the repo). Re-run at 2a6a8c7b, the last commit that changes code: exit 0, "All checks passed."
- Line counts: `board.sh` 202, `board-answer.sh` 303, `board-answer-file.sh` 102. Size: 220 code lines outside `docs/` against 914cec89 (entry cap ~400).

## Left (not changed here)

- An `rm` failure in `board.sh`'s EXIT trap turns any exit into 1 (see Gotchas); it comes after everything is printed.
- After the marker handler, or any stop after the move, a checkout with main out is left behind main with no repair line printed and no `answer` line in the run log, and the exit is 0, not 3; the existing "stopped after writing it" class has the same limit. The guide now says so in three places (the exit-3 bullet, the paragraph after "When it prints instead", the run-log sentence).
- `git update-ref` exiting non-zero after it had in fact moved the ref would be reported as "main is unchanged" (the security critic's untested candidate; unchanged by this branch).
- In the owner's run an unwritable stderr can still turn an exit of 0, 2 or 3 into 1, a written answer's included, when the run printed two or more lines to stderr: `board.sh` re-runs itself with stderr piped through a scrub filter (`scrub_reexec`, `scripts/lib/dev-cycle-read.sh:145-146`), and under `pipefail` that filter's own failure (it exits 1 when it cannot flush two or more lines) becomes the exit status. Found by the security critic in iteration 2 with executed probes; it predates this branch, and the fix is in the dev cycle's shared reader, so it is a unit of its own (override-log row, 2026-11-25; named in this branch's handoff). The `|| :` tokens here keep the board's own status right, which that fix needs, and the guide already says to trust the `WRITTEN` line or the repo's log over the exit code when the board's output cannot be written.
- A signal (Ctrl-C) between `git update-ref` and the marker write would report a written answer as not written (the security critic, by reading; not run, since it needs a timed signal; unchanged by this branch; override-log row).
- `answer_file`'s footer and its "answered more than once" `printf` are bare under errexit, so an unwritable stdout there ends the run with 1; with no stdout nothing can be printed in any case.
- A registry that turns unreadable between `board.sh`'s test and a later read ends the listing, or answer-file's parse loop, on bash's own message (exit 1, nothing written); inside an answer it gets the catch-all's `NOT WRITTEN`.

## Files read

Last verified: 2026-11-25
scripts/board.sh
scripts/lib/board-answer.sh
scripts/lib/board-answer-file.sh
scripts/lib/board-collect.sh
scripts/lib/dev-cycle-read.sh
test/scripts/board.bats
guides/cross-project-board.md
docs/working/research-2026-11-24-board-answer-file.md
docs/working/research-2026-11-23-board-split.md
docs/constraints.md
docs/failure-patterns.md
docs/decisions/log.md
hooks/live-verify-gate.sh
workflows/research-plan-implement.md
workflows/divergent-design.md
