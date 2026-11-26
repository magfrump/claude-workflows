Commit: 7a8be113

# Code Review Rubric

**Scope:** the cross-project board as it stands on main, by the four units that merged on one-reviewer passes (33abb585 `feat/board-answer-file`, 8d89a32b `feat/board-html`, 7df8055c `refactor/board-split`, the board half of f68df711 `fix/board-weekly-future-date`), read at 7a8be113, with this branch's fixes (`fix/board-review-fix-loop`) | **Reviewed:** 2026-11-26 | **Status: ✅ PASSES REVIEW** — single-sample review; absence of findings is not an attestation

This is a review of code already on main (`skills/code-review/references/rubric.md`, "Review of code already on main"): every red and amber row below is fixed or routed, and the route is named in the row. Brief: `docs/working/briefs/2026-11-26-board-review-fix-loop.md`. Record of the loop in prose: `docs/working/research-2026-11-26-board-review-fix-loop.md`, "Review rounds".

Fact-check runs: 3, 1, 1

One number per pass so far, in order: the `answer-file` unit's first pass (the measured standalone pass of 2026-11-25, carried forward below), then this loop's two first passes P1 and P2. Later passes add their numbers here.

**Iteration 1 of 3.** Three reviews feed it.

- **Carried: `feat/board-answer-file`.** The unit's first pass is the measured skill pass of 2026-11-25 (three fact-check runs, four critics, one run on the critics' claims; 3 red, 12 amber, 10 green). Its rubric is carried forward in the table below, with D3 added as R4: only the measurement's single reviewer found it.
- **P1: `/code-review --loop-pass --range 7df8055c^1..7df8055c`** (`refactor/board-split`), partial scope, read against the tree at 7a8be113 with the later merges labelled as context. Delivery mode: inline-diff-only (one shared file of 87 KB that every agent read by path; the enclosing files are over the 25k-token budget, so agents read them from a snapshot clone). Stage 1: one code-fact-check agent (k=1, opus), 39 claims: 33 Verified, 2 Mostly accurate, 2 Stale, 1 Incorrect (a comment), 1 Unverifiable. It compared the board before the split, at the split and now on its own fixtures (byte-identical output and exits for the listing, 11 refusals and one in-place write) and ran the suite (62 of 62). No behavioural red, so no short-circuit. Stage 2, in parallel (opus): security-reviewer (1 Low, 1 Informational), performance-reviewer (1 Informational; exec counts identical before and after the split at four fixture sizes), api-consistency-reviewer (1 Inconsistent, 1 Minor, 1 Informational), architecture-review (3 Coupling, 3 Minor, 1 Informational) and, because the diff passes 500 lines, tech-debt-triage (5 items, one shown by a probe). Stage 2.5 skipped (loop pass). Tokens: fact-check 198,716; critics 157,497, 135,586, 147,739, 152,326, 139,847; 931,711 in all.
- **P2: `/code-review --loop-pass`** over `8d89a32b^1..8d89a32b` (`feat/board-html`) and the board paths of `f68df711^1..f68df711`, the same labelling and delivery (84 KB). Stage 1: one code-fact-check agent (k=1, opus), 38 claims: 33 Verified, 3 Mostly accurate, 1 Stale, 0 Incorrect, 1 Unverifiable; it ran the 13 html and weekly cases, the renderer on hostile records, the scrub and the page's drop set on the same 81 lines, and six mutants (each caught). No behavioural red. Stage 2, in parallel (opus): security-reviewer (1 Medium, 1 Informational), performance-reviewer (1 Low, measured), api-consistency-reviewer (1 Inconsistent, 1 Minor, 3 Informational), architecture-review (2 Coupling, 4 Minor, 1 Informational), tech-debt-triage (5 items) and ui-visual-review (1 Major, 3 Minor; no browser, so from the CSS and generated markup). Stage 2.5 skipped (loop pass). Tokens: fact-check 169,056; critics 146,830, 146,325, 154,639, 150,695, 125,317, 121,783; 1,014,645 in all.

Iteration 1 used 1,946,356 agent tokens (the carried pass's 1,267,118 were spent on 2026-11-25 and are not counted here). Scope of each pass: full for its unit; nothing was verified as "resolved" yet, since this is the first iteration. The agents returned their reports as messages (the build loop's rule), so this rubric is the saved record.

---

## ⤴️ Carried forward

