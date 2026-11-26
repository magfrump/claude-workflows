Commit: e69bb568

# Code Review Rubric

**Scope:** `feat/board-answer-file` before its first review, `ad2dcd30..e69bb568` (whole branch: 6 files, +361/−27) | **Reviewed:** 2026-11-25 | **Status: 🔴 DOES NOT PASS** — 3 red item(s) unresolved

This rubric is the skill side of a measurement (`../results.md`), not a review the branch waited on: the branch merged on 2026-11-24 at 33abb585. The Status cells say what this pass found at e69bb568; what later happened to each finding is in the results doc. Standalone pass (no `--loop-pass`): three fact-check runs, four critics, one run on the critics' submitted claims; delivery mode inline-diff-only. Claim numbers are the merged report's (`code-fact-check-report.md`); r1, r2 and r3 are the three fact-check runs.

---

## 🔴 Must Fix

Issues that must be resolved before merge. Draft cannot pass review with any red items
unresolved.

| # | Finding | Domain | Severity | Source | Location | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|---|---|
| R1 | `run_answer` turns errexit back on after the `answer` subshell, so on the "the board stopped (exit N) before moving main" path `( nope … ); return 1` exits the whole process and `return 1` never runs. Under `answer-file` the remaining lines are never tried, no footer and no `answer-file` run-log line are written, and an exit 3 an earlier line earned comes out as 1. The comment above it ("so a 1 never trips its errexit") is false for this line. No test covers either "the board stopped" branch. Convergence: fact-check + security + api-consistency + architecture | Correctness | Incorrect (high confidence), behavioral | Fact-check claims 51 and 52 (r1, r2, r3, executed), with claims 7, 30, 44, 45 resting on it; security-reviewer finding 1 (Low, executed); api-consistency-reviewer F1 (Inconsistent); architecture-review finding 1 | `scripts/lib/board-answer.sh:176-181` | for-author | — | 🔴 Unresolved |
| R2 | An entry line whose last column has no blank and no colon is read as an unanswered entry and skipped: nothing is printed and nothing is counted. A typo such as `run-the-paste[2]` beside one good line ends `1 written, 0 not written, 0 ignored lines; exit 0`. The lib header ("Anything else prints `IGNORED LINE N`"), the guide ("a typo … is never dropped silently") and the research record ("never a silent skip") state the opposite, and it is the contract the spec sets (H2, fail loudly) | Correctness | Incorrect (high confidence), behavioral | Fact-check claims 14, 23 and 40 (r2 only, executed; r1 and r3 rated the same sentences Mostly accurate for a different reason); fact-check escalation E2 | `scripts/lib/board-answer-file.sh:38-42` | for-author | — | 🔴 Unresolved |
| R3 | Text a registered repo controls can become the owner's answer. A repo-local `core.worktree` whose value holds a newline reaches the listing raw through the `weekly` line's `$TOP` (`git rev-parse --show-toplevel`; `git_harden` does not override the setting, and the scrub keeps line feeds). The listing then holds a forged entry line with a real ID and slug, and `answer-file` on the unedited saved listing writes it to that repo's main (exit 0); the stale-slug guard passes because the slug is the real one. The listing code predates this branch; the branch adds the reader that turns a listing line into a commit. Two cautions: the security critic listed this as a candidate it had only partly traced and did not route it, so it got a verdict by the orchestrator's choice (a departure from the skill, see `../results.md`); and whether a repo that writes its own git config to this end is inside the project's threat model (constraint S1) is the owner's call, though the critic read it as in scope | Security | Incorrect (high confidence), behavioral | Submitted claim 79 (Stage 2.5, executed), refuting the "cannot carry a newline" premise behind security-reviewer's partly traced candidate | `scripts/lib/board-collect.sh:166-169`, `:129`; `scripts/lib/board-answer-file.sh:33-45` | for-author | — | 🔴 Unresolved |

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
[next-action derivation](chat-synthesis.md#next-action-derivation).

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | `answer_file` reassigns the global `TMP` for each line, and `board.sh`'s EXIT trap (`rm -rf -- "$TMP"`) reads the same variable, so any exit while an answer runs removes only that line's subdirectory and leaves the run's temp directory, with copies of earlier repos' questions files, behind (`scripts/lib/board-answer-file.sh:73-76`, `scripts/board.sh:105`). Convergence: architecture + security + fact-check (r1, r3). Not raised a tier: the executed evidence is R1's own reproduction, and R1 carries the red | Architecture | Coupling | architecture-review finding 1; security-reviewer finding 1 (the leak, Low, seen in probe P4) | for-author | — | 🟡 Open | — |
| A2 | The listing's format is printed in one place (`render_text`, `board-collect.sh`) and parsed by eight hand-written patterns in another (`scripts/lib/board-answer-file.sh:20-27`), against constraint S3's one source per grammar. The prefix patterns are wider than what the board prints, so an owner-typed line starting `feedback`, `weekly`, `UNREADABLE`, `REGISTRY LINE` or `To answer:` is skipped with nothing printed (fact-check claims 23 and 40, r1 and r3), and the round-trip test types three listing lines by hand | Architecture | Coupling | architecture-review finding 2; fact-check claims 22, 39 (Mostly accurate) | for-author | — | 🟡 Open | — |
| A3 | "`--dry-run` runs every check" (guide `:118`, research record `:27`, the comment at `scripts/lib/board-answer.sh:237`, the test name at `test/scripts/board.bats:869`): it runs every check before the first write. The checks after it (the one-file `diff-tree`, the re-read of the new commit, the compare-and-swap) never run, so a `WOULD WRITE` line can still end `NOT WRITTEN` on the real run | Docs | Mostly accurate | Fact-check claims 8, 9, 27, 28, 54, 55, 57 (r1, r2, r3); security-reviewer finding 2 (Informational) | for-author | — | 🟡 Open | — |
| A4 | The guide's "Each answer goes through `answer` itself … (a `NOT WRITTEN` with the line to paste)" (`:115`) and the lib header's "This file only parses: every answered line goes through … run_answer" (`scripts/lib/board-answer-file.sh:5-7`): a line answered twice never reaches `answer`, and its `NOT WRITTEN` has no paste line and no run-log line. The file also refuses duplicates, sums the results and writes the run-log line | Docs | Mostly accurate | Fact-check claims 24, 36, 37 (r1, r2, r3); submitted claim 72; api-consistency-reviewer F5 | for-author | — | 🟡 Open | — |
| A5 | Two header blocks still describe the code before this branch: `scripts/board.sh:24-30` says exit 3 is "answer only" and leaves the unreadable answers file out of its exit-2 list; `scripts/lib/board-answer.sh:2-6` says board.sh runs `answer` in a subshell and maps its exit, which `run_answer` in that file now does | Docs | Stale | Fact-check claims 33 and 46 (r1, r2, r3); api-consistency-reviewer F4; architecture-review finding 4 | for-author | — | 🟡 Open | — |
| A6 | The research record's Verification line (`docs/working/research-2026-11-24-board-answer-file.md:45`) points to the branch's commit log for the test runs (touched suite, hermeticity lint, health check, confinement probe); neither commit message records any | Docs | Incorrect (high confidence), doc only | Fact-check claim 17 (r1, r2, r3) | for-author | — | 🟡 Open | — |
| A7 | Sentences R1 makes false, true again once R1 is fixed: the research record's "the file's loop can call it under `set +e` and read a 1" (`:24`, claims 6 and 7), the guide's "`3` … whatever else happened" (`:124`, claim 30) and the comment "The most severe code wins" (`scripts/lib/board-answer-file.sh:83`, claims 44 and 45) | Docs | Incorrect (high confidence), doc only | Fact-check (r1, r2, r3) | for-author | — | 🟡 Open | closes with R1 |
| A8 | `entry_line`'s comment says it returns 1 for "an entry with no `: TEXT`"; an entry ending `slug:` with nothing after it returns 0 and is refused downstream as an empty answer (exit 1), and the guide's "an entry with no `: TEXT`" is skipped reads the same way (`scripts/lib/board-answer-file.sh:30-32`) | Docs | Mostly accurate | Fact-check claim 41 (r2, r3) | for-author | — | 🟡 Open | — |
| A9 | The guide gives the footer as "`I ignored lines`" (`:120`); the code prints `1 ignored line` for one | Docs | Mostly accurate | Fact-check claim 29 (r3 only) | for-author | — | 🟡 Open | — |
| A10 | The test name at `test/scripts/board.bats:162` ("refuses the listing and the answer") leaves out the `answer-file` mode the test now also checks | Tests | Mostly accurate | Fact-check claim 58 (r2 only) | for-author | — | 🟡 Open | — |
| A11 | Commit 54b7b020's message says "any other line prints IGNORED LINE N", "Exit 3 > 1 > 0", "stop after every check" and that an IGNORED line "counts as not written"; R1, R2 and A3 show where each falls short | Docs | Incorrect (high confidence) and Mostly accurate, on a commit message | Fact-check claims 61 to 64 | for-author | — | Accepted-immutable | [auto: code-review] a commit message no new commit can edit; this run writes nothing to `docs/reviews/override-log.md`, so this row is the record |
| A12 | A critic's endorsement, refuted: the performance critic said per-answer cost has no term that grows with the loop other than the doc's size. Each written answer adds loose git objects, and every later answer's `gitdir_link` (`scripts/lib/board-answer.sh:46-54`) forks one `realpath` per `objects/??` directory, a dry run included: 11 ms with none, 274 ms with 256, where it stops growing | Performance | Incorrect (high confidence), a critic's claim | performance-reviewer endorsement, refuted by fact-check (submitted claim 68b, executed) | for-author | — | 🟡 Open | — |

---

## 🟢 Consider

Advisory findings from contextual critics, single-critic suggestions, and improvement
opportunities. Not required to pass review.

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | Each answered line gets its own temp dir holding a full copy of the project's questions docs, removed only at exit: about 1.2 MB a line for this repo (`scripts/lib/board-answer-file.sh:73`) | performance-reviewer | Low | for-author | — | 🟢 Open |
| C2 | Each answered line re-reads and re-checks its project's whole doc set (about 0.2 to 0.4 s an answer on fixtures; required, since each write moves main), and the registry is scanned twice a line | performance-reviewer | Informational | for-orchestrator-synthesis | — | 🟢 Open |
| C3 | `--dry-run` is accepted only as the last argument and has no `-n`, where the repo's other scripts take flags in any position (`scripts/board.sh:56-57`) | api-consistency-reviewer F2 | Minor | for-author | — | 🟢 Open |
| C4 | "Answers file" already names the owner's `docs/human-author/answers-NAME` files; the branch reuses the term for the saved listing, and `answer`'s refusal "already answered by the owner's answers file …" can print in an `answer-file` run (`scripts/board.sh:70`) | api-consistency-reviewer F3 | Minor | for-author | — | 🟢 Open |
| C5 | On `--dry-run`, a refused line still prints "Paste this into that repo's session instead" (`scripts/lib/board-answer.sh:24`) | api-consistency-reviewer F6 | Informational | for-author | — | 🟢 Open |
| C6 | The write core now branches on flags only one caller sets (`DRY`, `WANT_SLUG`), and while `DRY` is set `log_run` writes nothing for any caller (`scripts/lib/board-answer.sh:14`, `:217-219`, `:237`) | architecture-review finding 3 | Minor | for-author | — | 🟢 Open |
| C7 | The three files share about fifteen globals and the new lib's header lists two; the listing and the single answer now refuse to run (exit 2) when the new lib is missing, as for the other libs | architecture-review findings 4 and 5 | Informational | for-orchestrator-synthesis | — | 🟢 Open |
| C8 | No test covers either "the board stopped" branch of the exit mapping, in single or file mode, nor a written answer followed by a refused one | fact-check scope notes (r1, r2, r3); api-consistency-reviewer F1; security-reviewer finding 1 | — | for-author | — | 🟢 Open |
| C9 | Two registry lines that reach one repo are not seen as a duplicate: the first is written and the second is refused as already answered (read, not run) | security-reviewer (a "Not verified" note) | Informational | for-orchestrator-synthesis | — | 🟢 Open |
| C10 | The research record's `Branch: feat/board-answer-file` could not be checked: the review clone has only `main` and `work`. An effect of how this measurement set up its clone | Fact-check claim 3 (r2 only) | Unverifiable | for-orchestrator-synthesis | — | 🟢 Open |

---

## ↩️ Considered Overrides

No prior overrides matched this diff. (Searched by the changed files' paths and by `errexit` and `set -e`; the log is 369 KB and was not read row by row, a departure from Step 3.5 recorded in `../results.md`.)

---

## ✅ Confirmed Good

Patterns, implementations, or claims confirmed correct by fact-check and/or critics.
Every row carries `Evidence` and has passed the Confirmed-Good cross-check.

| Item | Verdict | Evidence | Source | Legibility-target |
|---|---|---|---|---|
| An inherited `DRY=1` or `WANT_SLUG` does not turn a single `answer` into a dry run or a slug-checked one | ✅ Confirmed | `scripts/board.sh:73` — "DRY=\"\" WANT_SLUG=\"\" AFILE=\"\""; submitted claim 67 (executed) | security-reviewer, fact-check | for-orchestrator-synthesis |
| A repo slug cannot hold the `:` the parser splits on: `questions.sh check` refuses such a heading and the repo lists as UNREADABLE. Narrowed by the cross-check: the critic's wider wording ("an unedited listing entry line cannot parse as an answer") is contradicted by R3 | ✅ Confirmed (narrowed) | `scripts/questions.sh:396`; submitted claim 66 (executed; scope covers the slug grammar only) | security-reviewer, fact-check | for-orchestrator-synthesis |
| Bad arguments and an unreadable FILE are refused with exit 2 before any git call | ✅ Confirmed | `scripts/board.sh:56-58` — "die \"usage: board.sh, board.sh answer PROJECT Q-NNN TEXT, or board.sh answer-file FILE [--dry-run]\""; submitted claim 71 (executed, a git shim recorded no call) | api-consistency-reviewer, fact-check | for-orchestrator-synthesis |
| A run-log append failure in `answer-file` warns on stderr and leaves the exit code alone | ✅ Confirmed | `scripts/lib/board-answer-file.sh:90` — "log_run \"answer-file written=$w not=$nw ignored=$ig exit=$st\" \|\| { echo \"board: could not append to the run log\" >&2; }"; submitted claim 73 (executed) | api-consistency-reviewer, fact-check | for-orchestrator-synthesis |
| The three scripts are 174, 94 and 275 lines at e69bb568, under S8's cap of about 400 | ✅ Confirmed | `wc -l` on the three files; submitted claim 78 (executed) | architecture-review, fact-check | for-orchestrator-synthesis |

---

## ⚠️ Unverified Findings

All findings' evidence resolved. (42 quoted lines across the four critic reports were matched against the cited files by script.)

---

## ⏭️ Skipped Core Critics

All core critics ran; no skips applied.

---

## 🧩 Composition check

| Cluster | File / lines | Fragments | Disposition |
|---|---|---|---|
| 1 | `scripts/lib/board-answer.sh:167-182` | fact-check claims 51, 52; security 1; api F1; architecture 1 | distinct defects: each fragment states the same mechanism and fix in full; recorded as convergence on R1 |
| 2 | `scripts/lib/board-answer-file.sh:73-76`, `scripts/board.sh:105` | architecture 1 (A1); security 1 (the leak); performance Low (C1) | distinct defects: A1 is what an exit leaves behind, C1 is what a normal run holds until exit, and each states its own fix |
| 3 | `scripts/lib/board-answer-file.sh:20-45` | fact-check claims 14, 23, 40 (R2); architecture 2 (A2) | distinct defects: architecture 2 already names R2 as the one case where grammar drift is silent |
| 4 | `scripts/lib/board-answer.sh:237`, `guides/cross-project-board.md:118` | fact-check claims 27, 28, 54, 55; security 2 | distinct defects: one statement, made by both (A3) |
| 5 | `scripts/board.sh:24-30`, `scripts/lib/board-answer.sh:2-6` | fact-check claims 33, 46; api F4; architecture 4 | distinct defects: one statement, made by all three (A5) |

---

To pass review: all 🔴 items must be resolved. All 🟡 items must be either fixed or
carry a qualifying author note (a discoverable TODO or a concrete revisit trigger; see
"Qualifying author note" in `skills/code-review/references/rubric.md`). 🟢 items are optional.
