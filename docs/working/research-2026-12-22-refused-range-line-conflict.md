- **Goal**: When an answers-file range line that the reader refuses gives another option than an entry's recorded one, `check_answer` stops with a `skip` that says so.
- **Problem framing**: A refused range line is read as prose against an answered entry, and prose never changes a recorded option, so an owner's retraction is dropped in silence. Considered and discarded: "the reader should take range lines with text after the option", which the brief puts out of scope and which would lose the exception that text may hold.
- **Project state**: This branch changes the answer reader and corrects decision-log row 76 · standalone · not blocked (cite: docs/working/briefs/2026-12-22-refused-range-line-conflict.md)
- **Task status**: complete

## What exists

- `ANSWERS_FILE_AWK` (`scripts/lib/dev-cycle-read.sh`) turns each range line `Q-A..B: TEXT` into a row with a RESULT: `order`, `wide`, `unrecognized`, `noted`, or a plain option. `answers_index` turns a plain one into `undated` when git blame cannot date it. [observed]
- `check_answer` walks the rows. For an open entry a refused range is a skip (row 23). For an answered one it was set to `unrecognized` with no option kept, so only a disagreement with another file line (row 17) or a cited closing line (row 20) could make it loud. This is the root cause: the option was thrown away (in the awk, or in `answers_index` for an undated line) before `check_answer` could compare it. [observed]
- Single lines already have the two rules this one joins: row 19 (a line's option against the recorded one) and row 18 (a bare line's next line, which can only refuse). [observed]

## Invariants

- A refused range line never answers an open entry (row 23) and never answers anything: the new reading only turns `keep`, `drop` or `done` into `skip`, or rewords a skip (one that row 17, 18 or 20 printed). [observed: the new branch only prints a skip]
- `keep ID` whole is what `approval()`, `ges_baseline` and the rest compare; no printed shape was added, only a new `skip ID: ...` text. [observed]
- A plain range that does not reach an entry is no line for it (row 24). The review changed one edge of that: a questions file that cannot be read at that commit, below.

## Prior art

Row 18's HINT field is the mechanism reused (S3, one mechanism per job): a range row now carries its own leading option there.

## Reproduction

A bats case, `--check-answer: a refused range line with another option than the recorded one is a skip...` in `test/scripts/dev-cycle.bats`. The old code was run by extracting `scripts/`, `test/`, `hooks/`, `skills/` and the docs they read from 0826f604 with `git archive` into a scratch directory, copying the three changed bats files over it, and running `bats -f` there. On the old code:

- `dev-cycle.bats`, the new case: fails at its first assertion; wants `skip Q-1: ... has drop (a range line that is followed by a line of text ...)`, gets `keep Q-1`.
- `build-loop-merge.bats`, `--merge --approved refuses an entry answered [1] that a refused range line...`: fails; the old gate printed `merged ...` and moved main, one commit after the owner's `Q-001..002: [2]`.
- `git-exec-state.bats`, the corpus case with its expectation changed to "refused": fails; the old code printed `baseline written: ...` with `--check-answer: keep Q-001`..

All three pass on the new code.

## Which refusals conflict (criterion 2)

"Readable" is the option rule's reading of the text after the colon: its leading option. "Reaches" is the span plus row 24's test, that the entry was in a questions file at the commit that last changed the line.

| Refused because | Option readable? | Reaches the entry? | Against another recorded option |
|---|---|---|---|
| text on the next line (`noted`) | yes, the option is plain | yes, if on main when the line last changed | skip |
| text after the option | yes, when the text starts with it (`[2], but not the last`) | same | skip |
| other text (prose, a `[4]`, nothing) | no | not asked | recorded answer stands |
| over 20 entries (`wide`) | yes, when its text starts with one | same; the span is what the owner wrote | skip |
| ends swapped (`order`) | yes, when its text starts with one | same, over the entries between the two numbers | skip |
| git blame cannot date the line (`undated`) | yes, the option is plain | unknown | skip, since it is not known to miss the entry (H2, a gate fails closed) |

If blame fails on a line refused for another cause, reach is unknown too: a skip that adds the missing date to the reason. The same holds when a questions file cannot be read at the commit that last changed the line (a fence left open there and repaired since, a heading there twice). The first version read that as "the entry was not there" and kept the old answer in silence (review pass 1, security finding 1, executed). `entry_at` now answers "cannot be told" as its own result. The same goes for a questions file, or a directory above it, that was a symlink there (review pass 2). A plain range line had the same hole against an answered entry; with another option than the recorded one it is now row 26's skip too. With the same option, or against an answer in prose, it stays no line for the entry, so it cannot back an entry closed from it (row 20): an unknown reach only ever refuses. The first fix let the same option back such a close, turning a skip on main into `keep` (review pass 2, security finding 1). An open entry still gets row 24's skip, which now names the unreadable file instead of a missing entry.