From `runs/review-arms/q377-2026-11-25/skill-pass/code-review-rubric-2026-11-25-feat-board-answer-file.md` (a measurement's record, left as measured: its rows are not rewritten to `Carried`):

| Prior ID | Tier | Now | Reason |
|---|---|---|---|
| R1 | 🔴 | R1 | fixed on main before this loop |
| R2 | 🔴 | R2 | known defect D2, fixed here |
| R3 | 🔴 | R3 | known defect D4, fixed here |
| A1 | 🟡 | A1 | still open at 7a8be113 in part |
| A2 | 🟡 | A2 | still open at 7a8be113 |
| A3 | 🟡 | A3 | still open at 7a8be113 |
| A4 | 🟡 | A4 | still open at 7a8be113 in part |
| A5 | 🟡 | A5 | still open at 7a8be113 in part |
| A6 | 🟡 | A6 | fixed on main before this loop |
| A7 | 🟡 | A7 | closed with R1 |
| A8 | 🟡 | A8 | still open at 7a8be113 |
| A9 | 🟡 | A9 | still open at 7a8be113 |
| A10 | 🟡 | A10 | still open at 7a8be113 |
| A11 | 🟡 | A11 | a commit message |
| A12 | 🟡 | A12 | still true at 7a8be113 |

---

## 🔴 Must Fix

Issues that must be resolved before merge. Draft cannot pass review with any red items
unresolved.

| # | Finding | Domain | Severity | Source | Location | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|---|---|
| R1 | `run_answer` turned errexit back on after the `answer` subshell, so on the "the board stopped" path the whole `answer-file` run ended: later lines never ran, no footer, and an earlier exit 3 came out as 1 | Correctness | Incorrect (high confidence), behavioral | Carried R1 (fact-check, three runs, executed; security, api-consistency, architecture) | `scripts/lib/board-answer.sh` (`run_answer`) | for-author | — | ✅ Fixed on main before this loop: 693117be in the unit, then 777d4e0e (dcb63ad5); the cases "answer-file: a line the board stops on unexpectedly ..." and "answer: a stop with status 1 that is no refusal ..." pass at 7a8be113 |
| R2 | D2: an entry line whose last column has no blank and no colon was read as an unanswered entry and skipped with nothing printed; `run-the-paste[2]` beside one good line exited 0 | Correctness | Incorrect (high confidence), behavioral | Carried R2 (fact-check, one run of three, executed); the measurement's fresh single reviewer | `scripts/lib/board-answer-file.sh` (`entry_line`) | for-author | — | ✅ Fixed 8ff0974f: unanswered only when the column is a slug by `questions.sh check`'s class; test 7478f401 (failed before the fix) |
| R3 | D4: a line break in a repo's `core.worktree` reached the listing through the `weekly` line's `$TOP`; the text after it printed as an entry line, and `answer-file` on the saved listing wrote it to that repo's main as the owner's answer | Security | Incorrect (high confidence), behavioral | Carried R3 (the measurement's Stage 2.5, executed, on a candidate the security critic had partly traced) | `scripts/lib/board-collect.sh` (`rec`, `collect_repo`) | for-author | — | ✅ Fixed 8ff0974f: `rec` writes no record holding a line break; an unreadable record takes its place and the project counts as unreadable; test 7478f401 |
| R4 | D3: a line starting `==` that is no valid header printed `IGNORED LINE` but left the project above it in force, so the answers below it were written to that project | Correctness | major (the single reviewer's scale), behavioral | Added per the brief: the measurement's fresh single reviewer, reproduced (probe G3, `runs/review-arms/q377-2026-11-25/grading/`); no skill agent found it | `scripts/lib/board-answer-file.sh` (`answer_file`) | for-author | — | ✅ Fixed 8ff0974f: such a line clears the project until a good header; test 7478f401 |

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
| A1 | `answer_file` points the global `TMP` at one directory per line, and the EXIT trap read `TMP`, so an exit while a line ran left the run's temp directory, with copies of earlier repos' questions files, behind | Architecture | Coupling | Carried A1 (architecture, security; fact-check r1, r3) | for-author | — | ✅ Fixed 0a8fb381 | The trap removes `RUN_TMP`, set once. New case "answer-file: an exit while one line's answer runs ..."; it fails with the old trap. dcb63ad5 had covered only a failed `mkdir`. |
| A2 | The listing's format is printed in one place (`render_text`, the footer) and parsed by hand-written patterns in another (`board_line`, `entry_line`), against S3's one source per grammar; the prefix patterns are wider than what the board prints, so an owner-typed line starting `feedback`, `weekly`, `UNREADABLE`, `REGISTRY LINE` or `To answer:` is skipped silently. Convergence: architecture (both passes) | Architecture | Coupling | Carried A2; P1 architecture-review finding 3 | for-author | — | Acknowledged | Tied by a test and a comment, not merged into one table (0a8fb381): the new case "answer-file: every line the listing and the page's run print is skipped when read back ..." renders every line kind and reads it back, and `render_text`'s comment names `board-answer-file.sh` as its reader. Revisit trigger: `render_text` or the footer gains or rewords a line kind (that case then fails), or an owner reports an answer skipped because it began with one of those words. Override-log row 2026-11-26. For the dev cycle: one table for both files. |
| A3 | "`--dry-run` runs every check" (guide, the comment at the dry-run exit, a test name): it runs the checks before the first write; the checks on the new commit and the compare-and-swap never run, so a `WOULD WRITE` can still end `NOT WRITTEN` | Docs | Mostly accurate | Carried A3 (fact-check r1, r2, r3; security) | for-author | — | ✅ Fixed 0a8fb381 | Guide bullet, the comment in `answer`, and the case renamed "... runs every check before the first write ...". |
| A4 | The guide's "Each answer goes through `answer` itself" and the lib header's "This file only parses": a line answered twice never reaches `answer` and has no run-log line; the file also refuses duplicates, counts and writes the run-log line | Docs | Mostly accurate | Carried A4 (fact-check r1, r2, r3; api-consistency) | for-author | — | ✅ Fixed 0a8fb381 | Lib header and guide bullet reworded. The paste line on the duplicate's refusal was fixed before the unit merged. |
| A5 | Two header blocks described the code before the unit: `scripts/board.sh`'s exit-2 list left out the unreadable answers file; `scripts/lib/board-answer.sh` said board.sh runs `answer` in a subshell and maps its exit, which `run_answer` does. Convergence: P1 fact-check claim 22 (Stale) and claim 15's caveat; P1 architecture-review finding 6 | Docs | Stale | Carried A5; P1 fact-check | for-author | — | ✅ Fixed 0a8fb381 | Both headers. "exit 3 is answer only" was fixed before the unit merged. |
| A6 | The `answer-file` research record's Verification line pointed to a commit log that records no test run | Docs | Incorrect (high confidence), doc only | Carried A6 (fact-check r1, r2, r3) | for-author | — | ✅ Fixed on main before this loop | The unit's loop rewrote the section before the merge (`docs/working/research-2026-11-24-board-answer-file.md`, "Verification", read at 7a8be113). |
| A7 | Sentences R1 made false (the record's "the loop can call it under `set +e`", the guide's "`3` ... whatever else happened", the comment "The most severe code wins") | Docs | Incorrect (high confidence), doc only | Carried A7 | for-author | — | ✅ Fixed on main before this loop | True again since R1's fix (693117be, 777d4e0e). |
| A8 | `entry_line`'s comment said it returns 1 for "an entry with no `: TEXT`"; `slug:` with nothing after it returns 0 and is refused as an empty answer | Docs | Mostly accurate | Carried A8 (fact-check r2, r3) | for-author | — | ✅ Fixed 8ff0974f | The comment now says what each return means. |
| A9 | The guide gave the footer as "`I ignored lines`"; the code prints `1 ignored line` for one | Docs | Mostly accurate | Carried A9 (fact-check r3) | for-author | — | ✅ Fixed 0a8fb381 | Guide. |
| A10 | The test name "... refuses the listing and the answer ..." left out the `answer-file` mode the case checks | Tests | Mostly accurate | Carried A10 (fact-check r2) | for-author | — | ✅ Fixed 0a8fb381 | Renamed: "... the listing, the answer, an answers file and the page ...". |
| A11 | Commit 54b7b020's message says "any other line prints IGNORED LINE N", "Exit 3 > 1 > 0" and "stop after every check"; R1, R2 and A3 show where each fell short | Docs | Incorrect and Mostly accurate, on a commit message | Carried A11 | for-author | — | Accepted-immutable | [auto: code-review] commit 54b7b020's message cannot be edited; this row and the carried rubric are the record (the measurement wrote no override-log row; one is added 2026-11-26). |
| A12 | A critic's endorsement, refuted: per-answer cost does grow with the loop. Each written answer adds loose git objects, and `gitdir_link` forks one `realpath` per `objects/??` directory: 11 ms with none, 274 ms with 256, where it stops | Performance | Incorrect (high confidence), a critic's claim | Carried A12 (the measurement's Stage 2.5, executed) | for-author | — | Acknowledged | No repo text carries the refuted claim, and the cost is bounded at about a quarter of a second an answer. Revisit trigger: an `answer-file` run of 20 answers takes over 10 seconds, or `gitdir_link`'s path list grows past `objects/??`. Override-log row 2026-11-26. |
| A13 | A read that stops before its first record printed its `UNREADABLE` line under the project above, with no head, and gave the page a card with no path; the comment on `render_text` said such a read "prints nothing". Convergence: fact-check + api-consistency + architecture, with executed evidence | Correctness | Incorrect (high confidence), a comment; Inconsistent; Minor | P1 fact-check claim 18 (executed); P1 api-consistency-reviewer finding 1 (ran it); P1 architecture-review finding 4 | for-author | — | ✅ Fixed 0a8fb381 | The loop writes the head record before the read starts; the comment says so. The case "a read that stops part way ..." gains a stop at once. Old behaviour (the code before the split did the same), reachable only if `mkdir` or the first write fails. |
| A14 | The Trust paragraph and the guide: "every git call runs under the lib's git_harden" and "everything printed passes through the lib's scrub". Two git calls run before `git_harden` (from `/`, on purpose), and the refusals before `scrub_reexec` are not scrubbed (they hold only the script's paths and the owner's arguments) | Docs | Mostly accurate | P1 fact-check claim 16 | for-author | — | ✅ Fixed 0a8fb381 | `scripts/board.sh` header and the guide's "Host only" paragraph. |
| A15 | A status of 3 from the per-repo read was taken as "the reason is recorded": a bare command failing with 3 under errexit left the project's head with no reason under it (counted, exit 1, but nothing named: H2). Lifted from Low and advisory by the executable-defect channel: the triage's probe (the stop case with `return 3`) printed no `UNREADABLE` line; re-run here as a mutant of the new case, which fails without the fix | Correctness | Low (security); confirmed defect (tech-debt-triage, executed) | P1 security-reviewer finding 1 (ran it); P1 tech-debt-triage item 1 (ran it); P1 fact-check claim 35's caveat. Executable-defect channel | for-author | — | ✅ Fixed 0a8fb381 | 3 counts as recorded only when the last record is an unreadable one; otherwise the stop line is appended. No shipped command exits 3 today. |
| A16 | The record format has two readers that refuse different things: the page checks field counts, the final NUL and the type; `render_text` checked only the type, and said so on stderr with a temp path. A short `main` record printed `main DATE · 2026 open watches`. Convergence: architecture (both passes) + api-consistency | Architecture | Coupling; Minor (api-consistency) | P1 architecture-review finding 1 (ran both readers); P1 api-consistency-reviewer finding 2; P2 architecture-review F5 | for-author | — | ✅ Fixed 0a8fb381 | `render_text` refuses a main or entry record of the wrong shape, a last record cut short and an unknown type, each as an `UNREADABLE` line in the project's block. The case "html: a render or write that fails ..." checks the listing for all four. Not reachable today: only `rec` writes records. |
| A17 | Whether a feedback or weekly line is an alarm was not in its record: the collector knew (a return code, `$TMP/N.bad`), and the page guessed again from the opening words of the text, which three files word (`board-collect.sh`, `harness-feedback.py`). A reworded alarm would exit 1 in the listing and show as a plain line on the page. Convergence: architecture (both passes) + api-consistency + tech-debt-triage (both passes, one with a probe) | Architecture | Coupling | P1 architecture-review finding 2; P2 architecture-review F1; P1 api-consistency-reviewer finding 3; tech-debt-triage (P1 item 2, P2 item 1) | for-author | — | ✅ Fixed 0a8fb381 | A failed line is recorded as an `unreadable` record, which both renderers already treat as an alarm; the page's prefix match is gone. The listing's bytes are unchanged. Checked by the read-back case (a `weekly UNREADABLE` line is an alarm on the page, a `feedback:` line is not). |
| A18 | The guide: the page "never shows anything the listing does not". It adds each entry's `Opened:` date and age, and cuts long fields at a different byte | Docs | Mostly accurate | P2 fact-check claim 1 (executed) | for-author | — | ✅ Fixed 0a8fb381 | Guide sentence. |
| A19 | `opened_of`'s comment: "empty for an entry not in that file (a watch)". A watch never reaches `opened_of` | Docs | Mostly accurate | P2 fact-check claim 2 | for-author | — | ✅ Fixed 0a8fb381 | Comment. |
| A20 | The test name "weekly: unpinned, today is the local date" claimed more than the case checked: a board that took the UTC date passed it | Tests | Mostly accurate | P2 fact-check claim 3 | for-author | — | ✅ Fixed 0a8fb381 | The case now runs in a zone whose date differs from UTC's, with an edition for each date; a UTC mutant fails it. |
| A21 | `board.sh html` replaced any existing file at `OUT` with the page. `html my-answers.txt`, typed for `answer-file my-answers.txt`, turned the owner's answers file into HTML, mode 0600, even at exit 1 with no project read | Security | Medium | P2 security-reviewer finding 1 (ran it) | for-author | — | ✅ Fixed 0a8fb381 | A file at `OUT` is replaced only when it holds the page's `generator` line; any other file is left as it is (`the page was not written ... not a page board.sh html wrote`, exit 1). A symlink is still replaced. New case "html: a file at OUT that is no page ...". The check is in `board-html.py`, where the mark is, so the refusal comes after the listing, not before any read. |
| A22 | A relative `BOARD_HTML` or `OUT` is taken from the caller's directory; a relative `BOARD_REGISTRY` was read after `cd /`, so `BOARD_REGISTRY=reg` refused a file that was there | API | Inconsistent | P2 api-consistency-reviewer finding 1 (ran it) | for-author | — | ✅ Fixed 0a8fb381 | The registry's path is made absolute before the `cd`. Guide. Checked in the new html case. |
| A23 | The page keeps its own copy of the scrub's drop set and line cut (code points in Python, bytes in Perl), held in step only by a comment on one side; no test compared them. Convergence: architecture + tech-debt-triage; the fact-check's one-off comparison found them equal | Architecture | Coupling | P2 architecture-review F2; P2 tech-debt-triage item 2 | for-author | — | ✅ Fixed 0a8fb381 | New case "the page drops the characters the listing's scrub drops ...": 190 lines, one code point each, through both, compared byte for byte, and the line cut on 4,097 bytes; a mutant of the page's set fails it. The scrub's own comment gets no pointer back: `scripts/lib/dev-cycle-read.sh` is another loop's file. For the dev cycle. |
| A24 | Two dated research records are stale against main: the split's lists the entry record as `entry ID ROUTE SLUG` (it gained `OPENED` with the page); the weekly unit's says "four new cases ... 38/38" (review round 1 added a fifth) | Docs | Stale | P1 fact-check claim 4; P2 fact-check claim 4 | for-orchestrator-synthesis | — | Won't-Fix | Each is the record of its unit as merged and was true on its day; the live sources (the collector's header, the suite) are right, and another unit's dated record is not rewritten from here. Override-log row 2026-11-26. |
| A25 | Commit 06cfbfc5's message gives `scripts/board.sh` 159 lines; it had 160 | Docs | Mostly accurate, on a commit message | P1 fact-check claim 2 (executed) | for-orchestrator-synthesis | — | Accepted-immutable | [auto: code-review] commit 06cfbfc5's message cannot be edited; override-log row 2026-11-26. |

---

## 🟢 Consider

Advisory findings from contextual critics, single-critic suggestions, and improvement
opportunities. Not required to pass review.

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | Each answered line gets its own temp directory with a full copy of the project's questions docs, removed only at exit | Carried C1 (performance) | Low | for-author | — | Won't-Fix: each write moves main, so each line re-reads; A1's fix makes the removal certain. Override-log row |
| C2 | Each answered line re-reads and re-checks its project's doc set, and the registry is scanned twice a line | Carried C2 (performance) | Informational | for-orchestrator-synthesis | — | Won't-Fix: required, as the critic said. Override-log row |
| C3 | `--dry-run` is accepted only as the last argument and has no `-n` | Carried C3 (api-consistency) | Minor | for-author | — | Won't-Fix: the board has no flag parser; one fixed form. Override-log row |
| C4 | "Answers file" also names the owner's `docs/human-author/answers-NAME` files | Carried C4 (api-consistency) | Minor | for-author | — | Won't-Fix: the guide's section title and the usage line make the sense plain. Override-log row |
| C5 | On `--dry-run`, a refused line still prints "Paste this into that repo's session instead" | Carried C5 (api-consistency) | Informational | for-author | — | Won't-Fix: the refusal is `answer`'s own, unchanged by the mode (S3). Override-log row |
| C6 | The write core branches on flags only one caller sets (`DRY`, `WANT_SLUG`) | Carried C6 (architecture) | Minor | for-author | — | Won't-Fix: two flags, both reset by `board.sh` before use. Override-log row |
| C7 | The three files share about fifteen globals and the new lib's header lists two | Carried C7 (architecture); P1 architecture-review finding 6 | Informational; Minor | for-author | — | Fixed 0a8fb381: each lib's header lists what it reads from `board.sh` |
| C8 | No test covered either "the board stopped" branch | Carried C8 | — | for-author | — | Fixed on main before this loop (693117be, 3caf60e9) |
| C9 | Two registry lines that reach one repo are not seen as a duplicate: the first is written, the second refused as already answered | Carried C9 (security, read) | Informational | for-orchestrator-synthesis | — | Won't-Fix: the second refusal is printed with its reason. Override-log row |
| C10 | The record's `Branch:` line could not be checked in the measurement's clone | Carried C10 | Unverifiable | for-orchestrator-synthesis | — | Won't-Fix: an effect of the measurement's clone; the branch merged at 33abb585. Override-log row |
| C11 | The split's research record: "113 calls matching" cannot be re-counted; no call log is committed | P1 fact-check claim 9 | Unverifiable | for-orchestrator-synthesis | — | Won't-Fix: history; the fact-check's own comparison reached the same result. Override-log row |
| C12 | The no-network guard grepped the bash files but not `scripts/lib/board-html.py`, and misses quoted or indirect names | P1 security-reviewer finding 2; P1 fact-check escalation | Informational | for-author | — | Fixed 0a8fb381: the case also greps the renderer for modules that open a socket or run a command. Quoted names in bash: not taken; the PATH shims with their sentinel are the real guard |
| C13 | Counts cross the per-repo subshell in side files no comment listed; `N.count` repeats the `end` record | P1 architecture-review finding 5; P1 api-consistency-reviewer finding 3 | Minor; Informational | for-author | — | Fixed 0a8fb381: the collector's header lists the three files. The repeat stays (the listing totals from the file, the page from the record) |
| C14 | `trim` lives in the reading half and the write half uses it; the run-log path is written in two files | P1 architecture-review finding 7 | Informational | for-orchestrator-synthesis | — | Won't-Fix: no behaviour depends on it. Override-log row |
| C15 | A project's head now prints only after its whole read, not before it | P1 performance-reviewer finding 1 | Informational | for-orchestrator-synthesis | — | Won't-Fix: about 0.16 s a repo; records before rendering is the split's design. Override-log row |
| C16 | `wt_scan` is a hand-kept copy of the worktree scan in `land` (`scripts/build-loop.sh`); nothing compares them | P1 tech-debt-triage item 3; P1 fact-check claim 25 (they match today) | advisory | for-author | — | Deferred: the other copy is gate code in another loop's file. Revisit trigger: a commit that touches `land`'s scan. Override-log row. For the dev cycle |
| C17 | `behind` reads `answer`'s locals through bash's dynamic scope | P1 tech-debt-triage item 4 | advisory | for-author | — | Won't-Fix: its two callers are inside `answer`. Override-log row |
| C18 | The registry's line grammar is written in three readers | P1 tech-debt-triage item 5 | advisory | for-author | — | Won't-Fix: one `trim` and one comment rule; harmless differences. Override-log row |
| C19 | An exception in the renderer outside the three it handles would exit 1 through a traceback, its last line shown with no `board-html:` prefix | P2 fact-check claim 5 (no input found that raises one); security and api-consistency: fail closed | Unverifiable | for-orchestrator-synthesis | — | Won't-Fix: exit 1, the old page kept, the exception named. Override-log row |
| C20 | If `date` cannot run for the newest edition, the weekly walk skips it and shows an older one with exit 0 | P2 security-reviewer finding 2 (read) | Informational | for-author | — | Deferred: `realday` is another loop's file. Revisit trigger: a weekly line that names an older edition while a newer real one is on main. Override-log row. For the dev cycle |
| C21 | `html` took any second argument as the page's path: `--help`, `--dry-run`, `-` | P2 api-consistency-reviewer finding 2 (ran it) | Minor | for-author | — | Fixed 0a8fb381: an `OUT` starting with `-` is refused, exit 2 |
| C22 | The run log does not tell an `html` run, or a page not written, from a listing | P2 api-consistency-reviewer finding 3 | Informational | for-author | — | Won't-Fix: the page's failure is printed and sets the exit. Override-log row |
| C23 | The page highlights the exit-neutral "feedback not compared" note but not the exit-neutral weekly skip note | P2 api-consistency-reviewer finding 4 | Informational | for-author | — | Won't-Fix: documented in the guide. Override-log row |
| C24 | One `weekly UNREADABLE` line mixes a repo-relative path with an absolute one | P2 api-consistency-reviewer finding 5 | Informational | for-orchestrator-synthesis | — | Won't-Fix: each form follows its own precedent. Override-log row |
| C25 | The page gets the weekly link by parsing the printed line with a regex; only the link with no skip note is tested | P2 architecture-review F3 | Minor | for-author | — | Deferred. Revisit trigger: the weekly line's wording changes. Override-log row |
| C26 | `template()` prints the listing's entry-line format a third time (Python pads by characters, bash by bytes; routes are ASCII by `questions.sh check`) | P2 architecture-review F4; P2 tech-debt-triage item 3; P2 fact-check claim 17's caveat (api-consistency: cannot happen) | Minor | for-author | — | Won't-Fix: a byte-for-byte case holds the pair. Override-log row |
| C27 | No case pinned `opened_of`'s "an awk failure stops the read"; the board relies on the third line of `ANSWER_AWK`'s output, which the lib does not document | P2 architecture-review F6; P2 tech-debt-triage item 4; P2 fact-check escalation | Minor | for-author | — | Fixed 0a8fb381: new case "an Opened: date that cannot be read stops the project's read ..." (fails without the `return 1`). The lib's comment is another loop's |
| C28 | The column rule is stated in code, in the page's footer and in the guide; 7 is a bare literal | P2 architecture-review F7 | Informational | for-author | — | Won't-Fix: code and footer sit in one file and a case checks the boundary. Override-log row |
| C29 | `opened_of` re-parses the live questions file once per shown entry, in the listing too, for a date `check_answer` has just parsed: about 7 ms an entry on a 1.1 MB file | P2 performance-reviewer finding 1 (measured); P1 performance-reviewer's note | Low | for-orchestrator-synthesis | — | Deferred: the cheap fix is in `check_answer` (another loop's file). Revisit trigger: a registered repo's live questions file passes 1 MB with over 40 open entries. Override-log row. For the dev cycle (with `check_answer`'s own cost, about 7.5 s of an 11.8 s run at that size) |
| C30 | The tests copy the list of board libs by hand (seven times at 7a8be113) | P2 tech-debt-triage item 5 | advisory | for-author | — | Deferred. Revisit trigger: the next file added beside `board.sh`. Override-log row |
| C31 | A long registry note at the top of the page (outside any card) made the whole page scroll sideways on a phone; no fallback for `overflow-wrap:anywhere` on older Safari | ui-visual-review findings 1 (Major) and 4 (Minor); from the CSS and generated markup, no browser | Major; Minor | for-author | — | Fixed 0a8fb381: the wrap rule is on `body`, with `word-break:break-word` beside it |
| C32 | The page has no `main` landmark and its column sections have no accessible name | ui-visual-review finding 2 | Minor | for-author | — | Fixed 0a8fb381 in part: `<main>`. The sections stay unnamed (the heading outline is sound). Override-log row for that part |
| C33 | The scrollable answers block cannot be focused, so a keyboard user of Safari cannot scroll it | ui-visual-review finding 3 (Medium confidence) | Minor | for-author | — | Won't-Fix: the block's lines are under 80 columns unless a path is long. Override-log row |
| C34 | New with the D2 fix: text typed straight onto a slug that leaves it a slug (`run-the-paste2`, no colon) still reads as an entry left unanswered | this loop's author (the guide says so) | — | for-author | — | Deferred: closing it needs the entry's slug from main at parse time. Revisit trigger: an owner reports an answer the footer did not count. Override-log row. For the dev cycle |
| C35 | New with the D4 fix: with a harness repo registered, the feedback line of a repo whose top-level path holds a line break is cut at the break (one line, no forged line; the ingest path it names is wrong) | this loop's author | — | for-author | — | Won't-Fix: needs a planted git setting (constraint S1), and `ingest` refuses the path. Override-log row |

---

## ↩️ Considered Overrides

Rows of `docs/reviews/override-log.md` that name the board (searched by `board`; the log is over 900 lines and was not read row by row).

| Override (PR ref / Date) | Prior finding | Original → Override | Reason | This run's treatment |
|---|---|---|---|---|
| `fix/board-answer-paste-on-early-stop` / 2026-11-25 | `scrub_reexec`'s stderr filter failing sets the exit under pipefail (`scripts/lib/dev-cycle-read.sh:145`) | 🟡 Must-Address → Defer | pre-existing, in the shared reader; TODO in `board-answer.sh` | Inherited; not re-flagged by any agent. |
| `fix/board-answer-paste-on-early-stop` / 2026-11-25 | A signal between `git update-ref` and the marker reports a written answer as NOT WRITTEN | 🟢 Consider → Defer | needs the new commit's hash outside the subshell | Inherited; not re-flagged. |
| `fix/board-answer-paste-on-early-stop` / 2026-11-25 | The security critic's "only three exits after the move" endorsement, refuted in part | 🟡 Must-Address → Won't-Fix | no repo text carries the claim | Inherited; not re-flagged. |
| `fix/board-answer-paste-on-early-stop` / 2026-11-25 | The rubric's account of what agents returned is Unverifiable | 🟢 Consider → Won't-Fix | reports come back as messages; the rubric is the record | Inherited: it applies to this rubric too. |

---

## ✅ Confirmed Good

Patterns, implementations, or claims confirmed correct by fact-check and/or critics.
Every row carries `Evidence` and has passed the Confirmed-Good cross-check.

| Item | Verdict | Evidence | Source | Legibility-target |
|---|---|---|---|---|
| The split changed no behaviour: the board before the split (7df8055c^1), at it (7df8055c) and at 7a8be113 print the same bytes and exit the same for the listing, 11 refused answers and one in-place write on the checker's fixtures. Scope as stated by the verdict: not a write with main checked out nowhere, not concurrency | ✅ Confirmed | `scripts/board.sh:171` — "set +e; ( set -e; collect_repo "$n" "$line" ); rc=$?; set -e" (at 7a8be113); P1 FC claim 1 (executed) | P1 fact-check | for-orchestrator-synthesis |
| Each case the split added fails under a mutation of the behaviour it names (five mutants) | ✅ Confirmed | `test/scripts/board.bats:201` — "a read that stops part way shows the project's head and the stop" (at 7a8be113); P1 FC claims 36 to 39 (executed) | P1 fact-check | for-orchestrator-synthesis |
| A record string that reached the page in the checker's run (`<`, `&`, quotes, a `"><script>` weekly path, a `javascript:` look-alike, invalid UTF-8, a tab, a newline, a 5,000-byte slug) was escaped once at each of the eleven sinks it enumerated | ✅ Confirmed | `scripts/lib/board-html.py:63` — "return html.escape(DROP.sub("", cut(s)), quote=True)" (at 7a8be113); P2 FC claim 9 (executed; enumeration: h3, path, alarms, main, lines, href, li, template, notes, COUNTS, TODAY) | P2 fact-check | for-orchestrator-synthesis |
| The weekly walk shows the latest real edition on or before today, skips and names future ones, and never an older one in place of a latest that is not a file (seven cases, two mutants) | ✅ Confirmed | `scripts/lib/board-collect.sh:138` — "if [[ "$x" > "$TODAY" ]]; then k=$((k + 1))" (at 7a8be113); P2 FC claim 29 (executed) | P2 fact-check | for-orchestrator-synthesis |

The critics' routed endorsement claims (five from the two security reviews, four from performance and API consistency) are **pending execution verification**: Stage 2.5 does not run on a loop pass. The final pass runs it.

---

## ⚠️ Unverified Findings

All findings' evidence resolved. (The orchestrator read each red and amber finding's quoted lines in the tree at 7a8be113 while fixing it; green rows were checked where a fix was made.)

