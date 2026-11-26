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
| [Q-379](#q-379--live-verify-hook-misses-loop-commits) | you: judgment | The hook that asks for a `Live-verified:` trailer does not see commits made by build loops or by the dev cy... | 2026-11-25 |
| [Q-383](#q-383--merge-gate-2026-11-25-dev-cycle-owner-facing-fixes-a9e7462b8223) | you: judgment | Merge the dev-cycle skill fixes now that the move-aside paste is out, as you asked in Q-380? | 2026-11-25 |
| [Q-350](#q-350--threat-model-walkthrough-2026-q4) | you: walkthrough | Walk through the risks you accepted in the build-loop design (about 20 minutes) and say for each: keep, tig... | 2026-11-20 |
| [Q-374](#q-374--image-lag) | you: terminal | Install the release that carries the three board changes you approved: the HTML page (`board.sh html`, Q-37... | 2026-11-24 |
<!-- index:end -->

## Open

### Q-383 · merge-gate-2026-11-25-dev-cycle-owner-facing-fixes-a9e7462b8223
**Needs:** you: judgment · **Opened:** 2026-11-25 · **Status:** OPEN

Merge the dev-cycle skill fixes now that the move-aside paste is out, as you asked in Q-380?

**If you say no:** the skill stays as it is on main. The branch stays unmerged, and its three remaining fixes wait.

- **Why it's yours:** `skills/dev-cycle/SKILL.md` is the dev cycle's own instructions, which the merge gate treats as its own code, so a change to it never merges without you. This is the same branch as Q-380, at its new tip.
- **What changed since Q-380** (the loop's report; I read the part that replaced item 1):
  - **Item 1 is now one sentence.** The listing call, the move-aside paste, the paragraph of rules for its entry and the two tests that ran those shell lines are gone. The sentence says that when the gate refuses a merge for untracked files in the main checkout, the cycle writes one terminal entry by hand, naming the paths.
  - **Main is merged in.** One conflict, in `docs/failure-patterns.md`, where main's new entry took the number this branch had used; both sides are kept and the branch's entries are renumbered.
  - **One departure from your note, yours to overrule:** the sentence still names the entry's slug, `main-checkout-files`. Every entry needs a slug, and without a fixed one each iteration could file a second entry for the same refusal. Only the name remains; the entry's rules are gone.
- **What it still does:**
  - Every merge entry, and the record under every merge, carries a line "How it was reviewed", taken from the branch's own review record.
  - What waits for the next release is one list, a line "At the next release:" in each open watch (an entry in `docs/working/watching.md`), and the release entry shows those asks above its paste.
  - When the cycle writes a brief, small roadmap Ideas that say they ride with a unit on that brief's paths are added to it.
  - Three one-sentence riders: staging a closed brief again after a late edit, a portable way to pass a list of names to a check, and what a fallback wakeup does.
- **How it was reviewed:** the one confirming pass you asked for ran as a full pass of the code-review skill (three fact-check runs, four critics). It was not clean: one finding raised to blocking by the skill's escalation rule and 18 lesser ones, all closed in one more commit (0857d3d8) that no review pass has read. That commit was checked by the tests, by mutation checks and by a lighter drift check. The blocking one was a sentence that could have put a shell wildcard (`?`) into a paste; it now says such a path is named in words. One lesser finding stands with a note: the sentence does not cover a path starting with `-` in the hand-written paste.
- **My read: merge it.** The part that kept producing faults is gone. What remains is rules written in prose for the cycle to follow, and a wording fault there shows up as an awkward entry, not as a wrong merge. The skill a session reads comes from the installed image, so nothing here takes effect until your next release, and the release entry (Q-374) is a second look. The review still did not end clean, which is the pattern Q-377 asks you about.
- **Size:** 211 lines added and 10 removed outside `docs/`: 116 added in the skill and 105 in tests (`git diff --stat main...a9e7462b8223 -- skills test`). It was 448 and 12 at Q-380.
- **Paths that never self-merge:** `skills/dev-cycle/SKILL.md` (gate code and a prompt file); `docs/failure-patterns.md` and `docs/reviews/override-log.md` (shared records, additions); `docs/reviews/self-eval-dev-cycle.md` and `docs/working/pre-mortem-dev-cycle-owner-facing-fixes.md` (new records not named after the brief).
- **What an attacker would want here:** text from a branch's review record, or from a watch, reaching a merge entry or the release entry as if the cycle wrote it; or a hand-written paste that moves the wrong files in your main checkout. The branch holds copied text to the cycle's rule on text it must not copy (written "(withheld: …)"), and the paste is now yours to read each time, since a session writes it by hand.
- **Tests (the loop's report):** the health check passes on the branch; the three suites that pin the skill pass, 125 of 125; the hermeticity lint is clean; `scripts/lib/migrations.sh check` exits 0, so no shape another repo follows changed; `confine-tests.sh --probe` exits 3 here (no confinement primitive), so the suites ran unconfined.
- **Read:** the diff, `git diff main...a9e7462b8223 -- skills/dev-cycle/SKILL.md`; the review record `docs/reviews/code-review-rubric-2026-11-25-dev-cycle-owner-facing-fixes.md` and the research doc `docs/working/research-2026-11-25-dev-cycle-owner-facing-fixes.md` (sections "Dispatch 3" and "Review pass 4"), both on the branch (`git show a9e7462b8223:PATH`).

TIP: a9e7462b822315148de1430d7f52bf5a5916bcf4

`--check`'s lines:

```
ok docs/working/briefs/2026-11-25-dev-cycle-owner-facing-fixes.md a9e7462b822315148de1430d7f52bf5a5916bcf4 42f02f962cd8dadba291fd41e24dd0ef7cb36e90
path docs/working/briefs/2026-11-25-dev-cycle-owner-facing-fixes.md M docs/failure-patterns.md
path docs/working/briefs/2026-11-25-dev-cycle-owner-facing-fixes.md A docs/reviews/code-review-rubric-2026-11-25-dev-cycle-owner-facing-fixes.md
path docs/working/briefs/2026-11-25-dev-cycle-owner-facing-fixes.md M docs/reviews/override-log.md
path docs/working/briefs/2026-11-25-dev-cycle-owner-facing-fixes.md A docs/reviews/self-eval-dev-cycle.md
path docs/working/briefs/2026-11-25-dev-cycle-owner-facing-fixes.md M docs/working/briefs/2026-11-25-dev-cycle-owner-facing-fixes.md
path docs/working/briefs/2026-11-25-dev-cycle-owner-facing-fixes.md A docs/working/pre-mortem-dev-cycle-owner-facing-fixes.md
path docs/working/briefs/2026-11-25-dev-cycle-owner-facing-fixes.md A docs/working/research-2026-11-25-dev-cycle-owner-facing-fixes.md
path docs/working/briefs/2026-11-25-dev-cycle-owner-facing-fixes.md M skills/dev-cycle/SKILL.md
path docs/working/briefs/2026-11-25-dev-cycle-owner-facing-fixes.md M test/scripts/build-loop-orchestrator.bats
rubric docs/working/briefs/2026-11-25-dev-cycle-owner-facing-fixes.md: clean docs/reviews/code-review-rubric-2026-11-25-dev-cycle-owner-facing-fixes.md: 1 red and 50 amber rows, none open
```

The loop's handoff note, quoted as it wrote it (its words, not checked line by line here):

```
> No question from this loop. This is the brief's third dispatch. It applies the owner's answer [3] (changes needed)
> to the merge entry Q-380: take item 1's mechanism out, leave one sentence, keep the rest, then run one confirming
> review pass. Record: docs/working/research-2026-11-25-dev-cycle-owner-facing-fixes.md, sections "Dispatch 3" and
> "Review pass 4".
>
> What was done:
> - Item 1 is one sentence in step 7 of the dev-cycle skill (skills/dev-cycle/SKILL.md). The read-only listing call,
>   the move-aside paste, the paragraph of rules for its entry and the two tests that ran those shell lines are gone.
>   When the gate refuses a merge for an untracked file in the main checkout, the cycle writes one terminal entry
>   (a paste for the owner to run) by hand, as an iteration did once before (the entry Q-368). The merge is still
>   retried every iteration.
> - Items 2 to 4 and the three one-sentence riders are kept: the "How it was reviewed" line in merge entries, the
>   list of what waits for the next release, and small roadmap Ideas attached to a brief (riders).
> - The skill grows by 96 lines over main, to 97.8 KB (142 lines before this dispatch). Changed lines outside
>   docs/: 221 (460 before).
>
> One point departs from the first reading of the answer, and is the owner's to overrule. The sentence names the
> entry's slug, main-checkout-files. The answer listed "the main-checkout-files entry" among what goes. The review
> showed that every entry must have a slug (the questions check refuses a heading without one), so with no fixed
> name each iteration would make one up and could file a second entry for one refusal. I read the answer as
> removing that entry's rules, which are gone, and kept its name: three words. The record's "Design choice 5" has
> both readings.
>
> Review, stated plainly: the confirming pass ran in full (three fact-check runs, the security, performance and
> API-consistency reviewers, a tech-debt triage, a self-evaluation of the skill) and was not clean. It found one
> red (merge-blocking) finding and eighteen ambers (findings that must be fixed or answered). All are closed in
> commit 0857d3d8. No review pass has read that commit. It was checked by the test suite, by mutation checks (each
> changed test was shown to fail when its rule is broken) and by the fix-drift check (a light review of a fix
> commit's prose, which found nothing). The answer gave one pass, so another needs the owner's word: option [3]
> of the merge entry this marker leads to.
> - The red. The new sentence told the cycle to name each refused path "as the gate printed it" and to move "those
>   files". The gate prints a lone "?" for a path with a space or another unusual character, and in a shell "?"
>   matches any one-character file name. The security reviewer rated it amber; the review's rule for two sources on
>   one point raised it to red, since a fact-check found the record's matching claim false. Fixed: a path printed
>   as "?" is named in words and never goes into the paste.
> - Six ambers in the skill's text, five fixed. Three more limits on the hand-written paste: each path in single
>   quotes, nothing overwritten, nothing moved that lies behind a link. The slug, above. In the release list, the
>   owner's replies were read back before an image-lag entry closes but not before an image-off-main entry closes
>   (the two kinds of release entry the cycle files), so those replies were lost. A rider that a loop leaves out is
>   now named on its line, so the cycle can tell which rider it was. And the wording for a review record the gate
>   could not use was corrected a third time: the gate's own words now come first.
> - The sixth stands, with a revisit trigger: the sentence does not say how to write a path that starts with "-",
>   or what a paste does when its cd fails on the host. That is the form of the command, left to the hand.
> - Twelve ambers outside the skill's text: test comments, two test pins and the records (figures, citations).
> Rubric: docs/reviews/code-review-rubric-2026-11-25-dev-cycle-owner-facing-fixes.md; its pass-4 paragraph says
> the same. Ambers per pass: 10, 8, 14, 18.
>
> For the dev cycle to apply (all in the record's section "For the dev cycle"):
> - File Idea 1 on the roadmap: a tested script for a merge refused for files in the main checkout, the unit the
>   answer to Q-380 named. No step of the skill collects a merged unit's follow-ups, so nothing else carries it.
>   Its trigger to build: a third such refusal.
> - Add the "At the next release:" line that section gives to watch Q-167 (the post-install host checks, whose
>   ask has missed three installs). It is the first line of the release list.
> - Three roadmap Ideas this unit builds, to remove; Ideas 2, 3, 6 and 7 of that section, to add.
> - Two sentences in docs/dev-cycle.md (the owner's file, not edited) that this change makes incomplete.
> - The branch merged main at 39266066. Main's new entry FP-191 in docs/failure-patterns.md (the library of
>   root-caused bugs) met this branch's FP-191 to FP-194, which are now FP-192 to FP-195. FP-196 is new here.
>
> Tests: scripts/health-check.sh passes on the final tree; the three suites that pin the skill, 125 of 125 (two
> cases fewer than before: the ones that ran the removed shell lines); scripts/hermeticity-lint clean; the
> migrations check is clean (no shape another repo follows changed); scripts/confine-tests.sh --probe exits 3 here
> (no confinement primitive in the sandbox), so the suites ran unconfined, as the brief allows.
>
> Co-Authored-By: Claude Fable 5.2 <noreply@anthropic.com>
> Claude-Session: https://claude.ai/code/session_01LnnDaGQJancjzTVUJXw76t
```

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] merge** | The gate merges this tip into main; it is live at the next release | About 10 minutes with the skill's diff, or none if you take my read | A rule's wording is off and an entry reads oddly after the next release; one `git revert` undoes the merge |
| **[2] drop** | The brief closes and the branch stays unmerged as reference | None | The three remaining fixes are lost with it |
| **[3] changes needed** | The branch goes back to its loop with your note; this would be its fourth and last dispatch | One line saying what to change | About 1 to 2 million more tokens, then a new entry at its new tip |

- **Blocks:** nothing else waits on this.
- **Interim:** the branch stays unmerged and the skill on main is unchanged.
- **If the answer differs:** nothing is redone.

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

Install the release that carries the three board changes you approved: the HTML page (`board.sh html`, Q-372), the answers file (`board.sh answer-file`, Q-375) and the fix that makes `answer` print the text to paste when it stops early (Q-378).

**If you say no:** sessions keep running the image built from main c7ad320b (the release you installed for Q-367). The board in the image stays text-only, with no `html` or `answer-file` command. Nothing else waits on it.

- **Why it's yours:** the release runs on your host machine, not in a sandbox session.
- **C (the image's commit):** c7ad320b6c4b5af2cf2ebafcad4199e4a1ce1399 · **M (main):** 39266066428165b432c184249d8202cb6a3ab8c8
- **Merged without your review:**
  - fb75ff9e "Merge branch 'fix/restamp-test-strategy-reports' (build-loop self-merge)": one line changed in each of five report stamp files of the `test-strategy` skill's tests (the harness hash), so the health check stops printing 24 stale-report warnings on every run. No report was regenerated and no code changed; the image carries no `test/` file a session runs as a gate.
  - 61041892 "Merge branch 'docs/roadmap-ideas-audit' (build-loop self-merge)": one research doc under `docs/` (the audit of the roadmap's Ideas behind Q-376) and its brief's status line. The image carries none of `docs/`.
  - e80b11b7 "Merge branch 'docs/fact-check-policy-practice' (build-loop self-merge)": one research doc under `docs/` (the count of fact-check runs behind Q-377) and its brief's status line.
  - 41b33eba "Merge branch 'docs/guides-pasted-examples' (build-loop self-merge)": seven guides under `guides/`, which the image does carry and sessions in every repo read. In 17 example blocks the note that followed a command is now a `#` line above it or a sentence beside the block (33 notes; no command changed), and three sentences are added: `guides/cc-isolated-usage.md` on what to copy, `guides/validation-gates.md` on the three git variables the commit helper drops, and `guides/parallel-sessions.md` on the cycle picking up a brief written by hand. Reviewed in three passes by the loop's own reviewers (its record: `docs/reviews/code-review-rubric-2026-11-25-guides-pasted-examples.md`, no blocking finding). To see it: `git diff bdbefc62 41b33eba -- guides/`.
  - 42e61464 "Merge branch 'test/live-verify-gate-outside-repo' (build-loop self-merge)": ten new test cases in `test/hooks/live-verify-gate.bats` and no change to the hook. The image carries no `test/` file. What the cases found is Q-379.
  - 11202839 "Merge branch 'test/hook-tests-that-cannot-fail' (build-loop self-merge)": five files under `test/hooks/` and no change to any hook. Three test defects are fixed (a variable set for the wrong side of a pipe; a skip on a missing repo file; cases that failed with a blank in the temp path), and a new helper keeps the caller's git settings out of three suites. The image carries no `test/` file.
  - 044545c3 "Merge branch 'test/guides-paste-check' (build-loop self-merge)": four guides under `guides/`, which the image carries, and a new test. In three guides a comment line that broke a pasted block is moved or reworded (`guides/bare-host-hook-wiring.md`, `guides/claude-config-security-checkup.md`, `guides/skill-trigger-guide.md`; no command changed), and `guides/README.md` gains one sentence naming the test. The test (`test/guides-paste-check.bats`, not in the image) pastes every guide's shell block into a restricted zsh. Its loop's third review pass was not clean, and the fixes for it were tested but not reviewed again. To see the guide changes: `git diff 04cfc389 044545c3 -- guides/`.
  - 9a4e67d8 "Merge branch 'docs/rerun-040-asks-research' (build-loop self-merge)": one research doc under `docs/` (the rerun on how many asks reach you; it found no change is needed) and its brief's status line.
- **What changes for you:**
  - 8d89a32b "Merge branch 'feat/board-html' (build-loop approved merge)": `board.sh html [OUT]` writes a static, read-only HTML page of the cross-project board (Waiting on you, Playable, Active, Parked), with no JavaScript and no external resources.
  - 33abb585 "Merge branch 'feat/board-answer-file' (build-loop approved merge)": `board.sh answer-file FILE [--dry-run]` answers questions across all projects from one saved board listing, through the existing `answer` checks.
  - dcb63ad5 "Merge branch 'fix/board-answer-paste-on-early-stop' (build-loop approved merge)": `board.sh answer` and `answer-file` now print `NOT WRITTEN to PROJECT: REASON` and the line to paste on every stop before your answer is written, also when one of their own commands fails. Two cases now exit 2, "refused before reading any repo": no temp directory, and a registry file that cannot be read.
  - All three put files under `scripts/lib/`, which the gate counts as its own code by path, so the image counts as behind even though no gate script uses them.
- **Routine merges:** 35 (cycle lands, records only).
- **Full list:** `git -c log.showSignature=false log --first-parent --format='%h %s' c7ad320b6c4b5af2cf2ebafcad4199e4a1ce1399..39266066428165b432c184249d8202cb6a3ab8c8`
- **Paths changed outside `docs/`:** `guides/README.md`, `guides/bare-host-hook-wiring.md`, `guides/cc-isolated-usage.md`, `guides/claude-config-security-checkup.md`, `guides/cross-project-board.md`, `guides/devcontainer-setup.md`, `guides/harness-feedback.md`, `guides/parallel-sessions.md`, `guides/skill-trigger-guide.md`, `guides/test-hermeticity.md`, `guides/validation-gates.md`, `scripts/board.sh`, `scripts/lib/board-answer-file.sh`, `scripts/lib/board-answer.sh`, `scripts/lib/board-collect.sh`, `scripts/lib/board-html.py`, `test/guides-paste-check.bats`, `test/guides-paste-check.py`, `test/hooks/guard-trusted-writes.bats`, `test/hooks/hermetic-git.bash`, `test/hooks/hermetic-git.bats`, `test/hooks/live-verify-gate.bats`, `test/hooks/log-usage.bats`, `test/scripts/board.bats`, `test/skills/test-strategy/output/tc-ts1-installment-split.py.stamp`, `test/skills/test-strategy/output/tc-ts2-webhook-client.go.stamp`, `test/skills/test-strategy/output/tc-ts3-nightly-export-schedule.py.stamp`, `test/skills/test-strategy/output/tc-ts4-token-cache.ts.stamp`, `test/skills/test-strategy/output/tc-ts5-order-sync.py.stamp` (and 41 under `docs/`, which the image does not carry).

Run on the host, from a checkout at main's tip, then start a new sandbox session:

```
sh -c 'n=0; if cd "/home/magfrump/claude-workflows"; then n=1; fi; if h="$(git rev-parse HEAD)" && test "$h" = "$(git rev-parse refs/heads/main)"; then n=$((n+1)); else echo "release refused: this checkout is not at the tip of main"; fi; for p in scripts/build-loop.sh scripts/d6.sh scripts/dev-cycle.sh scripts/questions.sh scripts/lib/ skills/dev-cycle/ devcontainer-config/install.sh; do if g="$(git rev-parse "HEAD:$p")" && test "$g" = "$(git rev-parse "39266066428165b432c184249d8202cb6a3ab8c8:$p")"; then n=$((n+1)); else echo "release refused: $p changed after M: run the dev cycle for a new paste"; fi; done; case "$n" in 9) ./devcontainer-config/install.sh;; *) echo "release refused: $n of 9 checks passed"; false;; esac'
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

