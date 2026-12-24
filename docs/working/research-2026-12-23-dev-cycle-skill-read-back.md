# Research: the dev-cycle skill notices a cut copy of itself and reads the rest back

- **Goal**: a dev-cycle session whose copy of the skill was cut by a conversation summary notices it and reads back the missing part before it acts.
- **Problem framing**: after a summary the orchestrator works without the second half of its rules and nothing in the skill tells it to look (only Claude Code's own truncation note does). Considered and discarded: "the skill costs too many tokens"; the design measured the possible saving as real but small (under 3% of an iteration).
- **Project state**: this branch delivers unit 1 of the skill-split design · unit 2 (two reference files) waits on this unit's result · not blocked (cite: docs/working/research-2026-12-22-dev-cycle-skill-split-design.md)
- **Task status**: complete

"The design" below is that cited doc. H2, S3 and the like are lines of `docs/constraints.md`.

## What exists

- `skills/dev-cycle/SKILL.md` is 133,843 bytes (133,767 characters) at 025837a9, and the image's copy under `/opt/claude-workflows/` has the same size [observed]. A summary puts back its first 60,000 characters, which now end inside step 4 [observed: the design's `ctx2.py` run, and the heading offsets]. On older Claude Code versions it was 20,000.
- The Rules, which say what a stop is, start at character 1,323. The Wait paragraph is the file's last, and its last sentence occurs once [observed].
- `test/scripts/build-loop-orchestrator.bats` pins the skill's sentences, by section, through its `sect` helper.

The fault is still live. The design's `ctx2.py`, run over 2026-12-23 alone, found 8 summaries that cut the skill and were followed by an iteration on the cut copy. Part of the file was read back after 2 of them.

## Invariants