A refused range that does not reach the entry is treated as prose, as before, not as "no line at all": it can still disagree with another file line (row 17). Making it no line would have turned a skip into a `keep`, which this brief does not ask for.

An entry answered in prose (`unrecognized`, such as `seen`) holds no option, so nothing conflicts and its reading stays; it approves nothing. Row 18 has the same bound.

### Design choice 1: an inverted range (divergent design)

Constraints: H2 (fails closed and loudly), S3 (one rule per job), S1 (proportionate).

| Candidate | H2 | S3 | False skips |
|---|---|---|---|
| a. It names no entry: recorded answers stand | fails: a typed retraction is dropped in silence | differs from row 23, which names every entry between the ends | none |
| b. It names only its two ends | partly: the middle is silent | a third span rule | few |
| c. It names the entries between the ends, as row 23 does | holds | same rule | some, if a digit was lost (`Q-469..46`) |

(a) falls to the hard constraint; (c) dominates (b). Path A: (c). A false skip costs one look at a line that is wrong anyway.

### Design choice 2: must the line be later than the recorded answer? (divergent design)

The goal says "a later range line". Candidates: (a) ask nothing about time; (b) conflict only if main's entry already held its option at the commit that last changed the line; (c) compare the file's date with the answer's.

- (b) loses a retraction that reaches main before the cycle lands the close it retracts: the entry is still open at that commit, so the new `[2]` would be passed over in silence. That fails H2.
- (c) has day precision, and entries carry no answer date to compare. It cannot decide the same-day case, which is the common one.
- (a) is what row 19 does for a single line, so one rule holds for both. Its cost: when a range is refused while an entry is open, and the owner then answers `[1]` in session, the old line keeps the entry a skip until the owner edits or removes it. A plain `Q-001: [2]` has the same cost today.

Path A: (a). The cost is written in the table's "Known limits".

### One-line choices

- Order against row 17 (two file lines disagree): row 26 is checked first for its own line, so its skip names both options and the reason whichever line comes first. After row 17 it would depend on file order.
- Where the line is dated: in `check_answer`, only when the options differ. Dating every refused range in `answers_index` would add a git blame per such line to every listing.
- An entry closed from an answers file (criterion 4): both row 20 and row 26 can apply. Row 26 wins, as row 19 does over row 20, because it names both options; row 20 still answers when the refused line holds the same option. Tested in the new case's last block, also when the closing line cites the refused line itself.

## Callers (criterion 6)

| Caller | Effect of the new skip |
|---|---|
| `--approved` (`approval()`, `scripts/build-loop.sh`) | refuses, quoting the skip. Tested: main does not move; with the same option it merges |
| `--file-answered` (`file_cleared`) | accepts only an open entry's `OPTION ID from PATH:LINE`; the new skip needs an answered entry, so nothing changes. Its existing tests pass |
| `--git-exec-baseline` (`ges_baseline`) | `refuse baseline:` with the skip's text. The corpus case that held the old reading ("a refused range line with another option beside a recorded [1]") now expects a refusal |
| the board's listing (`board-collect.sh`) | an answered entry not yet archived shows as `UNREADABLE ID (check_answer: ...)` instead of being hidden as done |
| `board.sh answer` | refuses in the skip's words instead of "already ANSWERED". Its check after writing reads an entry that was open, where a refused range line had already refused. A plain one of unknown reach had not, if a prose line of the entry's own was read; the check then refuses and main does not move |
| the rubric gate (`rubric-check.sh`: a row closed by a question ID) | the row prints as `open` in the advisory `rubric` lines of `--check`, `--merge` and the digest's section 6b; no verdict changes |
| `approval-reask-scan.sh` | prints `cannot-tell` with the reason |
| the skill's step 7 (`dev-cycle.sh --check-answer`) | an answered blocked, stopped or merge entry is not acted on; the skip goes to the record and the final message |

The first, the third and the script half of the last have a new or changed test; the others already branch on `skip` and were checked by reading [observed].

Docs that recorded the old reading as right, changed: `docs/working/research-2026-12-07-git-exec-state-c2.md` (two places), `docs/working/research-2026-12-15-answers-file-range-line.md` and `docs/working/research-2026-12-15-git-exec-state-answer-filter.md` (one note each). Rubric row A32 and its override-log row are records of that review and stay as they are.

