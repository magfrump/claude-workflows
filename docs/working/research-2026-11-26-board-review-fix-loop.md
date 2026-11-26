# Research: a full review-fix loop for the cross-project board

- **Goal**: The board's code, as it stands on main, gets the full review-fix loop its four units skipped: every pass a `/code-review` run, every open red and amber row fixed or routed, and the three known defects in `answer-file` (D2, D3, D4) fixed, tests first.
- **Problem framing**: Four board units merged after review by one hand-briefed reviewer per pass, and the one unit a full pass later read had three defects on main; the loop re-reviews all four against main and fixes what it finds. Considered and discarded: "fix the three known defects and stop" (the motive is the owner's answer Q-384, which asks for the full loop on every change that skipped it, and two of the three known defects were found by only one draw each, so more are likely).
- **Project state**: this branch delivers the fixes, their tests, the guide change and one rubric for the loop · loop 1 of five in the roadmap item "Agent: full review-fix loops for the changes that merged on one-reviewer passes" · not blocked (cite: docs/working/briefs/2026-11-26-board-review-fix-loop.md)
- **Task status**: complete (three iterations run; the loop ended at its cap with every red and amber row fixed or routed; iteration 3's fix commit has had no review pass)

Brief: `docs/working/briefs/2026-11-26-board-review-fix-loop.md` (read at 7a8be113). Branch `fix/board-review-fix-loop`, dispatched at 7a8be113. Policy: review.

## What exists

The board is five files and a guide [observed, all read in full]:

- `scripts/board.sh` (202 lines): argument checks, `scrub_reexec`, the owner's identity, `git_harden`, the registry loop (`collect_repo` in a subshell per line, then `render_text`), the footer, the run log, and the `html` call. `answer` and `answer-file` branch off before the loop.
- `scripts/lib/board-collect.sh` (212): reads one repo's main into NUL-ended, tab-joined records (`rec`): `head`, `unreadable`, `main`, `feedback`, `weekly`, `entry`, `end`. `weekly()` and `feedback()` print a line that `collect_repo` records. `TOP` is `git rev-parse --show-toplevel`.
- `scripts/lib/board-answer.sh` (303): `answer` (every check, then plumbing-only commit and compare-and-swap), `run_answer` (maps the subshell's exit; `NOPE=86`), `project_line`, `log_run`.
- `scripts/lib/board-answer-file.sh` (102): `board_line` (lines the listing prints that answer nothing), `entry_line` (splits one entry line), `answer_file` (the loop: header sets `proj`, each answered line goes through `run_answer`).
- `scripts/lib/board-html.py` (265): the page, from the same records.
- `guides/cross-project-board.md` (147) and `test/scripts/board.bats` (1206 lines, 62 cases; all pass at 7a8be113, `scripts/run-tests.sh test/scripts/board.bats`).

The four units and what reviewed them [observed, `git log`, the units' rubrics]:

| Unit | Merge | Changed (board paths) | Reviewed by |
|---|---|---|---|
| board half of `fix/board-weekly-future-date` | f68df711 | +75/−10 | one reviewer, three passes |
| `refactor/board-split` | 7df8055c | +533/−395 | one reviewer, two passes |
| `feat/board-html` | 8d89a32b | +498/−27 | one reviewer, two passes |
| `feat/board-answer-file` | 33abb585 | +355/−30 | one reviewer, three passes; then the measured skill pass (`runs/review-arms/q377-2026-11-25/`, 3 fact-check runs, 4 critics) |

dcb63ad5 (`fix/board-answer-paste-on-early-stop`, +189/−29) changed the same files after them and had a three-iteration skill loop of its own; it is not one of the four units, but its fixes are why some carried rows are already fixed.

The three known defects, each re-read in the code at 7a8be113 [observed]:

- **D2** `entry_line`, `scripts/lib/board-answer-file.sh:41-43`: with no colon in the last column, any column with no blank returns 1 (skip), so `run-the-paste[2]` and `[2]` are skipped silently. Probes G1 and G2 in `runs/review-arms/q377-2026-11-25/grading/grade.bats.txt`.
- **D3** `answer_file`, `scripts/lib/board-answer-file.sh:54`: the header test is `^==\ +(.+)$`; `==/path` fails it, falls through to `entry_line` (2, `IGNORED LINE`), and `proj` keeps the project above. Probe G3.
- **D4** `collect_repo`, `scripts/lib/board-collect.sh:180`, and `weekly()` at `:140-143`: `$TOP` is printed raw; a repo-local `core.worktree` holding a line break gives a multi-line `weekly` record, `render_text` prints it, and the second line parses as an entry line. Probe P14 (`grading/p14-regrade.bats.txt`).

## Invariants

- Exit statuses as the guide documents them (brief AC6): listing 0/1/2; `answer` 0/1/3/2; `answer-file` 3 > 1 > 0, 2 [observed, guide "Exit code" sections, `board.sh:26-36`].
- The existing 62 cases pass unchanged, or each change to one is named and justified (AC6).
- One write path: every answered line goes through `run_answer` (S3) [observed, `board-answer-file.sh:83`].
- Every view renders from `collect_repo`'s records (S3) [observed: `render_text`, `board-html.py records()`].
- No file past the ~400-line cap (S8): the largest is `board-answer.sh` at 303.
- Hermetic tests only (H3): fixtures under `BATS_TEST_TMPDIR`, network tools shimmed (`board.bats` `setup`).
- A boundary fails closed and loudly (H2): a line the answers file cannot read prints `IGNORED LINE` and makes the exit 1; a project line the board will not print says so and counts the project unreadable.
- Nothing outside the board's files: not `scripts/lib/dev-cycle-read.sh`, `scripts/questions.sh`, `scripts/build-loop.sh` (brief, out of scope).

## Prior art

- `docs/working/research-2026-11-25-board-answer-paste-on-early-stop.md` and its rubric: the same code, one unit, a three-iteration skill loop run by a build loop with reports returned as messages. This loop follows its shape (the rubric is the saved record of the passes).
- The stated-copy pattern for a grammar that lives in a file this unit may not edit: `wt_scan`'s comment in `board-answer.sh` ("a stated copy of the worktree scan in land ... keep the two alike"). D2's slug class is a stated copy of `questions.sh check`'s heading rule, pinned by a test.
- `skills/code-review/references/rubric.md`, "Review of code already on main": the rubric lands only with every open red and amber row routed.

## Gotchas

Failure-pattern grep: FP-190, FP-191 (grep -inE 'board|answer-file|ignored line|core\.worktree|show-toplevel|newline|line break|silent(ly)? skip|listing|header' docs/failure-patterns.md; it also returned FP-092, FP-174 and FP-195, which match on "header" and "listing" in other senses)

- FP-190 (a helper inside `$(...)` does not inherit errexit, so its failure went silent): `weekly` and `feedback` are called inside `$(...)` in `collect_repo`; a guard added to `rec` must not depend on errexit inside them. `rec` is called by `collect_repo` itself, outside any substitution.
- FP-191 (a bare command failing under errexit exits 1, the status the refusal printer used): any new command in `answer_file`'s loop that can fail must not end the run; the new code there is `[[ ]]` tests and `printf` only.
- zsh is the session shell: unquoted variables do not split, so multi-path commands run through `bash -c`.
- The reviewers must not see a moving tree: iteration 1's agents read a snapshot clone of 7a8be113 in the scratchpad while the fixes are written here.

## Token estimate (brief AC7)

Stated before any review report came back (the first two fact-check agents had been dispatched minutes earlier; none had reported).

| Step | What runs | Estimate |
|---|---|---|
| Iteration 1, pass P1 (`refactor/board-split`) | 1 fact-check, 4 critics, tech-debt-triage | 0.7M to 0.9M |
| Iteration 1, pass P2 (`feat/board-html` and the weekly unit's board half) | 1 fact-check, 4 critics, tech-debt-triage, ui-visual-review | 0.8M to 1.0M |
| Iteration 2, the final confirming pass, in two file groups (design choice 1) | 2 × (3 fact-check, 4 to 6 critics, 1 run on the critics' claims) | 2.6M to 3.0M |
| Iteration 3, a loop pass over the fixes the final pass causes | 1 fact-check, up to 4 critics | 0.4M to 0.7M |
| **Total** | about 31 agents | **about 5.0M (4.5M to 5.6M)** |

The cycle's estimate was about 2.2M for one unit's loop, "more here". The difference is the final pass: the cycle priced it at one unit's size (1.3M), and here it reads four units' code (design choice 1 says why, and puts the cheaper reading to the owner). Basis: the measured pass, 1,267,118 tokens for 8 agents on a 390-line unit (`runs/review-arms/q377-2026-11-25/results.md`, section 2). Not counted: this session's own reading and writing. Checkpoint rule: past 6.0M of agent tokens the loop stops dispatching and routes what is left.

## Design choice 1: what the loop's passes read (divergent design, Path C, tentative pick)

The skill's loop assumes a branch: loop passes read the delta, and the final confirming pass reads the whole branch at three fact-check runs with the full panel. Here the code is already on main, so "the whole branch" has two readings.

Prior pruning grep: no matches found for [board, final pass, confirming pass, review of code already on main] (`docs/decisions/*.md`, "Pruned candidates" sections).

**Candidates**

1. No first pass for the three units; one final pass over the fixes only.
2. One combined loop pass over the three units' diffs (about 1,540 changed lines), then the final pass.
3. Three first passes, one per unit.
4. Two first passes: `refactor/board-split` alone; `feat/board-html` with the weekly unit's 85 board lines.
5. Two first passes by file group as the code stands (write side, read side), not by unit.
6. A standalone three-run pass per unit as the first pass (no `--loop-pass`).
7. One pass per file (five).
8. Final pass F1: the branch's own diff (`git diff main...HEAD`, the fixes), the skill's literal default.
9. Final pass F2: the four units' code as it stands with the fixes (board paths, 3422221b to HEAD: 1,570 added, 410 removed), split in two file groups by the skill's large-diff rule, each at three fact-check runs with the full panel.
10. Final pass F3: the same scope as F2 in one pass.
11. Final pass F4: the files the fixes touch, whole.
12. Skip a separate loop pass after iteration 1's fixes; the final pass reads them.
13. One loop per unit on four branches (four rubrics).

Health check: 2 to 7 and 13 are all "how the first pass is cut" and 8 to 11 "what the final pass reads"; 1 and 12 change the order instead (dispatch order, not scope). 1 is the do-little option, 6 the ideal-if-free one, 7 and 13 the naive ones.

**Constraints**

- C1 (hard, brief AC4): every pass is a `/code-review` run, `--loop-pass` on all but the final confirming one, which makes three fact-check runs; the three un-passed units get a first pass. success: the rubric's `Fact-check runs:` line shows 1 for each first pass and 3 for the final pass.
- C2 (hard, brief AC2): scope is the four units' merge diffs read against main as it is now. success: every agent's shared context names the unit's merge and tells it to check each finding in the tree at 7a8be113 (or the branch HEAD) and report a fixed one as fixed.
- C3 (hard, review-fix loop): at most three iterations. success: the rubric holds at most three `Iteration N of 3` headers.
- C4 (soft, the skill's large-diff rule): a scope past about 1,000 changed lines is split into passes by file group.
- C5 (soft, S7): a cost cut in the review pipeline is recall-neutral or measured. The loop the owner asked for draws unchanged code four times (once on the first pass, three on the final); a reading that draws it once is a cut.
- C6 (soft, S2): cost scales by passes; no dispatch that buys nothing.
- C7 (soft, S10 and the owner's attention): a wrong guess should not cost the owner a second brief and merge entry.
- C8 (soft, S5): the motive is defects in code that has not reached the host; the measurement found D2 in one fact-check run of three.

**Match**

| # | C1 | C2 | C3 | C4 | C5 | C6 | C7 | Kept |
|---|---|---|---|---|---|---|---|---|
| 1 | ✗ | ✗ | ✓ | ✓ | ⚠ | ✓ | ✗ | no |
| 2 | ✓ | ✓ | ✓ | ✗ | ~ | ✓ | ✓ | no (C4, and 4 costs little more) |
| 3 | ✓ | ✓ | ✓ | ✓ | ✓ | ~ | ✓ | no (a whole panel for 85 lines) |
| 4 | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | **yes** |
| 5 | ~ | ~ | ✓ | ✓ | ✓ | ✓ | ✓ | no (the brief scopes by merge diff; a refactor reads best as its diff) |
| 6 | ✗ | ✓ | ✓ | ✓ | ✓ | ✗ | ✓ | no |
| 7 | ✓ | ~ | ✓ | ✓ | ~ | ✗ | ✓ | no |
| 8 F1 | ✓ | ~ | ✓ | ✓ | ✗ | ✓ | ✗ | yes (survives: the literal reading) |
| 9 F2 | ✓ | ✓ | ✓ | ✓ | ✓ | ~ | ✓ | **yes** |
| 10 F3 | ✓ | ✓ | ✓ | ✗ | ~ | ✓ | ✓ | yes |
| 11 F4 | ✓ | ✗ | ✓ | ✓ | ✗ | ✓ | ✗ | no (whole files the fixes happen to touch is neither reading) |
| 12 | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | **yes** (the final pass reads the fixes at three runs, which is more than a loop pass would; the earlier board loop did the same) |
| 13 | ✗ (one rubric, AC5) | ✓ | ✓ | ✓ | ✓ | ✗ | ✗ | no |

The first-pass cut (4) and the order (12) each dominate. The final pass's scope does not: F1, F2 and F3 survive.

```
┌─ DECISION: what the loop's final confirming pass reads, for code already on main ─┐
│ 3 candidates survived step-3 pruning · scored on the step-4 axes                  │
└───────────────────────────────────────────────────────────────────────────────────┘

  legend   ● strong / low   ◐ partial / medium   ○ weak / high   ✗ fails hard constraint

   #    approach                     effort         risk     coverage      key downside
  ───  ───────────────────────────  ─────────────  ───────  ────────────  ─────────────────────────────
   9  ★ F2 four units, two groups    ○ about 2.8M   ● low    ● 3/3 hard    ○ 1.3M to 1.5M more than F1
   10   F3 four units, one pass      ◐ about 1.7M   ◐ med    ● 3/3 hard    ○ each agent reads about 1,980
                                                                           changed lines, past the
                                                                           skill's ~1,000-line rule
   8    F1 the fixes only            ● about 1.3M   ○ high   ● 3/3 hard    ○ three units' unchanged code
                                                                           is drawn once, not four times
```

```
╭─ [9] F2 four units, two file groups   ★ recommended ──────────────────────────────╮
│ effort    about 2.8M (2 × (3 fact-check + 4 to 6 critics + 1 claims run))          │
│ risk      low                                                                      │
│ coverage  3/3 hard · 4/5 soft (C6 partial)                                         │
│ hypothesis  If chosen, the final pass raises at least one red or amber row in      │
│             code no fix touched, within this loop; counter-evidence = every new    │
│             row sits in a line a fix changed (then F1 would have found the same).  │
│ stress-tests applied                                                               │
│   · Boring alternative → F1 is the boring one; it leaves the motive (single        │
│     draws miss defects) unaddressed for three units, so it stays the runner-up     │
│   · Invert the thesis → argued for F1: the brief says "the final confirming one",  │
│     singular, and prices it at 1.3M. Survives as a reading; hence Path C           │
│   · Failure-driven → F2's new failure is cost overrun; bounded by the 6.0M stop    │
│ key downside  1.3M to 1.5M more than F1, spent before the owner can say            │
╰────────────────────────────────────────────────────────────────────────────────────╯
```

```
▶ recommend [9] F2 · confidence 70% · runner-up [8] F1, axis = cost against draws of unchanged code
```

**Decision (Path C: tentative pick, question for the owner).** Tentative pick: first passes cut as 4, order as 12, final pass F2. Tiebreaker: constraint S7 (no cost cut in the review pipeline without a measured recall check) and the cost of a wrong guess. If F2 is wrong, about 1.4M tokens are spent that F1 would not have spent, and nothing else follows. If F1 were wrong, the owner would get a second brief and a second merge entry for the wider pass, and the code might reach the host first.

**The question, for the cycle to file** (it bears on the four loops still to run, which have the same shape):

When a review-fix loop reviews code already on main, what does its final confirming pass (the one with three fact-check runs and every critic) read? The skill says "the whole branch", which for a normal branch is the change itself. For these loops the branch holds only the fixes, and the change under review is already on main.

Constraint S7 is the line in `docs/constraints.md` that says a cost cut in the review pipeline must be recall-neutral or measured. The figures are for this loop (the board); the other four loops are smaller.

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] The units and the fixes** (picked here) | The final pass re-reads the reviewed units' code as it stands, with the fixes (a unit that already had a three-run pass is read only where it changed since) | About 1.6M tokens for the board, against 1.3M (first put at 2.8M; see "Plan change before iteration 2") | Tokens spent on a second and third look at code the first pass called clean |
| **[2] The fixes only** | The final pass reads the loop's own diff; unchanged code keeps its one first-pass look | Nothing more | A defect only a second draw finds stays on main (the measurement found one such in three draws) |
| **[3] Every unit again, in file groups** | As [1], but a unit that already had a three-run pass is read whole again, and a large scope is split into passes | About 3.2M for the board | Tokens spent re-reading code two three-run passes have already read |

Interim: [1] for this loop, as picked above and narrowed under "Plan change before iteration 2". If the answer differs: nothing here is redone (the tokens are spent); loops 2 to 5 follow the answer.

Pruned candidates. How to read: each entry is `[candidate]: reason`. [1]: gives the three units no first pass. [2]: past the large-diff rule for a saving of one fact-check run. [3]: a full panel for the weekly unit's 85 lines. [5]: scopes by file, not by the merge diffs the brief names. [6]: no `--loop-pass` on a first pass. [7]: five panels. [11]: neither the branch nor the units. [13]: four rubrics where the brief asks for one.

Revisit triggers. How to read: each is an observable condition. If the final pass's new red and amber rows all sit in lines a fix changed (F1 would have sufficed). If a later loop's units total under 1,000 changed lines (F2 and F3 are then the same pass). If the owner answers the question above.

## Design choice 2: where D4 is fixed (divergent design, Path A)

Prior pruning grep: no matches found for [line break, newline, core.worktree, listing].

**Candidates**

1. Nothing (S1 puts a planted git setting outside the threat model).
2. In `collect_repo`: when `TOP` holds a line break, record the project unreadable and stop.
3. In `collect_repo`: when `TOP` holds a line break, use the registry line instead, silently.
4. In `rec`: a record whose text holds a line break is not written; an `unreadable` record naming the line's type goes in its place and the project counts as unreadable.
5. In `render_text`: print line breaks inside a value as a visible mark.
6. In `git_harden` (`scripts/lib/dev-cycle-read.sh`): pin `core.worktree`.
7. In `answer-file`: refuse a line that looks forged.
8. Stop using `--show-toplevel`: build paths from the registry line.
9. A quoted, machine-readable answers file (JSON) in place of the listing's own format.
10. 2 and 4 together.

**Constraints**: H2 (hard; success: a bats case with a line break in `core.worktree` asserts that the listing holds no line starting `Q-` that main's entries do not explain, that it names the gap, exits 1, and that `answer-file` on the saved listing moves no branch). H3 (hard; success: that case runs in `test/scripts/board.bats` with no network and no host). Brief (hard: "keeps a line break out of every path the listing prints"; success: the guard sits where every project line passes). Brief (soft: inside the board's own files; about one line; no hostile-author hardening pass). S3 (soft: one code path). S8 (soft).

**Match**: 1 fails the brief. 3 fails H2 (silent, and the weekly path it prints would be wrong for a subdirectory registration). 5 changes the text of a path silently and guards one renderer. 6 has no constant value that is right for every repo, and sits in a file every gate sources. 7 cannot tell a forged line from a real one. 8 breaks a subdirectory or worktree registration, whose registry line is not the top level. 9 is a new feature. 2 guards `TOP` only: any other record that could carry a line break (a `check_answer` message, say [assumed: not traced]) stays open. 10 is two guards for one job (S3). **4 covers every record with one test at the one place all project lines pass, fails closed and loudly, and is three lines in `scripts/lib/board-collect.sh`.**

```
┌─ DECISION: where a line break is kept out of the listing (D4) ─────────────────────┐
│ 3 candidates survived step-3 pruning · scored on the step-4 axes                   │
└────────────────────────────────────────────────────────────────────────────────────┘

  legend   ● strong / low   ◐ partial / medium   ○ weak / high   ✗ fails hard constraint

   #    approach                    effort        risk     coverage     key downside
  ───  ──────────────────────────  ────────────  ───────  ───────────  ──────────────────────────────
   4  ★ guard in rec                ● 3 lines     ● low    ● 3/3 hard   ◐ the message names the line's
                                                                        type, not the git setting
   2    guard at TOP                ● 2 lines     ◐ med    ◐ 2/3 hard   ○ other records unguarded
   10   both                        ◐ 5 lines     ● low    ● 3/3 hard   ◐ two guards, one job (S3)
```

```
╭─ [4] guard in rec   ★ recommended ─────────────────────────────────────────────────╮
│ effort    3 lines (scripts/lib/board-collect.sh)        risk   low                 │
│ coverage  3/3 hard · 3/3 soft                                                      │
│ hypothesis  If chosen, no listing line starts with text a repo put after a line    │
│             break, for any record type; counter-evidence = a review pass prints a  │
│             forged entry line through a path that does not go through rec.         │
│ stress-tests applied                                                               │
│   · Boring alternative → 2 is the one-liner; it leaves the brief's "every path"    │
│     unmet, so 4 stays                                                              │
│   · Failure-driven → a legitimate record never holds a line break (each is built   │
│     from one line), so the guard cannot hide a healthy project                     │
│ key downside  the owner reads "a weekly line held a line break", and has to look   │
│               in the repo for why; the message says where to look                  │
╰────────────────────────────────────────────────────────────────────────────────────╯
```

```
▶ recommend [4] guard in rec · confidence 85%
```

**Decision (Path A): 4.** Not in `git_harden`, as the brief prefers: the lib is every gate's, and no fixed `core.worktree` value suits every repo. Pruned: [1] the brief asks for the fix. [2] guards one of the records. [3] silent. [5] silent, one renderer. [6] no right constant; another loop's file. [7] undecidable. [8] breaks subdirectory registrations. [9] a feature. [10] two guards. Revisit triggers: if a listing line is ever printed without going through `rec` or `say`; if a record type legitimately needs two lines.

**Changed after the final pass (iteration 2): candidate 10, both guards.** The hypothesis above met its counter-evidence in a different form: no forged line printed, but the feedback line never reached `rec` whole, because `feedback()` keeps only the first line of what `pending` prints. It was shown cut at the break with exit 0, while the guide promised an alarm (rubric A28). So `collect_repo` now also checks the checkout's path, the one known source, and says which lines it withholds; `rec`'s guard stays for every other record. The S3 cost named above (two guards) is accepted for a line that would otherwise be shown wrong in silence.

## Other choices (one line each)

- D2's rule: the brief gives it (skip an unanswered entry only when its last column is a slug by `questions.sh check`'s grammar, `[a-z0-9-]+`); the class is a stated copy with a comment naming its source and a test that reads the class out of `scripts/questions.sh`, since that file is another loop's.
- D3's rule: the brief gives it (a `==` line that is no header clears the project until a good header); the lines below it print `IGNORED LINE N: an answer below the bad header on line M`, so the owner sees why.
- A header whose path matches no registry line stays as it is: each answer under it already prints `NOT WRITTEN … no registry line is PATH` with the line to paste.
- Reviewers read a snapshot clone, not this worktree: two options (snapshot, or wait for them before editing); the snapshot lets the fixes proceed and keeps the reviewed tree still.
- Plan and checkpoint docs: folded into this doc, as the earlier board loop did; one session implements, so a separate checkpoint has no reader.
- `test-strategy`: not invoked; the brief's AC3 and the grading probes (G1, G2, G3, P14) already name the cases, and manual specification follows.

## Plan

Approach: write the failing tests for D2, D3 and D4 from the grading probes, fix each in the board's own files, change the guide, then run the loop: iteration 1 is the carried `answer-file` rubric plus first passes P1 and P2; iteration 2 the final confirming pass in two file groups; iteration 3 a loop pass over the fixes the final pass causes.

Steps (each one commit):

1. `test(board)`: three failing cases in `test/scripts/board.bats` (below). About 45 lines.
2. `fix(board)`: D2 and D3 in `scripts/lib/board-answer-file.sh` (about 12 lines), D4 in `scripts/lib/board-collect.sh` (about 4 lines), the header comments that state the rules.
3. `docs(board)`: `guides/cross-project-board.md`, the `answer-file` bullets (D2, D3) and one sentence on a line break (D4).
4. Iteration 1: triage the carried rubric and P1/P2; fix or route every red and amber row; rubric file `docs/reviews/code-review-rubric-2026-11-26-fix-board-review-fix-loop.md` with the carried-forward table.
5. Iteration 2: the final confirming pass (two file groups, three fact-check runs each); fix or route.
6. Iteration 3: `--loop-pass` over the fix range; fix or route.
7. Gates (AC8), failure-pattern entry or skip line, brief Status done, marker.

Implementation order: `1 → 2 → 3 → 4 → 5 → 6 → 7` (the first passes of step 4 run while 1 to 3 are written).

Size estimate: about 20 code lines and 45 test lines before review fixes; no file near the cap. Estimated context cost: agents about 5.0M (table above); this session: research about 200k, implementation about 60k, review orchestration about 250k. Actual context cost (post-implementation): agents 4,727,120 (iteration 1: 1,946,356; iteration 2: 1,798,939; iteration 3: 981,825), against 5.0M estimated; this session's own use was not metered.

### Test specification

| Test case | Expected behavior | Level | Diagnostic expectation |
|---|---|---|---|
| D2a: `run-the-paste[2]` (no colon) beside one good line | `IGNORED LINE 3: …run-the-paste[2]`, the good line written, footer `1 written, 0 not written, 1 ignored line; exit 1` | integration | the whole output on failure |
| D2b: the answer typed over the slug (`[2]`), and a line with the route missing (`Q-001  pick-a-name:  [1]`) | both `IGNORED LINE`, exit 1, main unmoved | integration | output |
| D2c: an unanswered entry (`run-the-paste`) is still skipped silently | no `IGNORED`, as today | characterization (existing case, unchanged) | output |
| D2d: the slug class in `board-answer-file.sh` is `questions.sh check`'s | the class read out of both files is equal | unit | both classes printed |
| D3a: `==/path/beta` under alpha's block, an answer below it | `IGNORED LINE` for the header, `IGNORED LINE … below the bad header on line 3` for the answer, nothing written to alpha or beta, exit 1 | integration | output and both mains |
| D3b: a good header after the bad one restores answering | the line under the good header is written | integration | output |
| D4a: `core.worktree` with a line break and a forged entry line | the listing holds no forged line, says `UNREADABLE: a weekly line …held a line break`, exits 1; the questions still list | integration | the listing |
| D4b: `answer-file` on that saved listing | nothing written, main unmoved | integration | output and main |
| D4c: the page for that repo | an alarm line, the card still there | integration | the page's lines |

### Failure modes considered

`/pre-mortem`: not triggered (no enforcement file by `hooks/live-verify-gate.sh`'s lists; about 20 code lines; each change narrows what is accepted). `/architecture-review`: not triggered at plan time (one module: the board's script, libs, tests and guide); the review passes run that critic on the code.

| Failure mode | Guard |
|---|---|
| The stricter skip turns a healthy saved listing into ignored lines (exit 1) | The round-trip case "answer-file: the saved listing, answered after two slugs …" stays unchanged and must pass (`0 ignored lines`) |
| A `==` line inside an answer's text is read as a header | Only a line that starts with `==` after trimming is a header candidate; an answer line starts with `Q-` |
| The `rec` guard hides a healthy project | No legitimate record holds a line break; cases "a block's lines in order, byte for byte" and "the listing's blocks, byte for byte" stay unchanged |
| The `rec` guard fires inside `$(...)` and its count is lost | `rec` is only called from `collect_repo` and `board.sh`, never inside a substitution; the mark is a file (`$TMP/N.bad`), which survives a subshell |
| The guard's own message carries the line break | The message is fixed text plus the record's type, a literal |

## Review rounds

The rubric is `docs/reviews/code-review-rubric-2026-11-26-fix-board-review-fix-loop.md`; row IDs below are its. Declined rows are in `docs/reviews/override-log.md` (33 rows dated 2026-11-26 for this branch, two of them the machine-written rows for commit messages).

**Iteration 1 of 3** (1,946,356 agent tokens; estimate 1.5M to 1.9M). The carried `answer-file` rubric, and two `/code-review --loop-pass` runs read against a snapshot clone of 7a8be113: P1 on `refactor/board-split` (one fact-check agent, five critics; 931,711 tokens) and P2 on `feat/board-html` with the weekly unit's board half (one fact-check agent, six critics; 1,014,645 tokens). Neither fact-check found a behavioural red, so neither pass short-circuited. What came back, beyond D2, D3 and D4:

- Behaviour, fixed in 0a8fb381: `board.sh html` replaced any file at `OUT` (A21, the one Medium); a stop before the head printed under the project above, and a status of 3 was trusted as "reason recorded" (A13, A15); the two renderers refused different records (A16); the page told an alarm by the text's opening words (A17); a relative `BOARD_REGISTRY` was read against `/` (A22); `html` took `--help` as a file name (C21); the exit trap could leave the run's temp directory (A1, carried); a long note made the page scroll sideways (C31).
- Wording and tests, fixed in 0a8fb381: A3, A4, A5, A9, A10, A14, A18, A19, A20, A23, C7, C12, C13, C27, C32.
- Acknowledged or declined, each with an override-log row: A2 (the listing's grammar in two files: tied by a read-back case, not merged), A12, A24, and 28 green rows.

One choice made in this iteration, with two options: A21's check sits in `scripts/lib/board-html.py`, where the page's mark is defined (one place for the mark, S3), so the refusal is exit 1 after the listing prints; the other option, a check in `scripts/board.sh` with exit 2 before any repo is read, needs the mark in two files.

Changes to existing test cases (brief AC6), each for a named reason: two renamed (A3, A10); "weekly: unpinned ..." gains the local-date check its name claimed (A20); "a read that stops part way ..." gains the stop-at-once and status-3 cases (A13, A15); "html: a render or write that fails ..." starts from an old page that carries the page's mark (A21 refuses any other file), its fake read writes no head (the loop does, A13), and it checks the listing's line for the bad record (A16); the no-LLM guard also greps the renderer (C12). Every other existing case is unchanged and passes (70 of 70 at 0a8fb381).

Size after iteration 1: 465 code lines against main (pr-prep step 1a's count; the loop's limit is about 800).

Token estimate, revised after iteration 1: the first passes cost about 150k an agent whatever the scope's size, so a final pass in two file groups would be about 3.2M (not 2.6M to 3.0M) and the loop about 5.7M, close to the 6.0M stop.

**Plan change before iteration 2 (design choice 1, the final pass's scope).** The tentative pick stands (the final confirming pass reads the units' code as it stands, not only the fixes), but it runs as one pass, not two file groups. The reason is what the write-side group would have re-read: `scripts/lib/board-answer-file.sh` and the `answer-file` unit's changes had their three-run pass with every critic on 2026-11-25 (the carried rubric), and `run_answer` had one in the early-stop loop; the rest of `scripts/lib/board-answer.sh` is code the split moved byte for byte (P1's fact-check compared the three versions by execution) from units older than this loop's four. So the final pass reads, at three fact-check runs with every critic:

- the read side as it stands at the branch's head: `scripts/board.sh`, `scripts/lib/board-collect.sh`, `scripts/lib/board-html.py`, with their guide sections and tests (the split, html and weekly units with the fixes); and
- this branch's whole diff (`git diff main...HEAD`), which holds every change to the write side since its own three-run pass, and the loop's records.

Every unit then has a first pass and a three-run pass with the full panel, and each fix is read at three runs. Estimate for the final pass: about 1.6M (three fact-check runs, six critics, one run on the critics' claims); the loop: about 4.2M with an iteration-3 loop pass. This is over the skill's ~1,000-changed-lines rule for one pass (constraint C4, soft): the read side is about 750 code lines plus the branch's 465, and iteration 1 showed agents covering units of 600 to 930 changed lines in one pass. The question for the owner keeps its three options; option [1]'s cost for the board is now about 1.6M, not 2.8M.

**Iteration 2 of 3** (the final confirming pass; 1,798,939 agent tokens against an estimate of about 1.6M; 3,745,295 for the loop so far). `/code-review` with no `--loop-pass`, reviewed at 13562ca9: three fact-check replicates, six critics, one run on eleven routed claims. Not clean: 3 red, 12 amber and 14 green rows, all new numbers (R5 to R7, A26 to A37, C36 to C49).

- Red, fixed in 06cdbbec. R7 (security, High, executed): a header mangled in a way that does not start `==` (`= PATH`) left the project above in force, so the answer below went to that repo; D3's fix had covered only `==` lines. R6 (fact-check, one replicate of three, and API consistency): slug-shaped typos (`done` over the slug, `run-the-paste2`, a lost route) were skipped silently; the first iteration had deferred one form of this as C34. R5 (fact-check, security, API, performance, architecture): the page check added for A21 hung on a FIFO at `OUT`, passed any file that quoted the mark, and refused only after the whole read.
- Amber, fixed in 06cdbbec: the two readers of the record format still differed on one record (A26); a project's state sat in its records, two side files and a status with two meanings (A29, A30: now the records and one status of the collector's own); the guide promised an alarm the code did not give for a feedback line (A28); a comment claimed more for the read-back case than it checks (A27, with A2's note); four smaller wording rows (A31 to A34, A36). A35 is the first fix commit's message, which cites green rows by wrong numbers: it cannot be edited. A37 is a critic's own claim ("linear"), narrowed by the run on routed claims; no repo text carries it.
- Green: 6 of the pass's 14 fixed (C36, C37, C38, C41, C42 in part, C49), 8 declined or deferred with override-log rows (C39, C40, C43 to C48); and two of iteration 1's rows, which the final pass reopened, fixed (C34, C35).
- The hypothesis recorded for design choice 1 held: the final pass raised red and amber rows in code no fix had touched (R7 in `answer_file`'s handling of unreadable lines; A33 in `find_harness`; A31 and A32 in guide text from the units), so a final pass over the fixes alone would not have found them. Five of its six Incorrect verdicts, though, were on prose the first iteration's fixes had added (tech-debt-triage's item 2).

Design choices made in iteration 2 (divergent design, each Path A, short fields; the constraints are those of design choices 1 and 2, with the brief's "keep the exit statuses the guide documents"):

- **Choice 3, how a slug-shaped typo is caught (R6).** Candidates: (1) the guide lists the forms and the code stays; (2) the route column must look like a route; (3) the line's slug is compared with the entry's on main; (4) the line's route and slug are both compared with main's row; (5) the whole line is compared with what `render_text` would print; (6) every entry line with no answer under a known project must match an open entry, else `IGNORED`. Pruned: (1) leaves an owner's answer dropped in silence (H2); (2) misses `done` typed over the slug under a good route, and (3) misses text typed over the route while the slug stays; (5) restates the listing's format a fourth time (S3); (6) turns an older listing, saved before an entry was answered, into a run of ignored lines and exit 1. **Chosen: (4)**, read through `read_main` and `open_rows`, the board's own reader (S3), once per project and file. Revisit: if a run over a large file is slow (one read per project); if `open_rows`'s columns change.
- **Choice 4, which unreadable lines end the project above them (R7).** Candidates: (1) only lines starting `==` (as after D3); (2) also lines starting `=`; (3) any line the board cannot read; (4) any such line that does not start `Q-`; (5) refuse the whole file on the first unreadable line. Pruned: (1) is the defect; (2) misses `# == PATH` and `-- PATH`; (3) makes one mistyped answer line silence every answer below it in its own project; (5) writes nothing for a file with one typo, where the lines above it are sound. **Chosen: (4)**: a line that starts `Q-` is an entry of the project it sits in, and anything else unreadable may have been a header. Not covered, and not coverable from the file alone: a header deleted outright (the slug check is what stands behind it). Revisit: an owner report of an answer written to the wrong project.
- **Choice 5, how the loop learns that the collector recorded its reason (A29).** Candidates: (1) status 3, as at main; (2) status 3 and a last record of type `unreadable` (iteration 1); (3) a `stop` record type; (4) a marker file beside the records; (5) a status of the collector's own. Pruned: (1) and (2) give one value two meanings; (3) adds a type both renderers must learn; (4) adds a side file where A30 removes two. **Chosen: (5)**, `RECORDED=87`, the pattern `NOPE` already uses in `scripts/lib/board-answer.sh` (S3). Revisit: a command in the read's path that can exit 87.
- **Choice 6, where the "may this file be replaced" check runs (R5).** Candidates: (1) in the renderer at write time only (iteration 1); (2) in `board.sh`, with the mark written there too; (3) `board.sh` asks the renderer before the read, and the renderer asks itself again at the write; (4) require a `.html` suffix. Pruned: (1) refuses after the whole read, with exit 1 where the other bad-`OUT` cases give 2; (2) puts the mark in two files (S3); (4) protects no existing `.html` file and breaks `BOARD_HTML=page`. **Chosen: (3)**: one place knows what a page is, and the refusal comes first. Cost: one more start of `python3` per `html` run (about 8 ms).

Changes to existing test cases in iteration 2 (brief AC6): "answer-file: a typo or an answer before any header ..." puts its good answer above the stray words and expects the answer below them refused (R7 changes that behaviour on purpose); "html: a render or write that fails ..." starts from a page the board wrote and feeds four more malformed records (R5, A26); the two fake reads of "html: a render or write that fails ..." drop their `N.count` writes, and the fake read of "a read that stops part way ..." returns `RECORDED` (A29, A30); "feedback: pending failing ..." gains the run that prints nothing (C49). 70 of 70 pass at 06cdbbec.

Size after iteration 2: 702 code lines against main (pr-prep step 1a's count again: lines added plus lines removed outside `docs/`, guide and tests included; the loop's limit is about 800).

**Iteration 3 of 3** (a loop pass over `13562ca9..5ddd40f6`; 981,825 agent tokens; 4,727,120 for the loop against the 5.0M estimated). One fact-check run and six critics on the final pass's fixes. Not clean: 1 red, 8 amber, 10 green (R8, A38 to A45, C50 to C59), fixed in 0a15ed00 but for A40 (acknowledged) and three green rows (declined).

- R8 (API consistency, Breaking, executed): R5's stricter page check refused a page written before pages carried the generator line, and since the check moved before the read that stopped the whole run. Such a page is now accepted.
- A38 (security, Medium, executed): a header run onto the end of a line the listing prints was skipped with that line, so R7's rule never saw it.
- A39 (architecture, security, fact-check): A29's own status was trusted with no record behind it; a read that leaves neither an end record nor a reason is now named and counted.
- A40 (architecture, tech-debt-triage): `main_rows`, added for R6, is a third copy of "read a project's main", and silent when the read fails. Acknowledged with a TODO, not fixed: see "For the dev cycle".
- A41 to A44: wording (what an ignored line does to the lines below it; "not a day"; two guide sentences; two figures in this doc).

**How the loop ended.** At the cap of three iterations, by the review-fix loop's first exit condition (no red row open, every amber row fixed or acknowledged with a note), not on two clean passes: no pass of this loop was clean. Each iteration's review found less than the one before by count of red and amber rows (iteration 1: 4 red carried or added and 25 amber; iteration 2: 3 and 12; iteration 3: 1 and 8), but each also found a defect in the fixes of the one before (R5 in A21's fix; R8 in R5's; A39 in A29's). The last fix commit, 0a15ed00, has been read by no review pass. It has its cases (70 of 70 pass), six mutants of it each fail a case, and the lite fix-drift check over it returned one unverified-claim finding, which was checked and is true (the guide's "a symlink to a directory is refused as a directory is": `scripts/board.sh` tests `-d`, which follows the link).

The lite fix-drift check was not run after iteration 1's fixes (an omission): the final pass's three fact-check runs read those fixes. It ran after iteration 2's (no findings) and iteration 3's (above).

Size at the end: 760 code lines against main (pr-prep step 1a's count; the loop's limit is about 800).

## Verification

Run at 0a15ed00, in this worktree, outputs kept in the session's scratchpad (not committed):

- `scripts/run-tests.sh test/scripts/board.bats`: 70 of 70, exit 0 (62 cases at 7a8be113; 8 added, 10 changed as named under "Review rounds").
- `scripts/hermeticity-lint --root .`: exit 0.
- `shellcheck -x -S warning` on `scripts/board.sh`, the three bash libs and `test/scripts/board.bats`: no output. `scripts/health-check.sh` runs shellcheck over the whole repo; its result is in the line below.
- `scripts/confine-tests.sh --probe`: exit 3, first line "confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run.", so the suite ran unconfined through `scripts/run-tests.sh`, with the hermeticity lint (brief AC8).
- `scripts/health-check.sh`: exit 0, "All checks passed" (the whole gate, shellcheck over the repo included), run at 0a15ed00 with this doc, the rubric and the override log as the next commit has them but for this section's last edits and the brief's status line.
- Line counts: `scripts/board.sh` 243, `scripts/lib/board-answer-file.sh` 182, `scripts/lib/board-answer.sh` 305, `scripts/lib/board-collect.sh` 260, `scripts/lib/board-html.py` 325 (the cap is about 400).

## Rollback

`git revert -m 1 <this branch's merge commit>` on main. The change touches no schema, data or installed state: the board reaches the host only at the next release (`install.sh`'s `scripts` payload), so a revert before that release needs nothing else, and after it the next release carries the revert.

## Files read

Last verified: 2026-11-26

docs/working/briefs/2026-11-26-board-review-fix-loop.md
scripts/board.sh
scripts/lib/board-answer.sh
scripts/lib/board-answer-file.sh
scripts/lib/board-collect.sh
scripts/lib/board-html.py
scripts/lib/dev-cycle-read.sh (scrub, scrub_reexec, git_harden, isweekly, realday)
scripts/questions.sh (check's heading rule)
guides/cross-project-board.md
test/scripts/board.bats (setup, the answer-file cases, the weekly cases; every case name)
runs/review-arms/q377-2026-11-25/results.md
runs/review-arms/q377-2026-11-25/grading/
runs/review-arms/q377-2026-11-25/skill-pass/code-review-rubric-2026-11-25-feat-board-answer-file.md
skills/code-review/SKILL.md
skills/code-review/references/rubric.md
workflows/research-plan-implement.md
workflows/pr-prep.md (to step 3)
workflows/review-fix-loop.md
workflows/divergent-design.md
docs/constraints.md (as quoted in the dispatch)
docs/failure-patterns.md (grep)
docs/reviews/override-log.md (rows naming the board)
docs/reviews/code-review-rubric-2026-11-20-board-weekly-future-date.md
docs/reviews/code-review-rubric-2026-11-23-board-split.md
docs/reviews/code-review-rubric-2026-11-24-feat-board-html.md
docs/reviews/code-review-rubric-2026-11-25-fix-board-answer-paste-on-early-stop.md (head)
docs/roadmap.md (the item this brief comes from)
hooks/live-verify-gate.sh (the enforcement lists)
scripts/lib/dev-cycle-read.sh (check_answer's reads, as context for the passes)
scripts/build-loop.sh (--check, the rubric lines)
skills/code-review/references/override-log.md
docs/reviews/code-review-rubric-2026-11-26-fix-board-review-fix-loop.md

## Every finding and what was done

112 rows: 8 red (all fixed), 45 amber (36 fixed, 3 acknowledged with a revisit trigger, 2 declined, 4 on commit messages that cannot be edited), 59 green (23 fixed, 30 declined, 6 deferred). The rubric (`docs/reviews/code-review-rubric-2026-11-26-fix-board-review-fix-loop.md`) has each row whole, with its source and note; `docs/reviews/override-log.md` has a row for each one declined (49 rows for this branch, two of them struck). The text below is cut from the rubric's cells.

| Row | Finding | What was done |
|---|---|---|
| R1 | `run_answer` turned errexit back on after the `answer` subshell, so on the "the board stopped" path the whole `answer-file` run ended | Fixed on main before this loop: 693117be in the unit, then 777d4e0e (dcb63ad5) |
| R2 | D2: an entry line whose last column has no blank and no colon was read as an unanswered entry and skipped with nothing printed | Fixed 8ff0974f: unanswered only when the column is a slug by `questions.sh check`'s class |
| R3 | D4: a line break in a repo's `core.worktree` reached the listing through the `weekly` line's `$TOP` | Fixed 8ff0974f: `rec` writes no record holding a line break |
| R4 | D3: a line starting `==` that is no valid header printed `IGNORED LINE` but left the project above it in force, so the answers below it were written … | Fixed 8ff0974f: such a line clears the project until a good header; test 7478f401 |
| R5 | The page's "may this file be replaced" check (added for A21) opened whatever sat at `OUT` | Fixed 06cdbbec: `OUT` is opened without blocking and must be a regular file that starts with … |
| R6 | An answers-file line shaped as an entry left unanswered was skipped whenever its last column was slug-shaped, so `done` typed over the slug, … | Fixed 06cdbbec: while an entry's ID is open on the project's main, a line left unanswered must … |
| R7 | An answers-file header mangled in any way that does not start `==` (`= PATH`, one `=` lost; `# == PATH` | Fixed 06cdbbec: any line the board cannot read that does not start `Q-` ends the project above … |
| R8 | A page written by the board before pages carried the generator line (main's `html` writes such a page) was refused as "not a page board.sh html … | Fixed 0a15ed00: a regular file that starts with the same first lines without the mark, then … |
| A1 | `answer_file` points the global `TMP` at one directory per line, and the EXIT trap read `TMP`, so an exit while a line ran left the run's temp … | Fixed 0a8fb381 |
| A2 | The listing's format is printed in one place (`render_text`, the footer) and parsed by hand-written patterns in another (`board_line`, `entry_line`), … | Acknowledged |
| A3 | "`--dry-run` runs every check" (guide, the comment at the dry-run exit, a test name): it runs the checks before the first write | Fixed 0a8fb381 |
| A4 | The guide's "Each answer goes through `answer` itself" and the lib header's "This file only parses" | Fixed 0a8fb381 |
| A5 | Two header blocks described the code before the unit: `scripts/board.sh`'s exit-2 list left out the unreadable answers file | Fixed 0a8fb381 |
| A6 | The `answer-file` research record's Verification line pointed to a commit log that records no test run | Fixed on main before this loop |
| A7 | Sentences R1 made false (the record's "the loop can call it under `set +e`", the guide's "`3` ... | Fixed on main before this loop |
| A8 | `entry_line`'s comment said it returns 1 for "an entry with no `: TEXT`"; `slug:` with nothing after it returns 0 and is refused as an empty answer | Fixed 8ff0974f |
| A9 | The guide gave the footer as "`I ignored lines`"; the code prints `1 ignored line` for one | Fixed 0a8fb381 |
| A10 | The test name "... refuses the listing and the answer ..." left out the `answer-file` mode the case checks | Fixed 0a8fb381 |
| A11 | Commit 54b7b020's message says "any other line prints IGNORED LINE N", "Exit 3 > 1 > 0" and "stop after every check" | Accepted-immutable |
| A12 | A critic's endorsement, refuted: per-answer cost does grow with the loop. Each written answer adds loose git objects, and `gitdir_link` forks one … | Acknowledged |
| A13 | A read that stops before its first record printed its `UNREADABLE` line under the project above, with no head, and gave the page a card with no path | Fixed 0a8fb381 |
| A14 | The Trust paragraph and the guide: "every git call runs under the lib's git_harden" and "everything printed passes through the lib's scrub". | Fixed 0a8fb381 |
| A15 | A status of 3 from the per-repo read was taken as "the reason is recorded": a bare command failing with 3 under errexit left the project's head with … | Fixed 0a8fb381 |
| A16 | The record format has two readers that refuse different things: the page checks field counts, the final NUL and the type | Fixed 0a8fb381 |
| A17 | Whether a feedback or weekly line is an alarm was not in its record: the collector knew (a return code, `$TMP/N.bad`), and the page guessed again … | Fixed 0a8fb381 |
| A18 | The guide: the page "never shows anything the listing does not". It adds each entry's `Opened:` date and age, and cuts long fields at a different byte | Fixed 0a8fb381 |
| A19 | `opened_of`'s comment: "empty for an entry not in that file (a watch)". A watch never reaches `opened_of` | Fixed 0a8fb381 |
| A20 | The test name "weekly: unpinned, today is the local date" claimed more than the case checked: a board that took the UTC date passed it | Fixed 0a8fb381 |
| A21 | `board.sh html` replaced any existing file at `OUT` with the page. `html my-answers.txt`, typed for `answer-file my-answers.txt`, turned the owner's … | Fixed 0a8fb381 |
| A22 | A relative `BOARD_HTML` or `OUT` is taken from the caller's directory; a relative `BOARD_REGISTRY` was read after `cd /`, so `BOARD_REGISTRY=reg` … | Fixed 0a8fb381 |
| A23 | The page keeps its own copy of the scrub's drop set and line cut (code points in Python, bytes in Perl), held in step only by a comment on one side | Fixed 0a8fb381 |
| A24 | Two dated research records are stale against main: the split's lists the entry record as `entry ID ROUTE SLUG` (it gained `OPENED` with the page) | Won't-Fix |
| A25 | Commit 06cfbfc5's message gives `scripts/board.sh` 159 lines; it had 160 | Accepted-immutable |
| A26 | The two readers of the record format still refused different records: the listing wanted a `main` record's count in digits and its day non-empty | Fixed 06cdbbec |
| A27 | `render_text`'s comment said the read-back case "fails until that file knows" any line kind added or reworded. | Fixed 06cdbbec |
| A28 | The guide said a feedback line holding a line break is replaced by the `UNREADABLE: … held a line break` line. | Fixed 06cdbbec |
| A29 | `unreadable` meant both "the read stopped, here is why" and "one line failed", and A15's fix read a last `unreadable` record as the first | Fixed 06cdbbec |
| A30 | "This project is unreadable" was held in three channels (the read's status, `$TMP/N.bad`, the records) with five writers, and its shown count in two … | Fixed 06cdbbec |
| A31 | The guide's list of the `UNREADABLE` forms a project can show read as complete; the collector records four more | Fixed 06cdbbec |
| A32 | The guide: "every other line the board prints" is skipped by `answer-file`. Two of the board's error lines (`board | Fixed 06cdbbec |
| A33 | `find_harness`'s comment: "one a file, the other a non-file, refuses". A path under a symlinked `guides/` or `scripts/` reads as not there, and such … | Fixed 06cdbbec |
| A34 | The new case's name said the two drop sets "agree code point by code point"; it fed 190 sampled points, and a mutant that removed U+E0041 from the … | Fixed 06cdbbec |
| A35 | Commit 0a8fb381's message cites green rows by numbers this rubric does not use (C23, C33, C34, C14, C15, C29 for C21, C31, C32, C7, C13, C27) and … | Accepted-immutable |
| A36 | The lib's header said a skipped entry line "ends at its slug"; the code skipped any line whose last column was slug-shaped | Fixed 06cdbbec |
| A37 | A critic's endorsement, narrowed: the page's renderer does "work linear in the number of records". | Won't-Fix |
| A38 | `answer-file` skips a line the listing prints by its first words, before the rule that an unreadable line ends the project (R7) | Fixed 0a15ed00 |
| A39 | A29's fix trusted the collector's own status: a status of 87 with nothing recorded printed the project's head alone, exit 0, "0 unreadable", while … | Fixed 0a15ed00 |
| A40 | `main_rows` (added for R6) is a third statement of "find a project's main and read its open rows", beside `answer` and `collect_repo`, and the only … | Acknowledged |
| A41 | The bare `IGNORED LINE N: LINE` now had two fates under one wording: a line starting `Q-` is ignored alone, any other ends the project above it, and … | Fixed 0a15ed00 |
| A42 | The record list said both readers refuse "a main record that is not a day and a count in digits" | Fixed 0a15ed00 |
| A43 | Two guide sentences from iteration 2: "A symlink at `OUT` is the one exception" (a symlink to a directory is refused as a directory), and "Every such … | Fixed 0a15ed00 |
| A44 | The research doc's iteration-2 record: "the fake reads in three cases drop their `N.count` writes" (both writes sat in one case), and "7 fixed" … | Fixed in the commit that adds this row |
| A45 | Commit 06cdbbec's message repeats A44's "three cases" and A42's "not a day and a count", and says R6 adds "one read of a project's main per answers … | Accepted-immutable |
| C1 | Each answered line gets its own temp directory with a full copy of the project's questions docs, removed only at exit | Won't-Fix: each write moves main, so each line re-reads; A1's fix makes the removal certain. |
| C2 | Each answered line re-reads and re-checks its project's doc set, and the registry is scanned twice a line | Won't-Fix: required, as the critic said. Override-log row |
| C3 | `--dry-run` is accepted only as the last argument and has no `-n` | Won't-Fix: the board has no flag parser; one fixed form. Override-log row |
| C4 | "Answers file" also names the owner's `docs/human-author/answers-NAME` files | Won't-Fix: the guide's section title and the usage line make the sense plain. Override-log row |
| C5 | On `--dry-run`, a refused line still prints "Paste this into that repo's session instead" | Won't-Fix: the refusal is `answer`'s own, unchanged by the mode (S3). Override-log row |
| C6 | The write core branches on flags only one caller sets (`DRY`, `WANT_SLUG`) | Won't-Fix: two flags, both reset by `board.sh` before use. Override-log row |
| C7 | The three files share about fifteen globals and the new lib's header lists two | Fixed 0a8fb381: each lib's header lists what it reads from `board.sh` |
| C8 | No test covered either "the board stopped" branch | Fixed on main before this loop (693117be, 3caf60e9) |
| C9 | Two registry lines that reach one repo are not seen as a duplicate: the first is written, the second refused as already answered | Won't-Fix: the second refusal is printed with its reason. Override-log row |
| C10 | The record's `Branch:` line could not be checked in the measurement's clone | Won't-Fix: an effect of the measurement's clone; the branch merged at 33abb585. |
| C11 | The split's research record: "113 calls matching" cannot be re-counted; no call log is committed | Won't-Fix: history; the fact-check's own comparison reached the same result. Override-log row |
| C12 | The no-network guard grepped the bash files but not `scripts/lib/board-html.py`, and misses quoted or indirect names | Fixed 0a8fb381: the case also greps the renderer for modules that open a socket or run a … |
| C13 | Counts cross the per-repo subshell in side files no comment listed; `N.count` repeats the `end` record | Fixed 0a8fb381 (the header listed them), then 06cdbbec (A30): `N.count` and `N.bad` are gone |
| C14 | `trim` lives in the reading half and the write half uses it; the run-log path is written in two files | Won't-Fix: no behaviour depends on it. Override-log row |
| C15 | A project's head now prints only after its whole read, not before it | Won't-Fix: about 0.16 s a repo; records before rendering is the split's design. |
| C16 | `wt_scan` is a hand-kept copy of the worktree scan in `land` (`scripts/build-loop.sh`); nothing compares them | Deferred: the other copy is gate code in another loop's file. Revisit trigger |
| C17 | `behind` reads `answer`'s locals through bash's dynamic scope | Won't-Fix: its two callers are inside `answer`. Override-log row |
| C18 | The registry's line grammar is written in three readers | Won't-Fix: one `trim` and one comment rule; harmless differences. Override-log row |
| C19 | An exception in the renderer outside the three it handles would exit 1 through a traceback, its last line shown with no `board-html:` prefix | Won't-Fix: exit 1, the old page kept, the exception named. Override-log row |
| C20 | If `date` cannot run for the newest edition, the weekly walk skips it and shows an older one with exit 0 | Deferred: `realday` is another loop's file. Revisit trigger |
| C21 | `html` took any second argument as the page's path: `--help`, `--dry-run`, `-` | Fixed 0a8fb381: an `OUT` starting with `-` is refused, exit 2 |
| C22 | The run log does not tell an `html` run, or a page not written, from a listing | Won't-Fix: the page's failure is printed and sets the exit. Override-log row |
| C23 | The page highlights the exit-neutral "feedback not compared" note but not the exit-neutral weekly skip note | Won't-Fix: documented in the guide. Override-log row |
| C24 | One `weekly UNREADABLE` line mixes a repo-relative path with an absolute one | Won't-Fix: each form follows its own precedent. Override-log row |
| C25 | The page gets the weekly link by parsing the printed line with a regex; only the link with no skip note is tested | Deferred. Revisit trigger: the weekly line's wording changes. Override-log row |
| C26 | `template()` prints the listing's entry-line format a third time (Python pads by characters, bash by bytes; routes are ASCII by `questions.sh check`) | Won't-Fix: a byte-for-byte case holds the pair. Override-log row |
| C27 | No case pinned `opened_of`'s "an awk failure stops the read"; the board relies on the third line of `ANSWER_AWK`'s output, which the lib does not … | Fixed 0a8fb381: new case "an Opened: date that cannot be read stops the project's read ..." … |
| C28 | The column rule is stated in code, in the page's footer and in the guide; 7 is a bare literal | Won't-Fix: code and footer sit in one file and a case checks the boundary. Override-log row |
| C29 | `opened_of` re-parses the live questions file once per shown entry, in the listing too, for a date `check_answer` has just parsed | Deferred: the cheap fix is in `check_answer` (another loop's file). Revisit trigger |
| C30 | The tests copy the list of board libs by hand (seven times at 7a8be113) | Deferred. Revisit trigger: the next file added beside `board.sh`. Override-log row. |
| C31 | A long registry note at the top of the page (outside any card) made the whole page scroll sideways on a phone | Fixed 0a8fb381: the wrap rule is on `body`, with `word-break:break-word` beside it |
| C32 | The page has no `main` landmark and its column sections have no accessible name | Fixed 0a8fb381 in part: `<main>`. The sections stay unnamed (the heading outline is sound). |
| C33 | The scrollable answers block cannot be focused, so a keyboard user of Safari cannot scroll it | Won't-Fix: the block's lines are under 80 columns unless a path is long. Override-log row |
| C34 | New with the D2 fix: text typed straight onto a slug that leaves it a slug (`run-the-paste2`, no colon) still reads as an entry left unanswered | Fixed 06cdbbec (R6): the final pass found the class wider and rated it a defect, so the … |
| C35 | New with the D4 fix: with a harness repo registered, the feedback line of a repo whose top-level path holds a line break is cut at the break (one … | Fixed 06cdbbec (A28): the guide promised an alarm here, so the path is caught in … |
| C36 | The local-date case's retry loop judged by its loop counter, so it would fail falsely when the first two tries rolled over a date and the third passed | Fixed 06cdbbec: a flag set on success |
| C37 | An `OUT` shaped like a flag got the generic usage line, with no reason | Fixed 06cdbbec: `html takes no flag: --help (./--help names a file of that name)` |
| C38 | A relative `TMPDIR` was resolved against `/`, where `OUT`, the answers file and now `BOARD_REGISTRY` resolve against the caller's directory (stood at … | Fixed 06cdbbec |
| C39 | The bare `IGNORED LINE N: LINE` gives no reason and no fix, and the D2 typos land in it | Won't-Fix: three existing cases pin the wording, and the guide lists what lands there. |
| C40 | `BOARD_HTML=-x` and `html ""` are accepted (the flag rule covers the argument only; an empty argument takes the default) | Won't-Fix: a variable cannot be a mistyped flag, and every override falls back when empty. |
| C41 | An empty column on the page shows only its heading, so "nothing waiting on you" is left to infer (stood since the page was added) | Fixed 06cdbbec: an empty column says `none` |
| C42 | Rules restated in a comment, the guide and a docstring drift: five of this pass's six Incorrect claims sat in prose the first iteration's fixes had … | Fixed 06cdbbec in part: `render_text`'s comment keeps the rule and a pointer, and the record … |
| C43 | The tests inject faults by appending shell text to copies of the libs (9 sites, 5 at main) and copy the lib list by hand (8 times) | Deferred with C30: a `libcopy` and an `inject` helper. Revisit trigger |
| C44 | The case that ties the slug class to `questions.sh check`'s compares the two spellings, not which slugs each accepts | Won't-Fix: it fails loudly on any edit of that line, which is the moment to look. |
| C45 | One record type carries a line's kind and its severity: a failed weekly line is an `unreadable` record, so the page shows it with the alarms at the … | Won't-Fix: the order within a card is the page's own (alarms first), as for every unreadable … |
| C46 | Two modules now write a project's record file: the loop writes the head and the stop line, `collect_repo` the rest | Won't-Fix: A13's fix needs the head written where a stop cannot skip it. Override-log row |
| C47 | A relative `BOARD_REGISTRY` is now read from the caller's directory (A22), so with the variable exported and the owner's shell inside a checkout, a … | Won't-Fix: the residual risk is stated here; the default registry is outside every repo. |
| C48 | A repo's `core.worktree` steers `TOP`, and so the weekly link's target and the path in the feedback line's command | Won't-Fix: listed once, as the critic did. Override-log row |
| C49 | With alarms now told by record type, a `pending` run that exits 0 with no output printed `feedback UNREADABLE | Fixed 06cdbbec: that branch returns 1, so the line is an alarm and the project counts |
| C50 | `board.sh` read the renderer's refusal two ways: the whole output with the prefix stripped before the read, the last line with the prefix kept at the … | Fixed 0a15ed00: both take the last line. The write's message keeps the `board-html:` prefix, … |
| C51 | The line-break line named the collector's record type ("record type weekly"), a name the owner sees nowhere else | Fixed 0a15ed00: "the weekly line of this project held a line break ...", or "a line" for any … |
| C52 | `--may-replace` was missing from the renderer's usage text and took a relative path, which its write refuses | Fixed 0a15ed00 |
| C53 | The footer's total is the `end` record's count, while both views draw the entry records: the record stream holds the number twice | Won't-Fix: one writer (`collect_repo`) writes both from the same counter. Override-log row |
| C54 | `main_rows` adds one read of a project's main per header text with a line left unanswered, on a dry run too | Won't-Fix: the price of R6's check, about a quarter of a second a project. Revisit trigger |
| C55 | The answers-file rules were written out in the lib's header, two inline comments and the guide, and one copy had already drifted (C42's class, in new … | Fixed 0a15ed00: the inline comments give each branch's reason only |
| C56 | The empty column's `none` took the browser's default paragraph margins, not the cards' spacing | Fixed 0a15ed00 |
| C57 | Command substitution strips trailing line breaks, so a `core.worktree` that ends in one passes the new check and names a shorter path | Won't-Fix: listed once. Override-log row |
| C58 | "Size: 702 code lines" named no counting method | Fixed in the commit that adds this row: the research doc names pr-prep step 1a's command … |
| C59 | No case checked that an empty column says `none`; `entry_line` left an earlier line's text in `E_TEXT` on a line it returned 1 for (unused there) | Fixed 0a15ed00: the read-back case checks the column; `E_TEXT` is cleared first |

## For the dev cycle

Routed here and not fixed on this branch. None is an open red or amber row without a note.

1. **A question for the owner** (design choice 1; plain text and the options table are under "The question, for the cycle to file" above): when a review-fix loop reviews code already on main, what does its final confirming pass read? This loop read the units' code as it stands plus the fixes, in one pass (about 1.8M tokens); the answer sets what loops 2 to 5 do.
2. **Iteration 3's fix commit (0a15ed00) has had no review pass.** The loop's cap was reached. If the owner wants one, it is a loop pass over `5ddd40f6..0a15ed00` (about 110 changed code lines; about 0.9M tokens by this loop's passes).
3. **One reader for "a project's main and its open rows"** (rubric A40, acknowledged; TODO at `main_rows` in `scripts/lib/board-answer-file.sh`). `answer`, `collect_repo` and `main_rows` each state the chain; `main_rows` says nothing when the read fails, so a slug-shaped typo under a project whose main cannot be read passes unread. A unit of its own: it changes `answer`'s read path.
4. **One table for the listing's line grammar** (rubric A2, acknowledged): `render_text` prints the lines and `board_line` and `entry_line` in `scripts/lib/board-answer-file.sh` parse them by hand; a read-back case and `board_line`'s prefixes tie them today.
5. **In files other loops own** (this loop could not edit them): `scrub`'s comment in `scripts/lib/dev-cycle-read.sh` names no second copy of its drop set, and `scripts/lib/board-html.py` holds one (rubric A23; a case compares them); `realday` there cannot tell "not a real day" from "`date` could not run", so the weekly walk can show an older edition (C20); `check_answer` re-reads both questions files for every entry, about 7.5 s of an 11.8 s listing at a 1.1 MB questions file with 40 open entries, and already holds the `Opened:` date `opened_of` parses again (C29); `wt_scan` in `scripts/lib/board-answer.sh` is a hand-kept copy of the worktree scan in `land` (`scripts/build-loop.sh`) with nothing comparing them (C16).
6. **Test helpers** (C30, C43, deferred): the board's cases copy the lib list by hand (9 times now) and inject faults by appending shell text to copies of the libs (10 sites); a `libcopy` and an `inject` helper before the next file is added beside `board.sh`.
7. **Four endorsement claims are pending** (iteration 3's critics on `main_rows`: every git call in it runs hardened; it cannot stop the run or leak a repo's stderr; repo text from it reaches only `printf` arguments and comparisons; its temp directory goes with the run's). A loop pass runs no check of routed claims, and no later pass ran.
8. **Not done in the passes:** the final pass's performance critic did not finish its 500-entry `html` comparison (it finished the listing at three sizes and `html` at two); the lite fix-drift check was not run after iteration 1's fixes.
9. **Failure patterns FP-197 to FP-201** were added from this branch; another loop's branch may have taken the same numbers before this one lands.
10. **The brief's two cosmetic notes:** `html --dry-run` no longer writes a file of that name (refused, rubric C21 and C37). The page's "(nothing open)" line still reads as an ignored line if pasted into an answers file; no pass marked it.
