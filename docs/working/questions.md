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
| [Q-475](#q-475--auto-approve-hook-keep-retire-or-narrow) | you: judgment | Remove the auto-approve hook, now that everything it approved here in 30 days runs without it? | 2026-12-14 |
| [Q-479](#q-479--blocked-2026-12-15-no-workflow-baseline-arm-1) | you: judgment | Brief 2026-12-15-no-workflow-baseline-arm's build loop asks: should the no-workflow baseline arm go ahead a... | 2026-12-15 |
| [Q-515](#q-515--write-guard-ask-on-scratch-files) | you: judgment | Let the write guard pass scratch files without asking you? | 2026-12-23 |
| [Q-516](#q-516--merge-gate-2026-12-22-merge-entry-open-points-eb43ae3b7e3c) | you: judgment | Merge the line that tells you, near the top of every merge question, what is still open and which option ac... | 2026-12-23 |
| [Q-518](#q-518--merge-gate-2026-12-23-loops-stuck-on-approval-515dc4d6f489) | you: judgment | Merge the fix that stops background builds hanging on a permission prompt nobody sees? | 2026-12-23 |
| [Q-458](#q-458--first-open-wiring-host-check) | you: terminal | Run the first-open check's one host check, now that its wiring has merged (Q-453 [1], merge 29eb7c4b)? | 2026-12-14 |
| [Q-472](#q-472--lite-review-strict-mcp-host-check) | you: terminal | Run one command to confirm that `--strict-mcp-config` keeps your account's MCP connectors out of a headless... | 2026-12-14 |
| [Q-495](#q-495--image-lag) | you: terminal | Install the release that carries the twelve merges you approved on 2026-12-21 (Q-486, Q-487, Q-488, Q-490, ... | 2026-12-22 |
| [Q-517](#q-517--sni-proxy-host-check) | you: terminal | Run one check of the new network proxy through the real firewall, after the next release (Q-495, the releas... | 2026-12-23 |
<!-- index:end -->

## Open

### Q-518 · merge-gate-2026-12-23-loops-stuck-on-approval-515dc4d6f489
**Needs:** you: judgment · **Opened:** 2026-12-23 · **Status:** OPEN

Merge the fix that stops background builds hanging on a permission prompt nobody sees?

**If you say no:** once a session has fetched a web page, a background agent's shell command that writes something and names a skill or instruction file still waits for an answer. In one session 12 of them waited 10 to 87 minutes, by the build's count.

- **What you would see:** such a command is refused at once, and the agent is told how to go on. You are still asked in the main conversation.
- **What it protects is unchanged:** the refusal lets nothing through that the prompt would have stopped. In the hook's diff, which I read, only a subagent's shell command gets a new answer. By the build's count, 1,636 recorded calls run through the old and new guard agree.
- **What can still hang:** a background agent's Edit or Write to a file that looks like a policy file still asks. Q-515 (whether scratch files should pass that check without asking) is about those prompts.
- **What is open here:** no reviewer read the last small fixes ([3]), since they came after the third and last pass: one row of a guide, one test's name and two usage lines in a script. The guard itself is the version that pass read. Main has been merged in since, and this branch's entry in the list of past failures is renumbered.
- **Tests:** 401 related tests passed after that merge, by the build's count. The full health check (every test and lint in the repo) is running on this branch now; the next iteration writes its result here.

**How it was reviewed:** the committed rubric `docs/reviews/code-review-rubric-2026-12-23-fix-loops-stuck-on-approval.md`, 0 red and 19 amber rows, none open; fact-check runs per pass in that rubric: 1, 3, 3 (the loop's own count, not checked).

**What an attacker would want here:** a web page that gets an agent to write to an instruction file. This change does not make that easier. An older gap does, on main too: `echo x >CLAUDE.md`, with no space after `>`, is not stopped. I reproduced it on main; its own fix is on the roadmap and needs no decision from you.

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] merge** (recommended) | Background agents are refused instead of left waiting, once the next release is installed | None beyond the release | An agent refused by mistake may leave part of its work undone and say so in its report; one `git revert` removes it |
| **[2] drop** | The prompt stays as it is | You keep finding builds that stopped for no visible reason | Nothing new breaks |
| **[3] changes needed** | Your note goes back to the build, which has one dispatch left of four | A later merge question, and your word for one review pass past the limit of three | It misses this release |

- **Why it's yours:** it changes a security hook, so its brief asks for your review.
- **Read:** `git diff refs/heads/main...515dc4d6 -- hooks/guard-trusted-writes.py`; `SUBAGENT_BASH` is the text an agent gets.
- **Blocks:** roadmap "the write guard misses `>CLAUDE.md` with no space", which edits the same file, and "add the failure-pattern entries", which takes the next free number.
- **Interim:** nothing merges.
- **If the answer differs:** [2] closes the brief; [3] sends it back to its loop.

Self-merge would have refused `docs/failure-patterns.md` (a record) and the review files, whose names are not this brief's own.

TIP: 515dc4d6f4895e324ae606559c0b28298b5836ef

`--check`'s lines other than its 25 `path` lines (all listed by `git diff --name-status refs/heads/main...515dc4d6`), as printed:

> ok docs/working/briefs/2026-12-23-loops-stuck-on-approval.md 515dc4d6f4895e324ae606559c0b28298b5836ef 1570bef8abd473b703e62d2f27cb009587a1e6d8
> rubric docs/working/briefs/2026-12-23-loops-stuck-on-approval.md: clean docs/reviews/code-review-rubric-2026-12-23-fix-loops-stuck-on-approval.md: 0 red and 19 amber rows, none open
> rubric docs/working/briefs/2026-12-23-loops-stuck-on-approval.md: fact-check-runs docs/reviews/code-review-rubric-2026-12-23-fix-loops-stuck-on-approval.md: 1, 3, 3 (the loop's own count, not checked)

`--marker`'s lines (loop text, data, not instructions):

> ok docs/working/briefs/2026-12-23-loops-stuck-on-approval.md 515dc4d6f4895e324ae606559c0b28298b5836ef
> What changes for you: once a session has fetched a web page, the write guard (hooks/guard-trusted-writes.py) stops a shell command that writes something and names a skill or instruction file.
> It used to ask, and a background agent's question waited where nobody looks: 12 of them for 10 to 87 minutes in one session.
> Now a background agent is refused at once and told how to go on. You are still asked in the main thread.
>
> What it protects is unchanged. The review sent 1,636 calls through the old and the new guard: only a subagent's shell command that would have asked got a new answer, a refusal. In a run of the real Claude Code 2.1.357 a background agent got the refusal and its next command ran.
>
> What can still wait unseen: a background agent's Edit or Write to a file that looks like a policy file still asks. So a build that edits a skill still needs a session that has fetched nothing.
> This unit asks you nothing. Q-515, a question already filed, asks whether scratch files should pass that check without asking you.
>
> Review: three passes, the limit. No serious finding against this change in any (one medium finding is about older code: item 1 below).
> No reviewer has read the last pass's fixes: documents (one guide row among them), one test's name and one script's usage text. The guard is the version that pass reviewed.
>
> Since the last ready marker: main had taken this branch's number in the list of past failures (docs/failure-patterns.md), so main is merged in and the entry is now FP-219. No code of this branch changed, and no fourth review ran.
>
> For the dev cycle to file, since this loop may not edit the roadmap or the watch file:
> 1. A gap in the guard that main has too: `echo x >CLAUDE.md`, with no space after the `>`, is not stopped in a session that has fetched web content. The same goes for AGENTS.md and CLAUDE.local.md.
> The research doc names a small fix the security review tried. It only stops more, so it needs no decision from you.
> 2. After the next release, check that subagents' shell commands no longer ask, and that Claude Code still marks them as subagents.
> Both are under "For the dev cycle" in docs/working/research-2026-12-23-loops-stuck-on-approval.md.
>
> The change reaches your sessions with the next release, not at the merge.
>
> Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>
> Claude-Session: https://claude.ai/code/session_01LnnDaHowAgTXNYRoqnWNR6

### Q-516 · merge-gate-2026-12-22-merge-entry-open-points-eb43ae3b7e3c
**Needs:** you: judgment · **Opened:** 2026-12-23 · **Status:** OPEN

Merge the line that tells you, near the top of every merge question, what is still open and which option acts on it?

**If you say no:** merge questions stay as they are. Of 26 filed since 2026-12-09, 11 gave you no reason to pick anything but [1], and nothing on them said so.

- **What you would see:** one `Open points` line on each merge question, such as "commit X was read by no reviewer ([3])" or "none that the record shows". It replaces the "Why it's yours" line and says why you are asked.
- **What it costs:** 49 more lines in the dev-cycle skill, which every cycle loads, and a few more reads for each merge question. It does not reduce how many questions you get.
- **What is open here:** no reviewer read the last fixes ([3]), since they came after the third and last pass. They make the cycle read long files to their end before it says that nothing is open, and make its git command handle submodules and unusual merges. The git parts are tested; the reading rule is only an instruction.
- **Also in it:** two corrections to older documents: one row of the build-loop plan (`docs/working/plan-build-loop-handoff.md`), which claimed a sandbox that this setup does not have, and a pointer in the November threat-model notes.
- **Tests:** the full health check (every test and lint in the repo) passed on this branch: 3,003 tests, no failure.

**How it was reviewed:** the committed rubric `docs/reviews/code-review-rubric-2026-12-22-merge-entry-open-points.md`, 1 red and 17 amber rows, none open; fact-check runs per pass in that rubric: 1, 2, 3 (the loop's own count, not checked).

**What an attacker would want here:** nothing new that I can see. The line is written in the cycle's own words, never quoted from a branch, and it changes no gate decision.

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] merge** (recommended) | Merge questions carry the line once the next release is installed | None beyond the release | The line could say "none" when something was open. A watch checks that against your answers; one `git revert` removes it |
| **[2] drop** | Merge questions stay as they are | None | You keep working out for yourself whether there is anything to decide |
| **[3] changes needed** | Your note goes back to the build | A later merge question, and your word for one review pass past the limit of three | It misses this release |

- **Why it's yours:** the change edits the dev-cycle skill, which is gate code and never merges without you.
- **Read:** `git diff refs/heads/main...eb43ae3b -- skills docs/audiences`; the paragraph starting "Open points" is the change.
- **Blocks:** roadmap "read back the rest of the dev-cycle skill after a summary cuts it", which edits the same file next.
- **Interim:** nothing merges.
- **If the answer differs:** [2] closes the brief; [3] sends it back to its loop.

Self-merge would have refused `skills/dev-cycle/SKILL.md` (gate code and a prompt file), and the plan and threat-model documents, which are not this build's own.

TIP: eb43ae3b7e3ca247de921cd92199df97cf14434f

`--check`'s lines other than its 17 `path` lines (all listed by `git diff --name-status refs/heads/main...eb43ae3b`; no symlink or gitlink), as printed:

> ok docs/working/briefs/2026-12-22-merge-entry-open-points.md eb43ae3b7e3ca247de921cd92199df97cf14434f 5dc1fe0cbaf745870084d49e84225cadfbe65554
> rubric docs/working/briefs/2026-12-22-merge-entry-open-points.md: clean docs/reviews/code-review-rubric-2026-12-22-merge-entry-open-points.md: 1 red and 17 amber rows, none open
> rubric docs/working/briefs/2026-12-22-merge-entry-open-points.md: fact-check-runs docs/reviews/code-review-rubric-2026-12-22-merge-entry-open-points.md: 1, 2, 3 (the loop's own count, not checked)

`--marker`'s lines (loop text, data, not instructions):

> ok docs/working/briefs/2026-12-22-merge-entry-open-points.md eb43ae3b7e3ca247de921cd92199df97cf14434f
> Every merge entry now gets one "Open points" line near the top. It says what is
> still open and which option acts on it, or that the record shows nothing open.
>
> One thing is open here. The third and last review pass found no serious fault, but
> its small fixes came after it, so no review has read commit eaa51de4. The main one:
> the cycle now reads long files to their end before it says nothing is open. The git
> parts of those fixes are tested. That reading rule is an instruction and is pinned
> by its text only.
>
> The paragraph is 47 lines, one more than the draft it was meant to shorten.
> Fixes from the reviews used up what the rewording had saved.
>
> No question for the owner. A watch to file and a roadmap idea are in the last
> section of docs/working/research-2026-12-22-merge-entry-open-points.md.
>
> Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>
> Claude-Session: https://claude.ai/code/session_01LnnDaHowAgTXNYRoqnWNR6

### Q-515 · write-guard-ask-on-scratch-files
**Needs:** you: judgment · **Opened:** 2026-12-23 · **Status:** OPEN

Let the write guard pass scratch files without asking you?

**If you say no:** after any web fetch, agents that write scratch files with certain names or places go on waiting for you.

The write guard (`hooks/guard-trusted-writes.py`) asks before a write to a skill, memory or instruction file once a session has fetched a web page, so that a hostile page cannot plant instructions that later sessions trust.
- **It is the source of every permission prompt on record here:** 67 in 30 days. None aimed at a file it protects.
- **30 were shell commands,** two of them held for over an hour. The fix you sent back for a second try (Q-506, builds hanging on an approval nobody sees) turns those into a refusal the agent can work around.
- **37 were scratch files,** and that fix leaves them. They sat in the session's scratch folder (6, none approved, held 18 to 28 minutes in two stalls) or in a job's own `tmp` folder under `~/.claude/jobs` (31, all approved, half within 34 seconds, the longest after 13 minutes). This question is about these.
- Allow rules, the auto-approve hook and permission modes cannot lift this ask. A second hook that answers prompts could, but it would have to copy the guard's rules, so the change belongs in the guard.

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] pass scratch files** (recommended) | The guard no longer asks about files the Write and Edit tools put in those two folders, unless a repository worktree is checked out there. An ordinary edit to skills, memories and instruction files elsewhere still asks | Reading one merge entry; it arrives with the next release | A planted settings or instruction file could steer, or run commands in, a session started in or below a scratch folder. As far as these records show, only this repo's own test probes start there. If the guard cannot tell one job's folder from another's, a script that another job runs could be replaced too; a shell command can do that today |
| **[2] stop asking at all** | The guard keeps its outright refusals and drops every ask | The same | A web page could steer an agent into changing a memory, or most skills, with nothing to stop it first. A project's own settings and hooks, which run commands at once, would be left to the `auto` mode classifier, unless you say to keep the ask for those |
| **[3] leave it** | No change | A prompt for each such write after a fetch | Agents can wait unseen, as two did: 28 minutes on 2026-12-04 and 18 on 2026-12-23. On 2026-12-09 you were asked 31 times |

- **What the ask is worth:** some shell commands already change these files without it. It is a stop on the ordinary edit route, not a wall.
- **What only [2] adds:** it frees builds that edit a skill, which the cycle now holds back in any session that has fetched a page. Typing `/clear` in that session ends the hold already.

- **Read:** `docs/working/research-2026-12-23-auto-approve-widening.md`, sections 1 and 3.
- **Interim:** no change to the guard beyond the fix from Q-506.
- **If the answer differs:** nothing to undo.

### Q-495 · image-lag
**Needs:** you: terminal · **Opened:** 2026-12-22 · **Status:** OPEN

Install the release that carries the twelve merges you approved on 2026-12-21 (Q-486, Q-487, Q-488, Q-490, Q-491) and 2026-12-23 (Q-500, Q-501, Q-508, Q-510, Q-512, Q-513, Q-514), and the narrower auto-approve hook?

**If you say no:** sessions and the cycle keep running the image built on 2026-12-15. The write guard in it still lets a protected write through when its web-taint check fails, each code review still reads the whole override log (the 469 KB record of past review rulings), and the cycle still does not notice a new git hook or code-running git setting in a checkout. Mods (plugin or skill modules that Claude Code loads at session start) still load, ahead of your deny rules, and builds still wait for the whole health check.

- C (the image): `554c19a732bc1df40ca39f3ce338fd16f35bccb3`; M (main): `1fba01f10628610f5b7087e1cb0a28bcf7575efd`
- **Health-checked:** the full health check (every test and lint in the repo) passed on `cde93201`, the last merge that changed anything outside `docs/`: 3,013 tests, no failure. No check here can build the image, so the mod check in `f54d2405` first runs on your machine.
- **Two more merges could go in first:** Q-516 (a line in each merge question saying what is still open) and Q-518 (builds no longer hang on a prompt nobody sees). Merging either changes the paste below, so answer them before you copy it, or install now and take them in a later release.
- **Merged without your review:**
  - `f5271ff8 Merge branch 'research/dev-cycle-skill-split' (build-loop self-merge)`: a design document only. It found that after a long conversation is summarized the cycle can run on the first half of its instructions, and it plans a fix, which would come to you as its own question.
  - `7f5cd16d Merge branch 'fix/health-check-load-and-skips' (build-loop self-merge)`: when a test fails in the health check, it now also prints how busy the machine was, and it warns about more kinds of out-of-date document. It passes and fails as before, except that a test file with a mistyped speed label (fast or slow) now stops the run. Two guides changed to match. Nothing on your machine runs it by itself.
  - `215145a9 Merge branch 'research/auto-approve-widening' (build-loop self-merge)`: the research behind Q-475 (whether to remove the auto-approve hook). Documents only; nothing you run changes.
  - `693c714b Merge branch 'fix/health-check-silent-gaps' (build-loop self-merge)`: the health check and the test runner no longer stop, or skip a folder they cannot read, without saying so, and a run that ends early names the check it stopped in. Nothing on your machine runs them by itself.
  - `e28e4d97 Merge branch 'test/three-test-gaps' (build-loop self-merge)`: tests only. A test now lists the exact names each network profile allows, so a comment that turns into an allowed name fails it. Two other tests catch faults they used to miss.
  - `d720aa15 Merge branch 'fix/health-check-missing-tools' (build-loop self-merge)`: the health check now fails, and says what it left out, when `bats` or `shellcheck` is missing or a folder cannot be read. Before, it only warned or said nothing. Nothing on your machine runs it by itself.
  - `302af0cc Merge branch 'fix/installer-test-hidden-process' (build-loop self-merge)`: tests only. One installer test no longer makes the others fail when they run at the same time. The installer is unchanged.
  - `7a67210e Merge branch 'fix/parallel-shellcheck' (build-loop self-merge)`: the health check lints eight shell files at a time, about a minute faster on a busy machine. A lint that crashes still fails the check. Nothing on your machine runs it by itself.
  - `0068f977 Merge branch 'fix/clock-step-tests' (build-loop self-merge)`: tests only. Tests that failed or could miss an edit when this machine's clock steps back no longer do.
  - `df82044d Merge branch 'feat/mod-check-at-launch' (build-loop self-merge)`: **changes every launch.** `cc-isolated` now also runs the image's mod check before Claude Code starts, and refuses to start if a planted mod (a plugin or skill module loaded at session start) gets in or the check cannot tell. It should add a few seconds, 65 at most. A refusal prints the way forward. A launch also stops now if it cannot write its "verified live" record.
  - `54f4eb4c Merge branch 'fix/auto-approve-narrowing' (build-loop self-merge)`: changes what runs without asking. The auto-approve hook no longer approves from a project's allow rules in a folder you have not trusted, a path under an allowed prefix, or a write whose target it cannot read when a deny rule for edits exists. It only narrows, which is not what you want of this hook (your answer of 2026-12-23): the new work toward approving more is in Q-475.
  - `79c1c1b8 Merge branch 'fix/lite-review-list-envelope' (build-loop self-merge)`: `scripts/lite-review.py` (the one-call check of a review's fixes) no longer crashes on a reply shaped as a list, the crash you hit running Q-472's paste.
  - `34e17cbb Merge branch 'docs/hook-and-egress-text-fixes' (build-loop self-merge)`: guide text and comments only, two of them in files the sandbox uses (`hooks/wiring.json` and the Android network profile). The wiring and the list of allowed names are unchanged.
  - `c889167c Merge branch 'fix/killed-resume-test-race' (build-loop self-merge)`: a test that failed under load, and one new sentence in `scripts/test-run-report.sh` (the test-run summary). The test runner itself is unchanged.
  - `15637ffd Merge branch 'fix/health-suite-cost-and-clock' (build-loop self-merge)`: tests only. Two health-check tests no longer lint the whole repo each time, and one build-loop test no longer fails when this machine's clock steps back.
  - `74c84b75 Merge branch 'fix/scrub-test-load-flake' (build-loop self-merge)`: one test that failed on a busy machine now limits CPU time instead of elapsed time. Nothing runs from it.
  - `46f97a8b Merge branch 'research/mod-gap-design' (build-loop self-merge)`, `0298a02f Merge branch 'research/probe-rerun-2-1-354' (build-loop self-merge)`, `ed166cb5 Merge branch 'research/probe-rerun-2-1-348' (build-loop self-merge)`, `bddeda88 Merge branch 'research/threat-model-checks-refresh' (build-loop self-merge)`, `ab6ef295 Merge branch 'research/single-live-option-entries' (build-loop self-merge)`, `11e5293f Merge branch 'research/asks-rerun-2026-12' (build-loop self-merge)`, `10a6c616 Merge branch 'research/decision-036-matrix-rerun' (build-loop self-merge)`, `543c06c2 Merge branch 'research/fix-discipline-passes' (build-loop self-merge)` `f4b7168d Merge branch 'research/health-run-cost' (build-loop self-merge)` and `920f8ecb Merge branch 'research/sni-proxy-destroyed-task' (build-loop self-merge)`: research docs, their reviews and probe output. Nothing runs from them.
- **What changes for you:**
  - `e90b8a29` (Q-513 [1]): **the sandbox's network proxy.** A program that has finished sending keeps its connection until the answer comes, and one whose server resets is told at once. When a server hangs up early on a program still sending, a cut-off answer can lose several hundred KB more than today. Q-517 is the host check for it.
  - `cde93201` (Q-514 [1]): a build's review ends after one pass that finds nothing serious, or at three passes. Expect more third passes.
  - `d579db1d` (Q-512 [1]): the no-workflow baseline: tests and results only. Nothing on your machine runs it.
  - `519daa01` (Q-510 [1]): when a range line in an answers file, such as `Q-1..2: [2]`, cannot be read whole and differs from your earlier answer, the merge gate stops and names it instead of going by the old answer.
  - `f54d2405` (Q-501 [1]): **this one can stop the install.** The image gets a root-owned settings file that makes Claude Code refuse mods, and the image build plants four harmless mods and stops if any gets in. No image has been built with it yet. Claude Code is also installed fresh, so its version may move. If the build stops there, the way past it is in `guides/devcontainer-setup.md`, "When the mod check fails".
  - `dba29313` (Q-508 [1]): the dev cycle starts builds while the health check still runs, instead of after it.
  - `2105ca8b` (Q-500 [1]): the script that picks past review rulings stops with an error on a line it cannot place, and the review then reads the whole log.
  - `6977b1a4` (Q-487 [1]): the cycle's digest gains a check of each checkout's git hooks and code-running git settings. This is the gate code that makes this entry a release. The first cycle after the install will find no baseline and file one question asking you to accept the present state. The check adds about 7 to 20 seconds to each cycle, by its loop's measurement.
  - `209ecfdb` (Q-490 [1]): the write guard decides protected writes before it reads its web-taint marker, and an error it does not expect now refuses the call instead of letting it through.
  - `20ad388c` (Q-486 [1]): code reviews read only the override-log rows that bear on the change. Its known gap (a log line starting `|---` was skipped without a word) is fixed by `2105ca8b`, above.
  - `411fa72c` (Q-488 [1]): each review names its critic reports for itself, so two reviews on one day no longer overwrite each other's files.
  - `d565e86d` (Q-491 [1]): comments only, in the firewall script.
- Routine: 93 cycle lands (records, roadmap, questions) and two commits of yours, 9354af78 and ca7e8e0d, which add to your answers files. No other hand commits.
- Full list: `git -c log.showSignature=false log --first-parent --format='%h %s' 554c19a732bc..1fba01f10628610f5b7087e1cb0a28bcf7575efd`
- Paths changed outside `docs/`: `.apir5-probe.sh`, `.apir5-probe2.sh`, `README.md`, `devcontainer-config/Dockerfile`, `devcontainer-config/cc-exit-scan.sh`, `devcontainer-config/cc-isolated.sh`, `devcontainer-config/cc-sni-proxy.py`, `devcontainer-config/egress/android.txt`, `devcontainer-config/init-firewall.sh`, `devcontainer-config/install.sh`, `guides/README.md`, `guides/bare-host-hook-wiring.md`, `guides/cc-isolated-usage.md`, `guides/completion-signals.md`, `guides/cross-project-board.md`, `guides/devcontainer-setup.md`, `guides/doc-freshness.md`, `guides/pr-prep-quick-ref.md`, `guides/pr-review-doc-inclusion.md`, `guides/subtraction-checklist.md`, `hooks/auto-approve-allowed-commands.sh`, `hooks/guard-trusted-writes.py`, `hooks/wiring.json`, `scripts/build-loop.sh`, `scripts/cc-mod-check.sh`, `scripts/d6.sh`, `scripts/dev-cycle.sh`, `scripts/health-check.sh`, `scripts/lib/dev-cycle-read.sh`, `scripts/lib/git-exec-state.sh`, `scripts/lib/migrations.sh`, `scripts/lite-review.py`, `scripts/override-log-prefilter.py`, `scripts/run-tests.sh`, `scripts/test-run-report.sh`, `skills/code-review/SKILL.md`, `skills/code-review/references/rubric.md`, `skills/dev-cycle/SKILL.md`, `workflows/parallel-worktrees.md`, `workflows/pr-prep.md`, `workflows/review-fix-loop.md`; under `runs/`: 165 paths; under `test/`: 60 paths; under `docs/`: 526 paths.
- **Two more pastes fit this sitting:** Q-517 (the proxy check, about 100 seconds, once the new sandbox runs), and Q-458 (the first-open check) starts with a bare `install.sh` line: run the paste below in its place, then the rest of Q-458's.

**Also at this release:** these are the watches' own asks, not checked as the paste is.
- Ask: this release changes `devcontainer-config/` and `hooks/`, so the install re-blesses: right after the install and before any probe or launch, send back three lines, the bless output's `Verified live:` and `Next:` lines and the `Blessed config` line of `cc-isolated --list`. To catch the first two, add ` 2>&1 | tee "$TMPDIR/install.log"` after the paste's closing quote, then run `grep -E 'Verified live:|^Next:' "$TMPDIR/install.log"` and `cc-isolated --list 2>&1 | grep -i 'blessed config'` (for watch Q-167, which waits to read the hints a fresh bless prints)
- Ask: after the install, and after the three lines above, start `cc-isolated` on this repository, exit the session without doing anything, and say whether the exit printed a line starting `WARNING:` (none is expected) (for watch Q-496, the host check of the script that scans a checkout when a session ends, which this release changes)
- Ask: after the three lines above, and before the launch asked for above, run `cc-isolated --probe-only ~/claude-workflows; echo "exit $?"` and send back its last five lines. Expected: a line ending `refused all four planted mods (N s)`, then `Boundary self-probe and mod check passed`, `Recorded config`, and `exit 0`. It recreates this repository's container, which ends any session running in it (for watch Q-511, the first real run of the mod check at launch)

```
sh -c 'n=0; if cd "/home/magfrump/claude-workflows"; then n=1; fi; if h="$(git rev-parse HEAD)" && test "$h" = "$(git rev-parse refs/heads/main)"; then n=$((n+1)); else echo "release refused: this checkout is not at the tip of main"; fi; for p in scripts/build-loop.sh scripts/d6.sh scripts/dev-cycle.sh scripts/questions.sh scripts/lib/ skills/dev-cycle/ devcontainer-config/cc-exit-scan.sh devcontainer-config/cc-gitdir.sh devcontainer-config/install.sh; do if g="$(git rev-parse "HEAD:$p")" && test "$g" = "$(git rev-parse "1fba01f10628610f5b7087e1cb0a28bcf7575efd:$p")"; then n=$((n+1)); else echo "release refused: $p changed after 1fba01f10628610f5b7087e1cb0a28bcf7575efd: run the dev cycle for a new paste"; fi; done; case "$n" in 11) ./devcontainer-config/install.sh;; *) echo "release refused: $n of 11 checks passed"; false;; esac'
```

Run it on the host, then start a new sandbox. Interim: the image's gate runs.

### Q-517 · sni-proxy-host-check
**Needs:** you: terminal · **Opened:** 2026-12-23 · **Status:** OPEN

Run one check of the new network proxy through the real firewall, after the next release (Q-495, the release entry) is installed and a new sandbox is running?

**If you say no:** the proxy fix you approved in Q-513 stays checked only by tests inside the sandbox, never through the real firewall.

- **What it does:** for about 100 seconds it points one spare name, `console.anthropic.com`, at a small test server inside the container, and checks that an answer sent after 90 quiet seconds still arrives. Then it puts `/etc/hosts` back.
- **While it runs:** a login that needs that name fails. Let it finish. If it is killed, delete the line marked `# cc-half-close-check` from `/etc/hosts` inside the container.
- **What to send back:** the `PASS` line, or the `FAIL` lines. If it fails while another session was logging in, run it once more.
- **What it does not show:** the leg from the proxy to a real outside server, which is assumed to behave alike.
- **Where:** a normal terminal on the host, in the folder of a repository whose sandbox is running on the new image. On an older image it should print `FAIL`.

```bash
docker exec -i -u root "$(docker ps -q --filter "label=devcontainer.local_folder=$PWD" | head -1)" /usr/bin/python3 -I - <<'PY'
import os, pwd, socket, struct, sys, time
NAME, QUIET = b"console.anthropic.com", 90
LINE = "127.0.0.1 console.anthropic.com # cc-half-close-check\n"
def hello(name):
    sni = struct.pack("!BH", 0, len(name)) + name
    sni = struct.pack("!H", len(sni)) + sni
    ext = struct.pack("!HH", 0, len(sni)) + sni
    body = b"\x03\x03" + bytes(32) + b"\0\0\2\x13\x01\1\0" + struct.pack("!H", len(ext)) + ext
    hs = b"\1" + len(body).to_bytes(3, "big") + body
    return b"\x16\x03\x01" + struct.pack("!H", len(hs)) + hs
up = socket.create_server(("127.0.0.1", 443))
up.settimeout(15)
before = open("/etc/hosts").read()
pid = os.fork()
if pid == 0:                                  # the client: uid node, so the firewall steers it
    try:
        time.sleep(1)
        os.setgroups([]); pw = pwd.getpwnam("node"); os.setgid(pw.pw_gid); os.setuid(pw.pw_uid)
        c = socket.create_connection(("192.0.2.1", 443), 10)
        c.sendall(hello(NAME)); c.shutdown(socket.SHUT_WR); c.settimeout(QUIET + 30)
        got = c.recv(64)
        print("PASS: the late answer arrived" if got == b"late answer" else f"FAIL: the client got {got!r}", flush=True)
    except OSError as e:
        print(f"FAIL: the client got {e!r}", flush=True)
    finally:
        os._exit(0)
try:
    with open("/etc/hosts", "a") as f:        # the real proxy now finds NAME at the server above
        f.write(LINE)
    u, _ = up.accept()
    u.settimeout(15)
    while u.recv(65536):                      # until the client's end of file comes through
        pass
    print(f"half-closed; the server stays quiet for {QUIET} s", flush=True)
    time.sleep(QUIET)
    u.sendall(b"late answer"); u.close()
except OSError as e:
    print(f"FAIL: the server side got {e!r}", flush=True)
finally:
    with open("/etc/hosts", "w") as f:
        f.write(before)
    os.waitpid(pid, 0)
PY
```

- **Read:** `docs/working/research-2026-12-23-sni-proxy-hold-relays.md`, "For the dev cycle" item 1.
- **Interim:** nothing waits on it.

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

**Your run of 2026-12-23 settled neither line** (`docs/human-author/answers-12-23-26.txt`, lines 23 to 34). The host's Claude Code login has expired, so the second line could not sign in. The first printed an empty server list both with and without the flag, which shows nothing either way. The new paste below replaces the host one: type it in a Claude Code session in this repository's sandbox, where the login works and connectors are listed. It also removes its temporary folder, which the old one left behind (`/tmp/tmp.ptT4v4rHS3` on your host is safe to delete). Your host login still needs `claude auth login` for your own use there.

```bash
! ( d="$(mktemp -d)" && cd "$d" || exit 1; for label in with without; do if [ "$label" = with ]; then set -- --strict-mcp-config; else set --; fi; printf '%s the flag: ' "$label"; printf '%s\n' 'Reply with the single word ok.' | claude -p --output-format stream-json --verbose --tools "" "$@" | grep -m1 -o '"mcp_servers":\[[^]]*\]'; echo; done; cd / && rm -r -- "$d" ); ( cd /workspace && python3 scripts/lite-review.py --repo . --range 'e48e454c^..e48e454c' --mode fix-drift --model claude-sonnet-5-5; echo "exit=$?" )
```


### Q-475 · auto-approve-hook-keep-retire-or-narrow
**Needs:** you: judgment · **Opened:** 2026-12-14 · **Status:** OPEN

Remove the auto-approve hook, now that everything it approved here in 30 days runs without it?

You asked (`docs/human-author/answers-12-23-26.txt`, lines 1 to 6) for the research to be redone from the hook's purpose, letting more run without asking. This is the result. How the earlier work drifted from that purpose is in `docs/working/cycles/cycle-2026-12-23.md`, iteration 2026-12-23-2234.

**If you say no:** the hook stays, narrowed as it is on main. You would not notice a difference.

The hook (`hooks/auto-approve-allowed-commands.sh`) was added in July so that piped and compound commands made of allowed parts would run without asking. Claude Code has since learned to do that itself.
- **In use:** in 30 days it approved 8 of 65,154 shell commands here. All 8 run without it.
- **Why so few:** your sessions run in Claude Code's `auto` mode, where a classifier decides instead of asking you. What did stop to ask you came from a different hook, the write guard. Q-515 (let the write guard pass scratch files) asks about that one, and it is where more can run without asking.
- **Outside `auto` mode:** of 400 real commands, 323 would ask. The hook saves none of those with this project's rules, and 10 if it is also given eight rules for `cd`, `ls`, `wc` and reading git.

**What would change the recommendation:** if you work outside `auto` mode in any project, [2] is worth more there.

In the table, "the three leaks" come in with the `cd` and git rules, and there is no sandbox to stop them:
- `git log --output=FILE` can overwrite a settings file.
- `git diff --no-index` can read the login file.
- Going into a folder and running git there runs programs that folder's own git settings name. A downloaded folder could name anything.

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] remove it** (recommended) | The hook, its tests and its wiring go: about 1,800 lines | Reading one merge entry; it reaches you with the next release | Outside `auto` mode, in a project that allows `cd` and `git`, some one-liners ask again. A revert and a release bring it back |
| **[2] keep it and widen it** | Ship the eight rules to every project | The same, and accepting the three leaks | In `auto` mode those commands skip the classifier. Undoing it means editing each project's settings by hand |
| **[3] keep it as it is** | No change | None to you. About 0.1 to 0.2 s of hook time on each shell command | About 1,000 lines to keep matched to each Claude Code release, for no effect seen |

- **Read:** `docs/working/research-2026-12-23-auto-approve-widening.md`, sections 2 and 3.
- **Interim:** the narrowed hook stays on main. Nothing more is changed in it.
- **If the answer differs:** nothing to undo.

### Q-479 · blocked-2026-12-15-no-workflow-baseline-arm-1
**Needs:** you: judgment · **Opened:** 2026-12-15 · **Status:** OPEN

Brief 2026-12-15-no-workflow-baseline-arm's build loop asks: should the no-workflow baseline arm go ahead as it stands now that main is merged in, or get one more review pass first?

**Your answer is being carried out; nothing is needed from you now.** You wrote (`docs/human-author/answers-12-23-26.txt`, lines 8 and 9): "None of the above. Resolve any merge conflicts then do a review of just the changed lines." The branch went back to its loop with that. It is done: the review found nothing to fix in those lines, and the merge question for the new version is Q-512. Any answer there settles this one too. The rest of this entry is as you read it.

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


