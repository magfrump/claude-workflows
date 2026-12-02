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
| [Q-388](#q-388--merge-2026-11-26-egress-android-review-fix-loop-637a84e23385) | you: judgment | Merge the wording fixes from the full review-fix loop on the Android egress profile, the fourth of the five... | 2026-11-26 |
| [Q-389](#q-389--merge-gate-2026-11-26-questions-feedback-guard-review-fix-loop-d396a36f6890) | you: judgment | Merge the fixes from the full review-fix loop on three 2026-11-20 merges (the questions script's section ch... | 2026-12-01 |
| [Q-390](#q-390--merge-gate-2026-11-26-code-review-every-pass-2a70f7b010b8) | you: judgment | Merge the change that makes every build loop review with the code-review skill on every pass, at its new ti... | 2026-12-01 |
| [Q-350](#q-350--threat-model-walkthrough-2026-q4) | you: walkthrough | Walk through the risks you accepted in the build-loop design (about 20 minutes) and say for each: keep, tig... | 2026-11-20 |
<!-- index:end -->

## Open

### Q-390 · merge-gate-2026-11-26-code-review-every-pass-2a70f7b010b8
**Needs:** you: judgment · **Opened:** 2026-12-01 · **Status:** OPEN

Merge the change that makes every build loop review with the code-review skill on every pass, at its new tip? You approved an earlier tip of this same branch in Q-385 [1] (the archived merge entry), but the gate refused that merge for a conflict with main, and an approval does not carry to a new tip.

**If you say no:** nothing changes on main; loops keep being told to use the skill only by a line in each brief the cycle writes, and loop 2 of the five re-reviews (the cycle's readers, which shares two files with this branch) stays unstarted.

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] merge** | The gate merges this tip; it takes effect at your next release | none, or a minute with the diff below | one `git revert` undoes it; the gate code it adds only prints an advisory line |
| **[2] drop** | The brief closes; the branch stays as reference | none | the policy you chose in Q-384 stays written only in briefs |
| **[3] changes needed** | Your note goes back to the loop | one line | another loop run (its fourth and last dispatch under the cap) and a new entry |

- **What changed since the tip you approved (e062a15b):** main was merged in, and two more review passes ran. Their fixes outside `docs/` are small (commit 71c91903): one comment clause in `scripts/lib/rubric-check.sh`, one sentence of `workflows/pr-prep.md` step 3a that now points to the code-review skill's Step 1 for the range of a loop pass instead of restating it (the restatement was found incomplete four times), and one test's name. The rest is the review record and research doc.
- **What the branch does, as in Q-385:** every build loop's prompt says each review pass is a run of the code-review skill (`--loop-pass` on every pass but the last, which makes three fact-check runs); the rubric format gains a `Fact-check runs: 1, 1, 3` line, which the gate prints in merge entries (advisory, no verdict changes); pr-prep step 3a says the same of the first pass. 298 lines added and 13 removed outside `docs/`, in 13 files, most of them tests (`git diff --stat main...2a70f7b010b8 -- . ':!docs'`).
- **How it was reviewed:** the committed rubric `docs/reviews/code-review-rubric-2026-11-26-feat-code-review-every-pass.md`, 1 red and 32 amber rows, none open. By the loop's report, five code-review passes over three dispatches (fact-check runs 1, 1, 3, 3, 1); neither confirming pass came back clean, so the rubric has no "Loop closed at" line. The last pass read the fixes made after the last confirming pass.
- **My read: merge it.** It is the change you already approved, plus a comment and a sentence.
- **Why it's yours:** it changes `scripts/build-loop.sh` and `scripts/lib/` (the gate's own code), `workflows/pr-prep.md` (this repo's never-self-merge line) and skill text.
- **What an attacker would want here:** text a stranger wrote that reaches a review rubric passing through the gate's new line into a merge entry as if checked; the line takes only digits and commas, anything else prints as one of three fixed words.
- **Conflict note:** `git merge-tree` shows no conflict with main or with Q-388's branch, but one with Q-389's branch, in `docs/reviews/override-log.md` (both add rows at its end). If you approve both, the second to merge goes back to its loop once to merge main in, without asking you, and its new tip then gets a new merge entry (as happened to this branch after Q-385).
- **Follow-ups the loop names, filed on the roadmap when this merges:** the dev-cycle skill has no wording yet for the new `Fact-check runs` line; `skills/code-review/SKILL.md` could name that line; two notes on code this branch did not change.
- **Read:** `git diff main...2a70f7b010b8 -- scripts/build-loop.sh workflows/pr-prep.md skills/code-review/references/rubric.md`; the rubric and the research doc `docs/working/research-2026-11-26-code-review-every-pass.md` on the branch (`git show 2a70f7b010b8:PATH`), sections "Dispatch 2" and "Dispatch 3"; the brief `docs/working/briefs/2026-11-26-code-review-every-pass.md`.

TIP: 2a70f7b010b8bc0635fda22f4ab48464b6735175

`--check`'s lines:

```
ok docs/working/briefs/2026-11-26-code-review-every-pass.md 2a70f7b010b8bc0635fda22f4ab48464b6735175 fd14be03ee8bc4b1eccc8b0e9d318bfe71730cc8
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
rubric docs/working/briefs/2026-11-26-code-review-every-pass.md: clean docs/reviews/code-review-rubric-2026-11-26-feat-code-review-every-pass.md: 1 red and 32 amber rows, none open
```

- **Blocks:** loop 2 of the Now item "full review-fix loops" and the Now item "review-fix loop fix discipline", both of which change files this branch changes.
- **Interim:** the branch stays unmerged; every brief the cycle writes keeps naming the review rule in its acceptance criteria.
- **If the answer differs:** nothing is redone.

### Q-389 · merge-gate-2026-11-26-questions-feedback-guard-review-fix-loop-d396a36f6890
**Needs:** you: judgment · **Opened:** 2026-12-01 · **Status:** OPEN

Merge the fixes from the full review-fix loop on three 2026-11-20 merges (the questions script's section check, the feedback script's `rename` command, and the write guard's deny of a path spelled with `..`), the last of the five re-reviews you asked for in Q-384 (the archived entry that restored the review policy)?

**If you say no:** the three changes stay as they merged on one reviewer's pass, with the defects this loop found in them: `questions.sh migrate` can split an entry that holds a heading line inside a code fence, the write guard gives a wrong reason (but the right verdict) for some `..` paths, and the `rename` line an `ingest` refusal prints fails when pasted outside the checkout's top directory.

- **Why it's yours:** it changes `scripts/questions.sh`, which the gate counts as its own code (the dev cycle runs it through the image on every iteration), so it can only merge on your word; it also changes the write-guard hook `hooks/guard-trusted-writes.py`.
- **What it does** (outside `docs/`: 695 lines added and 93 removed in 10 files, about half of them tests):
  - `questions.sh migrate` refuses, naming the entry, the line and the reason and writing nothing, to move an entry when the file has, in that entry or above it, a line the dev cycle's fence reader cannot follow (a code fence inside a list item, an HTML comment left open at the end of its line). Before, it moved such entries blindly and could split one in two. A repo in that state cannot run the decision-040 migration (agent and watch entries out of `questions.md`) until that line is fixed by hand.
  - `questions.sh check` prints one warning line, and still passes, for a questions file whose entries the dev cycle's answer reader cannot read (an unclosed fence, a fence line that reader refuses, a question heading inside a fence). See the loop's question below.
  - The write guard's `..` deny text appears only where the path reads as a policy file, and a non-string path no longer prints a traceback. It denied these paths correctly before; only the reason changes.
  - `scripts/harness-feedback.py`'s `rename` hint works from any directory; `scripts/lite-review.py` gets a 4-line prompt fix for the fix-drift check (the small model call that reads fix commits for prose that no longer matches the code).
- **How it was reviewed:** the committed rubric `docs/reviews/code-review-rubric-2026-11-26-questions-feedback-guard-review-fix-loop.md`, 6 red and 51 amber rows, none open. By the loop's report: three passes, each a run of the code-review skill (22 reviewer agents, about 3.78M tokens). It ended at the cap of three passes with no clean pass: every pass found a behaviour defect, the last one too, and the last fixes (95ec963b, c1f7eb33) were read by no pass, only by the tests, one deliberately broken copy of the code per new test, and the fix-drift check. A fourth pass is yours to ask for, as [3].
- **My read: merge it.** The fixes close real defects in a script every cycle runs, and the one behaviour change (`migrate` refusing what it used to split) fails safe. The risk is the unreviewed last fix commit to `scripts/questions.sh`; the health check runs its 195 new test lines after a merge.
- **What an attacker would want here:** text from outside (a pasted answer, a loop's marker copied into an entry) shaped so that `questions.sh` reads or moves an entry other than the one it appears to be, so an answer lands on the wrong question; this change narrows that (it refuses the fence shapes that misled it) and adds no new input.
- **Paths that would not self-merge:** `scripts/questions.sh` (gate code); `hooks/guard-trusted-writes.py` (a hook); `docs/reviews/override-log.md` and `docs/failure-patterns.md` (shared records). `git merge-tree` shows no conflict with main or with Q-388's branch.
- **Read:** the diff, `git diff main...d396a36f6890 -- scripts hooks guides`; the research doc's "Design choices" and "For the dev cycle" sections, `git show d396a36f6890:docs/working/research-2026-11-26-questions-feedback-guard-review-fix-loop.md`; the brief `docs/working/briefs/2026-11-26-questions-feedback-guard-review-fix-loop.md`.

**The loop's question, folded into this one:** should `questions.sh check` refuse (exit 1) a questions file the answer reader cannot read, instead of warning? The loop built the warning; the security reviewer asked for a refusal. A warning can be made a refusal later with one line, while a refusal turns repos that pass today red at their next install (failure pattern FP-113 in `docs/failure-patterns.md`). **[1] accepts the warning.** To pick the refusal instead, answer [3] and say which: refuse all three shapes, or refuse an unclosed fence and a fenced heading and warn on the rest.

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] merge** | lands as built, `check` warns | none | answers in an unreadable file stay unread until someone acts on the warning |
| **[2] drop** | the brief closes; the three changes stay as they merged on 2026-11-20 | none now | the defects above stay in a script every cycle runs |
| **[3] changes needed** | your note goes back to the loop (a refusal in `check`, or a fourth review pass) | another loop run, about 1M+ tokens, and a new entry at its new tip | a delay only |

TIP: d396a36f6890fc3b3130ed9e5a42afcbc5db29bd

`--check`'s lines:

```
ok docs/working/briefs/2026-11-26-questions-feedback-guard-review-fix-loop.md d396a36f6890fc3b3130ed9e5a42afcbc5db29bd 9a23826178361e5b3572f91969ad5ce66fb49fb7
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

The loop's handoff note, as `--marker` printed it (its words, not checked line by line here). In it, "must-fix", "must-address" and "advisory" are the review's red, amber and green grades; "FP-113" is an entry in `docs/failure-patterns.md`; its question and table are the one folded into this entry above.

```
> Three merges of 2026-11-20 got the full review they had skipped: the questions script's section check, the feedback script's rename command, and the write guard's deny of a path spelled with `..`.
> Three passes ran, each a /code-review run (fact-check agents, then critics), 22 reviewer agents in all, about 3.78M tokens.
>
> How it ended: at the review-fix loop's cap of three passes, not on two clean passes. Every pass found a defect in behaviour, the final one too.
> The final pass's findings are all fixed and were checked by the test suites, by one deliberately broken copy of the code per new test, and by the fix-drift check (a small model call that reads fix commits for prose that no longer matches the code).
> No review pass has read those last fixes. A fourth pass is yours to ask for when you answer the merge entry.
>
> What was found (the record is docs/reviews/code-review-rubric-2026-11-26-questions-feedback-guard-review-fix-loop.md):
> - 6 must-fix rows, all fixed. `questions.sh migrate` could move half of an entry that holds a heading line inside a code fence; all three passes found a form of it, and the first two fixes each let more shapes through.
>   The write guard gave a wrong reason for some `..` paths (found twice; it denied them correctly throughout). The `rename` command that an `ingest` refusal prints failed when pasted outside the checkout's top directory.
> - 51 must-address rows: 47 fixed, 4 routed with a reason and a revisit trigger each.
> - 46 advisory rows: fixed where cheap, the rest declined or routed, each with a row in the override log (docs/reviews/override-log.md).
>
> One change you may meet. `questions.sh migrate` now refuses to move an entry when the questions file has, in that entry or above it, a line the dev cycle's fence reader cannot follow (a code fence inside a list item, an HTML comment left open at the end of its line).
> It names the entry, the line and the reason, and writes nothing. A repo in that state cannot run the decision-040 migration (the one that moves agent and watch entries out of questions.md) until that line is fixed by hand.
> Before this loop it moved such entries blindly, and could split one in two.
>
> One question, with a tentative pick already built. The design record is in docs/working/research-2026-11-26-questions-feedback-guard-review-fix-loop.md, section "Design choices".
> `questions.sh check` used to pass in silence a questions.md that the dev cycle's answer reader reads no entry of: one with an unclosed code fence, a fence line that reader refuses, or a question heading inside a fence.
> I made `check` print one warning line and keep its exit code. The security reviewer asked for a refusal instead.
> Tiebreaker for the pick: a warning can be tightened to a refusal later with one line, while a refusal turns repos that pass today red at their next install (the failure the pattern library records as FP-113, docs/failure-patterns.md).
> Should `check` refuse such a file?
>
> | Option | What it means | Cost to you | If it's wrong |
> |---|---|---|---|
> | **[1] Keep the warning** (the pick) | `check` passes and prints one warning line | none | answers in that file stay unread until someone acts on the warning |
> | **[2] Refuse** | `check` exits 1, as the answer reader does | each repo with such a line fails its health check until the line is fixed by hand | repos that pass today go red at the next install |
> | **[3] Refuse two, warn one** | refuse an unclosed fence or a fenced heading; warn on a fence line the reader refuses | as [2], for fewer files | as [2], on fewer repos |
>
> Routed and not fixed: 13 items in the research doc's last section, "For the dev cycle".
> Among them: the cross-project board reads any `check` failure as an unreadable repo, no writer of the questions files or the idea log takes a lock, and the three scripts' size and duplicated logic.
```

### Q-388 · merge-2026-11-26-egress-android-review-fix-loop-637a84e23385
**Needs:** you: judgment · **Opened:** 2026-11-26 · **Status:** OPEN

Merge the wording fixes from the full review-fix loop on the Android egress profile, the fourth of the five re-reviews you asked for in Q-384 (the archived entry that followed the review measurement)?

**If you say no:** the profile's comments and two guides keep saying more than their sources show about a 2026-11-07 probe, and nothing a session can reach changes either way.

- **Why it's yours:** `devcontainer-config/egress/android.txt` is an enforcement file (it decides which hosts an Android sandbox session can reach), and the cycle writes such a brief as review. Only comment lines of it change.
- **What it does:** no host line of the profile changes. I checked the diff: every changed line of `android.txt` is a comment, and the loop composed the allowed list before and after and found it identical. What changes is wording:
  - the profile's record of the 2026-11-07 fronting test now says what the test could not show (four Host names tried, no direct comparison), and cites its sources as they read;
  - `guides/cc-isolated-usage.md` says the same in its Android section;
  - `guides/validation-gates.md` no longer says the commit helper's git calls are not steered by the child's files (a child's ignore and attributes files do shape what is committed);
  - one new test pins the seven names the Android profile adds, so a comment line that loses its `#` cannot become an allowed host unseen.
- **How it was reviewed:** three passes, each a run of the code-review skill with the security critic; the rubric's line reads `Fact-check runs: 1, 1, 3`. No blocking finding; 20 lesser ones, of which 16 are fixed, 3 passed to the cycle with a note, and 1 is in a commit message, which cannot be edited. It stopped at the cap of three rounds with no clean pass: the third pass caught a wrong sentence the loop itself had written in the second. The last fix commit (54d2de34) was read by no pass; it changes comments and guide text only.
- **My read: merge it.** Nothing here changes what a session can reach, and the comments are closer to their sources than they were. The three commits that touch the profile each carry their `Live-verified: no` line with a reason.
- **What follows a merge, none of it needed first:** one host paste for you, which the cycle files as its own entry once this merges (it shows whether the Gradle plugin host can be used to reach another site through its front end, which the sandbox cannot test); and four roadmap items the loop names. Because the profile's file changes, the install after this merge re-blesses it, and the release entry will then ask you for the bless's hint lines (watch Q-167).
- **Cost:** 1.98M tokens, against the loop's own estimate of about 1.7M.
- **Size:** 73 lines added and 26 removed outside `docs/`, in 4 files (`git diff --stat main...637a84e23385 -- . ':!docs'`).
- **Paths that would not self-merge by the cycle's choice or the gate's rule:** `devcontainer-config/egress/android.txt` (an enforcement file); `docs/reviews/override-log.md` (a shared record, 12 rows added).
- **Tests (the loop's report):** the health check passed on the branch's final tree (2,984 cases, none failing); the hermeticity lint is clean; `scripts/confine-tests.sh --probe` exits 3 here (no confinement primitive in the sandbox), so the suites ran unconfined, as the brief allows.
- **Read:** the diff, `git diff main...637a84e23385 -- devcontainer-config/egress/android.txt guides/`; the review record `docs/reviews/code-review-rubric-2026-11-26-fix-egress-android-review-fix-loop.md` and the research doc `docs/working/research-2026-11-26-egress-android-review-fix-loop.md`, both on the branch (`git show 637a84e23385:PATH`); the brief `docs/working/briefs/2026-11-26-egress-android-review-fix-loop.md`.

TIP: 637a84e233850d03fbc88d0188f9626784aa4ff9

`--check`'s lines:

```
ok docs/working/briefs/2026-11-26-egress-android-review-fix-loop.md 637a84e233850d03fbc88d0188f9626784aa4ff9 62003297c384fccba919e77f0c8cb022bbb0c8e0
path docs/working/briefs/2026-11-26-egress-android-review-fix-loop.md M devcontainer-config/egress/android.txt
path docs/working/briefs/2026-11-26-egress-android-review-fix-loop.md A docs/reviews/code-review-rubric-2026-11-26-fix-egress-android-review-fix-loop.md
path docs/working/briefs/2026-11-26-egress-android-review-fix-loop.md M docs/reviews/override-log.md
path docs/working/briefs/2026-11-26-egress-android-review-fix-loop.md M docs/working/briefs/2026-11-26-egress-android-review-fix-loop.md
path docs/working/briefs/2026-11-26-egress-android-review-fix-loop.md A docs/working/research-2026-11-26-egress-android-review-fix-loop.md
path docs/working/briefs/2026-11-26-egress-android-review-fix-loop.md M guides/cc-isolated-usage.md
path docs/working/briefs/2026-11-26-egress-android-review-fix-loop.md M guides/validation-gates.md
path docs/working/briefs/2026-11-26-egress-android-review-fix-loop.md M test/cc-isolated-functions.bats
rubric docs/working/briefs/2026-11-26-egress-android-review-fix-loop.md: clean docs/reviews/code-review-rubric-2026-11-26-fix-egress-android-review-fix-loop.md: 0 red and 20 amber rows, none open
```

The loop's handoff note, quoted as it wrote it (its words, not checked line by line here). In it, "red", "amber" and "green" are the review's three grades (blocking; fix or answer; advisory); "fronting" means reaching one site through another site's front end by naming it in the request's Host header; "herald" is the belegarth-herald project, whose build first met this host; "Gate 1e" is the self-improvement loop's test gate; "constraint S1" is the line in `docs/constraints.md` on weighing a restriction against the risk it removes. The paste in its item 1 is not for you to run from here: the cycle files it as its own entry after a merge.

```
> How the loop ended: at the cap of three review iterations, not on two clean passes. No pass was clean. Every red and amber row a pass found is fixed or routed and none is open, but the last fix commit (54d2de34) has been read by no review pass.
>
> What this is: the full review-fix loop for two units that merged on 2026-11-24 after one reviewer each: 65c65bc5 (the Android egress profile's comment on two probe results, and its guide bullet) and f96bdadd (one paragraph of guides/validation-gates.md).
> Three /code-review passes ran: a loop pass over the two merge diffs, a loop pass over its fixes, and the final confirming pass over the text as it stands. Fact-check runs: 1, 1, 3.
>
> Nothing found was behavioural. No host line of the profile changed: an android sandbox is allowed the same seven names on top of base as before, checked by composing the list before and after (byte-identical).
> So no fix widens what a session can reach, and there is no new residual risk to state (constraint S1 in docs/constraints.md asks a widening to state one).
>
> What the passes found was wording, in the profile's comments and two guides:
> - The record of the 2026-11-07 fronting test said "refused" without the test's limits (four Hosts, no direct comparison, no Host known to be served by the name's own front end), cited its sources by words they do not use, and gave the wrong date and decision record for when the name was added.
> - One sentence this loop wrote itself in pass 2 was wrong, and pass 3 caught it: it read the probe's DNS answers as the upstream pool's, but they come from the resolver pin (decision 039, docs/decisions/039-pin-resolver-to-phase-a.md).
> - The guide said the commit helper's git calls are not steered by the child's files; a child's .gitignore, .gitattributes and nested repos do shape what is committed.
>
> Rows, in docs/reviews/code-review-rubric-2026-11-26-fix-egress-android-review-fix-loop.md: 0 red, 20 amber, 27 green.
> Amber: 16 fixed, 3 deferred to the cycle with override-log rows, 1 accepted as immutable (two clauses in this branch's own commit messages).
> Green: 19 fixed, 3 deferred, 3 declined, 2 acknowledged.
> The fronting paragraph's limit re-fired twice after being fixed (the review-fix loop's stuck-loop signal); the third fix states it as a property of the test, not of the front end.
>
> For the cycle to file once this merges. Full text of each is in docs/working/research-2026-11-26-egress-android-review-fix-loop.md, section "For the dev cycle".
>
> 1. One host paste for the owner (route `you: terminal`: work that needs the owner's machine, not a decision). It shows what the sandbox cannot: whether the front end behind plugins-artifacts.gradle.org routes by Host header to another site it serves. On the host, outside any container:
>
>     b=$(mktemp); probe() { r=$(curl -sS -m 10 -o "$b" -w '%{http_code}' "$@" 2>&1); t=$(grep -o -i -m1 '<title>[^<]*' "$b" | head -c 50); echo "$r $t"; }
>     for tgt in plugins-artifacts.gradle.org plugins.gradle.org registry.npmjs.org repo.maven.apache.org www.cloudflare.com; do
>       printf '%-30s fronted=[%s] direct=[%s]\n' "$tgt" "$(probe -H "Host: $tgt" https://plugins-artifacts.gradle.org/)" "$(probe "https://$tgt/")"
>     done; rm -f "$b"
>
>    Reading it: the first line is the control (the name's own Host). On the other four, a fronted= that matches that line's direct= means the name fronts, and the profile and guide must say so; a refusal on all four means refused for these too.
>    All five Hosts are names the profiles already allow. That the last three share a provider's edge with the name is this session's belief from memory, unverified in the sandbox; the direct= column makes the result readable either way.
>    Interim: the profile says the 403s are a refusal for the Hosts tried and that the test does not rule out routing among the front end's own tenants.
>
> 2. Roadmap item (agent work). Records this brief could not edit still state the old facts: decision-log row 76 (docs/decisions/log.md:99) and decision 039's state line say the probe or the live result is pending.
>    Three comments in enforcement files do too (devcontainer-config/init-firewall.sh:223 and :1248, devcontainer-config/egress/lean.txt:16); that unit needs a Live-verified trailer and a bypass-family pre-mortem.
>
> 3. For the owner to read (route `you: fyi`): docs/human-author/answers-11-7-26.txt and several other answers files sit untracked in the owner's checkout. Until that one is committed, the 2026-11-07 result is citable only through an agent's transcription.
>
> 4. Roadmap item: the commit helper stages what the child's ignore rules allow, Gate 1e (the self-improvement loop's test gate) tests the worktree, and nothing refuses files left behind, so a test pass can rest on a file the commit lacks.
>    The guide now says so; the fix (a refusal, the lib header's wording, the guide's Gate 1e section) is a unit of its own.
>
> 5. Roadmap item: an exact-set composition case for every egress profile; the new case guards android.txt only.
>
> 6. No new host step for the re-bless: this branch changes android.txt's hash again, and the next release's install re-blesses it together with the unit's own edit (watch Q-167, the watch that asks for that bless's hint lines).
>
> Checks, on the final tree: scripts/health-check.sh exit 0 (2,984 bats cases ok, none failing; shellcheck gate passed); scripts/hermeticity-lint passes.
> scripts/confine-tests.sh --probe exited 3 ("confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run."), so the suites ran unconfined.
> The lite fix-drift check over the last fix commit found nothing. This branch's own build-loop.sh --check prints ok and "0 red and 20 amber rows, none open".
>
> Failure pattern: the research doc records a skip (the fix commits change wording only) and offers the cycle a candidate entry instead of adding one, to avoid a same-line conflict in docs/failure-patterns.md with the loops running now.
>
> Cost: 1,979,598 agent tokens over the three passes (396k, 407k, 1,177k), against about 1.7M estimated before the first pass and the cycle's 2.2M for a 390-line unit. The final pass's three fact-check runs cost about 220k each.
>
> Co-Authored-By: Claude Fable 5.2 <noreply@anthropic.com>
> Claude-Session: https://claude.ai/code/session_01LnnDaGQJancjzTVUJXw76t
```

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] merge** | The gate merges this tip into main; the next release's install re-blesses the profile | About 3 minutes with the diff, or none if you take my read | A comment in the profile says something slightly off about a probe; no host changes; one `git revert` undoes the merge |
| **[2] drop** | The brief closes and the branch stays unmerged as reference | None | The profile's comments keep overstating what the 2026-11-07 test showed |
| **[3] changes needed** | The branch goes back to its loop with your note; its second dispatch of four | One line saying what to change | About 1M more tokens, then a new entry at its new tip |

- **Blocks:** step (a) of the roadmap item on the live-verify hook, which edits `guides/cc-isolated-usage.md` after this.
- **Interim:** the branch stays unmerged; the profile is unchanged.
- **If the answer differs:** nothing is redone.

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

