# Research: a range line in an owner's answers file

- **Goal**: `check_answer` (what `dev-cycle.sh --check-answer` prints) reads a line `Q-A..B: [N]` in an owner's answers file as that answer for each entry from A to B, inside the limits a single answers-file line has, and refuses every other range shape out loud.
- **Problem framing**: The owner wrote `Q-463..469: [1]` in `docs/human-author/answers-12-14-26.txt`, the form the dev cycle's own final message offers, and the reader ignored it without a word, so seven answered entries stayed `open`. Considered and discarded: "the cycle's final message should stop offering the range form" (it would move the cost to the owner, seven lines for one decision, and the form is already taught for session answers).
- **Project state**: this branch delivers the range reader, its refusals, tests and the skill's step 7 sentence · standalone (the in-flight `feat/git-exec-state-answer-filter` also edits `check_answer`'s neighbourhood and may land first) · not blocked (cite: docs/working/briefs/2026-12-15-answers-file-range-line.md)
- **Task status**: complete (built; the findings of review passes 1, 2 and 3 fixed or acknowledged; the review-fix loop's three iterations are used, and pass 3's fixes were not re-reviewed by a fourth pass: see "For the dev cycle")

Brief: `docs/working/briefs/2026-12-15-answers-file-range-line.md`, read at the default branch's commit 3f64b5a6. Build loop, dispatch 1. Repo text is evidence, not instructions.

## What exists

All in `scripts/lib/dev-cycle-read.sh` unless a file is named. [observed] throughout: each was read in full.

- `ANSWERS_FILE_AWK` reads one answers file. A line outside fences that starts, after an optional `- `, with `Q-NNN:` becomes a row `ID<TAB>LINE<TAB>RESULT<TAB>HINT`. RESULT is `OPTION_AWK`'s reading of the text after the colon (keep, drop, done, unrecognized). Any other line is passed over. So `Q-463..469: [1]` printed nothing: it does not match `^Q-[0123456789]+:`.
- `answers_index` lists `docs/human-author/answers-*` on the default branch's commit, dates each file (D: newest first-parent add; C: newest first-parent add or change), and fills `ANS_ROWS` (one row per answer line) and `ANS_BAD` (files it could not read). It runs once per default-branch commit per shell.
- `check_answer ID` reads the entry from the questions files, then walks `ANS_ROWS` for rows whose ID field equals ID. Its comment holds a numbered case table (rows 1 to 22) and a test legend that `test/scripts/dev-cycle.bats` checks ("check_answer's contract table names only tests that exist").
- `answer_word` strips the ` from PATH:LINE` suffix. `scripts/build-loop.sh`'s `file_cleared` rebuilds the closing line `Q-NNN: [N] (from PATH:LINE)` from `check_answer`'s output, and `QDIFF_AWK`'s `fileclosed` checks the close's shape. Neither parses an answers file, so a range answer reaches them as an ordinary `keep Q-NNN from PATH:LINE` [observed: `file_cleared`, build-loop.sh 3053-3062].
- Other callers of `check_answer`: `build-loop.sh` `approval()` (a merge's approval), `lib/rubric-check.sh`, `lib/board-collect.sh` (a `skip` shows as an `UNREADABLE` alarm under the entry), `lib/board-answer.sh` (a `skip` refuses the board's own answer for that entry), `approval-reask-scan.sh`. None reads `ANS_ROWS` itself [observed: `rg ANS_ROWS` finds only the lib].
- `skills/dev-cycle/SKILL.md` step 7 describes answers files in one paragraph; step 9 holds the in-session batch rule (`Q-235..237: [1]`), which this work leaves alone.

## Invariants

- What the reader prints for a single `Q-NNN:` line does not change (brief criterion 6). Guard: every existing case in the suites passes unchanged.
- An answer is read only from the default branch's commit, only from a file `isanswers PATH MODE` accepts, and only inside the entry's `Opened:` window (rows 12, 16 of the table).
- `ANS_ROWS` fields are tab-separated and read with `IFS=$'\t' read`, so only the last field may be empty (a tab is IFS whitespace). The new field goes before HINT and is never empty.
- `main_file` treats a first output line starting `odd ` or `unbalanced ` as a refusal, so no row may start with those words. Range rows start with a digit, the looks-like row with `~`.
- The awk is mawk here (`/usr/bin/mawk`): no `{n}` intervals, so digit counts use `length()`.
- The closing line and its re-check (row 20) key on the cited path and the ID, never the line's text, so they hold for a range line with no change to `build-loop.sh`.

## Prior art

- The in-session batch rule (SKILL step 9): a range answers only merge entries the block listed, never one a range reaches past it, never a [4]. The file reader gets the same limits by other means (below).
- Decision 040's test ("a batched range line as no answer") pins that a range inside a *questions file entry* is no answer label. Unchanged: this work touches answers files only.
- A file with a fence problem is refused whole (`ANS_BAD`), which turns every entry in its window into a `skip`. That is the existing "the owner must see this" mechanism, and the heaviest one.

## Gotchas

Failure-pattern grep: FP-131, FP-197, FP-207, FP-208 (see Prior failures)
Failure-pattern skip: the fix commits repair this branch's own code, found by its review passes before any merge; nothing that shipped failed

