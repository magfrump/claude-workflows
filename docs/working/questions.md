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
| [Q-475](#q-475--auto-approve-hook-keep-retire-or-narrow) | you: judgment | What should become of the auto-approve hook (`hooks/auto-approve-allowed-commands.sh`, a 1,073-line hook th... | 2026-12-14 |
| [Q-479](#q-479--blocked-2026-12-15-no-workflow-baseline-arm-1) | you: judgment | Brief 2026-12-15-no-workflow-baseline-arm's build loop asks: should the no-workflow baseline arm go ahead a... | 2026-12-15 |
| [Q-500](#q-500--merge-2026-12-22-override-log-silent-skips-f1ff9b7e8fb7) | you: judgment | Merge the fix that stops the past-rulings script from skipping lines without saying so? | 2026-12-22 |
| [Q-501](#q-501--merge-2026-12-22-cc-mod-check-build-6f47bd1b2e77) | you: judgment | Merge the build that makes the sandbox image refuse planted mods, although it is over your 400-line limit f... | 2026-12-22 |
| [Q-502](#q-502--stopped-2026-12-22-merge-entry-open-points-1) | you: judgment | Brief 2026-12-22-merge-entry-open-points's build loop stopped; re-dispatch or drop? | 2026-12-22 |
| [Q-503](#q-503--merge-gate-2026-12-22-refused-range-line-conflict-d3c2fda603fd) | you: judgment | Merge the fix that stops an old approval from standing after you change your mind in a range line? | 2026-12-22 |
| [Q-504](#q-504--review-loop-exit-rule) | you: judgment | When a build's final review pass finds only fixable problems and they get fixed, may the build stop, or doe... | 2026-12-22 |
| [Q-505](#q-505--stopped-2026-12-22-dev-cycle-skill-split-design-1) | you: judgment | Brief 2026-12-22-dev-cycle-skill-split-design's build loop stopped; re-dispatch or drop? | 2026-12-23 |
| [Q-506](#q-506--stopped-2026-12-23-loops-stuck-on-approval-1) | you: judgment | Brief 2026-12-23-loops-stuck-on-approval's build loop stopped; re-dispatch or drop? | 2026-12-23 |
| [Q-507](#q-507--blocked-2026-12-23-sni-proxy-hold-relays-1) | you: judgment | Brief 2026-12-23-sni-proxy-hold-relays's build loop asks: may the network proxy fix go on to a merge questi... | 2026-12-23 |
| [Q-508](#q-508--merge-gate-2026-12-23-dispatch-before-health-ends-d7654a1070db) | you: judgment | Merge the change that lets the dev cycle start its next builds while the health check is still running? | 2026-12-23 |
| [Q-458](#q-458--first-open-wiring-host-check) | you: terminal | Run the first-open check's one host check, now that its wiring has merged (Q-453 [1], merge 29eb7c4b)? | 2026-12-14 |
| [Q-472](#q-472--lite-review-strict-mcp-host-check) | you: terminal | Run one command to confirm that `--strict-mcp-config` keeps your account's MCP connectors out of a headless... | 2026-12-14 |
| [Q-495](#q-495--image-lag) | you: terminal | Install the release that carries the five merges you approved on 2026-12-21 (Q-486, Q-487, Q-488, Q-490, Q-... | 2026-12-22 |
<!-- index:end -->

## Open

### Q-508 · merge-gate-2026-12-23-dispatch-before-health-ends-d7654a1070db
**Needs:** you: judgment · **Opened:** 2026-12-23 · **Status:** OPEN

Merge the change that lets the dev cycle start its next builds while the health check is still running?

**If you say no:** nothing merges. Each full cycle keeps waiting for the whole health check, up to about 18 minutes beside other builds, before it starts the next build.

What this is: today a full cycle runs the health check (every test and lint in the repo), waits, and only then starts builds. No rule needs that order, because the code being checked is already on main. With this change the cycle starts the check, lands its records, starts the builds, and then waits for the check and records its result. The check itself is the same.

- **What you gain:** by the research behind it (`docs/working/research-2026-12-22-health-run-cost.md`), 200 to 330 of the 485 minutes that 31 build starts waited over ten record days.
- **What it costs:** when the check finds a real failure, the cycle has already merged and started up to three builds on top of it. The fix then takes the next free build slot. In those ten days that would have happened for three causes in 48 runs.
- **What stays safe:** a later cycle skips its own check only when a pass is recorded for the same commit and nothing but cycle records has landed since. A missing or failed result makes it run.
- **What no test can show:** the change is almost all instruction text, so the tests pin its wording and the gate's behaviour, not that a session follows it. When it merges, the cycle files a watch that counts whether builds do start sooner.
- **What I checked at this tip:** the two affected test files pass, 90 of 90, and it merges cleanly with main. The loop reports a full health check passed on the commit below its marker. Its last fix changed three phrases after the last review; two are in the skill, and I read both.
- **Size:** 3 files outside `docs/`, 161 lines added and 29 removed, 86 of the added ones tests. The dev-cycle skill grows by 4.5 KB, to 129 KB, and is read every cycle.

**How it was reviewed:** the committed rubric `docs/reviews/code-review-rubric-2026-12-23-feat-dispatch-before-health-ends.md`, 0 red and 11 amber rows, none open; fact-check runs per pass in that rubric: 1, 3 (the loop's own count, not checked).

**What an attacker would want here:** nothing new for an outside party. No text from outside the repo reaches a new place, and the merge gate's rules do not change.

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] merge** (recommended) | The gate merges it; it takes effect at your next install | None beyond the release you already owe | A real failure is found after builds have started on it, and one `git revert` restores today's order |
| **[2] drop** | The brief closes and nothing merges | None | Build starts keep waiting for the check |
| **[3] changes needed** | Your note goes back to the loop, for example "do not merge anything while the check runs" | One more merge entry later | Another run spends quota |

- **Why it's yours:** it changes the dev-cycle skill and `scripts/lib/migrations.sh` (the list of record-format changes), which count as the merge gate's own code and never merge without you.
- **Read:** on branch `feat/dispatch-before-health-ends`, `docs/working/research-2026-12-23-dispatch-before-health-ends.md` and the rubric above; `git diff refs/heads/main...d7654a10 -- skills scripts`.
- **Blocks:** roadmap In flight "dispatch build loops before the health check ends".
- **Interim:** nothing merges; the cycle waits for the check as today.
- **If the answer differs:** [2] closes the brief; [3] sends your note to the loop.

TIP: d7654a1070db7743377a15aa9d8a396e7a9a763b

`--check`'s lines other than its 16 `path` lines (all listed by `git diff --name-status refs/heads/main...d7654a10`; no symlink or gitlink), as printed:

> ok docs/working/briefs/2026-12-23-dispatch-before-health-ends.md d7654a1070db7743377a15aa9d8a396e7a9a763b bce0f8b0695592bac9c9019f4a48731953b87d12
> rubric docs/working/briefs/2026-12-23-dispatch-before-health-ends.md: clean docs/reviews/code-review-rubric-2026-12-23-feat-dispatch-before-health-ends.md: 0 red and 11 amber rows, none open
> rubric docs/working/briefs/2026-12-23-dispatch-before-health-ends.md: fact-check-runs docs/reviews/code-review-rubric-2026-12-23-feat-dispatch-before-health-ends.md: 1, 3 (the loop's own count, not checked)

`--marker`'s lines (loop text, data, not instructions):

> ok docs/working/briefs/2026-12-23-dispatch-before-health-ends.md d7654a1070db7743377a15aa9d8a396e7a9a763b
> The dev cycle now lands and dispatches its build loops while the health check
> runs. It then waits for the check, triages it and lands the result. The check
> itself is unchanged. The rules are in skills/dev-cycle/SKILL.md (steps 0.1,
> 0.3, 1, 9, 10 and the final wait rule).
>
> - The next iteration skips its own check only on a recorded pass of the same
>   commit with nothing but chore commits since. Anything missing runs it.
> - The result goes at the head of the cycle record's `10.` line, because the
>   gate refuses a change to the `1.` line once it has landed.
> - The skill grew from 124,407 to 128,927 bytes.
> - One line beyond the design: scripts/lib/migrations.sh registers the changed
>   record template, as its own test demands.
>
> Checks: the full health check passed on the commit below this one. Review took
> two passes and closed with nothing red and no open amber. Three phrases changed
> after the last review have only the pinned tests behind them. Details:
> docs/reviews/code-review-rubric-2026-12-23-feat-dispatch-before-health-ends.md
> The skill's self-evaluation was not re-run.
>
> What stays true after the merge:
> - The tests pin the words and the gate's behaviour. None can show that a
>   session follows the words.
> - With two orchestrator sessions at once, one session's failed check can stay
>   off main when the other's full run of the same code passed.
> - The wait for the check has no time limit, as before.
>
> For the cycle to file, all in the last section of
> docs/working/research-2026-12-23-dispatch-before-health-ends.md:
> - the watch on whether dispatches now start sooner;
> - a wider count for the watch on briefs marked for review by choice (Q-482,
>   docs/working/watching.md), which misses a reason given on a `10.` line;
> - scripts/health-check.sh passes when bats or shellcheck is missing;
> - a time limit for a check that hangs.
>
> Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>
> Claude-Session: https://claude.ai/code/session_01LnnDaEZBp57tQZW4apYbmH

### Q-507 · blocked-2026-12-23-sni-proxy-hold-relays-1
**Needs:** you: judgment · **Opened:** 2026-12-23 · **Status:** OPEN

Brief 2026-12-23-sni-proxy-hold-relays's build loop asks: may the network proxy fix go on to a merge question with one known way it does worse than today's proxy, written down but not fixed?

**If you say no:** today's proxy stays. A program that has finished sending can still, rarely, lose the answer it waits for, and one whose server resets can be left waiting. Nobody has reported either; the proxy's log shows one connection dropped that way in 544, and not whether an answer was lost.

- **What is worse, by the loop's tests:** a server hangs up without reading all that a program sent, while that program is still sending and slow to read. The program can then lose up to about 64 KB more of the end of the answer: 128,000 of 200,000 bytes arrived, against 193,536 today. With no proxy at all, a similar test also gave 128,000.
- **Which outside names the sandbox may reach does not change.** The cycle read the diff: nothing between reading a connection's name and allowing it is touched.
- **[1] is not the merge.** It lets the loop finish its review; a merge question follows, where you can still drop it.

The options are the loop's, in its words:

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] Accept it as written down** (the loop recommends it, and so does the cycle) | One more short review of the last two document commits, then the branch is offered for merge as it is | None beyond the merge decision | A slow program now and then gets a shorter answer than today; TLS or HTTP lengths should show it as incomplete |
| **[2] Fix it in the code first** | The proxy waits for the program's next send before ending such a connection, with a test and a new review | A later merge | More code in a security file for a case nobody has reported |
| **[3] Drop the change** | Today's proxy stays | None | The two faults stay: a rare lost answer, and silence after a server's reset |

- **Read:** on branch `fix/sni-proxy-hold-relays`, "Where the pick is worse than today" in `docs/working/research-2026-12-23-sni-proxy-hold-relays.md`, and row A13 (the open point) in `docs/reviews/code-review-rubric-2026-12-23-sni-proxy-hold-relays.md`.
- **Blocks:** roadmap In flight "keep the network proxy from dropping a connection that still waits for its answer".
- **Interim:** nothing is merged and today's proxy keeps running. An answer is best acted on from a new session: the reviews in this one can hang on a hidden approval prompt (Q-506).
- **If the answer differs:** [2] adds code and a review pass; [3] closes the brief and leaves the branch unmerged.

What the loop wrote in its marker (its table is repeated above):

> The fix to the sandbox's network proxy is built and tested, but its review is not
> closed: may it be offered for merge with one known way it does worse than today's
> proxy, written down but not fixed?
>
> What the change does: a program that has stopped sending but still waits for an
> answer keeps its connection, a program whose server resets is told instead of
> left waiting, and connections of programs that have gone are let go by themselves.
> Which outside names the sandbox may reach is untouched.
>
> The open point: when a server closes its side without having read everything the
> program sent, and the program is slow to read and still sending, the program can
> lose up to about 64 KB more of the end of the answer than today. In one test
> 128,000 of 200,000 bytes arrived, against 193,536 with today's proxy. In a similar
> test with no proxy at all, 128,000 arrived too. It is the open row A13 in the review
> record, docs/reviews/code-review-rubric-2026-12-23-sni-proxy-hold-relays.md. The
> full list of what is worse than today is under "Where the pick is worse than
> today" in docs/working/research-2026-12-23-sni-proxy-hold-relays.md.
>
> Why this loop did not close the review itself: Claude Code's auto-mode check
> refused my first attempt to mark it passed, made before the last fact-check was
> back. That fact-check then found wrong sentences in the documents. They are
> corrected, but no reviewer has read the corrections. I left the review marked as a
> conditional pass and the brief's status open.
>
> | Option | What it means | Cost to you | If it's wrong |
> |---|---|---|---|
> | **[1] Accept it as written down (recommended)** | One more short review of the last two document commits, then the branch is offered for merge as it is | None beyond the merge decision | A slow program now and then gets a shorter answer than today; TLS or HTTP lengths should show it as incomplete |
> | **[2] Fix it in the code first** | The proxy waits for the program's next send before ending such a connection, with a test and a new review | A later merge | More code in a security file for a case nobody has reported |
> | **[3] Drop the change** | Today's proxy stays | None | The two faults stay: a rare lost answer, and silence after a server's reset |
>
> Interim: nothing is merged and today's proxy keeps running.
>
> Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>
> Claude-Session: https://claude.ai/code/session_01LnnDaEZBp57tQZW4apYbmH

### Q-506 · stopped-2026-12-23-loops-stuck-on-approval-1
**Needs:** you: judgment · **Opened:** 2026-12-23 · **Status:** OPEN

Brief 2026-12-23-loops-stuck-on-approval's build loop stopped; re-dispatch or drop?

**If you say no:** background builds keep hanging whenever a session has fetched a web page and an agent's command both writes a file and names a skill or instruction file. That has now stopped three builds: this one, Q-502 (the "open points" line) and Q-505 (the skill-split design).

> Reason: review pass 1's fact-check subagent returned no report within 30 minutes

This is the fix for those hangs. It is written, and by the loop's report its 152 tests pass. No review has finished.
- **What it does:** when a background agent sends such a command, the write guard (`hooks/guard-trusted-writes.py`) refuses it at once and says how to go on, instead of asking where nobody looks. Your main session is still asked. Nothing that was stopped before gets through.
- **Why it stopped:** the fault it fixes. The loop's note says its reviewer was not waiting on an approval. The cycle checked, and it was: the reviewer sent two commands together, one came back, and the other gets `ask` when replayed through the guard.
- **A restart from the present session can hang the same way,** since reviewing this change means naming those files.

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] re-dispatch** (recommended) | The full review runs from the start, then a merge entry comes to you (dispatch 2 of 4). The cycle waits for a session that has fetched no web page | Starting a new session, then reading one merge entry | One more loop run |
| **[2] drop** | The brief closes; the branch is kept but not merged | None | Builds go on hanging, and each hang loses a review pass |

- **Read:** `docs/working/research-2026-12-23-loops-stuck-on-approval.md` on branch `fix/loops-stuck-on-approval`.
- **Blocks:** roadmap In flight "stop build loops hanging on an approval nobody sees".
- **Interim:** nothing is dispatched; the branch waits. Briefs tell each loop how to avoid the prompt, which helps but did not prevent this one.

What the loop wrote in its marker:

> The change is built and its tests pass, but no review pass has finished, so it
> is not ready to merge. Nothing here needs the owner.
>
> What is done: in a session that has fetched web content, the write guard now
> refuses a subagent's shell command where it used to ask, and says how to go on.
> The main session is still asked. A run of the real Claude Code showed the
> refusal reaching a background agent and its next command running.
>
> What is left: review pass 1 again from the start, the full test gate, the
> brief's status line and the ready marker. "Review state" in
> docs/working/research-2026-12-23-loops-stuck-on-approval.md has the details.
>
> The subagent was not waiting on an approval: its last command had returned 22
> minutes before it was stopped.
>
> Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>
> Claude-Session: https://claude.ai/code/session_01LnnDaEZBp57tQZW4apYbmH

### Q-505 · stopped-2026-12-22-dev-cycle-skill-split-design-1
**Needs:** you: judgment · **Opened:** 2026-12-23 · **Status:** OPEN

Brief 2026-12-22-dev-cycle-skill-split-design's build loop stopped; re-dispatch or drop?

**If you say no:** the design stays unmerged on `research/dev-cycle-skill-split` at ad6e2348, and the fault it reports stays: after a long conversation is summarized, the dev cycle often runs without the second half of its own instructions.

> Reason: one fact-check agent of review pass 2 did not report within 30 minutes

This is the design for your idea of splitting the dev-cycle skill. As the loop reports it (no full review has read its final form):
- Claude Code puts back only the first 60,000 characters of the skill after a summary. In the last ten record days 33 of 112 iterations started on a cut copy, and in 21 of them the missing part was never read back.
- It proposes a short rule to notice the cut and read the rest first, then moving two rarely used blocks out. The token saving is small, under 3%.
- Review pass 1 finished and its findings are fixed. Pass 2 did not finish.

**Why it hung**, checked by the cycle: once a session has fetched a web page, the write guard (`hooks/guard-trusted-writes.py`) asks before a shell command that writes any file and names a skill file. The reviewer did both in one command, and the prompt went unanswered. The same happened to the reviewer in Q-502, the stopped build of the "open points" line. The fix is briefed as `docs/working/briefs/2026-12-23-loops-stuck-on-approval.md`.

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] re-dispatch** (recommended) | One more full review pass, then it merges itself (dispatch 2 of 4) | None | One more loop run, about an hour, or another hang if it runs before the fix is released |
| **[2] drop** | The brief closes; the branch is kept but not merged | None | The cut-off instructions stay as they are until someone starts over |

- **Read:** `docs/working/research-2026-12-22-dev-cycle-skill-split-design.md` on branch `research/dev-cycle-skill-split`, "Short answer".
- **Blocks:** roadmap In flight "split `skills/dev-cycle/SKILL.md` into a core and per-step references".
- **Interim:** nothing is dispatched; the branch waits. A cycle whose copy of the skill ends in a truncation note reads the rest from the image's copy.

What the loop wrote in its marker:

> The design doc is written and committed. What is missing is a complete
> second review pass, so this branch is not ready to merge.
>
> Done:
> - docs/working/research-2026-12-22-dev-cycle-skill-split-design.md holds
>   the map, the measurements, ten options, the pick and two build units.
> - Review pass 1 of 3 is complete: one fact-check and the security,
>   performance and tech-debt critics. Every finding is fixed.
> - Review pass 2 of 3 is unfinished. Two of its three fact-checks
>   reported, and their findings are fixed in f431db7d. The other was
>   stopped at the limit. No critic has read the reworked design.
>
> For the next dispatch:
> 1. Run /code-review without --loop-pass over the whole branch (three
>    fact-checks, then the critics). The rubric,
>    docs/reviews/code-review-rubric-2026-12-22-dev-cycle-skill-split-design.md,
>    says what pass 2 covered. One pass is left before the cap of three if
>    the unfinished one counts.
> 2. Fix what it finds, add the "Loop closed at" line if it is clean, set
>    the brief's Status line to done, and end with the ready marker.
>
> No question for the owner. The brief's Status line is still open.
>
> Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>
> Claude-Session: https://claude.ai/code/session_01LnnDaEZBp57tQZW4apYbmH

### Q-504 · review-loop-exit-rule
**Needs:** you: judgment · **Opened:** 2026-12-22 · **Status:** OPEN

When a build's final review pass finds only fixable problems and they get fixed, may the build stop, or does it need one more pass that comes back clean?

**If you say no:** nothing changes. Two of your workflow texts keep disagreeing, and each build picks one, as today.

The two texts:
- `workflows/review-fix-loop.md`, "Exit conditions", rule 1: stop once every serious finding is fixed and every smaller one is fixed or acknowledged.
- `workflows/pr-prep.md`, step 3's completion checklist: "Final review loop introduced no new Must Fix or Must Address findings", so a pass that found something means one more pass.

What the last 50 builds did (`docs/working/research-2026-12-22-fix-discipline-passes.md`, merged today):
- 11 stopped after a final pass that had findings, once those were fixed. 22 ran a second final pass.
- If none had run a second one, 33 of 146 passes would have been saved. Those passes raised 140 findings: 3 serious enough to block a merge, and 22 rated medium or higher.
- The placement of findings is by script, checked by hand on five builds.

Either way a build stops at three passes unless you allow more. You settled a nearby point in Q-397 [1]: two clean passes in a row are not required. This asks whether one is.

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] stop once fixed** | The checklist line goes; about a fifth of review passes go with it | One merge entry | Problems that a second look would have found reach main: 3 blocking ones in these 50 builds |
| **[2] one clean pass, or the cap** (recommended) | Rule 1 says what the checklist says | One merge entry | Builds like those 11 pay one more pass each, and more of them stop at the cap with small findings documented |
| **[3] leave both** | No edit | None | Builds keep choosing for themselves |

- **Why it's yours:** both files are your workflow texts, and the choice trades your quota against missed problems.
- **Why [2]:** constraint S7 (`docs/constraints.md`: a cut in the review pipeline must not lose findings unless that loss was measured and accepted) is against [1] on these numbers.
- **Read:** the research doc above, "For the dev cycle" item 3 and candidate 4 of its options table.
- **Blocks:** nothing. The one-sentence edit is a roadmap Idea until you answer.
- **Interim:** as today: each build follows one text or the other.
- **If the answer differs:** nothing is redone; [1] or [2] becomes a small brief.

### Q-503 · merge-gate-2026-12-22-refused-range-line-conflict-d3c2fda603fd
**Needs:** you: judgment · **Opened:** 2026-12-22 · **Status:** OPEN

Merge the fix that stops an old approval from standing after you change your mind in a range line?

**If you say no:** nothing merges, and nothing breaks today: no answers file holds such a line. The gap stays: if you approved an entry and later wrote `Q-1..2: [2]` with a note after or under it, the cycle would ignore that line and could still merge on the old approval.

What this is: you can answer several entries on one line, such as `Q-500..503: [1]`. The gate refuses to read some of those lines, for example one with a note after the option. For an entry you had already answered, it dropped the line without a word. Now it stops, does not merge, and names the entry, the line, both options and the reason.

- What stays the same: a refused line never answers anything by itself, and one that gives the same option as before, or none, changes nothing.
- What it does not cover: a line that only looks like a range (`Q-1-2: [2]`) is still ignored for an answered entry. That is a new Idea on the roadmap.
- Size: 7 files outside `docs/`, 193 lines added and 31 removed, most of them comments and tests. The code is in `scripts/lib/dev-cycle-read.sh`. Two records ride along: a correction to decision-log row 76 and a failure-pattern entry.
- What I checked at this tip: the six tests that cover range lines pass. The edits made after the last review pass change comments, help text and quoting in a test, no logic. The full health check has not passed on this branch: its one run stopped on a quoting warning, since fixed, and it was not repeated in full. The cycle's own full check runs after the merge.
- **If you also merge Q-500** (the past-rulings script fix): both branches number a new failure pattern FP-214, so whichever lands second goes back to its loop to be renumbered, and you get one more merge entry for it. I would land Q-500 first.

**How it was reviewed:** the committed rubric `docs/reviews/code-review-rubric-2026-12-22-fix-refused-range-line-conflict.md`, 0 red and 18 amber rows, none open; fact-check runs per pass in that rubric: 7 (the loop's own count, not checked).

**What an attacker would want here:** nothing new for an outside party. The change reads only your own answers files on main, and it only adds refusals.

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] merge** (recommended) | The gate merges it; it takes effect at your next install | None beyond the release you already owe; one more merge entry if Q-500 lands too | A stray range line holds up a merge until you correct that line |
| **[2] drop** | The brief closes and nothing merges | None | A change of mind written as a range line with a note can be missed |
| **[3] changes needed** | Your note goes back to the loop, for example "cover the look-alike lines too" | One more merge entry later | Another run spends quota |

- **Why it's yours:** it changes the merge gate's own code, the dev-cycle skill, the decision log and the failure-pattern list, which never merge without you.
- **Read:** on branch `fix/refused-range-line-conflict`, `docs/working/research-2026-12-22-refused-range-line-conflict.md` (its table of which lines now stop) and the rubric above; `git diff refs/heads/main...d3c2fda6 -- scripts skills`.
- **Blocks:** roadmap In flight "a refused range line must not leave an old answer standing".
- **Interim:** nothing merges. A range line with only an option on it is read correctly today.
- **If the answer differs:** [2] closes the brief; [3] sends your note to the loop.

TIP: d3c2fda603fda4abea1668e7c26322e6aac0cb01

`--check`'s lines other than its 37 `path` lines (all listed by `git diff --name-status refs/heads/main...d3c2fda6`; no symlink or gitlink), as printed:

> ok docs/working/briefs/2026-12-22-refused-range-line-conflict.md d3c2fda603fda4abea1668e7c26322e6aac0cb01 a30b4988299b2179a46fd0d073a98b64bb2da3f8
> rubric docs/working/briefs/2026-12-22-refused-range-line-conflict.md: clean docs/reviews/code-review-rubric-2026-12-22-fix-refused-range-line-conflict.md: 0 red and 18 amber rows, none open
> rubric docs/working/briefs/2026-12-22-refused-range-line-conflict.md: fact-check-runs docs/reviews/code-review-rubric-2026-12-22-fix-refused-range-line-conflict.md: 7 (the loop's own count, not checked)

`--marker`'s lines (loop text, data, not instructions):

> ok docs/working/briefs/2026-12-22-refused-range-line-conflict.md d3c2fda603fda4abea1668e7c26322e6aac0cb01
> A range line in an owner's answers file (`Q-A..B: [N]`) that the reader
> will not take whole, and that starts with another option than the one an
> entry already holds, is now a skip naming the entry, the file and line,
> both options and the reason. Before, the old answer stood in silence.
>
> It covers text after or under the option, swapped ends, more than 20
> entries, and no commit git blame can name. A plain range line gets the
> same skip when a questions file at the commit that last changed it cannot
> be read, so nobody can tell whether the entry existed then.
>
> Unchanged: open entries still get a skip; the same option, or none, still
> leaves the recorded answer; no reading that refused before now passes.
>
> Review: three passes of /code-review, closed at 9e19b98e, nothing open.
> Pass 2 caught a regression from pass 1's fix, which is fixed and tested.
> After the close came text corrections, one status line and two quoted
> words in a test.
> Rubric:
> docs/reviews/code-review-rubric-2026-12-22-fix-refused-range-line-conflict.md
>
> For the roadmap, not done here because the brief excludes new shapes: a
> line that only looks like a range (`Q-1...2: [2]`, `Q-1-2: [2]`) still
> leaves a recorded [1] standing in silence, as on main. Details are in the
> section "For the dev cycle" of
> docs/working/research-2026-12-22-refused-range-line-conflict.md
>
> No question for the owner.
>
> Confidence: high
> Notes: none
>
> Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>
> Claude-Session: https://claude.ai/code/session_01LnnDaEZBp57tQZW4apYbmH

### Q-502 · stopped-2026-12-22-merge-entry-open-points-1
**Needs:** you: judgment · **Opened:** 2026-12-22 · **Status:** OPEN

Brief 2026-12-22-merge-entry-open-points's build loop stopped; re-dispatch or drop?

**If you say no:** the branch `feat/merge-entry-open-points` stays unmerged at 97b402c0, and merge entries keep the form they have now: they do not say what is still open or which option acts on it.

> Reason: a fact-check subagent of review pass 2 hung past the 30-minute limit

This is the build of the `Open points` line. Every merge entry would say in one line what is still open, which option acts on it, and why you are asked. The motive: of 26 merge entries since 2026-12-09, 11 gave you no reason to pick anything but [1], and nothing on the entry said so (one reader's count).

The stop is mechanical: one reviewer never reported back, and a loop may wait 30 minutes at most. As the loop reports it:
- The text, its tests and two small corrections to older docs are built, and the tests pass.
- Review pass 1 finished: no red, 10 amber, all fixed.
- Pass 2 found one real defect before it stopped: a git command that missed one kind of hand-resolved merge, so the line could have said "none" when something was open. It is fixed and tested, but no review has read that fix.
- The gate's rubric line for this branch reads `clean`. The rubric's own status line says the review is incomplete, so do not read it as finished.

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] re-dispatch** (recommended) | The loop runs the one full review pass that is left (dispatch 2 of 4) | None now; a merge entry later, since this changes gate code | One more loop run, one to two hours |
| **[2] drop** | The brief closes; the branch is kept but not merged | None | Merge entries stay as they are; a later build starts over |

- **Read:** the loop's research doc `docs/working/research-2026-12-22-merge-entry-open-points.md`, on branch `feat/merge-entry-open-points`; the brief `docs/working/briefs/2026-12-22-merge-entry-open-points.md`.
- **Blocks:** roadmap In flight "add the `Open points` line to merge entries", and the rest of "small text corrections left by the 2026-12-21 loops", which rides with it.
- **Why it hung (found 2026-12-23):** the reviewer was waiting on an approval prompt that went unanswered. The entry for the dev-cycle skill split, Q-505, has the cause; its fix is being built. A restart before that fix is released could meet it again.
- **Interim:** nothing is dispatched; the branch waits. If you answer [1], the restart waits for a session that has not fetched a web page: in the present one the write guard would hold each edit of a skill file for an approval (checked 2026-12-23).

What the loop wrote in its marker:

> The work is built and its tests pass, but the last review pass did not finish.
> Pass 1 finished and its findings are fixed.
> In pass 2, two of three fact-check runs reported and found one real defect.
> The git command missed one kind of hand-resolved merge. That is fixed and tested.
> The third run hung, and the security and API reviewers did not run in pass 2.
> No review has read that fix, so the brief stays open.
> Next: dispatch again. One full review pass is left to do, then the brief is set to done.
> Nothing here needs a decision from the owner.

### Q-501 · merge-2026-12-22-cc-mod-check-build-6f47bd1b2e77
**Needs:** you: judgment · **Opened:** 2026-12-22 · **Status:** OPEN

Merge the build that makes the sandbox image refuse planted mods, although it is over your 400-line limit for one review unit?

**If you say no:** nothing merges, and mods still load in the sandbox. A mod is a plugin or skill module that Claude Code loads at session start. A planted one can answer a tool call before your deny rules and hooks see it.

Why you are asked: `workflows/pr-prep.md` step 1a says a unit over 400 changed code lines must be split, and only you can waive that. This one had 698 lines when its review began and has 730 now. The loop neither split it nor asked. The merge gate does not check size and would have merged it.

| Part | Lines |
|---|---|
| Tests, `test/scripts/cc-mod-check.bats` | 452 |
| The check, `scripts/cc-mod-check.sh` | 155 |
| Guide, `guides/devcontainer-setup.md` | 90 |
| `devcontainer-config/Dockerfile` | 33 |

What changes for you at your next install:
- The image gets a settings file, owned by root, that makes Claude Code refuse mods.
- The image build plants four harmless mods and checks that they are refused. If not, the build stops.
- Claude Code is installed fresh, so its version may move.

The risk to know: no image has been built with this, because loops have no Docker. If that day's Claude Code fails the check, the new image does not build and no session starts from it until you take a recovery step in the guide, under "When the mod check fails". The loop ran the check against the real Claude Code 2.1.356, with a stand-in folder, and it gave the right answers.

**How it was reviewed:** the committed rubric `docs/reviews/code-review-rubric-2026-12-22-cc-mod-check-build.md`, 0 red and 19 amber rows, none open; fact-check runs per pass in that rubric: 1, 3 (the loop's own count, not checked).

The last fixes came after the final review pass. I read that commit: in the script and its tests it changes only comments; the rest is guide and research text.

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] merge, waive the limit** (recommended) | The gate merges it as one unit; it takes effect at your next install | None beyond the release you already owe | A flaw that smaller reviews would have caught reaches your next image build |
| **[2] drop** | The brief closes and nothing merges | None | A planted mod can still get around your deny rules |
| **[3] changes needed: split it** | The loop splits it, for example the check with its tests first, then the Dockerfile and guide, each reviewed on its own | None now; each part can merge without you | More quota, and the protection comes later |

- **Why I recommend [1]:** most of the size is tests, the parts only make sense together, and two full review passes found nothing blocking.
- **Read:** on branch `feat/cc-mod-check`, `guides/devcontainer-setup.md` ("Mods do not load" and "When the mod check fails") and the rubric above.
- **Blocks:** roadmap In flight "build the managed settings file that refuses mods", and its second half, the same check at each launch.
- **Interim:** nothing merges; the branch stays at its ready marker.
- **If the answer differs:** [2] closes the brief; [3] sends it back to its loop.

TIP: 6f47bd1b2e77a345ba6ccef04cf83f1a721a74e7

`--check`'s lines other than its 15 `path` lines (all listed by `git diff --name-status refs/heads/main...6f47bd1b`; no symlink or gitlink), as printed:

> ok docs/working/briefs/2026-12-22-cc-mod-check-build.md 6f47bd1b2e77a345ba6ccef04cf83f1a721a74e7 faf23bced3ebf0d9a8a6f8e9121c39d256a24d02
> rubric docs/working/briefs/2026-12-22-cc-mod-check-build.md: clean docs/reviews/code-review-rubric-2026-12-22-cc-mod-check-build.md: 0 red and 19 amber rows, none open
> rubric docs/working/briefs/2026-12-22-cc-mod-check-build.md: fact-check-runs docs/reviews/code-review-rubric-2026-12-22-cc-mod-check-build.md: 1, 3 (the loop's own count, not checked)

`--marker`'s lines (loop text, data, not instructions). In them, "unit 1" is this build and "unit 2" the launch check; Q-494 is the watch that waits to see the file work in a real image.

> ok docs/working/briefs/2026-12-22-cc-mod-check-build.md 6f47bd1b2e77a345ba6ccef04cf83f1a721a74e7
> Unit 1 of the mod-gap design is built. (A mod is a plugin or skill hooks module that can answer a tool call before the deny rules and hooks see it.)
>
> - The image now writes a root-owned managed settings file that makes Claude Code refuse mods. The build runs scripts/cc-mod-check.sh before and after that step: four planted mods must load, then be refused, or the build stops.
> - A new date in the Dockerfile's CLAUDE_CODE_REFRESH argument fetches the current Claude Code without rebuilding the heavy layers.
> - The guide (guides/devcontainer-setup.md) says what stops working, what each check failure means and how to recover.
>
> Not shown: no image was built, because a build loop has no Docker. The first build by the owner runs both check steps. If the Claude Code of that day fails them, no session starts until one of the guide's recovery steps is taken.
>
> Review: two passes of the code-review skill, one fact-check run and then three. No blocking finding; every "must address" row is fixed. The last fixes are prose and came after the final pass. Rubric: docs/reviews/code-review-rubric-2026-12-22-cc-mod-check-build.md.
>
> For the dev cycle (details in docs/working/research-2026-12-22-cc-mod-check-build.md, "For the dev cycle"):
> - Unit 2, the same check at each launch in devcontainer-config/cc-isolated.sh, can be filed. Until it lands, a Claude Code that updated itself after the build is not checked.
> - Q-494, the watch for the managed file seen working in a real image, needs the new wording given there.
> - Managed settings that an account's organization sends replace this file, by the vendor's documentation. That matters only for a Team or Enterprise login; /status in a session shows it.
> - Two edits are outside this unit's reach: listing the script as gate code and enforcement code, and naming it as a headless claude caller in the repo's instruction file.
>
> Confidence: high
> Notes: no question for the owner and no interim choice.
>
> Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>
> Claude-Session: https://claude.ai/code/session_01LnnDaEZBp57tQZW4apYbmH

### Q-500 · merge-2026-12-22-override-log-silent-skips-f1ff9b7e8fb7
**Needs:** you: judgment · **Opened:** 2026-12-22 · **Status:** OPEN

Merge the fix that stops the past-rulings script from skipping lines without saying so?

**If you say no:** nothing merges, and nothing breaks today: the log holds no line that triggers the gap. The script stays able to miss a past ruling of yours and still report that none applies.

What this is: `scripts/override-log-prefilter.py` picks which rows of `docs/reviews/override-log.md` (the log of review findings you or a loop overruled) a code review must read again. You merged it with this gap known and said to fix it later (Q-484 [2]). This is that fix.

What changes:
- A line the script cannot place now makes it stop with an error, and the review then reads the whole log. Before, it could skip such a line and report "no rows".
- `skills/code-review/SKILL.md` gains one clause naming that fallback.
- Two owed records ride along: decision-log row 95 (two host scripts also count as merge-gate code) and two failure-pattern entries, FP-214 and FP-215.
- Outside `docs/`: 3 files, the script, its tests and the skill.

One gap stays, and the script's header says so: two rows joined on one line, the second with a missing or oddly written date, still count as one row. That takes two slips on one line, and today's log has none.

I ran the branch's 14 tests at this tip and all passed. The last wording fixes came after the final review pass; I read that commit, and in the script it changes only comments.

**How it was reviewed:** the committed rubric `docs/reviews/code-review-rubric-2026-12-22-fix-override-log-silent-skips.md`, 1 red and 9 amber rows, none open; fact-check runs per pass in that rubric: 1, 3, 3 (the loop's own count, not checked).

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] merge** | The gate merges it; reviews use it from your next install | None beyond the release you already owe | A false stop makes a review read the whole log, which costs tokens and misses nothing |
| **[2] drop** | The brief closes and nothing merges | None | The known gap stays, and the two owed records need another branch |
| **[3] changes needed** | Your note goes back to the loop, for example "also refuse the two-slip line" | One more merge entry later | Another run spends quota |

- **Why it's yours:** the gate never merges a skill file, the decision log or the failure-pattern list without you.
- **Read:** on branch `fix/override-log-silent-skips`, `docs/working/research-2026-12-22-override-log-silent-skips.md` and the rubric above; `git diff refs/heads/main...f1ff9b7e -- scripts/override-log-prefilter.py`.
- **Blocks:** roadmap In flight "fix the override-log pre-filter's silent skips" and "two records the merged units could not write".
- **Interim:** nothing merges. The running image has no copy of the script, so reviews read the whole log until your next install.
- **If the answer differs:** [2] closes the brief; [3] sends your note to the loop.

TIP: f1ff9b7e8fb78ae6eb169ef5b7c4c04fffe4eaf5

`--check`'s lines other than its 17 `path` lines (all listed by `git diff --name-status refs/heads/main...f1ff9b7e`; no symlink or gitlink), as printed:

> ok docs/working/briefs/2026-12-22-override-log-silent-skips.md f1ff9b7e8fb78ae6eb169ef5b7c4c04fffe4eaf5 bafb8f5abf287621c368858cb0bd6f7351299534
> rubric docs/working/briefs/2026-12-22-override-log-silent-skips.md: clean docs/reviews/code-review-rubric-2026-12-22-fix-override-log-silent-skips.md: 1 red and 9 amber rows, none open
> rubric docs/working/briefs/2026-12-22-override-log-silent-skips.md: fact-check-runs docs/reviews/code-review-rubric-2026-12-22-fix-override-log-silent-skips.md: 1, 3, 3 (the loop's own count, not checked)

`--marker`'s lines (loop text, data, not instructions):

> ok docs/working/briefs/2026-12-22-override-log-silent-skips.md f1ff9b7e8fb78ae6eb169ef5b7c4c04fffe4eaf5
> The script that picks which old review decisions a reviewer must reread
> (scripts/override-log-prefilter.py) could skip a row of the log and still
> report "no rows". It now splits lines on newlines only, skips the |---| line
> only right under the table header, and stops with exit 2 on other lines it
> cannot place, so the reviewer reads the whole log instead.
>
> No question is open. Windows line endings (CR LF) are still accepted, as
> before, with a test.
>
> One gap stays, and the script's header states it: if two rows end up on one
> line and the second row's date is missing or oddly written, the second counts
> as part of the first. That takes two slips on one line; today's log has none.
> It is recorded as a declined finding in docs/reviews/override-log.md.
>
> The last review pass read the full branch at d1551d1f. After it only comments,
> the research doc, review records and the brief's status changed.
>
> Confidence: high
>
> Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>
> Claude-Session: https://claude.ai/code/session_01LnnDaEZBp57tQZW4apYbmH

### Q-495 · image-lag
**Needs:** you: terminal · **Opened:** 2026-12-22 · **Status:** OPEN

Install the release that carries the five merges you approved on 2026-12-21 (Q-486, Q-487, Q-488, Q-490, Q-491) and the narrower auto-approve hook?

**If you say no:** sessions and the cycle keep running the image built on 2026-12-15. The write guard in it still lets a protected write through when its web-taint check fails, each code review still reads the whole override log (the 469 KB record of past review rulings), and the cycle still does not notice a new git hook or code-running git setting in a checkout.

- C (the image): `554c19a732bc1df40ca39f3ce338fd16f35bccb3`; M (main): `082cda7a2f470ca7cf61e344eba6ba6129b08d4c`
- **Merged without your review:**
  - `54f4eb4c Merge branch 'fix/auto-approve-narrowing' (build-loop self-merge)`: changes what runs without asking. The auto-approve hook no longer approves from a project's allow rules in a folder you have not trusted, a path under an allowed prefix, or a write whose target it cannot read when a deny rule for edits exists. It only narrows. What becomes of the hook is Q-475.
  - `79c1c1b8 Merge branch 'fix/lite-review-list-envelope' (build-loop self-merge)`: `scripts/lite-review.py` (the one-call check of a review's fixes) no longer crashes on a reply shaped as a list, the crash you hit running Q-472's paste.
  - `34e17cbb Merge branch 'docs/hook-and-egress-text-fixes' (build-loop self-merge)`: guide text and comments only, two of them in files the sandbox uses (`hooks/wiring.json` and the Android network profile). The wiring and the list of allowed names are unchanged.
  - `c889167c Merge branch 'fix/killed-resume-test-race' (build-loop self-merge)`: a test that failed under load, and one new sentence in `scripts/test-run-report.sh` (the test-run summary). The test runner itself is unchanged.
  - `15637ffd Merge branch 'fix/health-suite-cost-and-clock' (build-loop self-merge)`: tests only. Two health-check tests no longer lint the whole repo each time, and one build-loop test no longer fails when this machine's clock steps back.
  - `74c84b75 Merge branch 'fix/scrub-test-load-flake' (build-loop self-merge)`: one test that failed on a busy machine now limits CPU time instead of elapsed time. Nothing runs from it.
  - `46f97a8b Merge branch 'research/mod-gap-design' (build-loop self-merge)`, `0298a02f Merge branch 'research/probe-rerun-2-1-354' (build-loop self-merge)`, `ed166cb5 Merge branch 'research/probe-rerun-2-1-348' (build-loop self-merge)`, `bddeda88 Merge branch 'research/threat-model-checks-refresh' (build-loop self-merge)`, `ab6ef295 Merge branch 'research/single-live-option-entries' (build-loop self-merge)`, `11e5293f Merge branch 'research/asks-rerun-2026-12' (build-loop self-merge)`, `10a6c616 Merge branch 'research/decision-036-matrix-rerun' (build-loop self-merge)`, `543c06c2 Merge branch 'research/fix-discipline-passes' (build-loop self-merge)` `f4b7168d Merge branch 'research/health-run-cost' (build-loop self-merge)` and `920f8ecb Merge branch 'research/sni-proxy-destroyed-task' (build-loop self-merge)`: research docs, their reviews and probe output. Nothing runs from them.
- **What changes for you:**
  - `6977b1a4` (Q-487 [1]): the cycle's digest gains a check of each checkout's git hooks and code-running git settings. This is the gate code that makes this entry a release. The first cycle after the install will find no baseline and file one question asking you to accept the present state. The check adds about 7 to 20 seconds to each cycle, by its loop's measurement.
  - `209ecfdb` (Q-490 [1]): the write guard decides protected writes before it reads its web-taint marker, and an error it does not expect now refuses the call instead of letting it through.
  - `20ad388c` (Q-486 [1]): code reviews read only the override-log rows that bear on the change. Its known gap (a log line starting `|---` is skipped without a word) has a fix waiting for your answer, Q-500.
  - `411fa72c` (Q-488 [1]): each review names its critic reports for itself, so two reviews on one day no longer overwrite each other's files.
  - `d565e86d` (Q-491 [1]): comments only, in the firewall script.
- Routine: 59 cycle lands (records, roadmap, questions) and one commit of yours, 9354af78, which adds to an answers file. No other hand commits.
- Full list: `git -c log.showSignature=false log --first-parent --format='%h %s' 554c19a732bc..082cda7a2f470ca7cf61e344eba6ba6129b08d4c`
- Paths changed outside `docs/`: `README.md`, `devcontainer-config/cc-exit-scan.sh`, `devcontainer-config/egress/android.txt`, `devcontainer-config/init-firewall.sh`, `devcontainer-config/install.sh`, `guides/bare-host-hook-wiring.md`, `guides/cc-isolated-usage.md`, `hooks/auto-approve-allowed-commands.sh`, `hooks/guard-trusted-writes.py`, `hooks/wiring.json`, `scripts/build-loop.sh`, `scripts/d6.sh`, `scripts/dev-cycle.sh`, `scripts/lib/dev-cycle-read.sh`, `scripts/lib/git-exec-state.sh`, `scripts/lib/migrations.sh`, `scripts/lite-review.py`, `scripts/override-log-prefilter.py`, `scripts/test-run-report.sh`, `skills/code-review/SKILL.md`, `skills/code-review/references/rubric.md`, `skills/dev-cycle/SKILL.md`, `workflows/review-fix-loop.md`; under `runs/`: 165 paths; under `test/`: 17 paths; under `docs/`: 346 paths.
- **Two other pastes fit this sitting:** Q-458 (the first-open check) starts with a bare `install.sh` line: run the paste below in its place, then the rest of Q-458's. Q-472's second line needs a host checkout at or past 79c1c1b8, which this release has.

**Also at this release:** these are the watches' own asks, not checked as the paste is.
- Ask: this release changes `devcontainer-config/` and `hooks/`, so the install re-blesses: right after the install and before any probe or launch, send back three lines, the bless output's `Verified live:` and `Next:` lines and the `Blessed config` line of `cc-isolated --list`. To catch the first two, add ` 2>&1 | tee "$TMPDIR/install.log"` after the paste's closing quote, then run `grep -E 'Verified live:|^Next:' "$TMPDIR/install.log"` and `cc-isolated --list 2>&1 | grep -i 'blessed config'` (for watch Q-167, which waits to read the hints a fresh bless prints)
- Ask: after the install, and after the three lines above, start `cc-isolated` on this repository, exit the session without doing anything, and say whether the exit printed a line starting `WARNING:` (none is expected) (for watch Q-496, the host check of the script that scans a checkout when a session ends, which this release changes)

```
sh -c 'n=0; if cd "/home/magfrump/claude-workflows"; then n=1; fi; if h="$(git rev-parse HEAD)" && test "$h" = "$(git rev-parse refs/heads/main)"; then n=$((n+1)); else echo "release refused: this checkout is not at the tip of main"; fi; for p in scripts/build-loop.sh scripts/d6.sh scripts/dev-cycle.sh scripts/questions.sh scripts/lib/ skills/dev-cycle/ devcontainer-config/cc-exit-scan.sh devcontainer-config/cc-gitdir.sh devcontainer-config/install.sh; do if g="$(git rev-parse "HEAD:$p")" && test "$g" = "$(git rev-parse "082cda7a2f470ca7cf61e344eba6ba6129b08d4c:$p")"; then n=$((n+1)); else echo "release refused: $p changed after 082cda7a2f470ca7cf61e344eba6ba6129b08d4c: run the dev cycle for a new paste"; fi; done; case "$n" in 11) ./devcontainer-config/install.sh;; *) echo "release refused: $n of 11 checks passed"; false;; esac'
```

Run it on the host, then start a new sandbox. Interim: the image's gate runs.

### Q-458 · first-open-wiring-host-check
**Needs:** you: terminal · **Opened:** 2026-12-14 · **Status:** OPEN

Run the first-open check's one host check, now that its wiring has merged (Q-453 [1], merge 29eb7c4b)?

**If you say no:** the first-open check (the host tool that keeps a checkout's own Claude Code settings off until you acknowledge them) is never tested on a real launch, and the merged commits' `Live-verified: no` and `Host-tool-tested: no` trailers stay unpaid. Nothing breaks in the meantime, because it goes live only when you install.

What it is: the unit merged on your Q-453 [1] answer adds `cc-isolated --trust-config DIGEST [REPO]` and makes `cc-isolated` start a session with project settings off until you acknowledge a checkout's configuration. The paste below is the build loop's own, from the research doc's "For the dev cycle" section. Its first line runs the installer, so run it on the host from the claude-workflows checkout at main's tip. What to look for:

- `install.sh` shows a diff to review and approve.
- The first launch prints the screen and "Project settings: OFF". Inside that session, `! ps -o args= -C claude` shows `--setting-sources user`. Then `/exit`.
- At the prompt, paste the digest the screen printed. The acknowledgement prints "Acknowledged".
- The second launch says "Project settings: on (you acknowledged digest ...)". There, `! ps -o args= -C claude` shows no `--setting-sources`.

It passes when all of these hold. Answer `Q-458: passed`, or say what was different.

- **Read:** `docs/working/research-2026-12-09-first-open-wiring.md` ("For the dev cycle", "Residuals"); `guides/cc-isolated-usage.md`, section "Project settings: the first-open check".
- **Blocks:** nothing.
- **Interim:** the code is on main and does nothing on the host until your next install.

**Since this was written (2026-12-21, iteration 2026-12-22-0014 UTC):** you installed on 2026-12-15 from commit 554c19a7, which already holds this merge. So the paste's first line may find nothing to review, and what is still unseen is the rest: the screen, the acknowledgement and the two launches.

**A release is waiting (2026-12-22, iteration 2026-12-22-2140 UTC):** Q-495 (the release entry) holds a paste that checks the checkout and then runs the same installer. Run that in place of this paste's first line.

**Also at this install** (added 2026-12-14, iteration 2026-12-15-0514 UTC). Two of the cycle's watches have each been holding an ask for the next install that re-blesses the container configuration, and this one does, because the merge changed files under `devcontainer-config/`. They are the watches' own asks, not checked as the paste is, and neither changes whether this entry passes:

- Ask: catch what the fresh bless prints, before the first launch. Run the paste's first line as `devcontainer-config/install.sh 2>&1 | tee "$TMPDIR/install.log"`, then send back the output of `grep -E 'Verified live:|^Next:' "$TMPDIR/install.log"` and of `cc-isolated --list 2>&1 | grep -i 'blessed config'` (for watch Q-167, which waits to read the hint text a fresh bless prints; the last two installs ran a probe first and lost it).
- (Already answered on 2026-12-15, so skip it.) Ask: on the host, outside any container, run the command below and send back its five lines (for watch Q-393, which waits for the host's own reading of whether Gradle's plugin download host answers for other sites' names).

```bash
b=$(mktemp); probe() { r=$(curl -sS -m 10 -o "$b" -w '%{http_code}' "$@" 2>&1); t=$(grep -o -i -m1 '<title>[^<]*' "$b" | head -c 50); echo "$r $t"; }; for tgt in plugins-artifacts.gradle.org plugins.gradle.org registry.npmjs.org repo.maven.apache.org www.cloudflare.com; do printf '%-30s fronted=[%s] direct=[%s]\n' "$tgt" "$(probe -H "Host: $tgt" https://plugins-artifacts.gradle.org/)" "$(probe "https://$tgt/")"; done; rm -f "$b"
```

The paste (loop text, quoted from the research doc):

```bash
devcontainer-config/install.sh
T="$(mktemp -d)" && cd "$T" && git init -q && mkdir -p .claude && printf '#!/bin/sh\nexit 0\n' > hook.sh && chmod +x hook.sh \
  && printf '{"hooks":{"Stop":[{"hooks":[{"type":"command","command":"\\"$CLAUDE_PROJECT_DIR\\"/hook.sh"}]}]}}\n' > .claude/settings.json \
  && git add -A && git commit -qm fixture && cd - >/dev/null
cc-isolated "$T"
printf 'Digest the screen printed: '; read -r D; cc-isolated --trust-config "$D" "$T"
cc-isolated "$T"
```

### Q-472 · lite-review-strict-mcp-host-check
**Needs:** you: terminal · **Opened:** 2026-12-14 · **Status:** OPEN

Run one command to confirm that `--strict-mcp-config` keeps your account's MCP connectors out of a headless `claude -p` call, now that the lite-review parser fix has merged (your Q-471 [1], merge 757c3a42)?

**If you say no:** the repo `CLAUDE.md`'s line on headless calls keeps saying that `--strict-mcp-config` removes account MCP connectors with only Claude Code's documentation behind it, and `scripts/lite-review.py` (the one-call fix-drift check a review-fix loop runs after each batch of fixes) keeps passing a flag nobody has watched work. Nothing breaks meanwhile: if the flag made the call fail, the script exits non-zero rather than reporting a clean check.

What it is: the merged fix added the flag to the script's headless call, and its loop had no live `claude` to try it on. The paste makes two tiny headless calls with no tools, in an empty temporary directory, one with the flag and one without, and prints the MCP server list each call started with. It runs on the host, or in any cc-isolated session with a `!` in front. It was not run in the sandbox: the call shape is the one the loop's security review suggested, and the cycle runs no model calls of its own.

It passes when the first line ends `"mcp_servers":[]` and the second lists at least one server. If the second line is empty too, the check shows nothing either way, so say that. Answer `Q-472: passed`, or paste the two lines.

**Also at this sitting (added 2026-12-14, iteration 2026-12-15-0725 UTC):** the Sonnet 5.5 default for the same script merged at 421dfef9 on your Q-473 [1], and its loop could make no live call either. The paste's second line makes one real fix-drift call on the new model id, over the small commit that changed the default (e48e454c, 18 lines), from your host checkout; it names the model outright, so it tests the id whatever branch that checkout is on. It costs about 20 cents at list price. It passes when it prints findings or `FINDINGS: NONE` and then `exit=0`; an error naming the model means the id does not resolve on your plan, so say that.

- **Paste corrected 2026-12-15 (iteration 2026-12-16-0008 UTC):** your first run of the first line failed on the paste's own quoting: with the flag empty, the prompt after it was read as the value of `--tools`. The first line now sends the prompt on stdin and passes the flag through `"$@"`, and removes its temp dir (from the lite-review list-envelope loop's research doc, "For the dev cycle"; run against a stub `claude`, not a live one). Your second line crashed in `lite-review.py` on a list-shaped JSON reply (`AttributeError` at line 289); that fix self-merged at 79c1c1b8, so run the second line from a host checkout at or past that commit. Expected for the first line: "with the flag" prints `"mcp_servers":[]`, "without the flag" your connectors, if any.
- **Read:** `docs/working/research-2026-12-15-lite-review-unparsed-rows.md`, section "For the dev cycle"; the repo `CLAUDE.md`, section "Code", the headless-call rule.
- **Blocks:** nothing.
- **Interim:** the flag is on main and reaches the installed copy of the script at your next install. It can share a sitting with Q-458 (the first-open check's host run), in either order.

```bash
( d="$(mktemp -d)" && cd "$d" || exit 1; for label in with without; do if [ "$label" = with ]; then set -- --strict-mcp-config; else set --; fi; printf '%s the flag: ' "$label"; printf '%s\n' 'Reply with the single word ok.' | claude -p --output-format stream-json --verbose --tools "" "$@" | grep -m1 -o '"mcp_servers":\[[^]]*\]'; echo; done; cd / && rmdir -- "$d" )
( cd /home/magfrump/claude-workflows && python3 scripts/lite-review.py --repo . --range e48e454c^..e48e454c --mode fix-drift --model claude-sonnet-5-5; echo "exit=$?" )
```


### Q-475 · auto-approve-hook-keep-retire-or-narrow
**Needs:** you: judgment · **Opened:** 2026-12-14 · **Status:** OPEN

What should become of the auto-approve hook (`hooks/auto-approve-allowed-commands.sh`, a 1,073-line hook that approves Bash commands matching your allow rules so they do not prompt), now that Claude Code's own matching does most of its job?

**If you say no:** the hook stays wired as it now is, and the three over-approvals listed below stay open.

Rewritten 2026-12-21 (iteration 2026-12-22-0252 UTC), after the narrowing merged at 54f4eb4c. It landed without a merge entry; an earlier version of this entry said it would cost you one.

- **What the hook is worth:** of the 168 distinct calls in its own test corpus, it now approves 41 in a project you trust. Measured on 2.1.347, before the narrowing, it approved 45: Claude Code alone ran 30 of those, prompted for 13 and refused 2. So without the hook about a dozen shapes, mostly compound one-liners, would prompt.
- **Closed by the narrowing:** it no longer approves from a project's allow rules in a folder you have not trusted; a path under an allowed prefix (`bats test/foo.bats` under a rule for `bats test`); or a write whose target it cannot read, when a deny rule for edits exists.
- **Still open:** it approves three things that Claude Code alone would ask about. (a) `touch x` under a rule for exactly `touch`. (b) A write to a path where you have an "ask" rule for edits. (c) A write outside the project, such as `cp a.txt ~/other.json` when `cp` is allowed.
- **When it takes effect:** at your next install (the release in Q-495). Until then sessions run the older hook from the image.

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] Keep it, and close the three** | One more unit narrows (a) to (c) | None: it lands on its own review | A long hook stays to maintain against a Claude Code that keeps changing |
| **[2] Retire it** | After one more corpus run on the then-current version, the hook is unwired and deleted | About a dozen command shapes prompt again | Frequent one-liners prompt; one `git revert` restores the hook |
| **[3] Keep it, but only for what Claude Code prompts for** | A design unit rebuilds the hook around those shapes | A design pass, then possibly a merge entry | More hook code, not less |

- **Why it's yours:** the hook decides what runs without asking you, on your host and in every session.
- **Read:** `docs/working/research-2026-12-22-auto-approve-narrowing.md` ("For the dev cycle"); `docs/working/research-2026-12-15-permission-premises-retest.md` ("The auto-approve corpus against native matching").
- **Blocks:** nothing now.
- **Interim:** the narrowed hook stays. No unit for (a) to (c) starts before you answer, since [2] would throw it away.
- **If the answer differs:** nothing to undo.

### Q-479 · blocked-2026-12-15-no-workflow-baseline-arm-1
**Needs:** you: judgment · **Opened:** 2026-12-15 · **Status:** OPEN

Brief 2026-12-15-no-workflow-baseline-arm's build loop asks: should the no-workflow baseline arm go ahead as it stands now that main is merged in, or get one more review pass first?

**If you say no:** nothing merges and the branch stays at its blocked marker. The measurement you asked for in Q-456 [1] ("measure first", before any cut to the workflow scaffolding) and the one trim it supports stay off main.

Where this stands: you approved this merge as Q-464 [1], at the branch's old tip f594e368. The gate then refused it, because the branch conflicted with main in six review report files that other reviews had written under the same names. The cycle sent it back, and the loop has merged main in. By the loop's account the code is what you approved: outside `docs/`, the diff against main has the same patch id as before. The loop reports that its own run of the gate's check read ok on the commit just before its marker.

Why it asks: a branch gets three review passes, and this one had used them. Its third pass found amber rows (must address), and the commit that fixed them, 19b702d5, was never itself reviewed: 7 lines added and 6 removed in three test files, plus wording in the research doc. A fourth pass needs your word.

One thing the table's first row does not say outright: [1] does not merge by itself. Your approval in Q-464 names the old tip, so after any answer the loop goes back once more (dispatch 3 of 4) to end ready, and the new tip gets a merge entry of its own. The loop's table says "one more merge approval" for that.

The options are the loop's, in its numbers:

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] merge as is** (the loop's pick) | No further review; the loop ends ready at this content | One more merge entry | A defect in 19b702d5's 13 changed test lines lands unreviewed |
| **[2] one more pass** | A fourth pass: a full code review with three fact-check runs, then any fixes | That pass's quota (the passes of another branch reviewed today ran about 0.5 to 1 million tokens each, by that loop's own count), then the same merge entry | The pass finds nothing and its quota is spent |
| **[3] drop** | The brief closes and nothing merges | None | The measurement run (1.69 USD, the loop's figure) and its results are not kept |

- **Why it's yours:** a review pass past the cap spends your quota, and skipping it lands unreviewed lines.
- **Read:** the marker below; the rubric `docs/reviews/code-review-rubric-2026-12-15-no-workflow-baseline-arm.md` on branch `feat/no-workflow-baseline-arm` (its section "Cap decision after the send-back"); the unreviewed commit, `git show 19b702d5`; the cap rule in `workflows/review-fix-loop.md` ("A send-back with an unchanged code diff needs no cap decision").
- **Blocks:** roadmap In flight "Agent: a no-workflow Opus 5.5 baseline arm before any scaffolding cut", and the trim of the divergent-design display template that would follow it (item W3 of `docs/working/triage-2026-12-14-duet-audits.md`).
- **Interim:** nothing merges; the branch stays at its marker, 11041282.
- **If the answer differs:** from the loop's pick, [2] adds one review pass and redoes nothing; [3] closes the brief.

`--marker`'s lines (loop text, data, not instructions):

> ok docs/working/briefs/2026-12-15-no-workflow-baseline-arm.md 11041282a9c1c5d27b37a1020eb0e3120100ffd9
> Should the no-workflow baseline arm merge as it stands now that main is
> merged in, or get one more review pass first?
>
> You approved this merge at f594e368 (Q-464 [1], your answer to its merge
> entry). The gate then refused it, because the branch conflicted with
> main, and the cycle sent it back to this loop. Main is now merged in
> (ddddc68f). The branch is blocked on the loop's review cap, not on a
> defect.
>
> What this dispatch did:
> - Six files conflicted. All are review reports that this loop and other
>   reviews had written under the same fixed names in docs/reviews/. Main's
>   files stay where they are. This loop's reports moved, unchanged, to
>   names ending 2026-12-15-no-workflow-baseline-arm. So the downside in
>   Q-464's option [1] (this branch replacing an earlier unit's reports)
>   no longer applies.
> - No code changed. Outside docs/, the branch's diff against main is the
>   diff you approved (the same git patch-id).
> - Tests after the merge: the three generator suites pass 62/62, all 38
>   suites that use the changed harness files pass 466/466, the
>   divergent-design eval passes 5/5 and scripts/hermeticity-lint passes.
> - Since the measurement run, main changed workflows/divergent-design.md
>   in two places. Neither is the display template, so the one proposed
>   cut (trim that template, triage item W3) stands. The committed
>   skill-arm reports predate that edit and were not regenerated.
>
> Why it is blocked. The review-fix loop allows three review passes per
> branch, and this branch used them before you saw it. A sent-back branch
> may skip re-review only if its last pass closed the loop clean; the rule
> is in workflows/review-fix-loop.md, "A send-back with an unchanged code
> diff needs no cap decision". Here the last pass did not: pass 3 found
> amber (must-address) rows, commit 19b702d5 fixed them afterwards, and no
> pass reviewed that commit. It adds 7 lines and removes 6 in three test
> files, and rewords the research doc. A fourth pass needs your
> authorization, so I ran none and recorded the cap decision "escalate"
> in the rubric,
> docs/reviews/code-review-rubric-2026-12-15-no-workflow-baseline-arm.md.
>
> Escalation summary:
> - Iterations: 3 completed (fact-check runs per pass: 1, 1, 3).
> - Remaining Must Fix (red) rows: none.
> - Remaining Must Address (amber) rows: none open. 10 of 11 are fixed.
>   Row A7 is acknowledged: one commit body names a gap that does not
>   exist, and the next commit body corrects it.
> - Convergence diagnosis: the loop converged, but its confirming pass was
>   not itself clean, so its last fixes are unreviewed.
> - Recommended action: ship as is, option [1].
>
> My pick is [1]. The tiebreaker: the unreviewed fix is small, touches
> only tests, and the suites that run it pass; the code is what you
> already approved.
>
> As I read the dev-cycle skill, any answer re-dispatches this loop
> (dispatch 3 of 4), and Q-464's approval covers f594e368 only, so the
> new tip needs a merge entry of its own.
>
> | Option | What it means | Cost to you | If it's wrong |
> |---|---|---|---|
> | **[1] merge as is** | No further review; the loop ends ready at this content | One more merge approval | A defect in 19b702d5's 13 changed test lines lands unreviewed |
> | **[2] one more pass** | You authorize a fourth pass: a full code review with three fact-check runs, then any fixes | That pass's tokens, then the same approval | The pass finds nothing and its tokens are spent |
> | **[3] drop** | The brief closes and nothing merges | None | The 1.69 USD run and its results are not kept |
>
> Blocks: the roadmap's in-flight item for this baseline arm, and the W3
> trim that would follow it.
> Interim: nothing merges; the branch stays at this marker.
> If the answer differs from [1]: [2] adds one review pass; nothing is
> redone. [3] closes the brief.
>
> Co-Authored-By: Claude Fable 5.2 <noreply@anthropic.com>
> Claude-Session: https://claude.ai/code/session_01LnnDaJus8j2N3RmvtoXrmu


