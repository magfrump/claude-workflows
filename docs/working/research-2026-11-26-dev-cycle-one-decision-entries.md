# Research: the dev cycle files one decision per owner entry, answerable from one screen

Goal: `skills/dev-cycle/SKILL.md` says once, where entries are written, that an owner entry carries one decision and is answerable from one screen, and what the cycle does instead of bundling.
Problem framing: the skill's own steps invite bundles (step 6's one entry for every friction Idea, step 7's merge entry whose [1] also accepts a loop's pick) and say nothing on order, so merge entries put the options table under up to seventy quoted lines. Considered and discarded: a mechanical check in `scripts/questions.sh` (out of scope: another loop is changing that script; sketched under "For the dev cycle").
Project state: the global instructions already hold "One judgment per entry"; the skill did not apply it at the steps that file entries (cite: 639ad062 | docs/working/questions-archive.md Q-376).
Task status: implemented on feat/dev-cycle-one-decision-entries; dispatch 4 reworked criterion 6 per the owner's Q-391 answer; review-fix loop below.

Brief: `docs/working/briefs/2026-11-26-dev-cycle-one-decision-entries.md` (dispatch 2 built it, dispatch 3 escalated at the review cap as `handoff: blocked` with Q-391, dispatch 4 applies its answer; dispatch 1 left no commit).

## What exists

- Rules, "Attention is the budget": entries carry `**If you say no:**` after the question; the grammar is the global instructions' "Running questions document". Nothing about one decision or order.
- Step 6, "Ideas carrying reported friction": "put it in this iteration's one `you: judgment` entry, which numbers every such Idea and asks about them at once ... never one entry per Idea". A bundle by design.
- Step 4b: a deep audit asks per constraint "(one `you: judgment` entry)". A bundle.
- Step 7, ready marker with a body: "a review brief's merge entry quotes it under the `--check` lines, so [1] accepts the pick". Two decisions in one entry. For a self-merge brief the question went only to the record and the final message, with no entry, which the Final message rule ("an owner call only beside the questions-file entry that asks it") already forbids.
- Step 7 blocked/stopped: question, If-you-say-no, reason, then the marker verbatim; "A blocked entry's options are the loop's, in the quoted body", so its table sat inside the quote, last.
- Examples of today's shape: Q-385 (table after about 50 fenced, quoted lines), Q-386 (after about 71), Q-388 (after about 70). Q-386 already answered the board loop's question from the owner's Q-384 words in one line, with no second entry.
- Q-376: 28 Ideas in one entry, lettered lines with defaults, as the Ideas audit suggested (`docs/working/research-2026-11-25-roadmap-ideas-audit.md` line 362). The owner answered six Ideas by name plus "park the rest", could not answer B12 (its sentence did not say what it was), and A1-A6's "nothing has pointed at these" had not read `docs/working/feedback/`; A4 was wrong once it was read (philosophy-research F-008).
- philosophy-research F-007 ("judgment-entry-buries-the-decision"): an entry referring to sixteen sub-decisions held elsewhere.

## How the gate finds an entry and its answer (criterion 5)

Read: `ANSWER_AWK` in `scripts/lib/dev-cycle-read.sh` (`--check-answer`, and `--merge --approved` through `approval()` in `scripts/build-loop.sh`), `QKEYS_AWK`/`QDIFF_AWK` and `ANSWERS_AWK` in `scripts/build-loop.sh` (`--cycle-diff`, `--land-cycle`, `--main-log`), and `render_index` in `scripts/questions.sh`.