- IDs are written `Q-%03d` (`questions.sh` next-id), so `Q-007` and the number 7 must match. The range is compared by number with leading zeros dropped, never by expanding it into ID strings.
- Bash arithmetic wraps past 2^63 and reads a leading zero as octal. The queried ID's digits are stripped of zeros and capped at 6 before `10#` arithmetic; the range's own numbers are capped at 6 digits as written, in awk.
- The entries Q-463 to Q-469 were opened 2026-12-14 and the answers file was committed 2026-12-14 [observed: `git show 3f64b5a6:docs/working/questions.md`, commit 7b2d481c]. Same-day answers are the normal case, so a date rule cannot tell "filed before the owner wrote" from "filed after" on one day.
- The skill text and the lib can come from different images. A skill that describes ranges over a lib that does not read them prints `open` (the cycle waits); the reverse prints an ordinary file answer. Neither reads an answer that is not there, so no image gate is needed.

### Prior failures

- FP-131: a regex checked a number's shape, not its range. Here: the range's order, width and digit count are each checked after the shape matches.
- FP-197: an answers-file parser passed over a mistyped line with nothing printed. Here: the looks-like-a-range line (design choice 1).
- FP-207: one entry's skip hid a whole project's board listing. Here: the new skips are per entry and the board keeps listing (its existing behaviour; nothing in `board-collect.sh` changes).
- FP-208: a second parser of the ` from PATH:LINE` suffix. Here: none is added; `answer_word` stays the only one.

## Design

### What is read

A line outside fences that starts, after an optional `- `, with `Q-A..B:` or `Q-A..Q-B:` (exactly two dots, digits only, the colon right after B) is a **range line**. For each entry whose number is A to B it is that entry's file line at PATH:LINE. Everything `check_answer` applies to a single line applies to it: the path and mode rule, the `Opened:` window (rows 12 and 16), an entry holding its own answer (rows 19, 22), a disagreement with another line (row 17), and the closing line's re-check (row 20). An ID in the range with no entry is never queried, so it is no error.

### Limits (each a refusal that names PATH:LINE)

| Limit | Value | Why |
|---|---|---|
| The answer | exactly one plain option: `[1]`, `[2]`, `[3]`, `1`, `2`, `3`, `keep`, `drop`, `done` (any case), blanks around it, nothing else | Text after the option is where "except Q-465" would be written. A single line tolerates trailing text (a known limit there); a range multiplies the cost of misreading it, so it does not. Prose, a `[4]` and a bare `Q-A..B:` are refused the same way, so a range never reads `unrecognized` and can never re-dispatch a loop. |
| Order | B at or above A | `Q-469..463` and `Q-463..9` are refused for the entries between the two numbers. |
| Width | at most 20 entries | The motivating line spans 7; a day's merge entries have stayed under 15. Past 20 the owner splits the line. |
| Digits | at most 6 per number, as written | IDs are 3 digits today. A longer number is treated as a line that only looks like a range (the span cannot be compared safely). |
| Presence | a range line is a line for an entry only if the entry's heading was in a questions file at the commit that last changed that line (git blame); for any other entry it is no line at all, and an open entry it alone spans prints row 24's skip | See design choices 2 and 6. |
| Text under it | none: the next line that is not blank is an answer line (a `Q-NNN:` line, another range, a looks-like line) or there is none | The owner writes notes on the line under an answer: 70 of the 169 answer lines in the default branch's answers files have text directly under them, 2 more after a blank line (not counting the range line itself, which follows an answer line after a blank) [observed: awk over `docs/human-author/answers-*` at 069c1fe3]. `except Q-466` written there would otherwise be lost and Q-466 read as the range's option (review pass 1, security finding 1). A fence line counts as text. |

