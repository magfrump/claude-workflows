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
| [Q-404](#q-404--merge-2026-12-01-auto-send-back-skips-cap-gate-9f9bf2872420) | you: judgment | Merge the review-fix loop rule (reworked after your Q-400 answer) that lets a branch sent back at its revie... | 2026-12-02 |
| [Q-405](#q-405--merge-2026-12-02-log-row-62-size-cap-exclusions-1579955d57c7) | you: judgment | Merge the dated amendment to decision-log row 62 (the ~400-line cap on a review unit) that records the size... | 2026-12-02 |
| [Q-406](#q-406--merge-2026-12-02-live-verify-hook-wording-fixes-400c1bada384) | you: judgment | Merge the five wording fixes to the live-verify hook (the commit hook that refuses an enforcement-file chan... | 2026-12-02 |
| [Q-407](#q-407--log-row-031-trigger-4-accept-full-pass) | you: judgment | Add a decision-log row saying decision 031's fourth revisit trigger is answered "accept the full-pass cost"... | 2026-12-02 |
| [Q-408](#q-408--merge-gate-2026-12-02-dev-cycle-fact-check-runs-and-shell-parking-4da9259b0d12) | you: judgment | Merge three wording updates to the dev-cycle skill (how to word the gate's `Fact-check runs:` line, where t... | 2026-12-02 |
| [Q-350](#q-350--threat-model-walkthrough-2026-q4) | you: walkthrough | Walk through the risks you accepted in the build-loop design (about 20 minutes) and say for each: keep, tig... | 2026-11-20 |
| [Q-392](#q-392--image-lag) | you: terminal | Install the release that carries the nine changes you approved: build loops review with the code-review ski... | 2026-12-01 |
<!-- index:end -->

## Open

### Q-408 · merge-gate-2026-12-02-dev-cycle-fact-check-runs-and-shell-parking-4da9259b0d12
**Needs:** you: judgment · **Opened:** 2026-12-02 · **Status:** OPEN

Merge three wording updates to the dev-cycle skill (how to word the gate's `Fact-check runs:` line, where the cycle's shell waits during an iteration, and what the final land does with uncommitted edits), with the loop's pick of `.worktrees` as the shell's waiting place?

**If you say no:** the skill keeps the old wording; the cycle keeps parking its shell by hand, as it has since 2026-11-26.

The loop made one tentative pick: the shell waits in `.worktrees` itself ([1] below) rather than in a separate "park" worktree ([4]). Its reasoning, from the marker:

Tentative pick, for the cycle to file: where the dev cycle's own shell waits during an iteration.

The merged rule parks it in .worktrees (WTB, where every worktree lives) and runs each command that enters a checkout in a subshell, so no build loop starts in a worktree the cycle later deletes.
Review found a cost: a loop command that forgets its own "cd" then runs git in the main checkout, on main, with no gate.
The digest's main-log lists a stray commit on main, but a checkout, reset or stash there goes unseen.
A detached "park" worktree that lives all session avoids most of that: a stray commit, checkout or reset lands in the park worktree.
The pick keeps .worktrees: the brief asked for it, four of four loops since the hand practice lost no call, and the risk needs an honest slip.
Decision record: "Design choices" in docs/working/research-2026-12-02-dev-cycle-fact-check-runs-and-shell-parking.md.

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| [1] .worktrees itself (pick) | as merged: a bare `cd WTB` | nothing | a loop that forgets its cd commits on main or moves the main checkout unseen |
| [2] a detached park worktree | one session-lived worktree under .worktrees, made at step 0.3 | none; a few skill lines, one removal at session end | that removal can cost a loop one Bash call |

Riders for later units (in the research doc's "For the dev cycle"): scripts/d6.sh's header still quotes the old unwrapped call; step 7 does not say to quote the "restored PATH" lines --merge prints.

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] merge** | The gate merges it, with the `.worktrees` pick | reading the skill diff | a loop that forgets its `cd` can move the main checkout unseen |
| **[2] drop** | The brief closes; the skill stays as it is | none | the skill keeps saying nothing on the `Fact-check runs:` line |
| **[3] changes needed** | Your note goes back to the loop (dispatch 2 of 4) | one line naming the change | another loop run and a new entry |
| **[4] merge with a park worktree** | Like [3]: the loop switches to one session-lived detached worktree as the shell's place | none now | a few more skill lines, and its removal at session end can cost a loop one call |

- **Why it's yours:** the branch changes `skills/dev-cycle/SKILL.md`, gate code (the instructions this cycle runs by), so self-merge refuses it.
- **What an attacker would want here:** text from outside (a repo file, a marker body) that steers the cycle's shell or a loop's command into the main checkout; the [1]/[4] choice is how much a slipped `cd` can touch there.
- **How it was reviewed:** the committed rubric `docs/reviews/code-review-rubric-2026-12-02-feat-dev-cycle-fact-check-runs-and-shell-parking.md`, 0 red and 12 amber rows, none open. The loop's own account: three `/code-review` runs (fact-check runs 1, 3 and 1); no pass was fully clean, and the last doc-only fix (in the research doc, c7fda8cf) was not re-reviewed. Tests: the orchestrator suite 62 ok, other suites that read the skill 194 ok, health check passed.
- **Note on the paths:** `skills/dev-cycle/SKILL.md` is gate code and an instruction file; `test/scripts/build-loop-orchestrator.bats` pins its wording, and the loop added pins that fail on the old skill.
- **Riders the loop left for later units:** `scripts/d6.sh`'s header still quotes the old unwrapped `cd CHECKOUT && bash …` call; step 7 does not yet say to quote the `restored PATH` lines `--merge` prints.
- **Read:** `git diff main...4da9259b0d12283cf0fcee0a98a4b74d0cbe2fc4 -- skills/dev-cycle/SKILL.md`; the research doc's "Design choices", `git show 4da9259b:docs/working/research-2026-12-02-dev-cycle-fact-check-runs-and-shell-parking.md`.

TIP: 4da9259b0d12283cf0fcee0a98a4b74d0cbe2fc4

`--check`'s lines:

```
ok docs/working/briefs/2026-12-02-dev-cycle-fact-check-runs-and-shell-parking.md 4da9259b0d12283cf0fcee0a98a4b74d0cbe2fc4 8311bc778af79e0ffaefb08f32475ec3a8fada86
path docs/working/briefs/2026-12-02-dev-cycle-fact-check-runs-and-shell-parking.md A docs/reviews/code-review-rubric-2026-12-02-feat-dev-cycle-fact-check-runs-and-shell-parking.md
path docs/working/briefs/2026-12-02-dev-cycle-fact-check-runs-and-shell-parking.md M docs/working/briefs/2026-12-02-dev-cycle-fact-check-runs-and-shell-parking.md
path docs/working/briefs/2026-12-02-dev-cycle-fact-check-runs-and-shell-parking.md A docs/working/research-2026-12-02-dev-cycle-fact-check-runs-and-shell-parking.md
path docs/working/briefs/2026-12-02-dev-cycle-fact-check-runs-and-shell-parking.md M skills/dev-cycle/SKILL.md
path docs/working/briefs/2026-12-02-dev-cycle-fact-check-runs-and-shell-parking.md M test/scripts/build-loop-orchestrator.bats
rubric docs/working/briefs/2026-12-02-dev-cycle-fact-check-runs-and-shell-parking.md: clean docs/reviews/code-review-rubric-2026-12-02-feat-dev-cycle-fact-check-runs-and-shell-parking.md: 0 red and 12 amber rows, none open
```

- **Blocks:** the roadmap's two In flight items for the skill wording and the shell-parking rule.
- **Interim:** the branch waits at 4da9259b; the cycle parks its shell by hand, as the branch's rule says.
- **If the answer differs:** [4] or [3] re-dispatches the loop on the same branch.

### Q-407 · log-row-031-trigger-4-accept-full-pass
**Needs:** you: judgment · **Opened:** 2026-12-02 · **Status:** OPEN

Add a decision-log row saying decision 031's fourth revisit trigger is answered "accept the full-pass cost", so the fix-drift check (one cheap model call over each review round's fixes) stays prose-only and unchanged?

**If you say no:** the trigger stays recorded as fired with no remedy chosen (log row 91); nothing that runs changes either way.

The research (self-merged at 8335858c, research doc only) found: over the ten fix batches a full pass followed, that pass found 52 problems in lines the fixes wrote. The fix diff alone held enough to report 25; 23 of those were already the kind the check looks for, and it reported none. Widening it to code behaviour would add only 2. So the gap is how well it detects, not what it is asked to look for.

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] add the row** | The cycle writes the row below into `docs/decisions/log.md`; nothing that runs changes | reading the row | a later replay showing a widened prompt catching 5 or more of the 25 reopens it |
| **[2] widen the check anyway** | A brief to widen the prompt, gated first on a replay of the ten ranges (about 0.65-0.85M tokens; constraint S7 needs a measured recall check before a review-pipeline change) | the replay's tokens | spend on a change the evidence says adds about 2 rows |
| **[3] leave it unrecorded** | Row 91 stays the last word | none | the next cycle that reads trigger 4 re-asks |

- **Why it's yours:** `docs/decisions/` is your record; the cycle only proposes rows.
- **Read:** `docs/working/research-2026-12-02-031-fix-drift-widen-or-accept.md` (the per-run table and "For the dev cycle"); decision `docs/decisions/031-review-loop-tier-and-factcheck-policy.md`.

The proposed row, as the loop wrote it:

```
Decision 031's fourth revisit trigger (the fix-drift check misses a fix-introduced defect a full pass then catches) is answered "accept the full-pass cost": the fix-drift check stays as it is, prose only. Over the ten runs a pass followed, that pass found 52 rows in the fixes' lines. A check given only the fix diff had enough to report 25 of them; 23 of those were already in the check's class and it reported none, and only 2 were behaviour rows that widening would add. The misses are in what the check detects, not in what it is asked, so widening it would not have caught them. Nothing that runs changes. Revisit if a replay of the ten ranges shows a widened prompt reporting at least 5 of the 25 diff-enough rows. Source: `docs/working/research-2026-12-02-031-fix-drift-widen-or-accept.md`.
```

- **Blocks:** nothing.
- **Interim:** no row; the check runs as it does now.
- **If the answer differs:** nothing is redone.

### Q-406 · merge-2026-12-02-live-verify-hook-wording-fixes-400c1bada384
**Needs:** you: judgment · **Opened:** 2026-12-02 · **Status:** OPEN

Merge the five wording fixes to the live-verify hook (the commit hook that refuses an enforcement-file change without a `Live-verified:` trailer) and its two guides? Comments and prose only: the hook's code is byte-for-byte unchanged.

**If you say no:** the hook's header and the guides keep five wordings the last review rated as imprecise (rubric rows A7 to A11 of that review).

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] merge** | The gate merges it; no behaviour changes | skim the header diff | one `git revert` undoes it |
| **[2] drop** | The brief closes; the old wording stays | none | the header keeps overstating its `-a` check |
| **[3] changes needed** | Your note goes back to the loop (dispatch 2 of 4) | one line naming the change | another loop run and a new entry |

- **Why it's yours:** the branch changes `hooks/live-verify-gate.sh`, gate code, so the brief is review policy.
- **How it was reviewed:** three `/code-review` passes with fact-check runs 1, 1 and 3, and the security critic every pass. The final pass had 0 red; its ambers are fixed or acknowledged in `docs/reviews/code-review-rubric-2026-12-02-live-verify-hook-wording-fixes.md`. The one the gate lists as open, A9, is a commit message that can no longer be changed (the files carry the fixed wording). Tests: 3087 ok, 0 not ok; health check passed.
- **What the review found, in the header now, not fixed here:** the hook sees `-a` (commit all unstaged changes) only with a blank or line edge on each side, so `git commit -am"msg"`, `git commit "-a"` and `git commit -a;` commit unstaged gated changes unseen. Your Q-379 [1] (leave the hook's known gaps, name them, and watch with the after-the-fact trailer scan) covers this, so nothing is filed; say so in your answer if you want the pattern fixed instead.
- **Read:** `git diff main...400c1bada3840d6c793fddd1114a712a0f05b3b0 -- hooks guides`; the research doc `git show 400c1bad:docs/working/research-2026-12-02-live-verify-hook-wording-fixes.md` ("For the dev cycle").

TIP: 400c1bada3840d6c793fddd1114a712a0f05b3b0

`--check`'s lines:

```
ok docs/working/briefs/2026-12-02-live-verify-hook-wording-fixes.md 400c1bada3840d6c793fddd1114a712a0f05b3b0 915b32fafb4af2497bc206cc5c45a84c632ddc3d
path docs/working/briefs/2026-12-02-live-verify-hook-wording-fixes.md A docs/reviews/code-fact-check-report-live-verify-wording-final-r1.md
path docs/working/briefs/2026-12-02-live-verify-hook-wording-fixes.md A docs/reviews/code-fact-check-report-live-verify-wording-final-r2.md
path docs/working/briefs/2026-12-02-live-verify-hook-wording-fixes.md A docs/reviews/code-fact-check-report-live-verify-wording-final-r3.md
path docs/working/briefs/2026-12-02-live-verify-hook-wording-fixes.md A docs/reviews/code-fact-check-report-live-verify-wording-final.md
path docs/working/briefs/2026-12-02-live-verify-hook-wording-fixes.md A docs/reviews/code-fact-check-report-live-verify-wording-pass1.md
path docs/working/briefs/2026-12-02-live-verify-hook-wording-fixes.md A docs/reviews/code-fact-check-report-live-verify-wording-pass2.md
path docs/working/briefs/2026-12-02-live-verify-hook-wording-fixes.md A docs/reviews/code-review-rubric-2026-12-02-live-verify-hook-wording-fixes.md
path docs/working/briefs/2026-12-02-live-verify-hook-wording-fixes.md A docs/reviews/security-review-2026-12-02-live-verify-wording-final.md
path docs/working/briefs/2026-12-02-live-verify-hook-wording-fixes.md A docs/reviews/security-review-2026-12-02-live-verify-wording-pass1.md
path docs/working/briefs/2026-12-02-live-verify-hook-wording-fixes.md A docs/reviews/security-review-2026-12-02-live-verify-wording-pass2.md
path docs/working/briefs/2026-12-02-live-verify-hook-wording-fixes.md M docs/working/briefs/2026-12-02-live-verify-hook-wording-fixes.md
path docs/working/briefs/2026-12-02-live-verify-hook-wording-fixes.md M docs/working/research-2026-12-01-live-verify-hook-says-what-it-sees.md
path docs/working/briefs/2026-12-02-live-verify-hook-wording-fixes.md A docs/working/research-2026-12-02-live-verify-hook-wording-fixes.md
path docs/working/briefs/2026-12-02-live-verify-hook-wording-fixes.md M guides/cc-isolated-usage.md
path docs/working/briefs/2026-12-02-live-verify-hook-wording-fixes.md M guides/devcontainer-setup.md
path docs/working/briefs/2026-12-02-live-verify-hook-wording-fixes.md M hooks/live-verify-gate.sh
rubric docs/working/briefs/2026-12-02-live-verify-hook-wording-fixes.md: open docs/reviews/code-review-rubric-2026-12-02-live-verify-hook-wording-fixes.md A9 amber: Acknowledged. Author note: immutable history; the files and 33521bc3's message carry the fixed wording
```

- **Blocks:** nothing.
- **Interim:** the branch waits at 400c1bad.
- **If the answer differs:** nothing is redone.

### Q-405 · merge-2026-12-02-log-row-62-size-cap-exclusions-1579955d57c7
**Needs:** you: judgment · **Opened:** 2026-12-02 · **Status:** OPEN

Merge the dated amendment to decision-log row 62 (the ~400-line cap on a review unit) that records the size-cap exclusions you approved in Q-403? The one added sentence block is quoted below, as it would land.

**If you say no:** row 62 keeps saying the cap counts everything outside `docs/`, though pr-prep step 1a, since a9d02873, leaves `runs/` and `test/skills/*/output/` out.

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] merge** | The gate merges it; records only, nothing that runs changes | reading the amendment below | one `git revert` undoes it |
| **[2] drop** | The brief closes; row 62 stays as it is | none | the record keeps describing a count that no longer runs |
| **[3] changes needed** | Your note goes back to the loop (dispatch 2 of 4) | one line naming the change | another loop run and a new entry |

- **Why it's yours:** `docs/decisions/` holds your records; the self-merge floor refuses these paths, so a merge needs your word.
- **How it was reviewed:** docs only: no rubric expected. The loop ran five `/code-review` fact-check passes; the last two (a loop pass and a final pass of three fact-check runs) found nothing, 0 red and 0 amber. Its review files stayed in its scratch directory.
- **Also from the loop, yours to decide, not in this branch:** row 62's headline still says "counted outside `docs/`" (the brief kept it; the amendment qualifies it); and its older amendment of 2026-10-15 says "past 800 the loop stops until the user answers a waiver entry", while `workflows/review-fix-loop.md` now has /away loops split first, so that sentence may need its own amendment.
- **Read:** `git diff main...1579955d57c70ce3eca8f81789f9a3fa3a436ba7 -- docs/decisions/`; the research doc `git show 1579955d:docs/working/research-2026-12-02-log-row-62-size-cap-exclusions.md` ("For the dev cycle").

The amendment, appended to row 62's third column:

```
**Amended 2026-12-02 (Q-376 line B1, Q-403 [1]):** generated report output and review-run data do not count toward the cap either: `test/skills/*/output/` (the skill-eval reports, stamps and transcripts the eval runner writes) and `runs/` (review-arm and cross-model run data, the run scripts, probes and fixtures there included, which review still reads). The owner's Q-376 line B1 answer ("I'd lean toward reports not counting toward cap size") was carried out by the size-cap unit merged at a9d02873 on Q-403 [1]. The in-loop ~800 re-check re-runs the same count, so it leaves them out too. `workflows/pr-prep.md` step 1a is the one place the rule's test and its count command are stated, and it governs if this row's list of directories ever differs from it.
```

TIP: 1579955d57c70ce3eca8f81789f9a3fa3a436ba7

`--check`'s lines:

```
ok docs/working/briefs/2026-12-02-log-row-62-size-cap-exclusions.md 1579955d57c70ce3eca8f81789f9a3fa3a436ba7 01c0a1dfb5cbe18c94d23cdee1abd82625183f71
path docs/working/briefs/2026-12-02-log-row-62-size-cap-exclusions.md M docs/decisions/log.md
path docs/working/briefs/2026-12-02-log-row-62-size-cap-exclusions.md M docs/working/briefs/2026-12-02-log-row-62-size-cap-exclusions.md
path docs/working/briefs/2026-12-02-log-row-62-size-cap-exclusions.md A docs/working/research-2026-12-02-log-row-62-size-cap-exclusions.md
rubric docs/working/briefs/2026-12-02-log-row-62-size-cap-exclusions.md: none: docs/log-row-62-size-cap-exclusions changes only docs/, so no rubric is needed
```

The loop's marker body is its summary; it asks no question and makes no tentative pick.

- **Blocks:** nothing.
- **Interim:** the branch waits at 1579955d; row 62 stays as it is.
- **If the answer differs:** nothing is redone.

### Q-404 · merge-2026-12-01-auto-send-back-skips-cap-gate-9f9bf2872420
**Needs:** you: judgment · **Opened:** 2026-12-02 · **Status:** OPEN

Merge the review-fix loop rule (reworked after your Q-400 answer) that lets a branch sent back at its review limit skip the cap decision when its code is unchanged?

**If you say no:** a branch the gate sends back only to merge main in, once its loop has used its review passes, still has to write a cap decision first, and in away mode can file a question for you, though nothing it reviewed changed.

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] merge** | The gate merges it. The exemption counts only for a loop whose final pass closed clean (the loop's pick) | a few minutes with the diff | send-backs of loops that shipped with open amber rows still meet the cap decision; one `git revert` undoes it |
| **[2] drop** | The brief closes; the branch stays as reference | none | the cap decision keeps meeting every send-back at the cap |
| **[3] changes needed** | Your note goes back to the loop (dispatch 3 of 4) | one line | another loop run and a new entry |
| **[4] merge with the rubric's `Commit:` stamp also counted** | The loop adds that one check, so any ready branch's last reviewed commit counts, open ambers or not; then a new merge entry | one more merge answer | a stamp from an earlier pass could exempt fixes no pass reviewed |

- **What changed since Q-400:** your note ("run another review/fix round, if issues seem likely to remain, include them in the question") ran as a fourth review pass, one past the usual three. It found no red and four amber rows, all fixed: the exemption is recorded only once the tests pass; a refused send-back's merge commit stands and that pass does not count; the rule names `--merge` as well as `--check`; the record commit uses `git commit --allow-empty --only`. The two rows you named (A10, A13) are fixed too.
- **What may remain (the loop's own list):** no review pass read those four fixes, since the extra round was used up (the fix-drift check, `scripts/lite-review.py`, flagged one sentence and the loop judged it a misreading); the size is +108/-1 outside `docs/`, 90 lines of it the test that runs the check block, against the brief's "a few lines"; rubric row A1 is the [1]/[4] question above, which Q-400's answer left open.
- **How it was reviewed:** the committed rubric `docs/reviews/code-review-rubric-2026-12-02-fix-auto-send-back-skips-cap-gate.md`, with row A1 open (amber; the [1]/[4] question); the earlier rubric `docs/reviews/code-review-rubric-2026-12-01-fix-auto-send-back-skips-cap-gate.md` is superseded by it.
- **Why it's yours:** it changes `workflows/`, which your settings put on the never-self-merge line.
- **How [4] is acted on:** [4] changes the branch, so the cycle reads it like [3] with that change as the note.
- **Read:** `git diff main...9f9bf2872420dd628d35836dcf4faaab43f824a1 -- workflows test`; the research doc `git show 9f9bf287:docs/working/research-2026-12-01-auto-send-back-skips-cap-gate.md` ("Review iteration 4"); the rubric above.

TIP: 9f9bf2872420dd628d35836dcf4faaab43f824a1

`--check`'s lines (its 22 `path` lines under `docs/reviews/` are the loop's review files, counted here, not listed):

```
ok docs/working/briefs/2026-12-01-auto-send-back-skips-cap-gate.md 9f9bf2872420dd628d35836dcf4faaab43f824a1 a26e3d3bd1461e5e47a4193ac14b018e3c526b71
path docs/working/briefs/2026-12-01-auto-send-back-skips-cap-gate.md M docs/working/briefs/2026-12-01-auto-send-back-skips-cap-gate.md
path docs/working/briefs/2026-12-01-auto-send-back-skips-cap-gate.md A docs/working/research-2026-12-01-auto-send-back-skips-cap-gate.md
path docs/working/briefs/2026-12-01-auto-send-back-skips-cap-gate.md M test/skills/review-fix-discipline.bats
path docs/working/briefs/2026-12-01-auto-send-back-skips-cap-gate.md M workflows/review-fix-loop.md
rubric docs/working/briefs/2026-12-01-auto-send-back-skips-cap-gate.md: superseded docs/reviews/code-review-rubric-2026-12-01-fix-auto-send-back-skips-cap-gate.md by docs/reviews/code-review-rubric-2026-12-02-fix-auto-send-back-skips-cap-gate.md (not read)
rubric docs/working/briefs/2026-12-01-auto-send-back-skips-cap-gate.md: open docs/reviews/code-review-rubric-2026-12-02-fix-auto-send-back-skips-cap-gate.md A1 amber: 🟡 Open
```

The loop's tentative pick, from its marker (its words; its [1] and [2] are this entry's [1] and [4]):

```
> Should the rubric's `Commit:` line, the commit the last review pass read, also count when the loop's final pass was not clean?
> The loop's pick is [1]. Tiebreaker: [1] fails closed, so the gate refuses when unsure (constraint H2 in docs/constraints.md).
```

- **Blocks:** nothing on the roadmap (it closes the Now item "close the auto send-back exemption's two open rows", whose A10 and A13 this branch fixed).
- **Interim:** the branch waits at 9f9bf287; send-backs at the cap meet the cap decision as today.
- **If the answer differs:** nothing is redone.

### Q-392 · image-lag
**Needs:** you: terminal · **Opened:** 2026-12-01 · **Status:** OPEN

Install the release that carries the nine changes you approved: build loops review with the code-review skill on every pass (Q-390), the Android egress profile's wording fixes (Q-388), the questions-script, feedback-script and write-guard fixes (Q-394), the review-fix discipline (Q-395), the land that carries or restores safe stray edits (Q-396), the gate's union merge of the override log (Q-402), pr-prep's size cap leaving generated output out (Q-403), the live-verify hook's comments (Q-401) and one decision per owner entry in the dev-cycle skill (Q-399).

**If you say no:** sessions keep running the image built from main 26824ebe (the release you installed for Q-374). Loops keep being told to use the code-review skill on every pass only by a line in each brief, the gate does not print a rubric's `Fact-check runs` line, any tracked edit left in the main checkout keeps stopping every land and merge until someone clears it at a terminal, and an approved branch that conflicts with main only in `docs/reviews/override-log.md` keeps going back to its loop. Nothing else waits on it.

- **Why it's yours:** the release runs on your host machine, not in a sandbox session.
- **C (the image's commit):** 26824ebefe9a97d955463af51f3679e9bf19b188 · **M (main):** d1e69205ed2087e7bc30f2074c496989ead0f504
- **Merged without your review:**
  - 6453f6e3 "Merge branch 'docs/review-loop-cap-research' (build-loop self-merge)": one research doc under `docs/` (why every review-fix loop ended at its cap) and its brief's status line. The image carries none of `docs/`.
  - 1205b9fa "Merge branch 'docs/main-checkout-leftover-recovery' (build-loop self-merge)": one research doc under `docs/` (how the cycle can recover when the main checkout holds stray tracked edits) and its brief's status line.
  - 1212ceed "Merge branch 'docs/gate-merge-union-review-logs' (build-loop self-merge)": one research doc under `docs/` (what the gate's merge would need to union-merge the append-only review logs) and its brief's status line.
- **What changes for you:**
  - 023cc81e "Merge branch 'feat/code-review-every-pass' (build-loop approved merge)": every build loop's prompt says each review pass is a run of the code-review skill (`--loop-pass` on every pass but the last, which makes three fact-check runs); the rubric format gains a `Fact-check runs: 1, 1, 3` line, which the gate prints, advisory, in merge entries; pr-prep step 3a says the same of the first pass. This changes the gate's own code (`scripts/build-loop.sh`, `scripts/lib/`), so it is what makes the image count as behind.
  - b0570f92 "Merge branch 'fix/egress-android-review-fix-loop' (build-loop approved merge)": comment lines only in `devcontainer-config/egress/android.txt` (no allowed host changes) and wording in two guides. Because the profile's file changes, the install re-blesses it: see the first ask below.
  - 77aafe9a "Merge branch 'fix/questions-feedback-guard-review-fix-loop' (build-loop approved merge)": `questions.sh migrate` no longer splits an entry at a heading inside a code fence, and `check` warns where it refused; the write guard gives the right reason for `..` paths; the feedback script's `rename` hint works outside the checkout's top directory. This changes `scripts/questions.sh`, gate code.
  - 9a268937 "Merge branch 'feat/review-fix-discipline' (build-loop approved merge)": review loops fix only what a finding names; a finding about a loop's own records no longer blocks; one exit rule, with the pass count carried across dispatches. Skill and workflow text only (`skills/code-review/`, `workflows/`).
  - eb75f60e "Merge branch 'feat/land-carries-safe-edits' (build-loop approved merge)": the land (`build-loop.sh --merge` and `--land-cycle`) carries tracked edits in the main checkout at paths the merge leaves alone, restores one at a changed path only when git already holds those exact bytes (printing `restored PATH`), and refuses anything else, naming each path; `d6.sh` refuses to run `questions.sh` and `dev-cycle.sh` from the main checkout. Gate code (`scripts/build-loop.sh`, `scripts/d6.sh`).
  - f6571bd0 "Merge branch 'feat/gate-merge-union-override-log' (build-loop approved merge)": when an approved branch conflicts with main only in `docs/reviews/override-log.md` and each side only added lines, the gate's merge unions the two sides instead of refusing. Gate code (`scripts/build-loop.sh`).
  - a9d02873 "Merge branch 'docs/size-cap-excludes-generated-output' (build-loop approved merge)": pr-prep's ~400-line size cap no longer counts `runs/` or `test/skills/*/output/`. Workflow and guide text, and one new test.
  - ffb176ce "Merge branch 'docs/live-verify-hook-says-what-it-sees' (build-loop approved merge)": comment lines only in `hooks/live-verify-gate.sh`, and two guides: which commits the hook sees and which it misses. No behaviour change.
  - e4977f85 "Merge branch 'feat/dev-cycle-one-decision-entries' (build-loop approved merge)": the dev-cycle skill files one decision per owner entry, puts the options table above quoted material, and offers a loop's alternative as "[4] merge with ALT". Gate code by the lib's list (`skills/dev-cycle/`).
  - fa6b1e6e "Merge branch 'docs/decision-records-match-what-runs' (build-loop approved merge)": the decision-record amendments you approved in Q-398 (decision 031, decision 039, log rows 76 and 91). Records under `docs/` only, which the image does not carry.
- **Routine merges:** 33 (cycle lands, records only).
- **Full list:** `git -c log.showSignature=false log --first-parent --format='%h %s' 26824ebefe9a97d955463af51f3679e9bf19b188..d1e69205ed2087e7bc30f2074c496989ead0f504`
- **Paths changed outside `docs/`:** `devcontainer-config/egress/android.txt`, `guides/bare-host-hook-wiring.md`, `guides/cc-isolated-usage.md`, `guides/completion-signals.md`, `guides/devcontainer-setup.md`, `guides/harness-feedback.md`, `guides/pr-prep-quick-ref.md`, `guides/validation-gates.md`, `hooks/guard-trusted-writes.py`, `hooks/live-verify-gate.sh`, `scripts/build-loop.sh`, `scripts/d6.sh`, `scripts/harness-feedback.py`, `scripts/lib/landings.sh`, `scripts/lib/rubric-check.sh`, `scripts/lite-review.py`, `scripts/questions.sh`, `skills/code-review/SKILL.md`, `skills/code-review/references/chat-synthesis.md`, `skills/code-review/references/rubric.md`, `skills/dev-cycle/SKILL.md`, `workflows/pr-prep.md`, `workflows/review-fix-loop.md`, and 16 test files (and 128 under `docs/`, which the image does not carry).

**Also at this release:** these are the watches' own asks, not checked as the paste is.
- Ask: right after the install and before any probe, send back three lines: the bless output's `Verified live:` and `Next:` lines and the `Blessed config` line of `cc-isolated --list`. To catch the first two, add ` 2>&1 | tee "$TMPDIR/install.log"` after the paste's closing quote, then run `grep -E 'Verified live:|^Next:' "$TMPDIR/install.log"` and `cc-isolated --list 2>&1 | grep -i 'blessed config'`. This release changes files under `devcontainer-config/` and `hooks/`, so the install re-blesses and the ask applies. (for watch Q-167, which waits for proof that a bless reads as a review, not a test)
- Ask: on the host, outside any container, run `b=$(mktemp); probe() { r=$(curl -sS -m 10 -o "$b" -w '%{http_code}' "$@" 2>&1); t=$(grep -o -i -m1 '<title>[^<]*' "$b" | head -c 50); echo "$r $t"; }; for tgt in plugins-artifacts.gradle.org plugins.gradle.org registry.npmjs.org repo.maven.apache.org www.cloudflare.com; do printf '%-30s fronted=[%s] direct=[%s]\n' "$tgt" "$(probe -H "Host: $tgt" https://plugins-artifacts.gradle.org/)" "$(probe "https://$tgt/")"; done; rm -f "$b"` and send back its five lines. (for watch Q-393, which waits to learn whether the Gradle plugin host's front end serves other sites by Host header, something the sandbox cannot test)

Run on the host, from a checkout at main's tip, then start a new sandbox session:

```
sh -c 'n=0; if cd "/home/magfrump/claude-workflows"; then n=1; fi; if h="$(git rev-parse HEAD)" && test "$h" = "$(git rev-parse refs/heads/main)"; then n=$((n+1)); else echo "release refused: this checkout is not at the tip of main"; fi; for p in scripts/build-loop.sh scripts/d6.sh scripts/dev-cycle.sh scripts/questions.sh scripts/lib/ skills/dev-cycle/ devcontainer-config/install.sh; do if g="$(git rev-parse "HEAD:$p")" && test "$g" = "$(git rev-parse "d1e69205ed2087e7bc30f2074c496989ead0f504:$p")"; then n=$((n+1)); else echo "release refused: $p changed after M: run the dev cycle for a new paste"; fi; done; case "$n" in 9) ./devcontainer-config/install.sh;; *) echo "release refused: $n of 9 checks passed"; false;; esac'
```

- **Blocks:** nothing.
- **Interim:** the image's gate (main 26824ebe) runs; what it lacks is the code-review-every-pass prompt line, the rubric line's report, the land's carry-and-restore of safe stray edits, the override-log union merge and the dev-cycle skill's one-decision entries.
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

