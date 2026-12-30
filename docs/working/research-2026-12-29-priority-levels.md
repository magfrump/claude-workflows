# Research: priority levels as the owner's go

- **Goal**: The owner sorts ideas and briefs into priority levels in one file, many at a time, and level 1 is their go for everything in it.
- **Problem framing**: The go question costs the owner one read per brief and never lets them compare one piece of work with another. Considered and discarded: "the go question is too long to read" (shortening it would still ask eleven times for eleven yeses).
- **Project state**: This branch delivers the file's reader, its refusals and the dev cycle's switch to it · standalone · not blocked, the later-no build it reuses is merged (cite: d5579a6d)
- **Task status**: in-progress (research and design done, plan next)

## What exists

- `scripts/lib/dev-cycle-read.sh` is the one reader both `scripts/dev-cycle.sh` (the `--check-*` modes) and `scripts/build-loop.sh` (the gate) source. `main_file` reads a file from the default branch's commit through `FENCE_AWK`, which refuses text whose fences or comments could hide a line. [observed]
- `writable` lists the cycle's own files. `truthrule` answers `cycle` for them, and that one word drives four rules: `nrules` refuses such a path on any build branch, the self-merge floor refuses it, `--check-fix` refuses it, and `--cycle-diff` lets the cycle change it. [observed]
- `cycle_rules` in `scripts/build-loop.sh` judges what the cycle's commit changes, for `--cycle-diff` (index against the merge base) and `--land-cycle` (the merge against main's commit). Each of the cycle's files has a rule there; `--answered Q-NNN` is the route for what the owner said in session. [observed]
- `dispatch` (`--start`, `--prompt`) refuses a brief for one reason at a time in an `elif` chain. It does not read the go question. [observed]
- `skills/dev-cycle/SKILL.md`: "The go check" (step 7) is the later-no rule from d5579a6d; "The owner's go" (step 8) files `approve-STEM`; step 10 starts a run only on a go. [observed]
- `docs/roadmap.md` is 1,372 lines and 248 KB; Next is empty and Ideas holds about 170 bullets. [observed]
- No `approve-STEM` question is open today, and the only two open briefs are this one and the merged later-no build. [observed]

## Invariants

- Without the file, every rule and output stays as it is: a repo that has no list keeps its questions. [observed: each new rule keys on the file]
- A gate runs from a copy the change cannot edit (constraint H1), so the parser goes in the shared lib, not in the skill's text.
- Which finished builds need the owner's approval to merge does not change (`approval`, `srules` untouched).
- The later-no text pinned by `test/scripts/build-loop-orchestrator.bats` stays true.

## Prior art

`--answered` (what the owner said in session), `watching.md`'s rule (a heading is never dropped) and `ROADMAP_AWK` (compare two sides of one file) are the shapes the new rule follows. The later-no rule is reused by pointing to it, not by a second copy.

## Gotchas

- Failure-pattern grep: FP-184, FP-197, FP-198 (see Prior failures section)
- `read` with a tab as `IFS` joins empty fields, so a line without a brief carries `-`.
- `awk -v` reads backslashes in a value, so titles from the command line reach awk through a file.
- A new lib file would have to be added to `scripts/d6.sh`'s list and the tests' copies of the gate; extending `dev-cycle-read.sh` needs neither.

### Prior failures

- FP-184: a missing file read as "nothing open". Here an absent file has its own word (`none`), apart from a malformed one (`skip`).
- FP-197: a parser passed over a line it did not take, with nothing printed. Here every non-blank line under a heading is an item or makes the file malformed.
- FP-198: a refused header left the one above in force, so later lines went to the wrong place. Here an unknown `## ` line makes the whole file malformed.

## Design: where the levels live

Prior pruning grep: no matches found for [roadmap, board, priorit, approval, web page].

**Diverge.** 1 one plain file, a line per item under level headings. 2 levels written on the roadmap's own lines. 3 one standing question whose answer lists the levels. 4 dragging on the board's web page. 5 keep `approve-STEM` (do nothing). 6 `approve-STEM` with a batched answer (`Q-1..9: [1]`). 7 a `Priority: N` line in each brief. 8 a file under `docs/human-author/` only the owner writes. 9 no go at all for small builds. 10 levels said in session only, kept in the cycle record. 11 (ideal if effort were free) a local page with a server that writes the file. Health check: 2, 7 and 8 are all "text in some file", so 9 and 10 were added to move who decides and when.