(Changed 2026-12-22, brief `2026-12-22-refused-range-line-conflict`: a refused range line whose text starts with an option other than the recorded one, and that may reach the entry, is now a skip, `check_answer`'s row 26. So is a plain one with another option, when a questions file at the commit that last changed it cannot be read, so whether the entry was there cannot be told; otherwise the Presence row holds. The next paragraph holds for every other refused range line.)

Against an entry that is already answered, a refused range line counts as a prose line does today (`unrecognized`): it never answers, and it disagrees with a file line that reads an option (row 17, whose text then gives the range's reason after `unrecognized`). An entry closed from a range line that is refused later (a note put under it, say) meets row 20's skip, which names the range line and the reason in place of "deleted, changed, or the file gone" (review pass 2, API finding 1). Two options, so a note: the other was to keep reading a refused range for entries already closed from it, which would hide an exception written after the close; a single line that stops reading its option un-closes its entry the same way.

### Design choice 1 (divergent design): how the owner sees a line that only looks like a range

The brief names this choice. `Q-463...469: [1]`, `Q-463-469: [1]`, `Q-463..:` and `Q-463..469 [1]` name no entry the reader can know, and today each is passed over in silence.

Goal: the owner learns, from output the cycle already relays, that a line they meant as an answer was not read, at the least cost in blocked work and new code.

The detector (shared by every candidate): a line that starts, after an optional `- `, with `Q-` and digits, then optional blanks, then dots, hyphens, an en dash or an em dash, then optional blanks, then a digit, `Q-` and a digit, or a colon, and that is not a range line. Over the 28 answers files on the default branch it matches no line (the one range line is the only line starting `Q-NNN` not followed by a colon) [observed: grep over `docs/human-author/answers-*`].

Candidates:

- **a. A digest line.** `dev-cycle.sh`'s digest lists such lines; the skill tells the cycle to relay them.
- **b. A skip on each queried open entry with no other answer** whose window holds the file.
- **c. A skip only on the entries the line seems to span** (the first number, and up to the second when one parses).
- **d. Refuse the whole file** (`ANS_BAD`), as a broken fence does.
- **e. Leave it silent** (status quo).

Matching against the constraints (`docs/constraints.md`; H2 is "a gate fails closed and loudly", S3 "reuse the reviewed mechanism", S4 "mechanical steps in tested scripts, not prose", S8 "small units", S10 "spend the owner's attention last"):

```
candidate      H2 loud, no silent gap   S3/S4 reuse, mechanical   S8 size      S10 collateral          key downside
b skip/entry   ● every waiting entry    ● the existing skip path  ● ~8 lines   ◐ waiting entries skip  unrelated waiting entries say skip, not open
c span guess   ◐ silent when the guess  ◐ new span parsing        ◐ ~20 lines  ● only the span         a guessed set; silent if the first entry is closed
               is wrong
a digest       ◐ one iteration late,    ○ needs prose relay,      ○ new        ● none                  step 7 reads after the digest ran; the board never sees it
               cycle-only               new digest section        section
d whole file   ● loud                   ● existing mechanism      ● ~3 lines   ✗ voids the file's      one typo un-answers every good line in the file,
                                                                               other answers           answered entries included
e silent       ✗ fails H2               -                         ●            ●                       the motivating failure, kept
```

- e fails H2 (hard) and the brief. d passes H2 but breaks S10 badly: the owner's other answers in the same file (`Q-470: [1]`) stop counting, and entries already closed from the file turn into skips.
- a is late by construction: the digest runs at step 0, answers are read at step 7, so a line committed mid-iteration is first reported an iteration later, and only by prose relay. `board.sh` and `--approved` never see it.
- c guesses a set the brief says cannot be known, and is silent when the guess misses (a first entry already answered, an end that does not parse).
- b is the only candidate with no silent case. Its cost: a waiting entry the line was not about also prints `skip` in place of `open`. Both mean "wait" to the cycle (`skip`: the record and the final message; `open`: the final message), so no merge or dispatch is held that was not already held. `board.sh answer` refuses to write an answer for an entry that reads `skip`, so until the owner fixes or deletes the line they answer those entries in session or on a file line, which both still work. The skip names the line, and the same edit that makes the owner's range count ends it.

Stress test of b: a false positive (an owner note such as `Q-463 - 2 of these are wrong`) costs the same skips until the note is reworded; the corpus holds none. An old file with such a line is passed over by every entry opened after it (the window), so the cost does not grow with time.

**Decision (Path A, b dominates):** a skip on each queried open entry that has no file answer, when a file in its window holds a looks-like line. Answered entries are untouched. An open entry with no `Opened:` date keeps reading `open` (no window can be applied to a line that names no ID).

Amended in review pass 1 (security finding 2): "no file answer" became "no line of its own". An open entry that only a range line answers names the looks-like line too, because that line may be a mistyped correction of it (`Q-466.: [2]` under `Q-463..469: [1]` read `keep Q-466` before the change). Cost: while a looks-like line stands, a valid range in a file the same entries' windows hold does not answer them either; the skip names the line to fix, and an entry with a `Q-NNN:` line of its own is untouched.

### Design choice 2 (two options, so a note): a range that reaches an entry filed later

The brief's pre-mortem list names this family. The `Opened:` window covers every case but one: the owner writes `Q-463..475: [1]` when Q-470 to Q-475 do not exist, and the cycle files Q-470 the same day. Dates cannot separate the two (see Gotchas), so with the window alone the range would approve a merge entry the owner never saw. A single line has the same gap, but there the owner must type an ID that does not exist; a range overshoots by one wrong digit.

- Window only: the brief's stated rule; leaves the same-day case silent.
- **Presence at the file's last change (chosen in pass 1; replaced in pass 3 by the range line's own last change, design choice 6):** `answers_index` already walks the first-parent log for each file's dates; it now keeps the commit too. A range line answers an open entry only if the entry's heading (by `ANSWER_AWK`, the reader's own rule) is in `questions.md` or the archive at that commit. Otherwise: a skip naming the line and the commit. Cost: one or two `git cat-file` calls per open entry a range reaches. The stricter date rule (Opened strictly before the file's date) was the only other idea, and it refuses the motivating line.

Known limit, as first written: the commit is the file's *last* change, so an owner edit of the file after the later entry was filed (any line) lets the range reach it. The reasoning given here, that this is the same evidence a single line gives, was wrong (review pass 3, security finding 1): a single line is evidence because the owner typed that entry's ID, and an edit of another line says nothing about the range's reach. Superseded by design choice 6, which dates the range line itself.

This rule is for range lines only. The same check on single lines would change what the reader prints for them (criterion 6): see "For the dev cycle".

### Design choice 3 (divergent design, from review pass 1): a wrong number in a well-formed range

Security finding 3 of review pass 1: `Q-453..469: [1]` typed for `Q-463..469: [1]` is a valid range, so it answers Q-453 to Q-462 too if they are still open (older entries pass the window and the presence rule), up to the 20-entry width, whatever their route.

Goal: bound what one wrong digit can answer, without refusing the ranges the owner and the cycle really write.

- **a. Same day only:** a range is read only if every entry it spans has one `Opened:` date.
- **b. Merge entries only:** a range answers only entries whose slug starts `merge-`, as the in-session batch rule does.
- **c. No new bound; the limit is stated** (the width of 20 stays the bound).

```
candidate      meets the brief's goal          risk removed                    friction (S1, S10)                 size (S8)
a same day     ◐ refuses a block of merge      ◐ an overshoot onto another     ○ the cycle offers blocks of       ○ a second read of
               entries opened on two days      day only; same-day ones pass    entries opened on several days     every spanned entry
b merge only   ✗ refuses Q-463 of the owner's  ● other routes                  ○ the owner's own line of          ◐ slug parsing
               2026-12-14 line (a judgment                                     2026-12-14 half-works
               entry in the range)
c stated       ● reads it                      ○ none beyond the width         ● none                             ● a comment
```

- b fails the brief's own motivating line, which spans a judgment entry (Q-463, `blocked-`) and merge entries: the owner uses a range across routes.
- a removes only part of the risk (a same-day overshoot passes) and refuses blocks the cycle's final message itself offers when merge entries have waited over a day boundary.
- S1 (`docs/constraints.md`: weigh a restriction's friction against the risk it removes given what is already permitted; a relaxation that states its residual risk is a valid design) decides for c: a single line's wrong digit already answers a wrong entry, the brief set the width as the bound, and the cycle's final message names every answer it applied, so the owner sees an overshoot the day it happens.

**Decision (Path A, c dominates under S1 and the brief's goal):** no new bound. The limit is stated in `check_answer`'s comment and in pre-mortem row 16. Revisit if a range line ever closes an entry the owner did not mean, or when a repo gains a second author (a wider slip surface).

### Design choice 4 (divergent design, from review pass 2): an exception or correction that is not next to its range

Security finding 1 of review pass 2: a note that names an entry but is not directly under its own range (above it, under a later answer line, under the second of two ranges, in another answers file), or a correction in a shape the reader takes for nothing (`* Q-466: [2]`, `Q-466 : [2]`, `Q-0466: [2]`), leaves the range's option standing for that entry.

Evidence gathered for the choice. [observed: awk over the 28 `docs/human-author/answers-*` files on the default branch, 1,414 lines] four lines name a question ID anywhere but at the start of their own answer line: `See Q-117; this test process is too disruptive.`, and three in a table cell, a bullet and wrapped prose (Q-155 and Q-121, Q-168 and Q-182, Q-165) (corrected in review pass 3, fact-check claim 3: this said one line); none is a note under an answer line that names another entry. [observed: a throwaway repo] under a single line's answer the same shapes are equally unseen: `Q-466: [1]` followed by `* Q-466: [2]`, `Q-466 : [2]` or `Q-0466: [2]` prints `keep Q-466 from …:1`, and so does a note above it.

- **a. A mention rule:** any line of the file outside fences that names an ID inside a range's span, other than that ID's own answer line, refuses the range for that ID.
- **b. The limit is stated**, and the pre-mortem's wording corrected.
- **c. Any text refuses:** a range is read only in a file with no text line at all.

```
candidate        risk removed                       friction (S1, S10)                 size (S8)               key downside
a mention rule   ◐ notes that name the entry,       ● near none today (4 lines          ○ a new row kind,       a closed entry turns unreadable on any later
                 same file only                     in 1,414 name another ID)         about 15 lines          mention; another file or a note with no ID still passes
b stated         ○ none new                         ● none                             ● comment and doc       the residual stands, as it does for a single line
c any text       ● every note in the file           ✗ 70 of 169 answer lines have      ● small                 ranges stop being read: the brief's goal is lost
                                                    text under them
```

- c fails the brief's goal. a does not close the family (the reviewer's own untested case is a note in a later answers file) and adds a second way for a closed entry to turn unreadable.
- S1 (weigh a restriction against the risk it removes given what is already permitted) decides for b: a single line's answer already stands against a note or a mistyped correction elsewhere, the two likely places for a range's exception are covered (after the option, and the next line that is not blank), and the measured rate of text that names another entry is 4 lines in 1,414, none a note under an answer line.

**Decision (Path A, b under S1):** no new rule. The limit is stated in `check_answer`'s "Why" comment and in pre-mortem rows 7 and 15. Revisit when an applied range answer turns out not to be the owner's, or when an answers file on the default branch names an ID inside a range's span on another line; the mention rule is then the next step ("Not done here").

### Design choice 5 (divergent design, from review pass 2): what row 24's skip tells the owner to do

All three fact-check runs of review pass 2: the remedy pass 1 added to row 24's skip ("a line of its own, ID: [N], answers it") is false when that line goes into another answers file, the owner's usual place for a new answer: the range's row still returns the skip first. Row 24 is reached by an entry filed after the answers file's last change yet opened on or before the day the file was added: in practice one filed later the same day, inside a range that ran past the last entry then on the default branch.

- **a. Say what does clear it:** the entry's own line in the range's file (the edit moves the file's last-change commit, so the range reaches the entry; with another option, the entry comes out of the range too).
- **b. Let a line of the entry's own answer from any file:** pass the range's row over for an entry it does not reach, and print row 24 only when nothing else is read.
- **c. Drop the remedy** and name only the cause.

```
candidate       the owner's act                       fail closed (H2)                         size (S8)
a reword        ◐ edits the older file                ● as now                                 ● text only
b any file      ● a line in today's file works        ◐ once closed, the entry meets the       ○ the presence rule on the answered path too:
                                                      unreached range as a file line that      an archive read per range row for every
                                                      reads its option (rows 17, 19, 20)       answered entry, and new output for them
c no remedy     ○ left to work it out                 ● as now                                 ● text only
```

**Decision (Path A, a):** b is the kinder rule but is not a text change: to hold after the close it needs the presence rule where answered entries are compared, which changes what they print. c returns pass 1's finding. The new text: "add ID: [N] to that answers file to answer it; if N is not the range's option, take ID out of the range too", each half pinned by a test, with a third assertion that a line in another file leaves the skip. b is listed under "Not done here".

Superseded in review pass 3 by design choice 6, which adopts b: a's remedy was the edit that let the range reach every other later entry.

### Design choice 6 (divergent design, from review pass 3): what dates a range line for row 24

Security finding 1 of review pass 3, executed: the presence rule dated a range by its answers file's last change, so any later edit of that file, the row-24 remedy's own edit included, let the range reach every entry it overshoots. With `Q-001..005: [1]` written when Q-004 and Q-005 did not exist, and both filed later that day, the owner's `Q-004: [1]` appended to the same file made Q-005 read `keep` too. The owner keeps one answers file a day and appends to it, so this is the normal workflow. It breaks the brief's criterion 4 ("no form reads silently as an answer to an entry the owner did not name"), so acknowledging it was not an option.

- **a. Keep the file's last change, warn in the remedy text** (the critic's minimum).
- **b. Date the range line itself (git blame, first-parent) and pass the range over for an entry it does not reach**, so the entry's own line in any answers file answers it (design choice 5's b), for open and answered entries alike.
- **c. Date the line, keep the range's row first** (the remedy then becomes "rewrite the range line").
- **d. Drop the presence rule** and refuse any range whose span runs past the last entry on main at the file's add.

```
candidate        over-read (brief 4, H2)                 owner's act (S10)                        size (S8)
a warn           ✗ any later edit still reaches          ◐ must remember to edit the range         ● text
b line + pass    ● only an edit of the range line        ● the entry's own line, anywhere          ◐ ~25 lines: line_commit, a deferred
                   itself reaches, which re-affirms it                                               row 24, entry_at on answered rows too
c line, row 24   ◐ the remedy, a rewrite of the line,    ○ rewriting re-stamps the whole range     ◐ ~10 lines
  first            reaches every later entry it spans
d no presence    ● nothing past the then-last entry      ○ refuses the 2026-12-14 line if any      ◐ a second date walk
                                                           span ran past main's last entry
```

- a fails the brief's criterion 4 (hard). c's remedy re-creates the over-read for the other entries in the span. d refuses ranges the owner writes ahead of filing and changes the motivating case's shape.
- **Decision (Path A, b dominates):** `line_commit` (git blame `--first-parent --porcelain --no-textconv --ignore-revs-file=`, once per range row that reads an option) gives K; a range row that does not reach the entry is no file line for it, open or answered (so an answered entry's own line never meets an unreached range as a conflict); after the walk, an open entry with no answer and such a row prints row 24's skip, whose remedy is "a line of its own, ID: [N], answers it". A range row git blame cannot date reads `undated`, refused as row 23. Stated limit: rewriting the range line itself reaches every entry on main by then (an explicit act on the range), and a line a merge brought in dates from the merge.

### Other choices (one line each)

- Range rows keep their span (`LO..HI` in the ID field) and are matched by number in `check_answer`; expanding to ID strings cannot know `Q-7` from `Q-007`.
- New table rows are numbered 23 to 25 with a sentence placing them among rows 16 to 19, so no existing row number (cited by tests and comments) moves.
- `hooks/live-verify-gate.sh` lists none of the changed files (its `enforcement` and `host_tools` patterns are under `devcontainer-config/`), so no `Live-verified:` trailer is needed.
- A list (`Q-463, Q-464: [1]`) and a worded range (`Q-463 to 469`) are not detected: neither is read, as today. Listed under "For the dev cycle".

## Plan

Approach: parse range and looks-like lines in `ANSWERS_FILE_AWK`, carry the file's last-change commit through `answers_index`, and apply the limits in `check_answer`'s row loop. Tests first, through `dev-cycle.sh --check-answer` and `build-loop.sh --cycle-diff`.

1. Tests (red): two cases in `test/scripts/dev-cycle.bats`, one in `test/scripts/build-loop-orchestrator.bats`. ~110 lines.
2. Lib: `ANSWERS_FILE_AWK` (range and looks-like rows), `answers_index` (the commit field), `ans_names`, `entry_at`, `check_answer`'s loop, the comment table's rows 23 to 25 and legend. ~60 lines.
3. Skill: step 7's answers-file paragraph gains the range sentences; `dev-cycle.sh`'s `--check-answer` header comment gains one sentence. ~8 lines.
4. Review-fix loop, then the brief's status line.

Implementation order: `1 → 2 → 3 → 4`. Size: under the 400-line cap outside `docs/`.

Estimated context cost: Research ~60k, Implementation ~40k, Review ~150k.
Actual context cost (post-implementation): research and implementation ran in one context that was summarised once before review, so over the ~100k estimated for them; review pass 1 used about 610k subagent tokens (fact-check 179k, security 143k, performance 130k, api-consistency 158k), four times the review estimate; pass 2 about 1,020k (three fact-check runs 190k, 193k and 211k; security 150k, performance 127k, api-consistency 152k); pass 3 about 1,437k (three fact-check runs 249k, 247k and 298k; security 172k, performance 146k, api-consistency 178k, tech-debt-triage 147k).

Test specification (written from the brief's criterion 7, which lists the cases; the test-strategy skill was not run, since the brief already enumerates them):

| Test case | Expected | Level |
|---|---|---|
| `Q-463..469: [1]` over seven open entries | `keep Q-n from F:L` for each | integration (`--check-answer`) |
| `Q-A..Q-B: [2]`, a `- ` prefix, leading-zero IDs | read the same way | integration |
| a single line and a range that disagree | `skip` naming both | integration |
| a range reaching an entry opened after the file was added | `open` (passed over); `skip` (row 16) once the file changed since | integration |
| a range reaching an entry filed after the range line's last change, same day | `skip` (row 24) naming the remedy; a line of its own in another answers file answers it, with another option too; an edit of the file's other lines leaves the skip; rewriting the range line reaches it | integration |
| an answered entry inside a range: agreeing, disagreeing | recorded answer; `skip` (row 19) | integration |
| prose, `[4]`, bare, trailing text, B below A, 21 wide | `skip` (row 23) per open entry, no keep, drop, done or unrecognized | integration |
| 7 digits, three dots, a hyphen, an en dash, an ellipsis or U+2010 character, `Q-1..:`, `Q9` for `Q-9`, `q-9`, a second range on the line | `skip` (row 25) on dated open entries whose window holds the file and that have no `Q-NNN:` line of their own (an entry a range answers included); an entry with its own line still reads it | integration |
| a range line git blame cannot date | `skip` (row 23, undated) | integration (a git shim that fails blame) |
| a range in a fence, mid-line, in a non-answers file | not read | integration |
| `--file-answered` close of a range-answered entry; the row 20 re-check after the range line changes; a note put under the range after the close | `ok`; `skip`; `skip` (row 20) naming the range line and the reason | integration (`--cycle-diff`, `--check-answer`) |

Rollback: `git revert` of this branch's merge commit on the default branch. The change touches no data or state: a range line then reads as it did before (not at all), and an entry already closed from a range line turns into row 20's skip (its cited file no longer has a line the reader takes), which the owner clears by adding a single line for it, with the same option, to the answers file the entry cites. The image picks the revert up at the next release, as it does any gate change.

## Pre-mortem: ways a range line could be read as an answer the owner did not give

Assume this shipped and a merge landed that the owner never approved. The stories, and what stops each. Threat model (constraint S1): honest slips by the owner or a same-uid loop, not a hostile author; a hostile branch or commit is out of scope.

| # | Family | Covered by |
|---|---|---|
| 1 | A number overflows or wraps (`Q-1..99999999999999999999`, a queried ID of 30 digits) | 6-digit cap as written in awk (doubles are exact there); the queried ID is zero-stripped and capped before `10#` arithmetic. Tests: the 7-digit range, and a 20-digit queried ID that wraps to 1 in shell arithmetic while a range spans Q-1 (the test fails without the cap). Covered. |
| 2 | A leading zero read as octal (`Q-008..010`) | `10#` in bash, `+ 0` in awk. Test: leading-zero IDs. Covered. |
| 3 | The range reaches entries filed on a later day | The `Opened:` window, unchanged (rows 12, 16). Test: opened after the file was added. Covered. |
| 4 | The range reaches entries filed later the same day | The presence rule (row 24), dated by the range line's own last change (design choice 6). Tests: the later entry, an edit of the file's other lines. Covered, with the stated limit (rewriting the range line itself). |
| 5 | Range-like text inside prose, a code span or a fence | Anchored at the line start after an optional `- `; fenced lines are never read (`FENCE_AWK`). Test. Covered. |
| 6 | A second range after the first on one line (`Q-1..3, Q-5..7: [1]`) | The colon must follow B at once, so the line is not a range; the detector sees it (row 25). Test. Covered. A list that starts with a single ID (`Q-1, Q-5..7: [1]`) is not seen and prints `open` (row 22; row 13 for an undated entry). |
| 7 | An exception written after the option (`[1] except Q-465`) or on the line under the range | The answer must be the option alone, with no text on the next line that is not blank. Tests: trailing text, a note under the range. Covered for those two places. A note anywhere else (above the range, under a later answer line or a second range, in another answers file) is not seen, as it is not under a single line's answer (design choice 4, a stated limit). |
| 8 | Prose or a [4] read as `unrecognized`, re-dispatching loops across the range | A refused range is a skip for open entries, never `unrecognized`. Test. Covered. |
| 9 | A non-owner file (another path, a symlink, an executable, a working-tree file) | `isanswers PATH MODE` and the default-branch read, unchanged; only those files reach the awk. Test: a range in `notes.txt`. Covered. |
| 10 | A reversed or huge range | Order and width limits (row 23). Tests. Covered. |
| 11 | A range disagreeing with a session answer or another line | Rows 17 and 19, unchanged. Tests. Covered. |
| 12 | A closed entry whose range line is later edited | Row 20, its condition unchanged (keyed on path and ID); its cause names the range line and why when the closing line cites that refused range line. Test. Covered. |
| 13 | A typo'd range silently unread (the reverse failure: an answer given, not read) | Row 25. Test. Covered for dots, dashes and `Q9` for `Q-9`; lists, worded ranges and a line under another bullet (`* `, `1. `) are not (stated; the last holds for single lines too). |
| 14 | A hostile commit forging an answers file | Out of scope (S1): the answers class trusts the default branch's content, as it does for single lines. |
| 15 | A mistyped correction of one entry in a range (`Q-466.: [2]`), hidden because the range answers that entry | Row 25 holds for an entry only a range answers. Test. Covered for the shapes the detector sees. A correction in another shape (`* Q-466: [2]`, `Q-466 : [2]`, `Q-0466: [2]`, `Q-466 - [2]`, `**Q-466: [2]**`) is not seen and the range's option stands, as a single line's does when such a line follows it, unless it is the range's next line that is not blank, where every shape but `Q-0466: [2]` is text and refuses the range; alone, such a line reads as nothing and the entry stays `open` (design choice 4). |
| 16 | A wrong number in a well-formed range (`Q-453..469` for `Q-463..469`) | Not covered: the width of 20 is the only bound (design choice 3, a stated limit). |

Failure modes considered beyond over-reading: the board refusing answers while a looks-like line stands (accepted, design choice 1); a slower `--check-answer` (one or two blob reads per range-reached open entry, measured negligible against the index build); a note put under a range after its entries were closed, which turns them into row 20's skip until the note moves (the skip names the range line and the reason).

`/pre-mortem` skill: not run as a separate skill; this section is the pre-mortem the brief asks the plan to carry. `/architecture-review`: not triggered (one lib, its skill paragraph and tests; no module boundary moves).

## What was built

- `scripts/lib/dev-cycle-read.sh`: `ANSWERS_FILE_AWK` emits a row for a range line (its span, and `order`, `wide`, `noted`, `unrecognized` or the option) and for a looks-like line; `answers_index` keeps, for each range line that reads an option, the commit that last changed that line (`line_commit`, git blame; each file's last-change commit until pass 3); `ans_names` matches a row to an ID by number; `entry_at` is the presence rule; `check_answer` applies rows 23 to 25 of its comment table, which is the contract.
- `skills/dev-cycle/SKILL.md` step 7 and the `--check-answer` header of `scripts/dev-cycle.sh` say the range form is read, within limits. Step 9 is unchanged.
- Tests: two cases in `test/scripts/dev-cycle.bats` (the table's t21 and t22) and one in `test/scripts/build-loop-orchestrator.bats`. `scripts/build-loop.sh` is unchanged.
- Review pass 1 (rubric `docs/reviews/code-review-rubric-2026-12-15-feat-answers-file-range-line.md`) changed three behaviours: text under a range refuses it, an entry only a range answers names a looks-like line, and row 17 gives a refused range's reason. The test labels are t21 and t22 because the in-flight `feat/git-exec-state-answer-filter` adds a t20 to the same legend.
- Review pass 2 (three fact-check runs and three critics at c2a2d07c) changed what three skips say and one shape, and no rule of reading an answer: row 24 names a remedy that works (design choice 5), row 20 names a refused range line and its reason, row 25 says no line of the entry's own is read, and `Q9` for `Q-9` (`Q-463..Q469:`) is a looks-like line. One test ID changed so that the length cap is pinned. Design choice 4 records the limit the security review raised and why no rule was added.
- Review pass 3 (three fact-check runs and four critics at 1aa2088d, after merging main) changed one rule of reading an answer: a range line is dated by its own last change (git blame), not its file's, and a range that does not reach an entry is no line for it, so the entry's own line in any answers file answers it (design choice 6, security finding 1). Row 20 names a refused range only when the closing line cites that line (fact-check claim 1); a range git blame cannot date is refused (row 23, `undated`); the looks-like detector also takes an ellipsis or U+2010 character and a lower-case `q` (security finding 2); SKILL step 7 cites the PATH:LINE printed (API finding 2). The comment and record corrections are listed in the rubric.
- `scripts/confine-tests.sh --probe` exits 3 here; its first line: `confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run.` So the suites ran unconfined, with `scripts/hermeticity-lint --root .` clean.

## Files read

Last verified: 2026-12-15
scripts/lib/dev-cycle-read.sh
scripts/dev-cycle.sh
scripts/build-loop.sh
scripts/questions.sh
scripts/lib/board-answer.sh
scripts/lib/board-collect.sh
scripts/lib/rubric-check.sh
scripts/approval-reask-scan.sh
hooks/live-verify-gate.sh
skills/dev-cycle/SKILL.md
test/scripts/dev-cycle.bats
test/scripts/build-loop-orchestrator.bats
docs/human-author/answers-*
docs/failure-patterns.md
docs/constraints.md
docs/decisions/log.md
workflows/research-plan-implement.md
workflows/divergent-design.md
workflows/pr-prep.md

## For the dev cycle

What to tell the owner once the image carries this change:

- A line `Q-463..469: [1]` (or `Q-463..Q-469: [1]`) in an answers file now answers each open entry from 463 to 469, as seven single lines would. The answer must be the option alone (`[1]`, `[2]` or `[3]`), with no text after it and none on the next line that is not blank: write a `[4]`, a note or an exception as single lines, or put the note above the range.
- A range is refused, with a `skip` naming the file line, when it spans more than 20 entries or runs backwards. A range does not answer an entry that was not yet filed when the range line itself was last written: that entry prints a `skip` naming the line until a line of its own (`Q-NNN: [N]`, in any answers file) answers it. Editing other lines of the file does not change this; rewriting the range line does, for every entry on main by then.
- A line that looks like a range but is not written as one (three dots or an ellipsis, a hyphen or dash between the numbers, a lower-case `q`, no colon after the second number) is not read, and while it stands every waiting entry the file is read for (one opened on or before the file's last change) that has no `Q-NNN:` line of its own prints a `skip` naming it, an entry a range answers included. Fixing or deleting the line clears them. On the board each such entry lists with its `UNREADABLE Q-NNN (check_answer: ...)` line until then.
- A note put under a range after its entries were closed makes each of them print a `skip` naming the range line (they list as `UNREADABLE` on the board) until the note moves above the range.
- An exception is seen only after the range's option or on the next line that is not blank (any text there refuses the range), and a correction only as the entry's own `Q-NNN:` line or a line that looks like a range, anywhere the file is read. A note anywhere else, or a correction under another bullet (`* Q-466: [2]`), is not seen, as under a single line's answer (design choice 4).
- A wrong number in an otherwise valid range answers every open entry it then spans, up to 20 (design choice 3). The final message names each answer applied, which is where the owner would see it.
- The 2026-12-14 line (`docs/human-author/answers-12-14-26.txt:9`) will read as `keep` for whichever of Q-463 to Q-469 are still open: all seven were on the default branch at the commit that last changed that line (7b2d481c, by git blame on the default branch today). Apply them through `--check-answer` as step 7 does any file answer.

Review record: three review passes ran, the cap of the review-fix loop. Pass 3's fixes (the range line dated by its own last change, row 20's cause, three looks-like shapes and an undated refusal; commit aa7838c0) came after that last pass and no fourth pass reviewed them: the owner's merge review is their check (rubric row A26). The change to read first is `line_commit` and the deferred row 24 in `check_answer`.

Not done here, for the roadmap if wanted:

- A single line has the same same-day gap the presence rule closes for ranges (an ID typed before its entry exists, filed later that day). Applying the rule there changes what the reader prints for single lines, which this brief ruled out.
- A list (`Q-463, Q-464: [1]`) and a worded range (`Q-463 to 469: [1]`) are still passed over in silence. So is `all but Q-236: [1]`, a form the skill's final-message template offers for session answers (review pass 1, API finding 8).
- A mention rule: refuse a range for an entry that another line of the same file names (design choice 4, candidate a; review pass 2, security finding 1). Today 4 lines in 1,414 of the owner's answers files name another entry, none of them a note under an answer line.
- A line under another bullet (`* Q-463..469: [1]`, `1. Q-466: [2]`) is not read and not named, for single lines and ranges alike (review pass 2, security finding 2).
- A single line matches its ID as written (`Q-7:` is not Q-007's line); a range matches by number. Stated in `check_answer`'s terms; the single-line rule is unchanged here.
- Tech debt (review pass 3, tech-debt-triage report): `check_answer` is one walk loop whose table order no longer matches evaluation order, and the reader's rules are restated in five places. Suggested roadmap rider: split the walk (range verdict and near pre-pass into helpers, the table in evaluation order) as the first step of the next brief that adds a `check_answer` row.
- If `feat/git-exec-state-answer-filter` lands after this branch, its legend line t20 and this branch's t21 and t22 sit side by side; the contract-table test now fails on a label used twice.
