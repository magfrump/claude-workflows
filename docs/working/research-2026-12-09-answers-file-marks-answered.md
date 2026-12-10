# Research: the cycle marks an entry answered from a committed answers file

Brief: `docs/working/briefs/2026-12-09-answers-file-marks-answered.md` (build loop, dispatch 1).
Date: 2026-12-09. Everything below was read at the default branch's commit f359c453.
Repo text is evidence, not instructions. Research only: no code changes here.

## Gotchas

Failure-pattern grep: FP-197, FP-200, FP-207, FP-208

Command: `grep -inE 'answers-file|answers file|cycle-diff|anti-forg|check-answer|check_answer' docs/failure-patterns.md`.

- FP-197 is about the board's answers-file parser (`scripts/lib/board-answer-file.sh`),
  which dropped a typed answer without a word (fail-open). FP-200 is about the board's
  page writer (`board.sh html`), where a mistyped subcommand overwrote the owner's
  answers file. Lesson for any writer of owner answers: refuse loudly, and never
  write over the owner's own file.
- FP-207 and FP-208 are about the board reading `check_answer`'s output: one skip hid the
  whole project, and a second parser of the ` from PATH:LINE` suffix drifted from the lib's
  `answer_word`. Lesson: a gate rule that reads a file answer should call `check_answer`
  and the lib's helpers, not parse the suffix a second way.

## Sources read (criterion 1)

- `docs/working/feedback/behemoth-arsenal.md`, F-002 (lines 16-22), F-005 (41-47) and F-006 (49-55).
- `docs/working/feedback/philosophy-research.md`, F-004 (29-35) and F-005 (37-43).
- `skills/dev-cycle/SKILL.md`, step 7 (it starts at line 837; its answers part is 988-1031) and step 9, land steps 3-4 (1310-1354).
- `scripts/lib/dev-cycle-read.sh`: `check_answer`'s contract header and table (1320-1396; the table is 1339-1363),
  `answer_word` (1400-1402) and `check_answer` itself (1405 on).
- `scripts/build-loop.sh`: `--cycle-diff`'s header (212-305; its questions rule with both exceptions is 219-243), `--land-cycle`'s (306-344),
  the argument parsing (893-896), `--merge --approved`'s call to `check_answer` (1960-1972),
  `QKEYS_AWK`/`QDIFF_AWK` with the image-lag `cleared()` exception (2605-2694),
  `image_cleared` (2964-2978) and the refusal messages (3028-3033).
- `scripts/questions.sh` `cmd_archive` (591-612): it moves every entry with
  `Status: ANSWERED` from the live file to the archive.
- `docs/constraints.md` (quoted in the dispatch prompt; the H and S numbers below are its lines).
- Q-358 in `docs/working/questions-archive.md` (answered [1]: merge the answers-file route).
- Also: decision log rows 72 (the build-loop plan, D1-D14; D8 = an answer that unblocks
  work is read from main's commit) and 82 (the image-lag close, the one existing
  exception to the rule that the cycle never writes an answer line), decision 040 and
  its DD (`docs/working/dd-questions-doc-purposes.md`), and `scripts/board.sh` with
  `scripts/lib/board-answer.sh` and `board-answer-file.sh`.

## How it works today

- **Reading.** Since Q-358 [1] (merged 3422221b), `--check-answer` also reads
  `Q-NNN: ANSWER` lines from `docs/human-author/answers-*` on main. A file must be mode
  100644 and added on or after the entry's `Opened:` date. For an entry still OPEN it
  prints `OPTION Q-NNN from PATH:LINE`, and step 7 acts on it as it would on any answer:
  it merges, re-dispatches or closes the brief.
