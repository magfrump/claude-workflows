# Research: priority levels as the owner's go

- **Goal**: The owner sorts ideas and briefs into priority levels in one file, many at a time, and level 1 is their go for everything in it.
- **Problem framing**: The go question costs the owner one read per brief and never lets them compare one piece of work with another. Considered and discarded: "the go question is too long to read" (shortening it would still ask eleven times for eleven yeses).
- **Project state**: This branch delivers the file's reader, its refusals and the dev cycle's switch to it · standalone · not blocked, the later-no build it reuses is merged (cite: d5579a6d)
- **Task status**: complete

## What exists

- `scripts/lib/dev-cycle-read.sh` is the one reader both `scripts/dev-cycle.sh` (the `--check-*` modes) and `scripts/build-loop.sh` (the gate) source. `main_file` reads a file from the default branch's commit through `FENCE_AWK`, which refuses text whose fences or comments could hide a line. [observed]
- `writable` lists the cycle's own files. `truthrule` answers `cycle` for them, and that one word drives four rules: `nrules` refuses such a path on any build branch, the self-merge floor refuses it, `--check-fix` refuses it, and `--cycle-diff` lets the cycle change it. [observed]
- `cycle_rules` in `scripts/build-loop.sh` judges what the cycle's commit changes, for `--cycle-diff` (index against the merge base) and `--land-cycle` (the merge against main's commit). Each of the cycle's files has a rule there; `--answered Q-NNN` is the route for what the owner said in session. [observed]
- `dispatch` (`--start`, `--prompt`) refuses a brief for one reason at a time in an `elif` chain. It does not read the go question. [observed]
- `skills/dev-cycle/SKILL.md`: "The go check" (step 7) is the later-no rule from d5579a6d; "The owner's go" (step 8) files `approve-STEM`; step 10 starts a run only on a go. [observed]
- `docs/roadmap.md` is 1,372 lines and 248 KB; Next holds 3 items and Ideas 142. [observed]
- No `approve-STEM` question is open today, and the only open brief is this one (the later-no build's reads `done`). [observed]

## Invariants

- Without the file, a repo keeps its questions and every rule it has: each new rule keys on the file. Only the usage lines and one sentence of the loop prompt change, and a build branch that would create the file is refused. [observed]
- A gate runs from a copy the change cannot edit (constraint H1), so the parser goes in the shared lib, not in the skill's text.
- Which finished builds need the owner's approval to merge does not change (`approval`, `srules` untouched).
- The later-no text pinned by `test/scripts/build-loop-orchestrator.bats` stays true.

## Prior art

`--answered` (what the owner said in session), `watching.md`'s rule (a heading is never dropped) and `ROADMAP_AWK` (compare two sides of one file) are the shapes the new rule follows. The later-no rule is reused by pointing to it, not by a second copy.

## Gotchas

- Failure-pattern grep: FP-184, FP-197, FP-198 (see Prior failures section)
- `read` with a tab as `IFS` joins empty fields, so a line without a brief carries `-`.
- `awk -v` reads backslashes in a value, so titles from the command line reach awk through a file.
- A new lib file would need an entry in `scripts/d6.sh`'s list, or its own check in both scripts, and the tests' copies of the gate; extending `dev-cycle-read.sh` needs neither.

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
- **Session route**: `--sorted LEVEL:TITLE`, once per item, beside `--answered`: the level too, so that "Zeta to 3" cannot land under 1. The option keeps the text rule.
- **Start refusal in code**: `--start` and `--prompt` refuse a brief outside level 1 (an unlisted one too, unless its `Applied:` line holds a go), and every brief while the list is malformed. The skill's text says the same; the script makes it certain.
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

## The first list

`docs/working/priorities.md` is one of the dev cycle's own files, so the gate refuses it from a build's branch. The cycle creates it with the text below in the first iteration that runs the new gate. `--check-level all` reads this text as 109 items; nothing is in level 1 until the owner puts it there.

Where the items come from: the roadmap at 69abd2ee holds 3 items under Next and 142 Ideas, 145 in all. 108 are listed. 37 are left out, and all of them stay on the roadmap:

- **7 say "Dropped"** in their own title.
- **11 are parked by an owner answer**: gate-only changes approved by the release paste; models answer their own questions; one more read when a loop's last round changed gate code; size a brief against its review cost; show bidi characters in install diffs; brainstorm confidence routing; install.sh's archive and replace refs; fixtures for the unfixtured skills; adjudication of Contested-Soundness rows; skill-format-audit F1; the release entry and self-merges outside gate code.
- **8 are done or closed**: generated output and the size cap; union-merge of the review logs; a readable route for a runtime-log trigger; reader-tests before filing; the trusted-writes guard's `ask`; fact-check report files; the commit helper; review artifacts that collide. The last three are inferences: no line closes them.
- **3 repeat another item**: an approval that carries to a new tip; leftover worktrees at step 0.3; moving `hermetic-git.bash`.
- **8 are notes or collections of findings**, with no single thing to build. A few of the findings in the first three could be built; none was checked for being still open.

The 109th line is from Now: the check that a build whose go was taken back does not start or merge. The other Now item is held for the sandbox tool's return, and both In flight items have a recorded go, so none of them is listed.

Sizes and levels are estimates from the item texts. "A build's last fixes get a read" is close to an idea the owner parked ("one more read when a review loop's last round changed gate code"); newer evidence is why it is listed.

```markdown
# Priorities

How to use this file: move a line to another heading, or up and down under one, and commit. Or say it in session: "move A and B to 1".

- **1, build** is your go. The dev cycle works down it in order and asks nothing more. To take a go back, move the line out: nothing new starts on it, and its unmerged work does not merge (moved to New: you are asked about the merge).
- **2, next** is wanted, not started. The cycle may write its brief early, so that you can read it before you move the line up.
- **3, later** is kept as an idea. Nothing is spent on it.
- **Dropped** is a no. Add the reason to the line if you like.
- **New, not sorted** is where the cycle puts items, with the level it suggests.

Keep one line per item and the five headings as they are. To add an item, type "- a few words" under any heading. If the file cannot be read, nothing starts, and the cycle tells you which line to fix; only your commit can fix it. To hold an item, move its line; a note does not hold it. Type any note before a line's `Brief:` part. The words before the first colon are an item's title, and no two titles may be the same. A go is for building only: merges ask you as before. The background of each item is in `docs/roadmap.md`, under the same title.

## 1, build

## 2, next

## 3, later

## Dropped

## New, not sorted

- **Spike: fresh or bounded context for each `/loop /dev-cycle` iteration, with no manual step**: You would spend fewer weekly tokens on the maintenance loop without having to clear and restart it by hand; how much is not measured yet. Size: medium. Suggested: 1.
- **The dev-cycle skill, unit 2 of its split: two rare parts move to files of their own**: Each round of the maintenance loop would cost about 6% fewer tokens, because two seldom-used parts of its instructions are no longer reread; waits for the priority-levels build, which edits the same file. Size: medium. Suggested: 1.
- **A brief that rests on "X failed" quotes the evidence for it**: You would no longer be asked to approve a build for a failure that never happened, as occurred once on 2026-12-29. Size: small. Suggested: 1.
- **Decide again only the revisit triggers whose inputs moved**: Full rounds of the loop would use fewer tokens, because about 33 old decisions are no longer re-judged when nothing they depend on has changed. Size: small. Suggested: 1.
- **A build's last fixes get a read before it says it is ready**: You would less often be asked to approve a merge whose last fix nobody reviewed, which was so in 8 of 10 recent requests; it starts with a design comparison, since each way trades tokens against missed faults. Size: medium. Suggested: 1.
- **Agent: a script refuses to start or merge a build whose go was taken back**: A build you said no to could not merge through a slip of the loop; the start half came with this list, the merge half is left. Size: small. Suggested: 2.
- **A script mode that prints the release entry**: The loop would use fewer tokens, because a script writes the install notice you get and about 7,000 characters of instructions for writing it by hand shrink. Size: medium. Suggested: 2.
- **Shorten build briefs with a shared preamble**: Briefs would be shorter for you to read and cheaper for builds, because the standing rules move to one shared file. Size: small. Suggested: 2.
- **One script for the cycle's start sequence**: Your main checkout would be safer from a failed start, and new sessions would stop rewriting the same start-up script; best built together with the light-or-full script. Size: medium. Suggested: 2.
- **A script says whether an iteration is light or full**: The loop would stop choosing the wrong kind of round by hand, which once skipped checks that were due. Size: small. Suggested: 2.
- **A watch's reading replaces the last "not met" line**: The list of things being watched would stay short enough to read, for you and for the loop, instead of growing by a "not met" line each time. Size: small. Suggested: 2.
- **Build briefs that need no web page say "fetch nothing"**: Builds would stop less often for an approval, because one build's web visit no longer puts other builds' commands on hold. Size: small. Suggested: 2.
- **Two branches waiting to merge do not claim the same failure-pattern number**: You would not have to approve the same merge twice because two finished branches used the same number, which happened once. Size: small. Suggested: 2.
- **Outcome check for merged changes**: You would learn whether merged changes did what they promised, and get removal candidates when they did not; it starts with a check that briefs state something testable. Size: medium. Suggested: 2.
- **Subtraction pass at the deep audit**: You would regularly get a list of unused or failed skills to remove, in place of the one you last made by hand. Size: medium. Suggested: 2.
- **Name an agent that has waited over ten minutes on one tool call**: You would hear about a stuck build within minutes instead of seeing it reported as running. Size: medium. Suggested: 2.
- **The go question gives the range of all finished builds, not only of its size**: You would see a more honest token estimate before you say go, since the small, medium and large labels have not predicted cost. Size: small. Suggested: 2.
- **Re-dispatch a loop that stopped only because a subagent hung, without asking**: You would get one question fewer when a build stops only because a helper hung; a later fix may already have removed most such cases, so that needs checking first. Size: medium. Suggested: 3.
- **Free the worktrees that finished cycle iterations left behind**: Leftover working folders and merged branches from ended sessions would be cleaned up without you. Size: small. Suggested: 3.
- **Skip the health rerun for docs-only `other` commits**: The loop would save a full test run when you commit only documents by hand. Size: small. Suggested: 3.
- **Start the health check after approved merges, not before**: Install notices would less often say that the newest change is untested. Size: small. Suggested: 3.
- **Flag a review brief that nothing forces to review**: You would get fewer merge approvals for work that could have merged itself; waits for a watch to show that this still happens. Size: medium. Suggested: 3.
- **A merge entry's answer note reaches the loop or the record**: A condition you add to a "yes, merge" answer would be acted on or quoted back instead of possibly going unread. Size: small. Suggested: 3.
- **A tested script for a merge refused for files in the main checkout**: When files in your checkout block a merge, you would get an exact, tested paste instead of one written by hand; waits for a third such refusal. Size: medium. Suggested: 3.
- **A step that reads a merged unit's research doc for what it leaves the cycle**: Follow-ups that a finished build leaves in its notes would no longer depend on a session happening to read them. Size: small. Suggested: 3.
- **A script counts the briefs that fill the queue**: Build slots would not stay empty because briefs waiting on you were counted as work in progress. Size: small. Suggested: 3.
- **The dispatch land refuses a brief with no `Dispatched:` line**: The limit on repeated build attempts would stay accurate; you would rarely notice. Size: small. Suggested: 3.
- **Gate the core critics on what a loop pass's scope touches**: Some review passes would cost fewer tokens by skipping reviewers with nothing to look at, but a count found this affects only 14 of 146 passes. Size: medium. Suggested: 3.
- **One fact-check in a review loop's middle passes, three in the last**: Reviews would cost less (about 3 million weighted tokens over seven builds); waits for a measurement of which faults it would miss. Size: medium. Suggested: 3.
- **Audit the merge gate's configuration and purpose**: You would get a report on merge checks that no longer serve a purpose and on purposes that no check covers. Size: medium. Suggested: 3.
- **Scoped deep audit**: You would get an independent review of the main instructions and skills after many changes; waits for you to set its scope and timing. Size: large. Suggested: 3.
- **Build the five Ideas the owner said yes to in Q-376**: Four of the five are finished; the last would keep your merge approval valid when only the main branch moved, and waits for two real cases that it would have saved. Size: medium. Suggested: 3.
- **Agent first-pass playtest before each `you: walkthrough`**: An agent would find launch and setup faults before you spend time on a walkthrough; waits for another repo to report how often that would have helped. Size: large. Suggested: 3.
- **The integration refresh takes pull requests by number, not by branch name**: Merging outside contributors' pull requests would be safer, since a hostile branch name could not run a command; it matters only once a repo has outside authors. Size: small. Suggested: 3.
- **No deny rule covers the Read tool on `~/.ssh`**: Your SSH keys would be protected from direct file reads by Claude; waits for your approval, because it changes a security setting that you install. Size: small. Suggested: 3.
- **The cycle does not dispatch a skill-editing build from a session that has fetched web pages**: Builds that edit skills would not start in a session where they are likely to stall on an approval; how much this still happens after later fixes needs checking. Size: small. Suggested: 3.
- **Let Edit and Write pass a worktree's top-level skill files**: Skill-editing builds would stop for fewer approvals after a web visit, at some cost in protection; waits for your decision on that trade. Size: small. Suggested: 3.
- **Stop three misreadings in the write guard**: You would see fewer false alarms from the guard that protects instruction files. Size: medium. Suggested: 3.
- **Say that `/clear` ends the write guard's web-fetch mark, and check it by the current session ID**: Builds would not be held for a whole new session when clearing the current one is enough; it can be dropped if later fixes removed the need. Size: small. Suggested: 3.
- **Clear or retire the three persona-age warnings in the health check**: Three warnings that appear on every health check would stop hiding new ones. Size: small. Suggested: 3.
- **A time limit for a health check that hangs**: A hung test run could not block the loop and every build; no hang is on record. Size: small. Suggested: 3.
- **Print the "shared harness changed since generation" warning once per run**: A health check would print one line where it once printed 643 repeats; none prints today. Size: small. Suggested: 3.
- **Reviewers stop their processes by number, never by name**: One reviewer's clean-up would no longer kill another's test run. Size: small. Suggested: 3.
- **The health check picks its job count from free memory too**: Health checks would neither run out of memory nor run needlessly slowly, with nobody setting the number by hand. Size: small. Suggested: 3.
- **A build's question that rests on a measured loss says which sizes it measured**: Figures in questions to you would say what was tested, so you are not asked again when the figure proves too low. Size: small. Suggested: 3.
- **The merge gate prints the commits made after a rubric's `Commit:` line**: You would notice nothing; the loop would stop typing a long command by hand to find unreviewed commits. Size: small. Suggested: 3.
- **Say when a finished review loop writes `Loop closed at`**: A build sent back after its review would no longer slip past the review limit; you would rarely notice. Size: small. Suggested: 3.
- **A brief that asks for model runs allows for one sample's noise**: You would not be asked about a single failed test that is only random variation; waits for a second case. Size: small. Suggested: 3.
- **Let a full block decided after step 7's own merges count for the light-pass test**: The loop would save tokens by not repeating a full round just because of its own merges, if the risk of missed checks proves small. Size: small. Suggested: 3.
- **Name a `you: terminal` entry whose paste already ran**: You would be told when a question is still open although you already ran its command. Size: small. Suggested: 3.
- **The digest shows unlanded cycle branches**: Questions left on a loop branch that never merged would show up instead of being lost from view. Size: small. Suggested: 3.
- **The record's `1.` line gives the health check's warning count**: Returning warnings would be noticed sooner in the loop's own records; you would rarely notice. Size: small. Suggested: 3.
- **Check the roadmap's Next cap where it can break**: You would be told at once when your answers push the short list of next work past five items. Size: small. Suggested: 3.
- **Q-171's general rule**: Known serious faults would be fixed before new work starts; waits for your decision to adopt or drop this principle of yours. Size: small. Suggested: 3.
- **Collect the notes loops propose for the decision records into one terminal paste**: You would get waiting corrections to the decision records as one paste instead of having them forgotten in research notes; needs a choice between the weekly digest and an entry of its own. Size: small. Suggested: 3.
- **Host probes test the Claude Code that is running, not the image's**: Test commands you paste on your computer would refuse to run against an outdated version, so their results can be trusted. Size: small. Suggested: 3.
- **Run the guards from a path a session cannot swap**: The safety checks would run from copies that no session can replace; the design must still avoid running each check twice. Size: medium. Suggested: 3.
- **Give the trusted-writes guard an answer for `ln -sf`**: Protected files could not be replaced through a link command; no settings shipped here allow that command today. Size: small. Suggested: 3.
- **The dev cycle's shared reader does not let a failed stderr filter set a script's exit status**: A script would no longer report failure for an answer it did save; you would rarely notice. Size: small. Suggested: 3.
- **A line that only looks like a range must not leave an old answer standing**: A mistyped range in your answers file would be caught instead of silently leaving your earlier answer in force. Size: small. Suggested: 3.
- **Four small faults left in `scripts/questions.sh`**: You would notice nothing today; four rare misreadings in the script that manages your questions would be closed. Size: small. Suggested: 3.
- **Split `questions.sh` entry rows on one safe separator in `parse_entries`, for every subcommand**: You would notice nothing unless a stray tab got into a question, which can be misread today. Size: small. Suggested: 3.
- **Two rubric-reader edge cases the every-pass loop noted on code it did not change**: You would notice nothing; odd characters in a review table could no longer garble what the merge check prints. Size: small. Suggested: 3.
- **live-verify-gate: commits it does not see (Q-089 B security F3-F5)**: More changes to safety files would be stopped when they lack proof of a live test; waits for a watch on that gap to show a need. Size: medium. Suggested: 3.
- **The trailer scan refuses at a hook it does not model**: You would notice nothing; the scan for missing live-test notes would stop instead of giving wrong results after its hook changes. Size: small. Suggested: 3.
- **One tests-only unit for git isolation in the test suites**: Tests could not write commits into a real repository by accident, which happened once in the suites already fixed. Size: medium. Suggested: 3.
- **Committed execution-log probes abort without their temp dir**: Saved test scripts would no longer leave stray files in your checkout. Size: small. Suggested: 3.
- **Review replicates keep scratch under the loop's scratchpad**: You would notice nothing except fewer leftover temporary folders. Size: small. Suggested: 3.
- **Refuse a test that hides a process from every reader**: A test could no longer make the installer refuse to run in other sessions; the one known case is fixed. Size: small. Suggested: 3.
- **One shared helper file for the write guard's tests**: You would notice nothing; one change would no longer need the same edit in four test files. Size: small. Suggested: 3.
- **One shared listing helper for `scripts/health-check.sh` and `scripts/run-tests.sh`**: You would notice nothing; it removes duplicated code from two test scripts. Size: small. Suggested: 3.
- **Name the last small skips in the health check**: You would notice nothing today; the check would name a few kinds of file that it could skip in silence. Size: medium. Suggested: 3.
- **The document-freshness check misses three more list shapes**: You would notice nothing today; no document here uses the forms that it misreads. Size: small. Suggested: 3.
- **Doc-freshness check: refresh the 7 stale docs or loosen the heuristic**: Warnings about outdated notes would mean something again; needs a choice among several remedies first. Size: medium. Suggested: 3.
- **Tell a stalled loop from a suspended host**: You would not be told that a build stalled when your computer was only asleep; needs a check of what the loop can see first. Size: small. Suggested: 3.
- **Flag an entry whose subject is named once, then replaced by a near-synonym**: Questions to you would be easier to follow, because one thing keeps one name throughout. Size: small. Suggested: 3.
- **One hardening unit for `scripts/lite-review.py` after the Sonnet pin**: You would notice nothing; the quick automatic review would misread or skip fewer unusual results. Size: medium. Suggested: 3.
- **Narrow GATE_CODE to the libraries a gate uses**: You would get fewer merge approvals and install notices for helper code that no merge check uses; needs your merge approval and a security review. Size: medium. Suggested: 3.
- **Add `scripts/run-tests.sh` to constraint S8's no-growth list?**: The test runner would be kept from growing further; waits for your decision, because only you edit that list. Size: small. Suggested: 3.
- **Record whether sessions open the question-writing guide**: You would learn whether the rules for writing clear questions to you are actually read. Size: small. Suggested: 3.
- **Two small gaps in the build loop's prompt**: You would notice nothing; it closes a gap that has not occurred here and completes a list of stop reasons. Size: small. Suggested: 3.
- **pr-prep's pre-mortem fallback never fires in this repo**: Risky changes would get their "how could this fail" check again; an old file switches it off today. Size: small. Suggested: 3.
- **Duet-audit Ideas (2026-12-14)**: Six separate trials of built-in Claude Code features could replace some home-made parts; one waits for nothing, and the others need their waits rechecked. Size: large. Suggested: 3.
- **Multi-author follow-ups**: Reviews of other people's repositories would be harder to mislead with hidden file settings; the four other parts are parked until your own repo has another author. Size: medium. Suggested: 3.
- **Track Q-149's end state**: You would get a list of what still stands between today and your goal of separating working files from those the installed image uses. Size: medium. Suggested: 3.
- **An audit-dimension menu, extendable per project**: You could pick what an audit looks at from a list, and add to it for each project. Size: medium. Suggested: 3.
- **The rest of the build-loop audit**: You would get a check that past merges followed the merge rules; no problem has been reported. Size: medium. Suggested: 3.
- **Build-loop future directions (plan D4, D5)**: Each project could set which folders always need your merge approval; the friction behind this was fixed another way. Size: medium. Suggested: 3.
- **Repeat the self-answer measurement in another repo**: You would learn whether Claude could answer more of its own questions elsewhere; the full count costs about 1.3 million tokens and waits for a session in that repo. Size: large. Suggested: 3.
- **Record out-of-cycle session answers through `--answered`**: The loop would save an occasional full round after you answer questions in a separate session. Size: small. Suggested: 3.
- **Align the record template's `8.` line with step 8's new rule**: You would notice nothing; it tidies wording in the loop's records and one old document, and may already be partly done. Size: small. Suggested: 3.
- **The board treats a repo with no `docs/working/` as not tracked**: The overview of your projects would not fail on a folder that is not a coding project; waits for a second such case. Size: small. Suggested: 3.
- **Keep a release entry's live-check history in a linked working doc**: Install notices would be shorter, with past test results behind a link. Size: small. Suggested: 3.
- **Usage log records host vs container**: You would notice nothing; two old decisions could at last be checked against real usage. Size: small. Suggested: 3.
- **cc-push refuses a `#` word, and the remaining guide notes go**: The push command would reject a pasted comment instead of reading its words as options; the guide half is done, and the rest needs a test on your computer. Size: small. Suggested: 3.
- **A launcher flag to refresh the cached Claude Code layer**: You could update Claude Code in the sandbox image with one option instead of starting each new container on an old version. Size: small. Suggested: 3.
- **`scripts/run-tests.sh` runs the confinement probe and confines itself when it can**: Tests would run in a sandbox automatically wherever one works; waits for the sandbox tool to return to be useful here. Size: medium. Suggested: 3.
- **A Landlock tier in `scripts/confine-tests.sh`**: Tests could be partly cut off from the network without the missing sandbox tool; needs a change to an earlier decision first. Size: medium. Suggested: 3.
- **A hermetic test for the interview profile's preflight**: You would notice nothing; the interview setup's start-up check would get its first test. Size: small. Suggested: 3.
- **Move claude-home payload assembly behind a workflows-owned entrypoint (036 [11])**: You would notice nothing; the cheap first half is a test that two lists of installed files agree, and the full move needs a check on your computer. Size: medium. Suggested: 3.
- **One owner for "the install dir" in cc-isolated (Q-089 A1 architecture F1, rubric C1)**: The sandbox launcher would warn you if it and its settings disagreed about where it is installed. Size: small. Suggested: 3.
- **Retire the stale idea-source row in `docs/dev-cycle.md`**: You would notice nothing; it removes one outdated line, and waits for you because only you edit that file. Size: small. Suggested: 3.
- **Narrow code-review's "default whenever a PR is prepared" description**: You would rarely notice; Claude would choose more reliably between reviewing code and preparing it to land. Size: small. Suggested: 3.
- **The network proxy's name pattern accepts a newline at the end of a name**: You would notice nothing; one refused address could no longer split into two log lines. Size: small. Suggested: 3.
- **Move the Claude Code version argument down in the Dockerfile**: Changing the Claude Code version would rebuild less of the image; waits for a change that forces a full rebuild anyway. Size: small. Suggested: 3.
- **The launcher reviews a copy of the saved memory that only the host sees**: A hostile program in the sandbox could not trick the memory review into exposing your own files; no case is on record. Size: medium. Suggested: 3.
- **Two sentences still say that memory lives in the project's volume**: The setup guide would say correctly where saved memory is kept; it rides with the next change to either file. Size: small. Suggested: 3.
- **Name the new version-check script in the repo's own coding rules**: You would notice nothing; one script name is added to a list with the next change to that file. Size: small. Suggested: 3.
- **The batch-routing reminder fires on a subagent's hand-back**: You would notice nothing; Claude would stop getting a pointless reminder when a helper reports back. Size: small. Suggested: 3.
```

## For the owner: text for `docs/dev-cycle.md`

No build may change that file. In its **Slots** bullet, replace the sentence that starts "No loop starts until you answer its brief's `approve-STEM` entry" (it ends "until you answer `[1]`.") with:

> No loop starts without your go, since loops spend your quota (Q-493 [1]). Once `docs/working/priorities.md` exists, that go is a line under its `## 1, build` heading: you sort the lines there, or say so in session, and the cycle works down level 1 in order. Only level 1 briefs, and those from before the list, fill the queue. A brief that had an `approve-STEM` question before then keeps it: `[1] go` starts it and `[3] hold` sets it aside.

## For the dev cycle

1. Create `docs/working/priorities.md` from "The first list", in the first iteration that runs a gate holding this change. Update it from the roadmap first: items that landed since 69abd2ee come out, new ones go under New.
2. File a watch for the measure (criterion 11), over the ten builds that start after the list exists. Count (a) the owner's messages and commits that sort or approve, divided by the builds the `10.` lines mark `(level 1)`, against 1 per build today; (b) the `taken back: STEM` marks on the `7.` lines (the owner's moves only). It came out badly at 1 or more per build, or at 3 or more taken back: then the question per brief was no worse.
3. The roadmap's "Agent: a script refuses to start or merge a build whose go was taken back" is half built: `--start` and `--prompt` refuse a brief outside level 1 (an unlisted one too, unless its `Applied:` line holds a go), and every brief while the list is malformed. Left: the merge, and the older go questions, which these modes do not read (a level 1 brief whose own question is on hold starts, unless the skill's go check stops it).
4. The owner's edit to `docs/dev-cycle.md` above touches the same bullet as the later-no build's two edits, if those are not in yet.

Failure-pattern skip: no fix commit repairs a fault that was on main; review fixes here are to this branch's own new code.