**Diagnose.** Hard: many items at once and in advance (success: ten items sorted with one commit or one message); only the owner fills level 1 (success: a bats case where `--cycle-diff` refuses the cycle's move); malformed starts nothing (repo H2; success: a bats case per malformation); testable in the sandbox (repo H3). Soft: S3 one source per fact, S4 script not prose, S6 a caller for each mode, S8 small, S10 the owner's attention, S11 plain text.

**Match.** 5 and 6 fail "in advance" (a question exists only once its brief does). 7 needs a brief per idea, which spends tokens on ideas nobody chose. 8 stops the cycle from adding items. 9 is not what the owner asked. 10 loses the list when a session ends. 11 is 4 with more to build. Survivors: 1, 2, 3, 4.

| Approach | What ten items cost the owner | Effort | Risk | Hard constraints | Key downside |
|---|---|---|---|---|---|
| **1 one plain file** (picked) | open one file, move ten lines, one commit; or one message in session. About 5 minutes | about 350 lines | low | 4 of 4 | a second file beside the roadmap, joined by title |
| 2 on the roadmap's lines | find each item in 248 KB of history, type ten marks, one commit. About 20 minutes, and the order needs whole paragraphs moved | about 250 lines | med: the cycle rewrites those paragraphs every iteration, so "as the owner read it" has no fixed text | 3 of 4 | the owner reads the cycle's notes to sort |
| 3 one standing question | read the list in the entry, type ten names in order in one line; a later change retypes the line. About 8 minutes | about 300 lines | med: names typed by hand must match | 4 of 4 | no moving, only retyping; an answered entry is archived, a standing one never closes |
| 4 dragging on the board | ten drags, then a paste or a commit, since the page cannot write. About 3 minutes | 600 lines or more, and the page's first script | high: the page holds no script by design (`scripts/lib/board-html.py`) and would need its own write route | 3 of 4 (its write route is outside the tests) | needs 1 or 3 beneath it anyway |

**Hypotheses.** 1: if we choose this, we expect at most half an owner message per started build over the next ten builds; counter-evidence would be one or more per build, or three or more level 1 items taken back after they started. 2: we expect the owner to mark ten items in one sitting; counter-evidence would be no marks after two weeks. 3: we expect answers with no unmatched name; counter-evidence would be one refused answer in the first five. 4: we expect sorting under three minutes; counter-evidence would be sorting done in the file instead.

**Stress test.** Boring alternative: a batched `[1]` (6) gets one go for many briefs, but only after ten briefs are written, so it does not let the owner choose what is worth a brief. Invert: the roadmap (2) would avoid a second file; it loses because its text changes under the owner. Push to extreme: at 300 items the file is long, but the final message shows only level 1 and the unsorted ones. Nothing changed the ratings.

**Decision (Path A, 88%).** The one plain file, `docs/working/priorities.md`. A page with dragging can come later and write this same file.

### Smaller choices, one line each

- **Path**: `docs/working/priorities.md`, beside the other files the cycle keeps; `docs/human-author/` is closed to the cycle, which has to add items.
- **Item identity**: the title, not a new number: the owner reads titles, and the roadmap has them already.
- **"As the owner read it"**: the gate refuses any change by the cycle to a level 1 line's text, even one the owner just moved in session, so no hash or date is stored. The cycle may only add the brief's path; anything else sends the line back to "New, not sorted".
- **What the cycle may do to sorted lines**: a line stands under a heading other than "New, not sorted" only if it stood there on main or the owner said so in session. This is wider than criterion 2 (level 1 only), as one rule covers all four headings.
- **Session route**: `--sorted TITLE`, once per item, beside `--answered`. The option keeps the text rule.
- **Start refusal in code**: `--start` and `--prompt` refuse a brief the list holds outside level 1, and every brief while the list is malformed. The skill's text says the same; the script makes it certain.
- **The merge half of the later no** stays with the skill's go check. A script refusal of the merge is the later-no build's own follow-up and should cover both the question and the list.

## Same fact twice (S3)

The roadmap keeps an item's motive, signal, holds and history. The list keeps its order, its go and one plain sentence for the owner. The title joins them. With a list, the roadmap's Next keeps no rank of its own.

## Files read

Last verified: 2026-12-29
scripts/build-loop.sh
scripts/dev-cycle.sh
scripts/lib/dev-cycle-read.sh
scripts/lib/board-html.py
skills/dev-cycle/SKILL.md
guides/owner-questions.md
docs/dev-cycle.md
docs/roadmap.md
docs/failure-patterns.md
test/scripts/build-loop-orchestrator.bats
test/scripts/dev-cycle.bats
test/lib/build-loop-fixtures.bash
