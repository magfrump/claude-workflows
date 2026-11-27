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
| [Q-350](#q-350--threat-model-walkthrough-2026-q4) | you: walkthrough | Walk through the risks you accepted in the build-loop design (about 20 minutes) and say for each: keep, tig... | 2026-11-20 |
| [Q-374](#q-374--image-lag) | you: terminal | Install the release that carries the five changes you approved: the board's HTML page (`board.sh html`, Q-3... | 2026-11-24 |
<!-- index:end -->

## Open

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

### Q-374 · image-lag
**Needs:** you: terminal · **Opened:** 2026-11-24 · **Status:** OPEN

Install the release that carries the five changes you approved: the board's HTML page (`board.sh html`, Q-372), its answers file (`board.sh answer-file`, Q-375), the fix that makes `answer` print the text to paste when it stops early (Q-378), the dev-cycle skill fixes (Q-383), and the fixes from the board's full review-fix loop (Q-386).

**If you say no:** sessions keep running the image built from main c7ad320b (the release you installed for Q-367). The board in the image stays text-only, with no `html` or `answer-file` command, and the dev cycle keeps running the skill as it was. Nothing else waits on it.

- **Why it's yours:** the release runs on your host machine, not in a sandbox session.
- **C (the image's commit):** c7ad320b6c4b5af2cf2ebafcad4199e4a1ce1399 · **M (main):** c15072c9bbd9d037081e36dcf79c716c55512dc4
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
  - c15072c9 "Merge branch 'fix/report-fixtures-review-fix-loop' (build-loop self-merge)": the fifth of the re-review loops you asked for in Q-384, on the skill test helpers. It changes 21 files under `test/skills/` and nothing the image carries: the helper that grades a report saying "there was nothing to check" no longer passes refusals and tool errors, two patterns that accepted lines saying the opposite are fixed, and two suites are added. Reviewed in three code-review skill passes (1, 1 and 3 fact-check runs); it ended at the cap, its last fixes read by no pass. No report was regenerated.
- **What changes for you:**
  - 8d89a32b "Merge branch 'feat/board-html' (build-loop approved merge)": `board.sh html [OUT]` writes a static, read-only HTML page of the cross-project board (Waiting on you, Playable, Active, Parked), with no JavaScript and no external resources.
  - 33abb585 "Merge branch 'feat/board-answer-file' (build-loop approved merge)": `board.sh answer-file FILE [--dry-run]` answers questions across all projects from one saved board listing, through the existing `answer` checks.
  - dcb63ad5 "Merge branch 'fix/board-answer-paste-on-early-stop' (build-loop approved merge)": `board.sh answer` and `answer-file` now print `NOT WRITTEN to PROJECT: REASON` and the line to paste on every stop before your answer is written, also when one of their own commands fails. Two cases now exit 2, "refused before reading any repo": no temp directory, and a registry file that cannot be read.
  - 8a9f9a84 "Merge branch 'feat/dev-cycle-owner-facing-fixes' (build-loop approved merge)": the dev-cycle skill gains a "How it was reviewed" line in every merge entry, one list of what waits for a release (a line "At the next release:" in each open watch, shown above this entry's paste), small Ideas attached to the brief they ride with, and one sentence on writing a terminal entry by hand when a merge is refused for files in the main checkout. This is the gate's own instructions, so it is the one change here that alters how the cycle itself behaves after the install.
  - The three board changes put files under `scripts/lib/`, which the gate counts as its own code by path, so the image counted as behind even before the skill changed.
  - e28999d5 "Merge branch 'fix/board-review-fix-loop' (build-loop approved merge)": the board's review-fix loop, which you approved in Q-386. It fixes the three defects the review measurement found in `answer-file` and five more the reviews found, so the board this paste installs has them fixed. One behaviour changes on purpose: in an answers file, a line the board cannot read that does not start with `Q-` ends the project above it, and the answers below it are not written until the next header; the run says so on that line. The guide says the rest: `git diff a570195a e28999d5 -- guides/cross-project-board.md`.
  - Not in this paste: the change you approved in Q-385 (build loops run the code-review skill on every pass). The gate refused its merge after the board's landed, because both branches add rows at the end of the same log file (`docs/reviews/override-log.md`). It has gone back to its loop to merge main in, and its new tip will need your answer once more, in a new entry that says what changed. You can install now and again after that, or wait for it; nothing breaks either way.
  - 19650997 "Merge branch 'measure/q377-skill-pass-vs-one-reviewer' (self-merge, research and run records)": merged by hand by a session, with one fact-check run of its write-up and no review of yours. It adds 83 run-record files under `runs/review-arms/q377-2026-11-25/` and three docs; the image carries neither directory.
  - Eight commits made by hand in your sessions on 2026-11-25 and 2026-11-26 record your answers to Q-376 (the 28 roadmap Ideas), Q-377 (measure the review), Q-379 (the live-verify hook) and Q-384 (restore the review policy), and file the roadmap work each calls for. All are under `docs/`; nothing in the image changes.
- **Routine merges:** 55 (cycle lands, records only).
- **Full list:** `git -c log.showSignature=false log --first-parent --format='%h %s' c7ad320b6c4b5af2cf2ebafcad4199e4a1ce1399..c15072c9bbd9d037081e36dcf79c716c55512dc4`
- **Paths changed outside `docs/`:** `guides/README.md`, `guides/bare-host-hook-wiring.md`, `guides/cc-isolated-usage.md`, `guides/claude-config-security-checkup.md`, `guides/cross-project-board.md`, `guides/devcontainer-setup.md`, `guides/harness-feedback.md`, `guides/parallel-sessions.md`, `guides/skill-trigger-guide.md`, `guides/test-hermeticity.md`, `guides/validation-gates.md`, `scripts/board.sh`, `scripts/lib/board-answer-file.sh`, `scripts/lib/board-answer.sh`, `scripts/lib/board-collect.sh`, `scripts/lib/board-html.py`, `scripts/live-verify-trailer-scan.sh`, `skills/dev-cycle/SKILL.md`, `test/guides-paste-check.bats`, `test/guides-paste-check.py`, `test/hooks/guard-trusted-writes.bats`, `test/hooks/hermetic-git.bash`, `test/hooks/hermetic-git.bats`, `test/hooks/live-verify-gate.bats`, `test/hooks/log-usage.bats`, `test/scripts/board.bats`, `test/scripts/build-loop-orchestrator.bats`, `test/scripts/live-verify-trailer-scan.bats`, `test/skills/test-strategy/output/tc-ts1-installment-split.py.stamp`, `test/skills/test-strategy/output/tc-ts2-webhook-client.go.stamp`, `test/skills/test-strategy/output/tc-ts3-nightly-export-schedule.py.stamp`, `test/skills/test-strategy/output/tc-ts4-token-cache.ts.stamp`, `test/skills/test-strategy/output/tc-ts5-order-sync.py.stamp` (and 83 run-record files under `runs/review-arms/q377-2026-11-25/`, 21 test files under `test/skills/` changed by c15072c9, and 60 under `docs/`; the image carries none of `runs/`, `test/` or `docs/`).

Run on the host, from a checkout at main's tip, then start a new sandbox session:

```
sh -c 'n=0; if cd "/home/magfrump/claude-workflows"; then n=1; fi; if h="$(git rev-parse HEAD)" && test "$h" = "$(git rev-parse refs/heads/main)"; then n=$((n+1)); else echo "release refused: this checkout is not at the tip of main"; fi; for p in scripts/build-loop.sh scripts/d6.sh scripts/dev-cycle.sh scripts/questions.sh scripts/lib/ skills/dev-cycle/ devcontainer-config/install.sh; do if g="$(git rev-parse "HEAD:$p")" && test "$g" = "$(git rev-parse "c15072c9bbd9d037081e36dcf79c716c55512dc4:$p")"; then n=$((n+1)); else echo "release refused: $p changed after M: run the dev cycle for a new paste"; fi; done; case "$n" in 9) ./devcontainer-config/install.sh;; *) echo "release refused: $n of 9 checks passed"; false;; esac'
```

- **Blocks:** nothing.
- **Interim:** the image's gate (main c7ad320b) runs; it holds every gate script main has; what it lacks is the board's library files, as the review-fix loop left them, and the dev-cycle skill's new text.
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

