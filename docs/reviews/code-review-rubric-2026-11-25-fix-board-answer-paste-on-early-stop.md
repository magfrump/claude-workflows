Commit: 19abbd5e

# Code Review Rubric

**Scope:** fix/board-answer-paste-on-early-stop, 914cec89..19abbd5e (3 scripts, 1 test file, the guide, 1 failure-pattern line, 1 research doc, this rubric and 1 override-log row; 168 code lines outside `docs/`) | **Reviewed:** 2026-11-25 | **Status: 🟡 CONDITIONAL PASS** — 1 amber item(s) awaiting resolution or justification (A21, acknowledged with a qualifying note); the re-review of the iteration-2 fixes has not run yet

**Iteration 1 of 3** (`--loop-pass`, full-branch scope at 017f6fda, since the branch had no earlier rubric). Delivery mode: one shared block (the diff and the three changed scripts, about 25k tokens) that every agent read by path. Stage 1: one code-fact-check agent (k=1, opus), 36 claims: 25 Verified, 7 Mostly accurate, 1 Stale, 2 Incorrect, 1 Unverifiable; it ran the whole suite at 017f6fda (62 of 62) and the four new cases against the scripts as at 914cec89 (all four fail). No behavioural red, so no short-circuit. Stage 2, in parallel (opus): security-reviewer (1 Medium, 1 Low, 3 Informational, one of them out of scope) and api-consistency-reviewer (2 Minor, 5 Informational). Stage 2.5 not run on a loop pass. Fixes: 62260f20; `scripts/lite-review.py --range 017f6fda..62260f20 --mode fix-drift` reported no findings. Rows A1 to A9 and C1 to C8.

**Iteration 2 of 3** (the full pass: no `--loop-pass`, full-branch scope at 19abbd5e). Delivery mode: the diff as one shared file (about 20k tokens), the three scripts read from the worktree. Stage 1: three code-fact-check replicates (k=3, opus, identical briefs), 55, 46 and 49 claims, merged most-severe-wins: 1 Incorrect (a doc pointer, raised by two replicates), no Stale, 11 Mostly accurate clusters, 1 Unverifiable; the replicates agreed on about 40 of about 50 clusters. Each ran the suite at 19abbd5e (62 of 62), the four new cases against the base scripts (4 of 4 fail) and the marker case without A1's `|| :` (fails). No behavioural red; the fact-check gate was taken as Continue (no user present). Stage 2, in parallel (opus): security-reviewer (1 Medium, 2 Low, 2 Informational) and api-consistency-reviewer (4 Minor, 6 Informational). Fixes: 81db3cf4; the fix-drift lite check over 19abbd5e..81db3cf4 gave one Low `unverified claim` (the research doc's line counts), checked with `wc -l` and right (201, 302, 102). Rows A10 to A21 and C9 to C20. The critics' routed endorsement claims go to the re-review of the fix range (Stage 2.5 there, since the fixes changed some of the claimed code).

