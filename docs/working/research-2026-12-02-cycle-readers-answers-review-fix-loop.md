# Research: a full review-fix loop for the cycle's readers and the answers-file route

- **Goal**: Give three merged units of 2026-11-20 the full review-fix loop they skipped (every pass a code-review skill run, every open red and amber row fixed or routed, fixes tests first), plus two small wording riders.
- **Problem framing**: The three units merged after passes by one hand-briefed reviewer, below the review policy on record, and the one such change the review measurement read let three defects reach main. The answers-file unit is gate code: `check_answer` decides what the dev cycle and `build-loop.sh --approved` take as the owner's answer. Considered and discarded: "the units' suites are green, so this is paperwork" (green suites say the cases the author thought of pass, not that the reader refuses what it should).
- **Project state**: a review record, fixes to `scripts/lib/dev-cycle-read.sh`, `scripts/dev-cycle.sh`, `scripts/build-loop.sh`, `scripts/self-improvement.sh` and their suites, two riders · loop 2 of five in the roadmap item "Agent: full review-fix loops for the changes that merged on one-reviewer passes" · not blocked (cite: docs/working/briefs/2026-12-02-cycle-readers-answers-review-fix-loop.md)
- **Task status**: complete (review-fix loop ended at its cap of three iterations; see section 7)

Words used here. **Unit 1** is merge 3422221b (`feat/answers-file-route`), **unit 2** merge b62a25c2 (`fix/head-readers-set-e`), **unit 3** merge f68df711 (`fix/board-weekly-future-date`), its cycle half only. An **answers file** is `docs/human-author/answers-NAME` on main: the owner writes `Q-NNN: ANSWER` lines there. The **owner's answer** behind this loop is Q-384 (the archived question on review policy after the review measurement): "[1] and run full review-fix-loops on the changes that skipped it"; decision-log row 90 in `docs/decisions/log.md` records it.

## 1. What exists, and which lines are still on main

Checked by taking every added line of each unit's merge diff over `scripts/` and `skills/` and looking for it, as text, in the file on main at bf400096 [observed, 2026-12-02]:

| Unit | Added lines | Still on main | Where now |
|---|---|---|---|
| 1 (3422221b) | 188 | 186 | `scripts/lib/dev-cycle-read.sh` 1156-1383 (OPTION_AWK, ANSWER_AWK's Opened: field, ANSWERS_FILE_AWK, `answers_index`, `answer_word`, `check_answer`) and the header lines 5-7, 43-44; `scripts/build-loop.sh` 193-199 (header), 1850 (`approval`), 2430-2436 (`log_class`); `scripts/dev-cycle.sh` 74-80 (header); `scripts/lib/rubric-check.sh` 329; `skills/dev-cycle/SKILL.md` 394-397, 976-981. The two `scripts/board.sh` lines moved unchanged to `scripts/lib/board-answer.sh` 236-237 (the board split; out of scope) |
| 2 (b62a25c2) | 12 | 12 | `scripts/dev-cycle.sh` 568-571; `scripts/self-improvement.sh` 1695-1704 |
| 3 (f68df711, cycle half) | 16 | 16 | `scripts/lib/dev-cycle-read.sh` 235-240 (`realday`); `scripts/dev-cycle.sh` 237, 240, 255, 262, 704-705 |

Later merges (26 commits since 3422221b touch these files) changed the code around these lines, not the lines themselves.

Callers of the unit-1 reader on main: `build-loop.sh` `approval` (the `--approved Q-NNN` gate, through `answer_word`), `rubric-check.sh` (rows closed by an answered Q-ID, through `answer_word`), `dev-cycle.sh --check-answer` (the skill's step 7), `board-collect.sh` 200 and `board-answer.sh` 233, 276 (the board; out of scope, findings go to "For the dev cycle").

## 2. Invariants

- `check_answer`'s output lines are read by the skill (step 7: `OPTION Q-NNN from PATH:LINE`, `open`, `skip ...`), by `approval`, `rubric-check` and the board. A fix changes no such line, or this doc names the change, the skill text is updated in the same change, and `scripts/lib/migrations.sh check` runs (brief criterion 6).
- `--main-log`'s class words (`answers`, `other`, ...) are read by step 0.2 and step 7 of the skill: the same rule.
- No file grows past the ~400-line cap by this loop's doing (S8). Every file in scope is already over it: `dev-cycle-read.sh` 1383, `build-loop.sh` 3037, `dev-cycle.sh` 775, `self-improvement.sh` 2052, `skills/dev-cycle/SKILL.md` 1292; the suites too (`dev-cycle.bats` 2105, `build-loop-orchestrator.bats` 1487). So fixes stay minimal, and growth is named per fix.
- Gates fail closed and loudly (H2): any new refusal path gets a bats case naming the gap.

## 3. Prior art

- The units' own reviews: `docs/reviews/code-review-rubric-2026-11-20-answers-file-route.md` (1 amber, 9 green, all fixed or documented), `docs/reviews/head-readers-set-e-code-review-rubric-2026-11-20.md` (3 amber, 6 green), `docs/reviews/code-review-rubric-2026-11-20-board-weekly-future-date.md` (4 amber, 7 green). None leaves a red or amber row open, so this loop's rubric needs no Carried forward table.
- Loops 1, 3, 4, 5 of the same roadmap item: `docs/working/research-2026-11-26-*-review-fix-loop.md` and their rubrics; this doc follows their shape.
- The rubric reference's rule "Review of code already on main" (`skills/code-review/references/rubric.md`).

## 4. Gotchas

Failure-pattern grep: FP-009, FP-129, FP-175, FP-182, FP-197, FP-198, FP-199 (see Prior failures)
Failure-pattern skip: every defect found is a gap in one reader's own rules (`check_answer`'s answered-entry paths, its date check, the git statuses its window reads), each now pinned by a bats case in the suite that covers it; none is a mistake shape seen across other files, which is what an FP entry records.

The grep: `rg -n '^- \*\*FP-' docs/failure-patterns.md | rg -i 'answer|pipefail|SIGPIPE|head -1|set -e|date -d|DST|timezone|first-parent|check_answer|ID collision|realday'`.

- `scripts/confine-tests.sh --probe` exits 3 here; its first line is "confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run." So this loop relies on `scripts/run-tests.sh` plus `scripts/hermeticity-lint --root .` (criterion 10).
- `check_answer` sets `ANSWER_HEADING` as a global, so callers that need it call it in their own shell with output to a file; a `$(...)` call loses it.
- Policy is review, so `docs/failure-patterns.md` may take an entry if a fix earns one.

### Prior failures

- FP-009, FP-129, FP-175, FP-182: a pipe reader under `pipefail` and `set -e` that dies of SIGPIPE or an exit 1 that ends the script; unit 2's whole subject, and the shape to look for at every pipe unit 1 added (`answers_index` sets `pipefail`).
- FP-197 to FP-199: the board's answers-file parser dropped or misread typed answers; the same family of input the gate's ANSWERS_FILE_AWK reads.

## 5. Design choices

None has three or more viable options before the first pass, so each gets a one-line note; findings that open one are decided in section 7.

- **What pass 1 reads**: the three merge diffs (unit 3 without its board files), with the files read as they stand on main. Reading only the files would lose which lines the units are answerable for.
- **What the final confirming pass reads**: the same paths plus any file this loop adds, at this branch's tip, as one diff per unit from its first parent and this loop's own diff, so the units' change and the fixes are read together (criterion 3).
- **Where the plan lives**: section 6 of this doc, as loops 1, 3, 4 and 5 did.
- **Rubric file name**: `docs/reviews/code-review-rubric-2026-12-02-cycle-readers-answers-review-fix-loop.md`, the brief's stem.
- **Riders**: both are one-line wording edits; done in their own `docs:` commit.

## 6. Plan

Approach: the review-fix loop of `workflows/pr-prep.md` step 3 on code already on main, under `workflows/review-fix-loop.md`'s cap of three iterations. The security critic runs on every pass (criterion 3: these files are the gate's own code).

1. Commit this doc.
2. Riders (criteria 7, 8).
3. Iteration 1: `/code-review --loop-pass` on the three units. Write the rubric. Triage; for each red or amber, a failing test first in the suite that covers the file, then the fix.
4. Iteration 2: `/code-review --loop-pass` on the fixes.
5. Final confirming pass: `/code-review` with no `--loop-pass`, three fact-check runs, over the units and the fixes together.
6. Close: rubric rows fixed or routed, `Fact-check runs:` line, "For the dev cycle", hermeticity lint, shellcheck, the health check, brief Status to done, marker.

Pre-mortem for a gate change (criterion 6): written in section 7 before any fix that changes what `check_answer`, `approval`, `log_class` or `rubric-check` accept.

Rollback: `git revert -m 1 <this branch's merge commit>` on main; a gate change reaches the orchestrator only at the next image release.

### Token estimate (criterion 9, written before the first pass)