- The skill's last sentence ends the Wait paragraph and stands nowhere else, or the rule could satisfy itself [observed; now tested].
- `ctx2.py` finds the skill by the words "The outer loop. The inner loop"; they are unchanged [observed].
- No field is added to the cycle record, and no reference file is made (the brief's criterion 4).

## Do the steps the rule names still exist and fall where it needs them?

Yes, all of them. The commits since the design's last reading (ecc696df) changed step 7's merge entry (the "Open points" line and its neighbours), one dispatch bullet in step 10 and the final message's list. No step the rule names moved.

| The rule says | In the skill now |
|---|---|
| before step 7 | `### 7. Collect`, which reads loop results and merges |
| before step 9's land | `### 9. Record and land`, "Then land WT's branch"; the reader test's wait of up to 45 minutes comes before it |
| before step 10 | `### 10. Dispatch` |
| after step 10's wait for the health check | step 10's "The check's result", which waits inside the iteration and then always lands |
| the end of its Wait paragraph | the file's last paragraph |

The 20,000-character place holds too: the rule sits between the intro and `## Rules`, and ends at character 2,410.

## What I changed from the design's text, and why

- **"Whole" means no gap, not only that the last sentence is there.** The design's check was the last sentence alone. The review showed two honest slips that pass it: a middle range that errored or came back short while the last one succeeded, and an earlier Read of the tail only. The rule now asks that the copy and the reads together run without a gap to the last sentence, and says that a short range is read again. "And can still see" is there because a Read whose output has left the conversation fills no gap.
- **A gap that stays is a stop too, not only an unreadable file.** The design said to check that the last sentence came, but not what to do when it did not. H2 (fail closed and loudly) wants a refusal.
- **The stop points to the Rules and adds what the final message says.** The Rules already say what a stop does (end the iteration, file it once, name it in the final message), and they sit inside the first 20,000 characters, so a cut copy has them. Restating them would be a second copy (S3).
- **"a summary's own mention of that sentence does not count" is new.** A summary may describe the skill's ending in its own words or quote it, while the middle of the file is still missing.
- **What whole means now comes before when to check.** The occasions are the design's.
- **The wakeup sentence gives its reason**: bare `/dev-cycle` adds the whole skill each time (29 of 29 in the design; 13 of those were wakeups in a running conversation, 16 a session's first load). It stands at the first mention of a wakeup, not at the end of the cases, so that "Otherwise every thread waits on the user" still follows the case it negates. It does not claim that `/loop /dev-cycle` adds none on today's Claude Code, because no such wakeup has been seen after 2.1.337. `wake.py`, run again for this unit, still shows none since 2026-12-10.

Kept from the design: "as line ranges", with no size given. The design expected the missing part to exceed what one Read returns. That varies: a Read of the installed copy from step 4b's heading (line 707) returned everything to the last sentence in some sessions, and one session refused it (26,458 tokens against a limit of 25,000). So the rule asks only that the ranges leave no gap.

No choice here had three or more viable options, so divergent design was not run. The design settled the approach; the placement (own paragraph before the Rules, or a first bullet in them) had two, and the paragraph is read first.

## Other text that names the wakeup prompt

Searched with `git grep` for `wakeup`, `wake-up` and `ScheduleWakeup`, and for `/dev-cycle` as a command, in the whole tracked tree outside `archive/`, `docs/reviews/`, `docs/working/cycles/`, `runs/` and `test/skills/`; `docs/working/` was searched for lines that name both a wakeup and a prompt or command. That covers `README.md`, `AGENTS.md`, `guides/`, `workflows/`, `global-instructions/`, `docs/dev-cycle.md` and the decision log.

- Nothing gives bare `/dev-cycle` as a wakeup's prompt. The skill's description, its closing words to the owner and decision log row 72 already say `/loop /dev-cycle`.
- The skill's other uses of "wakeup" (step 9's reader test, step 10's check) say not to wait by one, and name no prompt.
- So nothing else changed. The skill is the only place that tells a session what to do here, and it is its own documentation (a Done line in `docs/roadmap.md` describes the loading and agrees).

## Gotchas

- Failure-pattern grep: FP-082, FP-106, FP-152, FP-156, FP-163
  - FP-082, FP-106 and FP-156 are assertions that stayed green without covering their subject. Each new check was therefore run against a changed copy of the skill (next section).
  - FP-152 is a range read that ran past its end. The test takes the rule's paragraph up to its blank line and fails when that line is not in the first 20,000 bytes.
  - FP-163 is a test that never saw the real location. The test pins the absolute path; the installer's tests cover copying the `skills` tree and the Dockerfile's `COPY` line, and no test looks for this file in a built image (it is in the current one).
- The rule is prose that a model has to follow. No test can show that it is followed; the "It did not work if" test below can.
- `scripts/confine-tests.sh --probe` exits 3 here. Its first line: "confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run." So the evidence is `scripts/run-tests.sh` plus the hermeticity lint.

## Plan and tests

One step: the rule, the wakeup sentence and two tests, 46 changed lines. The skill is not an enforcement file by `hooks/live-verify-gate.sh`'s patterns, so no trailer or pre-mortem is due.

Not run: `/self-eval dev-cycle` (pr-prep step 3a). The change adds one rule and one sentence, and no step, input or output that the rubric scores.

Each change below was made to the skill by a script, and the test named went red, then the file was put back:

| Change | Red test |
|---|---|
| rule removed; rule moved across the 20,000 mark | first |
| path made relative; "Only that file counts" removed; the stop removed; an occasion removed | first |
| the no-gap condition, its "and can still see", the reread of a short range or the "summary's own mention" clause removed | first |
| rule quotes the last sentence; last sentence removed; text added after the Wait paragraph | first |
| step 7's heading renamed; step 9's land or step 10's wait reworded | first |
| the wakeup prompt made bare `/dev-cycle` | second |

## Did it work? (the design's test, restated for the watch)

**It did not work if**, among the first 6 summaries that cut the skill and are followed by an iteration on that cut copy, there is one where the reads made within 5 minutes of the first response after the summary do not cover the file from the last heading in the cut copy to its end.

How to run it, from any directory you can write to:

1. Save the Python block of the design's Appendix B as `ctx2.py`.
2. Run `python3 -I ctx2.py CHECKOUT DAY`. CHECKOUT is a checkout of main. DAY (`YYYY-MM-DD`) is the day after the release that carries this rule, so that no iteration under the old image counts.
3. Read the list printed last but two, one item per summary: its time, the cut, the minutes to the first read, how many iterations started on the cut copy, the last heading in that copy, and the ranges read within 5 minutes. Count only items whose number of iterations is above 0.
4. Compare the ranges with the line of that heading in the installed file. The script prints the ranges asked for, not what came back, so look up in the transcript whether each Read returned its whole range. A range printed as `OFFSET+page` had no limit, and one printed as `other` was read by a command the script cannot parse: look up where those ended too.

The script prints no conversation text, only counts, times, headings, line ranges, versions and names, and it writes `ctx2.json` in the current directory. "cannot tell: no cycle record on or after that day" means DAY has no record yet: run it again later. "cannot tell: compactions, but no record of the skill text put back" also comes when only sessions that ran no dev cycle were summarized: run it again later, and repair the script only if a dev-cycle session was summarized since DAY. "cannot tell" about the marker words means that the script needs repair. Six such summaries were estimated at about 9 days. At the rate of 2026-12-23 (8 in one day) they come sooner.

## Files read

Last verified: 2026-12-23
skills/dev-cycle/SKILL.md
docs/working/research-2026-12-22-dev-cycle-skill-split-design.md
docs/working/briefs/2026-12-23-dev-cycle-skill-read-back.md
docs/constraints.md
docs/failure-patterns.md
docs/decisions/log.md
hooks/live-verify-gate.sh
test/scripts/build-loop-orchestrator.bats
workflows/research-plan-implement.md
workflows/pr-prep.md
workflows/review-fix-loop.md
skills/code-review/SKILL.md

## For the dev cycle

1. **When the image that carries this rule is released, file a watch** (route `trigger`, `docs/working/watching.md`): "Did the read-back rule work?", with the test and the four steps above. It closes at the sixth summary that counts.
   - All six read back whole within 5 minutes: unit 2 of the design (two rarely used blocks moved to reference files) goes to Next.
   - Any other result: a roadmap item for the design's option 10, a hook that puts the text back after a summary. Unit 2 is then not built.
   - "cannot tell": run it again later or file a roadmap item to repair the script, as the paragraph under the four steps says for each message.
2. **In the same watch, note two facts:** whether the first `/loop /dev-cycle` wakeup added a copy of the skill (the design's Appendix C, `wake.py`), and whether the cut is still at 60,000 characters. If a wakeup does add a copy, the prompt stays and only the design's cost estimate changes.
3. **Until that release**, an iteration on a cut copy follows the design's interim: read the installed file from the last heading in sight to the end.
4. No question for the owner.
