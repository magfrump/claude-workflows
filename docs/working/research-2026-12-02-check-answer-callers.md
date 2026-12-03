# Research: the board and rubric-check as check_answer's callers

Brief: `docs/working/briefs/2026-12-02-check-answer-callers.md` (unit B of `docs/working/research-2026-12-02-check-answer-follow-ups.md`, items 2 and 5).
Branch: fix/check-answer-callers, dispatched at 6064a14b. Policy: review (every changed script is under `scripts/lib/`, which `GATE_CODE` names).
Failure-pattern grep: FP-199, FP-201 (bind the C1 change, below); FP-175 (pipefail and here-strings in the board's reader, unchanged); no prior entry for a per-item refusal that ended a whole listing, or for a second parser of the answers-file suffix: new entries FP-207 and FP-208.

## What was read

At 6064a14b: the follow-ups research doc (items 2 and 5, unit B); `scripts/lib/board-collect.sh`, `board-answer.sh`, `rubric-check.sh`, `landings.sh`; `scripts/lib/dev-cycle-read.sh` (`ANSWERS_FILE_AWK`, `answers_index`, `answer_word`, `check_answer`); `scripts/board.sh` (the per-repo loop, `render_text`); `scripts/lib/board-html.py` (`project`, `card`); `scripts/lib/board-answer-file.sh` (`board_line` skips every line starting `UNREADABLE`); `test/scripts/board.bats`, `test/scripts/dev-cycle-landings.bats`; FP-199, FP-201; `docs/constraints.md`.

Facts that shaped the plan:

- `collect_repo` turned any non-answer `check_answer` line into one `unreadable` record and `return "$RECORDED"` (87), so the project's read ended there: none of its entries (nor its main, feedback or weekly lines) listed, since all are written after the loop. An `unreadable` record alone already makes the project count as unreadable (`render_text` sets `RT_BAD`; the page shows it among the card's alarms), so the alarm does not need the early return.
- Records are written in listing order, and both renderers accept an `unreadable` record anywhere; `board-answer-file.sh` skips any line starting `UNREADABLE` that holds no `==`, and `board.sh answer` calls `check_answer` itself and refuses a skip with its reason (`nope "${r#skip }"`).
- `answers_index` caches per `MAIN_SHA` in the calling shell (`ANS_FOR`); a `$(check_answer)` builds it in its subshell and loses it. `check_answer` already calls `answers_index || {...}`, so the function always runs with errexit off; a warm-up guarded by `|| :` runs it the same way. A failed build leaves `ANS_FOR` empty, so `check_answer` retries.
- `rubric_lines` runs under `build-loop.sh`'s `set -euo pipefail` and, from the digest, inside `$(...)` with errexit off (`landings.sh:91`); in both a warm-up in `rubric_lines` itself lands in the shell its `$(check_answer)` calls fork from.

## Design choices

C1, how a skipped entry shows (three options, divergent design): (a) the entry record as usual, then an `unreadable` record `UNREADABLE Q-NNN (check_answer: ...)` right after it; (b) a fifth field on the entry record carrying the reason; (c) a new record type for a skipped entry. (b) and (c) change both renderers, the record grammar both refuse by, and `board-answer-file.sh`'s line reader (S3, S8), and an entry line with text after its slug reads back as an `IGNORED LINE`. (a) changes the collector only: the alarm is the existing record type (not `RECORDED`'s 87, FP-201), the row is the line the board always prints, which every writer refuses through its own `check_answer` (FP-199), and the reason line is one `board-answer-file.sh` already skips once it holds no `==` (bypass family 4). Path A: (a). On the page the reason shows with the card's alarms, not under the row; the guide says so.

C1 scope note: an entry `questions.sh open` lists as ANSWERED but whose check is a skip (the unclosed-fence case) now lists too: a skip is never read as an answer, so hiding it would be a silent drop, the thing the old comment refused.

C5 (one line): compare `answer_word "$r" "$QID"` with `$r`; a changed line is an answers-file answer (no lib change, as the follow-ups doc said). The old glob `*" $QID from "*` also matched a skip whose text held that phrase: a file the reader refuses, named `answers- Q-001 from z.txt`, gave "already answered by the owner's answers file z.txt is not an allowed path form" (reproduced on the old code by the new case; FP-208).

