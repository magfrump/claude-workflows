**Nothing has to be fixed before the next build is started or counted. The spend count is right to the token. But an owner's later "no" does not always stop a build or its merge: until F1 and F2 are fixed, give a [2] or [3] in session and also change any answers-file line that says otherwise.**

# Post-hoc review of the unread commits in four merges

- **Goal**: Review the commits that no review pass read in merges ecd983c8 (the owner's go before each build), 998be9ed (the size line in the go question), 0995b24a (the count of what a build used) and e14b31f8 (the smaller review for text-only changes).
- **Problem framing**: Eight commits, two of them small, reached main unread and steer every later cycle, build and review. Considered and discarded: "review the four merges again whole" (passes read the rest, and the brief rules it out).
- **Project state**: a report only · follows four merges the owner approved in session · not blocked (cite: e14b31f8)
- **Task status**: complete

## Which pass read each commit

| Merge | Commit | Read by |
|---|---|---|
| ecd983c8 | 391df3ad | pass 1 |
| | 1a25e7b6, 2db38759 | pass 2 |
| | 2f16eca3 | pass 3 |
| | **8cdfeb62** | **none** |
| | c4baf0bd | review records only |
| | c1595c8d, 1ff33c9f, 5ab545de | the follow-up pass |
| | **8156dc78** | **none** |
| | b312ed97 | review records only |
| 998be9ed | **f51b6ddb** | **none** |
| | **782f0685** (two roadmap items) | **none** |
| 0995b24a | 428b7668 | its one pass |
| | **d8219e35** | **none** |
| | **e190166b** | **one line of the dev-cycle skill: none**; the rest is review records |
| e14b31f8 | 8746af78 | pass 1 |
| | ee0dfcd5, ea65edaf | pass 2 |
| | ee89fd60, a34ad03a | pass 3 |
| | **44a9233c, 56f8fd72** | **none** |

**How this was checked.** Each review report opens with the commit it read. I read that line, and the report's scope line, at every commit that changed the report, and gave each commit to the first pass whose range holds it. The four merge commits add nothing of their own: `git merge-tree` gives the same tree as each merge, and `git diff-tree --cc` prints nothing [observed].

**One correction to the brief.** It lists c1595c8d and 1ff33c9f without saying whether they were reviewed. They were: the follow-up pass's range was `c4baf0bd..HEAD`, and its fact-check has claims on both.

**The review.** One `/code-review` pass over the bold rows, each read as the file stands on main at c1cc01a3: one fact-check run (k=1), then security, API-consistency, performance and tech-debt critics. The two roadmap items and 8cdfeb62's watch entry were read, but not checked claim by claim.

## Findings

Line numbers are main's at c1cc01a3. "The skill" is `skills/dev-cycle/SKILL.md`. Severity is for a reader of this report; the rubric in `docs/reviews/` has the review's own tiers.

### F1. Medium: a finished self-merge branch can merge after the owner's [2]

The skill, `:932` (step 7, the self-merge bullet), against `:1190-1192`: "no later run starts and its branch does not merge."

- **What happens:** step 7 merges ready branches first and reads answers later ("Then answers", `:1130`). Nothing in the merge bullet looks at the go question. In a scratch copy, an entry reading [2] printed `drop`, and `--merge` then merged the branch [observed].
- **It is wider than the order.** When the session and an answers file disagree, the answer check prints `skip`, which is only reported. The branch merged in that state too [observed]. A `reapprove-` entry (the second ask after a big surprise) has the same gap. A [3] does not: the text says a run already going still merges.
- **Limits:** only briefs that may merge themselves, only within their allowed paths, and a merge can be reverted.
- **Add to the self-merge bullet, before `--merge`:** "First run `--check-answer` on the brief's newest `approve-STEM` or `reapprove-` entry, if it has one. On `drop` or `skip`, or when the owner gave a [2] in session, do not merge. `drop` closes the brief as below. A `skip` waits: the final message names both answers and says the finished branch is held."

### F2. Medium: a changed answer does not reliably stop the next run

The skill, `:1624-1628` (step 10), `:1175` and `:1194-1201` (step 7), `:1307` (step 8).

- **What happens:** once a go is recorded, a [2] or [3] written only in an answers file reads as `skip`, not `drop` or `done` [observed]. Nothing says that the running loop goes on, or what the owner must do. A [1] in a file after a [3] in session also reads as `skip`, so nothing starts.
- **Then step 10 starts the next run anyway.** It rereads the answer only for a first run, or when the brief has a `reapprove-` entry or a hold. With a plain go and one run made, `--prompt` dispatched run 2 while the check read `drop` or `skip` [observed: the script allows it; no live cycle was run].
- **Worst case:** the owner writes [1] in a file and later says [2] in session. The cycle stops the loop and reports "dropped next iteration". The next iteration reads `skip`, leaves the brief open, and may start the loop again.
- **Change the start of `:1624` to:** "every first run (DISPATCHED 0, absent or not), and any run of a brief with an `approve-STEM` or `reapprove-` entry or a `hold` item, starts only when", the rest unchanged.
- **Add in step 7 after "A later [1] is the go.":** "To change a recorded answer, the owner gives the new one in session and changes any answers-file line that reads the old one. A new answer in a file alone reads as `skip`: say in the final message that a running loop goes on and nothing new starts or merges, and ask for the answer in session."
- **At `:1307` change the end of the [3] text to:** "a later [1], given in session, starts it; if the [3] is in an answers file, that line must change too". `docs/dev-cycle.md:43-44` needs "in session" as well.

### F3. Medium: a raw log saved by a review turns a text-only branch into a full one

`skills/code-review/SKILL.md:171-177` (the text-only command), against `skills/code-fact-check/SKILL.md:237` and `skills/code-review/references/rubric.md:629`, which tell reviewers to save output under `docs/reviews/execution-logs/`.

- **What happens:** any file there that is not `.md` makes the command print `full` [observed]. A branch that committed one fails the closing check and goes on under the full rules, which is what the smaller review was meant to avoid. 0995b24a committed three such logs.
- **It errs toward more review**, so nothing gets through unread. It costs tokens.
- **Add to "Text-only branches" in `workflows/review-fix-loop.md:77`:** "Do not commit raw output from a review (`docs/reviews/execution-logs/`): a file that is not `.md` makes the scope `full`. Quote the lines that matter in the report." This is safer than teaching the command to pass over a folder.

### F4. Low: the `spent:` line logs one run, but the size line reads it as a whole build

The skill, `:886-893` (step 7), `:1301-1303` (step 8), `:1485` (who may read old records).

- **What happens:** a brief sent back twice leaves three `STEM spent:` lines with no run number, and nothing says to add them. One go covers every run up to four, so quoting one run understates the likely cost. A run that was blocked or stopped writes the same line as a finished one.
- **Also:** step 8 is not in the list of steps that may read old records, yet its size line needs them. A cycle that keeps to the list would say none is logged. No text says what SIZE reads when the go question has no size line, as older ones do not.
- **Why now:** no record holds a `STEM spent:` line yet. Fixed before the first one, the format needs no exception for old lines. Counting before the fix does no harm.
- **`:889` and `:892`:** write "`STEM run N spent: ...`", N the dispatch number on the `10.` line. Add: "SIZE reads `?` when the question has no `**Size:**` line."
- **`:1301-1302`:** "then the weighted tokens of up to three briefs of that size that closed done, each the sum of its runs' `spent:` figures (find them with `rg -n ' spent: ' docs/working/cycles`, newest first; do not open the records for this)".
- **`:1485`:** replace the list of step numbers, which has gone stale, with "reading them only where a step says to, and only for what it names".

### F5. Low: when a [3] given in session takes effect is not said

The skill, `:1188`, `:1707`, `:1722`. A go acts in the same iteration, and a [2] in the next, with a wakeup set for it. A [3] has neither rule. If the hold waits for the next iteration, `/loop` can end with the slot still taken, though a [3] exists to free it.

- **Change `:1188` to:** "A go or a hold given in session is applied as its answer is written".

### F6. Low: after a clean first pass, a late fix restarts the text-only count

`workflows/review-fix-loop.md:84` and `:87`, `skills/code-review/SKILL.md:202`. A clean pass writes `Loop closed at`. If a fix for an optional item then changes the delivered text, a second pass is due, but it finds that line and starts a new loop. Its pass count and `Fact-check runs:` line start again. No loop has taken this path yet.

- **Add at the end of `:87`:** "Whenever another pass follows, first remove the `Loop closed at` line the last pass wrote."

### F7. Low: four gaps at the edges of the spend script

`scripts/loop-spend.py`. None changes a figure it prints today, as far as the logs here show.

- **`:186-188`, one agent logged in two sessions prints `?`.** This happened to 3 finished build loops on this machine. A session was ended and continued in another. In two cases one folder is a copy; in the third, each holds messages the other lacks, so only both together give the total. Read every folder found, merge their agents, and count an agent as finished if any copy says so. The script already counts each message ID once. An earlier review set this as the reason to come back to it.
- **`:26-29`, the docstring promises more than the check does.** A new count inside a known field, or usage in a known row type, passes with a plain total [observed with made-up logs]. Change to: "an unknown file, top-level usage count, row type that carries usage, or parent agent ends here; a new count inside a known field does not".
- **`:230-233`, two opposite gaps cancel out.** One compaction (a summary of a full context) that is marked but not logged, and one that is logged but not marked, give no `+`. Not seen in real logs. Add to the comment: "one of each in the same agent cancels out and is not seen".
- **`:45-46`, the comment names the wrong row.** The repeated usage sits in `attachment` rows, not `user` rows. Change to: "(an `attachment` row can repeat a nested agent's totals from its notification; that agent's log is read itself)".

### F8. Low: `Spent today` can be low without a mark

The skill, `:886`. A `spent:` line is written only for a build whose end notice this session read. A build that ended after its session closed gets no line, and the day's total stays plain.

- **Change the start to:** "For each task ID on a `10.` line whose run has ended and that no `spent:` line covers yet, whichever session ran it". The script finds an agent by ID in any session.

### F9. Low: small wording faults

| Where | Fault | Change |
|---|---|---|
| The skill, `:1196` | A [2] or [3] on an older entry counts for the newest, but only the newest is read from an answers file | "A [2] or [3] given in session that names an older entry" |
| The skill, `:1314` | `reapprove-N-STEM` takes N from the run count, so a second surprise before the next run gets the same slug and no new question | "(N one more than the highest `reapprove-` for that brief in either questions file)" |
| The skill, `:1300` | "small: one area and one review pass" cannot happen for code, which needs at least two passes | "small: one area and the fewest passes its review rules allow; medium: a few files with tests; large: gate code, several areas, or all three passes" |
| `skills/code-review/SKILL.md:164` | A change that fails only condition 2 of the text-only test keeps two critics, but that is said only where the reader has just been sent to the full review. Stage 1.5, which picks the critics, does not say it | Move it to the start of Stage 1.5: "A branch whose files pass the text-only scope's command but which fails its condition 2 keeps the security and API-consistency critics on each pass that reaches Stage 2." |
| `docs/dev-cycle.md:41-47` | The settings page does not mention the second ask | "If a loop turns up a substantial surprise, you are asked again (`reapprove-N-STEM`), or get a merge entry when the work is finished." |

### F10. Informational

- The merge entry repeats the loop's own claim that its branch was text-only (the skill, `:1043-1045`). The cycle could run the text-only command itself and say when it prints `full`. Optional.
- Of 54 single breaks tried in a scratch copy, the changed tests caught every one in a sentence they quote and 22 of 23 in the script. No changed test covers "its branch does not merge", "no later run starts" or the size definitions. The fixes for F1 and F2 should each pin their sentence.
- d8219e35's message says four real loops had been 1.4% to 2.0% low. There were five, from 0.5% to 2.0% low. The message can't be edited, and the script now counts all five fully.
- Tech debt, none of it urgent: one test pins 43 phrases of the go rule on very long lines, so any wording change touches several; the text-only pass rules are repeated in five files; and the dev-cycle skill grew about 3,300 characters a day in the last week, against 1,240 in the plan for splitting it (`docs/working/research-2026-12-22-dev-cycle-skill-split-design.md`). The tech-debt report in `docs/reviews/` has the figures.

## The second count

I wrote a separate counter in another language (Node), from the logs' own shape, sharing no code with the script. For one finished build, the earlier post-hoc review of the global instructions (agent a73a2d2ee5766c8e3), both give:

| | Script | Second count |
|---|---|---|
| Weighted | 8.20M | 8.20M |
| Raw | 31,025,156 | 31,025,156 |
| Agents | 11 | 11 |
| Input | 43,327 | 43,327 |
| Cache writes, 5 min | 2,691,110 | 2,691,110 |
| Cache writes, 1 h | 0 | 0 |
| Cache reads | 27,890,109 | 27,890,109 |
| Output | 400,610 | 400,610 |

Then I compared every finished build loop logged on this machine: 149 equal, none different, and 3 that print `?` (F7). Of the 149, 34 print "at least". The fact-checker's own third count, over every agent that started others, agreed on 145 of 155, and the other 10 print `?` for the same reason [observed].

**What it can't see:** a headless `claude -p` call, small helper calls that Claude Code does not log, and about 0.15% of requests that have no logged answer. Whether those last were billed is unknown.

**It could be used now.** About 60 past builds since 2026-12-21 can already be counted, mostly at 3M to 14M weighted tokens, though the size line would say that none is logged.

## The go rules, case by case

Each answer history was run through `--check-answer` in a scratch repo [observed]; the next action is from the text.

| Case | Next action | One clear action? | Do steps 7, 8 and 10 agree? |
|---|---|---|---|
| Go in session | Recorded at once; step 10 starts the build in the same iteration | Yes | Yes |
| Go in an answers file | Step 7 records it from the file and line; step 10 starts the build | Yes | Yes |
| Hold, then go, both in session | The brief leaves the queue, then the go replaces the hold | Yes for the go; when the hold acts is not said (F5) | Yes |
| Hold in session, then go in a file | `skip`: nothing starts | No: nothing tells the owner to answer in session (F2) | No: step 8 says "a later [1] starts it" |
| Hold in a file, then go in session | `skip` until the file line changes too | Yes: step 8 says so | Yes |
| [2] in session after the build started | The loop is stopped, and the brief closes in the next iteration | Yes, unless a file still says [1] (F2) | No: step 7 can merge a finished branch first (F1), and step 10 does not reread the answer (F2) |
| [2] in a file after the build started | `skip` when a go is recorded in the entry | No: the loop runs on (F2) | No, as above |
| Brief sent back | The first go covers it; step 10 starts the next run | Yes | Yes, but a later [2] is not reread (F2) |
| Brief rewritten, no big surprise | The same go covers it | Yes | Yes |
| Brief rewritten, big surprise | A `reapprove-` entry; no run before its own [1], which step 10 checks | Yes; a second surprise before the next run gets no question (F9) | Yes |
| Size line | Written with the go question | Yes | No: step 8 needs records it is not listed as reading (F4) |
| `spent:` line | Written when a build's end notice is read | Yes for one run; not for several (F4), or for an unread notice (F8) | No: step 7 writes per run, step 8 reads per build |

## The text-only rules, place by place

The four places agree. Two edge cases are left, F3 and F6.

| | Applies when | Passes | Ends |
|---|---|---|---|
| `skills/code-review/SKILL.md:161-206` | Owns the test: a command, then a reading of the diff | Points to the workflow | Points to the workflow |
| `workflows/review-fix-loop.md:77-89` | Points to the skill | Two; three if the second found a Must Fix, left one open, or found three or more faults in the delivered text; one if the first had no Must Fix and its fixes touch only the branch's records | After the last pass, with both conditions judged again on the tip |
| `workflows/pr-prep.md:159`, `:235`, `:255` | Points to the skill | "usually 2", pointing to the workflow | Points to the workflow |
| `scripts/build-loop.sh:2485` | "text-only" as the skill has it | "fewer passes", pointing to the workflow | Points to the workflow |

The prompt in `scripts/build-loop.sh` does not name the `--no-gate` flag; the workflow it points to does.

## Gotchas

- Failure-pattern grep: FP-216
- FP-216 is the same kind of fault as F1 and F2: an approval stayed in force after the owner took it back, because a conflicting answer was not treated as "stop". Its fix covered merge entries that an answers file contradicts. The go questions came later and need the same care.

## Choices made in this loop

- No plan document: the brief is the plan and allows only this report, its own status line and the review records. No choice had three or more viable options, so divergent design was not run.
- The critics ran although the fact-check had already found a blocking-tier item. The review skill allows skipping them then, because a later pass follows the fix. No fix follows here.
- Raw logs of the review were left out of the branch, because of F3.
- F1 and F2 are Medium and not High: each needs an owner to change an answer, and a merge can be reverted.

## Tests

`scripts/confine-tests.sh --probe` exits 3: "confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run." So this relies on `scripts/run-tests.sh` with the four suites the brief names, at c1cc01a3 (exit 0, 129 of 129 pass), and on `scripts/hermeticity-lint --root .` (pass).

## Files read

Last verified: 2026-12-29

- skills/dev-cycle/SKILL.md
- skills/code-review/SKILL.md
- skills/code-review/references/rubric.md
- skills/code-fact-check/SKILL.md
- workflows/review-fix-loop.md
- workflows/pr-prep.md
- scripts/loop-spend.py
- scripts/build-loop.sh
- scripts/dev-cycle.sh
- docs/dev-cycle.md
- docs/constraints.md
- docs/failure-patterns.md
- docs/decisions/log.md
- docs/working/research-2026-12-28-text-only-review.md
- docs/working/cycles/
- docs/reviews/
- test/scripts/loop-spend.bats

## For the dev cycle

Nothing here is fixed. The next build may start and be counted. Three pieces of work to brief:

1. **Make a later "no" stop the build and its merge: F1, F2 and F5, with F9's `:1196` and `:1314` rows.** Files: `skills/dev-cycle/SKILL.md`, `docs/dev-cycle.md` and the test that pins their sentences. Do this first. No script changes. Test: pin the new sentence in step 7's merge bullet and the one in step 10. Until it lands, treat a `skip` on a go question as "start nothing, merge nothing".
2. **Make the spend figures mean one thing: F4, F7, F8 and F9's `:1300` row.** Files: `skills/dev-cycle/SKILL.md`, `scripts/loop-spend.py`, `test/scripts/loop-spend.bats`. F4 is cheapest before the first `spent:` line is written. Test: a fixture with one agent in two session folders, once as a copy and once as a continuation.
3. **Close the text-only edge cases: F3, F6, and F9's code-review and settings-page rows.** Files: `workflows/review-fix-loop.md`, `skills/code-review/SKILL.md`, `docs/dev-cycle.md`. Each is a sentence. `workflows/` is on the list of paths that always need the owner's approval to merge.

The brief was unclear on one point: c1595c8d and 1ff33c9f had been reviewed.
