Commit: 017f6fda

# Code Review Rubric

**Scope:** fix/board-answer-paste-on-early-stop, 914cec89..017f6fda (3 scripts, 1 test file, the guide, 1 failure-pattern line, 1 research doc; 153 code lines outside `docs/`) | **Reviewed:** 2026-11-25 | **Status: 🟡 CONDITIONAL PASS** — 0 amber item(s) awaiting resolution or justification; the final confirming pass has not run yet

Iteration 1 of 3 (`--loop-pass`, full-branch scope, since the branch had no earlier rubric). Delivery mode: one shared block (the diff and the three changed scripts, about 25k tokens) that every agent read by path. Stage 1: one code-fact-check agent (k=1, opus), 36 claims: 25 Verified, 7 Mostly accurate, 1 Stale, 2 Incorrect, 1 Unverifiable; it ran the whole suite at 017f6fda (62 of 62) and the four new cases against the scripts as at 914cec89 (all four fail). No behavioural red, so no short-circuit. Stage 2, in parallel (opus): security-reviewer (1 Medium, 1 Low, 3 Informational, one of them out of scope) and api-consistency-reviewer (2 Minor, 5 Informational). Stage 2.5 not run on a loop pass: the critics' routed endorsement claims stay pending for the final pass. Fixes are in 62260f20; `scripts/lite-review.py --range 017f6fda..62260f20 --mode fix-drift` reported no findings. The agents returned their reports as messages (the build loop's rule), so this rubric is the saved record; details also in `docs/working/research-2026-11-25-board-answer-paste-on-early-stop.md`, "Review rounds".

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
| A1 | The marker handler's own `echo … >&2` runs under errexit: with the marker unwritable and stderr unwritable together it fails, the subshell exits 1, and `run_answer` prints NOT WRITTEN for an answer that is on main (`scripts/lib/board-answer.sh:272` at 017f6fda) | Security / correctness | Medium | security-reviewer (finding 1); fact-check escalation (probe P9) | for-author | — | ✅ Fixed in 62260f20 | `\|\| :` after the echo; a sub-case with stderr on `/dev/full` fails without it |
| A2 | The research doc gives `board.sh` as 199 lines after the change and the plan step as 0 net lines; it is 200, +1 | Docs | Incorrect (high confidence), doc only | Fact-check (claim 4a) | for-author | — | ✅ Fixed in 62260f20 | — |
| A3 | The research doc says 86 is "above" the statuses the tools use; 126 and 128+n are larger. It is outside them | Docs | Incorrect (high confidence), doc only | Fact-check (claim 12) | for-author | — | ✅ Fixed in 62260f20 | — |
| A4 | The test comment "answer stops with the status a refusal has" (`test/scripts/board.bats:936`): a refusal inside `answer` now exits 86 | Tests | Stale | Fact-check (claim 27); api-consistency-reviewer (finding 7) | for-author | — | ✅ Fixed in 62260f20 | — |
| A5 | The research doc's Reproduction line says each case prints the failing command's own message; the `check_answer` case prints none | Docs | Mostly Accurate | Fact-check (claim 2) | for-author | — | ✅ Fixed in 62260f20 | — |
| A6 | The list's first row cites base `:199` for the `done < "$REG"` redirect, which is at base `:163` (`:199` is the call) | Docs | Mostly Accurate | Fact-check (claim 9) | for-author | — | ✅ Fixed in 62260f20 | — |
| A7 | "each exit is `echo …; return`" for `gitdir_link` misses its fall-through end, which also returns 0 | Docs | Mostly Accurate | Fact-check (claim 10) | for-author | — | ✅ Fixed in 62260f20 | — |
| A8 | "The failing command's own message comes first" (the guide's new bullet, and the research doc) presumes the command printed one; a silent `return 1` prints none | Docs | Mostly Accurate | Fact-check (claims 13, 17); api-consistency-reviewer (finding 6) | for-author | — | ✅ Fixed in 62260f20 | "Any message from the failing command comes first" |
| A9 | Two comments in `scripts/lib/board-answer.sh` (above `NOPE`, above `run_answer`) say a bare failing command exits 1; it exits with its own status (a failing git: 128) | Comments | Mostly Accurate | Fact-check (claims 22b, 24) | for-author | — | ✅ Fixed in 62260f20 | — |

---

## 🟢 Consider

Advisory findings from contextual critics, single-critic suggestions, and improvement
opportunities. Not required to pass review.

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | After the marker handler (and any stop after the move), a checkout with main out is certainly or possibly behind main, yet the exit is 0, not 3, and no repair line is printed | api-consistency-reviewer (finding 1, Minor); security-reviewer (finding 2, Low) | Minor / Low | for-author | — | Fixed in 62260f20, by the critics' second option: the guide's exit-3 bullet and the paragraph after "When it prints instead" say so and name the repair |
| C2 | The stop-after-move paths append no `answer` line to the run log, while the guide said each answer run appends one | api-consistency-reviewer (finding 2) | Minor | for-author | — | Fixed in 62260f20 (the guide says such a run appends none) |
| C3 | The guide's exit-2 list: "no temp directory" split the "missing beside the script" clause and left out the `/tmp` fallback | api-consistency-reviewer (finding 3) | Informational | for-author | — | Fixed in 62260f20 |
| C4 | `project_line` reports an unreadable registry through `M=-1`, where sibling helpers set `WHY` and return 1 | api-consistency-reviewer (finding 4) | Informational | for-author | — | Won't-Fix: `docs/reviews/override-log.md`, 2026-11-25 row (a return of 1 would end `answer_file`'s bare call under `set -e`; the critic recommended no change) |
| C5 | The mkdir reason was past tense ("could not make") beside present-tense siblings and the guide's "cannot make" | api-consistency-reviewer (finding 5) | Informational | for-author | — | Fixed in 62260f20 |
| C6 | In `answer_file`'s mkdir branch `answer_line` ran before `TMP` went back to `$base`; a stop there would leave the run's temp directory behind | security-reviewer (finding 3) | Informational | for-author | — | Fixed in 62260f20 |
| C7 | 86 is reserved by convention only; a command exiting 86 would read as a refusal and print nothing | security-reviewer (finding 4) | Informational | for-orchestrator-synthesis | — | Fixed in 62260f20 (the comment above `NOPE` says to check a new command against the list, and where the list is) |
| C8 | Commit 017f6fda's message names "pr-prep step 0's failure-pattern advisory", which no file in the branch recorded | Fact-check (claim 34) | Unverifiable | for-orchestrator-synthesis | — | Fixed: the research doc's "Review rounds" records the advisory's result |

