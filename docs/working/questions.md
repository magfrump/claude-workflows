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
| [Q-493](#q-493--loop-spend-proposal-2026-12-16) | you: judgment | Should the dev cycle ask you before it starts each build loop, as the unmerged proposal of 2026-12-16 says? | 2026-12-21 |
| [Q-458](#q-458--first-open-wiring-host-check) | you: terminal | Run the first-open check's one host check, now that its wiring has merged (Q-453 [1], merge 29eb7c4b)? | 2026-12-14 |
| [Q-472](#q-472--lite-review-strict-mcp-host-check) | you: terminal | Run one command to confirm that `--strict-mcp-config` keeps your account's MCP connectors out of a headless... | 2026-12-14 |
| [Q-495](#q-495--image-lag) | you: terminal | Install the release that carries the five merges you approved on 2026-12-21 (Q-486, Q-487, Q-488, Q-490, Q-... | 2026-12-22 |
<!-- index:end -->

## Open

### Q-495 · image-lag
**Needs:** you: terminal · **Opened:** 2026-12-22 · **Status:** OPEN

Install the release that carries the five merges you approved on 2026-12-21 (Q-486, Q-487, Q-488, Q-490, Q-491) and the narrower auto-approve hook?

**If you say no:** sessions and the cycle keep running the image built on 2026-12-15. The write guard in it still lets a protected write through when its web-taint check fails, each code review still reads the whole override log (the 469 KB record of past review rulings), and the cycle still does not notice a new git hook or code-running git setting in a checkout.

- C (the image): `554c19a732bc1df40ca39f3ce338fd16f35bccb3`; M (main): `5e5ecb6e205995db6fc38a9af2598eb3e7b44dc1`
- **Merged without your review:**
  - `54f4eb4c Merge branch 'fix/auto-approve-narrowing' (build-loop self-merge)`: changes what runs without asking. The auto-approve hook no longer approves from a project's allow rules in a folder you have not trusted, a path under an allowed prefix, or a write whose target it cannot read when a deny rule for edits exists. It only narrows. What becomes of the hook is Q-475.
  - `79c1c1b8 Merge branch 'fix/lite-review-list-envelope' (build-loop self-merge)`: `scripts/lite-review.py` (the one-call check of a review's fixes) no longer crashes on a reply shaped as a list, the crash you hit running Q-472's paste.
  - `46f97a8b Merge branch 'research/mod-gap-design' (build-loop self-merge)`, `0298a02f Merge branch 'research/probe-rerun-2-1-354' (build-loop self-merge)`, `ed166cb5 Merge branch 'research/probe-rerun-2-1-348' (build-loop self-merge)`, `bddeda88 Merge branch 'research/threat-model-checks-refresh' (build-loop self-merge)` and `ab6ef295 Merge branch 'research/single-live-option-entries' (build-loop self-merge)`: research docs, their reviews and probe output. Nothing runs from them.
- **What changes for you:**
  - `6977b1a4` (Q-487 [1]): the cycle's digest gains a check of each checkout's git hooks and code-running git settings. This is the gate code that makes this entry a release. The first cycle after the install will find no baseline and file one question asking you to accept the present state. The check adds about 7 to 20 seconds to each cycle, by its loop's measurement.
  - `209ecfdb` (Q-490 [1]): the write guard decides protected writes before it reads its web-taint marker, and an error it does not expect now refuses the call instead of letting it through.
  - `20ad388c` (Q-486 [1]): code reviews read only the override-log rows that bear on the change. Its known gap (a log line starting `|---` is skipped without a word) is roadmap work, not yet started.
  - `411fa72c` (Q-488 [1]): each review names its critic reports for itself, so two reviews on one day no longer overwrite each other's files.
  - `d565e86d` (Q-491 [1]): comments only, in the firewall script.
- Routine: 20 cycle lands (records, roadmap, questions). No hand commits.
- Full list: `git -c log.showSignature=false log --first-parent --format='%h %s' 554c19a732bc..5e5ecb6e205995db6fc38a9af2598eb3e7b44dc1`
- Paths changed outside `docs/`: `README.md`, `devcontainer-config/cc-exit-scan.sh`, `devcontainer-config/init-firewall.sh`, `devcontainer-config/install.sh`, `guides/bare-host-hook-wiring.md`, `hooks/auto-approve-allowed-commands.sh`, `hooks/guard-trusted-writes.py`, `scripts/build-loop.sh`, `scripts/d6.sh`, `scripts/dev-cycle.sh`, `scripts/lib/dev-cycle-read.sh`, `scripts/lib/git-exec-state.sh`, `scripts/lib/migrations.sh`, `scripts/lite-review.py`, `scripts/override-log-prefilter.py`, `skills/code-review/SKILL.md`, `skills/code-review/references/rubric.md`, `skills/dev-cycle/SKILL.md`, `workflows/review-fix-loop.md`; under `runs/`: 165 paths; under `test/`: 14 paths; under `docs/`: 263 paths.
- **Two other pastes fit this sitting:** Q-458 (the first-open check) starts with a bare `install.sh` line: run the paste below in its place, then the rest of Q-458's. Q-472's second line needs a host checkout at or past 79c1c1b8, which this release has.

**Also at this release:** these are the watches' own asks, not checked as the paste is.
- Ask: this release changes `devcontainer-config/` and `hooks/`, so the install re-blesses: right after the install and before any probe or launch, send back three lines, the bless output's `Verified live:` and `Next:` lines and the `Blessed config` line of `cc-isolated --list`. To catch the first two, add ` 2>&1 | tee "$TMPDIR/install.log"` after the paste's closing quote, then run `grep -E 'Verified live:|^Next:' "$TMPDIR/install.log"` and `cc-isolated --list 2>&1 | grep -i 'blessed config'` (for watch Q-167, which waits to read the hints a fresh bless prints)
- Ask: after the install, and after the three lines above, start `cc-isolated` on this repository, exit the session without doing anything, and say whether the exit printed a line starting `WARNING:` (none is expected) (for watch Q-496, the host check of the script that scans a checkout when a session ends, which this release changes)

```
sh -c 'n=0; if cd "/home/magfrump/claude-workflows"; then n=1; fi; if h="$(git rev-parse HEAD)" && test "$h" = "$(git rev-parse refs/heads/main)"; then n=$((n+1)); else echo "release refused: this checkout is not at the tip of main"; fi; for p in scripts/build-loop.sh scripts/d6.sh scripts/dev-cycle.sh scripts/questions.sh scripts/lib/ skills/dev-cycle/ devcontainer-config/cc-exit-scan.sh devcontainer-config/cc-gitdir.sh devcontainer-config/install.sh; do if g="$(git rev-parse "HEAD:$p")" && test "$g" = "$(git rev-parse "5e5ecb6e205995db6fc38a9af2598eb3e7b44dc1:$p")"; then n=$((n+1)); else echo "release refused: $p changed after 5e5ecb6e205995db6fc38a9af2598eb3e7b44dc1: run the dev cycle for a new paste"; fi; done; case "$n" in 11) ./devcontainer-config/install.sh;; *) echo "release refused: $n of 11 checks passed"; false;; esac'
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


### Q-493 · loop-spend-proposal-2026-12-16
**Needs:** you: judgment · **Opened:** 2026-12-21 · **Status:** OPEN

Should the dev cycle ask you before it starts each build loop, as the unmerged proposal of 2026-12-16 says?

**If you say no:** the cycle goes back to starting up to three loops at a time without asking, as `docs/dev-cycle.md` on main says today.

The branch `origin/proposal/dev-cycle-attention-for-tokens` (one commit, 6d147331, by a Claude session outside this container) was fetched into this checkout on 2026-12-16 and never merged. No cycle record mentions it. It opens with "Tokens are the constraint again, so the loop now asks before it spends". Not knowing of it, this session started five build loops on 2026-12-21. Four are research and one is a hook fix; the four whose use was reported spent about 187,000, 288,000, 327,000 and 330,000 tokens, not counting the review agents they started.

What the proposal changes: one loop at a time instead of three; a question to you for each new brief before its loop starts; loops run on the `opus` model; each loop's spend is logged; a brainstorm runs only when you ask. Its own message says that its tests were not run and that two cases are unchecked.

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] Adopt all of it** | A build loop finishes and tests the proposal; from then on no loop starts without your go | One merge entry and a release, then one short question per brief | More questions for you, in a file that already opened 26 merge entries in 12 days |
| **[2] One loop at a time, no question per brief** (recommended) | The cycle sets `Build-loop slots: 1` in `docs/dev-cycle.md` now; nothing else changes | None after this answer | Work lands about three times slower, and a loop you would have refused can still start |
| **[3] Keep three loops, no question** | Nothing changes | None | Quota goes on work you would have put off |

- **Why it's yours:** only you know how short your quota is, and whether you wrote or asked for the proposal.
- **Read:** the proposal, with `git show 6d147331`; `docs/roadmap.md`, the Idea "Brainstorm only when Next is short, and gate meta-work dispatch", which records from you on 2026-12-09 that the binding budget is "attention, and now tokens too".
- **Blocks:** every new build loop. First in line are the two units that stop planted mods in cc-isolated (roadmap Now "Agent: build the managed settings file that refuses mods"), then roadmap Now "Agent: rerun the asks research on 2026-12-09 to 2026-12-20".
- **Interim:** no new loop starts. The two that were running have finished and merged (the auto-approve narrowing 54f4eb4c, the mod-gap design 46f97a8b), so nothing is running.
- **If the answer differs:** nothing to redo; the waiting briefs start when you say.
