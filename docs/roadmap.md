# Roadmap

What this repo is working on, what comes next, and why. Maintained by the `dev-cycle`
skill (`skills/dev-cycle/SKILL.md`), step 6; each cycle's record is in
`docs/working/cycles/`. Decisions waiting on the user live in
`docs/working/questions.md`, not here: this file says *what* and *in what order*, the
questions doc says *who has to decide*.

Seeded 2026-09-29 by hand; first re-checked by the dev cycle on 2026-10-02 (Next kept in the
user's order).

## Now

Built by hand, each on its own branch, or briefed this cycle (cycle 2026-10-26-0002).

- **Agent: confine-tests follow-ups** (filed 2026-11-07, step 7). Motive: the research
  merged at be12889c (`docs/working/research-2026-11-07-confine-tests-situation.md`) found
  the script refuses here (no bwrap, `unshare -rn` EPERM), has never run with a primitive,
  and has no test. First step: in briefs whose acceptance names tests, use its conditional
  wording (run `scripts/confine-tests.sh --probe`; exit 0: tests pass confined; exit 3:
  quote its first line and rely on `scripts/run-tests.sh` plus the hermeticity lint). Then
  add a `--probe` line to Q-125's live run when its paste is filed. The rest are Ideas.
  2026-11-10: the conditional wording is in all three briefs written today, Q-267 (the
  sandbox merge entry) names the `--probe` run as a step after the install, and the bats
  test is In flight. What remains here is that `--probe` run, once Q-267 merges and installs.
  The test merged at 9d6d6101 and found two defects, now In flight as their own brief. It
  also noted that `--probe` asks `bwrap` for less than a run does, so a probe can pass and
  the run then fail to start: check that in the same `--probe` run.
  The two defects are fixed (b0ebed19). Whether the `unshare` fallback should run or refuse
  is Q-272. For the first live run: confirm the script's bash starts under a real
  `unshare -rn`, and count the tests that skip as uid 0 (ten, by the loop's count), since a
  pass from that tier covers less. When a probe names `unshare`, a brief's test step also
  quotes the run's first stderr line. Two small records wait for a review merge that
  touches them anyway: decision 018 cites `scripts/confine-tests.sh:220`, a line that moved
  (the comment above it now opens "Decision 018's reference pattern"), and
  `docs/failure-patterns.md` may deserve an entry for `exec "$@"` under `sh` reading a
  dash-leading word as an option where `sh` is bash.
  2026-11-13: those two records merged with the small-records review unit (00e2e663, Done);
  what remains here is the first live `--probe` run.
  2026-11-18: the run-or-refuse question now waits on watch Q-301 (`docs/working/watching.md`), not Q-278.
  2026-12-14: Q-267's sandbox was rolled back (7caea26d, decision-log row 88), so the live `--probe` run waits on watches Q-301 and Q-161 (bwrap's return). Held.
- **Agent: a script refuses to start or merge a build whose go was taken back** (filed 2026-12-29, step 7). Motive:
  the build merged at d5579a6d states that rule in the dev cycle's instructions only, so a cycle that skips the
  check by a slip still merges (`docs/working/research-2026-12-29-later-no-stops-build.md`, "For the dev cycle" 3). First step:
  `--merge` and `--prompt` in `scripts/build-loop.sh` refuse a brief when one of its go questions reads `drop`, or
  prints a `skip` that names one; any other `skip` passes, so one malformed file stops no merge. Held by the
  build of the priority levels (In flight), which changes where a go is written: this check is built once, after it, for
  the form that build ends with, unless that build already includes it.

## In flight

- **Agent: sort ideas into priority levels, with one go for the top level** (owner request, 2026-12-29; briefed
  iteration 2026-12-30-0500): `docs/working/briefs/2026-12-29-priority-levels.md`, review: gate code. Motive: the owner
  wants to review many ideas and briefs in advance and give one go for the highest level, in place of a
  question per brief; all eleven such questions so far ended in go. Starts after the later-"no" build, whose rule it
  uses. The owner gave the go in session on 2026-12-29
  (Q-570 [1]).

- **Agent: a later "no" stops a build and its merge** (filed 2026-12-29, step 7; briefed
  iteration 2026-12-29-2121): `docs/working/briefs/2026-12-29-later-no-stops-build.md`, review:
  the skill is gate code. Motive: the review of four merges found that a [2] given after a go does
  not always stop the next run or the merge (its findings F1, F2, F5 and two rows of F9). Until it
  lands, the cycle reads the go question and the answers files' lines for it before each run and
  each self-merge, and starts and merges nothing on a "no". After it lands, two small edits to
  `docs/dev-cycle.md` are the owner's to make. The
  owner put it on hold on 2026-12-29 and gave the go in session later that day (Q-554 [1], the
  question whether to start this build).
  The build is finished (three review passes); the owner approved the merge in session (Q-571 [1]).
  Merged at d5579a6d; the next iteration moves this line to Done. The two edits to `docs/dev-cycle.md` are Q-572.

## Next

1. **Agent first-pass playtest before each `you: walkthrough`** (owner request, 2026-11-12;
   proposal `docs/thoughts/proposal-2026-11-12-agent-first-pass-playtest.md`). Motive: a
   walkthrough spends the owner's most expensive time, and its first stretch may go on
   problems an agent could have found (a launch that fails, a README step missing). The
   owner says it needs consideration, so nothing is built yet. First step: the proposal's
   step 1, measure first: classify the first reported problem of each answered
   `you: walkthrough` entry (mechanical, a finding only a person makes, or none), here and
   per project in each project's own session; under ~20% mechanical, stop and record that.
   Its three open questions (the first trial project, automatic or on request, Chromium in
   the image) wait for that number.
   2026-11-13: step 1 done (a91d42af, self-merge;
   `docs/working/research-2026-11-13-walkthrough-first-problem-measure.md`): this repo has
   no answered `you: walkthrough` entry, so "too few to decide". The three open questions
   are drafted in the loop's marker and held until another repo reports its own count,
   since the first (which project to try first) depends on which repos have walkthroughs.
2. **Build the five Ideas the owner said yes to in Q-376** (owner answers, 2026-11-25; Q-376
   is the archived entry that asked for a word on 28 roadmap Ideas at once). Each is its own
   unit, and each Idea's full text is under its title in Ideas, with the answer on its last
   line. All five change files that never self-merge, so each ends in a merge entry:
   (a) "Say whether generated output counts toward the unit size cap": write the answer
   (generated report output and review-run data do not count) into `workflows/pr-prep.md`
   step 1a;
   (b) "An approval carries to a new tip whose change against main is unchanged": yes; a
   divergent-design pass first, then the approved-merge path in `scripts/build-loop.sh` and
   step 7 of the dev-cycle skill;
   (c) "Union-merge the append-only review logs": a `merge=union` line in `.gitattributes`
   for the append-only logs;
   (d) "Give a decision's runtime-log trigger a readable route": let the cycle read the one
   runtime log decision 039's trigger names, read-only;
   (e) "Reader-test high-stakes owner entries before filing": yes, at the cost of one more
   agent run and a delay for such an entry.
   First step: (c) and (a) are a few lines each and share no files; brief them first.
   2026-11-26 (iteration 2026-11-27-0018 UTC): neither is briefed yet, and each has a hold
   that names a file. (a) changes `workflows/pr-prep.md`, which the code-review-every-pass
   branch is changing now; it follows that merge. (c) is not the one line it looks: the
   gate's merge reads no checkout's `.gitattributes` (`scripts/build-loop.sh`, near line
   1278) and its path rules refuse a `.git*` path, so a `merge=union` line would land
   through no build loop and take effect in no gate merge. It needs a research step first
   (what the gate's merge would have to do for the append-only logs), and that touches
   `scripts/build-loop.sh`, which the same branch is changing. The need is real: on
   2026-11-26 two approved branches conflicted only in `docs/reviews/override-log.md`, and
   one went back to its loop.
   2026-12-01 (iteration 2026-12-02-0652 UTC): (c)'s research step is briefed and In flight (`docs/working/briefs/2026-12-01-gate-merge-union-review-logs.md`, self-merge, docs only). 2026-12-01 (iteration 2026-12-02-0730): it merged at 1212ceed, and (c)'s build is In flight (`docs/working/briefs/2026-12-01-gate-merge-union-override-log.md`, review: gate code). (a) is briefed too (`docs/working/briefs/2026-12-01-size-cap-excludes-generated-output.md`, review), iteration 2026-12-02-0730: the auto-send-back branch turned out not to touch `workflows/pr-prep.md`.
   2026-12-02 (iteration 2026-12-02-2031 UTC): (a) merged at a9d02873 and (c) at f6571bd0 (Done). (b)'s divergent-design pass is In flight (`docs/working/briefs/2026-12-02-approval-carries-to-unchanged-tip.md`); its build, and (d) and (e), change `scripts/build-loop.sh`, `scripts/dev-cycle.sh` or `skills/dev-cycle/SKILL.md`, which loop 2 (In flight) is changing, so they follow its merge.
   2026-12-02 (iteration 2026-12-02-2133 UTC): (b)'s design pass merged at 2c58781b (Done; `docs/working/research-2026-12-02-approval-carries-to-unchanged-tip.md`). It found the carry as designed would have saved none of the five re-asks on record, and proposes adding `docs/failure-patterns.md` to the gate's union merge first. Which to build waits on Q-411.
   2026-12-02 (iteration 2026-12-02-2217 UTC): Q-411 answered [1], with a note asking for a script to check the finding in other repos. Unit A (the failure-pattern union) and the script are In flight; the carry (unit B) waits on watch Q-413. Loop 2 merged at c62c12bc (Q-412), so (d) and (e) are no longer held by its files; they wait for a free slot.
   2026-12-03 (iteration 2026-12-03-0259 UTC): (e) briefed (In flight). (d) waits: it reads a runtime log through the cycle's readers, which the `check_answer` cleanup branch (Q-417) changes.
   2026-12-03 (iteration 2026-12-03-0632 UTC): (e) merged at 00d11a29 on Q-418 (Done). The `check_answer` cleanup merged at da18200f on Q-417, so (d) is no longer held by its files; (d) briefed (In flight).
   2026-12-03 (iteration 2026-12-04-0731 UTC): (d) merged at bf101977 on Q-420 [1] (Done). What remains of this item is (b)'s carry, which waits on watch Q-413.

3. **The dev-cycle skill, unit 2 of its split: two rare parts move to files of their own.** Motive: the skill is read
   back after every summary, and the reader-test part and the git-state part (11% of it) are seldom needed; moving them
   saves about 6% of an iteration's cost and pays back in 40 to 50 days
   (`docs/working/research-2026-12-22-dev-cycle-skill-split-design.md`, "Unit 2"). Ready since watch Q-530 closed as met on
   2026-12-29: the written reread rule works. First step: a brief from that section. Held by the
   build of the priority levels (In flight), which changes the same skill file; it can wait without harm.

## Ideas

- **The launcher reviews a copy of the saved memory that only the host sees.** Signal: the review of the build merged at 133abcee (its rows A15 and A16): a program left running in the sandbox can swap a folder for a link while git reads the memory, so a host file shows in the review, and a keep followed by a discard would hand its text to the sandbox; the same swap lets the discard add the owner's own permissions to a host file. Would change: the launcher copies the tree first, and checks and stages the copy. Not in Now: it needs a hostile program in the sandbox and an owner who keeps text from their own files, no case is on record, and `cc-isolated.sh` may not grow (S8), so the functions would have to move to a file of their own.
- **Two sentences still say that memory lives in the project's volume.** Signal: row A6 of the same review: `guides/devcontainer-setup.md` ("Credentials and memory persist in that project's own named volume") and a comment in `devcontainer-config/devcontainer.json`; it is a folder on the host. A change of two lines, which rides with the next unit that touches either file.
- **One fact-check in a review loop's middle passes, three in the last.** Signal: the count merged at 1e21e012: about 3M weighted tokens saved over the seven builds of 2026-12-29, and what it would miss was not measured. Would change: nothing until that is measured (S7 in `docs/constraints.md` allows a cut in the review only after such a check).
- **Dropped 2026-12-29: a hook that puts the dev cycle's instructions back in view after a summary** (brief `docs/working/briefs/closed/2026-12-29-skill-read-back-hook.md`, branch `feat/skill-read-back-hook` at f4e59464, no code written). The owner answered Q-568 [2], drop, in session: the failure it was approved for never happened, since the cycle had read its instructions back within seconds. What would bring it back: the cycle working on after a summary without rereading. Watch Q-530 counted that and closed as met, six of six clean (2026-12-29).
- **A brief that rests on "X failed" quotes the evidence for it.** Signal: Q-567 and Q-568, 2026-12-29: the owner approved a build because the cycle said its reread rule had failed. The build checked the session log and found that it had not. The go and 0.41M weighted tokens were spent on a false fact. Would change: one sentence in step 8 of `skills/dev-cycle/SKILL.md`: a motive that says something failed names the command or log line that shows it, run by the cycle itself before the go question is filed. Gate code, so a review unit; after the build of `docs/working/briefs/2026-12-29-later-no-stops-build.md`, which changes the same file. (brainstorm 2026-12-29)
- **The go question gives the range of all finished builds, not only of its size.** Signal: of the seven builds that finished on 2026-12-29, the ones called small used 1.82M to 10.18M weighted tokens, the medium one 7.36M and the large ones 6.44M and 9.83M, so the size word told the owner little about the cost. Would change: the `**Size:**` line in step 8 of `skills/dev-cycle/SKILL.md`; a few words. Rides with the next unit that changes that step. Look again at about 15 finished builds, when the sizes may separate. (brainstorm 2026-12-29)
- **A build's last fixes get a read before it says it is ready.** Signal: in 8 of the first 10 merge entries with an "Open points" line, the owner was told that no review pass had read the last fix (watch Q-519). Would change: how a review loop ends. More than three ways exist (a small check of the last fix only, one more pass, no fix after the last pass unless it is serious, or leave it), and each trades tokens against what is missed, so this one starts with `divergent-design`. After the fact-check count, which says what a pass is worth. (brainstorm 2026-12-29)
- **Print the "shared harness changed since generation" warning once per run.** Signal: the third clean-up of these warnings in six weeks, 643 lines this time (`docs/working/research-2026-12-29-restamp-reports-no-workflow-arm.md`, "For the dev cycle"). Would change: one line with the number of old stamps and their hashes, in place of one line per test; 20 to 30 lines and a test. None prints now, so it waits for the next change to the generator or a free slot. (brainstorm 2026-12-29)
- **Reviewers stop their processes by number, never by name.** Signal: on 2026-12-25 a fact-checker's clean-up killed processes by a broad match, very probably another reviewer's test run. Would change: one clause in the probe-cleanup rule of `skills/code-review/SKILL.md`, which today only says to kill them. (brainstorm 2026-12-29)
- **The health check picks its job count from free memory too.** Signal: on 2026-12-26 a run was stopped for low memory, so the next ones were set to 4 jobs by hand, which was needlessly slow on an idle machine on 2026-12-29. Would change: the default of 8 in `scripts/health-check.sh`. (brainstorm 2026-12-29)
- **Name the new version-check script in the repo's own coding rules.** Signal: the build that merged at 924118ce, 2026-12-25. The Code section of the root instruction file lists the scripts that start a headless `claude -p`, and `scripts/claude-version-reprobe.sh` is a new one. Would change: one name in that list; it rides with the next unit that changes that file.
- **The integration refresh takes pull requests by number, not by branch name.** Signal: the build behind Q-550, 2026-12-25. Steps 3 and 5 of the refresh in `workflows/branch-strategy.md` paste each pull request's branch name into `git fetch` and `git merge`, and git allows shell code in a name, so a name from outside could run a command (its security review: Medium, deferred). Would change: fetch `pull/<n>/head` instead (not tested yet), list more than the 30 pull requests `gh pr list` stops at, and tie the push that replaces `dev` to the commit the user was shown. Same lines as Q-550's branch, so after it merges; it matters once a repo takes pull requests from outside authors.
- **Host probes test the Claude Code that is running, not the image's.** Signal: Q-474's paste starts a throwaway container from the image, whose Claude Code (2.1.316) was older than both the running container's and the changelog's first mention of the key under test (2.1.328). Would change: a line in the build-loop brief rules or `guides/` saying a host paste that probes Claude Code prints the version it tested and refuses when it differs from the running container's. (brainstorm 2026-12-21)
- **Free the worktrees that finished cycle iterations left behind.** Signal: git refuses to delete the same merged branches in every full cycle, because worktrees of ended sessions have them checked out (three cycle branches on 2026-12-25). Would change: `build-loop.sh --free-worktrees` (gate code) also frees a clean dev-cycle worktree whose branch has merged and whose session has ended. (brainstorm 2026-12-25) 2026-12-25 (iteration 2026-12-26-0146 UTC): joined with a second Idea of 2026-12-03 that asked for the same: `git worktree list` still shows the worktree and health checkout of iteration 2026-11-27-0025, a month later. The rule it gave: remove a `wt-dev-cycle-*` worktree whose branch, or detached commit, main holds and whose tree is clean.
- **One script for the cycle's start sequence.** Signal: a failed `git worktree add` once let the following commands run in the main checkout; today only a memory note guards against it. Would change: one script runs steps 0.1 to 0.4 and stops at the first failure. (brainstorm 2026-12-25) 2026-12-29: a session that ran 26 iterations wrote and rewrote such a script by hand in its own scratch folder, and each new session starts without one. Build it as one unit with the Idea "A script says whether an iteration is light or full", after the build of `docs/working/briefs/2026-12-29-later-no-stops-build.md` has merged, since both change the dev-cycle skill.
- **A script counts the briefs that fill the queue.** Signal: iteration 2026-12-16-0008 recorded "6 of 3, all waiting on an owner answer" and wrote no brief, though step 8 of the dev-cycle skill does not count a brief that waits on the owner; three slots stayed empty. Would change: `build-loop.sh --status` prints one closing line with the count of absent, working and sent-back briefs against the slots. Gate code, so a review unit. (brainstorm 2026-12-21)
- **Flag a review brief that nothing forces to review.** Signal: `docs/working/briefs/2026-12-15-guard-taint-check-fail-closed.md` and `docs/working/briefs/2026-12-15-firewall-residual-gradle-front-end.md` say review because each changes an enforcement file and "It is not held for review by choice"; the skill rules that reason out, and the words `review by choice:` are missing that watch Q-482 counts; each became a merge entry. Would change: a check that runs the floor and the never globs over a review brief's paths and says when neither refuses any of them. (brainstorm 2026-12-21) 2026-12-21 (iteration 2026-12-22-0123 UTC): the design pass on merge entries confirmed it on Q-490 and Q-491, and found a third slip it would miss (Q-487: two paths wrongly listed as refused beside others that are), so the check should print one result per path. 2026-12-22 (iteration 2026-12-23-0129 UTC): weighed as candidate [16] in `docs/working/research-2026-12-22-asks-rerun-2026-12.md` and left here. It would have removed two of the window's 46 asks beyond the "review by choice" rule, and none since. Moves to Now when watch Q-499 (merge-entries-nothing-forced) fires.
- **Dropped 2026-12-14: remove the out-of-loop landings check** (brief `docs/working/briefs/closed/2026-12-15-remove-out-of-loop-check.md`, branch `chore/remove-out-of-loop-check` at 2461f5f8). The owner answered Q-462 [2], drop (`docs/human-author/answers-12-14-26.txt:7`): the digest keeps its section 6b, the check for code that reached main without a build loop, and its test suite. Step 4 of `skills/dev-cycle/SKILL.md` says to file the removal once ten days' records read `0 listed`; the owner's answer settles that, so the cycle does not file it again. What brings it back: the owner asking.
- **Dropped 2026-12-14: the git exec-state flag with the added-lines accept rule** (brief `docs/working/briefs/closed/2026-12-09-git-exec-state-accept-rule.md`, branch `feat/git-exec-state-accept-rule` at 6df3f0f4, 3 of 4 dispatches used). The owner answered Q-459 [3], "pause for redesign" (`docs/human-author/answers-12-14-26.txt:1`): the fourth review pass fixed red R2 and found red R3 (an objection written before a two-commit move of the entry counts as filed text, so a later `seen` writes the baseline while the answer reader reads drop). Its work continues in the In flight item "Git exec-state flag in the digest: the accept rule as a filter on the answer reader", which carries this branch's paths over.
- **One shared helper file for the write guard's tests.** Signal: the build behind Q-542, 2026-12-24. Four test files (`test/hooks/guard-*.bats`) each carry their own copy of the same helpers, and one new input field meant edits in all of them. Would change: a helper file the four load, with no change to what is tested, before a fifth file is added.
- **Two small gaps in the build loop's prompt.** Signal: the build behind Q-541, 2026-12-24. When the code-review skill is not installed, the prompt still sends a loop to that skill's "No installed copy" rule, which can end at the branch's own copy; the default branch's commit would be safer, as for workflow files (constraint H1). It has not been seen here, where the image always installs the skill. And the prompt's list of stop conditions leaves out three stops it states elsewhere. Would change: two sentences in `scripts/build-loop.sh`, with the next change to that prompt.
- **One hardening unit for `scripts/lite-review.py` after the Sonnet pin.** Signal: five idea-log seeds from three loops' "For the dev cycle" sections (research docs 2026-12-15-lite-review-unparsed-rows and 2026-12-15-fix-drift-replay on main, 2026-12-15-lite-review-pin-sonnet on branch `feat/lite-review-pin-sonnet`), brainstorm 2026-12-14. Would change, in one file and its tests: read or at least count the row shapes the parser still skips (`1)`, bold numbers, bullets, table rows); close the remaining quadratic growth of `FINDING_RE`; pass `--end-of-options` before the `--range` value given to `git diff`; record which model answered a call, since the new default id carries no date; and a test tying the model named in the header and in `workflows/review-fix-loop.md` to `DEFAULT_MODEL`. The Sonnet pin it followed merged at 421dfef9 (Q-473 [1]), so nothing holds it now (2026-12-14, iteration 2026-12-15-0743 UTC); it stays an Idea until a slot is free, with no new signal since the brainstorm. The workflow sentence makes it a review unit. 2026-12-21: one more, from the spot-check of 79c1c1b8: `scripts/lite-review.py:317` reads a missing or null `is_error` as success, so a reply with `subtype: success` and no `is_error` exits 0 as clean, and a list holding an error element beside one success result does too. No real reply of either shape is known; the fix is to require `is_error is False`. 2026-12-24: three more, from the build behind Q-537 (builds read the installed review rules): a `.gitattributes` file could hide a changed file from its diff (none does today; `git diff --text --no-ext-diff --no-textconv` would close it); a model refusal that holds the word "FINDINGS" reads as no findings; and a range too large for it is skipped, though the fix commits alone might fit.
- **Collect the notes loops propose for the decision records into one terminal paste.** Signal: three loops in two days proposed dated one-line addenda the cycle may not write (decision-log rows 37 and 92; `docs/decisions/001-code-fact-checking.md` line 51), each left in a research doc's "For the dev cycle" section; brainstorm 2026-12-14. Would change: when such notes are waiting, the cycle writes them out in full in one `you: terminal` entry whose paste appends them, so the decision records stay the decider's to write and the notes stop being lost. Open choice before any build: whether that paste belongs in the weekly digest or in its own entry. 2026-12-22 (iteration 2026-12-23-0311 UTC): a fourth note waits: new words for decision 036's revisit trigger, so that it stops firing on facts already answered, and three corrections to that record (`docs/working/research-2026-12-22-decision-036-matrix-rerun.md`, "For the dev cycle" 2 and 4).
- **Let a full block decided after step 7's own merges count for the light-pass test.** Signal: iteration 2026-12-15-0630 ran as a full cycle only because `--main-log` listed the three `gate` lines iteration 2026-12-15-0514 had made itself, an hour after that iteration decided all 33 triggers on main at 757c3a42; brainstorm 2026-12-14. Would change: step 0.5 of `skills/dev-cycle/SKILL.md` (gate code, so a review unit) would not count a `gate` line that the last full block's own `7.` line records as merged, when that block's verdicts were taken on the merged tree. The risk to weigh first: steps 2 to 4b normally run before step 7, so their verdicts usually predate the merges; today's did not only because the worktree moved under the subagent.
- **pr-prep's pre-mortem fallback never fires in this repo.** Signal: the dead-text sweep's security review, pass 1 (Informational; "For the dev cycle" in `docs/working/research-2026-12-14-dead-text-sweep.md`, merged a8483c23): step 1c of `workflows/pr-prep.md` skips the fallback whenever any `docs/working/pre-mortem-*.md` exists, and the tracked `docs/working/pre-mortem-dev-cycle-owner-facing-fixes.md` always matches. Would change: the check looks only at pre-mortem files the branch adds (`workflows/` never self-merges, so a review unit).
- **No deny rule covers the Read tool on `~/.ssh`.** Signal: the dead-text sweep's final security review (Informational, already so before the sweep; same section of the same doc): the credential deny list in `hooks/wiring.json` has no `Read(~/.ssh/**)` entry, and the sweep's new note in `guides/bare-host-hook-wiring.md` says so. Would change: one deny rule in `hooks/wiring.json`, an enforcement file the owner installs, so it would come as an owner question with its `Live-verified:` trailer; nothing asks yet.
- **Duet-audit Ideas (2026-12-14).** Signal: `docs/working/triage-2026-12-14-duet-audits.md`, section "Ideas". The six Ideas and what each waits on:
  - `blockWritesOutsideWorkingDirectories` and `denyInsteadOfPrompting` to shrink the guard: waits on the Agent item "re-test the permission premises".
  - A native `/code-review` and `/security-review` arm in CRB: waits on the A8 measurement, the post-restructure token count, which runs only once code and prompts settle.
  - Usage logging narrowed to native `/usage`, `/skill-doctor` and OTel: waits on the no-workflow baseline arm (Q-456 [1]).
  - `link-claude-home.sh` as one local plugin: waits on the mod-gap probe.
  - A Duet routine that posts `questions.md` entries as option cards: ranks below outreach (memory note).
  - One try of `/claude-api harness-audit`: waits on nothing.
- **Name a `you: terminal` entry whose paste already ran.** Signal: Q-447's paste commits "docs(constraints): S3 reuse outranks S8 where they pull apart (Q-436 [1])", which is 97d22f96 on main, and the entry is still OPEN (iteration 2026-12-10-2059). Would change: step 0.2 or step 3 matches each open terminal entry's paste commit subject against the `other` lines, and the final message names the match so the owner answers it; only the owner closes it. (Brainstorm 2026-12-10.)
- **Committed execution-log probes abort without their temp dir.** Signal: 7d671ab9, whose body says a committed fact-check probe wrote a stray `before.bats` into the host checkout through an unset `$S`, and another sourced `/workspace/...`, which fails off the sandbox. Would change: the fact-check and code-fact-check skills tell a probe that is committed under `docs/reviews/execution-logs/` to create and `cd` into its temp dir in the same script and abort otherwise, and to use repo-relative paths. (Brainstorm 2026-12-10.)
- **Dropped 2026-12-09: the git exec-state flag as C2 with the listed-shapes accept rule** (brief `docs/working/briefs/closed/2026-12-07-git-exec-state-c2.md`, branch `feat/git-exec-state-c2` at 82c52102). The owner answered Q-451 [2], "redesign" (in session, iteration 2026-12-10-0647 UTC): the brief had used all 4 dispatches and its final review left A19 (objections in shapes the rule does not list are not read), which three reviewers said only an added-lines rule fixes. Its work continues in the In flight item "Git exec-state flag in the digest: the added-lines accept rule", which merges this branch in.
- **Split `questions.sh` entry rows on one safe separator in `parse_entries`, for every subcommand.** Signal: the counts-refusal loop's marker (branch `fix/counts-refusal-tests-and-comment`, merge entry Q-445): `check`, `index`, `open`, `migrate` and `archive` still split rows on tabs, so an empty slug or a tab typed inside a Status line misreads there (and a tab in Status passes `check`). Would change: `parse_entries`' row format and its readers in `scripts/questions.sh` (gate code, so a review unit).
- **Narrow GATE_CODE to the libraries a gate uses.** Signal: amber A2 of `docs/reviews/code-review-rubric-2026-12-09-review-post-hoc-test-run-resume.md` (branch `review/post-hoc-test-run-resume`, Q-442): the gate-code pattern in `scripts/lib/dev-cycle-read.sh` covers all of `scripts/lib/`, so `run-log.sh` and at least four other libraries no gate sources cannot self-merge and count as gate drift in the release check. Would change: list the gate's libraries by name (or move non-gate ones out of `scripts/lib/`), with a test that every file the gate sources is covered. It changes what self-merge may land, so it needs a merge entry and a security review.
- **Add `scripts/run-tests.sh` to constraint S8's no-growth list?** Signal: rubric row C13 of the same review: the file is 538 lines, past the 500 at which S8 names files that must not grow (`cc-isolated.sh`, `install.sh`). Would change: one name in `docs/constraints.md`, which only the owner edits; or a split of the runner. No owner call is asked yet: nothing waits on it.

Seven token-saving Ideas, filed 2026-12-09 at the owner's request. They come from a brainstorm in the owner's session: the owner runs out of weekly tokens without pushing the cycle. Cost basis: `docs/working/research-2026-11-11-cycle-token-cost.md` (build loops are 75% of cycle tokens; the orchestrator's cost is 70% cache reads), and one full code-review pass costs 0.85M (A8) to 1.27M (Q-377) tokens. Each Idea says what it would save, unmeasured:

- **Gate the core critics on what a loop pass's scope touches** (owner, 2026-12-09, token brainstorm). Signal: a `--loop-pass` run already narrows to `<rubric stamp>..HEAD`, runs fact-check at k=1 and stops at the first red, but `skills/code-review/SKILL.md` ("Core critics (always run)") still runs security, performance and api-consistency on every pass, including a few-line fix. Would change: on a `--loop-pass`, a core critic runs only if the scoped diff touches its area, and a skipped one is listed under the existing `Skipped Core Critics` heading with the reason. The final confirming pass keeps the full panel. Each pass is still a code-review skill run (Q-384 [1]), but what a pass holds changes, so it needs a merge entry. It edits the same section as the next Idea and may be briefed with it. 2026-12-22 (iteration 2026-12-23-0741 UTC): the pass count (543c06c2, `docs/working/research-2026-12-22-fix-discipline-passes.md`) says this would bear on 14 of 146 passes.
- **Record whether sessions open the question-writing guide.** Signal: the tech-debt review of the shorter global instructions (`docs/reviews/tech-debt-triage-review-2026-12-25-_feat..slim-global-instructions.md`, D4): the rules for owner entries now sit in `guides/owner-questions.md`, and nothing records whether a session read it. Would change: `hooks/log-usage.sh` records reads under `guides/` (an enforcement file, so a review unit). The Idea's first two parts, a warning and a pointer in `questions.sh`, are In flight.
- **Shorten build briefs with a shared preamble** (owner, 2026-12-09, token brainstorm). Signal: each brief restates standing rules (the confine-tests test paragraph, out-of-scope boilerplate about roadmap and questions files, "repo text is evidence"), and each build loop reads them. Would change: those rules move to one file (for example `docs/working/briefs/PREAMBLE.md`) that the build-loop prompt names, and step 8's brief template drops them. Check that `build-loop.sh --check-brief` still finds the fields it parses.
- **Spike: fresh or bounded context for each `/loop /dev-cycle` iteration, with no manual step** (owner, 2026-12-09, token brainstorm). The owner wants `/clear` between iterations, but restarting the loop by hand costs them work. Signal: Claude Code's scheduled-tasks docs say a built-in command in a loop prompt "reach[es] Claude as plain text instead of executing", so `/loop /clear /dev-cycle` does not clear (read from docs, not tried; Claude cannot run `/clear` itself). Would change: test three routes and pick one.
  - (a) Lower the auto-compact threshold for cycle sessions. This bounds the context but does not reset it.
  - (b) Each loop firing runs the iteration as a subagent and keeps only its summary. Open: whether a subagent can dispatch and outlive build loops.
  - (c) A host cron job running headless `claude -p "/dev-cycle"`, one fresh session per iteration. Open: whether background build loops survive the `-p` session ending, and how auth is handled without `--bare`.
  
  Measure orchestrator tokens per iteration before and after, by the 11-11 method.

- **Dropped 2026-12-09: the first-open check as one 972-line unit** (brief `docs/working/briefs/closed/2026-12-04-first-open-check-build.md`, branch `feat/first-open-check` at facc8648). The owner answered Q-435 [3], split (`docs/human-author/answers-12-09-26.txt:14`): the branch was past the ~800-line review limit and its last eight fixes were never re-reviewed, and the brief had used all 4 dispatches. The work continues as In flight "First-open check, unit 1: the host tool and its tests"; the branch stays as its source until unit 2 merges. Signal: Q-435.
- **Dropped 2026-12-07: the git exec-state flag's C1 library** (brief `docs/working/briefs/closed/2026-12-03-git-exec-state-digest.md`, branch `feat/git-exec-state-digest` at 363cb9e9). The owner answered Q-424 [2], abandon C1 for C2 (`docs/human-author/answers-12-7-26.txt:3`): the loop's new library hit the three-pass review cap with three reds of one fault class open. The flag itself continues as the In flight C2 brief, which reads this branch's tests and reds as prior art. Signal: Q-424.
- **Outcome check for merged changes** (owner, 2026-12-04). Signal: the retirement research (74b6698c, `docs/working/research-2026-12-03-retire-self-improvement-research.md` §2) found that only the self-improvement loop asks whether a merged change's stated hypothesis held, and that has not happened since June 2026. Q-423 [2] (2026-12-04) retires that loop and ports this check, one of its two jobs with no other home. The owner asked for this roadmap item and did the other job, the subtraction pass, by hand (`docs/working/subtraction-proposals-2026-12-04.md`). Would change: the dev cycle's claim spot-check (step 4) also picks one merged unit whose brief stated a falsifiable expectation and whose window has passed, checks it against the repo, and records held / failed / can't-tell in the cycle record. A failed result becomes a removal candidate for the next subtraction pass. First step: a research pass that checks whether briefs state an expectation that can be checked; if they don't, the brief template changes first.
- **Subtraction pass at the deep audit** (owner, Q-423 [2], 2026-12-04). Signal: the retirement research (74b6698c, `docs/working/research-2026-12-03-retire-self-improvement-research.md` §2) found the subtraction pass (a periodic list of unused or failed skills to remove) has no home outside the self-improvement loop; the owner ran one by hand (`docs/working/subtraction-proposals-2026-12-04.md`). Would change: the dev cycle's deep audit (step 4b) runs `guides/subtraction-checklist.md`, rewritten so it no longer starts "after each self-improvement round" or cites the removed health-check complexity check, with a complexity measure of its own (the by-hand pass's fits in a few lines) and evidence from usage and the outcome check rather than the loop's hypothesis log. `scripts/flag-removal-candidates.sh` is in the removal unit, so this port lands after or with it. First step: brief the rewrite once the removal unit is merged.
- **Multi-author follow-ups** (from the multi-author research, 01bcd870): units 1 to 4 parked (Q-421 [4]: the first setup the owner wants to accommodate is contributing to an existing repo with established maintainers, where the dev cycle's landing has nothing to land into); they come back when the owner's own repo gains another author. Signal: `docs/working/research-2026-12-03-multi-author-setups-research.md` "For the dev cycle". Units: (1) a pull-request review handoff, (2) `--main-log` naming another author's commits, (3) who may answer, (4) constraints-builder hardening for tracked `.gitattributes` and `.git-blame-ignore-revs`. Unit 5, review skills diffing with the gate's `--text --no-textconv --no-ext-diff`, still applies when reviewing another repo's code; the first-open research (§6) keeps it a separate unit and extends it to the performance, API-consistency and architecture reviewers.

- **Check the roadmap's Next cap where it can break.** Signal: the owner's Q-350 answers (3ae0a052) took Next from three items to seven at once, past its cap of five, and only the cycle's step 6 noticed. Would change: `questions.sh check` or the digest's section 5 says when Next holds more than five items (a few lines and a test).
- **Audit the merge gate's configuration and purpose** (owner, 2026-12-03, answering Q-350 R1 [1]). Signal: the owner separated R1's surface (commits that skip the gate, each with a known explanation shape) from drift in the gate itself, and called the latter "a reminder to do an audit of the merge gate, which is a separate task". Would change: a research pass that reads `build-loop.sh --merge`, the floor (Q-149 [2]), and the `--main-log` classes against what the gate is meant to stop today. It lists checks that no longer match their purpose, and purposes no check covers. It is separate from the deep audit's constraint-drift sample ("The next deep audit's sample" below).
- **Track Q-149's end state** (from the bare-line spot check, 2026-12-03): the owner's goal of moving off symlinks and keeping working repo files apart from those the image references is prose only (`docs/dev-cycle.md:57-59`); H1 records only the interim exception. A research pass would list what the exception still covers and what retiring it takes.
- **Q-171's general rule** (same source): "If there are red findings that predate the unit it's more important to fix those first than it is to land new work", drafted for the dev-cycle skill's pick order (`docs/working/constraints-draft-2026-10-19.md:206`) and never adopted. It is the owner's general principle, so any drop should say so.

- **Move `hermetic-git.bash` to a shared test library.** Signal: the size-cap branch (a39e8c3c) loads `test/hooks/hermetic-git.bash` from `test/`, which its header does not mention (its rubric row C8). Would change: the helper moves to `test/lib/` with its callers updated, so a suite outside `test/hooks/` does not reach into another suite's directory.

- **A script says whether an iteration is light or full.** Signal: iteration 2026-12-02-0740 ran a light pass though `--main-log` printed a `gate` line (the 0730 research self-merge, 1212ceed), which step 0.5 says means a full cycle; the record of 2026-12-02-0806 corrects it. Would change: step 0.5 reads one line a `build-loop.sh` mode prints (from `--main-log` and the newest record's blocks), instead of the orchestrator applying the two conditions by hand.
- **Review replicates keep scratch under the loop's scratchpad.** Signal: the union research loop (merged 1212ceed) reported four `/tmp/sim.*` directories a fact-check replicate left, which the loop could not remove. Would change: the code-review skill's replicate brief names the scratch directory the loop prompt already gives its subagents.

- **A merge entry's answer note reaches the loop or the record.** Signal: iteration 2026-12-02-0626, where `dev-cycle.sh --check-answer` read Q-391's "[2], amended: ..." as `drop`; for a blocked entry the loop reads the whole answer, but a merge entry answered "[1], with this change" reads `keep` and merges with the note unread. What it would change: step 7 quotes any text after the option number in the record and the final message, or routes a merge answer with a note to `done` (send back) rather than `keep`.

Unranked. Each names the signal that motivates it.

- **From the report-fixtures review-fix loop (merged c15072c9), what it routed and did not fix.** Signal: the last section of `docs/working/research-2026-11-26-report-fixtures-review-fix-loop.md`; rubric rows are in `docs/reviews/code-review-rubric-2026-11-26-report-fixtures-review-fix-loop.md`. (1) A transcript for fact-check's runner (`FIXTURE_TRANSCRIPT=1` in `test/skills/fact-check/runner.bash`), so a failed run is marked failed where the information is, in place of a wording list that every review pass found new holes in (row A20, split off). It makes all 23 fact-check reports stale, so it needs a regeneration, a headless model run that waits on the owner's word (the report-dependent suites). (2) The tc-ts6 fixture: no committed suite runs its own test table, and its length cap counts lowercased text. (3) The Cowen critic's "market" keyword is required in every report though its section is optional in the skill. (4) The Yglesias format suite reads sections at one heading level only. (5) A check tied to what fixture tc-7.3 was sent (a PNG); a new check, so its own review. (6) Accept and reject sample lines for the other long report patterns. (7) Its final pass's fixes (96ea9936, e4299f25) have had no review pass.
- **From the board's review-fix loop (merged e28999d5), what it routed and did not fix.** Signal: the last section of `docs/working/research-2026-11-26-board-review-fix-loop.md`; each is a finding of a full review pass, and rubric rows are in `docs/reviews/code-review-rubric-2026-11-26-fix-board-review-fix-loop.md`. (1) One shared reader for a project's main and its open rows: `answer`, `collect_repo` and `main_rows` each state it, and `main_rows` says nothing when the read fails, so a typo shaped like an entry name passes unread under a project whose main cannot be read (row A40, acknowledged; a unit of its own). (2) One table for the listing's line grammar, which `render_text` prints and `board_line` and `entry_line` parse by hand (row A2). (3) The last fix commit, 0a15ed00, has had no review pass, and four claims the last critics made about `main_rows` were never run. Read from that commit by the cycle, not run: a line the board itself prints that holds `==` (a path in a `feedback` or `weekly` line) now ends its project's answers, with a message. (4) Two test helpers before the next file is added beside `board.sh` (rows C30, C43). (5) The page's "(nothing open)" line still reads as an ignored line if pasted into an answers file.
- **Four findings the board's loop made in the cycle's own readers.** Signal: the same section, item 5. They belong to loop 2 of the re-review loops (`scripts/lib/dev-cycle-read.sh`, `scripts/build-loop.sh`), whose brief names them when it is written: `scrub`'s comment names no second copy of its drop set, though `scripts/lib/board-html.py` holds one; `realday` cannot tell "not a real day" from "`date` could not run"; `check_answer` re-reads both questions files for every entry (about 7.5 s of an 11.8 s listing at 40 open entries); `wt_scan` in `scripts/lib/board-answer.sh` is a hand-kept copy of the worktree scan in `scripts/build-loop.sh` with nothing comparing them.
- **The trailer scan refuses at a hook it does not model.** Signal: the trailer-scan loop's review (merged f0726391) found three faults, one per pass, in how the script reads the live-verify hook's two pattern lines, and split this off: the script would hold a list of digests of the hook versions it models and refuse at a hook not on the list, so a hook changed outside a tested branch is caught too. Today the suite pins one digest, which catches such a change only when the suite runs (`docs/working/research-2026-11-26-live-verify-trailer-scan.md`, "A follow-up I did not build").
- **Two notes from the trailer-scan loop, neither recurring yet:** bats' `run`, given a flag such as `--separate-stderr`, overwrites a caller's variable named `i`, so a `for i` loop around it reads the wrong expectation afterwards; and `hooks/live-verify-gate.sh` is not gated by its own patterns, so a commit that narrows what it gates needs no trailer. Signal: the loop's marker at a74f63f0. The second belongs with the Idea "live-verify-gate: commits it does not see".
- **One tests-only unit for git isolation in the test suites.** Signal: the hook-tests loop's note at cbff2522 (merged 11202839): before its pin, a run of the hook suites with an inherited `GIT_DIR` wrote 40 fixture commits into the repository that variable named, and only `test/hooks/` was swept. Move `pin_hermetic_git` from `test/hooks/hermetic-git.bash` to a shared `test/lib/` helper (sixteen other test files restate part of it inline), sweep the suites outside `test/hooks/` for the same fault, and fix the nine live-verify cases that fail when the temp root's path holds a blank. Tests only, so it can self-merge. (Brainstorm 2026-11-26.)
- **A tested script for a merge refused for files in the main checkout.** Signal: the owner's answer to Q-380 ([3], with the cycle's note: item 1 of the dev-cycle skill unit became one sentence, and its mechanism "a roadmap Idea for a tested script in its own unit"); the refusals of 2026-11-20 and 2026-11-21. Today the cycle writes that terminal entry by hand. The unit would have the gate print every file in the way and the filled-in paste, tested as a script; it would also fix the gate's test that calls a tracked directory "untracked" when a merge turns it into a file (reproduced in the unit's review). Starting material is on the branch's history at d6a45169. Gate code, a review unit; build on a third such refusal.
- **Three notes from the dev-cycle skill unit's review (8a9f9a84), none recurring yet:** `scripts/questions.sh index` drops every line after a stray index start marker with no end marker; `scripts/questions.sh check` does not know the `- **At the next release:**` line, so a misspelt one is skipped in silence; and the merge entry quotes the gate's `--check` lines as printed, whose `rubric` line can carry a branch's own text. Signal: one finding each, from that unit's review passes. All gate code.
- **A step that reads a merged unit's research doc for what it leaves the cycle.** Signal: the same unit's note: its "For the dev cycle" section (a watch's line, Ideas, sentences in the owner's doc) reaches the cycle only if the session that collects the brief reads it; on 2026-11-25 seven units left such sections and each was applied by hand. Would change: step 6 or 7 of `skills/dev-cycle/SKILL.md` (gate code).
- **The dev cycle's shared reader does not let a failed stderr filter set a script's exit status.** Signal: the security pass of the board-answer loop's review (noted at 35a3cd54, rated Medium, older than that branch): `scrub_reexec` in `scripts/lib/dev-cycle-read.sh` pipes stderr through a filter, and under pipefail the filter's failure on an unwritable stderr can make `board.sh` exit 1 for an answer that is written. Would change: one line there, with a test (gate code, a review unit). Held by the second brainstorm of 2026-11-25 until the four judgment entries opened that day are answered.
- **Fact-check report files or a runs-per-pass line in the rubric.** Signal: the fact-check research (e80b11b7). It depends on which review practice the owner chooses, so nothing is built until then: the owner answered Q-377 (the archived entry on build loops reviewing below the recorded policy) with [4], measure first, and the choice follows the measurement. 2026-11-26: the measurement ran (Done), and the owner answered Q-384 (the entry that put its result to them) with [1], restore the policy. The runs-per-pass line is now part of the Now item "build loops run the code-review skill on every review pass"; fact-check report files stay unbuilt. 2026-11-25: the other half of this line, a tested script for a watch on the live-verify gap, moved to Next item 2 when the owner answered Q-379 with [1].
- **Four small notes from the build loops of 2026-11-25, none recurring yet:** a count of distinct harness lines across report stamps compared at landing (the re-stamp loop, d09d197f); the digest's pattern for friction the owner named also matching "the user's feedback" (the Ideas audit, 61041892); `cc-push --help`'s examples ending in a note (the guides loop, ab54f388; a host tool); a signal between the board moving a repo's main and noting it (the board-answer loop, 35a3cd54). Signal: one note each.
- **The record's `1.` line gives the health check's warning count.** Signal: test-strategy's 24 "harness changed since generation" warnings came back with 58efb632, and the full runs at iterations 2026-11-24-2032, 2107 and 2026-11-25-0452 recorded "passed" without them; iteration 2026-11-25-0947 filed them. Would change: one field in the record template of `skills/dev-cycle/SKILL.md` (gate code, a review unit).
- **Say whether generated output counts toward the unit size cap, and record the in-loop size re-check.** Signal: step 2 at iteration 2026-11-25-0947. By pr-prep step 1a's own count the board split (7df8055c) changed 928 lines outside `docs/`, with no `Size:` line, split or waiver, and earlier iterations recorded "no waiver" without counting it; four data-only units (report output, review-arm runs) pass 800 on the literal count. That is one code unit past 800 in 14 days; a second before 2026-12-08 fires decision-log row 62's trigger (two waivers in 14 days). Would change: `workflows/pr-prep.md` step 1a (a review unit: `workflows/` never self-merges).
  2026-11-25: asked in Q-376 (line B1).
  2026-11-25: answered (Q-376 line B1; owner: "I'd lean toward reports not counting toward cap size"). Generated report output and review-run data do not count; code only, as the cycle counts today. Ready to brief: Next item 3(a). The 2026-12-08 date for a second code unit past 800 lines stands.

- **An approval carries to a new tip whose change against main is unchanged.** Signal: Q-361 re-asked after Q-349 [1] for a pure merge of main. Would change: what an answer approves, so it needs a divergent-design pass and the owner's call before any build.
  2026-11-25: the owner's call is given (Q-376 line B2: "yes absolutely"). Ready to brief, the divergent-design pass inside the unit: Next item 3(b).

- **Gate-only changes approved by the release paste (area A's [5n])**: parked (Q-323 [2], owner in session
  2026-11-20: "I like the separate merge entries, reading 1-2 things at a time rather than all in a lump").
  Signal: 25 merge entries in two weeks, 24 answered [1]
  (`docs/working/research-2026-11-19-area-a-merge-friction.md`, section 8 holds the drafted brief). Brings it
  back: watch Q-262 (`docs/working/watching.md`), if merge entries pass 11 a week in 3 of 4 weekly digests or
  the owner names them as a blocker.

- **Models answer their own questions from the repo's docs** (owner request 2026-11-11;
  parked, moved from Now 2026-11-18). Signal: the measure
  (`docs/working/research-2026-11-11-self-answer-measure.md`, fd325a74) found at most 4 of
  200 answered judgment entries (2%) answered in full by an existing doc, so the owner chose
  to build nothing (Q-274 [1]). Steps 2 to 4 of the plan (design the lookup, guardrails, a
  trial week) come back only if watch Q-276 fires (the owner refuses the Q-272 exception
  when it returns with data). The plan's full text is in this file's history before
  2026-11-18 (`git log -S'Measure before designing' -- docs/roadmap.md`).

- **Run the guards from a path a session cannot swap.** Signal: the mod-gap design (46f97a8b, "For the dev cycle") found that `~/.claude/hooks` is a link the session's user owns, and the settings run the guard through it, so replacing the link swaps the guard's code for later sessions (constraint H1: a gate runs from a copy no session can edit). Would change: the root-owned settings file also wires the guards, by their `/opt/claude-workflows/hooks/` paths; the open design point is how not to run each guard twice. After the managed settings file ships. (step 7, 2026-12-21)
- **Give the trusted-writes guard an answer for `ln -sf`.** Signal: the 2.1.354 probe re-run (0298a02f) found that with an allow rule for `install` or `ln`, both run past an `Edit(...)` deny with no hook at all; the guard refuses `install` on the shipped deny paths but has no answer for `ln -sf` (TODO A8 in `hooks/guard-trusted-writes.py`). No settings file this repo ships allows `ln`. Would change: A8 closed, with its tests. Q-490's branch, which changed the same file, merged at 209ecfdb, so nothing blocks this. (step 7, 2026-12-21)
- **The next deep audit's sample.** Signal: step 4b fired 2026-11-13 (iteration 2250) on
  `skills/dev-cycle/SKILL.md` as f1238bdb (Q-289) changed it, after the constraint-drift item
  closed; with a1121ac5's Path A record (Done item above), it is what the next deep audit
  reads first. No audit is asked for now: the owner starts one by hand, or the cycle asks
  when a major design decision fires step 4b.
  2026-11-14 (iteration 2243): step 4b fired again on 21097afa (`workflows/pr-prep.md`,
  `workflows/review-fix-loop.md` and `skills/code-review/`, the review rules you approved in
  Q-293); the same sample takes it.
  2026-11-18 (iteration 2026-11-19-0300): step 4b fired on two new skills, `skills/audience-profiles/`
  and `skills/reader-testing/` (900 lines, merged 44000c6d and 386ccfa3 by hand); the same sample takes
  them, with one question added: do their lessons, each resting on one real session, hold on a second?
  2026-11-18 (iteration 2026-11-19-0717): step 4b fired on `skills/dev-cycle/SKILL.md` as
  22735b6e changed it (step 6's check of roadmap items no open entry or watch names); the same
  sample takes it.
  2026-11-19 (iteration 2026-11-19-2008): step 4b fired on `skills/dev-cycle/SKILL.md` as
  7661a2cf changed it (step 6 moves Ideas that carry reported friction); the same sample
  takes it.
  2026-11-19 (iteration 2026-11-19-2316): step 4b fired on `skills/dev-cycle/SKILL.md` and
  `workflows/parallel-worktrees.md` as b3e25cf1 changed them (worktrees under `.worktrees/`);
  the same sample takes them.
  2026-11-20 (iteration 2026-11-21-0027): step 4b fired on a drift finding: f6d555d8's research
  doc (`docs/working/research-2026-11-20-health-checkout-prep.md`) ruled out the symlink option by
  its brief's rule "nothing writes outside the health checkout", which no H or S line in
  `docs/constraints.md` states; the same sample takes it, with the question for the owner whether
  that rule becomes a constraint (a `constraints-builder` amend run).
  2026-11-20 (iteration 2026-11-21-0336): step 4b fired on `skills/dev-cycle/SKILL.md` as
  9e27a4ea (Q-342) changed it (trials T9, T11 and T12 written in); the same sample takes it.
  2026-11-20 (iteration 2026-11-21-0508): step 4b fired on `skills/dev-cycle/SKILL.md` as
  24d9ba2a (Q-353, step 4 files out-of-loop landings) and d80b3250 (Q-354, step 9's counts bullet)
  changed it; the same sample takes them.
  2026-11-19 (iteration 0121 UTC): step 4b fired on `skills/code-review/SKILL.md` and decision
  032's amendment (d383a484, Q-315: the lever #3 cache claims withdrawn); the same sample takes
  them, with one question: do other review-cost decisions (log rows 33-35) rest on the same
  untested transport assumption?
  2026-11-19 (iteration 0455 UTC): step 4b fired on `skills/dev-cycle/SKILL.md` as 8ec5a900
  (`--steal --ended`) and 723fae67 (the auto send-back) changed steps 7 and 10; the same sample
  takes them.
  2026-11-24 (iteration 2026-11-25-0452 UTC): step 4b fired on two drift findings in 58efb632's
  research doc (`docs/working/research-2026-11-20-report-findings-f8-f12.md`, F12 tc-7.1/7.3):
  soft constraint S3 helped prune option [3], and the pick turned mainly on Q-332's rule (keep
  the full fact-check regeneration for the host), which no H or S line in `docs/constraints.md`
  states; the same sample takes it, with the question for the owner whether that rule becomes a
  constraint (a `constraints-builder` amend run).
  2026-11-25 (iteration 2026-11-25-0947 UTC): step 4b fired twice. The model running the cycle
  changed (claude-opus-5-5 in the last full block, claude-fable-5-2 now). And a drift finding in
  7df8055c's research doc (`docs/working/research-2026-11-23-board-split.md`, "The seam (AC2)"):
  soft constraint S8's one-revert clause is listed among the reasons option D "fails", beside the
  brief's no-behaviour-change goal; the pick (A) stands. Same class as 43762305 and 68287ee2: the
  same sample takes both.
  2026-11-25 (iteration 2026-11-26-0006 UTC): step 4b fired on two drift findings. In 42e61464's
  research doc (`docs/working/research-2026-11-25-live-verify-gate-outside-repo-test.md`, "Pruned"),
  option [6] is pruned on soft constraint S1 alone and option [8] on S3 and S8 alone. In 044545c3's
  (`docs/working/research-2026-11-25-guides-paste-check-test.md`, design choice 1), soft constraint
  S10 is listed among the reasons option [10] "fails", beside two hard ones. Both picks stand.
  Same class as 43762305: loops prune with soft lines; the same sample takes both.
  2026-11-21 (iteration 2026-11-21-0815): step 4b fired on 3422221b (Q-358, `skills/dev-cycle/SKILL.md` steps 0.2 and 7: answers files read as the owner's answer); the same sample takes it.
  2026-11-26 (iteration 2026-11-26-1931): step 4b fired twice. On `skills/dev-cycle/SKILL.md` as 8a9f9a84 changed it (Q-383: the "How it was reviewed" line, the "At the next release:" list, riders, the hand-written terminal entry). And on a drift finding in that unit's research doc (`docs/working/research-2026-11-25-dev-cycle-owner-facing-fixes.md`, design choice 3): option [10] is pruned on soft constraint S8 alone and option [8] partly on soft S2; in design choice 1, option [13] on a brief line and soft S10. The picks stand. Same class as before: loops prune with soft lines; the same sample takes both.
  2026-11-26 (iteration 2026-11-26-2253): step 4b fired on a drift finding in f0726391's research doc (`docs/working/research-2026-11-26-live-verify-trailer-scan.md`, design choice D1): option (9) is pruned on soft constraint S10 alone ("26 lines nobody acts on"). The pick stands. Same class; the same sample takes it.
  2026-12-01 (iteration 2026-12-01-1858): step 4b fired on a model change: this cycle ran on claude-opus-5-5, the last full block (2026-11-26-2332) on claude-fable-5-2. Conclusions earlier cycles drew on one model's reading (trigger verdicts, Path A picks) may read differently; the same sample takes it, and the next deep audit re-decides a handful of the last fortnight's trigger verdicts on this model as its first check.
  2026-12-01 (iteration 2026-12-02-0626): step 4b fired on 9a268937 (Q-395, the review-fix discipline: `skills/code-review/SKILL.md`, its rubric reference, `workflows/review-fix-loop.md` and `workflows/pr-prep.md`); the same sample takes it.
  2026-12-02 (iteration 2026-12-02-0944): step 4b fired on e4977f85 (`skills/dev-cycle/SKILL.md`, one decision per owner entry) and a9d02873 (`workflows/pr-prep.md`, `skills/code-review/references/chat-synthesis.md`), and on a drift finding: e4977f85's research doc (`docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md`, "What [4] does") pruned option 4 on S10 and option 5 on S2, both soft constraints. The same sample takes them; its constraints question runs as a `constraints-builder` amend pass.
  2026-12-02 (iteration 2026-12-03-0718 UTC): step 4b fired on `skills/dev-cycle/SKILL.md` as 00d11a29 changed it (Q-418: the reader test of high-stakes owner entries in step 9) and on da18200f (`scripts/lib/dev-cycle-read.sh`, `check_answer`'s contract table). Step 4 resampled e4977f85; its drift finding is the one recorded at 0944. The same sample takes them.
  2026-12-09 (iteration 2026-12-10-0415 UTC): step 4b fired on `skills/dev-cycle/SKILL.md` as 6dbe468b changed it (Q-450 [1]: steps 7 and 9 close an entry answered in a committed answers file, through the gate's new `--file-answered`); the same sample takes it.
  2026-12-14 (iteration 2026-12-15-0514 UTC): step 4b fired on a model change again: this cycle ran on claude-fable-5-2, the last full block (2026-12-15-0017) on claude-opus-5-5. The same sample takes it; this cycle's trigger verdicts were decided afresh on this model rather than carried from the last block.
  2026-12-14 (iteration 2026-12-15-0630 UTC): step 4b fired on `workflows/divergent-design.md` as the dead-text sweep (a8483c23) changed it: the step-5 "Round claim" subsection and its checklist gate are gone, Path C is one artifact where it was two, and the scan of prior decisions is now a search, not a full read. The other four skill and workflow files changed that day, and decision 012's dated note, are wording only. The same sample takes it.
  2026-12-14 (iteration 2026-12-15-0743 UTC): step 4b fired on `skills/code-review/SKILL.md` as the fact-check report names fix (9e746c8f) changed it: the fact-check stage's merged report, its three replicates and its submitted-claims file now carry the review's date and branch slug, and the stale-replicate guard names three files exactly where it used a glob. The same sample takes it: every skill, workflow and brief that reads or writes a review report by its old fixed name. `workflows/review-fix-loop.md` (421dfef9: the paragraph naming the fix-drift model) is wording only.
  2026-12-15 (iteration 2026-12-15-1824 UTC): step 4b fired twice. The model running the cycle changed (claude-opus-5-5 now, claude-fable-5-2 in the last full block, 2026-12-15-0809). And `skills/dev-cycle/SKILL.md` as aea56a73 (Q-477 [1]) changed it: step 8 bounds "review by choice" with four things that are not reasons, a Rules clause scopes the "needs the owner" test to asking before an act, and step 6 moves a brief merged in step 7 only in the next iteration. The same sample takes both; this cycle's trigger verdicts were decided afresh on this model.
  2026-12-21 (iteration 2026-12-22-0014 UTC): step 4b fired on a model change: this cycle ran on claude-opus-5-6, the last full block (2026-12-16-0008) on claude-opus-5-5. All 33 trigger verdicts were decided afresh on this model and none moved to fired. The same sample takes it.
  2026-12-21 (iteration 2026-12-22-0127 UTC): step 4b fired on a drift finding in the merged design pass on merge entries (ab6ef295, `docs/working/research-2026-12-22-single-live-option-entries.md`, "Match"): options 2 and 12 were dropped and option 7 kept with the same partial mark on the hard columns, so only soft ones (S10; S3 and S8) separate them; and a hard constraint labelled "this brief" (C3, a wrong label must not read as clearance) alone dropped option 1, though the brief asks only for the cost of a wrong label. The pick does not turn on either: 6 beat 7 on other grounds. The same sample takes it; `constraints-builder`'s amend mode is the way to revise the file if the audit finds a pattern.
  2026-12-22 (iteration 2026-12-22-2140 UTC): step 4b fired on `skills/dev-cycle/SKILL.md` (6977b1a4), `skills/code-review/SKILL.md` (411fa72c, 20ad388c) and one sentence of `workflows/review-fix-loop.md` (20ad388c), and on a drift finding in 411fa72c's research doc (`docs/working/research-2026-12-15-critic-report-names.md`, D1): hard lines the brief made (B1, no two reviews collide; B2, a loop's names pass the gate's rule), not lines of `docs/constraints.md`, pruned every option but the pick. The pick stands. The same sample takes them.
  2026-12-23 (iteration 2026-12-24-0313 UTC): step 4b fired on a drift finding: in the baseline arm merged at d579db1d (`docs/working/research-2026-12-15-no-workflow-baseline-arm.md` lines 30 and 40), soft constraints S5, S3 and S8 pruned options, where a soft line should only rank them. The audit samples it, and uses the `constraints-builder` skill's amend mode for any change to `docs/constraints.md`. The owner sets its scope and timing.
- **Record out-of-cycle session answers through `--answered`.** Signal: 4306aa88 (the owner's
  Q-281..284 answers, recorded on a hand branch) read as `other` in `--main-log`, making
  iteration 2026-11-13-2237 a full cycle with a health run.
- **Align the record template's `8.` line with step 8's new rule.** Signal: Q-289's loop kept
  the template's old wording because changing it needs a migration line in
  `scripts/lib/migrations.sh`; `docs/working/seed-build-loop-handoff.md:81` also restates the
  old "Take the Now items" rule. After Q-289 merges.
- **The board treats a repo with no `docs/working/` as not tracked.** Signal: Q-280's
  first host run exited 1 on a registered repo that is not a coding project. Status quo
  first: the owner comments that registry line out with `#`; build only if a second such
  repo appears.
- **Keep a release entry's live-check history in a linked working doc.** Signal: iteration
  2026-11-12-1944 rewrote Q-273's release notes around four dated paragraphs it had to keep.
- **Repeat the self-answer measurement in another repo.** Signal: the owner's note on
  Q-274 (2026-11-11): "I do expect this repo to be unusually hard to answer questions in,
  so a survey of other repos might change the numbers." The measurement doc
  (`docs/working/research-2026-11-11-self-answer-measure.md`, section 9.5) prices it: about
  1.3 million tokens plus review for the full count, or a read of the other repo's last 14
  hand-written entries for the cheap one. It needs a session in that repo, since no
  session here reads another checkout.

- **`scripts/run-tests.sh` runs the confinement probe and confines itself when it can.**
  Signal: the confine-tests research (be12889c); S4 ranks a script over brief prose.
- **A Landlock tier in `scripts/confine-tests.sh`.** Signal: the same research found
  Landlock ABI 7 works unprivileged here and blocks a child's outgoing TCP (not UDP, and by
  port only), which partly refutes decision 017's finding 1. Needs a 017 amendment.

- **Give a decision's runtime-log trigger a readable route.** Signal: decision 039's trigger names `/run/cc-sni-proxy/proxy.log`, which `--check-path` always refuses as untracked, so the cycle can only ever answer "cannot tell". Either a read-only runtime-log allowance, or the log's FAIL count in Q-255's paste. Gate code if the former.
  2026-11-25: the owner chose the first route (Q-376 line B7: "let it read"): a read-only allowance for that one runtime log, not a line in the release paste. Ready to brief: Next item 3(d).
- **Skip the health rerun for docs-only `other` commits.** Signal: adb22f4d cost a full run;
  effb8587 (2026-11-24, docs only) cost another.
- **One more read when a review loop's last round changed gate code.** Signal: Q-271's
  release paste changed shape in each of three rounds, and the third went to the owner
  unread. A choice among remedies: flag for `divergent-design`.
  2026-11-25: parked by the owner (Q-376 line B3: "Park the rest for now"). Nothing is built, and the cycle does not ask again unless the problem behind it comes back.
- **Size a brief against what its review costs.** Signal: three small units on 2026-11-10
  each spent 1.3M to 2.0M subagent tokens on review. Feeds Q-270.
  2026-11-25: parked by the owner (Q-376 line B4: "Park the rest for now"). Nothing is built, and the cycle does not ask again unless the problem behind it comes back. Its question (a lighter review for a small unit) was put to the owner as Q-384 once the measurement had run, and the answer was [1], restore the policy: no lighter review for a small unit.
- **The batch-routing reminder fires on a subagent's hand-back.** Signal: four hand-back
  reports on 2026-11-10 each got the "multiple independent tasks" reminder.
  2026-11-25: Q-376 line A5 proposed dropping this; it is not dropped. The owner asked whether "no signal" covered other repos' harness feedback. The audit had not read those files; a read of all three in `docs/working/feedback/` (entries dated to 2026-11-20) found no entry on this. It stays until the owner says drop.

- **Dropped 2026-10-30: Q-168's remote-name parsing branch** (`fix/q096b-exit-scan-remote-names`,
  75d08a94). Reason: Q-238 [1]. Every route it closes needs launch-time state, outside Q-172
  [2]'s boundary; the guide lists them as known routes. The branch stays unmerged as reference.

- **A hermetic test for the interview profile's preflight.** Signal: no test covers
  `profiles/interview/` (spot-check of be464869); pairs with Next 4.

- **Union-merge the append-only review logs.** Signal: on 2026-10-15 every pair of finished
  units conflicted only in `docs/reviews/override-log.md` (and earlier in
  `failure-patterns.md`), so each landing needs a hand-built `merge/*` branch. A
  `merge=union` attribute for those files would land the rows without a merge branch.
  `.gitattributes` is a truth file and install.sh's archive reads it, so this is your call.
  2026-11-25: the owner's call is given (Q-376 line B5: "yes"). Ready to brief: Next item 3(c).
- **Move claude-home payload assembly behind a workflows-owned entrypoint (036 [11]).**
  Signal: Q-107. 036's second-consumer trigger fired, but the seam is not met. The seven
  source paths are in `install.sh:135`, and a second copy of the names, with no parity test, is in
  `link-claude-home.sh:50`. The named harm is already mitigated (one shared `git archive`
  assembly), so this is low priority. First step, the cheap half: a test that `ENTRIES`
  equals the names from `CLAUDE_HOME_SRC`, or have the linker read `.manifest`. The full move
  to `scripts/build-payload.sh` is about half a day plus a host live-verify.
- **cc-push refuses a `#` word, and the remaining guide notes go.** Signal: the
  one-workspace review (C8, A3, K1–K6). `cc-push # --yes` reads the note's later words as
  flags (it fails safe today, at find_checkout). The guide example blocks still end in
  `# note`, which now exits 2 when pasted. First step: cc-push's guard (a host tool, so
  `Host-tool-tested:`), plus converting the guides' notes to own-line comments.
  2026-11-25: the guides half is In flight (brief `docs/working/briefs/2026-11-25-guides-pasted-examples.md`); the cc-push guard (a host tool) remains.
- **`guard-trusted-writes.py`'s `ask` can turn a Bash deny into a prompt.** Signal: Q-092's
  pre-mortem (F8). On a web-tainted session it emits `ask` for a Bash write to a SOFT-tier
  target, and per #39344 an `ask` overrides a matching deny. "Never asks" holds for the
  auto-approve hook only. First step: confirm with Q-176's setup whether an `ask` beats a deny
  on 2.1.300, then decide whether the guard should emit `deny` there instead.
  2026-12-14 (iteration 2026-12-15-0725 UTC): answered for headless runs on Claude Code 2.1.347 by the permission re-test merged at ba636a44: a hook `ask` does not override a Bash deny rule there (its P1), so the guard can keep answering `ask` on its soft tier. Not checked on the interactive screen, and for one version only: watch Q-476 re-runs it when the version moves, with the case no probe covered (an `Edit(...)` deny on a Bash write while a hook answers `ask`).
- **Show bidi and zero-width characters in install review diffs.** Signal: Q-106's review
  (rubric A5). `vis` passes U+202A–202E, U+2066–2069 and zero-width characters, so on some
  terminals a crafted line in a review diff can display reordered. Pre-existing; Q-106 only
  extends it to the settings diff. First step: extend `vis` in install.sh, with a test.
  2026-11-25: parked by the owner (Q-376 line B9: "Park the rest for now"). Nothing is built, and the cycle does not ask again unless the problem behind it comes back.
- **A launcher flag to refresh the cached Claude Code layer.** Signal: the doc-drift review
  (C3). A recreated container goes back to the image's Claude Code version until
  auto-update runs; something like `--probe-only --no-cache` would rebuild that layer.
  2026-12-21: seen in use: a host run of Q-474's paste printed 2.1.316 for the image while the running container was on 2.1.354.
  2026-11-25: Q-376 line A1 proposed dropping this; it is not dropped. The owner asked whether "no signal" covered other repos' harness feedback. The audit had not read those files; a read of all three in `docs/working/feedback/` (entries dated to 2026-11-20) found no entry on this. It stays until the owner says drop.

- **An audit-dimension menu, extendable per project.** Signal: your answer 3 (audits get an
  explicit trigger and a menu of dimensions, like the review critics); step 4b names
  triggers, and its only named dimension is D2's constraints one.
  2026-11-25: Q-376 line A6 proposed dropping this; it is not dropped. The owner asked whether "no signal" covered other repos' harness feedback. The audit had not read those files; a read of all three in `docs/working/feedback/` (entries dated to 2026-11-20) found no entry on this. It stays until the owner says drop.
- **Brainstorm confidence routing.** Signal: your answer 4 (ideas with no downside at 90%+
  confidence go to the roadmap, ~70% ones to the questions doc); the hard-constraints half
  is now D2's `docs/constraints.md`.
  2026-11-25: parked by the owner (Q-376 line B8: "Park the rest for now"). Nothing is built, and the cycle does not ask again unless the problem behind it comes back.
- **The rest of the build-loop audit.** Signal: plan D13 built only `--main-log`'s check of
  what moved main; re-running the N and S rules over past gate merges is not built.
  2026-11-25: Q-376 line A3 proposed dropping this; it is not dropped. The owner asked whether "no signal" covered other repos' harness feedback. The audit had not read those files; a read of all three in `docs/working/feedback/` (entries dated to 2026-11-20) found no entry on this. It stays until the owner says drop.
- **Build-loop future directions (plan D4, D5).** Signal: your 2026-10-04 walk-through. Send
  a refused self-merge back to its loop once before asking you; take the fixed floor itself
  from per-project settings.
  2026-11-25 (Ideas audit): the send-back half is built (723fae67, for a conflict with main and for a missing failure-pattern line); the per-project floor remains, asked in Q-376 (line A4).
  2026-11-25: Q-376 line A4 proposed dropping the unbuilt half (a project's settings shrinking the list of paths that always need review) because "no repo has asked for it". That was wrong as worded, and it is not dropped: philosophy-research F-008 (2026-11-01, `docs/working/feedback/philosophy-research.md`) asked for a per-repo setting that marks floor directories as routine output, after the floor turned eight self-merge units into merge entries. That friction was fixed another way (`docs/thoughts/` left the floor's record list), so no friction is open today. It stays until the owner says drop.
- **install.sh's archive honors replace refs.** Signal: U5's security review i2 F2:
  `repo_git` does not switch replace refs off and `git_state_gate` does not check
  `refs/replace/` (nor a `core.attributesFile` in the repository's or worktree's config, U5 final and narrow security F1), so `.manifest` can record a commit whose content the image does not
  hold (`docs/reviews/security-review-2026-10-14-u5-i2.md`). Q-156's paste refuses replace
  refs for its own release; a decision-035 boundary change, so its own unit.
  2026-11-25: parked by the owner (Q-376 line B9: "Park the rest for now"). Nothing is built, and the cycle does not ask again unless the problem behind it comes back.
- **live-verify-gate: commits it does not see (Q-089 B security F3-F5).** Signal: a
  `git commit <path>`, `-o` or `-i` commits unstaged gated changes with no trailer; a
  `git -C <dir> commit` (how orchestrators commit into `.claude/wt-*`) is checked against
  the hook's cwd; a shebang edit passes as comment-only. Each fails closed at runtime (the
  bless diff, `verify_host_tools`). Also (iteration-3 security F3, F4): a non-ASCII path is
  quoted in `--name-only` output under the default `core.quotePath` and misses the anchors
  (read with `-z`); `diff.relative` with the hook run from a subdirectory drops paths
  (`--no-relative`). `docs/reviews/security-review-2026-10-14-q089b.md`, `-it3.md`.
  2026-11-25: its `git -C` clause was tested (42e61464, Done): the hook does not see such commits. The owner's choice of what follows is Q-379; the Idea's other clauses stay here.
  2026-11-25: the owner answered Q-379 with [1] (leave the hook, say so, watch); the work is Next item 2. The watch it files reopens this Idea.
- **One owner for "the install dir" in cc-isolated (Q-089 A1 architecture F1, rubric C1).**
  Signal: bless/`--list` use `config_dir()` while the pre-source check uses the launcher's own
  dir; every hint now names the right dir, but an installed copy could assert the two agree
  and refuse once on a mismatch.
  2026-11-25: Q-376 line A2 proposed dropping this; it is not dropped. The owner asked whether "no signal" covered other repos' harness feedback. The audit had not read those files; a read of all three in `docs/working/feedback/` (entries dated to 2026-11-20) found no entry on this. It stays until the owner says drop.
- **Scoped deep audit** (step 4b). Signal: cycle 2026-10-02's deep-audit triggers fired —
  8 router skills and the dev-cycle skill added in the window, and no earlier cycle record
  to compare the model with. Scope and timing are the user's; runs on its own branch.
  Fired again 2026-10-15: `skills/dev-cycle/SKILL.md` rewritten as the orchestrator
  (U4b1, U4b2, U4c), plus code-review, pr-prep, RPI and onboarding changes in the window.
  Fired again 2026-10-30: `skills/dev-cycle/SKILL.md` changed by decision 040 unit 3
  (01022de2, Q-235 [1]).
  Not fired 2026-10-17: five skill and workflow files changed, 53 lines added in all.
  Fired again 2026-10-20: the `constraints-builder` skill added (`SKILL.md` and two
  references, 539 lines; 512a1512 and 55e0bdac), a new skill no audit has read. The
  dev-cycle skill and onboarding workflow changed by 9 lines between them.
  Fired again 2026-10-20 (iteration 2344): `constraints-builder` revised (rev2, ec86e1fd;
  93 changed lines in SKILL.md, plus two references) and `skills/dev-cycle/SKILL.md` (87)
  (d120b2dc, f858482f: fewer stops, merged-branch deletion, `other` commits no longer
  stop). Decision 039 (pin the resolver to phase A) is added; not a major design decision.
  Drift finding (step 4, 43762305): the loop's Path A decision pruned options with soft
  lines S3, S5 and S9, and S9 was gone from `docs/constraints.md` (2620b419) before the
  merge. The pick stands (A dominates), but the audit should check that loops rank with S
  lines rather than prune with them; revise the file with the `constraints-builder` skill's
  amend mode.
  Fired again 2026-10-28: decision 040 (the questions doc holds only owner items) is a major
  design decision that changes the dev cycle's steps 2 and 3 in three gate units; an audit
  reads best after unit 3 lands. Drift finding again 2026-10-28 (step 4, 68287ee2): the
  fix-drift loop's Path A record pruned option D on S8/S1 (soft) beside a trust-boundary
  reason, and E on S2 beside the brief's own rule; the pick (C) stands. Same class as
  43762305: the audit should check that loops rank with S lines rather than prune.
  Fired again 2026-11-01: `skills/dev-cycle/SKILL.md` and the gate scripts changed by
  restriction-audit unit 1 (63ba32e9, Q-245 [1]; 23 SKILL.md lines), plus small pr-prep,
  RPI and onboarding edits. Best read after units 2-7 land, since they rewrite the same
  passages. No drift finding: unit 1's Path A record prunes on H1/H2 and uses S1/S3/S6 to
  rank among options that meet them.
  Fired again 2026-11-02: units 2 and 3 merged (242081af, 78dad60b; Q-248, Q-249), changing
  `skills/dev-cycle/SKILL.md`, code-review, security-reviewer, constraints-builder, RPI, the
  pr-prep and review-fix-loop workflows. Still best read after units 4-7 land.
  Fired again 2026-11-02 (iteration 1803): unit 4 merged (3019016a, Q-250 [1]), changing
  `skills/dev-cycle/SKILL.md`, draft-review and a constraints-builder reference. No drift
  finding: its Path A record prunes on H2 and on the brief's own motive. Still best read
  after units 5-7 land.
  Fired again 2026-10-29 (iteration 2026-10-30-0035): `skills/dev-cycle/SKILL.md` gained
  step 1b (6f364ba6, convention migrations), and a third drift finding (step 4, 6ee39f24):
  the watching-file loop's Path A record marks options 4 and 6 as failing on soft lines
  only (S10, S8; S3, S11) and calls its pick "the only candidate with no hard or brief
  failure", which 4 and 6 also were. The pick (2) stands. Same class: revise with the
  `constraints-builder` skill's amend mode, or have the divergent-design table keep hard
  fails and soft costs in separate columns.
  Fired again 2026-12-25 (iteration 2026-12-26-0146): the global instructions cut from 39 KB to
  13 KB (c9669a5f, decision-log row 98), and `skills/dev-cycle/SKILL.md` step 7 changed (0cba36d7,
  about 70 lines). No drift finding: that loop's Path A record weighed soft lines and pruned on none.
  Fired again 2026-12-29 (iteration 2026-12-29-1948): `skills/dev-cycle/SKILL.md` gained the
  owner's go before each build (ecd983c8), and `skills/code-review/SKILL.md` with
  `workflows/review-fix-loop.md` a smaller review for text-only changes (e14b31f8).
- **Usage log records host vs container.** Signal: decisions 015 T4 and 014 T1 are "cannot
  tell" for lack of the field (cycle 2026-10-02).
- **Doc-freshness check: refresh the 7 stale docs or loosen the heuristic.** Signal: health
  check 11 shows 7/7 stale, 0 fresh (8/8 on 2026-10-20). A choice among 3+ remedies: flag
  for `divergent-design`.
- **Fixtures for dev-cycle and the 9 other unfixtured skills.** Signal: health check 9. The
  report-dependent half waits on Q-067.
  2026-11-25: parked by the owner (Q-376 line B11: "Park the rest for now"). Nothing is built, and the cycle does not ask again unless the problem behind it comes back.
- **Retire the stale idea-source row in `docs/dev-cycle.md`.** Signal: its only file is a
  March 2026 DD whose survivors have shipped.
- **Author adjudication of Contested-Soundness rubric rows.** Signal: decision 028 T3 can't
  be decided without it (~6 rows, none adjudicated).
  2026-11-25: Q-376 line B12 asked whether "fixed" on a contested row counts as the owner accepting the finding. The owner: "no, I don't know what that is". Read as: nothing counts as accepted, so decision 028's trigger is not closed off, and the Idea is parked with the rest. What it is was explained in session; the line as filed did not say.
- **Narrow code-review's "default whenever a PR is prepared" description.** Signal: it
  overlaps the pr-prep router (override log, deferred from log row 66's review).
- **Finish skill-format-audit F1: drop `when:` repo-wide and from
  `divergent-design-router.bats`.** Signal: override log, deferred from log row 66's review.
  2026-11-25: parked by the owner (Q-376 line B11: "Park the rest for now"). Nothing is built, and the cycle does not ask again unless the problem behind it comes back.
- **Review artifacts collide across branches.** Signal: merging the row-66 branch hit
  conflicts on `code-fact-check-report-r*.md` (undated, so any two branches collide) and
  add/add conflicts on `*-review-<date>.md` (any two branches reviewed the same day).
- **The digest shows unlanded cycle branches.** Signal: `chore/dev-cycle-2026-10-15-0357`
  held Q-162 to Q-177 and a cycle record, none on main, so the digest and `next-id` could not
  see them (Q-178). List unmerged `chore/dev-cycle-*` branches with the entry IDs they add.
- **The release entry misses self-merges outside gate code.** Signal: cycle 2026-10-20's
  spot-check of f8d5217f. `docs/dev-cycle.md` says the `image-lag` entry flags self-merged
  subjects, but step 0.1 files that entry only when GATE_CODE's paths differ from the image,
  so a self-merged `devcontainer-config/install.sh` or `test/` change reaches a host
  install unflagged. Either file the entry when `devcontainer-config/` differs too, or
  narrow the prose.
  2026-11-25: parked by the owner (Q-376 line B6: "Park the rest for now"). Nothing is built, and the cycle does not ask again unless the problem behind it comes back.

- **Reader-test high-stakes owner entries before filing** (brainstorm 2026-11-18). Signal: Q-278's
  misread (`docs/working/reader-testing/q278-2026-11-18/findings.md`, C1): both simulated readers
  caught the script's name and the owner did not. Light tier, against `docs/audiences/owner.md`, only
  for an entry that reopens a hard constraint or follows a misread; waits on the Q-278 rewrite's own
  test, which tries it once.
  2026-11-25: the owner's call is given (Q-376 line B10: "yes"). Ready to brief: Next item 3(e). The same message is a second signal for it: Q-376 itself reached the owner as 28 lines in one entry, which they called "a terrible way to present questions to me", and one line (B12) they could not answer because it did not say what the thing was.
- **Flag an entry whose subject is named once, then replaced by a near-synonym** (brainstorm
  2026-11-18). Signal: the owner profile's decider note on Q-278.
- **Hold the reader-testing skills until a second real session** (brainstorm 2026-11-18). Signal:
  ded17c89's lessons each rest on one contaminated session (its Confidence: medium note). Do nothing
  until a second session reports.
- **Name a finished iteration's leftover worktrees at step 0.3** (brainstorm 2026-12-01). Signal:
  iteration 2026-12-01-1858 found `wt-dev-cycle-2026-11-27-0025` and its health checkout
  still registered, both at main 26824ebe, with no record block naming 0025: an iteration that
  stopped before its land left them, and only `worktree list` shows them. Step 0.3 could name
  any `wt-dev-cycle-*` whose branch has no commits beyond main and whose time no record names,
  for the user to remove. A few lines in `skills/dev-cycle/SKILL.md`.
- **Tell a stalled loop from a suspended host** (brainstorm 2026-12-01, iteration
  2026-12-02-0003). Signal: the one-decision-entries loop's `timeout 540` wait returned four
  hours after its call (19:43 to 23:45 UTC on 2026-12-01), most likely the host asleep, and
  neither the loop nor the record shows the gap. A step 7 note, when a working loop's last
  tool result came far past its call's own timeout, would keep such a gap from reading as a
  stall. Needs a look at what step 7 can read of a loop's transcript first.

- **The commit helper can commit a tree the tests did not see** (from the egress loop's "For the dev cycle" item 4, merged b0570f92). Signal: the helper stages what the child's ignore rules allow, Gate 1e (the self-improvement loop's test gate) tests the worktree, and nothing refuses files left behind, so a test pass can rest on a file the commit lacks. `guides/validation-gates.md` now says so; the fix (a refusal, the lib header's wording, the guide's Gate 1e section) is a unit of its own.
- **Two rubric-reader edge cases the every-pass loop noted on code it did not change** (from its marker). Signal: control bytes in an open row's Status cell reach the gate's open line, and a tab in a row's ID cell would shift fields (`scripts/lib/rubric-check.sh`).
- **Name the last small skips in the health check.** Signal: the build merged at 693c714b (`docs/working/research-2026-12-23-health-check-silent-gaps.md`, "For the dev cycle"); no file in the repo triggers one today. Would change: a dangling or symlinked skill, hook, fixture or shell file is named; check 4 stops taking a fixture named only in a comment as covered; check 8 names a wiring entry with an empty `command`; the older `|| true` lines in checks 1, 2, 3 and 13 stop hiding a tool that fails partway. Worth doing when one of them is seen, or beside other work in that file.
- **One shared listing helper for `scripts/health-check.sh` and `scripts/run-tests.sh`.** Signal: the build merged at 693c714b (`docs/working/research-2026-12-23-health-check-silent-gaps.md`, "For the dev cycle"): the same three-tries listing now exists in both. Would change: a helper in `scripts/lib/`, which is gate code, so a review unit.
- **A build's question that rests on a measured loss says which sizes it measured.** Signal: Q-507 told the owner a program could lose "up to about 64 KB more", measured on 200,000-byte answers only; at 1 MB and more it was several hundred KB, and Q-513 had to ask again. Would change: one sentence in the build loops' prompt (`scripts/build-loop.sh`, gate code, so it rides with a review unit that touches it): a figure given to the owner names the range tested, and says "not tested" beyond it.
- **The document-freshness check misses three more list shapes.** Signal: the build merged at 7f5cd16d (`docs/working/research-2026-12-23-health-check-load-and-skips.md`, "For the dev cycle"). Would change: check 11 of `scripts/health-check.sh` reads the second line of a list that wraps, warns about a `Last verified` date in the future, and keeps a `[ab]` glob whole. Worth doing when a document here has one; none does today.
- **The dispatch land refuses a brief with no `Dispatched:` line.** Signal: iteration 2026-12-23-0311 recorded "dispatched 1" and left the line off the brief, so the count that caps re-dispatches read 0 until the next iteration noticed. Would change: `build-loop.sh --cycle-diff` compares the last block's `10.` line with each brief it names (gate code, a review unit).
- **Re-dispatch a loop that stopped only because a subagent hung, without asking.** Signal: twice a review subagent never reported and the loop stopped at its 30-minute cap, once each in Q-427 (answered [1], re-dispatch) and Q-502; the second loop's marker says nothing needs the owner. Would change: the loop's prompt gives that stop a fixed reason, and step 7 sends such a brief back by itself, as it does after a conflict, under the same cap on dispatches (gate code and the skill, a review unit). 2026-12-23 (iteration 2026-12-23-0846 UTC): a third time (Q-505), and the cause of the last two is found (In flight, "stop build loops hanging on an approval nobody sees"). Weigh this again once that fix is live; it may leave nothing to re-dispatch. 2026-12-23 (iteration 2026-12-23-1038 UTC): a cheaper route worked once: stop the hung agent by its ID, then message it, and it goes on with its context, using no dispatch. It helps only while the session that started the agent still runs.
- **A line that only looks like a range must not leave an old answer standing.** Signal: review pass 1 of the refused-range-line loop (`docs/working/research-2026-12-22-refused-range-line-conflict.md`, "For the dev cycle", on its branch until Q-503 merges it) ran it: `Q-1-2: [2]` or `Q-1...2: [2]` leaves a recorded [1] standing in silence, on main too. No answers file holds one. Would change: an answered entry is skipped when such a line's two numbers span it and another option leads its text (gate code, a review unit; wait for the merge of Q-503).
- **Name an agent that has waited over ten minutes on one tool call.** Signal: the cycle reported loops as running while their reviewers waited on an approval (watch Q-346, met 2026-12-23; `docs/working/research-2026-11-20-harness-feedback-triage.md` proposed a read of the transcript's last line). Would change: that read in step 7 of the dev-cycle skill, by a script mode (gate code, review). Do it only if the guard fix leaves other prompts that can hang an agent. 2026-12-23 (iteration 2026-12-23-0938 UTC): a second use: the loop in Q-506 looked at its silent reviewer, saw that the last call had returned, and reported "not waiting on an approval"; a second call sent beside it was still pending. So the read must look for any call with no result, not at the last line alone. 2026-12-23 (iteration 2026-12-23-1038 UTC): a third use: the proxy loop's own command had been pending since 09:40 UTC, and the iteration at 10:06 still recorded that loop as running. A scratch script that lists every call with no result found it in seconds.
- **The cycle does not dispatch a skill-editing build from a session that has fetched web pages.** Signal: checked at iteration 2026-12-23-0920: the write guard answers "ask" to an edit of `skills/dev-cycle/SKILL.md` in a build's worktree with this session's ID, and has no opinion with an ID that fetched nothing. Would change: step 10 of the dev-cycle skill, or whatever the build in flight on hung approvals picks (`docs/working/briefs/2026-12-23-loops-stuck-on-approval.md`); decide after it merges.
- **The network proxy's name pattern accepts a newline at the end of a name.** Signal: the proxy research (920f8ecb, "For the dev cycle"): `devcontainer-config/cc-sni-proxy.py:58` ends in `$`, so one refusal line in its log can split in two. By the loop's account it forges nothing useful. Would change: one character class or `\Z` and a test; an enforcement file, so it needs its own `Live-verified:` trailer.
- **Build briefs that need no web page say "fetch nothing".** Signal: the write guard's web-fetch mark is per session, so one research loop's fetch put 13 commands of other agents on hold on 2026-12-23 (UTC) and stopped three builds (Q-502, Q-505, Q-506). Would change: one line in a brief whose work needs no web page, written by the cycle, and a brief that needs one runs last or alone. Costs nothing to try by hand from the next session's first brief.
- **Say that `/clear` ends the write guard's web-fetch mark, and check it by the current session ID.** Signal: iteration 2026-12-23-1536. Two builds had been held for "a new session"; the owner's `/clear` was enough, because it gives the session a new ID and the mark is per ID. The task folder still carries the old, marked ID, so a check by that path gives the wrong answer; `CLAUDE_CODE_SESSION_ID` and the agents' transcripts carry the new one. Would change: one or two sentences beside the Idea "The cycle does not dispatch a skill-editing build from a session that has fetched web pages", and in the text the guard's guide has on the mark. It matters only until Q-506's fix lands, so it is dropped with that Idea if that fix removes the need.
- **A time limit for a health check that hangs.** Signal: the dispatch-before-health-ends loop (`feat/dispatch-before-health-ends`, rubric row C1): neither the check nor the cycle's wait for it has a limit once it holds its lock, so a hung run would hold the cycle and every build's own check. No hang is on record. Would change: a limit in `scripts/health-check.sh` or on the cycle's call, well above the longest run seen (about 20 minutes).
- **Move the Claude Code version argument down in the Dockerfile.** Signal: the mod-check build (`docs/working/research-2026-12-22-cc-mod-check-build.md`, "For the dev cycle"): with `ARG CLAUDE_CODE_VERSION` beside the install step, holding a version would not rebuild the layers above it. It costs one full rebuild, so it waits for a change that rebuilds those layers anyway.
- **Two branches waiting to merge do not claim the same failure-pattern number.** Signal: Q-500 and Q-503 both added FP-214; the owner approved both on 2026-12-23, the gate refused the second, and it cost another build run and a second approval (Q-510) for a renumbering. The cycle had seen the clash and only told the owner about it. Would change: before a merge entry is filed, its new FP numbers are compared with those of the other ready branches, and the later branch is sent back to renumber first. A few lines of step 7 of the dev-cycle skill, or a line of `build-loop.sh --check`: gate code either way, so a review unit.
- **Clear or retire the three persona-age warnings in the health check.** Signal: the full run at 3355c928 warns, as every run does, that the personas behind `ai-personas-critique`, `cowen-critique` and `yglesias-critique` were last sampled 234 days ago (its limit is 180). The skill calls a warning printed on every run a bug. Would change: re-sample the personas, raise the limit with a reason, or drop the check. Re-sampling needs web access and a session that build loops do not share, so start by asking whether the age has ever changed a critique.
- **Refuse a test that hides a process from every reader.** Signal: T92 of `test/install-host.bats` made one with `prctl` (`PR_SET_DUMPABLE`), and the installer rightly refused in every other test while it lived, also in other sessions (merged 302af0cc). Would change: a rule in `scripts/hermeticity-lint` that names such a line in a test file; today only a comment above T92 says not to.
- **A script mode that prints the release entry.** Signal: the skill-split design merged at f5271ff8 (`docs/working/research-2026-12-22-dev-cycle-skill-split-design.md`, "For the dev cycle" item 5): 7,229 characters of the dev-cycle skill, needed by 61 of 121 iterations, describe how to write that entry by hand. Would change: `scripts/dev-cycle.sh` gains a mode that prints it, and the prose shrinks.
- **The merge gate prints the commits made after a rubric's `Commit:` line.** Signal: the tech-debt review of the open-points line (`docs/working/research-2026-12-22-merge-entry-open-points.md`), and iterations 2026-12-24-0504 and 0536, which each typed the long git command by hand. Would change: one more advisory line from `scripts/build-loop.sh --check`, so the command can leave step 7 of the dev-cycle skill.
- **A brief that asks for model runs allows for one sample's noise.** Signal: the template-trim build (`docs/working/briefs/2026-12-23-dd-trim-display-template.md`) got one run per test prompt and a re-run only for a cause other than its edit, so one failed prompt became an owner question (Q-525). Would change: step 8 of the dev-cycle skill says that such a brief gives a small budget for repeats on the old and the new text, on one Claude Code version. Wait for a second case.
- **Say when a finished review loop writes `Loop closed at`.** Signal: the same doc, item 2: the rubric's line is written only after a clean pass, so a loop that ends with known issues or with its last findings fixed leaves none, and a branch sent back later cannot skip the cap decision. Would change: `skills/code-review/SKILL.md` step 1 and `skills/code-review/references/rubric.md` cover all the exits. It changes what a later pass reviews, so a review unit. Waits for Q-526.
- **Stop three misreadings in the write guard.** Signal: the write-guard study (`docs/working/research-2026-12-23-write-guard-write-detection.md`): `/home/node/...` read as the command `node`, `install.sh` as `install`, and `>= 2` as a redirect cause 98 of 678 recorded matches in 30 days, 53 of which really fire, and none of the 98 wrote a protected file as far as it could measure. Would change: `hooks/guard-trusted-writes.py`, by the criteria in that doc; it also answers the override log's deferral of the unseen writes (2026-09-21, row A8), and brings one look back a month after its release. Waits for Q-524 (same file); low priority.
- **Let Edit and Write pass a worktree's top-level skill files.** Signal: the same study, decision 3, candidate 4: the ask holds every skill-editing build in a session that has fetched a page. An owner call, to offer with Q-515's build if its answer is [1] or [3], and only after the review-agents item (In flight) is released; the doc lists the costs to show with it.
- **A watch's reading replaces the last "not met" line.** Signal: the open watches are 89 KB, and this cycle needed three reads to get through them; Q-413 (when to carry an approval to a new tip) holds about 60 dated lines and Q-387 (commits with no live-check trailer) about 70, nearly all "Not met". Would change: step 3 of the dev-cycle skill keeps the first reading, any that found something, and the latest. (brainstorm 2026-12-25)
- **Decide again only the revisit triggers whose inputs moved.** Signal: two full cycles on 2026-12-25, an hour apart, each wrote 33 verdicts, none "fired", mostly for the same reasons. Would change: step 2 writes one line for the triggers whose named files, counts or logs did not change since the last full cycle, and a verdict each for the rest. (brainstorm 2026-12-25)
- **Start the health check after approved merges, not before.** Signal: in this iteration the check ran on c9669a5f while the approved merge 0cba36d7 landed minutes later, so the release entry (Q-548) had to say that the newest change is unchecked. Would change: when step 7 will merge an answered entry, that merge comes before step 1's check starts. (brainstorm 2026-12-25)
- **Four small faults left in `scripts/questions.sh`.** `archive` can say it moved an entry it left in place, when the heading's ID part holds a backslash; `check` does not name a heading at another level, indented, or with no space after the marks; `next-id` can give the number of an agent entry that `migrate` just moved out; and `migrate` stops with no message on an unknown route. Signal: the build of 2026-12-29 (`2026-12-29-questions-script-two-fixes`) met them, the first three in its research doc, "For the dev cycle". No case is on record. Would change: one small unit on that script, on top of bd4242ec.

## Done

- **Agent: saved memory can slip past the launcher's review**: merged 133abcee (self-merge, 2026-12-29) after the owner's go (Q-563 [1]), brief `docs/working/briefs/closed/2026-12-29-memory-review-hidden-text.md`. The review shows text that a session's git attributes hid, a keep commits exactly what was shown, and a tree over 500,000 bytes or 5,000 files and folders is moved aside unread. `guides/cc-isolated-usage.md` describes the review. It reaches the host at the next install (Q-566). Two older faults it found, and two stale sentences, are in Ideas.
- **Agent: count what the second and third fact-checks find**: merged 1e21e012 (self-merge, 2026-12-29) after the owner's go (Q-569 [1]), brief `docs/working/briefs/closed/2026-12-29-fact-check-replicates-yield.md`. Keep three runs: 11 of 29 red findings were seen by one run only, and the runs agree on 86% of claims about untouched code, under the 90% that would reopen decision-log row 63.
- **Agent: two faults in the questions script**: merged bd4242ec on Q-565 [1] (2026-12-29) after the owner's go (Q-558 [1]), brief `docs/working/briefs/closed/2026-12-29-questions-script-two-fixes.md`. `next-id` reads only a heading's digits and runs nothing it finds there, and `counts` puts the owner's go questions in a `build go` row. Watch Q-498 counts by that row now. It takes effect at the next install; four smaller faults it met are in Ideas.
- **Agent: the spend figures mean one thing, per run or per build**: merged faf93c5c on Q-562 [1] (2026-12-29) after the owner's go (Q-559 [1]), brief `docs/working/briefs/closed/2026-12-29-spend-figures-one-meaning.md`. Each run of a build gets its own line, the size line of a go question adds up all runs of a build, and a build that ended after its session closed is logged later. It takes effect at the next install.
- **Agent: three edge cases of the smaller review for text-only changes**: merged 0dcb7a3d on Q-561 [1] (2026-12-29) after the owner's go (Q-560 [1]), brief `docs/working/briefs/closed/2026-12-29-text-only-review-edge-cases.md`. A raw log saved as `.md` keeps the smaller review, a late fix no longer restarts the count of fact-check runs, and the rule for a nearly text-only change stands where reviewers are picked. It takes effect at the next install.
- **Agent: a large memory change stops the launcher before its safety scan**: merged 9eefdc89 (self-merge, 2026-12-29) after the owner's go (Q-557 [1]), brief `docs/working/briefs/closed/2026-12-29-memory-review-large-diff.md`. The launcher finishes its review of saved memory however much changed, says what it left out, and goes on to the exit scan; a discard now empties the mounted folder. It reaches the host at the next install, and watch Q-564 checks the discard there. The gaps it found are in In flight.
- **Agent: a launcher test fails now and then because of how it searches output**: merged 92a5c462 (self-merge, 2026-12-29) after the owner's go (Q-556 [1]), brief `docs/working/briefs/closed/2026-12-29-no-early-exit-pipes-in-tests.md`. Its 12 searches in `test/cc-isolated-functions.bats` no longer pipe into a reader that stops early. It also found the launcher fault that is now In flight.
- **Agent: 643 "shared harness changed since generation" warnings in each health check**: merged 1bbcbbea (self-merge, 2026-12-29) after the owner's go (Q-555 [1]), brief `docs/working/briefs/closed/2026-12-29-restamp-reports-no-workflow-arm.md`. The 174 stored reports are stamped again, not generated again, after the build checked that the harness change left them valid; its own health check printed none of the 643.
- **Agent: post-hoc review of four merges**: merged 629e70c1 (self-merge, 2026-12-29) after the owner's go (Q-553 [1]), brief `docs/working/briefs/closed/2026-12-29-post-hoc-review-four-merges.md`. It read the commits of ecd983c85a9f, 998be9ed97d2, 0995b24a78d2 and e14b31f89d6d that no review pass had read. One serious finding, that a later "no" does not always stop a build, is the brief on hold in In flight; the rest are two items in Now.
- **Agent: reconsider starting builds before the health check ends**: decided 2026-12-29, iteration branch `chore/dev-cycle-2026-12-29-2017`: the order stays. Watch Q-509 closed because the first build started before the check ended in only 4 of 7 iterations, each miss a hold for the machine's load. With one build at a time and each waiting for the owner's go, a go given in session still starts its build without waiting for a check of about nine minutes, and the order costs nothing when no build is ready.
- **Brief approval: the owner's go before each build** (Q-493 [1], `docs/human-author/direction-12-28-26.txt`): merged ecd983c8 on the owner's yes in session (2026-12-28), with 998be9ed (the go question says how big a build is likely to be). One build at a time, `[1] go`, `[2] drop` or `[3] hold` on each brief, what each build spent on the record, and a brainstorm only when the owner asks (decision log row 99). It also finishes the Idea "Brainstorm only when Next is short, and gate meta-work dispatch". Installed 2026-12-29.
- **A lighter review for text-only changes** (owner request, 2026-12-28): merged e14b31f8 on the owner's yes in session (2026-12-29). One fact-check run and two critics a pass, at most two passes, or three when the second finds enough (decision log row 100, `docs/working/research-2026-12-28-text-only-review.md`). It also finishes the Idea "A docs-only panel for docs-only scopes".
- **Make the spend log count what a loop really used** (owner request, 2026-12-28): merged 0995b24a on the owner's yes in session (2026-12-28). `scripts/loop-spend.py AGENT_ID` adds up a build and every agent below it. The installed image carries it from 2026-12-29, so the next build is the first with a full figure.
- **Agent: the workflows' push steps match the owner's push rule**: merged 07d589a6 on Q-550 [1] (2026-12-25), brief `docs/working/briefs/closed/2026-12-25-push-rule-in-workflows.md`. It fixes the eight findings of the review of c9669a5f.
- **Agent: a question for the owner with no options table gets a warning**: merged c120f0c6 on Q-551 [1] (2026-12-25), brief `docs/working/briefs/closed/2026-12-25-owner-entry-table-check.md`. Watch Q-552 checks it over the next ten questions.
- **Agent: one command re-checks a new Claude Code version**: merged 924118ce (2026-12-25), brief `docs/working/briefs/closed/2026-12-25-claude-version-reprobe.md`. `scripts/claude-version-reprobe.sh`; watch Q-492 runs it when the version changes. Nothing differs on 2.1.358 from 2.1.354 in the 149 calls both measured.
- **Agent: post-hoc review of c9669a5f7a34**: merged 4d2836c5 (2026-12-25), brief `docs/working/briefs/closed/2026-12-25-post-hoc-review-slim-global.md`. No approval, stop or secrets rule was lost in the shorter global instructions; its eight wording findings went to the push-rule brief (In flight).
- **Agent: a build loop may stop on a wrong brief**: merged 0cba36d7 on Q-547 [1] (2026-12-25), brief `docs/working/briefs/closed/2026-12-25-loop-wrong-brief-stop.md`. A build whose brief rests on something false can stop and say so; the cycle checks the claim and settles it, and asks the owner only when one of their decisions is in doubt. Watch Q-549 checks it after the release.
- **Agent: shorter global instructions**: merged on Q-543 [1] (2026-12-25), branch `feat/slim-global-instructions`, built by hand, reading aid `docs/working/rule-map-2026-12-25-slim-global-instructions.md`. The file every session loads goes from 39 KB to about 13 KB; the detail moved to guides. With it: Q-544 [1] (while the owner is away, push only for a draft pull request) and Q-545 [1] (a build needs review to change `guides/owner-questions.md`). It closes two Ideas: "Trim the global instructions every agent loads" and "The global instructions still say that a review loop runs until clean". It takes effect at the next image install; decision-log row 98 says when to revisit.
- **Agent: sub-agent briefs leave room to push back**: merged befa95ff, self-merge (2026-12-25), brief `docs/working/briefs/closed/2026-12-25-subagent-briefs-push-back.md`. The briefing guide says that "this brief looks wrong" is an acceptable result. Watch Q-546 checks a month after the release whether any prompt uses the line.
- **Agent: the write guard refuses where its question is known to be lost**: merged 84b5b1c1 on Q-542 [1] (2026-12-24), brief `docs/working/briefs/closed/2026-12-24-guard-refuse-by-mode.md`. In `bypassPermissions` mode, or one it does not know, the guard refuses in place of asking. Watch Q-535 checks it after the release; Q-538 (whether the question holds in `auto`) closed unproven on 2026-12-25: nothing was written, but Claude Code's own check stopped the skill first.
- **Agent: a build follows the installed workflow files, not its branch's**: merged cac6033e on Q-541 [1] (2026-12-24), brief `docs/working/briefs/closed/2026-12-24-loops-follow-installed-workflows.md`. A branch can no longer change the steps and end rules of its own review. Watch Q-540 checks it a month after the release.
- **Agent: the build loop's prompt and two workflows point at the installed review rules**: merged 528c71bc on Q-539 [1] (2026-12-24), brief `docs/working/briefs/closed/2026-12-24-loop-prompt-installed-rubric.md`. A build reads the rules that judge its work from a copy its branch cannot edit. Watch Q-540 checks it a month after the release.
- **Agent: in which modes does the write guard's ask hold?**: merged f41a7d8f, self-merge (2026-12-24), brief `docs/working/briefs/closed/2026-12-24-guard-ask-by-mode.md`. The ask is lost in `bypassPermissions` mode for files Claude Code protects itself; `auto` is unproven (Q-538). The guard change it proposes is in Now.
- **Agent: trim the display template in `workflows/divergent-design.md`**: merged 470a7441 on Q-532 [1] (2026-12-24), brief `docs/working/briefs/closed/2026-12-23-dd-trim-display-template.md`. Each surviving option is shown with its downside and test. Watch Q-536 looks for signs that it was a mistake.
- **Agent: the write guard passes scratch files**: merged 27d3f489 on Q-533 [1] (2026-12-24), brief `docs/working/briefs/closed/2026-12-24-guard-pass-scratch-files.md`. Watch Q-535 checks it after the release. Its finding on `bypassPermissions` mode is In flight.
- **Agent: remove the auto-approve hook**: merged 07b3aea5 on Q-534 [1] (2026-12-24), brief `docs/working/briefs/closed/2026-12-24-retire-auto-approve-hook.md`. Watch Q-098 and two Ideas about the hook closed with it; watch Q-535 checks it after the release.
- **Agent: count `scripts/cc-mod-check.sh` as gate code**: merged 490642fb on Q-523 [1] (2026-12-24), brief `docs/working/briefs/closed/2026-12-23-mod-check-gate-code.md`. The script that refuses planted plugins counts as gate code. Q-511 waits for its first live run.
- **Agent: read back the rest of the dev-cycle skill after a summary cuts it**: merged 6b161953 on Q-522 [1] (2026-12-24), brief `docs/working/briefs/closed/2026-12-23-dev-cycle-skill-read-back.md`. After a summary, a cycle checks that it has its whole instructions. Watch Q-530 reads whether it works; unit 2 of the split design (two rare blocks to reference files) waits on that watch.
- **Agent: the write guard misses `>CLAUDE.md` with no space, and five owed failure-pattern entries**: merged 2f5d571a on Q-524 [1] (2026-12-24), brief `docs/working/briefs/closed/2026-12-23-guard-redirect-no-space.md`. The write guard notices `>CLAUDE.md` with no space, and the five owed failure-pattern entries are in. Watch Q-529 checks it after the release.
- **Agent: two texts still give a review loop the old stopping advice**: merged 9482d577 on Q-526 [1] (2026-12-24), brief `docs/working/briefs/closed/2026-12-23-review-loop-exit-texts.md`. Every text a review loop reads about when to stop gives the same rule.
- **Agent: review agents follow the installed skill files**: merged 20fe7a97 on Q-527 [1] (2026-12-24), brief `docs/working/briefs/closed/2026-12-23-review-briefs-installed-skills.md`. Review agents follow the installed skill files. Watch Q-531 counts again a month after the release.
- **Agent: what the write guard takes for a write**: merged 8020f767 (self-merge, 2026-12-23), brief `docs/working/briefs/closed/2026-12-23-write-guard-write-detection.md`. Answer: do not teach the guard new kinds of write; narrow three misreadings later (Ideas). It also led to the brief on review agents and the installed skill files (In flight).
- **Agent: stop build loops hanging on an approval nobody sees**: merged 30f1c08c on Q-518 [1] (2026-12-23), brief `docs/working/briefs/closed/2026-12-23-loops-stuck-on-approval.md`. A background agent's shell command is refused instead of waiting; its Edit or Write can still wait (Q-515). Q-520 checks it after the release.
- **Agent: add the `Open points` line to merge entries**: merged a541fadf on Q-516 [1] (2026-12-23), brief `docs/working/briefs/closed/2026-12-22-merge-entry-open-points.md`. Q-519 watches whether the line is true and useful.
- **Agent: small text corrections left by the 2026-12-21 loops**: the last two, a row of the build-loop plan and a pointer in the threat-model notes, merged a541fadf with the `Open points` line (2026-12-23); the first half merged 34e17cbb.
- **Agent: a no-workflow Opus 5.5 baseline arm before any scaffolding cut** (owner, Q-456 [1]): merged d579db1d on Q-512 [1] (2026-12-23), brief `docs/working/briefs/closed/2026-12-15-no-workflow-baseline-arm.md`. On three design decisions Claude wrote a readable decision with no workflow; the one cut it supports, the display template, is in Now.
- **Agent: keep the network proxy from dropping a connection that still waits for its answer**: merged e90b8a29 on Q-513 [1] (2026-12-23), brief `docs/working/briefs/closed/2026-12-23-sni-proxy-hold-relays.md`. Its check through the real firewall passed on 2026-12-24 (Q-517); the leg from the proxy to a real outside server was not part of it.
- **Agent: one clean pass, or the cap, ends a review loop** (owner, Q-504 [2]): merged cde93201 on Q-514 [1] (2026-12-23), brief `docs/working/briefs/closed/2026-12-23-one-clean-pass-ends-loop.md`. Two texts that still give the old advice are in Now.
- **Agent: design a smaller load for `skills/dev-cycle/SKILL.md`** (owner, 2026-12-09, token brainstorm): merged f5271ff8 (self-merge, 2026-12-23), brief `docs/working/briefs/closed/2026-12-22-dev-cycle-skill-split-design.md`. The skill does not load whole every iteration, as the item said: a `/loop` wakeup adds no copy, and after a summary only its first 60,000 characters return. Its first unit is in Now; the second waits on how the first works.
- **Agent: a red health check says how loaded the machine was, and three more skips are named**: merged 7f5cd16d (self-merge, 2026-12-23), brief `docs/working/briefs/closed/2026-12-23-health-check-load-and-skips.md`. A failing test run now prints how busy the machine was; the document-freshness check names paths and dates it cannot use. The list shapes it still misses are an Idea.
- **Agent: redo the auto-approve hook research from the hook's purpose, approving more**: merged 215145a9 (self-merge, 2026-12-23), brief `docs/working/briefs/closed/2026-12-23-auto-approve-widening.md`. Every recorded stop came from the write guard, not the auto-approve hook. Q-475 (whether to remove the hook) and Q-515 (whether the guard may pass scratch files) ask what to change.
- **Agent: the health check never stops or skips without saying so**: merged 693c714b (self-merge, 2026-12-23), brief `docs/working/briefs/closed/2026-12-23-health-check-silent-gaps.md`. A folder it cannot read now fails it in every check that lists files, and a run that ends early names the check it stopped in. What it left: a load report and three more skips are In flight; the rest are Ideas.
- **Agent: a refused range line must not leave an old answer standing**: merged 519daa01 (approved, Q-510 [1], 2026-12-23), brief `docs/working/briefs/closed/2026-12-22-refused-range-line-conflict.md`. A range line that cannot be read and gives another option than the recorded one now stops the merge.
- **Agent: close three small test gaps**: merged e28e4d97 (self-merge, 2026-12-23), brief `docs/working/briefs/closed/2026-12-23-three-test-gaps.md`. Tests only.
- **Agent: the health check fails when `bats` or `shellcheck` is missing**: merged d720aa15 (self-merge, 2026-12-23), brief `docs/working/briefs/closed/2026-12-23-health-check-missing-tools.md`. A folder it cannot read now fails it too; what it left is In flight as "the health check never stops or skips without saying so".
- **Agent: find out why five installer tests fail only in parallel runs**: merged 302af0cc (self-merge, 2026-12-23), brief `docs/working/briefs/closed/2026-12-23-installer-test-hidden-process.md`. One test hid a process from every reader, so the installer refused in the others; now only that test's installer cannot read it.
- **Agent: lint 8 files at a time in the health check**: merged 7a67210e (self-merge, 2026-12-23), brief `docs/working/briefs/closed/2026-12-23-parallel-shellcheck.md`. The lint's median time fell from 81.4 s to 15.1 s in the build's own runs.
- **Agent: steady the four tests that fail when the clock steps**: merged 0068f977 (self-merge, 2026-12-23), brief `docs/working/briefs/closed/2026-12-23-clock-step-tests.md`. Nine other tests that could miss an edit when the clock steps back were steadied with them.
- **Agent: check at each launch that mods are refused**: merged df82044d (self-merge, 2026-12-23), brief `docs/working/briefs/closed/2026-12-23-mod-check-at-launch.md`. Its first real run is asked for with the release (Q-495, watch Q-511).
- **Agent: dispatch build loops before the health check ends**: merged dba29313 (approved, Q-508 [1], 2026-12-23), brief `docs/working/briefs/closed/2026-12-23-dispatch-before-health-ends.md`. Watch Q-509 counts whether builds start sooner once a release carries it.
- **Agent: build the managed settings file that refuses mods**: merged f54d2405 (approved, Q-501 [1], 2026-12-23), brief `docs/working/briefs/closed/2026-12-22-cc-mod-check-build.md`. No image has been built with it yet (release entry Q-495, watch Q-494). Its second unit, the check at each launch, is In flight.
- **Agent: fix the override-log pre-filter's silent skips (rubric A1, A2)**, and **two records the merged units could not write**: merged 2105ca8b (approved, Q-500 [1], 2026-12-23), brief `docs/working/briefs/closed/2026-12-22-override-log-silent-skips.md`.
- **Agent: make two health-suite tests cheaper and steadier**: merged 15637ffd (self-merge, 2026-12-23), brief `docs/working/briefs/closed/2026-12-23-health-suite-cost-and-clock.md`. Its follow-up, four more tests that a clock step can fail, is in Now.
- **Agent: find out whether the network proxy drops a live connection**: merged 920f8ecb (self-merge, 2026-12-23), brief `docs/working/briefs/closed/2026-12-22-sni-proxy-destroyed-task.md`. It can, once a client has ended its sending side and the server is quiet; the cycle repeated that on loopback with a test of its own. The fix is In flight.
- **Agent: cut what a health run costs the cycle** (the measurement): merged f4b7168d (self-merge, 2026-12-23), brief `docs/working/briefs/closed/2026-12-22-health-run-cost.md`. The cost is the wait before the next dispatch, not the checks. Its units: Now "dispatch build loops before the health check ends", In flight "make two health-suite tests cheaper and steadier", Ideas "Lint 8 files at a time".
- **Agent: check whether the fix discipline cut review passes**: merged 543c06c2 (self-merge, 2026-12-22), brief `docs/working/briefs/closed/2026-12-22-fix-discipline-passes.md`. It did not: a build still takes three passes at the median. Its two follow-ups are Ideas, and Q-504 asks which of the two exit rules holds.
- **Agent: the digest scrub test times out on a loaded machine**: merged 74c84b75 (self-merge, 2026-12-22), brief `docs/working/briefs/closed/2026-12-22-scrub-test-load-flake.md`. The test limits CPU time instead of elapsed time, so a busy machine no longer fails it and a slow scrub still does. The failure-pattern entry it is owed is in Now.
- **Agent: the killed-resume test fails under load**: merged c889167c (self-merge, 2026-12-22), brief `docs/working/briefs/closed/2026-12-22-killed-resume-test-race.md`. The killed test could record itself as failed through bats' exit trap; the fixtures now leave no trap. The failure-pattern entry it earned is in Now.
- **Agent: re-run decision 036's matrix**: merged 10a6c616 (self-merge, 2026-12-22), brief `docs/working/briefs/closed/2026-12-22-decision-036-matrix-rerun.md`. The pick stands: cc-isolated and the workflows stay in one repository. Its notes for the decision record are on the Idea "Collect the notes loops propose for the decision records".
- **Agent: say in the guide and the Android profile that `plugins-artifacts.gradle.org` routes to `plugins.gradle.org`**, with the guide and wiring half of "small text corrections left by the 2026-12-21 loops": merged 34e17cbb (self-merge, 2026-12-22), brief `docs/working/briefs/closed/2026-12-22-hook-and-egress-text-fixes.md`. Text and comments only. Its leftovers: the README sentence and watch Q-393's line were fixed in iteration 2026-12-23-0232; a test name and decision-log row 76 ride with two briefs In flight.
- **Agent: rerun the asks research on 2026-12-09 to 2026-12-20**: merged 11e5293f (self-merge, 2026-12-22), brief `docs/working/briefs/closed/2026-12-22-asks-rerun-2026-12.md`. "No change" again; decision 040's trigger reads as answered by its doc (`docs/working/research-2026-12-22-asks-rerun-2026-12.md`) and watch Q-498. It also filed watch Q-499.
- **Agent: correct the records that still call the 2026-11-07 Android probe pending**: merged d565e86d (Q-491 [1], 2026-12-21), brief `docs/working/briefs/closed/2026-12-15-firewall-residual-gradle-front-end.md`. The two records merged earlier (fa6b1e6e, Q-398); this was the last part, the firewall script's comment on the Gradle front ends.
- **Agent: pre-filter the override log instead of reading it whole**: merged 20ad388c (Q-486 [1], 2026-12-21), brief `docs/working/briefs/closed/2026-12-14-override-log-prefilter.md`. Reviews read only the rows that bear on the change, from the next release. Its rubric rows A1 and A2 are the Now item "fix the override-log pre-filter's silent skips".
- **Git exec-state flag in the digest: the accept rule as a filter on the answer reader**: merged 6977b1a4 (Q-487 [1], 2026-12-21), brief `docs/working/briefs/closed/2026-12-15-git-exec-state-answer-filter.md`. Rider built: the record template says that a day's file holds iterations past UTC midnight. It runs from the next release; its two checks are watch Q-496, and row A32 is a Now item.
- **Agent: per-review names for the critic reports, with a separator no branch slug can contain**: merged 411fa72c (Q-488 [1], 2026-12-21), brief `docs/working/briefs/closed/2026-12-15-critic-report-names.md`. Row A20's note for loops already open: the one open brief, `docs/working/briefs/2026-12-15-no-workflow-baseline-arm.md`, already names its rubric after its brief, so no loop needs the rename.
- **Agent: make `guard-trusted-writes.py` fail closed when its taint check raises**: merged 209ecfdb (Q-490 [1], 2026-12-21), brief `docs/working/briefs/closed/2026-12-15-guard-taint-check-fail-closed.md`. It takes effect at the next install.
- **Agent: correct the guard comments and the guide the Edit-deny probes contradict**: merged 209ecfdb (Q-490 [1], 2026-12-21), brief `docs/working/briefs/closed/2026-12-15-guard-taint-check-fail-closed.md`. Rode with the fail-closed brief (its criterion 4).
- **Agent: narrow the auto-approve hook's two over-approvals** (filed 2026-12-14, step 7, from the permission re-test merged at ba636a44 on Q-466 [1]). Motive: `hooks/auto-approve-allowed-commands.sh` approves two things Claude Code 2.1.347 would not: a command allowed only by a project's allow rules in an untrusted workspace (the re-test's P4b), and a path under an allowed prefix, `bats test/foo.bats` under `Bash(bats test:*)` (P4a) (`docs/working/research-2026-12-15-permission-premises-retest.md`, Summary rows 8 and 9, Proposal item 3). Both changes only narrow access. First step: a review brief (an enforcement file: `Live-verified:` trailer and a pre-mortem) that narrows both and makes the comment-only corrections of the obsolete #39344 premise (Proposal items 1 and 2). Q-475 asks the owner what becomes of the hook; that is history here, not a hold, except that an answer of [2] (retire) before this is briefed closes it unbuilt. Waits for a free slot. 2026-12-15 (iteration 2026-12-15-2345 UTC): the 2.1.348 probe re-run (merged ed166cb5) found a likely third over-approval: fed directly, the hook answers allow for `cp`, `mv`, `install`, `ln -sf`, `sed -i` and `tee` writes to a `$HOME/...` spelling of a path an `Edit(...)` deny covers, when that command is allowed; only the trusted-writes guard's keyword match keeps the shipped denies closed, and it has no answer for `ln -sf` (its TODO A8). Untested: whether Claude Code alone already runs such a write with no hook (`docs/working/research-2026-12-15-probe-rerun-2-1-348.md`; outputs under `runs/probe-rerun-2-1-348-2026-12-15/review/`). The rest of this item's hold (the re-run) is lifted: it waits for a free slot. 2026-12-21 (iteration 2026-12-22-0014 UTC): briefed as `docs/working/briefs/closed/2026-12-22-auto-approve-narrowing.md`, all three over-approvals. Self-merge, not review as first noted here: `hooks/` is neither on the gate's floor nor in the never line, and Q-475 says the narrowing goes ahead whatever its answer. Default 2026-12-21: it lands without a merge entry. 2026-12-21 (iteration 2026-12-22-0127 UTC), two corrections from the 2.1.354 re-run: with no hook, Claude Code itself denies `cp`, `mv`, `sed -i` and `tee` to a plain `$HOME/...` spelling of a denied path, so for those four the hook opens only the other spellings (`${HOME}` and other variables; globs and `~user` for `cp`, `sed -i` and `tee`); and for those four the native deny probably keeps the shipped denies closed too, not only the guard. `install` and `ln -sf` run past an `Edit(...)` deny with no hook at all, so this unit cannot close them. Q-475 told the owner that this change would cost a merge entry; corrected there the same day. 2026-12-21 (iteration 2026-12-22-0252 UTC): self-merged at 54f4eb4c, all three over-approvals closed; three older or newly found ones are options in Q-475. Moved to Done.
- **Agent: close the mod gap the probe confirmed** (filed 2026-12-14, step 7, from the mod-gap probe merged at 406af208 on Q-467 [1]; the second half of triage item A1, `docs/working/triage-2026-12-14-duet-audits.md`). Motive: on Claude Code 2.1.347 a mod (a plugin or skill hooks module loaded at session start) answered the model's read of a file that a deny rule and a PreToolUse hook both refused, and a mod placed in a user skills folder, a trusted project's skills folder or an enabled plugin's folder loads at the next start (`docs/working/research-2026-12-15-mod-gap-probe.md`, findings 2b and 2c). First step: a divergent-design pass over that doc's five candidates and its list of bypass families, then a review brief (hooks, the image and settings wiring are enforcement files: `Live-verified:` trailers and a pre-mortem). The guard's hard rules for the plugin and skills folders and the config audit's gate do not depend on the host paste Q-474; the managed settings file and a root-owned engine install do, and wait for its result. Waits for a free slot (iteration 2026-12-15-0725 UTC: three loops running, three more waiting to go back). 2026-12-21 (iteration 2026-12-22-0014 UTC): held on Q-474 (the host check of the managed settings file) and on the In flight probe re-run. The design's first candidate is that managed file. Q-474's paste, as written, tests the Claude Code baked into the image, which can be older than the changelog's first mention of the key it sets (2.1.328); the re-run also tries the key inside the sandbox. 2026-12-21 (iteration 2026-12-22-0127 UTC): the hold is lifted. The re-run (merged 0298a02f) found that the key works as an option of the built-in policy plugin, through the `--managed-settings` flag, and does nothing at the top level; only the root-owned file form is still untested. Briefed as `docs/working/briefs/closed/2026-12-22-mod-gap-design.md` (design only, self-merge). Q-474's paste is not needed as written. 2026-12-21 (iteration 2026-12-22-0252 UTC): the design self-merged at 46f97a8b; its two build units are the Now item "build the managed settings file that refuses mods". Moved to Done.
- **Bring the threat-model checks and docs in line with Q-350's answers** (owner, 2026-12-03,
  Q-350 R2 [a], R3 [1]). Before the next walkthrough (watch Q-351, on or after 2027-02-20),
  update `docs/working/research-2026-11-20-threat-model-walkthrough-prep.md`, or the brief
  that refreshes it:
  - C2 also checks `.git/hooks` (no active hooks), `git config --show-origin -l` (no
    `core.hooksPath`, `include.path` or `core.fsmonitor`), files git ignores that changed
    since the last walkthrough, and the auto-memory directory
    (`~/.claude/projects/-workspace/memory/`), which persists and is unprotected.
  - C3 records "push blocked: no credentials" as a stated bound (`GH_TOKEN` empty, no
    credential helper, `git push --dry-run` fails) and adds the `RemoteTrigger` and
    `CronList` lists (both empty on 2026-12-03).
  - F21 in `docs/working/plan-build-loop-handoff.md:147` and R2's row name the real bound
    (container, `permissions.deny`, hooks), not "the sandbox".
  - Two prep errors are fixed: R2's bound did not change after acceptance (row 53 was
    amended on 2026-09-27, before Q-103's answer on 10-17), and C8's drift checks did
    find things (about 9 findings since 11-20).
  2026-12-21 (iteration 2026-12-22-0123 UTC): briefed, `docs/working/briefs/closed/2026-12-22-threat-model-checks-refresh.md` (self-merge, a new check sheet that replaces the wrong parts). The F21 and R2 lines of `docs/working/plan-build-loop-handoff.md` come back from it as exact text for a later unit.
  2026-12-21 (iteration 2026-12-22-0208 UTC): the check sheet self-merged at bddeda88; moved to Done. What is left is the Now item "put the corrected threat-model text in the two older docs".
- **Agent: re-run the permission, tool and mod probes on the container's Claude Code 2.1.354** (filed 2026-12-21, step 3, from watch Q-489, met: the container moved past 2.1.348). Motive: the last results hold for 2.1.348 only, and the mod gap item, the auto-approve narrowing and the guard branch in Q-490 rest on them. Adds the rows the last review asked for: whether Claude Code alone runs a `$HOME/...` write that an `Edit(...)` deny covers, and whether the managed mods key works through a launch flag. Brief `docs/working/briefs/closed/2026-12-22-probe-rerun-2-1-354.md` (iteration 2026-12-22-0014 UTC, self-merge). 2026-12-21 (iteration 2026-12-22-0127 UTC): self-merged at 0298a02f; every row that could run again held. Moved to Done.
- **Agent: show on a merge entry when nothing but [1] is live** (filed 2026-12-14, step 2). Motive: decision 040's revisit trigger (`docs/decisions/040-questions-doc-owner-only.md`: the owner again finds the questions file hard to read while it holds only owner routes, "then entry clarity is the problem") fired on the hypothesis record the owner asked for, `docs/working/dd-question-entry-beliefs.md` (62acbc72): on a brief reading the owner could not see what decision most of the 13 entries held. Its first cause is In flight (bound "review by choice"). Its fourth is not: every merge entry gets an "If you say no" line and a three-option table, so an entry with one live option still reads as a judgment (the record's evidence E8). First step: a divergent-design pass on how such an entry should say so (a marker in its question line, a different block in the final message, or no entry at all for it), then a review brief, since step 7 of `skills/dev-cycle/SKILL.md` is gate code. Waits for a free slot, and follows the by-choice brief's merge, which changes the same skill and may leave fewer such entries to mark. 2026-12-21 (iteration 2026-12-22-0014 UTC): no longer held (the by-choice bound merged at aea56a73). The design pass is briefed as `docs/working/briefs/closed/2026-12-22-single-live-option-entries.md` (self-merge, research only); the build that follows is gate code. 2026-12-21 (iteration 2026-12-22-0123 UTC): the design pass self-merged at ab6ef295; its pick is the Now item "add the `Open points` line to merge entries". Brief now `docs/working/briefs/closed/2026-12-22-single-live-option-entries.md`. Spot-check (iteration 2026-12-22-0127 UTC): its count of 11 reads as 10 to a second reader (Q-467 gave a reason of its own for [2] or [3]); the motive stands.
- **Agent: `lite-review.py` crashes when the headless call returns a JSON list** (filed 2026-12-15, step 7, from the owner's Q-472 host run, `docs/human-author/answers-12-15-26.txt:1`). Motive: the fix-drift check a review-fix loop runs after each fix batch failed on the owner's host: `scripts/lite-review.py`, line 289, `env.get("is_error")` raised `AttributeError: 'list' object has no attribute 'get'`, exit 1, so the call's `--output-format json` envelope came back as a list on that Claude Code version (the container moved to 2.1.348 the same day). It fails loudly, not open, but every loop's check is lost until fixed. The same run's flag check passed (`--strict-mcp-config` gave `"mcp_servers":[]`); its comparison call failed on the paste's own quoting (an empty `$f` left the prompt read as the value of `--tools`), so Q-472 stays open for a corrected paste. First step: a review brief (gate-adjacent script, decision-log row 37) that reads a list envelope by its result element, judged by `is_error` and `subtype`, with a bats case from a recorded list envelope, plus the corrected Q-472 paste in its research doc. 2026-12-15 (iteration 2026-12-15-2345 UTC): briefed, `docs/working/briefs/closed/2026-12-15-lite-review-list-envelope.md` (self-merge). Self-merged at 79c1c1b8 (2026-12-15, iteration 2026-12-16-0008 UTC); moves to Done next iteration. Q-472's first paste line was corrected from its research doc. Done at 79c1c1b8 (iteration 2026-12-22-0014 UTC).
- **Agent: re-run the 2.1.347 permission and tool probes on 2.1.348** (filed 2026-12-15, step 3, from watch Q-476, met: the container's Claude Code moved to 2.1.348 on 2026-12-15). Motive: three merged probes, and the Edit-deny probe merged today, hold for 2.1.347 only, and two Now items (the mod gap, the auto-approve hook) and the guard brief rest on them. Re-run, in place: the permission re-test's `run-all.sh` and corpus (`docs/working/research-2026-12-15-permission-premises-retest.md`, adding its uncovered case: an `Edit(...)` deny on a Bash write while a hook answers `ask`), the Edit-deny harness (`runs/edit-deny-probe-2026-12-15/harness/`), and the mod-gap findings (`docs/working/research-2026-12-15-mod-gap-probe.md`); these spend no quota. The which-code-review `skilltool` probe costs about $0.5 of quota, so it is named, not run, unless a later item needs it. First step: a research brief, self-merge, that reports which 2.1.347 results still hold and flags any that changed. 2026-12-15 (iteration 2044): briefed as `docs/working/briefs/closed/2026-12-15-probe-rerun-2-1-348.md` (research, self-merge). 2026-12-15 (iteration 2114): paused at the owner's request (session wind-down) after its first research commit (2c6d94ef), mid-comparison. Re-dispatch next session. 2026-12-15 (iteration 2026-12-15-2345 UTC): self-merged at ed166cb5 (no row changed on 2.1.348; rubric 0 red, 14 amber, none open); successor watch Q-489 filed for the next version. Done: `--check-brief` done at ed166cb5 (self-merge) (2026-12-15, iteration 2026-12-16-0008 UTC).
- **Agent: read a range line in an answers file** (filed 2026-12-14, step 7). Motive: line 9 of the owner's answers file `docs/human-author/answers-12-14-26.txt` reads `Q-463..469: [1]`, the form the cycle's own final message offers for a batch given in session, and `--check-answer` (the gate's answer reader) printed `open` for all seven entries, so six approved merges and one re-dispatch waited for a further line from the owner. First step: a review brief (`check_answer` in `scripts/lib/dev-cycle-read.sh` is gate code, so it ends in a merge entry) that reads `Q-A..B: [N]` in an answers file as option N for each open entry in the range, within the limits the in-session batch already has (a plain option number, never a [4], never an entry that holds its own answer line), and says in `skills/dev-cycle/SKILL.md` step 7 that the form is read. It touches the function the answer-filter brief (In flight) calls, so its brief tells the loop to expect that merge. Brief `docs/working/briefs/closed/2026-12-15-answers-file-range-line.md` (iteration 2026-12-15-0630 UTC, review: `scripts/lib/` and `skills/dev-cycle/` are gate code). Stalled at dee53711 and re-dispatched (dispatch 2, iteration 2026-12-15-1824 UTC). 2026-12-15 (iteration 1934): ready at e6db2690, its last fix (aa7838c0) reviewed by no pass: merge entry Q-485. Done 2026-12-15 (iteration 2114): merged at 24c3eef7 on Q-485 [1] (`docs/human-author/answers-12-15-26.txt:35`); it reaches the gate at the next release.
- **Agent: probe the untested Edit-deny cases before the guard's file-tool tier is questioned** (filed 2026-12-14, step 7, from the same re-test). Motive: the re-test found that on 2.1.347, in headless runs, native deny rules hold for Write and Edit against any hook decision, `..` spellings included, which would let `hooks/guard-trusted-writes.py` drop its own file-tool hard tier; but NotebookEdit, symlinked paths and the guard's real target paths were not probed (P7 used a stand-in directory), and the interactive screen cannot be probed by an agent. Default 2026-12-14: probe first, and file the owner question (shrink the guard's file-tool hard tier to native deny rules?) with the results, not before them. First step: a research brief that extends the re-test's Appendix A harness (quota-free) to those three cases and says what only an interactive run can show. Waits for a free slot. Brief `docs/working/briefs/closed/2026-12-15-edit-deny-untested-cases.md` (iteration 2026-12-15-1907 UTC, self-merge: research doc and run data only, fake-API harness, no quota). Done 2026-12-15 (iteration 2044): self-merged at 37929d33 (`docs/working/research-2026-12-15-edit-deny-untested-cases.md`). On 2.1.347 the deny rules `hooks/wiring.json` ships refused every probed Write, Edit and NotebookEdit on the guard's hard-tier files, whatever the hook answered; the one gap is the old bare-host layout of per-file hook links, where only the guard denies Write. Default 2026-12-15: keep the guard's file-tool hard tier as it is (the doc's option [1] and the status quo; shrinking it would trade a check that still covers the bare-host gap and unprobed linked layouts for less code, with no problem reported), so no owner entry. Two follow-ups are Now items: the guard failing open on a taint-check error, and the comments and guide the probes contradict.
- **Agent: score, then narrow, the fix-drift check's "unverified claim" class** (filed 2026-12-15, step 2). Motive: decision-log row 77 (`docs/decisions/log.md`; it amends decision 031, `docs/decisions/031-review-loop-tier-and-factcheck-policy.md`) says to narrow the class if unverified-claim findings almost always check out. Its trigger fired this iteration (medium confidence): of the 19 such findings whose outcome a fix-drift commit body records since the widening, 18 checked out (9 of 9 in the by-choice loop; 3, 4 and 2 in 4b125397, 5149d84e and c20c7bc9); the one miss, 8f6f1b0c, caught a missing quote. The tally rests on the loops' own reports, and only about 7 of 86 fix-drift commits record outcomes. First step: a research brief that scores the recorded rows against the files (and the replay rows under `runs/fix-drift-replay-2026-12-15/`), then proposes a narrower class for `scripts/lite-review.py --mode fix-drift`; the owner chose the widened check in Q-194 [2], so a change that undoes part of that choice says so in its merge entry. 2026-12-15 (iteration 1934): briefed as `docs/working/briefs/closed/2026-12-15-fix-drift-unverified-claim-score.md` (research, self-merge), the scoring half only. Done 2026-12-15 (iteration 2044): self-merged at e49b9b69 (`docs/working/research-2026-12-15-fix-drift-unverified-claim-score.md`). Scored against the files, 84 of 97 distinct unverified claims held (87%), and 13 were wrong, 5 of them caught by no other pass; every shape the prompt names, with enough rows, holds such a miss (the "other" rows hold none; corrected 2026-12-21), so row 77's trigger ("almost always check out") did not fire on the full count. Default 2026-12-15: keep the class (the doc's recommendation and the status quo, consistent with Q-194 [2]), so no owner entry; its option of recording each claim's file:line for a later re-score went to Ideas.
- **Agent: find the health-check suite that prints `sh: 0: getcwd() failed`** (filed 2026-12-14, step 1). Motive: the health check at 7b2d481c passed (2861 `ok`, no `not ok`), but its log holds 110 lines `sh: 0: getcwd() failed: No such file or directory` among the parallel fast suites, and a warning printed on every run hides a real one. No earlier cycle record names it, so it may have come with the first-open wiring tests (29eb7c4b), whose `ok` lines sit beside it in the log. First step: run the fast suites one at a time with `--tap`, find the suite whose `sh` starts in a directory a test has removed, and give that call a live working directory. Tests only, so a self-merge brief. Waits for a free slot (iteration 2026-12-15-0514 UTC). Brief `docs/working/briefs/closed/2026-12-15-health-check-getcwd-warning.md` (iteration 2026-12-15-1907 UTC, self-merge: tests only; 110 such lines again at cd05da1f). Done 2026-12-15 (iteration 2015): self-merged at dcb6239b. Seven suites left the shell in a temp dir their teardown deleted; bats then ran `rm`, which in a Claude Code shell is a `/bin/sh` script that prints the warning. Each teardown now runs `cd /` first: 0 lines, down from 110.
- **Agent: bound "review by choice" in the dev-cycle skill** (filed 2026-12-14 by hand, at the owner's request, from the hypothesis record `docs/working/dd-question-entry-beliefs.md`, commit 62acbc72). Motive: the 2026-12-14 cycle wrote eight briefs as review "by choice", and six owner merge entries (Q-464 to Q-468, Q-470) exist only because of that label; five of them hold no decision. The cycle's stated reason was that a probe spends the owner's quota and its findings lead to a later change in the owner's files. Neither holds at merge time: a review brief's entry is filed after the loop has spent the quota, and the later unit that edits an owner file is stopped by the self-merge floor on its own. First step: one review brief (`skills/dev-cycle/` is gate code, so it ends in a merge-gate entry) that changes the by-choice sentence at `skills/dev-cycle/SKILL.md:1094` to say what is not a reason (quota the loop will spend; a finding that leads to an owner file; a path the floor already refuses, which is plain review, not by choice) and that the "needs the owner" test at `SKILL.md:128` governs asking before an act, not the merge after it. Observable that could come out negative (constraint S6, `docs/constraints.md`): the count of by-choice briefs over the next ten cycle records, each with a reason outside that list. Not in this unit: the review-fix cap that sends every capped loop to the owner (Q-459, Q-463), which is a written rule in `workflows/review-fix-loop.md` and its own question. Brief `docs/working/briefs/closed/2026-12-15-bound-review-by-choice.md` (iteration 2026-12-15-0514 UTC, review: `skills/dev-cycle/` is gate code). The entries this item named (Q-464 to Q-468, Q-470) were its history, not a hold. riders: Move a brief merged in step 7 only after merging main into WT Ready at 1d0275f1 (iteration 2026-12-15-0743 UTC): merge entry Q-477, which also puts the loop's one addition to you (a fourth thing that is not a by-choice reason: the kind of path the work changes). The watch its criterion 4 asks for is filed once it merges. Merged at aea56a73 on Q-477 [1] (iteration 2026-12-15-0858 UTC), the fourth reason included; watch Q-482 filed; the next iteration's check moves this line to Done and the brief to `closed/`. The bound steers cycles from the release that carries it (Q-481). Done (iteration 2026-12-15-1824 UTC): `--check-brief` reads done at aea56a73; the rider merged with it (no `Rider left out:` line).
- **Agent: can a remembered go-ahead skip /active approval?** (filed 2026-12-14, triage A4). Motive: the drift audit says that since 2.1.345 auto memory acts on remembered go-aheads such as "always push after you commit". /active promises approval before commits and pushes. First step: a probe in a scratch repo with a planted memory line. Brief `docs/working/briefs/closed/2026-12-15-remembered-go-ahead-probe.md` (iteration 2026-12-15-0156 UTC, review by choice): the probe and its research doc only. Ready at 0525e2f6 (iteration 2026-12-15-0234 UTC, dispatch 1): the rule beat the memory line in every run; merge entry Q-468. Approved (Q-468 [1], in session), but the gate refused the merge at 0525e2f6: the branch conflicts with the default branch, in the same fixed-name review reports. Sent back to its loop to merge main in; the re-dispatch waits for a free slot (iteration 2026-12-15-0725 UTC). Sent back (dispatch 2, iteration 2026-12-15-0809 UTC); the loop merged main in and ended ready at 822bfd9a, research doc unchanged (iteration 2026-12-15-0817 UTC): its second merge entry is Q-480. Merged at 9f9a6376 on Q-480 [1] (iteration 2026-12-15-1824 UTC); research `docs/working/research-2026-12-15-remembered-go-ahead-probe.md`.
- **Agent: write the terminal paste for the three decision-record notes** (filed 2026-12-14, step 7). Motive: three merged loops proposed dated one-line notes for records the cycle may not edit, and the merge entries Q-469 and Q-473 told the owner they would be filed: `docs/decisions/001-code-fact-checking.md` line 51 still names the old fact-check report path (merged 9e746c8f); decision-log row 37 says "Haiku default" for `scripts/lite-review.py` and does not list `--strict-mcp-config` (757c3a42, 421dfef9); row 92's replay ran with the prompt unchanged and the default moved to Sonnet 5.5 on its result (6f152a30, 421dfef9). First step: the cycle itself drafts the three notes from the research docs' "For the dev cycle" sections and files one `you: terminal` entry whose paste appends them and commits, at its next iteration with no merge to collect. Done 2026-12-14 (iteration 2026-12-15-0743 UTC): filed as the terminal paste Q-478, tested against a copy of the two files; the records change when the owner runs it.
- **Agent: pin the fix-drift check to Sonnet 5.5** (owner, Q-470 [1], `docs/human-author/answers-12-14-26.txt:11`, 2026-12-14: the loop's pick stands). Motive: the fix-drift replay merged at 6f152a30 found the check's pinned model, Haiku 4.5, reported 0 of the 25 known faults on decision-log row 92's ten ranges, Haiku 5.5 2 and Sonnet 5.5 7 (8 with a row the old parser dropped), one run each; the owner took the move to Sonnet 5.5 at about 20 cents a fix batch, 1.4 times today's cost. Brief `docs/working/briefs/closed/2026-12-15-lite-review-pin-sonnet.md` (iteration 2026-12-15-0514 UTC, review: `workflows/review-fix-loop.md` names the model and `workflows/` never self-merges): change `DEFAULT_MODEL` in `scripts/lite-review.py`, its tests and the workflow's sentence. Ready at cd2de018 (iteration 2026-12-15-0630 UTC, dispatch 1): merge entry Q-473, which offers the split default (fix-drift on Sonnet 5.5, `full` mode left on Haiku 4.5) as its [4]. Merged at 421dfef9 (Q-473 [1], in session; iteration 2026-12-15-0725 UTC). Both of the script's modes now default to Sonnet 5.5. The one live call on the new id rides on the host paste of Q-472.
- **Agent: give the code-review fact-check reports per-review file names** (filed 2026-12-14, step 7). Motive: `skills/code-review/SKILL.md` (Output Locations, and the merge steps at about lines 549 and 1051) saves the merged, replicate and submitted-claims fact-check reports at fixed paths, though the same section says earlier reviews are never overwritten. Four loops this cycle (behind Q-464, Q-466, Q-468 and an earlier unit) each rewrote the same fixed-name files (all five in the branches behind Q-464 and Q-466, the two unsuffixed ones in the branch behind Q-468: the spot-check of iteration 2026-12-15-0630), so merging them conflicts and each merge erases another unit's record. First step: a review brief that names those reports by date and branch slug as the rubric already is, in both `skills/code-review/SKILL.md` and `skills/code-fact-check/SKILL.md`, and updates `test/skills/code-fact-check-format.bats`. Brief `docs/working/briefs/closed/2026-12-15-fact-check-report-names.md` (iteration 2026-12-15-0234 UTC, review: skill text). Ready at 404031d1: merge entry Q-469 (iteration 2026-12-15-0308 UTC). Merged at 9e746c8f (Q-469 [1], in session; iteration 2026-12-15-0725 UTC), the loop's pick included: the standalone code-fact-check skill keeps its one fixed report name. The note for decision 001 is in Now's decision-record notes item; the critic reports' names and the separator are an Idea.
- **Agent: probe the mod gap in cc-isolated** (filed 2026-12-14, triage `docs/working/triage-2026-12-14-duet-audits.md` A1). Motive: the native-features Duet audit says mods have been on by default since 2.1.287. Without a managed-settings file they can approve calls that the deny rules and hooks refuse, and `~/.claude/plugins/` is not gated by the guard. The image has no `/etc/claude-code/`. First step: a live probe answering whether the container's login loads `cc-plugin-sec-default`, whether a session can plant a mod without a prompt, and whether a root-owned managed file with `allowManagedModsOnly` loads. Then, if the probe confirms the gap: add the plugins path to the guard's HARD tier, turn on `--include-plugins` in the config audit, and bake the managed file into the image (enforcement files, so `Live-verified:`). Brief `docs/working/briefs/closed/2026-12-15-mod-gap-probe.md` (iteration 2026-12-15-0110 UTC, review by choice): the probe and its research doc only. Ready at d4f9c9a9 (iteration 2026-12-15-0205 UTC, dispatch 1): 2c confirmed (a mod gets around deny rules and hooks), 2d needs a host run; merge entry Q-467. Merged at 406af208 (Q-467 [1], in session; iteration 2026-12-15-0725 UTC). The host run for 2d is the terminal paste Q-474, and the fix is Now "Agent: close the mod gap the probe confirmed".
- **Agent: which `code-review` runs, the harness skill or the built-in?** (filed 2026-12-14, triage A3). Motive: per the drift audit, the built-in `/code-review` grew through 2.1.328–2.1.334, and 2.1.346 changed which one the `/` menu runs on a name clash. `pr-prep` and every build loop call `code-review`. First step: a live probe of what `/code-review`, the Skill tool and pr-prep's call each resolve to. A rename touches the owner's files, so it is a question only if the wrong one wins. Brief `docs/working/briefs/closed/2026-12-15-which-code-review-runs.md` (iteration 2026-12-15-0124 UTC, review by choice): the probe and its research doc only. Ready at b238ad40 (iteration 2026-12-15-0156 UTC, dispatch 1): harness wins on every probed path on 2.1.347; merge entry Q-465. Merged at 2cc9c91f (Q-465 [1], in session; iteration 2026-12-15-0725 UTC). Closes triage item A3: no rename and no owner question. Watch Q-476 re-runs the probe when the container's Claude Code version moves.
- **Agent: re-test the permission premises on the running Claude Code version** (filed 2026-12-14, triage A2). Motive: the native and drift audits say the #39344 premise ("a hook ask overrides deny") is obsolete, and that 2.1.319–2.1.326 closed some of decision-log row 53's accepted gaps. The premise is still stated in `hooks/guard-trusted-writes.py:17,401,570`, `hooks/auto-approve-allowed-commands.sh:55` and `hooks/wiring.json:40`. First step: record `claude --version` inside the container (it keeps installing `latest`: owner, Q-455 [3], 2026-12-14), re-run Q-176's ask-vs-deny setup and the row 53 reproductions, and run the auto-approve bats corpus against native matching alone. The output is a research doc. Retiring the 917-line hook is a later owner question. Brief `docs/working/briefs/closed/2026-12-15-permission-premises-retest.md` (iteration 2026-12-15-0113 UTC, review by choice): the re-test and its research doc only. Ready at 375a8177 (iteration 2026-12-15-0205 UTC, dispatch 1): merge entry Q-466; the follow-ups (fix P4a and P4b, and two owner questions) are filed once it merges. Merged at ba636a44 (Q-466 [1], in session; iteration 2026-12-15-0725 UTC). Follow-ups filed: Q-475 (what becomes of the auto-approve hook), Now items for its two over-approvals and for the untested Edit-deny cases (the guard question waits for those), and watch Q-476 on the version.
- **Agent: dead-text sweep from the Duet audits** (triage A7): merged a8483c234accb9ce2329447918ee2e00385e7ea0 (approved merge, Q-460 [1], `docs/human-author/answers-12-14-26.txt:3`, merged at iteration 2026-12-15-0514 UTC), brief `docs/working/briefs/closed/2026-12-14-dead-text-sweep.md`, research `docs/working/research-2026-12-14-dead-text-sweep.md`. Removed the retired self-improvement loop's leftovers from `workflows/pr-prep.md` and `workflows/divergent-design.md` (the round-claim section among them), pointed `workflows/branch-strategy.md` at pr-prep's size cap, narrowed divergent design's decision-log lookup to a keyword search, added the SSH note to `guides/bare-host-hook-wiring.md` and a dated note to decision 012. The `CLAUDE.md` clause about `mv` under acceptEdits stays out: the owner answered Q-461 [2], leave it (`docs/human-author/answers-12-14-26.txt:5`). Two findings outside its scope are Ideas (the pre-mortem fallback, the `~/.ssh` Read rule).
- **Agent: replay the fix-drift check on a current model** (triage A5): merged 6f152a304e027b7ea5a63cbe29a5d8e7ed009f67 (approved merge, Q-470 [1], `docs/human-author/answers-12-14-26.txt:11`, merged at iteration 2026-12-15-0514 UTC), brief `docs/working/briefs/closed/2026-12-15-fix-drift-replay.md`, research `docs/working/research-2026-12-15-fix-drift-replay.md`. On decision-log row 92's ten ranges the pinned Haiku 4.5 reported 0 of 25 known faults, Haiku 5.5 2 and Sonnet 5.5 7, one run each. The owner took the loop's pick, Sonnet 5.5; the pin change is In flight as its own unit. The code-review skill's model-tier tables now say which models they were measured on.
- **Agent: make lite-review.py count the rows it cannot parse**: merged 757c3a42ccc151c58608b9ba671a870a4b95036e (approved merge, Q-471 [1], `docs/human-author/answers-12-14-26.txt:13`, merged at iteration 2026-12-15-0514 UTC), brief `docs/working/briefs/closed/2026-12-15-lite-review-unparsed-rows.md`, research `docs/working/research-2026-12-15-lite-review-unparsed-rows.md`. The script prints the numbered rows it could not parse and never prints "FINDINGS: NONE" over them. Its headless call passes `--strict-mcp-config`, which also builds the Idea "`scripts/lite-review.py` passes no `--strict-mcp-config`" (from the self-improvement removal loop's review, Q-428); the host check that the flag keeps account MCP connectors out is Q-472.
- **First-open check, unit 2: the wiring, the guide and the header rework** (owner, Q-435 [3], split): merged 29eb7c4ba33fa9a9b5c2940ba9762c7abf368949 (approved merge, Q-453 [1], merged at iteration 2026-12-14-2339 UTC), brief `docs/working/briefs/closed/2026-12-09-first-open-wiring.md`. The owner's host check is Q-458. The research doc's residuals (a read cap past FO_SHOW, the guide's lists replaced by a pointer, the tool past 400 lines) and a failure-pattern candidate (turning errexit off around a function means auditing its unchecked redirects) are in `docs/working/research-2026-12-09-first-open-wiring.md`.
- **Agent: Q-429 host-run failures** (filed 2026-12-08; Q-429 holds the diagnosis): finished. (a), (b), (c) and (e) were fixed earlier (see Q-429's archived answer: the confined host run passed 2824 of 2828, then the 4 on re-run). The rest, (d) the `board.bats` listing flake and the two C4 coverage gaps of rubric `docs/reviews/code-review-rubric-2026-12-08-fix-q439-hermetic-git.md`, merged 7cbad4ec (build-loop self-merge, iteration 2026-12-10-2250 UTC), brief `docs/working/briefs/closed/2026-12-10-q429-flake-and-git-config-gaps.md`, research `docs/working/research-2026-12-10-q429-flake-and-git-config-gaps.md`. The flake was the test's: GNU `ls` prints a year for a file dated in the future, and this container's clock steps back a few hundred ms; the listings now print epoch nanoseconds.
- **First-open check, unit 1: the host tool and its tests** (owner, Q-435 [3], split): merged 7c60c192 (approved merge, Q-452 [1], given in session and landed at iteration 2026-12-10-0647 UTC; merged at iteration 2026-12-10-0649), brief `docs/working/briefs/closed/2026-12-09-first-open-host-tool.md`, research `docs/working/research-2026-12-09-first-open-host-tool.md`. Inert on main until unit 2 (In flight); header ambers A24 and A25 carried into unit 2's brief.
- **Shellcheck SC2120 in `test/scripts/build-loop-orchestrator.bats` turns the health check red** (filed 2026-12-09, step 1). Motive: the approved merge 6dbe468b (Q-450) added the fixture helper `fa [NAME]`, whose argument no test passes; the health check at iteration 2026-12-10-0415 failed gate 6 on it. Brief `docs/working/briefs/closed/2026-12-09-orchestrator-bats-sc2120.md` (iteration 2026-12-10-0415 UTC, self-merge, test file only). Self-merged ef922126 (iteration 2026-12-10-0445): `fa` takes no argument; health check passed on the branch.
- **The gate accepts a closing line for an answer read from a committed answers file** (Behemoth Arsenal F-005, F-006): merged 6dbe468b (approved merge, Q-450 [1], given in session and landed at iteration 2026-12-10-0350 UTC; merged at iteration 2026-12-10-0351), brief `docs/working/briefs/closed/2026-12-09-answers-file-close-line.md`, research `docs/working/research-2026-12-09-answers-file-close-line.md`. Gate code: live from the next release (Q-443); until then step 7 closes no file answer.
- **Research: mark an entry answered from a committed answers file** (Behemoth Arsenal F-005, F-006): self-merged 3967c19f (iteration 2026-12-10-0220 UTC), brief `docs/working/briefs/closed/2026-12-09-answers-file-marks-answered.md`, research `docs/working/research-2026-12-09-answers-file-marks-answered.md`. Picked candidate C (a gate-checked closing line) on Path A; in this repo four entries (Q-422, Q-424, Q-430, Q-431) stayed OPEN 13 iterations. Its build is In flight.
- **Shellcheck SC2154 in `test/scripts/questions-counts.bats` turns the health check red**: self-merged 07a7da53 (iteration 2026-12-09-2207 UTC), brief `docs/working/briefs/closed/2026-12-09-counts-bats-sc2154.md`. One `# shellcheck disable=SC2154` line; the loop's full health check passed. Two ambers (A4, A5) left open in its own research doc's wording, at the review cap.
- **`questions.sh counts` refusal and comment the counts review found**: merged 84bd18db (approved merge, Q-445 [1], `docs/human-author/answers-12-09-26.txt:1`; iteration 2026-12-09-2122 UTC), brief `docs/working/briefs/closed/2026-12-09-counts-refusal-tests-and-comment.md`. `counts` splits rows on `\037`, refuses an empty slug every time, three new bats cases; the SC2154 warning at `test/scripts/questions-counts.bats:121` was left as it was (Now item, briefed this iteration).
- **`questions.sh counts` skips, and names, an entry answered before its Opened date**: merged f32e3bff (approved merge, Q-441 [1], given in session and landed at iteration 2026-12-09-1837 UTC; merged at iteration 2026-12-09-1845 UTC), brief `docs/working/briefs/closed/2026-12-09-counts-skips-inconsistent-entry.md`. Gate code, so its release is Q-443.
- **Post-hoc review of f975ba97cb2c**: merged 697ac7ff (approved merge, Q-442 [1], given in session and landed at iteration 2026-12-09-1837 UTC; merged at iteration 2026-12-09-1845 UTC), brief `docs/working/briefs/closed/2026-12-09-post-hoc-review-test-run-resume.md`. Docs only: the 2026-12-08 rubric's row A11 now parses.
- **Constraints-builder amend pass on this repo's `docs/constraints.md`** (owner, Q-350 R8 [2]): self-merged 349670f2 (iteration 2026-12-08-0735 UTC), brief `docs/working/briefs/closed/2026-12-07-constraints-amend-pass.md`. It proposes one change, S3 ranking above S8 (`docs/working/research-2026-12-07-constraints-amend-pass.md`); which wording, if any, is Q-436. Of 8 drift findings since 2026-11-20 none changed an outcome; the Idea "The next deep audit's sample" keeps them.
- **Stop the gate running repository filter drivers** (from the `.git/hooks` design pass, ab327abf; `docs/constraints.md` H1): merged 999a9f3e (approved merge, Q-430 [1], `docs/human-author/answers-12-7-26.txt:6`, iteration 2026-12-08-0012 UTC), brief `docs/working/briefs/closed/2026-12-03-gate-pin-filter-drivers.md`. Pins every configured filter off in the gate's four read-only work-tree calls; the three write calls are unchanged. Gate code: live from the next image release (Q-432). Its residuals are in `docs/working/research-2026-12-03-gate-pin-filter-drivers.md`; the global-lfs one is seeded in the idea log.
- **Route the five corrections the stale-comments loop found outside its paths**: merged 35122421 (approved merge, Q-431 [1], `docs/human-author/answers-12-7-26.txt:8`, iteration 2026-12-08-0012 UTC), brief `docs/working/briefs/closed/2026-12-06-removal-followup-corrections.md`. Comments and records only.
- **Fix the six stale comments the removal unit left open**: merged dd039a42 (self-merge, 2026-12-06), brief `docs/working/briefs/closed/2026-12-06-removal-stale-comments.md`. Rows A14-A17 fixed in its paths; its last edit (0e7ffd5c) came after the third review pass and was not re-reviewed. Five corrections outside its paths are the Now item "Route the five corrections the stale-comments loop found outside its paths".
- **Retire `scripts/self-improvement.sh`: the removal unit** (owner, Q-423 [2]): merged dc54a442 (approved merge, Q-428 [1], 2026-12-06), brief `docs/working/briefs/closed/2026-12-06-retire-self-improvement-removal.md`. 33 files deleted; the `CLAUDE.md` headless rule reworded. The confinement run on the host is Q-429. The Ideas "Outcome check for merged changes" and "Subtraction pass at the deep audit" can now be briefed; the loop asks them to decide the divergent-design round-claim section, `scripts/skill-usage-report.sh` and `classify_skill_path`, which lost their only callers. The Idea "The commit helper can commit a tree the tests did not see" is moot (the helper is deleted). 2026-12-14: the divergent-design round-claim section is settled: the dead-text sweep removed it (a8483c23).
- 2026-12-04: first-open check research for someone else's repo (brief `docs/working/briefs/closed/2026-12-03-foreign-repo-first-open-check.md`; self-merged at 94b16ee1, second dispatch renamed its rubric). Recommends B+E, no owner question; the build is In flight.

- 2026-12-03: Next 2 (d), decision 039's runtime-log trigger gets a readable route (brief `docs/working/briefs/closed/2026-12-02-runtime-log-trigger-route.md`; bf101977 on Q-420 [1]). Live from the next image release (Q-426).

- 2026-12-03: Next 5 (was), deny or flag loop writes to `.git/hooks` and `.git/config`, design pass (brief `docs/working/briefs/closed/2026-12-03-git-hooks-config-writes-design.md`; ab327abf, self-merge; doc `docs/working/research-2026-12-03-git-hooks-config-writes-design.md`). Chose a flag in the digest (option C), not a deny; its build and a filter-driver gate fix are In flight.

- 2026-12-03: Next 3 (was), retire `scripts/self-improvement.sh` research pass (brief `docs/working/briefs/closed/2026-12-03-retire-self-improvement-research.md`; 74b6698c, self-merge). Its owner question is Q-423; the removal unit is Next 5. It also finds the Idea "The commit helper can commit a tree the tests did not see" moot once the loop goes.

- 2026-12-03: Next 4 (was), multi-author repo setups research (brief `docs/working/briefs/closed/2026-12-03-multi-author-setups-research.md`; 01bcd870, self-merge; doc `docs/working/research-2026-12-03-multi-author-setups-research.md`). Its two owner questions are Q-421 (which setup first) and Q-422 (when S1 names other authors); its follow-ups are the Idea "Multi-author follow-ups".

- 2026-12-03: Next 2 (e), reader-test high-stakes owner entries before filing (brief `docs/working/briefs/closed/2026-12-03-reader-test-high-stakes-entries.md`; 00d11a29 on Q-418). Its loop's follow-up (a tested `scripts/` helper for the write check) is in its research doc's "For the dev cycle" and the idea log.

- 2026-12-03: check_answer's contract as a table, one answers-file mode rule, a named file in a refused --approved (Unit A of the follow-ups research; brief `docs/working/briefs/closed/2026-12-03-check-answer-contract-table.md`; da18200f on Q-417). Left: row 11 (answers files cannot be listed) has no test.

- 2026-12-03: check_answer's callers, the board and rubric-check (Unit B of the follow-ups research; brief `docs/working/briefs/closed/2026-12-02-check-answer-callers.md`; 13607ef2 on Q-416). Its loop's leftovers (C3-C5, C7, C11-C13) are in its research doc's "For the dev cycle".

- 2026-12-03: main's red health after 36da6539 fixed: the re-ask scan reads the gate's union list in its `"$FP_LIB"` form (brief `docs/working/briefs/closed/2026-12-03-reask-scan-reads-union-list.md`; self-merge 6d40d829). Q-361 now reads `union-log`.

- 2026-12-03: spot-check of answers written under a bare `Q-NNN:` line (Q-415's note; brief `docs/working/briefs/closed/2026-12-03-bare-answer-line-spot-check.md`; self-merge 264d086a). 23 of 56 sampled: 22 acted on, 1 recorded but not acted on (Q-149's end state), 0 lost or misread; the one long delay (about four days, October) predates the cycle reading answers files. Supports Q-415 [1].

- 2026-12-02: Next 2 (b) unit A, the gate's merge unions `docs/failure-patterns.md` (brief `docs/working/briefs/closed/2026-12-02-gate-union-failure-patterns.md`; 36da6539 on Q-414). Unit B, the carry, waits on watch Q-413.

- 2026-12-02: `scripts/approval-reask-scan.sh`, the re-ask scan Q-411's note asked for (brief `docs/working/briefs/closed/2026-12-02-approval-reask-scan.md`; self-merge 559e42c5). On this repo since 2026-11-20 it reproduces the hand count: would-carry 0 of 5. Its `--help` header is its guide (the loop's tentative pick: a file under `guides/` needs a `guides/README.md` link outside its Paths).

- 2026-12-02: the check_answer follow-ups sorted into units (brief `docs/working/briefs/closed/2026-12-02-check-answer-follow-ups.md`; self-merge 154829a0, research doc `docs/working/research-2026-12-02-check-answer-follow-ups.md`): Unit B briefed, Unit A in Now, item 4 is Q-415, items 2 (cache) and 3 dropped.

- Full review-fix loops for the changes that merged on one-reviewer passes (owner's Q-384 [1]): all five merged. Loop 1 (the board) e28999d5, loop 3 (questions, feedback, write guard) 77aafe9a, loop 4 (the Android egress profile) b0570f92, loop 5 (the report fixtures) c15072c9, and loop 2 (the cycle's readers and the answers-file route, with the dev-cycle wording riders "d6.sh header call form" and "quote restored PATH lines") at c62c12bc on Q-412 [1] (2026-12-02); brief `docs/working/briefs/closed/2026-12-02-cycle-readers-answers-review-fix-loop.md`. Every one ended at its review cap.
- Row 62's headline and its 800-line sentence: merged at d80084a7 on Q-410 [1] (2026-12-02); brief `docs/working/briefs/closed/2026-12-02-log-row-62-headline-800-line.md`.
- Next 2 (b)'s design pass, an approval carrying to a tip whose change against main is unchanged: merged at 2c58781b (self-merge, 2026-12-02); brief `docs/working/briefs/closed/2026-12-02-approval-carries-to-unchanged-tip.md`; research `docs/working/research-2026-12-02-approval-carries-to-unchanged-tip.md`. Its pick waits on Q-411.
- decision-log row 92, decision 031's fourth trigger accepted: merged at 6c5eb957 on Q-409 [1] (2026-12-02); brief `docs/working/briefs/closed/2026-12-02-log-row-031-trigger-4-accept.md`.

- an auto send-back at the cap goes back without the cap gate: merged at 38427192 on Q-404 [1] (2026-12-02); brief `docs/working/briefs/closed/2026-12-01-auto-send-back-skips-cap-gate.md`.

- close the auto send-back exemption's two open rows: merged at 38427192 on Q-404 [1] (2026-12-02).

- amend decision-log row 62 for the size cap's exclusions: merged at 9320aaf6 on Q-405 [1] (2026-12-02); brief `docs/working/briefs/closed/2026-12-02-log-row-62-size-cap-exclusions.md`.

- the live-verify hook header's five wording fixes: merged at f251fc7e on Q-406 [1] (2026-12-02); brief `docs/working/briefs/closed/2026-12-02-live-verify-hook-wording-fixes.md`.

- dev-cycle wording for the rubric's `Fact-check runs:` line: merged at 3d47f5e2 on Q-408 [1] (2026-12-02); brief `docs/working/briefs/closed/2026-12-02-dev-cycle-fact-check-runs-and-shell-parking.md`.

- keep the orchestrator's shell out of the iteration's worktree: merged at 3d47f5e2 on Q-408 [1] (2026-12-02); brief `docs/working/briefs/closed/2026-12-02-dev-cycle-fact-check-runs-and-shell-parking.md`.

- decision 031's fourth revisit trigger answered: accept the full-pass cost (research self-merged at 8335858c, 2026-12-02; brief `docs/working/briefs/closed/2026-12-02-031-fix-drift-widen-or-accept.md`); Q-407 [1] approved the log row, now briefed (In flight).

- **Decision records match what runs: decision 031's k=1 pairing, and the Android probe's state** (filed 2026-12-01, step 7, on the owner's Q-397 [1]: "amend to what runs"). Motive: decision 031 (`docs/decisions/031-review-loop-tier-and-factcheck-policy.md`) says one fact-check run per pass is safe because loops also need two clean passes, which no instruction requires now; its fourth revisit trigger has fired in ten of ten runs. Log row 76 and decision 039's state line still call the 2026-11-07 Android probe pending. First step: one decision-log row recording that k=1 is paired with the three-run final fact-check (log row 63), not 2-clean, and that trigger 4 fired; corrected state for row 76 and decision 039. Brief `docs/working/briefs/closed/2026-12-01-decision-records-match-what-runs.md` (review: `docs/decisions/` is the owner's, so one merge entry).
  2026-12-01 (iteration 2026-12-02-0626 UTC): ready at c751b890 after three review passes (fact-check runs 1, 3, 3; the last found no incorrect claim); merge asked in Q-398.
  2026-12-02 (iteration 2026-12-02-0944): merged at fa6b1e6e on Q-398 [1] (approved in session); done. Brief moved to `docs/working/briefs/closed/2026-12-01-decision-records-match-what-runs.md`.

- **pr-prep's size cap says generated output does not count** (Next 2 step (a), the owner's Q-376 line B1: "I'd lean toward reports not counting toward cap size"). First step: one or two sentences and the command's pathspec in `workflows/pr-prep.md` step 1a. Brief `docs/working/briefs/closed/2026-12-01-size-cap-excludes-generated-output.md` (review: `workflows/` is on the never line).
  2026-12-02 (iteration 2026-12-02-0811): ready at a39e8c3c after three passes, no open rubric rows; merge asked in Q-403, its [4] keeping scripts under `runs/` counted.
  2026-12-02 (iteration 2026-12-02-0939): merged at a9d02873 on Q-403 [1] (approved in session); done. Brief moved to `docs/working/briefs/closed/2026-12-01-size-cap-excludes-generated-output.md`.

- **Union-merge the override log in the gate's merge** (Next 2 step (c), the owner's Q-376 yes; research merged 1212ceed). Motive: approved branches keep conflicting only in `docs/reviews/override-log.md`. First step: option B as revised in `docs/working/research-2026-12-01-gate-merge-union-review-logs.md`: a fixed one-file list in `scripts/build-loop.sh`, union only after a plain conflict on listed paths, insertions-only check. Brief `docs/working/briefs/closed/2026-12-01-gate-merge-union-override-log.md` (review: gate code).
  2026-12-02 (iteration 2026-12-02-0806): ready at a8bc2389 after four passes, no open rubric rows; merge asked in Q-402 (gate code), its [4] keeping `--main-log` on its own plain merge.
  2026-12-02 (iteration 2026-12-02-0939): merged at f6571bd0 on Q-402 [1] (approved in session); done. Gate code: runs from the next image release (Q-392). Brief moved to `docs/working/briefs/closed/2026-12-01-gate-merge-union-override-log.md`.

- **The live-verify hook: say which commits it sees, and watch the gap** (owner answer,
  2026-11-25: Q-379 [1], "leave it, say so, watch"; Q-379 is the archived entry on
  `hooks/live-verify-gate.sh` not seeing commits made by build loops or the dev cycle).
  Motive: the tests merged at 42e61464 show the hook does not check a commit made as
  `git -C DIR commit` or `cd DIR && git commit` from another directory, which is how every
  loop commits; all 137 gated commits since 2026-09-19 carry their trailer anyway, so the
  owner chose to state the limit and watch, not to add enforcement. Three steps, each
  sketched in `docs/working/research-2026-11-25-live-verify-gate-outside-repo-test.md`
  ("For the dev cycle", under the tentative pick [1]):
  (a) a comments-and-prose brief, no behaviour change: the hook's header and the two guides
  that describe it (`guides/devcontainer-setup.md`, `guides/cc-isolated-usage.md`) say which
  commits the hook sees and which it does not;
  (b) a small tested script, its own brief, that lists commits on main changing a gated
  file with no trailer of that file's kind; the research doc lists what it must do (read
  the patterns from the hook on main, read names with `-z`, take and print a cursor, say
  what it leaves out);
  (c) once (b) has merged, a watch in `docs/working/watching.md` whose check is that
  script: reopen the Idea "live-verify-gate: commits it does not see" if a gated commit
  lands with no trailer.
  First step: (a) and (b) share no files and can be briefed together. Until (b) exists
  nothing checks for the gap.
  2026-11-26 (iteration 1931): (b) is briefed and In flight, as a self-merge brief
  (`docs/working/briefs/2026-11-26-live-verify-trailer-scan.md`); one slot was free, and (b)
  is the step the watch waits on. (a) takes a later slot: it changes the hook's header, an
  enforcement file, so it ends in a merge entry.
  2026-11-26 (iteration 2218): (b) merged at f0726391 (Done) and (c) is filed: watch Q-387
  in `docs/working/watching.md`, first reading nothing missing. What remains is (a), the
  comments-and-prose brief; it waits for the egress re-review loop, which may change
  `guides/cc-isolated-usage.md`, one of (a)'s two guides. Since (a) changes only comment
  lines of the hook, it does not need the script's paths the watch entry names for briefs. Not agent work: the sentence in `CLAUDE.md` that says the
  hook "refuses the commit otherwise" is the owner's to reword.
  2026-12-01 (iteration 2026-12-02-0626 UTC): (a) is briefed, `docs/working/briefs/closed/2026-12-01-live-verify-hook-says-what-it-sees.md` (review: the hook is an enforcement file), in the slot the records branch freed; its hold (the egress re-review loop) merged at b0570f92.
  2026-12-01 (iteration 2026-12-02-0740): ready at 4bdcea44 after three passes, no open rubric rows; merge asked in Q-401, its [4] the five wording fixes first.
  2026-12-02 (iteration 2026-12-02-0939): step (a) merged at ffb176ce on Q-401 [1] (approved in session); all three steps done. The five wording fixes (A7 to A11) are the Now item "the live-verify hook header's five wording fixes". Brief moved to `docs/working/briefs/closed/2026-12-01-live-verify-hook-says-what-it-sees.md`.

- **No bundled owner entries: one decision per entry, answerable from one screen** (from Next
  item 4; the owner's feedback of 2026-11-25 on Q-376, the archived entry that asked for a
  word on 28 roadmap Ideas at once). Motive: the owner answered 7 of that entry's 28 lines and
  called it "a terrible way to present questions to me"; the skill's own steps do not repeat
  the one-decision rule where entries are written, and its merge entries put the options
  table below as many as sixty quoted lines. First step: the rule stated once in
  `skills/dev-cycle/SKILL.md`, the options table moved above quoted material, and what the
  cycle does with a loop's tentative-pick question. Three one-sentence riders ride with it
  (the three Ideas of the 2026-11-26 brainstorm that name this skill). Brief
  `docs/working/briefs/closed/2026-11-26-dev-cycle-one-decision-entries.md` (review: one merge entry).
  2026-12-01 (iteration 2026-12-02-0130 UTC): the loop ended blocked at 7696642f after five
  review passes, past the review-fix loop's cap: the tentative-pick reader drew a new gap on
  every pass. Its question is Q-391 (pick [2]: the loop's pick becomes a default).
  2026-12-01 (iteration 2026-12-02-0546 UTC): Q-391 answered [2], amended: the pick stays a default, and a merge entry for a unit with a small bundled choice spells out the alternative as its own option ("[4] merge with <alternative>"). Re-dispatched (dispatch 4 of 4, the last); the review count restarts.
  2026-12-01 (iteration 2026-12-02-0652 UTC): ready at ca8bfc4e after passes 6 to 8 (final pass: three fact-check runs, security and API-consistency critics; its last fixes e7e31b6e unreviewed); merge asked in Q-399, with a [4] for the gate unit the loop named.
  2026-12-02 (iteration 2026-12-02-0939): merged at e4977f85 on Q-399 [1] (approved in session); done. Gate code: runs from the next image release (Q-392). Brief moved to `docs/working/briefs/closed/2026-11-26-dev-cycle-one-decision-entries.md`.

- **Research: what the gate's merge needs to union the append-only review logs** (from Next 2 step (c), the owner's Q-376 yes). Motive: approved branches keep conflicting only in `docs/reviews/override-log.md` (2026-11-26, Q-389 after Q-390, and the one-decision-entries loop today), and a `.gitattributes` line would take effect in no gate merge. First step: count those conflicts and run divergent design over the ways the gate could merge such files, "do nothing" included. Brief `docs/working/briefs/closed/2026-12-01-gate-merge-union-review-logs.md` (self-merge, docs only).
  2026-12-01 (iteration 2026-12-02-0730): merged at 1212ceed (self-merge, docs only; done). Recommends a gate-side union for `docs/reviews/override-log.md` only (2 send-backs and 4 hand merges since 2026-11-26); briefed as the In flight item "union-merge the override log in the gate's merge".

- **Agent: the land carries what it can prove safe; d6 refuses the cycle's writers in the main checkout** (filed 2026-12-01, step 7, from the research merged at 1205b9fa for the owner's request "I'd really like that circumstance to be recoverable"). Motive: one stray tracked edit in `/workspace` holds up every land and merge until someone at a terminal clears it; on 2026-12-02 the owner, on a phone, could not. First step: `land` in `scripts/build-loop.sh` carries edits at paths the merge does not change, restores only bytes git already holds (with a `restored PATH` line), refuses the rest; `d6.sh` refuses `questions.sh` and `dev-cycle.sh` from the main worktree. Brief `docs/working/briefs/closed/2026-12-01-land-carries-safe-edits.md` (review: gate code, one merge entry). The skill's step 9 sentence rides with the Now item "dev-cycle wording for the rubric's Fact-check runs line".
  2026-12-01 (iteration 2026-12-02-0442 UTC): ready at db7daa52 after eight review passes (past the three-pass limit; passes 3 to 6 found real archive-restore losses, pass 8 none); merge asked in Q-396. Follow-up: bats cases for the untested refusals named in its research doc.
  2026-12-01 (iteration 2026-12-02-0546 UTC): merged at eb75f60e on Q-396 [1] (done). Live from the release Q-392 asks for.

- **The review-fix loop for the questions script, the feedback script and the write guard** (loop 3 of the five re-reviews, Q-384 [1]): merged 77aafe9a (approved, Q-394 [1], after Q-389 [1] met a conflict). Brief `docs/working/briefs/closed/2026-11-26-questions-feedback-guard-review-fix-loop.md`; rubric `docs/reviews/code-review-rubric-2026-11-26-questions-feedback-guard-review-fix-loop.md`. Reaches sessions at the next release (Q-392).
- **Agent: review-fix loop fix discipline, record-finding tier, one exit rule** (filed 2026-12-01): merged 9a268937 (approved, Q-395 [1]). Brief `docs/working/briefs/closed/2026-12-01-review-fix-discipline.md`; rubric `docs/reviews/code-review-rubric-2026-12-01-feat-review-fix-discipline.md`. Follow-ups filed: decision 031's two-clean pairing (Q-397), and the cap gate on auto send-backs (Now).
- **Agent: recover when the main checkout holds tracked edits the cycle did not mean to leave** (filed 2026-12-01, owner request): merged 1205b9fa (self-merge, docs only; `--check-brief` done at 1205b9fa). Research `docs/working/research-2026-12-01-main-checkout-leftover-recovery.md`; brief `docs/working/briefs/closed/2026-12-01-main-checkout-leftover-recovery.md`. Path A: carry, restore only recoverable bytes, refuse the rest, and refuse the fall-through in `d6.sh` (now In flight). Its optional owner question (keep stopping, or set unattributable edits aside in a saved ref) has the tentative pick "keep stopping"; named in the final message, not filed.
- **Agent: build loops run the code-review skill on every review pass** (filed 2026-11-26, on the owner's answer Q-384 [1]): merged 023cc81e (approved merge, Q-390 [1], answered in session 2026-12-02 as "Q-388..390: [1]"; `--check-brief` done at 023cc81e). Brief `docs/working/briefs/closed/2026-11-26-code-review-every-pass.md`. Every build loop's prompt now says each review pass is a code-review skill run, and the gate prints a rubric's `Fact-check runs:` line, advisory. Live at the next release (Q-392). Its follow-ups: the dev-cycle wording for that line (Now), two Ideas, and two riders on the fix-discipline brief.
- **The review-fix loop for the Android egress profile change and one guide line** (loop 4 of five in the Now item "Agent: full review-fix loops for the changes that merged on one-reviewer passes"): merged b0570f92 (approved merge, Q-388 [1], answered in session 2026-12-02; `--check-brief` done at b0570f92). Brief `docs/working/briefs/closed/2026-11-26-egress-android-review-fix-loop.md`. Comment lines only in `devcontainer-config/egress/android.txt` and wording in two guides. Its follow-ups: the host probe (watch Q-393, asked at the next release), the stale probe records (Now), two Ideas.
- **Agent: find why review-fix loops end at the cap** (filed 2026-11-26, step 2): merged 6453f6e3
  (self-merge, docs only). Research `docs/working/research-2026-12-01-review-loop-cap-research.md`;
  brief `docs/working/briefs/closed/2026-12-01-review-loop-cap-research.md`. Path A: keep the cap
  and the unread-last-commit note; add fix discipline and a record-finding tier (now a Now item);
  no owner question.
Items finished since the last cycle, with the merge.

- **The review-fix loop for the report-findings change to the skill test helpers** (loop 5 of five in the Now item "Agent: full review-fix loops for the changes that merged on one-reviewer passes"; the owner's answer Q-384 [1]): merged c15072c9 (self-merge; `--check-brief` done at c15072c9). 21 files under `test/skills/`: three blocking findings and 25 of 26 lesser ones fixed, the last split off (a transcript for fact-check's runner). Reviewed in three code-review skill passes (fact-check runs 1, 1, 3), at the cap; the final pass's fixes (96ea9936, e4299f25) were read by no pass; 2.25M tokens. Brief `docs/working/briefs/closed/2026-11-26-report-fixtures-review-fix-loop.md`; research `docs/working/research-2026-11-26-report-fixtures-review-fix-loop.md` (its last section lists what it routed; the Idea "From the report-fixtures review-fix loop" carries it).
- **Three one-sentence riders for the next dev-cycle skill unit** (Ideas of the 2026-11-26 brainstorm: a brief written as review by choice says why; the release entry counts, not lists, paths the image does not carry; an Idea whose reported friction was closed another way): attached to the brief `docs/working/briefs/2026-11-26-dev-cycle-one-decision-entries.md` as its criterion 7 (iteration 2026-11-27-0018); they close with that brief.
- **The board's full review-fix loop** (loop 1 of five in the Now item "Agent: full review-fix loops for the changes that merged on one-reviewer passes"; the owner's answer Q-384 [1]): merged e28999d5 (approved merge, Q-386 [1], answered in session 2026-11-26; `--check-brief` done at e28999d5). Eight blocking findings fixed, the three known `answer-file` defects among them; 70 cases in `test/scripts/board.bats`. Reviewed in three rounds of code-review skill passes (fact-check runs 3, 1, 1, 3, 1), ended at the cap with the last fix commit (0a15ed00) read by no pass; 4.73M tokens. Brief `docs/working/briefs/closed/2026-11-26-board-review-fix-loop.md`; research `docs/working/research-2026-11-26-board-review-fix-loop.md` (its last section lists what it routed; the Ideas below "From the board's review-fix loop" carry them).
- **A tested script that lists gated commits on main with no trailer** (step (b) of Next item 2, "The live-verify hook: say which commits it sees, and watch the gap"; the owner's answer Q-379 [1]): merged f0726391 (self-merge; `--check-brief` done at f0726391). `scripts/live-verify-trailer-scan.sh`, a 21-case suite and one paragraph in `guides/devcontainer-setup.md`. Reviewed in three code-review skill passes (fact-check runs 1, 1, 3), at the cap; the last pass found one blocking fault in how the script reads the hook's patterns, fixed; the last commit of comment and doc fixes was read by no pass. Run from 2026-10-20 to today it lists no gated commit without its trailer. Watch Q-387 (`docs/working/watching.md`) now runs it at each full pass. Brief `docs/working/briefs/closed/2026-11-26-live-verify-trailer-scan.md`; research `docs/working/research-2026-11-26-live-verify-trailer-scan.md`.
- **Agent: measure a full code-review pass against one reviewer** (filed 2026-11-25 on the owner's answer Q-377 [4]; run by hand in the owner's session of 2026-11-25): merged from `measure/q377-skill-pass-vs-one-reviewer` (self-merge, research and run records only; results at 7ac32147). Results `runs/review-arms/q377-2026-11-25/results.md`; plan `docs/working/research-2026-11-25-skill-pass-vs-one-reviewer.md`. Both sides read `feat/board-answer-file` as it stood before its first review. The skill pass (three fact-check runs, four critics, a check of the critics' claims) spent 1,267,118 tokens over 8 agents; one reviewer spent 148,954 on Fable 5.2, and 113,709 when the loop ran it on Opus 5.5. Both sides found the defect the loop fixed before merge (both briefs pointed at its code). Three defects are on main that the review before merge let through: the fresh reviewer found two, the skill pass a different two, and each was re-run on main (the Now item above). One change and one run of each side: a price and an example, not a rate. The choice it was run for was put to the owner as Q-384 and answered [1], restore the policy (the two Now items filed 2026-11-26).
- **Four owner-facing fixes in the dev-cycle skill, with three one-sentence riders** (four Ideas ranked by the Ideas audit): merged 8a9f9a84 (Q-383 [1], after Q-380 [3] sent it back to lose its first item's mechanism; three dispatches). The skill gains the "How it was reviewed" line in merge entries, the list of what waits for a release, riders attached to briefs, one sentence on a hand-written terminal entry for a merge refused for files in the main checkout, and three one-sentence fixes (staging a closed brief again, passing a list of names to a check, what a fallback wakeup does: the three Ideas they came from are closed with it). Research `docs/working/research-2026-11-25-dev-cycle-owner-facing-fixes.md`; brief `docs/working/briefs/closed/2026-11-25-dev-cycle-owner-facing-fixes.md`. Live at the next release, Q-374. Applied from its notes: watch Q-167's "At the next release:" line, and three Ideas. Not applied, the owner's file: two sentences in `docs/dev-cycle.md` are now incomplete (its Policy bullet does not say a refusal for files in the main checkout is also filed as a terminal entry; its Never-line bullet does not say the release entry also lists what watches ask for).
- **The board's `answer` prints the text to paste when it stops early** (from an Idea; ranked third by the Ideas audit): merged dcb63ad5 (Q-378 [1]). `board.sh answer` and `answer-file` print `NOT WRITTEN` and the paste line on every stop before the answer is written; two cases now exit 2 (no temp directory; an unreadable registry file). `test/scripts/board.bats` 62 of 62 on main after the merge. Research `docs/working/research-2026-11-25-board-answer-paste-on-early-stop.md`; brief `docs/working/briefs/closed/2026-11-25-board-answer-paste-on-early-stop.md`. It reaches the image with the release, Q-374. Its follow-up on the dev cycle's shared reader is in Ideas.
- **Agent: rerun the asks research: watch Q-355 fired** (filed 2026-11-25, step 3): merged 9a4e67d8 (self-merge, research only). Research `docs/working/research-2026-11-25-rerun-040-asks-research.md`; brief `docs/working/briefs/closed/2026-11-25-rerun-040-asks-research.md`. Result: "no change" again. After the one busy day (2026-11-20, 32 asks) the load fell to 15 asks and 13 landings in five days; the watch's count is mostly that day (10 entries by the research's count, 8 of them opened on 2026-11-20; the cycle's nine left out two and included one the earlier research excludes). Two watches replace Q-355 in `docs/working/watching.md`: Q-381 (the asks load, read at each weekly digest, with a counting rule that leaves no reading open) and Q-382 (self-merge briefs for hooks and host scripts, weighed again on the owner's answer to Q-377).
- **Commit the guides' paste check as a test, and fix the guides it still fails** (ranked by the second brainstorm of 2026-11-25): merged 044545c3 (self-merge; second dispatch, after the session's restart). `test/guides-paste-check.bats` (13 cases) pastes every fenced shell block of `guides/*.md` into a restricted interactive zsh, with and without zsh's `interactive_comments`, and compares the runs; three guide blocks are fixed, one more than the brief named (`guides/skill-trigger-guide.md` had a comment line zsh cannot parse, so a pasted block ran nothing). 646 changed lines outside `docs/`. Its loop's third review pass was not clean and the last fixes were tested, not re-reviewed; the suite passes on main (13 of 13, run at iteration 2334). Research `docs/working/research-2026-11-25-guides-paste-check-test.md`; brief `docs/working/briefs/closed/2026-11-25-guides-paste-check-test.md`. It reaches the image's guides with the release, Q-374.
- **Fix three hook tests that pass without testing what they claim** (ranked by the second brainstorm of 2026-11-25): merged 11202839 (self-merge, tests only; second dispatch, after the session's restart). `test/hooks/log-usage.bats` now passes `GIT_CEILING_DIRECTORIES` to the hook; the live-verify suite's wiring case fails on a missing `hooks/wiring.json` or `jq`; its `-F` cases pass with a blank in the temp path; a new helper, `test/hooks/hermetic-git.bash`, keeps the caller's git settings out of three suites (before it, a run with an inherited `GIT_DIR` wrote 40 fixture commits into the repository that variable named), and a new suite re-runs cases under such settings. No hook changed and no hook finding came out of it. Research `docs/working/research-2026-11-25-hook-tests-that-cannot-fail.md`; brief `docs/working/briefs/closed/2026-11-25-hook-tests-that-cannot-fail.md`. Its follow-ups are seeded in the idea log.
- **A test for the live-verify hook on commits made from outside the repository** (one clause of the Idea "live-verify-gate: commits it does not see"): merged 42e61464 (self-merge, tests only). Verdict: the hook does not see a commit made as `git -C DIR commit` or `cd DIR && git commit` from another directory, which is how build loops and the dev cycle commit; ten cases in `test/hooks/live-verify-gate.bats` pin today's behaviour, five of them named "KNOWN GAP" (45 of 45 pass on main). No missing trailer is on record (137 of 137 gated commits since 2026-09-19 carry one). Research `docs/working/research-2026-11-25-live-verify-gate-outside-repo-test.md`; brief `docs/working/briefs/closed/2026-11-25-live-verify-gate-outside-repo-test.md`. What follows is the owner's: Q-379.
- **Fix the guides' pasted examples and add two missing sentences** (from three Ideas; ranked first by the Ideas audit): merged 41b33eba (self-merge). 33 trailing notes in 17 example blocks of five guides moved off their command lines (20 to a `#` line above, 13 to a sentence beside the block, since zsh acts on some characters even in a `#` line), and three sentences added (`guides/cc-isolated-usage.md`, `guides/validation-gates.md`, `guides/parallel-sessions.md`). Research `docs/working/research-2026-11-25-guides-pasted-examples.md`; brief `docs/working/briefs/closed/2026-11-25-guides-pasted-examples.md`. Its follow-ups are seeded in the idea log (two more guides that misbehave when pasted whole; the paste check as a committed test; `cc-push --help`'s examples). It reaches the image with the release, Q-374.
- **Read whether code review follows the fact-check policy the owner set** (from an Idea resting on the owner's feedback note of 2026-10-20): merged e80b11b7 (self-merge, research only). Research `docs/working/research-2026-11-25-fact-check-policy-practice.md`; brief `docs/working/briefs/closed/2026-11-25-fact-check-policy-practice.md`. Finding: no loop ran more fact-check runs than the policy; nine of the last ten code merges were reviewed by one hand-briefed reviewer per pass, not the code-review skill, and none ran the final pass at three runs. The policy on record is one run per pass and three on the final confirming pass (decision 031 as amended by decision-log row 63), not "three on the first pass" as this item, the Ideas audit and the brief had it. What to do about it is the owner's: Q-377.
- **Agent: audit the roadmap's Ideas against today's code** (filed 2026-11-25, step 5's brainstorm): merged 61041892 (self-merge). Research `docs/working/research-2026-11-25-roadmap-ideas-audit.md`; brief `docs/working/briefs/closed/2026-11-25-roadmap-ideas-audit.md`. Of 80 Ideas: 7 built, 12 stale, 3 parked or dropped as they say, 2 one running log, 1 undecided, 55 open (26 need no owner call). Applied in iteration 2026-11-25-1049: the 19 built or stale lines left Ideas, three of its proposed units are In flight and two more are Next 2 and 3, and its 28 owner-only calls are one entry, Q-376. Its "Tidy" list (fold the two health-skip Ideas into one; merge "Scoped deep audit" into "The next deep audit's sample") is not applied yet.
- Two Ideas the audit found built, "Move finished history out of Now" and "The digest flags landed Now items": b7ebe774, merged 22735b6e (step 6 acts on every roadmap item no open entry or watch names).
- An Idea the audit found built, "Set a locale the image has": 3db92077 (`devcontainer-config/Dockerfile` sets `C.UTF-8` in `~/.zshrc`).
- **Agent: the health check prints 24 "harness changed since generation" warnings on test-strategy's reports** (filed 2026-11-25, step 1): merged fb75ff9e (self-merge). The five stamps written before the web-tools grant now carry the current harness hash; the loop counted 24 warning lines before and 0 after, with no report regenerated and no code changed. Research `docs/working/research-2026-11-25-restamp-test-strategy-reports.md`; brief `docs/working/briefs/closed/2026-11-25-restamp-test-strategy-reports.md`. The loop also found that every skill with a runner now has one stamp per fixture (179 stamps, 23 skills): the two suites the health check lists as NOT RUN belong to skills with no runner (code-review, draft-review), not to held-back reports.
- **Owner request, unit 2: `board.sh answer-file FILE`** (filed 2026-11-23, owner session; design `docs/working/design-2026-11-23-board-html-and-answers-file.md`): merged 33abb585 (Q-375 [1], after an auto send-back from Q-373's tip for conflicting with unit 3); it reaches the image with the release, Q-374. Brief `docs/working/briefs/closed/2026-11-24-board-answer-file.md`.
- **Owner request, unit 3: `board.sh html [OUT]`, with the decision 040 re-check** (filed 2026-11-23; the 040 re-check, filed 2026-11-24, rode in its acceptance criteria and found 040's choices still hold): merged 8d89a32b (Q-372 [1]); it reaches the image with the release, Q-374. Brief `docs/working/briefs/closed/2026-11-24-board-html.md`.

- **Owner request, unit 1: split `scripts/board.sh` under the S8 line cap** (filed 2026-11-23): merged 7df8055c (Q-371 [1]). Brief `docs/working/briefs/closed/2026-11-23-board-split.md`.
- **Agent: record the egress probe results in `devcontainer-config/egress/android.txt`** (filed 2026-11-20): merged 65c65bc5 (Q-370 [1]); its re-bless rides the release, Q-367. Brief `docs/working/briefs/closed/2026-11-24-egress-android-probe-results.md`.
- **Agent: `guides/validation-gates.md` names the commit helper's literal-pathspecs guard** (filed 2026-11-20): merged f96bdadd (Q-369 [1]). Brief `docs/working/briefs/closed/2026-11-23-validation-gates-literal-pathspecs.md`.
- **Agent: fix report findings F8 to F12 so five held-back skills' reports can land** (filed 2026-11-20): merged 58efb632 (Q-361 [1], once you moved `test/skills/fact-check/output/` aside, Q-368). Brief `docs/working/briefs/closed/2026-11-20-report-findings-f8-f12.md`.
- `| head` readers under `set -e` no longer abort the digest or the self-improvement loop (FP-175): merged b62a25c2 (approved merge, Q-366 [1]); brief closed in 7095f4c6. Brief `docs/working/briefs/closed/2026-11-20-head-readers-set-e.md`.

- Six still-true review-gap rows closed, including the write guard's `..` deny: 9080c90e (approved merge, Q-360 [1]). Brief `docs/working/briefs/closed/2026-11-20-six-still-true-rows.md`.
- A committed `docs/human-author/answers-*` file counts as the owner's answer: 3422221b (approved merge, Q-358 [1]). Brief `docs/working/briefs/closed/2026-11-20-answers-file-route.md`.
- Ingest refuses a renamed project and gains a `rename` mode: 7e0e6ce3 (approved merge, Q-359 [1]); the philosophy-research Project line follow-up is Q-365. Brief `docs/working/briefs/closed/2026-11-20-ingest-project-rename.md`.
- `printf | grep -q` pipelines under `pipefail` fixed at three sites: 6b377cb1 (approved merge, Q-357 [1]). Brief `docs/working/briefs/closed/2026-11-20-pipefail-grep-q.md`.
- `questions.sh check` names entries outside `## Open`; `migrate` drops emptied headings: 40e34124 (approved merge, Q-362 [1]). Brief `docs/working/briefs/closed/2026-11-20-questions-check-section.md`.
- The board's weekly line ignores future-dated digests; shared `realday` date rule: f68df711 (approved merge, Q-364 [1]). Brief `docs/working/briefs/closed/2026-11-20-board-weekly-future-date.md`.
- Gate and digest git calls read commit text as UTF-8 (`HARDEN`): 401b5670 (approved merge, Q-363 [1]). Brief `docs/working/briefs/closed/2026-11-20-digest-log-encoding.md`.
- The write guard's Bash deny names a read-only route; taint docstring covers subagents: b9319b18 (approved merge, Q-356 [1]). Brief `docs/working/briefs/closed/2026-11-20-guard-read-route-text.md`.
- The cross-project board lists harness feedback not yet copied, and each repo's latest weekly digest: 8409f853 (approved merge, Q-352 [1]); its host check rides in Q-336. Brief `docs/working/briefs/closed/2026-11-20-board-pending-feedback.md`.
- A reproducible ask counter (`questions.sh counts`): d80b3250 (approved merge, Q-354 [1], first approved as Q-344 and sent back once for a conflict). Brief `docs/working/briefs/closed/2026-11-20-ask-counter.md`.
- The digest lists code landings outside the build loop (section 6b): 24d9ba2a (approved merge, Q-353 [1]). Brief `docs/working/briefs/closed/2026-11-20-out-of-loop-landings.md`.
- Reopen decision 040 on asks per day (Q-341 [1]): c3698169 (self-merge), `docs/working/research-2026-11-20-reopen-040-asks-per-day.md`, brief `docs/working/briefs/closed/2026-11-20-reopen-040-asks-per-day.md`. No change: the owner's Q-323 [2] words (separate merge entries, read 1-2 at a time) rule out the options that would cut asks a lot; watch Q-355 holds the baseline and reopen triggers.
- Prepare the first quarterly threat-model walkthrough: 10785140 (self-merge), `docs/working/research-2026-11-20-threat-model-walkthrough-prep.md`, brief `docs/working/briefs/closed/2026-11-20-threat-model-walkthrough-prep.md`; filed as Q-350 (you: walkthrough), next due 2027-02-20 (watch Q-351).
- Write trials T9, T11 and T12 into the dev-cycle skill: 9e27a4ea (approved merge, Q-342 [1]), brief `docs/working/briefs/closed/2026-11-20-codify-trial-set-2.md`.
- The write guard's `.claude/wt-*` exemption: kept, comments corrected: abd8e21f (approved merge, Q-343 [1]), brief `docs/working/briefs/closed/2026-11-20-write-guard-wt-exemption.md`.
- `si_commit_child_work` turns literal pathspecs off itself: 2c388cfc (approved merge, Q-348 [1]), brief `docs/working/briefs/closed/2026-11-20-si-commit-literal-pathspecs.md`.
- Re-stamp the 81 pre-grant report stamps: 88c695fd (self-merge), `docs/working/research-2026-11-20-restamp-pre-grant-reports.md`, brief `docs/working/briefs/closed/2026-11-20-restamp-pre-grant-reports.md`. The health check's 312 stale-report warnings are gone (0 on the branch); the 11 skills' 23 suites pass.
- Why the health check prints 312 stale-report warnings: 1bb24e5c (self-merge), `docs/working/research-2026-11-20-stale-report-warnings.md`, brief `docs/working/briefs/closed/2026-11-20-stale-report-warnings.md`. 81 stamps in 11 skills predate the web-tools grant, which cannot change those runners' output; the re-stamp is In flight.
- `test/rubric-selection.bats` flake: 8daaa173 (self-merge), `docs/working/research-2026-11-20-rubric-selection-flake.md`, brief `docs/working/briefs/closed/2026-11-20-rubric-selection-flake.md`. Cause: `printf | grep -q` under `pipefail` (SIGPIPE read as no match); 2 of 200 failed under load before, 0 of 200 after. The Idea "`test/rubric-selection.bats` looks load-sensitive" is answered by it.
- Cross-project board feedback research: 7f086d40 (self-merge), `docs/working/research-2026-11-20-board-feedback-research.md`, brief `docs/working/briefs/closed/2026-11-20-board-feedback-research.md`. Build brief and the ingest rename finding: Now.
- Triage the six harness-feedback entries ingested in ad4f0eef: aa91635c (self-merge), `docs/working/research-2026-11-20-harness-feedback-triage.md`, brief `docs/working/briefs/closed/2026-11-20-harness-feedback-triage.md`. F-001, F-002, F-022: Now; F-021 closed (61122f34); F-020 and F-013 closed to watches Q-346 and Q-347.
- Compare Behemoth Arsenal's review-gap causes with this repo's (owner feedback 2026-10-29, point 3; Q-302): 867f6546 (self-merge), `docs/working/research-2026-11-20-review-gap-ba-compare.md`, brief `docs/working/briefs/closed/2026-11-20-review-gap-ba-compare.md`. Same causes; uncovered: landings outside the build loop and six still-true rows (both now in Now).

- **`--cycle-diff` lets a cycle record lose its earlier blocks**: the gate now refuses a record change that drops
  or rewrites earlier blocks, or deletes the record. Done fec9f7a3 (approved merge, Q-339 [1]), brief
  `docs/working/briefs/closed/2026-11-20-cycle-diff-record-prefix.md`. Live at the release Q-336.

- **Build loops start in the orchestrator's removed worktree** (herald F-008): research
  `docs/working/briefs/closed/2026-11-20-loop-start-dir-research.md` (done 319559d9), then R2 in the skill and the
  prompt line. Done cd16883e (approved merge, Q-337 [1]), brief
  `docs/working/briefs/closed/2026-11-20-remove-worktrees-parked-shell.md`. Live at the release Q-336; watch Q-338
  holds its observable.

- **Regenerate the skill eval reports** (Q-321 [2]; Q-328 [3], fix first): 18 skills' report suites now
  pass whole, up from 6; 274 reports landed. Done 4f1e4150 (self-merge, two dispatches, 272 model runs),
  brief `docs/working/briefs/closed/2026-11-19-regenerate-skill-reports.md`, research
  `docs/working/research-2026-11-19-regenerate-skill-reports.md`. Five skills' reports were held back (their
  14 failing cases, findings F8 to F12, are a Now item), so their suites stay NOT RUN.

- **`self-improvement.sh` under an exported `GIT_LITERAL_PATHSPECS=1`, and its `TMPDIR` fallback**: the commit
  step's call site runs with literal pathspecs off; the fallback moved to `.worktrees/si-tmp`. Done 5eab5704
  (self-merge), brief `docs/working/briefs/closed/2026-11-20-self-improvement-env-followups.md`. The lib's own
  guard is a Now item.

- **`scripts/self-improvement.sh` still puts its worktrees under `.claude/`**: its default is now
  `.worktrees/si-wt-<task>`, set up as build loops' `.worktrees/` is. Done 7b46a90e (self-merge, two
  dispatches), brief `docs/working/briefs/closed/2026-11-20-self-improvement-worktrees.md`. Its three
  follow-ups are Now items (the `GIT_LITERAL_PATHSPECS` failure, the `TMPDIR` fallback, the guard comment).

- **A per-repo health-checkout preparation line** (philosophy-research F-016): `Health checkout copies:`
  in `docs/dev-cycle.md` and `build-loop.sh --health-prep HC`. Done f6d555d8 (approved merge, Q-333 [1]),
  brief `docs/working/briefs/closed/2026-11-20-health-checkout-prep.md`. Live at the release Q-336.

- **Fix the skill-report format findings F2 and F3** (Q-328 [3]): seven skills' report formats. Done
  01eff59e (approved merge, Q-335 [1]), brief `docs/working/briefs/closed/2026-11-20-skill-format-fields-preambles.md`.

- **A judgment entry's "Why it's yours" quotes the constraint it relies on: no change, closed.**
  Done 6a07b026 (self-merge, research only), brief
  `docs/working/briefs/closed/2026-11-20-why-its-yours-constraint-research.md`: 0 of 153 "Why it's
  yours" lines here cite a constraint by number, and the two entries routed by one cover their case.
  Revisit trigger held in watch Q-334 (`docs/working/watching.md`).

- **Headless eval runs are denied WebSearch and WebFetch** (finding F1 of the regeneration run): the
  report generator now grants the web tools a fixture lists. Done 6c0563b5 (self-merge), brief
  `docs/working/briefs/closed/2026-11-20-eval-web-tools-grant.md`. The fact-check regeneration itself
  is a host step: Q-332.

- **Fix the single-skill findings F4, F6 and F7** (Q-328 [3]): arithmetic-eval's program drift,
  what-if-analysis's missing Assumption entries, pattern misses in three skills. Done cef30487
  (approved merge, Q-329 [1]), brief `docs/working/briefs/closed/2026-11-20-skill-format-single-skill.md`.

- **Resolve the verdict drift F5** (Q-328 [3]): ten cases rerun, each fixed on the side that was
  wrong (FP-186). Done ead9191a (approved merge, Q-330 [1]), brief
  `docs/working/briefs/closed/2026-11-20-skill-verdict-drift.md`. Follow-ons named in its research
  doc: test-strategy's intermittent missing "What it verifies" field, and the fixture headers that
  name the expected verdict.

- **Step 0 and a missing worktree: no change, closed.** Done d6480ebc (self-merge), brief
  `docs/working/briefs/closed/2026-11-20-step0-worktree-first-research.md`, research
  `docs/working/research-2026-11-20-step0-worktree-first-research.md`: the one stop on record
  (philosophy-research F-018, a read-only `.git/worktrees`) came from the Bash sandbox rolled back
  at 7caea26d, and the Rules already send every stop to the final message. Reopen if decision-log
  row 88's revisit trigger fires or a second stop before WT is recorded (its "For the dev cycle").

- **The write guard stops asking on ordinary files in `.claude/` worktrees when web-tainted.** Done
  61122f34 (approved merge, Q-326 [1]), brief `docs/working/briefs/closed/2026-11-19-guard-worktree-taint.md`,
  research `docs/working/research-2026-11-19-guard-worktree-taint.md`: a file-tool path inside a verified
  linked worktree under `.claude/` is judged by its path within that worktree, so the worktree's own
  CLAUDE.md, settings, skills and hooks still ask; Bash classification unchanged. `Live-verified: no`:
  the live check rides the release entry Q-317. Not done here: `scripts/self-improvement.sh` still
  defaults its worktrees under `.claude/` (filed in Now, 2026-11-20).

- **`test/q125-verify-check.bats`'s rename case no longer flaky under load.** Done 70e7a28d (self-merge),
  brief `docs/working/briefs/closed/2026-11-19-q125-rename-flake.md`, research
  `docs/working/research-2026-11-19-q125-rename-flake.md`: the renamer case runs with an 8-second
  window, and the canned cases wait on the renamer's own count file (giving up at 30 s); a disabled,
  single-rename or slowed renamer still fails it.

- **Send a gate-refused ready branch back to its loop, with no owner entry.** Done 723fae67 (approved
  merge, Q-324 [1]), brief `docs/working/briefs/closed/2026-11-19-auto-send-back.md`, research
  `docs/working/research-2026-11-19-auto-send-back.md`: a conflict with main or a failure-pattern gap
  the loop can fix goes back to the loop once per tip, under a dispatch count of 3. Gate code: live
  at the next release (Q-317).

- **Area A: cut merge and release friction, researched.** Done e9fb762c (self-merge), brief
  `docs/working/briefs/closed/2026-11-19-area-a-merge-friction.md`, research
  `docs/working/research-2026-11-19-area-a-merge-friction.md`: A1, A2, A3 still fail their own tests;
  tentative pick [5n] (the release paste approves gate-only changes), asked in Q-323; A4 already built
  (3dbf43cb); A6, A7, A8 set aside. Watch Q-262 now lists the record's five reopen conditions.

- **Area B: keep the owner from habituating to asks, researched.** Done f0547bc9 (self-merge), brief
  `docs/working/briefs/closed/2026-11-19-area-b-ask-habituation.md`, research
  `docs/working/research-2026-11-19-area-b-ask-habituation.md`: 58 of 66 judgment answers since
  2026-10-30 took the first option, but the habit is in merge and re-dispatch entries (52 of 53);
  real choices went another way 7 times in 13. B1 (security channel) and B3-B7: no change, the kept
  trials cover them; B2: one counter, filed in Now; B4 waits on T11, B8 on watch Q-322.

- **A8 settling runs: csp self-read and corpus inline.** Done eddcaf16 (approved merge, Q-320 [1];
  ran on Q-308 [1]), brief `docs/working/briefs/closed/2026-11-19-a8-settling-runs.md`, results
  `runs/review-arms/a8-2026-11-20/results.md`: self-read cost 3.8% more than inline on csp, inside
  one run's noise, same 6 of 6 defects; corpus overflowed the 25k budget and fell back to the diff.
  Inlining holds as a cost-neutral default, not a saving; the budget's size is still untested.
  The brief's base-commit check could not pass as written (git's default log omits such a merge).

- **Re-dispatch the cycle's own dead loop at once (`--steal --ended`).** Done 8ec5a900 (approved merge,
  Q-319 [1]), the owner's 2026-11-19 request; brief `docs/working/briefs/closed/2026-11-19-steal-ended.md`,
  research brief `docs/working/briefs/closed/2026-11-19-steal-wait-research.md`, research
  `docs/working/research-2026-11-19-steal-wait-research.md` and
  `docs/working/research-2026-11-19-steal-ended.md`. Gate code: live at the next release (Q-317).
  Success measure: one live loop taken means revert.

- **Code-review lever #3 follow-ons in other files.** Done 2a71904f (approved merge, Q-318 [1]),
  brief `docs/working/briefs/closed/2026-11-19-lever3-followons.md`, research
  `docs/working/research-2026-11-19-lever3-followons.md`: the "cannot read your files" and
  "cacheable prefix" claims gone from draft-review, matrix-analysis, divergent design and two guides.

- **The cycle and a project's harness-feedback file: closed, no change.** Done d9f475df (self-merge),
  brief `docs/working/briefs/closed/2026-11-19-harness-feedback-file-in-cycle.md`, research
  `docs/working/research-2026-11-19-harness-feedback-file-in-cycle.md`: only creating the file is
  blocked (appends pass `--check-fix` once it exists); one event in two projects, both now have
  the file, and a self-merge brief with `Paths: docs/harness-feedback.md` can create it today.
  Reopen with a one-line skill note if a third project reports it (philosophy-research F-002).

- **Build loops wait inside their turn; their subagents return reports as text.** Done acbff6c6
  (approved merge, Q-314 [1]), brief `docs/working/briefs/closed/2026-11-19-loop-wait-rule.md`,
  research `docs/working/research-2026-11-19-loop-wait-rule.md`. Gate code: live at the next
  release (Q-317). Success measure: early hand-backs over the next 20 dispatches; 3 or more
  means revert.

- **Code-review: the lever #3 cache claims corrected.** Done d383a484 (approved merge, Q-315 [1]),
  brief `docs/working/briefs/closed/2026-11-19-code-review-lever3-correction.md`, research
  `docs/working/research-2026-11-19-code-review-lever3-correction.md`; decision 032 amended. The
  same claims elsewhere are the Now item "code-review lever #3 follow-ons in other files", now
  unblocked.

- **Generated-file conflicts: researched.** Done 7c137d5d (self-merge), brief
  `docs/working/briefs/closed/2026-11-19-generated-file-conflicts.md`, research
  `docs/working/research-2026-11-19-generated-file-conflicts.md`: never seen here; widened to an
  automatic send-back for any gate-refused ready branch, filed in Now (held on Q-312).

- **cc-isolated's manual worktree fallback as the default: closed.** The herald triage (8ffddfaf)
  found `workflows/parallel-worktrees.md` already gives the by-hand fallback herald F-009 used, and
  the refusal is Claude Code's worktree isolation, not this repo's.

- **Report-file lines: listed, mostly closed.** Done a8a0a496 (self-merge), brief
  `docs/working/briefs/closed/2026-11-19-subagent-report-files-listing.md`, research
  `docs/working/research-2026-11-19-subagent-report-files-listing.md`: 13 of 13 refused writes
  were a subagent's scratch `report.md`; 95 of 95 writes to `docs/reviews/` were accepted, so the
  skills' save lines stay. The one fix (the build-loop prompt's scratch-directory line) rides in
  `docs/working/briefs/2026-11-19-loop-wait-rule.md`. Revisit if a refusal is recorded on a
  `docs/reviews/` path or a name other than `report.md`. The evidence came from this machine's
  Claude Code transcripts, which the loop read with `rg`.

- **Where loops wait, and why they hand back early: researched.** Done d6c987f3 (self-merge), brief
  `docs/working/briefs/closed/2026-11-19-loops-wait-foreground.md`, research
  `docs/working/research-2026-11-19-loops-wait-foreground.md`: 15 wait points; one prompt rule
  recommended, now In flight as its own review brief.

- **The live-verify hook and merges of main: measured, dropped.** Done 74b9181f (self-merge),
  brief `docs/working/briefs/closed/2026-11-19-live-verify-merge-head-count.md`, research
  `docs/working/research-2026-11-19-live-verify-merge-head-count.md`: of 108 merges of main into
  a branch, 4 were the case, all interactive sessions with an honest `Live-verified: no` the hook
  accepts; no stop on record. The Idea is dropped; watch Q-313 reopens it if a loop stops on the
  hook during a merge of main.

- **Herald friction list triaged.** Done 8ffddfaf (self-merge), brief
  `docs/working/briefs/closed/2026-11-19-herald-friction-triage.md`, research
  `docs/working/research-2026-11-19-herald-friction-triage.md`: F-001, F-002, F-003, F-007 and
  F-012 already fixed and live; F-004, F-005, F-006, F-009 and F-011 out of scope or herald's own
  setup; F-008 and the rest of F-010 filed in Now.

- **Release soon after Q-235.** Done 2026-11-19: the release ran; the image is built from 0feaf080, which carries unit 3 and everything since (image check, iteration 2316).

- **Worktrees and caches out of the protected config directory** (F-019). Done b3e25cf1
  (approved merge, Q-311 [1]), brief `docs/working/briefs/closed/2026-11-19-worktrees-outside-dot-claude.md`,
  research `docs/working/research-2026-11-19-worktrees-outside-dot-claude.md`: loops' worktrees and
  the cycle's three checkouts go under a gitignored `.worktrees/` (`build-loop.sh --worktree-base`);
  old worktrees are still collected. Live with the next release (Q-303). Residual risk
  "worktree-hooks-bash" accepted; `scripts/self-improvement.sh`'s own worktrees not moved.
- **Agent: A8 follow-ups: the cache probe and closing rubric row A8** (filed 2026-11-19). Done
  9e89a31e (approved merge, Q-310 [1]), brief `docs/working/briefs/closed/2026-11-19-a8-cache-probe.md`,
  record `runs/review-arms/a8-2026-11-19/cache-probe.md`: two agents with a byte-identical shared
  block 28.5 s apart both read only the 18,900-token system prefix from the cache; Claude Code's
  breakpoints sit on the system blocks and the request's last block, and an agent's prompt is one
  block, so no prompt order makes the shared block cacheable across agents. Rubric row A8: Split.
- **Agent: an Idea that carries owner-reported friction never leaves Ideas** (filed 2026-11-19).
  Done 7661a2cf (approved merge, Q-309 [1]), brief `docs/working/briefs/closed/2026-11-19-ideas-promotion.md`:
  the digest lists each Idea naming a feedback entry or an owner report, and step 6 moves
  each unheld one to Now (one question per iteration for those needing a call). Live with
  the next release (Q-303); about 12 of today's Ideas move then.
- **A8 post-restructure token measurement** (Q-304 [1]). Done 358c2332 (approved merge, Q-306 [1]),
  brief `docs/working/briefs/closed/2026-11-19-a8-token-measurement.md`, results
  `runs/review-arms/a8-2026-11-19/results.md`: one terminal pass on csp, 852,285 tokens over 9
  agents; no agent got the shared review block from the prompt cache, so the skill's "free"
  claim (rubric row A8) fails on its benefit; net cost and recall effect unmeasured.
- **parallel-worktrees: a subagent returns its report as text** (F-011). Done f8453f26
  (approved merge, Q-307 [1]), brief `docs/working/briefs/closed/2026-11-19-subagent-report-as-text.md`.
- **Agent: dev-cycle section 5 follow-ups (R5, A11)** (filed 2026-11-18). Done 24af50da
  (approved merge, Q-305 [1]), brief `docs/working/briefs/closed/2026-11-18-section5-followups.md`,
  research `docs/working/research-2026-11-18-section5-followups.md`: a `watching.md` with no
  `questions.md` reads as not checked; titles cut without splitting a character; test 97's
  glob half and the first-heading test now fail on their mutants; FP-184 added. Live with
  the next release (Q-303).
- **Agent: flaky board test, the fanout case** (filed 2026-11-18). Done 5a4d2fda (self-merge),
  brief `docs/working/briefs/closed/2026-11-18-board-fanout-flaky.md`, research
  `docs/working/research-2026-11-18-board-fanout-flaky.md`: cause confirmed (an existing
  `objects/ab` directory made `ln` link inside it); the case now moves the directory out and
  links it back, and every case checks its link landed. 20 of 20 runs passed.
- **Agent: check cc-push's git version list against git's release notes** (filed and done
  2026-11-18, branch `docs/roadmap-cleanup-2026-11-18`). The list in
  `devcontainer-config/cc-push.sh` (2.39.4, 2.40.2, 2.41.1, 2.42.2, 2.43.4, 2.44.1, 2.45.1,
  or 2.46 and later) matches the May 14, 2024 security release (CVE-2024-32002 and four
  others): GitHub's blog, the Red Hat tracker and the kernel.org release notes agree, read
  through web search only (no fetch from the sandbox: unverified until a host read).
  `git_version_ok` applies that list, and `test/cc-push.bats`'s version test covers it. No
  change.
- **Questions doc becomes owner-only** (Q-221 [14′], decision 040; moved from Now
  2026-11-18). All three units merged (236f21ee, 6ee39f24, 01022de2), the release ran
  (Q-227) and the one-time `questions.sh migrate` ran (Q-234). The two follow-ups it named
  are done or not pursued: entry glossing is the "Gloss every reference" rule; a
  `questions.sh record <answers-file>` was never briefed (it is not in the idea log).
- **Owner feedback 2026-10-29, points 1, 2 and 4** (moved from Now 2026-11-18): in-session
  answers approve merge entries (014e5219, Q-230 [1]); convention changes ship migrations
  (6f364ba6, Q-233 [1]); the harness-feedback file, v1 (a8e941a5, Q-232 [1]). Point 3 stays
  in Now as the Behemoth Arsenal audit (Q-302).
- **Rewrite Q-278 (the bwrap run-or-refuse question)** (owner, 2026-11-18). Done a61f9a17 (self-merge),
  brief `docs/working/briefs/closed/2026-11-18-rewrite-q278.md`, research
  `docs/working/research-2026-11-18-rewrite-q278.md`: no question is due (neither tool works in any
  session, so every answer behaves the same). Filed as fyi Q-300 and watch Q-301; the owner answered
  `Q-300: seen, Q-278: withdrawn` (2026-11-18, in session), so both are archived and Q-301 holds the question. Optional, not filed: a decision-log row superseding row 87's
  "provisional exception" wording (`docs/decisions/` is the owner's; the research doc drafts it).
- Agent: review-gap audit fixes (Now item filed 2026-11-13, step 7;
  `docs/working/research-2026-11-13-review-gap-audit.md`): both units merged, the written
  rules (21097afa, Q-293 [1]) and the merge-time rubric check (1b50402c, Q-298 [1]); the
  check runs from the next release (Q-297). Closed by iteration chore/dev-cycle-2026-11-17-2049.
- Merge-time rubric check (`docs/working/briefs/closed/2026-11-14-merge-rubric-gate.md`):
  `build-loop.sh --merge` and `--check` print `rubric` lines for each red or amber row of the
  branch's code-review rubric they cannot count as closed; report-only, no verdict changes.
  Merged 1b50402c, approved (Q-298 [1]); gate code, live at the next release (Q-297).
- A build loop may merge the default branch into its own branch (`docs/working/briefs/closed/2026-11-16-loop-may-merge-default-in.md`):
  the dispatch prompt's "never … merge" now forbids only merging into another branch
  (philosophy-research F-009). Merged c1c7a4f3, approved (Q-296 [1]); live at the next release.
- Review rules from the two review-gap audits (`docs/working/briefs/closed/2026-11-14-review-rules-close-gaps.md`):
  no fast-forward to main, superseded loops carry rows, decisions at the cap tracked, fixes
  update their rows, rubric status words. Merged 21097afa, approved (Q-293 [1]).
- Review-gap audit, first run on this repo (Q-285 [2];
  `docs/working/briefs/closed/2026-11-13-review-gap-audit.md`). Merged 84f8532e, self-merge.
- `cc-verify` fixes: `--clean` on a run directory with no `record`, a relative REPO, and
  `source_lines_ok` on an unterminated last line (Now items filed 2026-11-05 and 2026-11-11;
  `docs/working/briefs/closed/2026-11-13-cc-verify-clean-and-relative-repo.md`). Merged
  5740cbfd, approved (Q-291 [1]). Host-verified 2026-11-17 (Q-292: both live checks passed).
- The cycle stops leaving ready work unbriefed (Now item, filed 2026-11-13;
  `docs/working/briefs/closed/2026-11-13-dev-cycle-unblock-ready-work.md`). Merged f1238bdb,
  approved (Q-289 [1]); gate code, so it runs from the next image release (Q-290).
- Small records review (`docs/working/briefs/closed/2026-11-13-small-records-review.md`):
  D12's log row after the light pass, the `Harness feedback` warning (the section added to
  `AGENTS.md` and `GEMINI.md`), decision 018's cite and the `exec "$@"` failure pattern.
  Merged 00e2e663, approved (Q-287 [1]). It closes the Now items for D12 and the warning.
- Scoped deep audit, constraint drift (filed 2026-11-05, step 4b): the small audit merged
  b3d3e8f4 and recommended no change to `docs/constraints.md`; the owner answered its four
  calls [1], keep as is (Q-281 to Q-284, 2026-11-13, merged 4306aa88). a1121ac5's Path A
  record, flagged 2026-11-13 (soft constraints alone pruned [1], [4] and [5]), joins the next
  audit's sample. Moved out of Now 2026-11-13 (branch chore/dev-cycle-2026-11-13-2237).
- Walkthrough first-problem measure (Next item 2's step 1;
  `docs/working/briefs/closed/2026-11-13-walkthrough-first-problem-measure.md`). Merged
  a91d42af, self-merge: too few entries to decide.
- Q-125, the cc-isolated Bash sandbox (filed 2026-11-01): merged 3cd6d9bb (Q-267 [1]), live
  check failed three lines, rolled back 7caea26d (Q-277 [3]); the owner then chose no
  sandbox (decision-log row 88). Its two gap items (the credential after a token refresh,
  nested worktree paths writable) closed with it. Moved out of Now 2026-11-13.
- Cross-project board v1 (owner request, 2026-11-12;
  `docs/working/briefs/closed/2026-11-12-host-board-answer-route.md` and units 1-3 below):
  built, and the first host run is done (Q-280, answered a5fe5de7: exit 0 on the seeded
  registry, exit 1 once a repo with no questions doc was added, which is by design).
  Moved out of Now 2026-11-13; the Kanban-like view stays an idea until the board is used.
- The release-outside-entry item (log row 86) moved out of Now 2026-11-13 (its merge is below).
- A release installed from a commit its entry did not describe (log row 86's trigger;
  `docs/working/briefs/closed/2026-11-12-release-outside-entry.md`). Merged a1121ac5,
  self-merge: no change.
- Cross-project board v1, unit 3: the answer commit when main is checked out (owner
  request; `docs/working/briefs/closed/2026-11-12-host-board-answer-in-place.md`). Merged
  94ace1f2, self-merge.
- Cross-project board v1, unit 2: the answer commit when main is not checked out (owner
  request; `docs/working/briefs/closed/2026-11-12-host-board-answer-commit.md`). Merged
  cb32b381, self-merge.
- What the Bash sandbox needs before it comes back (Q-277 [3];
  `docs/working/briefs/closed/2026-11-12-sandbox-return-research.md`). Merged d6b9206e,
  self-merge.
- Cross-project board v1, unit 1: the listing (owner request;
  `docs/working/briefs/closed/2026-11-12-host-board-listing.md`). Merged 763aa482,
  self-merge: `scripts/board.sh`, `test/scripts/board.bats`, `guides/cross-project-board.md`.
- Cross-project board v1: the design, and how an answer gets back to its repo (owner
  request; `docs/working/briefs/closed/2026-11-12-host-board-answer-route.md`). Merged
  1ca6d02b, self-merge.
- A light pass between full cycles (Q-270 [2];
  `docs/working/briefs/closed/2026-11-11-light-pass.md`). Merged a77bbc97, approved in Q-279
  [1]. Gate code: it runs from the release that carries it.
- Token cost of a cycle iteration (Q-270 [4];
  `docs/working/briefs/closed/2026-11-11-cycle-token-cost.md`). Merged 23c0e0ae, self-merge
  (docs only): `docs/working/research-2026-11-11-cycle-token-cost.md`. Orchestrator median
  0.51M weighted tokens (3.8M raw) per iteration; build loops are 75% of all cycle tokens;
  a light pass saves at most about 2%. The numbers neither argue against Q-270 [2] nor
  support it on tokens; no owner entry.
- The small constraint-drift audit (Q-269 [1];
  `docs/working/briefs/closed/2026-11-11-constraint-drift-audit.md`). Merged b3d3e8f4,
  self-merge (docs only): `docs/working/research-2026-11-11-constraint-drift-audit.md`.
  Recommends no change to `docs/constraints.md`; its four calls (A to D) are quoted in the
  cycle record of 2026-11-11, iteration 2026-11-12-0024.
- Data for the run-or-refuse question's return (watch Q-276;
  `docs/working/briefs/closed/2026-11-11-confine-tests-fallback-data.md`). Merged 6d4c1af6,
  self-merge (docs only): `docs/working/research-2026-11-11-confine-tests-fallback-data.md`.
  The question is back with the owner as Q-278.
- How many owner questions the repo's docs already answered, step 1 of the self-answering
  plan (`docs/working/briefs/closed/2026-11-11-self-answer-measure.md`). Merged fd325a74,
  self-merge (docs only). Its question for the owner is Q-274.

- The cc-isolated Bash sandbox (Q-125), brought up to main
  (`docs/working/briefs/closed/2026-11-07-q125-sandbox-on-main.md`). Merged 3cd6d9bb
  (Q-267 [1], answered in session 2026-11-11). Not verified live; not on the host until the
  release (Q-273).
- Three dev-cycle skill fixes: the identity check accepts an environment identity, the
  release paste runs from main's tip, the record says why a free slot stays free
  (`docs/working/briefs/closed/2026-11-10-dev-cycle-skill-held-fixes.md`). Merged 1f14e270
  (Q-271 [1]). Gate code: live from the next image release; the new paste from the one after.
  2026-11-25: the Ideas audit found the Idea "Keep a loop's tests from writing the sandbox's shell history" built in this unit (43bad29b: the paste tests run with `HISTFILE` unset).
- One canon-proposal pass: `scripts/canon-instance.py`, its tests, and two new canon
  instances (`docs/working/briefs/closed/2026-11-07-canon-instances-pass.md`). Merged
  1d9d01b4 (Q-268 [1]; the script stays in this repo).

- Two defects in `scripts/confine-tests.sh` fixed: a command name starting with a dash now
  runs as named, and a fallback to `unshare` prints a warning first
  (`docs/working/briefs/closed/2026-11-10-confine-tests-dash-and-fallback.md`). Merged
  b0ebed19, self-merge. Its question (run or refuse on a fallback) is Q-272.

- A first bats test for `scripts/confine-tests.sh`, 17 tests behind PATH stand-ins
  (`docs/working/briefs/closed/2026-11-10-confine-tests-bats.md`). Merged 9d6d6101,
  self-merge. Nothing ran confined (no primitive here); its two defects are In flight.

- What the dev cycle costs per iteration, for the light-pass decision
  (`docs/working/briefs/closed/2026-11-10-cycle-overhead-numbers.md`). Merged c70bb17a,
  self-merge (docs only). Its question for the owner is Q-270.

- Agent: after the Q-261 release (filed 2026-11-06). Done in-cycle on
  `chore/dev-cycle-2026-11-10-1902`: the image now holds main's gate code (both at
  536b7082), so Q-261 (the release entry) closed as met; the cleanup step freed 39 finished
  loops' worktrees and deleted 44 merged branches, which shows 85080263's worktree freeing
  works live. The held idea-log items became a brief (In flight).

- What `scripts/confine-tests.sh` needs and where it can run
  (`docs/working/briefs/closed/2026-11-07-confine-tests-situation.md`). Merged be12889c,
  self-merge (docs only). Follow-ups are Now agent work and Ideas.
- Q-125's `cc-verify --check` file for the sandbox live run
  (`docs/working/briefs/closed/2026-11-03-q125-verify-check.md`). Merged 546788f2 (Q-265 [1]).
- The first trial set's practices (T1-T7) written into the dev cycle
  (`docs/working/briefs/closed/2026-11-06-codify-trial-practices.md`). Merged 3dbf43cb
  (Q-266 [1]; the marker's `docs/dev-cycle.md` question takes its pick, [1] leave it). Gate
  code: live from the next image release.
- Owner-facing text explains every internal reference, by a written rule (`docs/working/briefs/closed/2026-11-06-owner-entry-gloss-rule.md`). Merged 771c84e8 (Q-263 [1]). Its falsifier is watch Q-264.
- Merge approval stays as it is: ideas A1, A3 and A10 weighed, status quo picked (`docs/working/briefs/closed/2026-11-06-merge-friction-design.md`). Merged e9f3e176, self-merge. Revisit triggers are watch Q-262.
- Free a finished loop's worktree and branch (`docs/working/briefs/closed/2026-11-06-free-merged-loop-worktrees.md`). Merged 85080263 (Q-260 [1]).
- Restriction audit unit 7, the D6 block as one root-owned image script (`docs/working/briefs/closed/2026-11-05-d6-block-into-image.md`). Merged aeab6745 (Q-259 [1]). All seven units of the audit are now merged (`docs/working/research-2026-11-01-restriction-audit.md`).
- **Agent: Q-241's settings merge check** (filed 2026-11-06, step 3): the check is step (d) of Q-167, since the release closed Q-252 first. `chore/dev-cycle-2026-11-07-0115`.
- **Restriction audit unit 6: the import walk reads plain `@path` imports only.** Merged
  68a05afe (Q-253 [1]). It takes effect from the next image release. Brief:
  `docs/working/briefs/closed/2026-11-03-import-walk-plain.md`.
- **Q-097: the exit scan's two older routes stay open, with reasons in the guide.** Merged
  3424799f (Q-257 [1]). Brief: `docs/working/briefs/closed/2026-11-05-exit-scan-older-routes.md`.
- **Q-147: the Q-089 source-set test landed, narrowed.** Merged 3a663f88 (Q-258 [1]). Brief:
  `docs/working/briefs/closed/2026-11-05-q089-source-guard-narrow.md`.
- **Q-079's design: the canon-instance proposal filter.** Self-merged 605d4c18. Design in
  `docs/working/research-2026-11-05-canon-proposal-filter.md`; the filter choice is Q-256.
  Brief: `docs/working/briefs/closed/2026-11-05-canon-proposal-filter.md`.
- **Restriction audit unit 5: the cycle runs migrations itself, and closes a cleared
  image-lag entry** (owner, 2026-11-01; the Now item "the cycle closes a cleared image-lag
  entry itself" was folded into it). Merged 89ed0db4 (Q-251 [1]; decision-log row 82). It
  takes effect from the next image release. Brief:
  `docs/working/briefs/closed/2026-11-02-cycle-runs-migrations.md`.
- **Health-check gate 12 counts days by date** (filed 2026-11-02, step 1: the DST-day
  flake). Self-merged 686eaf57 (build-loop self-merge). Brief:
  `docs/working/briefs/closed/2026-11-02-health-check-dst-day-count.md`.
- **Restriction audit unit 4: brief, marker and path grammar, the loop prompt** (owner,
  2026-11-01). Merged 3019016a (Q-250 [1]; decision-log row 81). Brief:
  `docs/working/briefs/closed/2026-11-02-relax-grammar-and-loop-prompt.md`.
- **Restriction audit unit 2: narrow the stops in the referenced workflows and skills**
  (owner, 2026-11-01). Merged 242081af (Q-248 [1], after a re-dispatch on Q-246 to merge
  main in; its decision-log row is 80). Brief:
  `docs/working/briefs/closed/2026-11-01-relax-referenced-prose-stops.md`
- **Restriction audit unit 3: drop the dev-cycle skill's out-of-scope rituals** (owner,
  2026-11-01). Merged 78dad60b (Q-249 [1], after a re-dispatch on Q-247); gate code, takes
  effect at the next release. Brief:
  `docs/working/briefs/closed/2026-11-01-relax-dev-cycle-skill-prose.md`
- **Restriction audit unit 1: the gate's git-state checks narrowed to in-scope threats**
  (owner, 2026-11-01). Merged 63ba32e9 (Q-245 [1]); takes effect at the next release. Brief:
  `docs/working/briefs/closed/2026-11-01-relax-gate-git-state.md`
- Q-234: `questions.sh migrate` run (owner, 2026-11-01): watches now in `docs/working/watching.md`; Q-173 (exit-scan split groups) closed, settled by Q-238 [1]. Branch `chore/q234-migrate`.
- **Failure patterns move out of `docs/thoughts/`; `docs/thoughts/` leaves the self-merge
  floor** (owner, 2026-10-31). The library is now `docs/failure-patterns.md`, still on the
  floor; other repos get the `failure-patterns-out-of-thoughts` migration after the next
  release (Q-227). Merged 18e9cb79 (Q-242 [1]). Brief:
  `docs/working/briefs/closed/2026-10-31-failure-patterns-out-of-thoughts.md`
- Bug: step 1's health check read WT while the orchestrator edited it: it now runs in a
  detached clean checkout of WT's HEAD (Q-239 [1]): merged 4c731ab7. Brief:
  `docs/working/briefs/closed/2026-10-30-health-check-clean-checkout.md`
- Bug: the brainstorm triggers counted their own output and re-fired on an unchanged Now
  (Q-240 [1]): merged c24c0916. Brief:
  `docs/working/briefs/closed/2026-10-30-brainstorm-trigger-count.md`
- Host settings.json merge (Q-106 [2]): `install.sh`'s host target runs the container's
  merge program inside its review; also closes Q-108. Merged 086f08c8 (Q-241 [1]).
- Questions doc owner-only, unit 3: the digest reads `watching.md`, agent work goes to the
  roadmap, global instructions updated (decision 040; Q-235 [1]): merged 01022de2. Brief:
  `docs/working/briefs/closed/2026-10-29-questions-owner-only-unit3.md`
- Bug: `migrations.sh check .` refused with a relative root (Q-237 [1]): merged ea1ab6fe.
  Brief: `docs/working/briefs/closed/2026-10-29-migrations-relative-root.md`
- Bug: the skill-frontmatter health check flaked (`echo | grep -q` under pipefail; Q-236 [1]):
  merged b0e907d6. Brief: `docs/working/briefs/closed/2026-10-29-skill-frontmatter-flake.md`
- Bug: the vanishing-file ancestor-listing test failed under load (find listed a churning
  `/tmp`; the fixture now keeps off shared `/tmp` ancestors): merged 431397bf (self-merge).
  Brief: `docs/working/briefs/closed/2026-10-29-flaky-vanish-test.md`
- Convention changes ship migrations the dev cycle runs first (owner feedback point 2,
  Q-231 [1] then Q-233 [1]): merged 6f364ba6. Brief:
  `docs/working/briefs/closed/2026-10-29-convention-migrations-first.md`
- Questions doc owner-only, unit 2 (`watching.md`, `questions.sh migrate`; Q-229 [1]): merged
  6ee39f24. Brief: `docs/working/briefs/closed/2026-10-29-questions-watching-file.md`
- Session answers approve merge entries (owner feedback point 1, Q-230 [1]): merged 014e5219.
  Brief: `docs/working/briefs/closed/2026-10-29-session-answers-for-merge-entries.md`
- Harness feedback file v1 (owner feedback point 4, Q-232 [1]): merged a8e941a5. Brief:
  `docs/working/briefs/closed/2026-10-29-harness-feedback-file.md`
- Failure-pattern steps where build loops run, checked at the gate (Q-226 [5], Q-228 [1]):
  merged f91d7d09. Brief: `docs/working/briefs/closed/2026-10-29-failure-pattern-loop-wiring.md`
- Health check: the three shellcheck findings in `test/questions-doc.bats` from Q-224's
  merge (two of them inert `!` assertions, now `run !` with a status check): done at
  a36df962 (build-loop self-merge). Brief:
  `docs/working/briefs/closed/2026-10-29-questions-doc-bats-lint.md`
- Exit scan: Q-173 group 1 remainder (A14, R3's remote half, A16): done at fd62dd3f
  (Q-225 [1], approved merge). Brief:
  `docs/working/briefs/closed/2026-10-28-exit-scan-group1-remainder.md`
- Questions doc owner-only, unit 1 (owner routes in `questions.sh`): done at 236f21ee
  (Q-224 [1], approved merge; gate code, reaches the gate at the next image release).
  Brief: `docs/working/briefs/closed/2026-10-28-questions-owner-routes.md`
- How the failure-pattern library is used (Q-223): research done at d32c7eb2 (build-loop
  self-merge); its options are Q-226. Brief:
  `docs/working/briefs/closed/2026-10-28-failure-pattern-use-review.md`
- The interview profile's README matches its scripts (settings values, the `cci` drift
  prompt, what preflight checks): done at 9b8a0b34 (build-loop self-merge). Brief:
  `docs/working/briefs/closed/2026-10-28-interview-readme-drift.md`
- The `cc-verify` host tool: done at 37b24c02 (Q-217 [1], build-loop approved merge). Brief:
  `docs/working/briefs/closed/2026-10-20-cc-verify-host-tool.md`
- Exit scan R6 (a relative `core.hooksPath` in a linked worktree) and the sort of Q-173's
  groups: done at 7a5b4f4a (Q-220 [1]). Brief:
  `docs/working/briefs/closed/2026-10-25-exit-scan-r6-hookspath.md`
- Widen the fix-drift lite check (decision 031's fourth trigger): done at 68287ee2
  (Q-219 [1]). Brief: `docs/working/briefs/closed/2026-10-25-widen-fix-drift-check.md`
- Log row 73's second trigger reworded as the same-uid residual: done at ce0f8463
  (Q-218 [1]). Brief: `docs/working/briefs/closed/2026-10-25-log-row-73-trigger.md`
- Decision 015's amendment, log row 66's close and row 53's Q-176/Q-177 amendment: done at
  4388056e (Q-216 [1], build-loop approved merge). Brief:
  `docs/working/briefs/closed/2026-10-20-decision-015-amendment.md`
- Q-146 [1] — self-improvement.sh commits for its implementer: done at 86993a8c (Q-197 [1]).
  Brief: `docs/working/briefs/closed/2026-10-17-q146-si-script-commits.md`
- `cc-isolated --profile` path-like values and the empty `--register` grant: done at
  c80fec22 (Q-195 [1]; host check Q-196 open). Brief:
  `docs/working/briefs/closed/2026-10-17-cc-isolated-profile-names.md`
- The repo rules file's import guard test: done at 43762305 (Q-198 [1]). Brief:
  `docs/working/briefs/closed/2026-10-17-claude-md-import-guard.md`
- Q-092 — drop the auto-approve hook's deny reader, with Q-177 [3]'s quote check: merged by
  hand at 79c8a6a6 and dfc78e9a.
- Measure router uptake (log row 66): Q-179 answered [1], close; recording it on row 66
  rides on the decision-015 brief. Tally: 45 multi-file merges since 2026-10-02, 26 carry
  pr-prep's line, 41 committed a rubric, 4 have neither (all 2026-10-02 to 2026-10-06).
- Merged-branch deletion in the health step: step 1 now runs `git branch -d` on merged branches without asking (`fix/dev-cycle-fewer-stops`, log row 74).
- Build-loop handoff brief closed: `--check-brief` reads `done` at 9bb19d2a (`feat/build-loop-u5`).
  Brief: `docs/working/briefs/closed/2026-10-02-build-loop-handoff.md`
- Doc drift from cycle 2026-10-02: done at f265d7f2 (`merge/ready-2026-10-15-r2`). Brief:
  `docs/working/briefs/closed/2026-10-02-doc-drift-cycle1.md`
- Q-096 — exit scan follows insteadOf targets: done at f265d7f2. Brief:
  `docs/working/briefs/closed/2026-10-02-exit-scan-insteadof-target.md`
- Landed by hand in f265d7f2 (2026-10-15): Q-110 (the health check's NOT RUN summary; the
  2026-10-17 health check's summary and runner both say 50), T69's stage race, Q-160 (the
  in-loop size re-check), the launcher's rebuild hint, one workspace per `cc-isolated` call,
  and the branch-verify research and divergent-design docs. Q-145 (the lib's ancestor
  listing) in fbe67674.
- `docs/constraints.md` exists (83b653d2, 4 hard and 11 soft constraints), so dispatch is on.

- Build-loop handoff: the dev cycle is an orchestrator loop that dispatches its briefs to
  build loops and merges what the gate allows (decision log row 72; units U0a to U5, the
  last merged with `feat/build-loop-u5`). Brief:
  `docs/working/briefs/closed/2026-10-02-build-loop-handoff.md`. Runs here only after the release
  (Q-156) and once `docs/constraints.md` exists (Q-155); Q-103 (the policy) is yours.
- Q-089: host-only tools get their own trust category (decision log row 71). Units A1+A2
  merged as 626dc300 and B as df18413a, on Q-148 [1]. Not live-verified: re-run install.sh, then
  `cc-isolated --list`, and edit an installed `cc-gitdir.sh` to see both refusals. Q-145's
  revisit clock: one 752 s health-check re-run on this landing (two `/tmp`-race failures).
- Q-088's spike (answered 2026-10-07, failure: the weaker nested sandbox still needs user
  namespaces; record `docs/spikes/weaker-nested-sandbox-cc-isolated.md`); it had stayed in Next.
- Q-075: evidence on the self-improvement loop's write surface, from an inventory, a hermetic
  stubbed run and a live permission check (`docs/working/si-trust-evidence-2026-10-14.md`). The
  loop stays dormant on Q-146: the children are unconfined from `/workspace` and cannot commit
  in a worktree.
- The dev cycle (skill and digest script, log rows 67–68, merge 90364c73); first cycle run
  2026-10-02.
- AGENTS.md names workflows by filename, not `@` import; guard test (log row 65, merge
  c9a370a). Removes ~89K tokens from every session and subagent in this repo.
- A router skill for every workflow except review-fix-loop (log row 66, merge 4225753).