I expect about **4.5M tokens**. Loops 3 and 1 spent 3.78M and 4.73M; loop 5's review agents alone used 2.25M on a 250-line unit because each agent read an 847-line helper whole. Here the diff is about 520 changed lines, and every critic will read `dev-cycle-read.sh` (1383 lines) and parts of `build-loop.sh` (3037). Pass 1 about 1.2M (one fact-check run, five critics including security, at about 150k to 200k each), pass 2 about 0.6M (the fixes only), the final pass about 1.8M (three fact-check runs, the panel, a submitted-claims run), and about 0.9M for this session's own reading, fixes and test runs.

### Pre-mortem for the pass 1 gate fixes (criterion 6, written before the fix commit)

The pass 1 fixes change what `check_answer` accepts (A1, A2, A3, A5 in the rubric) and the `--main-log` path rule (A5). Every change only adds refusals (`skip` lines) or moves a rule into one predicate; none adds a way to read `keep`. Assume they shipped and failed; the bypass families, and the guard for each:

| Family | How it would fail | Guard |
|---|---|---|
| A refusal the fix meant to add does not fire | The next-line hint is taken from the wrong line (a fence, a blank, the next `Q-NNN:` line), so a later refusal still reads keep | The hint is the next non-blank line outside fences, cleared at a fence and never taken from a `Q-NNN:` line; the new dev-cycle.bats case has a blank line between `Q-2:` and its `[1]` |
| A refusal fires where it should not (a new human stop, S10) | A recorded [1] meets a bare line whose next line is prose, and the merge is refused | The hint is compared only when it reads as an option; prose keeps the recorder's reading (Q-3 and Q-6 in the new case) |
| The fix widens what reads as an answer | Reading the next line for an open entry turns `1. denied` (a real line on main, Q-176) into keep | The hint is never an answer: an open entry's bare line still prints `unrecognized ... from` (Q-4 in the new case) |
| One rule, two copies again | `log_class` and `answers_index` drift apart on path or mode | One `isanswers` predicate; an executable file is a named skip, so the read set never exceeds the class set |
| An output line other repos read changes shape | A consumer matching `skip Q-NNN: ...` or `keep Q-NNN` breaks | New text appears only inside `skip` reasons, which every consumer treats as a refusal (lib header); `scripts/lib/migrations.sh check` runs |
| Old archived entries now skip | A rubric row citing an archived entry with no Opened: date re-opens | Advisory only (rubric lines change no verdict); the skip names the file line, so the reader can see why |

## 7. Findings and what was done

### Pass 1 (`--loop-pass`, at 8536e350)

One fact-check run (29 claims: 21 Verified, 7 Mostly accurate, 1 Incorrect) and five critics (security, performance, api-consistency, architecture, tech-debt), all opus, 831,753 tokens. No red, 14 amber, 18 green; rubric rows A1-A13, X1, C1-C18. All three units' lines are still on main as section 1 says; no finding was already fixed there.

Every amber was fixed in a0d0975d, tests first in dce93395 (red before the fix on A1, A2, A3, A5):

| Row | Finding | Fix |
|---|---|---|
| A1 | a recorded keep beat a later refusal written as a bare `Q-NNN:` line with `[2] ...` on the next line (56 of 124 real answer lines are bare) | ANSWERS_FILE_AWK gives a bare line a HINT, the option rule's reading of its next non-blank line outside fences; a hint that is an option other than the recorded keep, drop or done is a skip |
| A2, X1 | `Opened: 2026-00-12` passed the shape regex and opened the window to old files: a wrong keep | `realday "$opened"` |
| A3, X1 | an answered entry with no `Opened:` date read no file at all | it compares every file line, with no window |
| A5 | the path rule in two places; an executable answers file read but classed `other` | `isanswers` in the lib, used by both; mode 100755 is a named unreadable file |
| A4, A6-A13 | prose: skill steps 0.2 and 7, the two script headers, three lib comments | rewritten; the output's new meaning is below |
| C11-C13 | dead setup; clock-change cases vacuous without zone data; no approval or rubric-check test for a prose file answer | removed; `tz_bites` fails (never skips) without zone data; two cases added |

Output lines (criterion 6): no line changes shape. New text appears only inside `skip` reasons, which every consumer reads as a refusal. One meaning is newly documented, not new: `unrecognized Q-NNN from PATH:LINE` is an open entry whose only answer is a prose file line, read like a recorded prose answer. The skill text that reads it is updated (step 7), and `scripts/lib/migrations.sh check` passes.

Real data: `--check-answer` over all 378 entries in main's questions files prints the same before and after the fix. A first version compared the hint against a recorded `unrecognized` too, and turned Q-068 and Q-176 (both recorded as prose) into skips; Q-176's next line is "1. denied", which the option rule reads as keep. The hint is now compared only against a recorded option.