The agents returned their reports as messages (the build loop's rule), so this rubric is the saved record; `docs/working/research-2026-11-25-board-answer-paste-on-early-stop.md`, "Review rounds", has the same in prose.

---

## 🔴 Must Fix

Issues that must be resolved before merge. Draft cannot pass review with any red items
unresolved.

| # | Finding | Domain | Severity | Source | Location | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|---|---|
| — | none | — | — | — | — | — | — | — |

---

## 🟡 Must Address

Issues that must be fixed or acknowledged by the author with justification for why they
stand. Each must carry a resolution or a **qualifying author note**. A qualifying note
does not just explain the finding — it records where the deferred work will be found
again, so a yellow finding cannot get lost in the codebase: either (a) a **discoverable
TODO** — a `TODO` comment in code at the finding's site, or a tracked follow-up entry
(issue, `docs/working/questions.md` entry, or similar) the note links to — or (b) a
**concrete revisit trigger** — a named, observable condition under which the finding must
be reopened (e.g. "if this handler starts accepting user uploads", "if p99 > 200ms"). A
note with neither ("known, acceptable for now") is not qualifying; the row stays open for
next-action derivation.

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | The marker handler's own `echo … >&2` runs under errexit: with the marker unwritable and stderr unwritable together it fails, the subshell exits 1, and `run_answer` prints NOT WRITTEN for an answer that is on main (`scripts/lib/board-answer.sh:272` at 017f6fda) | Security / correctness | Medium | security-reviewer (iteration 1, finding 1); fact-check escalation | for-author | — | ✅ Fixed in 62260f20 | `\|\| :` after the echo; a sub-case with stderr on `/dev/full` fails without it. It fixes the board's own exit; A21 is the pipe in front of it |
| A2 | The research doc gives `board.sh` as 199 lines after the change and the plan step as 0 net lines; it was 200, +1 | Docs | Incorrect (high confidence), doc only | Fact-check (iteration 1, claim 4a) | for-author | — | ✅ Fixed in 62260f20 | — |
| A3 | The research doc says 86 is "above" the statuses the tools use; 126 and 128+n are larger | Docs | Incorrect (high confidence), doc only | Fact-check (iteration 1, claim 12) | for-author | — | ✅ Fixed in 62260f20 | — |
| A4 | The test comment "answer stops with the status a refusal has" (`test/scripts/board.bats:937`): a refusal inside `answer` now exits 86 | Tests | Stale | Fact-check (iteration 1, claim 27); api-consistency-reviewer (finding 7) | for-author | — | ✅ Fixed in 62260f20 | — |
| A5 | The research doc's Reproduction line says each case prints the failing command's own message; the `check_answer` case prints none | Docs | Mostly Accurate | Fact-check (iteration 1, claim 2) | for-author | — | ✅ Fixed in 62260f20 | — |
| A6 | The list's first row cites base `:199` for the `done < "$REG"` redirect, which is at base `:163` (`:199` is the call) | Docs | Mostly Accurate | Fact-check (iteration 1, claim 9) | for-author | — | ✅ Fixed in 62260f20 | — |
| A7 | "each exit is `echo …; return`" for `gitdir_link` misses its fall-through end, which also returns 0 | Docs | Mostly Accurate | Fact-check (iteration 1, claim 10) | for-author | — | ✅ Fixed in 62260f20 | — |
| A8 | "The failing command's own message comes first" (the guide's new bullet, and the research doc) presumes the command printed one | Docs | Mostly Accurate | Fact-check (iteration 1, claims 13, 17); api-consistency-reviewer (finding 6) | for-author | — | ✅ Fixed in 62260f20 | reworded again under A18 |
| A9 | Two comments in `scripts/lib/board-answer.sh` (above `NOPE`, above `run_answer`) say a bare failing command exits 1; it exits with its own status | Comments | Mostly Accurate | Fact-check (iteration 1, claims 22b, 24) | for-author | — | ✅ Fixed in 62260f20 | — |
| A10 | The research doc's Task status line points to a "Verification" section the doc did not have | Docs | Incorrect (high confidence), doc only | Fact-check (iteration 2, r1 and r3) | for-author | — | ✅ Fixed in the commit that carries this rubric | the section is added |
| A11 | This rubric located A4's test comment at `board.bats:936`; it is `:937` | Docs | Mostly Accurate | Fact-check (iteration 2, r1, r2, r3) | for-author | — | ✅ Fixed in the commit that carries this rubric | — |
| A12 | This rubric's C1 row credited 62260f20 with the guide paragraph's repair sentence, which 777d4e0e had already added | Docs | Mostly Accurate | Fact-check (iteration 2, r1, r3) | for-author | — | ✅ Fixed in the commit that carries this rubric | — |
| A13 | "Printed once": with the run log unappendable and stderr unwritable, `nope`'s own `\|\| echo … >&2` failed under errexit, the subshell exited 1 instead of 86, and the catch-all printed a second NOT WRITTEN (`scripts/lib/board-answer.sh:32` at 19abbd5e). New on this branch. This rubric's Confirmed Good row and the research doc's constraint C10 claimed "once" | Correctness | Mostly Accurate; Low (security); Minor (API) | Fact-check (iteration 2, r1, r3); security-reviewer (finding 3); api-consistency-reviewer (finding 3) | for-author | — | ✅ Fixed in 81db3cf4 | `\|\| :`; a sub-case counts one NOT WRITTEN and fails without it |
| A14 | This rubric's skipped-critic signal listed the code changes without the marker handler, answer-file's `if ! mkdir` branch and the `-gt 1` to `-ne 0` change | Docs | Mostly Accurate | Fact-check (iteration 2, r1, r2) | for-author | — | ✅ Fixed in the commit that carries this rubric | — |
| A15 | The research doc's `Failure-pattern grep:` line named FP-175, which the stated grep does not return, and left out FP-133 and FP-162, which it does | Docs | Mostly Accurate | Fact-check (iteration 2, r1, r2, r3) | for-author | — | ✅ Fixed in 81db3cf4 | — |
| A16 | The research doc cited `board.sh:148` without saying it is the base line | Docs | Mostly Accurate | Fact-check (iteration 2, r1) | for-author | — | ✅ Fixed in 81db3cf4 | — |
| A17 | "Every `[[ … $(cmd) … ]] \|\| nope` fails closed when `cmd` fails": two base lines (`:231`, `:233`) pass instead | Docs | Mostly Accurate | Fact-check (iteration 2, r1) | for-author | — | ✅ Fixed in 81db3cf4 | the sentence names the two lines; the code is unchanged, and a later check refuses |
| A18 | "Any message from the failing command comes first" (guide) and "precedes it on stderr" (research doc): the message is on stderr and NOT WRITTEN on stdout, through separate pipes, so the order seen is not fixed | Docs | Mostly Accurate; Informational (API) | Fact-check (iteration 2, r1, r2); api-consistency-reviewer (finding 5) | for-author | — | ✅ Fixed in 81db3cf4 | — |
| A19 | The research doc's list of statuses left out `git config`'s 1 to 6, the coreutils and `env` | Docs | Mostly Accurate | Fact-check (iteration 2, r1, r2) | for-author | — | ✅ Fixed in 81db3cf4 | — |
| A20 | The comment above `run_answer` ("Every return of 1 has printed NOT WRITTEN …") holds only when stdout can be written | Comments | Mostly Accurate | Fact-check (iteration 2, r1) | for-author | — | ✅ Fixed in 81db3cf4 | — |
| A21 | In the owner's run `board.sh` re-runs itself with stderr piped through a scrub filter (`scrub_reexec`, `scripts/lib/dev-cycle-read.sh:145-146`); under `pipefail` that filter's own failure on an unwritable stderr sets the exit status, so a written answer can still exit 1 and A1's `\|\| :` changes nothing there. The new `/dev/full` sub-case set `DEV_CYCLE_SCRUBBED` and so tested only the unscrubbed path, while its comment said "the run still exits 0". Pre-existing, outside the diff | Security / correctness | Medium | security-reviewer (iteration 2, finding 1; executed probes) | for-orchestrator-synthesis | — | 🟡 Acknowledged | In this branch (81db3cf4): the sub-cases' comment says what they cover, and a `TODO` at `scripts/lib/board-answer.sh:32` names the pipe. The pipe's fix is in the dev cycle's shared reader, a unit of its own: `docs/reviews/override-log.md`, 2026-11-25 row; the research doc's "Left" list; named in this branch's handoff for the dev cycle to file. The guide (`:96`) already says to trust the `WRITTEN` line or the repo's log over the exit code when the board's output cannot be written |

---

## 🟢 Consider

Advisory findings from contextual critics, single-critic suggestions, and improvement
opportunities. Not required to pass review.

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | After the marker handler (and any stop after the move), a checkout with main out is certainly or possibly behind main, yet the exit is 0, not 3, and no repair line is printed | api-consistency-reviewer (iteration 1, finding 1, Minor); security-reviewer (finding 2, Low) | Minor / Low | for-author | — | Fixed by the critics' second option: 777d4e0e's guide paragraph already named the repair; 62260f20 added the exception to the exit-3 bullet |
| C2 | The stop-after-move paths append no `answer` line to the run log, while the guide said each answer run appends one | api-consistency-reviewer (iteration 1, finding 2) | Minor | for-author | — | Fixed in 62260f20 and 81db3cf4 (the guide says such a run appends none, and the next sentence now starts "Every other answer run") |
| C3 | The guide's exit-2 list: "no temp directory" split the "missing beside the script" clause and left out the `/tmp` fallback | api-consistency-reviewer (iteration 1, finding 3) | Informational | for-author | — | Fixed in 62260f20 |
| C4 | `project_line` reports an unreadable registry through `M=-1`, where sibling helpers set `WHY` and return 1 | api-consistency-reviewer (iteration 1, finding 4; iteration 2, finding 9) | Informational | for-author | — | Fixed in 81db3cf4: the sentinel is gone (C12). The iteration-1 Won't-Fix row in `docs/reviews/override-log.md` is struck through |
| C5 | The mkdir reason was past tense ("could not make") beside present-tense siblings and the guide's "cannot make" | api-consistency-reviewer (iteration 1, finding 5) | Informational | for-author | — | Fixed in 62260f20 |
| C6 | In `answer_file`'s mkdir branch `answer_line` ran before `TMP` went back to `$base` | security-reviewer (iteration 1, finding 3) | Informational | for-author | — | Fixed in 62260f20 |
| C7 | 86 is reserved by convention only; a command exiting 86 would read as a refusal and print nothing | security-reviewer (iteration 1, finding 4) | Informational | for-orchestrator-synthesis | — | Fixed in 62260f20 (the comment above `NOPE` says to check a new command against the list) |
| C8 | Commit 017f6fda's message names "pr-prep step 0's failure-pattern advisory", which no file in the branch recorded | Fact-check (iteration 1, claim 34) | Unverifiable | for-orchestrator-synthesis | — | Fixed in 19abbd5e: the research doc's "Review rounds" records the advisory's result |
| C9 | `run_answer`'s after-the-move message was a bare `echo … >&2` under errexit (with stderr unwritable the script exited 1 for a written answer, and `answer-file` stopped mid-file), and `behind`'s `\|\| echo … >&2` could turn exit 3 into 0. Both pre-existing lines, the shape A1 fixed | security-reviewer (iteration 2, finding 2); fact-check escalations (r1, r2, r3); api-consistency-reviewer (finding 3) | Low | for-author | — | Fixed in 81db3cf4 (`\|\| :` at both, and at `answer`'s last log line). A sub-case covers `run_answer`'s; `behind`'s has no test of its own |
| C10 | A signal between `git update-ref` and the marker write would report a written answer as NOT WRITTEN | security-reviewer (iteration 2, finding 4, by reading) | Informational | for-author | — | Deferred: `docs/reviews/override-log.md`, 2026-11-25 row (pre-existing; the fix needs the new commit's hash outside the subshell, a unit of its own); the research doc's "Left" list |
| C11 | `answer_file`'s footer log message and its two `printf` lines are bare under errexit | security-reviewer (iteration 2, finding 5) | Informational | for-author | — | Fixed in 81db3cf4 for the stderr message (`\|\| :`); the `printf` lines write the verdict itself to stdout, and with no stdout nothing can be printed (the research doc's "Left" list) |
| C12 | An unreadable registry was exit 1 (a `NOT WRITTEN` per answer), while a missing registry, an unreadable answers file and a missing temp directory are exit 2 | api-consistency-reviewer (iteration 2, finding 1) | Minor | for-author | — | Fixed in 81db3cf4: `board.sh` tests `-r` beside `-f` and refuses the run, exit 2, in every mode (the research doc's design choice 3) |
| C13 | The guide's run-log sentence still said "Each answer run appends" right after the new exception, and the exit-3 bullet pointed at the list, not the paragraph after it | api-consistency-reviewer (iteration 2, finding 2) | Minor | for-author | — | Fixed in 81db3cf4 |
| C14 | `board.sh`'s header promised the paste text for any unmodelled stop; a malformed `GIT_CONFIG_COUNT` and a failing EXIT-trap `rm` still exit 1 without it | api-consistency-reviewer (iteration 2, finding 4) | Minor | for-author | — | Fixed in 81db3cf4: the header scopes the clause to a failure inside the answer before the branch moves, and the guide's exit-1 bullet names `GIT_CONFIG_COUNT` |
| C15 | `board-answer-file.sh`'s header lists the lib functions it uses, without `nope` | api-consistency-reviewer (iteration 2, finding 6) | Informational | for-author | — | Fixed in 81db3cf4 |
| C16 | The two "stopped after writing it" lines differ in their parenthetical, and the guide did not say they are on stderr | api-consistency-reviewer (iteration 2, finding 7) | Informational | for-author | — | Fixed in 81db3cf4 (the guide says `board: …` on stderr; the critic asked for no code change) |
| C17 | The cd reason carried "(cd failed)"; its mkdir sibling carries no parenthetical | api-consistency-reviewer (iteration 2, finding 8) | Informational | for-author | — | Fixed in 81db3cf4 (dropped) |
| C18 | `guides/README.md:39` said "Answering from the board is not built yet" (pre-existing) | api-consistency-reviewer (iteration 1, out of scope note; iteration 2, finding 10) | Informational | for-orchestrator-synthesis | — | Fixed in 81db3cf4 |
| C19 | In the stdout-reader-gone case (`board.sh … \| true`) the board exits 141, a status the guide does not list | security-reviewer (iteration 2, tested candidate) | Informational | for-orchestrator-synthesis | — | 🟢 Open: the guide's `:96` sentence covers a closed pipe ("trust the `WRITTEN` line or the repo's log over the exit code") |
| C20 | This rubric's and the research doc's statements of what the iteration-1 agents and the lite check returned cannot be checked: the reports were not saved | Fact-check (iteration 2, r1, r2, r3) | Unverifiable | for-orchestrator-synthesis | — | Won't-Fix: `docs/reviews/override-log.md`, 2026-11-25 row (the build loop has its review agents return reports as messages) |

Out of the project's threat model, listed once and not counted (constraints S1): repo-local git config or hooks planted to steer a git command's exit status (security-reviewer, both iterations).

---

## ↩️ Considered Overrides

| Override (PR ref / Date) | Prior finding | Original → Override | Reason | This run's treatment |
|---|---|---|---|---|
| `fix/board-answer-paste-on-early-stop` / 2026-11-25 | `project_line`'s `M=-1` (`scripts/lib/board-answer.sh:168`, api-consistency-reviewer; C4) | 🟢 Consider → Won't-Fix | a return of 1 would end `answer_file`'s bare call | Departed from in iteration 2: the API critic found the reason incomplete, and C12's fix removed the sentinel, so the row is struck through |

No override from another branch matched this diff.

---

## ✅ Confirmed Good

Patterns, implementations, or claims confirmed correct by fact-check and/or critics.

| Item | Verdict | Evidence | Source | Legibility-target |
|---|---|---|---|---|
| With stdout writable, every return of 1 from `run_answer` has printed `NOT WRITTEN` and the line to paste | ✅ Confirmed | `scripts/lib/board-answer.sh:196-198` at 19abbd5e — "`[[ $rc -ne $NOPE ]] \|\| return 1`"; executed by three replicates: the suite, 62 of 62. Scope: "printed", not "once" (A13); does not hold with stdout unwritable | Fact-check (iteration 2, r2 claim 35, r3 claim 39, executed) | for-orchestrator-synthesis |
| The four new cases fail on the scripts as at 914cec89 and pass at 19abbd5e | ✅ Confirmed | executed by four fact-check agents: `bats -f '^answer: a '` in a copy with the base scripts (4 of 4 not ok) and the full suite in the worktree (62 of 62) | Fact-check (iteration 1; iteration 2, r1, r2, r3, executed) | for-orchestrator-synthesis |

---

## ⚠️ Unverified Findings

All findings' evidence resolved.

---

## ⏭️ Skipped Core Critics

| Critic | Reason | Signal |
|---|---|---|
| performance-reviewer | Stage 1.5, both iterations: no fact-check claim or diff content in its domain | the diff adds no loop, query, data structure, cache or dependency; its code changes are guards and status handling (`\|\| nope`, `\|\| die`, `\|\| :`, the marker handler, answer-file's `if ! mkdir` branch, `run_answer`'s two status comparisons, one `-r` test) |

---

## 🧩 Composition check

| Cluster | File / lines | Fragments | Disposition |
|---|---|---|---|
| 1 | `scripts/lib/board-answer.sh:272-285` at 017f6fda | A1 (security, fact-check), C1 (API, security), C2 (API) | distinct defects: A1 is the message's own failure; C1 and C2 are what the handler leaves out |
| 2 | `guides/cross-project-board.md:107` | A8 and A18 (fact-check, API, both iterations) | distinct defects: one statement, two findings about it (a message may not exist; the two streams), each fixed by wording |
| 3 | `test/scripts/board.bats:937` | A4 (fact-check, API) | distinct defects: one finding from two sources, one row |
| 4 | `scripts/lib/board-answer.sh:32`, `:138`, `:194`, `:277` at 19abbd5e, with `scripts/lib/dev-cycle-read.sh:145` | A1, A13, C9 (fact-check, security, API), A21 (security) | composed → X1 |

**X1** (composed from cluster 4; severity inherited from A21's Medium, so amber, and tracked through A21's row, not a row of its own). One root for A1, A13 and C9: a message to stderr that fails under errexit changes the status the caller reads. In the lib the fix is `|| :` after each such message (done in 62260f20 and 81db3cf4); in the owner's run the same failure happens one level up, in the scrub pipe, which is A21 and is acknowledged there. The fragments' own lines, at 19abbd5e: `scripts/lib/board-answer.sh:32` "`log_run "answer $QID printed" || echo "board: could not append to the run log" >&2`"; `:194` "`echo "board: $PROJ's main has the answer, but the board stopped after writing it (exit $rc)" >&2; return 0`"; `scripts/lib/dev-cycle-read.sh:145` "`{ DEV_CYCLE_SCRUBBED=1 bash "$self" "$@" 2>&1 1>&3 3>&- | scrub >&2; } 3>&1 | scrub`".

---

To pass review: all 🔴 items must be resolved. All 🟡 items must be either fixed or
carry a qualifying author note (a discoverable TODO or a concrete revisit trigger; see
"Qualifying author note" in `skills/code-review/references/rubric.md`). 🟢 items are optional.