- `--check-answer` finds the entry by its `### Q-NNN` heading, reads the first `**Needs:**` line for Status and Opened, and the first line, outside fences, that starts `Q-NNN:` (or `- Q-NNN:`), `**Answer:`, `**Answer (` or `**Answered` (any case); any `#`/`##`/`###` line outside a fence ends the entry. `--approved` compares only the heading text with `merge-[gate-]STEM-SHA12`.
- `--cycle-diff` compares, per entry, only key lines: heading, Needs lines, answer lines (same labels), outside fences, in file order.
- `questions.sh index` takes ID, slug, route, Opened and Status from the heading and Needs lines, and its summary from the first prose line after them (it does not track fences): the question, unless a `Q-NNN:` answer line sits under Needs, and the same in either order.
- Answers are written directly under the Needs line (Q-385, Q-386, Q-374 and step 0.1's close all do), so they precede every body line in either order.
- Quoted material is either inside a fence (the `--check` lines, the marker body in Q-385/386/388) or `> `-prefixed (`--marker` prefixes every line with `> `, an empty one with a bare `>`, `scripts/build-loop.sh` line 131 and the `--marker` code near line 1282, at c6c5f843; the `> Reason:` line), so no quoted line is a heading, a Needs line or an answer line, wherever it sits. Table rows start with `|`.

So moving the table above the quoted material changes no key line and no key-line order: none of the three readers sees a difference. No stop.

## Design choices

Divergent design, seeded with `docs/constraints.md` (639ad062) and the brief, for the one choice with three or more viable options:

**A loop's tentative-pick question at a merge (criterion 6).** Options:
1. Status quo: the merge entry quotes it and [1] accepts the pick. Two decisions in one entry; fails the brief's goal.
2. Always a second entry for the question; the merge entry takes no side.
3. Apply the owner's recorded words when they settle it (one line in the merge entry quoting them, as Q-386 did); else its own entry if it needs the owner by the Rules' test; else the pick stands as a default named on the `7.` line and in the final message. Merging takes no side; a different later pick is a roadmap item.
4. Hold the merge entry until the question is answered.
5. Send the branch back to its loop as blocked.

Pruned: 4 makes a finished merge wait on the user when a fail-closed alternative exists (S10); 5 spends a dispatch per question (S2) and the loop cannot answer it anyway. 1 fails the goal. Dispatches 2 and 3 took option 3 with its own entry; its reader drew a new gap every review pass from 2 to 5 (see "Who reads the answer", history) and the loop escalated as Q-391.

**Q-391's answer (dispatch 4).** The owner answered [2], amended (`docs/working/questions-archive.md`, Q-391 answer line, at 47cabb98): the loop's pick stays a default, with no separate pick entry and no reader across steps 3, 6 and 8, but when a loop made a small bundled choice the merge entry spells out the alternative as its own option, `[4] merge with <alternative>`, and `[1] merge` still accepts the pick in one answer. So step 7 now: an owner answer on record that settles the pick is applied (one quoted line); else the pick stands, named on the `7.` line; a review brief's merge entry names the pick in [1]'s cell and, when it needs the owner by the Rules' test, offers the loop's strongest other option as **[4] merge with ALT**. The `apply Q-NNN, STEM's pick` item, its answer reading and its step 3, 6 and 8 exceptions are gone.

**What [4] does (divergent design, seeded with `docs/constraints.md` at 47cabb98).** `--check-answer` reads `[4]` as `unrecognized`, and `approval()` in `scripts/build-loop.sh` merges only on `keep` (option 1) for the one TIP in the heading. Options:
1. [4] re-dispatches the brief as `done` does, [4]'s ALT the loop's note; the changed tip gets its own merge entry. `--check-answer` prints only `unrecognized Q-NNN` (and `from PATH:LINE` for an answers file) for a [4] (review pass 6). Pass 6's fix had the cycle read the answer line itself; pass 7 found that read undefined (which line, bare `4`, `**[4]**`, a missing line, a moved main) and against the Rules' "read only through `--check-answer`". So, per the fix discipline's re-fire rule, step 7 no longer reads it: on an entry offering [4], any `unrecognized` answer re-dispatches as `done` (Applied `redispatch`), and the loop reads the answer from the default branch, as it already does for [3]'s note (step 10's "Answered for you" line, now with an answers file's PATH:LINE). Residual: prose that is not [4] (a typed "merge", say) also goes back to the loop, costing a dispatch; nothing merges without a [1].
2. [4] approves this merge and files ALT as a follow-up agent item: needs `--approved` to accept [4], a change to gate code (GATE_CODE in `scripts/lib/dev-cycle-read.sh`, whose merge takes a `merge-gate-` entry), outside this brief's scope (the skill).
3. The cycle applies ALT on the loop's branch itself, then files a merge entry: the orchestrator does not build (step 7 only reads loops), the new tip is unreviewed, and it still takes a merge entry.
4. Leave [4] `unrecognized` (record and final message only): the owner's choice is never acted on (S10).
5. Spell the alternative in [3]'s cell instead of a [4] row: today's reader, but not the separate option the owner asked for.
Pruned: 2 (out of scope here), 3 (role and H1-adjacent: unreviewed change), 4 (S10), 5 (the owner's words). Path A: option 1, which reuses [3]'s route (S3) and adds no stop beyond the merge review any changed tip already gets. Its cost, a second merge entry after a [4], is what option 2 would remove; that is a gate unit, put to the cycle below and in the marker.

One-line notes on the other choices:
- Where the rule lives: one Rules bullet after "Attention is the budget", pointed at from steps 3, 4b, 6 and 7 (S3). Step 8's pointer was not added: a pin in `test/scripts/build-loop-orchestrator.bats` holds its sentence whole, and the Rules bullet says it applies at every step that files an entry.
- Where defaults go: after the signal on the item's roadmap line as `Default DATE: WHAT`, WHAT never saying parked or dropped (the digest reads those words before `Signal:`), limited to moves the cycle makes alone (agent work, Done, left as it is), since "parked" and "Dropped" already need an owner answer. A friction Idea takes no default: step 6 moves it to Now or files its entry.
- The "needs the owner" test: changes what is theirs (named files, their host), spends their time or quota, reorders their stated priorities, or rests on a fact only they have, and no answer or decision on record settles it. Taken from the Q-376 "Why it's yours" line and the Rules' existing re-ranking rule.
- Blocked entries: the orchestrator writes the loop's options as the table (the loop's numbers, attributed to the loop) above the quoted body, so the table is no longer inside the quote.
- The `> Reason:` line of a blocked/stopped entry stays above the table: it is one line and the thing decided on. The Rules name it as the one exception to "quoted text goes last" (review pass 1).
- Step 4b: one entry per constraint the audit proposes to change, the rest kept.
- Rider "review by choice:" sits after step 8's brief-lines block: inside it, it changes the `brief` convention's fingerprint (`scripts/lib/migrations.sh check` refused), and the sentence asks nothing of existing briefs.
- History, superseded by Q-391's answer. Who read the answer to a pick entry (review passes 1-5, all three reviewers): the entry lists the loop's pick as [1] and the interim and at most two of its other options as [2] and [3], renumbered with the loop's number beside each, any others named below the table (the answer rule reads only [1]-[3]). A roadmap Now item `- **Agent: apply Q-NNN, STEM's pick** (filed DATE, step 7).` names it; that exact title is what steps 3, 6, 7 and 8 recognise, and the item is its own record (no `Applied:` item). Step 7's one `--check-answer` call takes those items' IDs, so an answer in the entry or in an answers file is read, and its word decides: `keep` (the pick) → Done; `drop` or `done` (options [2] and [3], not actions) → the item retitled `- **Agent: STEM, option OPTION**`, filed with this iteration's date, citing the printed `from PATH:LINE` (no ID, since an answers-file answer leaves the entry open) or, for an answer in the entry, the ID (answered, so it holds nothing); `unrecognized` (prose) → as a different pick at a merge, what the answer names becomes agent work and the item goes to Done. Steps 3, 6 and 8 leave the item to step 7: an answer in the entry frees it in the digest before step 7 runs (pass 3), step 3 could file a second entry for it (pass 4), and step 8 could brief it (pass 5). Pass 1 named step 6 as the reader, which has no outcome for a different pick (pass 2); pass 2's reader needed facts `--check-answer` does not print (pass 3); pass 3's left the title, options past [3] and step 3 open (pass 4); pass 4's left step 8, the fourth option and the retitle's wording open (pass 5). Not the brief's `Asked:` line: an `Asked:` item at TIP stops step 7 from merging the tip ("only has its answers read").
- Owner words that settle an item come only from the default branch, from a questions file's answer line, an answers file or a `docs/decisions/` record naming the owner's call, quoted with PATH:LINE, never from a loop's branch or marker (security pass 1, finding 2; narrowed to answer lines and owner records in pass 2, finding 1, since questions files also hold quoted loop text and agent Interim lines); the final message names each applied answer beside the defaults. Step 7's copy of the rule points at the Rules and asks for PATH:LINE too (API pass 2, N5).
- Where a default goes: after the signal on an Ideas line, after the motive on a Now or Next line (API pass 2, N3), at the line's end on a Done line (passes 3 and 4); a friction Idea takes none, said in the Rules (N4). A `<!--` in a cell or quoted line replaces that cell or line, a quote keeping its PATH:LINE (N7).
- Declined in pass 2: N8 (defaults are overruled in session only; they have no ID, and an answers-file route for them would be a new channel).
- The release entry's count rule keys on what the installer reads (`devcontainer-config/` and `CLAUDE_HOME_SRC` in `devcontainer-config/install.sh`), not on `/opt/claude-workflows`: keyed on the image, `global-instructions/CLAUDE.md`, installed as every session's instructions, would have been counted, not listed (security pass 1, finding 1).
- `review by choice:` stays a sentence, not a key line: the brief asks for a sentence holding those words, and nothing reads it mechanically (API pass 1, F7, declined).

## Riders (criterion 7)

All three fit in their sentence: step 8 (`review by choice:`), step 0.1 (a count for `docs/` and each other top-level directory the installer does not read: it reads `devcontainer-config/` and the `CLAUDE_HOME_SRC` paths), step 6 (an Idea whose own text calls its friction closed stays, with the reason on the `6.` line). None left out.

## Size (criterion 8)

`skills/dev-cycle/SKILL.md` goes from 1250 lines (main at 47cabb98) to 1284: net +34 after dispatch 4's final review pass (+37 at dispatch 3's pass 5, the pick entry's reader the overshoot). Dropping the reader and rewrapping the Rules bullet and step 7's ready paragraph took it to +32; the final pass's fixes (step 7's against-the-pick clause, step 10's [4] line) to +34, 4 over the 30-line aim: the 21-line Rules bullet and the three riders (+5) are most of it. S2's 30-line budget is for always-loaded context, and the skill loads only when the dev cycle runs.

## Invariants

- Entry grammar is the global instructions'; nothing here changes it (criterion 9). `bash scripts/lib/migrations.sh check` exits 0.
- Heading shapes the gate requires (`merge-`, `merge-gate-`, `blocked-`, `stopped-`, `capped-`) are unchanged.
- Every existing pin in `test/scripts/build-loop-orchestrator.bats` passes.

## Prior art

- Q-386's one-line answer of a loop question from Q-384's words (iteration 2026-11-26-2143).
- Step 7's existing handling of a self-merge brief's pick ("a different pick the user then names becomes a roadmap item"), kept for both policies.

## Gotchas

- Failure-pattern skip: the branch's fix commits correct prose this branch wrote (pass 6: an answer the skill told the cycle to read that the gate does not print); the escalation itself is recorded in the rubric, and no new repo-wide pattern beyond the review-loop cap research already on main.
- Failure-pattern grep: no matches found
  (`grep -n -i -E 'bundl|one-decision|options-table|owner-entr|judgment-entr|marker-body|quoted-marker|tentative|merge-entr|entry-answer|answer-line' docs/failure-patterns.md`)
- Step 8's sentence "a call any step produces is filed this iteration (the Rules' "Attention is the budget"), and one no entry asks holds nothing." is pinned whole.
- The `brief` convention is fingerprinted from step 8's block between "For each, write" and "line a loop's merge changes."; a sentence inside it needs a migration registry line in gate code.

## Tests

- New case in `test/scripts/build-loop-orchestrator.bats` pins the rule, step 7's new lines, the removed bundling sentences and the three riders.
- Ran: `test/scripts/build-loop-orchestrator.bats`, `test/questions-doc.bats`, `test/scripts/convention-migrations.bats`, `test/scripts/build-loop-free.bats`, `test/scripts/build-loop-health-prep.bats`, `test/scripts/build-loop-check.bats` (the suites that read the skill): 233 of 233 at dispatch 3, 247 of 247 after merging main in dispatch 4 (and again after the final fixes). `scripts/hermeticity-lint --root .` passes. `scripts/confine-tests.sh --probe` exits 3: "confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run.", so the suites ran unconfined and the health check is the full gate.

## Review plan

Token estimate before the first pass: about 2M. Dispatch 4's estimate, before pass 6: about 1.5M (two `--loop-pass` passes at about 0.35M on a 30 KB diff, and the final pass, k=3 plus two critics, at about 0.8M) (two `--loop-pass` passes at about 0.5M each on a 60-line prose diff in a 105 KB skill, and a final pass with three fact-check runs at about 1M).

## Review-fix loop

Five passes, over the 3-iteration cap (`workflows/review-fix-loop.md`); decision `escalate`, recorded in the rubric, with the question in the branch's `handoff: blocked` marker. The pick reader (step 7) drew new gaps on passes 2-5; everything else settled by pass 2. Fact-check runs: 1, 1, 1, 1, 1. Tokens: about 3.3M across five passes against the 2M estimate.

Dispatch 4, after the owner's Q-391 answer granted a re-review (read as a bound of 8): pass 6 (`--loop-pass`, k=1) found a behavioural red (step 7 acted on a [4] answer `--check-answer` cannot show) and short-circuited; pass 7 (`--loop-pass`, k=1, security and API consistency) found ambers in the [4] path, which 79fe11ed fixed by removing the cycle's own read of the answer line; pass 8, the final pass (k=3, full branch, two critics), found no red and no behavioural Incorrect, doc-only stale counts in this doc, and three ambers in the skill (step 10 gave a re-dispatched loop no pointer for a note-less [4]; an answers file's PATH:LINE was lost if the send-back slipped; an owner answer settling the pick against the loop still merged). Those are fixed after the final pass and unreviewed, the loop's bound reached: decision `escalate` in the rubric, the merge entry being the human review. Fact-check runs: 1, 1, 3. Tokens: about 1.3M across the three passes.

## For the dev cycle

- `docs/dev-cycle.md`, the policy paragraph: "the orchestrator files one merge entry ... holding `--check`'s output, and merges only on your `[1] merge`" stays true but is now incomplete: a merge entry for a loop with a tentative pick may offer a fourth option, `[4] merge with ALT`, which sends the branch back to its loop to switch to ALT, and the changed tip gets its own merge entry.
- A cheap mechanical check, for `scripts/questions.sh check` once its other loop lands: in an open `you:` entry, refuse (or warn) when a fenced or `> `-quoted block of more than N lines precedes the options table, and when an entry holds more than one options table or more than about ten lettered/numbered item lines with per-line defaults.
- The "review by choice:" sentence is a brief rule placed just outside the `brief` convention's fingerprinted block; if the cycle wants it inside, that needs a `mig ID brief FP - - 'none: ...'` line in `scripts/lib/migrations.sh`.
- Final message: it now names where the defaults the rule took are written.
- A gate unit could let `--approved` read a merge entry's `[4]` as approval of this tip plus a follow-up agent item applying ALT, so a [4] answer costs the owner no second merge entry. It changes `approval()` in `scripts/build-loop.sh` and `ANSWER_AWK`'s option rule (gate code), so it is its own unit; put to the owner in this branch's marker.

## Files read

Last verified: 2026-12-01 (dispatch 4)
skills/dev-cycle/SKILL.md
global-instructions/CLAUDE.md (as loaded: "Running questions document")
docs/working/questions-archive.md (Q-376, Q-385, Q-386, Q-374)
docs/working/questions-archive.md (Q-388, archived by 47cabb98)
docs/roadmap.md
docs/working/idea-log.md
docs/working/research-2026-11-25-roadmap-ideas-audit.md
docs/working/feedback/philosophy-research.md
docs/constraints.md
docs/dev-cycle.md
docs/failure-patterns.md
scripts/lib/dev-cycle-read.sh
scripts/build-loop.sh
scripts/questions.sh
scripts/lib/migrations.sh
test/scripts/build-loop-orchestrator.bats
workflows/research-plan-implement.md
