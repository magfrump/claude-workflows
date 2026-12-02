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
| [Q-391](#q-391--blocked-2026-11-26-dev-cycle-one-decision-entries-1) | you: judgment | Q-391: [2], amended. Owner, verbatim: "There's a common pattern of options like 1: merge, 2: drop, 3: speci... | 2026-12-01 |
| [Q-396](#q-396--merge-gate-2026-12-01-land-carries-safe-edits-db7daa520fe6) | you: judgment | Q-396: [1] | 2026-12-01 |
| [Q-397](#q-397--decision-031-two-clean-pairing) | you: judgment | Q-397: [1] | 2026-12-01 |
| [Q-350](#q-350--threat-model-walkthrough-2026-q4) | you: walkthrough | Walk through the risks you accepted in the build-loop design (about 20 minutes) and say for each: keep, tig... | 2026-11-20 |
| [Q-392](#q-392--image-lag) | you: terminal | Install the release that carries the four changes you approved tonight: build loops review with the code-re... | 2026-12-01 |
<!-- index:end -->

## Open

### Q-397 · decision-031-two-clean-pairing
**Needs:** you: judgment · **Opened:** 2026-12-01 · **Status:** ANSWERED
Q-397: [1]

Decision 031 says one fact-check run per review pass is safe only because a loop also needs two clean passes in a row, but no instruction requires two clean passes now. How should the record be reconciled?

**If you say no:** the decision record keeps describing a safeguard that nothing enforces, and the next person who relies on it (a loop, a reviewer, you) reads a guarantee that is not there.

- **Background:** decision 031 (`docs/decisions/031-review-loop-tier-and-factcheck-policy.md`, the review-loop tier and fact-check policy) chose its option C2: one fact-check run per pass ("k=1") paired with two consecutive clean passes ("2-clean"), because "2-clean is what makes k=1 safe" (its line 143). The review-fix loop workflow never adopted 2-clean, and the fix-discipline change you approved in Q-395 removed the last clean-pass count from the code-review skill. Today the only repeated check is the final pass, which runs the fact-check three times (log row 63); the critics, security included, run once per pass.
- **Also fired:** 031's fourth revisit trigger (the fix-drift check misses what the next pass finds) has fired in ten of ten runs, per the review-loop cap research (`docs/working/research-2026-12-01-review-loop-cap-research.md`, finding 5).
- **Why it's yours:** `docs/decisions/` holds your records; the cycle never edits them.
- **My read: [1].** The loops have run for weeks without 2-clean, and the three-run final pass is the replicated draw now. Restoring 2-clean adds a pass to every loop, the cost the cap research measured.

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] amend to what runs** | A log row (or amendment) records that k=1 is now paired with the three-run final fact-check, not 2-clean, and that trigger 4 fired | a minute to read the row before it lands | a defect one fact-check run misses on a middle pass is caught only if the final pass's three runs see it |
| **[2] restore 2-clean** | A build brief adds the two-clean exit condition back to `workflows/review-fix-loop.md` | a merge entry later | every loop pays at least one more full review pass |
| **[3] revisit 031 in full** | A research brief re-runs the decision with the measurements since | a later decision to read | days before anything changes |

- **Read:** `docs/decisions/031-review-loop-tier-and-factcheck-policy.md` lines 99-161; the fix-discipline research's "For the dev cycle", `docs/working/research-2026-12-01-review-fix-discipline.md`.
- **Blocks:** nothing.
- **Interim:** loops run as merged: k=1 on middle passes, three runs on the final pass, no 2-clean.
- **If the answer differs:** nothing is redone; [2] or [3] becomes a brief.

### Q-396 · merge-gate-2026-12-01-land-carries-safe-edits-db7daa520fe6
**Needs:** you: judgment · **Opened:** 2026-12-01 · **Status:** ANSWERED
Q-396: [1]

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

### Q-391 · blocked-2026-11-26-dev-cycle-one-decision-entries-1
**Needs:** you: judgment · **Opened:** 2026-12-01 · **Status:** ANSWERED
Q-391: [2], amended. Owner, verbatim: "There's a common pattern of options like 1: merge, 2: drop, 3: specify changes; when there's a particular small bundled choice, I'd like to see the specific alternative written like as a 4: merge with (alternate phrasing) more often. I think the overall structure of [2] I agree with, but I do want to nudge toward putting the decisions in front of me a bit more, while still allowing the low-effort approval path." Reading: the loop's pick stays a default (no separate pick entry, no reader across steps 3, 6 and 8), but when a loop made a small bundled choice, the merge entry spells out the alternative as its own option, e.g. [4] merge with <the alternative, written out>; [1] merge still accepts the pick in one answer. Note for the loop: step 7 reads a merge entry's [4] as unrecognized and --merge --approved takes option 1 only, so define what [4] does without adding a second owner stop.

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

Install the release that carries the four changes you approved tonight: build loops review with the code-review skill on every pass (Q-390), the Android egress profile's wording fixes (Q-388), the questions-script, feedback-script and write-guard fixes (Q-394), and the review-fix discipline (Q-395).

**If you say no:** sessions keep running the image built from main 26824ebe (the release you installed for Q-374). Loops keep being told to use the code-review skill on every pass only by a line in each brief, and the gate does not print a rubric's `Fact-check runs` line. Nothing else waits on it.

- **Why it's yours:** the release runs on your host machine, not in a sandbox session.
- **C (the image's commit):** 26824ebefe9a97d955463af51f3679e9bf19b188 · **M (main):** 9a2689375b21f10b3d700fa753bafe1c5d378e2b
- **Merged without your review:**
  - 6453f6e3 "Merge branch 'docs/review-loop-cap-research' (build-loop self-merge)": one research doc under `docs/` (why every review-fix loop ended at its cap) and its brief's status line. The image carries none of `docs/`.
  - 1205b9fa "Merge branch 'docs/main-checkout-leftover-recovery' (build-loop self-merge)": one research doc under `docs/` (how the cycle can recover when the main checkout holds stray tracked edits) and its brief's status line.
- **What changes for you:**
  - 023cc81e "Merge branch 'feat/code-review-every-pass' (build-loop approved merge)": every build loop's prompt says each review pass is a run of the code-review skill (`--loop-pass` on every pass but the last, which makes three fact-check runs); the rubric format gains a `Fact-check runs: 1, 1, 3` line, which the gate prints, advisory, in merge entries; pr-prep step 3a says the same of the first pass. This changes the gate's own code (`scripts/build-loop.sh`, `scripts/lib/`), so it is what makes the image count as behind.
  - b0570f92 "Merge branch 'fix/egress-android-review-fix-loop' (build-loop approved merge)": comment lines only in `devcontainer-config/egress/android.txt` (no allowed host changes) and wording in two guides. Because the profile's file changes, the install re-blesses it: see the first ask below.
  - 77aafe9a "Merge branch 'fix/questions-feedback-guard-review-fix-loop' (build-loop approved merge)": `questions.sh migrate` no longer splits an entry at a heading inside a code fence, and `check` warns where it refused; the write guard gives the right reason for `..` paths; the feedback script's `rename` hint works outside the checkout's top directory. This changes `scripts/questions.sh`, gate code.
  - 9a268937 "Merge branch 'feat/review-fix-discipline' (build-loop approved merge)": review loops fix only what a finding names; a finding about a loop's own records no longer blocks; one exit rule, with the pass count carried across dispatches. Skill and workflow text only (`skills/code-review/`, `workflows/`).
- **Routine merges:** 14 (cycle lands, records only).
- **Full list:** `git -c log.showSignature=false log --first-parent --format='%h %s' 26824ebefe9a97d955463af51f3679e9bf19b188..9a2689375b21f10b3d700fa753bafe1c5d378e2b`
- **Paths changed outside `docs/`:** `devcontainer-config/egress/android.txt`, `guides/bare-host-hook-wiring.md`, `guides/cc-isolated-usage.md`, `guides/harness-feedback.md`, `guides/validation-gates.md`, `hooks/guard-trusted-writes.py`, `scripts/build-loop.sh`, `scripts/harness-feedback.py`, `scripts/lib/landings.sh`, `scripts/lib/rubric-check.sh`, `scripts/lite-review.py`, `scripts/questions.sh`, `skills/code-review/SKILL.md`, `skills/code-review/references/rubric.md`, `workflows/pr-prep.md`, `workflows/review-fix-loop.md`, and 14 test files (and 44 under `docs/`, which the image does not carry).
- **Not in this paste:** the land fix (Q-396, open), which changes `scripts/build-loop.sh` and `scripts/d6.sh`. If you approve it soon, you can wait and install once.

**Also at this release:** these are the watches' own asks, not checked as the paste is.
- Ask: right after the install and before any probe, send back three lines: the bless output's `Verified live:` and `Next:` lines and the `Blessed config` line of `cc-isolated --list`. To catch the first two, add ` 2>&1 | tee "$TMPDIR/install.log"` after the paste's closing quote, then run `grep -E 'Verified live:|^Next:' "$TMPDIR/install.log"` and `cc-isolated --list 2>&1 | grep -i 'blessed config'`. This release changes a file under `devcontainer-config/`, so the install re-blesses and the ask applies. (for watch Q-167, which waits for proof that a bless reads as a review, not a test)
- Ask: on the host, outside any container, run `b=$(mktemp); probe() { r=$(curl -sS -m 10 -o "$b" -w '%{http_code}' "$@" 2>&1); t=$(grep -o -i -m1 '<title>[^<]*' "$b" | head -c 50); echo "$r $t"; }; for tgt in plugins-artifacts.gradle.org plugins.gradle.org registry.npmjs.org repo.maven.apache.org www.cloudflare.com; do printf '%-30s fronted=[%s] direct=[%s]\n' "$tgt" "$(probe -H "Host: $tgt" https://plugins-artifacts.gradle.org/)" "$(probe "https://$tgt/")"; done; rm -f "$b"` and send back its five lines. (for watch Q-393, which waits to learn whether the Gradle plugin host's front end serves other sites by Host header, something the sandbox cannot test)

Run on the host, from a checkout at main's tip, then start a new sandbox session:

```
sh -c 'n=0; if cd "/home/magfrump/claude-workflows"; then n=1; fi; if h="$(git rev-parse HEAD)" && test "$h" = "$(git rev-parse refs/heads/main)"; then n=$((n+1)); else echo "release refused: this checkout is not at the tip of main"; fi; for p in scripts/build-loop.sh scripts/d6.sh scripts/dev-cycle.sh scripts/questions.sh scripts/lib/ skills/dev-cycle/ devcontainer-config/install.sh; do if g="$(git rev-parse "HEAD:$p")" && test "$g" = "$(git rev-parse "9a2689375b21f10b3d700fa753bafe1c5d378e2b:$p")"; then n=$((n+1)); else echo "release refused: $p changed after M: run the dev cycle for a new paste"; fi; done; case "$n" in 9) ./devcontainer-config/install.sh;; *) echo "release refused: $n of 9 checks passed"; false;; esac'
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

