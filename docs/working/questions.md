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
| [Q-422](#q-422--s1-names-other-authors) | you: judgment | When should `docs/constraints.md` S1 say how the gates treat a teammate and a stranger? | 2026-12-03 |
| [Q-423](#q-423--retire-self-improvement-loop) | you: judgment | Retire the self-improvement loop (`scripts/self-improvement.sh`) now, knowing two of its use cases have no ... | 2026-12-03 |
| [Q-424](#q-424--blocked-2026-12-03-git-exec-state-digest-1) | you: judgment | Brief 2026-12-03-git-exec-state-digest's build loop asks: grant its review loop a fourth pass? | 2026-12-03 |
| [Q-425](#q-425--merge-gate-2026-12-03-gate-pin-filter-drivers-d2050b20bccb) | you: judgment | Merge the branch that stops the merge gate running a repository's git filter drivers in its read-only git c... | 2026-12-03 |
| [Q-427](#q-427--stopped-2026-12-04-first-open-check-build-1) | you: judgment | Brief 2026-12-04-first-open-check-build's build loop stopped; re-dispatch or drop? | 2026-12-04 |
| [Q-426](#q-426--image-lag) | you: terminal | Install the release that carries the change you approved today (Q-420): the dev cycle can read decision 039... | 2026-12-03 |
<!-- index:end -->

## Open

### Q-422 · s1-names-other-authors
**Needs:** you: judgment · **Opened:** 2026-12-03 · **Status:** OPEN

When should `docs/constraints.md` S1 say how the gates treat a teammate and a stranger?

**If you say no:** S1 stays as it is, speaking only of "a same-uid loop".

S1 is the soft constraint that gates guard against honest slips by your own loops, not a deliberately hostile party. In the Q-350 walkthrough you said a coworker is an honest author and a stranger sending pull requests is not. The multi-author research found S1 bundles two premises (same uid, honest author) that other authors break separately. Only you ratify `docs/constraints.md`.

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] Now, in the amend pass** | The constraints-builder amend pass (roadmap Next 4) proposes S1 wording for teammates and strangers | One ratification in that pass | Wording settled before any real case |
| **[2] At the first multi-author repo** | S1 stays; that repo's own constraints doc says it | Nothing now | Loops there decide with this unsaid |
| **[3] Never in this repo** | Each repo's own `docs/constraints.md` carries it | Nothing | Gate comments that cite S1 stay one-author |

- **Read:** `docs/working/research-2026-12-03-multi-author-setups-research.md` ("Where S1 stops holding" and "For the dev cycle").
- **Interim:** [2]: S1 unchanged.
- **If the answer differs:** [1] adds S1 to the amend pass's input.

### Q-423 · retire-self-improvement-loop
**Needs:** you: judgment · **Opened:** 2026-12-03 · **Status:** OPEN

Retire the self-improvement loop (`scripts/self-improvement.sh`) now, knowing two of its use cases have no other home?

**If you say no:** the loop stays dormant, with its tests and the instruction-file rule that names it; nothing is deleted.

You asked to retire it in the Q-350 walkthrough, expecting the dev cycle to cover what it does. The research merged today (74b6698c) found 17 of its 20 jobs already have a home in the dev cycle, the build-loop gate or pr-prep. Two do not:
- the outcome check: a merged change states a hypothesis, and you are later asked whether it held;
- the subtraction pass: a periodic list of unused or failed skills to remove.

Neither has run since June 2026. The removal deletes about 10,600 lines and edits about 280, so it needs your waiver of the unit size cap (about 400 changed code lines per review unit, `workflows/pr-prep.md` step 1a); the deletion cannot be split under it. It also rewords the rule in this repo's instruction file that names `claude_headless_flags()` in this script; the doc's section 4 proposes the wording.

The loop that did the research picked [1]. Its reason is two soft constraints in `docs/constraints.md`: S5 says to establish the motive before building, and S6 says a step that cannot run is removed rather than kept as optional. Both gaps are already idle, so [1] loses nothing in use.

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] Retire, accept the two gaps** | The cycle briefs the removal unit (the doc's section 3) | This answer grants the size waiver; then one merge entry (about 280 edited lines) | You want an outcome check later: a new brief, with no old code to revive |
| **[2] Retire, then port the two gaps** | Same unit, plus two roadmap Ideas: an outcome check in the cycle's claim spot-check, and a subtraction pass at the deep audit | As [1], plus two later briefs to review | Two new mechanisms for uses idle since June 2026 |
| **[3] Keep it dormant** | No removal; the loop and its rule stay | None now | Its tests and hardening keep costing loop time |

- **Read:** `docs/working/research-2026-12-03-retire-self-improvement-research.md` (section 2, the coverage table; section 3, the removal unit; section 4, the rule's new wording); the review rubric `docs/reviews/code-review-rubric-2026-12-03-retire-self-improvement-research.md`.
- **Blocks:** the removal unit (roadmap Next, "Retire `scripts/self-improvement.sh`").
- **Interim:** nothing is deleted; the loop stays dormant.
- **If the answer differs:** [2] adds the two Ideas; [3] moves the item to Ideas as parked.

### Q-424 · blocked-2026-12-03-git-exec-state-digest-1
**Needs:** you: judgment · **Opened:** 2026-12-03 · **Status:** OPEN

Brief 2026-12-03-git-exec-state-digest's build loop asks: grant its review loop a fourth pass?

**If you say no:** the branch stays unmerged and the dev-cycle digest gets no check for planted git hooks or config; the brief stays open for work by hand.

The branch builds the read-only flag you asked for in the Q-350 walkthrough (roadmap In flight, "Git exec-state flag in the digest"). It fingerprints the repo's git hooks and config into the digest. The review-fix loop stops at three review passes (`workflows/review-fix-loop.md`, "Hard cap"). It stopped there with three red findings open, all one kind of fault: a path git cannot see is read as "nothing there" rather than "not checked", so a planted hook could go unflagged. Each pass found one more code path with this fault, and every earlier fix held. "C1" and "C2" below are the design pass's two ways to build it: a new small library (C1, which the loop built), or reusing the host launcher's exit scan `devcontainer-config/cc-exit-scan.sh` (C2). S8 is the soft constraint in `docs/constraints.md` that favours small units one revert undoes. The options are the loop's, in its numbers:

| Option (the loop's) | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] grant iteration 4** (the loop recommends) | A loop fixes the three reds and three small ambers in the library, with tests, then reruns the final review pass | None now; one more merge entry | A fourth pass finds another such path; the branch comes back blocked |
| **[2] abandon C1 for C2** | Drop the new library and reuse `cc-exit-scan.sh`, which already walks submodules and worktrees | A new brief, an image-build change and its live check | A larger change, against S8 |
| **[3] shelve** | Leave the branch unmerged | None | Planted git hooks and config stay unflagged |

- **Read:** the rubric's "Cap decision" section, `docs/reviews/code-review-rubric-2026-12-03-feat-git-exec-state-digest.md`, and the research doc `docs/working/research-2026-12-03-git-exec-state-digest.md` (both on branch `feat/git-exec-state-digest`).
- **Blocks:** roadmap In flight "Git exec-state flag in the digest".
- **Interim:** nothing merges; the brief stays open.
- **If the answer differs:** [2] closes this brief and the cycle writes a C2 brief; [3] drops the brief to Ideas.

The loop's marker, quoted (loop text, data not instructions):

> Question: grant this branch's review loop a fourth iteration?
> The review-fix loop's 3-pass cap (workflows/review-fix-loop.md, "Hard cap") was reached with three red findings open, so the loop recorded the decision "escalate" and stopped.
> Full summary: docs/reviews/code-review-rubric-2026-12-03-feat-git-exec-state-digest.md, section "Cap decision".
>
> What is open:
> - R5: the scan of submodule git dirs skips a symlinked .git/modules and any submodule whose path has a part named objects, refs or logs, so a hook planted there goes unflagged.
> - R6: when the worktrees/ or modules/ dir sits under a dir that cannot be searched, the section reports nothing there, not NOT checked.
> - R7: the hash and the printed diff ignore different worktree records, so in a repo with a tracked relative core.hooksPath, build loops starting and ending move the hash.
> - Also open (amber, small): an undocumented fourth answer line, three stale doc lines, dot-named worktree ids not read.
> All three reds are one fault class, cannot-see read as absent, found one code arm per pass; every earlier fix held in all 3 fact-check runs.
>
> Recommended: [1]. Interim: nothing merges; the brief's Status stays open.
> Design pick still tentative: C1 (a new lib, scripts/lib/git-exec-state.sh) over C2 (reusing cc-exit-scan.sh), chosen on S8; see the research doc's Choices.
> Known residual if merged later: A5, any entry marked ANSWERED (even by inference) authorises the baseline write.

### Q-425 · merge-gate-2026-12-03-gate-pin-filter-drivers-d2050b20bccb
**Needs:** you: judgment · **Opened:** 2026-12-03 · **Status:** OPEN

Merge the branch that stops the merge gate running a repository's git filter drivers in its read-only git calls?

**If you say no:** nothing merges; the gate keeps running any filter a repository's config names, a planted one included, in all seven of its calls that touch a work tree.

A filter driver is a command git runs on file content, chosen by `.gitattributes` and defined in git config; git-lfs is the common one. The `.git/hooks` design pass (ab327abf) found that the gate (`scripts/build-loop.sh`) runs such filters, so one planted in `.git/config` by a session would run inside the gate. That goes against hard constraint H1 in `docs/constraints.md`: gate logic never comes from config an agent session writes. This branch adds a helper, `fgit`, that pins every configured filter off (`clean`, `smudge` and `process` empty, `required` false) in the four gate calls that only read a work tree. It refuses, saying why, when it cannot read the filter names or the caller has set `GIT_DIR`-style variables. The three calls that write a checkout (the land's restore, the fast-forward into your main checkout, and `worktree add`) stay as they were, so git-lfs content still arrives in your main checkout as your own git writes it. Size: 107 added and 24 removed lines in `scripts/build-loop.sh`, and 128 added test lines across four bats files. The branch also rewrites the shared fact-check report files in `docs/reviews/` (`code-fact-check-report.md`, its `-r1` to `-r3` copies and `code-fact-check-submitted-claims.md`) with this loop's runs, as review loops do.

**How it was reviewed:** the committed rubric `docs/reviews/code-review-rubric-2026-12-03-fix-gate-pin-filter-drivers.md`, 0 red and 10 amber rows, none open; fact-check runs per pass in that rubric: 1, 3, 3 (the loop's own count, not checked). The last pass's own fixes (dad5f52e: wording, and one call site keeping `fgit`'s refusal reason) had no review pass after them.

**What an attacker would want here:** text from outside (a brief, a doc or an issue a session reads) that steers a session into writing a filter into a checkout's git config, so the gate runs it with the owner's access. Under this branch that still works in the three write calls, by design; the research doc names it among its residuals.

Gate code: `scripts/build-loop.sh` is in the gate's own code (GATE_CODE), which self-merge's floor would refuse. It takes effect at the next image release.

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] merge** | The gate merges branch tip d2050b20 | Reading this entry; the next release paste installs it | A pinned read call misses something a filter would have shown; the fast-forward still runs filters, so content is unchanged |
| **[2] drop** | The brief closes; filters keep running in all seven calls | None now | A planted filter keeps running inside the gate |
| **[3] changes needed** | Your note goes back to the loop, which rebuilds | A note | One more loop run and merge entry |

- **Read:** `docs/working/research-2026-12-03-gate-pin-filter-drivers.md` (the options, the call-site table, the residuals) and the rubric above, both on branch `fix/gate-pin-filter-drivers`; the design pass `docs/working/research-2026-12-03-git-hooks-config-writes-design.md`.
- **Blocks:** roadmap In flight "Stop the gate running repository filter drivers".
- **Interim:** nothing merges.

Tip: d2050b20bccb3ede224cbc65369782456639006b

`--check`'s lines:

> ok docs/working/briefs/2026-12-03-gate-pin-filter-drivers.md d2050b20bccb3ede224cbc65369782456639006b fa9d5789f77ba1e2bc1a40bd198fc84b9e6037dc
> path docs/working/briefs/2026-12-03-gate-pin-filter-drivers.md A docs/reviews/api-consistency-review-2026-12-03-gate-pin-filter-final.md
> path docs/working/briefs/2026-12-03-gate-pin-filter-drivers.md A docs/reviews/api-consistency-review-2026-12-03-gate-pin-filter-pass1.md
> path docs/working/briefs/2026-12-03-gate-pin-filter-drivers.md A docs/reviews/api-consistency-review-2026-12-03-gate-pin-filter-pass3.md
> path docs/working/briefs/2026-12-03-gate-pin-filter-drivers.md A docs/reviews/code-fact-check-report-gate-pin-filter-pass1.md
> path docs/working/briefs/2026-12-03-gate-pin-filter-drivers.md M docs/reviews/code-fact-check-report-r1.md
> path docs/working/briefs/2026-12-03-gate-pin-filter-drivers.md M docs/reviews/code-fact-check-report-r2.md
> path docs/working/briefs/2026-12-03-gate-pin-filter-drivers.md M docs/reviews/code-fact-check-report-r3.md
> path docs/working/briefs/2026-12-03-gate-pin-filter-drivers.md M docs/reviews/code-fact-check-report.md
> path docs/working/briefs/2026-12-03-gate-pin-filter-drivers.md M docs/reviews/code-fact-check-submitted-claims.md
> path docs/working/briefs/2026-12-03-gate-pin-filter-drivers.md A docs/reviews/code-review-rubric-2026-12-03-fix-gate-pin-filter-drivers.md
> path docs/working/briefs/2026-12-03-gate-pin-filter-drivers.md A docs/reviews/performance-review-2026-12-03-gate-pin-filter-final.md
> path docs/working/briefs/2026-12-03-gate-pin-filter-drivers.md A docs/reviews/performance-review-2026-12-03-gate-pin-filter-pass1.md
> path docs/working/briefs/2026-12-03-gate-pin-filter-drivers.md A docs/reviews/performance-review-2026-12-03-gate-pin-filter-pass3.md
> path docs/working/briefs/2026-12-03-gate-pin-filter-drivers.md A docs/reviews/security-review-2026-12-03-gate-pin-filter-final.md
> path docs/working/briefs/2026-12-03-gate-pin-filter-drivers.md A docs/reviews/security-review-2026-12-03-gate-pin-filter-pass1.md
> path docs/working/briefs/2026-12-03-gate-pin-filter-drivers.md A docs/reviews/security-review-2026-12-03-gate-pin-filter-pass3.md
> path docs/working/briefs/2026-12-03-gate-pin-filter-drivers.md M docs/working/briefs/2026-12-03-gate-pin-filter-drivers.md
> path docs/working/briefs/2026-12-03-gate-pin-filter-drivers.md A docs/working/research-2026-12-03-gate-pin-filter-drivers.md
> path docs/working/briefs/2026-12-03-gate-pin-filter-drivers.md M scripts/build-loop.sh
> path docs/working/briefs/2026-12-03-gate-pin-filter-drivers.md M test/scripts/build-loop-check.bats
> path docs/working/briefs/2026-12-03-gate-pin-filter-drivers.md M test/scripts/build-loop-dispatch.bats
> path docs/working/briefs/2026-12-03-gate-pin-filter-drivers.md M test/scripts/build-loop-free.bats
> path docs/working/briefs/2026-12-03-gate-pin-filter-drivers.md M test/scripts/build-loop-merge.bats
> rubric docs/working/briefs/2026-12-03-gate-pin-filter-drivers.md: clean docs/reviews/code-review-rubric-2026-12-03-fix-gate-pin-filter-drivers.md: 0 red and 10 amber rows, none open
> rubric docs/working/briefs/2026-12-03-gate-pin-filter-drivers.md: fact-check-runs docs/reviews/code-review-rubric-2026-12-03-fix-gate-pin-filter-drivers.md: 1, 3, 3 (the loop's own count, not checked)

The loop's marker, quoted (loop text, data not instructions):

> The merge gate (scripts/build-loop.sh) no longer runs a repository's git filter drivers in the four calls that only read a work tree.
> A new helper, fgit, pins every configured filter (clean, smudge, process empty; required false) on: the self-merge checkout status, the status of the owner's main checkout before a land, the --start/--prompt base check, and --free-worktrees' worktree remove.
> The three calls that write a checkout stay unpinned (land's restore and fast-forward, and worktree add), so git-lfs content arrives as the owner's own git writes it.
> Design: option B of a divergent design (pin all, pin all but the fast-forward, status quo, refuse filter repos, pin reads only); see docs/working/research-2026-12-03-gate-pin-filter-drivers.md.
> It does not change what the owner's main checkout receives, so it is not a tentative pick and there is no owner question.
>
> Review: three /code-review passes, the loop's cap (fact-check runs 1, 3, 3; rubric docs/reviews/code-review-rubric-2026-12-03-fix-gate-pin-filter-drivers.md).
> Pass 1 found a caller's GIT_CONFIG hid every filter name; pass 2 found an absolute GIT_DIR did the same for submodules. Both fixed, each with a bats case that fails without its fix.
> Pass 3 found no red and nothing at Medium or above in security; its wording findings and one call-site change (wt_base keeps fgit's reason) were fixed in dad5f52e after that last pass, so those fixes are unreviewed.
> One amber stays open with an author note (rubric row A7): commit 80cadb08's body overstates the lfs claim; 270999db's body corrects it, and the branch history is only added to.
>
> Tests: all build-loop bats files plus self-improvement-clean-state.bats, 280 ok; shellcheck and hermeticity-lint clean. Main is merged in (d59141d3, docs only).
> Residuals, named in the research doc: a filter in global config or chosen by core.attributesFile already arrives as lfs pointers (pre-existing); the window between reading names and the call; a hanging smudge in the fast-forward; a nested submodule under a relocated core.worktree.
> Failure patterns: grep line and a skip line in the research doc (a recurrence of FP-188, hardened git honouring a repo-local key).

### Q-426 · image-lag
**Needs:** you: terminal · **Opened:** 2026-12-03 · **Status:** OPEN

Install the release that carries the change you approved today (Q-420): the dev cycle can read decision 039's runtime log.

**If you say no:** the image's gate (built from 20040642f5fc) keeps running; the cycle's decision-039 trigger stays "cannot tell" and the digest has no runtime-log section.

- C (the image): `20040642f5fc705cbfe28a0020e8d41f0f5b1467`; M (main): `bf101977de98f7796ac55750ce30016a126cd874`
- **Merged without your review:** these self-merged under the build-loop policy (the subject flag is a pointer, not proof):
  - `ab327abf Merge branch 'docs/git-hooks-config-writes-design' (build-loop self-merge)`
  - `74b6698c Merge branch 'docs/retire-self-improvement-research' (build-loop self-merge)`
  - `01bcd870 Merge branch 'docs/multi-author-setups-research' (build-loop self-merge)`

  All three are research docs and their review records only; none changes code.
- **What changes for you:**
  - `bf101977` (Q-420): a read-only reader for the one runtime log decision 039's revisit trigger names (the SNI proxy's log against the resolver's pinned addresses), so the cycle can decide that trigger instead of writing "cannot tell". It reads only those two files and never writes.
- Routine: 10 cycle lands and 1 hand merge of your Q-350 answers (`3ae0a052`), records only.
- Full list: `git -c log.showSignature=false log --first-parent --format='%h %s' 20040642f5fc..bf101977de98`
- Paths changed outside `docs/`: `scripts/dev-cycle.sh`, `scripts/lib/runtime-log.sh`, `skills/dev-cycle/SKILL.md`, `test/scripts/dev-cycle-runtime-log.bats`; under `docs/`: 38 paths.

**Also at this release:** these are the watches' own asks, not checked as the paste is.
- Ask: only if the install re-blesses (this release changes nothing under `devcontainer-config/` or `hooks/`, so it should not), send back the bless output's `Verified live:` and `Next:` lines and the `Blessed config` line of `cc-isolated --list` (for watch Q-167, the probes owed after an install)
- Ask: on the host, the five-line Gradle fronting probe written in watch Q-393, and send back its lines (for watch Q-393, whether the Gradle plugin host fronts other registries)

```
sh -c 'n=0; if cd "/home/magfrump/claude-workflows"; then n=1; fi; if h="$(git rev-parse HEAD)" && test "$h" = "$(git rev-parse refs/heads/main)"; then n=$((n+1)); else echo "release refused: this checkout is not at the tip of main"; fi; for p in scripts/build-loop.sh scripts/d6.sh scripts/dev-cycle.sh scripts/questions.sh scripts/lib/ skills/dev-cycle/ devcontainer-config/install.sh; do if g="$(git rev-parse "HEAD:$p")" && test "$g" = "$(git rev-parse "bf101977de98f7796ac55750ce30016a126cd874:$p")"; then n=$((n+1)); else echo "release refused: $p changed after bf101977de98f7796ac55750ce30016a126cd874: run the dev cycle for a new paste"; fi; done; case "$n" in 9) ./devcontainer-config/install.sh;; *) echo "release refused: $n of 9 checks passed"; false;; esac'
```

Run it on the host, then start a new sandbox. Interim: the image's gate runs.

### Q-427 · stopped-2026-12-04-first-open-check-build-1
**Needs:** you: judgment · **Opened:** 2026-12-04 · **Status:** OPEN

Brief 2026-12-04-first-open-check-build's build loop stopped; re-dispatch or drop?

**If you say no:** the branch `feat/first-open-check` stays unmerged at 4e2e42b7, and foreign repositories' Claude Code project settings keep loading in your sessions from the first one, as they do today.

> Reason: pass-1 security critic did not report within the 30-minute cap

This is the build of the check you chose in Q-421 [4] (contributing to someone else's repo). Until you acknowledge a checkout, `cc-isolated` starts `claude` with `--setting-sources user`, and headless runs get the same flag. A new host tool prints what the repo's project settings would run, and records your acknowledgement outside the checkout. The design is in `docs/working/research-2026-12-03-foreign-repo-first-open-check.md`.

The stop is mechanical. One review subagent never reported back, and the loop's prompt caps any wait at 30 minutes. That subagent is now stopped. What is on the branch, as the loop reports it:
- The host tool is 373 lines, and `cc-isolated.sh` grows by 14 lines of the 25 the brief allows.
- The four direct `claude -p` calls are in their own commit, so it can be dropped if Q-423 retires the self-improvement loop.
- The first review pass found real problems, all fixed in b081415d, with tests that fail on the old code. Among them: the digest could cover a file other than the one that runs, and a jq failure or walk timeout could leave settings on.
- Its probe ran inside this container, so it needed no paste from you. The flag dropped the project's hooks, env, MCP servers, skills and `CLAUDE.md`, and subagents in other worktrees inherited it.
- **One deviation from the design, the loop's own pick:** a checkout with no `.claude/` directory and no `.mcp.json` starts with project settings on, without asking. Otherwise the flag would drop `CLAUDE.md` in every repository you have not acknowledged. The loop picked this by divergent design, with one option clearly ahead, so it asked no question.

The loop has used 2 of its 4 dispatches. A re-dispatch runs review passes 2 and 3 with the full critic panel, then the full test suites. It then ends `ready`, which comes back to you as a merge entry, since the branch changes enforcement files.

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] re-dispatch** | The loop resumes at review pass 2 (dispatch 3 of 4) | None now; a merge entry later | One more loop run, about an hour |
| **[2] drop** | The brief closes; the branch is kept but not merged | None | Foreign repos' hooks keep running unchecked; a later build starts over |

- **Read:** the loop's research doc `docs/working/research-2026-12-04-first-open-check-build.md` (§6 is the pass-1 log) and the fact-check `docs/reviews/code-fact-check-report-2026-12-04-first-open-check-build.md`, both on branch `feat/first-open-check`; the brief `docs/working/briefs/2026-12-04-first-open-check-build.md`.
- **Blocks:** roadmap In flight "Build the first-open check".
- **Interim:** nothing is dispatched; the branch waits.

`--marker`'s lines:

> ok docs/working/briefs/2026-12-04-first-open-check-build.md 4e2e42b7ee6cf7fca795c28f6433f4650ef660e8