Warm-up placement (one line each): both callers warm lazily, at their first `check_answer` (the board's collector at its first owner entry, after review pass 1 found the unconditional warm-up cost 35-250 ms for a project with none); `rubric_lines` warms lazily at its first uncached Q-ID, so a rubric with no Q-ID reference pays nothing (most `--check` runs).

G4 (one line): a bats case pins the existing post-write refusal; no code change.

## Pre-mortem (gate code: what a skipped row or a stale index could let the board or rubric-check misreport)

Bypass families, each with what holds it:

1. **A skipped row read as answerable.** The shown row is the line the board always prints; `board.sh answer` and `answer-file` run `check_answer` again and refuse a skip with its reason (new case: both refuse, main unmoved, no `IGNORED LINE`).
2. **A skipped row that hides the alarm.** The reason is an `unreadable` record, so `RT_BAD` and exit 1 hold, and the page shows it as an alarm (new case asserts the footer's `1 unreadable` and the page's alarm line).
3. **A stop mistaken for the recorded reason (FP-201).** The skip no longer returns `RECORDED`; a `check_answer` that fails (non-zero) still stops the read under errexit and is named by `board.sh`'s loop (existing case "a read that stops part way", unchanged and passing).
4. **A listing line read back as an entry (FP-199), or as a header.** The reason line starts `UNREADABLE`, which `board_line` skips; `rec` still refuses a line break in it. But `answer-file` reads a listing line that holds `==` and does not start `Q-` as a possible header and ignores the answers below it, and a refused answers-file name can put a run of `=` in the reason (found by review pass 1's security critic; pass 2's fact-check showed one substitution pass leaves `= ==` from `===`): the collector repeats the substitution until no `==` is left, pinned by a board.bats case with `===`.
5. **A stale index.** `answers_index` keys its cache on `MAIN_SHA` and rebuilds when it moves (the answer tool's post-check moves it); the warm-up adds no new cache, only fills the existing one earlier in the same shell, on the same `MAIN_SHA` the later calls use.
6. **A partial index after a failed warm-up.** `ANS_FOR` is set only at the end of a successful build, so a failure leaves it empty and each `check_answer` rebuilds; a second failure is its own skip, which leaves a rubric row open and lists the board's entry with its reason (new landings case: three listings of `docs/human-author/`, rows open, run goes on under errexit).
7. **The warm-up killing a gate run.** Guarded with `|| :` in both callers; the landings case runs `rubric_lines` under `set -euo pipefail` with the build failing.

## Measurements (S7)

Per-call time of `$(check_answer ID)` in one shell, over this repo's 20 newest question IDs at main 6064a14b (17 keep, 1 done, 2 open), load average about 6 on 16 cores: without the warm-up 4.99 s and 4.87 s (about 245 ms per ID); with `answers_index` called once first 0.94 s and 0.86 s (about 45 ms per ID), about 5.4x (the final review's replicates measured 3.9-4.8x at lower load, so the code says about 4-5x). Outputs byte-identical. The board's whole listing of this repo (4 owner entries open): 1.05-1.12 s before, 0.77-0.80 s after, three runs each, the same listing. rubric-check's per-call saving is the same mechanism; its run time depends on how many Q-IDs a rubric cites (usually none).

## Plan and verification

1. Tests first (red before the code): `board.bats` (a conflicted entry lists with its reason, others list, alarm kept, answer and answer-file refuse it; the unclosed-fence case updated to list every entry; the answer_word case; the G4 post-write refusal), `dev-cycle-landings.bats` (warm-up count and errexit failure). The answer_word case failed on the old `board-answer.sh`; the G4 case passed before any change (it pins existing behaviour).
2. Code: `board-collect.sh` (C1, warm-up), `board-answer.sh` (C5), `rubric-check.sh` (warm-up). Guide: `guides/cross-project-board.md`.
3. Checks: `board.bats`, `dev-cycle-landings.bats` and `build-loop-check.bats` (rubric-check's own cases) pass; shellcheck findings unchanged against the base; `scripts/hermeticity-lint --root .` passes. `scripts/confine-tests.sh --probe` exits 3: "confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run.", so the suites ran unconfined with the network tools stubbed (board.bats's shims) and the lint.

## Review record

Rubric: `docs/reviews/code-review-rubric-2026-12-02-fix-check-answer-callers.md`. Review reports were returned to this loop, not written to the repo; their findings are in the rubric.

- Pass 1 (loop pass, at 6df98930, full branch): fact-check k=1 opus (23 claims: 20 Verified, 2 Mostly accurate, 1 Unverifiable, 0 Incorrect; it re-ran both suites on HEAD and the new cases on the base code, and re-measured 4.4x and 5.3x); security, performance and api-consistency critics (opus). No red. Fixed in a58de9ce: the guide's footer clause and alarm catalogue (api), FP-208 and the guide's list of causes (fact-check), `==` in a reason line (security, executed probe), the lazy board warm-up (performance), the header wording and the 4x/5x comments. Deferred with notes below: the remaining per-call cost, the digest's per-landing build, the page template's missing reason line, raw C0 bytes in file names (pre-existing).
- Pass 2 (loop pass, delta 6df98930..79585a77): fact-check k=1 opus (17 claims: 2 Incorrect, 3 Mostly accurate, 1 Unverifiable). The behavioural Incorrect: one `${r//==/= =}` pass leaves `= ==` from `===`, so the `==` fix was incomplete (executed). The pass short-circuited (the critics were skipped; once per loop). Fixed in ca5ae56b: the substitution repeats until no `==` is left, the case uses `===`, the test comment names Q-003, the guide and bypass family 4 reworded.
- Pass 3 (loop pass, delta 79585a77..3141f434): fact-check k=1 (12 claims, 0 Incorrect; the loop ends within two passes and leaves no `==`, executed) and the three critics. No red; the guide's "read as a header" became "a possible header" (api, fact-check). The security critic found a sibling already on main (below).
- Pass 4 (meant as the final confirming pass, full branch 6064a14b...00dc3320, no `--loop-pass`): fact-check k=3 opus (45, 40 and 52 claims; 0 Incorrect, merged: 1 Stale, about 9 Mostly accurate, all wording) and the three critics (security: no issue from this branch; performance: three Informational, cold paths; api: two Minor guide items). Not clean, so fixed in the next commit (the rubric's A9-A15) and a new final pass follows. Commit messages 4211e68c, bdb010ee and a58de9ce keep their imprecise wording (only commits are added); the rubric records them.
- Pass 5 (meant as the final confirming pass, full branch 6064a14b...3ac3b17b): fact-check k=3 opus (34, 38 and 33 claims; 0 Incorrect, 0 Stale; Mostly accurate: the guide's new refusal bullet missed that a prose answers-file line does not refuse (3 of 3), and four wording items in the rubric and this record) and the three critics. Fixed in the next commit (the rubric's A16-A17).
- Pass 6 (meant as the final confirming pass, full branch 6064a14b...bf58c7e4): fact-check k=3 opus (30, 42 and 40 claims; 0 Incorrect; 1 Stale and about 6 Mostly accurate, all wording in the rubric, this record, the guide and one header comment). The critics were not run: the review-fix loop's hard cap of 3 iterations had been passed at pass 4 without the written decision it requires (passes 4-6 each ran as a final pass and each found wording only). Decision recorded now: escalate. The pass-6 wording is fixed in the next commit but not re-reviewed; the owner decides whether to merge on that or ask for another full pass (the marker's question).

## For the dev cycle

- Unit B is done on this branch; unit A (the contract table, the `isanswers` mode rule, the named file in a refused `--approved`) is still to brief, after Q-414's branch settles.
- Two failure-pattern entries added (FP-207, FP-208); the branch needs the owner's review anyway (policy review).
- Follow-ups from review, none blocking, none filed as questions (agent work for the roadmap if wanted):
  - A warm `check_answer` still costs about 30-65 ms per call, rising with load: for each of the two questions files a `git ls-tree`, a `git cat-file` and an awk pass, one of them over the 1.38 MB, ever-growing archive (performance pass 1). A per-`MAIN_SHA` cache of those reads is the fix if the board or digest gets slow; it belongs with unit A, which owns `check_answer`.
  - The digest calls `rubric_lines` in `$(...)` per landing, so the index is built once per landing whose rubric cites a Q-ID. Revisit if such landings become common.
  - The page's answers template (`scripts/lib/board-html.py` `template()`) lists a skipped entry with no reason line beside it; answer-file refuses it safely. Emitting the `UNREADABLE` line there would match the text listing.
  - `entry_why` scrubs only line breaks from a file name, so a name with control bytes prints raw in the terminal's skip text (pre-existing, and now once per entry).
  - The feedback and weekly lines hold the checkout's and the harness repo's paths; a path holding `==` makes answer-file end that project's answers before its entries (security pass 3, executed; fails closed with IGNORED lines and exit 1; on main before this branch). Fix: the same no-`==` rewrite for those lines in `collect_repo`, or a guide line.
  - `answers_index` does not test every step (for example its `<<<"$FILE_OUT"` reads), and it runs with errexit off; an untested failure could cache a partial index (security, final pass; pre-existing, not widened by the warm-ups). Test those reads and return 1.