## Before and after on this repository (criterion 7)

Every ID in both questions files (458) through `--check-answer`, old code and new, on the same commit of main: the outputs are byte-identical (`cmp`). The only range line in the answers files is `Q-463..469: [1]`, which the reader takes. No answers file was edited.

## Timing (criterion 10)

`--check-answer` over the 7 live entries, five alternating runs each, load average about 36 on a shared machine: before 1.41 to 1.66 s wall (0.97 to 1.05 s user), after 1.40 to 1.52 s (0.93 to 1.05 s user). No measurable difference. (Timed at a6df247a. Since review pass 2, `entry_at` also runs up to two `git ls-tree` for each entry a range line does not reach.) Each contradicted entry and refused line costs one blame and one scan of the questions files, so several stale refused lines multiply. A review probe counted git processes instead: identical on old and new code for 10 open entries, with and without refused range lines. A git blame is added only for an answered entry that such a line contradicts.

## Decision-log row 76 (criterion 9)

Checked before the amendment: the five probe lines are in `docs/human-author/answers-12-15-26.txt`; watch Q-393 is `ANSWERED` with a correction that the name routes to Gradle's own portal; `git diff 34e17cbb^1 34e17cbb` shows the profile's comment reworded to say so. All three claims in the brief hold.

## Gotchas

Failure-pattern grep: FP-197, FP-200, FP-207, FP-208
- The grep was `answers-file|check_answer|range-line` over `docs/failure-patterns.md`. FP-200 (a page written over an answers file) does not bear on this.
- FP-197 (a typed answer dropped with nothing printed) is the same shape as this bug. This one is recorded as FP-216 (FP-214 until main, merged in on 2026-12-23, had taken that number; the review records of this branch still say FP-214).
- FP-207 (one entry's skip ended the board's whole listing): the board now prints a skip under its entry and goes on, so a new skip there is safe.
- FP-208 (a suffix parsed in two places): no printed shape was added here, so `answer_word` is untouched.
- `check_answer`'s row 18 test reads the same HINT field, so the refused-range branch clears it. Without that, a range that does not reach the entry would print row 18's text for a bare line.

## Plan and tests

1. Keep a range line's own option in HINT. 2. Compare it in the refused branch, dating the line there. 3. Table row 26, legend, limits. 4. Tests: the new `dev-cycle.bats` case, the `--approved` case, the corpus case. 5. `dev-cycle.sh` usage text, the skill's one sentence, row 76. About 125 lines added and 17 removed outside `docs/` before review; the review's fixes add about 75 more.

## For the dev cycle

- The roadmap item "a refused range line must not leave an old answer standing" is done by this branch, row 76 included. Watch Q-393 needs nothing more.
- Seen, not changed: a range line with nothing after its colon and the option on the next line (`Q-1..2:` then `[2]`) still leaves a recorded `[1]` standing, because the line itself holds no option (criterion 3). A single bare `Q-1:` line does refuse there (row 18). A roadmap candidate if the owner ever writes one; none exists today.
- A roadmap candidate, from review pass 1 (security finding 2, executed; the same on main): a line that only looks like a range (`Q-1...2: [2]`, `Q-1-2: [2]`, `Q-1..2 : [2]`) still leaves a recorded `[1]` standing in silence, because row 25 names it for open entries alone. A likely rule: skip an answered entry when the line's two numbers can be read, span it, and another option leads the text. The brief puts new range shapes out of scope. The table's known limits say it. If it is taken up, `Q-1..2: drop it` and `2 please` are the likeliest prose an owner would type (review pass 2, security finding 5).
- A range line's `[4]`, or `[1], except Q-2`, against a recorded `[1]` counts as prose, as criterion 3 asks; a single line reads the same way.
- It takes effect at the next image release, with the scripts and the skill.

## Files read

Last verified: 2026-12-22
scripts/lib/dev-cycle-read.sh
scripts/lib/git-exec-state.sh
scripts/lib/board-collect.sh
scripts/lib/board-answer.sh
scripts/lib/rubric-check.sh
scripts/build-loop.sh
scripts/dev-cycle.sh
scripts/approval-reask-scan.sh
skills/dev-cycle/SKILL.md
test/scripts/dev-cycle.bats
test/scripts/build-loop-merge.bats
test/scripts/build-loop-orchestrator.bats
test/scripts/git-exec-state.bats
devcontainer-config/egress/android.txt
docs/working/watching.md
docs/decisions/log.md
docs/human-author/answers-12-15-26.txt