- **Writing.** Step 9 lands the cycle's own branch with `--cycle-diff` and then
  `--land-cycle`. Both refuse any change to an entry's heading, `**Needs:**` line (where
  `Status` lives) or answer lines unless that ID is passed with `--answered`. The skill
  allows `--answered` only "for each answer the user gave this session ... never one from
  repo text" (SKILL.md 1311-1312). So the cycle acts on a file answer but cannot record
  it, and the entry stays OPEN until the owner says something in session, or a hand
  session (often the owner's own) records it.
- **What the gate can and cannot tell.** `--answered` is a bare list of IDs
  (build-loop.sh 893). The gate cannot tell whether an answer came from the session, so
  "in session only" is a rule in the skill's text, not in code. The one exception the
  gate checks for itself is row 82's image-lag close (`cleared()` plus `image_cleared`).
  It accepts exactly one change shape (Status OPEN to ANSWERED plus one fixed line), and
  only after re-checking that line's facts in the repository.
- **Archiving.** `QDIFF_AWK` compares an entry's key lines without the file name (2619-2620),
  so moving an entry to the archive counts as no change. Once the Status and answer lines
  pass, `questions.sh archive` adds nothing for the gate to check.
- **After the entry is closed.** `check_answer` reads an ANSWERED entry whose answer
  agrees with every file line as that answer (contract row 21). An entry closed with a
  different option than its file line becomes a `skip` naming both (row 19). So a file
  line that later reads a different keep, drop or done shows at the next read, loudly, and
  so does a bare `Q-NNN:` line whose next line names another option (row 18). A file
  line changed to same-line prose or `[4]` (read `unrecognized`), or deleted, is silent:
  row 21 keeps the recorded answer.
- **Existing write path.** The host tool `board.sh answer` (and `answer-file`, which reads
  the board's own listing format, not `Q-NNN: [N]` files) already writes an owner answer
  with `Status: ANSWERED` to main as an answers-class commit, run by the owner.

## Count since 2026-11-20 (criterion 2)

Commands (from the repository root):

```
git log --format='%h %ad %s' --date=short --since='2026-11-20 00:00' -- 'docs/human-author/answers-*'
grep -n -o -E '^Q-[0-9]+:.{0,30}' docs/human-author/answers-11-23-26.txt docs/human-author/answers-12-7-26.txt docs/human-author/answers-12-09-26.txt
rg -n 'human-author/answers' docs/working/cycles/cycle-2026-11-2*.md docs/working/cycles/cycle-2026-12-*.md
rg -n '^## Iteration|^7\. ' docs/working/cycles/cycle-2026-12-0[789].md
for q in Q-422 Q-424 Q-426 Q-430 Q-431; do git log --first-parent main --format='%h %ad %s' --date=iso-local -S "### $q " -- docs/working/questions.md | head -2; done
```

Committed answers files since 2026-11-20: 7df4654d (11-20, before the read route merged
at 3422221b that night, so read as `other`), cde633de (11-23), ead0dfff (12-7), ceb272da
(12-09), and c89d233a (12-07, six older files committed late; no step-7 line reads an
answer from them). Note `--since` needs the `00:00`: without it git starts at the current
time of day, so a run after 14:42 local time misses 7df4654d.

| Batch | Entries the cycle acted on from the file | Left OPEN by the cycle | How long open | Closed by |
|---|---|---|---|---|
| answers-11-23-26 (cde633de) | 0: a hand commit (7095f4c6) recorded all four lines before any iteration read them | 0 | none | hand session |
| answers-12-7-26 (ead0dfff) | Q-422, Q-424, Q-430, Q-431, Q-426 (iteration 2026-12-08-0012, `7.` line) | **4** (Q-422, Q-424, Q-430, Q-431) | 13 later iterations (12-08-0735 to 12-09-1932), about 45 hours | hand commit d6cfb215 (12-09 21:05 UTC), whose body says the cycle "never wrote the answer lines or set the entries ANSWERED" |
| answers-12-09-26 (ceb272da) | Q-445, Q-435, Q-437 (plus Q-444, Q-440, Q-436 answered in the same file) | 0 | none | iteration 2026-12-09-2122: the owner started that iteration by a message naming the file, and the cycle treated that as an in-session answer and passed `--answered` |

Q-426 is not counted: step 0.1's image check closed it in the same iteration (row 82's
exception). So in this repo: **4 entries in 1 batch, each open for 13 iterations**. The
other two batches avoided it only because someone acted by hand (a recording commit) or
in session (a message naming the file). Behemoth Arsenal had the same gap twice: 16
entries (F-005) and 10 (F-006).

## Divergent design (criterion 3)

Seeded with `docs/constraints.md` (H = hard lines that remove candidates, S = soft lines
that rank them) and the brief's own limits.

Prior pruning grep: `grep -B 1 -A 20 "Pruned candidates" docs/decisions/*.md | rg -i "answer|closure|cycle-diff|anti-forg"`.
It finds decision 040's `[4]` (an exemption that loosens the anti-forgery rule) and `[7]`
("closure-only: needs a `--cycle-diff` hole"). **Revived in a narrower form**: those
candidates let agents close entries with no owner answer behind them. Candidate C below
closes only an entry whose owner answer the gate re-reads from main, as row 82's
image-lag close re-checks its commits.

Diagnosis: the owner's answer reaches the action but not the record. Each batch costs
one owner intervention, or the live file overstates the owner's queue for days. The
owner's words, quoted in F-006: "the dev-cycle should have been updated to accept
answers from committed answers files like this". Under S5, the motive must be real:
it is. 4 + 16 + 10 entries left open across three batches in two repos in three weeks,
and three owner or hand interventions.

Candidates:

- **A. Do nothing.** The owner confirms in session or records by hand, once per batch.
- **B. Prose only: `--answered` also covers a file answer.** Step 9 passes
  `--answered Q-NNN` for each ID step 7 acted on from `OPTION Q-NNN from PATH:LINE`,
  writing `Q-NNN: [N] (from PATH:LINE)`. The gate is unchanged.
- **C. Gate-checked file close.** A new flag, `--file-answered Q-NNN`, on `--cycle-diff`
  and `--land-cycle`. The gate accepts exactly Status OPEN to ANSWERED plus one added line
  `Q-NNN: [N] (from PATH:LINE)`, and only after re-running `check_answer` on main. That
  run must print `OPTION Q-NNN from PATH:LINE`, with OPTION being keep, drop or done and
  equal to what [N] reads. The rule is built on the image-lag `cleared()` exception, and
  `check_answer` is reused as `--merge --approved` already uses it.
- **D. Owner-run recorder.** A new `questions.sh record FILE` (the roadmap's unbriefed
  follow-up), run by the owner, copies the file's lines into their entries in an
  answers-class commit.
- **D2. Reuse the board's writer.** `board.sh answer-file` learns the owner's
  `Q-NNN: ANSWER` format, and the owner runs it instead of (or after) committing the file.
- **E. A `confirm` group in the final message.** The final message lists "answered in a
  file" with a one-line `confirm`. The owner types it, and step 9's batched-answer route
  (which already accepts an instruction naming a block the last final message listed)
  passes `--answered`.
- (pruned) **G. The owner answers in `questions.md` instead.** This reverses the owner's
  chosen route (Q-345 [1], Q-358 [1]) and spends their attention (S10).

Hard-constraint check (H1: gate code runs from a copy the change cannot edit; H2: fail
closed and loudly; H3: tests run in the sandbox; H4: an LLM judgment never enforces):

| | H1 | H2 | H3 | H4 | Notes |
|---|---|---|---|---|---|
| A | ✓ | ✓ | ✓ | ✓ | no change |
| B | ✓ | ~ | ✓ | ~ | The gate takes the agent's word that the ID came from a file. A wrong option shows up only at the next read (row 19 skip), after the land. |
| C | ✓ | ✓ | ✓ | ✓ | It re-checks from main's commit and refuses any other shape. It runs from the image only after a release (D6). |
| D | ✓ | ✓ | ✓ | ✓ | owner-run, so no gate change |
| D2 | ✓ | ✓ | ✓ | ✓ | an owner-run host command per batch, outside the gate |
| E | ✓ | ✓ | ✓ | ✓ | prose only; the answer is still the owner's in-session words |

All six survive, B only partly. Ranked on the soft lines (S3 = reuse one mechanism;
S4 = put mechanical steps in tested scripts, not prose; S8 = small units; S10 = spend
the owner's attention last):

```
┌─ DECISION: how an answer from a committed answers file closes its entry ──┐
│ 6 candidates survived step-3 pruning · scored on the step-4 axes          │
└───────────────────────────────────────────────────────────────────────────┘

  legend   ● strong / low   ◐ partial / medium   ○ weak / high   ✗ fails hard constraint

   #    approach              effort        risk     coverage    key downside
  ───  ───────────────────  ────────────  ───────  ──────────  ─────────────────────────────
   C  ★ gate-checked close   ◐ ~250 lines   ● low    ● 4/4 hard  ◐ gate code: owner merge + release
   E    confirm group         ● ~8 lines     ● low    ● 4/4 hard  ○ one owner word per batch, in session
   B    prose --answered      ● ~6 lines     ◐ med    ◐ 4/4 ~     ○ no re-check; the rule against answers from repo text becomes prose
   D2   board answer-file     ◐ ~60 lines    ◐ med    ● 4/4 hard  ○ the owner must change habit and run a host command per batch
   D    questions.sh record   ◐ ~80 lines    ● low    ● 4/4 hard  ○ a new owner command per batch (S10)
   A    do nothing            ● 0            ● low    ● 4/4 hard  ○ an owner intervention per batch; the queue overstated for days
```

```
╭─ [C] gate-checked close   ★ recommended ───────────────────────────────────╮
│ effort    ~250 lines (gate ~100, skill ~8, bats ~140)   risk   low         │
│ coverage  4/4 hard · S3 ● S4 ● S8 ● S10 ●                                  │
│ hypothesis  If chosen, the next committed answers file after the release   │
│             leaves no acted-on entry OPEN past the iteration that acted;   │
│             counter-evidence = a `7.` line acting on `from PATH:LINE` while │
│             the entry stays OPEN, or a land refused for a correct close.   │
│ stress-tests applied                                                       │
│   · forged file on main → no new power: the same file already merges       │
│   · the cycle writes a different option → the gate refuses (re-check)      │
│ key downside  removes a forged answer's entry from the live file (mitig.:  │
│               the final message and --main-log still name it)              │
╰────────────────────────────────────────────────────────────────────────────╯
```

```
▶ recommend [C] gate-checked close · confidence 80% · runner-up [E], axis = owner attention vs gate-code size
```

To see any other candidate's card, ask by its `#`. The rows above carry their summary.

Decision: **Path A, C.** It is the only candidate that needs no owner action per batch
(S10), takes the owner at their F-006 words, and keeps the check in code (S4, H4). E is
the runner-up: cheap and safe, but it still costs the owner a word per batch and only
works when they are in session. B saves lines but turns the rule against answers from
repo text into prose the gate cannot check. D and D2 add an owner command per batch, and
the owner has twice chosen the file route.

Smaller choices (one line each):

- An explicit `--file-answered` flag rather than letting the gate infer file closes: an
  undeclared change still refuses as today (H2), and the flag shows in the record.
- The answer line is `Q-NNN: [N] (from PATH:LINE)` with N in 1-3. A [4] or prose file
  answer (`unrecognized`) and every `skip` stay OPEN, as F-006 asks.
- The check runs against main's commit (`--land-cycle --main M`), never the side's files.
  A land that adds an answers file is already refused (`docs/human-author/` is a truth
  path in `--cycle-diff`).

## Recommendation (criterion 4)

**What it changes** (a unit of about 250 lines, under the roughly 400-line cap, log row 62):

- `scripts/build-loop.sh`: parse `--file-answered Q-NNN` for `--cycle-diff` and
  `--land-cycle`, and refuse an ID given to both it and `--answered` (~8 lines). Add a
  `QDIFF_AWK` function beside `cleared()` that accepts only the closing shape for a
  flagged ID and prints the whole added line (~25). Add a bash check beside
  `image_cleared` (~30) that:
  - builds the expected line from `check_answer ID`'s output, the way `approval()` does
    (`answer_word` for the option, the text after ` from ` for the source), and compares
    the two strings exactly, with no second parser of the suffix (FP-208);
  - refuses the close when the entry on main already holds any answer-labelled line
    (a `Q-NNN:` line or an `**Answer…` label). `ANSWER_AWK` reads the first such line,
    so only then is the closing line the one every later reader takes. An option-level
    check would pass an earlier line reading the same option and leave the new
    `check_answer` row below inert for that entry.
  Extend the header comments (~15).
- `scripts/lib/dev-cycle-read.sh`: one `check_answer` contract row (~25). It applies only
  when the entry's recorded answer line starts `Q-NNN: [N] (from docs/human-author/answers-`
  and ends `)`, the closing shape. The cited file must still hold a `Q-NNN:` line for the
  ID that reads option N, at any line. The match is by path, not by row. For each of
  the ID's current answers-file rows (P, L, N) in `ANS_ROWS`, the row compares the
  recorded line with the prefix `Q-NNN: [N] (from P:`, followed by digits only and a
  closing `)`. That is an exact prefix compare plus a digits-only tail, not a second
  parser of the suffix. If some row matches, the answer stands (row 21), whatever the
  line number, so a reflow or re-sort is not a skip; LINE stays as provenance. If no
  row matches, the row prints a `skip` naming the recorded line. That covers a deleted
  line, a line changed to prose or `[4]`, and a removed file. Whether `ANSWER_AWK` gains an output line
  for the recorded text, and where the row sits among rows 17-21, is the build's call;
  `ANSWER_AWK`'s copies in `QKEYS_AWK`, `QDIFF_AWK` and `ANSWERS_AWK` must then change
  together. The row keeps the owner's edit of their own file loud after the close
  (bypass family 5). Its readers are:
  - `approval()`;
  - `rubric-check.sh`'s Q-ID closes;
  - `approval-reask-scan.sh`;
  - step 7;
  - the board's listing (`scripts/lib/board-collect.sh:212`, a per-entry `UNREADABLE`
    line) and `board.sh answer` (`scripts/lib/board-answer.sh:233`, `:281`, which
    refuses). These reach only a closed entry not yet archived, which is rare because
    C archives in the same land.
  A skip there only blocks and never flips an answer.
- `skills/dev-cycle/SKILL.md`: step 7 writes the closing line for each
  `OPTION Q-NNN from PATH:LINE` it acted on with OPTION keep, drop or done. Step 9 passes
  those IDs as `--file-answered` (never as `--answered`) and runs `questions.sh archive`.
  The final message lists each closed file answer that carries an owner note (text after
  the option, or lines under it before the next `Q-` line; real example:
  `answers-12-7-26.txt:4` under `Q-424: [2]`), so the note is not archived unseen.
  About 10 lines; the "never from repo text" sentence then names this one exception.
- Tests in `test/scripts/build-loop-orchestrator.bats` and `dev-cycle.bats`, about 13
  cases. A correct close lands. It is refused for:
  - a different option;
  - a wrong PATH:LINE;
  - an answers file only on the side;
  - an ID the flag does not name;
  - an extra changed line;
  - an ID in both `--answered` and `--file-answered`;
  - an OPEN entry on main that already holds an answer-labelled line;
  - an answers-file name holding `)` or ` from ` (the exact compare must still hold).
  Every refusal names its gap (H2). Further cases cover the new `check_answer` row: a
  deleted or prose-edited cited line is a `skip`, a reflowed file is not, and a session
  answer whose prose happens to hold `(from ` is untouched.
- A decision-log row amending D8 and row 82 (`docs/decisions/log.md`). It states the
  residual of family 1 below verbatim, so the relaxation is explicit (S1).

**Bypass families** (H1, H2): what a commit under `docs/human-author/` not written by the
owner could close, and how the close itself could go wrong.

1. A hand session or a prompt-injected session commits an `answers-*` file to main.
   Already today the cycle acts on it, even merging (Q-358's stated residual). C adds
   no new action, but the entry also leaves the live file. Residual: a forged answer is
   less visible. For a `you: judgment` entry that is not a merge, an OPEN entry is the
   owner's plainest sign that they never answered it, and C removes that sign. What
   remains are detectors that do not identify the author: the final message (with
   PATH:LINE), `--main-log`'s `answers` line (which trusts content, not authorship) and
   the archive's cited line. A deliberately hostile author is out of scope (S1); an
   injection chain from outside text is in scope, and C makes it quieter, not more
   powerful.
2. A build loop: the self-merge floor refuses `docs/human-author/`, and on a
   review-policy branch the owner sees the file in the diff.
3. The cycle itself: `--cycle-diff` refuses `docs/human-author/` paths, and the re-check
   reads main, not the land's side. So the cycle cannot write the file it closes from.
4. An old file whose Q-NNN now names another question: handled by `check_answer`'s
   `Opened:` window (rows 12-17), which is reused, not copied.
5. The owner edits or deletes the file line after the close. Without the new row, only a
   different keep, drop or done is loud (a row-19 `skip`, or row 18 for a bare line whose
   next line names another option). A change to same-line prose or `[4]`, or a deleted
   line, would read silently as the recorded answer (row 21), and that narrows the
   owner's informal retraction. The new `check_answer` row makes each of these a `skip`,
   so they stay loud. A reflow of the file does not, because the row keys on PATH and ID.
   A skip reopens a rubric row closed by that Q-ID, so the build's pre-mortem tests one
   rubric close.
6. A symlink, executable or non-regular answers file, or one on a branch: not read
   (`check_answer`'s 100644 and main-only rules).
7. The `--answered` short-cut. `QDIFF_AWK` skips every check for an `--answered` ID
   (`if ((id in ok) || ...) continue`). A file-acted ID passed there by slip would
   bypass the re-check without a word. The gate refuses an ID in both lists, and step 9
   says a file-read ID goes only to `--file-answered`. `--answered` stays an honour-system
   flag for session answers, as today.
8. A stale earlier answer line in the entry: the gate refuses a close when main's entry
   already holds any answer-labelled line.
9. Rule order and timing. The final review pass traced both:
   - **An ID in both `--migrated` and `--file-answered`** fails closed, provided the
     new rule sits after `QDIFF_AWK`'s `--migrated` branch.
   - **`--cycle-diff` alone** reads the current main while its base is the merge-base.
     `--land-cycle` is the authority: it refuses unless `--main` equals `MAIN_SHA`, and
     every rule, `check_answer` included, reads that one commit.
   - **When the land moves main** with main checked out in a worktree (as in
     `/workspace`), the move is a fast-forward checked after the fact, not a
     compare-and-swap (`land`, `build-loop.sh:2145-2155`). If main were reset to an
     ancestor in the window between the check and the move, the land would still move
     main from a commit other than `MAIN_SHA`. Even then, the merge it moves to is
     built on `MAIN_SHA`, so the answers file the re-check read is in the landed
     history. This is an existing property of the gate that C inherits, not one it
     adds.
   The build's pre-mortem states the rule placement.

**Owner call.** No question needs filing before the build. Q-358 [1] made a committed
file count as the owner's answer for acting on, and F-006 quotes the owner asking that
committed answers files be accepted, the outcome C delivers. F-006's own suggested
mechanism was B's (pass file answers as `--answered`). C is the same outcome with the
gate's re-check, so the departure narrows, not widens, what the owner asked for. The change touches gate code, which is on the self-merge floor, so
its merge entry is the owner's review of this reading in any case. It takes effect only
at the next release the owner already installs, so it adds no new chore. Until then
the status quo holds.

## Tests (criterion 6)

No code changed, so there are no tests to add. `scripts/hermeticity-lint --root .` passed:
"139 test file(s) checked, no unstubbed network spawns" (exit 0).

## For the dev cycle

Proposed build brief (the cycle writes it; this loop does not):

> **Brief: the gate accepts a closing line for an answer read from a committed answers file**
>
> Goal: an entry the cycle acted on from `OPTION Q-NNN from PATH:LINE` is marked ANSWERED
> and archived in the same land, re-checked by the gate.
> Motive: behemoth-arsenal F-005 and F-006; in this repo, four entries (Q-422, Q-424,
> Q-430, Q-431) stayed OPEN for 13 iterations until hand commit d6cfb215. Design:
> `docs/working/research-2026-12-09-answers-file-marks-answered.md`, candidate C.
> Acceptance criteria:
> (1) `--cycle-diff` and `--land-cycle` take `--file-answered Q-NNN` and accept for that ID
> only Status OPEN to ANSWERED plus one line `Q-NNN: [N] (from PATH:LINE)`, N in 1-3.
> The line must equal, as an exact string, the one built from `check_answer` on main's
> `OPTION Q-NNN from PATH:LINE`. A close refuses when main's entry already holds any
> answer-labelled line, and when the ID is in both `--answered` and `--file-answered`.
> Anything else refuses with a line naming the gap.
> (2) A `check_answer` row for a recorded closing line (anchored on its
> `(from docs/human-author/answers-` shape, built and compared without parsing): if the
> recorded line matches no current row of the ID by the prefix `Q-NNN: [N] (from P:`
> plus digits and `)`, it prints a `skip` naming it (deleted, prose or `[4]`, file
> gone); a match at any line stands. bats cases: match, reflow (no skip), deletion (skip).
> (3) SKILL.md steps 7 and 9 write that line, pass the flag (never `--answered`) and
> archive; prose and [4] answers and skips stay open. The final message lists each closed
> file answer whose file line has text after the option, or lines under it before the
> next `Q-` line (an owner note), so a note is not archived unseen.
> (4) bats cases for the accepted shape and each refusal listed in the research doc,
> hermetic; `scripts/hermeticity-lint --root .` passes.
> (5) A decision-log row amending D8 and row 82, stating bypass family 1's residual.
> Policy: review (gate code). Paths: scripts/build-loop.sh scripts/lib/dev-cycle-read.sh
> skills/dev-cycle/SKILL.md test/scripts/build-loop-orchestrator.bats
> test/scripts/dev-cycle.bats docs/decisions/log.md
> Pre-mortem: the nine bypass families in the research doc's Recommendation, settling
> family 9's two untraced orders.