Decisions:

- **What `unrecognized Q-NNN from PATH:LINE` means** (four options, divergent design). (i) Make it a skip: rejected, it would hide a real prose answer from the board's listing and add an owner stop (S10). (ii) Keep it but leave rubric rows open: rejected, rubric-check closes a row on a recorded prose answer today, and two rules for one meaning break S3. (iii) **Chosen**: define it as the owner's prose answer, exactly as a recorded prose answer; consumers already act that way (approval refuses it, rubric-check closes the row). (iv) Read the next line as the answer: rejected, it widens the gate (Q-176's "1. denied" would read keep). Path A: (iii) dominates, no code change.
- **How to stop a recorded option beating a later file refusal** (four options). (a) Status quo: rejected, the defect was executed. (b) **Chosen**: a next-line hint that can only refuse. (c) Scan the line for any bracketed option: rejected, prose such as "not [2], keep it" would cause false skips. (d) Skip any prose file line against a recorded answer: rejected, a recorded option meeting the owner's own prose line is the normal flow, so this adds stops (S10). Path A. Residual, documented in the lib: a same-line prose refusal ("Q-NNN: no, hold it") against a recorded option still reads as the recorded option.
- Routed rather than fixed (in "For the dev cycle"): C7/C8/C9 (index rebuilt per `$(...)` call; row 989 family), C1 and C5 (the board's handling of conflict skips and of the ` from ` suffix; board out of scope), C4 (`questions.sh`'s inline date rule), C16 (`DEV_CYCLE_TODAY` not checked by realday), C10 (window keyed on landing date), C14, C15, C17, C18, C2, C3.

### Pass 2 (`--loop-pass`, at 8b0dbed7, range 8536e350..8b0dbed7)

One fact-check run (16 claims: 12 Verified, 3 Mostly accurate, 1 Incorrect) and four critics (security, performance, api-consistency, architecture; tech-debt not triggered at 7 files and about 300 lines), all opus, 545,974 tokens. No red, 6 amber (B1-B6), 12 green (D1-D12). Both the api-consistency and security critics ran `--check-answer` on all 379 IDs with the old and new scripts against main: identical output. They found no new approval path and no new refusal on real data.

| Row | Finding | Done |
|---|---|---|
| B1 | skill step 7 said a bare line counts by its next line (Incorrect) | reworded, c7ea4826 |
| B2-B4 | header wording: recorded prose answers, open-only skip, "lists every case" | reworded; skill and header point to the lib comment as the one list (also D3) |
| B5 | an answered entry dropped a refusal in an older file changed since it opened; an undated answered entry ignored an unreadable file (pre-existing on main) | test 175b6c03, fix c7ea4826: such a line is compared with the recorded answer, and ANS_BAD blocks an undated entry; real data unchanged |
| B6 | the hint reads only a next line that starts with an option | stands, as a documented limit: pass 1's decision against a bracket scan holds (false skips would be new owner stops, S10); routed below |
| D2, D5, D6, D7, D10 | comment and doc nits | fixed in c7ea4826 |

Pre-mortem for B5 (a gate check change, criterion 6), bypass families: (1) the refusal still dropped: guarded by the new bats case for both paths; (2) a new false stop: an ID collision in an old file later edited for another reason now skips an answered entry; real data has one later edit of an answers file, and all 378 entries read the same after the fix; (3) widening: neither path can print a new option, only `skip`; (4) the undated path now names every unreadable file: no real entry lacks `Opened:`.

### Pass 3 (final confirming pass, at dd9cf13e, full scope)

Three fact-check runs (16, 24, 25 claims; merged: 1 Incorrect, 8 Mostly accurate) and five critics (security, performance, api-consistency, architecture, tech-debt), all opus, 1,073,532 tokens. No red, 12 amber (E1-E12), 6 green (G1-G6). The pass was **not clean**, and it was iteration 3 of 3: **the loop ended at its cap, not after two clean passes.**

| Row | Finding | Done |
|---|---|---|
| E2 | an answers file's "changed" date read git statuses A and M only, so a symlink made a regular file (status T) after an entry opened hid a later refusal there from an answered entry (executed by three agents; pre-existing on main) | test dd7f6dd7, fix e92c8b4f: `--diff-filter=d` (every status but a delete), so a status the code does not name counts as a change and fails toward a skip |
| E3 | a wrong but real `Opened:` (a year slip) widens the window; with an ID collision in an old file, an open entry reads a file keep (needs two honest slips) | stands: documented in the lib comment; a guard is design work (below) |
| E4 | the skip said "has no Opened: date" for an unreal one | new text "has an Opened: date that is not a real day"; the unit's own no-date case is unchanged |
| E1, E5-E12 | comment, header, skill and test-text corrections | fixed in e92c8b4f |

These last fixes come after the final review pass, so no code-review run has read them. The touched suites, shellcheck and `migrations.sh check` pass, and `--check-answer` over every entry on main reads the same before and after the whole loop.

Pre-mortem for E2 (a gate check change), bypass families: (1) the refusal still unseen: the new bats case replaces a symlink with a file and expects a skip; (2) a new false stop: any commit that touches an old answers file after an entry opened now makes its lines compared for answered entries (and a skip for open ones), which is the rule B5 already set for modifies; real data reads the same; (3) widening: the date only moves later, which can only add comparisons or skips, never a new answer; (4) git version: lowercase `--diff-filter` letters need git 2.17 or later; the image has 2.39.5.

### Riders, output lines, tests and size (criteria 5-8)

- Riders: `scripts/d6.sh` line 5 quotes the wrapped call form (6c05b9d2); skill step 7 says `restored PATH` lines are quoted under the `merged` line (8536e350). Both verified by the final pass's fact-check.
- Output lines: no line changes shape. New text appears only inside `skip` reasons, and one meaning is newly documented (`unrecognized Q-NNN from PATH:LINE`, a prose file answer). The skill text that reads them is updated, and `scripts/lib/migrations.sh check` passes after every fix commit.
- Existing test cases: the two clock-change cases now call `tz_bites`, a precondition that fails (never skips) when the host has no zone data, because without it they passed on the old code too (C12); a commit that nothing checked was removed from an answers-file case (C11); a comment's "about 150 KB" became "about 140 KB" (E12). Every other existing case is unchanged.
- Size (S8): every touched file was already over the ~400-line cap. Growth from this loop: `scripts/lib/dev-cycle-read.sh` 1383 to 1428 (mostly the check_answer contract comment), `scripts/dev-cycle.sh` 775 to 784, `scripts/build-loop.sh` 3037 to 3038, `skills/dev-cycle/SKILL.md` 1292 to 1300; suites `dev-cycle.bats` +57, `build-loop-check.bats` +10, `build-loop-merge.bats` +3. No file named in S8 (`cc-isolated.sh`, `install.sh`) was touched.
- Token estimate against actual: estimated about 4.5M; review agents used about 2.45M (pass 1 0.83M, pass 2 0.55M, pass 3 1.07M), plus this session.

## For the dev cycle

Routed, not fixed here; none needs the owner unless the cycle decides otherwise.

1. **The check_answer contract as a case list** (G5, C15, D4): the prose comment is now the one spec (10 lines before unit 1, 42 now) and grew each pass. Rewrite it as a table (entry state, window, file result, hint, then output), each case naming the bats case that pins it; optionally move "which rows and unreadable files apply to this entry" into a helper so `check_answer` only compares.
2. **Parse the questions files once per MAIN_SHA** (C7, C8, C9, D8, D9; override-log row 989's family): every `$(check_answer)` re-reads the 1.37 MB archive and rebuilds the answers index (about 0.26 s cold, 50 ms per further ID in one shell).
3. **Guard `Opened:` against a wrong but real day** (E3): for example bound it below by the date of the commit that added the entry's heading. Design work.
4. **A bare `Q-NNN:` line with the answer on the next line** (B6 and the documented hint limits): 53 of the owner's 124 answer lines are written this way. Whether the next line should ever be read as the answer (not only as a refusal) is an owner-format question; reading it naively would turn "1. denied" into keep, so any change needs its own design.
5. **Board consumers** (out of scope here): the collector shows a conflict skip as UNREADABLE (C1); the board parses the ` from ` suffix with its own globs instead of `answer_word` (C5); its pre-check lets through an answer that the post-write check now refuses (G4).
6. **The mode rule in two forms** (D1): `log_class` allows 100644, `answers_index` refuses 100755 after `main_entry` allows both. Fold the mode into `isanswers PATH [MODE]`.
7. **A refused `--approved` names no answers file** (G1): append the ` from PATH:LINE` of the raw line to the refusal reason.
8. Smaller: `questions.sh` repeats the date rule inline (C4); `DEV_CYCLE_TODAY` is not checked by `realday` (C16); a sed read error ends self-improvement's advisory Gate 1h (C17); three `| grep -q` readers on small input (C14); the name `ANSWERS_FILE_AWK` (C3, G2); the window keyed on landing date (C10).
