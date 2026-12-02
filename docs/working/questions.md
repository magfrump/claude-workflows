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
| [Q-391](#q-391--blocked-2026-11-26-dev-cycle-one-decision-entries-1) | you: judgment | Brief 2026-11-26-dev-cycle-one-decision-entries's build loop asks: how should the dev-cycle skill handle a ... | 2026-12-01 |
| [Q-394](#q-394--merge-gate-2026-11-26-questions-feedback-guard-review-fix-loop-b63d515edd0c) | you: judgment | Merge the questions-script, feedback-script and write-guard fixes at their new tip? You approved them in Q-... | 2026-12-01 |
| [Q-395](#q-395--merge-2026-12-01-review-fix-discipline-f026018f9d41) | you: judgment | Merge the review-fix loop's fix discipline, record-finding tier and single exit rule? | 2026-12-01 |
| [Q-396](#q-396--merge-gate-2026-12-01-land-carries-safe-edits-db7daa520fe6) | you: judgment | Merge the change that lets the land carry or restore stray edits in the main checkout, instead of stopping ... | 2026-12-01 |
| [Q-350](#q-350--threat-model-walkthrough-2026-q4) | you: walkthrough | Walk through the risks you accepted in the build-loop design (about 20 minutes) and say for each: keep, tig... | 2026-11-20 |
| [Q-392](#q-392--image-lag) | you: terminal | Install the release that carries the two changes you approved tonight: build loops review with the code-rev... | 2026-12-01 |
<!-- index:end -->

## Open

### Q-396 · merge-gate-2026-12-01-land-carries-safe-edits-db7daa520fe6
**Needs:** you: judgment · **Opened:** 2026-12-01 · **Status:** OPEN

Merge the change that lets the land carry or restore stray edits in the main checkout, instead of stopping on any of them? This is the fix for the case you asked to make recoverable on 2026-12-02 ("I'd really like that circumstance to be recoverable").

**If you say no:** any tracked edit left in `/workspace` (by a crashed session, say) keeps stopping every land and merge until someone at a terminal clears it, as happened when you were on your phone.

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] merge** | The gate merges it; it takes effect at your next release (Q-392) | none, or a few minutes with the diff | one `git revert` undoes it; the worst case is a refusal, as today |
| **[2] drop** | The brief closes; the branch stays as reference | none | stray edits keep stopping the cycle until you clear them by hand |
| **[3] changes needed** | Your note goes back to the loop | one line | another loop run (well past its review limit) and a new entry |

- **What it does:** the land (`scripts/build-loop.sh --merge` and `--land-cycle`) keeps tracked edits at paths the merge leaves alone. At a path the merge changes, it restores an unstaged edit only when git already holds those exact bytes (the landed file, or what `questions.sh archive` writes from the last commit), and prints `restored PATH` for each. Anything else it refuses, naming every path; your edits and other sessions' are never overwritten. `scripts/d6.sh` refuses to run `questions.sh` and `dev-cycle.sh` from the main checkout, which is how the 2026-12-02 edits got there. 191 lines added and 19 removed outside `docs/`, 80 of them tests (`git diff --stat main...db7daa520fe6 -- . ':!docs'`).
- **How it was reviewed:** the committed rubric `docs/reviews/code-review-rubric-2026-12-01-feat-land-carries-safe-edits.md`, closed at fad2cf2f, with two amber rows left open on purpose: A8, a window of a few git calls in which a save to a file being restored is still overwritten (git has no way to close it), accepted; A7, the dev-cycle skill's step 9 still says the land refuses any tracked edit, deferred to the Now item "dev-cycle wording". Eight code-review passes (fact-check runs 1, 1, 3, 3, 3, 3, 3, 3).
- **The loop went past the review limit.** The limit is three passes, after which it should have stopped and asked; it ran eight. Passes 3 to 6 each found a real new way the questions-archive restore could lose entries (a merge that changes only the archive, a renamed `questions.md`, a git flag hiding an edit), each fixed with a test that fails without the fix; pass 8 found nothing new. Q-395's branch (the review-fix discipline, not merged yet) makes the limit hold across dispatches; nothing in this loop's prompt stopped it.
- **My read: merge it.** The later passes found real data-loss paths, all now closed. Where the code is unsure, it refuses, which is today's behaviour.
- **Why it's yours:** it changes `scripts/build-loop.sh` and `scripts/d6.sh`, the gate's own code.
- **What an attacker would want here:** an edit in the main checkout that the land would treat as safe and write over or carry into a merge; the restore writes only bytes git already holds, re-hashed just before writing.
- **Left for later, named in the research doc:** several refusal paths have no test of their own (a rename whose source the merge changes, a symlink, a deleted file at a changed path, two unmerged-file states); accepted risks: a restore that fails partway, a lost executable bit, and no refusal in a bare-repository layout.
- **Health check note:** one of the loop's health runs failed in `test/scripts/build-loop-dispatch.bats` (a timing check this branch does not touch); it passed alone and in a full rerun.
- **Conflict note:** `git merge-tree` shows no conflict with main or with the branches of Q-394 and Q-395.
- **Read:** `git diff main...db7daa520fe6 -- scripts`; the research doc `git show db7daa520fe6:docs/working/research-2026-12-01-land-carries-safe-edits.md`, sections "Residuals" and "For the dev cycle"; the brief `docs/working/briefs/2026-12-01-land-carries-safe-edits.md`.

TIP: db7daa520fe675c4f3daf4306a79e357dbc8d066

`--check`'s lines:

```
ok docs/working/briefs/2026-12-01-land-carries-safe-edits.md db7daa520fe675c4f3daf4306a79e357dbc8d066 444fc9838c9b9d667a744f10a4779b578007ff21
path docs/working/briefs/2026-12-01-land-carries-safe-edits.md A docs/reviews/code-review-rubric-2026-12-01-feat-land-carries-safe-edits.md
path docs/working/briefs/2026-12-01-land-carries-safe-edits.md M docs/working/briefs/2026-12-01-land-carries-safe-edits.md
path docs/working/briefs/2026-12-01-land-carries-safe-edits.md A docs/working/research-2026-12-01-land-carries-safe-edits.md
path docs/working/briefs/2026-12-01-land-carries-safe-edits.md M scripts/build-loop.sh
path docs/working/briefs/2026-12-01-land-carries-safe-edits.md M scripts/d6.sh
path docs/working/briefs/2026-12-01-land-carries-safe-edits.md M test/scripts/build-loop-merge.bats
path docs/working/briefs/2026-12-01-land-carries-safe-edits.md M test/scripts/build-loop-orchestrator.bats
rubric docs/working/briefs/2026-12-01-land-carries-safe-edits.md: open docs/reviews/code-review-rubric-2026-12-01-feat-land-carries-safe-edits.md A8 amber: Accepted residual
rubric docs/working/briefs/2026-12-01-land-carries-safe-edits.md: open docs/reviews/code-review-rubric-2026-12-01-feat-land-carries-safe-edits.md A7 amber: Deferred
```

The loop's handoff note, as `--marker` printed it (its words):

```
> The land (build-loop.sh --merge and --land-cycle) now carries tracked edits at
> paths the merge leaves alone, restores an unstaged edit at a changed path only
> when its bytes are the landed blob or questions.sh archive's output from HEAD
> (printing "restored PATH"), and refuses everything else, naming each path.
> d6.sh refuses questions.sh and dev-cycle.sh from the main worktree with
> "refuse d6:"; build-loop.sh still runs there.
>
> Review: eight /code-review passes; the loop closed at fad2cf2f (rubric
> docs/reviews/code-review-rubric-2026-12-01-feat-land-carries-safe-edits.md,
> pass 8: no new finding from the three fact-check replicates or the security,
> performance and api-consistency critics). Passes 3 to 6 each found a way the
> restore of questions-archive.md could lose entries (archive-only merge, a
> renamed questions.md, an index flag hiding the edit); all fixed with a bats
> line that fails without the fix.
>
> Gates at the tip: build-loop suites 163 ok, hermeticity-lint and shellcheck
> pass, health check passes. One health run failed in
> test/scripts/build-loop-dispatch.bats test 1157 (the --ended time check), a
> test this branch does not touch; it passed alone at the base and at the tip,
> and the rerun of the whole health check passed. It looks timing-sensitive.
>
> build-loop.sh growth: +96/-12 (net +84). d6.sh +15/-1, tests +80/-6.
>
> For the cycle: the dev-cycle skill's step 9 sentence (left out on purpose by
> the brief) is in the research doc's "For the dev cycle" section. Several
> refusals have no bats case of their own (named in the research doc's H2 line,
> rubric row C32); adding them is left to a later brief.
```

- **Blocks:** the step 9 sentence in the Now item "dev-cycle wording" (also held on Q-391).
- **Interim:** the branch waits at db7daa52; stray edits in `/workspace` still stop the land.
- **If the answer differs:** nothing is redone.

### Q-395 · merge-2026-12-01-review-fix-discipline-f026018f9d41
**Needs:** you: judgment · **Opened:** 2026-12-01 · **Status:** OPEN

Merge the review-fix loop's fix discipline, record-finding tier and single exit rule?

**If you say no:** review loops keep re-reviewing their own fixes and records until the three-pass cap: in the research merged at 6453f6e3, 56 of 97 red and amber findings sat in lines the loops' own fixes wrote and 20 in their own records, and every loop since has ended at the cap.

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] merge** | The gate merges it; build loops read it from their next dispatch | none, or a few minutes with the diff | one `git revert` undoes it |
| **[2] drop** | The brief closes; the branch stays as reference | none | loops keep spending passes on their own records |
| **[3] changes needed** | Your note goes back to the loop | one line | the loop has used its three passes, so it meets the cap gate first |

- **What it does:** `workflows/review-fix-loop.md` gains a fix-discipline section (fix only what the finding names, re-read the lines the fix touched), and pr-prep step 3b links to it. In the rubric (`skills/code-review/references/rubric.md`), a finding about the loop's own records is tiered 🟢 (consider) unless it misstates a verdict, a fact a reader acts on, or a line a script or later pass parses. `skills/code-review/SKILL.md` links the workflow's exit conditions and no longer states its own clean-pass count; the pass count carries across dispatches on one branch. 38 lines added and 22 removed outside tests and `docs/`, plus an 82-line test (`git diff --stat main...f026018f9d41 -- . ':!docs'`).
- **How it was reviewed:** the committed rubric `docs/reviews/code-review-rubric-2026-12-01-feat-review-fix-discipline.md`, 0 red and 20 amber rows, none open; three code-review passes (fact-check runs 1, 1, 3). The final pass found 7 amber, all fixed in 9f04a85e, which no pass has read.
- **My read: merge it.** It is the response the cap research recommended. The unread fix commit is small, and a revert undoes it.
- **Choices the loop made that you may want the other way:** (a) the record tier applies before the immutable-history exception (an Incorrect about a commit message no new commit can edit), so one earlier accepted row was re-tiered 🟢 and its override-log row struck through. Both critics recommended this order. (b) Because the pass count now carries across dispatches, a branch at its cap that is sent back after a conflict with main meets the cap gate before any further pass; in away mode that gate can file a question for you.
- **For you, not this merge:** decision 031 (`docs/decisions/031-review-loop-tier-and-factcheck-policy.md`, the review-loop tier and fact-check policy) relied on two clean passes in a row to make one fact-check run per pass safe. No instruction states that pairing any more. Its fourth revisit trigger (the fix-drift check misses what the next pass finds) fired again. The decision record is yours to amend; I'll file it as its own entry if you merge this.
- **Why it's yours:** it changes skill and workflow files (`skills/code-review/`, `workflows/pr-prep.md`, `workflows/review-fix-loop.md`), which this repo never self-merges.
- **What an attacker would want here:** a finding about a loop's own records that hides a real defect, tiered 🟢 so it never blocks; the tier excludes anything a script parses or a reader acts on.
- **Conflict note:** `git merge-tree` shows no conflict with main or with Q-394's branch.
- **Read:** `git diff main...f026018f9d41 -- workflows skills`; the research doc on the branch, `git show f026018f9d41:docs/working/research-2026-12-01-review-fix-discipline.md`, section "For the dev cycle"; the brief `docs/working/briefs/2026-12-01-review-fix-discipline.md`.

TIP: f026018f9d41bde873ddeb706869cc81f3aad158

`--check`'s lines:

```
ok docs/working/briefs/2026-12-01-review-fix-discipline.md f026018f9d41bde873ddeb706869cc81f3aad158 b879f15d928bcd5fbde1e535522ea932d6fb3fb5
path docs/working/briefs/2026-12-01-review-fix-discipline.md A docs/reviews/api-consistency-review-2026-12-01-review-fix-discipline-final.md
path docs/working/briefs/2026-12-01-review-fix-discipline.md A docs/reviews/api-consistency-review-2026-12-01-review-fix-discipline-pass2.md
path docs/working/briefs/2026-12-01-review-fix-discipline.md A docs/reviews/api-consistency-review-2026-12-01-review-fix-discipline.md
path docs/working/briefs/2026-12-01-review-fix-discipline.md A docs/reviews/code-fact-check-report-review-fix-discipline-final-r1.md
path docs/working/briefs/2026-12-01-review-fix-discipline.md A docs/reviews/code-fact-check-report-review-fix-discipline-final-r2.md
path docs/working/briefs/2026-12-01-review-fix-discipline.md A docs/reviews/code-fact-check-report-review-fix-discipline-final-r3.md
path docs/working/briefs/2026-12-01-review-fix-discipline.md A docs/reviews/code-fact-check-report-review-fix-discipline-final.md
path docs/working/briefs/2026-12-01-review-fix-discipline.md A docs/reviews/code-fact-check-report-review-fix-discipline-pass1.md
path docs/working/briefs/2026-12-01-review-fix-discipline.md A docs/reviews/code-fact-check-report-review-fix-discipline-pass2.md
path docs/working/briefs/2026-12-01-review-fix-discipline.md A docs/reviews/code-fact-check-submitted-claims-review-fix-discipline.md
path docs/working/briefs/2026-12-01-review-fix-discipline.md A docs/reviews/code-review-rubric-2026-12-01-feat-review-fix-discipline.md
path docs/working/briefs/2026-12-01-review-fix-discipline.md A docs/reviews/execution-logs/review-fix-discipline-submitted-14.txt
path docs/working/briefs/2026-12-01-review-fix-discipline.md A docs/reviews/execution-logs/review-fix-discipline-submitted-15.txt
path docs/working/briefs/2026-12-01-review-fix-discipline.md A docs/reviews/execution-logs/review-fix-discipline-submitted-16.txt
path docs/working/briefs/2026-12-01-review-fix-discipline.md M docs/reviews/override-log.md
path docs/working/briefs/2026-12-01-review-fix-discipline.md A docs/reviews/security-review-2026-12-01-review-fix-discipline-final.md
path docs/working/briefs/2026-12-01-review-fix-discipline.md A docs/reviews/security-review-2026-12-01-review-fix-discipline-pass2.md
path docs/working/briefs/2026-12-01-review-fix-discipline.md A docs/reviews/security-review-2026-12-01-review-fix-discipline.md
path docs/working/briefs/2026-12-01-review-fix-discipline.md M docs/working/briefs/2026-12-01-review-fix-discipline.md
path docs/working/briefs/2026-12-01-review-fix-discipline.md A docs/working/research-2026-12-01-review-fix-discipline.md
path docs/working/briefs/2026-12-01-review-fix-discipline.md M skills/code-review/SKILL.md
path docs/working/briefs/2026-12-01-review-fix-discipline.md M skills/code-review/references/rubric.md
path docs/working/briefs/2026-12-01-review-fix-discipline.md M test/skills/code-review-factcheck-replication.bats
path docs/working/briefs/2026-12-01-review-fix-discipline.md A test/skills/review-fix-discipline.bats
path docs/working/briefs/2026-12-01-review-fix-discipline.md M workflows/pr-prep.md
path docs/working/briefs/2026-12-01-review-fix-discipline.md M workflows/review-fix-loop.md
rubric docs/working/briefs/2026-12-01-review-fix-discipline.md: clean docs/reviews/code-review-rubric-2026-12-01-feat-review-fix-discipline.md: 0 red and 20 amber rows, none open
```

The loop's handoff note, as `--marker` printed it (its words):

```
> The fix discipline, the record-finding tier and the single exit rule are in place, pinned by test/skills/review-fix-discipline.bats. The brief's Status is now done.
> Review: three /code-review passes on this branch, the cap. The last was the final confirming pass: full branch, fact-check k=3, full critic panel. Rubric: docs/reviews/code-review-rubric-2026-12-01-feat-review-fix-discipline.md.
> - Final pass: 0 red, 7 amber, 8 green. All seven amber are fixed in 9f04a85e. No pass has read that fix commit, so the loop exits by exit condition 2 at the cap ("Iteration 4" would need a cap decision). Fix-drift: not run on 9f04a85e.
> - Gates: the touched suites, scripts/hermeticity-lint --root . and scripts/health-check.sh all pass. scripts/confine-tests.sh --probe exits 3; its first line: "confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run."
> Items for the cycle (details in the research doc's "For the dev cycle", docs/working/research-2026-12-01-review-fix-discipline.md):
> - Decision 031 (the review-loop tier and fact-check policy record in docs/decisions/) has its fourth revisit trigger firing again: the fix-drift check misses what the next pass finds. Its 2-clean pairing is now stated in no instruction. Reconciling it belongs to the owner.
> - The counter carry reaches auto send-backs. This branch has used all three iterations, so a send-back after a merge of main meets the cap gate before any further pass.
> - The new rule orders the record tier before the immutable-history exception (an Incorrect about an unmergeable commit message). Both critics recommended that order; the other order is a valid owner choice.
>
> Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>
> Claude-Session: https://claude.ai/code/session_01LnnDaHhQFu3wENNe6RRJtt
```

- **Blocks:** roadmap Now "full review-fix loops" loops 2 and 4 read better with this rule in place, but neither waits on it.
- **Interim:** the branch waits at f026018f.
- **If the answer differs:** nothing is redone.

### Q-394 · merge-gate-2026-11-26-questions-feedback-guard-review-fix-loop-b63d515edd0c
**Needs:** you: judgment · **Opened:** 2026-12-01 · **Status:** OPEN

Merge the questions-script, feedback-script and write-guard fixes at their new tip? You approved them in Q-389 [1] (the archived merge entry), but the gate refused that merge for a conflict with main, and an approval does not carry to a new tip. The code is byte-identical to what you approved.

**If you say no:** the three changes stay as they merged on 2026-11-20 on one reviewer's pass, with the defects this loop found (`questions.sh migrate` can split an entry holding a heading inside a code fence; the write guard gives a wrong reason for some `..` paths; the `rename` hint fails outside the checkout's top directory).

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] merge** | The gate merges this tip; `questions.sh check` warns (your Q-389 pick) | none | one `git revert` undoes it |
| **[2] drop** | The brief closes; the branch stays as reference | none | the defects above stay in a script every cycle runs |
| **[3] changes needed** | Your note goes back to the loop | one line | another loop run and a new entry |

- **What changed since the tip you approved (d396a36f):** main was merged in. The only conflict was `docs/reviews/override-log.md`, where both sides added rows at the end; every row from both sides is kept. The diff of everything outside `docs/` against main is byte-identical before and after (`git diff main...d396a36f6890 -- . ':!docs' | sha256sum` and the same for b63d515edd0c both print 425a77c0…), so no fourth review pass ran.
- **How it was reviewed:** the committed rubric `docs/reviews/code-review-rubric-2026-11-26-questions-feedback-guard-review-fix-loop.md`, 6 red and 51 amber rows, none open.
- **My read: merge it.** It is the code you approved; this tip only resolves the log conflict.
- **Health check note:** the loop's own health run failed one case of 2,613, `test/scripts/board.bats` case 250, in the cross-project board, which this branch does not change; it passed 3 of 3 runs alone, under a load average near 23. The cycle's own health check runs again after the merge.
- **Why it's yours:** it changes `scripts/questions.sh`, the gate's own code, and the write-guard hook `hooks/guard-trusted-writes.py`.
- **What an attacker would want here:** text from outside (a pasted answer, a loop's marker copied into an entry) shaped so that `questions.sh` reads or moves an entry other than the one it appears to be; this change narrows that and adds no new input.
- **Read:** `git diff main...b63d515edd0c -- scripts hooks guides`; the brief `docs/working/briefs/2026-11-26-questions-feedback-guard-review-fix-loop.md`.

TIP: b63d515edd0c911c22a4e75a0084148950e62686

`--check`'s lines:

```
ok docs/working/briefs/2026-11-26-questions-feedback-guard-review-fix-loop.md b63d515edd0c911c22a4e75a0084148950e62686 4077a7e1a7a53b7d7ab109d54755a098f8d94796
path docs/working/briefs/2026-11-26-questions-feedback-guard-review-fix-loop.md M docs/failure-patterns.md
path docs/working/briefs/2026-11-26-questions-feedback-guard-review-fix-loop.md A docs/reviews/code-review-rubric-2026-11-26-questions-feedback-guard-review-fix-loop.md
path docs/working/briefs/2026-11-26-questions-feedback-guard-review-fix-loop.md M docs/reviews/hallucination-patterns.md
path docs/working/briefs/2026-11-26-questions-feedback-guard-review-fix-loop.md M docs/reviews/override-log.md
path docs/working/briefs/2026-11-26-questions-feedback-guard-review-fix-loop.md M docs/working/briefs/2026-11-26-questions-feedback-guard-review-fix-loop.md
path docs/working/briefs/2026-11-26-questions-feedback-guard-review-fix-loop.md A docs/working/research-2026-11-26-questions-feedback-guard-review-fix-loop.md
path docs/working/briefs/2026-11-26-questions-feedback-guard-review-fix-loop.md M guides/bare-host-hook-wiring.md
path docs/working/briefs/2026-11-26-questions-feedback-guard-review-fix-loop.md M guides/harness-feedback.md
path docs/working/briefs/2026-11-26-questions-feedback-guard-review-fix-loop.md M hooks/guard-trusted-writes.py
path docs/working/briefs/2026-11-26-questions-feedback-guard-review-fix-loop.md M scripts/harness-feedback.py
path docs/working/briefs/2026-11-26-questions-feedback-guard-review-fix-loop.md M scripts/lite-review.py
path docs/working/briefs/2026-11-26-questions-feedback-guard-review-fix-loop.md M scripts/questions.sh
path docs/working/briefs/2026-11-26-questions-feedback-guard-review-fix-loop.md M test/hooks/guard-trusted-writes.bats
path docs/working/briefs/2026-11-26-questions-feedback-guard-review-fix-loop.md M test/lite-review-fix-drift-prompt.bats
path docs/working/briefs/2026-11-26-questions-feedback-guard-review-fix-loop.md M test/questions-doc.bats
path docs/working/briefs/2026-11-26-questions-feedback-guard-review-fix-loop.md M test/scripts/harness-feedback.bats
rubric docs/working/briefs/2026-11-26-questions-feedback-guard-review-fix-loop.md: clean docs/reviews/code-review-rubric-2026-11-26-questions-feedback-guard-review-fix-loop.md: 6 red and 51 amber rows, none open
```

The loop's handoff note, as `--marker` printed it (its words):

```
> Sent back because the branch conflicted with main. This dispatch merged main in (89a23152).
> The one conflict was the override log (docs/reviews/override-log.md, the table of review findings declined or deferred).
> Both sides had added rows at its end, and every row from both sides was kept.
> Main's new commits touch none of the three units' files. The code diff against main is byte-identical to the one the final review pass read.
> So no fourth review pass ran: the review-fix loop (review, fix, re-review) already stopped at its three-pass cap, which the earlier marker said.
>
> Health check: exit 1, on one case of 2,613, test/scripts/board.bats case 250 (a symlink at the worktree's .git refuses).
> That suite belongs to the cross-project board, which this branch does not change.
> The case passed 3 of 3 runs on its own; the full run went while the machine's load average was about 23. Read it as a load flake, not this branch.
> The four suites the brief names pass (257 cases), the hermeticity lint passes, and --check prints ok with the rubric clean.
>
> Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>
> Claude-Session: https://claude.ai/code/session_01LnnDaHhQFu3wENNe6RRJtt
```

- **Blocks:** nothing.
- **Interim:** the branch waits at b63d515e.
- **If the answer differs:** nothing is redone.

### Q-391 · blocked-2026-11-26-dev-cycle-one-decision-entries-1
**Needs:** you: judgment · **Opened:** 2026-12-01 · **Status:** OPEN

Brief 2026-11-26-dev-cycle-one-decision-entries's build loop asks: how should the dev-cycle skill handle a loop's tentative pick (a judgment call a loop made on its own and asked about), now that the review of exactly that part has gone past its cap?

**If you say no:** the branch stays unmerged and the brief stays open with one dispatch of four left; merge entries keep letting your [1] "merge" also accept a loop's pick, two decisions in one entry, as Q-389 did.

- **Why it's yours:** the review-fix loop's cap (three iterations, `workflows/review-fix-loop.md`) says that past it only you decide whether to keep going; this loop ran five.
- **What the branch is:** the dev-cycle skill files one decision per owner entry, puts the options table above quoted material, and three one-sentence riders (the In flight item "No bundled owner entries", from your feedback on Q-376). All of that settled by review pass 2. One part did not: a separate entry for a loop's pick, plus a roadmap item steps 3, 6, 7 and 8 of the skill must route once you answer. Passes 2 to 5 each found a new way your answer could be lost or acted on wrongly there. No pass found a blocking (red) issue; the last fixes (d07ed883) are unreviewed.
- **The loop's pick is [2]**, because four passes of new gaps in one mechanism is the cap's own sign of a wrong approach. Tiebreaker: [2] spends the least of your attention and the fewest further passes.
- **My read: [2].** A pick you overrule in one line matches how the rest of the skill treats small bundled items, and the cut is about ten lines.

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] one more pass** | Keep the pick entry and reader as built; run the final full review (three fact-check runs), then a merge entry | nothing now; about 1M tokens and the last dispatch | the final pass may find yet another gap, and the branch stops for good |
| **[2] the pick is a default** | Drop the pick entry and its reader: the loop's pick stands, named in the record and the final message; one line from you in session overrules it | one dispatch to cut about ten lines and re-review, then a merge entry | a pick that needs you shows only in a final message |
| **[3] split it out** | Land the rest with [2]'s wording now; file the full pick entry and reader as its own brief | as [2], plus a later unit to review | two units to follow; the reader may churn the same way there |

- **Read:** the rubric with the loop's escalation summary, `git show 7696642fb339:docs/reviews/code-review-rubric-2026-12-01-feat-dev-cycle-one-decision-entries.md`; the design history, `git show 7696642fb339:docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md`, section "Who reads the answer"; the brief `docs/working/briefs/2026-11-26-dev-cycle-one-decision-entries.md`.
- **Blocks:** the In flight item "No bundled owner entries", and the shell-parking rule (Now), which rides with the next change to the dev-cycle skill.
- **Interim:** the branch waits at 7696642f; nothing on main changes.
- **If the answer differs:** with [2] or [3] the next dispatch rewrites step 7's pick text, drops the step 3, 6 and 8 exceptions and their test pins, and restarts the review count.

The loop's question, as `--marker` printed it (its words; "criterion 6" is the brief's acceptance criterion on picks):

```
> How should the dev-cycle skill handle a build loop's tentative pick, now that this branch's review loop has hit its cap on exactly that part?
>
> Background in plain words. This branch makes the dev cycle file one decision per owner entry (brief docs/working/briefs/2026-11-26-dev-cycle-one-decision-entries.md).
> One part of it, criterion 6, is about a "tentative pick": when a build loop finishes but made a judgment call on its own and asked about it, today's merge entry lets your [1] "merge" also accept that call, which is two decisions in one entry.
> The branch replaces that with a separate entry for the pick, plus a roadmap item that steps 3, 6, 7 and 8 of the skill must all route correctly once you answer.
> The rest of the branch (the one-decision rule, answer-on-one-screen order, the no-signal rule, the three small riders) settled by review pass 2.
> The pick reader did not: every review pass from 2 to 5 found a new path where your answer could be lost or acted on wrongly (step 6 closing it early, options past [3], step 3 or step 8 acting on it, how the item is retitled).
> Each was fixed (latest fix d07ed883, not yet reviewed), but the review-fix loop's hard cap is 3 iterations (workflows/review-fix-loop.md) and this loop ran 5, so the rules require your decision before any more review or fixes.
> No review pass ever found a red (blocking) issue. Tests, the migrations check and the hermeticity lint pass at the branch tip.
> Rubric with the escalation summary: docs/reviews/code-review-rubric-2026-12-01-feat-dev-cycle-one-decision-entries.md. Design history: docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md, "Who reads the answer".
>
> My tentative pick is [2]: four passes of new gaps in one mechanism is the cap's own sign of a wrong approach, and a default you can overrule in one line is how the same rule already treats other bundled items.
> Tiebreaker: [2] spends the least of your attention and the fewest further review passes.
>
> | Option | What it means | Cost to you | If it's wrong |
> |---|---|---|---|
> | [1] One more pass | Keep the pick entry and reader as built; run the final full review (three fact-check runs), then send for your merge review | About 1M tokens and the last dispatch; nothing from you now | The final pass may find yet another gap, and the branch stops again |
> | [2] Pick is a default | Drop the pick entry and its reader: the loop's pick stands, named on the record and in the final message; one line from you in session overrules it | One dispatch to cut about 10 lines and re-review | A pick that needs you shows only in a final message |
> | [3] Split it out | Land everything else now with step 7 reduced to [2]'s wording, and file the full pick entry and reader as its own brief | As [2], plus a later unit to review | Two units to follow instead of one; the reader may hit the same churn there |
>
> If you answer [2] or [3], the next dispatch rewrites step 7's pick sentence and outcome bullet, drops the step 3, 6 and 8 exceptions and their pins, and re-runs the review from a fresh loop counter.
```

### Q-392 · image-lag
**Needs:** you: terminal · **Opened:** 2026-12-01 · **Status:** OPEN

Install the release that carries the two changes you approved tonight: build loops review with the code-review skill on every pass (Q-390), and the Android egress profile's wording fixes (Q-388).

**If you say no:** sessions keep running the image built from main 26824ebe (the release you installed for Q-374). Loops keep being told to use the code-review skill on every pass only by a line in each brief, and the gate does not print a rubric's `Fact-check runs` line. Nothing else waits on it.

- **Why it's yours:** the release runs on your host machine, not in a sandbox session.
- **C (the image's commit):** 26824ebefe9a97d955463af51f3679e9bf19b188 · **M (main):** d4dd1fc2a343ccedf63af35951adfb01062ee4bf
- **Merged without your review:**
  - 6453f6e3 "Merge branch 'docs/review-loop-cap-research' (build-loop self-merge)": one research doc under `docs/` (why every review-fix loop ended at its cap) and its brief's status line. The image carries none of `docs/`.
  - 1205b9fa "Merge branch 'docs/main-checkout-leftover-recovery' (build-loop self-merge)": one research doc under `docs/` (how the cycle can recover when the main checkout holds stray tracked edits) and its brief's status line.
- **What changes for you:**
  - 023cc81e "Merge branch 'feat/code-review-every-pass' (build-loop approved merge)": every build loop's prompt says each review pass is a run of the code-review skill (`--loop-pass` on every pass but the last, which makes three fact-check runs); the rubric format gains a `Fact-check runs: 1, 1, 3` line, which the gate prints, advisory, in merge entries; pr-prep step 3a says the same of the first pass. This changes the gate's own code (`scripts/build-loop.sh`, `scripts/lib/`), so it is what makes the image count as behind.
  - b0570f92 "Merge branch 'fix/egress-android-review-fix-loop' (build-loop approved merge)": comment lines only in `devcontainer-config/egress/android.txt` (no allowed host changes) and wording in two guides. Because the profile's file changes, the install re-blesses it: see the first ask below.
- **Routine merges:** 12 (cycle lands, records only).
- **Full list:** `git -c log.showSignature=false log --first-parent --format='%h %s' 26824ebefe9a97d955463af51f3679e9bf19b188..d4dd1fc2a343ccedf63af35951adfb01062ee4bf`
- **Paths changed outside `docs/`:** `devcontainer-config/egress/android.txt`, `guides/cc-isolated-usage.md`, `guides/validation-gates.md`, `scripts/build-loop.sh`, `scripts/lib/landings.sh`, `scripts/lib/rubric-check.sh`, `skills/code-review/references/rubric.md`, `test/cc-isolated-functions.bats`, `test/lib/build-loop-fixtures.bash`, `test/scripts/build-loop-check.bats`, `test/scripts/build-loop-dispatch.bats`, `test/scripts/build-loop-orchestrator.bats`, `test/scripts/dev-cycle-landings.bats`, `test/skills/code-review-factcheck-replication.bats`, `test/skills/code-review-format-contract.bats`, `test/skills/code-review/rubric-current-format.md`, `workflows/pr-prep.md` (and 22 under `docs/`, which the image does not carry).
- **Not in this paste:** Q-389's branch (questions script, feedback script, write guard), which you approved too. The gate refused its merge for a conflict with main in `docs/reviews/override-log.md` (Q-390's branch, merged first, also adds rows there). Its loop merged main in, and its new tip, with the same code, is asked in Q-394. You can install now and again after that.

**Also at this release:** these are the watches' own asks, not checked as the paste is.
- Ask: right after the install and before any probe, send back three lines: the bless output's `Verified live:` and `Next:` lines and the `Blessed config` line of `cc-isolated --list`. To catch the first two, add ` 2>&1 | tee "$TMPDIR/install.log"` after the paste's closing quote, then run `grep -E 'Verified live:|^Next:' "$TMPDIR/install.log"` and `cc-isolated --list 2>&1 | grep -i 'blessed config'`. This release changes a file under `devcontainer-config/`, so the install re-blesses and the ask applies. (for watch Q-167, which waits for proof that a bless reads as a review, not a test)
- Ask: on the host, outside any container, run `b=$(mktemp); probe() { r=$(curl -sS -m 10 -o "$b" -w '%{http_code}' "$@" 2>&1); t=$(grep -o -i -m1 '<title>[^<]*' "$b" | head -c 50); echo "$r $t"; }; for tgt in plugins-artifacts.gradle.org plugins.gradle.org registry.npmjs.org repo.maven.apache.org www.cloudflare.com; do printf '%-30s fronted=[%s] direct=[%s]\n' "$tgt" "$(probe -H "Host: $tgt" https://plugins-artifacts.gradle.org/)" "$(probe "https://$tgt/")"; done; rm -f "$b"` and send back its five lines. (for watch Q-393, which waits to learn whether the Gradle plugin host's front end serves other sites by Host header, something the sandbox cannot test)

Run on the host, from a checkout at main's tip, then start a new sandbox session:

```
sh -c 'n=0; if cd "/home/magfrump/claude-workflows"; then n=1; fi; if h="$(git rev-parse HEAD)" && test "$h" = "$(git rev-parse refs/heads/main)"; then n=$((n+1)); else echo "release refused: this checkout is not at the tip of main"; fi; for p in scripts/build-loop.sh scripts/d6.sh scripts/dev-cycle.sh scripts/questions.sh scripts/lib/ skills/dev-cycle/ devcontainer-config/install.sh; do if g="$(git rev-parse "HEAD:$p")" && test "$g" = "$(git rev-parse "d4dd1fc2a343ccedf63af35951adfb01062ee4bf:$p")"; then n=$((n+1)); else echo "release refused: $p changed after M: run the dev cycle for a new paste"; fi; done; case "$n" in 9) ./devcontainer-config/install.sh;; *) echo "release refused: $n of 9 checks passed"; false;; esac'
```

- **Blocks:** nothing.
- **Interim:** the image's gate (main 26824ebe) runs; what it lacks is the code-review-every-pass prompt line and the rubric line's report.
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