Out of the project's threat model, listed once and not counted (constraints S1): repo-local git config or hooks planted to steer a git command's exit status (security-reviewer, finding 5).

---

## ↩️ Considered Overrides

No prior overrides matched this diff.

---

## ✅ Confirmed Good

Patterns, implementations, or claims confirmed correct by fact-check and/or critics.

| Item | Verdict | Evidence | Source | Legibility-target |
|---|---|---|---|---|
| With stdout writable, every return of 1 from `run_answer` has printed `NOT WRITTEN` and the line to paste, once | ✅ Confirmed | `scripts/lib/board-answer.sh:192-194` at 017f6fda — "`[[ $rc -ne $NOPE ]] \|\| return 1`"; executed: the suite, 62 of 62, whose cases count `NOT WRITTEN` once for a stop, a named refusal and an old refusal. Scope: does not hold with stdout closed (probe P10) | Fact-check (claim 23, executed) | for-orchestrator-synthesis |
| The four new cases fail on the scripts as at 914cec89 and pass at 017f6fda | ✅ Confirmed | executed: `bats -f '^answer: a '` in a `git archive 3caf60e9` copy (4 of 4 not ok) and the full suite in the worktree (62 of 62) | Fact-check (claims 2, 14, 31, executed) | for-orchestrator-synthesis |

The critics' routed endorsement claims (security: `nope` is never called after `update-ref` succeeds; `mktemp … || die` exits before the EXIT trap is set. API: one printer for every new NOT WRITTEN path; `NOPE` never leaves the lib; no in-repo consumer of `board.sh`'s status) are pending execution verification until the final pass's Stage 2.5.

---

## ⚠️ Unverified Findings

All findings' evidence resolved.

---

## ⏭️ Skipped Core Critics

| Critic | Reason | Signal |
|---|---|---|
| performance-reviewer | Stage 1.5: no fact-check claim or diff content in its domain | the diff adds no loop, query, data structure, cache or dependency; its code changes are one `-r` test, four `\|\| nope` or `\|\| die` guards and an exit-status comparison |

---

## 🧩 Composition check

| Cluster | File / lines | Fragments | Disposition |
|---|---|---|---|
| 1 | `scripts/lib/board-answer.sh:272-285` | A1 (security 1, fact-check P9), C1 (API 1, security 2), C2 (API 2) | distinct defects: A1 is the message's own failure; C1 and C2 are what the handler leaves out, each with its own mechanism and fix |
| 2 | `guides/cross-project-board.md:107` | A8 (fact-check 13 and 17, API 6) | distinct defects: one finding from two sources, already one row |
| 3 | `test/scripts/board.bats:936` | A4 (fact-check 27, API 7) | distinct defects: one finding from two sources, already one row |

---

To pass review: all 🔴 items must be resolved. All 🟡 items must be either fixed or
carry a qualifying author note (a discoverable TODO or a concrete revisit trigger; see
"Qualifying author note" in `skills/code-review/references/rubric.md`). 🟢 items are optional.
