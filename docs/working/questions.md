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
| [Q-350](#q-350--threat-model-walkthrough-2026-q4) | you: walkthrough | Walk through the risks you accepted in the build-loop design (about 20 minutes) and say for each: keep, tig... | 2026-11-20 |
| [Q-374](#q-374--image-lag) | you: terminal | Install the release that carries the four changes you approved: the board's HTML page (`board.sh html`, Q-3... | 2026-11-24 |
<!-- index:end -->

## Open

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
- **C (the image's commit):** c7ad320b6c4b5af2cf2ebafcad4199e4a1ce1399 · **M (main):** 627b0c02b1afa72f06f4bb0e69b7c3e3e04978c4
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
  - 8a9f9a84 "Merge branch 'feat/dev-cycle-owner-facing-fixes' (build-loop approved merge)": the dev-cycle skill gains a "How it was reviewed" line in every merge entry, one list of what waits for a release (a line "At the next release:" in each open watch, shown above this entry's paste), small Ideas attached to the brief they ride with, and one sentence on writing a terminal entry by hand when a merge is refused for files in the main checkout. This is the gate's own instructions, so it is the one change here that alters how the cycle itself behaves after the install.
  - The three board changes put files under `scripts/lib/`, which the gate counts as its own code by path, so the image counted as behind even before the skill changed.
  - Known before you install: `board.sh answer-file` ships with three defects the review measurement found (`runs/review-arms/q377-2026-11-25/results.md`, section 3). A mistyped entry line with no blank and no colon in its last column is skipped with nothing printed; after a bad `==` header line, the answers below it go to the project above; and a line break in a registered repo's `core.worktree` setting can forge an entry line (someone would have to write that setting on purpose). The first two need a slip in the listing file you edit: an answer typed with no space before it, or a damaged header line. The fixes are in the board's review-fix loop, briefed today (`docs/working/briefs/2026-11-26-board-review-fix-loop.md`), and reach you as a merge entry, then a later release.
  - 19650997 "Merge branch 'measure/q377-skill-pass-vs-one-reviewer' (self-merge, research and run records)": merged by hand by a session, with one fact-check run of its write-up and no review of yours. It adds 83 run-record files under `runs/review-arms/q377-2026-11-25/` and three docs; the image carries neither directory.
  - Eight commits made by hand in your sessions on 2026-11-25 and 2026-11-26 record your answers to Q-376 (the 28 roadmap Ideas), Q-377 (measure the review), Q-379 (the live-verify hook) and Q-384 (restore the review policy), and file the roadmap work each calls for. All are under `docs/`; nothing in the image changes.
- **Routine merges:** 43 (cycle lands, records only).
- **Full list:** `git -c log.showSignature=false log --first-parent --format='%h %s' c7ad320b6c4b5af2cf2ebafcad4199e4a1ce1399..627b0c02b1afa72f06f4bb0e69b7c3e3e04978c4`
- **Paths changed outside `docs/`:** `guides/README.md`, `guides/bare-host-hook-wiring.md`, `guides/cc-isolated-usage.md`, `guides/claude-config-security-checkup.md`, `guides/cross-project-board.md`, `guides/devcontainer-setup.md`, `guides/harness-feedback.md`, `guides/parallel-sessions.md`, `guides/skill-trigger-guide.md`, `guides/test-hermeticity.md`, `guides/validation-gates.md`, `scripts/board.sh`, `scripts/lib/board-answer-file.sh`, `scripts/lib/board-answer.sh`, `scripts/lib/board-collect.sh`, `scripts/lib/board-html.py`, `skills/dev-cycle/SKILL.md`, `test/guides-paste-check.bats`, `test/guides-paste-check.py`, `test/hooks/guard-trusted-writes.bats`, `test/hooks/hermetic-git.bash`, `test/hooks/hermetic-git.bats`, `test/hooks/live-verify-gate.bats`, `test/hooks/log-usage.bats`, `test/scripts/board.bats`, `test/scripts/build-loop-orchestrator.bats`, `test/skills/test-strategy/output/tc-ts1-installment-split.py.stamp`, `test/skills/test-strategy/output/tc-ts2-webhook-client.go.stamp`, `test/skills/test-strategy/output/tc-ts3-nightly-export-schedule.py.stamp`, `test/skills/test-strategy/output/tc-ts4-token-cache.ts.stamp`, `test/skills/test-strategy/output/tc-ts5-order-sync.py.stamp` (and 83 run-record files under `runs/review-arms/q377-2026-11-25/` and 51 under `docs/`; the image carries neither directory).

Run on the host, from a checkout at main's tip, then start a new sandbox session:

```
sh -c 'n=0; if cd "/home/magfrump/claude-workflows"; then n=1; fi; if h="$(git rev-parse HEAD)" && test "$h" = "$(git rev-parse refs/heads/main)"; then n=$((n+1)); else echo "release refused: this checkout is not at the tip of main"; fi; for p in scripts/build-loop.sh scripts/d6.sh scripts/dev-cycle.sh scripts/questions.sh scripts/lib/ skills/dev-cycle/ devcontainer-config/install.sh; do if g="$(git rev-parse "HEAD:$p")" && test "$g" = "$(git rev-parse "627b0c02b1afa72f06f4bb0e69b7c3e3e04978c4:$p")"; then n=$((n+1)); else echo "release refused: $p changed after M: run the dev cycle for a new paste"; fi; done; case "$n" in 9) ./devcontainer-config/install.sh;; *) echo "release refused: $n of 9 checks passed"; false;; esac'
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