---

## ⏭️ Skipped Core Critics

All core critics ran; no skips applied.

---

## 🧩 Composition check

| Cluster | File / lines | Fragments | Disposition |
|---|---|---|---|
| 1 | `scripts/board.sh:127`, `:171-173`; `scripts/lib/board-collect.sh:151-152` (at 7a8be113) | P1 FC claim 18; P1 api 1; P1 architecture 4; P1 security 1; P1 debt 1 | distinct defects: two mechanisms (a stop before the head; a status trusted as a record), each stated in full by its fragments (A13, A15) |
| 2 | `scripts/lib/board-html.py:110-113`; `scripts/lib/board-collect.sh:182-183` | P1 architecture 2; P2 architecture F1; P1 api 3; P1 debt 2; P2 debt 1 | distinct defects: one statement, made by all five (A17) |
| 3 | `scripts/board.sh:132-144`; `scripts/lib/board-html.py:47-49`, `:66-80` | P1 architecture 1; P1 api 2; P2 architecture F5 | distinct defects: one statement, made by all three (A16) |
| 4 | `scripts/lib/board-html.py:30-35` | P2 architecture F2; P2 debt 2; P2 FC claims 10, 11 | distinct defects: one statement (A23); the fact-check's verified equality is the same fact from the other side |
| 5 | `scripts/board.sh:93-95` | P2 security 1; P2 api 1; P2 api 2 | distinct defects: three different rules about `OUT` and the registry path, each with its own fix (A21, A22, C21) |

---

To pass review: all 🔴 items must be resolved. All 🟡 items must be either fixed or
carry a qualifying author note (a discoverable TODO or a concrete revisit trigger; see
"Qualifying author note" in `skills/code-review/references/rubric.md`). 🟢 items are optional.
