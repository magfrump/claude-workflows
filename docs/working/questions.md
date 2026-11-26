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
| [Q-385](#q-385--merge-gate-2026-11-26-code-review-every-pass-e062a15bf749) | you: judgment | Merge the change that makes every build loop review with the code-review skill on every pass, as you chose ... | 2026-11-26 |
| [Q-386](#q-386--merge-gate-2026-11-26-board-review-fix-loop-2d8e0818adc4) | you: judgment | Merge the fixes from the cross-project board's full review-fix loop, the first of the five re-reviews you a... | 2026-11-26 |
| [Q-350](#q-350--threat-model-walkthrough-2026-q4) | you: walkthrough | Walk through the risks you accepted in the build-loop design (about 20 minutes) and say for each: keep, tig... | 2026-11-20 |
| [Q-374](#q-374--image-lag) | you: terminal | Install the release that carries the four changes you approved: the board's HTML page (`board.sh html`, Q-3... | 2026-11-24 |
<!-- index:end -->

## Open

### Q-386 · merge-gate-2026-11-26-board-review-fix-loop-2d8e0818adc4
**Needs:** you: judgment · **Opened:** 2026-11-26 · **Status:** OPEN

Merge the fixes from the cross-project board's full review-fix loop, the first of the five re-reviews you asked for in Q-384 (the archived entry that followed the review measurement)?

**If you say no:** the board stays as it is on main, with eight known defects in `answer-file` and `html`, and the release in Q-374 (the open entry asking you to install it) would put that version on your host.

- **Why it's yours:** four of the changed files are under `scripts/lib/`, which the merge gate treats as its own code by path, so they never merge without you.
- **What it fixes:** the three defects the measurement found, each with a test that failed first, and five more the reviews found. In plain terms:
  - an answer typed with no colon, or typed over the entry's name, was dropped with nothing printed;
  - under a damaged header line (one mistyped, or one that lost an `=`), answers went to the project above it;
  - a line break in a path a repo sets could print a forged entry line;
  - `board.sh html` replaced any file at its output path, so an answers file named by mistake became a page;
  - the new check for that hung on a named pipe, and refused a page written before the check existed.
- **One behaviour changes on purpose:** in an answers file, any line the board cannot read that does not start with `Q-` now ends the project above it, so the answers below it are not written until the next header, and the run says so on that line. Before, they went to the project above.
- **How it was reviewed:** three rounds, every pass a run of the code-review skill; the rubric's line reads `Fact-check runs: 3, 1, 1, 3, 1`. It found 112 findings: 8 blocking, all fixed; 45 that must be fixed or answered, of which 36 are fixed, 3 acknowledged with a condition that reopens them, 2 declined with a reason, and 4 are on commit messages, which cannot be edited. It stopped at the cap of three rounds, not on two clean passes: no pass was clean, and each pass found a defect in the fixes of the pass before it.
- **What no review pass has read:** the last fix commit (0a15ed00, about 110 changed lines). Its tests pass (70 of 70) and six deliberately broken copies of it each fail a test. I read its code changes. One thing I noticed, by reading and not by running: a line the board itself prints (a `feedback` or `weekly` line, say) that happens to hold `==` now also ends its project's answers, with a message. That is narrow and it is loud, so I would not hold the merge for it; it goes on the roadmap with the loop's own follow-ups.
- **My read: merge it.** Main has all eight defects today, and this tool writes your answers into your repos. The branch is the better state even with one commit unread. One more review pass over that commit is option [3] (about 0.9M tokens, by the loop's figure).
- **Cost:** 4.73M tokens over 30 agents, against the cycle's estimate of "about 2.2M, more here". At that rate the five loops together will pass the 10M to 14M you were told; the other four are smaller units.
- **The loop's question, which I have not made a separate entry:** when a re-review loop's last pass runs, does it read the reviewed code as it stands plus the fixes ([1], what this loop did), or the fixes only? I read your Q-384 words, "full review-fix-loops on the changes that skipped it", as [1], and the later loops' briefs say so. One line from you changes it.
- **Size:** 644 lines added and 116 removed outside `docs/`, in 7 files: about 320 in the board's four scripts and its page writer, 27 in the guide, the rest tests (`git diff --stat main...2d8e0818adc4 -- . ':!docs'`). No file is past the 400-line cap.
- **Paths that never self-merge:** `scripts/lib/board-answer-file.sh`, `scripts/lib/board-answer.sh`, `scripts/lib/board-collect.sh` and `scripts/lib/board-html.py` (gate code by path); `docs/failure-patterns.md` (the library of root-caused bugs, your record: five entries added, FP-197 to FP-201); `docs/reviews/override-log.md` (a shared record, 49 rows added).
- **What an attacker would want here:** text from a registered repo (a path, a file name, a git setting, a question's wording) to reach the listing as a line `answer-file` reads back as your answer, or to send an answer to another project. This branch closes the one such path the measurement found (a line break in a path), and every unreadable line now stops answers below it instead of letting them through.
- **Tests (the loop's report):** `test/scripts/board.bats` passes, 70 of 70 (62 before; 8 added and 10 changed, each change named in the research doc); the health check passes on the branch; the hermeticity lint and shellcheck are clean; `scripts/confine-tests.sh --probe` exits 3 here (no confinement primitive in the sandbox), so the suite ran unconfined, as the brief allows.
- **Read:** the guide's diff says what changed for you, `git diff main...2d8e0818adc4 -- guides/cross-project-board.md`; the review record `docs/reviews/code-review-rubric-2026-11-26-fix-board-review-fix-loop.md` and the research doc `docs/working/research-2026-11-26-board-review-fix-loop.md` (its last section lists what is routed), both on the branch (`git show 2d8e0818adc4:PATH`); the brief `docs/working/briefs/2026-11-26-board-review-fix-loop.md`.

TIP: 2d8e0818adc41090512caaeebdc6773f548e2de2

`--check`'s lines:

```
ok docs/working/briefs/2026-11-26-board-review-fix-loop.md 2d8e0818adc41090512caaeebdc6773f548e2de2 fc32d686ded98fadf11e44bca086901305b04294
path docs/working/briefs/2026-11-26-board-review-fix-loop.md M docs/failure-patterns.md
path docs/working/briefs/2026-11-26-board-review-fix-loop.md A docs/reviews/code-review-rubric-2026-11-26-fix-board-review-fix-loop.md
path docs/working/briefs/2026-11-26-board-review-fix-loop.md M docs/reviews/override-log.md
path docs/working/briefs/2026-11-26-board-review-fix-loop.md M docs/working/briefs/2026-11-26-board-review-fix-loop.md
path docs/working/briefs/2026-11-26-board-review-fix-loop.md A docs/working/research-2026-11-26-board-review-fix-loop.md
path docs/working/briefs/2026-11-26-board-review-fix-loop.md M guides/cross-project-board.md
path docs/working/briefs/2026-11-26-board-review-fix-loop.md M scripts/board.sh
path docs/working/briefs/2026-11-26-board-review-fix-loop.md M scripts/lib/board-answer-file.sh
path docs/working/briefs/2026-11-26-board-review-fix-loop.md M scripts/lib/board-answer.sh
path docs/working/briefs/2026-11-26-board-review-fix-loop.md M scripts/lib/board-collect.sh
path docs/working/briefs/2026-11-26-board-review-fix-loop.md M scripts/lib/board-html.py
path docs/working/briefs/2026-11-26-board-review-fix-loop.md M test/scripts/board.bats
rubric docs/working/briefs/2026-11-26-board-review-fix-loop.md: clean docs/reviews/code-review-rubric-2026-11-26-fix-board-review-fix-loop.md: 8 red and 45 amber rows, none open
```

The loop's handoff note, quoted as it wrote it (its words, not checked line by line here). In it, "red", "amber" and "green" are the review's three grades (blocking; fix or answer; advisory); a "FIFO" is a named pipe; "rubric row A40" is one finding in the review record named above; "constraint S7" is the line in `docs/constraints.md` that says a cost cut in review must not lose findings unless that is measured. Its options table is the question I answered above from your Q-384 words.

```
> The board's review-fix loop is done: three iterations, which is the cap. Brief: docs/working/briefs/2026-11-26-board-review-fix-loop.md.
>
> What is on this branch
> - The three known defects in `board.sh answer-file` are fixed, each with a test that failed first.
> - A typed answer with no colon is no longer skipped in silence. A bad header no longer leaves the project above it in force.
> - A line break in a path a repo sets no longer prints a forged entry line.
> - The reviews found five more defects in behaviour, all fixed:
> - `board.sh html` replaced any file at its output path, so an answers file named by mistake became a page.
> - A header that lost one `=` still sent the answer below it to the project above.
> - Slug-shaped typos (`done` typed over the slug) were dropped in silence.
> - The new page check hung on a FIFO, and it refused a page written before the check existed.
> - 112 findings in all. 8 red (must fix): all fixed.
> - 45 amber (fix, or answer on the record): 36 fixed, 3 acknowledged with a revisit trigger, 2 declined, 4 on commit messages.
> - 59 green (advisory): 23 fixed, 36 declined or deferred, each with a row in docs/reviews/override-log.md.
> - Every finding is in docs/reviews/code-review-rubric-2026-11-26-fix-board-review-fix-loop.md.
> - What was done and why: docs/working/research-2026-11-26-board-review-fix-loop.md. Its last section lists what is routed.
>
> How the loop ended, plainly
> - At the cap of three iterations, not on two clean passes. No pass was clean.
> - Each pass found rows, and each row was then fixed or routed, so no red or amber row is open.
> - The last fix commit (0a15ed00, about 110 changed lines) has been read by no review pass.
> - Its tests pass (70 of 70), and six deliberately broken copies of it each fail a test.
> - The lite drift check (a cheap one-model read of a fix commit's comments and docs) raised one claim to verify; it is true.
> - Each pass also found a defect in the fixes of the pass before it.
> - If you want the last commit read too, that is one more loop pass, about 0.9M tokens.
> - Cost: 4.73M agent tokens over 30 agents. My estimate before the first pass was 5.0M; the cycle's was "about 2.2M, more here".
>
> One question, with a tentative pick already acted on
> When a review-fix loop reviews code that is already on main, what does its final confirming pass read?
> That pass is the one with three fact-check runs and every critic. The code-review skill says "the whole branch".
> In these loops the branch holds only the fixes, and the code under review is on main. Four more such loops are to run.
> Picked: [1]. Tiebreaker: constraint S7 in docs/constraints.md (a cost cut in the review pipeline is recall-neutral or measured).
> Also: a wrong guess toward [2] would cost you a second brief and a second merge to read.
> What the pick bought here: that pass found three red rows, one of them in code no fix had touched.
>
> | Option | What it means | Cost to you | If it's wrong |
> |---|---|---|---|
> | **[1] The units and the fixes** (picked) | Re-read the reviewed code as it stands, with the fixes | About 1.8M tokens here, against 1.3M | Tokens on code the first pass called clean |
> | **[2] The fixes only** | Read the loop's own diff | Nothing more | A defect only a second look finds stays on main |
> | **[3] Every unit again, split** | As [1], and a large scope split into passes | About 3.2M tokens here | Tokens re-reading code two full passes have read |
>
> Under [1], a unit that already had a full pass is read only where it changed since.
> If the answer differs: nothing on this branch is redone. Loops 2 to 5 follow the answer.
>
> For the cycle to file (each is spelled out in the research doc's last section, "For the dev cycle")
> - A unit of its own: one shared reader for a project's main in the board (rubric row A40, acknowledged).
> - It has a TODO in scripts/lib/board-answer-file.sh: three copies of that read today, one silent when the read fails.
> - Four findings in files other loops own (scripts/lib/dev-cycle-read.sh and scripts/build-loop.sh).
> - This branch adds FP-197 to FP-201 to docs/failure-patterns.md (the library of root-caused bugs).
> - Another branch may have taken the same FP numbers before this one lands.
>
> Co-Authored-By: Claude Fable 5.2 <noreply@anthropic.com>
> Claude-Session: https://claude.ai/code/session_01LnnDaGQJancjzTVUJXw76t
```

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] merge** | The gate merges this tip into main; the next release carries the fixed board | About 5 minutes with the guide's diff, or none if you take my read | A defect in the unread commit reaches your host; it would show as an answer not written, with a message; one `git revert` undoes the merge |
| **[2] drop** | The brief closes and the branch stays unmerged as reference | None | The eight defects stay on main and ship with the release |
| **[3] changes needed** | The branch goes back to its loop with your note (for example "one more pass over the last commit"); its second dispatch of four | One line saying what to change | About 0.9M more tokens, then a new entry at its new tip |

- **Blocks:** nothing else waits on this; the release in Q-374 is better run after it.
- **Interim:** the branch stays unmerged and the board on main is unchanged.
- **If the answer differs:** nothing is redone.

### Q-385 · merge-gate-2026-11-26-code-review-every-pass-e062a15bf749
**Needs:** you: judgment · **Opened:** 2026-11-26 · **Status:** OPEN

Merge the change that makes every build loop review with the code-review skill on every pass, as you chose in Q-384 (the archived entry that followed the review measurement)?

**If you say no:** nothing changes on main. Loops are told to use the skill only by a line in each brief the cycle writes, as the three briefs dispatched today are; the loop's own instructions stay silent on it.

- **Why it's yours:** it changes `scripts/build-loop.sh` and two files under `scripts/lib/`, which the merge gate treats as its own code, and `workflows/pr-prep.md`, which this repo's settings never self-merge. This is the brief for your Q-384 answer [1], "restore the policy".
- **What it does:**
  - **The loop's instructions.** Every build loop's prompt gains one line: each review pass is a run of the code-review skill (`/code-review`), for a small unit too, never one hand-briefed reviewer in its place; `--loop-pass` on every pass but the last, which makes three fact-check runs (a fact-check run is one agent checking comments and docs against the code).
  - **The rubric says how it was reviewed.** A review rubric gains one line, `Fact-check runs: 1, 1, 3` (one number per pass). When the gate checks a branch it prints that line, or says it is missing, malformed or repeated. The count is the loop's own and the gate says so; it changes no merge verdict.
  - **pr-prep's first pass.** See the next point.
- **One thing to decide on, beyond "restore":** on main, `workflows/pr-prep.md` step 3a writes the first review pass as `/code-review` with no flag, which by the skill's rule makes three fact-check runs. This change writes it as `/code-review --loop-pass`: one run on the first pass, three only on the last. The brief asked for that, from decision-log row 63 (`docs/decisions/log.md`: "`--loop-pass` passes stay k=1. The final pass is the one run without `--loop-pass`"), and Q-384's option [1] did not spell out the first pass. If you want three runs on the first pass too, answer [3] and say so: it is one clause, and about 0.3M tokens more per loop.
- **How it was reviewed:** three passes, each a run of the code-review skill, with 1, 1 and 3 fact-check runs (the first use of the rule it adds). No pass was clean: 9 lesser findings, then one blocking finding (a wrong rule in the rubric format, fixed), then 6 wording findings on the confirming pass. Those six were fixed in a last commit (ce8a908b) that no pass has read. I read that commit's changes to the gate's files: comment lines only in `scripts/lib/rubric-check.sh`, and one clause of the prompt line. Three passes is the loop's cap. It spent about 2.6M tokens in review on about 300 changed lines.
- **My read: merge it.** The code that runs at merge time only adds an advisory line built from digits and commas, so a fault in it shows as an odd line in a merge entry, not as a wrong merge. Nothing takes effect until your next release, which is a second look. The first-pass point above is the part worth your minute.
- **Size:** 294 lines added and 13 removed outside `docs/`, in 13 files: about 110 in the scripts, the rubric format and pr-prep, the rest tests (`git diff --stat main...e062a15bf749 -- . ':!docs'`).
- **Paths that never self-merge:** `scripts/build-loop.sh`, `scripts/lib/rubric-check.sh` and `scripts/lib/landings.sh` (gate code; the last is one word in a comment); `workflows/pr-prep.md` (this repo's never line); `skills/code-review/references/rubric.md` (skill text); `docs/reviews/override-log.md` (a shared record, 15 rows added).
- **What an attacker would want here:** text a stranger wrote that reaches a review rubric (a quoted line from a reviewed file, say) to pass through the gate's new line into a merge entry as if the gate had checked it. The line's grammar takes only numbers and commas, and anything else prints as one of three fixed words, so no text from the rubric is carried through.
- **Tests (the loop's report):** the health check passed on the branch's last change (e2f46e31); the seven suites that exercise the change pass, 224 cases; the hermeticity lint is clean; `scripts/confine-tests.sh --probe` exits 3 here (no confinement primitive in the sandbox), so the suites ran unconfined, as the brief allows.
- **Follow-ups the loop names, none needed for this merge:** the dev-cycle skill has no wording yet for the gate's new line (until it does, a merge entry quotes the line as printed), and four smaller notes. The cycle files them on the roadmap when this merges.
- **Read:** the diff of the three files that matter, `git diff main...e062a15bf749 -- scripts/build-loop.sh workflows/pr-prep.md skills/code-review/references/rubric.md`; the review record `docs/reviews/code-review-rubric-2026-11-26-feat-code-review-every-pass.md` and the research doc `docs/working/research-2026-11-26-code-review-every-pass.md`, both on the branch (`git show e062a15bf749:PATH`); the brief `docs/working/briefs/2026-11-26-code-review-every-pass.md`.

TIP: e062a15bf749912dab5bfdc7be930b9e068e4b89

`--check`'s lines:

```
ok docs/working/briefs/2026-11-26-code-review-every-pass.md e062a15bf749912dab5bfdc7be930b9e068e4b89 7f2aa75e588de98f62fbe209970ea810f7761f53
path docs/working/briefs/2026-11-26-code-review-every-pass.md A docs/reviews/code-review-rubric-2026-11-26-feat-code-review-every-pass.md
path docs/working/briefs/2026-11-26-code-review-every-pass.md M docs/reviews/override-log.md
path docs/working/briefs/2026-11-26-code-review-every-pass.md M docs/working/briefs/2026-11-26-code-review-every-pass.md
path docs/working/briefs/2026-11-26-code-review-every-pass.md A docs/working/research-2026-11-26-code-review-every-pass.md
path docs/working/briefs/2026-11-26-code-review-every-pass.md M scripts/build-loop.sh
path docs/working/briefs/2026-11-26-code-review-every-pass.md M scripts/lib/landings.sh
path docs/working/briefs/2026-11-26-code-review-every-pass.md M scripts/lib/rubric-check.sh
path docs/working/briefs/2026-11-26-code-review-every-pass.md M skills/code-review/references/rubric.md
path docs/working/briefs/2026-11-26-code-review-every-pass.md M test/lib/build-loop-fixtures.bash
path docs/working/briefs/2026-11-26-code-review-every-pass.md M test/scripts/build-loop-check.bats
path docs/working/briefs/2026-11-26-code-review-every-pass.md M test/scripts/build-loop-dispatch.bats
path docs/working/briefs/2026-11-26-code-review-every-pass.md M test/scripts/build-loop-orchestrator.bats
path docs/working/briefs/2026-11-26-code-review-every-pass.md M test/scripts/dev-cycle-landings.bats
path docs/working/briefs/2026-11-26-code-review-every-pass.md M test/skills/code-review-factcheck-replication.bats
path docs/working/briefs/2026-11-26-code-review-every-pass.md M test/skills/code-review-format-contract.bats
path docs/working/briefs/2026-11-26-code-review-every-pass.md M test/skills/code-review/rubric-current-format.md
path docs/working/briefs/2026-11-26-code-review-every-pass.md M workflows/pr-prep.md
rubric docs/working/briefs/2026-11-26-code-review-every-pass.md: clean docs/reviews/code-review-rubric-2026-11-26-feat-code-review-every-pass.md: 1 red and 21 amber rows, none open
```

The loop's handoff note, quoted as it wrote it (its words, not checked line by line here). In it, "ambers" are findings that must be fixed or answered and a "red" is one that blocks a merge; the "kind-word guard" is a test that lists the words the gate's advisory lines may start with.

```
> No question for the owner: nothing here waits on an answer. Three things to know, then follow-ups for the cycle to file.
>
> 1. How it was reviewed. Three passes, each a run of the code-review skill (/code-review): two loop passes with one fact-check run each, then the confirming pass with three. The rubric's new line reads "Fact-check runs: 1, 1, 3".
> 2. No pass was clean. Pass 1 found 9 ambers, pass 2 one red (a wrong rule in the rubric format), and the confirming pass no red and six wording ambers.
>    Those six (a comment, two sentences of the rubric format, pr-prep step 3a, one clause of the loop prompt's new line, a test name, citations) are fixed with no change to what the code does.
>    No pass has read those last fixes. This was the loop's third iteration, which is the review-fix loop's cap (workflows/review-fix-loop.md).
> 3. Cost. The three passes spent about 2.6M subagent tokens (1.0M, 0.2M and 1.4M) on a unit of about 300 code lines.
>
> Follow-ups, all outside this brief's scope. Each has a row in docs/reviews/override-log.md under feat/code-review-every-pass.
> - skills/dev-cycle/SKILL.md has no wording for the gate's new "fact-check-runs" line, the advisory line that prints a rubric's count.
>   Three of its rules meet the line: "How it was reviewed" asks for a clause per line, the final message names every line but "clean", and the list of kinds for out-of-loop landings leaves it out.
>   Until that unit, a merge entry still quotes the line as the gate prints it. The same unit should extend the kind-word guard in test/scripts/build-loop-orchestrator.bats; its comment says how.
> - skills/code-review/SKILL.md does not name the "Fact-check runs:" line beside its rules for what a pass copies and removes at the top of a rubric. The rule is in skills/code-review/references/rubric.md alone.
> - scripts/lib/rubric-check.sh, in code this branch did not change: control bytes of an open row's Status cell reach the gate's "open" line, and a tab in a row's ID cell may shift the parser's fields (not traced).
> - test/lib/build-loop-fixtures.bash was edited here. That is the revisit trigger of an older deferred row (2026-10-06, feat/build-loop-u1d: bl_setup does not clear an inherited GIT_DIR). No reviewer raised it.
> - Known limit, left as the confirming pass read it: a near-miss of the line behind a list mark, or with markup after a blank before its colon, is not seen, and the gate prints "missing" for it.
>
> Gate: scripts/health-check.sh passed on e2f46e31, the branch's last change. scripts/confine-tests.sh --probe exits 3 in this sandbox, so tests ran through scripts/run-tests.sh with the hermeticity lint, as the brief allows.
>
> Co-Authored-By: Claude Fable 5.2 <noreply@anthropic.com>
> Claude-Session: https://claude.ai/code/session_01LnnDaGQJancjzTVUJXw76t
```

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] merge** | The gate merges this tip into main; loops read the new line from the next release on | About 5 minutes with the three-file diff, or none if you take my read | A loop's first pass makes one fact-check run where you wanted three; one `git revert` undoes the merge |
| **[2] drop** | The brief closes and the branch stays unmerged as reference | None | The policy you restored stays a line the cycle must remember to write in each brief |
| **[3] changes needed** | The branch goes back to its loop with your note (for example "three runs on the first pass"); its second dispatch of four | One line saying what to change | About 1 to 2 million more tokens, then a new entry at its new tip |

- **Blocks:** loop 2 of the five re-review loops (the cycle's readers and the answers route), which reads two of these files, and the roadmap follow-up for the dev-cycle skill's wording.
- **Interim:** the branch stays unmerged; every brief the cycle writes names the review in its acceptance criteria.
- **If the answer differs:** nothing is redone.

### Q-374 · image-lag
**Needs:** you: terminal · **Opened:** 2026-11-24 · **Status:** OPEN

Install the release that carries the four changes you approved: the board's HTML page (`board.sh html`, Q-372), its answers file (`board.sh answer-file`, Q-375), the fix that makes `answer` print the text to paste when it stops early (Q-378), and the dev-cycle skill fixes (Q-383).

**If you say no:** sessions keep running the image built from main c7ad320b (the release you installed for Q-367). The board in the image stays text-only, with no `html` or `answer-file` command, and the dev cycle keeps running the skill as it was. Nothing else waits on it.

- **Why it's yours:** the release runs on your host machine, not in a sandbox session.
- **C (the image's commit):** c7ad320b6c4b5af2cf2ebafcad4199e4a1ce1399 · **M (main):** f07263915e075d05f8f77d806c2ca45c1d065a20
- **Merged without your review:**
  - fb75ff9e "Merge branch 'fix/restamp-test-strategy-reports' (build-loop self-merge)": one line changed in each of five report stamp files of the `test-strategy` skill's tests (the harness hash), so the health check stops printing 24 stale-report warnings on every run. No report was regenerated and no code changed; the image carries no `test/` file a session runs as a gate.
  - 61041892 "Merge branch 'docs/roadmap-ideas-audit' (build-loop self-merge)": one research doc under `docs/` (the audit of the roadmap's Ideas behind Q-376) and its brief's status line. The image carries none of `docs/`.
  - e80b11b7 "Merge branch 'docs/fact-check-policy-practice' (build-loop self-merge)": one research doc under `docs/` (the count of fact-check runs behind Q-377) and its brief's status line.
  - 41b33eba "Merge branch 'docs/guides-pasted-examples' (build-loop self-merge)": seven guides under `guides/`, which the image does carry and sessions in every repo read. In 17 example blocks the note that followed a command is now a `#` line above it or a sentence beside the block (33 notes; no command changed), and three sentences are added: `guides/cc-isolated-usage.md` on what to copy, `guides/validation-gates.md` on the three git variables the commit helper drops, and `guides/parallel-sessions.md` on the cycle picking up a brief written by hand. Reviewed in three passes by the loop's own reviewers (its record: `docs/reviews/code-review-rubric-2026-11-25-guides-pasted-examples.md`, no blocking finding). To see it: `git diff bdbefc62 41b33eba -- guides/`.
  - 42e61464 "Merge branch 'test/live-verify-gate-outside-repo' (build-loop self-merge)": ten new test cases in `test/hooks/live-verify-gate.bats` and no change to the hook. The image carries no `test/` file. What the cases found is Q-379.
  - 11202839 "Merge branch 'test/hook-tests-that-cannot-fail' (build-loop self-merge)": five files under `test/hooks/` and no change to any hook. Three test defects are fixed (a variable set for the wrong side of a pipe; a skip on a missing repo file; cases that failed with a blank in the temp path), and a new helper keeps the caller's git settings out of three suites. The image carries no `test/` file.
  - 044545c3 "Merge branch 'test/guides-paste-check' (build-loop self-merge)": four guides under `guides/`, which the image carries, and a new test. In three guides a comment line that broke a pasted block is moved or reworded (`guides/bare-host-hook-wiring.md`, `guides/claude-config-security-checkup.md`, `guides/skill-trigger-guide.md`; no command changed), and `guides/README.md` gains one sentence naming the test. The test (`test/guides-paste-check.bats`, not in the image) pastes every guide's shell block into a restricted zsh. Its loop's third review pass was not clean, and the fixes for it were tested but not reviewed again. To see the guide changes: `git diff 04cfc389 044545c3 -- guides/`.
  - 9a4e67d8 "Merge branch 'docs/rerun-040-asks-research' (build-loop self-merge)": one research doc under `docs/` (the rerun on how many asks reach you; it found no change is needed) and its brief's status line.
  - f0726391 "Merge branch 'feat/live-verify-trailer-scan' (build-loop self-merge)": a new read-only script, `scripts/live-verify-trailer-scan.sh`, which the image carries, its test (not in the image) and one paragraph in `guides/devcontainer-setup.md`. The script lists commits on main that change a file the live-verify hook gates and carry no trailer; only the dev cycle runs it, as the check of watch Q-387 (the watch you asked for in Q-379, in `docs/working/watching.md`). No hook and no gate code changes. Reviewed in three code-review skill passes (1, 1 and 3 fact-check runs); the last found one blocking fault in how the script reads the hook's patterns, fixed, and a final commit of comment and doc fixes was read by no pass. To see it: `git diff d46a06c3 f0726391 -- scripts guides`.
- **What changes for you:**
  - 8d89a32b "Merge branch 'feat/board-html' (build-loop approved merge)": `board.sh html [OUT]` writes a static, read-only HTML page of the cross-project board (Waiting on you, Playable, Active, Parked), with no JavaScript and no external resources.
  - 33abb585 "Merge branch 'feat/board-answer-file' (build-loop approved merge)": `board.sh answer-file FILE [--dry-run]` answers questions across all projects from one saved board listing, through the existing `answer` checks.
  - dcb63ad5 "Merge branch 'fix/board-answer-paste-on-early-stop' (build-loop approved merge)": `board.sh answer` and `answer-file` now print `NOT WRITTEN to PROJECT: REASON` and the line to paste on every stop before your answer is written, also when one of their own commands fails. Two cases now exit 2, "refused before reading any repo": no temp directory, and a registry file that cannot be read.
  - 8a9f9a84 "Merge branch 'feat/dev-cycle-owner-facing-fixes' (build-loop approved merge)": the dev-cycle skill gains a "How it was reviewed" line in every merge entry, one list of what waits for a release (a line "At the next release:" in each open watch, shown above this entry's paste), small Ideas attached to the brief they ride with, and one sentence on writing a terminal entry by hand when a merge is refused for files in the main checkout. This is the gate's own instructions, so it is the one change here that alters how the cycle itself behaves after the install.
  - The three board changes put files under `scripts/lib/`, which the gate counts as its own code by path, so the image counted as behind even before the skill changed.
  - Known before you install: `board.sh answer-file` ships with three defects the review measurement found (`runs/review-arms/q377-2026-11-25/results.md`, section 3). A mistyped entry line with no blank and no colon in its last column is skipped with nothing printed; after a bad `==` header line, the answers below it go to the project above; and a line break in a registered repo's `core.worktree` setting can forge an entry line (someone would have to write that setting on purpose). The first two need a slip in the listing file you edit: an answer typed with no space before it, or a damaged header line. The fixes, and five more the review found, are on a branch that waits on your answer to Q-386 (its merge entry, above). If you answer Q-386 before running this paste, the next cycle iteration merges it and writes a new paste here, and the board reaches your host with them; this paste, run as it stands, installs the board without them.
  - 19650997 "Merge branch 'measure/q377-skill-pass-vs-one-reviewer' (self-merge, research and run records)": merged by hand by a session, with one fact-check run of its write-up and no review of yours. It adds 83 run-record files under `runs/review-arms/q377-2026-11-25/` and three docs; the image carries neither directory.
  - Eight commits made by hand in your sessions on 2026-11-25 and 2026-11-26 record your answers to Q-376 (the 28 roadmap Ideas), Q-377 (measure the review), Q-379 (the live-verify hook) and Q-384 (restore the review policy), and file the roadmap work each calls for. All are under `docs/`; nothing in the image changes.
- **Routine merges:** 48 (cycle lands, records only).
- **Full list:** `git -c log.showSignature=false log --first-parent --format='%h %s' c7ad320b6c4b5af2cf2ebafcad4199e4a1ce1399..f07263915e075d05f8f77d806c2ca45c1d065a20`
- **Paths changed outside `docs/`:** `guides/README.md`, `guides/bare-host-hook-wiring.md`, `guides/cc-isolated-usage.md`, `guides/claude-config-security-checkup.md`, `guides/cross-project-board.md`, `guides/devcontainer-setup.md`, `guides/harness-feedback.md`, `guides/parallel-sessions.md`, `guides/skill-trigger-guide.md`, `guides/test-hermeticity.md`, `guides/validation-gates.md`, `scripts/board.sh`, `scripts/lib/board-answer-file.sh`, `scripts/lib/board-answer.sh`, `scripts/lib/board-collect.sh`, `scripts/lib/board-html.py`, `scripts/live-verify-trailer-scan.sh`, `skills/dev-cycle/SKILL.md`, `test/guides-paste-check.bats`, `test/guides-paste-check.py`, `test/hooks/guard-trusted-writes.bats`, `test/hooks/hermetic-git.bash`, `test/hooks/hermetic-git.bats`, `test/hooks/live-verify-gate.bats`, `test/hooks/log-usage.bats`, `test/scripts/board.bats`, `test/scripts/build-loop-orchestrator.bats`, `test/scripts/live-verify-trailer-scan.bats`, `test/skills/test-strategy/output/tc-ts1-installment-split.py.stamp`, `test/skills/test-strategy/output/tc-ts2-webhook-client.go.stamp`, `test/skills/test-strategy/output/tc-ts3-nightly-export-schedule.py.stamp`, `test/skills/test-strategy/output/tc-ts4-token-cache.ts.stamp`, `test/skills/test-strategy/output/tc-ts5-order-sync.py.stamp` (and 83 run-record files under `runs/review-arms/q377-2026-11-25/` and 55 under `docs/`; the image carries neither directory).

Run on the host, from a checkout at main's tip, then start a new sandbox session:

```
sh -c 'n=0; if cd "/home/magfrump/claude-workflows"; then n=1; fi; if h="$(git rev-parse HEAD)" && test "$h" = "$(git rev-parse refs/heads/main)"; then n=$((n+1)); else echo "release refused: this checkout is not at the tip of main"; fi; for p in scripts/build-loop.sh scripts/d6.sh scripts/dev-cycle.sh scripts/questions.sh scripts/lib/ skills/dev-cycle/ devcontainer-config/install.sh; do if g="$(git rev-parse "HEAD:$p")" && test "$g" = "$(git rev-parse "f07263915e075d05f8f77d806c2ca45c1d065a20:$p")"; then n=$((n+1)); else echo "release refused: $p changed after M: run the dev cycle for a new paste"; fi; done; case "$n" in 9) ./devcontainer-config/install.sh;; *) echo "release refused: $n of 9 checks passed"; false;; esac'
```

- **Blocks:** nothing.
- **Interim:** the image's gate (main c7ad320b) runs; it holds every gate script main has; what it lacks is the board's library files and the dev-cycle skill's new text.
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

