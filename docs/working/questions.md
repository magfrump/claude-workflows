# Running questions

Questions raised during autonomous work that did not justify stopping.

**To answer:** write `Q-0NN: <your answer>` anywhere — a reply, a file, a commit.
The ID is the whole handle; you never have to restate the question. Answers move
the entry to `questions-archive.md`, so this file only ever holds what is still open.

**Needs** is the route — who or what actually discharges the item, from
`docs/working/triage-2026-09-17-backlog.md` §3.1:

| Route | Meaning |
|---|---|
| `you: judgment` | Needs your taste or authority. The only real attention spend. |
| `you: terminal` | Needs your machine, not your mind. Collected into one paste below. |
| `you: walkthrough` | A hands-on walkthrough or playtest only you can do. |
| `you: fyi` | A quick read to acknowledge, answered `seen`. |

Agent work is on the roadmap (`docs/roadmap.md`), and conditions the cycle is watching are in `docs/working/watching.md`.

Maintained by `scripts/questions.sh` (`check` · `index` · `archive` · `next-id` · `open`).
The index below is generated — edit entries, not the table.

## Index

<!-- index:start -->
| ID | Needs | Question | Opened |
|---|---|---|---|
| [Q-376](#q-376--roadmap-ideas-owner-calls) | you: judgment | Twenty-eight roadmap Ideas need a word from you before a build loop may touch them. Take my default for eac... | 2026-11-25 |
| [Q-377](#q-377--review-below-recorded-policy) | you: judgment | Build loops review their own work more lightly than the policy you set: one general reviewer per pass, and ... | 2026-11-25 |
| [Q-378](#q-378--merge-gate-2026-11-25-board-answer-paste-on-early-stop-35a3cd548afc) | you: judgment | Merge the fix that makes the board's `answer` command print the text to paste whenever it stops before writ... | 2026-11-25 |
| [Q-379](#q-379--live-verify-hook-misses-loop-commits) | you: judgment | The hook that asks for a `Live-verified:` trailer does not see commits made by build loops or by the dev cy... | 2026-11-25 |
| [Q-350](#q-350--threat-model-walkthrough-2026-q4) | you: walkthrough | Walk through the risks you accepted in the build-loop design (about 20 minutes) and say for each: keep, tig... | 2026-11-20 |
| [Q-374](#q-374--image-lag) | you: terminal | Install the release that carries both board features you approved: the HTML page (`board.sh html`, Q-372) a... | 2026-11-24 |
<!-- index:end -->

## Open

### Q-379 · live-verify-hook-misses-loop-commits
**Needs:** you: judgment · **Opened:** 2026-11-25 · **Status:** OPEN

The hook that asks for a `Live-verified:` trailer does not see commits made by build loops or by the dev cycle's own session. Leave it and say so, check at merge time instead, or teach the hook to follow the command?

**If you say no:** nothing changes. The hook keeps checking only commits made from inside the repository it runs in, and the written rule in `CLAUDE.md` stays the only thing asking loops for the trailer.

- **Why it's yours:** the hook is one of your sandbox's enforcement files, and how much to rely on it is a trust call.
- **What the hook is for:** `hooks/live-verify-gate.sh` runs before every Bash command. When a commit changes a sandbox enforcement file under `devcontainer-config/`, it refuses the commit unless the message says whether the change was checked in a live container. You added it after two changes shipped unverified and sessions ran without DNS for six days.
- **What was found:** the hook lists the commit's files from the directory the hook itself runs in. A commit made as `git -C DIR commit` or `cd DIR && git commit` from somewhere else is judged against the wrong files, or none, and passes. Build loops and the dev cycle always commit that way. The loop also found that the dev cycle's own spelling, `git -C WT -c commit.gpgSign=false commit`, is one the hook never recognises as a commit at all, and that a command which stages and commits in one call is judged before the staging.
- **What I checked myself:** I ran the hook's test suite on main after the merge (`bats test/hooks/live-verify-gate.bats`): 45 of 45 pass, and five of the new cases pass only because the hook lets these commits through today. Their names start "KNOWN GAP". The other findings above are the loop's, not re-run by me.
- **Has it mattered?** Not on record. The loop counted 137 commits since 2026-09-19 that changed a gated file, and every one carries the trailer the hook asked for at the time. Under every option the launcher still probes a new sandbox config before a session starts and refuses one that fails.
- **One sentence is now wrong:** `CLAUDE.md` says the hook "refuses the commit otherwise". For commits made from another directory it does not. That file is yours; the options below say who would reword it.
- **Read:** sections 2, 5 and 7 of `docs/working/research-2026-11-25-live-verify-gate-outside-repo-test.md`; the new cases at the end of `test/hooks/live-verify-gate.bats`.

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] Leave it, say so, watch** | The hook's header and the two guides that describe it say which commits it sees, and a watch reopens this if a gated commit lands with no trailer. The watch needs a small tested script first | A small comments-and-prose change, which may merge without you; one line in `CLAUDE.md` from you | The hook stays inert for loop commits, and one could land unasked before the watch's check next runs |
| **[2] Check where a branch lands** | The merge gate refuses a build-loop branch that holds a gated commit with no trailer | One merge to approve | About a day of loop work on a check that may never fire; commits made straight on main stay uncovered |
| **[3] Teach the hook to read the command** | The hook follows the directory, the files the command stages and the other spellings | One merge to approve, after a large loop | A parsing slip refuses every loop's commits until the next release; some forms stay unseen anyway |

- **Blocks:** nothing.
- **Interim:** [1] without its watch: nothing is built, and the gap is on record here and in the tests. No check for it runs until you choose.
- **My read:** [2] is the proportionate fix if you want the gap closed, since every loop branch passes the merge gate and the gate runs from the image, not from a checkout a loop can write. [1] is reasonable if the 137 of 137 is enough for you. I would not choose [3].
- **If the answer differs:** nothing is redone. The research doc's last section sketches the brief for each option and lists the bypass families a change to the hook must cover.

### Q-378 · merge-gate-2026-11-25-board-answer-paste-on-early-stop-35a3cd548afc
**Needs:** you: judgment · **Opened:** 2026-11-25 · **Status:** OPEN

Merge the fix that makes the board's `answer` command print the text to paste whenever it stops before writing your answer?

**If you say no:** on an unexpected failure (a project directory that cannot be entered, a temp directory that cannot be made) `board.sh answer` and `answer-file` keep counting your answer as not written without printing the line to paste. The branch stays unmerged.

- **Why it's yours:** the change is in `scripts/lib/`, which the merge gate treats as its own code by path, so it never merges without you. No gate script uses these two files.
- **What it does** (the loop's report, with the diff read here): the "not written" printer now exits with a status of its own, so the board can tell "refused, and said so" from "a command failed". Every stop before your answer is written now prints `NOT WRITTEN to PROJECT: REASON` and the paste line. For an answers file, that line is counted not written and the lines after it still run.
- **Two exit codes change, both to the "refused before reading any repo" code, 2:** no temp directory (it was 1, with only `mktemp`'s message), and a registry file that exists but cannot be read (it was 1, with bash's message). The guide `guides/cross-project-board.md` lists both.
- **How it was reviewed:** by the code-review skill, in three passes: a first pass (one fact-check, plus security and API critics), a full pass with three fact-check runs, and a re-review of the fixes. No blocking finding; 30 lesser findings, 28 fixed and 2 acknowledged with a note. The loop stopped at its cap of three passes, so the third pass's own small fixes were checked by the tests and a lighter drift check, not by another reviewer.
- **Size:** 190 lines added and 30 removed outside `docs/`, of which 123 are new test cases (`git diff --shortstat main...35a3cd548afc -- . ':(exclude)docs'`).
- **Paths that never self-merge** (why this is a review entry whatever the brief said): `scripts/lib/board-answer.sh` and `scripts/lib/board-answer-file.sh` (gate code by path); `docs/failure-patterns.md` (one new entry, FP-191: one exit status that meant two things); `docs/reviews/override-log.md` and `docs/reviews/hallucination-patterns.md` (shared review records, one addition each).
- **Outside the brief's named files:** one line of `guides/README.md`, which still said answering from the board was not built.
- **What an attacker would want here:** an answer reported as written when it was not, or the reverse, so that you paste it twice or not at all; or text from another repo's questions file steering what the board writes. The change touches only how a stop is reported; each answer still passes `answer`'s own checks before anything is written.
- **Left for later, older than this branch** (seeded in the idea log): when the terminal's error stream cannot be written, `board.sh` can exit 1 although your answer is on main. The cause is in the dev cycle's shared reader (`scripts/lib/dev-cycle-read.sh`, the function `scrub_reexec`), which the loop left alone; the review's security pass rated it Medium. The guide already says to trust the `WRITTEN` line or the repo's log over the exit code.
- **Tests (the loop's report):** `test/scripts/board.bats` 62 of 62 (the 58 older cases unedited); health check "All checks passed" on the branch; hermeticity lint and shellcheck pass; `confine-tests.sh --probe` exits 3 here (no confinement primitive), so the suite ran unconfined.
- **Read:** the diff, `git diff main...35a3cd548afc -- scripts/ test/ guides/`; the review record `docs/reviews/code-review-rubric-2026-11-25-fix-board-answer-paste-on-early-stop.md` and the research doc `docs/working/research-2026-11-25-board-answer-paste-on-early-stop.md`, both on the branch (`git show 35a3cd548afc:PATH`); the brief `docs/working/briefs/2026-11-25-board-answer-paste-on-early-stop.md`.

TIP: 35a3cd548afc72ae65074064ff040565dcfd83db

`--check`'s lines:

```
ok docs/working/briefs/2026-11-25-board-answer-paste-on-early-stop.md 35a3cd548afc72ae65074064ff040565dcfd83db 69b456c7d6b204202eae3e766e3b4a8623c508e1
path docs/working/briefs/2026-11-25-board-answer-paste-on-early-stop.md M docs/failure-patterns.md
path docs/working/briefs/2026-11-25-board-answer-paste-on-early-stop.md A docs/reviews/code-review-rubric-2026-11-25-fix-board-answer-paste-on-early-stop.md
path docs/working/briefs/2026-11-25-board-answer-paste-on-early-stop.md M docs/reviews/hallucination-patterns.md
path docs/working/briefs/2026-11-25-board-answer-paste-on-early-stop.md M docs/reviews/override-log.md
path docs/working/briefs/2026-11-25-board-answer-paste-on-early-stop.md M docs/working/briefs/2026-11-25-board-answer-paste-on-early-stop.md
path docs/working/briefs/2026-11-25-board-answer-paste-on-early-stop.md A docs/working/research-2026-11-25-board-answer-paste-on-early-stop.md
path docs/working/briefs/2026-11-25-board-answer-paste-on-early-stop.md M guides/README.md
path docs/working/briefs/2026-11-25-board-answer-paste-on-early-stop.md M guides/cross-project-board.md
path docs/working/briefs/2026-11-25-board-answer-paste-on-early-stop.md M scripts/board.sh
path docs/working/briefs/2026-11-25-board-answer-paste-on-early-stop.md M scripts/lib/board-answer-file.sh
path docs/working/briefs/2026-11-25-board-answer-paste-on-early-stop.md M scripts/lib/board-answer.sh
path docs/working/briefs/2026-11-25-board-answer-paste-on-early-stop.md M test/scripts/board.bats
rubric docs/working/briefs/2026-11-25-board-answer-paste-on-early-stop.md: clean docs/reviews/code-review-rubric-2026-11-25-fix-board-answer-paste-on-early-stop.md: 0 red and 30 amber rows, none open
```

The loop's handoff note, quoted as it wrote it (its words, not checked line by line here):

```
> The board's answer command now prints NOT WRITTEN, a reason and the line to paste whenever it stops before writing, also when one of its own commands fails unexpectedly. Before, such a stop exited 1 with only the failing command's message.
> For an answers file (board.sh answer-file) that line is counted not written, the paste text is printed for it, and the lines after it still run.
> Known causes get a plain reason: the project's directory cannot be entered, or the board cannot make its temp directory. Any other stop reads "the board stopped (exit N) before moving PROJECT's main".
> How: the refusal printer now exits with a status of its own (86, never shown to you), so the board can tell "refused and printed" from "a command failed". The record is docs/working/research-2026-11-25-board-answer-paste-on-early-stop.md.
>
> No question for the owner. Three choices were made on the way, each with one option clearly ahead; the first two change an exit status, which the brief asked to be told about:
> - No temp directory (TMPDIR missing or full) now refuses the run with exit 2, "refused before reading any repo", in every mode. It was exit 1 with only mktemp's message. The guide lists it.
> - A registry file that exists but cannot be read is now exit 2 as well, with its own message, like a missing one. It was exit 1 with bash's message.
> - The printer's own exit status was chosen over a marker file (it fails when the temp directory is the problem) and over a shell trap (more code to get wrong).
> Nothing else in answer's behaviour changes: the 58 existing board tests pass unedited, with 4 new cases (62 of 62).
>
> Notes for the cycle (no owner needed). The research doc's section "Left (not changed here)" has the detail:
> - Worth a unit of its own, found by the review's security pass (rated Medium, older than this branch): when stderr cannot be written (a full disk, a closed terminal), board.sh can exit 1 although the answer is on main.
>   The cause is in scripts/lib/dev-cycle-read.sh:145, the function scrub_reexec, which pipes the board's stderr through a filter; under pipefail the filter's own failure becomes the exit status.
>   Suggested fix there: "{ scrub || :; } >&2". This file is the dev cycle's shared reader, so I left it. The guide already says to trust the WRITTEN line or the repo's log over the exit code when output cannot be written.
> - A Ctrl-C in the instant between the branch moving and the board noting it would report a written answer as not written. Found by reading, not run; also older than this branch.
> - After a stop that comes after the branch moved, a checkout with main out stays behind main and the board prints no repair line (exit 0, not 3). The guide now says so and names the repair command.
> - guides/README.md said answering from the board is not built yet; that line is corrected here, outside the brief's stated files, since the review raised it and it is one line.
> - Review: the code-review skill, three passes (a first pass, a full pass with three fact-check runs, a re-review of the fixes). No blocking finding. 30 lesser findings that needed an answer: 28 fixed, 2 acknowledged with a note.
>   The two: the scrub_reexec point above, and one reviewer claim that was partly wrong about code that is right. The rubric is docs/reviews/code-review-rubric-2026-11-25-fix-board-answer-paste-on-early-stop.md.
> - Not done: the loop stopped at its cap of three passes, and the third pass's own fixes (one one-token code change, one refusal message, one test sub-case, wording) were checked by tests and a lighter drift check, not by another reviewer pass.
> - One thing no commit can fix: the message of this branch's commit 81db3cf4 calls the guides index fix "C19"; in the rubric it is C18.
> - The review caught a false sentence I had added to the guide (that a malformed GIT_CONFIG_COUNT makes the board exit 1; the board drops that variable first). It is removed and logged in docs/reviews/hallucination-patterns.md.
> - Tests: bats test/scripts/board.bats 62 of 62; scripts/health-check.sh "All checks passed" at 2a6a8c7b; the hermeticity lint and shellcheck pass. confine-tests --probe exits 3 here (no confinement primitive), so the suite ran unconfined, as the brief allows.
> - A failure-pattern entry, FP-191, records the cause: one exit status that meant two things.
>
> Co-Authored-By: Claude Fable 5.2 <noreply@anthropic.com>
> Claude-Session: https://claude.ai/code/session_01LnnDaES8AJxEehvCW4CNAW
```

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] merge** | The gate merges this tip into main; it reaches your host with the next release (Q-374) | A few minutes with the diff | One `git revert` of the merge undoes it |
| **[2] drop** | The brief closes and the branch stays unmerged as reference | None | The missing paste text stays as it is |
| **[3] changes needed** | The branch goes back to its loop with your note | One line saying what to change | One more loop run, then a new entry at its new tip |

- **Blocks:** nothing else waits on this.
- **Interim:** the branch stays unmerged; main's `answer` is unchanged.
- **If the answer differs:** nothing is redone.

### Q-377 · review-below-recorded-policy
**Needs:** you: judgment · **Opened:** 2026-11-25 · **Status:** OPEN

Build loops review their own work more lightly than the policy you set: one general reviewer per pass, and no final three-run check. Leave that as it is for now, restore the policy, make the lighter review the rule, or measure first?

**If you say no:** nothing changes. Loops keep reviewing the way they do today, and the finding waits with the review re-evaluation you deferred on 2026-10-20.

- **Why it's yours:** it is your policy and your tokens. The first is how much review a change gets before it merges; the second is what that review costs.
- **What was found:** you noted on 2026-10-20 that every review pass seemed to run three fact-checks (a fact-check is one agent checking a change's comments and docs against its code). A build loop counted the last ten merges that changed code (`docs/working/research-2026-11-25-fact-check-policy-practice.md`, section 2). None ran more than the policy. Nine of the ten did not use the code-review skill at all: each pass was one reviewer briefed by hand, with no separate fact-check and no panel of critics (security, performance and so on). None of the ten ran the final confirming pass at three runs.
- **The policy on record:** one fact-check run on each pass, and three on the final confirming pass. That is decision 031 (`docs/decisions/031-review-loop-tier-and-factcheck-policy.md`) as changed by your answer of 2026-09-28, which is row 63 of `docs/decisions/log.md`.
- **What I checked myself:** three of the ten review records say so in their own words, for example "one fresh general-purpose reviewer, single pass (k=1), no sub-critic panel" (`docs/reviews/code-review-rubric-2026-11-20-answers-file-route.md`). The other seven rows are the loop's count, not mine.
- **What this means for merges you approved:** the three board units you merged on 2026-11-24 (the split, the HTML page, the answers file) were each reviewed this way. Their records are honest about it, but a "rubric clean" line has meant one reader's pass, not the skill's full review.
- **Where the loops' reasons point:** the few records that explain the lighter review cite a small diff, or constraint S2 in `docs/constraints.md` (add no new agent run per pass unless it is shown to pay). No written rule allows it.
- **Read:** section 2 of the research doc (the table of ten merges), then section 4 (what each remedy would cost).

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] Hold** | Nothing changes now. The finding goes into the review re-evaluation you deferred | None | Loops keep merging on one reviewer's read, below the policy on record |
| **[2] Restore the policy** | The build loop's instructions name the code-review skill for every pass, and each merge entry shows the runs per pass | One merge to approve, and more review tokens per loop (a full pass cost about 0.8 to 1.1 million tokens when last measured, in August, on an older model) | Tokens go on passes a later re-evaluation may cut |
| **[3] Make practice the rule** | The review workflow says a small unit may be reviewed by one reviewer per pass | One merge to approve | Small units never get a repeated fact-check or the critic panel |
| **[4] Measure now** | One run compares a full skill pass with one reviewer on the model in use, then you choose | That run's tokens, and one more answer from you | The run costs more than the choice was worth |

- **Blocks:** nothing.
- **Interim:** [1], the loop's own pick, since it costs nothing and rules out none of the others. From now on each merge entry I write says in one line how the unit was reviewed, taken from its review record.
- **If the answer differs:** nothing is redone. [2] and [3] each become one build brief; the research doc's last section gives the goal and paths for both.
- **Overlap with Q-376:** line B4 there asks whether a small unit should get a lighter review, with "park" as the default. Small units already get one. [3] here is a yes to B4; if you take Q-376's defaults, this entry still stands on its own.

### Q-376 · roadmap-ideas-owner-calls
**Needs:** you: judgment · **Opened:** 2026-11-25 · **Status:** OPEN

Twenty-eight roadmap Ideas need a word from you before a build loop may touch them. Take my default for each (drop 6, park 14, wait on 8), or name the lines to change?

**If you say no:** nothing is built, dropped or parked. All 28 stay in the roadmap's Ideas as they are, and the cycle does not ask again unless the problem behind one comes back.

- **Why it's yours:** each line is a choice about your own time, your files or your host machine, or a fact only you have.
- **Where this came from:** today a build loop checked all 80 roadmap Ideas against the code (`docs/working/research-2026-11-25-roadmap-ideas-audit.md`). Nineteen were already built or out of date and have left the list. Three that need nothing from you are being built now. These 28 are the ones a loop cannot start without you.
- **Read:** in that doc, the table under "An owner call, or a fact only the owner has, comes first" names the files each would change. `docs/roadmap.md`, section Ideas, has each Idea's full text under the title quoted below.

**A. Drop unless you object** (nothing has pointed at these since they were filed):

- A1. "A launcher flag to refresh the cached Claude Code layer": a flag to rebuild the sandbox image's Claude Code layer on demand. Claude Code's own auto-update already brings a recreated container up to date.
- A2. "One owner for 'the install dir' in cc-isolated": make the sandbox launcher and its install check agree on one directory in code. Every hint it prints already names the right directory.
- A3. "The rest of the build-loop audit": run today's merge rules over past build-loop merges. No past merge is known that today's gate would refuse.
- A4. "Build-loop future directions", the half not built: let a project's settings shorten the list of paths that always need your review. No repo has asked for it.
- A5. "The batch-routing reminder fires on a subagent's hand-back": the "this reads as multiple tasks" reminder also appears when a subagent reports back. The review override log (`docs/reviews/override-log.md`) records that as intended.
- A6. "An audit-dimension menu, extendable per project": a per-project menu of things a deep audit checks. No full deep audit has been asked for yet.

**B. A choice only you can make** (default: park, so nothing is built and the Idea is marked parked with this answer):

- B1. "Say whether generated output counts toward the unit size cap": do generated test reports and review-run data count toward the size limits you set for one unit of work (about 400 changed lines before review and about 800 during it; decision-log row 62 in `docs/decisions/log.md`)? Parked means the cycle keeps counting code only, as it does today. This line has a date: the board split merged at 928 lines on 2026-11-24, and a second code unit past 800 before 2026-12-08 reopens the size rule whatever you answer here.
- B2. "An approval carries to a new tip whose change against main is unchanged": when a branch you approved only merges main in, may your approval carry over without a second entry? It changes what your answer approves.
- B3. "One more read when a review loop's last round changed gate code": allow a fourth review round, past the cap of three, when the third changed the merge gate's own code?
- B4. "Size a brief against what its review costs": should a small unit get a lighter review? This overlaps the review re-evaluation you deferred on 2026-10-20.
- B5. "Union-merge the append-only review logs": add a `merge=union` line to `.gitattributes`, so two branches that both append to the same review log merge without one being sent back to its loop?
- B6. "The release entry misses self-merges outside gate code": file a release entry whenever the sandbox's config directory (`devcontainer-config/`) changes too, which means more terminal entries for you, or narrow the sentence in `docs/dev-cycle.md` that promises it?
- B7. "Give a decision's runtime-log trigger a readable route": decision 039 (pinning the sandbox's DNS answers, `docs/decisions/039-pin-resolver-to-phase-a.md`) can only be re-checked from a log file the cycle may not read. Let the cycle read that one file, or add one line to each release paste?
- B8. "Brainstorm confidence routing": you once said ideas at about 70% confidence should go to the questions doc. Since decision 040 (`docs/decisions/040-questions-doc-owner-only.md`) that doc holds only your decisions. Should those ideas go to the roadmap instead?
- B9. "Show bidi and zero-width characters in install review diffs" and "install.sh's archive honors replace refs": two hardening items for the installer. Are they in scope, or cases that need a deliberately hostile author, which constraint S1 in `docs/constraints.md` (security measures stay proportionate) sets aside?
- B10. "Reader-test high-stakes owner entries before filing": run simulated readers on an entry like this one before it reaches you, at the cost of an extra agent run and a delay each time?
- B11. "Fixtures for dev-cycle and the 9 other unfixtured skills" and "Finish skill-format-audit F1": both need new evaluation report runs, which spend your usage quota (about 180 runs for the second). Which skills, and now or at the next regeneration?
- B12. "Author adjudication of Contested-Soundness rubric rows": five review findings were marked contested, and four are now marked fixed. Does "fixed" count as you accepting the finding? If yes, the trigger on contested findings in decision 028 (`docs/decisions/028-escalation-second-channel.md`) cannot fire on them.

**C. A fact or a step only you have** (default: wait, so the Idea stays as it is):

- C1. "`guard-trusted-writes.py`'s `ask` can turn a Bash deny into a prompt": one check on your host. Does a hook that answers "ask" override a deny rule on today's Claude Code?
- C2. "The hook reads project settings from its working directory's git root": how does Claude Code itself pick the project directory? It is a lookup outside the sandbox.
- C3. "Record out-of-cycle session answers through `--answered`": do you mind one full health-check run after an answer you commit by hand? If not, this is dropped.
- C4. "The board treats a repo with no `docs/working/` as not tracked": has a second such repo appeared on your board?
- C5. "Hold the reader-testing skills until a second real session": has a second real reader-testing session happened in another repo?
- C6. "Repeat the self-answer measurement in another repo": which repo, if any?
- C7. "Usage log records host vs container": is a recurring read of the usage log on your host worth it? It is the only way to tell whether work is drifting back to the host, which is a trigger of decision 015 (the sandbox decision, `docs/decisions/015-cc-process-isolation-docker-devcontainer.md`).
- C8. "Retire the stale idea-source row in `docs/dev-cycle.md`": that file is yours, and the edit removes one table row.

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] Defaults** | The six A lines leave Ideas as dropped, the fourteen B Ideas are marked parked, the eight C Ideas wait | About 5 minutes to skim | A dropped Idea whose problem returns is filed again from its new signal |
| **[2] Defaults, with changes** | As [1], except the lines you name, for example `[2] A3 keep, B5 yes, C3 no, C4 no` | 10 to 15 minutes | A "yes" becomes a build brief, and one on the review path costs you a merge entry later |
| **[3] Leave them all** | Nothing is dropped or parked; all 28 stay in Ideas | None | The list stays long, and the cycle passes over these each time it looks for work |

- **Blocks:** nothing. No roadmap item waits on this.
- **Interim:** all 28 stay in Ideas, unbuilt. B1's date stands either way.
- **If the answer differs:** nothing is redone. A line you change is acted on in the next iteration.

### Q-374 · image-lag
**Needs:** you: terminal · **Opened:** 2026-11-24 · **Status:** OPEN

Install the release that carries both board features you approved: the HTML page (`board.sh html`, Q-372) and the answers file (`board.sh answer-file`, Q-375).

**If you say no:** sessions keep running the image built from main c7ad320b (the release you installed for Q-367). The board in the image stays text-only, with no `html` or `answer-file` command. Nothing else waits on it.

- **Why it's yours:** the release runs on your host machine, not in a sandbox session.
- **C (the image's commit):** c7ad320b6c4b5af2cf2ebafcad4199e4a1ce1399 · **M (main):** 84a670ba3cf7b4b3dba47730dacca727b8b60c4d
- **Merged without your review:**
  - fb75ff9e "Merge branch 'fix/restamp-test-strategy-reports' (build-loop self-merge)": one line changed in each of five report stamp files of the `test-strategy` skill's tests (the harness hash), so the health check stops printing 24 stale-report warnings on every run. No report was regenerated and no code changed; the image carries no `test/` file a session runs as a gate.
  - 61041892 "Merge branch 'docs/roadmap-ideas-audit' (build-loop self-merge)": one research doc under `docs/` (the audit of the roadmap's Ideas behind Q-376) and its brief's status line. The image carries none of `docs/`.
  - e80b11b7 "Merge branch 'docs/fact-check-policy-practice' (build-loop self-merge)": one research doc under `docs/` (the count of fact-check runs behind Q-377) and its brief's status line.
  - 41b33eba "Merge branch 'docs/guides-pasted-examples' (build-loop self-merge)": seven guides under `guides/`, which the image does carry and sessions in every repo read. In 17 example blocks the note that followed a command is now a `#` line above it or a sentence beside the block (33 notes; no command changed), and three sentences are added: `guides/cc-isolated-usage.md` on what to copy, `guides/validation-gates.md` on the three git variables the commit helper drops, and `guides/parallel-sessions.md` on the cycle picking up a brief written by hand. Reviewed in three passes by the loop's own reviewers (its record: `docs/reviews/code-review-rubric-2026-11-25-guides-pasted-examples.md`, no blocking finding). To see it: `git diff bdbefc62 41b33eba -- guides/`.
  - 42e61464 "Merge branch 'test/live-verify-gate-outside-repo' (build-loop self-merge)": ten new test cases in `test/hooks/live-verify-gate.bats` and no change to the hook. The image carries no `test/` file. What the cases found is Q-379.
- **What changes for you:**
  - 8d89a32b "Merge branch 'feat/board-html' (build-loop approved merge)": `board.sh html [OUT]` writes a static, read-only HTML page of the cross-project board (Waiting on you, Playable, Active, Parked), with no JavaScript and no external resources.
  - 33abb585 "Merge branch 'feat/board-answer-file' (build-loop approved merge)": `board.sh answer-file FILE [--dry-run]` answers questions across all projects from one saved board listing, through the existing `answer` checks.
  - Both put files under `scripts/lib/`, which the gate counts as its own code by path, so the image counts as behind even though no gate script uses them.
- **Routine merges:** 23 (cycle lands, records only).
- **Full list:** `git -c log.showSignature=false log --first-parent --format='%h %s' c7ad320b6c4b5af2cf2ebafcad4199e4a1ce1399..84a670ba3cf7b4b3dba47730dacca727b8b60c4d`
- **Paths changed outside `docs/`:** `guides/cc-isolated-usage.md`, `guides/cross-project-board.md`, `guides/devcontainer-setup.md`, `guides/harness-feedback.md`, `guides/parallel-sessions.md`, `guides/test-hermeticity.md`, `guides/validation-gates.md`, `scripts/board.sh`, `scripts/lib/board-answer-file.sh`, `scripts/lib/board-answer.sh`, `scripts/lib/board-collect.sh`, `scripts/lib/board-html.py`, `test/hooks/live-verify-gate.bats`, `test/scripts/board.bats`, `test/skills/test-strategy/output/tc-ts1-installment-split.py.stamp`, `test/skills/test-strategy/output/tc-ts2-webhook-client.go.stamp`, `test/skills/test-strategy/output/tc-ts3-nightly-export-schedule.py.stamp`, `test/skills/test-strategy/output/tc-ts4-token-cache.ts.stamp`, `test/skills/test-strategy/output/tc-ts5-order-sync.py.stamp` (and 30 under `docs/`, which the image does not carry).

Run on the host, from a checkout at main's tip, then start a new sandbox session:

```
sh -c 'n=0; if cd "/home/magfrump/claude-workflows"; then n=1; fi; if h="$(git rev-parse HEAD)" && test "$h" = "$(git rev-parse refs/heads/main)"; then n=$((n+1)); else echo "release refused: this checkout is not at the tip of main"; fi; for p in scripts/build-loop.sh scripts/d6.sh scripts/dev-cycle.sh scripts/questions.sh scripts/lib/ skills/dev-cycle/ devcontainer-config/install.sh; do if g="$(git rev-parse "HEAD:$p")" && test "$g" = "$(git rev-parse "84a670ba3cf7b4b3dba47730dacca727b8b60c4d:$p")"; then n=$((n+1)); else echo "release refused: $p changed after M: run the dev cycle for a new paste"; fi; done; case "$n" in 9) ./devcontainer-config/install.sh;; *) echo "release refused: $n of 9 checks passed"; false;; esac'
```

- **Blocks:** nothing.
- **Interim:** the image's gate (main c7ad320b) runs; it holds every gate script main has, since only the board's library files changed.
- **If the answer differs:** nothing is redone; the next release carries these merges too.

### Q-350 · threat-model-walkthrough-2026-q4
**Needs:** you: walkthrough · **Opened:** 2026-11-20 · **Status:** OPEN

Walk through the risks you accepted in the build-loop design (about 20 minutes) and say for each: keep, tighten or retire.

**If you say no:** every residual stays accepted as listed, and the next walkthrough comes back on or after 2027-02-20 (watch Q-351).

- **Why it's yours:** these are risks you accepted (mostly in Q-103, the build-loop policy entry, answered self-merge on 2026-10-17); only you can keep or retire them. You asked for this each quarter in Q-340 [1].
- **Read:** the table and checks in `docs/working/research-2026-11-20-threat-model-walkthrough-prep.md` §3-§5 (16 rows, R1 to R16; R13 to R16 are out of scope under constraint S1, a hostile author, and get one question together).
- **Time:** about 20 minutes; the checks are git and `rg` commands, one `scripts/questions.sh check`, and a look at GitHub's branch list and `/artifacts`; the host install check (C11) waits for the next release.
- **Three rows worth your look first** (the preparation found them; none is decided): R2's stated bound changed after you accepted it (the plan says the sandbox bounds a steered loop, but decision-log row 88 removed the sandbox on 2026-11-12, so the bound is the container plus `permissions.deny` and the approve hook); R6 is reachable today (`/workspace` holds main and other sessions switch its branch); R10 occurred once (Q-339's approving answer line was written by a cycle session from your in-session answer, and nothing in git records that you gave it).

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] keep all** | Every residual stays accepted as listed. | About 20 minutes. | A risk that has moved stays unaddressed until next quarter. |
| **[2] keep, with changes** | Answer per row, for example "R2 tighten, R8 retire". | About 20 minutes plus one line. | A tighten becomes a roadmap item the cycle builds. |

- **Blocks:** nothing.
- **Interim:** every residual stays accepted as it was; nothing changes until you answer.
- **If the answer differs:** each "tighten" becomes a roadmap item; each "retire" gets a decision-log row and leaves next quarter's table.

